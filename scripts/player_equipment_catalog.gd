extends RefCounted

const SLOT_DATA := [
	{"key": "head", "type": "head", "label": "Cabeça"},
	{"key": "chest", "type": "chest", "label": "Peito"},
	{"key": "legs", "type": "legs", "label": "Pernas"},
	{"key": "accessory_1", "type": "accessory", "label": "Acessório 1"},
	{"key": "accessory_2", "type": "accessory", "label": "Acessório 2"},
	{"key": "accessory_3", "type": "accessory", "label": "Acessório 3"},
]

const ITEM_DATA := {
	"field_boots": {"slot": "legs", "name": "botas de trilha", "effect": "+15% velocidade", "speed": 0.15},
	"guard_brooch": {"slot": "accessory", "name": "broche de guarda", "effect": "reduz em 1 golpes de 2 ou mais", "damage_reduction": 1},
	"copper_cap": {"slot": "head", "name": "capacete de cobre", "effect": "+1 defesa", "defense": 1},
	"iron_helmet": {"slot": "head", "name": "elmo de ferro", "effect": "+2 defesa", "defense": 2},
	"copper_cuirass": {"slot": "chest", "name": "peitoral de cobre", "effect": "+1 defesa", "defense": 1},
	"iron_vest": {"slot": "chest", "name": "peitoral de ferro", "effect": "+2 defesa", "defense": 2},
	"copper_greaves": {"slot": "legs", "name": "grevas de cobre", "effect": "+1 defesa", "defense": 1},
	"iron_greaves": {"slot": "legs", "name": "grevas de ferro", "effect": "+2 defesa", "defense": 2},
	"impulse_charm": {"slot": "accessory", "name": "amuleto de impulso", "effect": "-35% recarga da esquiva", "dodge_cooldown_multiplier": 0.65},
	"vector_leap_charm": {"slot": "accessory", "name": "amuleto de salto", "effect": "salto e segundo impulso sobre água", "double_leap": true},
	"runner_charm": {"slot": "accessory", "name": "amuleto de corrida", "effect": "+10% velocidade", "speed": 0.1},
	"prospector_charm": {"slot": "accessory", "name": "pingente de prospecção", "effect": "+1 tile de alcance para minerar", "mining_reach": 1.0},
}

const RECIPE_DATA := [
	{"action": "craft_field_boots", "item_id": "field_boots", "title": "Botas", "cost": "1 placa de ferro + 2 fios Cu", "ingredients": ["iron_plate", "copper_wire", "copper_wire"]},
	{"action": "craft_guard_brooch", "item_id": "guard_brooch", "title": "Broche", "cost": "1 circuito + 1 placa de ferro", "ingredients": ["circuit", "iron_plate"]},
	{"action": "craft_copper_cap", "item_id": "copper_cap", "title": "Capacete", "cost": "2 placas Cu + 1 placa Fe", "ingredients": ["copper_plate", "copper_plate", "iron_plate"]},
	{"action": "craft_iron_helmet", "item_id": "iron_helmet", "title": "Elmo de ferro", "cost": "2 placas de ferro + 1 fio Cu", "ingredients": ["iron_plate", "iron_plate", "copper_wire"]},
	{"action": "craft_copper_cuirass", "item_id": "copper_cuirass", "title": "Peitoral de cobre", "cost": "3 placas de cobre", "ingredients": ["copper_plate", "copper_plate", "copper_plate"]},
	{"action": "craft_iron_vest", "item_id": "iron_vest", "title": "Peitoral", "cost": "3 placas de ferro", "ingredients": ["iron_plate", "iron_plate", "iron_plate"]},
	{"action": "craft_copper_greaves", "item_id": "copper_greaves", "title": "Grevas de cobre", "cost": "2 placas de cobre + 1 fio Cu", "ingredients": ["copper_plate", "copper_plate", "copper_wire"]},
	{"action": "craft_iron_greaves", "item_id": "iron_greaves", "title": "Grevas de ferro", "cost": "3 placas de ferro", "ingredients": ["iron_plate", "iron_plate", "iron_plate"]},
	{"action": "craft_impulse_charm", "item_id": "impulse_charm", "title": "Amuleto de impulso", "cost": "1 chapa de aço + 1 circuito + 1 fio Cu", "ingredients": ["steel_plate", "circuit", "copper_wire"]},
	{"action": "craft_vector_leap_charm", "item_id": "vector_leap_charm", "title": "Salto vetorial", "cost": "1 bronze + 1 circuito + 1 fio Ni", "ingredients": ["bronze_bar", "circuit", "nickel_wire"]},
	{"action": "craft_runner_charm", "item_id": "runner_charm", "title": "Amuleto", "cost": "2 fios Cu + 1 circuito", "ingredients": ["copper_wire", "copper_wire", "circuit"]},
	{"action": "craft_prospector_charm", "item_id": "prospector_charm", "title": "Prospecção", "cost": "1 pedra + 1 placa Cu", "ingredients": ["stone", "copper_plate"]},
]


