extends "res://tests/verify_module_20.gd"

func _verify_nichrome_alloy(game: Node) -> bool:
	var nickel_ore := str(game.call("_element_item_id", 28, "Ni"))
	var chromium_ore := str(game.call("_element_item_id", 24, "Cr"))
	var original_buildings: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var original_villagers: Dictionary = (game.get("villagers") as Dictionary).duplicate(true)
	var original_rail_train: Dictionary = (game.get("rail_train") as Dictionary).duplicate(true)
	var original_layer := str(game.get("current_layer"))
	var original_seed := int(game.get("world_seed"))
	var player: Node2D = game.get_node("Player")
	var original_player_position := player.position
	var smelter_cell := Vector2i(68, 70)
	var east := (game.get("DIRECTIONS") as Array).find(Vector2i(1, 0))
	var input_buffer := {nickel_ore: 2, chromium_ore: 2}
	var expected_inputs: Array = [nickel_ore, nickel_ore, chromium_ore, chromium_ore]
	if not _expect(str(game.call("_smelter_product", input_buffer, "automatic")) == "nichrome_bar" and (game.call("_smelter_input_ores", input_buffer, "nichrome_bar") as Array) == expected_inputs and str(game.call("_smelter_product", {nickel_ore: 1, chromium_ore: 1}, "nichrome_bar")).is_empty(), "Nichrome should use exactly two nickel ores and two chromium ores, and wait when either input is short."):
		return false
	var storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	var nichrome_storage: Dictionary = game.call("_normalize_storage_buffer", {"nichrome_bar": 1})
	var nichrome_choice: Dictionary = game.call("_storage_depot_output_choice", nichrome_storage, 0, "nichrome_bar")
	if not _expect(storage_kinds.has("nichrome_bar") and str(nichrome_choice.get("item", "")) == "nichrome_bar" and str(game.call("_item_name", "nichrome_bar")) == "barra de nicromo", "Nichrome should have a localized name and work with depot storage and filtered output."):
		return false
	var station_a := Vector2i(18, 18)
	var station_b := Vector2i(20, 18)
	var source_depot := _test_factory_building("storage_depot", east)
	source_depot["stored_items"] = {"nichrome_bar": 1}
	source_depot["storage_output_filter"] = "nichrome_bar"
	var destination_depot := _test_factory_building("storage_depot", east)
	game.set("buildings", {station_a: source_depot, station_b: destination_depot})
	game.set("rail_train", {"exists": true, "route": [station_a, Vector2i(19, 18), station_b], "station_a": station_a, "station_b": station_b, "track_index": 0, "target_index": 2, "travel_direction": 1, "travel_progress": 0.0, "phase": "loading", "timer": 0.0, "cargo": [], "fuel": 1})
	game.call("_advance_rail_train", 0.66)
	game.call("_advance_rail_train", 0.66)
	var alloy_train: Dictionary = game.get("rail_train")
	if not _expect(str(alloy_train.get("phase", "")) == "moving" and (alloy_train.get("cargo", []) as Array).has("nichrome_bar"), "The freight train should load nichrome from a filtered depot and depart with it."):
		return false
	game.call("_advance_rail_train", 2.0)
	game.call("_advance_rail_train", 0.66)
	alloy_train = game.get("rail_train")
	var delivered_depot: Dictionary = (game.get("buildings") as Dictionary)[station_b]
	if not _expect(int(delivered_depot.get("stored_items", {}).get("nichrome_bar", 0)) == 1 and (alloy_train.get("cargo", []) as Array).is_empty(), "The freight train should deliver the alloy to the destination depot."):
		return false
	game.set("market_side", "sell")
	var sell_offers: Array = game.call("_market_offers")
	game.set("market_side", "buy")
	var buy_offers: Array = game.call("_market_offers")
	var buy_found := false
	var sell_found := false
	for offer_variant in buy_offers:
		var offer: Dictionary = offer_variant
		if str(offer.get("item", "")) == "nichrome_bar" and int(offer.get("price", 0)) == 30:
			buy_found = true
	for offer_variant in sell_offers:
		var offer: Dictionary = offer_variant
		if str(offer.get("item", "")) == "nichrome_bar" and int(offer.get("price", 0)) == 20:
			sell_found = true
	if not _expect(buy_found and sell_found, "The market should support buying and selling the nichrome bar."):
		return false

	game.set("villagers", {})
	game.set("current_layer", "surface")
	var inventory: Dictionary = original_inventory.duplicate(true)
	inventory["nichrome_bar"] = 0
	game.set("inventory", inventory)
	var smelter := _test_factory_building("smelter", east)
	smelter["smelter_recipe_mode"] = "nichrome_bar"
	smelter["ore_buffer"] = {nickel_ore: 2, chromium_ore: 2, "iron_ore": 1}
	smelter["timer"] = 2.19
	var output_belt := _test_factory_building("belt", east)
	game.set("buildings", {smelter_cell: smelter, smelter_cell + Vector2i(1, 0): output_belt})
	game.call("_advance_factory", 0.02)
	var production_buildings: Dictionary = game.get("buildings")
	var production_buffer: Dictionary = production_buildings[smelter_cell].get("ore_buffer", {})
	var output_inventory: Dictionary = game.get("inventory")
	if not _expect(str(production_buildings[smelter_cell + Vector2i(1, 0)].get("cargo", "")) == "nichrome_bar" and int(production_buffer.get(nickel_ore, 0)) == 0 and int(production_buffer.get(chromium_ore, 0)) == 0 and int(production_buffer.get("iron_ore", 0)) == 1 and int(output_inventory.get("nichrome_bar", -1)) == 0, "The selected alloy recipe should route one bar to its belt while consuming only the four matching ores."):
		return false

	smelter = _test_factory_building("smelter", east)
	smelter["smelter_recipe_mode"] = "nichrome_bar"
	smelter["ore_buffer"] = {nickel_ore: 2, chromium_ore: 2}
	smelter["timer"] = 2.19
	output_belt = _test_factory_building("belt", east)
	output_belt["cargo"] = "iron_plate"
	game.set("buildings", {smelter_cell: smelter, smelter_cell + Vector2i(1, 0): output_belt})
	game.call("_advance_factory", 0.02)
	production_buildings = game.get("buildings")
	production_buffer = production_buildings[smelter_cell].get("ore_buffer", {})
	if not _expect(int(production_buffer.get(nickel_ore, 0)) == 2 and int(production_buffer.get(chromium_ore, 0)) == 2 and str(production_buildings[smelter_cell + Vector2i(1, 0)].get("cargo", "")) == "iron_plate", "A blocked output belt should keep both alloy inputs in the smelter buffer."):
		return false

	smelter = _test_factory_building("smelter", east)
	smelter["ore_buffer"] = {nickel_ore: 2, chromium_ore: 2}
	smelter["timer"] = 2.19
	game.set("buildings", {smelter_cell: smelter})
	var bars_before := int((game.get("inventory") as Dictionary).get("nichrome_bar", 0))
	game.call("_advance_factory", 0.02)
	production_buildings = game.get("buildings")
	production_buffer = production_buildings[smelter_cell].get("ore_buffer", {})
	if not _expect(int((game.get("inventory") as Dictionary).get("nichrome_bar", 0)) == bars_before + 1 and int(production_buffer.get(nickel_ore, 0)) == 0 and int(production_buffer.get(chromium_ore, 0)) == 0, "Automatic smelting should prioritize a complete nickel-chromium batch and produce one usable bar."):
		return false

	var save_inventory: Dictionary = original_inventory.duplicate(true)
	save_inventory["nichrome_bar"] = 3
	save_inventory["iron_plate"] = 7
	game.set("inventory", save_inventory)
	smelter = _test_factory_building("smelter", east)
	smelter["smelter_recipe_mode"] = "steel_plate"
	smelter["ore_buffer"] = {"iron_ore": 1}
	game.set("buildings", {smelter_cell: smelter})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the nichrome save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(current_payload.get("inventory", {}).get("nichrome_bar", -1)) == 3, "The alloy should persist in the current save."):
		return false
	var legacy_payload: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 31
	var legacy_inventory: Dictionary = (legacy_payload.get("inventory", {}) as Dictionary).duplicate(true)
	legacy_inventory.erase("nichrome_bar")
	legacy_inventory["iron_plate"] = 7
	legacy_payload["inventory"] = legacy_inventory
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write a v31 migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	var migrated_buildings: Dictionary = game.get("buildings")
	var migrated_inventory: Dictionary = game.get("inventory")
	if not _expect(int(migrated_inventory.get("nichrome_bar", -1)) == 0 and int(migrated_inventory.get("iron_plate", -1)) == 7 and str(migrated_buildings.get(smelter_cell, {}).get("smelter_recipe_mode", "")) == "steel_plate", "Loading v31 should initialize the new alloy item without changing old inventory or smelter recipes."):
		return false

	game.set("world_seed", original_seed)
	game.set("current_layer", original_layer)
	game.set("buildings", original_buildings)
	game.set("rail_train", original_rail_train)
	game.set("inventory", original_inventory)
	game.set("villagers", original_villagers)
	player.position = original_player_position
	return true


