extends RefCounted


static func calculate(viewport_size: Vector2, touch_enabled: bool) -> Dictionary:
	var width := maxf(1.0, viewport_size.x)
	var height := maxf(1.0, viewport_size.y)
	var margin := 10.0
	var gap := 6.0
	var inventory_width := 116.0 if touch_enabled else 132.0
	var help_width := 46.0 if touch_enabled else 72.0
	var status_width := minf(460.0, maxf(92.0, width - margin * 2.0 - inventory_width - help_width - gap * 2.0))
	var status_height := 54.0
	var widget_height := 42.0
	var status := Rect2(Vector2(margin, margin), Vector2(status_width, status_height))
	var inventory := Rect2(Vector2(width - margin - help_width - gap - inventory_width, margin), Vector2(inventory_width, widget_height))
	var help := Rect2(Vector2(width - margin - help_width, margin), Vector2(help_width, widget_height))
	var hotbar_y := status.end.y + 4.0
	var hotbar_width := width - margin * 2.0 if touch_enabled else minf(470.0, width - margin * 2.0)
	var hotbar_x := margin if touch_enabled else (width - hotbar_width) * 0.5
	var hotbar := Rect2(Vector2(hotbar_x, hotbar_y), Vector2(hotbar_width, 44.0))
	var stick := Rect2()
	var actions := Rect2()
	if touch_enabled:
		var stick_size := clampf(minf(width * 0.34, height * 0.30), 96.0, 128.0)
		stick = Rect2(Vector2(margin, height - margin - stick_size), Vector2(stick_size, stick_size))
		var action_size := Vector2(154.0, 126.0)
		actions = Rect2(Vector2(width - margin - action_size.x, height - margin - action_size.y), action_size)
	else:
		hotbar.position.y = height - margin - hotbar.size.y
	var panel_width := minf(440.0, width - margin * 2.0)
	var panel_height := minf(540.0, height - margin * 2.0)
	var inventory_panel := Rect2(Vector2((width - panel_width) * 0.5, (height - panel_height) * 0.5), Vector2(panel_width, panel_height))
	var help_panel_width := minf(400.0, width - margin * 2.0)
	var help_panel_height := minf(232.0, height - margin * 2.0)
	var help_panel := Rect2(Vector2((width - help_panel_width) * 0.5, (height - help_panel_height) * 0.5), Vector2(help_panel_width, help_panel_height))
	return {
		"status": status,
		"inventory": inventory,
		"help": help,
		"hotbar": hotbar,
		"stick": stick,
		"actions": actions,
		"inventory_panel": inventory_panel,
		"help_panel": help_panel,
	}
