extends "res://tests/verify_module_88.gd"


func _initialize() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	check_context.clear()
	for check_index in range(1, 59):
		var method_name := "_verify_core_%02d" % check_index
		print("Running %s" % method_name)
		if not await call(method_name):
			push_error("Verification failed in %s." % method_name)
			quit(1)
			return
	print("All 58 gameplay checks passed, including the empty-start orbital route to an industrial ship, the mobile build strip, the Guardian rescue expedition and lunar return.")
	quit(0)
