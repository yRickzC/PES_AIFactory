extends "res://scripts/game_module_45.gd"

const SIGNAL_PAIR_COUNT: int = 4
const SIGNAL_CARD_COUNT: int = SIGNAL_PAIR_COUNT * 2
const SIGNAL_DECOY_ITEMS: Array[String] = ["refined_fuel", "steel_plate", "copper_wire", "circuit", "silicon"]

var orbital_outpost_signal_games: Dictionary = {}
var latest_outpost_signal_shipment_id: String = ""


func _orbital_outpost_data() -> Dictionary:
	var data: Dictionary = super._orbital_outpost_data()
	data["signal_game"] = _outpost_signal_game_view()
	return data


func _outpost_signal_event() -> Dictionary:
	if not _orbital_trade_is_open():
		return {}
	var vessel: Dictionary = _active_cargo_ship()
	var shipment_id := str(vessel.get("shipment_id", ""))
	if shipment_id.is_empty() or not bool(vessel.get("loaded", false)) or str(vessel.get("body_id", "")) != ORBITAL_OUTPOST_BODY_ID:
		return {}
	_sync_cargo_sighting()
	var event_index := _find_active_world_event("cargo:%s" % shipment_id)
	if event_index < 0:
		return {}
	var event: Dictionary = world_event_history[event_index]
	if str(event.get("type", "")) != "cargo_sighting" or (event.get("manifest", {}) as Dictionary).is_empty():
		return {}
	return event.duplicate(true)


func _outpost_signal_game_view() -> Dictionary:
	var event := _outpost_signal_event()
	var state: Dictionary = {}
	var event_available := not event.is_empty()
	if event_available:
		state = _get_or_create_outpost_signal_game(event)
	else:
		state = orbital_outpost_signal_games.get(latest_outpost_signal_shipment_id, {})
	if state.is_empty():
		return {"status": "unavailable", "status_text": "A mesa aguarda os sinais de um cargueiro carregado no estaleiro orbital.", "cards": [], "opened": [], "matched": [], "can_start": false, "can_pick": false, "can_hide": false}
	var status := str(state.get("status", "ready"))
	var matched: Array = state.get("matched", [])
	return {
		"shipment_id": str(state.get("shipment_id", "")),
		"status": status,
		"status_text": _outpost_signal_status_text(state, event_available),
		"cards": (state.get("cards", []) as Array).duplicate(true),
		"opened": (state.get("opened", []) as Array).duplicate(true),
		"matched": matched.duplicate(true),
		"pairs_found": matched.size() / 2,
		"attempts": int(state.get("attempts", 0)),
		"can_start": event_available and status == "ready" and not bool(state.get("reward_claimed", false)),
		"can_pick": status == "playing",
		"can_hide": status == "mismatch",
	}


func _outpost_signal_status_text(state: Dictionary, event_available: bool) -> String:
	var status := str(state.get("status", "ready"))
	if status == "ready":
		return "Remessa confirmada · comece a Memória do Manifesto." if event_available else "Esta remessa já partiu. A mesa aguarda outro cargueiro."
	if status == "playing":
		return "Pares %d/%d · tentativas %d" % [int((state.get("matched", []) as Array).size() / 2), SIGNAL_PAIR_COUNT, int(state.get("attempts", 0))]
	if status == "mismatch":
		return "Essas cartas não combinam. Feche-as para continuar."
	if status == "complete":
		return str(state.get("rumor_text", "Rumor registrado no computador da nave."))
	return "A partida não está disponível. Aguarde outra passagem."


