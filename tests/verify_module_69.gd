extends "res://tests/verify_module_68.gd"

const NpcPanelScript = preload("res://scripts/npc_dialogue_panel.gd")
const MarketPanelScript = preload("res://scripts/market_panel.gd")
const EventsPanelScript = preload("res://scripts/world_events_panel.gd")


func _verify_core_39() -> bool:
	var icon_names := ["shop", "crew", "trade", "investigate"]
	var icons_ok := true
	for icon_name in icon_names:
		var icon: Texture2D = HudIconArt.texture_for(icon_name)
		icons_ok = icons_ok and icon != null and icon.get_size() == Vector2(16.0, 16.0)
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var npc_panel: Control = NpcPanelScript.new()
	root.add_child(npc_panel)
	npc_panel.call("setup", true)
	var villager := {"id": "ui_test_smith", "name": "Nora", "role": "blacksmith", "species_name": "Povo da mata", "relationship": 8, "threatened": true, "job_building_cell": Vector2i(-1, -1)}
	npc_panel.call("open", villager, "Pronto: contrato", "Pronto: tripulante", "Pronto: coerção")
	var talk: Button = npc_panel.get("_talk_button")
	var market_action: Button = npc_panel.get("_market_button")
	var work: Button = npc_panel.get("_work_button")
	var crew: Button = npc_panel.get("_crew_button")
	var coerce: Button = npc_panel.get("_coerce_button")
	var npc_close: Button = npc_panel.get("_close_button")
	var npc_icons_ok: bool = talk.icon != null and market_action.icon != null and work.icon != null and crew.icon != null and coerce.icon != null and npc_close.icon != null
	var npc_tooltips_ok: bool = not talk.tooltip_text.is_empty() and not market_action.tooltip_text.is_empty() and not work.tooltip_text.is_empty() and not crew.tooltip_text.is_empty() and not coerce.tooltip_text.is_empty() and not npc_close.tooltip_text.is_empty()
	var npc_actions: Array[String] = []
	npc_panel.action_requested.connect(func(action: String): npc_actions.append(action))
	talk.emit_signal("pressed")
	var trader: Dictionary = villager.duplicate(true)
	trader["id"] = "ui_test_trader"
	trader["role"] = "trader"
	npc_panel.call("open", trader)
	var trader_market_ready: bool = bool(market_action.visible) and market_action.icon != null and market_action.text == "Banca"
	market_action.emit_signal("pressed")
	var npc_actions_ok: bool = npc_actions == ["npc_talk", "npc_market"]
	var market_panel: Control = MarketPanelScript.new()
	root.add_child(market_panel)
	market_panel.call("setup", game, true)
	market_panel.call("refresh", game)
	var market_mode: Button = market_panel.get("_mode_button")
	var trade: Button = market_panel.get("_trade_button")
	var market_close: Button = market_panel.get("_close_button")
	var market_icons_ok: bool = market_mode.icon != null and trade.icon != null and market_close.icon != null
	var market_tooltips_ok: bool = not market_mode.tooltip_text.is_empty() and not trade.tooltip_text.is_empty() and not market_close.tooltip_text.is_empty()
	var events_panel: Control = EventsPanelScript.new()
	root.add_child(events_panel)
	events_panel.call("setup", game, true)
	events_panel.call("refresh", game)
	var events_close: Button = events_panel.get("_close_button")
	var events_close_ok: bool = events_close.icon != null and not events_close.tooltip_text.is_empty()
	var layouts_ok := true
	for viewport in [Vector2(1280.0, 720.0), Vector2(390.0, 844.0), Vector2(480.0, 320.0)]:
		var layout: Dictionary = HudLayout.calculate(viewport, viewport.x < 600.0)
		for panel_key in ["npc_panel", "market_panel", "events_panel"]:
			var rect: Rect2 = layout[panel_key]
			layouts_ok = layouts_ok and rect.position.x >= 0.0 and rect.position.y >= 0.0 and rect.end.x <= viewport.x and rect.end.y <= viewport.y
	for panel in [npc_panel, market_panel, events_panel]:
		panel.queue_free()
	game.queue_free()
	await process_frame
	return _expect(icons_ok and npc_icons_ok and npc_tooltips_ok and trader_market_ready and npc_actions_ok and market_icons_ok and market_tooltips_ok and events_close_ok and layouts_ok, "Update 0.103 should give NPC, market and event actions clear icons/tooltips while preserving actions and fitting all three panels at desktop, portrait and compact sizes (icons=%s npc=%s tips=%s trader=%s actions=%s market=%s market_tips=%s events=%s layouts=%s)." % [icons_ok, npc_icons_ok, npc_tooltips_ok, trader_market_ready, npc_actions_ok, market_icons_ok, market_tooltips_ok, events_close_ok, layouts_ok])
