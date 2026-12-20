extends RefCounted


static func shortest_path(origin_id: String, destination_id: String, routes: Array) -> Array[String]:
	var best_cost: Dictionary = {origin_id: 0.0}
	var previous: Dictionary = {}
	var pending: Array[String] = [origin_id]
	var visited: Dictionary = {}
	while not pending.is_empty():
		var current_id := ""
		var current_cost := INF
		for candidate_id in pending:
			var candidate_cost := float(best_cost.get(candidate_id, INF))
			if candidate_cost < current_cost or (is_equal_approx(candidate_cost, current_cost) and candidate_id < current_id):
				current_id = candidate_id
				current_cost = candidate_cost
		if current_id.is_empty() or current_cost == INF:
			break
		pending.erase(current_id)
		if current_id == destination_id:
			break
		visited[current_id] = true
		for edge_variant in routes:
			if not edge_variant is Dictionary:
				continue
			var edge: Dictionary = edge_variant
			var neighbor_id := ""
			if str(edge.get("from", "")) == current_id:
				neighbor_id = str(edge.get("to", ""))
			elif str(edge.get("to", "")) == current_id:
				neighbor_id = str(edge.get("from", ""))
			if neighbor_id.is_empty() or visited.has(neighbor_id):
				continue
			var candidate_cost := current_cost + maxf(0.001, float(edge.get("distance", 1.0)))
			var old_cost := float(best_cost.get(neighbor_id, INF))
			if candidate_cost < old_cost:
				best_cost[neighbor_id] = candidate_cost
				previous[neighbor_id] = current_id
				if not pending.has(neighbor_id):
					pending.append(neighbor_id)
	var path: Array[String] = [destination_id]
	var cursor := destination_id
	while cursor != origin_id and previous.has(cursor):
		cursor = str(previous[cursor])
		path.append(cursor)
	if path.back() != origin_id:
		return []
	path.reverse()
	return path


static func clean_shipments(value: Variant, route_id: String, max_quantity: int) -> Dictionary:
	var cleaned: Dictionary = {}
	if not value is Dictionary:
		return cleaned
	for key_variant in value:
		var key := str(key_variant)
		if not key.is_valid_int():
			continue
		var cycle := int(key)
		var row_variant: Variant = value[key_variant]
		if not row_variant is Dictionary or str(row_variant.get("shipment_id", "")) != "%s-%d" % [route_id, cycle]:
			continue
		var state := str(row_variant.get("status", ""))
		if not ["empty", "in_transit", "delivered", "demand_filled", "intercepted"].has(state):
			continue
		cleaned[key] = {
			"shipment_id": str(row_variant["shipment_id"]),
			"cycle": maxi(0, cycle),
			"quantity": clampi(int(row_variant.get("quantity", 0)), 0, max_quantity),
			"arrival_step": maxi(0, int(row_variant.get("arrival_step", 0))),
			"status": state,
			"delivered_units": clampi(int(row_variant.get("delivered_units", 0)), 0, max_quantity),
		}
	return cleaned
