extends SceneTree

const PvpSessionScript = preload("res://scripts/pvp_session.gd")
const SmokeGameScript = preload("res://tests/pvp_smoke_game.gd")

var _role := ""
var _port := 0
var _control_path := ""
var _status_path := ""
var _ready_path := ""
var _session: Node
var _game: Node
var _last_command_sequence := 0
var _pending_dodge_attack := 0
var _last_action: Dictionary = {}


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 5:
		quit(2)
		return
	_role = str(args[0])
	_port = int(args[1])
	_control_path = str(args[2])
	_status_path = str(args[3])
	_ready_path = str(args[4])
	_game = SmokeGameScript.new()
	_game.inventory = {"stone_sword": 1, "stone_hammer": 1}
	_game.inventory_layout = [{"item_id": "stone_sword", "count": 1}, {"item_id": "stone_hammer", "count": 1}]
	root.add_child(_game)
	var player := _game.get_node("Player") as Node2D
	player.position = Vector2(128.0, 128.0) if _role == "host" else Vector2(176.0, 128.0)
	player.set("look_direction", Vector2.RIGHT if _role == "host" else Vector2.LEFT)
	_session = PvpSessionScript.new()
	_session.name = "PvpSession"
	_game.add_child(_session)
	_session.call("setup", _game)
	if _role == "host":
		if not bool(_session.call("start_host", _port)):
			_write_json(_status_path, {"status": "error", "message": "host_failed"})
			quit(1)
			return
		_write_json(_ready_path, {"ready": true})
	else:
		await _wait_for_host()
		if FileAccess.file_exists(_ready_path):
			_session.call("join_host", "127.0.0.1", _port)
		var stop_at := Time.get_ticks_msec() + 60000
		while Time.get_ticks_msec() < stop_at:
			_read_command()
			_watch_pending_attack()
			_write_status()
			await create_timer(0.04).timeout
		_session.call("leave_session")
		quit(0)
		return
	var host_stop_at := Time.get_ticks_msec() + 60000
	while Time.get_ticks_msec() < host_stop_at:
		_read_command()
		_watch_pending_attack()
		_write_status()
		await create_timer(0.04).timeout
	_session.call("leave_session")
	quit(0)


func _wait_for_host() -> void:
	var deadline := Time.get_ticks_msec() + 6000
	while Time.get_ticks_msec() < deadline and not FileAccess.file_exists(_ready_path):
		await create_timer(0.05).timeout


