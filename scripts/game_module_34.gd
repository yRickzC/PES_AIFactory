extends "res://scripts/game_module_33.gd"

const ShipCargoManifest = preload("res://scripts/ship_cargo_manifest.gd")
const SHIP_CARGO_UNITS_PER_MASS: int = 8
const SHIP_CARGO_HOLD_CAPACITY: int = 24
var _ship_foundry_ui_refresh_timer: float = 0.0

var ship_cargo: Dictionary = {}
var ship_cargo_selected_item: String = ""
var ship_cargo_manifest = ShipCargoManifest.new()


func _ship_stats() -> Dictionary:
	var stats: Dictionary = super._ship_stats()
	var cargo_units := _ship_cargo_unit_count()
	var cargo_mass := floori(float(cargo_units) / float(SHIP_CARGO_UNITS_PER_MASS))
	var cargo_capacity := int((stats["counts"] as Dictionary).get("cargo_hold", 0)) * SHIP_CARGO_HOLD_CAPACITY
	stats["mass"] = int(stats["mass"]) + cargo_mass
	stats["cargo_used"] = cargo_units
	stats["cargo_capacity"] = cargo_capacity
	stats["cargo_mass"] = cargo_mass
	var reasons: Array = stats["reasons"]
	if cargo_units > cargo_capacity:
		reasons.append("carga %d/%d" % [cargo_units, cargo_capacity])
	var thrust := int(stats["thrust"])
	if thrust < int(stats["mass"]):
		var thrust_reason_found := false
		for reason_variant in reasons:
			if str(reason_variant).begins_with("empuxo"):
				thrust_reason_found = true
		if not thrust_reason_found:
			reasons.append("empuxo %d/%d" % [thrust, int(stats["mass"])])
	stats["ready"] = reasons.is_empty()
	stats["reasons"] = reasons
	return stats


func _ship_cargo_unit_count() -> int:
	var total := 0
	for amount_variant in ship_cargo.values():
		total += maxi(0, int(amount_variant))
	return total


func _serialize_ship_design() -> Dictionary:
	var design: Dictionary = super._serialize_ship_design()
	design["cargo"] = ship_cargo.duplicate(true)
	design["cargo_manifest"] = ship_cargo_manifest.serialize()
	return design


func _deserialize_ship_design(payload: Dictionary, saved_version: int) -> void:
	ship_cargo.clear()
	ship_cargo_selected_item = ""
	ship_cargo_manifest = ShipCargoManifest.new()
	super._deserialize_ship_design(payload, saved_version)
	var saved_ship: Variant = payload.get("ship_design", {})
	if saved_version < 37 or not saved_ship is Dictionary:
		return
	var saved_cargo: Variant = saved_ship.get("cargo", {})
	if saved_cargo is Dictionary:
		for item_variant in saved_cargo.keys():
			var item := str(item_variant)
			var amount := clampi(int(saved_cargo[item_variant]), 0, 99999)
			if amount > 0 and STORAGE_ITEM_KINDS.has(item):
				ship_cargo[item] = amount
	ship_cargo_manifest.restore(saved_ship.get("cargo_manifest", {}), ship_cargo, STORAGE_ITEM_KINDS)
	var item_kinds := _ship_cargo_available_items()
	if not item_kinds.is_empty():
		ship_cargo_selected_item = item_kinds[0]


func _ship_cargo_available_items() -> Array[String]:
	var kinds: Array[String] = []
	for item_variant in STORAGE_ITEM_KINDS:
		var item := str(item_variant)
		if int(inventory.get(item, 0)) > 0 or int(ship_cargo.get(item, 0)) > 0:
			kinds.append(item)
	return kinds


func _advance_ship_foundry(delta: float) -> void:
	if shipyard_open and is_instance_valid(ship_workshop_ui):
		_ship_foundry_ui_refresh_timer += maxf(delta, 0.0)
		if _ship_foundry_ui_refresh_timer >= 0.25:
			_ship_foundry_ui_refresh_timer = 0.0
			ship_workshop_ui.call("refresh_foundry")
	else:
		_ship_foundry_ui_refresh_timer = 0.0
	if not ship_orbital or ship_crew.is_empty():
		return
	var counts: Dictionary = _ship_stats()["counts"]
	if int(counts.get("orbital_foundry", 0)) < 1 or not _ship_has_crew_role("blacksmith"):
		return
	var stats := _ship_stats()
	if _ship_cargo_unit_count() > int(stats.get("cargo_capacity", 0)):
		return
	var time_remaining := maxf(delta, 0.0)
	var produced := false
	while time_remaining > 0.0 and _ship_foundry_has_recipe():
		var time_to_batch := SHIP_FOUNDRY_SECONDS_PER_BATCH - ship_foundry_progress
		var elapsed := minf(time_remaining, time_to_batch)
		ship_foundry_progress += elapsed
		time_remaining -= elapsed
		if ship_foundry_progress >= SHIP_FOUNDRY_SECONDS_PER_BATCH:
			_consume_ship_cargo("iron_ore", "steel_plate")
			_consume_ship_cargo("carbon_ore", "steel_plate")
			ship_cargo["steel_plate"] = int(ship_cargo.get("steel_plate", 0)) + 1
			ship_foundry_progress = 0.0
			produced = true
			status_message = "Fundição orbital: +1 placa de aço no porão."
	if produced and shipyard_open and is_instance_valid(ship_workshop_ui):
		_ship_foundry_ui_refresh_timer = 0.0
		ship_workshop_ui.call("refresh")


