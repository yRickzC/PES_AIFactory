extends RefCounted

static var _cache: Dictionary = {}
const PixelItemDetailArt = preload("res://scripts/pixel_item_detail_art.gd")
const PixelWeaponArt = preload("res://scripts/pixel_weapon_art.gd")

const OUTLINE := Color("302e36")
const WOOD := Color("bd7544")
const LEAF := Color("69b94f")


static func texture_for(item_id: String) -> Texture2D:
	if _cache.has(item_id):
		return _cache[item_id]
	if item_id == "stone_hammer":
		return PixelWeaponArt.texture_for(item_id)
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	var palette := _palette(item_id)
	if item_id == "wood":
		_draw_log(image, palette)
	elif item_id == "stone":
		_draw_stone(image, palette)
	elif item_id == "stone_pickaxe":
		_draw_pickaxe(image, palette)
	elif item_id == "stone_sword":
		_draw_sword(image, palette)
	elif item_id == "belt" or item_id.contains("belt_"):
		_draw_belt(image, palette, item_id)
	elif item_id == "copper_wire" or item_id == "nickel_wire":
		_draw_wire(image, palette)
	elif item_id == "circuit" or item_id.contains("circuit") or item_id.contains("wafer"):
		_draw_circuit(image, palette)
	elif item_id == "crop_seed":
		_draw_seed(image, palette)
	elif item_id == "field_food":
		_draw_fruit(image, palette)
	elif item_id == "credits":
		_draw_coin(image, palette)
	elif item_id == "bio_capsule" or item_id == "bond_charm" or item_id == "bond_tonic":
		_draw_capsule(image, palette, item_id)
	elif item_id == "refined_fuel" or item_id == "crude_oil":
		_draw_flask(image, palette)
	elif ["drill", "advanced_drill", "electric_drill", "pumpjack", "fluid_pipe", "oil_tank", "refinery", "power_generator", "power_pole", "orbital_launch_pad", "heater", "cooler", "smelter", "wire_mill", "circuit_assembler", "storage_depot", "farm_plot", "rail_track", "rail_locomotive", "rover", "home", "meeting", "blacksmith", "trader", "scout", "wall", "watchtower", "settlement_beacon", "residential_house", "belt", "fast_belt", "belt_splitter", "belt_merger", "belt_crossing"].has(item_id):
		_draw_machine(image, item_id, palette)
	elif item_id.contains("ore") or item_id.contains("element_"):
		_draw_ore(image, palette, item_id)
	elif item_id.contains("plate") or item_id.contains("bar") or item_id.contains("ingot"):
		_draw_ingot(image, palette)
	else:
		_draw_gear(image, palette)
	PixelItemDetailArt.decorate(image, item_id)
	var texture := ImageTexture.create_from_image(image)
	_cache[item_id] = texture
	return texture


static func _palette(item_id: String) -> Array[Color]:
	if item_id.contains("copper") or item_id == "bronze_bar":
		return [Color("e6944c"), Color("8e4e39"), Color("ffd58b")]
	if item_id.contains("iron") or item_id.contains("steel") or item_id.contains("aluminum"):
		return [Color("b7c9ca"), Color("596f78"), Color("eff5df")]
	if item_id.contains("carbon") or item_id.contains("coal"):
		return [Color("56606b"), Color("282e38"), Color("b7c5c2")]
	if item_id.contains("silicon") or item_id.contains("quartz"):
		return [Color("6ccbd1"), Color("3b687f"), Color("d2fff0")]
	if item_id.contains("wire"):
		return [Color("e6ad55"), Color("865338"), Color("fff0a1")]
	if item_id == "circuit":
		return [Color("57bd85"), Color("235b4d"), Color("d5ff99")]
	if item_id == "field_food":
		return [Color("f26c63"), Color("a93c50"), Color("ffe17a")]
	if item_id == "crop_seed":
		return [Color("a5cf62"), Color("526d3e"), Color("e6ee9c")]
	if item_id == "credits":
		return [Color("ffd354"), Color("a66630"), Color("fff6b0")]
	if item_id.contains("fuel") or item_id == "crude_oil":
		return [Color("c278bb"), Color("58416d"), Color("f7c5e0")]
	if item_id.contains("element_"):
		var hue := fposmod(float(abs(hash(item_id))) * 0.0001, 1.0)
		var mineral := Color.from_hsv(hue, 0.74, 0.94)
		return [mineral, mineral.darkened(0.52), mineral.lightened(0.34)]
	return [WOOD, Color("734638"), Color("f2c477")]


