extends "res://tests/verify_module_27.gd"


func _verify_core_05() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	if not _verify_app_branding():
		return false
	game.set("world_seed", 77421)
	game.set("world_day_count", 0)
	game.set("world_clock", 0.0)
	var route: Dictionary = game.call("_local_cargo_route")
	var second_route: Dictionary = game.call("_local_cargo_route")
	var recipe_ores: Array = game.call("_smelter_input_ores", {"iron_ore": 1}, "iron_plate")
	if not _expect(route == second_route and str(route["item_id"]) == "iron_plate" and route["production_chain"] == ["iron_ore", "smelter", "iron_plate"] and recipe_ores == ["iron_ore"] and str(route["demand_reason"]).contains("reparar cascos") and int(route["quantity"]) >= 2 and int(route["quantity"]) <= 5, "The seeded cargo shipment should repeat the existing iron smelting recipe and manifest."):
		return false
	var path: Array = route["path"]
	for index in range(path.size() - 1):
		if not _expect(float(game.call("_ship_route_distance", str(path[index]), str(path[index + 1]))) > 0.0, "Every cargo stop should connect through the local orbital route graph."):
			return false
	var vessel: Dictionary = game.call("_active_cargo_ship")
	if not _expect(bool(vessel["loaded"]) and str(vessel["body_id"]) == "belt_orbit" and (vessel["manifest"] as Dictionary).has("iron_plate"), "The outbound cargo ship should leave its producing asteroid facility with a visible manifest."):
		return false
	game.set("world_clock", 120.0)
	vessel = game.call("_active_cargo_ship")
	if not _expect(bool(vessel["loaded"]) and str(vessel["body_id"]) == "dry_orbit" and (vessel["history"] as Array).size() == 3, "The loaded ship should follow the connected route and expose each visited stop."):
		return false
	game.set("ship_modules", {
		Vector2i.ZERO: "core",
		Vector2i.UP: "hull",
		Vector2i.RIGHT: "engine",
		Vector2i.DOWN: "tank",
		Vector2i.LEFT: "engine",
		Vector2i(0, 2): "tank",
	})
	game.set("ship_orbital", true)
	game.set("orbital_survey_unlocked", true)
	game.set("shipyard_open", false)
	game.set("ship_current_body_id", "belt_orbit")
	game.set("ship_fuel", 5)
	game.set("ship_cargo_inspection_log", [])
	var inventory_before: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	game.call("_ensure_ship_routes_open")
	var route_ui: CanvasLayer = game.get("ship_route_ui")
	game.set("ship_current_body_id", "belt_orbit")
	var inspect_button: Button = route_ui.get("_inspect_cargo_button")
	if not _expect(inspect_button.disabled, "The cargo manifest should not be inspectable from another orbit."):
		return false
	game.set("ship_current_body_id", "dry_orbit")
	route_ui.call("refresh")
	if not _expect(not inspect_button.disabled and str(route_ui.get("_cargo_label").text).contains("placas de ferro") and str(route_ui.get("_cargo_label").text).contains("cascos"), "The route screen should explain the cargo demand and enable inspection in the ship's current orbit."):
		return false
	inspect_button.pressed.emit()
	var log: Array = game.get("ship_cargo_inspection_log")
	if not _expect(log.size() == 1 and (log[0]["manifest"] as Dictionary).has("iron_plate") and str(log[0]["origin_facility"]).contains("Mina") and str(log[0]["destination_facility"]).contains("Estaleiro") and (log[0]["history"] as Array).size() == 3 and str(route_ui.get("_cargo_label").text).contains("Histórico salvo"), "Inspection should record the manifest, production origin, destination demand and route history."):
		return false
	var inspect_key := InputEventKey.new()
	inspect_key.pressed = true
	inspect_key.keycode = KEY_C
	game.call("_input", inspect_key)
	if not _expect((game.get("ship_cargo_inspection_log") as Array).size() == 1, "The desktop cargo shortcut should open the same manifest without duplicating a shipment record."):
		return false
	if not _expect((game.get("inventory") as Dictionary) == inventory_before and int(game.get("ship_fuel")) == 5, "Inspecting a cargo manifest should not transfer items or consume fuel."):
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "The cargo inspection save should be readable."):
		return false
	var payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and (payload.get("ship_cargo_inspection_log", []) as Array).size() == 1, "The current save should persist inspected manifests."):
		return false
	game.call("_load_game")
	log = game.get("ship_cargo_inspection_log")
	if not _expect(log.size() == 1 and str(log[0]["shipment_id"]) == str(payload["ship_cargo_inspection_log"][0]["shipment_id"]), "Loading the current save should restore the recorded cargo history."):
		return false
	var legacy: Dictionary = (payload as Dictionary).duplicate(true)
	legacy["save_version"] = 39
	legacy.erase("orbital_outpost")
	var legacy_inventory: Dictionary = (legacy["inventory"] as Dictionary).duplicate(true)
	var legacy_fuel := int(game.get("ship_fuel"))
	save_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(save_file != null, "Could not write the v39 save migration fixture."):
		return false
	save_file.store_string(JSON.stringify(legacy))
	save_file.close()
	game.call("_load_game")
	var migrated_inventory: Dictionary = game.get("inventory")
	var inventory_differences: Array[String] = []
	for item_variant in legacy_inventory:
		var item_id := str(item_variant)
		if not migrated_inventory.has(item_id) or int(migrated_inventory.get(item_id, -1)) != int(legacy_inventory[item_variant]):
			inventory_differences.append(item_id)
	for item_variant in migrated_inventory:
		var item_id := str(item_variant)
		if not legacy_inventory.has(item_id):
			inventory_differences.append("new:" + item_id)
	var migrated := _expect((game.get("ship_cargo_inspection_log") as Array).size() == 1 and str(game.get("ship_current_body_id")) == "dry_orbit" and int(game.get("ship_fuel")) == legacy_fuel and inventory_differences.is_empty(), "Loading v39 should retain cargo history, orbital navigation, fuel and inventory while initializing the new market state.")
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	return migrated


func _verify_app_branding() -> bool:
	var app_icon := Image.load_from_file(ProjectSettings.globalize_path("res://assets/aifactory_icon_256.png"))
	var android_icon := Image.load_from_file(ProjectSettings.globalize_path("res://assets/aifactory_icon_192.png"))
	var foreground := Image.load_from_file(ProjectSettings.globalize_path("res://assets/aifactory_icon_foreground_432.png"))
	if not _expect(str(ProjectSettings.get_setting("application/config/name")) == "AIFactory" and app_icon.get_size() == Vector2i(256, 256) and android_icon.get_size() == Vector2i(192, 192) and foreground.get_size() == Vector2i(432, 432) and foreground.get_pixel(0, 0).a == 0.0, "Desktop and Android should use the new pixel icon and the public app name AIFactory."):
		return false
	var preset_file := FileAccess.open("res://export_presets.cfg", FileAccess.READ)
	if not _expect(preset_file != null, "Could not read the Android and Windows export settings."):
		return false
	var presets := preset_file.get_as_text()
	preset_file.close()
	return _expect(presets.contains("package/name=\"AIFactory\"") and presets.contains("package/unique_name=\"com.yrickz.aifactory\"") and presets.contains("launcher_icons/main_192x192=\"res://assets/aifactory_icon_192.png\"") and presets.contains("application/product_name=\"AIFactory\"") and not presets.contains("pes_aifactory") and not presets.contains("PES_AIFactory.apk") and not presets.contains("PES_AIFactory.exe"), "Android and Windows exports should use AIFactory with no PES prefix in the app name or package identifier.")
