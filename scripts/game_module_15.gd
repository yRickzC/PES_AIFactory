extends "res://scripts/game_module_14.gd"

func _deserialize_companion(row: Dictionary) -> Dictionary:
	var template := str(row.get("template", ""))
	if not ["grazer", "skitter", "stalker"].has(template):
		return {}
	var species_seed := int(row.get("species_seed", 1))
	var stats := _creature_template_stats(template, species_seed)
	var creature_id := str(row.get("id", ""))
	if creature_id.is_empty():
		return {}
	var bond_xp := maxi(0, int(row.get("bond_xp", 0)))
	var has_saved_evolution := row.has("evolution_stage")
	var evolution_stage := clampi(int(row.get("evolution_stage", 0)), 0, 1)
	if bond_xp >= CREATURE_EVOLUTION_THRESHOLD:
		evolution_stage = 1
	var expected_max_health := int(stats["max_health"]) + CREATURE_EVOLUTION_HEALTH_BONUS * evolution_stage
	var max_health := maxi(expected_max_health, int(row.get("max_health", expected_max_health)))
	var saved_health := int(row.get("health", max_health))
	if not has_saved_evolution and bond_xp >= CREATURE_EVOLUTION_THRESHOLD:
		saved_health += CREATURE_EVOLUTION_HEALTH_BONUS
	return {
		"id": creature_id,
		"species_id": str(row.get("species_id", "%s_%d" % [template, species_seed])),
		"species_seed": species_seed,
		"template": template,
		"name": str(row.get("name", _generated_creature_name(species_seed))),
		"health": clampi(saved_health, 0, max_health),
		"max_health": max_health,
		"speed": maxf(10.0, float(row.get("speed", stats["speed"]))),
		"damage": clampi(int(row.get("damage", stats["damage"])), 1, 3),
		"ability_name": str(row.get("ability_name", stats["ability_name"])),
		"affinity": str(stats["affinity"]),
		"color_index": posmod(int(row.get("color_index", stats["color_index"])), 5),
		"habitat_biome": str(row.get("habitat_biome", "")),
		"origin_body_id": str(row.get("origin_body_id", "home_world")),
		"bond_xp": bond_xp,
		"evolution_stage": evolution_stage,
		"bond_charm_equipped": bool(row.get("bond_charm_equipped", false)),
		"recovery_timer": maxf(0.0, float(row.get("recovery_timer", 0.0))),
		"ability_unlocked": bool(row.get("ability_unlocked", bond_xp >= CREATURE_BOND_SKILL_THRESHOLD)),
	}


func _serialize_creature_battle() -> Dictionary:
	if not creature_battle.get("active", false):
		return {}
	var row := creature_battle.duplicate(true)
	row["companion_position"] = _vector_to_array(creature_battle.get("companion_position", Vector2.ZERO))
	row["wild_position"] = _vector_to_array(creature_battle.get("wild_position", Vector2.ZERO))
	return row


func _deserialize_creature_battle(value: Variant) -> Dictionary:
	if not value is Dictionary or not bool(value.get("active", false)):
		return {}
	var row: Dictionary = value
	return {
		"active": true,
		"companion_id": str(row.get("companion_id", "")),
		"wild_id": str(row.get("wild_id", "")),
		"companion_position": _array_to_vector(row.get("companion_position", []), player.global_position),
		"wild_position": _array_to_vector(row.get("wild_position", []), player.global_position),
		"companion_hp": maxi(0, int(row.get("companion_hp", 1))),
		"wild_hp": maxi(0, int(row.get("wild_hp", 1))),
		"companion_attack_timer": maxf(0.0, float(row.get("companion_attack_timer", 0.0))),
		"wild_attack_timer": maxf(0.0, float(row.get("wild_attack_timer", 0.0))),
		"companion_ability_timer": maxf(0.0, float(row.get("companion_ability_timer", 0.0))),
		"wild_ability_timer": maxf(0.0, float(row.get("wild_ability_timer", 0.0))),
		"tonic_cooldown": clampf(float(row.get("tonic_cooldown", 0.0)), 0.0, CREATURE_TONIC_COOLDOWN),
		"elapsed": maxf(0.0, float(row.get("elapsed", 0.0))),
	}


func _vector_to_array(value: Variant) -> Array[float]:
	var vector: Vector2 = value if value is Vector2 else Vector2.ZERO
	return [vector.x, vector.y]


func _array_to_vector(value: Variant, fallback: Vector2) -> Vector2:
	if value is Array and value.size() >= 2:
		return Vector2(float(value[0]), float(value[1]))
	return fallback


func _serialize_villager(villager: Dictionary) -> Dictionary:
	var job_cell: Vector2i = villager.get("job_building_cell", Vector2i(-1, -1))
	return {
		"id": str(villager.get("id", "")),
		"name": str(villager.get("name", "")),
		"species_id": str(villager.get("species_id", "")),
		"species_seed": int(villager.get("species_seed", 0)),
		"species_name": str(villager.get("species_name", "")),
		"species_palette": clampi(int(villager.get("species_palette", 0)), 0, INTELLIGENT_SPECIES_PALETTES.size() - 1),
		"species_form": str(villager.get("species_form", "long_ears")),
		"role": str(villager.get("role", "farmer")),
		"home_position": _vector_to_array(villager.get("home_position", Vector2.ZERO)),
		"work_position": _vector_to_array(villager.get("work_position", Vector2.ZERO)),
		"social_position": _vector_to_array(villager.get("social_position", Vector2.ZERO)),
		"position": _vector_to_array(villager.get("position", Vector2.ZERO)),
		"target_position": _vector_to_array(villager.get("target_position", Vector2.ZERO)),
		"routine_phase": str(villager.get("routine_phase", "home")),
		"routine_state": str(villager.get("routine_state", "at_home")),
		"sheltering": bool(villager.get("sheltering", false)),
		"relationship": int(villager.get("relationship", 0)),
		"request_state": str(villager.get("request_state", "available")),
		"request_item": str(villager.get("request_item", "")),
		"request_quantity": int(villager.get("request_quantity", 1)),
		"threatened": bool(villager.get("threatened", false)),
		"hostile": bool(villager.get("hostile", false)),
		"coerced": bool(villager.get("coerced", false)),
		"coercion_strain": clampi(int(villager.get("coercion_strain", 0)), 0, 2),
		"coercion_escaped": bool(villager.get("coercion_escaped", false)),
		"city_resident": bool(villager.get("city_resident", false)),
		"job_building_cell": [job_cell.x, job_cell.y] if job_cell.x >= 0 and job_cell.y >= 0 else [],
	}


