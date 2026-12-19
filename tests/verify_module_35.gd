extends "res://tests/verify_module_34.gd"


func _verify_core_05() -> bool:
	if not await _verify_update_058():
		return false
	return await super._verify_core_05()


func _verify_update_058() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var smelter_cell := _find_worker_smelter_cell(game)
	if not _expect(smelter_cell.x >= 0, "The smelter supply test needs a walkable free cell near the seeded village."):
		game.queue_free()
		return false
	var villagers: Dictionary = game.get("villagers")
	var blacksmith_id := ""
	for villager_id in villagers:
		if str(villagers[villager_id].get("role", "")) == "blacksmith":
			blacksmith_id = str(villager_id)
			break
	if not _expect(not blacksmith_id.is_empty(), "The smelter supply test needs the seeded blacksmith."):
		game.queue_free()
		return false
	var buildings: Dictionary = game.get("buildings")
	var smelter_fixture := _test_factory_building("smelter")
	smelter_fixture["smelter_recipe_mode"] = "steel_plate"
	buildings[smelter_cell] = smelter_fixture
	var adjacent_cell := smelter_cell + Vector2i(1, 0)
	var diagonal_cell := smelter_cell + Vector2i(1, 1)
	var diagonal_depot_fixture := _test_factory_building("storage_depot")
	diagonal_depot_fixture["stored_items"] = {"iron_ore": 1, "carbon_ore": 1}
	buildings[diagonal_cell] = diagonal_depot_fixture
	game.set("buildings", buildings)
	var blacksmith: Dictionary = villagers[blacksmith_id]
	blacksmith["request_state"] = "complete"
	blacksmith["relationship"] = 20
	blacksmith["job_building_cell"] = smelter_cell
	blacksmith["routine_state"] = "resting"
	blacksmith["routine_phase"] = "work"
	blacksmith["hostile"] = false
	blacksmith["threatened"] = false
	blacksmith["sheltering"] = false
	blacksmith["position"] = game.call("_smelter_worker_target", smelter_cell)
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	game.set("world_clock", 60.0)
	var waiting_note := str(game.call("_blacksmith_smelter_supply_note", smelter_cell, buildings[smelter_cell]))
	game.call("_advance_factory_processing", smelter_cell, buildings[smelter_cell], "smelter", 1.0)
	buildings = game.get("buildings")
	var diagonal_depot: Dictionary = buildings[diagonal_cell]
	if not _expect(waiting_note.is_empty() and int(diagonal_depot.get("stored_items", {}).get("iron_ore", 0)) == 1 and (buildings[smelter_cell].get("ore_buffer", {}) as Dictionary).is_empty(), "An off-shift worker should not feed the smelter even when a depot has ore."):
		game.queue_free()
		return false
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	blacksmith["routine_state"] = "working"
	blacksmith["position"] = game.call("_smelter_worker_target", smelter_cell)
	villagers = game.get("villagers")
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	waiting_note = str(game.call("_blacksmith_smelter_supply_note", smelter_cell, buildings[smelter_cell]))
	game.call("_advance_factory_processing", smelter_cell, buildings[smelter_cell], "smelter", 1.0)
	buildings = game.get("buildings")
	if not _expect(waiting_note.contains("depósito adjacente") and int((buildings[diagonal_cell].get("stored_items", {}) as Dictionary).get("iron_ore", 0)) == 1 and (buildings[smelter_cell].get("ore_buffer", {}) as Dictionary).is_empty(), "An active worker should ignore a diagonal depot and explain that an adjacent depot is required."):
		game.queue_free()
		return false
	buildings.erase(diagonal_cell)
	var adjacent_depot_fixture := _test_factory_building("storage_depot")
	adjacent_depot_fixture["stored_items"] = {"iron_ore": 1, "carbon_ore": 1}
	buildings[adjacent_cell] = adjacent_depot_fixture
	game.set("buildings", buildings)
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	blacksmith["routine_state"] = "working"
	blacksmith["position"] = game.call("_smelter_worker_target", smelter_cell)
	villagers = game.get("villagers")
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	game.call("_advance_factory_processing", smelter_cell, buildings[smelter_cell], "smelter", 0.5)
	game.call("_advance_factory_processing", smelter_cell, (game.get("buildings") as Dictionary)[smelter_cell], "smelter", 0.5)
	buildings = game.get("buildings")
	var smelter: Dictionary = buildings[smelter_cell]
	var depot: Dictionary = buildings[adjacent_cell]
	if not _expect(int(smelter.get("ore_buffer", {}).get("iron_ore", 0)) == 1 and int(depot.get("stored_items", {}).get("iron_ore", 0)) == 0 and int(depot.get("stored_items", {}).get("carbon_ore", 0)) == 1, "The blacksmith should transfer one required ore after one second and debit the depot exactly once."):
		game.queue_free()
		return false
	game.call("_advance_factory_processing", smelter_cell, smelter, "smelter", 1.0)
	buildings = game.get("buildings")
	smelter = buildings[smelter_cell]
	depot = buildings[adjacent_cell]
	game.call("_advance_factory_processing", smelter_cell, smelter, "smelter", 0.5)
	buildings = game.get("buildings")
	smelter = buildings[smelter_cell]
	var inventory: Dictionary = game.get("inventory")
	if not _expect(int(inventory.get("steel_plate", 0)) == 1 and (smelter.get("ore_buffer", {}) as Dictionary).is_empty() and int((buildings[adjacent_cell].get("stored_items", {}) as Dictionary).get("carbon_ore", 0)) == 0, "The blacksmith should complete the selected steel recipe without losing ingredients or overfilling the input buffer."):
		game.queue_free()
		return false
	smelter["ore_buffer"] = {"iron_ore": 6}
	buildings[smelter_cell] = smelter
	depot = buildings[adjacent_cell]
	depot["stored_items"] = {"carbon_ore": 1}
	buildings[adjacent_cell] = depot
	game.call("_advance_factory_processing", smelter_cell, smelter, "smelter", 1.0)
	buildings = game.get("buildings")
	if not _expect(int((buildings[smelter_cell].get("ore_buffer", {}) as Dictionary).get("iron_ore", 0)) == 6 and int((buildings[adjacent_cell].get("stored_items", {}) as Dictionary).get("carbon_ore", 0)) == 1, "A full smelter buffer should not consume more depot stock."):
		game.queue_free()
		return false
	smelter = buildings[smelter_cell]
	smelter["ore_buffer"] = {}
	smelter["smelter_recipe_mode"] = "automatic"
	smelter["timer"] = 0.0
	buildings[smelter_cell] = smelter
	depot = buildings[adjacent_cell]
	depot["stored_items"] = {"copper_ore": 1}
	buildings[adjacent_cell] = depot
	game.set("buildings", buildings)
	game.call("_advance_factory_processing", smelter_cell, smelter, "smelter", 1.0)
	buildings = game.get("buildings")
	if not _expect(int((buildings[smelter_cell].get("ore_buffer", {}) as Dictionary).get("copper_ore", 0)) == 1 and int((buildings[adjacent_cell].get("stored_items", {}) as Dictionary).get("copper_ore", 0)) == 0, "Automatic mode should let the worker supply an ore that already has a valid single-ore recipe."):
		game.queue_free()
		return false
	smelter = buildings[smelter_cell]
	smelter["ore_buffer"] = {}
	smelter["smelter_recipe_mode"] = "steel_plate"
	smelter["timer"] = 0.0
	buildings[smelter_cell] = smelter
	depot = buildings[adjacent_cell]
	depot["stored_items"] = {"copper_ore": 1}
	buildings[adjacent_cell] = depot
	game.set("buildings", buildings)
	var missing_note := str(game.call("_blacksmith_smelter_supply_note", smelter_cell, smelter))
	game.call("_advance_factory_processing", smelter_cell, smelter, "smelter", 1.0)
	buildings = game.get("buildings")
	if not _expect(missing_note.contains("sem minério necessário") and int((buildings[adjacent_cell].get("stored_items", {}) as Dictionary).get("copper_ore", 0)) == 1, "An adjacent depot should retain ore that cannot satisfy the selected recipe and explain the missing input."):
		game.queue_free()
		return false
	smelter = buildings[smelter_cell]
	smelter["ore_buffer"] = {"iron_ore": 1}
	smelter["blacksmith_supply_timer"] = 0.75
	buildings[smelter_cell] = smelter
	depot = buildings[adjacent_cell]
	depot["stored_items"] = {"carbon_ore": 1}
	buildings[adjacent_cell] = depot
	game.set("buildings", buildings)
	var tool_save_path := "user://pes_aifactory_save.json"
	game.call("_save_game")
	var saved_payload: Variant = null
	var save_file := FileAccess.open(tool_save_path, FileAccess.READ)
	if save_file != null:
		saved_payload = JSON.parse_string(save_file.get_as_text())
		save_file.close()
	var saved_smelter: Dictionary = {}
	var saved_depot: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if not row_variant is Dictionary:
				continue
			var row: Dictionary = row_variant
			if int(row.get("x", -1)) == smelter_cell.x and int(row.get("y", -1)) == smelter_cell.y:
				saved_smelter = row
			elif int(row.get("x", -1)) == adjacent_cell.x and int(row.get("y", -1)) == adjacent_cell.y:
				saved_depot = row
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_smelter.get("smelter_recipe_mode", "")) == "steel_plate" and int((saved_smelter.get("ore_buffer", {}) as Dictionary).get("iron_ore", 0)) == 1 and int((saved_depot.get("stored_items", {}) as Dictionary).get("carbon_ore", 0)) == 1 and not saved_smelter.has("blacksmith_supply_timer"), "The current save should preserve the recipe, partial buffer and depot stock without serializing the transient worker timer."):
		game.queue_free()
		return false
	game.queue_free()
	await process_frame
	return true


