extends RefCounted


static func scale_factor(viewport_size: Vector2, display_size: Vector2, touch_enabled: bool) -> float:
	if not touch_enabled or display_size.x <= 0.0:
		return 1.0
	return maxf(1.0, viewport_size.x / display_size.x)


static func responsive_layout(viewport_size: Vector2, display_size: Vector2, touch_enabled: bool, user_scale := 1.0) -> Dictionary:
	var scale := scale_factor(viewport_size, display_size, touch_enabled) * clampf(user_scale, 0.9, 1.4)
	var layout := calculate(viewport_size / scale, touch_enabled)
	layout["scale_factor"] = scale
	return layout


static func apply_rects(controls: Dictionary, layout: Dictionary) -> void:
	for key in controls:
		if not layout.has(key):
			continue
		var control: Control = controls[key]
		var rect: Rect2 = layout[key]
		control.position = rect.position
		control.size = rect.size


static func calculate(viewport_size: Vector2, touch_enabled: bool) -> Dictionary:
	var width := maxf(1.0, viewport_size.x)
	var height := maxf(1.0, viewport_size.y)
	var margin := 10.0
	var gap := 4.0 if touch_enabled else 6.0
	var nav_button_width := 40.0 if touch_enabled else 42.0
	var widget_height := 42.0
	var help := Rect2(Vector2(width - margin - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	var settings := Rect2(Vector2(help.position.x - gap - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	var events := Rect2(Vector2(settings.position.x - gap - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	var inventory := Rect2(Vector2(events.position.x - gap - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	var status_width := minf(460.0, maxf(1.0, inventory.position.x - margin - gap))
	var status_height := 56.0 if touch_enabled and height <= 500.0 else 116.0
	var status := Rect2(Vector2(margin, margin), Vector2(status_width, status_height))
	var buildbar_width := width - margin * 2.0 if touch_enabled else minf(720.0, width - margin * 2.0)
	var buildbar_x := margin if touch_enabled else (width - buildbar_width) * 0.5
	var buildbar := Rect2(Vector2(buildbar_x, status.end.y + 4.0), Vector2(buildbar_width, 42.0))
	var hotbar_width := width - margin * 2.0 if touch_enabled else minf(470.0, width - margin * 2.0)
	var hotbar_x := margin if touch_enabled else (width - hotbar_width) * 0.5
	var hotbar_y := height - margin - 48.0 if not touch_enabled else height - margin - 250.0
	if touch_enabled and height <= 500.0: hotbar_y = buildbar.end.y + 4.0
	var hotbar := Rect2(Vector2(hotbar_x, hotbar_y), Vector2(hotbar_width, 48.0))
	var stick := Rect2()
	var actions := Rect2()
	if touch_enabled:
		var stick_size := clampf(minf(width * 0.34, height * 0.30), 96.0, 128.0)
		stick = Rect2(Vector2(margin, height - margin - stick_size), Vector2(stick_size, stick_size))
		var action_size := Vector2(184.0, 132.0)
		var action_y := height - margin - action_size.y
		if height > 500.0:
			action_size.y = 174.0
			action_y = hotbar_y + 58.0
		actions = Rect2(Vector2(width - margin - action_size.x, action_y), action_size)
	var panel_width := minf(780.0, width - margin * 2.0) if not touch_enabled else minf(420.0, width - margin * 2.0)
	var panel_height := minf(660.0, height - margin * 2.0)
	var inventory_panel := Rect2(Vector2((width - panel_width) * 0.5, (height - panel_height) * 0.5), Vector2(panel_width, panel_height))
	var npc_width := minf(520.0, width - margin * 2.0)
	var npc_height := minf(340.0, height - margin * 2.0)
	var npc_panel := Rect2(Vector2((width - npc_width) * 0.5, (height - npc_height) * 0.5), Vector2(npc_width, npc_height))
	var market_width := minf(520.0, width - margin * 2.0)
	var market_height := minf(560.0, height - margin * 2.0)
	var market_panel := Rect2(Vector2((width - market_width) * 0.5, (height - market_height) * 0.5), Vector2(market_width, market_height))
	var help_panel_width := minf(400.0, width - margin * 2.0)
	var help_panel_height := minf(232.0, height - margin * 2.0)
	var help_panel := Rect2(Vector2((width - help_panel_width) * 0.5, (height - help_panel_height) * 0.5), Vector2(help_panel_width, help_panel_height))
	var events_width_panel := minf(640.0, width - margin * 2.0) if not touch_enabled else minf(420.0, width - margin * 2.0)
	var events_height_panel := minf(560.0, height - margin * 2.0)
	var events_panel := Rect2(Vector2((width - events_width_panel) * 0.5, (height - events_height_panel) * 0.5), Vector2(events_width_panel, events_height_panel))
	var settings_width := minf(460.0, width - margin * 2.0) if not touch_enabled else minf(420.0, width - margin * 2.0)
	var settings_height := minf(560.0, height - margin * 2.0)
	var settings_panel := Rect2(Vector2((width - settings_width) * 0.5, (height - settings_height) * 0.5), Vector2(settings_width, settings_height))
	return {
		"status": status,
		"inventory": inventory,
		"help": help,
		"events": events,
		"settings": settings,
		"buildbar": buildbar,
		"hotbar": hotbar,
		"stick": stick,
		"actions": actions,
		"inventory_panel": inventory_panel,
		"npc_panel": npc_panel,
		"market_panel": market_panel,
		"help_panel": help_panel,
		"events_panel": events_panel,
		"settings_panel": settings_panel,
	}
