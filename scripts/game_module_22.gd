extends "res://scripts/game_module_21.gd"

func _serialize_ship_design() -> Dictionary:
	var module_rows: Array[Dictionary] = []
	var module_cells: Array = ship_modules.keys()
	module_cells.sort_custom(func(a: Variant, b: Variant) -> bool:
		var cell_a: Vector2i = a
		var cell_b: Vector2i = b
		return cell_a.y < cell_b.y if cell_a.y != cell_b.y else cell_a.x < cell_b.x
	)
	for cell_variant in module_cells:
		var cell: Vector2i = cell_variant
		module_rows.append({"x": cell.x, "y": cell.y, "kind": str(ship_modules[cell])})
	var finish_rows: Array[Dictionary] = []
	var finish_cells: Array = ship_finishes.keys()
	finish_cells.sort_custom(func(a: Variant, b: Variant) -> bool:
		var cell_a: Vector2i = a
		var cell_b: Vector2i = b
		return cell_a.y < cell_b.y if cell_a.y != cell_b.y else cell_a.x < cell_b.x
	)
	for cell_variant in finish_cells:
		var cell: Vector2i = cell_variant
		if ship_modules.has(cell):
			finish_rows.append({"x": cell.x, "y": cell.y, "finish": clampi(int(ship_finishes[cell]), 0, SHIP_FINISH_COLORS.size() - 1)})
	return {"modules": module_rows, "finishes": finish_rows, "crew": ship_crew.duplicate(true), "foundry_progress": clampf(ship_foundry_progress, 0.0, 2.999), "hydroponics_progress": clampf(ship_hydroponics_progress, 0.0, 89.999), "fuel": ship_fuel, "orbital": ship_orbital, "deck": shipyard_deck, "selected_finish": shipyard_selected_finish}


func _deserialize_ship_design(payload: Dictionary, saved_version: int) -> void:
	ship_modules.clear()
	ship_finishes.clear()
	ship_crew.clear()
	ship_foundry_progress = 0.0
	ship_hydroponics_progress = 0.0
	ship_fuel = 0
	ship_orbital = false
	shipyard_open = false
	shipyard_deck = "logic"
	shipyard_selected_module = "core"
	shipyard_selected_finish = 0
	if saved_version < 37:
		return
	var saved_ship: Variant = payload.get("ship_design", {})
	if not saved_ship is Dictionary:
		return
	var module_rows: Variant = saved_ship.get("modules", [])
	if not module_rows is Array or module_rows.size() > MAX_SHIP_MODULES:
		return
	var core_seen := false
	for row_variant in module_rows:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var cell := Vector2i(int(row.get("x", 9999)), int(row.get("y", 9999)))
		var kind := str(row.get("kind", ""))
		if saved_version < 48 and kind == "orbital_scanner":
			continue
		if abs(cell.x) > MAX_SHIP_COORDINATE or abs(cell.y) > MAX_SHIP_COORDINATE or not SHIP_PART_COSTS.has(kind) or ship_modules.has(cell):
			continue
		if kind == "core":
			if core_seen or cell != Vector2i.ZERO:
				continue
			core_seen = true
		elif cell == Vector2i.ZERO:
			continue
		ship_modules[cell] = kind
	if not core_seen or not _ship_layout_connected(ship_modules):
		ship_modules.clear()
	var finish_rows: Variant = saved_ship.get("finishes", [])
	if finish_rows is Array:
		for row_variant in finish_rows:
			if not row_variant is Dictionary:
				continue
			var row: Dictionary = row_variant
			var cell := Vector2i(int(row.get("x", 9999)), int(row.get("y", 9999)))
			if ship_modules.has(cell):
				ship_finishes[cell] = clampi(int(row.get("finish", 0)), 0, SHIP_FINISH_COLORS.size() - 1)
	if saved_version >= 45 and ship_modules.has(Vector2i.ZERO):
		var crew_rows: Variant = saved_ship.get("crew", [])
		var counts: Dictionary = _ship_stats()["counts"]
		if crew_rows is Array and int(counts.get("crew_quarters", 0)) > 0 and int(counts.get("orbital_foundry", 0)) > 0:
			for row_variant in crew_rows:
				if ship_crew.size() >= mini(MAX_SHIP_CREW, int(counts.get("crew_quarters", 0))):
					break
				if not row_variant is Dictionary:
					continue
				var crew_row: Dictionary = row_variant
				var crew_id := str(crew_row.get("id", ""))
				var role := str(crew_row.get("role", ""))
				if crew_id.is_empty() or not ["blacksmith", "farmer"].has(role):
					continue
				if role == "blacksmith" and int(counts.get("orbital_foundry", 0)) < 1:
					continue
				if role == "farmer" and int(counts.get("hydroponics", 0)) < 1:
					continue
				var duplicate_id := false
				var duplicate_role := false
				for saved_member in ship_crew:
					if str(saved_member.get("id", "")) == crew_id:
						duplicate_id = true
					if str(saved_member.get("role", "")) == role:
						duplicate_role = true
				if not duplicate_id and not duplicate_role:
					ship_crew.append({"id": crew_id, "name": str(crew_row.get("name", "Tripulante")), "role": role, "species_name": str(crew_row.get("species_name", "Espécie nativa"))})
	if _ship_has_crew_role("blacksmith"):
		ship_foundry_progress = clampf(float(saved_ship.get("foundry_progress", 0.0)), 0.0, 2.999)
	if _ship_has_crew_role("farmer"):
		ship_hydroponics_progress = clampf(float(saved_ship.get("hydroponics_progress", 0.0)), 0.0, 89.999)
	var saved_deck := str(saved_ship.get("deck", "logic"))
	shipyard_deck = saved_deck if ["logic", "visual"].has(saved_deck) else "logic"
	shipyard_selected_finish = clampi(int(saved_ship.get("selected_finish", 0)), 0, SHIP_FINISH_COLORS.size() - 1)
	var stats := _ship_stats()
	ship_fuel = clampi(int(saved_ship.get("fuel", 0)), 0, int(stats["capacity"]))
	ship_orbital = bool(saved_ship.get("orbital", false)) and bool(stats["ready"])
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("close")
		ship_workshop_ui.call("refresh")


func _draw_ship_orbit() -> void:
	if not orbital_map_active or not ship_orbital or str(ship_current_body_id) != "home_orbit" or current_layer != "surface":
		return
	var world_pixels := float(WORLD_SIZE) * TILE_SIZE
	var center := Vector2(world_pixels * 0.5, world_pixels * 0.5)
	var orbit_radius := world_pixels * 0.35
	draw_arc(center, orbit_radius, 0.0, TAU, 96, Color("91c4ce", 0.54), 2.0, true)
	var ship_position := center + Vector2(orbit_radius * 0.82, -orbit_radius * 0.57)
	var finish_index := clampi(int(ship_finishes.get(Vector2i.ZERO, 0)), 0, SHIP_FINISH_COLORS.size() - 1)
	var hull_color := SHIP_FINISH_COLORS[finish_index]
	draw_circle(ship_position, 12.0, Color("071116", 0.75))
	draw_colored_polygon(PackedVector2Array([
		ship_position + Vector2(-16.0, 7.0),
		ship_position + Vector2(12.0, 0.0),
		ship_position + Vector2(-16.0, -7.0),
	]), hull_color)
	draw_line(ship_position + Vector2(-10.0, 0.0), ship_position + Vector2(8.0, 0.0), Color("f4d994"), 2.0, true)
