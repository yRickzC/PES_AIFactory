extends "res://scripts/game_module_02.gd"

func _find_wildlife_spawn(rng: RandomNumberGenerator, occupied: Array[Vector2i], template: String) -> Vector2i:
	var fallback_cell := Vector2i(-1, -1)
	var fallback_weight := -1.0
	for _attempt in range(160):
		var candidate := spawn_cell + Vector2i(rng.randi_range(-23, 23), rng.randi_range(-23, 23))
		if not _is_valid_wildlife_spawn(candidate, occupied):
			continue
		var habitat_weight := _wildlife_habitat_weight(template, candidate)
		if habitat_weight > fallback_weight:
			fallback_cell = candidate
			fallback_weight = habitat_weight
		if rng.randf() <= habitat_weight:
			return candidate
	for radius in range(10, 24):
		for y_offset in range(-radius, radius + 1):
			for x_offset in range(-radius, radius + 1):
				var candidate := spawn_cell + Vector2i(x_offset, y_offset)
				if not _is_valid_wildlife_spawn(candidate, occupied):
					continue
				var habitat_weight := _wildlife_habitat_weight(template, candidate)
				if habitat_weight > fallback_weight:
					fallback_cell = candidate
					fallback_weight = habitat_weight
	return fallback_cell


func _wildlife_habitat_weight(template: String, cell: Vector2i) -> float:
	var biome := str(biomes.get(cell, BIOME_FOREST))
	var weights: Dictionary = WILDLIFE_HABITAT_WEIGHTS.get(template, {})
	var weight := float(weights.get(biome, 0.0))
	if template == "skitter" and biome == BIOME_FOREST and _is_biome_border(cell):
		weight = maxf(weight, 0.82)
	return weight


func _is_biome_border(cell: Vector2i) -> bool:
	var biome := str(biomes.get(cell, BIOME_FOREST))
	for direction in DIRECTIONS:
		if str(biomes.get(cell + direction, biome)) != biome:
			return true
	return false


func _is_valid_wildlife_spawn(cell: Vector2i, occupied: Array[Vector2i]) -> bool:
	if cell.x < 3 or cell.y < 3 or cell.x >= WORLD_SIZE - 3 or cell.y >= WORLD_SIZE - 3:
		return false
	var distance_from_spawn := _cell_center(cell).distance_to(_cell_center(spawn_cell))
	if distance_from_spawn < TILE_SIZE * 10.0 or distance_from_spawn > TILE_SIZE * 24.0:
		return false
	if _cell_center(cell).distance_to(_cell_center(cave_entrance)) < TILE_SIZE * 7.0:
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_GRASS or resources.has(cell) or buildings.has(cell):
		return false
	if dungeon_floor_cells.has(cell) or dungeon_wall_cells.has(cell) or cave_carved_cells.has(cell):
		return false
	if village_buildings.has(cell) or city_buildings.has(cell) or village_paths.has(cell):
		return false
	if _cell_center(cell).distance_to(_cell_center(village_center)) < TILE_SIZE * 6.0:
		return false
	for existing_cell in occupied:
		if _cell_center(cell).distance_to(_cell_center(existing_cell)) < TILE_SIZE * 3.2:
			return false
	return true


func _make_creature(template: String, species_seed: int, spawn: Vector2i) -> Dictionary:
	var stats := _creature_template_stats(template, species_seed)
	var species_name := _generated_creature_name(species_seed)
	var creature_id := "wild_%d_%s_%d_%d" % [world_seed, template, spawn.x, spawn.y]
	return {
		"id": creature_id,
		"species_id": "%s_%d" % [template, species_seed],
		"species_seed": species_seed,
		"template": template,
		"name": species_name,
		"position": _cell_center(spawn),
		"target_position": _cell_center(spawn),
		"health": int(stats["max_health"]),
		"max_health": int(stats["max_health"]),
		"speed": float(stats["speed"]),
		"damage": int(stats["damage"]),
		"ability_name": str(stats["ability_name"]),
		"color_index": int(stats["color_index"]),
		"affinity": str(stats["affinity"]),
		"state": "roaming",
		"hunger": 0.25 + float(posmod(species_seed, 6)) * 0.1,
		"think_timer": float(posmod(species_seed, 5)) * 0.08,
		"attack_timer": float(posmod(species_seed, 7)) * 0.12,
		"recovery_timer": 0.0,
		"rest_timer": 0.0,
		"rest_heal_timer": 0.0,
		"decision_seed": species_seed,
		"decision_count": 0,
		"bond_xp": 0,
		"ability_unlocked": false,
		"evolution_stage": 0,
		"bond_charm_equipped": false,
	}


