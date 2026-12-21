extends RefCounted

const TEMPLATES: Array[String] = ["grazer", "skitter", "stalker", "stalker"]
const MIN_SPAWN_DISTANCE: float = 8.0
const MIN_CREATURE_DISTANCE: float = 5.0


static func ensure_population(cavern: Dictionary, world_seed: int, body_id: String, create_creature: Callable) -> Dictionary:
	if cavern.is_empty() or bool(cavern.get("fauna_initialized", false)):
		return cavern
	var terrain: Dictionary = cavern.get("terrain", {})
	var resources: Dictionary = cavern.get("resources", {})
	var spawn: Vector2i = cavern.get("spawn", Vector2i.ZERO)
	var vault: Dictionary = cavern.get("vault", {})
	var vault_center: Vector2i = vault.get("center", Vector2i(-1000, -1000))
	var vault_buffer := int(vault.get("radius", 0)) + 4
	var candidates: Array[Vector2i] = []
	for cell_variant in terrain.keys():
		if not cell_variant is Vector2i:
			continue
		var cell: Vector2i = cell_variant
		if int(terrain[cell]) != 0 or resources.has(cell) or cell.distance_to(spawn) < MIN_SPAWN_DISTANCE:
			continue
		if cell.distance_to(vault_center) <= float(vault_buffer):
			continue
		candidates.append(cell)
	candidates.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.y < b.y if a.y != b.y else a.x < b.x
	)
	var rng := RandomNumberGenerator.new()
	rng.seed = maxi(1, int(cavern.get("seed", world_seed)))
	var occupied: Array[Vector2i] = []
	var creatures: Dictionary = {}
	for creature_index in range(TEMPLATES.size()):
		var candidate_index := _select_spawn(candidates, occupied, rng)
		if candidate_index < 0:
			break
		var cell: Vector2i = candidates.pop_at(candidate_index)
		occupied.append(cell)
		var species_seed := maxi(1, int(posmod(int(cavern.get("seed", world_seed)) * 37 + (creature_index + 1) * 1543, 2147483647)))
		var creature_variant: Variant = create_creature.call(TEMPLATES[creature_index], species_seed, cell)
		if not creature_variant is Dictionary:
			continue
		var creature: Dictionary = creature_variant
		creature["id"] = "exp_%s_cavern_%s_%d_%d" % [body_id, TEMPLATES[creature_index], cell.x, cell.y]
		creature["species_id"] = "cavern_%s_%s_%d" % [body_id, TEMPLATES[creature_index], species_seed]
		creature["habitat_biome"] = "highlands"
		creatures[creature["id"]] = creature
	cavern["creatures"] = creatures
	cavern["fauna_initialized"] = true
	cavern["fauna_version"] = 1
	return cavern


static func _select_spawn(candidates: Array[Vector2i], occupied: Array[Vector2i], rng: RandomNumberGenerator) -> int:
	if candidates.is_empty():
		return -1
	var start_index := rng.randi_range(0, candidates.size() - 1)
	for offset in range(candidates.size()):
		var index := (start_index + offset) % candidates.size()
		var separated := true
		for other in occupied:
			if candidates[index].distance_to(other) < MIN_CREATURE_DISTANCE:
				separated = false
				break
		if separated:
			return index
	return -1
