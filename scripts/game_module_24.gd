extends "res://scripts/game_module_23.gd"

const CARGO_ROUTE_LEG_SECONDS: float = VILLAGE_DAY_LENGTH * 0.25
const CARGO_ROUTE_CYCLE: Array[String] = ["belt_orbit", "ice_orbit", "dry_orbit", "ice_orbit"]
const CARGO_LOG_LIMIT: int = 16


func _local_cargo_route() -> Dictionary:
	var system: Dictionary = _local_star_system()
	var bodies: Dictionary = system["bodies"]
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed * 65537 + 19051
	var quantity := rng.randi_range(2, 5)
	return {
		"id": "cargo_%d_belt_dry" % world_seed,
		"ship_name": "Carga-%02d" % rng.randi_range(10, 89),
		"origin_body_id": "belt_orbit",
		"destination_body_id": "dry_orbit",
		"origin_name": str(bodies["belt_orbit"]["name"]),
		"destination_name": str(bodies["dry_orbit"]["name"]),
		"origin_facility": "Mina de ferro e fundidora orbital",
		"destination_facility": "Estaleiro de reparo de casco",
		"production_chain": ["iron_ore", "smelter", "iron_plate"],
		"demand_reason": "placas de ferro para reparar cascos de naves",
		"item_id": "iron_plate",
		"quantity": quantity,
		"manifest": {"iron_plate": quantity},
		"path": ["belt_orbit", "ice_orbit", "dry_orbit"],
		"routes": system["routes"],
	}


func _cargo_cycle_step() -> int:
	var elapsed := float(world_day_count) * VILLAGE_DAY_LENGTH + world_clock
	return maxi(0, floori(elapsed / CARGO_ROUTE_LEG_SECONDS))


func _active_cargo_ship() -> Dictionary:
	var route := _local_cargo_route()
	var step := _cargo_cycle_step()
	var leg_index := posmod(step, CARGO_ROUTE_CYCLE.size())
	var cycle_number := floori(float(step) / float(CARGO_ROUTE_CYCLE.size()))
	var current_body_id := CARGO_ROUTE_CYCLE[leg_index]
	var visited_bodies: Array[Dictionary] = []
	for index in range(leg_index + 1):
		visited_bodies.append({"body_id": CARGO_ROUTE_CYCLE[index], "step": step - leg_index + index})
	var loaded := leg_index < 3
	return {
		"shipment_id": "%s-%d" % [str(route["id"]), cycle_number],
		"route_id": str(route["id"]),
		"body_id": current_body_id,
		"loaded": loaded,
		"leg_index": leg_index,
		"step": step,
		"history": visited_bodies,
		"manifest": route["manifest"].duplicate(true) if loaded else {},
	}


func _inspect_active_cargo_ship() -> bool:
	var vessel := _active_cargo_ship()
	return _inspect_cargo_shipment(str(vessel.get("shipment_id", "")))


func _cargo_route_by_id(route_id: String) -> Dictionary:
	var route := _local_cargo_route()
	return route if str(route.get("id", "")) == route_id else {}


func _cargo_route_for_shipment(shipment_id: String) -> Dictionary:
	return _cargo_route_by_id(shipment_id.get_slice("-", 0))


func _cargo_ship_for_shipment(shipment_id: String) -> Dictionary:
	var vessel := _active_cargo_ship()
	return vessel if str(vessel.get("shipment_id", "")) == shipment_id else {}


func _inspect_cargo_shipment(shipment_id: String) -> bool:
	var route := _cargo_route_for_shipment(shipment_id)
	var vessel := _cargo_ship_for_shipment(shipment_id)
	if route.is_empty() or vessel.is_empty() or not bool(vessel.get("loaded", false)) or str(vessel.get("body_id", "")) != ship_current_body_id:
		status_message = "Nenhum cargueiro com carga inspecionável nesta órbita."
		if is_instance_valid(ship_route_ui):
			ship_route_ui.call("refresh")
		return false
	_record_cargo_inspection(route, vessel)
	var quantity := 0
	for amount_variant in (vessel.get("manifest", {}) as Dictionary).values():
		quantity += maxi(0, int(amount_variant))
	status_message = "Computador: %d item(ns) de %s para %s." % [quantity, str(route["origin_name"]), str(route["destination_name"])]
	if is_instance_valid(ship_route_ui):
		ship_route_ui.call("refresh")
	return true


