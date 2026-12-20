extends RefCounted

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const IconArt = preload("res://scripts/game_ui_icon_art.gd")


static func create(root: Control, toggle_callback: Callable, touch_enabled := false) -> Dictionary:
	var button := IconArt.create_button("help", "Ajuda", touch_enabled)
	button.pressed.connect(toggle_callback)
	root.add_child(button)
	var panel := PanelContainer.new()
	panel.visible = false
	panel.add_theme_stylebox_override("panel", PanelStyle.make(Color("1d2a2b", 0.98), Color("d2bb80")))
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7 if touch_enabled else 8)
	panel.add_child(column)
	var title := Label.new()
	title.text = "COMO JOGAR"
	title.add_theme_color_override("font_color", Color("f0d69c"))
	title.add_theme_font_size_override("font_size", 18)
	column.add_child(title)
	var guide := GridContainer.new()
	guide.columns = 2
	guide.add_theme_constant_override("h_separation", 6)
	guide.add_theme_constant_override("v_separation", 5)
	column.add_child(guide)
	for entry in _guide_entries(touch_enabled):
		guide.add_child(_guide_card(entry, touch_enabled))
	var close := IconArt.create_button("close", "Voltar ao jogo", touch_enabled)
	close.text = "Voltar" if touch_enabled else "Voltar ao jogo"
	close.add_theme_constant_override("icon_max_width", 20 if touch_enabled else 18)
	close.custom_minimum_size = Vector2(0.0, 44.0 if touch_enabled else 36.0)
	close.pressed.connect(toggle_callback)
	column.add_child(close)
	return {"button": button, "panel": panel}


static func _guide_entries(touch_enabled: bool) -> Array[Dictionary]:
	if touch_enabled:
		return [
			{"icon": "joystick", "title": "MOVER", "hint": "WASD / stick"},
			{"icon": "interact", "title": "COLHER", "hint": "Toque recurso"},
			{"icon": "factory", "title": "CONSTRUIR", "hint": "Barra / chão"},
			{"icon": "backpack", "title": "MOCHILA", "hint": "Itens / receita"},
			{"icon": "attack", "title": "COMBATE", "hint": "Ataque / esquiva"},
			{"icon": "leap", "title": "SALTO", "hint": "Alt / amuleto"},
			{"icon": "routes", "title": "ROTAS", "hint": "Ícone / N"},
			{"icon": "settings", "title": "AJUSTES", "hint": "Som / tamanho"},
		]
	return [
		{"icon": "joystick", "title": "MOVER", "hint": "WASD"},
		{"icon": "interact", "title": "COLHER", "hint": "Clique recurso"},
		{"icon": "factory", "title": "CONSTRUIR", "hint": "Barra / clique chão"},
		{"icon": "backpack", "title": "MOCHILA", "hint": "Itens / receitas"},
		{"icon": "attack", "title": "COMBATE", "hint": "Ataque / esquiva"},
		{"icon": "leap", "title": "SALTO", "hint": "Alt / amuleto"},
		{"icon": "routes", "title": "ROTAS", "hint": "N / após nave"},
		{"icon": "settings", "title": "AJUSTES", "hint": "Volume / controles"},
	]


static func _guide_card(entry: Dictionary, touch_enabled: bool) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0.0, 36.0 if touch_enabled else 40.0)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var card_style := PanelStyle.make(Color("293c33"), Color("789063"))
	card_style.set_content_margin_all(4.0)
	card.add_theme_stylebox_override("panel", card_style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	card.add_child(row)
	var icon := TextureRect.new()
	icon.texture = IconArt.texture_for(str(entry["icon"]))
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(24.0, 24.0) if touch_enabled else Vector2(22.0, 22.0)
	row.add_child(icon)
	var labels := VBoxContainer.new()
	labels.add_theme_constant_override("separation", 0)
	labels.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(labels)
	var title := Label.new()
	title.text = str(entry["title"])
	title.add_theme_color_override("font_color", Color("f0d69c"))
	title.add_theme_font_size_override("font_size", 13 if touch_enabled else 14)
	labels.add_child(title)
	var hint := Label.new()
	hint.text = str(entry["hint"])
	hint.add_theme_color_override("font_color", Color("e3e5cf"))
	hint.add_theme_font_size_override("font_size", 11 if touch_enabled else 12)
	hint.autowrap_mode = TextServer.AUTOWRAP_OFF
	hint.clip_text = true
	labels.add_child(hint)
	return card


static func update_button(button: Button, is_open: bool) -> void:
	button.icon = IconArt.texture_for("close" if is_open else "help")
	button.tooltip_text = "Fechar ajuda" if is_open else "Ajuda"
