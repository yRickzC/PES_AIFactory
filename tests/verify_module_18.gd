extends "res://tests/verify_module_17.gd"

func _verify_belt_merger_priority(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	if not _expect(east >= 0 and directions.size() == 4, "The merger priority should use all four established directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var merger_cell := Vector2i(60, 80)
	var nearby_merger_cell := merger_cell + Vector2i(1, 0)
	player.position = _cell_center(merger_cell)
	game.set("current_layer", "surface")
	game.set("villagers", {})
	game.set("farm_plots", {})
	game.set("vehicle_state", {"exists": false, "position": Vector2.ZERO, "fuel": 0, "fuel_timer": 0.0, "mounted": false})
	var merger := _test_factory_building("belt_merger", east)
	var nearby_merger := _test_factory_building("belt_merger", east)
	game.set("buildings", {merger_cell: merger, nearby_merger_cell: nearby_merger})
	game.call("_interact_surface_target")
	var buildings: Dictionary = game.get("buildings")
	if not _expect(int(buildings[merger_cell].get("merger_input_priority", -1)) == 1 and int(buildings[nearby_merger_cell].get("merger_input_priority", -1)) == 0 and str(game.get("status_message")).contains("prioriza a entrada esquerda"), "E should cycle the nearest merger from round-robin to left priority."):
		return false
	game.call("_refresh_hud")
	var hud_label: Label = game.get("hud_label")
	if not _expect(hud_label != null and hud_label.text.contains("E perto do combinador"), "The surface HUD should explain merger-priority interaction."):
		return false
	game.call("_interact_surface_target")
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	if not _expect(int(buildings[merger_cell].get("merger_input_priority", -1)) == 0 and int(buildings[nearby_merger_cell].get("merger_input_priority", -1)) == 0, "E should cycle from right priority back to round-robin without changing a nearby merger."):
		return false

	var input_directions: Array = game.call("_merger_input_directions", east)
	var left_input_direction := int(input_directions[0])
	var right_input_direction := int(input_directions[1])
	var left_cell: Vector2i = merger_cell + directions[left_input_direction]
	var right_cell: Vector2i = merger_cell + directions[right_input_direction]
	var left_belt_direction := posmod(left_input_direction + 2, directions.size())
	var right_belt_direction := posmod(right_input_direction + 2, directions.size())
	merger = _test_factory_building("belt_merger", east)
	merger["merger_input_priority"] = 1
	merger["merger_next_input"] = 1
	var left_belt := _test_factory_building("belt", left_belt_direction)
	left_belt["cargo"] = "copper_ore"
	var right_belt := _test_factory_building("belt", right_belt_direction)
	right_belt["cargo"] = "iron_plate"
	game.set("buildings", {merger_cell: merger, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "copper_ore" and str(buildings[left_cell].get("cargo", "")).is_empty() and str(buildings[right_cell].get("cargo", "")) == "iron_plate" and int(buildings[merger_cell].get("merger_next_input", -1)) == 1 and str(game.call("_factory_status")).contains("prioriza a entrada esquerda"), "Left priority should win over the saved round-robin preference and retain the other input."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["merger_input_priority"] = 2
	merger["merger_next_input"] = 0
	left_belt = _test_factory_building("belt", left_belt_direction)
	left_belt["cargo"] = "copper_ore"
	right_belt = _test_factory_building("belt", right_belt_direction)
	right_belt["cargo"] = "iron_plate"
	game.set("buildings", {merger_cell: merger, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "iron_plate" and str(buildings[left_cell].get("cargo", "")) == "copper_ore" and str(buildings[right_cell].get("cargo", "")).is_empty() and int(buildings[merger_cell].get("merger_next_input", -1)) == 0, "Right priority should select the right input without changing the round-robin preference."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["merger_input_priority"] = 1
	right_belt = _test_factory_building("belt", right_belt_direction)
	right_belt["cargo"] = "circuit"
	game.set("buildings", {merger_cell: merger, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "circuit" and not buildings.has(left_cell) and str(buildings[right_cell].get("cargo", "")).is_empty(), "A missing priority input should fall back to the available valid input."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["merger_input_priority"] = 1
	left_belt = _test_factory_building("belt", left_belt_direction)
	right_belt = _test_factory_building("belt", right_belt_direction)
	right_belt["cargo"] = "circuit"
	game.set("buildings", {merger_cell: merger, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "circuit" and str(buildings[right_cell].get("cargo", "")).is_empty(), "A priority input without cargo should fall back to the other valid input."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["merger_input_priority"] = 1
	left_belt = _test_factory_building("belt", left_input_direction)
	left_belt["cargo"] = "unregistered_item"
	right_belt = _test_factory_building("belt", right_belt_direction)
	right_belt["cargo"] = "iron_plate"
	game.set("buildings", {merger_cell: merger, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "iron_plate" and str(buildings[left_cell].get("cargo", "")) == "unregistered_item", "An invalid prioritized input should remain untouched while the other valid input proceeds."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["merger_input_priority"] = 1
	left_belt = _test_factory_building("belt", left_input_direction)
	left_belt["direction"] = left_input_direction
	left_belt["cargo"] = "copper_ore"
	right_belt = _test_factory_building("belt", right_belt_direction)
	right_belt["cargo"] = "iron_plate"
	game.set("buildings", {merger_cell: merger, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "iron_plate" and str(buildings[left_cell].get("cargo", "")) == "copper_ore", "A misaligned priority input should fall back without consuming either item incorrectly."):
		return false

	for direction_index in range(directions.size()):
		var rotated_inputs: Array = game.call("_merger_input_directions", direction_index)
		var rotated_left_direction := int(rotated_inputs[0])
		var rotated_right_direction := int(rotated_inputs[1])
		var rotated_left_cell: Vector2i = merger_cell + directions[rotated_left_direction]
		var rotated_right_cell: Vector2i = merger_cell + directions[rotated_right_direction]
		var rotated_merger := _test_factory_building("belt_merger", direction_index)
		rotated_merger["merger_input_priority"] = 1
		rotated_merger["merger_next_input"] = 1
		var rotated_left_belt := _test_factory_building("belt", posmod(rotated_left_direction + 2, directions.size()))
		rotated_left_belt["cargo"] = "copper_ore"
		var rotated_right_belt := _test_factory_building("belt", posmod(rotated_right_direction + 2, directions.size()))
		rotated_right_belt["cargo"] = "iron_plate"
		game.set("buildings", {merger_cell: rotated_merger, rotated_left_cell: rotated_left_belt, rotated_right_cell: rotated_right_belt})
		game.call("_advance_factory", 0.01)
		buildings = game.get("buildings")
		if not _expect(str(buildings[merger_cell].get("cargo", "")) == "copper_ore" and str(buildings[rotated_left_cell].get("cargo", "")).is_empty() and str(buildings[rotated_right_cell].get("cargo", "")) == "iron_plate", "Left priority should rotate with the merger's forward output."):
			return false

	var save_merger_cell := Vector2i(80, 80)
	var save_merger := _test_factory_building("belt_merger", east)
	save_merger["cargo"] = "circuit"
	save_merger["merger_next_input"] = 1
	save_merger["merger_input_priority"] = 2
	var save_splitter_cell := Vector2i(81, 80)
	var save_splitter := _test_factory_building("belt_splitter", east)
	save_splitter["cargo"] = "copper_ore"
	save_splitter["splitter_filter_item"] = "iron_plate"
	var save_assembler_cell := Vector2i(82, 80)
	var save_assembler := _test_factory_building("circuit_assembler", east)
	save_assembler["circuit_output"] = 1
	var save_depot_cell := Vector2i(83, 80)
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"circuit": 2}
	game.set("buildings", {save_merger_cell: save_merger, save_splitter_cell: save_splitter, save_assembler_cell: save_assembler, save_depot_cell: save_depot})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 merger-priority save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_merger_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_merger_cell.x and int(row_variant.get("y", -1)) == save_merger_cell.y:
				saved_merger_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_merger_row.get("merger_input_priority", -1)) == 2 and int(saved_merger_row.get("merger_next_input", -1)) == 1, "Save v26 should persist both merger priority and its round-robin preference."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_merger_cell].get("merger_input_priority", -1)) == 2 and int(buildings[save_merger_cell].get("merger_next_input", -1)) == 1 and str(buildings[save_merger_cell].get("cargo", "")) == "circuit" and str(buildings[save_splitter_cell].get("splitter_filter_item", "")) == "iron_plate" and int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2, "Loading v26 should restore priority and preserve the filter and earlier factory buffers."):
		return false

	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 20
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("merger_input_priority")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v20 merger-priority migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_merger_cell].get("merger_input_priority", -1)) == 0 and int(buildings[save_merger_cell].get("merger_next_input", -1)) == 1 and str(buildings[save_merger_cell].get("cargo", "")) == "circuit" and str(buildings[save_splitter_cell].get("splitter_filter_item", "")) == "iron_plate" and int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2, "Loading v20 should default to round-robin and preserve the merger, filter and earlier factory buffers."):
		return false
	return true