func _creature_template_stats(template: String, species_seed: int) -> Dictionary:
	var max_health := 6
	var speed := 46.0
	var ability_name := "Ritmo Selvagem"
	var affinity := "flora"
	match template:
		"grazer":
			max_health = 7 + posmod(species_seed, 2)
			speed = 42.0 + float(posmod(floori(float(species_seed) / 3.0), 9))
			ability_name = "Investida de Pasto"
			affinity = "flora"
		"skitter":
			max_health = 5 + posmod(species_seed, 2)
			speed = 55.0 + float(posmod(floori(float(species_seed) / 5.0), 12))
			ability_name = "Passo Veloz"
			affinity = "vento"
		"stalker":
			max_health = 6 + posmod(species_seed, 2)
			speed = 48.0 + float(posmod(floori(float(species_seed) / 7.0), 10))
			ability_name = "Bote Curto"
			affinity = "mineral"
	return {
		"max_health": max_health,
		"speed": speed,
		"damage": 1,
		"ability_name": ability_name,
		"affinity": affinity,
		"color_index": posmod(species_seed, 5),
	}


func _generated_creature_name(species_seed: int) -> String:
	var prefix := CREATURE_NAME_PREFIXES[posmod(species_seed, CREATURE_NAME_PREFIXES.size())]
	var middle_index := posmod(floori(float(species_seed) / 11.0), CREATURE_NAME_MIDDLES.size())
	var suffix_index := posmod(floori(float(species_seed) / 37.0), CREATURE_NAME_SUFFIXES.size())
	return (prefix + CREATURE_NAME_MIDDLES[middle_index] + CREATURE_NAME_SUFFIXES[suffix_index]).capitalize()


func _generate_village() -> void:
	village_buildings.clear()
	village_paths.clear()
	villagers.clear()
	village_layout_id = posmod(world_seed, 4)
	village_center = _find_village_center()
	village_id = "village_%d_%d_%d" % [world_seed, village_center.x, village_center.y]
	village_name = "Vila %s" % _generated_villager_name(world_seed + 9071)
	var home_offsets: Array[Vector2i] = [Vector2i(-2, -2), Vector2i(2, -2), Vector2i(-2, 2), Vector2i(2, 2)]
	var work_offsets: Array[Vector2i] = [Vector2i(-2, 0), Vector2i(0, -2), Vector2i(2, 0), Vector2i(0, 2)]
	for cell_y in range(-3, 4):
		for cell_x in range(-3, 4):
			var cell := village_center + Vector2i(cell_x, cell_y)
			terrain[cell] = TERRAIN_GRASS
			resources.erase(cell)
	for offset in range(-3, 4):
		village_paths[village_center + Vector2i(offset, 0)] = true
		village_paths[village_center + Vector2i(0, offset)] = true
	village_buildings[village_center] = {"kind": "meeting"}
	var requests: Dictionary = {
		"farmer": {"item": "wood", "quantity": 3},
		"blacksmith": {"item": "iron_plate", "quantity": 2},
		"trader": {"item": "copper_plate", "quantity": 2},
		"scout": {"item": "stone", "quantity": 3},
	}
	for npc_index in range(VILLAGE_NPC_ROLES.size()):
		var role := VILLAGE_NPC_ROLES[npc_index]
		var home_cell := village_center + _rotate_village_offset(home_offsets[npc_index], village_layout_id)
		var work_cell := village_center + _rotate_village_offset(work_offsets[npc_index], village_layout_id)
		var social_cell := village_center + _rotate_village_offset(VILLAGE_SOCIAL_OFFSETS[npc_index], village_layout_id)
		var villager_id := "%s_npc_%d" % [village_id, npc_index]
		var species_seed := world_seed * 73 + (npc_index + 1) * 2017
		var species := _generated_intelligent_species(species_seed)
		var request: Dictionary = requests[role]
		var home_position := _cell_center(home_cell)
		var work_position := _cell_center(work_cell)
		village_buildings[home_cell] = {"kind": "home", "npc_id": villager_id}
		village_buildings[work_cell] = {"kind": role, "npc_id": villager_id}
		villagers[villager_id] = {
			"id": villager_id,
			"name": _generated_villager_name(species_seed),
			"species_id": species["species_id"],
			"species_seed": species["species_seed"],
			"species_name": species["species_name"],
			"species_palette": species["species_palette"],
			"species_color": species["species_color"],
			"species_form": species["species_form"],
			"role": role,
			"home_position": home_position,
			"work_position": work_position,
			"social_position": _cell_center(social_cell),
			"position": home_position,
			"target_position": home_position,
			"routine_phase": "home",
			"routine_state": "at_home",
			"relationship": 0,
			"request_state": "available",
			"request_item": str(request["item"]),
			"request_quantity": int(request["quantity"]),
			"threatened": false,
			"job_building_cell": Vector2i(-1, -1),
		}
		if role == "blacksmith":
			blacksmith_id = villager_id


