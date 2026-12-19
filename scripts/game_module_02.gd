extends "res://scripts/game_module_01.gd"

func _rebuild_cave_resource_pillars() -> void:
	cave_resource_pillars.clear()
	for cell_variant in resources.keys():
		var cell: Vector2i = cell_variant
		var deposit: Dictionary = resources[cell]
		var kind := str(deposit.get("kind", ""))
		if not ORE_KINDS.has(kind):
			continue
		var deposit_id := str(deposit.get("deposit_id", ""))
		if deposit_id.is_empty():
			deposit_id = "%s_%d_%d" % [kind, cell.x, cell.y]
			deposit["deposit_id"] = deposit_id
			resources[cell] = deposit
		cave_resource_pillars[cell] = {"deposit_id": deposit_id, "surface_cell": cell}


func _generate_silicon_deposits() -> void:
	var silicon_noise := FastNoiseLite.new()
	silicon_noise.seed = world_seed + 337
	silicon_noise.frequency = 0.085
	silicon_noise.fractal_octaves = 2
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed + 601
	if rng.seed == 0:
		rng.seed = 1
	var deposit_count := 0
	for y in range(WORLD_SIZE):
		for x in range(WORLD_SIZE):
			var cell := Vector2i(x, y)
			if not _is_valid_silicon_spawn(cell) or silicon_noise.get_noise_2d(float(x), float(y)) < 0.52:
				continue
			var biome := str(biomes.get(cell, BIOME_FOREST))
			if rng.randf() >= 0.08 * _resource_spawn_multiplier(biome, "silicon_ore"):
				continue
			_set_resource(cell, "silicon_ore", rng.randi_range(12, 24))
			terrain[cell] = TERRAIN_ROCK
			deposit_count += 1
	if deposit_count > 0:
		return
	for radius in range(12, 36):
		for offset_y in range(-radius, radius + 1):
			for offset_x in range(-radius, radius + 1):
				if absi(offset_x) != radius and absi(offset_y) != radius:
					continue
				var cell := spawn_cell + Vector2i(offset_x, offset_y)
				if not _is_valid_silicon_spawn(cell):
					continue
				_set_resource(cell, "silicon_ore", 18)
				terrain[cell] = TERRAIN_ROCK
				return


func _is_valid_silicon_spawn(cell: Vector2i) -> bool:
	if cell.x < 5 or cell.y < 5 or cell.x >= WORLD_SIZE - 5 or cell.y >= WORLD_SIZE - 5:
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or resources.has(cell) or buildings.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
		return false
	var world_position := _cell_center(cell)
	if world_position.distance_to(_cell_center(spawn_cell)) < TILE_SIZE * 12.0:
		return false
	if world_position.distance_to(_cell_center(village_center)) < TILE_SIZE * 9.0:
		return false
	if world_position.distance_to(_cell_center(dungeon_center)) < TILE_SIZE * 7.0:
		return false
	for creature_variant in wild_creatures.values():
		if world_position.distance_to(Vector2(creature_variant.get("position", Vector2.ZERO))) < TILE_SIZE * 1.5:
			return false
	return true


func _generate_aluminum_deposits() -> void:
	var aluminum_noise := FastNoiseLite.new()
	aluminum_noise.seed = world_seed + 419
	aluminum_noise.frequency = 0.09
	aluminum_noise.fractal_octaves = 2
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed + 809
	if rng.seed == 0:
		rng.seed = 1
	var deposit_count := 0
	for y in range(WORLD_SIZE):
		for x in range(WORLD_SIZE):
			var cell := Vector2i(x, y)
			if not _is_valid_aluminum_spawn(cell) or aluminum_noise.get_noise_2d(float(x), float(y)) < 0.50:
				continue
			var biome := str(biomes.get(cell, BIOME_FOREST))
			if rng.randf() >= 0.085 * _resource_spawn_multiplier(biome, "aluminum_ore"):
				continue
			_set_resource(cell, "aluminum_ore", rng.randi_range(12, 24))
			terrain[cell] = TERRAIN_ROCK
			deposit_count += 1
	if deposit_count > 0:
		return
	for radius in range(12, 36):
		for offset_y in range(-radius, radius + 1):
			for offset_x in range(-radius, radius + 1):
				if absi(offset_x) != radius and absi(offset_y) != radius:
					continue
				var cell := spawn_cell + Vector2i(offset_x, offset_y)
				if not _is_valid_aluminum_spawn(cell):
					continue
				_set_resource(cell, "aluminum_ore", 18)
				terrain[cell] = TERRAIN_ROCK
				return


