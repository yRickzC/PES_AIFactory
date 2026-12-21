extends RefCounted


static func scale_factor(viewport_size: Vector2, display_size: Vector2, _touch_enabled: bool) -> float:
	if display_size.x <= 0.0 or display_size.y <= 0.0:
		return 1.0
	var width_scale := viewport_size.x / display_size.x
	var height_scale := viewport_size.y / display_size.y
	return maxf(1.0, maxf(width_scale, height_scale))


static func supports_touch(mobile_feature: bool, display_touch: bool, browser_touch: bool) -> bool:
	return mobile_feature or display_touch or browser_touch


static func touch_available() -> bool:
	var browser_touch := false
	if OS.has_feature("web"):
		browser_touch = bool(JavaScriptBridge.eval("navigator.maxTouchPoints > 0 || window.matchMedia('(pointer: coarse)').matches"))
	return supports_touch(OS.has_feature("mobile"), DisplayServer.is_touchscreen_available(), browser_touch)


static func touch_camera_zoom(zoom: Vector2, touch_enabled: bool) -> Vector2:
	return zoom * 1.2 if touch_enabled else zoom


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
	var layout := calculate(viewport_size / scale, touch_enabled, touch_button_scale, touch_build_columns(display_size, touch_enabled), display_size.x > display_size.y)
	layout["scale_factor"] = scale
	return layout


static func touch_build_columns(_display_size: Vector2, _touch_enabled: bool) -> int:
	return 12


static func create_build_container(touch_enabled: bool) -> Container:
	if touch_enabled:
		var grid := GridContainer.new()
		grid.columns = 12
		grid.add_theme_constant_override("h_separation", 3)
		grid.add_theme_constant_override("v_separation", 3)
		return grid
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	return row


static func apply_rects(controls: Dictionary, layout: Dictionary) -> void:
	for key in controls:
		if not layout.has(key):
			continue
		var control: Control = controls[key]
		var rect: Rect2 = layout[key]
		control.position = rect.position
		control.size = rect.size
		if key == "buildbar" and control is ScrollContainer and control.get_child_count() > 0:
			var grid: Node = control.get_child(0)
			if grid is GridContainer:
				grid.columns = int(layout.get("build_columns", 4))
				for button in grid.get_children():
					if button is Button:
						var button_height := float(layout.get("build_button_height", 48.0))
						var scrollable_touch := bool(layout.get("build_scrollable", false))
						if scrollable_touch:
							button.custom_minimum_size = Vector2(72.0, button_height)
							button.add_theme_font_size_override("font_size", 12)
							button.add_theme_constant_override("icon_max_width", 18)
							button.text = str(button.get_meta("short_label", button.text))
						else:
							var separator := 3.0
							var cell_width := (rect.size.x - separator * float(grid.columns - 1)) / float(grid.columns)
							button.custom_minimum_size = Vector2(cell_width, button_height)
							button.add_theme_font_size_override("font_size", 10 if cell_width < 78.0 else 12)
							button.add_theme_constant_override("icon_max_width", roundi(minf(18.0, cell_width * 0.3)))
							button.text = str(button.get_meta("short_label", button.text)) if cell_width >= 78.0 else ""
						for state in ["normal", "hover", "pressed"]:
							var style := button.get_theme_stylebox(state) as StyleBoxFlat
							if style != null:
								style.set_content_margin_all(2.0)
		if key == "actions" and control is GridContainer:
			control.columns = int(layout.get("action_columns", 2))
			for child in control.get_children():
				if child is Button:
					child.custom_minimum_size = layout.get("action_button_size", Vector2(86.0, 38.0))
					child.add_theme_constant_override("icon_max_width", roundi(minf(child.custom_minimum_size.y * 0.65, 24.0)))


