extends "res://scripts/game_module_41.gd"

const EXPEDITION_FAUNA_MIN_DISTANCE: float = 10.0
const EXPEDITION_FAUNA_MAX_DISTANCE: float = 27.0
const EXPEDITION_FAUNA_TEMPLATES: Dictionary = {
	"moon": ["skitter", "grazer", "stalker", "skitter", "stalker", "grazer"],
	"arid": ["skitter", "stalker", "skitter", "grazer", "skitter", "stalker"],
	"temperate": ["grazer", "grazer", "stalker", "skitter", "grazer", "stalker"],
	"ice": ["grazer", "stalker", "skitter", "grazer", "stalker", "skitter"],
}

var expedition_fauna_context: bool = false
var expedition_fauna_ui_timer: float = 0.0
var expedition_fauna_layer: String = "surface"


func _generate_world() -> void:
	super._generate_world()
	expedition_fauna_context = false
	expedition_fauna_layer = "surface"


func _build_active_planetary_surface() -> void:
	super._build_active_planetary_surface()
	if planetary_expedition_surface.is_empty():
		return
	var world_state: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {})
	if world_state.has("creatures") and world_state["creatures"] is Array:
		planetary_expedition_surface["creatures"] = _deserialize_expedition_fauna(world_state["creatures"], planetary_expedition_body_id)
	else:
		planetary_expedition_surface["creatures"] = _generate_expedition_fauna()


func _generate_expedition_fauna() -> Dictionary:
	var fauna: Dictionary = {}
	if planetary_expedition_surface.is_empty():
		return fauna
	var body_class := str(planetary_expedition_surface.get("body_class", "moon"))
	var templates: Array = EXPEDITION_FAUNA_TEMPLATES.get(body_class, EXPEDITION_FAUNA_TEMPLATES["moon"])
	var rng := RandomNumberGenerator.new()
	rng.seed = _expedition_fauna_seed(planetary_expedition_body_id)
	var occupied: Array[Vector2i] = []
	for index in range(templates.size()):
		var template := str(templates[index])
		var cell := _find_expedition_fauna_spawn(rng, occupied, template)
		if cell.x < 0:
			continue
		occupied.append(cell)
		var species_seed := posmod(rng.randi() + index * 1543, 2147483647)
		var creature := _make_creature(template, maxi(1, species_seed), cell)
		creature["id"] = "exp_%s_%s_%d_%d" % [planetary_expedition_body_id, template, cell.x, cell.y]
		creature["species_id"] = "%s_%s_%d" % [planetary_expedition_body_id, template, species_seed]
		creature["habitat_biome"] = str((planetary_expedition_surface.get("biomes", {}) as Dictionary).get(cell, "highlands"))
		fauna[str(creature["id"])] = creature
	return fauna


func _expedition_fauna_seed(body_id: String) -> int:
	var value := posmod(world_seed * 37 + int(planetary_expedition_surface.get("seed", world_seed)), 2147483647)
	for index in range(body_id.length()):
		value = posmod(value * 31 + body_id.unicode_at(index), 2147483647)
	return maxi(1, value)


func _find_expedition_fauna_spawn(rng: RandomNumberGenerator, occupied: Array[Vector2i], template: String) -> Vector2i:
	var size := int(planetary_expedition_surface.get("size", 0))
	var spawn: Vector2i = planetary_expedition_surface.get("spawn", Vector2i.ZERO)
	var terrain: Dictionary = planetary_expedition_surface.get("terrain", {})
	var biomes: Dictionary = planetary_expedition_surface.get("biomes", {})
	var resources: Dictionary = planetary_expedition_surface.get("resources", {})
	for _attempt in range(240):
		var cell := Vector2i(rng.randi_range(4, size - 5), rng.randi_range(4, size - 5))
		var distance := cell.distance_to(spawn)
		if distance < EXPEDITION_FAUNA_MIN_DISTANCE or distance > EXPEDITION_FAUNA_MAX_DISTANCE:
			continue
		if int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_GRASS or resources.has(cell):
			continue
		var biome := str(biomes.get(cell, BIOME_HIGHLANDS))
		if float((WILDLIFE_HABITAT_WEIGHTS.get(template, {}) as Dictionary).get(biome, 0.0)) <= 0.0:
			continue
		var separated := true
		for other in occupied:
			if cell.distance_to(other) < 3.2:
				separated = false
				break
		if separated:
			return cell
	return Vector2i(-1, -1)


