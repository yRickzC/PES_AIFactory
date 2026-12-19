extends RefCounted

const MAX_SEED: int = 2147483647
const FLOOR: int = 0
const WATER: int = 1
const WALL: int = 2

static var _entrance_texture: Texture2D


func generate(world_seed: int, body_id: String, surface: Dictionary, world_size: int = 80) -> Dictionary:
	var size := clampi(world_size, 32, 128)
	var seed_value := _body_seed(world_seed, body_id, int(surface.get("seed", world_seed)))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var terrain: Dictionary = {}
	for y in range(size):
		for x in range(size):
			terrain[Vector2i(x, y)] = WALL
	var centers := _room_centers(size, rng)
	for center in centers:
		_carve_room(terrain, center, rng.randi_range(5, 7), size)
	for index in range(centers.size() - 1):
		_carve_corridor(terrain, centers[index], centers[index + 1], rng, size)
	var surface_entrance := _find_surface_entrance(surface, rng, size)
	var biome_map: Dictionary = {}
	for cell in terrain:
		biome_map[cell] = "highlands"
	return {
		"body_id": body_id, "seed": seed_value, "size": size,
		"terrain": terrain, "biomes": biome_map, "rooms": centers,
		"spawn": centers[0], "surface_entrance": surface_entrance,
		"resources": {},
	}


func _body_seed(world_seed: int, body_id: String, profile_seed: int) -> int:
	var value := posmod(world_seed * 31 + profile_seed, MAX_SEED)
	for index in range(body_id.length()):
		value = posmod(value * 31 + body_id.unicode_at(index), MAX_SEED)
	return maxi(1, value)


func _room_centers(size: int, rng: RandomNumberGenerator) -> Array[Vector2i]:
	var inset := maxi(10, size / 7)
	var spread := size - inset * 2
	var low := inset
	var high := inset + spread
	return [
		Vector2i(low + rng.randi_range(-3, 3), low + rng.randi_range(-3, 3)),
		Vector2i(high + rng.randi_range(-3, 3), low + rng.randi_range(-3, 3)),
		Vector2i(high + rng.randi_range(-3, 3), high + rng.randi_range(-3, 3)),
		Vector2i(low + rng.randi_range(-3, 3), high + rng.randi_range(-3, 3)),
	]


func _carve_room(terrain: Dictionary, center: Vector2i, radius: int, size: int) -> void:
	for y in range(center.y - radius - 1, center.y + radius + 2):
		for x in range(center.x - radius - 1, center.x + radius + 2):
			var cell := Vector2i(x, y)
			if cell.x < 2 or cell.y < 2 or cell.x >= size - 2 or cell.y >= size - 2:
				continue
			var offset := cell - center
			if float(offset.x * offset.x) + float(offset.y * offset.y) * 0.84 <= float(radius * radius):
				terrain[cell] = FLOOR


func _carve_corridor(terrain: Dictionary, start: Vector2i, finish: Vector2i, rng: RandomNumberGenerator, size: int) -> void:
	var cell := start
	var horizontal_first := rng.randf() < 0.5
	var directions: Array[Vector2i] = [Vector2i(signi(finish.x - start.x), 0), Vector2i(0, signi(finish.y - start.y))]
	if not horizontal_first:
		directions.reverse()
	for direction in directions:
		while cell.x != finish.x and direction.x != 0 or cell.y != finish.y and direction.y != 0:
			cell += direction
			_carve_corridor_cell(terrain, cell, size)
			if rng.randf() < 0.08:
				_carve_corridor_cell(terrain, cell + Vector2i(-direction.y, direction.x), size)
	_carve_corridor_cell(terrain, finish, size)


func _carve_corridor_cell(terrain: Dictionary, cell: Vector2i, size: int) -> void:
	for offset in [Vector2i.ZERO, Vector2i(1, 0)]:
		var candidate: Vector2i = cell + offset
		if candidate.x >= 2 and candidate.y >= 2 and candidate.x < size - 2 and candidate.y < size - 2:
			terrain[candidate] = FLOOR


func _find_surface_entrance(surface: Dictionary, rng: RandomNumberGenerator, size: int) -> Vector2i:
	var terrain: Dictionary = surface.get("terrain", {})
	var resources: Dictionary = surface.get("resources", {})
	var spawn: Vector2i = surface.get("spawn", Vector2i.ZERO)
	for _attempt in range(500):
		var cell := Vector2i(rng.randi_range(5, size - 6), rng.randi_range(5, size - 6))
		var distance := cell.distance_to(spawn)
		if distance < 13.0 or distance > 25.0 or int(terrain.get(cell, WATER)) != FLOOR or resources.has(cell):
			continue
		return cell
	return spawn + Vector2i(12, 0)


static func entrance_texture() -> Texture2D:
	if _entrance_texture != null:
		return _entrance_texture
	var image := Image.create(16, 16, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.0, 0.0, 0.0, 0.0))
	_rect(image, 2, 3, 12, 10, Color("302e36"))
	_rect(image, 3, 4, 10, 8, Color("8b7665"))
	_rect(image, 4, 5, 8, 6, Color("252a33"))
	_rect(image, 5, 6, 6, 1, Color("d2a46d"))
	_rect(image, 6, 8, 5, 1, Color("ba8658"))
	_rect(image, 7, 10, 4, 1, Color("d2a46d"))
	_rect(image, 4, 12, 8, 1, Color("e2c995"))
	_entrance_texture = ImageTexture.create_from_image(image)
	return _entrance_texture


static func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(y, y + height):
		for px in range(x, x + width):
			image.set_pixel(px, py, color)
