extends "res://tests/verify_module_59.gd"


func _verify_core_30() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var elements: Array = game.get("periodic_elements")
	var mode := "spectrum_analysis"
	var spectral_data := "spectral_data"
	var source_samples: Dictionary = {}
	for element_variant in elements:
		var element: Dictionary = element_variant
		var product_id := str(element.get("product_id", ""))
		var source := str(element.get("source", ""))
		if product_id.is_empty():
			game.queue_free()
			return _expect(false, "Every periodic element needs a product ID for spectral processing.")
		var buffer := {product_id: 1}
		if str(game.call("_smelter_product", buffer, mode)) != spectral_data or (game.call("_smelter_input_ores", buffer, spectral_data) as Array) != [product_id]:
			game.queue_free()
			return _expect(false, "Spectral analysis should process every catalog product, including %s." % product_id)
		if not source_samples.has(source):
			source_samples[source] = product_id
	if not _expect(elements.size() == 118 and source_samples.size() == 4 and str(game.call("_normalize_smelter_recipe_mode", mode)) == mode and str(game.call("_smelter_recipe_mode_name", mode)) == "Análise espectral" and str(game.call("_smelter_recipe_badge_text", mode)) == "SPEC" and str(game.call("_item_name", spectral_data)) == "dados espectrais", "The 118 catalog products and their four source classes should be available through the named spectral recipe."):
		game.queue_free()
		return false
	var storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	if not _expect(str(game.call("_smelter_product", {}, mode)).is_empty() and storage_kinds.has(spectral_data), "An empty sample should wait, and spectral data should be accepted by storage buildings."):
		game.queue_free()
		return false
	var smelter_cell := Vector2i(72, 72)
	var input_belt_cell := smelter_cell + Vector2i.LEFT
	var output_belt_cell := smelter_cell + Vector2i.RIGHT
	var depot_cell := smelter_cell + Vector2i(2, 0)
	var mineral_product := str(source_samples["mineral"])
	var inventory: Dictionary = game.get("inventory")
	var processed_sources: Dictionary = {}
	for source in source_samples.keys():
		var product_id := str(source_samples[source])
		var current_smelter := {"kind": "smelter", "direction": 0, "timer": 2.19, "ore_buffer": {product_id: 1}, "smelter_recipe_mode": mode}
		game.set("buildings", {smelter_cell: current_smelter})
		var count_before := int(inventory.get(spectral_data, 0))
		game.call("_advance_factory", 0.02)
		inventory = game.get("inventory")
		var buffer_after: Dictionary = (game.get("buildings") as Dictionary)[smelter_cell].get("ore_buffer", {})
		processed_sources[source] = int(inventory.get(spectral_data, 0)) == count_before + 1 and int(buffer_after.get(product_id, 0)) == 0
	var source_processing_ok := processed_sources.size() == 4
	for source in processed_sources:
		source_processing_ok = source_processing_ok and bool(processed_sources[source])
	var smelter := {"kind": "smelter", "direction": 0, "timer": 0.0, "ore_buffer": {}, "smelter_recipe_mode": "automatic"}
	var input_belt := {"kind": "belt", "direction": 0, "timer": 0.0, "cargo": mineral_product}
	var output_belt := {"kind": "belt", "direction": 0, "timer": 0.0, "cargo": ""}
	var depot := {"kind": "storage_depot", "direction": 0, "timer": 0.0, "stored_items": {}}
	game.set("buildings", {input_belt_cell: input_belt, smelter_cell: smelter, output_belt_cell: output_belt, depot_cell: depot})
	game.call("_advance_factory_logistics", input_belt_cell, input_belt, "belt", 0.65)
	var rejected_automatic: bool = str((game.get("buildings") as Dictionary)[input_belt_cell].get("cargo", "")) == mineral_product and (game.get("buildings") as Dictionary)[smelter_cell].get("ore_buffer", {}).is_empty()
	smelter = (game.get("buildings") as Dictionary)[smelter_cell]
	smelter["smelter_recipe_mode"] = mode
	(game.get("buildings") as Dictionary)[smelter_cell] = smelter
	input_belt = (game.get("buildings") as Dictionary)[input_belt_cell]
	input_belt["cargo"] = "iron_ore"
	(game.get("buildings") as Dictionary)[input_belt_cell] = input_belt
	game.call("_advance_factory_logistics", input_belt_cell, input_belt, "belt", 0.0)
	var rejected_raw_spectral: bool = str((game.get("buildings") as Dictionary)[input_belt_cell].get("cargo", "")) == "iron_ore" and (game.get("buildings") as Dictionary)[smelter_cell].get("ore_buffer", {}).is_empty()
	input_belt = (game.get("buildings") as Dictionary)[input_belt_cell]
	input_belt["cargo"] = mineral_product
	(game.get("buildings") as Dictionary)[input_belt_cell] = input_belt
	game.call("_advance_factory_logistics", input_belt_cell, input_belt, "belt", 0.0)
	var accepted_spectral: bool = str((game.get("buildings") as Dictionary)[input_belt_cell].get("cargo", "")) == "" and int((game.get("buildings") as Dictionary)[smelter_cell].get("ore_buffer", {}).get(mineral_product, 0)) == 1
	smelter = (game.get("buildings") as Dictionary)[smelter_cell]
	smelter["timer"] = 2.19
	(game.get("buildings") as Dictionary)[smelter_cell] = smelter
	game.call("_advance_factory", 0.02)
	var processed_sample: bool = str((game.get("buildings") as Dictionary)[output_belt_cell].get("cargo", "")) == spectral_data
	output_belt = (game.get("buildings") as Dictionary)[output_belt_cell]
	output_belt["timer"] = 0.65
	(game.get("buildings") as Dictionary)[output_belt_cell] = output_belt
	game.call("_advance_factory_logistics", output_belt_cell, output_belt, "belt", 0.0)
	var delivered_to_depot: bool = int((game.get("buildings") as Dictionary)[depot_cell].get("stored_items", {}).get(spectral_data, 0)) > 0
	var ship_modules: Dictionary = {Vector2i.ZERO: "core", Vector2i(1, 0): "hull", Vector2i(2, 0): "engine", Vector2i(1, 1): "tank"}
	game.set("ship_modules", ship_modules)
	inventory = game.get("inventory")
	inventory[spectral_data] = 2
	inventory["circuit"] = 2
	inventory["silicon_wafer"] = 1
	game.set("inventory", inventory)
	var base_route_cost := int(game.call("_ship_route_cost", "home_orbit", "dry_orbit"))
	game.call("_build_ship_module", Vector2i(-1, 0), "spectral_array")
	ship_modules = game.get("ship_modules")
	var spectral_route_cost := int(game.call("_ship_route_cost", "home_orbit", "dry_orbit"))
	inventory = game.get("inventory")
	var ship_benefit: bool = base_route_cost > 1 and spectral_route_cost == base_route_cost - 1 and str(ship_modules.get(Vector2i(-1, 0), "")) == "spectral_array" and int(inventory.get(spectral_data, -1)) == 0 and int(inventory.get("circuit", -1)) == 0 and int(inventory.get("silicon_wafer", -1)) == 0 and str(game.call("_ship_part_name", "spectral_array")) == "matriz espectral"
	var smelter_save := {"kind": "smelter", "direction": 0, "cargo": "", "timer": 0.0, "ore_buffer": {mineral_product: 1}, "smelter_recipe_mode": mode}
	game.set("buildings", {smelter_cell: smelter_save})
	inventory = game.get("inventory")
	inventory[spectral_data] = 7
	game.set("inventory", inventory)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if save_file == null:
		game.queue_free()
		return _expect(false, "The spectral processing save should be readable.")
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_building: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and str(row_variant.get("kind", "")) == "smelter":
				saved_building = row_variant
	var saved_array := false
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("ship_design", {}).get("modules", []):
			if row_variant is Dictionary and str(row_variant.get("kind", "")) == "spectral_array":
				saved_array = true
	var save_ok: bool = saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_payload.get("inventory", {}).get(spectral_data, 0)) == 7 and str(saved_building.get("smelter_recipe_mode", "")) == mode and int(saved_building.get("ore_buffer", {}).get(mineral_product, 0)) == 1 and saved_array
	game.call("_load_game")
	var loaded_building: Dictionary = (game.get("buildings") as Dictionary).get(smelter_cell, {})
	var loaded_array_count := int((game.call("_ship_stats")["counts"] as Dictionary).get("spectral_array", 0))
	var loaded_ok: bool = int((game.get("inventory") as Dictionary).get(spectral_data, 0)) == 7 and str(loaded_building.get("smelter_recipe_mode", "")) == mode and int(loaded_building.get("ore_buffer", {}).get(mineral_product, 0)) == 1 and loaded_array_count == 1
	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 54
	(legacy_payload["inventory"] as Dictionary).erase(spectral_data)
	var legacy_modules: Array = legacy_payload["ship_design"].get("modules", [])
	for module_index in range(legacy_modules.size() - 1, -1, -1):
		if str(legacy_modules[module_index].get("kind", "")) == "spectral_array":
			legacy_modules.remove_at(module_index)
	for row_variant in legacy_payload["buildings"]:
		if row_variant is Dictionary:
			(row_variant as Dictionary)["smelter_recipe_mode"] = "automatic"
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if legacy_file == null:
		game.queue_free()
		return _expect(false, "Could not write the v54 spectral-data migration fixture.")
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	var migrated_building: Dictionary = (game.get("buildings") as Dictionary).get(smelter_cell, {})
	var migrated_array_count := int((game.call("_ship_stats")["counts"] as Dictionary).get("spectral_array", 0))
	var migration_ok: bool = int((game.get("inventory") as Dictionary).get(spectral_data, -1)) == 0 and str(migrated_building.get("smelter_recipe_mode", "")) == "automatic" and migrated_array_count == 0
	game.queue_free()
	return _expect(rejected_automatic and rejected_raw_spectral and accepted_spectral and source_processing_ok and processed_sample and delivered_to_depot and ship_benefit and save_ok and loaded_ok and migration_ok, "Update 0.90: all 118 periodic products, four source classes, belts, depot storage, spectral ship fuel savings, v55 save/load and v54 migration should work (automatic=%s raw=%s accepted=%s sources=%s processed=%s depot=%s ship=%s save=%s load=%s migration=%s)." % [rejected_automatic, rejected_raw_spectral, accepted_spectral, source_processing_ok, processed_sample, delivered_to_depot, ship_benefit, save_ok, loaded_ok, migration_ok])
