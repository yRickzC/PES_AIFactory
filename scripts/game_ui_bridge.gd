extends "res://scripts/game_module_30.gd"

const TreeCanopy = preload("res://scripts/tree_canopy.gd")


func _on_mobile_action(action: String) -> void:
	if market_open or element_catalog_open or shipyard_open or orbital_outpost_open:
		return
	match action:
		"interact":
			if current_layer == "surface":
				_interact_surface_target()
			else:
				_mine_nearest_cave_resource()
		"attack":
			_player_attack()
		"dodge":
			if player.try_dodge():
				status_message = "Esquiva pronta."
			else:
				status_message = "Esquiva recarregando."
		"skill":
			if current_layer == "cave":
				_use_weapon_skill()
			else:
				status_message = "A habilidade da arma fica disponível na caverna."
		"cave":
			_toggle_cave_layer()
		"eat":
			_eat_field_food()
		"craft_wire":
			_craft_copper_wire()
		"craft_circuit":
			_craft_circuit()
		"craft_capsule":
			_craft_bio_capsule()
	queue_redraw()
	_refresh_hud()


func _mine_nearest_cave_resource() -> void:
	var best_cell := Vector2i(-1, -1)
	var best_distance := TILE_SIZE * 2.4
	for cell_variant in cave_resource_pillars:
		var cell: Vector2i = cell_variant
		var distance := player.global_position.distance_to(_cell_center(cell))
		if distance < best_distance:
			best_cell = cell
			best_distance = distance
	if best_cell.x < 0:
		status_message = "Aproxime-se de uma coluna mineral para minerar."
		return
	_mine_cell(best_cell)


func _sync_tree_canopies() -> void:
	for child in get_children():
		if child.is_in_group("world_tree_canopy"):
			child.queue_free()
	if current_layer != "surface":
		return
	for cell_variant in resources:
		var cell: Vector2i = cell_variant
		var entry: Dictionary = resources[cell]
		if str(entry.get("kind", "")) != "wood" or int(entry.get("remaining", 0)) <= 0:
			continue
		var tree: Node2D = TreeCanopy.new()
		tree.add_to_group("world_tree_canopy")
		tree.position = _cell_center(cell) + Vector2(0.0, TILE_SIZE * 0.5)
		tree.set("variant", posmod(world_seed + cell.x * 31 + cell.y * 17, 4))
		add_child(tree)


func _pixel_terrain_kind(cell: Vector2i) -> String:
	if current_layer == "surface":
		match int(terrain.get(cell, TERRAIN_WATER)):
			TERRAIN_GRASS: return "grass"
			TERRAIN_ROCK: return "rock"
			TERRAIN_LAVA: return "lava"
			_: return "water"
	if dungeon_wall_cells.has(cell) or _is_cave_wall(cell):
		return "cave_wall"
	if dungeon_floor_cells.has(cell) or cave_carved_cells.has(cell):
		return "cave_floor"
	return "cave_floor"
