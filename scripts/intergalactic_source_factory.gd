extends RefCounted

const ORE_DEPOSIT_BASE: int = 36
const ORE_DEPOSIT_VARIANTS: int = 13
const ORE_BUFFER_CAPACITY: int = 8


static func initial_state(seed: int) -> Dictionary:
	var deposit := ORE_DEPOSIT_BASE + posmod(seed * 104729 + 353, ORE_DEPOSIT_VARIANTS)
	return {
		"ore_deposit": deposit,
		"ore_remaining": deposit,
		"ore_buffer": 0,
		"total_ore_mined": 0,
		"total_plates_smelted": 0,
		"last_cycle": -1,
	}


static func clean_state(value: Variant, seed: int) -> Dictionary:
	var cleaned := initial_state(seed)
	if not value is Dictionary:
		return cleaned
	var deposit := int(cleaned["ore_deposit"])
	var remaining := clampi(int(value.get("ore_remaining", deposit)), 0, deposit)
	var mined := clampi(int(value.get("total_ore_mined", deposit - remaining)), 0, deposit - remaining)
	var smelted := clampi(int(value.get("total_plates_smelted", mined)), 0, mined)
	cleaned["ore_remaining"] = remaining
	cleaned["total_ore_mined"] = mined
	cleaned["total_plates_smelted"] = smelted
	cleaned["ore_buffer"] = clampi(int(value.get("ore_buffer", mined - smelted)), 0, mini(ORE_BUFFER_CAPACITY, mined - smelted))
	cleaned["last_cycle"] = maxi(-1, int(value.get("last_cycle", -1)))
	return cleaned


static func migrate_legacy(seed: int, legacy_smelted: int, last_cycle: int) -> Dictionary:
	var migrated := initial_state(seed)
	var deposit := int(migrated["ore_deposit"])
	var smelted := clampi(legacy_smelted, 0, deposit)
	migrated["ore_remaining"] = deposit - smelted
	migrated["total_ore_mined"] = smelted
	migrated["total_plates_smelted"] = smelted
	migrated["last_cycle"] = maxi(-1, last_cycle)
	return migrated


static func process_cycle(value: Dictionary, cycle: int, source_stock: int, source_capacity: int, batch_size: int) -> Dictionary:
	var factory := value.duplicate(true)
	if cycle <= int(factory.get("last_cycle", -1)):
		return {"state": factory, "mined": 0, "smelted": 0}
	var open_output := maxi(0, source_capacity - source_stock)
	var buffer := clampi(int(factory.get("ore_buffer", 0)), 0, ORE_BUFFER_CAPACITY)
	var remaining := maxi(0, int(factory.get("ore_remaining", 0)))
	var mined := mini(mini(batch_size, remaining), mini(ORE_BUFFER_CAPACITY - buffer, open_output))
	remaining -= mined
	buffer += mined
	var smelted := mini(mini(batch_size, buffer), open_output)
	buffer -= smelted
	factory["ore_remaining"] = remaining
	factory["ore_buffer"] = buffer
	factory["total_ore_mined"] = int(factory.get("total_ore_mined", 0)) + mined
	factory["total_plates_smelted"] = int(factory.get("total_plates_smelted", 0)) + smelted
	factory["last_cycle"] = cycle
	return {"state": factory, "mined": mined, "smelted": smelted}
