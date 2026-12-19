extends "res://tests/verify_module_15.gd"

func _verify_storage_depot_output_filter(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var storage_item_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	var iron_plate_next_index := (storage_item_kinds.find("iron_plate") + 1) % storage_item_kinds.size()
	var east := directions.find(Vector2i(1, 0))
	var north := directions.find(Vector2i(0, -1))
	if not _expect(east >= 0 and north >= 0, "The depot filter should use the existing directions."):
		return false
	game.set("current_layer", "surface")
	var player: Node2D = game.get_node("Player")
	var depot_cell := Vector2i(26, 35)
	var output_cell := depot_cell + Vector2i(1, 0)
	var biomes: Dictionary = game.get("biomes")
	biomes[depot_cell] = "forest"
	biomes[output_cell] = "forest"
	game.set("biomes", biomes)
	player.position = _cell_center(depot_cell)
	var depot := _test_factory_building("storage_depot", east)
	depot["stored_items"] = {"wood": 1, "iron_plate": 1}
	var output_belt := _test_factory_building("belt", east)
	game.set("buildings", {depot_cell: depot, output_cell: output_belt})
	var filter_key := InputEventKey.new()
	filter_key.pressed = true
	filter_key.keycode = KEY_M
	game.call("_input", filter_key)
	var buildings: Dictionary = game.get("buildings")
	depot = buildings[depot_cell]
	if not _expect(str(depot.get("storage_output_filter", "")) == "wood" and int(depot.get("stored_items", {}).get("wood", 0)) == 1 and int(depot.get("stored_items", {}).get("iron_plate", 0)) == 1, "M should select the first stocked item without consuming it."):
		return false
	game.call("_input", filter_key)
	buildings = game.get("buildings")
	if not _expect(str(buildings[depot_cell].get("storage_output_filter", "")) == "iron_plate", "M should cycle stocked item types in the factory's stable order."):
		return false
	game.call("_input", filter_key)
	buildings = game.get("buildings")
	if not _expect(str(buildings[depot_cell].get("storage_output_filter", "")) == "", "M should return to unfiltered round-robin after the last stocked type."):
		return false
	game.call("_input", filter_key)
	buildings = game.get("buildings")
	if not _expect(str(buildings[depot_cell].get("storage_output_filter", "")) == "wood", "M should wrap from unfiltered mode to the first stocked type."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	output_belt = buildings[output_cell]
	if not _expect(str(output_belt.get("cargo", "")) == "wood" and int(depot.get("stored_items", {}).get("wood", 0)) == 0 and int(depot.get("stored_items", {}).get("iron_plate", 0)) == 1 and str(depot.get("storage_output_filter", "")) == "wood", "An active filter should export only its item and retain other types."):
		return false
	output_belt["cargo"] = ""
	output_belt["timer"] = 0.0
	buildings[output_cell] = output_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	output_belt = buildings[output_cell]
	if not _expect(str(output_belt.get("cargo", "")).is_empty() and int(depot.get("stored_items", {}).get("iron_plate", 0)) == 1 and str(depot.get("storage_output_filter", "")) == "wood" and str(game.call("_factory_status")).contains("aguardando estoque"), "An empty filtered stock should wait without leaking another item."):
		return false
	game.call("_input", filter_key)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	if not _expect(str(depot.get("storage_output_filter", "")) == "iron_plate", "M should select the next available type when the filtered item has run out."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	output_belt = buildings[output_cell]
	if not _expect(str(output_belt.get("cargo", "")) == "iron_plate" and int(depot.get("stored_items", {}).get("iron_plate", 0)) == 0 and int(depot.get("storage_output_next_item", -1)) == iron_plate_next_index, "The next filter should export only its matching item and preserve circular progress."):
		return false
	game.call("_input", filter_key)
	buildings = game.get("buildings")
	if not _expect(str(buildings[depot_cell].get("storage_output_filter", "")) == "", "M should clear the filter when no types remain in storage."):
		return false
	game.call("_input", filter_key)
	if not _expect(str(game.get("status_message")).contains("Guarde um item"), "M should explain that an empty depot needs stock before it can be filtered."):
		return false
	game.set("buildings", {})
	game.call("_input", filter_key)
	if not _expect(str(game.get("status_message")).contains("Aproxime-se de um depósito"), "M without a nearby depot should explain how to use the filter."):
		return false

	var save_depot_cell := Vector2i(46, 35)
	var save_depot := _test_factory_building("storage_depot", north)
	save_depot["stored_items"] = {"wood": 2, "iron_plate": 1}
	save_depot["storage_output_next_item"] = iron_plate_next_index
	save_depot["storage_output_filter"] = "copper_ore"
	game.set("buildings", {save_depot_cell: save_depot})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 storage-filter save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_depot_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and Vector2i(int(row_variant.get("x", -1)), int(row_variant.get("y", -1))) == save_depot_cell:
				saved_depot_row = row_variant
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_depot_row.get("storage_output_filter", "")) == "copper_ore" and int(saved_depot_row.get("storage_output_next_item", -1)) == iron_plate_next_index and int(saved_depot_row.get("stored_items", {}).get("wood", 0)) == 2 and int(saved_depot_row.get("direction", -1)) == north, "Save v26 should persist the filter, stock, direction and circular preference."):
		return false
	game.call("_load_game")
	var buildings_after_load: Dictionary = game.get("buildings")
	if not _expect(str(buildings_after_load[save_depot_cell].get("storage_output_filter", "")) == "copper_ore" and int(buildings_after_load[save_depot_cell].get("stored_items", {}).get("wood", 0)) == 2 and int(buildings_after_load[save_depot_cell].get("storage_output_next_item", -1)) == iron_plate_next_index and int(buildings_after_load[save_depot_cell].get("direction", -1)) == north, "Loading v26 should restore the filter and preserve all existing depot state."):
		return false
	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 23
	for legacy_row_variant in legacy_payload.get("buildings", []):
		if legacy_row_variant is Dictionary and str(legacy_row_variant.get("kind", "")) == "storage_depot":
			legacy_row_variant.erase("storage_output_filter")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v23 storage-filter migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings_after_load = game.get("buildings")
	if not _expect(str(buildings_after_load[save_depot_cell].get("storage_output_filter", "")) == "" and int(buildings_after_load[save_depot_cell].get("storage_output_next_item", -1)) == iron_plate_next_index and int(buildings_after_load[save_depot_cell].get("stored_items", {}).get("wood", 0)) == 2 and int(buildings_after_load[save_depot_cell].get("direction", -1)) == north, "Loading v23 should default to no filter and preserve the previous depot state."):
		return false
	return true


func _verify_rail_train(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var storage_item_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	var iron_plate_next_index := (storage_item_kinds.find("iron_plate") + 1) % storage_item_kinds.size()
	var east := directions.find(Vector2i(1, 0))
	if not _expect(east >= 0, "The freight train should use the existing cardinal directions."):
		return false
	var station_a := Vector2i(20, 20)
	var station_b := Vector2i(25, 20)
	var locomotive_cell := Vector2i(21, 20)
	var south := directions.find(Vector2i(0, 1))
	if not _expect(south >= 0, "The depot export belt should use the established south direction."):
		return false
	var buildings: Dictionary = {
		station_a: _test_factory_building("storage_depot", east),
		station_b: _test_factory_building("storage_depot", east),
	}
	for x in range(21, 25):
		buildings[Vector2i(x, 20)] = _test_factory_building("rail_track")
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(locomotive_cell)
	game.set("current_layer", "surface")
	game.set("market_open", false)
	game.set("villagers", {})
	game.set("vehicle_state", game.call("_default_vehicle_state"))
	game.set("rail_train", game.call("_default_rail_train_state"))
	game.set("buildings", buildings)
	var shift_five := InputEventKey.new()
	shift_five.pressed = true
	shift_five.keycode = KEY_5
	shift_five.shift_pressed = true
	game.call("_input", shift_five)
	if not _expect(str(game.get("selected_building")) == "rail_track" and game.call("_building_cost", "rail_track") == {"iron_plate": 1, "wood": 1}, "Shift+5 should select affordable track segments made with existing materials."):
		return false
	var shift_six := InputEventKey.new()
	shift_six.pressed = true
	shift_six.keycode = KEY_6
	shift_six.shift_pressed = true
	game.call("_input", shift_six)
	game.set("direction_index", east)
	if not _expect(str(game.get("selected_building")) == "rail_locomotive" and game.call("_building_cost", "rail_locomotive") == {"steel_plate": 4, "circuit": 2, "bronze_bar": 2}, "Shift+6 should select the locomotive and show its steel/circuit/bronze cost."):
		return false
	var route: Dictionary = game.call("_build_rail_route", locomotive_cell, east)
	if not _expect(bool(route.get("valid", false)) and route.get("route", []).size() == 4 and route.get("station_a") == station_a and route.get("station_b") == station_b, "A straight line with two depot endpoints should produce a complete four-tile route."):
		return false
	var broken := buildings.duplicate(true)
	broken.erase(Vector2i(23, 20))
	game.set("buildings", broken)
	if not _expect(not bool(game.call("_build_rail_route", locomotive_cell, east).get("valid", false)), "A missing track segment should invalidate a freight route."):
		return false
	var curved := buildings.duplicate(true)
	curved.erase(Vector2i(23, 20))
	curved[Vector2i(22, 21)] = _test_factory_building("rail_track")
	curved[Vector2i(22, 22)] = _test_factory_building("rail_track")
	game.set("buildings", curved)
	if not _expect(not bool(game.call("_build_rail_route", locomotive_cell, east).get("valid", false)), "A curved rail should not be accepted as a route."):
		return false
	var branched := buildings.duplicate(true)
	branched[Vector2i(22, 21)] = _test_factory_building("rail_track")
	game.set("buildings", branched)
	if not _expect(not bool(game.call("_build_rail_route", locomotive_cell, east).get("valid", false)), "A rail branch should invalidate the route."):
		return false
	var third_station := buildings.duplicate(true)
	third_station.erase(Vector2i(23, 20))
	third_station[Vector2i(23, 20)] = _test_factory_building("storage_depot", east)
	game.set("buildings", third_station)
	if not _expect(not bool(game.call("_build_rail_route", locomotive_cell, east).get("valid", false)), "A third depot joined to the rail line should invalidate it."):
		return false
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["steel_plate"] = 4
	inventory["circuit"] = 2
	inventory["bronze_bar"] = 2
	inventory["refined_fuel"] = 1
	inventory["carbon_ore"] = 4
	game.set("inventory", inventory)
	game.set("buildings", broken)
	game.call("_place_building", locomotive_cell)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("steel_plate", 0)) == 4 and int(inventory.get("circuit", 0)) == 2 and int(inventory.get("bronze_bar", 0)) == 2 and not bool(game.get("rail_train").get("exists", false)), "Rejecting a broken route should neither install the train nor charge its materials."):
		return false
	game.set("buildings", buildings)
	var source: Dictionary = buildings[station_a]
	source["stored_items"] = {"iron_plate": 9, "copper_plate": 2}
	source["storage_output_filter"] = "iron_plate"
	source["direction"] = south
	var source_output_cell := station_a + Vector2i(0, 1)
	buildings[source_output_cell] = _test_factory_building("belt", south)
	var destination: Dictionary = buildings[station_b]
	destination["stored_items"] = {"iron_plate": 18}
	buildings[station_a] = source
	buildings[station_b] = destination
	game.set("buildings", buildings)
	game.call("_place_building", locomotive_cell)
	var train: Dictionary = game.get("rail_train")
	inventory = game.get("inventory")
	if not _expect(bool(train.get("exists", false)) and str(train.get("phase", "")) == "loading" and int(inventory.get("steel_plate", -1)) == 0 and int(inventory.get("circuit", -1)) == 0 and int(inventory.get("bronze_bar", -1)) == 0, "A valid route should install the locomotive and charge its materials once."):
		return false
	game.call("_remove_building", Vector2i(22, 20))
	if not _expect(str((game.get("buildings") as Dictionary)[Vector2i(22, 20)].get("kind", "")) == "rail_track", "Removing a track used by an installed train should leave its route intact."):
		return false
	game.call("_advance_factory", 0.66)
	for _item_index in range(7):
		game.call("_advance_rail_train", 0.66)
	game.call("_advance_rail_train", 0.66)
	train = game.get("rail_train")
	buildings = game.get("buildings")
	if not _expect(str(train.get("phase", "")) == "waiting_fuel" and (train.get("cargo", []) as Array).size() == 8 and int(buildings[station_a].get("stored_items", {}).get("iron_plate", 0)) == 0 and int(buildings[station_a].get("stored_items", {}).get("copper_plate", 0)) == 2 and int(buildings[station_a].get("storage_output_next_item", -1)) == iron_plate_next_index and str(buildings[source_output_cell].get("cargo", "")) == "iron_plate", "The train and belt should share stock/cursor without loss, load up to eight filtered items, and leave other stock untouched."):
		return false
	var refuel_key := InputEventKey.new()
	refuel_key.pressed = true
	refuel_key.keycode = KEY_E
	game.call("_input", refuel_key)
	train = game.get("rail_train")
	inventory = game.get("inventory")
	if not _expect(str(train.get("phase", "")) == "moving" and int(train.get("fuel", 0)) == 2 and int(inventory.get("refined_fuel", -1)) == 0, "E near the train should use refined fuel for three units, spend one to resume and preserve the two-unit remainder."):
		return false
	game.call("_refuel_rail_train")
	game.call("_refuel_rail_train")
	train = game.get("rail_train")
	inventory = game.get("inventory")
	if not _expect(int(train.get("fuel", 0)) == 4 and int(inventory.get("carbon_ore", -1)) == 2, "Carbon should add one unit per use and the train reserve should stop at four."):
		return false
	game.set("current_layer", "cave")
	game.call("_advance_rail_train", 2.0)
	game.set("current_layer", "surface")
	train = game.get("rail_train")
	if not _expect(str(train.get("phase", "")) == "unloading" and int(train.get("fuel", 0)) == 4 and int(train.get("track_index", -1)) == 3, "The train should reach the second station after moving across the route, even while the player explores the cave."):
		return false
	game.call("_advance_rail_train", 0.66)
	game.call("_advance_rail_train", 0.66)
	game.call("_advance_rail_train", 0.66)
	train = game.get("rail_train")
	buildings = game.get("buildings")
	if not _expect((train.get("cargo", []) as Array).size() == 6 and int(buildings[station_b].get("stored_items", {}).get("iron_plate", 0)) == 20 and str(train.get("phase", "")) == "unloading", "A full destination should keep undelivered cargo on the train without exceeding depot capacity."):
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the rail train save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_payload.get("rail_train", {}).get("fuel", -1)) == 4 and (saved_payload.get("rail_train", {}).get("cargo", []) as Array).size() == 6, "Save v27 should persist the route, remaining cargo and fuel reservation."):
		return false
	game.set("rail_train", game.call("_default_rail_train_state"))
	game.set("buildings", {})
	game.call("_load_game")
	train = game.get("rail_train")
	buildings = game.get("buildings")
	if not _expect(bool(train.get("exists", false)) and str(train.get("phase", "")) == "unloading" and (train.get("cargo", []) as Array).size() == 6 and int(train.get("fuel", 0)) == 4 and buildings.has(Vector2i(24, 20)), "Loading v27 should restore the train, blocked delivery, cargo, track and fuel state."):
		return false
	destination = buildings[station_b]
	destination["stored_items"] = {"iron_plate": 12}
	buildings[station_b] = destination
	game.set("buildings", buildings)
	for _item_index in range(6):
		game.call("_advance_rail_train", 0.66)
	train = game.get("rail_train")
	buildings = game.get("buildings")
	if not _expect((train.get("cargo", []) as Array).is_empty() and str(train.get("phase", "")) == "moving" and int(train.get("target_index", -1)) == 0 and int(train.get("fuel", 0)) == 3 and int(buildings[station_b].get("stored_items", {}).get("iron_plate", 0)) == 18, "Freeing space should let the train finish delivery and spend one unit on its return trip."):
		return false
	source = buildings[station_a]
	source["stored_items"] = {"iron_plate": 3, "copper_plate": 2}
	buildings[station_a] = source
	game.set("buildings", buildings)
	game.call("_advance_rail_train", 2.0)
	train = game.get("rail_train")
	if not _expect(str(train.get("phase", "")) == "loading" and int(train.get("track_index", -1)) == 0, "An empty return trip should arrive ready to load the other depot."):
		return false
	for _item_index in range(3):
		game.call("_advance_rail_train", 0.66)
	train = game.get("rail_train")
	if not _expect((train.get("cargo", []) as Array).size() == 3 and int((game.get("buildings") as Dictionary)[station_a].get("stored_items", {}).get("iron_plate", 0)) == 0, "The train should pick up a new shipment on its return visit."):
		return false
	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 26
	legacy_payload.erase("rail_train")
	var legacy_buildings: Array = []
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary and str(row_variant.get("kind", "")) != "rail_track":
			legacy_buildings.append(row_variant)
	legacy_payload["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not create the v26 rail migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	train = game.get("rail_train")
	buildings = game.get("buildings")
	var has_legacy_track := false
	for building_variant in buildings.values():
		if str(building_variant.get("kind", "")) == "rail_track":
			has_legacy_track = true
			break
	if not _expect(not bool(train.get("exists", false)) and not has_legacy_track, "Loading a v26 save should start without the new track and locomotive state."):
		return false
	return true
