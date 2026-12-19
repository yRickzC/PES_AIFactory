extends "res://scripts/game_module_29.gd"

const BLACKSMITH_SMELTER_BUFFER_CAPACITY := 6
const BLACKSMITH_SUPPLY_INTERVAL_SECONDS := 1.0


func _advance_factory_processing(cell: Vector2i, building: Dictionary, kind: String, delta: float) -> bool:
	if kind == "smelter":
		_advance_blacksmith_smelter_supply(cell, building, delta)
	return super._advance_factory_processing(cell, building, kind, delta)


func _advance_blacksmith_smelter_supply(cell: Vector2i, building: Dictionary, delta: float) -> void:
	if _active_smelter_worker(cell).is_empty():
		building.erase("blacksmith_supply_timer")
		buildings[cell] = building
		return
	var ore_buffer: Dictionary = building.get("ore_buffer", {})
	var recipe_mode := _normalize_smelter_recipe_mode(building.get("smelter_recipe_mode", "automatic"))
	if _ore_buffer_count(ore_buffer) >= BLACKSMITH_SMELTER_BUFFER_CAPACITY or not _smelter_product(ore_buffer, recipe_mode).is_empty():
		building["blacksmith_supply_timer"] = 0.0
		buildings[cell] = building
		return
	var supply_timer := maxf(0.0, float(building.get("blacksmith_supply_timer", 0.0))) + maxf(0.0, delta)
	while supply_timer >= BLACKSMITH_SUPPLY_INTERVAL_SECONDS:
		if not _blacksmith_transfer_smelter_ore(cell, ore_buffer, recipe_mode):
			supply_timer = 0.0
			break
		supply_timer -= BLACKSMITH_SUPPLY_INTERVAL_SECONDS
		if _ore_buffer_count(ore_buffer) >= BLACKSMITH_SMELTER_BUFFER_CAPACITY or not _smelter_product(ore_buffer, recipe_mode).is_empty():
			supply_timer = 0.0
			break
	building["ore_buffer"] = ore_buffer
	building["blacksmith_supply_timer"] = supply_timer
	buildings[cell] = building


func _blacksmith_transfer_smelter_ore(cell: Vector2i, ore_buffer: Dictionary, recipe_mode: String) -> bool:
	var candidates := _blacksmith_smelter_ore_candidates(ore_buffer, recipe_mode)
	if candidates.is_empty():
		return false
	for direction in DIRECTIONS:
		var depot_cell: Vector2i = cell + direction
		if not buildings.has(depot_cell) or str(buildings[depot_cell].get("kind", "")) != "storage_depot":
			continue
		var depot: Dictionary = buildings[depot_cell]
		var stored_items := _normalize_storage_buffer(depot.get("stored_items", {}))
		var selected_ore := ""
		for candidate_variant in candidates:
			var candidate := str(candidate_variant)
			if ORE_KINDS.has(candidate) and int(stored_items.get(candidate, 0)) > 0:
				selected_ore = candidate
				break
		if selected_ore.is_empty():
			continue
		stored_items[selected_ore] = int(stored_items[selected_ore]) - 1
		if int(stored_items[selected_ore]) <= 0:
			stored_items.erase(selected_ore)
		depot["stored_items"] = stored_items
		buildings[depot_cell] = depot
		ore_buffer[selected_ore] = int(ore_buffer.get(selected_ore, 0)) + 1
		return true
	return false


func _blacksmith_smelter_ore_candidates(ore_buffer: Dictionary, recipe_mode: String) -> Array:
	match recipe_mode:
		"copper_plate":
			return [] if int(ore_buffer.get("copper_ore", 0)) > 0 or int(ore_buffer.get("carbon_ore", 0)) > 0 else ["copper_ore", "carbon_ore"]
		"iron_plate":
			return [] if int(ore_buffer.get("iron_ore", 0)) > 0 else ["iron_ore"]
		"steel_plate":
			var missing_steel: Array[String] = []
			if int(ore_buffer.get("iron_ore", 0)) <= 0:
				missing_steel.append("iron_ore")
			if int(ore_buffer.get("carbon_ore", 0)) <= 0:
				missing_steel.append("carbon_ore")
			return missing_steel
		"silicon_wafer":
			return [] if int(ore_buffer.get("silicon_ore", 0)) > 0 else ["silicon_ore"]
		"aluminum_plate":
			return [] if int(ore_buffer.get("aluminum_ore", 0)) > 0 else ["aluminum_ore"]
		"nichrome_bar":
			var missing_nichrome: Array[String] = []
			for index in range(maxi(0, 2 - int(ore_buffer.get(NICKEL_ORE_ID, 0)))):
				missing_nichrome.append(NICKEL_ORE_ID)
			for index in range(maxi(0, 2 - int(ore_buffer.get(CHROMIUM_ORE_ID, 0)))):
				missing_nichrome.append(CHROMIUM_ORE_ID)
			return missing_nichrome
		"bronze_bar":
			var missing_bronze: Array[String] = []
			for index in range(maxi(0, 2 - int(ore_buffer.get("copper_ore", 0)))):
				missing_bronze.append("copper_ore")
			for index in range(maxi(0, 1 - int(ore_buffer.get(TIN_ORE_ID, 0)))):
				missing_bronze.append(TIN_ORE_ID)
			return missing_bronze
	return ORE_KINDS.duplicate()


func _blacksmith_smelter_supply_note(cell: Vector2i, building: Dictionary) -> String:
	if _active_smelter_worker(cell).is_empty() or not _smelter_product(building.get("ore_buffer", {}), _normalize_smelter_recipe_mode(building.get("smelter_recipe_mode", "automatic"))).is_empty():
		return ""
	if _ore_buffer_count(building.get("ore_buffer", {})) >= BLACKSMITH_SMELTER_BUFFER_CAPACITY:
		return "O buffer está cheio; o ferreiro aguarda espaço."
	var candidates := _blacksmith_smelter_ore_candidates(building.get("ore_buffer", {}), _normalize_smelter_recipe_mode(building.get("smelter_recipe_mode", "automatic")))
	var adjacent_depot := false
	for direction in DIRECTIONS:
		var depot_cell: Vector2i = cell + direction
		if not buildings.has(depot_cell) or str(buildings[depot_cell].get("kind", "")) != "storage_depot":
			continue
		adjacent_depot = true
		var stored_items := _normalize_storage_buffer(buildings[depot_cell].get("stored_items", {}))
		for candidate_variant in candidates:
			var candidate := str(candidate_variant)
			if int(stored_items.get(candidate, 0)) > 0:
				return "Ferreiro abastece usando o depósito adjacente."
	if adjacent_depot:
		return "Depósito adjacente sem minério necessário para a receita."
	return "Ferreiro precisa de depósito adjacente com minério da receita."
