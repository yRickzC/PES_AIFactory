extends "res://tests/verify_module_44.gd"


func _verify_core_15() -> bool:
	var game: Node = await _city_test_game()
	var ui: Node = game.get("game_ui")
	var panel: Node = ui.get("_npc_panel")
	var work_button: Button = panel.get("_work_button")
	var blacksmith_id := str(game.get("blacksmith_id"))
	var villagers: Dictionary = game.get("villagers")
	var blacksmith: Dictionary = villagers[blacksmith_id]
	(game.get_node("Player") as Node2D).global_position = blacksmith.get("position", Vector2.ZERO)
	ui.call("open_npc_dialogue", blacksmith)
	if not _expect(work_button.visible and work_button.text == "Contratar" and str(panel.get("_dialogue_label").text).contains("Complete o pedido"), "The blacksmith window should show a clear hire button and its unfinished request requirement."):
		game.queue_free()
		return false
	work_button.emit_signal("pressed")
	if not _expect(not panel.visible and str(game.get("status_message")).contains("Complete o pedido") and (game.get("villagers") as Dictionary)[blacksmith_id].get("job_building_cell") == Vector2i(-1, -1), "The NPC work button should use the existing contract checks and reject an unfinished request."):
		game.queue_free()
		return false
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	blacksmith["request_state"] = "complete"
	blacksmith["relationship"] = 30
	(game.get("villagers") as Dictionary)[blacksmith_id] = blacksmith
	var site := _find_contract_site(game, blacksmith, "smelter")
	if not _expect(site.x >= 0, "The contract UI fixture should find an accessible workstation near the blacksmith."):
		game.queue_free()
		return false
	ui.call("open_npc_dialogue", blacksmith)
	if not _expect(str(panel.get("_dialogue_label").text).contains("Nenhum fundidora livre"), "The NPC panel should explain when no workstation is available."):
		game.queue_free()
		return false
	var buildings: Dictionary = game.get("buildings")
	buildings[site] = {"kind": "smelter"}
	game.set("buildings", buildings)
	ui.call("open_npc_dialogue", blacksmith)
	if not _expect(str(panel.get("_dialogue_label").text).contains("Posto livre: Fundidora"), "The NPC panel should name the available workstation before hiring."):
		game.queue_free()
		return false
	work_button.emit_signal("pressed")
	var hired: Dictionary = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(hired.get("job_building_cell", Vector2i(-1, -1)) == site and str(game.get("status_message")).contains("contratado"), "Clicking hire should use the mobile action route to assign the existing smelter contract."):
		game.queue_free()
		return false
	ui.call("open_npc_dialogue", hired)
	if not _expect(work_button.visible and work_button.text == "Dispensar" and str(panel.get("_dialogue_label").text).contains("Contrato ativo: Fundidora"), "Reopening the resident window should show the active workstation and dismissal action."):
		game.queue_free()
		return false
	work_button.emit_signal("pressed")
	var dismissed: Dictionary = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(dismissed.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1) and str(game.get("status_message")).contains("dispensado"), "The same button should dismiss the worker and clear the saved job assignment."):
		game.queue_free()
		return false
	var trader_id := _villager_id_for_role(game, "trader")
	ui.call("open_npc_dialogue", (game.get("villagers") as Dictionary)[trader_id])
	var market_button: Button = panel.get("_market_button")
	var trader_hidden_work := not work_button.visible and market_button.visible
	var farmer_id := _villager_id_for_role(game, "farmer")
	ui.call("open_npc_dialogue", (game.get("villagers") as Dictionary)[farmer_id])
	var farmer_visible_work := work_button.visible and work_button.text == "Contratar"
	var serialized: Dictionary = game.call("_serialize_villager", (game.get("villagers") as Dictionary)[blacksmith_id])
	var save_compatible := serialized.get("job_building_cell", []) is Array
	game.queue_free()
	return _expect(trader_hidden_work and farmer_visible_work and save_compatible, "Only contract-ready professions should show this control, and the existing save v43 job field should remain unchanged.")


func _find_contract_site(game: Node, villager: Dictionary, kind: String) -> Vector2i:
	var origin: Vector2 = villager.get("work_position", Vector2.ZERO)
	var center: Vector2i = game.call("_world_to_cell", origin)
	for radius in range(1, 7):
		for y_offset in range(-radius, radius + 1):
			for x_offset in range(-radius, radius + 1):
				if maxi(absi(x_offset), absi(y_offset)) != radius:
					continue
				var cell := center + Vector2i(x_offset, y_offset)
				if (game.get("buildings") as Dictionary).has(cell) or (game.get("resources") as Dictionary).has(cell) or (game.get("city_buildings") as Dictionary).has(cell) or (game.get("village_buildings") as Dictionary).has(cell):
					continue
				for direction_variant in game.get("DIRECTIONS"):
					var adjacent: Vector2 = game.call("_cell_center", cell + Vector2i(direction_variant))
					if bool(game.call("_is_wild_walkable", adjacent)):
						return cell
	return Vector2i(-1, -1)


func _villager_id_for_role(game: Node, role: String) -> String:
	for villager_id_variant in (game.get("villagers") as Dictionary).keys():
		if str((game.get("villagers") as Dictionary)[villager_id_variant].get("role", "")) == role:
			return str(villager_id_variant)
	return ""
