extends "res://tests/verify_module_86.gd"


func _verify_core_57() -> bool:
	var old_save := _read_city_test_save()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	root.size = Vector2i(1280, 720)
	var game: Node = MAIN_SCENE.instantiate()
	game.set("world_seed", 73122)
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var pad := Vector2i(10, 10)
	var depot_cell := Vector2i(10, 11)
	var secondary_depot_cell := Vector2i(11, 10)
	var depot := _core56_building("storage_depot")
	var secondary_depot := _core56_building("storage_depot")
	game.set("buildings", {pad: _core56_building("orbital_launch_pad"), depot_cell: depot, secondary_depot_cell: secondary_depot})
	game.set("current_layer", "surface")
	game.set("orbital_survey_unlocked", true)
	game.set("ship_orbital", false)
	game.set("ship_modules", {})
	game.set("ship_finishes", {})
	game.set("ship_crew", [])
	game.set("ship_cargo", {})
	game.set("ship_fuel", 0)
	var inventory: Dictionary = game.get("inventory")
	inventory.clear()
	inventory.merge({"circuit": 1, "silicon_wafer": 1, "structural_alloy": 1, "resonance_lattice": 1, "refined_fuel": 8, "stone_pickaxe": 1})
	var first_depot_loaded := _deliver_core57_stock(game, depot_cell, {"circuit": 4, "silicon_wafer": 1, "steel_plate": 15})
	var second_depot_loaded := first_depot_loaded and _deliver_core57_stock(game, secondary_depot_cell, {"nichrome_bar": 3, "bronze_bar": 3, "aluminum_plate": 5})
	game.call("_open_ship_workshop", pad)
	var ui: Node = game.get("ship_workshop_ui")
	var readiness: Node = ui.get("_flight_readiness")
	var cost_rows: Array = game.call("_shipyard_material_breakdown", "core")
	var circuit_cost: Dictionary = {}
	for row_variant in cost_rows:
		var row: Dictionary = row_variant
		if str(row.get("item", "")) == "circuit":
			circuit_cost = row
	var module_buttons: Dictionary = ui.get("_part_buttons")
	var core_button := module_buttons.get("core") as Button
	var launch_button := ui.get("_launch_button") as Button
	var panel := ui.get("_panel") as Control
	var cost_split_ok := first_depot_loaded and second_depot_loaded and int(circuit_cost.get("required", 0)) == 2 and int(circuit_cost.get("carried", 0)) == 1 and int(circuit_cost.get("depot", 0)) == 4
	var icon_help_ok := core_button != null and core_button.icon != null and core_button.tooltip_text == "Computador"
	var blocked_at_start: bool = launch_button.disabled and readiness.get("_flight_rows").get_child_count() == 6
	var layout_plan: Array[Dictionary] = [
		{"kind": "core", "cell": Vector2i.ZERO}, {"kind": "hull", "cell": Vector2i.RIGHT},
		{"kind": "engine", "cell": Vector2i.LEFT}, {"kind": "engine", "cell": Vector2i.UP},
		{"kind": "engine", "cell": Vector2i.DOWN}, {"kind": "tank", "cell": Vector2i(2, 0)},
		{"kind": "tank", "cell": Vector2i(2, 1)}, {"kind": "orbital_scanner", "cell": Vector2i(-1, 1)},
		{"kind": "boarding_pod", "cell": Vector2i(-2, 1)},
	]
	var built := true
	for piece in layout_plan:
		var button := (module_buttons.get(str(piece["kind"])) as Button)
		if button == null or button.icon == null:
			built = false
			break
		button.emit_signal("pressed")
		game.call("_on_ship_cell_pressed", piece["cell"])
		built = built and str((game.get("ship_modules") as Dictionary).get(piece["cell"], "")) == str(piece["kind"])
	var stats: Dictionary = game.call("_ship_stats")
	var vessel_ready := built and bool(stats.get("ready", false)) and int(stats.get("mass", 0)) == 31 and int(stats.get("thrust", 0)) == 36 and int(stats.get("capacity", 0)) == 8
	var still_blocked_for_fuel := launch_button.disabled
	(ui.get("_refuel_button") as Button).emit_signal("pressed")
	ui.call("refresh")
	var refueled := int(game.get("ship_fuel")) == 8 and not launch_button.disabled
	var player: Node2D = game.get_node("Player")
	var home_position := player.position
	launch_button.emit_signal("pressed")
	var launched := bool(game.get("ship_orbital")) and int(game.get("ship_fuel")) == 7 and not bool(game.get("shipyard_open"))
	game.call("_ensure_ship_routes_open")
	var route_ui: Node = game.get("ship_route_ui")
	var destination_buttons: Dictionary = route_ui.get("_destination_buttons")
	(destination_buttons.get("moon_orbit") as Button).emit_signal("pressed")
	var outbound_ready := not (route_ui.get("_travel_button") as Button).disabled
	(route_ui.get("_travel_button") as Button).emit_signal("pressed")
	var arrived := str(game.get("ship_current_body_id")) == "moon_orbit"
	var survey_button := route_ui.get("_survey_button") as Button
	var surveyed_ready := not survey_button.disabled
	survey_button.emit_signal("pressed")
	var expedition_button := route_ui.get("_expedition_button") as Button
	var expedition_ready := expedition_button.visible and not expedition_button.disabled
	expedition_button.emit_signal("pressed")
	var surface: Dictionary = game.get("planetary_expedition_surface")
	var resources: Dictionary = surface.get("resources", {})
	var cells: Array = resources.keys()
	var mined_cell: Vector2i = cells[0] if not cells.is_empty() else Vector2i(-1, -1)
	player.position = game.call("_cell_center", mined_cell)
	var mined := not cells.is_empty() and bool(game.call("_mine_cell", mined_cell))
	game.call("_save_game")
	game.call("_load_game")
	var expedition_saved := bool(game.get("planetary_expedition_active")) and str(game.get("ship_current_body_id")) == "moon_orbit"
	game.call("_ensure_planetary_expedition_ui")
	var expedition_ui: Node = game.get("planetary_expedition_ui")
	expedition_ui.call("open", "moon_orbit")
	var return_button := expedition_ui.get("_return_button") as Button
	return_button.emit_signal("pressed")
	var returned_to_surface := not bool(game.get("planetary_expedition_active")) and str(game.get("current_layer")) == "surface"
	game.call("_ensure_ship_routes_open")
	route_ui = game.get("ship_route_ui")
	destination_buttons = route_ui.get("_destination_buttons")
	(destination_buttons.get("home_orbit") as Button).emit_signal("pressed")
	var return_ready := not (route_ui.get("_travel_button") as Button).disabled
	(route_ui.get("_travel_button") as Button).emit_signal("pressed")
	var home := str(game.get("ship_current_body_id")) == "home_orbit"
	root.size = Vector2i(390, 844)
	await process_frame
	ui.call("_layout")
	var portrait_viewport := game.get_viewport().get_visible_rect().size
	var portrait_fit := panel.position.x >= 0.0 and panel.position.y >= 0.0 and panel.position.x + panel.size.x <= portrait_viewport.x and panel.position.y + panel.size.y <= portrait_viewport.y
	root.size = Vector2i(480, 320)
	await process_frame
	ui.call("_layout")
	var landscape_viewport := game.get_viewport().get_visible_rect().size
	var landscape_fit := panel.position.x >= 0.0 and panel.position.y >= 0.0 and panel.position.x + panel.size.x <= landscape_viewport.x and panel.position.y + panel.size.y <= landscape_viewport.y
	game.queue_free()
	await process_frame
	_restore_city_test_save(old_save)
	return _expect(cost_split_ok and icon_help_ok and blocked_at_start and vessel_ready and still_blocked_for_fuel and refueled and launched and outbound_ready and arrived and surveyed_ready and expedition_ready and mined and expedition_saved and returned_to_surface and return_ready and home and portrait_fit and landscape_fit, "Update 0.126 should show depot/inventory costs and flight readiness, assemble a valid industrial ship, and finish a safe lunar trip through the UI (%s/%s/%s/%s/%s/%s/%s/%s/%s/%s/%s/%s/%s/%s/%s/%s/%s/%s)." % [cost_split_ok, icon_help_ok, blocked_at_start, vessel_ready, still_blocked_for_fuel, refueled, launched, outbound_ready, arrived, surveyed_ready, expedition_ready, mined, expedition_saved, returned_to_surface, return_ready, home, portrait_fit, landscape_fit])


func _deliver_core57_stock(game: Node, depot_cell: Vector2i, stock: Dictionary) -> bool:
	for item_variant in stock:
		var item := str(item_variant)
		for _unit in range(int(stock[item])):
			var before := int(((game.get("buildings") as Dictionary)[depot_cell].get("stored_items", {}) as Dictionary).get(item, 0))
			_deliver_core56_item(game, depot_cell, item)
			var after := int(((game.get("buildings") as Dictionary)[depot_cell].get("stored_items", {}) as Dictionary).get(item, 0))
			if after != before + 1:
				return false
	return true
