extends RefCounted

const HISTORY_LIMIT: int = 24

var active_lots: Array[Dictionary] = []
var history: Array[Dictionary] = []
var next_id: int = 1


func serialize() -> Dictionary:
	return {"active": active_lots.duplicate(true), "history": history.duplicate(true), "next_id": next_id}


func restore(payload: Variant, cargo: Dictionary, item_kinds: Array) -> void:
	active_lots.clear()
	history.clear()
	next_id = 1
	if not payload is Dictionary:
		return
	var lot_counts: Dictionary = {}
	var active_variant: Variant = payload.get("active", [])
	if active_variant is Array:
		for row_variant in active_variant:
			if not row_variant is Dictionary:
				continue
			var row: Dictionary = row_variant
			var item_id := str(row.get("item_id", ""))
			var count := int(lot_counts.get(item_id, 0))
			if not item_kinds.has(item_id) or count >= int(cargo.get(item_id, 0)):
				continue
			var lot := _clean_lot(row, item_id)
			if lot.is_empty():
				continue
			active_lots.append(lot)
			lot_counts[item_id] = count + 1
			next_id = maxi(next_id, int(lot.get("id", 0)) + 1)
	var history_variant: Variant = payload.get("history", [])
	if history_variant is Array:
		for row_variant in history_variant:
			if not row_variant is Dictionary:
				continue
			var row: Dictionary = row_variant
			var item_id := str(row.get("item_id", ""))
			var result := str(row.get("result", ""))
			var lot := _clean_lot(row, item_id)
			if not item_kinds.has(item_id) or not ["delivered", "processed"].has(result) or lot.is_empty():
				continue
			lot["result"] = result
			lot["destination_body_id"] = str(row.get("destination_body_id", ""))
			lot["destination_body_name"] = str(row.get("destination_body_name", ""))
			lot["completed_day"] = maxi(0, int(row.get("completed_day", 0)))
			lot["processed_as"] = str(row.get("processed_as", ""))
			if not str(lot["destination_body_id"]).is_empty() and not str(lot["destination_body_name"]).is_empty():
				history.append(lot)
				next_id = maxi(next_id, int(lot.get("id", 0)) + 1)
		while history.size() > HISTORY_LIMIT:
			history.pop_front()
	next_id = maxi(next_id, clampi(int(payload.get("next_id", next_id)), 1, 2147483647))


func record_load(item_id: String, origin_id: String, origin_name: String, world_day: int) -> void:
	if item_id.is_empty() or origin_id.is_empty():
		return
	active_lots.append({
		"id": next_id,
		"item_id": item_id,
		"origin_body_id": origin_id,
		"origin_body_name": origin_name if not origin_name.is_empty() else origin_id,
		"loaded_day": maxi(0, world_day),
	})
	next_id += 1


func complete(item_id: String, result: String, processed_as: String, cargo_after: Dictionary, destination_id: String, destination_name: String, world_day: int) -> void:
	if not ["delivered", "processed"].has(result) or destination_id.is_empty():
		return
	var tracked := 0
	for row in active_lots:
		if str(row.get("item_id", "")) == item_id:
			tracked += 1
	if tracked <= int(cargo_after.get(item_id, 0)):
		return
	for index in range(active_lots.size()):
		var lot: Dictionary = active_lots[index]
		if str(lot.get("item_id", "")) != item_id:
			continue
		active_lots.remove_at(index)
		lot["result"] = result
		lot["destination_body_id"] = destination_id
		lot["destination_body_name"] = destination_name if not destination_name.is_empty() else destination_id
		lot["completed_day"] = maxi(0, world_day)
		lot["processed_as"] = processed_as if result == "processed" else ""
		history.append(lot)
		while history.size() > HISTORY_LIMIT:
			history.pop_front()
		return


func summary(item_name: Callable) -> String:
	if active_lots.is_empty() and history.is_empty():
		return ""
	var lines: Array[String] = []
	if not active_lots.is_empty():
		var origins: Dictionary = {}
		for lot in active_lots:
			origins[str(lot.get("origin_body_name", "órbita desconhecida"))] = true
		var origin_names: Array = origins.keys()
		origin_names.sort()
		var active_label := "lote ativo" if active_lots.size() == 1 else "lotes ativos"
		lines.append("Manifesto: %d %s · origem: %s" % [active_lots.size(), active_label, ", ".join(origin_names)])
	if not history.is_empty():
		var latest: Dictionary = history.back()
		var label := str(item_name.call(str(latest.get("item_id", ""))))
		var route := "%s → %s" % [str(latest.get("origin_body_name", "origem desconhecida")), str(latest.get("destination_body_name", "destino desconhecido"))]
		var outcome := "entregue"
		if str(latest.get("result", "")) == "processed":
			var output := str(item_name.call(str(latest.get("processed_as", "")))) if not str(latest.get("processed_as", "")).is_empty() else "processado"
			outcome = "processado como %s" % output
		lines.append("Último: %s · %s · %s" % [label, route, outcome])
	return "\n".join(lines)


func _clean_lot(row: Dictionary, item_id: String) -> Dictionary:
	var origin_id := str(row.get("origin_body_id", ""))
	var origin_name := str(row.get("origin_body_name", ""))
	if item_id.is_empty() or origin_id.is_empty():
		return {}
	return {
		"id": maxi(1, int(row.get("id", next_id))),
		"item_id": item_id,
		"origin_body_id": origin_id,
		"origin_body_name": origin_name if not origin_name.is_empty() else origin_id,
		"loaded_day": maxi(0, int(row.get("loaded_day", 0))),
	}
