extends "res://scripts/game_module_10.gd"

func _nearest_free_farm_plot(villager: Dictionary) -> Vector2i:
	var origin: Vector2 = villager.get("work_position", villager.get("position", Vector2.ZERO))
	var best_cell := Vector2i(-1, -1)
	var best_distance := TILE_SIZE * FARMER_PLOT_RADIUS_TILES + 1.0
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "farm_plot" or _farm_plot_has_assigned_worker(cell):
			continue
		if _farm_plot_worker_target(cell).x < 0.0:
			continue
		var distance := origin.distance_to(_cell_center(cell))
		if distance <= TILE_SIZE * FARMER_PLOT_RADIUS_TILES and distance < best_distance:
			best_cell = cell
			best_distance = distance
	return best_cell


func _farm_plot_has_assigned_worker(cell: Vector2i) -> bool:
	for villager in villagers.values():
		if villager.get("job_building_cell", Vector2i(-1, -1)) == cell:
			return true
	return false


func _villager_job_matches_building(villager: Dictionary, cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or not buildings.has(cell):
		return false
	var role := str(villager.get("role", ""))
	var kind := str(buildings[cell].get("kind", ""))
	return (role == "blacksmith" and kind == "smelter") or (role == "farmer" and kind == "farm_plot")


func _villager_meets_work_requirements(villager: Dictionary) -> bool:
	return str(villager.get("request_state", "")) == "complete" and int(villager.get("relationship", 0)) >= 20 and not bool(villager.get("hostile", false)) and not bool(villager.get("threatened", false)) and not bool(villager.get("sheltering", false))


func _villager_job_target(villager: Dictionary, cell: Vector2i) -> Vector2:
	if str(villager.get("role", "")) == "farmer":
		return _farm_plot_worker_target(cell)
	return _smelter_worker_target(cell)


func _active_smelter_worker(cell: Vector2i) -> Dictionary:
	if not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "smelter" or _village_phase_for_clock(world_clock) != "work":
		return {}
	var worker_target := _smelter_worker_target(cell)
	if worker_target.x < 0.0:
		return {}
	for villager in villagers.values():
		if villager.get("job_building_cell", Vector2i(-1, -1)) != cell:
			continue
		if str(villager.get("role", "")) != "blacksmith" or not _villager_meets_work_requirements(villager):
			continue
		if str(villager.get("routine_state", "")) != "working":
			continue
		var worker_position: Vector2 = villager.get("position", Vector2.ZERO)
		if worker_position.distance_to(worker_target) <= 5.0:
			return villager
	return {}


func _active_farm_worker(cell: Vector2i) -> Dictionary:
	if not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "farm_plot" or _village_phase_for_clock(world_clock) != "work":
		return {}
	var worker_target := _farm_plot_worker_target(cell)
	if worker_target.x < 0.0:
		return {}
	for villager in villagers.values():
		if villager.get("job_building_cell", Vector2i(-1, -1)) != cell or str(villager.get("role", "")) != "farmer":
			continue
		if not _villager_meets_work_requirements(villager) or str(villager.get("routine_state", "")) != "working":
			continue
		var worker_position: Vector2 = villager.get("position", Vector2.ZERO)
		if worker_position.distance_to(worker_target) <= 5.0:
			return villager
	return {}


func _clear_villager_work_contracts(cell: Vector2i) -> void:
	for villager_id in villagers.keys():
		var villager: Dictionary = villagers[villager_id]
		if villager.get("job_building_cell", Vector2i(-1, -1)) != cell:
			continue
		villager["job_building_cell"] = Vector2i(-1, -1)
		if _village_phase_for_clock(world_clock) == "work":
			villager["target_position"] = villager.get("work_position", villager.get("home_position", Vector2.ZERO))
			villager["routine_state"] = "walking"
		villagers[villager_id] = villager


func _validate_villager_job_assignments() -> void:
	var claimed_cells: Dictionary = {}
	for villager_id in villagers.keys():
		var villager: Dictionary = villagers[villager_id]
		var cell: Vector2i = villager.get("job_building_cell", Vector2i(-1, -1))
		if cell.x < 0 or cell.y < 0:
			continue
		if not _villager_job_matches_building(villager, cell) or _villager_job_target(villager, cell).x < 0.0 or claimed_cells.has(cell):
			villager["job_building_cell"] = Vector2i(-1, -1)
			if _village_phase_for_clock(world_clock) == "work":
				villager["target_position"] = villager.get("work_position", villager.get("home_position", Vector2.ZERO))
				villager["routine_state"] = "walking"
			villagers[villager_id] = villager
			continue
		claimed_cells[cell] = true


func _intimidate_nearest_villager() -> void:
	var villager_id := _nearest_villager(player.global_position, TILE_SIZE * 1.6)
	if villager_id.is_empty():
		status_message = "Não há morador perto para intimidar."
		return
	var villager: Dictionary = villagers[villager_id]
	if bool(villager.get("threatened", false)):
		status_message = "%s já sabe que você é uma ameaça e não cede mais." % str(villager.get("name", "O morador"))
		return
	villager["threatened"] = true
	villager["relationship"] = clampi(int(villager.get("relationship", 0)) - 20, -100, 100)
	if ["available", "accepted"].has(str(villager.get("request_state", ""))):
		villager["request_state"] = "abandoned"
	if int(villager["relationship"]) <= -20:
		villager["hostile"] = true
	village_reputation = clampi(village_reputation - 5, -100, 100)
	villagers[villager_id] = villager
	status_message = "Você intimidou %s: relação -20, reputação da vila -5; o pedido foi perdido." % str(villager.get("name", "O morador"))


func _decide_creature_behavior(creature_id: String, creature: Dictionary) -> void:
	var template := str(creature.get("template", ""))
	var position: Vector2 = creature.get("position", Vector2.ZERO)
	if template == "stalker" and int(creature.get("health", 0)) <= ceili(float(int(creature.get("max_health", 1))) * 0.35):
		if str(creature.get("state", "")) != "fleeing":
			var away_from_player: Vector2 = position - player.global_position
			if away_from_player.length_squared() < 1.0:
				away_from_player = Vector2.UP
			creature["state"] = "fleeing"
			creature["target_position"] = position + away_from_player.normalized() * TILE_SIZE * 4.0
			return
		if position.distance_to(Vector2(creature.get("target_position", position))) > 24.0:
			return
		creature["state"] = "resting"
		creature["rest_timer"] = 0.0
		return
	var predator_id := _closest_wild_creature(position, TILE_SIZE * 4.0, "stalker", creature_id)
	if template != "stalker" and not predator_id.is_empty():
		var predator: Dictionary = wild_creatures[predator_id]
		var away: Vector2 = position - Vector2(predator.get("position", position))
		if away.length_squared() < 1.0:
			away = Vector2.RIGHT
		creature["state"] = "fleeing"
		creature["target_position"] = position + away.normalized() * TILE_SIZE * 5.0
		return
	if template != "stalker" and position.distance_to(player.global_position) < TILE_SIZE * 2.2:
		var away_from_player: Vector2 = position - player.global_position
		if away_from_player.length_squared() < 1.0:
			away_from_player = Vector2.UP
		creature["state"] = "fleeing"
		creature["target_position"] = position + away_from_player.normalized() * TILE_SIZE * 4.0
		return
	if template == "stalker":
		var prey_id := _closest_wild_prey(position, TILE_SIZE * 5.0, creature_id)
		if not prey_id.is_empty():
			var prey: Dictionary = wild_creatures[prey_id]
			creature["state"] = "hunting"
			creature["target_id"] = prey_id
			creature["target_position"] = prey.get("position", position)
			return
		if str(creature.get("state", "")) == "hunting":
			creature["state"] = "roaming"
			creature.erase("target_id")
		if float(creature.get("hunger", 0.0)) > 0.75:
			creature["state"] = "resting"
			return
		_creature_choose_roam_target(creature)
		return
	var current_state := str(creature.get("state", ""))
	if current_state == "feeding":
		return
	if current_state == "resting":
		return
	if position.distance_to(Vector2(creature.get("target_position", position))) < 14.0:
		creature["state"] = "feeding" if float(creature.get("hunger", 0.0)) >= 0.5 else "resting"
		creature["think_timer"] = 1.0
	else:
		creature["state"] = "seeking" if float(creature.get("hunger", 0.0)) >= 0.5 else "roaming"
		if str(creature.get("state", "")) != "seeking" and position.distance_to(Vector2(creature.get("target_position", position))) < TILE_SIZE:
			_creature_choose_roam_target(creature)


func _creature_choose_roam_target(creature: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	var decision_seed := int(creature.get("decision_seed", 1)) + int(creature.get("decision_count", 0)) * 104729
	rng.seed = decision_seed if decision_seed != 0 else 1
	creature["decision_count"] = int(creature.get("decision_count", 0)) + 1
	var origin_cell := _world_to_cell(creature.get("position", Vector2.ZERO))
	var target := Vector2(creature.get("position", Vector2.ZERO))
	for _attempt in range(12):
		var candidate := origin_cell + Vector2i(rng.randi_range(-6, 6), rng.randi_range(-6, 6))
		if _is_wild_walkable(_cell_center(candidate)):
			target = _cell_center(candidate)
			break
	creature["target_position"] = target


func _closest_wild_prey(position: Vector2, max_distance: float, ignore_id: String) -> String:
	var closest_id := ""
	var closest_distance := max_distance
	for id_variant in wild_creatures.keys():
		var creature_id := str(id_variant)
		if creature_id == ignore_id:
			continue
		var creature: Dictionary = wild_creatures[creature_id]
		if not ["grazer", "skitter"].has(str(creature.get("template", ""))) or int(creature.get("health", 0)) <= 0:
			continue
		var distance := position.distance_to(Vector2(creature.get("position", Vector2.ZERO)))
		if distance < closest_distance:
			closest_distance = distance
			closest_id = creature_id
	return closest_id


func _closest_wild_creature(position: Vector2, max_distance: float, required_template: String, ignore_id: String) -> String:
	var closest_id := ""
	var closest_distance := max_distance
	for id_variant in wild_creatures.keys():
		var creature_id := str(id_variant)
		if creature_id == ignore_id:
			continue
		var creature: Dictionary = wild_creatures[creature_id]
		if not required_template.is_empty() and str(creature.get("template", "")) != required_template:
			continue
		if not required_template.is_empty() and int(creature.get("health", 0)) <= 0:
			continue
		if str(creature.get("state", "")) == "battle":
			continue
		var distance := position.distance_to(Vector2(creature.get("position", Vector2.ZERO)))
		if distance < closest_distance:
			closest_distance = distance
			closest_id = creature_id
	return closest_id


func _move_creature_position(position: Vector2, target: Vector2, speed: float, delta: float) -> Vector2:
	var difference := target - position
	if difference.length() <= 1.0:
		return position
	var direction := difference.normalized()
	var distance := minf(difference.length(), speed * delta)
	var steps := maxi(1, ceili(distance / (TILE_SIZE * 0.25)))
	var result := position
	for _step in range(steps):
		var candidate := result + direction * (distance / float(steps))
		if not _is_wild_walkable(candidate):
			break
		result = candidate
	return result


func _find_open_creature_position(position: Vector2) -> Vector2:
	var origin_cell := _world_to_cell(position)
	var offsets: Array[Vector2i] = [
		Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1),
		Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1),
		Vector2i(2, 0), Vector2i(0, 2), Vector2i(-2, 0), Vector2i(0, -2),
	]
	for offset in offsets:
		var candidate := _cell_center(origin_cell + offset)
		if _is_wild_walkable(candidate):
			return candidate
	return _cell_center(spawn_cell)


