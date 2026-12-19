extends "res://tests/verify_module_03.gd"

func _verify_core_04() -> bool:
	check_context["migrated_inventory"] = check_context["dungeon_probe"].get("inventory")
	if not _expect(check_context["migrated_catalog"].is_empty() and check_context["migrated_wildlife"].size() == 7 and int(check_context["migrated_inventory"].get("bio_capsule", -1)) == 0, "A 0.3 save should migrate to a seeded ecosystem with an empty collection."):
		return false

	check_context["dungeon_probe"].set("world_seed", 45123)
	check_context["dungeon_probe"].call("_generate_world")
	check_context["first_village_id"] = str(check_context["dungeon_probe"].get("village_id"))
	check_context["first_village_name"] = str(check_context["dungeon_probe"].get("village_name"))
	check_context["first_layout_id"] = int(check_context["dungeon_probe"].get("village_layout_id"))
	check_context["village_probe"] = check_context["dungeon_probe"].get("villagers")
	check_context["first_villager_names"] = {}
	check_context["first_species_by_role"] = {}
	check_context["unique_species_ids"] = {}
	for villager_id in check_context["village_probe"]:
		var villager: Dictionary = check_context["village_probe"][villager_id]
		check_context["first_villager_names"][villager_id] = str(villager.get("name", ""))
		var species_id := str(villager.get("species_id", ""))
		var species_name := str(villager.get("species_name", ""))
		var species_palette := int(villager.get("species_palette", -1))
		var species_form := str(villager.get("species_form", ""))
		var species_snapshot := [int(villager.get("species_seed", 0)), species_id, species_name, species_palette, species_form]
		check_context["first_species_by_role"][str(villager.get("role", ""))] = species_snapshot
		if not _expect(not species_id.is_empty() and not species_id.begins_with("resident_") and not species_name.is_empty() and int(villager.get("species_seed", 0)) != 0 and species_palette >= 0 and species_palette < 8 and ["long_ears", "horns", "crest", "frills"].has(species_form) and villager.get("species_color", Color()) is Color, "Each intelligent resident should receive a generated species ID, name, palette and form."):
			return false
		if not _expect(not check_context["unique_species_ids"].has(species_id), "Each resident in a village should have a distinct catalog identity."):
			return false
		check_context["unique_species_ids"][species_id] = true
	if not _expect(check_context["village_probe"].size() == 4, "Each generated village should have four residents."):
		return false
	check_context["dungeon_probe"].call("_generate_world")
	check_context["village_probe"] = check_context["dungeon_probe"].get("villagers")
	check_context["village_is_deterministic"] = str(check_context["dungeon_probe"].get("village_id")) == check_context["first_village_id"] and str(check_context["dungeon_probe"].get("village_name")) == check_context["first_village_name"] and int(check_context["dungeon_probe"].get("village_layout_id")) == check_context["first_layout_id"]
	for villager_id in check_context["village_probe"]:
		if str(check_context["village_probe"][villager_id].get("name", "")) != str(check_context["first_villager_names"].get(villager_id, "")):
			check_context["village_is_deterministic"] = false
		var villager: Dictionary = check_context["village_probe"][villager_id]
		var role := str(villager.get("role", ""))
		var species_snapshot := [int(villager.get("species_seed", 0)), str(villager.get("species_id", "")), str(villager.get("species_name", "")), int(villager.get("species_palette", -1)), str(villager.get("species_form", ""))]
		if species_snapshot != check_context["first_species_by_role"].get(role, []):
			check_context["village_is_deterministic"] = false
	if not _expect(check_context["village_is_deterministic"], "Village identity, layout and resident names should be stable for a seed."):
		return false
	check_context["hud_villager_id"] = str(check_context["village_probe"].keys()[0])
	check_context["hud_villager"] = check_context["village_probe"][check_context["hud_villager_id"]]
	check_context["species_hud_player"] = check_context["dungeon_probe"].get_node("Player")
	check_context["species_hud_player"].global_position = check_context["hud_villager"].get("position", Vector2.ZERO)
	check_context["dungeon_probe"].call("_refresh_hud")
	check_context["village_hud"] = check_context["dungeon_probe"].get("hud_label")
	check_context["hud_role_name"] = str(check_context["dungeon_probe"].call("_villager_role_name", str(check_context["hud_villager"].get("role", ""))))
	if not _expect(check_context["village_hud"] != null and check_context["village_hud"].text.contains(str(check_context["hud_villager"].get("species_name", ""))) and check_context["village_hud"].text.contains(check_context["hud_role_name"]), "The nearby villager HUD should show the generated species name and profession."):
		return false
	check_context["dungeon_probe"].set("world_seed", 45124)
	check_context["dungeon_probe"].call("_generate_world")
	check_context["village_probe"] = check_context["dungeon_probe"].get("villagers")
	check_context["new_seed_species_differ"] = true
	for villager in check_context["village_probe"].values():
		var role := str(villager.get("role", ""))
		var species_snapshot: Array = check_context["first_species_by_role"].get(role, [])
		if species_snapshot.size() >= 2 and str(villager.get("species_id", "")) == str(species_snapshot[1]):
			check_context["new_seed_species_differ"] = false
	if not _expect(check_context["new_seed_species_differ"], "Changing the world seed should produce new intelligent species identities."):
		return false
	check_context["dungeon_probe"].set("world_seed", 45123)
	check_context["dungeon_probe"].call("_generate_world")
	check_context["village_probe"] = check_context["dungeon_probe"].get("villagers")
	if not _expect(str(check_context["dungeon_probe"].call("_village_phase_for_clock", 0.0)) == "home" and str(check_context["dungeon_probe"].call("_village_phase_for_clock", 60.0)) == "work" and str(check_context["dungeon_probe"].call("_village_phase_for_clock", 190.0)) == "gathering" and str(check_context["dungeon_probe"].call("_village_phase_for_clock", 230.0)) == "home", "The compressed village day should have distinct home, work and gathering phases."):
		return false
	check_context["dungeon_probe"].set("world_clock", 0.0)
	check_context["dungeon_probe"].call("_advance_village", 60.0)
	check_context["village_probe"] = check_context["dungeon_probe"].get("villagers")
	check_context["routine_farmer_id"] = ""
	for villager_id in check_context["village_probe"]:
		if str(check_context["village_probe"][villager_id].get("role", "")) == "farmer":
			check_context["routine_farmer_id"] = str(villager_id)
	check_context["routine_farmer"] = check_context["village_probe"][check_context["routine_farmer_id"]]
	if not _expect(str(check_context["routine_farmer"].get("routine_phase", "")) == "work" and check_context["routine_farmer"].get("target_position", Vector2.ZERO) == check_context["routine_farmer"].get("work_position", Vector2.ONE), "Residents should leave home for their assigned workplace during the work phase."):
		return false
	check_context["dungeon_probe"].call("_advance_village", 132.0)
	check_context["village_probe"] = check_context["dungeon_probe"].get("villagers")
	check_context["routine_farmer"] = check_context["village_probe"][check_context["routine_farmer_id"]]
	if not _expect(str(check_context["routine_farmer"].get("routine_phase", "")) == "gathering" and check_context["routine_farmer"].get("target_position", Vector2.ZERO) == check_context["routine_farmer"].get("social_position", Vector2.ONE), "Residents should go to their own village meeting spots during gathering time."):
		return false
	check_context["dungeon_probe"].call("_advance_village", 42.0)
	check_context["village_probe"] = check_context["dungeon_probe"].get("villagers")
	check_context["routine_farmer"] = check_context["village_probe"][check_context["routine_farmer_id"]]
	if not _expect(str(check_context["routine_farmer"].get("routine_phase", "")) == "home" and check_context["routine_farmer"].get("target_position", Vector2.ZERO) == check_context["routine_farmer"].get("home_position", Vector2.ONE), "Residents should return to their homes at the end of the daily routine."):
		return false
	check_context["farmer_id"] = ""
	check_context["blacksmith_id"] = ""
	check_context["scout_id"] = ""
	for villager_id in check_context["village_probe"]:
		var villager: Dictionary = check_context["village_probe"][villager_id]
		match str(villager.get("role", "")):
			"farmer":
				check_context["farmer_id"] = str(villager_id)
			"blacksmith":
				check_context["blacksmith_id"] = str(villager_id)
			"scout":
				check_context["scout_id"] = str(villager_id)
	if not _expect(not check_context["farmer_id"].is_empty() and not check_context["blacksmith_id"].is_empty() and not check_context["scout_id"].is_empty(), "The seeded village should include a farmer, blacksmith and scout."):
		return false
	check_context["village_player"] = check_context["dungeon_probe"].get_node("Player")
	check_context["farmer"] = check_context["village_probe"][check_context["farmer_id"]]
	check_context["village_player"].position = check_context["farmer"].get("position", Vector2.ZERO)
	check_context["dungeon_probe"].set("inventory", {"wood": 4, "stone": 4, "copper_ore": 0, "carbon_ore": 0, "iron_ore": 0, "copper_plate": 0, "iron_plate": 4, "copper_wire": 0, "circuit": 0, "bio_capsule": 0})
	check_context["dungeon_probe"].call("_interact_villager")
	if not _expect(str((check_context["dungeon_probe"].get("villagers") as Dictionary)[check_context["farmer_id"]].get("request_state", "")) == "accepted", "Talking to a farmer should accept its seeded request."):
		return false
	check_context["dungeon_probe"].call("_interact_villager")
	check_context["village_inventory"] = check_context["dungeon_probe"].get("inventory")
	check_context["village_probe"] = check_context["dungeon_probe"].get("villagers")
	check_context["farmer"] = check_context["village_probe"][check_context["farmer_id"]]
	if not _expect(str(check_context["farmer"].get("request_state", "")) == "complete" and int(check_context["farmer"].get("relationship", 0)) == 20 and int(check_context["dungeon_probe"].get("village_reputation")) == 10 and int(check_context["village_inventory"].get("wood", 0)) == 1 and int(check_context["village_inventory"].get("bio_capsule", 0)) == 1, "Completing a resident request should consume the requested items once and grant relationship, reputation and a useful reward."):
		return false
	check_context["dungeon_probe"].call("_interact_villager")
	if not _expect(int((check_context["dungeon_probe"].get("inventory") as Dictionary).get("bio_capsule", 0)) == 1, "Repeating a completed request must not duplicate its reward."):
		return false
	check_context["blacksmith"] = check_context["village_probe"][check_context["blacksmith_id"]]
	check_context["village_player"].position = check_context["blacksmith"].get("position", Vector2.ZERO)
	check_context["dungeon_probe"].call("_interact_villager")
	check_context["dungeon_probe"].call("_interact_villager")
	check_context["village_probe"] = check_context["dungeon_probe"].get("villagers")
	check_context["blacksmith"] = check_context["village_probe"][check_context["blacksmith_id"]]
	if not _expect(str(check_context["blacksmith"].get("request_state", "")) == "complete" and int(check_context["dungeon_probe"].get("village_reputation")) == 20 and int((check_context["dungeon_probe"].get("inventory") as Dictionary).get("iron_plate", 0)) == 2, "The blacksmith request should establish the service reputation and relationship thresholds."):
		return false
	check_context["dungeon_probe"].set("village_reputation", 19)
	check_context["dungeon_probe"].call("_interact_villager")
	if not _expect(not bool(check_context["dungeon_probe"].get("blacksmith_upgrade_used")) and int((check_context["dungeon_probe"].get("inventory") as Dictionary).get("iron_plate", 0)) == 2, "The blacksmith must deny its upgrade below the village reputation threshold without consuming materials."):
		return false
	check_context["dungeon_probe"].set("village_reputation", 20)
	check_context["blacksmith"]["relationship"] = 14
	check_context["village_probe"][check_context["blacksmith_id"]] = check_context["blacksmith"]
	check_context["dungeon_probe"].set("villagers", check_context["village_probe"])
	check_context["dungeon_probe"].call("_interact_villager")
	if not _expect(not bool(check_context["dungeon_probe"].get("blacksmith_upgrade_used")) and int((check_context["dungeon_probe"].get("inventory") as Dictionary).get("iron_plate", 0)) == 2, "The blacksmith must also deny the upgrade below the personal relationship threshold."):
		return false
	check_context["blacksmith"]["relationship"] = 20
	check_context["village_probe"][check_context["blacksmith_id"]] = check_context["blacksmith"]
	check_context["dungeon_probe"].set("villagers", check_context["village_probe"])
	check_context["dungeon_probe"].call("_interact_villager")
	if not _expect(bool(check_context["dungeon_probe"].get("blacksmith_upgrade_used")) and int(check_context["dungeon_probe"].get("melee_damage_bonus")) == 1 and int((check_context["dungeon_probe"].get("inventory") as Dictionary).get("iron_plate", 0)) == 0, "The blacksmith should trade two iron plates for one persistent melee damage upgrade."):
		return false
	check_context["scout"] = check_context["village_probe"][check_context["scout_id"]]
	check_context["village_player"].position = check_context["scout"].get("position", Vector2.ZERO)
	check_context["dungeon_probe"].call("_intimidate_nearest_villager")
	check_context["village_probe"] = check_context["dungeon_probe"].get("villagers")
	check_context["scout"] = check_context["village_probe"][check_context["scout_id"]]
	if not _expect(int(check_context["scout"].get("relationship", 0)) == -20 and bool(check_context["scout"].get("hostile", false)) and str(check_context["scout"].get("request_state", "")) == "abandoned" and int(check_context["dungeon_probe"].get("village_reputation")) == 15, "Intimidation should permanently damage the relationship, abandon the request and lower village reputation."):
		return false
	check_context["dungeon_probe"].set("world_clock", 123.25)
	check_context["saved_blacksmith"] = check_context["village_probe"][check_context["blacksmith_id"]]
	check_context["saved_blacksmith"]["position"] = check_context["saved_blacksmith"].get("work_position", Vector2.ZERO)
	check_context["village_probe"][check_context["blacksmith_id"]] = check_context["saved_blacksmith"]
	check_context["dungeon_probe"].set("villagers", check_context["village_probe"])
	check_context["dungeon_probe"].call("_save_game")
	check_context["dungeon_probe"].set("world_seed", 88888)
	check_context["dungeon_probe"].set("world_clock", 0.0)
	check_context["dungeon_probe"].set("village_reputation", -80)
	check_context["dungeon_probe"].set("villagers", {})
	check_context["dungeon_probe"].set("blacksmith_upgrade_used", false)
	check_context["dungeon_probe"].set("melee_damage_bonus", 0)
	check_context["dungeon_probe"].call("_load_game")
	check_context["village_probe"] = check_context["dungeon_probe"].get("villagers")
	check_context["blacksmith"] = check_context["village_probe"][check_context["blacksmith_id"]]
	check_context["scout"] = check_context["village_probe"][check_context["scout_id"]]
	if not _expect(int(check_context["dungeon_probe"].get("world_seed")) == 45123 and is_equal_approx(float(check_context["dungeon_probe"].get("world_clock")), 123.25) and int(check_context["dungeon_probe"].get("village_reputation")) == 15 and str(check_context["blacksmith"].get("request_state", "")) == "complete" and Vector2(check_context["blacksmith"].get("position", Vector2.ZERO)) == Vector2(check_context["blacksmith"].get("work_position", Vector2.ZERO)) and bool(check_context["scout"].get("hostile", false)) and bool(check_context["dungeon_probe"].get("blacksmith_upgrade_used")) and int(check_context["dungeon_probe"].get("melee_damage_bonus")) == 1, "A version-5 save should restore the day clock, village, NPC relationships/requests and blacksmith upgrade."):
		return false
	check_context["version_4_file"] = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(check_context["version_4_file"] != null, "Could not read the version-5 village save for migration testing."):
		return false
	check_context["version_4_payload"] = JSON.parse_string(check_context["version_4_file"].get_as_text())
	check_context["version_4_file"].close()
	if not _expect(check_context["version_4_payload"] is Dictionary, "The version-5 save should remain valid JSON."):
		return false
	check_context["version_4_payload"]["save_version"] = 4
	check_context["version_4_inventory"] = check_context["version_4_payload"].get("inventory", {}).duplicate(true)
	check_context["version_4_inventory"].erase("credits")
	check_context["version_4_payload"]["inventory"] = check_context["version_4_inventory"]
	for village_field in ["village_id", "village_name", "village_center", "village_layout_id", "village_reputation", "world_clock", "villagers", "blacksmith_upgrade_used", "melee_damage_bonus"]:
		check_context["version_4_payload"].erase(village_field)
	check_context["old_village_file"] = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(check_context["old_village_file"] != null, "Could not write the version-4 save fixture."):
		return false
	check_context["old_village_file"].store_string(JSON.stringify(check_context["version_4_payload"]))
	check_context["old_village_file"].close()
	check_context["dungeon_probe"].call("_load_game")
	check_context["village_probe"] = check_context["dungeon_probe"].get("villagers")
	if not _expect(check_context["village_probe"].size() == 4 and int(check_context["dungeon_probe"].get("village_reputation")) == 0 and is_equal_approx(float(check_context["dungeon_probe"].get("world_clock")), 0.0) and int(check_context["dungeon_probe"].get("melee_damage_bonus")) == 0 and not bool(check_context["dungeon_probe"].get("blacksmith_upgrade_used")), "A version-4 save should keep its world and receive a neutral, deterministic village."):
		return false
	check_context["bonus_creature"] = (check_context["dungeon_probe"].get("wild_creatures") as Dictionary).values()[0]
	check_context["bonus_creature"]["position"] = check_context["village_player"].position + Vector2(48.0, 0.0)
	check_context["bonus_creature"]["health"] = 3
	check_context["bonus_creature"]["max_health"] = 3
	check_context["bonus_creature"]["state"] = "roaming"
	check_context["bonus_wildlife"] = check_context["dungeon_probe"].get("wild_creatures")
	check_context["bonus_wildlife"][str(check_context["bonus_creature"].get("id", ""))] = check_context["bonus_creature"]
	check_context["dungeon_probe"].set("wild_creatures", check_context["bonus_wildlife"])
	check_context["village_player"].look_direction = Vector2.RIGHT
	check_context["dungeon_probe"].set("attack_cooldown", 0.0)
	check_context["dungeon_probe"].set("melee_damage_bonus", 1)
	check_context["dungeon_probe"].call("_attack_nearest_wild_creature")
	check_context["bonus_wildlife"] = check_context["dungeon_probe"].get("wild_creatures")
	check_context["bonus_creature"] = check_context["bonus_wildlife"][str(check_context["bonus_creature"].get("id", ""))]
	if not _expect(int(check_context["bonus_creature"].get("health", 0)) == 1, "The blacksmith upgrade should make the player's creature attack deal one additional damage."):
		return false
	if not _verify_city_defense(check_context["dungeon_probe"]):
		return false
	if not _verify_vehicle(check_context["dungeon_probe"]):
		return false
	if not _verify_villager_employment(check_context["dungeon_probe"]):
		return false
	if not _verify_farming(check_context["dungeon_probe"]):
		return false
	if not _verify_farmer_employment(check_context["dungeon_probe"]):
		return false
	if not _verify_local_market(check_context["dungeon_probe"]):
		return false
	if not _verify_oil_industry(check_context["dungeon_probe"]):
		return false
	if not _verify_power_grid(check_context["dungeon_probe"]):
		return false
	if not _verify_fuel_belt_logistics(check_context["dungeon_probe"]):
		return false
	if not _verify_electric_drilling(check_context["dungeon_probe"]):
		return false
	if not _verify_copper_wire_mill(check_context["dungeon_probe"]):
		return false
	if not _verify_wire_output_logistics(check_context["dungeon_probe"]):
		return false
	if not _verify_circuit_assembler(check_context["dungeon_probe"]):
		return false
	if not _verify_circuit_assembler_belt_output(check_context["dungeon_probe"]):
		return false
	if not _verify_nickel_wire_and_circuit(check_context["dungeon_probe"]):
		return false
	if not _verify_storage_depot(check_context["dungeon_probe"]):
		return false
	if not _verify_storage_depot_output(check_context["dungeon_probe"]):
		return false
	if not _verify_storage_depot_output_filter(check_context["dungeon_probe"]):
		return false
	if not _verify_rail_train(check_context["dungeon_probe"]):
		return false
	if not _verify_belt_splitter(check_context["dungeon_probe"]):
		return false
	if not _verify_belt_merger(check_context["dungeon_probe"]):
		return false
	if not _verify_belt_merger_priority(check_context["dungeon_probe"]):
		return false
	if not _verify_belt_splitter_filter(check_context["dungeon_probe"]):
		return false
	if not _verify_fast_belt(check_context["dungeon_probe"]):
		return false
	if not _verify_belt_crossing(check_context["dungeon_probe"]):
		return false
	if not _verify_smelter_steel_alloy(check_context["dungeon_probe"]):
		return false
	if not _verify_smelter_recipe_modes(check_context["dungeon_probe"]):
		return false
	if not _verify_nichrome_alloy(check_context["dungeon_probe"]):
		return false
	if not _verify_bronze_locomotive(check_context["dungeon_probe"]):
		return false
	if not _verify_lava_foundations(check_context["dungeon_probe"]):
		return false
	if not _verify_environmental_heaters(check_context["dungeon_probe"]):
		return false
	if not _verify_orbital_survey(check_context["dungeon_probe"]):
		return false
	if not _verify_silicon_save_migration(check_context["dungeon_probe"]):
		return false
	if not _verify_aluminum_save_migration(check_context["dungeon_probe"]):
		return false
	if not _verify_periodic_catalog(check_context["dungeon_probe"]):
		return false
	if not call("_verify_ship_workshop", check_context["dungeon_probe"]):
		return false
	if not call("_verify_mobile_interface", check_context["dungeon_probe"]):
		return false
	if not call("_verify_ship_routes", check_context["dungeon_probe"]):
		return false
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	(check_context["game"].get("raid_alarm_player") as AudioStreamPlayer).stop()
	(check_context["dungeon_probe"].get("raid_alarm_player") as AudioStreamPlayer).stop()
	check_context["game"].queue_free()
	check_context["dungeon_probe"].queue_free()
	await process_frame
	print("Gameplay check passed: orbital survey launch, full-planet view, modular ship workshop, procedural route map and save migration, frozen and volcanic biomes, environmental heaters, lava foundations, rail route validation, depot freight, fuel, locomotive materials, save migrations, smelter recipes, steel, nichrome and bronze alloys, silicon, aluminum and nickel chains, oil and power networks, fuel-belt logistics, electric drilling, wire milling, mixed-wire circuit assembly, storage depots, filtered splitter, belt merger priorities, crossing belts, fast belts, cave combat, wildlife, creatures, village defense, employment, farming and local market.")


	return true