func _get_or_create_outpost_signal_game(event: Dictionary) -> Dictionary:
	var shipment_id := str(event.get("shipment_id", ""))
	if shipment_id.is_empty():
		return {}
	latest_outpost_signal_shipment_id = shipment_id
	if orbital_outpost_signal_games.has(shipment_id):
		return orbital_outpost_signal_games[shipment_id]
	var cards := _outpost_signal_card_items(event)
	var state := {
		"shipment_id": shipment_id,
		"event_id": str(event.get("id", "")),
		"status": "complete" if bool(event.get("outpost_memory_claimed", false)) else "ready",
		"cards": cards,
		"opened": [],
		"matched": [],
		"attempts": 0,
		"reward_claimed": bool(event.get("outpost_memory_claimed", false)),
		"event_snapshot": _outpost_signal_event_snapshot(event),
		"rumor_text": "Rumor desta remessa já registrado." if bool(event.get("outpost_memory_claimed", false)) else "",
	}
	orbital_outpost_signal_games[shipment_id] = state
	return state


func _outpost_signal_card_items(event: Dictionary) -> Array[String]:
	var symbols: Array[String] = []
	var manifest: Dictionary = event.get("manifest", {})
	var manifest_items: Array = manifest.keys()
	manifest_items.sort()
	for item_variant in manifest_items:
		var item_id := str(item_variant)
		if not item_id.is_empty() and not symbols.has(item_id):
			symbols.append(item_id)
	for item_id in SIGNAL_DECOY_ITEMS:
		if symbols.size() >= SIGNAL_PAIR_COUNT:
			break
		if not symbols.has(item_id):
			symbols.append(item_id)
	while symbols.size() < SIGNAL_PAIR_COUNT:
		symbols.append("iron_plate" if not symbols.has("iron_plate") else "refined_fuel")
	var cards: Array[String] = []
	for symbol in symbols:
		cards.append(symbol)
		cards.append(symbol)
	var rng := RandomNumberGenerator.new()
	rng.seed = maxi(1, posmod(str(event.get("shipment_id", "")).hash(), 2147483647))
	for index in range(cards.size() - 1, 0, -1):
		var swap_index := rng.randi_range(0, index)
		var card := cards[index]
		cards[index] = cards[swap_index]
		cards[swap_index] = card
	return cards


func _outpost_signal_event_snapshot(event: Dictionary) -> Dictionary:
	var route := _local_cargo_route()
	var vessel := _active_cargo_ship()
	return {
		"event_id": str(event.get("id", "")),
		"shipment_id": str(event.get("shipment_id", "")),
		"body_id": str(event.get("body_id", ORBITAL_OUTPOST_BODY_ID)),
		"step": int(vessel.get("step", 0)),
		"manifest": (event.get("manifest", {}) as Dictionary).duplicate(true),
		"history": (event.get("history", []) as Array).duplicate(true),
		"route_id": str(route.get("id", "")),
		"ship_name": str(route.get("ship_name", "Cargueiro")),
		"origin_body_id": str(route.get("origin_body_id", "")),
		"destination_body_id": str(route.get("destination_body_id", "")),
		"origin_name": str(route.get("origin_name", "origem desconhecida")),
		"destination_name": str(route.get("destination_name", "destino desconhecido")),
		"origin_facility": str(route.get("origin_facility", "")),
		"destination_facility": str(route.get("destination_facility", "")),
		"production_chain": (event.get("production_chain", route.get("production_chain", [])) as Array).duplicate(true),
		"demand_reason": str(event.get("demand_reason", route.get("demand_reason", ""))),
	}


func _on_orbital_outpost_action(action: String) -> void:
	if action == "signal_start":
		_start_outpost_signal_game()
	elif action.begins_with("signal_pick_"):
		var index_text := action.trim_prefix("signal_pick_")
		if index_text.is_valid_int():
			_pick_outpost_signal_card(index_text.to_int())
	elif action == "signal_hide_mismatch":
		_hide_outpost_signal_mismatch()
	else:
		super._on_orbital_outpost_action(action)
		return
	if is_instance_valid(orbital_outpost_ui) and orbital_outpost_open:
		orbital_outpost_ui.call("refresh")
	_refresh_hud()


func _start_outpost_signal_game() -> void:
	var event := _outpost_signal_event()
	if event.is_empty():
		status_message = "A mesa aguarda a passagem de um cargueiro carregado."
		return
	var state := _get_or_create_outpost_signal_game(event)
	if str(state.get("status", "")) != "ready" or bool(state.get("reward_claimed", false)):
		status_message = "Esta remessa já tem uma partida iniciada ou concluída."
		return
	state["status"] = "playing"
	state["opened"] = []
	state["matched"] = []
	state["attempts"] = 0
	_store_outpost_signal_game(state)
	status_message = "Memória do Manifesto: encontre os quatro pares da carga."


