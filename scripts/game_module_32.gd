extends "res://scripts/game_module_31.gd"


func _initialize_village_raid() -> void:
	village_raid = {
		"id": "raid_%s_%s" % [village_id, dungeon_id],
		"state": "locked",
		"source_dungeon_id": dungeon_id,
		"target_x": village_center.x,
		"target_y": village_center.y,
		"warning_timer": 0.0,
		"warning_total": VILLAGE_RAID_WARNING_SECONDS,
		"tower_timer": 0.0,
	}


func _closest_raid_district_cell() -> Vector2i:
	var nearest := village_center
	var nearest_distance := _cell_center(village_center).distance_to(_cell_center(dungeon_center))
	for cell_variant in city_buildings:
		var cell: Vector2i = cell_variant
		if str(city_buildings[cell].get("kind", "")) != "settlement_beacon":
			continue
		var distance := _cell_center(cell).distance_to(_cell_center(dungeon_center))
		if distance < nearest_distance:
			nearest = cell
			nearest_distance = distance
	return nearest


func _village_raid_target_cell() -> Vector2i:
	if str(village_raid.get("state", "locked")) == "locked":
		return _closest_raid_district_cell()
	if not village_raid.has("target_x") or not village_raid.has("target_y"):
		return village_center
	var target := Vector2i(int(village_raid.get("target_x", village_center.x)), int(village_raid.get("target_y", village_center.y)))
	if target.x < 0 or target.y < 0 or target.x >= WORLD_SIZE or target.y >= WORLD_SIZE:
		return village_center
	return target


func _city_building_count_in_district(kind: String, district: Vector2i) -> int:
	var count := 0
	for cell_variant in city_buildings:
		var cell: Vector2i = cell_variant
		if str(city_buildings[cell].get("kind", "")) != kind:
			continue
		if Vector2(cell).distance_to(Vector2(district)) <= VILLAGE_BUILD_RADIUS_TILES:
			count += 1
	return count


func _raid_target_name() -> String:
	return "vila" if _village_raid_target_cell() == village_center else "distrito urbano"


func _advance_village_tower(delta: float) -> void:
	var district := _village_raid_target_cell()
	if _city_building_count_in_district("watchtower", district) == 0:
		return
	raid_tower_timer = maxf(0.0, raid_tower_timer - delta)
	if raid_tower_timer > 0.0:
		return
	raid_tower_timer = 4.0
	var target_position := _cell_center(district)
	var nearest_id := ""
	var nearest_distance := TILE_SIZE * 8.0
	for unit_id in raid_units:
		var unit: Dictionary = raid_units[unit_id]
		var distance := Vector2(unit.get("position", Vector2.ZERO)).distance_to(target_position)
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_id = str(unit_id)
	if nearest_id.is_empty():
		return
	var target: Dictionary = raid_units[nearest_id]
	target["health"] = int(target.get("health", 1)) - 1
	if int(target["health"]) <= 0:
		raid_units.erase(nearest_id)
		if raid_units.is_empty():
			_resolve_village_raid("repelled")
	else:
		raid_units[nearest_id] = target


func _resolve_village_raid(result: String) -> void:
	if not ["active", "warning"].has(str(village_raid.get("state", ""))):
		return
	var target := _village_raid_target_cell()
	if result == "reached_town":
		var walls := mini(5, _city_building_count_in_district("wall", target))
		var towers := _city_building_count_in_district("watchtower", target)
		var damage := maxi(5, 25 - walls * 3 - towers * 5)
		city_integrity = maxi(1, city_integrity - damage)
		village_reputation = clampi(village_reputation - 5, -100, 100)
		status_message = "A invasão chegou à %s: cidade -%d de integridade e -5 de reputação. Ela resistiu." % [_raid_target_name(), damage]
	else:
		village_reputation = clampi(village_reputation + 5, -100, 100)
		status_message = "A invasão da dungeon foi repelida: +5 de reputação da vila."
	village_raid["state"] = result
	village_raid["warning_timer"] = 0.0
	raid_units.clear()
	if target == village_center:
		_set_village_sheltering(false)
	queue_redraw()
