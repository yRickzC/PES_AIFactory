extends "res://tests/verify_module_01.gd"

func _verify_core_02() -> bool:
	check_context["player"] = check_context["game"].get_node("Player")
	check_context["boss_position"] = check_context["game"].get("boss_position")
	check_context["player"].position = check_context["boss_position"] + Vector2(-130.0, 0.0)
	check_context["player"].look_direction = Vector2.RIGHT
	check_context["boss_hp_before"] = int(check_context["game"].get("boss_hp"))
	check_context["game"].set("attack_cooldown", 0.0)
	check_context["game"].call("_player_attack")
	if not _expect(int(check_context["game"].get("boss_hp")) == check_context["boss_hp_before"], "A blade attack should not hit a boss outside its reach."):
		return false
	check_context["mouse_attack_event"] = InputEventMouseButton.new()
	check_context["mouse_attack_event"].button_index = MOUSE_BUTTON_LEFT
	check_context["mouse_attack_event"].pressed = true
	check_context["game"].call("_input", check_context["mouse_attack_event"])
	if not _expect(int(check_context["game"].get("boss_hp")) == check_context["boss_hp_before"], "A cave mouse click should be routed to combat even when a factory item is selected."):
		return false
	check_context["player"].position = check_context["boss_position"] + Vector2(-50.0, 0.0)
	check_context["player"].look_direction = Vector2.LEFT
	check_context["game"].set("attack_cooldown", 0.0)
	check_context["game"].call("_player_attack")
	if not _expect(int(check_context["game"].get("boss_hp")) == check_context["boss_hp_before"], "A blade attack should respect its facing direction."):
		return false
	check_context["player"].look_direction = Vector2.RIGHT
	check_context["game"].set("attack_cooldown", 0.0)
	check_context["attack_event"] = InputEventKey.new()
	check_context["attack_event"].keycode = KEY_SPACE
	check_context["attack_event"].pressed = true
	check_context["game"].call("_input", check_context["attack_event"])
	if not _expect(int(check_context["game"].get("boss_hp")) == check_context["boss_hp_before"] - 1, "A close, forward blade attack should damage the boss."):
		return false
	check_context["game"].call("_player_attack")
	if not _expect(int(check_context["game"].get("boss_hp")) == check_context["boss_hp_before"] - 1, "The basic attack should respect its cooldown."):
		return false
	var combat_inventory: Dictionary = check_context["game"].get("inventory")
	combat_inventory["stone_sword"] = 1
	check_context["game"].set("inventory", combat_inventory)
	check_context["game"].set("inventory_layout", [{"item_id": "stone_sword", "count": 1}])
	check_context["game"].set("selected_hotbar_index", 0)
	check_context["game"].set("weapon_skill_cooldown", 0.0)
	check_context["skill_event"] = InputEventKey.new()
	check_context["skill_event"].keycode = KEY_X
	check_context["skill_event"].pressed = true
	check_context["game"].call("_input", check_context["skill_event"])
	if not _expect(int(check_context["game"].get("boss_hp")) == check_context["boss_hp_before"] - 3, "The weapon skill should deal its stronger attack damage."):
		return false
	combat_inventory = check_context["game"].get("inventory")
	combat_inventory["stone_sword"] = 0
	check_context["game"].set("inventory", combat_inventory)
	check_context["game"].set("inventory_layout", [])

	check_context["game"].set("boss_pattern_index", 0)
	check_context["game"].set("boss_state", "idle")
	check_context["game"].set("boss_state_timer", 0.0)
	check_context["player"].position = (check_context["game"].get("boss_position") as Vector2) + Vector2(-64.0, 0.0)
	check_context["player"].look_direction = Vector2.RIGHT
	check_context["hp_before_dodge"] = int(check_context["game"].get("player_hp"))
	check_context["game"].call("_advance_boss", 0.01)
	if not _expect(str(check_context["game"].get("boss_state")) == "telegraph" and str(check_context["game"].get("boss_attack_kind")) == "charge", "The guardian should telegraph its first charge."):
		return false
	check_context["dodge_event"] = InputEventKey.new()
	check_context["dodge_event"].keycode = KEY_SHIFT
	check_context["dodge_event"].pressed = true
	check_context["game"].call("_input", check_context["dodge_event"])
	check_context["dodge_started"] = check_context["player"].is_dodging()
	check_context["game"].call("_input", check_context["dodge_event"])
	if not _expect(check_context["dodge_started"] and check_context["player"].is_dodging() and check_context["player"].dodge_cooldown > 0.0, "A dodge should activate once and then respect its cooldown."):
		return false
	check_context["game"].set("boss_state_timer", 0.9)
	check_context["game"].call("_advance_boss", 0.01)
	check_context["game"].call("_advance_boss", 0.2)
	if not _expect(str(check_context["game"].get("boss_state")) == "recover" and int(check_context["game"].get("player_hp")) == check_context["hp_before_dodge"], "A timed dodge should avoid the telegraphed charge."):
		return false

	check_context["player"].dodge_remaining = 0.0
	check_context["player"].dodge_cooldown = 0.0
	check_context["game"].set("player_hurt_timer", 0.0)
	check_context["game"].set("boss_state", "recover")
	check_context["game"].set("boss_state_timer", 1.0)
	check_context["game"].call("_advance_boss", 0.01)
	check_context["game"].call("_advance_boss", 0.01)
	if not _expect(str(check_context["game"].get("boss_state")) == "telegraph" and str(check_context["game"].get("boss_attack_kind")) == "slam", "The guardian should alternate to its area attack."):
		return false
	check_context["game"].set("boss_state_timer", 0.9)
	check_context["game"].call("_advance_boss", 0.01)
	check_context["game"].call("_advance_boss", 0.2)
	if not _expect(int(check_context["game"].get("player_hp")) == check_context["hp_before_dodge"] - 1, "Standing in the area attack should deal damage."):
		return false
	check_context["boss_hp_before_respawn"] = int(check_context["game"].get("boss_hp"))
	check_context["game"].set("player_hp", 1)
	check_context["game"].set("player_hurt_timer", 0.0)
	check_context["game"].call("_damage_player", 1)
	if not _expect(int(check_context["game"].get("player_hp")) == 6 and check_context["player"].position == _cell_center(check_context["cave_entrance"]) and int(check_context["game"].get("boss_hp")) == check_context["boss_hp_before_respawn"], "A knockout should return the player to the cave entrance without losing boss progress."):
		return false

	check_context["boss_position"] = check_context["game"].get("boss_position")
	check_context["player"].position = check_context["boss_position"] + Vector2(64.0, 0.0)
	check_context["player"].look_direction = Vector2.LEFT
	check_context["player"].dodge_remaining = 0.0
	check_context["player"].dodge_cooldown = 0.0
	check_context["game"].set("boss_pattern_index", 0)
	check_context["game"].set("boss_state", "recover")
	check_context["game"].set("boss_state_timer", 1.0)
	check_context["game"].call("_advance_boss", 0.01)
	check_context["game"].call("_advance_boss", 0.01)
	if not _expect(check_context["player"].try_dodge(), "The first adaptive-combat dodge should be available."):
		return false
	check_context["game"].set("boss_state_timer", 0.9)
	check_context["game"].call("_advance_boss", 0.01)
	check_context["game"].call("_advance_boss", 0.2)
	check_context["player"].dodge_remaining = 0.0
	check_context["player"].dodge_cooldown = 0.0
	check_context["game"].set("boss_state", "recover")
	check_context["game"].set("boss_state_timer", 1.0)
	check_context["game"].call("_advance_boss", 0.01)
	check_context["game"].call("_advance_boss", 0.01)
	if not _expect(str(check_context["game"].get("boss_attack_kind")) == "slam" and check_context["player"].try_dodge(), "The second pattern should be a dodgeable area attack."):
		return false
	check_context["game"].set("boss_state_timer", 0.9)
	check_context["game"].call("_advance_boss", 0.01)
	check_context["game"].call("_advance_boss", 0.2)
	if not _expect(int(check_context["game"].get("successful_player_dodges")) == 2, "Two successful dodges should be recorded as a player habit (count=%d, state=%s, dodging=%s, distance=%.1f)." % [int(check_context["game"].get("successful_player_dodges")), str(check_context["game"].get("boss_state")), check_context["player"].is_dodging(), check_context["player"].global_position.distance_to(check_context["game"].get("boss_position"))]):
		return false
	check_context["player"].dodge_remaining = 0.0
	check_context["player"].dodge_cooldown = 0.0
	check_context["game"].set("boss_state", "recover")
	check_context["game"].set("boss_state_timer", 1.0)
	check_context["game"].call("_advance_boss", 0.01)
	check_context["game"].call("_advance_boss", 0.01)
	if not _expect(float(check_context["game"].get("boss_telegraph_duration")) < 0.7 and str(check_context["game"].get("status_message")).contains("esquivas"), "After repeated dodges, the guardian should shorten one warning and explain why."):
		return false
	check_context["game"].set("boss_state_timer", 0.57)
	check_context["game"].call("_advance_boss", 0.01)
	if not _expect(str(check_context["game"].get("boss_state")) == "slam", "After reading repeated dodges, the guardian should use its warned area attack."):
		return false

	check_context["player"].position = (check_context["game"].get("boss_position") as Vector2) + Vector2(40.0, 0.0)
	check_context["player"].look_direction = Vector2.LEFT
	check_context["game"].set("attack_cooldown", 0.0)
	check_context["game"].call("_player_attack")
	if not _expect(int(check_context["game"].get("boss_hp")) == 4, "The boss should enter its faster second phase at half health."):
		return false
	check_context["game"].set("boss_state", "idle")
	check_context["game"].set("boss_state_timer", 0.0)
	check_context["game"].set("boss_pattern_index", 0)
	check_context["game"].call("_advance_boss", 0.01)
	check_context["game"].set("boss_state_timer", 0.5)
	check_context["game"].call("_advance_boss", 0.06)
	if not _expect(str(check_context["game"].get("boss_state")) == "charge", "The second phase should shorten its telegraph."):
		return false
	for _hit in range(8):
		if int(check_context["game"].get("boss_hp")) <= 0:
			break
		check_context["boss_position"] = check_context["game"].get("boss_position")
		check_context["player"].position = check_context["boss_position"] + Vector2(40.0, 0.0)
		check_context["player"].look_direction = Vector2.LEFT
		check_context["game"].set("attack_cooldown", 0.0)
		check_context["game"].call("_player_attack")
	check_context["reward_cell"] = check_context["game"].get("dungeon_reward_cell")
	if not _expect(bool(check_context["game"].get("boss_defeated")) and int(check_context["game"].get("weapon_skill_level")) == 2 and bool(check_context["game"].call("is_walkable", check_context["gate_world_position"])) and bool(check_context["game"].call("is_walkable", _cell_center(check_context["reward_cell"]))), "Defeating the guardian should improve the weapon and open the exit path."):
		return false
	check_context["game"].call("_damage_boss", 4)
	if not _expect(int(check_context["game"].get("boss_hp")) == 0 and int(check_context["game"].get("weapon_skill_level")) == 2, "The one-time guardian reward should not be granted twice."):
		return false

	check_context["game"].set("player_hp", 4)
	check_context["game"].call("_save_game")
	check_context["defeated_dungeon_id"] = str(check_context["game"].get("dungeon_id"))
	check_context["game"].set("player_hp", 1)
	check_context["game"].set("boss_hp", BOSS_MAX_HP)
	check_context["game"].set("boss_defeated", false)
	check_context["game"].set("weapon_skill_level", 1)
	check_context["game"].call("_load_game")
	if not _expect(int(check_context["game"].get("player_hp")) == 4 and int(check_context["game"].get("boss_hp")) == 0 and bool(check_context["game"].get("boss_defeated")) and int(check_context["game"].get("weapon_skill_level")) == 2 and str(check_context["game"].get("dungeon_id")) == check_context["defeated_dungeon_id"], "A 0.3 save should preserve player health, boss victory and the weapon upgrade."):
		return false
	if not _expect(bool(check_context["game"].call("is_walkable", check_context["gate_world_position"])), "A defeated guardian should not relock its gate after loading."):
		return false

	check_context["version_2_payload"] = {
		"save_version": 2,
		"seed": 22222,
		"layer": "surface",
		"player": [float(check_context["copper_cell"].x) * TILE_SIZE + TILE_SIZE * 0.5, float(check_context["copper_cell"].y) * TILE_SIZE + TILE_SIZE * 0.5],
		"inventory": {"wood": 12, "stone": 13, "copper_ore": 4, "carbon_ore": 5, "iron_ore": 6, "copper_plate": 7, "iron_plate": 8, "copper_wire": 9, "circuit": 2},
		"resources": [{"x": check_context["copper_cell"].x, "y": check_context["copper_cell"].y, "kind": "copper_ore", "remaining": 19, "deposit_id": "version-2-copper"}],
		"buildings": [
			{"x": check_context["copper_cell"].x, "y": check_context["copper_cell"].y, "kind": "drill", "direction": 0, "cargo": "", "ore_buffer": {}, "timer": 0.0},
			{"x": check_context["copper_cell"].x + 2, "y": check_context["copper_cell"].y, "kind": "smelter", "direction": 0, "cargo": "", "ore_buffer": {"iron_ore": 2}, "timer": 0.5},
		],
	}
	check_context["version_2_file"] = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(check_context["version_2_file"] != null, "Could not create the 0.2 migration fixture."):
		return false
	check_context["version_2_file"].store_string(JSON.stringify(check_context["version_2_payload"]))
	check_context["version_2_file"].close()
	check_context["game"].call("_load_game")
	check_context["inventory"] = check_context["game"].get("inventory")
	check_context["resources"] = check_context["game"].get("resources")
	check_context["buildings"] = check_context["game"].get("buildings")
	check_context["migrated_version_2_smelter"] = check_context["buildings"][Vector2i(check_context["copper_cell"].x + 2, check_context["copper_cell"].y)]
	if not _expect(int(check_context["game"].get("world_seed")) == 22222 and int(check_context["inventory"].get("circuit", 0)) == 2 and int(check_context["resources"][check_context["copper_cell"]].get("remaining", 0)) == 19 and int(check_context["migrated_version_2_smelter"].get("ore_buffer", {}).get("iron_ore", 0)) == 2, "Loading a 0.2 save should retain inventory, resources, buildings and smelter queue."):
		return false
	if not _expect(int(check_context["game"].get("player_hp")) == 6 and int(check_context["game"].get("boss_hp")) == BOSS_MAX_HP and not bool(check_context["game"].get("boss_defeated")) and int(check_context["game"].get("weapon_skill_level")) == 1, "A 0.2 save should begin the new cave encounter with safe defaults."):
		return false

	check_context["legacy_payload"] = {
		"seed": 12345,
		"layer": "surface",
		"player": [float(check_context["copper_cell"].x) * TILE_SIZE + TILE_SIZE * 0.5, float(check_context["copper_cell"].y) * TILE_SIZE + TILE_SIZE * 0.5],
		"inventory": {"wood": 5, "stone": 7, "copper_ore": 0, "copper_plate": 6},
		"resources": [{"x": check_context["copper_cell"].x, "y": check_context["copper_cell"].y, "kind": "copper_ore", "remaining": 23, "deposit_id": "legacy-copper"}],
		"buildings": [
			{"x": check_context["copper_cell"].x, "y": check_context["copper_cell"].y, "kind": "drill", "direction": 0, "cargo": "", "ore_buffer": 0, "timer": 0.0},
			{"x": check_context["copper_cell"].x + 1, "y": check_context["copper_cell"].y, "kind": "belt", "direction": 0, "cargo": "copper_ore", "ore_buffer": 0, "timer": 0.0},
			{"x": check_context["copper_cell"].x + 2, "y": check_context["copper_cell"].y, "kind": "smelter", "direction": 0, "cargo": "", "ore_buffer": 2, "timer": 0.0},
		],
	}
	check_context["legacy_file"] = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(check_context["legacy_file"] != null, "Could not create the 0.1 migration fixture."):
		return false
	check_context["legacy_file"].store_string(JSON.stringify(check_context["legacy_payload"]))
	check_context["legacy_file"].close()
	check_context["game"].call("_load_game")
	check_context["inventory"] = check_context["game"].get("inventory")
	check_context["resources"] = check_context["game"].get("resources")
	check_context["buildings"] = check_context["game"].get("buildings")
	if not _expect(int(check_context["game"].get("world_seed")) == 12345 and int(check_context["inventory"].get("copper_plate", 0)) == 6 and check_context["buildings"].size() == 3, "Loading a 0.1 save should retain its world, factory, and copper plates."):
		return false
	if not _expect(int(check_context["inventory"].get("iron_plate", -1)) == 0 and int(check_context["inventory"].get("circuit", -1)) == 0, "Missing 0.2 inventory entries should receive safe defaults."):
		return false
	check_context["migrated_smelter"] = check_context["buildings"][Vector2i(check_context["copper_cell"].x + 2, check_context["copper_cell"].y)]
	check_context["migrated_buffer"] = check_context["migrated_smelter"].get("ore_buffer", {})
	if not _expect(int(check_context["migrated_buffer"].get("copper_ore", 0)) == 2 and int(check_context["resources"][check_context["copper_cell"]].get("remaining", 0)) == 23, "The 0.1 smelter queue and depleted copper deposit should migrate."):
		return false

	check_context["belt_cell"] = Vector2i(check_context["copper_cell"].x + 1, check_context["copper_cell"].y)
	check_context["game"].call("_remove_building", check_context["belt_cell"])
	check_context["inventory"] = check_context["game"].get("inventory")
	if not _expect(int(check_context["inventory"].get("copper_ore", 0)) == 1 and not check_context["buildings"].has(check_context["belt_cell"]), "Removing a loaded belt should return its cargo once."):
		return false
	check_context["game"].call("_remove_building", check_context["belt_cell"])
	if not _expect(int(check_context["inventory"].get("copper_ore", 0)) == 1, "Removing the same belt twice must not duplicate cargo."):
		return false

	check_context["wood_before"] = int(check_context["inventory"].get("wood", 0))
	check_context["stone_before"] = int(check_context["inventory"].get("stone", 0))
	check_context["game"].call("_remove_building", Vector2i(check_context["copper_cell"].x + 2, check_context["copper_cell"].y))
	check_context["inventory"] = check_context["game"].get("inventory")
	if not _expect(int(check_context["inventory"].get("copper_ore", 0)) == 3 and int(check_context["inventory"].get("wood", 0)) == check_context["wood_before"] + 1 and int(check_context["inventory"].get("stone", 0)) == check_context["stone_before"] + 1, "Removing a queued smelter should return its ore and half its cost."):
		return false
	check_context["game"].call("_remove_building", Vector2i(check_context["copper_cell"].x + 2, check_context["copper_cell"].y))
	if not _expect(int(check_context["inventory"].get("copper_ore", 0)) == 3, "Removing the same smelter twice must not duplicate its queue."):
		return false

	check_context["game"].set("current_layer", "cave")
	check_context["cave_ore_before"] = int(check_context["resources"][check_context["copper_cell"]].get("remaining", 0))
	check_context["cave_inventory_before"] = int((check_context["game"].get("inventory") as Dictionary).get("copper_ore", 0))
	check_context["cave_pillars"] = check_context["game"].get("cave_resource_pillars")
	check_context["copper_pillar"] = check_context["cave_pillars"].get(check_context["copper_cell"], {})
	if not _expect(str(check_context["copper_pillar"].get("deposit_id", "")) == str(check_context["resources"][check_context["copper_cell"]].get("deposit_id", "")) and check_context["copper_pillar"].get("surface_cell", Vector2i(-1, -1)) == check_context["copper_cell"] and not bool(check_context["game"].call("_is_cave_wall", check_context["copper_cell"])) and bool(check_context["game"].call("_mine_cell", check_context["copper_cell"])), "The cave copper pillar should be mineable and link to its surface deposit."):
		return false
	if not _expect(int(check_context["resources"][check_context["copper_cell"]].get("remaining", 0)) == check_context["cave_ore_before"] - 1 and int((check_context["game"].get("inventory") as Dictionary).get("copper_ore", 0)) == check_context["cave_inventory_before"] + 1, "Cave mining should remove exactly one item from the linked surface reserve and add exactly one ore to inventory."):
		return false

	check_context["dungeon_probe"].set("world_seed", 12347)
	check_context["dungeon_probe"].call("_generate_world")
	check_context["probe_player"] = check_context["dungeon_probe"].get_node("Player")
	check_context["dungeon_probe"].set("current_layer", "surface")
	check_context["probe_wildlife"] = check_context["dungeon_probe"].get("wild_creatures")
	check_context["grazer_id"] = ""
	check_context["stalker_ids"] = []
	for creature_id_variant in check_context["probe_wildlife"].keys():
		var creature_id := str(creature_id_variant)
		var creature: Dictionary = check_context["probe_wildlife"][creature_id]
		if str(creature.get("template", "")) == "grazer" and check_context["grazer_id"].is_empty():
			check_context["grazer_id"] = creature_id
		elif str(creature.get("template", "")) == "stalker":
			check_context["stalker_ids"].append(creature_id)
	if not _expect(not check_context["grazer_id"].is_empty() and check_context["stalker_ids"].size() >= 2, "The seeded ecosystem should include peaceful prey and multiple predators."):
		return false
	check_context["grazer"] = check_context["probe_wildlife"][check_context["grazer_id"]]
	check_context["probe_player"].position = _cell_center(Vector2i(40, 40))
	check_context["grazer"]["position"] = check_context["probe_player"].position + Vector2(24.0, 0.0)
	check_context["grazer"]["target_position"] = check_context["grazer"]["position"]
	check_context["grazer"]["state"] = "feeding"
	check_context["grazer"]["health"] = int(check_context["grazer"].get("max_health", 1))
	check_context["probe_wildlife"][check_context["grazer_id"]] = check_context["grazer"]
	check_context["probe_inventory"] = check_context["dungeon_probe"].get("inventory")
	check_context["probe_inventory"]["wood"] = 100
	check_context["probe_inventory"]["stone"] = 100
	check_context["probe_inventory"]["bio_capsule"] = 0
	check_context["dungeon_probe"].call("_craft_bio_capsule")
	if not _expect(int(check_context["probe_inventory"].get("bio_capsule", 0)) == 1 and int(check_context["probe_inventory"].get("wood", 0)) == 99 and int(check_context["probe_inventory"].get("stone", 0)) == 99, "The bio-capsule recipe should give wood and stone a direct use."):
		return false
	check_context["dungeon_probe"].call("_capture_nearest_creature")
	check_context["creature_catalog"] = check_context["dungeon_probe"].get("creature_catalog")
	if not _expect(check_context["creature_catalog"].size() == 1 and str(check_context["creature_catalog"][0].get("id", "")) == check_context["grazer_id"] and not check_context["probe_wildlife"].has(check_context["grazer_id"]), "A calm nearby creature should be captured once and moved to the persistent catalog."):
		return false
	check_context["selected_companion"] = str(check_context["dungeon_probe"].get("selected_companion_id"))
	check_context["companion"] = check_context["creature_catalog"][0]
	check_context["grazer_type"] = {"template": "grazer"}
	check_context["skitter_type"] = {"template": "skitter"}
	check_context["stalker_type"] = {"template": "stalker"}
	if not _expect(str(check_context["companion"].get("affinity", "")) == "flora" and str(check_context["dungeon_probe"].call("_creature_affinity", "skitter")) == "vento" and str(check_context["dungeon_probe"].call("_creature_affinity", "stalker")) == "mineral", "Each creature family should receive its documented affinity."):
		return false
	if not _expect(bool(check_context["dungeon_probe"].call("_has_creature_affinity_advantage", check_context["grazer_type"], check_context["stalker_type"])) and bool(check_context["dungeon_probe"].call("_has_creature_affinity_advantage", check_context["stalker_type"], check_context["skitter_type"])) and bool(check_context["dungeon_probe"].call("_has_creature_affinity_advantage", check_context["skitter_type"], check_context["grazer_type"])) and not bool(check_context["dungeon_probe"].call("_has_creature_affinity_advantage", check_context["stalker_type"], check_context["grazer_type"])), "Creature affinities should follow one non-stacking advantage cycle."):
		return false
	if not _expect(int(check_context["dungeon_probe"].call("_creature_attack_damage", check_context["grazer_type"], check_context["stalker_type"], 1, false)) == 2 and int(check_context["dungeon_probe"].call("_creature_level", check_context["companion"])) == 1, "Type advantage should add one damage and a new companion should start at level 1."):
		return false
	check_context["probe_inventory"]["circuit"] = 1
	check_context["probe_inventory"]["iron_plate"] = 1
	check_context["dungeon_probe"].call("_craft_bond_charm")
	if not _expect(int(check_context["probe_inventory"].get("bond_charm", 0)) == 1 and int(check_context["probe_inventory"].get("circuit", 0)) == 0 and int(check_context["probe_inventory"].get("iron_plate", 0)) == 0, "The amulet recipe should consume one circuit and one iron plate."):
		return false
	check_context["dungeon_probe"].call("_toggle_bond_charm")
	check_context["creature_catalog"] = check_context["dungeon_probe"].get("creature_catalog")
	check_context["companion"] = check_context["creature_catalog"][0]
	if not _expect(bool(check_context["companion"].get("bond_charm_equipped", false)) and int(check_context["probe_inventory"].get("bond_charm", 0)) == 0 and int(check_context["dungeon_probe"].call("_creature_attack_damage", check_context["companion"], check_context["stalker_type"], 1, true)) == 3, "The crafted amulet should persist on the companion and add one damage alongside type advantage."):
		return false
	check_context["dungeon_probe"].call("_toggle_bond_charm")
	if not _expect(not bool((check_context["dungeon_probe"].get("creature_catalog") as Array)[0].get("bond_charm_equipped", true)) and int(check_context["probe_inventory"].get("bond_charm", 0)) == 1, "Unequipping the amulet should return it to the inventory."):
		return false
	check_context["dungeon_probe"].call("_toggle_bond_charm")
	check_context["dungeon_probe"].call("_craft_bio_capsule")
	check_context["dungeon_probe"].call("_craft_bond_tonic")
	if not _expect(int(check_context["probe_inventory"].get("bond_tonic", 0)) == 1 and int(check_context["probe_inventory"].get("bio_capsule", 0)) == 0, "The field tonic should consume one bio-seal and one wood."):
		return false
	check_context["creature_catalog"] = check_context["dungeon_probe"].get("creature_catalog")
	check_context["companion"] = check_context["creature_catalog"][0]
	check_context["companion"]["max_health"] = 9
	check_context["companion"]["health"] = 9
	return true