static func _draw_log(image: Image, palette: Array[Color]) -> void:
	_box(image, 2, 5, 11, 8, OUTLINE)
	_box(image, 3, 4, 10, 8, palette[1])
	_box(image, 4, 5, 8, 6, palette[0])
	_box(image, 5, 6, 5, 1, palette[2])
	_box(image, 7, 8, 6, 1, palette[1])
	_box(image, 4, 11, 7, 1, palette[1])
	_box(image, 11, 5, 3, 6, palette[0])
	_box(image, 12, 6, 1, 3, palette[2])


static func _draw_stone(image: Image, palette: Array[Color]) -> void:
	_box(image, 3, 7, 9, 7, OUTLINE)
	_box(image, 5, 4, 7, 4, OUTLINE)
	_box(image, 4, 7, 9, 6, palette[1])
	_box(image, 6, 5, 6, 3, palette[0])
	_box(image, 5, 8, 5, 2, palette[0])
	_box(image, 7, 5, 3, 1, palette[2])
	_box(image, 10, 9, 2, 2, palette[2])
	_box(image, 4, 12, 7, 1, OUTLINE)


static func _draw_ore(image: Image, palette: Array[Color], item_id: String) -> void:
	_draw_stone(image, [Color("7e817d"), Color("4c5354"), Color("c0c4b2")])
	var crystal := palette[0]
	if item_id.contains("carbon"):
		crystal = Color("aac0c8")
	elif item_id.contains("iron"):
		crystal = Color("e4eee0")
	elif item_id.contains("silicon"):
		crystal = Color("a8f1ed")
	_box(image, 8, 4, 4, 5, OUTLINE)
	_box(image, 9, 3, 3, 5, palette[1])
	_box(image, 10, 2, 2, 3, crystal)
	_box(image, 5, 9, 3, 2, crystal)
	_box(image, 5, 9, 1, 1, palette[2])


static func _draw_ingot(image: Image, palette: Array[Color]) -> void:
	_box(image, 3, 8, 11, 6, OUTLINE)
	_box(image, 4, 7, 10, 6, palette[1])
	_box(image, 5, 5, 8, 7, palette[0])
	_box(image, 7, 4, 5, 2, palette[2])
	_box(image, 5, 7, 5, 1, palette[2])
	_box(image, 11, 8, 2, 3, palette[1])


static func _draw_pickaxe(image: Image, palette: Array[Color]) -> void:
	_box(image, 7, 6, 3, 9, OUTLINE)
	_box(image, 8, 7, 1, 7, Color("9a5d3e"))
	_box(image, 3, 4, 11, 4, OUTLINE)
	_box(image, 4, 3, 9, 3, palette[1])
	_box(image, 5, 3, 6, 2, palette[0])
	_box(image, 4, 5, 3, 2, palette[0])
	_box(image, 11, 4, 3, 2, palette[2])


static func _draw_sword(image: Image, palette: Array[Color]) -> void:
	_box(image, 7, 2, 4, 11, OUTLINE)
	_box(image, 8, 2, 2, 9, palette[0])
	_box(image, 8, 3, 1, 6, palette[2])
	_box(image, 5, 10, 8, 2, Color("e6bd67"))
	_box(image, 8, 12, 3, 3, OUTLINE)
	_box(image, 9, 12, 1, 2, Color("80523d"))


static func _draw_belt(image: Image, palette: Array[Color], item_id: String) -> void:
	_box(image, 2, 5, 12, 8, OUTLINE)
	_box(image, 3, 6, 10, 6, palette[1])
	_box(image, 4, 7, 8, 4, palette[0])
	_box(image, 5, 7, 2, 1, palette[2])
	_box(image, 9, 7, 2, 1, palette[2])
	_box(image, 5, 10, 7, 1, palette[1])
	if item_id.contains("splitter"):
		_box(image, 6, 5, 4, 3, OUTLINE)
		_box(image, 7, 6, 2, 3, Color("f4d16b"))
		_box(image, 3, 9, 5, 2, palette[2])
		_box(image, 8, 9, 5, 2, palette[2])
	elif item_id.contains("merger"):
		_box(image, 3, 5, 4, 2, palette[2])
		_box(image, 9, 5, 4, 2, palette[2])
		_box(image, 6, 7, 4, 3, OUTLINE)
		_box(image, 7, 8, 2, 4, Color("f4d16b"))
	elif item_id.contains("crossing"):
		_box(image, 7, 6, 2, 6, Color("f4d16b"))
		_box(image, 4, 8, 8, 2, Color("f4d16b"))


