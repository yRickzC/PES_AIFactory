extends "res://scripts/game_module_07.gd"

func _player_attack() -> void:
	if current_layer == "surface":
		if _attack_nearest_raid_unit():
			return
		_attack_nearest_wild_creature()
		return
	if boss_defeated:
		status_message = "A sala do guardião está livre; siga pela saída aberta."
		return
	if attack_cooldown > 0.0:
		status_message = "A lâmina ainda está se recuperando."
		return
	attack_cooldown = 0.42
	if not _can_hit_boss(52.0):
		status_message = "O golpe não alcançou o guardião; aproxime-se e mire nele."
		return
	_damage_boss(1)
	if not boss_defeated:
		status_message = "Golpe acertou o Guardião de Veio (%d/%d)." % [boss_hp, BOSS_MAX_HP]


func _attack_nearest_wild_creature() -> void:
	if creature_battle.get("active", false):
		status_message = "Deixe seu companheiro lutar; você não causa dano nessa batalha."
		return
	if attack_cooldown > 0.0:
		status_message = "O golpe ainda está se recuperando."
		return
	var target_id := _closest_wild_creature(player.global_position, 54.0, "", "")
	if target_id.is_empty():
		status_message = "Nenhuma criatura ao alcance do golpe."
		return
	var creature: Dictionary = wild_creatures[target_id]
	var to_target: Vector2 = creature.get("position", Vector2.ZERO) - player.global_position
	if player.look_direction.normalized().dot(to_target.normalized()) < 0.35:
		status_message = "Vire-se para acertar a criatura que está atrás de você."
		return
	if int(creature.get("health", 0)) <= 0:
		status_message = "%s está exausta; tente capturá-la com G." % str(creature.get("name", "A criatura"))
		return
	attack_cooldown = 0.42
	var damage := 1 + melee_damage_bonus
	creature["health"] = maxi(0, int(creature.get("health", 1)) - damage)
	creature["state"] = "fleeing" if str(creature.get("template", "")) != "stalker" else "hunting"
	creature["target_position"] = creature.get("position", Vector2.ZERO) + (to_target.normalized() * -TILE_SIZE * 4.0)
	if int(creature["health"]) <= 0:
		creature["state"] = "exhausted"
		creature["recovery_timer"] = 30.0
		status_message = "%s caiu exausta. Use G antes que se recupere." % str(creature.get("name", "A criatura"))
	else:
		status_message = "Golpe acertou %s com %d de dano (%d/%d)." % [str(creature.get("name", "criatura")), damage, int(creature["health"]), int(creature.get("max_health", 1))]
	wild_creatures[target_id] = creature
	queue_redraw()


