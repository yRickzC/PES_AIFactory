extends "res://tests/verify_module_02.gd"

func _verify_core_03() -> bool:
	check_context["companion"]["speed"] = 130.0
	check_context["companion"]["bond_xp"] = 0
	check_context["companion"]["ability_unlocked"] = false
	check_context["creature_catalog"][0] = check_context["companion"]
	check_context["dungeon_probe"].set("creature_catalog", check_context["creature_catalog"])
	check_context["wild_prey_id"] = ""
	for creature_id_variant in check_context["probe_wildlife"].keys():
		var creature_id := str(creature_id_variant)
		var creature: Dictionary = check_context["probe_wildlife"][creature_id]
		if ["grazer", "skitter"].has(str(creature.get("template", ""))):
			check_context["wild_prey_id"] = creature_id
			creature["position"] = check_context["probe_player"].position + Vector2(24.0, 0.0)
			creature["target_position"] = creature["position"]
			creature["state"] = "feeding"
			check_context["probe_wildlife"][creature_id] = creature
			break
	for predator_index in range(2):
		var predator_id: Variant = check_context["stalker_ids"][predator_index]
		var predator: Dictionary = check_context["probe_wildlife"][predator_id]
		predator["position"] = check_context["probe_player"].position + Vector2(48.0, 0.0)
		predator["target_position"] = predator["position"]
		predator["health"] = 1
		predator["max_health"] = 1
		predator["speed"] = 30.0
		predator["damage"] = 1
		predator["state"] = "roaming"
		check_context["probe_wildlife"][predator_id] = predator
	check_context["dungeon_probe"].set("wild_creatures", check_context["probe_wildlife"])
	check_context["first_predator"] = check_context["probe_wildlife"][check_context["stalker_ids"][0]]
	check_context["first_predator"]["max_health"] = 7
	check_context["first_predator"]["health"] = 7
	check_context["first_predator"]["position"] = check_context["probe_player"].position + Vector2(48.0, 0.0)
	check_context["first_predator"]["target_position"] = check_context["first_predator"]["position"]
	check_context["first_predator"]["state"] = "roaming"
	check_context["dungeon_probe"].call("_decide_creature_behavior", check_context["stalker_ids"][0], check_context["first_predator"])
	if not _expect(not check_context["wild_prey_id"].is_empty() and str(check_context["first_predator"].get("state", "")) == "hunting" and str(check_context["first_predator"].get("target_id", "")) == check_context["wild_prey_id"], "Predators should detect and target nearby prey (got %s targeting %s; wanted %s)." % [str(check_context["first_predator"].get("state", "")), str(check_context["first_predator"].get("target_id", "")), check_context["wild_prey_id"]]):
		return false
	check_context["probe_player"].position = _cell_center(Vector2i(40, 40))
	check_context["test_prey"] = check_context["probe_wildlife"][check_context["wild_prey_id"]]
	check_context["test_prey"]["position"] = check_context["probe_player"].position + Vector2(16.0, 0.0)
	check_context["test_prey"]["target_position"] = check_context["test_prey"]["position"]
	check_context["test_prey"]["health"] = 1
	check_context["test_prey"]["state"] = "feeding"
	check_context["probe_wildlife"][check_context["wild_prey_id"]] = check_context["test_prey"]
	check_context["first_predator"]["position"] = check_context["probe_player"].position + Vector2(32.0, 0.0)
	check_context["first_predator"]["target_position"] = check_context["test_prey"]["position"]
	check_context["first_predator"]["state"] = "hunting"
	check_context["first_predator"]["target_id"] = check_context["wild_prey_id"]
	check_context["first_predator"]["think_timer"] = 10.0
	check_context["first_predator"]["attack_timer"] = 0.0
	check_context["probe_wildlife"][check_context["stalker_ids"][0]] = check_context["first_predator"]
	check_context["dungeon_probe"].set("wild_creatures", check_context["probe_wildlife"])
	check_context["dungeon_probe"].call("_advance_wildlife", 0.1)
	check_context["probe_wildlife"] = check_context["dungeon_probe"].get("wild_creatures")
	check_context["test_prey"] = check_context["probe_wildlife"][check_context["wild_prey_id"]]
	check_context["attacking_predator"] = check_context["probe_wildlife"][check_context["stalker_ids"][0]]
	if not _expect(int(check_context["test_prey"].get("health", 1)) == 0 and str(check_context["test_prey"].get("state", "")) == "exhausted", "A predator should land an attack on detected prey (prey %d/%s, hunter %s -> %s, distance %.1f)." % [int(check_context["test_prey"].get("health", 1)), str(check_context["test_prey"].get("state", "")), str(check_context["attacking_predator"].get("state", "")), str(check_context["attacking_predator"].get("target_id", "")), Vector2(check_context["attacking_predator"].get("position", Vector2.ZERO)).distance_to(Vector2(check_context["test_prey"].get("position", Vector2.ZERO)))]):
		return false
	check_context["test_prey"]["health"] = int(check_context["test_prey"].get("max_health", 5))
	check_context["test_prey"]["position"] = check_context["probe_player"].position + Vector2(500.0, 0.0)
	check_context["test_prey"]["target_position"] = check_context["test_prey"]["position"]
	check_context["test_prey"]["state"] = "feeding"
	check_context["probe_wildlife"][check_context["wild_prey_id"]] = check_context["test_prey"]
	check_context["first_predator"] = check_context["probe_wildlife"][check_context["stalker_ids"][0]]
	check_context["first_predator"]["health"] = int(check_context["first_predator"].get("max_health", 7))
	check_context["first_predator"]["state"] = "hunting"
	check_context["first_predator"]["target_id"] = check_context["wild_prey_id"]
	check_context["first_predator"]["think_timer"] = 0.0
	check_context["dungeon_probe"].call("_decide_creature_behavior", check_context["stalker_ids"][0], check_context["first_predator"])
	if not _expect(str(check_context["first_predator"].get("state", "")) == "roaming" and not check_context["first_predator"].has("target_id"), "Predators should abandon prey that leaves their local hunting range."):
		return false
	check_context["first_predator"]["position"] = check_context["probe_player"].position + Vector2(48.0, 0.0)
	check_context["first_predator"]["target_position"] = check_context["first_predator"]["position"]
	check_context["first_predator"]["health"] = 1
	check_context["first_predator"]["max_health"] = 1
	check_context["first_predator"]["state"] = "roaming"
	check_context["probe_wildlife"][check_context["stalker_ids"][0]] = check_context["first_predator"]
	check_context["dungeon_probe"].call("_start_creature_battle")
	if not _expect(bool((check_context["dungeon_probe"].get("creature_battle") as Dictionary).get("active", false)), "A nearby predator should accept the companion battle command."):
		return false
	for _tick in range(120):
		if not bool((check_context["dungeon_probe"].get("creature_battle") as Dictionary).get("active", false)):
			break
		check_context["dungeon_probe"].call("_advance_creature_battle", 0.1)
	check_context["creature_catalog"] = check_context["dungeon_probe"].get("creature_catalog")
	check_context["companion"] = check_context["creature_catalog"][0]
	if not _expect(not bool((check_context["dungeon_probe"].get("creature_battle") as Dictionary).get("active", false)) and int(check_context["companion"].get("bond_xp", 0)) == 1 and not bool(check_context["companion"].get("ability_unlocked", false)), "A companion should win an autonomous battle and earn bond progress."):
		return false
	check_context["second_predator"] = check_context["probe_wildlife"][check_context["stalker_ids"][1]]
	check_context["second_predator"]["position"] = check_context["probe_player"].position + Vector2(48.0, 0.0)
	check_context["second_predator"]["target_position"] = check_context["second_predator"]["position"]
	check_context["second_predator"]["health"] = 1
	check_context["second_predator"]["max_health"] = 1
	check_context["second_predator"]["speed"] = 30.0
	check_context["second_predator"]["damage"] = 1
	check_context["second_predator"]["state"] = "roaming"
	check_context["probe_wildlife"][check_context["stalker_ids"][1]] = check_context["second_predator"]
	check_context["dungeon_probe"].call("_start_creature_battle")
	for _tick in range(120):
		if not bool((check_context["dungeon_probe"].get("creature_battle") as Dictionary).get("active", false)):
			break
		check_context["dungeon_probe"].call("_advance_creature_battle", 0.1)
	check_context["creature_catalog"] = check_context["dungeon_probe"].get("creature_catalog")
	check_context["companion"] = check_context["creature_catalog"][0]
	if not _expect(int(check_context["companion"].get("bond_xp", 0)) == 2 and bool(check_context["companion"].get("ability_unlocked", false)) and int(check_context["dungeon_probe"].call("_creature_level", check_context["companion"])) == 2, "Two battle wins should unlock the species skill at level 2."):
		return false
	check_context["companion"]["health"] = 1
	check_context["companion"]["recovery_timer"] = 0.0
	check_context["creature_catalog"][0] = check_context["companion"]
	check_context["dungeon_probe"].set("creature_catalog", check_context["creature_catalog"])
	check_context["dungeon_probe"].call("_advance_wildlife", 3.0)
	check_context["creature_catalog"] = check_context["dungeon_probe"].get("creature_catalog")
	check_context["companion"] = check_context["creature_catalog"][0]
	if not _expect(int(check_context["companion"].get("health", 0)) == 2, "An injured companion should recover gradually outside battles."):
		return false
	check_context["companion"]["health"] = int(check_context["companion"].get("max_health", 9))
	check_context["companion"]["recovery_timer"] = 0.0
	check_context["creature_catalog"][0] = check_context["companion"]
	check_context["dungeon_probe"].set("creature_catalog", check_context["creature_catalog"])
	check_context["roaming_predator"] = check_context["probe_wildlife"][check_context["stalker_ids"][0]]
	check_context["max_health_before_evolution"] = int(check_context["companion"].get("max_health", 1))
	check_context["companion"]["bond_xp"] = 3
	check_context["companion"]["health"] = check_context["max_health_before_evolution"]
	check_context["companion"]["evolution_stage"] = 0
	check_context["creature_catalog"][0] = check_context["companion"]
	check_context["dungeon_probe"].set("creature_catalog", check_context["creature_catalog"])
	check_context["roaming_predator"]["health"] = 1
	check_context["roaming_predator"]["state"] = "roaming"
	check_context["roaming_predator"]["recovery_timer"] = 0.0
	check_context["roaming_predator"]["position"] = check_context["probe_player"].position + Vector2(48.0, 0.0)
	check_context["probe_wildlife"][check_context["stalker_ids"][0]] = check_context["roaming_predator"]
	check_context["dungeon_probe"].call("_start_creature_battle")
	for _tick in range(120):
		if not bool((check_context["dungeon_probe"].get("creature_battle") as Dictionary).get("active", false)):
			break
		check_context["dungeon_probe"].call("_advance_creature_battle", 0.1)
	check_context["creature_catalog"] = check_context["dungeon_probe"].get("creature_catalog")
	check_context["companion"] = check_context["creature_catalog"][0]
	if not _expect(not bool((check_context["dungeon_probe"].get("creature_battle") as Dictionary).get("active", false)) and int(check_context["companion"].get("bond_xp", 0)) == 4 and int(check_context["dungeon_probe"].call("_creature_level", check_context["companion"])) == 3 and int(check_context["companion"].get("evolution_stage", 0)) == 1 and int(check_context["companion"].get("max_health", 0)) == check_context["max_health_before_evolution"] + 2, "The fourth win should evolve the companion once and add two maximum health."):
		return false
	check_context["probe_wildlife"] = check_context["dungeon_probe"].get("wild_creatures")
	check_context["roaming_predator"] = check_context["probe_wildlife"][check_context["stalker_ids"][0]]
	check_context["roaming_predator"]["health"] = int(check_context["roaming_predator"].get("max_health", 6))
	check_context["roaming_predator"]["state"] = "roaming"
	check_context["roaming_predator"]["recovery_timer"] = 0.0
	check_context["roaming_predator"]["position"] = check_context["probe_player"].position + Vector2(48.0, 0.0)
	check_context["probe_wildlife"][check_context["stalker_ids"][0]] = check_context["roaming_predator"]
	check_context["dungeon_probe"].set("wild_creatures", check_context["probe_wildlife"])
	check_context["dungeon_probe"].call("_start_creature_battle")
	check_context["dungeon_probe"].call("_advance_creature_battle", 0.1)
	if not _expect(bool((check_context["dungeon_probe"].get("creature_battle") as Dictionary).get("active", false)), "The test should reach an in-progress creature encounter before saving."):
		return false
	check_context["probe_inventory"] = check_context["dungeon_probe"].get("inventory")
	check_context["probe_inventory"]["bond_tonic"] = 3
	check_context["tonic_battle"] = check_context["dungeon_probe"].get("creature_battle")
	check_context["evolution_max_health"] = int(check_context["companion"].get("max_health", 1))
	check_context["tonic_battle"]["companion_hp"] = check_context["evolution_max_health"]
	check_context["tonic_battle"]["wild_hp"] = 10
	check_context["dungeon_probe"].set("creature_battle", check_context["tonic_battle"])
	check_context["dungeon_probe"].call("_use_bond_tonic")
	if not _expect(int(check_context["probe_inventory"].get("bond_tonic", 0)) == 3 and int((check_context["dungeon_probe"].get("creature_battle") as Dictionary).get("tonic_cooldown", 0)) == 0, "A tonic should not be spent when the companion already has full health."):
		return false
	check_context["tonic_battle"] = check_context["dungeon_probe"].get("creature_battle")
	check_context["tonic_battle"]["companion_hp"] = check_context["evolution_max_health"] - 3
	check_context["dungeon_probe"].set("creature_battle", check_context["tonic_battle"])
	check_context["dungeon_probe"].call("_use_bond_tonic")
	check_context["tonic_battle"] = check_context["dungeon_probe"].get("creature_battle")
	if not _expect(int(check_context["tonic_battle"].get("companion_hp", 0)) == check_context["evolution_max_health"] - 1 and int(check_context["tonic_battle"].get("tonic_cooldown", 0)) == 4 and int(check_context["probe_inventory"].get("bond_tonic", 0)) == 2, "A tonic should restore two HP, consume one item and start its cooldown."):
		return false
	check_context["dungeon_probe"].call("_use_bond_tonic")
	if not _expect(int(check_context["probe_inventory"].get("bond_tonic", 0)) == 2, "A tonic used during cooldown should leave the remaining items untouched."):
		return false
	check_context["tonic_battle"] = check_context["dungeon_probe"].get("creature_battle")
	check_context["tonic_battle"]["companion_position"] = Vector2.ZERO
	check_context["tonic_battle"]["wild_position"] = Vector2(1000.0, 0.0)
	check_context["tonic_battle"]["wild_hp"] = 20
	check_context["dungeon_probe"].set("creature_battle", check_context["tonic_battle"])
	check_context["battle_elapsed_before_tonic_wait"] = float(check_context["tonic_battle"].get("elapsed", 0.0))
	check_context["dungeon_probe"].call("_advance_creature_battle", 4.0)
	check_context["tonic_battle"] = check_context["dungeon_probe"].get("creature_battle")
	if not _expect(bool(check_context["tonic_battle"].get("active", false)) and is_equal_approx(float(check_context["tonic_battle"].get("tonic_cooldown", 1.0)), 0.0) and float(check_context["tonic_battle"].get("elapsed", 0.0)) > check_context["battle_elapsed_before_tonic_wait"], "The fight should keep advancing while the tonic cooldown runs."):
		return false
	check_context["tonic_battle"]["companion_hp"] = check_context["evolution_max_health"] - 1
	check_context["dungeon_probe"].set("creature_battle", check_context["tonic_battle"])
	check_context["dungeon_probe"].call("_use_bond_tonic")
	check_context["tonic_battle"] = check_context["dungeon_probe"].get("creature_battle")
	if not _expect(int(check_context["tonic_battle"].get("companion_hp", 0)) == check_context["evolution_max_health"] and int(check_context["tonic_battle"].get("tonic_cooldown", 0)) == 4 and int(check_context["probe_inventory"].get("bond_tonic", 0)) == 1, "A tonic should cap its healing at the companion's maximum HP."):
		return false
	check_context["battle_elapsed_before_tonic_wait"] = float(check_context["tonic_battle"].get("elapsed", 0.0))
	check_context["dungeon_probe"].call("_advance_creature_battle", 0.5)
	check_context["tonic_battle"] = check_context["dungeon_probe"].get("creature_battle")
	if not _expect(bool(check_context["tonic_battle"].get("active", false)) and is_equal_approx(float(check_context["tonic_battle"].get("tonic_cooldown", 0.0)), 3.5) and float(check_context["tonic_battle"].get("elapsed", 0.0)) > check_context["battle_elapsed_before_tonic_wait"], "The battle and tonic timer should continue advancing after recovery."):
		return false
	check_context["expected_battle"] = (check_context["dungeon_probe"].get("creature_battle") as Dictionary).duplicate(true)
	check_context["expected_companion_position"] = check_context["expected_battle"].get("companion_position", Vector2.ZERO)
	check_context["expected_wild_position"] = check_context["expected_battle"].get("wild_position", Vector2.ZERO)
	check_context["expected_companion_hp"] = int(check_context["expected_battle"].get("companion_hp", 0))
	check_context["expected_wild_hp"] = int(check_context["expected_battle"].get("wild_hp", 0))
	check_context["dungeon_probe"].call("_craft_bio_capsule")
	check_context["saved_wild_ids"] = (check_context["dungeon_probe"].get("wild_creatures") as Dictionary).keys()
	check_context["saved_wild_ids"].sort()
	check_context["expected_wild_states"] = {}
	for saved_id_variant in check_context["saved_wild_ids"]:
		var saved_id := str(saved_id_variant)
		var saved_creature: Dictionary = check_context["probe_wildlife"][saved_id]
		check_context["expected_wild_states"][saved_id] = {
			"position": saved_creature.get("position", Vector2.ZERO),
			"target_position": saved_creature.get("target_position", Vector2.ZERO),
			"state": str(saved_creature.get("state", "")),
			"health": int(saved_creature.get("health", 0)),
		}
	check_context["dungeon_probe"].call("_save_game")
	check_context["dungeon_probe"].set("world_seed", 99999)
	check_context["dungeon_probe"].call("_load_game")
	check_context["probe_wildlife"] = check_context["dungeon_probe"].get("wild_creatures")
	check_context["creature_catalog"] = check_context["dungeon_probe"].get("creature_catalog")
	check_context["restored_wild_ids"] = check_context["probe_wildlife"].keys()
	check_context["restored_wild_ids"].sort()
	check_context["restored_inventory"] = check_context["dungeon_probe"].get("inventory")
	check_context["restored_battle"] = check_context["dungeon_probe"].get("creature_battle")
	check_context["restored_companion"] = check_context["creature_catalog"][0] if not check_context["creature_catalog"].is_empty() else {}
	if not _expect(int(check_context["dungeon_probe"].get("world_seed")) == 12347 and check_context["creature_catalog"].size() == 1 and str(check_context["restored_companion"].get("id", "")) == check_context["selected_companion"] and int(check_context["restored_companion"].get("bond_xp", 0)) == 4 and int(check_context["restored_companion"].get("evolution_stage", 0)) == 1 and bool(check_context["restored_companion"].get("bond_charm_equipped", false)) and bool(check_context["restored_companion"].get("ability_unlocked", false)) and check_context["restored_wild_ids"] == check_context["saved_wild_ids"], "A v26 save should retain creature identity, level progress, evolution, equipment and unique wildlife IDs."):
		return false
	check_context["dynamic_wildlife_restored"] = true
	for saved_id_variant in check_context["saved_wild_ids"]:
		var saved_id := str(saved_id_variant)
		var expected_state: Dictionary = check_context["expected_wild_states"][saved_id]
		var restored_creature: Dictionary = check_context["probe_wildlife"][saved_id]
		if restored_creature.get("position", Vector2.ZERO) != expected_state["position"] or restored_creature.get("target_position", Vector2.ZERO) != expected_state["target_position"] or str(restored_creature.get("state", "")) != str(expected_state["state"]) or int(restored_creature.get("health", 0)) != int(expected_state["health"]):
			check_context["dynamic_wildlife_restored"] = false
			break
	if not _expect(check_context["dynamic_wildlife_restored"], "A 0.4 save should retain wildlife movement state, health and positions."):
		return false
	if not _expect(bool(check_context["restored_battle"].get("active", false)) and int(check_context["restored_inventory"].get("bio_capsule", 0)) == 1 and int(check_context["restored_inventory"].get("bond_tonic", 0)) == 1 and check_context["restored_battle"].get("companion_position", Vector2.ZERO) == check_context["expected_companion_position"] and check_context["restored_battle"].get("wild_position", Vector2.ZERO) == check_context["expected_wild_position"] and int(check_context["restored_battle"].get("companion_hp", 0)) == check_context["expected_companion_hp"] and int(check_context["restored_battle"].get("wild_hp", 0)) == check_context["expected_wild_hp"] and is_equal_approx(float(check_context["restored_battle"].get("tonic_cooldown", 0.0)), 3.5), "A v26 save should restore the active battle, tonic inventory and cooldown."):
		return false
	check_context["current_save_file"] = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(check_context["current_save_file"] != null, "Could not read the current v26 save for the migration check."):
		return false
	check_context["legacy_v7"] = JSON.parse_string(check_context["current_save_file"].get_as_text())
	check_context["current_save_file"].close()
	if not _expect(check_context["legacy_v7"] is Dictionary and int(check_context["legacy_v7"].get("save_version", 0)) == CURRENT_SAVE_VERSION, "The current save should use the latest schema version."):
		return false
	check_context["legacy_v7"]["save_version"] = 7
	check_context["legacy_inventory"] = check_context["legacy_v7"].get("inventory", {}).duplicate(true)
	check_context["legacy_inventory"].erase("credits")
	check_context["legacy_inventory"].erase("bond_charm")
	check_context["legacy_inventory"].erase("bond_tonic")
	check_context["legacy_v7"]["inventory"] = check_context["legacy_inventory"]
	check_context["legacy_catalog"] = check_context["legacy_v7"].get("creature_catalog", [])
	for legacy_companion_variant in check_context["legacy_catalog"]:
		if legacy_companion_variant is Dictionary:
			legacy_companion_variant["bond_xp"] = CREATURE_BOND_SKILL_THRESHOLD
			legacy_companion_variant.erase("evolution_stage")
			legacy_companion_variant.erase("bond_charm_equipped")
	check_context["legacy_v7"]["creature_catalog"] = check_context["legacy_catalog"]
	check_context["legacy_battle"] = check_context["legacy_v7"].get("creature_battle", {}).duplicate(true)
	check_context["legacy_battle"].erase("tonic_cooldown")
	check_context["legacy_v7"]["creature_battle"] = check_context["legacy_battle"]
	check_context["legacy_v7_file"] = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(check_context["legacy_v7_file"] != null, "Could not write the version-7 creature migration fixture."):
		return false
	check_context["legacy_v7_file"].store_string(JSON.stringify(check_context["legacy_v7"]))
	check_context["legacy_v7_file"].close()
	check_context["dungeon_probe"].call("_load_game")
	check_context["creature_catalog"] = check_context["dungeon_probe"].get("creature_catalog")
	check_context["probe_inventory"] = check_context["dungeon_probe"].get("inventory")
	check_context["restored_battle"] = check_context["dungeon_probe"].get("creature_battle")
	check_context["migrated_v7_companion"] = check_context["creature_catalog"][0] if not check_context["creature_catalog"].is_empty() else {}
	if not _expect(bool(check_context["restored_battle"].get("active", false)) and int(check_context["restored_battle"].get("tonic_cooldown", 0)) == 0 and int(check_context["probe_inventory"].get("bond_charm", -1)) == 0 and int(check_context["probe_inventory"].get("bond_tonic", -1)) == 0 and int(check_context["migrated_v7_companion"].get("bond_xp", 0)) == 2 and bool(check_context["migrated_v7_companion"].get("ability_unlocked", false)) and int(check_context["migrated_v7_companion"].get("evolution_stage", -1)) == 0 and not bool(check_context["migrated_v7_companion"].get("bond_charm_equipped", true)), "A v7 save should preserve its active battle and default new items, gear and cooldown safely."):
		return false
	check_context["legacy_base_stats"] = check_context["dungeon_probe"].call("_creature_template_stats", "grazer", 17)
	check_context["legacy_companion"] = {"id": "legacy-evolved", "template": "grazer", "species_seed": 17, "bond_xp": 4, "health": int(check_context["legacy_base_stats"]["max_health"]), "max_health": int(check_context["legacy_base_stats"]["max_health"])}
	check_context["evolved_legacy_companion"] = check_context["dungeon_probe"].call("_deserialize_companion", check_context["legacy_companion"])
	check_context["reloaded_evolved_companion"] = check_context["dungeon_probe"].call("_deserialize_companion", check_context["dungeon_probe"].call("_serialize_companion", check_context["evolved_legacy_companion"]))
	if not _expect(int(check_context["evolved_legacy_companion"].get("evolution_stage", 0)) == 1 and int(check_context["evolved_legacy_companion"].get("max_health", 0)) == int(check_context["legacy_base_stats"]["max_health"]) + 2 and int(check_context["reloaded_evolved_companion"].get("max_health", 0)) == int(check_context["evolved_legacy_companion"].get("max_health", 0)) and int(check_context["reloaded_evolved_companion"].get("evolution_stage", 0)) == 1, "Migrating an old level-3 companion should grant its evolution only once."):
		return false
	check_context["version_3_file"] = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(check_context["version_3_file"] != null, "Could not read the 0.4 save fixture for version-3 migration."):
		return false
	check_context["version_3_payload"] = JSON.parse_string(check_context["version_3_file"].get_as_text())
	check_context["version_3_file"].close()
	if not _expect(check_context["version_3_payload"] is Dictionary, "The 0.4 save fixture should remain valid JSON."):
		return false
	check_context["version_3_payload"]["save_version"] = 3
	check_context["version_3_payload"].erase("wild_creatures")
	check_context["version_3_payload"].erase("creature_catalog")
	check_context["version_3_payload"].erase("selected_companion_id")
	check_context["version_3_payload"].erase("creature_battle")
	check_context["version_3_inventory"] = check_context["version_3_payload"].get("inventory", {})
	check_context["version_3_inventory"].erase("credits")
	check_context["version_3_inventory"].erase("bio_capsule")
	check_context["version_3_payload"]["inventory"] = check_context["version_3_inventory"]
	check_context["version_3_save"] = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(check_context["version_3_save"] != null, "Could not create a version-3 wildlife migration fixture."):
		return false
	check_context["version_3_save"].store_string(JSON.stringify(check_context["version_3_payload"]))
	check_context["version_3_save"].close()
	check_context["dungeon_probe"].call("_load_game")
	check_context["migrated_catalog"] = check_context["dungeon_probe"].get("creature_catalog")
	check_context["migrated_wildlife"] = check_context["dungeon_probe"].get("wild_creatures")
	return true
