extends RefCounted

const SWORD := "stone_sword"
const HAMMER := "stone_hammer"
const WEAPONS: Array[String] = [SWORD, HAMMER]


static func equipped_weapon(game: Node) -> String:
	var inventory: Dictionary = game.get("inventory")
	var layout: Array = game.get("inventory_layout")
	var selected := int(game.get("selected_hotbar_index"))
	if selected >= 0 and selected < layout.size() and layout[selected] is Dictionary:
		var item_id := str((layout[selected] as Dictionary).get("item_id", ""))
		if WEAPONS.has(item_id) and int(inventory.get(item_id, 0)) > 0:
			return item_id
	if int(inventory.get(HAMMER, 0)) > 0 and int(inventory.get(SWORD, 0)) <= 0:
		return HAMMER
	return SWORD if int(inventory.get(SWORD, 0)) > 0 else ""


static func attack_damage(weapon_id: String) -> int:
	match weapon_id:
		SWORD: return 2
		HAMMER: return 3
	return 1


static func attack_reach(weapon_id: String) -> float:
	return 38.0 if weapon_id == HAMMER else 52.0


static func attack_cooldown(weapon_id: String) -> float:
	return 0.76 if weapon_id == HAMMER else 0.42
