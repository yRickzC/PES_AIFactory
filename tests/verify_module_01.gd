extends "res://tests/verify_base.gd"

func _verify_core_01() -> bool:
	check_context["game"] = MAIN_SCENE.instantiate()
	root.add_child(check_context["game"])
	await process_frame
	await process_frame
	if not _expect(int((check_context["game"].get("inventory") as Dictionary).get("crop_seed", 0)) == 0 and int((check_context["game"].get("inventory") as Dictionary).get("wood", -1)) == 0 and int((check_context["game"].get("inventory") as Dictionary).get("stone", -1)) == 0 and int((check_context["game"].get("inventory") as Dictionary).get("field_food", -1)) == 0 and int((check_context["game"].get("inventory") as Dictionary).get("credits", -1)) == 0 and int((check_context["game"].get("inventory") as Dictionary).get("crude_oil", -1)) == 0 and int((check_context["game"].get("inventory") as Dictionary).get("refined_fuel", -1)) == 0 and int((check_context["game"].get("inventory") as Dictionary).get("steel_plate", -1)) == 0 and int((check_context["game"].get("inventory") as Dictionary).get("silicon_ore", -1)) == 0 and int((check_context["game"].get("inventory") as Dictionary).get("silicon_wafer", -1)) == 0 and int((check_context["game"].get("inventory") as Dictionary).get("aluminum_ore", -1)) == 0 and int((check_context["game"].get("inventory") as Dictionary).get("aluminum_plate", -1)) == 0 and int((check_context["game"].get("inventory") as Dictionary).get("nichrome_bar", -1)) == 0, "A new game should begin with an empty inventory and no tools, money, fuel or advanced materials."):
		return false
	check_context["game"].call("_refresh_hud")
	check_context["starting_hud"] = check_context["game"].get("hud_label")
	if not _expect(check_context["starting_hud"] != null and check_context["starting_hud"].text.contains("Bioma: Floresta"), "The starting clearing should be in a forest and show its biome in the HUD."):
		return false
	check_context["ui"] = check_context["game"].get("game_ui")
	check_context["inventory_panel"] = check_context["ui"].get("_inventory_panel")
	if not _expect(check_context["ui"] != null and not check_context["game"].get("debug_hud_open") and not (check_context["game"].get("hud_panel") as Panel).visible, "The regular HUD should stay playable while the diagnostic panel starts closed."):
		return false
	var status_panel: Control = check_context["ui"].get("_status_panel")
	if not _expect(status_panel.size.y <= 160.0, "The opening status card should fit its text instead of covering the left side of the world."):
		return false
	check_context["ui"].call("toggle_inventory")
	check_context["inventory_panel_ui"] = check_context["ui"].get("_inventory_panel")
	check_context["inventory_summary"] = check_context["inventory_panel_ui"].get("_summary")
	if not _expect((check_context["inventory_panel"] as Control).visible and check_context["inventory_panel_ui"].get("_grid").get_child_count() > 0 and str(check_context["inventory_summary"].text).contains("itens"), "The inventory button should open a slotted bag with item counts."):
		return false
	var summary_parts := str(check_context["inventory_summary"].text).split("·")
	var item_total_before := int(str(summary_parts[1]).strip_edges().get_slice(" ", 0))
	check_context["inventory"] = check_context["game"].get("inventory")
	check_context["wood_count_before_ui_refresh"] = int(check_context["inventory"].get("wood", 0))
	check_context["inventory"]["wood"] = check_context["wood_count_before_ui_refresh"] + 1
	check_context["ui"].call("refresh", check_context["game"])
	var refreshed_total_parts := str(check_context["inventory_summary"].text).split("·")
	var wood_slot_found := false
	for grid_name in ["_hotbar_grid", "_grid"]:
		for slot in check_context["inventory_panel_ui"].get(grid_name).get_children():
			if str(slot.tooltip_text).begins_with("madeira × %d" % (check_context["wood_count_before_ui_refresh"] + 1)):
				wood_slot_found = true
	var refreshed_total := int(str(refreshed_total_parts[1]).strip_edges().get_slice(" ", 0))
	if not _expect(refreshed_total == item_total_before + 1 and wood_slot_found, "Inventory refresh: total %d, expected %d, wood slot %s, summary %s." % [refreshed_total, item_total_before + 1, wood_slot_found, check_context["inventory_summary"].text]):
		return false
	check_context["inventory"]["wood"] = check_context["wood_count_before_ui_refresh"]
	check_context["ui"].call("refresh", check_context["game"])
	check_context["ui"].call("toggle_inventory")
	if not _expect(not (check_context["inventory_panel"] as Control).visible, "Closing the inventory should return to gameplay."):
		return false
	check_context["touch_ui"] = (load("res://scripts/game_ui.gd") as Script).new()
	root.add_child(check_context["touch_ui"])
	check_context["touch_ui"].call("setup", check_context["game"], true)
	check_context["touch_player"] = check_context["game"].get_node("Player")
	if not _expect(check_context["touch_ui"].get("_stick") != null and check_context["touch_ui"].get("_action_pad") != null, "Touch layout should provide a move stick and a set of action buttons."):
		return false
	var touch_stick: Control = check_context["touch_ui"].get("_stick")
	var touch_press := InputEventScreenTouch.new()
	touch_press.pressed = true
	touch_press.position = touch_stick.size * 0.5 + Vector2(30.0, 36.0)
	touch_stick.call("_gui_input", touch_press)
	if not _expect((check_context["touch_player"].get("touch_direction") as Vector2).length() > 0.7, "Touch movement should send an analog direction to the player controller."):
		return false
	check_context["touch_ui"].action_requested.connect(Callable(check_context["game"], "_on_mobile_action"))
	var touch_skill_button: Button = check_context["touch_ui"].get("_action_pad").get_child(3)
	touch_skill_button.emit_signal("pressed")
	if not _expect(str(check_context["game"].get("status_message")).contains("disponível na caverna"), "Touch action buttons should reach gameplay actions."):
		return false
	var touch_release := InputEventScreenTouch.new()
	touch_stick.call("_gui_input", touch_release)
	if not _expect(check_context["touch_player"].get("touch_direction") == Vector2.ZERO, "Releasing the joystick should stop touch movement."):
		return false
	check_context["touch_ui"].queue_free()
	check_context["tree_cell"] = Vector2i(38, 42)
	check_context["tree_texture"] = PixelArt.tree_texture(1)
	check_context["lava_texture"] = PixelArt.terrain_texture("lava", "volcanic", 2)
	if not _expect(Vector2(check_context["tree_texture"].get_size()) == Vector2(32, 40) and Vector2(check_context["lava_texture"].get_size()) == Vector2(16, 16) and not bool(check_context["game"].call("is_walkable", check_context["game"].call("_cell_center", check_context["tree_cell"]))) and bool(check_context["game"].call("is_walkable", check_context["game"].call("_cell_center", check_context["tree_cell"] + Vector2i(1, 0)))), "World tiles should stay 16×16 while trees use a larger sprite and block only at the trunk."):
		return false
	check_context["dungeon_probe"] = MAIN_SCENE.instantiate()
	root.add_child(check_context["dungeon_probe"])
	await process_frame
	check_context["habitat_counts"] = {
		"grazer": {"forest": 0, "desert": 0, "highlands": 0, "volcanic": 0, "frozen": 0},
		"skitter": {"forest": 0, "desert": 0, "highlands": 0, "volcanic": 0, "frozen": 0},
		"stalker": {"forest": 0, "desert": 0, "highlands": 0, "volcanic": 0, "frozen": 0},
	}
	for seed in [12345, 12346, 12347]:
		check_context["dungeon_probe"].set("world_seed", seed)
		check_context["dungeon_probe"].call("_generate_world")
		if not _expect(_dungeon_layout_is_valid(check_context["dungeon_probe"]) and int(check_context["dungeon_probe"].get("dungeon_layout_id")) == posmod(seed, 3), "Each seeded dungeon template should produce an accessible room and locked gate."):
			return false
		var first_biomes: Dictionary = (check_context["dungeon_probe"].get("biomes") as Dictionary).duplicate(true)
		var first_resources: Dictionary = (check_context["dungeon_probe"].get("resources") as Dictionary).duplicate(true)
		var silicon_deposit_count := 0
		var aluminum_deposit_count := 0
		for resource_cell_variant in first_resources:
			var resource_cell: Vector2i = resource_cell_variant
			var resource_entry: Dictionary = first_resources[resource_cell]
			var resource_kind := str(resource_entry.get("kind", ""))
			if resource_kind == "silicon_ore":
				silicon_deposit_count += 1
				if not _expect(str(resource_entry.get("deposit_id", "")).begins_with("silicon_ore_") and Vector2(resource_cell).distance_to(Vector2(check_context["dungeon_probe"].get("spawn_cell"))) >= 12.0, "Silicon deposits should have stable identities and stay outside the starter clearing."):
					return false
			elif resource_kind == "aluminum_ore":
				aluminum_deposit_count += 1
				if not _expect(str(resource_entry.get("deposit_id", "")).begins_with("aluminum_ore_") and Vector2(resource_cell).distance_to(Vector2(check_context["dungeon_probe"].get("spawn_cell"))) >= 12.0, "Aluminum deposits should have stable identities and stay outside the starter clearing."):
					return false
		if not _expect(silicon_deposit_count > 0, "Each tested world seed should provide at least one silicon deposit."):
			return false
		if not _expect(aluminum_deposit_count > 0, "Each tested world seed should provide at least one aluminum deposit."):
			return false
		var first_cave_pillars: Dictionary = (check_context["dungeon_probe"].get("cave_resource_pillars") as Dictionary).duplicate(true)
		var ore_kinds: Array = check_context["dungeon_probe"].get("ORE_KINDS")
		var expected_pillar_count := 0
		for resource_cell_variant in first_resources:
			var resource_cell: Vector2i = resource_cell_variant
			var resource_entry: Dictionary = first_resources[resource_cell]
			if not ore_kinds.has(str(resource_entry.get("kind", ""))):
				continue
			expected_pillar_count += 1
			var pillar: Dictionary = first_cave_pillars.get(resource_cell, {})
			if not _expect(pillar.get("surface_cell", Vector2i(-1, -1)) == resource_cell and str(pillar.get("deposit_id", "")) == str(resource_entry.get("deposit_id", "")), "Every surface ore should have one cave pillar linked to the same deposit identity and projection."):
				return false
		if not _expect(first_cave_pillars.size() == expected_pillar_count, "The cave should contain exactly one derived pillar link per surface ore deposit."):
			return false
		var land_biome_counts: Dictionary = {"forest": 0, "desert": 0, "highlands": 0, "volcanic": 0, "frozen": 0}
		var generated_terrain: Dictionary = check_context["dungeon_probe"].get("terrain")
		for cell_variant in first_biomes:
			var cell: Vector2i = cell_variant
			if int(generated_terrain.get(cell, 1)) != 1:
				var biome_id := str(first_biomes[cell])
				land_biome_counts[biome_id] = int(land_biome_counts.get(biome_id, 0)) + 1
		if not _expect(int(land_biome_counts.get("forest", 0)) > 0 and int(land_biome_counts.get("desert", 0)) > 0 and int(land_biome_counts.get("highlands", 0)) > 0 and int(land_biome_counts.get("volcanic", 0)) > 0 and int(land_biome_counts.get("frozen", 0)) >= 4, "Each tested seed should generate land in all five biomes, including a frozen patch."):
			return false
		var spawn_cell: Vector2i = check_context["dungeon_probe"].get("spawn_cell")
		if not _expect(str(first_biomes.get(spawn_cell, "")) == "forest", "The starter clearing should remain in a forest for every seed."):
			return false
		var guaranteed_resources: Dictionary = check_context["dungeon_probe"].get("resources")
		var guaranteed_cells: Dictionary = {
			"wood": spawn_cell + Vector2i(-2, 2),
			"stone": spawn_cell + Vector2i(-2, -2),
			"copper_ore": spawn_cell + Vector2i(5, 0),
			"carbon_ore": spawn_cell + Vector2i(5, -4),
			"iron_ore": spawn_cell + Vector2i(5, 4),
		}
		for resource_kind in guaranteed_cells:
			var resource_cell: Vector2i = guaranteed_cells[resource_kind]
			if not _expect(str(guaranteed_resources.get(resource_cell, {}).get("kind", "")) == str(resource_kind), "The starter %s deposit should remain guaranteed for every seed." % str(resource_kind)):
				return false
		if not _expect(float(check_context["dungeon_probe"].call("_resource_spawn_multiplier", "forest", "wood")) > float(check_context["dungeon_probe"].call("_resource_spawn_multiplier", "desert", "wood")) and float(check_context["dungeon_probe"].call("_resource_spawn_multiplier", "desert", "copper_ore")) > float(check_context["dungeon_probe"].call("_resource_spawn_multiplier", "forest", "copper_ore")) and float(check_context["dungeon_probe"].call("_resource_spawn_multiplier", "highlands", "iron_ore")) > float(check_context["dungeon_probe"].call("_resource_spawn_multiplier", "desert", "iron_ore")) and float(check_context["dungeon_probe"].call("_resource_spawn_multiplier", "desert", "silicon_ore")) > float(check_context["dungeon_probe"].call("_resource_spawn_multiplier", "forest", "silicon_ore")) and float(check_context["dungeon_probe"].call("_resource_spawn_multiplier", "desert", "aluminum_ore")) > float(check_context["dungeon_probe"].call("_resource_spawn_multiplier", "forest", "aluminum_ore")), "Biomes should favor their planned existing resources, silicon and aluminum."):
			return false
		var first_wildlife: Dictionary = check_context["dungeon_probe"].get("wild_creatures")
		if not _expect(first_wildlife.size() == 7, "Each seeded surface should place the planned small wildlife population."):
			return false
		var wildlife_ids: Array = first_wildlife.keys()
		wildlife_ids.sort()
		var first_snapshot: Array = []
		var unique_ids: Dictionary = {}
		var occupied_wildlife_cells: Array[Vector2i] = []
		for wildlife_id_variant in wildlife_ids:
			var wildlife_id := str(wildlife_id_variant)
			var creature: Dictionary = first_wildlife[wildlife_id]
			var position: Vector2 = creature.get("position", Vector2.ZERO)
			if not _expect(not unique_ids.has(wildlife_id) and not str(creature.get("species_id", "")).is_empty() and not str(creature.get("name", "")).is_empty(), "Generated creatures need unique stable identities and generated names."):
				return false
			unique_ids[wildlife_id] = true
			var wildlife_cell: Vector2i = check_context["dungeon_probe"].call("_world_to_cell", position)
			if not _expect(bool(check_context["dungeon_probe"].call("_is_valid_wildlife_spawn", wildlife_cell, occupied_wildlife_cells)), "Generated wildlife must avoid water, deposits, dungeon cells, the village, buildings and one another."):
				return false
			occupied_wildlife_cells.append(wildlife_cell)
			var template := str(creature.get("template", ""))
			var counts: Dictionary = check_context["habitat_counts"].get(template, {})
			var wildlife_biome := str(first_biomes.get(wildlife_cell, ""))
			counts[wildlife_biome] = int(counts.get(wildlife_biome, 0)) + 1
			check_context["habitat_counts"][template] = counts
			first_snapshot.append([wildlife_id, str(creature.get("species_id", "")), str(creature.get("name", "")), position.x, position.y])
		var fallback_rng := RandomNumberGenerator.new()
		fallback_rng.seed = seed + 991
		var fallback_occupied: Array[Vector2i] = []
		var fallback_cell: Vector2i = check_context["dungeon_probe"].call("_find_wildlife_spawn", fallback_rng, fallback_occupied, "unmapped_template")
		if not _expect(fallback_cell.x >= 0 and bool(check_context["dungeon_probe"].call("_is_valid_wildlife_spawn", fallback_cell, fallback_occupied)), "Wildlife spawning should fall back to a safe cell if a template has no preferred habitat."):
			return false
		var first_center: Vector2i = check_context["dungeon_probe"].get("dungeon_center")
		var first_dungeon_id: Variant = str(check_context["dungeon_probe"].get("dungeon_id"))
		check_context["dungeon_probe"].call("_generate_world")
		if not _expect(check_context["dungeon_probe"].get("dungeon_center") == first_center and str(check_context["dungeon_probe"].get("dungeon_id")) == first_dungeon_id, "Regenerating a world with the same seed should keep its dungeon stable."):
			return false
		if not _expect((check_context["dungeon_probe"].get("biomes") as Dictionary) == first_biomes and (check_context["dungeon_probe"].get("resources") as Dictionary) == first_resources, "Regenerating a world with the same seed should reproduce biome regions and resource deposits."):
			return false
		if not _expect((check_context["dungeon_probe"].get("cave_resource_pillars") as Dictionary) == first_cave_pillars, "Regenerating a world with the same seed should reproduce the linked cave pillars."):
			return false
		var second_wildlife: Dictionary = check_context["dungeon_probe"].get("wild_creatures")
		var second_ids: Array = second_wildlife.keys()
		second_ids.sort()
		var second_snapshot: Array = []
		for wildlife_id_variant in second_ids:
			var wildlife_id := str(wildlife_id_variant)
			var creature: Dictionary = second_wildlife[wildlife_id]
			var position: Vector2 = creature.get("position", Vector2.ZERO)
			second_snapshot.append([wildlife_id, str(creature.get("species_id", "")), str(creature.get("name", "")), position.x, position.y])
		if not _expect(second_snapshot == first_snapshot, "The same world seed should reproduce wildlife species, names and spawn points."):
			return false
	check_context["grazer_habitats"] = check_context["habitat_counts"].get("grazer", {})
	check_context["skitter_habitats"] = check_context["habitat_counts"].get("skitter", {})
	check_context["stalker_habitats"] = check_context["habitat_counts"].get("stalker", {})
	if not _expect(int(check_context["grazer_habitats"].get("forest", 0)) + int(check_context["grazer_habitats"].get("highlands", 0)) + int(check_context["grazer_habitats"].get("volcanic", 0)) + int(check_context["grazer_habitats"].get("frozen", 0)) > int(check_context["grazer_habitats"].get("desert", 0)), "Seeded herbivores should favor forest, highland, volcanic and frozen habitats."):
		return false
	if not _expect(int(check_context["skitter_habitats"].get("forest", 0)) + int(check_context["skitter_habitats"].get("desert", 0)) + int(check_context["skitter_habitats"].get("frozen", 0)) > int(check_context["skitter_habitats"].get("highlands", 0)) + int(check_context["skitter_habitats"].get("volcanic", 0)), "Seeded small wildlife should favor deserts, forest borders and some cold regions."):
		return false
	if not _expect(int(check_context["stalker_habitats"].get("forest", 0)) + int(check_context["stalker_habitats"].get("highlands", 0)) + int(check_context["stalker_habitats"].get("volcanic", 0)) + int(check_context["stalker_habitats"].get("frozen", 0)) > int(check_context["stalker_habitats"].get("desert", 0)), "Seeded predators should favor regions where herbivores also appear."):
		return false
	check_context["copper_cell"] = Vector2i(45, 40)
	check_context["carbon_cell"] = Vector2i(45, 36)
	check_context["iron_cell"] = Vector2i(45, 44)
	check_context["resources"] = check_context["game"].get("resources")
	if not _expect(str(check_context["resources"].get(check_context["copper_cell"], {}).get("kind", "")) == "copper_ore", "The starter copper deposit is missing."):
		return false
	if not _expect(str(check_context["resources"].get(check_context["carbon_cell"], {}).get("kind", "")) == "carbon_ore", "The starter carbon deposit is missing."):
		return false
	if not _expect(str(check_context["resources"].get(check_context["iron_cell"], {}).get("kind", "")) == "iron_ore", "The starter iron deposit is missing."):
		return false
	check_context["silicon_cell"] = Vector2i(-1, -1)
	check_context["silicon_direction"] = 0
	var silicon_directions: Array = check_context["game"].get("DIRECTIONS")
	for resource_cell_variant in check_context["resources"]:
		var resource_cell: Vector2i = resource_cell_variant
		if str(check_context["resources"][resource_cell].get("kind", "")) != "silicon_ore" or int(check_context["resources"][resource_cell].get("remaining", 0)) <= 0:
			continue
		for direction_index in range(silicon_directions.size()):
			var direction: Vector2i = silicon_directions[direction_index]
			var clear_line := true
			for offset in range(3):
				var line_cell := resource_cell + direction * offset
				var terrain: Dictionary = check_context["game"].get("terrain")
				var line_terrain := int(terrain.get(line_cell, 0))
				if not terrain.has(line_cell) or line_terrain == 0 or line_terrain == TERRAIN_LAVA or str((check_context["game"].get("biomes") as Dictionary).get(line_cell, "")) == BIOME_FROZEN:
					clear_line = false
					break
				if offset > 0 and (check_context["resources"].has(line_cell) or (check_context["game"].get("city_buildings") as Dictionary).has(line_cell) or (check_context["game"].get("village_buildings") as Dictionary).has(line_cell)):
					clear_line = false
					break
			if clear_line:
				check_context["silicon_cell"] = resource_cell
				check_context["silicon_direction"] = direction_index
				break
		if check_context["silicon_cell"].x >= 0:
			break
	if not _expect(check_context["silicon_cell"].x >= 0, "The default world should contain an accessible silicon deposit."):
		return false

	check_context["inventory"] = check_context["game"].get("inventory")
	check_context["inventory"]["wood"] = 100
	check_context["inventory"]["stone"] = 100
	if not _build_line(check_context["game"], check_context["copper_cell"]):
		return false
	if not _wait_for_count(check_context["game"], "copper_plate", 1, 180):
		_expect(false, "The copper line did not produce a conductive plate.")
		return false

	check_context["inventory"] = check_context["game"].get("inventory")
	check_context["plates_before_carbon"] = int(check_context["inventory"].get("copper_plate", 0))
	if not _build_line(check_context["game"], check_context["carbon_cell"]):
		return false
	if not _wait_for_count(check_context["game"], "copper_plate", check_context["plates_before_carbon"] + 1, 180):
		_expect(false, "The carbon line did not produce an equivalent conductive plate.")
		return false

	if not _build_line(check_context["game"], check_context["iron_cell"]):
		return false
	if not _wait_for_count(check_context["game"], "iron_plate", 3, 500):
		_expect(false, "The iron line did not produce three structural plates.")
		return false

	check_context["inventory"] = check_context["game"].get("inventory")
	check_context["copper_plates_before_wire"] = int(check_context["inventory"].get("copper_plate", 0))
	check_context["game"].call("_craft_copper_wire")
	check_context["inventory"] = check_context["game"].get("inventory")
	if not _expect(int(check_context["inventory"].get("copper_wire", 0)) == 2 and int(check_context["inventory"].get("copper_plate", 0)) == check_context["copper_plates_before_wire"] - 1, "One conductive plate should craft two copper wires."):
		return false
	check_context["game"].call("_craft_circuit")
	check_context["inventory"] = check_context["game"].get("inventory")
	var crafted_circuit_count := int(check_context["inventory"].get("circuit", 0))
	var remaining_copper_wire_count := int(check_context["inventory"].get("copper_wire", 0))
	var circuit_recipe_succeeded := crafted_circuit_count == 1 and remaining_copper_wire_count == 0
	if not _expect(circuit_recipe_succeeded, "Two wires and an iron plate should craft one circuit."):
		return false
	check_context["buildings_before_alloy"] = (check_context["game"].get("buildings") as Dictionary).duplicate(true)
	check_context["alloy_smelter"] = _test_factory_building("smelter")
	check_context["alloy_smelter"]["ore_buffer"] = {"iron_ore": 2, "carbon_ore": 1}
	check_context["alloy_smelter"]["timer"] = 2.19
	check_context["alloy_smelter_cell"] = Vector2i(74, 74)
	check_context["game"].set("buildings", {check_context["alloy_smelter_cell"]: check_context["alloy_smelter"]})
	check_context["game"].call("_advance_factory", 0.02)
	check_context["inventory"] = check_context["game"].get("inventory")
	check_context["buildings"] = check_context["game"].get("buildings")
	if not _expect(int(check_context["inventory"].get("steel_plate", 0)) == 1 and int(check_context["buildings"][check_context["alloy_smelter_cell"]].get("ore_buffer", {}).get("iron_ore", 0)) == 1 and int(check_context["buildings"][check_context["alloy_smelter_cell"]].get("ore_buffer", {}).get("carbon_ore", 0)) == 0, "A mixed iron and carbon feed should make one steel plate and preserve unmatched iron."):
		return false
	check_context["game"].set("buildings", check_context["buildings_before_alloy"])
	check_context["buildings_before_silicon"] = (check_context["game"].get("buildings") as Dictionary).duplicate(true)
	var silicon_line_built := _build_line(check_context["game"], check_context["silicon_cell"], int(check_context["silicon_direction"]))
	if not silicon_line_built:
		return false
	check_context["silicon_line_buildings"] = {}
	check_context["live_silicon_buildings"] = check_context["game"].get("buildings")
	var silicon_direction: Vector2i = silicon_directions[int(check_context["silicon_direction"])]
	for line_cell in [check_context["silicon_cell"], check_context["silicon_cell"] + silicon_direction, check_context["silicon_cell"] + silicon_direction * 2]:
		if check_context["live_silicon_buildings"].has(line_cell):
			check_context["silicon_line_buildings"][line_cell] = check_context["live_silicon_buildings"][line_cell]
	check_context["game"].set("buildings", check_context["silicon_line_buildings"])
	var silicon_ready := _wait_for_count(check_context["game"], "silicon_wafer", 1, 500)
	if not silicon_ready:
		_expect(false, "The silicon line did not extract and smelt a wafer.")
		return false
	check_context["game"].set("buildings", check_context["buildings_before_silicon"])

	(check_context["game"].get_node("Player") as Node2D).position = _cell_center(check_context["copper_cell"])
	check_context["game"].call("_remove_building", check_context["copper_cell"])
	check_context["buildings"] = check_context["game"].get("buildings")
	if not _expect(not check_context["buildings"].has(check_context["copper_cell"]), "The starter drill should be removable before upgrading it."):
		return false
	check_context["game"].set("selected_building", "advanced_drill")
	check_context["inventory"] = check_context["game"].get("inventory")
	check_context["inventory"]["silicon_wafer"] = 1
	check_context["inventory"]["nichrome_bar"] = 1
	check_context["game"].set("inventory", check_context["inventory"])
	check_context["game"].call("_place_building", check_context["copper_cell"])
	check_context["buildings"] = check_context["game"].get("buildings")
	check_context["inventory"] = check_context["game"].get("inventory")
	if not _expect(str(check_context["buildings"].get(check_context["copper_cell"], {}).get("kind", "")) == "advanced_drill" and bool(check_context["game"].get("goal_complete")) and int(check_context["inventory"].get("steel_plate", -1)) == 0 and int(check_context["inventory"].get("silicon_wafer", -1)) == 0 and int(check_context["inventory"].get("nichrome_bar", -1)) == 0 and int(check_context["inventory"].get("iron_plate", -1)) == 1 and int(check_context["inventory"].get("circuit", -1)) == 0, "The advanced drill should consume one circuit, iron plate, steel plate, silicon wafer and nichrome bar."):
		return false

	check_context["expected_dungeon_id"] = str(check_context["game"].get("dungeon_id"))
	check_context["expected_dungeon_center"] = check_context["game"].get("dungeon_center")
	check_context["game"].call("_save_game")
	check_context["expected_inventory"] = (check_context["game"].get("inventory") as Dictionary).duplicate(true)
	check_context["expected_seed"] = int(check_context["game"].get("world_seed"))
	check_context["expected_building_count"] = (check_context["game"].get("buildings") as Dictionary).size()
	check_context["expected_biomes"] = (check_context["game"].get("biomes") as Dictionary).duplicate(true)
	check_context["game"].set("world_seed", check_context["expected_seed"] + 1)
	check_context["inventory"] = check_context["game"].get("inventory")
	check_context["inventory"]["circuit"] = 99
	check_context["game"].call("_load_game")
	check_context["inventory"] = check_context["game"].get("inventory")
	check_context["buildings"] = check_context["game"].get("buildings")
	if not _expect(int(check_context["game"].get("world_seed")) == check_context["expected_seed"] and int(check_context["inventory"].get("iron_plate", 0)) == int(check_context["expected_inventory"].get("iron_plate", 0)) and int(check_context["inventory"].get("circuit", 0)) == int(check_context["expected_inventory"].get("circuit", 0)) and int(check_context["inventory"].get("silicon_wafer", 0)) == int(check_context["expected_inventory"].get("silicon_wafer", 0)), "The 0.2 save should restore its seed and new inventory."):
		return false
	if not _expect(check_context["buildings"].size() == check_context["expected_building_count"] and str(check_context["buildings"].get(check_context["copper_cell"], {}).get("kind", "")) == "advanced_drill", "The 0.2 save should restore the factory and advanced drill."):
		return false
	if not _expect(str(check_context["game"].get("dungeon_id")) == check_context["expected_dungeon_id"] and check_context["game"].get("dungeon_center") == check_context["expected_dungeon_center"], "The cave dungeon layout should be stable for the same seed."):
		return false
	if not _expect((check_context["game"].get("biomes") as Dictionary) == check_context["expected_biomes"], "Loading a save should regenerate the same biome map from its seed without a biome save field."):
		return false

	check_context["game"].set("current_layer", "cave")
	check_context["game"].call("_refresh_hud")
	check_context["cave_entrance"] = check_context["game"].get("cave_entrance")
	check_context["dungeon_center"] = check_context["game"].get("dungeon_center")
	check_context["gate_cell"] = check_context["game"].get("dungeon_gate_cell")
	check_context["carved_cells"] = check_context["game"].get("cave_carved_cells")
	check_context["dungeon_floors"] = check_context["game"].get("dungeon_floor_cells")
	if not _expect(check_context["carved_cells"].has(check_context["cave_entrance"]) and check_context["carved_cells"].size() > 8 and check_context["dungeon_floors"].has(check_context["dungeon_center"]), "The seeded room should connect to a carved cave corridor."):
		return false
	for carved_cell in check_context["carved_cells"]:
		if not _expect(not bool(check_context["game"].call("_is_cave_wall", carved_cell)), "A generated cave corridor cell should be walkable."):
			return false
	check_context["gate_world_position"] = _cell_center(check_context["gate_cell"])
	if not _expect(bool(check_context["game"].call("_is_cave_wall", check_context["gate_cell"])) and not bool(check_context["game"].call("is_walkable", check_context["gate_world_position"])), "The dungeon gate should block the exit before the guardian is defeated."):
		return false
	check_context["resources"] = check_context["game"].get("resources")
	check_context["resources"][check_context["gate_cell"]] = {"kind": "copper_ore", "remaining": 1, "deposit_id": "sealed-wall-test"}
	if not _expect(not bool(check_context["game"].call("_mine_cell", check_context["gate_cell"])) and int(check_context["resources"][check_context["gate_cell"]].get("remaining", 0)) == 1, "A resource marker must not make an intact dungeon wall mineable."):
		return false
	check_context["resources"].erase(check_context["gate_cell"])

	return true
