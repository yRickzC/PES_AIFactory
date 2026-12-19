extends Node2D

const MOVE_SPEED: float = 185.0
const DODGE_DURATION: float = 0.24
const DODGE_COOLDOWN: float = 1.05

var look_direction: Vector2 = Vector2.RIGHT
var dodge_direction: Vector2 = Vector2.RIGHT
var dodge_remaining: float = 0.0
var dodge_cooldown: float = 0.0
var touch_direction: Vector2 = Vector2.ZERO


func set_touch_direction(direction: Vector2) -> void:
	touch_direction = direction.limit_length(1.0)


func _process(delta: float) -> void:
	dodge_remaining = maxf(0.0, dodge_remaining - delta)
	dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
	var game := get_parent()
	var game_ui: Node = game.get("game_ui")
	if game_ui != null and bool(game_ui.call("is_modal_open")):
		touch_direction = Vector2.ZERO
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
	game.call("_advance_vehicle_fuel", delta, starting_position.distance_to(global_position) > 0.1)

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


func _draw() -> void:
	if dodge_remaining > 0.0:
		draw_circle(Vector2.ZERO, 16.0, Color(0.39, 0.78, 0.93, 0.35))
	draw_circle(Vector2.ZERO, 11.0, Color("e8c67a"))
	draw_circle(Vector2.ZERO, 7.0, Color("456c91"))
	draw_line(Vector2.ZERO, look_direction * 14.0, Color("f2f4f8"), 3.0, true)
	draw_circle(look_direction * 14.0, 3.0, Color("f2f4f8"))