func _pick_outpost_signal_card(card_index: int) -> void:
	var state := _outpost_signal_context_game()
	var cards: Array = state.get("cards", [])
	var opened: Array = state.get("opened", [])
	var matched: Array = state.get("matched", [])
	if str(state.get("status", "")) != "playing" or card_index < 0 or card_index >= cards.size() or opened.size() >= 2 or opened.has(card_index) or matched.has(card_index):
		return
	opened.append(card_index)
	if opened.size() == 2:
		state["attempts"] = int(state.get("attempts", 0)) + 1
		if str(cards[opened[0]]) == str(cards[opened[1]]):
			matched.append_array(opened)
			opened = []
			if matched.size() == SIGNAL_CARD_COUNT:
				_complete_outpost_signal_game(state)
		else:
			state["status"] = "mismatch"
	state["opened"] = opened
	state["matched"] = matched
	_store_outpost_signal_game(state)


func _hide_outpost_signal_mismatch() -> void:
	var state := _outpost_signal_context_game()
	if str(state.get("status", "")) != "mismatch":
		return
	state["opened"] = []
	state["status"] = "playing"
	_store_outpost_signal_game(state)


func _outpost_signal_context_game() -> Dictionary:
	var event := _outpost_signal_event()
	if not event.is_empty():
		return _get_or_create_outpost_signal_game(event)
	return orbital_outpost_signal_games.get(latest_outpost_signal_shipment_id, {})


func _complete_outpost_signal_game(state: Dictionary) -> void:
	var shipment_id := str(state.get("shipment_id", ""))
	if shipment_id.is_empty() or bool(state.get("reward_claimed", false)):
		return
	var snapshot: Dictionary = state.get("event_snapshot", {})
	var manifest: Dictionary = snapshot.get("manifest", {})
	if manifest.is_empty():
		state["status"] = "playing"
		state["matched"] = []
		state["opened"] = []
		status_message = "O manifesto salvo está incompleto; a partida foi reiniciada sem prêmio."
		return
	var items: Array = manifest.keys()
	items.sort()
	var item_id := str(items[0])
	var quantity := int(manifest.get(item_id, 1))
	var rumor_text := "Rumor: %s levou %d %s de %s para %s." % [str(snapshot.get("ship_name", "Cargueiro")), quantity, _item_name(item_id), str(snapshot.get("origin_name", "origem desconhecida")), str(snapshot.get("destination_name", "destino desconhecido"))]
	_record_outpost_cargo_rumor(snapshot)
	inventory["refined_fuel"] = int(inventory.get("refined_fuel", 0)) + 1
	state["status"] = "complete"
	state["reward_claimed"] = true
	state["rumor_text"] = "%s +1 combustível refinado." % rumor_text
	_mark_outpost_cargo_event_inspected(shipment_id)
	status_message = "%s Rumor e manifesto salvos no computador da nave." % str(state["rumor_text"])
	_store_outpost_signal_game(state)
	if is_instance_valid(ship_route_ui):
		ship_route_ui.call("refresh")


