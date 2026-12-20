extends "res://tests/verify_module_74.gd"

const NpcDialogPanel = preload("res://scripts/npc_dialogue_panel.gd")
const MobilePanelUI = preload("res://scripts/game_ui.gd")


func _verify_core_45() -> bool:
	var standard_touch := HudLayout.calculate(Vector2(390.0, 844.0), true)
	var compact_touch := HudLayout.calculate(Vector2(480.0, 320.0), true)
	var nav_targets_ok := true
	for key in ["inventory", "events", "settings", "help"]:
		var rect: Rect2 = standard_touch[key]
		nav_targets_ok = nav_targets_ok and rect.size.x >= 44.0 and rect.size.y >= 44.0
	var action_targets_ok := float(standard_touch.get("action_button_size", Vector2.ZERO).y) >= 44.0
	var compact_rect: Rect2 = compact_touch["actions"]
	var compact_targets_ok := float(compact_touch.get("action_button_size", Vector2.ZERO).y) >= 44.0 and compact_rect.end.y <= 310.0
	var npc: Control = NpcDialogPanel.new()
	root.add_child(npc)
	npc.call("setup", true)
	npc.position = Vector2(10.0, 10.0)
	npc.size = Vector2(300.0, 340.0)
	var farmer := {"id": "ui_farmer", "name": "Mira", "role": "farmer", "species_name": "Nivaro", "relationship": 42, "request_state": "complete", "job_building_cell": Vector2i(-1, -1)}
	npc.call("open", farmer, "Pronto: canteiro", "Pronto: tripulante", "")
	await process_frame
	await process_frame
	var grid: GridContainer = npc.get("_action_grid")
	var bounds: Rect2 = npc.get_global_rect()
	var narrow_columns_ok := grid.columns == 2
	var buttons_fit := _controls_fit_panel(grid, bounds)
	var dialogue_scroll: ScrollContainer = npc.find_child("NpcDialogueScroll", true, false)
	var dialogue_scroll_ok := dialogue_scroll != null and dialogue_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO
	var talk: Button = npc.get("_talk_button")
	var market_action: Button = npc.get("_market_button")
	var work: Button = npc.get("_work_button")
	var crew: Button = npc.get("_crew_button")
	var close: Button = npc.get("_close_button")
	var coerce: Button = npc.get("_coerce_button")
	var npc_targets_ok := true
	for button in [talk, market_action, work, crew, close, coerce]:
		npc_targets_ok = npc_targets_ok and button.custom_minimum_size.y >= 44.0
	var farmer_actions_ok := talk.visible and not market_action.visible and work.visible and crew.visible and close.visible and work.text == "Contratar" and not crew.disabled
	var actions: Array[String] = []
	npc.connect("action_requested", func(action: String): actions.append(action))
	talk.emit_signal("pressed")
	work.emit_signal("pressed")
	var action_flow_ok := actions == ["npc_talk", "npc_work"]
	npc.call("open", {"id": "ui_trade", "name": "Sumi", "role": "trader", "species_name": "Rohari", "relationship": 12})
	await process_frame
	var trader_actions_ok := market_action.visible and not work.visible and not crew.visible
	npc.call("open", {"id": "ui_scout", "name": "Rin", "role": "scout", "species_name": "Nivaro", "relationship": 0})
	await process_frame
	var resident_actions_ok := not market_action.visible and not work.visible and not crew.visible and close.visible
	npc.size = Vector2(460.0, 340.0)
	await process_frame
	var wide_columns_ok := grid.columns == 4 and _controls_fit_panel(grid, npc.get_global_rect())
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var ui: Node = MobilePanelUI.new()
	root.add_child(ui)
	ui.call("setup", game, true)
	var inventory_button: Button = ui.get("_inventory_button")
	var inventory_icon_ok := inventory_button.text.is_empty() and inventory_button.icon != null and inventory_button.tooltip_text == "Inventário"
	var settings_controller: Variant = ui.get("_settings_ui")
	var settings_panel: Control = settings_controller.call("panel")
	var slider_keys: Dictionary = settings_panel.get("_sliders")
	var settings_controls_ok := true
	for key in ["master_volume", "music_volume", "sfx_volume", "ui_scale", "stick_sensitivity", "touch_button_scale"]:
		settings_controls_ok = settings_controls_ok and slider_keys.has(key)
	for key in slider_keys:
		settings_controls_ok = settings_controls_ok and (slider_keys[key] as HSlider).custom_minimum_size.y >= 44.0
	var reset_settings_button: Button = settings_panel.get("_reset_button")
	settings_controls_ok = settings_controls_ok and reset_settings_button.custom_minimum_size.y >= 44.0
	settings_controller.call("open")
	await process_frame
	var settings_open_ok := bool(settings_controller.call("is_open"))
	ui.call("close_modal")
	game.set("market_open", true)
	ui.call("refresh", game)
	await process_frame
	var market_panel: Control = ui.get("_market_panel")
	var mode_button: Button = market_panel.get("_mode_button")
	var market_scroll: ScrollContainer = (market_panel.get("_list") as Control).get_parent()
	var market_open_ok := market_panel.visible and market_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO
	var market_targets_ok := true
	for row in (market_panel.get("_list") as Control).get_children():
		if row is Button:
			market_targets_ok = market_targets_ok and (row as Button).custom_minimum_size.y >= 44.0
	var trade_button: Button = market_panel.get("_trade_button")
	var close_market_button: Button = market_panel.get("_close_button")
	market_targets_ok = market_targets_ok and trade_button.custom_minimum_size.y >= 44.0 and close_market_button.custom_minimum_size.y >= 44.0
	mode_button.emit_signal("pressed")
	market_panel.call("refresh", game)
	var market_toggle_ok := mode_button.text == "Vender"
	ui.call("close_modal")
	await process_frame
	ui.call("toggle_events")
	await process_frame
	var event_panel: Control = ui.get("_events_panel")
	var event_cards: Control = event_panel.get("_cards")
	var event_scroll: ScrollContainer = event_cards.get_parent()
	var event_modal_ok := event_panel.visible and event_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO and not (ui.get("_status_panel") as Control).visible
	ui.call("close_modal")
	npc.queue_free()
	ui.queue_free()
	game.queue_free()
	await process_frame
	return _expect(nav_targets_ok and action_targets_ok and compact_targets_ok and npc_targets_ok and inventory_icon_ok and settings_controls_ok and settings_open_ok and narrow_columns_ok and buttons_fit and dialogue_scroll_ok and farmer_actions_ok and action_flow_ok and trader_actions_ok and resident_actions_ok and wide_columns_ok and market_open_ok and market_targets_ok and market_toggle_ok and event_modal_ok, "Update 0.111 should keep touch targets large, expose icon-led inventory/settings, and fit NPC, market and event controls (nav=%s actions=%s compact=%s npc_targets=%s inventory_icon=%s settings=%s open=%s narrow=%s fit=%s dialogue_scroll=%s farmer=%s flow=%s trader=%s resident=%s wide=%s market=%s market_targets=%s sell=%s events=%s)." % [nav_targets_ok, action_targets_ok, compact_targets_ok, npc_targets_ok, inventory_icon_ok, settings_controls_ok, settings_open_ok, narrow_columns_ok, buttons_fit, dialogue_scroll_ok, farmer_actions_ok, action_flow_ok, trader_actions_ok, resident_actions_ok, wide_columns_ok, market_open_ok, market_targets_ok, market_toggle_ok, event_modal_ok])


func _controls_fit_panel(container: Control, panel_bounds: Rect2) -> bool:
	for child in container.get_children():
		if not child is Control or not child.visible:
			continue
		var control_bounds := (child as Control).get_global_rect()
		if control_bounds.position.x < panel_bounds.position.x or control_bounds.position.y < panel_bounds.position.y or control_bounds.end.x > panel_bounds.end.x or control_bounds.end.y > panel_bounds.end.y:
			return false
	return true
