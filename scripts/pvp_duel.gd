extends Node

const WeaponCatalog = preload("res://scripts/player_weapon_catalog.gd")
const EquipmentCatalog = preload("res://scripts/player_equipment_catalog.gd")

const MAX_HEALTH: int = 6
const ATTACK_RANGE: float = 54.0
const ATTACK_ARC_DOT: float = 0.35
const ATTACK_COOLDOWN: float = 0.42
const SKILL_COOLDOWN: float = 2.8
const DODGE_WINDOW: float = 0.24
const DODGE_COOLDOWN: float = 1.05
const HIT_INVULNERABILITY: float = 0.7
const REJOIN_GRACE_SECONDS: float = 30.0
const HAMMER_SKILL_RANGE: float = 62.0
const HAMMER_SKILL_COOLDOWN: float = 3.4
const HAMMER_SKILL_DAMAGE: int = 4

var _game: Node
var _session: Node
var _server_players: Dictionary = {}
var _client_players: Dictionary = {}
var _rejoin_cache: Dictionary = {}
var _snapshot_timer: float = 0.0


func setup(game: Node, session: Node) -> void:
	_game = game
	_session = session


func on_host_started(local_state: Dictionary) -> void:
	_server_players = {1: _new_player_state(local_state, "host")}
	_client_players.clear()
	_rejoin_cache.clear()
	_snapshot_timer = 0.0


func on_peer_joined(peer_id: int, token: String, initial_state: Dictionary) -> Dictionary:
	_expire_rejoins()
	var player_state: Dictionary
	if _rejoin_cache.has(token):
		var cached: Dictionary = _rejoin_cache[token]
		player_state = (cached.get("state", {}) as Dictionary).duplicate(true)
		_rejoin_cache.erase(token)
	else:
		player_state = _new_player_state(initial_state, token)
	player_state["token"] = token
	_server_players[peer_id] = player_state
	return _transport_state(player_state)


func on_peer_disconnected(peer_id: int, remote_state: Dictionary) -> void:
	if not _server_players.has(peer_id):
		return
	var player_state: Dictionary = _server_players[peer_id].duplicate(true)
	player_state["position"] = Vector2(remote_state.get("position", player_state.get("position", Vector2.ZERO)))
	player_state["facing"] = Vector2(remote_state.get("facing", player_state.get("facing", Vector2.LEFT)))
	var token := str(player_state.get("token", ""))
	if not token.is_empty():
		_rejoin_cache[token] = {"state": player_state, "expires_at": _now() + REJOIN_GRACE_SECONDS}
	_server_players.erase(peer_id)


func on_session_reset() -> void:
	if _session.is_host():
		_server_players.clear()
		_rejoin_cache.clear()
	else:
		_client_players.clear()
	_snapshot_timer = 0.0


func request_attack(skill: bool = false) -> bool:
	if not _session.call("is_duel_active"):
		return false
	var local_id := int(_session.call("get_local_peer_id"))
	var weapon_id := WeaponCatalog.equipped_weapon(_game)
	var player := _game.get_node_or_null("Player")
	if player != null:
		player.call("play_action", weapon_id)
	if _session.is_host():
		return _apply_attack(local_id, skill)
	rpc_id(1, "_rpc_request_attack", skill, weapon_id)
	return true


func request_dodge() -> bool:
	if not _session.call("is_duel_active"):
		return false
	var player := _game.get_node_or_null("Player")
	var cooldown_multiplier := EquipmentCatalog.equipment_dodge_cooldown_multiplier(_game.get("player_equipment"))
	if player == null or not bool(player.call("try_dodge", cooldown_multiplier)):
		return false
	var local_id := int(_session.call("get_local_peer_id"))
	if _session.is_host():
		return _apply_dodge(local_id)
	rpc_id(1, "_rpc_request_dodge")
	return true


