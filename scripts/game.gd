extends Node2D

const TILE_SIZE: float = 32.0
const WORLD_SIZE: int = 80
const DEFAULT_SEED: int = 73421
const TERRAIN_GRASS: int = 0
const TERRAIN_WATER: int = 1
const TERRAIN_ROCK: int = 2
const DIRECTIONS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const BUILDING_COSTS: Dictionary = {
	"drill": {"wood": 3, "stone": 4},
	"belt": {"wood": 1, "stone": 1},
	"smelter": {"wood": 2, "stone": 3},
}

@onready var player: Node2D = $Player
@onready var camera: Camera2D = $Player/Camera2D

var world_seed: int = DEFAULT_SEED
var spawn_cell: Vector2i = Vector2i(40, 40)
var cave_entrance: Vector2i = Vector2i(42, 40)
var current_layer: String = "surface"
var selected_building: String = ""
var direction_index: int = 0
var goal_complete: bool = false
var status_message: String = "Colha madeira e pedra; depois automatize o cobre."

var terrain: Dictionary = {}
var resources: Dictionary = {}
var buildings: Dictionary = {}
var terrain_noise: FastNoiseLite
var copper_noise: FastNoiseLite
var cave_noise: FastNoiseLite
var inventory: Dictionary = {"wood": 4, "stone": 4, "copper_ore": 0, "copper_plate": 0}
var hud_label: Label


func _ready() -> void:
	_generate_world()
	player.position = _cell_center(spawn_cell)
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	_create_hud()
	_refresh_hud()
	queue_redraw()


func _process(delta: float) -> void:
	_advance_factory(delta)
	_refresh_hud()
	queue_redraw()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_E:
				_mine_at_mouse()
			KEY_F:
				_toggle_cave_layer()
			KEY_R:
				direction_index = (direction_index + 1) % DIRECTIONS.size()
				status_message = "Orientação: %s." % _direction_name(direction_index)
			KEY_1:
				_select_building("drill")
			KEY_2:
				_select_building("belt")
			KEY_3:
				_select_building("smelter")
			KEY_ESCAPE:
				selected_building = ""
				status_message = "Construção cancelada."
			KEY_F6:
				_save_game()
			KEY_F7:
				_load_game()

	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if not selected_building.is_empty():
			_place_building(_world_to_cell(get_global_mouse_position()))


func _generate_world() -> void:
	terrain.clear()
	resources.clear()
	buildings.clear()

	terrain_noise = FastNoiseLite.new()
	terrain_noise.seed = world_seed
	terrain_noise.frequency = 0.055
	terrain_noise.fractal_octaves = 3

	copper_noise = FastNoiseLite.new()
	copper_noise.seed = world_seed + 41
	copper_noise.frequency = 0.13

	cave_noise = FastNoiseLite.new()
	cave_noise.seed = world_seed + 907
	cave_noise.frequency = 0.11
	cave_noise.fractal_octaves = 2

	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed
	for y in range(WORLD_SIZE):
		for x in range(WORLD_SIZE):
			var cell := Vector2i(x, y)
			var height := terrain_noise.get_noise_2d(float(x), float(y))
			var tile := TERRAIN_GRASS
			if x < 2 or y < 2 or x >= WORLD_SIZE - 2 or y >= WORLD_SIZE - 2 or height < -0.30:
				tile = TERRAIN_WATER
			elif height > 0.34:
				tile = TERRAIN_ROCK
			terrain[cell] = tile

			if tile == TERRAIN_GRASS and rng.randf() < 0.028:
				_set_resource(cell, "wood", rng.randi_range(3, 5))
			elif tile == TERRAIN_ROCK and rng.randf() < 0.052:
				_set_resource(cell, "stone", rng.randi_range(3, 6))

			var ore_signal := copper_noise.get_noise_2d(float(x), float(y))
			if tile != TERRAIN_WATER and ore_signal > 0.53 and rng.randf() < 0.15:
				_set_resource(cell, "copper_ore", rng.randi_range(14, 28))

	# A small guaranteed clearing and starter resources keep this seed playable.
	for dy in range(-3, 4):
		for dx in range(-3, 4):
			var safe_cell := spawn_cell + Vector2i(dx, dy)
			terrain[safe_cell] = TERRAIN_GRASS
			if abs(dx) <= 1 and abs(dy) <= 1:
				resources.erase(safe_cell)

	_set_resource(spawn_cell + Vector2i(-2, 2), "wood", 6)
	_set_resource(spawn_cell + Vector2i(-2, -2), "stone", 6)
	var starter_ore := spawn_cell + Vector2i(5, 0)
	for dx in range(3, 9):
		for dy in range(-3, 4):
			var starter_platform := spawn_cell + Vector2i(dx, dy)
			terrain[starter_platform] = TERRAIN_GRASS
			resources.erase(starter_platform)
	terrain[starter_ore] = TERRAIN_ROCK
	_set_resource(starter_ore, "copper_ore", 24)
	terrain[cave_entrance] = TERRAIN_GRASS
	resources.erase(cave_entrance)


