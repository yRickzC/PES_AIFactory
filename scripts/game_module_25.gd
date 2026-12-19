extends "res://scripts/game_module_24.gd"

const ORBITAL_OUTPOST_BODY_ID: String = "dry_orbit"
const OUTPOST_FUEL_STOCK_PER_DAY: int = 4
const OUTPOST_PLATE_DEMAND_PER_DAY: int = 6


func _ensure_orbital_outpost_ui() -> void:
	if is_instance_valid(orbital_outpost_ui):
		return
	orbital_outpost_ui = (preload("res://scripts/orbital_outpost_ui.gd") as Script).new()
	add_child(orbital_outpost_ui)
	orbital_outpost_ui.call("setup", self)


func _open_orbital_outpost() -> void:
	if not ship_orbital or ship_current_body_id != ORBITAL_OUTPOST_BODY_ID:
		status_message = "O entreposto só atende naves na órbita do estaleiro."
		return
	if shipyard_open:
		_close_ship_workshop()
	if orbital_map_active:
		_toggle_orbital_map()
	if is_instance_valid(ship_route_ui):
		ship_route_ui.call("close")
	ship_routes_open = false
	_ensure_orbital_outpost_ui()
	orbital_outpost_open = true
	player.call("set_touch_direction", Vector2.ZERO)
	player.set_process(false)
	orbital_outpost_ui.call("open")
	_refresh_hud()


func _close_orbital_outpost() -> void:
	if not orbital_outpost_open:
		return
	orbital_outpost_open = false
	if is_instance_valid(orbital_outpost_ui):
		orbital_outpost_ui.call("close")
	if is_instance_valid(player):
		player.set_process(true)
	status_message = "Entreposto fechado."
	if ship_orbital:
		_ensure_ship_route_ui()
		ship_route_selected_body_id = ship_current_body_id
		ship_routes_open = true
		ship_route_ui.call("open")
	_refresh_hud()


func _on_orbital_outpost_action(action: String) -> void:
	match action:
		"sell_iron_plate": _sell_orbital_iron_plate()
		"buy_refined_fuel": _buy_orbital_refined_fuel()
		"transfer_fuel": _transfer_orbital_fuel_to_ship()
		"close": _close_orbital_outpost()
	if is_instance_valid(orbital_outpost_ui) and orbital_outpost_open:
		orbital_outpost_ui.call("refresh")
	_refresh_hud()


func _orbital_outpost_data() -> Dictionary:
	if orbital_outpost_state.is_empty() or int(orbital_outpost_state.get("seed", -1)) != world_seed or int(orbital_outpost_state.get("restock_day", -1)) != world_day_count:
		orbital_outpost_state = _new_orbital_outpost_state()
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed * 32771 + 520
	var bodies: Dictionary = (_local_star_system()["bodies"] as Dictionary)
	var body: Dictionary = bodies[ORBITAL_OUTPOST_BODY_ID]
	return {
		"id": "outpost_%d_dry" % world_seed,
		"name": "Estaleiro %s" % str(body["name"]),
		"body_id": ORBITAL_OUTPOST_BODY_ID,
		"body_name": str(body["name"]),
		"restock_day": int(orbital_outpost_state["restock_day"]),
		"fuel_stock": int(orbital_outpost_state["fuel_stock"]),
		"iron_plate_demand": int(orbital_outpost_state["iron_plate_demand"]),
		"iron_plate_price": 4 + rng.randi_range(0, 2),
		"refined_fuel_price": 7 + rng.randi_range(0, 2),
		"fuel_stock_limit": OUTPOST_FUEL_STOCK_PER_DAY,
		"iron_plate_demand_limit": OUTPOST_PLATE_DEMAND_PER_DAY,
		"credits": int(inventory.get("credits", 0)),
		"iron_plate_inventory": int(inventory.get("iron_plate", 0)),
		"refined_fuel_inventory": int(inventory.get("refined_fuel", 0)),
		"ship_fuel": ship_fuel,
		"ship_fuel_capacity": int((_ship_stats() as Dictionary)["capacity"]),
	}


