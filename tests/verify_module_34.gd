extends "res://tests/verify_module_33.gd"

const GameUIScript = preload("res://scripts/game_ui.gd")


func _verify_core_05() -> bool:
	if not await _verify_update_057():
		return false
	return await super._verify_core_05()


func _verify_update_057() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	if not _expect(str(game.call("_factory_climate_alert_text")).is_empty(), "The normal HUD should have no climate alert while the factory is temperate and running."):
		game.queue_free()
		return false
	var spawn: Vector2i = game.get("spawn_cell")
	var hot_cell := spawn + Vector2i(4, 2)
	var cold_cell := spawn + Vector2i(4, 3)
	var hot_temperature: Dictionary = game.get("biome_temperature_by_cell")
	hot_temperature[hot_cell] = 0.95
	hot_temperature[cold_cell] = 0.15
	game.set("biome_temperature_by_cell", hot_temperature)
	var biomes: Dictionary = game.get("biomes")
	biomes[hot_cell] = "forest"
	biomes[cold_cell] = "frozen"
	game.set("biomes", biomes)
	var buildings: Dictionary = game.get("buildings")
	buildings[hot_cell] = {"kind": "belt", "direction": 0, "timer": 0.3, "cargo": "iron_ore"}
	buildings[cold_cell] = {"kind": "belt", "direction": 0, "timer": 0.2, "cargo": "copper_ore"}
	game.set("buildings", buildings)
	game.set("status_message", "Mensagem de interação preservada")
	game.set("scout_rumor_state", "accepted")
	var full_alert := str(game.call("_factory_climate_alert_text", false))
	var compact_alert := str(game.call("_factory_climate_alert_text", true))
	if not _expect(full_alert.contains("1 estrutura parada no frio") and full_alert.contains("1 estrutura parada no calor") and full_alert.contains("aquecedor") and full_alert.contains("resfriador") and compact_alert.contains("Frio 1") and compact_alert.contains("calor 1"), "The thermal alert should count cold and hot structures separately and name the correct equipment in both HUD sizes."):
		game.queue_free()
		return false
	game.call("_refresh_hud")
	var game_ui: Node = game.get("game_ui")
	var desktop_text := str(game_ui.get("_status_hint").text)
	if not _expect(desktop_text.contains("Clima:") and desktop_text.contains("Mensagem de interação") and desktop_text.contains("Pista:") and not bool(game.get("hud_panel").visible), "The normal desktop HUD should append the climate alert without hiding the interaction, scout objective or F3-only developer panel."):
		game.queue_free()
		return false
	var touch_ui: Node = GameUIScript.new()
	root.add_child(touch_ui)
	touch_ui.call("setup", game, true)
	touch_ui.call("refresh", game)
	var touch_text := str(touch_ui.get("_status_hint").text)
	if not _expect(touch_text.contains("Frio 1") and touch_text.contains("calor 1") and touch_text.contains("Pista:") and not touch_text.contains("Dados do desenvolvedor"), "The touch HUD should keep the compact alert and active scout clue visible without showing developer data."):
		touch_ui.queue_free()
		game.queue_free()
		return false
	var heater_cell := cold_cell + Vector2i(0, 1)
	var cooler_cell := hot_cell + Vector2i(0, 1)
	buildings = game.get("buildings")
	buildings[heater_cell] = {"kind": "heater"}
	buildings[cooler_cell] = {"kind": "cooler"}
	game.set("buildings", buildings)
	var power_states: Dictionary = game.get("power_consumer_states")
	power_states[heater_cell] = "powered"
	power_states[cooler_cell] = "powered"
	game.set("power_consumer_states", power_states)
	var recovered := str(game.call("_factory_climate_alert_text")).is_empty()
	game.call("_refresh_hud")
	touch_ui.call("refresh", game)
	var cleaned_text := str(game_ui.get("_status_hint").text)
	var touch_cleaned_text := str(touch_ui.get("_status_hint").text)
	recovered = recovered and not cleaned_text.contains("Clima:") and not touch_cleaned_text.contains("Frio 1") and not touch_cleaned_text.contains("calor 1")
	touch_ui.queue_free()
	game.queue_free()
	await process_frame
	return _expect(recovered, "The alert should disappear in desktop and touch HUDs as soon as both thermal devices resume the factory.")
