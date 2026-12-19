extends "res://tests/verify_module_39.gd"


func _verify_core_10() -> bool:
	return await _verify_update_063()


func _verify_update_063() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var inventory: Dictionary = game.get("inventory")
	inventory["iron_plate"] = 25
	game.set("inventory", inventory)
	game.set("shipyard_open", true)
	if not _expect(not bool(game.call("_transfer_item_to_ship", "iron_plate")) and int(game.get("inventory").get("iron_plate", 0)) == 25, "The player should not load cargo without an installed hold."):
		game.queue_free()
		return false
	var modules: Dictionary = {
		Vector2i.ZERO: "core",
		Vector2i(1, 0): "hull",
		Vector2i(2, 0): "engine",
		Vector2i(2, 1): "engine",
		Vector2i(1, 1): "tank",
		Vector2i(3, 0): "cargo_hold",
	}
	game.set("ship_modules", modules)
	var empty_stats: Dictionary = game.call("_ship_stats")
	if not _expect(int(empty_stats.get("cargo_capacity", 0)) == 24 and int(empty_stats.get("cargo_used", -1)) == 0 and bool(empty_stats.get("ready", false)), "One hold should provide finite capacity and a connected ship should remain ready while empty."):
		game.queue_free()
		return false
	for unit_index in range(24):
		if not bool(game.call("_transfer_item_to_ship", "iron_plate")):
			game.queue_free()
			return _expect(false, "An installed cargo hold should accept items until its capacity is reached.")
	var cargo: Dictionary = game.get("ship_cargo")
	inventory = game.get("inventory")
	if not _expect(int(cargo.get("iron_plate", 0)) == 24 and int(inventory.get("iron_plate", 0)) == 1, "Loading cargo should transfer one unit at a time without losing inventory."):
		game.queue_free()
		return false
	var loaded_stats: Dictionary = game.call("_ship_stats")
	if not _expect(int(loaded_stats.get("mass", 0)) == int(empty_stats.get("mass", 0)) + 3 and bool(loaded_stats.get("ready", false)), "Eight cargo units should add one mass while the full hold stays within this ship's thrust."):
		game.queue_free()
		return false
	if not _expect(not bool(game.call("_transfer_item_to_ship", "iron_plate")) and int(game.get("inventory").get("iron_plate", 0)) == 1, "A full hold should reject another unit without consuming it."):
		game.queue_free()
		return false
	game.set("ship_orbital", true)
	if not _expect(bool(game.call("_transfer_item_from_ship", "iron_plate")) and int(game.get("ship_cargo").get("iron_plate", 0)) == 23, "The launchpad workshop should manage cargo remotely while the ship stays in orbit."):
		game.queue_free()
		return false
	if not bool(game.call("_transfer_item_to_ship", "iron_plate")):
		game.queue_free()
		return _expect(false, "Remote loading should work after unloading a unit.")
	game.call("_remove_ship_module", Vector2i(3, 0))
	if not _expect(game.get("ship_modules").has(Vector2i(3, 0)) and int(game.get("ship_cargo").get("iron_plate", 0)) == 24, "A hold cannot be removed while its stored items exceed the remaining capacity."):
		game.queue_free()
		return false
	var system: Dictionary = game.call("_local_star_system")
	var routes: Array = system.get("routes", [])
	if routes.is_empty():
		game.queue_free()
		return _expect(false, "The local orbital system should provide a route for cargo mass verification.")
	var route: Dictionary = routes[0]
	var from_id := str(route.get("from", ""))
	var to_id := str(route.get("to", ""))
	var distance := float(game.call("_ship_route_distance", from_id, to_id))
	var expected_cost := maxi(1, ceili(distance * float(loaded_stats["mass"]) / float(loaded_stats["thrust"])))
	if not _expect(int(game.call("_ship_route_cost", from_id, to_id)) == expected_cost, "Orbital route fuel cost should use the cargo-loaded mass and engine thrust."):
		game.queue_free()
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var payload: Variant = JSON.parse_string(save_file.get_as_text()) if save_file != null else null
	if save_file != null:
		save_file.close()
	var saved_design: Dictionary = payload.get("ship_design", {}) if payload is Dictionary else {}
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_design.get("cargo", {}).get("iron_plate", 0)) == 24, "The current save should persist the ship cargo."):
		game.queue_free()
		return false
	game.set("ship_cargo", {})
	game.call("_load_game")
	if not _expect(int(game.get("ship_cargo").get("iron_plate", 0)) == 24, "Loading should restore the complete ship cargo hold."):
		game.queue_free()
		return false
	var old_save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var old_payload: Variant = JSON.parse_string(old_save_file.get_as_text()) if old_save_file != null else null
	if old_save_file != null:
		old_save_file.close()
	if old_payload is Dictionary:
		var old_design: Dictionary = old_payload.get("ship_design", {})
		old_design.erase("cargo")
		old_payload["ship_design"] = old_design
		var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
		legacy_file.store_string(JSON.stringify(old_payload))
		legacy_file.close()
	game.call("_load_game")
	if not _expect(game.get("ship_cargo").is_empty(), "Older v43 ship saves without a cargo field should load empty."):
		game.queue_free()
		return false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	game.queue_free()
	return true
