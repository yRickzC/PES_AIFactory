extends "res://tests/verify_module_43.gd"

func _verify_core_14() -> bool:
	var empty_game: Node = await _city_test_game()
	empty_game.call("_advance_village", 240.0)
	var empty_arrivals := _city_newcomers(empty_game)
	if not _expect(empty_arrivals == 0 and (empty_game.get("villagers") as Dictionary).size() == 4, "The village should retain its four original residents and attract nobody without a residential house."):
		empty_game.queue_free()
		return false
	empty_game.queue_free()

	var game: Node = await _city_test_game()
	var house_cells := _build_city_houses(game, 9)
	if not _expect(house_cells.size() == 9 and game.call("_city_capacity") == 13, "Residential houses should cost materials, fit the district and add one capacity each."):
		game.queue_free()
		return false
	var ui: Node = game.get("game_ui")
	if not _expect((ui.get("_build_buttons") as Dictionary).has("residential_house") and PixelItemArt.texture_for("residential_house").get_image().get_data() != PixelItemArt.texture_for("home").get_image().get_data(), "The new house should have a construction button and a distinct pixel-art icon."):
		game.queue_free()
		return false
	game.call("_advance_village", 239.0)
	if not _expect(_city_newcomers(game) == 0, "A vacant house should wait through a complete in-game day before attracting a resident."):
		game.queue_free()
		return false
	game.call("_advance_village", 1.0)
	var first_resident := _first_city_resident(game)
	if not _expect(_city_newcomers(game) == 1 and int(game.get("city_last_arrival_day")) == 1 and not first_resident.is_empty(), "A house that has been vacant for one full day should receive exactly one newcomer."):
		game.queue_free()
		return false
	var seed := int(game.get("world_seed"))
	var second_game: Node = await _city_test_game()
	second_game.set("world_seed", seed)
	second_game.call("_generate_world")
	(second_game.get_node("Player") as Node2D).global_position = second_game.call("_cell_center", second_game.get("village_center"))
	var second_houses := _build_city_houses(second_game, 9)
	second_game.call("_advance_village", 240.0)
	var second_resident := _first_city_resident(second_game)
	if not _expect(second_houses == house_cells and str(second_resident.get("id", "")) == str(first_resident.get("id", "")) and str(second_resident.get("name", "")) == str(first_resident.get("name", "")) and int(second_resident.get("species_seed", 0)) == int(first_resident.get("species_seed", -1)) and str(second_resident.get("role", "")) == str(first_resident.get("role", "")), "The same world seed and arrival sequence should generate the same resident identity, species and profession."):
		game.queue_free()
		second_game.queue_free()
		return false
	second_game.queue_free()

	for expected_arrivals in range(2, 9):
		game.call("_advance_village", 240.0)
		if not _expect(_city_newcomers(game) == expected_arrivals, "The city should add at most one resident per game day."):
			game.queue_free()
			return false
	game.call("_advance_village", 240.0)
	var events: Array = game.call("_get_world_event_history")
	var arrivals := 0
	for event in events:
		if str(event.get("type", "")) == "settlement_arrival":
			arrivals += 1
	if not _expect(_city_newcomers(game) == 8 and arrivals == 8 and int(game.call("_city_house_occupancy").x) == 8 and int(game.call("_city_house_occupancy").y) == 1, "The city should stop at eight newcomers and record one causal arrival event per occupied house."):
		game.queue_free()
		return false
	ui.call("refresh", game)
	if not _expect(str(ui.get("_top_status").text).contains("Vila 12/13 · casas 8 ocupadas, 1 vagas"), "The player HUD should show population, capacity and house occupancy."):
		game.queue_free()
		return false

	var saved_ids: Array[String] = []
	for resident in (game.get("villagers") as Dictionary).values():
		if bool(resident.get("city_resident", false)):
			saved_ids.append(str(resident.get("id", "")))
	var old_save := _read_city_test_save()
	game.call("_save_game")
	game.call("_load_game")
	var restored_ids: Array[String] = []
	for resident in (game.get("villagers") as Dictionary).values():
		if bool(resident.get("city_resident", false)):
			restored_ids.append(str(resident.get("id", "")))
	events = game.call("_get_world_event_history")
	var restored_arrivals := 0
	for event in events:
		if str(event.get("type", "")) == "settlement_arrival":
			restored_arrivals += 1
	var restored_houses: Dictionary = game.get("city_buildings")
	var occupied_after_load := int(game.call("_city_house_occupancy").x)
	var save_ok := restored_ids.size() == 8 and restored_arrivals == 8 and occupied_after_load == 8 and restored_ids == saved_ids and int(game.get("city_arrival_sequence")) == 8
	_restore_city_test_save(old_save)
	if not _expect(save_ok, "The current save should restore resident identities, house occupancy, arrival sequence and journal entries without duplicates."):
		game.queue_free()
		return false
	game.call("_advance_village", 240.0)
	if not _expect(_city_newcomers(game) == 8 and (game.call("_get_world_event_history") as Array).size() == events.size(), "Loading and advancing again should not create a duplicate resident or arrival record."):
		game.queue_free()
		return false

	var occupied_cell: Vector2i = house_cells[0]
	var player: Node2D = game.get_node("Player")
	player.global_position = game.call("_cell_center", occupied_cell)
	game.call("_interact_surface_target")
	if not _expect(str(game.get("status_message")).contains("Cidade · 12/13") and restored_houses.has(occupied_cell), "Inspecting a home should show the settlement overview and its population."):
		game.queue_free()
		return false
	game.call("_remove_city_building", occupied_cell)
	if not _expect((game.get("city_buildings") as Dictionary).has(occupied_cell), "An occupied residential house must not be dismantled."):
		game.queue_free()
		return false
	var vacant_cell: Vector2i = house_cells[8]
	player.global_position = game.call("_cell_center", vacant_cell)
	game.call("_remove_city_building", vacant_cell)
	var vacant_removed := not (game.get("city_buildings") as Dictionary).has(vacant_cell)
	game.queue_free()
	return _expect(vacant_removed, "A vacant residential house should use the existing safe dismantle flow.")


