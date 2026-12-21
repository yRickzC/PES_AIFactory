extends "res://scripts/game_module_42.gd"

const ExpeditionCavern = preload("res://scripts/planetary_expedition_cavern.gd")
const CavernFauna = preload("res://scripts/planetary_cavern_fauna.gd")
const CAVERN_WALK_DISTANCE: float = 2.4
const CAVERN_NODE_COUNT_PER_VEIN: int = 2

var planetary_expedition_layer: String = "surface"
var planetary_expedition_cavern: Dictionary = {}


func _generate_world() -> void:
	super._generate_world()
	planetary_expedition_layer = "surface"
	planetary_expedition_cavern.clear()


func _deploy_planetary_capsule() -> bool:
	planetary_expedition_layer = "surface"
	planetary_expedition_cavern.clear()
	return super._deploy_planetary_capsule()


func _build_active_planetary_surface() -> void:
	super._build_active_planetary_surface()
	planetary_expedition_cavern.clear()
	if planetary_expedition_surface.is_empty():
		return
	var generator = ExpeditionCavern.new()
	planetary_expedition_cavern = generator.generate(world_seed, planetary_expedition_body_id, planetary_expedition_surface, EXPEDITION_WORLD_SIZE)
	var veins: Dictionary = _make_expedition_veins()
	planetary_expedition_surface["veins"] = veins
	_populate_cavern_vein_nodes()
	_apply_saved_expedition_veins()
	_restore_or_seed_cavern_fauna(planetary_expedition_worlds.get(planetary_expedition_body_id, {}))
	planetary_expedition_surface["cavern"] = planetary_expedition_cavern


func _restore_or_seed_cavern_fauna(world_state: Dictionary) -> void:
	if bool(world_state.get("cavern_fauna_initialized", false)):
		planetary_expedition_cavern["creatures"] = _deserialize_expedition_fauna(world_state.get("cavern_creatures", []), planetary_expedition_body_id, "cavern")
		planetary_expedition_cavern["fauna_initialized"] = true
		return
	planetary_expedition_cavern = CavernFauna.ensure_population(planetary_expedition_cavern, world_seed, planetary_expedition_body_id, Callable(self, "_make_creature"))


func _make_expedition_veins() -> Dictionary:
	var veins: Dictionary = {}
	var resources: Dictionary = planetary_expedition_surface.get("resources", {})
	for cell_variant in resources.keys():
		var cell: Vector2i = cell_variant
		var deposit: Dictionary = resources[cell]
		var kind := str(deposit.get("kind", ""))
		var deposit_id := str(deposit.get("deposit_id", "%d_%d_%s" % [cell.x, cell.y, kind]))
		var vein_id := "vein_%s_%s" % [planetary_expedition_body_id, deposit_id.replace(":", "_")]
		var maximum := clampi(int(deposit.get("maximum", 1)), 1, 1000)
		var vein := {"id": vein_id, "kind": kind, "remaining": clampi(int(deposit.get("remaining", maximum)), 0, maximum), "maximum": maximum}
		deposit["vein_id"] = vein_id
		resources[cell] = deposit
		veins[vein_id] = vein
	planetary_expedition_surface["resources"] = resources
	return veins


func _populate_cavern_vein_nodes() -> void:
	var cave_terrain: Dictionary = planetary_expedition_cavern.get("terrain", {})
	var spawn: Vector2i = planetary_expedition_cavern.get("spawn", Vector2i.ZERO)
	var candidates: Array[Vector2i] = []
	for cell_variant in cave_terrain.keys():
		var cell: Vector2i = cell_variant
		if int(cave_terrain[cell]) == TERRAIN_GRASS and cell.distance_to(spawn) >= 8.0:
			candidates.append(cell)
	candidates.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.y < b.y if a.y != b.y else a.x < b.x
	)
	var rng := RandomNumberGenerator.new()
	rng.seed = maxi(1, int(planetary_expedition_cavern.get("seed", world_seed)) + 8801)
	var vein_ids: Array = (planetary_expedition_surface.get("veins", {}) as Dictionary).keys()
	vein_ids.sort()
	var cave_resources: Dictionary = {}
	for vein_id_variant in vein_ids:
		var vein_id := str(vein_id_variant)
		var vein: Dictionary = planetary_expedition_surface["veins"][vein_id]
		for _node in range(CAVERN_NODE_COUNT_PER_VEIN):
			if candidates.is_empty():
				break
			var cell: Vector2i = candidates.pop_at(rng.randi_range(0, candidates.size() - 1))
			cave_resources[cell] = {"kind": str(vein.get("kind", "")), "vein_id": vein_id, "remaining": int(vein.get("remaining", 0)), "maximum": int(vein.get("maximum", 1))}
	planetary_expedition_cavern["resources"] = cave_resources


