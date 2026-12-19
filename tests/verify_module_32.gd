extends "res://tests/verify_module_31.gd"


func _verify_core_05() -> bool:
	if not await _verify_update_055():
		return false
	return await super._verify_core_05()


func _verify_update_055() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	var scout_id := str(game.call("_scout_villager_id"))
	var villagers: Dictionary = game.get("villagers")
	if not _expect(not scout_id.is_empty() and villagers.has(scout_id), "Every generated village should contain its existing explorer NPC."):
		game.queue_free()
		return false
	var scout: Dictionary = villagers[scout_id]
	scout["request_state"] = "complete"
	scout["hostile"] = false
	villagers[scout_id] = scout
	game.set("villagers", villagers)
	game.get_node("Player").global_position = scout["position"]
	game.set("boss_defeated", false)
	game.set("scout_rumor_state", "available")
	game.set("inventory", {"credits": 0})
	game.call("_refresh_hud")
	var game_ui: Node = game.get("game_ui")
	if not _expect(str(game_ui.get("_status_hint").text).contains("ouvir o rumor"), "The normal HUD should tell the player that the scout has another lead after the material request."):
		game.queue_free()
		return false
	game.call("_interact_villager")
	var clue := str(game.call("_scout_rumor_objective_text"))
	if not _expect(str(game.get("scout_rumor_state")) == "accepted" and clue.contains("dungeon de") and clue.contains("tiles") and str(game.get("status_message")).contains("Derrote o guardião"), "The completed explorer contract should reveal a seed-matched dungeon rumor and a visible objective."):
		game.queue_free()
		return false
	game.call("_refresh_hud")
	if not _expect(str(game_ui.get("_status_hint").text).contains("Pista:"), "The accepted rumor should remain visible in the normal player HUD."):
		game.queue_free()
		return false
	var credits_before := int((game.get("inventory") as Dictionary).get("credits", 0))
	var reputation_before := int(game.get("village_reputation"))
	game.call("_interact_villager")
	if not _expect(int((game.get("inventory") as Dictionary).get("credits", 0)) == credits_before and int(game.get("village_reputation")) == reputation_before, "An active rumor should not reward the player before the guardian is defeated."):
		game.queue_free()
		return false
	game.set("boss_defeated", true)
	game.call("_interact_villager")
	var reward_credits := int((game.get("inventory") as Dictionary).get("credits", 0))
	var reward_reputation := int(game.get("village_reputation"))
	if not _expect(str(game.get("scout_rumor_state")) == "complete" and reward_credits == credits_before + 8 and reward_reputation == reputation_before + 5, "Returning after defeating the guardian should grant the rumor reward once."):
		game.queue_free()
		return false
	game.call("_interact_villager")
	if not _expect(int((game.get("inventory") as Dictionary).get("credits", 0)) == reward_credits and int(game.get("village_reputation")) == reward_reputation, "A completed rumor should not pay twice."):
		game.queue_free()
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "The scout rumor save should be readable."):
		game.queue_free()
		return false
	var payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and str(payload.get("scout_rumor_state", "")) == "complete", "The current save should persist the completed rumor state."):
		game.queue_free()
		return false
	game.set("scout_rumor_state", "available")
	game.call("_load_game")
	if not _expect(str(game.get("scout_rumor_state")) == "complete", "Loading the current save should restore the scout's completed rumor."):
		game.queue_free()
		return false
	var legacy: Dictionary = payload.duplicate(true)
	legacy["save_version"] = 42
	legacy.erase("scout_rumor_state")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(save_file != null, "Could not write a v42 rumor migration fixture."):
		game.queue_free()
		return false
	save_file.store_string(JSON.stringify(legacy))
	save_file.close()
	game.call("_load_game")
	var migrated := _expect(str(game.get("scout_rumor_state")) == "available", "Loading a v42 save should make the new rumor available without changing older village data.")
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	return migrated
