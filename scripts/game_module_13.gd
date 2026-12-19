extends "res://scripts/game_module_12.gd"

func _has_advanced_drill() -> bool:
	for building in buildings.values():
		if str(building.get("kind", "")) == "advanced_drill":
			return true
	return false


func _power_cell_before(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or (a.y == b.y and a.x < b.x)


func _is_power_consumer(kind: String) -> bool:
	return kind == "pumpjack" or kind == "refinery" or kind == "electric_drill" or kind == "heater"


func _building_needs_heat(kind: String) -> bool:
	return not ["power_generator", "power_pole", "heater"].has(kind)


func _advance_power_grid(delta: float) -> Dictionary:
	var conductor_cells: Array = []
	var generator_cells: Array = []
	var consumer_cells: Array = []
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var kind := str(buildings[cell].get("kind", ""))
		if kind == "power_generator" or kind == "power_pole":
			conductor_cells.append(cell)
			if kind == "power_generator":
				generator_cells.append(cell)
		elif _is_power_consumer(kind):
			consumer_cells.append(cell)
	conductor_cells.sort_custom(Callable(self, "_power_cell_before"))
	generator_cells.sort_custom(Callable(self, "_power_cell_before"))
	consumer_cells.sort_custom(Callable(self, "_power_cell_before"))

	var unvisited: Dictionary = {}
	for cell in conductor_cells:
		unvisited[cell] = true
	var networks: Array[Dictionary] = []
	var conductor_network_ids: Dictionary = {}
	for first_cell_variant in conductor_cells:
		var first_cell: Vector2i = first_cell_variant
		if not unvisited.has(first_cell):
			continue
		unvisited.erase(first_cell)
		var pending: Array[Vector2i] = [first_cell]
		var nodes: Array[Vector2i] = []
		var network_generators: Array[Vector2i] = []
		while not pending.is_empty():
			var current: Vector2i = pending.pop_back()
			nodes.append(current)
			if str(buildings[current].get("kind", "")) == "power_generator":
				network_generators.append(current)
			for offset_y in range(-POWER_POLE_RANGE, POWER_POLE_RANGE + 1):
				for offset_x in range(-POWER_POLE_RANGE, POWER_POLE_RANGE + 1):
					if absi(offset_x) + absi(offset_y) > POWER_POLE_RANGE:
						continue
					var neighbor := current + Vector2i(offset_x, offset_y)
					if unvisited.has(neighbor):
						unvisited.erase(neighbor)
						pending.append(neighbor)
		nodes.sort_custom(Callable(self, "_power_cell_before"))
		network_generators.sort_custom(Callable(self, "_power_cell_before"))
		var network_index := networks.size()
		for conductor_cell in nodes:
			conductor_network_ids[conductor_cell] = network_index
		networks.append({"nodes": nodes, "generators": network_generators, "consumers": []})

	power_consumer_states.clear()
	var connected_demand := 0
	for consumer_cell in consumer_cells:
		power_consumer_states[consumer_cell] = "disconnected"
		var best_network := -1
		var best_distance := POWER_CONSUMER_RANGE + 1
		for offset_y in range(-POWER_CONSUMER_RANGE, POWER_CONSUMER_RANGE + 1):
			for offset_x in range(-POWER_CONSUMER_RANGE, POWER_CONSUMER_RANGE + 1):
				var distance := absi(offset_x) + absi(offset_y)
				if distance > POWER_CONSUMER_RANGE:
					continue
				var conductor_cell: Vector2i = consumer_cell + Vector2i(offset_x, offset_y)
				if not conductor_network_ids.has(conductor_cell):
					continue
				var network_index := int(conductor_network_ids[conductor_cell])
				if distance < best_distance or (distance == best_distance and (best_network < 0 or network_index < best_network)):
					best_network = network_index
					best_distance = distance
		if best_network >= 0:
			var selected_network: Dictionary = networks[best_network]
			var consumers: Array = selected_network["consumers"]
			consumers.append(consumer_cell)
			selected_network["consumers"] = consumers
			networks[best_network] = selected_network
			power_consumer_states[consumer_cell] = "unpowered"
			connected_demand += 1

	var powered_consumers: Dictionary = {}
	var active_generators: Dictionary = {}
	var active_capacity := 0
	for network in networks:
		var network_consumers: Array = network["consumers"]
		network_consumers.sort_custom(Callable(self, "_power_cell_before"))
		var consumer_index := 0
		for generator_cell in network["generators"]:
			var generator: Dictionary = buildings[generator_cell]
			if int(generator.get("power_charge", 0)) <= 0:
				continue
			active_capacity += POWER_GENERATOR_CAPACITY
			var available_slots := POWER_GENERATOR_CAPACITY
			var supplied_consumer := false
			while available_slots > 0 and consumer_index < network_consumers.size():
				var consumer_cell: Vector2i = network_consumers[consumer_index]
				power_consumer_states[consumer_cell] = "powered"
				powered_consumers[consumer_cell] = true
				consumer_index += 1
				available_slots -= 1
				supplied_consumer = true
			if supplied_consumer:
				active_generators[generator_cell] = true

	for generator_cell in generator_cells:
		var generator: Dictionary = buildings[generator_cell]
		var charge := clampi(int(generator.get("power_charge", 0)), 0, POWER_GENERATOR_CHARGE_CAPACITY)
		var timer := clampf(float(generator.get("power_timer", 0.0)), 0.0, POWER_GENERATOR_SECONDS_PER_CHARGE - 0.001)
		if active_generators.has(generator_cell) and charge > 0:
			timer += maxf(0.0, delta)
			var charges_to_burn := mini(charge, floori(timer / POWER_GENERATOR_SECONDS_PER_CHARGE))
			charge -= charges_to_burn
			timer -= float(charges_to_burn) * POWER_GENERATOR_SECONDS_PER_CHARGE
			if charge <= 0:
				timer = 0.0
		generator["power_charge"] = charge
		generator["power_timer"] = timer
		buildings[generator_cell] = generator

	var powered_count := powered_consumers.size()
	power_grid_status = {
		"capacity": active_capacity,
		"demand": connected_demand,
		"powered": powered_count,
		"unpowered": maxi(0, connected_demand - powered_count),
		"unconnected": consumer_cells.size() - connected_demand,
	}
	return powered_consumers


func _power_grid_hud_text() -> String:
	return "\nEnergia %d/%d consumidores · capacidade %d · %d sem energia · %d fora da rede" % [int(power_grid_status.get("powered", 0)), int(power_grid_status.get("demand", 0)), int(power_grid_status.get("capacity", 0)), int(power_grid_status.get("unpowered", 0)), int(power_grid_status.get("unconnected", 0))]


func _fuel_logistics_hud_text() -> String:
	var refined_fuel_on_belts := 0
	var blocked_refineries := 0
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		var kind := str(building.get("kind", ""))
		if _is_belt_kind(kind) and str(building.get("cargo", "")) == "refined_fuel":
			refined_fuel_on_belts += 1
		elif kind == "refinery" and float(building.get("timer", 0.0)) >= REFINERY_SECONDS:
			var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
			if buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", ""))) and not str(buildings[output_cell].get("cargo", "")).is_empty():
				blocked_refineries += 1
	if refined_fuel_on_belts == 0 and blocked_refineries == 0:
		return ""
	return "\nCombustível na esteira %d · refinarias aguardando saída %d" % [refined_fuel_on_belts, blocked_refineries]


func _advance_factory(delta: float) -> void:
	var powered_consumers := _advance_power_grid(delta)
	var cells: Array = buildings.keys()
	cells.sort_custom(Callable(self, "_power_cell_before"))
	for cell_variant in cells:
		var cell: Vector2i = cell_variant
		if not buildings.has(cell):
			continue
		var building: Dictionary = buildings[cell]
		var kind := str(building.get("kind", ""))
		if _building_needs_heat(kind) and _is_cold_unheated(cell):
			continue
		if _advance_factory_extraction(cell, building, kind, delta, powered_consumers):
			continue
		if _advance_factory_logistics(cell, building, kind, delta):
			continue
		_advance_factory_processing(cell, building, kind, delta)
	_advance_rail_train(delta)


func _ore_buffer_count(ore_buffer: Dictionary) -> int:
	var total := 0
	for ore_kind in ore_buffer:
		total += int(ore_buffer[ore_kind])
	return total


func _first_buffered_ore(ore_buffer: Dictionary) -> String:
	for ore_kind in ORE_KINDS:
		if int(ore_buffer.get(ore_kind, 0)) > 0:
			return ore_kind
	return ""


func _smelter_product(ore_buffer: Dictionary, mode: String = "automatic") -> String:
	match _normalize_smelter_recipe_mode(mode):
		"copper_plate":
			return "copper_plate" if int(ore_buffer.get("copper_ore", 0)) > 0 or int(ore_buffer.get("carbon_ore", 0)) > 0 else ""
		"iron_plate":
			return "iron_plate" if int(ore_buffer.get("iron_ore", 0)) > 0 else ""
		"steel_plate":
			return "steel_plate" if int(ore_buffer.get("iron_ore", 0)) > 0 and int(ore_buffer.get("carbon_ore", 0)) > 0 else ""
		"silicon_wafer":
			return "silicon_wafer" if int(ore_buffer.get("silicon_ore", 0)) > 0 else ""
		"aluminum_plate":
			return "aluminum_plate" if int(ore_buffer.get("aluminum_ore", 0)) > 0 else ""
		"nichrome_bar":
			return "nichrome_bar" if int(ore_buffer.get(NICKEL_ORE_ID, 0)) >= 2 and int(ore_buffer.get(CHROMIUM_ORE_ID, 0)) >= 2 else ""
		"bronze_bar":
			return BRONZE_BAR_ID if int(ore_buffer.get("copper_ore", 0)) >= 2 and int(ore_buffer.get(TIN_ORE_ID, 0)) >= 1 else ""
	if int(ore_buffer.get(NICKEL_ORE_ID, 0)) >= 2 and int(ore_buffer.get(CHROMIUM_ORE_ID, 0)) >= 2:
		return "nichrome_bar"
	if int(ore_buffer.get("iron_ore", 0)) > 0 and int(ore_buffer.get("carbon_ore", 0)) > 0:
		return "steel_plate"
	if int(ore_buffer.get("copper_ore", 0)) >= 2 and int(ore_buffer.get(TIN_ORE_ID, 0)) >= 1:
		return BRONZE_BAR_ID
	var ore_kind := _first_buffered_ore(ore_buffer)
	return str(ORE_TO_PLATE.get(ore_kind, ""))


func _smelter_input_ores(ore_buffer: Dictionary, product_kind: String) -> Array:
	match product_kind:
		"nichrome_bar":
			return [NICKEL_ORE_ID, NICKEL_ORE_ID, CHROMIUM_ORE_ID, CHROMIUM_ORE_ID] if int(ore_buffer.get(NICKEL_ORE_ID, 0)) >= 2 and int(ore_buffer.get(CHROMIUM_ORE_ID, 0)) >= 2 else []
		"bronze_bar":
			return ["copper_ore", "copper_ore", TIN_ORE_ID] if int(ore_buffer.get("copper_ore", 0)) >= 2 and int(ore_buffer.get(TIN_ORE_ID, 0)) >= 1 else []
		"steel_plate":
			return ["iron_ore", "carbon_ore"] if int(ore_buffer.get("iron_ore", 0)) > 0 and int(ore_buffer.get("carbon_ore", 0)) > 0 else []
		"iron_plate":
			return ["iron_ore"] if int(ore_buffer.get("iron_ore", 0)) > 0 else []
		"copper_plate":
			if int(ore_buffer.get("copper_ore", 0)) > 0:
				return ["copper_ore"]
			return ["carbon_ore"] if int(ore_buffer.get("carbon_ore", 0)) > 0 else []
		"silicon_wafer":
			return ["silicon_ore"] if int(ore_buffer.get("silicon_ore", 0)) > 0 else []
		"aluminum_plate":
			return ["aluminum_ore"] if int(ore_buffer.get("aluminum_ore", 0)) > 0 else []
	for ore_kind in ORE_KINDS:
		if str(ORE_TO_PLATE.get(ore_kind, "")) == product_kind and int(ore_buffer.get(ore_kind, 0)) > 0:
			return [ore_kind]
	return []


func _normalize_smelter_recipe_mode(value: Variant) -> String:
	var mode := str(value)
	return mode if SMELTER_RECIPE_MODES.has(mode) else "automatic"


func _smelter_recipe_mode_name(mode: String) -> String:
	match _normalize_smelter_recipe_mode(mode):
		"copper_plate":
			return "Chapa de cobre"
		"iron_plate":
			return "Chapa de ferro"
		"steel_plate":
			return "Aço"
		"silicon_wafer":
			return "Wafer de silício"
		"aluminum_plate":
			return "Placa de alumínio"
		"nichrome_bar":
			return "Liga de níquel-cromo"
		"bronze_bar":
			return "Bronze"
	return "Automático"


func _smelter_recipe_badge_text(mode: String) -> String:
	match _normalize_smelter_recipe_mode(mode):
		"copper_plate":
			return "Cu"
		"iron_plate":
			return "Fe"
		"steel_plate":
			return "AÇO"
		"silicon_wafer":
			return "Si"
		"aluminum_plate":
			return "Al"
		"nichrome_bar":
			return "NiCr"
		"bronze_bar":
			return "BR"
	return "AUTO"


func _smelter_recipe_badge_rect(tile_rect: Rect2, output_direction: Vector2i) -> Rect2:
	var badge_position := tile_rect.position + Vector2((tile_rect.size.x - 20.0) * 0.5, 2.0)
	if output_direction.y < 0:
		badge_position.y = tile_rect.position.y + tile_rect.size.y - 12.0
	return Rect2(badge_position, Vector2(20.0, 10.0))


func _normalize_circuit_input_buffer(value: Variant) -> Dictionary:
	var input_buffer: Dictionary = {}
	if not value is Dictionary:
		return input_buffer
	var copper_wire_count := clampi(int(value.get("copper_wire", 0)), 0, 2)
	var nickel_wire_count := clampi(int(value.get("nickel_wire", 0)), 0, 2 - copper_wire_count)
	var plate_count := clampi(int(value.get("iron_plate", 0)), 0, 1)
	if copper_wire_count > 0:
		input_buffer["copper_wire"] = copper_wire_count
	if nickel_wire_count > 0:
		input_buffer["nickel_wire"] = nickel_wire_count
	if plate_count > 0:
		input_buffer["iron_plate"] = plate_count
	return input_buffer


func _circuit_wire_count(input_buffer: Dictionary) -> int:
	return maxi(0, int(input_buffer.get("copper_wire", 0))) + maxi(0, int(input_buffer.get("nickel_wire", 0)))


func _circuit_recipe_ready(input_buffer: Dictionary) -> bool:
	return _circuit_wire_count(input_buffer) >= 2 and int(input_buffer.get("iron_plate", 0)) >= 1


func _splitter_output_directions(direction: int) -> Array[int]:
	var forward := posmod(direction, DIRECTIONS.size())
	return [posmod(forward - 1, DIRECTIONS.size()), posmod(forward + 1, DIRECTIONS.size())]


func _is_belt_kind(kind: String) -> bool:
	return kind == "belt" or kind == "fast_belt"


func _merger_input_directions(direction: int) -> Array[int]:
	var forward := posmod(direction, DIRECTIONS.size())
	return [posmod(forward - 1, DIRECTIONS.size()), posmod(forward + 1, DIRECTIONS.size())]


func _is_crossing_flow_direction(direction: int, horizontal: bool) -> bool:
	var flow: Vector2i = DIRECTIONS[posmod(direction, DIRECTIONS.size())]
	return flow.y == 0 if horizontal else flow.x == 0


func _advance_belt_crossing_channel(cell: Vector2i, building: Dictionary, cargo_key: String, direction_key: String, next_input_key: String, input_directions: Array) -> void:
	var crossing_cargo := str(building.get(cargo_key, ""))
	var next_input := clampi(int(building.get(next_input_key, 0)), 0, 1)
	var horizontal := cargo_key == "cross_horizontal_cargo"
	if not crossing_cargo.is_empty():
		var flow_direction := posmod(int(building.get(direction_key, 0)), DIRECTIONS.size())
		if not STORAGE_ITEM_KINDS.has(crossing_cargo) or not _is_crossing_flow_direction(flow_direction, horizontal):
			return
		var output_cell := cell + DIRECTIONS[flow_direction]
		if buildings.has(output_cell):
			var output_belt: Dictionary = buildings[output_cell]
			if _is_belt_kind(str(output_belt.get("kind", ""))) and int(output_belt.get("direction", -1)) == flow_direction and str(output_belt.get("cargo", "")).is_empty():
				output_belt["cargo"] = crossing_cargo
				output_belt["timer"] = 0.0
				buildings[output_cell] = output_belt
				building[cargo_key] = ""
		building[next_input_key] = next_input
		return

	for attempt in range(2):
		var side_index := (next_input + attempt) % 2
		var input_direction := int(input_directions[side_index])
		var input_cell := cell + DIRECTIONS[input_direction]
		if not buildings.has(input_cell):
			continue
		var input_belt: Dictionary = buildings[input_cell]
		if not _is_belt_kind(str(input_belt.get("kind", ""))) or int(input_belt.get("direction", -1)) != posmod(input_direction + 2, DIRECTIONS.size()):
			continue
		var input_cargo := str(input_belt.get("cargo", ""))
		if input_cargo.is_empty() or not STORAGE_ITEM_KINDS.has(input_cargo):
			continue
		var input_interval := FAST_BELT_SECONDS if str(input_belt.get("kind", "")) == "fast_belt" else BELT_SECONDS
		if float(input_belt.get("timer", 0.0)) < input_interval:
			continue
		building[cargo_key] = input_cargo
		building[direction_key] = posmod(input_direction + 2, DIRECTIONS.size())
		building[next_input_key] = 1 - side_index
		input_belt["cargo"] = ""
		input_belt["timer"] = 0.0
		buildings[input_cell] = input_belt
		break
	building[next_input_key] = clampi(int(building.get(next_input_key, next_input)), 0, 1)
