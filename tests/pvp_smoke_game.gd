extends Node2D

var world_seed: int = 84273
var current_layer: String = "surface"
var ship_orbital: bool = false
var ship_current_body_id: String = "home_orbit"
var planetary_expedition_body_id: String = ""
var pvp_session_open: bool = false
var inventory: Dictionary = {"stone_sword": 0}
var inventory_layout: Array = []
var player_equipment: Dictionary = {"head": "", "chest": "", "legs": "", "accessory_1": "", "accessory_2": "", "accessory_3": ""}
var selected_hotbar_index: int = 0
var status_message: String = ""


func _ready() -> void:
	var player := Node2D.new()
	player.name = "Player"
	player.set_script(preload("res://tests/pvp_smoke_player.gd"))
	player.position = Vector2(128.0, 128.0)
	add_child(player)


func is_walkable(_position_value: Vector2) -> bool:
	return true
