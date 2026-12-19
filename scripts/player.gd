extends Node2D

const PixelArt = preload("res://scripts/pixel_art.gd")

const MOVE_SPEED: float = 185.0
const DODGE_DURATION: float = 0.24
const DODGE_COOLDOWN: float = 1.05

var look_direction: Vector2 = Vector2.RIGHT
var dodge_direction: Vector2 = Vector2.RIGHT
var dodge_remaining: float = 0.0
var dodge_cooldown: float = 0.0
var touch_direction: Vector2 = Vector2.ZERO
var walk_phase: float = 0.0
var idle_phase: float = 0.0
var action_time_left: float = 0.0
var action_item_id: String = ""
var moving: bool = false

const ACTION_SWING_SECONDS := 0.24


func set_touch_direction(direction: Vector2) -> void:
	touch_direction = direction.limit_length(1.0)


func _process(delta: float) -> void:
	var previous_look_direction := look_direction
	dodge_remaining = maxf(0.0, dodge_remaining - delta)
	dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
	action_time_left = maxf(0.0, action_time_left - delta)
	var game := get_parent()
	var game_ui: Node = game.get("game_ui")
	if game_ui != null and bool(game_ui.call("is_modal_open")):
		touch_direction = Vector2.ZERO
		moving = false
		if action_time_left > 0.0:
			queue_redraw()
		return
	var keyboard_direction := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A):
		keyboard_direction.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		keyboard_direction.x += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		keyboard_direction.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		keyboard_direction.y += 1.0
	var direction := keyboard_direction if keyboard_direction.length_squared() > 0.0 else touch_direction

	if direction.length_squared() > 0.0:
		direction = direction.normalized()
		if dodge_remaining > 0.0:
			dodge_direction = direction
	elif dodge_remaining > 0.0:
		direction = dodge_direction

	if keyboard_direction.length_squared() > 0.0 or touch_direction.length_squared() > 0.0:
		look_direction = direction.normalized()
	elif not OS.has_feature("mobile") and not DisplayServer.is_touchscreen_available():
		var aim_direction := get_global_mouse_position() - global_position
		if aim_direction.length_squared() > 4.0:
			look_direction = aim_direction.normalized()

	var speed_multiplier := 2.4 if dodge_remaining > 0.0 else 1.0
	speed_multiplier *= float(game.call("_vehicle_movement_multiplier"))
	var movement := direction * MOVE_SPEED * speed_multiplier * delta
	var starting_position := global_position
	var next_x := global_position + Vector2(movement.x, 0.0)
	if bool(game.call("is_walkable", next_x)):
		position.x += movement.x
	var next_y := global_position + Vector2(0.0, movement.y)
	if bool(game.call("is_walkable", next_y)):
		position.y += movement.y
	moving = starting_position.distance_to(global_position) > 0.1
	if moving:
		walk_phase += delta * 13.0
	else:
		idle_phase += delta * 2.4
	game.call("_advance_vehicle_fuel", delta, moving)

	if previous_look_direction != look_direction or moving or action_time_left > 0.0:
		queue_redraw()


func try_dodge() -> bool:
	if dodge_cooldown > 0.0:
		return false
	dodge_remaining = DODGE_DURATION
	dodge_cooldown = DODGE_COOLDOWN
	dodge_direction = look_direction
	return true


func is_dodging() -> bool:
	return dodge_remaining > 0.0


func play_action(item_id: String) -> void:
	action_item_id = item_id
	action_time_left = ACTION_SWING_SECONDS
	queue_redraw()


func _selected_item_id() -> String:
	var game := get_parent()
	if game == null:
		return ""
	var saved_layout: Variant = game.get("inventory_layout")
	if not saved_layout is Array:
		return ""
	var selected := int(game.get("selected_hotbar_index"))
	if selected < 0 or selected >= saved_layout.size():
		return ""
	return str((saved_layout[selected] as Dictionary).get("item_id", ""))


