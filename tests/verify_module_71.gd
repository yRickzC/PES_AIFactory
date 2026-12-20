extends "res://tests/verify_module_70.gd"

const SessionUI = preload("res://scripts/pvp_session_ui.gd")
const LayoutHelper = preload("res://scripts/game_ui_layout.gd")


func _verify_core_41() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var session: Node = game.get("pvp_session")
	var ui: CanvasLayer = session.get("_ui")
	var toggle: Button = ui.get("_toggle_button")
	var panel: PanelContainer = ui.get("_panel")
	var panel_scroll: ScrollContainer = ui.get("_panel_scroll")
	var toggle_ok := toggle.icon != null and toggle.icon.get_size() == Vector2(16.0, 16.0) and toggle.text.is_empty() and toggle.tooltip_text == "Sala PvP" and toggle.custom_minimum_size.x >= 40.0
	var layouts_ok := true
	var touch_targets_ok := true
	var touch_navigation_clear := true
	var touch_navigation_failures: Array[String] = []
	var compact_scroll_ok := true
	var samples := [
		{"viewport": Vector2(1280.0, 720.0), "display": Vector2(1280.0, 720.0), "touch": false},
		{"viewport": Vector2(1024.0, 1817.6), "display": Vector2(320.0, 568.0), "touch": true},
		{"viewport": Vector2(1248.0, 2700.8), "display": Vector2(390.0, 844.0), "touch": true},
		{"viewport": Vector2(1536.0, 1024.0), "display": Vector2(480.0, 320.0), "touch": true},
	]
	for sample_variant in samples:
		var sample: Dictionary = sample_variant
		for user_scale in [0.9, 1.4]:
			var display: Vector2 = sample["display"]
			var layout: Dictionary = SessionUI.responsive_layout(sample["viewport"], display, bool(sample["touch"]), float(user_scale), 500.0)
			var factor := float(layout["scale_factor"])
			var ui_scale := float(user_scale)
			var toggle_rect: Rect2 = layout["toggle_rect"]
			var panel_rect: Rect2 = layout["panel_rect"]
			var toggle_physical := Rect2(toggle_rect.position * ui_scale, toggle_rect.size * ui_scale)
			var panel_physical := Rect2(panel_rect.position * ui_scale, panel_rect.size * ui_scale)
			layouts_ok = layouts_ok and factor > 0.0 and toggle_physical.position.x >= 0.0 and toggle_physical.position.y >= 0.0 and toggle_physical.end.x <= display.x and toggle_physical.end.y <= display.y and panel_physical.position.x >= 0.0 and panel_physical.position.y >= 0.0 and panel_physical.end.x <= display.x and panel_physical.end.y <= display.y
			if bool(sample["touch"]):
				touch_targets_ok = touch_targets_ok and toggle_rect.size.x * ui_scale >= 40.0 and toggle_rect.size.y * ui_scale >= 42.0
				if display.y > display.x:
					var layout_size: Vector2 = sample["viewport"] / factor
					var hud_layout: Dictionary = LayoutHelper.calculate(layout_size, true, 1.0, LayoutHelper.touch_build_columns(display, true), false)
					for hud_key in ["help", "buildbar", "hotbar", "actions", "stick"]:
						if toggle_rect.intersects(hud_layout[hud_key]):
							touch_navigation_failures.append("display=%s scale=%.2f toggle=%s overlaps=%s %s" % [display, user_scale, toggle_rect, hud_key, hud_layout[hud_key]])
							touch_navigation_clear = false
				if display.y == 320.0:
					compact_scroll_ok = compact_scroll_ok and panel_rect.size.y < 524.0
	var game_ui: Node = game.get("game_ui")
	var settings_controller: RefCounted = game_ui.get("_settings_ui")
	var settings_panel: Control = settings_controller.call("panel")
	var scale_slider: HSlider = (settings_panel.get("_sliders") as Dictionary)["ui_scale"]
	var original_scale := float(settings_controller.call("ui_scale"))
	var base_factor := LayoutHelper.scale_factor(ui.get_viewport().get_visible_rect().size, Vector2(DisplayServer.window_get_size()), bool(game_ui.get("_touch_enabled")))
	scale_slider.value = 1.4
	settings_panel.call("_commit_slider", "ui_scale")
	await process_frame
	var expanded_scale_ok := is_equal_approx((ui.get("_root") as Control).scale.x, base_factor * 1.4)
	scale_slider.value = original_scale
	settings_panel.call("_commit_slider", "ui_scale")
	await process_frame
	var restored_scale_ok := is_equal_approx((ui.get("_root") as Control).scale.x, base_factor * original_scale)
	toggle.emit_signal("pressed")
	var button_opens_panel := panel.visible and panel_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO
	ui.call("set_panel_open", false)
	game.queue_free()
	await process_frame
	return _expect(toggle_ok and layouts_ok and touch_targets_ok and touch_navigation_clear and compact_scroll_ok and expanded_scale_ok and restored_scale_ok and button_opens_panel, "Update 0.106 should show an icon-only PvP entry, keep it clear of touch help/build controls, scale it with settings, retain touch-sized targets and fit or scroll the session panel (button=%s layouts=%s targets=%s touch_clear=%s conflicts=%s scroll=%s expand=%s restore=%s opens=%s)." % [toggle_ok, layouts_ok, touch_targets_ok, touch_navigation_clear, touch_navigation_failures, compact_scroll_ok, expanded_scale_ok, restored_scale_ok, button_opens_panel])
