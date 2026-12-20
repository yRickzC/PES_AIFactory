extends "res://tests/verify_module_61.gd"


func _verify_core_32() -> bool:
	var old_save := _read_city_test_save()
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var ui: Node = game.get("game_ui")
	ui.call("toggle_inventory")
	var panel: Control = ui.get("_inventory_panel")
	var recipe_page: Control = panel.get("_recipe_page")
	var recipe_book: RefCounted = panel.get("_recipe_book")
	var scroll: ScrollContainer = null
	for child in recipe_page.get_children():
		if child is ScrollContainer:
			scroll = child
	var rows: VBoxContainer = scroll.get_child(0) if scroll != null and scroll.get_child_count() > 0 else null
	var list_ok := rows != null and rows.get_child_count() == 19 and recipe_page.get_child_count() == 3
	var buttons: Dictionary = panel.get("_recipe_buttons")
	list_ok = list_ok and buttons.size() == 19 and buttons.has("craft_hammer") and buttons.has("craft_iron_helmet") and buttons.has("craft_copper_cuirass") and buttons.has("craft_copper_greaves") and buttons.has("craft_iron_greaves") and buttons.has("craft_impulse_charm") and buttons.has("craft_vector_leap_charm") and recipe_page.get_child(2) is ScrollContainer
	(panel.get("_view_toggle") as Button).emit_signal("pressed")
	await process_frame
	await process_frame
	var first_row_visible := false
	if scroll != null and rows != null and rows.get_child_count() > 0:
		var first_row: HBoxContainer = rows.get_child(0)
		var craft_button: Button = first_row.get_child(1)
		first_row_visible = scroll.size.y >= 150.0 and rows.size.y > scroll.size.y and craft_button.text in ["Fabricar", "Fazer"] and scroll.get_global_rect().intersects(craft_button.get_global_rect())
	(panel.get("_view_toggle") as Button).emit_signal("pressed")
	await process_frame
	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = 2
	inventory["stone"] = 2
	game.set("inventory", inventory)
	panel.call("refresh_inventory")
	var statuses: Dictionary = recipe_book.get("_status_labels")
	var pickaxe_status := str((statuses.get("craft_pickaxe") as Label).text) if statuses.has("craft_pickaxe") else ""
	var selectors: Dictionary = recipe_book.get("_select_buttons")
	(selectors["craft_belt"] as Button).emit_signal("pressed")
	var previews: Array = recipe_book.get("_preview_cards")
	var selected := false
	if not previews.is_empty():
		var preview_card: Dictionary = previews[0]
		selected = str((preview_card.get("title") as Label).text) == "Esteira"
	(buttons["craft_pickaxe"] as Button).emit_signal("pressed")
	inventory = game.get("inventory")
	var crafted := int(inventory.get("stone_pickaxe", 0)) == 1 and int(inventory.get("wood", -1)) == 0 and int(inventory.get("stone", -1)) == 0
	var equipment_slots: Dictionary = (panel.get("_equipment_panel") as Node).get("_slots")
	var backpack_grid: GridContainer = panel.get("_grid")
	var hotbar_grid: GridContainer = panel.get("_hotbar_grid")
	var preserved := equipment_slots.size() == 6 and backpack_grid.columns == 9 and backpack_grid.get_child_count() == 36 and hotbar_grid.columns == 9 and hotbar_grid.get_child_count() == 9
	_restore_city_test_save(old_save)
	game.queue_free()
	await process_frame
	return _expect(list_ok and first_row_visible and pickaxe_status == "Pode fabricar" and selected and crafted and preserved, "The recipe page should allocate a visible scrolling list for 19 craftable items and preserve the draggable 36-slot backpack, hotbar and six equipment slots (list=%s row=%s ready=%s selected=%s crafted=%s preserved=%s)." % [list_ok, first_row_visible, pickaxe_status, selected, crafted, preserved])
