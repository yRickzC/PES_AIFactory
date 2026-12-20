extends "res://scripts/game_module_18.gd"

func _advance_factory_extraction(cell: Vector2i, building: Dictionary, kind: String, delta: float, powered_consumers: Dictionary) -> bool:
	if not ["drill", "advanced_drill", "electric_drill", "pumpjack", "fluid_pipe", "refinery"].has(kind):
		return false
	if kind == "drill" or kind == "advanced_drill":
		building["timer"] = float(building.get("timer", 0.0)) + delta
		var drill_rate := 1.7 if kind == "drill" else 0.85
		if float(building["timer"]) >= drill_rate:
			var direction := DIRECTIONS[int(building.get("direction", 0))]
			var belt_cell := cell + direction
			var deposit: Dictionary = resources.get(cell, {})
			var ore_kind := str(deposit.get("kind", ""))
			if buildings.has(belt_cell) and _is_belt_kind(str(buildings[belt_cell].get("kind", ""))) and str(buildings[belt_cell].get("cargo", "")).is_empty() and ORE_KINDS.has(ore_kind) and int(deposit.get("remaining", 0)) > 0:
				deposit["remaining"] = int(deposit["remaining"]) - 1
				resources[cell] = deposit
				_mark_element_discovered(ore_kind)
				var belt: Dictionary = buildings[belt_cell]
				belt["cargo"] = ore_kind
				belt["timer"] = 0.0
				building["timer"] = 0.0
		buildings[cell] = building
	elif kind == "electric_drill":
		if not bool(powered_consumers.get(cell, false)):
			return true
		var deposit: Dictionary = resources.get(cell, {})
		var ore_kind := str(deposit.get("kind", ""))
		if not ORE_KINDS.has(ore_kind) or int(deposit.get("remaining", 0)) <= 0:
			building["timer"] = 0.0
		else:
			building["timer"] = minf(float(building.get("timer", 0.0)) + delta, ELECTRIC_DRILL_SECONDS)
			var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
			var output_ready := buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", ""))) and str(buildings[output_cell].get("cargo", "")).is_empty()
			if output_ready and float(building["timer"]) >= ELECTRIC_DRILL_SECONDS:
				deposit["remaining"] = int(deposit["remaining"]) - 1
				resources[cell] = deposit
				_mark_element_discovered(ore_kind)
				var output_belt: Dictionary = buildings[output_cell]
				output_belt["cargo"] = ore_kind
				output_belt["timer"] = 0.0
				buildings[output_cell] = output_belt
				building["timer"] = 0.0
		buildings[cell] = building
	elif kind == "pumpjack":
		if not bool(powered_consumers.get(cell, false)):
			return true
		var deposit: Dictionary = resources.get(cell, {})
		var output_cell := cell + DIRECTIONS[int(building.get("direction", 0))]
		var output_ready := buildings.has(output_cell) and str(buildings[output_cell].get("kind", "")) == "fluid_pipe" and str(buildings[output_cell].get("fluid_cargo", "")).is_empty()
		if str(deposit.get("kind", "")) == "crude_oil" and int(deposit.get("remaining", 0)) > 0:
			building["timer"] = minf(float(building.get("timer", 0.0)) + delta, PUMPJACK_SECONDS)
			if output_ready and float(building["timer"]) >= PUMPJACK_SECONDS:
				deposit["remaining"] = int(deposit["remaining"]) - 1
				resources[cell] = deposit
				var output_pipe: Dictionary = buildings[output_cell]
				output_pipe["fluid_cargo"] = "crude_oil"
				output_pipe["fluid_timer"] = 0.0
				buildings[output_cell] = output_pipe
				building["timer"] = 0.0
		else:
			building["timer"] = 0.0
		buildings[cell] = building
	elif kind == "fluid_pipe":
		var fluid_cargo := str(building.get("fluid_cargo", ""))
		if fluid_cargo.is_empty():
			building["fluid_timer"] = 0.0
		else:
			building["fluid_timer"] = minf(float(building.get("fluid_timer", 0.0)) + delta, FLUID_PIPE_SECONDS)
			if float(building["fluid_timer"]) >= FLUID_PIPE_SECONDS:
				var destination_cell := cell + DIRECTIONS[int(building.get("direction", 0))]
				if buildings.has(destination_cell):
					var destination: Dictionary = buildings[destination_cell]
					var accepted := false
					if str(destination.get("kind", "")) == "fluid_pipe" and str(destination.get("fluid_cargo", "")).is_empty():
						destination["fluid_cargo"] = fluid_cargo
						destination["fluid_timer"] = 0.0
						accepted = true
					elif str(destination.get("kind", "")) == "oil_tank" and int(destination.get("crude_oil", 0)) < OIL_TANK_CAPACITY:
						destination["crude_oil"] = int(destination.get("crude_oil", 0)) + 1
						accepted = true
					if accepted:
						buildings[destination_cell] = destination
						building["fluid_cargo"] = ""
						building["fluid_timer"] = 0.0
		buildings[cell] = building
	elif kind == "refinery":
		if not bool(powered_consumers.get(cell, false)):
			return true
		var input_tank_cell := Vector2i(-1, -1)
		for direction in DIRECTIONS:
			var tank_cell := cell + direction
			if buildings.has(tank_cell) and str(buildings[tank_cell].get("kind", "")) == "oil_tank" and int(buildings[tank_cell].get("crude_oil", 0)) >= 2:
				input_tank_cell = tank_cell
				break
		var can_refine_from_tank := input_tank_cell.x >= 0
		var can_refine_from_inventory := int(inventory.get("crude_oil", 0)) >= 2
		if can_refine_from_tank or can_refine_from_inventory:
			building["timer"] = minf(float(building.get("timer", 0.0)) + delta, REFINERY_SECONDS)
			if float(building["timer"]) >= REFINERY_SECONDS:
				var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
				var has_output_belt := buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", "")))
				var output_belt: Dictionary = buildings[output_cell] if has_output_belt else {}
				var output_ready := not has_output_belt or str(output_belt.get("cargo", "")).is_empty()
				if output_ready:
					building["timer"] = 0.0
					if can_refine_from_tank and buildings.has(input_tank_cell):
						var input_tank: Dictionary = buildings[input_tank_cell]
						input_tank["crude_oil"] = int(input_tank.get("crude_oil", 0)) - 2
						buildings[input_tank_cell] = input_tank
					else:
						inventory["crude_oil"] = int(inventory.get("crude_oil", 0)) - 2
					if has_output_belt:
						output_belt["cargo"] = "refined_fuel"
						output_belt["timer"] = 0.0
						buildings[output_cell] = output_belt
					else:
						inventory["refined_fuel"] = int(inventory.get("refined_fuel", 0)) + 1
		else:
			building["timer"] = 0.0
		buildings[cell] = building
	return true
	return false