func _is_wild_walkable(position: Vector2) -> bool:
	var cell := _world_to_cell(position)
	if cell.x < 1 or cell.y < 1 or cell.x >= WORLD_SIZE - 1 or cell.y >= WORLD_SIZE - 1:
		return false
	var terrain_kind := int(terrain.get(cell, TERRAIN_WATER))
	if terrain_kind == TERRAIN_WATER or (terrain_kind == TERRAIN_LAVA and not lava_foundations.has(cell)):
		return false
	if resources.has(cell):
		var resource: Dictionary = resources[cell]
		if str(resource.get("kind", "")) in ["wood", "stone"] and int(resource.get("remaining", 0)) > 0:
			return false
	return true


func _craft_bio_capsule() -> void:
	if int(inventory.get("wood", 0)) < 1 or int(inventory.get("stone", 0)) < 1:
		status_message = "Um bio-selo precisa de 1 madeira e 1 pedra."
		return
	inventory["wood"] = int(inventory.get("wood", 0)) - 1
	inventory["stone"] = int(inventory.get("stone", 0)) - 1
	inventory["bio_capsule"] = int(inventory.get("bio_capsule", 0)) + 1
	status_message = "Bio-selo montado. Aproxime-se de uma criatura para capturá-la."


func _craft_bond_charm() -> void:
	if creature_battle.get("active", false):
		status_message = "Prepare o amuleto antes da batalha."
		return
	if int(inventory.get("circuit", 0)) < 1 or int(inventory.get("iron_plate", 0)) < 1:
		status_message = "O amuleto de vínculo precisa de 1 circuito e 1 placa de ferro."
		return
	inventory["circuit"] = int(inventory.get("circuit", 0)) - 1
	inventory["iron_plate"] = int(inventory.get("iron_plate", 0)) - 1
	inventory["bond_charm"] = int(inventory.get("bond_charm", 0)) + 1
	status_message = "Amuleto de vínculo montado. Pressione U para equipá-lo."


