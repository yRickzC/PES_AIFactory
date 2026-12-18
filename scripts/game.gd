extends Node2D

const TILE_SIZE: float = 32.0
const WORLD_SIZE: int = 80
const DEFAULT_SEED: int = 73421
const PLAYER_MAX_HP: int = 6
const BOSS_MAX_HP: int = 8
const TERRAIN_GRASS: int = 0
const TERRAIN_WATER: int = 1
const TERRAIN_ROCK: int = 2
const ORE_KINDS: Array[String] = ["copper_ore", "carbon_ore", "iron_ore"]
const ORE_TO_PLATE: Dictionary = {
	"copper_ore": "copper_plate",
	"carbon_ore": "copper_plate",
	"iron_ore": "iron_plate",
}
const DIRECTIONS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const BUILDING_COSTS: Dictionary = {
	"drill": {"wood": 3, "stone": 4},
	"advanced_drill": {"circuit": 1, "iron_plate": 2, "stone": 4},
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
var carbon_noise: FastNoiseLite
var iron_noise: FastNoiseLite
var cave_noise: FastNoiseLite
var inventory: Dictionary = {
	"wood": 4, "stone": 4,
	"copper_ore": 0, "carbon_ore": 0, "iron_ore": 0,
	"copper_plate": 0, "iron_plate": 0, "copper_wire": 0, "circuit": 0,
}
var hud_label: Label
var hud_panel: Panel
var cave_carved_cells: Dictionary = {}
var dungeon_floor_cells: Dictionary = {}
var dungeon_wall_cells: Dictionary = {}
var dungeon_center: Vector2i = Vector2i.ZERO
var dungeon_gate_cell: Vector2i = Vector2i.ZERO
var dungeon_reward_cell: Vector2i = Vector2i.ZERO
var dungeon_layout_id: int = 0
var dungeon_id: String = ""
var boss_position: Vector2 = Vector2.ZERO
var boss_target: Vector2 = Vector2.ZERO
var boss_hp: int = BOSS_MAX_HP
var boss_defeated: bool = false
var boss_state: String = "idle"
var boss_state_timer: float = 0.0
var boss_pattern_index: int = 0
var boss_attack_kind: String = "charge"
var boss_telegraph_duration: float = 0.82
var successful_player_dodges: int = 0
var player_hp: int = PLAYER_MAX_HP
var player_hurt_timer: float = 0.0
var attack_cooldown: float = 0.0
var weapon_skill_cooldown: float = 0.0
var weapon_skill_level: int = 1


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
	_advance_combat(delta)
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
			KEY_4:
				_select_building("advanced_drill")
			KEY_Q:
					_craft_copper_wire()
			KEY_C:
					_craft_circuit()
			KEY_SPACE:
				if current_layer == "cave":
					_player_attack()
			KEY_X:
				if current_layer == "cave":
					_use_weapon_skill()
			KEY_SHIFT:
				if current_layer == "cave":
					if player.try_dodge():
						status_message = "Esquiva pronta."
					else:
						status_message = "Esquiva recarregando."
			KEY_ESCAPE:
				selected_building = ""
				status_message = "Construção cancelada."
			KEY_F6:
				_save_game()
			KEY_F7:
				_load_game()

	if event is InputEventMouseButton and event.pressed:
		var target_cell := _world_to_cell(get_global_mouse_position())
		if event.button_index == MOUSE_BUTTON_LEFT:
			if current_layer == "cave":
				_player_attack()
			elif current_layer == "surface" and not selected_building.is_empty():
				_place_building(target_cell)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_remove_building(target_cell)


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
	carbon_noise = FastNoiseLite.new()
	carbon_noise.seed = world_seed + 113
	carbon_noise.frequency = 0.12
	iron_noise = FastNoiseLite.new()
	iron_noise.seed = world_seed + 239
	iron_noise.frequency = 0.10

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

			if tile != TERRAIN_WATER and not resources.has(cell):
				var copper_signal := copper_noise.get_noise_2d(float(x), float(y))
				var carbon_signal := carbon_noise.get_noise_2d(float(x), float(y))
				var iron_signal := iron_noise.get_noise_2d(float(x), float(y))
				if copper_signal > 0.53 and rng.randf() < 0.12:
					_set_resource(cell, "copper_ore", rng.randi_range(14, 28))
				elif carbon_signal > 0.55 and rng.randf() < 0.13:
					_set_resource(cell, "carbon_ore", rng.randi_range(14, 28))
				elif iron_signal > 0.57 and rng.randf() < 0.13:
					_set_resource(cell, "iron_ore", rng.randi_range(14, 28))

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
		for dy in range(-6, 7):
			var starter_platform := spawn_cell + Vector2i(dx, dy)
			terrain[starter_platform] = TERRAIN_GRASS
			resources.erase(starter_platform)
	terrain[starter_ore] = TERRAIN_ROCK
	_set_resource(starter_ore, "copper_ore", 24)
	var starter_carbon := spawn_cell + Vector2i(5, -4)
	var starter_iron := spawn_cell + Vector2i(5, 4)
	terrain[starter_carbon] = TERRAIN_ROCK
	terrain[starter_iron] = TERRAIN_ROCK
	_set_resource(starter_carbon, "carbon_ore", 24)
	_set_resource(starter_iron, "iron_ore", 24)
	terrain[cave_entrance] = TERRAIN_GRASS
	resources.erase(cave_entrance)
	_generate_dungeon()


func _set_resource(cell: Vector2i, kind: String, amount: int) -> void:
	resources[cell] = {
		"kind": kind,
		"remaining": amount,
		"deposit_id": "%s_%d_%d" % [kind, cell.x, cell.y],
	}


func _generate_dungeon() -> void:
	cave_carved_cells.clear()
	dungeon_floor_cells.clear()
	dungeon_wall_cells.clear()
	dungeon_layout_id = posmod(world_seed, 3)
	dungeon_id = "vein_guardian_%d" % world_seed
	var horizontal_offset := posmod(floori(float(world_seed) / 9.0), 9) - 4
	var vertical_offset := posmod(world_seed, 9) - 4
	dungeon_center = spawn_cell + Vector2i(20 + horizontal_offset, vertical_offset)
	var half_width := 5
	var half_height := 4
	match dungeon_layout_id:
		1:
			half_width = 6
			half_height = 3
		2:
			half_width = 5
			half_height = 5

	for y_offset in range(-half_height - 1, half_height + 2):
		for x_offset in range(-half_width - 1, half_width + 2):
			var cell := dungeon_center + Vector2i(x_offset, y_offset)
			var inside_room: bool = abs(x_offset) <= half_width and abs(y_offset) <= half_height
			if inside_room:
				var is_pillar: bool = dungeon_layout_id == 2 and ((abs(x_offset) == 3 and y_offset == 0) or (x_offset == 0 and abs(y_offset) == 2))
				var is_clipped_corner: bool = dungeon_layout_id == 1 and abs(x_offset) == half_width and abs(y_offset) == half_height
				if is_pillar or is_clipped_corner:
					dungeon_wall_cells[cell] = true
				else:
					dungeon_floor_cells[cell] = true
			elif abs(x_offset) == half_width + 1 or abs(y_offset) == half_height + 1:
				dungeon_wall_cells[cell] = true

	var west_door := dungeon_center + Vector2i(-half_width - 1, 0)
	dungeon_wall_cells.erase(west_door)
	dungeon_floor_cells[west_door] = true
	dungeon_gate_cell = dungeon_center + Vector2i(half_width + 1, 0)
	dungeon_wall_cells[dungeon_gate_cell] = true
	dungeon_reward_cell = dungeon_center + Vector2i(half_width + 3, 0)
	for x in range(dungeon_gate_cell.x + 1, dungeon_reward_cell.x + 1):
		var exit_floor := Vector2i(x, dungeon_center.y)
		dungeon_wall_cells.erase(exit_floor)
		dungeon_floor_cells[exit_floor] = true
		for wall_y in [-1, 1]:
			var exit_wall := Vector2i(x, dungeon_center.y + wall_y)
			dungeon_floor_cells.erase(exit_wall)
			dungeon_wall_cells[exit_wall] = true
	for wall_y in [-1, 1]:
		dungeon_wall_cells[dungeon_gate_cell + Vector2i(0, wall_y)] = true

	var corridor_y := cave_entrance.y
	for x in range(cave_entrance.x, west_door.x + 1):
		var horizontal_cell := Vector2i(x, corridor_y)
		dungeon_wall_cells.erase(horizontal_cell)
		cave_carved_cells[horizontal_cell] = true
	for y in range(mini(corridor_y, west_door.y), maxi(corridor_y, west_door.y) + 1):
		var vertical_cell := Vector2i(west_door.x, y)
		dungeon_wall_cells.erase(vertical_cell)
		cave_carved_cells[vertical_cell] = true

	boss_position = _cell_center(dungeon_center)
	boss_target = boss_position
	boss_hp = BOSS_MAX_HP
	boss_defeated = false
	boss_state = "idle"
	boss_state_timer = 0.0
	boss_pattern_index = 0
	boss_attack_kind = "charge"
	boss_telegraph_duration = 0.82
	successful_player_dodges = 0
	player_hp = PLAYER_MAX_HP
	player_hurt_timer = 0.0
	attack_cooldown = 0.0
	weapon_skill_cooldown = 0.0
	weapon_skill_level = 1


func is_walkable(world_position: Vector2) -> bool:
	var cell := _world_to_cell(world_position)
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		return false
	if current_layer == "surface":
		return int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_WATER
	if _is_cave_wall(cell):
		return false
	if not boss_defeated and world_position.distance_to(boss_position) < TILE_SIZE * 0.55:
		return false
	return true


func _is_cave_wall(cell: Vector2i) -> bool:
	if cell.x < 1 or cell.y < 1 or cell.x >= WORLD_SIZE - 1 or cell.y >= WORLD_SIZE - 1:
		return true
	if cell == dungeon_gate_cell:
		return not boss_defeated
	if dungeon_wall_cells.has(cell):
		return true
	if dungeon_floor_cells.has(cell) or cave_carved_cells.has(cell):
		return false
	if abs(cell.x - spawn_cell.x) <= 4 and abs(cell.y - spawn_cell.y) <= 4:
		return false
	if cell.y == spawn_cell.y and cell.x >= spawn_cell.x - 2 and cell.x <= spawn_cell.x + 8:
		return false
	if resources.has(cell) and ORE_KINDS.has(str(resources[cell].get("kind", ""))):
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

			var can_draw_resource := resources.has(cell) and (current_layer == "surface" or ORE_KINDS.has(str(resources[cell].get("kind", ""))))
			if current_layer == "cave" and _is_cave_wall(cell):
				can_draw_resource = false
			if can_draw_resource:
				_draw_resource(cell, tile_rect)
			if cell == cave_entrance:
				_draw_cave_entrance(tile_rect)
				if current_layer == "cave" and (cell == dungeon_gate_cell or cell == dungeon_reward_cell):
					_draw_dungeon_marker(cell, tile_rect)
			if buildings.has(cell):
				_draw_building(cell, tile_rect, buildings[cell])

	if current_layer == "cave":
		_draw_boss()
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
	if cell == dungeon_gate_cell:
		return Color("343b3c") if boss_defeated else Color("704b3d")
	if dungeon_wall_cells.has(cell):
		return Color("34343a") if (cell.x + cell.y) % 2 == 0 else Color("302f35")
	if dungeon_floor_cells.has(cell):
		return Color("665b50") if (cell.x + cell.y) % 2 == 0 else Color("5d544b")
	if cave_carved_cells.has(cell):
		return Color("55504b") if (cell.x + cell.y) % 2 == 0 else Color("4f4a46")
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
		"carbon_ore":
			draw_colored_polygon(PackedVector2Array([center + Vector2(-10, 7), center + Vector2(-7, -7), center + Vector2(1, -10), center + Vector2(10, -4), center + Vector2(8, 8)]), Color("38434b"))
			draw_circle(center + Vector2(-3, -2), 2.5, Color("9cb9bf"))
		"iron_ore":
			draw_colored_polygon(PackedVector2Array([center + Vector2(-10, 6), center + Vector2(-7, -7), center + Vector2(2, -9), center + Vector2(10, -3), center + Vector2(9, 8)]), Color("9aa5a2"))
			draw_circle(center + Vector2(3, -2), 2.5, Color("d8ded3"))


func _draw_cave_entrance(tile_rect: Rect2) -> void:
	var center := tile_rect.position + tile_rect.size * 0.5
	draw_circle(center, 12.0, Color("252127"))
	draw_arc(center, 14.0, 0.0, TAU, 24, Color("d1bb7d"), 2.0)
	draw_circle(center + Vector2(0, -1), 6.0, Color("111418"))


func _draw_dungeon_marker(cell: Vector2i, tile_rect: Rect2) -> void:
	var center := tile_rect.position + tile_rect.size * 0.5
	if cell == dungeon_gate_cell:
		if boss_defeated:
			draw_arc(center, 11.0, PI, TAU, 16, Color("91d5b2"), 3.0)
		else:
			draw_rect(Rect2(center + Vector2(-8, -12), Vector2(4, 24)), Color("b8815d"))
			draw_rect(Rect2(center + Vector2(4, -12), Vector2(4, 24)), Color("b8815d"))
			draw_line(center + Vector2(-8, 0), center + Vector2(8, 0), Color("e0bd84"), 2.0)
	elif boss_defeated:
		draw_circle(center, 9.0, Color("4d927c"))
		draw_circle(center, 4.0, Color("a5edc6"))


func _draw_boss() -> void:
	if boss_defeated:
		return
	var boss_color := Color("8e5650")
	if boss_state == "telegraph":
		boss_color = Color("db8354")
	elif boss_state == "recover":
		boss_color = Color("a99778")
	if boss_state == "telegraph":
		if boss_attack_kind == "charge":
			draw_line(boss_position, boss_target, Color(0.92, 0.31, 0.24, 0.55), 7.0)
		else:
			draw_arc(boss_position, 74.0, 0.0, TAU, 32, Color(0.96, 0.47, 0.23, 0.8), 3.0)
	elif boss_state == "slam":
		draw_circle(boss_position, 74.0, Color(0.95, 0.36, 0.2, 0.24))
	draw_colored_polygon(PackedVector2Array([
		boss_position + Vector2(-15, -5), boss_position + Vector2(-11, -18), boss_position + Vector2(-3, -9),
		boss_position + Vector2(4, -19), boss_position + Vector2(13, -8), boss_position + Vector2(16, 6),
		boss_position + Vector2(7, 16), boss_position + Vector2(-9, 14), boss_position + Vector2(-17, 5),
	]), boss_color)
	draw_circle(boss_position + Vector2(-5, -2), 2.5, Color("f7d685"))
	draw_circle(boss_position + Vector2(5, -2), 2.5, Color("f7d685"))
	var bar_rect := Rect2(boss_position + Vector2(-19, -28), Vector2(38, 5))
	draw_rect(bar_rect, Color("211f24"))
	draw_rect(Rect2(bar_rect.position, Vector2(bar_rect.size.x * float(boss_hp) / float(BOSS_MAX_HP), bar_rect.size.y)), Color("d65f54"))


func _draw_building(cell: Vector2i, tile_rect: Rect2, building: Dictionary) -> void:
	var center := tile_rect.position + tile_rect.size * 0.5
	var kind := str(building.get("kind", ""))
	var outer := Rect2(tile_rect.position + Vector2(3, 3), tile_rect.size - Vector2(6, 6))
	if kind == "drill" or kind == "advanced_drill":
		var drill_color := Color("4d6673") if kind == "drill" else Color("8a7251")
		draw_rect(outer, drill_color)
		draw_circle(center, 7.0, Color("c5d1ce"))
		draw_line(center, center + Vector2(DIRECTIONS[int(building.get("direction", 0))]) * 12.0, Color("f3cc76"), 3.0)
		if kind == "advanced_drill":
			draw_circle(center, 3.0, Color("f3d877"))
		return
	match kind:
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
	if selected_building == "drill" or selected_building == "advanced_drill":
		if deposit.is_empty() or not ORE_KINDS.has(str(deposit.get("kind", ""))) or int(deposit.get("remaining", 0)) <= 0:
			status_message = "A mineradora precisa ficar sobre um depósito de minério ativo."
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
		"ore_buffer": {},
		"timer": 0.0,
	}
	if selected_building == "advanced_drill":
		goal_complete = true
		status_message = "Mineradora avançada instalada: o circuito agora tem uma função."
	else:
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
	if current_layer == "cave" and _is_cave_wall(cell):
		status_message = "A parede selada da dungeon não pode ser minerada."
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
	status_message = "Camada: %s. Jazidas mantêm a mesma posição; a sala do guardião fica além do túnel." % _layer_name()
	queue_redraw()