func _is_valid_aluminum_spawn(cell: Vector2i) -> bool:
	if cell.x < 5 or cell.y < 5 or cell.x >= WORLD_SIZE - 5 or cell.y >= WORLD_SIZE - 5:
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or resources.has(cell) or buildings.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
		return false
	var world_position := _cell_center(cell)
	if world_position.distance_to(_cell_center(spawn_cell)) < TILE_SIZE * 12.0:
		return false
	if world_position.distance_to(_cell_center(village_center)) < TILE_SIZE * 9.0:
		return false
	if world_position.distance_to(_cell_center(dungeon_center)) < TILE_SIZE * 7.0:
		return false
	for creature_variant in wild_creatures.values():
		if world_position.distance_to(Vector2(creature_variant.get("position", Vector2.ZERO))) < TILE_SIZE * 1.5:
			return false
	return true


func _generate_periodic_element_deposits() -> void:
	var available_cells: Array[Vector2i] = []
	for y in range(5, WORLD_SIZE - 5):
		for x in range(5, WORLD_SIZE - 5):
			var cell := Vector2i(x, y)
			if _is_valid_periodic_element_spawn(cell):
				available_cells.append(cell)
	for element in periodic_elements:
		var item_id := str(element.get("item_id", ""))
		if item_id.is_empty() or LEGACY_ORE_KINDS.has(item_id):
			continue
		var atomic_number := int(element.get("z", 1))
		var source := str(element.get("source", "mineral"))
		var deposit_count := 2 if source == "mineral" and atomic_number <= 20 else 1
		var preferred_biome := _periodic_element_biome_affinity(element)
		var rng := RandomNumberGenerator.new()
		rng.seed = world_seed + atomic_number * 104729 + 401
		if rng.seed == 0:
			rng.seed = atomic_number + 1
		for _deposit_index in range(deposit_count):
			if available_cells.is_empty():
				return
			var regional_cells: Array[Vector2i] = []
			for candidate_cell in available_cells:
				if str(biomes.get(candidate_cell, BIOME_FOREST)) == preferred_biome:
					regional_cells.append(candidate_cell)
			var candidate_pool: Array[Vector2i] = regional_cells if not regional_cells.is_empty() else available_cells
			var available_index := rng.randi_range(0, candidate_pool.size() - 1)
			var cell: Vector2i = candidate_pool[available_index]
			available_cells.erase(cell)
			var amount := rng.randi_range(12, 18)
			if source == "volatile":
				amount = rng.randi_range(8, 14)
			elif source == "radioactive":
				amount = rng.randi_range(5, 9)
			elif source == "anomaly":
				amount = rng.randi_range(2, 5)
			_set_resource(cell, item_id, amount)
			terrain[cell] = TERRAIN_GRASS if source == "volatile" else TERRAIN_ROCK


func _periodic_element_biome_affinity(element: Dictionary) -> String:
	var source := str(element.get("source", "mineral"))
	if source == "volatile":
		return BIOME_DESERT
	if source == "radioactive" or source == "anomaly":
		return BIOME_HIGHLANDS
	match posmod(int(element.get("z", 1)), 3):
		0:
			return BIOME_FOREST
		1:
			return BIOME_DESERT
	return BIOME_HIGHLANDS


func _is_valid_periodic_element_spawn(cell: Vector2i) -> bool:
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or resources.has(cell):
		return false
	var world_position := _cell_center(cell)
	if world_position.distance_to(_cell_center(spawn_cell)) < TILE_SIZE * 12.0:
		return false
	if world_position.distance_to(_cell_center(village_center)) < TILE_SIZE * 9.0:
		return false
	if world_position.distance_to(_cell_center(dungeon_center)) < TILE_SIZE * 7.0:
		return false
	for creature_variant in wild_creatures.values():
		if world_position.distance_to(Vector2(creature_variant.get("position", Vector2.ZERO))) < TILE_SIZE * 1.5:
			return false
	return true


