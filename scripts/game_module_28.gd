extends "res://scripts/game_module_27.gd"


func _is_power_consumer(kind: String) -> bool:
	return kind == "cooler" or super._is_power_consumer(kind)


func _building_needs_heat(kind: String) -> bool:
	return false if kind == "cooler" else super._building_needs_heat(kind)


func _is_cold_unheated(cell: Vector2i) -> bool:
	var biome := str(biomes.get(cell, ""))
	var temperature := float(biome_temperature_by_cell.get(cell, 0.5))
	if biome == BIOME_FROZEN or temperature < FACTORY_MINIMUM_TEMPERATURE:
		return not _has_powered_temperature_device(cell, "heater")
	if biome == BIOME_VOLCANIC or temperature > FACTORY_MAXIMUM_TEMPERATURE:
		return not _has_powered_temperature_device(cell, "cooler")
	return false


func _has_powered_temperature_device(cell: Vector2i, kind: String) -> bool:
	for device_cell_variant in buildings.keys():
		var device_cell: Vector2i = device_cell_variant
		if str(buildings[device_cell].get("kind", "")) != kind:
			continue
		if str(power_consumer_states.get(device_cell, "disconnected")) != "powered":
			continue
		if absi(device_cell.x - cell.x) + absi(device_cell.y - cell.y) <= HEATER_RANGE:
			return true
	return false


func _power_grid_hud_text() -> String:
	var summary := super._power_grid_hud_text()
	var paused_count := 0
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var kind := str(buildings[cell].get("kind", ""))
		if _building_needs_heat(kind) and _is_cold_unheated(cell):
			paused_count += 1
	if paused_count > 0:
		summary += "\nClima: %d máquina(s)/carga(s) aguardam aquecimento ou resfriamento" % paused_count
	return summary
