extends "res://tests/verify_module_07.gd"

func _verify_farmer_employment(game: Node) -> bool:
	game.set("world_seed", 96310)
	game.call("_generate_world")
	game.set("current_layer", "surface")
	game.set("world_clock", 60.0)
	var player: Node2D = game.get_node("Player")
	var villagers: Dictionary = game.get("villagers")
	var farmer_id := ""
	for villager_id_variant in villagers:
		if str(villagers[villager_id_variant].get("role", "")) == "farmer":
			farmer_id = str(villager_id_variant)
			break
	if not _expect(not farmer_id.is_empty(), "The automated farming test needs the seeded farmer."):
		return false
	var farmer: Dictionary = villagers[farmer_id]
	player.position = farmer.get("position", Vector2.ZERO)
	var hire_event := InputEventKey.new()
	hire_event.keycode = KEY_P
	hire_event.pressed = true
	game.call("_input", hire_event)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(farmer.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1) and str(game.get("status_message")).contains("pedido"), "A farmer must complete the social request before accepting a work contract."):
		return false
	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = 3
	inventory["crop_seed"] = 0
	inventory["field_food"] = 0
	game.set("inventory", inventory)
	game.call("_interact_villager")
	game.call("_interact_villager")
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(str(farmer.get("request_state", "")) == "complete" and int(farmer.get("relationship", 0)) == 20, "Completing the farmer's request should unlock cooperative employment."):
		return false
	game.call("_toggle_villager_work_contract")
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(farmer.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1) and str(game.get("status_message")).contains("canteiro"), "The farmer should explain that an accessible nearby plot is required."):
		return false
	var farm_cell := _find_farm_test_cell(game, farmer.get("work_position", Vector2.ZERO))
	if not _expect(farm_cell.x >= 0, "Could not find an open plot cell near the farmer's post."):
		return false
	var buildings: Dictionary = game.get("buildings")
	buildings[farm_cell] = {"kind": "farm_plot", "direction": 0, "cargo": "", "ore_buffer": {}, "timer": 0.0, "crop_state": "empty", "crop_timer": 0.0}
	game.set("buildings", buildings)
	if not _expect((game.call("_farm_plot_worker_target", farm_cell) as Vector2).x >= 0.0, "The selected farmer test plot should have an accessible work position."):
		return false
	var out_of_range_farmer: Dictionary = farmer.duplicate(true)
	out_of_range_farmer["work_position"] = Vector2(farmer.get("work_position", Vector2.ZERO)) + Vector2(TILE_SIZE * 12.0, 0.0)
	if not _expect((game.call("_nearest_free_farm_plot", out_of_range_farmer) as Vector2i).x < 0, "A plot beyond ten tiles should not be eligible for employment."):
		return false
	var terrain: Dictionary = game.get("terrain").duplicate(true)
	var blocked_neighbors: Dictionary = {}
	for offset in [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1)]:
		var neighbor: Vector2i = farm_cell + offset
		blocked_neighbors[neighbor] = int(terrain.get(neighbor, 1))
		terrain[neighbor] = 1
	game.set("terrain", terrain)
	if not _expect((game.call("_farm_plot_worker_target", farm_cell) as Vector2).x < 0.0, "A plot without any walkable adjacent position should be ineligible."):
		return false
	for neighbor_variant in blocked_neighbors:
		terrain[neighbor_variant] = int(blocked_neighbors[neighbor_variant])
	game.set("terrain", terrain)
	player.position = farmer.get("position", Vector2.ZERO)
	game.call("_input", hire_event)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(farmer.get("job_building_cell", Vector2i(-1, -1)) == farm_cell and bool(game.call("_farm_plot_has_assigned_worker", farm_cell)), "P should assign the eligible farmer to the nearby free plot."):
		return false
	if not _expect((game.call("_nearest_free_farm_plot", (game.get("villagers") as Dictionary)[farmer_id]) as Vector2i).x < 0, "An assigned farm plot must not be offered to a second worker."):
		return false
	var worker_target: Vector2 = game.call("_farm_plot_worker_target", farm_cell)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	farmer["position"] = worker_target
	farmer["target_position"] = worker_target
	farmer["routine_phase"] = "work"
	farmer["routine_state"] = "working"
	villagers = game.get("villagers")
	villagers[farmer_id] = farmer
	game.set("villagers", villagers)
	game.set("world_clock", 60.0)
	game.call("_advance_factory", 1.0)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "empty" and int(inventory.get("crop_seed", 0)) == 0, "A farmer without a seed must leave an empty plot untouched."):
		return false
	inventory["crop_seed"] = 1
	game.set("inventory", inventory)
	game.call("_advance_factory", 1.0)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "growing" and is_equal_approx(float(buildings[farm_cell].get("crop_timer", 0.0)), 0.0) and int(inventory.get("crop_seed", 0)) == 0, "A working farmer should plant exactly one available seed."):
		return false
	var plot: Dictionary = buildings[farm_cell]
	plot["crop_state"] = "ripe"
	plot["crop_timer"] = 90.0
	buildings[farm_cell] = plot
	game.set("buildings", buildings)
	game.set("world_clock", 0.0)
	game.call("_advance_factory", 1.0)
	if not _expect(str((game.get("buildings") as Dictionary)[farm_cell].get("crop_state", "")) == "ripe" and int((game.get("inventory") as Dictionary).get("field_food", 0)) == 0, "A farmer must not harvest outside the work schedule."):
		return false
	game.set("world_clock", 60.0)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	farmer["position"] = worker_target + Vector2(20.0, 0.0)
	villagers = game.get("villagers")
	villagers[farmer_id] = farmer
	game.set("villagers", villagers)
	game.call("_advance_factory", 1.0)
	if not _expect(str((game.get("buildings") as Dictionary)[farm_cell].get("crop_state", "")) == "ripe" and int((game.get("inventory") as Dictionary).get("field_food", 0)) == 0, "A farmer away from the work post must not harvest."):
		return false
	farmer["position"] = worker_target
	farmer["threatened"] = true
	villagers[farmer_id] = farmer
	game.set("villagers", villagers)
	game.call("_advance_factory", 1.0)
	if not _expect(int((game.get("inventory") as Dictionary).get("field_food", 0)) == 0, "A threatened farmer must not harvest."):
		return false
	farmer["threatened"] = false
	farmer["hostile"] = true
	villagers[farmer_id] = farmer
	game.set("villagers", villagers)
	game.call("_advance_factory", 1.0)
	if not _expect(int((game.get("inventory") as Dictionary).get("field_food", 0)) == 0, "A hostile farmer must not harvest."):
		return false
	farmer["hostile"] = false
	farmer["sheltering"] = true
	villagers[farmer_id] = farmer
	game.set("villagers", villagers)
	game.call("_advance_factory", 1.0)
	if not _expect(int((game.get("inventory") as Dictionary).get("field_food", 0)) == 0, "A sheltering farmer must not harvest."):
		return false
	farmer["sheltering"] = false
	villagers[farmer_id] = farmer
	game.set("villagers", villagers)
	game.call("_advance_factory", 1.0)
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "empty" and int(inventory.get("field_food", 0)) == 2 and int(inventory.get("crop_seed", 0)) == 1, "A farmer should harvest exactly two food and return one seed once the crop is ripe."):
		return false
	game.call("_advance_factory", 1.0)
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "growing" and int(inventory.get("field_food", 0)) == 2 and int(inventory.get("crop_seed", 0)) == 0, "A worker should replant the returned seed without duplicating the previous harvest."):
		return false
	plot = buildings[farm_cell]
	plot["crop_timer"] = 30.0
	buildings[farm_cell] = plot
	game.set("buildings", buildings)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the current farmer employment save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "Farmer employment should use save version 31."):
		return false
	var saved_farmer_row: Dictionary = {}
	for row_variant in saved_payload.get("villagers", []):
		if row_variant is Dictionary and str(row_variant.get("id", "")) == farmer_id:
			saved_farmer_row = row_variant
			break
	var saved_job: Array = saved_farmer_row.get("job_building_cell", [])
	if not _expect(saved_job.size() == 2 and int(saved_job[0]) == farm_cell.x and int(saved_job[1]) == farm_cell.y, "The current save should persist the farmer's assigned plot."):
		return false
	game.call("_load_game")
	villagers = game.get("villagers")
	farmer = villagers[farmer_id]
	buildings = game.get("buildings")
	plot = buildings.get(farm_cell, {})
	if not _expect(farmer.get("job_building_cell", Vector2i(-1, -1)) == farm_cell and str(plot.get("crop_state", "")) == "growing" and is_equal_approx(float(plot.get("crop_timer", 0.0)), 30.0), "Loading v26 should restore the farmer contract and the current crop's growth."):
		return false
	player.position = farmer.get("position", Vector2.ZERO)
	game.call("_input", hire_event)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(farmer.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1), "P should dismiss the farmer and release the plot."):
		return false
	player.position = farmer.get("position", Vector2.ZERO)
	game.call("_input", hire_event)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(farmer.get("job_building_cell", Vector2i(-1, -1)) == farm_cell, "The farmer should be able to accept an available plot again after dismissal."):
		return false
	player.position = _cell_center(farm_cell)
	game.call("_remove_building", farm_cell)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(not (game.get("buildings") as Dictionary).has(farm_cell) and farmer.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1), "Removing an assigned plot should clear its contract without removing the farmer."):
		return false
	return true