func _advance_combat(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	weapon_skill_cooldown = maxf(0.0, weapon_skill_cooldown - delta)
	player_hurt_timer = maxf(0.0, player_hurt_timer - delta)
	if current_layer == "cave" and not boss_defeated:
		_advance_boss(delta)


func _advance_boss(delta: float) -> void:
	if boss_defeated:
		return
	var distance_to_player := player.global_position.distance_to(boss_position)
	if boss_state == "idle":
		if distance_to_player <= TILE_SIZE * 8.0:
			boss_pattern_index += 1
			boss_attack_kind = "charge" if boss_pattern_index % 2 == 1 else "slam"
			boss_target = player.global_position
			boss_state = "telegraph"
			boss_state_timer = 0.0
			var second_phase := boss_hp <= BOSS_MAX_HP / 2
			if successful_player_dodges >= 2:
				boss_telegraph_duration = 0.58 if not second_phase else 0.42
				successful_player_dodges = 0
				status_message = "O Guardião antecipou suas esquivas: o próximo aviso será mais curto."
			else:
				boss_telegraph_duration = 0.82 if not second_phase else 0.55
				status_message = "O Guardião prepara uma %s." % ("investida" if boss_attack_kind == "charge" else "onda de impacto")
		return

	boss_state_timer += delta
	if boss_state == "telegraph":
		if boss_state_timer >= boss_telegraph_duration:
			boss_state = "charge" if boss_attack_kind == "charge" else "slam"
			boss_state_timer = 0.0
	elif boss_state == "charge":
		var direction := (boss_target - boss_position).normalized()
		var charge_speed := 255.0 if boss_hp > BOSS_MAX_HP / 2 else 315.0
		var charge_distance := charge_speed * delta
		var charge_steps := maxi(1, ceili(charge_distance / (TILE_SIZE * 0.25)))
		for _step in range(charge_steps):
			var next_boss_position := boss_position + direction * (charge_distance / float(charge_steps))
			if _is_cave_wall(_world_to_cell(next_boss_position)):
				boss_state = "recover"
				boss_state_timer = 0.0
				return
			boss_position = next_boss_position
			if player.global_position.distance_to(boss_position) <= TILE_SIZE * 0.85:
				if player.is_dodging():
					successful_player_dodges += 1
					status_message = "Esquiva perfeita: a investida passou."
				else:
					_damage_player(2)
				boss_state = "recover"
				boss_state_timer = 0.0
				return
		if boss_state_timer >= 0.55 or boss_position.distance_to(boss_target) <= 7.0:
			boss_state = "recover"
			boss_state_timer = 0.0
	elif boss_state == "slam":
		if boss_state_timer >= 0.18:
			if player.global_position.distance_to(boss_position) <= 74.0:
				if player.is_dodging():
					successful_player_dodges += 1
					status_message = "Esquiva perfeita: a onda de impacto passou."
				else:
					_damage_player(1)
			boss_state = "recover"
			boss_state_timer = 0.0
	elif boss_state == "recover" and boss_state_timer >= (0.95 if boss_hp > BOSS_MAX_HP / 2 else 0.62):
		boss_state = "idle"
		boss_state_timer = 0.0


func _player_attack() -> void:
	if boss_defeated:
		status_message = "A sala do guardião está livre; siga pela saída aberta."
		return
	if attack_cooldown > 0.0:
		status_message = "A lâmina ainda está se recuperando."
		return
	attack_cooldown = 0.42
	if not _can_hit_boss(52.0):
		status_message = "O golpe não alcançou o guardião; aproxime-se e mire nele."
		return
	_damage_boss(1)
	if not boss_defeated:
		status_message = "Golpe acertou o Guardião de Veio (%d/%d)." % [boss_hp, BOSS_MAX_HP]


func _use_weapon_skill() -> void:
	if weapon_skill_cooldown > 0.0:
		status_message = "Habilidade da lâmina recarregando: %.1f s." % weapon_skill_cooldown
		return
	weapon_skill_cooldown = 2.8 if weapon_skill_level == 1 else 2.3
	var reach := 76.0 if weapon_skill_level == 1 else 104.0
	if not _can_hit_boss(reach):
		status_message = "A habilidade errou; o guardião está fora do arco."
		return
	var damage := 2 if weapon_skill_level == 1 else 3
	_damage_boss(damage)
	if not boss_defeated:
		status_message = "Arco de lâmina acertou (%d/%d)." % [boss_hp, BOSS_MAX_HP]


func _can_hit_boss(reach: float) -> bool:
	if boss_defeated:
		return false
	var to_boss := boss_position - player.global_position
	var distance := to_boss.length()
	if distance > reach:
		return false
	var direction := to_boss / distance if distance > 0.0 else Vector2.ZERO
	var step_count := maxi(1, ceili(distance / (TILE_SIZE * 0.25)))
	for step_index in range(1, step_count):
		var sample_position := player.global_position + direction * (distance * float(step_index) / float(step_count))
		if _is_cave_wall(_world_to_cell(sample_position)):
			return false
	return player.look_direction.normalized().dot(to_boss.normalized()) >= 0.45


func _damage_boss(amount: int) -> void:
	if boss_defeated:
		return
	boss_hp = maxi(0, boss_hp - amount)
	if boss_hp == 0:
		boss_defeated = true
		boss_state = "defeated"
		boss_state_timer = 0.0
		weapon_skill_level = 2
		weapon_skill_cooldown = 0.0
		status_message = "Guardião vencido: o Núcleo de Veio melhorou sua habilidade e abriu a saída."
	queue_redraw()


func _damage_player(amount: int) -> void:
	if player.is_dodging() or player_hurt_timer > 0.0:
		return
	successful_player_dodges = 0
	player_hp = maxi(0, player_hp - amount)
	player_hurt_timer = 0.7
	if player_hp <= 0:
		player_hp = PLAYER_MAX_HP
		player.position = _cell_center(cave_entrance)
		player_hurt_timer = 0.0
		status_message = "Você caiu; voltou à entrada. A fábrica, inventário e dano no guardião foram preservados."
	else:
		status_message = "Você recebeu dano; vida: %d/%d." % [player_hp, PLAYER_MAX_HP]


func _craft_copper_wire() -> void:
	if int(inventory.get("copper_plate", 0)) < 1:
		status_message = "Falta uma placa condutora para fabricar fio de cobre."
		return
	inventory["copper_plate"] = int(inventory["copper_plate"]) - 1
	inventory["copper_wire"] = int(inventory.get("copper_wire", 0)) + 2
	status_message = "Uma placa virou dois fios de cobre."


func _craft_circuit() -> void:
	if int(inventory.get("copper_wire", 0)) < 2 or int(inventory.get("iron_plate", 0)) < 1:
		status_message = "Circuito precisa de dois fios de cobre e uma placa de ferro."
		return
	inventory["copper_wire"] = int(inventory["copper_wire"]) - 2
	inventory["iron_plate"] = int(inventory["iron_plate"]) - 1
	inventory["circuit"] = int(inventory.get("circuit", 0)) + 1
	status_message = "Circuito montado. Use 4 para instalar uma mineradora avançada."


func _remove_building(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell):
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para desmontar."
		return
	var building: Dictionary = buildings[cell]
	var kind := str(building.get("kind", ""))
	var cost: Dictionary = BUILDING_COSTS.get(kind, {})
	for item in cost:
		var refund := int(floor(float(cost[item]) * 0.5))
		inventory[item] = int(inventory.get(item, 0)) + refund
	var cargo := str(building.get("cargo", ""))
	if not cargo.is_empty():
		inventory[cargo] = int(inventory.get(cargo, 0)) + 1
	var ore_buffer: Variant = building.get("ore_buffer", {})
	if ore_buffer is Dictionary:
		for ore_kind in ore_buffer:
			inventory[ore_kind] = int(inventory.get(ore_kind, 0)) + int(ore_buffer[ore_kind])
	elif int(ore_buffer) > 0:
		inventory["copper_ore"] = int(inventory.get("copper_ore", 0)) + int(ore_buffer)
	buildings.erase(cell)
	goal_complete = _has_advanced_drill()
	status_message = "%s desmontada; metade dos materiais foi recuperada." % _building_name(kind)
	queue_redraw()


func _has_advanced_drill() -> bool:
	for building in buildings.values():
		if str(building.get("kind", "")) == "advanced_drill":
			return true
	return false


func _advance_factory(delta: float) -> void:
	var cells: Array = buildings.keys()
	for cell_variant in cells:
		var cell: Vector2i = cell_variant
		if not buildings.has(cell):
			continue
		var building: Dictionary = buildings[cell]
		var kind := str(building.get("kind", ""))
		if kind == "drill" or kind == "advanced_drill":
			building["timer"] = float(building.get("timer", 0.0)) + delta
			var drill_rate := 1.7 if kind == "drill" else 0.85
			if float(building["timer"]) >= drill_rate:
				var direction := DIRECTIONS[int(building.get("direction", 0))]
				var belt_cell := cell + direction
				var deposit: Dictionary = resources.get(cell, {})
				var ore_kind := str(deposit.get("kind", ""))
				if buildings.has(belt_cell) and str(buildings[belt_cell].get("kind", "")) == "belt" and str(buildings[belt_cell].get("cargo", "")).is_empty() and ORE_KINDS.has(ore_kind) and int(deposit.get("remaining", 0)) > 0:
					deposit["remaining"] = int(deposit["remaining"]) - 1
					resources[cell] = deposit
					var belt: Dictionary = buildings[belt_cell]
					belt["cargo"] = ore_kind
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
					elif str(destination.get("kind", "")) == "smelter" and ORE_KINDS.has(cargo):
						var ore_buffer: Dictionary = destination.get("ore_buffer", {})
						if _ore_buffer_count(ore_buffer) < 6:
							ore_buffer[cargo] = int(ore_buffer.get(cargo, 0)) + 1
							destination["ore_buffer"] = ore_buffer
							buildings[destination_cell] = destination
							building["cargo"] = ""
							building["timer"] = 0.0
				buildings[cell] = building
		elif kind == "smelter":
			var ore_buffer: Dictionary = building.get("ore_buffer", {})
			var ore_kind := _first_buffered_ore(ore_buffer)
			if not ore_kind.is_empty():
				building["timer"] = float(building.get("timer", 0.0)) + delta
				if float(building["timer"]) >= 2.2:
					building["timer"] = 0.0
					ore_buffer[ore_kind] = int(ore_buffer[ore_kind]) - 1
					if int(ore_buffer[ore_kind]) <= 0:
						ore_buffer.erase(ore_kind)
					var plate_kind := str(ORE_TO_PLATE.get(ore_kind, ""))
					if not plate_kind.is_empty():
						inventory[plate_kind] = int(inventory.get(plate_kind, 0)) + 1
			else:
				building["timer"] = 0.0
			building["ore_buffer"] = ore_buffer
			buildings[cell] = building


func _ore_buffer_count(ore_buffer: Dictionary) -> int:
	var total := 0
	for ore_kind in ore_buffer:
		total += int(ore_buffer[ore_kind])
	return total


func _first_buffered_ore(ore_buffer: Dictionary) -> String:
	for ore_kind in ORE_KINDS:
		if int(ore_buffer.get(ore_kind, 0)) > 0:
			return ore_kind
	return ""


func _factory_status() -> String:
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		if str(building.get("kind", "")) == "belt" and not str(building.get("cargo", "")).is_empty():
			var next_cell := cell + DIRECTIONS[int(building.get("direction", 0))]
			if not buildings.has(next_cell):
				return "Esteira bloqueada: falta máquina adiante."
			if str(buildings[next_cell].get("kind", "")) == "smelter" and _ore_buffer_count(buildings[next_cell].get("ore_buffer", {})) >= 6:
				return "Esteira parada: fila da fundidora cheia."
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		var kind := str(building.get("kind", ""))
		if kind == "drill" or kind == "advanced_drill":
			var deposit: Dictionary = resources.get(cell, {})
			if int(deposit.get("remaining", 0)) <= 0:
				return "Mineradora parada: jazida esgotada."
			var front := cell + DIRECTIONS[int(building.get("direction", 0))]
			if not buildings.has(front) or str(buildings[front].get("kind", "")) != "belt":
				return "Mineradora aguardando uma esteira na seta."
			return "%s ligada." % _building_name(kind)
		if kind == "smelter":
			var count := _ore_buffer_count(building.get("ore_buffer", {}))
			if count > 0:
				return "Fundidora processando; fila: %d." % count
	return "Fábrica ociosa: conecte uma mineradora, esteira e fundidora."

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
		"save_version": 3,
		"seed": world_seed,
		"layer": current_layer,
		"player": [player.position.x, player.position.y],
		"player_hp": player_hp,
		"inventory": inventory.duplicate(true),
		"resources": resource_rows,
		"buildings": building_rows,
		"dungeon_id": dungeon_id,
		"dungeon_layout_id": dungeon_layout_id,
		"boss_hp": boss_hp,
		"boss_defeated": boss_defeated,
		"boss_pattern_index": boss_pattern_index,
		"weapon_skill_level": weapon_skill_level,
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
		var saved_buffer: Variant = row.get("ore_buffer", {})
		var ore_buffer: Dictionary = {}
		if saved_buffer is Dictionary:
			ore_buffer = saved_buffer.duplicate(true)
		elif int(saved_buffer) > 0:
			# Save 0.1 used a single integer for the copper-only smelter queue.
			ore_buffer["copper_ore"] = int(saved_buffer)
		buildings[cell] = {"kind": str(row.get("kind", "")), "direction": int(row.get("direction", 0)), "cargo": str(row.get("cargo", "")), "ore_buffer": ore_buffer, "timer": float(row.get("timer", 0.0))}
	var loaded_inventory: Variant = payload.get("inventory", {})
	if loaded_inventory is Dictionary:
		inventory = loaded_inventory.duplicate(true)
		for item in ["wood", "stone", "copper_ore", "carbon_ore", "iron_ore", "copper_plate", "iron_plate", "copper_wire", "circuit"]:
			if not inventory.has(item):
				inventory[item] = 0
	current_layer = "cave" if str(payload.get("layer", "surface")) == "cave" else "surface"
	var saved_position: Variant = payload.get("player", [player.position.x, player.position.y])
	if saved_position is Array and saved_position.size() >= 2:
		player.position = Vector2(float(saved_position[0]), float(saved_position[1]))
	player_hp = clampi(int(payload.get("player_hp", PLAYER_MAX_HP)), 1, PLAYER_MAX_HP)
	boss_hp = clampi(int(payload.get("boss_hp", BOSS_MAX_HP)), 0, BOSS_MAX_HP)
	boss_defeated = bool(payload.get("boss_defeated", boss_hp <= 0))
	if boss_defeated:
		boss_hp = 0
		boss_state = "defeated"
		weapon_skill_level = maxi(2, int(payload.get("weapon_skill_level", 1)))
	else:
		if boss_hp <= 0:
			boss_hp = BOSS_MAX_HP
		boss_state = "idle"
		weapon_skill_level = clampi(int(payload.get("weapon_skill_level", 1)), 1, 2)
	boss_pattern_index = maxi(0, int(payload.get("boss_pattern_index", 0)))
	boss_state_timer = 0.0
	player_hurt_timer = 0.0
	attack_cooldown = 0.0
	weapon_skill_cooldown = 0.0
	goal_complete = _has_advanced_drill()
	status_message = "Save carregado. Seed %d restaurada." % world_seed
	queue_redraw()


func _create_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 5
	add_child(canvas)
	var panel := Panel.new()
	hud_panel = panel
	panel.position = Vector2(16.0, 16.0)
	panel.size = Vector2(660.0, 340.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.075, 0.085, 0.92)
	panel_style.border_color = Color("899b89")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", panel_style)
	canvas.add_child(panel)
	hud_label = Label.new()
	hud_label.position = Vector2(14.0, 10.0)
	hud_label.size = Vector2(630.0, 320.0)
	hud_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_label.add_theme_color_override("font_color", Color("f2f0df"))
	hud_label.add_theme_font_size_override("font_size", 14)
	panel.add_child(hud_label)


func _refresh_hud() -> void:
	if hud_label == null:
		return
	var selected_text := "nenhuma"
	if not selected_building.is_empty():
		selected_text = "%s (%s)" % [_building_name(selected_building), _cost_text(BUILDING_COSTS[selected_building])]
	var goal_text := "Produza um circuito e instale a mineradora avançada."
	if goal_complete:
		goal_text = "Objetivo completo: a mineradora avançada está instalada."
	var movement_controls := "WASD mover · Mouse mirar · E colher · F caverna"
	var action_controls := "1 mineradora · 2 esteira · 3 fundidora · 4 avançada · R girar · clique construir · direito desmontar · Q fio · C circuito"
	var combat_text := ""
	if current_layer == "cave":
		movement_controls = "WASD mover · Mouse mirar · F voltar à superfície"
		action_controls = "Espaço/clique atacar · Shift esquivar · X habilidade de arma"
		var boss_text := "vencido · saída aberta" if boss_defeated else "%d/%d HP" % [boss_hp, BOSS_MAX_HP]
		var skill_text := "%.1f s" % weapon_skill_cooldown if weapon_skill_cooldown > 0.0 else "pronta"
		combat_text = "\nVida %d/%d · Guardião %s · Arco Nv.%d: %s" % [player_hp, PLAYER_MAX_HP, boss_text, weapon_skill_level, skill_text]
		goal_text = "Vença o guardião para melhorar o arco e abrir a saída."
		if boss_defeated:
			goal_text = "Guardião vencido: saída aberta; habilidade melhorada."
		hud_panel.size = Vector2(660.0, 340.0)
		hud_label.size = Vector2(630.0, 320.0)
	else:
		hud_panel.size = Vector2(660.0, 300.0)
		hud_label.size = Vector2(630.0, 280.0)
	var raw_items := "Cu %d · C %d · Fe %d" % [int(inventory.get("copper_ore", 0)), int(inventory.get("carbon_ore", 0)), int(inventory.get("iron_ore", 0))]
	var processed_items := "placa Cu %d · placa Fe %d · fio %d · circuito %d" % [int(inventory.get("copper_plate", 0)), int(inventory.get("iron_plate", 0)), int(inventory.get("copper_wire", 0)), int(inventory.get("circuit", 0))]
	hud_label.text = "PES_AIFactory | Primeiro planeta 0.3\nSeed %d · %s\n%s\n%s%s\nF6 salvar · F7 carregar · Esc cancelar\nMadeira %d · pedra %d · minério: %s\nProdução: %s\nFábrica: %s\nConstrução: %s\n%s\n%s" % [world_seed, _layer_name(), movement_controls, action_controls, combat_text, int(inventory.get("wood", 0)), int(inventory.get("stone", 0)), raw_items, processed_items, _factory_status(), selected_text, goal_text, status_message]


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
		"advanced_drill":
			return "Mineradora avançada"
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
		"carbon_ore":
			return "minério de carbono"
		"iron_ore":
			return "minério de ferro"
		"copper_plate":
			return "placa de cobre"
		"iron_plate":
			return "placa de ferro"
		"copper_wire":
			return "fio de cobre"
		"circuit":
			return "circuito"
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
