extends "res://scripts/game_module_22.gd"

const SHIP_HOME_BODY_ID: String = "home_orbit"
const LOCAL_ROUTE_EDGES: Array[Dictionary] = [
	{"from": "home_orbit", "to": "moon_orbit", "distance": 0.62},
	{"from": "home_orbit", "to": "dry_orbit", "distance": 1.25},
	{"from": "moon_orbit", "to": "dry_orbit", "distance": 0.8},
	{"from": "dry_orbit", "to": "ice_orbit", "distance": 1.6},
	{"from": "ice_orbit", "to": "belt_orbit", "distance": 0.9},
]
const LOCAL_BODY_BLUEPRINTS: Array[Dictionary] = [
	{"id": "home_orbit", "kind": "planeta inicial", "distance": 1.0, "radius": 0.12},
	{"id": "moon_orbit", "kind": "lua rochosa", "distance": 0.62, "radius": 0.2},
	{"id": "dry_orbit", "kind": "planeta árido", "distance": 1.25, "radius": 0.29},
	{"id": "ice_orbit", "kind": "planeta gelado", "distance": 2.8, "radius": 0.39},
	{"id": "belt_orbit", "kind": "cinturão de asteroides", "distance": 3.45, "radius": 0.47},
]
const BODY_NAME_STARTS: Array[String] = ["Aru", "Bel", "Cae", "Doru", "Eli", "Fara", "Ganu", "Hes", "Ira", "Juno", "Kora", "Luma"]
const BODY_NAME_ENDS: Array[String] = ["n", "ra", "th", "on", "is", "um", "a", "or", "en", "os", "yr", "el"]


func _ensure_ship_route_ui() -> void:
	if is_instance_valid(ship_route_ui):
		return
	ship_route_ui = (preload("res://scripts/ship_route_ui.gd") as Script).new()
	add_child(ship_route_ui)
	ship_route_ui.call("setup", self)


func _try_grant_guardian_rescue_ship() -> bool:
	if not boss_defeated or orbital_survey_unlocked or ship_orbital or not ship_modules.is_empty() or not ship_crew.is_empty() or ship_fuel > 0:
		return false
	ship_modules = {
		Vector2i.ZERO: "core",
		Vector2i.RIGHT: "hull",
		Vector2i.DOWN: "engine",
		Vector2i.LEFT: "tank",
	}
	ship_finishes = {Vector2i.ZERO: 0, Vector2i.RIGHT: 0, Vector2i.DOWN: 0, Vector2i.LEFT: 0}
	ship_fuel = 3
	ship_orbital = true
	orbital_survey_unlocked = true
	ship_current_body_id = SHIP_HOME_BODY_ID
	ship_route_selected_body_id = SHIP_HOME_BODY_ID
	ship_visited_bodies = {SHIP_HOME_BODY_ID: true}
	return true


func _local_star_system() -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed * 104729 + 8675309
	var bodies: Dictionary = {}
	var used_names: Dictionary = {}
	var star_name := _make_local_body_name(rng, used_names)
	for blueprint_variant in LOCAL_BODY_BLUEPRINTS:
		var blueprint: Dictionary = blueprint_variant
		var body_id := str(blueprint["id"])
		var orbit_angle := rng.randf_range(0.0, TAU)
		var orbit_radius := float(blueprint["radius"])
		var map_position := Vector2(0.5, 0.5) + Vector2(cos(orbit_angle), sin(orbit_angle)) * orbit_radius
		bodies[body_id] = {
			"id": body_id,
			"name": _make_local_body_name(rng, used_names),
			"kind": str(blueprint["kind"]),
			"distance": float(blueprint["distance"]),
			"map_position": map_position,
		}
	return {"star_name": star_name, "bodies": bodies, "routes": LOCAL_ROUTE_EDGES.duplicate(true)}


func _make_local_body_name(rng: RandomNumberGenerator, used_names: Dictionary) -> String:
	for _attempt in range(24):
		var start := BODY_NAME_STARTS[rng.randi_range(0, BODY_NAME_STARTS.size() - 1)]
		var end := BODY_NAME_ENDS[rng.randi_range(0, BODY_NAME_ENDS.size() - 1)]
		var name := start + end
		if not used_names.has(name):
			used_names[name] = true
			return name
	var fallback := "Aster-%d" % used_names.size()
	used_names[fallback] = true
	return fallback


