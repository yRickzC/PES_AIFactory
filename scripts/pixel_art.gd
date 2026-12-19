extends RefCounted

static var _tile_cache: Dictionary = {}
static var _resource_cache: Dictionary = {}
static var _tree_cache: Dictionary = {}
static var _inventory_cache: Dictionary = {}


static func inventory_texture(item_id: String) -> Texture2D:
	if _inventory_cache.has(item_id):
		return _inventory_cache[item_id]
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var palette := _item_palette(item_id)
	_draw_item_icon(image, item_id, palette[0], palette[1], palette[2])
	var texture := ImageTexture.create_from_image(image)
	_inventory_cache[item_id] = texture
	return texture


static func _item_palette(item_id: String) -> Array[Color]:
	if item_id.contains("copper") or item_id == "bronze_bar":
		return [Color("df8743"), Color("874b39"), Color("ffd08a")]
	if item_id.contains("iron") or item_id.contains("steel") or item_id.contains("aluminum"):
		return [Color("a9c5c9"), Color("556d78"), Color("ecf5db")]
	if item_id.contains("carbon") or item_id.contains("coal"):
		return [Color("454f5c"), Color("252d38"), Color("a8bdc2")]
	if item_id.contains("silicon") or item_id.contains("quartz"):
		return [Color("5bbbc5"), Color("3e647d"), Color("c8fcf0")]
	if item_id.contains("wire"):
		return [Color("e6a34f"), Color("8b5839"), Color("ffe18a")]
	if item_id == "circuit":
		return [Color("42a98e"), Color("235654"), Color("c9f5a2")]
	if item_id == "field_food":
		return [Color("f36d59"), Color("aa3d54"), Color("ffcf68")]
	if item_id == "crop_seed":
		return [Color("8cc75a"), Color("527a43"), Color("daec8d")]
	if item_id == "credits":
		return [Color("f1c44e"), Color("a86c31"), Color("fff4a4")]
	if item_id.contains("fuel") or item_id == "crude_oil":
		return [Color("bd6cba"), Color("60416f"), Color("f0b7e0")]
	if item_id.contains("element_"):
		var hue := fposmod(float(abs(hash(item_id))) * 0.0001, 1.0)
		var gem := Color.from_hsv(hue, 0.68, 0.92)
		return [gem, gem.darkened(0.48), gem.lightened(0.38)]
	return [Color("bd8d57"), Color("634638"), Color("f4d28a")]


