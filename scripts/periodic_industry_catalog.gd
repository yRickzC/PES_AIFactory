extends RefCounted

const ROUTE_BY_SOURCE := {
	"mineral": {"output": "structural_alloy", "consumer": "hull", "label": "casco da nave"},
	"volatile": {"output": "refined_fuel", "consumer": "fuel_and_generator", "label": "tanques da nave e gerador"},
	"radioactive": {"output": "isotope_cell", "consumer": "generator", "label": "gerador elétrico"},
	"anomaly": {"output": "resonance_lattice", "consumer": "orbital_scanner", "label": "scanner orbital"},
}


static func source_order() -> Array[String]:
	return ["mineral", "volatile", "radioactive", "anomaly"]


static func output_for_source(source: String) -> String:
	var route: Dictionary = ROUTE_BY_SOURCE.get(source, {})
	return str(route.get("output", ""))


static func source_for_output(item_id: String) -> String:
	for source in source_order():
		if output_for_source(source) == item_id:
			return source
	return ""


static func consumer_for_source(source: String) -> String:
	var route: Dictionary = ROUTE_BY_SOURCE.get(source, {})
	return str(route.get("consumer", ""))


static func consumer_label_for_source(source: String) -> String:
	var route: Dictionary = ROUTE_BY_SOURCE.get(source, {})
	return str(route.get("label", ""))


static func route_for_source(source: String) -> Dictionary:
	var route: Dictionary = ROUTE_BY_SOURCE.get(source, {})
	if route.is_empty():
		return {}
	return route.duplicate(true)


static func route_summary(source: String) -> String:
	var route := route_for_source(source)
	if route.is_empty():
		return "Sem destino industrial"
	return "%s → %s" % [str(route.get("output", "")), str(route.get("label", ""))]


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
