extends "res://scripts/game_module_39.gd"

const PlanetaryExpeditionWorld = preload("res://scripts/planetary_expedition_world.gd")
const EXPEDITION_SURFACE_BODIES: Array[String] = ["moon_orbit", "dry_orbit", "temperate_orbit", "ice_orbit", "g2_moon_orbit", "g2_dry_orbit", "g2_temperate_orbit", "g2_ice_orbit"]
const EXPEDITION_DESCENT_FUEL: int = 1
const EXPEDITION_RETURN_FUEL: int = 1
const EXPEDITION_WORLD_SIZE: int = 80

var planetary_expedition_active: bool = false
var planetary_expedition_body_id: String = ""
var planetary_expedition_home_position: Vector2 = Vector2.ZERO
var planetary_expedition_home_layer: String = "surface"
var planetary_expedition_return_reserved: bool = false
var planetary_expedition_surface: Dictionary = {}
var planetary_expedition_worlds: Dictionary = {}
var planetary_expedition_ui: CanvasLayer


func _generate_world() -> void:
	super._generate_world()
	planetary_expedition_active = false
	planetary_expedition_body_id = ""
	planetary_expedition_home_layer = "surface"
	planetary_expedition_return_reserved = false
	planetary_expedition_surface.clear()
	planetary_expedition_worlds.clear()


func _ensure_planetary_expedition_ui() -> void:
	if is_instance_valid(planetary_expedition_ui):
		return
	planetary_expedition_ui = (preload("res://scripts/planetary_expedition_ui.gd") as Script).new()
	add_child(planetary_expedition_ui)
	planetary_expedition_ui.call("setup", self)
	planetary_expedition_ui.connect("return_requested", Callable(self, "_return_from_planetary_expedition"))


func _planetary_expedition_status(body_id: String) -> Dictionary:
	if not EXPEDITION_SURFACE_BODIES.has(body_id):
		return {"ready": false, "message": "Este corpo não tem superfície explorável neste pacote."}
	if planetary_expedition_active:
		return {"ready": false, "message": "A cápsula já está na superfície. Volte à nave primeiro."}
	if not bool(surveyed_body_ids.get(body_id, false)):
		return {"ready": false, "message": "Faça um levantamento orbital deste corpo primeiro."}
	var report := _get_orbital_survey_report(body_id)
	if report.is_empty() or not bool(report.get("has_surface", false)):
		return {"ready": false, "message": "O levantamento não encontrou uma superfície sólida."}
	if not ship_orbital or not bool(_ship_stats()["ready"]):
		return {"ready": false, "message": "Lance uma nave válida antes da expedição."}
	if body_id != ship_current_body_id:
		return {"ready": false, "message": "Viaje até este corpo antes de descer."}
	if not ship_modules.values().has("boarding_pod"):
		return {"ready": false, "message": "Instale uma cápsula de abordagem na doca do planeta inicial."}
	if int(inventory.get("stone_pickaxe", 0)) <= 0:
		return {"ready": false, "message": "Fabrique uma picareta de pedra antes de descer."}
	var return_fuel := _ship_minimum_return_fuel(ship_current_body_id)
	if return_fuel < 0:
		return {"ready": false, "message": "Não há rota de retorno para a nave."}
	var total_cost := return_fuel + EXPEDITION_DESCENT_FUEL + EXPEDITION_RETURN_FUEL
	if ship_fuel < total_cost:
		return {"ready": false, "message": "A descida e subida exigem 2 combustíveis além das %d unidades de retorno." % return_fuel}
	return {"ready": true, "message": "Cápsula pronta · 1 combustível para descer e 1 reservado para subir."}


func _deploy_planetary_capsule() -> bool:
	var body_id := ship_route_selected_body_id
	var status := _planetary_expedition_status(body_id)
	if not bool(status["ready"]):
		status_message = str(status["message"])
		return false
	planetary_expedition_home_position = player.position
	planetary_expedition_home_layer = current_layer if ["surface", "cave"].has(current_layer) else "surface"
	planetary_expedition_body_id = body_id
	planetary_expedition_return_reserved = true
	planetary_expedition_active = true
	ship_fuel -= EXPEDITION_DESCENT_FUEL
	if bool(vehicle_state.get("mounted", false)):
		vehicle_state["mounted"] = false
		vehicle_state["position"] = player.position
	_close_ship_routes()
	selected_building = ""
	current_layer = "expedition"
	_build_active_planetary_surface()
	var spawn: Vector2i = planetary_expedition_surface["spawn"]
	player.position = _cell_center(spawn)
	player.call("set_touch_direction", Vector2.ZERO)
	_ensure_planetary_expedition_ui()
	planetary_expedition_ui.call("open", body_id)
	var body: Dictionary = (_local_star_system()["bodies"] as Dictionary)[body_id]
	status_message = "Cápsula pousou em %s; a nave principal continua em órbita." % str(body["name"])
	queue_redraw()
	_refresh_hud()
	return true


