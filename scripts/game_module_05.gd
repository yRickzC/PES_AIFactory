extends "res://scripts/game_module_04.gd"

func _draw_building(cell: Vector2i, tile_rect: Rect2, building: Dictionary) -> void:
	var center := tile_rect.position + tile_rect.size * 0.5
	var kind := str(building.get("kind", ""))
	var outer := Rect2(tile_rect.position + Vector2(3, 3), tile_rect.size - Vector2(6, 6))
	if kind == "rail_track":
		draw_rect(outer, Color("5b5142"))
		var horizontal := false
		for direction in [0, 2]:
			var neighbor := cell + DIRECTIONS[direction]
			if buildings.has(neighbor) and ["rail_track", "storage_depot"].has(str(buildings[neighbor].get("kind", ""))):
				horizontal = true
				break
		if horizontal:
			for offset in [-8.0, 8.0]:
				draw_line(center + Vector2(-14.0, offset), center + Vector2(14.0, offset), Color("c3b9a2"), 2.0)
			for offset in [-10.0, 0.0, 10.0]:
				draw_line(center + Vector2(offset, -11.0), center + Vector2(offset, 11.0), Color("79694f"), 2.0)
		else:
			for offset in [-8.0, 8.0]:
				draw_line(center + Vector2(offset, -14.0), center + Vector2(offset, 14.0), Color("c3b9a2"), 2.0)
			for offset in [-10.0, 0.0, 10.0]:
				draw_line(center + Vector2(-11.0, offset), center + Vector2(11.0, offset), Color("79694f"), 2.0)
		return
	if kind == "drill" or kind == "advanced_drill" or kind == "electric_drill":
		var drill_color := Color("4d6673") if kind == "drill" else Color("8a7251") if kind == "advanced_drill" else Color("477d86")
		draw_rect(outer, drill_color)
		draw_circle(center, 7.0, Color("c5d1ce"))
		draw_line(center, center + Vector2(DIRECTIONS[int(building.get("direction", 0))]) * 12.0, Color("f3cc76"), 3.0)
		if kind == "advanced_drill" or kind == "electric_drill":
			draw_circle(center, 3.0, Color("f3d877"))
		if kind == "electric_drill":
			var drill_state := str(power_consumer_states.get(cell, "disconnected"))
			var drill_state_color := Color("87c879") if drill_state == "powered" else Color("e3a65f") if drill_state == "unpowered" else Color("858b8d")
			draw_circle(center + Vector2(10, -10), 3.0, drill_state_color)
		return
	match kind:
		"pumpjack":
			draw_rect(outer, Color("62584c"))
			draw_rect(Rect2(center + Vector2(-3, -10), Vector2(6, 20)), Color("302f35"))
			draw_line(center + Vector2(-8, -8), center + Vector2(8, -8), Color("d2b276"), 3.0)
			draw_line(center, center + Vector2(DIRECTIONS[int(building.get("direction", 0))]) * 11.0, Color("e5c176"), 2.0)
		"fluid_pipe":
			draw_rect(outer, Color("52636a"))
			var fluid_arrow := Vector2(DIRECTIONS[int(building.get("direction", 0))])
			draw_line(center - fluid_arrow * 8.0, center + fluid_arrow * 8.0, Color("c7d0c8"), 3.0)
			if not str(building.get("fluid_cargo", "")).is_empty():
				draw_circle(center, 4.0, Color("302b30"))
		"oil_tank":
			draw_rect(outer, Color("68757a"))
			draw_rect(Rect2(center + Vector2(-8, -8), Vector2(16, 16)), Color("3c4549"))
			var tank_fill := clampf(float(building.get("crude_oil", 0)) / float(OIL_TANK_CAPACITY), 0.0, 1.0)
			if tank_fill > 0.0:
				draw_rect(Rect2(center + Vector2(-6, 6.0 - tank_fill * 12.0), Vector2(12, tank_fill * 12.0)), Color("393038"))
		"refinery":
			draw_rect(outer, Color("665f69"))
			draw_rect(Rect2(center + Vector2(-8, -7), Vector2(16, 14)), Color("42454b"))
			draw_circle(center, 4.0, Color("e5a15a"))
		"power_generator":
			draw_rect(outer, Color("496b62"))
			draw_rect(Rect2(center + Vector2(-8, -8), Vector2(16, 16)), Color("344940"))
			draw_circle(center, 5.0, Color("a8d2a1") if int(building.get("power_charge", 0)) > 0 else Color("777d79"))
			var charge_fraction := clampf(float(building.get("power_charge", 0)) / float(POWER_GENERATOR_CHARGE_CAPACITY), 0.0, 1.0)
			draw_rect(Rect2(tile_rect.position + Vector2(4, 25), Vector2(24, 3)), Color("333b39"))
			if charge_fraction > 0.0:
				draw_rect(Rect2(tile_rect.position + Vector2(4, 25), Vector2(24.0 * charge_fraction, 3)), Color("95c982"))
		"power_pole":
			draw_rect(outer, Color("485257"))
			draw_line(center + Vector2(0, -10), center + Vector2(0, 10), Color("d1bd87"), 3.0)
			draw_line(center + Vector2(-8, -5), center + Vector2(8, -5), Color("d1bd87"), 3.0)
		"orbital_launch_pad":
			draw_rect(outer, Color("56616b"))
			draw_rect(Rect2(center + Vector2(-9.0, -7.0), Vector2(18.0, 14.0)), Color("333e46"))
			draw_line(center + Vector2(-11.0, 9.0), center + Vector2(11.0, 9.0), Color("d6b06a"), 2.0)
			draw_circle(center, 4.0, Color("80c6bb") if orbital_survey_unlocked else Color("82919a"))
		"heater":
			draw_rect(outer, Color("53636a"))
			draw_circle(center, 7.0, Color("b44e32"))
			draw_line(center + Vector2(-3.0, 4.0), center + Vector2(-1.0, -4.0), Color("ffd18a"), 2.0)
			draw_line(center + Vector2(2.0, 4.0), center + Vector2(4.0, -3.0), Color("ffe1a5"), 2.0)
		"cooler":
			draw_rect(outer, Color("45646d"))
			draw_rect(Rect2(center + Vector2(-9.0, -6.0), Vector2(18.0, 12.0)), Color("263e4a"))
			for vent_y in [-3.0, 0.0, 3.0]:
				draw_line(center + Vector2(-6.0, vent_y), center + Vector2(6.0, vent_y), Color("8ad2dc"), 1.5)
			draw_circle(center + Vector2(11.0, -10.0), 3.0, Color("87c9df") if str(power_consumer_states.get(cell, "disconnected")) == "powered" else Color("788588"))
		"belt", "fast_belt":
			var belt_kind := str(building.get("kind", "belt"))
			draw_rect(outer, Color("557e8d") if belt_kind == "fast_belt" else Color("a17645"))
			var arrow := Vector2(DIRECTIONS[int(building.get("direction", 0))])
			draw_line(center - arrow * 8.0, center + arrow * 8.0, Color("b8ecf0") if belt_kind == "fast_belt" else Color("f2d6a3"), 3.0)
			if not str(building.get("cargo", "")).is_empty():
				draw_circle(center, 4.0, Color("df8d54"))
		"belt_splitter":
			draw_rect(outer, Color("755f48"))
			draw_rect(Rect2(center + Vector2(-5.0, -5.0), Vector2(10.0, 10.0)), Color("49413a"))
			var splitter_direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
			var splitter_forward := Vector2(DIRECTIONS[splitter_direction])
			var splitter_left := Vector2(DIRECTIONS[posmod(splitter_direction - 1, DIRECTIONS.size())])
			var splitter_right := Vector2(DIRECTIONS[posmod(splitter_direction + 1, DIRECTIONS.size())])
			draw_line(center - splitter_forward * 11.0, center, Color("f2d6a3"), 3.0)
			draw_line(center, center + splitter_left * 11.0, Color("c7d6a1"), 3.0)
			draw_line(center, center + splitter_right * 11.0, Color("c7d6a1"), 3.0)
			if not str(building.get("cargo", "")).is_empty():
				draw_circle(center, 3.5, Color("df8d54"))
		"belt_merger":
			draw_rect(outer, Color("526b66"))
			draw_rect(Rect2(center + Vector2(-5.0, -5.0), Vector2(10.0, 10.0)), Color("374a47"))
			var merger_direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
			var merger_forward := Vector2(DIRECTIONS[merger_direction])
			var merger_left := Vector2(DIRECTIONS[posmod(merger_direction - 1, DIRECTIONS.size())])
			var merger_right := Vector2(DIRECTIONS[posmod(merger_direction + 1, DIRECTIONS.size())])
			draw_line(center + merger_left * 11.0, center, Color("c7d6a1"), 3.0)
			draw_line(center + merger_right * 11.0, center, Color("c7d6a1"), 3.0)
			draw_line(center, center + merger_forward * 11.0, Color("f2d6a3"), 3.0)
			if not str(building.get("cargo", "")).is_empty():
				draw_circle(center, 3.5, Color("df8d54"))
		"belt_crossing":
			draw_rect(outer, Color("4c5f62"))
			var horizontal_color := Color("f0d49a")
			var vertical_color := Color("9bd1dc")
			draw_line(center + Vector2(-13.0, 0.0), center + Vector2(-3.0, 0.0), horizontal_color, 4.0)
			draw_line(center + Vector2(3.0, 0.0), center + Vector2(13.0, 0.0), horizontal_color, 4.0)
			draw_line(center + Vector2(0.0, -13.0), center + Vector2(0.0, -3.0), vertical_color, 4.0)
			draw_line(center + Vector2(0.0, 3.0), center + Vector2(0.0, 13.0), vertical_color, 4.0)
			draw_rect(Rect2(center + Vector2(-3.0, -3.0), Vector2(6.0, 6.0)), Color("303b3e"))
			var horizontal_cargo := str(building.get("cross_horizontal_cargo", ""))
			if not horizontal_cargo.is_empty():
				var horizontal_direction := Vector2(DIRECTIONS[posmod(int(building.get("cross_horizontal_direction", 0)), DIRECTIONS.size())])
				draw_circle(center + horizontal_direction * 7.0, 3.0, Color("df8d54"))
			var vertical_cargo := str(building.get("cross_vertical_cargo", ""))
			if not vertical_cargo.is_empty():
				var vertical_direction := Vector2(DIRECTIONS[posmod(int(building.get("cross_vertical_direction", 0)), DIRECTIONS.size())])
				draw_circle(center + vertical_direction * 7.0, 3.0, Color("8ec5c3"))
		"smelter":
			draw_rect(outer, Color("65616a"))
			draw_circle(center, 8.0, Color("eb8552"))
			draw_circle(center, 4.0, Color("ffc77a"))
			var smelter_output_direction: Vector2i = DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
			draw_line(center, center + Vector2(smelter_output_direction) * 12.0, Color("f0d49a"), 2.0)
			var recipe_mode := _normalize_smelter_recipe_mode(building.get("smelter_recipe_mode", "automatic"))
			var badge_color := Color("888d94")
			match recipe_mode:
				"copper_plate":
					badge_color = Color("68b4c0")
				"iron_plate":
					badge_color = Color("d0aa65")
				"steel_plate":
					badge_color = Color("d9825f")
			var badge_rect := _smelter_recipe_badge_rect(tile_rect, smelter_output_direction)
			draw_rect(badge_rect, Color("25272a"))
			draw_rect(badge_rect, badge_color, false, 1.0)
			draw_string(ThemeDB.fallback_font, badge_rect.position + Vector2(1.0, 7.5), _smelter_recipe_badge_text(recipe_mode), HORIZONTAL_ALIGNMENT_LEFT, badge_rect.size.x - 2.0, 7, Color("fff3df"))
		"wire_mill":
			draw_rect(outer, Color("536777"))
			draw_circle(center, 7.0, Color("d2ad6b"), false, 3.0)
			draw_circle(center, 2.5, Color("d2ad6b"))
			draw_line(center + Vector2(-10.0, 0.0), center + Vector2(10.0, 0.0), Color("b5c7ce"), 2.0)
			var output_arrow := Vector2(DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())])
			draw_line(center + output_arrow * 4.0, center + output_arrow * 13.0, Color("f0d49a"), 2.0)
		"circuit_assembler":
			draw_rect(outer, Color("535f69"))
			draw_rect(Rect2(center + Vector2(-8.0, -7.0), Vector2(16.0, 14.0)), Color("343f49"))
			draw_circle(center, 4.0, Color("8ec5c3"))
			var circuit_output_arrow := Vector2(DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())])
			draw_line(center + circuit_output_arrow * 4.0, center + circuit_output_arrow * 13.0, Color("f0d49a"), 2.0)
		"storage_depot":
			draw_rect(outer, Color("685e4b"))
			draw_rect(Rect2(center + Vector2(-9.0, -8.0), Vector2(18.0, 16.0)), Color("827456"))
			draw_line(center + Vector2(-5.0, -2.0), center + Vector2(5.0, -2.0), Color("d4c293"), 2.0)
			draw_line(center + Vector2(-5.0, 3.0), center + Vector2(5.0, 3.0), Color("d4c293"), 2.0)
			var depot_arrow := Vector2(DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())])
			var depot_arrow_tip := center + depot_arrow * 13.0
			var depot_arrow_side := Vector2(-depot_arrow.y, depot_arrow.x)
			draw_line(center + depot_arrow * 4.0, depot_arrow_tip, Color("f0d49a"), 2.5)
			draw_line(depot_arrow_tip, depot_arrow_tip - depot_arrow * 4.0 + depot_arrow_side * 3.0, Color("f0d49a"), 2.0)
			draw_line(depot_arrow_tip, depot_arrow_tip - depot_arrow * 4.0 - depot_arrow_side * 3.0, Color("f0d49a"), 2.0)
			if not str(building.get("storage_output_filter", "")).is_empty():
				draw_circle(center + Vector2(7.0, -7.0), 3.0, Color("76d8c4"))
				draw_circle(center + Vector2(7.0, -7.0), 3.0, Color("eff6d6"), false, 1.0)
		"farm_plot":
			draw_rect(outer, Color("71553b"))
			draw_rect(Rect2(outer.position + Vector2(4.0, 4.0), outer.size - Vector2(8.0, 8.0)), Color("8d6947"))
			var crop_state := str(building.get("crop_state", "empty"))
			if crop_state == "growing":
				draw_line(center + Vector2(0.0, 7.0), center + Vector2(0.0, -5.0), Color("85bf69"), 3.0)
				draw_circle(center + Vector2(-4.0, -2.0), 3.0, Color("9bd47d"))
				draw_circle(center + Vector2(4.0, -4.0), 3.0, Color("9bd47d"))
			elif crop_state == "ripe":
				draw_line(center + Vector2(0.0, 8.0), center + Vector2(0.0, -6.0), Color("85bf69"), 3.0)
				draw_circle(center + Vector2(-5.0, -4.0), 4.0, Color("f4be58"))
				draw_circle(center + Vector2(5.0, -2.0), 4.0, Color("f4be58"))
			else:
				draw_circle(center, 3.0, Color("d2ba85"))
	if kind == "pumpjack" or kind == "refinery" or kind == "heater":
		var consumer_state := str(power_consumer_states.get(cell, "disconnected"))
		var state_color := Color("87c879") if consumer_state == "powered" else Color("e3a65f") if consumer_state == "unpowered" else Color("858b8d")
		draw_circle(center + Vector2(10, -10), 3.0, state_color)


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
