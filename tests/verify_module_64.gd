extends "res://tests/verify_module_63.gd"

const EquipmentCatalog = preload("res://scripts/player_equipment_catalog.gd")


func _verify_core_34() -> bool:
	var input := {
		"head": "iron_vest",
		"chest": "copper_cap",
		"legs": "field_boots",
		"accessory_1": "guard_brooch",
		"accessory_2": "guard_brooch",
		"accessory_3": "runner_charm",
	}
	var normalized := EquipmentCatalog.normalize_equipment(input)
	var slots_ok := str(normalized.get("head", "")) == "" and str(normalized.get("chest", "")) == "" and str(normalized.get("legs", "")) == "field_boots" and str(normalized.get("accessory_1", "")) == "guard_brooch" and str(normalized.get("accessory_2", "")) == "" and str(normalized.get("accessory_3", "")) == "runner_charm"
	var defense_ok := EquipmentCatalog.total_defense({"head": "copper_cap", "chest": "iron_vest"}) == 3
	var damage_ok := EquipmentCatalog.damage_taken(4, {"chest": "iron_vest", "accessory_1": "guard_brooch"}) == 1
	damage_ok = damage_ok and EquipmentCatalog.damage_taken(2, {"accessory_1": "guard_brooch"}) == 1
	damage_ok = damage_ok and EquipmentCatalog.damage_taken(1, {"head": "copper_cap", "accessory_1": "guard_brooch"}) == 1
	return _expect(slots_ok and defense_ok and damage_ok, "Update 0.97 should normalize equipment by slot, reject duplicate pieces, sum defense and keep at least one damage (slots=%s defense=%s damage=%s)." % [slots_ok, defense_ok, damage_ok])