func _record_outpost_cargo_rumor(snapshot: Dictionary) -> void:
	var shipment_id := str(snapshot.get("shipment_id", ""))
	var entry := {
		"shipment_id": shipment_id,
		"route_id": str(snapshot.get("route_id", "")),
		"observed_body_id": str(snapshot.get("body_id", ORBITAL_OUTPOST_BODY_ID)),
		"step": int(snapshot.get("step", 0)),
		"manifest": (snapshot.get("manifest", {}) as Dictionary).duplicate(true),
		"origin_body_id": str(snapshot.get("origin_body_id", "")),
		"destination_body_id": str(snapshot.get("destination_body_id", "")),
		"origin_facility": str(snapshot.get("origin_facility", "")),
		"destination_facility": str(snapshot.get("destination_facility", "")),
		"production_chain": (snapshot.get("production_chain", []) as Array).duplicate(true),
		"demand_reason": str(snapshot.get("demand_reason", "")),
		"history": (snapshot.get("history", []) as Array).duplicate(true),
		"rumor_source": "orbital_outpost_memory",
	}
	for index in range(ship_cargo_inspection_log.size() - 1, -1, -1):
		if str(ship_cargo_inspection_log[index].get("shipment_id", "")) == shipment_id:
			ship_cargo_inspection_log.remove_at(index)
	ship_cargo_inspection_log.append(entry)
	while ship_cargo_inspection_log.size() > CARGO_LOG_LIMIT:
		ship_cargo_inspection_log.pop_front()


func _mark_outpost_cargo_event_inspected(shipment_id: String) -> void:
	for index in range(world_event_history.size()):
		var event: Dictionary = world_event_history[index]
		if str(event.get("shipment_id", "")) != shipment_id or str(event.get("type", "")) != "cargo_sighting":
			continue
		event["inspected"] = true
		event["outpost_memory_claimed"] = true
		event["signal_game_result"] = "complete"
		world_event_history[index] = event
		return


func _store_outpost_signal_game(state: Dictionary) -> void:
	var shipment_id := str(state.get("shipment_id", ""))
	if shipment_id.is_empty():
		return
	latest_outpost_signal_shipment_id = shipment_id
	orbital_outpost_signal_games[shipment_id] = state.duplicate(true)


func _serialize_orbital_outpost() -> Dictionary:
	var saved := super._serialize_orbital_outpost()
	saved["signal_games"] = orbital_outpost_signal_games.duplicate(true)
	saved["latest_signal_shipment_id"] = latest_outpost_signal_shipment_id
	return saved


func _deserialize_orbital_outpost(payload: Dictionary, saved_version: int) -> void:
	super._deserialize_orbital_outpost(payload, saved_version)
	orbital_outpost_signal_games.clear()
	latest_outpost_signal_shipment_id = ""
	if saved_version < 53:
		return
	var saved_outpost: Variant = payload.get("orbital_outpost", {})
	if not saved_outpost is Dictionary:
		return
	var games: Variant = saved_outpost.get("signal_games", {})
	if not games is Dictionary:
		return
	for shipment_variant in games:
		var shipment_id := str(shipment_variant)
		var state: Variant = games[shipment_variant]
		if not state is Dictionary or shipment_id.is_empty() or str(state.get("shipment_id", "")) != shipment_id:
			continue
		var cards: Variant = state.get("cards", [])
		var status := str(state.get("status", ""))
		if not cards is Array or cards.size() != SIGNAL_CARD_COUNT or not ["ready", "playing", "mismatch", "complete"].has(status):
			continue
		var cleaned: Dictionary = state.duplicate(true)
		cleaned["cards"] = cards.duplicate(true)
		cleaned["opened"] = _valid_signal_card_indexes(state.get("opened", []))
		cleaned["matched"] = _valid_signal_card_indexes(state.get("matched", []))
		cleaned["attempts"] = clampi(int(state.get("attempts", 0)), 0, 9999)
		cleaned["reward_claimed"] = bool(state.get("reward_claimed", false))
		orbital_outpost_signal_games[shipment_id] = cleaned
	latest_outpost_signal_shipment_id = str(saved_outpost.get("latest_signal_shipment_id", ""))
	if not orbital_outpost_signal_games.has(latest_outpost_signal_shipment_id):
		latest_outpost_signal_shipment_id = str(orbital_outpost_signal_games.keys().back()) if not orbital_outpost_signal_games.is_empty() else ""


func _valid_signal_card_indexes(value: Variant) -> Array[int]:
	var indexes: Array[int] = []
	if not value is Array:
		return indexes
	for item_variant in value:
		var index := int(item_variant)
		if index >= 0 and index < SIGNAL_CARD_COUNT and not indexes.has(index):
			indexes.append(index)
	return indexes
