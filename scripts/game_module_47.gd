extends "res://scripts/game_module_46.gd"


func _player_attack() -> void:
	if is_instance_valid(pvp_session) and bool(pvp_session.call("is_duel_active")):
		pvp_session.call("request_attack", false)
		return
	super._player_attack()


func _use_weapon_skill() -> void:
	if is_instance_valid(pvp_session) and bool(pvp_session.call("is_duel_active")):
		pvp_session.call("request_attack", true)
		return
	super._use_weapon_skill()


func _try_player_dodge() -> bool:
	if is_instance_valid(pvp_session) and bool(pvp_session.call("is_duel_active")):
		return bool(pvp_session.call("request_dodge"))
	return player.try_dodge(_equipment_dodge_cooldown_multiplier())
