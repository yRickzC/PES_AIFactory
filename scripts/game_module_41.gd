extends "res://scripts/game_module_40.gd"

var shipyard_docked_at_home: bool = false


func _open_ship_workshop(pad_cell: Vector2i) -> void:
	shipyard_docked_at_home = false
	if ship_orbital and ship_current_body_id != "home_orbit":
		status_message = "Só é possível acoplar a nave à plataforma orbital do planeta inicial."
		return
	if ship_orbital:
		shipyard_docked_at_home = true
	super._open_ship_workshop(pad_cell)
	if shipyard_open and shipyard_docked_at_home:
		status_message = "Doca orbital conectada · módulos, carga e combustível podem ser transferidos."
		if is_instance_valid(ship_workshop_ui):
			ship_workshop_ui.call("refresh")
		_refresh_hud()
	else:
		shipyard_docked_at_home = false


func _close_ship_workshop() -> void:
	super._close_ship_workshop()
	shipyard_docked_at_home = false


func _select_ship_module(kind: String) -> void:
	if not shipyard_docked_at_home:
		super._select_ship_module(kind)
		return
	var was_orbital := ship_orbital
	ship_orbital = false
	super._select_ship_module(kind)
	ship_orbital = was_orbital
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("refresh")


func _on_ship_cell_pressed(cell: Vector2i) -> void:
	if not shipyard_docked_at_home:
		super._on_ship_cell_pressed(cell)
		return
	var was_orbital := ship_orbital
	ship_orbital = false
	super._on_ship_cell_pressed(cell)
	ship_orbital = was_orbital
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("refresh")


func _select_ship_finish(index: int) -> void:
	if not shipyard_docked_at_home:
		super._select_ship_finish(index)
		return
	var was_orbital := ship_orbital
	ship_orbital = false
	super._select_ship_finish(index)
	ship_orbital = was_orbital
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("refresh")


func _refuel_ship() -> void:
	if not shipyard_docked_at_home:
		super._refuel_ship()
		return
	var was_orbital := ship_orbital
	ship_orbital = false
	super._refuel_ship()
	ship_orbital = was_orbital
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("refresh")


func _save_game() -> void:
	super._save_game()
	if not status_message.begins_with("Jogo salvo"):
		return
	var file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return
	parsed["save_version"] = 53
	parsed["planetary_expedition"] = _serialize_planetary_expedition()
	var output := FileAccess.open("user://pes_aifactory_save.json", FileAccess.WRITE)
	if output == null:
		status_message = "O save foi gravado, mas os dados da expedição não puderam ser anexados."
		return
	output.store_string(JSON.stringify(parsed))


func _load_game() -> void:
	shipyard_docked_at_home = false
	super._load_game()
	if not FileAccess.file_exists("user://pes_aifactory_save.json"):
		return
	var file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		return
	_deserialize_planetary_expedition(parsed, int(parsed.get("save_version", 0)))
	if planetary_expedition_active:
		player.call("set_touch_direction", Vector2.ZERO)
		status_message = "Expedição restaurada · a cápsula mantém sua rota de retorno."
		queue_redraw()
		_refresh_hud()
