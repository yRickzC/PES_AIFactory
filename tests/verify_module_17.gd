extends "res://tests/verify_module_16.gd"

func _verify_belt_splitter(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var west := directions.find(Vector2i(-1, 0))
	var north := directions.find(Vector2i(0, -1))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and west >= 0 and north >= 0 and south >= 0, "The belt splitter should use all four established directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var build_cell := Vector2i(15, 26)
	player.position = _cell_center(build_cell)
	game.set("current_layer", "surface")
	game.set("buildings", {})
	game.set("vehicle_state", {"exists": false, "position": Vector2.ZERO, "fuel": 0, "fuel_timer": 0.0, "mounted": false})
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources.erase(build_cell)
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[build_cell] = 0
	game.set("terrain", terrain)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 4
	inventory["circuit"] = 2
	inventory["aluminum_plate"] = 2
	game.set("inventory", inventory)
	var build_key := InputEventKey.new()
	build_key.pressed = true
	build_key.keycode = KEY_F11
	game.call("_input", build_key)
	game.call("_place_building", build_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(build_cell, {}).get("kind", "")) == "belt_splitter" and int(inventory.get("iron_plate", -1)) == 2 and int(inventory.get("circuit", -1)) == 1 and str(game.call("_building_name", "belt_splitter")) == "Distribuidor de correias", "F11 should place the splitter for two iron plates and one circuit."):
		return false

	var splitter_cell := Vector2i(25, 26)
	var input_cell := splitter_cell + Vector2i(-1, 0)
	var misaligned_cell := splitter_cell + Vector2i(1, 0)
	var splitter := _test_factory_building("belt_splitter", east)
	var misaligned_belt := _test_factory_building("belt", west)
	misaligned_belt["cargo"] = "iron_plate"
	misaligned_belt["timer"] = 0.64
	game.set("buildings", {splitter_cell: splitter, misaligned_cell: misaligned_belt})
	game.call("_advance_factory", 0.66)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")).is_empty() and str(buildings[misaligned_cell].get("cargo", "")) == "iron_plate" and str(game.call("_factory_status")) == "Distribuidor bloqueado: alinhe a esteira à entrada traseira.", "A splitter should reject cargo from a side that is not its rear input."):
		return false
	var input_belt := _test_factory_building("belt", east)
	input_belt["cargo"] = "copper_wire"
	input_belt["timer"] = 0.64
	game.set("buildings", {splitter_cell: splitter, input_cell: input_belt})
	game.call("_advance_factory", 0.66)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")) == "copper_wire" and str(buildings[input_cell].get("cargo", "")).is_empty(), "A splitter should accept one registered item from a belt aligned with its rear input."):
		return false

	var left_direction := posmod(east - 1, directions.size())
	var right_direction := posmod(east + 1, directions.size())
	var left_cell: Vector2i = splitter_cell + directions[left_direction]
	var right_cell: Vector2i = splitter_cell + directions[right_direction]
	splitter = _test_factory_building("belt_splitter", east)
	splitter["cargo"] = "copper_ore"
	var left_belt := _test_factory_building("belt", left_direction)
	var right_belt := _test_factory_building("belt", right_direction)
	game.set("buildings", {splitter_cell: splitter, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[left_cell].get("cargo", "")) == "copper_ore" and str(buildings[right_cell].get("cargo", "")).is_empty() and int(buildings[splitter_cell].get("splitter_next_output", -1)) == 1, "The splitter should start at its left exit and alternate its next preference after a successful delivery."):
		return false
	left_belt = buildings[left_cell]
	left_belt["cargo"] = ""
	left_belt["timer"] = 0.0
	buildings[left_cell] = left_belt
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "iron_plate"
	buildings[splitter_cell] = splitter
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[right_cell].get("cargo", "")) == "iron_plate" and int(buildings[splitter_cell].get("splitter_next_output", -1)) == 0, "Two clear exits should receive items in alternating order."):
		return false

	left_belt = buildings[left_cell]
	left_belt["cargo"] = "iron_plate"
	left_belt["timer"] = 0.0
	buildings[left_cell] = left_belt
	right_belt = buildings[right_cell]
	right_belt["cargo"] = ""
	right_belt["timer"] = 0.0
	buildings[right_cell] = right_belt
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "copper_wire"
	splitter["splitter_next_output"] = 0
	buildings[splitter_cell] = splitter
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[right_cell].get("cargo", "")) == "copper_wire" and str(buildings[left_cell].get("cargo", "")) == "iron_plate" and int(buildings[splitter_cell].get("splitter_next_output", -1)) == 1, "When the preferred side is occupied, the splitter should use the clear side and advance its preference."):
		return false

	left_belt = buildings[left_cell]
	left_belt["cargo"] = "iron_plate"
	left_belt["timer"] = 0.0
	buildings[left_cell] = left_belt
	right_belt = buildings[right_cell]
	right_belt["cargo"] = "copper_ore"
	right_belt["timer"] = 0.0
	buildings[right_cell] = right_belt
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "circuit"
	splitter["splitter_next_output"] = 1
	input_belt["cargo"] = "copper_wire"
	input_belt["timer"] = 0.64
	buildings[splitter_cell] = splitter
	buildings[input_cell] = input_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")) == "circuit" and str(buildings[input_cell].get("cargo", "")) == "copper_wire" and str(game.call("_factory_status")) == "Distribuidor aguardando espaço nas saídas.", "When both exits are blocked, the splitter should retain one item and block the input belt."):
		return false
	buildings.erase(input_cell)
	right_belt = buildings[right_cell]
	right_belt["cargo"] = ""
	right_belt["timer"] = 0.0
	buildings[right_cell] = right_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")).is_empty() and str(buildings[right_cell].get("cargo", "")) == "circuit" and int(buildings[splitter_cell].get("splitter_next_output", -1)) == 0, "Clearing one exit should release the retained item without loss."):
		return false

	var save_splitter_cell := Vector2i(80, 30)
	var save_splitter := _test_factory_building("belt_splitter", south)
	save_splitter["cargo"] = "iron_plate"
	save_splitter["splitter_next_output"] = 1
	var save_assembler_cell := Vector2i(81, 30)
	var save_assembler := _test_factory_building("circuit_assembler", east)
	save_assembler["input_buffer"] = {"copper_wire": 1}
	save_assembler["circuit_output"] = 1
	var save_depot_cell := Vector2i(82, 30)
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"circuit": 2}
	var save_mill_cell := Vector2i(83, 30)
	var save_mill := _test_factory_building("wire_mill", east)
	save_mill["wire_output"] = 1
	game.set("buildings", {save_splitter_cell: save_splitter, save_assembler_cell: save_assembler, save_depot_cell: save_depot, save_mill_cell: save_mill})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 splitter save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_splitter_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_splitter_cell.x and int(row_variant.get("y", -1)) == save_splitter_cell.y:
				saved_splitter_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_splitter_row.get("cargo", "")) == "iron_plate" and int(saved_splitter_row.get("splitter_next_output", -1)) == 1, "Save v26 should preserve the splitter's cargo and next output preference."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_splitter_cell].get("cargo", "")) == "iron_plate" and int(buildings[save_splitter_cell].get("splitter_next_output", -1)) == 1 and int(buildings[save_assembler_cell].get("circuit_output", -1)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2 and int(buildings[save_mill_cell].get("wire_output", 0)) == 1, "Loading v26 should restore the splitter and keep existing assembler, depot and wire-mill data."):
		return false

	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 17
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("splitter_next_output")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v17 splitter migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_splitter_cell].get("splitter_next_output", -1)) == 0 and str(buildings[save_splitter_cell].get("cargo", "")) == "iron_plate" and int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2 and int(buildings[save_mill_cell].get("wire_output", 0)) == 1, "A v17 save should initialize the splitter preference and preserve all earlier factory buffers."):
		return false

	var removal_cell := Vector2i(85, 30)
	var removal_splitter := _test_factory_building("belt_splitter", east)
	removal_splitter["cargo"] = "circuit"
	player.position = _cell_center(removal_cell)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: removal_splitter})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("iron_plate", 0)) == 1 and int(inventory.get("circuit", 0)) == 1, "Dismantling a splitter should return its buffered item and half of its iron-plate cost."):
		return false
	return true


