extends "res://scripts/game_module_38.gd"

const OrbitalSurveyReport = preload("res://scripts/orbital_survey_report.gd")
const ORBITAL_SCANNER_ID: String = "orbital_scanner"
const ORBITAL_SURVEY_FUEL_COST: int = 1

var surveyed_body_ids: Dictionary = {}


func _generate_world() -> void:
	super._generate_world()
	surveyed_body_ids.clear()


func _on_ship_route_action(action: String) -> void:
	if action == "survey":
		_survey_selected_orbital_body()
	super._on_ship_route_action(action)


func _orbital_survey_status(body_id: String) -> Dictionary:
	var system: Dictionary = _local_star_system()
	var bodies: Dictionary = system["bodies"]
	if not bodies.has(body_id):
		return {"ready": false, "surveyed": false, "message": "Esse corpo não pertence ao sistema local."}
	if bool(surveyed_body_ids.get(body_id, false)):
		return {"ready": false, "surveyed": true, "message": "Levantamento já registrado.", "report": _build_orbital_survey_report(body_id)}
	if not ship_orbital or not bool(_ship_stats()["ready"]):
		return {"ready": false, "surveyed": false, "message": "Lance uma nave válida antes de usar o scanner orbital."}
	if not ship_modules.values().has(ORBITAL_SCANNER_ID):
		return {"ready": false, "surveyed": false, "message": "Instale um scanner orbital na oficina da nave."}
	if body_id != ship_current_body_id:
		return {"ready": false, "surveyed": false, "message": "Viaje até este corpo antes de levantar sua superfície."}
	var return_fuel := _ship_minimum_return_fuel(ship_current_body_id)
	if return_fuel < 0:
		return {"ready": false, "surveyed": false, "message": "Não há uma rota segura de volta ao planeta inicial."}
	var required_fuel := return_fuel + ORBITAL_SURVEY_FUEL_COST
	if ship_fuel < required_fuel:
		return {"ready": false, "surveyed": false, "message": "O scanner exige 1 combustível além das %d unidades reservadas para voltar." % return_fuel}
	return {"ready": true, "surveyed": false, "message": "Scanner pronto · custo de 1 combustível · retorno protegido."}


func _survey_selected_orbital_body() -> bool:
	var body_id := ship_route_selected_body_id
	var survey_status := _orbital_survey_status(body_id)
	if not bool(survey_status["ready"]):
		status_message = str(survey_status["message"])
		return false
	ship_fuel -= ORBITAL_SURVEY_FUEL_COST
	surveyed_body_ids[body_id] = true
	var body: Dictionary = (_local_star_system()["bodies"] as Dictionary)[body_id]
	status_message = "Levantamento orbital de %s registrado; %d combustível restante e a reserva de volta preservada." % [str(body["name"]), ship_fuel]
	return true


func _get_orbital_survey_report(body_id: String) -> Dictionary:
	if not bool(surveyed_body_ids.get(body_id, false)):
		return {}
	return _build_orbital_survey_report(body_id)


func _build_orbital_survey_report(body_id: String) -> Dictionary:
	var bodies: Dictionary = _local_star_system()["bodies"]
	if not bodies.has(body_id):
		return {}
	var body: Dictionary = bodies[body_id]
	var generator = OrbitalSurveyReport.new()
	return generator.build(world_seed, body_id, str(body["kind"]), periodic_elements)


func _serialize_orbital_body_surveys() -> Array[String]:
	var valid_bodies: Dictionary = _local_star_system()["bodies"]
	var rows: Array[String] = []
	for body_id_variant in surveyed_body_ids.keys():
		var body_id := str(body_id_variant)
		if bool(surveyed_body_ids[body_id]) and valid_bodies.has(body_id):
			rows.append(body_id)
	rows.sort()
	return rows


func _deserialize_orbital_body_surveys(payload: Dictionary, saved_version: int) -> void:
	surveyed_body_ids.clear()
	if saved_version < 48:
		return
	var valid_bodies: Dictionary = _local_star_system()["bodies"]
	var rows: Variant = payload.get("orbital_body_surveys", [])
	if not rows is Array:
		return
	for body_id_variant in rows:
		var body_id := str(body_id_variant)
		if valid_bodies.has(body_id):
			surveyed_body_ids[body_id] = true
