extends "res://tests/verify_module_60.gd"

const PeriodicIndustry = preload("res://scripts/periodic_industry_catalog.gd")
const PeriodicIndustryArt = preload("res://scripts/periodic_industry_art.gd")


func _verify_core_31() -> bool:
	var old_save := _read_city_test_save()
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var elements: Array = game.get("periodic_elements")
	var expected_counts := {"mineral": 68, "volatile": 14, "radioactive": 10, "anomaly": 26}
	var counts := PeriodicIndustry.counts_by_source(elements)
	var sources: Dictionary = {}
	var routes_ok := elements.size() == 118 and counts == expected_counts
	for element_variant in elements:
		var element: Dictionary = element_variant
		var source := str(element.get("source", ""))
		var product_id := str(element.get("product_id", ""))
		var raw_id := str(element.get("item_id", ""))
		var output := PeriodicIndustry.output_for_source(source)
		if product_id.is_empty() or raw_id.is_empty() or output.is_empty():
			routes_ok = false
			continue
		sources[source] = product_id
		var buffer := {product_id: 1}
		routes_ok = routes_ok and str(game.call("_smelter_product", buffer, "periodic_refining")) == output
		routes_ok = routes_ok and (game.call("_smelter_input_ores", buffer, output) as Array) == [product_id]
		routes_ok = routes_ok and str(game.call("_smelter_product", {raw_id: 1}, "periodic_refining")).is_empty()
		routes_ok = routes_ok and str(game.call("_smelter_product", buffer, "spectrum_analysis")) == "spectral_data"
	var names_ok := str(game.call("_normalize_smelter_recipe_mode", "periodic_refining")) == "periodic_refining"
	names_ok = names_ok and str(game.call("_smelter_recipe_mode_name", "periodic_refining")) == "Refino periódico"
	names_ok = names_ok and str(game.call("_smelter_recipe_badge_text", "periodic_refining")) == "PER"
	var storage: Array = game.get("STORAGE_ITEM_KINDS")
	var new_items := ["structural_alloy", "isotope_cell", "resonance_lattice"]
	var icons_ok := true
	for item_id in new_items:
		icons_ok = icons_ok and storage.has(item_id) and (game.get("inventory") as Dictionary).has(item_id)
		icons_ok = icons_ok and PeriodicIndustryArt.texture_for(item_id).get_size() == Vector2(16.0, 16.0)
	icons_ok = icons_ok and _textures_differ(PeriodicIndustryArt.texture_for(new_items[0]), PeriodicIndustryArt.texture_for(new_items[1]))
	icons_ok = icons_ok and _textures_differ(PeriodicIndustryArt.texture_for(new_items[1]), PeriodicIndustryArt.texture_for(new_items[2]))
	var production_ok := _verify_periodic_production(game, sources)
	var logistics_ok := _verify_periodic_logistics(game, str(sources.get("volatile", "")))
	var generator_ok := _verify_isotope_fuel(game)
	var ship_ok := _verify_periodic_ship_costs(game)
	var save_ok := _verify_periodic_save(game, str(sources.get("mineral", "")))
	_restore_city_test_save(old_save)
	game.queue_free()
	await process_frame
	return _expect(routes_ok and names_ok and icons_ok and production_ok and logistics_ok and generator_ok and ship_ok and save_ok, "Update 0.93 should route all 118 products by source, preserve spectral analysis, produce and store materials, use isotope fuel safely, require alloy/lattice in ship parts, and migrate v56 to v57 (routes=%s names=%s icons=%s production=%s logistics=%s generator=%s ship=%s save=%s)." % [routes_ok, names_ok, icons_ok, production_ok, logistics_ok, generator_ok, ship_ok, save_ok])


func _verify_periodic_production(game: Node, sources: Dictionary) -> bool:
	var cell := Vector2i(72, 72)
	var inventory: Dictionary = game.get("inventory")
	var produced: Dictionary = {}
	for source in PeriodicIndustry.source_order():
		var product_id := str(sources.get(source, ""))
		var output := PeriodicIndustry.output_for_source(source)
		var before := int(inventory.get(output, 0))
		var smelter := {"kind": "smelter", "direction": 0, "timer": 2.19, "ore_buffer": {product_id: 1}, "smelter_recipe_mode": "periodic_refining"}
		game.set("buildings", {cell: smelter})
		game.call("_advance_factory", 0.02)
		inventory = game.get("inventory")
		var after_buffer: Dictionary = (game.get("buildings") as Dictionary).get(cell, {}).get("ore_buffer", {})
		produced[source] = int(inventory.get(output, 0)) == before + 1 and after_buffer.is_empty()
	var passed := produced.size() == 4
	for source in produced:
		passed = passed and bool(produced[source])
	return passed


