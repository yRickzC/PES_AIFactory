extends "res://tests/verify_module_23.gd"

func _verify_belt_crossing(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var west := directions.find(Vector2i(-1, 0))
	var north := directions.find(Vector2i(0, -1))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and west >= 0 and north >= 0 and south >= 0, "The belt crossing should use the established cardinal directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var build_cell := Vector2i(17, 27)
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
	var select_crossing_key := InputEventKey.new()
	select_crossing_key.pressed = true
	select_crossing_key.shift_pressed = true
	select_crossing_key.keycode = KEY_3
	game.call("_input", select_crossing_key)
	game.call("_place_building", build_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(build_cell, {}).get("kind", "")) == "belt_crossing" and int(inventory.get("iron_plate", -1)) == 2 and int(inventory.get("circuit", -1)) == 1 and str(game.call("_building_name", "belt_crossing")) == "Cruzamento de esteiras", "Shift+3 should place the crossing for two iron plates and one circuit."):
		return false
	game.call("_refresh_hud")
	var hud_label: Label = game.get("hud_label")
	if not _expect(hud_label != null and hud_label.text.contains("Shift+3 cruzamento"), "The surface HUD should explain the crossing shortcut."):
		return false

	var crossing_cell := Vector2i(25, 25)
	var flow_cases: Array = [
		{"input_offset": Vector2i(-1, 0), "output_offset": Vector2i(1, 0), "belt_direction": east, "flow_direction": east, "building_direction": north, "cargo_key": "cross_horizontal_cargo", "direction_key": "cross_horizontal_direction", "cargo": "copper_ore"},
		{"input_offset": Vector2i(1, 0), "output_offset": Vector2i(-1, 0), "belt_direction": west, "flow_direction": west, "building_direction": south, "cargo_key": "cross_horizontal_cargo", "direction_key": "cross_horizontal_direction", "cargo": "iron_plate"},
		{"input_offset": Vector2i(0, -1), "output_offset": Vector2i(0, 1), "belt_direction": south, "flow_direction": south, "building_direction": east, "cargo_key": "cross_vertical_cargo", "direction_key": "cross_vertical_direction", "cargo": "stone"},
		{"input_offset": Vector2i(0, 1), "output_offset": Vector2i(0, -1), "belt_direction": north, "flow_direction": north, "building_direction": west, "cargo_key": "cross_vertical_cargo", "direction_key": "cross_vertical_direction", "cargo": "circuit"},
	]
	for case_variant in flow_cases:
		var flow_case: Dictionary = case_variant
		var input_cell: Vector2i = crossing_cell + flow_case["input_offset"]
		var output_cell: Vector2i = crossing_cell + flow_case["output_offset"]
		var crossing: Dictionary = _test_factory_building("belt_crossing", int(flow_case["building_direction"]))
		var input_belt: Dictionary = _test_factory_building("belt", int(flow_case["belt_direction"]))
		input_belt["cargo"] = str(flow_case["cargo"])
		input_belt["timer"] = BELT_SECONDS
		var output_belt: Dictionary = _test_factory_building("belt", int(flow_case["flow_direction"]))
		game.set("buildings", {crossing_cell: crossing, input_cell: input_belt, output_cell: output_belt})
		game.call("_advance_factory", 0.01)
		buildings = game.get("buildings")
		if not _expect(str(buildings[crossing_cell].get(str(flow_case["cargo_key"]), "")) == str(flow_case["cargo"]) and int(buildings[crossing_cell].get(str(flow_case["direction_key"]), -1)) == int(flow_case["flow_direction"]) and str(buildings[input_cell].get("cargo", "")).is_empty(), "The crossing should accept a ready belt from either side and preserve its axis and direction."):
			return false
		game.call("_advance_factory", 0.01)
		buildings = game.get("buildings")
		if not _expect(str(buildings[crossing_cell].get(str(flow_case["cargo_key"]), "" )).is_empty() and str(buildings[output_cell].get("cargo", "")) == str(flow_case["cargo"]), "The crossing should deliver each channel straight to the opposite aligned belt."):
			return false

	var simultaneous_cell := Vector2i(35, 35)
	var simultaneous_crossing: Dictionary = _test_factory_building("belt_crossing", east)
	var horizontal_input_cell := simultaneous_cell + Vector2i(-1, 0)
	var horizontal_output_cell := simultaneous_cell + Vector2i(1, 0)
	var vertical_input_cell := simultaneous_cell + Vector2i(0, -1)
	var vertical_output_cell := simultaneous_cell + Vector2i(0, 1)
	var horizontal_input := _test_factory_building("belt", east)
	horizontal_input["cargo"] = "iron_ore"
	horizontal_input["timer"] = BELT_SECONDS
	var vertical_input := _test_factory_building("belt", south)
	vertical_input["cargo"] = "field_food"
	vertical_input["timer"] = BELT_SECONDS
	game.set("buildings", {
		simultaneous_cell: simultaneous_crossing,
		horizontal_input_cell: horizontal_input,
		horizontal_output_cell: _test_factory_building("belt", east),
		vertical_input_cell: vertical_input,
		vertical_output_cell: _test_factory_building("belt", south),
	})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[simultaneous_cell].get("cross_horizontal_cargo", "")) == "iron_ore" and str(buildings[simultaneous_cell].get("cross_vertical_cargo", "")) == "field_food", "The crossing should buffer horizontal and vertical cargo at the same time."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[horizontal_output_cell].get("cargo", "")) == "iron_ore" and str(buildings[vertical_output_cell].get("cargo", "")) == "field_food", "Both crossing channels should move independently on the same simulation step."):
		return false

	var blocked_cell := Vector2i(45, 35)
	var blocked_crossing: Dictionary = _test_factory_building("belt_crossing", east)
	blocked_crossing["cross_horizontal_cargo"] = "copper_plate"
	blocked_crossing["cross_horizontal_direction"] = east
	blocked_crossing["cross_vertical_cargo"] = "stone"
	blocked_crossing["cross_vertical_direction"] = south
	var free_vertical_output_cell := blocked_cell + Vector2i(0, 1)
	game.set("buildings", {blocked_cell: blocked_crossing, free_vertical_output_cell: _test_factory_building("belt", south)})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cross_horizontal_cargo", "")) == "copper_plate" and str(buildings[blocked_cell].get("cross_vertical_cargo", "")).is_empty() and str(buildings[free_vertical_output_cell].get("cargo", "")) == "stone", "A blocked horizontal output should retain its item while the vertical channel continues."):
		return false
	if not _expect(str(game.call("_factory_status")).contains("aguardando espaço na saída do eixo horizontal"), "Factory status should identify a blocked crossing output."):
		return false
	var blocked_horizontal_output_cell := blocked_cell + Vector2i(1, 0)
	var waiting_horizontal_input_cell := blocked_cell + Vector2i(-1, 0)
	var waiting_horizontal_input := _test_factory_building("belt", east)
	waiting_horizontal_input["cargo"] = "copper_ore"
	waiting_horizontal_input["timer"] = BELT_SECONDS
	var misaligned_horizontal_output := _test_factory_building("belt", west)
	game.set("buildings", {blocked_cell: blocked_crossing, blocked_horizontal_output_cell: misaligned_horizontal_output, waiting_horizontal_input_cell: waiting_horizontal_input})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cross_horizontal_cargo", "")) == "copper_plate" and str(buildings[waiting_horizontal_input_cell].get("cargo", "")) == "copper_ore", "A crossing should retain cargo when its output belt faces the wrong way."):
		return false
	var occupied_horizontal_output: Dictionary = buildings[blocked_horizontal_output_cell]
	occupied_horizontal_output["direction"] = east
	occupied_horizontal_output["cargo"] = "wood"
	buildings[blocked_horizontal_output_cell] = occupied_horizontal_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cross_horizontal_cargo", "")) == "copper_plate" and str(buildings[blocked_horizontal_output_cell].get("cargo", "")) == "wood", "A crossing should wait while its aligned output belt is occupied."):
		return false
	occupied_horizontal_output = buildings[blocked_horizontal_output_cell]
	occupied_horizontal_output["cargo"] = ""
	buildings[blocked_horizontal_output_cell] = occupied_horizontal_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cross_horizontal_cargo", "")).is_empty() and str(buildings[blocked_horizontal_output_cell].get("cargo", "")) == "copper_plate" and str(buildings[waiting_horizontal_input_cell].get("cargo", "")) == "copper_ore", "A released output should receive the buffered item without taking a second item on that same step."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cross_horizontal_cargo", "")) == "copper_ore" and str(buildings[waiting_horizontal_input_cell].get("cargo", "")).is_empty(), "The crossing should accept the waiting item on a later simulation step."):
		return false

	var input_check_cell := Vector2i(55, 35)
	var input_check_belt_cell := input_check_cell + Vector2i(-1, 0)
	var input_check_crossing: Dictionary = _test_factory_building("belt_crossing", east)
	var rejected_belt := _test_factory_building("belt", west)
	rejected_belt["cargo"] = "iron_plate"
	rejected_belt["timer"] = BELT_SECONDS
	game.set("buildings", {input_check_cell: input_check_crossing, input_check_belt_cell: rejected_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[input_check_cell].get("cross_horizontal_cargo", "")).is_empty() and str(buildings[input_check_belt_cell].get("cargo", "")) == "iron_plate", "A crossing should reject a misaligned input without consuming its item."):
		return false
	rejected_belt = _test_factory_building("fast_belt", east)
	rejected_belt["cargo"] = "iron_plate"
	rejected_belt["timer"] = 0.34
	game.set("buildings", {input_check_cell: input_check_crossing, input_check_belt_cell: rejected_belt})
	game.call("_advance_factory", 0.005)
	buildings = game.get("buildings")
	if not _expect(str(buildings[input_check_cell].get("cross_horizontal_cargo", "")).is_empty() and str(buildings[input_check_belt_cell].get("cargo", "")) == "iron_plate", "A crossing should wait for a fast belt's shorter travel interval before accepting its item."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[input_check_cell].get("cross_horizontal_cargo", "")) == "iron_plate" and str(buildings[input_check_belt_cell].get("cargo", "")).is_empty(), "A crossing should accept the fast-belt item once its travel interval is complete."):
		return false
	var unknown_belt := _test_factory_building("belt", east)
	unknown_belt["cargo"] = "unknown_item"
	unknown_belt["timer"] = BELT_SECONDS
	game.set("buildings", {input_check_cell: _test_factory_building("belt_crossing", east), input_check_belt_cell: unknown_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[input_check_cell].get("cross_horizontal_cargo", "")).is_empty() and str(buildings[input_check_belt_cell].get("cargo", "")) == "unknown_item", "A crossing should leave unknown cargo on its input belt."):
		return false

	var arbitration_cell := Vector2i(65, 35)
	var arbitration_crossing: Dictionary = _test_factory_building("belt_crossing", east)
	arbitration_crossing["cross_horizontal_next_input"] = 1
	var arbitration_west_cell := arbitration_cell + Vector2i(-1, 0)
	var arbitration_east_cell := arbitration_cell + Vector2i(1, 0)
	var arbitration_west := _test_factory_building("belt", east)
	arbitration_west["cargo"] = "copper_wire"
	arbitration_west["timer"] = BELT_SECONDS
	var arbitration_east := _test_factory_building("belt", west)
	arbitration_east["cargo"] = "circuit"
	arbitration_east["timer"] = BELT_SECONDS
	game.set("buildings", {arbitration_cell: arbitration_crossing, arbitration_west_cell: arbitration_west, arbitration_east_cell: arbitration_east})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[arbitration_cell].get("cross_horizontal_cargo", "")) == "circuit" and int(buildings[arbitration_cell].get("cross_horizontal_next_input", -1)) == 0 and str(buildings[arbitration_west_cell].get("cargo", "")) == "copper_wire" and str(buildings[arbitration_east_cell].get("cargo", "")).is_empty(), "Crossing input arbitration should honor its saved preference and alternate after a successful intake."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[arbitration_cell].get("cross_horizontal_cargo", "")) == "circuit" and str(buildings[arbitration_west_cell].get("cargo", "")) == "copper_wire", "A blocked crossing channel should not accept another item before its buffered cargo exits."):
		return false
	var vertical_arbitration_cell := Vector2i(70, 35)
	var vertical_arbitration_crossing: Dictionary = _test_factory_building("belt_crossing", east)
	vertical_arbitration_crossing["cross_vertical_next_input"] = 1
	var north_arbitration_cell := vertical_arbitration_cell + Vector2i(0, -1)
	var south_arbitration_cell := vertical_arbitration_cell + Vector2i(0, 1)
	var north_arbitration_belt := _test_factory_building("belt", south)
	north_arbitration_belt["cargo"] = "field_food"
	north_arbitration_belt["timer"] = BELT_SECONDS
	var south_arbitration_belt := _test_factory_building("belt", north)
	south_arbitration_belt["cargo"] = "iron_ore"
	south_arbitration_belt["timer"] = BELT_SECONDS
	game.set("buildings", {vertical_arbitration_cell: vertical_arbitration_crossing, north_arbitration_cell: north_arbitration_belt, south_arbitration_cell: south_arbitration_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[vertical_arbitration_cell].get("cross_vertical_cargo", "")) == "iron_ore" and int(buildings[vertical_arbitration_cell].get("cross_vertical_next_input", -1)) == 0 and str(buildings[north_arbitration_cell].get("cargo", "")) == "field_food" and str(buildings[south_arbitration_cell].get("cargo", "")).is_empty(), "Vertical crossing arbitration should follow its own saved preference and alternate independently."):
		return false

	var save_crossing_cell := Vector2i(75, 30)
	var save_merger_cell := Vector2i(76, 30)
	var save_splitter_cell := Vector2i(77, 30)
	var save_crossing := _test_factory_building("belt_crossing", east)
	save_crossing["cross_horizontal_cargo"] = "iron_plate"
	save_crossing["cross_horizontal_direction"] = east
	save_crossing["cross_horizontal_next_input"] = 1
	save_crossing["cross_vertical_cargo"] = "stone"
	save_crossing["cross_vertical_direction"] = south
	save_crossing["cross_vertical_next_input"] = 1
	var save_merger := _test_factory_building("belt_merger", east)
	save_merger["cargo"] = "circuit"
	save_merger["merger_next_input"] = 1
	save_merger["merger_input_priority"] = 2
	var save_splitter := _test_factory_building("belt_splitter", east)
	save_splitter["splitter_filter_item"] = "iron_plate"
	game.set("buildings", {save_crossing_cell: save_crossing, save_merger_cell: save_merger, save_splitter_cell: save_splitter})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 crossing save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The crossing should advance the save schema to version 26."):
		return false
	var saved_crossing_row: Dictionary = {}
	for saved_row_variant in saved_payload.get("buildings", []):
		if saved_row_variant is Dictionary and Vector2i(int(saved_row_variant.get("x", -1)), int(saved_row_variant.get("y", -1))) == save_crossing_cell:
			saved_crossing_row = saved_row_variant
	if not _expect(str(saved_crossing_row.get("cross_horizontal_cargo", "")) == "iron_plate" and int(saved_crossing_row.get("cross_horizontal_direction", -1)) == east and int(saved_crossing_row.get("cross_horizontal_next_input", -1)) == 1 and str(saved_crossing_row.get("cross_vertical_cargo", "")) == "stone" and int(saved_crossing_row.get("cross_vertical_direction", -1)) == south and int(saved_crossing_row.get("cross_vertical_next_input", -1)) == 1, "Save v26 should persist both crossing buffers, directions and arbitration preferences."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_crossing_cell].get("cross_horizontal_cargo", "")) == "iron_plate" and str(buildings[save_crossing_cell].get("cross_vertical_cargo", "")) == "stone" and int(buildings[save_crossing_cell].get("cross_horizontal_next_input", -1)) == 1 and int(buildings[save_crossing_cell].get("cross_vertical_next_input", -1)) == 1, "Loading v26 should restore both independent crossing channels."):
		return false
	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 21
	for legacy_row_variant in legacy_payload.get("buildings", []):
		if not legacy_row_variant is Dictionary:
			continue
		if str(legacy_row_variant.get("kind", "")) == "belt_crossing":
			for field in ["cross_horizontal_cargo", "cross_horizontal_direction", "cross_horizontal_next_input", "cross_vertical_cargo", "cross_vertical_direction", "cross_vertical_next_input"]:
				legacy_row_variant.erase(field)
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v21 crossing migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_crossing_cell].get("cross_horizontal_cargo", "" )).is_empty() and str(buildings[save_crossing_cell].get("cross_vertical_cargo", "")).is_empty() and int(buildings[save_crossing_cell].get("cross_horizontal_next_input", -1)) == 0 and int(buildings[save_crossing_cell].get("cross_vertical_next_input", -1)) == 0 and str(buildings[save_merger_cell].get("cargo", "")) == "circuit" and int(buildings[save_merger_cell].get("merger_input_priority", -1)) == 2 and str(buildings[save_splitter_cell].get("splitter_filter_item", "")) == "iron_plate", "Loading v21 should initialize crossing channels empty and preserve merger priority and splitter filters."):
		return false

	var removal_cell := Vector2i(85, 30)
	var removal_crossing := _test_factory_building("belt_crossing", east)
	removal_crossing["cross_horizontal_cargo"] = "copper_ore"
	removal_crossing["cross_horizontal_direction"] = east
	removal_crossing["cross_vertical_cargo"] = "stone"
	removal_crossing["cross_vertical_direction"] = south
	player.position = _cell_center(removal_cell)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	inventory["copper_ore"] = 0
	inventory["stone"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: removal_crossing})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("iron_plate", 0)) == 1 and int(inventory.get("circuit", 0)) == 0 and int(inventory.get("copper_ore", 0)) == 1 and int(inventory.get("stone", 0)) == 1, "Dismantling a crossing should return cargo from both channels and the normal half-cost refund."):
		return false
	return true