func _city_test_game() -> Node:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("current_layer", "surface")
	(game.get_node("Player") as Node2D).global_position = game.call("_cell_center", game.get("village_center"))
	game.set("world_event_history", [])
	return game


func _build_city_houses(game: Node, count: int) -> Array[Vector2i]:
	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = count * 8
	inventory["stone"] = count * 4
	game.set("inventory", inventory)
	game.call("_select_building", "residential_house")
	var center: Vector2i = game.get("village_center")
	var cells: Array[Vector2i] = []
	for y in range(center.y - 6, center.y + 7):
		for x in range(center.x - 6, center.x + 7):
			if cells.size() >= count:
				return cells
			var cell := Vector2i(x, y)
			if not bool(game.call("_can_place_city_building_preview", cell)):
				continue
			game.call("_place_city_building", cell)
			if (game.get("city_buildings") as Dictionary).has(cell):
				cells.append(cell)
	return cells


func _city_newcomers(game: Node) -> int:
	var count := 0
	for villager in (game.get("villagers") as Dictionary).values():
		if bool(villager.get("city_resident", false)):
			count += 1
	return count


func _first_city_resident(game: Node) -> Dictionary:
	for villager in (game.get("villagers") as Dictionary).values():
		if bool(villager.get("city_resident", false)):
			return villager
	return {}


func _read_city_test_save() -> Dictionary:
	if not FileAccess.file_exists(SAVE_PATH):
		return {"existed": false, "contents": ""}
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	return {"existed": file != null, "contents": file.get_as_text() if file != null else ""}


func _restore_city_test_save(previous: Dictionary) -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	if bool(previous.get("existed", false)):
		var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		if file != null:
			file.store_string(str(previous.get("contents", "")))
