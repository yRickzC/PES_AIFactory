extends RefCounted


static func scale_factor(viewport_size: Vector2, display_size: Vector2, _touch_enabled: bool) -> float:
	if display_size.x <= 0.0 or display_size.y <= 0.0:
		return 1.0
	var width_scale := viewport_size.x / display_size.x
	var height_scale := viewport_size.y / display_size.y
	return maxf(1.0, maxf(width_scale, height_scale))


static func display_area_size(fallback_size: Vector2) -> Vector2:
	if not OS.has_feature("web"):
		return fallback_size
	var browser_width := float(JavaScriptBridge.eval("window.innerWidth"))
	var browser_height := float(JavaScriptBridge.eval("window.innerHeight"))
	if browser_width <= 0.0 or browser_height <= 0.0:
		return fallback_size
	return Vector2(browser_width, browser_height)


static func responsive_layout(viewport_size: Vector2, display_size: Vector2, touch_enabled: bool, user_scale := 1.0, touch_button_scale := 1.0) -> Dictionary:
	var scale := scale_factor(viewport_size, display_size, touch_enabled) * clampf(user_scale, 0.9, 1.4)
	var layout := calculate(viewport_size / scale, touch_enabled, touch_button_scale)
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
		if key == "actions" and control is GridContainer:
			control.columns = int(layout.get("action_columns", 2))
			for child in control.get_children():
				if child is Button:
					child.custom_minimum_size = layout.get("action_button_size", Vector2(86.0, 38.0))
					child.add_theme_constant_override("icon_max_width", roundi(minf(child.custom_minimum_size.y * 0.65, 24.0)))


static func calculate(viewport_size: Vector2, touch_enabled: bool, touch_button_scale := 1.0) -> Dictionary:
	var width := maxf(1.0, viewport_size.x)
	var height := maxf(1.0, viewport_size.y)
	var margin := 10.0
	var gap := 6.0
	var nav_button_width := 48.0 if touch_enabled else 42.0
	var widget_height := 48.0 if touch_enabled else 42.0
	var narrow_portrait := touch_enabled and width < 360.0 and height > width
	var help := Rect2(Vector2(width - margin - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	var settings := Rect2(Vector2(help.position.x - gap - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	var events := Rect2(Vector2(settings.position.x - gap - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	var inventory := Rect2(Vector2(events.position.x - gap - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	if narrow_portrait:
		var right_column_x := width - margin - nav_button_width
		var left_column_x := right_column_x - gap - nav_button_width
		var second_row_y := margin + nav_button_width + gap
		inventory = Rect2(Vector2(left_column_x, margin), Vector2(nav_button_width, widget_height))
		events = Rect2(Vector2(right_column_x, margin), Vector2(nav_button_width, widget_height))
		settings = Rect2(Vector2(left_column_x, second_row_y), Vector2(nav_button_width, widget_height))
		help = Rect2(Vector2(right_column_x, second_row_y), Vector2(nav_button_width, widget_height))
	var status_width := minf(460.0, maxf(1.0, inventory.position.x - margin - gap))
	var status_height := 98.0 if narrow_portrait else 56.0 if touch_enabled and height <= 500.0 else 72.0 if touch_enabled else 116.0
	var status := Rect2(Vector2(margin, margin), Vector2(status_width, status_height))
	var buildbar_width := width - margin * 2.0 if touch_enabled else minf(720.0, width - margin * 2.0)
	var buildbar_x := margin if touch_enabled else (width - buildbar_width) * 0.5
	var buildbar_height := 44.0 if touch_enabled else 42.0
	var buildbar := Rect2(Vector2(buildbar_x, status.end.y + 4.0), Vector2(buildbar_width, buildbar_height))
	var hotbar_width := width - margin * 2.0 if touch_enabled else minf(470.0, width - margin * 2.0)
	var hotbar_x := margin if touch_enabled else (width - hotbar_width) * 0.5
	var hotbar_y := height - margin - 48.0 if not touch_enabled else height - margin - 250.0
	if touch_enabled and height <= 500.0: hotbar_y = buildbar.end.y + (0.0 if width >= 360.0 else 4.0)
	var hotbar := Rect2(Vector2(hotbar_x, hotbar_y), Vector2(hotbar_width, 48.0))
	var stick := Rect2()
	var actions := Rect2()
	var action_button_size := Vector2(86.0, 48.0)
	var action_columns := 2
	if touch_enabled:
		var stick_size := clampf(minf(width * 0.34, height * 0.30), 96.0, 128.0)
		stick = Rect2(Vector2(margin, height - margin - stick_size), Vector2(stick_size, stick_size))
		var button_scale := clampf(touch_button_scale, 0.8, 1.25)
		var compact_landscape := height <= 500.0 and width >= 360.0
		action_columns = 4 if compact_landscape else 2
		var action_rows := ceili(7.0 / action_columns)
		var standard_touch_height := height > 360.0 or compact_landscape
		var button_height := (48.0 if standard_touch_height else 28.0) * button_scale
		var action_gap := 6.0
		var action_height := action_rows * button_height + (action_rows - 1) * action_gap
		var available_width := maxf(1.0, width - margin * 2.0 - stick_size - 10.0)
		var action_width := available_width if compact_landscape else minf(178.0 * button_scale, available_width)
		var action_y := hotbar.end.y + (4.0 if compact_landscape else 10.0)
		if height > 500.0:
			var overflow := maxf(0.0, action_y + action_height - (height - margin))
			hotbar_y -= overflow
			hotbar.position.y = hotbar_y
			action_y -= overflow
		actions = Rect2(Vector2(width - margin - action_width, action_y), Vector2(action_width, action_height))
		action_button_size = Vector2((action_width - (action_columns - 1) * action_gap) / action_columns, button_height)
	var inventory_max_width := 380.0 if height <= 400.0 else 420.0 if touch_enabled else 780.0
	var panel_width := minf(inventory_max_width, width - margin * 2.0)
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
	var settings_max_width := 380.0 if height <= 400.0 else 420.0 if touch_enabled else 460.0
	var settings_width := minf(settings_max_width, width - margin * 2.0)
	var settings_height := minf(620.0, height - margin * 2.0)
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
		"action_button_size": action_button_size,
		"action_columns": action_columns,
		"inventory_panel": inventory_panel,
		"npc_panel": npc_panel,
		"market_panel": market_panel,
		"help_panel": help_panel,
		"events_panel": events_panel,
		"settings_panel": settings_panel,
	}


static func touch_status_text(message: String) -> String:
	var status := message.strip_edges()
	if status.begins_with("Colha madeira e pedra"):
		return "Toque em madeira ou pedra"
	if status.begins_with("+1 "):
		var details := status.find(" (")
		return status.substr(0, details) if details >= 0 else status
	if status.length() <= 26:
		return status
	var words: PackedStringArray = status.split(" ", false)
	var compact := ""
	for word in words:
		var candidate := word if compact.is_empty() else compact + " " + word
		if candidate.length() > 26:
			break
		compact = candidate
	return compact + "…" if not compact.is_empty() else status.left(25) + "…"


static func touch_status_message(message: String, fallback: String, climate_alert: String, rumor_objective: String) -> String:
	if not climate_alert.is_empty():
		var climate_text := climate_alert if climate_alert.begins_with("Frio ") or climate_alert.begins_with("Calor ") else touch_status_text(climate_alert)
		return climate_text + ("\n" + touch_status_text(rumor_objective) if not rumor_objective.is_empty() else "")
	if not message.is_empty():
		return touch_status_text(message)
	if not rumor_objective.is_empty():
		return touch_status_text(rumor_objective)
	return touch_status_text(fallback)
