extends RefCounted

static func texture_for(kind: String) -> Texture2D:
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var dark := Color("263c32")
	var green := Color("87b774")
	var gold := Color("f3d276")
	var metal := Color("b5c2a0")
	match kind:
		"core":
			_rect(image, 4, 4, 8, 8, dark)
			_rect(image, 5, 5, 6, 6, green)
			_rect(image, 7, 7, 2, 2, gold)
			for offset in [5, 8, 11]:
				_rect(image, offset, 2, 1, 2, gold)
				_rect(image, offset, 12, 1, 2, gold)
		"hull":
			_rect(image, 2, 4, 12, 8, dark)
			_rect(image, 3, 5, 10, 6, metal)
			_rect(image, 4, 6, 2, 2, gold)
			_rect(image, 10, 8, 2, 2, green)
		"engine":
			_rect(image, 5, 2, 6, 9, dark)
			_rect(image, 6, 3, 4, 6, metal)
			_rect(image, 6, 11, 4, 2, gold)
			_rect(image, 7, 13, 2, 2, Color("e98553"))
		"tank":
			_rect(image, 4, 2, 8, 12, dark)
			_rect(image, 5, 3, 6, 10, Color("668d9d"))
			_rect(image, 6, 5, 4, 2, metal)
			_rect(image, 6, 10, 4, 2, gold)
		"fuel":
			_rect(image, 5, 2, 6, 3, dark)
			_rect(image, 4, 5, 8, 8, dark)
			_rect(image, 5, 6, 6, 6, gold)
			_rect(image, 7, 8, 2, 3, Color("e98553"))
		"cargo_hold":
			_rect(image, 2, 4, 12, 10, dark)
			_rect(image, 3, 5, 10, 8, Color("9c744b"))
			_rect(image, 7, 5, 2, 8, gold)
			_rect(image, 3, 8, 10, 2, gold)
		"crew_quarters":
			_rect(image, 3, 3, 10, 11, dark)
			_rect(image, 4, 4, 8, 9, Color("8b6f4e"))
			_rect(image, 6, 5, 4, 4, Color("7bb4ce"))
			_rect(image, 7, 5, 1, 4, dark)
		"orbital_foundry":
			_rect(image, 3, 5, 10, 9, dark)
			_rect(image, 5, 7, 6, 5, Color("d2784e"))
			_rect(image, 5, 2, 3, 4, metal)
			_rect(image, 8, 9, 2, 3, gold)
		"hydroponics":
			_rect(image, 2, 10, 12, 4, dark)
			_rect(image, 3, 11, 10, 2, Color("9c744b"))
			_rect(image, 5, 5, 2, 6, green)
			_rect(image, 7, 3, 3, 3, green)
			_rect(image, 9, 6, 3, 3, Color("b6cb72"))
		"ship_cannon":
			_rect(image, 3, 7, 10, 5, dark)
			_rect(image, 5, 6, 8, 3, metal)
			_rect(image, 11, 5, 3, 5, gold)
		"boarding_pod":
			_rect(image, 4, 2, 8, 12, dark)
			_rect(image, 5, 3, 6, 10, Color("d2bb80"))
			_rect(image, 6, 5, 4, 4, Color("668d9d"))
			_rect(image, 6, 10, 4, 2, gold)
		"orbital_scanner":
			_rect(image, 2, 3, 12, 8, dark)
			_rect(image, 4, 4, 8, 6, Color("668d9d"))
			_rect(image, 7, 6, 2, 2, gold)
			_rect(image, 7, 11, 2, 3, metal)
		"spectral_array":
			_rect(image, 3, 4, 10, 9, dark)
			_rect(image, 4, 5, 8, 7, Color("8e78bf"))
			_rect(image, 6, 7, 4, 3, Color("bde5e1"))
		"remove":
			_rect(image, 3, 4, 10, 9, dark)
			_rect(image, 5, 6, 6, 2, Color("e98553"))
			_rect(image, 7, 4, 2, 6, Color("e98553"))
	return ImageTexture.create_from_image(image)


static func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	image.fill_rect(Rect2i(x, y, width, height), color)
