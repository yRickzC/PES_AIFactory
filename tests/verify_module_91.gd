extends "res://tests/verify_module_90.gd"


func _verify_core_60() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("world_seed", 912804)
	game.set("current_layer", "expedition")
	game.set("ship_orbital", true)
	game.set("ship_modules", _core59_test_modules())
	game.set("ship_fuel", 120)
	var system: Dictionary = game.call("_local_star_system")
	var bodies: Dictionary = system.get("bodies", {})
	var routes: Array = system.get("routes", [])
	var local_id := "temperate_orbit"
	var remote_id := "g2_temperate_orbit"
	var system_ok := bodies.size() == 12 and routes.size() == 15 and bodies.has(local_id) and bodies.has(remote_id)
	var routes_ok := float(game.call("_ship_route_distance", "dry_orbit", local_id)) > 0.0 and float(game.call("_ship_route_distance", "g2_dry_orbit", remote_id)) > 0.0
	var reports_ok := true
	var bodies_ok := true
	var report_diagnostics: Array[Dictionary] = []
	var world_diagnostics: Array[Dictionary] = []
	for body_id in [local_id, remote_id]:
		var report: Dictionary = game.call("_build_orbital_survey_report", body_id)
		var repeated: Dictionary = game.call("_build_orbital_survey_report", body_id)
		var temperature := int(report.get("average_temperature_c", -999))
		var report_valid: bool = report == repeated and str(report.get("body_class", "")) == "temperate" and str(report.get("atmosphere", "")) == "respirável" and str(report.get("habitability", "")) == "habitável sem traje especial" and temperature >= 9 and temperature <= 27 and not (report.get("biomes", []) as Array).is_empty()
		reports_ok = reports_ok and report_valid
		report_diagnostics.append({"id": body_id, "valid": report_valid, "class": report.get("body_class", ""), "atmosphere": report.get("atmosphere", ""), "habitability": report.get("habitability", ""), "temperature": temperature, "biomes": report.get("biomes", [])})
		game.set("surveyed_body_ids", {local_id: true, remote_id: true})
		game.set("planetary_expedition_active", true)
		game.set("planetary_expedition_return_reserved", true)
		game.set("planetary_expedition_body_id", body_id)
		game.set("planetary_expedition_layer", "surface")
		game.set("ship_current_body_id", body_id)
		game.call("_build_active_planetary_surface")
		var surface: Dictionary = game.get("planetary_expedition_surface")
		var terrain: Dictionary = surface.get("terrain", {})
		var biomes: Dictionary = surface.get("biomes", {})
		var creatures: Dictionary = surface.get("creatures", {})
		var allowed_biomes := ["forest", "highlands", "desert", "volcanic"]
		var biome_rows_ok := not biomes.is_empty()
		for biome_variant in biomes.values():
			biome_rows_ok = biome_rows_ok and str(biome_variant) in allowed_biomes
		var stable_surface: Dictionary = surface.duplicate(true)
		game.call("_build_active_planetary_surface")
		var rebuilt_surface: Dictionary = game.get("planetary_expedition_surface")
		var deterministic: bool = stable_surface.get("terrain", {}) == rebuilt_surface.get("terrain", {}) and stable_surface.get("biomes", {}) == rebuilt_surface.get("biomes", {}) and stable_surface.get("resources", {}) == rebuilt_surface.get("resources", {})
		var body_valid: bool = str(surface.get("body_id", "")) == body_id and str(surface.get("body_class", "")) == "temperate" and terrain.size() == 6400 and biome_rows_ok and not (surface.get("resources", {}) as Dictionary).is_empty() and not creatures.is_empty() and deterministic
		bodies_ok = bodies_ok and body_valid
		world_diagnostics.append({"id": body_id, "valid": body_valid, "surface_id": surface.get("body_id", ""), "class": surface.get("body_class", ""), "terrain": terrain.size(), "biomes": biomes.size(), "biome_rows_ok": biome_rows_ok, "resources": (surface.get("resources", {}) as Dictionary).size(), "creatures": creatures.size(), "deterministic": deterministic})
	game.queue_free()
	await process_frame
	if not (reports_ok and bodies_ok):
		print("0.129 temperate audit reports=", report_diagnostics, " worlds=", world_diagnostics)
	return _expect(system_ok and routes_ok and reports_ok and bodies_ok, "Update 0.129 should add deterministic temperate worlds in both galaxies, with viable reports, procedural biomes and fauna (system=%s routes=%s reports=%s worlds=%s)." % [system_ok, routes_ok, reports_ok, bodies_ok])
