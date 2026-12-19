extends "res://tests/verify_module_06.gd"

func _verify_farming(game: Node) -> bool:
	game.set("world_seed", 86190)
	game.call("_generate_world")
	game.set("current_layer", "surface")
	game.set("player_hp", 6)
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(game.get("spawn_cell"))
	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = 12
	inventory["stone"] = 12
	inventory["crop_seed"] = 1
	inventory["field_food"] = 0
	game.set("inventory", inventory)
	var farm_cell := _find_farm_test_cell(game, player.position)
	if not _expect(farm_cell.x >= 0, "Could not find an open grass cell for the farming test."):
		return false
	var selected_farm_event := InputEventKey.new()
	selected_farm_event.keycode = KEY_8
	selected_farm_event.pressed = true
	game.call("_input", selected_farm_event)
	if not _expect(str(game.get("selected_building")) == "farm_plot", "The 8 key should select the farm plot."):
		return false
	var terrain: Dictionary = game.get("terrain")
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	var invalid_cell := farm_cell + Vector2i(1, 0)
	terrain[invalid_cell] = 2
	resources.erase(invalid_cell)
	buildings.erase(invalid_cell)
	var city_buildings: Dictionary = game.get("city_buildings")
	var village_buildings: Dictionary = game.get("village_buildings")
	city_buildings.erase(invalid_cell)
	village_buildings.erase(invalid_cell)
	game.set("terrain", terrain)
	game.set("resources", resources)
	game.set("buildings", buildings)
	game.set("city_buildings", city_buildings)
	game.set("village_buildings", village_buildings)
	player.position = _cell_center(farm_cell)
	inventory = game.get("inventory")
	var wood_before_invalid := int(inventory.get("wood", 0))
	var stone_before_invalid := int(inventory.get("stone", 0))
	game.call("_place_building", invalid_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(invalid_cell) and int((game.get("inventory") as Dictionary).get("wood", 0)) == wood_before_invalid and int((game.get("inventory") as Dictionary).get("stone", 0)) == stone_before_invalid, "A farm plot on rock must be rejected without spending materials."):
		return false
	var no_material_cell := farm_cell + Vector2i(1, 1)
	terrain[no_material_cell] = 0
	resources.erase(no_material_cell)
	buildings.erase(no_material_cell)
	city_buildings.erase(no_material_cell)
	village_buildings.erase(no_material_cell)
	game.set("terrain", terrain)
	game.set("resources", resources)
	game.set("buildings", buildings)
	game.set("city_buildings", city_buildings)
	game.set("village_buildings", village_buildings)
	inventory = game.get("inventory")
	inventory["wood"] = 0
	inventory["stone"] = 0
	game.set("inventory", inventory)
	game.call("_place_building", no_material_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(no_material_cell) and int((game.get("inventory") as Dictionary).get("wood", 0)) == 0 and int((game.get("inventory") as Dictionary).get("stone", 0)) == 0, "A farm plot without enough materials must not be placed or spend partial costs."):
		return false
	inventory = game.get("inventory")
	inventory["wood"] = wood_before_invalid
	inventory["stone"] = stone_before_invalid
	game.set("inventory", inventory)
	game.call("_place_building", farm_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(farm_cell, {}).get("kind", "")) == "farm_plot" and int(inventory.get("wood", 0)) == 10 and int(inventory.get("stone", 0)) == 11, "A farm plot should cost two wood and one stone."):
		return false
	var interact_event := InputEventKey.new()
	interact_event.keycode = KEY_E
	interact_event.pressed = true
	game.call("_input", interact_event)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "growing" and int(inventory.get("crop_seed", -1)) == 0, "E should plant exactly one seed in an empty plot."):
		return false
	game.call("_input", interact_event)
	if not _expect(int((game.get("inventory") as Dictionary).get("crop_seed", -1)) == 0 and int((game.get("inventory") as Dictionary).get("field_food", -1)) == 0, "Checking a growing crop should not consume or produce items."):
		return false
	game.call("_advance_factory", 89.0)
	buildings = game.get("buildings")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "growing" and is_equal_approx(float(buildings[farm_cell].get("crop_timer", 0.0)), 89.0), "A crop must remain unripe until its full growth time has elapsed."):
		return false
	game.call("_advance_factory", 1.0)
	buildings = game.get("buildings")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "ripe" and is_equal_approx(float(buildings[farm_cell].get("crop_timer", 0.0)), 90.0), "The crop should become ripe at 90 seconds."):
		return false
	game.call("_input", interact_event)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "empty" and int(inventory.get("field_food", 0)) == 2 and int(inventory.get("crop_seed", 0)) == 1, "Harvesting should return exactly two food and one renewable seed."):
		return false
	game.set("player_hp", 5)
	var eat_event := InputEventKey.new()
	eat_event.keycode = KEY_N
	eat_event.pressed = true
	game.call("_input", eat_event)
	if not _expect(int(game.get("player_hp")) == 6 and int((game.get("inventory") as Dictionary).get("field_food", 0)) == 1, "N should heal up to two HP and consume one food."):
		return false
	game.call("_input", eat_event)
	if not _expect(int((game.get("inventory") as Dictionary).get("field_food", 0)) == 1, "Eating at full health must preserve food."):
		return false
	game.set("player_hp", 4)
	game.set("creature_battle", {"active": true})
	game.call("_input", eat_event)
	if not _expect(int(game.get("player_hp")) == 4 and int((game.get("inventory") as Dictionary).get("field_food", 0)) == 1, "Food must not be spent during a creature battle."):
		return false
	game.set("creature_battle", {})
	var growing_cell := _find_farm_test_cell(game, player.position)
	if not _expect(growing_cell.x >= 0, "Could not find a second cell to test removal of a growing crop."):
		return false
	buildings = game.get("buildings")
	buildings[growing_cell] = {"kind": "farm_plot", "direction": 0, "cargo": "", "ore_buffer": {}, "timer": 0.0, "crop_state": "growing", "crop_timer": 25.0}
	game.set("buildings", buildings)
	inventory = game.get("inventory")
	inventory["crop_seed"] = 0
	game.set("inventory", inventory)
	player.position = _cell_center(growing_cell)
	game.call("_remove_building", growing_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(growing_cell) and int((game.get("inventory") as Dictionary).get("crop_seed", 0)) == 1, "Dismantling a growing plot should return its planted seed."):
		return false
	var ripe_cell := _find_farm_test_cell(game, player.position)
	if not _expect(ripe_cell.x >= 0, "Could not find a cell to test removal of a ripe crop."):
		return false
	buildings = game.get("buildings")
	buildings[ripe_cell] = {"kind": "farm_plot", "direction": 0, "cargo": "", "ore_buffer": {}, "timer": 0.0, "crop_state": "ripe", "crop_timer": 90.0}
	game.set("buildings", buildings)
	inventory = game.get("inventory")
	inventory["crop_seed"] = 0
	inventory["field_food"] = 0
	game.set("inventory", inventory)
	player.position = _cell_center(ripe_cell)
	game.call("_remove_building", ripe_cell)
	if not _expect(int((game.get("inventory") as Dictionary).get("crop_seed", 0)) == 1 and int((game.get("inventory") as Dictionary).get("field_food", 0)) == 2, "Dismantling a ripe plot should return its pending harvest exactly once."):
		return false
	inventory = game.get("inventory")
	inventory["crop_seed"] = 1
	inventory["field_food"] = 1
	game.set("inventory", inventory)
	player.position = _cell_center(farm_cell)
	game.call("_input", interact_event)
	game.call("_advance_factory", 30.0)
	var blacksmith_id := str(game.get("blacksmith_id"))
	var villagers: Dictionary = game.get("villagers")
	var blacksmith: Dictionary = villagers[blacksmith_id]
	var smelter_cell := _find_farm_test_cell(game, blacksmith.get("work_position", Vector2.ZERO))
	if not _expect(smelter_cell.x >= 0, "Could not find a smelter cell for the v9 migration fixture."):
		return false
	buildings = game.get("buildings")
	buildings[smelter_cell] = {"kind": "smelter", "direction": 0, "cargo": "", "ore_buffer": {}, "timer": 0.0}
	game.set("buildings", buildings)
	blacksmith["request_state"] = "complete"
	blacksmith["relationship"] = 20
	blacksmith["hostile"] = false
	blacksmith["job_building_cell"] = smelter_cell
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	var companion_row := {"id": "farm-migration-companion", "template": "grazer", "species_seed": 23, "bond_xp": 2}
	var migration_companion: Dictionary = game.call("_deserialize_companion", companion_row)
	var migration_catalog: Array[Dictionary] = [migration_companion]
	game.set("creature_catalog", migration_catalog)
	game.set("selected_companion_id", "farm-migration-companion")
	game.set("vehicle_state", {"exists": true, "position": _cell_center(game.get("spawn_cell")), "fuel": 2, "fuel_timer": 12.0, "mounted": false})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the current v26 farm save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "Farming should preserve the current save at v31."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	var saved_plot: Dictionary = buildings.get(farm_cell, {})
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	var restored_companions: Array = game.get("creature_catalog")
	var restored_vehicle: Dictionary = game.get("vehicle_state")
	if not _expect(str(saved_plot.get("crop_state", "")) == "growing" and is_equal_approx(float(saved_plot.get("crop_timer", 0.0)), 30.0) and int((game.get("inventory") as Dictionary).get("field_food", 0)) == 1 and blacksmith.get("job_building_cell", Vector2i(-1, -1)) == smelter_cell and restored_companions.size() == 1 and str(restored_companions[0].get("id", "")) == "farm-migration-companion" and int(restored_vehicle.get("fuel", 0)) == 2, "A v26 save should restore crop progress and retain existing village, factory, companion and vehicle data."):
		return false
	var legacy_v9: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v9["save_version"] = 9
	var legacy_inventory: Dictionary = legacy_v9.get("inventory", {}).duplicate(true)
	legacy_inventory.erase("credits")
	legacy_inventory.erase("crop_seed")
	legacy_inventory.erase("field_food")
	legacy_v9["inventory"] = legacy_inventory
	var legacy_buildings: Array = legacy_v9.get("buildings", [])
	for index in range(legacy_buildings.size() - 1, -1, -1):
		var row: Dictionary = legacy_buildings[index]
		if str(row.get("kind", "")) == "farm_plot":
			legacy_buildings.remove_at(index)
		else:
			row.erase("crop_state")
			row.erase("crop_timer")
	legacy_v9["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the version-9 farming migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v9))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	var migrated_inventory: Dictionary = game.get("inventory")
	restored_companions = game.get("creature_catalog")
	restored_vehicle = game.get("vehicle_state")
	if not _expect(int(migrated_inventory.get("crop_seed", 0)) == 1 and int(migrated_inventory.get("field_food", -1)) == 0 and str(buildings.get(farm_cell, {}).get("kind", "")) != "farm_plot" and buildings.has(smelter_cell) and blacksmith.get("job_building_cell", Vector2i(-1, -1)) == smelter_cell and int(blacksmith.get("relationship", 0)) == 20 and restored_companions.size() == 1 and str(restored_companions[0].get("id", "")) == "farm-migration-companion" and int(restored_vehicle.get("fuel", 0)) == 2, "A v9 save should migrate with one seed and preserve its existing village, factory, companion and vehicle."):
		return false
	return true
