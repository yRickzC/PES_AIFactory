extends "res://scripts/game_module_11.gd"

func _creature_attack_damage(attacker: Dictionary, defender: Dictionary, base_damage: int, use_charm: bool = false) -> int:
	var damage := maxi(1, base_damage)
	if use_charm and bool(attacker.get("bond_charm_equipped", false)):
		damage += 1
	if _has_creature_affinity_advantage(attacker, defender):
		damage += 1
	return damage


func _capture_nearest_creature() -> void:
	if current_layer != "surface":
		status_message = "A fauna só aparece na superfície neste update."
		return
	if creature_battle.get("active", false):
		status_message = "Espere a batalha terminar antes de capturar."
		return
	if int(inventory.get("bio_capsule", 0)) <= 0:
		status_message = "Sem bio-selo: pressione T para montar um com madeira e pedra."
		return
	var creature_id := _closest_wild_creature(player.global_position, TILE_SIZE * 2.1, "", "")
	if creature_id.is_empty():
		status_message = "Chegue perto de uma criatura antes de usar o bio-selo."
		return
	var wild: Dictionary = wild_creatures[creature_id]
	var health := int(wild.get("health", 0))
	var capture_threshold := ceili(float(int(wild.get("max_health", 1))) * 0.5)
	var calm := ["feeding", "resting"].has(str(wild.get("state", "")))
	if health > capture_threshold and not calm:
		status_message = "%s ainda está alerta. Espere enquanto se alimenta ou enfraqueça-a." % str(wild.get("name", "A criatura"))
		return
	inventory["bio_capsule"] = int(inventory.get("bio_capsule", 0)) - 1
	wild["health"] = maxi(ceili(float(int(wild.get("max_health", 1))) * 0.5), health)
	wild["bond_xp"] = 0
	wild["ability_unlocked"] = false
	wild["state"] = "resting"
	wild["rest_timer"] = 0.0
	wild["recovery_timer"] = 0.0
	var habitat_cell: Vector2i = _world_to_cell(Vector2(wild.get("position", player.global_position)))
	wild["habitat_biome"] = str(biomes.get(habitat_cell, wild.get("habitat_biome", "highlands")))
	creature_catalog.append(wild.duplicate(true))
	wild_creatures.erase(creature_id)
	if selected_companion_id.is_empty():
		selected_companion_id = creature_id
	status_message = "%s registrada no catálogo. Pressione B perto de um predador para batalhar." % str(wild.get("name", "Criatura"))
	queue_redraw()


func _cycle_companion() -> void:
	if creature_catalog.is_empty():
		status_message = "Seu catálogo ainda está vazio; capture uma criatura primeiro."
		return
	var current_index := _companion_index(selected_companion_id)
	var next_index := posmod(current_index + 1, creature_catalog.size())
	selected_companion_id = str(creature_catalog[next_index].get("id", ""))
	status_message = "Companheiro selecionado: %s." % str(creature_catalog[next_index].get("name", "criatura"))
	queue_redraw()


func _companion_index(creature_id: String) -> int:
	if creature_id.is_empty():
		return -1
	for index in range(creature_catalog.size()):
		if str(creature_catalog[index].get("id", "")) == creature_id:
			return index
	return -1


