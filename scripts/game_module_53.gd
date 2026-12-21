extends "res://scripts/game_module_52.gd"

const CargoTools = preload("res://scripts/intergalactic_cargo_tools.gd")
const SourceFactory = preload("res://scripts/intergalactic_source_factory.gd")
const INTERGALACTIC_CARGO_ID_PREFIX: String = "cargo_g2_"
const INTERGALACTIC_PRODUCTION_PER_CYCLE: int = 4
const INTERGALACTIC_SOURCE_CAPACITY: int = 24
const INTERGALACTIC_SHIPYARD_CAPACITY: int = 12
const INTERGALACTIC_SHIPYARD_DEMAND: int = 12
const INTERGALACTIC_SHIPYARD_REPAIR_COST: int = 2
const INTERGALACTIC_SHIPMENT_HISTORY_LIMIT: int = 16

var intergalactic_cargo_state: Dictionary = {}


func _load_game() -> void:
	super._load_game()
	if _upgrade_legacy_guardian_rescue_ship():
		call("_save_game")
		status_message = "Nave de resgate recebeu scanner e cápsula de expedição."


func _upgrade_legacy_guardian_rescue_ship() -> bool:
	if not boss_defeated or not ship_orbital or ship_modules.size() != 4:
		return false
	var legacy_shape := {Vector2i.ZERO: "core", Vector2i.RIGHT: "hull", Vector2i.DOWN: "engine", Vector2i.LEFT: "tank"}
	for cell in legacy_shape:
		if str(ship_modules.get(cell, "")) != str(legacy_shape[cell]):
			return false
	var additions := {Vector2i.UP: "engine", Vector2i(0, -2): "boarding_pod", Vector2i(0, 2): "tank", Vector2i(0, 3): "engine", Vector2i(2, 0): "orbital_scanner"}
	for cell in additions:
		ship_modules[cell] = additions[cell]
		ship_finishes[cell] = 0
	ship_fuel += 2
	return true


func _advance_world_events(delta: float) -> void:
	_sync_intergalactic_cargo_sighting()
	super._advance_world_events(delta)
	_sync_intergalactic_cargo_logistics()


func _intergalactic_cargo_route() -> Dictionary:
	var system := _local_star_system()
	var bodies: Dictionary = system.get("bodies", {})
	var origin_id := "belt_orbit"
	var destination_id := "g2_dry_orbit"
	if not bodies.has(origin_id) or not bodies.has(destination_id):
		return {}
	var path: Array[String] = CargoTools.shortest_path(origin_id, destination_id, system.get("routes", []))
	if path.size() < 3:
		return {}
	var rng := RandomNumberGenerator.new()
	rng.seed = maxi(1, posmod(world_seed * 880301 + 19139, 2147483647))
	var origin: Dictionary = bodies[origin_id]
	var destination: Dictionary = bodies[destination_id]
	return {
		"id": "%s%d" % [INTERGALACTIC_CARGO_ID_PREFIX, world_seed],
		"ship_name": "Cargueiro-%02d" % rng.randi_range(10, 89),
		"origin_body_id": origin_id,
		"destination_body_id": destination_id,
		"origin_name": str(origin.get("name", origin_id)),
		"destination_name": str(destination.get("name", destination_id)),
		"origin_facility": "Mina de ferro e fundidora orbital de %s" % str(origin.get("name", origin_id)),
		"destination_facility": "Estaleiro de reparo de cascos de %s" % str(destination.get("name", destination_id)),
		"production_chain": ["iron_ore", "smelter", "iron_plate"],
		"demand_reason": "placas de ferro para reparar cascos no posto da segunda galáxia",
		"item_id": "iron_plate",
		"quantity": INTERGALACTIC_PRODUCTION_PER_CYCLE,
		"manifest": {"iron_plate": INTERGALACTIC_PRODUCTION_PER_CYCLE},
		"path": path,
		"routes": system.get("routes", []),
	}