func _find_worker_smelter_cell(game: Node) -> Vector2i:
	var spawn: Vector2i = game.get("spawn_cell")
	var terrain: Dictionary = game.get("terrain")
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	var village_buildings: Dictionary = game.get("village_buildings")
	var city_buildings: Dictionary = game.get("city_buildings")
	for radius in range(2, 9):
		for y_offset in range(-radius, radius + 1):
			for x_offset in range(-radius, radius + 1):
				var cell := spawn + Vector2i(x_offset, y_offset)
				if int(terrain.get(cell, 0)) != 0 or resources.has(cell) or buildings.has(cell) or village_buildings.has(cell) or city_buildings.has(cell):
					continue
				var depot_neighbors: Array[Vector2i] = [cell + Vector2i(1, 0), cell + Vector2i(1, 1)]
				var neighbors_available := true
				for neighbor in depot_neighbors:
					if int(terrain.get(neighbor, 0)) != 0 or resources.has(neighbor) or buildings.has(neighbor) or village_buildings.has(neighbor) or city_buildings.has(neighbor):
						neighbors_available = false
						break
				if not neighbors_available:
					continue
				var worker_target: Vector2 = game.call("_smelter_worker_target", cell)
				if worker_target.x >= 0.0:
					return cell
	return Vector2i(-1, -1)
