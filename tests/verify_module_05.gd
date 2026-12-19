extends "res://tests/verify_module_04.gd"

func _verify_city_defense(game: Node) -> bool:
	game.set("world_seed", 33111)
	game.call("_generate_world")
	game.set("current_layer", "surface")
	game.set("boss_defeated", false)
	var player: Node2D = game.get_node("Player")
	var village_center: Vector2i = game.get("village_center")
	player.position = _cell_center(village_center)
	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = 40
	inventory["stone"] = 40
	inventory["iron_plate"] = 4
	var wall_cell := _find_city_test_cell(game)
	if not _expect(wall_cell.x >= 0, "Could not find a free, buildable city cell for defense testing."):
		return false
	game.set("selected_building", "wall")
	game.call("_place_building", wall_cell)
	var city_buildings: Dictionary = game.get("city_buildings")
	if not _expect(str(city_buildings.get(wall_cell, {}).get("kind", "")) == "wall" and int(inventory.get("wood", 0)) == 38 and int(inventory.get("stone", 0)) == 37 and int(game.call("_village_defense_rating")) == 1, "A village wall should be placed inside town range and consume its listed materials."):
		return false
	var tower_cell := _find_city_test_cell(game)
	if not _expect(tower_cell.x >= 0, "Could not find a second city cell for the watchtower."):
		return false
	game.set("selected_building", "watchtower")
	game.call("_place_building", tower_cell)
	city_buildings = game.get("city_buildings")
	if not _expect(str(city_buildings.get(tower_cell, {}).get("kind", "")) == "watchtower" and int(game.call("_city_building_count", "watchtower")) == 1 and int(inventory.get("iron_plate", 0)) == 3, "The watchtower should be buildable once and consume its iron plate."):
		return false
	var second_tower_cell := _find_city_test_cell(game)
	if not _expect(second_tower_cell.x >= 0, "Could not find a cell to test the one-watchtower limit."):
		return false
	var wood_before_second_tower := int(inventory.get("wood", 0))
	game.call("_place_building", second_tower_cell)
	if not _expect(int(game.call("_city_building_count", "watchtower")) == 1 and int(inventory.get("wood", 0)) == wood_before_second_tower, "A village must not spend materials on a second watchtower."):
		return false
	var outside_cell := village_center + Vector2i(11, 0)
	if outside_cell.x >= 79:
		outside_cell = village_center + Vector2i(-11, 0)
	var terrain: Dictionary = game.get("terrain")
	terrain[outside_cell] = 0
	var resources: Dictionary = game.get("resources")
	resources.erase(outside_cell)
	player.position = _cell_center(outside_cell)
	var outside_wood_before := int(inventory.get("wood", 0))
	game.set("selected_building", "wall")
	game.call("_place_building", outside_cell)
	city_buildings = game.get("city_buildings")
	if not _expect(not city_buildings.has(outside_cell) and int(inventory.get("wood", 0)) == outside_wood_before, "Village defenses must be rejected beyond the town radius without charging the player."):
		return false
	player.position = _cell_center(wall_cell)
	game.call("_remove_building", wall_cell)
	city_buildings = game.get("city_buildings")
	if not _expect(not city_buildings.has(wall_cell) and int(inventory.get("wood", 0)) == 34 and int(inventory.get("stone", 0)) == 34, "Removing a city wall should return half of each material cost."):
		return false
	game.set("selected_building", "wall")
	game.call("_place_building", wall_cell)
	player.position = _cell_center(village_center)
	var dungeon_center: Vector2i = game.get("dungeon_center")
	game.set("dungeon_center", village_center + Vector2i(18, 0))
	if not _expect(not bool(game.call("_village_raid_is_eligible")), "A dungeon beyond the raid radius should not threaten the village."):
		return false
	game.set("dungeon_center", village_center + Vector2i(5, 0))
	if not _expect(bool(game.call("_village_raid_is_eligible")), "An undefeated dungeon within range should qualify for a village raid."):
		return false
	game.set("boss_defeated", true)
	if not _expect(not bool(game.call("_village_raid_is_eligible")), "A defeated dungeon guardian should disable future raids."):
		return false
	game.set("boss_defeated", false)
	game.set("village_discovered", false)
	game.set("world_day_count", 0)
	game.set("village_raid", {"id": "raid_test", "state": "locked", "source_dungeon_id": str(game.get("dungeon_id")), "warning_timer": 0.0, "warning_total": 12.0})
	var alert_player: AudioStreamPlayer = game.get("raid_alarm_player")
	var alert_stream: AudioStream = alert_player.stream
	alert_player.stream = null
	game.call("_advance_village_raid", 0.0)
	if not _expect(bool(game.get("village_discovered")) and str((game.get("village_raid") as Dictionary).get("state", "")) == "locked", "Discovering the town on day zero should not trigger its raid early."):
		return false
	game.call("_advance_village", 240.0)
	game.call("_advance_village_raid", 0.0)
	alert_player.stream = alert_stream
	var raid: Dictionary = game.get("village_raid")
	var villagers: Dictionary = game.get("villagers")
	if not _expect(str(raid.get("state", "")) == "warning" and is_equal_approx(float(raid.get("warning_total", 0.0)), 20.0) and alert_stream != null, "A discovered town after day one should receive a tower-extended warning and a loaded alert sound."):
		return false
	for villager_id in villagers:
		if not _expect(bool(villagers[villager_id].get("sheltering", false)), "Residents should seek shelter when a raid warning begins."):
			return false
	raid["warning_timer"] = 8.5
	game.call("_save_game")
	raid["warning_timer"] = 1.0
	game.set("raid_units", {"duplicate": {"id": "duplicate", "position": _cell_center(village_center), "health": 1}})
	game.call("_load_game")
	raid = game.get("village_raid")
	if not _expect(str(raid.get("state", "")) == "warning" and is_equal_approx(float(raid.get("warning_timer", 0.0)), 8.5) and (game.get("raid_units") as Dictionary).is_empty(), "Saving a warning should preserve its remaining time without duplicating enemy units."):
		return false
	game.set("raid_tower_timer", 9.0)
	game.call("_advance_village_raid", 8.6)
	if not _expect(str((game.get("village_raid") as Dictionary).get("state", "")) == "active" and (game.get("raid_units") as Dictionary).size() == 2, "The warning should progress into two active dungeon raiders."):
		return false
	var raid_units: Dictionary = game.get("raid_units")
	var unit_ids: Array = raid_units.keys()
	unit_ids.sort()
	var first_unit: Dictionary = raid_units[unit_ids[0]]
	first_unit["position"] = _cell_center(village_center) + Vector2(38.0, 0.0)
	first_unit["health"] = 1
	raid_units[unit_ids[0]] = first_unit
	var second_unit: Dictionary = raid_units[unit_ids[1]]
	second_unit["position"] = _cell_center(village_center) + Vector2(58.0, 0.0)
	second_unit["health"] = 1
	raid_units[unit_ids[1]] = second_unit
	game.set("raid_units", raid_units)
	player.position = _cell_center(village_center) + Vector2(0.0, 0.0)
	player.look_direction = Vector2.RIGHT
	game.set("attack_cooldown", 0.0)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the 0.6 city defense save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The current save should use version 31."):
		return false
	game.set("city_buildings", {})
	game.set("raid_units", {})
	game.set("city_integrity", 1)
	game.set("world_day_count", 0)
	game.call("_load_game")
	city_buildings = game.get("city_buildings")
	raid_units = game.get("raid_units")
	villagers = game.get("villagers")
	if not _expect(city_buildings.size() == 2 and int(game.get("city_integrity")) == 100 and int(game.get("world_day_count")) == 1 and bool(game.get("village_discovered")) and str((game.get("village_raid") as Dictionary).get("state", "")) == "active" and raid_units.size() == 2 and bool(villagers.values()[0].get("sheltering", false)), "A version-6 save should restore defenses, raid state, residents and day progression."):
		return false
	player = game.get_node("Player")
	unit_ids = raid_units.keys()
	unit_ids.sort()
	for unit_id in unit_ids:
		var unit: Dictionary = raid_units[unit_id]
		var unit_position: Vector2 = unit.get("position", Vector2.ZERO)
		player.position = unit_position + Vector2(-30.0, 0.0)
		player.look_direction = Vector2.RIGHT
		game.set("attack_cooldown", 0.0)
		game.call("_attack_nearest_raid_unit")
	if not _expect(str((game.get("village_raid") as Dictionary).get("state", "")) == "repelled" and int(game.get("village_reputation")) == 5 and (game.get("raid_units") as Dictionary).is_empty() and not bool(((game.get("villagers") as Dictionary).values()[0]).get("sheltering", true)), "Defeating both raiders should repel the attack, reward reputation and resume residents."):
		return false
	game.call("_advance_village_raid", 240.0)
	if not _expect(str((game.get("village_raid") as Dictionary).get("state", "")) == "repelled" and int(game.get("village_reputation")) == 5, "A resolved raid should not repeat or reward reputation twice."):
		return false
	var v6_payload: Dictionary = saved_payload
	v6_payload["save_version"] = 5
	var v6_inventory: Dictionary = v6_payload.get("inventory", {}).duplicate(true)
	v6_inventory.erase("credits")
	v6_payload["inventory"] = v6_inventory
	for new_field in ["city_buildings", "city_integrity", "world_day_count", "village_discovered", "village_raid", "raid_units", "raid_tower_timer", "vehicle_state"]:
		v6_payload.erase(new_field)
	var legacy_villagers: Array = v6_payload.get("villagers", [])
	for row_variant in legacy_villagers:
		if row_variant is Dictionary:
			row_variant.erase("sheltering")
			if str(row_variant.get("routine_state", "")) == "sheltering":
				row_variant["routine_state"] = "at_home"
	v6_payload["villagers"] = legacy_villagers
	var old_city_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(old_city_file != null, "Could not write the version-5 migration fixture."):
		return false
	old_city_file.store_string(JSON.stringify(v6_payload))
	old_city_file.close()
	game.call("_load_game")
	if not _expect((game.get("city_buildings") as Dictionary).is_empty() and int(game.get("city_integrity")) == 100 and int(game.get("world_day_count")) == 0 and not bool(game.get("village_discovered")) and str((game.get("village_raid") as Dictionary).get("state", "")) == "locked" and (game.get("villagers") as Dictionary).size() == 4, "Version-5 saves should migrate with neutral city defense defaults and retain their residents."):
		return false
	game.set("world_seed", 33111)
	game.call("_generate_world")
	village_center = game.get("village_center")
	dungeon_center = village_center + Vector2i(5, 0)
	game.set("dungeon_center", dungeon_center)
	var defense_cell := _find_city_test_cell(game)
	if not _expect(defense_cell.x >= 0, "Could not find a city cell for the failed raid fixture."):
		return false
	game.set("city_buildings", {defense_cell: {"kind": "wall"}})
	game.set("village_raid", {"id": "raid_failure", "state": "active", "source_dungeon_id": str(game.get("dungeon_id")), "warning_timer": 0.0, "warning_total": 12.0})
	game.set("raid_units", {"attacker": {"id": "attacker", "position": _cell_center(village_center) + Vector2(1.0, 0.0), "health": 4, "max_health": 4}})
	game.set("village_reputation", 20)
	game.set("city_integrity", 100)
	game.call("_advance_village_raid", 0.0)
	if not _expect(str((game.get("village_raid") as Dictionary).get("state", "")) == "reached_town" and int(game.get("city_integrity")) == 78 and int(game.get("village_reputation")) == 15, "A raider reaching a town with one wall should apply the wall-adjusted integrity damage and lower reputation."):
		return false
	return true