func _toggle_bond_charm() -> void:
	if creature_battle.get("active", false):
		status_message = "Só é possível trocar equipamento fora de batalha."
		return
	var companion_index := _companion_index(selected_companion_id)
	if companion_index < 0:
		status_message = "Capture uma criatura antes de equipar o amuleto."
		return
	var companion: Dictionary = creature_catalog[companion_index]
	if bool(companion.get("bond_charm_equipped", false)):
		companion["bond_charm_equipped"] = false
		inventory["bond_charm"] = int(inventory.get("bond_charm", 0)) + 1
		status_message = "%s guardou o amuleto de vínculo." % str(companion.get("name", "Seu companheiro"))
	else:
		if int(inventory.get("bond_charm", 0)) <= 0:
			status_message = "Sem amuleto; pressione J para montar um."
			return
		companion["bond_charm_equipped"] = true
		inventory["bond_charm"] = int(inventory.get("bond_charm", 0)) - 1
		status_message = "%s equipou o amuleto: +1 de dano." % str(companion.get("name", "Seu companheiro"))
	creature_catalog[companion_index] = companion


func _craft_bond_tonic() -> void:
	if creature_battle.get("active", false):
		status_message = "Prepare o tônico antes da batalha."
		return
	if int(inventory.get("bio_capsule", 0)) < 1 or int(inventory.get("wood", 0)) < 1:
		status_message = "Um tônico precisa de 1 bio-selo e 1 madeira."
		return
	inventory["bio_capsule"] = int(inventory.get("bio_capsule", 0)) - 1
	inventory["wood"] = int(inventory.get("wood", 0)) - 1
	inventory["bond_tonic"] = int(inventory.get("bond_tonic", 0)) + 1
	status_message = "Tônico de recuperação preparado. Pressione H durante uma batalha."


