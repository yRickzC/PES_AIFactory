extends RefCounted

const MAX_SEED: int = 2147483647
const SURVEY_SIGNATURE_LIMIT: int = 6
const BIOME_NAMES: Dictionary = {
	"forest": "floresta",
	"desert": "deserto",
	"highlands": "terras altas",
	"volcanic": "vulcânico",
	"frozen": "congelado",
}


func build(world_seed: int, body_id: String, body_kind: String, elements: Array) -> Dictionary:
	var body_class := _body_class(body_id)
	var rng := RandomNumberGenerator.new()
	rng.seed = _stable_seed(world_seed, body_id, 101)
	var has_surface := body_class != "belt"
	var report := {
		"body_id": body_id,
		"body_kind": body_kind,
		"body_class": body_class,
		"has_surface": has_surface,
		"atmosphere": _atmosphere(body_class),
		"habitability": _habitability(body_class),
		"average_temperature_c": _average_temperature(body_class, rng) if has_surface else 0,
		"biomes": _sample_biomes(body_class, rng) if has_surface else [],
		"element_signatures": _sample_elements(body_class, elements, rng),
		"profile_seed": _stable_seed(world_seed, body_id, 101),
	}
	return report


func _body_class(body_id: String) -> String:
	if body_id.ends_with("_moon_orbit"):
		return "moon"
	if body_id.ends_with("_dry_orbit"):
		return "arid"
	if body_id.ends_with("_ice_orbit"):
		return "ice"
	if body_id.ends_with("_temperate_orbit"):
		return "temperate"
	if body_id.ends_with("_belt_orbit"):
		return "belt"
	match body_id:
		"home_orbit": return "home"
		"moon_orbit": return "moon"
		"dry_orbit": return "arid"
		"temperate_orbit": return "temperate"
		"ice_orbit": return "ice"
		"belt_orbit": return "belt"
	return "rocky"


func _stable_seed(world_seed: int, body_id: String, salt: int) -> int:
	var result := posmod(world_seed + salt, MAX_SEED)
	for index in range(body_id.length()):
		result = posmod(result * 31 + body_id.unicode_at(index), MAX_SEED)
	return maxi(1, result)


func _atmosphere(body_class: String) -> String:
	match body_class:
		"home": return "respirável"
		"temperate": return "respirável"
		"moon": return "rarefeita"
		"arid": return "seca e rarefeita"
		"ice": return "fina e congelada"
		"belt": return "vácuo"
	return "desconhecida"


func _habitability(body_class: String) -> String:
	match body_class:
		"home": return "habitável sem traje"
		"temperate": return "habitável sem traje especial"
		"moon": return "baixa; traje recomendado"
		"arid": return "baixa; traje obrigatório"
		"ice": return "hostil; aquecimento necessário"
		"belt": return "sem superfície para pouso"
	return "desconhecida; traje recomendado"


func _average_temperature(body_class: String, rng: RandomNumberGenerator) -> int:
	var baseline := 16
	var spread := 11
	match body_class:
		"moon":
			baseline = -22
			spread = 24
		"arid":
			baseline = 61
			spread = 17
		"ice":
			baseline = -88
			spread = 12
		"temperate":
			baseline = 18
			spread = 9
		"rocky":
			baseline = -5
			spread = 32
	return baseline + rng.randi_range(-spread, spread)


func _sample_biomes(body_class: String, rng: RandomNumberGenerator) -> Array[String]:
	var weights := _biome_weights(body_class)
	var counts: Dictionary = {}
	for _sample_index in range(12):
		var biome := _weighted_choice(weights, rng)
		counts[biome] = int(counts.get(biome, 0)) + 1
	var biome_ids: Array = counts.keys()
	biome_ids.sort_custom(func(a: Variant, b: Variant) -> bool:
		var count_a := int(counts[a])
		var count_b := int(counts[b])
		return count_a > count_b if count_a != count_b else str(a) < str(b)
	)
	var result: Array[String] = []
	for index in range(mini(3, biome_ids.size())):
		result.append(str(BIOME_NAMES.get(str(biome_ids[index]), biome_ids[index])))
	return result


