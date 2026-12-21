extends "res://tests/verify_module_92.gd"

const CompanionExpeditionWorld = preload("res://scripts/planetary_expedition_world.gd")
const ExpeditionCaveGenerator = preload("res://scripts/planetary_expedition_cavern.gd")
const CavernFauna = preload("res://scripts/planetary_cavern_fauna.gd")


func _verify_core_62() -> bool:
	var previous_save := _read_city_test_save()
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("world_seed", 73109)
	game.set("creature_catalog", [])
	game.set("selected_companion_id", "")
	game.set("planetary_expedition_active", true)
	game.set("planetary_expedition_return_reserved", true)
	game.set("current_layer", "expedition")
	game.set("planetary_expedition_layer", "surface")
	var inventory: Dictionary = game.get("inventory")
	inventory["bio_capsule"] = 2
	game.set("inventory", inventory)

	var moon_capture := _capture_from_test_body(game, "moon_orbit", "moon")
	var moon_companion_id := str(moon_capture.get("id", ""))
	var moon_companion_index := _test_companion_index(game, moon_companion_id)
	var first_capture_ok := _capture_is_valid(game, moon_capture, "moon_orbit")
	var starting_max_health := int(_test_companion(game, moon_companion_id).get("max_health", 0))
	var first_win := _win_test_expedition_battle(game, "moon_orbit", 1)
	var first_win_ok := first_win and _test_bond_xp(game, moon_companion_id) == 1
	var first_battle_after: Dictionary = game.get("creature_battle")
	var first_message_after := str(game.get("status_message"))
	game.call("_save_active_planetary_surface")

	var dry_capture := _capture_from_test_body(game, "dry_orbit", "arid")
	var dry_companion_id := str(dry_capture.get("id", ""))
	var both_captures_ok := _capture_is_valid(game, dry_capture, "dry_orbit") and dry_companion_id != moon_companion_id
	var cave_fauna_available := _cave_fauna_available(game)
	var later_wins_ok := true
	for victory_index in range(2, 5):
		later_wins_ok = _win_test_expedition_battle(game, "dry_orbit", victory_index) and later_wins_ok
	var evolved_companion := _test_companion(game, moon_companion_id)
	var progression_ok := later_wins_ok and int(evolved_companion.get("bond_xp", 0)) == 4 and bool(evolved_companion.get("ability_unlocked", false)) and int(evolved_companion.get("evolution_stage", 0)) == 1
	var evolved_health_ok := int(evolved_companion.get("max_health", 0)) == starting_max_health + 2 and int(evolved_companion.get("health", 0)) > 0
	game.call("_save_active_planetary_surface")

	var catalog_ui: Node = game.get("game_ui")
	catalog_ui.call("_open_companions")
	var catalog: Control = catalog_ui.get("_companion_catalog")
	var cards: GridContainer = catalog.get("_grid")
	var origins_visible := _catalog_card_shows_origin(cards, moon_companion_id, "moon_orbit", "Lua")
	origins_visible = origins_visible and _catalog_card_shows_origin(cards, dry_companion_id, "dry_orbit", "Árido")
	catalog_ui.call("close_modal")

	game.call("_save_game")
	game.set("creature_catalog", [])
	game.set("selected_companion_id", "")
	game.call("_load_game")
	var reloaded_moon := _test_companion(game, moon_companion_id)
	var reloaded_dry := _test_companion(game, dry_companion_id)
	var reload_ok := (game.get("creature_catalog") as Array).size() == 2
	reload_ok = reload_ok and str(reloaded_moon.get("origin_body_id", "")) == "moon_orbit" and str(reloaded_dry.get("origin_body_id", "")) == "dry_orbit"
	reload_ok = reload_ok and str(reloaded_moon.get("habitat_biome", "")) == str(moon_capture.get("biome", ""))
	reload_ok = reload_ok and int(reloaded_moon.get("bond_xp", 0)) == 4 and int(reloaded_moon.get("evolution_stage", 0)) == 1
	reload_ok = reload_ok and str(game.get("selected_companion_id")) == moon_companion_id
	_restore_city_test_save(previous_save)
	game.queue_free()
	var details := "first_capture=%s first_win=%s battle=%s msg=%s bond=%s second_capture=%s/%s cave_fauna=%s progression=%s health=%s origins=%s reload=%s index=%s" % [first_capture_ok, first_win_ok, first_battle_after, first_message_after, _test_bond_xp(game, moon_companion_id), dry_capture.get("id", ""), dry_capture.get("biome", ""), cave_fauna_available, progression_ok, evolved_health_ok, origins_visible, reload_ok, moon_companion_index]
	return _expect(first_capture_ok and first_win_ok and both_captures_ok and cave_fauna_available and progression_ok and evolved_health_ok and origins_visible and reload_ok and moon_companion_index == 0, "Update 0.131 should preserve expedition body/biome origin, display captured worlds, and retain companion bond, ability, evolution and selection through multi-body wins and save/load (%s)." % details)


