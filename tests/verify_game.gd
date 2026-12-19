extends "res://tests/verify_module_42.gd"


func _initialize() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	check_context.clear()
	for method_name in ["_verify_core_01", "_verify_core_02", "_verify_core_03", "_verify_core_04", "_verify_core_05", "_verify_core_06", "_verify_core_07", "_verify_core_08", "_verify_core_09", "_verify_core_10", "_verify_core_11", "_verify_core_12"]:
		print("Running %s" % method_name)
		if not await call(method_name):
			push_error("Verification failed in %s." % method_name)
			quit(1)
			return
	print("All gameplay verification checks passed, including the 0.70 art and inventory and the 0.71 world events update.")
	quit(0)