func get_view() -> Dictionary:
	var states: Dictionary = _server_players if _session.is_host() else _client_players
	var local_id := int(_session.call("get_local_peer_id"))
	var other_id := int(_session.call("get_remote_peer_id")) if local_id == 1 else 1
	var own: Dictionary = states.get(local_id, {})
	var opponent: Dictionary = states.get(other_id, {})
	return {
		"active": bool(_session.call("is_duel_active")),
		"local_hp": int(own.get("hp", MAX_HEALTH)),
		"opponent_hp": int(opponent.get("hp", MAX_HEALTH)),
		"max_hp": MAX_HEALTH,
		"local_dodging": float(own.get("dodge_until", 0.0)) > _now(),
		"opponent_dodging": float(opponent.get("dodge_until", 0.0)) > _now(),
		"local_weapon": _safe_weapon_id(own.get("weapon", "")),
		"opponent_weapon": _safe_weapon_id(opponent.get("weapon", "")),
		"local_defense": EquipmentCatalog.total_defense(own.get("equipment", {})),
		"opponent_defense": EquipmentCatalog.total_defense(opponent.get("equipment", {})),
		"local_respawn_sequence": int(own.get("respawn_sequence", 0)),
		"opponent_respawn_sequence": int(opponent.get("respawn_sequence", 0)),
	}


func get_visual_state(peer_id: int) -> Dictionary:
	var states: Dictionary = _server_players if _session.is_host() else _client_players
	var state: Dictionary = states.get(peer_id, {})
	return {
		"dodging": float(state.get("dodge_until", 0.0)) > _now(),
		"hit_sequence": int(state.get("hit_sequence", 0)),
	}


func is_player_dodging(peer_id: int) -> bool:
	var state: Dictionary = _server_players.get(peer_id, {})
	return float(state.get("dodge_until", 0.0)) > _now()


func _process(delta: float) -> void:
	if _session.is_host():
		_expire_rejoins()
		if not _session.call("is_duel_active"):
			return
		_sync_server_positions()
		_snapshot_timer += delta
		if _snapshot_timer < 0.12:
			return
		_snapshot_timer = 0.0
		rpc("_rpc_duel_snapshot", _public_player_states())
		_session.call("refresh_ui")


func _new_player_state(initial_state: Dictionary, token: String) -> Dictionary:
	var position_value := Vector2(initial_state.get("position", Vector2.ZERO))
	return {
		"token": token,
		"hp": MAX_HEALTH,
		"position": position_value,
		"spawn": position_value,
		"facing": Vector2(initial_state.get("facing", Vector2.RIGHT)),
		"weapon": _safe_weapon_id(initial_state.get("weapon", "")),
		"equipment": EquipmentCatalog.normalize_equipment(initial_state.get("equipment", {})),
		"attack_ready_at": 0.0,
		"skill_ready_at": 0.0,
		"dodge_ready_at": 0.0,
		"dodge_until": 0.0,
		"invulnerable_until": 0.0,
		"hit_sequence": 0,
		"respawn_sequence": 0,
	}


func _transport_state(state: Dictionary) -> Dictionary:
	return {"position": Vector2(state.get("position", Vector2.ZERO)), "facing": Vector2(state.get("facing", Vector2.LEFT)), "weapon": _safe_weapon_id(state.get("weapon", "")), "equipment": EquipmentCatalog.normalize_equipment(state.get("equipment", {}))}


func _sync_server_positions() -> void:
	for peer_variant in _server_players.keys():
		var peer_id := int(peer_variant)
		var network_state: Dictionary = _session.call("get_authoritative_player_state", peer_id)
		if network_state.is_empty():
			continue
		var state: Dictionary = _server_players[peer_id]
		state["position"] = Vector2(network_state.get("position", state.get("position", Vector2.ZERO)))
		state["facing"] = Vector2(network_state.get("facing", state.get("facing", Vector2.LEFT)))
		state["weapon"] = _safe_weapon_id(network_state.get("weapon", ""))
		state["equipment"] = EquipmentCatalog.normalize_equipment(network_state.get("equipment", state.get("equipment", {})))
		_server_players[peer_id] = state


func _public_player_states() -> Dictionary:
	var result := {}
	for peer_variant in _server_players:
		var peer_id := int(peer_variant)
		var state: Dictionary = _server_players[peer_id]
		result[peer_id] = {
			"hp": int(state.get("hp", MAX_HEALTH)),
			"position": Vector2(state.get("position", Vector2.ZERO)),
			"spawn": Vector2(state.get("spawn", Vector2.ZERO)),
			"weapon": _safe_weapon_id(state.get("weapon", "")),
			"equipment": EquipmentCatalog.normalize_equipment(state.get("equipment", {})),
			"dodge_until": float(state.get("dodge_until", 0.0)),
			"hit_sequence": int(state.get("hit_sequence", 0)),
			"respawn_sequence": int(state.get("respawn_sequence", 0)),
		}
	return result