func _expect(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
		return false
	return true


func _build_line(game: Node, deposit_cell: Vector2i, direction_index: int = 0) -> bool:
	var player: Node2D = game.get_node("Player")
	player.position = Vector2(float(deposit_cell.x) * TILE_SIZE + TILE_SIZE * 0.5, float(deposit_cell.y) * TILE_SIZE + TILE_SIZE * 0.5)
	if int(game.get("inventory").get("belt", 0)) <= 0:
		game.call("_craft_belt")
		if int(game.get("inventory").get("belt", 0)) <= 0:
			return false
	game.set("direction_index", direction_index)
	var direction: Vector2i = (game.get("DIRECTIONS") as Array)[direction_index]
	game.set("selected_building", "drill")
	game.call("_place_building", deposit_cell)
	game.set("selected_building", "belt")
	game.call("_place_building", deposit_cell + direction)
	game.set("selected_building", "smelter")
	game.call("_place_building", deposit_cell + direction * 2)
	var buildings: Dictionary = game.get("buildings")
	return buildings.has(deposit_cell) and buildings.has(deposit_cell + direction) and buildings.has(deposit_cell + direction * 2)


func _wait_for_count(game: Node, item: String, target: int, max_ticks: int) -> bool:
	for _tick in range(max_ticks):
		game.call("_advance_factory", 0.1)
		var inventory: Dictionary = game.get("inventory")
		if int(inventory.get(item, 0)) >= target:
			return true
	return false


func _cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell) * TILE_SIZE + Vector2(TILE_SIZE * 0.5, TILE_SIZE * 0.5)


func _dungeon_layout_is_valid(game: Node) -> bool:
	var entrance: Vector2i = game.get("cave_entrance")
	var center: Vector2i = game.get("dungeon_center")
	var gate: Vector2i = game.get("dungeon_gate_cell")
	var carved: Dictionary = game.get("cave_carved_cells")
	var floors: Dictionary = game.get("dungeon_floor_cells")
	if not carved.has(entrance) or not floors.has(center) or not bool(game.call("_is_cave_wall", gate)):
		return false
	for cell in carved:
		if bool(game.call("_is_cave_wall", cell)):
			return false
	return not bool(game.call("_is_cave_wall", center))
