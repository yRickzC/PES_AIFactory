extends "res://tests/verify_module_82.gd"

func _verify_core_53() -> bool:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	var game: Node = MAIN_SCENE.instantiate()
	game.set("world_seed", 73123)
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var inventory: Dictionary = game.get("inventory")
	var empty_start := true
	for amount in inventory.values():
		if int(amount) != 0:
			empty_start = false
			break
	if not _expect(empty_start and (game.get("buildings") as Dictionary).is_empty(), "Update 0.122 should prove the orbital route from an empty start."):
		game.queue_free()
		return false

	var touch_ui: Node = TouchGameUIScript.new()
	root.add_child(touch_ui)
	touch_ui.call("setup", game, true)
	touch_ui.action_requested.connect(Callable(game, "_on_mobile_action"))
	touch_ui.call("toggle_inventory")
	var inventory_panel: Control = touch_ui.get("_inventory_panel")
	(inventory_panel.get("_view_toggle") as Button).emit_signal("pressed")
	var starter_mined := _collect_world_item(game, "wood", 2) and _collect_world_item(game, "stone", 2)
	var pickaxe_crafted := starter_mined and await _touch_craft_recipe(inventory_panel, "craft_pickaxe", 1)
	var bulk_materials_mined := pickaxe_crafted and _collect_world_item(game, "wood", 130) and _collect_world_item(game, "stone", 145)
	if not _expect(bulk_materials_mined, "The orbital route should use material gathered from the seeded world (wood=%d stone=%d)." % [int(inventory.get("wood", 0)), int(inventory.get("stone", 0))]):
		touch_ui.queue_free()
		game.queue_free()
		return false

	var resources: Dictionary = game.get("resources")
	var first_iron := _nearest_resource_cell(game, "iron_ore", Vector2i(40, 40))
	var steel_sources := _nearest_steel_sources(game, first_iron, Vector2i(40, 40), 23)
	var remote_iron: Vector2i = steel_sources.get("iron", Vector2i(-1, -1))
	var remote_carbon: Vector2i = steel_sources.get("carbon", Vector2i(-1, -1))
	var copper := _nearest_resource_cell(game, "copper_ore", Vector2i(40, 40))
	var aluminum := _nearest_resource_cell(game, "aluminum_ore", Vector2i(40, 40))
	var silicon := _nearest_resource_cell(game, "silicon_ore", Vector2i(40, 40))
	var steel_ready := await _build_steel_line(game, inventory_panel, remote_iron, remote_carbon, 23)
	var copper_ready := steel_ready and await _build_single_ore_line(game, inventory_panel, copper, "copper_plate", 11)
	var iron_ready := copper_ready and await _build_single_ore_line(game, inventory_panel, first_iron, "iron_plate", 24)
	var aluminum_ready := iron_ready and await _build_single_ore_line(game, inventory_panel, aluminum, "aluminum_plate", 5)
	var silicon_ready := aluminum_ready and await _build_single_ore_line(game, inventory_panel, silicon, "silicon_wafer", 2)
	if not _expect(silicon_ready, "A clean orbital route should smelt steel, copper, iron, aluminum and silicon (steel=%d copper=%d iron=%d aluminum=%d silicon=%d)." % [int(inventory.get("steel_plate", 0)), int(inventory.get("copper_plate", 0)), int(inventory.get("iron_plate", 0)), int(inventory.get("aluminum_plate", 0)), int(inventory.get("silicon_wafer", 0))]):
		touch_ui.queue_free()
		game.queue_free()
		return false

	var circuits_crafted := await _touch_craft_recipe(inventory_panel, "craft_wire", 11) and await _touch_craft_recipe(inventory_panel, "craft_circuit", 11)
	var cost_stock_ready := circuits_crafted and int(inventory.get("circuit", 0)) >= 11 and int(inventory.get("iron_plate", 0)) >= 13 and int(inventory.get("copper_plate", 0)) >= 1 and int(inventory.get("steel_plate", 0)) >= 8 and int(inventory.get("aluminum_plate", 0)) >= 5 and int(inventory.get("silicon_wafer", 0)) >= 2
	var oil_cell := _nearest_resource_cell(game, "crude_oil", Vector2i(40, 40))
	var oil_layout: Dictionary = _find_oil_layout(game, oil_cell)
	var oil_chain_built := cost_stock_ready and not oil_layout.is_empty() and _build_oil_chain(game, oil_layout)
	var fuel_ready := oil_chain_built
	if fuel_ready:
		fuel_ready = await _wait_for_count(game, "refined_fuel", 3, 1200)
	if not _expect(fuel_ready, "The orbital route should produce three refined fuel from a real oil deposit and powered refinery (fuel=%d)." % int(inventory.get("refined_fuel", 0))):
		print("0.122 oil chain failed: stock=%s key_items=%s layout=%s built=%s power=%s status=%s" % [cost_stock_ready, _orbital_test_inventory(game), oil_layout, oil_chain_built, game.get("power_grid_status"), str(game.get("status_message"))])
		touch_ui.queue_free()
		game.queue_free()
		return false

	var pad_cell := _find_open_cell(game, Vector2i(50, 40), 12)
	var pad_built := pad_cell.x >= 0 and _place_oriented_building(game, pad_cell, "orbital_launch_pad", 0)
	var prelaunch_costs := pad_built and int(inventory.get("steel_plate", 0)) >= 2 and int(inventory.get("circuit", 0)) >= 4 and int(inventory.get("aluminum_plate", 0)) >= 3 and int(inventory.get("silicon_wafer", 0)) >= 2 and int(inventory.get("refined_fuel", 0)) >= 3
	var prelaunch_saved := false
	if prelaunch_costs:
		game.call("_save_game")
		game.call("_load_game")
		inventory = game.get("inventory")
		prelaunch_saved = (game.get("buildings") as Dictionary).has(pad_cell) and int(inventory.get("circuit", 0)) == 4 and int(inventory.get("refined_fuel", 0)) == 3 and not bool(game.get("orbital_survey_unlocked"))
	var satellite_stock_before := _orbital_test_inventory(game)
	if prelaunch_saved:
		var player: Node2D = game.get_node("Player")
		player.position = _cell_center(pad_cell)
		game.call("_interact_surface_target")
	var launched_from_play := prelaunch_saved and bool(game.get("orbital_survey_unlocked"))
	inventory = game.get("inventory")
	var launch_costs_spent := launched_from_play and int(inventory.get("steel_plate", -1)) == int(satellite_stock_before.get("steel_plate", 0)) - 2 and int(inventory.get("circuit", -1)) == int(satellite_stock_before.get("circuit", 0)) - 4 and int(inventory.get("aluminum_plate", -1)) == int(satellite_stock_before.get("aluminum_plate", 0)) - 3 and int(inventory.get("silicon_wafer", -1)) == int(satellite_stock_before.get("silicon_wafer", 0)) - 2 and int(inventory.get("refined_fuel", -1)) == int(satellite_stock_before.get("refined_fuel", 0)) - 3
	if launched_from_play:
		game.call("_save_game")
		game.call("_load_game")
	var launch_survived_reload := bool(game.get("orbital_survey_unlocked")) and (game.get("buildings") as Dictionary).has(pad_cell)
	if not (prelaunch_saved and launched_from_play and launch_costs_spent and launch_survived_reload):
		print("0.122 launch checkpoint: pad=%s stock=%s pre_costs=%s saved=%s launched=%s spent=%s reload=%s status=%s items=%s" % [pad_built, cost_stock_ready, prelaunch_costs, prelaunch_saved, launched_from_play, launch_costs_spent, launch_survived_reload, str(game.get("status_message")), _orbital_test_inventory(game)])
	var route_ready := prelaunch_saved and launched_from_play and launch_costs_spent and launch_survived_reload
	if route_ready:
		game.visible = false
		touch_ui.visible = false
		game.set_process(false)
		touch_ui.set_process(false)
		check_context["empty_start_ship_route_game"] = game
		check_context["empty_start_ship_route_ui"] = touch_ui
		check_context["empty_start_ship_route_pad"] = pad_cell
		check_context["empty_start_ship_route_started_empty"] = empty_start
	else:
		touch_ui.queue_free()
		game.queue_free()
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	return _expect(route_ready, "Update 0.122 should save a crafted orbital loadout, launch through the pad interaction, spend exact costs and restore the unlocked survey (%s/%s/%s/%s)." % [prelaunch_saved, launched_from_play, launch_costs_spent, launch_survived_reload])


