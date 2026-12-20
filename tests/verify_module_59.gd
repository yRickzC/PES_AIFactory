extends "res://tests/verify_module_58.gd"


func _verify_core_29() -> bool:
	var port := 41000 + posmod(Time.get_ticks_usec(), 18000)
	var prefix := ProjectSettings.globalize_path("user://pvp_duel_%d" % OS.get_process_id())
	var control_path := prefix + "_control.json"
	var ready_path := prefix + "_ready.json"
	var host_path := prefix + "_host.json"
	var client_path := prefix + "_client.json"
	var files := [control_path, ready_path, host_path, client_path]
	for path in files:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	var commands := {"host": {"sequence": 0}, "client": {"sequence": 0}}
	_write_json(control_path, commands)
	var executable := OS.get_executable_path()
	var project_path := ProjectSettings.globalize_path("res://")
	var host_pid := _start_duel_agent(executable, project_path, "host", port, control_path, host_path, ready_path)
	if host_pid <= 0:
		return _pvp_duel_fail([], files, "não iniciou o anfitrião")
	if not await _wait_for_file(ready_path, 5000):
		return _pvp_duel_fail([host_pid], files, "anfitrião não abriu a sala")
	var client_pid := _start_duel_agent(executable, project_path, "client", port, control_path, client_path, ready_path)
	if client_pid <= 0:
		return _pvp_duel_fail([host_pid], files, "não iniciou o convidado")
	var pids := [host_pid, client_pid]
	if not await _wait_connected(host_path, 7000) or not await _wait_connected(client_path, 7000):
		return _pvp_duel_fail(pids, files, "os dois jogadores não conectaram")
	await create_timer(0.3).timeout
	var move_away := _send_command(control_path, commands, "client", "move_away")
	if not await _wait_action(client_path, move_away, 1000):
		return _pvp_duel_fail(pids, files, "o teste de alcance não moveu o convidado")
	if not await _wait_remote_x(host_path, 190.0, 1500):
		return _pvp_duel_fail(pids, files, "a posição distante não sincronizou host=%s client=%s" % [_read_status(host_path), _read_status(client_path)])
	var long_attack := _send_command(control_path, commands, "host", "attack")
	if not await _wait_action(host_path, long_attack, 1000):
		return _pvp_duel_fail(pids, files, "o anfitrião não testou o limite de alcance")
	await create_timer(0.1).timeout
	if int(_read_status(client_path).get("duel", {}).get("local_hp", -1)) != 6:
		return _pvp_duel_fail(pids, files, "um golpe fora do alcance causou dano")
	move_away = _send_command(control_path, commands, "client", "move_near")
	if not await _wait_action(client_path, move_away, 1000):
		return _pvp_duel_fail(pids, files, "o convidado não voltou ao alcance")
	await create_timer(0.25).timeout
	var face_sequence := _send_command(control_path, commands, "host", "face_left")
	if not await _wait_action(host_path, face_sequence, 1000):
		return _pvp_duel_fail(pids, files, "o anfitrião não virou para longe")
	var facing_attack := _send_command(control_path, commands, "host", "attack")
	if not await _wait_action(host_path, facing_attack, 1000):
		return _pvp_duel_fail(pids, files, "o anfitrião não testou a orientação")
	await create_timer(0.1).timeout
	if int(_read_status(client_path).get("duel", {}).get("local_hp", -1)) != 6:
		return _pvp_duel_fail(pids, files, "um golpe virado para longe causou dano")
	var face_back := _send_command(control_path, commands, "host", "face_right")
	if not await _wait_action(host_path, face_back, 1000):
		return _pvp_duel_fail(pids, files, "o anfitrião não voltou a mirar no rival")
	await create_timer(0.5).timeout
	var dodge_sequence := _send_command(control_path, commands, "client", "dodge")
	if not await _wait_action(client_path, dodge_sequence, 1500):
		return _pvp_duel_fail(pids, files, "o convidado não iniciou a esquiva")
	if not await _wait_duel_bool(host_path, "opponent_dodging", true, 1200):
		return _pvp_duel_fail(pids, files, "a esquiva não chegou ao anfitrião")
	var dodge_attack := _send_command(control_path, commands, "host", "attack_after_dodge")
	if not await _wait_action(host_path, dodge_attack, 800):
		return _pvp_duel_fail(pids, files, "o anfitrião não testou o golpe durante a esquiva")
	await create_timer(0.32).timeout
	if int(_read_status(host_path).get("duel", {}).get("opponent_hp", -1)) != 6:
		return _pvp_duel_fail(pids, files, "o golpe durante a esquiva causou dano")
	await create_timer(0.22).timeout
	var host_attack := _send_command(control_path, commands, "host", "attack_skill")
	if not await _wait_duel_number(client_path, "local_hp", 3, 1800):
		return _pvp_duel_fail(pids, files, "a habilidade da espada não causou o dano previsto")
	var client_attack := _send_command(control_path, commands, "client", "attack")
	if not await _wait_duel_number(host_path, "local_hp", 4, 1800):
		return _pvp_duel_fail(pids, files, "o contra-ataque não reduziu a vida do anfitrião")
	var invalid_weapon := _send_command(control_path, commands, "host", "check_invalid_weapon")
	if not await _wait_action(host_path, invalid_weapon, 1000) or not bool(_read_status(host_path).get("last_action", {}).get("accepted", false)):
		return _pvp_duel_fail(pids, files, "o anfitrião aceitou uma arma ou dano adulterado")
	var invalid_equipment := _send_command(control_path, commands, "host", "check_invalid_equipment")
	if not await _wait_action(host_path, invalid_equipment, 1000) or not bool(_read_status(host_path).get("last_action", {}).get("accepted", false)):
		return _pvp_duel_fail(pids, files, "o anfitrião aceitou equipamento incompatível, duplicado ou estatísticas adulteradas")
	var equip_hammer := _send_command(control_path, commands, "client", "equip_hammer")
	if not await _wait_action(client_path, equip_hammer, 1000):
		return _pvp_duel_fail(pids, files, "o convidado não selecionou o martelo")
	var short_attack := _send_command(control_path, commands, "client", "attack")
	if not await _wait_action(client_path, short_attack, 1000) or not await _wait_duel_string(host_path, "opponent_weapon", "stone_hammer", 1000):
		return _pvp_duel_fail(pids, files, "o martelo não tentou seu alcance curto")
	if not await _wait_status_string(host_path, "remote_weapon_visual", "stone_hammer", 1000):
		return _pvp_duel_fail(pids, files, "o martelo equipado não apareceu na mão do rival")
	await create_timer(0.12).timeout
	if int(_read_status(host_path).get("duel", {}).get("local_hp", -1)) != 4:
		return _pvp_duel_fail(pids, files, "o ataque curto do martelo atingiu fora do alcance")
	var move_close := _send_command(control_path, commands, "client", "move_close")
	if not await _wait_action(client_path, move_close, 1000):
		return _pvp_duel_fail(pids, files, "o convidado não se aproximou para usar o martelo")
	await create_timer(0.85).timeout
	var hammer_attack := _send_command(control_path, commands, "client", "attack")
	if not await _wait_action(client_path, hammer_attack, 1000) or not await _wait_duel_number(host_path, "local_hp", 1, 1800):
		return _pvp_duel_fail(pids, files, "o ataque básico do martelo não aplicou o dano previsto")
	await create_timer(0.8).timeout
	var face_away := _send_command(control_path, commands, "client", "face_right")
	if not await _wait_action(client_path, face_away, 1000):
		return _pvp_duel_fail(pids, files, "o convidado não virou para testar o impacto circular")
	var hammer_skill := _send_command(control_path, commands, "client", "attack_skill")
	if not await _wait_action(client_path, hammer_skill, 1000) or not await _wait_duel_number(host_path, "local_respawn_sequence", 1, 1800):
		return _pvp_duel_fail(pids, files, "o impacto circular do martelo não acertou sem orientação frontal")
	var hammer_result := _read_status(client_path)
	if str(hammer_result.get("duel", {}).get("local_weapon", "")) != "stone_hammer":
		return _pvp_duel_fail(pids, files, "o cliente não recebeu o estado de arma equipada")
	var restore_distance := _send_command(control_path, commands, "client", "move_near")
	if not await _wait_action(client_path, restore_distance, 1000):
		return _pvp_duel_fail(pids, files, "o convidado não restaurou a distância para o teste de reconexão")
	await create_timer(0.2).timeout
	_send_command(control_path, commands, "client", "leave")
	if not await _wait_status(client_path, "offline", 1500) or not await _wait_status(host_path, "hosting", 2500):
		return _pvp_duel_fail(pids, files, "a sala não sobreviveu à desconexão")
	var rejoin_sequence := _send_command(control_path, commands, "client", "rejoin")
	if not await _wait_action(client_path, rejoin_sequence, 1200) or not await _wait_connected(client_path, 4000):
		return _pvp_duel_fail(pids, files, "o cliente não retornou à sala")
	if not await _wait_duel_number(client_path, "local_hp", 3, 2500):
		return _pvp_duel_fail(pids, files, "a vida temporária não foi restaurada")
	if int(_read_status(client_path).get("sword", 0)) != 1 or int(_read_status(client_path).get("hammer", 0)) != 1 or str(_read_status(client_path).get("duel", {}).get("local_weapon", "")) != "stone_hammer":
		return _pvp_duel_fail(pids, files, "a reconexão alterou o inventário")
	var equip_armor := _send_command(control_path, commands, "client", "equip_armor")
	if not await _wait_action(client_path, equip_armor, 1000) or not await _wait_duel_number(client_path, "local_defense", 6, 1800) or not await _wait_duel_number(host_path, "opponent_defense", 6, 1800):
		return _pvp_duel_fail(pids, files, "armadura completa e broche não sincronizaram como defesa validada")
	var impulse_dodge := _send_command(control_path, commands, "client", "dodge")
	if not await _wait_action(client_path, impulse_dodge, 1000) or not await _wait_duel_bool(host_path, "opponent_dodging", true, 1000):
		return _pvp_duel_fail(pids, files, "o amuleto de impulso não ativou a primeira esquiva")
	await create_timer(0.75).timeout
	var chained_dodge := _send_command(control_path, commands, "client", "dodge")
	if not await _wait_action(client_path, chained_dodge, 1000) or not await _wait_duel_bool(host_path, "opponent_dodging", true, 1000):
		return _pvp_duel_fail(pids, files, "a recarga reduzida não permitiu repetir a esquiva")
	var host_hammer := _send_command(control_path, commands, "host", "equip_hammer")
	if not await _wait_action(host_path, host_hammer, 1000):
		return _pvp_duel_fail(pids, files, "o anfitrião não selecionou o martelo para testar mitigação combinada")
	await create_timer(0.8).timeout
	_send_command(control_path, commands, "host", "attack_skill")
	if not await _wait_duel_number(client_path, "local_hp", 2, 1800) or not str(_read_status(client_path).get("message", "")).contains("Equipamento reduziu 3 de dano"):
		return _pvp_duel_fail(pids, files, "a armadura não mitigou dano ou não mostrou o feedback")
	await create_timer(1.0).timeout
	var host_sword := _send_command(control_path, commands, "host", "equip_sword")
	if not await _wait_action(host_path, host_sword, 1000):
		return _pvp_duel_fail(pids, files, "o anfitrião não voltou à espada para testar a defesa básica")
	var basic_attack := _send_command(control_path, commands, "host", "attack")
	if not await _wait_action(host_path, basic_attack, 1000) or not await _wait_duel_number(client_path, "local_hp", 1, 1800):
		return _pvp_duel_fail(pids, files, "a proteção alterou o dano básico inesperadamente")
	await create_timer(1.0).timeout
	_send_command(control_path, commands, "host", "attack")
	if not await _wait_duel_number(client_path, "local_respawn_sequence", 1, 1800):
		return _pvp_duel_fail(pids, files, "a derrota não acionou retorno ao ponto inicial")
	var respawn_client := _read_status(client_path)
	var final_client := respawn_client.duplicate(true)
	var passed := int(respawn_client.get("duel", {}).get("local_hp", -1)) == 6 and absf(float(respawn_client.get("x", 0.0)) - 176.0) < 2.0 and int(respawn_client.get("sword", 0)) == 1
	await create_timer(1.3).timeout
	_send_command(control_path, commands, "host", "attack")
	if not await _wait_duel_number(client_path, "local_hp", 5, 1800):
		return _pvp_duel_fail(pids, files, "não preparou o estado para expiração do retorno")
	_send_command(control_path, commands, "client", "leave")
	if not await _wait_status(host_path, "hosting", 2500):
		return _pvp_duel_fail(pids, files, "a sala fechou antes de expirar o retorno")
	var expire_sequence := _send_command(control_path, commands, "host", "expire_cache")
	if not await _wait_action(host_path, expire_sequence, 1000) or not bool(_read_status(host_path).get("last_action", {}).get("accepted", false)):
		return _pvp_duel_fail(pids, files, "o prazo de retorno não removeu o estado expirado")
	var final_rejoin := _send_command(control_path, commands, "client", "rejoin")
	if not await _wait_action(client_path, final_rejoin, 1200) or not await _wait_connected(client_path, 4000):
		return _pvp_duel_fail(pids, files, "a sessão não aceitou uma nova conexão após expirar o retorno")
	if not await _wait_duel_number(client_path, "local_hp", 6, 2000):
		return _pvp_duel_fail(pids, files, "a reconexão expirada restaurou vida antiga")
	final_client = _read_status(client_path)
	passed = passed and int(final_client.get("duel", {}).get("local_hp", -1)) == 6 and int(final_client.get("sword", 0)) == 1 and int(final_client.get("hammer", 0)) == 1
	_kill_processes(pids)
	_remove_files(files)
	return _expect(passed, "Update 0.97: PvP armor and guard brooch mitigate damage on the host while weapon combat, reconnect and equipment state remain stable. respawn=%s client=%s" % [respawn_client, final_client])


