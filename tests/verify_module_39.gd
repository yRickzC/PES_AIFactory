extends "res://tests/verify_module_38.gd"


func _verify_core_09() -> bool:
	return await _verify_update_062()


func _verify_update_062() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	for seed in [73421, 19, 4087, 90001]:
		game.set("world_seed", int(seed))
		game.call("_generate_world")
		var cell: Vector2i = game.get("dungeon_uranium_cell")
		var floor_cells: Dictionary = game.get("dungeon_floor_cells")
		var resources: Dictionary = game.get("resources")
		if not _expect(floor_cells.has(cell) and not resources.has(cell), "Each seed should place the dungeon vein on an open cave tile without adding a surface deposit."):
			game.queue_free()
			return false
	var uranium_ore := "element_092_u_ore"
	var uranium_ingot := "element_092_u_ingot"
	var initial_amount := int(game.call("_dungeon_uranium_initial_amount"))
	var cell: Vector2i = game.get("dungeon_uranium_cell")
	game.set("current_layer", "cave")
	game.set("boss_defeated", false)
	if not _expect(not bool(game.call("_mine_cell", cell)) and int(game.get("inventory").get(uranium_ore, 0)) == 0, "The dungeon uranium should not be mineable before the guardian is defeated."):
		game.queue_free()
		return false
	game.set("boss_defeated", true)
	if not _expect(bool(game.call("_mine_cell", cell)) and int(game.get("inventory").get(uranium_ore, 0)) == 1, "Defeating the guardian should unlock one unit of the cave-only uranium vein."):
		game.queue_free()
		return false
	if not _expect(int(game.call("_dungeon_uranium_current_remaining")) == initial_amount - 1, "Mining should reduce the finite dungeon vein by exactly one unit."):
		game.queue_free()
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var payload: Variant = JSON.parse_string(save_file.get_as_text()) if save_file != null else null
	if save_file != null:
		save_file.close()
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == 43 and int(payload.get("dungeon_uranium_remaining", -1)) == initial_amount - 1, "Save v43 should persist the remaining uranium without a version migration."):
		game.queue_free()
		return false
	game.set("dungeon_uranium_remaining", 0)
	game.call("_load_game")
	if not _expect(int(game.call("_dungeon_uranium_current_remaining")) == initial_amount - 1 and int(game.get("inventory").get(uranium_ore, 0)) == 1, "Loading should restore the mined amount and the extracted ore without duplication."):
		game.queue_free()
		return false
	var old_save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var old_payload: Variant = JSON.parse_string(old_save_file.get_as_text()) if old_save_file != null else null
	if old_save_file != null:
		old_save_file.close()
	if old_payload is Dictionary:
		old_payload.erase("dungeon_uranium_remaining")
		var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		legacy_file.store_string(JSON.stringify(old_payload))
		legacy_file.close()
	game.call("_load_game")
	if not _expect(int(game.call("_dungeon_uranium_current_remaining")) == initial_amount, "Older v43 saves without dungeon vein data should receive the initial seed amount."):
		game.queue_free()
		return false
	game.set("current_layer", "cave")
	game.set("boss_defeated", true)
	for unit_index in range(initial_amount):
		game.call("_mine_cell", cell)
	if not _expect(int(game.call("_dungeon_uranium_current_remaining")) == 0 and not bool(game.call("_mine_cell", cell)), "The uranium vein should exhaust permanently at its finite limit."):
		game.queue_free()
		return false
	var product := str(game.call("_smelter_product", {uranium_ore: 1}, "automatic"))
	if not _expect(product == uranium_ingot, "The dungeon ore should use the existing automatic uranium smelting recipe."):
		game.queue_free()
		return false
	var generator_cell := Vector2i(14, 12)
	var generator: Dictionary = _test_factory_building("power_generator")
	generator["power_charge"] = 0
	var buildings: Dictionary = game.get("buildings")
	buildings[generator_cell] = generator
	game.set("buildings", buildings)
	var inventory: Dictionary = game.get("inventory")
	inventory[uranium_ingot] = 1
	inventory["refined_fuel"] = 0
	inventory["carbon_ore"] = 0
	game.set("inventory", inventory)
	game.call("_refuel_power_generator", generator_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[generator_cell].get("power_charge", 0)) == 6 and int(inventory.get(uranium_ingot, 0)) == 0, "Dungeon uranium should fuel the existing generator for six charges after smelting."):
		game.queue_free()
		return false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	game.queue_free()
	return true