func _apply_attack(attacker_id: int, skill: bool) -> bool:
	var target_id := int(_session.call("get_remote_peer_id")) if attacker_id == 1 else 1
	if not _server_players.has(attacker_id) or not _server_players.has(target_id):
		return false
	var now := _now()
	var attacker: Dictionary = _server_players[attacker_id]
	var weapon_id := _safe_weapon_id(attacker.get("weapon", ""))
	var profile := _attack_profile(weapon_id, skill)
	var ready_key := "skill_ready_at" if skill else "attack_ready_at"
	var cooldown := float(profile.get("cooldown", SKILL_COOLDOWN if skill else ATTACK_COOLDOWN))
	if float(attacker.get(ready_key, 0.0)) > now:
		return false
	attacker[ready_key] = now + cooldown
	_server_players[attacker_id] = attacker
	var attacker_state: Dictionary = _session.call("get_authoritative_player_state", attacker_id)
	var target_state: Dictionary = _session.call("get_authoritative_player_state", target_id)
	if attacker_state.is_empty() or target_state.is_empty():
		return false
	var attacker_position := Vector2(attacker_state.get("position", Vector2.ZERO))
	var target_position := Vector2(target_state.get("position", Vector2.ZERO))
	var to_target := target_position - attacker_position
	var facing := Vector2(attacker_state.get("facing", Vector2.RIGHT)).normalized()
	var circular_skill := bool(profile.get("circular", false))
	var outside_arc := false
	if not circular_skill and to_target.length_squared() >= 0.1:
		outside_arc = facing.dot(to_target.normalized()) < ATTACK_ARC_DOT
	if to_target.length() > float(profile.get("range", ATTACK_RANGE)) or to_target.length_squared() < 0.1 or outside_arc:
		_report(attacker_id, "O golpe PvP não alcançou o rival; aproxime-se e vire na direção dele.")
		return false
	var target: Dictionary = _server_players[target_id]
	if float(target.get("dodge_until", 0.0)) > now:
		_report(attacker_id, "O rival esquivou do seu golpe.")
		_report(target_id, "Esquiva perfeita: o golpe não causou dano.")
		return false
	if float(target.get("invulnerable_until", 0.0)) > now:
		return false
	var raw_damage := int(profile.get("damage", 1))
	var damage := EquipmentCatalog.damage_taken(raw_damage, target.get("equipment", {}))
	var mitigated_damage := maxi(0, raw_damage - damage)
	target["hp"] = maxi(0, int(target.get("hp", MAX_HEALTH)) - damage)
	target["invulnerable_until"] = now + HIT_INVULNERABILITY
	target["hit_sequence"] = int(target.get("hit_sequence", 0)) + 1
	if int(target["hp"]) <= 0:
		target["hp"] = MAX_HEALTH
		target["position"] = Vector2(target.get("spawn", Vector2.ZERO))
		target["respawn_sequence"] = int(target.get("respawn_sequence", 0)) + 1
		target["invulnerable_until"] = now + 1.2
		_session.call("set_authoritative_player_position", target_id, target["position"])
		_report(target_id, "Você foi derrotado e voltou ao ponto de partida sem perder itens.")
		_report(attacker_id, "Rival derrotado; ele voltou ao início da sala.")
	else:
		var message := "Golpe recebido: %d/%d de vida." % [int(target["hp"]), MAX_HEALTH]
		if mitigated_damage > 0:
			message += " Equipamento reduziu %d de dano." % mitigated_damage
		_report(target_id, message)
		_report(attacker_id, "%s PvP confirmado: %d de dano." % [_attack_name(weapon_id, skill), damage])
	_server_players[target_id] = target
	return true


