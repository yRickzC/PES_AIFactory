extends CanvasLayer
signal action_requested(action: String)
signal modal_state_changed(modal_open: bool)
const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const HudLayout = preload("res://scripts/game_ui_layout.gd")
const HelpUI = preload("res://scripts/game_ui_help.gd")
const InventoryPanelScript = preload("res://scripts/inventory_panel.gd")
const ItemHotbarScript = preload("res://scripts/item_hotbar.gd")
const NpcDialogueScript = preload("res://scripts/npc_dialogue_panel.gd")
const MarketPanelScript = preload("res://scripts/market_panel.gd")
const WorldEventsPanelScript = preload("res://scripts/world_events_panel.gd")
const VirtualStickScript = preload("res://scripts/virtual_stick.gd")
const HudIconArt = preload("res://scripts/game_ui_icon_art.gd")
const SettingsControllerScript = preload("res://scripts/game_ui_settings_controller.gd")
const ModalVisibility = preload("res://scripts/game_ui_modal_visibility.gd")
const BuildShortcutScrollScript = preload("res://scripts/game_build_scroll.gd")
const CompanionCatalogScript = preload("res://scripts/companion_catalog_panel.gd")
const PLAYER_HP_MAX := 6
var _game: Node
var _root: Control
var _touch_enabled := false
var _inventory_open := false
var _help_open := false
var _top_status: Label
var _status_hint: Label
var _status_panel: Panel
var _inventory_panel: Control
var _npc_panel: Control
var _market_panel: Control
var _events_panel: Control
var _help_panel: PanelContainer
var _stick: Control
var _hotbar_scroll: ScrollContainer
var _item_hotbar: Control
var _quickbar: Container
var _action_pad: GridContainer
var _action_buttons: Dictionary = {}
var _inventory_button: Button
var _help_button: Button
var _events_button: Button
var _companion_catalog: Control
var _settings_ui: RefCounted
var _build_buttons: Dictionary = {}
var _last_selected_building := ""
var _last_modal_open := false

func setup(game: Node, enable_touch: bool) -> void:
	_game = game
	_touch_enabled = enable_touch
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_build_top_status()
	_build_inventory()
	_build_quickbar()
	_build_item_hotbar()
	if _touch_enabled:
		_build_touch_controls()
	_build_help()
	_companion_catalog = CompanionCatalogScript.new()
	_companion_catalog.call("setup", _game, self, _touch_enabled)
	_companion_catalog.connect("open_requested", Callable(self, "_open_companions"))
	_companion_catalog.connect("close_requested", Callable(self, "close_modal"))
	_root.add_child(_companion_catalog)
	_settings_ui = SettingsControllerScript.new()
	_settings_ui.call("setup", _root, _touch_enabled)
	_settings_ui.connect("open_requested", Callable(self, "_open_settings"))
	_settings_ui.connect("settings_changed", Callable(self, "_on_settings_changed"))
	_on_settings_changed()
	get_viewport().size_changed.connect(_layout)
	_layout()