func _generate_oil_deposits() -> void:
	var oil_noise := FastNoiseLite.new()
	oil_noise.seed = world_seed + 503
	oil_noise.frequency = 0.055
	oil_noise.fractal_octaves = 2
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed + 701
	var reachable := _surface_reachable_cells(spawn_cell)
	var near_candidates: Array[Vector2i] = []
	var starter_oil_cell := Vector2i(-1, -1)
	for y in range(WORLD_SIZE):
		for x in range(WORLD_SIZE):
			var cell := Vector2i(x, y)
			var distance := Vector2(cell).distance_to(Vector2(spawn_cell))
			if distance < 14.0 or distance > 24.0 or not reachable.has(cell):
				continue
			if not _oil_cell_has_clear_lane(cell):
				continue
			if village_center != Vector2i.ZERO and Vector2(cell).distance_to(Vector2(village_center)) < 8.0:
				continue
			near_candidates.append(cell)
	if not near_candidates.is_empty():
		var starter_index := posmod(world_seed * 31 + 17, near_candidates.size())
		starter_oil_cell = near_candidates[starter_index]
		_set_resource(starter_oil_cell, "crude_oil", rng.randi_range(18, 24))

	for y in range(WORLD_SIZE):
		for x in range(WORLD_SIZE):
			var cell := Vector2i(x, y)
			if Vector2(cell).distance_to(Vector2(spawn_cell)) < 9.0 or resources.has(cell):
				continue
			if starter_oil_cell.x >= 0 and Vector2(cell).distance_to(Vector2(starter_oil_cell)) < 4.0:
				continue
			if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or not _oil_cell_has_clear_lane(cell):
				continue
			if village_center != Vector2i.ZERO and Vector2(cell).distance_to(Vector2(village_center)) < 8.0:
				continue
			if oil_noise.get_noise_2d(float(x), float(y)) > 0.73 and rng.randf() < 0.018:
				_set_resource(cell, "crude_oil", rng.randi_range(12, 22))


func _oil_cell_has_clear_lane(cell: Vector2i) -> bool:
	for direction_index_value in range(DIRECTIONS.size()):
		var direction: Vector2i = DIRECTIONS[direction_index_value]
		var pipe_cell := cell + direction
		var tank_cell := pipe_cell + direction
		var refinery_cell := tank_cell + DIRECTIONS[(direction_index_value + 1) % DIRECTIONS.size()]
		if _oil_cell_can_host_building(pipe_cell) and _oil_cell_can_host_building(tank_cell) and _oil_cell_can_host_building(refinery_cell):
			return true
	return false


func _oil_cell_can_host_building(cell: Vector2i) -> bool:
	return (
		cell.x >= 0 and cell.y >= 0 and cell.x < WORLD_SIZE and cell.y < WORLD_SIZE
		and int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_WATER
		and not resources.has(cell) and not buildings.has(cell)
		and not village_buildings.has(cell) and not city_buildings.has(cell)
		and not village_paths.has(cell)
	)


func _surface_reachable_cells(start: Vector2i) -> Dictionary:
	var reachable: Dictionary = {}
	if int(terrain.get(start, TERRAIN_WATER)) == TERRAIN_WATER:
		return reachable
	var queue: Array[Vector2i] = [start]
	reachable[start] = true
	var queue_index := 0
	while queue_index < queue.size():
		var current: Vector2i = queue[queue_index]
		queue_index += 1
		for direction in DIRECTIONS:
			var next_cell := current + direction
			if next_cell.x < 0 or next_cell.y < 0 or next_cell.x >= WORLD_SIZE or next_cell.y >= WORLD_SIZE:
				continue
			if reachable.has(next_cell) or int(terrain.get(next_cell, TERRAIN_WATER)) == TERRAIN_WATER:
				continue
			reachable[next_cell] = true
			queue.append(next_cell)
	return reachable


