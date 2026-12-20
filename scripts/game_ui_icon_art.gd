extends RefCounted

const PanelStyle = preload("res://scripts/ui_panel_style.gd")

static func create_button(icon_name: String, tooltip: String, touch_enabled := false) -> Button:
	var button := Button.new()
	button.icon = texture_for(icon_name)
	button.tooltip_text = tooltip
	button.custom_minimum_size = Vector2(40.0, 42.0) if touch_enabled else Vector2(42.0, 42.0)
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
	return ImageTexture.create_from_image(image)


static func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	image.fill_rect(Rect2i(x, y, width, height), color)