func _deserialize_villager(row: Dictionary, generated: Dictionary, saved_version: int = 28) -> Dictionary:
	var villager := generated.duplicate(true)
	villager["name"] = str(row.get("name", generated.get("name", "Morador")))
	if saved_version >= 28:
		var species_seed := int(row.get("species_seed", generated.get("species_seed", 1)))
		var species := _generated_intelligent_species(species_seed)
		var palette_index := clampi(int(row.get("species_palette", species.get("species_palette", 0))), 0, INTELLIGENT_SPECIES_PALETTES.size() - 1)
		var species_form := str(row.get("species_form", species.get("species_form", "long_ears")))
		if not INTELLIGENT_SPECIES_FORMS.has(species_form):
			species_form = str(species.get("species_form", "long_ears"))
		species["species_id"] = str(row.get("species_id", species.get("species_id", "")))
		if str(species["species_id"]).is_empty():
			species["species_id"] = str(species.get("species_id", ""))
		species["species_name"] = str(row.get("species_name", species.get("species_name", "Espécie desconhecida")))
		if str(species["species_name"]).is_empty():
			species["species_name"] = str(species.get("species_name", "Espécie desconhecida"))
		species["species_seed"] = species_seed
		species["species_palette"] = palette_index
		species["species_color"] = INTELLIGENT_SPECIES_PALETTES[palette_index]
		species["species_form"] = species_form
		villager.merge(species, true)
	villager["home_position"] = _array_to_vector(row.get("home_position", []), generated.get("home_position", Vector2.ZERO))
	villager["work_position"] = _array_to_vector(row.get("work_position", []), generated.get("work_position", Vector2.ZERO))
	villager["social_position"] = _array_to_vector(row.get("social_position", []), generated.get("social_position", Vector2.ZERO))
	villager["position"] = _array_to_vector(row.get("position", []), generated.get("position", Vector2.ZERO))
	villager["target_position"] = _array_to_vector(row.get("target_position", []), generated.get("target_position", Vector2.ZERO))
	var phase := str(row.get("routine_phase", "home"))
	if not ["home", "work", "gathering"].has(phase):
		phase = "home"
	villager["routine_phase"] = phase
	var routine_state := str(row.get("routine_state", "at_home"))
	if not ["walking", "working", "socializing", "at_home", "sheltering", "fleeing"].has(routine_state):
		routine_state = "at_home"
	villager["routine_state"] = routine_state
	villager["sheltering"] = bool(row.get("sheltering", false))
	villager["relationship"] = clampi(int(row.get("relationship", 0)), -100, 100)
	var request_state := str(row.get("request_state", "available"))
	if not ["available", "accepted", "complete", "abandoned"].has(request_state):
		request_state = "available"
	villager["request_state"] = request_state
	var request_item := str(row.get("request_item", generated.get("request_item", "wood")))
	if not ["wood", "stone", "iron_plate", "copper_plate"].has(request_item):
		request_item = str(generated.get("request_item", "wood"))
	villager["request_item"] = request_item
	villager["request_quantity"] = clampi(int(row.get("request_quantity", generated.get("request_quantity", 1))), 1, 10)
	villager["threatened"] = bool(row.get("threatened", false))
	villager["hostile"] = bool(row.get("hostile", int(villager["relationship"]) <= -20))
	villager["coerced"] = bool(row.get("coerced", false)) if saved_version >= 54 else false
	villager["coercion_strain"] = clampi(int(row.get("coercion_strain", 0)), 0, 2) if saved_version >= 54 else 0
	villager["coercion_escaped"] = bool(row.get("coercion_escaped", false)) if saved_version >= 54 else false
	villager["city_resident"] = bool(row.get("city_resident", generated.get("city_resident", false)))
	var job_cell := Vector2i(-1, -1)
	var saved_job_cell: Variant = row.get("job_building_cell", [])
	if saved_job_cell is Array and saved_job_cell.size() >= 2:
		var candidate_cell := Vector2i(int(saved_job_cell[0]), int(saved_job_cell[1]))
		if candidate_cell.x >= 0 and candidate_cell.y >= 0 and candidate_cell.x < WORLD_SIZE and candidate_cell.y < WORLD_SIZE:
			job_cell = candidate_cell
	villager["job_building_cell"] = job_cell
	return villager


func _serialize_raid_unit(unit: Dictionary) -> Dictionary:
	return {
		"id": str(unit.get("id", "")),
		"position": _vector_to_array(unit.get("position", Vector2.ZERO)),
		"health": int(unit.get("health", 0)),
		"max_health": int(unit.get("max_health", VILLAGE_RAIDER_HP)),
	}


func _deserialize_raid_unit(row: Dictionary) -> Dictionary:
	var unit_id := str(row.get("id", ""))
	if unit_id.is_empty():
		return {}
	return {
		"id": unit_id,
		"position": _array_to_vector(row.get("position", []), _cell_center(dungeon_center)),
		"health": clampi(int(row.get("health", VILLAGE_RAIDER_HP)), 0, VILLAGE_RAIDER_HP),
		"max_health": VILLAGE_RAIDER_HP,
	}