func _return_from_planetary_expedition() -> bool:
	if not planetary_expedition_active:
		return false
	var return_reserve := _ship_minimum_return_fuel(ship_current_body_id)
	if not planetary_expedition_return_reserved or return_reserve < 0 or ship_fuel < return_reserve + EXPEDITION_RETURN_FUEL:
		status_message = "A subida precisa do combustível reservado; a cápsula aguarda com você a bordo."
		if is_instance_valid(planetary_expedition_ui):
			planetary_expedition_ui.call("refresh")
		return false
	_save_active_planetary_surface()
	ship_fuel -= EXPEDITION_RETURN_FUEL
	planetary_expedition_active = false
	planetary_expedition_return_reserved = false
	current_layer = planetary_expedition_home_layer
	player.position = planetary_expedition_home_position
	player.call("set_touch_direction", Vector2.ZERO)
	planetary_expedition_body_id = ""
	planetary_expedition_home_layer = "surface"
	planetary_expedition_surface.clear()
	if is_instance_valid(planetary_expedition_ui):
		planetary_expedition_ui.call("close")
	status_message = "Cápsula retornou à nave; a nave continua em órbita e a base ficou intacta."
	queue_redraw()
	_refresh_hud()
	return true


func _on_ship_route_action(action: String) -> void:
	if action == "expedition":
		_deploy_planetary_capsule()
		if is_instance_valid(ship_route_ui):
			ship_route_ui.call("refresh")
		return
	super._on_ship_route_action(action)


func _build_active_planetary_surface() -> void:
	var report: Dictionary = _get_orbital_survey_report(planetary_expedition_body_id)
	if report.is_empty():
		planetary_expedition_surface.clear()
		return
	var generator = PlanetaryExpeditionWorld.new()
	planetary_expedition_surface = generator.generate(world_seed, planetary_expedition_body_id, str(report["body_class"]), report, EXPEDITION_WORLD_SIZE)
	_apply_saved_planetary_deposits()


func _save_active_planetary_surface() -> void:
	if not planetary_expedition_active or planetary_expedition_surface.is_empty():
		return
	var deposits: Array[Dictionary] = []
	var active_resources: Dictionary = planetary_expedition_surface["resources"]
	for cell_variant in active_resources.keys():
		var cell: Vector2i = cell_variant
		var deposit: Dictionary = active_resources[cell]
		deposits.append({"x": cell.x, "y": cell.y, "kind": str(deposit.get("kind", "")), "remaining": int(deposit.get("remaining", 0)), "maximum": int(deposit.get("maximum", 0))})
	deposits.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["y"]) < int(b["y"]) if int(a["y"]) != int(b["y"]) else int(a["x"]) < int(b["x"])
	)
	planetary_expedition_worlds[planetary_expedition_body_id] = {"deposits": deposits}


func _apply_saved_planetary_deposits() -> void:
	if not planetary_expedition_worlds.has(planetary_expedition_body_id):
		return
	var saved_world: Dictionary = planetary_expedition_worlds[planetary_expedition_body_id]
	var rows: Variant = saved_world.get("deposits", [])
	if not rows is Array:
		return
	var active_resources: Dictionary = planetary_expedition_surface.get("resources", {})
	for row_variant in rows:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var cell := Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
		if not active_resources.has(cell):
			continue
		var deposit: Dictionary = active_resources[cell]
		if str(row.get("kind", "")) != str(deposit.get("kind", "")):
			continue
		deposit["remaining"] = clampi(int(row.get("remaining", deposit.get("remaining", 0))), 0, int(deposit.get("maximum", 0)))
		active_resources[cell] = deposit
	planetary_expedition_surface["resources"] = active_resources


