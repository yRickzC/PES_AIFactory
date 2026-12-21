extends "res://tests/verify_module_97.gd"

func _verify_core_67() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var elements: Array = game.get("periodic_elements")
	var expected := {"mineral": 68, "volatile": 14, "radioactive": 10, "anomaly": 26}
	var routes_ok := elements.size() == 118 and PeriodicIndustry.counts_by_source(elements) == expected
	for index in range(elements.size()):
		var element: Dictionary = elements[index]
		var source := str(element.get("source", ""))
		var output := PeriodicIndustry.output_for_source(source)
		var route := PeriodicIndustry.route_for_source(source)
		var product := str(element.get("product_id", ""))
		routes_ok = routes_ok and not output.is_empty() and not product.is_empty() and not route.is_empty()
		routes_ok = routes_ok and PeriodicIndustry.source_for_output(output) == source and not PeriodicIndustry.consumer_for_source(source).is_empty()
		game.set("element_catalog_selection", index)
		var catalog_text := str(game.call("_element_catalog_hud_text"))
		var expected_text := "Uso industrial: %s → %s" % [game.call("_item_name", output), PeriodicIndustry.consumer_label_for_source(source)]
		routes_ok = routes_ok and catalog_text.contains(expected_text)
	var costs: Dictionary = game.get("SHIP_PART_COSTS")
	var hull_cost: Dictionary = costs.get("hull", {})
	var scanner_cost: Dictionary = costs.get("orbital_scanner", {})
	var sinks_ok := hull_cost.has("structural_alloy") and scanner_cost.has("resonance_lattice")
	var inventory: Dictionary = game.get("inventory")
	inventory["refined_fuel"] = 1
	inventory["isotope_cell"] = 1
	game.set("inventory", inventory)
	var generator_cell := Vector2i(5, 5)
	game.set("buildings", {generator_cell: {"kind": "power_generator", "power_charge": 0}})
	game.call("_refuel_power_generator", generator_cell)
	var fuel_used := int((game.get("buildings") as Dictionary)[generator_cell].get("power_charge", 0)) == 3 and int((game.get("inventory") as Dictionary).get("refined_fuel", 0)) == 0
	inventory = game.get("inventory")
	inventory["isotope_cell"] = 1
	game.set("inventory", inventory)
	var isotope_generator := Vector2i(6, 5)
	game.set("buildings", {isotope_generator: {"kind": "power_generator", "power_charge": 0}})
	game.call("_refuel_power_generator", isotope_generator)
	var isotope_used := int((game.get("buildings") as Dictionary)[isotope_generator].get("power_charge", 0)) == 6 and int((game.get("inventory") as Dictionary).get("isotope_cell", 0)) == 0
	sinks_ok = sinks_ok and fuel_used and isotope_used
	game.queue_free()
	await process_frame
	return _expect(routes_ok and sinks_ok, "Update 0.137 should show and verify an industrial destination for all 118 elements and consume family outputs in real production targets (routes=%s sinks=%s)." % [routes_ok, sinks_ok])