func _new_orbital_outpost_state() -> Dictionary:
	return {
		"seed": world_seed,
		"restock_day": world_day_count,
		"fuel_stock": OUTPOST_FUEL_STOCK_PER_DAY,
		"iron_plate_demand": OUTPOST_PLATE_DEMAND_PER_DAY,
	}


func _sell_orbital_iron_plate() -> bool:
	if not _orbital_trade_is_open():
		return false
	var data := _orbital_outpost_data()
	var plate_count := int(inventory.get("iron_plate", 0))
	var demand := int(data["iron_plate_demand"])
	if plate_count <= 0 or demand <= 0:
		status_message = "O estaleiro já cumpriu a demanda de placas de ferro de hoje." if demand <= 0 else "Você não tem placas de ferro para vender."
		return false
	var price := int(data["iron_plate_price"])
	inventory["iron_plate"] = plate_count - 1
	inventory["credits"] = int(inventory.get("credits", 0)) + price
	orbital_outpost_state["iron_plate_demand"] = demand - 1
	status_message = "Vendeu 1 placa de ferro por %d créditos para reparar cascos." % price
	return true


func _buy_orbital_refined_fuel() -> bool:
	if not _orbital_trade_is_open():
		return false
	var data := _orbital_outpost_data()
	var fuel_stock := int(data["fuel_stock"])
	var fuel_price := int(data["refined_fuel_price"])
	var credits := int(inventory.get("credits", 0))
	if fuel_stock <= 0 or credits < fuel_price:
		status_message = "O entreposto não tem combustível hoje." if fuel_stock <= 0 else "Faltam %d créditos para comprar combustível refinado." % (fuel_price - credits)
		return false
	inventory["credits"] = credits - fuel_price
	inventory["refined_fuel"] = int(inventory.get("refined_fuel", 0)) + 1
	orbital_outpost_state["fuel_stock"] = fuel_stock - 1
	status_message = "Comprou 1 combustível refinado por %d créditos." % fuel_price
	return true


func _transfer_orbital_fuel_to_ship() -> bool:
	if not _orbital_trade_is_open():
		return false
	var stats := _ship_stats()
	var available_fuel := int(inventory.get("refined_fuel", 0))
	var available_space := int(stats["capacity"]) - ship_fuel
	if available_fuel <= 0 or available_space <= 0:
		status_message = "Não há combustível refinado disponível." if available_fuel <= 0 else "Os tanques da nave já estão cheios."
		return false
	var transferred := mini(available_fuel, available_space)
	ship_fuel += transferred
	inventory["refined_fuel"] = available_fuel - transferred
	status_message = "Transferiu %d unidade(s) de combustível para a nave." % transferred
	return true


func _orbital_trade_is_open() -> bool:
	return orbital_outpost_open and ship_orbital and ship_current_body_id == ORBITAL_OUTPOST_BODY_ID


func _serialize_orbital_outpost() -> Dictionary:
	_orbital_outpost_data()
	return orbital_outpost_state.duplicate(true)


func _deserialize_orbital_outpost(payload: Dictionary, saved_version: int) -> void:
	orbital_outpost_state.clear()
	if saved_version < 40:
		return
	var saved_state: Variant = payload.get("orbital_outpost", {})
	if not saved_state is Dictionary or int(saved_state.get("seed", -1)) != world_seed or int(saved_state.get("restock_day", -1)) != world_day_count:
		return
	orbital_outpost_state = {
		"seed": world_seed,
		"restock_day": world_day_count,
		"fuel_stock": clampi(int(saved_state.get("fuel_stock", OUTPOST_FUEL_STOCK_PER_DAY)), 0, OUTPOST_FUEL_STOCK_PER_DAY),
		"iron_plate_demand": clampi(int(saved_state.get("iron_plate_demand", OUTPOST_PLATE_DEMAND_PER_DAY)), 0, OUTPOST_PLATE_DEMAND_PER_DAY),
	}
