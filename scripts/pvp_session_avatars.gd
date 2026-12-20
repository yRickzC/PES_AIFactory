extends Node

const RemoteAvatarScript = preload("res://scripts/pvp_remote_avatar.gd")

var _game: Node
var _avatars: Dictionary = {}


func setup(game: Node) -> void:
	_game = game


func sync(players: Dictionary, local_id: int, is_host: bool, remote_states: Dictionary, max_step: float) -> void:
	for peer_variant in players:
		var peer_id := int(peer_variant)
		var state: Dictionary = players[peer_variant]
		if peer_id == local_id:
			if not is_host:
				var local_player := _game.get_node_or_null("Player") as Node2D
				if local_player != null:
					var authority_position := Vector2(state.get("position", local_player.global_position))
					if local_player.global_position.distance_to(authority_position) > max_step:
						local_player.global_position = authority_position
			continue
		remote_states[peer_id] = state.duplicate(true)
		var avatar := _ensure_avatar(peer_id)
		avatar.call("set_network_state", Vector2(state.get("position", Vector2.ZERO)), Vector2(state.get("facing", Vector2.LEFT)), bool(state.get("dodging", false)), int(state.get("hit_sequence", 0)), str(state.get("weapon", "")))


func remove(peer_id: int) -> void:
	if not _avatars.has(peer_id):
		return
	var avatar: Node = _avatars[peer_id]
	_avatars.erase(peer_id)
	if is_instance_valid(avatar):
		avatar.queue_free()


func clear() -> void:
	for peer_variant in _avatars.keys():
		remove(int(peer_variant))


func _ensure_avatar(peer_id: int) -> Node2D:
	if _avatars.has(peer_id) and is_instance_valid(_avatars[peer_id]):
		return _avatars[peer_id]
	var avatar := Node2D.new()
	avatar.name = "PvpRemotePlayer%d" % peer_id
	avatar.set_script(RemoteAvatarScript)
	_game.add_child(avatar)
	_avatars[peer_id] = avatar
	return avatar
