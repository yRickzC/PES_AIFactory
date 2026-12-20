extends RefCounted

signal open_requested
signal settings_changed

const IconArt = preload("res://scripts/game_ui_icon_art.gd")
const SettingsPanel = preload("res://scripts/game_settings_panel.gd")

var _button: Button
var _panel: Control


func setup(root: Control, touch_enabled: bool) -> void:
	_button = IconArt.create_button("settings", "Configurações", touch_enabled)
	_button.pressed.connect(_toggle)
	root.add_child(_button)
	_panel = SettingsPanel.new()
	_panel.call("setup", touch_enabled)
	_panel.close_requested.connect(close)
	_panel.settings_changed.connect(func(): settings_changed.emit())
	_panel.visible = false
	root.add_child(_panel)


func apply_layout(layout: Dictionary) -> void:
	var button_rect: Rect2 = layout["settings"]
	var panel_rect: Rect2 = layout["settings_panel"]
	_button.position = button_rect.position
	_button.size = button_rect.size
	_panel.call("configure_panel_width", panel_rect.size.x)
	_panel.position = panel_rect.position
	_panel.size = panel_rect.size


func configure_panel_width(panel_width: float) -> void:
	if _panel != null:
		_panel.call("configure_panel_width", panel_width)


func open() -> void:
	_panel.visible = true
	_button.icon = IconArt.texture_for("close")
	_button.tooltip_text = "Fechar configurações"


func _toggle() -> void:
	if is_open():
		close()
	else:
		open_requested.emit()


func close() -> void:
	_panel.call("save")
	_panel.visible = false
	_button.icon = IconArt.texture_for("settings")
	_button.tooltip_text = "Configurações"


func is_open() -> bool:
	return _panel != null and _panel.visible


func panel() -> Control:
	return _panel


func button() -> Button:
	return _button


func ui_scale() -> float:
	return float(_panel.call("setting_value", "ui_scale"))


func stick_sensitivity() -> float:
	return float(_panel.call("setting_value", "stick_sensitivity"))


func touch_button_scale() -> float:
	return float(_panel.call("setting_value", "touch_button_scale"))
