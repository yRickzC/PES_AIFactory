extends Button

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const EquipmentItemArt = preload("res://scripts/equipment_item_art.gd")

var inventory_ui: Control
var slot_index: int = -1


func bind(owner_ui: Control, index: int, stack: Dictionary, selected: bool, touch_enabled: bool, slot_side: float = 0.0) -> void:
	inventory_ui = owner_ui
	slot_index = index
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	var side := slot_side if slot_side > 0.0 else (37.0 if touch_enabled else 52.0)
	custom_minimum_size = Vector2(side, side)
	add_theme_font_size_override("font_size", 10)
	var background := Color("f5d778") if selected else Color("f1e4bf") if not stack.is_empty() else Color("8da86c")
	var border := Color("fff1a8") if selected else Color("405b42")
	add_theme_stylebox_override("normal", _slot_style(background, border))
	add_theme_stylebox_override("hover", _slot_style(Color("f7efad"), Color("e8a94c")))
	add_theme_stylebox_override("pressed", _slot_style(Color("86d181"), Color("fff0a7")))
	text = ""
	if stack.is_empty():
		icon = null
		tooltip_text = "Espaço vazio"
	else:
		var item_id := str(stack.get("item_id", ""))
		var count := int(stack.get("count", 0))
		var item_name := str(inventory_ui.call("_display_name", item_id))
		tooltip_text = "%s × %d\nArraste para mover; selecione dois slots no toque." % [item_name, count]
		icon = EquipmentItemArt.texture_for(item_id)
		expand_icon = true
		icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		var count_label := Label.new()
		count_label.text = str(count)
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		count_label.add_theme_font_size_override("font_size", 10)
		count_label.add_theme_color_override("font_color", Color("26372e"))
		count_label.add_theme_color_override("font_shadow_color", Color("f4f2d5"))
		count_label.add_theme_constant_override("shadow_offset_x", 1)
		count_label.add_theme_constant_override("shadow_offset_y", 1)
		count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		count_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		count_label.offset_left = 2.0
		count_label.offset_top = 1.0
		count_label.offset_right = -3.0
		count_label.offset_bottom = -1.0
		add_child(count_label)
	pressed.connect(Callable(inventory_ui, "_on_slot_pressed").bind(slot_index))


func _get_drag_data(_at_position: Vector2) -> Variant:
	var payload: Variant = inventory_ui.call("_get_drag_payload", slot_index)
	if payload == null or icon == null:
		return null
	var preview := PanelContainer.new()
	preview.custom_minimum_size = Vector2(48.0, 48.0)
	preview.add_theme_stylebox_override("panel", PanelStyle.make(Color("e0e9c5"), Color("f6d66d")))
	var preview_icon := TextureRect.new()
	preview_icon.texture = icon
	preview_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview.add_child(preview_icon)
	set_drag_preview(preview)
	return payload


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return bool(inventory_ui.call("_can_drop", slot_index, data))


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	inventory_ui.call("_drop", slot_index, data)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		inventory_ui.call("_split_stack", slot_index, true)
		accept_event()


func _slot_style(background: Color, border: Color) -> StyleBoxFlat:
	var style := PanelStyle.make(background, border)
	style.set_content_margin_all(1.0)
	return style
