extends "res://tests/verify_module_56.gd"


func _verify_core_27() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("world_seed", 84273)
	game.set("world_day_count", 0)
	game.set("world_clock", 0.0)
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "dry_orbit")
	game.set("orbital_outpost_open", true)
	var no_event_view: Dictionary = game.call("_outpost_signal_game_view")
	var no_event_blocked: bool = not bool(no_event_view.get("can_start", true)) and str(no_event_view.get("status", "")) == "unavailable"
	game.set("world_clock", 121.0)
	game.set("world_event_history", [])
	game.set("world_event_sequence", 0)
	game.call("_sync_cargo_sighting")
	var events: Array = game.call("_get_world_event_history")
	var event: Dictionary = {}
	for row_variant in events:
		if row_variant is Dictionary and str(row_variant.get("type", "")) == "cargo_sighting" and str(row_variant.get("body_id", "")) == "dry_orbit":
			event = row_variant
			break
	var shipment_id := str(event.get("shipment_id", ""))
	game.call("_ensure_orbital_outpost_ui")
	var outpost_ui: Node = game.get("orbital_outpost_ui")
	outpost_ui.call("open")
	var ui_cards: Array = outpost_ui.get("_signal_cards")
	var start_button: Button = outpost_ui.get("_signal_start_button")
	var ui_ready: bool = ui_cards.size() == 8 and not start_button.disabled
	start_button.emit_signal("pressed")
	var games: Dictionary = game.get("orbital_outpost_signal_games")
	var state: Dictionary = games.get(shipment_id, {})
	var cards: Array = state.get("cards", [])
	var event_ready: bool = not shipment_id.is_empty() and str(event.get("type", "")) == "cargo_sighting" and bool(event.get("loaded", true))
	var board_valid: bool = cards.size() == 8 and str(state.get("status", "")) == "playing" and (cards == game.call("_outpost_signal_card_items", event))
	var pairs: Dictionary = {}
	for card_index in range(cards.size()):
		var item_id := str(cards[card_index])
		pairs[item_id] = (pairs.get(item_id, []) as Array)
		(pairs[item_id] as Array).append(card_index)
	var four_pairs: bool = pairs.size() == 4
	for pair_variant in pairs.values():
		four_pairs = four_pairs and (pair_variant as Array).size() == 2
	var mismatch_indices: Array[int] = []
	for left in range(cards.size()):
		for right in range(left + 1, cards.size()):
			if str(cards[left]) != str(cards[right]):
				mismatch_indices = [left, right]
				break
		if not mismatch_indices.is_empty():
			break
	if mismatch_indices.size() == 2:
		game.call("_on_orbital_outpost_action", "signal_pick_%d" % mismatch_indices[0])
		game.call("_on_orbital_outpost_action", "signal_pick_%d" % mismatch_indices[1])
	var blocked_mismatch: bool = str(game.get("orbital_outpost_signal_games").get(shipment_id, {}).get("status", "")) == "mismatch" and (game.get("orbital_outpost_signal_games").get(shipment_id, {}).get("opened", []) as Array).size() == 2
	if mismatch_indices.size() == 2:
		game.call("_on_orbital_outpost_action", "signal_pick_7")
		game.call("_on_orbital_outpost_action", "signal_hide_mismatch")
	var current_state: Dictionary = game.get("orbital_outpost_signal_games").get(shipment_id, {})
	var matched_pairs: Dictionary = {}
	for card_index in range(cards.size()):
		var item_id := str(cards[card_index])
		if not matched_pairs.has(item_id):
			matched_pairs[item_id] = card_index
		else:
			game.call("_on_orbital_outpost_action", "signal_pick_%d" % int(matched_pairs[item_id]))
			game.call("_on_orbital_outpost_action", "signal_pick_%d" % card_index)
	current_state = game.get("orbital_outpost_signal_games").get(shipment_id, {})
	var inventory: Dictionary = game.get("inventory")
	var fuel_after_win := int(inventory.get("refined_fuel", 0))
	var rumor_saved: bool = str(current_state.get("rumor_text", "")).contains("Rumor:") and (game.get("ship_cargo_inspection_log") as Array).any(func(row: Dictionary) -> bool: return str(row.get("shipment_id", "")) == shipment_id and str(row.get("rumor_source", "")) == "orbital_outpost_memory")
	var event_claimed := false
	for row_variant in game.get("world_event_history"):
		if row_variant is Dictionary and str(row_variant.get("shipment_id", "")) == shipment_id:
			event_claimed = bool(row_variant.get("outpost_memory_claimed", false))
	game.call("_on_orbital_outpost_action", "signal_start")
	var no_repeat_reward: bool = int((game.get("inventory") as Dictionary).get("refined_fuel", 0)) == fuel_after_win
	var saved_outpost: Dictionary = game.call("_serialize_orbital_outpost")
	var saved_game: Dictionary = saved_outpost.get("signal_games", {}).get(shipment_id, {})
	game.set("orbital_outpost_signal_games", {})
	game.set("latest_outpost_signal_shipment_id", "")
	game.call("_deserialize_orbital_outpost", {"orbital_outpost": saved_outpost}, 53)
	var restored: Dictionary = game.get("orbital_outpost_signal_games").get(shipment_id, {})
	var restored_ok: bool = str(restored.get("status", "")) == "complete" and bool(restored.get("reward_claimed", false)) and restored.get("matched", []).size() == 8
	game.call("_deserialize_orbital_outpost", {"orbital_outpost": saved_outpost}, 52)
	var migrated_v52: bool = (game.get("orbital_outpost_signal_games") as Dictionary).is_empty()
	var complete: bool = str(current_state.get("status", "")) == "complete" and bool(current_state.get("reward_claimed", false)) and int(current_state.get("attempts", 0)) >= 1
	var exactly_one_reward: bool = fuel_after_win == int(inventory.get("refined_fuel", 0)) and fuel_after_win >= 1
	game.queue_free()
	outpost_ui.call("close")
	return _expect(no_event_blocked and event_ready and ui_ready and board_valid and four_pairs and blocked_mismatch and complete and exactly_one_reward and rumor_saved and event_claimed and no_repeat_reward and saved_game.get("reward_claimed", false) and restored_ok and migrated_v52, "Update 0.86: no_event=%s event=%s ui=%s board=%s pairs=%s mismatch=%s complete=%s fuel=%s rumor=%s event_saved=%s once=%s saved=%s restored=%s migrated=%s." % [no_event_blocked, event_ready, ui_ready, board_valid, four_pairs, blocked_mismatch, complete, exactly_one_reward, rumor_saved, event_claimed, no_repeat_reward, saved_game.get("reward_claimed", false), restored_ok, migrated_v52])