func _start_creature_battle() -> void:
	if current_layer != "surface":
		status_message = "As batalhas de criaturas acontecem na superfície neste update."
		return
	if creature_battle.get("active", false):
		status_message = "A batalha automática já está acontecendo."
		return
	var companion_index := _companion_index(selected_companion_id)
	if companion_index < 0:
		status_message = "Capture uma criatura antes de iniciar uma batalha."
		return
	var companion: Dictionary = creature_catalog[companion_index]
	if int(companion.get("health", 0)) <= 0:
		status_message = "%s precisa descansar antes de lutar." % str(companion.get("name", "Seu companheiro"))
		return
	var wild_id := _closest_wild_creature(player.global_position, CREATURE_BATTLE_RADIUS, "stalker", "")
	if wild_id.is_empty():
		status_message = "Nenhum predador por perto. Siga os rastros e tente novamente."
		return
	var wild: Dictionary = wild_creatures[wild_id]
	if int(wild.get("health", 0)) <= 0:
		status_message = "O predador está se recuperando; escolha outro encontro."
		return
	var companion_start := _find_open_creature_position(player.global_position - Vector2(TILE_SIZE, 0.0))
	var wild_start := _find_open_creature_position(player.global_position + Vector2(TILE_SIZE, 0.0))
	creature_battle = {
		"active": true,
		"companion_id": selected_companion_id,
		"wild_id": wild_id,
		"companion_position": companion_start,
		"wild_position": wild_start,
		"companion_hp": int(companion.get("health", companion.get("max_health", 1))),
		"wild_hp": int(wild.get("health", 1)),
		"companion_attack_timer": 0.35,
		"wild_attack_timer": 0.75,
		"companion_ability_timer": 2.0,
		"wild_ability_timer": 2.5,
		"tonic_cooldown": 0.0,
		"elapsed": 0.0,
	}
	wild["state"] = "battle"
	wild_creatures[wild_id] = wild
	status_message = "%s enfrenta %s. Eles atacarão por conta própria." % [str(companion.get("name", "Seu companheiro")), str(wild.get("name", "o predador"))]
	queue_redraw()


