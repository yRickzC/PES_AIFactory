extends SceneTree

const PvpSessionScript = preload("res://scripts/pvp_session.gd")
const SmokeGameScript = preload("res://tests/pvp_smoke_game.gd")


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 4:
		quit(2)
		return
	var role := str(args[0])
	var port := int(args[1])
	var result_path := str(args[2])
	var ready_path := str(args[3])
	var game := SmokeGameScript.new()
	game.name = "SmokeGame"
	root.add_child(game)
	var session := PvpSessionScript.new()
	session.name = "PvpSession"
	game.add_child(session)
	session.call("setup", game)
	if role == "host":
		_run_host(session, port, result_path, ready_path)
	elif role == "mismatch":
		game.set("world_seed", 84274)
		_run_mismatch(session, port, result_path, ready_path)
	else:
		_run_client(session, port, result_path, ready_path, game)


func _run_host(session: Node, port: int, result_path: String, ready_path: String) -> void:
	if not bool(session.call("start_host", port)):
		_write_result(result_path, {"started": false})
		quit(1)
		return
	_write_result(ready_path, {"ready": true})
	var deadline := Time.get_ticks_msec() + 7000
	while Time.get_ticks_msec() < deadline:
		var view: Dictionary = session.call("get_view")
		var remote: Dictionary = view.get("remote_players", {})
		if str(view.get("status", "")) == "connected" and not remote.is_empty():
			var guest: Dictionary = remote.values()[0]
			var position_value: Vector2 = guest.get("position", Vector2.ZERO)
			if position_value.x >= 185.0:
				var result := {"connected": true, "remote_players": remote.size(), "guest_x": position_value.x, "guest_y": position_value.y}
				_write_result(result_path, result)
				await create_timer(0.5).timeout
				session.call("leave_session")
				quit(0)
				return
		await create_timer(0.05).timeout
	_write_result(result_path, {"connected": false})
	session.call("leave_session")
	quit(1)


func _run_client(session: Node, port: int, result_path: String, ready_path: String, game: Node) -> void:
	var wait_deadline := Time.get_ticks_msec() + 2500
	while Time.get_ticks_msec() < wait_deadline and not FileAccess.file_exists(ready_path):
		await create_timer(0.05).timeout
	if not FileAccess.file_exists(ready_path) or not bool(session.call("join_host", "127.0.0.1", port)):
		_write_result(result_path, {"connected": false, "reason": "host_not_ready"})
		quit(1)
		return
	var deadline := Time.get_ticks_msec() + 6500
	var moved := false
	while Time.get_ticks_msec() < deadline:
		var view: Dictionary = session.call("get_view")
		if str(view.get("status", "")) == "connected":
			var player := game.get_node("Player") as Node2D
			if not moved:
				player.global_position = Vector2(190.0, 128.0)
				moved = true
			var remote: Dictionary = view.get("remote_players", {})
			if remote.has(1):
				var host: Dictionary = remote[1]
				var position_value: Vector2 = host.get("position", Vector2.ZERO)
				_write_result(result_path, {"connected": true, "saw_host": true, "host_x": position_value.x, "host_y": position_value.y})
				await create_timer(0.5).timeout
				session.call("leave_session")
				quit(0)
				return
		await create_timer(0.05).timeout
	_write_result(result_path, {"connected": false, "reason": "timeout"})
	session.call("leave_session")
	quit(1)


func _run_mismatch(session: Node, port: int, result_path: String, ready_path: String) -> void:
	var wait_deadline := Time.get_ticks_msec() + 2500
	while Time.get_ticks_msec() < wait_deadline and not FileAccess.file_exists(ready_path):
		await create_timer(0.05).timeout
	if not FileAccess.file_exists(ready_path) or not bool(session.call("join_host", "127.0.0.1", port)):
		_write_result(result_path, {"rejected": false, "reason": "host_not_ready"})
		quit(1)
		return
	var deadline := Time.get_ticks_msec() + 3000
	while Time.get_ticks_msec() < deadline:
		var view: Dictionary = session.call("get_view")
		if str(view.get("status", "")) == "error":
			var message := str(view.get("message", ""))
			_write_result(result_path, {"rejected": message.contains("seed"), "message": message})
			quit(0 if message.contains("seed") else 1)
			return
		await create_timer(0.05).timeout
	_write_result(result_path, {"rejected": false, "reason": "timeout"})
	session.call("leave_session")
	quit(1)


func _write_result(path: String, value: Dictionary) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(value))
		file.close()