func _verify_bronze_locomotive(game: Node) -> bool:
	var player: Node2D = game.get("player") as Node2D
	var original_player_position := player.position
	var tin_ore := str(game.call("_element_item_id", 50, "Sn"))
	var original_buildings: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var original_train: Dictionary = (game.get("rail_train") as Dictionary).duplicate(true)
	var original_layer := str(game.get("current_layer"))
	var original_market_side := str(game.get("market_side"))
	var original_market_selection := int(game.get("market_selection"))
	var east := (game.get("DIRECTIONS") as Array).find(Vector2i(1, 0))
	if not _expect(east >= 0, "Bronze production should use the established east-facing direction."):
		return false
	if not _expect(str(game.call("_smelter_product", {"copper_ore": 2, tin_ore: 1}, "bronze_bar")) == "bronze_bar" and (game.call("_smelter_input_ores", {"copper_ore": 2, tin_ore: 1}, "bronze_bar") as Array) == ["copper_ore", "copper_ore", tin_ore] and str(game.call("_smelter_product", {"copper_ore": 1, tin_ore: 1}, "bronze_bar")).is_empty(), "Bronze should require exactly two copper ores and one tin ore, and wait for a full manual batch."):
		return false
	var storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	var bronze_stock: Dictionary = game.call("_normalize_storage_buffer", {"bronze_bar": 2})
	var bronze_filter: Dictionary = game.call("_storage_depot_output_choice", bronze_stock, 0, "bronze_bar")
	if not _expect(storage_kinds.has("bronze_bar") and int(bronze_stock.get("bronze_bar", 0)) == 2 and str(bronze_filter.get("item", "")) == "bronze_bar" and str(game.call("_item_name", "bronze_bar")) == "barra de bronze", "Bronze should have a localized name and work with storage and filtered output."):
		return false
	var buy_found := false
	var sell_found := false
	game.set("market_side", "buy")
	for offer_variant in game.call("_market_offers"):
		var offer: Dictionary = offer_variant
		if str(offer.get("item", "")) == "bronze_bar" and int(offer.get("price", 0)) == 24:
			buy_found = true
	game.set("market_side", "sell")
	var market_inventory: Dictionary = original_inventory.duplicate(true)
	market_inventory["bronze_bar"] = 1
	game.set("inventory", market_inventory)
	for offer_variant in game.call("_market_offers"):
		var offer: Dictionary = offer_variant
		if str(offer.get("item", "")) == "bronze_bar" and int(offer.get("price", 0)) == 16:
			sell_found = true
	if not _expect(buy_found and sell_found, "The market should buy and sell bronze bars."):
		return false

	game.set("current_layer", "surface")
	var smelter_cell := Vector2i(70, 70)
	var output_cell := smelter_cell + Vector2i(1, 0)
	var smelter := _test_factory_building("smelter", east)
	smelter["smelter_recipe_mode"] = "bronze_bar"
	smelter["ore_buffer"] = {"copper_ore": 2, tin_ore: 1, "iron_ore": 1}
	smelter["timer"] = 2.19
	var output_belt := _test_factory_building("belt", east)
	var inventory: Dictionary = original_inventory.duplicate(true)
	inventory["bronze_bar"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {smelter_cell: smelter, output_cell: output_belt})
	game.call("_advance_factory", 0.02)
	var buildings: Dictionary = game.get("buildings")
	var ore_buffer: Dictionary = buildings[smelter_cell].get("ore_buffer", {})
	if not _expect(str(buildings[output_cell].get("cargo", "")) == "bronze_bar" and int(ore_buffer.get("copper_ore", 0)) == 0 and int(ore_buffer.get(tin_ore, 0)) == 0 and int(ore_buffer.get("iron_ore", 0)) == 1 and int((game.get("inventory") as Dictionary).get("bronze_bar", -1)) == 0, "Manual bronze smelting should send one bar to the belt and consume only its copper and tin inputs."):
		return false

	smelter = _test_factory_building("smelter", east)
	smelter["smelter_recipe_mode"] = "bronze_bar"
	smelter["ore_buffer"] = {"copper_ore": 1, tin_ore: 1}
	smelter["timer"] = 1.7
	game.set("buildings", {smelter_cell: smelter})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	ore_buffer = buildings[smelter_cell].get("ore_buffer", {})
	if not _expect(int(ore_buffer.get("copper_ore", 0)) == 1 and int(ore_buffer.get(tin_ore, 0)) == 1 and is_zero_approx(float(buildings[smelter_cell].get("timer", -1.0))) and int((game.get("inventory") as Dictionary).get("bronze_bar", 0)) == 0, "An incomplete manual bronze batch should keep its ores and reset partial progress."):
		return false

	smelter = _test_factory_building("smelter", east)
	smelter["smelter_recipe_mode"] = "bronze_bar"
	smelter["ore_buffer"] = {"copper_ore": 2, tin_ore: 1}
	smelter["timer"] = 2.19
	output_belt = _test_factory_building("belt", east)
	output_belt["cargo"] = "iron_plate"
	game.set("buildings", {smelter_cell: smelter, output_cell: output_belt, output_cell + Vector2i(1, 0): _test_factory_building("belt", east)})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	ore_buffer = buildings[smelter_cell].get("ore_buffer", {})
	if not _expect(int(ore_buffer.get("copper_ore", 0)) == 2 and int(ore_buffer.get(tin_ore, 0)) == 1 and str(buildings[output_cell].get("cargo", "")) == "iron_plate", "A blocked output belt should preserve the full bronze batch."):
		return false

	smelter = _test_factory_building("smelter", east)
	smelter["ore_buffer"] = {"copper_ore": 2, tin_ore: 1}
	smelter["timer"] = 2.19
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["bronze_bar"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {smelter_cell: smelter})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int((game.get("inventory") as Dictionary).get("bronze_bar", 0)) == 1 and (buildings[smelter_cell].get("ore_buffer", {}) as Dictionary).is_empty(), "Automatic smelting should prioritize one complete bronze batch."):
		return false

	var station_a := Vector2i(18, 18)
	var station_b := Vector2i(20, 18)
	var source_depot := _test_factory_building("storage_depot", east)
	source_depot["stored_items"] = {"bronze_bar": 1}
	source_depot["storage_output_filter"] = "bronze_bar"
	var destination_depot := _test_factory_building("storage_depot", east)
	game.set("buildings", {station_a: source_depot, station_b: destination_depot})
	game.set("rail_train", {"exists": true, "route": [station_a, Vector2i(19, 18), station_b], "station_a": station_a, "station_b": station_b, "track_index": 0, "target_index": 2, "travel_direction": 1, "travel_progress": 0.0, "phase": "loading", "timer": 0.0, "cargo": [], "fuel": 1})
	game.call("_advance_rail_train", 0.66)
	game.call("_advance_rail_train", 0.66)
	var train: Dictionary = game.get("rail_train")
	if not _expect(str(train.get("phase", "")) == "moving" and (train.get("cargo", []) as Array).has("bronze_bar"), "The freight train should load filtered bronze from a depot."):
		return false
	game.call("_advance_rail_train", 2.0)
	game.call("_advance_rail_train", 0.66)
	buildings = game.get("buildings")
	if not _expect(int(buildings[station_b].get("stored_items", {}).get("bronze_bar", 0)) == 1, "The freight train should deliver bronze to the destination depot."):
		return false

	var save_cell := Vector2i(100, 70)
	var save_smelter := _test_factory_building("smelter", east)
	save_smelter["smelter_recipe_mode"] = "steel_plate"
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["bronze_bar"] = 3
	inventory["steel_plate"] = 7
	game.set("inventory", inventory)
	game.set("buildings", {save_cell: save_smelter})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the bronze save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(current_payload.get("inventory", {}).get("bronze_bar", -1)) == 3 and str(current_payload.get("buildings", [])[0].get("smelter_recipe_mode", "")) == "steel_plate", "The current save should preserve bronze stock and existing smelter mode."):
		return false
	game.call("_load_game")
	if not _expect(int((game.get("inventory") as Dictionary).get("bronze_bar", -1)) == 3 and str((game.get("buildings") as Dictionary)[save_cell].get("smelter_recipe_mode", "")) == "steel_plate", "Loading the current save should restore bronze stock and the smelter mode."):
		return false
	var legacy_payload: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 33
	var legacy_inventory: Dictionary = (legacy_payload.get("inventory", {}) as Dictionary).duplicate(true)
	legacy_inventory.erase("bronze_bar")
	legacy_inventory["iron_plate"] = 5
	legacy_payload["inventory"] = legacy_inventory
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v33 bronze migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	if not _expect(int((game.get("inventory") as Dictionary).get("bronze_bar", -1)) == 0 and int((game.get("inventory") as Dictionary).get("iron_plate", -1)) == 5, "Loading v33 should add zero bronze without changing existing inventory."):
		return false

	game.set("buildings", original_buildings)
	game.set("inventory", original_inventory)
	game.set("rail_train", original_train)
	game.set("current_layer", original_layer)
	game.set("market_side", original_market_side)
	game.set("market_selection", original_market_selection)
	player.position = original_player_position
	return true