func _advance_wildlife(delta: float) -> void:
	if current_layer != "surface":
		return
	if creature_battle.get("active", false):
		_advance_creature_battle(delta)
		return
	_advance_companion_recovery(delta)
	var creature_ids: Array = wild_creatures.keys()
	for id_variant in creature_ids:
		var creature_id := str(id_variant)
		if not wild_creatures.has(creature_id):
			continue
		var creature: Dictionary = wild_creatures[creature_id]
		var health := int(creature.get("health", 0))
		var max_health := int(creature.get("max_health", 1))
		if health <= 0:
			creature["recovery_timer"] = maxf(0.0, float(creature.get("recovery_timer", 0.0)) - delta)
			if float(creature["recovery_timer"]) <= 0.0:
				creature["health"] = maxi(1, ceili(float(max_health) * 0.5))
				creature["state"] = "resting"
				creature["recovery_timer"] = 5.0
			wild_creatures[creature_id] = creature
			continue

		creature["think_timer"] = float(creature.get("think_timer", 0.0)) - delta
		creature["attack_timer"] = maxf(0.0, float(creature.get("attack_timer", 0.0)) - delta)
		creature["hunger"] = clampf(float(creature.get("hunger", 0.0)) + delta * 0.006, 0.0, 1.0)
		if float(creature["think_timer"]) <= 0.0:
			creature["think_timer"] = 0.48
			_decide_creature_behavior(creature_id, creature)
		var state := str(creature.get("state", "roaming"))
		if state == "feeding":
			creature["hunger"] = maxf(0.0, float(creature.get("hunger", 0.0)) - delta * 0.18)
			if float(creature["hunger"]) <= 0.12:
				creature["state"] = "resting"
				creature["rest_timer"] = 0.0
		elif state == "resting":
			creature["rest_timer"] = float(creature.get("rest_timer", 0.0)) + delta
			creature["rest_heal_timer"] = float(creature.get("rest_heal_timer", 0.0)) + delta
			if float(creature["rest_heal_timer"]) >= 3.0 and int(creature.get("health", 0)) < max_health:
				creature["health"] = mini(max_health, int(creature["health"]) + 1)
				creature["rest_heal_timer"] = 0.0
			if float(creature["rest_timer"]) >= 4.0:
				creature["rest_timer"] = 0.0
				creature["state"] = "seeking" if float(creature.get("hunger", 0.0)) >= 0.5 else "roaming"
				_creature_choose_roam_target(creature)
		else:
			var speed := float(creature.get("speed", 40.0))
			if state == "fleeing":
				speed *= 1.35
			creature["position"] = _move_creature_position(creature.get("position", Vector2.ZERO), creature.get("target_position", Vector2.ZERO), speed, delta)
			if str(creature.get("template", "")) == "stalker" and state == "hunting":
				var prey_id := str(creature.get("target_id", ""))
				if wild_creatures.has(prey_id):
					var prey: Dictionary = wild_creatures[prey_id]
					if Vector2(creature.get("position", Vector2.ZERO)).distance_to(Vector2(prey.get("position", Vector2.ZERO))) <= 24.0 and float(creature.get("attack_timer", 0.0)) <= 0.0:
						prey["health"] = maxi(0, int(prey.get("health", 1)) - int(creature.get("damage", 1)))
						creature["attack_timer"] = 1.15
						if int(prey["health"]) <= 0:
							prey["state"] = "exhausted"
							prey["recovery_timer"] = 18.0
							creature["hunger"] = 0.0
							creature["state"] = "roaming"
							if player.global_position.distance_to(Vector2(prey.get("position", Vector2.ZERO))) < TILE_SIZE * 6.0:
								status_message = "%s derrubou %s; ela vai se recuperar." % [str(creature.get("name", "Um predador")), str(prey.get("name", "uma presa"))]
						wild_creatures[prey_id] = prey
		wild_creatures[creature_id] = creature


func _advance_companion_recovery(delta: float) -> void:
	for companion_index in range(creature_catalog.size()):
		var companion: Dictionary = creature_catalog[companion_index]
		var health := int(companion.get("health", 0))
		var max_health := maxi(1, int(companion.get("max_health", 1)))
		if health < max_health:
			companion["recovery_timer"] = float(companion.get("recovery_timer", 0.0)) + delta
			if float(companion["recovery_timer"]) >= 3.0:
				companion["health"] = mini(max_health, health + 1)
				companion["recovery_timer"] = 0.0
		else:
			companion["recovery_timer"] = 0.0
		creature_catalog[companion_index] = companion


func _advance_village(delta: float) -> void:
	if villagers.is_empty():
		return
	var advanced_clock := world_clock + delta
	world_day_count += floori(advanced_clock / VILLAGE_DAY_LENGTH)
	world_clock = fposmod(advanced_clock, VILLAGE_DAY_LENGTH)
	var phase := _village_phase_for_clock(world_clock)
	for villager_id in villagers.keys():
		var villager: Dictionary = villagers[villager_id]
		if bool(villager.get("sheltering", false)):
			var shelter: Vector2 = villager.get("home_position", villager.get("position", Vector2.ZERO))
			var current_position: Vector2 = villager.get("position", shelter)
			villager["target_position"] = shelter
			villager["position"] = current_position.move_toward(shelter, 58.0 * delta)
			villager["routine_state"] = "sheltering"
			villagers[villager_id] = villager
			continue
		if str(villager.get("routine_phase", "")) != phase:
			villager["routine_phase"] = phase
			villager["target_position"] = _villager_phase_target(villager, phase)
			villager["routine_state"] = "walking"
		var position: Vector2 = villager.get("position", Vector2.ZERO)
		var target: Vector2 = villager.get("target_position", position)
		if position.distance_to(target) > 5.0:
			villager["position"] = _move_creature_position(position, target, 58.0, delta)
			villager["routine_state"] = "walking"
		else:
			match phase:
				"work":
					villager["routine_state"] = "working"
				"gathering":
					villager["routine_state"] = "socializing"
				_:
					villager["routine_state"] = "at_home"
		villagers[villager_id] = villager


