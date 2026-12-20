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
var _slider_labels: Dictionary = {}
var _slider_titles: Dictionary = {}
var _reset_button: Button
var _title_label: Label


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
	_add_section(body, "ÁUDIO", "volume")
	_add_slider(body, "Volume geral", "master_volume", 0.0, 1.0, 0.05, "%", "volume")
	_add_slider(body, "Música", "music_volume", 0.0, 1.0, 0.05, "%", "music")
	_add_slider(body, "Efeitos", "sfx_volume", 0.0, 1.0, 0.05, "%", "effects")
	_add_section(body, "CONTROLES", "scale")
	_add_slider(body, "Interface", "ui_scale", 0.9, 1.4, 0.05, "%", "scale", "Tamanho da interface e dos controles")
	_add_slider(body, "Joystick", "stick_sensitivity", 0.5, 1.5, 0.05, "x", "joystick", "Sensibilidade do joystick")
	_add_slider(body, "Botões táteis", "touch_button_scale", 0.8, 1.25, 0.05, "%", "touch_buttons", "Tamanho dos botões de ação no toque")
	_reset_button = IconArt.create_button("reset", "Restaurar configurações padrão", touch_enabled)
	_reset_button.text = "Restaurar padrões"
	_reset_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_reset_button.custom_minimum_size = Vector2(0.0, 44.0 if touch_enabled else 34.0)
	_reset_button.pressed.connect(_reset_defaults)
	body.add_child(_reset_button)


func configure_panel_width(panel_width: float) -> void:
	var compact := _touch_enabled and panel_width < 260.0
	if _title_label == null:
		return
	_title_label.text = "AJUSTES" if compact else "CONFIGURAÇÕES"
	_title_label.add_theme_font_size_override("font_size", 16 if compact else 20 if _touch_enabled else 18)
	_reset_button.text = "Padrões" if compact else "Restaurar padrões"
	for key in _slider_labels:
		var label: Label = _slider_labels[key]
		var title: String = _slider_titles[key]
		if compact and key == "master_volume":
			label.text = "Geral"
		elif compact and key == "touch_button_scale":
			label.text = "Botões"
		else:
			label.text = title


func setting_value(key: String) -> float:
	return float(_values.get(key, 1.0))


func save() -> void:
	_save_values()


func _build_header(parent: Control) -> void:
	var row := HBoxContainer.new()
	parent.add_child(row)
	_title_label = Label.new()
	_title_label.text = "CONFIGURAÇÕES"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.add_theme_color_override("font_color", Color("294b3d"))
	_title_label.add_theme_font_size_override("font_size", 20 if _touch_enabled else 18)
	row.add_child(_title_label)
	var close := IconArt.create_button("close", "Fechar configurações", _touch_enabled)
	close.pressed.connect(_close)
	row.add_child(close)



func _add_section(parent: Control, title: String, icon_name: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	parent.add_child(row)
	var icon := TextureRect.new()
	icon.texture = IconArt.texture_for(icon_name)
	icon.custom_minimum_size = Vector2(22.0, 22.0) if _touch_enabled else Vector2(18.0, 18.0)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.tooltip_text = title
	row.add_child(icon)
	var label := Label.new()
	label.text = title
	label.add_theme_color_override("font_color", Color("315b43"))
	label.add_theme_font_size_override("font_size", 14 if _touch_enabled else 12)
	row.add_child(label)


func _add_slider(parent: Control, title: String, key: String, minimum: float, maximum: float, step: float, suffix: String, icon_name: String, tooltip := "") -> void:
	var description := title if tooltip.is_empty() else tooltip
	var row := VBoxContainer.new()
	row.add_theme_constant_override("separation", 1)
	parent.add_child(row)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 5)
	row.add_child(heading)
	var icon := TextureRect.new()
	icon.texture = IconArt.texture_for(icon_name)
	icon.custom_minimum_size = Vector2(22.0, 22.0) if _touch_enabled else Vector2(18.0, 18.0)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.tooltip_text = description
	heading.add_child(icon)
	var label := Label.new()
	label.text = title
	label.tooltip_text = description
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_color_override("font_color", Color("294b3d"))
	label.add_theme_font_size_override("font_size", 15 if _touch_enabled else 14)
	heading.add_child(label)
	var value_label := Label.new()
	value_label.custom_minimum_size.x = 58.0
	value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value_label.add_theme_color_override("font_color", Color("526556"))
	value_label.add_theme_font_size_override("font_size", 15 if _touch_enabled else 14)
	heading.add_child(value_label)
	var slider := HSlider.new()
	slider.min_value = minimum
	slider.max_value = maximum
	slider.step = step
	slider.value = setting_value(key)
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.custom_minimum_size.y = 44.0 if _touch_enabled else 25.0
	slider.tooltip_text = description
	slider.value_changed.connect(func(value: float): _set_value(key, value, suffix))
	slider.drag_ended.connect(func(_changed: bool): _commit_slider(key))
	slider.focus_exited.connect(func(): _commit_slider(key))
	row.add_child(slider)
	_sliders[key] = slider
	_value_labels[key] = value_label
	_slider_labels[key] = label
	_slider_titles[key] = title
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
		_update_value_label(str(key), "x" if str(key) == "stick_sensitivity" else "%")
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