func _cargo_route_by_id(route_id: String) -> Dictionary:
	var route := _intergalactic_cargo_route()
	if str(route.get("id", "")) == route_id:
		return route
	return super._cargo_route_by_id(route_id)


func _cargo_ship_for_shipment(shipment_id: String) -> Dictionary:
	var vessel := _active_intergalactic_cargo_ship()
	if str(vessel.get("shipment_id", "")) == shipment_id:
		return vessel
	return super._cargo_ship_for_shipment(shipment_id)


func _inspect_active_cargo_ship() -> bool:
	var local_vessel: Dictionary = super._active_cargo_ship()
	if bool(local_vessel.get("loaded", false)) and str(local_vessel.get("body_id", "")) == ship_current_body_id:
		return _inspect_cargo_shipment(str(local_vessel.get("shipment_id", "")))
	var intergalactic_vessel := _active_intergalactic_cargo_ship()
	if bool(intergalactic_vessel.get("loaded", false)) and str(intergalactic_vessel.get("body_id", "")) == ship_current_body_id:
		return _inspect_cargo_shipment(str(intergalactic_vessel.get("shipment_id", "")))
	return super._inspect_active_cargo_ship()


func _mark_cargo_event_inspected(shipment_id: String) -> void:
	var vessel := _cargo_ship_for_shipment(shipment_id)
	var index := _find_active_world_event("cargo:%s" % shipment_id)
	if index < 0 or str(vessel.get("body_id", "")) != ship_current_body_id:
		return
	if ship_cargo_inspection_log.is_empty():
		return
	if str(ship_cargo_inspection_log.back().get("shipment_id", "")) == shipment_id:
		world_event_history[index]["inspected"] = true
		world_event_history[index]["inspection_result"] = "Manifesto, origem, destino e histórico salvos no registro de carga."


func _new_intergalactic_cargo_state() -> Dictionary:
	return {
		"seed": world_seed,
		"source_stock": 0,
		"source_produced": 0,
		"source_factory": SourceFactory.initial_state(world_seed),
		"shipyard_stock": 0,
		"shipyard_demand": INTERGALACTIC_SHIPYARD_DEMAND,
		"repairs_completed": 0,
		"delivered_units": 0,
		"intercepted_units": 0,
		"last_departure_cycle": -1,
		"shipments": {},
	}


func _intergalactic_cargo_data() -> Dictionary:
	if intergalactic_cargo_state.is_empty() or int(intergalactic_cargo_state.get("seed", -1)) != world_seed:
		intergalactic_cargo_state = _new_intergalactic_cargo_state()
	return intergalactic_cargo_state


func _intergalactic_cycle_length(route: Dictionary) -> int:
	var path: Array = route.get("path", [])
	return maxi(2, (path.size() - 1) * 2)


func _queue_intergalactic_shipment(route: Dictionary, state: Dictionary, cycle: int) -> void:
	var path: Array = route.get("path", [])
	var cycle_length := _intergalactic_cycle_length(route)
	var produced := INTERGALACTIC_PRODUCTION_PER_CYCLE
	var previous_stock := clampi(int(state.get("source_stock", 0)), 0, INTERGALACTIC_SOURCE_CAPACITY)
	var factory_state := SourceFactory.clean_state(state.get("source_factory", {}), world_seed)
	var factory_cycle := SourceFactory.process_cycle(factory_state, cycle, previous_stock, INTERGALACTIC_SOURCE_CAPACITY, INTERGALACTIC_PRODUCTION_PER_CYCLE)
	factory_state = factory_cycle["state"]
	var source_stock := mini(INTERGALACTIC_SOURCE_CAPACITY, previous_stock + int(factory_cycle.get("smelted", 0)))
	state["source_factory"] = factory_state
	state["source_produced"] = int(state.get("source_produced", 0)) + int(factory_cycle.get("smelted", 0))
	var reserved := 0
	var shipments: Dictionary = state.get("shipments", {})
	for shipment_variant in shipments.values():
		if shipment_variant is Dictionary and str(shipment_variant.get("status", "")) == "in_transit":
			reserved += int(shipment_variant.get("quantity", 0))
	var demand := maxi(0, int(state.get("shipyard_demand", INTERGALACTIC_SHIPYARD_DEMAND)) - reserved)
	var open_capacity := maxi(0, INTERGALACTIC_SHIPYARD_CAPACITY - int(state.get("shipyard_stock", 0)) - reserved)
	var quantity := mini(mini(produced, source_stock), mini(demand, open_capacity))
	var shipment_id := "%s-%d" % [str(route.get("id", "")), cycle]
	var arrival_step := cycle * cycle_length + path.size() - 1
	state["source_stock"] = source_stock - quantity
	shipments[str(cycle)] = {
		"shipment_id": shipment_id,
		"cycle": cycle,
		"quantity": quantity,
		"arrival_step": arrival_step,
		"status": "in_transit" if quantity > 0 else "empty",
	}
	state["shipments"] = shipments


