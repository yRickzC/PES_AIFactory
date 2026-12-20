extends "res://scripts/game_module_16.gd"

func _load_game() -> void:
	var recovered_rescue_ship := false
	orbital_outpost_open = false
	if is_instance_valid(player):
		player.set_process(true)
	if is_instance_valid(orbital_outpost_ui):
		orbital_outpost_ui.call("close")
	if market_open:
		_close_village_market("Mercado fechado ao carregar o save.")
	if not FileAccess.file_exists("user://pes_aifactory_save.json"):
		status_message = "Ainda não existe save. Use F6 para salvar."
		return
	var file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.READ)
	if file == null:
		status_message = "Não consegui ler o arquivo de save."
		return
	var payload: Variant = JSON.parse_string(file.get_as_text())
	if not payload is Dictionary:
		status_message = "O arquivo de save não é válido."
		return
	var saved_version := int(payload.get("save_version", 0))
	orbital_survey_unlocked = saved_version >= 36 and bool(payload.get("orbital_survey_unlocked", false))
	call("_deserialize_ship_design", payload, saved_version)
	orbital_map_active = false
	camera.zoom = normal_camera_zoom
	camera.position = Vector2.ZERO
	camera.position_smoothing_enabled = true
	world_seed = int(payload.get("seed", DEFAULT_SEED))
	_generate_world(); player_equipment = call("_deserialize_player_equipment", payload, saved_version)
	call("_deserialize_ship_navigation", payload, saved_version)
	call("_deserialize_orbital_body_surveys", payload, saved_version)
	call("_deserialize_ship_cargo_log", payload, saved_version)
	call("_deserialize_world_events", payload)
	if saved_version >= 35:
		var saved_foundations: Variant = payload.get("lava_foundations", [])
		if saved_foundations is Array:
			for row_variant in saved_foundations:
				if not row_variant is Dictionary:
					continue
				var row: Dictionary = row_variant
				var cell := Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
				if cell.x >= 0 and cell.y >= 0 and cell.x < WORLD_SIZE and cell.y < WORLD_SIZE and int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA:
					lava_foundations[cell] = true
	var generated_oil_resources: Dictionary = {}
	var generated_silicon_resources: Dictionary = {}
	var generated_aluminum_resources: Dictionary = {}
	var generated_periodic_resources: Dictionary = {}
	for cell_variant in resources.keys():
		var cell: Vector2i = cell_variant
		var resource_kind := str(resources[cell].get("kind", ""))
		if resource_kind == "crude_oil":
			generated_oil_resources[cell] = (resources[cell] as Dictionary).duplicate(true)
		elif resource_kind == "silicon_ore":
			generated_silicon_resources[cell] = (resources[cell] as Dictionary).duplicate(true)
		elif resource_kind == "aluminum_ore":
			generated_aluminum_resources[cell] = (resources[cell] as Dictionary).duplicate(true)
		elif periodic_element_by_id.has(resource_kind) and not LEGACY_ORE_KINDS.has(resource_kind):
			generated_periodic_resources[cell] = (resources[cell] as Dictionary).duplicate(true)
	if saved_version >= 5:
		world_clock = fposmod(float(payload.get("world_clock", 0.0)), VILLAGE_DAY_LENGTH)
		village_reputation = clampi(int(payload.get("village_reputation", 0)), -100, 100)
		blacksmith_upgrade_used = bool(payload.get("blacksmith_upgrade_used", false))
		melee_damage_bonus = clampi(int(payload.get("melee_damage_bonus", 0)), 0, 1)
		if blacksmith_upgrade_used:
			melee_damage_bonus = maxi(1, melee_damage_bonus)
		var saved_villagers: Variant = payload.get("villagers", [])
		if saved_villagers is Array:
			for row_variant in saved_villagers:
				if not row_variant is Dictionary:
					continue
				var row: Dictionary = row_variant
				var villager_id := str(row.get("id", ""))
				if villagers.has(villager_id):
					villagers[villager_id] = _deserialize_villager(row, villagers[villager_id], saved_version)
	if saved_version >= 6:
		city_integrity = clampi(int(payload.get("city_integrity", 100)), 1, 100)
		world_day_count = maxi(0, int(payload.get("world_day_count", 0)))
		call("_deserialize_orbital_outpost", payload, saved_version)
		village_discovered = bool(payload.get("village_discovered", false))
		village_raid = _deserialize_village_raid(payload.get("village_raid", {}), village_raid)
		raid_tower_timer = clampf(float(payload.get("raid_tower_timer", 0.0)), 0.0, 10.0)
		city_buildings.clear()
		var saved_city_buildings: Variant = payload.get("city_buildings", [])
		if saved_city_buildings is Array:
			for row_variant in saved_city_buildings:
				if not row_variant is Dictionary:
					continue
				var row: Dictionary = row_variant
				var kind := str(row.get("kind", ""))
				if not CITY_BUILDING_COSTS.has(kind):
					continue
				var cell := Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
				if cell.x >= 0 and cell.y >= 0 and cell.x < WORLD_SIZE and cell.y < WORLD_SIZE:
					city_buildings[cell] = {"kind": kind}
		raid_units.clear()
		var saved_raid_units: Variant = payload.get("raid_units", [])
		if saved_raid_units is Array:
			for row_variant in saved_raid_units:
				if not row_variant is Dictionary:
					continue
				var unit := _deserialize_raid_unit(row_variant)
				if not unit.is_empty() and int(unit.get("health", 0)) > 0:
					raid_units[str(unit["id"])] = unit
	if saved_version >= 7:
		vehicle_state = _deserialize_vehicle_state(payload.get("vehicle_state", {}))
	resources.clear()
	cave_resource_pillars.clear()
	for row_variant in payload.get("resources", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var cell := Vector2i(int(row.get("x", 0)), int(row.get("y", 0)))
		if saved_version < 12 and str(row.get("kind", "")) == "crude_oil":
			continue
		resources[cell] = {"kind": str(row.get("kind", "")), "remaining": int(row.get("remaining", 0)), "deposit_id": str(row.get("deposit_id", ""))}
	if saved_version < 12:
		for cell_variant in generated_oil_resources:
			if not resources.has(cell_variant):
				resources[cell_variant] = generated_oil_resources[cell_variant]
	var saved_building_cells: Dictionary = {}
	var saved_building_rows: Variant = payload.get("buildings", [])
	if saved_building_rows is Array:
		for building_variant in saved_building_rows:
			if building_variant is Dictionary:
				saved_building_cells[Vector2i(int(building_variant.get("x", -1)), int(building_variant.get("y", -1)))] = true
	if saved_version < 29:
		for cell_variant in generated_silicon_resources:
			var cell: Vector2i = cell_variant
			if resources.has(cell) or saved_building_cells.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
				continue
			resources[cell] = generated_silicon_resources[cell]
	if saved_version < 30:
		for cell_variant in generated_aluminum_resources:
			var cell: Vector2i = cell_variant
			if resources.has(cell) or saved_building_cells.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
				continue
			resources[cell] = generated_aluminum_resources[cell]
	if saved_version < 31:
		for cell_variant in generated_periodic_resources:
			var cell: Vector2i = cell_variant
			if resources.has(cell) or saved_building_cells.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
				continue
			resources[cell] = generated_periodic_resources[cell]
	_rebuild_cave_resource_pillars()
	buildings.clear()
	for row_variant in payload.get("buildings", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var cell := Vector2i(int(row.get("x", 0)), int(row.get("y", 0)))
		var saved_buffer: Variant = row.get("ore_buffer", {})
		var ore_buffer: Dictionary = {}
		if saved_buffer is Dictionary:
			ore_buffer = saved_buffer.duplicate(true)
		elif int(saved_buffer) > 0:
			# Save 0.1 used a single integer for the copper-only smelter queue.
			ore_buffer["copper_ore"] = int(saved_buffer)
		var kind := str(row.get("kind", ""))
		if saved_version < 12 and ["pumpjack", "fluid_pipe", "oil_tank", "refinery"].has(kind):
			continue
		if saved_version < 13 and ["power_generator", "power_pole"].has(kind):
			continue
		var crop_state := str(row.get("crop_state", "empty"))
		if not ["empty", "growing", "ripe"].has(crop_state):
			crop_state = "empty"
		var crop_timer := clampf(float(row.get("crop_timer", 0.0)), 0.0, FARM_CROP_GROW_SECONDS)
		if crop_state == "ripe" or (kind == "farm_plot" and crop_timer >= FARM_CROP_GROW_SECONDS):
			crop_state = "ripe"
			crop_timer = FARM_CROP_GROW_SECONDS
		elif crop_state == "empty":
			crop_timer = 0.0
		var fluid_cargo := str(row.get("fluid_cargo", ""))
		if kind != "fluid_pipe" or fluid_cargo != "crude_oil":
			fluid_cargo = ""
		var fluid_timer := clampf(float(row.get("fluid_timer", 0.0)), 0.0, FLUID_PIPE_SECONDS - 0.001) if not fluid_cargo.is_empty() else 0.0
		var tank_crude := clampi(int(row.get("crude_oil", 0)), 0, OIL_TANK_CAPACITY) if kind == "oil_tank" else 0
		var power_charge := clampi(int(row.get("power_charge", 0)), 0, POWER_GENERATOR_CHARGE_CAPACITY) if kind == "power_generator" else 0
		var power_timer := clampf(float(row.get("power_timer", 0.0)), 0.0, POWER_GENERATOR_SECONDS_PER_CHARGE - 0.001) if kind == "power_generator" else 0.0
		var wire_output := clampi(int(row.get("wire_output", 0)), 0, 2) if saved_version >= 14 and kind == "wire_mill" else 0
		var wire_output_kind := str(row.get("wire_output_kind", "")) if saved_version >= 33 and kind == "wire_mill" and wire_output > 0 else "copper_wire" if wire_output > 0 else ""
		if wire_output > 0 and not ["copper_wire", "nickel_wire"].has(wire_output_kind):
			wire_output_kind = "copper_wire"
		var input_buffer := _normalize_circuit_input_buffer(row.get("input_buffer", {})) if saved_version >= 15 and kind == "circuit_assembler" else {}
		var circuit_output := clampi(int(row.get("circuit_output", 0)), 0, 1) if saved_version >= 17 and kind == "circuit_assembler" else 0
		var splitter_next_output := clampi(int(row.get("splitter_next_output", 0)), 0, 1) if saved_version >= 18 and kind == "belt_splitter" else 0
		var splitter_filter_item := str(row.get("splitter_filter_item", "")) if saved_version >= 20 and kind == "belt_splitter" else ""
		if not STORAGE_ITEM_KINDS.has(splitter_filter_item):
			splitter_filter_item = ""
		var merger_next_input := clampi(int(row.get("merger_next_input", 0)), 0, 1) if saved_version >= 19 and kind == "belt_merger" else 0
		var merger_input_priority := clampi(int(row.get("merger_input_priority", 0)), 0, 2) if saved_version >= 21 and kind == "belt_merger" else 0
		var cross_horizontal_cargo := str(row.get("cross_horizontal_cargo", "")) if saved_version >= 22 and kind == "belt_crossing" else ""
		var cross_horizontal_direction := posmod(int(row.get("cross_horizontal_direction", 0)), DIRECTIONS.size()) if saved_version >= 22 and kind == "belt_crossing" else 0
		var cross_horizontal_next_input := clampi(int(row.get("cross_horizontal_next_input", 0)), 0, 1) if saved_version >= 22 and kind == "belt_crossing" else 0
		if not STORAGE_ITEM_KINDS.has(cross_horizontal_cargo) or not _is_crossing_flow_direction(cross_horizontal_direction, true):
			cross_horizontal_cargo = ""
		var cross_vertical_cargo := str(row.get("cross_vertical_cargo", "")) if saved_version >= 22 and kind == "belt_crossing" else ""
		var cross_vertical_direction := posmod(int(row.get("cross_vertical_direction", 0)), DIRECTIONS.size()) if saved_version >= 22 and kind == "belt_crossing" else 0
		var cross_vertical_next_input := clampi(int(row.get("cross_vertical_next_input", 0)), 0, 1) if saved_version >= 22 and kind == "belt_crossing" else 0
		if not STORAGE_ITEM_KINDS.has(cross_vertical_cargo) or not _is_crossing_flow_direction(cross_vertical_direction, false):
			cross_vertical_cargo = ""
		var stored_items := _normalize_storage_buffer(row.get("stored_items", {})) if saved_version >= 16 and kind == "storage_depot" else {}
		var storage_output_next_item := clampi(int(row.get("storage_output_next_item", 0)), 0, STORAGE_ITEM_KINDS.size() - 1) if saved_version >= 23 and kind == "storage_depot" else 0
		var storage_output_filter := str(row.get("storage_output_filter", "")) if saved_version >= 24 and kind == "storage_depot" else ""
		if not STORAGE_ITEM_KINDS.has(storage_output_filter):
			storage_output_filter = ""
		var smelter_recipe_mode := _normalize_smelter_recipe_mode(row.get("smelter_recipe_mode", "automatic")) if saved_version >= 26 and kind == "smelter" else "automatic"
		var building_timer := maxf(0.0, float(row.get("timer", 0.0)))
		if kind == "smelter":
			building_timer = clampf(building_timer, 0.0, 2.2)
		elif kind == "wire_mill":
			building_timer = clampf(building_timer, 0.0, WIRE_MILL_SECONDS)
		elif kind == "circuit_assembler":
			building_timer = clampf(building_timer, 0.0, CIRCUIT_ASSEMBLER_SECONDS) if _circuit_recipe_ready(input_buffer) else 0.0
		elif kind == "pumpjack":
			building_timer = clampf(building_timer, 0.0, PUMPJACK_SECONDS - 0.001)
		elif kind == "refinery":
			building_timer = clampf(building_timer, 0.0, REFINERY_SECONDS - 0.001)
		elif kind == "electric_drill":
			building_timer = clampf(building_timer, 0.0, ELECTRIC_DRILL_SECONDS - 0.001)
		elif kind == "fluid_pipe" or kind == "oil_tank":
			building_timer = 0.0
		buildings[cell] = {"kind": kind, "direction": posmod(int(row.get("direction", 0)), DIRECTIONS.size()), "cargo": str(row.get("cargo", "")), "wire_output": wire_output, "wire_output_kind": wire_output_kind, "input_buffer": input_buffer, "circuit_output": circuit_output, "splitter_next_output": splitter_next_output, "splitter_filter_item": splitter_filter_item, "merger_next_input": merger_next_input, "merger_input_priority": merger_input_priority, "cross_horizontal_cargo": cross_horizontal_cargo, "cross_horizontal_direction": cross_horizontal_direction, "cross_horizontal_next_input": cross_horizontal_next_input, "cross_vertical_cargo": cross_vertical_cargo, "cross_vertical_direction": cross_vertical_direction, "cross_vertical_next_input": cross_vertical_next_input, "stored_items": stored_items, "storage_output_next_item": storage_output_next_item, "storage_output_filter": storage_output_filter, "ore_buffer": ore_buffer, "smelter_recipe_mode": smelter_recipe_mode, "timer": building_timer, "crop_state": crop_state, "crop_timer": crop_timer, "fluid_cargo": fluid_cargo, "fluid_timer": fluid_timer, "crude_oil": tank_crude, "power_charge": power_charge, "power_timer": power_timer}
	for cell in buildings:
		if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA:
			lava_foundations[cell] = true
	for cell in city_buildings:
		if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA:
			lava_foundations[cell] = true
	if bool(vehicle_state.get("exists", false)):
		var rover_cell := _world_to_cell(Vector2(vehicle_state.get("position", Vector2.ZERO)))
		if int(terrain.get(rover_cell, TERRAIN_WATER)) == TERRAIN_LAVA:
			lava_foundations[rover_cell] = true
	var saved_player_position: Variant = payload.get("player", [])
	if saved_player_position is Array and saved_player_position.size() >= 2:
		var saved_player_cell := _world_to_cell(Vector2(float(saved_player_position[0]), float(saved_player_position[1])))
		if int(terrain.get(saved_player_cell, TERRAIN_WATER)) == TERRAIN_LAVA:
			lava_foundations[saved_player_cell] = true
	_validate_villager_job_assignments()
	var loaded_inventory: Variant = payload.get("inventory", {})
	if loaded_inventory is Dictionary:
		inventory = loaded_inventory.duplicate(true)
		for item in ["wood", "stone", "copper_ore", "carbon_ore", "iron_ore", "silicon_ore", "aluminum_ore", "copper_plate", "iron_plate", "steel_plate", "silicon_wafer", "aluminum_plate", "copper_wire", "nickel_wire", "circuit", "bio_capsule", "bond_charm", "bond_tonic", "field_boots", "guard_brooch", "copper_cap", "iron_helmet", "copper_cuirass", "iron_vest", "copper_greaves", "iron_greaves", "impulse_charm", "runner_charm", "prospector_charm", "crop_seed", "field_food", "credits", "crude_oil", "refined_fuel", "nichrome_bar", "bronze_bar", "stone_pickaxe", "stone_sword", "belt"]:
			if not inventory.has(item):
				inventory[item] = 1 if item == "crop_seed" else 0
		for element in periodic_elements:
			var element_item_id := str(element.get("item_id", ""))
			var element_product_id := str(element.get("product_id", ""))
			if not inventory.has(element_item_id):
				inventory[element_item_id] = 0
			if not inventory.has(element_product_id):
				inventory[element_product_id] = 0
		inventory["credits"] = maxi(0, int(inventory.get("credits", 0)))
		inventory["crude_oil"] = maxi(0, int(inventory.get("crude_oil", 0)))
		inventory["refined_fuel"] = maxi(0, int(inventory.get("refined_fuel", 0)))
	var saved_inventory_layout: Variant = payload.get("inventory_layout", [])
	inventory_layout.clear()
	if saved_version >= 42 and saved_inventory_layout is Array:
		for row_variant in saved_inventory_layout:
			if not row_variant is Dictionary:
				inventory_layout.append({})
				continue
			var row: Dictionary = row_variant
			var item_id := str(row.get("item_id", ""))
			var count := maxi(0, int(row.get("count", 0)))
			inventory_layout.append({"item_id": item_id, "count": count} if not item_id.is_empty() and count > 0 else {})
	discovered_elements.clear()
	var saved_element_discoveries: Variant = payload.get("element_discoveries", [])
	if saved_version >= 31 and saved_element_discoveries is Array:
		for item_id_variant in saved_element_discoveries:
			var item_id := str(item_id_variant)
			if periodic_element_by_id.has(item_id):
				discovered_elements[item_id] = true
	for element in periodic_elements:
		var discovered_item_id := str(element.get("item_id", ""))
		if int(inventory.get(discovered_item_id, 0)) > 0:
			discovered_elements[discovered_item_id] = true
	rail_train = _deserialize_rail_train(payload.get("rail_train", {})) if saved_version >= 27 else _default_rail_train_state()
	creature_catalog.clear()
	var saved_catalog: Variant = payload.get("creature_catalog", [])
	if saved_catalog is Array:
		for row_variant in saved_catalog:
			if row_variant is Dictionary:
				var companion := _deserialize_companion(row_variant)
				if not companion.is_empty():
					creature_catalog.append(companion)
	if payload.has("wild_creatures") and payload["wild_creatures"] is Array:
		wild_creatures.clear()
		for row_variant in payload["wild_creatures"]:
			if row_variant is Dictionary:
				var wild_creature := _deserialize_wild_creature(row_variant)
				if not wild_creature.is_empty():
					wild_creatures[str(wild_creature["id"])] = wild_creature
	selected_companion_id = str(payload.get("selected_companion_id", ""))
	if _companion_index(selected_companion_id) < 0 and not creature_catalog.is_empty():
		selected_companion_id = str(creature_catalog[0].get("id", ""))
	creature_battle = _deserialize_creature_battle(payload.get("creature_battle", {}))
	current_layer = "cave" if str(payload.get("layer", "surface")) == "cave" else "surface"
	var saved_position: Variant = payload.get("player", [player.position.x, player.position.y])
	if saved_position is Array and saved_position.size() >= 2:
		player.position = Vector2(float(saved_position[0]), float(saved_position[1]))
	if _vehicle_is_mounted():
		if current_layer == "surface":
			vehicle_state["position"] = player.global_position
		else:
			vehicle_state["mounted"] = false
	player_hp = clampi(int(payload.get("player_hp", PLAYER_MAX_HP)), 1, PLAYER_MAX_HP)
	boss_hp = clampi(int(payload.get("boss_hp", BOSS_MAX_HP)), 0, BOSS_MAX_HP)
	boss_defeated = bool(payload.get("boss_defeated", boss_hp <= 0))
	if boss_defeated:
		boss_hp = 0
		boss_state = "defeated"
		weapon_skill_level = maxi(2, int(payload.get("weapon_skill_level", 1)))
	else:
		if boss_hp <= 0:
			boss_hp = BOSS_MAX_HP
		boss_state = "idle"
		weapon_skill_level = clampi(int(payload.get("weapon_skill_level", 1)), 1, 2)
	recovered_rescue_ship = bool(call("_try_grant_guardian_rescue_ship"))
	boss_pattern_index = maxi(0, int(payload.get("boss_pattern_index", 0)))
	boss_state_timer = 0.0
	player_hurt_timer = 0.0
	attack_cooldown = 0.0
	weapon_skill_cooldown = 0.0
	goal_complete = _has_advanced_drill()
	scout_rumor_state = "available"
	if saved_version >= 43:
		var saved_rumor_state := str(payload.get("scout_rumor_state", "available"))
		if ["available", "accepted", "complete"].has(saved_rumor_state):
			scout_rumor_state = saved_rumor_state
	var has_scout := false
	for villager_variant in villagers.values():
		if str(villager_variant.get("role", "")) == "scout":
			has_scout = true
	if not has_scout:
		scout_rumor_state = "available"
	status_message = "Save carregado. Seed %d restaurada." % world_seed
	if recovered_rescue_ship:
		status_message += " Nave de resgate recuperada; toque em Rotas ou pressione N."
	_advance_power_grid(0.0)
	queue_redraw()
	_sync_tree_canopies()

func _create_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 5
	add_child(canvas)
	var panel := Panel.new()
	hud_panel = panel
	panel.position = Vector2(16.0, 16.0)
	panel.size = Vector2(660.0, 744.0)
	panel.visible = false
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.035, 0.045, 0.055, 0.94)
	panel_style.border_color = Color("b7c7a4")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", panel_style)
	canvas.add_child(panel)
	hud_label = Label.new()
	hud_label.position = Vector2(14.0, 10.0)
	hud_label.size = Vector2(630.0, 724.0)
	hud_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_label.add_theme_color_override("font_color", Color("f2f0df"))
	hud_label.add_theme_font_size_override("font_size", 14)
	panel.add_child(hud_label)
	var ui_script := preload("res://scripts/game_ui.gd")
	game_ui = ui_script.new()
	add_child(game_ui)
	game_ui.action_requested.connect(_on_mobile_action)
	game_ui.setup(self, OS.has_feature("mobile") or DisplayServer.is_touchscreen_available())
	raid_alarm_player = AudioStreamPlayer.new()
	raid_alarm_player.name = "VillageRaidAlarm"
	raid_alarm_player.stream = load("res://assets/audio/village_raid_alert.wav")
	raid_alarm_player.bus = "SFX"
	add_child(raid_alarm_player)

func _wildlife_hud_text() -> String:
	var companion_index := _companion_index(selected_companion_id)
	var companion_text := "sem companheiro"
	if companion_index >= 0:
		var companion: Dictionary = creature_catalog[companion_index]
		var ability_text := str(companion.get("ability_name", "habilidade")) if bool(companion.get("ability_unlocked", false)) else "habilidade no vínculo %d" % CREATURE_BOND_SKILL_THRESHOLD
		var form_text := " · forma evoluída" if int(companion.get("evolution_stage", 0)) > 0 else ""
		var charm_text := " · amuleto" if bool(companion.get("bond_charm_equipped", false)) else ""
		companion_text = "%s · %s Nv.%d · vínculo %d · %s · vida %d/%d%s%s" % [str(companion.get("name", "criatura")), _creature_affinity(str(companion.get("template", "grazer"))).capitalize(), _creature_level(companion), int(companion.get("bond_xp", 0)), ability_text, int(companion.get("health", 0)), int(companion.get("max_health", 1)), form_text, charm_text]
	var support_text := "%d amuletos · %d tônicos" % [int(inventory.get("bond_charm", 0)), int(inventory.get("bond_tonic", 0))]
	if creature_battle.get("active", false):
		var battle_wild: Dictionary = wild_creatures.get(str(creature_battle.get("wild_id", "")), {})
		var battle_companion_index := _companion_index(str(creature_battle.get("companion_id", "")))
		var battle_companion: Dictionary = creature_catalog[battle_companion_index] if battle_companion_index >= 0 else {}
		var battle_companion_name := str(battle_companion.get("name", "companheiro"))
		var battle_companion_affinity := _creature_affinity(str(battle_companion.get("template", "grazer"))).capitalize()
		var battle_wild_affinity := _creature_affinity(str(battle_wild.get("template", "grazer"))).capitalize()
		var cooldown := float(creature_battle.get("tonic_cooldown", 0.0))
		var cooldown_text := "recarga %.1f s" % cooldown if cooldown > 0.0 else "H disponível"
		return "\nFauna %d · catálogo %d · bio-selos %d\nBatalha: %s (%s) %d HP × %s (%s) %d HP\nCompanheiro: %s\nSuporte: %s · %s" % [wild_creatures.size(), creature_catalog.size(), int(inventory.get("bio_capsule", 0)), battle_companion_name, battle_companion_affinity, int(creature_battle.get("companion_hp", 0)), str(battle_wild.get("name", "predador")), battle_wild_affinity, int(creature_battle.get("wild_hp", 0)), companion_text, support_text, cooldown_text]
	var nearby_id := _closest_wild_creature(player.global_position, TILE_SIZE * 2.2, "", "")
	var nearby_text := "nenhuma por perto"
	if not nearby_id.is_empty():
		var nearby: Dictionary = wild_creatures[nearby_id]
		nearby_text = "%s · %d/%d HP · %s" % [str(nearby.get("name", "criatura")), int(nearby.get("health", 0)), int(nearby.get("max_health", 1)), str(nearby.get("state", "roaming"))]
	return "\nFauna %d · catálogo %d · bio-selos %d\nCompanheiro: %s\nCriatura próxima: %s\nSuporte: %s · J amuleto · U equipar · Y tônico" % [wild_creatures.size(), creature_catalog.size(), int(inventory.get("bio_capsule", 0)), companion_text, nearby_text, support_text]