func _draw_planetary_expedition() -> void:
	if planetary_expedition_surface.is_empty():
		return
	var expedition_terrain: Dictionary = planetary_expedition_surface["terrain"]
	var expedition_biomes: Dictionary = planetary_expedition_surface["biomes"]
	var expedition_resources: Dictionary = planetary_expedition_surface["resources"]
	var size := int(planetary_expedition_surface["size"])
	var viewport_size: Vector2 = get_viewport_rect().size / camera.zoom
	var half_view := viewport_size * 0.5
	var min_cell := _world_to_cell(camera.global_position - half_view) - Vector2i.ONE
	var max_cell := _world_to_cell(camera.global_position + half_view) + Vector2i.ONE
	min_cell.x = clampi(min_cell.x, 0, size - 1)
	min_cell.y = clampi(min_cell.y, 0, size - 1)
	max_cell.x = clampi(max_cell.x, 0, size - 1)
	max_cell.y = clampi(max_cell.y, 0, size - 1)
	var seed_value := int(planetary_expedition_surface["seed"])
	for y in range(min_cell.y, max_cell.y + 1):
		for x in range(min_cell.x, max_cell.x + 1):
			var cell := Vector2i(x, y)
			var tile_rect := Rect2(Vector2(cell) * TILE_SIZE, Vector2(TILE_SIZE, TILE_SIZE))
			var tile_kind := "grass"
			match int(expedition_terrain.get(cell, TERRAIN_WATER)):
				TERRAIN_WATER: tile_kind = "water"
				TERRAIN_ROCK: tile_kind = "rock"
				TERRAIN_LAVA: tile_kind = "lava"
			var biome := str(expedition_biomes.get(cell, BIOME_HIGHLANDS))
			var variant := posmod(cell.x * 17 + cell.y * 31 + seed_value, 4)
			draw_texture_rect(PixelArt.terrain_texture(tile_kind, biome, variant), tile_rect, false)
			if expedition_resources.has(cell):
				var deposit: Dictionary = expedition_resources[cell]
				if int(deposit.get("remaining", 0)) > 0:
					draw_circle(tile_rect.get_center(), 12.0, Color("14201f"))
					draw_texture_rect(PixelArt.inventory_texture(str(deposit.get("kind", ""))), Rect2(tile_rect.position + Vector2(8.0, 8.0), Vector2(16.0, 16.0)), false)


func _mine_at_mouse() -> void:
	if current_layer != "expedition":
		super._mine_at_mouse()
		return
	var cell := _world_to_cell(get_global_mouse_position())
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * (3.5 + _equipment_mining_reach_bonus()):
		status_message = "Aponte para um depósito próximo."
		return
	_mine_cell(cell)


func _mine_cell(cell: Vector2i) -> bool:
	if current_layer != "expedition":
		return super._mine_cell(cell)
	var mission_resources: Dictionary = planetary_expedition_surface.get("resources", {})
	if not mission_resources.has(cell):
		status_message = "Não há depósito neste ponto."
		return false
	var deposit: Dictionary = mission_resources[cell]
	var remaining := int(deposit.get("remaining", 0))
	if remaining <= 0:
		status_message = "Este depósito da superfície se esgotou."
		return false
	if int(inventory.get("stone_pickaxe", 0)) <= 0:
		status_message = "Você precisa de uma picareta de pedra para minerar este depósito."
		return false
	var kind := str(deposit.get("kind", ""))
	player.play_action("stone_pickaxe" if int(inventory.get("stone_pickaxe", 0)) > 0 else "")
	world_impact_timers[cell] = 0.22
	deposit["remaining"] = remaining - 1
	mission_resources[cell] = deposit
	planetary_expedition_surface["resources"] = mission_resources
	inventory[kind] = int(inventory.get(kind, 0)) + 1
	_mark_element_discovered(kind)
	status_message = "+1 %s (%d restantes neste corpo)." % [_item_name(kind), remaining - 1]
	if is_instance_valid(planetary_expedition_ui):
		planetary_expedition_ui.call("refresh")
	queue_redraw()
	return true


func is_walkable(world_position: Vector2) -> bool:
	if current_layer != "expedition":
		return super.is_walkable(world_position)
	var cell := _world_to_cell(world_position)
	var size := int(planetary_expedition_surface.get("size", 0))
	return cell.x >= 0 and cell.y >= 0 and cell.x < size and cell.y < size and int((planetary_expedition_surface.get("terrain", {}) as Dictionary).get(cell, TERRAIN_WATER)) != TERRAIN_WATER


func _toggle_cave_layer() -> void:
	if current_layer == "expedition":
		status_message = "Use o botão da cápsula para voltar à nave."
		return
	super._toggle_cave_layer()


func _layer_name() -> String:
	if current_layer != "expedition":
		return super._layer_name()
	var bodies: Dictionary = _local_star_system()["bodies"]
	return "Expedição · %s" % str(bodies.get(planetary_expedition_body_id, {}).get("name", "superfície orbital"))