static func calculate(viewport_size: Vector2, touch_enabled: bool, touch_button_scale := 1.0, build_columns_override := 0, landscape_override := false) -> Dictionary:
	var width := maxf(1.0, viewport_size.x)
	var height := maxf(1.0, viewport_size.y)
	var margin := 10.0
	var gap := 6.0
	var nav_button_width := 48.0 if touch_enabled else 42.0
	var widget_height := 48.0 if touch_enabled else 42.0
	var narrow_portrait := touch_enabled and width < 440.0 and height > width
	var help := Rect2(Vector2(width - margin - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	var settings := Rect2(Vector2(help.position.x - gap - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	var events := Rect2(Vector2(settings.position.x - gap - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	var inventory := Rect2(Vector2(events.position.x - gap - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	var companions := Rect2(Vector2(inventory.position.x - gap - nav_button_width, margin), Vector2(nav_button_width, widget_height))
	if narrow_portrait:
		var right_column_x := width - margin - nav_button_width
		var left_column_x := right_column_x - gap - nav_button_width
		var second_row_y := margin + nav_button_width + gap
		inventory = Rect2(Vector2(left_column_x, margin), Vector2(nav_button_width, widget_height))
		events = Rect2(Vector2(right_column_x, margin), Vector2(nav_button_width, widget_height))
		companions = Rect2(Vector2(right_column_x, second_row_y + nav_button_width + gap), Vector2(nav_button_width, widget_height))
		settings = Rect2(Vector2(left_column_x, second_row_y), Vector2(nav_button_width, widget_height))
		help = Rect2(Vector2(right_column_x, second_row_y), Vector2(nav_button_width, widget_height))
	var status_edge := inventory.position.x if narrow_portrait else companions.position.x
	var status_width := minf(460.0, maxf(1.0, status_edge - margin - gap))
	var status_height := 98.0 if narrow_portrait else 56.0 if touch_enabled and height <= 500.0 else 72.0 if touch_enabled else 116.0
	var status := Rect2(Vector2(margin, margin), Vector2(status_width, status_height))
	var touch_landscape := touch_enabled and (landscape_override if build_columns_override > 0 else width > height)
	var build_columns := build_columns_override if build_columns_override > 0 else touch_build_columns(Vector2(width, height), touch_enabled)
	var build_rows := 1 if touch_enabled else ceili(12.0 / float(build_columns))
	var compact_landscape := touch_landscape and height <= 360.0
	var build_button_height := 44.0 if compact_landscape else 48.0 if touch_enabled else 60.0
	var buildbar_height := build_rows * build_button_height + (build_rows - 1) * (3.0 if touch_enabled else 0.0)
	var buildbar_width := width - margin * 2.0 if touch_enabled else minf(1000.0, width - margin * 2.0)
	var buildbar_x := margin if touch_enabled else (width - buildbar_width) * 0.5
	var buildbar_top := companions.end.y + 4.0 if narrow_portrait else status.end.y + 4.0
	var buildbar := Rect2(Vector2(buildbar_x, buildbar_top), Vector2(buildbar_width, buildbar_height))
	var hotbar_width := width - margin * 2.0 if touch_enabled else minf(470.0, width - margin * 2.0)
	var hotbar_x := margin if touch_enabled else (width - hotbar_width) * 0.5
	var hotbar_y := height - margin - 48.0 if not touch_enabled else height - margin - 250.0
	if touch_landscape: hotbar_y = buildbar.end.y
	var hotbar_height := 40.0 if compact_landscape else 48.0
	var hotbar := Rect2(Vector2(hotbar_x, hotbar_y), Vector2(hotbar_width, hotbar_height))
	var stick := Rect2()
	var actions := Rect2()
	var action_button_size := Vector2(86.0, 48.0)
	var action_columns := 2
	if touch_enabled:
		var stick_size := clampf(minf(width * 0.34, height * 0.30), 96.0, 128.0)
		stick = Rect2(Vector2(margin, height - margin - stick_size), Vector2(stick_size, stick_size))
		var button_scale := clampf(touch_button_scale, 0.8, 1.25)
		action_columns = 4 if compact_landscape else 2
		var action_rows := ceili(8.0 / action_columns)
		var standard_touch_height := height > 360.0 or compact_landscape
		var button_height := minf(48.0 * button_scale, 55.0) if compact_landscape else (48.0 if standard_touch_height else 28.0) * button_scale
		var action_gap := 4.0 if compact_landscape else 6.0
		var action_height := action_rows * button_height + (action_rows - 1) * action_gap
		var available_width := maxf(1.0, width - margin * 2.0 - stick_size - 10.0)
		var action_width := available_width if compact_landscape else minf(178.0 * button_scale, available_width)
		var action_y := hotbar.end.y + (4.0 if compact_landscape else 10.0)
		if not touch_landscape:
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
	var help_panel_height := minf(300.0 if touch_enabled and height <= 400.0 else 310.0 if touch_enabled else 330.0, height - margin * 2.0)
	var help_panel := Rect2(Vector2((width - help_panel_width) * 0.5, (height - help_panel_height) * 0.5), Vector2(help_panel_width, help_panel_height))
	var events_width_panel := minf(640.0, width - margin * 2.0) if not touch_enabled else minf(420.0, width - margin * 2.0)
	var events_height_panel := minf(560.0, height - margin * 2.0)
	var events_panel := Rect2(Vector2((width - events_width_panel) * 0.5, (height - events_height_panel) * 0.5), Vector2(events_width_panel, events_height_panel))
	var settings_max_width := 380.0 if height <= 400.0 else 420.0 if touch_enabled else 460.0
	var settings_width := minf(settings_max_width, width - margin * 2.0)
	var settings_height := minf(620.0, height - margin * 2.0)
	var settings_panel := Rect2(Vector2((width - settings_width) * 0.5, (height - settings_height) * 0.5), Vector2(settings_width, settings_height))
	var companion_max_width := 460.0 if touch_enabled else 780.0
	var companion_width := minf(companion_max_width, width - margin * 2.0)
	var companion_height := minf(620.0, height - margin * 2.0)
	var companion_panel := Rect2(Vector2((width - companion_width) * 0.5, (height - companion_height) * 0.5), Vector2(companion_width, companion_height))
	return {
		"status": status,
		"inventory": inventory,
		"help": help,
		"events": events,
		"companions": companions,
		"settings": settings,
		"buildbar": buildbar,
		"build_columns": build_columns,
		"build_scrollable": touch_enabled,
		"build_button_height": build_button_height,
		"touch_landscape": touch_landscape,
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
		"companions_panel": companion_panel,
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


static func context_hint(game: Node, touch_enabled: bool) -> String:
	if not str(game.get("selected_building")).is_empty():
		return "Toque p/ construir" if touch_enabled else "Clique no terreno para construir"
	if str(game.get("current_layer")) == "cave":
		return "Ações à direita" if touch_enabled else "Atacar, esquivar ou usar habilidade"
	return "Toque para colher" if touch_enabled else "Clique em recurso para colher"


static func touch_build_feedback(building_name: String, cost: String) -> String:
	var selection := building_name
	if not cost.is_empty():
		selection += " · " + cost
	return selection + "\nToque no terreno para colocar"


static func touch_status_message(message: String, fallback: String, climate_alert: String, rumor_objective: String, build_feedback := "") -> String:
	if not climate_alert.is_empty():
		var climate_text := climate_alert if climate_alert.begins_with("Frio ") or climate_alert.begins_with("Calor ") else touch_status_text(climate_alert)
		return climate_text + ("\n" + touch_status_text(rumor_objective) if not rumor_objective.is_empty() else "")
	if not message.is_empty():
		return touch_status_text(message)
	if not build_feedback.is_empty():
		return build_feedback
	if not rumor_objective.is_empty():
		return touch_status_text(rumor_objective)
	return touch_status_text(fallback)
