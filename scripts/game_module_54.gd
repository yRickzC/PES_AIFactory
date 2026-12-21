extends "res://scripts/game_module_53.gd"

const SHIPYARD_DEPOT_RANGE: int = 3

var shipyard_supply_anchor: Vector2i = Vector2i(-1, -1)


func _generate_world() -> void:
	super._generate_world()
	shipyard_supply_anchor = Vector2i(-1, -1)


func _open_ship_workshop(pad_cell: Vector2i) -> void:
	shipyard_supply_anchor = pad_cell
	super._open_ship_workshop(pad_cell)
	if not shipyard_open:
		shipyard_supply_anchor = Vector2i(-1, -1)
		return
	status_message += " Depósitos a até 3 células também abastecem a oficina."
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("refresh")


func _close_ship_workshop() -> void:
	super._close_ship_workshop()
	shipyard_supply_anchor = Vector2i(-1, -1)


func _on_ship_workshop_action(action: String) -> void:
	super._on_ship_workshop_action(action)
	if not shipyard_open:
		shipyard_supply_anchor = Vector2i(-1, -1)


func _shipyard_supplier_depots() -> Array[Vector2i]:
	var depots: Array[Vector2i] = []
	if not shipyard_open or shipyard_supply_anchor.x < 0:
		return depots
	for y in range(shipyard_supply_anchor.y - SHIPYARD_DEPOT_RANGE, shipyard_supply_anchor.y + SHIPYARD_DEPOT_RANGE + 1):
		for x in range(shipyard_supply_anchor.x - SHIPYARD_DEPOT_RANGE, shipyard_supply_anchor.x + SHIPYARD_DEPOT_RANGE + 1):
			var cell := Vector2i(x, y)
			if absi(x - shipyard_supply_anchor.x) + absi(y - shipyard_supply_anchor.y) > SHIPYARD_DEPOT_RANGE:
				continue
			if buildings.has(cell) and str(buildings[cell].get("kind", "")) == "storage_depot":
				depots.append(cell)
	return depots


func _shipyard_depot_count(item: String) -> int:
	if not STORAGE_ITEM_KINDS.has(item):
		return 0
	var total := 0
	for cell in _shipyard_supplier_depots():
		var stored := _normalize_storage_buffer(buildings[cell].get("stored_items", {}))
		total += int(stored.get(item, 0))
	return total


func _ship_missing_cost(kind: String) -> Dictionary:
	var missing: Dictionary = {}
	var costs: Dictionary = SHIP_PART_COSTS.get(kind, {})
	for item_variant in costs:
		var item := str(item_variant)
		var required := int(costs[item])
		var available := int(inventory.get(item, 0)) + _shipyard_depot_count(item)
		if available < required:
			missing[item] = required - available
	return missing


func _shipyard_material_breakdown(kind: String) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var costs: Dictionary = SHIP_PART_COSTS.get(kind, {})
	for item_variant in costs:
		var item := str(item_variant)
		rows.append({
			"item": item,
			"required": int(costs[item]),
			"carried": int(inventory.get(item, 0)),
			"depot": _shipyard_depot_count(item),
		})
	return rows


func _ship_module_placement_valid(cell: Vector2i, kind: String) -> bool:
	if ship_orbital or not SHIP_PART_COSTS.has(kind):
		return false
	if ship_modules.size() >= MAX_SHIP_MODULES or absi(cell.x) > MAX_SHIP_COORDINATE or absi(cell.y) > MAX_SHIP_COORDINATE or ship_modules.has(cell):
		return false
	if kind == "core":
		return ship_modules.is_empty() and cell == Vector2i.ZERO
	if not ship_modules.has(Vector2i.ZERO):
		return false
	for direction in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
		if ship_modules.has(cell + direction):
			return true
	return false


func _pull_shipyard_item(item: String, amount: int) -> Array[Dictionary]:
	var transfers: Array[Dictionary] = []
	var remaining := amount
	for cell in _shipyard_supplier_depots():
		if remaining <= 0:
			break
		var depot: Dictionary = buildings[cell]
		var stored := _normalize_storage_buffer(depot.get("stored_items", {}))
		var taken := mini(remaining, int(stored.get(item, 0)))
		if taken <= 0:
			continue
		stored[item] = int(stored[item]) - taken
		if int(stored[item]) <= 0:
			stored.erase(item)
		depot["stored_items"] = stored
		buildings[cell] = depot
		inventory[item] = int(inventory.get(item, 0)) + taken
		transfers.append({"cell": cell, "item": item, "count": taken})
		remaining -= taken
	return transfers


func _restore_shipyard_items(transfers: Array[Dictionary]) -> void:
	for transfer in transfers:
		var cell: Vector2i = transfer.get("cell", Vector2i(-1, -1))
		var item := str(transfer.get("item", ""))
		var count := int(transfer.get("count", 0))
		if count <= 0:
			continue
		var restored := 0
		if buildings.has(cell) and str(buildings[cell].get("kind", "")) == "storage_depot" and STORAGE_ITEM_KINDS.has(item):
			var depot: Dictionary = buildings[cell]
			var stored := _normalize_storage_buffer(depot.get("stored_items", {}))
			var room := maxi(0, STORAGE_DEPOT_CAPACITY - _storage_buffer_count(stored))
			restored = mini(room, count)
			if restored > 0:
				stored[item] = int(stored.get(item, 0)) + restored
				depot["stored_items"] = stored
				buildings[cell] = depot
		inventory[item] = maxi(0, int(inventory.get(item, 0)) - restored)


func _build_ship_module(cell: Vector2i, kind: String) -> void:
	if not _ship_module_placement_valid(cell, kind):
		super._build_ship_module(cell, kind)
		return
	var missing := _ship_missing_cost(kind)
	if not missing.is_empty():
		super._build_ship_module(cell, kind)
		return
	var transfers: Array[Dictionary] = []
	for item_variant in SHIP_PART_COSTS[kind]:
		var item := str(item_variant)
		var from_depot := maxi(0, int(SHIP_PART_COSTS[kind][item]) - int(inventory.get(item, 0)))
		if from_depot > 0:
			transfers.append_array(_pull_shipyard_item(item, from_depot))
	var original_size := ship_modules.size()
	super._build_ship_module(cell, kind)
	if ship_modules.size() != original_size + 1 or str(ship_modules.get(cell, "")) != kind:
		_restore_shipyard_items(transfers)
		return
	if not transfers.is_empty():
		status_message += " Materiais de depósito local usados."
