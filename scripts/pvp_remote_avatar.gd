extends Node2D

const PixelActorArt = preload("res://scripts/pixel_actor_art.gd")
const PixelToolArt = preload("res://scripts/pixel_tool_art.gd")
const WeaponCatalog = preload("res://scripts/player_weapon_catalog.gd")

var look_direction: Vector2 = Vector2.LEFT
var walk_phase: float = 0.0
var moving: bool = false
var dodging: bool = false
var hit_sequence: int = 0
var hit_flash: float = 0.0
var weapon_id: String = ""


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST


func set_network_state(position_value: Vector2, direction_value: Vector2, is_dodging: bool = false, received_hits: int = 0, held_weapon: String = "") -> void:
	moving = global_position.distance_to(position_value) > 1.0
	global_position = position_value
	dodging = is_dodging
	if received_hits != hit_sequence:
		hit_flash = 0.22
	hit_sequence = received_hits
	var next_direction := direction_value.normalized()
	if next_direction.length_squared() < 0.1:
		next_direction = Vector2.LEFT
	look_direction = next_direction
	weapon_id = held_weapon if WeaponCatalog.WEAPONS.has(held_weapon) else ""
	queue_redraw()


func _process(delta: float) -> void:
	hit_flash = maxf(0.0, hit_flash - delta)
	if moving:
		walk_phase += delta * 13.0
	else:
		walk_phase = lerpf(walk_phase, 0.0, minf(1.0, delta * 4.0))
	queue_redraw()


func _draw() -> void:
	var frame := posmod(floori(walk_phase * 0.5), 2) if moving else 0
	var tint := Color("ffffff") if hit_flash > 0.0 else Color("78cbe9") if dodging else Color("91d8ee")
	draw_rect(Rect2(Vector2(-20.0, 12.0), Vector2(40.0, 7.0)), Color(0.05, 0.1, 0.08, 0.34))
	draw_texture_rect(PixelActorArt.player_texture(_facing_index(), frame, false), Rect2(Vector2(-20.0, -40.0), Vector2(40.0, 52.0)), false, tint)
	_draw_held_weapon()
	draw_circle(Vector2(0.0, -44.0), 3.0, Color("a9ecff"))
	draw_string(ThemeDB.fallback_font, Vector2(-23.0, -49.0), "JOGADOR", HORIZONTAL_ALIGNMENT_CENTER, 46.0, 9, Color("eff9e7"))


func _draw_held_weapon() -> void:
	if not WeaponCatalog.WEAPONS.has(weapon_id):
		return
	var forward := look_direction.normalized()
	if forward.length_squared() < 0.1:
		forward = Vector2.RIGHT
	var hand_offsets: Array[Vector2] = [Vector2(14.0, 4.0), Vector2(-15.0, -2.0), Vector2(15.0, -2.0), Vector2(9.0, -17.0)]
	var hand := hand_offsets[_facing_index()] + forward * 2.0
	draw_rect(Rect2(hand - Vector2(2.5, 2.5), Vector2(5.0, 5.0)), Color("293831"))
	draw_rect(Rect2(hand - Vector2(1.5, 1.5), Vector2(3.0, 3.0)), Color("f0bd8b"))
	draw_set_transform(hand + forward * 6.0, forward.angle() + PI * 0.5, Vector2.ONE)
	draw_texture_rect(PixelToolArt.texture_for(weapon_id), Rect2(Vector2(-11.0, -14.0), Vector2(22.0, 28.0)), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _facing_index() -> int:
	if absf(look_direction.x) > absf(look_direction.y):
		return 2 if look_direction.x >= 0.0 else 1
	return 3 if look_direction.y < 0.0 else 0
