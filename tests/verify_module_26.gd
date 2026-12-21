extends "res://tests/verify_module_25.gd"


func _verify_ship_routes(game: Node) -> bool:
	game.set("world_seed", 77421)
	var first_system: Dictionary = game.call("_local_star_system")
	var repeated_system: Dictionary = game.call("_local_star_system")
	var bodies: Dictionary = first_system["bodies"]
	if not _expect(str(first_system["star_name"]) == str(repeated_system["star_name"]) and bodies == repeated_system["bodies"] and bodies.size() == 12 and first_system["routes"].size() == 15, "A world seed should create the same two galaxies, twelve orbital bodies and route graph every time."):
		return false
	game.set("world_seed", 77422)
	var different_system: Dictionary = game.call("_local_star_system")
	if not _expect(str(first_system["star_name"]) != str(different_system["star_name"]) and (first_system["bodies"] as Dictionary)["moon_orbit"]["map_position"] != (different_system["bodies"] as Dictionary)["moon_orbit"]["map_position"], "Changing the planet seed should create a different local star system."):
		return false
	game.set("world_seed", 77421)
	game.set("orbital_survey_unlocked", true)
	game.set("ship_orbital", false)
	game.set("shipyard_open", false)
	game.set("ship_current_body_id", "home_orbit")
	game.set("ship_visited_bodies", {"home_orbit": true})
	game.call("_ensure_ship_routes_open")
	if not _expect(not bool(game.get("ship_routes_open")), "The route map should remain locked until a valid ship enters orbit."):
		return false
	game.set("ship_modules", {
		Vector2i.ZERO: "core",
		Vector2i(1, 0): "hull",
		Vector2i(2, 0): "engine",
		Vector2i(1, 1): "tank",
	})
	game.set("ship_finishes", {})
	game.set("ship_fuel", 3)
	game.set("ship_orbital", true)
	var surface_player_position: Vector2 = game.get_node("Player").position
	game.call("_ensure_ship_routes_open")
	var route_ui: CanvasLayer = game.get("ship_route_ui")
	if not _expect(bool(game.get("ship_routes_open")) and route_ui.visible and (route_ui.get("_destination_buttons") as Dictionary).size() == 12, "Launching a ship should open a touch-ready map of both galaxies."):
		return false
	if not _expect(str((route_ui.get("_current_label") as Label).text).contains(str(first_system["star_name"])) and str((route_ui.get("_destination_buttons") as Dictionary)["moon_orbit"].text).contains("UA"), "The route screen should name its star and show each destination's orbital distance."):
		return false
	var route_escape := InputEventKey.new()
	route_escape.pressed = true
	route_escape.keycode = KEY_ESCAPE
	game.call("_input", route_escape)
	var launch_pad := Vector2i(50, 50)
	game.set("buildings", {launch_pad: _test_factory_building("orbital_launch_pad")})
	var surface_buildings: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	game.call("_open_ship_workshop", launch_pad)
	if not _expect(bool((game.get("ship_workshop_ui") as CanvasLayer).get("_route_button").visible), "The workshop should offer its route button after the ship reaches orbit."):
		return false
	var route_hotkey := InputEventKey.new()
	route_hotkey.pressed = true
	route_hotkey.keycode = KEY_N
	game.call("_input", route_hotkey)
	if not _expect(bool(game.get("ship_routes_open")) and not bool(game.get("shipyard_open")), "The desktop route hotkey should open navigation from the orbital workshop."):
		return false
	var preview: Dictionary = game.call("_ship_route_preview", "moon_orbit")
	if not _expect(int(preview["cost"]) == 1 and int(preview["return_fuel"]) == 1 and int(preview["required_fuel"]) == 2 and bool(preview["can_travel"]), "The default ship should display the exact outbound fuel and return reserve for its nearby moon route."):
		return false
	var destination_buttons: Dictionary = route_ui.get("_destination_buttons")
	(destination_buttons["moon_orbit"] as Button).emit_signal("pressed")
	(route_ui.get("_travel_button") as Button).emit_signal("pressed")
	if not _expect(str(game.get("ship_current_body_id")) == "moon_orbit" and int(game.get("ship_fuel")) == 2 and bool((game.get("ship_visited_bodies") as Dictionary).get("moon_orbit", false)), "A confirmed touch route should consume the edge cost once and record the visited moon."):
		return false
	preview = game.call("_ship_route_preview", "dry_orbit")
	if not _expect(not bool(preview["can_travel"]) and int(preview["required_fuel"]) == 3, "A route that cannot preserve enough fuel for the return path should be blocked."):
		return false
	var blocked_fuel := int(game.get("ship_fuel"))
	game.call("_select_ship_route_destination", "dry_orbit")
	game.call("_travel_to_selected_ship_route")
	if not _expect(int(game.get("ship_fuel")) == blocked_fuel and str(game.get("ship_current_body_id")) == "moon_orbit", "A blocked route should not change fuel or the ship's current orbit."):
		return false
	(destination_buttons["home_orbit"] as Button).emit_signal("pressed")
	var return_key := InputEventKey.new()
	return_key.pressed = true
	return_key.keycode = KEY_ENTER
	game.call("_input", return_key)
	if not _expect(str(game.get("ship_current_body_id")) == "home_orbit" and int(game.get("ship_fuel")) == 1, "The desktop confirm key should return the ship home using the reserved fuel."):
		return false
	game.call("_select_ship_route_destination", "moon_orbit")
	game.call("_travel_to_selected_ship_route")
	if not _expect(int(game.get("ship_fuel")) == 1 and str(game.get("ship_current_body_id")) == "home_orbit", "The map should reject a second trip when the fuel cannot fund its return."):
		return false
	var fuel_before_invalid_route := int(game.get("ship_fuel"))
	game.set("ship_route_selected_body_id", "missing_body")
	game.call("_travel_to_selected_ship_route")
	if not _expect(int(game.get("ship_fuel")) == fuel_before_invalid_route and str(game.get("ship_current_body_id")) == "home_orbit", "An invalid route ID should not consume fuel or move the ship."):
		return false
	var normal_route_cost := int(game.call("_ship_route_cost", "home_orbit", "dry_orbit"))
	var upgraded_modules: Dictionary = (game.get("ship_modules") as Dictionary).duplicate(true)
	upgraded_modules[Vector2i(-1, 0)] = "engine"
	game.set("ship_modules", upgraded_modules)
	var upgraded_route_cost := int(game.call("_ship_route_cost", "home_orbit", "dry_orbit"))
	if not _expect(normal_route_cost == 2 and upgraded_route_cost == 1, "Route estimates should change with the installed engine's thrust and added mass."):
		return false
	game.set("ship_modules", {
		Vector2i.ZERO: "core",
		Vector2i(1, 0): "hull",
		Vector2i(2, 0): "engine",
		Vector2i(1, 1): "tank",
	})
	game.set("ship_fuel", 3)
	game.set("ship_current_body_id", "moon_orbit")
	game.set("ship_visited_bodies", {"home_orbit": true, "moon_orbit": true})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "The route map save should be readable."):
		return false
	var payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(payload.get("ship_navigation", {}).get("body_id", "")) == "moon_orbit" and (payload.get("ship_navigation", {}).get("visited", []) as Array).has("moon_orbit"), "The current save should persist the current orbit and visited destinations."):
		return false
	var saved_surface_inventory: Dictionary = (payload as Dictionary)["inventory"].duplicate(true)
	game.call("_load_game")
	if not _expect(str(game.get("ship_current_body_id")) == "moon_orbit" and bool((game.get("ship_visited_bodies") as Dictionary).get("moon_orbit", false)), "Loading the current save should restore the current orbital body and visited destinations."):
		return false
	if not _expect((game.get("buildings") as Dictionary) == surface_buildings, "Loading orbital navigation should not change surface buildings."):
		return false
	var loaded_inventory: Dictionary = game.get("inventory")
	for item in saved_surface_inventory:
		if not _expect(int(loaded_inventory.get(item, -1)) == int(saved_surface_inventory[item]), "Loading orbital navigation should preserve every saved inventory count."):
			return false
	if not _expect(game.get_node("Player").position == surface_player_position, "Loading orbital navigation should not move the player from the home surface."):
		return false
	var legacy_payload: Dictionary = (payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 37
	legacy_payload.erase("ship_navigation")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(save_file != null, "Could not write the v37 ship navigation migration fixture."):
		return false
	save_file.store_string(JSON.stringify(legacy_payload))
	save_file.close()
	game.call("_load_game")
	if not _expect(str(game.get("ship_current_body_id")) == "home_orbit" and bool((game.get("ship_visited_bodies") as Dictionary).get("home_orbit", false)) and bool(game.get("ship_orbital")), "Loading v37 should keep the orbital ship and safely initialize its route at home."):
		return false
	var corrupt_payload: Dictionary = (payload as Dictionary).duplicate(true)
	corrupt_payload["ship_navigation"] = {"body_id": "outside_system", "visited": "corrupted"}
	save_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(save_file != null, "Could not write the malformed v41 navigation fixture."):
		return false
	save_file.store_string(JSON.stringify(corrupt_payload))
	save_file.close()
	game.call("_load_game")
	if not _expect(str(game.get("ship_current_body_id")) == "home_orbit" and (game.get("ship_visited_bodies") as Dictionary).keys() == ["home_orbit"], "Malformed route IDs and visit data should fall back to the safe home orbit."):
		return false
	return true