static func _draw_wire(image: Image, palette: Array[Color]) -> void:
	_box(image, 4, 3, 8, 10, OUTLINE)
	_box(image, 5, 4, 6, 8, palette[1])
	_box(image, 6, 5, 5, 1, palette[2])
	_box(image, 6, 7, 5, 1, palette[0])
	_box(image, 6, 9, 5, 1, palette[2])
	_box(image, 6, 11, 4, 1, palette[0])
	_box(image, 10, 12, 3, 2, OUTLINE)


static func _draw_circuit(image: Image, palette: Array[Color]) -> void:
	_box(image, 2, 4, 12, 9, OUTLINE)
	_box(image, 3, 3, 10, 9, palette[1])
	_box(image, 5, 5, 6, 5, palette[0])
	_box(image, 6, 6, 4, 3, Color("293941"))
	_box(image, 7, 6, 2, 2, palette[2])
	for point in [Vector2i(3, 5), Vector2i(12, 5), Vector2i(3, 10), Vector2i(12, 10)]:
		_box(image, point.x, point.y, 1, 2, palette[2])


static func _draw_seed(image: Image, palette: Array[Color]) -> void:
	_box(image, 5, 5, 7, 8, OUTLINE)
	_box(image, 6, 5, 5, 7, palette[1])
	_box(image, 7, 6, 3, 5, palette[0])
	_box(image, 7, 6, 2, 2, palette[2])
	_box(image, 9, 3, 4, 3, LEAF)
	_box(image, 8, 4, 3, 2, Color("498e48"))


static func _draw_fruit(image: Image, palette: Array[Color]) -> void:
	_box(image, 4, 6, 9, 8, OUTLINE)
	_box(image, 5, 6, 7, 7, palette[1])
	_box(image, 6, 5, 5, 7, palette[0])
	_box(image, 6, 6, 2, 3, palette[2])
	_box(image, 10, 4, 3, 3, LEAF)
	_box(image, 9, 3, 3, 2, Color("3e8749"))
	_box(image, 7, 12, 4, 1, palette[1])


static func _draw_coin(image: Image, palette: Array[Color]) -> void:
	_box(image, 4, 3, 9, 11, OUTLINE)
	_box(image, 3, 4, 9, 9, palette[1])
	_box(image, 4, 3, 8, 9, palette[0])
	_box(image, 6, 4, 4, 6, palette[2])
	_box(image, 7, 5, 2, 4, palette[0])
	_box(image, 11, 6, 2, 5, palette[1])


static func _draw_capsule(image: Image, palette: Array[Color], item_id: String) -> void:
	_box(image, 4, 2, 8, 13, OUTLINE)
	_box(image, 5, 3, 6, 11, Color("eef1d9"))
	_box(image, 6, 8, 5, 5, palette[1])
	_box(image, 6, 4, 5, 3, palette[0])
	_box(image, 7, 4, 2, 1, palette[2])
	_box(image, 5, 7, 6, 2, OUTLINE)
	if item_id == "bond_charm":
		_box(image, 7, 10, 3, 2, palette[2])
	elif item_id == "bond_tonic":
		_box(image, 7, 10, 3, 2, Color("d789cf"))


static func _draw_flask(image: Image, palette: Array[Color]) -> void:
	_box(image, 7, 2, 4, 4, OUTLINE)
	_box(image, 8, 2, 2, 3, palette[2])
	_box(image, 5, 5, 8, 9, OUTLINE)
	_box(image, 6, 6, 6, 7, palette[1])
	_box(image, 7, 7, 4, 5, palette[0])
	_box(image, 7, 7, 2, 2, palette[2])
	_box(image, 6, 12, 6, 1, OUTLINE)


