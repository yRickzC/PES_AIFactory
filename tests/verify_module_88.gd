extends "res://tests/verify_module_89.gd"


func _verify_core_58() -> bool:
	if not bool(check_context.get("empty_start_ship_route_started_empty", false)):
		return _expect(false, "Update 0.127 must prove that its continuous ship run began with empty inventory and no buildings.")
	var game: Node = check_context.get("empty_start_ship_route_game")
	var touch_ui: Node = check_context.get("empty_start_ship_route_ui")
	if not is_instance_valid(game) or not is_instance_valid(touch_ui):
		return _expect(false, "Update 0.127 must continue the exact empty-start orbital session from 0.122.")
	game.visible = true
	touch_ui.visible = true
	game.set_process(false)
	touch_ui.set_process(false)
	var panel: Control = touch_ui.get("_inventory_panel")
	panel.visible = true
	var pad_cell: Vector2i = check_context.get("empty_start_ship_route_pad", Vector2i(-1, -1))
	var selected_parts: Array[Dictionary] = [
		{"kind": "core", "cell": Vector2i.ZERO}, {"kind": "hull", "cell": Vector2i.RIGHT},
		{"kind": "engine", "cell": Vector2i.LEFT}, {"kind": "engine", "cell": Vector2i.UP}, {"kind": "engine", "cell": Vector2i(-2, 0)},
		{"kind": "tank", "cell": Vector2i.DOWN}, {"kind": "tank", "cell": Vector2i(2, 0)},
		{"kind": "boarding_pod", "cell": Vector2i(0, 2)}, {"kind": "orbital_scanner", "cell": Vector2i(3, 0)},
	]
	var needed := _core58_project_costs(game, selected_parts)
	_collect_world_item(game, "wood", 120)
	_collect_world_item(game, "stone", 120)
	var start_inventory: Dictionary = game.get("inventory")
	var starter_materials := int(start_inventory.get("wood", 0)) >= 40 and int(start_inventory.get("stone", 0)) >= 40
	var pickaxe_ready := int(start_inventory.get("stone_pickaxe", 0)) > 0
	if not pickaxe_ready:
		panel.call("refresh_inventory")
		pickaxe_ready = await _touch_craft_recipe(panel, "craft_pickaxe", 1)
	var depot_cell := _core58_place_shipyard_depot(game, pad_cell)
	var depot_ready := depot_cell.x >= 0
	var aluminum_ready := starter_materials and pickaxe_ready and await _core58_build_single_ore_stock(game, panel, "aluminum_ore", "aluminum_plate", int(needed.get("aluminum_plate", 0)))
	var silicon_ready := aluminum_ready and await _core58_build_single_ore_stock(game, panel, "silicon_ore", "silicon_wafer", int(needed.get("silicon_wafer", 0)))
	var circuits_ready := silicon_ready and await _core58_produce_circuits(game, panel, int(needed.get("circuit", 0)))
	var steel_ready := circuits_ready and await _core58_build_alloy_line(game, panel, "steel_plate", "iron_ore", "carbon_ore", 1, 1, int(needed.get("steel_plate", 0)))
	var nichrome_ready := steel_ready and await _core58_build_alloy_line(game, panel, "nichrome_bar", str(game.get("NICKEL_ORE_ID")), str(game.get("CHROMIUM_ORE_ID")), 2, 2, int(needed.get("nichrome_bar", 0)))
	var bronze_ready := nichrome_ready and await _core58_build_alloy_line(game, panel, "bronze_bar", "copper_ore", str(game.get("TIN_ORE_ID")), 2, 1, int(needed.get("bronze_bar", 0)))
	if bronze_ready:
		_collect_world_item(game, "wood", 120)
		_collect_world_item(game, "stone", 120)
	var inventory: Dictionary = game.get("inventory")
	var industrial_bootstrap_ready := bronze_ready and int(inventory.get("wood", 0)) >= 3 and int(inventory.get("stone", 0)) >= 4
	var structural_target := int((game.get("inventory") as Dictionary).get("structural_alloy", 0)) + int(needed.get("structural_alloy", 0))
	var structural_ready := industrial_bootstrap_ready and await _core58_build_periodic_product(game, panel, "mineral", "structural_alloy", structural_target)
	var resonance_target := int((game.get("inventory") as Dictionary).get("resonance_lattice", 0)) + int(needed.get("resonance_lattice", 0))
	var anomaly_materials_ready := structural_ready
	if structural_ready:
		_collect_world_item(game, "wood", 240)
		_collect_world_item(game, "stone", 240)
		inventory = game.get("inventory")
		anomaly_materials_ready = int(inventory.get("wood", 0)) >= 3 and int(inventory.get("stone", 0)) >= 4
	var resonance_ready := anomaly_materials_ready and await _core58_build_periodic_product(game, panel, "anomaly", "resonance_lattice", resonance_target)
	if not (depot_ready and pickaxe_ready and aluminum_ready and silicon_ready and circuits_ready and steel_ready and nichrome_ready and bronze_ready and structural_ready and resonance_ready):
		print("0.127 material pipeline failed: depot=%s need=%s parts=%s stock=%s bootstrap=%d/%d" % [depot_cell, needed, [depot_ready, pickaxe_ready, aluminum_ready, silicon_ready, circuits_ready, steel_ready, nichrome_ready, bronze_ready, structural_ready, resonance_ready], _core58_compact_stock(game), int(start_inventory.get("wood", 0)), int(start_inventory.get("stone", 0))])
		return _core58_cleanup(game, touch_ui, false)
	(game.get_node("Player") as Node2D).position = _cell_center(pad_cell)
	game.call("_open_ship_workshop", pad_cell)
	var ui: Node = game.get("ship_workshop_ui")
	var module_buttons: Dictionary = ui.get("_part_buttons")
	var built := true
	for part in selected_parts:
		var button := module_buttons.get(str(part["kind"])) as Button
		if button == null or button.disabled or button.icon == null:
			built = false
			break
		button.emit_signal("pressed")
		game.call("_on_ship_cell_pressed", part["cell"])
		built = built and str((game.get("ship_modules") as Dictionary).get(part["cell"], "")) == str(part["kind"])
	var stats: Dictionary = game.call("_ship_stats")
	var ship_ready := built and bool(stats.get("ready", false)) and int(stats.get("mass", 0)) == 31 and int(stats.get("thrust", 0)) == 36 and int(stats.get("capacity", 0)) == 8
	var launch_button := ui.get("_launch_button") as Button
	var fuel_needed := int(game.call("_ship_route_cost", "home_orbit", "moon_orbit")) + int(game.call("_ship_minimum_return_fuel", "moon_orbit")) + int(game.get("ORBITAL_SURVEY_FUEL_COST")) + int(game.get("EXPEDITION_DESCENT_FUEL")) + int(game.get("EXPEDITION_RETURN_FUEL")) + 1
	var fuel_ready := ship_ready and await _core58_produce_trip_fuel(game, fuel_needed)
	(ui.get("_refuel_button") as Button).emit_signal("pressed")
	ui.call("refresh")
	var refueled := fuel_ready and int(game.get("ship_fuel")) >= fuel_needed and not launch_button.disabled
	launch_button.emit_signal("pressed")
	var launched := refueled and bool(game.get("ship_orbital"))
	game.call("_ensure_ship_routes_open")
	var route_ui: Node = game.get("ship_route_ui")
	var destination_buttons: Dictionary = route_ui.get("_destination_buttons")
	(destination_buttons.get("moon_orbit") as Button).emit_signal("pressed")
	var outbound_ready := not (route_ui.get("_travel_button") as Button).disabled
	(route_ui.get("_travel_button") as Button).emit_signal("pressed")
	var arrived := str(game.get("ship_current_body_id")) == "moon_orbit"
	(route_ui.get("_survey_button") as Button).emit_signal("pressed")
	route_ui.call("refresh")
	var expedition_status: Dictionary = game.call("_planetary_expedition_status", "moon_orbit")
	var expedition_button := route_ui.get("_expedition_button") as Button
	var expedition_ready := expedition_button.visible and not expedition_button.disabled
	if expedition_ready:
		expedition_button.emit_signal("pressed")
	var surface: Dictionary = game.get("planetary_expedition_surface")
	var resource_cells: Array = (surface.get("resources", {}) as Dictionary).keys()
	var mined := not resource_cells.is_empty()
	if mined:
		var player: Node2D = game.get_node("Player")
		player.position = game.call("_cell_center", resource_cells[0])
		mined = bool(game.call("_mine_cell", resource_cells[0]))
	var expedition_started := bool(game.get("planetary_expedition_active"))
	game.call("_save_game")
	var saved_fuel := int(game.get("ship_fuel"))
	var saved_expedition := bool(game.get("planetary_expedition_active"))
	game.call("_load_game")
	var reload_safe := bool(game.get("planetary_expedition_active")) and int(game.get("ship_fuel")) == saved_fuel and (game.get("ship_modules") as Dictionary).size() == selected_parts.size()
	game.call("_ensure_planetary_expedition_ui")
	var expedition_ui: Node = game.get("planetary_expedition_ui")
	expedition_ui.call("open", "moon_orbit")
	(expedition_ui.get("_return_button") as Button).emit_signal("pressed")
	game.call("_ensure_ship_routes_open")
	route_ui = game.get("ship_route_ui")
	destination_buttons = route_ui.get("_destination_buttons")
	(destination_buttons.get("home_orbit") as Button).emit_signal("pressed")
	var return_ready := not (route_ui.get("_travel_button") as Button).disabled
	(route_ui.get("_travel_button") as Button).emit_signal("pressed")
	var returned := str(game.get("ship_current_body_id")) == "home_orbit" and not bool(game.get("planetary_expedition_active"))
	var success := ship_ready and fuel_ready and refueled and launched and outbound_ready and arrived and expedition_started and mined and reload_safe and return_ready and returned
	if not success:
		print("0.127 flight failed: ", [needed, stats, game.get("ship_fuel"), fuel_needed, fuel_ready, refueled, launched, expedition_ready, expedition_status, expedition_started, saved_expedition, mined, outbound_ready, arrived, reload_safe, returned, (game.get("ship_modules") as Dictionary).size(), str(game.get("status_message"))])
	return _core58_cleanup(game, touch_ui, success)


