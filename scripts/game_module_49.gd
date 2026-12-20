extends "res://scripts/game_module_48.gd"

const SPECTRAL_ANALYSIS_MODE: String = "spectrum_analysis"
const SPECTRAL_DATA_ITEM: String = "spectral_data"


func _load_game() -> void:
	super._load_game()
	if not inventory.has(SPECTRAL_DATA_ITEM):
		inventory[SPECTRAL_DATA_ITEM] = 0


func _normalize_smelter_recipe_mode(value: Variant) -> String:
	if str(value) == SPECTRAL_ANALYSIS_MODE:
		return SPECTRAL_ANALYSIS_MODE
	return super._normalize_smelter_recipe_mode(value)


func _smelter_product(ore_buffer: Dictionary, mode: String = "automatic") -> String:
	if _normalize_smelter_recipe_mode(mode) == SPECTRAL_ANALYSIS_MODE:
		return SPECTRAL_DATA_ITEM if not _first_spectral_analysis_sample(ore_buffer).is_empty() else ""
	return super._smelter_product(ore_buffer, mode)


func _smelter_input_ores(ore_buffer: Dictionary, product_kind: String) -> Array:
	if product_kind == SPECTRAL_DATA_ITEM:
		var sample := _first_spectral_analysis_sample(ore_buffer)
		return [sample] if not sample.is_empty() else []
	return super._smelter_input_ores(ore_buffer, product_kind)


func _first_spectral_analysis_sample(ore_buffer: Dictionary) -> String:
	for element in periodic_elements:
		var product_id := str(element.get("product_id", ""))
		if not product_id.is_empty() and int(ore_buffer.get(product_id, 0)) > 0:
			return product_id
	return ""


func _smelter_recipe_mode_name(mode: String) -> String:
	if str(mode) == SPECTRAL_ANALYSIS_MODE:
		return "Análise espectral"
	return super._smelter_recipe_mode_name(mode)


func _smelter_recipe_badge_text(mode: String) -> String:
	if str(mode) == SPECTRAL_ANALYSIS_MODE:
		return "SPEC"
	return super._smelter_recipe_badge_text(mode)


func _item_name(kind: String) -> String:
	if kind == SPECTRAL_DATA_ITEM:
		return "dados espectrais"
	return super._item_name(kind)


func _ship_route_cost(from_id: String, to_id: String) -> int:
	var original_cost := super._ship_route_cost(from_id, to_id)
	if original_cost < 0:
		return original_cost
	var array_count := _spectral_array_count()
	if array_count <= 0:
		return original_cost
	var distance := _ship_route_distance(from_id, to_id)
	var stats := _ship_stats()
	var array_mass := array_count * int(SHIP_PART_MASS.get("spectral_array", 0))
	var mass := maxi(1, int(stats.get("mass", 1)) - array_mass)
	var thrust := maxi(1, int(stats.get("thrust", 1)))
	var unloaded_cost := maxi(1, int(ceil(distance * float(mass) / float(thrust))))
	return maxi(1, unloaded_cost - array_count)


func _spectral_array_count() -> int:
	var count := 0
	for module_kind in ship_modules.values():
		if str(module_kind) == "spectral_array":
			count += 1
	return count
