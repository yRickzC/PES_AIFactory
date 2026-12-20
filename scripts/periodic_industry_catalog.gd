extends RefCounted

const OUTPUT_BY_SOURCE := {
	"mineral": "structural_alloy",
	"volatile": "refined_fuel",
	"radioactive": "isotope_cell",
	"anomaly": "resonance_lattice",
}

const SOURCE_BY_OUTPUT := {
	"structural_alloy": "mineral",
	"refined_fuel": "volatile",
	"isotope_cell": "radioactive",
	"resonance_lattice": "anomaly",
}


static func source_order() -> Array[String]:
	return ["mineral", "volatile", "radioactive", "anomaly"]


static func output_for_source(source: String) -> String:
	return str(OUTPUT_BY_SOURCE.get(source, ""))


static func source_for_output(item_id: String) -> String:
	return str(SOURCE_BY_OUTPUT.get(item_id, ""))


static func new_item_ids() -> Array[String]:
	return ["structural_alloy", "isotope_cell", "resonance_lattice"]


static func counts_by_source(elements: Array) -> Dictionary:
	var counts := {}
	for source in source_order():
		counts[source] = 0
	for element_variant in elements:
		var element: Dictionary = element_variant
		var source := str(element.get("source", ""))
		if counts.has(source):
			counts[source] = int(counts[source]) + 1
	return counts
