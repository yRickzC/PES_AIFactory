extends Node

signal state_changed(view: Dictionary)

const DEFAULT_PORT: int = 8910
const PROTOCOL_VERSION: int = 4
const SYNC_INTERVAL: float = 0.08
const MAX_POSITION_STEP: float = 80.0
const WORLD_PIXEL_SIZE: float = 2560.0
const WeaponCatalog = preload("res://scripts/player_weapon_catalog.gd")
const EquipmentCatalog = preload("res://scripts/player_equipment_catalog.gd")
const SessionUIScript = preload("res://scripts/pvp_session_ui.gd")
const SessionUtils = preload("res://scripts/pvp_session_utils.gd")
const AvatarSyncScript = preload("res://scripts/pvp_session_avatars.gd")

var _game: Node
var _ui: CanvasLayer
var _session_status: String = "offline"
var _status_message: String = "Nenhuma sala ativa."
var _is_host: bool = false
var _accepted_peer_id: int = 0
var _sync_timer: float = 0.0
var _session_context: Dictionary = {}
var _remote_states: Dictionary = {}
var _avatar_sync: Node
var _rejoin_token: String = ""


func setup(game: Node) -> void:
	_game = game
	_avatar_sync = Node.new()
	_avatar_sync.name = "PvpAvatarSync"
	_avatar_sync.set_script(AvatarSyncScript)
	add_child(_avatar_sync)
	_avatar_sync.call("setup", _game)
	var token_rng := RandomNumberGenerator.new()
	token_rng.randomize()
	_rejoin_token = "%d_%d" % [Time.get_ticks_usec(), token_rng.randi()]
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	_ui = SessionUIScript.new()
	_ui.name = "PvpSessionUI"
	add_child(_ui)
	_ui.action_requested.connect(_on_ui_action)
	_ui.call("setup", _game, self)
	_set_status("offline", "PvP direto · 2 pessoas · rede local.")


func start_host(port: int = DEFAULT_PORT) -> bool:
	if OS.has_feature("web"):
		_set_status("error", "O navegador não pode hospedar a sala. Use Windows ou Android como anfitrião.")
		return false
	if port < 1024 or port > 65535:
		_set_status("error", "Escolha uma porta entre 1024 e 65535.")
		return false
	_leave_transport()
	var peer := WebSocketMultiplayerPeer.new()
	var error := peer.create_server(port, "*")
	if error != OK:
		_set_status("error", "Não foi possível abrir a porta %d (erro %d)." % [port, error])
		return false
	multiplayer.multiplayer_peer = peer
	_is_host = true
	_session_context = _context()
	_accepted_peer_id = 0
	_remote_states.clear()
	_set_status("hosting", "Sala aberta na porta %d. Compartilhe seu IP local." % port)
	_pvp_on_host_started()
	return true


func join_host(address: String, port: int = DEFAULT_PORT) -> bool:
	var host := address.strip_edges()
	if host.begins_with("ws://"):
		host = host.trim_prefix("ws://")
	if host.begins_with("wss://"):
		host = host.trim_prefix("wss://")
	if host.contains("/") or host.is_empty() or port < 1 or port > 65535:
		_set_status("error", "Informe um IP ou domínio e uma porta válida.")
		return false
	_leave_transport()
	var peer := WebSocketMultiplayerPeer.new()
	var scheme := "wss" if OS.has_feature("web") and SessionUtils.browser_page_is_secure() else "ws"
	var error := peer.create_client("%s://%s:%d" % [scheme, host, port])
	if error != OK:
		_set_status("error", "Não foi possível conectar (%d)." % error)
		return false
	multiplayer.multiplayer_peer = peer
	_is_host = false
	_session_context = _context()
	_accepted_peer_id = 0
	_remote_states.clear()
	_set_status("connecting", "Conectando a %s:%d…" % [host, port])
	return true


func leave_session() -> void:
	_leave_transport()
	_set_status("offline", "Você saiu da sala.")


func close_panel() -> void:
	_set_panel_open(false)


func contains_ui_point(point: Vector2) -> bool:
	return _ui != null and bool(_ui.call("contains_screen_point", point))


func get_view() -> Dictionary:
	var states := _remote_states.duplicate(true)
	var duel_view: Dictionary = {}
	var duel := get_node_or_null("PvpDuel")
	if duel != null:
		duel_view = duel.call("get_view")
	return {
		"status": _session_status,
		"message": _status_message,
		"is_host": _is_host,
		"peer_id": multiplayer.get_unique_id(),
		"connected": _session_status == "connected",
		"remote_players": states,
		"addresses": SessionUtils.local_addresses(),
		"port": DEFAULT_PORT,
		"web_secure_only": OS.has_feature("web") and SessionUtils.browser_page_is_secure(),
		"duel": duel_view,
	}


