extends "res://tests/verify_module_54.gd"


func _initialize() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	check_context.clear()
	for method_name in ["_verify_core_01", "_verify_core_02", "_verify_core_03", "_verify_core_04", "_verify_core_05", "_verify_core_06", "_verify_core_07", "_verify_core_08", "_verify_core_09", "_verify_core_10", "_verify_core_11", "_verify_core_12", "_verify_core_13", "_verify_core_14", "_verify_core_15", "_verify_core_16", "_verify_core_17", "_verify_core_18", "_verify_core_19", "_verify_core_20", "_verify_core_21", "_verify_core_22", "_verify_core_23", "_verify_core_24"]:
		print("Running %s" % method_name)
		if not await call(method_name):
			push_error("Verification failed in %s." % method_name)
			quit(1)
			return
	print("All gameplay verification checks passed, including the 0.70 inventory update, 0.71 world events, 0.72 art update, 0.73 growing city, 0.74 NPC work contracts, 0.75 player equipment, 0.76 orbital crew foundry, 0.77 hydroponics, 0.78 cargo interception, 0.79 orbital surveys, 0.80 art/interface refresh, 0.81 planetary expeditions, 0.82 expedition wildlife and 0.83 visual review.")
	quit(0)
