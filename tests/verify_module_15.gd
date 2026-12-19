extends "res://tests/verify_module_14.gd"

func _verify_storage_depot(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var west := directions.find(Vector2i(-1, 0))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and west >= 0 and south >= 0, "Storage depots should accept belts from the existing directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var build_cell := Vector2i(14, 24)
	player.position = _cell_center(build_cell)
	game.set("current_layer", "surface")
	game.set("buildings", {})
	game.set("villagers", {})
	game.set("vehicle_state", {"exists": false, "position": Vector2.ZERO, "fuel": 0, "fuel_timer": 0.0, "mounted": false})
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources.erase(build_cell)
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[build_cell] = 0
	game.set("terrain", terrain)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["wood"] = 4
	inventory["stone"] = 2
	game.set("inventory", inventory)
	var build_key := InputEventKey.new()
	build_key.pressed = true
	build_key.keycode = KEY_F10
	game.call("_input", build_key)
	game.call("_place_building", build_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(build_cell, {}).get("kind", "")) == "storage_depot" and int(inventory.get("wood", -1)) == 0 and int(inventory.get("stone", -1)) == 0 and str(game.call("_building_name", "storage_depot")) == "Depósito de carga", "F10 should place the storage depot and charge four wood and two stone."):
		return false

	var depot_cell := Vector2i(20, 20)
	var west_belt_cell := Vector2i(19, 20)
	var north_belt_cell := Vector2i(20, 19)
	var depot := _test_factory_building("storage_depot", east)
	depot["stored_items"] = {"iron_plate": 18, "circuit": 1}
	var west_belt := _test_factory_building("belt", east)
	west_belt["cargo"] = "copper_wire"
	west_belt["timer"] = 0.64
	var north_belt := _test_factory_building("belt", south)
	north_belt["cargo"] = "carbon_ore"
	north_belt["timer"] = 0.64
	game.set("buildings", {west_belt_cell: west_belt, north_belt_cell: north_belt, depot_cell: depot})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	var stored_items: Dictionary = depot.get("stored_items", {})
	var held_belts := 0
	for belt_cell in [west_belt_cell, north_belt_cell]:
		if not str(buildings[belt_cell].get("cargo", "")).is_empty():
			held_belts += 1
	if not _expect(_storage_count_for_test(stored_items) == 20 and held_belts == 1 and str(game.call("_factory_status")) == "Depósito cheio: a esteira aguarda espaço.", "The depot should accept mixed items only until its 20-unit capacity and leave excess on a belt."):
		return false

	var invalid_cell := Vector2i(20, 19)
	var invalid_belt := _test_factory_building("belt", south)
	invalid_belt["cargo"] = "unknown_item"
	invalid_belt["timer"] = 0.64
	game.set("buildings", {depot_cell: depot, invalid_cell: invalid_belt})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[invalid_cell].get("cargo", "")) == "unknown_item" and str(game.call("_factory_status")) == "Depósito bloqueado: item desconhecido no inventário.", "An item absent from inventory should stay on its belt and be reported as incompatible."):
		return false
	if not _expect(game.call("_nearest_storage_depot", _cell_center(depot_cell + Vector2i(4, 0)), TILE_SIZE * 1.6) == Vector2i(-1, -1), "The storage depot should be usable only inside the established interaction radius."):
		return false
	var generator_cell := depot_cell + Vector2i(1, 0)
	var nearby_generator := _test_factory_building("power_generator")
	game.set("buildings", {depot_cell: buildings[depot_cell], generator_cell: nearby_generator})
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["carbon_ore"] = 1
	game.set("inventory", inventory)
	player.position = _cell_center(generator_cell) + Vector2(6.0, 0.0)
	var competing_interact_key := InputEventKey.new()
	competing_interact_key.pressed = true
	competing_interact_key.keycode = KEY_E
	game.call("_input", competing_interact_key)
	buildings = game.get("buildings")
	if not _expect(int(buildings[generator_cell].get("power_charge", 0)) == 1 and _storage_count_for_test(buildings[depot_cell].get("stored_items", {})) == 20, "E should keep targeting the nearest generator when it is closer than a loaded depot."):
		return false

	var stored_before_collection: Dictionary = (buildings[depot_cell].get("stored_items", {}) as Dictionary).duplicate(true)
	var expected_total := _storage_count_for_test(stored_before_collection)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	for item in ["iron_plate", "circuit", "copper_wire", "carbon_ore"]:
		inventory[item] = 0
	game.set("inventory", inventory)
	player.position = _cell_center(depot_cell)
	game.set("buildings", {depot_cell: buildings[depot_cell]})
	var interact_key := InputEventKey.new()
	interact_key.pressed = true
	interact_key.keycode = KEY_E
	game.call("_input", interact_key)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	var collected_total := 0
	for item in ["iron_plate", "circuit", "copper_wire", "carbon_ore"]:
		collected_total += int(inventory.get(item, 0))
	if not _expect((buildings[depot_cell].get("stored_items", {}) as Dictionary).is_empty() and collected_total == expected_total and str(game.call("_factory_status")) == "Depósito vazio: direcione uma esteira para ele.", "Pressing E near the depot should collect its entire buffer and leave the depot empty."):
		return false

	var removal_cell := Vector2i(30, 60)
	var removal_depot := _test_factory_building("storage_depot", east)
	removal_depot["stored_items"] = {"wood": 3, "stone": 2}
	player.position = _cell_center(removal_cell)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["wood"] = 0
	inventory["stone"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: removal_depot})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("wood", 0)) == 5 and int(inventory.get("stone", 0)) == 3, "Dismantling the depot should return its contents and half of the construction cost."):
		return false

	var save_cell := Vector2i(40, 30)
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"copper_wire": 2, "iron_plate": 3}
	game.set("buildings", {save_cell: save_depot})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the storage-depot save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_cell.x and int(row_variant.get("y", -1)) == save_cell.y:
				saved_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_row.get("stored_items", {}).get("copper_wire", 0)) == 2 and int(saved_row.get("stored_items", {}).get("iron_plate", 0)) == 3, "Save v26 should persist every stored item in the depot."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_cell].get("stored_items", {}).get("copper_wire", 0)) == 2 and int(buildings[save_cell].get("stored_items", {}).get("iron_plate", 0)) == 3, "Loading v26 should restore the depot's stored items."):
		return false

	var migration_depot_cell := Vector2i(50, 30)
	var migration_assembler_cell := Vector2i(51, 30)
	var migration_mill_cell := Vector2i(52, 30)
	var migration_depot := _test_factory_building("storage_depot", east)
	migration_depot["stored_items"] = {"iron_plate": 5}
	var migration_assembler := _test_factory_building("circuit_assembler", east)
	migration_assembler["input_buffer"] = {"copper_wire": 2, "iron_plate": 1}
	var migration_mill := _test_factory_building("wire_mill", east)
	migration_mill["wire_output"] = 1
	game.set("buildings", {migration_depot_cell: migration_depot, migration_assembler_cell: migration_assembler, migration_mill_cell: migration_mill})
	game.call("_save_game")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v15 storage-depot migration fixture."):
		return false
	var legacy_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(legacy_payload is Dictionary, "The v15 migration fixture should be valid JSON."):
		return false
	legacy_payload["save_version"] = 15
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("stored_items")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v15 migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect((buildings[migration_depot_cell].get("stored_items", {}) as Dictionary).is_empty() and int(buildings[migration_assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 2 and int(buildings[migration_mill_cell].get("wire_output", 0)) == 1, "Loading v15 should initialize depot storage empty while preserving the assembler and wire-mill buffers."):
		return false
	return true


func _verify_storage_depot_output(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var storage_item_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	var iron_plate_index := storage_item_kinds.find("iron_plate")
	var iron_plate_next_index := (iron_plate_index + 1) % storage_item_kinds.size()
	var east := directions.find(Vector2i(1, 0))
	var north := directions.find(Vector2i(0, -1))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and north >= 0 and south >= 0, "The depot output should use the existing cardinal directions."):
		return false
	game.set("current_layer", "surface")
	var depot_cell := Vector2i(24, 25)
	var output_cell := depot_cell + Vector2i(1, 0)
	var depot := _test_factory_building("storage_depot", east)
	depot["stored_items"] = {"wood": 1, "copper_ore": 1}
	var output_belt := _test_factory_building("fast_belt", east)
	game.set("buildings", {depot_cell: depot, output_cell: output_belt})
	game.call("_advance_factory", 0.01)
	var buildings: Dictionary = game.get("buildings")
	depot = buildings[depot_cell]
	output_belt = buildings[output_cell]
	var stored_items: Dictionary = depot.get("stored_items", {})
	if not _expect(str(output_belt.get("cargo", "")) == "wood" and int(stored_items.get("wood", 0)) == 0 and int(stored_items.get("copper_ore", 0)) == 1 and int(depot.get("storage_output_next_item", -1)) == 1, "An aligned fast belt should receive one depot item and advance the circular preference."):
		return false
	output_belt["cargo"] = ""
	output_belt["timer"] = 0.0
	stored_items["wood"] = 1
	depot["stored_items"] = stored_items
	buildings[depot_cell] = depot
	buildings[output_cell] = output_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	output_belt = buildings[output_cell]
	stored_items = depot.get("stored_items", {})
	var copper_ore_next_index := (storage_item_kinds.find("copper_ore") + 1) % storage_item_kinds.size()
	if not _expect(str(output_belt.get("cargo", "")) == "copper_ore" and int(stored_items.get("wood", 0)) == 1 and int(stored_items.get("copper_ore", 0)) == 0 and int(depot.get("storage_output_next_item", -1)) == copper_ore_next_index, "Circular output should skip empty types and let a less frequent item pass a replenished wood stock."):
		return false
	output_belt["cargo"] = ""
	output_belt["timer"] = 0.0
	buildings[output_cell] = output_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	output_belt = buildings[output_cell]
	if not _expect(str(output_belt.get("cargo", "")) == "wood" and _storage_count_for_test(depot.get("stored_items", {})) == 0 and int(depot.get("storage_output_next_item", -1)) == 1, "Circular depot output should wrap to a stocked type after visiting the item list."):
		return false

	var common_depot_cell := Vector2i(27, 25)
	var common_output_cell := common_depot_cell + Vector2i(1, 0)
	var common_depot := _test_factory_building("storage_depot", east)
	common_depot["stored_items"] = {"stone": 1}
	var common_belt := _test_factory_building("belt", east)
	game.set("buildings", {common_depot_cell: common_depot, common_output_cell: common_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[common_output_cell].get("cargo", "")) == "stone" and int(buildings[common_depot_cell].get("stored_items", {}).get("stone", 0)) == 0, "A common aligned belt should also receive one stored item."):
		return false

	var blocked_cell := Vector2i(35, 30)
	var blocked_output_cell := blocked_cell + Vector2i(0, -1)
	var blocked_depot := _test_factory_building("storage_depot", north)
	blocked_depot["stored_items"] = {"iron_plate": 1}
	blocked_depot["storage_output_next_item"] = iron_plate_index
	game.set("buildings", {blocked_cell: blocked_depot})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_cell].get("stored_items", {}).get("iron_plate", 0)) == 1 and int(buildings[blocked_cell].get("storage_output_next_item", -1)) == iron_plate_index, "A depot without an output belt should preserve stock and its circular preference."):
		return false
	var misaligned_output := _test_factory_building("belt", south)
	game.set("buildings", {blocked_cell: blocked_depot, blocked_output_cell: misaligned_output})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_cell].get("stored_items", {}).get("iron_plate", 0)) == 1 and int(buildings[blocked_cell].get("storage_output_next_item", -1)) == iron_plate_index and str(game.call("_factory_status")) == "Depósito bloqueado: alinhe a esteira com a seta.", "A depot should keep its stock and report an output belt that faces the wrong way."):
		return false
	var occupied_output: Dictionary = buildings[blocked_output_cell]
	occupied_output["direction"] = north
	occupied_output["cargo"] = "stone"
	buildings[blocked_output_cell] = occupied_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_cell].get("stored_items", {}).get("iron_plate", 0)) == 1 and int(buildings[blocked_cell].get("storage_output_next_item", -1)) == iron_plate_index and str(game.call("_factory_status")).contains("aguardando espaço na saída"), "An occupied output belt should leave the depot stock and preference unchanged."):
		return false
	occupied_output = buildings[blocked_output_cell]
	occupied_output["cargo"] = ""
	occupied_output["timer"] = 0.0
	buildings[blocked_output_cell] = occupied_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_cell].get("stored_items", {}).get("iron_plate", 0)) == 0 and str(buildings[blocked_output_cell].get("cargo", "")) == "iron_plate" and int(buildings[blocked_cell].get("storage_output_next_item", -1)) == iron_plate_next_index, "Clearing the output should transfer exactly one item and then advance the preference."):
		return false

	var save_depot_cell := Vector2i(45, 30)
	var save_crossing_cell := Vector2i(47, 30)
	var save_merger_cell := Vector2i(48, 30)
	var save_depot := _test_factory_building("storage_depot", north)
	save_depot["stored_items"] = {"wood": 2, "iron_plate": 1}
	save_depot["storage_output_next_item"] = iron_plate_index
	var save_crossing := _test_factory_building("belt_crossing", east)
	save_crossing["cross_horizontal_cargo"] = "copper_ore"
	save_crossing["cross_horizontal_direction"] = east
	var save_merger := _test_factory_building("belt_merger", east)
	save_merger["cargo"] = "circuit"
	save_merger["merger_input_priority"] = 2
	game.set("buildings", {save_depot_cell: save_depot, save_crossing_cell: save_crossing, save_merger_cell: save_merger})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 storage-output save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_depot_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and Vector2i(int(row_variant.get("x", -1)), int(row_variant.get("y", -1))) == save_depot_cell:
				saved_depot_row = row_variant
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_depot_row.get("direction", -1)) == north and int(saved_depot_row.get("storage_output_next_item", -1)) == iron_plate_index and int(saved_depot_row.get("stored_items", {}).get("wood", 0)) == 2 and int(saved_depot_row.get("stored_items", {}).get("iron_plate", 0)) == 1, "Save v26 should preserve depot stock, direction and the next circular item."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_depot_cell].get("storage_output_next_item", -1)) == iron_plate_index and int(buildings[save_depot_cell].get("stored_items", {}).get("wood", 0)) == 2 and int(buildings[save_depot_cell].get("direction", -1)) == north and str(buildings[save_crossing_cell].get("cross_horizontal_cargo", "")) == "copper_ore" and int(buildings[save_merger_cell].get("merger_input_priority", -1)) == 2, "Loading v26 should restore the depot and preserve existing crossing and merger data."):
		return false
	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 22
	for legacy_row_variant in legacy_payload.get("buildings", []):
		if legacy_row_variant is Dictionary and str(legacy_row_variant.get("kind", "")) == "storage_depot":
			legacy_row_variant.erase("storage_output_next_item")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v22 storage-output migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_depot_cell].get("storage_output_next_item", -1)) == 0 and int(buildings[save_depot_cell].get("stored_items", {}).get("wood", 0)) == 2 and int(buildings[save_depot_cell].get("stored_items", {}).get("iron_plate", 0)) == 1 and int(buildings[save_depot_cell].get("direction", -1)) == north and str(buildings[save_crossing_cell].get("cross_horizontal_cargo", "")) == "copper_ore" and int(buildings[save_merger_cell].get("merger_input_priority", -1)) == 2, "Loading v22 should start depot output at the first item while preserving stock and previous factory buffers."):
		return false
	return true