func _find_farm_test_cell(game: Node, origin: Vector2) -> Vector2i:
	var origin_cell: Vector2i = game.call("_world_to_cell", origin)
	var terrain: Dictionary = game.get("terrain")
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	var village_buildings: Dictionary = game.get("village_buildings")
	var city_buildings: Dictionary = game.get("city_buildings")
	for radius in range(0, 9):
		for y_offset in range(-radius, radius + 1):
			for x_offset in range(-radius, radius + 1):
				var cell := origin_cell + Vector2i(x_offset, y_offset)
				if cell.x < 1 or cell.y < 1 or cell.x >= 79 or cell.y >= 79:
					continue
				if int(terrain.get(cell, 1)) != 0 or resources.has(cell) or buildings.has(cell) or village_buildings.has(cell) or city_buildings.has(cell):
					continue
				if Vector2(origin).distance_to(_cell_center(cell)) > TILE_SIZE * 6.0:
					continue
				if not str(game.call("_nearest_villager", _cell_center(cell), TILE_SIZE * 1.6)).is_empty():
					continue
				return cell
	return Vector2i(-1, -1)


func _find_vehicle_test_cell(game: Node) -> Vector2i:
	var center: Vector2i = game.get("spawn_cell")
	var city_buildings: Dictionary = game.get("city_buildings")
	var village_buildings: Dictionary = game.get("village_buildings")
	var buildings: Dictionary = game.get("buildings")
	var vehicle_state: Dictionary = game.get("vehicle_state")
	var terrain: Dictionary = game.get("terrain")
	var resources: Dictionary = game.get("resources")
	for y in range(-6, 7):
		for x in range(-6, 7):
			var cell := center + Vector2i(x, y)
			if cell.x < 1 or cell.y < 1 or cell.x >= 79 or cell.y >= 79:
				continue
			if city_buildings.has(cell) or village_buildings.has(cell) or buildings.has(cell):
				continue
			if bool(vehicle_state.get("exists", false)) and Vector2i(game.call("_world_to_cell", vehicle_state.get("position", Vector2.ZERO))) == cell:
				continue
			terrain[cell] = 0
			resources.erase(cell)
			return cell
	return Vector2i(-1, -1)