func _biome_weights(body_class: String) -> Array[Dictionary]:
	match body_class:
		"moon": return [{"id": "highlands", "weight": 5.0}, {"id": "frozen", "weight": 3.0}, {"id": "desert", "weight": 2.0}, {"id": "volcanic", "weight": 1.0}]
		"arid": return [{"id": "desert", "weight": 6.0}, {"id": "highlands", "weight": 3.0}, {"id": "volcanic", "weight": 2.0}, {"id": "forest", "weight": 0.4}]
		"ice": return [{"id": "frozen", "weight": 7.0}, {"id": "highlands", "weight": 3.0}, {"id": "forest", "weight": 0.7}, {"id": "desert", "weight": 0.3}]
		"temperate": return [{"id": "forest", "weight": 6.0}, {"id": "highlands", "weight": 3.0}, {"id": "desert", "weight": 1.5}, {"id": "volcanic", "weight": 0.3}]
		"rocky": return [{"id": "highlands", "weight": 3.0}, {"id": "forest", "weight": 2.0}, {"id": "desert", "weight": 2.0}, {"id": "frozen", "weight": 1.0}]
	return [{"id": "forest", "weight": 4.0}, {"id": "desert", "weight": 2.0}, {"id": "highlands", "weight": 2.0}, {"id": "frozen", "weight": 1.0}, {"id": "volcanic", "weight": 1.0}]


func _sample_elements(body_class: String, elements: Array, rng: RandomNumberGenerator) -> Array[Dictionary]:
	var pool: Array[Dictionary] = []
	for element_variant in elements:
		if not element_variant is Dictionary:
			continue
		var element: Dictionary = element_variant
		if str(element.get("item_id", "")).is_empty() or str(element.get("symbol", "")).is_empty():
			continue
		pool.append(element)
	var result: Array[Dictionary] = []
	while not pool.is_empty() and result.size() < SURVEY_SIGNATURE_LIMIT:
		var weights := PackedFloat32Array()
		for element in pool:
			weights.append(_element_weight(body_class, element))
		var selected := _weighted_index(weights, rng)
		var item: Dictionary = pool.pop_at(selected)
		result.append({"item_id": str(item["item_id"]), "symbol": str(item["symbol"]), "name": str(item.get("name", item["symbol"])), "source": str(item.get("source", "mineral")), "z": int(item.get("z", 1))})
	return result


func _element_weight(body_class: String, element: Dictionary) -> float:
	var source := str(element.get("source", "mineral"))
	var weight := 1.0
	match body_class:
		"ice":
			weight = 2.6 if source == "volatile" else 0.9 if source == "mineral" else 0.65
		"belt":
			weight = 2.0 if source == "mineral" else 1.45 if source in ["radioactive", "anomaly"] else 0.55
		"arid":
			weight = 2.0 if source == "mineral" else 1.25 if source == "radioactive" else 0.8
		"moon":
			weight = 1.8 if source == "mineral" else 1.0 if source == "radioactive" else 0.75
		"temperate":
			weight = 1.7 if source == "mineral" else 1.0 if source == "volatile" else 0.65
		_:
			weight = 1.5 if source == "mineral" else 1.0 if source == "volatile" else 0.7
	return weight * (0.35 + 3.65 / sqrt(float(maxi(1, int(element.get("z", 1))))))


func _weighted_choice(entries: Array[Dictionary], rng: RandomNumberGenerator) -> String:
	var weights := PackedFloat32Array()
	for entry in entries:
		weights.append(float(entry["weight"]))
	return str(entries[_weighted_index(weights, rng)]["id"])


func _weighted_index(weights: PackedFloat32Array, rng: RandomNumberGenerator) -> int:
	var total := 0.0
	for weight in weights:
		total += maxf(0.0, weight)
	if total <= 0.0:
		return 0
	var roll := rng.randf() * total
	for index in range(weights.size()):
		roll -= maxf(0.0, weights[index])
		if roll < 0.0:
			return index
	return maxi(0, weights.size() - 1)