func _village_raid_is_eligible() -> bool:
	return not boss_defeated and not dungeon_id.is_empty() and _village_raid_distance_tiles() <= VILLAGE_RAID_RADIUS_TILES


func _advance_village_raid(delta: float) -> void:
	if current_layer == "surface" and not village_discovered and player.global_position.distance_to(_cell_center(village_center)) <= TILE_SIZE * VILLAGE_BUILD_RADIUS_TILES:
		village_discovered = true
	var state := str(village_raid.get("state", "locked"))
	if state == "locked":
		if village_discovered and world_day_count >= 1 and _village_raid_is_eligible():
			_start_village_raid()
		return
	if state == "warning":
		var warning_timer := maxf(0.0, float(village_raid.get("warning_timer", 0.0)) - delta)
		village_raid["warning_timer"] = warning_timer
		if warning_timer <= 0.0:
			village_raid["state"] = "active"
			_spawn_village_raiders()
			status_message = "As criaturas da dungeon chegaram à vila; derrote-as antes que alcancem o centro."
		queue_redraw()
		return
	if state != "active":
		return
	_advance_village_tower(delta)
	var wall_count := mini(5, _city_building_count("wall"))
	var movement_factor := maxf(0.55, 1.0 - float(wall_count) * 0.09)
	for unit_id in raid_units.keys():
		if not raid_units.has(unit_id):
			continue
		var unit: Dictionary = raid_units[unit_id]
		var position: Vector2 = unit.get("position", _cell_center(dungeon_center))
		var destination := _cell_center(village_center)
		unit["position"] = position.move_toward(destination, VILLAGE_RAIDER_SPEED * movement_factor * delta)
		raid_units[unit_id] = unit
		if Vector2(unit["position"]).distance_to(destination) <= 22.0:
			_resolve_village_raid("reached_town")
			return
	if raid_units.is_empty():
		_resolve_village_raid("repelled")
	queue_redraw()


func _start_village_raid() -> void:
	var tower_count := _city_building_count("watchtower")
	village_raid["state"] = "warning"
	village_raid["warning_total"] = VILLAGE_RAID_WARNING_SECONDS + float(tower_count) * VILLAGE_RAID_TOWER_WARNING_BONUS
	village_raid["warning_timer"] = float(village_raid["warning_total"])
	raid_units.clear()
	raid_tower_timer = 1.0
	_set_village_sheltering(true)
	if raid_alarm_player != null and raid_alarm_player.stream != null:
		raid_alarm_player.play()
	status_message = "Alerta: rastros da dungeon %s apontam para a vila. Prepare a defesa." % dungeon_id
	queue_redraw()


func _spawn_village_raiders() -> void:
	for unit_index in range(2):
		var unit_id := "%s_raider_%d" % [str(village_raid.get("id", "raid")), unit_index]
		var offset := Vector2(-1.0 if unit_index == 0 else 1.0, 0.0) * TILE_SIZE
		raid_units[unit_id] = {
			"id": unit_id,
			"position": _cell_center(dungeon_center) + offset,
			"health": VILLAGE_RAIDER_HP,
			"max_health": VILLAGE_RAIDER_HP,
		}


func _advance_village_tower(delta: float) -> void:
	if _city_building_count("watchtower") == 0:
		return
	raid_tower_timer = maxf(0.0, raid_tower_timer - delta)
	if raid_tower_timer > 0.0:
		return
	raid_tower_timer = 4.0
	var nearest_id := ""
	var nearest_distance := TILE_SIZE * 8.0
	for unit_id in raid_units:
		var unit: Dictionary = raid_units[unit_id]
		var distance := Vector2(unit.get("position", Vector2.ZERO)).distance_to(_cell_center(village_center))
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_id = str(unit_id)
	if nearest_id.is_empty():
		return
	var target: Dictionary = raid_units[nearest_id]
	target["health"] = int(target.get("health", 1)) - 1
	if int(target["health"]) <= 0:
		raid_units.erase(nearest_id)
		if raid_units.is_empty():
			_resolve_village_raid("repelled")
	else:
		raid_units[nearest_id] = target


