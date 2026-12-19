extends "res://tests/verify_module_52.gd"

func _verify_core_23() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("world_seed", 68247)
	game.set("planetary_expedition_body_id", "moon_orbit")
	var report: Dictionary = game.call("_build_orbital_survey_report", "moon_orbit")
	var generator = ExpeditionWorld.new()
	var first_surface: Dictionary = generator.generate(68247, "moon_orbit", "moon", report, 80)
	game.set("planetary_expedition_surface", first_surface)
	first_surface["creatures"] = game.call("_generate_expedition_fauna")
	game.set("planetary_expedition_surface", first_surface)
	var surface: Dictionary = game.get("planetary_expedition_surface")
	var initial_fauna: Dictionary = surface.get("creatures", {})
	var first_rows: Array = game.call("_serialize_expedition_fauna", initial_fauna)
	var initial_count := initial_fauna.size()
	var initial_ids: Dictionary = {}
	var all_spawns_walkable := true
	for creature_id in initial_fauna:
		initial_ids[str(creature_id)] = true
		var creature: Dictionary = initial_fauna[creature_id]
		if not bool(game.call("_expedition_wild_walkable", creature.get("position", Vector2.ZERO))):
			all_spawns_walkable = false
	game.set("planetary_expedition_body_id", "dry_orbit")
	var dry_report: Dictionary = game.call("_build_orbital_survey_report", "dry_orbit")
	var dry_surface: Dictionary = generator.generate(68247, "dry_orbit", "arid", dry_report, 80)
	game.set("planetary_expedition_surface", dry_surface)
	dry_surface["creatures"] = game.call("_generate_expedition_fauna")
	game.set("planetary_expedition_surface", dry_surface)
	var distinct_bodies := true
	for creature_id in (dry_surface["creatures"] as Dictionary):
		if initial_ids.has(str(creature_id)):
			distinct_bodies = false
	game.set("planetary_expedition_body_id", "moon_orbit")
	var repeated_surface: Dictionary = generator.generate(68247, "moon_orbit", "moon", report, 80)
	game.set("planetary_expedition_surface", repeated_surface)
	repeated_surface["creatures"] = game.call("_generate_expedition_fauna")
	game.set("planetary_expedition_surface", repeated_surface)
	var repeated_fauna: Dictionary = (game.get("planetary_expedition_surface") as Dictionary).get("creatures", {})
	var repeated_rows: Array = game.call("_serialize_expedition_fauna", repeated_fauna)
	var generation_stable := initial_count >= 3 and first_rows == repeated_rows

	var inventory: Dictionary = game.get("inventory")
	inventory["bio_capsule"] = 1
	game.set("inventory", inventory)
	game.set("planetary_expedition_active", true)
	game.set("planetary_expedition_return_reserved", true)
	game.set("current_layer", "expedition")
	game.call("_ensure_planetary_expedition_ui")
	var expedition_ui: Node = game.get("planetary_expedition_ui")
	expedition_ui.call("open", "moon_orbit")
	var home_fauna_count := (game.get("wild_creatures") as Dictionary).size()
	var candidate_id := ""
	for creature_id_variant in repeated_fauna:
		var creature: Dictionary = repeated_fauna[creature_id_variant]
		if str(creature.get("template", "")) != "stalker":
			candidate_id = str(creature_id_variant)
			creature["health"] = 1
			creature["state"] = "resting"
			creature["position"] = game.get_node("Player").position
			repeated_fauna[candidate_id] = creature
			break
	(game.get("planetary_expedition_surface") as Dictionary)["creatures"] = repeated_fauna
	(expedition_ui.get("_capture_button") as Button).emit_signal("pressed")
	var catalog: Array = game.get("creature_catalog")
	var captured: bool = catalog.size() == 1 and str(catalog[0].get("id", "")) == candidate_id and not ((game.get("planetary_expedition_surface") as Dictionary).get("creatures", {}) as Dictionary).has(candidate_id)
	var home_isolated := (game.get("wild_creatures") as Dictionary).size() == home_fauna_count

	var stalker_id := ""
	var active_fauna: Dictionary = (game.get("planetary_expedition_surface") as Dictionary).get("creatures", {})
	for creature_id_variant in active_fauna:
		var creature: Dictionary = active_fauna[creature_id_variant]
		if str(creature.get("template", "")) == "stalker":
			stalker_id = str(creature_id_variant)
			creature["position"] = game.get_node("Player").position
			active_fauna[stalker_id] = creature
			break
	(game.get("planetary_expedition_surface") as Dictionary)["creatures"] = active_fauna
	(expedition_ui.get("_battle_button") as Button).emit_signal("pressed")
	var battle_started := bool((game.get("creature_battle") as Dictionary).get("active", false)) and str((game.get("creature_battle") as Dictionary).get("wild_id", "")) == stalker_id
	game.call("_advance_wildlife", 1.0)
	var battle_advanced := float((game.get("creature_battle") as Dictionary).get("elapsed", 0.0)) >= 1.0

	var saved: Dictionary = game.call("_serialize_planetary_expedition")
	var saved_rows: Array = saved.get("worlds", [])
	var saved_fauna_count := -1
	for row_variant in saved_rows:
		if row_variant is Dictionary and str(row_variant.get("body_id", "")) == "moon_orbit":
			saved_fauna_count = (row_variant.get("creatures", []) as Array).size()
	var save_rows_complete: bool = saved_fauna_count == ((game.get("planetary_expedition_surface") as Dictionary).get("creatures", {}) as Dictionary).size()
	var expected_ids: Array = ((game.get("planetary_expedition_surface") as Dictionary).get("creatures", {}) as Dictionary).keys()
	expected_ids.sort()
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "moon_orbit")
	game.set("ship_modules", _expedition_test_modules(true))
	game.set("surveyed_body_ids", {"moon_orbit": true})
	game.set("ship_fuel", 100)
	game.call("_deserialize_planetary_expedition", {"save_version": 50, "planetary_expedition": saved}, 50)
	var restored_fauna: Dictionary = (game.get("planetary_expedition_surface") as Dictionary).get("creatures", {})
	var restored_ids: Array = restored_fauna.keys()
	restored_ids.sort()
	var fauna_reloaded: bool = bool(game.get("planetary_expedition_active")) and restored_ids == expected_ids
	game.queue_free()
	return _expect(generation_stable and initial_count >= 3 and all_spawns_walkable and distinct_bodies and captured and home_isolated and battle_started and battle_advanced and save_rows_complete and fauna_reloaded, "Update 0.82 should seed distinct walkable habitats deterministically, reuse combat and capture without mutating home fauna, and round-trip expedition fauna in save v50.")
