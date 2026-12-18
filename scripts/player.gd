extends Node2D

const MOVE_SPEED: float = 185.0

var look_direction: Vector2 = Vector2.RIGHT


func _process(delta: float) -> void:
	var direction := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A):
		direction.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		direction.x += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		direction.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		direction.y += 1.0

	if direction.length_squared() > 0.0:
		direction = direction.normalized()
		look_direction = direction

	var movement := direction * MOVE_SPEED * delta
	var game := get_parent()
	var next_x := global_position + Vector2(movement.x, 0.0)
	if bool(game.call("is_walkable", next_x)):
		position.x += movement.x
	var next_y := global_position + Vector2(0.0, movement.y)
	if bool(game.call("is_walkable", next_y)):
		position.y += movement.y

	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 11.0, Color("e8c67a"))
	draw_circle(Vector2.ZERO, 7.0, Color("456c91"))
	draw_line(Vector2.ZERO, look_direction * 14.0, Color("f2f4f8"), 3.0, true)
	draw_circle(look_direction * 14.0, 3.0, Color("f2f4f8"))
