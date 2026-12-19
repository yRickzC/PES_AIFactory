extends "res://tests/verify_module_12.gd"

func _verify_wire_output_logistics(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	if not _expect(east >= 0, "Wire output should use the established east-facing direction."):
		return false
	var mill_cell := Vector2i(70, 50)
	var input_belt_cell := Vector2i(69, 50)
	var output_belt_cell := Vector2i(71, 50)
	var downstream_belt_cell := Vector2i(72, 50)
	var mill := _test_factory_building("wire_mill", east)
	mill["cargo"] = "copper_plate"
	mill["timer"] = 0.98
	var input_belt := _test_factory_building("belt", east)
	input_belt["cargo"] = "copper_plate"
	input_belt["timer"] = 0.64
	var output_belt := _test_factory_building("belt", east)
	var downstream_belt := _test_factory_building("belt", east)
	game.set("buildings", {input_belt_cell: input_belt, mill_cell: mill, output_belt_cell: output_belt, downstream_belt_cell: downstream_belt})
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 0
	game.set("inventory", inventory)
	game.call("_advance_factory", 0.03)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[mill_cell].get("wire_output", -1)) == 2 and str(buildings[input_belt_cell].get("cargo", "")) == "copper_plate" and int(inventory.get("copper_wire", -1)) == 0, "Finishing a plate with an output belt should queue two wires without putting copies in inventory or accepting another input."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[mill_cell].get("wire_output", -1)) == 1 and str(buildings[output_belt_cell].get("cargo", "")) == "copper_wire" and str(buildings[input_belt_cell].get("cargo", "")) == "copper_plate", "An empty output belt should take one pending wire while the input belt waits for the queue to clear."):
		return false
	game.call("_advance_factory", 0.65)
	buildings = game.get("buildings")
	if not _expect(int(buildings[mill_cell].get("wire_output", -1)) == 1 and str(buildings[output_belt_cell].get("cargo", "")).is_empty() and str(buildings[downstream_belt_cell].get("cargo", "")) == "copper_wire", "The belt should move the first wire downstream while the mill retains its second wire."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[mill_cell].get("wire_output", -1)) == 0 and str(buildings[output_belt_cell].get("cargo", "")) == "copper_wire" and str(buildings[input_belt_cell].get("cargo", "")) == "copper_plate", "The second wire should enter the freed output belt exactly once before the mill accepts more input."):
		return false

	var blocked_mill_cell := Vector2i(70, 60)
	var blocked_output_cell := Vector2i(71, 60)
	var blocked_downstream_cell := Vector2i(72, 60)
	var blocked_input_cell := Vector2i(69, 60)
	var blocked_mill := _test_factory_building("wire_mill", east)
	blocked_mill["wire_output"] = 2
	var occupied_output := _test_factory_building("belt", east)
	occupied_output["cargo"] = "iron_plate"
	var free_downstream := _test_factory_building("belt", east)
	var blocked_input := _test_factory_building("belt", east)
	blocked_input["cargo"] = "copper_plate"
	blocked_input["timer"] = 0.64
	game.set("buildings", {blocked_input_cell: blocked_input, blocked_mill_cell: blocked_mill, blocked_output_cell: occupied_output, blocked_downstream_cell: free_downstream})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_mill_cell].get("wire_output", 0)) == 2 and str(buildings[blocked_input_cell].get("cargo", "")) == "copper_plate" and str(buildings[blocked_output_cell].get("cargo", "")) == "iron_plate", "A full output belt should retain both pending wires and hold the next plate on its input belt."):
		return false
	game.set("buildings", {blocked_mill_cell: buildings[blocked_mill_cell], blocked_output_cell: buildings[blocked_output_cell], blocked_downstream_cell: buildings[blocked_downstream_cell]})
	if not _expect(str(game.call("_factory_status")) == "Estiradora aguardando saída: 2 fios pendentes.", "The factory status should report the number of wires waiting behind an occupied output belt."):
		return false
	buildings = game.get("buildings")
	var cleared_output: Dictionary = buildings[blocked_output_cell]
	cleared_output["cargo"] = ""
	cleared_output["timer"] = 0.0
	buildings[blocked_output_cell] = cleared_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_mill_cell].get("wire_output", 0)) == 1 and str(buildings[blocked_output_cell].get("cargo", "")) == "copper_wire", "Clearing the belt should resume the retained output without losing the second wire."):
		return false

	var removal_cell := Vector2i(30, 60)
	var removal_mill := _test_factory_building("wire_mill", east)
	removal_mill["cargo"] = "copper_plate"
	removal_mill["wire_output"] = 2
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(removal_cell)
	game.set("current_layer", "surface")
	game.set("buildings", {removal_cell: removal_mill})
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 3
	inventory["copper_plate"] = 4
	game.set("inventory", inventory)
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("copper_wire", 0)) == 5 and int(inventory.get("copper_plate", 0)) == 5, "Dismantling the wire mill should return its pending wires and input plate to inventory."):
		return false

	var mill_v18_cell := Vector2i(60, 60)
	var input_v18_cell := Vector2i(59, 60)
	var output_v18_cell := Vector2i(61, 60)
	var downstream_v18_cell := Vector2i(62, 60)
	var mill_v18 := _test_factory_building("wire_mill", east)
	mill_v18["wire_output"] = 1
	var input_v18 := _test_factory_building("belt", east)
	input_v18["cargo"] = "copper_plate"
	input_v18["timer"] = 0.7
	var output_v18 := _test_factory_building("belt", east)
	output_v18["cargo"] = "iron_plate"
	output_v18["timer"] = 0.4
	var downstream_v18 := _test_factory_building("belt", east)
	game.set("buildings", {input_v18_cell: input_v18, mill_v18_cell: mill_v18, output_v18_cell: output_v18, downstream_v18_cell: downstream_v18})
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 0
	game.set("inventory", inventory)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 wire-output save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_mill_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == mill_v18_cell.x and int(row_variant.get("y", -1)) == mill_v18_cell.y:
				saved_mill_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_mill_row.get("wire_output", -1)) == 1, "Save v26 should persist one pending wire in the machine-specific output buffer."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[mill_v18_cell].get("wire_output", -1)) == 1 and str(buildings[input_v18_cell].get("cargo", "")) == "copper_plate" and is_equal_approx(float(buildings[input_v18_cell].get("timer", -1.0)), 0.7) and str(buildings[output_v18_cell].get("cargo", "")) == "iron_plate" and is_equal_approx(float(buildings[output_v18_cell].get("timer", -1.0)), 0.4), "Loading v26 should restore pending output, a held input plate and the occupied output belt."):
		return false
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[mill_v18_cell].get("wire_output", -1)) == 1 and str(buildings[input_v18_cell].get("cargo", "")) == "copper_plate", "A loaded output queue should keep waiting while its saved output belt remains occupied."):
		return false
	output_v18 = buildings[output_v18_cell]
	output_v18["cargo"] = ""
	output_v18["timer"] = 0.0
	buildings[output_v18_cell] = output_v18
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[mill_v18_cell].get("wire_output", -1)) == 0 and str(buildings[output_v18_cell].get("cargo", "")) == "copper_wire" and str(buildings[input_v18_cell].get("cargo", "")) == "copper_plate", "A loaded machine should resume output first and retain its next plate until the queue is empty."):
		return false
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[input_v18_cell].get("cargo", "")).is_empty() and str(buildings[mill_v18_cell].get("cargo", "")) == "copper_plate", "The input belt should resume once the loaded output buffer is clear."):
		return false

	var migration_mill_cell := Vector2i(40, 60)
	var migration_mill := _test_factory_building("wire_mill", east)
	migration_mill["cargo"] = "copper_plate"
	migration_mill["timer"] = 0.4
	game.set("buildings", {migration_mill_cell: migration_mill})
	game.call("_save_game")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 wire-mill migration fixture."):
		return false
	var legacy_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(legacy_payload is Dictionary, "The wire-mill migration fixture should remain valid JSON."):
		return false
	legacy_payload["save_version"] = 13
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("wire_output")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v13 wire-mill migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[migration_mill_cell].get("wire_output", -1)) == 0 and str(buildings[migration_mill_cell].get("cargo", "")) == "copper_plate" and is_equal_approx(float(buildings[migration_mill_cell].get("timer", -1.0)), 0.4), "A v13 save should default the new output buffer to empty while retaining a wire mill's input and progress."):
		return false
	return true


