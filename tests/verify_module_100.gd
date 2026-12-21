extends "res://tests/verify_module_99.gd"


func _verify_core_69() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var debug_panel: Control = game.get("hud_panel")
	var hidden_by_default := debug_panel != null and not debug_panel.visible
	var f3 := InputEventKey.new()
	f3.pressed = true
	f3.keycode = KEY_F3
	game.call("_input", f3)
	var debug_text := str((game.get("hud_label") as Label).text)
	var release_version := str(ProjectSettings.get_setting("application/config/version", ""))
	var release_visible := release_version == "1.0" and debug_text.contains("Dados do desenvolvedor 1.0") and bool(debug_panel.visible)
	game.queue_free()
	return _expect(hidden_by_default and release_visible, "Update 1.0 should publish version metadata and show that exact release in the desktop-only F3 panel (hidden=%s version=%s visible=%s)." % [hidden_by_default, release_visible, debug_panel.visible if debug_panel != null else false])
