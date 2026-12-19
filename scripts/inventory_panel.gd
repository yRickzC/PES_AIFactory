extends PanelContainer

signal action_requested(action: String)

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const PixelArt = preload("res://scripts/pixel_art.gd")
const MAX_STACK_SIZE := 64
const MIN_SLOT_COUNT := 36


class InventorySlot extends Button:
	const PanelStyle = preload("res://scripts/ui_panel_style.gd")
	const PixelArt = preload("res://scripts/pixel_art.gd")

	var inventory_ui: Control
	var slot_index: int = -1

	func bind(owner_ui: Control, index: int, stack: Dictionary, selected: bool, touch_enabled: bool) -> void:
		inventory_ui = owner_ui
		slot_index = index
		focus_mode = Control.FOCUS_NONE
		mouse_filter = Control.MOUSE_FILTER_STOP
		custom_minimum_size = Vector2(32.0, 36.0) if touch_enabled else Vector2(39.0, 42.0)
		add_theme_font_size_override("font_size", 11)
		var background := Color("69715b") if selected else Color("273432")
		var border := Color("f4d58e") if selected else Color("748472")
		add_theme_stylebox_override("normal", PanelStyle.make(background, border))
		add_theme_stylebox_override("hover", PanelStyle.make(Color("3c5348"), Color("e1c783")))
		add_theme_stylebox_override("pressed", PanelStyle.make(Color("806943"), Color("f4d58e")))
		text = ""
		if stack.is_empty():
			tooltip_text = "Espaço vazio"
		else:
			var item_id := str(stack.get("item_id", ""))
			var count := int(stack.get("count", 0))
			var item_name := str(inventory_ui.call("_display_name", item_id))
			var abbreviation := str(inventory_ui.call("_item_glyph", item_id))
			text = abbreviation
			tooltip_text = "%s × %d\nArraste para mover; selecione dois slots no toque." % [item_name, count]
			icon = PixelArt.inventory_texture(item_id)
			expand_icon = true
			icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
			var count_label := Label.new()
			count_label.text = str(count)
			count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			count_label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			count_label.add_theme_font_size_override("font_size", 10)
			count_label.add_theme_color_override("font_color", Color("fff0c8"))
			count_label.add_theme_color_override("font_shadow_color", Color("17211f"))
			count_label.add_theme_constant_override("shadow_offset_x", 1)
			count_label.add_theme_constant_override("shadow_offset_y", 1)
			count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			count_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			count_label.offset_left = 3.0
			count_label.offset_top = 2.0
			count_label.offset_right = -4.0
			count_label.offset_bottom = -2.0
			add_child(count_label)
		pressed.connect(Callable(inventory_ui, "_on_slot_pressed").bind(slot_index))

	func _get_drag_data(_at_position: Vector2) -> Variant:
		return inventory_ui.call("_get_drag_payload", slot_index)

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		return bool(inventory_ui.call("_can_drop", slot_index, data))

	func _drop_data(_at_position: Vector2, data: Variant) -> void:
		inventory_ui.call("_drop", slot_index, data)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			inventory_ui.call("_split_stack", slot_index, true)
			accept_event()


var _game: Node
var _touch_enabled: bool = false
var _grid: GridContainer
var _hotbar_grid: GridContainer
var _summary: Label
var _selection_hint: Label
var _split_button: Button
var _selected_slot: int = -1
var _layout_signature: String = ""


func setup(game: Node, touch_enabled: bool) -> void:
	_game = game
	_touch_enabled = touch_enabled
	add_theme_stylebox_override("panel", PanelStyle.make(Color("1d2a2b", 0.98), Color("d2bb80")))
	mouse_filter = Control.MOUSE_FILTER_STOP
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 10)
	margin.add_theme_constant_override("margin_top", 9)
	margin.add_theme_constant_override("margin_right", 10)
	margin.add_theme_constant_override("margin_bottom", 9)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	margin.add_child(column)
	var heading := HBoxContainer.new()
	column.add_child(heading)
	var title := _label("MOCHILA", 18, Color("f0d69c"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	_summary = _label("Itens carregados", 12, Color("d6dfc3"))
	heading.add_child(_summary)
	column.add_child(_label("INVENTÁRIO", 10, Color("d6dfc3")))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = 6 if _touch_enabled else 9
	_grid.add_theme_constant_override("h_separation", 3)
	_grid.add_theme_constant_override("v_separation", 3)
	scroll.add_child(_grid)
	column.add_child(_label("BARRA RÁPIDA", 10, Color("f0d69c")))
	var hotbar_scroll := ScrollContainer.new()
	hotbar_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if _touch_enabled else ScrollContainer.SCROLL_MODE_DISABLED
	hotbar_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(hotbar_scroll)
	_hotbar_grid = GridContainer.new()
	_hotbar_grid.columns = 9
	_hotbar_grid.add_theme_constant_override("h_separation", 3)
	_hotbar_grid.add_theme_constant_override("v_separation", 3)
	hotbar_scroll.add_child(_hotbar_grid)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 5)
	column.add_child(footer)
	_selection_hint = _label("Selecione um slot para dividir ou mover no toque.", 11, Color("d6dfc3"))
	_selection_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_selection_hint)
	_split_button = _button("Dividir")
	_split_button.pressed.connect(func(): _split_stack(_selected_slot))
	footer.add_child(_split_button)
	var craft_row := HBoxContainer.new()
	craft_row.add_theme_constant_override("separation", 5)
	column.add_child(craft_row)
	_add_action_button(craft_row, "Fio Cu", "craft_wire")
	_add_action_button(craft_row, "Circuito", "craft_circuit")
	_add_action_button(craft_row, "Bio-selo", "craft_capsule")
	var close_button := _button("Voltar ao jogo")
	close_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_button.pressed.connect(func(): action_requested.emit("close_inventory"))
	column.add_child(close_button)
	refresh_inventory()