func refresh(game: Node) -> void:
	_game = game
	if _top_status == null:
		return
	var player: Node2D = game.get_node("Player")
	var biome := str(game.call("_biome_name_at_cell", game.call("_world_to_cell", player.global_position)))
	var layer := "Caverna" if str(game.get("current_layer")) == "cave" else biome
	if _touch_enabled:
		layer = layer.left(9)
	_top_status.text = "♥ %d/%d · %s" % [int(game.get("player_hp")), PLAYER_HP_MAX, layer] if _touch_enabled else "♥ %d/%d · %s\n%s" % [int(game.get("player_hp")), PLAYER_HP_MAX, layer, str(game.call("_city_hud_status"))]
	var status := str(game.get("status_message"))
	var climate_alert := str(game.call("_factory_climate_alert_text", _touch_enabled))
	var rumor_objective := str(game.call("_scout_rumor_objective_text", _touch_enabled))
	if _touch_enabled:
		var selected_building := str(game.get("selected_building"))
		var build_feedback := ""
		if not selected_building.is_empty():
			build_feedback = HudLayout.touch_build_feedback(str(game.call("_building_name", selected_building)), str(game.call("_cost_text", game.call("_building_cost", selected_building))))
		if status.contains("selecionad"):
			status = ""
		status = HudLayout.touch_status_message(status, HudLayout.context_hint(game, true), climate_alert, rumor_objective, build_feedback)
	else:
		status = HudLayout.context_hint(game, false) if status.is_empty() else status
		if not climate_alert.is_empty():
			status = climate_alert if status.is_empty() else status + "\n" + climate_alert
		if not rumor_objective.is_empty():
			status += "\n" + rumor_objective
	_status_hint.text = status
	if _inventory_open:
		_inventory_panel.call("refresh_inventory")
	if _item_hotbar != null:
		_item_hotbar.call("refresh", game)
	if _action_buttons.has("jump"):
		(_action_buttons["jump"] as Button).visible = _touch_enabled and bool(game.call("_jump_accessory_equipped"))
	if _market_panel != null:
		_market_panel.visible = bool(game.get("market_open"))
		if _market_panel.visible:
			_events_panel.visible = false
			_market_panel.call("refresh", game)
	if _events_panel != null and _events_panel.visible:
		_events_panel.call("refresh", game)
	if _companion_catalog != null and _companion_catalog.call("is_open"):
		if _inventory_open or _help_open or (_settings_ui != null and _settings_ui.call("is_open")) or (_npc_panel != null and _npc_panel.visible) or (_market_panel != null and _market_panel.visible) or (_events_panel != null and _events_panel.visible):
			_companion_catalog.call("close")
		else:
			_companion_catalog.call("refresh", game)
	_inventory_button.icon = HudIconArt.texture_for("close" if _inventory_open else "backpack")
	_inventory_button.tooltip_text = "Fechar inventário" if _inventory_open else "Inventário"
	var active_events := 0
	for event in _game.call("_get_world_event_history"):
		if str(event.get("state", "")) == "active": active_events += 1
	_events_button.icon = HudIconArt.texture_for("close" if _events_panel.visible else "events"); _events_button.text = str(active_events) if active_events > 0 else ""; _events_button.tooltip_text = "Eventos ativos: %d" % active_events if active_events > 0 else "Eventos"
	_refresh_build_buttons()
	var modal_open := is_modal_open()
	ModalVisibility.apply(not modal_open, [_status_panel, _inventory_button, _events_button, _help_button, _companion_catalog.call("button"), _hotbar_scroll, _item_hotbar], _settings_ui.call("button"), _stick, _action_pad)
	if modal_open != _last_modal_open:
		_last_modal_open = modal_open
		modal_state_changed.emit(modal_open)
func contains_screen_point(point: Vector2) -> bool: return _contains_point(_root, point)
func is_modal_open() -> bool: return _inventory_open or _help_open or bool(_game.get("ship_routes_open")) or (_settings_ui != null and _settings_ui.call("is_open")) or (_npc_panel != null and _npc_panel.visible) or (_market_panel != null and _market_panel.visible) or (_events_panel != null and _events_panel.visible) or (_companion_catalog != null and _companion_catalog.call("is_open"))
func close_modal() -> void:
	if _settings_ui != null and _settings_ui.call("is_open"):
		_settings_ui.call("close")
	elif _companion_catalog != null and _companion_catalog.call("is_open"):
		_companion_catalog.call("close"); refresh(_game)
	elif _market_panel != null and _market_panel.visible:
		_game.call("_close_village_market", "Banca fechada.")
	elif _events_panel != null and _events_panel.visible:
		_events_panel.visible = false
	elif _inventory_open:
		toggle_inventory()
	elif _help_open:
		toggle_help()
	elif _npc_panel != null and _npc_panel.visible:
		_npc_panel.visible = false
		refresh(_game)
func _contains_point(node: Node, point: Vector2) -> bool:
	for child in node.get_children():
		if child is Control:
			if not child.is_visible_in_tree():
				continue
			if child.mouse_filter != Control.MOUSE_FILTER_IGNORE and child.get_global_rect().has_point(point):
				return true
		if _contains_point(child, point):
			return true
	return false
