extends "res://tests/verify_module_57.gd"


func _verify_core_28() -> bool:
	var port := 40000 + posmod(Time.get_ticks_usec(), 20000)
	var prefix := ProjectSettings.globalize_path("user://pvp_pair_%d" % OS.get_process_id())
	var ready_path := prefix + "_ready.json"
	var mismatch_path := prefix + "_mismatch.json"
	var host_path := prefix + "_host.json"
	var client_path := prefix + "_client.json"
	for path in [ready_path, mismatch_path, host_path, client_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	var executable := OS.get_executable_path()
	var project_path := ProjectSettings.globalize_path("res://")
	var common_args: Array[String] = ["--headless", "--path", project_path, "--script", "res://tests/pvp_network_agent.gd", "--", "", str(port), "", ready_path]
	var host_args := common_args.duplicate()
	host_args[6] = "host"
	host_args[8] = host_path
	var host_pid := OS.create_process(executable, host_args)
	if host_pid <= 0:
		return _expect(false, "Update 0.87: Godot não iniciou o processo anfitrião de rede.")
	var ready_deadline := Time.get_ticks_msec() + 5000
	while Time.get_ticks_msec() < ready_deadline and not FileAccess.file_exists(ready_path):
		await create_timer(0.05).timeout
	if not FileAccess.file_exists(ready_path):
		return _expect(false, "Update 0.87: o anfitrião não abriu a porta local.")
	var mismatch_args := common_args.duplicate()
	mismatch_args[6] = "mismatch"
	mismatch_args[8] = mismatch_path
	var mismatch_pid := OS.create_process(executable, mismatch_args)
	if mismatch_pid <= 0:
		OS.kill(host_pid)
		return _expect(false, "Update 0.87: Godot não iniciou o processo de seed incompatível.")
	var mismatch_deadline := Time.get_ticks_msec() + 4500
	while Time.get_ticks_msec() < mismatch_deadline and not FileAccess.file_exists(mismatch_path):
		await create_timer(0.05).timeout
	var client_args := common_args.duplicate()
	client_args[6] = "client"
	client_args[8] = client_path
	var client_pid := OS.create_process(executable, client_args)
	if client_pid <= 0:
		OS.kill(host_pid)
		return _expect(false, "Update 0.87: Godot não iniciou o processo convidado de rede.")
	var result_deadline := Time.get_ticks_msec() + 9000
	while Time.get_ticks_msec() < result_deadline and (not FileAccess.file_exists(host_path) or not FileAccess.file_exists(client_path)):
		await create_timer(0.05).timeout
	var host: Dictionary = _read_result(host_path)
	var mismatch: Dictionary = _read_result(mismatch_path)
	var client: Dictionary = _read_result(client_path)
	if OS.is_process_running(host_pid):
		OS.kill(host_pid)
	if OS.is_process_running(mismatch_pid):
		OS.kill(mismatch_pid)
	if OS.is_process_running(client_pid):
		OS.kill(client_pid)
	for path in [ready_path, mismatch_path, host_path, client_path]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	var host_ok := bool(host.get("connected", false)) and int(host.get("remote_players", 0)) == 1 and float(host.get("guest_x", 0.0)) >= 185.0
	var client_ok := bool(client.get("connected", false)) and bool(client.get("saw_host", false)) and float(client.get("host_x", 0.0)) == 128.0
	return _expect(bool(mismatch.get("rejected", false)) and host_ok and client_ok, "Update 0.87: rejeitar seed diferente e trocar handshake/posição entre dois peers. mismatch=%s host=%s client=%s." % [mismatch, host, client])


func _read_result(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}
