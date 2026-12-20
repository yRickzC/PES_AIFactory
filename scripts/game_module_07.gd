extends "res://scripts/game_module_06.gd"

func _place_rover(cell: Vector2i) -> void:
	if current_layer != "surface":
		status_message = "O rastreador só pode ser montado na superfície."
		return
	if bool(vehicle_state.get("exists", false)):
		status_message = "Já existe um rastreador neste mundo."
		return
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		status_message = "Essa posição fica fora do mundo."
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para montar o rastreador."
		return
	if buildings.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
		status_message = "O rastreador precisa de uma célula livre."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER:
		status_message = "O rastreador não pode ficar na água."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA and not lava_foundations.has(cell):
		status_message = "Prepare a lava com uma fundação antes de montar o rastreador."
		return
	if int(resources.get(cell, {}).get("remaining", 0)) > 0:
		status_message = "Mova o rastreador para fora dos depósitos de recurso."
		return
	var cost: Dictionary = VEHICLE_COSTS["rover"]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			status_message = "Faltam materiais: %s." % _cost_text(cost)
			return
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) - int(cost[item])
	vehicle_state = {
		"exists": true,
		"position": _cell_center(cell),
		"fuel": 0,
		"fuel_timer": 0.0,
		"mounted": false,
	}
	status_message = "Rastreador montado. Abasteça com carbono ou combustível refinado e pressione V para dirigir."
	queue_redraw()


func _vehicle_is_mounted() -> bool:
	return bool(vehicle_state.get("exists", false)) and bool(vehicle_state.get("mounted", false))


func _is_near_vehicle() -> bool:
	if current_layer != "surface" or not bool(vehicle_state.get("exists", false)):
		return false
	var vehicle_position: Vector2 = vehicle_state.get("position", Vector2.ZERO)
	return player.global_position.distance_to(vehicle_position) <= TILE_SIZE * 1.5


func _toggle_vehicle() -> void:
	if current_layer != "surface":
		status_message = "O rastreador só pode ser usado na superfície."
		return
	if creature_battle.get("active", false):
		status_message = "Encerre a batalha de criaturas antes de dirigir."
		return
	if not bool(vehicle_state.get("exists", false)):
		status_message = "Monte um rastreador antes de dirigir."
		return
	if _vehicle_is_mounted():
		vehicle_state["mounted"] = false
		vehicle_state["position"] = player.global_position
		status_message = "Rastreador estacionado."
		queue_redraw()
		return
	if not _is_near_vehicle():
		status_message = "Chegue até 1,5 tiles do rastreador para montar."
		return
	if int(vehicle_state.get("fuel", 0)) <= 0:
		status_message = "Abasteça o rastreador com carbono antes de dirigir."
		return
	vehicle_state["mounted"] = true
	vehicle_state["position"] = player.global_position
	selected_building = ""
	status_message = "Rastreador ligado: velocidade +60%."
	queue_redraw()


func _refuel_vehicle() -> void:
	if not bool(vehicle_state.get("exists", false)):
		return
	if not _is_near_vehicle():
		status_message = "Chegue perto do rastreador para abastecer."
		return
	var current_fuel := clampi(int(vehicle_state.get("fuel", 0)), 0, VEHICLE_FUEL_CAPACITY)
	var free_capacity := VEHICLE_FUEL_CAPACITY - current_fuel
	if free_capacity <= 0:
		status_message = "O tanque do rastreador já está cheio."
		return
	if int(inventory.get("refined_fuel", 0)) > 0 and free_capacity >= 2:
		inventory["refined_fuel"] = int(inventory.get("refined_fuel", 0)) - 1
		var refined_gain := mini(REFINED_FUEL_VALUE, free_capacity)
		vehicle_state["fuel"] = current_fuel + refined_gain
		status_message = "Combustível refinado abasteceu %d pontos: %d/%d." % [refined_gain, int(vehicle_state["fuel"]), VEHICLE_FUEL_CAPACITY]
		queue_redraw()
		return
	if int(inventory.get("carbon_ore", 0)) > 0:
		inventory["carbon_ore"] = int(inventory.get("carbon_ore", 0)) - 1
		vehicle_state["fuel"] = current_fuel + 1
		status_message = "Rastreador abastecido com carbono: %d/%d." % [int(vehicle_state["fuel"]), VEHICLE_FUEL_CAPACITY]
		queue_redraw()
		return
	if int(inventory.get("refined_fuel", 0)) <= 0:
		status_message = "Falta carbono para abastecer o rastreador."
		return
	inventory["refined_fuel"] = int(inventory.get("refined_fuel", 0)) - 1
	vehicle_state["fuel"] = current_fuel + free_capacity
	status_message = "Combustível refinado completou %d pontos: %d/%d." % [free_capacity, int(vehicle_state["fuel"]), VEHICLE_FUEL_CAPACITY]
	queue_redraw()


