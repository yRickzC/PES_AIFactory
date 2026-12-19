extends "res://tests/verify_module_30.gd"

const InventoryPanelScript = preload("res://scripts/inventory_panel.gd")
const BiomeClimate = preload("res://scripts/biome_climate.gd")


func _verify_core_04() -> bool:
	if not await _verify_update_054():
		return false
	return await super._verify_core_04()


func _verify_update_054() -> bool:
	var source_inventory := {"wood": 130, "iron_plate": 5}
	var layout: Array = InventoryPanelScript.normalize_layout([], source_inventory)
	var totals: Dictionary = {}
	for row_variant in layout:
		if not row_variant is Dictionary or row_variant.is_empty():
			continue
		var row: Dictionary = row_variant
		var item_id := str(row.get("item_id", ""))
		var count := int(row.get("count", 0))
		totals[item_id] = int(totals.get(item_id, 0)) + count
		if not _expect(count > 0 and count <= 64, "Inventory slots should contain valid stacks capped at 64."):
			return false
	if not _expect(layout.size() >= 36 and int(totals.get("wood", 0)) == 130 and int(totals.get("iron_plate", 0)) == 5, "The Minecraft-style grid should preserve all aggregate inventory across stacks."):
		return false

	var fixture: Array = [{"item_id": "wood", "count": 50}, {"item_id": "wood", "count": 20}, {}]
	var merged: Array = InventoryPanelScript.move_stacks(fixture, 0, 1)
	if not _expect(int(merged[0].get("count", 0)) == 6 and int(merged[1].get("count", 0)) == 64, "Dragging matching stacks should merge up to the stack limit and leave the remainder."):
		return false
	var split_one: Array = InventoryPanelScript.split_stack_amount(fixture, 0, 1)
	if not _expect(int(split_one[0].get("count", 0)) == 49 and int(split_one[2].get("count", 0)) == 1, "Right-click splitting should move one item into an empty slot."):
		return false
	var split_half: Array = InventoryPanelScript.split_stack(fixture, 0)
	if not _expect(int(split_half[0].get("count", 0)) == 25 and int(split_half[2].get("count", 0)) == 25, "The visible split control should divide a stack evenly."):
		return false
	var swapped: Array = InventoryPanelScript.move_stacks([{"item_id": "wood", "count": 5}, {"item_id": "stone", "count": 3}], 0, 1)
	if not _expect(str(swapped[0].get("item_id", "")) == "stone" and str(swapped[1].get("item_id", "")) == "wood", "Dragging unlike items should swap their slots."):
		return false

	var climate := BiomeClimate.new()
	climate.configure(77291)
	var sample := climate.sample(Vector2i(23, 41), 0.18, 96)
	if not _expect(sample == climate.sample(Vector2i(23, 41), 0.18, 96) and float(sample["temperature"]) >= 0.0 and float(sample["temperature"]) <= 1.0 and float(sample["moisture"]) >= 0.0 and float(sample["moisture"]) <= 1.0, "Biome V2 temperature and moisture should be deterministic normalized values."):
		return false
	var biomes := {Vector2i(4, 5): "forest", Vector2i(5, 5): "desert"}
	var blends: Dictionary = BiomeClimate.visual_blends(biomes, {}, 12, 2)
	if not _expect(str(blends[Vector2i(4, 5)]["secondary_biome"]) == "desert" and float(blends[Vector2i(4, 5)]["blend_weight"]) > 0.0 and float(blends[Vector2i(5, 5)]["blend_weight"]) > 0.0, "Adjacent biome edges should receive a gradual visual blend on both sides."):
		return false

	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var debug_panel: Control = game.get("hud_panel")
	var touch_platform := OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	if not _expect(debug_panel != null and not debug_panel.visible and not bool(game.get("debug_hud_open")), "The developer panel should start closed."):
		game.queue_free()
		return false
	var f3 := InputEventKey.new()
	f3.pressed = true
	f3.keycode = KEY_F3
	game.call("_input", f3)
	if touch_platform:
		if not _expect(not debug_panel.visible, "F3 should keep developer information off touch and mobile screens."):
			game.queue_free()
			return false
	else:
		if not _expect(debug_panel.visible, "F3 should open the developer panel on desktop."):
			game.queue_free()
			return false
		game.call("_input", f3)
		if not _expect(not debug_panel.visible, "F3 should close the developer panel on desktop."):
			game.queue_free()
			return false
	if not _expect(float((game.get("normal_camera_zoom") as Vector2).x) > 1.0, "The normal camera should frame the player closer than the default zoom."):
		game.queue_free()
		return false

	var saved_layout: Array = [{"item_id": "wood", "count": 17}, {"item_id": "wood", "count": 53}]
	game.set("inventory", {"wood": 70, "credits": 20})
	game.set("inventory_layout", saved_layout)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "The inventory layout save should be readable."):
		game.queue_free()
		return false
	var payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_layout_payload: Array = payload.get("inventory_layout", []) if payload is Dictionary else []
	var layout_matches := saved_layout_payload.size() == saved_layout.size()
	for index in range(mini(saved_layout_payload.size(), saved_layout.size())):
		layout_matches = layout_matches and str(saved_layout_payload[index].get("item_id", "")) == str(saved_layout[index].get("item_id", "")) and int(saved_layout_payload[index].get("count", 0)) == int(saved_layout[index].get("count", 0))
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and layout_matches, "The current save should persist the arranged inventory stacks."):
		game.queue_free()
		return false
	game.set("inventory_layout", [])
	game.call("_load_game")
	if not _expect(game.get("inventory_layout") == saved_layout, "Loading the current save should restore the player's arranged inventory slots."):
		game.queue_free()
		return false
	var legacy: Dictionary = payload.duplicate(true)
	legacy["save_version"] = 41
	legacy.erase("inventory_layout")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(save_file != null, "Could not write the v41 inventory migration fixture."):
		game.queue_free()
		return false
	save_file.store_string(JSON.stringify(legacy))
	save_file.close()
	game.set("inventory_layout", saved_layout)
	game.call("_load_game")
	var migrated := _expect((game.get("inventory_layout") as Array).is_empty(), "Loading a v41 save should initialize the new slot arrangement without losing inventory counts.")
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	return migrated
