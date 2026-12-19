extends "res://scripts/game_module_05.gd"

func _advance_rail_train(delta: float) -> void:
	if not bool(rail_train.get("exists", false)):
		return
	var phase := str(rail_train.get("phase", ""))
	var route: Array = rail_train.get("route", [])
	if route.size() < 2:
		return
	var checked_track_index := clampi(int(rail_train.get("track_index", 0)), 0, route.size() - 1)
	if phase == "approach" or phase == "moving":
		var current_cell: Vector2i = route[checked_track_index]
		var next_index := checked_track_index + int(rail_train.get("travel_direction", 1))
		if _is_cold_unheated(current_cell) or (next_index >= 0 and next_index < route.size() and _is_cold_unheated(route[next_index])):
			return
	else:
		var station_cell := _rail_train_station_at_index(checked_track_index)
		if _is_cold_unheated(station_cell):
			return
	if phase == "approach" or phase == "moving":
		var progress := clampf(float(rail_train.get("travel_progress", 0.0)) + delta / RAIL_TRAIN_MOVE_SECONDS, 0.0, float(route.size()))
		var travel_direction := int(rail_train.get("travel_direction", 1))
		var target_index := clampi(int(rail_train.get("target_index", 0)), 0, route.size() - 1)
		var track_index := int(rail_train.get("track_index", 0))
		while progress >= 1.0 and track_index != target_index:
			track_index += travel_direction
			progress -= 1.0
			if track_index == target_index:
				progress = 0.0
				phase = "loading" if phase == "approach" or (rail_train.get("cargo", []) as Array).is_empty() else "unloading"
				rail_train["timer"] = 0.0
				break
		rail_train["track_index"] = track_index
		rail_train["travel_progress"] = progress
		rail_train["phase"] = phase
		return
	if phase == "waiting_fuel":
		return
	var timer := float(rail_train.get("timer", 0.0)) + delta
	while timer >= RAIL_TRAIN_TRANSFER_SECONDS:
		timer -= RAIL_TRAIN_TRANSFER_SECONDS
		phase = str(rail_train.get("phase", ""))
		var track_index := int(rail_train.get("track_index", 0))
		var station_cell := _rail_train_station_at_index(track_index)
		if not buildings.has(station_cell) or str(buildings[station_cell].get("kind", "")) != "storage_depot":
			return
		var station: Dictionary = buildings[station_cell]
		var cargo: Array = rail_train.get("cargo", [])
		if phase == "loading":
			if cargo.size() >= RAIL_TRAIN_CAPACITY:
				_begin_rail_train_trip()
				return
			var stored_items := _normalize_storage_buffer(station.get("stored_items", {}))
			var choice := _storage_depot_output_choice(stored_items, int(station.get("storage_output_next_item", 0)), str(station.get("storage_output_filter", "")))
			var item := str(choice.get("item", ""))
			if item.is_empty():
				if not cargo.is_empty():
					_begin_rail_train_trip()
					return
				timer = 0.0
				break
			stored_items[item] = int(stored_items.get(item, 0)) - 1
			if int(stored_items[item]) <= 0:
				stored_items.erase(item)
			cargo.append(item)
			station["stored_items"] = stored_items
			station["storage_output_next_item"] = int(choice.get("next_index", 0))
			buildings[station_cell] = station
			rail_train["cargo"] = cargo
		elif phase == "unloading":
			if cargo.is_empty():
				_begin_rail_train_trip()
				return
			var stored_items := _normalize_storage_buffer(station.get("stored_items", {}))
			if _storage_buffer_count(stored_items) >= STORAGE_DEPOT_CAPACITY:
				status_message = "O trem aguarda espaço no depósito de destino."
				timer = 0.0
				break
			var item := str(cargo[0])
			if not STORAGE_ITEM_KINDS.has(item):
				cargo.remove_at(0)
				rail_train["cargo"] = cargo
				continue
			stored_items[item] = int(stored_items.get(item, 0)) + 1
			station["stored_items"] = stored_items
			buildings[station_cell] = station
			cargo.remove_at(0)
			rail_train["cargo"] = cargo
			if cargo.is_empty():
				_begin_rail_train_trip()
				return
	rail_train["phase"] = phase
	rail_train["timer"] = minf(timer, RAIL_TRAIN_TRANSFER_SECONDS - 0.001)


func _rail_train_world_position() -> Vector2:
	if not bool(rail_train.get("exists", false)):
		return Vector2.ZERO
	var route: Array = rail_train.get("route", [])
	if route.is_empty():
		return Vector2.ZERO
	var track_index := clampi(int(rail_train.get("track_index", 0)), 0, route.size() - 1)
	var position := _cell_center(route[track_index])
	var phase := str(rail_train.get("phase", ""))
	var progress := clampf(float(rail_train.get("travel_progress", 0.0)), 0.0, 1.0)
	var next_index := track_index + int(rail_train.get("travel_direction", 0))
	if (phase == "approach" or phase == "moving") and progress > 0.0 and next_index >= 0 and next_index < route.size():
		position = position.lerp(_cell_center(route[next_index]), progress)
	return position


