extends "res://tests/verify_module_19.gd"

func _verify_smelter_steel_alloy(game: Node) -> bool:
	var original_buildings: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	if not _expect(east >= 0, "The steel recipe should use the existing cardinal directions."):
		return false
	var storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	if not _expect(storage_kinds.find("steel_plate") == 17 and storage_kinds.size() >= 248 and str(storage_kinds[18]) == "silicon_ore" and str(storage_kinds[19]) == "silicon_wafer" and str(storage_kinds[20]) == "aluminum_ore" and str(storage_kinds[21]) == "aluminum_plate" and storage_kinds.has("element_003_li_ore") and storage_kinds.has("element_003_li_ingot"), "Periodic elements should append after the stable storage item indices and include raw and processed material IDs."):
		return false
	if not _expect(str(game.call("_smelter_product", {"iron_ore": 1, "carbon_ore": 1})) == "steel_plate", "Iron and carbon together should select steel before either single-ore recipe."):
		return false
	if not _expect(str(game.call("_item_name", "steel_plate")) == "chapa de aço", "Steel should have a clear localized item name."):
		return false

	var inventory: Dictionary = original_inventory.duplicate(true)
	inventory["steel_plate"] = 0
	inventory["iron_plate"] = 0
	inventory["copper_plate"] = 0
	game.set("inventory", inventory)
	var steel_cell := Vector2i(20, 20)
	var steel_output_cell := Vector2i(21, 20)
	var steel_smelter := _test_factory_building("smelter", east)
	steel_smelter["ore_buffer"] = {"iron_ore": 2, "carbon_ore": 1}
	steel_smelter["timer"] = 2.19
	var steel_output := _test_factory_building("belt", east)
	game.set("buildings", {steel_cell: steel_smelter, steel_output_cell: steel_output})
	game.call("_advance_factory", 0.02)
	var buildings: Dictionary = game.get("buildings")
	if not _expect(str(buildings[steel_output_cell].get("cargo", "")) == "steel_plate" and int(buildings[steel_cell].get("ore_buffer", {}).get("iron_ore", 0)) == 1 and int(buildings[steel_cell].get("ore_buffer", {}).get("carbon_ore", 0)) == 0, "A steel cycle should use exactly one iron and one carbon while retaining unmatched iron."):
		return false

	var blocked_cell := Vector2i(30, 20)
	var blocked_output_cell := Vector2i(31, 20)
	var blocked_downstream_cell := Vector2i(32, 20)
	var blocked_smelter := _test_factory_building("smelter", east)
	blocked_smelter["ore_buffer"] = {"iron_ore": 1, "carbon_ore": 1}
	blocked_smelter["timer"] = 2.2
	var occupied_output := _test_factory_building("belt", east)
	occupied_output["cargo"] = "circuit"
	var blocked_downstream := _test_factory_building("belt", east)
	game.set("buildings", {blocked_cell: blocked_smelter, blocked_output_cell: occupied_output, blocked_downstream_cell: blocked_downstream})
	var blocked_status := str(game.call("_factory_status"))
	if not _expect(blocked_status == "Fundidora (Automático) aguardando espaço para chapa de aço na esteira.", "The factory status should identify a blocked steel output, got: %s" % blocked_status):
		return false
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_cell].get("ore_buffer", {}).get("iron_ore", 0)) == 1 and int(buildings[blocked_cell].get("ore_buffer", {}).get("carbon_ore", 0)) == 1 and str(buildings[blocked_output_cell].get("cargo", "")) == "circuit", "A blocked output should hold both steel inputs without consuming either one."):
		return false
	occupied_output = buildings[blocked_output_cell]
	occupied_output["cargo"] = ""
	occupied_output["timer"] = 0.0
	buildings[blocked_output_cell] = occupied_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_output_cell].get("cargo", "")) == "steel_plate" and _ore_buffer_count_for_test(buildings[blocked_cell].get("ore_buffer", {})) == 0, "A cleared output should resume the held steel recipe exactly once."):
		return false

	var iron_cell := Vector2i(40, 20)
	var carbon_cell := Vector2i(40, 22)
	var iron_smelter := _test_factory_building("smelter", east)
	iron_smelter["ore_buffer"] = {"iron_ore": 1}
	iron_smelter["timer"] = 2.19
	var carbon_smelter := _test_factory_building("smelter", east)
	carbon_smelter["ore_buffer"] = {"carbon_ore": 1}
	carbon_smelter["timer"] = 2.19
	game.set("buildings", {iron_cell: iron_smelter, carbon_cell: carbon_smelter})
	game.call("_advance_factory", 0.02)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("iron_plate", 0)) == 1 and int(inventory.get("copper_plate", 0)) == 1 and int(inventory.get("steel_plate", 0)) == 0, "Single-ore feeds should retain the existing iron and copper plate recipes."):
		return false

	var save_inventory: Dictionary = (inventory as Dictionary).duplicate(true)
	save_inventory["steel_plate"] = 2
	var save_belt_cell := Vector2i(70, 20)
	var save_smelter_cell := Vector2i(70, 22)
	var save_depot_cell := Vector2i(70, 24)
	var save_belt := _test_factory_building("belt", east)
	save_belt["cargo"] = "steel_plate"
	save_belt["timer"] = 0.2
	var save_smelter := _test_factory_building("smelter", east)
	save_smelter["ore_buffer"] = {"iron_ore": 1, "carbon_ore": 1}
	save_smelter["smelter_recipe_mode"] = "steel_plate"
	save_smelter["timer"] = 1.4
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"refined_fuel": 1}
	save_depot["storage_output_next_item"] = 16
	game.set("inventory", save_inventory)
	game.set("buildings", {save_belt_cell: save_belt, save_smelter_cell: save_smelter, save_depot_cell: save_depot})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 steel save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_belt_row: Dictionary = {}
	var saved_smelter_row: Dictionary = {}
	var saved_depot_row: Dictionary = {}
	if saved_payload is Dictionary and saved_payload.get("buildings", []) is Array:
		for row_variant in saved_payload["buildings"]:
			if not row_variant is Dictionary:
				continue
			var row: Dictionary = row_variant
			if int(row.get("x", -1)) == save_belt_cell.x and int(row.get("y", -1)) == save_belt_cell.y:
				saved_belt_row = row
			elif int(row.get("x", -1)) == save_smelter_cell.x and int(row.get("y", -1)) == save_smelter_cell.y:
				saved_smelter_row = row
			elif int(row.get("x", -1)) == save_depot_cell.x and int(row.get("y", -1)) == save_depot_cell.y:
				saved_depot_row = row
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_payload.get("inventory", {}).get("steel_plate", 0)) == 2 and str(saved_belt_row.get("cargo", "")) == "steel_plate" and str(saved_smelter_row.get("smelter_recipe_mode", "")) == "steel_plate" and int(saved_depot_row.get("storage_output_next_item", -1)) == 16, "Save v26 should preserve the smelter mode, steel inventory, belt cargo and existing storage cursor positions."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("steel_plate", 0)) == 2 and str(buildings[save_belt_cell].get("cargo", "")) == "steel_plate" and str(buildings[save_smelter_cell].get("smelter_recipe_mode", "")) == "steel_plate" and int(buildings[save_smelter_cell].get("ore_buffer", {}).get("iron_ore", 0)) == 1 and int(buildings[save_smelter_cell].get("ore_buffer", {}).get("carbon_ore", 0)) == 1 and int(buildings[save_depot_cell].get("storage_output_next_item", -1)) == 16, "Loading v26 should restore the selected smelter mode, steel and pending inputs, and the previous depot cursor."):
		return false

	var invalid_mode_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	for row_variant in invalid_mode_payload.get("buildings", []):
		if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_smelter_cell.x and int(row_variant.get("y", -1)) == save_smelter_cell.y:
			row_variant["smelter_recipe_mode"] = "unrecognized_recipe"
	var invalid_mode_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(invalid_mode_file != null, "Could not write the invalid smelter mode fixture."):
		return false
	invalid_mode_file.store_string(JSON.stringify(invalid_mode_payload))
	invalid_mode_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_smelter_cell].get("smelter_recipe_mode", "")) == "automatic", "An unknown recipe mode should load as automatic."):
		return false

	var legacy_v25: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v25["save_version"] = 25
	for row_variant in legacy_v25.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("smelter_recipe_mode")
	var legacy_v25_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_v25_file != null, "Could not write the v25 save migration fixture."):
		return false
	legacy_v25_file.store_string(JSON.stringify(legacy_v25))
	legacy_v25_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[save_smelter_cell].get("smelter_recipe_mode", "")) == "automatic" and int(inventory.get("steel_plate", -1)) == 2 and int(buildings[save_depot_cell].get("storage_output_next_item", -1)) == 16, "Loading v25 should default smelters to automatic while preserving steel and depot state."):
		return false

	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 24
	var legacy_inventory: Dictionary = (legacy_payload.get("inventory", {}) as Dictionary).duplicate(true)
	legacy_inventory.erase("steel_plate")
	legacy_inventory["iron_plate"] = 7
	legacy_payload["inventory"] = legacy_inventory
	var legacy_buildings: Array = []
	for row_variant in legacy_payload.get("buildings", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		if str(row.get("cargo", "")) != "steel_plate":
			legacy_buildings.append(row)
	legacy_payload["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v24 save migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(int(inventory.get("steel_plate", -1)) == 0 and int(inventory.get("iron_plate", -1)) == 7 and int(buildings[save_depot_cell].get("storage_output_next_item", -1)) == 16, "Loading v24 should default steel to zero and preserve old inventory and depot cursor data."):
		return false

	game.set("buildings", original_buildings)
	game.set("inventory", original_inventory)
	return true


func _ore_buffer_count_for_test(ore_buffer: Dictionary) -> int:
	var total := 0
	for ore_kind in ore_buffer:
		total += int(ore_buffer[ore_kind])
	return total


func _verify_smelter_recipe_modes(game: Node) -> bool:
	var badge_cases: Array = [["automatic", "AUTO"], ["copper_plate", "Cu"], ["iron_plate", "Fe"], ["steel_plate", "AÇO"], ["silicon_wafer", "Si"], ["aluminum_plate", "Al"], ["nichrome_bar", "NiCr"], ["bronze_bar", "BR"], ["spectrum_analysis", "SPEC"], ["periodic_refining", "PER"]]
	for badge_case in badge_cases:
		if not _expect(str(game.call("_smelter_recipe_badge_text", str(badge_case[0]))) == str(badge_case[1]), "Each smelter mode should have its explicit short map label."):
			return false
	if not _expect(str(game.call("_smelter_recipe_badge_text", "unknown")) == "AUTO", "An invalid smelter mode should display the automatic badge."):
		return false
	var badge_tile := Rect2(Vector2.ZERO, Vector2(TILE_SIZE, TILE_SIZE))
	var badge_center := badge_tile.position + badge_tile.size * 0.5
	for direction_variant in game.get("DIRECTIONS"):
		var output_direction: Vector2i = direction_variant
		var badge_rect: Rect2 = game.call("_smelter_recipe_badge_rect", badge_tile, output_direction)
		var arrow_end := badge_center + Vector2(output_direction) * 12.0
		var arrow_bounds := Rect2(Vector2(minf(badge_center.x, arrow_end.x) - 1.0, minf(badge_center.y, arrow_end.y) - 1.0), Vector2(absf(arrow_end.x - badge_center.x) + 2.0, absf(arrow_end.y - badge_center.y) + 2.0))
		if not _expect(badge_tile.encloses(badge_rect) and not badge_rect.has_point(badge_center) and not badge_rect.intersects(arrow_bounds), "The smelter badge should stay within the tile and clear the machine center and output arrow in every direction."):
			return false
	var original_buildings: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var original_villagers: Dictionary = (game.get("villagers") as Dictionary).duplicate(true)
	var original_vehicle_state: Variant = game.get("vehicle_state")
	var original_layer := str(game.get("current_layer"))
	var player: Node2D = game.get_node("Player")
	var original_player_position := player.position
	var east := (game.get("DIRECTIONS") as Array).find(Vector2i(1, 0))
	var near_cell := Vector2i(60, 60)
	var other_cell := Vector2i(61, 60)
	var near_smelter := _test_factory_building("smelter", east)
	near_smelter["timer"] = 1.7
	var other_smelter := _test_factory_building("smelter", east)
	game.set("current_layer", "surface")
	game.set("villagers", {})
	var distant_vehicle: Dictionary = (original_vehicle_state as Dictionary).duplicate(true)
	distant_vehicle["position"] = Vector2(-10000.0, -10000.0)
	distant_vehicle["mounted"] = false
	game.set("vehicle_state", distant_vehicle)
	game.set("buildings", {near_cell: near_smelter, other_cell: other_smelter})
	player.position = _cell_center(near_cell)
	for expected_mode in ["copper_plate", "iron_plate", "steel_plate", "silicon_wafer", "aluminum_plate", "nichrome_bar", "bronze_bar", "spectrum_analysis", "periodic_refining", "automatic"]:
		var interact_key := InputEventKey.new()
		interact_key.pressed = true
		interact_key.keycode = KEY_E
		game.call("_input", interact_key)
		var interaction_buildings: Dictionary = game.get("buildings")
		if not _expect(str(interaction_buildings[near_cell].get("smelter_recipe_mode", "")) == expected_mode and str(interaction_buildings[other_cell].get("smelter_recipe_mode", "")) == "automatic" and is_zero_approx(float(interaction_buildings[near_cell].get("timer", -1.0))), "E should cycle only the nearest smelter through each recipe and reset its partial cycle."):
			return false
		var expected_message := "Fundidora agora em modo %s." % str(game.call("_smelter_recipe_mode_name", expected_mode))
		if not _expect(str(game.get("status_message")) == expected_message, "The interaction should confirm the selected smelter recipe."):
			return false
	game.call("_refresh_hud")
	var hud_label: Label = game.get("hud_label")
	if not _expect(hud_label != null and hud_label.text.contains("E perto da fundidora: AUTO → Cu → Fe → AÇO → Si → Al → NiCr → BR → SPEC → PER") and hud_label.text.contains("placa Al"), "The surface HUD should explain all smelter recipes and show processed stock."):
		return false

	var recipe_cell := Vector2i(50, 50)
	var recipe_smelter := _test_factory_building("smelter", east)
	var recipe_inventory: Dictionary = original_inventory.duplicate(true)
	recipe_inventory["copper_plate"] = 0
	recipe_inventory["iron_plate"] = 0
	recipe_inventory["steel_plate"] = 0
	recipe_inventory["silicon_wafer"] = 0
	recipe_inventory["aluminum_ore"] = 0
	recipe_inventory["aluminum_plate"] = 0
	game.set("inventory", recipe_inventory)
	if not _expect(str(game.call("_smelter_product", {"aluminum_ore": 1})) == "aluminum_plate" and str(game.call("_item_name", "aluminum_ore")) == "minério de alumínio" and str(game.call("_item_name", "aluminum_plate")) == "placa de alumínio", "Aluminum should have a direct automatic recipe and localized resource names."):
		return false
	recipe_smelter["smelter_recipe_mode"] = "copper_plate"
	recipe_smelter["ore_buffer"] = {"copper_ore": 1, "iron_ore": 2, "carbon_ore": 1}
	recipe_smelter["timer"] = 2.19
	game.set("buildings", {recipe_cell: recipe_smelter})
	game.call("_advance_factory", 0.02)
	var recipe_buildings: Dictionary = game.get("buildings")
	var recipe_buffer: Dictionary = recipe_buildings[recipe_cell].get("ore_buffer", {})
	recipe_inventory = game.get("inventory")
	if not _expect(int(recipe_inventory.get("copper_plate", 0)) == 1 and int(recipe_buffer.get("copper_ore", 0)) == 0 and int(recipe_buffer.get("iron_ore", 0)) == 2 and int(recipe_buffer.get("carbon_ore", 0)) == 1, "Copper mode should consume only copper and leave unrelated ores in the buffer."):
		return false

	recipe_smelter = _test_factory_building("smelter", east)
	recipe_smelter["smelter_recipe_mode"] = "iron_plate"
	recipe_smelter["ore_buffer"] = {"copper_ore": 1, "iron_ore": 1, "carbon_ore": 1}
	recipe_smelter["timer"] = 2.19
	game.set("buildings", {recipe_cell: recipe_smelter})
	game.call("_advance_factory", 0.02)
	recipe_buildings = game.get("buildings")
	recipe_buffer = recipe_buildings[recipe_cell].get("ore_buffer", {})
	recipe_inventory = game.get("inventory")
	if not _expect(int(recipe_inventory.get("iron_plate", 0)) == 1 and int(recipe_buffer.get("iron_ore", 0)) == 0 and int(recipe_buffer.get("copper_ore", 0)) == 1 and int(recipe_buffer.get("carbon_ore", 0)) == 1, "Iron mode should consume iron only, even when copper and carbon are also buffered."):
		return false

	recipe_smelter = _test_factory_building("smelter", east)
	recipe_smelter["smelter_recipe_mode"] = "silicon_wafer"
	recipe_smelter["ore_buffer"] = {"silicon_ore": 1, "iron_ore": 1, "carbon_ore": 1}
	recipe_smelter["timer"] = 2.19
	game.set("buildings", {recipe_cell: recipe_smelter})
	game.call("_advance_factory", 0.02)
	recipe_buildings = game.get("buildings")
	recipe_buffer = recipe_buildings[recipe_cell].get("ore_buffer", {})
	recipe_inventory = game.get("inventory")
	if not _expect(int(recipe_inventory.get("silicon_wafer", 0)) == 1 and int(recipe_buffer.get("silicon_ore", 0)) == 0 and int(recipe_buffer.get("iron_ore", 0)) == 1 and int(recipe_buffer.get("carbon_ore", 0)) == 1, "The silicon recipe should turn one silicon ore into a wafer and leave unrelated ores buffered."):
		return false

	recipe_smelter = _test_factory_building("smelter", east)
	recipe_smelter["smelter_recipe_mode"] = "aluminum_plate"
	recipe_smelter["ore_buffer"] = {"aluminum_ore": 1, "iron_ore": 1}
	recipe_smelter["timer"] = 2.19
	var aluminum_output_belt := _test_factory_building("belt", east)
	game.set("buildings", {recipe_cell: recipe_smelter, recipe_cell + Vector2i(1, 0): aluminum_output_belt})
	game.call("_advance_factory", 0.02)
	recipe_buildings = game.get("buildings")
	recipe_buffer = recipe_buildings[recipe_cell].get("ore_buffer", {})
	if not _expect(str(recipe_buildings[recipe_cell + Vector2i(1, 0)].get("cargo", "")) == "aluminum_plate" and int(recipe_buffer.get("aluminum_ore", 0)) == 0 and int(recipe_buffer.get("iron_ore", 0)) == 1, "The aluminum mode should process exactly its matching ore and deliver the plate to an output belt."):
		return false
	var aluminum_storage: Dictionary = game.call("_normalize_storage_buffer", {"aluminum_ore": 2, "aluminum_plate": 1})
	var aluminum_filter: Dictionary = game.call("_storage_depot_output_choice", aluminum_storage, 0, "aluminum_plate")
	var aluminum_storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	if not _expect(aluminum_storage_kinds.has("aluminum_ore") and aluminum_storage_kinds.has("aluminum_plate") and int(aluminum_storage.get("aluminum_ore", 0)) == 2 and str(aluminum_filter.get("item", "")) == "aluminum_plate", "Aluminum ore and plates should be recognized in depot stock and output filtering."):
		return false

	recipe_smelter = _test_factory_building("smelter", east)
	recipe_smelter["smelter_recipe_mode"] = "silicon_wafer"
	recipe_smelter["ore_buffer"] = {"silicon_ore": 1}
	recipe_smelter["timer"] = 2.19
	var wafer_belt := _test_factory_building("belt", east)
	game.set("buildings", {recipe_cell: recipe_smelter, recipe_cell + Vector2i(1, 0): wafer_belt})
	game.call("_advance_factory", 0.02)
	recipe_buildings = game.get("buildings")
	if not _expect(str(recipe_buildings[recipe_cell + Vector2i(1, 0)].get("cargo", "")) == "silicon_wafer" and int(recipe_buildings[recipe_cell].get("ore_buffer", {}).get("silicon_ore", 0)) == 0, "A smelter should send its silicon wafer to an empty output belt without duplicating it in inventory."):
		return false
	var wafer_storage: Dictionary = game.call("_normalize_storage_buffer", {"silicon_ore": 2, "silicon_wafer": 1})
	var wafer_filter: Dictionary = game.call("_storage_depot_output_choice", wafer_storage, 0, "silicon_wafer")
	var storage_item_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	if not _expect(storage_item_kinds.has("silicon_ore") and storage_item_kinds.has("silicon_wafer") and int(wafer_storage.get("silicon_ore", 0)) == 2 and str(wafer_filter.get("item", "")) == "silicon_wafer", "Silicon ore and wafers should be recognized by depot stock, filtering, and logistics item lists."):
		return false

	recipe_smelter = _test_factory_building("smelter", east)
	recipe_smelter["smelter_recipe_mode"] = "steel_plate"
	recipe_smelter["ore_buffer"] = {"iron_ore": 1, "copper_ore": 4}
	recipe_smelter["timer"] = 1.7
	game.set("buildings", {recipe_cell: recipe_smelter})
	game.call("_advance_factory", 0.02)
	recipe_buildings = game.get("buildings")
	recipe_buffer = recipe_buildings[recipe_cell].get("ore_buffer", {})
	if not _expect(int(recipe_buffer.get("iron_ore", 0)) == 1 and int(recipe_buffer.get("copper_ore", 0)) == 4 and is_zero_approx(float(recipe_buildings[recipe_cell].get("timer", -1.0))) and str(game.call("_factory_status")).contains("Fundidora (Aço) aguardando minérios compatíveis"), "Steel mode should wait for carbon without falling back, consuming ores or keeping a partial cycle."):
		return false

	recipe_smelter = _test_factory_building("smelter", east)
	recipe_smelter["smelter_recipe_mode"] = "copper_plate"
	recipe_smelter["ore_buffer"] = {"carbon_ore": 1, "iron_ore": 1}
	recipe_smelter["timer"] = 2.19
	game.set("buildings", {recipe_cell: recipe_smelter})
	game.call("_advance_factory", 0.02)
	recipe_buildings = game.get("buildings")
	recipe_buffer = recipe_buildings[recipe_cell].get("ore_buffer", {})
	recipe_inventory = game.get("inventory")
	if not _expect(int(recipe_inventory.get("copper_plate", 0)) == 2 and int(recipe_buffer.get("carbon_ore", 0)) == 0 and int(recipe_buffer.get("iron_ore", 0)) == 1, "Copper mode should accept carbon as its equivalent input without consuming iron."):
		return false

	game.set("buildings", original_buildings)
	game.set("inventory", original_inventory)
	game.set("villagers", original_villagers)
	game.set("vehicle_state", original_vehicle_state)
	game.set("current_layer", original_layer)
	player.position = original_player_position
	return true
