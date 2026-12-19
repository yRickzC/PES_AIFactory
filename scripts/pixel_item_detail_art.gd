extends RefCounted

static func decorate(image: Image, item_id: String) -> void:
	if item_id == "field_food" or item_id.contains("berry") or item_id.contains("fruit"):
		_pixel(image, 9, 3, Color("76cf58"))
		_pixel(image, 10, 4, Color("419149"))
		_pixel(image, 12, 6, Color("fff0a0"))
	elif item_id == "crop_seed" or item_id.contains("seed"):
		_pixel(image, 7, 7, Color("c8ec79"))
		_pixel(image, 8, 6, Color("74c85e"))
		_pixel(image, 9, 7, Color("74c85e"))
	elif item_id.contains("ore") or item_id.contains("element_"):
		var hue := fposmod(float(abs(hash(item_id))) * 0.0001, 1.0)
		var glint := Color.from_hsv(hue, 0.35, 1.0)
		_pixel(image, 10, 3, glint)
		_pixel(image, 11, 4, glint.lightened(0.1))
		_pixel(image, 6, 10, glint)
	elif item_id.contains("belt"):
		_pixel(image, 6, 6, Color("fff0a4"))
		_pixel(image, 8, 8, Color("fff0a4"))
		_pixel(image, 10, 10, Color("fff0a4"))
	elif item_id.contains("circuit") or item_id.contains("wire"):
		_pixel(image, 5, 7, Color("afffb0"))
		_pixel(image, 10, 9, Color("62d7af"))
		_pixel(image, 7, 12, Color("e0f78a"))
	elif item_id in ["stone_pickaxe", "stone_sword"]:
		_pixel(image, 10, 4, Color("fff4b0"))
		_pixel(image, 11, 5, Color("fff4b0"))
	elif item_id == "wood":
		_pixel(image, 12, 6, Color("f4d28a"))
		_pixel(image, 12, 7, Color("f4d28a"))
	elif item_id.contains("fuel") or item_id.contains("tonic") or item_id.contains("potion"):
		_pixel(image, 7, 7, Color("fff0a4"))
		_pixel(image, 9, 9, Color("fff0a4"))
	elif item_id in ["drill", "electric_drill", "advanced_drill", "smelter", "refinery", "pumpjack"]:
		_pixel(image, 7, 8, Color("ffe386"))
		_pixel(image, 8, 9, Color("fff3b2"))


static func _pixel(image: Image, x: int, y: int, color: Color) -> void:
	if x >= 0 and y >= 0 and x < image.get_width() and y < image.get_height() and image.get_pixel(x, y).a > 0.0:
		image.set_pixel(x, y, color)
