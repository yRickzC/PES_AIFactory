extends Node2D

var look_direction: Vector2 = Vector2.RIGHT
var last_action: String = ""
var dodge_count: int = 0
var last_dodge_cooldown_multiplier: float = 1.0


func play_action(item_id: String) -> void:
	last_action = item_id


func try_dodge(cooldown_multiplier: float = 1.0) -> bool:
	last_dodge_cooldown_multiplier = cooldown_multiplier
	dodge_count += 1
	return true