func _set_resource(cell: Vector2i, kind: String, amount: int) -> void:
	resources[cell] = {
		"kind": kind,
		"remaining": amount,
		"deposit_id": "%s_%d_%d" % [kind, cell.x, cell.y],
	}


func is_walkable(world_position: Vector2) -> bool:
	var cell := _world_to_cell(world_position)
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		return false
	if current_layer == "surface":
		return int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_WATER
	return not _is_cave_wall(cell)


func _is_cave_wall(cell: Vector2i) -> bool:
	if cell.x < 1 or cell.y < 1 or cell.x >= WORLD_SIZE - 1 or cell.y >= WORLD_SIZE - 1:
		return true
	if abs(cell.x - spawn_cell.x) <= 4 and abs(cell.y - spawn_cell.y) <= 4:
		return false
	if cell.y == spawn_cell.y and cell.x >= spawn_cell.x - 2 and cell.x <= spawn_cell.x + 8:
		return false
	if resources.has(cell) and str(resources[cell].get("kind", "")) == "copper_ore":
		return false
	return cave_noise.get_noise_2d(float(cell.x), float(cell.y)) > 0.24


func _draw() -> void:
	if terrain.is_empty():
		return
	var viewport_size: Vector2 = get_viewport_rect().size / camera.zoom
	var half_view := viewport_size * 0.5
	var min_cell := _world_to_cell(player.global_position - half_view) - Vector2i(1, 1)
	var max_cell := _world_to_cell(player.global_position + half_view) + Vector2i(1, 1)
	min_cell.x = clampi(min_cell.x, 0, WORLD_SIZE - 1)
	min_cell.y = clampi(min_cell.y, 0, WORLD_SIZE - 1)
	max_cell.x = clampi(max_cell.x, 0, WORLD_SIZE - 1)
	max_cell.y = clampi(max_cell.y, 0, WORLD_SIZE - 1)

	for y in range(min_cell.y, max_cell.y + 1):
		for x in range(min_cell.x, max_cell.x + 1):
			var cell := Vector2i(x, y)
			var tile_rect := Rect2(Vector2(cell) * TILE_SIZE, Vector2(TILE_SIZE, TILE_SIZE))
			var tile_color := _tile_color(cell)
			draw_rect(tile_rect, tile_color)
			draw_rect(tile_rect, Color(0.03, 0.05, 0.06, 0.16), false, 1.0)

			if resources.has(cell) and (current_layer == "surface" or str(resources[cell].get("kind", "")) == "copper_ore"):
				_draw_resource(cell, tile_rect)
			if cell == cave_entrance:
				_draw_cave_entrance(tile_rect)
			if buildings.has(cell):
				_draw_building(cell, tile_rect, buildings[cell])

	_draw_player_goal()
	if not selected_building.is_empty():
		var hovered_cell := _world_to_cell(get_global_mouse_position())
		var preview := Rect2(Vector2(hovered_cell) * TILE_SIZE, Vector2(TILE_SIZE, TILE_SIZE))
		draw_rect(preview, Color(0.9, 0.95, 0.75, 0.25))


