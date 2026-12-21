extends "res://tests/verify_module_85.gd"


func _verify_core_56() -> bool:
	var old_save := _read_city_test_save()
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var pad := Vector2i(10, 10)
	var near_depot := Vector2i(10, 13)
	var far_depot := Vector2i(10, 14)
	game.set("current_layer", "surface")
	game.set("orbital_survey_unlocked", true)
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "home_orbit")
	game.set("ship_modules", {})
	game.set("ship_finishes", {})
	var test_buildings: Dictionary = {
		pad: _core56_building("orbital_launch_pad"),
		near_depot: _core56_building("storage_depot"),
		far_depot: _core56_building("storage_depot"),
	}
	var distant: Dictionary = test_buildings[far_depot]
	distant["stored_items"] = {"circuit": 4}
	test_buildings[far_depot] = distant
	game.set("buildings", test_buildings)
	var inventory: Dictionary = game.get("inventory")
	inventory.clear()
	inventory["silicon_wafer"] = 1
	inventory["structural_alloy"] = 1
	game.call("_open_ship_workshop", pad)
	var far_depot_ignored: Dictionary = game.call("_ship_missing_cost", "core")
	_deliver_core56_item(game, near_depot, "circuit")
	_deliver_core56_item(game, near_depot, "circuit")
	_deliver_core56_item(game, near_depot, "steel_plate")
	var core_ready: bool = (game.call("_ship_missing_cost", "core") as Dictionary).is_empty()
	game.call("_select_ship_module", "core")
	game.call("_on_ship_cell_pressed", Vector2i.ZERO)
	var core_built := str((game.get("ship_modules") as Dictionary).get(Vector2i.ZERO, "")) == "core"
	var near_items: Dictionary = (game.get("buildings") as Dictionary)[near_depot].get("stored_items", {})
	var circuit_paid := int(near_items.get("circuit", 0)) == 0 and int(near_items.get("steel_plate", 0)) == 1 and int(inventory.get("silicon_wafer", 0)) == 0
	game.call("_select_ship_module", "hull")
	game.call("_on_ship_cell_pressed", Vector2i.ZERO)
	near_items = (game.get("buildings") as Dictionary)[near_depot].get("stored_items", {})
	var blocked_placement_kept_stock := int(near_items.get("steel_plate", 0)) == 1 and int(inventory.get("structural_alloy", 0)) == 1
	game.call("_save_game")
	game.call("_load_game")
	var loaded_buildings: Dictionary = game.get("buildings")
	near_items = loaded_buildings.get(near_depot, {}).get("stored_items", {})
	var save_kept_stock := int(near_items.get("steel_plate", 0)) == 1 and int((game.get("ship_modules") as Dictionary).size()) == 1
	game.call("_open_ship_workshop", pad)
	game.call("_select_ship_module", "hull")
	game.call("_on_ship_cell_pressed", Vector2i.RIGHT)
	var built_from_mixed_sources := str((game.get("ship_modules") as Dictionary).get(Vector2i.RIGHT, "")) == "hull"
	var consumed_exactly := int(((game.get("buildings") as Dictionary)[near_depot].get("stored_items", {})).get("steel_plate", 0)) == 0 and int((game.get("inventory") as Dictionary).get("structural_alloy", 0)) == 0
	game.call("_select_ship_module", "engine")
	var shortages: Dictionary = game.call("_ship_missing_cost", "engine")
	var missing_kept_stock := not shortages.is_empty() and int(((game.get("buildings") as Dictionary)[far_depot].get("stored_items", {})).get("circuit", 0)) == 4
	game.queue_free()
	await process_frame
	_restore_city_test_save(old_save)
	var passed: bool = int(far_depot_ignored.get("circuit", 0)) == 2 and core_ready and core_built and circuit_paid and blocked_placement_kept_stock and save_kept_stock and built_from_mixed_sources and consumed_exactly and missing_kept_stock
	return _expect(passed, "Update 0.125 factory shipyard checks: far=%s ready=%s core=%s paid=%s blocked=%s save=%s hull=%s exact=%s shortage=%s." % [far_depot_ignored.get("circuit", 0) == 2, core_ready, core_built, circuit_paid, blocked_placement_kept_stock, save_kept_stock, built_from_mixed_sources, consumed_exactly, missing_kept_stock])


func _deliver_core56_item(game: Node, depot_cell: Vector2i, item: String) -> void:
	var belt_cell := depot_cell + Vector2i.RIGHT
	var buildings: Dictionary = game.get("buildings")
	var belt := _core56_building("belt")
	belt["direction"] = 2
	belt["cargo"] = item
	buildings[belt_cell] = belt
	game.call("_advance_factory_logistics", belt_cell, belt, "belt", 1.0)


func _core56_building(kind: String) -> Dictionary:
	return {
		"kind": kind, "direction": 0, "cargo": "", "wire_output": 0, "wire_output_kind": "",
		"input_buffer": {}, "circuit_output": 0, "splitter_next_output": 0, "splitter_filter_item": "",
		"merger_next_input": 0, "merger_input_priority": 0, "cross_horizontal_cargo": "",
		"cross_horizontal_direction": 0, "cross_horizontal_next_input": 0, "cross_vertical_cargo": "",
		"cross_vertical_direction": 0, "cross_vertical_next_input": 0, "stored_items": {},
		"storage_output_next_item": 0, "storage_output_filter": "", "ore_buffer": {},
		"smelter_recipe_mode": "automatic", "timer": 0.0, "crop_state": "empty", "crop_timer": 0.0,
		"fluid_cargo": "", "fluid_timer": 0.0, "crude_oil": 0, "power_charge": 0, "power_timer": 0.0,
	}
