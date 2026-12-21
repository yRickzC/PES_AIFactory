extends ScrollContainer

const TOUCH_DRAG_THRESHOLD := 10.0

var _touch_active := false
var _touch_dragged := false
var _touch_index := -1
var _touch_start_x := 0.0


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_screen_touch(event)
	elif event is InputEventScreenDrag:
		_handle_screen_drag(event)


func _handle_screen_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if not get_global_rect().has_point(event.position):
			return
		_touch_active = true
		_touch_dragged = false
		_touch_index = event.index
		_touch_start_x = event.position.x
		get_viewport().set_input_as_handled()
		return
	if not _touch_active or event.index != _touch_index:
		return
	if not _touch_dragged:
		_press_button_at(event.position)
	_touch_active = false
	_touch_index = -1
	get_viewport().set_input_as_handled()


func _handle_screen_drag(event: InputEventScreenDrag) -> void:
	if not _touch_active or event.index != _touch_index:
		return
	if not _touch_dragged and absf(event.position.x - _touch_start_x) > TOUCH_DRAG_THRESHOLD:
		_touch_dragged = true
	if _touch_dragged:
		var scrollbar := get_h_scroll_bar()
		var max_scroll := maxi(0, roundi(scrollbar.max_value - scrollbar.page))
		scroll_horizontal = clampi(scroll_horizontal - roundi(event.relative.x), 0, max_scroll)
		get_viewport().set_input_as_handled()


func _press_button_at(screen_position: Vector2) -> void:
	if get_child_count() == 0:
		return
	for child in get_child(0).get_children():
		if child is Button and child.get_global_rect().has_point(screen_position):
			child.emit_signal("pressed")
			return