func toggle_inventory() -> void:
	_settings_ui.call("close")
	_inventory_open = not _inventory_open
	_help_open = false
	_events_panel.visible = false
	if _npc_panel != null:
		_npc_panel.visible = false
	_inventory_panel.visible = _inventory_open
	_help_panel.visible = false
	_on_move_direction(Vector2.ZERO)
	if _inventory_open:
		_root.move_child(_inventory_panel, _root.get_child_count() - 1)
		_inventory_panel.call("open")
	HelpUI.update_button(_help_button, _help_open)
	refresh(_game)
func toggle_help() -> void:
	_settings_ui.call("close")
	_help_open = not _help_open
	_inventory_open = false
	_events_panel.visible = false
	if _npc_panel != null:
		_npc_panel.visible = false
	_inventory_panel.visible = false
	_help_panel.visible = _help_open
	_on_move_direction(Vector2.ZERO)
	if _help_open:
		_root.move_child(_help_panel, _root.get_child_count() - 1)
	HelpUI.update_button(_help_button, _help_open)
	refresh(_game)
func open_npc_dialogue(villager: Dictionary) -> void:
	_settings_ui.call("close")
	_inventory_open = false
	_help_open = false
	_inventory_panel.visible = false
	_help_panel.visible = false
	_npc_panel.visible = true
	_events_panel.visible = false
	var villager_id := str(villager.get("id", ""))
	_npc_panel.call("open", villager, str(_game.call("_villager_work_contract_status", villager_id)), str(_game.call("_villager_ship_crew_status", villager_id)), str(_game.call("_villager_coercion_status", villager_id)))
	_on_move_direction(Vector2.ZERO)
	_root.move_child(_npc_panel, _root.get_child_count() - 1)
	refresh(_game)
func _build_top_status() -> void:
	_status_panel = Panel.new()
	_status_panel.add_theme_stylebox_override("panel", PanelStyle.make(Color("20312c"), Color("a9bd91")))
	_status_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_status_panel)
	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 12.0
	column.offset_top = 8.0
	column.offset_right = -12.0
	column.offset_bottom = -8.0
	column.add_theme_constant_override("separation", 2)
	_status_panel.add_child(column)
	_top_status = Label.new()
	_top_status.add_theme_color_override("font_color", Color("fff2cf"))
	_top_status.add_theme_font_size_override("font_size", 15 if _touch_enabled else 17)
	_top_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_top_status.text = "♥ 6/6 · Floresta"
	column.add_child(_top_status)
	_status_hint = Label.new()
	_status_hint.add_theme_color_override("font_color", Color("d6dfc3"))
	_status_hint.add_theme_font_size_override("font_size", 13 if _touch_enabled else 13)
	_status_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_hint.text = "Toque no mundo para colher"
	column.add_child(_status_hint)
	_inventory_button = HudIconArt.create_button("backpack", "Inventário", _touch_enabled)
	_inventory_button.pressed.connect(toggle_inventory)
	_root.add_child(_inventory_button)
	_events_button = HudIconArt.create_button("events", "Eventos", _touch_enabled)
	_events_button.pressed.connect(toggle_events)
	_root.add_child(_events_button)
func _build_inventory() -> void:
	_inventory_panel = InventoryPanelScript.new()
	_inventory_panel.call("setup", _game, _touch_enabled)
	_inventory_panel.action_requested.connect(_on_inventory_panel_action)
	_inventory_panel.visible = false
	_root.add_child(_inventory_panel)
	_npc_panel = NpcDialogueScript.new()
	_npc_panel.call("setup", _touch_enabled)
	_npc_panel.action_requested.connect(_on_npc_action)
	_npc_panel.visible = false
	_root.add_child(_npc_panel)
	_market_panel = MarketPanelScript.new()
	_market_panel.call("setup", _game, _touch_enabled)
	_market_panel.visible = false
	_root.add_child(_market_panel)
	_events_panel = WorldEventsPanelScript.new()
	_events_panel.call("setup", _game, _touch_enabled)
	_events_panel.close_requested.connect(func(): _events_panel.visible = false)
	_events_panel.visible = false
	_root.add_child(_events_panel)