static func _draw_item_icon(image: Image, item_id: String, body: Color, shade: Color, shine: Color) -> void:
	match item_id:
		"wood":
			_draw_box(image, 3, 5, 10, 6, shade)
			_draw_box(image, 4, 4, 10, 6, body)
			_draw_box(image, 5, 5, 7, 2, shine)
			_draw_box(image, 11, 4, 3, 6, shade)
			_draw_box(image, 12, 5, 1, 4, body)
			_draw_box(image, 5, 11, 9, 2, shade)
		"stone", "copper_ore", "carbon_ore", "iron_ore", "silicon_ore", "aluminum_ore", "crude_oil":
			_draw_crystal(image, body, shade, shine)
		"stone_pickaxe":
			_draw_box(image, 6, 6, 3, 9, shade)
			_draw_box(image, 7, 7, 2, 7, Color("b9824d"))
			_draw_box(image, 3, 4, 10, 3, OUTLINE_COLOR())
			_draw_box(image, 4, 3, 8, 3, body)
			_draw_box(image, 2, 5, 3, 2, shade)
			_draw_box(image, 10, 4, 4, 2, shine)
		"stone_sword":
			_draw_box(image, 6, 3, 4, 9, OUTLINE_COLOR())
			_draw_box(image, 7, 3, 2, 8, body)
			_draw_box(image, 7, 4, 1, 5, shine)
			_draw_box(image, 4, 10, 7, 2, Color("e0be72"))
			_draw_box(image, 7, 12, 2, 3, shade)
		"belt":
			_draw_box(image, 3, 5, 10, 7, OUTLINE_COLOR())
			_draw_box(image, 4, 6, 8, 5, body)
			_draw_box(image, 6, 7, 4, 3, Color("e2bd70"))
			_draw_box(image, 7, 7, 2, 3, shade)
		"copper_wire", "nickel_wire":
			_draw_box(image, 5, 4, 7, 9, shade)
			_draw_box(image, 4, 3, 7, 9, body)
			_draw_box(image, 5, 4, 5, 1, shine)
			_draw_box(image, 5, 6, 5, 1, shine)
			_draw_box(image, 5, 8, 5, 1, shine)
			_draw_box(image, 5, 10, 5, 1, shine)
			_draw_box(image, 10, 11, 3, 2, shade)
		"circuit":
			_draw_box(image, 3, 4, 10, 9, shade)
			_draw_box(image, 4, 3, 9, 9, body)
			_draw_box(image, 6, 5, 5, 5, shade)
			_draw_box(image, 7, 6, 3, 3, shine)
			_draw_box(image, 1, 5, 3, 2, shine)
			_draw_box(image, 12, 9, 3, 2, shine)
		"crop_seed":
			_draw_box(image, 6, 5, 5, 8, shade)
			_draw_box(image, 6, 4, 5, 7, body)
			_draw_box(image, 7, 5, 2, 3, shine)
		"field_food":
			_draw_box(image, 5, 5, 7, 8, shade)
			_draw_box(image, 4, 5, 8, 7, body)
			_draw_box(image, 6, 4, 5, 7, shine)
			_draw_box(image, 8, 2, 3, 3, Color("528b46"))
		"credits":
			_draw_box(image, 4, 4, 9, 9, shade)
			_draw_box(image, 4, 3, 8, 9, body)
			_draw_box(image, 6, 4, 4, 7, shine)
			_draw_box(image, 7, 5, 2, 5, shade)
		"bio_capsule":
			_draw_box(image, 5, 3, 8, 11, shade)
			_draw_box(image, 5, 3, 8, 9, Color("eff3dc"))
			_draw_box(image, 6, 8, 6, 5, body)
			_draw_box(image, 6, 7, 6, 2, Color("364c58"))
			_draw_box(image, 7, 4, 2, 2, shine)
		"bond_charm":
			_draw_box(image, 7, 3, 3, 3, shine)
			_draw_box(image, 4, 6, 9, 3, body)
			_draw_box(image, 6, 9, 6, 3, shade)
			_draw_box(image, 8, 11, 2, 2, shine)
		"refined_fuel":
			_draw_box(image, 6, 2, 5, 3, shine)
			_draw_box(image, 5, 4, 7, 9, shade)
			_draw_box(image, 6, 4, 5, 8, body)
			_draw_box(image, 7, 5, 2, 4, shine)
		_:
			if item_id.begins_with("element_"):
				_draw_crystal(image, body, shade, shine)
			else:
				_draw_ingot(image, body, shade, shine)


static func _draw_crystal(image: Image, body: Color, shade: Color, shine: Color) -> void:
	_draw_box(image, 4, 6, 8, 7, shade)
	_draw_box(image, 5, 4, 6, 9, body)
	_draw_box(image, 7, 2, 4, 3, shine)
	_draw_box(image, 6, 7, 2, 4, shine)
	_draw_box(image, 10, 6, 3, 6, body)
	_draw_box(image, 5, 12, 7, 2, shade)
	_draw_box(image, 8, 5, 1, 5, shine)


static func _draw_ingot(image: Image, body: Color, shade: Color, shine: Color) -> void:
	_draw_box(image, 3, 8, 11, 5, shade)
	_draw_box(image, 4, 6, 10, 6, body)
	_draw_box(image, 6, 4, 6, 3, shine)
	_draw_box(image, 5, 7, 6, 2, shine)
	_draw_box(image, 11, 7, 2, 4, shade)


static func OUTLINE_COLOR() -> Color:
	return Color("293831")


