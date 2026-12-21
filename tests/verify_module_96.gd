extends "res://tests/verify_module_95.gd"

const RemoteFactorySurface = preload("res://scripts/planetary_expedition_world.gd")


func _verify_core_65() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var body_id := "moon_orbit"
	var second_body_id := "dry_orbit"
	var seed_value := 91427
	game.set("world_seed", seed_value)
	game.set("surveyed_body_ids", {body_id: true, second_body_id: true})
	var report: Dictionary = game.call("_build_orbital_survey_report", body_id)
	var generator = RemoteFactorySurface.new()
	var surface: Dictionary = generator.generate(seed_value, body_id, str(report.get("body_class", "moon")), report, 80)
	var second_report: Dictionary = game.call("_build_orbital_survey_report", second_body_id)
	var second_surface: Dictionary = generator.generate(seed_value, second_body_id, str(second_report.get("body_class", "arid")), second_report, 80)
	var smelter_cell: Vector2i = surface.get("spawn", Vector2i.ZERO)
	var terrain: Dictionary = surface.get("terrain", {})
	var depot_cell := Vector2i(-1, -1)
	for direction in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]:
		var candidate: Vector2i = smelter_cell + direction
		if int(terrain.get(candidate, 1)) != 1:
			depot_cell = candidate
			break
	var cells_ok := not report.is_empty() and depot_cell.x >= 0 and int(terrain.get(smelter_cell, 1)) != 1
	var factory_rows: Array[Dictionary] = [
		{"x": smelter_cell.x, "y": smelter_cell.y, "data": {"kind": "smelter", "direction": 0, "ore_buffer": {"iron_ore": 1}, "timer": 2.0}},
		{"x": depot_cell.x, "y": depot_cell.y, "data": {"kind": "storage_depot", "direction": 0, "stored_items": {}}},
	]
	var second_spawn: Vector2i = second_surface.get("spawn", Vector2i.ZERO)
	var second_factory_rows: Array[Dictionary] = [
		{"x": second_spawn.x, "y": second_spawn.y, "data": {"kind": "smelter", "direction": 0, "ore_buffer": {"iron_ore": 1}, "timer": 2.0}},
	]
	game.set("planetary_expedition_worlds", {
		body_id: {"deposits": [], "factory_buildings": factory_rows, "lava_foundations": [], "factory_stock": {}},
		second_body_id: {"deposits": [], "factory_buildings": second_factory_rows, "lava_foundations": [], "factory_stock": {}},
	})
	var home_buildings: Dictionary = game.get("buildings")
	home_buildings[Vector2i(1, 1)] = {"kind": "sentinel"}
	game.set("buildings", home_buildings)
	var inventory: Dictionary = game.get("inventory")
	var carried_iron_before := int(inventory.get("iron_plate", 0))
	game.call("_advance_factory", 0.5)
	var waits_for_tick := (game.get("planetary_expedition_worlds")[body_id].get("factory_stock", {}) as Dictionary).is_empty()
	game.call("_advance_factory", 0.5)
	var remote_state: Dictionary = game.get("planetary_expedition_worlds")[body_id]
	var remote_stock: Dictionary = remote_state.get("factory_stock", {})
	var second_state: Dictionary = game.get("planetary_expedition_worlds")[second_body_id]
	var second_stock: Dictionary = second_state.get("factory_stock", {})
	var remote_production_ok := int(remote_stock.get("iron_plate", 0)) == 1 and int(second_stock.get("iron_plate", 0)) == 1 and int((game.get("inventory") as Dictionary).get("iron_plate", 0)) == carried_iron_before
	var home_preserved := str((game.get("buildings") as Dictionary).get(Vector2i(1, 1), {}).get("kind", "")) == "sentinel"
	var saved: Dictionary = game.call("_serialize_planetary_expedition")
	var saved_row := _remote_factory_world_row(saved, body_id)
	var saved_second_row := _remote_factory_world_row(saved, second_body_id)
	var save_ok := int((saved_row.get("factory_stock", {}) as Dictionary).get("iron_plate", 0)) == 1 and int((saved_second_row.get("factory_stock", {}) as Dictionary).get("iron_plate", 0)) == 1

	var restore_game: Node = MAIN_SCENE.instantiate()
	root.add_child(restore_game)
	await process_frame
	restore_game.set_process(false)
	restore_game.set("world_seed", seed_value)
	restore_game.call("_deserialize_planetary_expedition", {"planetary_expedition": saved}, 64)
	var restored_state: Dictionary = (restore_game.get("planetary_expedition_worlds") as Dictionary).get(body_id, {})
	var restored_second_state: Dictionary = (restore_game.get("planetary_expedition_worlds") as Dictionary).get(second_body_id, {})
	var round_trip_ok := int((restored_state.get("factory_stock", {}) as Dictionary).get("iron_plate", 0)) == 1 and int((restored_second_state.get("factory_stock", {}) as Dictionary).get("iron_plate", 0)) == 1
	var legacy: Dictionary = saved.duplicate(true)
	for row_variant in legacy.get("worlds", []):
		if row_variant is Dictionary:
			(row_variant as Dictionary).erase("factory_stock")
	restore_game.call("_deserialize_planetary_expedition", {"planetary_expedition": legacy}, 63)
	var migrated_state: Dictionary = (restore_game.get("planetary_expedition_worlds") as Dictionary).get(body_id, {})
	var migrated_second_state: Dictionary = (restore_game.get("planetary_expedition_worlds") as Dictionary).get(second_body_id, {})
	var migration_ok := (migrated_state.get("factory_stock", {}) as Dictionary).is_empty() and (migrated_second_state.get("factory_stock", {}) as Dictionary).is_empty()
	restore_game.call("_deserialize_planetary_expedition", {"planetary_expedition": saved}, 64)
	restore_game.set("planetary_expedition_body_id", body_id)
	restore_game.set("planetary_expedition_active", true)
	restore_game.set("planetary_expedition_layer", "surface")
	restore_game.set("current_layer", "expedition")
	restore_game.set("planetary_expedition_surface", generator.generate(seed_value, body_id, str(report.get("body_class", "moon")), report, 80))
	restore_game.set("inventory", {})
	restore_game.call("_apply_saved_planetary_factory")
	(restore_game.get_node("Player") as Node2D).position = restore_game.call("_cell_center", depot_cell)
	restore_game.call("_interact_surface_target")
	var collected_stock: Dictionary = restore_game.get("planetary_expedition_worlds")[body_id].get("factory_stock", {})
	var collected_second_stock: Dictionary = restore_game.get("planetary_expedition_worlds")[second_body_id].get("factory_stock", {})
	var collected_inventory: Dictionary = restore_game.get("inventory")
	var collection_ok := int(collected_inventory.get("iron_plate", 0)) == 1 and collected_stock.is_empty() and int(collected_second_stock.get("iron_plate", 0)) == 1
	var active_surface: Dictionary = restore_game.get("planetary_expedition_surface")
	var active_buildings: Dictionary = active_surface.get("buildings", {})
	var active_smelter: Dictionary = active_buildings.get(smelter_cell, {})
	active_smelter["ore_buffer"] = {"iron_ore": 1}
	active_smelter["timer"] = 2.0
	active_buildings[smelter_cell] = active_smelter
	active_surface["buildings"] = active_buildings
	restore_game.set("planetary_expedition_surface", active_surface)
	var active_worlds: Dictionary = restore_game.get("planetary_expedition_worlds")
	var active_state: Dictionary = active_worlds.get(body_id, {})
	active_state["factory_stock"] = {}
	active_worlds[body_id] = active_state
	restore_game.set("planetary_expedition_worlds", active_worlds)
	restore_game.set("inventory", {})
	restore_game.call("_advance_factory", 1.0)
	var active_output := int((restore_game.get("inventory") as Dictionary).get("iron_plate", 0)) == 1
	var active_stock: Dictionary = (restore_game.get("planetary_expedition_worlds") as Dictionary)[body_id].get("factory_stock", {})
	var single_active_tick := active_output and active_stock.is_empty()

	game.queue_free()
	restore_game.queue_free()
	return _expect(cells_ok and waits_for_tick and remote_production_ok and home_preserved and save_ok and round_trip_ok and migration_ok and collection_ok and single_active_tick, "Update 0.135 should keep visited planetary factories running on in-game time, preserve their stock per body across v64 saves, migrate v63 saves, transfer stock only at a local depot and avoid a duplicate active-body tick (cells=%s wait=%s remote=%s home=%s save=%s load=%s migration=%s collect=%s active=%s)." % [cells_ok, waits_for_tick, remote_production_ok, home_preserved, save_ok, round_trip_ok, migration_ok, collection_ok, single_active_tick])


func _remote_factory_world_row(payload: Dictionary, body_id: String) -> Dictionary:
	for row_variant in payload.get("worlds", []):
		if row_variant is Dictionary and str((row_variant as Dictionary).get("body_id", "")) == body_id:
			return row_variant
	return {}