func _sync_intergalactic_cargo_logistics() -> void:
	var route := _intergalactic_cargo_route()
	if route.is_empty():
		return
	var state := _intergalactic_cargo_data()
	var cycle_length := _intergalactic_cycle_length(route)
	var current_step := _cargo_cycle_step()
	var current_cycle := floori(float(current_step) / float(cycle_length))
	_process_intergalactic_arrivals(route, state, current_step)
	var next_cycle := int(state.get("last_departure_cycle", -1)) + 1
	while next_cycle <= current_cycle:
		if int(state.get("shipyard_demand", INTERGALACTIC_SHIPYARD_DEMAND)) <= 0:
			state["last_departure_cycle"] = current_cycle
			break
		_queue_intergalactic_shipment(route, state, next_cycle)
		state["last_departure_cycle"] = next_cycle
		_process_intergalactic_arrivals(route, state, current_step)
		next_cycle += 1
	_trim_intergalactic_shipments(state, current_cycle)


func _process_intergalactic_arrivals(route: Dictionary, state: Dictionary, current_step: int) -> void:
	var shipments: Dictionary = state.get("shipments", {})
	var cycle_keys: Array = shipments.keys()
	cycle_keys.sort_custom(func(left: Variant, right: Variant) -> bool: return int(left) < int(right))
	for cycle_key in cycle_keys:
		var shipment: Dictionary = shipments[cycle_key]
		if str(shipment.get("status", "")) != "in_transit" or current_step <= int(shipment.get("arrival_step", 2147483647)):
			continue
		var shipment_id := str(shipment.get("shipment_id", ""))
		var event_index := _intergalactic_cargo_event_index(shipment_id)
		var event: Dictionary = world_event_history[event_index] if event_index >= 0 else {}
		var disabled_interception := bool(event.get("combat_started", false)) and int(event.get("combat_hull", CARGO_FREIGHTER_HULL)) <= 0
		if str(event.get("result_code", "")) == "cargo_intercepted" or disabled_interception:
			shipment["status"] = "intercepted"
			state["intercepted_units"] = int(state.get("intercepted_units", 0)) + int(shipment.get("quantity", 0))
		else:
			var received := mini(int(shipment.get("quantity", 0)), mini(int(state.get("shipyard_demand", 0)), INTERGALACTIC_SHIPYARD_CAPACITY - int(state.get("shipyard_stock", 0))))
			state["shipyard_stock"] = int(state.get("shipyard_stock", 0)) + received
			state["shipyard_demand"] = maxi(0, int(state.get("shipyard_demand", 0)) - received)
			state["delivered_units"] = int(state.get("delivered_units", 0)) + received
			var repairs := floori(float(state.get("shipyard_stock", 0)) / float(INTERGALACTIC_SHIPYARD_REPAIR_COST))
			state["repairs_completed"] = int(state.get("repairs_completed", 0)) + repairs
			state["shipyard_stock"] = posmod(int(state.get("shipyard_stock", 0)), INTERGALACTIC_SHIPYARD_REPAIR_COST)
			shipment["status"] = "delivered" if received > 0 else "demand_filled"
			shipment["delivered_units"] = received
			if event_index >= 0 and str(event.get("result_code", "")) == "sighting_ended":
				world_event_history[event_index]["result"] = "O estaleiro recebeu %d placas e concluiu %d reparos." % [received, repairs]
		shipments[cycle_key] = shipment
	state["shipments"] = shipments