func _save_active_planetary_surface() -> void:
	super._save_active_planetary_surface()
	if not planetary_expedition_active or planetary_expedition_surface.is_empty():
		return
	var world_state: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {})
	world_state["creatures"] = _serialize_expedition_fauna(planetary_expedition_surface.get("creatures", {}))
	planetary_expedition_worlds[planetary_expedition_body_id] = world_state


func _serialize_planetary_expedition() -> Dictionary:
	var payload := super._serialize_planetary_expedition()
	var rows: Array = payload.get("worlds", [])
	for row_variant in rows:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var body_id := str(row.get("body_id", ""))
		var world_state: Dictionary = planetary_expedition_worlds.get(body_id, {})
		row["creatures"] = (world_state.get("creatures", []) as Array).duplicate(true)
	payload["worlds"] = rows
	return payload


func _deserialize_planetary_expedition(payload: Dictionary, saved_version: int) -> void:
	super._deserialize_planetary_expedition(payload, saved_version)
	if saved_version < 50:
		return
	var saved: Variant = payload.get("planetary_expedition", {})
	if not saved is Dictionary or not saved.has("worlds") or not saved["worlds"] is Array:
		return
	for row_variant in saved["worlds"]:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var body_id := str(row.get("body_id", ""))
		if not EXPEDITION_SURFACE_BODIES.has(body_id) or not row.get("creatures", []) is Array:
			continue
		var world_state: Dictionary = planetary_expedition_worlds.get(body_id, {})
		world_state["creatures"] = (row["creatures"] as Array).duplicate(true)
		planetary_expedition_worlds[body_id] = world_state
	if planetary_expedition_active:
		var active_state: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {})
		planetary_expedition_surface["creatures"] = _deserialize_expedition_fauna(active_state.get("creatures", []), planetary_expedition_body_id)
		if creature_battle.get("active", false) and not (planetary_expedition_surface["creatures"] as Dictionary).has(str(creature_battle.get("wild_id", ""))):
			creature_battle.clear()


func _serialize_expedition_fauna(value: Variant) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if not value is Dictionary:
		return rows
	var creature_ids: Array = value.keys()
	creature_ids.sort()
	for creature_id_variant in creature_ids:
		var creature_id := str(creature_id_variant)
		var creature: Dictionary = value[creature_id]
		var row := _serialize_wild_creature(creature)
		row["habitat_biome"] = str(creature.get("habitat_biome", "highlands"))
		rows.append(row)
	return rows


func _deserialize_expedition_fauna(value: Variant, body_id: String, layer := "surface") -> Dictionary:
	var fauna: Dictionary = {}
	if not value is Array:
		return fauna
	for row_variant in value:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var creature := _deserialize_wild_creature(row)
		var creature_id := str(creature.get("id", ""))
		if creature_id.is_empty() or not creature_id.begins_with("exp_%s_" % body_id):
			continue
		var position: Vector2 = creature.get("position", Vector2.ZERO)
		if not _expedition_wild_walkable(position, layer):
			continue
		creature["target_position"] = position if not _expedition_wild_walkable(creature.get("target_position", position), layer) else creature.get("target_position", position)
		creature["habitat_biome"] = str(row.get("habitat_biome", "highlands"))
		if str(creature.get("state", "")) == "battle":
			creature["state"] = "resting"
			creature["think_timer"] = 1.0
		fauna[creature_id] = creature
	return fauna


func _expedition_wild_walkable(position: Vector2, layer := "surface") -> bool:
	var world := _expedition_fauna_storage(layer)
	var size := int(world.get("size", 0))
	var cell := _world_to_cell(position)
	if cell.x < 1 or cell.y < 1 or cell.x >= size - 1 or cell.y >= size - 1:
		return false
	var terrain_kind := int((world.get("terrain", {}) as Dictionary).get(cell, TERRAIN_WATER))
	return terrain_kind == TERRAIN_GRASS if layer == "cavern" else terrain_kind != TERRAIN_WATER


func _is_wild_walkable(position: Vector2) -> bool:
	if expedition_fauna_context:
		return _expedition_wild_walkable(position, expedition_fauna_layer)
	return super._is_wild_walkable(position)


