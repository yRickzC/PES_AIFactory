extends "res://tests/verify_module_47.gd"


func _verify_core_18() -> bool:
	var game: Node = await _city_test_game()
	var old_save := _read_city_test_save()
	game.set("inventory", {"steel_plate": 11, "wood": 4, "circuit": 4, "aluminum_plate": 1})
	game.set("ship_modules", {Vector2i.ZERO: "core"})
	(game.get("ship_crew") as Array).clear()
	game.set("ship_orbital", false)
	game.set("orbital_survey_unlocked", true)
	game.call("_build_ship_module", Vector2i(1, 0), "crew_quarters")
	game.call("_build_ship_module", Vector2i(2, 0), "orbital_foundry")
	game.call("_build_ship_module", Vector2i(1, 1), "hydroponics")
	game.call("_build_ship_module", Vector2i(0, 1), "crew_quarters")
	game.call("_build_ship_module", Vector2i(2, 1), "cargo_hold")
	var stats: Dictionary = game.call("_ship_stats")
	var modules_ok: bool = int(stats["counts"].get("crew_quarters", 0)) == 2 and int(stats["counts"].get("hydroponics", 0)) == 1 and int(stats["counts"].get("orbital_foundry", 0)) == 1 and int(stats["counts"].get("cargo_hold", 0)) == 1 and int(stats["mass"]) == 28
	var player: Node2D = game.get("player")
	var farmer := {"id": "farmer_crew_test", "name": "Tavi", "role": "farmer", "species_name": "Mori", "position": player.global_position, "request_state": "complete", "relationship": 20, "hostile": false, "threatened": false, "job_building_cell": Vector2i(-1, -1)}
	var farmer_duplicate := farmer.duplicate(true)
	farmer_duplicate["id"] = "farmer_duplicate_test"
	var blacksmith := {"id": "smith_crew_test_2", "name": "Mira", "role": "blacksmith", "species_name": "Liri", "position": player.global_position, "request_state": "complete", "relationship": 20, "hostile": false, "threatened": false, "job_building_cell": Vector2i(-1, -1)}
	game.set("villagers", {"farmer_crew_test": farmer, "farmer_duplicate_test": farmer_duplicate, "smith_crew_test_2": blacksmith})
	var panel: Node = game.get("game_ui").get("_npc_panel")
	var actions: Array[String] = []
	panel.connect("action_requested", func(action: String): actions.append(action))
	panel.call("open", farmer, "", str(game.call("_villager_ship_crew_status", "farmer_crew_test")))
	var crew_button: Button = panel.get("_crew_button")
	crew_button.emit_signal("pressed")
	var farmer_action_ok := bool(crew_button.visible) and not bool(crew_button.disabled) and actions == ["npc_crew:farmer_crew_test"]
	if farmer_action_ok:
		game.call("_on_mobile_action", actions[0])
	var farmer_recruited := _crew_has_role(game.get("ship_crew"), "farmer") and not (game.get("villagers") as Dictionary).has("farmer_crew_test")
	var duplicate_blocked := not str(game.call("_villager_ship_crew_status", "farmer_duplicate_test")).begins_with("Pronto:")
	actions.clear()
	panel.call("open", blacksmith, "", str(game.call("_villager_ship_crew_status", "smith_crew_test_2")))
	crew_button.emit_signal("pressed")
	var smith_action_ok := bool(crew_button.visible) and not bool(crew_button.disabled) and actions == ["npc_crew:smith_crew_test_2"]
	if smith_action_ok:
		game.call("_on_mobile_action", actions[0])
	var crew: Array = game.get("ship_crew")
	var both_crew := crew.size() == 2 and _crew_has_role(crew, "farmer") and _crew_has_role(crew, "blacksmith")
	var summary: String = game.call("_ship_foundry_work_summary")
	var summary_ok := summary.contains("Tavi (fazendeiro)") and summary.contains("Mira (ferreiro)")
	game.set("ship_orbital", true)
	game.set("ship_cargo", {"crop_seed": 1})
	game.set("ship_hydroponics_progress", 89.0)
	game.call("_advance_ship_hydroponics", 1.0)
	var hydroponics_payload: Dictionary = game.get("ship_cargo")
	var harvest_ok := int(hydroponics_payload.get("crop_seed", 0)) == 1 and int(hydroponics_payload.get("field_food", 0)) == 2 and is_zero_approx(float(game.get("ship_hydroponics_progress")))
	game.set("ship_cargo", {"crop_seed": 1, "wood": 23})
	game.set("ship_hydroponics_progress", 12.0)
	game.call("_advance_ship_hydroponics", 90.0)
	var full_hold_paused := is_equal_approx(float(game.get("ship_hydroponics_progress")), 12.0) and int((game.get("ship_cargo") as Dictionary).get("field_food", 0)) == 0
	game.set("ship_cargo", {"crop_seed": 1, "wood": 21})
	game.set("ship_hydroponics_progress", 89.0)
	game.call("_advance_ship_hydroponics", 1.0)
	var capacity_ok := int(game.call("_ship_cargo_unit_count")) == 24 and int((game.get("ship_cargo") as Dictionary).get("field_food", 0)) == 2
	var farmer_index := -1
	for index in range(crew.size()):
		if str(crew[index].get("role", "")) == "farmer":
			farmer_index = index
			break
	var farmer_member: Dictionary = crew[farmer_index].duplicate(true) if farmer_index >= 0 else {}
	if farmer_index >= 0:
		crew.remove_at(farmer_index)
	game.set("ship_cargo", {"crop_seed": 1})
	game.set("ship_hydroponics_progress", 10.0)
	game.call("_advance_ship_hydroponics", 90.0)
	var paused_without_farmer := is_equal_approx(float(game.get("ship_hydroponics_progress")), 10.0) and int((game.get("ship_cargo") as Dictionary).get("field_food", 0)) == 0
	crew.append(farmer_member)
	game.set("ship_hydroponics_progress", 17.5)
	game.set("ship_foundry_progress", 1.4)
	game.set("ship_cargo", {"crop_seed": 1, "iron_ore": 1, "carbon_ore": 1})
	game.call("_save_game")
	var save_payload: Dictionary = JSON.parse_string(str(_read_city_test_save().get("contents", "{}")))
	var saved_ship: Dictionary = save_payload.get("ship_design", {})
	var save_ok: bool = int(save_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and (saved_ship.get("crew", []) as Array).size() == 2 and is_equal_approx(float(saved_ship.get("hydroponics_progress", 0.0)), 17.5)
	game.set("ship_hydroponics_progress", 0.0)
	(game.get("ship_crew") as Array).clear()
	game.call("_load_game")
	var current_load_ok := (game.get("ship_crew") as Array).size() == 2 and is_equal_approx(float(game.get("ship_hydroponics_progress")), 17.5) and is_equal_approx(float(game.get("ship_foundry_progress")), 1.4)
	var legacy_payload: Dictionary = save_payload.duplicate(true)
	legacy_payload["save_version"] = 45
	var legacy_ship: Dictionary = saved_ship.duplicate(true)
	var legacy_crew: Array = []
	for member_variant in legacy_ship.get("crew", []):
		if str(member_variant.get("role", "")) == "blacksmith":
			legacy_crew.append(member_variant)
	legacy_ship["crew"] = legacy_crew
	legacy_ship.erase("hydroponics_progress")
	legacy_ship["modules"] = (legacy_ship.get("modules", []) as Array).filter(func(row: Dictionary): return str(row.get("kind", "")) != "hydroponics")
	legacy_payload["ship_design"] = legacy_ship
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if save_file != null:
		save_file.store_string(JSON.stringify(legacy_payload))
		save_file.close()
	game.call("_load_game")
	var legacy_load_ok := (game.get("ship_crew") as Array).size() == 1 and _crew_has_role(game.get("ship_crew"), "blacksmith") and is_zero_approx(float(game.get("ship_hydroponics_progress"))) and is_equal_approx(float(game.get("ship_foundry_progress")), 1.4)
	_restore_city_test_save(old_save)
	game.queue_free()
	return _expect(modules_ok and farmer_action_ok and farmer_recruited and duplicate_blocked and smith_action_ok and both_crew and summary_ok and harvest_ok and full_hold_paused and capacity_ok and paused_without_farmer and save_ok and current_load_ok and legacy_load_ok, "The ship should recruit one farmer and blacksmith, run hydroponics only with a farmer and cargo space, and preserve both crew roles across v46 and v45 loads.")


func _crew_has_role(crew: Array, role: String) -> bool:
	for member_variant in crew:
		if str(member_variant.get("role", "")) == role:
			return true
	return false
