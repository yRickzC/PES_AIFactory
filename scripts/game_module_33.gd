extends "res://scripts/game_module_32.gd"

const DUNGEON_URANIUM_ORE_ID: String = "element_092_u_ore"
const DUNGEON_URANIUM_INITIAL_MIN: int = 6
const DUNGEON_URANIUM_INITIAL_RANGE: int = 5
const DUNGEON_URANIUM_SAVE_PATH: String = "user://pes_aifactory_save.json"

var dungeon_uranium_remaining: int = -1
var dungeon_uranium_cell: Vector2i = Vector2i.ZERO


func _generate_world() -> void:
	dungeon_uranium_remaining = -1
	super._generate_world()
	dungeon_uranium_cell = _select_dungeon_uranium_cell()


func _generate_dungeon() -> void:
	super._generate_dungeon()
	_expand_dungeon_reward_chamber()


func _expand_dungeon_reward_chamber() -> void:
	var chamber_left := dungeon_reward_cell.x - 1
	var chamber_right := dungeon_reward_cell.x + 1
	for x in range(chamber_left, chamber_right + 1):
		for y in range(dungeon_reward_cell.y - 1, dungeon_reward_cell.y + 2):
			var cell := Vector2i(x, y)
			dungeon_wall_cells.erase(cell)
			dungeon_floor_cells[cell] = true
		var north_wall := Vector2i(x, dungeon_reward_cell.y - 2)
		dungeon_floor_cells.erase(north_wall)
		dungeon_wall_cells[north_wall] = true
		var south_wall := Vector2i(x, dungeon_reward_cell.y + 2)
		dungeon_floor_cells.erase(south_wall)
		dungeon_wall_cells[south_wall] = true
	for y in range(dungeon_reward_cell.y - 1, dungeon_reward_cell.y + 2):
		var right_wall := Vector2i(chamber_right + 1, y)
		dungeon_floor_cells.erase(right_wall)
		dungeon_wall_cells[right_wall] = true
	var left_wall := Vector2i(chamber_left - 1, dungeon_reward_cell.y)
	dungeon_wall_cells.erase(left_wall)
	dungeon_floor_cells[left_wall] = true


func _select_dungeon_uranium_cell() -> Vector2i:
	var offsets: Array[Vector2i] = [
		Vector2i.ZERO, Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1),
		Vector2i(-1, -1), Vector2i(-1, 1), Vector2i(1, -1), Vector2i(1, 1),
	]
	var start_index := posmod(world_seed, offsets.size())
	for offset_index in range(offsets.size()):
		var offset: Vector2i = offsets[posmod(start_index + offset_index, offsets.size())]
		var candidate := dungeon_reward_cell + offset
		if dungeon_floor_cells.has(candidate) and not resources.has(candidate):
			return candidate
	return dungeon_reward_cell


func _dungeon_uranium_initial_amount() -> int:
	return DUNGEON_URANIUM_INITIAL_MIN + posmod(world_seed, DUNGEON_URANIUM_INITIAL_RANGE)


func _dungeon_uranium_current_remaining() -> int:
	if dungeon_uranium_remaining < 0:
		return _dungeon_uranium_initial_amount()
	return clampi(dungeon_uranium_remaining, 0, _dungeon_uranium_initial_amount())


func _load_game() -> void:
	dungeon_uranium_remaining = -1
	super._load_game()
	if not FileAccess.file_exists(DUNGEON_URANIUM_SAVE_PATH):
		return
	var file := FileAccess.open(DUNGEON_URANIUM_SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	var payload: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if payload is Dictionary and payload.has("dungeon_uranium_remaining"):
		dungeon_uranium_remaining = clampi(int(payload.get("dungeon_uranium_remaining", 0)), 0, _dungeon_uranium_initial_amount())
	queue_redraw()


func _draw_resource(cell: Vector2i, tile_rect: Rect2) -> void:
	if current_layer == "cave" and cell == dungeon_uranium_cell:
		if boss_defeated and _dungeon_uranium_current_remaining() > 0:
			var center := tile_rect.position + tile_rect.size * 0.5
			_draw_periodic_element_deposit(center, periodic_element_by_id.get(DUNGEON_URANIUM_ORE_ID, {}))
		return
	super._draw_resource(cell, tile_rect)


func _mine_cell(cell: Vector2i) -> bool:
	if current_layer == "cave" and cell == dungeon_uranium_cell:
		if not boss_defeated:
			status_message = "Derrote o guardião para abrir a câmara da jazida de urânio."
			return false
		var remaining := _dungeon_uranium_current_remaining()
		if remaining <= 0:
			status_message = "A jazida de urânio da dungeon se esgotou."
			return false
		dungeon_uranium_remaining = remaining - 1
		inventory[DUNGEON_URANIUM_ORE_ID] = int(inventory.get(DUNGEON_URANIUM_ORE_ID, 0)) + 1
		_mark_element_discovered(DUNGEON_URANIUM_ORE_ID)
		status_message = "+1 %s da jazida (%d restantes)." % [_item_name(DUNGEON_URANIUM_ORE_ID), remaining - 1]
		queue_redraw()
		return true
	return super._mine_cell(cell)
