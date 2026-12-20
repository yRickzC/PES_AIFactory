extends "res://tests/verify_module_50.gd"

const ArtSnapshotActor = preload("res://scripts/pixel_actor_art.gd")
const ArtSnapshotPlayer = preload("res://scripts/pixel_player_art.gd")
const ArtSnapshotTool = preload("res://scripts/pixel_tool_art.gd")
const ArtSnapshotInventoryPanel = preload("res://scripts/inventory_panel.gd")


func _verify_core_21() -> bool:
	var art_ok := _verify_pixel_art_assets()
	var old_save := _read_city_test_save()
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var inventory: Dictionary = game.get("inventory")
	var starts_empty := true
	for count_variant in inventory.values():
		if int(count_variant) != 0:
			starts_empty = false
	var belt_is_craft_only := int(inventory.get("belt", 0)) == 0 and int(inventory.get("wood", 0)) == 0 and int(inventory.get("stone", 0)) == 0
	var ui: Node = game.get("game_ui")
	ui.call("toggle_inventory")
	var panel: Control = ui.get("_inventory_panel")
	var grid: GridContainer = panel.get("_grid")
	var hotbar: GridContainer = panel.get("_hotbar_grid")
	var recipe_page: Control = panel.get("_recipe_page")
	var inventory_page: Control = panel.get("_inventory_body")
	var slot_window_ok := grid.columns == 9 and hotbar.columns == 9 and grid.get_child_count() == 36 and hotbar.get_child_count() == 9 and not recipe_page.visible and inventory_page.visible
	(panel.get("_view_toggle") as Button).emit_signal("pressed")
	var recipe_toggle: Button = panel.get("_view_toggle")
	var recipe_toggle_ok := recipe_page.visible and not inventory_page.visible and recipe_toggle.text.is_empty() and recipe_toggle.icon != null and recipe_toggle.tooltip_text == "Voltar ao inventário"
	(panel.get("_view_toggle") as Button).emit_signal("pressed")
	var drag_ok := _verify_inventory_drag(panel, inventory, game)
	ui.call("close_modal")
	_restore_city_test_save(old_save)
	game.queue_free()
	return _expect(art_ok and starts_empty and belt_is_craft_only and slot_window_ok and recipe_toggle_ok and drag_ok, "Update 0.80 art should use crisp, distinct sprites; show the mochila as 36 draggable slots with a separate recipe window; and keep new saves empty of free factory items.")


func _verify_pixel_art_assets() -> bool:
	var player_front := ArtSnapshotPlayer.texture_for(0, 0, false)
	var player_back := ArtSnapshotPlayer.texture_for(3, 0, false)
	var player_walk := ArtSnapshotPlayer.texture_for(0, 1, false)
	var pickaxe := ArtSnapshotTool.texture_for("stone_pickaxe")
	var sword := ArtSnapshotTool.texture_for("stone_sword")
	var grazer := ArtSnapshotActor.creature_texture("grazer", 0, 2, 0, false)
	var grazer_hit := ArtSnapshotActor.creature_texture("grazer", 0, 2, 0, true)
	var stalker := ArtSnapshotActor.creature_texture("stalker", 2, 8, 1, false)
	var player_dimensions := player_front.get_size() == Vector2(40.0, 52.0)
	var actor_art_distinct := _textures_differ(player_front, player_back) and _textures_differ(player_front, player_walk) and _textures_differ(pickaxe, sword) and _textures_differ(grazer, stalker)
	var flash_image := grazer_hit.get_image()
	var white_pixels := 0
	for y in range(flash_image.get_height()):
		for x in range(flash_image.get_width()):
			var pixel := flash_image.get_pixel(x, y)
			if pixel.a > 0.0 and pixel.is_equal_approx(Color("fff8e8")):
				white_pixels += 1
	var hit_flash_ok := white_pixels > 20
	var grass_size := PixelArt.terrain_texture("grass", "forest", 0).get_size() == Vector2(16.0, 16.0)
	var tree_size := PixelArt.tree_texture(0).get_size() == Vector2(32.0, 40.0)
	var mineral_textures_differ := _textures_differ(PixelArt.resource_texture("copper_ore"), PixelArt.resource_texture("silicon_ore")) and _textures_differ(PixelArt.resource_texture("iron_ore"), PixelArt.resource_texture("stone"))
	return player_dimensions and actor_art_distinct and hit_flash_ok and grass_size and tree_size and mineral_textures_differ


func _verify_inventory_drag(panel: Control, original_inventory: Dictionary, game: Node) -> bool:
	var inventory := original_inventory.duplicate(true)
	inventory["wood"] = 4
	game.set("inventory", inventory)
	var layout: Array = ArtSnapshotInventoryPanel.normalize_layout([], inventory)
	game.set("inventory_layout", layout)
	panel.call("refresh_inventory")
	var payload: Variant = panel.call("_get_drag_payload", 0)
	var desktop_drag_allowed: bool = panel.call("_can_drop", 1, payload)
	panel.call("_drop", 1, payload)
	var moved: Array = game.get("inventory_layout")
	var moved_ok := (moved[0] as Dictionary).is_empty() and str((moved[1] as Dictionary).get("item_id", "")) == "wood" and int((moved[1] as Dictionary).get("count", 0)) == 4
	panel.call("_split_stack", 1, true)
	var split: Array = game.get("inventory_layout")
	var separated_total := 0
	for slot_variant in split:
		var slot: Dictionary = slot_variant
		if str(slot.get("item_id", "")) == "wood":
			separated_total += int(slot.get("count", 0))
	var touch_panel: Control = ArtSnapshotInventoryPanel.new()
	root.add_child(touch_panel)
	touch_panel.call("setup", game, true)
	touch_panel.call("_on_slot_pressed", 1)
	touch_panel.call("_on_slot_pressed", 2)
	var touch_layout: Array = game.get("inventory_layout")
	var touch_move_ok := (touch_layout[1] as Dictionary).is_empty() and str((touch_layout[2] as Dictionary).get("item_id", "")) == "wood"
	touch_panel.queue_free()
	return desktop_drag_allowed and moved_ok and separated_total == 4 and touch_move_ok


func _textures_differ(left: Texture2D, right: Texture2D) -> bool:
	if left.get_size() != right.get_size():
		return true
	var left_image := left.get_image()
	var right_image := right.get_image()
	for y in range(left_image.get_height()):
		for x in range(left_image.get_width()):
			if left_image.get_pixel(x, y) != right_image.get_pixel(x, y):
				return true
	return false
