extends CanvasLayer

signal return_requested

const PanelStyle = preload("res://scripts/ui_panel_style.gd")

var _game: Node
var _panel: PanelContainer
var _title: Label
var _details: Label
var _fauna_status: Label
var _layer_button: Button
var _attack_button: Button
var _dungeon_button: Button
var _capture_button: Button
var _battle_button: Button
var _return_button: Button


func setup(game: Node) -> void:
	_game = game
	layer = 13
	visible = false
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", PanelStyle.make(Color("192724", 0.96), Color("d2bb80")))
	add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 5)
	_panel.add_child(column)
	_title = Label.new()
	_title.add_theme_color_override("font_color", Color("f0d69c"))
	_title.add_theme_font_size_override("font_size", 16)
	column.add_child(_title)
	_details = Label.new()
	_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details.add_theme_color_override("font_color", Color("f2f0df"))
	_details.add_theme_font_size_override("font_size", 12)
	column.add_child(_details)
	_fauna_status = Label.new()
	_fauna_status.add_theme_color_override("font_color", Color("b8e8a3"))
	_fauna_status.add_theme_font_size_override("font_size", 11)
	column.add_child(_fauna_status)
	_layer_button = _action_button("Descer à caverna", "_toggle_cave_layer")
	column.add_child(_layer_button)
	_attack_button = _action_button("Atacar criatura", "_player_attack")
	column.add_child(_attack_button)
	_dungeon_button = _action_button("Checar ruína", "_interact_expedition_dungeon")
	column.add_child(_dungeon_button)
	_capture_button = _action_button("Usar bio-selo", "_capture_nearest_creature")
	column.add_child(_capture_button)
	_battle_button = _action_button("Companheiro lutar", "_start_creature_battle")
	column.add_child(_battle_button)
	_return_button = Button.new()
	_return_button.text = "Voltar à nave · 1 combustível"
	_return_button.focus_mode = Control.FOCUS_NONE
	_return_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_return_button.add_theme_stylebox_override("normal", PanelStyle.make(Color("344b43"), Color("9cae83")))
	_return_button.add_theme_stylebox_override("hover", PanelStyle.make(Color("496452"), Color("d2bb80")))
	_return_button.pressed.connect(func(): return_requested.emit())
	column.add_child(_return_button)
	get_viewport().size_changed.connect(_layout)
	_layout()


func _action_button(label: String, method: String) -> Button:
	var button := Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 11)
	button.add_theme_stylebox_override("normal", PanelStyle.make(Color("344b43"), Color("9cae83")))
	button.add_theme_stylebox_override("hover", PanelStyle.make(Color("496452"), Color("d2bb80")))
	button.pressed.connect(func():
		if _game != null:
			_game.call(method)
			refresh()
	)
	return button


func open(body_id: String) -> void:
	visible = true
	refresh(body_id)


func close() -> void:
	visible = false


func refresh(body_id: String = "") -> void:
	if _game == null or _title == null:
		return
	var selected_body := body_id if not body_id.is_empty() else str(_game.get("planetary_expedition_body_id"))
	var bodies: Dictionary = _game.call("_local_star_system")["bodies"]
	var body: Dictionary = bodies.get(selected_body, {})
	var report: Dictionary = _game.call("_get_orbital_survey_report", selected_body)
	var temperature := int(report.get("average_temperature_c", 0))
	var signatures: Array[String] = []
	for row_variant in report.get("element_signatures", []):
		if row_variant is Dictionary:
			signatures.append(str(row_variant.get("symbol", "?")))
	_title.text = "EXPEDIÇÃO · %s" % str(body.get("name", "corpo orbital"))
	_details.text = "%s · %d °C\n%s\nClique/E minera · F alterna perto da escada." % [str(report.get("habitability", "traje recomendado")), temperature, "Assinaturas: " + " · ".join(signatures)]
	_fauna_status.text = str(_game.call("_expedition_fauna_summary"))
	_layer_button.text = str(_game.call("_expedition_layer_button_text"))
	_layer_button.disabled = not bool(_game.call("_can_toggle_expedition_layer"))
	var fauna_actions_enabled := bool(_game.call("_expedition_can_use_fauna"))
	_attack_button.text = str(_game.call("_expedition_attack_button_text"))
	_attack_button.disabled = not bool(_game.call("_expedition_can_attack"))
	_dungeon_button.visible = bool(_game.call("_expedition_has_dungeon_ui"))
	_dungeon_button.text = str(_game.call("_expedition_dungeon_button_text"))
	_dungeon_button.disabled = not bool(_game.call("_can_interact_expedition_dungeon"))
	_capture_button.disabled = not fauna_actions_enabled
	_battle_button.disabled = not fauna_actions_enabled
	_return_button.disabled = int(_game.get("ship_fuel")) < 1
	_layout()


func contains_screen_point(point: Vector2) -> bool:
	return visible and _panel != null and _panel.get_global_rect().has_point(point)


func _layout() -> void:
	if _panel == null:
		return
	var viewport := get_viewport().get_visible_rect().size
	var panel_width := minf(352.0, maxf(228.0, viewport.x - 16.0))
	_panel.size = Vector2(panel_width, 0.0)
	_panel.position = Vector2(maxf(8.0, viewport.x - panel_width - 10.0), 10.0)
