extends RefCounted

const PixelItemArt = preload("res://scripts/pixel_item_art.gd")
const PixelResourceArt = preload("res://scripts/pixel_resource_art.gd")

static var _tile_cache: Dictionary = {}
static var _tree_cache: Dictionary = {}


static func inventory_texture(item_id: String) -> Texture2D:
	return PixelItemArt.texture_for(item_id)


static func terrain_texture(kind: String, biome: String, variant: int = 0, secondary_biome: String = "", blend_weight: float = 0.0) -> Texture2D:
	var blend := roundf(clampf(blend_weight, 0.0, 0.5) * 10.0) / 10.0
	var cache_key := "%s:%s:%d:%s:%.1f" % [kind, biome, posmod(variant, 16), secondary_biome, blend]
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
					var clump := posmod(int(x / 3.0) * 13 + int(y / 3.0) * 7 + variant * 11, 23)
					if clump == 0 and posmod(x + y, 2) == 0:
						color = palette[1]
					elif clump == 7 and posmod(x * y + variant, 3) == 0:
						color = palette[2]
					elif hash_value < 4:
						color = palette[1]
					elif hash_value < 7:
						color = palette[2]
					if posmod(x + variant * 3, 11) == 0 and posmod(y + variant * 5, 9) == 0:
						color = [Color("f5d76e"), Color("f0a18b"), Color("eaf08a"), Color("e78d7d")][posmod(variant, 4)]
					elif posmod(x + variant, 11) == 0 and posmod(y + variant * 5 + 1, 9) == 0:
						color = Color("74c85d")
				_:
					if hash_value < 4:
						color = palette[2]
					elif hash_value < 8:
						color = palette[1]
			image.set_pixel(x, y, color)
	if kind == "grass":
		_add_grass_sprig(image, variant)
	var texture := ImageTexture.create_from_image(image)
	_tile_cache[cache_key] = texture
	return texture


static func resource_texture(kind: String, variant: int = 0) -> Texture2D:
	return PixelResourceArt.texture_for(kind, variant)


static func tree_texture(variant: int = 0) -> Texture2D:
	var cache_key := str(posmod(variant, 8))
	if _tree_cache.has(cache_key):
		return _tree_cache[cache_key]
	var image := Image.create(32, 40, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	for y in range(3, 31):
		for x in range(2, 30):
			if not _tree_canopy_contains(x, y):
				continue
			var edge := not _tree_canopy_contains(x - 1, y) or not _tree_canopy_contains(x + 1, y) or not _tree_canopy_contains(x, y - 1) or not _tree_canopy_contains(x, y + 1)
			var color := Color("225333") if edge else Color("338244")
			var leaf_pattern := posmod(x * 13 + y * 19 + variant * 23, 17)
			if not edge and leaf_pattern < 3:
				color = Color("49a447")
			elif not edge and leaf_pattern == 6:
				color = Color("79c94e")
			elif not edge and x < 14 and y < 17 and leaf_pattern % 4 == 0:
				color = Color("9bdb5b")
			elif not edge and leaf_pattern == 9:
				color = Color("68b947")
			elif not edge and y < 14 and leaf_pattern == 12:
				color = Color("b1e76d")
			if leaf_pattern == 11 and y > 19:
				color = Color("28703d")
			image.set_pixel(x, y, color)
	for y in range(25, 39):
		for x in range(13, 20):
			var trunk_shade := Color("68432e") if x % 3 == 0 else Color("805537")
			image.set_pixel(x, y, trunk_shade)
			if x == 15 and y % 4 != 0:
				image.set_pixel(x, y, Color("bc8050"))
	for x in range(10, 23):
		image.set_pixel(x, 37, Color("4e392b"))
		image.set_pixel(x, 38, Color("382f2a"))
	for root_x in [9, 22]:
		image.set_pixel(root_x, 36, Color("68432e"))
		image.set_pixel(root_x - 1, 37, Color("805537"))
	for offset in range(3):
		var leaf_x := 8 + posmod(variant * 5 + offset * 7, 17)
		var leaf_y := 7 + posmod(variant * 3 + offset * 5, 15)
		var fruit_color := Color("d8e879") if offset == 0 else Color("f4c76b") if variant % 2 == 0 else Color("f38b78")
		image.set_pixel(leaf_x, leaf_y, fruit_color)
		if offset == 1 and leaf_x + 1 < image.get_width():
			image.set_pixel(leaf_x + 1, leaf_y, fruit_color.darkened(0.16))
	var texture := ImageTexture.create_from_image(image)
	_tree_cache[cache_key] = texture
	return texture


static func _add_grass_sprig(image: Image, variant: int) -> void:
	var x := 2 + posmod(variant * 7, 11)
	var y := 3 + posmod(variant * 5, 9)
	var shade := Color("34844a")
	var blade := Color("9add65")
	image.set_pixel(x, y + 1, shade)
	image.set_pixel(x + 1, y, blade)
	image.set_pixel(x + 1, y + 1, Color("5fac4e"))
	image.set_pixel(x + 2, y + 1, shade)
	image.set_pixel(x + 3, y + 2, blade)
	if posmod(variant, 3) == 0:
		var flower_x := 4 + posmod(variant * 3, 8)
		var flower_y := 4 + posmod(variant * 7, 8)
		image.set_pixel(flower_x, flower_y, [Color("fff09a"), Color("f08c8a"), Color("cda0ea")][posmod(variant, 3)])
		image.set_pixel(flower_x, flower_y + 1, Color("4f9c4d"))


static func _tree_canopy_contains(x: int, y: int) -> bool:
	var dx := float(x - 16)
	var dy := float(y - 15)
	var body_ellipse := dx * dx / 190.0 + dy * dy / 180.0 <= 1.0
	var left_cluster := pow((float(x - 8) / 8.5), 2.0) + pow((float(y - 16) / 8.0), 2.0) <= 1.0
	var right_cluster := pow((float(x - 23) / 8.0), 2.0) + pow((float(y - 13) / 8.5), 2.0) <= 1.0
	var top_cluster := pow((float(x - 15) / 8.0), 2.0) + pow((float(y - 8) / 7.0), 2.0) <= 1.0
	return body_ellipse or left_cluster or right_cluster or top_cluster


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
		_: return [Color("61bd57"), Color("438f45"), Color("9ad866"), Color("d7eb7d")]