func _apply_saved_expedition_veins() -> void:
	var veins: Dictionary = planetary_expedition_surface.get("veins", {})
	var saved_world: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {})
	var rows: Variant = saved_world.get("veins", [])
	if rows is Array:
		for row_variant in rows:
			if not row_variant is Dictionary:
				continue
			var row: Dictionary = row_variant
			var vein_id := str(row.get("id", ""))
			if not veins.has(vein_id) or str(veins[vein_id].get("kind", "")) != str(row.get("kind", "")):
				continue
			var vein: Dictionary = veins[vein_id]
			vein["remaining"] = clampi(int(row.get("remaining", vein["remaining"])), 0, int(vein["maximum"]))
			veins[vein_id] = vein
	planetary_expedition_surface["veins"] = veins
	_sync_expedition_vein_nodes()


func _sync_expedition_vein_nodes() -> void:
	var veins: Dictionary = planetary_expedition_surface.get("veins", {})
	for resource_key in ["resources", "cavern_resources"]:
		var resources: Dictionary = planetary_expedition_surface.get(resource_key, {}) if resource_key == "resources" else planetary_expedition_cavern.get("resources", {})
		for cell_variant in resources.keys():
			var cell: Vector2i = cell_variant
			var deposit: Dictionary = resources[cell]
			var vein_id := str(deposit.get("vein_id", ""))
			if not veins.has(vein_id):
				continue
			var vein: Dictionary = veins[vein_id]
			deposit["remaining"] = int(vein.get("remaining", 0))
			deposit["maximum"] = int(vein.get("maximum", 1))
			resources[cell] = deposit
		if resource_key == "resources":
			planetary_expedition_surface["resources"] = resources
		else:
			planetary_expedition_cavern["resources"] = resources


func _mine_cell(cell: Vector2i) -> bool:
	if current_layer != "expedition":
		return super._mine_cell(cell)
	var resources: Dictionary = planetary_expedition_cavern.get("resources", {}) if planetary_expedition_layer == "cavern" else planetary_expedition_surface.get("resources", {})
	if not resources.has(cell):
		status_message = "Não há depósito neste ponto."
		return false
	var deposit: Dictionary = resources[cell]
	var vein_id := str(deposit.get("vein_id", ""))
	var veins: Dictionary = planetary_expedition_surface.get("veins", {})
	if vein_id.is_empty() or not veins.has(vein_id):
		status_message = "A assinatura do veio não está ligada ao relatório deste corpo."
		return false
	var vein: Dictionary = veins[vein_id]
	var remaining := int(vein.get("remaining", 0))
	if remaining <= 0:
		status_message = "Este veio compartilhado se esgotou nas duas camadas."
		return false
	if int(inventory.get("stone_pickaxe", 0)) <= 0:
		status_message = "Você precisa de uma picareta de pedra para minerar este veio."
		return false
	vein["remaining"] = remaining - 1
	veins[vein_id] = vein
	planetary_expedition_surface["veins"] = veins
	_sync_expedition_vein_nodes()
	var kind := str(vein.get("kind", ""))
	inventory[kind] = int(inventory.get(kind, 0)) + 1
	player.play_action("stone_pickaxe")
	world_impact_timers[cell] = 0.22
	_mark_element_discovered(kind)
	status_message = "+1 %s · veio compartilhado: %d restantes." % [_item_name(kind), remaining - 1]
	if is_instance_valid(planetary_expedition_ui):
		planetary_expedition_ui.call("refresh")
	queue_redraw()
	return true


