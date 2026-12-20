extends PanelContainer

signal close_requested
signal settings_changed

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const IconArt = preload("res://scripts/game_ui_icon_art.gd")
const SettingsStore = preload("res://scripts/game_user_settings.gd")

var _touch_enabled := false
var _values: Dictionary = {}
var _sliders: Dictionary = {}
var _value_labels: Dictionary = {}


func setup(touch_enabled: bool) -> void:
	_touch_enabled = touch_enabled
	_values = SettingsStore.load_values()
	add_theme_stylebox_override("panel", PanelStyle.make(Color("e1d9b9", 0.99), Color("263c32")))
	mouse_filter = Control.MOUSE_FILTER_STOP
	var margin := MarginContainer.new()
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 14 if not touch_enabled else 10)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)
	_build_header(column)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 9)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(body)
	_add_section(body, "ÁUDIO")
	_add_slider(body, "Volume geral", "master_volume", 0.0, 1.0, 0.05, "%")
	_add_slider(body, "Música", "music_volume", 0.0, 1.0, 0.05, "%")
	_add_slider(body, "Efeitos", "sfx_volume", 0.0, 1.0, 0.05, "%")
	_add_section(body, "INTERFACE E CONTROLES")
	_add_slider(body, "Tamanho dos controles", "ui_scale", 0.9, 1.4, 0.05, "%")
	_add_slider(body, "Sensibilidade do joystick", "stick_sensitivity", 0.5, 1.5, 0.05, "x")
	var reset := Button.new()
	reset.text = "Restaurar padrões"
	reset.custom_minimum_size = Vector2(0.0, 40.0 if touch_enabled else 34.0)
	reset.pressed.connect(_reset_defaults)
	body.add_child(reset)


func setting_value(key: String) -> float:
	return float(_values.get(key, 1.0))


func save() -> void:
	_save_values()


func _build_header(parent: Control) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var title := Label.new()
	title.text = "CONFIGURAÇÕES"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color("294b3d"))
	title.add_theme_font_size_override("font_size", 18)
	row.add_child(title)
	var close := IconArt.create_button("close", "Fechar configurações", _touch_enabled)
	close.pressed.connect(_close)
	row.add_child(close)


func _add_section(parent: Control, title: String) -> void:
	var label := Label.new()
	label.text = title
	label.add_theme_color_override("font_color", Color("315b43"))
	label.add_theme_font_size_override("font_size", 12)
	parent.add_child(label)


func _add_slider(parent: Control, title: String, key: String, minimum: float, maximum: float, step: float, suffix: String) -> void:
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 1)
	parent.add_child(row)
	var heading := HBoxContainer.new()
	row.add_child(heading)
	var label := Label.new()
	label.text = title
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_color_override("font_color", Color("294b3d"))
	heading.add_child(label)
	var value_label := Label.new()
	value_label.custom_minimum_size.x = 58.0
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_color_override("font_color", Color("526556"))
	heading.add_child(value_label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.value = setting_value(key)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = 32.0 if _touch_enabled else 25.0
	slider.tooltip_text = title
	slider.value_changed.connect(func(value: float): _set_value(key, value, suffix))
	slider.drag_ended.connect(func(_changed: bool): _commit_slider(key))
	slider.focus_exited.connect(func(): _commit_slider(key))
	row.add_child(slider)
	_sliders[key] = slider
	_value_labels[key] = value_label
	_update_value_label(key, suffix)


func _set_value(key: String, value: float, suffix: String) -> void:
	_values[key] = value
	_update_value_label(key, suffix)
	SettingsStore.apply_audio(_values)
	if key != "ui_scale":
		settings_changed.emit()


func _update_value_label(key: String, suffix: String) -> void:
	var value := setting_value(key)
	var label: Label = _value_labels.get(key)
	if label == null:
		return
	label.text = "%d%%" % roundi(value * 100.0) if suffix == "%" else "%.2fx" % value


func _reset_defaults() -> void:
	_values = SettingsStore.default_values()
	for key in _sliders:
		(_sliders[key] as HSlider).set_value_no_signal(float(_values[key]))
		_update_value_label(str(key), "%" if str(key).ends_with("volume") else "x")
	_save_values()
	settings_changed.emit()


func _save_values() -> void:
	SettingsStore.save_values(_values)


func _commit_slider(key: String) -> void:
	_save_values()
	if key == "ui_scale":
		settings_changed.emit()


func _close() -> void:
	_save_values()
	close_requested.emit()
