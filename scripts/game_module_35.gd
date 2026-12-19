extends "res://scripts/game_module_34.gd"

const WORLD_EVENT_LIMIT := 24
const EVENT_NEARBY_RADIUS := TILE_SIZE * 18.0
const CARGO_FREIGHTER_HULL := 3

var world_event_history: Array[Dictionary] = []
var world_event_sequence := 0


func _advance_world_events(_delta: float) -> void:
	_sync_wildlife_events()
	_sync_village_raid_event()
	_sync_cargo_sighting()
	_resolve_missing_wildlife_events()


func _active_cargo_ship() -> Dictionary:
	var vessel: Dictionary = super._active_cargo_ship()
	var shipment_id := str(vessel.get("shipment_id", ""))
	for event in world_event_history:
		if str(event.get("type", "")) != "cargo_sighting" or str(event.get("shipment_id", "")) != shipment_id:
			continue
		if str(event.get("result_code", "")) == "cargo_intercepted":
			vessel["loaded"] = false
			vessel["manifest"] = {}
			vessel["intercepted"] = true
		elif str(event.get("state", "")) == "active" and int(event.get("combat_hull", CARGO_FREIGHTER_HULL)) <= 0:
			vessel["disabled"] = true
			vessel["manifest"] = (event.get("manifest", {}) as Dictionary).duplicate(true)
		break
	return vessel


func _sync_wildlife_events() -> void:
	if current_layer != "surface" or not is_instance_valid(player):
		return
	for predator_id_variant in wild_creatures:
		var predator_id := str(predator_id_variant)
		var predator: Dictionary = wild_creatures[predator_id]
		if str(predator.get("template", "")) != "stalker" or str(predator.get("state", "")) != "hunting":
			continue
		var prey_id := str(predator.get("target_id", ""))
		if prey_id.is_empty() or not wild_creatures.has(prey_id):
			continue
		var prey: Dictionary = wild_creatures[prey_id]
		if int(prey.get("health", 1)) <= 0 or str(prey.get("state", "")) == "exhausted":
			continue
		var midpoint := (Vector2(predator.get("position", Vector2.ZERO)) + Vector2(prey.get("position", Vector2.ZERO))) * 0.5
		if player.global_position.distance_to(midpoint) > EVENT_NEARBY_RADIUS:
			continue
		var key := "hunt:%s:%s" % [predator_id, prey_id]
		if _find_active_world_event(key) >= 0:
			continue
		_add_world_event({
			"source_key": key,
			"predator_id": predator_id,
			"prey_id": prey_id,
			"type": "wildlife_hunt",
			"title": "Caçada na natureza",
			"cause": "%s está perseguindo %s." % [str(predator.get("name", "Predador")), str(prey.get("name", "presa"))],
			"location": _world_location_text(midpoint),
			"position": _position_record(midpoint),
			"participants": [str(predator.get("name", predator_id)), str(prey.get("name", prey_id))],
			"objective": "Acompanhe a caçada ou afaste o predador.",
			"window": "Enquanto o predador mantiver a perseguição.",
			"risk": "A presa pode ser derrubada; o predador pode reagir.",
			"reward": "Sem recompensa automática."
		})


func _sync_village_raid_event() -> void:
	var raid_state := str(village_raid.get("state", "locked"))
	if not ["warning", "active", "repelled", "reached_town"].has(raid_state):
		return
	var target := _village_raid_target_cell()
	var target_position := _cell_center(target)
	var key := "raid:%s" % str(village_raid.get("id", ""))
	var index := _find_active_world_event(key)
	if index < 0 and (current_layer != "surface" or not is_instance_valid(player) or player.global_position.distance_to(target_position) > EVENT_NEARBY_RADIUS):
		return
	if index < 0:
		index = _add_world_event({
			"source_key": key,
			"type": "dungeon_raid",
			"title": "Invasão da dungeon",
			"cause": "A dungeon %s enviou invasores para a vila." % str(village_raid.get("source_dungeon_id", dungeon_id)),
			"location": _raid_target_name(),
			"position": {"x": target.x, "y": target.y},
			"participants": [str(village_raid.get("source_dungeon_id", dungeon_id)), "Vila"],
			"objective": "Defenda o distrito marcado e proteja os moradores.",
			"window": "Alerta por %.0f s." % float(village_raid.get("warning_timer", 0.0)),
			"risk": "A cidade pode perder integridade e reputação.",
			"reward": "Repelir a invasão concede reputação da vila."
		})
	if raid_state in ["repelled", "reached_town"]:
		_finish_world_event(index, "Repelida" if raid_state == "repelled" else "Chegou ao distrito", raid_state)
	elif raid_state == "active":
		world_event_history[index]["window"] = "Invasores em movimento; a defesa continua."


