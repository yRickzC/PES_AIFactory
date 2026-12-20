extends "res://tests/verify_module_51.gd"

const ExpeditionWorld = preload("res://scripts/planetary_expedition_world.gd")


func _verify_core_22() -> bool:
	var old_save := _read_city_test_save()
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("world_seed", 78214)
	var report: Dictionary = game.call("_build_orbital_survey_report", "moon_orbit")
	var generator = ExpeditionWorld.new()
	var first_surface: Dictionary = generator.generate(78214, "moon_orbit", "moon", report, 80)
	var repeated_surface: Dictionary = generator.generate(78214, "moon_orbit", "moon", report, 80)
	var resources: Dictionary = first_surface.get("resources", {})
	var signatures: Dictionary = {}
	for signature_variant in report.get("element_signatures", []):
		if signature_variant is Dictionary:
			signatures[str(signature_variant.get("item_id", ""))] = true
	var deposits_match_report := not resources.is_empty()
	for deposit_variant in resources.values():
		if not signatures.has(str(deposit_variant.get("kind", ""))):
			deposits_match_report = false
	var generation_stable: bool = int(first_surface.get("size", 0)) == 80 and first_surface == repeated_surface and first_surface["terrain"].size() == 6400

	var ship_modules := _expedition_test_modules(false)
	game.set("orbital_survey_unlocked", true)
	game.set("ship_modules", ship_modules)
	game.set("ship_finishes", {})
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "home_orbit")
	game.set("ship_route_selected_body_id", "home_orbit")
	game.set("surveyed_body_ids", {"moon_orbit": true})
	var inventory: Dictionary = game.get("inventory")
	inventory["steel_plate"] = 1
	inventory["circuit"] = 1
	inventory["aluminum_plate"] = 1
	inventory["stone_pickaxe"] = 1
	inventory["refined_fuel"] = 3
	game.set("inventory", inventory)
	var launch_pad := Vector2i(50, 50)
	game.set("buildings", {launch_pad: _test_factory_building("orbital_launch_pad")})
	game.call("_open_ship_workshop", launch_pad)
	var dock_opened := bool(game.get("shipyard_open")) and bool(game.get("shipyard_docked_at_home"))
	game.call("_select_ship_module", "boarding_pod")
	game.call("_on_ship_cell_pressed", Vector2i(8, 0))
	var pod_installed := str((game.get("ship_modules") as Dictionary).get(Vector2i(8, 0), "")) == "boarding_pod"
	var orbital_state_preserved := bool(game.get("ship_orbital"))
	game.call("_close_ship_workshop")
	var dock_closed := not bool(game.get("shipyard_docked_at_home")) and bool(game.get("ship_orbital"))
	game.set("ship_current_body_id", "moon_orbit")
	game.set("ship_route_selected_body_id", "moon_orbit")
	game.call("_open_ship_workshop", launch_pad)
	var away_dock_blocked := not bool(game.get("shipyard_open")) and not bool(game.get("shipyard_docked_at_home"))
	var stats: Dictionary = game.call("_ship_stats")
	var return_reserve := int(game.call("_ship_minimum_return_fuel", "moon_orbit"))
	game.set("ship_fuel", int(stats.get("capacity", 0)))
	var no_surface: Dictionary = game.call("_planetary_expedition_status", "belt_orbit")
	var without_pod: Dictionary = (game.get("ship_modules") as Dictionary).duplicate(true)
	without_pod.erase(Vector2i(8, 0))
	game.set("ship_modules", without_pod)
	var no_capsule: Dictionary = game.call("_planetary_expedition_status", "moon_orbit")
	game.set("ship_modules", _expedition_test_modules(true))
	var no_pickaxe_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	no_pickaxe_inventory["stone_pickaxe"] = 0
	game.set("inventory", no_pickaxe_inventory)
	var no_pickaxe: Dictionary = game.call("_planetary_expedition_status", "moon_orbit")
	no_pickaxe_inventory["stone_pickaxe"] = 1
	game.set("inventory", no_pickaxe_inventory)
	game.set("ship_fuel", return_reserve + 1)
	var insufficient_fuel: Dictionary = game.call("_planetary_expedition_status", "moon_orbit")
	game.set("ship_fuel", int(stats.get("capacity", 0)))
	var ready_status: Dictionary = game.call("_planetary_expedition_status", "moon_orbit")
	game.call("_ensure_ship_routes_open")
	var route_ui: Node = game.get("ship_route_ui")
	var expedition_button: Button = route_ui.get("_expedition_button")
	var route_action_ready: bool = expedition_button.visible and not expedition_button.disabled and bool(ready_status.get("ready", false))
	expedition_button.emit_signal("pressed")
	var first_active_surface: Dictionary = game.get("planetary_expedition_surface")
	var descended: bool = bool(game.get("planetary_expedition_active")) and str(game.get("current_layer")) == "expedition" and int(first_active_surface.get("size", 0)) == 80 and bool(game.get("ship_orbital"))
	var descent_fuel_ok: bool = int(game.get("ship_fuel")) == int(stats.get("capacity", 0)) - 1
	var water_is_blocked: bool = not bool(game.call("is_walkable", _cell_center(Vector2i.ZERO)))

	var active_resources: Dictionary = first_active_surface.get("resources", {})
	var deposit_cells: Array = active_resources.keys()
	var mined_cell: Vector2i = deposit_cells[0] if not deposit_cells.is_empty() else Vector2i(-1, -1)
	var before_mining_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var mined_item := str(active_resources.get(mined_cell, {}).get("kind", ""))
	var initial_deposit_left := int(active_resources.get(mined_cell, {}).get("remaining", 0))
	game.get_node("Player").position = _cell_center(mined_cell)
	var mined: bool = game.call("_mine_cell", mined_cell) if not deposit_cells.is_empty() else false
	var after_mining_inventory: Dictionary = game.get("inventory")
	var deposit_left := int((game.get("planetary_expedition_surface").get("resources", {}).get(mined_cell, {}) as Dictionary).get("remaining", -1))
	var mined_ok := mined and int(after_mining_inventory.get(mined_item, 0)) == int(before_mining_inventory.get(mined_item, 0)) + 1 and deposit_left == initial_deposit_left - 1
	var mission_player_position: Vector2 = game.get_node("Player").position
	var home_player_position: Vector2 = game.get("planetary_expedition_home_position")
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var save_payload: Variant = JSON.parse_string(save_file.get_as_text()) if save_file != null else {}
	if save_file != null:
		save_file.close()
	var saved_expedition: Dictionary = save_payload.get("planetary_expedition", {}) if save_payload is Dictionary else {}
	var save_ok: bool = save_payload is Dictionary and int(save_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and bool(saved_expedition.get("active", false)) and str(saved_expedition.get("body_id", "")) == "moon_orbit"
	game.call("_load_game")
	var loaded_active: bool = bool(game.get("planetary_expedition_active")) and str(game.get("current_layer")) == "expedition" and game.get_node("Player").position == mission_player_position
	var loaded_deposit_left := int((game.get("planetary_expedition_surface").get("resources", {}).get(mined_cell, {}) as Dictionary).get("remaining", -1))
	var loaded_home_position: Vector2 = game.get("planetary_expedition_home_position")
	var loaded_inventory: Dictionary = game.get("inventory")
	var load_ok: bool = loaded_active and loaded_deposit_left == deposit_left and loaded_home_position == home_player_position and int(loaded_inventory.get(mined_item, 0)) == int(after_mining_inventory.get(mined_item, 0))
	var expedition_ui: Node = game.get("planetary_expedition_ui")
	var return_fuel_before := int(game.get("ship_fuel"))
	(expedition_ui.get("_return_button") as Button).emit_signal("pressed")
	var returned: bool = not bool(game.get("planetary_expedition_active")) and str(game.get("current_layer")) == "surface" and game.get_node("Player").position == home_player_position and bool(game.get("ship_orbital")) and str(game.get("ship_current_body_id")) == "moon_orbit"
	var safe_return_fuel: bool = int(game.get("ship_fuel")) == return_fuel_before - 1 and int(game.get("ship_fuel")) >= return_reserve
	game.set("planetary_expedition_body_id", "moon_orbit")
	game.call("_build_active_planetary_surface")
	var restored_deposit_left := int((game.get("planetary_expedition_surface").get("resources", {}).get(mined_cell, {}) as Dictionary).get("remaining", -1))
	var depletion_persisted: bool = restored_deposit_left == deposit_left
	game.set("planetary_expedition_body_id", "")

	var legacy_payload: Dictionary = save_payload.duplicate(true) if save_payload is Dictionary else {}
	legacy_payload["save_version"] = 50
	legacy_payload.erase("planetary_expedition")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if legacy_file != null:
		legacy_file.store_string(JSON.stringify(legacy_payload))
		legacy_file.close()
	game.call("_load_game")
	var v50_ok := not bool(game.get("planetary_expedition_active")) and str(game.get("current_layer")) == "surface" and bool(game.get("ship_orbital")) and str(game.get("ship_current_body_id")) == "moon_orbit"
	_restore_city_test_save(old_save)
	game.queue_free()
	var status_guards := not bool(no_surface.get("ready", true)) and not bool(no_pickaxe.get("ready", true)) and not bool(insufficient_fuel.get("ready", true)) and bool(ready_status.get("ready", false))
	return _expect(generation_stable and deposits_match_report and dock_opened and pod_installed and orbital_state_preserved and dock_closed and away_dock_blocked and status_guards and not bool(no_capsule.get("ready", true)) and route_action_ready and descended and descent_fuel_ok and water_is_blocked and mined_ok and save_ok and load_ok and returned and safe_return_fuel and depletion_persisted and v50_ok, "Update 0.81 should dock and refit only at home, descend to deterministic surveyed surfaces with a pickaxe and protected return fuel, preserve its data in v51 and restore v50 saves safely.")


func _expedition_test_modules(include_pod: bool) -> Dictionary:
	var modules := {
		Vector2i.ZERO: "core",
		Vector2i(1, 0): "hull",
		Vector2i(2, 0): "engine",
		Vector2i(3, 0): "engine",
		Vector2i(4, 0): "engine",
		Vector2i(5, 0): "tank",
		Vector2i(6, 0): "tank",
		Vector2i(7, 0): "orbital_scanner",
	}
	if include_pod:
		modules[Vector2i(8, 0)] = "boarding_pod"
	return modules