func _save_active_planetary_surface() -> void:
	super._save_active_planetary_surface()
	if not planetary_expedition_active or planetary_expedition_surface.is_empty():
		return
	var world_state: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {})
	world_state["veins"] = _serialize_expedition_veins()
	world_state["cavern_creatures"] = _serialize_expedition_fauna(planetary_expedition_cavern.get("creatures", {}))
	world_state["cavern_fauna_initialized"] = bool(planetary_expedition_cavern.get("fauna_initialized", false))
	planetary_expedition_worlds[planetary_expedition_body_id] = world_state


func _serialize_expedition_veins() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	var veins: Dictionary = planetary_expedition_surface.get("veins", {})
	var ids: Array = veins.keys()
	ids.sort()
	for id_variant in ids:
		var vein_id := str(id_variant)
		var vein: Dictionary = veins[vein_id]
		rows.append({"id": vein_id, "kind": str(vein.get("kind", "")), "remaining": int(vein.get("remaining", 0)), "maximum": int(vein.get("maximum", 1))})
	return rows


func _serialize_planetary_expedition() -> Dictionary:
	var payload := super._serialize_planetary_expedition()
	payload["layer"] = planetary_expedition_layer
	var rows: Array = payload.get("worlds", [])
	for row_variant in rows:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var world_state: Dictionary = planetary_expedition_worlds.get(str(row.get("body_id", "")), {})
		row["veins"] = (world_state.get("veins", []) as Array).duplicate(true)
		row["cavern_creatures"] = (world_state.get("cavern_creatures", []) as Array).duplicate(true)
		row["cavern_fauna_initialized"] = bool(world_state.get("cavern_fauna_initialized", false))
	payload["worlds"] = rows
	return payload


func _deserialize_planetary_expedition(payload: Dictionary, saved_version: int) -> void:
	var expedition: Variant = payload.get("planetary_expedition", {})
	var saved_layer := str(expedition.get("layer", "surface")) if expedition is Dictionary else "surface"
	planetary_expedition_layer = "cavern" if saved_version >= 51 and saved_layer == "cavern" else "surface"
	super._deserialize_planetary_expedition(payload, saved_version)
	if saved_version < 51 or not expedition is Dictionary:
		if not planetary_expedition_active:
			planetary_expedition_layer = "surface"
		return
	var saved_worlds: Variant = expedition.get("worlds", [])
	if saved_worlds is Array:
		for row_variant in saved_worlds:
			if not row_variant is Dictionary:
				continue
			var row: Dictionary = row_variant
			var body_id := str(row.get("body_id", ""))
			var saved_veins: Variant = row.get("veins", [])
			if not EXPEDITION_SURFACE_BODIES.has(body_id) or not saved_veins is Array:
				continue
			var world_state: Dictionary = planetary_expedition_worlds.get(body_id, {})
			var valid_rows: Array[Dictionary] = []
			for vein_variant in saved_veins:
				if not vein_variant is Dictionary:
					continue
				var vein: Dictionary = vein_variant
				var vein_id := str(vein.get("id", ""))
				var kind := str(vein.get("kind", ""))
				if not vein_id.begins_with("vein_%s_" % body_id) or not periodic_element_by_id.has(kind):
					continue
				var maximum := clampi(int(vein.get("maximum", 1)), 1, 1000)
				valid_rows.append({"id": vein_id, "kind": kind, "remaining": clampi(int(vein.get("remaining", maximum)), 0, maximum), "maximum": maximum})
			world_state["veins"] = valid_rows
			var saved_cavern_fauna: Variant = row.get("cavern_creatures", null)
			if saved_version >= 63 and saved_cavern_fauna is Array:
				world_state["cavern_creatures"] = saved_cavern_fauna.duplicate(true)
				world_state["cavern_fauna_initialized"] = bool(row.get("cavern_fauna_initialized", true))
			planetary_expedition_worlds[body_id] = world_state
	if planetary_expedition_active:
		planetary_expedition_layer = "cavern" if saved_layer == "cavern" else "surface"
		var active_state: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {})
		if bool(active_state.get("cavern_fauna_initialized", false)):
			planetary_expedition_cavern["creatures"] = _deserialize_expedition_fauna(active_state.get("cavern_creatures", []), planetary_expedition_body_id, "cavern")
			planetary_expedition_cavern["fauna_initialized"] = true
		_apply_saved_expedition_veins()
		if not is_walkable(player.position):
			player.position = _cell_center(planetary_expedition_cavern.get("spawn", Vector2i.ZERO)) if planetary_expedition_layer == "cavern" else _cell_center(planetary_expedition_cavern.get("surface_entrance", Vector2i.ZERO))
	else:
		planetary_expedition_layer = "surface"