func _draw_rail_train() -> void:
	if not bool(rail_train.get("exists", false)):
		return
	var center := _rail_train_world_position()
	var direction: Vector2 = DIRECTIONS[int(rail_train.get("axis_direction", 0))]
	var half_length := Vector2(11.0, 6.0) if direction.x != 0.0 else Vector2(6.0, 11.0)
	draw_rect(Rect2(center - half_length, half_length * 2.0), Color("333940"))
	var cabin_center := center - direction * 3.0
	var cabin_half := Vector2(5.0, 4.0) if direction.x != 0.0 else Vector2(4.0, 5.0)
	draw_rect(Rect2(cabin_center - cabin_half, cabin_half * 2.0), Color("a17c4e"))
	draw_circle(center + direction * 7.0, 3.0, Color("edbd62"))
	draw_rect(Rect2(center - Vector2(10.0, 10.0), Vector2(20.0, 2.0)), Color("181c20"))


func _rail_train_hud_text() -> String:
	if not bool(rail_train.get("exists", false)):
		return "Trem: ausente · trilho Shift+5 · locomotiva Shift+6"
	var phase := str(rail_train.get("phase", ""))
	var phase_label := "carregando"
	match phase:
		"approach":
			phase_label = "indo à estação"
		"moving":
			phase_label = "em trânsito"
		"unloading":
			phase_label = "descarregando"
		"waiting_fuel":
			phase_label = "aguardando combustível"
	var destination := _rail_train_station_at_index(int(rail_train.get("target_index", rail_train.get("track_index", 0))))
	if phase == "loading" or phase == "unloading":
		destination = _rail_train_station_at_index(int(rail_train.get("track_index", 0)))
	return "Trem: %s · destino %d,%d · carga %d/%d · combustível %d/%d" % [phase_label, destination.x, destination.y, (rail_train.get("cargo", []) as Array).size(), RAIL_TRAIN_CAPACITY, int(rail_train.get("fuel", 0)), RAIL_TRAIN_FUEL_CAPACITY]


func _select_building(kind: String) -> void:
	selected_building = kind
	if kind == "rover":
		status_message = "Rastreador selecionado; clique em uma célula livre da superfície."
	elif kind == "rail_locomotive":
		status_message = "Locomotiva selecionada; R orienta uma linha reta entre dois depósitos."
	elif kind == "rail_track":
		status_message = "Trilho selecionado; conecte dois depósitos com uma linha reta."
	elif kind == "lava_foundation":
		status_message = "Fundação refratária selecionada; só pode ser montada sobre lava."
	elif kind == "heater":
		status_message = "Aquecedor selecionado; conecte à rede para aquecer até 4 células em alcance ortogonal."
	elif kind == "cooler":
		status_message = "Resfriador selecionado; conecte à rede para resfriar até 4 células em alcance ortogonal."
	elif kind == "orbital_launch_pad":
		status_message = "Base orbital selecionada; instale em terreno livre para lançar o satélite."
	elif kind == "settlement_beacon":
		status_message = "Marco urbano selecionado; construa fora dos distritos em terreno seguro."
	else:
		status_message = "%s selecionada; R gira e clique coloca." % _building_name(kind)


