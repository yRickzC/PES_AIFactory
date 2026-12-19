extends "res://tests/verify_module_13.gd"

func _verify_nickel_wire_and_circuit(game: Node) -> bool:
	var nickel_ingot := str(game.call("_element_product_id", 28, "Ni"))
	var original_buildings: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var original_train: Dictionary = (game.get("rail_train") as Dictionary).duplicate(true)
	var original_layer := str(game.get("current_layer"))
	var original_market_side := str(game.get("market_side"))
	var original_market_selection := int(game.get("market_selection"))
	var player: Node2D = game.get_node("Player")
	var original_position := player.position
	var east := (game.get("DIRECTIONS") as Array).find(Vector2i(1, 0))
	if not _expect(east >= 0, "Nickel-wire production should use the established east-facing direction."):
		return false
	game.set("current_layer", "surface")
	var storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	var normalized_stock: Dictionary = game.call("_normalize_storage_buffer", {"nickel_wire": 2})
	var filtered_choice: Dictionary = game.call("_storage_depot_output_choice", normalized_stock, 0, "nickel_wire")
	if not _expect(storage_kinds.has("nickel_wire") and int(normalized_stock.get("nickel_wire", 0)) == 2 and str(filtered_choice.get("item", "")) == "nickel_wire" and str(game.call("_item_name", "nickel_wire")) == "fio de níquel", "Nickel wire should have a localized name and work with depot storage and filters."):
		return false
	var buy_found := false
	var sell_found := false
	game.set("market_side", "buy")
	for offer_variant in game.call("_market_offers"):
		var offer: Dictionary = offer_variant
		if str(offer.get("item", "")) == "nickel_wire" and int(offer.get("price", 0)) == 18:
			buy_found = true
	game.set("market_side", "sell")
	var trade_inventory: Dictionary = original_inventory.duplicate(true)
	trade_inventory["nickel_wire"] = 1
	game.set("inventory", trade_inventory)
	for offer_variant in game.call("_market_offers"):
		var offer: Dictionary = offer_variant
		if str(offer.get("item", "")) == "nickel_wire" and int(offer.get("price", 0)) == 12:
			sell_found = true
	if not _expect(buy_found and sell_found, "The market should support buying and selling nickel wire."):
		return false

	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 1
	inventory["nickel_wire"] = 1
	inventory["iron_plate"] = 1
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.call("_craft_circuit")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("circuit", 0)) == 1 and int(inventory.get("copper_wire", 0)) == 0 and int(inventory.get("nickel_wire", 0)) == 0 and int(inventory.get("iron_plate", 0)) == 0, "Manual circuit crafting should consume one copper wire, one nickel wire and one iron plate."):
		return false
	var normalized_recipe: Dictionary = game.call("_normalize_circuit_input_buffer", {"copper_wire": 2, "nickel_wire": 2, "iron_plate": 1})
	if not _expect(int(normalized_recipe.get("copper_wire", 0)) == 2 and int(normalized_recipe.get("nickel_wire", 0)) == 0 and int(normalized_recipe.get("iron_plate", 0)) == 1, "The assembler should cap saved input buffers at two total wires."):
		return false

	var mill_cell := Vector2i(80, 70)
	var input_belt_cell := mill_cell + Vector2i(-1, 0)
	var input_belt := _test_factory_building("belt", east)
	input_belt["cargo"] = nickel_ingot
	input_belt["timer"] = 0.64
	var mill := _test_factory_building("wire_mill", east)
	game.set("inventory", original_inventory.duplicate(true))
	game.set("buildings", {input_belt_cell: input_belt, mill_cell: mill})
	game.call("_advance_factory", 0.02)
	var buildings: Dictionary = game.get("buildings")
	if not _expect(str(buildings[input_belt_cell].get("cargo", "")).is_empty() and str(buildings[mill_cell].get("cargo", "")) == nickel_ingot, "A belt should feed nickel ingots into the wire mill."):
		return false
	mill = buildings[mill_cell]
	mill["timer"] = 0.99
	buildings[mill_cell] = mill
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(int(inventory.get("nickel_wire", 0)) == 2 and str(buildings[mill_cell].get("cargo", "")).is_empty(), "One nickel ingot should make two nickel wires in the existing wire mill."):
		return false

	var output_mill_cell := Vector2i(90, 70)
	var output_belt_cell := output_mill_cell + Vector2i(1, 0)
	var output_downstream_cell := output_belt_cell + Vector2i(1, 0)
	var queued_mill := _test_factory_building("wire_mill", east)
	queued_mill["wire_output"] = 2
	queued_mill["wire_output_kind"] = "nickel_wire"
	var blocked_output := _test_factory_building("belt", east)
	blocked_output["cargo"] = "iron_plate"
	game.set("buildings", {output_mill_cell: queued_mill, output_belt_cell: blocked_output, output_downstream_cell: _test_factory_building("belt", east)})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[output_mill_cell].get("wire_output", 0)) == 2 and str(buildings[output_mill_cell].get("wire_output_kind", "")) == "nickel_wire", "A blocked output belt should preserve both queued nickel wires and their type."):
		return false
	if not _expect(str(game.call("_factory_status")) == "Estiradora aguardando saída: 2 fios de níquel pendentes.", "The wire-mill status should identify a blocked nickel-wire queue."):
		return false
	blocked_output = buildings[output_belt_cell]
	blocked_output["cargo"] = ""
	buildings[output_belt_cell] = blocked_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[output_belt_cell].get("cargo", "")) == "nickel_wire" and int(buildings[output_mill_cell].get("wire_output", 0)) == 1 and str(buildings[output_mill_cell].get("wire_output_kind", "")) == "nickel_wire", "The mill should route one nickel wire per output-belt slot."):
		return false

	var assembler_cell := Vector2i(80, 90)
	var assembler_input_cell := assembler_cell + Vector2i(-1, 0)
	var assembler_belt := _test_factory_building("belt", east)
	assembler_belt["cargo"] = "nickel_wire"
	assembler_belt["timer"] = 0.64
	var assembler := _test_factory_building("circuit_assembler", east)
	assembler["input_buffer"] = {"copper_wire": 1, "iron_plate": 1}
	assembler["timer"] = 0.0
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {assembler_input_cell: assembler_belt, assembler_cell: assembler})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	var assembler_buffer: Dictionary = buildings[assembler_cell].get("input_buffer", {})
	if not _expect(str(buildings[assembler_input_cell].get("cargo", "")).is_empty() and int(assembler_buffer.get("copper_wire", 0)) == 1 and int(assembler_buffer.get("nickel_wire", 0)) == 1 and int(assembler_buffer.get("iron_plate", 0)) == 1, "A nickel-wire belt should complete a mixed copper-nickel assembler recipe."):
		return false
	assembler = buildings[assembler_cell]
	assembler["timer"] = 1.48
	buildings[assembler_cell] = assembler
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.03)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("circuit", 0)) == 1 and (buildings[assembler_cell].get("input_buffer", {}) as Dictionary).is_empty(), "The mixed-wire recipe should produce one circuit and consume all three ingredients."):
		return false

	var station_a := Vector2i(18, 18)
	var station_b := Vector2i(20, 18)
	var source_depot := _test_factory_building("storage_depot", east)
	source_depot["stored_items"] = {"nickel_wire": 1}
	source_depot["storage_output_filter"] = "nickel_wire"
	var destination_depot := _test_factory_building("storage_depot", east)
	game.set("buildings", {station_a: source_depot, station_b: destination_depot})
	game.set("rail_train", {"exists": true, "route": [station_a, Vector2i(19, 18), station_b], "station_a": station_a, "station_b": station_b, "track_index": 0, "target_index": 2, "travel_direction": 1, "travel_progress": 0.0, "phase": "loading", "timer": 0.0, "cargo": [], "fuel": 1})
	game.call("_advance_rail_train", 0.66)
	game.call("_advance_rail_train", 0.66)
	var train: Dictionary = game.get("rail_train")
	if not _expect(str(train.get("phase", "")) == "moving" and (train.get("cargo", []) as Array).has("nickel_wire"), "The freight train should load nickel wire from a filtered depot."):
		return false
	game.call("_advance_rail_train", 2.0)
	game.call("_advance_rail_train", 0.66)
	buildings = game.get("buildings")
	if not _expect(int(buildings[station_b].get("stored_items", {}).get("nickel_wire", 0)) == 1, "The freight train should deliver nickel wire to the destination depot."):
		return false

	var save_cell := Vector2i(100, 70)
	var save_mill := _test_factory_building("wire_mill", east)
	save_mill["wire_output"] = 1
	save_mill["wire_output_kind"] = "nickel_wire"
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["nickel_wire"] = 4
	game.set("inventory", inventory)
	game.set("buildings", {save_cell: save_mill})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the nickel-wire save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_mill_row: Dictionary = {}
	if current_payload is Dictionary:
		for row_variant in current_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_cell.x and int(row_variant.get("y", -1)) == save_cell.y:
				saved_mill_row = row_variant
				break
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_mill_row.get("wire_output_kind", "")) == "nickel_wire" and int(current_payload.get("inventory", {}).get("nickel_wire", -1)) == 4, "The current save should preserve nickel-wire inventory and queued wire type."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_cell].get("wire_output_kind", "")) == "nickel_wire" and int((game.get("inventory") as Dictionary).get("nickel_wire", -1)) == 4, "Loading the current save should restore the nickel-wire queue and inventory."):
		return false

	var legacy_payload: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 32
	var legacy_inventory: Dictionary = (legacy_payload.get("inventory", {}) as Dictionary).duplicate(true)
	legacy_inventory.erase("nickel_wire")
	legacy_payload["inventory"] = legacy_inventory
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_cell.x and int(row_variant.get("y", -1)) == save_cell.y:
			row_variant.erase("wire_output_kind")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v32 nickel-wire migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("nickel_wire", -1)) == 0 and int(inventory.get("bronze_bar", -1)) == 0 and int(buildings[save_cell].get("wire_output", 0)) == 1 and str(buildings[save_cell].get("wire_output_kind", "")) == "copper_wire", "Loading v32 should default new stock to zero and treat old queued wires as copper."):
		return false

	var v33_payload: Dictionary = (current_payload as Dictionary).duplicate(true)
	v33_payload["save_version"] = 33
	var v33_inventory: Dictionary = (v33_payload.get("inventory", {}) as Dictionary).duplicate(true)
	v33_inventory.erase("bronze_bar")
	v33_payload["inventory"] = v33_inventory
	var v33_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(v33_file != null, "Could not write the v33 bronze migration fixture."):
		return false
	v33_file.store_string(JSON.stringify(v33_payload))
	v33_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("bronze_bar", -1)) == 0 and int(inventory.get("nickel_wire", -1)) == 4 and str(buildings[save_cell].get("wire_output_kind", "")) == "nickel_wire", "Loading v33 should initialize bronze without changing nickel stock or a typed wire queue."):
		return false

	game.set("buildings", {save_cell: save_mill})
	inventory = inventory.duplicate(true)
	inventory["nickel_wire"] = 0
	game.set("inventory", inventory)
	player.position = _cell_center(save_cell)
	game.call("_remove_building", save_cell)
	inventory = game.get("inventory")
	if not _expect(not (game.get("buildings") as Dictionary).has(save_cell) and int(inventory.get("nickel_wire", 0)) == 1, "Dismantling a wire mill should return its pending nickel wire."):
		return false

	game.set("buildings", original_buildings)
	game.set("inventory", original_inventory)
	game.set("rail_train", original_train)
	game.set("current_layer", original_layer)
	game.set("market_side", original_market_side)
	game.set("market_selection", original_market_selection)
	player.position = original_position
	return true


