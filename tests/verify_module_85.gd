extends "res://tests/verify_module_84.gd"


func _verify_core_55() -> bool:
	var old_save := _read_city_test_save()
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("current_layer", "cave")
	game.set("boss_hp", 1)
	game.set("boss_defeated", false)
	game.set("orbital_survey_unlocked", false)
	game.set("ship_modules", {})
	game.set("ship_finishes", {})
	game.set("ship_crew", [])
	game.set("ship_fuel", 0)
	game.set("ship_orbital", false)
	game.call("_damage_boss", 1)
	var stats: Dictionary = game.call("_ship_stats")
	var rescued: bool = bool(game.get("ship_orbital")) and (game.get("ship_modules") as Dictionary).size() == 9 and int(game.get("ship_fuel")) == 5 and int(stats.get("mass", 0)) == 31 and int(stats.get("thrust", 0)) == 36 and int(stats.get("capacity", 0)) == 8
	var player: Node2D = game.get_node("Player")
	var home_position := player.position
	(game.get("inventory") as Dictionary)["stone_pickaxe"] = 1
	game.call("_ensure_ship_routes_open")
	var route_ui: Node = game.get("ship_route_ui")
	var destination_buttons: Dictionary = route_ui.get("_destination_buttons")
	var moon_button := destination_buttons.get("moon_orbit") as Button
	moon_button.emit_signal("pressed")
	var travel_button := route_ui.get("_travel_button") as Button
	var travel_ready := not travel_button.disabled
	travel_button.emit_signal("pressed")
	var arrived := str(game.get("ship_current_body_id")) == "moon_orbit" and int(game.get("ship_fuel")) == 4
	var survey_button := route_ui.get("_survey_button") as Button
	var survey_ready := not survey_button.disabled
	survey_button.emit_signal("pressed")
	var surveyed := bool((game.get("surveyed_body_ids") as Dictionary).get("moon_orbit", false)) and int(game.get("ship_fuel")) == 3
	var expedition_button := route_ui.get("_expedition_button") as Button
	var capsule_ready := expedition_button.visible and not expedition_button.disabled
	expedition_button.emit_signal("pressed")
	var surface: Dictionary = game.get("planetary_expedition_surface")
	var resources: Dictionary = surface.get("resources", {})
	var deposit_cells: Array = resources.keys()
	var mined_cell: Vector2i = deposit_cells[0] if not deposit_cells.is_empty() else Vector2i(-1, -1)
	var item_id := str(resources.get(mined_cell, {}).get("kind", ""))
	var initial_count := int((game.get("inventory") as Dictionary).get(item_id, 0))
	var initial_left := int(resources.get(mined_cell, {}).get("remaining", 0))
	player.position = game.call("_cell_center", mined_cell)
	var mined := not deposit_cells.is_empty() and bool(game.call("_mine_cell", mined_cell))
	var remaining := int((game.get("planetary_expedition_surface") as Dictionary).get("resources", {}).get(mined_cell, {}).get("remaining", -1))
	var mining_ok := mined and int((game.get("inventory") as Dictionary).get(item_id, 0)) == initial_count + 1 and remaining == initial_left - 1
	var mission_position := player.position
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var payload: Variant = JSON.parse_string(save_file.get_as_text()) if save_file != null else {}
	if save_file != null:
		save_file.close()
	var saved_expedition: Dictionary = payload.get("planetary_expedition", {}) if payload is Dictionary else {}
	var saved_ok := payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_expedition.get("home_layer", "")) == "cave" and bool(saved_expedition.get("active", false)) and str(saved_expedition.get("body_id", "")) == "moon_orbit"
	game.call("_load_game")
	var loaded_ok := bool(game.get("planetary_expedition_active")) and str(game.get("current_layer")) == "expedition" and str(game.get("planetary_expedition_home_layer")) == "cave" and player.position == mission_position and int(game.get("ship_fuel")) == 2
	var loaded_remaining := int((game.get("planetary_expedition_surface") as Dictionary).get("resources", {}).get(mined_cell, {}).get("remaining", -1))
	loaded_ok = loaded_ok and loaded_remaining == remaining
	var expedition_ui: Node = game.get("planetary_expedition_ui")
	var return_button := expedition_ui.get("_return_button") as Button
	return_button.emit_signal("pressed")
	var returned_to_cave := not bool(game.get("planetary_expedition_active")) and str(game.get("current_layer")) == "cave" and player.position == home_position and int(game.get("ship_fuel")) == 1
	game.call("_ensure_ship_routes_open")
	route_ui = game.get("ship_route_ui")
	destination_buttons = route_ui.get("_destination_buttons")
	var home_button := destination_buttons.get("home_orbit") as Button
	home_button.emit_signal("pressed")
	travel_button = route_ui.get("_travel_button") as Button
	var return_route_ready := not travel_button.disabled
	travel_button.emit_signal("pressed")
	var returned_home := str(game.get("ship_current_body_id")) == "home_orbit" and int(game.get("ship_fuel")) == 0

	game.call("_save_game")
	var current_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var current_payload: Variant = JSON.parse_string(current_file.get_as_text()) if current_file != null else {}
	if current_file != null:
		current_file.close()
	var legacy_payload: Dictionary = current_payload.duplicate(true) if current_payload is Dictionary else {}
	legacy_payload["save_version"] = 60
	legacy_payload["boss_defeated"] = true
	legacy_payload["ship_design"] = {"modules": [{"x": 0, "y": 0, "kind": "core"}, {"x": 1, "y": 0, "kind": "hull"}, {"x": 0, "y": 1, "kind": "engine"}, {"x": -1, "y": 0, "kind": "tank"}], "finishes": [], "crew": [], "fuel": 3, "orbital": true}
	legacy_payload["ship_navigation"] = {"body_id": "moon_orbit", "visited": ["home_orbit", "moon_orbit"]}
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if legacy_file != null:
		legacy_file.store_string(JSON.stringify(legacy_payload))
		legacy_file.close()
	game.call("_load_game")
	var migrated_stats: Dictionary = game.call("_ship_stats")
	var visited: Dictionary = game.get("ship_visited_bodies")
	var migrated := (game.get("ship_modules") as Dictionary).size() == 9 and bool((game.get("ship_modules") as Dictionary).values().has("boarding_pod")) and bool((game.get("ship_modules") as Dictionary).values().has("orbital_scanner")) and int(game.get("ship_fuel")) == 5 and int(migrated_stats.get("mass", 0)) == 31 and int(migrated_stats.get("thrust", 0)) == 36 and str(game.get("ship_current_body_id")) == "moon_orbit" and bool(visited.get("moon_orbit", false))
	var upgraded_save := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var upgraded_payload: Variant = JSON.parse_string(upgraded_save.get_as_text()) if upgraded_save != null else {}
	if upgraded_save != null:
		upgraded_save.close()
	migrated = migrated and upgraded_payload is Dictionary and int(upgraded_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION
	_restore_city_test_save(old_save)
	game.queue_free()
	await process_frame
	return _expect(rescued and travel_ready and arrived and survey_ready and surveyed and capsule_ready and mining_ok and saved_ok and loaded_ok and returned_to_cave and return_route_ready and returned_home and migrated, "Update 0.124 should turn the Guardian's rescue ship into a safe moon survey/landing route, preserve cave return location and migrate the exact v60 rescue design (%s/%s/%s/%s/%s/%s/%s/%s/%s/%s/%s/%s)." % [rescued, travel_ready, arrived, survey_ready, surveyed, capsule_ready, mining_ok, saved_ok, loaded_ok, returned_to_cave, return_route_ready, migrated])
