extends RefCounted

static var _creature_cache: Dictionary = {}
static var _villager_cache: Dictionary = {}
static var _player_cache: Dictionary = {}
static var _boss_cache: Dictionary = {}
static var _portrait: Texture2D

const OUTLINE := Color("25342f")
const PALETTES: Array[Color] = [
	Color("83d05d"), Color("66c4bd"), Color("e1b95b"), Color("b98bd7"), Color("ed8c62"),
]


static func creature_texture(template: String, color_index: int, species_seed: int, frame: int = 0, hit: bool = false) -> Texture2D:
	var key := "%s:%d:%d:%d:%s" % [template, color_index, posmod(species_seed, 5), posmod(frame, 2), str(hit)]
	if _creature_cache.has(key):
		return _creature_cache[key]
	var image := _blank_image(24, 24)
	var body: Color = PALETTES[posmod(color_index, PALETTES.size())]
	if hit:
		body = Color("fff8d9")
	var shade := body.darkened(0.36)
	var light := body.lightened(0.28)
	match template:
		"skitter":
			_draw_skitter(image, body, shade, light, species_seed, frame)
		"stalker":
			_draw_stalker(image, body, shade, light, species_seed, frame)
		_:
			_draw_grazer(image, body, shade, light, species_seed, frame)
	_draw_species_details(image, template, body, light, species_seed, frame)
	var texture := ImageTexture.create_from_image(image)
	_creature_cache[key] = texture
	return texture


static func villager_texture(villager: Dictionary, frame: int = 0) -> Texture2D:
	var role := str(villager.get("role", "farmer"))
	var form := str(villager.get("species_form", ""))
	var palette := int(villager.get("species_palette", 0))
	var seed := int(villager.get("species_seed", 0))
	var hostile := bool(villager.get("hostile", false))
	var key := "%s:%s:%d:%d:%s:%s:%d" % [role, form, palette, posmod(seed, 11), str(villager.get("species_color", Color("f1bf87"))), str(hostile), posmod(frame, 2)]
	if _villager_cache.has(key):
		return _villager_cache[key]
	var image := _blank_image(20, 28)
	var skin: Color = villager.get("species_color", Color("f1bf87"))
	var outfit := _villager_outfit(role, hostile)
	var shade := outfit.darkened(0.38)
	_box(image, 6, 20 + posmod(frame, 2), 4, 6, OUTLINE)
	_box(image, 11, 20 + 1 - posmod(frame, 2), 4, 6, OUTLINE)
	_box(image, 7, 20 + posmod(frame, 2), 2, 5, Color("39444a"))
	_box(image, 12, 21 - posmod(frame, 2), 2, 5, Color("39444a"))
	_box(image, 4, 12, 12, 10, OUTLINE)
	_box(image, 5, 13, 10, 8, outfit)
	_box(image, 5, 13, 10, 2, outfit.lightened(0.25))
	_box(image, 2, 14, 4, 3, OUTLINE)
	_box(image, 3, 15, 3, 2, skin.darkened(0.16))
	_box(image, 14, 14, 4, 3, OUTLINE)
	_box(image, 14, 15, 3, 2, skin.darkened(0.16))
	_box(image, 5, 4, 10, 9, OUTLINE)
	_box(image, 6, 5, 8, 7, skin)
	_box(image, 7, 6, 2, 2, Color("fff0cf"))
	_box(image, 8, 7, 1, 2, Color("303b3a"))
	_box(image, 12, 7, 1, 2, Color("303b3a"))
	_box(image, 6, 4, 8, 2, _hair_color(seed, palette))
	_draw_species_mark(image, form, skin.darkened(0.22))
	_draw_role_hat(image, role, seed)
	if hostile:
		_box(image, 8, 11, 4, 1, Color("bd4e51"))
	else:
		_box(image, 7, 17, 6, 1, shade)
	var texture := ImageTexture.create_from_image(image)
	_villager_cache[key] = texture
	return texture


static func player_portrait() -> Texture2D:
	if _portrait != null:
		return _portrait
	_portrait = player_texture(0, 0, false)
	return _portrait


