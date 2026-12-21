extends "res://tests/verify_module_83.gd"

const MobileBuildStripLayout = preload("res://scripts/game_ui_layout.gd")
const MobileBuildShortcutScroll = preload("res://scripts/game_build_scroll.gd")


func _verify_core_54() -> bool:
	var viewports := [Vector2(320.0, 568.0), Vector2(390.0, 844.0), Vector2(480.0, 320.0)]
	var failures: Array[String] = []
	for viewport_size in viewports:
		var layout: Dictionary = MobileBuildStripLayout.calculate(viewport_size, true)
		var buildbar: Rect2 = layout["buildbar"]
		var hotbar: Rect2 = layout["hotbar"]
		var actions: Rect2 = layout["actions"]
		var action_size: Vector2 = layout["action_button_size"]
		var fits: bool = buildbar.position.x >= 0.0 and buildbar.end.x <= viewport_size.x and buildbar.end.y <= viewport_size.y
		fits = fits and hotbar.position.y >= buildbar.end.y and hotbar.end.y <= viewport_size.y
		fits = fits and bool(layout["build_scrollable"]) and int(layout["build_columns"]) == 12 and buildbar.size.y >= 44.0
		fits = fits and actions.position.x >= 0.0 and actions.end.x <= viewport_size.x and actions.end.y <= viewport_size.y
		fits = fits and action_size.x >= 44.0 and action_size.y >= 44.0
		if not fits:
			failures.append("%s build=%s hotbar=%s actions=%s action_size=%s" % [viewport_size, buildbar, hotbar, actions, action_size])
	var strip: ScrollContainer = MobileBuildShortcutScroll.new()
	strip.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	strip.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	strip.scroll_deadzone = 10
	strip.position = Vector2(10.0, 112.0)
	strip.size = Vector2(300.0, 48.0)
	var grid := GridContainer.new()
	grid.columns = 12
	strip.add_child(grid)
	for index in range(12):
		var button := Button.new()
		button.custom_minimum_size = Vector2(72.0, 44.0)
		button.mouse_filter = Control.MOUSE_FILTER_PASS
		grid.add_child(button)
	var tap_state := {"tapped": false}
	(grid.get_child(0) as Button).pressed.connect(func(): tap_state["tapped"] = true)
	root.add_child(strip)
	await process_frame
	var tap_start := InputEventScreenTouch.new()
	tap_start.index = 0
	tap_start.position = Vector2(45.0, 135.0)
	tap_start.pressed = true
	root.get_viewport().push_input(tap_start, true)
	await process_frame
	var tap_end := InputEventScreenTouch.new()
	tap_end.index = 0
	tap_end.position = Vector2(45.0, 135.0)
	tap_end.pressed = false
	root.get_viewport().push_input(tap_end, true)
	await process_frame
	var touch_start := InputEventScreenTouch.new()
	touch_start.index = 0
	touch_start.position = Vector2(275.0, 135.0)
	touch_start.pressed = true
	root.get_viewport().push_input(touch_start, true)
	await process_frame
	var touch_drag := InputEventScreenDrag.new()
	touch_drag.index = 0
	touch_drag.position = Vector2(50.0, 135.0)
	touch_drag.relative = Vector2(-225.0, 0.0)
	root.get_viewport().push_input(touch_drag, true)
	await process_frame
	var touch_end := InputEventScreenTouch.new()
	touch_end.index = 0
	touch_end.position = Vector2(50.0, 135.0)
	touch_end.pressed = false
	root.get_viewport().push_input(touch_end, true)
	await process_frame
	var swipe_scrolls := strip.get_h_scroll_bar().max_value > 0.0 and strip.scroll_horizontal > 0
	strip.queue_free()
	var tap_works := bool(tap_state["tapped"])
	return _expect(failures.is_empty() and tap_works and swipe_scrolls, "Update 0.123 should keep the 12 labeled shortcuts in one touch strip, preserve tap actions and 44px targets, fit 320x568/390x844/480x320 and allow a finger swipe to reveal hidden shortcuts (%s, tapped=%s scrolled=%s)." % [str(failures), tap_works, swipe_scrolls])
