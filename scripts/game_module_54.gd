extends "res://scripts/game_module_53.gd"

const SHIPYARD_DEPOT_RANGE: int = 3
const REMOTE_FACTORY_TICK_SECONDS: float = 1.0

var shipyard_supply_anchor: Vector2i = Vector2i(-1, -1)
var _remote_factory_tick_timer: float = 0.0
var _remote_factory_simulating: bool = false


func _generate_world() -> void:
	super._generate_world()
	shipyard_supply_anchor = Vector2i(-1, -1)
	_remote_factory_tick_timer = 0.0
	_remote_factory_simulating = false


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


func _advance_factory(delta: float) -> void:
	super._advance_factory(delta)
	if _remote_factory_simulating or delta <= 0.0:
		return
	_remote_factory_tick_timer += delta
	if _remote_factory_tick_timer < REMOTE_FACTORY_TICK_SECONDS:
		return
	var elapsed := _remote_factory_tick_timer
	_remote_factory_tick_timer = 0.0
	var body_ids := _inactive_factory_world_ids()
	if body_ids.is_empty():
		return
	_remote_factory_simulating = true
	for body_id in body_ids:
		_advance_remote_factory_body(body_id, elapsed)
	_remote_factory_simulating = false


func _inactive_factory_world_ids() -> Array[String]:
	var body_ids: Array[String] = []
	for body_id_variant in planetary_expedition_worlds.keys():
		var body_id := str(body_id_variant)
		if not EXPEDITION_SURFACE_BODIES.has(body_id):
			continue
		if body_id == planetary_expedition_body_id and _on_planetary_surface():
			continue
		var state: Dictionary = planetary_expedition_worlds[body_id]
		var factory_rows: Variant = state.get("factory_buildings", [])
		if body_id == planetary_expedition_body_id and planetary_expedition_active and not planetary_expedition_surface.is_empty():
			factory_rows = _serialize_remote_factory_buildings(planetary_expedition_surface.get("buildings", {}))
		if factory_rows is Array and not factory_rows.is_empty():
			body_ids.append(body_id)
	body_ids.sort()
	return body_ids


func _advance_remote_factory_body(body_id: String, delta: float) -> void:
	var previous := {
		"body_id": planetary_expedition_body_id,
		"surface": planetary_expedition_surface,
		"cavern": planetary_expedition_cavern,
		"active": planetary_expedition_active,
		"layer": planetary_expedition_layer,
		"current_layer": current_layer,
		"inventory": inventory,
		"status": status_message,
	}
	var is_loaded_surface := bool(previous["active"]) and str(previous["body_id"]) == body_id and not (str(previous["current_layer"]) == "expedition" and str(previous["layer"]) == "surface")
	planetary_expedition_body_id = body_id
	if not is_loaded_surface:
		var report := _get_orbital_survey_report(body_id)
		if report.is_empty():
			_restore_remote_factory_context(previous)
			return
		var generator = PlanetaryExpeditionWorld.new()
		planetary_expedition_surface = generator.generate(world_seed, body_id, str(report.get("body_class", "moon")), report, EXPEDITION_WORLD_SIZE)
		_apply_saved_planetary_deposits()
		_apply_saved_planetary_factory()
	planetary_expedition_active = true
	planetary_expedition_layer = "surface"
	current_layer = "expedition"
	var state: Dictionary = planetary_expedition_worlds.get(body_id, {})
	inventory = _normalize_remote_factory_stock(state.get("factory_stock", {}))
	_advance_planetary_factory_surface(delta)
	state = (planetary_expedition_worlds.get(body_id, {}) as Dictionary).duplicate(true)
	state["deposits"] = _serialize_remote_factory_deposits(planetary_expedition_surface.get("resources", {}))
	state["factory_buildings"] = _serialize_remote_factory_buildings(planetary_expedition_surface.get("buildings", {}))
	state["lava_foundations"] = _serialize_remote_lava_foundations(planetary_expedition_surface.get("lava_foundations", {}))
	state["factory_stock"] = _normalize_remote_factory_stock(inventory)
	planetary_expedition_worlds[body_id] = state
	_restore_remote_factory_context(previous)