func _refuel_rail_train() -> void:
	if not bool(rail_train.get("exists", false)):
		return
	if current_layer != "surface" or player.global_position.distance_to(_rail_train_world_position()) > TILE_SIZE * 1.6:
		status_message = "Chegue perto da locomotiva para abastecer o trem."
		return
	var fuel := clampi(int(rail_train.get("fuel", 0)), 0, RAIL_TRAIN_FUEL_CAPACITY)
	var free_capacity := RAIL_TRAIN_FUEL_CAPACITY - fuel
	if free_capacity <= 0:
		status_message = "A reserva do trem já está cheia."
		return
	var refined_fuel := int(inventory.get("refined_fuel", 0))
	var carbon := int(inventory.get("carbon_ore", 0))
	if refined_fuel > 0 and free_capacity >= REFINED_FUEL_VALUE:
		inventory["refined_fuel"] = refined_fuel - 1
		fuel += REFINED_FUEL_VALUE
		status_message = "Combustível refinado abasteceu três trechos do trem."
	elif carbon > 0:
		inventory["carbon_ore"] = carbon - 1
		fuel += 1
		status_message = "Carbono abasteceu um trecho do trem."
	elif refined_fuel > 0:
		inventory["refined_fuel"] = refined_fuel - 1
		fuel += mini(REFINED_FUEL_VALUE, free_capacity)
		status_message = "Combustível refinado completou a reserva disponível."
	else:
		status_message = "Falta carbono ou combustível refinado para o trem."
		return
	rail_train["fuel"] = clampi(fuel, 0, RAIL_TRAIN_FUEL_CAPACITY)
	if str(rail_train.get("phase", "")) == "waiting_fuel":
		rail_train["fuel"] = int(rail_train["fuel"]) - 1
		rail_train["phase"] = "moving"
		status_message = "Trem abastecido; a viagem foi retomada."
	queue_redraw()


func _vehicle_movement_multiplier() -> float:
	if current_layer == "surface" and _vehicle_is_mounted() and int(vehicle_state.get("fuel", 0)) > 0:
		return VEHICLE_SPEED_MULTIPLIER
	return 1.0


func _advance_vehicle_fuel(delta: float, moved: bool) -> void:
	if not _vehicle_is_mounted():
		return
	vehicle_state["position"] = player.global_position
	if current_layer != "surface" or int(vehicle_state.get("fuel", 0)) <= 0:
		vehicle_state["mounted"] = false
		vehicle_state["fuel_timer"] = 0.0
		return
	if not moved:
		return
	var fuel_timer := float(vehicle_state.get("fuel_timer", 0.0)) + delta
	var fuel := int(vehicle_state.get("fuel", 0))
	while fuel_timer >= VEHICLE_FUEL_SECONDS and fuel > 0:
		fuel_timer -= VEHICLE_FUEL_SECONDS
		fuel -= 1
	vehicle_state["fuel"] = fuel
	vehicle_state["fuel_timer"] = fuel_timer if fuel > 0 else 0.0
	if fuel <= 0:
		vehicle_state["mounted"] = false
		status_message = "O carbono acabou; o rastreador parou e você seguiu a pé."
		queue_redraw()