func _intergalactic_cargo_event_index(shipment_id: String) -> int:
	for index in range(world_event_history.size() - 1, -1, -1):
		var event: Dictionary = world_event_history[index]
		if str(event.get("type", "")) == "cargo_sighting" and str(event.get("shipment_id", "")) == shipment_id:
			return index
	return -1


func _trim_intergalactic_shipments(state: Dictionary, current_cycle: int) -> void:
	var shipments: Dictionary = state.get("shipments", {})
	var cycle_keys: Array = shipments.keys()
	cycle_keys.sort_custom(func(left: Variant, right: Variant) -> bool: return int(left) < int(right))
	while cycle_keys.size() > INTERGALACTIC_SHIPMENT_HISTORY_LIMIT:
		shipments.erase(cycle_keys.pop_front())
	state["shipments"] = shipments
	if int(state.get("last_departure_cycle", -1)) < current_cycle - INTERGALACTIC_SHIPMENT_HISTORY_LIMIT:
		state["last_departure_cycle"] = current_cycle - INTERGALACTIC_SHIPMENT_HISTORY_LIMIT


func _active_intergalactic_cargo_ship() -> Dictionary:
	var route := _intergalactic_cargo_route()
	if route.is_empty():
		return {}
	_sync_intergalactic_cargo_logistics()
	var path: Array = route["path"]
	var cycle_length := _intergalactic_cycle_length(route)
	var step := _cargo_cycle_step()
	var cycle := floori(float(step) / float(cycle_length))
	var leg_index := posmod(step, cycle_length)
	var cycle_path: Array[String] = []
	for body_id_variant in path:
		cycle_path.append(str(body_id_variant))
	for path_index in range(path.size() - 2, 0, -1):
		cycle_path.append(str(path[path_index]))
	var current_body_id := cycle_path[leg_index]
	var shipments: Dictionary = _intergalactic_cargo_data().get("shipments", {})
	var shipment: Dictionary = shipments.get(str(cycle), {})
	var quantity := maxi(0, int(shipment.get("quantity", 0)))
	var loaded := leg_index < path.size() and quantity > 0 and str(shipment.get("status", "")) == "in_transit"
	var history: Array[Dictionary] = []
	for history_index in range(leg_index + 1):
		history.append({"body_id": cycle_path[history_index], "step": cycle * cycle_length + history_index})
	var vessel := {
		"shipment_id": str(shipment.get("shipment_id", "%s-%d" % [route["id"], cycle])),
		"route_id": str(route["id"]),
		"ship_name": str(route["ship_name"]),
		"body_id": current_body_id,
		"loaded": loaded,
		"leg_index": leg_index,
		"step": step,
		"cycle": cycle,
		"history": history,
		"manifest": {"iron_plate": quantity} if loaded else {},
	}
	var event_index := _intergalactic_cargo_event_index(str(vessel["shipment_id"]))
	if event_index >= 0:
		var event: Dictionary = world_event_history[event_index]
		if str(event.get("result_code", "")) == "cargo_intercepted":
			vessel["loaded"] = false
			vessel["manifest"] = {}
			vessel["intercepted"] = true
		elif str(event.get("state", "")) == "active" and int(event.get("combat_hull", CARGO_FREIGHTER_HULL)) <= 0:
			vessel["disabled"] = true
			vessel["manifest"] = (event.get("manifest", {}) as Dictionary).duplicate(true)
	return vessel


