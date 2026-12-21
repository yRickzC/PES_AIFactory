extends "res://tests/verify_module_87.gd"


func _core58_place_shipyard_depot(game: Node, pad: Vector2i) -> Vector2i:
	var directions: Array = game.get("DIRECTIONS")
	for radius in range(1, 4):
		for dx in range(-radius, radius + 1):
			for dy in range(-radius, radius + 1):
				if absi(dx) + absi(dy) != radius:
					continue
				var cell := pad + Vector2i(dx, dy)
				if not _factory_tile_open(game, cell):
					continue
				if _place_oriented_building(game, cell, "storage_depot", directions.find(Vector2i.RIGHT)):
					return cell
	return Vector2i(-1, -1)


func _core58_ensure_belts(game: Node, panel: Control, required: int) -> bool:
	panel.call("refresh_inventory")
	var available := int((game.get("inventory") as Dictionary).get("belt", 0))
	var missing := maxi(0, required - available)
	var ready := missing == 0 or await _touch_craft_recipe(panel, "craft_belt", missing)
	if not ready:
		print("0.127 belt craft stalled: need=%d available=%d wood=%d stone=%d" % [required, available, int((game.get("inventory") as Dictionary).get("wood", 0)), int((game.get("inventory") as Dictionary).get("stone", 0))])
	return ready


func _core58_produce_circuits(game: Node, panel: Control, amount: int) -> bool:
	if amount <= 0:
		return true
	var inventory: Dictionary = game.get("inventory")
	var wire_need := maxi(0, amount * 2 - int(inventory.get("copper_wire", 0)))
	var copper_need := maxi(0, wire_need - int(inventory.get("copper_plate", 0)))
	var iron_need := maxi(0, amount - int(inventory.get("iron_plate", 0)))
	if copper_need > 0 and not await _core58_build_single_ore_stock(game, panel, "copper_ore", "copper_plate", copper_need):
		print("0.127 circuit copper stalled: needed=%d" % copper_need)
		return false
	if iron_need > 0 and not await _core58_build_single_ore_stock(game, panel, "iron_ore", "iron_plate", iron_need):
		print("0.127 circuit iron stalled: needed=%d" % iron_need)
		return false
	panel.call("refresh_inventory")
	if wire_need > 0 and not await _touch_craft_recipe(panel, "craft_wire", wire_need):
		print("0.127 circuit wire craft stalled: amount=%d" % wire_need)
		return false
	panel.call("refresh_inventory")
	var circuits_ready := await _touch_craft_recipe(panel, "craft_circuit", amount)
	if not circuits_ready:
		print("0.127 circuit craft stalled: amount=%d" % amount)
	return circuits_ready


func _core58_build_single_ore_stock(game: Node, panel: Control, ore: String, product: String, amount: int) -> bool:
	if amount <= 0:
		return true
	var inventory: Dictionary = game.get("inventory")
	var existing_target := int(inventory.get(product, 0)) + amount
	var buildings: Dictionary = game.get("buildings")
	for cell_variant in buildings:
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		if str(building.get("kind", "")) != "smelter" or str(building.get("smelter_recipe_mode", "")) != product:
			continue
		var output_cell: Vector2i = cell + (game.get("DIRECTIONS") as Array)[int(building.get("direction", 0))]
		if buildings.has(output_cell) and ["belt", "fast_belt"].has(str(buildings[output_cell].get("kind", ""))):
			continue
		if await _wait_for_count(game, product, existing_target, 6000):
			return true
		break
	panel.call("refresh_inventory")
	for cell in _core58_resource_cells(game, ore, amount):
		if await _build_single_ore_line(game, panel, cell, product, amount):
			return true
	return false


func _core58_resource_cells(game: Node, kind: String, minimum: int) -> Array[Vector2i]:
	var found: Array[Vector2i] = []
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	for cell_variant in resources:
		var cell: Vector2i = cell_variant
		var deposit: Dictionary = resources[cell]
		if str(deposit.get("kind", "")) == kind and int(deposit.get("remaining", 0)) >= minimum and not buildings.has(cell):
			found.append(cell)
	return found


