extends "res://scripts/game_module_28.gd"


func _factory_climate_alert_text(compact: bool = false) -> String:
	var cold_paused := 0
	var hot_paused := 0
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var kind := str(buildings[cell].get("kind", ""))
		if not _building_needs_heat(kind) or not _is_cold_unheated(cell):
			continue
		var biome := str(biomes.get(cell, ""))
		var temperature := float(biome_temperature_by_cell.get(cell, 0.5))
		if biome == BIOME_FROZEN or temperature < FACTORY_MINIMUM_TEMPERATURE:
			cold_paused += 1
		else:
			hot_paused += 1
	if cold_paused == 0 and hot_paused == 0:
		return ""
	if compact:
		if cold_paused > 0 and hot_paused > 0:
			return "Frio %d: aquecedor · calor %d: resfriador" % [cold_paused, hot_paused]
		if cold_paused > 0:
			return "Frio %d pausadas · aquecedor" % cold_paused
		return "Calor %d pausadas · resfriador" % hot_paused
	if cold_paused > 0 and hot_paused > 0:
		var cold_noun := "estrutura" if cold_paused == 1 else "estruturas"
		var cold_state := "parada" if cold_paused == 1 else "paradas"
		var hot_noun := "estrutura" if hot_paused == 1 else "estruturas"
		var hot_state := "parada" if hot_paused == 1 else "paradas"
		return "Clima: %d %s %s no frio e %d %s %s no calor; ligue aquecedor e resfriador." % [cold_paused, cold_noun, cold_state, hot_paused, hot_noun, hot_state]
	if cold_paused > 0:
		return "Frio: %d estruturas pausadas. Ligue um aquecedor." % cold_paused
	return "Calor: %d estruturas pausadas. Ligue um resfriador." % hot_paused