func _serialize_planetary_expedition() -> Dictionary:
	_save_active_planetary_surface()
	var body_ids: Array = planetary_expedition_worlds.keys()
	body_ids.sort()
	var world_rows: Array[Dictionary] = []
	for body_id_variant in body_ids:
		var body_id := str(body_id_variant)
		var saved: Dictionary = planetary_expedition_worlds[body_id]
		world_rows.append({"body_id": body_id, "deposits": (saved.get("deposits", []) as Array).duplicate(true)})
	return {"worlds": world_rows, "active": planetary_expedition_active, "body_id": planetary_expedition_body_id, "home_player": [planetary_expedition_home_position.x, planetary_expedition_home_position.y], "home_layer": planetary_expedition_home_layer, "mission_player": [player.position.x, player.position.y], "return_reserved": planetary_expedition_return_reserved}


func _deserialize_planetary_expedition(payload: Dictionary, saved_version: int) -> void:
	planetary_expedition_worlds.clear()
	planetary_expedition_surface.clear()
	planetary_expedition_active = false
	planetary_expedition_body_id = ""
	planetary_expedition_home_layer = "surface"
	planetary_expedition_return_reserved = false
	if saved_version < 49:
		return
	var saved: Variant = payload.get("planetary_expedition", {})
	if not saved is Dictionary:
		return
	var saved_worlds: Variant = saved.get("worlds", [])
	if saved_worlds is Array:
		for world_variant in saved_worlds:
			if not world_variant is Dictionary:
				continue
			var row: Dictionary = world_variant
			var body_id := str(row.get("body_id", ""))
			if not EXPEDITION_SURFACE_BODIES.has(body_id):
				continue
			var deposits: Array[Dictionary] = []
			var saved_deposits: Variant = row.get("deposits", [])
			if saved_deposits is Array:
				for deposit_variant in saved_deposits:
					if not deposit_variant is Dictionary:
						continue
					var deposit: Dictionary = deposit_variant
					var cell := Vector2i(int(deposit.get("x", -1)), int(deposit.get("y", -1)))
					var kind := str(deposit.get("kind", ""))
					if cell.x < 0 or cell.y < 0 or cell.x >= EXPEDITION_WORLD_SIZE or cell.y >= EXPEDITION_WORLD_SIZE or not periodic_element_by_id.has(kind):
						continue
					deposits.append({"x": cell.x, "y": cell.y, "kind": kind, "remaining": clampi(int(deposit.get("remaining", 0)), 0, 1000), "maximum": clampi(int(deposit.get("maximum", 0)), 1, 1000)})
			planetary_expedition_worlds[body_id] = {"deposits": deposits}
	if not bool(saved.get("active", false)):
		return
	var body_id := str(saved.get("body_id", ""))
	if not EXPEDITION_SURFACE_BODIES.has(body_id) or not ship_orbital or body_id != ship_current_body_id or not bool(surveyed_body_ids.get(body_id, false)) or not ship_modules.values().has("boarding_pod"):
		return
	var saved_home_layer := str(saved.get("home_layer", "surface"))
	planetary_expedition_home_layer = saved_home_layer if ["surface", "cave"].has(saved_home_layer) else "surface"
	var home_position: Variant = saved.get("home_player", [])
	planetary_expedition_home_position = _cell_center(spawn_cell)
	if home_position is Array and home_position.size() >= 2:
		var candidate_home := Vector2(float(home_position[0]), float(home_position[1]))
		var home_cell := _world_to_cell(candidate_home)
		var home_layer_walkable := planetary_expedition_home_layer == "cave" or int(terrain.get(home_cell, TERRAIN_WATER)) != TERRAIN_WATER
		if home_cell.x >= 0 and home_cell.y >= 0 and home_cell.x < WORLD_SIZE and home_cell.y < WORLD_SIZE and home_layer_walkable:
			planetary_expedition_home_position = candidate_home
	var return_reserve := _ship_minimum_return_fuel(body_id)
	if not bool(saved.get("return_reserved", false)) or return_reserve < 0 or ship_fuel < return_reserve + EXPEDITION_RETURN_FUEL:
		return
	planetary_expedition_body_id = body_id
	planetary_expedition_active = true
	planetary_expedition_return_reserved = true
	_build_active_planetary_surface()
	if planetary_expedition_surface.is_empty():
		planetary_expedition_active = false
		planetary_expedition_body_id = ""
		planetary_expedition_return_reserved = false
		return
	current_layer = "expedition"
	var mission_position: Variant = saved.get("mission_player", [])
	if mission_position is Array and mission_position.size() >= 2:
		var candidate_mission := Vector2(float(mission_position[0]), float(mission_position[1]))
		if is_walkable(candidate_mission):
			player.position = candidate_mission
		else:
			player.position = _cell_center(planetary_expedition_surface["spawn"])
	else:
		player.position = _cell_center(planetary_expedition_surface["spawn"])
	_ensure_planetary_expedition_ui()
	planetary_expedition_ui.call("open", body_id)
