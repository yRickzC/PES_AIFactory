extends "res://tests/verify_module_72.gd"

const TouchAuditLayout = preload("res://scripts/game_ui_layout.gd")
const TouchAuditSettings = preload("res://scripts/game_user_settings.gd")
const TouchAuditGameUI = preload("res://scripts/game_ui.gd")


func _verify_core_43() -> bool:
	var geometry_ok := true
	var scales := [
		{"display": Vector2(390.0, 844.0), "ui": 0.9},
		{"display": Vector2(390.0, 844.0), "ui": 1.4},
		{"display": Vector2(480.0, 320.0), "ui": 1.0},
	]
	for sample_variant in scales:
		var sample: Dictionary = sample_variant
		var display: Vector2 = sample["display"]
		var ui_scale := float(sample["ui"])
		for button_scale in [0.8, 1.25]:
			var layout: Dictionary = TouchAuditLayout.calculate(display / ui_scale, true, button_scale)
			var action_rect: Rect2 = layout["actions"]
			var stick_rect: Rect2 = layout["stick"]
			var hotbar_rect: Rect2 = layout["hotbar"]
			var action_physical := Rect2(action_rect.position * ui_scale, action_rect.size * ui_scale)
			var stick_physical := Rect2(stick_rect.position * ui_scale, stick_rect.size * ui_scale)
			var hotbar_physical := Rect2(hotbar_rect.position * ui_scale, hotbar_rect.size * ui_scale)
			var touch_button_size: Vector2 = layout["action_button_size"]
			geometry_ok = geometry_ok and action_physical.position.x >= 0.0 and action_physical.position.y >= 0.0 and action_physical.end.x <= display.x and action_physical.end.y <= display.y and not action_physical.intersects(stick_physical) and not action_physical.intersects(hotbar_physical) and touch_button_size.x > 0.0
	var compact: Dictionary = TouchAuditLayout.calculate(Vector2(480.0, 320.0), true, 1.25)
	var compact_columns_ok := int(compact["action_columns"]) == 3

	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var previous_settings := TouchAuditSettings.load_values()
	var ui: Node = TouchAuditGameUI.new()
	root.add_child(ui)
	ui.call("setup", game, true)
	var settings_panel: Control = (ui.get("_settings_ui") as RefCounted).call("panel")
	var button_slider: HSlider = (settings_panel.get("_sliders") as Dictionary)["touch_button_scale"]
	button_slider.value = 0.8
	await process_frame
	var action_button: Button = (ui.get("_action_buttons") as Dictionary)["attack"]
	var small_button_width := action_button.custom_minimum_size.x
	button_slider.value = 1.2
	await process_frame
	var enlarged_button_ok := action_button.custom_minimum_size.x > small_button_width
	ui.call("toggle_inventory")
	await process_frame
	var inventory: Control = ui.get("_inventory_panel")
	var title_icon: TextureRect = inventory.find_child("InventoryTitleIcon", true, false)
	var toggle: Button = inventory.get("_view_toggle")
	var close: Button = inventory.find_child("CloseInventoryButton", true, false)
	var controls_ok := title_icon != null and title_icon.texture != null and title_icon.texture.get_size() == Vector2(16.0, 16.0) and title_icon.tooltip_text == "Inventário" and toggle.icon != null and toggle.text.is_empty() and toggle.tooltip_text == "Abrir receitas" and close.icon != null and close.text.is_empty() and close.tooltip_text == "Fechar inventário"
	toggle.emit_signal("pressed")
	var recipe_page: Control = inventory.get("_recipe_page")
	var recipe_tab_ok := recipe_page.visible and toggle.icon.get_size() == Vector2(16.0, 16.0) and toggle.tooltip_text == "Voltar ao inventário"
	toggle.emit_signal("pressed")
	close.emit_signal("pressed")
	var close_action_ok := not inventory.visible
	TouchAuditSettings.save_values(previous_settings)
	game.queue_free()
	ui.queue_free()
	await process_frame
	return _expect(geometry_ok and compact_columns_ok and enlarged_button_ok and controls_ok and recipe_tab_ok and close_action_ok, "Update 0.108 should size touch buttons independently without overlap and make inventory/recipe/close actions icon-led with clear hints (geometry=%s compact_columns=%s scale=%s icons=%s recipe=%s close=%s)." % [geometry_ok, compact_columns_ok, enlarged_button_ok, controls_ok, recipe_tab_ok, close_action_ok])
