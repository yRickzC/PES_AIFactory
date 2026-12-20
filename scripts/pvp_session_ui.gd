extends CanvasLayer

signal action_requested(action: String, payload: Dictionary)

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const HudLayout = preload("res://scripts/game_ui_layout.gd")
const IconArt = preload("res://scripts/game_ui_icon_art.gd")

var _game: Node
var _session: Node
var _root: Control
var _veil: ColorRect
var _toggle_button: Button
var _panel: PanelContainer
var _status: Label
var _duel_status: Label
var _panel_scroll: ScrollContainer
var _column: VBoxContainer
var _address: LineEdit
var _port: SpinBox
var _host_button: Button
var _join_button: Button
var _leave_button: Button
var _touch_enabled := false


func setup(game: Node, session: Node) -> void:
	_game = game
	_session = session
	layer = 8
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	var game_ui: Node = game.get("game_ui")
	_touch_enabled = bool(game_ui.get("_touch_enabled")) if game_ui != null else OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	_toggle_button = IconArt.create_button("duel", "Sala PvP", _touch_enabled)
	_toggle_button.pressed.connect(func(): action_requested.emit("open", {}))
	_root.add_child(_toggle_button)
	_build_panel()
	var settings_controller: Variant = game_ui.get("_settings_ui") if game_ui != null else null
	if settings_controller != null and settings_controller.has_signal("settings_changed"):
		settings_controller.connect("settings_changed", Callable(self, "_layout"))
	if game_ui != null and game_ui.has_signal("modal_state_changed"):
		game_ui.connect("modal_state_changed", Callable(self, "_on_modal_state_changed"))
	get_viewport().size_changed.connect(_layout)
	_layout()
	refresh(_session.call("get_view"))


func set_panel_open(open: bool) -> void:
	_veil.visible = open
	_panel.visible = open
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layout()


func _on_modal_state_changed(modal_open: bool) -> void:
	if _toggle_button != null:
		_toggle_button.visible = not modal_open

func contains_screen_point(point: Vector2) -> bool:
	return (_toggle_button.visible and _toggle_button.get_global_rect().has_point(point)) or (_panel.visible and _panel.get_global_rect().has_point(point))


func refresh(view: Dictionary) -> void:
	if _status == null:
		return
	var status := str(view.get("status", "offline"))
	var message := str(view.get("message", "Nenhuma sala ativa."))
	if status == "offline" and bool(view.get("web_secure_only", false)):
		message = "Páginas HTTPS exigem uma sala WSS. Use um host com TLS; Pages não hospeda a retransmissão."
	if status == "hosting":
		var addresses: Array = view.get("addresses", [])
		var address_text := ", ".join(addresses) if not addresses.is_empty() else "IP local não encontrado"
		message += "\nIP: %s · porta %d" % [address_text, int(view.get("port", 8910))]
	_status.text = message
	var duel: Dictionary = view.get("duel", {})
	_duel_status.visible = bool(duel.get("active", false))
	if _duel_status.visible:
		_duel_status.text = "Vida %d/%d  ·  Rival %d/%d" % [int(duel.get("local_hp", 6)), int(duel.get("max_hp", 6)), int(duel.get("opponent_hp", 6)), int(duel.get("max_hp", 6))]
	var active := status in ["hosting", "connecting", "connected"]
	_host_button.disabled = active or OS.has_feature("web")
	_join_button.disabled = status in ["connecting", "connected"]
	_leave_button.disabled = not active
	_toggle_button.text = ""
	_toggle_button.tooltip_text = "Sala PvP · ligada" if status in ["connected", "hosting"] else "Sala PvP"


func _build_panel() -> void:
	_veil = ColorRect.new()
	_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_veil.color = Color(0.025, 0.04, 0.05, 0.88)
	_veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_veil.visible = false
	_root.add_child(_veil)
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", PanelStyle.make(Color("1c2928", 0.99), Color("d2bb80")))
	_root.add_child(_panel)
	_panel_scroll = ScrollContainer.new()
	_panel_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_panel_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_panel_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel.add_child(_panel_scroll)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 10)
	_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_panel_scroll.add_child(_column)
	var title := _label("SESSÃO DIRETA", 21)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("f0d69c"))
	_column.add_child(title)
	_status = _label("PvP direto · 2 pessoas · rede local.", 14)
	_status.custom_minimum_size.y = 64.0
	_column.add_child(_status)
	_duel_status = _label("", 16)
	_duel_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_duel_status.add_theme_color_override("font_color", Color("edcf78"))
	_duel_status.visible = false
	_duel_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_duel_status)
	var address_row := HBoxContainer.new()
	_column.add_child(address_row)
	var address_label := _label("IP", 14)
	address_label.custom_minimum_size.x = 32.0
	address_row.add_child(address_label)
	_address = LineEdit.new()
	_address.placeholder_text = "192.168.1.20"
	_address.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_address.custom_minimum_size.y = 48.0 if _touch_enabled else 44.0
	_address.add_theme_font_size_override("font_size", 15)
	address_row.add_child(_address)
	var port_row := HBoxContainer.new()
	_column.add_child(port_row)
	var port_label := _label("Porta", 14)
	port_label.custom_minimum_size.x = 54.0
	port_row.add_child(port_label)
	_port = SpinBox.new()
	_port.min_value = 1024
	_port.max_value = 65535
	_port.value = 8910
	_port.step = 1
	_port.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_port.custom_minimum_size.y = 48.0 if _touch_enabled else 40.0
	port_row.add_child(_port)
	_host_button = _button("Hospedar")
	_host_button.pressed.connect(func(): action_requested.emit("host", {"port": int(_port.value)}))
	_column.add_child(_host_button)
	_join_button = _button("Conectar")
	_join_button.pressed.connect(func(): action_requested.emit("join", {"address": _address.text, "port": int(_port.value)}))
	_column.add_child(_join_button)
	_leave_button = _button("Sair da sala")
	_leave_button.pressed.connect(func(): action_requested.emit("leave", {}))
	_column.add_child(_leave_button)
	var close := _button("Voltar ao jogo")
	close.pressed.connect(func(): action_requested.emit("close", {}))
	_column.add_child(close)
	_panel.visible = false


