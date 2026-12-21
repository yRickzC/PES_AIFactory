extends "res://scripts/game_module_49.gd"

const PeriodicIndustry = preload("res://scripts/periodic_industry_catalog.gd")
const WeaponCatalog = preload("res://scripts/player_weapon_catalog.gd")
const WeaponCombat = preload("res://scripts/player_weapon_combat.gd")
const PERIODIC_REFINING_MODE: String = "periodic_refining"
const CURRENT_SAVE_VERSION: int = 64


func _load_game() -> void:
	super._load_game()
	for item_id in PeriodicIndustry.new_item_ids():
		inventory[item_id] = maxi(0, int(inventory.get(item_id, 0)))
	inventory[WeaponCatalog.HAMMER] = maxi(0, int(inventory.get(WeaponCatalog.HAMMER, 0)))


func _player_attack() -> void:
	if is_instance_valid(pvp_session) and bool(pvp_session.call("is_duel_active")):
		super._player_attack()
		return
	if WeaponCatalog.equipped_weapon(self) != WeaponCatalog.HAMMER:
		super._player_attack()
		return
	if _in_expedition_cavern():
		_strike_expedition_guardian(WeaponCatalog.attack_reach(WeaponCatalog.HAMMER), WeaponCatalog.attack_damage(WeaponCatalog.HAMMER) + melee_damage_bonus, false)
		player.play_action(WeaponCatalog.HAMMER)
		return
	super._player_attack()
	player.play_action(WeaponCatalog.HAMMER)


func _use_weapon_skill() -> void:
	if is_instance_valid(pvp_session) and bool(pvp_session.call("is_duel_active")):
		super._use_weapon_skill()
		return
	var weapon_id := WeaponCatalog.equipped_weapon(self)
	if weapon_id == WeaponCatalog.HAMMER:
		WeaponCombat.use_hammer_skill(self)
		return
	if weapon_id.is_empty():
		status_message = "Fabrique uma espada ou martelo e selecione na barra rápida para usar a habilidade."
		return
	super._use_weapon_skill()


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
	var mode := _normalize_smelter_recipe_mode(smelter.get("smelter_recipe_mode", "automatic"))
	if mode == PERIODIC_REFINING_MODE:
		return periodic_element_by_product_id.has(item_id)
	var ore_buffer: Dictionary = smelter.get("ore_buffer", {})
	match mode:
		"steel_plate":
			if item_id == "iron_ore":
				return int(ore_buffer.get(item_id, 0)) < 1
			if item_id == "carbon_ore":
				return int(ore_buffer.get(item_id, 0)) < 1
			return false
		"nichrome_bar":
			if item_id == NICKEL_ORE_ID or item_id == CHROMIUM_ORE_ID:
				return int(ore_buffer.get(item_id, 0)) < 2
			return false
		"bronze_bar":
			if item_id == "copper_ore":
				return int(ore_buffer.get(item_id, 0)) < 2
			if item_id == TIN_ORE_ID:
				return int(ore_buffer.get(item_id, 0)) < 1
			return false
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
	if kind == WeaponCatalog.HAMMER:
		return "martelo de pedra"
	match kind:
		"structural_alloy": return "liga estrutural"
		"isotope_cell": return "célula isotópica"
		"resonance_lattice": return "malha de ressonância"
	return super._item_name(kind)