func _verify_belt_merger(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var north := directions.find(Vector2i(0, -1))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and north >= 0 and south >= 0, "The belt merger should use the established cardinal directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var build_cell := Vector2i(15, 27)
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
	inventory["iron_plate"] = 4
	inventory["circuit"] = 2
	game.set("inventory", inventory)
	var build_key := InputEventKey.new()
	build_key.pressed = true
	build_key.keycode = KEY_F12
	game.call("_input", build_key)
	game.call("_place_building", build_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(build_cell, {}).get("kind", "")) == "belt_merger" and int(inventory.get("iron_plate", -1)) == 2 and int(inventory.get("circuit", -1)) == 1 and str(game.call("_building_name", "belt_merger")) == "Combinador de correias", "F12 should place the belt merger for two iron plates and one circuit."):
		return false

	var merger_cell := Vector2i(25, 26)
	var rear_cell := merger_cell + Vector2i(-1, 0)
	var rear_merger := _test_factory_building("belt_merger", east)
	var rear_belt := _test_factory_building("belt", east)
	rear_belt["cargo"] = "iron_plate"
	rear_belt["timer"] = 0.64
	game.set("buildings", {rear_cell: rear_belt, merger_cell: rear_merger})
	game.call("_advance_factory", 0.66)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")).is_empty() and str(buildings[rear_cell].get("cargo", "")) == "iron_plate" and str(game.call("_factory_status")) == "Combinador bloqueado: use uma esteira lateral.", "The merger should reject a rear-facing input belt and explain the required side inputs."):
		return false

	var north_cell := merger_cell + Vector2i(0, -1)
	var south_cell := merger_cell + Vector2i(0, 1)
	var output_cell := merger_cell + Vector2i(1, 0)
	var merger := _test_factory_building("belt_merger", east)
	var north_belt := _test_factory_building("belt", south)
	north_belt["cargo"] = "copper_ore"
	var south_belt := _test_factory_building("belt", north)
	south_belt["cargo"] = "iron_plate"
	var output_belt := _test_factory_building("belt", east)
	game.set("buildings", {north_cell: north_belt, south_cell: south_belt, merger_cell: merger, output_cell: output_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "copper_ore" and str(buildings[north_cell].get("cargo", "")).is_empty() and str(buildings[south_cell].get("cargo", "")) == "iron_plate" and int(buildings[merger_cell].get("merger_next_input", -1)) == 1, "The merger should take its preferred left input first and switch preference to the other side."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")).is_empty() and str(buildings[output_cell].get("cargo", "")) == "copper_ore" and str(buildings[south_cell].get("cargo", "")) == "iron_plate", "The merger should send its pending item before accepting another input."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "iron_plate" and str(buildings[south_cell].get("cargo", "")).is_empty() and int(buildings[merger_cell].get("merger_next_input", -1)) == 0, "With both sides supplied, the merger should alternate accepted inputs."):
		return false

	merger = _test_factory_building("belt_merger", east)
	south_belt = _test_factory_building("belt", north)
	south_belt["cargo"] = "circuit"
	game.set("buildings", {merger_cell: merger, south_cell: south_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "circuit" and int(buildings[merger_cell].get("merger_next_input", -1)) == 0, "When the preferred side is empty, the merger should accept the other side and alternate from the side actually used."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["cargo"] = "circuit"
	north_belt = _test_factory_building("belt", south)
	north_belt["cargo"] = "copper_wire"
	south_belt = _test_factory_building("belt", north)
	south_belt["cargo"] = "iron_plate"
	output_belt = _test_factory_building("belt", east)
	output_belt["cargo"] = "stone"
	game.set("buildings", {north_cell: north_belt, south_cell: south_belt, merger_cell: merger, output_cell: output_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "circuit" and str(buildings[north_cell].get("cargo", "")) == "copper_wire" and str(buildings[south_cell].get("cargo", "")) == "iron_plate" and str(game.call("_factory_status")) == "Combinador alterna as entradas; aguardando espaço na esteira de saída.", "A blocked output should retain merger cargo and leave both input belts untouched."):
		return false
	output_belt = buildings[output_cell]
	output_belt["cargo"] = ""
	output_belt["timer"] = 0.0
	buildings[output_cell] = output_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")).is_empty() and str(buildings[output_cell].get("cargo", "")) == "circuit" and str(buildings[north_cell].get("cargo", "")) == "copper_wire", "Clearing the output should release the held item without also consuming another input."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["cargo"] = "iron_plate"
	var misaligned_output := _test_factory_building("belt", north)
	game.set("buildings", {merger_cell: merger, output_cell: misaligned_output})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "iron_plate" and str(game.call("_factory_status")) == "Combinador alterna as entradas; aguardando espaço na esteira de saída.", "The merger should hold cargo when its forward output belt points in the wrong direction."):
		return false

	var save_merger_cell := Vector2i(80, 30)
	var save_merger := _test_factory_building("belt_merger", south)
	save_merger["cargo"] = "iron_plate"
	save_merger["merger_next_input"] = 1
	var save_splitter_cell := Vector2i(81, 30)
	var save_splitter := _test_factory_building("belt_splitter", east)
	save_splitter["splitter_next_output"] = 1
	var save_assembler_cell := Vector2i(82, 30)
	var save_assembler := _test_factory_building("circuit_assembler", east)
	save_assembler["input_buffer"] = {"copper_wire": 1}
	save_assembler["circuit_output"] = 1
	var save_depot_cell := Vector2i(83, 30)
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"circuit": 2}
	var save_mill_cell := Vector2i(84, 30)
	var save_mill := _test_factory_building("wire_mill", east)
	save_mill["wire_output"] = 1
	game.set("buildings", {save_merger_cell: save_merger, save_splitter_cell: save_splitter, save_assembler_cell: save_assembler, save_depot_cell: save_depot, save_mill_cell: save_mill})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 belt-merger save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_merger_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_merger_cell.x and int(row_variant.get("y", -1)) == save_merger_cell.y:
				saved_merger_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_merger_row.get("cargo", "")) == "iron_plate" and int(saved_merger_row.get("merger_next_input", -1)) == 1, "Save v26 should preserve merger cargo and the next input preference."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_merger_cell].get("cargo", "")) == "iron_plate" and int(buildings[save_merger_cell].get("merger_next_input", -1)) == 1 and int(buildings[save_splitter_cell].get("splitter_next_output", -1)) == 1 and int(buildings[save_assembler_cell].get("circuit_output", -1)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2 and int(buildings[save_mill_cell].get("wire_output", 0)) == 1, "Loading v26 should restore the merger and preserve prior splitter, assembler, depot and wire-mill state."):
		return false

	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 18
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("merger_next_input")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v18 merger migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_merger_cell].get("merger_next_input", -1)) == 0 and str(buildings[save_merger_cell].get("cargo", "")) == "iron_plate" and int(buildings[save_splitter_cell].get("splitter_next_output", -1)) == 1 and int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2 and int(buildings[save_mill_cell].get("wire_output", 0)) == 1, "Loading v18 should default merger preference while keeping the 0.22 splitter and older factory buffers."):
		return false

	var removal_cell := Vector2i(85, 30)
	var removal_merger := _test_factory_building("belt_merger", east)
	removal_merger["cargo"] = "circuit"
	player.position = _cell_center(removal_cell)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: removal_merger})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("iron_plate", 0)) == 1 and int(inventory.get("circuit", 0)) == 1, "Dismantling a merger should return its buffered item and half of its build cost."):
		return false
	return true