func _core58_build_alloy_line(game: Node, panel: Control, product: String, first_ore: String, second_ore: String, first_per_batch: int, second_per_batch: int, batches: int) -> bool:
	if batches <= 0:
		return true
	var target_count := int((game.get("inventory") as Dictionary).get(product, 0)) + batches
	if product == "steel_plate":
		var existing_buildings: Dictionary = game.get("buildings")
		var existing_directions: Array = game.get("DIRECTIONS")
		for existing_cell_variant in existing_buildings:
			var existing_cell: Vector2i = existing_cell_variant
			var existing_building: Dictionary = existing_buildings[existing_cell]
			if str(existing_building.get("kind", "")) != "smelter" or str(existing_building.get("smelter_recipe_mode", "")) != product:
				continue
			var existing_output: Vector2i = existing_cell + existing_directions[int(existing_building.get("direction", 0))]
			if existing_buildings.has(existing_output) and ["belt", "fast_belt"].has(str(existing_buildings[existing_output].get("kind", ""))):
				continue
			if await _wait_for_count(game, product, target_count, 6000):
				return true
			break
	var first_cells := _core58_resource_cells(game, first_ore, first_per_batch * batches)
	var second_cells := _core58_resource_cells(game, second_ore, second_per_batch * batches)
	var chosen_smelter := Vector2i(-1, -1)
	var paths: Array[Array] = []
	var ore_pairs: Array[Dictionary] = []
	for first in first_cells:
		for second in second_cells:
			if first != second:
				var resources: Dictionary = game.get("resources")
				var first_stock := int(resources.get(first, {}).get("remaining", 0))
				var second_stock := int(resources.get(second, {}).get("remaining", 0))
				ore_pairs.append({"distance": absi(first.x - second.x) + absi(first.y - second.y), "stock": mini(first_stock, second_stock), "first": first, "second": second})
	ore_pairs.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["distance"]) == int(b["distance"]):
			return int(a["stock"]) > int(b["stock"])
		return int(a["distance"]) < int(b["distance"])
	)
	for pair in ore_pairs:
		var first: Vector2i = pair["first"]
		var second: Vector2i = pair["second"]
		var midpoint := Vector2i((first.x + second.x) / 2, (first.y + second.y) / 2)
		for radius in range(13):
			for dx in range(-radius, radius + 1):
				for dy in range(-radius, radius + 1):
					if radius > 0 and maxi(absi(dx), absi(dy)) != radius:
						continue
					var candidate := midpoint + Vector2i(dx, dy)
					if not _factory_tile_open(game, candidate):
						continue
					var first_path := _route_to_smelter(game, first, candidate, {})
					if first_path.is_empty():
						continue
					var reserved: Dictionary = {}
					for cell in first_path.slice(0, first_path.size() - 1):
						reserved[cell] = true
					var second_path := _route_to_smelter(game, second, candidate, reserved)
					if second_path.is_empty():
						continue
					var input_cells := {first_path[first_path.size() - 2]: true, second_path[second_path.size() - 2]: true}
					var has_output_cell := false
					for direction_variant in game.get("DIRECTIONS"):
						var output_cell: Vector2i = candidate + direction_variant
						if not input_cells.has(output_cell) and _factory_tile_open(game, output_cell):
							has_output_cell = true
							break
					if not has_output_cell:
						continue
					chosen_smelter = candidate
					paths = [first_path, second_path]
					break
				if chosen_smelter.x >= 0:
					break
			if chosen_smelter.x >= 0:
				break
		if chosen_smelter.x >= 0:
			break
	if chosen_smelter.x < 0:
		print("0.127 %s alloy layout unavailable: target=%d candidates=%d/%d cells=%s/%s" % [product, target_count, first_cells.size(), second_cells.size(), _core58_resource_cells(game, first_ore, first_per_batch), _core58_resource_cells(game, second_ore, second_per_batch)])
		return false
	var directions: Array = game.get("DIRECTIONS")
	var input_cells: Dictionary = {}
	var belt_count := 0
	for path in paths:
		input_cells[path[path.size() - 2]] = true
		belt_count += path.size() - 2
	var output_direction := -1
	for direction_index in range(directions.size()):
		var output_cell: Vector2i = chosen_smelter + directions[direction_index]
		if not input_cells.has(output_cell) and _factory_tile_open(game, output_cell):
			output_direction = direction_index
			break
	if output_direction < 0:
		print("0.127 %s no output direction: smelter=%s inputs=%s" % [product, chosen_smelter, input_cells.keys()])
		return false
	if not await _core58_ensure_belts(game, panel, belt_count):
		return false
	var mode_index := ["automatic", "copper_plate", "iron_plate", "steel_plate", "silicon_wafer", "aluminum_plate", "nichrome_bar", "bronze_bar", "spectrum_analysis", "periodic_refining"].find(product)
	if product == "bronze_bar":
		if not _build_ore_path(game, paths[1]) or not _place_oriented_building(game, chosen_smelter, "smelter", output_direction):
			return false
		for _cycle in range(mode_index):
			_interact_at_building(game, chosen_smelter)
		if not await _core58_wait_for_buffer(game, chosen_smelter, second_ore, second_per_batch, 12000, [paths[1]]):
			print("0.127 bronze tin line stalled: smelter=%s state=%s path=%s" % [chosen_smelter, (game.get("buildings") as Dictionary).get(chosen_smelter, {}), paths[1]])
			return false
		if not _build_ore_path(game, paths[0]):
			return false
		var bronze_ready := await _core58_wait_for_count(game, product, target_count, 12000, paths)
		while not bronze_ready:
			var extra_copper_added := false
			_collect_world_item(game, "wood", 120)
			_collect_world_item(game, "stone", 120)
			var extra_sources := _core58_resource_cells(game, first_ore, first_per_batch)
			extra_sources.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
				var a_distance := absi(a.x - chosen_smelter.x) + absi(a.y - chosen_smelter.y)
				var b_distance := absi(b.x - chosen_smelter.x) + absi(b.y - chosen_smelter.y)
				return a_distance < b_distance
			)
			for extra_source in extra_sources:
				var reserved: Dictionary = {}
				for existing_path in paths:
					for existing_index in range(existing_path.size() - 1):
						reserved[existing_path[existing_index]] = true
				var extra_path := _route_to_smelter(game, extra_source, chosen_smelter, reserved)
				if extra_path.is_empty() or not await _core58_ensure_belts(game, panel, extra_path.size() - 2):
					continue
				if not _build_ore_path(game, extra_path):
					continue
				paths.append(extra_path)
				extra_copper_added = true
				bronze_ready = await _core58_wait_for_count(game, product, target_count, 12000, paths)
				if bronze_ready:
					break
			if not extra_copper_added:
				break
		if not bronze_ready:
			var route_summary: Array = []
			for path in paths:
				var source: Vector2i = path[0]
				var output_belt: Vector2i = path[path.size() - 2]
				route_summary.append({"source": source, "remaining": (game.get("resources") as Dictionary).get(source, {}).get("remaining", 0), "cargo": (game.get("buildings") as Dictionary).get(output_belt, {}).get("cargo", ""), "output": output_belt})
			print("0.127 bronze copper line stalled: smelter=%s state=%s resources=%s routes=%s" % [chosen_smelter, (game.get("buildings") as Dictionary).get(chosen_smelter, {}), _core58_resource_cells(game, first_ore, first_per_batch), route_summary])
		return bronze_ready
	for path in paths:
		if not _build_ore_path(game, path):
			print("0.127 %s ore path placement failed: %s" % [product, path])
			return false
	if not _place_oriented_building(game, chosen_smelter, "smelter", output_direction):
		print("0.127 %s smelter placement failed: %s" % [product, chosen_smelter])
		return false
	for _cycle in range(mode_index):
		_interact_at_building(game, chosen_smelter)
	var produced := await _wait_for_count(game, product, target_count, 12000)
	if not produced:
		print("0.127 %s smelting stalled: buffer=%s mode=%s smelter=%s paths=%s" % [product, str((game.get("buildings") as Dictionary).get(chosen_smelter, {}).get("ore_buffer", {})), str((game.get("buildings") as Dictionary).get(chosen_smelter, {}).get("smelter_recipe_mode", "")), chosen_smelter, paths])
	return produced


