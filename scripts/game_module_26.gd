extends "res://scripts/game_module_25.gd"

const FUEL_SHIPMENT_LEG_SECONDS: float = VILLAGE_DAY_LENGTH * 0.25
const FUEL_SHIPMENT_DELIVERY_SIZE: int = 4
const ORBITAL_FUEL_STOCK_CAPACITY: int = 8


func _fuel_shipment_route() -> Dictionary:
	var system: Dictionary = _local_star_system()
	var bodies: Dictionary = system["bodies"]
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed * 130363 + 751
	return {
		"id": "fuel_%d_home_dry" % world_seed,
		"ship_name": "Supridor-%02d" % rng.randi_range(10, 89),
		"origin_body_id": "home_orbit",
		"destination_body_id": "dry_orbit",
		"origin_name": str(bodies["home_orbit"]["name"]),
		"destination_name": str(bodies["dry_orbit"]["name"]),
		"origin_facility": "Refinaria de combustível do planeta inicial",
		"destination_facility": "Tanques do Estaleiro orbital",
		"item_id": "refined_fuel",
		"quantity": FUEL_SHIPMENT_DELIVERY_SIZE,
		"manifest": {"refined_fuel": FUEL_SHIPMENT_DELIVERY_SIZE},
		"path": ["home_orbit", "dry_orbit"],
		"routes": system["routes"],
	}


func _active_fuel_cargo_ship() -> Dictionary:
	var route := _fuel_shipment_route()
	var elapsed := maxf(0.0, float(world_day_count) * VILLAGE_DAY_LENGTH + world_clock)
	var step := maxi(0, floori(elapsed / FUEL_SHIPMENT_LEG_SECONDS))
	var cycle := floori(float(step) / 4.0)
	var leg_index := posmod(step, 4)
	var bodies: Array[String] = ["home_orbit", "dry_orbit", "dry_orbit", "home_orbit"]
	var history: Array[Dictionary] = []
	match leg_index:
		0:
			history.append({"body_id": "home_orbit", "step": cycle * 4})
		1:
			history.append_array([{"body_id": "home_orbit", "step": cycle * 4}, {"body_id": "dry_orbit", "step": cycle * 4 + 1}])
		2:
			history.append({"body_id": "dry_orbit", "step": cycle * 4 + 2})
		3:
			history.append_array([{"body_id": "dry_orbit", "step": cycle * 4 + 2}, {"body_id": "home_orbit", "step": cycle * 4 + 3}])
	var next_arrival_step := cycle * 4 + 1
	if float(next_arrival_step) * FUEL_SHIPMENT_LEG_SECONDS <= elapsed:
		next_arrival_step += 4
	var loaded := leg_index < 2
	var phases: Array[String] = ["saindo carregado", "chegando ao estaleiro", "voltando vazio", "aguardando carga"]
	var phase: String = phases[leg_index]
	return {
		"shipment_id": "%s-%d" % [str(route["id"]), cycle],
		"route_id": str(route["id"]),
		"ship_name": str(route["ship_name"]),
		"body_id": bodies[leg_index],
		"leg_index": leg_index,
		"cycle": cycle,
		"loaded": loaded,
		"phase": phase,
		"manifest": (route["manifest"] as Dictionary).duplicate(true) if loaded else {},
		"history": history,
		"route": route,
		"next_arrival_days": maxf(0.0, float(next_arrival_step) * FUEL_SHIPMENT_LEG_SECONDS - elapsed) / VILLAGE_DAY_LENGTH,
	}


func _latest_fuel_delivery_cycle() -> int:
	var elapsed := maxf(0.0, float(world_day_count) * VILLAGE_DAY_LENGTH + world_clock)
	if elapsed < FUEL_SHIPMENT_LEG_SECONDS:
		return -1
	return floori((elapsed - FUEL_SHIPMENT_LEG_SECONDS) / (FUEL_SHIPMENT_LEG_SECONDS * 4.0))


func _new_orbital_outpost_state() -> Dictionary:
	return {
		"seed": world_seed,
		"restock_day": world_day_count,
		"fuel_stock": 0,
		"iron_plate_demand": OUTPOST_PLATE_DEMAND_PER_DAY,
		"last_fuel_delivery_cycle": -1,
	}


func _orbital_outpost_data() -> Dictionary:
	if orbital_outpost_state.is_empty() or int(orbital_outpost_state.get("seed", -1)) != world_seed:
		orbital_outpost_state = _new_orbital_outpost_state()
	elif int(orbital_outpost_state.get("restock_day", -1)) != world_day_count:
		orbital_outpost_state["restock_day"] = world_day_count
		orbital_outpost_state["iron_plate_demand"] = OUTPOST_PLATE_DEMAND_PER_DAY
	_sync_orbital_fuel_delivery()
	var data: Dictionary = super._orbital_outpost_data()
	data["fuel_stock_limit"] = ORBITAL_FUEL_STOCK_CAPACITY
	data["fuel_cargo_ship"] = _active_fuel_cargo_ship()
	return data


func _sync_orbital_fuel_delivery() -> void:
	var latest_cycle := _latest_fuel_delivery_cycle()
	var last_cycle := int(orbital_outpost_state.get("last_fuel_delivery_cycle", -1))
	if latest_cycle <= last_cycle:
		return
	var delivered_cycles := latest_cycle - last_cycle
	var current_stock := clampi(int(orbital_outpost_state.get("fuel_stock", 0)), 0, ORBITAL_FUEL_STOCK_CAPACITY)
	var new_stock := mini(ORBITAL_FUEL_STOCK_CAPACITY, current_stock + delivered_cycles * FUEL_SHIPMENT_DELIVERY_SIZE)
	orbital_outpost_state["fuel_stock"] = new_stock
	orbital_outpost_state["last_fuel_delivery_cycle"] = latest_cycle
	var received := new_stock - current_stock
	if received > 0:
		status_message = "Remessa orbital chegou ao Estaleiro: %d combustível refinado recebido." % received
	else:
		status_message = "Remessa orbital chegou, mas os tanques do Estaleiro já estão cheios."


func _deserialize_orbital_outpost(payload: Dictionary, saved_version: int) -> void:
	orbital_outpost_state.clear()
	if saved_version < 40:
		return
	var current_cycle := _latest_fuel_delivery_cycle()
	var saved_state: Variant = payload.get("orbital_outpost", {})
	if not saved_state is Dictionary or int(saved_state.get("seed", -1)) != world_seed:
		orbital_outpost_state = _new_orbital_outpost_state()
		orbital_outpost_state["last_fuel_delivery_cycle"] = current_cycle
		return
	var same_day := int(saved_state.get("restock_day", world_day_count)) == world_day_count
	var delivery_cycle := current_cycle
	if saved_version >= 41:
		delivery_cycle = clampi(int(saved_state.get("last_fuel_delivery_cycle", current_cycle)), -1, maxi(-1, current_cycle))
	orbital_outpost_state = {
		"seed": world_seed,
		"restock_day": world_day_count,
		"fuel_stock": clampi(int(saved_state.get("fuel_stock", 0)), 0, ORBITAL_FUEL_STOCK_CAPACITY),
		"iron_plate_demand": clampi(int(saved_state.get("iron_plate_demand", OUTPOST_PLATE_DEMAND_PER_DAY)) if same_day else OUTPOST_PLATE_DEMAND_PER_DAY, 0, OUTPOST_PLATE_DEMAND_PER_DAY),
		"last_fuel_delivery_cycle": delivery_cycle,
	}