func _process(delta: float) -> void:
	if _session_status in ["hosting", "connected"] and not _session_context.is_empty() and _context() != _session_context:
		_leave_transport()
		_set_status("error", "A camada ou o corpo mudou; a sala foi encerrada para evitar mundos diferentes.")
		return
	if _session_status != "connected":
		return
	_sync_timer += delta
	if _sync_timer < SYNC_INTERVAL:
		return
	_sync_timer = 0.0
	if _is_host:
		if _accepted_peer_id <= 0:
			return
		_remote_states[ _accepted_peer_id ] = _remote_states.get(_accepted_peer_id, _default_remote_state())
		var players := {1: _with_duel_visual(1, _local_player_state())}
		players[_accepted_peer_id] = _with_duel_visual(_accepted_peer_id, _remote_states[_accepted_peer_id])
		_sync_remote_avatars(players)
		rpc("_rpc_session_snapshot", players)
	else:
		rpc_id(1, "_rpc_submit_player_state", _local_player_state())
	if _ui != null:
		_ui.call("refresh", get_view())


func _on_ui_action(action: String, payload: Dictionary = {}) -> void:
	match action:
		"host":
			start_host(int(payload.get("port", DEFAULT_PORT)))
		"join":
			join_host(str(payload.get("address", "")), int(payload.get("port", DEFAULT_PORT)))
		"leave":
			leave_session()
		"open":
			_set_panel_open(true)
		"close":
			_set_panel_open(false)
	if _ui != null:
		_ui.call("refresh", get_view())


func _set_panel_open(open: bool) -> void:
	if _game != null:
		_game.set("pvp_session_open", open)
	if _ui != null:
		_ui.call("set_panel_open", open)


func _context() -> Dictionary:
	var body_id := "home_planet"
	if bool(_game.get("ship_orbital")):
		body_id = str(_game.get("ship_current_body_id"))
	if str(_game.get("current_layer")) == "expedition":
		body_id = str(_game.get("planetary_expedition_body_id"))
	return {
		"protocol": PROTOCOL_VERSION,
		"seed": int(_game.get("world_seed")),
		"layer": str(_game.get("current_layer")),
		"body_id": body_id,
	}


func _local_player_state() -> Dictionary:
	var local_player := _game.get_node_or_null("Player") as Node2D
	if local_player == null:
		return {"position": Vector2.ZERO, "facing": Vector2.LEFT}
	return {
		"position": local_player.global_position,
		"facing": Vector2(local_player.get("look_direction")).normalized(),
		"weapon": WeaponCatalog.equipped_weapon(_game),
		"equipment": EquipmentCatalog.normalize_equipment(_game.get("player_equipment")),
	}


func _default_remote_state() -> Dictionary:
	var local := _local_player_state()
	return {"position": Vector2(local.get("position", Vector2.ZERO)) + Vector2(48.0, 0.0), "facing": Vector2.LEFT}


func _accept_remote_position(state: Dictionary, sender_id: int) -> Dictionary:
	var previous: Dictionary = _remote_states.get(sender_id, _default_remote_state())
	var previous_position := Vector2(previous.get("position", Vector2.ZERO))
	var requested := Vector2(state.get("position", previous_position))
	var candidate := previous_position.move_toward(requested, MAX_POSITION_STEP)
	var facing := Vector2(state.get("facing", Vector2.LEFT)).normalized()
	if facing.length_squared() < 0.1:
		facing = Vector2.LEFT
	if not Rect2(Vector2.ZERO, Vector2.ONE * WORLD_PIXEL_SIZE).has_point(candidate):
		candidate = previous_position
	if _game.has_method("is_walkable") and not bool(_game.call("is_walkable", candidate)):
		candidate = previous_position
	var weapon := str(state.get("weapon", ""))
	if not WeaponCatalog.WEAPONS.has(weapon):
		weapon = ""
	return {"position": candidate, "facing": facing, "weapon": weapon, "equipment": EquipmentCatalog.normalize_equipment(state.get("equipment", {}))}


func _with_duel_visual(peer_id: int, state: Dictionary) -> Dictionary:
	var result := state.duplicate(true)
	var duel := get_node_or_null("PvpDuel")
	if duel != null:
		result.merge(duel.call("get_visual_state", peer_id), true)
	return result


func get_local_peer_id() -> int:
	return multiplayer.get_unique_id()


func is_host() -> bool:
	return _is_host


func get_remote_peer_id() -> int:
	return _accepted_peer_id


func get_authoritative_player_state(peer_id: int) -> Dictionary:
	return _local_player_state() if peer_id == 1 else _remote_states.get(peer_id, {})


func set_authoritative_player_position(peer_id: int, position_value: Vector2) -> void:
	if peer_id == 1:
		var local_player := _game.get_node_or_null("Player") as Node2D
		if local_player != null:
			local_player.global_position = position_value
	else:
		var remote: Dictionary = _remote_states.get(peer_id, _default_remote_state())
		remote["position"] = position_value
		_remote_states[peer_id] = remote


