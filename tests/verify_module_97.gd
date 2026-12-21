extends "res://tests/verify_module_96.gd"

const WorldEventsPanelTest = preload("res://scripts/world_events_panel.gd")


func _verify_core_66() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var villager_id := "npc_coercion_escape_test"
	var villager := {
		"id": villager_id,
		"name": "Mira",
		"role": "blacksmith",
		"position": Vector2(320.0, 288.0),
		"coerced": true,
		"relationship": -35,
		"job_building_cell": Vector2i(4, 5),
	}
	game.set("world_seed", 91357)
	game.set("world_day_count", 3)
	game.set("village_name", "Arvoredo")
	game.set("village_center", Vector2i(10, 9))
	game.set("village_reputation", 30)
	game.set("city_integrity", 80)
	game.set("villagers", {villager_id: villager})
	game.set("city_buildings", {Vector2i(4, 4): {"kind": "home", "resident_id": villager_id}})
	game.set("world_event_history", [])
	game.set("world_event_sequence", 0)
	game.call("_record_coercion_escape_event", villager_id, villager)
	var no_false_event := (game.call("_get_world_event_history") as Array).is_empty()
	game.call("_escape_coerced_villager", villager_id, villager)
	var escaped: Dictionary = (game.get("villagers") as Dictionary).get(villager_id, {})
	var events: Array = game.call("_get_world_event_history")
	var event: Dictionary = events[0] if not events.is_empty() else {}
	var escape_ok := events.size() == 1 and str(event.get("type", "")) == "villager_sabotage" and str(event.get("source_key", "")) == "coercion_escape:%s" % villager_id and str(event.get("villager_id", "")) == villager_id and str(event.get("result_code", "")) == "villager_escape_sabotage"
	escape_ok = escape_ok and str(event.get("state", "")) == "resolved" and str(event.get("location", "")) == "Arvoredo" and (event.get("participants", []) as Array).has("Mira") and str(event.get("cause", "")).contains("blacksmith")
	escape_ok = escape_ok and bool(escaped.get("hostile", false)) and bool(escaped.get("coercion_escaped", false)) and game.get("village_reputation") == 20 and game.get("city_integrity") == 68

	var panel: Control = WorldEventsPanelTest.new()
	root.add_child(panel)
	panel.call("setup", game, false)
	panel.call("refresh", game)
	var visible_in_diary := _node_text_contains(panel, "Fuga e sabotagem na vila") and _node_text_contains(panel, "Mira fugiu") and _node_text_contains(panel, "integridade da cidade em 12")
	var serialized: Dictionary = game.call("_serialize_world_events")
	var sequence_before := int(game.get("world_event_sequence"))
	game.call("_record_coercion_escape_event", villager_id, escaped)
	var dedupe_ok := (game.call("_get_world_event_history") as Array).size() == 1 and int(game.get("world_event_sequence")) == sequence_before
	game.call("_deserialize_world_events", {"world_events": serialized})
	game.call("_record_coercion_escape_event", villager_id, escaped)
	var restored_events: Array = game.call("_get_world_event_history")
	var save_ok := restored_events.size() == 1 and str(restored_events[0].get("result_code", "")) == "villager_escape_sabotage" and str(restored_events[0].get("villager_id", "")) == villager_id
	panel.queue_free()
	game.queue_free()
	return _expect(no_false_event and escape_ok and visible_in_diary and dedupe_ok and save_ok, "Update 0.136 should record a coerced resident's real escape and city sabotage once, show the NPC and cause in the events diary, and preserve it through event serialization (%s)." % str({"no_false_event": no_false_event, "event": escape_ok, "diary": visible_in_diary, "dedupe": dedupe_ok, "save": save_ok}))


func _node_text_contains(node: Node, phrase: String) -> bool:
	if node is Label and str((node as Label).text).contains(phrase):
		return true
	for child in node.get_children():
		if _node_text_contains(child, phrase):
			return true
	return false