func _sync_cargo_sighting() -> void:
	var vessel := _active_cargo_ship()
	for index in range(world_event_history.size()):
		var event: Dictionary = world_event_history[index]
		if str(event.get("type", "")) != "cargo_sighting" or str(event.get("state", "")) != "active":
			continue
		if not ship_orbital or str(event.get("shipment_id", "")) != str(vessel.get("shipment_id", "")) or str(event.get("body_id", "")) != ship_current_body_id:
			if bool(event.get("combat_started", false)) and int(event.get("combat_hull", CARGO_FREIGHTER_HULL)) <= 0:
				_finish_world_event(index, "Cargueiro desabilitado; a remessa não chegou ao destino.", "cargo_intercepted")
			else:
				_finish_world_event(index, "O cargueiro seguiu a rota; observação encerrada.", "sighting_ended")
	if not ship_orbital:
		return
	if not bool(vessel.get("loaded", false)) or str(vessel.get("body_id", "")) != ship_current_body_id:
		return
	var manifest: Dictionary = vessel.get("manifest", {})
	if manifest.is_empty():
		return
	var route := _local_cargo_route()
	var shipment_id := str(vessel.get("shipment_id", ""))
	var key := "cargo:%s" % shipment_id
	if _find_active_world_event(key) >= 0 or _has_world_event(key):
		return
	var elapsed := float(world_day_count) * VILLAGE_DAY_LENGTH + world_clock
	var next_leg_seconds := CARGO_ROUTE_LEG_SECONDS - fposmod(elapsed, CARGO_ROUTE_LEG_SECONDS)
	_add_world_event({
		"source_key": key,
		"shipment_id": shipment_id,
		"body_id": ship_current_body_id,
		"type": "cargo_sighting",
		"title": "Cargueiro em rota",
		"cause": "%s cruza esta órbita com uma carga registrada." % str(route.get("ship_name", "Cargueiro")),
		"location": str(_local_star_system()["bodies"][ship_current_body_id]["name"]),
		"position": {},
		"participants": [str(route.get("ship_name", "Cargueiro"))],
		"objective": "Inspecione a rota ou desabilite o cargueiro e recupere o manifesto.",
		"window": "A carga segue neste trecho por cerca de %.0f s." % next_leg_seconds,
		"risk": "O disparo consome placas e combustível; mantenha a reserva de retorno calculada para esta órbita.",
		"reward": "Transferir a carga para o porão; o destino perde a remessa interceptada.",
		"inspected": false,
		"manifest": manifest.duplicate(true),
		"original_manifest": manifest.duplicate(true),
		"history": (vessel.get("history", []) as Array).duplicate(true),
		"production_chain": (route.get("production_chain", []) as Array).duplicate(true),
		"demand_reason": str(route.get("demand_reason", "")),
		"origin_body_id": str(route.get("origin_body_id", "")),
		"destination_body_id": str(route.get("destination_body_id", ""))
	})


