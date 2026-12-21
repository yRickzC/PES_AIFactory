extends "res://tests/verify_module_75.gd"

const NarrowHudLayout := preload("res://scripts/game_ui_layout.gd")
const HudUI := preload("res://scripts/game_ui.gd")
const MobileSettingsStore := preload("res://scripts/game_user_settings.gd")
const CompactInventoryPanelScript := preload("res://scripts/inventory_panel.gd")


func _verify_core_46() -> bool:
	var sizes := [Vector2(320.0, 568.0), Vector2(360.0, 640.0), Vector2(390.0, 844.0), Vector2(480.0, 320.0)]
	var layouts: Array[Dictionary] = []
	var layout_bounds_ok := true
	for viewport_size in sizes:
		var layout: Dictionary = NarrowHudLayout.calculate(viewport_size, true)
		layouts.append(layout)
		for key in ["inventory", "events", "settings", "help"]:
			var rect: Rect2 = layout[key]
			layout_bounds_ok = layout_bounds_ok and rect.size.x >= 44.0 and rect.size.y >= 44.0 and rect.position.x >= 0.0 and rect.position.y >= 0.0 and rect.end.x <= viewport_size.x and rect.end.y <= viewport_size.y
		var help_panel_rect: Rect2 = layout["help_panel"]
		layout_bounds_ok = layout_bounds_ok and help_panel_rect.position.x >= 0.0 and help_panel_rect.position.y >= 0.0 and help_panel_rect.end.x <= viewport_size.x and help_panel_rect.end.y <= viewport_size.y
		var action_size: Vector2 = layout["action_button_size"]
		layout_bounds_ok = layout_bounds_ok and action_size.y >= 48.0 and (layout["actions"] as Rect2).end.y <= viewport_size.y
	var narrow: Dictionary = layouts[0]
	var narrow_status: Rect2 = narrow["status"]
	var narrow_inventory: Rect2 = narrow["inventory"]
	var narrow_events: Rect2 = narrow["events"]
	var narrow_settings: Rect2 = narrow["settings"]
	var narrow_help: Rect2 = narrow["help"]
	var narrow_buildbar: Rect2 = narrow["buildbar"]
	var narrow_top_ok := narrow_status.size.x >= 190.0 and narrow_status.size.y >= 98.0 and narrow_inventory.size.x >= 48.0 and narrow_events.size.x >= 48.0 and narrow_inventory.position.x > narrow_status.end.x and narrow_events.position.y == narrow_inventory.position.y and narrow_settings.position.y >= narrow_inventory.end.y and narrow_help.position.y == narrow_settings.position.y and narrow_buildbar.position.y >= narrow_settings.end.y
	var portrait_controls_separate := not (narrow["actions"] as Rect2).intersects(narrow["stick"] as Rect2)
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var startup_pvp_session: Node = game.get("pvp_session")
	game.set("pvp_session", null)
	var ui: Node = HudUI.new()
	root.add_child(ui)
	ui.call("setup", game, true)
	game.set("pvp_session", startup_pvp_session)
	await process_frame
	var build_buttons: Dictionary = ui.get("_build_buttons")
	var action_buttons: Dictionary = ui.get("_action_buttons")
	var buttons_readable := not build_buttons.is_empty() and not action_buttons.is_empty()
	for kind in build_buttons:
		var button: Button = build_buttons[kind]
		buttons_readable = buttons_readable and button.custom_minimum_size.x >= 72.0 and button.custom_minimum_size.y >= 44.0 and button.get_theme_font_size("font_size") >= 12 and button.mouse_filter == Control.MOUSE_FILTER_PASS
	for action in action_buttons:
		var button: Button = action_buttons[action]
		buttons_readable = buttons_readable and button.get_theme_font_size("font_size") >= 13 and button.icon != null and not button.tooltip_text.is_empty()
	var buildbar: ScrollContainer = ui.get("_hotbar_scroll")
	var quickbar: Container = ui.get("_quickbar")
	var toolbar_layouts_ok := quickbar is GridContainer and build_buttons.size() == 12 and buildbar.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO
	var toolbar_layout_failures: Array[String] = []
	if quickbar is GridContainer:
		for viewport_size in sizes:
			var layout: Dictionary = NarrowHudLayout.calculate(viewport_size, true)
			NarrowHudLayout.apply_rects({"buildbar": buildbar}, layout)
			await process_frame
			var bar_rect: Rect2 = layout["buildbar"]
			var sample_ok: bool = quickbar.columns == 12 and buildbar.get_h_scroll_bar().max_value > 0.0 and bar_rect.position.x >= 0.0 and bar_rect.end.x <= viewport_size.x and bar_rect.end.y <= viewport_size.y and (layout["hotbar"] as Rect2).position.y >= (layout["buildbar"] as Rect2).end.y
			if not sample_ok:
				toolbar_layout_failures.append("%s bar=%s expected=%s hotbar=%s columns=%d" % [viewport_size, bar_rect, layout["buildbar"], layout["hotbar"], quickbar.columns])
			toolbar_layouts_ok = toolbar_layouts_ok and sample_ok
			for button_variant in build_buttons.values():
				var build_button: Control = button_variant
				var build_rect := Rect2(build_button.position, build_button.size)
				var button_fits := build_rect.size.x >= 72.0 and build_rect.size.y >= 44.0 and build_rect.position.y >= 0.0 and build_rect.end.y <= bar_rect.size.y and not (button_variant as Button).text.is_empty()
				if not button_fits:
					toolbar_layout_failures.append("%s button=%s rect=%s bar=%s" % [viewport_size, (button_variant as Button).text, build_rect, bar_rect])
				toolbar_layouts_ok = toolbar_layouts_ok and button_fits
	ui.call("_layout")
	var desktop_ui: Node = HudUI.new()
	root.add_child(desktop_ui)
	desktop_ui.call("setup", game, false)
	await process_frame
	var desktop_bar: ScrollContainer = desktop_ui.get("_hotbar_scroll")
	var desktop_quickbar: Container = desktop_ui.get("_quickbar")
	var desktop_buttons: Dictionary = desktop_ui.get("_build_buttons")
	var desktop_layout := NarrowHudLayout.calculate(Vector2(1280.0, 720.0), false)
	NarrowHudLayout.apply_rects({"buildbar": desktop_bar}, desktop_layout)
	await process_frame
	var desktop_toolbar_ok := desktop_quickbar is HBoxContainer and desktop_buttons.size() == 12 and desktop_bar.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO
	var desktop_help_panel: PanelContainer = desktop_ui.get("_help_panel")
	desktop_help_panel.visible = true
	desktop_ui.call("_layout")
	await process_frame
	var desktop_help_column: VBoxContainer = desktop_help_panel.get_child(0)
	var desktop_help_grid: GridContainer = desktop_help_column.get_child(1)
	var desktop_help_text := ""
	var desktop_help_legible := true
	for card_variant in desktop_help_grid.get_children():
		var card_row: HBoxContainer = (card_variant as PanelContainer).get_child(0)
		var desktop_label: Label = card_row.get_child(1)
		desktop_help_text += " " + str(desktop_label.text)
		desktop_help_legible = desktop_help_legible and desktop_label.size.x >= 80.0
	var desktop_help_ok := desktop_help_grid.columns == 2 and desktop_help_grid.get_child_count() == 8 and desktop_help_text.contains("WASD") and desktop_help_text.contains("N") and desktop_help_legible
	var desktop_toolbar_errors: Array[String] = []
	for button_variant in desktop_buttons.values():
		var build_button: Control = button_variant
		var build_rect := Rect2(build_button.position, build_button.size)
		var desktop_button_fits := build_rect.position.x >= 0.0 and build_rect.end.x <= (desktop_layout["buildbar"] as Rect2).size.x and build_rect.end.y <= (desktop_layout["buildbar"] as Rect2).size.y
		if not desktop_button_fits:
			desktop_toolbar_errors.append("%s %s" % [build_button.text, build_rect])
		desktop_toolbar_ok = desktop_toolbar_ok and desktop_button_fits
	desktop_ui.queue_free()
	await process_frame
	var touch_help_panel: PanelContainer = ui.get("_help_panel")
	var touch_help_column: VBoxContainer = touch_help_panel.get_child(0)
	var touch_help_header: HBoxContainer = touch_help_column.get_child(0)
	var touch_help_grid: GridContainer = touch_help_column.get_child(1)
	var touch_help_pvp: Button = touch_help_header.get_child(2)
	var touch_help_close: Control = touch_help_header.get_child(3)
	var touch_help_ok := touch_help_grid.columns == 2 and touch_help_grid.get_child_count() == 10
	var touch_help_pvp_ok := touch_help_pvp.icon != null and touch_help_pvp.text == "PvP" and touch_help_pvp.tooltip_text == "Sala PvP" and touch_help_pvp.custom_minimum_size.y >= 42.0
	for card_variant in touch_help_grid.get_children():
		var card: PanelContainer = card_variant
		var card_row: HBoxContainer = card.get_child(0)
		var icon: TextureRect = card_row.get_child(0)
		var label: Label = card_row.get_child(1)
		touch_help_ok = touch_help_ok and icon.texture != null and not label.text.is_empty()
	var touch_help_fits := true
	var touch_help_failures: Array[String] = []
	var touch_help_labels_visible := true
	var touch_help_label_failures: Array[String] = []
	touch_help_panel.visible = true
	for viewport_size in sizes:
		var layout: Dictionary = NarrowHudLayout.calculate(viewport_size, true)
		NarrowHudLayout.apply_rects({"help_panel": touch_help_panel}, layout)
		await process_frame
		var help_rect: Rect2 = layout["help_panel"]
		var help_bounds := touch_help_panel.get_global_rect()
		var sample_fits: bool = help_bounds.position.x >= 0.0 and help_bounds.position.y >= 0.0 and help_bounds.end.x <= viewport_size.x and help_bounds.end.y <= viewport_size.y and touch_help_panel.get_combined_minimum_size().y <= help_rect.size.y + 1.0
		for card_variant in touch_help_grid.get_children():
			var card: Control = card_variant
			var card_bounds := card.get_global_rect()
			sample_fits = sample_fits and card_bounds.position.x >= help_bounds.position.x and card_bounds.position.y >= help_bounds.position.y and card_bounds.end.x <= help_bounds.end.x and card_bounds.end.y <= help_bounds.end.y
			var card_row: HBoxContainer = card.get_child(0)
			var label: Label = card_row.get_child(1)
			var label_ok := card_bounds.size.x >= 100.0 and label.size.x >= 72.0
			if not label_ok:
				touch_help_label_failures.append("%s card=%s label=%s text=%s" % [viewport_size, card_bounds, label.size, label.text])
			touch_help_labels_visible = touch_help_labels_visible and label_ok
		var pvp_bounds := touch_help_pvp.get_global_rect()
		sample_fits = sample_fits and pvp_bounds.position.x >= help_bounds.position.x and pvp_bounds.position.y >= help_bounds.position.y and pvp_bounds.end.x <= help_bounds.end.x and pvp_bounds.end.y <= help_bounds.end.y
		var close_bounds := touch_help_close.get_global_rect()
		sample_fits = sample_fits and close_bounds.position.x >= help_bounds.position.x and close_bounds.position.y >= help_bounds.position.y and close_bounds.end.x <= help_bounds.end.x and close_bounds.end.y <= help_bounds.end.y
		if not sample_fits:
			touch_help_failures.append("%s panel=%s min=%s planned=%s close=%s" % [viewport_size, help_bounds, touch_help_panel.get_combined_minimum_size(), help_rect, close_bounds])
		touch_help_fits = touch_help_fits and sample_fits
	var pvp_session: Node = game.get("pvp_session")
	var pvp_session_ui: Node = pvp_session.get("_ui")
	var pvp_toggle: Button = pvp_session_ui.get("_toggle_button")
	pvp_session_ui.set("_touch_enabled", true)
	pvp_session_ui.call("_on_modal_state_changed", false)
	var touch_pvp_toggle_hidden := not pvp_toggle.visible
	ui.call("toggle_help")
	touch_help_pvp.emit_signal("pressed")
	await process_frame
	var touch_pvp_opened := not touch_help_panel.visible and bool(game.get("pvp_session_open")) and bool((pvp_session_ui.get("_panel") as Control).visible)
	pvp_session.call("_on_ui_action", "close", {})
	await process_frame
	touch_help_panel.visible = false
	ui.call("_layout")
	var settings_controller: Variant = ui.get("_settings_ui")
	var narrow_panel: Control = CompactInventoryPanelScript.new()
	narrow_panel.call("setup", game, true, 320.0)
	root.add_child(narrow_panel)
	narrow_panel.call("configure_panel_width", 300.0)
	narrow_panel.position = Vector2(10.0, 10.0)
	narrow_panel.size = Vector2(300.0, 548.0)
	narrow_panel.call("open")
	await process_frame
	var inventory_body: VBoxContainer = narrow_panel.get("_inventory_body")
	var upper: Control = inventory_body.get_child(0)
	var panel_column: VBoxContainer = (narrow_panel.get_child(0) as MarginContainer).get_child(0)
	var inventory_heading: HBoxContainer = panel_column.get_child(0)
	var inventory_summary: Label = narrow_panel.get("_summary")
	var panel_rect := narrow_panel.get_global_rect()
	var narrow_close: Control = inventory_heading.get_child(3)
	var narrow_toggle: Control = narrow_panel.get("_view_toggle")
	var narrow_grid: GridContainer = narrow_panel.get("_grid")
	var grid_fits := true
	var touch_slots_readable := narrow_grid.columns == 5
	for slot_variant in narrow_grid.get_children():
		var slot: Control = slot_variant
		grid_fits = grid_fits and slot.get_global_rect().end.x <= panel_rect.end.x + 1.0
		touch_slots_readable = touch_slots_readable and slot.custom_minimum_size.x >= 48.0
	narrow_toggle.emit_signal("pressed")
	await process_frame
	var recipe_page: Control = narrow_panel.get("_recipe_page")
	var recipe_scroll: ScrollContainer = recipe_page.get_child(2)
	var recipe_rows: VBoxContainer = recipe_scroll.get_child(0)
	var first_craft_button: Control = (recipe_rows.get_child(0) as HBoxContainer).get_child(1)
	var recipe_fits := first_craft_button.get_global_rect().end.x <= panel_rect.end.x + 1.0
	var compact_inventory_ok := upper is VBoxContainer and inventory_summary.get_parent() == panel_column and CompactInventoryPanelScript.uses_stacked_layout(320.0) and CompactInventoryPanelScript.uses_stacked_layout(360.0) and not CompactInventoryPanelScript.uses_stacked_layout(390.0) and narrow_close.get_global_rect().end.x <= panel_rect.end.x + 1.0 and narrow_toggle.get_global_rect().end.x <= panel_rect.end.x + 1.0 and grid_fits and touch_slots_readable and recipe_fits
	narrow_panel.queue_free()
	var scaled_layout: Dictionary = NarrowHudLayout.responsive_layout(Vector2(320.0, 568.0), Vector2(320.0, 568.0), true, 1.4, 1.0)
	var scaled_root := Control.new()
	root.add_child(scaled_root)
	scaled_root.scale = Vector2.ONE * float(scaled_layout["scale_factor"])
	var scaled_panel: Control = CompactInventoryPanelScript.new()
	scaled_panel.call("setup", game, true, 320.0)
	scaled_root.add_child(scaled_panel)
	var scaled_panel_rect: Rect2 = scaled_layout["inventory_panel"]
	scaled_panel.position = scaled_panel_rect.position
	scaled_panel.call("configure_panel_width", scaled_panel_rect.size.x)
	scaled_panel.size = scaled_panel_rect.size
	scaled_panel.call("open")
	await process_frame
	var scaled_bounds: Rect2 = scaled_panel.get_global_rect()
	var scaled_minimum := scaled_panel.get_minimum_size()
	var scaled_grid: GridContainer = scaled_panel.get("_grid")
	var scaled_columns := scaled_grid.columns
	var scaled_ui_fits := scaled_bounds.position.x >= 0.0 and scaled_bounds.position.y >= 0.0 and scaled_bounds.end.x <= 320.0 and scaled_bounds.end.y <= 568.0 and scaled_columns == 3
	scaled_panel.queue_free()
	scaled_root.queue_free()
	var settings_panel: Control = settings_controller.call("panel")
	var sliders: Dictionary = settings_panel.get("_sliders")
	var settings_readable := true
	for key in sliders:
		var slider: HSlider = sliders[key]
		var heading: HBoxContainer = slider.get_parent().get_child(0)
		var label: Label = heading.get_child(1)
		settings_readable = settings_readable and slider.custom_minimum_size.y >= 44.0 and label.get_theme_font_size("font_size") >= 15
	var ui_scale_slider: HSlider = sliders["ui_scale"]
	var scale_before := (ui.get("_root") as Control).scale.x
	ui_scale_slider.value = 1.4
	ui_scale_slider.emit_signal("drag_ended", true)
	await process_frame
	var scale_value := float(settings_controller.call("ui_scale"))
	var scale_after := (ui.get("_root") as Control).scale.x
	var scaled_settings_layout: Dictionary = NarrowHudLayout.responsive_layout(Vector2(320.0, 568.0), Vector2(320.0, 568.0), true, 1.4, 1.0)
	var scaled_settings_root := Control.new()
	root.add_child(scaled_settings_root)
	scaled_settings_root.scale = Vector2.ONE * float(scaled_settings_layout["scale_factor"])
	var scaled_settings_panel: Control = SettingsPanelScript.new()
	scaled_settings_panel.call("setup", true)
	scaled_settings_root.add_child(scaled_settings_panel)
	var scaled_settings_rect: Rect2 = scaled_settings_layout["settings_panel"]
	scaled_settings_panel.call("configure_panel_width", scaled_settings_rect.size.x)
	scaled_settings_panel.position = scaled_settings_rect.position
	scaled_settings_panel.size = scaled_settings_rect.size
	scaled_settings_panel.visible = true
	await process_frame
	var settings_bounds := scaled_settings_panel.get_global_rect()
	var settings_fits_at_max := settings_bounds.position.x >= 0.0 and settings_bounds.position.y >= 0.0 and settings_bounds.end.x <= 320.0 and settings_bounds.end.y <= 568.0
	var settings_title_compact := (scaled_settings_panel.get("_title_label") as Label).text == "AJUSTES"
	scaled_settings_root.queue_free()
	var scale_live := is_equal_approx(scale_value, 1.4) and scale_after > scale_before
	var button_scale_slider: HSlider = sliders["touch_button_scale"]
	button_scale_slider.value = 1.15
	await process_frame
	var scaled_action: Button = action_buttons.values()[0]
	var button_scale_value := float(settings_controller.call("touch_button_scale"))
	var action_height := scaled_action.custom_minimum_size.y
	var button_scale_live := is_equal_approx(button_scale_value, 1.15) and action_height >= 50.0
	var master_slider: HSlider = sliders["master_volume"]
	var music_slider: HSlider = sliders["music_volume"]
	var sfx_slider: HSlider = sliders["sfx_volume"]
	master_slider.value = 0.55
	music_slider.value = 0.35
	sfx_slider.value = 0.65
	music_slider.emit_signal("drag_ended", true)
	var music_index := AudioServer.get_bus_index("Music")
	var saved := MobileSettingsStore.load_values()
	var settings_live := music_index >= 0 and is_equal_approx(AudioServer.get_bus_volume_linear(music_index), 0.35) and is_equal_approx(float(saved["master_volume"]), 0.55) and is_equal_approx(float(saved["music_volume"]), 0.35) and is_equal_approx(float(saved["sfx_volume"]), 0.65)
	(settings_panel as Node).call("_reset_defaults")
	ui.queue_free()
	game.queue_free()
	await process_frame
	return _expect(layout_bounds_ok and narrow_top_ok and portrait_controls_separate and buttons_readable and toolbar_layouts_ok and desktop_toolbar_ok and touch_help_ok and touch_help_pvp_ok and touch_help_fits and touch_help_labels_visible and touch_pvp_toggle_hidden and touch_pvp_opened and desktop_help_ok and settings_readable and compact_inventory_ok and scaled_ui_fits and settings_fits_at_max and settings_title_compact and scale_live and button_scale_live and settings_live, "Responsive HUD should keep build tools, readable icon help, PvP access, inventory and configurable controls usable on touch and desktop (bounds=%s narrow=%s controls=%s buttons=%s toolbar=%s toolbar_errors=%s desktop_toolbar=%s desktop_errors=%s help_touch=%s help_pvp=%s help_fits=%s help_failures=%s help_labels=%s label_failures=%s pvp_hidden=%s pvp_opened=%s help_desktop=%s settings=%s inventory=%s scaled=%s settings_fit=%s settings_rect=%s title=%s min=%s columns=%d scale=%s value=%.3f root=%.3f>%.3f button_scale=%s value=%.3f height=%.2f audio=%s)." % [layout_bounds_ok, narrow_top_ok, portrait_controls_separate, buttons_readable, toolbar_layouts_ok, toolbar_layout_failures, desktop_toolbar_ok, desktop_toolbar_errors, touch_help_ok, touch_help_pvp_ok, touch_help_fits, touch_help_failures, touch_help_labels_visible, touch_help_label_failures, touch_pvp_toggle_hidden, touch_pvp_opened, desktop_help_ok, settings_readable, compact_inventory_ok, scaled_ui_fits, settings_fits_at_max, settings_bounds, settings_title_compact, scaled_minimum, scaled_columns, scale_live, scale_value, scale_after, scale_before, button_scale_live, button_scale_value, action_height, settings_live])
