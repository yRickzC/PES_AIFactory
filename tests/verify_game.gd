extends SceneTree

const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")
const SAVE_PATH: String = "user://pes_aifactory_save.json"
const TILE_SIZE: float = 32.0


func _initialize() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame

	var copper_cell := Vector2i(45, 40)
	var carbon_cell := Vector2i(45, 36)
	var iron_cell := Vector2i(45, 44)
	var resources: Dictionary = game.get("resources")
	if not _expect(str(resources.get(copper_cell, {}).get("kind", "")) == "copper_ore", "The starter copper deposit is missing."):
		return
	if not _expect(str(resources.get(carbon_cell, {}).get("kind", "")) == "carbon_ore", "The starter carbon deposit is missing."):
		return
	if not _expect(str(resources.get(iron_cell, {}).get("kind", "")) == "iron_ore", "The starter iron deposit is missing."):
		return

	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = 100
	inventory["stone"] = 100
	if not _build_line(game, copper_cell):
		return
	if not await _wait_for_count(game, "copper_plate", 1, 180):
		_expect(false, "The copper line did not produce a conductive plate.")
		return

	inventory = game.get("inventory")
	var plates_before_carbon := int(inventory.get("copper_plate", 0))
	if not _build_line(game, carbon_cell):
		return
	if not await _wait_for_count(game, "copper_plate", plates_before_carbon + 1, 180):
		_expect(false, "The carbon line did not produce an equivalent conductive plate.")
		return

	if not _build_line(game, iron_cell):
		return
	if not await _wait_for_count(game, "iron_plate", 3, 500):
		_expect(false, "The iron line did not produce three structural plates.")
		return

	inventory = game.get("inventory")
	var copper_plates_before_wire := int(inventory.get("copper_plate", 0))
	game.call("_craft_copper_wire")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("copper_wire", 0)) == 2 and int(inventory.get("copper_plate", 0)) == copper_plates_before_wire - 1, "One conductive plate should craft two copper wires."):
		return
	game.call("_craft_circuit")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("circuit", 0)) == 1 and int(inventory.get("copper_wire", 0)) == 0, "Two wires and an iron plate should craft one circuit."):
		return

	game.call("_remove_building", copper_cell)
	var buildings: Dictionary = game.get("buildings")
	if not _expect(not buildings.has(copper_cell), "The starter drill should be removable before upgrading it."):
		return
	game.set("selected_building", "advanced_drill")
	game.call("_place_building", copper_cell)
	buildings = game.get("buildings")
	if not _expect(str(buildings.get(copper_cell, {}).get("kind", "")) == "advanced_drill" and bool(game.get("goal_complete")), "The circuit should install and unlock the faster drill."):
		return

	game.call("_save_game")
	var expected_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var expected_seed := int(game.get("world_seed"))
	var expected_building_count := (game.get("buildings") as Dictionary).size()
	game.set("world_seed", expected_seed + 1)
	inventory = game.get("inventory")
	inventory["circuit"] = 99
	game.call("_load_game")
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(int(game.get("world_seed")) == expected_seed and int(inventory.get("iron_plate", 0)) == int(expected_inventory.get("iron_plate", 0)) and int(inventory.get("circuit", 0)) == int(expected_inventory.get("circuit", 0)), "The 0.2 save should restore its seed and new inventory."):
		return
	if not _expect(buildings.size() == expected_building_count and str(buildings.get(copper_cell, {}).get("kind", "")) == "advanced_drill", "The 0.2 save should restore the factory and advanced drill."):
		return

	var legacy_payload := {
		"seed": 12345,
		"layer": "surface",
		"player": [float(copper_cell.x) * TILE_SIZE + TILE_SIZE * 0.5, float(copper_cell.y) * TILE_SIZE + TILE_SIZE * 0.5],
		"inventory": {"wood": 5, "stone": 7, "copper_ore": 0, "copper_plate": 6},
		"resources": [{"x": copper_cell.x, "y": copper_cell.y, "kind": "copper_ore", "remaining": 23, "deposit_id": "legacy-copper"}],
		"buildings": [
			{"x": copper_cell.x, "y": copper_cell.y, "kind": "drill", "direction": 0, "cargo": "", "ore_buffer": 0, "timer": 0.0},
			{"x": copper_cell.x + 1, "y": copper_cell.y, "kind": "belt", "direction": 0, "cargo": "copper_ore", "ore_buffer": 0, "timer": 0.0},
			{"x": copper_cell.x + 2, "y": copper_cell.y, "kind": "smelter", "direction": 0, "cargo": "", "ore_buffer": 2, "timer": 0.0},
		],
	}
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not create the 0.1 migration fixture."):
		return
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	inventory = game.get("inventory")
	resources = game.get("resources")
	buildings = game.get("buildings")
	if not _expect(int(game.get("world_seed")) == 12345 and int(inventory.get("copper_plate", 0)) == 6 and buildings.size() == 3, "Loading a 0.1 save should retain its world, factory, and copper plates."):
		return
	if not _expect(int(inventory.get("iron_plate", -1)) == 0 and int(inventory.get("circuit", -1)) == 0, "Missing 0.2 inventory entries should receive safe defaults."):
		return
	var migrated_smelter: Dictionary = buildings[Vector2i(copper_cell.x + 2, copper_cell.y)]
	var migrated_buffer: Dictionary = migrated_smelter.get("ore_buffer", {})
	if not _expect(int(migrated_buffer.get("copper_ore", 0)) == 2 and int(resources[copper_cell].get("remaining", 0)) == 23, "The 0.1 smelter queue and depleted copper deposit should migrate."):
		return

	var belt_cell := Vector2i(copper_cell.x + 1, copper_cell.y)
	game.call("_remove_building", belt_cell)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("copper_ore", 0)) == 1 and not buildings.has(belt_cell), "Removing a loaded belt should return its cargo once."):
		return
	game.call("_remove_building", belt_cell)
	if not _expect(int(inventory.get("copper_ore", 0)) == 1, "Removing the same belt twice must not duplicate cargo."):
		return

	var wood_before := int(inventory.get("wood", 0))
	var stone_before := int(inventory.get("stone", 0))
	game.call("_remove_building", Vector2i(copper_cell.x + 2, copper_cell.y))
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("copper_ore", 0)) == 3 and int(inventory.get("wood", 0)) == wood_before + 1 and int(inventory.get("stone", 0)) == stone_before + 1, "Removing a queued smelter should return its ore and half its cost."):
		return
	game.call("_remove_building", Vector2i(copper_cell.x + 2, copper_cell.y))
	if not _expect(int(inventory.get("copper_ore", 0)) == 3, "Removing the same smelter twice must not duplicate its queue."):
		return

	game.set("current_layer", "cave")
	var cave_ore_before := int(resources[copper_cell].get("remaining", 0))
	if not _expect(not bool(game.call("_is_cave_wall", copper_cell)) and bool(game.call("_mine_cell", copper_cell)), "The shared copper deposit should remain mineable from the cave layer."):
		return
	if not _expect(int(resources[copper_cell].get("remaining", 0)) == cave_ore_before - 1, "Cave mining should update the shared surface deposit."):
		return

	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	print("Gameplay check passed: copper/carbon/iron lines, crafting, advanced drill, save migration, deconstruction, shared cave deposit.")
	quit(0)


func _build_line(game: Node, deposit_cell: Vector2i) -> bool:
	var player: Node2D = game.get_node("Player")
	player.position = Vector2(float(deposit_cell.x) * TILE_SIZE + TILE_SIZE * 0.5, float(deposit_cell.y) * TILE_SIZE + TILE_SIZE * 0.5)
	game.set("direction_index", 0)
	game.set("selected_building", "drill")
	game.call("_place_building", deposit_cell)
	game.set("selected_building", "belt")
	game.call("_place_building", deposit_cell + Vector2i(1, 0))
	game.set("selected_building", "smelter")
	game.call("_place_building", deposit_cell + Vector2i(2, 0))
	var buildings: Dictionary = game.get("buildings")
	return buildings.has(deposit_cell) and buildings.has(deposit_cell + Vector2i(1, 0)) and buildings.has(deposit_cell + Vector2i(2, 0))


func _wait_for_count(game: Node, item: String, target: int, max_ticks: int) -> bool:
	for _tick in range(max_ticks):
		game.call("_advance_factory", 0.1)
		var inventory: Dictionary = game.get("inventory")
		if int(inventory.get(item, 0)) >= target:
			return true
		await process_frame
	return false


func _expect(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
		return false
	return true