func _core58_wait_for_buffer(game: Node, smelter: Vector2i, item: String, target: int, max_ticks: int, paths: Array) -> bool:
	for _tick in range(max_ticks):
		game.call("_advance_factory", 1.0)
		_core58_advance_belt_paths(game, paths)
		var building: Dictionary = (game.get("buildings") as Dictionary).get(smelter, {})
		if int((building.get("ore_buffer", {}) as Dictionary).get(item, 0)) >= target:
			return true
	return false


func _core58_wait_for_count(game: Node, item: String, target: int, max_ticks: int, paths: Array) -> bool:
	for _tick in range(max_ticks):
		game.call("_advance_factory", 1.0)
		_core58_advance_belt_paths(game, paths)
		if int((game.get("inventory") as Dictionary).get(item, 0)) >= target:
			return true
	return false


func _core58_advance_belt_paths(game: Node, paths: Array) -> void:
	var buildings: Dictionary = game.get("buildings")
	for path in paths:
		for path_index in range(path.size() - 2, 0, -1):
			var cell: Vector2i = path[path_index]
			var belt: Dictionary = buildings.get(cell, {})
			game.call("_advance_factory_logistics", cell, belt, str(belt.get("kind", "belt")), 1.0)


func _core58_build_periodic_product(game: Node, panel: Control, source: String, product: String, amount: int) -> bool:
	if amount <= 0:
		return true
	var elements: Array = game.get("periodic_elements")
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	var directions: Array = game.get("DIRECTIONS")
	var refining_smelter_cell := Vector2i(-1, -1)
	var matching_deposits := 0
	var viable_layouts := 0
	for element_variant in elements:
		var element: Dictionary = element_variant
		if str(element.get("source", "")) != source:
			continue
		var item_id := str(element.get("item_id", ""))
		for cell_variant in resources:
			var deposit_cell: Vector2i = cell_variant
			var deposit: Dictionary = resources[deposit_cell]
			if str(deposit.get("kind", "")) != item_id or int(deposit.get("remaining", 0)) < amount or buildings.has(deposit_cell):
				continue
			matching_deposits += 1
			for direction_index in range(directions.size()):
				var direction: Vector2i = directions[direction_index]
				var belt_cell := deposit_cell + direction
				var raw_smelter := deposit_cell + direction * 2
				var transfer_belt := deposit_cell + direction * 3
				var refining_smelter := deposit_cell + direction * 4
				if not _factory_tile_open(game, belt_cell) or not _factory_tile_open(game, raw_smelter) or not _factory_tile_open(game, transfer_belt) or not _factory_tile_open(game, refining_smelter):
					continue
				viable_layouts += 1
				if not await _core58_ensure_belts(game, panel, 2):
					return false
				var placed := _place_oriented_building(game, deposit_cell, "drill", direction_index)
				placed = placed and _place_oriented_building(game, belt_cell, "belt", direction_index)
				placed = placed and _place_oriented_building(game, raw_smelter, "smelter", direction_index)
				placed = placed and _place_oriented_building(game, transfer_belt, "belt", direction_index)
				placed = placed and _place_oriented_building(game, refining_smelter, "smelter", direction_index)
				if not placed:
					printerr("0.127 periodic machine placement failed: %s" % product)
					return false
				refining_smelter_cell = refining_smelter
				break
			if refining_smelter_cell.x >= 0:
				break
		if refining_smelter_cell.x >= 0:
			break
	if refining_smelter_cell.x < 0:
		print("0.127 periodic layout unavailable: source=%s product=%s deposits=%d lines=%d" % [source, product, matching_deposits, viable_layouts])
		return false
	for _cycle in range(9):
		_interact_at_building(game, refining_smelter_cell)
	return await _wait_for_count(game, product, amount, 12000)


func _core58_produce_trip_fuel(game: Node, required: int) -> bool:
	var inventory: Dictionary = game.get("inventory")
	if required <= 0:
		return true
	var buildings: Dictionary = game.get("buildings")
	var generators: Array[Vector2i] = []
	for cell_variant in buildings:
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) == "power_generator":
			generators.append(cell)
	for attempt in range(6):
		if int(inventory.get("refined_fuel", 0)) >= required:
			return true
		if generators.is_empty():
			break
		var generator_cell := generators[0]
		if int((game.get("buildings") as Dictionary)[generator_cell].get("power_charge", 0)) <= 0:
			if not _refuel_generator_from_world(game, generator_cell):
				break
		for _tick in range(3000):
			game.call("_advance_factory", 0.1)
			if int(inventory.get("refined_fuel", 0)) >= required:
				return true
	return int(inventory.get("refined_fuel", 0)) >= required
