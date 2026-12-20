extends CanvasLayer

signal return_requested

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const IconArt = preload("res://scripts/game_ui_icon_art.gd")

var _game: Node
var _panel: PanelContainer
var _scroll: ScrollContainer
var _column: VBoxContainer
var _title: Label
var _details: Label
var _biome_row: HBoxContainer
var _biome_label: Label
var _fauna_status: Label
var _factory_status: Label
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
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel.add_child(_scroll)
	_column = VBoxContainer.new()
	_column.add_theme_constant_override("separation", 5)
	_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_column)
	_title = Label.new()
	_title.add_theme_color_override("font_color", Color("f0d69c"))
	_title.add_theme_font_size_override("font_size", 16)
	_column.add_child(_title)
	var climate_row := HBoxContainer.new()
	climate_row.add_theme_constant_override("separation", 5)
	_column.add_child(climate_row)
	climate_row.add_child(_make_icon("thermometer", "Temperatura e habitabilidade"))
	_details = Label.new()
	_details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_details.add_theme_color_override("font_color", Color("f2f0df"))
	_details.add_theme_font_size_override("font_size", 12)
	climate_row.add_child(_details)
	_biome_row = HBoxContainer.new()
	_biome_row.add_theme_constant_override("separation", 5)
	_column.add_child(_biome_row)
	_biome_row.add_child(_make_icon("biomes", "Biomas detectados"))
	_biome_label = Label.new()
	_biome_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_biome_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_biome_label.add_theme_color_override("font_color", Color("d7edc2"))
	_biome_label.add_theme_font_size_override("font_size", 12)
	_biome_row.add_child(_biome_label)
	_fauna_status = Label.new()
	_fauna_status.add_theme_color_override("font_color", Color("b8e8a3"))
	_fauna_status.add_theme_font_size_override("font_size", 11)
	_column.add_child(_fauna_status)
	var factory_row := HBoxContainer.new()
	factory_row.add_theme_constant_override("separation", 5)
	_column.add_child(factory_row)
	factory_row.add_child(_make_icon("factory", "Fábrica local, energia e clima"))
	_factory_status = Label.new()
	_factory_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_factory_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_factory_status.add_theme_color_override("font_color", Color("e8d49d"))
	_factory_status.add_theme_font_size_override("font_size", 11)
	factory_row.add_child(_factory_status)
	_layer_button = _action_button("Descer à caverna", "_toggle_cave_layer")
	_column.add_child(_layer_button)
	_attack_button = _action_button("Atacar criatura", "_player_attack")
	_column.add_child(_attack_button)
	_dungeon_button = _action_button("Checar ruína", "_interact_expedition_dungeon")
	_column.add_child(_dungeon_button)
	_capture_button = _action_button("Usar bio-selo", "_capture_nearest_creature")
	_column.add_child(_capture_button)
	_battle_button = _action_button("Companheiro lutar", "_start_creature_battle")
	_column.add_child(_battle_button)
	_return_button = Button.new()
	_return_button.text = "Voltar à nave · 1 combustível"
	_return_button.focus_mode = Control.FOCUS_NONE
	_return_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_return_button.add_theme_stylebox_override("normal", PanelStyle.make(Color("344b43"), Color("9cae83")))
	_return_button.add_theme_stylebox_override("hover", PanelStyle.make(Color("496452"), Color("d2bb80")))
	_return_button.pressed.connect(func(): return_requested.emit())
	_column.add_child(_return_button)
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


func _make_icon(icon_name: String, tooltip: String) -> TextureRect:
	var icon := TextureRect.new()
	icon.texture = IconArt.texture_for(icon_name)
	icon.custom_minimum_size = Vector2(18.0, 18.0)
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.tooltip_text = tooltip
	return icon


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
	var biome_names: Array[String] = []
	for biome_variant in report.get("biomes", []):
		var biome_name := str(biome_variant).strip_edges()
		if not biome_name.is_empty():
			biome_names.append(biome_name)
	_title.text = "EXPEDIÇÃO · %s" % str(body.get("name", "corpo orbital"))
	_details.text = "%s · %d °C\n%s\nClique/E minera · F alterna perto da escada." % [str(report.get("habitability", "traje recomendado")), temperature, "Assinaturas: " + " · ".join(signatures)]
	_biome_label.text = "Biomas: " + " · ".join(biome_names) if not biome_names.is_empty() else "Biomas: não detectados"
	_biome_row.visible = bool(report.get("has_surface", false))
	_fauna_status.text = str(_game.call("_expedition_fauna_summary"))
	_factory_status.text = str(_game.call("_expedition_factory_summary"))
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
	if _panel == null or _column == null:
		return
	var viewport := get_viewport().get_visible_rect().size
	var rect := panel_rect(viewport, _column.get_combined_minimum_size().y)
	_panel.position = rect.position
	_panel.size = rect.size


static func panel_rect(viewport_size: Vector2, content_height: float) -> Rect2:
	var panel_width := minf(352.0, maxf(1.0, viewport_size.x - 16.0))
	var panel_height := minf(maxf(180.0, content_height + 24.0), maxf(1.0, viewport_size.y - 16.0))
	return Rect2(Vector2(maxf(8.0, viewport_size.x - panel_width - 10.0), 8.0), Vector2(panel_width, panel_height))
