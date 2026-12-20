extends RefCounted

static var _cache: Dictionary = {}


static func texture_for(item_id: String) -> Texture2D:
	if _cache.has(item_id):
		return _cache[item_id]
	var image := Image.create(16, 20, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	_draw_hammer(image)
	var texture := ImageTexture.create_from_image(image)
	_cache[item_id] = texture
	return texture


static func _draw_hammer(image: Image) -> void:
	_rect(image, 7, 9, 3, 10, Color("302e36"))
	_rect(image, 8, 10, 1, 8, Color("a16c45"))
	_rect(image, 9, 11, 1, 5, Color("d19357"))
	_rect(image, 2, 3, 12, 7, Color("302e36"))
	_rect(image, 3, 4, 10, 5, Color("82989b"))
	_rect(image, 4, 4, 5, 2, Color("d9e5d2"))
	_rect(image, 10, 6, 2, 2, Color("f2db8b"))
	_rect(image, 3, 9, 3, 2, Color("302e36"))
	_rect(image, 11, 9, 2, 2, Color("302e36"))


static func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(y, y + height):
		for px in range(x, x + width):
			image.set_pixel(px, py, color)