func _find_village_center() -> Vector2i:
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed * 6151 + 3049
	if rng.seed == 0:
		rng.seed = 1
	for _attempt in range(256):
		var candidate := spawn_cell + Vector2i(rng.randi_range(-25, 25), rng.randi_range(-25, 25))
		if _is_valid_village_site(candidate):
			return candidate
	for y in range(8, WORLD_SIZE - 8, 2):
		for x in range(8, WORLD_SIZE - 8, 2):
			var candidate := Vector2i(x, y)
			if _is_valid_village_site(candidate):
				return candidate
	return spawn_cell + Vector2i(16, 0)


func _is_valid_village_site(center: Vector2i) -> bool:
	if center.x < 5 or center.y < 5 or center.x >= WORLD_SIZE - 5 or center.y >= WORLD_SIZE - 5:
		return false
	var world_position := _cell_center(center)
	if world_position.distance_to(_cell_center(spawn_cell)) < TILE_SIZE * 13.0:
		return false
	if world_position.distance_to(_cell_center(cave_entrance)) < TILE_SIZE * 9.0:
		return false
	for cell_y in range(-3, 4):
		for cell_x in range(-3, 4):
			var cell := center + Vector2i(cell_x, cell_y)
			if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA:
				return false
			if resources.has(cell) and ORE_KINDS.has(str(resources[cell].get("kind", ""))):
				return false
	for creature_id in wild_creatures:
		var creature: Dictionary = wild_creatures[creature_id]
		if world_position.distance_to(Vector2(creature.get("position", Vector2.ZERO))) < TILE_SIZE * 5.0:
			return false
	return true


func _rotate_village_offset(offset: Vector2i, rotations: int) -> Vector2i:
	var rotated := offset
	for _turn in range(rotations):
		rotated = Vector2i(-rotated.y, rotated.x)
	return rotated


func _generated_villager_name(name_seed: int) -> String:
	var first := VILLAGER_NAME_PREFIXES[posmod(name_seed, VILLAGER_NAME_PREFIXES.size())]
	var second_index := posmod(floori(float(name_seed) / 13.0), VILLAGER_NAME_SUFFIXES.size())
	return "%s %s" % [first, VILLAGER_NAME_SUFFIXES[second_index].capitalize()]