func _cargo_interception_status(shipment_id: String) -> Dictionary:
	var index := _find_active_world_event("cargo:%s" % shipment_id)
	if index < 0:
		return {"ready": false, "message": "Não há cargueiro ativo para interceptar nesta órbita."}
	var event: Dictionary = world_event_history[index]
	var vessel := _active_cargo_ship()
	if not ship_orbital or str(event.get("body_id", "")) != ship_current_body_id or str(vessel.get("shipment_id", "")) != shipment_id or str(vessel.get("body_id", "")) != ship_current_body_id or not bool(vessel.get("loaded", false)):
		return {"ready": false, "message": "Fique na mesma órbita do cargueiro durante a passagem."}
	if int(event.get("combat_hull", CARGO_FREIGHTER_HULL)) <= 0:
		return {"ready": false, "message": "Cargueiro desabilitado; use a cápsula de abordagem."}
	var counts: Dictionary = _ship_stats()["counts"]
	if int(counts.get("ship_cannon", 0)) < 1:
		return {"ready": false, "message": "Instale um canhão orbital na nave."}
	if int(ship_cargo.get("iron_plate", 0)) < 1:
		return {"ready": false, "message": "Carregue uma placa de ferro como munição."}
	var return_reserve := _ship_minimum_return_fuel(ship_current_body_id)
	if return_reserve < 0 or ship_fuel <= return_reserve:
		return {"ready": false, "message": "Precisa de mais combustível para manobrar; %d unidades ficam reservadas para retornar ao planeta inicial." % maxi(0, return_reserve)}
	return {"ready": true, "message": "Canhão pronto · casco inimigo %d/%d · retorno protegido com %d combustível." % [int(event.get("combat_hull", CARGO_FREIGHTER_HULL)), CARGO_FREIGHTER_HULL, return_reserve]}


func _attack_cargo_shipment(shipment_id: String) -> bool:
	var readiness: Dictionary = _cargo_interception_status(shipment_id)
	if not bool(readiness.get("ready", false)):
		status_message = str(readiness.get("message", "Interceptação indisponível."))
		return false
	var index := _find_active_world_event("cargo:%s" % shipment_id)
	var event: Dictionary = world_event_history[index]
	if not bool(event.get("inspected", false)):
		_inspect_active_cargo_ship()
		_mark_active_cargo_event_inspected()
		event = world_event_history[index]
	_consume_ship_cargo("iron_plate")
	ship_fuel -= 1
	var remaining_hull := maxi(0, int(event.get("combat_hull", CARGO_FREIGHTER_HULL)) - 1)
	event["combat_hull"] = remaining_hull
	event["combat_started"] = true
	event["shots_fired"] = int(event.get("shots_fired", 0)) + 1
	event["inspected"] = true
	event["window"] = "Casco inimigo %d/%d; a remessa só pode ser saqueada enquanto o destroço estiver nesta órbita." % [remaining_hull, CARGO_FREIGHTER_HULL]
	if remaining_hull <= 0:
		event["risk"] = "Cargueiro desabilitado. Aborde antes de a janela orbital terminar."
		event["objective"] = "Use a cápsula de abordagem para transferir o manifesto restante."
		status_message = "Cargueiro desabilitado; instale a cápsula para abordar. Reserva de retorno preservada."
	else:
		status_message = "Canhão acertou (%d/%d); -1 placa de munição e -1 combustível. O cargueiro respondeu ao ataque." % [CARGO_FREIGHTER_HULL - remaining_hull, CARGO_FREIGHTER_HULL]
	world_event_history[index] = event
	if is_instance_valid(ship_route_ui):
		ship_route_ui.call("refresh")
	_refresh_hud()
	return true