func _collect_world_item(game: Node, item: String, target: int) -> bool:
	var inventory: Dictionary = game.get("inventory")
	var resources: Dictionary = game.get("resources")
	var player: Node2D = game.get_node("Player")
	while int(inventory.get(item, 0)) < target:
		var candidate := Vector2i(-1, -1)
		var nearest_distance := INF
		for cell_variant in resources:
			var cell: Vector2i = cell_variant
			var deposit: Dictionary = resources[cell]
			if str(deposit.get("kind", "")) != item or int(deposit.get("remaining", 0)) <= 0:
				continue
			var distance := player.global_position.distance_to(_cell_center(cell))
			if distance < nearest_distance:
				candidate = cell
				nearest_distance = distance
		if candidate.x < 0:
			return false
		player.position = _cell_center(candidate)
		if not bool(game.call("_mine_cell", candidate)):
			return false
	return true


func _nearest_resource_cell(game: Node, kind: String, reference: Vector2i, excluded: Dictionary = {}) -> Vector2i:
	var resources: Dictionary = game.get("resources")
	var nearest := Vector2i(-1, -1)
	var nearest_distance := INF
	for cell_variant in resources:
		var cell: Vector2i = cell_variant
		var deposit: Dictionary = resources[cell]
		if excluded.has(cell) or str(deposit.get("kind", "")) != kind or int(deposit.get("remaining", 0)) <= 0:
			continue
		var distance := Vector2(cell - reference).length()
		if distance < nearest_distance:
			nearest = cell
			nearest_distance = distance
	return nearest


