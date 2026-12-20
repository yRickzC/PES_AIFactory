extends "res://tests/verify_module_05.gd"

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
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION, "Villager employment should use the current save format."):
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
	game.call("_intimidate_nearest_villager")
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(bool(blacksmith.get("threatened", false)), "The coercion route should require explicit intimidation."):
		return false
	game.call("_toggle_villager_work_contract")
	if not _expect(not bool(((game.get("villagers") as Dictionary)[blacksmith_id]).get("coerced", false)) and str(game.get("status_message")).contains("posto livre"), "A threatened blacksmith should need a free compatible worksite before coercion."):
		return false
	var npc_panel: Control = load("res://scripts/npc_dialogue_panel.gd").new()
	npc_panel.call("setup", true)
	npc_panel.connect("action_requested", Callable(game, "_on_mobile_action"))
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	npc_panel.call("open", blacksmith, "", "", str(game.call("_villager_coercion_status", blacksmith_id)))
	var coerce_button: Button = npc_panel.get("_coerce_button")
	if not _expect(coerce_button.visible and coerce_button.disabled, "The mobile NPC window should show coercion while intimidation has no compatible worksite."):
		npc_panel.free()
		return false
	buildings = game.get("buildings")
	buildings[smelter_cell] = {"kind": "smelter", "direction": 0, "cargo": "", "ore_buffer": {}, "timer": 0.0}
	game.set("buildings", buildings)
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	npc_panel.call("open", blacksmith, "", "", str(game.call("_villager_coercion_status", blacksmith_id)))
	coerce_button = npc_panel.get("_coerce_button")
	if not _expect(not coerce_button.disabled, "The mobile NPC window should enable coercion after a compatible worksite is built."):
		npc_panel.free()
		return false
	coerce_button.emit_signal("pressed")
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(bool(blacksmith.get("coerced", false)) and blacksmith.get("job_building_cell", Vector2i(-1, -1)) == smelter_cell, "The NPC window should send a valid coercion action to the game."):
		npc_panel.free()
		return false
	game.call("_input", hire_event)
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(not bool(blacksmith.get("coerced", false)) and blacksmith.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1), "P should end an active coercive contract before the escape penalty."):
		npc_panel.free()
		return false
	npc_panel.call("open", blacksmith, "", "", str(game.call("_villager_coercion_status", blacksmith_id)))
	coerce_button = npc_panel.get("_coerce_button")
	coerce_button.emit_signal("pressed")
	npc_panel.free()
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(bool(blacksmith.get("coerced", false)) and int(blacksmith.get("coercion_strain", -1)) == 0 and int(blacksmith.get("relationship", 0)) <= -15, "A threatened blacksmith with a worksite should receive the coercive contract and relationship penalty."):
		return false
	game.set("world_day_count", 0)
	game.set("world_clock", 60.0)
	var coercion_worker_target: Vector2 = game.call("_smelter_worker_target", smelter_cell)
	blacksmith["position"] = coercion_worker_target
	blacksmith["target_position"] = coercion_worker_target
	blacksmith["routine_phase"] = "work"
	blacksmith["routine_state"] = "working"
	villagers = game.get("villagers")
	villagers[blacksmith_id] = blacksmith
	game.set("villagers", villagers)
	buildings = game.get("buildings")
	var coerced_smelter: Dictionary = buildings[smelter_cell]
	coerced_smelter["ore_buffer"] = {"iron_ore": 1}
	coerced_smelter["timer"] = 0.0
	buildings[smelter_cell] = coerced_smelter
	game.set("buildings", buildings)
	if not _expect(not (game.call("_active_smelter_worker", smelter_cell) as Dictionary).is_empty(), "A coerced blacksmith should operate the assigned smelter during the work shift."):
		return false
	game.set("world_clock", 240.0 - 0.2)
	game.call("_advance_village", 0.4)
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(int(blacksmith.get("coercion_strain", 0)) == 1 and bool(blacksmith.get("coerced", false)), "The first day should add one resistance point without escaping early."):
		return false
	game.call("_save_game")
	var coercion_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(coercion_file != null, "The coerced worker save should be readable."):
		return false
	var coercion_payload: Variant = JSON.parse_string(coercion_file.get_as_text())
	coercion_file.close()
	var coercion_row: Dictionary = {}
	for row_variant in coercion_payload.get("villagers", []):
		if row_variant is Dictionary and str(row_variant.get("id", "")) == blacksmith_id:
			coercion_row = row_variant
			break
	if not _expect(int(coercion_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and bool(coercion_row.get("coerced", false)) and int(coercion_row.get("coercion_strain", -1)) == 1 and not bool(coercion_row.get("coercion_escaped", true)), "Save v54 should persist the active contract and its first resistance day."):
		return false
	var legacy_v53: Dictionary = (coercion_payload as Dictionary).duplicate(true)
	legacy_v53["save_version"] = 53
	for row_variant in legacy_v53.get("villagers", []):
		if row_variant is Dictionary:
			for field in ["coerced", "coercion_strain", "coercion_escaped"]:
				row_variant.erase(field)
	var legacy_v53_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_v53_file != null, "Could not write the v53 coercion migration fixture."):
		return false
	legacy_v53_file.store_string(JSON.stringify(legacy_v53))
	legacy_v53_file.close()
	game.call("_load_game")
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(not bool(blacksmith.get("coerced", true)) and int(blacksmith.get("coercion_strain", -1)) == 0 and not bool(blacksmith.get("coercion_escaped", true)) and blacksmith.get("job_building_cell", Vector2i(-1, -1)) == smelter_cell, "A v53 save should default coercion fields to neutral and preserve the old job assignment."):
		return false
	var restored_coercion_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(restored_coercion_file != null, "Could not restore the v54 coercion save fixture."):
		return false
	restored_coercion_file.store_string(JSON.stringify(coercion_payload))
	restored_coercion_file.close()
	game.call("_load_game")
	var reputation_before_escape := int(game.get("village_reputation"))
	var integrity_before_escape := int(game.get("city_integrity"))
	game.set("world_clock", 240.0 - 0.2)
	game.call("_advance_village", 0.4)
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(not bool(blacksmith.get("coerced", true)) and bool(blacksmith.get("coercion_escaped", false)) and int(blacksmith.get("coercion_strain", 0)) == 2 and blacksmith.get("job_building_cell", Vector2i(-1, -1)) == Vector2i(-1, -1) and str(game.get("status_message")).contains("sabotou a vila") and int(game.get("village_reputation")) == reputation_before_escape - 10 and int(game.get("city_integrity")) == maxi(0, integrity_before_escape - 12), "The second resistance day should end work, trigger the visible city penalty and prevent re-coercion."):
		return false
	game.call("_save_game")
	game.call("_load_game")
	blacksmith = (game.get("villagers") as Dictionary)[blacksmith_id]
	if not _expect(not bool(blacksmith.get("coerced", true)) and bool(blacksmith.get("coercion_escaped", false)) and int(blacksmith.get("coercion_strain", 0)) == 2 and str(blacksmith.get("routine_state", "")) == "fleeing", "Save v54 should preserve the escaped resident and their fleeing routine."):
		return false
	return true