func _verify_periodic_logistics(game: Node, volatile_product: String) -> bool:
	var smelter_cell := Vector2i(72, 72)
	var input_cell := smelter_cell + Vector2i.LEFT
	var output_cell := smelter_cell + Vector2i.RIGHT
	var depot_cell := smelter_cell + Vector2i(2, 0)
	var input_belt := {"kind": "belt", "direction": 0, "timer": 0.0, "cargo": volatile_product}
	var smelter := {"kind": "smelter", "direction": 0, "timer": 0.0, "ore_buffer": {}, "smelter_recipe_mode": "periodic_refining"}
	var output_belt := {"kind": "belt", "direction": 0, "timer": 0.0, "cargo": ""}
	var depot := {"kind": "storage_depot", "direction": 0, "timer": 0.0, "stored_items": {}}
	game.set("buildings", {input_cell: input_belt, smelter_cell: smelter, output_cell: output_belt, depot_cell: depot})
	game.call("_advance_factory_logistics", input_cell, input_belt, "belt", 0.65)
	var loaded := int((game.get("buildings") as Dictionary)[smelter_cell].get("ore_buffer", {}).get(volatile_product, 0)) == 1
	smelter = (game.get("buildings") as Dictionary)[smelter_cell]
	smelter["timer"] = 2.19
	(game.get("buildings") as Dictionary)[smelter_cell] = smelter
	game.call("_advance_factory", 0.02)
	var output_ready := str((game.get("buildings") as Dictionary)[output_cell].get("cargo", "")) == "refined_fuel"
	output_belt = (game.get("buildings") as Dictionary)[output_cell]
	output_belt["timer"] = 0.65
	(game.get("buildings") as Dictionary)[output_cell] = output_belt
	game.call("_advance_factory_logistics", output_cell, output_belt, "belt", 0.0)
	var stored := int((game.get("buildings") as Dictionary)[depot_cell].get("stored_items", {}).get("refined_fuel", 0)) == 1
	return loaded and output_ready and stored and PeriodicIndustry.source_for_output("resonance_lattice") == "anomaly"


func _verify_isotope_fuel(game: Node) -> bool:
	var generator_cell := Vector2i(18, 18)
	var capacity := int(game.get("POWER_GENERATOR_CHARGE_CAPACITY"))
	var inventory: Dictionary = game.get("inventory")
	for fuel in ["refined_fuel", "carbon_ore", str(game.get("URANIUM_INGOT_ID"))]:
		inventory[fuel] = 0
	inventory["isotope_cell"] = 1
	var generator := {"kind": "power_generator", "direction": 0, "power_charge": 0, "power_timer": 0.0}
	game.set("buildings", {generator_cell: generator})
	game.set("inventory", inventory)
	game.call("_refuel_power_generator", generator_cell)
	inventory = game.get("inventory")
	var manual := int((game.get("buildings") as Dictionary)[generator_cell].get("power_charge", 0)) == 6 and int(inventory.get("isotope_cell", -1)) == 0
	inventory["isotope_cell"] = 1
	generator = (game.get("buildings") as Dictionary)[generator_cell]
	generator["power_charge"] = capacity - 1
	(game.get("buildings") as Dictionary)[generator_cell] = generator
	game.set("inventory", inventory)
	game.call("_refuel_power_generator", generator_cell)
	var no_overflow := int((game.get("buildings") as Dictionary)[generator_cell].get("power_charge", -1)) == capacity - 1 and int((game.get("inventory") as Dictionary).get("isotope_cell", -1)) == 1
	var belt_cell := Vector2i(20, 20)
	var belt := {"kind": "belt", "direction": 0, "timer": 0.0, "cargo": "isotope_cell"}
	generator = {"kind": "power_generator", "direction": 0, "power_charge": 0, "power_timer": 0.0}
	game.set("buildings", {belt_cell: belt, belt_cell + Vector2i.RIGHT: generator})
	game.call("_advance_factory_logistics", belt_cell, belt, "belt", 0.65)
	var belt_delivery := str((game.get("buildings") as Dictionary)[belt_cell].get("cargo", "")) == "" and int((game.get("buildings") as Dictionary)[belt_cell + Vector2i.RIGHT].get("power_charge", 0)) == 6
	return manual and no_overflow and belt_delivery


