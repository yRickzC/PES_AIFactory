extends RefCounted

const PixelArt = preload("res://scripts/pixel_art.gd")
const PeriodicIndustryArt = preload("res://scripts/periodic_industry_art.gd")
static var _cache: Dictionary = {}


static func texture_for(item_id: String) -> Texture2D:
	if _cache.has(item_id):
		return _cache[item_id]
	if ["structural_alloy", "isotope_cell", "resonance_lattice"].has(item_id):
		return PeriodicIndustryArt.texture_for(item_id)
	if not ["field_boots", "guard_brooch", "copper_cap", "iron_helmet", "copper_cuirass", "iron_vest", "copper_greaves", "iron_greaves", "impulse_charm", "vector_leap_charm", "runner_charm", "prospector_charm"].has(item_id):
		return PixelArt.inventory_texture(item_id)
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	match item_id:
		"field_boots": _draw_boots(image)
		"guard_brooch": _draw_brooch(image)
		"copper_cap": _draw_copper_cap(image)
		"iron_helmet": _draw_iron_helmet(image)
		"copper_cuirass": _draw_copper_cuirass(image)
		"iron_vest": _draw_iron_vest(image)
		"copper_greaves": _draw_copper_greaves(image)
		"iron_greaves": _draw_iron_greaves(image)
		"impulse_charm": _draw_impulse_charm(image)
		"vector_leap_charm": _draw_vector_leap_charm(image)
		"runner_charm": _draw_runner_charm(image)
		"prospector_charm": _draw_prospector_charm(image)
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


static func _draw_copper_cap(image: Image) -> void:
	_rect(image, 3, 3, 10, 2, Color("302e36"))
	_rect(image, 2, 5, 12, 5, Color("8e4e39"))
	_rect(image, 3, 5, 10, 4, Color("e6944c"))
	_rect(image, 5, 3, 6, 2, Color("ffd58b"))
	_rect(image, 1, 9, 14, 2, Color("302e36"))
	_rect(image, 3, 8, 10, 1, Color("ffd58b"))
	_rect(image, 4, 11, 2, 2, Color("302e36"))
	_rect(image, 10, 11, 2, 2, Color("302e36"))


static func _draw_iron_vest(image: Image) -> void:
	_rect(image, 3, 2, 10, 2, Color("302e36"))
	_rect(image, 2, 4, 12, 9, Color("596f78"))
	_rect(image, 4, 4, 8, 7, Color("b7c9ca"))
	_rect(image, 6, 5, 4, 5, Color("eff5df"))
	_rect(image, 1, 6, 3, 5, Color("302e36"))
	_rect(image, 12, 6, 3, 5, Color("302e36"))
	_rect(image, 4, 12, 8, 2, Color("302e36"))
	_rect(image, 7, 7, 2, 2, Color("597f76"))


static func _draw_iron_helmet(image: Image) -> void:
	_rect(image, 3, 2, 10, 2, Color("302e36"))
	_rect(image, 2, 4, 12, 7, Color("596f78"))
	_rect(image, 4, 4, 8, 5, Color("c5d5d1"))
	_rect(image, 5, 6, 6, 3, Color("302e36"))
	_rect(image, 6, 6, 4, 1, Color("f3d37c"))
	_rect(image, 1, 9, 14, 2, Color("302e36"))
	_rect(image, 4, 11, 8, 2, Color("859b9b"))
	_rect(image, 7, 12, 2, 2, Color("302e36"))


static func _draw_copper_cuirass(image: Image) -> void:
	_rect(image, 3, 2, 10, 2, Color("302e36"))
	_rect(image, 1, 4, 14, 3, Color("8e4e39"))
	_rect(image, 3, 4, 10, 8, Color("dc8144"))
	_rect(image, 4, 5, 8, 6, Color("f2b75b"))
	_rect(image, 2, 7, 2, 4, Color("b5643f"))
	_rect(image, 12, 7, 2, 4, Color("b5643f"))
	_rect(image, 5, 6, 2, 2, Color("ffe09a"))
	_rect(image, 9, 6, 2, 2, Color("ffe09a"))
	_rect(image, 4, 12, 8, 2, Color("302e36"))