func _intergalactic_shipyard_status() -> Dictionary:
	var state := _intergalactic_cargo_data()
	var factory: Dictionary = state.get("source_factory", {})
	return {
		"source_stock": int(state.get("source_stock", 0)),
		"source_produced": int(state.get("source_produced", 0)),
		"factory_ore_remaining": int(factory.get("ore_remaining", 0)),
		"factory_ore_buffer": int(factory.get("ore_buffer", 0)),
		"factory_ore_mined": int(factory.get("total_ore_mined", 0)),
		"factory_plates_smelted": int(factory.get("total_plates_smelted", 0)),
		"shipyard_stock": int(state.get("shipyard_stock", 0)),
		"shipyard_demand": int(state.get("shipyard_demand", INTERGALACTIC_SHIPYARD_DEMAND)),
		"repairs_completed": int(state.get("repairs_completed", 0)),
		"delivered_units": int(state.get("delivered_units", 0)),
		"intercepted_units": int(state.get("intercepted_units", 0)),
	}


func _sync_intergalactic_cargo_sighting() -> void:
	var route := _intergalactic_cargo_route()
	if route.is_empty():
		return
	var vessel := _active_intergalactic_cargo_ship()
	var current_shipment_id := str(vessel.get("shipment_id", ""))
	for index in range(world_event_history.size()):
		var event: Dictionary = world_event_history[index]
		if str(event.get("type", "")) != "cargo_sighting" or str(event.get("route_id", "")) != str(route["id"]) or str(event.get("state", "")) != "active":
			continue
		if not ship_orbital or str(event.get("shipment_id", "")) != current_shipment_id or str(event.get("body_id", "")) != ship_current_body_id or not bool(vessel.get("loaded", false)):
			if bool(event.get("combat_started", false)) and int(event.get("combat_hull", CARGO_FREIGHTER_HULL)) <= 0:
				_finish_world_event(index, "Cargueiro desabilitado; o estaleiro não recebeu as placas.", "cargo_intercepted")
			else:
				_finish_world_event(index, "O cargueiro seguiu a rota intergaláctica.", "sighting_ended")
	if not ship_orbital or not bool(vessel.get("loaded", false)) or str(vessel.get("body_id", "")) != ship_current_body_id:
		return
	var shipment_id := str(vessel.get("shipment_id", ""))
	var key := "cargo:%s" % shipment_id
	if _find_active_world_event(key) >= 0 or _has_world_event(key):
		return
	var elapsed := float(world_day_count) * VILLAGE_DAY_LENGTH + world_clock
	var next_leg_seconds := CARGO_ROUTE_LEG_SECONDS - fposmod(elapsed, CARGO_ROUTE_LEG_SECONDS)
	var bodies: Dictionary = _local_star_system()["bodies"]
	_add_world_event({
		"source_key": key,
		"route_id": str(route["id"]),
		"shipment_id": shipment_id,
		"body_id": ship_current_body_id,
		"type": "cargo_sighting",
		"title": "Cargueiro no buraco negro",
		"cause": "%s transporta placas produzidas na mina e fundidora de %s." % [str(route["ship_name"]), str(route["origin_name"])],
		"location": str(bodies[ship_current_body_id]["name"]),
		"position": {},
		"participants": [str(route["ship_name"]), "Estaleiro da segunda galáxia"],
		"objective": "Confira o manifesto ou intercepte a remessa antes que chegue ao estaleiro.",
		"window": "A nave ocupa este trecho por cerca de %.0f s." % next_leg_seconds,
		"risk": "O canhão consome placas e combustível; preserve a reserva de retorno.",
		"reward": "Carga no porão; o estaleiro deixa de receber esta remessa.",
		"inspected": false,
		"manifest": (vessel.get("manifest", {}) as Dictionary).duplicate(true),
		"original_manifest": (vessel.get("manifest", {}) as Dictionary).duplicate(true),
		"history": (vessel.get("history", []) as Array).duplicate(true),
		"production_chain": (route.get("production_chain", []) as Array).duplicate(true),
		"demand_reason": str(route.get("demand_reason", "")),
		"origin_body_id": str(route.get("origin_body_id", "")),
		"destination_body_id": str(route.get("destination_body_id", "")),
		"origin_facility": str(route.get("origin_facility", "")),
		"destination_facility": str(route.get("destination_facility", "")),
	})


