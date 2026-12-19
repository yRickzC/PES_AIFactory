extends SceneTree

const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")
const SAVE_PATH: String = "user://pes_aifactory_save.json"
const TILE_SIZE: float = 32.0
const TERRAIN_LAVA: int = 3
const BIOME_FROZEN: String = "frozen"
const BELT_SECONDS: float = 0.65
const BOSS_MAX_HP: int = 8
const CREATURE_BOND_SKILL_THRESHOLD: int = 2
const CURRENT_SAVE_VERSION: int = 36


func _initialize() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	if not _expect(int((game.get("inventory") as Dictionary).get("crop_seed", 0)) == 1 and int((game.get("inventory") as Dictionary).get("field_food", -1)) == 0 and int((game.get("inventory") as Dictionary).get("credits", -1)) == 0 and int((game.get("inventory") as Dictionary).get("crude_oil", -1)) == 0 and int((game.get("inventory") as Dictionary).get("refined_fuel", -1)) == 0 and int((game.get("inventory") as Dictionary).get("steel_plate", -1)) == 0 and int((game.get("inventory") as Dictionary).get("silicon_ore", -1)) == 0 and int((game.get("inventory") as Dictionary).get("silicon_wafer", -1)) == 0 and int((game.get("inventory") as Dictionary).get("aluminum_ore", -1)) == 0 and int((game.get("inventory") as Dictionary).get("aluminum_plate", -1)) == 0 and int((game.get("inventory") as Dictionary).get("nichrome_bar", -1)) == 0, "A new world should start with a seed, no harvested food, no credits, empty fuel inventory and no steel, silicon, aluminum or nichrome products."):
		return
	game.call("_refresh_hud")
	var starting_hud: Label = game.get("hud_label")
	if not _expect(starting_hud != null and starting_hud.text.contains("Bioma: Floresta"), "The starting clearing should be in a forest and show its biome in the HUD."):
		return
	var dungeon_probe: Node = MAIN_SCENE.instantiate()
	root.add_child(dungeon_probe)
	await process_frame
	var habitat_counts: Dictionary = {
		"grazer": {"forest": 0, "desert": 0, "highlands": 0, "volcanic": 0, "frozen": 0},
		"skitter": {"forest": 0, "desert": 0, "highlands": 0, "volcanic": 0, "frozen": 0},
		"stalker": {"forest": 0, "desert": 0, "highlands": 0, "volcanic": 0, "frozen": 0},
	}
	for seed in [12345, 12346, 12347]:
		dungeon_probe.set("world_seed", seed)
		dungeon_probe.call("_generate_world")
		if not _expect(_dungeon_layout_is_valid(dungeon_probe) and int(dungeon_probe.get("dungeon_layout_id")) == posmod(seed, 3), "Each seeded dungeon template should produce an accessible room and locked gate."):
			return
		var first_biomes: Dictionary = (dungeon_probe.get("biomes") as Dictionary).duplicate(true)
		var first_resources: Dictionary = (dungeon_probe.get("resources") as Dictionary).duplicate(true)
		var silicon_deposit_count := 0
		var aluminum_deposit_count := 0
		for resource_cell_variant in first_resources:
			var resource_cell: Vector2i = resource_cell_variant
			var resource_entry: Dictionary = first_resources[resource_cell]
			var resource_kind := str(resource_entry.get("kind", ""))
			if resource_kind == "silicon_ore":
				silicon_deposit_count += 1
				if not _expect(str(resource_entry.get("deposit_id", "")).begins_with("silicon_ore_") and Vector2(resource_cell).distance_to(Vector2(dungeon_probe.get("spawn_cell"))) >= 12.0, "Silicon deposits should have stable identities and stay outside the starter clearing."):
					return
			elif resource_kind == "aluminum_ore":
				aluminum_deposit_count += 1
				if not _expect(str(resource_entry.get("deposit_id", "")).begins_with("aluminum_ore_") and Vector2(resource_cell).distance_to(Vector2(dungeon_probe.get("spawn_cell"))) >= 12.0, "Aluminum deposits should have stable identities and stay outside the starter clearing."):
					return
		if not _expect(silicon_deposit_count > 0, "Each tested world seed should provide at least one silicon deposit."):
			return
		if not _expect(aluminum_deposit_count > 0, "Each tested world seed should provide at least one aluminum deposit."):
			return
		var first_cave_pillars: Dictionary = (dungeon_probe.get("cave_resource_pillars") as Dictionary).duplicate(true)
		var ore_kinds: Array = dungeon_probe.get("ORE_KINDS")
		var expected_pillar_count := 0
		for resource_cell_variant in first_resources:
			var resource_cell: Vector2i = resource_cell_variant
			var resource_entry: Dictionary = first_resources[resource_cell]
			if not ore_kinds.has(str(resource_entry.get("kind", ""))):
				continue
			expected_pillar_count += 1
			var pillar: Dictionary = first_cave_pillars.get(resource_cell, {})
			if not _expect(pillar.get("surface_cell", Vector2i(-1, -1)) == resource_cell and str(pillar.get("deposit_id", "")) == str(resource_entry.get("deposit_id", "")), "Every surface ore should have one cave pillar linked to the same deposit identity and projection."):
				return
		if not _expect(first_cave_pillars.size() == expected_pillar_count, "The cave should contain exactly one derived pillar link per surface ore deposit."):
			return
		var land_biome_counts: Dictionary = {"forest": 0, "desert": 0, "highlands": 0, "volcanic": 0, "frozen": 0}
		var generated_terrain: Dictionary = dungeon_probe.get("terrain")
		for cell_variant in first_biomes:
			var cell: Vector2i = cell_variant
			if int(generated_terrain.get(cell, 1)) != 1:
				var biome_id := str(first_biomes[cell])
				land_biome_counts[biome_id] = int(land_biome_counts.get(biome_id, 0)) + 1
		if not _expect(int(land_biome_counts.get("forest", 0)) > 0 and int(land_biome_counts.get("desert", 0)) > 0 and int(land_biome_counts.get("highlands", 0)) > 0 and int(land_biome_counts.get("volcanic", 0)) > 0 and int(land_biome_counts.get("frozen", 0)) >= 4, "Each tested seed should generate land in all five biomes, including a frozen patch."):
			return
		var spawn_cell: Vector2i = dungeon_probe.get("spawn_cell")
		if not _expect(str(first_biomes.get(spawn_cell, "")) == "forest", "The starter clearing should remain in a forest for every seed."):
			return
		var guaranteed_resources: Dictionary = dungeon_probe.get("resources")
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
				return
		if not _expect(float(dungeon_probe.call("_resource_spawn_multiplier", "forest", "wood")) > float(dungeon_probe.call("_resource_spawn_multiplier", "desert", "wood")) and float(dungeon_probe.call("_resource_spawn_multiplier", "desert", "copper_ore")) > float(dungeon_probe.call("_resource_spawn_multiplier", "forest", "copper_ore")) and float(dungeon_probe.call("_resource_spawn_multiplier", "highlands", "iron_ore")) > float(dungeon_probe.call("_resource_spawn_multiplier", "desert", "iron_ore")) and float(dungeon_probe.call("_resource_spawn_multiplier", "desert", "silicon_ore")) > float(dungeon_probe.call("_resource_spawn_multiplier", "forest", "silicon_ore")) and float(dungeon_probe.call("_resource_spawn_multiplier", "desert", "aluminum_ore")) > float(dungeon_probe.call("_resource_spawn_multiplier", "forest", "aluminum_ore")), "Biomes should favor their planned existing resources, silicon and aluminum."):
			return
		var first_wildlife: Dictionary = dungeon_probe.get("wild_creatures")
		if not _expect(first_wildlife.size() == 7, "Each seeded surface should place the planned small wildlife population."):
			return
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
				return
			unique_ids[wildlife_id] = true
			var wildlife_cell: Vector2i = dungeon_probe.call("_world_to_cell", position)
			if not _expect(bool(dungeon_probe.call("_is_valid_wildlife_spawn", wildlife_cell, occupied_wildlife_cells)), "Generated wildlife must avoid water, deposits, dungeon cells, the village, buildings and one another."):
				return
			occupied_wildlife_cells.append(wildlife_cell)
			var template := str(creature.get("template", ""))
			var counts: Dictionary = habitat_counts.get(template, {})
			var wildlife_biome := str(first_biomes.get(wildlife_cell, ""))
			counts[wildlife_biome] = int(counts.get(wildlife_biome, 0)) + 1
			habitat_counts[template] = counts
			first_snapshot.append([wildlife_id, str(creature.get("species_id", "")), str(creature.get("name", "")), position.x, position.y])
		var fallback_rng := RandomNumberGenerator.new()
		fallback_rng.seed = seed + 991
		var fallback_occupied: Array[Vector2i] = []
		var fallback_cell: Vector2i = dungeon_probe.call("_find_wildlife_spawn", fallback_rng, fallback_occupied, "unmapped_template")
		if not _expect(fallback_cell.x >= 0 and bool(dungeon_probe.call("_is_valid_wildlife_spawn", fallback_cell, fallback_occupied)), "Wildlife spawning should fall back to a safe cell if a template has no preferred habitat."):
			return
		var first_center: Vector2i = dungeon_probe.get("dungeon_center")
		var first_dungeon_id := str(dungeon_probe.get("dungeon_id"))
		dungeon_probe.call("_generate_world")
		if not _expect(dungeon_probe.get("dungeon_center") == first_center and str(dungeon_probe.get("dungeon_id")) == first_dungeon_id, "Regenerating a world with the same seed should keep its dungeon stable."):
			return
		if not _expect((dungeon_probe.get("biomes") as Dictionary) == first_biomes and (dungeon_probe.get("resources") as Dictionary) == first_resources, "Regenerating a world with the same seed should reproduce biome regions and resource deposits."):
			return
		if not _expect((dungeon_probe.get("cave_resource_pillars") as Dictionary) == first_cave_pillars, "Regenerating a world with the same seed should reproduce the linked cave pillars."):
			return
		var second_wildlife: Dictionary = dungeon_probe.get("wild_creatures")
		var second_ids: Array = second_wildlife.keys()
		second_ids.sort()
		var second_snapshot: Array = []
		for wildlife_id_variant in second_ids:
			var wildlife_id := str(wildlife_id_variant)
			var creature: Dictionary = second_wildlife[wildlife_id]
			var position: Vector2 = creature.get("position", Vector2.ZERO)
			second_snapshot.append([wildlife_id, str(creature.get("species_id", "")), str(creature.get("name", "")), position.x, position.y])
		if not _expect(second_snapshot == first_snapshot, "The same world seed should reproduce wildlife species, names and spawn points."):
			return
	var grazer_habitats: Dictionary = habitat_counts.get("grazer", {})
	var skitter_habitats: Dictionary = habitat_counts.get("skitter", {})
	var stalker_habitats: Dictionary = habitat_counts.get("stalker", {})
	if not _expect(int(grazer_habitats.get("forest", 0)) + int(grazer_habitats.get("highlands", 0)) + int(grazer_habitats.get("volcanic", 0)) + int(grazer_habitats.get("frozen", 0)) > int(grazer_habitats.get("desert", 0)), "Seeded herbivores should favor forest, highland, volcanic and frozen habitats."):
		return
	if not _expect(int(skitter_habitats.get("forest", 0)) + int(skitter_habitats.get("desert", 0)) + int(skitter_habitats.get("frozen", 0)) > int(skitter_habitats.get("highlands", 0)) + int(skitter_habitats.get("volcanic", 0)), "Seeded small wildlife should favor deserts, forest borders and some cold regions."):
		return
	if not _expect(int(stalker_habitats.get("forest", 0)) + int(stalker_habitats.get("highlands", 0)) + int(stalker_habitats.get("volcanic", 0)) + int(stalker_habitats.get("frozen", 0)) > int(stalker_habitats.get("desert", 0)), "Seeded predators should favor regions where herbivores also appear."):
		return
	var copper_cell := Vector2i(45, 40)
	var carbon_cell := Vector2i(45, 36)
	var iron_cell := Vector2i(45, 44)
	var resources: Dictionary = game.get("resources")
	if not _expect(str(resources.get(copper_cell, {}).get("kind", "")) == "copper_ore", "The starter copper deposit is missing."):
		return
	if not _expect(str(resources.get(carbon_cell, {}).get("kind", "")) == "carbon_ore", "The starter carbon deposit is missing."):
		return
	if not _expect(str(resources.get(iron_cell, {}).get("kind", "")) == "iron_ore", "The starter iron deposit is missing."):
		return
	var silicon_cell := Vector2i(-1, -1)
	for resource_cell_variant in resources:
		var resource_cell: Vector2i = resource_cell_variant
		if str(resources[resource_cell].get("kind", "")) == "silicon_ore" and int(resources[resource_cell].get("remaining", 0)) > 0:
			silicon_cell = resource_cell
			break
	if not _expect(silicon_cell.x >= 0, "The default world should contain an accessible silicon deposit."):
		return

	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = 100
	inventory["stone"] = 100
	if not _build_line(game, copper_cell):
		return
	if not await _wait_for_count(game, "copper_plate", 1, 180):
		_expect(false, "The copper line did not produce a conductive plate.")
		return

	inventory = game.get("inventory")
	var plates_before_carbon := int(inventory.get("copper_plate", 0))
	if not _build_line(game, carbon_cell):
		return
	if not await _wait_for_count(game, "copper_plate", plates_before_carbon + 1, 180):
		_expect(false, "The carbon line did not produce an equivalent conductive plate.")
		return

	if not _build_line(game, iron_cell):
		return
	if not await _wait_for_count(game, "iron_plate", 3, 500):
		_expect(false, "The iron line did not produce three structural plates.")
		return

	inventory = game.get("inventory")
	var copper_plates_before_wire := int(inventory.get("copper_plate", 0))
	game.call("_craft_copper_wire")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("copper_wire", 0)) == 2 and int(inventory.get("copper_plate", 0)) == copper_plates_before_wire - 1, "One conductive plate should craft two copper wires."):
		return
	game.call("_craft_circuit")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("circuit", 0)) == 1 and int(inventory.get("copper_wire", 0)) == 0, "Two wires and an iron plate should craft one circuit."):
		return
	var buildings_before_alloy: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	var alloy_smelter := _test_factory_building("smelter")
	alloy_smelter["ore_buffer"] = {"iron_ore": 2, "carbon_ore": 1}
	alloy_smelter["timer"] = 2.19
	var alloy_smelter_cell := Vector2i(74, 74)
	game.set("buildings", {alloy_smelter_cell: alloy_smelter})
	game.call("_advance_factory", 0.02)
	inventory = game.get("inventory")
	var buildings: Dictionary = game.get("buildings")
	if not _expect(int(inventory.get("steel_plate", 0)) == 1 and int(buildings[alloy_smelter_cell].get("ore_buffer", {}).get("iron_ore", 0)) == 1 and int(buildings[alloy_smelter_cell].get("ore_buffer", {}).get("carbon_ore", 0)) == 0, "A mixed iron and carbon feed should make one steel plate and preserve unmatched iron."):
		return
	game.set("buildings", buildings_before_alloy)
	var buildings_before_silicon: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	if not _build_line(game, silicon_cell):
		return
	var silicon_line_buildings: Dictionary = {}
	var live_silicon_buildings: Dictionary = game.get("buildings")
	for line_cell in [silicon_cell, silicon_cell + Vector2i(1, 0), silicon_cell + Vector2i(2, 0)]:
		if live_silicon_buildings.has(line_cell):
			silicon_line_buildings[line_cell] = live_silicon_buildings[line_cell]
	game.set("buildings", silicon_line_buildings)
	if not await _wait_for_count(game, "silicon_wafer", 1, 500):
		_expect(false, "The silicon line did not extract and smelt a wafer.")
		return
	game.set("buildings", buildings_before_silicon)

	(game.get_node("Player") as Node2D).position = _cell_center(copper_cell)
	game.call("_remove_building", copper_cell)
	buildings = game.get("buildings")
	if not _expect(not buildings.has(copper_cell), "The starter drill should be removable before upgrading it."):
		return
	game.set("selected_building", "advanced_drill")
	inventory = game.get("inventory")
	inventory["silicon_wafer"] = 1
	inventory["nichrome_bar"] = 1
	game.set("inventory", inventory)
	game.call("_place_building", copper_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(copper_cell, {}).get("kind", "")) == "advanced_drill" and bool(game.get("goal_complete")) and int(inventory.get("steel_plate", -1)) == 0 and int(inventory.get("silicon_wafer", -1)) == 0 and int(inventory.get("nichrome_bar", -1)) == 0 and int(inventory.get("iron_plate", -1)) == 1 and int(inventory.get("circuit", -1)) == 0, "The advanced drill should consume one circuit, iron plate, steel plate, silicon wafer and nichrome bar."):
		return

	var expected_dungeon_id := str(game.get("dungeon_id"))
	var expected_dungeon_center: Vector2i = game.get("dungeon_center")
	game.call("_save_game")
	var expected_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var expected_seed := int(game.get("world_seed"))
	var expected_building_count := (game.get("buildings") as Dictionary).size()
	var expected_biomes: Dictionary = (game.get("biomes") as Dictionary).duplicate(true)
	game.set("world_seed", expected_seed + 1)
	inventory = game.get("inventory")
	inventory["circuit"] = 99
	game.call("_load_game")
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(int(game.get("world_seed")) == expected_seed and int(inventory.get("iron_plate", 0)) == int(expected_inventory.get("iron_plate", 0)) and int(inventory.get("circuit", 0)) == int(expected_inventory.get("circuit", 0)) and int(inventory.get("silicon_wafer", 0)) == int(expected_inventory.get("silicon_wafer", 0)), "The 0.2 save should restore its seed and new inventory."):
		return
	if not _expect(buildings.size() == expected_building_count and str(buildings.get(copper_cell, {}).get("kind", "")) == "advanced_drill", "The 0.2 save should restore the factory and advanced drill."):
		return
	if not _expect(str(game.get("dungeon_id")) == expected_dungeon_id and game.get("dungeon_center") == expected_dungeon_center, "The cave dungeon layout should be stable for the same seed."):
		return
	if not _expect((game.get("biomes") as Dictionary) == expected_biomes, "Loading a save should regenerate the same biome map from its seed without a biome save field."):
		return

	game.set("current_layer", "cave")
	game.call("_refresh_hud")
	var cave_entrance: Vector2i = game.get("cave_entrance")
	var dungeon_center: Vector2i = game.get("dungeon_center")
	var gate_cell: Vector2i = game.get("dungeon_gate_cell")
	var carved_cells: Dictionary = game.get("cave_carved_cells")
	var dungeon_floors: Dictionary = game.get("dungeon_floor_cells")
	if not _expect(carved_cells.has(cave_entrance) and carved_cells.size() > 8 and dungeon_floors.has(dungeon_center), "The seeded room should connect to a carved cave corridor."):
		return
	for carved_cell in carved_cells:
		if not _expect(not bool(game.call("_is_cave_wall", carved_cell)), "A generated cave corridor cell should be walkable."):
			return
	var gate_world_position := _cell_center(gate_cell)
	if not _expect(bool(game.call("_is_cave_wall", gate_cell)) and not bool(game.call("is_walkable", gate_world_position)), "The dungeon gate should block the exit before the guardian is defeated."):
		return
	resources = game.get("resources")
	resources[gate_cell] = {"kind": "copper_ore", "remaining": 1, "deposit_id": "sealed-wall-test"}
	if not _expect(not bool(game.call("_mine_cell", gate_cell)) and int(resources[gate_cell].get("remaining", 0)) == 1, "A resource marker must not make an intact dungeon wall mineable."):
		return
	resources.erase(gate_cell)

	var player: Node2D = game.get_node("Player")
	var boss_position: Vector2 = game.get("boss_position")
	player.position = boss_position + Vector2(-130.0, 0.0)
	player.look_direction = Vector2.RIGHT
	var boss_hp_before := int(game.get("boss_hp"))
	game.set("attack_cooldown", 0.0)
	game.call("_player_attack")
	if not _expect(int(game.get("boss_hp")) == boss_hp_before, "A blade attack should not hit a boss outside its reach."):
		return
	var mouse_attack_event := InputEventMouseButton.new()
	mouse_attack_event.button_index = MOUSE_BUTTON_LEFT
	mouse_attack_event.pressed = true
	game.call("_input", mouse_attack_event)
	if not _expect(int(game.get("boss_hp")) == boss_hp_before, "A cave mouse click should be routed to combat even when a factory item is selected."):
		return
	player.position = boss_position + Vector2(-50.0, 0.0)
	player.look_direction = Vector2.LEFT
	game.set("attack_cooldown", 0.0)
	game.call("_player_attack")
	if not _expect(int(game.get("boss_hp")) == boss_hp_before, "A blade attack should respect its facing direction."):
		return
	player.look_direction = Vector2.RIGHT
	game.set("attack_cooldown", 0.0)
	var attack_event := InputEventKey.new()
	attack_event.keycode = KEY_SPACE
	attack_event.pressed = true
	game.call("_input", attack_event)
	if not _expect(int(game.get("boss_hp")) == boss_hp_before - 1, "A close, forward blade attack should damage the boss."):
		return
	game.call("_player_attack")
	if not _expect(int(game.get("boss_hp")) == boss_hp_before - 1, "The basic attack should respect its cooldown."):
		return
	game.set("weapon_skill_cooldown", 0.0)
	var skill_event := InputEventKey.new()
	skill_event.keycode = KEY_X
	skill_event.pressed = true
	game.call("_input", skill_event)
	if not _expect(int(game.get("boss_hp")) == boss_hp_before - 3, "The weapon skill should deal its stronger attack damage."):
		return

	game.set("boss_pattern_index", 0)
	game.set("boss_state", "idle")
	game.set("boss_state_timer", 0.0)
	player.position = (game.get("boss_position") as Vector2) + Vector2(-64.0, 0.0)
	player.look_direction = Vector2.RIGHT
	var hp_before_dodge := int(game.get("player_hp"))
	game.call("_advance_boss", 0.01)
	if not _expect(str(game.get("boss_state")) == "telegraph" and str(game.get("boss_attack_kind")) == "charge", "The guardian should telegraph its first charge."):
		return
	var dodge_event := InputEventKey.new()
	dodge_event.keycode = KEY_SHIFT
	dodge_event.pressed = true
	game.call("_input", dodge_event)
	var dodge_started: bool = player.is_dodging()
	game.call("_input", dodge_event)
	if not _expect(dodge_started and player.is_dodging() and player.dodge_cooldown > 0.0, "A dodge should activate once and then respect its cooldown."):
		return
	game.set("boss_state_timer", 0.9)
	game.call("_advance_boss", 0.01)
	game.call("_advance_boss", 0.2)
	if not _expect(str(game.get("boss_state")) == "recover" and int(game.get("player_hp")) == hp_before_dodge, "A timed dodge should avoid the telegraphed charge."):
		return

	player.dodge_remaining = 0.0
	player.dodge_cooldown = 0.0
	game.set("player_hurt_timer", 0.0)
	game.set("boss_state", "recover")
	game.set("boss_state_timer", 1.0)
	game.call("_advance_boss", 0.01)
	game.call("_advance_boss", 0.01)
	if not _expect(str(game.get("boss_state")) == "telegraph" and str(game.get("boss_attack_kind")) == "slam", "The guardian should alternate to its area attack."):
		return
	game.set("boss_state_timer", 0.9)
	game.call("_advance_boss", 0.01)
	game.call("_advance_boss", 0.2)
	if not _expect(int(game.get("player_hp")) == hp_before_dodge - 1, "Standing in the area attack should deal damage."):
		return
	var boss_hp_before_respawn := int(game.get("boss_hp"))
	game.set("player_hp", 1)
	game.set("player_hurt_timer", 0.0)
	game.call("_damage_player", 1)
	if not _expect(int(game.get("player_hp")) == 6 and player.position == _cell_center(cave_entrance) and int(game.get("boss_hp")) == boss_hp_before_respawn, "A knockout should return the player to the cave entrance without losing boss progress."):
		return

	boss_position = game.get("boss_position")
	player.position = boss_position + Vector2(64.0, 0.0)
	player.look_direction = Vector2.LEFT
	player.dodge_remaining = 0.0
	player.dodge_cooldown = 0.0
	game.set("boss_pattern_index", 0)
	game.set("boss_state", "recover")
	game.set("boss_state_timer", 1.0)
	game.call("_advance_boss", 0.01)
	game.call("_advance_boss", 0.01)
	if not _expect(player.try_dodge(), "The first adaptive-combat dodge should be available."):
		return
	game.set("boss_state_timer", 0.9)
	game.call("_advance_boss", 0.01)
	game.call("_advance_boss", 0.2)
	player.dodge_remaining = 0.0
	player.dodge_cooldown = 0.0
	game.set("boss_state", "recover")
	game.set("boss_state_timer", 1.0)
	game.call("_advance_boss", 0.01)
	game.call("_advance_boss", 0.01)
	if not _expect(str(game.get("boss_attack_kind")) == "slam" and player.try_dodge(), "The second pattern should be a dodgeable area attack."):
		return
	game.set("boss_state_timer", 0.9)
	game.call("_advance_boss", 0.01)
	game.call("_advance_boss", 0.2)
	if not _expect(int(game.get("successful_player_dodges")) == 2, "Two successful dodges should be recorded as a player habit (count=%d, state=%s, dodging=%s, distance=%.1f)." % [int(game.get("successful_player_dodges")), str(game.get("boss_state")), player.is_dodging(), player.global_position.distance_to(game.get("boss_position"))]):
		return
	player.dodge_remaining = 0.0
	player.dodge_cooldown = 0.0
	game.set("boss_state", "recover")
	game.set("boss_state_timer", 1.0)
	game.call("_advance_boss", 0.01)
	game.call("_advance_boss", 0.01)
	if not _expect(float(game.get("boss_telegraph_duration")) < 0.7 and str(game.get("status_message")).contains("esquivas"), "After repeated dodges, the guardian should shorten one warning and explain why."):
		return
	game.set("boss_state_timer", 0.57)
	game.call("_advance_boss", 0.01)
	if not _expect(str(game.get("boss_state")) == "charge", "The adaptive warning should remain reactable but be shorter."):
		return

	player.position = (game.get("boss_position") as Vector2) + Vector2(40.0, 0.0)
	player.look_direction = Vector2.LEFT
	game.set("attack_cooldown", 0.0)
	game.call("_player_attack")
	if not _expect(int(game.get("boss_hp")) == 4, "The boss should enter its faster second phase at half health."):
		return
	game.set("boss_state", "idle")
	game.set("boss_state_timer", 0.0)
	game.set("boss_pattern_index", 0)
	game.call("_advance_boss", 0.01)
	game.set("boss_state_timer", 0.5)
	game.call("_advance_boss", 0.06)
	if not _expect(str(game.get("boss_state")) == "charge", "The second phase should shorten its telegraph."):
		return
	for _hit in range(8):
		if int(game.get("boss_hp")) <= 0:
			break
		boss_position = game.get("boss_position")
		player.position = boss_position + Vector2(40.0, 0.0)
		player.look_direction = Vector2.LEFT
		game.set("attack_cooldown", 0.0)
		game.call("_player_attack")
	var reward_cell: Vector2i = game.get("dungeon_reward_cell")
	if not _expect(bool(game.get("boss_defeated")) and int(game.get("weapon_skill_level")) == 2 and bool(game.call("is_walkable", gate_world_position)) and bool(game.call("is_walkable", _cell_center(reward_cell))), "Defeating the guardian should improve the weapon and open the exit path."):
		return
	game.call("_damage_boss", 4)
	if not _expect(int(game.get("boss_hp")) == 0 and int(game.get("weapon_skill_level")) == 2, "The one-time guardian reward should not be granted twice."):
		return

	game.set("player_hp", 4)
	game.call("_save_game")
	var defeated_dungeon_id := str(game.get("dungeon_id"))
	game.set("player_hp", 1)
	game.set("boss_hp", BOSS_MAX_HP)
	game.set("boss_defeated", false)
	game.set("weapon_skill_level", 1)
	game.call("_load_game")
	if not _expect(int(game.get("player_hp")) == 4 and int(game.get("boss_hp")) == 0 and bool(game.get("boss_defeated")) and int(game.get("weapon_skill_level")) == 2 and str(game.get("dungeon_id")) == defeated_dungeon_id, "A 0.3 save should preserve player health, boss victory and the weapon upgrade."):
		return
	if not _expect(bool(game.call("is_walkable", gate_world_position)), "A defeated guardian should not relock its gate after loading."):
		return

	var version_2_payload := {
		"save_version": 2,
		"seed": 22222,
		"layer": "surface",
		"player": [float(copper_cell.x) * TILE_SIZE + TILE_SIZE * 0.5, float(copper_cell.y) * TILE_SIZE + TILE_SIZE * 0.5],
		"inventory": {"wood": 12, "stone": 13, "copper_ore": 4, "carbon_ore": 5, "iron_ore": 6, "copper_plate": 7, "iron_plate": 8, "copper_wire": 9, "circuit": 2},
		"resources": [{"x": copper_cell.x, "y": copper_cell.y, "kind": "copper_ore", "remaining": 19, "deposit_id": "version-2-copper"}],
		"buildings": [
			{"x": copper_cell.x, "y": copper_cell.y, "kind": "drill", "direction": 0, "cargo": "", "ore_buffer": {}, "timer": 0.0},
			{"x": copper_cell.x + 2, "y": copper_cell.y, "kind": "smelter", "direction": 0, "cargo": "", "ore_buffer": {"iron_ore": 2}, "timer": 0.5},
		],
	}
	var version_2_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(version_2_file != null, "Could not create the 0.2 migration fixture."):
		return
	version_2_file.store_string(JSON.stringify(version_2_payload))
	version_2_file.close()
	game.call("_load_game")
	inventory = game.get("inventory")
	resources = game.get("resources")
	buildings = game.get("buildings")
	var migrated_version_2_smelter: Dictionary = buildings[Vector2i(copper_cell.x + 2, copper_cell.y)]
	if not _expect(int(game.get("world_seed")) == 22222 and int(inventory.get("circuit", 0)) == 2 and int(resources[copper_cell].get("remaining", 0)) == 19 and int(migrated_version_2_smelter.get("ore_buffer", {}).get("iron_ore", 0)) == 2, "Loading a 0.2 save should retain inventory, resources, buildings and smelter queue."):
		return
	if not _expect(int(game.get("player_hp")) == 6 and int(game.get("boss_hp")) == BOSS_MAX_HP and not bool(game.get("boss_defeated")) and int(game.get("weapon_skill_level")) == 1, "A 0.2 save should begin the new cave encounter with safe defaults."):
		return

	var legacy_payload := {
		"seed": 12345,
		"layer": "surface",
		"player": [float(copper_cell.x) * TILE_SIZE + TILE_SIZE * 0.5, float(copper_cell.y) * TILE_SIZE + TILE_SIZE * 0.5],
		"inventory": {"wood": 5, "stone": 7, "copper_ore": 0, "copper_plate": 6},
		"resources": [{"x": copper_cell.x, "y": copper_cell.y, "kind": "copper_ore", "remaining": 23, "deposit_id": "legacy-copper"}],
		"buildings": [
			{"x": copper_cell.x, "y": copper_cell.y, "kind": "drill", "direction": 0, "cargo": "", "ore_buffer": 0, "timer": 0.0},
			{"x": copper_cell.x + 1, "y": copper_cell.y, "kind": "belt", "direction": 0, "cargo": "copper_ore", "ore_buffer": 0, "timer": 0.0},
			{"x": copper_cell.x + 2, "y": copper_cell.y, "kind": "smelter", "direction": 0, "cargo": "", "ore_buffer": 2, "timer": 0.0},
		],
	}
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not create the 0.1 migration fixture."):
		return
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	inventory = game.get("inventory")
	resources = game.get("resources")
	buildings = game.get("buildings")
	if not _expect(int(game.get("world_seed")) == 12345 and int(inventory.get("copper_plate", 0)) == 6 and buildings.size() == 3, "Loading a 0.1 save should retain its world, factory, and copper plates."):
		return
	if not _expect(int(inventory.get("iron_plate", -1)) == 0 and int(inventory.get("circuit", -1)) == 0, "Missing 0.2 inventory entries should receive safe defaults."):
		return
	var migrated_smelter: Dictionary = buildings[Vector2i(copper_cell.x + 2, copper_cell.y)]
	var migrated_buffer: Dictionary = migrated_smelter.get("ore_buffer", {})
	if not _expect(int(migrated_buffer.get("copper_ore", 0)) == 2 and int(resources[copper_cell].get("remaining", 0)) == 23, "The 0.1 smelter queue and depleted copper deposit should migrate."):
		return

	var belt_cell := Vector2i(copper_cell.x + 1, copper_cell.y)
	game.call("_remove_building", belt_cell)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("copper_ore", 0)) == 1 and not buildings.has(belt_cell), "Removing a loaded belt should return its cargo once."):
		return
	game.call("_remove_building", belt_cell)
	if not _expect(int(inventory.get("copper_ore", 0)) == 1, "Removing the same belt twice must not duplicate cargo."):
		return

	var wood_before := int(inventory.get("wood", 0))
	var stone_before := int(inventory.get("stone", 0))
	game.call("_remove_building", Vector2i(copper_cell.x + 2, copper_cell.y))
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("copper_ore", 0)) == 3 and int(inventory.get("wood", 0)) == wood_before + 1 and int(inventory.get("stone", 0)) == stone_before + 1, "Removing a queued smelter should return its ore and half its cost."):
		return
	game.call("_remove_building", Vector2i(copper_cell.x + 2, copper_cell.y))
	if not _expect(int(inventory.get("copper_ore", 0)) == 3, "Removing the same smelter twice must not duplicate its queue."):
		return

	game.set("current_layer", "cave")
	var cave_ore_before := int(resources[copper_cell].get("remaining", 0))
	var cave_inventory_before := int((game.get("inventory") as Dictionary).get("copper_ore", 0))
	var cave_pillars: Dictionary = game.get("cave_resource_pillars")
	var copper_pillar: Dictionary = cave_pillars.get(copper_cell, {})
	if not _expect(str(copper_pillar.get("deposit_id", "")) == str(resources[copper_cell].get("deposit_id", "")) and copper_pillar.get("surface_cell", Vector2i(-1, -1)) == copper_cell and not bool(game.call("_is_cave_wall", copper_cell)) and bool(game.call("_mine_cell", copper_cell)), "The cave copper pillar should be mineable and link to its surface deposit."):
		return
	if not _expect(int(resources[copper_cell].get("remaining", 0)) == cave_ore_before - 1 and int((game.get("inventory") as Dictionary).get("copper_ore", 0)) == cave_inventory_before + 1, "Cave mining should remove exactly one item from the linked surface reserve and add exactly one ore to inventory."):
		return

	dungeon_probe.set("world_seed", 12347)
	dungeon_probe.call("_generate_world")
	var probe_player: Node2D = dungeon_probe.get_node("Player")
	dungeon_probe.set("current_layer", "surface")
	var probe_wildlife: Dictionary = dungeon_probe.get("wild_creatures")
	var grazer_id := ""
	var stalker_ids: Array[String] = []
	for creature_id_variant in probe_wildlife.keys():
		var creature_id := str(creature_id_variant)
		var creature: Dictionary = probe_wildlife[creature_id]
		if str(creature.get("template", "")) == "grazer" and grazer_id.is_empty():
			grazer_id = creature_id
		elif str(creature.get("template", "")) == "stalker":
			stalker_ids.append(creature_id)
	if not _expect(not grazer_id.is_empty() and stalker_ids.size() >= 2, "The seeded ecosystem should include peaceful prey and multiple predators."):
		return
	var grazer: Dictionary = probe_wildlife[grazer_id]
	probe_player.position = _cell_center(Vector2i(40, 40))
	grazer["position"] = probe_player.position + Vector2(24.0, 0.0)
	grazer["target_position"] = grazer["position"]
	grazer["state"] = "feeding"
	grazer["health"] = int(grazer.get("max_health", 1))
	probe_wildlife[grazer_id] = grazer
	var probe_inventory: Dictionary = dungeon_probe.get("inventory")
	probe_inventory["wood"] = 100
	probe_inventory["stone"] = 100
	probe_inventory["bio_capsule"] = 0
	dungeon_probe.call("_craft_bio_capsule")
	if not _expect(int(probe_inventory.get("bio_capsule", 0)) == 1 and int(probe_inventory.get("wood", 0)) == 99 and int(probe_inventory.get("stone", 0)) == 99, "The bio-capsule recipe should give wood and stone a direct use."):
		return
	dungeon_probe.call("_capture_nearest_creature")
	var creature_catalog: Array = dungeon_probe.get("creature_catalog")
	if not _expect(creature_catalog.size() == 1 and str(creature_catalog[0].get("id", "")) == grazer_id and not probe_wildlife.has(grazer_id), "A calm nearby creature should be captured once and moved to the persistent catalog."):
		return
	var selected_companion := str(dungeon_probe.get("selected_companion_id"))
	var companion: Dictionary = creature_catalog[0]
	var grazer_type := {"template": "grazer"}
	var skitter_type := {"template": "skitter"}
	var stalker_type := {"template": "stalker"}
	if not _expect(str(companion.get("affinity", "")) == "flora" and str(dungeon_probe.call("_creature_affinity", "skitter")) == "vento" and str(dungeon_probe.call("_creature_affinity", "stalker")) == "mineral", "Each creature family should receive its documented affinity."):
		return
	if not _expect(bool(dungeon_probe.call("_has_creature_affinity_advantage", grazer_type, stalker_type)) and bool(dungeon_probe.call("_has_creature_affinity_advantage", stalker_type, skitter_type)) and bool(dungeon_probe.call("_has_creature_affinity_advantage", skitter_type, grazer_type)) and not bool(dungeon_probe.call("_has_creature_affinity_advantage", stalker_type, grazer_type)), "Creature affinities should follow one non-stacking advantage cycle."):
		return
	if not _expect(int(dungeon_probe.call("_creature_attack_damage", grazer_type, stalker_type, 1, false)) == 2 and int(dungeon_probe.call("_creature_level", companion)) == 1, "Type advantage should add one damage and a new companion should start at level 1."):
		return
	probe_inventory["circuit"] = 1
	probe_inventory["iron_plate"] = 1
	dungeon_probe.call("_craft_bond_charm")
	if not _expect(int(probe_inventory.get("bond_charm", 0)) == 1 and int(probe_inventory.get("circuit", 0)) == 0 and int(probe_inventory.get("iron_plate", 0)) == 0, "The amulet recipe should consume one circuit and one iron plate."):
		return
	dungeon_probe.call("_toggle_bond_charm")
	creature_catalog = dungeon_probe.get("creature_catalog")
	companion = creature_catalog[0]
	if not _expect(bool(companion.get("bond_charm_equipped", false)) and int(probe_inventory.get("bond_charm", 0)) == 0 and int(dungeon_probe.call("_creature_attack_damage", companion, stalker_type, 1, true)) == 3, "The crafted amulet should persist on the companion and add one damage alongside type advantage."):
		return
	dungeon_probe.call("_toggle_bond_charm")
	if not _expect(not bool((dungeon_probe.get("creature_catalog") as Array)[0].get("bond_charm_equipped", true)) and int(probe_inventory.get("bond_charm", 0)) == 1, "Unequipping the amulet should return it to the inventory."):
		return
	dungeon_probe.call("_toggle_bond_charm")
	dungeon_probe.call("_craft_bio_capsule")
	dungeon_probe.call("_craft_bond_tonic")
	if not _expect(int(probe_inventory.get("bond_tonic", 0)) == 1 and int(probe_inventory.get("bio_capsule", 0)) == 0, "The field tonic should consume one bio-seal and one wood."):
		return
	creature_catalog = dungeon_probe.get("creature_catalog")
	companion = creature_catalog[0]
	companion["max_health"] = 9
	companion["health"] = 9
	companion["speed"] = 130.0
	companion["bond_xp"] = 0
	companion["ability_unlocked"] = false
	creature_catalog[0] = companion
	dungeon_probe.set("creature_catalog", creature_catalog)
	var wild_prey_id := ""
	for creature_id_variant in probe_wildlife.keys():
		var creature_id := str(creature_id_variant)
		var creature: Dictionary = probe_wildlife[creature_id]
		if ["grazer", "skitter"].has(str(creature.get("template", ""))):
			wild_prey_id = creature_id
			creature["position"] = probe_player.position + Vector2(24.0, 0.0)
			creature["target_position"] = creature["position"]
			creature["state"] = "feeding"
			probe_wildlife[creature_id] = creature
			break
	for predator_index in range(2):
		var predator_id := stalker_ids[predator_index]
		var predator: Dictionary = probe_wildlife[predator_id]
		predator["position"] = probe_player.position + Vector2(48.0, 0.0)
		predator["target_position"] = predator["position"]
		predator["health"] = 1
		predator["max_health"] = 1
		predator["speed"] = 30.0
		predator["damage"] = 1
		predator["state"] = "roaming"
		probe_wildlife[predator_id] = predator
	dungeon_probe.set("wild_creatures", probe_wildlife)
	var first_predator: Dictionary = probe_wildlife[stalker_ids[0]]
	first_predator["max_health"] = 7
	first_predator["health"] = 7
	first_predator["position"] = probe_player.position + Vector2(48.0, 0.0)
	first_predator["target_position"] = first_predator["position"]
	first_predator["state"] = "roaming"
	dungeon_probe.call("_decide_creature_behavior", stalker_ids[0], first_predator)
	if not _expect(not wild_prey_id.is_empty() and str(first_predator.get("state", "")) == "hunting" and str(first_predator.get("target_id", "")) == wild_prey_id, "Predators should detect and target nearby prey (got %s targeting %s; wanted %s)." % [str(first_predator.get("state", "")), str(first_predator.get("target_id", "")), wild_prey_id]):
		return
	probe_player.position = _cell_center(Vector2i(40, 40))
	var test_prey: Dictionary = probe_wildlife[wild_prey_id]
	test_prey["position"] = probe_player.position + Vector2(16.0, 0.0)
	test_prey["target_position"] = test_prey["position"]
	test_prey["health"] = 1
	test_prey["state"] = "feeding"
	probe_wildlife[wild_prey_id] = test_prey
	first_predator["position"] = probe_player.position + Vector2(32.0, 0.0)
	first_predator["target_position"] = test_prey["position"]
	first_predator["state"] = "hunting"
	first_predator["target_id"] = wild_prey_id
	first_predator["think_timer"] = 10.0
	first_predator["attack_timer"] = 0.0
	probe_wildlife[stalker_ids[0]] = first_predator
	dungeon_probe.set("wild_creatures", probe_wildlife)
	dungeon_probe.call("_advance_wildlife", 0.1)
	probe_wildlife = dungeon_probe.get("wild_creatures")
	test_prey = probe_wildlife[wild_prey_id]
	var attacking_predator: Dictionary = probe_wildlife[stalker_ids[0]]
	if not _expect(int(test_prey.get("health", 1)) == 0 and str(test_prey.get("state", "")) == "exhausted", "A predator should land an attack on detected prey (prey %d/%s, hunter %s -> %s, distance %.1f)." % [int(test_prey.get("health", 1)), str(test_prey.get("state", "")), str(attacking_predator.get("state", "")), str(attacking_predator.get("target_id", "")), Vector2(attacking_predator.get("position", Vector2.ZERO)).distance_to(Vector2(test_prey.get("position", Vector2.ZERO)))]):
		return
	test_prey["health"] = int(test_prey.get("max_health", 5))
	test_prey["position"] = probe_player.position + Vector2(500.0, 0.0)
	test_prey["target_position"] = test_prey["position"]
	test_prey["state"] = "feeding"
	probe_wildlife[wild_prey_id] = test_prey
	first_predator = probe_wildlife[stalker_ids[0]]
	first_predator["health"] = int(first_predator.get("max_health", 7))
	first_predator["state"] = "hunting"
	first_predator["target_id"] = wild_prey_id
	first_predator["think_timer"] = 0.0
	dungeon_probe.call("_decide_creature_behavior", stalker_ids[0], first_predator)
	if not _expect(str(first_predator.get("state", "")) == "roaming" and not first_predator.has("target_id"), "Predators should abandon prey that leaves their local hunting range."):
		return
	first_predator["position"] = probe_player.position + Vector2(48.0, 0.0)
	first_predator["target_position"] = first_predator["position"]
	first_predator["health"] = 1
	first_predator["max_health"] = 1
	first_predator["state"] = "roaming"
	probe_wildlife[stalker_ids[0]] = first_predator
	dungeon_probe.call("_start_creature_battle")
	if not _expect(bool((dungeon_probe.get("creature_battle") as Dictionary).get("active", false)), "A nearby predator should accept the companion battle command."):
		return
	for _tick in range(120):
		if not bool((dungeon_probe.get("creature_battle") as Dictionary).get("active", false)):
			break
		dungeon_probe.call("_advance_creature_battle", 0.1)
	creature_catalog = dungeon_probe.get("creature_catalog")
	companion = creature_catalog[0]
	if not _expect(not bool((dungeon_probe.get("creature_battle") as Dictionary).get("active", false)) and int(companion.get("bond_xp", 0)) == 1 and not bool(companion.get("ability_unlocked", false)), "A companion should win an autonomous battle and earn bond progress."):
		return
	var second_predator: Dictionary = probe_wildlife[stalker_ids[1]]
	second_predator["position"] = probe_player.position + Vector2(48.0, 0.0)
	second_predator["target_position"] = second_predator["position"]
	second_predator["health"] = 1
	second_predator["max_health"] = 1
	second_predator["speed"] = 30.0
	second_predator["damage"] = 1
	second_predator["state"] = "roaming"
	probe_wildlife[stalker_ids[1]] = second_predator
	dungeon_probe.call("_start_creature_battle")
	for _tick in range(120):
		if not bool((dungeon_probe.get("creature_battle") as Dictionary).get("active", false)):
			break
		dungeon_probe.call("_advance_creature_battle", 0.1)
	creature_catalog = dungeon_probe.get("creature_catalog")
	companion = creature_catalog[0]
	if not _expect(int(companion.get("bond_xp", 0)) == 2 and bool(companion.get("ability_unlocked", false)) and int(dungeon_probe.call("_creature_level", companion)) == 2, "Two battle wins should unlock the species skill at level 2."):
		return
	companion["health"] = 1
	companion["recovery_timer"] = 0.0
	creature_catalog[0] = companion
	dungeon_probe.set("creature_catalog", creature_catalog)
	dungeon_probe.call("_advance_wildlife", 3.0)
	creature_catalog = dungeon_probe.get("creature_catalog")
	companion = creature_catalog[0]
	if not _expect(int(companion.get("health", 0)) == 2, "An injured companion should recover gradually outside battles."):
		return
	companion["health"] = int(companion.get("max_health", 9))
	companion["recovery_timer"] = 0.0
	creature_catalog[0] = companion
	dungeon_probe.set("creature_catalog", creature_catalog)
	var roaming_predator: Dictionary = probe_wildlife[stalker_ids[0]]
	var max_health_before_evolution := int(companion.get("max_health", 1))
	companion["bond_xp"] = 3
	companion["health"] = max_health_before_evolution
	companion["evolution_stage"] = 0
	creature_catalog[0] = companion
	dungeon_probe.set("creature_catalog", creature_catalog)
	roaming_predator["health"] = 1
	roaming_predator["state"] = "roaming"
	roaming_predator["recovery_timer"] = 0.0
	roaming_predator["position"] = probe_player.position + Vector2(48.0, 0.0)
	probe_wildlife[stalker_ids[0]] = roaming_predator
	dungeon_probe.call("_start_creature_battle")
	for _tick in range(120):
		if not bool((dungeon_probe.get("creature_battle") as Dictionary).get("active", false)):
			break
		dungeon_probe.call("_advance_creature_battle", 0.1)
	creature_catalog = dungeon_probe.get("creature_catalog")
	companion = creature_catalog[0]
	if not _expect(not bool((dungeon_probe.get("creature_battle") as Dictionary).get("active", false)) and int(companion.get("bond_xp", 0)) == 4 and int(dungeon_probe.call("_creature_level", companion)) == 3 and int(companion.get("evolution_stage", 0)) == 1 and int(companion.get("max_health", 0)) == max_health_before_evolution + 2, "The fourth win should evolve the companion once and add two maximum health."):
		return
	probe_wildlife = dungeon_probe.get("wild_creatures")
	roaming_predator = probe_wildlife[stalker_ids[0]]
	roaming_predator["health"] = int(roaming_predator.get("max_health", 6))
	roaming_predator["state"] = "roaming"
	roaming_predator["recovery_timer"] = 0.0
	roaming_predator["position"] = probe_player.position + Vector2(48.0, 0.0)
	probe_wildlife[stalker_ids[0]] = roaming_predator
	dungeon_probe.set("wild_creatures", probe_wildlife)
	dungeon_probe.call("_start_creature_battle")
	dungeon_probe.call("_advance_creature_battle", 0.1)
	if not _expect(bool((dungeon_probe.get("creature_battle") as Dictionary).get("active", false)), "The test should reach an in-progress creature encounter before saving."):
		return
	probe_inventory = dungeon_probe.get("inventory")
	probe_inventory["bond_tonic"] = 3
	var tonic_battle: Dictionary = dungeon_probe.get("creature_battle")
	var evolution_max_health := int(companion.get("max_health", 1))
	tonic_battle["companion_hp"] = evolution_max_health
	tonic_battle["wild_hp"] = 10
	dungeon_probe.set("creature_battle", tonic_battle)
	dungeon_probe.call("_use_bond_tonic")
	if not _expect(int(probe_inventory.get("bond_tonic", 0)) == 3 and int((dungeon_probe.get("creature_battle") as Dictionary).get("tonic_cooldown", 0)) == 0, "A tonic should not be spent when the companion already has full health."):
		return
	tonic_battle = dungeon_probe.get("creature_battle")
	tonic_battle["companion_hp"] = evolution_max_health - 3
	dungeon_probe.set("creature_battle", tonic_battle)
	dungeon_probe.call("_use_bond_tonic")
	tonic_battle = dungeon_probe.get("creature_battle")
	if not _expect(int(tonic_battle.get("companion_hp", 0)) == evolution_max_health - 1 and int(tonic_battle.get("tonic_cooldown", 0)) == 4 and int(probe_inventory.get("bond_tonic", 0)) == 2, "A tonic should restore two HP, consume one item and start its cooldown."):
		return
	dungeon_probe.call("_use_bond_tonic")
	if not _expect(int(probe_inventory.get("bond_tonic", 0)) == 2, "A tonic used during cooldown should leave the remaining items untouched."):
		return
	tonic_battle = dungeon_probe.get("creature_battle")
	tonic_battle["companion_position"] = Vector2.ZERO
	tonic_battle["wild_position"] = Vector2(1000.0, 0.0)
	tonic_battle["wild_hp"] = 20
	dungeon_probe.set("creature_battle", tonic_battle)
	var battle_elapsed_before_tonic_wait := float(tonic_battle.get("elapsed", 0.0))
	dungeon_probe.call("_advance_creature_battle", 4.0)
	tonic_battle = dungeon_probe.get("creature_battle")
	if not _expect(bool(tonic_battle.get("active", false)) and is_equal_approx(float(tonic_battle.get("tonic_cooldown", 1.0)), 0.0) and float(tonic_battle.get("elapsed", 0.0)) > battle_elapsed_before_tonic_wait, "The fight should keep advancing while the tonic cooldown runs."):
		return
	tonic_battle["companion_hp"] = evolution_max_health - 1
	dungeon_probe.set("creature_battle", tonic_battle)
	dungeon_probe.call("_use_bond_tonic")
	tonic_battle = dungeon_probe.get("creature_battle")
	if not _expect(int(tonic_battle.get("companion_hp", 0)) == evolution_max_health and int(tonic_battle.get("tonic_cooldown", 0)) == 4 and int(probe_inventory.get("bond_tonic", 0)) == 1, "A tonic should cap its healing at the companion's maximum HP."):
		return
	battle_elapsed_before_tonic_wait = float(tonic_battle.get("elapsed", 0.0))
	dungeon_probe.call("_advance_creature_battle", 0.5)
	tonic_battle = dungeon_probe.get("creature_battle")
	if not _expect(bool(tonic_battle.get("active", false)) and is_equal_approx(float(tonic_battle.get("tonic_cooldown", 0.0)), 3.5) and float(tonic_battle.get("elapsed", 0.0)) > battle_elapsed_before_tonic_wait, "The battle and tonic timer should continue advancing after recovery."):
		return
	var expected_battle: Dictionary = (dungeon_probe.get("creature_battle") as Dictionary).duplicate(true)
	var expected_companion_position: Vector2 = expected_battle.get("companion_position", Vector2.ZERO)
	var expected_wild_position: Vector2 = expected_battle.get("wild_position", Vector2.ZERO)
	var expected_companion_hp := int(expected_battle.get("companion_hp", 0))
	var expected_wild_hp := int(expected_battle.get("wild_hp", 0))
	dungeon_probe.call("_craft_bio_capsule")
	var saved_wild_ids: Array = (dungeon_probe.get("wild_creatures") as Dictionary).keys()
	saved_wild_ids.sort()
	var expected_wild_states: Dictionary = {}
	for saved_id_variant in saved_wild_ids:
		var saved_id := str(saved_id_variant)
		var saved_creature: Dictionary = probe_wildlife[saved_id]
		expected_wild_states[saved_id] = {
			"position": saved_creature.get("position", Vector2.ZERO),
			"target_position": saved_creature.get("target_position", Vector2.ZERO),
			"state": str(saved_creature.get("state", "")),
			"health": int(saved_creature.get("health", 0)),
		}
	dungeon_probe.call("_save_game")
	dungeon_probe.set("world_seed", 99999)
	dungeon_probe.call("_load_game")
	probe_wildlife = dungeon_probe.get("wild_creatures")
	creature_catalog = dungeon_probe.get("creature_catalog")
	var restored_wild_ids: Array = probe_wildlife.keys()
	restored_wild_ids.sort()
	var restored_inventory: Dictionary = dungeon_probe.get("inventory")
	var restored_battle: Dictionary = dungeon_probe.get("creature_battle")
	var restored_companion: Dictionary = creature_catalog[0] if not creature_catalog.is_empty() else {}
	if not _expect(int(dungeon_probe.get("world_seed")) == 12347 and creature_catalog.size() == 1 and str(restored_companion.get("id", "")) == selected_companion and int(restored_companion.get("bond_xp", 0)) == 4 and int(restored_companion.get("evolution_stage", 0)) == 1 and bool(restored_companion.get("bond_charm_equipped", false)) and bool(restored_companion.get("ability_unlocked", false)) and restored_wild_ids == saved_wild_ids, "A v26 save should retain creature identity, level progress, evolution, equipment and unique wildlife IDs."):
		return
	var dynamic_wildlife_restored := true
	for saved_id_variant in saved_wild_ids:
		var saved_id := str(saved_id_variant)
		var expected_state: Dictionary = expected_wild_states[saved_id]
		var restored_creature: Dictionary = probe_wildlife[saved_id]
		if restored_creature.get("position", Vector2.ZERO) != expected_state["position"] or restored_creature.get("target_position", Vector2.ZERO) != expected_state["target_position"] or str(restored_creature.get("state", "")) != str(expected_state["state"]) or int(restored_creature.get("health", 0)) != int(expected_state["health"]):
			dynamic_wildlife_restored = false
			break
	if not _expect(dynamic_wildlife_restored, "A 0.4 save should retain wildlife movement state, health and positions."):
		return
	if not _expect(bool(restored_battle.get("active", false)) and int(restored_inventory.get("bio_capsule", 0)) == 1 and int(restored_inventory.get("bond_tonic", 0)) == 1 and restored_battle.get("companion_position", Vector2.ZERO) == expected_companion_position and restored_battle.get("wild_position", Vector2.ZERO) == expected_wild_position and int(restored_battle.get("companion_hp", 0)) == expected_companion_hp and int(restored_battle.get("wild_hp", 0)) == expected_wild_hp and is_equal_approx(float(restored_battle.get("tonic_cooldown", 0.0)), 3.5), "A v26 save should restore the active battle, tonic inventory and cooldown."):
		return
	var current_save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(current_save_file != null, "Could not read the current v26 save for the migration check."):
		return
	var legacy_v7: Variant = JSON.parse_string(current_save_file.get_as_text())
	current_save_file.close()
	if not _expect(legacy_v7 is Dictionary and int(legacy_v7.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The current creature save should use version 31."):
		return
	legacy_v7["save_version"] = 7
	var legacy_inventory: Dictionary = legacy_v7.get("inventory", {}).duplicate(true)
	legacy_inventory.erase("credits")
	legacy_inventory.erase("bond_charm")
	legacy_inventory.erase("bond_tonic")
	legacy_v7["inventory"] = legacy_inventory
	var legacy_catalog: Array = legacy_v7.get("creature_catalog", [])
	for legacy_companion_variant in legacy_catalog:
		if legacy_companion_variant is Dictionary:
			legacy_companion_variant["bond_xp"] = CREATURE_BOND_SKILL_THRESHOLD
			legacy_companion_variant.erase("evolution_stage")
			legacy_companion_variant.erase("bond_charm_equipped")
	legacy_v7["creature_catalog"] = legacy_catalog
	var legacy_battle: Dictionary = legacy_v7.get("creature_battle", {}).duplicate(true)
	legacy_battle.erase("tonic_cooldown")
	legacy_v7["creature_battle"] = legacy_battle
	var legacy_v7_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_v7_file != null, "Could not write the version-7 creature migration fixture."):
		return
	legacy_v7_file.store_string(JSON.stringify(legacy_v7))
	legacy_v7_file.close()
	dungeon_probe.call("_load_game")
	creature_catalog = dungeon_probe.get("creature_catalog")
	probe_inventory = dungeon_probe.get("inventory")
	restored_battle = dungeon_probe.get("creature_battle")
	var migrated_v7_companion: Dictionary = creature_catalog[0] if not creature_catalog.is_empty() else {}
	if not _expect(bool(restored_battle.get("active", false)) and int(restored_battle.get("tonic_cooldown", 0)) == 0 and int(probe_inventory.get("bond_charm", -1)) == 0 and int(probe_inventory.get("bond_tonic", -1)) == 0 and int(migrated_v7_companion.get("bond_xp", 0)) == 2 and bool(migrated_v7_companion.get("ability_unlocked", false)) and int(migrated_v7_companion.get("evolution_stage", -1)) == 0 and not bool(migrated_v7_companion.get("bond_charm_equipped", true)), "A v7 save should preserve its active battle and default new items, gear and cooldown safely."):
		return
	var legacy_base_stats: Dictionary = dungeon_probe.call("_creature_template_stats", "grazer", 17)
	var legacy_companion := {"id": "legacy-evolved", "template": "grazer", "species_seed": 17, "bond_xp": 4, "health": int(legacy_base_stats["max_health"]), "max_health": int(legacy_base_stats["max_health"])}
	var evolved_legacy_companion: Dictionary = dungeon_probe.call("_deserialize_companion", legacy_companion)
	var reloaded_evolved_companion: Dictionary = dungeon_probe.call("_deserialize_companion", dungeon_probe.call("_serialize_companion", evolved_legacy_companion))
	if not _expect(int(evolved_legacy_companion.get("evolution_stage", 0)) == 1 and int(evolved_legacy_companion.get("max_health", 0)) == int(legacy_base_stats["max_health"]) + 2 and int(reloaded_evolved_companion.get("max_health", 0)) == int(evolved_legacy_companion.get("max_health", 0)) and int(reloaded_evolved_companion.get("evolution_stage", 0)) == 1, "Migrating an old level-3 companion should grant its evolution only once."):
		return
	var version_3_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(version_3_file != null, "Could not read the 0.4 save fixture for version-3 migration."):
		return
	var version_3_payload: Variant = JSON.parse_string(version_3_file.get_as_text())
	version_3_file.close()
	if not _expect(version_3_payload is Dictionary, "The 0.4 save fixture should remain valid JSON."):
		return
	version_3_payload["save_version"] = 3
	version_3_payload.erase("wild_creatures")
	version_3_payload.erase("creature_catalog")
	version_3_payload.erase("selected_companion_id")
	version_3_payload.erase("creature_battle")
	var version_3_inventory: Dictionary = version_3_payload.get("inventory", {})
	version_3_inventory.erase("credits")
	version_3_inventory.erase("bio_capsule")
	version_3_payload["inventory"] = version_3_inventory
	var version_3_save := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(version_3_save != null, "Could not create a version-3 wildlife migration fixture."):
		return
	version_3_save.store_string(JSON.stringify(version_3_payload))
	version_3_save.close()
	dungeon_probe.call("_load_game")
	var migrated_catalog: Array = dungeon_probe.get("creature_catalog")
	var migrated_wildlife: Dictionary = dungeon_probe.get("wild_creatures")
	var migrated_inventory: Dictionary = dungeon_probe.get("inventory")
	if not _expect(migrated_catalog.is_empty() and migrated_wildlife.size() == 7 and int(migrated_inventory.get("bio_capsule", -1)) == 0, "A 0.3 save should migrate to a seeded ecosystem with an empty collection."):
		return

	dungeon_probe.set("world_seed", 45123)
	dungeon_probe.call("_generate_world")
	var first_village_id := str(dungeon_probe.get("village_id"))
	var first_village_name := str(dungeon_probe.get("village_name"))
	var first_layout_id := int(dungeon_probe.get("village_layout_id"))
	var village_probe: Dictionary = dungeon_probe.get("villagers")
	var first_villager_names: Dictionary = {}
	var first_species_by_role: Dictionary = {}
	var unique_species_ids: Dictionary = {}
	for villager_id in village_probe:
		var villager: Dictionary = village_probe[villager_id]
		first_villager_names[villager_id] = str(villager.get("name", ""))
		var species_id := str(villager.get("species_id", ""))
		var species_name := str(villager.get("species_name", ""))
		var species_palette := int(villager.get("species_palette", -1))
		var species_form := str(villager.get("species_form", ""))
		var species_snapshot := [int(villager.get("species_seed", 0)), species_id, species_name, species_palette, species_form]
		first_species_by_role[str(villager.get("role", ""))] = species_snapshot
		if not _expect(not species_id.is_empty() and not species_id.begins_with("resident_") and not species_name.is_empty() and int(villager.get("species_seed", 0)) != 0 and species_palette >= 0 and species_palette < 8 and ["long_ears", "horns", "crest", "frills"].has(species_form) and villager.get("species_color", Color()) is Color, "Each intelligent resident should receive a generated species ID, name, palette and form."):
			return
		if not _expect(not unique_species_ids.has(species_id), "Each resident in a village should have a distinct catalog identity."):
			return
		unique_species_ids[species_id] = true
	if not _expect(village_probe.size() == 4, "Each generated village should have four residents."):
		return
	dungeon_probe.call("_generate_world")
	village_probe = dungeon_probe.get("villagers")
	var village_is_deterministic := str(dungeon_probe.get("village_id")) == first_village_id and str(dungeon_probe.get("village_name")) == first_village_name and int(dungeon_probe.get("village_layout_id")) == first_layout_id
	for villager_id in village_probe:
		if str(village_probe[villager_id].get("name", "")) != str(first_villager_names.get(villager_id, "")):
			village_is_deterministic = false
		var villager: Dictionary = village_probe[villager_id]
		var role := str(villager.get("role", ""))
		var species_snapshot := [int(villager.get("species_seed", 0)), str(villager.get("species_id", "")), str(villager.get("species_name", "")), int(villager.get("species_palette", -1)), str(villager.get("species_form", ""))]
		if species_snapshot != first_species_by_role.get(role, []):
			village_is_deterministic = false
	if not _expect(village_is_deterministic, "Village identity, layout and resident names should be stable for a seed."):
		return
	var hud_villager_id := str(village_probe.keys()[0])
	var hud_villager: Dictionary = village_probe[hud_villager_id]
	var species_hud_player: Node2D = dungeon_probe.get_node("Player")
	species_hud_player.global_position = hud_villager.get("position", Vector2.ZERO)
	dungeon_probe.call("_refresh_hud")
	var village_hud: Label = dungeon_probe.get("hud_label")
	var hud_role_name := str(dungeon_probe.call("_villager_role_name", str(hud_villager.get("role", ""))))
	if not _expect(village_hud != null and village_hud.text.contains(str(hud_villager.get("species_name", ""))) and village_hud.text.contains(hud_role_name), "The nearby villager HUD should show the generated species name and profession."):
		return
	dungeon_probe.set("world_seed", 45124)
	dungeon_probe.call("_generate_world")
	village_probe = dungeon_probe.get("villagers")
	var new_seed_species_differ := true
	for villager in village_probe.values():
		var role := str(villager.get("role", ""))
		var species_snapshot: Array = first_species_by_role.get(role, [])
		if species_snapshot.size() >= 2 and str(villager.get("species_id", "")) == str(species_snapshot[1]):
			new_seed_species_differ = false
	if not _expect(new_seed_species_differ, "Changing the world seed should produce new intelligent species identities."):
		return
	dungeon_probe.set("world_seed", 45123)
	dungeon_probe.call("_generate_world")
	village_probe = dungeon_probe.get("villagers")
	if not _expect(str(dungeon_probe.call("_village_phase_for_clock", 0.0)) == "home" and str(dungeon_probe.call("_village_phase_for_clock", 60.0)) == "work" and str(dungeon_probe.call("_village_phase_for_clock", 190.0)) == "gathering" and str(dungeon_probe.call("_village_phase_for_clock", 230.0)) == "home", "The compressed village day should have distinct home, work and gathering phases."):
		return
	dungeon_probe.set("world_clock", 0.0)
	dungeon_probe.call("_advance_village", 60.0)
	village_probe = dungeon_probe.get("villagers")
	var routine_farmer_id := ""
	for villager_id in village_probe:
		if str(village_probe[villager_id].get("role", "")) == "farmer":
			routine_farmer_id = str(villager_id)
	var routine_farmer: Dictionary = village_probe[routine_farmer_id]
	if not _expect(str(routine_farmer.get("routine_phase", "")) == "work" and routine_farmer.get("target_position", Vector2.ZERO) == routine_farmer.get("work_position", Vector2.ONE), "Residents should leave home for their assigned workplace during the work phase."):
		return
	dungeon_probe.call("_advance_village", 132.0)
	village_probe = dungeon_probe.get("villagers")
	routine_farmer = village_probe[routine_farmer_id]
	if not _expect(str(routine_farmer.get("routine_phase", "")) == "gathering" and routine_farmer.get("target_position", Vector2.ZERO) == routine_farmer.get("social_position", Vector2.ONE), "Residents should go to their own village meeting spots during gathering time."):
		return
	dungeon_probe.call("_advance_village", 42.0)
	village_probe = dungeon_probe.get("villagers")
	routine_farmer = village_probe[routine_farmer_id]
	if not _expect(str(routine_farmer.get("routine_phase", "")) == "home" and routine_farmer.get("target_position", Vector2.ZERO) == routine_farmer.get("home_position", Vector2.ONE), "Residents should return to their homes at the end of the daily routine."):
		return
	var farmer_id := ""
	var blacksmith_id := ""
	var scout_id := ""
	for villager_id in village_probe:
		var villager: Dictionary = village_probe[villager_id]
		match str(villager.get("role", "")):
			"farmer":
				farmer_id = str(villager_id)
			"blacksmith":
				blacksmith_id = str(villager_id)
			"scout":
				scout_id = str(villager_id)
	if not _expect(not farmer_id.is_empty() and not blacksmith_id.is_empty() and not scout_id.is_empty(), "The seeded village should include a farmer, blacksmith and scout."):
		return
	var village_player: Node2D = dungeon_probe.get_node("Player")
	var farmer: Dictionary = village_probe[farmer_id]
	village_player.position = farmer.get("position", Vector2.ZERO)
	dungeon_probe.set("inventory", {"wood": 4, "stone": 4, "copper_ore": 0, "carbon_ore": 0, "iron_ore": 0, "copper_plate": 0, "iron_plate": 4, "copper_wire": 0, "circuit": 0, "bio_capsule": 0})
	dungeon_probe.call("_interact_villager")
	if not _expect(str((dungeon_probe.get("villagers") as Dictionary)[farmer_id].get("request_state", "")) == "accepted", "Talking to a farmer should accept its seeded request."):
		return
	dungeon_probe.call("_interact_villager")
	var village_inventory: Dictionary = dungeon_probe.get("inventory")
	village_probe = dungeon_probe.get("villagers")
	farmer = village_probe[farmer_id]
	if not _expect(str(farmer.get("request_state", "")) == "complete" and int(farmer.get("relationship", 0)) == 20 and int(dungeon_probe.get("village_reputation")) == 10 and int(village_inventory.get("wood", 0)) == 1 and int(village_inventory.get("bio_capsule", 0)) == 1, "Completing a resident request should consume the requested items once and grant relationship, reputation and a useful reward."):
		return
	dungeon_probe.call("_interact_villager")
	if not _expect(int((dungeon_probe.get("inventory") as Dictionary).get("bio_capsule", 0)) == 1, "Repeating a completed request must not duplicate its reward."):
		return
	var blacksmith: Dictionary = village_probe[blacksmith_id]
	village_player.position = blacksmith.get("position", Vector2.ZERO)
	dungeon_probe.call("_interact_villager")
	dungeon_probe.call("_interact_villager")
	village_probe = dungeon_probe.get("villagers")
	blacksmith = village_probe[blacksmith_id]
	if not _expect(str(blacksmith.get("request_state", "")) == "complete" and int(dungeon_probe.get("village_reputation")) == 20 and int((dungeon_probe.get("inventory") as Dictionary).get("iron_plate", 0)) == 2, "The blacksmith request should establish the service reputation and relationship thresholds."):
		return
	dungeon_probe.set("village_reputation", 19)
	dungeon_probe.call("_interact_villager")
	if not _expect(not bool(dungeon_probe.get("blacksmith_upgrade_used")) and int((dungeon_probe.get("inventory") as Dictionary).get("iron_plate", 0)) == 2, "The blacksmith must deny its upgrade below the village reputation threshold without consuming materials."):
		return
	dungeon_probe.set("village_reputation", 20)
	blacksmith["relationship"] = 14
	village_probe[blacksmith_id] = blacksmith
	dungeon_probe.set("villagers", village_probe)
	dungeon_probe.call("_interact_villager")
	if not _expect(not bool(dungeon_probe.get("blacksmith_upgrade_used")) and int((dungeon_probe.get("inventory") as Dictionary).get("iron_plate", 0)) == 2, "The blacksmith must also deny the upgrade below the personal relationship threshold."):
		return
	blacksmith["relationship"] = 20
	village_probe[blacksmith_id] = blacksmith
	dungeon_probe.set("villagers", village_probe)
	dungeon_probe.call("_interact_villager")
	if not _expect(bool(dungeon_probe.get("blacksmith_upgrade_used")) and int(dungeon_probe.get("melee_damage_bonus")) == 1 and int((dungeon_probe.get("inventory") as Dictionary).get("iron_plate", 0)) == 0, "The blacksmith should trade two iron plates for one persistent melee damage upgrade."):
		return
	var scout: Dictionary = village_probe[scout_id]
	village_player.position = scout.get("position", Vector2.ZERO)
	dungeon_probe.call("_intimidate_nearest_villager")
	village_probe = dungeon_probe.get("villagers")
	scout = village_probe[scout_id]
	if not _expect(int(scout.get("relationship", 0)) == -20 and bool(scout.get("hostile", false)) and str(scout.get("request_state", "")) == "abandoned" and int(dungeon_probe.get("village_reputation")) == 15, "Intimidation should permanently damage the relationship, abandon the request and lower village reputation."):
		return
	dungeon_probe.set("world_clock", 123.25)
	var saved_blacksmith: Dictionary = village_probe[blacksmith_id]
	saved_blacksmith["position"] = saved_blacksmith.get("work_position", Vector2.ZERO)
	village_probe[blacksmith_id] = saved_blacksmith
	dungeon_probe.set("villagers", village_probe)
	dungeon_probe.call("_save_game")
	dungeon_probe.set("world_seed", 88888)
	dungeon_probe.set("world_clock", 0.0)
	dungeon_probe.set("village_reputation", -80)
	dungeon_probe.set("villagers", {})
	dungeon_probe.set("blacksmith_upgrade_used", false)
	dungeon_probe.set("melee_damage_bonus", 0)
	dungeon_probe.call("_load_game")
	village_probe = dungeon_probe.get("villagers")
	blacksmith = village_probe[blacksmith_id]
	scout = village_probe[scout_id]
	if not _expect(int(dungeon_probe.get("world_seed")) == 45123 and is_equal_approx(float(dungeon_probe.get("world_clock")), 123.25) and int(dungeon_probe.get("village_reputation")) == 15 and str(blacksmith.get("request_state", "")) == "complete" and Vector2(blacksmith.get("position", Vector2.ZERO)) == Vector2(blacksmith.get("work_position", Vector2.ZERO)) and bool(scout.get("hostile", false)) and bool(dungeon_probe.get("blacksmith_upgrade_used")) and int(dungeon_probe.get("melee_damage_bonus")) == 1, "A version-5 save should restore the day clock, village, NPC relationships/requests and blacksmith upgrade."):
		return
	var version_4_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(version_4_file != null, "Could not read the version-5 village save for migration testing."):
		return
	var version_4_payload: Variant = JSON.parse_string(version_4_file.get_as_text())
	version_4_file.close()
	if not _expect(version_4_payload is Dictionary, "The version-5 save should remain valid JSON."):
		return
	version_4_payload["save_version"] = 4
	var version_4_inventory: Dictionary = version_4_payload.get("inventory", {}).duplicate(true)
	version_4_inventory.erase("credits")
	version_4_payload["inventory"] = version_4_inventory
	for village_field in ["village_id", "village_name", "village_center", "village_layout_id", "village_reputation", "world_clock", "villagers", "blacksmith_upgrade_used", "melee_damage_bonus"]:
		version_4_payload.erase(village_field)
	var old_village_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(old_village_file != null, "Could not write the version-4 save fixture."):
		return
	old_village_file.store_string(JSON.stringify(version_4_payload))
	old_village_file.close()
	dungeon_probe.call("_load_game")
	village_probe = dungeon_probe.get("villagers")
	if not _expect(village_probe.size() == 4 and int(dungeon_probe.get("village_reputation")) == 0 and is_equal_approx(float(dungeon_probe.get("world_clock")), 0.0) and int(dungeon_probe.get("melee_damage_bonus")) == 0 and not bool(dungeon_probe.get("blacksmith_upgrade_used")), "A version-4 save should keep its world and receive a neutral, deterministic village."):
		return
	var bonus_creature: Dictionary = (dungeon_probe.get("wild_creatures") as Dictionary).values()[0]
	bonus_creature["position"] = village_player.position + Vector2(48.0, 0.0)
	bonus_creature["health"] = 3
	bonus_creature["max_health"] = 3
	bonus_creature["state"] = "roaming"
	var bonus_wildlife: Dictionary = dungeon_probe.get("wild_creatures")
	bonus_wildlife[str(bonus_creature.get("id", ""))] = bonus_creature
	dungeon_probe.set("wild_creatures", bonus_wildlife)
	village_player.look_direction = Vector2.RIGHT
	dungeon_probe.set("attack_cooldown", 0.0)
	dungeon_probe.set("melee_damage_bonus", 1)
	dungeon_probe.call("_attack_nearest_wild_creature")
	bonus_wildlife = dungeon_probe.get("wild_creatures")
	bonus_creature = bonus_wildlife[str(bonus_creature.get("id", ""))]
	if not _expect(int(bonus_creature.get("health", 0)) == 1, "The blacksmith upgrade should make the player's creature attack deal one additional damage."):
		return
	if not _verify_city_defense(dungeon_probe):
		return
	if not _verify_vehicle(dungeon_probe):
		return
	if not _verify_villager_employment(dungeon_probe):
		return
	if not _verify_farming(dungeon_probe):
		return
	if not _verify_farmer_employment(dungeon_probe):
		return
	if not _verify_local_market(dungeon_probe):
		return
	if not _verify_oil_industry(dungeon_probe):
		return
	if not _verify_power_grid(dungeon_probe):
		return
	if not _verify_fuel_belt_logistics(dungeon_probe):
		return
	if not _verify_electric_drilling(dungeon_probe):
		return
	if not _verify_copper_wire_mill(dungeon_probe):
		return
	if not _verify_wire_output_logistics(dungeon_probe):
		return
	if not _verify_circuit_assembler(dungeon_probe):
		return
	if not _verify_circuit_assembler_belt_output(dungeon_probe):
		return
	if not _verify_nickel_wire_and_circuit(dungeon_probe):
		return
	if not _verify_storage_depot(dungeon_probe):
		return
	if not _verify_storage_depot_output(dungeon_probe):
		return
	if not _verify_storage_depot_output_filter(dungeon_probe):
		return
	if not _verify_rail_train(dungeon_probe):
		return
	if not _verify_belt_splitter(dungeon_probe):
		return
	if not _verify_belt_merger(dungeon_probe):
		return
	if not _verify_belt_merger_priority(dungeon_probe):
		return
	if not _verify_belt_splitter_filter(dungeon_probe):
		return
	if not _verify_fast_belt(dungeon_probe):
		return
	if not _verify_belt_crossing(dungeon_probe):
		return
	if not _verify_smelter_steel_alloy(dungeon_probe):
		return
	if not _verify_smelter_recipe_modes(dungeon_probe):
		return
	if not _verify_nichrome_alloy(dungeon_probe):
		return
	if not _verify_bronze_locomotive(dungeon_probe):
		return
	if not _verify_lava_foundations(dungeon_probe):
		return
	if not _verify_environmental_heaters(dungeon_probe):
		return
	if not _verify_orbital_survey(dungeon_probe):
		return
	if not _verify_silicon_save_migration(dungeon_probe):
		return
	if not _verify_aluminum_save_migration(dungeon_probe):
		return
	if not _verify_periodic_catalog(dungeon_probe):
		return
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	(game.get("raid_alarm_player") as AudioStreamPlayer).stop()
	(dungeon_probe.get("raid_alarm_player") as AudioStreamPlayer).stop()
	game.queue_free()
	dungeon_probe.queue_free()
	await process_frame
	print("Gameplay check passed: orbital survey launch, full-planet view, frozen and volcanic biomes, environmental heaters, lava foundations, rail route validation, depot freight, fuel, locomotive materials, save migrations, smelter recipes, steel, nichrome and bronze alloys, silicon, aluminum and nickel chains, oil and power networks, fuel-belt logistics, electric drilling, wire milling, mixed-wire circuit assembly, storage depots, filtered splitter, belt merger priorities, crossing belts, fast belts, cave combat, wildlife, creatures, village defense, employment, farming and local market.")
	quit(0)


func _build_line(game: Node, deposit_cell: Vector2i) -> bool:
	var player: Node2D = game.get_node("Player")
	player.position = Vector2(float(deposit_cell.x) * TILE_SIZE + TILE_SIZE * 0.5, float(deposit_cell.y) * TILE_SIZE + TILE_SIZE * 0.5)
	game.set("direction_index", 0)
	game.set("selected_building", "drill")
	game.call("_place_building", deposit_cell)
	game.set("selected_building", "belt")
	game.call("_place_building", deposit_cell + Vector2i(1, 0))
	game.set("selected_building", "smelter")
	game.call("_place_building", deposit_cell + Vector2i(2, 0))
	var buildings: Dictionary = game.get("buildings")
	return buildings.has(deposit_cell) and buildings.has(deposit_cell + Vector2i(1, 0)) and buildings.has(deposit_cell + Vector2i(2, 0))


func _wait_for_count(game: Node, item: String, target: int, max_ticks: int) -> bool:
	for _tick in range(max_ticks):
		game.call("_advance_factory", 0.1)
		var inventory: Dictionary = game.get("inventory")
		if int(inventory.get(item, 0)) >= target:
			return true
		await process_frame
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


func _verify_villager_employment(game: Node) -> bool:
	game.set("world_seed", 75210)
	game.call("_generate_world")
	game.set("current_layer", "surface")
	var player: Node2D = game.get_node("Player")
	var villagers: Dictionary = game.get("villagers")
	var blacksmith_id := ""
	for villager_id in villagers:
		if str(villagers[villager_id].get("role", "")) == "blacksmith":
			blacksmith_id = str(villager_id)
			break
	if not _expect(not blacksmith_id.is_empty(), "The employment test needs the seeded blacksmith."):
		return false
	var blacksmith: Dictionary = villagers[blacksmith_id]
	player.position = blacksmith.get("position", Vector2.ZERO)
	var hire_event := InputEventKey.new()
	hire_event.keycode = KEY_P
	hire_event.pressed = true
	game.call("_input", hire_event)
	villagers = game.get("villagers")
	blacksmith = villagers[blacksmith_id]
	if not _expect(blacksmith.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1), "P must not hire the blacksmith before his request is complete."):
		return false
	var inventory: Dictionary = game.get("inventory")
	inventory["iron_plate"] = 2
	game.set("inventory", inventory)
	game.call("_interact_villager")
	game.call("_interact_villager")
	villagers = game.get("villagers")
	blacksmith = villagers[blacksmith_id]
	if not _expect(str(blacksmith.get("request_state", "")) == "complete" and int(blacksmith.get("relationship", 0)) == 20, "Completing the blacksmith request must unlock the cooperative employment contract."):
		return false
	game.call("_toggle_villager_work_contract")
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(blacksmith.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1) and str(game.get("status_message")).contains("Construa uma fundidora"), "The blacksmith should explain that a nearby free smelter is required."):
		return false
	var work_position: Vector2 = blacksmith.get("work_position", blacksmith.get("position", Vector2.ZERO))
	var origin_cell: Vector2i = game.call("_world_to_cell", work_position)
	var terrain: Dictionary = game.get("terrain")
	var biomes: Dictionary = game.get("biomes")
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	var village_buildings: Dictionary = game.get("village_buildings")
	var city_buildings: Dictionary = game.get("city_buildings")
	var smelter_cell := Vector2i(-1, -1)
	var nearest_distance := TILE_SIZE * 10.0 + 1.0
	for y_offset in range(-8, 9):
		for x_offset in range(-8, 9):
			var candidate := origin_cell + Vector2i(x_offset, y_offset)
			if candidate.x < 1 or candidate.y < 1 or candidate.x >= 79 or candidate.y >= 79:
				continue
			if int(terrain.get(candidate, 0)) != 0 or str(biomes.get(candidate, "")) == BIOME_FROZEN or resources.has(candidate) or buildings.has(candidate) or village_buildings.has(candidate) or city_buildings.has(candidate):
				continue
			var distance := work_position.distance_to(Vector2(game.call("_cell_center", candidate)))
			if distance <= TILE_SIZE * 10.0 and distance < nearest_distance:
				smelter_cell = candidate
				nearest_distance = distance
	if not _expect(smelter_cell.x >= 0, "Could not find an open cell for the employment test smelter."):
		return false
	buildings[smelter_cell] = {"kind": "smelter", "direction": 0, "cargo": "", "ore_buffer": {}, "timer": 0.0}
	game.set("buildings", buildings)
	player.position = blacksmith.get("position", Vector2.ZERO)
	game.call("_input", hire_event)
	villagers = game.get("villagers")
	blacksmith = villagers[blacksmith_id]
	if not _expect(blacksmith.get("job_building_cell", Vector2i(-1, -1)) == smelter_cell and bool(game.call("_smelter_has_assigned_worker", smelter_cell)), "P should assign the eligible blacksmith to the closest free smelter."):
		return false
	var worker_target: Vector2 = game.call("_smelter_worker_target", smelter_cell)
	blacksmith["position"] = worker_target
	blacksmith["target_position"] = worker_target
	blacksmith["routine_phase"] = "work"
	blacksmith["routine_state"] = "working"
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	game.set("world_clock", 60.0)
	inventory = game.get("inventory")
	inventory["iron_plate"] = 0
	game.set("inventory", inventory)
	buildings = game.get("buildings")
	var smelter: Dictionary = buildings[smelter_cell]
	smelter["ore_buffer"] = {"iron_ore": 1}
	smelter["timer"] = 0.0
	buildings[smelter_cell] = smelter
	var second_smelter_cell := smelter_cell + Vector2i(2, 0)
	buildings[second_smelter_cell] = {"kind": "smelter", "direction": 0, "cargo": "", "ore_buffer": {"iron_ore": 1}, "timer": 0.0}
	game.set("buildings", buildings)
	game.call("_advance_factory", 1.5)
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	var unassigned_smelter: Dictionary = buildings[second_smelter_cell]
	if not _expect(int(inventory.get("iron_plate", 0)) == 1 and buildings[smelter_cell].get("ore_buffer", {}).is_empty() and int(unassigned_smelter.get("ore_buffer", {}).get("iron_ore", 0)) == 1 and is_equal_approx(float(unassigned_smelter.get("timer", 0.0)), 1.5), "The worker should produce exactly one item at its assigned smelter and leave the other smelter at normal speed."):
		return false
	buildings.erase(second_smelter_cell)
	game.set("buildings", buildings)
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	blacksmith["position"] = worker_target + Vector2(12.0, 0.0)
	villagers = game.get("villagers")
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	buildings = game.get("buildings")
	smelter = buildings[smelter_cell]
	smelter["ore_buffer"] = {"iron_ore": 1}
	smelter["timer"] = 0.0
	buildings[smelter_cell] = smelter
	game.set("buildings", buildings)
	game.call("_advance_factory", 1.5)
	if not _expect(int((game.get("inventory") as Dictionary).get("iron_plate", 0)) == 1 and is_equal_approx(float((game.get("buildings") as Dictionary)[smelter_cell].get("timer", 0.0)), 1.5), "The production bonus must pause when the worker is away from the assigned post."):
		return false
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	blacksmith["position"] = worker_target
	blacksmith["threatened"] = true
	blacksmith["sheltering"] = true
	villagers = game.get("villagers")
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	if not _expect((game.call("_active_smelter_worker", smelter_cell) as Dictionary).is_empty(), "A threatened or sheltering resident must not operate the factory."):
		return false
	blacksmith["threatened"] = false
	blacksmith["sheltering"] = false
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	game.set("world_clock", 0.0)
	if not _expect((game.call("_active_smelter_worker", smelter_cell) as Dictionary).is_empty(), "The worker bonus must pause outside the village work schedule."):
		return false
	game.set("world_clock", 60.0)
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	blacksmith["hostile"] = true
	villagers = game.get("villagers")
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	if not _expect((game.call("_active_smelter_worker", smelter_cell) as Dictionary).is_empty(), "A hostile blacksmith must not receive an active production contract."):
		return false
	blacksmith["hostile"] = false
	villagers = game.get("villagers")
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	var companion_row := {"id": "employment-companion", "template": "grazer", "species_seed": 17, "bond_xp": 2}
	var migration_companion: Dictionary = game.call("_deserialize_companion", companion_row)
	var employment_catalog: Array[Dictionary] = [migration_companion]
	game.set("creature_catalog", employment_catalog)
	game.set("selected_companion_id", "employment-companion")
	game.set("vehicle_state", {"exists": true, "position": game.call("_cell_center", smelter_cell + Vector2i(0, 3)), "fuel": 2, "fuel_timer": 12.0, "mounted": false})
	if not _expect(not migration_companion.is_empty() and (game.get("creature_catalog") as Array).size() == 1, "The v8 migration fixture needs a valid catalog companion before it is saved; got empty=%s, catalog size=%d." % [str(migration_companion.is_empty()), (game.get("creature_catalog") as Array).size()]):
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the current v26 employment save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "Villager employment should be stored in save version 31."):
		return false
	var saved_companion_rows: Array = saved_payload.get("creature_catalog", [])
	if not _expect(saved_companion_rows.size() == 1 and str(saved_companion_rows[0].get("id", "")) == "employment-companion", "The v9 fixture should persist its companion catalog row."):
		return false
	var saved_worker_row: Dictionary = {}
	for row_variant in saved_payload.get("villagers", []):
		if row_variant is Dictionary and str(row_variant.get("id", "")) == blacksmith_id:
			saved_worker_row = row_variant
			break
	var saved_job: Array = saved_worker_row.get("job_building_cell", [])
	if not _expect(saved_job.size() == 2 and int(saved_job[0]) == smelter_cell.x and int(saved_job[1]) == smelter_cell.y, "The v26 save should record the worker's assigned smelter cell."):
		return false
	var saved_species_identity := [int(saved_worker_row.get("species_seed", 0)), str(saved_worker_row.get("species_id", "")), str(saved_worker_row.get("species_name", "")), int(saved_worker_row.get("species_palette", -1)), str(saved_worker_row.get("species_form", "")), blacksmith.get("species_color", Color())]
	if not _expect(saved_species_identity[0] != 0 and not str(saved_species_identity[1]).is_empty() and not str(saved_species_identity[2]).is_empty() and saved_species_identity[3] >= 0 and not str(saved_species_identity[4]).is_empty(), "A v28 save should persist all generated species identity fields."):
		return false
	game.call("_load_game")
	villagers = game.get("villagers")
	blacksmith = villagers[blacksmith_id]
	var restored_companions: Array = game.get("creature_catalog")
	var restored_vehicle: Dictionary = game.get("vehicle_state")
	var saved_machine_restored := (game.get("buildings") as Dictionary).has(smelter_cell)
	var restored_companion_id := str(restored_companions[0].get("id", "")) if not restored_companions.is_empty() else ""
	var restored_species_identity := [int(blacksmith.get("species_seed", 0)), str(blacksmith.get("species_id", "")), str(blacksmith.get("species_name", "")), int(blacksmith.get("species_palette", -1)), str(blacksmith.get("species_form", "")), blacksmith.get("species_color", Color())]
	if not _expect(blacksmith.get("job_building_cell", Vector2i(-1, -1)) == smelter_cell and saved_machine_restored and restored_companions.size() == 1 and restored_companion_id == "employment-companion" and int(restored_vehicle.get("fuel", 0)) == 2 and restored_species_identity == saved_species_identity, "Loading a v28 save should restore the contract, species identity, machine, companion and vehicle; got %s / %s / %s / %s." % [str(blacksmith.get("job_building_cell", Vector2i(-1, -1))), str(saved_machine_restored), restored_companion_id, str(restored_vehicle)]):
		return false
	var legacy_v27: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v27["save_version"] = 27
	for row_variant in legacy_v27.get("villagers", []):
		if row_variant is Dictionary:
			row_variant["species_id"] = "resident_mosskin" if str(row_variant.get("role", "")) == "farmer" or str(row_variant.get("role", "")) == "trader" else "resident_stonekin"
			for species_field in ["species_seed", "species_name", "species_palette", "species_form"]:
				row_variant.erase(species_field)
	var legacy_v27_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_v27_file != null, "Could not write the v27 intelligent species migration fixture."):
		return false
	legacy_v27_file.store_string(JSON.stringify(legacy_v27))
	legacy_v27_file.close()
	game.call("_load_game")
	villagers = game.get("villagers")
	blacksmith = villagers[blacksmith_id]
	var migrated_species_identity := [int(blacksmith.get("species_seed", 0)), str(blacksmith.get("species_id", "")), str(blacksmith.get("species_name", "")), int(blacksmith.get("species_palette", -1)), str(blacksmith.get("species_form", "")), blacksmith.get("species_color", Color())]
	if not _expect(migrated_species_identity == saved_species_identity and str(blacksmith.get("name", "")) == str(saved_worker_row.get("name", "")) and int(blacksmith.get("relationship", -1)) == int(saved_worker_row.get("relationship", -2)) and str(blacksmith.get("request_state", "")) == str(saved_worker_row.get("request_state", "")) and str(blacksmith.get("routine_phase", "")) == str(saved_worker_row.get("routine_phase", "")) and str(blacksmith.get("routine_state", "")) == str(saved_worker_row.get("routine_state", "")) and blacksmith.get("job_building_cell", Vector2i(-1, -1)) == smelter_cell, "Migrating v27 should replace fixed species IDs while preserving the personal identity, relationship, request, routine and work contract."):
		return false
	var legacy_v8: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v8["save_version"] = 8
	var legacy_v8_inventory: Dictionary = legacy_v8.get("inventory", {}).duplicate(true)
	legacy_v8_inventory.erase("credits")
	legacy_v8_inventory.erase("crop_seed")
	legacy_v8_inventory.erase("field_food")
	legacy_v8["inventory"] = legacy_v8_inventory
	var legacy_v8_buildings: Array = legacy_v8.get("buildings", [])
	for row_variant in legacy_v8_buildings:
		if row_variant is Dictionary:
			row_variant.erase("crop_state")
			row_variant.erase("crop_timer")
	legacy_v8["buildings"] = legacy_v8_buildings
	for row_variant in legacy_v8.get("villagers", []):
		if row_variant is Dictionary:
			row_variant.erase("job_building_cell")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the version-8 employment migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v8))
	legacy_file.close()
	game.call("_load_game")
	villagers = game.get("villagers")
	blacksmith = villagers[blacksmith_id]
	restored_companions = game.get("creature_catalog")
	restored_vehicle = game.get("vehicle_state")
	if not _expect(int(game.get("world_seed")) == 75210 and blacksmith.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1) and str(blacksmith.get("request_state", "")) == "complete" and int(blacksmith.get("relationship", 0)) == 20 and (game.get("buildings") as Dictionary).has(smelter_cell) and restored_companions.size() == 1 and str(restored_companions[0].get("id", "")) == "employment-companion" and int(restored_vehicle.get("fuel", 0)) == 2 and int((game.get("inventory") as Dictionary).get("crop_seed", 0)) == 1, "A v8 save should retain the world, factory, resident relationship, companion and vehicle while leaving new contracts empty and granting one new seed."):
		return false
	player = game.get_node("Player")
	blacksmith["hostile"] = true
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	player.position = blacksmith.get("position", Vector2.ZERO)
	game.call("_toggle_villager_work_contract")
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(blacksmith.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1), "A hostile resident must not accept employment."):
		return false
	blacksmith["hostile"] = false
	villagers = game.get("villagers")
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	game.call("_toggle_villager_work_contract")
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(blacksmith.get("job_building_cell", Vector2i(-1, -1)) == smelter_cell, "An eligible resident should be able to accept a contract after migration."):
		return false
	game.call("_toggle_villager_work_contract")
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(blacksmith.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1), "Pressing P again should dismiss the worker cleanly."):
		return false
	var home_work_position: Vector2 = blacksmith.get("work_position", Vector2.ZERO)
	if not _expect(Vector2(game.call("_villager_phase_target", blacksmith, "work")) == home_work_position, "After dismissal, the villager should return to the normal village work routine."):
		return false
	game.call("_toggle_villager_work_contract")
	game.call("_remove_building", smelter_cell)
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(blacksmith.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1) and not (game.get("buildings") as Dictionary).has(smelter_cell), "Dismantling the assigned smelter should remove the contract without removing the resident."):
		return false
	return true


func _verify_farming(game: Node) -> bool:
	game.set("world_seed", 86190)
	game.call("_generate_world")
	game.set("current_layer", "surface")
	game.set("player_hp", 6)
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(game.get("spawn_cell"))
	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = 12
	inventory["stone"] = 12
	inventory["crop_seed"] = 1
	inventory["field_food"] = 0
	game.set("inventory", inventory)
	var farm_cell := _find_farm_test_cell(game, player.position)
	if not _expect(farm_cell.x >= 0, "Could not find an open grass cell for the farming test."):
		return false
	var selected_farm_event := InputEventKey.new()
	selected_farm_event.keycode = KEY_8
	selected_farm_event.pressed = true
	game.call("_input", selected_farm_event)
	if not _expect(str(game.get("selected_building")) == "farm_plot", "The 8 key should select the farm plot."):
		return false
	var terrain: Dictionary = game.get("terrain")
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	var invalid_cell := farm_cell + Vector2i(1, 0)
	terrain[invalid_cell] = 2
	resources.erase(invalid_cell)
	buildings.erase(invalid_cell)
	var city_buildings: Dictionary = game.get("city_buildings")
	var village_buildings: Dictionary = game.get("village_buildings")
	city_buildings.erase(invalid_cell)
	village_buildings.erase(invalid_cell)
	game.set("terrain", terrain)
	game.set("resources", resources)
	game.set("buildings", buildings)
	game.set("city_buildings", city_buildings)
	game.set("village_buildings", village_buildings)
	player.position = _cell_center(farm_cell)
	inventory = game.get("inventory")
	var wood_before_invalid := int(inventory.get("wood", 0))
	var stone_before_invalid := int(inventory.get("stone", 0))
	game.call("_place_building", invalid_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(invalid_cell) and int((game.get("inventory") as Dictionary).get("wood", 0)) == wood_before_invalid and int((game.get("inventory") as Dictionary).get("stone", 0)) == stone_before_invalid, "A farm plot on rock must be rejected without spending materials."):
		return false
	var no_material_cell := farm_cell + Vector2i(1, 1)
	terrain[no_material_cell] = 0
	resources.erase(no_material_cell)
	buildings.erase(no_material_cell)
	city_buildings.erase(no_material_cell)
	village_buildings.erase(no_material_cell)
	game.set("terrain", terrain)
	game.set("resources", resources)
	game.set("buildings", buildings)
	game.set("city_buildings", city_buildings)
	game.set("village_buildings", village_buildings)
	inventory = game.get("inventory")
	inventory["wood"] = 0
	inventory["stone"] = 0
	game.set("inventory", inventory)
	game.call("_place_building", no_material_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(no_material_cell) and int((game.get("inventory") as Dictionary).get("wood", 0)) == 0 and int((game.get("inventory") as Dictionary).get("stone", 0)) == 0, "A farm plot without enough materials must not be placed or spend partial costs."):
		return false
	inventory = game.get("inventory")
	inventory["wood"] = wood_before_invalid
	inventory["stone"] = stone_before_invalid
	game.set("inventory", inventory)
	game.call("_place_building", farm_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(farm_cell, {}).get("kind", "")) == "farm_plot" and int(inventory.get("wood", 0)) == 10 and int(inventory.get("stone", 0)) == 11, "A farm plot should cost two wood and one stone."):
		return false
	var interact_event := InputEventKey.new()
	interact_event.keycode = KEY_E
	interact_event.pressed = true
	game.call("_input", interact_event)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "growing" and int(inventory.get("crop_seed", -1)) == 0, "E should plant exactly one seed in an empty plot."):
		return false
	game.call("_input", interact_event)
	if not _expect(int((game.get("inventory") as Dictionary).get("crop_seed", -1)) == 0 and int((game.get("inventory") as Dictionary).get("field_food", -1)) == 0, "Checking a growing crop should not consume or produce items."):
		return false
	game.call("_advance_factory", 89.0)
	buildings = game.get("buildings")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "growing" and is_equal_approx(float(buildings[farm_cell].get("crop_timer", 0.0)), 89.0), "A crop must remain unripe until its full growth time has elapsed."):
		return false
	game.call("_advance_factory", 1.0)
	buildings = game.get("buildings")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "ripe" and is_equal_approx(float(buildings[farm_cell].get("crop_timer", 0.0)), 90.0), "The crop should become ripe at 90 seconds."):
		return false
	game.call("_input", interact_event)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "empty" and int(inventory.get("field_food", 0)) == 2 and int(inventory.get("crop_seed", 0)) == 1, "Harvesting should return exactly two food and one renewable seed."):
		return false
	game.set("player_hp", 5)
	var eat_event := InputEventKey.new()
	eat_event.keycode = KEY_N
	eat_event.pressed = true
	game.call("_input", eat_event)
	if not _expect(int(game.get("player_hp")) == 6 and int((game.get("inventory") as Dictionary).get("field_food", 0)) == 1, "N should heal up to two HP and consume one food."):
		return false
	game.call("_input", eat_event)
	if not _expect(int((game.get("inventory") as Dictionary).get("field_food", 0)) == 1, "Eating at full health must preserve food."):
		return false
	game.set("player_hp", 4)
	game.set("creature_battle", {"active": true})
	game.call("_input", eat_event)
	if not _expect(int(game.get("player_hp")) == 4 and int((game.get("inventory") as Dictionary).get("field_food", 0)) == 1, "Food must not be spent during a creature battle."):
		return false
	game.set("creature_battle", {})
	var growing_cell := _find_farm_test_cell(game, player.position)
	if not _expect(growing_cell.x >= 0, "Could not find a second cell to test removal of a growing crop."):
		return false
	buildings = game.get("buildings")
	buildings[growing_cell] = {"kind": "farm_plot", "direction": 0, "cargo": "", "ore_buffer": {}, "timer": 0.0, "crop_state": "growing", "crop_timer": 25.0}
	game.set("buildings", buildings)
	inventory = game.get("inventory")
	inventory["crop_seed"] = 0
	game.set("inventory", inventory)
	player.position = _cell_center(growing_cell)
	game.call("_remove_building", growing_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(growing_cell) and int((game.get("inventory") as Dictionary).get("crop_seed", 0)) == 1, "Dismantling a growing plot should return its planted seed."):
		return false
	var ripe_cell := _find_farm_test_cell(game, player.position)
	if not _expect(ripe_cell.x >= 0, "Could not find a cell to test removal of a ripe crop."):
		return false
	buildings = game.get("buildings")
	buildings[ripe_cell] = {"kind": "farm_plot", "direction": 0, "cargo": "", "ore_buffer": {}, "timer": 0.0, "crop_state": "ripe", "crop_timer": 90.0}
	game.set("buildings", buildings)
	inventory = game.get("inventory")
	inventory["crop_seed"] = 0
	inventory["field_food"] = 0
	game.set("inventory", inventory)
	player.position = _cell_center(ripe_cell)
	game.call("_remove_building", ripe_cell)
	if not _expect(int((game.get("inventory") as Dictionary).get("crop_seed", 0)) == 1 and int((game.get("inventory") as Dictionary).get("field_food", 0)) == 2, "Dismantling a ripe plot should return its pending harvest exactly once."):
		return false
	inventory = game.get("inventory")
	inventory["crop_seed"] = 1
	inventory["field_food"] = 1
	game.set("inventory", inventory)
	player.position = _cell_center(farm_cell)
	game.call("_input", interact_event)
	game.call("_advance_factory", 30.0)
	var blacksmith_id := str(game.get("blacksmith_id"))
	var villagers: Dictionary = game.get("villagers")
	var blacksmith: Dictionary = villagers[blacksmith_id]
	var smelter_cell := _find_farm_test_cell(game, blacksmith.get("work_position", Vector2.ZERO))
	if not _expect(smelter_cell.x >= 0, "Could not find a smelter cell for the v9 migration fixture."):
		return false
	buildings = game.get("buildings")
	buildings[smelter_cell] = {"kind": "smelter", "direction": 0, "cargo": "", "ore_buffer": {}, "timer": 0.0}
	game.set("buildings", buildings)
	blacksmith["request_state"] = "complete"
	blacksmith["relationship"] = 20
	blacksmith["hostile"] = false
	blacksmith["job_building_cell"] = smelter_cell
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	var companion_row := {"id": "farm-migration-companion", "template": "grazer", "species_seed": 23, "bond_xp": 2}
	var migration_companion: Dictionary = game.call("_deserialize_companion", companion_row)
	var migration_catalog: Array[Dictionary] = [migration_companion]
	game.set("creature_catalog", migration_catalog)
	game.set("selected_companion_id", "farm-migration-companion")
	game.set("vehicle_state", {"exists": true, "position": _cell_center(game.get("spawn_cell")), "fuel": 2, "fuel_timer": 12.0, "mounted": false})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the current v26 farm save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "Farming should preserve the current save at v31."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	var saved_plot: Dictionary = buildings.get(farm_cell, {})
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	var restored_companions: Array = game.get("creature_catalog")
	var restored_vehicle: Dictionary = game.get("vehicle_state")
	if not _expect(str(saved_plot.get("crop_state", "")) == "growing" and is_equal_approx(float(saved_plot.get("crop_timer", 0.0)), 30.0) and int((game.get("inventory") as Dictionary).get("field_food", 0)) == 1 and blacksmith.get("job_building_cell", Vector2i(-1, -1)) == smelter_cell and restored_companions.size() == 1 and str(restored_companions[0].get("id", "")) == "farm-migration-companion" and int(restored_vehicle.get("fuel", 0)) == 2, "A v26 save should restore crop progress and retain existing village, factory, companion and vehicle data."):
		return false
	var legacy_v9: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v9["save_version"] = 9
	var legacy_inventory: Dictionary = legacy_v9.get("inventory", {}).duplicate(true)
	legacy_inventory.erase("credits")
	legacy_inventory.erase("crop_seed")
	legacy_inventory.erase("field_food")
	legacy_v9["inventory"] = legacy_inventory
	var legacy_buildings: Array = legacy_v9.get("buildings", [])
	for index in range(legacy_buildings.size() - 1, -1, -1):
		var row: Dictionary = legacy_buildings[index]
		if str(row.get("kind", "")) == "farm_plot":
			legacy_buildings.remove_at(index)
		else:
			row.erase("crop_state")
			row.erase("crop_timer")
	legacy_v9["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the version-9 farming migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v9))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	var migrated_inventory: Dictionary = game.get("inventory")
	restored_companions = game.get("creature_catalog")
	restored_vehicle = game.get("vehicle_state")
	if not _expect(int(migrated_inventory.get("crop_seed", 0)) == 1 and int(migrated_inventory.get("field_food", -1)) == 0 and str(buildings.get(farm_cell, {}).get("kind", "")) != "farm_plot" and buildings.has(smelter_cell) and blacksmith.get("job_building_cell", Vector2i(-1, -1)) == smelter_cell and int(blacksmith.get("relationship", 0)) == 20 and restored_companions.size() == 1 and str(restored_companions[0].get("id", "")) == "farm-migration-companion" and int(restored_vehicle.get("fuel", 0)) == 2, "A v9 save should migrate with one seed and preserve its existing village, factory, companion and vehicle."):
		return false
	return true


func _verify_farmer_employment(game: Node) -> bool:
	game.set("world_seed", 96310)
	game.call("_generate_world")
	game.set("current_layer", "surface")
	game.set("world_clock", 60.0)
	var player: Node2D = game.get_node("Player")
	var villagers: Dictionary = game.get("villagers")
	var farmer_id := ""
	for villager_id_variant in villagers:
		if str(villagers[villager_id_variant].get("role", "")) == "farmer":
			farmer_id = str(villager_id_variant)
			break
	if not _expect(not farmer_id.is_empty(), "The automated farming test needs the seeded farmer."):
		return false
	var farmer: Dictionary = villagers[farmer_id]
	player.position = farmer.get("position", Vector2.ZERO)
	var hire_event := InputEventKey.new()
	hire_event.keycode = KEY_P
	hire_event.pressed = true
	game.call("_input", hire_event)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(farmer.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1) and str(game.get("status_message")).contains("pedido"), "A farmer must complete the social request before accepting a work contract."):
		return false
	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = 3
	inventory["crop_seed"] = 0
	inventory["field_food"] = 0
	game.set("inventory", inventory)
	game.call("_interact_villager")
	game.call("_interact_villager")
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(str(farmer.get("request_state", "")) == "complete" and int(farmer.get("relationship", 0)) == 20, "Completing the farmer's request should unlock cooperative employment."):
		return false
	game.call("_toggle_villager_work_contract")
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(farmer.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1) and str(game.get("status_message")).contains("canteiro"), "The farmer should explain that an accessible nearby plot is required."):
		return false
	var farm_cell := _find_farm_test_cell(game, farmer.get("work_position", Vector2.ZERO))
	if not _expect(farm_cell.x >= 0, "Could not find an open plot cell near the farmer's post."):
		return false
	var buildings: Dictionary = game.get("buildings")
	buildings[farm_cell] = {"kind": "farm_plot", "direction": 0, "cargo": "", "ore_buffer": {}, "timer": 0.0, "crop_state": "empty", "crop_timer": 0.0}
	game.set("buildings", buildings)
	if not _expect((game.call("_farm_plot_worker_target", farm_cell) as Vector2).x >= 0.0, "The selected farmer test plot should have an accessible work position."):
		return false
	var out_of_range_farmer: Dictionary = farmer.duplicate(true)
	out_of_range_farmer["work_position"] = Vector2(farmer.get("work_position", Vector2.ZERO)) + Vector2(TILE_SIZE * 12.0, 0.0)
	if not _expect((game.call("_nearest_free_farm_plot", out_of_range_farmer) as Vector2i).x < 0, "A plot beyond ten tiles should not be eligible for employment."):
		return false
	var terrain: Dictionary = game.get("terrain").duplicate(true)
	var blocked_neighbors: Dictionary = {}
	for offset in [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1)]:
		var neighbor: Vector2i = farm_cell + offset
		blocked_neighbors[neighbor] = int(terrain.get(neighbor, 1))
		terrain[neighbor] = 1
	game.set("terrain", terrain)
	if not _expect((game.call("_farm_plot_worker_target", farm_cell) as Vector2).x < 0.0, "A plot without any walkable adjacent position should be ineligible."):
		return false
	for neighbor_variant in blocked_neighbors:
		terrain[neighbor_variant] = int(blocked_neighbors[neighbor_variant])
	game.set("terrain", terrain)
	player.position = farmer.get("position", Vector2.ZERO)
	game.call("_input", hire_event)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(farmer.get("job_building_cell", Vector2i(-1, -1)) == farm_cell and bool(game.call("_farm_plot_has_assigned_worker", farm_cell)), "P should assign the eligible farmer to the nearby free plot."):
		return false
	if not _expect((game.call("_nearest_free_farm_plot", (game.get("villagers") as Dictionary)[farmer_id]) as Vector2i).x < 0, "An assigned farm plot must not be offered to a second worker."):
		return false
	var worker_target: Vector2 = game.call("_farm_plot_worker_target", farm_cell)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	farmer["position"] = worker_target
	farmer["target_position"] = worker_target
	farmer["routine_phase"] = "work"
	farmer["routine_state"] = "working"
	villagers = game.get("villagers")
	villagers[farmer_id] = farmer
	game.set("villagers", villagers)
	game.set("world_clock", 60.0)
	game.call("_advance_factory", 1.0)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "empty" and int(inventory.get("crop_seed", 0)) == 0, "A farmer without a seed must leave an empty plot untouched."):
		return false
	inventory["crop_seed"] = 1
	game.set("inventory", inventory)
	game.call("_advance_factory", 1.0)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "growing" and is_equal_approx(float(buildings[farm_cell].get("crop_timer", 0.0)), 0.0) and int(inventory.get("crop_seed", 0)) == 0, "A working farmer should plant exactly one available seed."):
		return false
	var plot: Dictionary = buildings[farm_cell]
	plot["crop_state"] = "ripe"
	plot["crop_timer"] = 90.0
	buildings[farm_cell] = plot
	game.set("buildings", buildings)
	game.set("world_clock", 0.0)
	game.call("_advance_factory", 1.0)
	if not _expect(str((game.get("buildings") as Dictionary)[farm_cell].get("crop_state", "")) == "ripe" and int((game.get("inventory") as Dictionary).get("field_food", 0)) == 0, "A farmer must not harvest outside the work schedule."):
		return false
	game.set("world_clock", 60.0)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	farmer["position"] = worker_target + Vector2(20.0, 0.0)
	villagers = game.get("villagers")
	villagers[farmer_id] = farmer
	game.set("villagers", villagers)
	game.call("_advance_factory", 1.0)
	if not _expect(str((game.get("buildings") as Dictionary)[farm_cell].get("crop_state", "")) == "ripe" and int((game.get("inventory") as Dictionary).get("field_food", 0)) == 0, "A farmer away from the work post must not harvest."):
		return false
	farmer["position"] = worker_target
	farmer["threatened"] = true
	villagers[farmer_id] = farmer
	game.set("villagers", villagers)
	game.call("_advance_factory", 1.0)
	if not _expect(int((game.get("inventory") as Dictionary).get("field_food", 0)) == 0, "A threatened farmer must not harvest."):
		return false
	farmer["threatened"] = false
	farmer["hostile"] = true
	villagers[farmer_id] = farmer
	game.set("villagers", villagers)
	game.call("_advance_factory", 1.0)
	if not _expect(int((game.get("inventory") as Dictionary).get("field_food", 0)) == 0, "A hostile farmer must not harvest."):
		return false
	farmer["hostile"] = false
	farmer["sheltering"] = true
	villagers[farmer_id] = farmer
	game.set("villagers", villagers)
	game.call("_advance_factory", 1.0)
	if not _expect(int((game.get("inventory") as Dictionary).get("field_food", 0)) == 0, "A sheltering farmer must not harvest."):
		return false
	farmer["sheltering"] = false
	villagers[farmer_id] = farmer
	game.set("villagers", villagers)
	game.call("_advance_factory", 1.0)
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "empty" and int(inventory.get("field_food", 0)) == 2 and int(inventory.get("crop_seed", 0)) == 1, "A farmer should harvest exactly two food and return one seed once the crop is ripe."):
		return false
	game.call("_advance_factory", 1.0)
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(str(buildings[farm_cell].get("crop_state", "")) == "growing" and int(inventory.get("field_food", 0)) == 2 and int(inventory.get("crop_seed", 0)) == 0, "A worker should replant the returned seed without duplicating the previous harvest."):
		return false
	plot = buildings[farm_cell]
	plot["crop_timer"] = 30.0
	buildings[farm_cell] = plot
	game.set("buildings", buildings)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the current farmer employment save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "Farmer employment should use save version 31."):
		return false
	var saved_farmer_row: Dictionary = {}
	for row_variant in saved_payload.get("villagers", []):
		if row_variant is Dictionary and str(row_variant.get("id", "")) == farmer_id:
			saved_farmer_row = row_variant
			break
	var saved_job: Array = saved_farmer_row.get("job_building_cell", [])
	if not _expect(saved_job.size() == 2 and int(saved_job[0]) == farm_cell.x and int(saved_job[1]) == farm_cell.y, "The current save should persist the farmer's assigned plot."):
		return false
	game.call("_load_game")
	villagers = game.get("villagers")
	farmer = villagers[farmer_id]
	buildings = game.get("buildings")
	plot = buildings.get(farm_cell, {})
	if not _expect(farmer.get("job_building_cell", Vector2i(-1, -1)) == farm_cell and str(plot.get("crop_state", "")) == "growing" and is_equal_approx(float(plot.get("crop_timer", 0.0)), 30.0), "Loading v26 should restore the farmer contract and the current crop's growth."):
		return false
	player.position = farmer.get("position", Vector2.ZERO)
	game.call("_input", hire_event)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(farmer.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1), "P should dismiss the farmer and release the plot."):
		return false
	player.position = farmer.get("position", Vector2.ZERO)
	game.call("_input", hire_event)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(farmer.get("job_building_cell", Vector2i(-1, -1)) == farm_cell, "The farmer should be able to accept an available plot again after dismissal."):
		return false
	player.position = _cell_center(farm_cell)
	game.call("_remove_building", farm_cell)
	farmer = (game.get("villagers") as Dictionary)[farmer_id]
	if not _expect(not (game.get("buildings") as Dictionary).has(farm_cell) and farmer.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1), "Removing an assigned plot should clear its contract without removing the farmer."):
		return false
	return true


func _find_farm_test_cell(game: Node, origin: Vector2) -> Vector2i:
	var origin_cell: Vector2i = game.call("_world_to_cell", origin)
	var terrain: Dictionary = game.get("terrain")
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	var village_buildings: Dictionary = game.get("village_buildings")
	var city_buildings: Dictionary = game.get("city_buildings")
	for radius in range(0, 9):
		for y_offset in range(-radius, radius + 1):
			for x_offset in range(-radius, radius + 1):
				var cell := origin_cell + Vector2i(x_offset, y_offset)
				if cell.x < 1 or cell.y < 1 or cell.x >= 79 or cell.y >= 79:
					continue
				if int(terrain.get(cell, 1)) != 0 or resources.has(cell) or buildings.has(cell) or village_buildings.has(cell) or city_buildings.has(cell):
					continue
				if Vector2(origin).distance_to(_cell_center(cell)) > TILE_SIZE * 6.0:
					continue
				if not str(game.call("_nearest_villager", _cell_center(cell), TILE_SIZE * 1.6)).is_empty():
					continue
				return cell
	return Vector2i(-1, -1)


func _find_vehicle_test_cell(game: Node) -> Vector2i:
	var center: Vector2i = game.get("spawn_cell")
	var city_buildings: Dictionary = game.get("city_buildings")
	var village_buildings: Dictionary = game.get("village_buildings")
	var buildings: Dictionary = game.get("buildings")
	var vehicle_state: Dictionary = game.get("vehicle_state")
	var terrain: Dictionary = game.get("terrain")
	var resources: Dictionary = game.get("resources")
	for y in range(-6, 7):
		for x in range(-6, 7):
			var cell := center + Vector2i(x, y)
			if cell.x < 1 or cell.y < 1 or cell.x >= 79 or cell.y >= 79:
				continue
			if city_buildings.has(cell) or village_buildings.has(cell) or buildings.has(cell):
				continue
			if bool(vehicle_state.get("exists", false)) and Vector2i(game.call("_world_to_cell", vehicle_state.get("position", Vector2.ZERO))) == cell:
				continue
			terrain[cell] = 0
			resources.erase(cell)
			return cell
	return Vector2i(-1, -1)


func _verify_local_market(game: Node) -> bool:
	game.set("world_seed", 67120)
	game.call("_generate_world")
	game.set("current_layer", "surface")
	var player: Node2D = game.get_node("Player")
	var villagers: Dictionary = game.get("villagers")
	var trader_id := ""
	for villager_id in villagers:
		if str(villagers[villager_id].get("role", "")) == "trader":
			trader_id = str(villager_id)
			break
	if not _expect(not trader_id.is_empty(), "The seeded village should include a trader for the local market."):
		return false
	var trader: Dictionary = villagers[trader_id]
	player.position = Vector2(trader.get("position", Vector2.ZERO))
	var inventory: Dictionary = game.get("inventory")
	for item in inventory:
		inventory[item] = 0
	inventory["crop_seed"] = 1
	inventory["credits"] = 0
	game.set("inventory", inventory)
	game.set("market_open", false)
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")) and str(game.get("status_message")).contains("pedido"), "The trader should keep the market closed until the player completes its request."):
		return false
	player.position += Vector2(96.0, 0.0)
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")) and str(game.get("status_message")).contains("perto"), "The local market should require the player to stand near its trader."):
		return false
	player.position = Vector2(trader.get("position", Vector2.ZERO))
	trader["request_state"] = "complete"
	trader["relationship"] = 19
	villagers[trader_id] = trader
	game.set("villagers", villagers)
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")) and str(game.get("status_message")).contains("relação 20"), "The trader should require relationship 20 even if its request is complete."):
		return false
	trader["relationship"] = 20
	trader["threatened"] = true
	villagers[trader_id] = trader
	game.set("villagers", villagers)
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")), "A threatened trader should not open the market."):
		return false
	trader["threatened"] = false
	trader["hostile"] = true
	villagers[trader_id] = trader
	game.set("villagers", villagers)
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")), "A hostile trader should not open the market."):
		return false
	trader["hostile"] = false
	trader["sheltering"] = true
	villagers[trader_id] = trader
	game.set("villagers", villagers)
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")), "A trader sheltering from danger should not open the market."):
		return false
	trader["sheltering"] = false
	villagers[trader_id] = trader
	game.set("villagers", villagers)
	game.set("current_layer", "cave")
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")), "The village market should only be available on the surface."):
		return false
	game.set("current_layer", "surface")
	var market_event := InputEventKey.new()
	market_event.pressed = true
	market_event.keycode = KEY_O
	game.call("_input", market_event)
	if not _expect(bool(game.get("market_open")) and not player.is_processing(), "A trusted nearby trader should open the market and stop player movement."):
		return false
	var clock_before := float(game.get("world_clock"))
	game.call("_process", 3.0)
	if not _expect(is_equal_approx(float(game.get("world_clock")), clock_before), "The simulation should pause while the market is open."):
		return false
	var hud: Label = game.get("hud_label")
	if not _expect(hud.text.contains("Créditos: 0") and hud.text.contains("madeira") and hud.text.contains("Enter trocar 1"), "The market panel should show the balance, offers and keyboard controls."):
		return false
	market_event.keycode = KEY_TAB
	game.call("_input", market_event)
	if not _expect(str(game.get("market_side")) == "sell", "Tab should switch from buying to selling while the market is open."):
		return false
	market_event.keycode = KEY_UP
	game.call("_input", market_event)
	if not _expect(int(game.get("market_selection")) == 6, "The market selection should wrap upward through the expanded offer list."):
		return false
	market_event.keycode = KEY_DOWN
	game.call("_input", market_event)
	if not _expect(int(game.get("market_selection")) == 0, "The market selection should wrap downward through the offer list."):
		return false
	market_event.keycode = KEY_TAB
	game.call("_input", market_event)
	inventory = game.get("inventory")
	inventory["credits"] = 4
	game.set("inventory", inventory)
	market_event.keycode = KEY_ENTER
	game.call("_input", market_event)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("wood", 0)) == 1 and int(inventory.get("credits", -1)) == 0, "Buying one wood should debit exactly four credits and add one item."):
		return false
	inventory["credits"] = 3
	game.set("inventory", inventory)
	game.call("_input", market_event)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("wood", 0)) == 1 and int(inventory.get("credits", -1)) == 3, "An unaffordable purchase should leave the balance and inventory unchanged."):
		return false
	inventory["credits"] = 4
	game.set("inventory", inventory)
	game.set("market_selection", 3)
	game.call("_input", market_event)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("field_food", 0)) == 1 and int(inventory.get("credits", -1)) == 0, "Buying food should cost four credits and add one unit."):
		return false
	market_event.keycode = KEY_TAB
	game.call("_input", market_event)
	market_event.keycode = KEY_ENTER
	game.call("_input", market_event)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("field_food", 0)) == 0 and int(inventory.get("credits", -1)) == 2, "Buying food for four and selling it for two should lose credits, not create an arbitrage loop."):
		return false
	inventory["copper_plate"] = 1
	inventory["circuit"] = 1
	game.set("inventory", inventory)
	game.set("market_selection", 1)
	game.call("_input", market_event)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("copper_plate", 0)) == 0 and int(inventory.get("credits", -1)) == 7, "Selling a copper plate should add five credits and remove exactly one plate."):
		return false
	game.set("market_selection", 3)
	game.call("_input", market_event)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("circuit", 0)) == 0 and int(inventory.get("credits", -1)) == 23, "Selling a circuit should add its listed value and consume one circuit."):
		return false
	market_event.keycode = KEY_ESCAPE
	game.call("_input", market_event)
	if not _expect(not bool(game.get("market_open")) and player.is_processing(), "Escape should close the market and restore player movement."):
		return false
	market_event.keycode = KEY_O
	game.call("_input", market_event)
	game.call("_input", market_event)
	if not _expect(not bool(game.get("market_open")) and player.is_processing(), "O should also toggle the market closed after opening it."):
		return false
	inventory = game.get("inventory")
	inventory["credits"] = 37
	game.set("inventory", inventory)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the local market save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_payload.get("inventory", {}).get("credits", -1)) == 37, "The market balance should persist in save version 31."):
		return false
	game.set("market_open", false)
	game.call("_load_game")
	if not _expect(int((game.get("inventory") as Dictionary).get("credits", -1)) == 37 and not bool(game.get("market_open")), "Loading v26 should restore credits but keep the market interface closed."):
		return false
	var legacy_v10: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v10["save_version"] = 10
	var legacy_inventory: Dictionary = legacy_v10.get("inventory", {}).duplicate(true)
	legacy_inventory.erase("credits")
	legacy_v10["inventory"] = legacy_inventory
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not create a save-version-10 market migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v10))
	legacy_file.close()
	inventory = game.get("inventory")
	inventory["credits"] = 99
	game.set("inventory", inventory)
	game.call("_load_game")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("credits", -1)) == 0 and int(inventory.get("wood", 0)) == int(legacy_inventory.get("wood", 0)) and (game.get("villagers") as Dictionary).size() == 4, "A v10 save without credits should migrate to zero credits without losing inventory or villagers."):
		return false
	var invalid_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	var invalid_inventory: Dictionary = invalid_payload.get("inventory", {}).duplicate(true)
	invalid_inventory["credits"] = -12
	invalid_payload["inventory"] = invalid_inventory
	var invalid_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(invalid_file != null, "Could not create an invalid-credit migration fixture."):
		return false
	invalid_file.store_string(JSON.stringify(invalid_payload))
	invalid_file.close()
	game.call("_load_game")
	if not _expect(int((game.get("inventory") as Dictionary).get("credits", -1)) == 0, "Loading a negative credit balance should clamp it to zero."):
		return false
	return true


func _verify_oil_industry(game: Node) -> bool:
	var test_seed := 93017
	game.set("world_seed", test_seed)
	game.call("_generate_world")
	var first_snapshot := _crude_deposit_snapshot(game)
	if not _expect(not first_snapshot.is_empty(), "A seeded surface should always contain an accessible crude-oil field."):
		return false
	game.call("_generate_world")
	if not _expect(_crude_deposit_snapshot(game) == first_snapshot, "The same seed should reproduce every crude-oil deposit and reserve."):
		return false
	var first_oil_cell := _first_crude_deposit_cell(game)
	var varied_oil_positions: Dictionary = {first_oil_cell: true}
	for seed_offset in range(1, 9):
		game.set("world_seed", test_seed + seed_offset)
		game.call("_generate_world")
		var varied_cell := _first_crude_deposit_cell(game)
		if varied_cell.x >= 0:
			varied_oil_positions[varied_cell] = true
	if not _expect(varied_oil_positions.size() > 1, "Different world seeds should move the guaranteed oil field."):
		return false
	game.set("world_seed", test_seed)
	game.call("_generate_world")
	first_oil_cell = _first_crude_deposit_cell(game)
	var resources: Dictionary = game.get("resources")
	var oil_deposit: Dictionary = resources[first_oil_cell]
	var oil_remaining := int(oil_deposit.get("remaining", 0))
	game.set("current_layer", "surface")
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(first_oil_cell)
	if not _expect(not bool(game.call("_mine_cell", first_oil_cell)) and int((game.get("resources") as Dictionary)[first_oil_cell].get("remaining", 0)) == oil_remaining, "Hand mining must not remove petroleum from the deposit."):
		return false

	var directions: Array = game.get("DIRECTIONS")
	var lane: Dictionary = {}
	for direction_index_value in range(directions.size()):
		var direction: Vector2i = directions[direction_index_value]
		var pipe_cell := first_oil_cell + direction
		var tank_cell := pipe_cell + direction
		var refinery_cell := tank_cell + Vector2i(-direction.y, direction.x)
		if bool(game.call("_oil_cell_can_host_building", pipe_cell)) and bool(game.call("_oil_cell_can_host_building", tank_cell)) and bool(game.call("_oil_cell_can_host_building", refinery_cell)):
			lane = {"direction": direction_index_value, "pipe": pipe_cell, "tank": tank_cell, "refinery": refinery_cell}
			break
	if not _expect(not lane.is_empty(), "The guaranteed oil field should have a clear place for an output pipe, tank and refinery."):
		return false
	var inventory: Dictionary = game.get("inventory")
	for item in ["iron_plate", "copper_plate", "circuit", "stone"]:
		inventory[item] = 100
	game.set("inventory", inventory)
	var direction_index_value := int(lane["direction"])
	game.set("direction_index", direction_index_value)
	game.set("selected_building", "drill")
	game.call("_place_building", first_oil_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(first_oil_cell) and int((game.get("resources") as Dictionary)[first_oil_cell].get("remaining", 0)) == oil_remaining, "A regular ore drill must not install on or extract a crude-oil deposit."):
		return false
	game.set("selected_building", "fluid_pipe")
	game.call("_place_building", first_oil_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(first_oil_cell) and int((game.get("resources") as Dictionary)[first_oil_cell].get("remaining", 0)) == oil_remaining, "A pipe cannot replace or mine the crude-oil deposit."):
		return false
	game.set("selected_building", "pumpjack")
	game.call("_place_building", first_oil_cell)
	game.set("selected_building", "fluid_pipe")
	game.call("_place_building", lane["pipe"])
	game.set("selected_building", "oil_tank")
	game.call("_place_building", lane["tank"])
	game.set("selected_building", "refinery")
	game.call("_place_building", lane["refinery"])
	var pump_cell: Vector2i = first_oil_cell
	var pipe_cell: Vector2i = lane["pipe"]
	var tank_cell: Vector2i = lane["tank"]
	var refinery_cell: Vector2i = lane["refinery"]
	var buildings: Dictionary = game.get("buildings")
	if not _expect(str(buildings.get(pump_cell, {}).get("kind", "")) == "pumpjack" and str(buildings.get(pipe_cell, {}).get("kind", "")) == "fluid_pipe" and str(buildings.get(tank_cell, {}).get("kind", "")) == "oil_tank" and str(buildings.get(refinery_cell, {}).get("kind", "")) == "refinery", "The oil line should place one correctly selected building at each legal site."):
		return false
	var generator_cell := _find_generator_covering_consumers(game, pump_cell, refinery_cell)
	if not _expect(generator_cell.x >= 0, "The oil test lane should leave one free tile within power range of both machines."):
		return false
	var pump: Dictionary = buildings[pump_cell]
	var initial_refinery: Dictionary = buildings[refinery_cell]
	pump["timer"] = 1.25
	initial_refinery["timer"] = 2.5
	buildings[pump_cell] = pump
	buildings[refinery_cell] = initial_refinery
	inventory = game.get("inventory")
	inventory["crude_oil"] = 2
	game.set("inventory", inventory)
	game.set("buildings", buildings)
	game.call("_advance_factory", 1.0)
	buildings = game.get("buildings")
	resources = game.get("resources")
	inventory = game.get("inventory")
	if not _expect(int(resources[first_oil_cell].get("remaining", 0)) == oil_remaining and is_equal_approx(float(buildings[pump_cell].get("timer", -1.0)), 1.25) and is_equal_approx(float(buildings[refinery_cell].get("timer", -1.0)), 2.5) and int(inventory.get("crude_oil", -1)) == 2, "Pump and refinery should pause without power while preserving their timers and inputs."):
		return false
	game.set("selected_building", "power_generator")
	player.position = _cell_center(generator_cell)
	game.call("_place_building", generator_cell)
	buildings = game.get("buildings")
	if not _expect(str(buildings.get(generator_cell, {}).get("kind", "")) == "power_generator", "A generator should be placeable in a free surface cell."):
		return false
	inventory = game.get("inventory")
	inventory["carbon_ore"] = 1
	inventory["refined_fuel"] = 2
	game.set("inventory", inventory)
	game.call("_interact_surface_target")
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[generator_cell].get("power_charge", -1)) == 6 and int(inventory.get("refined_fuel", -1)) == 0 and int(inventory.get("carbon_ore", -1)) == 1, "E should load two refined fuels into the six-unit generator buffer without consuming carbon."):
		return false
	var generator: Dictionary = buildings[generator_cell]
	generator["power_charge"] = 5
	buildings[generator_cell] = generator
	inventory["refined_fuel"] = 1
	game.set("inventory", inventory)
	game.set("buildings", buildings)
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[generator_cell].get("power_charge", -1)) == 6 and int(inventory.get("carbon_ore", -1)) == 0 and int(inventory.get("refined_fuel", -1)) == 1, "Carbon should be preferred when only one generator charge remains."):
		return false
	generator = buildings[generator_cell]
	generator["power_charge"] = 5
	buildings[generator_cell] = generator
	inventory["carbon_ore"] = 0
	game.set("inventory", inventory)
	game.set("buildings", buildings)
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[generator_cell].get("power_charge", -1)) == 6 and int(inventory.get("refined_fuel", -1)) == 0, "Refined fuel should finish the final generator slot when carbon is unavailable."):
		return false
	var powered_oil_consumers: Dictionary = game.call("_advance_power_grid", 0.0)
	if not _expect(powered_oil_consumers.has(pump_cell) and powered_oil_consumers.has(refinery_cell), "One nearby generator should directly power the pump and refinery."):
		return false
	var directional_pipe: Dictionary = buildings[pipe_cell]
	directional_pipe["direction"] = posmod(direction_index_value + 2, directions.size())
	buildings[pipe_cell] = directional_pipe
	game.set("buildings", buildings)
	game.call("_advance_factory", 3.0)
	buildings = game.get("buildings")
	if not _expect(str(buildings[pipe_cell].get("fluid_cargo", "")) == "crude_oil" and int(buildings[tank_cell].get("crude_oil", 0)) == 0, "A pipe facing away from the tank should retain its crude instead of moving it backward."):
		return false
	directional_pipe = buildings[pipe_cell]
	directional_pipe["direction"] = direction_index_value
	buildings[pipe_cell] = directional_pipe
	game.set("buildings", buildings)
	for _tick in range(80):
		game.call("_advance_factory", 0.25)
	resources = game.get("resources")
	inventory = game.get("inventory")
	if not _expect(int(resources[first_oil_cell].get("remaining", 0)) < oil_remaining and int(inventory.get("refined_fuel", 0)) >= 1, "The pump, pipe, tank and refinery should produce useful fuel without hand-feeding the line."):
		return false

	buildings = game.get("buildings")
	var pipe: Dictionary = buildings[pipe_cell]
	var tank: Dictionary = buildings[tank_cell]
	var refinery: Dictionary = buildings[refinery_cell]
	pipe["fluid_cargo"] = "crude_oil"
	pipe["fluid_timer"] = 0.8
	tank["crude_oil"] = 8
	refinery["timer"] = 0.0
	buildings[pipe_cell] = pipe
	buildings[tank_cell] = tank
	buildings[refinery_cell] = refinery
	game.set("buildings", buildings)
	var blocked_oil_remaining := int(resources[first_oil_cell].get("remaining", 0))
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	pipe = buildings[pipe_cell]
	tank = buildings[tank_cell]
	resources = game.get("resources")
	if not _expect(str(pipe.get("fluid_cargo", "")) == "crude_oil" and int(tank.get("crude_oil", 0)) == 8 and int(resources[first_oil_cell].get("remaining", 0)) == blocked_oil_remaining, "A full tank should block the loaded pipe without losing fluid or extracting more oil."):
		return false
	tank["crude_oil"] = 7
	buildings[tank_cell] = tank
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	if not _expect(str(buildings[pipe_cell].get("fluid_cargo", "")) == "" and int(buildings[tank_cell].get("crude_oil", 0)) == 8, "The pipe should resume and transfer exactly one unit when tank capacity becomes available."):
		return false

	pipe = buildings[pipe_cell]
	tank = buildings[tank_cell]
	pipe["fluid_cargo"] = "crude_oil"
	pipe["fluid_timer"] = 0.4
	tank["crude_oil"] = 3
	buildings[pipe_cell] = pipe
	buildings[tank_cell] = tank
	game.set("buildings", buildings)
	inventory = game.get("inventory")
	inventory["crude_oil"] = 2
	game.set("inventory", inventory)
	var generator_for_save: Dictionary = buildings[generator_cell]
	generator_for_save["power_charge"] = 4
	generator_for_save["power_timer"] = 47.5
	buildings[generator_cell] = generator_for_save
	game.set("buildings", buildings)
	resources = game.get("resources")
	var saved_oil_remaining := int(resources[first_oil_cell].get("remaining", 0))
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the oil-industry save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_generator_row: Dictionary = {}
	for row_variant in saved_payload.get("buildings", []):
		if row_variant is Dictionary and str(row_variant.get("kind", "")) == "power_generator":
			saved_generator_row = row_variant
			break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_payload.get("inventory", {}).get("crude_oil", -1)) == 2 and int(saved_payload.get("inventory", {}).get("refined_fuel", -1)) >= 1 and int(saved_generator_row.get("power_charge", -1)) == 4 and is_equal_approx(float(saved_generator_row.get("power_timer", -1.0)), 47.5), "A v26 save should persist petroleum inventory and generator charge state."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(str(buildings.get(pipe_cell, {}).get("fluid_cargo", "")) == "crude_oil" and is_equal_approx(float(buildings.get(pipe_cell, {}).get("fluid_timer", -1.0)), 0.4) and int(buildings.get(tank_cell, {}).get("crude_oil", -1)) == 3 and int(resources.get(first_oil_cell, {}).get("remaining", -1)) == saved_oil_remaining and int(buildings.get(generator_cell, {}).get("power_charge", -1)) == 4 and is_equal_approx(float(buildings.get(generator_cell, {}).get("power_timer", -1.0)), 47.5), "A v26 load should restore fluid state, the oil reserve and generator charge."):
		return false
	var invalid_v18: Dictionary = (saved_payload as Dictionary).duplicate(true)
	var invalid_inventory: Dictionary = invalid_v18.get("inventory", {}).duplicate(true)
	invalid_inventory["crude_oil"] = -4
	invalid_inventory["refined_fuel"] = -1
	invalid_v18["inventory"] = invalid_inventory
	var invalid_building_rows: Array = []
	for row_variant in invalid_v18.get("buildings", []):
		if not row_variant is Dictionary:
			continue
		var invalid_row: Dictionary = row_variant.duplicate(true)
		var invalid_kind := str(invalid_row.get("kind", ""))
		if invalid_kind == "fluid_pipe":
			invalid_row["fluid_cargo"] = "unknown_fluid"
			invalid_row["fluid_timer"] = 99.0
			invalid_row["direction"] = 99
			invalid_row["timer"] = 99.0
		elif invalid_kind == "oil_tank":
			invalid_row["crude_oil"] = 99
		elif invalid_kind == "pumpjack" or invalid_kind == "refinery":
			invalid_row["timer"] = 99.0
		elif invalid_kind == "power_generator":
			invalid_row["power_charge"] = 99
			invalid_row["power_timer"] = 99.0
		invalid_building_rows.append(invalid_row)
	invalid_v18["buildings"] = invalid_building_rows
	invalid_v18["save_version"] = CURRENT_SAVE_VERSION
	var invalid_save_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(invalid_save_file != null, "Could not create the invalid fluid save fixture."):
		return false
	invalid_save_file.store_string(JSON.stringify(invalid_v18))
	invalid_save_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(pipe_cell, {}).get("fluid_cargo", "")) == "" and int(buildings.get(pipe_cell, {}).get("direction", -1)) == 3 and is_equal_approx(float(buildings.get(pipe_cell, {}).get("fluid_timer", -1.0)), 0.0) and float(buildings.get(pipe_cell, {}).get("timer", 99.0)) <= 0.0 and float(buildings.get(pump_cell, {}).get("timer", 99.0)) < 3.0 and float(buildings.get(refinery_cell, {}).get("timer", 99.0)) < 6.0 and int(buildings.get(tank_cell, {}).get("crude_oil", -1)) == 8 and int(buildings.get(generator_cell, {}).get("power_charge", -1)) == 6 and float(buildings.get(generator_cell, {}).get("power_timer", 99.0)) < 60.0 and int(inventory.get("crude_oil", -1)) == 0 and int(inventory.get("refined_fuel", -1)) == 0, "A v26 load should clamp invalid fluid, charge, timers, direction and inventory values."):
		return false
	var legacy_v12: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v12["save_version"] = 12
	var legacy_v12_rows: Array = []
	for row_variant in legacy_v12.get("buildings", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant.duplicate(true)
		if ["power_generator", "power_pole"].has(str(row.get("kind", ""))):
			continue
		row.erase("power_charge")
		row.erase("power_timer")
		legacy_v12_rows.append(row)
	legacy_v12["buildings"] = legacy_v12_rows
	var legacy_v12_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_v12_file != null, "Could not create the version-12 power migration fixture."):
		return false
	legacy_v12_file.store_string(JSON.stringify(legacy_v12))
	legacy_v12_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings.get(pump_cell, {}).get("kind", "")) == "pumpjack" and str(buildings.get(refinery_cell, {}).get("kind", "")) == "refinery" and not buildings.has(generator_cell) and int((game.get("resources") as Dictionary).get(first_oil_cell, {}).get("remaining", 0)) == saved_oil_remaining, "A v12 migration should preserve the complete oil line without inventing power buildings."):
		return false
	var restore_save_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(restore_save_file != null, "Could not restore the valid v26 fluid fixture."):
		return false
	restore_save_file.store_string(JSON.stringify(saved_payload))
	restore_save_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	pipe = buildings[pipe_cell]
	tank = buildings[tank_cell]
	refinery = buildings[refinery_cell]
	pipe["fluid_timer"] = 0.8
	tank["crude_oil"] = 8
	refinery["timer"] = 0.0
	buildings[pipe_cell] = pipe
	buildings[tank_cell] = tank
	buildings[refinery_cell] = refinery
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	if not _expect(str(buildings[pipe_cell].get("fluid_cargo", "")) == "crude_oil" and int(buildings[tank_cell].get("crude_oil", 0)) == 8, "A loaded pipe should stay loaded while the tank is full after loading a save."):
		return false
	pipe = buildings[pipe_cell]
	tank = buildings[tank_cell]
	pipe["fluid_cargo"] = "crude_oil"
	pipe["fluid_timer"] = 0.8
	tank["crude_oil"] = 8
	buildings[pipe_cell] = pipe
	buildings[tank_cell] = tank
	game.set("buildings", buildings)
	inventory = game.get("inventory")
	var crude_before_dismantle := int(inventory.get("crude_oil", 0))
	game.call("_remove_building", pipe_cell)
	game.call("_remove_building", tank_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(pipe_cell) and not buildings.has(tank_cell) and int(inventory.get("crude_oil", 0)) == crude_before_dismantle + 9, "Dismantling a loaded pipe and tank should recover every stored unit of crude."):
		return false
	inventory["crude_oil"] = 2
	inventory["refined_fuel"] = 0
	game.set("inventory", inventory)
	refinery = buildings[refinery_cell]
	refinery["timer"] = 0.0
	buildings[refinery_cell] = refinery
	game.set("buildings", buildings)
	game.call("_advance_factory", 6.0)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("crude_oil", -1)) == 0 and int(inventory.get("refined_fuel", 0)) == 1, "The refinery should process two recovered crude units from inventory when no full tank is adjacent."):
		return false
	var legacy_v11: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v11["save_version"] = 11
	var legacy_inventory: Dictionary = legacy_v11.get("inventory", {}).duplicate(true)
	legacy_inventory.erase("crude_oil")
	legacy_inventory.erase("refined_fuel")
	legacy_v11["inventory"] = legacy_inventory
	var legacy_resources: Array = []
	for row_variant in legacy_v11.get("resources", []):
		if row_variant is Dictionary and str(row_variant.get("kind", "")) != "crude_oil":
			legacy_resources.append(row_variant)
	legacy_v11["resources"] = legacy_resources
	var legacy_buildings: Array = []
	for row_variant in legacy_v11.get("buildings", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant.duplicate(true)
		if ["pumpjack", "fluid_pipe", "oil_tank", "refinery", "power_generator", "power_pole"].has(str(row.get("kind", ""))):
			continue
		for field in ["fluid_cargo", "fluid_timer", "crude_oil", "power_charge", "power_timer"]:
			row.erase(field)
		legacy_buildings.append(row)
	legacy_v11["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not create a version-11 petroleum migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v11))
	legacy_file.close()
	game.call("_load_game")
	inventory = game.get("inventory")
	resources = game.get("resources")
	if not _expect(int(inventory.get("crude_oil", -1)) == 0 and int(inventory.get("refined_fuel", -1)) == 0 and _first_crude_deposit_cell(game).x >= 0 and not (game.get("buildings") as Dictionary).has(pipe_cell) and not (game.get("buildings") as Dictionary).has(generator_cell), "A v11 migration should seed oil deposits, zero the new items and omit future fluid and power buildings while retaining the old world."):
		return false

	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	var restored_vehicle := {"exists": true, "position": _cell_center(first_oil_cell), "fuel": 0, "fuel_timer": 0.0, "mounted": false}
	game.set("vehicle_state", restored_vehicle)
	player.position = _cell_center(first_oil_cell)
	inventory["refined_fuel"] = 1
	inventory["carbon_ore"] = 0
	game.set("inventory", inventory)
	game.call("_refuel_vehicle")
	inventory = game.get("inventory")
	if not _expect(int((game.get("vehicle_state") as Dictionary).get("fuel", 0)) == 3 and int(inventory.get("refined_fuel", -1)) == 0, "One refined-fuel item should give three points when the rastreador has room."):
		return false
	var vehicle_state: Dictionary = game.get("vehicle_state")
	vehicle_state["fuel"] = 3
	game.set("vehicle_state", vehicle_state)
	inventory["carbon_ore"] = 1
	inventory["refined_fuel"] = 1
	game.set("inventory", inventory)
	game.call("_refuel_vehicle")
	inventory = game.get("inventory")
	vehicle_state = game.get("vehicle_state")
	if not _expect(int(vehicle_state.get("fuel", 0)) == 4 and int(inventory.get("carbon_ore", -1)) == 0 and int(inventory.get("refined_fuel", -1)) == 1, "Carbon should be preferred when only one vehicle slot remains."):
		return false
	vehicle_state["fuel"] = 3
	inventory["carbon_ore"] = 0
	inventory["refined_fuel"] = 1
	game.set("vehicle_state", vehicle_state)
	game.set("inventory", inventory)
	game.call("_refuel_vehicle")
	vehicle_state = game.get("vehicle_state")
	inventory = game.get("inventory")
	if not _expect(int(vehicle_state.get("fuel", 0)) == 4 and int(inventory.get("refined_fuel", -1)) == 0, "Refined fuel should fill the last vehicle slot when carbon is unavailable without exceeding capacity."):
		return false
	return true


func _crude_deposit_snapshot(game: Node) -> Dictionary:
	var snapshot: Dictionary = {}
	var resources: Dictionary = game.get("resources")
	for cell_variant in resources:
		var cell: Vector2i = cell_variant
		var deposit: Dictionary = resources[cell]
		if str(deposit.get("kind", "")) == "crude_oil":
			snapshot[cell] = int(deposit.get("remaining", 0))
	return snapshot


func _find_generator_covering_consumers(game: Node, first_consumer: Vector2i, second_consumer: Vector2i) -> Vector2i:
	var terrain: Dictionary = game.get("terrain")
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	var min_x := maxi(0, mini(first_consumer.x, second_consumer.x) - 2)
	var max_x := mini(79, maxi(first_consumer.x, second_consumer.x) + 2)
	var min_y := maxi(0, mini(first_consumer.y, second_consumer.y) - 2)
	var max_y := mini(79, maxi(first_consumer.y, second_consumer.y) + 2)
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			var candidate := Vector2i(x, y)
			var first_distance := absi(candidate.x - first_consumer.x) + absi(candidate.y - first_consumer.y)
			var second_distance := absi(candidate.x - second_consumer.x) + absi(candidate.y - second_consumer.y)
			if first_distance > 2 or second_distance > 2 or buildings.has(candidate) or int(terrain.get(candidate, 1)) == 1:
				continue
			if resources.has(candidate) and int(resources[candidate].get("remaining", 0)) > 0:
				continue
			return candidate
	return Vector2i(-1, -1)


func _verify_power_grid(game: Node) -> bool:
	var generator_one := Vector2i(10, 10)
	var first_pole := Vector2i(14, 10)
	var second_pole := Vector2i(18, 10)
	var second_generator := Vector2i(18, 8)
	var first_consumer := Vector2i(19, 9)
	var second_consumer := Vector2i(20, 10)
	var third_consumer := Vector2i(18, 12)
	var distant_consumer := Vector2i(25, 10)
	var buildings: Dictionary = {
		generator_one: {"kind": "power_generator", "power_charge": 6, "power_timer": 7.25},
		first_pole: {"kind": "power_pole"},
		second_pole: {"kind": "power_pole"},
	}
	game.set("buildings", buildings)
	game.call("_advance_power_grid", 120.0)
	buildings = game.get("buildings")
	if not _expect(int(buildings[generator_one].get("power_charge", -1)) == 6 and is_equal_approx(float(buildings[generator_one].get("power_timer", -1.0)), 7.25), "A connected generator should retain all fuel and timer while no consumer draws power."):
		return false
	buildings[first_consumer] = {"kind": "pumpjack"}
	buildings[second_consumer] = {"kind": "refinery"}
	buildings[third_consumer] = {"kind": "pumpjack"}
	buildings[distant_consumer] = {"kind": "refinery"}
	game.set("buildings", buildings)
	var powered: Dictionary = game.call("_advance_power_grid", 0.0)
	var status: Dictionary = game.get("power_grid_status")
	var states: Dictionary = game.get("power_consumer_states")
	if not _expect(powered.size() == 2 and powered.has(first_consumer) and powered.has(second_consumer) and not powered.has(third_consumer) and int(status.get("capacity", -1)) == 2 and int(status.get("demand", -1)) == 3 and int(status.get("unpowered", -1)) == 1 and int(status.get("unconnected", -1)) == 1 and str(states.get(distant_consumer, "")) == "disconnected", "Four-tile poles should extend reach, consumers should stop at two tiles, and overload order should be stable."):
		return false
	buildings[second_generator] = {"kind": "power_generator", "power_charge": 6, "power_timer": 0.0}
	game.set("buildings", buildings)
	powered = game.call("_advance_power_grid", 60.0)
	buildings = game.get("buildings")
	status = game.get("power_grid_status")
	if not _expect(powered.size() == 3 and int(status.get("capacity", -1)) == 4 and int(buildings[generator_one].get("power_charge", -1)) == 5 and int(buildings[second_generator].get("power_charge", -1)) == 5 and is_equal_approx(float(buildings[generator_one].get("power_timer", -1.0)), 7.25), "Connected generators should add capacity and burn one charge per active minute."):
		return false
	buildings.erase(first_pole)
	game.set("buildings", buildings)
	powered = game.call("_advance_power_grid", 0.0)
	status = game.get("power_grid_status")
	if not _expect(powered.size() == 2 and int(status.get("unpowered", -1)) == 1, "Removing a linking pole should split the grid and reduce supplied consumers."):
		return false
	buildings.erase(second_generator)
	game.set("buildings", buildings)
	powered = game.call("_advance_power_grid", 0.0)
	status = game.get("power_grid_status")
	if not _expect(powered.is_empty() and int(status.get("unpowered", -1)) == 3 and int(status.get("unconnected", -1)) == 1, "A conductor network without a charged generator should leave connected machines unpowered."):
		return false
	return true


func _verify_fuel_belt_logistics(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and south >= 0, "Fuel logistics should use the established cardinal belt directions."):
		return false
	var refinery_cell := Vector2i(10, 10)
	var belt_cell := Vector2i(11, 10)
	var generator_cell := Vector2i(12, 10)
	var biomes: Dictionary = game.get("biomes")
	for y in range(8, 13):
		for x in range(8, 15):
			biomes[Vector2i(x, y)] = "forest"
	game.set("biomes", biomes)
	var refinery := _test_factory_building("refinery", east)
	refinery["timer"] = 5.5
	var belt := _test_factory_building("belt", east)
	var generator := _test_factory_building("power_generator")
	generator["power_charge"] = 3
	var buildings: Dictionary = {refinery_cell: refinery, belt_cell: belt, generator_cell: generator}
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["crude_oil"] = 4
	inventory["refined_fuel"] = 0
	game.set("buildings", buildings)
	game.set("inventory", inventory)
	game.call("_advance_factory", 0.5)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "refined_fuel" and int(inventory.get("crude_oil", -1)) == 2 and int(inventory.get("refined_fuel", -1)) == 0 and is_equal_approx(float(buildings[refinery_cell].get("timer", -1.0)), 0.0), "A refinery with a directed empty belt should send exactly one refined fuel without duplicating its inventory output."):
		return false
	var logistics_hud := str(game.call("_fuel_logistics_hud_text"))
	if not _expect(logistics_hud.contains("Combustível na esteira 1") and logistics_hud.contains("refinarias aguardando saída 0"), "The fuel logistics HUD should report refined fuel moving on a belt."):
		return false
	game.call("_advance_factory", 0.2)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "" and int(buildings[generator_cell].get("power_charge", -1)) == 6, "A belt should load refined fuel into a generator when all three charge units fit."):
		return false

	refinery = _test_factory_building("refinery", east)
	refinery["timer"] = 5.5
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 3
	buildings = {refinery_cell: refinery, generator_cell: generator}
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["crude_oil"] = 2
	inventory["refined_fuel"] = 0
	game.set("buildings", buildings)
	game.set("inventory", inventory)
	game.call("_advance_factory", 0.5)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("crude_oil", -1)) == 0 and int(inventory.get("refined_fuel", -1)) == 1 and is_equal_approx(float(buildings[refinery_cell].get("timer", -1.0)), 0.0), "Without an output belt, the refinery should preserve its existing inventory output behavior."):
		return false

	refinery = _test_factory_building("refinery", east)
	refinery["timer"] = 6.0
	belt = _test_factory_building("belt", east)
	belt["cargo"] = "carbon_ore"
	belt["timer"] = 0.64
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 5
	buildings = {refinery_cell: refinery, belt_cell: belt, generator_cell: generator}
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["crude_oil"] = 2
	inventory["refined_fuel"] = 0
	game.set("buildings", buildings)
	game.set("inventory", inventory)
	logistics_hud = str(game.call("_fuel_logistics_hud_text"))
	if not _expect(logistics_hud.contains("refinarias aguardando saída 1"), "The fuel logistics HUD should identify a refinery blocked by an occupied output belt."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(is_equal_approx(float(buildings[refinery_cell].get("timer", -1.0)), 6.0) and int(inventory.get("crude_oil", -1)) == 2 and int(inventory.get("refined_fuel", -1)) == 0 and str(buildings[belt_cell].get("cargo", "")) == "" and int(buildings[generator_cell].get("power_charge", -1)) == 6, "A blocked refinery should retain its completed batch until the occupied belt clears, while the belt delivers its carbon without loss."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "refined_fuel" and int(inventory.get("crude_oil", -1)) == 0 and is_equal_approx(float(buildings[refinery_cell].get("timer", -1.0)), 0.0), "The refinery should resume exactly once after its output belt becomes free."):
		return false

	belt = _test_factory_building("belt", east)
	belt["cargo"] = "refined_fuel"
	belt["timer"] = 0.64
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 4
	buildings = {belt_cell: belt, generator_cell: generator}
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "refined_fuel" and float(buildings[belt_cell].get("timer", 0.0)) >= 0.65 and int(buildings[generator_cell].get("power_charge", -1)) == 4, "A refined-fuel belt should hold its cargo when the generator has fewer than three free charge units."):
		return false
	generator = buildings[generator_cell]
	generator["power_charge"] = 3
	buildings[generator_cell] = generator
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "" and int(buildings[generator_cell].get("power_charge", -1)) == 6, "A blocked refined-fuel belt should resume once the complete charge fits."):
		return false

	belt = _test_factory_building("belt", east)
	belt["cargo"] = "carbon_ore"
	belt["timer"] = 0.64
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 5
	buildings = {belt_cell: belt, generator_cell: generator}
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "" and int(buildings[generator_cell].get("power_charge", -1)) == 6, "Carbon should use the final single free generator charge."):
		return false

	var north_belt_cell := Vector2i(12, 9)
	var west_belt_cell := Vector2i(11, 10)
	var north_belt := _test_factory_building("belt", south)
	north_belt["cargo"] = "carbon_ore"
	north_belt["timer"] = 0.64
	var west_belt := _test_factory_building("belt", east)
	west_belt["cargo"] = "carbon_ore"
	west_belt["timer"] = 0.64
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 5
	buildings = {west_belt_cell: west_belt, north_belt_cell: north_belt, generator_cell: generator}
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[north_belt_cell].get("cargo", "")) == "" and str(buildings[west_belt_cell].get("cargo", "")) == "carbon_ore" and int(buildings[generator_cell].get("power_charge", -1)) == 6, "Concurrent belts should use a stable row-major order when only one carbon charge fits."):
		return false

	refinery = _test_factory_building("refinery", east)
	refinery["timer"] = 6.0
	belt = _test_factory_building("belt", east)
	belt["cargo"] = "carbon_ore"
	belt["timer"] = 0.64
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 5
	buildings = {refinery_cell: refinery, belt_cell: belt, generator_cell: generator}
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["crude_oil"] = 2
	inventory["refined_fuel"] = 0
	game.set("buildings", buildings)
	game.set("inventory", inventory)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the blocked fuel logistics save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "Fuel logistics should persist in the current versioned save."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(belt_cell, {}).get("cargo", "")) == "carbon_ore" and is_equal_approx(float(buildings.get(belt_cell, {}).get("timer", -1.0)), 0.64) and float(buildings.get(refinery_cell, {}).get("timer", 0.0)) >= 5.99 and float(buildings.get(refinery_cell, {}).get("timer", 0.0)) < 6.0 and int(inventory.get("crude_oil", -1)) == 2 and int(buildings.get(generator_cell, {}).get("power_charge", -1)) == 5, "Save/load should preserve a blocked belt, the refinery's near-complete progress, inputs and generator charge in v26."):
		return false
	biomes = game.get("biomes")
	for y in range(8, 13):
		for x in range(8, 15):
			biomes[Vector2i(x, y)] = "forest"
	game.set("biomes", biomes)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "" and int(buildings[generator_cell].get("power_charge", -1)) == 6 and int((game.get("inventory") as Dictionary).get("crude_oil", -1)) == 2, "A loaded blocked fuel route should let the belt feed the generator and preserve the refinery batch."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "refined_fuel" and int((game.get("inventory") as Dictionary).get("crude_oil", -1)) == 0, "A loaded refinery should finish once its saved output belt clears."):
		return false
	return true

func _verify_electric_drilling(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	if not _expect(east >= 0, "Electric drilling should use the established east-facing direction."):
		return false
	var drill_cell := Vector2i(10, 10)
	var belt_cell := Vector2i(11, 10)
	var generator_cell := Vector2i(12, 10)
	var biomes: Dictionary = game.get("biomes")
	for y in range(8, 34):
		for x in range(8, 35):
			biomes[Vector2i(x, y)] = "forest"
	game.set("biomes", biomes)
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources[drill_cell] = {"kind": "copper_ore", "remaining": 3, "deposit_id": "electric-drill-test"}
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[drill_cell] = 0
	game.set("terrain", terrain)
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(drill_cell)
	game.set("current_layer", "surface")
	game.set("direction_index", east)
	game.set("selected_building", "electric_drill")
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 3
	inventory["circuit"] = 2
	game.set("inventory", inventory)
	game.set("buildings", {})
	game.call("_place_building", drill_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(drill_cell, {}).get("kind", "")) == "electric_drill" and int(buildings[drill_cell].get("direction", -1)) == east and int(inventory.get("iron_plate", -1)) == 0 and int(inventory.get("circuit", -1)) == 0, "The electric drill should place on an active mineral deposit and charge its iron/circuit cost."):
		return false
	var belt := _test_factory_building("belt", east)
	var generator := _test_factory_building("power_generator")
	generator["power_charge"] = 3
	buildings[belt_cell] = belt
	buildings[generator_cell] = generator
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.55)
	buildings = game.get("buildings")
	resources = game.get("resources")
	var consumer_states: Dictionary = game.get("power_consumer_states")
	if not _expect(int(resources[drill_cell].get("remaining", 0)) == 2 and str(buildings[belt_cell].get("cargo", "")) == "copper_ore" and is_equal_approx(float(buildings[drill_cell].get("timer", -1.0)), 0.0) and str(consumer_states.get(drill_cell, "")) == "powered", "A powered electric drill should mine one surface ore and send it to its facing belt."):
		return false
	if not _expect(str(game.call("_factory_status")) == "Perfuradora elétrica ligada.", "The factory status should identify a working electric drill."):
		return false

	var drill: Dictionary = buildings[drill_cell]
	drill["timer"] = 0.4
	belt = _test_factory_building("belt", east)
	generator = _test_factory_building("power_generator")
	resources[drill_cell]["remaining"] = 3
	generator["power_charge"] = 0
	buildings = {drill_cell: drill, belt_cell: belt, generator_cell: generator}
	game.set("resources", resources)
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.2)
	buildings = game.get("buildings")
	resources = game.get("resources")
	consumer_states = game.get("power_consumer_states")
	if not _expect(int(resources[drill_cell].get("remaining", 0)) == 3 and is_equal_approx(float(buildings[drill_cell].get("timer", -1.0)), 0.4) and str(buildings[belt_cell].get("cargo", "")) == "" and str(consumer_states.get(drill_cell, "")) == "unpowered", "An unpowered electric drill should preserve its deposit and progress until the grid supplies it."):
		return false
	if not _expect(str(game.call("_factory_status")) == "Perfuradora elétrica sem energia.", "The factory status should identify an electric drill waiting for power."):
		return false

	drill = buildings[drill_cell]
	drill["timer"] = 0.4
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 3
	buildings = {drill_cell: drill, generator_cell: generator}
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.2)
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(int(resources[drill_cell].get("remaining", 0)) == 3 and is_equal_approx(float(buildings[drill_cell].get("timer", -1.0)), 0.55), "An electric drill without an output belt should wait at completed progress without consuming ore."):
		return false

	drill = buildings[drill_cell]
	drill["timer"] = 0.3
	belt = _test_factory_building("belt", east)
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 3
	resources[drill_cell]["remaining"] = 0
	buildings = {drill_cell: drill, belt_cell: belt, generator_cell: generator}
	game.set("resources", resources)
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(int(resources[drill_cell].get("remaining", -1)) == 0 and is_equal_approx(float(buildings[drill_cell].get("timer", -1.0)), 0.0) and str(buildings[belt_cell].get("cargo", "")) == "", "An electric drill should stop and clear progress at an exhausted deposit."):
		return false
	resources[drill_cell]["remaining"] = 3
	game.set("resources", resources)

	drill = buildings[drill_cell]
	drill["timer"] = 0.5
	belt = _test_factory_building("belt", east)
	belt["cargo"] = "iron_ore"
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 3
	buildings = {drill_cell: drill, belt_cell: belt, generator_cell: generator}
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(int(resources[drill_cell].get("remaining", 0)) == 3 and is_equal_approx(float(buildings[drill_cell].get("timer", -1.0)), 0.55) and str(buildings[belt_cell].get("cargo", "")) == "iron_ore", "A blocked output belt should retain both the drill's progress and the deposit."):
		return false

	var mechanical_cell := Vector2i(20, 20)
	var mechanical_belt_cell := Vector2i(21, 20)
	resources[mechanical_cell] = {"kind": "iron_ore", "remaining": 2, "deposit_id": "mechanical-drill-test"}
	game.set("resources", resources)
	var mechanical_drill := _test_factory_building("drill", east)
	mechanical_drill["timer"] = 1.6
	var mechanical_belt := _test_factory_building("belt", east)
	game.set("buildings", {mechanical_cell: mechanical_drill, mechanical_belt_cell: mechanical_belt})
	game.call("_advance_factory", 0.1)
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(int(resources[mechanical_cell].get("remaining", 0)) == 1 and str(buildings[mechanical_belt_cell].get("cargo", "")) == "iron_ore", "The existing mechanical drill should continue working without electrical power."):
		return false

	var priority_generator_cell := Vector2i(30, 30)
	var priority_drill_cell := Vector2i(31, 30)
	var refinery_cell := Vector2i(32, 30)
	var pumpjack_cell := Vector2i(30, 31)
	var priority_generator := _test_factory_building("power_generator")
	priority_generator["power_charge"] = 6
	game.set("buildings", {
		priority_generator_cell: priority_generator,
		priority_drill_cell: _test_factory_building("electric_drill"),
		refinery_cell: _test_factory_building("refinery"),
		pumpjack_cell: _test_factory_building("pumpjack"),
	})
	game.call("_advance_power_grid", 0.0)
	var priority_status: Dictionary = game.get("power_grid_status")
	consumer_states = game.get("power_consumer_states")
	if not _expect(int(priority_status.get("capacity", -1)) == 2 and int(priority_status.get("demand", -1)) == 3 and int(priority_status.get("unpowered", -1)) == 1 and str(consumer_states.get(priority_drill_cell, "")) == "powered" and str(consumer_states.get(refinery_cell, "")) == "powered" and str(consumer_states.get(pumpjack_cell, "")) == "unpowered", "The electric drill should join the existing stable row-major power allocation when demand exceeds generator capacity."):
		return false

	var downstream_belt_cell := Vector2i(12, 10)
	var save_generator_cell := Vector2i(9, 10)
	drill = _test_factory_building("electric_drill", east)
	drill["timer"] = 0.55
	belt = _test_factory_building("belt", east)
	belt["cargo"] = "copper_ore"
	belt["timer"] = 0.64
	var downstream_belt := _test_factory_building("belt", east)
	generator = _test_factory_building("power_generator")
	generator["power_charge"] = 3
	resources = (game.get("resources") as Dictionary).duplicate(true)
	resources[drill_cell] = {"kind": "copper_ore", "remaining": 3, "deposit_id": "electric-drill-save-test"}
	game.set("resources", resources)
	game.set("buildings", {
		drill_cell: drill,
		belt_cell: belt,
		downstream_belt_cell: downstream_belt,
		save_generator_cell: generator,
	})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the electric drill save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The electric drill should persist in the current versioned save."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(str(buildings.get(drill_cell, {}).get("kind", "")) == "electric_drill" and is_equal_approx(float(buildings.get(drill_cell, {}).get("timer", -1.0)), 0.549) and str(buildings.get(belt_cell, {}).get("cargo", "")) == "copper_ore" and is_equal_approx(float(buildings.get(belt_cell, {}).get("timer", -1.0)), 0.64) and int(buildings.get(save_generator_cell, {}).get("power_charge", -1)) == 3 and int(resources.get(drill_cell, {}).get("remaining", -1)) == 3, "Save/load should preserve the electric drill, its near-complete cycle, moving ore, deposit and generator charge in v26."):
		return false
	biomes = game.get("biomes")
	for y in range(8, 34):
		for x in range(8, 35):
			biomes[Vector2i(x, y)] = "forest"
	game.set("biomes", biomes)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "" and str(buildings[downstream_belt_cell].get("cargo", "")) == "copper_ore" and int(resources[drill_cell].get("remaining", 0)) == 3, "A saved belt should resume its route before the drill consumes its preserved deposit."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	resources = game.get("resources")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "copper_ore" and int(resources[drill_cell].get("remaining", 0)) == 2, "The saved electric drill should resume once its output belt is clear."):
		return false
	return true


func _verify_copper_wire_mill(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	if not _expect(east >= 0, "The copper-wire line should use the established east-facing direction."):
		return false
	var mill_cell := Vector2i(12, 20)
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(mill_cell)
	game.set("current_layer", "surface")
	game.set("direction_index", east)
	game.set("buildings", {})
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources.erase(mill_cell)
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[mill_cell] = 0
	game.set("terrain", terrain)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 2
	inventory["circuit"] = 1
	inventory["copper_plate"] = 0
	inventory["copper_wire"] = 0
	game.set("inventory", inventory)
	var build_key := InputEventKey.new()
	build_key.pressed = true
	build_key.keycode = KEY_F8
	game.call("_input", build_key)
	game.call("_place_building", mill_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(mill_cell, {}).get("kind", "")) == "wire_mill" and int(inventory.get("iron_plate", -1)) == 0 and int(inventory.get("circuit", -1)) == 0 and str(game.call("_building_name", "wire_mill")) == "Estiradora de fio", "F8 should select the copper-wire mill and construction should charge two iron plates and one circuit."):
		return false

	var smelter_cell := Vector2i(10, 20)
	var belt_cell := Vector2i(11, 20)
	var smelter := _test_factory_building("smelter", east)
	smelter["ore_buffer"] = {"copper_ore": 1}
	smelter["timer"] = 2.2
	var belt := _test_factory_building("belt", east)
	game.set("buildings", {smelter_cell: smelter, belt_cell: belt, mill_cell: buildings[mill_cell]})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[smelter_cell].get("ore_buffer", {}).get("copper_ore", 0)) == 0 and str(buildings[belt_cell].get("cargo", "")) == "copper_plate" and int(inventory.get("copper_plate", -1)) == 0, "A completed smelter should send its plate to the facing empty belt instead of duplicating it in inventory; ore=%d cargo=%s inventory=%d." % [int(buildings[smelter_cell].get("ore_buffer", {}).get("copper_ore", 0)), str(buildings[belt_cell].get("cargo", "")), int(inventory.get("copper_plate", -1))]):
		return false
	game.call("_advance_factory", 0.65)
	buildings = game.get("buildings")
	if not _expect(str(buildings[belt_cell].get("cargo", "")) == "" and str(buildings[mill_cell].get("cargo", "")) == "copper_plate" and is_equal_approx(float(buildings[mill_cell].get("timer", -1.0)), 0.65), "The belt should transfer one copper plate into the empty wire mill and its processing timer should advance."):
		return false
	game.call("_advance_factory", 0.36)
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(int(inventory.get("copper_wire", 0)) == 2 and str(buildings[mill_cell].get("cargo", "")) == "", "One processed copper plate should yield exactly two wires after one second."):
		return false

	var fallback_cell := Vector2i(30, 20)
	var fallback_smelter := _test_factory_building("smelter", east)
	fallback_smelter["ore_buffer"] = {"carbon_ore": 1}
	fallback_smelter["timer"] = 2.19
	game.set("buildings", {fallback_cell: fallback_smelter})
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_plate"] = 0
	game.set("inventory", inventory)
	game.call("_advance_factory", 0.02)
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(int(inventory.get("copper_plate", 0)) == 1 and int(buildings[fallback_cell].get("ore_buffer", {}).get("carbon_ore", 0)) == 0, "Without a belt in its output direction, the smelter should preserve the existing inventory fallback and carbon equivalence."):
		return false

	var blocked_smelter_cell := Vector2i(20, 30)
	var blocked_belt_cell := Vector2i(21, 30)
	var downstream_belt_cell := Vector2i(22, 30)
	var blocked_smelter := _test_factory_building("smelter", east)
	blocked_smelter["ore_buffer"] = {"iron_ore": 1}
	blocked_smelter["timer"] = 2.2
	var occupied_belt := _test_factory_building("belt", east)
	occupied_belt["cargo"] = "refined_fuel"
	occupied_belt["timer"] = 0.64
	var downstream_belt := _test_factory_building("belt", east)
	game.set("buildings", {blocked_smelter_cell: blocked_smelter, blocked_belt_cell: occupied_belt, downstream_belt_cell: downstream_belt})
	if not _expect(str(game.call("_factory_status")) == "Fundidora (Automático) aguardando espaço para placa de ferro na esteira.", "The factory status should explain which mode and product are blocked by a full output belt."):
		return false
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_smelter_cell].get("ore_buffer", {}).get("iron_ore", 0)) == 1 and is_equal_approx(float(buildings[blocked_smelter_cell].get("timer", 0.0)), 2.2) and str(buildings[downstream_belt_cell].get("cargo", "")) == "refined_fuel", "A blocked smelter should retain its ore and completed progress while the belt preserves and moves its existing cargo."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_smelter_cell].get("ore_buffer", {}).get("iron_ore", 0)) == 0 and str(buildings[blocked_belt_cell].get("cargo", "")) == "iron_plate", "The smelter should resume once the occupied output belt clears and deliver one plate exactly once."):
		return false

	var incompatible_belt_cell := Vector2i(49, 40)
	var incompatible_mill_cell := Vector2i(50, 40)
	var incompatible_belt := _test_factory_building("belt", east)
	incompatible_belt["cargo"] = "iron_plate"
	incompatible_belt["timer"] = 0.64
	var empty_mill := _test_factory_building("wire_mill")
	game.set("buildings", {incompatible_belt_cell: incompatible_belt, incompatible_mill_cell: empty_mill})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[incompatible_belt_cell].get("cargo", "")) == "iron_plate" and str(buildings[incompatible_mill_cell].get("cargo", "")).is_empty() and str(game.call("_factory_status")) == "Estiradora bloqueada: aceita placa de cobre ou barra de níquel.", "An iron plate should stay on its belt when aimed at the wire mill, with a clear status message."):
		return false

	var full_belt_cell := Vector2i(59, 40)
	var full_mill_cell := Vector2i(60, 40)
	var full_belt := _test_factory_building("belt", east)
	full_belt["cargo"] = "copper_plate"
	full_belt["timer"] = 0.64
	var loaded_mill := _test_factory_building("wire_mill")
	loaded_mill["cargo"] = "copper_plate"
	loaded_mill["timer"] = 0.95
	game.set("buildings", {full_belt_cell: full_belt, full_mill_cell: loaded_mill})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[full_belt_cell].get("cargo", "")) == "copper_plate" and str(buildings[full_mill_cell].get("cargo", "")) == "copper_plate" and str(game.call("_factory_status")) == "Estiradora aguardando espaço na entrada.", "A belt should retain its copper plate while the wire mill already has an input."):
		return false
	game.call("_advance_factory", 0.04)
	buildings = game.get("buildings")
	if not _expect(str(buildings[full_belt_cell].get("cargo", "")) == "copper_plate" and str(buildings[full_mill_cell].get("cargo", "")).is_empty(), "The mill should process its existing plate before the belt can deliver the next one."):
		return false
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[full_belt_cell].get("cargo", "")).is_empty() and str(buildings[full_mill_cell].get("cargo", "")) == "copper_plate", "The waiting belt should resume automatically after the wire mill clears its input."):
		return false

	var save_smelter_cell := Vector2i(40, 30)
	var save_belt_cell := Vector2i(41, 30)
	var save_mill_cell := Vector2i(42, 30)
	var save_smelter := _test_factory_building("smelter", east)
	save_smelter["ore_buffer"] = {"copper_ore": 1}
	save_smelter["timer"] = 2.2
	var save_belt := _test_factory_building("belt", east)
	save_belt["cargo"] = "copper_plate"
	save_belt["timer"] = 0.4
	var save_mill := _test_factory_building("wire_mill")
	save_mill["cargo"] = "copper_plate"
	save_mill["timer"] = 0.7
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {save_smelter_cell: save_smelter, save_belt_cell: save_belt, save_mill_cell: save_mill})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the smelter and wire-mill save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The wire mill should persist in the current versioned save."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_smelter_cell].get("ore_buffer", {}).get("copper_ore", 0)) == 1 and is_equal_approx(float(buildings[save_smelter_cell].get("timer", -1.0)), 2.2) and str(buildings[save_belt_cell].get("cargo", "")) == "copper_plate" and is_equal_approx(float(buildings[save_belt_cell].get("timer", -1.0)), 0.4) and str(buildings[save_mill_cell].get("cargo", "")) == "copper_plate" and is_equal_approx(float(buildings[save_mill_cell].get("timer", -1.0)), 0.7), "Save/load should preserve queued ore, a full belt and a partially processed wire-mill input in v26."):
		return false
	var resumed_belt: Dictionary = buildings[save_belt_cell]
	resumed_belt["cargo"] = ""
	resumed_belt["timer"] = 0.0
	buildings[save_belt_cell] = resumed_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_smelter_cell].get("ore_buffer", {}).get("copper_ore", 0)) == 0 and str(buildings[save_belt_cell].get("cargo", "")) == "copper_plate" and is_equal_approx(float(buildings[save_mill_cell].get("timer", 0.0)), 0.71), "The saved smelter should resume into the cleared belt while the saved mill continues its cycle."):
		return false
	game.call("_advance_factory", 0.30)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("copper_wire", 0)) == 2 and str(buildings[save_belt_cell].get("cargo", "")) == "copper_plate" and str(buildings[save_mill_cell].get("cargo", "")).is_empty(), "After loading, the mill should finish its first plate while the belt safely waits with the next one."):
		return false
	game.call("_advance_factory", 0.35)
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_belt_cell].get("cargo", "")).is_empty() and str(buildings[save_mill_cell].get("cargo", "")) == "copper_plate", "A saved belt should deliver the waiting plate once the restored wire mill becomes free."):
		return false
	game.call("_advance_factory", 0.66)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("copper_wire", 0)) == 4 and str((game.get("buildings") as Dictionary)[save_mill_cell].get("cargo", "")).is_empty(), "The resumed line should finish the next plate into exactly two additional wires."):
		return false
	return true


func _verify_wire_output_logistics(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	if not _expect(east >= 0, "Wire output should use the established east-facing direction."):
		return false
	var mill_cell := Vector2i(70, 50)
	var input_belt_cell := Vector2i(69, 50)
	var output_belt_cell := Vector2i(71, 50)
	var downstream_belt_cell := Vector2i(72, 50)
	var mill := _test_factory_building("wire_mill", east)
	mill["cargo"] = "copper_plate"
	mill["timer"] = 0.98
	var input_belt := _test_factory_building("belt", east)
	input_belt["cargo"] = "copper_plate"
	input_belt["timer"] = 0.64
	var output_belt := _test_factory_building("belt", east)
	var downstream_belt := _test_factory_building("belt", east)
	game.set("buildings", {input_belt_cell: input_belt, mill_cell: mill, output_belt_cell: output_belt, downstream_belt_cell: downstream_belt})
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 0
	game.set("inventory", inventory)
	game.call("_advance_factory", 0.03)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(buildings[mill_cell].get("wire_output", -1)) == 2 and str(buildings[input_belt_cell].get("cargo", "")) == "copper_plate" and int(inventory.get("copper_wire", -1)) == 0, "Finishing a plate with an output belt should queue two wires without putting copies in inventory or accepting another input."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[mill_cell].get("wire_output", -1)) == 1 and str(buildings[output_belt_cell].get("cargo", "")) == "copper_wire" and str(buildings[input_belt_cell].get("cargo", "")) == "copper_plate", "An empty output belt should take one pending wire while the input belt waits for the queue to clear."):
		return false
	game.call("_advance_factory", 0.65)
	buildings = game.get("buildings")
	if not _expect(int(buildings[mill_cell].get("wire_output", -1)) == 1 and str(buildings[output_belt_cell].get("cargo", "")).is_empty() and str(buildings[downstream_belt_cell].get("cargo", "")) == "copper_wire", "The belt should move the first wire downstream while the mill retains its second wire."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[mill_cell].get("wire_output", -1)) == 0 and str(buildings[output_belt_cell].get("cargo", "")) == "copper_wire" and str(buildings[input_belt_cell].get("cargo", "")) == "copper_plate", "The second wire should enter the freed output belt exactly once before the mill accepts more input."):
		return false

	var blocked_mill_cell := Vector2i(70, 60)
	var blocked_output_cell := Vector2i(71, 60)
	var blocked_downstream_cell := Vector2i(72, 60)
	var blocked_input_cell := Vector2i(69, 60)
	var blocked_mill := _test_factory_building("wire_mill", east)
	blocked_mill["wire_output"] = 2
	var occupied_output := _test_factory_building("belt", east)
	occupied_output["cargo"] = "iron_plate"
	var free_downstream := _test_factory_building("belt", east)
	var blocked_input := _test_factory_building("belt", east)
	blocked_input["cargo"] = "copper_plate"
	blocked_input["timer"] = 0.64
	game.set("buildings", {blocked_input_cell: blocked_input, blocked_mill_cell: blocked_mill, blocked_output_cell: occupied_output, blocked_downstream_cell: free_downstream})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_mill_cell].get("wire_output", 0)) == 2 and str(buildings[blocked_input_cell].get("cargo", "")) == "copper_plate" and str(buildings[blocked_output_cell].get("cargo", "")) == "iron_plate", "A full output belt should retain both pending wires and hold the next plate on its input belt."):
		return false
	game.set("buildings", {blocked_mill_cell: buildings[blocked_mill_cell], blocked_output_cell: buildings[blocked_output_cell], blocked_downstream_cell: buildings[blocked_downstream_cell]})
	if not _expect(str(game.call("_factory_status")) == "Estiradora aguardando saída: 2 fios pendentes.", "The factory status should report the number of wires waiting behind an occupied output belt."):
		return false
	buildings = game.get("buildings")
	var cleared_output: Dictionary = buildings[blocked_output_cell]
	cleared_output["cargo"] = ""
	cleared_output["timer"] = 0.0
	buildings[blocked_output_cell] = cleared_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_mill_cell].get("wire_output", 0)) == 1 and str(buildings[blocked_output_cell].get("cargo", "")) == "copper_wire", "Clearing the belt should resume the retained output without losing the second wire."):
		return false

	var removal_cell := Vector2i(30, 60)
	var removal_mill := _test_factory_building("wire_mill", east)
	removal_mill["cargo"] = "copper_plate"
	removal_mill["wire_output"] = 2
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(removal_cell)
	game.set("current_layer", "surface")
	game.set("buildings", {removal_cell: removal_mill})
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 3
	inventory["copper_plate"] = 4
	game.set("inventory", inventory)
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("copper_wire", 0)) == 5 and int(inventory.get("copper_plate", 0)) == 5, "Dismantling the wire mill should return its pending wires and input plate to inventory."):
		return false

	var mill_v18_cell := Vector2i(60, 60)
	var input_v18_cell := Vector2i(59, 60)
	var output_v18_cell := Vector2i(61, 60)
	var downstream_v18_cell := Vector2i(62, 60)
	var mill_v18 := _test_factory_building("wire_mill", east)
	mill_v18["wire_output"] = 1
	var input_v18 := _test_factory_building("belt", east)
	input_v18["cargo"] = "copper_plate"
	input_v18["timer"] = 0.7
	var output_v18 := _test_factory_building("belt", east)
	output_v18["cargo"] = "iron_plate"
	output_v18["timer"] = 0.4
	var downstream_v18 := _test_factory_building("belt", east)
	game.set("buildings", {input_v18_cell: input_v18, mill_v18_cell: mill_v18, output_v18_cell: output_v18, downstream_v18_cell: downstream_v18})
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 0
	game.set("inventory", inventory)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 wire-output save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_mill_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == mill_v18_cell.x and int(row_variant.get("y", -1)) == mill_v18_cell.y:
				saved_mill_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_mill_row.get("wire_output", -1)) == 1, "Save v26 should persist one pending wire in the machine-specific output buffer."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[mill_v18_cell].get("wire_output", -1)) == 1 and str(buildings[input_v18_cell].get("cargo", "")) == "copper_plate" and is_equal_approx(float(buildings[input_v18_cell].get("timer", -1.0)), 0.7) and str(buildings[output_v18_cell].get("cargo", "")) == "iron_plate" and is_equal_approx(float(buildings[output_v18_cell].get("timer", -1.0)), 0.4), "Loading v26 should restore pending output, a held input plate and the occupied output belt."):
		return false
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[mill_v18_cell].get("wire_output", -1)) == 1 and str(buildings[input_v18_cell].get("cargo", "")) == "copper_plate", "A loaded output queue should keep waiting while its saved output belt remains occupied."):
		return false
	output_v18 = buildings[output_v18_cell]
	output_v18["cargo"] = ""
	output_v18["timer"] = 0.0
	buildings[output_v18_cell] = output_v18
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[mill_v18_cell].get("wire_output", -1)) == 0 and str(buildings[output_v18_cell].get("cargo", "")) == "copper_wire" and str(buildings[input_v18_cell].get("cargo", "")) == "copper_plate", "A loaded machine should resume output first and retain its next plate until the queue is empty."):
		return false
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[input_v18_cell].get("cargo", "")).is_empty() and str(buildings[mill_v18_cell].get("cargo", "")) == "copper_plate", "The input belt should resume once the loaded output buffer is clear."):
		return false

	var migration_mill_cell := Vector2i(40, 60)
	var migration_mill := _test_factory_building("wire_mill", east)
	migration_mill["cargo"] = "copper_plate"
	migration_mill["timer"] = 0.4
	game.set("buildings", {migration_mill_cell: migration_mill})
	game.call("_save_game")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 wire-mill migration fixture."):
		return false
	var legacy_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(legacy_payload is Dictionary, "The wire-mill migration fixture should remain valid JSON."):
		return false
	legacy_payload["save_version"] = 13
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("wire_output")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v13 wire-mill migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[migration_mill_cell].get("wire_output", -1)) == 0 and str(buildings[migration_mill_cell].get("cargo", "")) == "copper_plate" and is_equal_approx(float(buildings[migration_mill_cell].get("timer", -1.0)), 0.4), "A v13 save should default the new output buffer to empty while retaining a wire mill's input and progress."):
		return false
	return true


func _verify_circuit_assembler(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var west := directions.find(Vector2i(-1, 0))
	var north := directions.find(Vector2i(0, -1))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and west >= 0 and north >= 0 and south >= 0, "Circuit assembly should use all four established belt directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var build_cell := Vector2i(12, 24)
	player.position = _cell_center(build_cell)
	game.set("current_layer", "surface")
	game.set("buildings", {})
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources.erase(build_cell)
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[build_cell] = 0
	game.set("terrain", terrain)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 2
	inventory["circuit"] = 1
	game.set("inventory", inventory)
	var build_key := InputEventKey.new()
	build_key.pressed = true
	build_key.keycode = KEY_F9
	game.call("_input", build_key)
	game.call("_place_building", build_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(build_cell, {}).get("kind", "")) == "circuit_assembler" and int(inventory.get("iron_plate", -1)) == 0 and int(inventory.get("circuit", -1)) == 0 and str(game.call("_building_name", "circuit_assembler")) == "Montadora de circuitos", "F9 should select the circuit assembler and charge two iron plates and one circuit."):
		return false

	var assembler_cell := Vector2i(20, 20)
	var west_belt_cell := Vector2i(19, 20)
	var east_belt_cell := Vector2i(21, 20)
	var north_belt_cell := Vector2i(20, 19)
	var south_belt_cell := Vector2i(20, 21)
	var west_belt := _test_factory_building("belt", east)
	west_belt["cargo"] = "copper_wire"
	west_belt["timer"] = 0.64
	var east_belt := _test_factory_building("belt", west)
	east_belt["cargo"] = "copper_wire"
	east_belt["timer"] = 0.64
	var north_belt := _test_factory_building("belt", south)
	north_belt["cargo"] = "iron_plate"
	north_belt["timer"] = 0.64
	var south_belt := _test_factory_building("belt", north)
	south_belt["cargo"] = "copper_wire"
	south_belt["timer"] = 0.64
	var assembler := _test_factory_building("circuit_assembler", east)
	game.set("buildings", {west_belt_cell: west_belt, east_belt_cell: east_belt, north_belt_cell: north_belt, south_belt_cell: south_belt, assembler_cell: assembler})
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 0
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	var input_buffer: Dictionary = buildings[assembler_cell].get("input_buffer", {})
	if not _expect(int(input_buffer.get("copper_wire", 0)) == 2 and int(input_buffer.get("iron_plate", 0)) == 1 and str(buildings[south_belt_cell].get("cargo", "")) == "copper_wire" and int(inventory.get("circuit", 0)) == 0, "The assembler should accept mixed inputs up to the recipe limit and leave an excess wire on its belt."):
		return false
	if not _expect(str(game.call("_factory_status")) == "Montadora aguardando espaço para fios.", "The factory status should explain that an excess wire is blocked by the full assembler input."):
		return false

	var invalid_belt := _test_factory_building("belt", south)
	invalid_belt["cargo"] = "carbon_ore"
	invalid_belt["timer"] = 0.64
	var invalid_belt_cell := Vector2i(20, 19)
	game.set("buildings", {assembler_cell: buildings[assembler_cell], invalid_belt_cell: invalid_belt})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[invalid_belt_cell].get("cargo", "")) == "carbon_ore" and int(buildings[assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 2 and str(game.call("_factory_status")) == "Montadora bloqueada: aceita fios de cobre ou níquel e placas de ferro.", "The assembler should keep incompatible cargo on the belt and report why it cannot accept it."):
		return false

	var buffered_assembler: Dictionary = buildings[assembler_cell]
	buffered_assembler["timer"] = 1.48
	game.set("buildings", {assembler_cell: buffered_assembler})
	game.call("_advance_factory", 0.03)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("circuit", 0)) == 1 and (buildings[assembler_cell].get("input_buffer", {}) as Dictionary).is_empty(), "Finishing one 1.5-second cycle should consume one recipe and create one circuit; circuit=%d buffer=%s timer=%.2f." % [int(inventory.get("circuit", 0)), str(buildings[assembler_cell].get("input_buffer", {})), float(buildings[assembler_cell].get("timer", -1.0))]):
		return false
	var waiting_wire := _test_factory_building("belt", north)
	waiting_wire["cargo"] = "copper_wire"
	waiting_wire["timer"] = 0.64
	game.set("buildings", {south_belt_cell: waiting_wire, assembler_cell: buildings[assembler_cell]})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 1 and str(buildings[south_belt_cell].get("cargo", "")).is_empty(), "A waiting wire should enter the assembler after its previous recipe completes."):
		return false

	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 2
	inventory["iron_plate"] = 1
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.call("_craft_circuit")
	if not _expect(int((game.get("inventory") as Dictionary).get("circuit", 0)) == 1 and int((game.get("inventory") as Dictionary).get("copper_wire", 0)) == 0 and int((game.get("inventory") as Dictionary).get("iron_plate", 0)) == 0, "Manual circuit crafting should remain available alongside the assembler."):
		return false

	var removal_cell := Vector2i(30, 60)
	var partial_assembler := _test_factory_building("circuit_assembler", east)
	partial_assembler["input_buffer"] = {"copper_wire": 1, "iron_plate": 1}
	partial_assembler["circuit_output"] = 1
	player.position = _cell_center(removal_cell)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 0
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: partial_assembler})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("copper_wire", 0)) == 1 and int(inventory.get("iron_plate", 0)) == 2 and int(inventory.get("circuit", 0)) == 1, "Dismantling an assembler should return buffered components, its pending circuit and half of its iron-plate construction cost."):
		return false

	var save_cell := Vector2i(40, 30)
	var save_assembler := _test_factory_building("circuit_assembler", east)
	save_assembler["input_buffer"] = {"copper_wire": 2, "iron_plate": 1}
	save_assembler["timer"] = 0.7
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 0
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {save_cell: save_assembler})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the circuit-assembler save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_cell.x and int(row_variant.get("y", -1)) == save_cell.y:
				saved_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_row.get("input_buffer", {}).get("copper_wire", 0)) == 2 and int(saved_row.get("input_buffer", {}).get("iron_plate", 0)) == 1 and is_equal_approx(float(saved_row.get("timer", -1.0)), 0.7), "Save v26 should preserve the assembler input buffer and partial cycle progress."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_cell].get("input_buffer", {}).get("copper_wire", 0)) == 2 and int(buildings[save_cell].get("input_buffer", {}).get("iron_plate", 0)) == 1 and is_equal_approx(float(buildings[save_cell].get("timer", -1.0)), 0.7), "Loading v26 should restore the full recipe and its partial progress."):
		return false
	game.call("_advance_factory", 0.8)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("circuit", 0)) == 1 and (buildings[save_cell].get("input_buffer", {}) as Dictionary).is_empty(), "The restored cycle should finish once and consume its saved ingredients."):
		return false

	var migration_assembler_cell := Vector2i(50, 30)
	var migration_mill_cell := Vector2i(51, 30)
	var migration_assembler := _test_factory_building("circuit_assembler", east)
	migration_assembler["input_buffer"] = {"copper_wire": 2, "iron_plate": 1}
	migration_assembler["timer"] = 1.0
	var migration_mill := _test_factory_building("wire_mill", east)
	migration_mill["wire_output"] = 1
	game.set("buildings", {migration_assembler_cell: migration_assembler, migration_mill_cell: migration_mill})
	game.call("_save_game")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the current save for the v14 migration fixture."):
		return false
	var legacy_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(legacy_payload is Dictionary, "The v14 migration fixture should be valid JSON."):
		return false
	legacy_payload["save_version"] = 14
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("input_buffer")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v14 migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect((buildings[migration_assembler_cell].get("input_buffer", {}) as Dictionary).is_empty() and is_equal_approx(float(buildings[migration_assembler_cell].get("timer", -1.0)), 0.0) and int(buildings[migration_mill_cell].get("wire_output", 0)) == 1, "A v14 save should initialize the new assembler buffer empty and preserve existing wire-mill output."):
		return false
	return true


func _verify_nickel_wire_and_circuit(game: Node) -> bool:
	var nickel_ingot := str(game.call("_element_product_id", 28, "Ni"))
	var original_buildings: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var original_train: Dictionary = (game.get("rail_train") as Dictionary).duplicate(true)
	var original_layer := str(game.get("current_layer"))
	var original_market_side := str(game.get("market_side"))
	var original_market_selection := int(game.get("market_selection"))
	var player: Node2D = game.get_node("Player")
	var original_position := player.position
	var east := (game.get("DIRECTIONS") as Array).find(Vector2i(1, 0))
	if not _expect(east >= 0, "Nickel-wire production should use the established east-facing direction."):
		return false
	game.set("current_layer", "surface")
	var storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	var normalized_stock: Dictionary = game.call("_normalize_storage_buffer", {"nickel_wire": 2})
	var filtered_choice: Dictionary = game.call("_storage_depot_output_choice", normalized_stock, 0, "nickel_wire")
	if not _expect(storage_kinds.has("nickel_wire") and int(normalized_stock.get("nickel_wire", 0)) == 2 and str(filtered_choice.get("item", "")) == "nickel_wire" and str(game.call("_item_name", "nickel_wire")) == "fio de níquel", "Nickel wire should have a localized name and work with depot storage and filters."):
		return false
	var buy_found := false
	var sell_found := false
	game.set("market_side", "buy")
	for offer_variant in game.call("_market_offers"):
		var offer: Dictionary = offer_variant
		if str(offer.get("item", "")) == "nickel_wire" and int(offer.get("price", 0)) == 18:
			buy_found = true
	game.set("market_side", "sell")
	var trade_inventory: Dictionary = original_inventory.duplicate(true)
	trade_inventory["nickel_wire"] = 1
	game.set("inventory", trade_inventory)
	for offer_variant in game.call("_market_offers"):
		var offer: Dictionary = offer_variant
		if str(offer.get("item", "")) == "nickel_wire" and int(offer.get("price", 0)) == 12:
			sell_found = true
	if not _expect(buy_found and sell_found, "The market should support buying and selling nickel wire."):
		return false

	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["copper_wire"] = 1
	inventory["nickel_wire"] = 1
	inventory["iron_plate"] = 1
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.call("_craft_circuit")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("circuit", 0)) == 1 and int(inventory.get("copper_wire", 0)) == 0 and int(inventory.get("nickel_wire", 0)) == 0 and int(inventory.get("iron_plate", 0)) == 0, "Manual circuit crafting should consume one copper wire, one nickel wire and one iron plate."):
		return false
	var normalized_recipe: Dictionary = game.call("_normalize_circuit_input_buffer", {"copper_wire": 2, "nickel_wire": 2, "iron_plate": 1})
	if not _expect(int(normalized_recipe.get("copper_wire", 0)) == 2 and int(normalized_recipe.get("nickel_wire", 0)) == 0 and int(normalized_recipe.get("iron_plate", 0)) == 1, "The assembler should cap saved input buffers at two total wires."):
		return false

	var mill_cell := Vector2i(80, 70)
	var input_belt_cell := mill_cell + Vector2i(-1, 0)
	var input_belt := _test_factory_building("belt", east)
	input_belt["cargo"] = nickel_ingot
	input_belt["timer"] = 0.64
	var mill := _test_factory_building("wire_mill", east)
	game.set("inventory", original_inventory.duplicate(true))
	game.set("buildings", {input_belt_cell: input_belt, mill_cell: mill})
	game.call("_advance_factory", 0.02)
	var buildings: Dictionary = game.get("buildings")
	if not _expect(str(buildings[input_belt_cell].get("cargo", "")).is_empty() and str(buildings[mill_cell].get("cargo", "")) == nickel_ingot, "A belt should feed nickel ingots into the wire mill."):
		return false
	mill = buildings[mill_cell]
	mill["timer"] = 0.99
	buildings[mill_cell] = mill
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(int(inventory.get("nickel_wire", 0)) == 2 and str(buildings[mill_cell].get("cargo", "")).is_empty(), "One nickel ingot should make two nickel wires in the existing wire mill."):
		return false

	var output_mill_cell := Vector2i(90, 70)
	var output_belt_cell := output_mill_cell + Vector2i(1, 0)
	var output_downstream_cell := output_belt_cell + Vector2i(1, 0)
	var queued_mill := _test_factory_building("wire_mill", east)
	queued_mill["wire_output"] = 2
	queued_mill["wire_output_kind"] = "nickel_wire"
	var blocked_output := _test_factory_building("belt", east)
	blocked_output["cargo"] = "iron_plate"
	game.set("buildings", {output_mill_cell: queued_mill, output_belt_cell: blocked_output, output_downstream_cell: _test_factory_building("belt", east)})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[output_mill_cell].get("wire_output", 0)) == 2 and str(buildings[output_mill_cell].get("wire_output_kind", "")) == "nickel_wire", "A blocked output belt should preserve both queued nickel wires and their type."):
		return false
	if not _expect(str(game.call("_factory_status")) == "Estiradora aguardando saída: 2 fios de níquel pendentes.", "The wire-mill status should identify a blocked nickel-wire queue."):
		return false
	blocked_output = buildings[output_belt_cell]
	blocked_output["cargo"] = ""
	buildings[output_belt_cell] = blocked_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[output_belt_cell].get("cargo", "")) == "nickel_wire" and int(buildings[output_mill_cell].get("wire_output", 0)) == 1 and str(buildings[output_mill_cell].get("wire_output_kind", "")) == "nickel_wire", "The mill should route one nickel wire per output-belt slot."):
		return false

	var assembler_cell := Vector2i(80, 90)
	var assembler_input_cell := assembler_cell + Vector2i(-1, 0)
	var assembler_belt := _test_factory_building("belt", east)
	assembler_belt["cargo"] = "nickel_wire"
	assembler_belt["timer"] = 0.64
	var assembler := _test_factory_building("circuit_assembler", east)
	assembler["input_buffer"] = {"copper_wire": 1, "iron_plate": 1}
	assembler["timer"] = 0.0
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {assembler_input_cell: assembler_belt, assembler_cell: assembler})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	var assembler_buffer: Dictionary = buildings[assembler_cell].get("input_buffer", {})
	if not _expect(str(buildings[assembler_input_cell].get("cargo", "")).is_empty() and int(assembler_buffer.get("copper_wire", 0)) == 1 and int(assembler_buffer.get("nickel_wire", 0)) == 1 and int(assembler_buffer.get("iron_plate", 0)) == 1, "A nickel-wire belt should complete a mixed copper-nickel assembler recipe."):
		return false
	assembler = buildings[assembler_cell]
	assembler["timer"] = 1.48
	buildings[assembler_cell] = assembler
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.03)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("circuit", 0)) == 1 and (buildings[assembler_cell].get("input_buffer", {}) as Dictionary).is_empty(), "The mixed-wire recipe should produce one circuit and consume all three ingredients."):
		return false

	var station_a := Vector2i(18, 18)
	var station_b := Vector2i(20, 18)
	var source_depot := _test_factory_building("storage_depot", east)
	source_depot["stored_items"] = {"nickel_wire": 1}
	source_depot["storage_output_filter"] = "nickel_wire"
	var destination_depot := _test_factory_building("storage_depot", east)
	game.set("buildings", {station_a: source_depot, station_b: destination_depot})
	game.set("rail_train", {"exists": true, "route": [station_a, Vector2i(19, 18), station_b], "station_a": station_a, "station_b": station_b, "track_index": 0, "target_index": 2, "travel_direction": 1, "travel_progress": 0.0, "phase": "loading", "timer": 0.0, "cargo": [], "fuel": 1})
	game.call("_advance_rail_train", 0.66)
	game.call("_advance_rail_train", 0.66)
	var train: Dictionary = game.get("rail_train")
	if not _expect(str(train.get("phase", "")) == "moving" and (train.get("cargo", []) as Array).has("nickel_wire"), "The freight train should load nickel wire from a filtered depot."):
		return false
	game.call("_advance_rail_train", 2.0)
	game.call("_advance_rail_train", 0.66)
	buildings = game.get("buildings")
	if not _expect(int(buildings[station_b].get("stored_items", {}).get("nickel_wire", 0)) == 1, "The freight train should deliver nickel wire to the destination depot."):
		return false

	var save_cell := Vector2i(100, 70)
	var save_mill := _test_factory_building("wire_mill", east)
	save_mill["wire_output"] = 1
	save_mill["wire_output_kind"] = "nickel_wire"
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["nickel_wire"] = 4
	game.set("inventory", inventory)
	game.set("buildings", {save_cell: save_mill})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the nickel-wire save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_mill_row: Dictionary = {}
	if current_payload is Dictionary:
		for row_variant in current_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_cell.x and int(row_variant.get("y", -1)) == save_cell.y:
				saved_mill_row = row_variant
				break
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_mill_row.get("wire_output_kind", "")) == "nickel_wire" and int(current_payload.get("inventory", {}).get("nickel_wire", -1)) == 4, "The current save should preserve nickel-wire inventory and queued wire type."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_cell].get("wire_output_kind", "")) == "nickel_wire" and int((game.get("inventory") as Dictionary).get("nickel_wire", -1)) == 4, "Loading the current save should restore the nickel-wire queue and inventory."):
		return false

	var legacy_payload: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 32
	var legacy_inventory: Dictionary = (legacy_payload.get("inventory", {}) as Dictionary).duplicate(true)
	legacy_inventory.erase("nickel_wire")
	legacy_payload["inventory"] = legacy_inventory
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_cell.x and int(row_variant.get("y", -1)) == save_cell.y:
			row_variant.erase("wire_output_kind")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v32 nickel-wire migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("nickel_wire", -1)) == 0 and int(inventory.get("bronze_bar", -1)) == 0 and int(buildings[save_cell].get("wire_output", 0)) == 1 and str(buildings[save_cell].get("wire_output_kind", "")) == "copper_wire", "Loading v32 should default new stock to zero and treat old queued wires as copper."):
		return false

	var v33_payload: Dictionary = (current_payload as Dictionary).duplicate(true)
	v33_payload["save_version"] = 33
	var v33_inventory: Dictionary = (v33_payload.get("inventory", {}) as Dictionary).duplicate(true)
	v33_inventory.erase("bronze_bar")
	v33_payload["inventory"] = v33_inventory
	var v33_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(v33_file != null, "Could not write the v33 bronze migration fixture."):
		return false
	v33_file.store_string(JSON.stringify(v33_payload))
	v33_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("bronze_bar", -1)) == 0 and int(inventory.get("nickel_wire", -1)) == 4 and str(buildings[save_cell].get("wire_output_kind", "")) == "nickel_wire", "Loading v33 should initialize bronze without changing nickel stock or a typed wire queue."):
		return false

	game.set("buildings", {save_cell: save_mill})
	inventory = inventory.duplicate(true)
	inventory["nickel_wire"] = 0
	game.set("inventory", inventory)
	player.position = _cell_center(save_cell)
	game.call("_remove_building", save_cell)
	inventory = game.get("inventory")
	if not _expect(not (game.get("buildings") as Dictionary).has(save_cell) and int(inventory.get("nickel_wire", 0)) == 1, "Dismantling a wire mill should return its pending nickel wire."):
		return false

	game.set("buildings", original_buildings)
	game.set("inventory", original_inventory)
	game.set("rail_train", original_train)
	game.set("current_layer", original_layer)
	game.set("market_side", original_market_side)
	game.set("market_selection", original_market_selection)
	player.position = original_position
	return true


func _verify_circuit_assembler_belt_output(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var west := directions.find(Vector2i(-1, 0))
	if not _expect(east >= 0 and west >= 0, "Circuit output should use the established machine directions."):
		return false
	var assembler_cell := Vector2i(60, 40)
	var input_cell := assembler_cell + Vector2i(-1, 0)
	var output_cell := assembler_cell + Vector2i(1, 0)
	var assembler := _test_factory_building("circuit_assembler", east)
	assembler["input_buffer"] = {"copper_wire": 2, "iron_plate": 1}
	assembler["timer"] = 1.48
	var output_belt := _test_factory_building("belt", east)
	output_belt["cargo"] = "iron_plate"
	output_belt["timer"] = 0.64
	game.set("buildings", {assembler_cell: assembler, output_cell: output_belt})
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.call("_advance_factory", 0.03)
	var buildings: Dictionary = game.get("buildings")
	if not _expect(int(buildings[assembler_cell].get("circuit_output", 0)) == 1 and (buildings[assembler_cell].get("input_buffer", {}) as Dictionary).is_empty() and str(buildings[output_cell].get("cargo", "")) == "iron_plate" and int((game.get("inventory") as Dictionary).get("circuit", 0)) == 0, "A completed recipe should become one pending circuit when its output belt is occupied."):
		return false
	var input_belt := _test_factory_building("belt", east)
	input_belt["cargo"] = "copper_wire"
	input_belt["timer"] = 0.64
	buildings[input_cell] = input_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	var blocked_status := str(game.call("_factory_status"))
	if not _expect(int(buildings[assembler_cell].get("circuit_output", 0)) == 1 and str(buildings[input_cell].get("cargo", "")) == "copper_wire" and blocked_status == "Montadora aguardando saída: circuito pendente.", "A pending circuit should block new ingredient belts and explain the output blockage; queue=%d input=%s status=%s." % [int(buildings[assembler_cell].get("circuit_output", 0)), str(buildings[input_cell].get("cargo", "")), blocked_status]):
		return false
	output_belt = buildings[output_cell]
	output_belt["cargo"] = ""
	output_belt["timer"] = 0.0
	buildings[output_cell] = output_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[assembler_cell].get("circuit_output", 0)) == 0 and str(buildings[output_cell].get("cargo", "")) == "circuit", "The assembler should send its pending circuit first when the output belt clears."):
		return false
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[input_cell].get("cargo", "")).is_empty() and int(buildings[assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 1, "Ingredient belts should resume after the pending output is delivered."):
		return false
	var depot_cell := assembler_cell + Vector2i(2, 0)
	var depot := _test_factory_building("storage_depot", east)
	buildings[depot_cell] = depot
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.66)
	buildings = game.get("buildings")
	if not _expect(int(buildings[depot_cell].get("stored_items", {}).get("circuit", 0)) == 1 and str(buildings[output_cell].get("cargo", "")).is_empty(), "A circuit should travel from the assembler to a downstream storage depot; stored=%s belt=%s status=%s." % [str(buildings[depot_cell].get("stored_items", {})), str(buildings[output_cell].get("cargo", "")), str(game.call("_factory_status"))]):
		return false

	var save_assembler_cell := Vector2i(70, 40)
	var save_output_cell := save_assembler_cell + Vector2i(1, 0)
	var save_assembler := _test_factory_building("circuit_assembler", east)
	save_assembler["input_buffer"] = {"copper_wire": 1}
	save_assembler["circuit_output"] = 1
	var save_output_belt := _test_factory_building("belt", east)
	save_output_belt["cargo"] = "iron_plate"
	var save_depot_cell := Vector2i(75, 40)
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"circuit": 2}
	var save_mill_cell := Vector2i(73, 40)
	var save_mill := _test_factory_building("wire_mill", east)
	save_mill["wire_output"] = 1
	game.set("buildings", {save_assembler_cell: save_assembler, save_output_cell: save_output_belt, save_depot_cell: save_depot, save_mill_cell: save_mill})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the circuit-output save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_assembler_cell.x and int(row_variant.get("y", -1)) == save_assembler_cell.y:
				saved_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_row.get("circuit_output", 0)) == 1, "Save v26 should preserve the circuit assembler's pending output."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2 and int(buildings[save_mill_cell].get("wire_output", 0)) == 1, "Loading v26 should restore the pending circuit while retaining existing depot and wire-mill data."):
		return false
	save_output_belt = buildings[save_output_cell]
	save_output_belt["cargo"] = ""
	save_output_belt["timer"] = 0.0
	buildings[save_output_cell] = save_output_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_assembler_cell].get("circuit_output", 0)) == 0 and str(buildings[save_output_cell].get("cargo", "")) == "circuit" and int(buildings[save_assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 1, "A loaded output queue should clear before using its saved ingredient buffer."):
		return false

	var migration_assembler: Dictionary = buildings[save_assembler_cell]
	migration_assembler["circuit_output"] = 1
	buildings[save_assembler_cell] = migration_assembler
	var migration_mill: Dictionary = buildings[save_mill_cell]
	migration_mill["wire_output"] = 1
	buildings[save_mill_cell] = migration_mill
	save_output_belt = buildings[save_output_cell]
	save_output_belt["cargo"] = "iron_plate"
	buildings[save_output_cell] = save_output_belt
	game.set("buildings", buildings)
	game.call("_save_game")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v16 circuit-output migration fixture."):
		return false
	var legacy_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(legacy_payload is Dictionary, "The v16 migration fixture should be valid JSON."):
		return false
	legacy_payload["save_version"] = 16
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("circuit_output")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v16 circuit-output migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	var migrated_assembler: Dictionary = buildings[save_assembler_cell]
	var migrated_depot: Dictionary = buildings[save_depot_cell]
	var migrated_mill: Dictionary = buildings[save_mill_cell]
	if not _expect(int(migrated_assembler.get("circuit_output", -1)) == 0 and int(migrated_assembler.get("input_buffer", {}).get("copper_wire", 0)) == 1 and int(migrated_depot.get("stored_items", {}).get("circuit", 0)) == 2 and int(migrated_mill.get("wire_output", 0)) == 1, "A v16 save should default the new queue to empty and preserve assembler input, depot storage and wire-mill output; queue=%d input=%s depot=%s mill=%d." % [int(migrated_assembler.get("circuit_output", -1)), str(migrated_assembler.get("input_buffer", {})), str(migrated_depot.get("stored_items", {})), int(migrated_mill.get("wire_output", 0))]):
		return false
	return true


func _verify_storage_depot(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var west := directions.find(Vector2i(-1, 0))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and west >= 0 and south >= 0, "Storage depots should accept belts from the existing directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var build_cell := Vector2i(14, 24)
	player.position = _cell_center(build_cell)
	game.set("current_layer", "surface")
	game.set("buildings", {})
	game.set("villagers", {})
	game.set("vehicle_state", {"exists": false, "position": Vector2.ZERO, "fuel": 0, "fuel_timer": 0.0, "mounted": false})
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources.erase(build_cell)
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[build_cell] = 0
	game.set("terrain", terrain)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["wood"] = 4
	inventory["stone"] = 2
	game.set("inventory", inventory)
	var build_key := InputEventKey.new()
	build_key.pressed = true
	build_key.keycode = KEY_F10
	game.call("_input", build_key)
	game.call("_place_building", build_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(build_cell, {}).get("kind", "")) == "storage_depot" and int(inventory.get("wood", -1)) == 0 and int(inventory.get("stone", -1)) == 0 and str(game.call("_building_name", "storage_depot")) == "Depósito de carga", "F10 should place the storage depot and charge four wood and two stone."):
		return false

	var depot_cell := Vector2i(20, 20)
	var west_belt_cell := Vector2i(19, 20)
	var north_belt_cell := Vector2i(20, 19)
	var depot := _test_factory_building("storage_depot", east)
	depot["stored_items"] = {"iron_plate": 18, "circuit": 1}
	var west_belt := _test_factory_building("belt", east)
	west_belt["cargo"] = "copper_wire"
	west_belt["timer"] = 0.64
	var north_belt := _test_factory_building("belt", south)
	north_belt["cargo"] = "carbon_ore"
	north_belt["timer"] = 0.64
	game.set("buildings", {west_belt_cell: west_belt, north_belt_cell: north_belt, depot_cell: depot})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	var stored_items: Dictionary = depot.get("stored_items", {})
	var held_belts := 0
	for belt_cell in [west_belt_cell, north_belt_cell]:
		if not str(buildings[belt_cell].get("cargo", "")).is_empty():
			held_belts += 1
	if not _expect(_storage_count_for_test(stored_items) == 20 and held_belts == 1 and str(game.call("_factory_status")) == "Depósito cheio: a esteira aguarda espaço.", "The depot should accept mixed items only until its 20-unit capacity and leave excess on a belt."):
		return false

	var invalid_cell := Vector2i(20, 19)
	var invalid_belt := _test_factory_building("belt", south)
	invalid_belt["cargo"] = "unknown_item"
	invalid_belt["timer"] = 0.64
	game.set("buildings", {depot_cell: depot, invalid_cell: invalid_belt})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[invalid_cell].get("cargo", "")) == "unknown_item" and str(game.call("_factory_status")) == "Depósito bloqueado: item desconhecido no inventário.", "An item absent from inventory should stay on its belt and be reported as incompatible."):
		return false
	if not _expect(game.call("_nearest_storage_depot", _cell_center(depot_cell + Vector2i(4, 0)), TILE_SIZE * 1.6) == Vector2i(-1, -1), "The storage depot should be usable only inside the established interaction radius."):
		return false
	var generator_cell := depot_cell + Vector2i(1, 0)
	var nearby_generator := _test_factory_building("power_generator")
	game.set("buildings", {depot_cell: buildings[depot_cell], generator_cell: nearby_generator})
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["carbon_ore"] = 1
	game.set("inventory", inventory)
	player.position = _cell_center(generator_cell) + Vector2(6.0, 0.0)
	var competing_interact_key := InputEventKey.new()
	competing_interact_key.pressed = true
	competing_interact_key.keycode = KEY_E
	game.call("_input", competing_interact_key)
	buildings = game.get("buildings")
	if not _expect(int(buildings[generator_cell].get("power_charge", 0)) == 1 and _storage_count_for_test(buildings[depot_cell].get("stored_items", {})) == 20, "E should keep targeting the nearest generator when it is closer than a loaded depot."):
		return false

	var stored_before_collection: Dictionary = (buildings[depot_cell].get("stored_items", {}) as Dictionary).duplicate(true)
	var expected_total := _storage_count_for_test(stored_before_collection)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	for item in ["iron_plate", "circuit", "copper_wire", "carbon_ore"]:
		inventory[item] = 0
	game.set("inventory", inventory)
	player.position = _cell_center(depot_cell)
	game.set("buildings", {depot_cell: buildings[depot_cell]})
	var interact_key := InputEventKey.new()
	interact_key.pressed = true
	interact_key.keycode = KEY_E
	game.call("_input", interact_key)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	var collected_total := 0
	for item in ["iron_plate", "circuit", "copper_wire", "carbon_ore"]:
		collected_total += int(inventory.get(item, 0))
	if not _expect((buildings[depot_cell].get("stored_items", {}) as Dictionary).is_empty() and collected_total == expected_total and str(game.call("_factory_status")) == "Depósito vazio: direcione uma esteira para ele.", "Pressing E near the depot should collect its entire buffer and leave the depot empty."):
		return false

	var removal_cell := Vector2i(30, 60)
	var removal_depot := _test_factory_building("storage_depot", east)
	removal_depot["stored_items"] = {"wood": 3, "stone": 2}
	player.position = _cell_center(removal_cell)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["wood"] = 0
	inventory["stone"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: removal_depot})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("wood", 0)) == 5 and int(inventory.get("stone", 0)) == 3, "Dismantling the depot should return its contents and half of the construction cost."):
		return false

	var save_cell := Vector2i(40, 30)
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"copper_wire": 2, "iron_plate": 3}
	game.set("buildings", {save_cell: save_depot})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the storage-depot save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_cell.x and int(row_variant.get("y", -1)) == save_cell.y:
				saved_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_row.get("stored_items", {}).get("copper_wire", 0)) == 2 and int(saved_row.get("stored_items", {}).get("iron_plate", 0)) == 3, "Save v26 should persist every stored item in the depot."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_cell].get("stored_items", {}).get("copper_wire", 0)) == 2 and int(buildings[save_cell].get("stored_items", {}).get("iron_plate", 0)) == 3, "Loading v26 should restore the depot's stored items."):
		return false

	var migration_depot_cell := Vector2i(50, 30)
	var migration_assembler_cell := Vector2i(51, 30)
	var migration_mill_cell := Vector2i(52, 30)
	var migration_depot := _test_factory_building("storage_depot", east)
	migration_depot["stored_items"] = {"iron_plate": 5}
	var migration_assembler := _test_factory_building("circuit_assembler", east)
	migration_assembler["input_buffer"] = {"copper_wire": 2, "iron_plate": 1}
	var migration_mill := _test_factory_building("wire_mill", east)
	migration_mill["wire_output"] = 1
	game.set("buildings", {migration_depot_cell: migration_depot, migration_assembler_cell: migration_assembler, migration_mill_cell: migration_mill})
	game.call("_save_game")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v15 storage-depot migration fixture."):
		return false
	var legacy_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(legacy_payload is Dictionary, "The v15 migration fixture should be valid JSON."):
		return false
	legacy_payload["save_version"] = 15
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("stored_items")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v15 migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect((buildings[migration_depot_cell].get("stored_items", {}) as Dictionary).is_empty() and int(buildings[migration_assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 2 and int(buildings[migration_mill_cell].get("wire_output", 0)) == 1, "Loading v15 should initialize depot storage empty while preserving the assembler and wire-mill buffers."):
		return false
	return true


func _verify_storage_depot_output(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var north := directions.find(Vector2i(0, -1))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and north >= 0 and south >= 0, "The depot output should use the existing cardinal directions."):
		return false
	game.set("current_layer", "surface")
	var depot_cell := Vector2i(24, 25)
	var output_cell := depot_cell + Vector2i(1, 0)
	var depot := _test_factory_building("storage_depot", east)
	depot["stored_items"] = {"wood": 1, "copper_ore": 1}
	var output_belt := _test_factory_building("fast_belt", east)
	game.set("buildings", {depot_cell: depot, output_cell: output_belt})
	game.call("_advance_factory", 0.01)
	var buildings: Dictionary = game.get("buildings")
	depot = buildings[depot_cell]
	output_belt = buildings[output_cell]
	var stored_items: Dictionary = depot.get("stored_items", {})
	if not _expect(str(output_belt.get("cargo", "")) == "wood" and int(stored_items.get("wood", 0)) == 0 and int(stored_items.get("copper_ore", 0)) == 1 and int(depot.get("storage_output_next_item", -1)) == 1, "An aligned fast belt should receive one depot item and advance the circular preference."):
		return false
	output_belt["cargo"] = ""
	output_belt["timer"] = 0.0
	stored_items["wood"] = 1
	depot["stored_items"] = stored_items
	buildings[depot_cell] = depot
	buildings[output_cell] = output_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	output_belt = buildings[output_cell]
	stored_items = depot.get("stored_items", {})
	if not _expect(str(output_belt.get("cargo", "")) == "copper_ore" and int(stored_items.get("wood", 0)) == 1 and int(stored_items.get("copper_ore", 0)) == 0 and int(depot.get("storage_output_next_item", -1)) == 3, "Circular output should skip empty types and let a less frequent item pass a replenished wood stock."):
		return false
	output_belt["cargo"] = ""
	output_belt["timer"] = 0.0
	buildings[output_cell] = output_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	output_belt = buildings[output_cell]
	if not _expect(str(output_belt.get("cargo", "")) == "wood" and _storage_count_for_test(depot.get("stored_items", {})) == 0 and int(depot.get("storage_output_next_item", -1)) == 1, "Circular depot output should wrap to a stocked type after visiting the item list."):
		return false

	var common_depot_cell := Vector2i(27, 25)
	var common_output_cell := common_depot_cell + Vector2i(1, 0)
	var common_depot := _test_factory_building("storage_depot", east)
	common_depot["stored_items"] = {"stone": 1}
	var common_belt := _test_factory_building("belt", east)
	game.set("buildings", {common_depot_cell: common_depot, common_output_cell: common_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[common_output_cell].get("cargo", "")) == "stone" and int(buildings[common_depot_cell].get("stored_items", {}).get("stone", 0)) == 0, "A common aligned belt should also receive one stored item."):
		return false

	var blocked_cell := Vector2i(35, 30)
	var blocked_output_cell := blocked_cell + Vector2i(0, -1)
	var blocked_depot := _test_factory_building("storage_depot", north)
	blocked_depot["stored_items"] = {"iron_plate": 1}
	blocked_depot["storage_output_next_item"] = 7
	game.set("buildings", {blocked_cell: blocked_depot})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_cell].get("stored_items", {}).get("iron_plate", 0)) == 1 and int(buildings[blocked_cell].get("storage_output_next_item", -1)) == 7, "A depot without an output belt should preserve stock and its circular preference."):
		return false
	var misaligned_output := _test_factory_building("belt", south)
	game.set("buildings", {blocked_cell: blocked_depot, blocked_output_cell: misaligned_output})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_cell].get("stored_items", {}).get("iron_plate", 0)) == 1 and int(buildings[blocked_cell].get("storage_output_next_item", -1)) == 7 and str(game.call("_factory_status")) == "Depósito bloqueado: alinhe a esteira com a seta.", "A depot should keep its stock and report an output belt that faces the wrong way."):
		return false
	var occupied_output: Dictionary = buildings[blocked_output_cell]
	occupied_output["direction"] = north
	occupied_output["cargo"] = "stone"
	buildings[blocked_output_cell] = occupied_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_cell].get("stored_items", {}).get("iron_plate", 0)) == 1 and int(buildings[blocked_cell].get("storage_output_next_item", -1)) == 7 and str(game.call("_factory_status")).contains("aguardando espaço na saída"), "An occupied output belt should leave the depot stock and preference unchanged."):
		return false
	occupied_output = buildings[blocked_output_cell]
	occupied_output["cargo"] = ""
	occupied_output["timer"] = 0.0
	buildings[blocked_output_cell] = occupied_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_cell].get("stored_items", {}).get("iron_plate", 0)) == 0 and str(buildings[blocked_output_cell].get("cargo", "")) == "iron_plate" and int(buildings[blocked_cell].get("storage_output_next_item", -1)) == 7, "Clearing the output should transfer exactly one item and then advance the preference."):
		return false

	var save_depot_cell := Vector2i(45, 30)
	var save_crossing_cell := Vector2i(47, 30)
	var save_merger_cell := Vector2i(48, 30)
	var save_depot := _test_factory_building("storage_depot", north)
	save_depot["stored_items"] = {"wood": 2, "iron_plate": 1}
	save_depot["storage_output_next_item"] = 7
	var save_crossing := _test_factory_building("belt_crossing", east)
	save_crossing["cross_horizontal_cargo"] = "copper_ore"
	save_crossing["cross_horizontal_direction"] = east
	var save_merger := _test_factory_building("belt_merger", east)
	save_merger["cargo"] = "circuit"
	save_merger["merger_input_priority"] = 2
	game.set("buildings", {save_depot_cell: save_depot, save_crossing_cell: save_crossing, save_merger_cell: save_merger})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 storage-output save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_depot_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and Vector2i(int(row_variant.get("x", -1)), int(row_variant.get("y", -1))) == save_depot_cell:
				saved_depot_row = row_variant
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_depot_row.get("direction", -1)) == north and int(saved_depot_row.get("storage_output_next_item", -1)) == 7 and int(saved_depot_row.get("stored_items", {}).get("wood", 0)) == 2 and int(saved_depot_row.get("stored_items", {}).get("iron_plate", 0)) == 1, "Save v26 should preserve depot stock, direction and the next circular item."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_depot_cell].get("storage_output_next_item", -1)) == 7 and int(buildings[save_depot_cell].get("stored_items", {}).get("wood", 0)) == 2 and int(buildings[save_depot_cell].get("direction", -1)) == north and str(buildings[save_crossing_cell].get("cross_horizontal_cargo", "")) == "copper_ore" and int(buildings[save_merger_cell].get("merger_input_priority", -1)) == 2, "Loading v26 should restore the depot and preserve existing crossing and merger data."):
		return false
	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 22
	for legacy_row_variant in legacy_payload.get("buildings", []):
		if legacy_row_variant is Dictionary and str(legacy_row_variant.get("kind", "")) == "storage_depot":
			legacy_row_variant.erase("storage_output_next_item")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v22 storage-output migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_depot_cell].get("storage_output_next_item", -1)) == 0 and int(buildings[save_depot_cell].get("stored_items", {}).get("wood", 0)) == 2 and int(buildings[save_depot_cell].get("stored_items", {}).get("iron_plate", 0)) == 1 and int(buildings[save_depot_cell].get("direction", -1)) == north and str(buildings[save_crossing_cell].get("cross_horizontal_cargo", "")) == "copper_ore" and int(buildings[save_merger_cell].get("merger_input_priority", -1)) == 2, "Loading v22 should start depot output at the first item while preserving stock and previous factory buffers."):
		return false
	return true


func _verify_storage_depot_output_filter(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var north := directions.find(Vector2i(0, -1))
	if not _expect(east >= 0 and north >= 0, "The depot filter should use the existing directions."):
		return false
	game.set("current_layer", "surface")
	var player: Node2D = game.get_node("Player")
	var depot_cell := Vector2i(26, 35)
	var output_cell := depot_cell + Vector2i(1, 0)
	var biomes: Dictionary = game.get("biomes")
	biomes[depot_cell] = "forest"
	biomes[output_cell] = "forest"
	game.set("biomes", biomes)
	player.position = _cell_center(depot_cell)
	var depot := _test_factory_building("storage_depot", east)
	depot["stored_items"] = {"wood": 1, "iron_plate": 1}
	var output_belt := _test_factory_building("belt", east)
	game.set("buildings", {depot_cell: depot, output_cell: output_belt})
	var filter_key := InputEventKey.new()
	filter_key.pressed = true
	filter_key.keycode = KEY_M
	game.call("_input", filter_key)
	var buildings: Dictionary = game.get("buildings")
	depot = buildings[depot_cell]
	if not _expect(str(depot.get("storage_output_filter", "")) == "wood" and int(depot.get("stored_items", {}).get("wood", 0)) == 1 and int(depot.get("stored_items", {}).get("iron_plate", 0)) == 1, "M should select the first stocked item without consuming it."):
		return false
	game.call("_input", filter_key)
	buildings = game.get("buildings")
	if not _expect(str(buildings[depot_cell].get("storage_output_filter", "")) == "iron_plate", "M should cycle stocked item types in the factory's stable order."):
		return false
	game.call("_input", filter_key)
	buildings = game.get("buildings")
	if not _expect(str(buildings[depot_cell].get("storage_output_filter", "")) == "", "M should return to unfiltered round-robin after the last stocked type."):
		return false
	game.call("_input", filter_key)
	buildings = game.get("buildings")
	if not _expect(str(buildings[depot_cell].get("storage_output_filter", "")) == "wood", "M should wrap from unfiltered mode to the first stocked type."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	output_belt = buildings[output_cell]
	if not _expect(str(output_belt.get("cargo", "")) == "wood" and int(depot.get("stored_items", {}).get("wood", 0)) == 0 and int(depot.get("stored_items", {}).get("iron_plate", 0)) == 1 and str(depot.get("storage_output_filter", "")) == "wood", "An active filter should export only its item and retain other types."):
		return false
	output_belt["cargo"] = ""
	output_belt["timer"] = 0.0
	buildings[output_cell] = output_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	output_belt = buildings[output_cell]
	if not _expect(str(output_belt.get("cargo", "")).is_empty() and int(depot.get("stored_items", {}).get("iron_plate", 0)) == 1 and str(depot.get("storage_output_filter", "")) == "wood" and str(game.call("_factory_status")).contains("aguardando estoque"), "An empty filtered stock should wait without leaking another item."):
		return false
	game.call("_input", filter_key)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	if not _expect(str(depot.get("storage_output_filter", "")) == "iron_plate", "M should select the next available type when the filtered item has run out."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	depot = buildings[depot_cell]
	output_belt = buildings[output_cell]
	if not _expect(str(output_belt.get("cargo", "")) == "iron_plate" and int(depot.get("stored_items", {}).get("iron_plate", 0)) == 0 and int(depot.get("storage_output_next_item", -1)) == 7, "The next filter should export only its matching item and preserve circular progress."):
		return false
	game.call("_input", filter_key)
	buildings = game.get("buildings")
	if not _expect(str(buildings[depot_cell].get("storage_output_filter", "")) == "", "M should clear the filter when no types remain in storage."):
		return false
	game.call("_input", filter_key)
	if not _expect(str(game.get("status_message")).contains("Guarde um item"), "M should explain that an empty depot needs stock before it can be filtered."):
		return false
	game.set("buildings", {})
	game.call("_input", filter_key)
	if not _expect(str(game.get("status_message")).contains("Aproxime-se de um depósito"), "M without a nearby depot should explain how to use the filter."):
		return false

	var save_depot_cell := Vector2i(46, 35)
	var save_depot := _test_factory_building("storage_depot", north)
	save_depot["stored_items"] = {"wood": 2, "iron_plate": 1}
	save_depot["storage_output_next_item"] = 7
	save_depot["storage_output_filter"] = "copper_ore"
	game.set("buildings", {save_depot_cell: save_depot})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 storage-filter save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_depot_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and Vector2i(int(row_variant.get("x", -1)), int(row_variant.get("y", -1))) == save_depot_cell:
				saved_depot_row = row_variant
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_depot_row.get("storage_output_filter", "")) == "copper_ore" and int(saved_depot_row.get("storage_output_next_item", -1)) == 7 and int(saved_depot_row.get("stored_items", {}).get("wood", 0)) == 2 and int(saved_depot_row.get("direction", -1)) == north, "Save v26 should persist the filter, stock, direction and circular preference."):
		return false
	game.call("_load_game")
	var buildings_after_load: Dictionary = game.get("buildings")
	if not _expect(str(buildings_after_load[save_depot_cell].get("storage_output_filter", "")) == "copper_ore" and int(buildings_after_load[save_depot_cell].get("stored_items", {}).get("wood", 0)) == 2 and int(buildings_after_load[save_depot_cell].get("storage_output_next_item", -1)) == 7 and int(buildings_after_load[save_depot_cell].get("direction", -1)) == north, "Loading v26 should restore the filter and preserve all existing depot state."):
		return false
	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 23
	for legacy_row_variant in legacy_payload.get("buildings", []):
		if legacy_row_variant is Dictionary and str(legacy_row_variant.get("kind", "")) == "storage_depot":
			legacy_row_variant.erase("storage_output_filter")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v23 storage-filter migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings_after_load = game.get("buildings")
	if not _expect(str(buildings_after_load[save_depot_cell].get("storage_output_filter", "")) == "" and int(buildings_after_load[save_depot_cell].get("storage_output_next_item", -1)) == 7 and int(buildings_after_load[save_depot_cell].get("stored_items", {}).get("wood", 0)) == 2 and int(buildings_after_load[save_depot_cell].get("direction", -1)) == north, "Loading v23 should default to no filter and preserve the previous depot state."):
		return false
	return true


func _verify_rail_train(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	if not _expect(east >= 0, "The freight train should use the existing cardinal directions."):
		return false
	var station_a := Vector2i(20, 20)
	var station_b := Vector2i(25, 20)
	var locomotive_cell := Vector2i(21, 20)
	var south := directions.find(Vector2i(0, 1))
	if not _expect(south >= 0, "The depot export belt should use the established south direction."):
		return false
	var buildings: Dictionary = {
		station_a: _test_factory_building("storage_depot", east),
		station_b: _test_factory_building("storage_depot", east),
	}
	for x in range(21, 25):
		buildings[Vector2i(x, 20)] = _test_factory_building("rail_track")
	var player: Node2D = game.get_node("Player")
	player.position = _cell_center(locomotive_cell)
	game.set("current_layer", "surface")
	game.set("market_open", false)
	game.set("villagers", {})
	game.set("vehicle_state", game.call("_default_vehicle_state"))
	game.set("rail_train", game.call("_default_rail_train_state"))
	game.set("buildings", buildings)
	var shift_five := InputEventKey.new()
	shift_five.pressed = true
	shift_five.keycode = KEY_5
	shift_five.shift_pressed = true
	game.call("_input", shift_five)
	if not _expect(str(game.get("selected_building")) == "rail_track" and game.call("_building_cost", "rail_track") == {"iron_plate": 1, "wood": 1}, "Shift+5 should select affordable track segments made with existing materials."):
		return false
	var shift_six := InputEventKey.new()
	shift_six.pressed = true
	shift_six.keycode = KEY_6
	shift_six.shift_pressed = true
	game.call("_input", shift_six)
	game.set("direction_index", east)
	if not _expect(str(game.get("selected_building")) == "rail_locomotive" and game.call("_building_cost", "rail_locomotive") == {"steel_plate": 4, "circuit": 2, "bronze_bar": 2}, "Shift+6 should select the locomotive and show its steel/circuit/bronze cost."):
		return false
	var route: Dictionary = game.call("_build_rail_route", locomotive_cell, east)
	if not _expect(bool(route.get("valid", false)) and route.get("route", []).size() == 4 and route.get("station_a") == station_a and route.get("station_b") == station_b, "A straight line with two depot endpoints should produce a complete four-tile route."):
		return false
	var broken := buildings.duplicate(true)
	broken.erase(Vector2i(23, 20))
	game.set("buildings", broken)
	if not _expect(not bool(game.call("_build_rail_route", locomotive_cell, east).get("valid", false)), "A missing track segment should invalidate a freight route."):
		return false
	var curved := buildings.duplicate(true)
	curved.erase(Vector2i(23, 20))
	curved[Vector2i(22, 21)] = _test_factory_building("rail_track")
	curved[Vector2i(22, 22)] = _test_factory_building("rail_track")
	game.set("buildings", curved)
	if not _expect(not bool(game.call("_build_rail_route", locomotive_cell, east).get("valid", false)), "A curved rail should not be accepted as a route."):
		return false
	var branched := buildings.duplicate(true)
	branched[Vector2i(22, 21)] = _test_factory_building("rail_track")
	game.set("buildings", branched)
	if not _expect(not bool(game.call("_build_rail_route", locomotive_cell, east).get("valid", false)), "A rail branch should invalidate the route."):
		return false
	var third_station := buildings.duplicate(true)
	third_station.erase(Vector2i(23, 20))
	third_station[Vector2i(23, 20)] = _test_factory_building("storage_depot", east)
	game.set("buildings", third_station)
	if not _expect(not bool(game.call("_build_rail_route", locomotive_cell, east).get("valid", false)), "A third depot joined to the rail line should invalidate it."):
		return false
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["steel_plate"] = 4
	inventory["circuit"] = 2
	inventory["bronze_bar"] = 2
	inventory["refined_fuel"] = 1
	inventory["carbon_ore"] = 4
	game.set("inventory", inventory)
	game.set("buildings", broken)
	game.call("_place_building", locomotive_cell)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("steel_plate", 0)) == 4 and int(inventory.get("circuit", 0)) == 2 and int(inventory.get("bronze_bar", 0)) == 2 and not bool(game.get("rail_train").get("exists", false)), "Rejecting a broken route should neither install the train nor charge its materials."):
		return false
	game.set("buildings", buildings)
	var source: Dictionary = buildings[station_a]
	source["stored_items"] = {"iron_plate": 9, "copper_plate": 2}
	source["storage_output_filter"] = "iron_plate"
	source["direction"] = south
	var source_output_cell := station_a + Vector2i(0, 1)
	buildings[source_output_cell] = _test_factory_building("belt", south)
	var destination: Dictionary = buildings[station_b]
	destination["stored_items"] = {"iron_plate": 18}
	buildings[station_a] = source
	buildings[station_b] = destination
	game.set("buildings", buildings)
	game.call("_place_building", locomotive_cell)
	var train: Dictionary = game.get("rail_train")
	inventory = game.get("inventory")
	if not _expect(bool(train.get("exists", false)) and str(train.get("phase", "")) == "loading" and int(inventory.get("steel_plate", -1)) == 0 and int(inventory.get("circuit", -1)) == 0 and int(inventory.get("bronze_bar", -1)) == 0, "A valid route should install the locomotive and charge its materials once."):
		return false
	game.call("_remove_building", Vector2i(22, 20))
	if not _expect(str((game.get("buildings") as Dictionary)[Vector2i(22, 20)].get("kind", "")) == "rail_track", "Removing a track used by an installed train should leave its route intact."):
		return false
	game.call("_advance_factory", 0.66)
	for _item_index in range(7):
		game.call("_advance_rail_train", 0.66)
	game.call("_advance_rail_train", 0.66)
	train = game.get("rail_train")
	buildings = game.get("buildings")
	if not _expect(str(train.get("phase", "")) == "waiting_fuel" and (train.get("cargo", []) as Array).size() == 8 and int(buildings[station_a].get("stored_items", {}).get("iron_plate", 0)) == 0 and int(buildings[station_a].get("stored_items", {}).get("copper_plate", 0)) == 2 and int(buildings[station_a].get("storage_output_next_item", -1)) == 7 and str(buildings[source_output_cell].get("cargo", "")) == "iron_plate", "The train and belt should share stock/cursor without loss, load up to eight filtered items, and leave other stock untouched."):
		return false
	var refuel_key := InputEventKey.new()
	refuel_key.pressed = true
	refuel_key.keycode = KEY_E
	game.call("_input", refuel_key)
	train = game.get("rail_train")
	inventory = game.get("inventory")
	if not _expect(str(train.get("phase", "")) == "moving" and int(train.get("fuel", 0)) == 2 and int(inventory.get("refined_fuel", -1)) == 0, "E near the train should use refined fuel for three units, spend one to resume and preserve the two-unit remainder."):
		return false
	game.call("_refuel_rail_train")
	game.call("_refuel_rail_train")
	train = game.get("rail_train")
	inventory = game.get("inventory")
	if not _expect(int(train.get("fuel", 0)) == 4 and int(inventory.get("carbon_ore", -1)) == 2, "Carbon should add one unit per use and the train reserve should stop at four."):
		return false
	game.set("current_layer", "cave")
	game.call("_advance_rail_train", 2.0)
	game.set("current_layer", "surface")
	train = game.get("rail_train")
	if not _expect(str(train.get("phase", "")) == "unloading" and int(train.get("fuel", 0)) == 4 and int(train.get("track_index", -1)) == 3, "The train should reach the second station after moving across the route, even while the player explores the cave."):
		return false
	game.call("_advance_rail_train", 0.66)
	game.call("_advance_rail_train", 0.66)
	game.call("_advance_rail_train", 0.66)
	train = game.get("rail_train")
	buildings = game.get("buildings")
	if not _expect((train.get("cargo", []) as Array).size() == 6 and int(buildings[station_b].get("stored_items", {}).get("iron_plate", 0)) == 20 and str(train.get("phase", "")) == "unloading", "A full destination should keep undelivered cargo on the train without exceeding depot capacity."):
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the rail train save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_payload.get("rail_train", {}).get("fuel", -1)) == 4 and (saved_payload.get("rail_train", {}).get("cargo", []) as Array).size() == 6, "Save v27 should persist the route, remaining cargo and fuel reservation."):
		return false
	game.set("rail_train", game.call("_default_rail_train_state"))
	game.set("buildings", {})
	game.call("_load_game")
	train = game.get("rail_train")
	buildings = game.get("buildings")
	if not _expect(bool(train.get("exists", false)) and str(train.get("phase", "")) == "unloading" and (train.get("cargo", []) as Array).size() == 6 and int(train.get("fuel", 0)) == 4 and buildings.has(Vector2i(24, 20)), "Loading v27 should restore the train, blocked delivery, cargo, track and fuel state."):
		return false
	destination = buildings[station_b]
	destination["stored_items"] = {"iron_plate": 12}
	buildings[station_b] = destination
	game.set("buildings", buildings)
	for _item_index in range(6):
		game.call("_advance_rail_train", 0.66)
	train = game.get("rail_train")
	buildings = game.get("buildings")
	if not _expect((train.get("cargo", []) as Array).is_empty() and str(train.get("phase", "")) == "moving" and int(train.get("target_index", -1)) == 0 and int(train.get("fuel", 0)) == 3 and int(buildings[station_b].get("stored_items", {}).get("iron_plate", 0)) == 18, "Freeing space should let the train finish delivery and spend one unit on its return trip."):
		return false
	source = buildings[station_a]
	source["stored_items"] = {"iron_plate": 3, "copper_plate": 2}
	buildings[station_a] = source
	game.set("buildings", buildings)
	game.call("_advance_rail_train", 2.0)
	train = game.get("rail_train")
	if not _expect(str(train.get("phase", "")) == "loading" and int(train.get("track_index", -1)) == 0, "An empty return trip should arrive ready to load the other depot."):
		return false
	for _item_index in range(3):
		game.call("_advance_rail_train", 0.66)
	train = game.get("rail_train")
	if not _expect((train.get("cargo", []) as Array).size() == 3 and int((game.get("buildings") as Dictionary)[station_a].get("stored_items", {}).get("iron_plate", 0)) == 0, "The train should pick up a new shipment on its return visit."):
		return false
	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 26
	legacy_payload.erase("rail_train")
	var legacy_buildings: Array = []
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary and str(row_variant.get("kind", "")) != "rail_track":
			legacy_buildings.append(row_variant)
	legacy_payload["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not create the v26 rail migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	train = game.get("rail_train")
	buildings = game.get("buildings")
	var has_legacy_track := false
	for building_variant in buildings.values():
		if str(building_variant.get("kind", "")) == "rail_track":
			has_legacy_track = true
			break
	if not _expect(not bool(train.get("exists", false)) and not has_legacy_track, "Loading a v26 save should start without the new track and locomotive state."):
		return false
	return true


func _verify_belt_splitter(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var west := directions.find(Vector2i(-1, 0))
	var north := directions.find(Vector2i(0, -1))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and west >= 0 and north >= 0 and south >= 0, "The belt splitter should use all four established directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var build_cell := Vector2i(15, 26)
	player.position = _cell_center(build_cell)
	game.set("current_layer", "surface")
	game.set("buildings", {})
	game.set("vehicle_state", {"exists": false, "position": Vector2.ZERO, "fuel": 0, "fuel_timer": 0.0, "mounted": false})
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources.erase(build_cell)
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[build_cell] = 0
	game.set("terrain", terrain)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 4
	inventory["circuit"] = 2
	inventory["aluminum_plate"] = 2
	game.set("inventory", inventory)
	var build_key := InputEventKey.new()
	build_key.pressed = true
	build_key.keycode = KEY_F11
	game.call("_input", build_key)
	game.call("_place_building", build_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(build_cell, {}).get("kind", "")) == "belt_splitter" and int(inventory.get("iron_plate", -1)) == 2 and int(inventory.get("circuit", -1)) == 1 and str(game.call("_building_name", "belt_splitter")) == "Distribuidor de correias", "F11 should place the splitter for two iron plates and one circuit."):
		return false

	var splitter_cell := Vector2i(25, 26)
	var input_cell := splitter_cell + Vector2i(-1, 0)
	var misaligned_cell := splitter_cell + Vector2i(1, 0)
	var splitter := _test_factory_building("belt_splitter", east)
	var misaligned_belt := _test_factory_building("belt", west)
	misaligned_belt["cargo"] = "iron_plate"
	misaligned_belt["timer"] = 0.64
	game.set("buildings", {splitter_cell: splitter, misaligned_cell: misaligned_belt})
	game.call("_advance_factory", 0.66)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")).is_empty() and str(buildings[misaligned_cell].get("cargo", "")) == "iron_plate" and str(game.call("_factory_status")) == "Distribuidor bloqueado: alinhe a esteira à entrada traseira.", "A splitter should reject cargo from a side that is not its rear input."):
		return false
	var input_belt := _test_factory_building("belt", east)
	input_belt["cargo"] = "copper_wire"
	input_belt["timer"] = 0.64
	game.set("buildings", {splitter_cell: splitter, input_cell: input_belt})
	game.call("_advance_factory", 0.66)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")) == "copper_wire" and str(buildings[input_cell].get("cargo", "")).is_empty(), "A splitter should accept one registered item from a belt aligned with its rear input."):
		return false

	var left_direction := posmod(east - 1, directions.size())
	var right_direction := posmod(east + 1, directions.size())
	var left_cell: Vector2i = splitter_cell + directions[left_direction]
	var right_cell: Vector2i = splitter_cell + directions[right_direction]
	splitter = _test_factory_building("belt_splitter", east)
	splitter["cargo"] = "copper_ore"
	var left_belt := _test_factory_building("belt", left_direction)
	var right_belt := _test_factory_building("belt", right_direction)
	game.set("buildings", {splitter_cell: splitter, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[left_cell].get("cargo", "")) == "copper_ore" and str(buildings[right_cell].get("cargo", "")).is_empty() and int(buildings[splitter_cell].get("splitter_next_output", -1)) == 1, "The splitter should start at its left exit and alternate its next preference after a successful delivery."):
		return false
	left_belt = buildings[left_cell]
	left_belt["cargo"] = ""
	left_belt["timer"] = 0.0
	buildings[left_cell] = left_belt
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "iron_plate"
	buildings[splitter_cell] = splitter
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[right_cell].get("cargo", "")) == "iron_plate" and int(buildings[splitter_cell].get("splitter_next_output", -1)) == 0, "Two clear exits should receive items in alternating order."):
		return false

	left_belt = buildings[left_cell]
	left_belt["cargo"] = "iron_plate"
	left_belt["timer"] = 0.0
	buildings[left_cell] = left_belt
	right_belt = buildings[right_cell]
	right_belt["cargo"] = ""
	right_belt["timer"] = 0.0
	buildings[right_cell] = right_belt
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "copper_wire"
	splitter["splitter_next_output"] = 0
	buildings[splitter_cell] = splitter
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[right_cell].get("cargo", "")) == "copper_wire" and str(buildings[left_cell].get("cargo", "")) == "iron_plate" and int(buildings[splitter_cell].get("splitter_next_output", -1)) == 1, "When the preferred side is occupied, the splitter should use the clear side and advance its preference."):
		return false

	left_belt = buildings[left_cell]
	left_belt["cargo"] = "iron_plate"
	left_belt["timer"] = 0.0
	buildings[left_cell] = left_belt
	right_belt = buildings[right_cell]
	right_belt["cargo"] = "copper_ore"
	right_belt["timer"] = 0.0
	buildings[right_cell] = right_belt
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "circuit"
	splitter["splitter_next_output"] = 1
	input_belt["cargo"] = "copper_wire"
	input_belt["timer"] = 0.64
	buildings[splitter_cell] = splitter
	buildings[input_cell] = input_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")) == "circuit" and str(buildings[input_cell].get("cargo", "")) == "copper_wire" and str(game.call("_factory_status")) == "Distribuidor aguardando espaço nas saídas.", "When both exits are blocked, the splitter should retain one item and block the input belt."):
		return false
	buildings.erase(input_cell)
	right_belt = buildings[right_cell]
	right_belt["cargo"] = ""
	right_belt["timer"] = 0.0
	buildings[right_cell] = right_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")).is_empty() and str(buildings[right_cell].get("cargo", "")) == "circuit" and int(buildings[splitter_cell].get("splitter_next_output", -1)) == 0, "Clearing one exit should release the retained item without loss."):
		return false

	var save_splitter_cell := Vector2i(80, 30)
	var save_splitter := _test_factory_building("belt_splitter", south)
	save_splitter["cargo"] = "iron_plate"
	save_splitter["splitter_next_output"] = 1
	var save_assembler_cell := Vector2i(81, 30)
	var save_assembler := _test_factory_building("circuit_assembler", east)
	save_assembler["input_buffer"] = {"copper_wire": 1}
	save_assembler["circuit_output"] = 1
	var save_depot_cell := Vector2i(82, 30)
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"circuit": 2}
	var save_mill_cell := Vector2i(83, 30)
	var save_mill := _test_factory_building("wire_mill", east)
	save_mill["wire_output"] = 1
	game.set("buildings", {save_splitter_cell: save_splitter, save_assembler_cell: save_assembler, save_depot_cell: save_depot, save_mill_cell: save_mill})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 splitter save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_splitter_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_splitter_cell.x and int(row_variant.get("y", -1)) == save_splitter_cell.y:
				saved_splitter_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_splitter_row.get("cargo", "")) == "iron_plate" and int(saved_splitter_row.get("splitter_next_output", -1)) == 1, "Save v26 should preserve the splitter's cargo and next output preference."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_splitter_cell].get("cargo", "")) == "iron_plate" and int(buildings[save_splitter_cell].get("splitter_next_output", -1)) == 1 and int(buildings[save_assembler_cell].get("circuit_output", -1)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2 and int(buildings[save_mill_cell].get("wire_output", 0)) == 1, "Loading v26 should restore the splitter and keep existing assembler, depot and wire-mill data."):
		return false

	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 17
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("splitter_next_output")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v17 splitter migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_splitter_cell].get("splitter_next_output", -1)) == 0 and str(buildings[save_splitter_cell].get("cargo", "")) == "iron_plate" and int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_assembler_cell].get("input_buffer", {}).get("copper_wire", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2 and int(buildings[save_mill_cell].get("wire_output", 0)) == 1, "A v17 save should initialize the splitter preference and preserve all earlier factory buffers."):
		return false

	var removal_cell := Vector2i(85, 30)
	var removal_splitter := _test_factory_building("belt_splitter", east)
	removal_splitter["cargo"] = "circuit"
	player.position = _cell_center(removal_cell)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: removal_splitter})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("iron_plate", 0)) == 1 and int(inventory.get("circuit", 0)) == 1, "Dismantling a splitter should return its buffered item and half of its iron-plate cost."):
		return false
	return true


func _verify_belt_merger(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var north := directions.find(Vector2i(0, -1))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and north >= 0 and south >= 0, "The belt merger should use the established cardinal directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var build_cell := Vector2i(15, 27)
	player.position = _cell_center(build_cell)
	game.set("current_layer", "surface")
	game.set("buildings", {})
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources.erase(build_cell)
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[build_cell] = 0
	game.set("terrain", terrain)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 4
	inventory["circuit"] = 2
	game.set("inventory", inventory)
	var build_key := InputEventKey.new()
	build_key.pressed = true
	build_key.keycode = KEY_F12
	game.call("_input", build_key)
	game.call("_place_building", build_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(build_cell, {}).get("kind", "")) == "belt_merger" and int(inventory.get("iron_plate", -1)) == 2 and int(inventory.get("circuit", -1)) == 1 and str(game.call("_building_name", "belt_merger")) == "Combinador de correias", "F12 should place the belt merger for two iron plates and one circuit."):
		return false

	var merger_cell := Vector2i(25, 26)
	var rear_cell := merger_cell + Vector2i(-1, 0)
	var rear_merger := _test_factory_building("belt_merger", east)
	var rear_belt := _test_factory_building("belt", east)
	rear_belt["cargo"] = "iron_plate"
	rear_belt["timer"] = 0.64
	game.set("buildings", {rear_cell: rear_belt, merger_cell: rear_merger})
	game.call("_advance_factory", 0.66)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")).is_empty() and str(buildings[rear_cell].get("cargo", "")) == "iron_plate" and str(game.call("_factory_status")) == "Combinador bloqueado: use uma esteira lateral.", "The merger should reject a rear-facing input belt and explain the required side inputs."):
		return false

	var north_cell := merger_cell + Vector2i(0, -1)
	var south_cell := merger_cell + Vector2i(0, 1)
	var output_cell := merger_cell + Vector2i(1, 0)
	var merger := _test_factory_building("belt_merger", east)
	var north_belt := _test_factory_building("belt", south)
	north_belt["cargo"] = "copper_ore"
	var south_belt := _test_factory_building("belt", north)
	south_belt["cargo"] = "iron_plate"
	var output_belt := _test_factory_building("belt", east)
	game.set("buildings", {north_cell: north_belt, south_cell: south_belt, merger_cell: merger, output_cell: output_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "copper_ore" and str(buildings[north_cell].get("cargo", "")).is_empty() and str(buildings[south_cell].get("cargo", "")) == "iron_plate" and int(buildings[merger_cell].get("merger_next_input", -1)) == 1, "The merger should take its preferred left input first and switch preference to the other side."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")).is_empty() and str(buildings[output_cell].get("cargo", "")) == "copper_ore" and str(buildings[south_cell].get("cargo", "")) == "iron_plate", "The merger should send its pending item before accepting another input."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "iron_plate" and str(buildings[south_cell].get("cargo", "")).is_empty() and int(buildings[merger_cell].get("merger_next_input", -1)) == 0, "With both sides supplied, the merger should alternate accepted inputs."):
		return false

	merger = _test_factory_building("belt_merger", east)
	south_belt = _test_factory_building("belt", north)
	south_belt["cargo"] = "circuit"
	game.set("buildings", {merger_cell: merger, south_cell: south_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "circuit" and int(buildings[merger_cell].get("merger_next_input", -1)) == 0, "When the preferred side is empty, the merger should accept the other side and alternate from the side actually used."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["cargo"] = "circuit"
	north_belt = _test_factory_building("belt", south)
	north_belt["cargo"] = "copper_wire"
	south_belt = _test_factory_building("belt", north)
	south_belt["cargo"] = "iron_plate"
	output_belt = _test_factory_building("belt", east)
	output_belt["cargo"] = "stone"
	game.set("buildings", {north_cell: north_belt, south_cell: south_belt, merger_cell: merger, output_cell: output_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "circuit" and str(buildings[north_cell].get("cargo", "")) == "copper_wire" and str(buildings[south_cell].get("cargo", "")) == "iron_plate" and str(game.call("_factory_status")) == "Combinador alterna as entradas; aguardando espaço na esteira de saída.", "A blocked output should retain merger cargo and leave both input belts untouched."):
		return false
	output_belt = buildings[output_cell]
	output_belt["cargo"] = ""
	output_belt["timer"] = 0.0
	buildings[output_cell] = output_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")).is_empty() and str(buildings[output_cell].get("cargo", "")) == "circuit" and str(buildings[north_cell].get("cargo", "")) == "copper_wire", "Clearing the output should release the held item without also consuming another input."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["cargo"] = "iron_plate"
	var misaligned_output := _test_factory_building("belt", north)
	game.set("buildings", {merger_cell: merger, output_cell: misaligned_output})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "iron_plate" and str(game.call("_factory_status")) == "Combinador alterna as entradas; aguardando espaço na esteira de saída.", "The merger should hold cargo when its forward output belt points in the wrong direction."):
		return false

	var save_merger_cell := Vector2i(80, 30)
	var save_merger := _test_factory_building("belt_merger", south)
	save_merger["cargo"] = "iron_plate"
	save_merger["merger_next_input"] = 1
	var save_splitter_cell := Vector2i(81, 30)
	var save_splitter := _test_factory_building("belt_splitter", east)
	save_splitter["splitter_next_output"] = 1
	var save_assembler_cell := Vector2i(82, 30)
	var save_assembler := _test_factory_building("circuit_assembler", east)
	save_assembler["input_buffer"] = {"copper_wire": 1}
	save_assembler["circuit_output"] = 1
	var save_depot_cell := Vector2i(83, 30)
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"circuit": 2}
	var save_mill_cell := Vector2i(84, 30)
	var save_mill := _test_factory_building("wire_mill", east)
	save_mill["wire_output"] = 1
	game.set("buildings", {save_merger_cell: save_merger, save_splitter_cell: save_splitter, save_assembler_cell: save_assembler, save_depot_cell: save_depot, save_mill_cell: save_mill})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 belt-merger save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_merger_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_merger_cell.x and int(row_variant.get("y", -1)) == save_merger_cell.y:
				saved_merger_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_merger_row.get("cargo", "")) == "iron_plate" and int(saved_merger_row.get("merger_next_input", -1)) == 1, "Save v26 should preserve merger cargo and the next input preference."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_merger_cell].get("cargo", "")) == "iron_plate" and int(buildings[save_merger_cell].get("merger_next_input", -1)) == 1 and int(buildings[save_splitter_cell].get("splitter_next_output", -1)) == 1 and int(buildings[save_assembler_cell].get("circuit_output", -1)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2 and int(buildings[save_mill_cell].get("wire_output", 0)) == 1, "Loading v26 should restore the merger and preserve prior splitter, assembler, depot and wire-mill state."):
		return false

	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 18
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("merger_next_input")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v18 merger migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_merger_cell].get("merger_next_input", -1)) == 0 and str(buildings[save_merger_cell].get("cargo", "")) == "iron_plate" and int(buildings[save_splitter_cell].get("splitter_next_output", -1)) == 1 and int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2 and int(buildings[save_mill_cell].get("wire_output", 0)) == 1, "Loading v18 should default merger preference while keeping the 0.22 splitter and older factory buffers."):
		return false

	var removal_cell := Vector2i(85, 30)
	var removal_merger := _test_factory_building("belt_merger", east)
	removal_merger["cargo"] = "circuit"
	player.position = _cell_center(removal_cell)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: removal_merger})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("iron_plate", 0)) == 1 and int(inventory.get("circuit", 0)) == 1, "Dismantling a merger should return its buffered item and half of its build cost."):
		return false
	return true


func _verify_belt_merger_priority(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	if not _expect(east >= 0 and directions.size() == 4, "The merger priority should use all four established directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var merger_cell := Vector2i(60, 80)
	var nearby_merger_cell := merger_cell + Vector2i(1, 0)
	player.position = _cell_center(merger_cell)
	game.set("current_layer", "surface")
	game.set("villagers", {})
	game.set("farm_plots", {})
	game.set("vehicle_state", {"exists": false, "position": Vector2.ZERO, "fuel": 0, "fuel_timer": 0.0, "mounted": false})
	var merger := _test_factory_building("belt_merger", east)
	var nearby_merger := _test_factory_building("belt_merger", east)
	game.set("buildings", {merger_cell: merger, nearby_merger_cell: nearby_merger})
	game.call("_interact_surface_target")
	var buildings: Dictionary = game.get("buildings")
	if not _expect(int(buildings[merger_cell].get("merger_input_priority", -1)) == 1 and int(buildings[nearby_merger_cell].get("merger_input_priority", -1)) == 0 and str(game.get("status_message")).contains("prioriza a entrada esquerda"), "E should cycle the nearest merger from round-robin to left priority."):
		return false
	game.call("_refresh_hud")
	var hud_label: Label = game.get("hud_label")
	if not _expect(hud_label != null and hud_label.text.contains("E perto do combinador"), "The surface HUD should explain merger-priority interaction."):
		return false
	game.call("_interact_surface_target")
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	if not _expect(int(buildings[merger_cell].get("merger_input_priority", -1)) == 0 and int(buildings[nearby_merger_cell].get("merger_input_priority", -1)) == 0, "E should cycle from right priority back to round-robin without changing a nearby merger."):
		return false

	var input_directions: Array = game.call("_merger_input_directions", east)
	var left_input_direction := int(input_directions[0])
	var right_input_direction := int(input_directions[1])
	var left_cell: Vector2i = merger_cell + directions[left_input_direction]
	var right_cell: Vector2i = merger_cell + directions[right_input_direction]
	var left_belt_direction := posmod(left_input_direction + 2, directions.size())
	var right_belt_direction := posmod(right_input_direction + 2, directions.size())
	merger = _test_factory_building("belt_merger", east)
	merger["merger_input_priority"] = 1
	merger["merger_next_input"] = 1
	var left_belt := _test_factory_building("belt", left_belt_direction)
	left_belt["cargo"] = "copper_ore"
	var right_belt := _test_factory_building("belt", right_belt_direction)
	right_belt["cargo"] = "iron_plate"
	game.set("buildings", {merger_cell: merger, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "copper_ore" and str(buildings[left_cell].get("cargo", "")).is_empty() and str(buildings[right_cell].get("cargo", "")) == "iron_plate" and int(buildings[merger_cell].get("merger_next_input", -1)) == 1 and str(game.call("_factory_status")).contains("prioriza a entrada esquerda"), "Left priority should win over the saved round-robin preference and retain the other input."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["merger_input_priority"] = 2
	merger["merger_next_input"] = 0
	left_belt = _test_factory_building("belt", left_belt_direction)
	left_belt["cargo"] = "copper_ore"
	right_belt = _test_factory_building("belt", right_belt_direction)
	right_belt["cargo"] = "iron_plate"
	game.set("buildings", {merger_cell: merger, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "iron_plate" and str(buildings[left_cell].get("cargo", "")) == "copper_ore" and str(buildings[right_cell].get("cargo", "")).is_empty() and int(buildings[merger_cell].get("merger_next_input", -1)) == 0, "Right priority should select the right input without changing the round-robin preference."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["merger_input_priority"] = 1
	right_belt = _test_factory_building("belt", right_belt_direction)
	right_belt["cargo"] = "circuit"
	game.set("buildings", {merger_cell: merger, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "circuit" and not buildings.has(left_cell) and str(buildings[right_cell].get("cargo", "")).is_empty(), "A missing priority input should fall back to the available valid input."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["merger_input_priority"] = 1
	left_belt = _test_factory_building("belt", left_belt_direction)
	right_belt = _test_factory_building("belt", right_belt_direction)
	right_belt["cargo"] = "circuit"
	game.set("buildings", {merger_cell: merger, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "circuit" and str(buildings[right_cell].get("cargo", "")).is_empty(), "A priority input without cargo should fall back to the other valid input."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["merger_input_priority"] = 1
	left_belt = _test_factory_building("belt", left_input_direction)
	left_belt["cargo"] = "unregistered_item"
	right_belt = _test_factory_building("belt", right_belt_direction)
	right_belt["cargo"] = "iron_plate"
	game.set("buildings", {merger_cell: merger, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "iron_plate" and str(buildings[left_cell].get("cargo", "")) == "unregistered_item", "An invalid prioritized input should remain untouched while the other valid input proceeds."):
		return false

	merger = _test_factory_building("belt_merger", east)
	merger["merger_input_priority"] = 1
	left_belt = _test_factory_building("belt", left_input_direction)
	left_belt["direction"] = left_input_direction
	left_belt["cargo"] = "copper_ore"
	right_belt = _test_factory_building("belt", right_belt_direction)
	right_belt["cargo"] = "iron_plate"
	game.set("buildings", {merger_cell: merger, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[merger_cell].get("cargo", "")) == "iron_plate" and str(buildings[left_cell].get("cargo", "")) == "copper_ore", "A misaligned priority input should fall back without consuming either item incorrectly."):
		return false

	for direction_index in range(directions.size()):
		var rotated_inputs: Array = game.call("_merger_input_directions", direction_index)
		var rotated_left_direction := int(rotated_inputs[0])
		var rotated_right_direction := int(rotated_inputs[1])
		var rotated_left_cell: Vector2i = merger_cell + directions[rotated_left_direction]
		var rotated_right_cell: Vector2i = merger_cell + directions[rotated_right_direction]
		var rotated_merger := _test_factory_building("belt_merger", direction_index)
		rotated_merger["merger_input_priority"] = 1
		rotated_merger["merger_next_input"] = 1
		var rotated_left_belt := _test_factory_building("belt", posmod(rotated_left_direction + 2, directions.size()))
		rotated_left_belt["cargo"] = "copper_ore"
		var rotated_right_belt := _test_factory_building("belt", posmod(rotated_right_direction + 2, directions.size()))
		rotated_right_belt["cargo"] = "iron_plate"
		game.set("buildings", {merger_cell: rotated_merger, rotated_left_cell: rotated_left_belt, rotated_right_cell: rotated_right_belt})
		game.call("_advance_factory", 0.01)
		buildings = game.get("buildings")
		if not _expect(str(buildings[merger_cell].get("cargo", "")) == "copper_ore" and str(buildings[rotated_left_cell].get("cargo", "")).is_empty() and str(buildings[rotated_right_cell].get("cargo", "")) == "iron_plate", "Left priority should rotate with the merger's forward output."):
			return false

	var save_merger_cell := Vector2i(80, 80)
	var save_merger := _test_factory_building("belt_merger", east)
	save_merger["cargo"] = "circuit"
	save_merger["merger_next_input"] = 1
	save_merger["merger_input_priority"] = 2
	var save_splitter_cell := Vector2i(81, 80)
	var save_splitter := _test_factory_building("belt_splitter", east)
	save_splitter["cargo"] = "copper_ore"
	save_splitter["splitter_filter_item"] = "iron_plate"
	var save_assembler_cell := Vector2i(82, 80)
	var save_assembler := _test_factory_building("circuit_assembler", east)
	save_assembler["circuit_output"] = 1
	var save_depot_cell := Vector2i(83, 80)
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"circuit": 2}
	game.set("buildings", {save_merger_cell: save_merger, save_splitter_cell: save_splitter, save_assembler_cell: save_assembler, save_depot_cell: save_depot})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 merger-priority save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_merger_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_merger_cell.x and int(row_variant.get("y", -1)) == save_merger_cell.y:
				saved_merger_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_merger_row.get("merger_input_priority", -1)) == 2 and int(saved_merger_row.get("merger_next_input", -1)) == 1, "Save v26 should persist both merger priority and its round-robin preference."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_merger_cell].get("merger_input_priority", -1)) == 2 and int(buildings[save_merger_cell].get("merger_next_input", -1)) == 1 and str(buildings[save_merger_cell].get("cargo", "")) == "circuit" and str(buildings[save_splitter_cell].get("splitter_filter_item", "")) == "iron_plate" and int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2, "Loading v26 should restore priority and preserve the filter and earlier factory buffers."):
		return false

	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 20
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("merger_input_priority")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v20 merger-priority migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(int(buildings[save_merger_cell].get("merger_input_priority", -1)) == 0 and int(buildings[save_merger_cell].get("merger_next_input", -1)) == 1 and str(buildings[save_merger_cell].get("cargo", "")) == "circuit" and str(buildings[save_splitter_cell].get("splitter_filter_item", "")) == "iron_plate" and int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2, "Loading v20 should default to round-robin and preserve the merger, filter and earlier factory buffers."):
		return false
	return true


func _verify_belt_splitter_filter(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var west := directions.find(Vector2i(-1, 0))
	var north := directions.find(Vector2i(0, -1))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and west >= 0 and north >= 0 and south >= 0, "The filtered distributor should use the established cardinal directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var splitter_cell := Vector2i(70, 70)
	var input_cell := splitter_cell + Vector2i(-1, 0)
	player.position = _cell_center(splitter_cell)
	game.set("current_layer", "surface")
	game.set("villagers", {})
	game.set("vehicle_state", {"exists": false, "position": Vector2.ZERO, "fuel": 0, "fuel_timer": 0.0, "mounted": false})
	var splitter := _test_factory_building("belt_splitter", east)
	var input_belt := _test_factory_building("belt", east)
	input_belt["cargo"] = "copper_ore"
	game.set("buildings", {splitter_cell: splitter, input_cell: input_belt})
	game.call("_interact_surface_target")
	var buildings: Dictionary = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("splitter_filter_item", "")) == "copper_ore" and str(buildings[input_cell].get("cargo", "")) == "copper_ore", "E near a splitter should capture the valid rear-belt item without consuming it."):
		return false
	game.call("_refresh_hud")
	var hud_label: Label = game.get("hud_label")
	if not _expect(hud_label != null and hud_label.text.contains("E perto do distribuidor"), "The surface HUD should explain splitter filter interaction."):
		return false
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("splitter_filter_item", "")) == "", "Pressing E with the same item on the rear belt should toggle its filter off."):
		return false
	input_belt = buildings[input_cell]
	input_belt["cargo"] = "iron_plate"
	buildings[input_cell] = input_belt
	game.set("buildings", buildings)
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("splitter_filter_item", "")) == "iron_plate", "E with a different valid rear-belt item should replace the splitter filter."):
		return false
	splitter = buildings[splitter_cell]
	splitter["splitter_filter_item"] = "iron_plate"
	buildings[splitter_cell] = splitter
	input_belt = buildings[input_cell]
	input_belt["cargo"] = ""
	buildings[input_cell] = input_belt
	game.set("buildings", buildings)
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("splitter_filter_item", "")) == "", "E with an empty rear belt should clear an active filter."):
		return false
	splitter = buildings[splitter_cell]
	splitter["splitter_filter_item"] = "iron_plate"
	buildings[splitter_cell] = splitter
	input_belt = buildings[input_cell]
	input_belt["cargo"] = "circuit"
	input_belt["direction"] = west
	buildings[input_cell] = input_belt
	game.set("buildings", buildings)
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("splitter_filter_item", "")) == "iron_plate" and str(game.get("status_message")).contains("alinhada"), "An unknown or misaligned rear input should not change the active filter."):
		return false
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "copper_ore"
	input_belt = buildings[input_cell]
	input_belt["direction"] = east
	input_belt["cargo"] = "circuit"
	buildings[splitter_cell] = splitter
	buildings[input_cell] = input_belt
	game.set("buildings", buildings)
	game.call("_interact_surface_target")
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("splitter_filter_item", "")) == "iron_plate" and str(game.get("status_message")).contains("buffer do distribuidor"), "A pending splitter cargo should prevent reconfiguration until its buffer empties."):
		return false

	var left_cell := splitter_cell + Vector2i(0, -1)
	var right_cell := splitter_cell + Vector2i(0, 1)
	splitter = _test_factory_building("belt_splitter", east)
	splitter["cargo"] = "copper_ore"
	splitter["splitter_filter_item"] = "copper_ore"
	var left_belt := _test_factory_building("belt", north)
	var right_belt := _test_factory_building("fast_belt", south)
	game.set("buildings", {splitter_cell: splitter, left_cell: left_belt, right_cell: right_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")).is_empty() and str(buildings[left_cell].get("cargo", "")) == "copper_ore" and str(buildings[right_cell].get("cargo", "")).is_empty(), "A filtered item should use only the left output, including when it is a fast belt."):
		return false
	left_belt = buildings[left_cell]
	left_belt["cargo"] = ""
	left_belt["timer"] = 0.0
	buildings[left_cell] = left_belt
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "iron_plate"
	buildings[splitter_cell] = splitter
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[right_cell].get("cargo", "")) == "iron_plate" and str(buildings[splitter_cell].get("cargo", "")).is_empty(), "A different valid item should use only the right output when a filter is active."):
		return false

	left_belt = buildings[left_cell]
	left_belt["direction"] = south
	left_belt["cargo"] = ""
	buildings[left_cell] = left_belt
	right_belt = buildings[right_cell]
	right_belt["cargo"] = ""
	buildings[right_cell] = right_belt
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "copper_ore"
	splitter["splitter_filter_item"] = "copper_ore"
	buildings[splitter_cell] = splitter
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")) == "copper_ore" and str(buildings[right_cell].get("cargo", "")).is_empty() and str(game.call("_factory_status")) == "Distribuidor aguardando espaço na saída atribuída pelo filtro.", "An unavailable filtered output should retain the item instead of sending it to the other side."):
		return false
	left_belt = buildings[left_cell]
	left_belt["direction"] = north
	buildings[left_cell] = left_belt
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")).is_empty() and str(buildings[left_cell].get("cargo", "")) == "copper_ore", "Correcting the filtered output should release the held item without loss."):
		return false
	left_belt = buildings[left_cell]
	left_belt["cargo"] = "iron_plate"
	buildings[left_cell] = left_belt
	splitter = buildings[splitter_cell]
	splitter["cargo"] = "copper_ore"
	buildings[splitter_cell] = splitter
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")) == "copper_ore" and str(buildings[right_cell].get("cargo", "")).is_empty(), "An occupied assigned output should hold filtered cargo without using the other side."):
		return false
	buildings.erase(left_cell)
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[splitter_cell].get("cargo", "")) == "copper_ore" and str(buildings[right_cell].get("cargo", "")).is_empty(), "A missing assigned output should hold filtered cargo without using the other side."):
		return false

	for direction_index in range(directions.size()):
		var rotated_output_directions: Array = game.call("_splitter_output_directions", direction_index)
		var rotated_left_cell: Vector2i = splitter_cell + directions[int(rotated_output_directions[0])]
		var rotated_right_cell: Vector2i = splitter_cell + directions[int(rotated_output_directions[1])]
		var rotated_splitter := _test_factory_building("belt_splitter", direction_index)
		rotated_splitter["cargo"] = "copper_ore"
		rotated_splitter["splitter_filter_item"] = "copper_ore"
		var rotated_left_belt := _test_factory_building("belt", int(rotated_output_directions[0]))
		var rotated_right_belt := _test_factory_building("belt", int(rotated_output_directions[1]))
		game.set("buildings", {splitter_cell: rotated_splitter, rotated_left_cell: rotated_left_belt, rotated_right_cell: rotated_right_belt})
		game.call("_advance_factory", 0.01)
		buildings = game.get("buildings")
		if not _expect(str(buildings[rotated_left_cell].get("cargo", "")) == "copper_ore" and str(buildings[rotated_right_cell].get("cargo", "")).is_empty(), "The filtered left output should rotate with the splitter orientation."):
			return false

	var save_splitter_cell := Vector2i(80, 70)
	var save_splitter := _test_factory_building("belt_splitter", east)
	save_splitter["cargo"] = "copper_ore"
	save_splitter["splitter_filter_item"] = "iron_plate"
	save_splitter["splitter_next_output"] = 1
	var save_merger_cell := Vector2i(81, 70)
	var save_merger := _test_factory_building("belt_merger", east)
	save_merger["cargo"] = "circuit"
	save_merger["merger_next_input"] = 1
	var save_assembler_cell := Vector2i(82, 70)
	var save_assembler := _test_factory_building("circuit_assembler", east)
	save_assembler["circuit_output"] = 1
	var save_depot_cell := Vector2i(83, 70)
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"circuit": 2}
	game.set("buildings", {save_splitter_cell: save_splitter, save_merger_cell: save_merger, save_assembler_cell: save_assembler, save_depot_cell: save_depot})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 filtered-splitter save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_splitter_row: Dictionary = {}
	if saved_payload is Dictionary:
		for row_variant in saved_payload.get("buildings", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_splitter_cell.x and int(row_variant.get("y", -1)) == save_splitter_cell.y:
				saved_splitter_row = row_variant
				break
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_splitter_row.get("splitter_filter_item", "")) == "iron_plate", "Save v26 should persist the splitter's filter item."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_splitter_cell].get("splitter_filter_item", "")) == "iron_plate" and str(buildings[save_splitter_cell].get("cargo", "")) == "copper_ore" and int(buildings[save_splitter_cell].get("splitter_next_output", -1)) == 1 and str(buildings[save_merger_cell].get("cargo", "")) == "circuit" and int(buildings[save_merger_cell].get("merger_next_input", -1)) == 1 and int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2, "Loading v26 should preserve the filter and all earlier logistics buffers."):
		return false

	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 19
	for row_variant in legacy_payload.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("splitter_filter_item")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v19 splitter-filter migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_splitter_cell].get("splitter_filter_item", "")) == "" and str(buildings[save_splitter_cell].get("cargo", "")) == "copper_ore" and int(buildings[save_splitter_cell].get("splitter_next_output", -1)) == 1 and str(buildings[save_merger_cell].get("cargo", "")) == "circuit" and int(buildings[save_merger_cell].get("merger_next_input", -1)) == 1 and int(buildings[save_assembler_cell].get("circuit_output", 0)) == 1 and int(buildings[save_depot_cell].get("stored_items", {}).get("circuit", 0)) == 2, "Loading v19 should start with no filter while preserving the splitter, merger and earlier buffers."):
		return false

	var removal_cell := Vector2i(85, 70)
	var removal_splitter := _test_factory_building("belt_splitter", east)
	removal_splitter["cargo"] = "circuit"
	removal_splitter["splitter_filter_item"] = "copper_ore"
	player.position = _cell_center(removal_cell)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: removal_splitter})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("iron_plate", 0)) == 1 and int(inventory.get("circuit", 0)) == 1, "Dismantling a filtered splitter should return its buffered item and half its build cost."):
		return false
	return true


func _verify_fast_belt(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var north := directions.find(Vector2i(0, -1))
	if not _expect(east >= 0 and north >= 0, "The fast belt should use the established cardinal directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var build_cell := Vector2i(16, 27)
	player.position = _cell_center(build_cell)
	game.set("current_layer", "surface")
	game.set("buildings", {})
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources.erase(build_cell)
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[build_cell] = 0
	game.set("terrain", terrain)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 4
	inventory["circuit"] = 2
	game.set("inventory", inventory)
	game.set("direction_index", east)
	var select_fast_key := InputEventKey.new()
	select_fast_key.pressed = true
	select_fast_key.shift_pressed = true
	select_fast_key.keycode = KEY_2
	game.call("_input", select_fast_key)
	var rotate_key := InputEventKey.new()
	rotate_key.pressed = true
	rotate_key.keycode = KEY_R
	game.call("_input", rotate_key)
	game.call("_place_building", build_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	var fast_belt_cost: Dictionary = game.call("_building_cost", "fast_belt")
	if not _expect(str(buildings.get(build_cell, {}).get("kind", "")) == "fast_belt" and int(buildings.get(build_cell, {}).get("direction", -1)) == posmod(east + 1, directions.size()) and int(inventory.get("iron_plate", -1)) == 2 and int(inventory.get("circuit", -1)) == 1 and int(inventory.get("aluminum_plate", -1)) == 1 and int(fast_belt_cost.get("aluminum_plate", 0)) == 1 and str(game.call("_building_name", "fast_belt")) == "Esteira rápida", "Shift+2 should select a rotatable fast belt that costs two iron plates, one circuit and one aluminum plate."):
		return false
	game.call("_refresh_hud")
	var hud_label: Label = game.get("hud_label")
	if not _expect(hud_label != null and hud_label.text.contains("Shift+2 rápida"), "The surface HUD should explain the fast-belt shortcut."):
		return false

	var fast_cell := Vector2i(25, 25)
	var fast_output_cell := Vector2i(26, 25)
	var fast_belt := _test_factory_building("fast_belt", east)
	fast_belt["cargo"] = "iron_plate"
	fast_belt["timer"] = 0.34
	var standard_output := _test_factory_building("belt", east)
	game.set("buildings", {fast_cell: fast_belt, fast_output_cell: standard_output})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[fast_cell].get("cargo", "")).is_empty() and str(buildings[fast_output_cell].get("cargo", "")) == "iron_plate", "A fast belt should send cargo after 0.35 seconds into a standard belt."):
		return false

	var standard_cell := Vector2i(30, 25)
	var fast_destination_cell := Vector2i(31, 25)
	var standard_belt := _test_factory_building("belt", east)
	standard_belt["cargo"] = "copper_plate"
	standard_belt["timer"] = 0.34
	var fast_destination := _test_factory_building("fast_belt", east)
	game.set("buildings", {standard_cell: standard_belt, fast_destination_cell: fast_destination})
	game.call("_advance_factory", 0.30)
	buildings = game.get("buildings")
	if not _expect(str(buildings[standard_cell].get("cargo", "")) == "copper_plate" and str(buildings[fast_destination_cell].get("cargo", "")).is_empty(), "A standard belt should keep its 0.65-second interval even when feeding a fast belt."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[standard_cell].get("cargo", "")).is_empty() and str(buildings[fast_destination_cell].get("cargo", "")) == "copper_plate", "A standard belt should deliver at 0.65 seconds into a fast belt."):
		return false

	var smelter_cell := Vector2i(35, 25)
	var producer_output_cell := Vector2i(36, 25)
	var smelter := _test_factory_building("smelter", east)
	smelter["ore_buffer"] = {"copper_ore": 1}
	smelter["timer"] = 2.19
	var producer_output := _test_factory_building("fast_belt", east)
	game.set("buildings", {smelter_cell: smelter, producer_output_cell: producer_output})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[producer_output_cell].get("cargo", "")) == "copper_plate" and int(buildings[smelter_cell].get("ore_buffer", {}).get("copper_ore", 0)) == 0, "A smelter should discharge production into an empty fast belt."):
		return false

	var blocked_cell := Vector2i(40, 25)
	var blocked_output_cell := Vector2i(41, 25)
	var blocked_fast_belt := _test_factory_building("fast_belt", east)
	blocked_fast_belt["cargo"] = "circuit"
	blocked_fast_belt["timer"] = 0.34
	var occupied_fast_output := _test_factory_building("fast_belt", east)
	occupied_fast_output["cargo"] = "stone"
	game.set("buildings", {blocked_cell: blocked_fast_belt, blocked_output_cell: occupied_fast_output})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cargo", "")) == "circuit" and str(buildings[blocked_output_cell].get("cargo", "")) == "stone", "A fast belt should retain cargo while its output is occupied."):
		return false
	occupied_fast_output = buildings[blocked_output_cell]
	occupied_fast_output["cargo"] = ""
	occupied_fast_output["timer"] = 0.0
	buildings[blocked_output_cell] = occupied_fast_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cargo", "")).is_empty() and str(buildings[blocked_output_cell].get("cargo", "")) == "circuit", "The fast belt should resume without losing its held item when output clears."):
		return false

	var save_cell := Vector2i(75, 30)
	var save_fast_belt := _test_factory_building("fast_belt", north)
	save_fast_belt["cargo"] = "copper_wire"
	save_fast_belt["timer"] = 0.27
	game.set("buildings", {save_cell: save_fast_belt})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 fast-belt save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(saved_payload.get("buildings", [])[0].get("kind", "")) == "fast_belt" and str(saved_payload.get("buildings", [])[0].get("cargo", "")) == "copper_wire" and int(saved_payload.get("buildings", [])[0].get("direction", -1)) == north and is_equal_approx(float(saved_payload.get("buildings", [])[0].get("timer", -1.0)), 0.27), "Save v26 should preserve fast-belt kind, cargo, direction and partial travel time."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_cell].get("kind", "")) == "fast_belt" and str(buildings[save_cell].get("cargo", "")) == "copper_wire" and int(buildings[save_cell].get("direction", -1)) == north and is_equal_approx(float(buildings[save_cell].get("timer", -1.0)), 0.27), "Loading v26 should restore fast-belt cargo, direction and partial travel time without a schema migration."):
		return false

	var removal_cell := Vector2i(85, 30)
	var removal_fast_belt := _test_factory_building("fast_belt", east)
	removal_fast_belt["cargo"] = "circuit"
	player.position = _cell_center(removal_cell)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	inventory["aluminum_plate"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: removal_fast_belt})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("iron_plate", 0)) == 1 and int(inventory.get("circuit", 0)) == 1 and int(inventory.get("aluminum_plate", 0)) == 0, "Dismantling a fast belt should return its held item and half of its build cost."):
		return false
	return true


func _verify_smelter_steel_alloy(game: Node) -> bool:
	var original_buildings: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	if not _expect(east >= 0, "The steel recipe should use the existing cardinal directions."):
		return false
	var storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	if not _expect(storage_kinds.find("steel_plate") == 17 and storage_kinds.size() >= 248 and str(storage_kinds[18]) == "silicon_ore" and str(storage_kinds[19]) == "silicon_wafer" and str(storage_kinds[20]) == "aluminum_ore" and str(storage_kinds[21]) == "aluminum_plate" and storage_kinds.has("element_003_li_ore") and storage_kinds.has("element_003_li_ingot"), "Periodic elements should append after the stable storage item indices and include raw and processed material IDs."):
		return false
	if not _expect(str(game.call("_smelter_product", {"iron_ore": 1, "carbon_ore": 1})) == "steel_plate", "Iron and carbon together should select steel before either single-ore recipe."):
		return false
	if not _expect(str(game.call("_item_name", "steel_plate")) == "chapa de aço", "Steel should have a clear localized item name."):
		return false

	var inventory: Dictionary = original_inventory.duplicate(true)
	inventory["steel_plate"] = 0
	inventory["iron_plate"] = 0
	inventory["copper_plate"] = 0
	game.set("inventory", inventory)
	var steel_cell := Vector2i(20, 20)
	var steel_output_cell := Vector2i(21, 20)
	var steel_smelter := _test_factory_building("smelter", east)
	steel_smelter["ore_buffer"] = {"iron_ore": 2, "carbon_ore": 1}
	steel_smelter["timer"] = 2.19
	var steel_output := _test_factory_building("belt", east)
	game.set("buildings", {steel_cell: steel_smelter, steel_output_cell: steel_output})
	game.call("_advance_factory", 0.02)
	var buildings: Dictionary = game.get("buildings")
	if not _expect(str(buildings[steel_output_cell].get("cargo", "")) == "steel_plate" and int(buildings[steel_cell].get("ore_buffer", {}).get("iron_ore", 0)) == 1 and int(buildings[steel_cell].get("ore_buffer", {}).get("carbon_ore", 0)) == 0, "A steel cycle should use exactly one iron and one carbon while retaining unmatched iron."):
		return false

	var blocked_cell := Vector2i(30, 20)
	var blocked_output_cell := Vector2i(31, 20)
	var blocked_downstream_cell := Vector2i(32, 20)
	var blocked_smelter := _test_factory_building("smelter", east)
	blocked_smelter["ore_buffer"] = {"iron_ore": 1, "carbon_ore": 1}
	blocked_smelter["timer"] = 2.2
	var occupied_output := _test_factory_building("belt", east)
	occupied_output["cargo"] = "circuit"
	var blocked_downstream := _test_factory_building("belt", east)
	game.set("buildings", {blocked_cell: blocked_smelter, blocked_output_cell: occupied_output, blocked_downstream_cell: blocked_downstream})
	var blocked_status := str(game.call("_factory_status"))
	if not _expect(blocked_status == "Fundidora (Automático) aguardando espaço para chapa de aço na esteira.", "The factory status should identify a blocked steel output, got: %s" % blocked_status):
		return false
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int(buildings[blocked_cell].get("ore_buffer", {}).get("iron_ore", 0)) == 1 and int(buildings[blocked_cell].get("ore_buffer", {}).get("carbon_ore", 0)) == 1 and str(buildings[blocked_output_cell].get("cargo", "")) == "circuit", "A blocked output should hold both steel inputs without consuming either one."):
		return false
	occupied_output = buildings[blocked_output_cell]
	occupied_output["cargo"] = ""
	occupied_output["timer"] = 0.0
	buildings[blocked_output_cell] = occupied_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_output_cell].get("cargo", "")) == "steel_plate" and _ore_buffer_count_for_test(buildings[blocked_cell].get("ore_buffer", {})) == 0, "A cleared output should resume the held steel recipe exactly once."):
		return false

	var iron_cell := Vector2i(40, 20)
	var carbon_cell := Vector2i(40, 22)
	var iron_smelter := _test_factory_building("smelter", east)
	iron_smelter["ore_buffer"] = {"iron_ore": 1}
	iron_smelter["timer"] = 2.19
	var carbon_smelter := _test_factory_building("smelter", east)
	carbon_smelter["ore_buffer"] = {"carbon_ore": 1}
	carbon_smelter["timer"] = 2.19
	game.set("buildings", {iron_cell: iron_smelter, carbon_cell: carbon_smelter})
	game.call("_advance_factory", 0.02)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("iron_plate", 0)) == 1 and int(inventory.get("copper_plate", 0)) == 1 and int(inventory.get("steel_plate", 0)) == 0, "Single-ore feeds should retain the existing iron and copper plate recipes."):
		return false

	var save_inventory: Dictionary = (inventory as Dictionary).duplicate(true)
	save_inventory["steel_plate"] = 2
	var save_belt_cell := Vector2i(70, 20)
	var save_smelter_cell := Vector2i(70, 22)
	var save_depot_cell := Vector2i(70, 24)
	var save_belt := _test_factory_building("belt", east)
	save_belt["cargo"] = "steel_plate"
	save_belt["timer"] = 0.2
	var save_smelter := _test_factory_building("smelter", east)
	save_smelter["ore_buffer"] = {"iron_ore": 1, "carbon_ore": 1}
	save_smelter["smelter_recipe_mode"] = "steel_plate"
	save_smelter["timer"] = 1.4
	var save_depot := _test_factory_building("storage_depot", east)
	save_depot["stored_items"] = {"refined_fuel": 1}
	save_depot["storage_output_next_item"] = 16
	game.set("inventory", save_inventory)
	game.set("buildings", {save_belt_cell: save_belt, save_smelter_cell: save_smelter, save_depot_cell: save_depot})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 steel save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_belt_row: Dictionary = {}
	var saved_smelter_row: Dictionary = {}
	var saved_depot_row: Dictionary = {}
	if saved_payload is Dictionary and saved_payload.get("buildings", []) is Array:
		for row_variant in saved_payload["buildings"]:
			if not row_variant is Dictionary:
				continue
			var row: Dictionary = row_variant
			if int(row.get("x", -1)) == save_belt_cell.x and int(row.get("y", -1)) == save_belt_cell.y:
				saved_belt_row = row
			elif int(row.get("x", -1)) == save_smelter_cell.x and int(row.get("y", -1)) == save_smelter_cell.y:
				saved_smelter_row = row
			elif int(row.get("x", -1)) == save_depot_cell.x and int(row.get("y", -1)) == save_depot_cell.y:
				saved_depot_row = row
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_payload.get("inventory", {}).get("steel_plate", 0)) == 2 and str(saved_belt_row.get("cargo", "")) == "steel_plate" and str(saved_smelter_row.get("smelter_recipe_mode", "")) == "steel_plate" and int(saved_depot_row.get("storage_output_next_item", -1)) == 16, "Save v26 should preserve the smelter mode, steel inventory, belt cargo and existing storage cursor positions."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("steel_plate", 0)) == 2 and str(buildings[save_belt_cell].get("cargo", "")) == "steel_plate" and str(buildings[save_smelter_cell].get("smelter_recipe_mode", "")) == "steel_plate" and int(buildings[save_smelter_cell].get("ore_buffer", {}).get("iron_ore", 0)) == 1 and int(buildings[save_smelter_cell].get("ore_buffer", {}).get("carbon_ore", 0)) == 1 and int(buildings[save_depot_cell].get("storage_output_next_item", -1)) == 16, "Loading v26 should restore the selected smelter mode, steel and pending inputs, and the previous depot cursor."):
		return false

	var invalid_mode_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	for row_variant in invalid_mode_payload.get("buildings", []):
		if row_variant is Dictionary and int(row_variant.get("x", -1)) == save_smelter_cell.x and int(row_variant.get("y", -1)) == save_smelter_cell.y:
			row_variant["smelter_recipe_mode"] = "unrecognized_recipe"
	var invalid_mode_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(invalid_mode_file != null, "Could not write the invalid smelter mode fixture."):
		return false
	invalid_mode_file.store_string(JSON.stringify(invalid_mode_payload))
	invalid_mode_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_smelter_cell].get("smelter_recipe_mode", "")) == "automatic", "An unknown recipe mode should load as automatic."):
		return false

	var legacy_v25: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v25["save_version"] = 25
	for row_variant in legacy_v25.get("buildings", []):
		if row_variant is Dictionary:
			row_variant.erase("smelter_recipe_mode")
	var legacy_v25_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_v25_file != null, "Could not write the v25 save migration fixture."):
		return false
	legacy_v25_file.store_string(JSON.stringify(legacy_v25))
	legacy_v25_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings[save_smelter_cell].get("smelter_recipe_mode", "")) == "automatic" and int(inventory.get("steel_plate", -1)) == 2 and int(buildings[save_depot_cell].get("storage_output_next_item", -1)) == 16, "Loading v25 should default smelters to automatic while preserving steel and depot state."):
		return false

	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 24
	var legacy_inventory: Dictionary = (legacy_payload.get("inventory", {}) as Dictionary).duplicate(true)
	legacy_inventory.erase("steel_plate")
	legacy_inventory["iron_plate"] = 7
	legacy_payload["inventory"] = legacy_inventory
	var legacy_buildings: Array = []
	for row_variant in legacy_payload.get("buildings", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		if str(row.get("cargo", "")) != "steel_plate":
			legacy_buildings.append(row)
	legacy_payload["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v24 save migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	inventory = game.get("inventory")
	buildings = game.get("buildings")
	if not _expect(int(inventory.get("steel_plate", -1)) == 0 and int(inventory.get("iron_plate", -1)) == 7 and int(buildings[save_depot_cell].get("storage_output_next_item", -1)) == 16, "Loading v24 should default steel to zero and preserve old inventory and depot cursor data."):
		return false

	game.set("buildings", original_buildings)
	game.set("inventory", original_inventory)
	return true


func _ore_buffer_count_for_test(ore_buffer: Dictionary) -> int:
	var total := 0
	for ore_kind in ore_buffer:
		total += int(ore_buffer[ore_kind])
	return total


func _verify_smelter_recipe_modes(game: Node) -> bool:
	var badge_cases: Array = [["automatic", "AUTO"], ["copper_plate", "Cu"], ["iron_plate", "Fe"], ["steel_plate", "AÇO"], ["silicon_wafer", "Si"], ["aluminum_plate", "Al"], ["nichrome_bar", "NiCr"], ["bronze_bar", "BR"]]
	for badge_case in badge_cases:
		if not _expect(str(game.call("_smelter_recipe_badge_text", str(badge_case[0]))) == str(badge_case[1]), "Each smelter mode should have its explicit short map label."):
			return false
	if not _expect(str(game.call("_smelter_recipe_badge_text", "unknown")) == "AUTO", "An invalid smelter mode should display the automatic badge."):
		return false
	var badge_tile := Rect2(Vector2.ZERO, Vector2(TILE_SIZE, TILE_SIZE))
	var badge_center := badge_tile.position + badge_tile.size * 0.5
	for direction_variant in game.get("DIRECTIONS"):
		var output_direction: Vector2i = direction_variant
		var badge_rect: Rect2 = game.call("_smelter_recipe_badge_rect", badge_tile, output_direction)
		var arrow_end := badge_center + Vector2(output_direction) * 12.0
		var arrow_bounds := Rect2(Vector2(minf(badge_center.x, arrow_end.x) - 1.0, minf(badge_center.y, arrow_end.y) - 1.0), Vector2(absf(arrow_end.x - badge_center.x) + 2.0, absf(arrow_end.y - badge_center.y) + 2.0))
		if not _expect(badge_tile.encloses(badge_rect) and not badge_rect.has_point(badge_center) and not badge_rect.intersects(arrow_bounds), "The smelter badge should stay within the tile and clear the machine center and output arrow in every direction."):
			return false
	var original_buildings: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var original_villagers: Dictionary = (game.get("villagers") as Dictionary).duplicate(true)
	var original_vehicle_state: Variant = game.get("vehicle_state")
	var original_layer := str(game.get("current_layer"))
	var player: Node2D = game.get_node("Player")
	var original_player_position := player.position
	var east := (game.get("DIRECTIONS") as Array).find(Vector2i(1, 0))
	var near_cell := Vector2i(60, 60)
	var other_cell := Vector2i(61, 60)
	var near_smelter := _test_factory_building("smelter", east)
	near_smelter["timer"] = 1.7
	var other_smelter := _test_factory_building("smelter", east)
	game.set("current_layer", "surface")
	game.set("villagers", {})
	var distant_vehicle: Dictionary = (original_vehicle_state as Dictionary).duplicate(true)
	distant_vehicle["position"] = Vector2(-10000.0, -10000.0)
	distant_vehicle["mounted"] = false
	game.set("vehicle_state", distant_vehicle)
	game.set("buildings", {near_cell: near_smelter, other_cell: other_smelter})
	player.position = _cell_center(near_cell)
	for expected_mode in ["copper_plate", "iron_plate", "steel_plate", "silicon_wafer", "aluminum_plate", "nichrome_bar", "bronze_bar", "automatic"]:
		var interact_key := InputEventKey.new()
		interact_key.pressed = true
		interact_key.keycode = KEY_E
		game.call("_input", interact_key)
		var interaction_buildings: Dictionary = game.get("buildings")
		if not _expect(str(interaction_buildings[near_cell].get("smelter_recipe_mode", "")) == expected_mode and str(interaction_buildings[other_cell].get("smelter_recipe_mode", "")) == "automatic" and is_zero_approx(float(interaction_buildings[near_cell].get("timer", -1.0))), "E should cycle only the nearest smelter through each recipe and reset its partial cycle."):
			return false
		var expected_message := "Fundidora agora em modo %s." % str(game.call("_smelter_recipe_mode_name", expected_mode))
		if not _expect(str(game.get("status_message")) == expected_message, "The interaction should confirm the selected smelter recipe."):
			return false
	game.call("_refresh_hud")
	var hud_label: Label = game.get("hud_label")
	if not _expect(hud_label != null and hud_label.text.contains("E perto da fundidora: AUTO → Cu → Fe → AÇO → Si → Al → NiCr → BR") and hud_label.text.contains("placa Al"), "The surface HUD should explain the aluminum, nichrome and bronze recipes and show processed stock."):
		return false

	var recipe_cell := Vector2i(50, 50)
	var recipe_smelter := _test_factory_building("smelter", east)
	var recipe_inventory: Dictionary = original_inventory.duplicate(true)
	recipe_inventory["copper_plate"] = 0
	recipe_inventory["iron_plate"] = 0
	recipe_inventory["steel_plate"] = 0
	recipe_inventory["silicon_wafer"] = 0
	recipe_inventory["aluminum_ore"] = 0
	recipe_inventory["aluminum_plate"] = 0
	game.set("inventory", recipe_inventory)
	if not _expect(str(game.call("_smelter_product", {"aluminum_ore": 1})) == "aluminum_plate" and str(game.call("_item_name", "aluminum_ore")) == "minério de alumínio" and str(game.call("_item_name", "aluminum_plate")) == "placa de alumínio", "Aluminum should have a direct automatic recipe and localized resource names."):
		return false
	recipe_smelter["smelter_recipe_mode"] = "copper_plate"
	recipe_smelter["ore_buffer"] = {"copper_ore": 1, "iron_ore": 2, "carbon_ore": 1}
	recipe_smelter["timer"] = 2.19
	game.set("buildings", {recipe_cell: recipe_smelter})
	game.call("_advance_factory", 0.02)
	var recipe_buildings: Dictionary = game.get("buildings")
	var recipe_buffer: Dictionary = recipe_buildings[recipe_cell].get("ore_buffer", {})
	recipe_inventory = game.get("inventory")
	if not _expect(int(recipe_inventory.get("copper_plate", 0)) == 1 and int(recipe_buffer.get("copper_ore", 0)) == 0 and int(recipe_buffer.get("iron_ore", 0)) == 2 and int(recipe_buffer.get("carbon_ore", 0)) == 1, "Copper mode should consume only copper and leave unrelated ores in the buffer."):
		return false

	recipe_smelter = _test_factory_building("smelter", east)
	recipe_smelter["smelter_recipe_mode"] = "iron_plate"
	recipe_smelter["ore_buffer"] = {"copper_ore": 1, "iron_ore": 1, "carbon_ore": 1}
	recipe_smelter["timer"] = 2.19
	game.set("buildings", {recipe_cell: recipe_smelter})
	game.call("_advance_factory", 0.02)
	recipe_buildings = game.get("buildings")
	recipe_buffer = recipe_buildings[recipe_cell].get("ore_buffer", {})
	recipe_inventory = game.get("inventory")
	if not _expect(int(recipe_inventory.get("iron_plate", 0)) == 1 and int(recipe_buffer.get("iron_ore", 0)) == 0 and int(recipe_buffer.get("copper_ore", 0)) == 1 and int(recipe_buffer.get("carbon_ore", 0)) == 1, "Iron mode should consume iron only, even when copper and carbon are also buffered."):
		return false

	recipe_smelter = _test_factory_building("smelter", east)
	recipe_smelter["smelter_recipe_mode"] = "silicon_wafer"
	recipe_smelter["ore_buffer"] = {"silicon_ore": 1, "iron_ore": 1, "carbon_ore": 1}
	recipe_smelter["timer"] = 2.19
	game.set("buildings", {recipe_cell: recipe_smelter})
	game.call("_advance_factory", 0.02)
	recipe_buildings = game.get("buildings")
	recipe_buffer = recipe_buildings[recipe_cell].get("ore_buffer", {})
	recipe_inventory = game.get("inventory")
	if not _expect(int(recipe_inventory.get("silicon_wafer", 0)) == 1 and int(recipe_buffer.get("silicon_ore", 0)) == 0 and int(recipe_buffer.get("iron_ore", 0)) == 1 and int(recipe_buffer.get("carbon_ore", 0)) == 1, "The silicon recipe should turn one silicon ore into a wafer and leave unrelated ores buffered."):
		return false

	recipe_smelter = _test_factory_building("smelter", east)
	recipe_smelter["smelter_recipe_mode"] = "aluminum_plate"
	recipe_smelter["ore_buffer"] = {"aluminum_ore": 1, "iron_ore": 1}
	recipe_smelter["timer"] = 2.19
	var aluminum_output_belt := _test_factory_building("belt", east)
	game.set("buildings", {recipe_cell: recipe_smelter, recipe_cell + Vector2i(1, 0): aluminum_output_belt})
	game.call("_advance_factory", 0.02)
	recipe_buildings = game.get("buildings")
	recipe_buffer = recipe_buildings[recipe_cell].get("ore_buffer", {})
	if not _expect(str(recipe_buildings[recipe_cell + Vector2i(1, 0)].get("cargo", "")) == "aluminum_plate" and int(recipe_buffer.get("aluminum_ore", 0)) == 0 and int(recipe_buffer.get("iron_ore", 0)) == 1, "The aluminum mode should process exactly its matching ore and deliver the plate to an output belt."):
		return false
	var aluminum_storage: Dictionary = game.call("_normalize_storage_buffer", {"aluminum_ore": 2, "aluminum_plate": 1})
	var aluminum_filter: Dictionary = game.call("_storage_depot_output_choice", aluminum_storage, 0, "aluminum_plate")
	var aluminum_storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	if not _expect(aluminum_storage_kinds.has("aluminum_ore") and aluminum_storage_kinds.has("aluminum_plate") and int(aluminum_storage.get("aluminum_ore", 0)) == 2 and str(aluminum_filter.get("item", "")) == "aluminum_plate", "Aluminum ore and plates should be recognized in depot stock and output filtering."):
		return false

	recipe_smelter = _test_factory_building("smelter", east)
	recipe_smelter["smelter_recipe_mode"] = "silicon_wafer"
	recipe_smelter["ore_buffer"] = {"silicon_ore": 1}
	recipe_smelter["timer"] = 2.19
	var wafer_belt := _test_factory_building("belt", east)
	game.set("buildings", {recipe_cell: recipe_smelter, recipe_cell + Vector2i(1, 0): wafer_belt})
	game.call("_advance_factory", 0.02)
	recipe_buildings = game.get("buildings")
	if not _expect(str(recipe_buildings[recipe_cell + Vector2i(1, 0)].get("cargo", "")) == "silicon_wafer" and int(recipe_buildings[recipe_cell].get("ore_buffer", {}).get("silicon_ore", 0)) == 0, "A smelter should send its silicon wafer to an empty output belt without duplicating it in inventory."):
		return false
	var wafer_storage: Dictionary = game.call("_normalize_storage_buffer", {"silicon_ore": 2, "silicon_wafer": 1})
	var wafer_filter: Dictionary = game.call("_storage_depot_output_choice", wafer_storage, 0, "silicon_wafer")
	var storage_item_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	if not _expect(storage_item_kinds.has("silicon_ore") and storage_item_kinds.has("silicon_wafer") and int(wafer_storage.get("silicon_ore", 0)) == 2 and str(wafer_filter.get("item", "")) == "silicon_wafer", "Silicon ore and wafers should be recognized by depot stock, filtering, and logistics item lists."):
		return false

	recipe_smelter = _test_factory_building("smelter", east)
	recipe_smelter["smelter_recipe_mode"] = "steel_plate"
	recipe_smelter["ore_buffer"] = {"iron_ore": 1, "copper_ore": 4}
	recipe_smelter["timer"] = 1.7
	game.set("buildings", {recipe_cell: recipe_smelter})
	game.call("_advance_factory", 0.02)
	recipe_buildings = game.get("buildings")
	recipe_buffer = recipe_buildings[recipe_cell].get("ore_buffer", {})
	if not _expect(int(recipe_buffer.get("iron_ore", 0)) == 1 and int(recipe_buffer.get("copper_ore", 0)) == 4 and is_zero_approx(float(recipe_buildings[recipe_cell].get("timer", -1.0))) and str(game.call("_factory_status")).contains("Fundidora (Aço) aguardando minérios compatíveis"), "Steel mode should wait for carbon without falling back, consuming ores or keeping a partial cycle."):
		return false

	recipe_smelter = _test_factory_building("smelter", east)
	recipe_smelter["smelter_recipe_mode"] = "copper_plate"
	recipe_smelter["ore_buffer"] = {"carbon_ore": 1, "iron_ore": 1}
	recipe_smelter["timer"] = 2.19
	game.set("buildings", {recipe_cell: recipe_smelter})
	game.call("_advance_factory", 0.02)
	recipe_buildings = game.get("buildings")
	recipe_buffer = recipe_buildings[recipe_cell].get("ore_buffer", {})
	recipe_inventory = game.get("inventory")
	if not _expect(int(recipe_inventory.get("copper_plate", 0)) == 2 and int(recipe_buffer.get("carbon_ore", 0)) == 0 and int(recipe_buffer.get("iron_ore", 0)) == 1, "Copper mode should accept carbon as its equivalent input without consuming iron."):
		return false

	game.set("buildings", original_buildings)
	game.set("inventory", original_inventory)
	game.set("villagers", original_villagers)
	game.set("vehicle_state", original_vehicle_state)
	game.set("current_layer", original_layer)
	player.position = original_player_position
	return true


func _verify_nichrome_alloy(game: Node) -> bool:
	var nickel_ore := str(game.call("_element_item_id", 28, "Ni"))
	var chromium_ore := str(game.call("_element_item_id", 24, "Cr"))
	var original_buildings: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var original_villagers: Dictionary = (game.get("villagers") as Dictionary).duplicate(true)
	var original_rail_train: Dictionary = (game.get("rail_train") as Dictionary).duplicate(true)
	var original_layer := str(game.get("current_layer"))
	var original_seed := int(game.get("world_seed"))
	var player: Node2D = game.get_node("Player")
	var original_player_position := player.position
	var smelter_cell := Vector2i(68, 70)
	var east := (game.get("DIRECTIONS") as Array).find(Vector2i(1, 0))
	var input_buffer := {nickel_ore: 2, chromium_ore: 2}
	var expected_inputs: Array = [nickel_ore, nickel_ore, chromium_ore, chromium_ore]
	if not _expect(str(game.call("_smelter_product", input_buffer, "automatic")) == "nichrome_bar" and (game.call("_smelter_input_ores", input_buffer, "nichrome_bar") as Array) == expected_inputs and str(game.call("_smelter_product", {nickel_ore: 1, chromium_ore: 1}, "nichrome_bar")).is_empty(), "Nichrome should use exactly two nickel ores and two chromium ores, and wait when either input is short."):
		return false
	var storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	var nichrome_storage: Dictionary = game.call("_normalize_storage_buffer", {"nichrome_bar": 1})
	var nichrome_choice: Dictionary = game.call("_storage_depot_output_choice", nichrome_storage, 0, "nichrome_bar")
	if not _expect(storage_kinds.has("nichrome_bar") and str(nichrome_choice.get("item", "")) == "nichrome_bar" and str(game.call("_item_name", "nichrome_bar")) == "barra de nicromo", "Nichrome should have a localized name and work with depot storage and filtered output."):
		return false
	var station_a := Vector2i(18, 18)
	var station_b := Vector2i(20, 18)
	var source_depot := _test_factory_building("storage_depot", east)
	source_depot["stored_items"] = {"nichrome_bar": 1}
	source_depot["storage_output_filter"] = "nichrome_bar"
	var destination_depot := _test_factory_building("storage_depot", east)
	game.set("buildings", {station_a: source_depot, station_b: destination_depot})
	game.set("rail_train", {"exists": true, "route": [station_a, Vector2i(19, 18), station_b], "station_a": station_a, "station_b": station_b, "track_index": 0, "target_index": 2, "travel_direction": 1, "travel_progress": 0.0, "phase": "loading", "timer": 0.0, "cargo": [], "fuel": 1})
	game.call("_advance_rail_train", 0.66)
	game.call("_advance_rail_train", 0.66)
	var alloy_train: Dictionary = game.get("rail_train")
	if not _expect(str(alloy_train.get("phase", "")) == "moving" and (alloy_train.get("cargo", []) as Array).has("nichrome_bar"), "The freight train should load nichrome from a filtered depot and depart with it."):
		return false
	game.call("_advance_rail_train", 2.0)
	game.call("_advance_rail_train", 0.66)
	alloy_train = game.get("rail_train")
	var delivered_depot: Dictionary = (game.get("buildings") as Dictionary)[station_b]
	if not _expect(int(delivered_depot.get("stored_items", {}).get("nichrome_bar", 0)) == 1 and (alloy_train.get("cargo", []) as Array).is_empty(), "The freight train should deliver the alloy to the destination depot."):
		return false
	game.set("market_side", "sell")
	var sell_offers: Array = game.call("_market_offers")
	game.set("market_side", "buy")
	var buy_offers: Array = game.call("_market_offers")
	var buy_found := false
	var sell_found := false
	for offer_variant in buy_offers:
		var offer: Dictionary = offer_variant
		if str(offer.get("item", "")) == "nichrome_bar" and int(offer.get("price", 0)) == 30:
			buy_found = true
	for offer_variant in sell_offers:
		var offer: Dictionary = offer_variant
		if str(offer.get("item", "")) == "nichrome_bar" and int(offer.get("price", 0)) == 20:
			sell_found = true
	if not _expect(buy_found and sell_found, "The market should support buying and selling the nichrome bar."):
		return false

	game.set("villagers", {})
	game.set("current_layer", "surface")
	var inventory: Dictionary = original_inventory.duplicate(true)
	inventory["nichrome_bar"] = 0
	game.set("inventory", inventory)
	var smelter := _test_factory_building("smelter", east)
	smelter["smelter_recipe_mode"] = "nichrome_bar"
	smelter["ore_buffer"] = {nickel_ore: 2, chromium_ore: 2, "iron_ore": 1}
	smelter["timer"] = 2.19
	var output_belt := _test_factory_building("belt", east)
	game.set("buildings", {smelter_cell: smelter, smelter_cell + Vector2i(1, 0): output_belt})
	game.call("_advance_factory", 0.02)
	var production_buildings: Dictionary = game.get("buildings")
	var production_buffer: Dictionary = production_buildings[smelter_cell].get("ore_buffer", {})
	var output_inventory: Dictionary = game.get("inventory")
	if not _expect(str(production_buildings[smelter_cell + Vector2i(1, 0)].get("cargo", "")) == "nichrome_bar" and int(production_buffer.get(nickel_ore, 0)) == 0 and int(production_buffer.get(chromium_ore, 0)) == 0 and int(production_buffer.get("iron_ore", 0)) == 1 and int(output_inventory.get("nichrome_bar", -1)) == 0, "The selected alloy recipe should route one bar to its belt while consuming only the four matching ores."):
		return false

	smelter = _test_factory_building("smelter", east)
	smelter["smelter_recipe_mode"] = "nichrome_bar"
	smelter["ore_buffer"] = {nickel_ore: 2, chromium_ore: 2}
	smelter["timer"] = 2.19
	output_belt = _test_factory_building("belt", east)
	output_belt["cargo"] = "iron_plate"
	game.set("buildings", {smelter_cell: smelter, smelter_cell + Vector2i(1, 0): output_belt})
	game.call("_advance_factory", 0.02)
	production_buildings = game.get("buildings")
	production_buffer = production_buildings[smelter_cell].get("ore_buffer", {})
	if not _expect(int(production_buffer.get(nickel_ore, 0)) == 2 and int(production_buffer.get(chromium_ore, 0)) == 2 and str(production_buildings[smelter_cell + Vector2i(1, 0)].get("cargo", "")) == "iron_plate", "A blocked output belt should keep both alloy inputs in the smelter buffer."):
		return false

	smelter = _test_factory_building("smelter", east)
	smelter["ore_buffer"] = {nickel_ore: 2, chromium_ore: 2}
	smelter["timer"] = 2.19
	game.set("buildings", {smelter_cell: smelter})
	var bars_before := int((game.get("inventory") as Dictionary).get("nichrome_bar", 0))
	game.call("_advance_factory", 0.02)
	production_buildings = game.get("buildings")
	production_buffer = production_buildings[smelter_cell].get("ore_buffer", {})
	if not _expect(int((game.get("inventory") as Dictionary).get("nichrome_bar", 0)) == bars_before + 1 and int(production_buffer.get(nickel_ore, 0)) == 0 and int(production_buffer.get(chromium_ore, 0)) == 0, "Automatic smelting should prioritize a complete nickel-chromium batch and produce one usable bar."):
		return false

	var save_inventory: Dictionary = original_inventory.duplicate(true)
	save_inventory["nichrome_bar"] = 3
	save_inventory["iron_plate"] = 7
	game.set("inventory", save_inventory)
	smelter = _test_factory_building("smelter", east)
	smelter["smelter_recipe_mode"] = "steel_plate"
	smelter["ore_buffer"] = {"iron_ore": 1}
	game.set("buildings", {smelter_cell: smelter})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the nichrome save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(current_payload.get("inventory", {}).get("nichrome_bar", -1)) == 3, "The alloy should persist in the current save."):
		return false
	var legacy_payload: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 31
	var legacy_inventory: Dictionary = (legacy_payload.get("inventory", {}) as Dictionary).duplicate(true)
	legacy_inventory.erase("nichrome_bar")
	legacy_inventory["iron_plate"] = 7
	legacy_payload["inventory"] = legacy_inventory
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write a v31 migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	var migrated_buildings: Dictionary = game.get("buildings")
	var migrated_inventory: Dictionary = game.get("inventory")
	if not _expect(int(migrated_inventory.get("nichrome_bar", -1)) == 0 and int(migrated_inventory.get("iron_plate", -1)) == 7 and str(migrated_buildings.get(smelter_cell, {}).get("smelter_recipe_mode", "")) == "steel_plate", "Loading v31 should initialize the new alloy item without changing old inventory or smelter recipes."):
		return false

	game.set("world_seed", original_seed)
	game.set("current_layer", original_layer)
	game.set("buildings", original_buildings)
	game.set("rail_train", original_rail_train)
	game.set("inventory", original_inventory)
	game.set("villagers", original_villagers)
	player.position = original_player_position
	return true


func _verify_bronze_locomotive(game: Node) -> bool:
	var player: Node2D = game.get("player") as Node2D
	var original_player_position := player.position
	var tin_ore := str(game.call("_element_item_id", 50, "Sn"))
	var original_buildings: Dictionary = (game.get("buildings") as Dictionary).duplicate(true)
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var original_train: Dictionary = (game.get("rail_train") as Dictionary).duplicate(true)
	var original_layer := str(game.get("current_layer"))
	var original_market_side := str(game.get("market_side"))
	var original_market_selection := int(game.get("market_selection"))
	var east := (game.get("DIRECTIONS") as Array).find(Vector2i(1, 0))
	if not _expect(east >= 0, "Bronze production should use the established east-facing direction."):
		return false
	if not _expect(str(game.call("_smelter_product", {"copper_ore": 2, tin_ore: 1}, "bronze_bar")) == "bronze_bar" and (game.call("_smelter_input_ores", {"copper_ore": 2, tin_ore: 1}, "bronze_bar") as Array) == ["copper_ore", "copper_ore", tin_ore] and str(game.call("_smelter_product", {"copper_ore": 1, tin_ore: 1}, "bronze_bar")).is_empty(), "Bronze should require exactly two copper ores and one tin ore, and wait for a full manual batch."):
		return false
	var storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	var bronze_stock: Dictionary = game.call("_normalize_storage_buffer", {"bronze_bar": 2})
	var bronze_filter: Dictionary = game.call("_storage_depot_output_choice", bronze_stock, 0, "bronze_bar")
	if not _expect(storage_kinds.has("bronze_bar") and int(bronze_stock.get("bronze_bar", 0)) == 2 and str(bronze_filter.get("item", "")) == "bronze_bar" and str(game.call("_item_name", "bronze_bar")) == "barra de bronze", "Bronze should have a localized name and work with storage and filtered output."):
		return false
	var buy_found := false
	var sell_found := false
	game.set("market_side", "buy")
	for offer_variant in game.call("_market_offers"):
		var offer: Dictionary = offer_variant
		if str(offer.get("item", "")) == "bronze_bar" and int(offer.get("price", 0)) == 24:
			buy_found = true
	game.set("market_side", "sell")
	var market_inventory: Dictionary = original_inventory.duplicate(true)
	market_inventory["bronze_bar"] = 1
	game.set("inventory", market_inventory)
	for offer_variant in game.call("_market_offers"):
		var offer: Dictionary = offer_variant
		if str(offer.get("item", "")) == "bronze_bar" and int(offer.get("price", 0)) == 16:
			sell_found = true
	if not _expect(buy_found and sell_found, "The market should buy and sell bronze bars."):
		return false

	game.set("current_layer", "surface")
	var smelter_cell := Vector2i(70, 70)
	var output_cell := smelter_cell + Vector2i(1, 0)
	var smelter := _test_factory_building("smelter", east)
	smelter["smelter_recipe_mode"] = "bronze_bar"
	smelter["ore_buffer"] = {"copper_ore": 2, tin_ore: 1, "iron_ore": 1}
	smelter["timer"] = 2.19
	var output_belt := _test_factory_building("belt", east)
	var inventory: Dictionary = original_inventory.duplicate(true)
	inventory["bronze_bar"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {smelter_cell: smelter, output_cell: output_belt})
	game.call("_advance_factory", 0.02)
	var buildings: Dictionary = game.get("buildings")
	var ore_buffer: Dictionary = buildings[smelter_cell].get("ore_buffer", {})
	if not _expect(str(buildings[output_cell].get("cargo", "")) == "bronze_bar" and int(ore_buffer.get("copper_ore", 0)) == 0 and int(ore_buffer.get(tin_ore, 0)) == 0 and int(ore_buffer.get("iron_ore", 0)) == 1 and int((game.get("inventory") as Dictionary).get("bronze_bar", -1)) == 0, "Manual bronze smelting should send one bar to the belt and consume only its copper and tin inputs."):
		return false

	smelter = _test_factory_building("smelter", east)
	smelter["smelter_recipe_mode"] = "bronze_bar"
	smelter["ore_buffer"] = {"copper_ore": 1, tin_ore: 1}
	smelter["timer"] = 1.7
	game.set("buildings", {smelter_cell: smelter})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	ore_buffer = buildings[smelter_cell].get("ore_buffer", {})
	if not _expect(int(ore_buffer.get("copper_ore", 0)) == 1 and int(ore_buffer.get(tin_ore, 0)) == 1 and is_zero_approx(float(buildings[smelter_cell].get("timer", -1.0))) and int((game.get("inventory") as Dictionary).get("bronze_bar", 0)) == 0, "An incomplete manual bronze batch should keep its ores and reset partial progress."):
		return false

	smelter = _test_factory_building("smelter", east)
	smelter["smelter_recipe_mode"] = "bronze_bar"
	smelter["ore_buffer"] = {"copper_ore": 2, tin_ore: 1}
	smelter["timer"] = 2.19
	output_belt = _test_factory_building("belt", east)
	output_belt["cargo"] = "iron_plate"
	game.set("buildings", {smelter_cell: smelter, output_cell: output_belt, output_cell + Vector2i(1, 0): _test_factory_building("belt", east)})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	ore_buffer = buildings[smelter_cell].get("ore_buffer", {})
	if not _expect(int(ore_buffer.get("copper_ore", 0)) == 2 and int(ore_buffer.get(tin_ore, 0)) == 1 and str(buildings[output_cell].get("cargo", "")) == "iron_plate", "A blocked output belt should preserve the full bronze batch."):
		return false

	smelter = _test_factory_building("smelter", east)
	smelter["ore_buffer"] = {"copper_ore": 2, tin_ore: 1}
	smelter["timer"] = 2.19
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["bronze_bar"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {smelter_cell: smelter})
	game.call("_advance_factory", 0.02)
	buildings = game.get("buildings")
	if not _expect(int((game.get("inventory") as Dictionary).get("bronze_bar", 0)) == 1 and (buildings[smelter_cell].get("ore_buffer", {}) as Dictionary).is_empty(), "Automatic smelting should prioritize one complete bronze batch."):
		return false

	var station_a := Vector2i(18, 18)
	var station_b := Vector2i(20, 18)
	var source_depot := _test_factory_building("storage_depot", east)
	source_depot["stored_items"] = {"bronze_bar": 1}
	source_depot["storage_output_filter"] = "bronze_bar"
	var destination_depot := _test_factory_building("storage_depot", east)
	game.set("buildings", {station_a: source_depot, station_b: destination_depot})
	game.set("rail_train", {"exists": true, "route": [station_a, Vector2i(19, 18), station_b], "station_a": station_a, "station_b": station_b, "track_index": 0, "target_index": 2, "travel_direction": 1, "travel_progress": 0.0, "phase": "loading", "timer": 0.0, "cargo": [], "fuel": 1})
	game.call("_advance_rail_train", 0.66)
	game.call("_advance_rail_train", 0.66)
	var train: Dictionary = game.get("rail_train")
	if not _expect(str(train.get("phase", "")) == "moving" and (train.get("cargo", []) as Array).has("bronze_bar"), "The freight train should load filtered bronze from a depot."):
		return false
	game.call("_advance_rail_train", 2.0)
	game.call("_advance_rail_train", 0.66)
	buildings = game.get("buildings")
	if not _expect(int(buildings[station_b].get("stored_items", {}).get("bronze_bar", 0)) == 1, "The freight train should deliver bronze to the destination depot."):
		return false

	var save_cell := Vector2i(100, 70)
	var save_smelter := _test_factory_building("smelter", east)
	save_smelter["smelter_recipe_mode"] = "steel_plate"
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["bronze_bar"] = 3
	inventory["steel_plate"] = 7
	game.set("inventory", inventory)
	game.set("buildings", {save_cell: save_smelter})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the bronze save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(current_payload.get("inventory", {}).get("bronze_bar", -1)) == 3 and str(current_payload.get("buildings", [])[0].get("smelter_recipe_mode", "")) == "steel_plate", "The current save should preserve bronze stock and existing smelter mode."):
		return false
	game.call("_load_game")
	if not _expect(int((game.get("inventory") as Dictionary).get("bronze_bar", -1)) == 3 and str((game.get("buildings") as Dictionary)[save_cell].get("smelter_recipe_mode", "")) == "steel_plate", "Loading the current save should restore bronze stock and the smelter mode."):
		return false
	var legacy_payload: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 33
	var legacy_inventory: Dictionary = (legacy_payload.get("inventory", {}) as Dictionary).duplicate(true)
	legacy_inventory.erase("bronze_bar")
	legacy_inventory["iron_plate"] = 5
	legacy_payload["inventory"] = legacy_inventory
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v33 bronze migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	if not _expect(int((game.get("inventory") as Dictionary).get("bronze_bar", -1)) == 0 and int((game.get("inventory") as Dictionary).get("iron_plate", -1)) == 5, "Loading v33 should add zero bronze without changing existing inventory."):
		return false

	game.set("buildings", original_buildings)
	game.set("inventory", original_inventory)
	game.set("rail_train", original_train)
	game.set("current_layer", original_layer)
	game.set("market_side", original_market_side)
	game.set("market_selection", original_market_selection)
	player.position = original_player_position
	return true


func _verify_lava_foundations(game: Node) -> bool:
	var player: Node2D = game.get("player") as Node2D
	var original_seed := int(game.get("world_seed"))
	var original_position := player.position
	var original_layer := str(game.get("current_layer"))
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	game.set("world_seed", 24680)
	game.call("_generate_world")
	var first_terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	var first_biomes: Dictionary = (game.get("biomes") as Dictionary).duplicate(true)
	var lava_cells: Dictionary = {}
	for cell_variant in first_terrain:
		var cell: Vector2i = cell_variant
		if int(first_terrain[cell]) == TERRAIN_LAVA:
			lava_cells[cell] = true
	if not _expect(lava_cells.size() >= 4 and first_biomes.get(game.get("spawn_cell"), "") == "forest", "A generated world should contain a volcanic patch while keeping its starter clearing safe."):
		return false
	game.call("_generate_world")
	if not _expect((game.get("terrain") as Dictionary) == first_terrain and (game.get("biomes") as Dictionary) == first_biomes, "The same seed should reproduce the volcanic terrain and biome map."):
		return false
	var lava_cell: Vector2i = lava_cells.keys()[0]
	var spawn_cell: Vector2i = game.get("spawn_cell")
	var resources: Dictionary = game.get("resources")
	resources[lava_cell] = {"kind": "copper_ore", "remaining": 5, "deposit_id": "lava_foundation_fixture"}
	game.set("resources", resources)
	game.set("current_layer", "surface")
	game.set("buildings", {})
	game.set("city_buildings", {})
	game.set("village_buildings", {})
	game.set("lava_foundations", {})
	var inventory: Dictionary = original_inventory.duplicate(true)
	inventory["steel_plate"] = 2
	inventory["nichrome_bar"] = 1
	inventory["wood"] = 3
	inventory["stone"] = 4
	game.set("inventory", inventory)
	player.position = _cell_center(lava_cell)
	var lava_center: Vector2 = _cell_center(lava_cell)
	if not _expect(not bool(game.call("is_walkable", lava_center)) and not bool(game.call("_can_place_lava_foundation", spawn_cell)), "Unprepared lava should block walking, and a foundation should not fit on ordinary ground."):
		return false
	game.set("selected_building", "drill")
	game.call("_place_building", lava_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(lava_cell) and int((game.get("inventory") as Dictionary).get("wood", 0)) == 3, "A machine placed directly on lava should be rejected without charging materials."):
		return false
	var foundation_key := InputEventKey.new()
	foundation_key.pressed = true
	foundation_key.keycode = KEY_0
	foundation_key.shift_pressed = true
	game.call("_input", foundation_key)
	if not _expect(str(game.get("selected_building")) == "lava_foundation" and game.call("_building_cost", "lava_foundation") == {"steel_plate": 2, "nichrome_bar": 1}, "Shift+0 should select the refractory foundation with its industrial material cost."):
		return false
	game.call("_place_building", lava_cell)
	var foundations: Dictionary = game.get("lava_foundations")
	resources = game.get("resources")
	if not _expect(bool(foundations.get(lava_cell, false)) and bool(game.call("is_walkable", lava_center)) and int((game.get("inventory") as Dictionary).get("steel_plate", 0)) == 0 and int((game.get("inventory") as Dictionary).get("nichrome_bar", 0)) == 0 and int(resources.get(lava_cell, {}).get("remaining", 0)) == 5, "A foundation should open the lava cell for walking, consume its cost and preserve an ore deposit below it."):
		return false
	game.set("selected_building", "drill")
	game.call("_place_building", lava_cell)
	var buildings: Dictionary = game.get("buildings")
	if not _expect(str(buildings.get(lava_cell, {}).get("kind", "")) == "drill" and (game.get("lava_foundations") as Dictionary).has(lava_cell) and int((game.get("resources") as Dictionary).get(lava_cell, {}).get("remaining", 0)) == 5, "A miner should install over the foundation without consuming the buried deposit."):
		return false
	game.call("_remove_building", lava_cell)
	if not _expect(not (game.get("buildings") as Dictionary).has(lava_cell) and (game.get("lava_foundations") as Dictionary).has(lava_cell), "Dismantling a machine should leave its foundation in place."):
		return false
	game.call("_remove_building", lava_cell)
	if not _expect(not (game.get("lava_foundations") as Dictionary).has(lava_cell) and not bool(game.call("is_walkable", lava_center)), "Dismantling an empty foundation should restore the lava barrier."):
		return false
	var foundation_state: Dictionary = game.get("lava_foundations")
	foundation_state[lava_cell] = true
	game.set("lava_foundations", foundation_state)
	var building_state: Dictionary = game.get("buildings")
	building_state[lava_cell] = _test_factory_building("drill", 0)
	game.set("buildings", building_state)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the volcanic foundation save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_foundation_found := false
	if current_payload is Dictionary:
		for row_variant in current_payload.get("lava_foundations", []):
			if row_variant is Dictionary and int(row_variant.get("x", -1)) == lava_cell.x and int(row_variant.get("y", -1)) == lava_cell.y:
				saved_foundation_found = true
				break
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and saved_foundation_found, "The current save should include the refractory foundation cell."):
		return false
	game.call("_load_game")
	if not _expect((game.get("lava_foundations") as Dictionary).has(lava_cell) and str((game.get("buildings") as Dictionary).get(lava_cell, {}).get("kind", "")) == "drill" and int((game.get("resources") as Dictionary).get(lava_cell, {}).get("remaining", 0)) == 5, "Loading the current save should restore the foundation, machine and resource beneath lava."):
		return false
	var legacy_payload: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 34
	legacy_payload.erase("lava_foundations")
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v34 volcanic migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	if not _expect((game.get("lava_foundations") as Dictionary).has(lava_cell) and str((game.get("buildings") as Dictionary).get(lava_cell, {}).get("kind", "")) == "drill", "Loading v34 should add a free foundation under an existing machine that moved onto newly generated lava."):
		return false
	legacy_payload = (current_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 34
	legacy_payload.erase("lava_foundations")
	legacy_payload["buildings"] = []
	legacy_payload["player"] = [lava_center.x, lava_center.y]
	legacy_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v34 player-on-lava fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	if not _expect((game.get("lava_foundations") as Dictionary).has(lava_cell) and bool(game.call("is_walkable", lava_center)), "Loading v34 should preserve a player standing on newly generated lava with a free foundation."):
		return false
	legacy_payload = (current_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 34
	legacy_payload.erase("lava_foundations")
	legacy_payload["buildings"] = []
	legacy_payload["player"] = [_cell_center(spawn_cell).x, _cell_center(spawn_cell).y]
	legacy_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the empty v34 migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	if not _expect((game.get("lava_foundations") as Dictionary).is_empty() and int((game.get("inventory") as Dictionary).get("nichrome_bar", -1)) == 0, "Loading v34 without legacy structures on lava should not invent foundations or change inventory."):
		return false
	game.set("world_seed", original_seed)
	game.call("_generate_world")
	game.set("inventory", original_inventory)
	game.set("current_layer", original_layer)
	player.position = original_position
	return true


func _verify_environmental_heaters(game: Node) -> bool:
	var player: Node2D = game.get("player") as Node2D
	var original_seed := int(game.get("world_seed"))
	var original_position := player.position
	var original_layer := str(game.get("current_layer"))
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	game.set("world_seed", 24681)
	game.call("_generate_world")
	var generated_biomes: Dictionary = (game.get("biomes") as Dictionary).duplicate(true)
	var frozen_cells: Array[Vector2i] = []
	for cell_variant in generated_biomes:
		var cell: Vector2i = cell_variant
		if str(generated_biomes[cell]) == BIOME_FROZEN and int((game.get("terrain") as Dictionary).get(cell, 1)) != 1:
			frozen_cells.append(cell)
	var spawn_cell: Vector2i = game.get("spawn_cell")
	if not _expect(frozen_cells.size() >= 4 and str(generated_biomes.get(spawn_cell, "")) == "forest", "Each seeded world should contain a frozen land patch while leaving the starter clearing safe."):
		return false
	game.call("_generate_world")
	if not _expect((game.get("biomes") as Dictionary) == generated_biomes, "The same seed should reproduce frozen regions and biome boundaries."):
		return false
	var cold_cell := Vector2i(-1, -1)
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	var city_buildings: Dictionary = game.get("city_buildings")
	var village_buildings: Dictionary = game.get("village_buildings")
	var terrain: Dictionary = game.get("terrain")
	for cell in frozen_cells:
		if cell.x >= 2 and cell.x <= 73 and cell.y >= 2 and cell.y <= 73 and int(terrain.get(cell, 1)) != 1 and int(terrain.get(cell, 1)) != 3 and not resources.has(cell) and not buildings.has(cell) and not city_buildings.has(cell) and not village_buildings.has(cell):
			cold_cell = cell
			break
	if not _expect(cold_cell.x >= 2, "The generated frozen region should have an empty cell for a heater."):
		return false
	var heater_cell := cold_cell
	var belt_cell := heater_cell + Vector2i(1, 0)
	var output_cell := heater_cell + Vector2i(2, 0)
	var range_edge_cell := heater_cell + Vector2i(4, 0)
	var outside_range_cell := heater_cell + Vector2i(5, 0)
	var biomes: Dictionary = game.get("biomes")
	for cell in [heater_cell, belt_cell, output_cell, range_edge_cell, outside_range_cell]:
		biomes[cell] = BIOME_FROZEN
	game.set("biomes", biomes)
	game.set("current_layer", "surface")
	player.position = _cell_center(heater_cell)
	var inventory: Dictionary = original_inventory.duplicate(true)
	inventory["steel_plate"] = 2
	inventory["circuit"] = 1
	game.set("inventory", inventory)
	var heater_key := InputEventKey.new()
	heater_key.pressed = true
	heater_key.keycode = KEY_4
	heater_key.shift_pressed = true
	game.call("_input", heater_key)
	if not _expect(str(game.get("selected_building")) == "heater" and game.call("_building_cost", "heater") == {"steel_plate": 2, "circuit": 1}, "Shift+4 should select an electric heater with its planned steel-and-circuit cost."):
		return false
	game.call("_place_building", heater_cell)
	buildings = game.get("buildings")
	if not _expect(str(buildings.get(heater_cell, {}).get("kind", "")) == "heater" and int((game.get("inventory") as Dictionary).get("steel_plate", -1)) == 0 and int((game.get("inventory") as Dictionary).get("circuit", -1)) == 0, "Placing a heater should consume two steel plates and one circuit."):
		return false
	var generator_cell := heater_cell + Vector2i(-1, 0)
	var belt := _test_factory_building("belt", 0)
	belt["cargo"] = "copper_ore"
	belt["timer"] = 0.55
	buildings[belt_cell] = belt
	buildings[output_cell] = _test_factory_building("belt", 0)
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	var power_states: Dictionary = game.get("power_consumer_states")
	buildings = game.get("buildings")
	if not _expect(str(power_states.get(heater_cell, "")) == "disconnected" and is_equal_approx(float(buildings[belt_cell].get("timer", -1.0)), 0.55) and str(buildings[belt_cell].get("cargo", "")) == "copper_ore", "A heater outside the network should leave cold logistics paused without losing cargo or progress."):
		return false
	var generator := _test_factory_building("power_generator")
	generator["power_charge"] = 0
	buildings[generator_cell] = generator
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	power_states = game.get("power_consumer_states")
	buildings = game.get("buildings")
	if not _expect(str(power_states.get(heater_cell, "")) == "unpowered" and is_equal_approx(float(buildings[belt_cell].get("timer", -1.0)), 0.55) and str(buildings[belt_cell].get("cargo", "")) == "copper_ore", "A heater connected to an empty generator should remain cold and preserve a belt's cargo and progress."):
		return false
	generator = buildings[generator_cell]
	generator["power_charge"] = 1
	buildings[generator_cell] = generator
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.1)
	power_states = game.get("power_consumer_states")
	buildings = game.get("buildings")
	if not _expect(str(power_states.get(heater_cell, "")) == "powered" and str(buildings[belt_cell].get("cargo", "")) == "" and str(buildings[output_cell].get("cargo", "")) == "copper_ore", "A powered heater should warm nearby logistics and let the waiting belt resume."):
		return false
	if not _expect(not bool(game.call("_is_cold_unheated", range_edge_cell)) and bool(game.call("_is_cold_unheated", outside_range_cell)), "A powered heater should cover four orthogonal cells and leave the fifth cold."):
		return false
	game.call("_refresh_hud")
	var hud_label: Label = game.get("hud_label") as Label
	if not _expect(hud_label != null and hud_label.text.contains("Bioma: Congelado"), "The HUD should identify the frozen biome."):
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the heater save."):
		return false
	var payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The heater should use the existing compatible save version."):
		return false
	var saved_heater := false
	for row_variant in payload.get("buildings", []):
		if row_variant is Dictionary and int(row_variant.get("x", -1)) == heater_cell.x and int(row_variant.get("y", -1)) == heater_cell.y and str(row_variant.get("kind", "")) == "heater":
			saved_heater = true
			break
	if not _expect(saved_heater, "The current save should serialize an installed heater as a normal building."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings.get(heater_cell, {}).get("kind", "")) == "heater", "Loading an existing-version save should restore the heater."):
		return false
	game.call("_advance_power_grid", 0.0)
	power_states = game.get("power_consumer_states")
	if not _expect(str(power_states.get(heater_cell, "")) == "powered", "A loaded heater should reconnect to its saved generator and network."):
		return false
	game.set("world_seed", original_seed)
	game.call("_generate_world")
	game.set("inventory", original_inventory)
	game.set("current_layer", original_layer)
	player.position = original_position
	return true


func _verify_orbital_survey(game: Node) -> bool:
	var player: Node2D = game.get("player") as Node2D
	var camera: Camera2D = game.get("camera") as Camera2D
	var original_seed := int(game.get("world_seed"))
	var original_position := player.position
	var original_layer := str(game.get("current_layer"))
	var original_inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	var original_survey := bool(game.get("orbital_survey_unlocked"))
	var original_zoom: Vector2 = game.get("normal_camera_zoom")
	game.set("world_seed", 24682)
	game.call("_generate_world")
	game.set("current_layer", "surface")
	game.set("orbital_survey_unlocked", false)
	game.set("orbital_map_active", false)
	var spawn_cell: Vector2i = game.get("spawn_cell")
	var launch_pad_cell := spawn_cell + Vector2i(3, 2)
	player.position = _cell_center(launch_pad_cell)
	camera.position = Vector2.ZERO
	camera.zoom = original_zoom
	var inventory: Dictionary = original_inventory.duplicate(true)
	inventory["steel_plate"] = 6
	inventory["circuit"] = 3
	inventory["aluminum_plate"] = 2
	game.set("inventory", inventory)
	var pad_key := InputEventKey.new()
	pad_key.pressed = true
	pad_key.keycode = KEY_F5
	pad_key.shift_pressed = true
	game.call("_input", pad_key)
	if not _expect(str(game.get("selected_building")) == "orbital_launch_pad" and game.call("_building_cost", "orbital_launch_pad") == {"steel_plate": 6, "circuit": 3, "aluminum_plate": 2}, "Shift+F5 should select the orbital launch pad with its industrial construction cost."):
		return false
	game.call("_place_building", launch_pad_cell)
	var buildings: Dictionary = game.get("buildings")
	if not _expect(str(buildings.get(launch_pad_cell, {}).get("kind", "")) == "orbital_launch_pad" and int((game.get("inventory") as Dictionary).get("steel_plate", -1)) == 0 and int((game.get("inventory") as Dictionary).get("circuit", -1)) == 0 and int((game.get("inventory") as Dictionary).get("aluminum_plate", -1)) == 0, "Placing the launch pad should consume steel, circuits and aluminum."):
		return false
	var map_key := InputEventKey.new()
	map_key.pressed = true
	map_key.keycode = KEY_Z
	game.call("_input", map_key)
	if not _expect(not bool(game.get("orbital_map_active")) and camera.zoom == original_zoom and str(game.get("status_message")).contains("satélite"), "Z should remain locked until the orbital survey satellite launches."):
		return false
	var launch_cost: Dictionary = game.get("ORBITAL_SATELLITE_COST")
	inventory = game.get("inventory")
	for item in launch_cost:
		inventory[item] = int(launch_cost[item])
	inventory["circuit"] = int(launch_cost["circuit"]) - 1
	game.set("inventory", inventory)
	var incomplete_inventory: Dictionary = inventory.duplicate(true)
	var interact_key := InputEventKey.new()
	interact_key.pressed = true
	interact_key.keycode = KEY_E
	game.call("_input", interact_key)
	if not _expect(not bool(game.get("orbital_survey_unlocked")) and (game.get("inventory") as Dictionary) == incomplete_inventory and str(game.get("status_message")).contains("Faltam materiais"), "An incomplete satellite launch should preserve all items and explain the missing components."):
		return false
	inventory["circuit"] = int(launch_cost["circuit"])
	game.set("inventory", inventory)
	game.call("_input", interact_key)
	inventory = game.get("inventory")
	var launch_items_consumed := true
	for item in launch_cost:
		launch_items_consumed = launch_items_consumed and int(inventory.get(item, -1)) == 0
	if not _expect(bool(game.get("orbital_survey_unlocked")) and str(game.get("status_message")).contains("pressione Z") and launch_items_consumed, "A complete satellite launch should unlock the planetary view and consume its launch components once."):
		return false
	game.call("_input", map_key)
	var world_pixels := float(game.get("WORLD_SIZE")) * float(game.get("TILE_SIZE"))
	if not _expect(bool(game.get("orbital_map_active")) and camera.zoom.x < original_zoom.x and is_equal_approx(camera.global_position.x, world_pixels * 0.5) and is_equal_approx(camera.global_position.y, world_pixels * 0.5), "The unlocked orbital view should zoom out and center the whole planet."):
		return false
	game.call("_input", map_key)
	if not _expect(not bool(game.get("orbital_map_active")) and camera.zoom == original_zoom, "Z should return to the normal player camera."):
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the orbital survey save."):
		return false
	var payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and bool(payload.get("orbital_survey_unlocked", false)), "Save v36 should persist the orbital satellite unlock."):
		return false
	game.call("_load_game")
	if not _expect(bool(game.get("orbital_survey_unlocked")) and not bool(game.get("orbital_map_active")), "Loading v36 should restore the satellite unlock and close the overview camera."):
		return false
	var legacy_payload: Dictionary = (payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 35
	legacy_payload.erase("orbital_survey_unlocked")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(save_file != null, "Could not write the v35 orbital migration fixture."):
		return false
	save_file.store_string(JSON.stringify(legacy_payload))
	save_file.close()
	game.call("_load_game")
	if not _expect(not bool(game.get("orbital_survey_unlocked")) and str((game.get("buildings") as Dictionary).get(launch_pad_cell, {}).get("kind", "")) == "orbital_launch_pad", "Loading v35 should preserve the launch pad and keep orbital view locked until a satellite is launched."):
		return false
	game.set("world_seed", original_seed)
	game.call("_generate_world")
	game.set("inventory", original_inventory)
	game.set("current_layer", original_layer)
	game.set("orbital_survey_unlocked", original_survey)
	game.set("orbital_map_active", false)
	player.position = original_position
	camera.position = Vector2.ZERO
	camera.zoom = original_zoom
	camera.position_smoothing_enabled = true
	return true


func _verify_silicon_save_migration(game: Node) -> bool:
	game.set("world_seed", 93841)
	game.call("_generate_world")
	var generated_resources: Dictionary = game.get("resources")
	var generated_silicon_cells: Array[Vector2i] = []
	var generated_aluminum_cells: Array[Vector2i] = []
	for cell_variant in generated_resources:
		var cell: Vector2i = cell_variant
		var resource_kind := str(generated_resources[cell].get("kind", ""))
		if resource_kind == "silicon_ore":
			generated_silicon_cells.append(cell)
		elif resource_kind == "aluminum_ore":
			generated_aluminum_cells.append(cell)
	if not _expect(not generated_silicon_cells.is_empty() and not generated_aluminum_cells.is_empty(), "The migration fixture needs generated silicon and aluminum deposits."):
		return false
	var game_inventory: Dictionary = game.get("inventory")
	game_inventory["silicon_wafer"] = 3
	game.set("inventory", game_inventory)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the silicon and aluminum v31 save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The element save should use schema v31."):
		return false
	var saved_silicon_count := 0
	for row_variant in current_payload.get("resources", []):
		if row_variant is Dictionary and str(row_variant.get("kind", "")) == "silicon_ore":
			saved_silicon_count += 1
	if not _expect(saved_silicon_count == generated_silicon_cells.size() and int(current_payload.get("inventory", {}).get("silicon_wafer", 0)) == 3, "A v31 save should persist generated silicon deposits and wafer inventory."):
		return false
	var legacy_v28: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_v28["save_version"] = 28
	var occupied_cell: Vector2i = generated_silicon_cells[0]
	var legacy_resources: Array = []
	var existing_copper_cell := Vector2i(-1, -1)
	for row_variant in legacy_v28.get("resources", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var resource_kind := str(row.get("kind", ""))
		if resource_kind == "silicon_ore" or resource_kind == "aluminum_ore":
			continue
		if resource_kind == "copper_ore" and existing_copper_cell.x < 0:
			existing_copper_cell = Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
			row["remaining"] = 7
		legacy_resources.append(row)
	legacy_v28["resources"] = legacy_resources
	var legacy_inventory: Dictionary = (legacy_v28.get("inventory", {}) as Dictionary).duplicate(true)
	legacy_inventory.erase("silicon_ore")
	legacy_inventory.erase("silicon_wafer")
	legacy_inventory.erase("aluminum_ore")
	legacy_inventory.erase("aluminum_plate")
	legacy_v28["inventory"] = legacy_inventory
	var legacy_buildings: Array = (legacy_v28.get("buildings", []) as Array).duplicate(true)
	legacy_buildings.append({"x": occupied_cell.x, "y": occupied_cell.y, "kind": "storage_depot", "direction": 0, "cargo": "", "stored_items": {}, "ore_buffer": {}})
	legacy_v28["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v28 silicon migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v28))
	legacy_file.close()
	game.call("_load_game")
	var migrated_resources: Dictionary = game.get("resources")
	var migrated_buildings: Dictionary = game.get("buildings")
	var migrated_inventory: Dictionary = game.get("inventory")
	var migrated_silicon_count := 0
	var migrated_aluminum_count := 0
	for cell_variant in migrated_resources:
		var resource_kind := str(migrated_resources[cell_variant].get("kind", ""))
		if resource_kind == "silicon_ore":
			migrated_silicon_count += 1
		elif resource_kind == "aluminum_ore":
			migrated_aluminum_count += 1
	if not _expect(migrated_silicon_count > 0 and migrated_aluminum_count > 0 and not migrated_resources.has(occupied_cell) and migrated_buildings.has(occupied_cell) and existing_copper_cell.x >= 0 and int(migrated_resources.get(existing_copper_cell, {}).get("remaining", -1)) == 7 and int(migrated_inventory.get("silicon_ore", -1)) == 0 and int(migrated_inventory.get("silicon_wafer", -1)) == 0 and int(migrated_inventory.get("aluminum_ore", -1)) == 0 and int(migrated_inventory.get("aluminum_plate", -1)) == 0, "A v28 save should add missing silicon and aluminum only to free cells while preserving a placed building, changed copper deposit and empty inventories."):
		return false
	return true


func _verify_aluminum_save_migration(game: Node) -> bool:
	game.set("world_seed", 93842)
	game.call("_generate_world")
	var generated_resources: Dictionary = game.get("resources")
	var generated_aluminum_cells: Array[Vector2i] = []
	var deposit_cell := Vector2i(-1, -1)
	for cell_variant in generated_resources:
		var cell: Vector2i = cell_variant
		if str(generated_resources[cell].get("kind", "")) == "aluminum_ore":
			generated_aluminum_cells.append(cell)
			deposit_cell = cell if deposit_cell.x < 0 else deposit_cell
	if not _expect(not generated_aluminum_cells.is_empty(), "The v29 migration fixture needs generated aluminum deposits."):
		return false
	var before_mining := int(generated_resources[deposit_cell].get("remaining", 0))
	var inventory: Dictionary = game.get("inventory")
	var ore_before := int(inventory.get("aluminum_ore", 0))
	game.set("current_layer", "surface")
	if not _expect(bool(game.call("_mine_cell", deposit_cell)) and int((game.get("resources") as Dictionary)[deposit_cell].get("remaining", 0)) == before_mining - 1 and int((game.get("inventory") as Dictionary).get("aluminum_ore", 0)) == ore_before + 1, "Aluminum should be manually mineable from its generated deposit."):
		return false
	var east := (game.get("DIRECTIONS") as Array).find(Vector2i(1, 0))
	var drill := _test_factory_building("drill", east)
	var output_belt := _test_factory_building("belt", east)
	var output_cell := deposit_cell + Vector2i(1, 0)
	game.set("buildings", {deposit_cell: drill, output_cell: output_belt})
	game.call("_advance_factory", 1.7)
	var drilled_buildings: Dictionary = game.get("buildings")
	if not _expect(str(drilled_buildings[output_cell].get("cargo", "")) == "aluminum_ore" and int((game.get("resources") as Dictionary)[deposit_cell].get("remaining", 0)) == before_mining - 2, "An ordinary surface drill should extract aluminum to a belt."):
		return false
	var game_inventory: Dictionary = game.get("inventory")
	game_inventory["aluminum_plate"] = 3
	game.set("inventory", game_inventory)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the aluminum v31 save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	var saved_aluminum_count := 0
	if current_payload is Dictionary:
		for row_variant in current_payload.get("resources", []):
			if row_variant is Dictionary and str(row_variant.get("kind", "")) == "aluminum_ore":
				saved_aluminum_count += 1
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and not current_payload.has("cave_resource_pillars") and saved_aluminum_count == generated_aluminum_cells.size() and int(current_payload.get("inventory", {}).get("aluminum_plate", 0)) == 3, "A v31 save should persist aluminum deposits and stock without serializing derived cave links."):
		return false
	var expected_deposit_id := str(generated_resources[deposit_cell].get("deposit_id", ""))
	game.call("_load_game")
	var loaded_resources: Dictionary = game.get("resources")
	var loaded_pillars: Dictionary = game.get("cave_resource_pillars")
	var loaded_pillar: Dictionary = loaded_pillars.get(deposit_cell, {})
	if not _expect(str(loaded_pillar.get("deposit_id", "")) == expected_deposit_id and loaded_pillar.get("surface_cell", Vector2i(-1, -1)) == deposit_cell and int(loaded_resources.get(deposit_cell, {}).get("remaining", -1)) == before_mining - 2 and int((game.get("inventory") as Dictionary).get("aluminum_plate", -1)) == 3, "Loading v31 should rebuild the derived pillar link and retain the shared deposit amount and inventory."):
		return false
	var legacy_v29: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_v29["save_version"] = 29
	var occupied_cell: Vector2i = generated_aluminum_cells[0]
	var legacy_resources: Array = []
	var existing_copper_cell := Vector2i(-1, -1)
	for row_variant in legacy_v29.get("resources", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		if str(row.get("kind", "")) == "aluminum_ore":
			continue
		if str(row.get("kind", "")) == "copper_ore" and existing_copper_cell.x < 0:
			existing_copper_cell = Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
			row["remaining"] = 7
		legacy_resources.append(row)
	legacy_v29["resources"] = legacy_resources
	var legacy_inventory: Dictionary = (legacy_v29.get("inventory", {}) as Dictionary).duplicate(true)
	legacy_inventory.erase("aluminum_ore")
	legacy_inventory.erase("aluminum_plate")
	legacy_v29["inventory"] = legacy_inventory
	var legacy_buildings: Array = (legacy_v29.get("buildings", []) as Array).duplicate(true)
	legacy_buildings.append({"x": occupied_cell.x, "y": occupied_cell.y, "kind": "storage_depot", "direction": 0, "cargo": "", "stored_items": {}, "ore_buffer": {}})
	legacy_v29["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v29 aluminum migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v29))
	legacy_file.close()
	game.call("_load_game")
	var migrated_resources: Dictionary = game.get("resources")
	var migrated_buildings: Dictionary = game.get("buildings")
	var migrated_inventory: Dictionary = game.get("inventory")
	var migrated_pillars: Dictionary = game.get("cave_resource_pillars")
	var migrated_aluminum_count := 0
	var migrated_pillar_link_found := false
	for cell_variant in migrated_resources:
		var cell: Vector2i = cell_variant
		var resource_kind := str(migrated_resources[cell].get("kind", ""))
		if resource_kind == "aluminum_ore":
			migrated_aluminum_count += 1
			var pillar: Dictionary = migrated_pillars.get(cell, {})
			if cell != occupied_cell and pillar.get("surface_cell", Vector2i(-1, -1)) == cell and str(pillar.get("deposit_id", "")) == str(migrated_resources[cell].get("deposit_id", "")):
				migrated_pillar_link_found = true
	if not _expect(migrated_aluminum_count > 0 and migrated_pillar_link_found and not migrated_resources.has(occupied_cell) and migrated_buildings.has(occupied_cell) and existing_copper_cell.x >= 0 and int(migrated_resources.get(existing_copper_cell, {}).get("remaining", -1)) == 7 and int(migrated_inventory.get("aluminum_ore", -1)) == 0 and int(migrated_inventory.get("aluminum_plate", -1)) == 0, "A v29 load should rebuild cave links for free aluminum deposits while preserving a building, changed copper deposit and empty aluminum inventory."):
		return false
	return true


func _verify_periodic_catalog(game: Node) -> bool:
	game.set("world_seed", 88040)
	game.call("_generate_world")
	var elements: Array = game.get("periodic_elements")
	if not _expect(elements.size() == 118, "The periodic catalog should contain all 118 elements."):
		return false
	var symbols: Dictionary = {}
	var item_ids: Dictionary = {}
	var product_ids: Dictionary = {}
	var inventory: Dictionary = game.get("inventory")
	var storage_kinds: Array = game.get("STORAGE_ITEM_KINDS")
	var ore_kinds: Array = game.get("ORE_KINDS")
	for index in range(elements.size()):
		var element: Dictionary = elements[index]
		var atomic_number := int(element.get("z", 0))
		var symbol := str(element.get("symbol", ""))
		var catalog_item_id := str(element.get("item_id", ""))
		var product_id := str(element.get("product_id", ""))
		if not _expect(atomic_number == index + 1 and not symbol.is_empty() and not str(element.get("name", "")).is_empty() and ["mineral", "volatile", "radioactive", "anomaly"].has(str(element.get("source", ""))), "Element entries should have a complete, ordered identity and source class."):
			return false
		if not _expect(not symbols.has(symbol) and not item_ids.has(catalog_item_id) and ore_kinds.has(catalog_item_id) and storage_kinds.has(catalog_item_id) and storage_kinds.has(product_id) and inventory.has(catalog_item_id) and inventory.has(product_id), "Element symbols and raw item IDs should be unique and every raw/processed item should join mining, inventory and storage."):
			return false
		symbols[symbol] = true
		item_ids[catalog_item_id] = true
		product_ids[product_id] = true
	if not _expect(str(game.call("_element_item_id", 29, "Cu")) == "copper_ore" and str(game.call("_element_item_id", 26, "Fe")) == "iron_ore" and str(game.call("_element_product_id", 6, "C")) == "copper_plate", "The periodic catalog should retain existing copper, iron and carbon IDs and the carbon equivalence recipe."):
		return false
	var resources: Dictionary = game.get("resources")
	var biomes: Dictionary = game.get("biomes")
	var deposit_cells_by_item: Dictionary = {}
	for cell_variant in resources:
		var cell: Vector2i = cell_variant
		var resource_item_id := str(resources[cell].get("kind", ""))
		if resource_item_id.begins_with("element_"):
			deposit_cells_by_item[resource_item_id] = cell
	for element in elements:
		var expected_item_id := str(element.get("item_id", ""))
		if expected_item_id.begins_with("element_"):
			if not _expect(deposit_cells_by_item.has(expected_item_id), "Every new periodic element should have a generated deposit on the seeded world (%s)." % expected_item_id):
				return false
			var deposit_cell: Vector2i = deposit_cells_by_item[expected_item_id]
			var preferred_biome := str(game.call("_periodic_element_biome_affinity", element))
			if not _expect(str(biomes.get(deposit_cell, "")) == preferred_biome, "Element deposits should follow their source class or regional biome affinity."):
				return false
	var lithium_id := str(elements[2].get("item_id", ""))
	var lithium_product_id := str(elements[2].get("product_id", ""))
	if not _expect(str(game.call("_smelter_product", {lithium_id: 1}, "automatic")) == lithium_product_id and (game.call("_smelter_input_ores", {lithium_id: 1}, lithium_product_id) as Array) == [lithium_id], "A new element should have an automatic smelting product and consume its matching ore."):
		return false
	var smelter_cell := Vector2i(72, 72)
	var smelter := _test_factory_building("smelter")
	smelter["ore_buffer"] = {lithium_id: 1}
	smelter["timer"] = 2.19
	game.set("buildings", {smelter_cell: smelter})
	var lithium_product_before := int(inventory.get(lithium_product_id, 0))
	game.call("_advance_factory", 0.02)
	if not _expect(int((game.get("inventory") as Dictionary).get(lithium_product_id, 0)) == lithium_product_before + 1 and int((game.get("buildings") as Dictionary)[smelter_cell].get("ore_buffer", {}).get(lithium_id, 0)) == 0, "The smelter should turn a new element ore into its corresponding bar."):
		return false
	game.set("buildings", {})
	inventory[lithium_id] = 1
	game.set("inventory", inventory)
	game.set("market_side", "sell")
	var sell_offers: Array = game.call("_market_offers")
	var lithium_offer_found := false
	var lithium_product_offer_found := false
	for offer in sell_offers:
		if str(offer.get("item", "")) == lithium_id:
			lithium_offer_found = true
		if str(offer.get("item", "")) == lithium_product_id:
			lithium_product_offer_found = true
	if not _expect(lithium_offer_found and lithium_product_offer_found, "Both raw and processed periodic elements should have market value."):
		return false
	inventory[lithium_id] = 0
	game.set("inventory", inventory)
	game.set("market_side", "buy")
	game.call("_toggle_element_catalog")
	var hud: Label = game.get("hud_label")
	if not _expect(hud != null and hud.text.contains("Tabela periódica") and hud.text.contains("118"), "The catalog screen should show the complete element set and discovery count."):
		return false
	game.call("_handle_element_catalog_input", KEY_DOWN)
	if not _expect(int(game.get("element_catalog_selection")) == 1, "The element catalog should navigate by atomic number."):
		return false
	game.call("_toggle_element_catalog")
	var lithium_cell: Vector2i = deposit_cells_by_item.get(lithium_id, Vector2i(-1, -1))
	var lithium_deposit: Dictionary = resources.get(lithium_cell, {})
	var before_mining := int(lithium_deposit.get("remaining", 0))
	var inventory_before := int(inventory.get(lithium_id, 0))
	game.set("current_layer", "surface")
	if not _expect(lithium_cell.x >= 0 and bool(game.call("_mine_cell", lithium_cell)) and int((game.get("resources") as Dictionary)[lithium_cell].get("remaining", -1)) == before_mining - 1, "A new periodic deposit should be manually mineable on the surface."):
		return false
	game.set("current_layer", "cave")
	if not _expect(bool(game.call("_mine_cell", lithium_cell)) and int((game.get("resources") as Dictionary)[lithium_cell].get("remaining", -1)) == before_mining - 2 and int((game.get("inventory") as Dictionary).get(lithium_id, 0)) == inventory_before + 2 and int(game.call("_element_catalog_discovery_count")) >= 1, "The linked cave pillar should consume the shared reserve and record element discovery."):
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the periodic element save."):
		return false
	var current_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(current_payload is Dictionary and int(current_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and (current_payload.get("element_discoveries", []) as Array).has(lithium_id), "Save v31 should persist periodic element discovery."):
		return false
	game.call("_load_game")
	if not _expect(int(game.call("_element_catalog_discovery_count")) >= 1 and int((game.get("resources") as Dictionary)[lithium_cell].get("remaining", -1)) == before_mining - 2, "Loading v31 should preserve discovery and the mined shared reserve."):
		return false
	var legacy_v30: Dictionary = (current_payload as Dictionary).duplicate(true)
	legacy_v30["save_version"] = 30
	legacy_v30.erase("element_discoveries")
	var legacy_resources: Array = []
	var occupied_cell := Vector2i(-1, -1)
	var expected_regenerated_cell := Vector2i(-1, -1)
	for row_variant in legacy_v30.get("resources", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var legacy_item_id := str(row.get("kind", ""))
		if legacy_item_id.begins_with("element_"):
			var cell := Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
			if occupied_cell.x < 0:
				occupied_cell = cell
			elif expected_regenerated_cell.x < 0:
				expected_regenerated_cell = cell
			continue
		legacy_resources.append(row)
	legacy_v30["resources"] = legacy_resources
	var legacy_inventory: Dictionary = (legacy_v30.get("inventory", {}) as Dictionary).duplicate(true)
	for element in elements:
		legacy_inventory.erase(str(element.get("item_id", "")))
		legacy_inventory.erase(str(element.get("product_id", "")))
	legacy_v30["inventory"] = legacy_inventory
	var legacy_buildings: Array = (legacy_v30.get("buildings", []) as Array).duplicate(true)
	legacy_buildings.append({"x": occupied_cell.x, "y": occupied_cell.y, "kind": "storage_depot", "direction": 0, "cargo": "", "stored_items": {}, "ore_buffer": {}})
	legacy_v30["buildings"] = legacy_buildings
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v30 periodic element migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v30))
	legacy_file.close()
	game.call("_load_game")
	var migrated_resources: Dictionary = game.get("resources")
	var migrated_buildings: Dictionary = game.get("buildings")
	var migrated_inventory: Dictionary = game.get("inventory")
	if not _expect(occupied_cell.x >= 0 and expected_regenerated_cell.x >= 0 and migrated_buildings.has(occupied_cell) and not migrated_resources.has(occupied_cell) and migrated_resources.has(expected_regenerated_cell) and migrated_inventory.has(lithium_id) and int(migrated_inventory.get(lithium_id, -1)) == 0, "Loading v30 should add new deterministic deposits around saved buildings and initialize the full element inventory."):
		return false
	return true


func _verify_belt_crossing(game: Node) -> bool:
	var directions: Array = game.get("DIRECTIONS")
	var east := directions.find(Vector2i(1, 0))
	var west := directions.find(Vector2i(-1, 0))
	var north := directions.find(Vector2i(0, -1))
	var south := directions.find(Vector2i(0, 1))
	if not _expect(east >= 0 and west >= 0 and north >= 0 and south >= 0, "The belt crossing should use the established cardinal directions."):
		return false
	var player: Node2D = game.get_node("Player")
	var build_cell := Vector2i(17, 27)
	player.position = _cell_center(build_cell)
	game.set("current_layer", "surface")
	game.set("buildings", {})
	var resources: Dictionary = (game.get("resources") as Dictionary).duplicate(true)
	resources.erase(build_cell)
	game.set("resources", resources)
	var terrain: Dictionary = (game.get("terrain") as Dictionary).duplicate(true)
	terrain[build_cell] = 0
	game.set("terrain", terrain)
	var inventory: Dictionary = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 4
	inventory["circuit"] = 2
	game.set("inventory", inventory)
	var select_crossing_key := InputEventKey.new()
	select_crossing_key.pressed = true
	select_crossing_key.shift_pressed = true
	select_crossing_key.keycode = KEY_3
	game.call("_input", select_crossing_key)
	game.call("_place_building", build_cell)
	var buildings: Dictionary = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(str(buildings.get(build_cell, {}).get("kind", "")) == "belt_crossing" and int(inventory.get("iron_plate", -1)) == 2 and int(inventory.get("circuit", -1)) == 1 and str(game.call("_building_name", "belt_crossing")) == "Cruzamento de esteiras", "Shift+3 should place the crossing for two iron plates and one circuit."):
		return false
	game.call("_refresh_hud")
	var hud_label: Label = game.get("hud_label")
	if not _expect(hud_label != null and hud_label.text.contains("Shift+3 cruzamento"), "The surface HUD should explain the crossing shortcut."):
		return false

	var crossing_cell := Vector2i(25, 25)
	var flow_cases: Array = [
		{"input_offset": Vector2i(-1, 0), "output_offset": Vector2i(1, 0), "belt_direction": east, "flow_direction": east, "building_direction": north, "cargo_key": "cross_horizontal_cargo", "direction_key": "cross_horizontal_direction", "cargo": "copper_ore"},
		{"input_offset": Vector2i(1, 0), "output_offset": Vector2i(-1, 0), "belt_direction": west, "flow_direction": west, "building_direction": south, "cargo_key": "cross_horizontal_cargo", "direction_key": "cross_horizontal_direction", "cargo": "iron_plate"},
		{"input_offset": Vector2i(0, -1), "output_offset": Vector2i(0, 1), "belt_direction": south, "flow_direction": south, "building_direction": east, "cargo_key": "cross_vertical_cargo", "direction_key": "cross_vertical_direction", "cargo": "stone"},
		{"input_offset": Vector2i(0, 1), "output_offset": Vector2i(0, -1), "belt_direction": north, "flow_direction": north, "building_direction": west, "cargo_key": "cross_vertical_cargo", "direction_key": "cross_vertical_direction", "cargo": "circuit"},
	]
	for case_variant in flow_cases:
		var flow_case: Dictionary = case_variant
		var input_cell: Vector2i = crossing_cell + flow_case["input_offset"]
		var output_cell: Vector2i = crossing_cell + flow_case["output_offset"]
		var crossing: Dictionary = _test_factory_building("belt_crossing", int(flow_case["building_direction"]))
		var input_belt: Dictionary = _test_factory_building("belt", int(flow_case["belt_direction"]))
		input_belt["cargo"] = str(flow_case["cargo"])
		input_belt["timer"] = BELT_SECONDS
		var output_belt: Dictionary = _test_factory_building("belt", int(flow_case["flow_direction"]))
		game.set("buildings", {crossing_cell: crossing, input_cell: input_belt, output_cell: output_belt})
		game.call("_advance_factory", 0.01)
		buildings = game.get("buildings")
		if not _expect(str(buildings[crossing_cell].get(str(flow_case["cargo_key"]), "")) == str(flow_case["cargo"]) and int(buildings[crossing_cell].get(str(flow_case["direction_key"]), -1)) == int(flow_case["flow_direction"]) and str(buildings[input_cell].get("cargo", "")).is_empty(), "The crossing should accept a ready belt from either side and preserve its axis and direction."):
			return false
		game.call("_advance_factory", 0.01)
		buildings = game.get("buildings")
		if not _expect(str(buildings[crossing_cell].get(str(flow_case["cargo_key"]), "" )).is_empty() and str(buildings[output_cell].get("cargo", "")) == str(flow_case["cargo"]), "The crossing should deliver each channel straight to the opposite aligned belt."):
			return false

	var simultaneous_cell := Vector2i(35, 35)
	var simultaneous_crossing: Dictionary = _test_factory_building("belt_crossing", east)
	var horizontal_input_cell := simultaneous_cell + Vector2i(-1, 0)
	var horizontal_output_cell := simultaneous_cell + Vector2i(1, 0)
	var vertical_input_cell := simultaneous_cell + Vector2i(0, -1)
	var vertical_output_cell := simultaneous_cell + Vector2i(0, 1)
	var horizontal_input := _test_factory_building("belt", east)
	horizontal_input["cargo"] = "iron_ore"
	horizontal_input["timer"] = BELT_SECONDS
	var vertical_input := _test_factory_building("belt", south)
	vertical_input["cargo"] = "field_food"
	vertical_input["timer"] = BELT_SECONDS
	game.set("buildings", {
		simultaneous_cell: simultaneous_crossing,
		horizontal_input_cell: horizontal_input,
		horizontal_output_cell: _test_factory_building("belt", east),
		vertical_input_cell: vertical_input,
		vertical_output_cell: _test_factory_building("belt", south),
	})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[simultaneous_cell].get("cross_horizontal_cargo", "")) == "iron_ore" and str(buildings[simultaneous_cell].get("cross_vertical_cargo", "")) == "field_food", "The crossing should buffer horizontal and vertical cargo at the same time."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[horizontal_output_cell].get("cargo", "")) == "iron_ore" and str(buildings[vertical_output_cell].get("cargo", "")) == "field_food", "Both crossing channels should move independently on the same simulation step."):
		return false

	var blocked_cell := Vector2i(45, 35)
	var blocked_crossing: Dictionary = _test_factory_building("belt_crossing", east)
	blocked_crossing["cross_horizontal_cargo"] = "copper_plate"
	blocked_crossing["cross_horizontal_direction"] = east
	blocked_crossing["cross_vertical_cargo"] = "stone"
	blocked_crossing["cross_vertical_direction"] = south
	var free_vertical_output_cell := blocked_cell + Vector2i(0, 1)
	game.set("buildings", {blocked_cell: blocked_crossing, free_vertical_output_cell: _test_factory_building("belt", south)})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cross_horizontal_cargo", "")) == "copper_plate" and str(buildings[blocked_cell].get("cross_vertical_cargo", "")).is_empty() and str(buildings[free_vertical_output_cell].get("cargo", "")) == "stone", "A blocked horizontal output should retain its item while the vertical channel continues."):
		return false
	if not _expect(str(game.call("_factory_status")).contains("aguardando espaço na saída do eixo horizontal"), "Factory status should identify a blocked crossing output."):
		return false
	var blocked_horizontal_output_cell := blocked_cell + Vector2i(1, 0)
	var waiting_horizontal_input_cell := blocked_cell + Vector2i(-1, 0)
	var waiting_horizontal_input := _test_factory_building("belt", east)
	waiting_horizontal_input["cargo"] = "copper_ore"
	waiting_horizontal_input["timer"] = BELT_SECONDS
	var misaligned_horizontal_output := _test_factory_building("belt", west)
	game.set("buildings", {blocked_cell: blocked_crossing, blocked_horizontal_output_cell: misaligned_horizontal_output, waiting_horizontal_input_cell: waiting_horizontal_input})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cross_horizontal_cargo", "")) == "copper_plate" and str(buildings[waiting_horizontal_input_cell].get("cargo", "")) == "copper_ore", "A crossing should retain cargo when its output belt faces the wrong way."):
		return false
	var occupied_horizontal_output: Dictionary = buildings[blocked_horizontal_output_cell]
	occupied_horizontal_output["direction"] = east
	occupied_horizontal_output["cargo"] = "wood"
	buildings[blocked_horizontal_output_cell] = occupied_horizontal_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cross_horizontal_cargo", "")) == "copper_plate" and str(buildings[blocked_horizontal_output_cell].get("cargo", "")) == "wood", "A crossing should wait while its aligned output belt is occupied."):
		return false
	occupied_horizontal_output = buildings[blocked_horizontal_output_cell]
	occupied_horizontal_output["cargo"] = ""
	buildings[blocked_horizontal_output_cell] = occupied_horizontal_output
	game.set("buildings", buildings)
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cross_horizontal_cargo", "")).is_empty() and str(buildings[blocked_horizontal_output_cell].get("cargo", "")) == "copper_plate" and str(buildings[waiting_horizontal_input_cell].get("cargo", "")) == "copper_ore", "A released output should receive the buffered item without taking a second item on that same step."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[blocked_cell].get("cross_horizontal_cargo", "")) == "copper_ore" and str(buildings[waiting_horizontal_input_cell].get("cargo", "")).is_empty(), "The crossing should accept the waiting item on a later simulation step."):
		return false

	var input_check_cell := Vector2i(55, 35)
	var input_check_belt_cell := input_check_cell + Vector2i(-1, 0)
	var input_check_crossing: Dictionary = _test_factory_building("belt_crossing", east)
	var rejected_belt := _test_factory_building("belt", west)
	rejected_belt["cargo"] = "iron_plate"
	rejected_belt["timer"] = BELT_SECONDS
	game.set("buildings", {input_check_cell: input_check_crossing, input_check_belt_cell: rejected_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[input_check_cell].get("cross_horizontal_cargo", "")).is_empty() and str(buildings[input_check_belt_cell].get("cargo", "")) == "iron_plate", "A crossing should reject a misaligned input without consuming its item."):
		return false
	rejected_belt = _test_factory_building("fast_belt", east)
	rejected_belt["cargo"] = "iron_plate"
	rejected_belt["timer"] = 0.34
	game.set("buildings", {input_check_cell: input_check_crossing, input_check_belt_cell: rejected_belt})
	game.call("_advance_factory", 0.005)
	buildings = game.get("buildings")
	if not _expect(str(buildings[input_check_cell].get("cross_horizontal_cargo", "")).is_empty() and str(buildings[input_check_belt_cell].get("cargo", "")) == "iron_plate", "A crossing should wait for a fast belt's shorter travel interval before accepting its item."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[input_check_cell].get("cross_horizontal_cargo", "")) == "iron_plate" and str(buildings[input_check_belt_cell].get("cargo", "")).is_empty(), "A crossing should accept the fast-belt item once its travel interval is complete."):
		return false
	var unknown_belt := _test_factory_building("belt", east)
	unknown_belt["cargo"] = "unknown_item"
	unknown_belt["timer"] = BELT_SECONDS
	game.set("buildings", {input_check_cell: _test_factory_building("belt_crossing", east), input_check_belt_cell: unknown_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[input_check_cell].get("cross_horizontal_cargo", "")).is_empty() and str(buildings[input_check_belt_cell].get("cargo", "")) == "unknown_item", "A crossing should leave unknown cargo on its input belt."):
		return false

	var arbitration_cell := Vector2i(65, 35)
	var arbitration_crossing: Dictionary = _test_factory_building("belt_crossing", east)
	arbitration_crossing["cross_horizontal_next_input"] = 1
	var arbitration_west_cell := arbitration_cell + Vector2i(-1, 0)
	var arbitration_east_cell := arbitration_cell + Vector2i(1, 0)
	var arbitration_west := _test_factory_building("belt", east)
	arbitration_west["cargo"] = "copper_wire"
	arbitration_west["timer"] = BELT_SECONDS
	var arbitration_east := _test_factory_building("belt", west)
	arbitration_east["cargo"] = "circuit"
	arbitration_east["timer"] = BELT_SECONDS
	game.set("buildings", {arbitration_cell: arbitration_crossing, arbitration_west_cell: arbitration_west, arbitration_east_cell: arbitration_east})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[arbitration_cell].get("cross_horizontal_cargo", "")) == "circuit" and int(buildings[arbitration_cell].get("cross_horizontal_next_input", -1)) == 0 and str(buildings[arbitration_west_cell].get("cargo", "")) == "copper_wire" and str(buildings[arbitration_east_cell].get("cargo", "")).is_empty(), "Crossing input arbitration should honor its saved preference and alternate after a successful intake."):
		return false
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[arbitration_cell].get("cross_horizontal_cargo", "")) == "circuit" and str(buildings[arbitration_west_cell].get("cargo", "")) == "copper_wire", "A blocked crossing channel should not accept another item before its buffered cargo exits."):
		return false
	var vertical_arbitration_cell := Vector2i(70, 35)
	var vertical_arbitration_crossing: Dictionary = _test_factory_building("belt_crossing", east)
	vertical_arbitration_crossing["cross_vertical_next_input"] = 1
	var north_arbitration_cell := vertical_arbitration_cell + Vector2i(0, -1)
	var south_arbitration_cell := vertical_arbitration_cell + Vector2i(0, 1)
	var north_arbitration_belt := _test_factory_building("belt", south)
	north_arbitration_belt["cargo"] = "field_food"
	north_arbitration_belt["timer"] = BELT_SECONDS
	var south_arbitration_belt := _test_factory_building("belt", north)
	south_arbitration_belt["cargo"] = "iron_ore"
	south_arbitration_belt["timer"] = BELT_SECONDS
	game.set("buildings", {vertical_arbitration_cell: vertical_arbitration_crossing, north_arbitration_cell: north_arbitration_belt, south_arbitration_cell: south_arbitration_belt})
	game.call("_advance_factory", 0.01)
	buildings = game.get("buildings")
	if not _expect(str(buildings[vertical_arbitration_cell].get("cross_vertical_cargo", "")) == "iron_ore" and int(buildings[vertical_arbitration_cell].get("cross_vertical_next_input", -1)) == 0 and str(buildings[north_arbitration_cell].get("cargo", "")) == "field_food" and str(buildings[south_arbitration_cell].get("cargo", "")).is_empty(), "Vertical crossing arbitration should follow its own saved preference and alternate independently."):
		return false

	var save_crossing_cell := Vector2i(75, 30)
	var save_merger_cell := Vector2i(76, 30)
	var save_splitter_cell := Vector2i(77, 30)
	var save_crossing := _test_factory_building("belt_crossing", east)
	save_crossing["cross_horizontal_cargo"] = "iron_plate"
	save_crossing["cross_horizontal_direction"] = east
	save_crossing["cross_horizontal_next_input"] = 1
	save_crossing["cross_vertical_cargo"] = "stone"
	save_crossing["cross_vertical_direction"] = south
	save_crossing["cross_vertical_next_input"] = 1
	var save_merger := _test_factory_building("belt_merger", east)
	save_merger["cargo"] = "circuit"
	save_merger["merger_next_input"] = 1
	save_merger["merger_input_priority"] = 2
	var save_splitter := _test_factory_building("belt_splitter", east)
	save_splitter["splitter_filter_item"] = "iron_plate"
	game.set("buildings", {save_crossing_cell: save_crossing, save_merger_cell: save_merger, save_splitter_cell: save_splitter})
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the v26 crossing save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "The crossing should advance the save schema to version 26."):
		return false
	var saved_crossing_row: Dictionary = {}
	for saved_row_variant in saved_payload.get("buildings", []):
		if saved_row_variant is Dictionary and Vector2i(int(saved_row_variant.get("x", -1)), int(saved_row_variant.get("y", -1))) == save_crossing_cell:
			saved_crossing_row = saved_row_variant
	if not _expect(str(saved_crossing_row.get("cross_horizontal_cargo", "")) == "iron_plate" and int(saved_crossing_row.get("cross_horizontal_direction", -1)) == east and int(saved_crossing_row.get("cross_horizontal_next_input", -1)) == 1 and str(saved_crossing_row.get("cross_vertical_cargo", "")) == "stone" and int(saved_crossing_row.get("cross_vertical_direction", -1)) == south and int(saved_crossing_row.get("cross_vertical_next_input", -1)) == 1, "Save v26 should persist both crossing buffers, directions and arbitration preferences."):
		return false
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_crossing_cell].get("cross_horizontal_cargo", "")) == "iron_plate" and str(buildings[save_crossing_cell].get("cross_vertical_cargo", "")) == "stone" and int(buildings[save_crossing_cell].get("cross_horizontal_next_input", -1)) == 1 and int(buildings[save_crossing_cell].get("cross_vertical_next_input", -1)) == 1, "Loading v26 should restore both independent crossing channels."):
		return false
	var legacy_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 21
	for legacy_row_variant in legacy_payload.get("buildings", []):
		if not legacy_row_variant is Dictionary:
			continue
		if str(legacy_row_variant.get("kind", "")) == "belt_crossing":
			for field in ["cross_horizontal_cargo", "cross_horizontal_direction", "cross_horizontal_next_input", "cross_vertical_cargo", "cross_vertical_direction", "cross_vertical_next_input"]:
				legacy_row_variant.erase(field)
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not write the v21 crossing migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_payload))
	legacy_file.close()
	game.call("_load_game")
	buildings = game.get("buildings")
	if not _expect(str(buildings[save_crossing_cell].get("cross_horizontal_cargo", "" )).is_empty() and str(buildings[save_crossing_cell].get("cross_vertical_cargo", "")).is_empty() and int(buildings[save_crossing_cell].get("cross_horizontal_next_input", -1)) == 0 and int(buildings[save_crossing_cell].get("cross_vertical_next_input", -1)) == 0 and str(buildings[save_merger_cell].get("cargo", "")) == "circuit" and int(buildings[save_merger_cell].get("merger_input_priority", -1)) == 2 and str(buildings[save_splitter_cell].get("splitter_filter_item", "")) == "iron_plate", "Loading v21 should initialize crossing channels empty and preserve merger priority and splitter filters."):
		return false

	var removal_cell := Vector2i(85, 30)
	var removal_crossing := _test_factory_building("belt_crossing", east)
	removal_crossing["cross_horizontal_cargo"] = "copper_ore"
	removal_crossing["cross_horizontal_direction"] = east
	removal_crossing["cross_vertical_cargo"] = "stone"
	removal_crossing["cross_vertical_direction"] = south
	player.position = _cell_center(removal_cell)
	inventory = (game.get("inventory") as Dictionary).duplicate(true)
	inventory["iron_plate"] = 0
	inventory["circuit"] = 0
	inventory["copper_ore"] = 0
	inventory["stone"] = 0
	game.set("inventory", inventory)
	game.set("buildings", {removal_cell: removal_crossing})
	game.call("_remove_building", removal_cell)
	buildings = game.get("buildings")
	inventory = game.get("inventory")
	if not _expect(not buildings.has(removal_cell) and int(inventory.get("iron_plate", 0)) == 1 and int(inventory.get("circuit", 0)) == 0 and int(inventory.get("copper_ore", 0)) == 1 and int(inventory.get("stone", 0)) == 1, "Dismantling a crossing should return cargo from both channels and the normal half-cost refund."):
		return false
	return true


func _storage_count_for_test(stored_items: Dictionary) -> int:
	var total := 0
	for item in stored_items:
		total += int(stored_items[item])
	return total


func _test_factory_building(kind: String, direction: int = 0) -> Dictionary:
	return {
		"kind": kind,
		"direction": direction,
		"cargo": "",
		"wire_output": 0,
		"wire_output_kind": "",
		"input_buffer": {},
		"circuit_output": 0,
		"splitter_next_output": 0,
		"splitter_filter_item": "",
		"merger_next_input": 0,
		"merger_input_priority": 0,
		"storage_output_next_item": 0,
		"storage_output_filter": "",
		"cross_horizontal_cargo": "",
		"cross_horizontal_direction": 0,
		"cross_horizontal_next_input": 0,
		"cross_vertical_cargo": "",
		"cross_vertical_direction": 0,
		"cross_vertical_next_input": 0,
		"stored_items": {},
		"ore_buffer": {},
		"smelter_recipe_mode": "automatic",
		"timer": 0.0,
		"crop_state": "empty",
		"crop_timer": 0.0,
		"fluid_cargo": "",
		"fluid_timer": 0.0,
		"crude_oil": 0,
		"power_charge": 0,
		"power_timer": 0.0,
	}


func _first_crude_deposit_cell(game: Node) -> Vector2i:
	var resources: Dictionary = game.get("resources")
	for cell_variant in resources:
		var cell: Vector2i = cell_variant
		if str(resources[cell].get("kind", "")) == "crude_oil":
			return cell
	return Vector2i(-1, -1)


func _expect(condition: bool, message: String) -> bool:
	if not condition:
		push_error(message)
		quit(1)
		return false
	return true