func _verify_circuit_assembler_belt_output(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var west := directions.find(Vector2i(-1, 0))
	if not _expect(east >= 0 and west >= 0, "Circuit output should use the established machine directions."):
		return false
	var assembler_cell := Vector2i(60, 40)
	var input_cell := assembler_cell + Vector2i(-1, 0)
	var output_cell := assembler_cell + Vector2i(1, 0)
	var assembler := _test_factory_building("circuit_assembler", east)
	assembler["input_buffer"] = {"copper_wire": 2, "iron_plate": 1}
	assembler["timer"] = 1.48
	var output_belt := _test_factory_building("belt", east)
	output_belt["cargo"] = "iron_plate"
	output_belt["timer"] = 0.64
	game.set("buildings", {assembler_cell: assembler, output_cell: output_belt})
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.call("_advance_factory", 0.03)
	var buildings: Dictionary = game.get("buildings")
	if not _expect(int(buildings[assembler_cell].get("circuit_output", 0)) == 1 and (buildings[assembler_cell].get("input_buffer", {}) as Dictionary).is_empty() and str(buildings[output_cell].get("cargo", "")) == "iron_plate" and int((game.get("inventory") as Dictionary).get("circuit", 0)) == 0, "A completed recipe should become one pending circuit when its output belt is occupied."):
		return false
	var input_belt := _test_factory_building("belt", east)
	input_belt["cargo"] = "copper_wire"
	input_belt["timer"] = 0.64
	buildings[input_cell] = input_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	var blocked_status := str(game.call("_factory_status"))
	if not _expect(int(buildings[assembler_cell].get("circuit_output", 0)) == 1 and str(buildings[input_cell].get("cargo", "")) == "copper_wire" and blocked_status == "Montadora aguardando saída: circuito pendente.", "A pending circuit should block new ingredient belts and explain the output blockage; queue=%d input=%s status=%s." % [int(buildings[assembler_cell].get("circuit_output", 0)), str(buildings[input_cell].get("cargo", "")), blocked_status]):
		return false
	output_belt = buildings[output_cell]
	output_belt["cargo"] = ""
	output_belt["timer"] = 0.0
	buildings[output_cell] = output_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[assembler_cell].get("circuit_output", 0)) == 0 and str(buildings[output_cell].get("cargo", "")) == "circuit", "The assembler should send its pending circuit first when the output belt clears."):
		return false
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[input_cell].get("cargo", "")).is_empty() and int(buildings[assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 1, "Ingredient belts should resume after the pending output is delivered."):
		return false
	var depot_cell := assembler_cell + Vector2i(2, 0)
	var depot := _test_factory_building("storage_depot", east)
	buildings[depot_cell] = depot
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.66)
	buildings = game.get("buildings")
	if not _expect(int(buildings[depot_cell].get("stored_items", {}).get("circuit", 0)) == 1 and str(buildings[output_cell].get("cargo", "")).is_empty(), "A circuit should travel from the assembler to a downstream storage depot; stored=%s belt=%s status=%s." % [str(buildings[depot_cell].get("stored_items", {})), str(buildings[output_cell].get("cargo", "")), str(game.call("_factory_status"))]):
		return false

	var save_assembler_cell := Vector2i(70, 40)
	var save_output_cell := save_assembler_cell + Vector2i(1, 0)
	var save_assembler := _test_factory_building("circuit_assembler", east)
	save_assembler["input_buffer"] = {"copper_wire": 1}
	save_assembler["circuit_output"] = 1
	var save_output_belt := _test_factory_building("belt", east)
	save_output_belt["cargo"] = "iron_plate"
	var save_depot_cell := Vector2i(75, 40)
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"circuit": 2}
	var save_mill_cell := Vector2i(73, 40)
	var save_mill := _test_factory_building("wire_mill", east)
	save_mill["wire_output"] = 1
	game.set("buildings", {save_assembler_cell: save_assembler, save_output_cell: save_output_belt, save_depot_cell: save_depot, save_mill_cell: save_mill})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the circuit-output save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_assembler_cell.x and int(row_variant.get("y", -1)) == save_assembler_cell.y:
				saved_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_row.get("circuit_output", 0)) == 1, "Save v26 should preserve the circuit assembler's pending output."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2 and int(buildings[save_mill_cell].get("wire_output", 0)) == 1, "Loading v26 should restore the pending circuit while retaining existing depot and wire-mill data."):
		return false
	save_output_belt = buildings[save_output_cell]
	save_output_belt["cargo"] = ""
	save_output_belt["timer"] = 0.0
	buildings[save_output_cell] = save_output_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_assembler_cell].get("circuit_output", 0)) == 0 and str(buildings[save_output_cell].get("cargo", "")) == "circuit" and int(buildings[save_assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 1, "A loaded output queue should clear before using its saved ingredient buffer."):
		return false

	var migration_assembler: Dictionary = buildings[save_assembler_cell]
	migration_assembler["circuit_output"] = 1
	buildings[save_assembler_cell] = migration_assembler
	var migration_mill: Dictionary = buildings[save_mill_cell]
	migration_mill["wire_output"] = 1
	buildings[save_mill_cell] = migration_mill
	save_output_belt = buildings[save_output_cell]
	save_output_belt["cargo"] = "iron_plate"
	buildings[save_output_cell] = save_output_belt
	game.set("buildings", buildings)
	game.call("_save_game")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v16 circuit-output migration fixture."):
		return false
	var legacy_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(legacy_payload is Dictionary, "The v16 migration fixture should be valid JSON."):
		return false
	legacy_payload["save_version"] = 16
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("circuit_output")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v16 circuit-output migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	var migrated_assembler: Dictionary = buildings[save_assembler_cell]
	var migrated_depot: Dictionary = buildings[save_depot_cell]
	var migrated_mill: Dictionary = buildings[save_mill_cell]
	if not _expect(int(migrated_assembler.get("circuit_output", -1)) == 0 and int(migrated_assembler.get("input_buffer", {}).get("copper_wire", 0)) == 1 and int(migrated_depot.get("stored_items", {}).get("circuit", 0)) == 2 and int(migrated_mill.get("wire_output", 0)) == 1, "A v16 save should default the new queue to empty and preserve assembler input, depot storage and wire-mill output; queue=%d input=%s depot=%s mill=%d." % [int(migrated_assembler.get("circuit_output", -1)), str(migrated_assembler.get("input_buffer", {})), str(migrated_depot.get("stored_items", {})), int(migrated_mill.get("wire_output", 0))]):
		return false
	return true