func _remove_rover(cell: Vector2i) -> void:
	if current_layer != "surface" or _vehicle_is_mounted():
		status_message = "Estacione o rastreador antes de desmontá-lo."
		return
	var vehicle_position: Vector2 = vehicle_state.get("position", Vector2.ZERO)
	if _world_to_cell(vehicle_position) != cell:
		return
	if player.global_position.distance_to(vehicle_position) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para desmontar o rastreador."
		return
	for item in VEHICLE_COSTS["rover"]:
		inventory[item] = int(inventory.get(item, 0)) + int(floor(float(VEHICLE_COSTS["rover"][item]) * 0.5))
	vehicle_state = _default_vehicle_state()
	status_message = "Rastreador desmontado; metade dos materiais foi recuperada."
	queue_redraw()


func _place_city_building(cell: Vector2i) -> void:
	if current_layer != "surface":
		status_message = "As defesas da vila só podem ser construídas na superfície."
		return
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		status_message = "Essa posição fica fora do mundo."
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para construir."
		return
	var is_settlement_beacon := selected_building == "settlement_beacon"
	var inside_district := _city_building_near_district(cell)
	if is_settlement_beacon and inside_district:
		status_message = "O marco urbano precisa ficar fora do raio de outro distrito."
		return
	if not is_settlement_beacon and not inside_district:
		status_message = "Construa no raio da vila ou de um marco urbano."
		return
	if city_buildings.has(cell) or village_buildings.has(cell) or buildings.has(cell):
		status_message = "Esse espaço já está ocupado."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER:
		status_message = "Não dá para construir na água."
		return
	if is_settlement_beacon and int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA and not lava_foundations.has(cell):
		status_message = "O marco urbano precisa de terreno seguro, longe da lava."
		return
	if resources.has(cell) and int(resources[cell].get("remaining", 0)) > 0:
		status_message = "Não cubra um recurso; construa em um espaço livre."
		return
	if selected_building == "watchtower" and _city_building_count("watchtower") > 0:
		status_message = "Esta vila já tem uma torre de vigia."
		return
	var cost: Dictionary = CITY_BUILDING_COSTS[selected_building]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			status_message = "Faltam materiais: %s." % _cost_text(cost)
			return
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) - int(cost[item])
	city_buildings[cell] = {"kind": selected_building}
	if is_settlement_beacon:
		status_message = "Marco urbano construído: novo distrito liberado em raio de %d tiles." % VILLAGE_BUILD_RADIUS_TILES
	else:
		status_message = "%s construída; defesa da vila agora é %d." % [_building_name(selected_building), _village_defense_rating()]
	queue_redraw()


func _city_building_near_district(cell: Vector2i) -> bool:
	return false


func _can_place_city_building_preview(cell: Vector2i) -> bool:
	return false


func _city_building_count(kind: String) -> int:
	var count := 0
	for building in city_buildings.values():
		if str(building.get("kind", "")) == kind:
			count += 1
	return count


func _village_defense_rating() -> int:
	return mini(5, _city_building_count("wall")) + _city_building_count("watchtower") * 2


func _mine_at_mouse() -> void:
	var cell := _world_to_cell(get_global_mouse_position())
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * (3.5 + float(call("_equipment_mining_reach_bonus"))):
		status_message = "Aponte para um recurso próximo."
		return
	_mine_cell(cell)


func _mine_cell(cell: Vector2i) -> bool:
	var source_cell := cell
	if current_layer == "cave" and cave_resource_pillars.has(cell):
		var pillar: Dictionary = cave_resource_pillars[cell]
		var linked_cell: Vector2i = pillar.get("surface_cell", cell)
		if resources.has(linked_cell) and str(resources[linked_cell].get("deposit_id", "")) == str(pillar.get("deposit_id", "")):
			source_cell = linked_cell
	if not resources.has(source_cell):
		status_message = "Não há recurso nesse ponto."
		return false
	if current_layer == "cave" and _is_cave_wall(cell):
		status_message = "A parede selada da dungeon não pode ser minerada."
		return false
	var deposit: Dictionary = resources[source_cell]
	var remaining := int(deposit.get("remaining", 0))
	if remaining <= 0:
		status_message = "Esse depósito se esgotou."
		return false
	var kind := str(deposit.get("kind", ""))
	if kind == "crude_oil":
		status_message = "Petróleo bruto exige uma bomba extratora."
		return false
	player.play_action("stone_pickaxe" if int(inventory.get("stone_pickaxe", 0)) > 0 else "")
	world_impact_timers[source_cell] = 0.22
	deposit["remaining"] = remaining - 1
	resources[source_cell] = deposit
	inventory[kind] = int(inventory.get(kind, 0)) + 1
	_mark_element_discovered(kind)
	if kind == "wood" and remaining <= 1:
		_sync_tree_canopies()
	status_message = "+1 %s (%d restantes na jazida)." % [_item_name(kind), remaining - 1]
	queue_redraw()
	return true