func _place_building(cell: Vector2i) -> void:
	if selected_building == "lava_foundation":
		_place_lava_foundation(cell)
		return
	if selected_building == "rover":
		_place_rover(cell)
		return
	if selected_building == "rail_locomotive":
		_place_rail_locomotive(cell)
		return
	if CITY_BUILDING_COSTS.has(selected_building):
		_place_city_building(cell)
		return
	if current_layer != "surface":
		status_message = "Máquinas de superfície ainda não podem ser colocadas na caverna."
		return
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para construir."
		return
	if buildings.has(cell):
		status_message = "Esse espaço já está ocupado."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER:
		status_message = "Não dá para construir na água."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA and not lava_foundations.has(cell):
		status_message = "Prepare a lava com uma fundação refratária antes de construir."
		return
	if selected_building == "farm_plot":
		if int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_GRASS:
			status_message = "O canteiro precisa ficar em grama aberta."
			return
		if resources.has(cell):
			status_message = "O canteiro precisa de grama sem recurso."
			return
		if city_buildings.has(cell) or village_buildings.has(cell):
			status_message = "O canteiro precisa de uma célula livre, fora de construções da vila."
			return

	var deposit: Dictionary = resources.get(cell, {})
	if selected_building == "drill" or selected_building == "advanced_drill" or selected_building == "electric_drill":
		if deposit.is_empty() or not ORE_KINDS.has(str(deposit.get("kind", ""))) or int(deposit.get("remaining", 0)) <= 0:
			status_message = "A mineradora precisa ficar sobre um depósito de minério ativo."
			return
	elif selected_building == "pumpjack":
		if deposit.is_empty() or str(deposit.get("kind", "")) != "crude_oil" or int(deposit.get("remaining", 0)) <= 0:
			status_message = "A bomba extratora precisa ficar sobre uma jazida ativa de petróleo."
			return
	elif not deposit.is_empty() and int(deposit.get("remaining", 0)) > 0:
		status_message = "Coloque a máquina em um espaço livre."
		return

	var cost: Dictionary = BUILDING_COSTS[selected_building]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			status_message = "Faltam materiais: %s." % _cost_text(cost)
			return
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) - int(cost[item])

	buildings[cell] = {
		"kind": selected_building,
		"direction": direction_index,
		"cargo": "",
		"wire_output": 0,
		"wire_output_kind": "",
		"input_buffer": {},
		"circuit_output": 0,
		"splitter_next_output": 0,
		"splitter_filter_item": "",
		"merger_next_input": 0,
		"merger_input_priority": 0,
		"storage_output_next_item": 0,
		"storage_output_filter": "",
		"cross_horizontal_cargo": "",
		"cross_horizontal_direction": 0,
		"cross_horizontal_next_input": 0,
		"cross_vertical_cargo": "",
		"cross_vertical_direction": 0,
		"cross_vertical_next_input": 0,
		"stored_items": {},
		"ore_buffer": {},
		"smelter_recipe_mode": "automatic",
		"timer": 0.0,
		"crop_state": "empty",
		"crop_timer": 0.0,
		"fluid_cargo": "",
		"fluid_timer": 0.0,
		"crude_oil": 0,
		"power_charge": 0,
		"power_timer": 0.0,
	}
	if selected_building == "advanced_drill":
		goal_complete = true
		status_message = "Mineradora avançada instalada: circuito e aço agora impulsionam a mineração."
	elif selected_building == "power_generator":
		status_message = "Gerador instalado. Use E perto dele para abastecer; urânio dá 6 cargas. F4 conduz energia."
	elif selected_building == "power_pole":
		status_message = "Poste instalado. Postes conectados ampliam o alcance da rede."
	elif selected_building == "wire_mill":
		status_message = "Estiradora colocada. Alimente-a com uma esteira e use R para orientar a saída de fios."
	elif selected_building == "circuit_assembler":
		status_message = "Montadora colocada. Alimente-a com dois fios de cobre e uma placa de ferro."
	elif selected_building == "storage_depot":
		status_message = "Depósito colocado. R antes da colocação orienta a saída; conecte uma esteira na seta. E recolhe tudo."
	elif selected_building == "belt_splitter":
		status_message = "Distribuidor colocado. Alimente pela traseira e conecte uma esteira em cada lado."
	elif selected_building == "belt_merger":
		status_message = "Combinador colocado. Alimente pelos lados e conecte uma esteira à saída frontal."
	elif selected_building == "belt_crossing":
		status_message = "Cruzamento colocado. Os canais horizontal e vertical seguem separados."
	else:
		status_message = "%s colocada. Conecte uma esteira na direção da seta." % _building_name(selected_building)
	queue_redraw()


func _can_place_lava_foundation(cell: Vector2i) -> bool:
	if current_layer != "surface" or cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_LAVA or lava_foundations.has(cell):
		return false
	if buildings.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
		return false
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		return false
	var cost: Dictionary = BUILDING_COSTS["lava_foundation"]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			return false
	return true


func _place_lava_foundation(cell: Vector2i) -> void:
	if current_layer != "surface":
		status_message = "Fundação refratária só pode ser montada na superfície."
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para preparar a lava."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_LAVA:
		status_message = "A fundação refratária só se fixa sobre lava."
		return
	if lava_foundations.has(cell) or buildings.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
		status_message = "Essa célula já está preparada ou ocupada."
		return
	var cost: Dictionary = BUILDING_COSTS["lava_foundation"]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			status_message = "Faltam materiais: %s." % _cost_text(cost)
			return
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) - int(cost[item])
	lava_foundations[cell] = true
	status_message = "Fundação refratária instalada. A lava agora aceita caminhada e máquinas."
	queue_redraw()


func _default_vehicle_state() -> Dictionary:
	return {
		"exists": false,
		"position": _cell_center(spawn_cell),
		"fuel": 0,
		"fuel_timer": 0.0,
		"mounted": false,
	}


func _can_place_rover(cell: Vector2i) -> bool:
	if current_layer != "surface" or bool(vehicle_state.get("exists", false)):
		return false
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		return false
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		return false
	if buildings.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER:
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA and not lava_foundations.has(cell):
		return false
	if int(resources.get(cell, {}).get("remaining", 0)) > 0:
		return false
	return true