func _layout() -> void:
	if _root == null:
		return
	var viewport := get_viewport().get_visible_rect().size
	var display := Vector2(DisplayServer.window_get_size())
	var scale := _ui_scale()
	var content_height := _column.get_combined_minimum_size().y if _column != null else 0.0
	var layout := responsive_layout(viewport, display, _touch_enabled, scale, content_height)
	_root.scale = Vector2.ONE * float(layout["scale_factor"])
	var toggle_rect: Rect2 = layout["toggle_rect"]
	_toggle_button.position = toggle_rect.position
	_toggle_button.size = toggle_rect.size
	if _duel_status != null:
		var duel_rect: Rect2 = layout["duel_rect"]
		_duel_status.position = duel_rect.position
		_duel_status.size = duel_rect.size
	if _panel != null:
		var panel_rect: Rect2 = layout["panel_rect"]
		_panel.position = panel_rect.position
		_panel.size = panel_rect.size


func _ui_scale() -> float:
	if _game == null:
		return 1.0
	var game_ui: Node = _game.get("game_ui")
	if game_ui != null:
		var settings_controller: Variant = game_ui.get("_settings_ui")
		if settings_controller != null:
			return clampf(float(settings_controller.call("ui_scale")), 0.9, 1.4)
	return 1.0


static func responsive_layout(viewport_size: Vector2, display_size: Vector2, touch_enabled: bool, user_scale: float, content_height: float) -> Dictionary:
	var user_factor := clampf(user_scale, 0.9, 1.4)
	var screen_factor := HudLayout.scale_factor(viewport_size, display_size, touch_enabled)
	var scale_factor := screen_factor * user_factor
	var layout_size := viewport_size / scale_factor
	var button_size := Vector2(45.0, 47.0) if touch_enabled else Vector2(42.0, 42.0)
	var toggle_rect := Rect2(Vector2(maxf(10.0, layout_size.x - 10.0 - button_size.x), 58.0), button_size)
	if touch_enabled and display_size.y > display_size.x:
		var hud_layout: Dictionary = HudLayout.calculate(layout_size, true, 1.0, HudLayout.touch_build_columns(display_size, true), false)
		var buildbar_rect: Rect2 = hud_layout["buildbar"]
		var stick_rect: Rect2 = hud_layout["stick"]
		var safe_gap := maxf(0.0, stick_rect.position.y - buildbar_rect.end.y)
		var safe_size := Vector2(button_size.x, minf(button_size.y, safe_gap))
		toggle_rect = Rect2(Vector2(10.0, buildbar_rect.end.y), safe_size)
	var panel_size := Vector2(minf(440.0, maxf(1.0, layout_size.x - 20.0)), minf(maxf(220.0, content_height + 24.0), maxf(1.0, layout_size.y - 20.0)))
	var panel_rect := Rect2((layout_size - panel_size) * 0.5, panel_size)
	var duel_size := Vector2(minf(340.0, maxf(1.0, layout_size.x - 16.0)), 38.0 if touch_enabled else 34.0)
	var duel_rect := Rect2(Vector2(maxf(8.0, (layout_size.x - duel_size.x) * 0.5), 10.0), duel_size)
	return {"scale_factor": scale_factor, "toggle_rect": toggle_rect, "panel_rect": panel_rect, "duel_rect": duel_rect}


func _button(text_value: String) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size.y = 48.0 if _touch_enabled else 44.0
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("f6eed2"))
	button.add_theme_stylebox_override("normal", PanelStyle.make(Color("344b43"), Color("9cae83")))
	button.add_theme_stylebox_override("hover", PanelStyle.make(Color("496452"), Color("d2bb80")))
	button.add_theme_stylebox_override("pressed", PanelStyle.make(Color("806943"), Color("eed18d")))
	return button


func _label(value: String, size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("f2f0df"))
	label.add_theme_font_size_override("font_size", size)
	return label
