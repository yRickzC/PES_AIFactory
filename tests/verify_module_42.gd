extends "res://tests/verify_module_41.gd"

const TestHudLayout = preload("res://scripts/game_ui_layout.gd")


func _verify_core_12() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("world_event_history", [])
	game.set("wild_creatures", {})
	game.call("_advance_world_events", 0.1)
	if not _expect((game.call("_get_world_event_history") as Array).is_empty(), "The event journal must stay empty when no wildlife, raid, or visible cargo source is active."):
		game.queue_free()
		return false
	var player: Node2D = game.get_node("Player")
	var center: Vector2 = player.global_position
	game.set("current_layer", "surface")
	game.set("wild_creatures", {
		"wolf_test": {"template": "stalker", "state": "hunting", "target_id": "deer_test", "name": "Ash Hunter", "position": center + Vector2(20.0, 0.0)},
		"deer_test": {"template": "grazer", "state": "fleeing", "health": 3, "name": "Moss Grazer", "position": center + Vector2(36.0, 0.0)}
	})
	game.call("_advance_world_events", 0.1)
	var events: Array = game.call("_get_world_event_history")
	if not _expect(events.size() == 1 and str(events[0].get("type", "")) == "wildlife_hunt" and str(events[0].get("state", "")) == "active", "A nearby real predator chase should create one active wildlife event."):
		game.queue_free()
		return false
	game.call("_advance_world_events", 0.1)
	if not _expect((game.call("_get_world_event_history") as Array).size() == 1, "A continuing hunt must not create duplicate journal entries."):
		game.queue_free()
		return false
	var wildlife: Dictionary = game.get("wild_creatures")
	var prey: Dictionary = wildlife["deer_test"]
	prey["health"] = 0
	prey["state"] = "exhausted"
	wildlife["deer_test"] = prey
	game.set("wild_creatures", wildlife)
	game.call("_advance_world_events", 0.1)
	events = game.call("_get_world_event_history")
	if not _expect(str(events[0].get("state", "")) == "resolved" and str(events[0].get("result_code", "")) == "predator_caught_prey", "The wildlife record should resolve from the actual prey outcome."):
		game.queue_free()
		return false
	var raid_cell: Vector2i = game.get("village_center")
	player.global_position = game.call("_cell_center", raid_cell)
	game.set("village_raid", {"id": "raid_test", "state": "warning", "source_dungeon_id": "dungeon_test", "target_x": raid_cell.x, "target_y": raid_cell.y, "warning_timer": 7.0})
	game.call("_advance_world_events", 0.1)
	events = game.call("_get_world_event_history")
	if not _expect(events.size() == 2 and str(events[1].get("type", "")) == "dungeon_raid" and str(events[1].get("source_key", "")) == "raid:raid_test", "A real nearby dungeon warning should record its source and target district."):
		game.queue_free()
		return false
	var raid: Dictionary = game.get("village_raid")
	raid["state"] = "repelled"
	game.set("village_raid", raid)
	game.call("_advance_world_events", 0.1)
	events = game.call("_get_world_event_history")
	if not _expect(str(events[1].get("state", "")) == "resolved" and str(events[1].get("result_code", "")) == "repelled", "The raid entry should reflect the actual defense outcome."):
		game.queue_free()
		return false
	game.set("world_clock", 0.0)
	game.set("world_day_count", 0)
	var vessel: Dictionary = game.call("_active_cargo_ship")
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", str(vessel.get("body_id", "")))
	game.call("_advance_world_events", 0.1)
	events = game.call("_get_world_event_history")
	var cargo_found := false
	for entry in events:
		if str(entry.get("type", "")) == "cargo_sighting":
			cargo_found = str(entry.get("source_key", "")).contains(str(vessel.get("shipment_id", ""))) and not (entry.get("manifest", {}) as Dictionary).is_empty()
	if not _expect(cargo_found, "A cargo sighting should use the real orbital vessel, route, and manifest."):
		game.queue_free()
		return false
	var ui: Node = game.get("game_ui")
	ui.call("toggle_events")
	if not _expect(bool(ui.call("is_modal_open")) and bool(ui.get("_events_panel").visible), "The event journal should open as a modal from the game UI."):
		game.queue_free()
		return false
	var panel: Node = ui.get("_events_panel")
	var cards: Node = panel.get("_cards")
	var cargo_content: Node = cards.get_child(0).get_child(0)
	var inspect_button: Button
	for child in cargo_content.get_children():
		if child is Button and child.text == "Inspecionar manifesto":
			inspect_button = child
			break
	if not _expect(inspect_button != null and inspect_button.text == "Inspecionar manifesto" and inspect_button.icon != null and inspect_button.tooltip_text.contains("origem e destino"), "The active cargo card should offer a real manifest inspection with an icon and a useful tooltip."):
		game.queue_free()
		return false
	inspect_button.emit_signal("pressed")
	events = game.call("_get_world_event_history")
	var cargo_inspected := false
	for entry in events:
		if str(entry.get("type", "")) == "cargo_sighting":
			cargo_inspected = bool(entry.get("inspected", false)) and str(entry.get("inspection_result", "")).contains("histórico")
	if not _expect(cargo_inspected, "Inspecting a real cargo manifest should mark the event and preserve its inspection result."):
		game.queue_free()
		return false
	ui.call("close_modal")
	if not _expect(not bool(ui.call("is_modal_open")), "The event journal should close without leaving another modal open."):
		game.queue_free()
		return false
	var serialized: Dictionary = game.call("_serialize_world_events")
	game.call("_deserialize_world_events", {"world_events": serialized})
	if not _expect((game.call("_get_world_event_history") as Array).size() == events.size(), "Event records and their sequence should survive save serialization."):
		game.queue_free()
		return false
	game.set("ship_orbital", false)
	game.call("_advance_world_events", 0.1)
	events = game.call("_get_world_event_history")
	var cargo_closed := false
	for entry in events:
		if str(entry.get("type", "")) == "cargo_sighting":
			cargo_closed = str(entry.get("state", "")) == "resolved" and str(entry.get("result_code", "")) == "sighting_ended"
	if not _expect(cargo_closed, "Leaving orbit should close the observed cargo event without changing its real route outcome."):
		game.queue_free()
		return false
	var mobile_layout: Dictionary = TestHudLayout.calculate(Vector2(320.0, 640.0), true)
	var status: Rect2 = mobile_layout["status"]
	var inventory: Rect2 = mobile_layout["inventory"]
	var events_button: Rect2 = mobile_layout["events"]
	var settings_button: Rect2 = mobile_layout["settings"]
	var help: Rect2 = mobile_layout["help"]
	var buildbar: Rect2 = mobile_layout["buildbar"]
	var narrow_nav_fits := status.end.x <= inventory.position.x and inventory.end.x <= events_button.position.x and events_button.end.x <= 320.0 and events_button.position.y == inventory.position.y and settings_button.position.x == inventory.position.x and help.position.x == events_button.position.x and settings_button.position.y == help.position.y and buildbar.position.y >= settings_button.end.y
	if not _expect(narrow_nav_fits, "Narrow mobile status and two-row icon navigation should fit without overlapping the buildbar."):
		game.queue_free()
		return false
	var responsive := TestHudLayout.responsive_layout(Vector2(1280.0, 2770.0), Vector2(390.0, 844.0), true)
	var mobile_stick: Rect2 = responsive["stick"]
	var mobile_actions: Rect2 = responsive["actions"]
	var mobile_hotbar: Rect2 = responsive["hotbar"]
	var responsive_scale := float(responsive["scale_factor"])
	if not _expect(is_equal_approx(responsive_scale, 1280.0 / 390.0) and mobile_stick.size.x >= 120.0 and mobile_actions.end.x <= 390.0 and mobile_hotbar.end.y <= mobile_actions.position.y and mobile_actions.end.y <= 845.0 and not mobile_hotbar.intersects(mobile_stick) and not mobile_hotbar.intersects(mobile_actions), "The 1280-pixel mobile canvas should render touch controls at screen size without clipping or overlap."):
		game.queue_free()
		return false
	game.queue_free()
	return true
