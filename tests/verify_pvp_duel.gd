extends "res://tests/verify_module_59.gd"


func _initialize() -> void:
	call_deferred("_run_duel_check")


func _run_duel_check() -> void:
	var passed := await _verify_core_29()
	print("PvP combat and reconnect verification passed." if passed else "PvP combat and reconnect verification failed.")
	quit(0 if passed else 1)