func _return_from_planetary_expedition() -> bool:
	if planetary_expedition_layer == "cavern":
		status_message = "Volte à superfície antes de embarcar na cápsula."
		return false
	var returned := super._return_from_planetary_expedition()
	if returned:
		planetary_expedition_layer = "surface"
		planetary_expedition_cavern.clear()
	return returned


func _can_toggle_expedition_layer() -> bool:
	if current_layer != "expedition" or planetary_expedition_cavern.is_empty() or bool(creature_battle.get("active", false)):
		return false
	var target: Vector2i = planetary_expedition_cavern.get("spawn", Vector2i.ZERO) if planetary_expedition_layer == "cavern" else planetary_expedition_cavern.get("surface_entrance", Vector2i.ZERO)
	return player.global_position.distance_to(_cell_center(target)) <= TILE_SIZE * CAVERN_WALK_DISTANCE


func _toggle_cave_layer() -> void:
	if current_layer != "expedition":
		super._toggle_cave_layer()
		return
	if not _can_toggle_expedition_layer():
		status_message = "A escada está longe ou seu companheiro ainda está em batalha."
		return
	if planetary_expedition_layer == "surface":
		planetary_expedition_layer = "cavern"
		player.position = _cell_center(planetary_expedition_cavern.get("spawn", Vector2i.ZERO))
		status_message = "Você desceu à caverna; os veios seguem ligados à superfície."
	else:
		planetary_expedition_layer = "surface"
		player.position = _cell_center(planetary_expedition_cavern.get("surface_entrance", Vector2i.ZERO))
		status_message = "Você voltou à superfície pela escada da cápsula."
	player.call("set_touch_direction", Vector2.ZERO)
	if is_instance_valid(planetary_expedition_ui):
		planetary_expedition_ui.call("refresh")
	queue_redraw()
	_refresh_hud()


func is_walkable(world_position: Vector2) -> bool:
	if current_layer != "expedition" or planetary_expedition_layer != "cavern":
		return super.is_walkable(world_position)
	var cell := _world_to_cell(world_position)
	var size := int(planetary_expedition_cavern.get("size", 0))
	return cell.x >= 0 and cell.y >= 0 and cell.x < size and cell.y < size and int((planetary_expedition_cavern.get("terrain", {}) as Dictionary).get(cell, TERRAIN_WATER)) == TERRAIN_GRASS


func _active_expedition_fauna_layer() -> String:
	return planetary_expedition_layer


func _expedition_fauna_storage(layer: String) -> Dictionary:
	return planetary_expedition_cavern if layer == "cavern" else super._expedition_fauna_storage(layer)


func _store_expedition_fauna(layer: String, creatures: Dictionary) -> void:
	if layer == "cavern":
		planetary_expedition_cavern["creatures"] = creatures
		planetary_expedition_cavern["fauna_initialized"] = true
	else:
		super._store_expedition_fauna(layer, creatures)


func _player_attack() -> void:
	if current_layer != "expedition":
		super._player_attack()
		return
	var context := _begin_expedition_fauna_context()
	player.play_action("stone_sword" if int(inventory.get("stone_sword", 0)) > 0 else "")
	_attack_nearest_wild_creature()
	_end_expedition_fauna_context(context)


