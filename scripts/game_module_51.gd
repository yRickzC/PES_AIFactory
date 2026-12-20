extends "res://scripts/game_module_50.gd"

const LeapCatalog = preload("res://scripts/player_equipment_catalog.gd")
const LEAP_CHARM_ID := "vector_leap_charm"


func _initialize_element_catalog() -> void:
	super._initialize_element_catalog()
	if not STORAGE_ITEM_KINDS.has(LEAP_CHARM_ID):
		STORAGE_ITEM_KINDS.append(LEAP_CHARM_ID)
	inventory[LEAP_CHARM_ID] = maxi(0, int(inventory.get(LEAP_CHARM_ID, 0)))


func _on_mobile_action(action: String) -> void:
	if action == "jump":
		_try_player_jump()
		return
	super._on_mobile_action(action)


func _jump_accessory_equipped() -> bool:
	return player_equipment.values().has(LEAP_CHARM_ID) and not _pvp_duel_active()


func _try_player_jump() -> bool:
	if not player_equipment.values().has(LEAP_CHARM_ID):
		status_message = "Equipe o amuleto de salto para atravessar a água."
		return false
	if current_layer != "surface" or _vehicle_is_mounted() or bool(creature_battle.get("active", false)) or _pvp_duel_active() or (game_ui != null and bool(game_ui.call("is_modal_open"))):
		return false
	var direction := _leap_cardinal_direction()
	if bool(player.call("is_leaping")):
		return _try_player_air_boost(direction)
	var origin_cell := _world_to_cell(player.global_position)
	var gap_cell := origin_cell + direction
	var landing_cell := origin_cell + direction * 2
	if not _leap_landing_is_safe(gap_cell, landing_cell):
		status_message = "O salto precisa de um trecho de água e pouso livre."
		return false
	player.call("start_leap", _cell_center(landing_cell), landing_cell, direction)
	status_message = "Salto vetorial. Toque de novo no ar para o segundo impulso."
	return true


func _try_player_air_boost(direction: Vector2i) -> bool:
	if not bool(player.call("has_air_boost")):
		return false
	var first_landing: Vector2i = player.get("leap_target_cell")
	var first_direction: Vector2i = player.get("leap_direction")
	var gap_cell := first_landing + first_direction
	var landing_cell := first_landing + first_direction * 2
	if direction != first_direction or not _leap_landing_is_safe(gap_cell, landing_cell):
		status_message = "Não há outro trecho seguro para o segundo impulso."
		return false
	var extended: bool = player.call("extend_leap", _cell_center(landing_cell), landing_cell)
	if extended:
		status_message = "Segundo impulso!"
	return extended


func _leap_landing_is_safe(gap_cell: Vector2i, landing_cell: Vector2i) -> bool:
	if int(terrain.get(gap_cell, TERRAIN_GRASS)) != TERRAIN_WATER:
		return false
	if buildings.has(gap_cell) or buildings.has(landing_cell):
		return false
	return is_walkable(_cell_center(landing_cell))


func _leap_cardinal_direction() -> Vector2i:
	var facing: Vector2 = player.get("look_direction")
	if absf(facing.x) >= absf(facing.y):
		return Vector2i.RIGHT if facing.x >= 0.0 else Vector2i.LEFT
	return Vector2i.DOWN if facing.y >= 0.0 else Vector2i.UP


func _pvp_duel_active() -> bool:
	return is_instance_valid(pvp_session) and bool(pvp_session.call("is_duel_active"))
