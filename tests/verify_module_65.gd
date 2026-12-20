extends "res://tests/verify_module_64.gd"

const LayoutOps = preload("res://scripts/inventory_layout_ops.gd")


func _verify_core_35() -> bool:
	var legacy_layout: Array = []
	for index in range(LayoutOps.MIN_SLOT_COUNT - LayoutOps.BACKPACK_SLOT_COUNT + 27):
		legacy_layout.append({})
	legacy_layout[35] = {"item_id": "wood", "count": 2}
	var expanded := LayoutOps.normalize_layout(legacy_layout, {"wood": 2})
	var extended := expanded.size() == 45 and str((expanded[35] as Dictionary).get("item_id", "")) == "wood"
	var dragged := LayoutOps.move_stacks(expanded, 35, 44)
	var drag_ok := (dragged[35] as Dictionary).is_empty() and str((dragged[44] as Dictionary).get("item_id", "")) == "wood"
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var ui: Node = game.get("game_ui")
	ui.call("toggle_inventory")
	var panel: Control = ui.get("_inventory_panel")
	var backpack_grid: GridContainer = panel.get("_grid")
	var hotbar_grid: GridContainer = panel.get("_hotbar_grid")
	var visible_slots := backpack_grid.columns == 9 and backpack_grid.get_child_count() == 36 and hotbar_grid.columns == 9 and hotbar_grid.get_child_count() == 9
	game.queue_free()
	await process_frame
	return _expect(extended and drag_ok and visible_slots, "Update 1.0 should preserve legacy inventory items, add nine backpack spaces and keep drag-and-drop slots across the four-row bag (expanded=%s drag=%s visible=%s)." % [extended, drag_ok, visible_slots])