func _tile_color(cell: Vector2i) -> Color:
	if current_layer == "surface":
		match int(terrain.get(cell, TERRAIN_WATER)):
			TERRAIN_GRASS:
				return Color("527c52") if (cell.x + cell.y) % 2 == 0 else Color("4d754d")
			TERRAIN_ROCK:
				return Color("777e79") if (cell.x + cell.y) % 2 == 0 else Color("707873")
			_:
				return Color("315e79") if (cell.x + cell.y) % 2 == 0 else Color("2d5872")
	if _is_cave_wall(cell):
		return Color("252b32") if (cell.x + cell.y) % 2 == 0 else Color("20262d")
	return Color("504d4b") if (cell.x + cell.y) % 2 == 0 else Color("494745")


func _draw_resource(cell: Vector2i, tile_rect: Rect2) -> void:
	var entry: Dictionary = resources[cell]
	if int(entry.get("remaining", 0)) <= 0:
		return
	var center := tile_rect.position + tile_rect.size * 0.5
	match str(entry.get("kind", "")):
		"wood":
			draw_rect(Rect2(center + Vector2(-3, 4), Vector2(6, 11)), Color("805638"))
			draw_circle(center + Vector2(0, -2), 10.0, Color("4b9b57"))
			draw_circle(center + Vector2(-5, 0), 5.0, Color("68ad62"))
		"stone":
			draw_colored_polygon(PackedVector2Array([center + Vector2(-11, 7), center + Vector2(-8, -6), center + Vector2(0, -10), center + Vector2(10, -5), center + Vector2(11, 7)]), Color("b4b7b0"))
			draw_line(center + Vector2(-4, -3), center + Vector2(3, -5), Color("d4d5ce"), 2.0)
		"copper_ore":
			draw_circle(center, 10.0, Color("a96a43"))
			draw_circle(center + Vector2(-4, -2), 3.0, Color("e8a160"))
			draw_circle(center + Vector2(4, 4), 2.5, Color("dd8c52"))


func _draw_cave_entrance(tile_rect: Rect2) -> void:
	var center := tile_rect.position + tile_rect.size * 0.5
	draw_circle(center, 12.0, Color("252127"))
	draw_arc(center, 14.0, 0.0, TAU, 24, Color("d1bb7d"), 2.0)
	draw_circle(center + Vector2(0, -1), 6.0, Color("111418"))


func _draw_building(cell: Vector2i, tile_rect: Rect2, building: Dictionary) -> void:
	var center := tile_rect.position + tile_rect.size * 0.5
	var kind := str(building.get("kind", ""))
	var outer := Rect2(tile_rect.position + Vector2(3, 3), tile_rect.size - Vector2(6, 6))
	match kind:
		"drill":
			draw_rect(outer, Color("4d6673"))
			draw_circle(center, 7.0, Color("c5d1ce"))
			draw_line(center, center + Vector2(DIRECTIONS[int(building.get("direction", 0))]) * 12.0, Color("f3cc76"), 3.0)
		"belt":
			draw_rect(outer, Color("a17645"))
			var arrow := Vector2(DIRECTIONS[int(building.get("direction", 0))])
			draw_line(center - arrow * 8.0, center + arrow * 8.0, Color("f2d6a3"), 3.0)
			if not str(building.get("cargo", "")).is_empty():
				draw_circle(center, 4.0, Color("df8d54"))
		"smelter":
			draw_rect(outer, Color("65616a"))
			draw_circle(center, 8.0, Color("eb8552"))
			draw_circle(center, 4.0, Color("ffc77a"))