func _toggle_cave_layer() -> void:
	if player.global_position.distance_to(_cell_center(cave_entrance)) > TILE_SIZE * 1.7:
		status_message = "A entrada da caverna está marcada pelo círculo dourado."
		return
	if _vehicle_is_mounted():
		vehicle_state["mounted"] = false
		vehicle_state["position"] = player.global_position
	current_layer = "cave" if current_layer == "surface" else "surface"
	_sync_tree_canopies()
	status_message = "Camada: %s. Jazidas mantêm a mesma posição; a sala do guardião fica além do túnel." % _layer_name()
	queue_redraw()

func _advance_combat(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	weapon_skill_cooldown = maxf(0.0, weapon_skill_cooldown - delta)
	player_hurt_timer = maxf(0.0, player_hurt_timer - delta)
	if current_layer == "cave" and not boss_defeated:
		_advance_boss(delta)


func _advance_boss(delta: float) -> void:
	if boss_defeated:
		return
	var distance_to_player := player.global_position.distance_to(boss_position)
	if boss_state == "idle":
		if distance_to_player <= TILE_SIZE * 8.0:
			boss_pattern_index += 1
			boss_attack_kind = "charge" if boss_pattern_index % 2 == 1 else "slam"
			boss_target = player.global_position
			boss_state = "telegraph"
			boss_state_timer = 0.0
			var second_phase := boss_hp <= BOSS_MAX_HP / 2
			if successful_player_dodges >= 2:
				boss_attack_kind = "slam"
				boss_telegraph_duration = 0.58 if not second_phase else 0.42
				successful_player_dodges = 0
				status_message = "O Guardião leu suas esquivas: prepare-se para a onda de impacto."
			else:
				boss_telegraph_duration = 0.82 if not second_phase else 0.55
				status_message = "O Guardião prepara uma %s." % ("investida" if boss_attack_kind == "charge" else "onda de impacto")
		return

	boss_state_timer += delta
	if boss_state == "telegraph":
		if boss_state_timer >= boss_telegraph_duration:
			boss_state = "charge" if boss_attack_kind == "charge" else "slam"
			boss_state_timer = 0.0
	elif boss_state == "charge":
		var direction := (boss_target - boss_position).normalized()
		var charge_speed := 255.0 if boss_hp > BOSS_MAX_HP / 2 else 315.0
		var charge_distance := charge_speed * delta
		var charge_steps := maxi(1, ceili(charge_distance / (TILE_SIZE * 0.25)))
		for _step in range(charge_steps):
			var next_boss_position := boss_position + direction * (charge_distance / float(charge_steps))
			if _is_cave_wall(_world_to_cell(next_boss_position)):
				boss_state = "recover"
				boss_state_timer = 0.0
				return
			boss_position = next_boss_position
			if player.global_position.distance_to(boss_position) <= TILE_SIZE * 0.85:
				if player.is_dodging():
					successful_player_dodges += 1
					status_message = "Esquiva perfeita: a investida passou."
				else:
					_damage_player(2)
				boss_state = "recover"
				boss_state_timer = 0.0
				return
		if boss_state_timer >= 0.55 or boss_position.distance_to(boss_target) <= 7.0:
			boss_state = "recover"
			boss_state_timer = 0.0
	elif boss_state == "slam":
		if boss_state_timer >= 0.18:
			if player.global_position.distance_to(boss_position) <= 74.0:
				if player.is_dodging():
					successful_player_dodges += 1
					status_message = "Esquiva perfeita: a onda de impacto passou."
				else:
					_damage_player(1)
			boss_state = "recover"
			boss_state_timer = 0.0
	elif boss_state == "recover" and boss_state_timer >= (0.95 if boss_hp > BOSS_MAX_HP / 2 else 0.62):
		boss_state = "idle"
		boss_state_timer = 0.0
