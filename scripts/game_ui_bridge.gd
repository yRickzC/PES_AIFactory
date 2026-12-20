extends "res://scripts/game_module_35.gd"

const TreeCanopy = preload("res://scripts/tree_canopy.gd")
const ActionWeapons = preload("res://scripts/player_weapon_catalog.gd")
var _interact_with_dialogue := false


func _try_player_dodge() -> bool:
	return player.try_dodge()

func _on_mobile_action(action: String) -> void:
	if market_open or element_catalog_open or shipyard_open or orbital_outpost_open or ship_routes_open:
		return
	match action:
		"interact":
			if current_layer == "surface":
				_interact_surface_target_with_dialogue()
			elif current_layer == "expedition" and str(get("planetary_expedition_layer")) == "cavern":
				call("_interact_expedition_dungeon")
			else:
				_mine_nearest_cave_resource()
		"attack":
			_player_attack()
		"dodge":
			if _try_player_dodge():
				status_message = "Esquiva pronta."
			else:
				status_message = "Esquiva recarregando."
		"skill":
			if current_layer == "cave" or (current_layer == "expedition" and str(get("planetary_expedition_layer")) == "cavern") or _hammer_skill_available() or (is_instance_valid(pvp_session) and bool(pvp_session.call("is_duel_active"))):
				_use_weapon_skill()
			else:
				status_message = "A habilidade da arma fica disponível na caverna ou em duelo."
		"cave":
			_toggle_cave_layer()
		"eat":
			_eat_field_food()
		"routes":
			_ensure_ship_routes_open()
		"craft_wire":
			_craft_copper_wire()
		"craft_pickaxe":
			_craft_primitive_tool("stone_pickaxe")
		"craft_sword":
			_craft_primitive_tool("stone_sword")
		"craft_hammer":
			_craft_primitive_tool("stone_hammer")
		"craft_belt":
			_craft_belt()
		"craft_circuit":
			_craft_circuit()
		"craft_capsule":
			_craft_bio_capsule()
		"npc_talk":
			super._interact_villager()
		"npc_market":
			_toggle_village_market()
	queue_redraw()
	_refresh_hud()


func _hammer_skill_available() -> bool:
	if is_instance_valid(pvp_session) and bool(pvp_session.call("is_duel_active")):
		return false
	return ActionWeapons.equipped_weapon(self) == ActionWeapons.HAMMER and ["surface", "expedition"].has(current_layer)


func _interact_villager() -> void:
	super._interact_villager()
	var villager_id := _nearest_villager(player.global_position, TILE_SIZE * 1.6)
	if _interact_with_dialogue and not villager_id.is_empty() and game_ui != null:
		game_ui.call("open_npc_dialogue", villagers[villager_id])


func _interact_surface_target_with_dialogue() -> void:
	_interact_with_dialogue = true
	_interact_surface_target()
	_interact_with_dialogue = false


func _craft_belt() -> void:
	if int(inventory.get("wood", 0)) < 1 or int(inventory.get("stone", 0)) < 1:
		status_message = "Esteira precisa de 1 madeira e 1 pedra."
		return
	inventory["wood"] = int(inventory.get("wood", 0)) - 1
	inventory["stone"] = int(inventory.get("stone", 0)) - 1
	inventory["belt"] = int(inventory.get("belt", 0)) + 1
	status_message = "Esteira fabricada. Selecione Esteira e clique no terreno para colocar."
	_refresh_hud()
	queue_redraw()


func _craft_primitive_tool(item_id: String) -> void:
	var recipe: Dictionary = {}
	match item_id:
		"stone_pickaxe": recipe = {"wood": 2, "stone": 2}
		"stone_sword": recipe = {"wood": 2, "stone": 1}
		"stone_hammer": recipe = {"wood": 1, "stone": 3}
		_: return
	if int(inventory.get(item_id, 0)) > 0:
		status_message = "Você já fabricou essa ferramenta."
		return
	for material in recipe:
		if int(inventory.get(material, 0)) < int(recipe[material]):
			status_message = "Ferramenta precisa de %s." % _cost_text(recipe)
			return
	for material in recipe:
		inventory[material] = int(inventory.get(material, 0)) - int(recipe[material])
	inventory[item_id] = 1
	player.play_action(item_id)
	status_message = "%s fabricada e colocada na sua barra rápida." % _item_name(item_id).capitalize()
	_refresh_hud()
	queue_redraw()


func _advance_visual_feedback(delta: float) -> void:
	boss_hit_timer = maxf(0.0, boss_hit_timer - delta)
	for cell_variant in world_impact_timers.keys():
		var cell: Vector2i = cell_variant
		var remaining := maxf(0.0, float(world_impact_timers[cell]) - delta)
		if remaining <= 0.0:
			world_impact_timers.erase(cell)
		else:
			world_impact_timers[cell] = remaining
	for child in get_children():
		if child.is_in_group("world_tree_canopy"):
			child.set("impact_timer", float(world_impact_timers.get(child.get("cell"), 0.0)))
			child.queue_redraw()


func _mine_nearest_cave_resource() -> void:
	var best_cell := Vector2i(-1, -1)
	var best_distance := TILE_SIZE * (2.4 + float(call("_equipment_mining_reach_bonus")))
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
		tree.set("cell", cell)
		tree.set("variant", posmod(world_seed + cell.x * 31 + cell.y * 17, 8))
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
