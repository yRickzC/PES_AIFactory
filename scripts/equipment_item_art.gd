extends RefCounted

const PixelArt = preload("res://scripts/pixel_art.gd")
static var _cache: Dictionary = {}


static func texture_for(item_id: String) -> Texture2D:
	if _cache.has(item_id):
		return _cache[item_id]
	if not ["field_boots", "guard_brooch"].has(item_id):
		return PixelArt.inventory_texture(item_id)
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	if item_id == "field_boots":
		_draw_boots(image)
	else:
		_draw_brooch(image)
	var texture := ImageTexture.create_from_image(image)
	_cache[item_id] = texture
	return texture


static func _draw_boots(image: Image) -> void:
	_rect(image, 2, 2, 5, 8, Color("302e36"))
	_rect(image, 9, 4, 5, 7, Color("302e36"))
	_rect(image, 3, 3, 3, 6, Color("547f5b"))
	_rect(image, 10, 5, 3, 5, Color("75a75d"))
	_rect(image, 2, 9, 6, 4, Color("7e563e"))
	_rect(image, 8, 10, 6, 3, Color("a16c45"))
	_rect(image, 3, 12, 5, 2, Color("f2cf7e"))
	_rect(image, 9, 12, 5, 2, Color("f2cf7e"))
	_rect(image, 4, 5, 2, 1, Color("b9d98b"))
	_rect(image, 11, 6, 2, 1, Color("d9e69e"))


static func _draw_brooch(image: Image) -> void:
	_rect(image, 5, 2, 6, 2, Color("302e36"))
	_rect(image, 3, 4, 10, 2, Color("302e36"))
	_rect(image, 2, 6, 12, 4, Color("302e36"))
	_rect(image, 3, 10, 10, 2, Color("302e36"))
	_rect(image, 5, 12, 6, 2, Color("302e36"))
	_rect(image, 5, 4, 6, 2, Color("c49a55"))
	_rect(image, 4, 6, 8, 4, Color("f2d06e"))
	_rect(image, 5, 10, 6, 2, Color("c49a55"))
	_rect(image, 7, 5, 2, 6, Color("fff0ad"))
	_rect(image, 5, 7, 6, 2, Color("fff0ad"))
	_rect(image, 7, 7, 2, 2, Color("8ac7a0"))


static func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(y, y + height):
		for px in range(x, x + width):
			image.set_pixel(px, py, color)