func _advance_creature_battle(delta: float) -> void:
	if not creature_battle.get("active", false):
		return
	var companion_index := _companion_index(str(creature_battle.get("companion_id", "")))
	var wild_id := str(creature_battle.get("wild_id", ""))
	if companion_index < 0 or not wild_creatures.has(wild_id):
		creature_battle.clear()
		return
	var companion: Dictionary = creature_catalog[companion_index]
	var wild: Dictionary = wild_creatures[wild_id]
	var companion_position: Vector2 = creature_battle.get("companion_position", player.global_position)
	var wild_position: Vector2 = creature_battle.get("wild_position", wild.get("position", player.global_position))
	creature_battle["elapsed"] = float(creature_battle.get("elapsed", 0.0)) + delta
	creature_battle["companion_attack_timer"] = maxf(0.0, float(creature_battle.get("companion_attack_timer", 0.0)) - delta)
	creature_battle["wild_attack_timer"] = maxf(0.0, float(creature_battle.get("wild_attack_timer", 0.0)) - delta)
	creature_battle["companion_ability_timer"] = maxf(0.0, float(creature_battle.get("companion_ability_timer", 0.0)) - delta)
	creature_battle["wild_ability_timer"] = maxf(0.0, float(creature_battle.get("wild_ability_timer", 0.0)) - delta)
	creature_battle["tonic_cooldown"] = maxf(0.0, float(creature_battle.get("tonic_cooldown", 0.0)) - delta)
	var distance := companion_position.distance_to(wild_position)
	if distance > 24.0:
		companion_position = _move_creature_position(companion_position, wild_position, float(companion.get("speed", 45.0)), delta)
		wild_position = _move_creature_position(wild_position, companion_position, float(wild.get("speed", 45.0)), delta)
		distance = companion_position.distance_to(wild_position)
	var ally_hp := int(creature_battle.get("companion_hp", companion.get("health", 1)))
	var enemy_hp := int(creature_battle.get("wild_hp", wild.get("health", 1)))
	if distance <= 27.0 and float(creature_battle["companion_attack_timer"]) <= 0.0:
		var ally_damage := 1
		if bool(companion.get("ability_unlocked", false)) and float(creature_battle["companion_ability_timer"]) <= 0.0:
			ally_damage = 2
			creature_battle["companion_ability_timer"] = 3.2
			status_message = "%s usa %s!" % [str(companion.get("name", "Seu companheiro")), str(companion.get("ability_name", "sua habilidade"))]
		ally_damage = _creature_attack_damage(companion, wild, ally_damage, true)
		enemy_hp = maxi(0, enemy_hp - ally_damage)
		creature_battle["companion_attack_timer"] = 0.82
	if enemy_hp > 0 and distance <= 27.0 and float(creature_battle["wild_attack_timer"]) <= 0.0:
		var enemy_damage := int(wild.get("damage", 1))
		if float(creature_battle["wild_ability_timer"]) <= 0.0:
			enemy_damage += 1
			creature_battle["wild_ability_timer"] = 3.5
		enemy_damage = _creature_attack_damage(wild, companion, enemy_damage)
		ally_hp = maxi(0, ally_hp - enemy_damage)
		creature_battle["wild_attack_timer"] = 0.96
	creature_battle["companion_position"] = companion_position
	creature_battle["wild_position"] = wild_position
	creature_battle["companion_hp"] = ally_hp
	creature_battle["wild_hp"] = enemy_hp
	if enemy_hp <= 0:
		companion["health"] = maxi(1, ally_hp)
		companion["bond_xp"] = int(companion.get("bond_xp", 0)) + 1
		var skill_unlocked_now := not bool(companion.get("ability_unlocked", false)) and int(companion["bond_xp"]) >= CREATURE_BOND_SKILL_THRESHOLD
		if skill_unlocked_now:
			companion["ability_unlocked"] = true
		var evolved_now := int(companion.get("evolution_stage", 0)) < 1 and int(companion["bond_xp"]) >= CREATURE_EVOLUTION_THRESHOLD
		if evolved_now:
			companion["evolution_stage"] = 1
			companion["max_health"] = int(companion.get("max_health", 1)) + CREATURE_EVOLUTION_HEALTH_BONUS
			companion["health"] = mini(int(companion["max_health"]), int(companion["health"]) + CREATURE_EVOLUTION_HEALTH_BONUS)
		wild["health"] = 0
		wild["state"] = "exhausted"
		wild["position"] = wild_position
		wild["recovery_timer"] = 30.0
		creature_catalog[companion_index] = companion
		wild_creatures[wild_id] = wild
		creature_battle.clear()
		if evolved_now:
			status_message = "%s evoluiu ao alcançar o nível 3: +%d vida máxima." % [str(companion.get("name", "Seu companheiro")), CREATURE_EVOLUTION_HEALTH_BONUS]
		elif skill_unlocked_now:
			status_message = "%s venceu: vínculo nível 2 desbloqueou %s." % [str(companion.get("name", "Seu companheiro")), str(companion.get("ability_name", "uma habilidade"))]
		else:
			status_message = "%s venceu e ganhou 1 ponto de vínculo (%d/%d)." % [str(companion.get("name", "Seu companheiro")), int(companion["bond_xp"]), CREATURE_BOND_SKILL_THRESHOLD]
	elif ally_hp <= 0:
		companion["health"] = 1
		wild["health"] = enemy_hp
		wild["position"] = wild_position
		wild["state"] = "resting"
		wild["think_timer"] = 6.0
		creature_catalog[companion_index] = companion
		wild_creatures[wild_id] = wild
		creature_battle.clear()
		status_message = "%s recuou ferido. Ele ficará no catálogo e se recuperará." % str(companion.get("name", "Seu companheiro"))
	queue_redraw()


func _use_weapon_skill() -> void:
	if weapon_skill_cooldown > 0.0:
		status_message = "Habilidade da lâmina recarregando: %.1f s." % weapon_skill_cooldown
		return
	weapon_skill_cooldown = 2.8 if weapon_skill_level == 1 else 2.3
	var reach := 76.0 if weapon_skill_level == 1 else 104.0
	if not _can_hit_boss(reach):
		status_message = "A habilidade errou; o guardião está fora do arco."
		return
	var damage := 2 if weapon_skill_level == 1 else 3
	_damage_boss(damage)
	if not boss_defeated:
		status_message = "Arco de lâmina acertou (%d/%d)." % [boss_hp, BOSS_MAX_HP]


func _can_hit_boss(reach: float) -> bool:
	if boss_defeated:
		return false
	var to_boss := boss_position - player.global_position
	var distance := to_boss.length()
	if distance > reach:
		return false
	var direction := to_boss / distance if distance > 0.0 else Vector2.ZERO
	var step_count := maxi(1, ceili(distance / (TILE_SIZE * 0.25)))
	for step_index in range(1, step_count):
		var sample_position := player.global_position + direction * (distance * float(step_index) / float(step_count))
		if _is_cave_wall(_world_to_cell(sample_position)):
			return false
	return player.look_direction.normalized().dot(to_boss.normalized()) >= 0.45


