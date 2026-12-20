extends "res://scripts/pvp_session_transport.gd"

const PvpDuelScript = preload("res://scripts/pvp_duel.gd")

var _duel: Node


func setup(game: Node) -> void:
	super.setup(game)
	_duel = PvpDuelScript.new()
	_duel.name = "PvpDuel"
	add_child(_duel)
	_duel.call("setup", game, self)
	refresh_ui()


func is_duel_active() -> bool:
	return _session_status == "connected"


func open_panel() -> void:
	_set_panel_open(true)


func request_attack(skill: bool = false) -> bool:
	return bool(_duel.call("request_attack", skill)) if _duel != null else false


func request_dodge() -> bool:
	return bool(_duel.call("request_dodge")) if _duel != null else false


func _pvp_on_host_started() -> void:
	if _duel != null:
		_duel.call("on_host_started", _local_player_state())


func _pvp_on_peer_joined(peer_id: int, token: String, initial_state: Dictionary) -> Dictionary:
	return _duel.call("on_peer_joined", peer_id, token, initial_state) if _duel != null else initial_state


func _pvp_on_peer_disconnected(peer_id: int, remote_state: Dictionary) -> void:
	if _duel != null:
		_duel.call("on_peer_disconnected", peer_id, remote_state)


func _pvp_on_session_reset() -> void:
	if _duel != null:
		_duel.call("on_session_reset")
