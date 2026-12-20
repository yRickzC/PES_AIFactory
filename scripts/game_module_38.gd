extends "res://scripts/game_module_37.gd"

const EquipmentCatalog = preload("res://scripts/player_equipment_catalog.gd")


func _on_mobile_action(action: String) -> void:
	var recipe := EquipmentCatalog.recipe_for_action(action)
	if not recipe.is_empty():
		_craft_equipment_recipe(recipe)
	super._on_mobile_action(action)


func _generate_world() -> void:
	super._generate_world()
	player_equipment = EquipmentCatalog.empty_equipment()


func _deserialize_player_equipment(payload: Dictionary, saved_version: int) -> Dictionary:
	var equipment := EquipmentCatalog.empty_equipment()
	if saved_version < 44:
		return equipment
	var saved: Variant = payload.get("player_equipment", {})
	if not saved is Dictionary:
		return equipment
	for slot_variant in EquipmentCatalog.slots():
		var slot_key := str(slot_variant.get("key", ""))
		var item_id := str(saved.get(slot_key, ""))
		if slot_key == "accessory_1" and item_id.is_empty():
			item_id = str(saved.get("accessory", ""))
		if EquipmentCatalog.can_equip(slot_key, item_id) and not equipment.values().has(item_id):
			equipment[slot_key] = item_id
	return equipment


func _craft_equipment_recipe(recipe: Dictionary) -> void:
	if creature_battle.get("active", false):
		status_message = "Fabrique equipamento depois da batalha."
		return
	var costs := {}
	for material_variant in recipe.get("ingredients", []):
		var material := str(material_variant)
		costs[material] = int(costs.get(material, 0)) + 1
	for material in costs:
		if int(inventory.get(material, 0)) < int(costs[material]):
			status_message = "Faltam materiais para fabricar %s: %s." % [_item_name(str(recipe.get("item_id", ""))), _cost_text(costs)]
			return
	for material in costs:
		inventory[material] = int(inventory.get(material, 0)) - int(costs[material])
	var item_id := str(recipe.get("item_id", ""))
	inventory[item_id] = int(inventory.get(item_id, 0)) + 1
	status_message = "%s fabricado: %s." % [_item_name(item_id).capitalize(), EquipmentCatalog.item_effect(item_id)]
	_refresh_hud()
	queue_redraw()


func _equipment_movement_multiplier() -> float:
	var bonus := 0.0
	for item_variant in player_equipment.values():
		bonus += EquipmentCatalog.movement_bonus(str(item_variant))
	return 1.0 + minf(0.30, bonus)


func _equipment_defense() -> int:
	var defense := 0
	for item_variant in player_equipment.values():
		defense += EquipmentCatalog.defense_bonus(str(item_variant))
	return defense


func _equipment_mining_reach_bonus() -> float:
	var bonus := 0.0
	for item_variant in player_equipment.values():
		bonus += EquipmentCatalog.mining_reach_bonus(str(item_variant))
	return bonus


func _equipment_dodge_cooldown_multiplier() -> float:
	return EquipmentCatalog.equipment_dodge_cooldown_multiplier(player_equipment)


func _item_name(kind: String) -> String:
	var gear_name := EquipmentCatalog.item_name(kind)
	return gear_name if not gear_name.is_empty() else super._item_name(kind)


func _damage_player(amount: int) -> void:
	var adjusted_damage := maxi(1, amount - _equipment_defense())
	if amount >= 2 and player_equipment.values().has("guard_brooch"):
		adjusted_damage = maxi(1, adjusted_damage - 1)
	super._damage_player(adjusted_damage)
