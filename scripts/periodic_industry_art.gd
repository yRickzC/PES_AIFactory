extends RefCounted

static var _cache: Dictionary = {}


static func texture_for(item_id: String) -> Texture2D:
	if _cache.has(item_id):
		return _cache[item_id]
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	match item_id:
		"structural_alloy": _draw_alloy(image)
		"isotope_cell": _draw_isotope_cell(image)
		"resonance_lattice": _draw_lattice(image)
	var texture := ImageTexture.create_from_image(image)
	_cache[item_id] = texture
	return texture


static func _draw_alloy(image: Image) -> void:
	_rect(image, 2, 8, 12, 6, Color("302e36"))
	_rect(image, 3, 7, 10, 6, Color("536d68"))
	_rect(image, 4, 5, 8, 7, Color("9bb8a0"))
	_rect(image, 5, 4, 6, 2, Color("d8e4ae"))
	_rect(image, 5, 7, 6, 1, Color("e7d47a"))
	_rect(image, 4, 11, 8, 1, Color("658b78"))


static func _draw_isotope_cell(image: Image) -> void:
	_rect(image, 4, 1, 8, 14, Color("302e36"))
	_rect(image, 5, 2, 6, 12, Color("654b7d"))
	_rect(image, 6, 3, 4, 10, Color("bd7ad3"))
	_rect(image, 7, 4, 2, 8, Color("f5d98b"))
	_rect(image, 3, 4, 1, 8, Color("d3d9b5"))
	_rect(image, 12, 4, 1, 8, Color("d3d9b5"))
	_rect(image, 6, 0, 4, 2, Color("e6e9d1"))
	_rect(image, 6, 14, 4, 2, Color("e6e9d1"))


static func _draw_lattice(image: Image) -> void:
	_rect(image, 3, 2, 10, 12, Color("302e36"))
	_rect(image, 4, 3, 8, 10, Color("59437d"))
	_rect(image, 5, 4, 6, 8, Color("9868c3"))
	_rect(image, 6, 5, 4, 6, Color("70c6c4"))
	_rect(image, 7, 6, 2, 4, Color("d4f3cb"))
	_rect(image, 2, 7, 2, 2, Color("e8d17c"))
	_rect(image, 12, 7, 2, 2, Color("e8d17c"))
	_rect(image, 7, 1, 2, 2, Color("d4f3cb"))
	_rect(image, 7, 13, 2, 2, Color("d4f3cb"))


static func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(y, y + height):
		for px in range(x, x + width):
			image.set_pixel(px, py, color)
