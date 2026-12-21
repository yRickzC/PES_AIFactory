extends RefCounted

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const IconArt = preload("res://scripts/game_ui_icon_art.gd")


static func create(root: Control, toggle_callback: Callable, touch_enabled := false, pvp_callback := Callable()) -> Dictionary:
	var button := IconArt.create_button("help", "Ajuda", touch_enabled)
	button.pressed.connect(toggle_callback)
	root.add_child(button)
	var panel := PanelContainer.new()
	panel.visible = false
	var panel_style := PanelStyle.make(Color("1d2a2b", 0.98), Color("d2bb80"))
	panel_style.set_content_margin_all(4.0)
	panel.add_theme_stylebox_override("panel", panel_style)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4 if touch_enabled else 7)
	panel.add_child(column)
	var title := Label.new()
	title.text = "COMO JOGAR"
	title.add_theme_color_override("font_color", Color("f0d69c"))
	title.add_theme_font_size_override("font_size", 18 if touch_enabled else 18)
	var pvp_button: Button
	var close := IconArt.create_button("close", "Voltar ao jogo", touch_enabled)
	if touch_enabled:
		var header := HBoxContainer.new()
		header.add_theme_constant_override("separation", 4)
		header.add_child(title)
		var spacer := Control.new()
		spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header.add_child(spacer)
		if pvp_callback.is_valid():
			pvp_button = IconArt.create_button("duel", "Sala PvP", true)
			pvp_button.text = "PvP"
			pvp_button.custom_minimum_size = Vector2(72.0, 44.0)
			pvp_button.add_theme_constant_override("icon_max_width", 20)
			for state in ["normal", "hover", "pressed"]:
				var pvp_style := PanelStyle.make(Color("344b43"), Color("9cae83"))
				pvp_style.set_content_margin_all(3.0)
				pvp_button.add_theme_stylebox_override(state, pvp_style)
			pvp_button.pressed.connect(func():
				toggle_callback.call()
				pvp_callback.call()
			)
			header.add_child(pvp_button)
		close.text = ""
		close.custom_minimum_size = Vector2(44.0, 44.0)
		close.add_theme_constant_override("icon_max_width", 20)
		for state in ["normal", "hover", "pressed"]:
			var close_style := PanelStyle.make(Color("344b43"), Color("9cae83"))
			close_style.set_content_margin_all(3.0)
			close.add_theme_stylebox_override(state, close_style)
		close.pressed.connect(toggle_callback)
		header.add_child(close)
		column.add_child(header)
	else:
		column.add_child(title)
	var guide := GridContainer.new()
	guide.columns = 2
	guide.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guide.add_theme_constant_override("h_separation", 6)
	guide.add_theme_constant_override("v_separation", 1 if touch_enabled else 3)
	column.add_child(guide)
	for entry in _guide_entries(touch_enabled):
		guide.add_child(_guide_card(entry, touch_enabled))
	if not touch_enabled:
		close.text = "Voltar ao jogo"
		close.add_theme_constant_override("icon_max_width", 18)
		close.custom_minimum_size = Vector2(0.0, 36.0)
		for state in ["normal", "hover", "pressed"]:
			var close_style := PanelStyle.make(Color("344b43"), Color("9cae83"))
			close_style.set_content_margin_all(4.0)
			close.add_theme_stylebox_override(state, close_style)
		close.pressed.connect(toggle_callback)
		column.add_child(close)
	return {"button": button, "panel": panel, "pvp_button": pvp_button}


static func _guide_entries(touch_enabled: bool) -> Array[Dictionary]:
	if touch_enabled:
		return [
			{"icon": "joystick", "label": "MOVER", "tooltip": "Mover com o joystick"},
			{"icon": "interact", "label": "COLHER", "tooltip": "Toque em um recurso para colher"},
			{"icon": "factory", "label": "CONSTRUIR", "tooltip": "Toque no terreno e escolha na barra"},
			{"icon": "backpack", "label": "MOCHILA", "tooltip": "Abrir, arrastar e equipar itens"},
			{"icon": "attack", "label": "COMBATE", "tooltip": "Atacar, esquivar e usar habilidades"},
			{"icon": "leap", "label": "SALTO", "tooltip": "Usar o amuleto de salto"},
			{"icon": "routes", "label": "ROTAS", "tooltip": "Abrir mapa e rotas de navegação"},
			{"icon": "events", "label": "EVENTOS", "tooltip": "Abrir eventos e avisos do mundo"},
			{"icon": "settings", "label": "AJUSTES", "tooltip": "Volume, escala da interface e botões"},
			{"icon": "help", "label": "AJUDA", "tooltip": "Mostrar este guia de controles"},
		]
	return [
		{"icon": "joystick", "label": "MOVER · WASD"},
		{"icon": "interact", "label": "COLHER · clique"},
		{"icon": "factory", "label": "CONSTRUIR · barra"},
		{"icon": "backpack", "label": "MOCHILA · itens"},
		{"icon": "attack", "label": "COMBATE · ações"},
		{"icon": "leap", "label": "SALTO · Alt"},
		{"icon": "routes", "label": "ROTAS · N/nave", "tooltip": "Tecla N após lançar ou recuperar uma nave"},
		{"icon": "settings", "label": "AJUSTES · som/escala"},
	]


static func _guide_card(entry: Dictionary, touch_enabled: bool) -> PanelContainer:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0.0, 32.0 if touch_enabled else 38.0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var card_style := PanelStyle.make(Color("293c33"), Color("789063"))
	card_style.set_content_margin_all(2.0)
	card.add_theme_stylebox_override("panel", card_style)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	card.add_child(row)
	var icon := TextureRect.new()
	icon.texture = IconArt.texture_for(str(entry["icon"]))
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(24.0, 24.0) if touch_enabled else Vector2(20.0, 20.0)
	row.add_child(icon)
	var label := Label.new()
	label.text = str(entry["label"])
	label.add_theme_color_override("font_color", Color("f0d69c"))
	label.add_theme_font_size_override("font_size", 14 if touch_enabled else 13)
	label.clip_text = true
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.tooltip_text = str(entry.get("tooltip", entry["label"]))
	row.add_child(label)
	return card


static func update_button(button: Button, is_open: bool) -> void:
	button.icon = IconArt.texture_for("close" if is_open else "help")
	button.tooltip_text = "Fechar ajuda" if is_open else "Ajuda"
