extends "res://tests/verify_module_48.gd"


func _verify_core_19() -> bool:
	var old_save := _read_city_test_save()
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("world_day_count", 0)
	game.set("world_clock", 0.0)
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "belt_orbit")
	game.set("ship_modules", _interception_test_modules())
	game.set("ship_fuel", 4)
	game.set("ship_cargo", {"iron_plate": 3})
	game.set("ship_cargo_inspection_log", [])
	game.set("world_event_history", [])
	game.set("world_event_sequence", 0)
	game.set("wild_creatures", {})
	game.set("village_raid", {"state": "locked"})
	var local_route_id := str((game.call("_local_cargo_route") as Dictionary).get("id", ""))
	var vessel: Dictionary = game.call("_active_cargo_ship")
	game.set("ship_current_body_id", str(vessel.get("body_id", "belt_orbit")))
	var return_reserve := int(game.call("_ship_minimum_return_fuel", str(vessel.get("body_id", "belt_orbit"))))
	var attack_fuel := return_reserve + 3
	var fuel_plan_ok := attack_fuel <= int((game.call("_ship_stats")["capacity"]))
	game.set("ship_fuel", attack_fuel)
	game.call("_advance_world_events", 0.1)
	var events: Array = game.call("_get_world_event_history")
	var shipment_id := ""
	var original_manifest := 0
	var legacy_event: Dictionary = {}
	for row_variant in events:
		if str(row_variant.get("type", "")) == "cargo_sighting" and str(row_variant.get("route_id", "")) == local_route_id:
			shipment_id = str(row_variant.get("shipment_id", ""))
			original_manifest = int((row_variant.get("manifest", {}) as Dictionary).get("iron_plate", 0))
			legacy_event = (row_variant as Dictionary).duplicate(true)
	legacy_event.erase("original_manifest")
	var event_created := not shipment_id.is_empty() and original_manifest >= 2
	var no_cannon_blocked := false
	var no_ammo: Dictionary = {}
	var no_fuel: Dictionary = {}
	if event_created:
		var modules_without_weapons: Dictionary = _interception_test_modules()
		modules_without_weapons.erase(Vector2i(3, 1))
		game.set("ship_modules", modules_without_weapons)
		var blocked: Dictionary = game.call("_cargo_interception_status", shipment_id)
		no_cannon_blocked = not bool(blocked.get("ready", true)) and str(blocked.get("message", "")).contains("canhão")
		game.set("ship_modules", _interception_test_modules())
		game.set("ship_cargo", {})
		no_ammo = game.call("_cargo_interception_status", shipment_id)
		game.set("ship_cargo", {"iron_plate": 3})
		game.set("ship_fuel", return_reserve)
		no_fuel = game.call("_cargo_interception_status", shipment_id)
		game.set("ship_fuel", attack_fuel)
	var ui: Node = game.get("game_ui")
	ui.call("toggle_events")
	var panel: Node = ui.get("_events_panel")
	var cards: Node = panel.get("_cards")
	var attack_button: Button
	for card in cards.get_children():
		if card.get_child_count() == 0:
			continue
		var content: Node = card.get_child(0)
		if content.get_child_count() == 0 or not str((content.get_child(0) as Label).text).begins_with("Cargueiro em rota"):
			continue
		for child in content.get_children():
			if child is Button and str(child.text).begins_with("Disparar canhão"):
				attack_button = child
	var ui_attack_ok := attack_button != null and not attack_button.disabled
	if ui_attack_ok:
		attack_button.emit_signal("pressed")
	ui.call("close_modal")
	var shots_after_ui := 0
	if event_created:
		var current_events: Array = game.call("_get_world_event_history")
		for row_variant in current_events:
			if str(row_variant.get("shipment_id", "")) == shipment_id:
				shots_after_ui = int(row_variant.get("shots_fired", 0))
	var ui_hit_ok := ui_attack_ok and shots_after_ui == 1
	var direct_hits := 0
	var local_event := _cargo_event_for_shipment(game.call("_get_world_event_history"), shipment_id)
	while event_created and direct_hits < 3 and int(local_event.get("combat_hull", 3)) > 0:
		if not bool(game.call("_attack_cargo_shipment", shipment_id)):
			break
		direct_hits += 1
	var combat_events: Array = game.call("_get_world_event_history")
	var combat_event: Dictionary = _cargo_event_for_shipment(combat_events, shipment_id)
	var combat_ok := int(combat_event.get("combat_hull", 3)) == 0 and int(combat_event.get("shots_fired", 0)) == 3 and int(game.get("ship_fuel")) == return_reserve and int((game.get("ship_cargo") as Dictionary).get("iron_plate", 0)) == 0 and bool(game.call("_active_cargo_ship").get("disabled", false))
	var missing_pod_blocked: bool = false
	if event_created:
		var without_pod: Dictionary = _interception_test_modules()
		without_pod.erase(Vector2i(4, 1))
		game.set("ship_modules", without_pod)
		var pod_status: Dictionary = game.call("_cargo_boarding_status", shipment_id)
		missing_pod_blocked = not bool(pod_status.get("ready", true)) and str(pod_status.get("message", "")).contains("cápsula")
		game.set("ship_modules", _interception_test_modules())
		game.set("ship_cargo", {"wood": 23})
		game.set("shipyard_open", true)
	var first_sack_ok := false
	if event_created:
		var boarding_status: Dictionary = game.call("_cargo_boarding_status", shipment_id)
		var boarded := bool(game.call("_board_cargo_shipment", shipment_id))
		var after_first_sack: Array = game.call("_get_world_event_history")
		var partial_event: Dictionary = _cargo_event_for_shipment(after_first_sack, shipment_id)
		var cargo_after_first: Dictionary = game.get("ship_cargo")
		first_sack_ok = bool(boarding_status.get("ready", false)) and boarded and int(cargo_after_first.get("wood", 0)) == 23 and int(cargo_after_first.get("iron_plate", 0)) == 1 and int(game.call("_ship_cargo_unit_count")) == 24 and int((partial_event.get("manifest", {}) as Dictionary).get("iron_plate", 0)) == original_manifest - 1 and str(partial_event.get("state", "")) == "active"
	var repeat_sacks_ok := true
	var retries := 0
	while event_created and retries < 6:
		var current: Array = game.call("_get_world_event_history")
		var current_event: Dictionary = _cargo_event_for_shipment(current, shipment_id)
		if str(current_event.get("state", "")) == "resolved":
			break
		var cargo: Dictionary = game.get("ship_cargo")
		if int(cargo.get("wood", 0)) > 0:
			game.call("_transfer_item_from_ship", "wood")
		var before_remaining := int((current_event.get("manifest", {}) as Dictionary).get("iron_plate", 0))
		if not bool(game.call("_board_cargo_shipment", shipment_id)):
			repeat_sacks_ok = false
			break
		var after: Array = game.call("_get_world_event_history")
		var after_event: Dictionary = _cargo_event_for_shipment(after, shipment_id)
		var after_remaining := int((after_event.get("manifest", {}) as Dictionary).get("iron_plate", 0))
		if int(game.call("_ship_cargo_unit_count")) > 24 or after_remaining >= before_remaining:
			repeat_sacks_ok = false
			break
		retries += 1
	var final_events: Array = game.call("_get_world_event_history")
	var final_event: Dictionary = _cargo_event_for_shipment(final_events, shipment_id)
	var intercepted_vessel: Dictionary = game.call("_active_cargo_ship")
	var outcome_ok := str(final_event.get("state", "")) == "resolved" and str(final_event.get("result_code", "")) == "cargo_intercepted" and str(final_event.get("destination_body_id", "")).length() > 0 and int(game.call("_ship_cargo_unit_count")) <= 24 and not bool(intercepted_vessel.get("loaded", true)) and bool(intercepted_vessel.get("intercepted", false))
	game.call("_save_game")
	var save_payload: Dictionary = JSON.parse_string(str(_read_city_test_save().get("contents", "{}")))
	var saved_ship: Dictionary = save_payload.get("ship_design", {})
	var saved_world_events: Dictionary = save_payload.get("world_events", {})
	var saved_history: Array = saved_world_events.get("history", [])
	var saved_event: Dictionary = _cargo_event_for_shipment(saved_history, shipment_id)
	var saved_cannon := false
	for module_variant in saved_ship.get("modules", []):
		if str(module_variant.get("kind", "")) == "ship_cannon":
			saved_cannon = true
	var save_ok := int(save_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and saved_cannon and str(saved_event.get("result_code", "")) == "cargo_intercepted"
	game.set("world_event_history", [])
	(game.get("ship_modules") as Dictionary).clear()
	game.call("_load_game")
	var loaded_events: Array = game.call("_get_world_event_history")
	var loaded_event: Dictionary = _cargo_event_for_shipment(loaded_events, shipment_id)
	var load_v47_ok := int((game.call("_ship_stats")["counts"] as Dictionary).get("ship_cannon", 0)) == 1 and str(loaded_event.get("result_code", "")) == "cargo_intercepted" and bool(game.call("_active_cargo_ship").get("intercepted", false))
	var legacy_payload: Dictionary = save_payload.duplicate(true)
	legacy_payload["save_version"] = 46
	var legacy_ship: Dictionary = saved_ship.duplicate(true)
	legacy_ship["modules"] = (legacy_ship.get("modules", []) as Array).filter(func(row: Dictionary): return not ["ship_cannon", "boarding_pod"].has(str(row.get("kind", ""))))
	legacy_payload["ship_design"] = legacy_ship
	legacy_payload["world_events"] = {"sequence": 1, "history": [legacy_event] if not legacy_event.is_empty() else []}
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if save_file != null:
		save_file.store_string(JSON.stringify(legacy_payload))
		save_file.close()
	game.call("_load_game")
	var legacy_events: Array = game.call("_get_world_event_history")
	var loaded_legacy_event: Dictionary = _cargo_event_for_shipment(legacy_events, shipment_id)
	var load_v46_ok := int((game.call("_ship_stats")["counts"] as Dictionary).get("ship_cannon", 0)) == 0 and str(loaded_legacy_event.get("state", "")) == "active" and not bool(game.call("_active_cargo_ship").get("intercepted", false)) and bool(game.call("_active_cargo_ship").get("loaded", false))
	_restore_city_test_save(old_save)
	game.queue_free()
	return _expect(event_created and fuel_plan_ok and no_cannon_blocked and not bool(no_ammo.get("ready", true)) and not bool(no_fuel.get("ready", true)) and ui_hit_ok and direct_hits == 2 and combat_ok and missing_pod_blocked and first_sack_ok and repeat_sacks_ok and outcome_ok and save_ok and load_v47_ok and load_v46_ok, "Cargo interception should use a craftable cannon and boarding pod, spend iron plates and only fuel above the calculated return reserve, transfer available cargo space and persist the lost shipment through v47 while loading v46 saves.")


func _cargo_event_for_shipment(events: Array, shipment_id: String) -> Dictionary:
	for event_variant in events:
		if event_variant is Dictionary and str(event_variant.get("shipment_id", "")) == shipment_id:
			return event_variant
	return {}


func _interception_test_modules() -> Dictionary:
	return {
		Vector2i(0, 0): "core",
		Vector2i(1, 0): "hull",
		Vector2i(2, 0): "engine",
		Vector2i(3, 0): "engine",
		Vector2i(4, 0): "engine",
		Vector2i(5, 0): "engine",
		Vector2i(0, 1): "tank",
		Vector2i(1, 1): "tank",
		Vector2i(2, 1): "cargo_hold",
		Vector2i(3, 1): "ship_cannon",
		Vector2i(4, 1): "boarding_pod",
	}