func toggle_events() -> void:
	_settings_ui.call("close")
	var open := not _events_panel.visible
	_inventory_open = false
	_help_open = false
	_inventory_panel.visible = false
	_help_panel.visible = false
	_npc_panel.visible = false
	_events_panel.visible = open
	_on_move_direction(Vector2.ZERO)
	if open:
		_events_panel.call("refresh", _game)
		_root.move_child(_events_panel, _root.get_child_count() - 1)
	refresh(_game)
func _open_companions() -> void:
	_settings_ui.call("close")
	_companion_catalog.call("open")
	_on_move_direction(Vector2.ZERO)
	_companion_catalog.call("refresh", _game)
	refresh(_game)
func _build_quickbar() -> void:
	_hotbar_scroll = BuildShortcutScrollScript.new()
	_hotbar_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_hotbar_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; _hotbar_scroll.scroll_deadzone = 10 if _touch_enabled else 0
	_hotbar_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_hotbar_scroll)
	_quickbar = HudLayout.create_build_container(_touch_enabled)
	_hotbar_scroll.add_child(_quickbar)
	_add_build_button("1 · Mina", "drill")
	_add_build_button("2 · Esteira", "belt")
	_add_build_button("3 · Fundidora", "smelter")
	_add_build_button("4 · Mina+", "advanced_drill")
	_add_build_button("5 · Muralha", "wall")
	_add_build_button("6 · Torre", "watchtower")
	_add_build_button("Shift+F6 · Marco urbano", "settlement_beacon")
	_add_build_button("Casa", "residential_house")
	_add_build_button("7 · Rover", "rover")
	_add_build_button("8 · Horta", "farm_plot")
	_add_build_button("9 · Bomba", "pumpjack")
	_add_build_button("Shift+F2 · Resfriador", "cooler")
func _build_item_hotbar() -> void:
	_item_hotbar = ItemHotbarScript.new()
	_item_hotbar.call("setup", _game, _touch_enabled)
	_root.add_child(_item_hotbar)
func _on_npc_action(action: String) -> void:
	_npc_panel.visible = false
	if action != "npc_close":
		action_requested.emit(action)
	refresh(_game)
func _build_touch_controls() -> void:
	_stick = VirtualStickScript.new()
	_stick.custom_minimum_size = Vector2(136.0, 136.0)
	_stick.direction_changed.connect(_on_move_direction)
	_root.add_child(_stick)
	_action_pad = GridContainer.new()
	_action_pad.columns = 2
	_action_pad.add_theme_constant_override("h_separation", 6)
	_action_pad.add_theme_constant_override("v_separation", 6)
	_root.add_child(_action_pad)
	var action_button_size := Vector2(86.0, 28.0 if get_viewport().get_visible_rect().size.y <= 500.0 else 38.0)
	for action in [["Atacar", "attack"], ["Usar", "interact"], ["Esquiva", "dodge"], ["Poder", "skill"], ["Caverna", "cave"], ["Comer", "eat"], ["Salto", "jump"], ["", "routes"]]: _add_action_button(_action_pad, action[0], action[1], action_button_size)
func _add_action_button(parent: Control, label: String, action: String, button_size := Vector2(78.0, 46.0)) -> Button:
	var button := _button("" if _touch_enabled else label)
	button.custom_minimum_size = button_size
	button.add_theme_font_size_override("font_size", 13 if _touch_enabled else 11)
	button.pressed.connect(func(): action_requested.emit(action))
	parent.add_child(button)
	button.name = action; button.icon = HudIconArt.texture_for("leap" if action == "jump" else action); button.add_theme_constant_override("icon_max_width", 24 if action == "routes" else 18); button.tooltip_text = {"attack": "Atacar", "interact": "Interagir", "dodge": "Esquivar", "skill": "Usar habilidade", "cave": "Caverna", "eat": "Comer", "jump": "Salto duplo", "routes": "Rotas orbitais"}.get(action, label); _action_buttons[action] = button
	return button
