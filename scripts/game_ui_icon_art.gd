extends RefCounted

const PanelStyle = preload("res://scripts/ui_panel_style.gd")

static func create_button(icon_name: String, tooltip: String, touch_enabled := false) -> Button:
	var button := Button.new()
	button.icon = texture_for(icon_name)
	button.tooltip_text = tooltip
	button.custom_minimum_size = Vector2(48.0, 48.0) if touch_enabled else Vector2(42.0, 42.0)
	button.focus_mode = Control.FOCUS_ALL
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	button.add_theme_constant_override("icon_max_width", 24)
	button.add_theme_color_override("font_color", Color("f6eed2"))
	button.add_theme_stylebox_override("normal", PanelStyle.make(Color("344b43"), Color("9cae83")))
	button.add_theme_stylebox_override("hover", PanelStyle.make(Color("496452"), Color("d2bb80")))
	button.add_theme_stylebox_override("pressed", PanelStyle.make(Color("806943"), Color("eed18d")))
	return button


static func texture_for(icon_name: String) -> Texture2D:
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	match icon_name:
		"backpack":
			_rect(image, 3, 5, 10, 10, Color("263c32"))
			_rect(image, 4, 6, 8, 8, Color("87b774"))
			_rect(image, 5, 3, 6, 4, Color("263c32"))
			_rect(image, 6, 4, 4, 2, Color("d9c987"))
			_rect(image, 7, 8, 2, 3, Color("f2df9a"))
		"events":
			_rect(image, 2, 3, 12, 12, Color("263c32"))
			_rect(image, 3, 5, 10, 9, Color("e1d9b9"))
			_rect(image, 3, 5, 10, 3, Color("87b774"))
			_rect(image, 5, 2, 2, 5, Color("f3d276"))
			_rect(image, 10, 2, 2, 5, Color("f3d276"))
			_rect(image, 5, 9, 2, 2, Color("527a4d"))
			_rect(image, 9, 9, 2, 2, Color("527a4d"))
		"routes":
			_rect(image, 2, 10, 4, 4, Color("263c32"))
			_rect(image, 3, 11, 2, 2, Color("f3d276"))
			_rect(image, 10, 2, 4, 4, Color("263c32"))
			_rect(image, 11, 3, 2, 2, Color("87b774"))
			_rect(image, 5, 8, 2, 2, Color("d9c987"))
			_rect(image, 7, 6, 2, 2, Color("d9c987"))
			_rect(image, 9, 4, 2, 2, Color("d9c987"))
		"help":
			_rect(image, 4, 2, 8, 3, Color("263c32"))
			_rect(image, 10, 4, 4, 4, Color("263c32"))
			_rect(image, 8, 7, 5, 3, Color("263c32"))
			_rect(image, 6, 9, 4, 4, Color("263c32"))
			_rect(image, 6, 13, 4, 2, Color("263c32"))
			_rect(image, 5, 3, 6, 1, Color("f3d276"))
			_rect(image, 11, 5, 2, 2, Color("f3d276"))
			_rect(image, 9, 8, 3, 1, Color("f3d276"))
			_rect(image, 7, 10, 2, 2, Color("f3d276"))
			_rect(image, 7, 13, 2, 1, Color("f3d276"))
		"settings":
			_rect(image, 6, 2, 4, 12, Color("263c32"))
			_rect(image, 2, 6, 12, 4, Color("263c32"))
			_rect(image, 3, 3, 3, 3, Color("263c32"))
			_rect(image, 10, 3, 3, 3, Color("263c32"))
			_rect(image, 3, 10, 3, 3, Color("263c32"))
			_rect(image, 10, 10, 3, 3, Color("263c32"))
			_rect(image, 5, 5, 6, 6, Color("a7c780"))
			_rect(image, 7, 7, 2, 2, Color("31483b"))
		"duel":
			for offset in range(7):
				_rect(image, 2 + offset, 2 + offset, 2, 2, Color("d7d1b6"))
				_rect(image, 12 - offset, 2 + offset, 2, 2, Color("87b774"))
			_rect(image, 1, 12, 5, 2, Color("263c32"))
			_rect(image, 10, 12, 5, 2, Color("263c32"))
			_rect(image, 2, 13, 3, 2, Color("f3d276"))
			_rect(image, 11, 13, 3, 2, Color("f3d276"))
		"volume":
			_rect(image, 2, 6, 4, 5, Color("263c32"))
			_rect(image, 5, 4, 4, 9, Color("263c32"))
			_rect(image, 10, 5, 2, 7, Color("87b774"))
			_rect(image, 12, 7, 2, 3, Color("f3d276"))
		"music":
			_rect(image, 5, 2, 8, 3, Color("263c32"))
			_rect(image, 10, 4, 3, 8, Color("263c32"))
			_rect(image, 4, 10, 5, 4, Color("87b774"))
			_rect(image, 9, 11, 4, 3, Color("f3d276"))
		"effects":
			_rect(image, 2, 7, 3, 3, Color("263c32"))
			_rect(image, 5, 5, 4, 7, Color("e1d9b9"))
			_rect(image, 10, 3, 2, 4, Color("f3d276"))
			_rect(image, 9, 7, 4, 3, Color("f3d276"))
			_rect(image, 11, 11, 2, 3, Color("87b774"))
		"scale":
			_rect(image, 2, 2, 5, 2, Color("263c32"))
			_rect(image, 2, 2, 2, 5, Color("263c32"))
			_rect(image, 9, 2, 5, 2, Color("263c32"))
			_rect(image, 12, 2, 2, 5, Color("263c32"))
			_rect(image, 2, 12, 5, 2, Color("87b774"))
			_rect(image, 2, 9, 2, 5, Color("87b774"))
			_rect(image, 9, 12, 5, 2, Color("f3d276"))
			_rect(image, 12, 9, 2, 5, Color("f3d276"))
		"joystick":
			_rect(image, 2, 7, 12, 7, Color("263c32"))
			_rect(image, 4, 8, 8, 4, Color("87b774"))
			_rect(image, 7, 3, 3, 6, Color("263c32"))
			_rect(image, 6, 2, 5, 4, Color("f3d276"))
		"touch_buttons":
			_rect(image, 2, 3, 5, 5, Color("263c32"))
			_rect(image, 3, 4, 3, 3, Color("87b774"))
			_rect(image, 9, 8, 5, 5, Color("263c32"))
			_rect(image, 10, 9, 3, 3, Color("f3d276"))
			_rect(image, 8, 2, 2, 4, Color("d55d4e"))
			_rect(image, 7, 3, 4, 2, Color("d55d4e"))
			_rect(image, 6, 10, 2, 4, Color("d55d4e"))
			_rect(image, 5, 11, 4, 2, Color("d55d4e"))
		"recipe":
			_rect(image, 3, 2, 10, 12, Color("263c32"))
			_rect(image, 4, 3, 8, 10, Color("e1d9b9"))
			_rect(image, 5, 5, 6, 1, Color("87b774"))
			_rect(image, 5, 8, 4, 1, Color("6e4c38"))
			_rect(image, 5, 10, 6, 1, Color("d55d4e"))
		"reset":
			_rect(image, 4, 2, 8, 2, Color("263c32"))
			_rect(image, 2, 4, 3, 5, Color("263c32"))
			_rect(image, 4, 10, 7, 3, Color("87b774"))
			_rect(image, 10, 8, 3, 4, Color("87b774"))
			_rect(image, 9, 3, 3, 5, Color("f3d276"))
		"thermometer":
			_rect(image, 6, 2, 4, 9, Color("263c32"))
			_rect(image, 7, 4, 2, 7, Color("d55d4e"))
			_rect(image, 4, 9, 8, 6, Color("263c32"))
			_rect(image, 6, 11, 4, 3, Color("f3d276"))
		"biomes":
			_rect(image, 2, 9, 12, 5, Color("263c32"))
			_rect(image, 3, 8, 4, 4, Color("87b774"))
			_rect(image, 7, 5, 4, 7, Color("87b774"))
			_rect(image, 10, 7, 4, 5, Color("f3d276"))
		"factory":
			_rect(image, 2, 7, 12, 7, Color("263c32"))
			_rect(image, 3, 8, 10, 5, Color("87b774"))
			_rect(image, 3, 4, 3, 4, Color("e1d9b9"))
			_rect(image, 8, 2, 3, 6, Color("f3d276"))
			_rect(image, 4, 9, 2, 2, Color("263c32"))
			_rect(image, 8, 9, 2, 2, Color("263c32"))
			_rect(image, 11, 9, 1, 2, Color("263c32"))
		"close":
			for index in range(4, 12):
				_rect(image, index, index, 2, 2, Color("f3d276"))
				_rect(image, 14 - index, index, 2, 2, Color("f3d276"))
		"leap":
			_rect(image, 2, 10, 5, 3, Color("263c32"))
			_rect(image, 3, 8, 5, 3, Color("87b774"))
			_rect(image, 6, 6, 3, 3, Color("f3d276"))
			_rect(image, 8, 4, 3, 3, Color("f3d276"))
			_rect(image, 10, 2, 3, 3, Color("f3d276"))
			_rect(image, 11, 8, 3, 2, Color("87b774"))
		"attack":
			for index in range(8):
				_rect(image, 3 + index, 10 - index, 3, 3, Color("263c32"))
				_rect(image, 4 + index, 10 - index, 1, 2, Color("e1d9b9"))
			_rect(image, 1, 12, 6, 2, Color("263c32"))
			_rect(image, 2, 12, 4, 1, Color("f3d276"))
		"interact":
			_rect(image, 2, 2, 12, 10, Color("263c32"))
			_rect(image, 3, 3, 10, 8, Color("e1d9b9"))
			_rect(image, 4, 5, 2, 2, Color("527a4d"))
			_rect(image, 7, 5, 2, 2, Color("527a4d"))
			_rect(image, 10, 5, 2, 2, Color("527a4d"))
			_rect(image, 4, 10, 3, 4, Color("263c32"))
		"dodge":
			_rect(image, 2, 4, 7, 5, Color("263c32"))
			_rect(image, 3, 5, 5, 3, Color("87b774"))
			_rect(image, 7, 7, 3, 2, Color("f3d276"))
			_rect(image, 6, 9, 8, 5, Color("263c32"))
			_rect(image, 7, 10, 6, 3, Color("e1d9b9"))
			_rect(image, 8, 8, 2, 2, Color("f3d276"))
		"skill":
			_rect(image, 7, 1, 2, 4, Color("f3d276"))
			_rect(image, 7, 11, 2, 4, Color("f3d276"))
			_rect(image, 1, 7, 4, 2, Color("f3d276"))
			_rect(image, 11, 7, 4, 2, Color("f3d276"))
			_rect(image, 5, 5, 6, 6, Color("263c32"))
			_rect(image, 6, 6, 4, 4, Color("87b774"))
			_rect(image, 7, 7, 2, 2, Color("fff0b1"))
		"cave":
			_rect(image, 2, 3, 12, 12, Color("8b9a84"))
			_rect(image, 4, 2, 8, 2, Color("8b9a84"))
			_rect(image, 5, 6, 6, 9, Color("263c32"))
			_rect(image, 6, 11, 4, 1, Color("f3d276"))
			_rect(image, 7, 8, 3, 1, Color("87b774"))
		"eat":
			_rect(image, 3, 5, 10, 9, Color("263c32"))
			_rect(image, 4, 6, 8, 7, Color("d55d4e"))
			_rect(image, 7, 3, 2, 3, Color("6e4c38"))
			_rect(image, 8, 3, 5, 3, Color("87b774"))
			_rect(image, 5, 7, 2, 2, Color("f3a06c"))
		"drill":
			_rect(image, 2, 11, 12, 4, Color("263c32"))
			_rect(image, 4, 5, 8, 7, Color("8b9a84"))
			_rect(image, 6, 2, 4, 4, Color("263c32"))
			_rect(image, 7, 3, 2, 6, Color("f3d276"))
			_rect(image, 5, 12, 2, 2, Color("87b774"))
			_rect(image, 9, 12, 2, 2, Color("87b774"))
		"belt":
			_rect(image, 1, 5, 14, 7, Color("263c32"))
			_rect(image, 2, 6, 12, 5, Color("8b9a84"))
			_rect(image, 4, 7, 2, 3, Color("f3d276"))
			_rect(image, 7, 7, 2, 3, Color("f3d276"))
			_rect(image, 10, 7, 2, 3, Color("f3d276"))
		"smelter":
			_rect(image, 2, 5, 12, 10, Color("263c32"))
			_rect(image, 3, 6, 10, 8, Color("8b9a84"))
			_rect(image, 5, 9, 6, 5, Color("263c32"))
			_rect(image, 7, 7, 2, 5, Color("f3d276"))
			_rect(image, 6, 2, 4, 4, Color("d55d4e"))
		"advanced_drill":
			_rect(image, 2, 11, 12, 4, Color("263c32"))
			_rect(image, 4, 5, 8, 7, Color("8b9a84"))
			_rect(image, 6, 2, 4, 4, Color("263c32"))
			_rect(image, 7, 3, 2, 6, Color("f3d276"))
			_rect(image, 11, 2, 3, 4, Color("f3d276"))
			_rect(image, 10, 3, 2, 3, Color("fff0b1"))
		"wall":
			_rect(image, 2, 2, 12, 12, Color("263c32"))
			_rect(image, 3, 3, 10, 10, Color("8b9a84"))
			_rect(image, 3, 6, 10, 1, Color("263c32"))
			_rect(image, 3, 10, 10, 1, Color("263c32"))
			_rect(image, 7, 3, 1, 3, Color("263c32"))
			_rect(image, 5, 7, 1, 3, Color("263c32"))
			_rect(image, 10, 7, 1, 3, Color("263c32"))
		"watchtower":
			_rect(image, 3, 3, 10, 4, Color("263c32"))
			_rect(image, 4, 4, 8, 2, Color("f3d276"))
			_rect(image, 5, 7, 6, 7, Color("8b9a84"))
			_rect(image, 7, 8, 2, 4, Color("263c32"))
			_rect(image, 6, 12, 4, 2, Color("263c32"))
		"settlement_beacon":
			_rect(image, 6, 6, 4, 8, Color("263c32"))
			_rect(image, 7, 7, 2, 6, Color("87b774"))
			_rect(image, 6, 3, 4, 3, Color("f3d276"))
			_rect(image, 3, 4, 2, 3, Color("f3d276"))
			_rect(image, 11, 4, 2, 3, Color("f3d276"))
		"residential_house":
			_rect(image, 2, 6, 12, 8, Color("263c32"))
			_rect(image, 4, 7, 8, 6, Color("87b774"))
			_rect(image, 1, 6, 14, 3, Color("d55d4e"))
			_rect(image, 7, 10, 3, 4, Color("6e4c38"))
		"rover":
			_rect(image, 2, 6, 12, 7, Color("263c32"))
			_rect(image, 4, 4, 7, 4, Color("87b774"))
			_rect(image, 3, 11, 3, 3, Color("263c32"))
			_rect(image, 10, 11, 3, 3, Color("263c32"))
			_rect(image, 5, 5, 2, 2, Color("e1d9b9"))
		"farm_plot":
			_rect(image, 2, 9, 12, 5, Color("6e4c38"))
			_rect(image, 4, 5, 2, 5, Color("263c32"))
			_rect(image, 7, 3, 2, 7, Color("87b774"))
			_rect(image, 10, 5, 2, 5, Color("263c32"))
			_rect(image, 3, 4, 4, 3, Color("87b774"))
			_rect(image, 8, 2, 4, 3, Color("f3d276"))
		"pumpjack":
			_rect(image, 7, 3, 2, 11, Color("263c32"))
			_rect(image, 2, 4, 12, 3, Color("d55d4e"))
			_rect(image, 4, 7, 2, 6, Color("8b9a84"))
			_rect(image, 10, 7, 2, 6, Color("8b9a84"))
			_rect(image, 5, 12, 6, 2, Color("263c32"))
		"cooler":
			_rect(image, 7, 1, 2, 14, Color("e1d9b9"))
			_rect(image, 1, 7, 14, 2, Color("e1d9b9"))
			_rect(image, 4, 3, 2, 2, Color("87b774"))
			_rect(image, 10, 3, 2, 2, Color("87b774"))
			_rect(image, 4, 11, 2, 2, Color("87b774"))
			_rect(image, 10, 11, 2, 2, Color("87b774"))
		"shop":
			_rect(image, 2, 6, 12, 8, Color("263c32"))
			_rect(image, 4, 8, 8, 5, Color("87b774"))
			_rect(image, 1, 3, 14, 4, Color("d55d4e"))
			_rect(image, 4, 3, 3, 4, Color("f3d276"))
			_rect(image, 10, 8, 2, 3, Color("263c32"))
		"crew":
			_rect(image, 2, 8, 5, 6, Color("263c32"))
			_rect(image, 3, 9, 3, 4, Color("87b774"))
			_rect(image, 3, 3, 4, 5, Color("263c32"))
			_rect(image, 4, 4, 2, 3, Color("f3d276"))
			_rect(image, 8, 8, 6, 6, Color("263c32"))
			_rect(image, 9, 9, 4, 4, Color("e1d9b9"))
			_rect(image, 9, 3, 4, 5, Color("263c32"))
			_rect(image, 10, 4, 2, 3, Color("f3d276"))
		"companion":
			_rect(image, 2, 8, 5, 6, Color("263c32"))
			_rect(image, 3, 9, 3, 4, Color("83d05d"))
			_rect(image, 3, 4, 6, 5, Color("263c32"))
			_rect(image, 4, 5, 4, 3, Color("f3d276"))
			_rect(image, 9, 7, 5, 7, Color("263c32"))
			_rect(image, 10, 8, 3, 4, Color("68c5bd"))
			_rect(image, 11, 4, 3, 3, Color("f3d276"))
		"trade":
			_rect(image, 2, 4, 9, 3, Color("87b774"))
			_rect(image, 9, 2, 4, 7, Color("87b774"))
			_rect(image, 5, 9, 9, 3, Color("f3d276"))
			_rect(image, 3, 7, 4, 7, Color("f3d276"))
		"investigate":
			_rect(image, 2, 2, 9, 9, Color("263c32"))
			_rect(image, 3, 3, 7, 7, Color("e1d9b9"))
			_rect(image, 5, 5, 3, 3, Color("87b774"))
			_rect(image, 10, 10, 4, 4, Color("263c32"))
			_rect(image, 11, 11, 2, 2, Color("f3d276"))
	return ImageTexture.create_from_image(image)


static func short_label(icon_name: String) -> String:
	return str({"drill": "Mina", "belt": "Esteira", "smelter": "Forja", "advanced_drill": "Mina+", "wall": "Muro", "watchtower": "Torre", "settlement_beacon": "Marco", "residential_house": "Casa", "rover": "Rover", "farm_plot": "Horta", "pumpjack": "Bomba", "cooler": "Frio"}.get(icon_name, icon_name))


static func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	image.fill_rect(Rect2i(x, y, width, height), color)