func _verify_periodic_ship_costs(game: Node) -> bool:
	var inventory: Dictionary = game.get("inventory")
	inventory["circuit"] = 4
	inventory["silicon_wafer"] = 2
	inventory["steel_plate"] = 3
	inventory["structural_alloy"] = 1
	inventory["resonance_lattice"] = 0
	game.set("inventory", inventory)
	game.set("ship_modules", {})
	game.set("ship_orbital", false)
	game.call("_build_ship_module", Vector2i.ZERO, "core")
	game.call("_build_ship_module", Vector2i(1, 0), "hull")
	var modules: Dictionary = game.get("ship_modules")
	var alloy_cost := str(modules.get(Vector2i(1, 0), "")) == "hull" and int((game.get("inventory") as Dictionary).get("structural_alloy", -1)) == 0
	game.call("_build_ship_module", Vector2i(2, 0), "orbital_scanner")
	var denied_without_lattice := not modules.has(Vector2i(2, 0)) and int((game.get("inventory") as Dictionary).get("circuit", -1)) == 2
	inventory = game.get("inventory")
	inventory["resonance_lattice"] = 1
	game.set("inventory", inventory)
	game.call("_build_ship_module", Vector2i(2, 0), "orbital_scanner")
	modules = game.get("ship_modules")
	var scanner_cost := str(modules.get(Vector2i(2, 0), "")) == "orbital_scanner" and int((game.get("inventory") as Dictionary).get("resonance_lattice", -1)) == 0
	return alloy_cost and denied_without_lattice and scanner_cost


func _verify_periodic_save(game: Node, mineral_product: String) -> bool:
	var inventory: Dictionary = game.get("inventory")
	inventory["structural_alloy"] = 2
	inventory["isotope_cell"] = 7
	inventory["resonance_lattice"] = 3
	game.set("inventory", inventory)
	var cell := Vector2i(72, 72)
	game.set("buildings", {cell: {"kind": "smelter", "direction": 0, "cargo": "", "timer": 0.4, "ore_buffer": {mineral_product: 1}, "smelter_recipe_mode": "periodic_refining"}})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var payload: Variant = JSON.parse_string(save_file.get_as_text()) if save_file != null else null
	if save_file != null:
		save_file.close()
	var saved_ok := payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION
	if saved_ok:
		var saved_inventory: Dictionary = payload.get("inventory", {})
		var saved_buildings: Array = payload.get("buildings", [])
		var saved_smelter: Dictionary = saved_buildings[0] if not saved_buildings.is_empty() else {}
		saved_ok = int(saved_inventory.get("structural_alloy", 0)) == 2 and int(saved_inventory.get("isotope_cell", 0)) == 7 and int(saved_inventory.get("resonance_lattice", 0)) == 3 and str(saved_smelter.get("smelter_recipe_mode", "")) == "periodic_refining"
	game.set("inventory", {})
	game.set("buildings", {})
	game.call("_load_game")
	var loaded_inventory: Dictionary = game.get("inventory")
	var loaded_building: Dictionary = (game.get("buildings") as Dictionary).get(cell, {})
	var loaded_ok := int(loaded_inventory.get("structural_alloy", 0)) == 2 and int(loaded_inventory.get("isotope_cell", 0)) == 7 and int(loaded_inventory.get("resonance_lattice", 0)) == 3 and str(loaded_building.get("smelter_recipe_mode", "")) == "periodic_refining"
	var legacy: Dictionary = payload.duplicate(true) if payload is Dictionary else {}
	legacy["save_version"] = 56
	for item_id in ["structural_alloy", "isotope_cell", "resonance_lattice"]:
		(legacy.get("inventory", {}) as Dictionary).erase(item_id)
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if legacy_file != null:
		legacy_file.store_string(JSON.stringify(legacy))
		legacy_file.close()
	game.call("_load_game")
	var migrated_inventory: Dictionary = game.get("inventory")
	var migration_ok := legacy_file != null and int(migrated_inventory.get("structural_alloy", -1)) == 0 and int(migrated_inventory.get("isotope_cell", -1)) == 0 and int(migrated_inventory.get("resonance_lattice", -1)) == 0
	return saved_ok and loaded_ok and migration_ok
