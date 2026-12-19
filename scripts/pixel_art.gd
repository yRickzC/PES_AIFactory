extends RefCounted

static var _tile_cache: Dictionary = {}
static var _resource_cache: Dictionary = {}
static var _tree_cache: Dictionary = {}
static var _inventory_cache: Dictionary = {}


static func inventory_texture(item_id: String) -> Texture2D:
	if item_id == "wood":
		return tree_texture(posmod(hash(item_id), 4))
	if ["stone", "copper_ore", "carbon_ore", "iron_ore", "silicon_ore", "aluminum_ore", "crude_oil"].has(item_id):
		return resource_texture(item_id)
	if _inventory_cache.has(item_id):
		return _inventory_cache[item_id]
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var base := Color("a98557")
	var shade := Color("604b42")
	var shine := Color("e2c689")
	if item_id.contains("wire"):
		base = Color("d28851") if item_id.contains("copper") else Color("b8c1ba")
		shade = base.darkened(0.48)
		shine = base.lightened(0.35)
	elif item_id == "circuit":
		base = Color("3d827c")
		shade = Color("214c51")
		shine = Color("afe0b4")
	elif item_id == "crop_seed" or item_id == "field_food":
		base = Color("82a94e") if item_id == "crop_seed" else Color("e08449")
		shade = base.darkened(0.44)
		shine = base.lightened(0.35)
	elif item_id == "credits":
		base = Color("d8b94f")
		shade = Color("8b6635")
		shine = Color("fff0a0")
	elif item_id == "refined_fuel" or item_id == "crude_oil":
		base = Color("845274")
		shade = Color("47334f")
		shine = Color("d5a1ba")
	elif item_id.begins_with("element_"):
		base = Color.from_hsv(fposmod(float(abs(hash(item_id))) * 0.0001, 1.0), 0.58, 0.76)
		shade = base.darkened(0.48)
		shine = base.lightened(0.42)
	var item_shape := "ingot"
	if item_id.contains("wire"):
		item_shape = "wire"
	elif item_id == "circuit":
		item_shape = "circuit"
	elif item_id == "crop_seed":
		item_shape = "seed"
	elif item_id == "field_food":
		item_shape = "food"
	elif item_id == "credits":
		item_shape = "coin"
	for y in range(3, 13):
		for x in range(3, 13):
			var edge := x == 3 or x == 12 or y == 3 or y == 12
			var fill := true
			match item_shape:
				"wire":
					fill = absi(x - y) <= 1 or absi(x + y - 15) <= 1
				"circuit":
					fill = (x >= 4 and x <= 11 and y >= 4 and y <= 11) or (x >= 1 and x <= 4 and y >= 6 and y <= 7) or (x >= 11 and x <= 14 and y >= 9 and y <= 10)
				"seed":
					fill = absi(x - 7) + absi(y - 8) <= 3
				"food":
					fill = Vector2(x - 8, y - 8).length_squared() <= 18.0
				"coin":
					fill = Vector2(x - 8, y - 8).length_squared() <= 25.0
				_:
					fill = x >= 4 and x <= 11 and y >= 5 and y <= 11
			if not fill:
				continue
			var color := shade if edge else base
			if x <= 6 and y <= 6 and (x + y) % 3 == 0:
				color = shine
			if item_shape == "circuit" and (x == 5 or x == 10 or y == 7):
				color = shine
			image.set_pixel(x, y, color)
	var texture := ImageTexture.create_from_image(image)
	_inventory_cache[item_id] = texture
	return texture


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