func _serialize_orbital_outpost() -> Dictionary:
	_sync_intergalactic_cargo_logistics()
	var saved := super._serialize_orbital_outpost()
	saved["intergalactic_cargo"] = intergalactic_cargo_state.duplicate(true)
	return saved


func _deserialize_orbital_outpost(payload: Dictionary, saved_version: int) -> void:
	super._deserialize_orbital_outpost(payload, saved_version)
	var current_route := _intergalactic_cargo_route()
	var current_step := _cargo_cycle_step()
	var current_cycle := floori(float(current_step) / float(_intergalactic_cycle_length(current_route))) if not current_route.is_empty() else 0
	var saved_outpost: Variant = payload.get("orbital_outpost", {})
	var saved_cargo: Variant = saved_outpost.get("intergalactic_cargo", {}) if saved_outpost is Dictionary else {}
	if saved_version < 60 or not saved_cargo is Dictionary or int(saved_cargo.get("seed", -1)) != world_seed:
		intergalactic_cargo_state = _new_intergalactic_cargo_state()
		intergalactic_cargo_state["last_departure_cycle"] = current_cycle
		return
	intergalactic_cargo_state = _new_intergalactic_cargo_state()
	var saved_factory: Variant = saved_cargo.get("source_factory", {})
	var has_saved_factory: bool = saved_cargo.has("source_factory") and saved_factory is Dictionary
	var saved_produced := maxi(0, int(saved_cargo.get("source_produced", 0)))
	var saved_departure := maxi(-1, int(saved_cargo.get("last_departure_cycle", current_cycle)))
	if has_saved_factory:
		intergalactic_cargo_state["source_factory"] = SourceFactory.clean_state(saved_factory, world_seed)
		intergalactic_cargo_state["source_stock"] = clampi(int(saved_cargo.get("source_stock", 0)), 0, INTERGALACTIC_SOURCE_CAPACITY)
		intergalactic_cargo_state["source_produced"] = saved_produced
	else:
		var migrated_factory := SourceFactory.migrate_legacy(world_seed, saved_produced, saved_departure)
		intergalactic_cargo_state["source_factory"] = migrated_factory
		intergalactic_cargo_state["source_stock"] = 0
		intergalactic_cargo_state["source_produced"] = int(migrated_factory.get("total_plates_smelted", 0))
	intergalactic_cargo_state["shipyard_stock"] = clampi(int(saved_cargo.get("shipyard_stock", 0)), 0, INTERGALACTIC_SHIPYARD_REPAIR_COST - 1)
	intergalactic_cargo_state["shipyard_demand"] = clampi(int(saved_cargo.get("shipyard_demand", INTERGALACTIC_SHIPYARD_DEMAND)), 0, INTERGALACTIC_SHIPYARD_DEMAND)
	intergalactic_cargo_state["repairs_completed"] = maxi(0, int(saved_cargo.get("repairs_completed", 0)))
	intergalactic_cargo_state["delivered_units"] = maxi(0, int(saved_cargo.get("delivered_units", 0)))
	intergalactic_cargo_state["intercepted_units"] = maxi(0, int(saved_cargo.get("intercepted_units", 0)))
	intergalactic_cargo_state["last_departure_cycle"] = clampi(int(saved_cargo.get("last_departure_cycle", current_cycle)), -1, current_cycle)
	intergalactic_cargo_state["shipments"] = CargoTools.clean_shipments(saved_cargo.get("shipments", {}), str(current_route.get("id", "")), INTERGALACTIC_PRODUCTION_PER_CYCLE)
