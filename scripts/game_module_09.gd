extends "res://scripts/game_module_08.gd"

func _interact_surface_target() -> void:
	var action := ""
	var best_distance := INF
	if _is_near_vehicle():
		action = "vehicle"
		best_distance = player.global_position.distance_to(Vector2(vehicle_state.get("position", Vector2.ZERO)))
	var villager_id := _nearest_villager(player.global_position, TILE_SIZE * 1.6)
	if not villager_id.is_empty():
		var villager_position: Vector2 = villagers[villager_id].get("position", Vector2.ZERO)
		var villager_distance := player.global_position.distance_to(villager_position)
		if villager_distance < best_distance:
			action = "villager"
			best_distance = villager_distance
	var house_cell: Vector2i = call("_nearest_residential_house", player.global_position, TILE_SIZE * 1.6)
	if house_cell.x >= 0:
		var house_distance := player.global_position.distance_to(_cell_center(house_cell))
		if house_distance <= best_distance:
			action = "residential_house"
			best_distance = house_distance
	var farm_cell := _nearest_farm_plot(player.global_position, TILE_SIZE * 1.6)
	if farm_cell.x >= 0:
		var farm_distance := player.global_position.distance_to(_cell_center(farm_cell))
		if farm_distance < best_distance:
			action = "farm_plot"
			best_distance = farm_distance
	var generator_cell := _nearest_power_generator_cell(player.global_position, TILE_SIZE * 1.6)
	if generator_cell.x >= 0:
		var generator_distance := player.global_position.distance_to(_cell_center(generator_cell))
		if generator_distance < best_distance:
			action = "power_generator"
			best_distance = generator_distance
	var launch_pad_cell := _nearest_orbital_launch_pad(player.global_position, TILE_SIZE * 1.6)
	if launch_pad_cell.x >= 0:
		var launch_pad_distance := player.global_position.distance_to(_cell_center(launch_pad_cell))
		if launch_pad_distance < best_distance:
			action = "orbital_launch_pad"
			best_distance = launch_pad_distance
	if bool(rail_train.get("exists", false)):
		var train_distance := player.global_position.distance_to(_rail_train_world_position())
		if train_distance < TILE_SIZE * 1.6 and train_distance < best_distance:
			action = "rail_train"
			best_distance = train_distance
	var depot_cell := _nearest_storage_depot(player.global_position, TILE_SIZE * 1.6)
	if depot_cell.x >= 0:
		var depot_distance := player.global_position.distance_to(_cell_center(depot_cell))
		if depot_distance < best_distance:
			action = "storage_depot"
			best_distance = depot_distance
	var splitter_cell := _nearest_belt_splitter_cell(player.global_position, TILE_SIZE * 1.6)
	if splitter_cell.x >= 0:
		var splitter_distance := player.global_position.distance_to(_cell_center(splitter_cell))
		if splitter_distance < best_distance:
			action = "belt_splitter"
			best_distance = splitter_distance
	var merger_cell := _nearest_belt_merger_cell(player.global_position, TILE_SIZE * 1.6)
	if merger_cell.x >= 0:
		var merger_distance := player.global_position.distance_to(_cell_center(merger_cell))
		if merger_distance < best_distance:
			action = "belt_merger"
			best_distance = merger_distance
	var smelter_cell := _nearest_smelter_cell(player.global_position, TILE_SIZE * 1.6)
	if smelter_cell.x >= 0:
		var smelter_distance := player.global_position.distance_to(_cell_center(smelter_cell))
		if smelter_distance < best_distance:
			action = "smelter"
			best_distance = smelter_distance
	match action:
		"vehicle":
			_refuel_vehicle()
		"villager":
			_interact_villager()
		"residential_house":
			status_message = str(call("_city_inspection_text"))
		"farm_plot":
			_interact_farm_plot(farm_cell)
		"power_generator":
			_refuel_power_generator(generator_cell)
		"orbital_launch_pad":
			if orbital_survey_unlocked:
				call("_open_ship_workshop", launch_pad_cell)
			else:
				_launch_survey_satellite(launch_pad_cell)
		"rail_train":
			_refuel_rail_train()
		"storage_depot":
			_collect_storage_depot(depot_cell)
		"belt_splitter":
			_configure_belt_splitter_filter(splitter_cell)
		"belt_merger":
			_cycle_belt_merger_priority(merger_cell)
		"smelter":
			_cycle_smelter_recipe(smelter_cell)
		_:
			_mine_at_mouse()