static func _draw_copper_greaves(image: Image) -> void:
	_rect(image, 3, 2, 10, 2, Color("302e36"))
	_rect(image, 3, 4, 4, 8, Color("b5643f"))
	_rect(image, 9, 4, 4, 8, Color("b5643f"))
	_rect(image, 4, 4, 2, 6, Color("f2b75b"))
	_rect(image, 10, 4, 2, 6, Color("f2b75b"))
	_rect(image, 2, 11, 6, 3, Color("8e4e39"))
	_rect(image, 8, 11, 6, 3, Color("8e4e39"))
	_rect(image, 4, 12, 2, 1, Color("ffe09a"))
	_rect(image, 10, 12, 2, 1, Color("ffe09a"))


static func _draw_iron_greaves(image: Image) -> void:
	_rect(image, 3, 2, 10, 2, Color("302e36"))
	_rect(image, 3, 4, 4, 8, Color("596f78"))
	_rect(image, 9, 4, 4, 8, Color("596f78"))
	_rect(image, 4, 4, 2, 6, Color("d1dfd7"))
	_rect(image, 10, 4, 2, 6, Color("d1dfd7"))
	_rect(image, 2, 11, 6, 3, Color("394b55"))
	_rect(image, 8, 11, 6, 3, Color("394b55"))
	_rect(image, 4, 12, 2, 1, Color("f3d37c"))
	_rect(image, 10, 12, 2, 1, Color("f3d37c"))


static func _draw_impulse_charm(image: Image) -> void:
	_rect(image, 6, 1, 4, 2, Color("302e36"))
	_rect(image, 4, 3, 8, 2, Color("397987"))
	_rect(image, 3, 5, 10, 6, Color("62c8c1"))
	_rect(image, 5, 6, 6, 4, Color("a9edcf"))
	_rect(image, 6, 7, 4, 2, Color("f6d36e"))
	_rect(image, 5, 11, 6, 2, Color("397987"))
	_rect(image, 6, 13, 4, 2, Color("302e36"))
	_rect(image, 2, 6, 2, 2, Color("f6d36e"))
	_rect(image, 12, 8, 2, 2, Color("f6d36e"))


static func _draw_vector_leap_charm(image: Image) -> void:
	_rect(image, 3, 10, 5, 3, Color("302e36"))
	_rect(image, 4, 8, 5, 3, Color("54a989"))
	_rect(image, 5, 8, 2, 2, Color("d9f09b"))
	_rect(image, 8, 6, 3, 3, Color("f4d071"))
	_rect(image, 10, 4, 3, 3, Color("f4d071"))
	_rect(image, 12, 2, 2, 2, Color("f4d071"))
	_rect(image, 10, 9, 4, 2, Color("397987"))
	_rect(image, 13, 8, 2, 4, Color("397987"))


static func _draw_runner_charm(image: Image) -> void:
	_rect(image, 6, 1, 4, 2, Color("302e36"))
	_rect(image, 4, 3, 8, 2, Color("397987"))
	_rect(image, 3, 5, 10, 6, Color("62c8c1"))
	_rect(image, 5, 6, 6, 4, Color("a9edcf"))
	_rect(image, 7, 7, 2, 2, Color("f6d36e"))
	_rect(image, 5, 11, 6, 2, Color("397987"))
	_rect(image, 6, 13, 4, 2, Color("302e36"))
	_rect(image, 2, 7, 2, 2, Color("f6d36e"))
	_rect(image, 12, 7, 2, 2, Color("f6d36e"))


static func _draw_prospector_charm(image: Image) -> void:
	_rect(image, 6, 1, 4, 2, Color("302e36"))
	_rect(image, 4, 3, 8, 2, Color("654838"))
	_rect(image, 3, 5, 10, 7, Color("8e633c"))
	_rect(image, 5, 6, 6, 5, Color("efc45f"))
	_rect(image, 6, 7, 4, 3, Color("77d69b"))
	_rect(image, 7, 8, 2, 1, Color("d7fff1"))
	_rect(image, 5, 12, 6, 2, Color("654838"))
	_rect(image, 6, 14, 4, 1, Color("302e36"))


static func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(y, y + height):
		for px in range(x, x + width):
			image.set_pixel(px, py, color)