func _deserialize_village_raid(value: Variant, generated: Dictionary) -> Dictionary:
	if not value is Dictionary:
		return generated.duplicate(true)
	var row: Dictionary = value
	var raid := generated.duplicate(true)
	var state := str(row.get("state", "locked"))
	if not ["locked", "warning", "active", "repelled", "reached_town"].has(state):
		state = "locked"
	raid["id"] = str(row.get("id", generated.get("id", "")))
	raid["source_dungeon_id"] = str(row.get("source_dungeon_id", generated.get("source_dungeon_id", dungeon_id)))
	raid["state"] = state
	var fallback_target := Vector2i(int(generated.get("target_x", village_center.x)), int(generated.get("target_y", village_center.y)))
	var target := Vector2i(int(row.get("target_x", fallback_target.x)), int(row.get("target_y", fallback_target.y)))
	if target.x < 0 or target.y < 0 or target.x >= WORLD_SIZE or target.y >= WORLD_SIZE:
		target = fallback_target
	raid["target_x"] = target.x
	raid["target_y"] = target.y
	raid["warning_total"] = clampf(float(row.get("warning_total", VILLAGE_RAID_WARNING_SECONDS)), 0.0, VILLAGE_RAID_WARNING_SECONDS + VILLAGE_RAID_TOWER_WARNING_BONUS)
	raid["warning_timer"] = clampf(float(row.get("warning_timer", 0.0)), 0.0, float(raid["warning_total"]))
	return raid


func _serialize_rail_train() -> Dictionary:
	if not bool(rail_train.get("exists", false)):
		return {"exists": false}
	var route_rows: Array = []
	for cell_variant in rail_train.get("route", []):
		var cell: Vector2i = cell_variant
		route_rows.append([cell.x, cell.y])
	var station_a: Vector2i = rail_train.get("station_a", Vector2i(-1, -1))
	var station_b: Vector2i = rail_train.get("station_b", Vector2i(-1, -1))
	var cargo: Array = []
	for item_variant in rail_train.get("cargo", []):
		var item := str(item_variant)
		if STORAGE_ITEM_KINDS.has(item) and cargo.size() < RAIL_TRAIN_CAPACITY:
			cargo.append(item)
	return {
		"exists": true,
		"route": route_rows,
		"station_a": [station_a.x, station_a.y],
		"station_b": [station_b.x, station_b.y],
		"axis_direction": posmod(int(rail_train.get("axis_direction", 0)), DIRECTIONS.size()),
		"track_index": int(rail_train.get("track_index", 0)),
		"target_index": int(rail_train.get("target_index", 0)),
		"phase": str(rail_train.get("phase", "")),
		"travel_direction": int(rail_train.get("travel_direction", 0)),
		"travel_progress": clampf(float(rail_train.get("travel_progress", 0.0)), 0.0, 0.999),
		"timer": clampf(float(rail_train.get("timer", 0.0)), 0.0, RAIL_TRAIN_TRANSFER_SECONDS - 0.001),
		"cargo": cargo,
		"fuel": clampi(int(rail_train.get("fuel", 0)), 0, RAIL_TRAIN_FUEL_CAPACITY),
	}


func _array_to_cell(value: Variant, fallback: Vector2i) -> Vector2i:
	if value is Array and value.size() >= 2:
		return Vector2i(int(value[0]), int(value[1]))
	return fallback


