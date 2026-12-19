extends "res://scripts/game_module_04.gd"

func _draw_building(cell: Vector2i, tile_rect: Rect2, building: Dictionary) -> void:
	var center := tile_rect.position + tile_rect.size * 0.5
	var kind := str(building.get("kind", ""))
	if kind == "rail_track":
		_draw_rail_track(cell, tile_rect, center)
		return
	var sprite_size := Vector2(32.0, 32.0) if kind != "farm_plot" else Vector2(30.0, 30.0)
	draw_texture_rect(PixelItemArt.texture_for(kind), Rect2(center - sprite_size * 0.5, sprite_size), false)
	var direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
	var arrow := Vector2(DIRECTIONS[direction])
	if ["drill", "advanced_drill", "electric_drill", "pumpjack", "fluid_pipe", "belt", "fast_belt", "belt_splitter", "belt_merger", "belt_crossing", "storage_depot", "smelter", "wire_mill", "circuit_assembler"].has(kind):
		_draw_direction_arrow(center, arrow)
	if ["belt", "fast_belt", "belt_splitter", "belt_merger"].has(kind):
		_draw_cargo_icon(center, str(building.get("cargo", "")))
	elif kind == "belt_crossing":
		_draw_cargo_icon(center + Vector2(-6.0, 0.0), str(building.get("cross_horizontal_cargo", "")))
		_draw_cargo_icon(center + Vector2(6.0, 0.0), str(building.get("cross_vertical_cargo", "")))
	match kind:
		"fluid_pipe":
			if not str(building.get("fluid_cargo", "")).is_empty():
				draw_circle(center, 3.0, Color("8de0dc"))
		"oil_tank":
			var tank_fill := clampf(float(building.get("crude_oil", 0)) / float(OIL_TANK_CAPACITY), 0.0, 1.0)
			if tank_fill > 0.0:
				draw_rect(Rect2(center + Vector2(-7.0, 7.0 - tank_fill * 13.0), Vector2(14.0, tank_fill * 13.0)), Color("a94d43"))
		"power_generator":
			var charge := clampf(float(building.get("power_charge", 0)) / float(POWER_GENERATOR_CHARGE_CAPACITY), 0.0, 1.0)
			draw_rect(Rect2(tile_rect.position + Vector2(4.0, 26.0), Vector2(24.0, 3.0)), Color("333b39"))
			if charge > 0.0:
				draw_rect(Rect2(tile_rect.position + Vector2(4.0, 26.0), Vector2(24.0 * charge, 3.0)), Color("95c982"))
		"orbital_launch_pad":
			_draw_status_light(center, Color("80c6bb") if orbital_survey_unlocked else Color("82919a"))
		"drill", "advanced_drill", "electric_drill", "pumpjack", "refinery", "heater", "cooler":
			var state := str(power_consumer_states.get(cell, "disconnected"))
			var light := Color("87c879") if state == "powered" else Color("e3a65f") if state == "unpowered" else Color("858b8d")
			if kind == "electric_drill" or kind == "pumpjack" or kind == "refinery" or kind == "heater" or kind == "cooler":
				_draw_status_light(center, light)
		"smelter":
			var recipe_mode := _normalize_smelter_recipe_mode(building.get("smelter_recipe_mode", "automatic"))
			var badge_rect := _smelter_recipe_badge_rect(tile_rect, DIRECTIONS[direction])
			var badge_color := Color("888d94")
			match recipe_mode:
				"copper_plate": badge_color = Color("68b4c0")
				"iron_plate": badge_color = Color("d0aa65")
				"steel_plate": badge_color = Color("d9825f")
			draw_rect(badge_rect, Color("25272a"))
			draw_rect(badge_rect, badge_color, false, 1.0)
			draw_string(ThemeDB.fallback_font, badge_rect.position + Vector2(1.0, 7.5), _smelter_recipe_badge_text(recipe_mode), HORIZONTAL_ALIGNMENT_LEFT, badge_rect.size.x - 2.0, 7, Color("fff3df"))
		"storage_depot":
			var filter_id := str(building.get("storage_output_filter", ""))
			if not filter_id.is_empty():
				draw_texture_rect(PixelItemArt.texture_for(filter_id), Rect2(center + Vector2(5.0, -12.0), Vector2(10.0, 10.0)), false)
		"farm_plot":
			var crop_state := str(building.get("crop_state", "empty"))
			if crop_state == "ripe":
				draw_texture_rect(PixelItemArt.texture_for("field_food"), Rect2(center + Vector2(4.0, -9.0), Vector2(12.0, 12.0)), false)
			elif crop_state == "growing":
				draw_line(center + Vector2(-6.0, 7.0), center + Vector2(-6.0, -3.0), Color("95d75d"), 3.0)
				draw_line(center + Vector2(6.0, 7.0), center + Vector2(6.0, -3.0), Color("b2e46b"), 3.0)