func _draw_player_goal() -> void:
	var world_rect := Rect2(Vector2.ZERO, Vector2(WORLD_SIZE, WORLD_SIZE) * TILE_SIZE)
	draw_rect(world_rect, Color("141a1d"), false, 4.0)


func _select_building(kind: String) -> void:
	selected_building = kind
	status_message = "%s selecionada; R gira e clique coloca." % _building_name(kind)


func _place_building(cell: Vector2i) -> void:
	if current_layer != "surface":
		status_message = "Máquinas de superfície ainda não podem ser colocadas na caverna."
		return
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para construir."
		return
	if buildings.has(cell):
		status_message = "Esse espaço já está ocupado."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER:
		status_message = "Não dá para construir na água."
		return

	var deposit: Dictionary = resources.get(cell, {})
	if selected_building == "drill":
		if deposit.is_empty() or str(deposit.get("kind", "")) != "copper_ore" or int(deposit.get("remaining", 0)) <= 0:
			status_message = "A mineradora precisa ficar sobre um depósito de cobre ativo."
			return
	elif not deposit.is_empty() and int(deposit.get("remaining", 0)) > 0:
		status_message = "Coloque a máquina em um espaço livre."
		return

	var cost: Dictionary = BUILDING_COSTS[selected_building]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			status_message = "Faltam materiais: %s." % _cost_text(cost)
			return
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) - int(cost[item])

	buildings[cell] = {
		"kind": selected_building,
		"direction": direction_index,
		"cargo": "",
		"ore_buffer": 0,
		"timer": 0.0,
	}
	status_message = "%s colocada. Conecte uma esteira na direção da seta." % _building_name(selected_building)
	queue_redraw()


func _mine_at_mouse() -> void:
	var cell := _world_to_cell(get_global_mouse_position())
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 3.5:
		status_message = "Aponte para um recurso próximo."
		return
	_mine_cell(cell)


func _mine_cell(cell: Vector2i) -> bool:
	if not resources.has(cell):
		status_message = "Não há recurso nesse ponto."
		return false
	var deposit: Dictionary = resources[cell]
	var remaining := int(deposit.get("remaining", 0))
	if remaining <= 0:
		status_message = "Esse depósito se esgotou."
		return false
	var kind := str(deposit.get("kind", ""))
	deposit["remaining"] = remaining - 1
	resources[cell] = deposit
	inventory[kind] = int(inventory.get(kind, 0)) + 1
	status_message = "+1 %s (%d restantes na jazida)." % [_item_name(kind), remaining - 1]
	queue_redraw()
	return true


func _toggle_cave_layer() -> void:
	if player.global_position.distance_to(_cell_center(cave_entrance)) > TILE_SIZE * 1.7:
		status_message = "A entrada da caverna está marcada pelo círculo dourado."
		return
	current_layer = "cave" if current_layer == "surface" else "surface"
	status_message = "Camada: %s. O cobre em pilar compartilha a jazida da superfície." % _layer_name()
	queue_redraw()