static func player_texture(direction: int = 0, frame: int = 0, action: bool = false) -> Texture2D:
	var key := "%d:%d:%s" % [posmod(direction, 4), posmod(frame, 2), str(action)]
	if _player_cache.has(key):
		return _player_cache[key]
	var image := _blank_image(24, 36)
	_draw_player(image, posmod(direction, 4), posmod(frame, 2), action)
	var texture := ImageTexture.create_from_image(image)
	_player_cache[key] = texture
	return texture


static func boss_texture(frame: int = 0, hit: bool = false) -> Texture2D:
	var key := "%d:%s" % [posmod(frame, 2), str(hit)]
	if _boss_cache.has(key):
		return _boss_cache[key]
	var image := _blank_image(32, 32)
	var shell := Color("fff6d7") if hit else Color("75577c")
	var armor := Color("fff8e4") if hit else Color("ad6654")
	var eye := Color("fff8e4") if hit else Color("f2d476")
	_box(image, 5, 8, 7, 9, OUTLINE)
	_box(image, 20, 8, 7, 9, OUTLINE)
	_box(image, 4, 10 + posmod(frame, 2), 7, 12, shell.darkened(0.3))
	_box(image, 21, 10 + posmod(frame, 2), 7, 12, shell.darkened(0.3))
	_box(image, 7, 6, 18, 20, OUTLINE)
	_box(image, 8, 5, 16, 19, shell)
	_box(image, 9, 7, 14, 7, shell.lightened(0.2))
	_box(image, 6, 3, 7, 7, OUTLINE)
	_box(image, 5, 2, 6, 7, armor)
	_box(image, 19, 2, 7, 7, OUTLINE)
	_box(image, 20, 1, 6, 7, armor)
	_box(image, 10, 12, 4, 5, eye)
	_box(image, 19, 12, 4, 5, eye)
	_box(image, 11, 13, 2, 3, OUTLINE)
	_box(image, 20, 13, 2, 3, OUTLINE)
	_box(image, 13, 17, 6, 3, OUTLINE)
	_box(image, 10, 22, 12, 4, armor)
	_box(image, 12, 26, 3, 4, OUTLINE)
	_box(image, 18, 26, 3, 4, OUTLINE)
	var texture := ImageTexture.create_from_image(image)
	_boss_cache[key] = texture
	return texture


static func _draw_player(image: Image, direction: int, frame: int, action: bool) -> void:
	var step := 1 if frame == 0 else -1
	var left_step := step if frame == 0 else 0
	var right_step := -step if frame == 1 else 0
	var skin := Color("f0bd8b")
	var jacket := Color("318f79")
	_box(image, 5, 27 + left_step, 6, 7, OUTLINE)
	_box(image, 13, 27 + right_step, 6, 7, OUTLINE)
	_box(image, 6, 28 + left_step, 4, 5, Color("455463"))
	_box(image, 14, 28 + right_step, 4, 5, Color("455463"))
	_box(image, 4, 15, 16, 14, OUTLINE)
	_box(image, 6, 16, 12, 11, jacket)
	_box(image, 7, 16, 5, 3, Color("68c78f"))
	_box(image, 13, 17, 4, 8, Color("28745f"))
	_box(image, 5, 25, 14, 3, Color("e7c36b"))
	_box(image, 10, 25, 4, 3, Color("a76543"))
	var near_arm_y := 18 if not action else 14
	_box(image, 2, near_arm_y, 5, 8, OUTLINE)
	_box(image, 3, near_arm_y + 2, 3, 5, skin)
	_box(image, 17, 17, 5, 8, OUTLINE)
	_box(image, 18, 19, 3, 5, skin)
	_box(image, 5, 3, 14, 14, OUTLINE)
	_box(image, 7, 5, 10, 10, skin)
	_box(image, 6, 4, 12, 5, Color("3c3436"))
	_box(image, 7, 3, 10, 3, Color("377e54"))
	_box(image, 6, 5, 4, 2, Color("83d653"))
	_box(image, 14, 5, 3, 2, Color("83d653"))
	if direction == 3:
		_box(image, 6, 6, 12, 8, Color("293638"))
		_box(image, 7, 8, 10, 6, Color("457a5c"))
		_box(image, 8, 16, 8, 8, Color("286f62"))
	elif direction == 1:
		_box(image, 7, 10, 2, 3, Color("fff0ca"))
		_box(image, 8, 11, 1, 2, Color("303a39"))
		_box(image, 10, 14, 4, 1, Color("a9584b"))
	elif direction == 2:
		_box(image, 15, 10, 2, 3, Color("fff0ca"))
		_box(image, 15, 11, 1, 2, Color("303a39"))
		_box(image, 10, 14, 4, 1, Color("a9584b"))
	else:
		_box(image, 8, 10, 2, 3, Color("fff0ca"))
		_box(image, 9, 11, 1, 2, Color("303a39"))
		_box(image, 14, 10, 2, 3, Color("fff0ca"))
		_box(image, 14, 11, 1, 2, Color("303a39"))
		_box(image, 10, 14, 4, 1, Color("a9584b"))


