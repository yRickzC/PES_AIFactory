extends "res://scripts/game_module_49.gd"

const PeriodicIndustry = preload("res://scripts/periodic_industry_catalog.gd")
const PERIODIC_REFINING_MODE: String = "periodic_refining"
const CURRENT_SAVE_VERSION: int = 57


func _load_game() -> void:
	super._load_game()
	for item_id in PeriodicIndustry.new_item_ids():
		inventory[item_id] = maxi(0, int(inventory.get(item_id, 0)))


func _save_game() -> void:
	super._save_game()
	if not status_message.begins_with("Jogo salvo"):
		return
	var file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.READ)
	if file == null:
		return
	var payload: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not payload is Dictionary:
		return
	payload["save_version"] = CURRENT_SAVE_VERSION
	var output := FileAccess.open("user://pes_aifactory_save.json", FileAccess.WRITE)
	if output != null:
		output.store_string(JSON.stringify(payload))


func _normalize_smelter_recipe_mode(value: Variant) -> String:
	if str(value) == PERIODIC_REFINING_MODE:
		return PERIODIC_REFINING_MODE
	return super._normalize_smelter_recipe_mode(value)


func _smelter_product(ore_buffer: Dictionary, mode: String = "automatic") -> String:
	if _normalize_smelter_recipe_mode(mode) == PERIODIC_REFINING_MODE:
		for source in PeriodicIndustry.source_order():
			var sample := _first_periodic_product_for_source(ore_buffer, source)
			if not sample.is_empty():
				return PeriodicIndustry.output_for_source(source)
		return ""
	return super._smelter_product(ore_buffer, mode)


func _smelter_input_ores(ore_buffer: Dictionary, product_kind: String) -> Array:
	var source := PeriodicIndustry.source_for_output(product_kind)
	if not source.is_empty():
		var sample := _first_periodic_product_for_source(ore_buffer, source)
		return [sample] if not sample.is_empty() else []
	return super._smelter_input_ores(ore_buffer, product_kind)


func _smelter_accepts_belt_input(smelter: Dictionary, item_id: String) -> bool:
	if _normalize_smelter_recipe_mode(smelter.get("smelter_recipe_mode", "automatic")) == PERIODIC_REFINING_MODE:
		return periodic_element_by_product_id.has(item_id)
	return super._smelter_accepts_belt_input(smelter, item_id)


func _first_periodic_product_for_source(ore_buffer: Dictionary, source: String) -> String:
	for element in periodic_elements:
		if str(element.get("source", "")) != source:
			continue
		var product_id := str(element.get("product_id", ""))
		if not product_id.is_empty() and int(ore_buffer.get(product_id, 0)) > 0:
			return product_id
	return ""


func _smelter_recipe_mode_name(mode: String) -> String:
	if str(mode) == PERIODIC_REFINING_MODE:
		return "Refino periódico"
	return super._smelter_recipe_mode_name(mode)


func _smelter_recipe_badge_text(mode: String) -> String:
	if str(mode) == PERIODIC_REFINING_MODE:
		return "PER"
	return super._smelter_recipe_badge_text(mode)


func _item_name(kind: String) -> String:
	match kind:
		"structural_alloy": return "liga estrutural"
		"isotope_cell": return "célula isotópica"
		"resonance_lattice": return "malha de ressonância"
	return super._item_name(kind)
