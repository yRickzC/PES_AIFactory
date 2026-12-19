extends RefCounted

static var _tile_cache: Dictionary = {}
static var _resource_cache: Dictionary = {}
static var _tree_cache: Dictionary = {}


static func terrain_texture(kind: String, biome: String, variant: int = 0) -> Texture2D:
	var cache_key := "%s:%s:%d" % [kind, biome, posmod(variant, 4)]
	if _tile_cache.has(cache_key):
		return _tile_cache[cache_key]
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	var palette := _terrain_palette(kind, biome)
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
				var color := Color("315d3a")
				if x < 8 and y < 7 and (x * 3 + y + variant) % 4 == 0:
					color = Color("80b958")
				elif (x + y + variant) % 6 == 0:
					color = Color("4b8a49")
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
		return [Color("2a5877"), Color("39728a"), Color("72b0b1")]
	if kind == "lava":
		return [Color("472e2b"), Color("a5422d"), Color("ffd06a")]
	if kind == "cave_wall":
		return [Color("282d35"), Color("343a43"), Color("4d5660")]
	if kind == "cave_floor":
		return [Color("514b45"), Color("62594d"), Color("80735e")]
	if kind == "rock":
		match biome:
			"frozen": return [Color("566d76"), Color("8ca2a7"), Color("dce8e3")]
			"desert": return [Color("6e6251"), Color("a29172"), Color("d1bd8f")]
			"volcanic": return [Color("403b3b"), Color("72615a"), Color("b59a82")]
			_: return [Color("46534f"), Color("77857d"), Color("c3d0b0")]
	match biome:
		"frozen": return [Color("b8cdcc"), Color("a9c0c2"), Color("dce6dc")]
		"desert": return [Color("aa925c"), Color("967d4b"), Color("c3aa6c")]
		"highlands": return [Color("657b5d"), Color("596e55"), Color("82906a")]
		"volcanic": return [Color("514f45"), Color("45443f"), Color("666052")]
		_: return [Color("507b50"), Color("456f49"), Color("6e9958")]