func _apply_dodge(peer_id: int) -> bool:
	if not _server_players.has(peer_id):
		return false
	var state: Dictionary = _server_players[peer_id]
	var now := _now()
	if float(state.get("dodge_ready_at", 0.0)) > now:
		return false
	var cooldown_multiplier := EquipmentCatalog.equipment_dodge_cooldown_multiplier(state.get("equipment", {}))
	state["dodge_ready_at"] = now + DODGE_COOLDOWN * cooldown_multiplier
	state["dodge_until"] = now + DODGE_WINDOW
	_server_players[peer_id] = state
	return true


func _attack_profile(weapon_id: String, skill: bool) -> Dictionary:
	var profile := {
		"cooldown": SKILL_COOLDOWN if skill else ATTACK_COOLDOWN,
		"range": ATTACK_RANGE,
		"damage": 2 if skill else 1,
		"circular": false,
	}
	if weapon_id == WeaponCatalog.SWORD:
		profile["damage"] = 3 if skill else WeaponCatalog.attack_damage(weapon_id)
	elif weapon_id == WeaponCatalog.HAMMER:
		profile["cooldown"] = HAMMER_SKILL_COOLDOWN if skill else WeaponCatalog.attack_cooldown(weapon_id)
		profile["range"] = HAMMER_SKILL_RANGE if skill else WeaponCatalog.attack_reach(weapon_id)
		profile["damage"] = HAMMER_SKILL_DAMAGE if skill else WeaponCatalog.attack_damage(weapon_id)
		profile["circular"] = skill
	return profile


func _attack_name(weapon_id: String, skill: bool) -> String:
	if weapon_id == WeaponCatalog.HAMMER:
		return "Impacto circular do martelo" if skill else "Martelo"
	if weapon_id == WeaponCatalog.SWORD:
		return "Habilidade da espada" if skill else "Espada"
	return "Golpe"


func _safe_weapon_id(value: Variant) -> String:
	var weapon_id := str(value)
	return weapon_id if WeaponCatalog.WEAPONS.has(weapon_id) else ""


func _report(peer_id: int, message: String) -> void:
	if peer_id == int(_session.call("get_local_peer_id")):
		_game.set("status_message", message)
	else:
		rpc_id(peer_id, "_rpc_duel_feedback", message)
	_session.call("refresh_ui")


func _expire_rejoins() -> void:
	var now := _now()
	for token_variant in _rejoin_cache.keys():
		var token := str(token_variant)
		if float((_rejoin_cache[token] as Dictionary).get("expires_at", 0.0)) <= now:
			_rejoin_cache.erase(token)


func _now() -> float:
	return float(Time.get_ticks_msec()) / 1000.0


@rpc("any_peer", "call_remote", "reliable")
func _rpc_request_attack(skill: bool, weapon_id: String) -> void:
	var sender_id := multiplayer.get_remote_sender_id()
	if not multiplayer.is_server() or sender_id != int(_session.call("get_remote_peer_id")):
		return
	if not weapon_id.is_empty() and not WeaponCatalog.WEAPONS.has(weapon_id):
		_report(sender_id, "Arma PvP inválida; use uma arma conhecida.")
		return
	if _server_players.has(sender_id):
		var state: Dictionary = _server_players[sender_id]
		state["weapon"] = weapon_id
		_server_players[sender_id] = state
	_apply_attack(sender_id, skill)


@rpc("any_peer", "call_remote", "reliable")
func _rpc_request_dodge() -> void:
	if multiplayer.is_server() and multiplayer.get_remote_sender_id() == int(_session.call("get_remote_peer_id")):
		_apply_dodge(multiplayer.get_remote_sender_id())


@rpc("authority", "call_remote", "reliable")
func _rpc_duel_feedback(message: String) -> void:
	_game.set("status_message", message)


@rpc("authority", "call_remote", "unreliable_ordered")
func _rpc_duel_snapshot(states: Dictionary) -> void:
	var local_id := int(_session.call("get_local_peer_id"))
	var previous: Dictionary = _client_players.get(local_id, {})
	var current: Dictionary = states.get(local_id, {})
	_client_players = states.duplicate(true)
	if current.is_empty():
		return
	var respawn_changed := previous.is_empty() or int(previous.get("respawn_sequence", 0)) != int(current.get("respawn_sequence", 0))
	if respawn_changed:
		_session.call("set_local_player_position", Vector2(current.get("position", Vector2.ZERO)))
	_session.call("refresh_ui")
