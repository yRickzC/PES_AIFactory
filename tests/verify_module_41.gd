extends "res://tests/verify_module_40.gd"

func _verify_core_11() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var inventory: Dictionary = game.get("inventory")
	for item_id in ["wood", "stone", "crop_seed", "stone_pickaxe", "stone_sword", "belt"]:
		if not _expect(int(inventory.get(item_id, -1)) == 0, "A fresh save should start with zero %s." % item_id):
			game.queue_free()
			return false
	inventory["wood"] = 7
	inventory["stone"] = 3
	inventory["crop_seed"] = 1
	inventory["stone_pickaxe"] = 1
	inventory["stone_sword"] = 1
	inventory["belt"] = 2
	game.set("inventory", inventory)
	game.call("_save_game")
	game.set("inventory", {})
	game.call("_load_game")
	var saved_inventory: Dictionary = game.get("inventory")
	if not _expect(int(saved_inventory.get("wood", 0)) == 7 and int(saved_inventory.get("stone", 0)) == 3 and int(saved_inventory.get("crop_seed", 0)) == 1 and int(saved_inventory.get("stone_pickaxe", 0)) == 1 and int(saved_inventory.get("stone_sword", 0)) == 1 and int(saved_inventory.get("belt", 0)) == 2, "Loading a pre-existing save should preserve all materials, tools, and crafted belts."):
		game.queue_free()
		return false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	inventory = game.get("inventory")
	inventory["wood"] = 0
	inventory["stone"] = 0
	inventory["crop_seed"] = 0
	inventory["stone_pickaxe"] = 0
	inventory["stone_sword"] = 0
	inventory["belt"] = 0
	game.set("inventory", inventory)
	var spawn: Vector2i = game.get("spawn_cell")
	var wood_cell := spawn + Vector2i(-2, 2)
	var stone_cell := spawn + Vector2i(-2, -2)
	if not _expect(bool(game.call("_mine_cell", wood_cell)) and int(game.get("inventory").get("wood", 0)) == 1, "The starting clearing should let the player gather the first wood manually."):
		game.queue_free()
		return false
	if not _expect(bool(game.call("_mine_cell", stone_cell)) and int(game.get("inventory").get("stone", 0)) == 1, "The starting clearing should let the player gather the first stone manually."):
		game.queue_free()
		return false
	var timers: Dictionary = game.get("world_impact_timers")
	if not _expect(float(timers.get(wood_cell, 0.0)) > 0.0, "Gathering a resource should trigger its visible hit response."):
		game.queue_free()
		return false
	game.call("_advance_visual_feedback", 0.3)
	if not _expect(not (game.get("world_impact_timers") as Dictionary).has(wood_cell), "Resource hit feedback should stop after the impact animation."):
		game.queue_free()
		return false
	inventory = game.get("inventory")
	inventory["wood"] = 2
	inventory["stone"] = 2
	game.set("inventory", inventory)
	game.call("_craft_primitive_tool", "stone_pickaxe")
	if not _expect(int(game.get("inventory").get("stone_pickaxe", 0)) == 1 and int(game.get("inventory").get("wood", 0)) == 0 and int(game.get("inventory").get("stone", 0)) == 0, "A stone pickaxe recipe should consume 2 wood and 2 stone and add the tool."):
		game.queue_free()
		return false
	inventory = game.get("inventory")
	inventory["wood"] = 2
	inventory["stone"] = 1
	game.set("inventory", inventory)
	game.call("_craft_primitive_tool", "stone_sword")
	if not _expect(int(game.get("inventory").get("stone_sword", 0)) == 1, "A stone sword should be craftable from gathered materials."):
		game.queue_free()
		return false
	inventory = game.get("inventory")
	inventory["wood"] = 1
	inventory["stone"] = 1
	game.set("inventory", inventory)
	game.call("_craft_belt")
	if not _expect(int(game.get("inventory").get("belt", 0)) == 1 and game.call("_building_cost", "belt") == {"belt": 1}, "A belt must be crafted from wood and stone before placement."):
		game.queue_free()
		return false
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	var city_buildings: Dictionary = game.get("city_buildings")
	var village_buildings: Dictionary = game.get("village_buildings")
	var free_cell := Vector2i(-1, -1)
	for radius in range(1, 8):
		for x in range(-radius, radius + 1):
			for y in range(-radius, radius + 1):
				var candidate := spawn + Vector2i(x, y)
				if not resources.has(candidate) and not buildings.has(candidate) and not city_buildings.has(candidate) and not village_buildings.has(candidate) and bool(game.call("is_walkable", game.call("_cell_center", candidate))):
					free_cell = candidate
					break
			if free_cell.x >= 0:
				break
		if free_cell.x >= 0:
			break
	if not _expect(free_cell.x >= 0, "There should be an empty tile in reach for placing the crafted belt."):
		game.queue_free()
		return false
	game.call("_select_building", "belt")
	game.call("_place_building", free_cell)
	if not _expect(str((game.get("buildings") as Dictionary).get(free_cell, {}).get("kind", "")) == "belt" and int(game.get("inventory").get("belt", 0)) == 0, "Placing a belt should consume one crafted belt item."):
		game.queue_free()
		return false
	var moved := InventoryPanelScript.move_stacks([{"item_id": "wood", "count": 4}, {}], 0, 1)
	if not _expect((moved[0] as Dictionary).is_empty() and int((moved[1] as Dictionary).get("count", 0)) == 4, "Inventory slots should continue to drag and move whole stacks."):
		game.queue_free()
		return false
	if not _expect(Vector2(PixelArt.inventory_texture("stone_pickaxe").get_size()) == Vector2(16, 16) and Vector2(PixelArt.inventory_texture("belt").get_size()) == Vector2(16, 16), "Crafted tool and belt items should have crisp pixel icons."):
		game.queue_free()
		return false
	var ui: Node = game.get("game_ui")
	game.set("inventory_layout", [{"item_id": "stone_sword", "count": 1}])
	ui.call("refresh", game)
	var item_hotbar: Node = ui.get("_item_hotbar")
	var first_hotbar_slot: Button = item_hotbar.get("_slots")[0]
	first_hotbar_slot.emit_signal("pressed")
	if not _expect(int(game.get("selected_hotbar_index")) == 0 and str((game.get_node("Player") as Node).call("_selected_item_id")) == "stone_sword", "Clicking the item hotbar should select the held tool."):
		game.queue_free()
		return false
	game.set("market_open", true)
	ui.call("refresh", game)
	if not _expect(bool(ui.get("_market_panel").visible), "An open market should show the visual trade window."):
		game.queue_free()
		return false
	game.set("market_open", false)
	ui.call("refresh", game)
	var villagers: Dictionary = game.get("villagers")
	if not villagers.is_empty():
		var resident: Dictionary = villagers.values()[0]
		(game.get_node("Player") as Node2D).position = resident.get("position", Vector2.ZERO)
		game.call("_interact_surface_target_with_dialogue")
		if not _expect(bool(ui.call("is_modal_open")) and bool(ui.get("_npc_panel").visible), "An NPC interaction should open a modal dialogue panel."):
			game.queue_free()
			return false
		ui.call("close_modal")
		if not _expect(not bool(ui.call("is_modal_open")), "The NPC dialogue should close cleanly and return control to the game."):
			game.queue_free()
			return false
	game.queue_free()
	return true
