extends RefCounted

static var _cache: Dictionary = {}

const OUTLINE := Color("26362f")
const COAT := Color("318f61")
const COAT_SHADE := Color("236b4e")
const COAT_LIGHT := Color("79cf78")
const SKIN := Color("f2c18e")
const HAIR := Color("513a37")
const BOOTS := Color("a45e42")


static func texture_for(direction: int = 0, frame: int = 0, action: bool = false) -> Texture2D:
	var facing := posmod(direction, 4)
	var walk_frame := posmod(frame, 2)
	var key := "%d:%d:%s" % [facing, walk_frame, str(action)]
	if _cache.has(key):
		return _cache[key]
	var image := Image.create(40, 52, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	_draw_legs(image, walk_frame)
	_draw_backpack(image, facing)
	_draw_torso(image, facing)
	_draw_arms(image, facing, action)
	_draw_head(image, facing, walk_frame)
	var texture := ImageTexture.create_from_image(image)
	_cache[key] = texture
	return texture


static func _draw_legs(image: Image, frame: int) -> void:
	var left_step := -1 if frame == 1 else 1
	var right_step := 1 if frame == 1 else -1
	_box(image, 9, 35 + left_step, 10, 13, OUTLINE)
	_box(image, 21, 35 + right_step, 10, 13, OUTLINE)
	_box(image, 11, 37 + left_step, 6, 9, Color("52636a"))
	_box(image, 23, 37 + right_step, 6, 9, Color("46585f"))
	_box(image, 9, 46 + left_step, 10, 4, OUTLINE)
	_box(image, 21, 46 + right_step, 10, 4, OUTLINE)
	_box(image, 11, 47 + left_step, 7, 2, BOOTS)
	_box(image, 23, 47 + right_step, 7, 2, Color("914d3d"))
	_box(image, 12, 38 + left_step, 2, 5, Color("91b8a0"))
	_box(image, 24, 38 + right_step, 2, 5, Color("7fa892"))


static func _draw_backpack(image: Image, facing: int) -> void:
	if facing != 3:
		return
	_box(image, 5, 24, 9, 14, OUTLINE)
	_box(image, 6, 25, 7, 11, Color("9b633e"))
	_box(image, 7, 26, 5, 3, Color("cf9355"))
	_box(image, 7, 32, 5, 2, Color("66463b"))


static func _draw_torso(image: Image, facing: int) -> void:
	_box(image, 8, 21, 24, 17, OUTLINE)
	_box(image, 10, 23, 20, 12, COAT)
	_box(image, 11, 24, 7, 9, COAT_LIGHT)
	_box(image, 19, 24, 9, 10, COAT_SHADE)
	_box(image, 9, 34, 22, 4, Color("e1b85e"))
	_box(image, 19, 34, 4, 4, Color("684737"))
	_box(image, 18, 23, 4, 11, Color("ebc66b"))
	_box(image, 19, 25, 2, 3, Color("f7e29a"))
	if facing == 0:
		_box(image, 15, 22, 10, 3, Color("d98259"))
		_box(image, 15, 24, 10, 2, Color("f1cb77"))
	elif facing == 3:
		_box(image, 10, 25, 4, 10, Color("bb7949"))
	else:
		_box(image, 13, 23, 14, 2, Color("d98259"))
		_box(image, 15, 25, 9, 2, Color("f1cb77"))
	_box(image, 12, 31, 4, 2, Color("a3e393"))


static func _draw_arms(image: Image, facing: int, action: bool) -> void:
	var arm_y := 23 if not action else 18
	_box(image, 4, arm_y, 8, 13, OUTLINE)
	_box(image, 6, arm_y + 2, 5, 8, COAT_LIGHT if facing == 1 else COAT)
	_box(image, 6, arm_y + 9, 5, 4, SKIN)
	_box(image, 28, arm_y, 8, 13, OUTLINE)
	_box(image, 29, arm_y + 2, 5, 8, COAT_SHADE if facing != 2 else COAT_LIGHT)
	_box(image, 29, arm_y + 9, 5, 4, SKIN)
	if action:
		var raised_x := 29 if facing != 1 else 4
		_box(image, raised_x, 15, 7, 10, OUTLINE)
		_box(image, raised_x + 2, 17, 4, 7, SKIN)


static func _draw_head(image: Image, facing: int, frame: int) -> void:
	var bob := posmod(frame, 2)
	_box(image, 9, 5 + bob, 22, 21, OUTLINE)
	_box(image, 11, 8 + bob, 18, 15, SKIN)
	_box(image, 9, 6 + bob, 22, 6, HAIR)
	_box(image, 11, 4 + bob, 18, 5, Color("28634a"))
	_box(image, 13, 5 + bob, 12, 2, Color("65bd64"))
	_box(image, 24, 7 + bob, 4, 3, Color("f3d979"))
	_box(image, 12, 20 + bob, 4, 3, HAIR)
	_box(image, 24, 20 + bob, 4, 3, HAIR)
	if facing == 3:
		_box(image, 11, 11 + bob, 18, 11, HAIR)
		_box(image, 12, 13 + bob, 16, 4, Color("674440"))
		_box(image, 16, 24 + bob, 9, 2, Color("d98358"))
	elif facing == 1:
		_box(image, 13, 13 + bob, 3, 3, Color("fff3c8"))
		_box(image, 14, 14 + bob, 1, 2, OUTLINE)
		_box(image, 14, 18 + bob, 4, 2, Color("a9504b"))
	elif facing == 2:
		_box(image, 24, 13 + bob, 3, 3, Color("fff3c8"))
		_box(image, 25, 14 + bob, 1, 2, OUTLINE)
		_box(image, 22, 18 + bob, 4, 2, Color("a9504b"))
	else:
		_box(image, 13, 14 + bob, 3, 3, Color("fff3c8"))
		_box(image, 14, 15 + bob, 1, 2, OUTLINE)
		_box(image, 24, 14 + bob, 3, 3, Color("fff3c8"))
		_box(image, 25, 15 + bob, 1, 2, OUTLINE)
		_box(image, 18, 20 + bob, 5, 1, Color("a9504b"))


static func _box(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(maxi(0, y), mini(image.get_height(), y + height)):
		for px in range(maxi(0, x), mini(image.get_width(), x + width)):
			image.set_pixel(px, py, color)
