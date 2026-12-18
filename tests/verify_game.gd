extends SceneTree

const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")


func _initialize() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	var deposit_cell := Vector2i(45, 40)
	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = 30
	inventory["stone"] = 30
	game.set("selected_building", "drill")
	game.call("_place_building", deposit_cell)
	game.set("selected_building", "belt")
	game.set("direction_index", 0)
	game.call("_place_building", deposit_cell + Vector2i(1, 0))
	game.set("selected_building", "smelter")
	game.call("_place_building", deposit_cell + Vector2i(2, 0))

	var buildings: Dictionary = game.get("buildings")
	if buildings.size() != 3:
		push_error("Expected a drill, belt, and smelter to place successfully.")
		quit(1)
		return

	for _frame in range(500):
		game.call("_advance_factory", 0.1)
		await process_frame
		inventory = game.get("inventory")
		if int(inventory.get("copper_plate", 0)) >= 3:
			break

	inventory = game.get("inventory")
	if int(inventory.get("copper_plate", 0)) < 3:
		push_error("Automated copper line did not produce three plates.")
		quit(1)
		return

	game.call("_save_game")
	var saved_seed := int(game.get("world_seed"))
	game.set("world_seed", saved_seed + 1)
	inventory["copper_plate"] = 0
	game.call("_load_game")
	inventory = game.get("inventory")
	if int(game.get("world_seed")) != saved_seed or int(inventory.get("copper_plate", 0)) < 3:
		push_error("Save/load did not restore the seed and factory inventory.")
		quit(1)
		return

	game.set("current_layer", "cave")
	if bool(game.call("_is_cave_wall", deposit_cell)):
		push_error("The shared copper deposit is inaccessible from the cave layer.")
		quit(1)
		return
	var deposits: Dictionary = game.get("resources")
	var ore_before := int(deposits[deposit_cell]["remaining"])
	if not bool(game.call("_mine_cell", deposit_cell)):
		push_error("Could not mine the shared copper deposit from the cave.")
		quit(1)
		return
	if int(deposits[deposit_cell]["remaining"]) != ore_before - 1:
		push_error("Cave mining did not update the shared surface deposit.")
		quit(1)
		return

	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://pes_aifactory_save.json"))
	print("Gameplay check passed: generated world, copper line, 3 plates, save/load, shared cave deposit.")
	quit(0)