func _damage_boss(amount: int) -> void:
	if boss_defeated:
		return
	boss_hp = maxi(0, boss_hp - amount)
	boss_hit_timer = 0.24
	if boss_hp == 0:
		boss_defeated = true
		boss_state = "defeated"
		boss_state_timer = 0.0
		weapon_skill_level = 2
		weapon_skill_cooldown = 0.0
		status_message = "Guardião vencido: o Núcleo de Veio melhorou sua habilidade e abriu a saída."
		if bool(call("_try_grant_guardian_rescue_ship")):
			status_message += " Você recuperou uma nave: toque em Rotas ou pressione N para explorar o espaço."
	queue_redraw()


func _damage_player(amount: int) -> void:
	if player.is_dodging() or player_hurt_timer > 0.0:
		return
	successful_player_dodges = 0
	player_hp = maxi(0, player_hp - amount)
	player_hurt_timer = 0.7
	if player_hp <= 0:
		player_hp = PLAYER_MAX_HP
		player.position = _cell_center(cave_entrance)
		player_hurt_timer = 0.0
		status_message = "Você caiu; voltou à entrada. A fábrica, inventário e dano no guardião foram preservados."
	else:
		status_message = "Você recebeu dano; vida: %d/%d." % [player_hp, PLAYER_MAX_HP]


func _craft_copper_wire() -> void:
	if int(inventory.get("copper_plate", 0)) < 1:
		status_message = "Falta uma placa condutora para fabricar fio de cobre."
		return
	inventory["copper_plate"] = int(inventory["copper_plate"]) - 1
	inventory["copper_wire"] = int(inventory.get("copper_wire", 0)) + 2
	status_message = "Uma placa virou dois fios de cobre."


func _craft_circuit() -> void:
	if _circuit_wire_count(inventory) < 2 or int(inventory.get("iron_plate", 0)) < 1:
		status_message = "Circuito precisa de dois fios condutores e uma placa de ferro."
		return
	var copper_wires_used := mini(2, int(inventory.get("copper_wire", 0)))
	var nickel_wires_used := 2 - copper_wires_used
	inventory["copper_wire"] = int(inventory.get("copper_wire", 0)) - copper_wires_used
	inventory["nickel_wire"] = int(inventory.get("nickel_wire", 0)) - nickel_wires_used
	inventory["iron_plate"] = int(inventory["iron_plate"]) - 1
	inventory["circuit"] = int(inventory.get("circuit", 0)) + 1
	status_message = "Circuito montado. Use 4 para instalar uma mineradora avançada."


func _rail_train_uses_cell(cell: Vector2i) -> bool:
	if not bool(rail_train.get("exists", false)):
		return false
	if cell == rail_train.get("station_a", Vector2i(-1, -1)) or cell == rail_train.get("station_b", Vector2i(-1, -1)):
		return true
	return (rail_train.get("route", []) as Array).has(cell)


