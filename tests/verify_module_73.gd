extends "res://tests/verify_module_72.gd"

const TouchAuditLayout = preload("res://scripts/game_ui_layout.gd")
const TouchAuditInventoryPanel = preload("res://scripts/inventory_panel.gd")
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
	var compact_columns_ok := int(compact["action_columns"]) == 4
	var compact_web_scale := TouchAuditLayout.scale_factor(Vector2(1280.0, 720.0), Vector2(480.0, 320.0), false)
	var mobile_density_scale := TouchAuditLayout.scale_factor(Vector2(780.0, 1688.0), Vector2(390.0, 844.0), true)
	var compact_web_layout: Dictionary = TouchAuditLayout.responsive_layout(Vector2(1280.0, 720.0), Vector2(480.0, 320.0), false)
	var compact_settings_rect: Rect2 = compact_web_layout["settings_panel"]
	var compact_inventory_rect: Rect2 = compact_web_layout["inventory_panel"]
	var compact_touch_columns := TouchAuditInventoryPanel.backpack_columns_for_width(380.0, true)
	var compact_touch_slot_side := TouchAuditInventoryPanel.slot_side_for_width(380.0, true)
	var compact_slot_size_ok := is_equal_approx(TouchAuditInventoryPanel.slot_side_for_width(380.0, false), 36.0) and compact_touch_columns == 6 and compact_touch_slot_side >= 48.0 and compact_touch_columns * compact_touch_slot_side + (compact_touch_columns - 1) * 2.0 <= 330.0
	var responsive_scale_ok := is_equal_approx(compact_web_scale, 1280.0 / 480.0) and is_equal_approx(mobile_density_scale, 2.0) and compact_settings_rect.size.x <= 380.0 and compact_settings_rect.position.x >= 0.0 and compact_settings_rect.position.y >= 0.0 and compact_settings_rect.end.x <= 480.0 and compact_settings_rect.end.y <= 320.0 and compact_inventory_rect.size.x <= 380.0 and compact_slot_size_ok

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
	var inventory_hud_hidden := not (ui.get("_status_panel") as Control).visible and not (ui.get("_inventory_button") as Control).visible and not (ui.get("_stick") as Control).visible and not (ui.get("_action_pad") as Control).visible
	var inventory: Control = ui.get("_inventory_panel")
	var page_scroll: ScrollContainer = inventory.find_child("InventoryPageScroll", true, false)
	var compact_inventory_scroll_ok := page_scroll != null and page_scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED and page_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO
	var selection_hint: Label = inventory.get("_selection_hint")
	var touch_hint_ok := selection_hint.text.contains("Toque") and not selection_hint.text.contains("Clique") and not selection_hint.text.contains("botão direito")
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
	ui.call("_open_settings")
	await process_frame
	var settings_hud_hidden := (settings_panel as Control).visible and not (ui.get("_status_panel") as Control).visible and not (ui.get("_settings_ui").call("button") as Control).visible and not (ui.get("_stick") as Control).visible
	ui.call("close_modal")
	ui.call("refresh", game)
	await process_frame
	var modal_hud_restored := (ui.get("_status_panel") as Control).visible and (ui.get("_inventory_button") as Control).visible and (ui.get("_settings_ui").call("button") as Control).visible and (ui.get("_stick") as Control).visible and (ui.get("_action_pad") as Control).visible
	var main_ui: Node = game.get("game_ui")
	var pvp_ui: Node = game.get("pvp_session").get_node("PvpSessionUI")
	var pvp_toggle: Control = pvp_ui.get("_toggle_button")
	main_ui.call("toggle_inventory")
	var pvp_toggle_hidden := not pvp_toggle.visible
	main_ui.call("toggle_inventory")
	var pvp_toggle_restored := pvp_toggle.visible
	TouchAuditSettings.save_values(previous_settings)
	game.queue_free()
	ui.queue_free()
	await process_frame
	return _expect(geometry_ok and compact_columns_ok and responsive_scale_ok and enlarged_button_ok and touch_hint_ok and compact_inventory_scroll_ok and controls_ok and recipe_tab_ok and close_action_ok and inventory_hud_hidden and settings_hud_hidden and modal_hud_restored and pvp_toggle_hidden and pvp_toggle_restored, "Update 0.109 should fit compact web/mobile panels, keep the inventory scrollable, show touch guidance, and hide all HUD shortcuts behind modal panels (geometry=%s compact_columns=%s responsive_scale=%s scale=%s touch_hint=%s inventory_scroll=%s icons=%s recipe=%s close=%s inventory_hud=%s settings_hud=%s restored=%s pvp_hidden=%s pvp_restored=%s)." % [geometry_ok, compact_columns_ok, responsive_scale_ok, enlarged_button_ok, touch_hint_ok, compact_inventory_scroll_ok, controls_ok, recipe_tab_ok, close_action_ok, inventory_hud_hidden, settings_hud_hidden, modal_hud_restored, pvp_toggle_hidden, pvp_toggle_restored])