func open() -> void:
	refresh_inventory()


func refresh_inventory() -> void:
	if _game == null or _grid == null:
		return
	var inventory: Dictionary = _game.get("inventory")
	var saved_layout: Variant = _game.get("inventory_layout")
	var layout_source: Array = saved_layout if saved_layout is Array else []
	var layout := normalize_layout(layout_source, inventory)
	if layout != layout_source:
		_game.set("inventory_layout", layout.duplicate(true))
	var signature := "%d:%s" % [_selected_slot, JSON.stringify(layout)]
	if signature == _layout_signature:
		_update_summary(inventory)
		return
	_layout_signature = signature
	_selected_slot = clampi(_selected_slot, -1, layout.size() - 1)
	_update_summary(inventory)
	_selection_hint.text = "Slot %d · toque outro slot para mover" % (_selected_slot + 1) if _touch_enabled and _selected_slot >= 0 else "Selecione um slot para dividir ou mover no toque."
	_split_button.disabled = _selected_slot < 0 or int(layout[_selected_slot].get("count", 0)) < 2
	_clear_slots(_grid)
	_clear_slots(_hotbar_grid)
	for index in range(layout.size()):
		_add_slot(_hotbar_grid if index < 9 else _grid, index, layout)


func _add_slot(parent_grid: GridContainer, index: int, layout: Array) -> void:
	var slot := InventorySlot.new()
	slot.bind(self, index, layout[index], index == _selected_slot, _touch_enabled)
	parent_grid.add_child(slot)


func _clear_slots(parent_grid: GridContainer) -> void:
	for child in parent_grid.get_children():
		parent_grid.remove_child(child)
		child.queue_free()


static func normalize_layout(saved_layout: Array, inventory: Dictionary) -> Array:
	var remaining: Dictionary = {}
	for item_variant in inventory.keys():
		var item_id := str(item_variant)
		var count := maxi(0, int(inventory.get(item_variant, 0)))
		if count > 0:
			remaining[item_id] = count
	var layout: Array = []
	for row_variant in saved_layout:
		if not row_variant is Dictionary:
			layout.append({})
			continue
		var row: Dictionary = row_variant
		var item_id := str(row.get("item_id", ""))
		var available := int(remaining.get(item_id, 0))
		var count := mini(mini(MAX_STACK_SIZE, maxi(0, int(row.get("count", 0)))), available)
		if item_id.is_empty() or count <= 0:
			layout.append({})
			continue
		layout.append({"item_id": item_id, "count": count})
		remaining[item_id] = available - count
	var item_ids: Array = remaining.keys()
	item_ids.sort()
	for item_variant in item_ids:
		var item_id := str(item_variant)
		var count := maxi(0, int(remaining.get(item_id, 0)))
		for index in range(layout.size()):
			if count <= 0:
				break
			var existing: Dictionary = layout[index]
			if existing.is_empty() or str(existing.get("item_id", "")) != item_id:
				continue
			var moved := mini(MAX_STACK_SIZE - int(existing.get("count", 0)), count)
			if moved > 0:
				existing["count"] = int(existing.get("count", 0)) + moved
				layout[index] = existing
				count -= moved
		while count > 0:
			var stack_size := mini(MAX_STACK_SIZE, count)
			var placed := false
			for index in range(layout.size()):
				if (layout[index] as Dictionary).is_empty():
					layout[index] = {"item_id": item_id, "count": stack_size}
					placed = true
					break
			if not placed:
				layout.append({"item_id": item_id, "count": stack_size})
			count -= stack_size
	while layout.size() < MIN_SLOT_COUNT:
		layout.append({})
	return layout