func _advance_factory(delta: float) -> void:
	var cells: Array = buildings.keys()
	for cell_variant in cells:
		var cell: Vector2i = cell_variant
		if not buildings.has(cell):
			continue
		var building: Dictionary = buildings[cell]
		var kind := str(building.get("kind", ""))
		if kind == "drill":
			building["timer"] = float(building.get("timer", 0.0)) + delta
			if float(building["timer"]) >= 1.7:
				var direction := DIRECTIONS[int(building.get("direction", 0))]
				var belt_cell := cell + direction
				var deposit: Dictionary = resources.get(cell, {})
				if buildings.has(belt_cell) and str(buildings[belt_cell].get("kind", "")) == "belt" and str(buildings[belt_cell].get("cargo", "")).is_empty() and int(deposit.get("remaining", 0)) > 0:
					deposit["remaining"] = int(deposit["remaining"]) - 1
					resources[cell] = deposit
					var belt: Dictionary = buildings[belt_cell]
					belt["cargo"] = "copper_ore"
					belt["timer"] = 0.0
					building["timer"] = 0.0
			buildings[cell] = building
		elif kind == "belt":
			var cargo := str(building.get("cargo", ""))
			if cargo.is_empty():
				continue
			building["timer"] = float(building.get("timer", 0.0)) + delta
			if float(building["timer"]) >= 0.65:
				var destination_cell := cell + DIRECTIONS[int(building.get("direction", 0))]
				if buildings.has(destination_cell):
					var destination: Dictionary = buildings[destination_cell]
					if str(destination.get("kind", "")) == "belt" and str(destination.get("cargo", "")).is_empty():
						destination["cargo"] = cargo
						destination["timer"] = 0.0
						buildings[destination_cell] = destination
						building["cargo"] = ""
						building["timer"] = 0.0
					elif str(destination.get("kind", "")) == "smelter" and cargo == "copper_ore":
						destination["ore_buffer"] = int(destination.get("ore_buffer", 0)) + 1
						buildings[destination_cell] = destination
						building["cargo"] = ""
						building["timer"] = 0.0
			buildings[cell] = building
		elif kind == "smelter" and int(building.get("ore_buffer", 0)) > 0:
			building["timer"] = float(building.get("timer", 0.0)) + delta
			if float(building["timer"]) >= 2.2:
				building["timer"] = 0.0
				building["ore_buffer"] = int(building["ore_buffer"]) - 1
				inventory["copper_plate"] = int(inventory.get("copper_plate", 0)) + 1
				if int(inventory["copper_plate"]) >= 3 and not goal_complete:
					goal_complete = true
					status_message = "Meta concluída: três placas de cobre. Próxima etapa: expandir a fábrica."
			buildings[cell] = building


func _save_game() -> void:
	var resource_rows: Array = []
	for cell_variant in resources.keys():
		var cell: Vector2i = cell_variant
		var resource: Dictionary = resources[cell]
		resource_rows.append({"x": cell.x, "y": cell.y, "kind": resource["kind"], "remaining": resource["remaining"], "deposit_id": resource["deposit_id"]})
	var building_rows: Array = []
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		building_rows.append({"x": cell.x, "y": cell.y, "kind": building["kind"], "direction": building["direction"], "cargo": building["cargo"], "ore_buffer": building["ore_buffer"], "timer": building["timer"]})
	var payload := {
		"seed": world_seed,
		"layer": current_layer,
		"player": [player.position.x, player.position.y],
		"inventory": inventory.duplicate(true),
		"resources": resource_rows,
		"buildings": building_rows,
	}
	var file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.WRITE)
	if file == null:
		status_message = "Não consegui abrir o arquivo de save."
		return
	file.store_string(JSON.stringify(payload))
	status_message = "Jogo salvo com seed %d." % world_seed