func _read_command() -> void:
	var control := _read_json(_control_path)
	var command: Dictionary = control.get(_role, {})
	var sequence := int(command.get("sequence", 0))
	if sequence <= _last_command_sequence:
		return
	_last_command_sequence = sequence
	var action := str(command.get("action", ""))
	var accepted := false
	match action:
		"attack":
			accepted = bool(_session.call("request_attack", bool(command.get("skill", false))))
		"attack_skill":
			accepted = bool(_session.call("request_attack", true))
		"equip_sword":
			_game.selected_hotbar_index = 0
			accepted = true
		"equip_hammer":
			_game.selected_hotbar_index = 1
			accepted = true
		"equip_armor":
			_game.player_equipment = {"head": "iron_helmet", "chest": "iron_vest", "legs": "iron_greaves", "accessory_1": "guard_brooch", "accessory_2": "impulse_charm", "accessory_3": ""}
			accepted = true
		"dodge":
			accepted = bool(_session.call("request_dodge"))
		"leave":
			_session.call("leave_session")
			accepted = true
		"rejoin":
			accepted = bool(_session.call("join_host", "127.0.0.1", _port))
		"move_away":
			var player := _game.get_node("Player") as Node2D
			player.position = Vector2(minf(280.0, player.position.x + 30.0), 128.0)
			accepted = true
		"move_near":
			(_game.get_node("Player") as Node2D).position = Vector2(176.0, 128.0)
			accepted = true
		"check_invalid_weapon":
			var forged_state: Dictionary = _session.call("_accept_remote_position", {"position": Vector2(128.0, 128.0), "facing": Vector2.LEFT, "weapon": "one_hit_kill", "damage": 999}, int(_session.call("get_remote_peer_id")))
			accepted = str(forged_state.get("weapon", "")) == "" and not forged_state.has("damage")
		"check_invalid_equipment":
			var forged_loadout: Dictionary = _session.call("_accept_remote_position", {"position": Vector2(128.0, 128.0), "facing": Vector2.LEFT, "equipment": {"head": "iron_vest", "chest": "copper_cap", "legs": "iron_greaves", "accessory_1": "guard_brooch", "accessory_2": "impulse_charm", "accessory_3": "forged"}, "damage": 999, "defense": 999, "dodge_cooldown_multiplier": 0.01}, int(_session.call("get_remote_peer_id")))
			var safe_loadout: Dictionary = forged_loadout.get("equipment", {})
			accepted = not forged_loadout.has("damage") and not forged_loadout.has("defense") and not forged_loadout.has("dodge_cooldown_multiplier") and str(safe_loadout.get("head", "")) == "" and str(safe_loadout.get("chest", "")) == "" and str(safe_loadout.get("legs", "")) == "iron_greaves" and str(safe_loadout.get("accessory_1", "")) == "guard_brooch" and str(safe_loadout.get("accessory_2", "")) == "impulse_charm" and str(safe_loadout.get("accessory_3", "")) == ""
		"move_close":
			(_game.get_node("Player") as Node2D).position = Vector2(156.0, 128.0)
			accepted = true
		"face_left":
			_game.get_node("Player").set("look_direction", Vector2.LEFT)
			accepted = true
		"face_right":
			_game.get_node("Player").set("look_direction", Vector2.RIGHT)
			accepted = true
		"expire_cache":
			var duel := _session.get_node("PvpDuel")
			var cache: Dictionary = duel.get("_rejoin_cache")
			var had_rejoin := not cache.is_empty()
			for token_variant in cache.keys():
				var token := str(token_variant)
				var entry: Dictionary = cache[token]
				entry["expires_at"] = float(Time.get_ticks_msec()) / 1000.0 - 1.0
				cache[token] = entry
			duel.set("_rejoin_cache", cache)
			duel.call("_expire_rejoins")
			accepted = had_rejoin and (duel.get("_rejoin_cache") as Dictionary).is_empty()
		"attack_after_dodge":
			_pending_dodge_attack = sequence
			return
	_last_action = {"sequence": sequence, "action": action, "accepted": accepted}


func _watch_pending_attack() -> void:
	if _pending_dodge_attack <= 0:
		return
	var view: Dictionary = _session.call("get_view")
	var duel: Dictionary = view.get("duel", {})
	if bool(duel.get("opponent_dodging", false)):
		var accepted := bool(_session.call("request_attack", false))
		_last_action = {"sequence": _pending_dodge_attack, "action": "attack_after_dodge", "accepted": accepted, "fired": true}
		_pending_dodge_attack = 0


func _write_status() -> void:
	var view: Dictionary = _session.call("get_view")
	var player := _game.get_node("Player") as Node2D
	var remote: Dictionary = view.get("remote_players", {})
	var remote_x := -1.0
	var remote_weapon_visual := ""
	if not remote.is_empty():
		remote_x = Vector2(remote.values()[0].get("position", Vector2.ZERO)).x
	var avatar_sync := _session.get_node_or_null("PvpAvatarSync")
	if avatar_sync != null:
		var avatars: Dictionary = avatar_sync.get("_avatars")
		for avatar_variant in avatars.values():
			remote_weapon_visual = str((avatar_variant as Node).get("weapon_id"))
			break
	_write_json(_status_path, {
		"status": str(view.get("status", "")),
		"duel": view.get("duel", {}),
		"x": player.position.x,
		"y": player.position.y,
		"remote_x": remote_x,
		"message": str(_game.get("status_message")),
		"sword": int((_game.get("inventory") as Dictionary).get("stone_sword", 0)),
		"hammer": int((_game.get("inventory") as Dictionary).get("stone_hammer", 0)),
		"remote_weapon_visual": remote_weapon_visual,
		"last_action": _last_action,
	})


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


func _write_json(path: String, value: Dictionary) -> void:
	var temporary_path := "%s.%d.tmp" % [path, OS.get_process_id()]
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify(value))
	file.close()
	DirAccess.rename_absolute(temporary_path, path)
