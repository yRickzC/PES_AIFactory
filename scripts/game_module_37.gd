extends "res://scripts/game_module_36.gd"


func _on_mobile_action(action: String) -> void:
	if action == "npc_work":
		_toggle_villager_work_contract()
		queue_redraw()
		_refresh_hud()
		return
	super._on_mobile_action(action)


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
