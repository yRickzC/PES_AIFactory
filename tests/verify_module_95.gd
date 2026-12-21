extends "res://tests/verify_module_94.gd"


func _verify_core_64() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("world_seed", 91427)
	game.set("planetary_expedition_body_id", "moon_orbit")
	game.set("surveyed_body_ids", {"moon_orbit": true})
	game.call("_build_active_planetary_surface")
	var first_cavern: Dictionary = game.get("planetary_expedition_cavern")
	var first_creatures: Dictionary = (first_cavern.get("creatures", {}) as Dictionary).duplicate(true)
	game.call("_build_active_planetary_surface")
	var cavern: Dictionary = game.get("planetary_expedition_cavern")
	var creatures: Dictionary = cavern.get("creatures", {})
	var resources: Dictionary = cavern.get("resources", {})
	var terrain_ok := creatures.size() == 4
	var passive_count := 0
	var predator_count := 0
	var spawn: Vector2i = cavern.get("spawn", Vector2i.ZERO)
	var vault: Dictionary = cavern.get("vault", {})
	var vault_center: Vector2i = vault.get("center", Vector2i(-1000, -1000))
	for creature_variant in creatures.values():
		var creature: Dictionary = creature_variant
		var position: Vector2 = creature.get("position", Vector2.ZERO)
		var cell: Vector2i = game.call("_world_to_cell", position)
		terrain_ok = terrain_ok and bool(game.call("_expedition_wild_walkable", position, "cavern")) and not resources.has(cell) and str(creature.get("id", "")).begins_with("exp_moon_orbit_cavern_") and cell.distance_to(spawn) >= 8.0 and cell.distance_to(vault_center) > float(vault.get("radius", 0)) + 4.0
		if str(creature.get("template", "")) == "stalker":
			predator_count += 1
		else:
			passive_count += 1
	var ids: Array = creatures.keys()
	ids.sort()
	var first_ids: Array = first_creatures.keys()
	first_ids.sort()
	var deterministic := ids == first_ids
	for creature_id_variant in ids:
		var creature_id := str(creature_id_variant)
		deterministic = deterministic and creatures[creature_id].get("position", Vector2.ZERO) == first_creatures[creature_id].get("position", Vector2.ONE) and str(creatures[creature_id].get("species_id", "")) == str(first_creatures[creature_id].get("species_id", ""))
	game.set("planetary_expedition_active", true)
	game.set("planetary_expedition_return_reserved", true)
	game.set("current_layer", "expedition")
	game.set("planetary_expedition_layer", "cavern")
	var player: Node2D = game.get_node("Player")
	player.position = game.call("_cell_center", spawn)
	var passive_id := ""
	var predator_id := ""
	for creature_id_variant in ids:
		var creature_id := str(creature_id_variant)
		if str(creatures[creature_id].get("template", "")) == "stalker" and predator_id.is_empty():
			predator_id = creature_id
		elif passive_id.is_empty():
			passive_id = creature_id
	var passive: Dictionary = creatures[passive_id]
	passive["position"] = player.global_position
	passive["target_position"] = player.global_position
	passive["state"] = "resting"
	creatures[passive_id] = passive
	cavern["creatures"] = creatures
	game.set("planetary_expedition_cavern", cavern)
	var inventory: Dictionary = game.get("inventory")
	inventory["bio_capsule"] = 1
	game.set("inventory", inventory)
	var cave_available := bool(game.call("_expedition_can_use_fauna"))
	game.call("_capture_nearest_creature")
	var captured: Dictionary = _test_companion(game, passive_id)
	var capture_ok := not captured.is_empty() and str(captured.get("origin_body_id", "")) == "moon_orbit" and not (game.get("planetary_expedition_cavern").get("creatures", {}) as Dictionary).has(passive_id)
	capture_ok = capture_ok and int((game.get("inventory") as Dictionary).get("bio_capsule", -1)) == 0
	game.set("selected_companion_id", passive_id)
	cavern = game.get("planetary_expedition_cavern")
	creatures = cavern.get("creatures", {})
	var predator: Dictionary = creatures[predator_id]
	predator["position"] = player.global_position
	predator["target_position"] = player.global_position
	predator["state"] = "roaming"
	creatures[predator_id] = predator
	cavern["creatures"] = creatures
	game.set("planetary_expedition_cavern", cavern)
	game.call("_start_creature_battle")
	var battle: Dictionary = game.get("creature_battle")
	var battle_ok := bool(battle.get("active", false)) and str(battle.get("wild_id", "")) == predator_id
	var saved: Dictionary = game.call("_serialize_planetary_expedition")
	var saved_row: Dictionary = _expedition_world_row(saved, "moon_orbit")
	var saved_cave: Array = saved_row.get("cavern_creatures", [])
	var save_ok := bool(saved_row.get("cavern_fauna_initialized", false)) and saved_cave.size() == creatures.size()
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "moon_orbit")
	game.set("ship_modules", _expedition_test_modules(true))
	game.set("ship_fuel", 100)
	game.call("_deserialize_planetary_expedition", {"planetary_expedition": saved}, 63)
	cavern = game.get("planetary_expedition_cavern")
	var round_trip_ok := bool(game.get("planetary_expedition_active")) and str(game.get("planetary_expedition_layer")) == "cavern" and (cavern.get("creatures", {}) as Dictionary).size() == saved_cave.size()
	var legacy: Dictionary = saved.duplicate(true)
	for row_variant in legacy.get("worlds", []):
		if row_variant is Dictionary:
			(row_variant as Dictionary).erase("cavern_creatures")
			(row_variant as Dictionary).erase("cavern_fauna_initialized")
	game.call("_deserialize_planetary_expedition", {"planetary_expedition": legacy}, 62)
	var migration_count := (game.get("planetary_expedition_cavern").get("creatures", {}) as Dictionary).size()
	var migration_ok := bool(game.get("planetary_expedition_active")) and migration_count == 4
	game.queue_free()
	var details := "population=%d passive=%d predators=%d cave=%s capture=%s battle=%s save=%s roundtrip=%s migration=%d" % [first_creatures.size(), passive_count, predator_count, cave_available, capture_ok, battle_ok, save_ok, round_trip_ok, migration_count]
	return _expect(terrain_ok and deterministic and passive_count >= 1 and predator_count >= 1 and cave_available and capture_ok and battle_ok and save_ok and round_trip_ok and migration_ok, "Update 0.134 should seed deterministic cave fauna, support combat/capture and preserve it in save v63 while migrating v62 saves (%s)." % details)


func _expedition_world_row(payload: Dictionary, body_id: String) -> Dictionary:
	for row_variant in payload.get("worlds", []):
		if row_variant is Dictionary and str((row_variant as Dictionary).get("body_id", "")) == body_id:
			return row_variant
	return {}