func _add_build_button(label: String, kind: String) -> void:
	var button := _button(label)
	if _touch_enabled: button.mouse_filter = Control.MOUSE_FILTER_PASS
	button.custom_minimum_size = Vector2(72.0, 44.0) if _touch_enabled else Vector2(60.0, 40.0); button.icon = HudIconArt.texture_for(kind)
	button.pressed.connect(func(): _game.call("_select_building", kind))
	button.text = HudIconArt.short_label(kind)
	button.set_meta("short_label", button.text)
	var cost_text := str(_game.call("_cost_text", _game.call("_building_cost", kind)))
	button.tooltip_text = "%s\nCusto: %s" % [label, cost_text] if not cost_text.is_empty() else label
	button.add_theme_font_size_override("font_size", 12 if _touch_enabled else 11)
	_build_buttons[kind] = button
	_quickbar.add_child(button)
func _button(label: String) -> Button:
	var button := Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("f6eed2"))
	button.add_theme_stylebox_override("normal", PanelStyle.make(Color("344b43"), Color("9cae83")))
	button.add_theme_stylebox_override("hover", PanelStyle.make(Color("496452"), Color("d2bb80")))
	button.add_theme_stylebox_override("pressed", PanelStyle.make(Color("806943"), Color("eed18d")))
	return button
func _build_help() -> void:
	var help := HelpUI.create(_root, Callable(self, "toggle_help"), _touch_enabled, Callable(_game, "open_pvp_panel"))
	_help_button = help["button"]
	_help_panel = help["panel"]
func _on_inventory_panel_action(action: String) -> void:
	if action == "close_inventory":
		toggle_inventory()
	else:
		action_requested.emit(action)

func _refresh_build_buttons() -> void:
	var selected := str(_game.get("selected_building"))
	if selected == _last_selected_building:
		return
	_last_selected_building = selected
	for kind_variant in _build_buttons:
		var selected_kind := str(kind_variant) == selected
		var button: Button = _build_buttons[kind_variant]
		var bg := Color("806943") if selected_kind else Color("344b43")
		var border := Color("ffe08f") if selected_kind else Color("9cae83")
		button.add_theme_stylebox_override("normal", PanelStyle.make(bg, border))
func _on_move_direction(direction: Vector2) -> void:
	if _game != null:
		(_game.get_node("Player") as Node).call("set_touch_direction", direction)
func _open_settings() -> void:
	_inventory_open = false
	_help_open = false
	_inventory_panel.visible = false
	_help_panel.visible = false
	_npc_panel.visible = false
	_events_panel.visible = false
	_on_move_direction(Vector2.ZERO)
	_settings_ui.call("open")
	_root.move_child(_settings_ui.call("panel"), _root.get_child_count() - 1)
	refresh(_game)
func _on_settings_changed() -> void:
	if _touch_enabled and _stick != null: _stick.set("sensitivity", _settings_ui.call("stick_sensitivity"))
	_layout()

func _layout() -> void:
	if _root == null:
		return
	var scale := float(_settings_ui.call("ui_scale")) if _settings_ui != null else 1.0
	var display_size := HudLayout.display_area_size(Vector2(DisplayServer.window_get_size()))
	var layout: Dictionary = HudLayout.responsive_layout(get_viewport().get_visible_rect().size, display_size, _touch_enabled, scale, float(_settings_ui.call("touch_button_scale")) if _settings_ui != null else 1.0)
	_root.scale = Vector2.ONE * float(layout["scale_factor"])
	var controls := {"status": _status_panel, "inventory": _inventory_button, "help": _help_button, "events": _events_button, "companions": _companion_catalog.call("button"), "settings": _settings_ui.call("button"), "buildbar": _hotbar_scroll, "hotbar": _item_hotbar, "inventory_panel": _inventory_panel, "npc_panel": _npc_panel, "market_panel": _market_panel, "events_panel": _events_panel, "help_panel": _help_panel, "settings_panel": _settings_ui.call("panel"), "companions_panel": _companion_catalog.call("panel")}
	if _touch_enabled:
		controls["stick"] = _stick
		controls["actions"] = _action_pad
		_item_hotbar.call("fit_touch_slots", layout["hotbar"].size.x)
	var inventory_rect: Rect2 = layout["inventory_panel"]
	_inventory_panel.call("configure_panel_width", inventory_rect.size.x)
	var settings_rect: Rect2 = layout["settings_panel"]
	_settings_ui.call("configure_panel_width", settings_rect.size.x)
	HudLayout.apply_rects(controls, layout)