func _generated_intelligent_species(species_seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = species_seed if species_seed != 0 else 1
	var first := INTELLIGENT_SPECIES_PREFIXES[rng.randi_range(0, INTELLIGENT_SPECIES_PREFIXES.size() - 1)]
	var middle := INTELLIGENT_SPECIES_MIDDLES[rng.randi_range(0, INTELLIGENT_SPECIES_MIDDLES.size() - 1)]
	var last := INTELLIGENT_SPECIES_SUFFIXES[rng.randi_range(0, INTELLIGENT_SPECIES_SUFFIXES.size() - 1)]
	var palette_index := rng.randi_range(0, INTELLIGENT_SPECIES_PALETTES.size() - 1)
	var form_index := rng.randi_range(0, INTELLIGENT_SPECIES_FORMS.size() - 1)
	return {
		"species_id": "intelligent_%d" % species_seed,
		"species_seed": species_seed,
		"species_name": "%s%s%s" % [first.capitalize(), middle, last],
		"species_palette": palette_index,
		"species_color": INTELLIGENT_SPECIES_PALETTES[palette_index],
		"species_form": INTELLIGENT_SPECIES_FORMS[form_index],
	}


func is_walkable(world_position: Vector2) -> bool:
	var cell := _world_to_cell(world_position)
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		return false
	if current_layer == "surface":
		var terrain_kind := int(terrain.get(cell, TERRAIN_WATER))
		if terrain_kind == TERRAIN_WATER or (terrain_kind == TERRAIN_LAVA and not lava_foundations.has(cell)):
			return false
		var resource: Dictionary = resources.get(cell, {})
		return str(resource.get("kind", "")) != "wood" or int(resource.get("remaining", 0)) <= 0
	if _is_cave_wall(cell):
		return false
	if not boss_defeated and world_position.distance_to(boss_position) < TILE_SIZE * 0.55:
		return false
	return true


func _is_cave_wall(cell: Vector2i) -> bool:
	if cell.x < 1 or cell.y < 1 or cell.x >= WORLD_SIZE - 1 or cell.y >= WORLD_SIZE - 1:
		return true
	if cell == dungeon_gate_cell:
		return not boss_defeated
	if dungeon_wall_cells.has(cell):
		return true
	if dungeon_floor_cells.has(cell) or cave_carved_cells.has(cell):
		return false
	if abs(cell.x - spawn_cell.x) <= 4 and abs(cell.y - spawn_cell.y) <= 4:
		return false
	if cell.y == spawn_cell.y and cell.x >= spawn_cell.x - 2 and cell.x <= spawn_cell.x + 8:
		return false
	if resources.has(cell) and ORE_KINDS.has(str(resources[cell].get("kind", ""))):
		return false
	return cave_noise.get_noise_2d(float(cell.x), float(cell.y)) > 0.24


func _tile_color(cell: Vector2i) -> Color:
	if current_layer == "surface":
		if village_paths.has(cell):
			return Color("9b805e") if (cell.x + cell.y) % 2 == 0 else Color("8c7355")
		var biome := str(biomes.get(cell, BIOME_FOREST))
		match int(terrain.get(cell, TERRAIN_WATER)):
			TERRAIN_GRASS:
				match biome:
					BIOME_FROZEN:
						return Color("c5d7d8") if (cell.x + cell.y) % 2 == 0 else Color("b7cbce")
					BIOME_DESERT:
						return Color("9a8351") if (cell.x + cell.y) % 2 == 0 else Color("90784b")
					BIOME_HIGHLANDS:
						return Color("6f8061") if (cell.x + cell.y) % 2 == 0 else Color("68785b")
					BIOME_VOLCANIC:
						return Color("54534a") if (cell.x + cell.y) % 2 == 0 else Color("4e4d45")
					_:
						return Color("527c52") if (cell.x + cell.y) % 2 == 0 else Color("4d754d")
			TERRAIN_ROCK:
				match biome:
					BIOME_FROZEN:
						return Color("768c96") if (cell.x + cell.y) % 2 == 0 else Color("6c828d")
					BIOME_DESERT:
						return Color("9c8b70") if (cell.x + cell.y) % 2 == 0 else Color("8f8067")
					BIOME_HIGHLANDS:
						return Color("687480") if (cell.x + cell.y) % 2 == 0 else Color("626d79")
					BIOME_VOLCANIC:
						return Color("615249") if (cell.x + cell.y) % 2 == 0 else Color("584a42")
					_:
						return Color("777e79") if (cell.x + cell.y) % 2 == 0 else Color("707873")
			TERRAIN_LAVA:
				return Color("d45c32") if (cell.x + cell.y) % 2 == 0 else Color("bd492d")
			_:
				return Color("315e79") if (cell.x + cell.y) % 2 == 0 else Color("2d5872")
	if cell == dungeon_gate_cell:
		return Color("343b3c") if boss_defeated else Color("704b3d")
	if dungeon_wall_cells.has(cell):
		return Color("34343a") if (cell.x + cell.y) % 2 == 0 else Color("302f35")
	if dungeon_floor_cells.has(cell):
		return Color("665b50") if (cell.x + cell.y) % 2 == 0 else Color("5d544b")
	if cave_carved_cells.has(cell):
		return Color("55504b") if (cell.x + cell.y) % 2 == 0 else Color("4f4a46")
	if _is_cave_wall(cell):
		return Color("252b32") if (cell.x + cell.y) % 2 == 0 else Color("20262d")
	return Color("504d4b") if (cell.x + cell.y) % 2 == 0 else Color("494745")


func _draw_lava_foundation(tile_rect: Rect2) -> void:
	var plate := Rect2(tile_rect.position + Vector2(2.0, 2.0), tile_rect.size - Vector2(4.0, 4.0))
	draw_rect(plate, Color("59666a"))
	for offset in [-9.0, 0.0, 9.0]:
		draw_line(Vector2(tile_rect.position.x + 5.0, tile_rect.position.y + tile_rect.size.y * 0.5 + offset), Vector2(tile_rect.position.x + tile_rect.size.x - 5.0, tile_rect.position.y + tile_rect.size.y * 0.5 + offset), Color("91a0a1"), 1.0)
	for bolt in [Vector2(5.0, 5.0), Vector2(tile_rect.size.x - 5.0, 5.0), Vector2(5.0, tile_rect.size.y - 5.0), tile_rect.size - Vector2(5.0, 5.0)]:
		draw_circle(tile_rect.position + bolt, 1.5, Color("d5c995"))
