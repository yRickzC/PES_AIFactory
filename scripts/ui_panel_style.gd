extends RefCounted


static func make(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(4)
	style.set_corner_radius_all(0)
	style.shadow_color = Color("17221d", 0.52)
	style.shadow_size = 5
	style.shadow_offset = Vector2(3.0, 4.0)
	style.set_content_margin_all(12.0)
	return style