func _record_cargo_inspection(route: Dictionary, vessel: Dictionary) -> void:
	var log_entry := {
		"shipment_id": str(vessel["shipment_id"]),
		"route_id": str(route["id"]),
		"observed_body_id": str(vessel["body_id"]),
		"step": int(vessel["step"]),
		"manifest": (vessel["manifest"] as Dictionary).duplicate(true),
		"origin_body_id": str(route["origin_body_id"]),
		"destination_body_id": str(route["destination_body_id"]),
		"origin_facility": str(route["origin_facility"]),
		"destination_facility": str(route["destination_facility"]),
		"production_chain": (route["production_chain"] as Array).duplicate(),
		"demand_reason": str(route["demand_reason"]),
		"history": (vessel["history"] as Array).duplicate(true),
	}
	var existing_index := -1
	for index in range(ship_cargo_inspection_log.size()):
		if str(ship_cargo_inspection_log[index].get("shipment_id", "")) == str(vessel["shipment_id"]):
			existing_index = index
			break
	if existing_index >= 0:
		ship_cargo_inspection_log.remove_at(existing_index)
	ship_cargo_inspection_log.append(log_entry)
	while ship_cargo_inspection_log.size() > CARGO_LOG_LIMIT:
		ship_cargo_inspection_log.pop_front()


func _serialize_ship_cargo_log() -> Array[Dictionary]:
	return ship_cargo_inspection_log.duplicate(true)


func _deserialize_ship_cargo_log(payload: Dictionary, saved_version: int) -> void:
	ship_cargo_inspection_log.clear()
	if saved_version < 39:
		return
	var saved_rows: Variant = payload.get("ship_cargo_inspection_log", [])
	if not saved_rows is Array:
		return
	for row_variant in saved_rows:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var route_id := str(row.get("route_id", ""))
		var route := _cargo_route_by_id(route_id)
		var shipment_id := str(row.get("shipment_id", ""))
		if route.is_empty() or shipment_id.is_empty() or not shipment_id.begins_with(route_id + "-"):
			continue
		var history: Array[Dictionary] = []
		var saved_history: Variant = row.get("history", [])
		if saved_history is Array:
			for history_variant in saved_history:
				if not history_variant is Dictionary:
					continue
				var visit: Dictionary = history_variant
				var body_id := str(visit.get("body_id", ""))
				if (route.get("path", []) as Array).has(body_id):
					history.append({"body_id": body_id, "step": maxi(0, int(visit.get("step", 0)))})
		if history.is_empty():
			continue
		ship_cargo_inspection_log.append({
			"shipment_id": str(row["shipment_id"]),
			"route_id": route_id,
			"observed_body_id": str(row.get("observed_body_id", history.back()["body_id"])),
			"step": maxi(0, int(row.get("step", 0))),
			"manifest": _normalize_cargo_manifest(row.get("manifest", {})),
			"origin_body_id": str(route.get("origin_body_id", "")),
			"destination_body_id": str(route.get("destination_body_id", "")),
			"origin_facility": str(route.get("origin_facility", "")),
			"destination_facility": str(route.get("destination_facility", "")),
			"production_chain": (route.get("production_chain", []) as Array).duplicate(true),
			"demand_reason": str(route.get("demand_reason", "")),
			"history": history,
		})
	while ship_cargo_inspection_log.size() > CARGO_LOG_LIMIT:
		ship_cargo_inspection_log.pop_front()


func _normalize_cargo_manifest(value: Variant) -> Dictionary:
	if not value is Dictionary:
		return {}
	var quantity := clampi(int(value.get("iron_plate", 0)), 0, 5)
	return {"iron_plate": quantity} if quantity > 0 else {}
