extends VBoxContainer

const EquipmentSlotScript = preload("res://scripts/inventory_equipment_slot.gd")
const EquipmentItemArt = preload("res://scripts/equipment_item_art.gd")
const PanelStyle = preload("res://scripts/ui_panel_style.gd")

var _game: Node
var _inventory_panel: Control
var _slots: Dictionary = {}
var _equipment_signature := ""


func setup(game: Node, touch_enabled: bool, inventory_panel: Control) -> void:
	_game = game
	_inventory_panel = inventory_panel
	add_theme_constant_override("separation", 3)
	var slot_names := {"legs": "Pernas", "accessory": "Acessório"}
	for slot_key in ["legs", "accessory"]:
		var slot: Button = EquipmentSlotScript.new()
		slot.custom_minimum_size = Vector2(92, 31) if not touch_enabled else Vector2(66, 28)
		slot.add_theme_font_size_override("font_size", 9 if touch_enabled else 10)
		slot.call("bind", self, slot_key)
		add_child(slot)
		_slots[slot_key] = slot
	refresh()


func refresh() -> void:
	if _game == null:
		return
	var equipment: Dictionary = _game.get("player_equipment")
	var signature := JSON.stringify(equipment)
	if signature == _equipment_signature:
		return
	_equipment_signature = signature
	for slot_key in _slots:
		var item_id := str(equipment.get(slot_key, ""))
		var slot: Button = _slots[slot_key]
		var item_name := "Botas de trilha" if slot_key == "legs" else "Broche de guarda"
		var label := "Pernas" if slot_key == "legs" else "Acessório"
		var effect := "+15% velocidade" if slot_key == "legs" else "-1 em golpes fortes"
		slot.text = "%s %s" % [label, "✓" if not item_id.is_empty() else "+"]
		slot.icon = EquipmentItemArt.texture_for(item_id) if not item_id.is_empty() else null
		slot.tooltip_text = "%s · %s\n%s" % [item_name, effect, "Clique para guardar" if not item_id.is_empty() else "Arraste um item ou selecione-o e toque aqui"]
		slot.add_theme_stylebox_override("normal", PanelStyle.make(Color("a9ca83") if not item_id.is_empty() else Color("e0e8d2"), Color("426447")))


func _item_for_slot(slot_key: String) -> String:
	return "field_boots" if slot_key == "legs" else "guard_brooch" if slot_key == "accessory" else ""


func _can_drop(slot_key: String, data: Variant) -> bool:
	if not data is Dictionary or not data.has("source_index") or _game.get("creature_battle").get("active", false):
		return false
	var layout: Array = _game.get("inventory_layout")
	var source_index := int(data["source_index"])
	if source_index < 0 or source_index >= layout.size():
		return false
	return str((layout[source_index] as Dictionary).get("item_id", "")) == _item_for_slot(slot_key)


func _drop(slot_key: String, data: Variant) -> void:
	if _can_drop(slot_key, data):
		_equip_from_inventory(slot_key, int(data["source_index"]))


func _on_slot_pressed(slot_key: String) -> void:
	var selected_index := int(_inventory_panel.get("_selected_slot"))
	var layout: Array = _game.get("inventory_layout")
	if selected_index >= 0 and selected_index < layout.size() and not (layout[selected_index] as Dictionary).is_empty():
		if _equip_from_inventory(slot_key, selected_index):
			return
		return
	_unequip(slot_key)


func _equip_from_inventory(slot_key: String, source_index: int) -> bool:
	if bool(_game.get("creature_battle").get("active", false)):
		_set_status("Troque equipamento depois da batalha.")
		return false
	var layout: Array = (_game.get("inventory_layout") as Array).duplicate(true)
	var inventory: Dictionary = (_game.get("inventory") as Dictionary).duplicate(true)
	var equipment: Dictionary = (_game.get("player_equipment") as Dictionary).duplicate(true)
	if source_index < 0 or source_index >= layout.size():
		return false
	var source: Dictionary = layout[source_index]
	var item_id := str(source.get("item_id", ""))
	if item_id != _item_for_slot(slot_key) or int(source.get("count", 0)) <= 0:
		_set_status("Esse espaço aceita %s." % ("botas de trilha" if slot_key == "legs" else "broche de guarda"))
		return false
	var previous_item := str(equipment.get(slot_key, ""))
	if previous_item == item_id:
		_set_status("Esse item já está equipado.")
		return false
	var source_count := int(source.get("count", 0)) - 1
	layout[source_index] = {"item_id": item_id, "count": source_count} if source_count > 0 else {}
	inventory[item_id] = maxi(0, int(inventory.get(item_id, 0)) - 1)
	if not previous_item.is_empty():
		inventory[previous_item] = int(inventory.get(previous_item, 0)) + 1
		if not _insert_one(layout, previous_item):
			_set_status("Não foi possível devolver a peça equipada à mochila.")
			return false
	equipment[slot_key] = item_id
	_apply(inventory, layout, equipment)
	_set_status("%s equipado: %s." % ["Botas de trilha" if slot_key == "legs" else "Broche de guarda", "+15% velocidade" if slot_key == "legs" else "-1 em golpes de 2 ou mais"])
	return true


func _unequip(slot_key: String) -> void:
	if bool(_game.get("creature_battle").get("active", false)):
		_set_status("Troque equipamento depois da batalha.")
		return
	var equipment: Dictionary = (_game.get("player_equipment") as Dictionary).duplicate(true)
	var item_id := str(equipment.get(slot_key, ""))
	if item_id.is_empty():
		_set_status("Fabrique %s e arraste-o até este espaço." % ("Botas de trilha" if slot_key == "legs" else "Broche de guarda"))
		return
	var inventory: Dictionary = (_game.get("inventory") as Dictionary).duplicate(true)
	var layout: Array = (_game.get("inventory_layout") as Array).duplicate(true)
	inventory[item_id] = int(inventory.get(item_id, 0)) + 1
	if not _insert_one(layout, item_id):
		_set_status("Não foi possível devolver a peça equipada à mochila.")
		return
	equipment[slot_key] = ""
	_apply(inventory, layout, equipment)
	_set_status("%s voltou para a mochila." % ("Botas de trilha" if slot_key == "legs" else "Broche de guarda"))


func _insert_one(layout: Array, item_id: String) -> bool:
	for index in range(layout.size()):
		var stack: Dictionary = layout[index]
		if str(stack.get("item_id", "")) == item_id and int(stack.get("count", 0)) < 64:
			stack["count"] = int(stack["count"]) + 1
			layout[index] = stack
			return true
	for index in range(layout.size()):
		if (layout[index] as Dictionary).is_empty():
			layout[index] = {"item_id": item_id, "count": 1}
			return true
	layout.append({"item_id": item_id, "count": 1})
	return true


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
