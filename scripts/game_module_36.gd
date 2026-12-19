extends "res://scripts/game_ui_bridge.gd"

const MAX_CITY_NEWCOMERS := 8

var _pending_city_save: Dictionary = {}


func _generate_village() -> void:
	super._generate_village()
	if _pending_city_save.is_empty():
		city_arrival_sequence = 0
		city_last_arrival_day = -1
		return
	var rows: Variant = _pending_city_save.get("villagers", [])
	if not rows is Array:
		return
	for row_variant in rows:
		if row_variant is Dictionary and bool(row_variant.get("city_resident", false)):
			_seed_saved_city_resident(row_variant)


func _seed_saved_city_resident(row: Dictionary) -> void:
	var resident_id := str(row.get("id", ""))
	if resident_id.is_empty() or villagers.has(resident_id):
		return
	var species_seed := int(row.get("species_seed", world_seed + 1))
	var species := _generated_intelligent_species(species_seed)
	var role := str(row.get("role", "trader"))
	if not VILLAGE_NPC_ROLES.has(role):
		role = "trader"
	var home := _array_to_vector(row.get("home_position", []), _cell_center(village_center))
	var work := _array_to_vector(row.get("work_position", []), _cell_center(village_center))
	var social := _array_to_vector(row.get("social_position", []), _cell_center(village_center))
	var position := _array_to_vector(row.get("position", []), home)
	var palette_index := clampi(int(row.get("species_palette", species.get("species_palette", 0))), 0, INTELLIGENT_SPECIES_PALETTES.size() - 1)
	var request_item := str(row.get("request_item", "wood"))
	if not ["wood", "stone", "iron_plate", "copper_plate"].has(request_item):
		request_item = "wood"
	villagers[resident_id] = {
		"id": resident_id,
		"name": str(row.get("name", _generated_villager_name(species_seed))),
		"species_id": str(row.get("species_id", species.get("species_id", ""))),
		"species_seed": species_seed,
		"species_name": str(row.get("species_name", species.get("species_name", ""))),
		"species_palette": palette_index,
		"species_color": INTELLIGENT_SPECIES_PALETTES[palette_index],
		"species_form": str(row.get("species_form", species.get("species_form", "long_ears"))),
		"role": role,
		"home_position": home,
		"work_position": work,
		"social_position": social,
		"position": position,
		"target_position": _array_to_vector(row.get("target_position", []), home),
		"routine_phase": str(row.get("routine_phase", "home")),
		"routine_state": str(row.get("routine_state", "at_home")),
		"relationship": int(row.get("relationship", 0)),
		"request_state": str(row.get("request_state", "available")),
		"request_item": request_item,
		"request_quantity": maxi(1, int(row.get("request_quantity", 1))),
		"threatened": bool(row.get("threatened", false)),
		"hostile": bool(row.get("hostile", false)),
		"city_resident": true,
		"job_building_cell": Vector2i(-1, -1),
	}


func _load_game() -> void:
	_pending_city_save.clear()
	if FileAccess.file_exists("user://pes_aifactory_save.json"):
		var file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.READ)
		if file != null:
			var parsed: Variant = JSON.parse_string(file.get_as_text())
			if parsed is Dictionary:
				_pending_city_save = parsed.duplicate(true)
	super._load_game()
	_restore_city_progress()
	_pending_city_save.clear()


func _restore_city_progress() -> void:
	if _pending_city_save.is_empty():
		return
	city_arrival_sequence = maxi(0, int(_pending_city_save.get("city_arrival_sequence", 0)))
	city_last_arrival_day = clampi(int(_pending_city_save.get("city_last_arrival_day", -1)), -1, world_day_count)
	var rows: Variant = _pending_city_save.get("city_buildings", [])
	if not rows is Array:
		return
	for row_variant in rows:
		if not row_variant is Dictionary or str(row_variant.get("kind", "")) != "residential_house":
			continue
		var cell := Vector2i(int(row_variant.get("x", -1)), int(row_variant.get("y", -1)))
		if not city_buildings.has(cell):
			continue
		var resident_id := str(row_variant.get("resident_id", ""))
		if not villagers.has(resident_id):
			resident_id = ""
		var house: Dictionary = city_buildings[cell]
		house["resident_id"] = resident_id
		house["vacant_since_day"] = maxi(0, int(row_variant.get("vacant_since_day", world_day_count)))
		city_buildings[cell] = house
		if not resident_id.is_empty():
			var resident: Dictionary = villagers[resident_id]
			resident["city_resident"] = true
			villagers[resident_id] = resident
	city_arrival_sequence = maxi(city_arrival_sequence, _city_newcomer_count())