func _verify_circuit_assembler(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var west := directions.find(Vector2i(-1, 0))
	var north := directions.find(Vector2i(0, -1))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and west >= 0 and north >= 0 and south >= 0, "Circuit assembly should use all four established belt directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var build_cell := Vector2i(12, 24)
	player.position = _cell_center(build_cell)
	game.set("current_layer", "surface")
	game.set("buildings", {})
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources.erase(build_cell)
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[build_cell] = 0
	game.set("terrain", terrain)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 2
	inventory["circuit"] = 1
	game.set("inventory", inventory)
	var build_key := InputEventKey.new()
	build_key.pressed = true
	build_key.keycode = KEY_F9
	game.call("_input", build_key)
	game.call("_place_building", build_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(build_cell, {}).get("kind", "")) == "circuit_assembler" and int(inventory.get("iron_plate", -1)) == 0 and int(inventory.get("circuit", -1)) == 0 and str(game.call("_building_name", "circuit_assembler")) == "Montadora de circuitos", "F9 should select the circuit assembler and charge two iron plates and one circuit."):
		return false

	var assembler_cell := Vector2i(20, 20)
	var west_belt_cell := Vector2i(19, 20)
	var east_belt_cell := Vector2i(21, 20)
	var north_belt_cell := Vector2i(20, 19)
	var south_belt_cell := Vector2i(20, 21)
	var west_belt := _test_factory_building("belt", east)
	west_belt["cargo"] = "copper_wire"
	west_belt["timer"] = 0.64
	var east_belt := _test_factory_building("belt", west)
	east_belt["cargo"] = "copper_wire"
	east_belt["timer"] = 0.64
	var north_belt := _test_factory_building("belt", south)
	north_belt["cargo"] = "iron_plate"
	north_belt["timer"] = 0.64
	var south_belt := _test_factory_building("belt", north)
	south_belt["cargo"] = "copper_wire"
	south_belt["timer"] = 0.64
	var assembler := _test_factory_building("circuit_assembler", east)
	game.set("buildings", {west_belt_cell: west_belt, east_belt_cell: east_belt, north_belt_cell: north_belt, south_belt_cell: south_belt, assembler_cell: assembler})
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 0
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	var input_buffer: Dictionary = buildings[assembler_cell].get("input_buffer", {})
	if not _expect(int(input_buffer.get("copper_wire", 0)) == 2 and int(input_buffer.get("iron_plate", 0)) == 1 and str(buildings[south_belt_cell].get("cargo", "")) == "copper_wire" and int(inventory.get("circuit", 0)) == 0, "The assembler should accept mixed inputs up to the recipe limit and leave an excess wire on its belt."):
		return false
	if not _expect(str(game.call("_factory_status")) == "Montadora aguardando espaço para fios.", "The factory status should explain that an excess wire is blocked by the full assembler input."):
		return false

	var invalid_belt := _test_factory_building("belt", south)
	invalid_belt["cargo"] = "carbon_ore"
	invalid_belt["timer"] = 0.64
	var invalid_belt_cell := Vector2i(20, 19)
	game.set("buildings", {assembler_cell: buildings[assembler_cell], invalid_belt_cell: invalid_belt})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[invalid_belt_cell].get("cargo", "")) == "carbon_ore" and int(buildings[assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 2 and str(game.call("_factory_status")) == "Montadora bloqueada: aceita fios de cobre ou níquel e placas de ferro.", "The assembler should keep incompatible cargo on the belt and report why it cannot accept it."):
		return false

	var buffered_assembler: Dictionary = buildings[assembler_cell]
	buffered_assembler["timer"] = 1.48
	game.set("buildings", {assembler_cell: buffered_assembler})
	game.call("_advance_factory", 0.03)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("circuit", 0)) == 1 and (buildings[assembler_cell].get("input_buffer", {}) as Dictionary).is_empty(), "Finishing one 1.5-second cycle should consume one recipe and create one circuit; circuit=%d buffer=%s timer=%.2f." % [int(inventory.get("circuit", 0)), str(buildings[assembler_cell].get("input_buffer", {})), float(buildings[assembler_cell].get("timer", -1.0))]):
		return false
	var waiting_wire := _test_factory_building("belt", north)
	waiting_wire["cargo"] = "copper_wire"
	waiting_wire["timer"] = 0.64
	game.set("buildings", {south_belt_cell: waiting_wire, assembler_cell: buildings[assembler_cell]})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 1 and str(buildings[south_belt_cell].get("cargo", "")).is_empty(), "A waiting wire should enter the assembler after its previous recipe completes."):
		return false

	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 2
	inventory["iron_plate"] = 1
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.call("_craft_circuit")
	if not _expect(int((game.get("inventory") as Dictionary).get("circuit", 0)) == 1 and int((game.get("inventory") as Dictionary).get("copper_wire", 0)) == 0 and int((game.get("inventory") as Dictionary).get("iron_plate", 0)) == 0, "Manual circuit crafting should remain available alongside the assembler."):
		return false

	var removal_cell := Vector2i(30, 60)
	var partial_assembler := _test_factory_building("circuit_assembler", east)
	partial_assembler["input_buffer"] = {"copper_wire": 1, "iron_plate": 1}
	partial_assembler["circuit_output"] = 1
	player.position = _cell_center(removal_cell)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 0
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: partial_assembler})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("copper_wire", 0)) == 1 and int(inventory.get("iron_plate", 0)) == 2 and int(inventory.get("circuit", 0)) == 1, "Dismantling an assembler should return buffered components, its pending circuit and half of its iron-plate construction cost."):
		return false

	var save_cell := Vector2i(40, 30)
	var save_assembler := _test_factory_building("circuit_assembler", east)
	save_assembler["input_buffer"] = {"copper_wire": 2, "iron_plate": 1}
	save_assembler["timer"] = 0.7
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 0
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {save_cell: save_assembler})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the circuit-assembler save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_cell.x and int(row_variant.get("y", -1)) == save_cell.y:
				saved_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_row.get("input_buffer", {}).get("copper_wire", 0)) == 2 and int(saved_row.get("input_buffer", {}).get("iron_plate", 0)) == 1 and is_equal_approx(float(saved_row.get("timer", -1.0)), 0.7), "Save v26 should preserve the assembler input buffer and partial cycle progress."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_cell].get("input_buffer", {}).get("copper_wire", 0)) == 2 and int(buildings[save_cell].get("input_buffer", {}).get("iron_plate", 0)) == 1 and is_equal_approx(float(buildings[save_cell].get("timer", -1.0)), 0.7), "Loading v26 should restore the full recipe and its partial progress."):
		return false
	game.call("_advance_factory", 0.8)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("circuit", 0)) == 1 and (buildings[save_cell].get("input_buffer", {}) as Dictionary).is_empty(), "The restored cycle should finish once and consume its saved ingredients."):
		return false

	var migration_assembler_cell := Vector2i(50, 30)
	var migration_mill_cell := Vector2i(51, 30)
	var migration_assembler := _test_factory_building("circuit_assembler", east)
	migration_assembler["input_buffer"] = {"copper_wire": 2, "iron_plate": 1}
	migration_assembler["timer"] = 1.0
	var migration_mill := _test_factory_building("wire_mill", east)
	migration_mill["wire_output"] = 1
	game.set("buildings", {migration_assembler_cell: migration_assembler, migration_mill_cell: migration_mill})
	game.call("_save_game")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the current save for the v14 migration fixture."):
		return false
	var legacy_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(legacy_payload is Dictionary, "The v14 migration fixture should be valid JSON."):
		return false
	legacy_payload["save_version"] = 14
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("input_buffer")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v14 migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect((buildings[migration_assembler_cell].get("input_buffer", {}) as Dictionary).is_empty() and is_equal_approx(float(buildings[migration_assembler_cell].get("timer", -1.0)), 0.0) and int(buildings[migration_mill_cell].get("wire_output", 0)) == 1, "A v14 save should initialize the new assembler buffer empty and preserve existing wire-mill output."):
		return false
	return true