func _storage_count_for_test(stored_items: Dictionary) -> int:
	var total := 0
	for item in stored_items:
		total += int(stored_items[item])
	return total


func _test_factory_building(kind: String, direction: int = 0) -> Dictionary:
	return {
		"kind": kind,
		"direction": direction,
		"cargo": "",
		"wire_output": 0,
		"wire_output_kind": "",
		"input_buffer": {},
		"circuit_output": 0,
		"splitter_next_output": 0,
		"splitter_filter_item": "",
		"merger_next_input": 0,
		"merger_input_priority": 0,
		"storage_output_next_item": 0,
		"storage_output_filter": "",
		"cross_horizontal_cargo": "",
		"cross_horizontal_direction": 0,
		"cross_horizontal_next_input": 0,
		"cross_vertical_cargo": "",
		"cross_vertical_direction": 0,
		"cross_vertical_next_input": 0,
		"stored_items": {},
		"ore_buffer": {},
		"smelter_recipe_mode": "automatic",
		"timer": 0.0,
		"crop_state": "empty",
		"crop_timer": 0.0,
		"fluid_cargo": "",
		"fluid_timer": 0.0,
		"crude_oil": 0,
		"power_charge": 0,
		"power_timer": 0.0,
	}


func _first_crude_deposit_cell(game: Node) -> Vector2i:
	var resources: Dictionary = game.get("resources")
	for cell_variant in resources:
		var cell: Vector2i = cell_variant
		if str(resources[cell].get("kind", "")) == "crude_oil":
			return cell
	return Vector2i(-1, -1)
