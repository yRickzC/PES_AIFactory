extends Node2D

const PixelArt = preload("res://scripts/pixel_art.gd")

var variant: int = 0
var cell := Vector2i.ZERO
var impact_timer := 0.0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2(0.0, -1.0), 12.0, Color(0.025, 0.055, 0.035, 0.16))
	draw_circle(Vector2(0.0, -1.0), 7.0, Color(0.025, 0.055, 0.035, 0.12))
	var texture := PixelArt.tree_texture(variant)
	var shake := Vector2(sin(float(Time.get_ticks_msec()) * 0.12) * 3.0, 0.0) * (impact_timer / 0.22)
	var tint := Color("fff4d8") if impact_timer > 0.11 else Color.WHITE
	draw_texture_rect(texture, Rect2(Vector2(-32.0, -64.0) + shake, Vector2(64.0, 64.0)), false, tint)
	if impact_timer > 0.0:
		draw_rect(Rect2(Vector2(-9.0, -9.0) + shake, Vector2(18.0, 18.0)), Color(1.0, 0.93, 0.64, impact_timer * 0.48), false, 1.0)