func _start_duel_agent(executable: String, project_path: String, role: String, port: int, control_path: String, status_path: String, ready_path: String) -> int:
	var args: Array[String] = ["--headless", "--path", project_path, "--script", "res://tests/pvp_duel_agent.gd", "--", role, str(port), control_path, status_path, ready_path]
	return OS.create_process(executable, args)


func _send_command(control_path: String, commands: Dictionary, role: String, action: String) -> int:
	var command: Dictionary = commands[role].duplicate(true)
	command["sequence"] = int(command.get("sequence", 0)) + 1
	command["action"] = action
	commands[role] = command
	_write_json(control_path, commands)
	return int(command["sequence"])


func _wait_for_file(path: String, timeout_ms: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if FileAccess.file_exists(path):
			return true
		await create_timer(0.05).timeout
	return FileAccess.file_exists(path)


func _wait_connected(path: String, timeout_ms: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		var status := _read_status(path)
		if str(status.get("status", "")) == "connected" and bool(status.get("duel", {}).get("active", false)):
			return true
		await create_timer(0.05).timeout
	return false


func _wait_status(path: String, expected: String, timeout_ms: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if str(_read_status(path).get("status", "")) == expected:
			return true
		await create_timer(0.05).timeout
	return false


func _wait_duel_number(path: String, key: String, expected: int, timeout_ms: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if int(_read_status(path).get("duel", {}).get(key, -1)) == expected:
			return true
		await create_timer(0.05).timeout
	return false


func _wait_duel_bool(path: String, key: String, expected: bool, timeout_ms: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if bool(_read_status(path).get("duel", {}).get(key, false)) == expected:
			return true
		await create_timer(0.025).timeout
	return false


func _wait_duel_string(path: String, key: String, expected: String, timeout_ms: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if str(_read_status(path).get("duel", {}).get(key, "")) == expected:
			return true
		await create_timer(0.025).timeout
	return false


func _wait_status_string(path: String, key: String, expected: String, timeout_ms: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if str(_read_status(path).get(key, "")) == expected:
			return true
		await create_timer(0.025).timeout
	return false


func _wait_action(path: String, sequence: int, timeout_ms: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if int(_read_status(path).get("last_action", {}).get("sequence", 0)) == sequence:
			return true
		await create_timer(0.04).timeout
	return false


func _wait_remote_x(path: String, minimum: float, timeout_ms: int) -> bool:
	var deadline := Time.get_ticks_msec() + timeout_ms
	while Time.get_ticks_msec() < deadline:
		if float(_read_status(path).get("remote_x", -1.0)) >= minimum:
			return true
		await create_timer(0.04).timeout
	return false


func _read_status(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


func _write_json(path: String, value: Dictionary) -> void:
	var temporary_path := "%s.%d.tmp" % [path, OS.get_process_id()]
	var file := FileAccess.open(temporary_path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(value))
		file.close()
		DirAccess.rename_absolute(temporary_path, path)


func _pvp_duel_fail(pids: Array, files: Array, message: String) -> bool:
	_kill_processes(pids)
	_remove_files(files)
	return _expect(false, "PvP duel: " + message)


func _kill_processes(pids: Array) -> void:
	for pid_variant in pids:
		var pid := int(pid_variant)
		if pid > 0 and OS.is_process_running(pid):
			OS.kill(pid)


func _remove_files(files: Array) -> void:
	for path_variant in files:
		var path := str(path_variant)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
