extends "res://tests/verify_module_32.gd"


func _verify_core_05() -> bool:
	if not await _verify_update_056():
		return false
	return await super._verify_core_05()


func _verify_update_056() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var game_ui: Node = game.get("game_ui")
	var build_buttons: Dictionary = game_ui.get("_build_buttons")
	var key := InputEventKey.new()
	key.pressed = true
	key.keycode = KEY_F2
	key.shift_pressed = true
	game.call("_input", key)
	if not _expect(build_buttons.has("cooler") and str(game.get("selected_building")) == "cooler" and game.call("_building_cost", "cooler") == {"aluminum_plate": 2, "steel_plate": 1, "circuit": 1}, "The cooler should be available in the touch hotbar, on Shift+F2 and with its aluminum, steel and circuit cost."):
		game.queue_free()
		return false
	var spawn: Vector2i = game.get("spawn_cell")
	var cooler_cell := spawn + Vector2i(4, 4)
	var belt_cell := cooler_cell + Vector2i(1, 0)
	var output_cell := cooler_cell + Vector2i(2, 0)
	var generator_cell := cooler_cell + Vector2i(0, -1)
	var range_edge_cell := cooler_cell + Vector2i(4, 0)
	var outside_range_cell := cooler_cell + Vector2i(5, 0)
	var lower_threshold_cell := spawn + Vector2i(0, 1)
	var lower_cold_cell := spawn + Vector2i(0, 2)
	var upper_threshold_cell := spawn + Vector2i(0, 3)
	var upper_hot_cell := spawn + Vector2i(0, 4)
	var temperatures: Dictionary = game.get("biome_temperature_by_cell")
	for cell in [cooler_cell, belt_cell, output_cell, range_edge_cell, outside_range_cell]:
		temperatures[cell] = 0.95
	temperatures[spawn] = 0.5
	temperatures[lower_threshold_cell] = 0.28
	temperatures[lower_cold_cell] = 0.27
	temperatures[upper_threshold_cell] = 0.82
	temperatures[upper_hot_cell] = 0.83
	game.set("biome_temperature_by_cell", temperatures)
	var biomes: Dictionary = game.get("biomes")
	for cell in [cooler_cell, belt_cell, output_cell, range_edge_cell, outside_range_cell, lower_threshold_cell, lower_cold_cell, upper_threshold_cell, upper_hot_cell]:
		biomes[cell] = "forest"
	game.set("biomes", biomes)
	var buildings: Dictionary = game.get("buildings")
	buildings[cooler_cell] = _test_factory_building("cooler")
	var belt_building := _test_factory_building("belt")
	belt_building["timer"] = 0.55
	belt_building["cargo"] = "copper_ore"
	buildings[belt_cell] = belt_building
	buildings[output_cell] = _test_factory_building("belt")
	buildings[generator_cell] = _test_factory_building("power_generator")
	game.set("buildings", buildings)
	if not _expect(bool(game.call("_is_cold_unheated", belt_cell)) and bool(game.call("_is_cold_unheated", outside_range_cell)) and not bool(game.call("_is_cold_unheated", spawn)) and bool(game.call("_is_cold_unheated", lower_cold_cell)) and not bool(game.call("_is_cold_unheated", lower_threshold_cell)) and not bool(game.call("_is_cold_unheated", upper_threshold_cell)) and bool(game.call("_is_cold_unheated", upper_hot_cell)), "Temperature limits should leave moderate cells active and pause cells just outside both industrial thresholds."):
		game.queue_free()
		return false
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	var paused_belt: Dictionary = buildings[belt_cell]
	var power_states: Dictionary = game.get("power_consumer_states")
	if not _expect(str(power_states.get(cooler_cell, "")) == "unpowered" and is_equal_approx(float(paused_belt.get("timer", -1.0)), 0.55) and str(paused_belt.get("cargo", "")) == "copper_ore" and str(game.call("_power_grid_hud_text")).contains("Clima:"), "An unpowered cooler should take one capacity slot, report hot work and preserve its belt cargo and timer."):
		game.queue_free()
		return false
	var generator: Dictionary = buildings[generator_cell]
	generator["power_charge"] = 2
	buildings[generator_cell] = generator
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.2)
	buildings = game.get("buildings")
	power_states = game.get("power_consumer_states")
	var resumed_output: Dictionary = buildings[output_cell]
	if not _expect(str(power_states.get(cooler_cell, "")) == "powered" and not bool(game.call("_is_cold_unheated", belt_cell)) and not bool(game.call("_is_cold_unheated", range_edge_cell)) and bool(game.call("_is_cold_unheated", outside_range_cell)) and str(resumed_output.get("cargo", "")) == "copper_ore" and not str(game.call("_power_grid_hud_text")).contains("Clima:"), "A powered cooler should resume hot logistics through the four-cell range edge and clear the pause while leaving the fifth cell hot."):
		game.queue_free()
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the cooler save."):
		game.queue_free()
		return false
	var payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_cooler := false
	if payload is Dictionary:
		for row_variant in payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == cooler_cell.x and int(row_variant.get("y", -1)) == cooler_cell.y and str(row_variant.get("kind", "")) == "cooler":
				saved_cooler = true
				break
	var persistence_ok := _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and saved_cooler, "A cooler should persist as an ordinary building in the current save.")
	game.call("_load_game")
	buildings = game.get("buildings")
	persistence_ok = persistence_ok and _expect(str(buildings.get(cooler_cell, {}).get("kind", "")) == "cooler", "Loading the existing save format should restore the cooler and its power network.")
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	return persistence_ok