func _cargo_boarding_status(shipment_id: String) -> Dictionary:
	var index := _find_active_world_event("cargo:%s" % shipment_id)
	if index < 0:
		return {"ready": false, "message": "Não há destroço ativo nesta órbita."}
	var event: Dictionary = world_event_history[index]
	var vessel := _active_cargo_ship()
	if not ship_orbital or str(event.get("body_id", "")) != ship_current_body_id or str(vessel.get("shipment_id", "")) != shipment_id or str(vessel.get("body_id", "")) != ship_current_body_id:
		return {"ready": false, "message": "O destroço não está nesta órbita."}
	if int(event.get("combat_hull", CARGO_FREIGHTER_HULL)) > 0:
		return {"ready": false, "message": "Desabilite o cargueiro antes de abordar."}
	var counts: Dictionary = _ship_stats()["counts"]
	if int(counts.get("boarding_pod", 0)) < 1:
		return {"ready": false, "message": "Instale uma cápsula de abordagem na nave."}
	var manifest: Dictionary = event.get("manifest", {})
	if manifest.is_empty():
		return {"ready": false, "message": "O destroço não tem carga restante."}
	var safe_transfer: Dictionary = _ship_safe_cargo_transfer_limit(manifest)
	var transfer_limit := int(safe_transfer.get("count", 0))
	if transfer_limit <= 0:
		return {"ready": false, "message": str(safe_transfer.get("message", "Libere espaço para a abordagem."))}
	return {"ready": true, "transfer_limit": transfer_limit, "message": "Cápsula pronta · recolhe até %d item(ns); %s" % [transfer_limit, str(safe_transfer.get("message", ""))]}


func _board_cargo_shipment(shipment_id: String) -> bool:
	var readiness: Dictionary = _cargo_boarding_status(shipment_id)
	if not bool(readiness.get("ready", false)):
		status_message = str(readiness.get("message", "Abordagem indisponível."))
		return false
	var index := _find_active_world_event("cargo:%s" % shipment_id)
	var event: Dictionary = world_event_history[index]
	var manifest: Dictionary = (event.get("manifest", {}) as Dictionary).duplicate(true)
	var transfer_limit := int(readiness.get("transfer_limit", 0))
	var transferred := 0
	var item_ids: Array[String] = []
	for item_variant in manifest.keys():
		item_ids.append(str(item_variant))
	item_ids.sort()
	for item_id in item_ids:
		if transfer_limit <= 0:
			break
		if not STORAGE_ITEM_KINDS.has(item_id):
			continue
		var amount := mini(transfer_limit, maxi(0, int(manifest.get(item_id, 0))))
		if amount <= 0:
			continue
		ship_cargo[item_id] = int(ship_cargo.get(item_id, 0)) + amount
		manifest[item_id] = int(manifest[item_id]) - amount
		transfer_limit -= amount
		transferred += amount
	for item_variant in manifest.keys():
		if int(manifest[item_variant]) <= 0:
			manifest.erase(item_variant)
	event["manifest"] = manifest
	event["looted_items"] = int(event.get("looted_items", 0)) + transferred
	event["inspection_result"] = "%d item(ns) transferidos; %d ainda no destroço." % [int(event["looted_items"]), _manifest_unit_count(manifest)]
	if manifest.is_empty():
		_finish_world_event(index, "Cargueiro interceptado; a remessa não chegou ao destino.", "cargo_intercepted")
		event = world_event_history[index]
	else:
		event["objective"] = "Transfira a carga restante ou libere espaço no porão."
		status_message = "+%d item(ns) saqueados; %d ainda no destroço." % [transferred, _manifest_unit_count(manifest)]
	world_event_history[index] = event
	if str(event.get("state", "")) == "resolved":
		status_message = "+%d item(ns) saqueados; o destino perdeu a remessa." % transferred
	if is_instance_valid(ship_route_ui):
		ship_route_ui.call("refresh")
	_refresh_hud()
	return transferred > 0


func _manifest_unit_count(manifest: Dictionary) -> int:
	var total := 0
	for amount_variant in manifest.values():
		total += maxi(0, int(amount_variant))
	return total


func _mark_active_cargo_event_inspected() -> void:
	var vessel := _active_cargo_ship()
	var index := _find_active_world_event("cargo:%s" % str(vessel.get("shipment_id", "")))
	if index < 0 or str(vessel.get("body_id", "")) != ship_current_body_id:
		return
	var log: Array = ship_cargo_inspection_log
	if log.is_empty():
		return
	var entry: Dictionary = log.back()
	if str(entry.get("shipment_id", "")) == str(vessel.get("shipment_id", "")):
		world_event_history[index]["inspected"] = true
		world_event_history[index]["inspection_result"] = "Manifesto, origem, destino e histórico salvos no registro de carga."


