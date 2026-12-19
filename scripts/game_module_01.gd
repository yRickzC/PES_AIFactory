extends "res://scripts/game_state.gd"

const BiomeClimate = preload("res://scripts/biome_climate.gd")

func _initialize_element_catalog() -> void:
	ORE_KINDS = LEGACY_ORE_KINDS.duplicate()
	ORE_TO_PLATE = LEGACY_ORE_TO_PRODUCT.duplicate(true)
	STORAGE_ITEM_KINDS = BASE_STORAGE_ITEM_KINDS.duplicate()
	periodic_elements.clear()
	periodic_element_by_id.clear()
	periodic_element_by_product_id.clear()
	var file := FileAccess.open(PERIODIC_ELEMENT_DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("Não foi possível abrir o catálogo periódico de elementos.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Array:
		push_error("O catálogo periódico não contém uma lista válida.")
		return
	for row_variant in parsed:
		if not row_variant is Dictionary:
			continue
		var element: Dictionary = row_variant.duplicate(true)
		var atomic_number := int(element.get("z", 0))
		var symbol := str(element.get("symbol", ""))
		if atomic_number < 1 or atomic_number > 118 or symbol.is_empty():
			continue
		var item_id := _element_item_id(atomic_number, symbol)
		var product_id := _element_product_id(atomic_number, symbol)
		element["item_id"] = item_id
		element["product_id"] = product_id
		periodic_elements.append(element)
		periodic_element_by_id[item_id] = element
		periodic_element_by_product_id[product_id] = element
		if not ORE_KINDS.has(item_id):
			ORE_KINDS.append(item_id)
		ORE_TO_PLATE[item_id] = product_id
		if not STORAGE_ITEM_KINDS.has(item_id):
			STORAGE_ITEM_KINDS.append(item_id)
		if not STORAGE_ITEM_KINDS.has(product_id):
			STORAGE_ITEM_KINDS.append(product_id)
		if not inventory.has(item_id):
			inventory[item_id] = 0
		if not inventory.has(product_id):
			inventory[product_id] = 0
	if not STORAGE_ITEM_KINDS.has("nichrome_bar"):
		STORAGE_ITEM_KINDS.append("nichrome_bar")
	if not STORAGE_ITEM_KINDS.has("nickel_wire"):
		STORAGE_ITEM_KINDS.append("nickel_wire")
	if not STORAGE_ITEM_KINDS.has(BRONZE_BAR_ID):
		STORAGE_ITEM_KINDS.append(BRONZE_BAR_ID)
	discovered_elements.clear()
	element_catalog_selection = 0


func _element_item_id(atomic_number: int, symbol: String) -> String:
	if LEGACY_ELEMENT_ITEM_IDS.has(symbol):
		return str(LEGACY_ELEMENT_ITEM_IDS[symbol])
	return "element_%03d_%s_ore" % [atomic_number, symbol.to_lower()]


func _element_product_id(atomic_number: int, symbol: String) -> String:
	if LEGACY_ELEMENT_PRODUCT_IDS.has(symbol):
		return str(LEGACY_ELEMENT_PRODUCT_IDS[symbol])
	return "element_%03d_%s_ingot" % [atomic_number, symbol.to_lower()]


func _element_source_name(source: String) -> String:
	match source:
		"volatile":
			return "volátil"
		"radioactive":
			return "radioativo"
		"anomaly":
			return "anomalia"
	return "mineral"


func _element_info_for_item(item_id: String) -> Dictionary:
	if periodic_element_by_id.has(item_id):
		return periodic_element_by_id[item_id]
	return periodic_element_by_product_id.get(item_id, {})


func _element_trade_price(item_id: String) -> int:
	var element: Dictionary = _element_info_for_item(item_id)
	if element.is_empty():
		return 0
	var atomic_number := int(element.get("z", 1))
	var source := str(element.get("source", "mineral"))
	var price := 2 + floori(float(atomic_number) / 8.0)
	if source == "volatile":
		price = maxi(2, price - 1)
	elif source == "radioactive":
		price += 5
	elif source == "anomaly":
		price += 10
	if periodic_element_by_product_id.has(item_id):
		price *= 2
	return clampi(price, 2, 99)


func _mark_element_discovered(item_id: String) -> void:
	if periodic_element_by_product_id.has(item_id):
		for element in periodic_elements:
			if str(element.get("product_id", "")) == item_id:
				discovered_elements[str(element.get("item_id", ""))] = true
		return
	if periodic_element_by_id.has(item_id):
		discovered_elements[item_id] = true


func _element_catalog_discovery_count() -> int:
	return discovered_elements.size()


func _toggle_orbital_map() -> void:
	if current_layer != "surface":
		status_message = "A visão orbital só está disponível na superfície."
		return
	if not orbital_survey_unlocked:
		status_message = "Lance um satélite de levantamento para liberar a visão do planeta."
		return
	orbital_map_active = not orbital_map_active
	if orbital_map_active:
		var world_pixels := float(WORLD_SIZE) * TILE_SIZE
		var viewport_size := get_viewport_rect().size
		var map_zoom := minf(viewport_size.x / world_pixels, viewport_size.y / world_pixels)
		camera.position_smoothing_enabled = false
		camera.zoom = Vector2.ONE * map_zoom
		camera.global_position = Vector2(world_pixels * 0.5, world_pixels * 0.5)
		status_message = "Visão orbital ativada; Z volta à câmera do jogador."
	else:
		camera.zoom = normal_camera_zoom
		camera.position = Vector2.ZERO
		camera.position_smoothing_enabled = true
		status_message = "Visão orbital fechada."
	queue_redraw()


func _update_orbital_camera() -> void:
	if orbital_map_active:
		var world_pixels := float(WORLD_SIZE) * TILE_SIZE
		camera.global_position = Vector2(world_pixels * 0.5, world_pixels * 0.5)


func _generate_world() -> void:
	if market_open:
		_close_village_market("Mercado fechado ao gerar um mundo.")
	terrain.clear()
	biomes.clear()
	biome_temperature_by_cell.clear()
	biome_moisture_by_cell.clear()
	biome_blend_by_cell.clear()
	lava_foundations.clear()
	resources.clear()
	cave_resource_pillars.clear()
	buildings.clear()
	rail_train = _default_rail_train_state()
	power_consumer_states.clear()
	power_grid_status = {"capacity": 0, "demand": 0, "powered": 0, "unpowered": 0, "unconnected": 0}
	wild_creatures.clear()
	creature_catalog.clear()
	selected_companion_id = ""
	creature_battle.clear()
	village_id = ""
	village_name = ""
	village_center = Vector2i.ZERO
	village_layout_id = 0
	village_buildings.clear()
	city_buildings.clear()
	village_paths.clear()
	villagers.clear()
	scout_rumor_state = "available"
	village_reputation = 0
	world_clock = 0.0
	world_day_count = 0
	village_discovered = false
	city_integrity = 100
	village_raid.clear()
	raid_units.clear()
	raid_tower_timer = 0.0
	vehicle_state = _default_vehicle_state()
	blacksmith_id = ""
	blacksmith_upgrade_used = false
	melee_damage_bonus = 0

	terrain_noise = FastNoiseLite.new()
	terrain_noise.seed = world_seed
	terrain_noise.frequency = 0.055
	terrain_noise.fractal_octaves = 3
	var biome_noise := FastNoiseLite.new()
	biome_noise.seed = world_seed + 1307
	biome_noise.frequency = 0.038
	biome_noise.fractal_octaves = 2
	var climate_generator = BiomeClimate.new()
	climate_generator.configure(world_seed)
	var lava_noise := FastNoiseLite.new()
	lava_noise.seed = world_seed + 1789
	lava_noise.frequency = 0.095
	lava_noise.fractal_octaves = 2

	copper_noise = FastNoiseLite.new()
	copper_noise.seed = world_seed + 41
	copper_noise.frequency = 0.13
	carbon_noise = FastNoiseLite.new()
	carbon_noise.seed = world_seed + 113
	carbon_noise.frequency = 0.12
	iron_noise = FastNoiseLite.new()
	iron_noise.seed = world_seed + 239
	iron_noise.frequency = 0.10

	cave_noise = FastNoiseLite.new()
	cave_noise.seed = world_seed + 907
	cave_noise.frequency = 0.11
	cave_noise.fractal_octaves = 2

	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed
	for y in range(WORLD_SIZE):
		for x in range(WORLD_SIZE):
			var cell := Vector2i(x, y)
			var height := terrain_noise.get_noise_2d(float(x), float(y))
			var tile := TERRAIN_GRASS
			if x < 2 or y < 2 or x >= WORLD_SIZE - 2 or y >= WORLD_SIZE - 2 or height < -0.30:
				tile = TERRAIN_WATER
			elif height > 0.34:
				tile = TERRAIN_ROCK
			var climate: Dictionary = climate_generator.sample(cell, height, WORLD_SIZE)
			var biome := str(climate["biome"])
			biome_temperature_by_cell[cell] = float(climate["temperature"])
			biome_moisture_by_cell[cell] = float(climate["moisture"])
			if not str(climate["secondary_biome"]).is_empty():
				biome_blend_by_cell[cell] = {"secondary_biome": str(climate["secondary_biome"]), "blend_weight": float(climate["blend_weight"])}
			if tile != TERRAIN_WATER and biome == BIOME_VOLCANIC and lava_noise.get_noise_2d(float(x), float(y)) > 0.42:
				tile = TERRAIN_LAVA
			terrain[cell] = tile
			biomes[cell] = biome

			if tile == TERRAIN_GRASS and rng.randf() < 0.028 * _resource_spawn_multiplier(biome, "wood"):
				_set_resource(cell, "wood", rng.randi_range(3, 5))
			elif tile == TERRAIN_ROCK and rng.randf() < 0.052 * _resource_spawn_multiplier(biome, "stone"):
				_set_resource(cell, "stone", rng.randi_range(3, 6))

			if tile != TERRAIN_WATER and not resources.has(cell):
				var copper_signal := copper_noise.get_noise_2d(float(x), float(y))
				var carbon_signal := carbon_noise.get_noise_2d(float(x), float(y))
				var iron_signal := iron_noise.get_noise_2d(float(x), float(y))
				if copper_signal > 0.53 and rng.randf() < 0.12 * _resource_spawn_multiplier(biome, "copper_ore"):
					_set_resource(cell, "copper_ore", rng.randi_range(14, 28))
				elif carbon_signal > 0.55 and rng.randf() < 0.13 * _resource_spawn_multiplier(biome, "carbon_ore"):
					_set_resource(cell, "carbon_ore", rng.randi_range(14, 28))
				elif iron_signal > 0.57 and rng.randf() < 0.13 * _resource_spawn_multiplier(biome, "iron_ore"):
					_set_resource(cell, "iron_ore", rng.randi_range(14, 28))

	# A small guaranteed clearing and starter resources keep this seed playable.
	for dy in range(-3, 4):
		for dx in range(-3, 4):
			var safe_cell := spawn_cell + Vector2i(dx, dy)
			terrain[safe_cell] = TERRAIN_GRASS
			_force_biome_climate(safe_cell, BIOME_FOREST)
			if abs(dx) <= 1 and abs(dy) <= 1:
				resources.erase(safe_cell)

	_set_resource(spawn_cell + Vector2i(-2, 2), "wood", 6)
	_set_resource(spawn_cell + Vector2i(-2, -2), "stone", 6)
	var starter_ore := spawn_cell + Vector2i(5, 0)
	for dx in range(3, 9):
		for dy in range(-6, 7):
			var starter_platform := spawn_cell + Vector2i(dx, dy)
			terrain[starter_platform] = TERRAIN_GRASS
			_force_biome_climate(starter_platform, BIOME_FOREST)
			resources.erase(starter_platform)
	terrain[starter_ore] = TERRAIN_ROCK
	_set_resource(starter_ore, "copper_ore", 24)
	var starter_carbon := spawn_cell + Vector2i(5, -4)
	var starter_iron := spawn_cell + Vector2i(5, 4)
	terrain[starter_carbon] = TERRAIN_ROCK
	terrain[starter_iron] = TERRAIN_ROCK
	_set_resource(starter_carbon, "carbon_ore", 24)
	_set_resource(starter_iron, "iron_ore", 24)
	_ensure_lava_patch(lava_noise)
	_ensure_frozen_patch(biome_noise)
	terrain[cave_entrance] = TERRAIN_GRASS
	resources.erase(cave_entrance)
	_generate_dungeon()
	_generate_village()
	_generate_oil_deposits()
	_generate_wildlife()
	_generate_silicon_deposits()
	_generate_aluminum_deposits()
	_generate_periodic_element_deposits()
	_rebuild_cave_resource_pillars()
	_initialize_village_raid()
	_sync_tree_canopies()
	biome_blend_by_cell = BiomeClimate.visual_blends(biomes, biome_blend_by_cell, WORLD_SIZE, 3)

func _ensure_lava_patch(noise: FastNoiseLite) -> void:
	var best_score := -INF
	var best_cell := Vector2i(-1, -1)
	for y in range(3, WORLD_SIZE - 3):
		for x in range(3, WORLD_SIZE - 3):
			var origin := Vector2i(x, y)
			var cells: Array[Vector2i] = [origin, origin + Vector2i(1, 0), origin + Vector2i(0, 1), origin + Vector2i(1, 1)]
			var score := 0.0
			var valid := true
			for cell in cells:
				if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or Vector2(cell).distance_to(Vector2(spawn_cell)) <= 12.0:
					valid = false
					break
				score += noise.get_noise_2d(float(cell.x), float(cell.y))
			if valid and score > best_score:
				best_score = score
				best_cell = origin
	if best_cell.x < 0:
		return
	var patch_offsets: Array[Vector2i] = [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
	for offset in patch_offsets:
		var cell: Vector2i = best_cell + offset
		terrain[cell] = TERRAIN_LAVA
		_force_biome_climate(cell, BIOME_VOLCANIC)


func _ensure_frozen_patch(noise: FastNoiseLite) -> void:
	var best_score := INF
	var best_cell := Vector2i(-1, -1)
	for y in range(3, WORLD_SIZE - 3):
		for x in range(3, WORLD_SIZE - 3):
			var origin := Vector2i(x, y)
			var cells: Array[Vector2i] = [origin, origin + Vector2i(1, 0), origin + Vector2i(0, 1), origin + Vector2i(1, 1)]
			var score := 0.0
			var valid := true
			for cell in cells:
				if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA or str(biomes.get(cell, BIOME_FOREST)) == BIOME_VOLCANIC or Vector2(cell).distance_to(Vector2(spawn_cell)) <= 14.0:
					valid = false
					break
				score += noise.get_noise_2d(float(cell.x), float(cell.y))
			if valid and score < best_score:
				best_score = score
				best_cell = origin
	if best_cell.x < 0:
		return
	for offset in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		_force_biome_climate(best_cell + offset, BIOME_FROZEN)


func _force_biome_climate(cell: Vector2i, biome: String) -> void:
	biomes[cell] = biome
	biome_blend_by_cell.erase(cell)
	var climate := Vector2(0.58, 0.62)
	if biome == BIOME_FROZEN:
		climate = Vector2(0.14, 0.48)
	elif biome == BIOME_VOLCANIC:
		climate = Vector2(0.94, 0.15)
	elif biome == BIOME_DESERT:
		climate = Vector2(0.72, 0.19)
	biome_temperature_by_cell[cell] = climate.x
	biome_moisture_by_cell[cell] = climate.y


func _resource_spawn_multiplier(biome: String, resource_kind: String) -> float:
	var multipliers: Dictionary = BIOME_RESOURCE_MULTIPLIERS.get(biome, {})
	return float(multipliers.get(resource_kind, 1.0))


func _biome_name_at_cell(cell: Vector2i) -> String:
	var biome := str(biomes.get(cell, BIOME_FOREST))
	return str(BIOME_NAMES.get(biome, BIOME_NAMES[BIOME_FOREST]))


func _is_cold_unheated(cell: Vector2i) -> bool:
	if str(biomes.get(cell, "")) != BIOME_FROZEN:
		return false
	for heater_cell_variant in buildings.keys():
		var heater_cell: Vector2i = heater_cell_variant
		if str(buildings[heater_cell].get("kind", "")) != "heater" or str(power_consumer_states.get(heater_cell, "disconnected")) != "powered":
			continue
		if absi(heater_cell.x - cell.x) + absi(heater_cell.y - cell.y) <= HEATER_RANGE:
			return false
	return true


func _initialize_village_raid() -> void:
	village_raid = {
		"id": "raid_%s_%s" % [village_id, dungeon_id],
		"state": "locked",
		"source_dungeon_id": dungeon_id,
		"warning_timer": 0.0,
		"warning_total": VILLAGE_RAID_WARNING_SECONDS,
		"tower_timer": 0.0,
	}


func _set_resource(cell: Vector2i, kind: String, amount: int) -> void:
	resources[cell] = {
		"kind": kind,
		"remaining": amount,
		"deposit_id": "%s_%d_%d" % [kind, cell.x, cell.y],
	}
