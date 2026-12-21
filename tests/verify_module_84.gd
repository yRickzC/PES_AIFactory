extends "res://tests/verify_module_83.gd"

const MobileBuildStripLayout = preload("res://scripts/game_ui_layout.gd")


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
	return _expect(failures.is_empty(), "Update 0.123 should keep the 12 labeled build shortcuts in one scrollable touch strip, preserve 44px action targets and fit all controls in 320x568, 390x844 and 480x320 (%s)." % str(failures))
