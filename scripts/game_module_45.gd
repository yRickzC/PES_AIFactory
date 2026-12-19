extends "res://scripts/game_module_44.gd"


func _draw_planetary_expedition() -> void:
	super._draw_planetary_expedition()
	if not _in_expedition_cavern():
		return
	var vault := _active_expedition_vault()
	if vault.is_empty():
		return
	_draw_expedition_vault(vault)
	if not bool(vault.get("guardian_defeated", false)):
		_draw_expedition_guardian(vault)


func _draw_expedition_vault(vault: Dictionary) -> void:
	var gate_center := _cell_center(vault.get("gate_cell", Vector2i.ZERO))
	var gate_rect := Rect2(gate_center - Vector2(17.0, 19.0), Vector2(34.0, 38.0))
	if bool(vault.get("guardian_defeated", false)):
		var cache_center := _cell_center(vault.get("cache_cell", Vector2i.ZERO))
		draw_rect(Rect2(cache_center - Vector2(17.0, 13.0), Vector2(34.0, 26.0)), Color("a85f36"))
		draw_rect(Rect2(cache_center - Vector2(17.0, 13.0), Vector2(34.0, 8.0)), Color("e4bd5f"))
		draw_circle(cache_center, 3.0, Color("fff0a7"))
	else:
		draw_rect(gate_rect, Color("362f37"))
		draw_rect(gate_rect.grow(-4.0), Color("93653e"))
		draw_line(gate_center + Vector2(-10.0, 0.0), gate_center + Vector2(10.0, 0.0), Color("e3bd72"), 3.0)
		draw_circle(gate_center + Vector2(0.0, 9.0), 3.0, Color("f2d581"))


func _draw_expedition_guardian(vault: Dictionary) -> void:
	var position := _expedition_guardian_position(vault)
	var tint := Color("f5e5bd") if expedition_guardian_phase.begins_with("tell_") else Color.WHITE
	if expedition_guardian_phase == "recover":
		tint = Color("b6c995")
	if expedition_guardian_hit_flash > 0.12:
		tint = Color.WHITE
	if expedition_guardian_phase == "tell_charge":
		draw_line(position, expedition_guardian_target, Color(0.92, 0.31, 0.24, 0.65), 7.0)
	elif expedition_guardian_phase == "tell_slam" or expedition_guardian_phase == "slam":
		draw_arc(position, TILE_SIZE * 1.55, 0.0, TAU, 32, Color(0.96, 0.47, 0.23, 0.8), 3.0)
	if expedition_guardian_phase == "slam":
		draw_circle(position, TILE_SIZE * 1.55, Color(0.95, 0.36, 0.2, 0.24))
	var frame := posmod(floori(float(Time.get_ticks_msec()) / 180.0), 2)
	var sprite: Texture2D = PixelActorArt.boss_texture(frame, expedition_guardian_hit_flash > 0.12)
	draw_texture_rect(sprite, Rect2(position - Vector2(37.0, 37.0), Vector2(74.0, 74.0)), false, tint)
	var bar_rect := Rect2(position + Vector2(-23.0, -45.0), Vector2(46.0, 6.0))
	draw_rect(bar_rect, Color("211f24"))
	draw_rect(Rect2(bar_rect.position, Vector2(bar_rect.size.x * float(vault.get("guardian_hp", EXPEDITION_GUARDIAN_MAX_HP)) / float(EXPEDITION_GUARDIAN_MAX_HP), bar_rect.size.y)), Color("d65f54"))


func _expedition_has_dungeon_ui() -> bool:
	return _in_expedition_cavern() and not _active_expedition_vault().is_empty()


func _expedition_dungeon_button_text() -> String:
	var vault := _active_expedition_vault()
	if vault.is_empty():
		return "Ruína não encontrada"
	if not bool(vault.get("guardian_defeated", false)):
		return "Checar ruína"
	return "Cofre vazio" if bool(vault.get("reward_claimed", false)) else "Abrir cofre"


func _can_interact_expedition_dungeon() -> bool:
	if not _in_expedition_cavern():
		return false
	var vault := _active_expedition_vault()
	if vault.is_empty():
		return false
	var target: Vector2i = vault.get("cache_cell", Vector2i.ZERO) if bool(vault.get("guardian_defeated", false)) else vault.get("gate_cell", Vector2i.ZERO)
	return player.global_position.distance_to(_cell_center(target)) <= TILE_SIZE * 1.8


func _expedition_can_attack() -> bool:
	if _in_expedition_cavern():
		var vault := _active_expedition_vault()
		return not vault.is_empty() and not bool(vault.get("guardian_defeated", false))
	return _expedition_can_use_fauna()


func _expedition_attack_button_text() -> String:
	return "Atacar guardião" if _in_expedition_cavern() else "Atacar criatura"


func _expedition_fauna_summary() -> String:
	if _in_expedition_cavern():
		return _expedition_guardian_summary()
	return super._expedition_fauna_summary()


func _expedition_guardian_summary() -> String:
	var vault := _active_expedition_vault()
	if vault.is_empty():
		return "Ruína orbital não encontrada nesta câmara."
	if bool(vault.get("guardian_defeated", false)):
		return "Ruína aberta · cofre %s" % ("esvaziado" if bool(vault.get("reward_claimed", false)) else "aguarda coleta")
	return "Guardião · %d/%d HP · cofre selado" % [int(vault.get("guardian_hp", EXPEDITION_GUARDIAN_MAX_HP)), EXPEDITION_GUARDIAN_MAX_HP]
