extends "res://tests/verify_module_93.gd"

const MobileLayoutCheck = preload("res://scripts/game_ui_layout.gd")


func _verify_core_63() -> bool:
	var failures: Array[String] = []
	for size in [Vector2(320.0, 568.0), Vector2(390.0, 844.0)]:
		var layout: Dictionary = MobileLayoutCheck.calculate(size, true)
		var status: Rect2 = layout["status"]
		var inventory: Rect2 = layout["inventory"]
		var buildbar: Rect2 = layout["buildbar"]
		var actions: Rect2 = layout["actions"]
		var button_size: Vector2 = layout["action_button_size"]
		if status.size.x < size.x - 130.0 or status.end.x + 5.0 > inventory.position.x:
			failures.append("status/nav overlap at %s: %s %s" % [size, status, inventory])
		if buildbar.position.y < status.end.y or actions.end.x > size.x - 9.0 or button_size.x < 86.0:
			failures.append("touch bounds at %s: build=%s actions=%s buttons=%s" % [size, buildbar, actions, button_size])
	var detector_ok := MobileLayoutCheck.supports_touch(false, false, false) == false
	detector_ok = detector_ok and MobileLayoutCheck.supports_touch(true, false, false)
	detector_ok = detector_ok and MobileLayoutCheck.supports_touch(false, false, true)
	var desktop_zoom := Vector2(1.3, 1.3)
	var zoom_ok := MobileLayoutCheck.touch_camera_zoom(desktop_zoom, false) == desktop_zoom
	zoom_ok = zoom_ok and is_equal_approx(MobileLayoutCheck.touch_camera_zoom(desktop_zoom, true).x, desktop_zoom.x * 1.2)
	return _expect(failures.is_empty() and detector_ok and zoom_ok, "Update 0.133 should detect browser touch, keep portrait HUD/action targets inside 320x568 and 390x844, and bring the touch camera 20%% closer (%s)." % str(failures))