func _place_city_building(cell: Vector2i) -> void:
	var was_occupied := city_buildings.has(cell)
	super._place_city_building(cell)
	if selected_building != "residential_house" or was_occupied or not city_buildings.has(cell):
		return
	var house: Dictionary = city_buildings[cell]
	house["resident_id"] = ""
	house["vacant_since_day"] = world_day_count
	city_buildings[cell] = house
	status_message = "Casa construída. Um morador poderá chegar após um dia completo."
	_refresh_hud()
	queue_redraw()


func _remove_city_building(cell: Vector2i) -> void:
	if not city_buildings.has(cell):
		super._remove_city_building(cell)
		return
	var house: Dictionary = city_buildings[cell]
	if str(house.get("kind", "")) == "residential_house" and not str(house.get("resident_id", "")).is_empty():
		status_message = "Esta casa está ocupada; o morador precisa de outra moradia antes da demolição."
		_refresh_hud()
		return
	super._remove_city_building(cell)


func _advance_village(delta: float) -> void:
	var previous_day := world_day_count
	super._advance_village(delta)
	if world_day_count <= previous_day:
		return
	for arrival_day in range(previous_day + 1, world_day_count + 1):
		_process_city_arrival(arrival_day)


func _process_city_arrival(arrival_day: int) -> void:
	if arrival_day <= city_last_arrival_day or _city_newcomer_count() >= MAX_CITY_NEWCOMERS:
		return
	var house_cell := Vector2i(-1, -1)
	for cell in _residential_house_cells():
		var house: Dictionary = city_buildings[cell]
		if not str(house.get("resident_id", "")).is_empty():
			continue
		if arrival_day <= int(house.get("vacant_since_day", arrival_day)):
			continue
		house_cell = cell
		break
	if house_cell.x < 0:
		return
	city_arrival_sequence += 1
	var resident := _new_city_resident(city_arrival_sequence, house_cell)
	var resident_id := str(resident["id"])
	villagers[resident_id] = resident
	var house: Dictionary = city_buildings[house_cell]
	house["resident_id"] = resident_id
	city_buildings[house_cell] = house
	city_last_arrival_day = arrival_day
	_record_city_arrival(resident, house_cell, arrival_day)
	status_message = "%s chegou à vila e se mudou para uma casa nova." % str(resident.get("name", "Um morador"))
	_refresh_hud()
	queue_redraw()


func _new_city_resident(sequence: int, house_cell: Vector2i) -> Dictionary:
	var role := VILLAGE_NPC_ROLES[posmod(sequence - 1, VILLAGE_NPC_ROLES.size())]
	var species_seed := world_seed * 997 + sequence * 1801 + 503
	var species := _generated_intelligent_species(species_seed)
	var name_seed := world_seed * 613 + sequence * 3253 + 7919
	var resident_name := _generated_villager_name(name_seed)
	while _city_name_in_use(resident_name):
		name_seed += 37
		resident_name = _generated_villager_name(name_seed)
	var house_position := _cell_center(house_cell)
	var work_position := _city_work_position(role)
	var social_position := _cell_center(village_center)
	var request_by_role := {
		"farmer": {"item": "wood", "quantity": 3},
		"blacksmith": {"item": "iron_plate", "quantity": 2},
		"trader": {"item": "copper_plate", "quantity": 2},
		"scout": {"item": "stone", "quantity": 3},
	}
	var request: Dictionary = request_by_role[role]
	var spawn_position := _city_arrival_position(house_cell, house_position)
	return {
		"id": "%s_settler_%d" % [village_id, sequence],
		"name": resident_name,
		"species_id": species["species_id"],
		"species_seed": species_seed,
		"species_name": species["species_name"],
		"species_palette": species["species_palette"],
		"species_color": species["species_color"],
		"species_form": species["species_form"],
		"role": role,
		"home_position": house_position,
		"work_position": work_position,
		"social_position": social_position,
		"position": spawn_position,
		"target_position": house_position,
		"routine_phase": "home",
		"routine_state": "walking" if spawn_position != house_position else "at_home",
		"relationship": 0,
		"request_state": "available",
		"request_item": str(request["item"]),
		"request_quantity": int(request["quantity"]),
		"threatened": false,
		"hostile": false,
		"city_resident": true,
		"job_building_cell": Vector2i(-1, -1),
	}


