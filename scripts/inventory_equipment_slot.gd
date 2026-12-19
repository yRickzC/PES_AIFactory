extends Button

var equipment_ui: Control
var slot_key := ""


func bind(owner_ui: Control, key: String) -> void:
	equipment_ui = owner_ui
	slot_key = key
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	expand_icon = true
	icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	pressed.connect(Callable(equipment_ui, "_on_slot_pressed").bind(slot_key))


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return bool(equipment_ui.call("_can_drop", slot_key, data))


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	equipment_ui.call("_drop", slot_key, data)
