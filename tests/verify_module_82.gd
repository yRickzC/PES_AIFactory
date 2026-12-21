extends "res://tests/verify_module_81.gd"


func _verify_core_52() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	game.set("world_seed", 73121)
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var inventory: Dictionary = game.get("inventory")
	var starting_inventory_empty := true
	for item_count in inventory.values():
		if int(item_count) != 0:
			starting_inventory_empty = false
			break
	var player_equipment: Dictionary = game.get("player_equipment")
	var starting_equipment_empty := true
	for equipped_item in player_equipment.values():
		if str(equipped_item) != "":
			starting_equipment_empty = false
			break
	if not _expect(starting_inventory_empty and starting_equipment_empty and (game.get("buildings") as Dictionary).is_empty(), "Update 0.121 should begin with an empty inventory, empty equipment and no machines."):
		game.queue_free()
		return false

	var player: Node2D = game.get_node("Player")
	var spawn_cell: Vector2i = game.call("_world_to_cell", player.global_position)
	var resources_collected := _collect_nearby_start_resource(game, "wood", 23, spawn_cell) and _collect_nearby_start_resource(game, "stone", 27, spawn_cell)
	var touch_ui: Node = TouchGameUIScript.new()
	root.add_child(touch_ui)
	touch_ui.call("setup", game, true)
	touch_ui.action_requested.connect(Callable(game, "_on_mobile_action"))
	touch_ui.call("toggle_inventory")
	var inventory_panel: Control = touch_ui.get("_inventory_panel")
	(inventory_panel.get("_view_toggle") as Button).emit_signal("pressed")
	var starter_recipes_ok := resources_collected
	if starter_recipes_ok:
		starter_recipes_ok = await _touch_craft_recipe(inventory_panel, "craft_pickaxe", 1)
	if starter_recipes_ok:
		starter_recipes_ok = await _touch_craft_recipe(inventory_panel, "craft_belt", 2)
	inventory = game.get("inventory")
	var starter_tools_crafted := int(inventory.get("stone_pickaxe", 0)) == 1 and int(inventory.get("belt", 0)) == 2
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var north := directions.find(Vector2i(0, -1))
	var copper_cell := spawn_cell + Vector2i(5, 0)
	var iron_cell := spawn_cell + Vector2i(5, 4)
	var copper_line_built := starter_recipes_ok and east >= 0 and _build_line(game, copper_cell, east)
	var iron_line_built := copper_line_built and north >= 0 and _build_line(game, iron_cell, north)
	var initial_plates_ready := iron_line_built and await _wait_for_count(game, "copper_plate", 6, 1200) and await _wait_for_count(game, "iron_plate", 9, 1800)
	inventory = game.get("inventory")
	var iron_before_bootstrap := int(inventory.get("iron_plate", 0))
	var hand_wires_ready := initial_plates_ready and await _touch_craft_recipe(inventory_panel, "craft_wire", 6)
	var bootstrap_circuits_ready := hand_wires_ready and await _touch_craft_recipe(inventory_panel, "craft_circuit", 2)
	inventory = game.get("inventory")
	var bootstrap_costs_ready := int(inventory.get("copper_wire", 0)) == 8 and int(inventory.get("circuit", 0)) == 2 and int(inventory.get("iron_plate", 0)) == iron_before_bootstrap - 2
	var wire_mill_cell := copper_cell + Vector2i(4, 0)
	var assembler_cell := copper_cell + Vector2i(6, 0)
	var wire_mill_built := bootstrap_circuits_ready and _place_start_factory_piece(game, wire_mill_cell, "wire_mill", Vector2i(1, 0))
	var assembler_built := wire_mill_built and _place_start_factory_piece(game, assembler_cell, "circuit_assembler", Vector2i(1, 0))
	var extra_belts_crafted := assembler_built and await _touch_craft_recipe(inventory_panel, "craft_belt", 9)
	var copper_output_belt := copper_cell + Vector2i(3, 0)
	var wire_output_belt := copper_cell + Vector2i(5, 0)
	var iron_output_belt := iron_cell + Vector2i(0, -3)
	var belts_placed := extra_belts_crafted
	for belt_cell in [copper_output_belt, wire_output_belt, iron_output_belt]:
		if belts_placed:
			belts_placed = _place_start_factory_piece(game, belt_cell, "belt", Vector2i(1, 0))
	for x_offset in range(6, 12):
		if belts_placed:
			var belt_cell := spawn_cell + Vector2i(x_offset, 1)
			var belt_direction := Vector2i(0, -1) if x_offset == 11 else Vector2i(1, 0)
			belts_placed = _place_start_factory_piece(game, belt_cell, "belt", belt_direction)
	var automated_circuit_ready := belts_placed and await _wait_for_count(game, "circuit", 1, 2400)
	var splitter_cell := assembler_cell + Vector2i(1, 0)
	var circuit_spent_on_factory := automated_circuit_ready and _place_start_factory_piece(game, splitter_cell, "belt_splitter", Vector2i(1, 0))
	inventory = game.get("inventory")
	var exact_final_costs := int(inventory.get("wood", -1)) == 0 and int(inventory.get("stone", -1)) == 0 and int(inventory.get("belt", -1)) == 0 and int(inventory.get("iron_plate", -1)) == iron_before_bootstrap - 8 and int(inventory.get("circuit", -1)) == 0 and int(inventory.get("copper_wire", -1)) >= 8 and int(inventory.get("stone_pickaxe", 0)) == 1
	var buildings: Dictionary = game.get("buildings")
	var useful_circuit_consumer := str(buildings.get(splitter_cell, {}).get("kind", "")) == "belt_splitter"
	touch_ui.queue_free()
	game.queue_free()
	await process_frame
	return _expect(starter_tools_crafted and initial_plates_ready and bootstrap_costs_ready and wire_mill_built and assembler_built and belts_placed and automated_circuit_ready and circuit_spent_on_factory and useful_circuit_consumer and exact_final_costs, "Update 0.121 should grow a clean start into an automated circuit and use it in a splitter (tools=%s plates=%s bootstrap=%s mill=%s assembler=%s belts=%s auto=%s spent=%s consumer=%s costs=%s wood=%d stone=%d iron=%d circuit=%d wire=%d belt=%d)." % [starter_tools_crafted, initial_plates_ready, bootstrap_costs_ready, wire_mill_built, assembler_built, belts_placed, automated_circuit_ready, circuit_spent_on_factory, useful_circuit_consumer, exact_final_costs, int(inventory.get("wood", -1)), int(inventory.get("stone", -1)), int(inventory.get("iron_plate", -1)), int(inventory.get("circuit", -1)), int(inventory.get("copper_wire", -1)), int(inventory.get("belt", -1))])


func _touch_craft_recipe(inventory_panel: Control, recipe_id: String, amount: int) -> bool:
	for _craft_index in range(amount):
		var recipe_buttons: Dictionary = inventory_panel.get("_recipe_buttons")
		var recipe_button: Button = recipe_buttons.get(recipe_id)
		if recipe_button == null or recipe_button.disabled:
			return false
		recipe_button.emit_signal("pressed")
		await process_frame
	return true


func _place_start_factory_piece(game: Node, cell: Vector2i, kind: String, direction: Vector2i) -> bool:
	var direction_index := (game.get("DIRECTIONS") as Array).find(direction)
	if direction_index < 0:
		return false
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(cell)
	game.set("direction_index", direction_index)
	game.set("selected_building", kind)
	game.call("_place_building", cell)
	return (game.get("buildings") as Dictionary).has(cell)