func _deserialize_rail_train(value: Variant) -> Dictionary:
	if not value is Dictionary or not bool(value.get("exists", false)):
		return _default_rail_train_state()
	var row: Dictionary = value
	var cargo: Array = []
	var saved_cargo: Variant = row.get("cargo", [])
	if saved_cargo is Array:
		for item_variant in saved_cargo:
			var item := str(item_variant)
			if STORAGE_ITEM_KINDS.has(item) and cargo.size() < RAIL_TRAIN_CAPACITY:
				cargo.append(item)
	var saved_route: Array = []
	var route_data: Variant = row.get("route", [])
	if route_data is Array:
		for cell_variant in route_data:
			var cell := _array_to_cell(cell_variant, Vector2i(-1, -1))
			if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
				saved_route.clear()
				break
			saved_route.append(cell)
	var track_index := clampi(int(row.get("track_index", 0)), 0, maxi(0, saved_route.size() - 1))
	var axis_direction := posmod(int(row.get("axis_direction", 0)), DIRECTIONS.size())
	var restored_route := _build_rail_route(saved_route[track_index], axis_direction) if saved_route.size() >= 2 else {}
	var station_a := _array_to_cell(row.get("station_a", []), Vector2i(-1, -1))
	var station_b := _array_to_cell(row.get("station_b", []), Vector2i(-1, -1))
	var route_matches: bool = bool(restored_route.get("valid", false)) and (restored_route.get("route", []) as Array) == saved_route and restored_route.get("station_a", Vector2i(-1, -1)) == station_a and restored_route.get("station_b", Vector2i(-1, -1)) == station_b
	var phase := str(row.get("phase", ""))
	if not route_matches or not ["approach", "loading", "moving", "unloading", "waiting_fuel"].has(phase):
		for item in cargo:
			inventory[item] = int(inventory.get(item, 0)) + 1
		return _default_rail_train_state()
	var target_index := clampi(int(row.get("target_index", 0)), 0, saved_route.size() - 1)
	var travel_direction := -1 if int(row.get("travel_direction", 1)) < 0 else 1
	return {
		"exists": true,
		"route": saved_route,
		"station_a": station_a,
		"station_b": station_b,
		"axis_direction": axis_direction,
		"track_index": track_index,
		"target_index": target_index,
		"phase": phase,
		"travel_direction": travel_direction,
		"travel_progress": clampf(float(row.get("travel_progress", 0.0)), 0.0, 0.999),
		"timer": clampf(float(row.get("timer", 0.0)), 0.0, RAIL_TRAIN_TRANSFER_SECONDS - 0.001),
		"cargo": cargo,
		"fuel": clampi(int(row.get("fuel", 0)), 0, RAIL_TRAIN_FUEL_CAPACITY),
	}


func _serialize_vehicle_state() -> Dictionary:
	var vehicle_position: Vector2 = player.global_position if _vehicle_is_mounted() else vehicle_state.get("position", _cell_center(spawn_cell))
	return {
		"exists": bool(vehicle_state.get("exists", false)),
		"position": _vector_to_array(vehicle_position),
		"fuel": clampi(int(vehicle_state.get("fuel", 0)), 0, VEHICLE_FUEL_CAPACITY),
		"fuel_timer": clampf(float(vehicle_state.get("fuel_timer", 0.0)), 0.0, VEHICLE_FUEL_SECONDS - 0.001),
		"mounted": _vehicle_is_mounted(),
	}


func _deserialize_vehicle_state(value: Variant) -> Dictionary:
	if not value is Dictionary or not bool(value.get("exists", false)):
		return _default_vehicle_state()
	var row: Dictionary = value
	var fallback_position: Vector2 = _cell_center(spawn_cell)
	var vehicle_position := _array_to_vector(row.get("position", []), fallback_position)
	vehicle_position.x = clampf(vehicle_position.x, TILE_SIZE, float(WORLD_SIZE - 1) * TILE_SIZE)
	vehicle_position.y = clampf(vehicle_position.y, TILE_SIZE, float(WORLD_SIZE - 1) * TILE_SIZE)
	var fuel := clampi(int(row.get("fuel", 0)), 0, VEHICLE_FUEL_CAPACITY)
	return {
		"exists": true,
		"position": vehicle_position,
		"fuel": fuel,
		"fuel_timer": clampf(float(row.get("fuel_timer", 0.0)), 0.0, VEHICLE_FUEL_SECONDS - 0.001) if fuel > 0 else 0.0,
		"mounted": bool(row.get("mounted", false)) and fuel > 0,
	}
