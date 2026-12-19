extends RefCounted


static func make(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(3)
	style.set_corner_radius_all(0)
	style.shadow_color = Color("17221d", 0.36)
	style.shadow_size = 3
	style.shadow_offset = Vector2(2.0, 3.0)
	style.set_content_margin_all(10.0)
	return style
