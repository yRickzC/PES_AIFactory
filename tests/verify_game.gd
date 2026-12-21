extends "res://tests/verify_module_91.gd"


func _initialize() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	check_context.clear()
	for check_index in range(1, 61):
		var method_name := "_verify_core_%02d" % check_index
		print("Running %s" % method_name)
		if not await call(method_name):
			push_error("Verification failed in %s." % method_name)
			quit(1)
			return
	print("All 60 gameplay checks passed, including temperate worlds and linked surface/cavern veins across eight explorable bodies.")
	quit(0)
