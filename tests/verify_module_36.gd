extends "res://tests/verify_module_35.gd"

func _verify_core_06() -> bool:
	if not await _verify_update_059():
		return false
	return await super._verify_core_06()


func _verify_update_059() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var touch_ui: Node = GameUIScript.new()
	root.add_child(touch_ui)
	touch_ui.call("setup", game, true)
	var build_buttons: Dictionary = touch_ui.get("_build_buttons")
	if not _expect(build_buttons.has("settlement_beacon"), "The touch hotbar should offer the urban marker."):
		touch_ui.queue_free()
		game.queue_free()
		return false
	(build_buttons["settlement_beacon"] as Button).emit_signal("pressed")
	if not _expect(str(game.get("selected_building")) == "settlement_beacon", "Touching the urban marker button should select it for construction."):
		touch_ui.queue_free()
		game.queue_free()
		return false
	game.set("selected_building", "")
	var shortcut := InputEventKey.new()
	shortcut.keycode = KEY_F6
	shortcut.shift_pressed = true
	shortcut.pressed = true
	game.call("_input", shortcut)
	if not _expect(str(game.get("selected_building")) == "settlement_beacon", "Shift+F6 should select the urban marker on desktop."):
		touch_ui.queue_free()
		game.queue_free()
		return false
	game.set("selected_building", "settlement_beacon")
	var beacon_cell := _find_city_marker_cell(game)
	if not _expect(beacon_cell.x >= 0, "The urban marker test needs safe terrain outside the village district."):
		touch_ui.queue_free()
		game.queue_free()
		return false
	var village_center: Vector2i = game.get("village_center")
	if not _expect(not bool(game.call("_can_place_city_building_preview", village_center + Vector2i(2, 0))), "A marker should not be placeable inside the initial village district."):
		touch_ui.queue_free()
		game.queue_free()
		return false
	var player: Node2D = game.get_node("Player")
	player.position = game.call("_cell_center", beacon_cell)
	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = 8
	inventory["stone"] = 6
	inventory["iron_plate"] = 2
	game.set("inventory", inventory)
	game.call("_place_building", beacon_cell)
	var city_buildings: Dictionary = game.get("city_buildings")
	if not _expect(str(city_buildings.get(beacon_cell, {}).get("kind", "")) == "settlement_beacon" and int(inventory.get("wood", -1)) == 0 and int(inventory.get("stone", -1)) == 0 and int(inventory.get("iron_plate", -1)) == 0 and str(game.get("status_message")).contains("novo distrito"), "Constructing the marker should pay its cost and unlock a 10-tile district."):
		touch_ui.queue_free()
		game.queue_free()
		return false
	var away_direction := (Vector2(beacon_cell) - Vector2(village_center)).normalized()
	var outside_cell := Vector2i(roundi(float(beacon_cell.x) + away_direction.x * 11.0), roundi(float(beacon_cell.y) + away_direction.y * 11.0))
	if not _expect(bool(game.call("_city_building_near_district", beacon_cell + Vector2i(8, 0))) and not bool(game.call("_city_building_near_district", outside_cell)), "The marker should open exactly its 10-tile radius without extending beyond it."):
		touch_ui.queue_free()
		game.queue_free()
		return false
	game.set("selected_building", "wall")
	var wall_cell := _find_city_wall_cell(game, beacon_cell)
	if not _expect(wall_cell.x >= 0, "A free wall cell should be available inside the new district."):
		touch_ui.queue_free()
		game.queue_free()
		return false
	player.position = game.call("_cell_center", wall_cell)
	inventory["wood"] = 2
	inventory["stone"] = 3
	game.set("inventory", inventory)
	game.call("_place_building", wall_cell)
	city_buildings = game.get("city_buildings")
	if not _expect(str(city_buildings.get(wall_cell, {}).get("kind", "")) == "wall" and not bool(game.call("_can_place_city_building_preview", outside_cell)), "Existing city walls should build in the new district and remain blocked outside every district."):
		touch_ui.queue_free()
		game.queue_free()
		return false
	game.call("_save_game")
	var file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.READ)
	var saved_payload: Variant = JSON.parse_string(file.get_as_text()) if file != null else null
	if file != null:
		file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The urban marker should keep the current save version."):
		touch_ui.queue_free()
		game.queue_free()
		return false
	game.call("_load_game")
	await process_frame
	city_buildings = game.get("city_buildings")
	var restored := city_buildings.has(beacon_cell) and city_buildings.has(wall_cell) and bool(game.call("_city_building_near_district", wall_cell))
	touch_ui.queue_free()
	game.queue_free()
	await process_frame
	return _expect(restored, "Loading the current save should restore the urban marker, the district wall and the expanded construction radius.")


func _find_city_marker_cell(game: Node) -> Vector2i:
	var player: Node2D = game.get_node("Player")
	var original_position := player.position
	var village_center: Vector2i = game.get("village_center")
	for y_offset in range(-24, 25):
		for x_offset in range(-24, 25):
			var cell := village_center + Vector2i(x_offset, y_offset)
			player.position = game.call("_cell_center", cell)
			if bool(game.call("_can_place_city_building_preview", cell)):
				return cell
	player.position = original_position
	return Vector2i(-1, -1)


func _find_city_wall_cell(game: Node, beacon_cell: Vector2i) -> Vector2i:
	var player: Node2D = game.get_node("Player")
	var original_position := player.position
	for y_offset in range(-9, 10):
		for x_offset in range(-9, 10):
			var cell := beacon_cell + Vector2i(x_offset, y_offset)
			player.position = game.call("_cell_center", cell)
			if bool(game.call("_can_place_city_building_preview", cell)):
				return cell
	player.position = original_position
	return Vector2i(-1, -1)
