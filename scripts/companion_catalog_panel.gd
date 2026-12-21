extends Control

signal open_requested
signal close_requested

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const IconArt = preload("res://scripts/game_ui_icon_art.gd")
const ActorArt = preload("res://scripts/pixel_actor_art.gd")

var _game: Node
var _ui_owner: Node
var _touch_enabled := false
var _button: Button
var _panel: PanelContainer
var _count_label: Label
var _grid: GridContainer
var _scroll: ScrollContainer
var _empty_state: VBoxContainer
var _last_signature := "__unbuilt__"


func setup(game: Node, ui_owner: Node, touch_enabled: bool) -> void:
	_game = game
	_ui_owner = ui_owner
	_touch_enabled = touch_enabled
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_button()
	_build_panel()


func button() -> Button:
	return _button


func panel() -> PanelContainer:
	return _panel


func is_open() -> bool:
	return _panel != null and _panel.visible


func open() -> void:
	_panel.visible = true
	refresh(_game)
	move_child(_panel, get_child_count() - 1)


func close() -> void:
	if _panel != null:
		_panel.visible = false


func refresh(game: Node) -> void:
	_game = game
	if not is_open():
		return
	var signature := _catalog_signature()
	if signature != _last_signature:
		_last_signature = signature
		_rebuild_cards()
	_count_label.text = "%d" % _catalog_rows().size()


func _build_button() -> void:
	_button = IconArt.create_button("companion", "Companheiros", _touch_enabled)
	_button.pressed.connect(func(): open_requested.emit())
	add_child(_button)


func _build_panel() -> void:
	_panel = PanelContainer.new()
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_panel.add_theme_stylebox_override("panel", PanelStyle.make(Color("24352d"), Color("c6b568")))
	_panel.visible = false
	add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	_panel.add_child(column)
	_build_header(column)
	var rule := HSeparator.new()
	rule.add_theme_color_override("separator", Color("849b70"))
	column.add_child(rule)
	_count_label = _make_label("0", 11, Color("d6dfc3"))
	column.add_child(_count_label)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	column.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	_scroll.add_child(_grid)
	_empty_state = _build_empty_state()
	column.add_child(_empty_state)
	_panel.resized.connect(_update_grid_layout)