func _advance_wildlife(delta: float) -> void:
	if current_layer != "expedition":
		super._advance_wildlife(delta)
		return
	var context := _begin_expedition_fauna_context()
	super._advance_wildlife(delta)
	_end_expedition_fauna_context(context)
	expedition_fauna_ui_timer = maxf(0.0, expedition_fauna_ui_timer - delta)
	if expedition_fauna_ui_timer <= 0.0:
		expedition_fauna_ui_timer = 0.35
		if is_instance_valid(planetary_expedition_ui):
			planetary_expedition_ui.call("refresh")


func _begin_expedition_fauna_context() -> Dictionary:
	var active_layer := _active_expedition_fauna_layer() if current_layer == "expedition" else "surface"
	var source: Dictionary = _expedition_fauna_storage(active_layer)
	var context := {"home_wildlife": wild_creatures, "home_biomes": biomes, "layer": current_layer, "fauna_context": expedition_fauna_context, "fauna_layer": expedition_fauna_layer, "active_fauna_layer": active_layer}
	wild_creatures = (source.get("creatures", {}) as Dictionary).duplicate(true)
	biomes = (source.get("biomes", {}) as Dictionary).duplicate(true)
	current_layer = "surface"
	expedition_fauna_context = true
	expedition_fauna_layer = active_layer
	return context


func _end_expedition_fauna_context(context: Dictionary) -> void:
	_store_expedition_fauna(str(context.get("active_fauna_layer", expedition_fauna_layer)), wild_creatures.duplicate(true))
	wild_creatures = context.get("home_wildlife", {})
	biomes = context.get("home_biomes", {})
	current_layer = str(context.get("layer", "expedition"))
	expedition_fauna_context = bool(context.get("fauna_context", false))
	expedition_fauna_layer = str(context.get("fauna_layer", "surface"))


func _active_expedition_fauna_layer() -> String:
	return "surface"


func _expedition_fauna_storage(layer: String) -> Dictionary:
	return planetary_expedition_surface


func _store_expedition_fauna(layer: String, creatures: Dictionary) -> void:
	var source := _expedition_fauna_storage(layer)
	source["creatures"] = creatures


func _capture_nearest_creature() -> void:
	if current_layer != "expedition":
		super._capture_nearest_creature()
		return
	var previous_catalog_size := creature_catalog.size()
	var context := _begin_expedition_fauna_context()
	super._capture_nearest_creature()
	_end_expedition_fauna_context(context)
	if creature_catalog.size() > previous_catalog_size:
		var captured_index := creature_catalog.size() - 1
		var captured: Dictionary = creature_catalog[captured_index]
		captured["origin_body_id"] = planetary_expedition_body_id
		creature_catalog[captured_index] = captured
	if is_instance_valid(planetary_expedition_ui):
		planetary_expedition_ui.call("refresh")


func _start_creature_battle() -> void:
	if current_layer != "expedition":
		super._start_creature_battle()
		return
	var context := _begin_expedition_fauna_context()
	super._start_creature_battle()
	_end_expedition_fauna_context(context)
	if is_instance_valid(planetary_expedition_ui):
		planetary_expedition_ui.call("refresh")


func _player_attack() -> void:
	if current_layer != "expedition":
		super._player_attack()
		return
	var context := _begin_expedition_fauna_context()
	player.play_action("stone_sword" if int(inventory.get("stone_sword", 0)) > 0 else "")
	_attack_nearest_wild_creature()
	_end_expedition_fauna_context(context)


func _draw_planetary_expedition() -> void:
	super._draw_planetary_expedition()
	if planetary_expedition_surface.is_empty():
		return
	var context := _begin_expedition_fauna_context()
	_draw_wildlife()
	_end_expedition_fauna_context(context)


func _expedition_fauna_summary() -> String:
	if current_layer != "expedition":
		return ""
	var creatures: Dictionary = planetary_expedition_surface.get("creatures", {})
	var nearby := 0
	var predators := 0
	for creature_variant in creatures.values():
		var creature: Dictionary = creature_variant
		if player.global_position.distance_to(Vector2(creature.get("position", Vector2.ZERO))) > TILE_SIZE * 7.0:
			continue
		nearby += 1
		if str(creature.get("template", "")) == "stalker":
			predators += 1
	return "%d criatura(s) por perto · %d predador(es)" % [nearby, predators]
