extends "res://tests/verify_module_100.gd"


func _initialize() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	check_context.clear()
	for check_index in range(1, 70):
		var method_name := "_verify_core_%02d" % check_index
		print("Running %s" % method_name)
		if not await call(method_name):
			push_error("Verification failed in %s." % method_name)
			quit(1)
			return
	print("All 69 gameplay checks passed, including the 1.0 release label, player cargo manifests and 118 periodic routes.")
	quit(0)
