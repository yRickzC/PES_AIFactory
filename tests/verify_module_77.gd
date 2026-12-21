extends "res://tests/verify_module_76.gd"

const MobileGameUI = preload("res://scripts/game_ui.gd")
const TouchLayout = preload("res://scripts/game_ui_layout.gd")


func _verify_core_47() -> bool:
	var previous_save := _read_city_test_save()
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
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
	var eat_key := InputEventKey.new()
	eat_key.pressed = true
	eat_key.keycode = KEY_N
	game.call("_input", eat_key)
	var food_shortcut_preserved := not bool(game.get("ship_routes_open"))
	game.call("_damage_boss", 1)
	var ship_modules: Dictionary = game.get("ship_modules")
	var ship_stats: Dictionary = game.call("_ship_stats")
	var reward_ok := bool(game.get("boss_defeated")) and bool(game.get("orbital_survey_unlocked")) and bool(game.get("ship_orbital")) and ship_modules.size() == 9 and int(game.get("ship_fuel")) == 5 and bool(ship_stats.get("ready", false)) and int(ship_stats.get("mass", 0)) == 31 and int(ship_stats.get("thrust", 0)) == 36 and int(ship_stats.get("capacity", 0)) == 8 and ship_modules.values().has("boarding_pod") and ship_modules.values().has("orbital_scanner")
	var repeated_reward_blocked := not bool(game.call("_try_grant_guardian_rescue_ship")) and (game.get("ship_modules") as Dictionary).size() == 9 and int(game.get("ship_fuel")) == 5

	var mobile_ui: Node = MobileGameUI.new()
	root.add_child(mobile_ui)
	mobile_ui.call("setup", game, true)
	game.set("game_ui", mobile_ui)
	mobile_ui.action_requested.connect(Callable(game, "_on_mobile_action"))
	var action_buttons: Dictionary = mobile_ui.get("_action_buttons")
	var routes_button: Button = action_buttons.get("routes")
	var route_icon_ok := routes_button != null and routes_button.text.is_empty() and routes_button.icon != null and routes_button.tooltip_text == "Rotas orbitais" and routes_button.custom_minimum_size.y >= 44.0 and action_buttons.size() == 8
	routes_button.emit_signal("pressed")
	var mobile_route_ok := bool(game.get("ship_routes_open")) and not (mobile_ui.get("_action_pad") as Control).visible
	game.call("_close_ship_routes")
	mobile_route_ok = mobile_route_ok and (mobile_ui.get("_action_pad") as Control).visible
	var route_key := InputEventKey.new()
	route_key.pressed = true
	route_key.keycode = KEY_N
	game.call("_input", route_key)
	var desktop_route_ok := bool(game.get("ship_routes_open"))
	var mobile_bounds_ok := true
	var touch_sizes: Array[Vector2] = [Vector2(320.0, 568.0), Vector2(390.0, 844.0), Vector2(480.0, 320.0)]
	for viewport_size in touch_sizes:
		var layout: Dictionary = TouchLayout.calculate(viewport_size, true)
		var actions_rect: Rect2 = layout["actions"]
		var action_size: Vector2 = layout["action_button_size"]
		mobile_bounds_ok = mobile_bounds_ok and actions_rect.position.x >= 0.0 and actions_rect.position.y >= 0.0 and actions_rect.end.x <= viewport_size.x and actions_rect.end.y <= viewport_size.y and action_size.y >= 44.0

	game.call("_close_ship_routes")
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var payload: Variant = JSON.parse_string(save_file.get_as_text()) if save_file != null else null
	if save_file != null:
		save_file.close()
	var saved_design: Dictionary = payload.get("ship_design", {}) if payload is Dictionary else {}
	var saved_ship_ok: bool = payload is Dictionary and bool(payload.get("orbital_survey_unlocked", false)) and saved_design.get("modules", []).size() == 9 and int(saved_design.get("fuel", 0)) == 5 and bool(saved_design.get("orbital", false))

	var legacy_payload: Dictionary = payload.duplicate(true) if payload is Dictionary else {}
	legacy_payload["save_version"] = 58
	legacy_payload["boss_defeated"] = true
	legacy_payload["boss_hp"] = 0
	legacy_payload["orbital_survey_unlocked"] = false
	legacy_payload["ship_design"] = {"modules": [], "finishes": [], "crew": [], "fuel": 0, "orbital": false}
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if legacy_file != null:
		legacy_file.store_string(JSON.stringify(legacy_payload))
		legacy_file.close()
	game.call("_load_game")
	var migrated_modules: Dictionary = game.get("ship_modules")
	var legacy_stats: Dictionary = game.call("_ship_stats")
	var legacy_migration_ok := bool(game.get("boss_defeated")) and bool(game.get("orbital_survey_unlocked")) and bool(game.get("ship_orbital")) and migrated_modules.size() == 9 and int(game.get("ship_fuel")) == 5 and migrated_modules.values().has("boarding_pod") and migrated_modules.values().has("orbital_scanner") and bool(legacy_stats.get("ready", false))

	var industrial: Node = MAIN_SCENE.instantiate()
	root.add_child(industrial)
	await process_frame
	industrial.set_process(false)
	industrial.set("orbital_survey_unlocked", false)
	industrial.set("ship_modules", {})
	industrial.set("ship_fuel", 0)
	industrial.call("_ensure_ship_routes_open")
	var route_hint_ok := not bool(industrial.get("ship_routes_open")) and str(industrial.get("status_message")).contains("Guardião")
	industrial.set("ship_modules", {Vector2i.ZERO: "core", Vector2i.RIGHT: "hull"})
	industrial.set("ship_fuel", 2)
	industrial.set("boss_hp", 1)
	industrial.call("_damage_boss", 1)
	var industrial_preserved := not bool(industrial.get("orbital_survey_unlocked")) and not bool(industrial.get("ship_orbital")) and int(industrial.get("ship_fuel")) == 2 and (industrial.get("ship_modules") as Dictionary).size() == 2

	_restore_city_test_save(previous_save)
	mobile_ui.queue_free()
	game.queue_free()
	industrial.queue_free()
	await process_frame
	return _expect(food_shortcut_preserved and reward_ok and repeated_reward_blocked and route_icon_ok and mobile_route_ok and desktop_route_ok and mobile_bounds_ok and saved_ship_ok and legacy_migration_ok and route_hint_ok and industrial_preserved, "Update 0.114/0.124 should make the cave boss unlock a survey-ready rescue ship, preserve industrial routes, migrate old saves and expose orbital controls on touch and desktop (food=%s reward=%s repeat=%s icon=%s mobile=%s desktop=%s bounds=%s save=%s legacy=%s hint=%s preserve=%s)." % [food_shortcut_preserved, reward_ok, repeated_reward_blocked, route_icon_ok, mobile_route_ok, desktop_route_ok, mobile_bounds_ok, saved_ship_ok, legacy_migration_ok, route_hint_ok, industrial_preserved])
