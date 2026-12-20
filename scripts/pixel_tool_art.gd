extends RefCounted

static var _cache: Dictionary = {}
const OUTLINE := Color("292f32")
const WOOD := Color("9a5d3e")
const WOOD_LIGHT := Color("d19357")
const STEEL := Color("a9c7c4")
const PixelWeaponArt = preload("res://scripts/pixel_weapon_art.gd")


static func texture_for(item_id: String) -> Texture2D:
	if _cache.has(item_id):
		return _cache[item_id]
	if item_id == "stone_hammer":
		return PixelWeaponArt.texture_for(item_id)
	var image := Image.create(16, 20, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	if item_id == "stone_sword":
		_draw_sword(image)
	else:
		_draw_pickaxe(image)
	var texture := ImageTexture.create_from_image(image)
	_cache[item_id] = texture
	return texture


static func _draw_pickaxe(image: Image) -> void:
	_box(image, 7, 8, 3, 11, OUTLINE)
	_box(image, 8, 9, 1, 9, WOOD)
	_box(image, 9, 9, 1, 6, WOOD_LIGHT)
	_box(image, 3, 4, 11, 5, OUTLINE)
	_box(image, 4, 3, 9, 4, STEEL)
	_box(image, 5, 3, 6, 2, Color("e1e9d5"))
	_box(image, 3, 5, 4, 2, Color("82989b"))
	_box(image, 11, 4, 3, 2, Color("f2db8b"))
	_box(image, 6, 7, 6, 2, Color("72888d"))


static func _draw_sword(image: Image) -> void:
	_box(image, 7, 1, 4, 14, OUTLINE)
	_box(image, 8, 2, 2, 11, STEEL)
	_box(image, 8, 3, 1, 8, Color("eff4de"))
	_box(image, 8, 1, 2, 2, Color("f8efcc"))
	_box(image, 4, 12, 10, 3, OUTLINE)
	_box(image, 5, 12, 8, 1, Color("e8c66c"))
	_box(image, 8, 15, 4, 4, OUTLINE)
	_box(image, 9, 16, 2, 2, WOOD)
	_box(image, 10, 16, 1, 1, WOOD_LIGHT)


static func _box(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(maxi(0, y), mini(image.get_height(), y + height)):
		for px in range(maxi(0, x), mini(image.get_width(), x + width)):
			image.set_pixel(px, py, color)
