extends "res://tests/verify_module_58.gd"


func _initialize() -> void:
	call_deferred("_run_network_check")


func _run_network_check() -> void:
	var passed := await _verify_core_28()
	print("PvP two-process verification passed." if passed else "PvP two-process verification failed.")
	quit(0 if passed else 1)