func _ship_route_distance(from_id: String, to_id: String) -> float:
	for route_variant in LOCAL_ROUTE_EDGES:
		var route: Dictionary = route_variant
		var forward := str(route["from"]) == from_id and str(route["to"]) == to_id
		var reverse := str(route["from"]) == to_id and str(route["to"]) == from_id
		if forward or reverse:
			return float(route["distance"])
	return -1.0


func _ship_route_cost(from_id: String, to_id: String) -> int:
	var distance := _ship_route_distance(from_id, to_id)
	if distance < 0.0:
		return -1
	var stats := _ship_stats()
	var mass := maxi(1, int(stats["mass"]))
	var thrust := maxi(1, int(stats["thrust"]))
	return maxi(1, int(ceil(distance * float(mass) / float(thrust))))


func _ship_minimum_return_fuel(from_id: String) -> int:
	var system := _local_star_system()
	var bodies: Dictionary = system["bodies"]
	if not bodies.has(from_id):
		return -1
	if from_id == SHIP_HOME_BODY_ID:
		return 0
	var best_cost: Dictionary = {}
	var pending: Array[String] = []
	for body_id_variant in bodies.keys():
		var body_id := str(body_id_variant)
		best_cost[body_id] = 2147483647
		pending.append(body_id)
	best_cost[from_id] = 0
	while not pending.is_empty():
		var current_id := ""
		var current_cost := 2147483647
		for candidate_id in pending:
			var candidate_cost := int(best_cost[candidate_id])
			if candidate_cost < current_cost:
				current_id = candidate_id
				current_cost = candidate_cost
		if current_id.is_empty() or current_cost >= 2147483647:
			break
		if current_id == SHIP_HOME_BODY_ID:
			return current_cost
		pending.erase(current_id)
		for route_variant in system["routes"]:
			var route: Dictionary = route_variant
			var neighbor_id := ""
			if str(route["from"]) == current_id:
				neighbor_id = str(route["to"])
			elif str(route["to"]) == current_id:
				neighbor_id = str(route["from"])
			if neighbor_id.is_empty() or not pending.has(neighbor_id):
				continue
			var edge_cost := _ship_route_cost(current_id, neighbor_id)
			var candidate_total := current_cost + edge_cost
			if candidate_total < int(best_cost[neighbor_id]):
				best_cost[neighbor_id] = candidate_total
	var home_cost := int(best_cost.get(SHIP_HOME_BODY_ID, -1))
	return home_cost if home_cost < 2147483647 else -1


func _ship_route_preview(destination_id: String) -> Dictionary:
	var system := _local_star_system()
	var bodies: Dictionary = system["bodies"]
	var distance := _ship_route_distance(ship_current_body_id, destination_id)
	var preview := {"can_travel": false, "distance": distance, "cost": -1, "return_fuel": -1, "required_fuel": -1, "fuel_after": ship_fuel, "reason": ""}
	if not ship_orbital or not bool(_ship_stats()["ready"]):
		preview["reason"] = "Lance uma nave válida antes de planejar rotas."
		return preview
	if not bodies.has(ship_current_body_id) or not bodies.has(destination_id):
		preview["reason"] = "O destino não existe neste sistema local."
		return preview
	if destination_id == ship_current_body_id:
		preview["reason"] = "A nave já está nesta órbita."
		return preview
	if distance < 0.0:
		preview["reason"] = "Não há uma rota direta entre estes corpos."
		return preview
	var cost := _ship_route_cost(ship_current_body_id, destination_id)
	var return_fuel := _ship_minimum_return_fuel(destination_id)
	if return_fuel < 0:
		preview["reason"] = "Este destino não tem uma rota de volta ao planeta inicial."
		return preview
	var required := cost + return_fuel
	preview["cost"] = cost
	preview["return_fuel"] = return_fuel
	preview["required_fuel"] = required
	preview["fuel_after"] = ship_fuel - cost
	preview["can_travel"] = ship_fuel >= required
	if not bool(preview["can_travel"]):
		preview["reason"] = "A viagem exige %d de combustível, incluindo %d para a volta." % [required, return_fuel]
	return preview