func _build_single_ore_line(game: Node, inventory_panel: Control, deposit: Vector2i, product: String, amount: int) -> bool:
	var layout := _find_single_line_layout(game, deposit)
	if layout.is_empty():
		return false
	var direction := int(layout["direction"])
	var belt_cell: Vector2i = layout["belt"]
	var smelter_cell: Vector2i = layout["smelter"]
	if int((game.get("inventory") as Dictionary).get("belt", 0)) < 1 and not await _touch_craft_recipe(inventory_panel, "craft_belt", 1):
		return false
	if not _place_oriented_building(game, deposit, "drill", direction) or not _place_oriented_building(game, belt_cell, "belt", direction) or not _place_oriented_building(game, smelter_cell, "smelter", direction):
		return false
	var recipe_mode := "copper_plate" if product == "copper_plate" else "iron_plate" if product == "iron_plate" else "aluminum_plate" if product == "aluminum_plate" else "silicon_wafer"
	var cycle_count := ["automatic", "copper_plate", "iron_plate", "steel_plate", "silicon_wafer", "aluminum_plate", "nichrome_bar", "bronze_bar", "spectrum_analysis", "periodic_refining"].find(recipe_mode)
	for _cycle in range(cycle_count):
		_interact_at_building(game, smelter_cell)
	return await _wait_for_count(game, product, amount, 2500)


func _find_single_line_layout(game: Node, deposit: Vector2i) -> Dictionary:
	var directions: Array = game.get("DIRECTIONS")
	for direction_index in range(directions.size()):
		var direction: Vector2i = directions[direction_index]
		var belt_cell := deposit + direction
		var smelter_cell := deposit + direction * 2
		if _factory_tile_open(game, belt_cell) and _factory_tile_open(game, smelter_cell):
			return {"direction": direction_index, "belt": belt_cell, "smelter": smelter_cell}
	return {}


func _build_steel_line(game: Node, inventory_panel: Control, iron_cell: Vector2i, carbon_cell: Vector2i, amount: int) -> bool:
	if iron_cell.x < 0 or carbon_cell.x < 0:
		print("0.122 steel sources missing: iron=%s carbon=%s" % [iron_cell, carbon_cell])
		return false
	var midpoint := Vector2i((iron_cell.x + carbon_cell.x) / 2, (iron_cell.y + carbon_cell.y) / 2)
	var chosen_smelter := Vector2i(-1, -1)
	var iron_path: Array[Vector2i] = []
	var carbon_path: Array[Vector2i] = []
	for radius in range(0, 18):
		for dx in range(-radius, radius + 1):
			for dy in range(-radius, radius + 1):
				if radius > 0 and maxi(absi(dx), absi(dy)) != radius:
					continue
				var smelter_cell := midpoint + Vector2i(dx, dy)
				if not _factory_tile_open(game, smelter_cell):
					continue
				var first_path := _route_to_smelter(game, iron_cell, smelter_cell, {})
				if first_path.is_empty():
					continue
				var reserved: Dictionary = {}
				for cell in first_path.slice(0, first_path.size() - 1):
					reserved[cell] = true
				var second_path := _route_to_smelter(game, carbon_cell, smelter_cell, reserved)
				if second_path.is_empty():
					continue
				chosen_smelter = smelter_cell
				iron_path = first_path
				carbon_path = second_path
				break
			if chosen_smelter.x >= 0:
				break
		if chosen_smelter.x >= 0:
			break
	if chosen_smelter.x < 0:
		print("0.122 steel smelter route missing: iron=%s carbon=%s" % [iron_cell, carbon_cell])
		return false
	var belt_count := iron_path.size() + carbon_path.size() - 4
	if not await _touch_craft_recipe(inventory_panel, "craft_belt", belt_count):
		print("0.122 steel belt crafting failed: belts=%d status=%s" % [belt_count, str(game.get("status_message"))])
		return false
	var output_direction := _find_smelter_output_direction(game, chosen_smelter, iron_path, carbon_path)
	if output_direction < 0 or not _build_ore_path(game, iron_path) or not _build_ore_path(game, carbon_path) or not _place_oriented_building(game, chosen_smelter, "smelter", output_direction):
		print("0.122 steel placement failed at smelter=%s iron_path=%s carbon_path=%s status=%s" % [chosen_smelter, iron_path, carbon_path, str(game.get("status_message"))])
		return false
	for _cycle in range(3):
		_interact_at_building(game, chosen_smelter)
	var produced := await _wait_for_count(game, "steel_plate", amount, 4000)
	if not produced:
		print("0.122 steel production stalled: smelter=%s iron=%s carbon=%s iron_path=%s carbon_path=%s smelter_state=%s inventory_steel=%d iron_left=%d carbon_left=%d status=%s" % [chosen_smelter, iron_cell, carbon_cell, iron_path, carbon_path, (game.get("buildings") as Dictionary).get(chosen_smelter, {}), int((game.get("inventory") as Dictionary).get("steel_plate", 0)), int((game.get("resources") as Dictionary).get(iron_cell, {}).get("remaining", 0)), int((game.get("resources") as Dictionary).get(carbon_cell, {}).get("remaining", 0)), str(game.get("status_message"))])
	return produced