func _remove_building(cell: Vector2i) -> void:
	if bool(vehicle_state.get("exists", false)) and _world_to_cell(Vector2(vehicle_state.get("position", Vector2.ZERO))) == cell:
		_remove_rover(cell)
		return
	if city_buildings.has(cell):
		_remove_city_building(cell)
		return
	if current_layer != "surface":
		return
	if not buildings.has(cell):
		if not lava_foundations.has(cell):
			return
		if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
			status_message = "Chegue mais perto para desmontar."
			return
		var foundation_cost: Dictionary = BUILDING_COSTS["lava_foundation"]
		for item in foundation_cost:
			var foundation_refund := int(floor(float(foundation_cost[item]) * 0.5))
			inventory[item] = int(inventory.get(item, 0)) + foundation_refund
		lava_foundations.erase(cell)
		status_message = "Fundação refratária desmontada."
		queue_redraw()
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para desmontar."
		return
	var building: Dictionary = buildings[cell]
	var kind := str(building.get("kind", ""))
	if (kind == "rail_track" or kind == "storage_depot") and _rail_train_uses_cell(cell):
		status_message = "Mantenha os trilhos e os dois depósitos da rota enquanto o trem estiver instalado."
		return
	var cost: Dictionary = BUILDING_COSTS.get(kind, {})
	for item in cost:
		var refund := int(floor(float(cost[item]) * 0.5))
		inventory[item] = int(inventory.get(item, 0)) + refund
	var cargo := str(building.get("cargo", ""))
	if not cargo.is_empty():
		inventory[cargo] = int(inventory.get(cargo, 0)) + 1
	if kind == "belt_crossing":
		for crossing_cargo_key in ["cross_horizontal_cargo", "cross_vertical_cargo"]:
			var crossing_cargo := str(building.get(crossing_cargo_key, ""))
			if STORAGE_ITEM_KINDS.has(crossing_cargo):
				inventory[crossing_cargo] = int(inventory.get(crossing_cargo, 0)) + 1
	if kind == "wire_mill":
		var pending_wires := clampi(int(building.get("wire_output", 0)), 0, 2)
		var pending_wire_kind := str(building.get("wire_output_kind", ""))
		if pending_wires > 0 and not ["copper_wire", "nickel_wire"].has(pending_wire_kind):
			pending_wire_kind = "copper_wire"
		if pending_wires > 0:
			inventory[pending_wire_kind] = int(inventory.get(pending_wire_kind, 0)) + pending_wires
	elif kind == "circuit_assembler":
		var input_buffer := _normalize_circuit_input_buffer(building.get("input_buffer", {}))
		for item in input_buffer:
			inventory[item] = int(inventory.get(item, 0)) + int(input_buffer[item])
		inventory["circuit"] = int(inventory.get("circuit", 0)) + clampi(int(building.get("circuit_output", 0)), 0, 1)
	elif kind == "storage_depot":
		var stored_items := _normalize_storage_buffer(building.get("stored_items", {}))
		for item in stored_items:
			inventory[item] = int(inventory.get(item, 0)) + int(stored_items[item])
	var ore_buffer: Variant = building.get("ore_buffer", {})
	if ore_buffer is Dictionary:
		for ore_kind in ore_buffer:
			inventory[ore_kind] = int(inventory.get(ore_kind, 0)) + int(ore_buffer[ore_kind])
	elif int(ore_buffer) > 0:
		inventory["copper_ore"] = int(inventory.get("copper_ore", 0)) + int(ore_buffer)
	var fluid_cargo := str(building.get("fluid_cargo", ""))
	if fluid_cargo == "crude_oil":
		inventory["crude_oil"] = int(inventory.get("crude_oil", 0)) + 1
	if kind == "oil_tank":
		inventory["crude_oil"] = int(inventory.get("crude_oil", 0)) + clampi(int(building.get("crude_oil", 0)), 0, OIL_TANK_CAPACITY)
	if kind == "farm_plot":
		match str(building.get("crop_state", "empty")):
			"growing":
				inventory["crop_seed"] = int(inventory.get("crop_seed", 0)) + 1
			"ripe":
				inventory["crop_seed"] = int(inventory.get("crop_seed", 0)) + 1
				inventory["field_food"] = int(inventory.get("field_food", 0)) + 2
	if kind == "smelter" or kind == "farm_plot":
		_clear_villager_work_contracts(cell)
	buildings.erase(cell)
	goal_complete = _has_advanced_drill()
	status_message = "%s desmontada; metade dos materiais foi recuperada." % _building_name(kind)
	queue_redraw()


func _remove_city_building(cell: Vector2i) -> void:
	if current_layer != "surface" or player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para desmontar."
		return
	var kind := str(city_buildings[cell].get("kind", ""))
	var cost: Dictionary = CITY_BUILDING_COSTS.get(kind, {})
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) + int(floor(float(cost[item]) * 0.5))
	city_buildings.erase(cell)
	status_message = "%s desmontada; metade dos materiais voltou ao inventário." % _building_name(kind)
	queue_redraw()
