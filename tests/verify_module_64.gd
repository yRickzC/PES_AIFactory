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
	var armor_recipes := EquipmentCatalog.recipes()
	var complete_loadout := {"head": "iron_helmet", "chest": "iron_vest", "legs": "iron_greaves", "accessory_1": "guard_brooch", "accessory_2": "impulse_charm"}
	var tier_ok := EquipmentCatalog.can_equip("head", "iron_helmet") and EquipmentCatalog.can_equip("chest", "copper_cuirass") and EquipmentCatalog.can_equip("legs", "copper_greaves") and EquipmentCatalog.can_equip("legs", "iron_greaves") and EquipmentCatalog.can_equip("accessory_2", "impulse_charm") and armor_recipes.size() == 11
	var complete_defense_ok := EquipmentCatalog.total_defense(complete_loadout) == 6 and EquipmentCatalog.damage_taken(7, complete_loadout) == 1
	var mobility_ok := is_equal_approx(EquipmentCatalog.equipment_dodge_cooldown_multiplier(complete_loadout), 0.65) and is_equal_approx(EquipmentCatalog.equipment_dodge_cooldown_multiplier({"accessory_1": "runner_charm"}), 1.0)
	return _expect(slots_ok and defense_ok and damage_ok and tier_ok and complete_defense_ok and mobility_ok, "Update 0.99 should normalize armor and accessory slots, preserve PvP mitigation and derive faster dodge cooldown from gear (slots=%s defense=%s tiers=%s full=%s mobility=%s)." % [slots_ok, defense_ok, tier_ok, complete_defense_ok, mobility_ok])