func _resolve_missing_wildlife_events() -> void:
	for index in range(world_event_history.size()):
		var event: Dictionary = world_event_history[index]
		if str(event.get("state", "")) != "active" or str(event.get("type", "")) != "wildlife_hunt":
			continue
		var predator_id := str(event.get("predator_id", ""))
		var prey_id := str(event.get("prey_id", ""))
		if predator_id.is_empty() or prey_id.is_empty() or not wild_creatures.has(predator_id) or not wild_creatures.has(prey_id):
			_finish_world_event(index, "Rastros perdidos", "lost")
			continue
		var predator: Dictionary = wild_creatures[predator_id]
		var prey: Dictionary = wild_creatures[prey_id]
		if int(prey.get("health", 1)) <= 0 or str(prey.get("state", "")) == "exhausted":
			_finish_world_event(index, "A presa foi derrubada", "predator_caught_prey")
		elif str(predator.get("state", "")) != "hunting" or str(predator.get("target_id", "")) != prey_id:
			_finish_world_event(index, "A caçada foi interrompida", "hunt_interrupted")


func _add_world_event(details: Dictionary) -> int:
	world_event_sequence += 1
	var event := details.duplicate(true)
	event["id"] = "event_%d_%d" % [world_seed, world_event_sequence]
	event["state"] = "active"
	event["result"] = ""
	event["created_day"] = world_day_count
	event["created_clock"] = world_clock
	world_event_history.append(event)
	while world_event_history.size() > WORLD_EVENT_LIMIT:
		world_event_history.pop_front()
	return world_event_history.size() - 1


func _finish_world_event(index: int, result_text: String, result_code: String) -> void:
	if index < 0 or index >= world_event_history.size():
		return
	world_event_history[index]["state"] = "resolved"
	world_event_history[index]["result"] = result_text
	world_event_history[index]["result_code"] = result_code
	world_event_history[index]["finished_day"] = world_day_count
	world_event_history[index]["finished_clock"] = world_clock


func _find_active_world_event(source_key: String) -> int:
	for index in range(world_event_history.size()):
		var event: Dictionary = world_event_history[index]
		if str(event.get("source_key", "")) == source_key and str(event.get("state", "")) == "active":
			return index
	return -1


func _has_world_event(source_key: String) -> bool:
	for event in world_event_history:
		if str(event.get("source_key", "")) == source_key:
			return true
	return false


func _position_record(position: Vector2) -> Dictionary:
	var cell := _world_to_cell(position)
	return {"x": cell.x, "y": cell.y}


func _world_location_text(position: Vector2) -> String:
	var cell := _world_to_cell(position)
	return "%s · %d, %d" % [_biome_name_at_cell(cell), cell.x, cell.y]


func _serialize_world_events() -> Dictionary:
	return {"sequence": world_event_sequence, "history": world_event_history.duplicate(true)}


func _deserialize_world_events(payload: Dictionary) -> void:
	world_event_history.clear()
	world_event_sequence = 0
	var saved: Variant = payload.get("world_events", {})
	if not saved is Dictionary:
		return
	world_event_sequence = maxi(0, int(saved.get("sequence", 0)))
	var rows: Variant = saved.get("history", [])
	if not rows is Array:
		return
	for row_variant in rows:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		if not ["wildlife_hunt", "dungeon_raid", "cargo_sighting", "settlement_arrival"].has(str(row.get("type", ""))):
			continue
		if not ["active", "resolved"].has(str(row.get("state", ""))):
			continue
		if str(row.get("id", "")).is_empty() or str(row.get("source_key", "")).is_empty():
			continue
		world_event_history.append(row.duplicate(true))
	while world_event_history.size() > WORLD_EVENT_LIMIT:
		world_event_history.pop_front()
	if world_event_sequence < world_event_history.size():
		world_event_sequence = world_event_history.size()


func _get_world_event_history() -> Array[Dictionary]:
	var copy: Array[Dictionary] = []
	for event in world_event_history:
		copy.append(event.duplicate(true))
	return copy