func _restore_remote_factory_context(previous: Dictionary) -> void:
	planetary_expedition_body_id = str(previous.get("body_id", ""))
	planetary_expedition_surface = previous.get("surface", {})
	planetary_expedition_cavern = previous.get("cavern", {})
	planetary_expedition_active = bool(previous.get("active", false))
	planetary_expedition_layer = str(previous.get("layer", "surface"))
	current_layer = str(previous.get("current_layer", "surface"))
	inventory = previous.get("inventory", {})
	status_message = str(previous.get("status", ""))


func _serialize_remote_factory_deposits(value: Variant) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if not value is Dictionary:
		return rows
	for cell_variant in value:
		var cell: Vector2i = cell_variant
		var deposit: Dictionary = value[cell]
		rows.append({"x": cell.x, "y": cell.y, "kind": str(deposit.get("kind", "")), "remaining": clampi(int(deposit.get("remaining", 0)), 0, 1000000), "maximum": clampi(int(deposit.get("maximum", 1)), 1, 1000000)})
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["y"]) < int(b["y"]) if int(a["y"]) != int(b["y"]) else int(a["x"]) < int(b["x"])
	)
	return rows


func _normalize_remote_factory_stock(value: Variant) -> Dictionary:
	var stock: Dictionary = {}
	if not value is Dictionary:
		return stock
	for item_variant in value:
		var item := str(item_variant)
		var count := clampi(int(value[item_variant]), 0, 1000000)
		if STORAGE_ITEM_KINDS.has(item) and count > 0:
			stock[item] = count
	return stock


func _save_active_planetary_surface() -> void:
	super._save_active_planetary_surface()
	if not planetary_expedition_active or planetary_expedition_surface.is_empty():
		return
	var state: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {}).duplicate(true)
	state["factory_stock"] = _normalize_remote_factory_stock(state.get("factory_stock", {}))
	planetary_expedition_worlds[planetary_expedition_body_id] = state


func _serialize_planetary_expedition() -> Dictionary:
	var payload := super._serialize_planetary_expedition()
	var rows: Array = payload.get("worlds", [])
	for row_variant in rows:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var state: Dictionary = planetary_expedition_worlds.get(str(row.get("body_id", "")), {})
		row["factory_stock"] = _normalize_remote_factory_stock(state.get("factory_stock", {}))
	payload["worlds"] = rows
	return payload


func _deserialize_planetary_expedition(payload: Dictionary, saved_version: int) -> void:
	var expedition: Variant = payload.get("planetary_expedition", {})
	var rows: Array = expedition.get("worlds", []) if expedition is Dictionary else []
	super._deserialize_planetary_expedition(payload, saved_version)
	if saved_version < 64:
		return
	for row_variant in rows:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var body_id := str(row.get("body_id", ""))
		if not EXPEDITION_SURFACE_BODIES.has(body_id):
			continue
		var state: Dictionary = planetary_expedition_worlds.get(body_id, {}).duplicate(true)
		state["factory_stock"] = _normalize_remote_factory_stock(row.get("factory_stock", {}))
		planetary_expedition_worlds[body_id] = state


func _collect_storage_depot(cell: Vector2i) -> void:
	if not planetary_expedition_active:
		super._collect_storage_depot(cell)
		return
	var nested_factory_context := current_layer == "surface"
	var previous: Dictionary = {} if nested_factory_context else _enter_planetary_factory_context()
	var collected := 0
	if buildings.has(cell) and str(buildings[cell].get("kind", "")) == "storage_depot":
		var state: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {}).duplicate(true)
		var stock := _normalize_remote_factory_stock(state.get("factory_stock", {}))
		for item_variant in stock:
			var item := str(item_variant)
			var count := int(stock[item])
			inventory[item] = int(inventory.get(item, 0)) + count
			collected += count
		state["factory_stock"] = {}
		planetary_expedition_worlds[planetary_expedition_body_id] = state
	super._collect_storage_depot(cell)
	if not nested_factory_context:
		_leave_planetary_factory_context(previous)
	if collected > 0:
		status_message = "Recolhidos %d itens da fábrica deste corpo." % collected


func _expedition_factory_summary() -> String:
	var summary := super._expedition_factory_summary()
	if not planetary_expedition_active:
		return summary
	var state: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {})
	var stock := _normalize_remote_factory_stock(state.get("factory_stock", {}))
	var count := 0
	for value in stock.values():
		count += int(value)
	if count <= 0:
		return summary
	return "%s · %d itens prontos no depósito local" % [summary, count]
