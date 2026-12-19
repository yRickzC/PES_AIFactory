extends "res://scripts/game_module_15.gd"

func _save_game() -> void:
	inventory["credits"] = maxi(0, int(inventory.get("credits", 0)))
	inventory["crude_oil"] = maxi(0, int(inventory.get("crude_oil", 0)))
	inventory["refined_fuel"] = maxi(0, int(inventory.get("refined_fuel", 0)))
	var resource_rows: Array = []
	for cell_variant in resources.keys():
		var cell: Vector2i = cell_variant
		var resource: Dictionary = resources[cell]
		resource_rows.append({"x": cell.x, "y": cell.y, "kind": resource["kind"], "remaining": resource["remaining"], "deposit_id": resource["deposit_id"]})
	var building_rows: Array = []
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		var kind := str(building.get("kind", ""))
		var wire_output := clampi(int(building.get("wire_output", 0)), 0, 2) if kind == "wire_mill" else 0
		var wire_output_kind := str(building.get("wire_output_kind", "")) if kind == "wire_mill" and wire_output > 0 else ""
		if wire_output > 0 and not ["copper_wire", "nickel_wire"].has(wire_output_kind):
			wire_output_kind = "copper_wire"
		var input_buffer := _normalize_circuit_input_buffer(building.get("input_buffer", {})) if kind == "circuit_assembler" else {}
		var circuit_output := clampi(int(building.get("circuit_output", 0)), 0, 1) if kind == "circuit_assembler" else 0
		var splitter_next_output := clampi(int(building.get("splitter_next_output", 0)), 0, 1) if kind == "belt_splitter" else 0
		var splitter_filter_item := str(building.get("splitter_filter_item", "")) if kind == "belt_splitter" else ""
		if not STORAGE_ITEM_KINDS.has(splitter_filter_item):
			splitter_filter_item = ""
		var merger_next_input := clampi(int(building.get("merger_next_input", 0)), 0, 1) if kind == "belt_merger" else 0
		var merger_input_priority := clampi(int(building.get("merger_input_priority", 0)), 0, 2) if kind == "belt_merger" else 0
		var cross_horizontal_cargo := str(building.get("cross_horizontal_cargo", "")) if kind == "belt_crossing" else ""
		var cross_horizontal_direction := posmod(int(building.get("cross_horizontal_direction", 0)), DIRECTIONS.size()) if kind == "belt_crossing" else 0
		var cross_horizontal_next_input := clampi(int(building.get("cross_horizontal_next_input", 0)), 0, 1) if kind == "belt_crossing" else 0
		if not STORAGE_ITEM_KINDS.has(cross_horizontal_cargo) or not _is_crossing_flow_direction(cross_horizontal_direction, true):
			cross_horizontal_cargo = ""
		var cross_vertical_cargo := str(building.get("cross_vertical_cargo", "")) if kind == "belt_crossing" else ""
		var cross_vertical_direction := posmod(int(building.get("cross_vertical_direction", 0)), DIRECTIONS.size()) if kind == "belt_crossing" else 0
		var cross_vertical_next_input := clampi(int(building.get("cross_vertical_next_input", 0)), 0, 1) if kind == "belt_crossing" else 0
		if not STORAGE_ITEM_KINDS.has(cross_vertical_cargo) or not _is_crossing_flow_direction(cross_vertical_direction, false):
			cross_vertical_cargo = ""
		var stored_items := _normalize_storage_buffer(building.get("stored_items", {})) if kind == "storage_depot" else {}
		var storage_output_next_item := clampi(int(building.get("storage_output_next_item", 0)), 0, STORAGE_ITEM_KINDS.size() - 1) if kind == "storage_depot" else 0
		var storage_output_filter := str(building.get("storage_output_filter", "")) if kind == "storage_depot" else ""
		if not STORAGE_ITEM_KINDS.has(storage_output_filter):
			storage_output_filter = ""
		var smelter_recipe_mode := _normalize_smelter_recipe_mode(building.get("smelter_recipe_mode", "automatic")) if kind == "smelter" else "automatic"
		var building_timer := clampf(float(building.get("timer", 0.0)), 0.0, CIRCUIT_ASSEMBLER_SECONDS) if kind == "circuit_assembler" and _circuit_recipe_ready(input_buffer) else 0.0 if kind == "circuit_assembler" else float(building.get("timer", 0.0))
		building_rows.append({"x": cell.x, "y": cell.y, "kind": building["kind"], "direction": building["direction"], "cargo": building["cargo"], "wire_output": wire_output, "wire_output_kind": wire_output_kind, "input_buffer": input_buffer, "circuit_output": circuit_output, "splitter_next_output": splitter_next_output, "splitter_filter_item": splitter_filter_item, "merger_next_input": merger_next_input, "merger_input_priority": merger_input_priority, "cross_horizontal_cargo": cross_horizontal_cargo, "cross_horizontal_direction": cross_horizontal_direction, "cross_horizontal_next_input": cross_horizontal_next_input, "cross_vertical_cargo": cross_vertical_cargo, "cross_vertical_direction": cross_vertical_direction, "cross_vertical_next_input": cross_vertical_next_input, "stored_items": stored_items, "storage_output_next_item": storage_output_next_item, "storage_output_filter": storage_output_filter, "ore_buffer": building["ore_buffer"], "smelter_recipe_mode": smelter_recipe_mode, "timer": building_timer, "crop_state": str(building.get("crop_state", "empty")), "crop_timer": float(building.get("crop_timer", 0.0)), "fluid_cargo": str(building.get("fluid_cargo", "")), "fluid_timer": float(building.get("fluid_timer", 0.0)), "crude_oil": clampi(int(building.get("crude_oil", 0)), 0, OIL_TANK_CAPACITY), "power_charge": clampi(int(building.get("power_charge", 0)), 0, POWER_GENERATOR_CHARGE_CAPACITY), "power_timer": clampf(float(building.get("power_timer", 0.0)), 0.0, POWER_GENERATOR_SECONDS_PER_CHARGE - 0.001)})
	var wild_rows: Array = []
	for creature_id in wild_creatures:
		wild_rows.append(_serialize_wild_creature(wild_creatures[creature_id]))
	var companion_rows: Array = []
	for creature in creature_catalog:
		companion_rows.append(_serialize_companion(creature))
	var villager_rows: Array = []
	for villager_id in villagers:
		villager_rows.append(_serialize_villager(villagers[villager_id]))
	var city_building_rows: Array = []
	for cell_variant in city_buildings:
		var cell: Vector2i = cell_variant
		city_building_rows.append({"x": cell.x, "y": cell.y, "kind": str(city_buildings[cell].get("kind", "")), "resident_id": str(city_buildings[cell].get("resident_id", "")), "vacant_since_day": int(city_buildings[cell].get("vacant_since_day", world_day_count))})
	var lava_foundation_rows: Array = []
	for cell_variant in lava_foundations:
		var cell: Vector2i = cell_variant
		if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA:
			lava_foundation_rows.append({"x": cell.x, "y": cell.y})
	var raid_unit_rows: Array = []
	for unit_id in raid_units:
		raid_unit_rows.append(_serialize_raid_unit(raid_units[unit_id]))
	var element_discoveries: Array[String] = []
	for element in periodic_elements:
		var item_id := str(element.get("item_id", ""))
		if discovered_elements.has(item_id):
			element_discoveries.append(item_id)
	var payload := {
		"save_version": 48,
		"orbital_survey_unlocked": orbital_survey_unlocked,
		"ship_design": call("_serialize_ship_design"),
		"ship_navigation": call("_serialize_ship_navigation"),
		"orbital_body_surveys": call("_serialize_orbital_body_surveys"),
		"ship_cargo_inspection_log": call("_serialize_ship_cargo_log"),
		"world_events": call("_serialize_world_events"),
		"orbital_outpost": call("_serialize_orbital_outpost"),
		"seed": world_seed,
		"layer": current_layer,
		"player": [player.position.x, player.position.y],
		"player_hp": player_hp,
		"inventory": inventory.duplicate(true),
		"inventory_layout": inventory_layout.duplicate(true),
		"player_equipment": player_equipment.duplicate(true),
		"element_discoveries": element_discoveries,
		"resources": resource_rows,
		"buildings": building_rows,
		"lava_foundations": lava_foundation_rows,
		"rail_train": _serialize_rail_train(),
		"dungeon_id": dungeon_id,
		"dungeon_layout_id": dungeon_layout_id,
		"boss_hp": boss_hp,
		"boss_defeated": boss_defeated,
		"dungeon_uranium_remaining": call("_dungeon_uranium_current_remaining"),
		"boss_pattern_index": boss_pattern_index,
		"weapon_skill_level": weapon_skill_level,
		"wild_creatures": wild_rows,
		"creature_catalog": companion_rows,
		"selected_companion_id": selected_companion_id,
		"creature_battle": _serialize_creature_battle(),
		"village_id": village_id,
		"village_name": village_name,
		"village_center": [village_center.x, village_center.y],
		"village_layout_id": village_layout_id,
		"village_reputation": village_reputation,
		"scout_rumor_state": scout_rumor_state,
		"world_clock": world_clock,
		"villagers": villager_rows,
		"blacksmith_upgrade_used": blacksmith_upgrade_used,
		"melee_damage_bonus": melee_damage_bonus,
		"city_buildings": city_building_rows,
		"city_arrival_sequence": int(city_arrival_sequence),
		"city_last_arrival_day": int(city_last_arrival_day),
		"city_integrity": city_integrity,
		"world_day_count": world_day_count,
		"village_discovered": village_discovered,
		"village_raid": village_raid.duplicate(true),
		"raid_units": raid_unit_rows,
		"raid_tower_timer": raid_tower_timer,
		"vehicle_state": _serialize_vehicle_state(),
	}
	var file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.WRITE)
	if file == null:
		status_message = "Não consegui abrir o arquivo de save."
		return
	file.store_string(JSON.stringify(payload))
	status_message = "Jogo salvo com seed %d." % world_seed