func _draw_rail_track(cell: Vector2i, tile_rect: Rect2, center: Vector2) -> void:
	draw_rect(tile_rect, Color("51493d"))
	var horizontal := false
	for direction in [0, 2]:
		var neighbor := cell + DIRECTIONS[direction]
		if buildings.has(neighbor) and ["rail_track", "storage_depot"].has(str(buildings[neighbor].get("kind", ""))):
			horizontal = true
			break
	if horizontal:
		for offset in [-8.0, 8.0]:
			draw_line(center + Vector2(-14.0, offset), center + Vector2(14.0, offset), Color("d6d0b9"), 2.0)
		for offset in [-10.0, 0.0, 10.0]:
			draw_line(center + Vector2(offset, -11.0), center + Vector2(offset, 11.0), Color("795b43"), 2.0)
	else:
		for offset in [-8.0, 8.0]:
			draw_line(center + Vector2(offset, -14.0), center + Vector2(offset, 14.0), Color("d6d0b9"), 2.0)
		for offset in [-10.0, 0.0, 10.0]:
			draw_line(center + Vector2(-11.0, offset), center + Vector2(11.0, offset), Color("795b43"), 2.0)


func _draw_direction_arrow(center: Vector2, direction: Vector2) -> void:
	var tip := center + direction * 12.0
	var side := Vector2(-direction.y, direction.x)
	draw_line(center - direction * 6.0, tip, Color("fff0bc"), 2.0)
	draw_line(tip, tip - direction * 5.0 + side * 3.0, Color("fff0bc"), 2.0)
	draw_line(tip, tip - direction * 5.0 - side * 3.0, Color("fff0bc"), 2.0)


func _draw_cargo_icon(center: Vector2, item_id: String) -> void:
	if item_id.is_empty():
		return
	draw_texture_rect(PixelItemArt.texture_for(item_id), Rect2(center - Vector2(5.0, 5.0), Vector2(10.0, 10.0)), false)


func _draw_status_light(center: Vector2, color: Color) -> void:
	draw_circle(center + Vector2(11.0, -11.0), 3.0, Color("282b2d"))
	draw_circle(center + Vector2(11.0, -11.0), 2.0, color)


func _draw_player_goal() -> void:
	var world_rect := Rect2(Vector2.ZERO, Vector2(WORLD_SIZE, WORLD_SIZE) * TILE_SIZE)
	draw_rect(world_rect, Color("141a1d"), false, 4.0)


func _default_rail_train_state() -> Dictionary:
	return {
		"exists": false,
		"route": [],
		"station_a": Vector2i(-1, -1),
		"station_b": Vector2i(-1, -1),
		"axis_direction": 0,
		"track_index": 0,
		"target_index": 0,
		"phase": "",
		"travel_direction": 0,
		"travel_progress": 0.0,
		"timer": 0.0,
		"cargo": [],
		"fuel": 0,
	}


func _scan_rail_side(start_cell: Vector2i, direction: int) -> Dictionary:
	if not buildings.has(start_cell) or str(buildings[start_cell].get("kind", "")) != "rail_track":
		return {"valid": false, "error": "A locomotiva precisa ficar sobre um trilho."}
	var track_cells: Array = [start_cell]
	var cursor := start_cell
	var side_directions: Array[int] = [posmod(direction + 1, DIRECTIONS.size()), posmod(direction + 3, DIRECTIONS.size())]
	for _step in range(WORLD_SIZE):
		for side_direction in side_directions:
			var side_cell := cursor + DIRECTIONS[side_direction]
			if not buildings.has(side_cell):
				continue
			var side_kind := str(buildings[side_cell].get("kind", ""))
			if side_kind == "rail_track" or side_kind == "storage_depot":
				return {"valid": false, "error": "A linha não pode ter curvas ou ramificações."}
		var next_cell := cursor + DIRECTIONS[direction]
		if not buildings.has(next_cell):
			return {"valid": false, "error": "A linha precisa terminar em dois depósitos conectados."}
		var next_kind := str(buildings[next_cell].get("kind", ""))
		if next_kind == "storage_depot":
			return {"valid": true, "station": next_cell, "tracks": track_cells}
		if next_kind != "rail_track":
			return {"valid": false, "error": "A linha precisa ser contínua até os dois depósitos."}
		track_cells.append(next_cell)
		cursor = next_cell
	return {"valid": false, "error": "A rota ficou maior que o limite do mundo."}


func _rail_station_has_only_route_link(station: Vector2i, link_direction: int) -> bool:
	for direction in range(DIRECTIONS.size()):
		if direction == link_direction:
			continue
		var neighbor := station + DIRECTIONS[direction]
		if not buildings.has(neighbor):
			continue
		var neighbor_kind := str(buildings[neighbor].get("kind", ""))
		if neighbor_kind == "rail_track" or neighbor_kind == "storage_depot":
			return false
	return true