static func _draw_box(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(maxi(0, y), mini(image.get_height(), y + height)):
		for px in range(maxi(0, x), mini(image.get_width(), x + width)):
			image.set_pixel(px, py, color)


static func terrain_texture(kind: String, biome: String, variant: int = 0, secondary_biome: String = "", blend_weight: float = 0.0) -> Texture2D:
	var blend := roundf(clampf(blend_weight, 0.0, 0.5) * 10.0) / 10.0
	var cache_key := "%s:%s:%d:%s:%.1f" % [kind, biome, posmod(variant, 4), secondary_biome, blend]
	if _tile_cache.has(cache_key):
		return _tile_cache[cache_key]
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var palette := _terrain_palette(kind, biome)
	if not secondary_biome.is_empty() and blend > 0.0:
		var secondary_palette := _terrain_palette(kind, secondary_biome)
		for palette_index in range(mini(palette.size(), secondary_palette.size())):
			palette[palette_index] = palette[palette_index].lerp(secondary_palette[palette_index], blend)
	image.fill(palette[0])
	for y in range(16):
		for x in range(16):
			var hash_value := posmod(x * 17 + y * 29 + variant * 43, 31)
			var color := palette[0]
			match kind:
				"water":
					if posmod(y + variant * 3, 7) == 2 and x > 1 and x < 14:
						color = palette[2] if x % 5 < 3 else palette[1]
					elif hash_value < 4:
						color = palette[1]
				"lava":
					var crack_a := posmod(y * 3 + variant * 5, 16)
					var crack_b := posmod(15 - y * 2 + variant * 3, 16)
					var crack_distance := mini(absi(x - crack_a), absi(x - crack_b))
					if crack_distance == 0:
						color = palette[2]
					elif crack_distance == 1 or hash_value < 3:
						color = palette[1]
				"rock":
					var peak_a := 3 + absi(x - (4 + posmod(variant, 3))) / 2
					var peak_b := 4 + absi(x - (12 - posmod(variant * 2, 3))) / 3
					var ridge := mini(peak_a, peak_b)
					if y == ridge:
						color = palette[2]
					elif y < ridge + 3:
						color = palette[1]
					elif (x + y * 3 + variant) % 13 == 0:
						color = palette[2]
					elif hash_value < 4:
						color = palette[1]
				"cave_wall":
					var ridge := posmod(x + y * 2 + variant * 4, 9)
					if ridge < 2 and y < 12:
						color = palette[2]
					elif (x + y + variant) % 7 == 0:
						color = palette[1]
				"cave_floor":
					if hash_value < 5:
						color = palette[1]
					elif x % 8 == 0 and y % 8 == 0:
						color = palette[2]
				"grass":
					if hash_value < 4:
						color = palette[1]
					elif hash_value < 7:
						color = palette[2]
					if posmod(x + variant * 3, 11) == 0 and posmod(y + variant * 5, 9) == 0:
						color = Color("f5d76e") if posmod(variant, 2) == 0 else Color("f0a18b")
					elif posmod(x + variant, 11) == 0 and posmod(y + variant * 5 + 1, 9) == 0:
						color = Color("6cae4d")
				_:
					if hash_value < 4:
						color = palette[2]
					elif hash_value < 8:
						color = palette[1]
			image.set_pixel(x, y, color)
	var texture := ImageTexture.create_from_image(image)
	_tile_cache[cache_key] = texture
	return texture


static func resource_texture(kind: String, variant: int = 0) -> Texture2D:
	var cache_key := "%s:%d" % [kind, posmod(variant, 4)]
	if _resource_cache.has(cache_key):
		return _resource_cache[cache_key]
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var body := Color("727a75")
	var shade := Color("454b49")
	var shine := Color("c5c9b7")
	match kind:
		"copper_ore":
			body = Color("a95f3c")
			shade = Color("593b36")
			shine = Color("f0ad67")
		"carbon_ore":
			body = Color("343d43")
			shade = Color("22282e")
			shine = Color("93a8a8")
		"iron_ore":
			body = Color("788991")
			shade = Color("454f59")
			shine = Color("d0d8ca")
		"silicon_ore":
			body = Color("557f91")
			shade = Color("364e66")
			shine = Color("b5e0de")
		"aluminum_ore":
			body = Color("8b9ca6")
			shade = Color("586771")
			shine = Color("e1e8df")
		"crude_oil":
			body = Color("30292f")
			shade = Color("211e27")
			shine = Color("8d6553")
		"stone":
			body = Color("92978c")
			shade = Color("555d5b")
			shine = Color("d1d0bc")
	for y in range(2, 15):
		for x in range(1, 15):
			var ridge := x * 3 + y * 5 + variant * 7
			var inside := x > 2 and x < 13 and y > 3 and y < 13
			if inside and ridge % 5 != 0:
				var color := body
				if ridge % 7 == 0:
					color = shade
				elif x < 7 and y < 8 and ridge % 4 == 0:
					color = shine
				image.set_pixel(x, y, color)
	var texture := ImageTexture.create_from_image(image)
	_resource_cache[cache_key] = texture
	return texture


static func tree_texture(variant: int = 0) -> Texture2D:
	var cache_key := str(posmod(variant, 4))
	if _tree_cache.has(cache_key):
		return _tree_cache[cache_key]
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	for y in range(16):
		for x in range(16):
			var dx := absf(float(x - 8))
			var dy := absf(float(y - 6))
			var wobble := posmod(x * 7 + variant * 3, 3)
			var radius := 6.5 if y < 10 else 5.0
			if dx + dy * 0.43 <= radius + float(wobble) * 0.18:
				var color := Color("347d43")
				if x < 8 and y < 7 and (x * 3 + y + variant) % 4 == 0:
					color = Color("91d75b")
				elif (x + y + variant) % 6 == 0:
					color = Color("55a64c")
				image.set_pixel(x, y, color)
		if y >= 9 and y <= 15:
			image.set_pixel(7, y, Color("684529"))
			image.set_pixel(8, y, Color("805533"))
			if y == 15:
				image.set_pixel(6, y, Color("5b3d2d"))
				image.set_pixel(9, y, Color("5b3d2d"))
	var texture := ImageTexture.create_from_image(image)
	_tree_cache[cache_key] = texture
	return texture


static func _terrain_palette(kind: String, biome: String) -> Array[Color]:
	if kind == "water":
		return [Color("2878a8"), Color("3c9bc1"), Color("8de0d3"), Color("4ebad5")]
	if kind == "lava":
		return [Color("553638"), Color("da5835"), Color("ffd06a"), Color("f29b43")]
	if kind == "cave_wall":
		return [Color("292f3b"), Color("3c4854"), Color("64727a"), Color("8b9584")]
	if kind == "cave_floor":
		return [Color("62564b"), Color("786753"), Color("a08b66"), Color("4e6155")]
	if kind == "rock":
		match biome:
			"frozen": return [Color("617e88"), Color("98bbc0"), Color("e3f2df"), Color("b1d7d5")]
			"desert": return [Color("79664f"), Color("b39262"), Color("e3c77e"), Color("d98b53")]
			"volcanic": return [Color("493d42"), Color("846359"), Color("d49a68"), Color("ee7445")]
			_: return [Color("53675d"), Color("829579"), Color("ced69a"), Color("a6c466")]
	match biome:
		"frozen": return [Color("a9d2d3"), Color("8fbfc2"), Color("e5f3de"), Color("d4dcac")]
		"desert": return [Color("ddbd73"), Color("c9a65e"), Color("f3dc94"), Color("ec9d5b")]
		"highlands": return [Color("85a968"), Color("668d5d"), Color("bed47e"), Color("e2d178")]
		"volcanic": return [Color("72624c"), Color("554c48"), Color("9b6b4c"), Color("d47b49")]
		_: return [Color("5caa54"), Color("46904a"), Color("8cd45d"), Color("c6df72")]
