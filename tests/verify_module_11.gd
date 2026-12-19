extends "res://tests/verify_module_10.gd"

func _crude_deposit_snapshot(game: Node) -> Dictionary:
	var snapshot: Dictionary = {}
	var resources: Dictionary = game.get("resources")
	for cell_variant in resources:
		var cell: Vector2i = cell_variant
		var deposit: Dictionary = resources[cell]
		if str(deposit.get("kind", "")) == "crude_oil":
			snapshot[cell] = int(deposit.get("remaining", 0))
	return snapshot


func _find_generator_covering_consumers(game: Node, first_consumer: Vector2i, second_consumer: Vector2i) -> Vector2i:
	var terrain: Dictionary = game.get("terrain")
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	var min_x := maxi(0, mini(first_consumer.x, second_consumer.x) - 2)
	var max_x := mini(79, maxi(first_consumer.x, second_consumer.x) + 2)
	var min_y := maxi(0, mini(first_consumer.y, second_consumer.y) - 2)
	var max_y := mini(79, maxi(first_consumer.y, second_consumer.y) + 2)
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var candidate := Vector2i(x, y)
			var first_distance := absi(candidate.x - first_consumer.x) + absi(candidate.y - first_consumer.y)
			var second_distance := absi(candidate.x - second_consumer.x) + absi(candidate.y - second_consumer.y)
			if first_distance > 2 or second_distance > 2 or buildings.has(candidate) or int(terrain.get(candidate, 1)) == 1:
				continue
			if resources.has(candidate) and int(resources[candidate].get("remaining", 0)) > 0:
				continue
			return candidate
	return Vector2i(-1, -1)


func _verify_power_grid(game: Node) -> bool:
	var generator_one := Vector2i(10, 10)
	var first_pole := Vector2i(14, 10)
	var second_pole := Vector2i(18, 10)
	var second_generator := Vector2i(18, 8)
	var first_consumer := Vector2i(19, 9)
	var second_consumer := Vector2i(20, 10)
	var third_consumer := Vector2i(18, 12)
	var distant_consumer := Vector2i(25, 10)
	var buildings: Dictionary = {
		generator_one: {"kind": "power_generator", "power_charge": 6, "power_timer": 7.25},
		first_pole: {"kind": "power_pole"},
		second_pole: {"kind": "power_pole"},
	}
	game.set("buildings", buildings)
	game.call("_advance_power_grid", 120.0)
	buildings = game.get("buildings")
	if not _expect(int(buildings[generator_one].get("power_charge", -1)) == 6 and is_equal_approx(float(buildings[generator_one].get("power_timer", -1.0)), 7.25), "A connected generator should retain all fuel and timer while no consumer draws power."):
		return false
	buildings[first_consumer] = {"kind": "pumpjack"}
	buildings[second_consumer] = {"kind": "refinery"}
	buildings[third_consumer] = {"kind": "pumpjack"}
	buildings[distant_consumer] = {"kind": "refinery"}
	game.set("buildings", buildings)
	var powered: Dictionary = game.call("_advance_power_grid", 0.0)
	var status: Dictionary = game.get("power_grid_status")
	var states: Dictionary = game.get("power_consumer_states")
	if not _expect(powered.size() == 2 and powered.has(first_consumer) and powered.has(second_consumer) and not powered.has(third_consumer) and int(status.get("capacity", -1)) == 2 and int(status.get("demand", -1)) == 3 and int(status.get("unpowered", -1)) == 1 and int(status.get("unconnected", -1)) == 1 and str(states.get(distant_consumer, "")) == "disconnected", "Four-tile poles should extend reach, consumers should stop at two tiles, and overload order should be stable."):
		return false
	buildings[second_generator] = {"kind": "power_generator", "power_charge": 6, "power_timer": 0.0}
	game.set("buildings", buildings)
	powered = game.call("_advance_power_grid", 60.0)
	buildings = game.get("buildings")
	status = game.get("power_grid_status")
	if not _expect(powered.size() == 3 and int(status.get("capacity", -1)) == 4 and int(buildings[generator_one].get("power_charge", -1)) == 5 and int(buildings[second_generator].get("power_charge", -1)) == 5 and is_equal_approx(float(buildings[generator_one].get("power_timer", -1.0)), 7.25), "Connected generators should add capacity and burn one charge per active minute."):
		return false
	buildings.erase(first_pole)
	game.set("buildings", buildings)
	powered = game.call("_advance_power_grid", 0.0)
	status = game.get("power_grid_status")
	if not _expect(powered.size() == 2 and int(status.get("unpowered", -1)) == 1, "Removing a linking pole should split the grid and reduce supplied consumers."):
		return false
	buildings.erase(second_generator)
	game.set("buildings", buildings)
	powered = game.call("_advance_power_grid", 0.0)
	status = game.get("power_grid_status")
	if not _expect(powered.is_empty() and int(status.get("unpowered", -1)) == 3 and int(status.get("unconnected", -1)) == 1, "A conductor network without a charged generator should leave connected machines unpowered."):
		return false
	return true


