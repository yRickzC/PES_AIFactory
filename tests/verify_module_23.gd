extends "res://tests/verify_module_22.gd"

func _verify_silicon_save_migration(game: Node) -> bool:
	game.set("world_seed", 93841)
	game.call("_generate_world")
	var generated_resources: Dictionary = game.get("resources")
	var generated_silicon_cells: Array[Vector2i] = []
	var generated_aluminum_cells: Array[Vector2i] = []
	for cell_variant in generated_resources:
		var cell: Vector2i = cell_variant
		var resource_kind := str(generated_resources[cell].get("kind", ""))
		if resource_kind == "silicon_ore":
			generated_silicon_cells.append(cell)
		elif resource_kind == "aluminum_ore":
			generated_aluminum_cells.append(cell)
	if not _expect(not generated_silicon_cells.is_empty() and not generated_aluminum_cells.is_empty(), "The migration fixture needs generated silicon and aluminum deposits."):
		return false
	var game_inventory: Dictionary = game.get("inventory")
	game_inventory["silicon_wafer"] = 3
	game.set("inventory", game_inventory)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the silicon and aluminum v31 save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The element save should use schema v31."):
		return false
	var saved_silicon_count := 0
	for row_variant in current_payload.get("resources", []):
		if row_variant is Dictionary and str(row_variant.get("kind", "")) == "silicon_ore":
			saved_silicon_count += 1
	if not _expect(saved_silicon_count == generated_silicon_cells.size() and int(current_payload.get("inventory", {}).get("silicon_wafer", 0)) == 3, "A v31 save should persist generated silicon deposits and wafer inventory."):
		return false
	var legacy_v28: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_v28["save_version"] = 28
	var occupied_cell: Vector2i = generated_silicon_cells[0]
	var legacy_resources: Array = []
	var existing_copper_cell := Vector2i(-1, -1)
	for row_variant in legacy_v28.get("resources", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var resource_kind := str(row.get("kind", ""))
		if resource_kind == "silicon_ore" or resource_kind == "aluminum_ore":
			continue
		if resource_kind == "copper_ore" and existing_copper_cell.x < 0:
			existing_copper_cell = Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
			row["remaining"] = 7
		legacy_resources.append(row)
	legacy_v28["resources"] = legacy_resources
	var legacy_inventory: Dictionary = (legacy_v28.get("inventory", {}) as Dictionary).duplicate(true)
	legacy_inventory.erase("silicon_ore")
	legacy_inventory.erase("silicon_wafer")
	legacy_inventory.erase("aluminum_ore")
	legacy_inventory.erase("aluminum_plate")
	legacy_v28["inventory"] = legacy_inventory
	var legacy_buildings: Array = (legacy_v28.get("buildings", []) as Array).duplicate(true)
	legacy_buildings.append({"x": occupied_cell.x, "y": occupied_cell.y, "kind": "storage_depot", "direction": 0, "cargo": "", "stored_items": {}, "ore_buffer": {}})
	legacy_v28["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v28 silicon migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v28))
	legacy_file.close()
	game.call("_load_game")
	var migrated_resources: Dictionary = game.get("resources")
	var migrated_buildings: Dictionary = game.get("buildings")
	var migrated_inventory: Dictionary = game.get("inventory")
	var migrated_silicon_count := 0
	var migrated_aluminum_count := 0
	for cell_variant in migrated_resources:
		var resource_kind := str(migrated_resources[cell_variant].get("kind", ""))
		if resource_kind == "silicon_ore":
			migrated_silicon_count += 1
		elif resource_kind == "aluminum_ore":
			migrated_aluminum_count += 1
	if not _expect(migrated_silicon_count > 0 and migrated_aluminum_count > 0 and not migrated_resources.has(occupied_cell) and migrated_buildings.has(occupied_cell) and existing_copper_cell.x >= 0 and int(migrated_resources.get(existing_copper_cell, {}).get("remaining", -1)) == 7 and int(migrated_inventory.get("silicon_ore", -1)) == 0 and int(migrated_inventory.get("silicon_wafer", -1)) == 0 and int(migrated_inventory.get("aluminum_ore", -1)) == 0 and int(migrated_inventory.get("aluminum_plate", -1)) == 0, "A v28 save should add missing silicon and aluminum only to free cells while preserving a placed building, changed copper deposit and empty inventories."):
		return false
	return true


func _verify_aluminum_save_migration(game: Node) -> bool:
	game.set("world_seed", 93842)
	game.call("_generate_world")
	var generated_resources: Dictionary = game.get("resources")
	var generated_aluminum_cells: Array[Vector2i] = []
	var deposit_cell := Vector2i(-1, -1)
	for cell_variant in generated_resources:
		var cell: Vector2i = cell_variant
		if str(generated_resources[cell].get("kind", "")) == "aluminum_ore":
			generated_aluminum_cells.append(cell)
			deposit_cell = cell if deposit_cell.x < 0 else deposit_cell
	if not _expect(not generated_aluminum_cells.is_empty(), "The v29 migration fixture needs generated aluminum deposits."):
		return false
	var before_mining := int(generated_resources[deposit_cell].get("remaining", 0))
	var inventory: Dictionary = game.get("inventory")
	var ore_before := int(inventory.get("aluminum_ore", 0))
	game.set("current_layer", "surface")
	if not _expect(bool(game.call("_mine_cell", deposit_cell)) and int((game.get("resources") as Dictionary)[deposit_cell].get("remaining", 0)) == before_mining - 1 and int((game.get("inventory") as Dictionary).get("aluminum_ore", 0)) == ore_before + 1, "Aluminum should be manually mineable from its generated deposit."):
		return false
	var east := (game.get("DIRECTIONS") as Array).find(Vector2i(1, 0))
	var drill := _test_factory_building("drill", east)
	var output_belt := _test_factory_building("belt", east)
	var output_cell := deposit_cell + Vector2i(1, 0)
	game.set("buildings", {deposit_cell: drill, output_cell: output_belt})
	game.call("_advance_factory", 1.7)
	var drilled_buildings: Dictionary = game.get("buildings")
	if not _expect(str(drilled_buildings[output_cell].get("cargo", "")) == "aluminum_ore" and int((game.get("resources") as Dictionary)[deposit_cell].get("remaining", 0)) == before_mining - 2, "An ordinary surface drill should extract aluminum to a belt."):
		return false
	var game_inventory: Dictionary = game.get("inventory")
	game_inventory["aluminum_plate"] = 3
	game.set("inventory", game_inventory)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the aluminum v31 save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_aluminum_count := 0
	if current_payload is Dictionary:
		for row_variant in current_payload.get("resources", []):
			if row_variant is Dictionary and str(row_variant.get("kind", "")) == "aluminum_ore":
				saved_aluminum_count += 1
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and not current_payload.has("cave_resource_pillars") and saved_aluminum_count == generated_aluminum_cells.size() and int(current_payload.get("inventory", {}).get("aluminum_plate", 0)) == 3, "A v31 save should persist aluminum deposits and stock without serializing derived cave links."):
		return false
	var expected_deposit_id := str(generated_resources[deposit_cell].get("deposit_id", ""))
	game.call("_load_game")
	var loaded_resources: Dictionary = game.get("resources")
	var loaded_pillars: Dictionary = game.get("cave_resource_pillars")
	var loaded_pillar: Dictionary = loaded_pillars.get(deposit_cell, {})
	if not _expect(str(loaded_pillar.get("deposit_id", "")) == expected_deposit_id and loaded_pillar.get("surface_cell", Vector2i(-1, -1)) == deposit_cell and int(loaded_resources.get(deposit_cell, {}).get("remaining", -1)) == before_mining - 2 and int((game.get("inventory") as Dictionary).get("aluminum_plate", -1)) == 3, "Loading v31 should rebuild the derived pillar link and retain the shared deposit amount and inventory."):
		return false
	var legacy_v29: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_v29["save_version"] = 29
	var occupied_cell: Vector2i = generated_aluminum_cells[0]
	var legacy_resources: Array = []
	var existing_copper_cell := Vector2i(-1, -1)
	for row_variant in legacy_v29.get("resources", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		if str(row.get("kind", "")) == "aluminum_ore":
			continue
		if str(row.get("kind", "")) == "copper_ore" and existing_copper_cell.x < 0:
			existing_copper_cell = Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
			row["remaining"] = 7
		legacy_resources.append(row)
	legacy_v29["resources"] = legacy_resources
	var legacy_inventory: Dictionary = (legacy_v29.get("inventory", {}) as Dictionary).duplicate(true)
	legacy_inventory.erase("aluminum_ore")
	legacy_inventory.erase("aluminum_plate")
	legacy_v29["inventory"] = legacy_inventory
	var legacy_buildings: Array = (legacy_v29.get("buildings", []) as Array).duplicate(true)
	legacy_buildings.append({"x": occupied_cell.x, "y": occupied_cell.y, "kind": "storage_depot", "direction": 0, "cargo": "", "stored_items": {}, "ore_buffer": {}})
	legacy_v29["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v29 aluminum migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v29))
	legacy_file.close()
	game.call("_load_game")
	var migrated_resources: Dictionary = game.get("resources")
	var migrated_buildings: Dictionary = game.get("buildings")
	var migrated_inventory: Dictionary = game.get("inventory")
	var migrated_pillars: Dictionary = game.get("cave_resource_pillars")
	var migrated_aluminum_count := 0
	var migrated_pillar_link_found := false
	for cell_variant in migrated_resources:
		var cell: Vector2i = cell_variant
		var resource_kind := str(migrated_resources[cell].get("kind", ""))
		if resource_kind == "aluminum_ore":
			migrated_aluminum_count += 1
			var pillar: Dictionary = migrated_pillars.get(cell, {})
			if cell != occupied_cell and pillar.get("surface_cell", Vector2i(-1, -1)) == cell and str(pillar.get("deposit_id", "")) == str(migrated_resources[cell].get("deposit_id", "")):
				migrated_pillar_link_found = true
	if not _expect(migrated_aluminum_count > 0 and migrated_pillar_link_found and not migrated_resources.has(occupied_cell) and migrated_buildings.has(occupied_cell) and existing_copper_cell.x >= 0 and int(migrated_resources.get(existing_copper_cell, {}).get("remaining", -1)) == 7 and int(migrated_inventory.get("aluminum_ore", -1)) == 0 and int(migrated_inventory.get("aluminum_plate", -1)) == 0, "A v29 load should rebuild cave links for free aluminum deposits while preserving a building, changed copper deposit and empty aluminum inventory."):
		return false
	return true


func _verify_periodic_catalog(game: Node) -> bool:
	game.set("world_seed", 88040)
	game.call("_generate_world")
	var elements: Array = game.get("periodic_elements")
	if not _expect(elements.size() == 118, "The periodic catalog should contain all 118 elements."):
		return false
	var symbols: Dictionary = {}
	var item_ids: Dictionary = {}
	var product_ids: Dictionary = {}
	var inventory: Dictionary = game.get("inventory")
	var storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	var ore_kinds: Array = game.get("ORE_KINDS")
	for index in range(elements.size()):
		var element: Dictionary = elements[index]
		var atomic_number := int(element.get("z", 0))
		var symbol := str(element.get("symbol", ""))
		var catalog_item_id := str(element.get("item_id", ""))
		var product_id := str(element.get("product_id", ""))
		if not _expect(atomic_number == index + 1 and not symbol.is_empty() and not str(element.get("name", "")).is_empty() and ["mineral", "volatile", "radioactive", "anomaly"].has(str(element.get("source", ""))), "Element entries should have a complete, ordered identity and source class."):
			return false
		if not _expect(not symbols.has(symbol) and not item_ids.has(catalog_item_id) and ore_kinds.has(catalog_item_id) and storage_kinds.has(catalog_item_id) and storage_kinds.has(product_id) and inventory.has(catalog_item_id) and inventory.has(product_id), "Element symbols and raw item IDs should be unique and every raw/processed item should join mining, inventory and storage."):
			return false
		symbols[symbol] = true
		item_ids[catalog_item_id] = true
		product_ids[product_id] = true
	if not _expect(str(game.call("_element_item_id", 29, "Cu")) == "copper_ore" and str(game.call("_element_item_id", 26, "Fe")) == "iron_ore" and str(game.call("_element_product_id", 6, "C")) == "copper_plate", "The periodic catalog should retain existing copper, iron and carbon IDs and the carbon equivalence recipe."):
		return false
	var resources: Dictionary = game.get("resources")
	var biomes: Dictionary = game.get("biomes")
	var deposit_cells_by_item: Dictionary = {}
	for cell_variant in resources:
		var cell: Vector2i = cell_variant
		var resource_item_id := str(resources[cell].get("kind", ""))
		if resource_item_id.begins_with("element_"):
			deposit_cells_by_item[resource_item_id] = cell
	for element in elements:
		var expected_item_id := str(element.get("item_id", ""))
		if expected_item_id.begins_with("element_"):
			if not _expect(deposit_cells_by_item.has(expected_item_id), "Every new periodic element should have a generated deposit on the seeded world (%s)." % expected_item_id):
				return false
			var deposit_cell: Vector2i = deposit_cells_by_item[expected_item_id]
			var preferred_biome := str(game.call("_periodic_element_biome_affinity", element))
			if not _expect(str(biomes.get(deposit_cell, "")) == preferred_biome, "Element deposits should follow their source class or regional biome affinity."):
				return false
	var lithium_id := str(elements[2].get("item_id", ""))
	var lithium_product_id := str(elements[2].get("product_id", ""))
	if not _expect(str(game.call("_smelter_product", {lithium_id: 1}, "automatic")) == lithium_product_id and (game.call("_smelter_input_ores", {lithium_id: 1}, lithium_product_id) as Array) == [lithium_id], "A new element should have an automatic smelting product and consume its matching ore."):
		return false
	var smelter_cell := Vector2i(72, 72)
	var smelter := _test_factory_building("smelter")
	smelter["ore_buffer"] = {lithium_id: 1}
	smelter["timer"] = 2.19
	game.set("buildings", {smelter_cell: smelter})
	var lithium_product_before := int(inventory.get(lithium_product_id, 0))
	game.call("_advance_factory", 0.02)
	if not _expect(int((game.get("inventory") as Dictionary).get(lithium_product_id, 0)) == lithium_product_before + 1 and int((game.get("buildings") as Dictionary)[smelter_cell].get("ore_buffer", {}).get(lithium_id, 0)) == 0, "The smelter should turn a new element ore into its corresponding bar."):
		return false
	game.set("buildings", {})
	inventory[lithium_id] = 1
	game.set("inventory", inventory)
	game.set("market_side", "sell")
	var sell_offers: Array = game.call("_market_offers")
	var lithium_offer_found := false
	var lithium_product_offer_found := false
	for offer in sell_offers:
		if str(offer.get("item", "")) == lithium_id:
			lithium_offer_found = true
		if str(offer.get("item", "")) == lithium_product_id:
			lithium_product_offer_found = true
	if not _expect(lithium_offer_found and lithium_product_offer_found, "Both raw and processed periodic elements should have market value."):
		return false
	inventory[lithium_id] = 0
	game.set("inventory", inventory)
	game.set("market_side", "buy")
	game.call("_toggle_element_catalog")
	var hud: Label = game.get("hud_label")
	if not _expect(hud != null and hud.text.contains("Tabela periódica") and hud.text.contains("118"), "The catalog screen should show the complete element set and discovery count."):
		return false
	game.call("_handle_element_catalog_input", KEY_DOWN)
	if not _expect(int(game.get("element_catalog_selection")) == 1, "The element catalog should navigate by atomic number."):
		return false
	game.call("_toggle_element_catalog")
	var lithium_cell: Vector2i = deposit_cells_by_item.get(lithium_id, Vector2i(-1, -1))
	var lithium_deposit: Dictionary = resources.get(lithium_cell, {})
	var before_mining := int(lithium_deposit.get("remaining", 0))
	var inventory_before := int(inventory.get(lithium_id, 0))
	game.set("current_layer", "surface")
	if not _expect(lithium_cell.x >= 0 and bool(game.call("_mine_cell", lithium_cell)) and int((game.get("resources") as Dictionary)[lithium_cell].get("remaining", -1)) == before_mining - 1, "A new periodic deposit should be manually mineable on the surface."):
		return false
	game.set("current_layer", "cave")
	if not _expect(bool(game.call("_mine_cell", lithium_cell)) and int((game.get("resources") as Dictionary)[lithium_cell].get("remaining", -1)) == before_mining - 2 and int((game.get("inventory") as Dictionary).get(lithium_id, 0)) == inventory_before + 2 and int(game.call("_element_catalog_discovery_count")) >= 1, "The linked cave pillar should consume the shared reserve and record element discovery."):
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the periodic element save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and (current_payload.get("element_discoveries", []) as Array).has(lithium_id), "Save v31 should persist periodic element discovery."):
		return false
	game.call("_load_game")
	if not _expect(int(game.call("_element_catalog_discovery_count")) >= 1 and int((game.get("resources") as Dictionary)[lithium_cell].get("remaining", -1)) == before_mining - 2, "Loading v31 should preserve discovery and the mined shared reserve."):
		return false
	var legacy_v30: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_v30["save_version"] = 30
	legacy_v30.erase("element_discoveries")
	var legacy_resources: Array = []
	var occupied_cell := Vector2i(-1, -1)
	var expected_regenerated_cell := Vector2i(-1, -1)
	for row_variant in legacy_v30.get("resources", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var legacy_item_id := str(row.get("kind", ""))
		if legacy_item_id.begins_with("element_"):
			var cell := Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
			if occupied_cell.x < 0:
				occupied_cell = cell
			elif expected_regenerated_cell.x < 0:
				expected_regenerated_cell = cell
			continue
		legacy_resources.append(row)
	legacy_v30["resources"] = legacy_resources
	var legacy_inventory: Dictionary = (legacy_v30.get("inventory", {}) as Dictionary).duplicate(true)
	for element in elements:
		legacy_inventory.erase(str(element.get("item_id", "")))
		legacy_inventory.erase(str(element.get("product_id", "")))
	legacy_v30["inventory"] = legacy_inventory
	var legacy_buildings: Array = (legacy_v30.get("buildings", []) as Array).duplicate(true)
	legacy_buildings.append({"x": occupied_cell.x, "y": occupied_cell.y, "kind": "storage_depot", "direction": 0, "cargo": "", "stored_items": {}, "ore_buffer": {}})
	legacy_v30["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v30 periodic element migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v30))
	legacy_file.close()
	game.call("_load_game")
	var migrated_resources: Dictionary = game.get("resources")
	var migrated_buildings: Dictionary = game.get("buildings")
	var migrated_inventory: Dictionary = game.get("inventory")
	if not _expect(occupied_cell.x >= 0 and expected_regenerated_cell.x >= 0 and migrated_buildings.has(occupied_cell) and not migrated_resources.has(occupied_cell) and migrated_resources.has(expected_regenerated_cell) and migrated_inventory.has(lithium_id) and int(migrated_inventory.get(lithium_id, -1)) == 0, "Loading v30 should add new deterministic deposits around saved buildings and initialize the full element inventory."):
		return false
	return true