func _draw_planetary_expedition() -> void:
	if planetary_expedition_layer == "surface":
		super._draw_planetary_expedition()
		_draw_surface_cave_entrance()
		return
	_draw_expedition_cavern()
	var context := _begin_expedition_fauna_context()
	_draw_wildlife()
	_end_expedition_fauna_context(context)


func _draw_surface_cave_entrance() -> void:
	if planetary_expedition_cavern.is_empty():
		return
	var entrance: Vector2i = planetary_expedition_cavern.get("surface_entrance", Vector2i.ZERO)
	var center := _cell_center(entrance)
	var texture: Texture2D = ExpeditionCavern.entrance_texture()
	draw_texture_rect(texture, Rect2(center - Vector2(20.0, 20.0), Vector2(40.0, 40.0)), false)
	if _can_toggle_expedition_layer():
		draw_arc(center, 25.0, 0.0, TAU, 20, Color("e9d796"), 2.0)


func _draw_expedition_cavern() -> void:
	if planetary_expedition_cavern.is_empty():
		return
	var terrain: Dictionary = planetary_expedition_cavern.get("terrain", {})
	var biomes: Dictionary = planetary_expedition_cavern.get("biomes", {})
	var resources: Dictionary = planetary_expedition_cavern.get("resources", {})
	var size := int(planetary_expedition_cavern.get("size", 0))
	var half_view: Vector2 = get_viewport_rect().size / camera.zoom * 0.5
	var min_cell := _world_to_cell(camera.global_position - half_view) - Vector2i.ONE
	var max_cell := _world_to_cell(camera.global_position + half_view) + Vector2i.ONE
	min_cell.x = clampi(min_cell.x, 0, size - 1)
	min_cell.y = clampi(min_cell.y, 0, size - 1)
	max_cell.x = clampi(max_cell.x, 0, size - 1)
	max_cell.y = clampi(max_cell.y, 0, size - 1)
	var seed_value := int(planetary_expedition_cavern.get("seed", world_seed))
	for y in range(min_cell.y, max_cell.y + 1):
		for x in range(min_cell.x, max_cell.x + 1):
			var cell := Vector2i(x, y)
			var floor_tile := int(terrain.get(cell, TERRAIN_ROCK)) == TERRAIN_GRASS
			var variant := posmod(cell.x * 13 + cell.y * 19 + seed_value, 4)
			var color := Color("b2a68b") if floor_tile else Color("55505a")
			var tile := Rect2(Vector2(cell) * TILE_SIZE, Vector2(TILE_SIZE, TILE_SIZE))
			draw_texture_rect(PixelArt.terrain_texture("rock", str(biomes.get(cell, BIOME_HIGHLANDS)), variant), tile, false, color)
			if not floor_tile:
				draw_rect(tile, Color(0.12, 0.12, 0.16, 0.28))
			if resources.has(cell):
				var deposit: Dictionary = resources[cell]
				if int(deposit.get("remaining", 0)) > 0:
					draw_circle(tile.get_center(), 13.0, Color("26232b"))
					draw_texture_rect(PixelArt.inventory_texture(str(deposit.get("kind", ""))), Rect2(tile.position + Vector2(6.0, 6.0), Vector2(20.0, 20.0)), false)
	var entrance := _cell_center(planetary_expedition_cavern.get("spawn", Vector2i.ZERO))
	draw_arc(entrance, 25.0, 0.0, TAU, 20, Color("dfc27f"), 2.0)


func _expedition_fauna_summary() -> String:
	if current_layer == "expedition" and planetary_expedition_layer == "cavern":
		var creature_count := (planetary_expedition_cavern.get("creatures", {}) as Dictionary).size()
		return "Subsolo · %d veios · %d criaturas" % [(planetary_expedition_surface.get("veins", {}) as Dictionary).size(), creature_count]
	return super._expedition_fauna_summary()


func _expedition_layer_button_text() -> String:
	return "Subir à superfície" if planetary_expedition_layer == "cavern" else "Descer à caverna"


func _expedition_can_use_fauna() -> bool:
	return current_layer == "expedition"
