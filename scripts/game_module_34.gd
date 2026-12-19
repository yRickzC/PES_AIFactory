extends "res://scripts/game_module_33.gd"

const SHIP_CARGO_UNITS_PER_MASS: int = 8
const SHIP_CARGO_HOLD_CAPACITY: int = 24

var ship_cargo: Dictionary = {}
var ship_cargo_selected_item: String = ""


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
	return design


func _deserialize_ship_design(payload: Dictionary, saved_version: int) -> void:
	ship_cargo.clear()
	ship_cargo_selected_item = ""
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
	inventory[item] = int(inventory.get(item, 0)) + 1
	status_message = "+1 %s retirado do porão da nave." % _item_name(item)
	return true


func _remove_ship_module(cell: Vector2i) -> void:
	if ship_modules.has(cell) and str(ship_modules[cell]) == "cargo_hold":
		var capacity_after := maxi(0, int(_ship_stats()["counts"].get("cargo_hold", 0)) - 1) * SHIP_CARGO_HOLD_CAPACITY
		if _ship_cargo_unit_count() > capacity_after:
			status_message = "Retire carga antes de desmontar esse porão."
			return
	super._remove_ship_module(cell)
