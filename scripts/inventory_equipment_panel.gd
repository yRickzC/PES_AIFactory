extends VBoxContainer

const EquipmentSlotScript = preload("res://scripts/inventory_equipment_slot.gd")
const EquipmentSlotArt = preload("res://scripts/equipment_slot_icon_art.gd")
const EquipmentItemArt = preload("res://scripts/equipment_item_art.gd")
const EquipmentCatalog = preload("res://scripts/player_equipment_catalog.gd")
const PanelStyle = preload("res://scripts/ui_panel_style.gd")

var _game: Node
var _inventory_panel: Control
var _touch_enabled := false
var _slots: Dictionary = {}
var _equipment_signature := ""
var _summary: Label


func setup(game: Node, touch_enabled: bool, inventory_panel: Control) -> void:
	_game = game
	_inventory_panel = inventory_panel
	_touch_enabled = touch_enabled
	add_theme_constant_override("separation", 3)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 3)
	grid.add_theme_constant_override("v_separation", 3)
	add_child(grid)
	for slot_variant in EquipmentCatalog.slots():
		var slot_key := str(slot_variant.get("key", ""))
		var slot: Button = EquipmentSlotScript.new()
		slot.custom_minimum_size = Vector2(72, 34) if touch_enabled else Vector2(92, 31)
		slot.add_theme_font_size_override("font_size", 11 if touch_enabled else 10)
		slot.call("bind", self, slot_key)
		grid.add_child(slot)
		_slots[slot_key] = slot
	_summary = Label.new()
	_summary.add_theme_font_size_override("font_size", 8 if touch_enabled else 9)
	_summary.add_theme_color_override("font_color", Color("526556"))
	add_child(_summary)
	refresh()


func refresh() -> void:
	if _game == null:
		return
	var equipment: Dictionary = _game.get("player_equipment")
	var signature := JSON.stringify(equipment)
	if signature != _equipment_signature:
		_equipment_signature = signature
		for slot_key in _slots:
			_refresh_slot(str(slot_key), equipment)
	_refresh_summary()


func _refresh_slot(slot_key: String, equipment: Dictionary) -> void:
	var item_id := str(equipment.get(slot_key, ""))
	var slot: Button = _slots[slot_key]
	var label := EquipmentCatalog.slot_label(slot_key, _touch_enabled)
	var item_name := str(_game.call("_item_name", item_id)) if not item_id.is_empty() else ""
	var effect := EquipmentCatalog.item_effect(item_id)
	slot.text = label
	slot.icon = EquipmentItemArt.texture_for(item_id) if not item_id.is_empty() else EquipmentSlotArt.texture_for_slot(slot_key)
	slot.expand_icon = true
	slot.add_theme_constant_override("icon_max_width", 18)
	slot.tooltip_text = "%s · %s\n%s" % [item_name, effect, "Toque para guardar" if _touch_enabled else "Clique para guardar"] if not item_id.is_empty() else "%s\nArraste uma peça ou selecione-a e toque aqui." % label
	slot.add_theme_color_override("font_color", Color("294333"))
	slot.add_theme_color_override("font_hover_color", Color("243d2e"))
	slot.add_theme_color_override("font_pressed_color", Color("243d2e"))
	slot.add_theme_stylebox_override("normal", PanelStyle.make(Color("a9ca83") if not item_id.is_empty() else Color("e0e8d2"), Color("426447")))
	slot.add_theme_stylebox_override("hover", PanelStyle.make(Color("f4e5aa"), Color("426447")))
	slot.add_theme_stylebox_override("pressed", PanelStyle.make(Color("b9d48d"), Color("426447")))


func _refresh_summary() -> void:
	var defense := int(_game.call("_equipment_defense"))
	var speed := roundi((float(_game.call("_equipment_movement_multiplier")) - 1.0) * 100.0)
	var reach := roundi(float(_game.call("_equipment_mining_reach_bonus")))
	_summary.text = "DEF %d · VEL +%d%% · MIN +%d" % [defense, speed, reach]


