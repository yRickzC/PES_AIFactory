extends PanelContainer

const HotbarSlot = preload("res://scripts/item_hotbar_slot.gd")
const InventoryPanel = preload("res://scripts/inventory_panel.gd")

signal slot_selected(index: int)

var _touch_enabled: bool = false
var _slots: Array[Button] = []
var _game: Node
var _touch_slot_width := 34.0


func setup(game: Node, touch_enabled: bool) -> void:
	_game = game
	_touch_enabled = touch_enabled
	add_theme_stylebox_override("panel", _panel_style())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	add_child(row)
	for index in range(9):
		var slot := HotbarSlot.new()
		slot.selected.connect(_on_slot_selected)
		_slots.append(slot)
		row.add_child(slot)
	refresh(game)


func refresh(game: Node) -> void:
	_game = game
	if _slots.is_empty():
		return
	var inventory: Dictionary = game.get("inventory")
	var layout: Array = game.get("inventory_layout")
	if not _layout_matches_inventory(layout, inventory):
		layout = InventoryPanel.normalize_layout(layout, inventory)
		game.set("inventory_layout", layout.duplicate(true))
	var selected := int(game.get("selected_hotbar_index"))
	for index in range(_slots.size()):
		var stack: Dictionary = layout[index] if index < layout.size() else {}
		var item_id := str(stack.get("item_id", ""))
		var count := mini(int(stack.get("count", 0)), int(inventory.get(item_id, 0)))
		var display_name := str(game.call("_item_name", item_id)) if not item_id.is_empty() else ""
		(_slots[index] as Node).call("bind", index, item_id, count, selected == index, _touch_enabled, display_name, _touch_slot_width)


func fit_touch_slots(available_width: float) -> void:
	if not _touch_enabled or _slots.is_empty():
		return
	_touch_slot_width = minf(34.0, maxf(22.0, (available_width - 40.0) / _slots.size()))
	refresh(_game)


func _layout_matches_inventory(layout: Array, inventory: Dictionary) -> bool:
	var totals: Dictionary = {}
	for stack_variant in layout:
		if not stack_variant is Dictionary:
			continue
		var stack: Dictionary = stack_variant
		var item_id := str(stack.get("item_id", ""))
		totals[item_id] = int(totals.get(item_id, 0)) + int(stack.get("count", 0))
	for item_variant in inventory:
		var item_id := str(item_variant)
		if int(inventory[item_variant]) != int(totals.get(item_id, 0)):
			return false
	return true


func _on_slot_selected(index: int) -> void:
	if _game != null:
		_game.set("selected_hotbar_index", index)
		var player: Node = _game.get_node_or_null("Player")
		if player != null:
			player.queue_redraw()
	refresh(_game)
	slot_selected.emit(index)


func _panel_style() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.2, 0.13, 0.92)
	style.border_color = Color("b5db7a")
	style.set_border_width_all(2)
	style.set_corner_radius_all(0)
	style.content_margin_left = 4.0
	style.content_margin_top = 4.0
	style.content_margin_right = 4.0
	style.content_margin_bottom = 4.0
	return style