func _core58_project_costs(game: Node, parts: Array[Dictionary]) -> Dictionary:
	var totals: Dictionary = {}
	var costs: Dictionary = game.get("SHIP_PART_COSTS")
	for part in parts:
		var part_costs: Dictionary = costs.get(str(part["kind"]), {})
		for item_variant in part_costs:
			var item := str(item_variant)
			totals[item] = int(totals.get(item, 0)) + int(part_costs[item])
	for item_variant in totals.keys():
		var item := str(item_variant)
		totals[item] = maxi(0, int(totals[item]) - int((game.get("inventory") as Dictionary).get(item, 0)))
	return totals


func _core58_cleanup(game: Node, touch_ui: Node, success: bool) -> bool:
	if is_instance_valid(touch_ui):
		touch_ui.queue_free()
	if is_instance_valid(game):
		game.queue_free()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	check_context.erase("empty_start_ship_route_game")
	check_context.erase("empty_start_ship_route_ui")
	return _expect(success, "Update 0.127 should produce and route every material from the same empty-start run, assemble and fly a ship to the moon, mine, save/load and return safely.")


func _core58_compact_stock(game: Node) -> Dictionary:
	var inventory: Dictionary = game.get("inventory")
	var stock: Dictionary = {}
	for item in ["steel_plate", "circuit", "iron_plate", "silicon_wafer", "aluminum_plate", "nichrome_bar", "bronze_bar", "structural_alloy", "resonance_lattice", "refined_fuel"]:
		stock[item] = int(inventory.get(item, 0))
	return stock
