extends "res://tests/verify_module_36.gd"


func _verify_core_07() -> bool:
	if not await _verify_update_060():
		return false
	return await super._verify_core_07()


func _verify_update_060() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var village_center: Vector2i = game.get("village_center")
	var direction := 1 if village_center.x + 18 < int(game.get("WORLD_SIZE")) else -1
	var beacon_cell := village_center + Vector2i(direction * 12, 0)
	var dungeon_cell := village_center + Vector2i(direction * 18, 0)
	var city_buildings: Dictionary = game.get("city_buildings")
	city_buildings.clear()
	city_buildings[village_center + Vector2i(0, 1)] = {"kind": "watchtower"}
	city_buildings[beacon_cell] = {"kind": "settlement_beacon"}
	city_buildings[beacon_cell + Vector2i(1, 0)] = {"kind": "wall"}
	city_buildings[beacon_cell + Vector2i(0, 1)] = {"kind": "watchtower"}
	game.set("city_buildings", city_buildings)
	game.set("dungeon_center", dungeon_cell)
	game.set("boss_defeated", false)
	game.set("world_day_count", 1)
	game.set("village_discovered", true)
	var raid: Dictionary = game.get("village_raid")
	raid["state"] = "locked"
	raid["warning_timer"] = 0.0
	game.set("village_raid", raid)
	if not _expect(int(game.call("_city_building_count_in_district", "watchtower", beacon_cell)) == 1 and int(game.call("_city_building_count_in_district", "watchtower", village_center)) == 1, "Each district should count only its own tower."):
		game.queue_free()
		return false
	if not _expect(bool(game.call("_village_raid_is_eligible")) and Vector2(beacon_cell).distance_to(Vector2(village_center)) == 12.0 and Vector2(dungeon_cell).distance_to(Vector2(village_center)) > 16.0, "The dungeon should reach the new district while remaining outside the original village raid radius."):
		game.queue_free()
		return false
	if not _expect(Vector2i(game.call("_closest_raid_district_cell")) == beacon_cell and str(game.call("_raid_target_name")) == "distrito urbano", "A nearby urban beacon should be selected as the closest raid target."):
		game.queue_free()
		return false
	var alert_player: AudioStreamPlayer = game.get("raid_alarm_player")
	alert_player.stream = null
	game.call("_advance_village_raid", 0.0)
	raid = game.get("village_raid")
	var villagers: Dictionary = game.get("villagers")
	if not _expect(str(raid.get("state", "")) == "warning" and int(raid.get("target_x", -1)) == beacon_cell.x and int(raid.get("target_y", -1)) == beacon_cell.y and is_equal_approx(float(raid.get("warning_total", 0.0)), 20.0), "The warning should store its district target and count only its local tower."):
		game.queue_free()
		return false
	for villager in villagers.values():
		if not _expect(not bool(villager.get("sheltering", false)), "A raid aimed at an empty marker district should not evacuate the village residents."):
			game.queue_free()
			return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	var payload: Variant = JSON.parse_string(save_file.get_as_text()) if save_file != null else null
	if save_file != null:
		save_file.close()
	var saved_raid: Dictionary = payload.get("village_raid", {}) if payload is Dictionary else {}
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_raid.get("target_x", -1)) == beacon_cell.x and int(saved_raid.get("target_y", -1)) == beacon_cell.y, "The new raid target should persist inside the current save."):
		game.queue_free()
		return false
	raid["target_x"] = village_center.x
	raid["target_y"] = village_center.y
	game.set("village_raid", raid)
	game.call("_load_game")
	game.set("dungeon_center", dungeon_cell)
	raid = game.get("village_raid")
	if not _expect(int(raid.get("target_x", -1)) == beacon_cell.x and int(raid.get("target_y", -1)) == beacon_cell.y, "Loading the current save should restore the fixed district target."):
		game.queue_free()
		return false
	var legacy_raid: Dictionary = game.call("_deserialize_village_raid", {"state": "warning"}, {"target_x": village_center.x, "target_y": village_center.y})
	if not _expect(int(legacy_raid.get("target_x", -1)) == village_center.x and int(legacy_raid.get("target_y", -1)) == village_center.y, "A legacy raid without target fields should migrate to the original village center."):
		game.queue_free()
		return false
	raid["warning_timer"] = 0.0
	game.set("village_raid", raid)
	game.set("raid_tower_timer", 10.0)
	game.call("_advance_village_raid", 0.0)
	var raid_units: Dictionary = game.get("raid_units")
	var start_distance := _sum_raid_distance(raid_units, beacon_cell, int(game.get("TILE_SIZE")))
	game.call("_advance_village_raid", 1.0)
	var advanced_units: Dictionary = game.get("raid_units")
	var end_distance := _sum_raid_distance(advanced_units, beacon_cell, int(game.get("TILE_SIZE")))
	if not _expect(start_distance > end_distance, "Raiders should march toward the selected urban district."):
		game.queue_free()
		return false
	city_buildings = game.get("city_buildings")
	city_buildings.erase(beacon_cell + Vector2i(0, 1))
	game.set("city_buildings", city_buildings)
	game.set("raid_tower_timer", 0.0)
	var health_before := _sum_raid_health(advanced_units)
	game.call("_advance_village_tower", 0.0)
	var health_without_local_tower := _sum_raid_health(game.get("raid_units"))
	if not _expect(health_without_local_tower == health_before, "A tower in another district should not shoot at this raid."):
		game.queue_free()
		return false
	city_buildings[beacon_cell + Vector2i(0, 1)] = {"kind": "watchtower"}
	game.set("city_buildings", city_buildings)
	game.set("raid_tower_timer", 0.0)
	game.call("_advance_village_tower", 0.0)
	var health_with_local_tower := _sum_raid_health(game.get("raid_units"))
	if not _expect(health_with_local_tower < health_without_local_tower, "A tower in the target district should damage its nearby raiders."):
		game.queue_free()
		return false
	game.call("_resolve_village_raid", "reached_town")
	var resolved := game.get("village_raid") as Dictionary
	var raid_reputation: int = game.get("village_reputation")
	var city_integrity: int = game.get("city_integrity")
	game.queue_free()
	await process_frame
	return _expect(str(resolved.get("state", "")) == "reached_town" and city_integrity == 83 and raid_reputation == -5, "A raid reaching an urban district should apply its local wall/tower protection and existing city consequences.")


func _sum_raid_distance(units: Dictionary, target: Vector2i, tile_size: int) -> float:
	var total := 0.0
	for unit in units.values():
		total += Vector2(unit.get("position", Vector2.ZERO)).distance_to(Vector2(target * tile_size) + Vector2(tile_size * 0.5, tile_size * 0.5))
	return total


func _sum_raid_health(units: Dictionary) -> int:
	var total := 0
	for unit in units.values():
		total += int(unit.get("health", 0))
	return total