func _capture_from_test_body(game: Node, body_id: String, body_class: String) -> Dictionary:
	game.set("planetary_expedition_body_id", body_id)
	game.set("planetary_expedition_layer", "surface")
	var report: Dictionary = game.call("_build_orbital_survey_report", body_id)
	var world := CompanionExpeditionWorld.new()
	var surface: Dictionary = world.generate(73109, body_id, body_class, report, 80)
	game.set("planetary_expedition_surface", surface)
	surface["creatures"] = game.call("_generate_expedition_fauna")
	game.set("planetary_expedition_surface", surface)
	var creatures: Dictionary = (surface.get("creatures", {}) as Dictionary).duplicate(true)
	var candidate_id := ""
	var candidate: Dictionary = {}
	for id_variant in creatures.keys():
		var row: Dictionary = creatures[id_variant]
		if str(row.get("template", "")) != "stalker":
			candidate_id = str(id_variant)
			candidate = row
			break
	if candidate_id.is_empty():
		return {}
	var player: Node2D = game.get_node("Player")
	candidate["state"] = "resting"
	candidate["position"] = player.global_position
	var expected_biome := str(candidate.get("habitat_biome", ""))
	var candidate_cell: Vector2i = game.call("_world_to_cell", player.global_position)
	creatures[candidate_id] = candidate
	surface["creatures"] = creatures
	game.set("planetary_expedition_surface", surface)
	game.set("biomes", {candidate_cell: "wrong_home_biome"})
	game.call("_capture_nearest_creature")
	var companion := _test_companion(game, candidate_id)
	return {"id": candidate_id, "biome": expected_biome, "companion": companion.duplicate(true)}


func _capture_is_valid(game: Node, capture: Dictionary, body_id: String) -> bool:
	var companion: Dictionary = _test_companion(game, str(capture.get("id", "")))
	return not companion.is_empty() and str(companion.get("origin_body_id", "")) == body_id and str(companion.get("habitat_biome", "")) == str(capture.get("biome", "")) and not str(capture.get("biome", "")).is_empty()


func _cave_fauna_available(game: Node) -> bool:
	var cavern: Dictionary = game.get("planetary_expedition_cavern")
	if cavern.is_empty():
		var generator = ExpeditionCaveGenerator.new()
		cavern = generator.generate(int(game.get("world_seed")), str(game.get("planetary_expedition_body_id")), game.get("planetary_expedition_surface"), 80)
		cavern = CavernFauna.ensure_population(cavern, int(game.get("world_seed")), str(game.get("planetary_expedition_body_id")), Callable(game, "_make_creature"))
		game.set("planetary_expedition_cavern", cavern)
	game.set("planetary_expedition_layer", "cavern")
	var available := bool(game.call("_expedition_can_use_fauna")) and not (cavern.get("creatures", {}) as Dictionary).is_empty()
	game.set("planetary_expedition_layer", "surface")
	return available


func _win_test_expedition_battle(game: Node, body_id: String, victory_index: int) -> bool:
	if str(game.get("planetary_expedition_body_id")) != body_id:
		return false
	var player: Node2D = game.get_node("Player")
	var surface: Dictionary = game.get("planetary_expedition_surface")
	var creatures: Dictionary = surface.get("creatures", {})
	var spawn: Vector2i = game.call("_world_to_cell", player.global_position)
	var predator: Dictionary = game.call("_make_creature", "stalker", 8800 + victory_index, spawn)
	var predator_id := "exp_%s_test_predator_%d" % [body_id, victory_index]
	predator["id"] = predator_id
	predator["position"] = player.global_position
	predator["target_position"] = player.global_position
	predator["health"] = 1
	predator["state"] = "roaming"
	creatures[predator_id] = predator
	surface["creatures"] = creatures
	game.set("planetary_expedition_surface", surface)
	game.call("_start_creature_battle")
	var battle: Dictionary = game.get("creature_battle")
	if not bool(battle.get("active", false)) or str(battle.get("wild_id", "")) != predator_id:
		print("Update 0.131 battle start mismatch body=%s expected=%s selected=%s status=%s surface_has=%s" % [body_id, predator_id, game.get("selected_companion_id"), game.get("status_message"), (game.get("planetary_expedition_surface") as Dictionary).get("creatures", {}).has(predator_id)])
		return false
	battle["companion_attack_timer"] = 0.0
	battle["wild_attack_timer"] = 10.0
	battle["wild_hp"] = 1
	battle["companion_position"] = player.global_position
	battle["wild_position"] = player.global_position + Vector2(16.0, 0.0)
	game.set("creature_battle", battle)
	game.call("_advance_wildlife", 0.1)
	var result := not bool((game.get("creature_battle") as Dictionary).get("active", false)) and int(_test_companion(game, str(game.get("selected_companion_id"))).get("bond_xp", 0)) >= victory_index
	if not result:
		print("Update 0.131 battle resolution body=%s battle=%s companion=%s status=%s" % [body_id, game.get("creature_battle"), _test_companion(game, str(game.get("selected_companion_id"))), game.get("status_message")])
	return result


func _catalog_card_shows_origin(cards: GridContainer, companion_id: String, body_id: String, body_label: String) -> bool:
	for card_variant in cards.get_children():
		var card := card_variant as Button
		if str(card.get_meta("creature_id", "")) != companion_id:
			continue
		if str(card.get_meta("origin_body_id", "")) != body_id:
			return false
		for child_variant in (card.get_child(0) as VBoxContainer).get_children():
			if child_variant is Label and str((child_variant as Label).text) == "✦ %s" % body_label:
				return true
	return false


func _test_companion(game: Node, companion_id: String) -> Dictionary:
	for row_variant in game.get("creature_catalog"):
		var row: Dictionary = row_variant
		if str(row.get("id", "")) == companion_id:
			return row
	return {}


func _test_companion_index(game: Node, companion_id: String) -> int:
	var catalog: Array = game.get("creature_catalog")
	for index in range(catalog.size()):
		if str((catalog[index] as Dictionary).get("id", "")) == companion_id:
			return index
	return -1


func _test_bond_xp(game: Node, companion_id: String) -> int:
	return int(_test_companion(game, companion_id).get("bond_xp", 0))
