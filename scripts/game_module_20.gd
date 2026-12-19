extends "res://scripts/game_module_19.gd"

func _advance_factory_processing(cell: Vector2i, building: Dictionary, kind: String, delta: float) -> bool:
	if not ["smelter", "wire_mill", "circuit_assembler", "farm_plot"].has(kind):
		return false
	if kind == "smelter":
		var ore_buffer: Dictionary = building.get("ore_buffer", {})
		var recipe_mode := _normalize_smelter_recipe_mode(building.get("smelter_recipe_mode", "automatic"))
		var product_kind := _smelter_product(ore_buffer, recipe_mode)
		if not product_kind.is_empty():
			var worker_multiplier := BLACKSMITH_SMELTER_SPEED_MULTIPLIER if not _active_smelter_worker(cell).is_empty() else 1.0
			building["timer"] = minf(float(building.get("timer", 0.0)) + delta * worker_multiplier, 2.2)
			var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
			var has_output_belt := buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", "")))
			var output_belt: Dictionary = buildings[output_cell] if has_output_belt else {}
			var output_ready := not has_output_belt or str(output_belt.get("cargo", "")).is_empty()
			if float(building["timer"]) >= 2.2 and output_ready:
				building["timer"] = 0.0
				for required_ore in _smelter_input_ores(ore_buffer, product_kind):
					ore_buffer[required_ore] = int(ore_buffer[required_ore]) - 1
					if int(ore_buffer[required_ore]) <= 0:
						ore_buffer.erase(required_ore)
				if has_output_belt:
					output_belt["cargo"] = product_kind
					output_belt["timer"] = 0.0
					buildings[output_cell] = output_belt
				else:
					inventory[product_kind] = int(inventory.get(product_kind, 0)) + 1
		else:
			building["timer"] = 0.0
		building["ore_buffer"] = ore_buffer
		buildings[cell] = building
	elif kind == "wire_mill":
		var cargo := str(building.get("cargo", ""))
		var wire_output := clampi(int(building.get("wire_output", 0)), 0, 2)
		var wire_output_kind := str(building.get("wire_output_kind", ""))
		if wire_output > 0 and not ["copper_wire", "nickel_wire"].has(wire_output_kind):
			wire_output_kind = "copper_wire"
		var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
		var has_output_belt := buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", "")))
		var output_belt: Dictionary = buildings[output_cell] if has_output_belt else {}
		if wire_output > 0:
			building["timer"] = 0.0
			if has_output_belt:
				if str(output_belt.get("cargo", "")).is_empty():
					output_belt["cargo"] = wire_output_kind
					output_belt["timer"] = 0.0
					buildings[output_cell] = output_belt
					wire_output -= 1
			else:
				inventory[wire_output_kind] = int(inventory.get(wire_output_kind, 0)) + wire_output
				wire_output = 0
			if wire_output <= 0:
				wire_output_kind = ""
		elif ["copper_plate", NICKEL_INGOT_ID].has(cargo):
			var output_wire_kind := "copper_wire" if cargo == "copper_plate" else "nickel_wire"
			building["timer"] = minf(float(building.get("timer", 0.0)) + delta, WIRE_MILL_SECONDS)
			if float(building["timer"]) >= WIRE_MILL_SECONDS:
				building["cargo"] = ""
				building["timer"] = 0.0
				if has_output_belt:
					wire_output = 2
					wire_output_kind = output_wire_kind
				else:
					inventory[output_wire_kind] = int(inventory.get(output_wire_kind, 0)) + 2
		else:
			building["timer"] = 0.0
		building["wire_output"] = wire_output
		building["wire_output_kind"] = wire_output_kind
		buildings[cell] = building
	elif kind == "circuit_assembler":
		var input_buffer := _normalize_circuit_input_buffer(building.get("input_buffer", {}))
		var circuit_output := clampi(int(building.get("circuit_output", 0)), 0, 1)
		var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
		var has_output_belt := buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", "")))
		var output_belt: Dictionary = buildings[output_cell] if has_output_belt else {}
		if circuit_output > 0:
			building["timer"] = 0.0
			if has_output_belt:
				if str(output_belt.get("cargo", "")).is_empty():
					output_belt["cargo"] = "circuit"
					output_belt["timer"] = 0.0
					buildings[output_cell] = output_belt
					circuit_output = 0
			else:
				inventory["circuit"] = int(inventory.get("circuit", 0)) + circuit_output
				circuit_output = 0
		elif _circuit_recipe_ready(input_buffer):
			building["timer"] = minf(float(building.get("timer", 0.0)) + delta, CIRCUIT_ASSEMBLER_SECONDS)
			if float(building["timer"]) >= CIRCUIT_ASSEMBLER_SECONDS:
				var copper_wires_used := mini(2, int(input_buffer.get("copper_wire", 0)))
				var nickel_wires_used := 2 - copper_wires_used
				input_buffer["copper_wire"] = int(input_buffer.get("copper_wire", 0)) - copper_wires_used
				input_buffer["nickel_wire"] = int(input_buffer.get("nickel_wire", 0)) - nickel_wires_used
				input_buffer["iron_plate"] = int(input_buffer["iron_plate"]) - 1
				input_buffer = _normalize_circuit_input_buffer(input_buffer)
				building["timer"] = 0.0
				if has_output_belt:
					if str(output_belt.get("cargo", "")).is_empty():
						output_belt["cargo"] = "circuit"
						output_belt["timer"] = 0.0
						buildings[output_cell] = output_belt
					else:
						circuit_output = 1
				else:
					inventory["circuit"] = int(inventory.get("circuit", 0)) + 1
		else:
			building["timer"] = 0.0
		building["input_buffer"] = input_buffer
		building["circuit_output"] = circuit_output
		buildings[cell] = building
	elif kind == "farm_plot":
		var crop_state := str(building.get("crop_state", "empty"))
		if not ["empty", "growing", "ripe"].has(crop_state):
			crop_state = "empty"
			building["crop_timer"] = 0.0
		if crop_state == "growing":
			var crop_timer := minf(FARM_CROP_GROW_SECONDS, float(building.get("crop_timer", 0.0)) + delta)
			building["crop_timer"] = crop_timer
			if crop_timer >= FARM_CROP_GROW_SECONDS:
				crop_state = "ripe"
				building["crop_state"] = crop_state
		var farmer := _active_farm_worker(cell)
		if crop_state == "empty" and not farmer.is_empty() and int(inventory.get("crop_seed", 0)) > 0:
			inventory["crop_seed"] = int(inventory.get("crop_seed", 0)) - 1
			building["crop_state"] = "growing"
			building["crop_timer"] = 0.0
			status_message = "%s plantou uma semente no canteiro." % str(farmer.get("name", "O fazendeiro"))
		elif crop_state == "ripe" and not farmer.is_empty():
			inventory["field_food"] = int(inventory.get("field_food", 0)) + 2
			inventory["crop_seed"] = int(inventory.get("crop_seed", 0)) + 1
			building["crop_state"] = "empty"
			building["crop_timer"] = 0.0
			status_message = "%s colheu duas frutas solares e guardou uma semente." % str(farmer.get("name", "O fazendeiro"))
		buildings[cell] = building
	return true
	return false
