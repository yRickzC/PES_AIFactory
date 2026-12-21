extends "res://tests/verify_module_79.gd"

const TouchBuildLayout = preload("res://scripts/game_ui_layout.gd")
const TouchGameUI = preload("res://scripts/game_ui.gd")


func _verify_core_50() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var touch_ui: Node = TouchGameUI.new()
	root.add_child(touch_ui)
	touch_ui.call("setup", game, true)
	game.set("selected_building", "drill")
	game.set("status_message", "Mineradora selecionada; R gira e clique coloca.")
	touch_ui.call("refresh", game)
	var status_hint: Label = touch_ui.get("_status_hint")
	var selected_text := status_hint.text
	game.set("selected_building", "smelter")
	game.set("status_message", "Fundidora selecionada; R gira e clique coloca.")
	touch_ui.call("refresh", game)
	var changed_text := status_hint.text
	game.set("status_message", "Faltam materiais: 2 madeira, 3 pedra.")
	touch_ui.call("refresh", game)
	var missing_text := status_hint.text
	game.set("selected_building", "")
	game.set("status_message", "Mineradora selecionada; R gira e clique coloca.")
	touch_ui.call("refresh", game)
	var cancelled_text := status_hint.text
	var climate_text: String = TouchBuildLayout.touch_status_message("", "Toque para colher", "Frio extremo; máquina pausada.", "", "Mineradora · 3 madeira, 4 pedra\nToque no terreno para colocar")
	var selection_ok := selected_text.contains("Mineradora") and selected_text.contains("madeira") and selected_text.contains("pedra") and selected_text.contains("Toque no terreno para colocar")
	var change_ok := changed_text.contains("Fundidora") and not changed_text.contains("Mineradora")
	var priority_ok := missing_text.contains("Faltam materiais") and not missing_text.contains("Toque no terreno para colocar") and climate_text.contains("Frio extremo") and not climate_text.contains("Mineradora")
	var cancel_ok := cancelled_text == "Toque para colher"
	touch_ui.queue_free()
	game.queue_free()
	await process_frame
	return _expect(selection_ok and change_ok and priority_ok and cancel_ok, "Update 0.119 should show build name, full cost and placement hint on touch, update it when the selected building changes, preserve shortage and climate priority, and clear it on cancel (selected=%s changed=%s missing=%s climate=%s cancel=%s)." % [selected_text, changed_text, missing_text, climate_text, cancelled_text])