func _resolve_village_raid(result: String) -> void:
	if not ["active", "warning"].has(str(village_raid.get("state", ""))):
		return
	if result == "reached_town":
		var walls := mini(5, _city_building_count("wall"))
		var towers := _city_building_count("watchtower")
		var damage := maxi(5, 25 - walls * 3 - towers * 5)
		city_integrity = maxi(1, city_integrity - damage)
		village_reputation = clampi(village_reputation - 5, -100, 100)
		status_message = "A invasão chegou ao centro: vila -%d de integridade e -5 de reputação. Ela resistiu." % damage
	else:
		village_reputation = clampi(village_reputation + 5, -100, 100)
		status_message = "A invasão da dungeon foi repelida: +5 de reputação da vila."
	village_raid["state"] = result
	village_raid["warning_timer"] = 0.0
	raid_units.clear()
	_set_village_sheltering(false)
	queue_redraw()


func _set_village_sheltering(is_sheltering: bool) -> void:
	for villager_id in villagers.keys():
		var villager: Dictionary = villagers[villager_id]
		villager["sheltering"] = is_sheltering
		if is_sheltering:
			villager["routine_state"] = "sheltering"
		else:
			villager["routine_phase"] = ""
		villagers[villager_id] = villager


func _attack_nearest_raid_unit() -> bool:
	if str(village_raid.get("state", "locked")) != "active":
		return false
	var closest_id := ""
	var closest_distance := 54.0
	for unit_id in raid_units:
		var unit: Dictionary = raid_units[unit_id]
		var distance := player.global_position.distance_to(Vector2(unit.get("position", Vector2.ZERO)))
		if distance < closest_distance:
			closest_id = str(unit_id)
			closest_distance = distance
	if closest_id.is_empty():
		return false
	if creature_battle.get("active", false):
		status_message = "Encerre a batalha de criaturas antes de atacar os invasores."
		return true
	if attack_cooldown > 0.0:
		status_message = "O golpe ainda está se recuperando."
		return true
	var unit: Dictionary = raid_units[closest_id]
	var to_target: Vector2 = Vector2(unit.get("position", Vector2.ZERO)) - player.global_position
	if player.look_direction.normalized().dot(to_target.normalized()) < 0.35:
		status_message = "Vire-se para acertar o invasor."
		return true
	attack_cooldown = 0.42
	unit["health"] = maxi(0, int(unit.get("health", 1)) - 1 - melee_damage_bonus)
	if int(unit["health"]) <= 0:
		raid_units.erase(closest_id)
		if raid_units.is_empty():
			_resolve_village_raid("repelled")
		else:
			status_message = "Um invasor caiu; faltam %d." % raid_units.size()
	else:
		raid_units[closest_id] = unit
		status_message = "Invasor atingido (%d/%d HP)." % [int(unit["health"]), VILLAGE_RAIDER_HP]
	queue_redraw()
	return true


func _village_phase_for_clock(clock_value: float) -> String:
	var day_progress := fposmod(clock_value, VILLAGE_DAY_LENGTH) / VILLAGE_DAY_LENGTH
	if day_progress < 0.20 or day_progress >= 0.90:
		return "home"
	if day_progress < 0.75:
		return "work"
	return "gathering"


func _villager_phase_target(villager: Dictionary, phase: String) -> Vector2:
	match phase:
		"work":
			var job_cell: Vector2i = villager.get("job_building_cell", Vector2i(-1, -1))
			if _villager_job_matches_building(villager, job_cell) and _villager_meets_work_requirements(villager):
				var worker_target := _villager_job_target(villager, job_cell)
				if worker_target.x >= 0.0 and worker_target.y >= 0.0:
					return worker_target
			return villager.get("work_position", villager.get("home_position", Vector2.ZERO))
		"gathering":
			return villager.get("social_position", _cell_center(village_center))
		_:
			return villager.get("home_position", Vector2.ZERO)


func _nearest_villager(position: Vector2, max_distance: float) -> String:
	if current_layer != "surface":
		return ""
	var closest_id := ""
	var closest_distance := max_distance
	for villager_id in villagers:
		var villager: Dictionary = villagers[villager_id]
		var distance := position.distance_to(Vector2(villager.get("position", Vector2.ZERO)))
		if distance < closest_distance:
			closest_distance = distance
			closest_id = str(villager_id)
	return closest_id