func _draw() -> void:
	var outline := Color("25342f")
	var bob := sin(walk_phase) * 1.6 if moving else sin(idle_phase) * 0.5
	var step := sin(walk_phase) * 2.2 if moving else 0.0
	draw_rect(Rect2(Vector2(-12.0, 14.0), Vector2(24.0, 4.0)), Color(0.08, 0.14, 0.13, 0.35))
	var facing_up := look_direction.y < -0.55
	var facing_side := absf(look_direction.x) > 0.55
	var left_leg := step if moving else 0.0
	var right_leg := -step if moving else 0.0
	draw_rect(Rect2(Vector2(-8.0, 8.0 + bob + left_leg), Vector2(7.0, 9.0)), outline)
	draw_rect(Rect2(Vector2(2.0, 8.0 + bob + right_leg), Vector2(7.0, 9.0)), outline)
	draw_rect(Rect2(Vector2(-7.0, 9.0 + bob + left_leg), Vector2(5.0, 7.0)), Color("426f68"))
	draw_rect(Rect2(Vector2(3.0, 9.0 + bob + right_leg), Vector2(5.0, 7.0)), Color("426f68"))
	draw_rect(Rect2(Vector2(-9.0, 14.0 + bob + left_leg), Vector2(7.0, 3.0)), Color("3a4544"))
	draw_rect(Rect2(Vector2(3.0, 14.0 + bob + right_leg), Vector2(7.0, 3.0)), Color("3a4544"))
	draw_rect(Rect2(Vector2(-11.0, -5.0 + bob), Vector2(22.0, 15.0)), outline)
	draw_rect(Rect2(Vector2(-8.0, -3.0 + bob), Vector2(16.0, 11.0)), Color("368f78"))
	draw_rect(Rect2(Vector2(-8.0, -3.0 + bob), Vector2(16.0, 4.0)), Color("60c99b"))
	draw_rect(Rect2(Vector2(-9.0, 4.0 + bob), Vector2(18.0, 4.0)), Color("e4bc64"))
	draw_rect(Rect2(Vector2(-13.0, -1.0 + bob), Vector2(5.0, 10.0)), outline)
	draw_rect(Rect2(Vector2(8.0, -1.0 + bob), Vector2(5.0, 10.0)), outline)
	draw_rect(Rect2(Vector2(-12.0, 1.0 + bob), Vector2(3.0, 6.0)), Color("e4b184"))
	draw_rect(Rect2(Vector2(9.0, 1.0 + bob), Vector2(3.0, 6.0)), Color("e4b184"))
	draw_rect(Rect2(Vector2(-9.0, -18.0 + bob), Vector2(18.0, 16.0)), outline)
	draw_rect(Rect2(Vector2(-7.0, -16.0 + bob), Vector2(14.0, 12.0)), Color("efc08e"))
	draw_rect(Rect2(Vector2(-9.0, -19.0 + bob), Vector2(18.0, 7.0)), Color("283b3a"))
	draw_rect(Rect2(Vector2(-7.0, -16.0 + bob), Vector2(11.0, 2.0)), Color("58c3a2"))
	if not facing_up:
		var eye_x := 2.0 if look_direction.x >= 0.0 else -5.0
		if facing_side and look_direction.x < 0.0:
			eye_x = -5.0
		draw_rect(Rect2(Vector2(eye_x, -9.0 + bob), Vector2(2.0, 2.0)), outline)
		draw_rect(Rect2(Vector2(eye_x + 1.0, -9.0 + bob), Vector2(1.0, 1.0)), Color("fff0c5"))
	else:
		draw_rect(Rect2(Vector2(-5.0, -9.0 + bob), Vector2(10.0, 3.0)), Color("334b44"))
	_draw_held_item(bob)


func _draw_held_item(bob: float) -> void:
	var game := get_parent()
	if game == null:
		return
	var inventory: Dictionary = game.get("inventory")
	var item_id := action_item_id if action_time_left > 0.0 else _selected_item_id()
	if item_id.is_empty() or int(inventory.get(item_id, 0)) <= 0:
		return
	if not ["stone_pickaxe", "stone_sword"].has(item_id):
		return
	var forward := look_direction.normalized()
	if forward.length_squared() < 0.1:
		forward = Vector2.RIGHT
	var swing := 0.0
	if action_time_left > 0.0:
		var progress := 1.0 - action_time_left / ACTION_SWING_SECONDS
		swing = sin(progress * PI) * (0.85 if item_id == "stone_pickaxe" else 0.45)
	var tool_direction := forward.rotated(swing - 0.22)
	var hand := Vector2(0.0, 2.0 + bob) + tool_direction * 7.0
	draw_rect(Rect2(hand - Vector2(3, 2), Vector2(6, 6)), Color("24332f"))
	draw_rect(Rect2(hand - Vector2(2, 1), Vector2(4, 4)), Color("dfaa7b"))
	var icon := PixelArt.inventory_texture(item_id)
	draw_set_transform(hand + tool_direction * 5.0, tool_direction.angle() + PI * 0.5, Vector2.ONE)
	draw_texture_rect(icon, Rect2(Vector2(-8, -8), Vector2(16, 16)), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