func _find_smelter_output_direction(game: Node, smelter: Vector2i, first_path: Array[Vector2i], second_path: Array[Vector2i]) -> int:
	var directions: Array = game.get("DIRECTIONS")
	var input_cells: Dictionary = {first_path[first_path.size() - 2]: true, second_path[second_path.size() - 2]: true}
	for direction_index in range(directions.size()):
		var output_cell: Vector2i = smelter + directions[direction_index]
		if not input_cells.has(output_cell) and not (game.get("buildings") as Dictionary).has(output_cell):
			return direction_index
	return -1


func _nearest_steel_sources(game: Node, excluded_iron: Vector2i, reference: Vector2i, minimum_stock: int = 8) -> Dictionary:
	var resources: Dictionary = game.get("resources")
	var iron_cells: Array[Vector2i] = []
	var carbon_cells: Array[Vector2i] = []
	for cell_variant in resources:
		var cell: Vector2i = cell_variant
		var deposit: Dictionary = resources[cell]
		if int(deposit.get("remaining", 0)) < minimum_stock:
			continue
		if str(deposit.get("kind", "")) == "iron_ore" and cell != excluded_iron:
			iron_cells.append(cell)
		elif str(deposit.get("kind", "")) == "carbon_ore":
			carbon_cells.append(cell)
	var best_iron := Vector2i(-1, -1)
	var best_carbon := Vector2i(-1, -1)
	var best_score := INF
	for iron_cell in iron_cells:
		for carbon_cell in carbon_cells:
			var distance := absi(iron_cell.x - carbon_cell.x) + absi(iron_cell.y - carbon_cell.y)
			var score := float(distance) + Vector2(iron_cell - reference).length() * 0.02
			if score < best_score:
				best_score = score
				best_iron = iron_cell
				best_carbon = carbon_cell
	return {"iron": best_iron, "carbon": best_carbon}


func _route_to_smelter(game: Node, source: Vector2i, smelter: Vector2i, reserved: Dictionary) -> Array[Vector2i]:
	var directions: Array = game.get("DIRECTIONS")
	var pending: Array[Vector2i] = [source]
	var previous: Dictionary = {source: Vector2i(-1, -1)}
	var cursor := 0
	while cursor < pending.size():
		var current: Vector2i = pending[cursor]
		cursor += 1
		for direction_variant in directions:
			var next_cell: Vector2i = current + direction_variant
			if next_cell == smelter:
				if current == source:
					continue
				var path: Array[Vector2i] = [current]
				while path[0] != source:
					path.push_front(previous[path[0]])
				path.append(smelter)
				return path
			if previous.has(next_cell) or reserved.has(next_cell) or not _factory_tile_open(game, next_cell):
				continue
			previous[next_cell] = current
			pending.append(next_cell)
	return []


func _build_ore_path(game: Node, path: Array[Vector2i]) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	if path.size() < 3:
		return false
	var first_direction: Vector2i = path[1] - path[0]
	var first_index := directions.find(first_direction)
	if first_index < 0 or not _place_oriented_building(game, path[0], "drill", first_index):
		return false
	for path_index in range(1, path.size() - 1):
		var direction: Vector2i = path[path_index + 1] - path[path_index]
		var direction_index := directions.find(direction)
		if direction_index < 0 or not _place_oriented_building(game, path[path_index], "belt", direction_index):
			return false
	return true