func _ship_foundry_has_recipe() -> bool:
	return int(ship_cargo.get("iron_ore", 0)) > 0 and int(ship_cargo.get("carbon_ore", 0)) > 0


func _consume_ship_cargo(item: String, processed_as: String = "") -> void:
	var remaining := int(ship_cargo.get(item, 0)) - 1
	if remaining > 0:
		ship_cargo[item] = remaining
	else:
		ship_cargo.erase(item)
	_complete_ship_cargo_manifest_lot(item, "processed", processed_as)


func _ship_foundry_work_summary() -> String:
	var counts: Dictionary = _ship_stats()["counts"]
	var names: Array[String] = []
	for member in ship_crew:
		names.append("%s (%s)" % [str(member.get("name", "Tripulante")), _ship_crew_role_name(str(member.get("role", "")))])
	var crew_text := ", ".join(names) if not names.is_empty() else "sem tripulante"
	var foundry_text := "sem módulo"
	if int(counts.get("orbital_foundry", 0)) > 0:
		if not _ship_has_crew_role("blacksmith"):
			foundry_text = "aguardando ferreiro"
		elif not ship_orbital:
			foundry_text = "aguardando lançamento"
		elif _ship_cargo_unit_count() > int(_ship_stats().get("cargo_capacity", 0)):
			foundry_text = "porão excede a capacidade"
		elif int(ship_cargo.get("iron_ore", 0)) < 1 or int(ship_cargo.get("carbon_ore", 0)) < 1:
			foundry_text = "aguardando ferro e carbono no porão"
		else:
			foundry_text = "fundindo %.1f/%.1f s" % [ship_foundry_progress, SHIP_FOUNDRY_SECONDS_PER_BATCH]
	var hydroponics_text := "sem módulo"
	if int(counts.get("hydroponics", 0)) > 0:
		if not _ship_has_crew_role("farmer"):
			hydroponics_text = "aguardando fazendeiro"
		elif not ship_orbital:
			hydroponics_text = "aguardando lançamento"
		elif not _ship_hydroponics_has_recipe():
			hydroponics_text = "aguardando semente ou espaço no porão"
		else:
			hydroponics_text = "cultivando %.1f/%.1f s" % [ship_hydroponics_progress, SHIP_HYDROPONICS_SECONDS_PER_BATCH]
	return "Tripulação %d/%d · %s\nFundição orbital · %s\nHidroponia · %s" % [ship_crew.size(), int(counts.get("crew_quarters", 0)), crew_text, foundry_text, hydroponics_text]


func _advance_ship_hydroponics(delta: float) -> void:
	if not ship_orbital or not _ship_has_crew_role("farmer"):
		return
	var counts: Dictionary = _ship_stats()["counts"]
	if int(counts.get("hydroponics", 0)) < 1:
		return
	var time_remaining := maxf(delta, 0.0)
	var produced := false
	while time_remaining > 0.0 and _ship_hydroponics_has_recipe():
		var time_to_batch := SHIP_HYDROPONICS_SECONDS_PER_BATCH - ship_hydroponics_progress
		var elapsed := minf(time_remaining, time_to_batch)
		ship_hydroponics_progress += elapsed
		time_remaining -= elapsed
		if ship_hydroponics_progress >= SHIP_HYDROPONICS_SECONDS_PER_BATCH:
			_consume_ship_cargo("crop_seed", "field_food")
			ship_cargo["crop_seed"] = int(ship_cargo.get("crop_seed", 0)) + 1
			ship_cargo["field_food"] = int(ship_cargo.get("field_food", 0)) + 2
			ship_hydroponics_progress = 0.0
			produced = true
			status_message = "Hidroponia orbital: +2 frutas solares e 1 semente no porão."
	if produced and shipyard_open and is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("refresh")


func _ship_hydroponics_has_recipe() -> bool:
	if int(ship_cargo.get("crop_seed", 0)) < 1:
		return false
	var stats := _ship_stats()
	var used := _ship_cargo_unit_count()
	var capacity := int(stats.get("cargo_capacity", 0))
	return used <= capacity and used - 1 + 3 <= capacity


func _ship_crew_role_name(role: String) -> String:
	match role:
		"blacksmith": return "ferreiro"
		"farmer": return "fazendeiro"
	return "tripulante"