func _use_bond_tonic() -> void:
	if not creature_battle.get("active", false):
		status_message = "O tônico só pode ser usado durante uma batalha de criaturas."
		return
	var cooldown := float(creature_battle.get("tonic_cooldown", 0.0))
	if cooldown > 0.0:
		status_message = "Tônico recarregando: %.1f s." % cooldown
		return
	if int(inventory.get("bond_tonic", 0)) <= 0:
		status_message = "Sem tônico; pressione Y para preparar um antes da próxima batalha."
		return
	var companion_index := _companion_index(str(creature_battle.get("companion_id", "")))
	if companion_index < 0:
		status_message = "O companheiro desta batalha não está no catálogo."
		return
	var companion: Dictionary = creature_catalog[companion_index]
	var current_health := int(creature_battle.get("companion_hp", 0))
	var max_health := int(companion.get("max_health", 1))
	if current_health >= max_health:
		status_message = "O companheiro já está com a vida cheia."
		return
	var restored_health := mini(max_health, current_health + CREATURE_TONIC_HEAL)
	creature_battle["companion_hp"] = restored_health
	creature_battle["tonic_cooldown"] = CREATURE_TONIC_COOLDOWN
	inventory["bond_tonic"] = int(inventory.get("bond_tonic", 0)) - 1
	status_message = "Tônico usado: %d/%d HP. A batalha continua." % [restored_health, max_health]


func _creature_level(creature: Dictionary) -> int:
	return clampi(1 + floori(float(int(creature.get("bond_xp", 0))) / float(CREATURE_BOND_SKILL_THRESHOLD)), 1, 3)


func _creature_affinity(template: String) -> String:
	return str(_creature_template_stats(template, 1).get("affinity", "flora"))


func _has_creature_affinity_advantage(attacker: Dictionary, defender: Dictionary) -> bool:
	var attacker_affinity := _creature_affinity(str(attacker.get("template", "grazer")))
	var defender_affinity := _creature_affinity(str(defender.get("template", "grazer")))
	return (attacker_affinity == "flora" and defender_affinity == "mineral") or (attacker_affinity == "mineral" and defender_affinity == "vento") or (attacker_affinity == "vento" and defender_affinity == "flora")
