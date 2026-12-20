extends "res://tests/verify_module_65.gd"

const SettingsPanelScript = preload("res://scripts/game_settings_panel.gd")
const SettingsStore = preload("res://scripts/game_user_settings.gd")
const IconArt = preload("res://scripts/game_ui_icon_art.gd")
const Module66ItemHotbarScript = preload("res://scripts/item_hotbar.gd")

func _verify_core_36() -> bool:
	var had_settings := FileAccess.file_exists(SettingsStore.PATH)
	var previous := SettingsStore.load_values()
	var panel: Control = SettingsPanelScript.new()
	root.add_child(panel)
	await process_frame
	panel.call("setup", false)
	var sliders: Dictionary = panel.get("_sliders")
	(sliders["master_volume"] as HSlider).value = 0.7
	(sliders["music_volume"] as HSlider).value = 0.35
	(sliders["ui_scale"] as HSlider).value = 1.25
	(sliders["sfx_volume"] as HSlider).value = 0.4
	(sliders["stick_sensitivity"] as HSlider).value = 1.35
	(sliders["touch_button_scale"] as HSlider).value = 1.2
	for slider in sliders.values():
		(slider as HSlider).emit_signal("drag_ended", true)
	var loaded := SettingsStore.load_values()
	var sliders_ok := sliders.size() == 6 and is_equal_approx(float(loaded["master_volume"]), 0.7) and is_equal_approx(float(loaded["music_volume"]), 0.35) and is_equal_approx(float(loaded["sfx_volume"]), 0.4) and is_equal_approx(float(loaded["ui_scale"]), 1.25) and is_equal_approx(float(loaded["stick_sensitivity"]), 1.35) and is_equal_approx(float(loaded["touch_button_scale"]), 1.2)
	var buses_ok := AudioServer.get_bus_index("Music") >= 0 and AudioServer.get_bus_index("SFX") >= 0
	var icons_ok := true
	for icon_name in ["backpack", "events", "help", "settings", "close", "volume", "music", "effects", "scale", "joystick", "touch_buttons", "recipe", "reset"]:
		var icon: Texture2D = IconArt.texture_for(icon_name)
		icons_ok = icons_ok and icon != null and icon.get_width() == 16 and icon.get_height() == 16
	var row_icons_ok := true
	for key in ["master_volume", "music_volume", "sfx_volume", "ui_scale", "stick_sensitivity", "touch_button_scale"]:
		var row_slider: HSlider = sliders[key]
		var heading: HBoxContainer = row_slider.get_parent().get_child(0)
		var row_icon: TextureRect = heading.get_child(0)
		row_icons_ok = row_icons_ok and row_icon.texture != null and not row_icon.tooltip_text.is_empty()
	var reset_button: Button = panel.get("_reset_button")
	var reset_icon_ok: bool = reset_button.icon != null and reset_button.text == "Restaurar padrões" and reset_button.tooltip_text == "Restaurar configurações padrão"
	reset_button.emit_signal("pressed")
	var reset_values: Dictionary = SettingsStore.load_values()
	var reset_values_ok: bool = is_equal_approx(float(reset_values["master_volume"]), 1.0) and is_equal_approx(float(reset_values["music_volume"]), 0.8) and is_equal_approx(float(reset_values["sfx_volume"]), 1.0) and is_equal_approx(float(reset_values["ui_scale"]), 1.0) and is_equal_approx(float(reset_values["stick_sensitivity"]), 1.0) and is_equal_approx(float(reset_values["touch_button_scale"]), 1.0)
	var mobile_layout: Dictionary = TestHudLayout.calculate(Vector2(390.0, 844.0), true)
	var max_scale_layout: Dictionary = TestHudLayout.responsive_layout(Vector2(390.0, 844.0), Vector2(390.0, 844.0), true, 1.4)
	var max_scale: float = max_scale_layout["scale_factor"]
	var responsive: bool = mobile_layout["inventory"].end.x <= 390.0 and mobile_layout["settings"].end.x <= 390.0 and mobile_layout["help"].position.x > mobile_layout["settings"].position.x and max_scale_layout["status"].end.x <= max_scale_layout["inventory"].position.x and max_scale_layout["hotbar"].size.x * max_scale <= 390.0
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var ui: Node = game.get("game_ui")
	var settings_ui: RefCounted = ui.get("_settings_ui")
	var settings_button: Button = settings_ui.call("button")
	var icon_button_ok: bool = settings_button.text.is_empty() and settings_button.icon != null and settings_button.tooltip_text == "Configurações"
	settings_button.emit_signal("pressed")
	var settings_panel: Control = settings_ui.call("panel")
	var opens_from_hud := settings_panel.visible and bool(ui.call("is_modal_open"))
	settings_button.emit_signal("pressed")
	var closes_from_hud := not settings_panel.visible and not bool(ui.call("is_modal_open"))
	SettingsStore.save_values(SettingsStore.default_values())
	ui.call("toggle_inventory")
	await process_frame
	var inventory_panel: Control = ui.get("_inventory_panel")
	var backpack_grid: GridContainer = inventory_panel.get("_grid")
	var backpack_scroll: ScrollContainer = backpack_grid.get_parent()
	var backpack_fits := backpack_grid.get_child_count() == 36 and backpack_scroll.size.y >= backpack_grid.get_combined_minimum_size().y
	var touch_hotbar: Control = Module66ItemHotbarScript.new()
	touch_hotbar.call("setup", game, true)
	root.add_child(touch_hotbar)
	await process_frame
	touch_hotbar.call("fit_touch_slots", max_scale_layout["hotbar"].size.x)
	touch_hotbar.size = Vector2(max_scale_layout["hotbar"].size.x, 48.0)
	var touch_slots: Array = touch_hotbar.get("_slots")
	var touch_slot_width := 0.0
	for slot in touch_slots:
		touch_slot_width += (slot as Control).custom_minimum_size.x
	var hotbar_fits: bool = touch_slot_width + 40.0 <= max_scale_layout["hotbar"].size.x + 0.1 and touch_hotbar.size.x <= max_scale_layout["hotbar"].size.x + 0.1
	touch_hotbar.queue_free()
	game.queue_free()
	await process_frame
	if had_settings:
		SettingsStore.save_values(previous)
	else:
		SettingsStore.save_values(SettingsStore.default_values())
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SettingsStore.PATH))
	panel.queue_free()
	await process_frame
	return _expect(sliders_ok and buses_ok and icons_ok and row_icons_ok and reset_icon_ok and reset_values_ok and responsive and icon_button_ok and opens_from_hud and closes_from_hud and backpack_fits and hotbar_fits, "Settings should persist, expose separate audio buses, identify each slider/reset with pixel icons and tooltips, restore every default and fit the mobile hotbar at maximum scale (sliders=%s buses=%s icons=%s rows=%s reset=%s defaults=%s layout=%s hud_icon=%s open=%s close=%s backpack=%s hotbar=%s)." % [sliders_ok, buses_ok, icons_ok, row_icons_ok, reset_icon_ok, reset_values_ok, responsive, icon_button_ok, opens_from_hud, closes_from_hud, backpack_fits, hotbar_fits])