static func _draw_grazer(image: Image, body: Color, shade: Color, light: Color, seed: int, frame: int) -> void:
	_box(image, 7, 5, 3, 6, OUTLINE)
	_box(image, 14, 4, 3, 7, OUTLINE)
	_box(image, 8, 5, 1, 5, shade)
	_box(image, 15, 4, 1, 6, shade)
	_box(image, 5, 9, 14, 11, OUTLINE)
	_box(image, 6, 8, 12, 11, body)
	_box(image, 7, 9, 5, 3, light)
	_box(image, 7, 17 + posmod(frame, 2), 3, 5, shade)
	_box(image, 14, 17 + 1 - posmod(frame, 2), 3, 5, shade)
	_box(image, 4, 10, 3, 4, body)
	_box(image, 17, 9, 3, 4, body)
	_box(image, 9, 12, 2, 2, OUTLINE)
	_box(image, 14, 12, 2, 2, OUTLINE)
	_box(image, 10, 15, 5, 2, light)
	if posmod(seed, 3) == 0:
		_box(image, 11, 6, 3, 3, Color("f1d275"))
	else:
		_box(image, 11, 7, 2, 3, shade)


static func _draw_skitter(image: Image, body: Color, shade: Color, light: Color, seed: int, frame: int) -> void:
	for leg in [Vector2i(3, 9), Vector2i(2, 14), Vector2i(4, 18), Vector2i(18, 9), Vector2i(19, 14), Vector2i(17, 18)]:
		_box(image, leg.x, leg.y + posmod(frame, 2), 4, 2, OUTLINE)
		_box(image, leg.x + 1, leg.y + 1 + posmod(frame, 2), 3, 1, shade)
	_box(image, 6, 6, 13, 13, OUTLINE)
	_box(image, 7, 5, 11, 13, body)
	_box(image, 8, 6, 6, 4, light)
	_box(image, 9, 3, 8, 6, OUTLINE)
	_box(image, 10, 4, 6, 4, shade)
	_box(image, 11, 5, 2, 2, Color("fff2b2"))
	_box(image, 15, 5, 2, 2, Color("fff2b2"))
	_box(image, 12, 6, 1, 2, OUTLINE)
	_box(image, 16, 6, 1, 2, OUTLINE)
	_box(image, 10, 11, 3, 3, body.lightened(0.18))
	_box(image, 14, 14, 3, 3, shade)
	if posmod(seed, 2) == 0:
		_box(image, 7, 10, 2, 4, Color("f1d275"))
	else:
		_box(image, 16, 10, 2, 4, Color("f1d275"))


static func _draw_stalker(image: Image, body: Color, shade: Color, light: Color, seed: int, frame: int) -> void:
	_box(image, 1, 12, 7, 4, OUTLINE)
	_box(image, 2, 13, 6, 2, shade)
	_box(image, 5, 9, 15, 9, OUTLINE)
	_box(image, 6, 10, 13, 7, body)
	_box(image, 8, 10, 7, 3, light)
	_box(image, 15, 6, 8, 9, OUTLINE)
	_box(image, 16, 7, 6, 7, body)
	_box(image, 19, 9, 4, 3, light)
	_box(image, 20, 9, 2, 2, Color("fff0a4"))
	_box(image, 7, 16 + posmod(frame, 2), 3, 6, shade)
	_box(image, 13, 16 + 1 - posmod(frame, 2), 3, 6, shade)
	_box(image, 17, 15 + posmod(frame, 2), 3, 6, OUTLINE)
	_box(image, 17, 16 + posmod(frame, 2), 2, 4, shade)
	_box(image, 15, 4, 3, 4, shade)
	_box(image, 14, 3, 2, 3, light if posmod(seed, 2) == 0 else shade)
	_box(image, 9, 14, 3, 2, light)
	_box(image, 3, 12, 3, 2, body)


