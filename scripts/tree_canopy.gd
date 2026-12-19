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
	var ticks := float(Time.get_ticks_msec())
	var shake := Vector2(sin(ticks * 0.016) * 5.0, cos(ticks * 0.011) * 1.5) * (impact_timer / 0.22)
	var tint := Color("fff8e4") if impact_timer > 0.13 else Color.WHITE
	draw_texture_rect(texture, Rect2(Vector2(-40.0, -80.0) + shake, Vector2(80.0, 82.0)), false, tint)
	if impact_timer > 0.0:
		var flash := Color(1.0, 0.94, 0.66, impact_timer * 0.52)
		draw_rect(Rect2(Vector2(-13.0, -18.0) + shake, Vector2(3.0, 3.0)), flash)
		draw_rect(Rect2(Vector2(10.0, -14.0) + shake, Vector2(3.0, 3.0)), flash)
		draw_rect(Rect2(Vector2(-8.0, -32.0) + shake, Vector2(2.0, 2.0)), flash)
