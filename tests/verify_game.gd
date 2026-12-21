extends "res://tests/verify_module_86.gd"


func _initialize() -> void:
	call_deferred("_run_checks")


func _run_checks() -> void:
	check_context.clear()
	for method_name in ["_verify_core_01", "_verify_core_02", "_verify_core_03", "_verify_core_04", "_verify_core_05", "_verify_core_06", "_verify_core_07", "_verify_core_08", "_verify_core_09", "_verify_core_10", "_verify_core_11", "_verify_core_12", "_verify_core_13", "_verify_core_14", "_verify_core_15", "_verify_core_16", "_verify_core_17", "_verify_core_18", "_verify_core_19", "_verify_core_20", "_verify_core_21", "_verify_core_22", "_verify_core_23", "_verify_core_24", "_verify_core_25", "_verify_core_26", "_verify_core_27", "_verify_core_28", "_verify_core_29", "_verify_core_30", "_verify_core_31", "_verify_core_32", "_verify_core_33", "_verify_core_34", "_verify_core_35", "_verify_core_36", "_verify_core_37", "_verify_core_38", "_verify_core_39", "_verify_core_40", "_verify_core_41", "_verify_core_42", "_verify_core_43", "_verify_core_44", "_verify_core_45", "_verify_core_46", "_verify_core_47", "_verify_core_48", "_verify_core_49", "_verify_core_50", "_verify_core_51", "_verify_core_52", "_verify_core_53", "_verify_core_54", "_verify_core_55", "_verify_core_56"]:
		print("Running %s" % method_name)
		if not await call(method_name):
			push_error("Verification failed in %s." % method_name)
			quit(1)
			return
	print("All 56 gameplay checks passed, including the empty-start orbital route, the mobile build strip, the Guardian rescue expedition and factory-fed shipyard.")
	quit(0)