func _generate_dungeon() -> void:
	cave_carved_cells.clear()
	dungeon_floor_cells.clear()
	dungeon_wall_cells.clear()
	dungeon_layout_id = posmod(world_seed, 3)
	dungeon_id = "vein_guardian_%d" % world_seed
	var horizontal_offset := posmod(floori(float(world_seed) / 9.0), 9) - 4
	var vertical_offset := posmod(world_seed, 9) - 4
	dungeon_center = spawn_cell + Vector2i(20 + horizontal_offset, vertical_offset)
	var half_width := 5
	var half_height := 4
	match dungeon_layout_id:
		1:
			half_width = 6
			half_height = 3
		2:
			half_width = 5
			half_height = 5

	for y_offset in range(-half_height - 1, half_height + 2):
		for x_offset in range(-half_width - 1, half_width + 2):
			var cell := dungeon_center + Vector2i(x_offset, y_offset)
			var inside_room: bool = abs(x_offset) <= half_width and abs(y_offset) <= half_height
			if inside_room:
				var is_pillar: bool = dungeon_layout_id == 2 and ((abs(x_offset) == 3 and y_offset == 0) or (x_offset == 0 and abs(y_offset) == 2))
				var is_clipped_corner: bool = dungeon_layout_id == 1 and abs(x_offset) == half_width and abs(y_offset) == half_height
				if is_pillar or is_clipped_corner:
					dungeon_wall_cells[cell] = true
				else:
					dungeon_floor_cells[cell] = true
			elif abs(x_offset) == half_width + 1 or abs(y_offset) == half_height + 1:
				dungeon_wall_cells[cell] = true

	var west_door := dungeon_center + Vector2i(-half_width - 1, 0)
	dungeon_wall_cells.erase(west_door)
	dungeon_floor_cells[west_door] = true
	dungeon_gate_cell = dungeon_center + Vector2i(half_width + 1, 0)
	dungeon_wall_cells[dungeon_gate_cell] = true
	dungeon_reward_cell = dungeon_center + Vector2i(half_width + 3, 0)
	for x in range(dungeon_gate_cell.x + 1, dungeon_reward_cell.x + 1):
		var exit_floor := Vector2i(x, dungeon_center.y)
		dungeon_wall_cells.erase(exit_floor)
		dungeon_floor_cells[exit_floor] = true
		for wall_y in [-1, 1]:
			var exit_wall := Vector2i(x, dungeon_center.y + wall_y)
			dungeon_floor_cells.erase(exit_wall)
			dungeon_wall_cells[exit_wall] = true
	for wall_y in [-1, 1]:
		dungeon_wall_cells[dungeon_gate_cell + Vector2i(0, wall_y)] = true

	var corridor_y := cave_entrance.y
	for x in range(cave_entrance.x, west_door.x + 1):
		var horizontal_cell := Vector2i(x, corridor_y)
		dungeon_wall_cells.erase(horizontal_cell)
		cave_carved_cells[horizontal_cell] = true
	for y in range(mini(corridor_y, west_door.y), maxi(corridor_y, west_door.y) + 1):
		var vertical_cell := Vector2i(west_door.x, y)
		dungeon_wall_cells.erase(vertical_cell)
		cave_carved_cells[vertical_cell] = true

	boss_position = _cell_center(dungeon_center)
	boss_target = boss_position
	boss_hp = BOSS_MAX_HP
	boss_defeated = false
	boss_state = "idle"
	boss_state_timer = 0.0
	boss_pattern_index = 0
	boss_attack_kind = "charge"
	boss_telegraph_duration = 0.82
	successful_player_dodges = 0
	player_hp = PLAYER_MAX_HP
	player_hurt_timer = 0.0
	attack_cooldown = 0.0
	weapon_skill_cooldown = 0.0
	weapon_skill_level = 1


func _generate_wildlife() -> void:
	wild_creatures.clear()
	creature_catalog.clear()
	creature_battle.clear()
	selected_companion_id = ""
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed * 7919 + 104729
	if rng.seed == 0:
		rng.seed = 1
	var occupied: Array[Vector2i] = []
	for creature_index in range(WILDLIFE_SPAWN_SEQUENCE.size()):
		var template := WILDLIFE_SPAWN_SEQUENCE[creature_index]
		var spawn_cell := _find_wildlife_spawn(rng, occupied, template)
		if spawn_cell == Vector2i(-1, -1):
			continue
		occupied.append(spawn_cell)
		var species_seed := world_seed * 37 + (creature_index + 1) * 1543
		var creature := _make_creature(template, species_seed, spawn_cell)
		wild_creatures[str(creature["id"])] = creature
