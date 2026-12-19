extends RefCounted

static var _cache: Dictionary = {}

const OUTLINE := Color("26372f")
const COAT := Color("2b9472")
const COAT_SHADE := Color("246b59")
const COAT_LIGHT := Color("79d59a")
const SKIN := Color("f1c28f")


static func texture_for(direction: int = 0, frame: int = 0, action: bool = false) -> Texture2D:
	var facing := posmod(direction, 4)
	var walk_frame := posmod(frame, 2)
	var key := "%d:%d:%s" % [facing, walk_frame, str(action)]
	if _cache.has(key):
		return _cache[key]
	var image := Image.create(32, 42, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	_draw_legs(image, walk_frame)
	_draw_torso(image, facing)
	_draw_arms(image, facing, action)
	_draw_head(image, facing, walk_frame)
	var texture := ImageTexture.create_from_image(image)
	_cache[key] = texture
	return texture


static func _draw_legs(image: Image, frame: int) -> void:
	var left_step := -1 if frame == 1 else 1
	var right_step := 1 if frame == 1 else -1
	_box(image, 8, 30 + left_step, 8, 10, OUTLINE)
	_box(image, 17, 30 + right_step, 8, 10, OUTLINE)
	_box(image, 9, 31 + left_step, 6, 7, Color("4a5860"))
	_box(image, 18, 31 + right_step, 6, 7, Color("56616a"))
	_box(image, 8, 37 + left_step, 8, 3, Color("a85f48"))
	_box(image, 17, 37 + right_step, 8, 3, Color("8e4a43"))
	_box(image, 10, 32 + left_step, 2, 4, Color("95b3a0"))
	_box(image, 19, 32 + right_step, 2, 4, Color("95b3a0"))


static func _draw_torso(image: Image, facing: int) -> void:
	_box(image, 6, 17, 20, 16, OUTLINE)
	_box(image, 8, 18, 16, 13, COAT)
	_box(image, 9, 19, 5, 10, COAT_LIGHT)
	_box(image, 15, 19, 7, 11, COAT_SHADE)
	_box(image, 8, 29, 16, 3, Color("e6bd67"))
	_box(image, 15, 29, 3, 3, Color("704c39"))
	if facing == 3:
		_box(image, 3, 20, 7, 12, OUTLINE)
		_box(image, 4, 21, 5, 9, Color("bf7049"))
		_box(image, 5, 22, 3, 5, Color("e0a35e"))
	else:
		_box(image, 10, 20, 12, 2, Color("f0d176"))
		_box(image, 12, 22, 8, 2, Color("f1c28f"))
	_box(image, 10, 25, 3, 2, Color("a7ebbd"))


static func _draw_arms(image: Image, facing: int, action: bool) -> void:
	var arm_y := 20 if not action else 17
	_box(image, 3, arm_y, 7, 11, OUTLINE)
	_box(image, 4, arm_y + 2, 5, 7, COAT_LIGHT if facing == 1 else COAT)
	_box(image, 4, arm_y + 8, 5, 4, SKIN)
	_box(image, 22, arm_y, 7, 11, OUTLINE)
	_box(image, 23, arm_y + 2, 5, 7, COAT_LIGHT if facing == 2 else COAT_SHADE)
	_box(image, 23, arm_y + 8, 5, 4, SKIN)
	if action:
		var swing_x := 23 if facing != 1 else 3
		_box(image, swing_x, 15, 6, 8, OUTLINE)
		_box(image, swing_x + 1, 16, 4, 5, SKIN)


static func _draw_head(image: Image, facing: int, frame: int) -> void:
	var bob := posmod(frame, 2)
	_box(image, 8, 3 + bob, 17, 17, OUTLINE)
	_box(image, 10, 5 + bob, 13, 13, SKIN)
	_box(image, 8, 3 + bob, 17, 5, Color("463638"))
	_box(image, 9, 2 + bob, 15, 4, Color("2e724d"))
	_box(image, 11, 3 + bob, 9, 2, Color("8bd759"))
	_box(image, 20, 5 + bob, 3, 2, Color("d8ef9b"))
	if facing == 3:
		_box(image, 10, 7 + bob, 13, 8, Color("443b3b"))
		_box(image, 9, 10 + bob, 15, 3, Color("4d8056"))
		_box(image, 11, 18, 11, 2, Color("e59b56"))
	elif facing == 1:
		_box(image, 10, 9 + bob, 2, 3, Color("fff2c8"))
		_box(image, 10, 10 + bob, 1, 2, OUTLINE)
		_box(image, 11, 14 + bob, 3, 2, Color("a9504b"))
	elif facing == 2:
		_box(image, 19, 9 + bob, 2, 3, Color("fff2c8"))
		_box(image, 20, 10 + bob, 1, 2, OUTLINE)
		_box(image, 17, 14 + bob, 3, 2, Color("a9504b"))
	else:
		_box(image, 11, 10 + bob, 2, 3, Color("fff2c8"))
		_box(image, 12, 11 + bob, 1, 2, OUTLINE)
		_box(image, 19, 10 + bob, 2, 3, Color("fff2c8"))
		_box(image, 19, 11 + bob, 1, 2, OUTLINE)
		_box(image, 14, 15 + bob, 4, 1, Color("a9504b"))


static func _box(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(maxi(0, y), mini(image.get_height(), y + height)):
		for px in range(maxi(0, x), mini(image.get_width(), x + width)):
			image.set_pixel(px, py, color)
