extends RefCounted

const OUTLINE := Color("25342f")


static func draw_details(image: Image, template: String, seed: int, frame: int, body: Color, shade: Color, light: Color, hit: bool = false) -> void:
	match template:
		"skitter": _draw_skitter_details(image, seed, frame, body, shade, light, hit)
		"stalker": _draw_stalker_details(image, seed, frame, body, shade, light, hit)
		_: _draw_grazer_details(image, seed, frame, body, shade, light, hit)


static func _draw_grazer_details(image: Image, seed: int, frame: int, body: Color, shade: Color, light: Color, hit: bool) -> void:
	var head_y := 9 + posmod(frame, 2) + (2 if hit else 0)
	_box(image, 11, head_y, 12, 12, OUTLINE)
	_box(image, 13, head_y + 2, 9, 8, body.lightened(0.1))
	_box(image, 14, head_y + 4, 2, 3, Color("fff2cf"))
	_box(image, 15, head_y + 5, 1, 2, OUTLINE)
	_box(image, 20, head_y + 4, 2, 3, Color("fff2cf"))
	_box(image, 20, head_y + 5, 1, 2, OUTLINE)
	_box(image, 16, head_y + 8, 5, 2, shade)
	_box(image, 17, head_y + 8, 2, 1, light)
	_box(image, 7, 19, 3, 5, light)
	_box(image, 24, 18, 3, 5, shade)
	match posmod(seed, 5):
		0:
			_box(image, 13, 5, 3, 6, OUTLINE)
			_box(image, 14, 4, 2, 5, Color("e2c971"))
			_box(image, 21, 5, 3, 6, OUTLINE)
			_box(image, 22, 4, 2, 5, Color("e2c971"))
		1:
			_box(image, 9, 7, 5, 9, OUTLINE)
			_box(image, 10, 8, 3, 7, light)
			_box(image, 24, 7, 5, 9, OUTLINE)
			_box(image, 25, 8, 3, 7, body.lightened(0.24))
		2:
			_box(image, 12, 5, 12, 5, OUTLINE)
			_box(image, 14, 4, 8, 4, Color("f0ca70"))
		3:
			_box(image, 3, 16, 8, 7, OUTLINE)
			_box(image, 3, 17, 7, 5, light)
			_box(image, 25, 9, 5, 3, Color("8fe0cb"))
		4:
			_box(image, 12, 7, 4, 4, Color("d78dc7"))
			_box(image, 20, 7, 4, 4, Color("f08a7a"))


static func _draw_skitter_details(image: Image, seed: int, frame: int, body: Color, shade: Color, light: Color, hit: bool) -> void:
	var head_recoil := 2 if hit else 0
	for leg_y in [12, 18, 24]:
		_box(image, 0, leg_y, 8, 3, OUTLINE)
		_box(image, 1, leg_y + 1, 6, 1, shade)
		_box(image, 24, leg_y, 8, 3, OUTLINE)
		_box(image, 25, leg_y + 1, 6, 1, shade)
	_box(image, 8, 10, 17, 15, OUTLINE)
	_box(image, 10, 11, 13, 12, body)
	_box(image, 11, 12, 8, 4, light)
	_box(image, 13, 16, 10, 2, shade)
	_box(image, 12, 19, 10, 2, body.lightened(0.18))
	_box(image, 10, 7 + head_recoil, 4, 7, OUTLINE)
	_box(image, 11, 8 + head_recoil, 2, 5, Color("fff2b2"))
	_box(image, 19, 7 + head_recoil, 4, 7, OUTLINE)
	_box(image, 20, 8 + head_recoil, 2, 5, Color("fff2b2"))
	_box(image, 12, 9 + head_recoil, 1, 3, OUTLINE)
	_box(image, 21, 9 + head_recoil, 1, 3, OUTLINE)
	_box(image, 14, 14 + posmod(frame, 2) + head_recoil, 5, 2, OUTLINE)
	match posmod(seed, 5):
		0:
			_box(image, 10, 2, 2, 8, OUTLINE)
			_box(image, 20, 1, 2, 9, OUTLINE)
			_box(image, 11, 3, 1, 5, light)
			_box(image, 21, 2, 1, 6, light)
		1:
			_box(image, 3, 8, 6, 8, Color("a1d9d1"))
			_box(image, 23, 8, 6, 8, Color("75bfc1"))
		2:
			_box(image, 3, 8, 6, 8, Color("a1d9d1"))
			_box(image, 23, 8, 6, 8, Color("75bfc1"))
		3:
			_box(image, 12, 4, 9, 5, Color("f0ca70"))
			_box(image, 14, 5, 5, 2, Color("fff0ae"))
		4:
			_box(image, 9, 9, 16, 3, Color("d485c4"))
			_box(image, 6, 17, 4, 4, Color("e9b8dc"))


static func _draw_stalker_details(image: Image, seed: int, frame: int, body: Color, shade: Color, light: Color, hit: bool) -> void:
	var head_recoil := 2 if hit else 0
	_box(image, 0, 15 + posmod(frame, 2), 10, 5, OUTLINE)
	_box(image, 1, 16 + posmod(frame, 2), 8, 3, shade)
	_box(image, 6, 12, 19, 13, OUTLINE)
	_box(image, 8, 13, 15, 10, body)
	_box(image, 9, 13, 8, 4, light)
	_box(image, 7, 22, 5, 8, OUTLINE)
	_box(image, 8, 23, 3, 6, shade)
	_box(image, 20, 22, 5, 8, OUTLINE)
	_box(image, 21, 23, 3, 6, shade)
	_box(image, 19, 7 + posmod(frame, 2) + head_recoil, 11, 12, OUTLINE)
	_box(image, 21, 8 + posmod(frame, 2) + head_recoil, 9, 9, body)
	_box(image, 25, 11 + posmod(frame, 2) + head_recoil, 7, 5, light)
	_box(image, 24, 10 + posmod(frame, 2) + head_recoil, 2, 3, Color("fff0a4"))
	_box(image, 25, 11 + posmod(frame, 2) + head_recoil, 1, 2, OUTLINE)
	_box(image, 29, 14 + posmod(frame, 2) + head_recoil, 2, 1, shade)
	match posmod(seed, 5):
		0:
			_box(image, 21, 4, 3, 6, OUTLINE)
			_box(image, 22, 3, 2, 5, Color("edca74"))
			_box(image, 27, 5, 3, 6, OUTLINE)
			_box(image, 28, 4, 2, 5, Color("edca74"))
		1:
			_box(image, 9, 9, 13, 4, Color("e7b75a"))
			_box(image, 10, 10, 11, 1, Color("fff0a2"))
		2:
			_box(image, 1, 12, 9, 4, Color("8b70c6"))
			_box(image, 3, 13, 6, 2, Color("b89ae2"))
		3:
			_box(image, 9, 8, 4, 4, Color("9ce2d5"))
			_box(image, 14, 7, 4, 4, Color("8ed6d7"))
		4:
			_box(image, 8, 15, 13, 3, Color("edca74"))
			_box(image, 12, 15, 3, 4, Color("fff0a2"))


static func _box(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(maxi(0, y), mini(image.get_height(), y + height)):
		for px in range(maxi(0, x), mini(image.get_width(), x + width)):
			image.set_pixel(px, py, color)