func _can_drop(slot_key: String, data: Variant) -> bool:
	if not data is Dictionary or not data.has("source_index") or _game.get("creature_battle").get("active", false):
		return false
	var layout: Array = _game.get("inventory_layout")
	var source_index := int(data["source_index"])
	if source_index < 0 or source_index >= layout.size():
		return false
	var item_id := str((layout[source_index] as Dictionary).get("item_id", ""))
	if not EquipmentCatalog.can_equip(slot_key, item_id):
		return false
	var equipment: Dictionary = _game.get("player_equipment")
	if str(equipment.get(slot_key, "")) == item_id:
		return false
	for other_slot in equipment:
		if str(other_slot) != slot_key and str(equipment[other_slot]) == item_id:
			return false
	return int((layout[source_index] as Dictionary).get("count", 0)) > 0


func _drop(slot_key: String, data: Variant) -> void:
	if data is Dictionary and data.has("source_index"):
		_equip_from_inventory(slot_key, int(data["source_index"]))


func _on_slot_pressed(slot_key: String) -> void:
	var selected_index := int(_inventory_panel.get("_selected_slot"))
	var layout: Array = _game.get("inventory_layout")
	if selected_index >= 0 and selected_index < layout.size() and not (layout[selected_index] as Dictionary).is_empty():
		_equip_from_inventory(slot_key, selected_index)
		return
	_unequip(slot_key)


func _equip_from_inventory(slot_key: String, source_index: int) -> bool:
	if not _can_drop(slot_key, {"source_index": source_index}):
		_set_status("Esse espaço não aceita a peça ou ela já está equipada.")
		return false
	var layout: Array = (_game.get("inventory_layout") as Array).duplicate(true)
	var inventory: Dictionary = (_game.get("inventory") as Dictionary).duplicate(true)
	var equipment: Dictionary = (_game.get("player_equipment") as Dictionary).duplicate(true)
	var source: Dictionary = layout[source_index]
	var item_id := str(source.get("item_id", ""))
	var source_count := int(source.get("count", 0)) - 1
	layout[source_index] = {"item_id": item_id, "count": source_count} if source_count > 0 else {}
	inventory[item_id] = maxi(0, int(inventory.get(item_id, 0)) - 1)
	var previous_item := str(equipment.get(slot_key, ""))
	if not previous_item.is_empty():
		inventory[previous_item] = int(inventory.get(previous_item, 0)) + 1
		_insert_one(layout, previous_item)
	equipment[slot_key] = item_id
	_apply(inventory, layout, equipment)
	_set_status("%s equipado: %s." % [str(_game.call("_item_name", item_id)).capitalize(), EquipmentCatalog.item_effect(item_id)])
	return true


func _unequip(slot_key: String) -> void:
	if bool(_game.get("creature_battle").get("active", false)):
		_set_status("Troque equipamento depois da batalha.")
		return
	var equipment: Dictionary = (_game.get("player_equipment") as Dictionary).duplicate(true)
	var item_id := str(equipment.get(slot_key, ""))
	if item_id.is_empty():
		_set_status("Arraste uma peça para %s." % EquipmentCatalog.slot_label(slot_key))
		return
	var inventory: Dictionary = (_game.get("inventory") as Dictionary).duplicate(true)
	var layout: Array = (_game.get("inventory_layout") as Array).duplicate(true)
	inventory[item_id] = int(inventory.get(item_id, 0)) + 1
	_insert_one(layout, item_id)
	equipment[slot_key] = ""
	_apply(inventory, layout, equipment)
	_set_status("%s voltou para a mochila." % str(_game.call("_item_name", item_id)).capitalize())


func _insert_one(layout: Array, item_id: String) -> void:
	for index in range(layout.size()):
		var stack: Dictionary = layout[index]
		if str(stack.get("item_id", "")) == item_id and int(stack.get("count", 0)) < 64:
			stack["count"] = int(stack["count"]) + 1
			layout[index] = stack
			return
	for index in range(layout.size()):
		if (layout[index] as Dictionary).is_empty():
			layout[index] = {"item_id": item_id, "count": 1}
			return
	layout.append({"item_id": item_id, "count": 1})


func _apply(inventory: Dictionary, layout: Array, equipment: Dictionary) -> void:
	_game.set("inventory", inventory)
	_game.set("inventory_layout", layout)
	_game.set("player_equipment", equipment)
	_inventory_panel.set("_selected_slot", -1)
	_inventory_panel.set("_layout_signature", "")
	_inventory_panel.call("refresh_inventory")
	_game.call("queue_redraw")


func _set_status(message: String) -> void:
	_game.set("status_message", message)
	_game.call("_refresh_hud")
	refresh()