static func move_stacks(saved_layout: Array, source_index: int, target_index: int) -> Array:
	var layout := saved_layout.duplicate(true)
	if source_index < 0 or target_index < 0 or source_index >= layout.size() or target_index >= layout.size() or source_index == target_index:
		return layout
	var source: Dictionary = layout[source_index]
	var target: Dictionary = layout[target_index]
	if source.is_empty():
		return layout
	if target.is_empty():
		layout[target_index] = source.duplicate(true)
		layout[source_index] = {}
	elif str(source.get("item_id", "")) == str(target.get("item_id", "")):
		var room := MAX_STACK_SIZE - int(target.get("count", 0))
		var moved := mini(room, int(source.get("count", 0)))
		if moved > 0:
			target["count"] = int(target.get("count", 0)) + moved
			source["count"] = int(source.get("count", 0)) - moved
			layout[target_index] = target
			layout[source_index] = {} if int(source["count"]) <= 0 else source
	else:
		layout[source_index] = target.duplicate(true)
		layout[target_index] = source.duplicate(true)
	return layout


static func split_stack(saved_layout: Array, slot_index: int) -> Array:
	return split_stack_amount(saved_layout, slot_index, 0)


static func split_stack_amount(saved_layout: Array, slot_index: int, requested_amount: int) -> Array:
	var layout := saved_layout.duplicate(true)
	if slot_index < 0 or slot_index >= layout.size():
		return layout
	var source: Dictionary = layout[slot_index]
	var count := int(source.get("count", 0))
	if source.is_empty() or count < 2:
		return layout
	var target_index := -1
	for index in range(layout.size()):
		if (layout[index] as Dictionary).is_empty():
			target_index = index
			break
	if target_index < 0:
		target_index = layout.size()
		layout.append({})
	var split_count := floori(float(count) / 2.0) if requested_amount <= 0 else mini(count - 1, requested_amount)
	if split_count <= 0:
		return layout
	source["count"] = count - split_count
	layout[slot_index] = source
	layout[target_index] = {"item_id": str(source["item_id"]), "count": split_count}
	return layout


func _get_drag_payload(index: int) -> Variant:
	var layout: Array = _game.get("inventory_layout")
	if index < 0 or index >= layout.size() or (layout[index] as Dictionary).is_empty():
		return null
	_selected_slot = index
	return {"source_index": index}


func _can_drop(target_index: int, data: Variant) -> bool:
	if not data is Dictionary or not data.has("source_index"):
		return false
	var source_index := int(data["source_index"])
	var layout: Array = _game.get("inventory_layout")
	return source_index >= 0 and source_index < layout.size() and target_index >= 0 and target_index < layout.size() and source_index != target_index


func _drop(target_index: int, data: Variant) -> void:
	if not _can_drop(target_index, data):
		return
	var layout: Array = _game.get("inventory_layout")
	_apply_layout(move_stacks(layout, int(data["source_index"]), target_index))


func _on_slot_pressed(index: int) -> void:
	if not _touch_enabled:
		_selected_slot = index
		refresh_inventory()
		return
	if _selected_slot < 0:
		_selected_slot = index
		refresh_inventory()
		return
	if _selected_slot == index:
		_selected_slot = -1
		refresh_inventory()
		return
	var layout: Array = _game.get("inventory_layout")
	_apply_layout(move_stacks(layout, _selected_slot, index))
	_selected_slot = -1
	refresh_inventory()


func _split_stack(index: int, one_item: bool = false) -> void:
	if index < 0:
		return
	var layout: Array = _game.get("inventory_layout")
	var updated := split_stack_amount(layout, index, 1) if one_item else split_stack(layout, index)
	_apply_layout(updated)
	refresh_inventory()


func _apply_layout(layout: Array) -> void:
	_game.set("inventory_layout", layout.duplicate(true))
	_layout_signature = ""


func _update_summary(inventory: Dictionary) -> void:
	var item_types := 0
	var total := 0
	for amount_variant in inventory.values():
		var amount := maxi(0, int(amount_variant))
		if amount > 0:
			item_types += 1
			total += amount
	_summary.text = "%d tipos · %d itens" % [item_types, total]


func _display_name(item_id: String) -> String:
	return str(_game.call("_item_name", item_id)) if _game != null else item_id


func _item_glyph(item_id: String) -> String:
	var item_name := _display_name(item_id)
	return item_name.substr(0, 1).to_upper()


func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", Color("f6eed2"))
	button.add_theme_stylebox_override("normal", PanelStyle.make(Color("344b43"), Color("9cae83")))
	button.add_theme_stylebox_override("hover", PanelStyle.make(Color("496452"), Color("d2bb80")))
	button.add_theme_stylebox_override("pressed", PanelStyle.make(Color("806943"), Color("eed18d")))
	return button


func _add_action_button(parent: Control, label: String, action: String) -> void:
	var button := _button(label)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(func(): action_requested.emit(action))
	parent.add_child(button)