func _select_ship_route_destination(body_id: String) -> void:
	var bodies: Dictionary = _local_star_system()["bodies"]
	if not bodies.has(body_id):
		return
	ship_route_selected_body_id = body_id
	var preview := _ship_route_preview(body_id)
	status_message = str(preview["reason"]) if not str(preview["reason"]).is_empty() else "Rota selecionada. Combustível após a chegada: %d." % int(preview["fuel_after"])
	if is_instance_valid(ship_route_ui):
		ship_route_ui.call("refresh")


func _travel_to_selected_ship_route() -> void:
	var preview := _ship_route_preview(ship_route_selected_body_id)
	if not bool(preview["can_travel"]):
		status_message = str(preview["reason"])
		if is_instance_valid(ship_route_ui):
			ship_route_ui.call("refresh")
		return
	var system := _local_star_system()
	var bodies: Dictionary = system["bodies"]
	var destination: Dictionary = bodies[ship_route_selected_body_id]
	ship_fuel -= int(preview["cost"])
	ship_current_body_id = ship_route_selected_body_id
	ship_visited_bodies[ship_current_body_id] = true
	status_message = "Nave em órbita de %s; %d combustível restante. A reserva de retorno está protegida." % [str(destination["name"]), ship_fuel]
	queue_redraw()
	_refresh_hud()
	if is_instance_valid(ship_route_ui):
		ship_route_ui.call("refresh")


func _ensure_ship_routes_open() -> void:
	if not orbital_survey_unlocked or not ship_orbital:
		status_message = "Explore a caverna e vença o Guardião, ou lance um satélite e uma nave pela fábrica para abrir as rotas."
		return
	if shipyard_open:
		_close_ship_workshop()
	if orbital_map_active:
		_toggle_orbital_map()
	_ensure_ship_route_ui()
	ship_route_selected_body_id = ship_current_body_id
	ship_routes_open = true
	ship_route_ui.call("open")
	_refresh_hud()
	queue_redraw()


func _close_ship_routes() -> void:
	ship_routes_open = false
	if is_instance_valid(ship_route_ui):
		ship_route_ui.call("close")
	_refresh_hud()
	queue_redraw()


func _on_ship_route_action(action: String) -> void:
	match action:
		"travel": _travel_to_selected_ship_route()
		"inspect_cargo": _inspect_active_cargo_ship()
		"market": call("_open_orbital_outpost")
		"close": _close_ship_routes()
	if is_instance_valid(ship_route_ui):
		ship_route_ui.call("refresh")
	_refresh_hud()


func _serialize_ship_navigation() -> Dictionary:
	var visited_rows: Array[String] = []
	var bodies: Dictionary = _local_star_system()["bodies"]
	for body_id_variant in ship_visited_bodies.keys():
		var body_id := str(body_id_variant)
		if bool(ship_visited_bodies[body_id]) and bodies.has(body_id):
			visited_rows.append(body_id)
	visited_rows.sort()
	return {"body_id": ship_current_body_id, "visited": visited_rows}


func _deserialize_ship_navigation(payload: Dictionary, saved_version: int) -> void:
	ship_current_body_id = SHIP_HOME_BODY_ID
	ship_visited_bodies = {SHIP_HOME_BODY_ID: true}
	ship_route_selected_body_id = SHIP_HOME_BODY_ID
	ship_routes_open = false
	if saved_version < 38 or not ship_orbital:
		return
	var saved_navigation: Variant = payload.get("ship_navigation", {})
	if not saved_navigation is Dictionary:
		return
	var bodies: Dictionary = _local_star_system()["bodies"]
	var saved_body_id := str(saved_navigation.get("body_id", SHIP_HOME_BODY_ID))
	if bodies.has(saved_body_id):
		ship_current_body_id = saved_body_id
	var saved_visits: Variant = saved_navigation.get("visited", [])
	if saved_visits is Array:
		for body_id_variant in saved_visits:
			var body_id := str(body_id_variant)
			if bodies.has(body_id):
				ship_visited_bodies[body_id] = true
	ship_visited_bodies[SHIP_HOME_BODY_ID] = true
	if is_instance_valid(ship_route_ui):
		ship_route_ui.call("close")
		ship_route_ui.call("refresh")
