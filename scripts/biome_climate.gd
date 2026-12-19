extends RefCounted

const FOREST := "forest"
const DESERT := "desert"
const HIGHLANDS := "highlands"
const VOLCANIC := "volcanic"
const FROZEN := "frozen"

var _temperature_noise := FastNoiseLite.new()
var _moisture_noise := FastNoiseLite.new()


func configure(world_seed: int) -> void:
	_temperature_noise.seed = world_seed + 1877
	_temperature_noise.frequency = 0.022
	_temperature_noise.fractal_octaves = 2
	_moisture_noise.seed = world_seed + 4211
	_moisture_noise.frequency = 0.034
	_moisture_noise.fractal_octaves = 3


func sample(cell: Vector2i, elevation: float, world_size: int) -> Dictionary:
	var latitude := absf((float(cell.y) + 0.5) / float(world_size) * 2.0 - 1.0)
	var temperature := clampf(
		0.62 + _temperature_noise.get_noise_2d(float(cell.x), float(cell.y)) * 0.31
		- latitude * 0.12 - maxf(0.0, elevation) * 0.16,
		0.0,
		1.0
	)
	var moisture := clampf(0.51 + _moisture_noise.get_noise_2d(float(cell.x), float(cell.y)) * 0.48, 0.0, 1.0)
	var biome := _classify(temperature, moisture, elevation)
	var transition := _transition(temperature, moisture, elevation)
	return {
		"temperature": temperature,
		"moisture": moisture,
		"biome": biome,
		"secondary_biome": str(transition.get("secondary_biome", "")),
		"blend_weight": float(transition.get("blend_weight", 0.0)),
	}


static func visual_blends(biomes: Dictionary, suggested: Dictionary, world_size: int, radius: int = 3) -> Dictionary:
	var result: Dictionary = suggested.duplicate(true)
	for cell_variant in biomes.keys():
		var cell: Vector2i = cell_variant
		var primary := str(biomes[cell])
		var nearest_distance := radius + 1
		var nearest_biome := ""
		for offset_y in range(-radius, radius + 1):
			for offset_x in range(-radius, radius + 1):
				var distance := absi(offset_x) + absi(offset_y)
				if distance == 0 or distance >= nearest_distance:
					continue
				var neighbor := cell + Vector2i(offset_x, offset_y)
				if neighbor.x < 0 or neighbor.y < 0 or neighbor.x >= world_size or neighbor.y >= world_size:
					continue
				var neighbor_biome := str(biomes.get(neighbor, primary))
				if neighbor_biome != primary:
					nearest_distance = distance
					nearest_biome = neighbor_biome
		if nearest_biome.is_empty():
			continue
		var edge_weight := 0.44 * float(radius + 1 - nearest_distance) / float(radius)
		var current: Dictionary = result.get(cell, {})
		if edge_weight > float(current.get("blend_weight", 0.0)):
			result[cell] = {"secondary_biome": nearest_biome, "blend_weight": edge_weight}
	return result


func _classify(temperature: float, moisture: float, elevation: float) -> String:
	if temperature < 0.27:
		return FROZEN
	if temperature > 0.82 and moisture < 0.36:
		return VOLCANIC
	if temperature > 0.54 and moisture < 0.32:
		return DESERT
	if elevation > 0.34:
		return HIGHLANDS
	return FOREST


func _transition(temperature: float, moisture: float, elevation: float) -> Dictionary:
	if absf(temperature - 0.27) < 0.13:
		var amount := 0.38 * (1.0 - absf(temperature - 0.27) / 0.13)
		return {"secondary_biome": FROZEN if temperature >= 0.27 else FOREST, "blend_weight": amount}
	if temperature > 0.48 and absf(moisture - 0.32) < 0.18:
		var amount := 0.34 * (1.0 - absf(moisture - 0.32) / 0.18)
		return {"secondary_biome": DESERT if moisture >= 0.32 else FOREST, "blend_weight": amount}
	if absf(elevation - 0.34) < 0.14:
		var amount := 0.3 * (1.0 - absf(elevation - 0.34) / 0.14)
		return {"secondary_biome": HIGHLANDS if elevation >= 0.34 else FOREST, "blend_weight": amount}
	if absf(temperature - 0.82) < 0.1 and moisture < 0.45:
		var amount := 0.28 * (1.0 - absf(temperature - 0.82) / 0.1)
		return {"secondary_biome": VOLCANIC if temperature >= 0.82 else DESERT, "blend_weight": amount}
	return {}