func _build_header(parent: VBoxContainer) -> void:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	parent.add_child(header)
	var title := _make_label("Companheiros", 19, Color("fff0c8"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close_button := IconArt.create_button("close", "Fechar catálogo", _touch_enabled)
	close_button.pressed.connect(func(): close_requested.emit())
	header.add_child(close_button)


func _build_empty_state() -> VBoxContainer:
	var empty := VBoxContainer.new()
	empty.add_theme_constant_override("separation", 7)
	empty.alignment = BoxContainer.ALIGNMENT_CENTER
	var icon := TextureRect.new()
	icon.texture = IconArt.texture_for("companion")
	icon.custom_minimum_size = Vector2(48.0, 48.0)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	empty.add_child(icon)
	var title := _make_label("Catálogo vazio", 15, Color("fff0c8"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty.add_child(title)
	var hint := _make_label("Use um bio-selo perto de uma criatura para registrá-la.", 12, Color("d6dfc3"))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	empty.add_child(hint)
	return empty


func _catalog_rows() -> Array:
	var value: Variant = _game.get("creature_catalog")
	return value if value is Array else []


func _catalog_signature() -> String:
	var parts := PackedStringArray([str(_game.get("selected_companion_id"))])
	for row_variant in _catalog_rows():
		if not row_variant is Dictionary:
			continue
		var creature: Dictionary = row_variant
		parts.append("%s:%s:%s:%s:%s:%s:%s:%s" % [
			str(creature.get("id", "")), str(creature.get("name", "")),
			str(creature.get("health", 0)), str(creature.get("max_health", 1)),
			str(creature.get("bond_xp", 0)), str(creature.get("evolution_stage", 0)),
			str(creature.get("ability_unlocked", false)), str(creature.get("bond_charm_equipped", false))
		])
	return "|".join(parts)


func _rebuild_cards() -> void:
	for child in _grid.get_children():
		child.hide()
		child.queue_free()
	var rows := _catalog_rows()
	_empty_state.visible = rows.is_empty()
	_scroll.visible = not rows.is_empty()
	for creature_variant in rows:
		if creature_variant is Dictionary:
			_grid.add_child(_make_card(creature_variant))
	_update_grid_layout()


func _make_card(creature: Dictionary) -> Button:
	var creature_id := str(creature.get("id", ""))
	var selected := creature_id == str(_game.get("selected_companion_id"))
	var card := Button.new()
	card.text = ""
	card.focus_mode = Control.FOCUS_NONE
	card.mouse_filter = Control.MOUSE_FILTER_STOP
	card.set_meta("creature_id", creature_id)
	card.set_meta("origin_body_id", str(creature.get("origin_body_id", "home_world")))
	var background := Color("40573f") if selected else Color("2d4037")
	var border := Color("f4d47a") if selected else Color("718a69")
	card.add_theme_stylebox_override("normal", PanelStyle.make(background, border))
	card.add_theme_stylebox_override("hover", PanelStyle.make(Color("536747"), Color("e4c76b")))
	card.add_theme_stylebox_override("pressed", PanelStyle.make(Color("675b3c"), Color("f4d47a")))
	card.pressed.connect(func(): _select_companion(creature_id, str(creature.get("name", "Criatura"))))
	var content := VBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.offset_left = 7.0
	content.offset_top = 6.0
	content.offset_right = -7.0
	content.offset_bottom = -6.0
	content.add_theme_constant_override("separation", 4)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(content)
	content.add_child(_card_heading(creature))
	var health := _make_label("♥ %d / %d" % [int(creature.get("health", 0)), int(creature.get("max_health", 1))], 11, Color("e7e9d5"))
	content.add_child(health)
	var health_bar := ProgressBar.new()
	health_bar.custom_minimum_size.y = 8.0
	health_bar.max_value = maxf(1.0, float(creature.get("max_health", 1)))
	health_bar.value = clampf(float(creature.get("health", 0)), 0.0, health_bar.max_value)
	health_bar.show_percentage = false
	health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(health_bar)
	var habitat := str(creature.get("habitat_biome", ""))
	var affinity := str(creature.get("affinity", _game.call("_creature_affinity", str(creature.get("template", "grazer")))))
	content.add_child(_make_label("%s · %s" % [_habitat_name(habitat), affinity.capitalize()], 10, Color("cbd6b7")))
	var origin := _origin_body_label(str(creature.get("origin_body_id", "home_world")))
	content.add_child(_make_label("✦ %s" % origin, 9, Color("a6c2a2")))
	var ability := str(creature.get("ability_name", "Habilidade")) if bool(creature.get("ability_unlocked", false)) else "Vínculo %d / 2" % int(creature.get("bond_xp", 0))
	var marks := "★ " if selected else ""
	if int(creature.get("evolution_stage", 0)) > 0:
		marks += "Evoluída · "
	if bool(creature.get("bond_charm_equipped", false)):
		marks += "Amuleto · "
	content.add_child(_make_label(marks + ability, 10, Color("f0d688")))
	return card


func _origin_body_label(body_id: String) -> String:
	var labels := {
		"home_world": "Mundo natal", "moon_orbit": "Lua", "dry_orbit": "Árido",
		"ice_orbit": "Gélido", "temperate_orbit": "Temperado", "g2_moon_orbit": "Lua II",
		"g2_dry_orbit": "Árido II", "g2_ice_orbit": "Gélido II", "g2_temperate_orbit": "Temperado II",
	}
	if labels.has(body_id):
		return str(labels[body_id])
	return body_id.replace("_orbit", "").replace("_", " ").capitalize() if not body_id.is_empty() else "Origem desconhecida"


func _card_heading(creature: Dictionary) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(48.0, 48.0)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.texture = ActorArt.creature_texture(str(creature.get("template", "grazer")), int(creature.get("color_index", 0)), int(creature.get("species_seed", 0)))
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(portrait)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 2)
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(details)
	var name_label := _make_label(str(creature.get("name", "Criatura")), 13, Color("fff0c8"))
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(name_label)
	var level := int(_game.call("_creature_level", creature))
	details.add_child(_make_label("Nv. %d" % level, 11, Color("d6dfc3")))
	return row


func _select_companion(creature_id: String, creature_name: String) -> void:
	_game.set("selected_companion_id", creature_id)
	_game.set("status_message", "Companheiro selecionado: %s." % creature_name)
	_game.queue_redraw()
	_last_signature = ""
	refresh(_game)
	if _ui_owner != null:
		_ui_owner.call("refresh", _game)


func _update_grid_layout() -> void:
	if _grid == null or _panel == null:
		return
	var available := maxf(150.0, _panel.size.x - 44.0)
	var columns := 3 if available >= 680.0 else 2 if available >= 360.0 else 1
	_grid.columns = columns
	var card_width := clampf((available - float(columns - 1) * 8.0) / float(columns), 142.0, 210.0)
	for card in _grid.get_children():
		if card is Control:
			card.custom_minimum_size = Vector2(card_width, 170.0)


func _habitat_name(habitat: String) -> String:
	return {
		"forest": "Floresta", "highlands": "Altos", "desert": "Deserto",
		"volcanic": "Vulcânico", "frozen": "Gelo"
	}.get(habitat, "Habitat —")


func _make_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