func _smelter_accepts_belt_input(smelter: Dictionary, item_id: String) -> bool:
	if _normalize_smelter_recipe_mode(smelter.get("smelter_recipe_mode", "automatic")) == "spectrum_analysis":
		return periodic_element_by_product_id.has(item_id)
	return ORE_KINDS.has(item_id)


func _advance_factory_logistics(cell: Vector2i, building: Dictionary, kind: String, delta: float) -> bool:
	if not ["belt", "fast_belt", "belt_splitter", "belt_merger", "belt_crossing", "storage_depot"].has(kind):
		return false
	if _is_belt_kind(kind):
		var cargo := str(building.get("cargo", ""))
		if cargo.is_empty():
			return true
		building["timer"] = float(building.get("timer", 0.0)) + delta
		var belt_interval := FAST_BELT_SECONDS if kind == "fast_belt" else BELT_SECONDS
		if float(building["timer"]) >= belt_interval:
			var destination_cell := cell + DIRECTIONS[int(building.get("direction", 0))]
			if buildings.has(destination_cell):
				var destination: Dictionary = buildings[destination_cell]
				if _is_belt_kind(str(destination.get("kind", ""))) and str(destination.get("cargo", "")).is_empty():
					destination["cargo"] = cargo
					destination["timer"] = 0.0
					buildings[destination_cell] = destination
					building["cargo"] = ""
					building["timer"] = 0.0
				elif str(destination.get("kind", "")) == "smelter" and _smelter_accepts_belt_input(destination, cargo):
					var ore_buffer: Dictionary = destination.get("ore_buffer", {})
					if _ore_buffer_count(ore_buffer) < 6:
						ore_buffer[cargo] = int(ore_buffer.get(cargo, 0)) + 1
						destination["ore_buffer"] = ore_buffer
						buildings[destination_cell] = destination
						building["cargo"] = ""
						building["timer"] = 0.0
				elif str(destination.get("kind", "")) == "wire_mill" and ["copper_plate", NICKEL_INGOT_ID].has(cargo) and str(destination.get("cargo", "")).is_empty() and int(destination.get("wire_output", 0)) <= 0:
					destination["cargo"] = cargo
					destination["timer"] = 0.0
					buildings[destination_cell] = destination
					building["cargo"] = ""
					building["timer"] = 0.0
				elif str(destination.get("kind", "")) == "circuit_assembler":
					var input_buffer := _normalize_circuit_input_buffer(destination.get("input_buffer", {}))
					var circuit_output := clampi(int(destination.get("circuit_output", 0)), 0, 1)
					var accepted := false
					if circuit_output <= 0 and ["copper_wire", "nickel_wire"].has(cargo) and _circuit_wire_count(input_buffer) < 2:
						input_buffer[cargo] = int(input_buffer.get(cargo, 0)) + 1
						accepted = true
					elif circuit_output <= 0 and cargo == "iron_plate" and int(input_buffer.get("iron_plate", 0)) < 1:
						input_buffer["iron_plate"] = int(input_buffer.get("iron_plate", 0)) + 1
						accepted = true
					if accepted:
						destination["input_buffer"] = input_buffer
						buildings[destination_cell] = destination
						building["cargo"] = ""
						building["timer"] = 0.0
				elif str(destination.get("kind", "")) == "belt_splitter":
					var splitter_direction := posmod(int(destination.get("direction", 0)), DIRECTIONS.size())
					var splitter_input_cell := destination_cell - DIRECTIONS[splitter_direction]
					if cell == splitter_input_cell and str(destination.get("cargo", "")).is_empty() and STORAGE_ITEM_KINDS.has(cargo):
						destination["cargo"] = cargo
						destination["splitter_next_output"] = clampi(int(destination.get("splitter_next_output", 0)), 0, 1)
						buildings[destination_cell] = destination
						building["cargo"] = ""
						building["timer"] = 0.0
				elif str(destination.get("kind", "")) == "storage_depot":
					var stored_items := _normalize_storage_buffer(destination.get("stored_items", {}))
					var storage_count := _storage_buffer_count(stored_items)
					if STORAGE_ITEM_KINDS.has(cargo) and storage_count < STORAGE_DEPOT_CAPACITY:
						stored_items[cargo] = int(stored_items.get(cargo, 0)) + 1
						destination["stored_items"] = stored_items
						buildings[destination_cell] = destination
						building["cargo"] = ""
						building["timer"] = 0.0
				elif str(destination.get("kind", "")) == "power_generator":
					var fuel_charge := 1 if cargo == "carbon_ore" else REFINED_FUEL_VALUE if cargo == "refined_fuel" else URANIUM_FUEL_VALUE if cargo in [URANIUM_INGOT_ID, "isotope_cell"] else 0
					var generator_charge := clampi(int(destination.get("power_charge", 0)), 0, POWER_GENERATOR_CHARGE_CAPACITY)
					if fuel_charge > 0 and POWER_GENERATOR_CHARGE_CAPACITY - generator_charge >= fuel_charge:
						destination["power_charge"] = generator_charge + fuel_charge
						buildings[destination_cell] = destination
						building["cargo"] = ""
						building["timer"] = 0.0
			buildings[cell] = building
	elif kind == "belt_splitter":
		var splitter_cargo := str(building.get("cargo", ""))
		var next_output := clampi(int(building.get("splitter_next_output", 0)), 0, 1)
		var splitter_filter := str(building.get("splitter_filter_item", ""))
		if not STORAGE_ITEM_KINDS.has(splitter_filter):
			splitter_filter = ""
		if not splitter_cargo.is_empty():
			var output_directions := _splitter_output_directions(int(building.get("direction", 0)))
			var output_attempts := 2 if splitter_filter.is_empty() else 1
			for attempt in range(output_attempts):
				var side_index := (next_output + attempt) % 2
				if not splitter_filter.is_empty():
					side_index = 0 if splitter_cargo == splitter_filter else 1
				var output_direction: int = output_directions[side_index]
				var output_cell := cell + DIRECTIONS[output_direction]
				if not buildings.has(output_cell):
					continue
				var output_belt: Dictionary = buildings[output_cell]
				if not _is_belt_kind(str(output_belt.get("kind", ""))) or int(output_belt.get("direction", -1)) != output_direction or not str(output_belt.get("cargo", "")).is_empty():
					continue
				output_belt["cargo"] = splitter_cargo
				output_belt["timer"] = 0.0
				buildings[output_cell] = output_belt
				building["cargo"] = ""
				if splitter_filter.is_empty():
					next_output = 1 - next_output
				break
		building["splitter_next_output"] = next_output
		building["splitter_filter_item"] = splitter_filter
		buildings[cell] = building
	elif kind == "belt_merger":
		var merger_cargo := str(building.get("cargo", ""))
		var next_input := clampi(int(building.get("merger_next_input", 0)), 0, 1)
		var merger_input_priority := clampi(int(building.get("merger_input_priority", 0)), 0, 2)
		if not merger_cargo.is_empty():
			var output_direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
			var output_cell := cell + DIRECTIONS[output_direction]
			if buildings.has(output_cell):
				var output_belt: Dictionary = buildings[output_cell]
				if _is_belt_kind(str(output_belt.get("kind", ""))) and int(output_belt.get("direction", -1)) == output_direction and str(output_belt.get("cargo", "")).is_empty():
					output_belt["cargo"] = merger_cargo
					output_belt["timer"] = 0.0
					buildings[output_cell] = output_belt
					building["cargo"] = ""
		else:
			var input_directions := _merger_input_directions(int(building.get("direction", 0)))
			var input_order: Array = [next_input, 1 - next_input]
			if merger_input_priority > 0:
				var priority_side := merger_input_priority - 1
				input_order = [priority_side, 1 - priority_side]
			for attempt in range(2):
				var side_index := int(input_order[attempt])
				var input_direction: int = input_directions[side_index]
				var input_cell := cell + DIRECTIONS[input_direction]
				if not buildings.has(input_cell):
					continue
				var input_belt: Dictionary = buildings[input_cell]
				if not _is_belt_kind(str(input_belt.get("kind", ""))) or int(input_belt.get("direction", -1)) != posmod(input_direction + 2, DIRECTIONS.size()):
					continue
				var input_cargo := str(input_belt.get("cargo", ""))
				if input_cargo.is_empty() or not STORAGE_ITEM_KINDS.has(input_cargo):
					continue
				building["cargo"] = input_cargo
				input_belt["cargo"] = ""
				input_belt["timer"] = 0.0
				buildings[input_cell] = input_belt
				if merger_input_priority == 0:
					next_input = 1 - side_index
				break
		building["merger_next_input"] = next_input
		building["merger_input_priority"] = merger_input_priority
		buildings[cell] = building
	elif kind == "belt_crossing":
		var horizontal_inputs: Array = [DIRECTIONS.find(Vector2i(-1, 0)), DIRECTIONS.find(Vector2i(1, 0))]
		var vertical_inputs: Array = [DIRECTIONS.find(Vector2i(0, -1)), DIRECTIONS.find(Vector2i(0, 1))]
		_advance_belt_crossing_channel(cell, building, "cross_horizontal_cargo", "cross_horizontal_direction", "cross_horizontal_next_input", horizontal_inputs)
		_advance_belt_crossing_channel(cell, building, "cross_vertical_cargo", "cross_vertical_direction", "cross_vertical_next_input", vertical_inputs)
		buildings[cell] = building
	elif kind == "storage_depot":
		var depot_items := _normalize_storage_buffer(building.get("stored_items", {}))
		var depot_output_direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
		var depot_output_cell := cell + DIRECTIONS[depot_output_direction]
		if buildings.has(depot_output_cell):
			var depot_output_belt: Dictionary = buildings[depot_output_cell]
			if _is_belt_kind(str(depot_output_belt.get("kind", ""))) and int(depot_output_belt.get("direction", -1)) == depot_output_direction and str(depot_output_belt.get("cargo", "")).is_empty():
				var depot_output_choice := _storage_depot_output_choice(depot_items, int(building.get("storage_output_next_item", 0)), str(building.get("storage_output_filter", "")))
				var depot_output_item := str(depot_output_choice.get("item", ""))
				if not depot_output_item.is_empty():
					depot_items[depot_output_item] = int(depot_items.get(depot_output_item, 0)) - 1
					if int(depot_items[depot_output_item]) <= 0:
						depot_items.erase(depot_output_item)
					depot_output_belt["cargo"] = depot_output_item
					depot_output_belt["timer"] = 0.0
					buildings[depot_output_cell] = depot_output_belt
					building["stored_items"] = depot_items
					building["storage_output_next_item"] = int(depot_output_choice.get("next_index", 0))
		buildings[cell] = building
	return true
	return false