static func slots() -> Array:
	return SLOT_DATA.duplicate(true)


static func empty_equipment() -> Dictionary:
	var equipment := {}
	for slot_variant in SLOT_DATA:
		equipment[str(slot_variant.get("key", ""))] = ""
	return equipment


static func slot_type(slot_key: String) -> String:
	for slot_variant in SLOT_DATA:
		if str(slot_variant.get("key", "")) == slot_key:
			return str(slot_variant.get("type", ""))
	return ""


static func slot_label(slot_key: String, compact: bool = false) -> String:
	for slot_variant in SLOT_DATA:
		if str(slot_variant.get("key", "")) == slot_key:
			var label := str(slot_variant.get("label", slot_key))
			return label.replace("Acessório", "Acess.") if compact else label
	return slot_key


static func can_equip(slot_key: String, item_id: String) -> bool:
	var item: Dictionary = ITEM_DATA.get(item_id, {})
	return not item.is_empty() and str(item.get("slot", "")) == slot_type(slot_key)


static func normalize_equipment(value: Variant) -> Dictionary:
	var source: Dictionary = value if value is Dictionary else {}
	var normalized := empty_equipment()
	var seen := {}
	for slot_variant in SLOT_DATA:
		var slot_key := str(slot_variant.get("key", ""))
		var item_id := str(source.get(slot_key, ""))
		if can_equip(slot_key, item_id) and not seen.has(item_id):
			normalized[slot_key] = item_id
			seen[item_id] = true
	return normalized


static func item_name(item_id: String) -> String:
	return str(ITEM_DATA.get(item_id, {}).get("name", ""))


static func item_effect(item_id: String) -> String:
	return str(ITEM_DATA.get(item_id, {}).get("effect", ""))


static func defense_bonus(item_id: String) -> int:
	return int(ITEM_DATA.get(item_id, {}).get("defense", 0))


static func total_defense(equipment: Variant) -> int:
	var result := 0
	for item_variant in normalize_equipment(equipment).values():
		result += defense_bonus(str(item_variant))
	return result


static func damage_reduction_bonus(item_id: String) -> int:
	return int(ITEM_DATA.get(item_id, {}).get("damage_reduction", 0))


static func damage_taken(raw_damage: int, equipment: Variant) -> int:
	var normalized := normalize_equipment(equipment)
	var damage := maxi(1, raw_damage - total_defense(normalized))
	if raw_damage >= 2:
		for item_variant in normalized.values():
			damage = maxi(1, damage - damage_reduction_bonus(str(item_variant)))
	return damage


static func movement_bonus(item_id: String) -> float:
	return float(ITEM_DATA.get(item_id, {}).get("speed", 0.0))


static func mining_reach_bonus(item_id: String) -> float:
	return float(ITEM_DATA.get(item_id, {}).get("mining_reach", 0.0))


static func dodge_cooldown_multiplier(item_id: String) -> float:
	return clampf(float(ITEM_DATA.get(item_id, {}).get("dodge_cooldown_multiplier", 1.0)), 0.45, 1.0)


static func equipment_dodge_cooldown_multiplier(equipment: Variant) -> float:
	var multiplier := 1.0
	for item_variant in normalize_equipment(equipment).values():
		multiplier *= dodge_cooldown_multiplier(str(item_variant))
	return clampf(multiplier, 0.45, 1.0)


static func recipes() -> Array:
	return RECIPE_DATA.duplicate(true)


static func recipe_for_action(action: String) -> Dictionary:
	for recipe_variant in RECIPE_DATA:
		if str(recipe_variant.get("action", "")) == action:
			return recipe_variant.duplicate(true)
	return {}
