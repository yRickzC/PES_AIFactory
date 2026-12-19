extends "res://tests/verify_module_46.gd"


func _verify_core_17() -> bool:
	var game: Node = await _city_test_game()
	var old_save := _read_city_test_save()
	game.set("inventory", {"steel_plate": 8, "wood": 2, "circuit": 3})
	game.set("ship_modules", {Vector2i.ZERO: "core"})
	game.set("ship_crew", [])
	game.set("ship_orbital", false)
	game.set("orbital_survey_unlocked", true)
	game.call("_build_ship_module", Vector2i(1, 0), "crew_quarters")
	game.call("_build_ship_module", Vector2i(2, 0), "orbital_foundry")
	game.call("_build_ship_module", Vector2i(3, 0), "cargo_hold")
	var counts: Dictionary = game.call("_ship_stats")["counts"]
	var modules_ok := int(counts.get("crew_quarters", 0)) == 1 and int(counts.get("orbital_foundry", 0)) == 1 and int(counts.get("cargo_hold", 0)) == 1
	var player: Node2D = game.get("player")
	var blacksmith := {"id": "smith_crew_test", "name": "Mira", "role": "blacksmith", "species_name": "Liri", "position": player.global_position, "request_state": "complete", "relationship": 20, "hostile": false, "threatened": false, "job_building_cell": Vector2i(-1, -1)}
	game.set("villagers", {"smith_crew_test": blacksmith})
	var crew_status := str(game.call("_villager_ship_crew_status", "smith_crew_test"))
	var npc_panel: Node = game.get("game_ui").get("_npc_panel")
	npc_panel.call("open", blacksmith, "", crew_status)
	var crew_button: Button = npc_panel.get("_crew_button")
	var npc_actions: Array[String] = []
	npc_panel.connect("action_requested", func(action: String): npc_actions.append(action))
	crew_button.emit_signal("pressed")
	var crew_ui_ok := bool(crew_button.visible) and not bool(crew_button.disabled) and npc_actions == ["npc_crew:smith_crew_test"]
	if crew_ui_ok:
		game.call("_on_mobile_action", npc_actions[0])
	var crew: Array = game.get("ship_crew")
	var recruited := crew.size() == 1 and str(crew[0].get("id", "")) == "smith_crew_test" and not (game.get("villagers") as Dictionary).has("smith_crew_test")
	var recruited_member: Dictionary = crew[0].duplicate(true) if not crew.is_empty() else {}
	game.call("_remove_ship_module", Vector2i(1, 0))
	var cabin_protected := (game.get("ship_modules") as Dictionary).has(Vector2i(1, 0))
	game.call("_remove_ship_module", Vector2i(2, 0))
	var foundry_protected := (game.get("ship_modules") as Dictionary).has(Vector2i(2, 0))
	if not _expect(modules_ok and crew_ui_ok and recruited and cabin_protected and foundry_protected, "The ship should build connected quarters, foundry and cargo hold modules; the NPC button should recruit the selected smith once, and crew-critical modules should stay protected."):
		_restore_city_test_save(old_save)
		game.queue_free()
		return false
	game.set("ship_orbital", true)
	game.set("ship_cargo", {"iron_ore": 1, "carbon_ore": 1})
	game.set("ship_foundry_progress", 2.5)
	game.call("_advance_ship_foundry", 0.5)
	var first_batch: Dictionary = game.get("ship_cargo")
	var produced_once := int(first_batch.get("steel_plate", 0)) == 1 and not first_batch.has("iron_ore") and not first_batch.has("carbon_ore")
	game.set("ship_cargo", {"iron_ore": 1})
	game.set("ship_foundry_progress", 1.0)
	game.call("_advance_ship_foundry", 5.0)
	var paused_without_input := is_equal_approx(float(game.get("ship_foundry_progress")), 1.0) and int((game.get("ship_cargo") as Dictionary).get("iron_ore", 0)) == 1
	game.set("ship_cargo", {"iron_ore": 1, "carbon_ore": 1})
	game.call("_advance_ship_foundry", 2.0)
	var resumed_from_queue := int((game.get("ship_cargo") as Dictionary).get("steel_plate", 0)) == 1
	game.set("ship_cargo", {"iron_ore": 1, "carbon_ore": 1, "wood": 22})
	game.set("ship_foundry_progress", 0.0)
	game.call("_advance_ship_foundry", 3.0)
	var capacity_preserved: bool = int(game.call("_ship_cargo_unit_count")) == 23 and int((game.call("_ship_stats") as Dictionary).get("cargo_used", 0)) <= int((game.call("_ship_stats") as Dictionary).get("cargo_capacity", 0))
	crew.clear()
	game.set("ship_cargo", {"iron_ore": 1, "carbon_ore": 1})
	game.set("ship_foundry_progress", 1.0)
	game.call("_advance_ship_foundry", 4.0)
	var paused_progress := float(game.get("ship_foundry_progress"))
	var paused_cargo: Dictionary = game.get("ship_cargo")
	var paused_crew: Array = game.get("ship_crew")
	var paused_without_worker: bool = is_equal_approx(paused_progress, 1.0) and int(paused_cargo.get("steel_plate", 0)) == 0 and paused_crew.is_empty()
	crew.append(recruited_member)
	game.set("ship_foundry_progress", 1.4)
	game.call("_save_game")
	var save_payload: Dictionary = JSON.parse_string(str(_read_city_test_save().get("contents", "{}")))
	var saved_ship: Dictionary = save_payload.get("ship_design", {})
	var save_ok: bool = int(save_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and (saved_ship.get("crew", []) as Array).size() == 1 and is_equal_approx(float(saved_ship.get("foundry_progress", 0.0)), 1.4)
	game.set("ship_crew", [])
	game.set("ship_foundry_progress", 0.0)
	game.call("_load_game")
	var current_load_ok := (game.get("ship_crew") as Array).size() == 1 and is_equal_approx(float(game.get("ship_foundry_progress")), 1.4)
	var legacy_payload: Dictionary = save_payload.duplicate(true)
	legacy_payload["save_version"] = 44
	var legacy_ship: Dictionary = legacy_payload["ship_design"].duplicate(true)
	legacy_ship.erase("crew")
	legacy_ship.erase("foundry_progress")
	legacy_payload["ship_design"] = legacy_ship
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if save_file != null:
		save_file.store_string(JSON.stringify(legacy_payload))
		save_file.close()
	game.call("_load_game")
	var legacy_load_ok := (game.get("ship_crew") as Array).is_empty() and is_zero_approx(float(game.get("ship_foundry_progress")))
	_restore_city_test_save(old_save)
	game.queue_free()
	return _expect(produced_once and paused_without_input and resumed_from_queue and capacity_preserved and paused_without_worker and save_ok and current_load_ok and legacy_load_ok, "The orbital foundry should consume iron/carbon in three seconds, pause without inputs or a worker, keep cargo within capacity, and save/migrate its crew and progress.")