static func _draw_gear(image: Image, palette: Array[Color]) -> void:
	_box(image, 6, 3, 5, 10, OUTLINE)
	_box(image, 3, 6, 11, 5, OUTLINE)
	_box(image, 6, 4, 5, 8, palette[1])
	_box(image, 4, 7, 9, 3, palette[0])
	_box(image, 7, 7, 3, 3, palette[2])
	_box(image, 2, 7, 2, 2, palette[2])
	_box(image, 12, 7, 2, 2, palette[2])


static func _draw_machine(image: Image, kind: String, palette: Array[Color]) -> void:
	var body := palette[0]
	var shade := palette[1]
	var shine := palette[2]
	if ["home", "blacksmith", "trader", "scout"].has(kind):
		body = Color("bd8250")
		shade = Color("73473f")
		shine = Color("f1ca79")
	elif ["cooler", "fluid_pipe", "orbital_launch_pad"].has(kind):
		body = Color("68b9c3")
		shade = Color("385964")
		shine = Color("d0f4e7")
	elif ["heater", "refinery", "smelter", "pumpjack"].has(kind):
		body = Color("c46f47")
		shade = Color("543d3d")
		shine = Color("ffe08b")
	_box(image, 2, 5, 12, 9, OUTLINE)
	_box(image, 3, 4, 10, 9, shade)
	_box(image, 4, 5, 8, 7, body)
	_box(image, 4, 5, 8, 2, shine)
	match kind:
		"home":
			_box(image, 2, 4, 12, 4, OUTLINE)
			_box(image, 3, 2, 10, 4, Color("5b7c55"))
			_box(image, 5, 3, 4, 2, Color("9bd267"))
			_box(image, 7, 9, 3, 5, Color("563b38"))
			_box(image, 4, 8, 2, 2, Color("aee1d1"))
			_box(image, 10, 8, 2, 2, Color("aee1d1"))
		"meeting":
			_box(image, 4, 10, 8, 4, Color("5e4738"))
			_box(image, 6, 7, 4, 5, Color("e47748"))
			_box(image, 7, 5, 2, 4, Color("ffe083"))
		"blacksmith":
			_box(image, 4, 7, 8, 4, Color("35424a"))
			_box(image, 6, 5, 4, 3, Color("d7e0d1"))
			_box(image, 7, 4, 2, 3, Color("e97a43"))
		"trader":
			_box(image, 2, 4, 12, 3, Color("7e4d72"))
			_box(image, 4, 3, 8, 2, Color("d96b5d"))
			_box(image, 4, 9, 3, 3, Color("6cc16f"))
			_box(image, 9, 8, 3, 4, Color("f2cf70"))
		"scout":
			_box(image, 5, 6, 6, 7, Color("466b77"))
			_box(image, 6, 4, 4, 4, Color("94d7ca"))
			_box(image, 7, 5, 2, 2, OUTLINE)
		"wall":
			_box(image, 3, 4, 10, 9, Color("8b9790"))
			_box(image, 4, 5, 4, 3, Color("d2d5bf"))
			_box(image, 9, 5, 3, 3, Color("aab4a8"))
			_box(image, 4, 10, 3, 2, Color("64736f"))
			_box(image, 8, 9, 4, 3, Color("75827b"))
		"watchtower":
			_box(image, 5, 5, 6, 8, Color("81553e"))
			_box(image, 3, 4, 10, 3, Color("e1c47a"))
			_box(image, 4, 2, 8, 3, Color("596a4e"))
			_box(image, 7, 8, 2, 4, Color("e6d68d"))
		"settlement_beacon":
			_box(image, 6, 4, 4, 9, Color("547d72"))
			_box(image, 7, 2, 2, 5, Color("e5d38b"))
			_box(image, 5, 4, 6, 2, Color("9fe4c6"))
			_box(image, 7, 1, 2, 2, Color("f5df75"))
		"residential_house":
			_box(image, 2, 6, 12, 8, Color("73473f"))
			_box(image, 3, 4, 10, 3, Color("c2674c"))
			_box(image, 5, 5, 6, 2, Color("f1ca79"))
			_box(image, 7, 9, 3, 5, Color("563b38"))
		"drill", "advanced_drill", "electric_drill", "pumpjack":
			_box(image, 6, 2, 4, 7, Color("44494d"))
			_box(image, 7, 2, 2, 6, shine)
			_box(image, 5, 9, 6, 2, Color("29373b"))
			_box(image, 7, 12, 2, 3, Color("b7c4bc"))
		"cooler":
			for vent_y in [6, 8, 10]:
				_box(image, 5, vent_y, 6, 1, Color("bce8e4"))
			_box(image, 7, 6, 2, 5, Color("3e6873"))
		"heater", "smelter", "refinery":
			_box(image, 5, 7, 6, 5, Color("302e36"))
			_box(image, 6, 8, 4, 3, Color("e98b4c"))
			_box(image, 7, 7, 2, 2, Color("ffe189"))
		"power_generator", "power_pole":
			_box(image, 7, 3, 2, 10, Color("e7d47a"))
			_box(image, 4, 6, 8, 2, Color("d4bf72"))
			_box(image, 6, 9, 4, 3, Color("8bd19e"))
		"farm_plot":
			_box(image, 3, 6, 10, 7, Color("79583d"))
			_box(image, 4, 7, 8, 1, Color("b58a53"))
			_box(image, 4, 10, 8, 1, Color("b58a53"))
			_box(image, 7, 4, 2, 4, LEAF)
			_box(image, 5, 5, 3, 2, Color("4f9c4d"))
		"belt", "fast_belt", "belt_splitter", "belt_merger", "belt_crossing":
			var belt_color := Color("dbac67") if kind != "fast_belt" else Color("69b8c2")
			_box(image, 2, 2, 12, 12, Color("493c36"))
			_box(image, 3, 3, 10, 10, shade)
			_box(image, 4, 4, 8, 8, belt_color)
			for mark in [5, 9]:
				_box(image, 5, mark, 6, 1, shine)
			if kind == "belt_splitter":
				_box(image, 6, 4, 4, 8, Color("4b4540"))
				_box(image, 3, 7, 10, 2, shine)
			elif kind == "belt_merger":
				_box(image, 4, 4, 2, 8, shine)
				_box(image, 10, 4, 2, 8, shine)
			elif kind == "belt_crossing":
				_box(image, 7, 3, 2, 10, Color("dce4d4"))
				_box(image, 3, 7, 10, 2, Color("dce4d4"))
		"rail_track":
			_box(image, 4, 4, 2, 9, Color("d5d0b7"))
			_box(image, 10, 4, 2, 9, Color("d5d0b7"))
			for tie_y in [5, 8, 11]:
				_box(image, 3, tie_y, 10, 1, Color("795b43"))
		"rail_locomotive", "rover":
			_box(image, 3, 7, 10, 5, Color("384448"))
			_box(image, 5, 5, 6, 4, Color("8bc9bc"))
			_box(image, 4, 11, 3, 3, OUTLINE)
			_box(image, 9, 11, 3, 3, OUTLINE)
		"orbital_launch_pad":
			_box(image, 4, 9, 8, 3, Color("d2b679"))
			_box(image, 7, 4, 2, 6, Color("e4e2cf"))
			_box(image, 5, 6, 2, 3, Color("72b3b8"))
			_box(image, 9, 6, 2, 3, Color("72b3b8"))
		"storage_depot", "oil_tank":
			_box(image, 4, 5, 8, 8, Color("d3b46e"))
			_box(image, 5, 7, 6, 4, Color("886543"))
			_box(image, 6, 8, 4, 1, Color("e9d596"))
		"fluid_pipe":
			_box(image, 2, 7, 12, 3, Color("d6e7dc"))
			_box(image, 6, 5, 4, 7, Color("57727c"))
		"wire_mill", "circuit_assembler":
			_box(image, 4, 6, 8, 6, Color("354b50"))
			_box(image, 5, 5, 6, 4, Color("54b990"))
			_box(image, 7, 6, 3, 3, Color("d2ed9a"))
		_:
			_box(image, 6, 6, 4, 5, shine)
			_box(image, 7, 7, 2, 3, shade)


static func _box(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(maxi(0, y), mini(image.get_height(), y + height)):
		for px in range(maxi(0, x), mini(image.get_width(), x + width)):
			image.set_pixel(px, py, color)
