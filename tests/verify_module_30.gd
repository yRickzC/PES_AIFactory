extends "res://tests/verify_module_29.gd"


func _verify_core_07() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set("world_seed", 99212)
	game.set("world_day_count", 0)
	game.set("world_clock", 0.0)
	game.set("orbital_survey_unlocked", true)
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "home_orbit")
	game.set("ship_fuel", 3)
	game.set("ship_modules", {
		Vector2i.ZERO: "core",
		Vector2i(1, 0): "hull",
		Vector2i(2, 0): "engine",
		Vector2i(1, 1): "tank",
	})
	game.set("inventory", {"credits": 200, "iron_plate": 4, "refined_fuel": 0})
	var route: Dictionary = game.call("_fuel_shipment_route")
	var repeated_route: Dictionary = game.call("_fuel_shipment_route")
	var vessel: Dictionary = game.call("_active_fuel_cargo_ship")
	var repeated_vessel: Dictionary = game.call("_active_fuel_cargo_ship")
	if not _expect(route == repeated_route and vessel == repeated_vessel and route["path"] == ["home_orbit", "dry_orbit"] and route["manifest"] == {"refined_fuel": 4} and str(route["origin_facility"]).contains("Refinaria") and str(route["destination_facility"]).contains("Estaleiro") and int(vessel["cycle"]) == 0 and str(vessel["body_id"]) == "home_orbit" and bool(vessel["loaded"]) and is_equal_approx(float(vessel["next_arrival_days"]), 0.25), "A seeded fuel cargo ship should repeat its manifest, route, facilities, current orbit and arrival schedule."):
		return false
	if not _expect(float(game.call("_ship_route_distance", "home_orbit", "dry_orbit")) > 0.0, "Fuel cargo should use an existing connected orbital route."):
		return false
	var data: Dictionary = game.call("_orbital_outpost_data")
	if not _expect(int(data["fuel_stock"]) == 0 and int(data["fuel_stock_limit"]) == 8, "A new outpost should start with no fuel until the first shipment arrives."):
		return false
	game.call("_ensure_ship_routes_open")
	var route_ui: CanvasLayer = game.get("ship_route_ui")
	if not _expect(str(route_ui.get("_cargo_label").text).contains("Refinaria") and str(route_ui.get("_cargo_label").text).contains("combustível refinado"), "The orbital map should show the fuel ship's source, destination and manifest."):
		return false
	game.set("ship_current_body_id", "dry_orbit")
	route_ui.call("refresh")
	(route_ui.get("_market_button") as Button).pressed.emit()
	var outpost_ui: CanvasLayer = game.get("orbital_outpost_ui")
	var buy_button: Button = outpost_ui.get("_buy_fuel_button")
	if not _expect(bool(game.get("orbital_outpost_open")) and str((outpost_ui.get("_summary") as Label).text).contains("Refinaria") and str((outpost_ui.get("_summary") as Label).text).contains("4 un."), "The outpost should show the named fuel shipment and its four-unit manifest."):
		return false
	if not _expect(not bool(game.call("_buy_orbital_refined_fuel")) and int((game.call("_orbital_outpost_data") as Dictionary)["fuel_stock"]) == 0, "The player should not buy fuel before the first cargo arrival."):
		return false
	game.set("world_clock", 60.0)
	outpost_ui.call("refresh")
	data = game.call("_orbital_outpost_data")
	vessel = data["fuel_cargo_ship"]
	if not _expect(int(data["fuel_stock"]) == 4 and int(orbital_state(game)["last_fuel_delivery_cycle"]) == 0 and str(vessel["body_id"]) == "dry_orbit" and bool(vessel["loaded"]), "The first arrival should add exactly four units once at the outpost orbit."):
		return false
	data = game.call("_orbital_outpost_data")
	if not _expect(int(data["fuel_stock"]) == 4, "Refreshing the market should not duplicate an already-processed shipment."):
		return false
	buy_button.pressed.emit()
	var inventory: Dictionary = game.get("inventory")
	if not _expect(int((game.call("_orbital_outpost_data") as Dictionary)["fuel_stock"]) == 3 and int(inventory["refined_fuel"]) == 1, "Purchasing fuel should reduce the cargo-delivered stock."):
		return false
	for _sale in range(4):
		(outpost_ui.get("_sell_plate_button") as Button).pressed.emit()
	game.set("world_day_count", 1)
	game.set("world_clock", 0.0)
	data = game.call("_orbital_outpost_data")
	if not _expect(int(data["fuel_stock"]) == 3 and int(data["iron_plate_demand"]) == 6 and str((data["fuel_cargo_ship"] as Dictionary)["body_id"]) == "home_orbit", "The daily plate demand should reset while the fuel balance persists before the next arrival."):
		return false
	game.set("world_clock", 60.0)
	data = game.call("_orbital_outpost_data")
	if not _expect(int(data["fuel_stock"]) == 7 and int(data["iron_plate_demand"]) == 6 and int(orbital_state(game)["last_fuel_delivery_cycle"]) == 1, "A second day's cargo arrival should replenish stock without resetting plate demand again."):
		return false
	game.set("world_day_count", 10)
	game.set("world_clock", 60.0)
	data = game.call("_orbital_outpost_data")
	if not _expect(int(data["fuel_stock"]) == 8 and int(orbital_state(game)["last_fuel_delivery_cycle"]) == 10, "Skipped cargo cycles should be processed once and stop at the eight-unit stock cap."):
		return false
	game.call("_close_orbital_outpost")
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "The fuel-shipment save should be readable."):
		return false
	var payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(payload.get("orbital_outpost", {}).get("fuel_stock", -1)) == 8 and int(payload.get("orbital_outpost", {}).get("last_fuel_delivery_cycle", -1)) == 10, "The current save should persist the fuel balance and last processed shipment."):
		return false
	game.call("_load_game")
	data = game.call("_orbital_outpost_data")
	if not _expect(int(data["fuel_stock"]) == 8 and int(orbital_state(game)["last_fuel_delivery_cycle"]) == 10, "Loading the current save should restore the cargo cursor without duplicating the delivery."):
		return false
	var legacy: Dictionary = (payload as Dictionary).duplicate(true)
	legacy["save_version"] = 40
	var old_outpost: Dictionary = (legacy["orbital_outpost"] as Dictionary).duplicate(true)
	old_outpost["fuel_stock"] = 2
	old_outpost["iron_plate_demand"] = 3
	old_outpost.erase("last_fuel_delivery_cycle")
	legacy["orbital_outpost"] = old_outpost
	save_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(save_file != null, "Could not write the v40 fuel-shipment migration fixture."):
		return false
	save_file.store_string(JSON.stringify(legacy))
	save_file.close()
	game.call("_load_game")
	data = game.call("_orbital_outpost_data")
	var migrated := _expect(int(data["fuel_stock"]) == 2 and int(data["iron_plate_demand"]) == 3 and int(orbital_state(game)["last_fuel_delivery_cycle"]) == 10, "Loading v40 should preserve existing trade balances and start the new delivery cursor at the current cycle.")
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	return migrated


func orbital_state(game: Node) -> Dictionary:
	return game.get("orbital_outpost_state")
