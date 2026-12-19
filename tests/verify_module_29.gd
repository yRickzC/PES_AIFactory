extends "res://tests/verify_module_28.gd"


func _verify_core_06() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set("world_seed", 88126)
	game.set("world_day_count", 0)
	game.set("ship_modules", {
		Vector2i.ZERO: "core",
		Vector2i(1, 0): "hull",
		Vector2i(2, 0): "engine",
		Vector2i(1, 1): "tank",
	})
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "home_orbit")
	game.set("ship_fuel", 3)
	game.set("inventory", {"credits": 100, "iron_plate": 7, "refined_fuel": 1})
	var first_data: Dictionary = game.call("_orbital_outpost_data")
	var repeated_data: Dictionary = game.call("_orbital_outpost_data")
	if not _expect(first_data == repeated_data and str(first_data["body_id"]) == "dry_orbit" and str(first_data["name"]).begins_with("Estaleiro ") and int(first_data["fuel_stock"]) == 0 and int(first_data["iron_plate_demand"]) == 6 and int(first_data["ship_fuel_capacity"]) == 4, "The seeded orbital outpost should repeat its name, prices, initial stock, demand and ship capacity."):
		return false
	game.call("_open_orbital_outpost")
	if not _expect(not bool(game.get("orbital_outpost_open")), "Trading should remain unavailable away from the outpost orbit."):
		return false
	game.set("orbital_survey_unlocked", true)
	game.call("_ensure_ship_routes_open")
	var route_ui: CanvasLayer = game.get("ship_route_ui")
	var market_button: Button = route_ui.get("_market_button")
	if not _expect(market_button.disabled, "The route map should disable the market outside the outpost orbit."):
		return false
	game.set("ship_current_body_id", "dry_orbit")
	route_ui.call("refresh")
	if not _expect(not market_button.disabled, "The route map should enable its touch market button at the outpost."):
		return false
	market_button.pressed.emit()
	var outpost_ui: CanvasLayer = game.get("orbital_outpost_ui")
	var sell_button: Button = outpost_ui.get("_sell_plate_button")
	var buy_button: Button = outpost_ui.get("_buy_fuel_button")
	var transfer_button: Button = outpost_ui.get("_transfer_fuel_button")
	if not _expect(bool(game.get("orbital_outpost_open")) and outpost_ui.visible and not bool(game.get("ship_routes_open")), "The touch market button should open the outpost and pause the route map."):
		return false
	game.set("world_clock", 60.0)
	outpost_ui.call("refresh")
	var data: Dictionary = game.call("_orbital_outpost_data")
	if not _expect(int(data["fuel_stock"]) == 4 and int((data["fuel_cargo_ship"] as Dictionary)["cycle"]) == 0, "The station should gain its first four fuel units only after the cargo ship reaches dry orbit."):
		return false
	var inventory: Dictionary = game.get("inventory")
	var stock_before := int(data["fuel_stock"])
	inventory["credits"] = 0
	game.set("inventory", inventory)
	if not _expect(not bool(game.call("_buy_orbital_refined_fuel")) and int((game.call("_orbital_outpost_data") as Dictionary)["fuel_stock"]) == stock_before and int((game.get("inventory") as Dictionary)["refined_fuel"]) == 1, "An unaffordable fuel purchase should not change credits, inventory or stock."):
		return false
	inventory["credits"] = 100
	game.set("inventory", inventory)
	var plate_price := int(data["iron_plate_price"])
	for _trade in range(6):
		sell_button.pressed.emit()
	data = game.call("_orbital_outpost_data")
	inventory = game.get("inventory")
	if not _expect(int(data["iron_plate_demand"]) == 0 and int(inventory["iron_plate"]) == 1 and int(inventory["credits"]) == 100 + plate_price * 6 and sell_button.disabled, "Selling plates should pay the seeded price and stop exactly at daily demand."):
		return false
	if not _expect(not bool(game.call("_sell_orbital_iron_plate")) and int((game.call("_orbital_outpost_data") as Dictionary)["iron_plate_demand"]) == 0, "Selling beyond daily demand should not create negative demand or extra credits."):
		return false
	var fuel_price := int(data["refined_fuel_price"])
	for _purchase in range(4):
		buy_button.pressed.emit()
	data = game.call("_orbital_outpost_data")
	inventory = game.get("inventory")
	if not _expect(int(data["fuel_stock"]) == 0 and int(inventory["refined_fuel"]) == 5 and int(inventory["credits"]) == 100 + plate_price * 6 - fuel_price * 4 and buy_button.disabled, "Fuel purchases should consume credits and stop at the outpost's daily stock limit."):
		return false
	if not _expect(not bool(game.call("_buy_orbital_refined_fuel")) and int((game.get("inventory") as Dictionary)["refined_fuel"]) == 5, "Buying beyond daily stock should not add fuel or create negative stock."):
		return false
	game.set("ship_fuel", 0)
	transfer_button.pressed.emit()
	inventory = game.get("inventory")
	if not _expect(int(game.get("ship_fuel")) == 4 and int(inventory["refined_fuel"]) == 1, "An empty tank should accept fuel only up to capacity and leave any excess in inventory."):
		return false
	game.set("ship_fuel", 3)
	transfer_button.pressed.emit()
	inventory = game.get("inventory")
	if not _expect(int(game.get("ship_fuel")) == 4 and int(inventory["refined_fuel"]) == 0, "A partly filled tank should accept only its remaining capacity."):
		return false
	if not _expect(not bool(game.call("_transfer_orbital_fuel_to_ship")) and int(game.get("ship_fuel")) == 4, "A full tank should reject extra fuel without changing inventory."):
		return false
	game.set("ship_fuel", 0)
	if not _expect(not bool(game.call("_transfer_orbital_fuel_to_ship")) and int((game.get("inventory") as Dictionary)["refined_fuel"]) == 0, "A tank should not receive fuel when the inventory is empty."):
		return false
	game.set("ship_fuel", 4)
	var market_shortcut := InputEventKey.new()
	market_shortcut.pressed = true
	market_shortcut.keycode = KEY_M
	game.call("_input", market_shortcut)
	if not _expect(not bool(game.get("orbital_outpost_open")) and bool(game.get("ship_routes_open")), "The desktop market shortcut should close the market back to the orbital map."):
		return false
	game.call("_input", market_shortcut)
	if not _expect(bool(game.get("orbital_outpost_open")), "The desktop market shortcut should reopen the outpost from the orbital map."):
		return false
	game.call("_close_orbital_outpost")
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "The outpost save should be readable."):
		return false
	var payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(payload.get("orbital_outpost", {}).get("fuel_stock", -1)) == 0 and int(payload.get("orbital_outpost", {}).get("iron_plate_demand", -1)) == 0, "The current save should persist the outpost's remaining stock and demand."):
		return false
	game.call("_load_game")
	data = game.call("_orbital_outpost_data")
	if not _expect(int(data["fuel_stock"]) == 0 and int(data["iron_plate_demand"]) == 0 and int(game.get("ship_fuel")) == 4 and not bool(game.get("orbital_outpost_open")), "Loading the current save should restore depleted market state, ship fuel and a closed market."):
		return false
	game.set("world_day_count", 1)
	game.set("world_clock", 0.0)
	data = game.call("_orbital_outpost_data")
	if not _expect(int(data["fuel_stock"]) == 0 and int(data["iron_plate_demand"]) == 6 and int(data["restock_day"]) == 1, "The outpost should preserve depleted fuel stock while resetting demand on the next in-game day."):
		return false
	game.set("world_clock", 60.0)
	data = game.call("_orbital_outpost_data")
	if not _expect(int(data["fuel_stock"]) == 4, "The next cargo arrival should replenish stock after the day boundary."):
		return false
	game.call("_open_orbital_outpost")
	inventory = game.get("inventory")
	inventory["iron_plate"] = 0
	game.set("inventory", inventory)
	if not _expect(not bool(game.call("_sell_orbital_iron_plate")) and int((game.call("_orbital_outpost_data") as Dictionary)["iron_plate_demand"]) == 6, "The outpost should not buy plates the player does not have."):
		return false
	game.call("_close_orbital_outpost")
	var legacy: Dictionary = (payload as Dictionary).duplicate(true)
	legacy["save_version"] = 40
	var legacy_outpost: Dictionary = (legacy["orbital_outpost"] as Dictionary).duplicate(true)
	legacy_outpost.erase("last_fuel_delivery_cycle")
	legacy["orbital_outpost"] = legacy_outpost
	save_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(save_file != null, "Could not write the v40 outpost migration fixture."):
		return false
	save_file.store_string(JSON.stringify(legacy))
	save_file.close()
	game.call("_load_game")
	data = game.call("_orbital_outpost_data")
	var migrated := _expect(int(data["fuel_stock"]) == int(legacy_outpost["fuel_stock"]) and int(data["iron_plate_demand"]) == int(legacy_outpost["iron_plate_demand"]) and int(data["restock_day"]) == int(game.get("world_day_count")), "Loading a v40 save should preserve market balances and avoid repeating an already-arrived fuel shipment.")
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	return migrated
