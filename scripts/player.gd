extends Node2D

const PixelActorArt = preload("res://scripts/pixel_actor_art.gd")
const PixelToolArt = preload("res://scripts/pixel_tool_art.gd")

const MOVE_SPEED: float = 185.0
const DODGE_DURATION: float = 0.24
const DODGE_COOLDOWN: float = 1.05
const LEAP_DURATION: float = 0.34
const LEAP_PEAK: float = 22.0

var look_direction: Vector2 = Vector2.RIGHT
var dodge_direction: Vector2 = Vector2.RIGHT
var dodge_remaining: float = 0.0
var dodge_cooldown: float = 0.0
var touch_direction: Vector2 = Vector2.ZERO
var walk_phase: float = 0.0
var idle_phase: float = 0.0
var action_time_left: float = 0.0
var action_item_id: String = ""
var moving: bool = false
var leap_remaining: float = 0.0
var leap_elapsed: float = 0.0
var leap_height: float = 0.0
var leap_origin: Vector2 = Vector2.ZERO
var leap_target: Vector2 = Vector2.ZERO
var leap_target_cell: Vector2i = Vector2i.ZERO
var leap_direction: Vector2i = Vector2i.RIGHT
var leap_boost_available := false

const ACTION_SWING_SECONDS := 0.24


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func set_touch_direction(direction: Vector2) -> void:
	touch_direction = direction.limit_length(1.0)


func _process(delta: float) -> void:
	var previous_look_direction := look_direction
	dodge_remaining = maxf(0.0, dodge_remaining - delta)
	dodge_cooldown = maxf(0.0, dodge_cooldown - delta)
	action_time_left = maxf(0.0, action_time_left - delta)
	var game := get_parent()
	if bool(game.get("pvp_session_open")):
		touch_direction = Vector2.ZERO
		moving = false
		return
	var game_ui: Node = game.get("game_ui")
	if game_ui != null and bool(game_ui.call("is_modal_open")):
		touch_direction = Vector2.ZERO
		moving = false
		if action_time_left > 0.0:
			queue_redraw()
		return
	if leap_remaining > 0.0:
		_advance_leap(delta)
		moving = true
		return
	var keyboard_direction := Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A):
		keyboard_direction.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		keyboard_direction.x += 1.0
	if Input.is_physical_key_pressed(KEY_W):
		keyboard_direction.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S):
		keyboard_direction.y += 1.0
	var direction := keyboard_direction if keyboard_direction.length_squared() > 0.0 else touch_direction

	if direction.length_squared() > 0.0:
		direction = direction.normalized()
		if dodge_remaining > 0.0:
			dodge_direction = direction
	elif dodge_remaining > 0.0:
		direction = dodge_direction

	if keyboard_direction.length_squared() > 0.0 or touch_direction.length_squared() > 0.0:
		look_direction = direction.normalized()
	elif not OS.has_feature("mobile") and not DisplayServer.is_touchscreen_available():
		var aim_direction := get_global_mouse_position() - global_position
		if aim_direction.length_squared() > 4.0:
			look_direction = aim_direction.normalized()

	var speed_multiplier := 2.4 if dodge_remaining > 0.0 else 1.0
	speed_multiplier *= float(game.call("_vehicle_movement_multiplier"))
	speed_multiplier *= float(game.call("_equipment_movement_multiplier"))
	var movement := direction * MOVE_SPEED * speed_multiplier * delta
	var starting_position := global_position
	var next_x := global_position + Vector2(movement.x, 0.0)
	if bool(game.call("is_walkable", next_x)):
		position.x += movement.x
	var next_y := global_position + Vector2(0.0, movement.y)
	if bool(game.call("is_walkable", next_y)):
		position.y += movement.y
	moving = starting_position.distance_to(global_position) > 0.1
	if moving:
		walk_phase += delta * 13.0
	else:
		idle_phase += delta * 2.4
	game.call("_advance_vehicle_fuel", delta, moving)

	if previous_look_direction != look_direction or moving or action_time_left > 0.0:
		queue_redraw()


func try_dodge(cooldown_multiplier: float = 1.0) -> bool:
	if dodge_cooldown > 0.0:
		return false
	dodge_remaining = DODGE_DURATION
	dodge_cooldown = DODGE_COOLDOWN * clampf(cooldown_multiplier, 0.45, 1.0)
	dodge_direction = look_direction
	return true


func is_dodging() -> bool:
	return dodge_remaining > 0.0


func is_leaping() -> bool:
	return leap_remaining > 0.0


func has_air_boost() -> bool:
	return leap_boost_available


func start_leap(target: Vector2, target_cell: Vector2i, direction: Vector2i) -> void:
	leap_origin = global_position
	leap_target = target
	leap_target_cell = target_cell
	leap_direction = direction
	leap_elapsed = 0.0
	leap_remaining = LEAP_DURATION
	leap_boost_available = true
	leap_height = 0.0
	queue_redraw()