func _city_work_position(role: String) -> Vector2:
	for cell_variant in village_buildings:
		var cell: Vector2i = cell_variant
		if str(village_buildings[cell].get("kind", "")) == role:
			return _cell_center(cell)
	return _cell_center(village_center)


func _city_arrival_position(house_cell: Vector2i, fallback: Vector2) -> Vector2:
	for direction in DIRECTIONS:
		var candidate := _cell_center(house_cell + direction)
		if is_walkable(candidate):
			return candidate
	return fallback


func _city_name_in_use(candidate: String) -> bool:
	for villager_variant in villagers.values():
		if str(villager_variant.get("name", "")) == candidate:
			return true
	return false


func _record_city_arrival(resident: Dictionary, house_cell: Vector2i, arrival_day: int) -> void:
	var resident_id := str(resident.get("id", ""))
	var source_key := "settlement_arrival:%s" % resident_id
	if resident_id.is_empty() or _has_world_event(source_key):
		return
	var home_position: Vector2 = resident.get("home_position", _cell_center(house_cell))
	var event_index := _add_world_event({
		"source_key": source_key,
		"type": "settlement_arrival",
		"title": "Novo morador na vila",
		"cause": "%s encontrou uma casa residencial vaga e mudou-se para a vila." % str(resident.get("name", "Um viajante")),
		"location": _world_location_text(home_position),
		"position": _position_record(home_position),
		"participants": [str(resident.get("name", resident_id)), str(resident.get("species_name", "Espécie desconhecida"))],
		"objective": "Conheça o novo morador e descubra sua profissão e seu pedido.",
		"window": "Morador estabelecido na casa construída no dia %d." % arrival_day,
		"risk": "Nenhuma ameaça automática foi criada.",
		"reward": "Sem recompensa automática; o morador participa das rotinas e relações da vila.",
	})
	if event_index >= 0:
		world_event_history[event_index]["created_day"] = arrival_day


func _residential_house_cells() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for cell_variant in city_buildings:
		var cell: Vector2i = cell_variant
		if str(city_buildings[cell].get("kind", "")) == "residential_house":
			cells.append(cell)
	cells.sort_custom(_sort_city_cells)
	return cells


func _sort_city_cells(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y if a.y != b.y else a.x < b.x


func _city_newcomer_count() -> int:
	var count := 0
	for villager_variant in villagers.values():
		if bool(villager_variant.get("city_resident", false)):
			count += 1
	return count


func _city_capacity() -> int:
	return VILLAGE_NPC_ROLES.size() + _residential_house_cells().size()


func _city_house_occupancy() -> Vector2i:
	var occupied := 0
	for cell in _residential_house_cells():
		if not str(city_buildings[cell].get("resident_id", "")).is_empty():
			occupied += 1
	return Vector2i(occupied, _residential_house_cells().size() - occupied)


func _city_hud_status() -> String:
	var occupancy := _city_house_occupancy()
	return "Vila %d/%d · casas %d ocupadas, %d vagas" % [villagers.size(), _city_capacity(), occupancy.x, occupancy.y]


func _city_inspection_text() -> String:
	var occupancy := _city_house_occupancy()
	var names: Array[String] = []
	for villager_variant in villagers.values():
		if bool(villager_variant.get("city_resident", false)):
			names.append(str(villager_variant.get("name", "Morador")))
	var newcomer_text := "Nenhum recém-chegado" if names.is_empty() else ", ".join(names)
	return "Cidade · %d/%d moradores\nCasas: %d ocupadas · %d vagas\nRecém-chegados %d/%d: %s" % [villagers.size(), _city_capacity(), occupancy.x, occupancy.y, names.size(), MAX_CITY_NEWCOMERS, newcomer_text]


func _nearest_residential_house(position: Vector2, radius: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var best_cell := Vector2i(-1, -1)
	var best_distance := radius
	for cell in _residential_house_cells():
		var distance := position.distance_to(_cell_center(cell))
		if distance < best_distance:
			best_cell = cell
			best_distance = distance
	return best_cell


func _building_name(kind: String) -> String:
	if kind == "residential_house":
		return "Casa residencial"
	return super._building_name(kind)