func _on_ship_workshop_action(action: String) -> void:
	if action == "cargo_load":
		_transfer_item_to_ship(ship_cargo_selected_item)
	elif action == "cargo_unload":
		_transfer_item_from_ship(ship_cargo_selected_item)
	else:
		super._on_ship_workshop_action(action)
		return
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("refresh")
	_refresh_hud()
	queue_redraw()


func _transfer_item_to_ship(item: String) -> bool:
	if not shipyard_open:
		status_message = "Abra a oficina orbital para transferir carga."
		return false
	if not STORAGE_ITEM_KINDS.has(item) or int(inventory.get(item, 0)) <= 0:
		status_message = "Esse item não está no inventário do jogador."
		return false
	var stats := _ship_stats()
	if int(stats["cargo_capacity"]) <= int(stats["cargo_used"]):
		status_message = "Instale um porão ou libere espaço na carga da nave."
		return false
	ship_cargo[item] = int(ship_cargo.get(item, 0)) + 1
	inventory[item] = int(inventory[item]) - 1
	_record_ship_cargo_load(item)
	status_message = "+1 %s carregado na nave (%d/%d)." % [_item_name(item), _ship_cargo_unit_count(), int(stats["cargo_capacity"])]
	return true


func _transfer_item_from_ship(item: String) -> bool:
	if not shipyard_open:
		status_message = "Abra a oficina orbital para retirar carga."
		return false
	var amount := int(ship_cargo.get(item, 0))
	if amount <= 0:
		status_message = "Esse item não está no porão da nave."
		return false
	ship_cargo[item] = amount - 1
	if int(ship_cargo[item]) <= 0:
		ship_cargo.erase(item)
	_complete_ship_cargo_manifest_lot(item, "delivered")
	inventory[item] = int(inventory.get(item, 0)) + 1
	status_message = "+1 %s retirado do porão da nave." % _item_name(item)
	return true


func _ship_safe_cargo_transfer_limit(manifest: Dictionary) -> Dictionary:
	var original_cargo := ship_cargo.duplicate(true)
	var free_space := maxi(0, int(_ship_stats().get("cargo_capacity", 0)) - _ship_cargo_unit_count())
	if free_space <= 0:
		return {"count": 0, "message": "Porão cheio; libere espaço antes de saquear."}
	var item_ids: Array[String] = []
	for item_variant in manifest.keys():
		item_ids.append(str(item_variant))
	item_ids.sort()
	var safe_count := 0
	for item_id in item_ids:
		if not STORAGE_ITEM_KINDS.has(item_id):
			continue
		var quantity := maxi(0, int(manifest.get(item_id, 0)))
		for _unit in range(quantity):
			if safe_count >= free_space:
				break
			ship_cargo[item_id] = int(ship_cargo.get(item_id, 0)) + 1
			var stats := _ship_stats()
			if not bool(stats.get("ready", false)):
				ship_cargo = original_cargo
				return {"count": safe_count, "message": "A carga excederia o empuxo seguro da nave."}
			if ship_current_body_id != SHIP_HOME_BODY_ID:
				var return_fuel := _ship_minimum_return_fuel(ship_current_body_id)
				if return_fuel < 0 or ship_fuel < return_fuel:
					ship_cargo = original_cargo
					return {"count": safe_count, "message": "A carga precisa caber sem consumir o combustível mínimo de retorno."}
			safe_count += 1
	ship_cargo = original_cargo
	return {"count": safe_count, "message": "Porão e combustível de retorno preservados." if safe_count > 0 else "Nenhum item pode ser transferido com segurança."}


func _remove_ship_module(cell: Vector2i) -> void:
	if ship_modules.has(cell) and str(ship_modules[cell]) == "cargo_hold":
		var capacity_after := maxi(0, int(_ship_stats()["counts"].get("cargo_hold", 0)) - 1) * SHIP_CARGO_HOLD_CAPACITY
		if _ship_cargo_unit_count() > capacity_after:
			status_message = "Retire carga antes de desmontar esse porão."
			return
	super._remove_ship_module(cell)


func _record_ship_cargo_load(item_id: String) -> void:
	var origin_id := ship_current_body_id if not ship_current_body_id.is_empty() else SHIP_HOME_BODY_ID
	ship_cargo_manifest.record_load(item_id, origin_id, _ship_manifest_body_name(origin_id), world_day_count)


func _complete_ship_cargo_manifest_lot(item_id: String, result: String, processed_as: String = "") -> void:
	ship_cargo_manifest.complete(item_id, result, processed_as, ship_cargo, ship_current_body_id, _ship_manifest_body_name(ship_current_body_id), world_day_count)


func _ship_manifest_body_name(body_id: String) -> String:
	if body_id.is_empty():
		return "órbita desconhecida"
	var bodies: Dictionary = _local_star_system().get("bodies", {})
	var body: Dictionary = bodies.get(body_id, {})
	return str(body.get("name", body_id))


func _ship_cargo_manifest_summary() -> String:
	return ship_cargo_manifest.summary(Callable(self, "_item_name"))
