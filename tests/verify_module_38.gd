extends "res://tests/verify_module_37.gd"


func _verify_core_08() -> bool:
	return await _verify_update_061()


func _verify_update_061() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var uranium_ore := "element_092_u_ore"
	var uranium_ingot := str(game.get("URANIUM_INGOT_ID"))
	var buffer: Dictionary = {uranium_ore: 1}
	var product := str(game.call("_smelter_product", buffer, "automatic"))
	var consumed_ores: Array = game.call("_smelter_input_ores", buffer, product)
	if not _expect(product == uranium_ingot and consumed_ores == [uranium_ore], "The periodic uranium ore should yield its existing ingot product in the automatic smelter."):
		game.queue_free()
		return false
	var storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	var inventory: Dictionary = game.get("inventory")
	if not _expect(storage_kinds.has(uranium_ingot) and inventory.has(uranium_ingot), "The uranium ingot should work with existing storage and inventory data."):
		game.queue_free()
		return false
	var generator_cell := Vector2i(14, 12)
	var generator := _test_factory_building("power_generator")
	generator["power_charge"] = 0
	generator["power_timer"] = 0.0
	game.set("buildings", {generator_cell: generator})
	inventory[uranium_ingot] = 1
	inventory["refined_fuel"] = 1
	inventory["carbon_ore"] = 1
	game.set("inventory", inventory)
	game.call("_refuel_power_generator", generator_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[generator_cell].get("power_charge", 0)) == 3 and int(inventory.get("refined_fuel", -1)) == 0 and int(inventory.get("carbon_ore", -1)) == 1 and int(inventory.get(uranium_ingot, -1)) == 1, "Manual fueling should preserve the existing refined-fuel priority before uranium."):
		game.queue_free()
		return false
	game.call("_refuel_power_generator", generator_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[generator_cell].get("power_charge", 0)) == 4 and int(inventory.get("carbon_ore", -1)) == 0 and int(inventory.get(uranium_ingot, -1)) == 1, "Manual fueling should preserve carbon as the common one-charge option."):
		game.queue_free()
		return false
	game.call("_refuel_power_generator", generator_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[generator_cell].get("power_charge", 0)) == 4 and int(inventory.get(uranium_ingot, -1)) == 1 and str(game.get("status_message")).contains("6 cargas livres"), "Manual uranium fueling should wait and explain rather than consume an ingot with fewer than six free charges."):
		game.queue_free()
		return false
	var empty_generator: Dictionary = buildings[generator_cell]
	empty_generator["power_charge"] = 0
	buildings[generator_cell] = empty_generator
	game.set("buildings", buildings)
	game.call("_refuel_power_generator", generator_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[generator_cell].get("power_charge", 0)) == 6 and int(inventory.get(uranium_ingot, -1)) == 0, "One uranium ingot should fill the generator's six-charge capacity without overflow."):
		game.queue_free()
		return false
	inventory[uranium_ingot] = 1
	var saved_generator: Dictionary = buildings[generator_cell]
	saved_generator["power_charge"] = 2
	buildings[generator_cell] = saved_generator
	game.set("inventory", inventory)
	game.set("buildings", buildings)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var payload: Variant = JSON.parse_string(save_file.get_as_text()) if save_file != null else null
	if save_file != null:
		save_file.close()
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "Uranium fuel should persist alongside the current save schema."):
		game.queue_free()
		return false
	inventory[uranium_ingot] = 0
	game.set("inventory", inventory)
	game.set("buildings", {})
	game.call("_load_game")
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(int(inventory.get(uranium_ingot, -1)) == 1 and int(buildings[generator_cell].get("power_charge", -1)) == 2, "The uranium ingot and generator charge should persist in the current save."):
		game.queue_free()
		return false
	var belt_cell := Vector2i(10, 10)
	var belt := _test_factory_building("belt", 0)
	belt["cargo"] = uranium_ingot
	belt["timer"] = 0.64
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 1
	generator["power_timer"] = 0.0
	game.set("buildings", {belt_cell: belt, belt_cell + Vector2i.RIGHT: generator})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == uranium_ingot and int(buildings[belt_cell + Vector2i.RIGHT].get("power_charge", 0)) == 1, "The belt should retain a uranium ingot until six generator charges are free."):
		game.queue_free()
		return false
	belt = buildings[belt_cell]
	belt["timer"] = 0.64
	generator = buildings[belt_cell + Vector2i.RIGHT]
	generator["power_charge"] = 0
	buildings[belt_cell] = belt
	buildings[belt_cell + Vector2i.RIGHT] = generator
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	var delivered := str(buildings[belt_cell].get("cargo", "")).is_empty() and int(buildings[belt_cell + Vector2i.RIGHT].get("power_charge", 0)) == 6
	game.queue_free()
	await process_frame
	return _expect(delivered, "The belt should deliver exactly one uranium ingot when the generator has room for its full charge.")
