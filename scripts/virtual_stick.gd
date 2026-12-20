extends Control

signal direction_changed(direction: Vector2)

var _active := false
var _direction := Vector2.ZERO
var _pointer := Vector2.ZERO
var _radius := 54.0
var sensitivity := 1.0


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_radius = maxf(32.0, minf(size.x, size.y) * 0.39)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_process_input(true)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_active = event.pressed
		_update_direction_in_space(event.position if event.pressed else Vector2.ZERO, false)
		accept_event()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_active = event.pressed
		_update_direction_in_space(event.position if event.pressed else Vector2.ZERO, false)
		accept_event()
	elif event is InputEventScreenDrag or event is InputEventMouseMotion:
		if _active:
			_update_direction_in_space(event.position, false)
			accept_event()


func _input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventScreenDrag or event is InputEventMouseMotion:
		_update_direction(event.position)
	elif event is InputEventScreenTouch and not event.pressed:
		_active = false
		_update_direction(Vector2.ZERO)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_active = false
		_update_direction(Vector2.ZERO)


func _update_direction(pointer_position: Vector2) -> void:
	_update_direction_in_space(pointer_position, true)


func _update_direction_in_space(pointer_position: Vector2, is_global: bool) -> void:
	if not _active:
		_direction = Vector2.ZERO
		_pointer = size * 0.5
	else:
		var local := pointer_position
		if is_global:
			local = get_global_transform_with_canvas().affine_inverse() * pointer_position
		var offset := local - size * 0.5
		_direction = (offset / _radius * sensitivity).limit_length(1.0)
		if _direction.length() < 0.12:
			_direction = Vector2.ZERO
		_pointer = size * 0.5 + _direction * _radius
	direction_changed.emit(_direction)
	queue_redraw()


func _draw() -> void:
	var center := size * 0.5
	draw_circle(center + Vector2(0.0, 3.0), _radius + 3.0, Color(0.02, 0.04, 0.05, 0.34))
	draw_circle(center, _radius, Color(0.08, 0.13, 0.14, 0.7))
	draw_arc(center, _radius - 1.0, 0.0, TAU, 32, Color("b9c49a"), 2.0, false)
	draw_circle(_pointer, _radius * 0.39, Color("94bb76", 0.9))
	draw_circle(_pointer + Vector2(-4.0, -5.0), 5.0, Color("e5e8c8", 0.8))
