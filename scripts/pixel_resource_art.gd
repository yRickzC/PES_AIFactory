extends RefCounted

static var _cache: Dictionary = {}
const OUTLINE := Color("30363a")


static func texture_for(kind: String, variant: int = 0) -> Texture2D:
	var form := posmod(variant, 4)
	var key := "%s:%d" % [kind, form]
	if _cache.has(key):
		return _cache[key]
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	if kind == "crude_oil":
		_draw_oil(image, form)
	else:
		var palette := _palette(kind)
		_draw_rock(image, palette[0], palette[1], palette[2], form)
		if kind != "stone":
			_draw_vein(image, kind, palette[3], form)
	var texture := ImageTexture.create_from_image(image)
	_cache[key] = texture
	return texture


static func _palette(kind: String) -> Array[Color]:
	match kind:
		"copper_ore": return [Color("99543d"), Color("593b36"), Color("d28b5b"), Color("f0ad67")]
		"carbon_ore": return [Color("343d43"), Color("202930"), Color("657880"), Color("a8c3c7")]
		"iron_ore": return [Color("687b7e"), Color("39484e"), Color("aab8ae"), Color("e0e8d8")]
		"silicon_ore": return [Color("476d79"), Color("304a59"), Color("82c4c2"), Color("d0fff0")]
		"aluminum_ore": return [Color("778b91"), Color("4d626c"), Color("b6d0ce"), Color("f0f3df")]
		"stone": return [Color("81887d"), Color("4e5b59"), Color("b8bfaa"), Color("d9d8bf")]
		_: return _element_palette(kind)


static func _element_palette(kind: String) -> Array[Color]:
	var hue := float(posmod(hash(kind), 360)) / 360.0
	var mineral := Color.from_hsv(hue, 0.72, 0.92)
	return [Color("59665e"), Color("313a3e"), Color("98a494"), mineral]


static func _draw_rock(image: Image, body: Color, shade: Color, light: Color, variant: int) -> void:
	var offset := posmod(variant, 3) - 1
	_box(image, 2 + offset, 8, 12, 6, OUTLINE)
	_box(image, 4 + offset, 5, 9, 10, OUTLINE)
	_box(image, 6 + offset, 4, 5, 2, OUTLINE)
	_box(image, 3 + offset, 9, 11, 4, shade)
	_box(image, 5 + offset, 6, 7, 8, body)
	_box(image, 7 + offset, 5, 4, 2, body)
	_box(image, 6 + offset, 6, 3, 2, light)
	_box(image, 5 + offset, 10, 3, 2, light)
	_box(image, 10 + offset, 9, 3, 3, shade)
	_box(image, 4 + offset, 13, 8, 1, OUTLINE)
	if variant % 2 == 0:
		_box(image, 3, 7, 2, 2, light)
	else:
		_box(image, 11, 5, 2, 2, light)


static func _draw_vein(image: Image, kind: String, mineral: Color, variant: int) -> void:
	var start_x := 5 + posmod(variant, 3)
	if kind == "silicon_ore":
		_crystal(image, start_x, 4, 5, 9, mineral, mineral.lightened(0.3))
		_crystal(image, start_x + 5, 7, 4, 6, mineral.darkened(0.12), mineral.lightened(0.2))
	elif kind == "copper_ore":
		_box(image, start_x, 7, 3, 4, OUTLINE)
		_box(image, start_x + 1, 7, 2, 3, mineral)
		_box(image, start_x + 5, 10, 3, 2, mineral.darkened(0.18))
		_box(image, start_x + 1, 8, 1, 1, Color("ffe09a"))
	else:
		_box(image, start_x, 7, 3, 3, OUTLINE)
		_box(image, start_x + 1, 6, 3, 4, mineral)
		_box(image, start_x + 1, 7, 2, 1, mineral.lightened(0.25))
		_box(image, start_x + 6, 9, 3, 3, mineral.darkened(0.15))
		_box(image, start_x + 7, 8, 2, 2, mineral)


static func _crystal(image: Image, x: int, y: int, width: int, height: int, body: Color, shine: Color) -> void:
	_box(image, x + 1, y, width - 2, 1, OUTLINE)
	_box(image, x, y + 1, width, height - 2, OUTLINE)
	_box(image, x + 1, y + 1, width - 2, height - 3, body)
	_box(image, x + 1, y + 2, 1, height - 5, shine)
	_box(image, x + width - 2, y + 2, 1, height - 4, body.darkened(0.3))
	_box(image, x + 2, y + height - 2, width - 4, 1, OUTLINE)


static func _draw_oil(image: Image, variant: int) -> void:
	var shift := posmod(variant, 3)
	_box(image, 2 + shift, 8, 12 - shift, 5, OUTLINE)
	_box(image, 4 + shift, 6, 9 - shift, 7, Color("382f3d"))
	_box(image, 5 + shift, 7, 7 - shift, 4, Color("53405b"))
	_box(image, 5 + shift, 7, 4, 1, Color("d28bc4"))
	_box(image, 3 + shift, 11, 5, 1, Color("785a80"))
	_box(image, 10, 9, 2, 1, Color("fff0ad"))


static func _box(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(maxi(0, y), mini(image.get_height(), y + height)):
		for px in range(maxi(0, x), mini(image.get_width(), x + width)):
			image.set_pixel(px, py, color)