func _nearest_power_generator_cell(position: Vector2, max_distance: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "power_generator":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _nearest_orbital_launch_pad(position: Vector2, max_distance: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "orbital_launch_pad":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _nearest_storage_depot(position: Vector2, max_distance: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "storage_depot":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _nearest_belt_splitter_cell(position: Vector2, max_distance: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "belt_splitter":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _nearest_belt_merger_cell(position: Vector2, max_distance: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "belt_merger":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _nearest_smelter_cell(position: Vector2, max_distance: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "smelter":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _cycle_smelter_recipe(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "smelter":
		return
	var smelter: Dictionary = buildings[cell]
	var recipe_mode := _normalize_smelter_recipe_mode(smelter.get("smelter_recipe_mode", "automatic"))
	var recipe_index := SMELTER_RECIPE_MODES.find(recipe_mode)
	recipe_mode = SMELTER_RECIPE_MODES[(recipe_index + 1) % SMELTER_RECIPE_MODES.size()]
	smelter["smelter_recipe_mode"] = recipe_mode
	smelter["timer"] = 0.0
	buildings[cell] = smelter
	status_message = "Fundidora agora em modo %s." % _smelter_recipe_mode_name(recipe_mode)
	queue_redraw()


func _cycle_belt_merger_priority(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "belt_merger":
		return
	var merger: Dictionary = buildings[cell]
	var input_priority := clampi(int(merger.get("merger_input_priority", 0)), 0, 2)
	input_priority = (input_priority + 1) % 3
	merger["merger_input_priority"] = input_priority
	buildings[cell] = merger
	status_message = "Combinador agora %s." % _merger_priority_label(input_priority)
	queue_redraw()


func _configure_belt_splitter_filter(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "belt_splitter":
		return
	var splitter: Dictionary = buildings[cell]
	var splitter_cargo := str(splitter.get("cargo", ""))
	if not splitter_cargo.is_empty():
		status_message = "Espere o buffer do distribuidor esvaziar antes de mudar o filtro."
		return
	var splitter_direction := posmod(int(splitter.get("direction", 0)), DIRECTIONS.size())
	var input_cell := cell - DIRECTIONS[splitter_direction]
	var filter_candidate := ""
	if buildings.has(input_cell):
		var input_belt: Dictionary = buildings[input_cell]
		var input_cargo := str(input_belt.get("cargo", ""))
		if not input_cargo.is_empty():
			if not _is_belt_kind(str(input_belt.get("kind", ""))) or int(input_belt.get("direction", -1)) != splitter_direction or not STORAGE_ITEM_KINDS.has(input_cargo):
				status_message = "Ajuste o filtro com um item válido na esteira traseira alinhada."
				return
			filter_candidate = input_cargo
	var current_filter := str(splitter.get("splitter_filter_item", ""))
	if not STORAGE_ITEM_KINDS.has(current_filter):
		current_filter = ""
	if filter_candidate.is_empty() or filter_candidate == current_filter:
		splitter["splitter_filter_item"] = ""
		status_message = "Filtro do distribuidor removido; as saídas voltarão a alternar." if not current_filter.is_empty() else "O distribuidor já está sem filtro."
	else:
		splitter["splitter_filter_item"] = filter_candidate
		status_message = "Filtro definido: %s sai à esquerda; os outros itens à direita." % _item_name(filter_candidate)
	buildings[cell] = splitter
	queue_redraw()


func _collect_storage_depot(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "storage_depot":
		return
	var stored_items := _normalize_storage_buffer(buildings[cell].get("stored_items", {}))
	if stored_items.is_empty():
		status_message = "O depósito está vazio."
		return
	var total := _storage_buffer_count(stored_items)
	for item in stored_items:
		inventory[item] = int(inventory.get(item, 0)) + int(stored_items[item])
	var depot: Dictionary = buildings[cell]
	depot["stored_items"] = {}
	buildings[cell] = depot
	status_message = "Você recolheu %d itens do depósito." % total


func _cycle_storage_depot_output_filter() -> void:
	var cell := _nearest_storage_depot(player.global_position, TILE_SIZE * 1.6)
	if cell.x < 0:
		status_message = "Aproxime-se de um depósito para configurar o filtro."
		return
	var depot: Dictionary = buildings[cell]
	var stored_items := _normalize_storage_buffer(depot.get("stored_items", {}))
	var stocked_items: Array = []
	for item_variant in STORAGE_ITEM_KINDS:
		var item := str(item_variant)
		if int(stored_items.get(item, 0)) > 0:
			stocked_items.append(item)
	var current_filter := str(depot.get("storage_output_filter", ""))
	var next_filter := ""
	if stocked_items.is_empty():
		if current_filter.is_empty():
			status_message = "Guarde um item no depósito antes de configurar o filtro."
			return
	elif current_filter.is_empty():
		next_filter = str(stocked_items[0])
	else:
		var current_stock_index := stocked_items.find(current_filter)
		if current_stock_index >= 0:
			if current_stock_index + 1 < stocked_items.size():
				next_filter = str(stocked_items[current_stock_index + 1])
		else:
			next_filter = _next_stored_filter_item(stored_items, current_filter)
	depot["storage_output_filter"] = next_filter
	buildings[cell] = depot
	status_message = "Filtro do depósito removido; a saída voltou ao modo justo." if next_filter.is_empty() else "Filtro do depósito: %s." % _item_name(next_filter)
	queue_redraw()


func _next_stored_filter_item(stored_items: Dictionary, current_filter: String) -> String:
	var item_total := STORAGE_ITEM_KINDS.size()
	if item_total <= 0:
		return ""
	var current_index := STORAGE_ITEM_KINDS.find(current_filter)
	var start_index := (current_index + 1) % item_total if current_index >= 0 else 0
	for offset in range(item_total):
		var item_index := (start_index + offset) % item_total
		var item := str(STORAGE_ITEM_KINDS[item_index])
		if int(stored_items.get(item, 0)) > 0:
			return item
	return ""


func _refuel_power_generator(cell: Vector2i) -> void:
	if not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "power_generator":
		return
	var generator: Dictionary = buildings[cell]
	var charge := clampi(int(generator.get("power_charge", 0)), 0, POWER_GENERATOR_CHARGE_CAPACITY)
	var free_charge := POWER_GENERATOR_CHARGE_CAPACITY - charge
	if free_charge <= 0:
		status_message = "O gerador está com a carga cheia."
		return
	var refined_fuel := int(inventory.get("refined_fuel", 0))
	var carbon := int(inventory.get("carbon_ore", 0))
	var uranium := int(inventory.get(URANIUM_INGOT_ID, 0))
	var isotope_cells := int(inventory.get("isotope_cell", 0))
	if refined_fuel > 0 and free_charge >= REFINED_FUEL_VALUE:
		inventory["refined_fuel"] = refined_fuel - 1
		charge += REFINED_FUEL_VALUE
		status_message = "Combustível refinado abasteceu 3 unidades de carga."
	elif carbon > 0:
		inventory["carbon_ore"] = carbon - 1
		charge += 1
		status_message = "Carbono abasteceu 1 unidade de carga."
	elif refined_fuel > 0:
		inventory["refined_fuel"] = refined_fuel - 1
		charge += mini(REFINED_FUEL_VALUE, free_charge)
		status_message = "Combustível refinado completou a carga disponível."
	elif uranium > 0 and free_charge >= URANIUM_FUEL_VALUE:
		inventory[URANIUM_INGOT_ID] = uranium - 1
		charge += URANIUM_FUEL_VALUE
		status_message = "Urânio abasteceu 6 unidades de carga."
	elif isotope_cells > 0 and free_charge >= URANIUM_FUEL_VALUE:
		inventory["isotope_cell"] = isotope_cells - 1
		charge += URANIUM_FUEL_VALUE
		status_message = "Célula isotópica abasteceu 6 unidades de carga."
	elif uranium > 0 or isotope_cells > 0:
		status_message = "Urânio e célula isotópica exigem 6 cargas livres; use combustível comum antes."
		return
	else:
		status_message = "Falta carbono, combustível refinado ou urânio no inventário."
		return
	generator["power_charge"] = clampi(charge, 0, POWER_GENERATOR_CHARGE_CAPACITY)
	generator["power_timer"] = clampf(float(generator.get("power_timer", 0.0)), 0.0, POWER_GENERATOR_SECONDS_PER_CHARGE - 0.001)
	buildings[cell] = generator
	queue_redraw()


func _launch_survey_satellite(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "orbital_launch_pad":
		return
	if orbital_survey_unlocked:
		status_message = "O satélite de levantamento já está em órbita. Pressione Z para consultar o planeta."
		return
	var missing: Dictionary = {}
	for item in ORBITAL_SATELLITE_COST:
		var required := int(ORBITAL_SATELLITE_COST[item])
		var available := int(inventory.get(item, 0))
		if available < required:
			missing[item] = required - available
	if not missing.is_empty():
		status_message = "Faltam materiais para o satélite: %s." % _cost_text(missing)
		return
	for item in ORBITAL_SATELLITE_COST:
		inventory[item] = int(inventory.get(item, 0)) - int(ORBITAL_SATELLITE_COST[item])
	orbital_survey_unlocked = true
	status_message = "Satélite lançado; pressione Z para ver o planeta inteiro."
	queue_redraw()


func _nearest_farm_plot(position: Vector2, max_distance: float) -> Vector2i:
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "farm_plot":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell
