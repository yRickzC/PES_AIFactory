extends "res://tests/verify_module_18.gd"

func _verify_belt_splitter_filter(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var west := directions.find(Vector2i(-1, 0))
	var north := directions.find(Vector2i(0, -1))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and west >= 0 and north >= 0 and south >= 0, "The filtered distributor should use the established cardinal directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var splitter_cell := Vector2i(70, 70)
	var input_cell := splitter_cell + Vector2i(-1, 0)
	player.position = _cell_center(splitter_cell)
	game.set("current_layer", "surface")
	game.set("villagers", {})
	game.set("vehicle_state", {"exists": false, "position": Vector2.ZERO, "fuel": 0, "fuel_timer": 0.0, "mounted": false})
	var splitter := _test_factory_building("belt_splitter", east)
	var input_belt := _test_factory_building("belt", east)
	input_belt["cargo"] = "copper_ore"
	game.set("buildings", {splitter_cell: splitter, input_cell: input_belt})
	game.call("_interact_surface_target")
	var buildings: Dictionary = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("splitter_filter_item", "")) == "copper_ore" and str(buildings[input_cell].get("cargo", "")) == "copper_ore", "E near a splitter should capture the valid rear-belt item without consuming it."):
		return false
	game.call("_refresh_hud")
	var hud_label: Label = game.get("hud_label")
	if not _expect(hud_label != null and hud_label.text.contains("E perto do distribuidor"), "The surface HUD should explain splitter filter interaction."):
		return false
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("splitter_filter_item", "")) == "", "Pressing E with the same item on the rear belt should toggle its filter off."):
		return false
	input_belt = buildings[input_cell]
	input_belt["cargo"] = "iron_plate"
	buildings[input_cell] = input_belt
	game.set("buildings", buildings)
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("splitter_filter_item", "")) == "iron_plate", "E with a different valid rear-belt item should replace the splitter filter."):
		return false
	splitter = buildings[splitter_cell]
	splitter["splitter_filter_item"] = "iron_plate"
	buildings[splitter_cell] = splitter
	input_belt = buildings[input_cell]
	input_belt["cargo"] = ""
	buildings[input_cell] = input_belt
	game.set("buildings", buildings)
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("splitter_filter_item", "")) == "", "E with an empty rear belt should clear an active filter."):
		return false
	splitter = buildings[splitter_cell]
	splitter["splitter_filter_item"] = "iron_plate"
	buildings[splitter_cell] = splitter
	input_belt = buildings[input_cell]
	input_belt["cargo"] = "circuit"
	input_belt["direction"] = west
	buildings[input_cell] = input_belt
	game.set("buildings", buildings)
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("splitter_filter_item", "")) == "iron_plate" and str(game.get("status_message")).contains("alinhada"), "An unknown or misaligned rear input should not change the active filter."):
		return false
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "copper_ore"
	input_belt = buildings[input_cell]
	input_belt["direction"] = east
	input_belt["cargo"] = "circuit"
	buildings[splitter_cell] = splitter
	buildings[input_cell] = input_belt
	game.set("buildings", buildings)
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("splitter_filter_item", "")) == "iron_plate" and str(game.get("status_message")).contains("buffer do distribuidor"), "A pending splitter cargo should prevent reconfiguration until its buffer empties."):
		return false

	var left_cell := splitter_cell + Vector2i(0, -1)
	var right_cell := splitter_cell + Vector2i(0, 1)
	splitter = _test_factory_building("belt_splitter", east)
	splitter["cargo"] = "copper_ore"
	splitter["splitter_filter_item"] = "copper_ore"
	var left_belt := _test_factory_building("belt", north)
	var right_belt := _test_factory_building("fast_belt", south)
	game.set("buildings", {splitter_cell: splitter, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")).is_empty() and str(buildings[left_cell].get("cargo", "")) == "copper_ore" and str(buildings[right_cell].get("cargo", "")).is_empty(), "A filtered item should use only the left output, including when it is a fast belt."):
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
	if not _expect(str(buildings[right_cell].get("cargo", "")) == "iron_plate" and str(buildings[splitter_cell].get("cargo", "")).is_empty(), "A different valid item should use only the right output when a filter is active."):
		return false

	left_belt = buildings[left_cell]
	left_belt["direction"] = south
	left_belt["cargo"] = ""
	buildings[left_cell] = left_belt
	right_belt = buildings[right_cell]
	right_belt["cargo"] = ""
	buildings[right_cell] = right_belt
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "copper_ore"
	splitter["splitter_filter_item"] = "copper_ore"
	buildings[splitter_cell] = splitter
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")) == "copper_ore" and str(buildings[right_cell].get("cargo", "")).is_empty() and str(game.call("_factory_status")) == "Distribuidor aguardando espaço na saída atribuída pelo filtro.", "An unavailable filtered output should retain the item instead of sending it to the other side."):
		return false
	left_belt = buildings[left_cell]
	left_belt["direction"] = north
	buildings[left_cell] = left_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")).is_empty() and str(buildings[left_cell].get("cargo", "")) == "copper_ore", "Correcting the filtered output should release the held item without loss."):
		return false
	left_belt = buildings[left_cell]
	left_belt["cargo"] = "iron_plate"
	buildings[left_cell] = left_belt
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "copper_ore"
	buildings[splitter_cell] = splitter
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")) == "copper_ore" and str(buildings[right_cell].get("cargo", "")).is_empty(), "An occupied assigned output should hold filtered cargo without using the other side."):
		return false
	buildings.erase(left_cell)
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")) == "copper_ore" and str(buildings[right_cell].get("cargo", "")).is_empty(), "A missing assigned output should hold filtered cargo without using the other side."):
		return false

	for direction_index in range(directions.size()):
		var rotated_output_directions: Array = game.call("_splitter_output_directions", direction_index)
		var rotated_left_cell: Vector2i = splitter_cell + directions[int(rotated_output_directions[0])]
		var rotated_right_cell: Vector2i = splitter_cell + directions[int(rotated_output_directions[1])]
		var rotated_splitter := _test_factory_building("belt_splitter", direction_index)
		rotated_splitter["cargo"] = "copper_ore"
		rotated_splitter["splitter_filter_item"] = "copper_ore"
		var rotated_left_belt := _test_factory_building("belt", int(rotated_output_directions[0]))
		var rotated_right_belt := _test_factory_building("belt", int(rotated_output_directions[1]))
		game.set("buildings", {splitter_cell: rotated_splitter, rotated_left_cell: rotated_left_belt, rotated_right_cell: rotated_right_belt})
		game.call("_advance_factory", 0.01)
		buildings = game.get("buildings")
		if not _expect(str(buildings[rotated_left_cell].get("cargo", "")) == "copper_ore" and str(buildings[rotated_right_cell].get("cargo", "")).is_empty(), "The filtered left output should rotate with the splitter orientation."):
			return false

	var save_splitter_cell := Vector2i(80, 70)
	var save_splitter := _test_factory_building("belt_splitter", east)
	save_splitter["cargo"] = "copper_ore"
	save_splitter["splitter_filter_item"] = "iron_plate"
	save_splitter["splitter_next_output"] = 1
	var save_merger_cell := Vector2i(81, 70)
	var save_merger := _test_factory_building("belt_merger", east)
	save_merger["cargo"] = "circuit"
	save_merger["merger_next_input"] = 1
	var save_assembler_cell := Vector2i(82, 70)
	var save_assembler := _test_factory_building("circuit_assembler", east)
	save_assembler["circuit_output"] = 1
	var save_depot_cell := Vector2i(83, 70)
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"circuit": 2}
	game.set("buildings", {save_splitter_cell: save_splitter, save_merger_cell: save_merger, save_assembler_cell: save_assembler, save_depot_cell: save_depot})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 filtered-splitter save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_splitter_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_splitter_cell.x and int(row_variant.get("y", -1)) == save_splitter_cell.y:
				saved_splitter_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_splitter_row.get("splitter_filter_item", "")) == "iron_plate", "Save v26 should persist the splitter's filter item."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_splitter_cell].get("splitter_filter_item", "")) == "iron_plate" and str(buildings[save_splitter_cell].get("cargo", "")) == "copper_ore" and int(buildings[save_splitter_cell].get("splitter_next_output", -1)) == 1 and str(buildings[save_merger_cell].get("cargo", "")) == "circuit" and int(buildings[save_merger_cell].get("merger_next_input", -1)) == 1 and int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2, "Loading v26 should preserve the filter and all earlier logistics buffers."):
		return false

	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 19
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("splitter_filter_item")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v19 splitter-filter migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_splitter_cell].get("splitter_filter_item", "")) == "" and str(buildings[save_splitter_cell].get("cargo", "")) == "copper_ore" and int(buildings[save_splitter_cell].get("splitter_next_output", -1)) == 1 and str(buildings[save_merger_cell].get("cargo", "")) == "circuit" and int(buildings[save_merger_cell].get("merger_next_input", -1)) == 1 and int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2, "Loading v19 should start with no filter while preserving the splitter, merger and earlier buffers."):
		return false

	var removal_cell := Vector2i(85, 70)
	var removal_splitter := _test_factory_building("belt_splitter", east)
	removal_splitter["cargo"] = "circuit"
	removal_splitter["splitter_filter_item"] = "copper_ore"
	player.position = _cell_center(removal_cell)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: removal_splitter})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("iron_plate", 0)) == 1 and int(inventory.get("circuit", 0)) == 1, "Dismantling a filtered splitter should return its buffered item and half its build cost."):
		return false
	return true


func _verify_fast_belt(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var north := directions.find(Vector2i(0, -1))
	if not _expect(east >= 0 and north >= 0, "The fast belt should use the established cardinal directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var build_cell := Vector2i(16, 27)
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
	game.set("direction_index", east)
	var select_fast_key := InputEventKey.new()
	select_fast_key.pressed = true
	select_fast_key.shift_pressed = true
	select_fast_key.keycode = KEY_2
	game.call("_input", select_fast_key)
	var rotate_key := InputEventKey.new()
	rotate_key.pressed = true
	rotate_key.keycode = KEY_R
	game.call("_input", rotate_key)
	game.call("_place_building", build_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	var fast_belt_cost: Dictionary = game.call("_building_cost", "fast_belt")
	if not _expect(str(buildings.get(build_cell, {}).get("kind", "")) == "fast_belt" and int(buildings.get(build_cell, {}).get("direction", -1)) == posmod(east + 1, directions.size()) and int(inventory.get("iron_plate", -1)) == 2 and int(inventory.get("circuit", -1)) == 1 and int(inventory.get("aluminum_plate", -1)) == 1 and int(fast_belt_cost.get("aluminum_plate", 0)) == 1 and str(game.call("_building_name", "fast_belt")) == "Esteira rápida", "Shift+2 should select a rotatable fast belt that costs two iron plates, one circuit and one aluminum plate."):
		return false
	game.call("_refresh_hud")
	var hud_label: Label = game.get("hud_label")
	if not _expect(hud_label != null and hud_label.text.contains("Shift+2 rápida"), "The surface HUD should explain the fast-belt shortcut."):
		return false

	var fast_cell := Vector2i(25, 25)
	var fast_output_cell := Vector2i(26, 25)
	var fast_belt := _test_factory_building("fast_belt", east)
	fast_belt["cargo"] = "iron_plate"
	fast_belt["timer"] = 0.34
	var standard_output := _test_factory_building("belt", east)
	game.set("buildings", {fast_cell: fast_belt, fast_output_cell: standard_output})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[fast_cell].get("cargo", "")).is_empty() and str(buildings[fast_output_cell].get("cargo", "")) == "iron_plate", "A fast belt should send cargo after 0.35 seconds into a standard belt."):
		return false

	var standard_cell := Vector2i(30, 25)
	var fast_destination_cell := Vector2i(31, 25)
	var standard_belt := _test_factory_building("belt", east)
	standard_belt["cargo"] = "copper_plate"
	standard_belt["timer"] = 0.34
	var fast_destination := _test_factory_building("fast_belt", east)
	game.set("buildings", {standard_cell: standard_belt, fast_destination_cell: fast_destination})
	game.call("_advance_factory", 0.30)
	buildings = game.get("buildings")
	if not _expect(str(buildings[standard_cell].get("cargo", "")) == "copper_plate" and str(buildings[fast_destination_cell].get("cargo", "")).is_empty(), "A standard belt should keep its 0.65-second interval even when feeding a fast belt."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[standard_cell].get("cargo", "")).is_empty() and str(buildings[fast_destination_cell].get("cargo", "")) == "copper_plate", "A standard belt should deliver at 0.65 seconds into a fast belt."):
		return false

	var smelter_cell := Vector2i(35, 25)
	var producer_output_cell := Vector2i(36, 25)
	var smelter := _test_factory_building("smelter", east)
	smelter["ore_buffer"] = {"copper_ore": 1}
	smelter["timer"] = 2.19
	var producer_output := _test_factory_building("fast_belt", east)
	game.set("buildings", {smelter_cell: smelter, producer_output_cell: producer_output})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[producer_output_cell].get("cargo", "")) == "copper_plate" and int(buildings[smelter_cell].get("ore_buffer", {}).get("copper_ore", 0)) == 0, "A smelter should discharge production into an empty fast belt."):
		return false

	var blocked_cell := Vector2i(40, 25)
	var blocked_output_cell := Vector2i(41, 25)
	var blocked_fast_belt := _test_factory_building("fast_belt", east)
	blocked_fast_belt["cargo"] = "circuit"
	blocked_fast_belt["timer"] = 0.34
	var occupied_fast_output := _test_factory_building("fast_belt", east)
	occupied_fast_output["cargo"] = "stone"
	game.set("buildings", {blocked_cell: blocked_fast_belt, blocked_output_cell: occupied_fast_output})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cargo", "")) == "circuit" and str(buildings[blocked_output_cell].get("cargo", "")) == "stone", "A fast belt should retain cargo while its output is occupied."):
		return false
	occupied_fast_output = buildings[blocked_output_cell]
	occupied_fast_output["cargo"] = ""
	occupied_fast_output["timer"] = 0.0
	buildings[blocked_output_cell] = occupied_fast_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cargo", "")).is_empty() and str(buildings[blocked_output_cell].get("cargo", "")) == "circuit", "The fast belt should resume without losing its held item when output clears."):
		return false

	var save_cell := Vector2i(75, 30)
	var save_fast_belt := _test_factory_building("fast_belt", north)
	save_fast_belt["cargo"] = "copper_wire"
	save_fast_belt["timer"] = 0.27
	game.set("buildings", {save_cell: save_fast_belt})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 fast-belt save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_payload.get("buildings", [])[0].get("kind", "")) == "fast_belt" and str(saved_payload.get("buildings", [])[0].get("cargo", "")) == "copper_wire" and int(saved_payload.get("buildings", [])[0].get("direction", -1)) == north and is_equal_approx(float(saved_payload.get("buildings", [])[0].get("timer", -1.0)), 0.27), "Save v26 should preserve fast-belt kind, cargo, direction and partial travel time."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_cell].get("kind", "")) == "fast_belt" and str(buildings[save_cell].get("cargo", "")) == "copper_wire" and int(buildings[save_cell].get("direction", -1)) == north and is_equal_approx(float(buildings[save_cell].get("timer", -1.0)), 0.27), "Loading v26 should restore fast-belt cargo, direction and partial travel time without a schema migration."):
		return false

	var removal_cell := Vector2i(85, 30)
	var removal_fast_belt := _test_factory_building("fast_belt", east)
	removal_fast_belt["cargo"] = "circuit"
	player.position = _cell_center(removal_cell)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	inventory["aluminum_plate"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: removal_fast_belt})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("iron_plate", 0)) == 1 and int(inventory.get("circuit", 0)) == 1 and int(inventory.get("aluminum_plate", 0)) == 0, "Dismantling a fast belt should return its held item and half of its build cost."):
		return false
	return true