static func _draw_species_details(image: Image, template: String, body: Color, light: Color, seed: int, frame: int) -> void:
	var pattern := posmod(seed, 4)
	match template:
		"skitter":
			_box(image, 7, 2, 2, 5, OUTLINE)
			_box(image, 15, 1, 2, 6, OUTLINE)
			_box(image, 8, 2, 1, 4, light)
			_box(image, 16, 2, 1, 4, light)
			for spot in range(3):
				_box(image, 8 + spot * 3, 12 + posmod(seed + spot, 2) * 2, 2, 2, light if pattern == spot else body.darkened(0.2))
		"stalker":
			if pattern == 0:
				_box(image, 0, 10, 5, 3, OUTLINE)
				_box(image, 1, 10, 4, 2, body)
			elif pattern == 1:
				_box(image, 6, 7, 3, 3, light)
				_box(image, 10, 6, 3, 3, light)
			elif pattern == 2:
				_box(image, 18, 11, 5, 3, OUTLINE)
				_box(image, 19, 11, 4, 2, body)
			else:
				_box(image, 15, 5, 4, 3, light)
		_:
			if pattern == 0:
				_box(image, 7, 2, 3, 5, OUTLINE)
				_box(image, 8, 3, 1, 3, light)
				_box(image, 15, 1, 3, 6, OUTLINE)
				_box(image, 16, 2, 1, 4, light)
			elif pattern == 1:
				_box(image, 4, 5, 3, 5, light)
				_box(image, 17, 5, 3, 5, light)
			elif pattern == 2:
				_box(image, 9, 7, 5, 3, Color("f1d275"))
				_box(image, 9, 17, 4, 2, Color("f1d275"))
			else:
				_box(image, 5, 9, 3, 3, light)
				_box(image, 16, 15, 3, 3, light)
	if posmod(frame + seed, 3) == 0:
		_box(image, 11, 18, 2, 2, light)


static func _draw_species_mark(image: Image, form: String, color: Color) -> void:
	match form:
		"long_ears":
			_box(image, 6, 0, 3, 6, color)
			_box(image, 12, 0, 3, 6, color)
		"horns":
			_box(image, 6, 1, 3, 4, color)
			_box(image, 12, 1, 3, 4, color)
		"crest":
			_box(image, 8, 1, 2, 4, color)
			_box(image, 10, 0, 3, 5, color)
			_box(image, 13, 1, 2, 4, color)
		"frills":
			_box(image, 3, 7, 3, 4, color)
			_box(image, 14, 7, 3, 4, color)


static func _draw_role_hat(image: Image, role: String, seed: int) -> void:
	match role:
		"blacksmith":
			_box(image, 5, 2, 10, 4, Color("45535a"))
			_box(image, 8, 2, 4, 2, Color("c6d8cf"))
		"trader":
			_box(image, 4, 3, 12, 3, Color("bf8748"))
			_box(image, 7, 0, 7, 4, Color("8060a3"))
			_box(image, 10, 1, 2, 2, Color("f1d275"))
		"scout":
			_box(image, 5, 3, 10, 3, Color("4b7564"))
			_box(image, 11, 1, 5, 3, Color("76c9bc"))
		_:
			_box(image, 4, 2, 12, 3, Color("d6b75f"))
			_box(image, 7, 0, 6, 3, Color("edd981"))
			_box(image, 10 + posmod(seed, 3), 1, 2, 2, Color("68934e"))


static func _villager_outfit(role: String, hostile: bool) -> Color:
	if hostile:
		return Color("c75155")
	match role:
		"blacksmith": return Color("647582")
		"trader": return Color("a178bd")
		"scout": return Color("458e92")
		_: return Color("65a74f")


static func _hair_color(seed: int, palette: int) -> Color:
	var hair_colors: Array[Color] = [Color("533c35"), Color("ae6247"), Color("394a4a"), Color("d8bd75"), Color("657eaa")]
	return hair_colors[posmod(seed + palette, hair_colors.size())]


static func _blank_image(width: int, height: int) -> Image:
	var image := Image.create(width, height, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	return image


static func _box(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(maxi(0, y), mini(image.get_height(), y + height)):
		for px in range(maxi(0, x), mini(image.get_width(), x + width)):
			image.set_pixel(px, py, color)