func _load_game() -> void:
	if not FileAccess.file_exists("user://pes_aifactory_save.json"):
		status_message = "Ainda não existe save. Use F6 para salvar."
		return
	var file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.READ)
	if file == null:
		status_message = "Não consegui ler o arquivo de save."
		return
	var payload: Variant = JSON.parse_string(file.get_as_text())
	if not payload is Dictionary:
		status_message = "O arquivo de save não é válido."
		return
	world_seed = int(payload.get("seed", DEFAULT_SEED))
	_generate_world()
	resources.clear()
	for row_variant in payload.get("resources", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var cell := Vector2i(int(row.get("x", 0)), int(row.get("y", 0)))
		resources[cell] = {"kind": str(row.get("kind", "")), "remaining": int(row.get("remaining", 0)), "deposit_id": str(row.get("deposit_id", ""))}
	buildings.clear()
	for row_variant in payload.get("buildings", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var cell := Vector2i(int(row.get("x", 0)), int(row.get("y", 0)))
		buildings[cell] = {"kind": str(row.get("kind", "")), "direction": int(row.get("direction", 0)), "cargo": str(row.get("cargo", "")), "ore_buffer": int(row.get("ore_buffer", 0)), "timer": float(row.get("timer", 0.0))}
	var loaded_inventory: Variant = payload.get("inventory", {})
	if loaded_inventory is Dictionary:
		inventory = loaded_inventory
	current_layer = "cave" if str(payload.get("layer", "surface")) == "cave" else "surface"
	var saved_position: Variant = payload.get("player", [player.position.x, player.position.y])
	if saved_position is Array and saved_position.size() >= 2:
		player.position = Vector2(float(saved_position[0]), float(saved_position[1]))
	goal_complete = int(inventory.get("copper_plate", 0)) >= 3
	status_message = "Save carregado. Seed %d restaurada." % world_seed
	queue_redraw()


func _create_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 5
	add_child(canvas)
	var panel := Panel.new()
	panel.position = Vector2(16.0, 16.0)
	panel.size = Vector2(610.0, 204.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.075, 0.085, 0.92)
	panel_style.border_color = Color("899b89")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", panel_style)
	canvas.add_child(panel)
	hud_label = Label.new()
	hud_label.position = Vector2(14.0, 10.0)
	hud_label.size = Vector2(580.0, 184.0)
	hud_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_label.add_theme_color_override("font_color", Color("f2f0df"))
	hud_label.add_theme_font_size_override("font_size", 15)
	panel.add_child(hud_label)


func _refresh_hud() -> void:
	if hud_label == null:
		return
	var selected_text := "nenhuma"
	if not selected_building.is_empty():
		selected_text = "%s (%s)" % [_building_name(selected_building), _cost_text(BUILDING_COSTS[selected_building])]
	var goal_text := "Produza 3 placas de cobre (%d/3)." % int(inventory.get("copper_plate", 0))
	if goal_complete:
		goal_text = "Objetivo completo: você produziu 3 placas de cobre!"
	hud_label.text = "PES_AIFactory | Primeiro planeta 0.1\nSeed %d · %s\nWASD andar · Mouse mirar · E colher · F caverna\n1 mineradora · 2 esteira · 3 fundidora · R girar · clique colocar\nF6 salvar · F7 carregar · Esc cancelar construção\nInventário: madeira %d · pedra %d · minério %d · placas %d\nConstrução: %s\n%s\n%s" % [world_seed, _layer_name(), int(inventory.get("wood", 0)), int(inventory.get("stone", 0)), int(inventory.get("copper_ore", 0)), int(inventory.get("copper_plate", 0)), selected_text, goal_text, status_message]


func _world_to_cell(world_position: Vector2) -> Vector2i:
	return Vector2i(floori(world_position.x / TILE_SIZE), floori(world_position.y / TILE_SIZE))


func _cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell) * TILE_SIZE + Vector2(TILE_SIZE * 0.5, TILE_SIZE * 0.5)


func _layer_name() -> String:
	return "Superfície" if current_layer == "surface" else "Caverna"


func _building_name(kind: String) -> String:
	match kind:
		"drill":
			return "Mineradora"
		"belt":
			return "Esteira"
		"smelter":
			return "Fundidora"
	return kind


func _item_name(kind: String) -> String:
	match kind:
		"wood":
			return "madeira"
		"stone":
			return "pedra"
		"copper_ore":
			return "minério de cobre"
		"copper_plate":
			return "placa de cobre"
	return kind


func _direction_name(index: int) -> String:
	match index:
		0:
			return "direita"
		1:
			return "baixo"
		2:
			return "esquerda"
		_:
			return "cima"


func _cost_text(cost: Dictionary) -> String:
	var parts: Array[String] = []
	for item in cost:
		parts.append("%d %s" % [int(cost[item]), _item_name(str(item))])
	return ", ".join(parts)