func _verify_fuel_belt_logistics(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and south >= 0, "Fuel logistics should use the established cardinal belt directions."):
		return false
	var refinery_cell := Vector2i(10, 10)
	var belt_cell := Vector2i(11, 10)
	var generator_cell := Vector2i(12, 10)
	var biomes: Dictionary = game.get("biomes")
	for y in range(8, 13):
		for x in range(8, 15):
			biomes[Vector2i(x, y)] = "forest"
	game.set("biomes", biomes)
	var refinery := _test_factory_building("refinery", east)
	refinery["timer"] = 5.5
	var belt := _test_factory_building("belt", east)
	var generator := _test_factory_building("power_generator")
	generator["power_charge"] = 3
	var buildings: Dictionary = {refinery_cell: refinery, belt_cell: belt, generator_cell: generator}
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["crude_oil"] = 4
	inventory["refined_fuel"] = 0
	game.set("buildings", buildings)
	game.set("inventory", inventory)
	game.call("_advance_factory", 0.5)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "refined_fuel" and int(inventory.get("crude_oil", -1)) == 2 and int(inventory.get("refined_fuel", -1)) == 0 and is_equal_approx(float(buildings[refinery_cell].get("timer", -1.0)), 0.0), "A refinery with a directed empty belt should send exactly one refined fuel without duplicating its inventory output."):
		return false
	var logistics_hud := str(game.call("_fuel_logistics_hud_text"))
	if not _expect(logistics_hud.contains("Combustível na esteira 1") and logistics_hud.contains("refinarias aguardando saída 0"), "The fuel logistics HUD should report refined fuel moving on a belt."):
		return false
	game.call("_advance_factory", 0.2)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "" and int(buildings[generator_cell].get("power_charge", -1)) == 6, "A belt should load refined fuel into a generator when all three charge units fit."):
		return false

	refinery = _test_factory_building("refinery", east)
	refinery["timer"] = 5.5
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 3
	buildings = {refinery_cell: refinery, generator_cell: generator}
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["crude_oil"] = 2
	inventory["refined_fuel"] = 0
	game.set("buildings", buildings)
	game.set("inventory", inventory)
	game.call("_advance_factory", 0.5)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("crude_oil", -1)) == 0 and int(inventory.get("refined_fuel", -1)) == 1 and is_equal_approx(float(buildings[refinery_cell].get("timer", -1.0)), 0.0), "Without an output belt, the refinery should preserve its existing inventory output behavior."):
		return false

	refinery = _test_factory_building("refinery", east)
	refinery["timer"] = 6.0
	belt = _test_factory_building("belt", east)
	belt["cargo"] = "carbon_ore"
	belt["timer"] = 0.64
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 5
	buildings = {refinery_cell: refinery, belt_cell: belt, generator_cell: generator}
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["crude_oil"] = 2
	inventory["refined_fuel"] = 0
	game.set("buildings", buildings)
	game.set("inventory", inventory)
	logistics_hud = str(game.call("_fuel_logistics_hud_text"))
	if not _expect(logistics_hud.contains("refinarias aguardando saída 1"), "The fuel logistics HUD should identify a refinery blocked by an occupied output belt."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(is_equal_approx(float(buildings[refinery_cell].get("timer", -1.0)), 6.0) and int(inventory.get("crude_oil", -1)) == 2 and int(inventory.get("refined_fuel", -1)) == 0 and str(buildings[belt_cell].get("cargo", "")) == "" and int(buildings[generator_cell].get("power_charge", -1)) == 6, "A blocked refinery should retain its completed batch until the occupied belt clears, while the belt delivers its carbon without loss."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "refined_fuel" and int(inventory.get("crude_oil", -1)) == 0 and is_equal_approx(float(buildings[refinery_cell].get("timer", -1.0)), 0.0), "The refinery should resume exactly once after its output belt becomes free."):
		return false

	belt = _test_factory_building("belt", east)
	belt["cargo"] = "refined_fuel"
	belt["timer"] = 0.64
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 4
	buildings = {belt_cell: belt, generator_cell: generator}
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "refined_fuel" and float(buildings[belt_cell].get("timer", 0.0)) >= 0.65 and int(buildings[generator_cell].get("power_charge", -1)) == 4, "A refined-fuel belt should hold its cargo when the generator has fewer than three free charge units."):
		return false
	generator = buildings[generator_cell]
	generator["power_charge"] = 3
	buildings[generator_cell] = generator
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "" and int(buildings[generator_cell].get("power_charge", -1)) == 6, "A blocked refined-fuel belt should resume once the complete charge fits."):
		return false

	belt = _test_factory_building("belt", east)
	belt["cargo"] = "carbon_ore"
	belt["timer"] = 0.64
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 5
	buildings = {belt_cell: belt, generator_cell: generator}
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "" and int(buildings[generator_cell].get("power_charge", -1)) == 6, "Carbon should use the final single free generator charge."):
		return false

	var north_belt_cell := Vector2i(12, 9)
	var west_belt_cell := Vector2i(11, 10)
	var north_belt := _test_factory_building("belt", south)
	north_belt["cargo"] = "carbon_ore"
	north_belt["timer"] = 0.64
	var west_belt := _test_factory_building("belt", east)
	west_belt["cargo"] = "carbon_ore"
	west_belt["timer"] = 0.64
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 5
	buildings = {west_belt_cell: west_belt, north_belt_cell: north_belt, generator_cell: generator}
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[north_belt_cell].get("cargo", "")) == "" and str(buildings[west_belt_cell].get("cargo", "")) == "carbon_ore" and int(buildings[generator_cell].get("power_charge", -1)) == 6, "Concurrent belts should use a stable row-major order when only one carbon charge fits."):
		return false

	refinery = _test_factory_building("refinery", east)
	refinery["timer"] = 6.0
	belt = _test_factory_building("belt", east)
	belt["cargo"] = "carbon_ore"
	belt["timer"] = 0.64
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 5
	buildings = {refinery_cell: refinery, belt_cell: belt, generator_cell: generator}
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["crude_oil"] = 2
	inventory["refined_fuel"] = 0
	game.set("buildings", buildings)
	game.set("inventory", inventory)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the blocked fuel logistics save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "Fuel logistics should persist in the current versioned save."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(belt_cell, {}).get("cargo", "")) == "carbon_ore" and is_equal_approx(float(buildings.get(belt_cell, {}).get("timer", -1.0)), 0.64) and float(buildings.get(refinery_cell, {}).get("timer", 0.0)) >= 5.99 and float(buildings.get(refinery_cell, {}).get("timer", 0.0)) < 6.0 and int(inventory.get("crude_oil", -1)) == 2 and int(buildings.get(generator_cell, {}).get("power_charge", -1)) == 5, "Save/load should preserve a blocked belt, the refinery's near-complete progress, inputs and generator charge in v26."):
		return false
	biomes = game.get("biomes")
	for y in range(8, 13):
		for x in range(8, 15):
			biomes[Vector2i(x, y)] = "forest"
	game.set("biomes", biomes)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "" and int(buildings[generator_cell].get("power_charge", -1)) == 6 and int((game.get("inventory") as Dictionary).get("crude_oil", -1)) == 2, "A loaded blocked fuel route should let the belt feed the generator and preserve the refinery batch."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "refined_fuel" and int((game.get("inventory") as Dictionary).get("crude_oil", -1)) == 0, "A loaded refinery should finish once its saved output belt clears."):
		return false
	return true
