extends "res://tests/verify_module_49.gd"


func _verify_core_20() -> bool:
	var old_save := _read_city_test_save()
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var moon_report: Dictionary = game.call("_build_orbital_survey_report", "moon_orbit")
	var repeated_moon: Dictionary = game.call("_build_orbital_survey_report", "moon_orbit")
	var arid_report: Dictionary = game.call("_build_orbital_survey_report", "dry_orbit")
	var belt_report: Dictionary = game.call("_build_orbital_survey_report", "belt_orbit")
	var signatures: Array = moon_report.get("element_signatures", [])
	var catalog_matches := not signatures.is_empty() and signatures.size() <= 6
	for signature_variant in signatures:
		var signature: Dictionary = signature_variant
		if not (game.get("periodic_element_by_id") as Dictionary).has(str(signature.get("item_id", ""))):
			catalog_matches = false
	var reports_deterministic := moon_report == repeated_moon and int(moon_report.get("profile_seed", 0)) != int(arid_report.get("profile_seed", 0))
	var profiles_distinct := str(moon_report.get("body_class", "")) == "moon" and str(arid_report.get("body_class", "")) == "arid" and bool(moon_report.get("has_surface", false)) and not bool(belt_report.get("has_surface", true)) and (belt_report.get("biomes", []) as Array).is_empty()
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "moon_orbit")
	game.set("ship_route_selected_body_id", "moon_orbit")
	game.set("ship_modules", _survey_test_modules(false))
	game.set("ship_fuel", 2)
	var missing_scanner: Dictionary = game.call("_orbital_survey_status", "moon_orbit")
	game.set("ship_modules", _survey_test_modules(true))
	game.set("ship_current_body_id", "home_orbit")
	var wrong_orbit: Dictionary = game.call("_orbital_survey_status", "moon_orbit")
	game.set("ship_current_body_id", "moon_orbit")
	var return_reserve := int(game.call("_ship_minimum_return_fuel", "moon_orbit"))
	game.set("ship_fuel", return_reserve)
	var no_spare_fuel: Dictionary = game.call("_orbital_survey_status", "moon_orbit")
	game.set("ship_fuel", return_reserve + 1)
	var ready_status: Dictionary = game.call("_orbital_survey_status", "moon_orbit")
	var scan_completed: bool = game.call("_survey_selected_orbital_body")
	var fuel_after_scan := int(game.get("ship_fuel"))
	var repeat_scan: bool = game.call("_survey_selected_orbital_body")
	var fuel_after_repeat := int(game.get("ship_fuel"))
	var recorded_after_scan := bool((game.get("surveyed_body_ids") as Dictionary).get("moon_orbit", false))
	var saved_report: Dictionary = game.call("_get_orbital_survey_report", "moon_orbit")
	var route_ui: Node = game.get("ship_route_ui")
	route_ui.call("open")
	var survey_button: Button = route_ui.get("_survey_button")
	var survey_label: Label = route_ui.get("_survey_label")
	var route_report_visible := survey_button != null and survey_button.disabled and survey_label.text.contains("LEVANTAMENTO") and survey_label.text.contains("Assinaturas:")
	(game.get("surveyed_body_ids") as Dictionary)["unknown_orbit"] = true
	var serialized_rows: Array = game.call("_serialize_orbital_body_surveys")
	var invalid_id_omitted := not serialized_rows.has("unknown_orbit") and serialized_rows.has("moon_orbit")
	game.call("_save_game")
	var save_payload: Dictionary = JSON.parse_string(str(_read_city_test_save().get("contents", "{}")))
	var save_rows: Array = save_payload.get("orbital_body_surveys", [])
	var saved_scanner := false
	for module_variant in save_payload.get("ship_design", {}).get("modules", []):
		if str(module_variant.get("kind", "")) == "orbital_scanner":
			saved_scanner = true
	var save_ok := int(save_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and save_rows.has("moon_orbit") and save_ok_has_no_unknown(save_rows) and saved_scanner
	(game.get("surveyed_body_ids") as Dictionary).clear()
	game.call("_load_game")
	var loaded_bodies: Dictionary = game.get("surveyed_body_ids")
	var loaded_scanner_count := int((game.call("_ship_stats")["counts"] as Dictionary).get("orbital_scanner", 0))
	var loaded_report: Dictionary = game.call("_get_orbital_survey_report", "moon_orbit")
	var load_v48_ok := loaded_bodies.has("moon_orbit") and loaded_scanner_count == 1 and loaded_report == saved_report
	var legacy_payload: Dictionary = save_payload.duplicate(true)
	legacy_payload["save_version"] = 47
	legacy_payload.erase("orbital_body_surveys")
	var legacy_design: Dictionary = legacy_payload.get("ship_design", {}).duplicate(true)
	legacy_design["modules"] = (legacy_design.get("modules", []) as Array).filter(func(row: Dictionary): return str(row.get("kind", "")) != "orbital_scanner")
	legacy_payload["ship_design"] = legacy_design
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if legacy_file != null:
		legacy_file.store_string(JSON.stringify(legacy_payload))
		legacy_file.close()
	game.call("_load_game")
	var legacy_bodies: Dictionary = game.get("surveyed_body_ids")
	var legacy_scanner_count := int((game.call("_ship_stats")["counts"] as Dictionary).get("orbital_scanner", 0))
	var load_v47_ok := legacy_bodies.is_empty() and legacy_scanner_count == 0
	_restore_city_test_save(old_save)
	game.queue_free()
	var status_guards := not bool(missing_scanner.get("ready", true)) and str(missing_scanner.get("message", "")).contains("scanner") and not bool(wrong_orbit.get("ready", true)) and not bool(no_spare_fuel.get("ready", true)) and bool(ready_status.get("ready", false))
	var fuel_and_idempotency := scan_completed and recorded_after_scan and not repeat_scan and fuel_after_scan == return_reserve and fuel_after_repeat == fuel_after_scan
	return _expect(reports_deterministic and profiles_distinct and catalog_matches and status_guards and fuel_and_idempotency and saved_report == moon_report and route_report_visible and invalid_id_omitted and save_ok and load_v48_ok and load_v47_ok, "Orbital surveys should reveal deterministic body profiles and catalog signatures, use one fuel beyond the safe return reserve, show reports on the route UI, persist in v54 and leave v47 saves unchanged.")


func _survey_test_modules(with_scanner: bool) -> Dictionary:
	var modules := {
		Vector2i(0, 0): "core",
		Vector2i(1, 0): "hull",
		Vector2i(2, 0): "engine",
		Vector2i(3, 0): "engine",
		Vector2i(4, 0): "engine",
		Vector2i(5, 0): "tank",
		Vector2i(6, 0): "tank",
	}
	if with_scanner:
		modules[Vector2i(7, 0)] = "orbital_scanner"
	return modules


func save_ok_has_no_unknown(rows: Array) -> bool:
	return not rows.has("unknown_orbit")