func set_local_player_position(position_value: Vector2) -> void:
	var local_player := _game.get_node_or_null("Player") as Node2D
	if local_player != null:
		local_player.global_position = position_value


func _sync_remote_avatars(players: Dictionary) -> void:
	if _avatar_sync != null:
		_avatar_sync.call("sync", players, multiplayer.get_unique_id(), _is_host, _remote_states, MAX_POSITION_STEP)


func refresh_ui() -> void:
	if _ui != null:
		_ui.call("refresh", get_view())


func _pvp_on_host_started() -> void:
	pass


func _pvp_on_peer_joined(_peer_id: int, _token: String, initial_state: Dictionary) -> Dictionary:
	return initial_state


func _pvp_on_peer_disconnected(_peer_id: int, _remote_state: Dictionary) -> void:
	pass


func _pvp_on_session_reset() -> void:
	pass


func _set_status(status: String, message: String) -> void:
	_session_status = status
	_status_message = message
	state_changed.emit(get_view())
	if _ui != null:
		_ui.call("refresh", get_view())


func _leave_transport() -> void:
	_pvp_on_session_reset()
	var old_peer: MultiplayerPeer = multiplayer.multiplayer_peer
	if old_peer != null and not old_peer is OfflineMultiplayerPeer:
		old_peer.close()
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	if _avatar_sync != null:
		_avatar_sync.call("clear")
	_remote_states.clear()
	_accepted_peer_id = 0
	_is_host = false
	_sync_timer = 0.0
	_session_context.clear()


func _on_peer_connected(peer_id: int) -> void:
	if not _is_host:
		return
	if multiplayer.get_peers().size() > 1:
		multiplayer.multiplayer_peer.disconnect_peer(peer_id, true)
		_set_status("hosting", "A sala já tem dois jogadores.")
		return
	_status_message = "Jogador encontrado; validando protocolo e mundo…"
	if _ui != null:
		_ui.call("refresh", get_view())


func _on_peer_disconnected(peer_id: int) -> void:
	var remote_state: Dictionary = _remote_states.get(peer_id, {})
	_pvp_on_peer_disconnected(peer_id, remote_state)
	if _avatar_sync != null:
		_avatar_sync.call("remove", peer_id)
	_remote_states.erase(peer_id)
	if _is_host:
		_accepted_peer_id = 0
		_set_status("hosting", "O outro jogador saiu. A sala continua aberta.")


func _on_connected_to_server() -> void:
	_set_status("connecting", "Sala encontrada; conferindo o mundo…")
	var context := _context()
	rpc_id(1, "_rpc_request_session", PROTOCOL_VERSION, int(context["seed"]), str(context["layer"]), str(context["body_id"]), _rejoin_token)


func _on_connection_failed() -> void:
	_leave_transport()
	_set_status("error", "Conexão falhou. Confira IP, porta e rede local.")


func _on_server_disconnected() -> void:
	_leave_transport()
	_set_status("error", "O anfitrião encerrou a sala.")


@rpc("any_peer", "call_remote", "reliable")
func _rpc_request_session(protocol: int, seed: int, layer: String, body_id: String, token: String) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	var context := _context()
	var accepted := protocol == PROTOCOL_VERSION and seed == int(context["seed"]) and layer == str(context["layer"]) and body_id == str(context["body_id"]) and _accepted_peer_id == 0
	var reason := "Sala validada." if accepted else "Versão, seed ou corpo não coincidem; ou a sala está cheia."
	if accepted:
		_accepted_peer_id = sender
		_remote_states[sender] = _default_remote_state()
		_remote_states[sender] = _pvp_on_peer_joined(sender, token, _remote_states[sender])
		_set_status("connected", "Dois jogadores na sala local.")
	rpc_id(sender, "_rpc_join_result", accepted, reason, _local_player_state())


@rpc("authority", "call_remote", "reliable")
func _rpc_join_result(accepted: bool, reason: String, host_state: Dictionary) -> void:
	if not accepted:
		_leave_transport()
		_set_status("error", reason)
		return
	_remote_states[1] = host_state.duplicate(true)
	_sync_remote_avatars({1: host_state})
	_set_status("connected", "Conectado ao anfitrião. O mundo está sincronizado por seed.")


@rpc("any_peer", "call_remote", "unreliable_ordered")
func _rpc_submit_player_state(state: Dictionary) -> void:
	if not multiplayer.is_server() or multiplayer.get_remote_sender_id() != _accepted_peer_id:
		return
	_remote_states[_accepted_peer_id] = _accept_remote_position(state, _accepted_peer_id)


@rpc("authority", "call_remote", "unreliable_ordered")
func _rpc_session_snapshot(players: Dictionary) -> void:
	if _session_status != "connected":
		_set_status("connected", "Dois jogadores na sala local.")
	_sync_remote_avatars(players)
