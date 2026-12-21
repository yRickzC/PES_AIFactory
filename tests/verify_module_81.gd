extends "res://tests/verify_module_80.gd"

const TouchGameUIScript = preload("res://scripts/game_ui.gd")


func _verify_core_51() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	game.set("world_seed", 73120)
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var inventory: Dictionary = game.get("inventory")
	var starting_items_empty := true
	for item_count in inventory.values():
		if int(item_count) != 0:
			starting_items_empty = false
			break
	var starting_equipment_empty := true
	for equipped_item in (game.get("player_equipment") as Dictionary).values():
		if str(equipped_item) != "":
			starting_equipment_empty = false
			break
	var start_buildings_empty := (game.get("buildings") as Dictionary).is_empty()
	if not _expect(starting_items_empty and starting_equipment_empty and start_buildings_empty, "Update 0.120 should begin with no starter materials, tools, equipment, belts, copper plates or machines."):
		game.queue_free()
		return false
	var player: Node2D = game.get_node("Player")
	var spawn_cell: Vector2i = game.call("_world_to_cell", player.global_position)
	var wood_collected := _collect_nearby_start_resource(game, "wood", 8, spawn_cell)
	var stone_collected := _collect_nearby_start_resource(game, "stone", 10, spawn_cell)
	if not _expect(wood_collected and stone_collected, "The starting clearing should supply the first factory route within reach: wood=%d/8 stone=%d/10." % [int(inventory.get("wood", 0)), int(inventory.get("stone", 0))]):
		game.queue_free()
		return false
	var touch_ui: Node = TouchGameUIScript.new()
	root.add_child(touch_ui)
	touch_ui.call("setup", game, true)
	touch_ui.action_requested.connect(Callable(game, "_on_mobile_action"))
	touch_ui.call("toggle_inventory")
	var inventory_panel: Control = touch_ui.get("_inventory_panel")
	(inventory_panel.get("_view_toggle") as Button).emit_signal("pressed")
	var recipe_buttons: Dictionary = inventory_panel.get("_recipe_buttons")
	var pickaxe_button: Button = recipe_buttons.get("craft_pickaxe")
	var pickaxe_available := pickaxe_button != null and not pickaxe_button.disabled
	if pickaxe_available:
		pickaxe_button.emit_signal("pressed")
	inventory = game.get("inventory")
	var pickaxe_crafted := int(inventory.get("stone_pickaxe", 0)) == 1 and int(inventory.get("wood", 0)) == 6 and int(inventory.get("stone", 0)) == 8
	(inventory_panel.get("_view_toggle") as Button).emit_signal("pressed")
	recipe_buttons = inventory_panel.get("_recipe_buttons")
	var belt_button: Button = recipe_buttons.get("craft_belt")
	var belt_available := belt_button != null and not belt_button.disabled
	if belt_available:
		belt_button.emit_signal("pressed")
	inventory = game.get("inventory")
	var belt_crafted := int(inventory.get("belt", 0)) == 1 and int(inventory.get("wood", 0)) == 5 and int(inventory.get("stone", 0)) == 7
	var starter_ore := spawn_cell + Vector2i(5, 0)
	var line_built := _build_line(game, starter_ore)
	var first_plate_produced := line_built and _wait_for_count(game, "copper_plate", 1, 500)
	inventory = game.get("inventory")
	var resources_spent_exactly := int(inventory.get("wood", -1)) == 0 and int(inventory.get("stone", -1)) == 0 and int(inventory.get("belt", -1)) == 0 and int(inventory.get("stone_pickaxe", 0)) == 1
	touch_ui.queue_free()
	game.queue_free()
	await process_frame
	return _expect(pickaxe_available and pickaxe_crafted and belt_available and belt_crafted and first_plate_produced and resources_spent_exactly, "Update 0.120 should craft a pickaxe and belt through the touch recipe panel, build the copper line and consume exact starter costs (pickaxe=%s belt=%s line=%s plate=%s remainder=%s wood=%d stone=%d)." % [pickaxe_crafted, belt_crafted, line_built, first_plate_produced, resources_spent_exactly, int(inventory.get("wood", -1)), int(inventory.get("stone", -1))])


func _collect_nearby_start_resource(game: Node, item: String, target: int, spawn_cell: Vector2i) -> bool:
	var inventory: Dictionary = game.get("inventory")
	for _attempt in range(80):
		if int(inventory.get(item, 0)) >= target:
			return true
		var resources: Dictionary = game.get("resources")
		var candidate := Vector2i(-1, -1)
		var nearest_distance := INF
		for cell_variant in resources:
			var cell: Vector2i = cell_variant
			var deposit: Dictionary = resources[cell]
			var distance := Vector2(cell - spawn_cell).length()
			if str(deposit.get("kind", "")) != item or int(deposit.get("remaining", 0)) <= 0 or distance > 3.4 or distance >= nearest_distance:
				continue
			candidate = cell
			nearest_distance = distance
		if candidate.x < 0 or not bool(game.call("_mine_cell", candidate)):
			return false
	return int(inventory.get(item, 0)) >= target
