extends "res://tests/verify_module_11.gd"

func _verify_electric_drilling(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	if not _expect(east >= 0, "Electric drilling should use the established east-facing direction."):
		return false
	var drill_cell := Vector2i(10, 10)
	var belt_cell := Vector2i(11, 10)
	var generator_cell := Vector2i(12, 10)
	var biomes: Dictionary = game.get("biomes")
	for y in range(8, 34):
		for x in range(8, 35):
			biomes[Vector2i(x, y)] = "forest"
	game.set("biomes", biomes)
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources[drill_cell] = {"kind": "copper_ore", "remaining": 3, "deposit_id": "electric-drill-test"}
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[drill_cell] = 0
	game.set("terrain", terrain)
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(drill_cell)
	game.set("current_layer", "surface")
	game.set("direction_index", east)
	game.set("selected_building", "electric_drill")
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 3
	inventory["circuit"] = 2
	game.set("inventory", inventory)
	game.set("buildings", {})
	game.call("_place_building", drill_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(drill_cell, {}).get("kind", "")) == "electric_drill" and int(buildings[drill_cell].get("direction", -1)) == east and int(inventory.get("iron_plate", -1)) == 0 and int(inventory.get("circuit", -1)) == 0, "The electric drill should place on an active mineral deposit and charge its iron/circuit cost."):
		return false
	var belt := _test_factory_building("belt", east)
	var generator := _test_factory_building("power_generator")
	generator["power_charge"] = 3
	buildings[belt_cell] = belt
	buildings[generator_cell] = generator
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.55)
	buildings = game.get("buildings")
	resources = game.get("resources")
	var consumer_states: Dictionary = game.get("power_consumer_states")
	if not _expect(int(resources[drill_cell].get("remaining", 0)) == 2 and str(buildings[belt_cell].get("cargo", "")) == "copper_ore" and is_equal_approx(float(buildings[drill_cell].get("timer", -1.0)), 0.0) and str(consumer_states.get(drill_cell, "")) == "powered", "A powered electric drill should mine one surface ore and send it to its facing belt."):
		return false
	if not _expect(str(game.call("_factory_status")) == "Perfuradora elétrica ligada.", "The factory status should identify a working electric drill."):
		return false

	var drill: Dictionary = buildings[drill_cell]
	drill["timer"] = 0.4
	belt = _test_factory_building("belt", east)
	generator = _test_factory_building("power_generator")
	resources[drill_cell]["remaining"] = 3
	generator["power_charge"] = 0
	buildings = {drill_cell: drill, belt_cell: belt, generator_cell: generator}
	game.set("resources", resources)
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.2)
	buildings = game.get("buildings")
	resources = game.get("resources")
	consumer_states = game.get("power_consumer_states")
	if not _expect(int(resources[drill_cell].get("remaining", 0)) == 3 and is_equal_approx(float(buildings[drill_cell].get("timer", -1.0)), 0.4) and str(buildings[belt_cell].get("cargo", "")) == "" and str(consumer_states.get(drill_cell, "")) == "unpowered", "An unpowered electric drill should preserve its deposit and progress until the grid supplies it."):
		return false
	if not _expect(str(game.call("_factory_status")) == "Perfuradora elétrica sem energia.", "The factory status should identify an electric drill waiting for power."):
		return false

	drill = buildings[drill_cell]
	drill["timer"] = 0.4
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 3
	buildings = {drill_cell: drill, generator_cell: generator}
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.2)
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(int(resources[drill_cell].get("remaining", 0)) == 3 and is_equal_approx(float(buildings[drill_cell].get("timer", -1.0)), 0.55), "An electric drill without an output belt should wait at completed progress without consuming ore."):
		return false

	drill = buildings[drill_cell]
	drill["timer"] = 0.3
	belt = _test_factory_building("belt", east)
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 3
	resources[drill_cell]["remaining"] = 0
	buildings = {drill_cell: drill, belt_cell: belt, generator_cell: generator}
	game.set("resources", resources)
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(int(resources[drill_cell].get("remaining", -1)) == 0 and is_equal_approx(float(buildings[drill_cell].get("timer", -1.0)), 0.0) and str(buildings[belt_cell].get("cargo", "")) == "", "An electric drill should stop and clear progress at an exhausted deposit."):
		return false
	resources[drill_cell]["remaining"] = 3
	game.set("resources", resources)

	drill = buildings[drill_cell]
	drill["timer"] = 0.5
	belt = _test_factory_building("belt", east)
	belt["cargo"] = "iron_ore"
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 3
	buildings = {drill_cell: drill, belt_cell: belt, generator_cell: generator}
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(int(resources[drill_cell].get("remaining", 0)) == 3 and is_equal_approx(float(buildings[drill_cell].get("timer", -1.0)), 0.55) and str(buildings[belt_cell].get("cargo", "")) == "iron_ore", "A blocked output belt should retain both the drill's progress and the deposit."):
		return false

	var mechanical_cell := Vector2i(20, 20)
	var mechanical_belt_cell := Vector2i(21, 20)
	resources[mechanical_cell] = {"kind": "iron_ore", "remaining": 2, "deposit_id": "mechanical-drill-test"}
	game.set("resources", resources)
	var mechanical_drill := _test_factory_building("drill", east)
	mechanical_drill["timer"] = 1.6
	var mechanical_belt := _test_factory_building("belt", east)
	game.set("buildings", {mechanical_cell: mechanical_drill, mechanical_belt_cell: mechanical_belt})
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(int(resources[mechanical_cell].get("remaining", 0)) == 1 and str(buildings[mechanical_belt_cell].get("cargo", "")) == "iron_ore", "The existing mechanical drill should continue working without electrical power."):
		return false

	var priority_generator_cell := Vector2i(30, 30)
	var priority_drill_cell := Vector2i(31, 30)
	var refinery_cell := Vector2i(32, 30)
	var pumpjack_cell := Vector2i(30, 31)
	var priority_generator := _test_factory_building("power_generator")
	priority_generator["power_charge"] = 6
	game.set("buildings", {
		priority_generator_cell: priority_generator,
		priority_drill_cell: _test_factory_building("electric_drill"),
		refinery_cell: _test_factory_building("refinery"),
		pumpjack_cell: _test_factory_building("pumpjack"),
	})
	game.call("_advance_power_grid", 0.0)
	var priority_status: Dictionary = game.get("power_grid_status")
	consumer_states = game.get("power_consumer_states")
	if not _expect(int(priority_status.get("capacity", -1)) == 2 and int(priority_status.get("demand", -1)) == 3 and int(priority_status.get("unpowered", -1)) == 1 and str(consumer_states.get(priority_drill_cell, "")) == "powered" and str(consumer_states.get(refinery_cell, "")) == "powered" and str(consumer_states.get(pumpjack_cell, "")) == "unpowered", "The electric drill should join the existing stable row-major power allocation when demand exceeds generator capacity."):
		return false

	var downstream_belt_cell := Vector2i(12, 10)
	var save_generator_cell := Vector2i(9, 10)
	drill = _test_factory_building("electric_drill", east)
	drill["timer"] = 0.55
	belt = _test_factory_building("belt", east)
	belt["cargo"] = "copper_ore"
	belt["timer"] = 0.64
	var downstream_belt := _test_factory_building("belt", east)
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 3
	resources = (game.get("resources") as Dictionary).duplicate(true)
	resources[drill_cell] = {"kind": "copper_ore", "remaining": 3, "deposit_id": "electric-drill-save-test"}
	game.set("resources", resources)
	game.set("buildings", {
		drill_cell: drill,
		belt_cell: belt,
		downstream_belt_cell: downstream_belt,
		save_generator_cell: generator,
	})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the electric drill save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The electric drill should persist in the current versioned save."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(str(buildings.get(drill_cell, {}).get("kind", "")) == "electric_drill" and is_equal_approx(float(buildings.get(drill_cell, {}).get("timer", -1.0)), 0.549) and str(buildings.get(belt_cell, {}).get("cargo", "")) == "copper_ore" and is_equal_approx(float(buildings.get(belt_cell, {}).get("timer", -1.0)), 0.64) and int(buildings.get(save_generator_cell, {}).get("power_charge", -1)) == 3 and int(resources.get(drill_cell, {}).get("remaining", -1)) == 3, "Save/load should preserve the electric drill, its near-complete cycle, moving ore, deposit and generator charge in v26."):
		return false
	biomes = game.get("biomes")
	for y in range(8, 34):
		for x in range(8, 35):
			biomes[Vector2i(x, y)] = "forest"
	game.set("biomes", biomes)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "" and str(buildings[downstream_belt_cell].get("cargo", "")) == "copper_ore" and int(resources[drill_cell].get("remaining", 0)) == 3, "A saved belt should resume its route before the drill consumes its preserved deposit."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "copper_ore" and int(resources[drill_cell].get("remaining", 0)) == 2, "The saved electric drill should resume once its output belt is clear."):
		return false
	return true