func _find_oil_layout(game: Node, oil_cell: Vector2i) -> Dictionary:
	if oil_cell.x < 0:
		return {}
	var directions: Array = game.get("DIRECTIONS")
	for direction_index in range(directions.size()):
		var direction: Vector2i = directions[direction_index]
		var pipe_cell := oil_cell + direction
		var tank_cell := pipe_cell + direction
		for side_variant in directions:
			var side: Vector2i = side_variant
			if side == direction or side == -direction:
				continue
			var refinery_cell := tank_cell + side
			for generator_offset in directions:
				var generator_cell: Vector2i = oil_cell + generator_offset
				if generator_cell == pipe_cell or generator_cell == tank_cell or generator_cell == refinery_cell:
					continue
				if _factory_tile_open(game, pipe_cell) and _factory_tile_open(game, tank_cell) and _factory_tile_open(game, refinery_cell) and _factory_tile_open(game, generator_cell) and absi(generator_cell.x - refinery_cell.x) + absi(generator_cell.y - refinery_cell.y) <= 2:
					return {"pump": oil_cell, "pump_direction": direction_index, "pipe": pipe_cell, "pipe_direction": direction_index, "tank": tank_cell, "refinery": refinery_cell, "generator": generator_cell}
	return {}


func _build_oil_chain(game: Node, layout: Dictionary) -> bool:
	return _place_oriented_building(game, layout["pump"], "pumpjack", int(layout["pump_direction"])) and _place_oriented_building(game, layout["pipe"], "fluid_pipe", int(layout["pipe_direction"])) and _place_oriented_building(game, layout["tank"], "oil_tank", 0) and _place_oriented_building(game, layout["refinery"], "refinery", 0) and _place_oriented_building(game, layout["generator"], "power_generator", 0) and _refuel_generator_from_world(game, layout["generator"])


func _refuel_generator_from_world(game: Node, generator_cell: Vector2i) -> bool:
	var inventory: Dictionary = game.get("inventory")
	if int(inventory.get("carbon_ore", 0)) <= 0 and not _collect_world_item(game, "carbon_ore", 1):
		return false
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(generator_cell)
	game.call("_interact_surface_target")
	return int((game.get("buildings") as Dictionary).get(generator_cell, {}).get("power_charge", 0)) > 0


func _place_oriented_building(game: Node, cell: Vector2i, kind: String, direction_index: int) -> bool:
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(cell)
	game.set("selected_building", kind)
	game.set("direction_index", direction_index)
	game.call("_place_building", cell)
	return (game.get("buildings") as Dictionary).has(cell)


func _interact_at_building(game: Node, cell: Vector2i) -> void:
	(game.get_node("Player") as Node2D).position = _cell_center(cell)
	game.call("_interact_surface_target")


func _find_open_cell(game: Node, origin: Vector2i, radius: int) -> Vector2i:
	for distance in range(radius + 1):
		for dx in range(-distance, distance + 1):
			for dy in range(-distance, distance + 1):
				if maxi(absi(dx), absi(dy)) != distance:
					continue
				var cell := origin + Vector2i(dx, dy)
				if _factory_tile_open(game, cell):
					return cell
	return Vector2i(-1, -1)


func _factory_tile_open(game: Node, cell: Vector2i) -> bool:
	var world_size := int(game.get("WORLD_SIZE"))
	if cell.x < 0 or cell.y < 0 or cell.x >= world_size or cell.y >= world_size:
		return false
	var terrain: Dictionary = game.get("terrain")
	var terrain_id := int(terrain.get(cell, game.get("TERRAIN_WATER")))
	if terrain_id == int(game.get("TERRAIN_WATER")) or terrain_id == int(game.get("TERRAIN_LAVA")):
		return false
	return not (game.get("resources") as Dictionary).has(cell) and not (game.get("buildings") as Dictionary).has(cell) and not (game.get("city_buildings") as Dictionary).has(cell) and not (game.get("village_buildings") as Dictionary).has(cell)


func _orbital_test_inventory(game: Node) -> Dictionary:
	var inventory: Dictionary = game.get("inventory")
	var result: Dictionary = {}
	for item in ["iron_plate", "copper_plate", "copper_wire", "circuit", "steel_plate", "aluminum_plate", "silicon_wafer", "refined_fuel"]:
		result[item] = int(inventory.get(item, 0))
	return result
