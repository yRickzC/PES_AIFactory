extends "res://scripts/game_module_36.gd"


func _on_mobile_action(action: String) -> void:
	if action == "npc_work":
		_toggle_villager_work_contract()
		queue_redraw()
		_refresh_hud()
		return
	if action.begins_with("npc_crew:"):
		_recruit_ship_crew(action.get_slice(":", 1))
		queue_redraw()
		_refresh_hud()
		return
	super._on_mobile_action(action)


func _villager_ship_crew_status(villager_id: String) -> String:
	if not villagers.has(villager_id):
		return "Morador não encontrado."
	var villager: Dictionary = villagers[villager_id]
	var role := str(villager.get("role", ""))
	if not ["blacksmith", "farmer"].has(role):
		return "Este ofício ainda não tem um posto orbital."
	if bool(villager.get("hostile", false)) or bool(villager.get("threatened", false)):
		return "O morador não aceita embarcar enquanto estiver hostil ou ameaçado."
	if str(villager.get("request_state", "")) != "complete" or int(villager.get("relationship", 0)) < 20:
		return "Complete o pedido e alcance relação 20 antes de convidar este morador."
	if ship_orbital:
		return "Convide a tripulação antes de lançar a nave."
	if not orbital_survey_unlocked:
		return "Lance o satélite de levantamento antes de preparar a tripulação."
	var counts: Dictionary = _ship_stats()["counts"]
	if int(counts.get("crew_quarters", 0)) < 1:
		return "Instale um alojamento na nave para abrir uma vaga."
	if role == "blacksmith" and int(counts.get("orbital_foundry", 0)) < 1:
		return "Instale uma fundição orbital para o ferreiro trabalhar."
	if role == "farmer" and int(counts.get("hydroponics", 0)) < 1:
		return "Instale hidroponia orbital para o fazendeiro trabalhar."
	if int(counts.get("cargo_hold", 0)) < 1:
		return "Instale um porão de carga para guardar os materiais e produtos."
	if ship_crew.size() >= mini(MAX_SHIP_CREW, int(counts.get("crew_quarters", 0))):
		return "A tripulação e as vagas de alojamento estão completas."
	for member in ship_crew:
		if str(member.get("id", "")) == villager_id:
			return "Este morador já está na tripulação."
		if str(member.get("role", "")) == role:
			return "A nave já tem um %s para este posto." % ("ferreiro" if role == "blacksmith" else "fazendeiro")
	return "Pronto: este morador pode embarcar e operar seu posto orbital."


func _recruit_ship_crew(villager_id: String) -> void:
	var crew_status := _villager_ship_crew_status(villager_id)
	if not crew_status.begins_with("Pronto:"):
		status_message = crew_status
		return
	var villager: Dictionary = villagers[villager_id]
	var role := str(villager.get("role", "blacksmith"))
	ship_crew.append({"id": villager_id, "name": str(villager.get("name", "Tripulante")), "role": role, "species_name": str(villager.get("species_name", "Espécie nativa"))})
	villagers.erase(villager_id)
	for cell_variant in city_buildings.keys():
		var cell: Vector2i = cell_variant
		var home: Dictionary = city_buildings[cell]
		if str(home.get("resident_id", "")) == villager_id:
			home["resident_id"] = ""
			home["vacant_since_day"] = world_day_count
			city_buildings[cell] = home
	status_message = "%s embarcou para operar a %s orbital." % [str(villager.get("name", "O morador")), "fundição" if role == "blacksmith" else "hidroponia"]
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("refresh")


func _villager_work_contract_status(villager_id: String) -> String:
	if not villagers.has(villager_id):
		return "Morador não encontrado."
	var villager: Dictionary = villagers[villager_id]
	var role := str(villager.get("role", ""))
	if not ["blacksmith", "farmer"].has(role):
		return "Este ofício ainda não tem um posto automatizado."
	var assigned: Vector2i = villager.get("job_building_cell", Vector2i(-1, -1))
	if assigned.x >= 0 and assigned.y >= 0 and buildings.has(assigned):
		return "Contrato ativo: %s em %d,%d; trabalha durante o expediente." % [_building_name(str(buildings[assigned].get("kind", "posto"))), assigned.x, assigned.y]
	if bool(villager.get("hostile", false)) or bool(villager.get("threatened", false)):
		return "Contrato bloqueado enquanto o morador estiver hostil ou ameaçado."
	if str(villager.get("request_state", "")) != "complete":
		return "Complete o pedido deste morador para liberar o contrato."
	if int(villager.get("relationship", 0)) < 20:
		return "Relação %d/20: ajude o morador para liberar o contrato." % int(villager.get("relationship", 0))
	var job_cell := _nearest_free_smelter(villager) if role == "blacksmith" else _nearest_free_farm_plot(villager)
	if job_cell.x < 0:
		return "Nenhum %s livre e acessível perto do posto deste morador." % ("fundidora" if role == "blacksmith" else "canteiro")
	return "Posto livre: %s em %d,%d. Pronto para contratar." % [_building_name(str(buildings[job_cell].get("kind", "posto"))), job_cell.x, job_cell.y]