func _build_rail_route(start_cell: Vector2i, direction: int) -> Dictionary:
	if direction < 0 or direction >= DIRECTIONS.size():
		return {"valid": false, "error": "Escolha uma orientação válida para a locomotiva."}
	var forward := _scan_rail_side(start_cell, direction)
	if not bool(forward.get("valid", false)):
		return forward
	var reverse_direction := posmod(direction + 2, DIRECTIONS.size())
	var backward := _scan_rail_side(start_cell, reverse_direction)
	if not bool(backward.get("valid", false)):
		return backward
	var station_a: Vector2i = backward.get("station", Vector2i(-1, -1))
	var station_b: Vector2i = forward.get("station", Vector2i(-1, -1))
	if station_a == station_b:
		return {"valid": false, "error": "A rota precisa ligar dois depósitos distintos."}
	if not _rail_station_has_only_route_link(station_a, direction) or not _rail_station_has_only_route_link(station_b, reverse_direction):
		return {"valid": false, "error": "Cada depósito da rota precisa ter uma única ligação de trilho."}
	var route: Array = []
	var backward_tracks: Array = backward.get("tracks", [])
	for index in range(backward_tracks.size() - 1, -1, -1):
		route.append(backward_tracks[index])
	var forward_tracks: Array = forward.get("tracks", [])
	for index in range(1, forward_tracks.size()):
		route.append(forward_tracks[index])
	if route.size() < 2:
		return {"valid": false, "error": "A rota precisa de pelo menos dois segmentos de trilho."}
	return {"valid": true, "route": route, "station_a": station_a, "station_b": station_b, "axis_direction": direction}


func _can_place_rail_locomotive(cell: Vector2i) -> bool:
	if current_layer != "surface" or bool(rail_train.get("exists", false)) or not buildings.has(cell):
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA and not lava_foundations.has(cell):
		return false
	if str(buildings[cell].get("kind", "")) != "rail_track" or player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		return false
	for item in VEHICLE_COSTS["rail_locomotive"]:
		if int(inventory.get(item, 0)) < int(VEHICLE_COSTS["rail_locomotive"][item]):
			return false
	return bool(_build_rail_route(cell, direction_index).get("valid", false))


func _place_rail_locomotive(cell: Vector2i) -> void:
	if current_layer != "surface":
		status_message = "A locomotiva só pode ser instalada na superfície."
		return
	if bool(rail_train.get("exists", false)):
		status_message = "Este mundo já tem uma locomotiva de carga."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA and not lava_foundations.has(cell):
		status_message = "Prepare o trilho sobre lava com uma fundação refratária."
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para instalar a locomotiva."
		return
	var route_data := _build_rail_route(cell, direction_index)
	if not bool(route_data.get("valid", false)):
		status_message = str(route_data.get("error", "A rota do trem não é válida."))
		return
	var cost: Dictionary = VEHICLE_COSTS["rail_locomotive"]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			status_message = "Faltam materiais: %s." % _cost_text(cost)
			return
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) - int(cost[item])
	var route: Array = route_data["route"]
	var track_index: int = route.find(cell)
	var last_index := route.size() - 1
	var target_index := 0 if track_index <= last_index - track_index else last_index
	var phase := "loading" if track_index == target_index else "approach"
	rail_train = {
		"exists": true,
		"route": route,
		"station_a": route_data["station_a"],
		"station_b": route_data["station_b"],
		"axis_direction": int(route_data["axis_direction"]),
		"track_index": track_index,
		"target_index": target_index,
		"phase": phase,
		"travel_direction": -1 if target_index == 0 else 1,
		"travel_progress": 0.0,
		"timer": 0.0,
		"cargo": [],
		"fuel": 0,
	}
	status_message = "Locomotiva instalada. Use E perto dela para abastecer e leve carga entre os depósitos."
	queue_redraw()


func _rail_train_station_at_index(track_index: int) -> Vector2i:
	var route: Array = rail_train.get("route", [])
	if route.is_empty():
		return Vector2i(-1, -1)
	return rail_train.get("station_a", Vector2i(-1, -1)) if track_index <= 0 else rail_train.get("station_b", Vector2i(-1, -1))


func _begin_rail_train_trip() -> void:
	if not bool(rail_train.get("exists", false)):
		return
	var route: Array = rail_train.get("route", [])
	var last_index := route.size() - 1
	var track_index := clampi(int(rail_train.get("track_index", 0)), 0, last_index)
	var target_index := last_index if track_index == 0 else 0
	rail_train["target_index"] = target_index
	rail_train["travel_direction"] = 1 if target_index > track_index else -1
	rail_train["travel_progress"] = 0.0
	rail_train["timer"] = 0.0
	if int(rail_train.get("fuel", 0)) <= 0:
		rail_train["phase"] = "waiting_fuel"
		status_message = "O trem aguarda combustível na estação."
		return
	rail_train["fuel"] = int(rail_train.get("fuel", 0)) - 1
	rail_train["phase"] = "moving"
	status_message = "O trem partiu com carga para o outro depósito."