func extend_leap(target: Vector2, target_cell: Vector2i) -> bool:
	if not is_leaping() or not leap_boost_available:
		return false
	leap_origin = global_position
	leap_target = target
	leap_target_cell = target_cell
	leap_elapsed = 0.0
	leap_remaining = LEAP_DURATION
	leap_boost_available = false
	leap_height = 0.0
	queue_redraw()
	return true


func _advance_leap(delta: float) -> void:
	leap_elapsed = minf(LEAP_DURATION, leap_elapsed + delta)
	var progress := clampf(leap_elapsed / LEAP_DURATION, 0.0, 1.0)
	global_position = leap_origin.lerp(leap_target, progress)
	leap_height = sin(progress * PI) * LEAP_PEAK
	leap_remaining = maxf(0.0, LEAP_DURATION - leap_elapsed)
	if leap_remaining <= 0.0:
		global_position = leap_target
		leap_height = 0.0
		leap_boost_available = false
	queue_redraw()


func play_action(item_id: String) -> void:
	action_item_id = item_id
	action_time_left = ACTION_SWING_SECONDS
	queue_redraw()


func _selected_item_id() -> String:
	var game := get_parent()
	if game == null:
		return ""
	var saved_layout: Variant = game.get("inventory_layout")
	if not saved_layout is Array:
		return ""
	var selected := int(game.get("selected_hotbar_index"))
	if selected < 0 or selected >= saved_layout.size():
		return ""
	return str((saved_layout[selected] as Dictionary).get("item_id", ""))


func _draw() -> void:
	var bob := sin(walk_phase) * 1.6 if moving else sin(idle_phase) * 0.5
	var shadow_width := 40.0 - leap_height * 0.35
	draw_rect(Rect2(Vector2(-shadow_width * 0.5, 12.0), Vector2(shadow_width, 7.0)), Color(0.05, 0.1, 0.08, 0.34))
	var frame := posmod(floori(walk_phase * 0.5), 2) if moving else 0
	var sprite := PixelActorArt.player_texture(_facing_index(), frame, action_time_left > 0.0)
	var tint := Color(0.82, 0.96, 0.9, 0.92) if dodge_remaining > 0.0 else Color.WHITE
	draw_texture_rect(sprite, Rect2(Vector2(-20.0, -40.0 + bob - leap_height), Vector2(40.0, 52.0)), false, tint)
	_draw_held_item(bob)


func _facing_index() -> int:
	if absf(look_direction.x) > absf(look_direction.y):
		return 2 if look_direction.x >= 0.0 else 1
	return 3 if look_direction.y < 0.0 else 0


func _draw_held_item(bob: float) -> void:
	var game := get_parent()
	if game == null:
		return
	var inventory: Dictionary = game.get("inventory")
	var action_active := action_time_left > 0.0
	var item_id := action_item_id if action_active else _selected_item_id()
	var holds_tool := ["stone_pickaxe", "stone_sword", "stone_hammer"].has(item_id) and int(inventory.get(item_id, 0)) > 0
	if not action_active and not holds_tool:
		return
	var forward := look_direction.normalized()
	if forward.length_squared() < 0.1:
		forward = Vector2.RIGHT
	var swing := 0.0
	if action_active:
		var progress := 1.0 - action_time_left / ACTION_SWING_SECONDS
		swing = lerpf(-0.78, 0.78, clampf(progress, 0.0, 1.0))
	var tool_direction := forward.rotated(swing)
	var hand_offsets: Array[Vector2] = [Vector2(14.0, 4.0), Vector2(-15.0, -2.0), Vector2(15.0, -2.0), Vector2(9.0, -17.0)]
	var hand := hand_offsets[_facing_index()] + Vector2(0.0, bob - leap_height) + tool_direction * 2.0
	draw_rect(Rect2(hand - Vector2(2.5, 2.5), Vector2(5.0, 5.0)), Color("293831"))
	draw_rect(Rect2(hand - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), Color("f0bd8b"))
	if holds_tool:
		var held_tool := PixelToolArt.texture_for(item_id)
		draw_set_transform(hand + tool_direction * 6.0, tool_direction.angle() + PI * 0.5, Vector2.ONE)
		draw_texture_rect(held_tool, Rect2(Vector2(-11.0, -14.0), Vector2(22.0, 28.0)), false)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	elif action_active:
		draw_circle(hand + tool_direction * 2.0, 4.0, Color("f0bd8b"))
	if action_active:
		var center := forward * 14.0
		draw_arc(center, 18.0, forward.angle() - 0.72, forward.angle() + 0.72, 12, Color("f4d276", 0.92), 3.0)
