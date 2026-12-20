extends Button

const PixelArt = preload("res://scripts/pixel_art.gd")

var slot_index: int = -1
var count_label: Label
var key_label: Label

signal selected(index: int)


func _ready() -> void:
	_ensure_labels()
	pressed.connect(func(): selected.emit(slot_index))


func _ensure_labels() -> void:
	if count_label != null:
		return
	focus_mode = Control.FOCUS_NONE
	mouse_filter = Control.MOUSE_FILTER_STOP
	count_label = Label.new()
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	count_label.add_theme_font_size_override("font_size", 10)
	count_label.add_theme_color_override("font_color", Color("fff1c4"))
	count_label.add_theme_color_override("font_shadow_color", Color("1d2c28"))
	count_label.add_theme_constant_override("shadow_offset_x", 1)
	count_label.add_theme_constant_override("shadow_offset_y", 1)
	count_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	count_label.offset_left = 2.0
	count_label.offset_top = 1.0
	count_label.offset_right = -4.0
	count_label.offset_bottom = -2.0
	add_child(count_label)
	key_label = Label.new()
	key_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	key_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	key_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	key_label.add_theme_font_size_override("font_size", 9)
	key_label.add_theme_color_override("font_color", Color("f4d783"))
	key_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	key_label.offset_left = 3.0
	key_label.offset_top = 0.0
	add_child(key_label)


func bind(index: int, item_id: String, count: int, is_selected: bool, touch_enabled: bool, display_name: String = "", touch_slot_width := 34.0) -> void:
	_ensure_labels()
	slot_index = index
	custom_minimum_size = Vector2(touch_slot_width, 38.0) if touch_enabled else Vector2(48.0, 48.0)
	var bg := Color("487f68") if is_selected else Color("2c463e")
	var border := Color("ffe18a") if is_selected else Color("789773")
	add_theme_stylebox_override("normal", _style(bg, border))
	add_theme_stylebox_override("hover", _style(Color("4f9477"), Color("f3d276")))
	if item_id.is_empty() or count <= 0:
		icon = null
		tooltip_text = "Barra rápida %d — vazio" % (index + 1)
		count_label.text = ""
	else:
		icon = PixelArt.inventory_texture(item_id)
		expand_icon = true
		tooltip_text = "%s × %d — barra rápida %d" % [display_name if not display_name.is_empty() else item_id.replace("_", " ").capitalize(), count, index + 1]
		count_label.text = str(count)
	key_label.text = str(index + 1) if index < 9 else ""


func _style(background: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.content_margin_left = 3.0
	style.content_margin_top = 3.0
	style.content_margin_right = 3.0
	style.content_margin_bottom = 3.0
	return style
