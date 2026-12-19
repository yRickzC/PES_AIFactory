extends Node2D

const PixelArt = preload("res://scripts/pixel_art.gd")

var variant: int = 0


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()


func _draw() -> void:
	draw_circle(Vector2(0.0, -1.0), 12.0, Color(0.025, 0.055, 0.035, 0.16))
	draw_circle(Vector2(0.0, -1.0), 7.0, Color(0.025, 0.055, 0.035, 0.12))
	var texture := PixelArt.tree_texture(variant)
	draw_texture_rect(texture, Rect2(Vector2(-32.0, -64.0), Vector2(64.0, 64.0)), false)
