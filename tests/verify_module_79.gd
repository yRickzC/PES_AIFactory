extends "res://tests/verify_module_78.gd"

const RouteHudLayout = preload("res://scripts/game_ui_layout.gd")


func _verify_core_49() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("world_seed", 77421)
	game.set("world_day_count", 0)
	game.set("world_clock", 0.0)
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "belt_orbit")
	game.set("world_event_history", [])
	game.set("world_event_sequence", 0)
	game.set("ship_cargo_inspection_log", [])
	var route: Dictionary = game.call("_intergalactic_cargo_route")
	var repeated_route: Dictionary = game.call("_intergalactic_cargo_route")
	var system: Dictionary = game.call("_local_star_system")
	var path: Array = route.get("path", [])
	var gate_found := false
	var connected := path.size() >= 3 and str(route.get("origin_body_id", "")) == "belt_orbit" and str(route.get("destination_body_id", "")) == "g2_dry_orbit"
	for index in range(path.size() - 1):
		var edge: Dictionary = game.call("_ship_route_record", system["routes"], str(path[index]), str(path[index + 1]))
		connected = connected and not edge.is_empty()
		gate_found = gate_found or str(edge.get("kind", "")) == "black_hole"
	var vessel: Dictionary = game.call("_active_intergalactic_cargo_ship")
	var route_ok := route == repeated_route and connected and gate_found and (route.get("production_chain", []) as Array) == ["iron_ore", "smelter", "iron_plate"] and bool(vessel.get("loaded", false)) and int((vessel.get("manifest", {}) as Dictionary).get("iron_plate", 0)) == 4
	var initial_factory: Dictionary = game.call("_intergalactic_shipyard_status")
	var production_ok := int(initial_factory.get("source_produced", 0)) == 4 and int(initial_factory.get("factory_ore_mined", 0)) == 4 and int(initial_factory.get("factory_plates_smelted", 0)) == 4 and int(initial_factory.get("factory_ore_remaining", 0)) > 0
	game.call("_advance_world_events", 0.1)
	var cross_event: Dictionary = _find_intergalactic_cargo_event(game, str(vessel.get("shipment_id", "")))
	var event_ok := not cross_event.is_empty() and str(cross_event.get("route_id", "")) == str(route.get("id", ""))
	var inspected := event_ok and bool(game.call("_inspect_cargo_shipment", str(vessel.get("shipment_id", ""))))
	var inspection_log: Array = game.get("ship_cargo_inspection_log")
	var inspection_ok := inspected and not inspection_log.is_empty() and str(inspection_log.back().get("route_id", "")) == str(route.get("id", "")) and str(inspection_log.back().get("destination_body_id", "")) == "g2_dry_orbit"
	var route_ui_ok := false
	game.call("_ensure_ship_route_ui")
	var route_ui: CanvasLayer = game.get("ship_route_ui")
	if is_instance_valid(route_ui):
		route_ui.call("refresh")
		route_ui.open()
		route_ui.call("refresh")
		var cargo_text := str((route_ui.get("_cargo_label") as Label).text)
		route_ui_ok = cargo_text.contains("G2") and cargo_text.contains("cinturão→estaleiro") and cargo_text.contains("demanda") and cargo_text.contains("minério") and cargo_text.contains("fundidas") and cargo_text.contains("casco")
	var compact_route_layout_ok := is_instance_valid(route_ui)
	var layout_failures: Array[String] = []
	if is_instance_valid(route_ui):
		var footer: GridContainer = route_ui.get("_footer")
		for sample_size in [Vector2i(320, 568), Vector2i(390, 844), Vector2i(480, 320)]:
			var display_size := Vector2(sample_size)
			var viewport_size := display_size * (1280.0 / display_size.x)
			route_ui.call("_apply_layout", viewport_size, display_size)
			route_ui.call("refresh")
			await process_frame
			var panel: Control = route_ui.get("_panel")
			var scale := RouteHudLayout.scale_factor(viewport_size, display_size, true)
			var panel_rect := panel.get_global_rect()
			var footer_rect := footer.get_global_rect()
			panel_rect.position /= scale
			panel_rect.size /= scale
			footer_rect.position /= scale
			footer_rect.size /= scale
			var buttons_fit := true
			var button_layout: Array[String] = []
			for button in footer.get_children():
				var button_rect := (button as Control).get_global_rect()
				button_rect.position /= scale
				button_rect.size /= scale
				buttons_fit = buttons_fit and button_rect.position.x >= panel_rect.position.x and button_rect.end.x <= panel_rect.end.x and button_rect.end.y <= panel_rect.end.y
				button_layout.append("%s min=%s" % [button_rect, (button as Control).get_combined_minimum_size()])
			var sample_fit := footer.columns == 2 and panel_rect.position.x >= 0.0 and panel_rect.position.y >= 0.0 and panel_rect.end.x <= display_size.x and panel_rect.end.y <= display_size.y and footer_rect.position.x >= panel_rect.position.x and footer_rect.end.x <= panel_rect.end.x and footer_rect.end.y <= panel_rect.end.y and buttons_fit
			compact_route_layout_ok = compact_route_layout_ok and sample_fit
			if not sample_fit:
				var body_rect: Rect2 = (route_ui.get("_body_frame") as Control).get_global_rect()
				body_rect.position /= scale
				body_rect.size /= scale
				var cargo_label: Label = route_ui.get("_cargo_label")
				layout_failures.append("%sx%s panel=%s body=%s cargo=%s text=%s footer=%s buttons=%s" % [display_size.x, display_size.y, panel_rect, body_rect, cargo_label.get_global_rect().size / scale, cargo_label.text.replace("\n", " / "), footer_rect, button_layout])
		route_ui.call("_layout")
		route_ui.call("refresh")
	game.set("world_day_count", 2)
	game.call("_advance_world_events", 0.1)
	var yard_after_delivery: Dictionary = game.call("_intergalactic_shipyard_status")
	var delivered_once := int(yard_after_delivery.get("delivered_units", 0)) == 4 and int(yard_after_delivery.get("repairs_completed", 0)) == 2 and int(yard_after_delivery.get("shipyard_demand", -1)) == 8
	game.call("_advance_world_events", 0.1)
	var yard_after_repeat: Dictionary = game.call("_intergalactic_shipyard_status")
	var no_duplicate := int(yard_after_repeat.get("delivered_units", 0)) == 4 and int(yard_after_repeat.get("repairs_completed", 0)) == 2
	var saved_outpost: Dictionary = game.call("_serialize_orbital_outpost")
	game.set("intergalactic_cargo_state", {})
	game.call("_deserialize_orbital_outpost", {"orbital_outpost": saved_outpost}, 60)
	var restored_yard: Dictionary = game.call("_intergalactic_shipyard_status")
	var save_ok := int(restored_yard.get("delivered_units", 0)) == 4 and int(restored_yard.get("repairs_completed", 0)) == 2 and int(restored_yard.get("factory_ore_mined", 0)) == 4 and int(restored_yard.get("factory_plates_smelted", 0)) == 4
	game.set("world_day_count", 4)
	var current_cycle := floori(float(game.call("_cargo_cycle_step")) / float((path.size() - 1) * 2))
	var legacy_outpost := saved_outpost.duplicate(true)
	var legacy_cargo: Dictionary = (legacy_outpost.get("intergalactic_cargo", {}) as Dictionary).duplicate(true)
	legacy_cargo.erase("source_factory")
	legacy_cargo["source_stock"] = 12
	legacy_cargo["source_produced"] = 4
	legacy_outpost["intergalactic_cargo"] = legacy_cargo
	game.call("_deserialize_orbital_outpost", {"orbital_outpost": legacy_outpost}, 61)
	var migrated_legacy_factory: Dictionary = game.call("_intergalactic_shipyard_status")
	var legacy_migration_ok := int(migrated_legacy_factory.get("source_stock", -1)) == 0 and int(migrated_legacy_factory.get("factory_ore_mined", 0)) == 4 and int(migrated_legacy_factory.get("factory_plates_smelted", 0)) == 4 and int(migrated_legacy_factory.get("delivered_units", 0)) == 4
	game.call("_deserialize_orbital_outpost", {"orbital_outpost": {}}, 59)
	var migrated_state: Dictionary = game.get("intergalactic_cargo_state")
	var migration_factory: Dictionary = migrated_state.get("source_factory", {})
	var migration_ok := int(migrated_state.get("last_departure_cycle", -1)) == current_cycle and int(migrated_state.get("delivered_units", -1)) == 0 and int(migrated_state.get("source_stock", -1)) == 0 and int(migration_factory.get("total_ore_mined", -1)) == 0
	game.set("world_day_count", 0)
	game.set("world_clock", 0.0)
	var depleted_state: Dictionary = game.call("_new_intergalactic_cargo_state")
	var depleted_factory: Dictionary = depleted_state.get("source_factory", {})
	depleted_factory["ore_remaining"] = 0
	depleted_state["source_factory"] = depleted_factory
	game.set("intergalactic_cargo_state", depleted_state)
	game.call("_sync_intergalactic_cargo_logistics")
	var depleted_vessel: Dictionary = game.call("_active_intergalactic_cargo_ship")
	var depleted_status: Dictionary = game.call("_intergalactic_shipyard_status")
	var no_free_cargo := not bool(depleted_vessel.get("loaded", false)) and int(depleted_status.get("source_produced", -1)) == 0 and int(depleted_status.get("factory_ore_remaining", -1)) == 0
	var partial_state: Dictionary = game.call("_new_intergalactic_cargo_state")
	var partial_factory: Dictionary = partial_state.get("source_factory", {})
	partial_factory["ore_remaining"] = 2
	partial_state["source_factory"] = partial_factory
	game.set("intergalactic_cargo_state", partial_state)
	game.call("_sync_intergalactic_cargo_logistics")
	var partial_vessel: Dictionary = game.call("_active_intergalactic_cargo_ship")
	var partial_manifest: Dictionary = partial_vessel.get("manifest", {})
	var partial_production_ok := bool(partial_vessel.get("loaded", false)) and int(partial_manifest.get("iron_plate", 0)) == 2 and int((game.call("_intergalactic_shipyard_status") as Dictionary).get("factory_ore_remaining", -1)) == 0
	game.queue_free()
	await process_frame
	var result_summary := "(route=%s production=%s event=%s inspection=%s route_ui=%s layout=%s delivered=%s duplicate=%s save=%s legacy=%s migration=%s exhausted=%s partial=%s layout_failures=%s)" % [route_ok, production_ok, event_ok, inspection_ok, route_ui_ok, compact_route_layout_ok, delivered_once, no_duplicate, save_ok, legacy_migration_ok, migration_ok, no_free_cargo, partial_production_ok, layout_failures]
	if not _expect(route_ok and production_ok and event_ok and inspection_ok and route_ui_ok and compact_route_layout_ok and delivered_once and no_duplicate and save_ok and legacy_migration_ok and migration_ok and no_free_cargo and partial_production_ok, "The cross-galaxy cargo ship should follow connected black-hole routes, mine finite ore, smelt only available iron, expose the production chain, fit the route controls, deliver once, intercept cleanly and migrate saves without free cargo %s." % result_summary):
		return false
	var raider: Node = MAIN_SCENE.instantiate()
	root.add_child(raider)
	await process_frame
	await process_frame
	raider.set_process(false)
	raider.set("world_seed", 77421)
	raider.set("world_day_count", 0)
	raider.set("world_clock", 0.0)
	raider.set("ship_orbital", true)
	raider.set("ship_current_body_id", "belt_orbit")
	raider.set("ship_modules", _intergalactic_test_modules())
	raider.set("ship_fuel", 20)
	raider.set("ship_cargo", {"iron_plate": 3})
	raider.set("ship_cargo_inspection_log", [])
	raider.set("world_event_history", [])
	raider.set("world_event_sequence", 0)
	raider.call("_advance_world_events", 0.1)
	var raider_route: Dictionary = raider.call("_intergalactic_cargo_route")
	var raider_vessel: Dictionary = raider.call("_active_intergalactic_cargo_ship")
	var raider_shipment_id := str(raider_vessel.get("shipment_id", ""))
	var readiness: Dictionary = raider.call("_cargo_interception_status", raider_shipment_id)
	var attacks_ok := bool(readiness.get("ready", false))
	for _shot in range(3):
		attacks_ok = attacks_ok and bool(raider.call("_attack_cargo_shipment", raider_shipment_id))
	var boarding: Dictionary = raider.call("_cargo_boarding_status", raider_shipment_id)
	var boarded := bool(boarding.get("ready", false)) and bool(raider.call("_board_cargo_shipment", raider_shipment_id))
	raider.set("world_day_count", 2)
	raider.call("_advance_world_events", 0.1)
	var intercepted_yard: Dictionary = raider.call("_intergalactic_shipyard_status")
	var interception_ok := attacks_ok and boarded and int(intercepted_yard.get("intercepted_units", 0)) == 4 and int(intercepted_yard.get("delivered_units", 0)) == 0
	raider.queue_free()
	await process_frame
	return _expect(interception_ok, "Disabling and boarding a cross-galaxy freighter should steal its manifest and prevent the destination shipyard from receiving that delivery.")


func _find_intergalactic_cargo_event(game: Node, shipment_id: String) -> Dictionary:
	for event_variant in game.get("world_event_history"):
		if not event_variant is Dictionary:
			continue
		var event: Dictionary = event_variant
		if str(event.get("type", "")) == "cargo_sighting" and str(event.get("shipment_id", "")) == shipment_id:
			return event
	return {}


func _intergalactic_test_modules() -> Dictionary:
	return {
		Vector2i(0, 0): "core",
		Vector2i(1, 0): "hull",
		Vector2i(2, 0): "engine",
		Vector2i(3, 0): "engine",
		Vector2i(4, 0): "engine",
		Vector2i(5, 0): "engine",
		Vector2i(0, 1): "tank",
		Vector2i(1, 1): "tank",
		Vector2i(2, 1): "cargo_hold",
		Vector2i(3, 1): "ship_cannon",
		Vector2i(4, 1): "boarding_pod",
	}
