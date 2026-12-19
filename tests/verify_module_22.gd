extends "res://tests/verify_module_21.gd"

func _verify_lava_foundations(game: Node) -> bool:
	var player: Node2D = game.get("player") as Node2D
	var original_seed := int(game.get("world_seed"))
	var original_position := player.position
	var original_layer := str(game.get("current_layer"))
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	game.set("world_seed", 24680)
	game.call("_generate_world")
	var first_terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	var first_biomes: Dictionary = (game.get("biomes") as Dictionary).duplicate(true)
	var lava_cells: Dictionary = {}
	for cell_variant in first_terrain:
		var cell: Vector2i = cell_variant
		if int(first_terrain[cell]) == TERRAIN_LAVA:
			lava_cells[cell] = true
	if not _expect(lava_cells.size() >= 4 and first_biomes.get(game.get("spawn_cell"), "") == "forest", "A generated world should contain a volcanic patch while keeping its starter clearing safe."):
		return false
	game.call("_generate_world")
	if not _expect((game.get("terrain") as Dictionary) == first_terrain and (game.get("biomes") as Dictionary) == first_biomes, "The same seed should reproduce the volcanic terrain and biome map."):
		return false
	var lava_cell: Vector2i = lava_cells.keys()[0]
	var spawn_cell: Vector2i = game.get("spawn_cell")
	var resources: Dictionary = game.get("resources")
	resources[lava_cell] = {"kind": "copper_ore", "remaining": 5, "deposit_id": "lava_foundation_fixture"}
	game.set("resources", resources)
	game.set("current_layer", "surface")
	game.set("buildings", {})
	game.set("city_buildings", {})
	game.set("village_buildings", {})
	game.set("lava_foundations", {})
	var inventory: Dictionary = original_inventory.duplicate(true)
	inventory["steel_plate"] = 2
	inventory["nichrome_bar"] = 1
	inventory["wood"] = 3
	inventory["stone"] = 4
	game.set("inventory", inventory)
	player.position = _cell_center(lava_cell)
	var lava_center: Vector2 = _cell_center(lava_cell)
	if not _expect(not bool(game.call("is_walkable", lava_center)) and not bool(game.call("_can_place_lava_foundation", spawn_cell)), "Unprepared lava should block walking, and a foundation should not fit on ordinary ground."):
		return false
	game.set("selected_building", "drill")
	game.call("_place_building", lava_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(lava_cell) and int((game.get("inventory") as Dictionary).get("wood", 0)) == 3, "A machine placed directly on lava should be rejected without charging materials."):
		return false
	var foundation_key := InputEventKey.new()
	foundation_key.pressed = true
	foundation_key.keycode = KEY_0
	foundation_key.shift_pressed = true
	game.call("_input", foundation_key)
	if not _expect(str(game.get("selected_building")) == "lava_foundation" and game.call("_building_cost", "lava_foundation") == {"steel_plate": 2, "nichrome_bar": 1}, "Shift+0 should select the refractory foundation with its industrial material cost."):
		return false
	game.call("_place_building", lava_cell)
	var foundations: Dictionary = game.get("lava_foundations")
	resources = game.get("resources")
	if not _expect(bool(foundations.get(lava_cell, false)) and bool(game.call("is_walkable", lava_center)) and int((game.get("inventory") as Dictionary).get("steel_plate", 0)) == 0 and int((game.get("inventory") as Dictionary).get("nichrome_bar", 0)) == 0 and int(resources.get(lava_cell, {}).get("remaining", 0)) == 5, "A foundation should open the lava cell for walking, consume its cost and preserve an ore deposit below it."):
		return false
	game.set("selected_building", "drill")
	game.call("_place_building", lava_cell)
	var buildings: Dictionary = game.get("buildings")
	if not _expect(str(buildings.get(lava_cell, {}).get("kind", "")) == "drill" and (game.get("lava_foundations") as Dictionary).has(lava_cell) and int((game.get("resources") as Dictionary).get(lava_cell, {}).get("remaining", 0)) == 5, "A miner should install over the foundation without consuming the buried deposit."):
		return false
	game.call("_remove_building", lava_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(lava_cell) and (game.get("lava_foundations") as Dictionary).has(lava_cell), "Dismantling a machine should leave its foundation in place."):
		return false
	game.call("_remove_building", lava_cell)
	if not _expect(not (game.get("lava_foundations") as Dictionary).has(lava_cell) and not bool(game.call("is_walkable", lava_center)), "Dismantling an empty foundation should restore the lava barrier."):
		return false
	var foundation_state: Dictionary = game.get("lava_foundations")
	foundation_state[lava_cell] = true
	game.set("lava_foundations", foundation_state)
	var building_state: Dictionary = game.get("buildings")
	building_state[lava_cell] = _test_factory_building("drill", 0)
	game.set("buildings", building_state)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the volcanic foundation save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_foundation_found := false
	if current_payload is Dictionary:
		for row_variant in current_payload.get("lava_foundations", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == lava_cell.x and int(row_variant.get("y", -1)) == lava_cell.y:
				saved_foundation_found = true
				break
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and saved_foundation_found, "The current save should include the refractory foundation cell."):
		return false
	game.call("_load_game")
	if not _expect((game.get("lava_foundations") as Dictionary).has(lava_cell) and str((game.get("buildings") as Dictionary).get(lava_cell, {}).get("kind", "")) == "drill" and int((game.get("resources") as Dictionary).get(lava_cell, {}).get("remaining", 0)) == 5, "Loading the current save should restore the foundation, machine and resource beneath lava."):
		return false
	var legacy_payload: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 34
	legacy_payload.erase("lava_foundations")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v34 volcanic migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	if not _expect((game.get("lava_foundations") as Dictionary).has(lava_cell) and str((game.get("buildings") as Dictionary).get(lava_cell, {}).get("kind", "")) == "drill", "Loading v34 should add a free foundation under an existing machine that moved onto newly generated lava."):
		return false
	legacy_payload = (current_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 34
	legacy_payload.erase("lava_foundations")
	legacy_payload["buildings"] = []
	legacy_payload["player"] = [lava_center.x, lava_center.y]
	legacy_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v34 player-on-lava fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	if not _expect((game.get("lava_foundations") as Dictionary).has(lava_cell) and bool(game.call("is_walkable", lava_center)), "Loading v34 should preserve a player standing on newly generated lava with a free foundation."):
		return false
	legacy_payload = (current_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 34
	legacy_payload.erase("lava_foundations")
	legacy_payload["buildings"] = []
	legacy_payload["player"] = [_cell_center(spawn_cell).x, _cell_center(spawn_cell).y]
	legacy_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the empty v34 migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	if not _expect((game.get("lava_foundations") as Dictionary).is_empty() and int((game.get("inventory") as Dictionary).get("nichrome_bar", -1)) == 0, "Loading v34 without legacy structures on lava should not invent foundations or change inventory."):
		return false
	game.set("world_seed", original_seed)
	game.call("_generate_world")
	game.set("inventory", original_inventory)
	game.set("current_layer", original_layer)
	player.position = original_position
	return true


func _verify_environmental_heaters(game: Node) -> bool:
	var player: Node2D = game.get("player") as Node2D
	var original_seed := int(game.get("world_seed"))
	var original_position := player.position
	var original_layer := str(game.get("current_layer"))
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	game.set("world_seed", 24681)
	game.call("_generate_world")
	var generated_biomes: Dictionary = (game.get("biomes") as Dictionary).duplicate(true)
	var frozen_cells: Array[Vector2i] = []
	for cell_variant in generated_biomes:
		var cell: Vector2i = cell_variant
		if str(generated_biomes[cell]) == BIOME_FROZEN and int((game.get("terrain") as Dictionary).get(cell, 1)) != 1:
			frozen_cells.append(cell)
	var spawn_cell: Vector2i = game.get("spawn_cell")
	if not _expect(frozen_cells.size() >= 4 and str(generated_biomes.get(spawn_cell, "")) == "forest", "Each seeded world should contain a frozen land patch while leaving the starter clearing safe."):
		return false
	game.call("_generate_world")
	if not _expect((game.get("biomes") as Dictionary) == generated_biomes, "The same seed should reproduce frozen regions and biome boundaries."):
		return false
	var cold_cell := Vector2i(-1, -1)
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	var city_buildings: Dictionary = game.get("city_buildings")
	var village_buildings: Dictionary = game.get("village_buildings")
	var terrain: Dictionary = game.get("terrain")
	for cell in frozen_cells:
		if cell.x >= 2 and cell.x <= 73 and cell.y >= 2 and cell.y <= 73 and int(terrain.get(cell, 1)) != 1 and int(terrain.get(cell, 1)) != 3 and not resources.has(cell) and not buildings.has(cell) and not city_buildings.has(cell) and not village_buildings.has(cell):
			cold_cell = cell
			break
	if not _expect(cold_cell.x >= 2, "The generated frozen region should have an empty cell for a heater."):
		return false
	var heater_cell := cold_cell
	var belt_cell := heater_cell + Vector2i(1, 0)
	var output_cell := heater_cell + Vector2i(2, 0)
	var range_edge_cell := heater_cell + Vector2i(4, 0)
	var outside_range_cell := heater_cell + Vector2i(5, 0)
	var biomes: Dictionary = game.get("biomes")
	for cell in [heater_cell, belt_cell, output_cell, range_edge_cell, outside_range_cell]:
		biomes[cell] = BIOME_FROZEN
	game.set("biomes", biomes)
	game.set("current_layer", "surface")
	player.position = _cell_center(heater_cell)
	var inventory: Dictionary = original_inventory.duplicate(true)
	inventory["steel_plate"] = 2
	inventory["circuit"] = 1
	game.set("inventory", inventory)
	var heater_key := InputEventKey.new()
	heater_key.pressed = true
	heater_key.keycode = KEY_4
	heater_key.shift_pressed = true
	game.call("_input", heater_key)
	if not _expect(str(game.get("selected_building")) == "heater" and game.call("_building_cost", "heater") == {"steel_plate": 2, "circuit": 1}, "Shift+4 should select an electric heater with its planned steel-and-circuit cost."):
		return false
	game.call("_place_building", heater_cell)
	buildings = game.get("buildings")
	if not _expect(str(buildings.get(heater_cell, {}).get("kind", "")) == "heater" and int((game.get("inventory") as Dictionary).get("steel_plate", -1)) == 0 and int((game.get("inventory") as Dictionary).get("circuit", -1)) == 0, "Placing a heater should consume two steel plates and one circuit."):
		return false
	var generator_cell := heater_cell + Vector2i(-1, 0)
	var belt := _test_factory_building("belt", 0)
	belt["cargo"] = "copper_ore"
	belt["timer"] = 0.55
	buildings[belt_cell] = belt
	buildings[output_cell] = _test_factory_building("belt", 0)
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	var power_states: Dictionary = game.get("power_consumer_states")
	buildings = game.get("buildings")
	if not _expect(str(power_states.get(heater_cell, "")) == "disconnected" and is_equal_approx(float(buildings[belt_cell].get("timer", -1.0)), 0.55) and str(buildings[belt_cell].get("cargo", "")) == "copper_ore", "A heater outside the network should leave cold logistics paused without losing cargo or progress."):
		return false
	var generator := _test_factory_building("power_generator")
	generator["power_charge"] = 0
	buildings[generator_cell] = generator
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	power_states = game.get("power_consumer_states")
	buildings = game.get("buildings")
	if not _expect(str(power_states.get(heater_cell, "")) == "unpowered" and is_equal_approx(float(buildings[belt_cell].get("timer", -1.0)), 0.55) and str(buildings[belt_cell].get("cargo", "")) == "copper_ore", "A heater connected to an empty generator should remain cold and preserve a belt's cargo and progress."):
		return false
	generator = buildings[generator_cell]
	generator["power_charge"] = 1
	buildings[generator_cell] = generator
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	power_states = game.get("power_consumer_states")
	buildings = game.get("buildings")
	if not _expect(str(power_states.get(heater_cell, "")) == "powered" and str(buildings[belt_cell].get("cargo", "")) == "" and str(buildings[output_cell].get("cargo", "")) == "copper_ore", "A powered heater should warm nearby logistics and let the waiting belt resume."):
		return false
	if not _expect(not bool(game.call("_is_cold_unheated", range_edge_cell)) and bool(game.call("_is_cold_unheated", outside_range_cell)), "A powered heater should cover four orthogonal cells and leave the fifth cold."):
		return false
	game.call("_refresh_hud")
	var hud_label: Label = game.get("hud_label") as Label
	if not _expect(hud_label != null and hud_label.text.contains("Bioma: Congelado"), "The HUD should identify the frozen biome."):
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the heater save."):
		return false
	var payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The heater should use the existing compatible save version."):
		return false
	var saved_heater := false
	for row_variant in payload.get("buildings", []):
		if row_variant is Dictionary and int(row_variant.get("x", -1)) == heater_cell.x and int(row_variant.get("y", -1)) == heater_cell.y and str(row_variant.get("kind", "")) == "heater":
			saved_heater = true
			break
	if not _expect(saved_heater, "The current save should serialize an installed heater as a normal building."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings.get(heater_cell, {}).get("kind", "")) == "heater", "Loading an existing-version save should restore the heater."):
		return false
	game.call("_advance_power_grid", 0.0)
	power_states = game.get("power_consumer_states")
	if not _expect(str(power_states.get(heater_cell, "")) == "powered", "A loaded heater should reconnect to its saved generator and network."):
		return false
	game.set("world_seed", original_seed)
	game.call("_generate_world")
	game.set("inventory", original_inventory)
	game.set("current_layer", original_layer)
	player.position = original_position
	return true


func _verify_orbital_survey(game: Node) -> bool:
	var player: Node2D = game.get("player") as Node2D
	var camera: Camera2D = game.get("camera") as Camera2D
	var original_seed := int(game.get("world_seed"))
	var original_position := player.position
	var original_layer := str(game.get("current_layer"))
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var original_survey := bool(game.get("orbital_survey_unlocked"))
	var original_zoom: Vector2 = game.get("normal_camera_zoom")
	game.set("world_seed", 24682)
	game.call("_generate_world")
	game.set("current_layer", "surface")
	game.set("orbital_survey_unlocked", false)
	game.set("orbital_map_active", false)
	var spawn_cell: Vector2i = game.get("spawn_cell")
	var launch_pad_cell := spawn_cell + Vector2i(3, 2)
	player.position = _cell_center(launch_pad_cell)
	camera.position = Vector2.ZERO
	camera.zoom = original_zoom
	var inventory: Dictionary = original_inventory.duplicate(true)
	inventory["steel_plate"] = 6
	inventory["circuit"] = 3
	inventory["aluminum_plate"] = 2
	game.set("inventory", inventory)
	var pad_key := InputEventKey.new()
	pad_key.pressed = true
	pad_key.keycode = KEY_F5
	pad_key.shift_pressed = true
	game.call("_input", pad_key)
	if not _expect(str(game.get("selected_building")) == "orbital_launch_pad" and game.call("_building_cost", "orbital_launch_pad") == {"steel_plate": 6, "circuit": 3, "aluminum_plate": 2}, "Shift+F5 should select the orbital launch pad with its industrial construction cost."):
		return false
	game.call("_place_building", launch_pad_cell)
	var buildings: Dictionary = game.get("buildings")
	if not _expect(str(buildings.get(launch_pad_cell, {}).get("kind", "")) == "orbital_launch_pad" and int((game.get("inventory") as Dictionary).get("steel_plate", -1)) == 0 and int((game.get("inventory") as Dictionary).get("circuit", -1)) == 0 and int((game.get("inventory") as Dictionary).get("aluminum_plate", -1)) == 0, "Placing the launch pad should consume steel, circuits and aluminum."):
		return false
	var map_key := InputEventKey.new()
	map_key.pressed = true
	map_key.keycode = KEY_Z
	game.call("_input", map_key)
	if not _expect(not bool(game.get("orbital_map_active")) and camera.zoom == original_zoom and str(game.get("status_message")).contains("satélite"), "Z should remain locked until the orbital survey satellite launches."):
		return false
	var launch_cost: Dictionary = game.get("ORBITAL_SATELLITE_COST")
	inventory = game.get("inventory")
	for item in launch_cost:
		inventory[item] = int(launch_cost[item])
	inventory["circuit"] = int(launch_cost["circuit"]) - 1
	game.set("inventory", inventory)
	var incomplete_inventory: Dictionary = inventory.duplicate(true)
	var interact_key := InputEventKey.new()
	interact_key.pressed = true
	interact_key.keycode = KEY_E
	game.call("_input", interact_key)
	if not _expect(not bool(game.get("orbital_survey_unlocked")) and (game.get("inventory") as Dictionary) == incomplete_inventory and str(game.get("status_message")).contains("Faltam materiais"), "An incomplete satellite launch should preserve all items and explain the missing components."):
		return false
	inventory["circuit"] = int(launch_cost["circuit"])
	game.set("inventory", inventory)
	game.call("_input", interact_key)
	inventory = game.get("inventory")
	var launch_items_consumed := true
	for item in launch_cost:
		launch_items_consumed = launch_items_consumed and int(inventory.get(item, -1)) == 0
	if not _expect(bool(game.get("orbital_survey_unlocked")) and str(game.get("status_message")).contains("pressione Z") and launch_items_consumed, "A complete satellite launch should unlock the planetary view and consume its launch components once."):
		return false
	game.call("_input", map_key)
	var world_pixels := float(game.get("WORLD_SIZE")) * float(game.get("TILE_SIZE"))
	if not _expect(bool(game.get("orbital_map_active")) and camera.zoom.x < original_zoom.x and is_equal_approx(camera.global_position.x, world_pixels * 0.5) and is_equal_approx(camera.global_position.y, world_pixels * 0.5), "The unlocked orbital view should zoom out and center the whole planet."):
		return false
	game.call("_input", map_key)
	if not _expect(not bool(game.get("orbital_map_active")) and camera.zoom == original_zoom, "Z should return to the normal player camera."):
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the orbital survey save."):
		return false
	var payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and bool(payload.get("orbital_survey_unlocked", false)), "The current save should persist the orbital satellite unlock."):
		return false
	game.call("_load_game")
	if not _expect(bool(game.get("orbital_survey_unlocked")) and not bool(game.get("orbital_map_active")), "Loading the current save should restore the satellite unlock and close the overview camera."):
		return false
	var legacy_payload: Dictionary = (payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 35
	legacy_payload.erase("orbital_survey_unlocked")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(save_file != null, "Could not write the v35 orbital migration fixture."):
		return false
	save_file.store_string(JSON.stringify(legacy_payload))
	save_file.close()
	game.call("_load_game")
	if not _expect(not bool(game.get("orbital_survey_unlocked")) and str((game.get("buildings") as Dictionary).get(launch_pad_cell, {}).get("kind", "")) == "orbital_launch_pad", "Loading v35 should preserve the launch pad and keep orbital view locked until a satellite is launched."):
		return false
	game.set("world_seed", original_seed)
	game.call("_generate_world")
	game.set("inventory", original_inventory)
	game.set("current_layer", original_layer)
	game.set("orbital_survey_unlocked", original_survey)
	game.set("orbital_map_active", false)
	player.position = original_position
	camera.position = Vector2.ZERO
	camera.zoom = original_zoom
	camera.position_smoothing_enabled = true
	return true