func _verify_copper_wire_mill(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	if not _expect(east >= 0, "The copper-wire line should use the established east-facing direction."):
		return false
	var mill_cell := Vector2i(12, 20)
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(mill_cell)
	game.set("current_layer", "surface")
	game.set("direction_index", east)
	game.set("buildings", {})
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources.erase(mill_cell)
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[mill_cell] = 0
	game.set("terrain", terrain)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 2
	inventory["circuit"] = 1
	inventory["copper_plate"] = 0
	inventory["copper_wire"] = 0
	game.set("inventory", inventory)
	var build_key := InputEventKey.new()
	build_key.pressed = true
	build_key.keycode = KEY_F8
	game.call("_input", build_key)
	game.call("_place_building", mill_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(mill_cell, {}).get("kind", "")) == "wire_mill" and int(inventory.get("iron_plate", -1)) == 0 and int(inventory.get("circuit", -1)) == 0 and str(game.call("_building_name", "wire_mill")) == "Estiradora de fio", "F8 should select the copper-wire mill and construction should charge two iron plates and one circuit."):
		return false

	var smelter_cell := Vector2i(10, 20)
	var belt_cell := Vector2i(11, 20)
	var smelter := _test_factory_building("smelter", east)
	smelter["ore_buffer"] = {"copper_ore": 1}
	smelter["timer"] = 2.2
	var belt := _test_factory_building("belt", east)
	game.set("buildings", {smelter_cell: smelter, belt_cell: belt, mill_cell: buildings[mill_cell]})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[smelter_cell].get("ore_buffer", {}).get("copper_ore", 0)) == 0 and str(buildings[belt_cell].get("cargo", "")) == "copper_plate" and int(inventory.get("copper_plate", -1)) == 0, "A completed smelter should send its plate to the facing empty belt instead of duplicating it in inventory; ore=%d cargo=%s inventory=%d." % [int(buildings[smelter_cell].get("ore_buffer", {}).get("copper_ore", 0)), str(buildings[belt_cell].get("cargo", "")), int(inventory.get("copper_plate", -1))]):
		return false
	game.call("_advance_factory", 0.65)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "" and str(buildings[mill_cell].get("cargo", "")) == "copper_plate" and is_equal_approx(float(buildings[mill_cell].get("timer", -1.0)), 0.65), "The belt should transfer one copper plate into the empty wire mill and its processing timer should advance."):
		return false
	game.call("_advance_factory", 0.36)
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(int(inventory.get("copper_wire", 0)) == 2 and str(buildings[mill_cell].get("cargo", "")) == "", "One processed copper plate should yield exactly two wires after one second."):
		return false

	var fallback_cell := Vector2i(30, 20)
	var fallback_smelter := _test_factory_building("smelter", east)
	fallback_smelter["ore_buffer"] = {"carbon_ore": 1}
	fallback_smelter["timer"] = 2.19
	game.set("buildings", {fallback_cell: fallback_smelter})
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_plate"] = 0
	game.set("inventory", inventory)
	game.call("_advance_factory", 0.02)
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(int(inventory.get("copper_plate", 0)) == 1 and int(buildings[fallback_cell].get("ore_buffer", {}).get("carbon_ore", 0)) == 0, "Without a belt in its output direction, the smelter should preserve the existing inventory fallback and carbon equivalence."):
		return false

	var blocked_smelter_cell := Vector2i(20, 30)
	var blocked_belt_cell := Vector2i(21, 30)
	var downstream_belt_cell := Vector2i(22, 30)
	var blocked_smelter := _test_factory_building("smelter", east)
	blocked_smelter["ore_buffer"] = {"iron_ore": 1}
	blocked_smelter["timer"] = 2.2
	var occupied_belt := _test_factory_building("belt", east)
	occupied_belt["cargo"] = "refined_fuel"
	occupied_belt["timer"] = 0.64
	var downstream_belt := _test_factory_building("belt", east)
	game.set("buildings", {blocked_smelter_cell: blocked_smelter, blocked_belt_cell: occupied_belt, downstream_belt_cell: downstream_belt})
	if not _expect(str(game.call("_factory_status")) == "Fundidora (Automático) aguardando espaço para placa de ferro na esteira.", "The factory status should explain which mode and product are blocked by a full output belt."):
		return false
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_smelter_cell].get("ore_buffer", {}).get("iron_ore", 0)) == 1 and is_equal_approx(float(buildings[blocked_smelter_cell].get("timer", 0.0)), 2.2) and str(buildings[downstream_belt_cell].get("cargo", "")) == "refined_fuel", "A blocked smelter should retain its ore and completed progress while the belt preserves and moves its existing cargo."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_smelter_cell].get("ore_buffer", {}).get("iron_ore", 0)) == 0 and str(buildings[blocked_belt_cell].get("cargo", "")) == "iron_plate", "The smelter should resume once the occupied output belt clears and deliver one plate exactly once."):
		return false

	var incompatible_belt_cell := Vector2i(49, 40)
	var incompatible_mill_cell := Vector2i(50, 40)
	var incompatible_belt := _test_factory_building("belt", east)
	incompatible_belt["cargo"] = "iron_plate"
	incompatible_belt["timer"] = 0.64
	var empty_mill := _test_factory_building("wire_mill")
	game.set("buildings", {incompatible_belt_cell: incompatible_belt, incompatible_mill_cell: empty_mill})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[incompatible_belt_cell].get("cargo", "")) == "iron_plate" and str(buildings[incompatible_mill_cell].get("cargo", "")).is_empty() and str(game.call("_factory_status")) == "Estiradora bloqueada: aceita placa de cobre ou barra de níquel.", "An iron plate should stay on its belt when aimed at the wire mill, with a clear status message."):
		return false

	var full_belt_cell := Vector2i(59, 40)
	var full_mill_cell := Vector2i(60, 40)
	var full_belt := _test_factory_building("belt", east)
	full_belt["cargo"] = "copper_plate"
	full_belt["timer"] = 0.64
	var loaded_mill := _test_factory_building("wire_mill")
	loaded_mill["cargo"] = "copper_plate"
	loaded_mill["timer"] = 0.95
	game.set("buildings", {full_belt_cell: full_belt, full_mill_cell: loaded_mill})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[full_belt_cell].get("cargo", "")) == "copper_plate" and str(buildings[full_mill_cell].get("cargo", "")) == "copper_plate" and str(game.call("_factory_status")) == "Estiradora aguardando espaço na entrada.", "A belt should retain its copper plate while the wire mill already has an input."):
		return false
	game.call("_advance_factory", 0.04)
	buildings = game.get("buildings")
	if not _expect(str(buildings[full_belt_cell].get("cargo", "")) == "copper_plate" and str(buildings[full_mill_cell].get("cargo", "")).is_empty(), "The mill should process its existing plate before the belt can deliver the next one."):
		return false
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[full_belt_cell].get("cargo", "")).is_empty() and str(buildings[full_mill_cell].get("cargo", "")) == "copper_plate", "The waiting belt should resume automatically after the wire mill clears its input."):
		return false

	var save_smelter_cell := Vector2i(40, 30)
	var save_belt_cell := Vector2i(41, 30)
	var save_mill_cell := Vector2i(42, 30)
	var save_smelter := _test_factory_building("smelter", east)
	save_smelter["ore_buffer"] = {"copper_ore": 1}
	save_smelter["timer"] = 2.2
	var save_belt := _test_factory_building("belt", east)
	save_belt["cargo"] = "copper_plate"
	save_belt["timer"] = 0.4
	var save_mill := _test_factory_building("wire_mill")
	save_mill["cargo"] = "copper_plate"
	save_mill["timer"] = 0.7
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {save_smelter_cell: save_smelter, save_belt_cell: save_belt, save_mill_cell: save_mill})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the smelter and wire-mill save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The wire mill should persist in the current versioned save."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_smelter_cell].get("ore_buffer", {}).get("copper_ore", 0)) == 1 and is_equal_approx(float(buildings[save_smelter_cell].get("timer", -1.0)), 2.2) and str(buildings[save_belt_cell].get("cargo", "")) == "copper_plate" and is_equal_approx(float(buildings[save_belt_cell].get("timer", -1.0)), 0.4) and str(buildings[save_mill_cell].get("cargo", "")) == "copper_plate" and is_equal_approx(float(buildings[save_mill_cell].get("timer", -1.0)), 0.7), "Save/load should preserve queued ore, a full belt and a partially processed wire-mill input in v26."):
		return false
	var resumed_belt: Dictionary = buildings[save_belt_cell]
	resumed_belt["cargo"] = ""
	resumed_belt["timer"] = 0.0
	buildings[save_belt_cell] = resumed_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_smelter_cell].get("ore_buffer", {}).get("copper_ore", 0)) == 0 and str(buildings[save_belt_cell].get("cargo", "")) == "copper_plate" and is_equal_approx(float(buildings[save_mill_cell].get("timer", 0.0)), 0.71), "The saved smelter should resume into the cleared belt while the saved mill continues its cycle."):
		return false
	game.call("_advance_factory", 0.30)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("copper_wire", 0)) == 2 and str(buildings[save_belt_cell].get("cargo", "")) == "copper_plate" and str(buildings[save_mill_cell].get("cargo", "")).is_empty(), "After loading, the mill should finish its first plate while the belt safely waits with the next one."):
		return false
	game.call("_advance_factory", 0.35)
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_belt_cell].get("cargo", "")).is_empty() and str(buildings[save_mill_cell].get("cargo", "")) == "copper_plate", "A saved belt should deliver the waiting plate once the restored wire mill becomes free."):
		return false
	game.call("_advance_factory", 0.66)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("copper_wire", 0)) == 4 and str((game.get("buildings") as Dictionary)[save_mill_cell].get("cargo", "")).is_empty(), "The resumed line should finish the next plate into exactly two additional wires."):
		return false
	return true