func _find_city_test_cell(game: Node) -> Vector2i:
	var center: Vector2i = game.get("village_center")
	var city_buildings: Dictionary = game.get("city_buildings")
	var village_buildings: Dictionary = game.get("village_buildings")
	var buildings: Dictionary = game.get("buildings")
	var terrain: Dictionary = game.get("terrain")
	var resources: Dictionary = game.get("resources")
	for y in range(-7, 8):
		for x in range(-7, 8):
			var cell := center + Vector2i(x, y)
			if Vector2(cell).distance_to(Vector2(center)) > 7.0 or cell.x < 1 or cell.y < 1 or cell.x >= 79 or cell.y >= 79:
				continue
			if city_buildings.has(cell) or village_buildings.has(cell) or buildings.has(cell):
				continue
			terrain[cell] = 0
			resources.erase(cell)
			return cell
	return Vector2i(-1, -1)


func _verify_vehicle(game: Node) -> bool:
	game.set("world_seed", 37851)
	game.call("_generate_world")
	game.set("current_layer", "surface")
	var player: Node2D = game.get_node("Player")
	var spawn_cell: Vector2i = game.get("spawn_cell")
	player.position = _cell_center(spawn_cell)
	var cell := _find_vehicle_test_cell(game)
	if not _expect(cell.x >= 0, "Could not find an open surface cell for the rastreador."):
		return false
	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = 20
	inventory["iron_plate"] = 12
	inventory["circuit"] = 6
	inventory["carbon_ore"] = 6
	game.set("selected_building", "rover")
	var terrain: Dictionary = game.get("terrain")
	var resources: Dictionary = game.get("resources")
	var water_cell := cell + Vector2i(1, 0)
	terrain[water_cell] = 1
	resources.erase(water_cell)
	player.position = _cell_center(cell)
	game.call("_place_building", water_cell)
	if not _expect(not bool((game.get("vehicle_state") as Dictionary).get("exists", false)) and int(inventory.get("iron_plate", 0)) == 12 and int(inventory.get("circuit", 0)) == 6, "Placing a rastreador in water should be rejected without charging its materials."):
		return false
	terrain[water_cell] = 0
	game.set("current_layer", "cave")
	game.call("_place_building", cell)
	if not _expect(not bool((game.get("vehicle_state") as Dictionary).get("exists", false)), "The rastreador must not be placed in a cave."):
		return false
	game.set("current_layer", "surface")
	var select_rover_event := InputEventKey.new()
	select_rover_event.keycode = KEY_7
	select_rover_event.pressed = true
	game.call("_input", select_rover_event)
	if not _expect(str(game.get("selected_building")) == "rover", "The 7 key should select rastreador construction."):
		return false
	game.call("_place_building", cell)
	var vehicle_state: Dictionary = game.get("vehicle_state")
	if not _expect(bool(vehicle_state.get("exists", false)) and Vector2(vehicle_state.get("position", Vector2.ZERO)) == _cell_center(cell) and int(inventory.get("iron_plate", 0)) == 6 and int(inventory.get("circuit", 0)) == 4 and int(inventory.get("wood", 0)) == 16, "The rastreador should be placed once and consume 6 iron plates, 2 circuits and 4 wood."):
		return false
	var second_cell := _find_vehicle_test_cell(game)
	var iron_before_duplicate := int(inventory.get("iron_plate", 0))
	game.call("_place_building", second_cell)
	if not _expect(int(inventory.get("iron_plate", 0)) == iron_before_duplicate and Vector2(game.get("vehicle_state").get("position", Vector2.ZERO)) == _cell_center(cell), "A world must not build a second rastreador or spend another cost."):
		return false
	game.call("_toggle_vehicle")
	if not _expect(not bool((game.get("vehicle_state") as Dictionary).get("mounted", false)), "The rastreador must not drive before it has fuel."):
		return false
	game.set("cave_entrance", cell)
	player.position = _cell_center(cell) + Vector2(100.0, 0.0)
	game.call("_refuel_vehicle")
	if not _expect(int((game.get("vehicle_state") as Dictionary).get("fuel", -1)) == 0 and int(inventory.get("carbon_ore", 0)) == 6, "Refueling from a distance should not consume carbon."):
		return false
	player.position = _cell_center(cell)
	var refuel_event := InputEventKey.new()
	refuel_event.keycode = KEY_E
	refuel_event.pressed = true
	game.call("_input", refuel_event)
	for _unit in range(3):
		game.call("_refuel_vehicle")
	if not _expect(int((game.get("vehicle_state") as Dictionary).get("fuel", 0)) == 4 and int(inventory.get("carbon_ore", 0)) == 2, "The tank should accept four carbon units and consume exactly one per refuel."):
		return false
	game.call("_refuel_vehicle")
	if not _expect(int(inventory.get("carbon_ore", 0)) == 2, "Refueling a full tank must not spend additional carbon."):
		return false
	var mount_event := InputEventKey.new()
	mount_event.keycode = KEY_V
	mount_event.pressed = true
	game.call("_input", mount_event)
	if not _expect(bool((game.get("vehicle_state") as Dictionary).get("mounted", false)) and is_equal_approx(float(game.call("_vehicle_movement_multiplier")), 1.6), "Mounting with fuel should enable the rastreador speed bonus."):
		return false
	game.call("_advance_vehicle_fuel", 60.0, false)
	if not _expect(int((game.get("vehicle_state") as Dictionary).get("fuel", 0)) == 4 and is_equal_approx(float((game.get("vehicle_state") as Dictionary).get("fuel_timer", 0.0)), 0.0), "Waiting without moving should not consume fuel."):
		return false
	game.call("_advance_vehicle_fuel", 44.9, true)
	game.call("_advance_vehicle_fuel", 0.2, true)
	vehicle_state = game.get("vehicle_state")
	if not _expect(int(vehicle_state.get("fuel", 0)) == 3 and is_equal_approx(float(vehicle_state.get("fuel_timer", 0.0)), 0.1), "Moving for 45 seconds should consume one carbon and preserve the remaining timer."):
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the version-8 rastreador save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and bool(saved_payload.get("vehicle_state", {}).get("mounted", false)), "The mounted rastreador should be recorded in a version-18 save."):
		return false
	var saved_vehicle_row: Dictionary = saved_payload.get("vehicle_state", {})
	var saved_position_row: Array = saved_vehicle_row.get("position", [])
	if not _expect(saved_position_row.size() >= 2, "The rastreador save should contain its world position."):
		return false
	var expected_vehicle_position := Vector2(float(saved_position_row[0]), float(saved_position_row[1]))
	game.set("vehicle_state", {"exists": false})
	game.set("current_layer", "cave")
	game.call("_load_game")
	vehicle_state = game.get("vehicle_state")
	if not _expect(bool(vehicle_state.get("exists", false)) and bool(vehicle_state.get("mounted", false)) and Vector2(vehicle_state.get("position", Vector2.ZERO)) == expected_vehicle_position and player.position == expected_vehicle_position and int(vehicle_state.get("fuel", 0)) == 3 and is_equal_approx(float(vehicle_state.get("fuel_timer", 0.0)), 0.1) and int((game.get("inventory") as Dictionary).get("carbon_ore", 0)) == 2, "A version-8 save should restore the vehicle position, fuel, partial timer, mount and inventory."):
		return false
	var legacy_v7: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v7["save_version"] = 7
	var legacy_v7_inventory: Dictionary = legacy_v7.get("inventory", {}).duplicate(true)
	legacy_v7_inventory.erase("credits")
	legacy_v7_inventory.erase("bond_charm")
	legacy_v7_inventory.erase("bond_tonic")
	legacy_v7["inventory"] = legacy_v7_inventory
	var legacy_v7_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_v7_file != null, "Could not write the version-7 save migration fixture."):
		return false
	legacy_v7_file.store_string(JSON.stringify(legacy_v7))
	legacy_v7_file.close()
	game.set("vehicle_state", {"exists": false})
	game.call("_load_game")
	vehicle_state = game.get("vehicle_state")
	var migrated_inventory: Dictionary = game.get("inventory")
	if not _expect(bool(vehicle_state.get("exists", false)) and bool(vehicle_state.get("mounted", false)) and int(vehicle_state.get("fuel", 0)) == 3 and int(migrated_inventory.get("bond_charm", -1)) == 0 and int(migrated_inventory.get("bond_tonic", -1)) == 0, "A version-7 save should preserve its rastreador and default new inventory items to zero."):
		return false
	game.call("_advance_vehicle_fuel", 44.8, true)
	if not _expect(int((game.get("vehicle_state") as Dictionary).get("fuel", 0)) == 3, "The saved partial timer should resume before consuming the next fuel unit."):
		return false
	game.call("_advance_vehicle_fuel", 0.2, true)
	if not _expect(int((game.get("vehicle_state") as Dictionary).get("fuel", 0)) == 2, "The resumed timer should consume exactly one additional unit at 45 seconds."):
		return false
	var cave_entrance: Vector2i = game.call("_world_to_cell", player.position)
	game.set("cave_entrance", cave_entrance)
	game.call("_toggle_cave_layer")
	if not _expect(str(game.get("current_layer")) == "cave" and not bool((game.get("vehicle_state") as Dictionary).get("mounted", true)), "Entering a cave should park the rastreador before changing layers."):
		return false
	game.call("_toggle_cave_layer")
	game.set("current_layer", "surface")
	vehicle_state = game.get("vehicle_state")
	vehicle_state["mounted"] = true
	vehicle_state["fuel"] = 1
	vehicle_state["fuel_timer"] = 44.9
	game.set("vehicle_state", vehicle_state)
	game.call("_advance_vehicle_fuel", 0.2, true)
	if not _expect(int((game.get("vehicle_state") as Dictionary).get("fuel", -1)) == 0 and not bool((game.get("vehicle_state") as Dictionary).get("mounted", true)) and is_equal_approx(float(game.call("_vehicle_movement_multiplier")), 1.0), "An empty tank should park the rastreador and restore walking speed."):
		return false
	var saved_v7: Dictionary = saved_payload
	var legacy_v6: Dictionary = saved_v7.duplicate(true)
	legacy_v6["save_version"] = 6
	legacy_v6.erase("vehicle_state")
	var legacy_v6_inventory: Dictionary = legacy_v6.get("inventory", {}).duplicate(true)
	legacy_v6_inventory.erase("credits")
	legacy_v6_inventory.erase("bond_charm")
	legacy_v6_inventory.erase("bond_tonic")
	legacy_v6["inventory"] = legacy_v6_inventory
	var old_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(old_file != null, "Could not create the version-6 migration fixture."):
		return false
	old_file.store_string(JSON.stringify(legacy_v6))
	old_file.close()
	game.call("_load_game")
	vehicle_state = game.get("vehicle_state")
	if not _expect(not bool(vehicle_state.get("exists", false)) and int((game.get("inventory") as Dictionary).get("carbon_ore", 0)) == 2 and str(game.get("current_layer")) == "surface", "Version-6 saves should migrate without a vehicle and preserve player inventory/layer."):
		return false
	cell = _find_vehicle_test_cell(game)
	if not _expect(cell.x >= 0, "Could not find a cell to rebuild the rastreador after migration."):
		return false
	game.set("selected_building", "rover")
	game.call("_place_building", cell)
	vehicle_state = game.get("vehicle_state")
	if not _expect(bool(vehicle_state.get("exists", false)), "The player should be able to build a rastreador after migrating an older save."):
		return false
	var placed_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var placed_cell: Vector2i = game.call("_world_to_cell", Vector2(vehicle_state.get("position", Vector2.ZERO)))
	player.position = Vector2(vehicle_state.get("position", Vector2.ZERO))
	game.call("_remove_building", placed_cell)
	var after_refund: Dictionary = game.get("inventory")
	if not _expect(not bool((game.get("vehicle_state") as Dictionary).get("exists", false)) and int(after_refund.get("wood", 0)) == int(placed_inventory.get("wood", 0)) + 2 and int(after_refund.get("iron_plate", 0)) == int(placed_inventory.get("iron_plate", 0)) + 3 and int(after_refund.get("circuit", 0)) == int(placed_inventory.get("circuit", 0)) + 1, "Right-click should remove a parked rastreador and return half its construction materials."):
		return false
	return true
