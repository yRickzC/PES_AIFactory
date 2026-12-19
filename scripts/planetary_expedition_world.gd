extends RefCounted

const DEFAULT_WORLD_SIZE: int = 80
const MAX_SEED: int = 2147483647
const BIOME_IDS: Dictionary = {
	"floresta": "forest",
	"deserto": "desert",
	"terras altas": "highlands",
	"vulcânico": "volcanic",
	"congelado": "frozen",
}


func generate(world_seed: int, body_id: String, body_class: String, report: Dictionary, world_size: int = DEFAULT_WORLD_SIZE) -> Dictionary:
	var size := clampi(world_size, 24, 128)
	var seed_value := _surface_seed(world_seed, body_id, report)
	var elevation_noise := FastNoiseLite.new()
	elevation_noise.seed = seed_value
	elevation_noise.frequency = 0.045
	elevation_noise.fractal_octaves = 3
	var region_noise := FastNoiseLite.new()
	region_noise.seed = posmod(seed_value + 887, MAX_SEED)
	region_noise.frequency = 0.028
	region_noise.fractal_octaves = 2
	var climate = preload("res://scripts/biome_climate.gd").new()
	climate.configure(posmod(seed_value + 1307, MAX_SEED))
	var rng := RandomNumberGenerator.new()
	rng.seed = posmod(seed_value + 4523, MAX_SEED)
	var terrain: Dictionary = {}
	var biomes: Dictionary = {}
	for y in range(size):
		for x in range(size):
			var cell := Vector2i(x, y)
			var height := elevation_noise.get_noise_2d(float(x), float(y))
			var tile := 0
			if x < 2 or y < 2 or x >= size - 2 or y >= size - 2:
				tile = 1
			elif height > 0.48:
				tile = 2
			var climate_sample: Dictionary = climate.sample(cell, height, size)
			var biome := _body_biome(body_class, float(climate_sample["temperature"]), float(climate_sample["moisture"]), region_noise.get_noise_2d(float(x), float(y)))
			terrain[cell] = tile
			biomes[cell] = biome
	var spawn := Vector2i(size / 2, size / 2)
	for offset_y in range(-2, 3):
		for offset_x in range(-2, 3):
			var safe_cell := spawn + Vector2i(offset_x, offset_y)
			terrain[safe_cell] = 0
			biomes[safe_cell] = _body_biome(body_class, 0.5, 0.5, 0.0)
	var resources := _generate_deposits(body_id, report, terrain, spawn, rng, size)
	return {"body_id": body_id, "body_class": body_class, "seed": seed_value, "size": size, "spawn": spawn, "terrain": terrain, "biomes": biomes, "resources": resources}


func _surface_seed(world_seed: int, body_id: String, report: Dictionary) -> int:
	var seed_value := int(report.get("profile_seed", world_seed))
	for index in range(body_id.length()):
		seed_value = posmod(seed_value * 31 + body_id.unicode_at(index), MAX_SEED)
	return maxi(1, seed_value)


func _body_biome(body_class: String, temperature: float, moisture: float, region: float) -> String:
	match body_class:
		"moon":
			return "volcanic" if region > 0.68 else "frozen" if temperature < 0.34 else "highlands"
		"arid":
			return "volcanic" if region > 0.64 and temperature > 0.65 else "highlands" if region > 0.35 else "desert"
		"ice":
			return "highlands" if region > 0.62 else "frozen"
		"rocky":
			return "highlands" if region > 0.4 else "desert" if moisture < 0.4 else "forest"
	return "frozen" if temperature < 0.27 else "desert" if moisture < 0.34 else "forest"


func _generate_deposits(body_id: String, report: Dictionary, terrain: Dictionary, spawn: Vector2i, rng: RandomNumberGenerator, size: int) -> Dictionary:
	var resources: Dictionary = {}
	var signatures: Array = report.get("element_signatures", [])
	var candidates: Array[Vector2i] = []
	for y in range(5, size - 5):
		for x in range(5, size - 5):
			var cell := Vector2i(x, y)
			if int(terrain.get(cell, 1)) == 1 or cell.distance_to(spawn) < 8.0:
				continue
			candidates.append(cell)
	for signature_variant in signatures:
		if not signature_variant is Dictionary or candidates.is_empty():
			continue
		var signature: Dictionary = signature_variant
		var kind := str(signature.get("item_id", ""))
		if kind.is_empty():
			continue
		var candidate_index := rng.randi_range(0, candidates.size() - 1)
		var cell: Vector2i = candidates.pop_at(candidate_index)
		var source := str(signature.get("source", "mineral"))
		var maximum := rng.randi_range(16, 24)
		if source == "volatile":
			maximum = rng.randi_range(9, 14)
		elif source == "radioactive":
			maximum = rng.randi_range(6, 10)
		elif source == "anomaly":
			maximum = rng.randi_range(3, 6)
		resources[cell] = {"kind": kind, "remaining": maximum, "maximum": maximum, "deposit_id": "%s:%d:%d:%s" % [body_id, cell.x, cell.y, kind]}
	return resources
