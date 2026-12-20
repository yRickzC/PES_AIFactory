extends RefCounted

const MAX_STACK_SIZE := 64
const HOTBAR_SLOT_COUNT := 9
const BACKPACK_COLUMNS := 9
const BACKPACK_ROWS := 4
const BACKPACK_SLOT_COUNT := BACKPACK_COLUMNS * BACKPACK_ROWS
const MIN_SLOT_COUNT := HOTBAR_SLOT_COUNT + BACKPACK_SLOT_COUNT


static func normalize_layout(saved_layout: Array, inventory: Dictionary) -> Array:
	var remaining: Dictionary = {}
	for item_variant in inventory.keys():
		var item_id := str(item_variant)
		var count := maxi(0, int(inventory.get(item_variant, 0)))
		if count > 0:
			remaining[item_id] = count
	var layout: Array = []
	for row_variant in saved_layout:
		if not row_variant is Dictionary:
			layout.append({})
			continue
		var row: Dictionary = row_variant
		var item_id := str(row.get("item_id", ""))
		var available := int(remaining.get(item_id, 0))
		var count := mini(mini(MAX_STACK_SIZE, maxi(0, int(row.get("count", 0)))), available)
		if item_id.is_empty() or count <= 0:
			layout.append({})
			continue
		layout.append({"item_id": item_id, "count": count})
		remaining[item_id] = available - count
	var item_ids: Array = remaining.keys()
	item_ids.sort()
	for item_variant in item_ids:
		var item_id := str(item_variant)
		var count := maxi(0, int(remaining.get(item_id, 0)))
		for index in range(layout.size()):
			if count <= 0:
				break
			var existing: Dictionary = layout[index]
			if existing.is_empty() or str(existing.get("item_id", "")) != item_id:
				continue
			var moved := mini(MAX_STACK_SIZE - int(existing.get("count", 0)), count)
			if moved > 0:
				existing["count"] = int(existing.get("count", 0)) + moved
				layout[index] = existing
				count -= moved
		while count > 0:
			var stack_size := mini(MAX_STACK_SIZE, count)
			var placed := false
			for index in range(layout.size()):
				if (layout[index] as Dictionary).is_empty():
					layout[index] = {"item_id": item_id, "count": stack_size}
					placed = true
					break
			if not placed:
				layout.append({"item_id": item_id, "count": stack_size})
			count -= stack_size
	while layout.size() < MIN_SLOT_COUNT:
		layout.append({})
	return layout


static func move_stacks(saved_layout: Array, source_index: int, target_index: int) -> Array:
	var layout := saved_layout.duplicate(true)
	if source_index < 0 or target_index < 0 or source_index >= layout.size() or target_index >= layout.size() or source_index == target_index:
		return layout
	var source: Dictionary = layout[source_index]
	var target: Dictionary = layout[target_index]
	if source.is_empty():
		return layout
	if target.is_empty():
		layout[target_index] = source.duplicate(true)
		layout[source_index] = {}
	elif str(source.get("item_id", "")) == str(target.get("item_id", "")):
		var moved := mini(MAX_STACK_SIZE - int(target.get("count", 0)), int(source.get("count", 0)))
		if moved > 0:
			target["count"] = int(target.get("count", 0)) + moved
			source["count"] = int(source.get("count", 0)) - moved
			layout[target_index] = target
			layout[source_index] = {} if int(source["count"]) <= 0 else source
	else:
		layout[source_index] = target.duplicate(true)
		layout[target_index] = source.duplicate(true)
	return layout


static func split_stack(saved_layout: Array, slot_index: int) -> Array:
	return split_stack_amount(saved_layout, slot_index, 0)


static func split_stack_amount(saved_layout: Array, slot_index: int, requested_amount: int = 0) -> Array:
	var layout := saved_layout.duplicate(true)
	if slot_index < 0 or slot_index >= layout.size():
		return layout
	var source: Dictionary = layout[slot_index]
	var count := int(source.get("count", 0))
	if source.is_empty() or count < 2:
		return layout
	var target_index := -1
	for index in range(layout.size()):
		if (layout[index] as Dictionary).is_empty():
			target_index = index
			break
	if target_index < 0:
		target_index = layout.size()
		layout.append({})
	var split_count := floori(float(count) / 2.0) if requested_amount <= 0 else mini(count - 1, requested_amount)
	if split_count <= 0:
		return layout
	source["count"] = count - split_count
	layout[slot_index] = source
	layout[target_index] = {"item_id": str(source["item_id"]), "count": split_count}
	return layout
