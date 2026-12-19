extends "res://scripts/game_module_37.gd"


func _on_mobile_action(action: String) -> void:
	if action == "craft_field_boots":
		_craft_field_boots()
	elif action == "craft_guard_brooch":
		_craft_guard_brooch()
	super._on_mobile_action(action)


func _generate_world() -> void:
	super._generate_world()
	player_equipment = {"legs": "", "accessory": ""}


func _deserialize_player_equipment(payload: Dictionary, saved_version: int) -> Dictionary:
	var equipment := {"legs": "", "accessory": ""}
	if saved_version < 44:
		return equipment
	var saved: Variant = payload.get("player_equipment", {})
	if not saved is Dictionary:
		return equipment
	if str(saved.get("legs", "")) == "field_boots":
		equipment["legs"] = "field_boots"
	if str(saved.get("accessory", "")) == "guard_brooch":
		equipment["accessory"] = "guard_brooch"
	return equipment


func _craft_field_boots() -> void:
	if creature_battle.get("active", false):
		status_message = "Fabrique equipamento depois da batalha."
		return
	if int(inventory.get("iron_plate", 0)) < 1 or int(inventory.get("copper_wire", 0)) < 2:
		status_message = "Botas de trilha precisam de 1 placa de ferro e 2 fios de cobre."
		return
	inventory["iron_plate"] = int(inventory["iron_plate"]) - 1
	inventory["copper_wire"] = int(inventory["copper_wire"]) - 2
	inventory["field_boots"] = int(inventory.get("field_boots", 0)) + 1
	status_message = "Botas de trilha fabricadas: +15% de velocidade ao equipar em Pernas."


func _craft_guard_brooch() -> void:
	if creature_battle.get("active", false):
		status_message = "Fabrique equipamento depois da batalha."
		return
	if int(inventory.get("circuit", 0)) < 1 or int(inventory.get("iron_plate", 0)) < 1:
		status_message = "Broche de guarda precisa de 1 circuito e 1 placa de ferro."
		return
	inventory["circuit"] = int(inventory["circuit"]) - 1
	inventory["iron_plate"] = int(inventory["iron_plate"]) - 1
	inventory["guard_brooch"] = int(inventory.get("guard_brooch", 0)) + 1
	status_message = "Broche de guarda fabricado: reduz golpes fortes em 1 ao equipar."


func _equipment_movement_multiplier() -> float:
	return 1.15 if str(player_equipment.get("legs", "")) == "field_boots" else 1.0


func _damage_player(amount: int) -> void:
	var adjusted_damage := maxi(1, amount - 1) if str(player_equipment.get("accessory", "")) == "guard_brooch" and amount >= 2 else amount
	super._damage_player(adjusted_damage)
