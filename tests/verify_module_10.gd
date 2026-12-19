extends "res://tests/verify_module_09.gd"

func _verify_oil_industry(game: Node) -> bool:
	var test_seed := 93017
	game.set("world_seed", test_seed)
	game.call("_generate_world")
	var first_snapshot := _crude_deposit_snapshot(game)
	if not _expect(not first_snapshot.is_empty(), "A seeded surface should always contain an accessible crude-oil field."):
		return false
	game.call("_generate_world")
	if not _expect(_crude_deposit_snapshot(game) == first_snapshot, "The same seed should reproduce every crude-oil deposit and reserve."):
		return false
	var first_oil_cell := _first_crude_deposit_cell(game)
	var varied_oil_positions: Dictionary = {first_oil_cell: true}
	for seed_offset in range(1, 9):
		game.set("world_seed", test_seed + seed_offset)
		game.call("_generate_world")
		var varied_cell := _first_crude_deposit_cell(game)
		if varied_cell.x >= 0:
			varied_oil_positions[varied_cell] = true
	if not _expect(varied_oil_positions.size() > 1, "Different world seeds should move the guaranteed oil field."):
		return false
	game.set("world_seed", test_seed)
	game.call("_generate_world")
	first_oil_cell = _first_crude_deposit_cell(game)
	var resources: Dictionary = game.get("resources")
	var oil_deposit: Dictionary = resources[first_oil_cell]
	var oil_remaining := int(oil_deposit.get("remaining", 0))
	game.set("current_layer", "surface")
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(first_oil_cell)
	if not _expect(not bool(game.call("_mine_cell", first_oil_cell)) and int((game.get("resources") as Dictionary)[first_oil_cell].get("remaining", 0)) == oil_remaining, "Hand mining must not remove petroleum from the deposit."):
		return false

	var directions: Array = game.get("DIRECTIONS")
	var lane: Dictionary = {}
	for direction_index_value in range(directions.size()):
		var direction: Vector2i = directions[direction_index_value]
		var pipe_cell := first_oil_cell + direction
		var tank_cell := pipe_cell + direction
		var refinery_cell := tank_cell + Vector2i(-direction.y, direction.x)
		if bool(game.call("_oil_cell_can_host_building", pipe_cell)) and bool(game.call("_oil_cell_can_host_building", tank_cell)) and bool(game.call("_oil_cell_can_host_building", refinery_cell)):
			lane = {"direction": direction_index_value, "pipe": pipe_cell, "tank": tank_cell, "refinery": refinery_cell}
			break
	if not _expect(not lane.is_empty(), "The guaranteed oil field should have a clear place for an output pipe, tank and refinery."):
		return false
	var inventory: Dictionary = game.get("inventory")
	for item in ["iron_plate", "copper_plate", "circuit", "stone"]:
		inventory[item] = 100
	game.set("inventory", inventory)
	var direction_index_value := int(lane["direction"])
	game.set("direction_index", direction_index_value)
	game.set("selected_building", "drill")
	game.call("_place_building", first_oil_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(first_oil_cell) and int((game.get("resources") as Dictionary)[first_oil_cell].get("remaining", 0)) == oil_remaining, "A regular ore drill must not install on or extract a crude-oil deposit."):
		return false
	game.set("selected_building", "fluid_pipe")
	game.call("_place_building", first_oil_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(first_oil_cell) and int((game.get("resources") as Dictionary)[first_oil_cell].get("remaining", 0)) == oil_remaining, "A pipe cannot replace or mine the crude-oil deposit."):
		return false
	game.set("selected_building", "pumpjack")
	game.call("_place_building", first_oil_cell)
	game.set("selected_building", "fluid_pipe")
	game.call("_place_building", lane["pipe"])
	game.set("selected_building", "oil_tank")
	game.call("_place_building", lane["tank"])
	game.set("selected_building", "refinery")
	game.call("_place_building", lane["refinery"])
	var pump_cell: Vector2i = first_oil_cell
	var pipe_cell: Vector2i = lane["pipe"]
	var tank_cell: Vector2i = lane["tank"]
	var refinery_cell: Vector2i = lane["refinery"]
	var buildings: Dictionary = game.get("buildings")
	if not _expect(str(buildings.get(pump_cell, {}).get("kind", "")) == "pumpjack" and str(buildings.get(pipe_cell, {}).get("kind", "")) == "fluid_pipe" and str(buildings.get(tank_cell, {}).get("kind", "")) == "oil_tank" and str(buildings.get(refinery_cell, {}).get("kind", "")) == "refinery", "The oil line should place one correctly selected building at each legal site."):
		return false
	var generator_cell := _find_generator_covering_consumers(game, pump_cell, refinery_cell)
	if not _expect(generator_cell.x >= 0, "The oil test lane should leave one free tile within power range of both machines."):
		return false
	var pump: Dictionary = buildings[pump_cell]
	var initial_refinery: Dictionary = buildings[refinery_cell]
	pump["timer"] = 1.25
	initial_refinery["timer"] = 2.5
	buildings[pump_cell] = pump
	buildings[refinery_cell] = initial_refinery
	inventory = game.get("inventory")
	inventory["crude_oil"] = 2
	game.set("inventory", inventory)
	game.set("buildings", buildings)
	game.call("_advance_factory", 1.0)
	buildings = game.get("buildings")
	resources = game.get("resources")
	inventory = game.get("inventory")
	if not _expect(int(resources[first_oil_cell].get("remaining", 0)) == oil_remaining and is_equal_approx(float(buildings[pump_cell].get("timer", -1.0)), 1.25) and is_equal_approx(float(buildings[refinery_cell].get("timer", -1.0)), 2.5) and int(inventory.get("crude_oil", -1)) == 2, "Pump and refinery should pause without power while preserving their timers and inputs."):
		return false
	game.set("selected_building", "power_generator")
	player.position = _cell_center(generator_cell)
	game.call("_place_building", generator_cell)
	buildings = game.get("buildings")
	if not _expect(str(buildings.get(generator_cell, {}).get("kind", "")) == "power_generator", "A generator should be placeable in a free surface cell."):
		return false
	inventory = game.get("inventory")
	inventory["carbon_ore"] = 1
	inventory["refined_fuel"] = 2
	game.set("inventory", inventory)
	game.call("_interact_surface_target")
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[generator_cell].get("power_charge", -1)) == 6 and int(inventory.get("refined_fuel", -1)) == 0 and int(inventory.get("carbon_ore", -1)) == 1, "E should load two refined fuels into the six-unit generator buffer without consuming carbon."):
		return false
	var generator: Dictionary = buildings[generator_cell]
	generator["power_charge"] = 5
	buildings[generator_cell] = generator
	inventory["refined_fuel"] = 1
	game.set("inventory", inventory)
	game.set("buildings", buildings)
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[generator_cell].get("power_charge", -1)) == 6 and int(inventory.get("carbon_ore", -1)) == 0 and int(inventory.get("refined_fuel", -1)) == 1, "Carbon should be preferred when only one generator charge remains."):
		return false
	generator = buildings[generator_cell]
	generator["power_charge"] = 5
	buildings[generator_cell] = generator
	inventory["carbon_ore"] = 0
	game.set("inventory", inventory)
	game.set("buildings", buildings)
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[generator_cell].get("power_charge", -1)) == 6 and int(inventory.get("refined_fuel", -1)) == 0, "Refined fuel should finish the final generator slot when carbon is unavailable."):
		return false
	var powered_oil_consumers: Dictionary = game.call("_advance_power_grid", 0.0)
	if not _expect(powered_oil_consumers.has(pump_cell) and powered_oil_consumers.has(refinery_cell), "One nearby generator should directly power the pump and refinery."):
		return false
	var directional_pipe: Dictionary = buildings[pipe_cell]
	directional_pipe["direction"] = posmod(direction_index_value + 2, directions.size())
	buildings[pipe_cell] = directional_pipe
	game.set("buildings", buildings)
	game.call("_advance_factory", 3.0)
	buildings = game.get("buildings")
	if not _expect(str(buildings[pipe_cell].get("fluid_cargo", "")) == "crude_oil" and int(buildings[tank_cell].get("crude_oil", 0)) == 0, "A pipe facing away from the tank should retain its crude instead of moving it backward."):
		return false
	directional_pipe = buildings[pipe_cell]
	directional_pipe["direction"] = direction_index_value
	buildings[pipe_cell] = directional_pipe
	game.set("buildings", buildings)
	for _tick in range(80):
		game.call("_advance_factory", 0.25)
	resources = game.get("resources")
	inventory = game.get("inventory")
	if not _expect(int(resources[first_oil_cell].get("remaining", 0)) < oil_remaining and int(inventory.get("refined_fuel", 0)) >= 1, "The pump, pipe, tank and refinery should produce useful fuel without hand-feeding the line."):
		return false

	buildings = game.get("buildings")
	var pipe: Dictionary = buildings[pipe_cell]
	var tank: Dictionary = buildings[tank_cell]
	var refinery: Dictionary = buildings[refinery_cell]
	pipe["fluid_cargo"] = "crude_oil"
	pipe["fluid_timer"] = 0.8
	tank["crude_oil"] = 8
	refinery["timer"] = 0.0
	buildings[pipe_cell] = pipe
	buildings[tank_cell] = tank
	buildings[refinery_cell] = refinery
	game.set("buildings", buildings)
	var blocked_oil_remaining := int(resources[first_oil_cell].get("remaining", 0))
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	pipe = buildings[pipe_cell]
	tank = buildings[tank_cell]
	resources = game.get("resources")
	if not _expect(str(pipe.get("fluid_cargo", "")) == "crude_oil" and int(tank.get("crude_oil", 0)) == 8 and int(resources[first_oil_cell].get("remaining", 0)) == blocked_oil_remaining, "A full tank should block the loaded pipe without losing fluid or extracting more oil."):
		return false
	tank["crude_oil"] = 7
	buildings[tank_cell] = tank
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	if not _expect(str(buildings[pipe_cell].get("fluid_cargo", "")) == "" and int(buildings[tank_cell].get("crude_oil", 0)) == 8, "The pipe should resume and transfer exactly one unit when tank capacity becomes available."):
		return false

	pipe = buildings[pipe_cell]
	tank = buildings[tank_cell]
	pipe["fluid_cargo"] = "crude_oil"
	pipe["fluid_timer"] = 0.4
	tank["crude_oil"] = 3
	buildings[pipe_cell] = pipe
	buildings[tank_cell] = tank
	game.set("buildings", buildings)
	inventory = game.get("inventory")
	inventory["crude_oil"] = 2
	game.set("inventory", inventory)
	var generator_for_save: Dictionary = buildings[generator_cell]
	generator_for_save["power_charge"] = 4
	generator_for_save["power_timer"] = 47.5
	buildings[generator_cell] = generator_for_save
	game.set("buildings", buildings)
	resources = game.get("resources")
	var saved_oil_remaining := int(resources[first_oil_cell].get("remaining", 0))
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the oil-industry save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_generator_row: Dictionary = {}
	for row_variant in saved_payload.get("buildings", []):
		if row_variant is Dictionary and str(row_variant.get("kind", "")) == "power_generator":
			saved_generator_row = row_variant
			break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_payload.get("inventory", {}).get("crude_oil", -1)) == 2 and int(saved_payload.get("inventory", {}).get("refined_fuel", -1)) >= 1 and int(saved_generator_row.get("power_charge", -1)) == 4 and is_equal_approx(float(saved_generator_row.get("power_timer", -1.0)), 47.5), "A v26 save should persist petroleum inventory and generator charge state."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(str(buildings.get(pipe_cell, {}).get("fluid_cargo", "")) == "crude_oil" and is_equal_approx(float(buildings.get(pipe_cell, {}).get("fluid_timer", -1.0)), 0.4) and int(buildings.get(tank_cell, {}).get("crude_oil", -1)) == 3 and int(resources.get(first_oil_cell, {}).get("remaining", -1)) == saved_oil_remaining and int(buildings.get(generator_cell, {}).get("power_charge", -1)) == 4 and is_equal_approx(float(buildings.get(generator_cell, {}).get("power_timer", -1.0)), 47.5), "A v26 load should restore fluid state, the oil reserve and generator charge."):
		return false
	var invalid_v18: Dictionary = (saved_payload as Dictionary).duplicate(true)
	var invalid_inventory: Dictionary = invalid_v18.get("inventory", {}).duplicate(true)
	invalid_inventory["crude_oil"] = -4
	invalid_inventory["refined_fuel"] = -1
	invalid_v18["inventory"] = invalid_inventory
	var invalid_building_rows: Array = []
	for row_variant in invalid_v18.get("buildings", []):
		if not row_variant is Dictionary:
			continue
		var invalid_row: Dictionary = row_variant.duplicate(true)
		var invalid_kind := str(invalid_row.get("kind", ""))
		if invalid_kind == "fluid_pipe":
			invalid_row["fluid_cargo"] = "unknown_fluid"
			invalid_row["fluid_timer"] = 99.0
			invalid_row["direction"] = 99
			invalid_row["timer"] = 99.0
		elif invalid_kind == "oil_tank":
			invalid_row["crude_oil"] = 99
		elif invalid_kind == "pumpjack" or invalid_kind == "refinery":
			invalid_row["timer"] = 99.0
		elif invalid_kind == "power_generator":
			invalid_row["power_charge"] = 99
			invalid_row["power_timer"] = 99.0
		invalid_building_rows.append(invalid_row)
	invalid_v18["buildings"] = invalid_building_rows
	invalid_v18["save_version"] = CURRENT_SAVE_VERSION
	var invalid_save_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(invalid_save_file != null, "Could not create the invalid fluid save fixture."):
		return false
	invalid_save_file.store_string(JSON.stringify(invalid_v18))
	invalid_save_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(pipe_cell, {}).get("fluid_cargo", "")) == "" and int(buildings.get(pipe_cell, {}).get("direction", -1)) == 3 and is_equal_approx(float(buildings.get(pipe_cell, {}).get("fluid_timer", -1.0)), 0.0) and float(buildings.get(pipe_cell, {}).get("timer", 99.0)) <= 0.0 and float(buildings.get(pump_cell, {}).get("timer", 99.0)) < 3.0 and float(buildings.get(refinery_cell, {}).get("timer", 99.0)) < 6.0 and int(buildings.get(tank_cell, {}).get("crude_oil", -1)) == 8 and int(buildings.get(generator_cell, {}).get("power_charge", -1)) == 6 and float(buildings.get(generator_cell, {}).get("power_timer", 99.0)) < 60.0 and int(inventory.get("crude_oil", -1)) == 0 and int(inventory.get("refined_fuel", -1)) == 0, "A v26 load should clamp invalid fluid, charge, timers, direction and inventory values."):
		return false
	var legacy_v12: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v12["save_version"] = 12
	var legacy_v12_rows: Array = []
	for row_variant in legacy_v12.get("buildings", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant.duplicate(true)
		if ["power_generator", "power_pole"].has(str(row.get("kind", ""))):
			continue
		row.erase("power_charge")
		row.erase("power_timer")
		legacy_v12_rows.append(row)
	legacy_v12["buildings"] = legacy_v12_rows
	var legacy_v12_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_v12_file != null, "Could not create the version-12 power migration fixture."):
		return false
	legacy_v12_file.store_string(JSON.stringify(legacy_v12))
	legacy_v12_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings.get(pump_cell, {}).get("kind", "")) == "pumpjack" and str(buildings.get(refinery_cell, {}).get("kind", "")) == "refinery" and not buildings.has(generator_cell) and int((game.get("resources") as Dictionary).get(first_oil_cell, {}).get("remaining", 0)) == saved_oil_remaining, "A v12 migration should preserve the complete oil line without inventing power buildings."):
		return false
	var restore_save_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(restore_save_file != null, "Could not restore the valid v26 fluid fixture."):
		return false
	restore_save_file.store_string(JSON.stringify(saved_payload))
	restore_save_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	pipe = buildings[pipe_cell]
	tank = buildings[tank_cell]
	refinery = buildings[refinery_cell]
	pipe["fluid_timer"] = 0.8
	tank["crude_oil"] = 8
	refinery["timer"] = 0.0
	buildings[pipe_cell] = pipe
	buildings[tank_cell] = tank
	buildings[refinery_cell] = refinery
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	if not _expect(str(buildings[pipe_cell].get("fluid_cargo", "")) == "crude_oil" and int(buildings[tank_cell].get("crude_oil", 0)) == 8, "A loaded pipe should stay loaded while the tank is full after loading a save."):
		return false
	pipe = buildings[pipe_cell]
	tank = buildings[tank_cell]
	pipe["fluid_cargo"] = "crude_oil"
	pipe["fluid_timer"] = 0.8
	tank["crude_oil"] = 8
	buildings[pipe_cell] = pipe
	buildings[tank_cell] = tank
	game.set("buildings", buildings)
	inventory = game.get("inventory")
	var crude_before_dismantle := int(inventory.get("crude_oil", 0))
	game.call("_remove_building", pipe_cell)
	game.call("_remove_building", tank_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(pipe_cell) and not buildings.has(tank_cell) and int(inventory.get("crude_oil", 0)) == crude_before_dismantle + 9, "Dismantling a loaded pipe and tank should recover every stored unit of crude."):
		return false
	inventory["crude_oil"] = 2
	inventory["refined_fuel"] = 0
	game.set("inventory", inventory)
	refinery = buildings[refinery_cell]
	refinery["timer"] = 0.0
	buildings[refinery_cell] = refinery
	game.set("buildings", buildings)
	game.call("_advance_factory", 6.0)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("crude_oil", -1)) == 0 and int(inventory.get("refined_fuel", 0)) == 1, "The refinery should process two recovered crude units from inventory when no full tank is adjacent."):
		return false
	var legacy_v11: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v11["save_version"] = 11
	var legacy_inventory: Dictionary = legacy_v11.get("inventory", {}).duplicate(true)
	legacy_inventory.erase("crude_oil")
	legacy_inventory.erase("refined_fuel")
	legacy_v11["inventory"] = legacy_inventory
	var legacy_resources: Array = []
	for row_variant in legacy_v11.get("resources", []):
		if row_variant is Dictionary and str(row_variant.get("kind", "")) != "crude_oil":
			legacy_resources.append(row_variant)
	legacy_v11["resources"] = legacy_resources
	var legacy_buildings: Array = []
	for row_variant in legacy_v11.get("buildings", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant.duplicate(true)
		if ["pumpjack", "fluid_pipe", "oil_tank", "refinery", "power_generator", "power_pole"].has(str(row.get("kind", ""))):
			continue
		for field in ["fluid_cargo", "fluid_timer", "crude_oil", "power_charge", "power_timer"]:
			row.erase(field)
		legacy_buildings.append(row)
	legacy_v11["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not create a version-11 petroleum migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v11))
	legacy_file.close()
	game.call("_load_game")
	inventory = game.get("inventory")
	resources = game.get("resources")
	if not _expect(int(inventory.get("crude_oil", -1)) == 0 and int(inventory.get("refined_fuel", -1)) == 0 and _first_crude_deposit_cell(game).x >= 0 and not (game.get("buildings") as Dictionary).has(pipe_cell) and not (game.get("buildings") as Dictionary).has(generator_cell), "A v11 migration should seed oil deposits, zero the new items and omit future fluid and power buildings while retaining the old world."):
		return false

	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	var restored_vehicle := {"exists": true, "position": _cell_center(first_oil_cell), "fuel": 0, "fuel_timer": 0.0, "mounted": false}
	game.set("vehicle_state", restored_vehicle)
	player.position = _cell_center(first_oil_cell)
	inventory["refined_fuel"] = 1
	inventory["carbon_ore"] = 0
	game.set("inventory", inventory)
	game.call("_refuel_vehicle")
	inventory = game.get("inventory")
	if not _expect(int((game.get("vehicle_state") as Dictionary).get("fuel", 0)) == 3 and int(inventory.get("refined_fuel", -1)) == 0, "One refined-fuel item should give three points when the rastreador has room."):
		return false
	var vehicle_state: Dictionary = game.get("vehicle_state")
	vehicle_state["fuel"] = 3
	game.set("vehicle_state", vehicle_state)
	inventory["carbon_ore"] = 1
	inventory["refined_fuel"] = 1
	game.set("inventory", inventory)
	game.call("_refuel_vehicle")
	inventory = game.get("inventory")
	vehicle_state = game.get("vehicle_state")
	if not _expect(int(vehicle_state.get("fuel", 0)) == 4 and int(inventory.get("carbon_ore", -1)) == 0 and int(inventory.get("refined_fuel", -1)) == 1, "Carbon should be preferred when only one vehicle slot remains."):
		return false
	vehicle_state["fuel"] = 3
	inventory["carbon_ore"] = 0
	inventory["refined_fuel"] = 1
	game.set("vehicle_state", vehicle_state)
	game.set("inventory", inventory)
	game.call("_refuel_vehicle")
	vehicle_state = game.get("vehicle_state")
	inventory = game.get("inventory")
	if not _expect(int(vehicle_state.get("fuel", 0)) == 4 and int(inventory.get("refined_fuel", -1)) == 0, "Refined fuel should fill the last vehicle slot when carbon is unavailable without exceeding capacity."):
		return false
	return true
