extends RefCounted

static var _cache: Dictionary = {}


static func texture_for_slot(slot_key: String) -> Texture2D:
	if _cache.has(slot_key):
		return _cache[slot_key]
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	match slot_key:
		"head": _draw_head(image)
		"chest": _draw_chest(image)
		"legs": _draw_legs(image)
		"accessory_1": _draw_accessory(image, Color("87b774"))
		"accessory_2": _draw_accessory(image, Color("f3d276"))
		"accessory_3": _draw_accessory(image, Color("d97862"))
		_: return null
	var texture := ImageTexture.create_from_image(image)
	_cache[slot_key] = texture
	return texture


static func _draw_head(image: Image) -> void:
	_rect(image, 3, 3, 10, 2, Color("263c32"))
	_rect(image, 2, 5, 12, 6, Color("263c32"))
	_rect(image, 4, 4, 8, 5, Color("87b774"))
	_rect(image, 5, 6, 6, 2, Color("e1d9b9"))
	_rect(image, 1, 10, 14, 2, Color("263c32"))
	_rect(image, 6, 12, 4, 2, Color("263c32"))


static func _draw_chest(image: Image) -> void:
	_rect(image, 2, 4, 12, 3, Color("263c32"))
	_rect(image, 3, 6, 10, 8, Color("263c32"))
	_rect(image, 4, 5, 8, 7, Color("87b774"))
	_rect(image, 1, 6, 3, 5, Color("263c32"))
	_rect(image, 12, 6, 3, 5, Color("263c32"))
	_rect(image, 7, 6, 2, 6, Color("f3d276"))


static func _draw_legs(image: Image) -> void:
	_rect(image, 3, 2, 10, 3, Color("263c32"))
	_rect(image, 4, 4, 3, 7, Color("87b774"))
	_rect(image, 9, 4, 3, 7, Color("87b774"))
	_rect(image, 3, 10, 5, 4, Color("263c32"))
	_rect(image, 8, 10, 5, 4, Color("263c32"))
	_rect(image, 4, 11, 3, 1, Color("f3d276"))
	_rect(image, 9, 11, 3, 1, Color("f3d276"))


static func _draw_accessory(image: Image, gem_color: Color) -> void:
	_rect(image, 6, 1, 4, 2, Color("263c32"))
	_rect(image, 4, 3, 8, 2, Color("526556"))
	_rect(image, 3, 5, 10, 7, Color("263c32"))
	_rect(image, 5, 6, 6, 5, gem_color)
	_rect(image, 6, 7, 2, 2, Color("fff2cf"))
	_rect(image, 5, 12, 6, 2, Color("526556"))


static func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(y, y + height):
		for px in range(x, x + width):
			image.set_pixel(px, py, color)
