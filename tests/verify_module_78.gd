extends "res://tests/verify_module_77.gd"

const RemoteSurfaceWorld = preload("res://scripts/planetary_expedition_world.gd")


func _verify_core_48() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.set("world_seed", 77421)
	var system: Dictionary = game.call("_local_star_system")
	var repeated: Dictionary = game.call("_local_star_system")
	var bodies: Dictionary = system["bodies"]
	var local_ids := ["home_orbit", "moon_orbit", "dry_orbit", "temperate_orbit", "ice_orbit", "belt_orbit"]
	var every_id_present := true
	for body_id_variant in local_ids:
		every_id_present = every_id_present and bodies.has(str(body_id_variant)) and bodies.has("g2_" + str(body_id_variant))
	var body_names: Dictionary = {}
	for body_variant in bodies.values():
		if body_variant is Dictionary:
			var body_name := str(body_variant.get("name", ""))
			body_names[body_name] = true
	var galaxies: Array = system.get("galaxies", [])
	var generation_ok: bool = bodies.size() == 12 and system["routes"].size() == 15 and galaxies.size() == 2 and body_names.size() == 12 and every_id_present and system == repeated
	var different_seed_game: Node = MAIN_SCENE.instantiate()
	root.add_child(different_seed_game)
	await process_frame
	different_seed_game.set_process(false)
	different_seed_game.set("world_seed", 77422)
	var different_system: Dictionary = different_seed_game.call("_local_star_system")
	var different_seed_ok: bool = str(galaxies[1].get("name", "")) != str((different_system["galaxies"] as Array)[1].get("name", "")) and bodies["g2_moon_orbit"]["map_position"] != (different_system["bodies"] as Dictionary)["g2_moon_orbit"]["map_position"]

	game.set("orbital_survey_unlocked", true)
	game.set("ship_modules", {Vector2i.ZERO: "core", Vector2i.RIGHT: "hull", Vector2i.DOWN: "engine", Vector2i.LEFT: "tank"})
	game.set("ship_finishes", {})
	game.set("ship_crew", [])
	game.set("ship_fuel", 3)
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "home_orbit")
	game.set("ship_visited_bodies", {"home_orbit": true})
	game.call("_ensure_ship_routes_open")
	var route_ui: CanvasLayer = game.get("ship_route_ui")
	var destination_buttons: Dictionary = route_ui.get("_destination_buttons")
	var destination_list: VBoxContainer = route_ui.get("_destination_list")
	var galaxy_headings := 0
	for child in destination_list.get_children():
		if child is Label and str(child.text).begins_with("GALÁXIA"):
			galaxy_headings += 1
	var map_ui_ok := destination_buttons.size() == 12 and galaxy_headings == 2 and str(destination_buttons["g2_moon_orbit"].text).contains("G2") and destination_buttons.has("temperate_orbit") and destination_buttons.has("g2_temperate_orbit")
	var outward: Dictionary = game.call("_ship_route_preview", "g2_home_orbit")
	var gate_ok := bool(outward.get("can_travel", false)) and str(outward.get("route_kind", "")) == "black_hole" and int(outward.get("cost", -1)) == 1 and int(outward.get("return_fuel", -1)) == 1 and int(outward.get("required_fuel", -1)) == 2
	game.call("_select_ship_route_destination", "g2_home_orbit")
	game.call("_travel_to_selected_ship_route")
	var crossed_gate := str(game.get("ship_current_body_id")) == "g2_home_orbit" and int(game.get("ship_fuel")) == 2 and bool((game.get("ship_visited_bodies") as Dictionary).get("g2_home_orbit", false)) and str(game.get("status_message")).contains("Buraco negro")
	var inbound: Dictionary = game.call("_ship_route_preview", "home_orbit")
	game.call("_select_ship_route_destination", "home_orbit")
	game.call("_travel_to_selected_ship_route")
	var returned := bool(inbound.get("can_travel", false)) and str(game.get("ship_current_body_id")) == "home_orbit" and int(game.get("ship_fuel")) == 1
	var blocked: Dictionary = game.call("_ship_route_preview", "g2_home_orbit")
	var return_reserve_ok := not bool(blocked.get("can_travel", true)) and int(blocked.get("required_fuel", -1)) == 2

	var moon_report: Dictionary = game.call("_build_orbital_survey_report", "g2_moon_orbit")
	var dry_report: Dictionary = game.call("_build_orbital_survey_report", "g2_dry_orbit")
	var remote_status: Dictionary = game.call("_planetary_expedition_status", "g2_moon_orbit")
	var reports_ok := str(moon_report.get("body_class", "")) == "moon" and bool(moon_report.get("has_surface", false)) and str(dry_report.get("body_class", "")) == "arid" and str(remote_status.get("message", "")).contains("Faça um levantamento")
	var generator = RemoteSurfaceWorld.new()
	var surface_a: Dictionary = generator.generate(77421, "g2_moon_orbit", "moon", moon_report, 32)
	var surface_b: Dictionary = generator.generate(77421, "g2_moon_orbit", "moon", moon_report, 32)
	var local_report: Dictionary = game.call("_build_orbital_survey_report", "moon_orbit")
	var local_surface: Dictionary = generator.generate(77421, "moon_orbit", "moon", local_report, 32)
	var surface_seed_ok: bool = int(surface_a["seed"]) == int(surface_b["seed"]) and surface_a["terrain"] == surface_b["terrain"] and int(surface_a["seed"]) != int(local_surface["seed"])

	game.set("ship_current_body_id", "g2_ice_orbit")
	game.set("ship_visited_bodies", {"home_orbit": true, "g2_home_orbit": true, "g2_ice_orbit": true})
	var navigation: Dictionary = game.call("_serialize_ship_navigation")
	game.set("ship_current_body_id", "home_orbit")
	game.set("ship_visited_bodies", {"home_orbit": true})
	game.call("_deserialize_ship_navigation", {"ship_navigation": navigation}, 999)
	var save_ok := str(game.get("ship_current_body_id")) == "g2_ice_orbit" and bool((game.get("ship_visited_bodies") as Dictionary).get("g2_home_orbit", false)) and bool((game.get("ship_visited_bodies") as Dictionary).get("g2_ice_orbit", false))

	route_ui.call("close")
	game.queue_free()
	different_seed_game.queue_free()
	await process_frame
	return _expect(generation_ok and different_seed_ok and map_ui_ok and gate_ok and crossed_gate and returned and return_reserve_ok and reports_ok and surface_seed_ok and save_ok, "Update 0.115 should add a deterministic second galaxy, a black hole route, safe round trips, remote surface reports and saves (generation=%s seed=%s map=%s gate=%s crossed=%s returned=%s reserve=%s reports=%s surface=%s save=%s)." % [generation_ok, different_seed_ok, map_ui_ok, gate_ok, crossed_gate, returned, return_reserve_ok, reports_ok, surface_seed_ok, save_ok])
