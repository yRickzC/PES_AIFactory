extends "res://scripts/game_module_54.gd"

const COERCION_ESCAPE_EVENT_TYPE: String = "villager_sabotage"


func _escape_coerced_villager(villager_id: String, villager: Dictionary) -> void:
	super._escape_coerced_villager(villager_id, villager)
	_record_coercion_escape_event(villager_id, villagers.get(villager_id, villager))


func _record_coercion_escape_event(villager_id: String, villager: Dictionary) -> void:
	var source_key := "coercion_escape:%s" % villager_id
	if villager_id.is_empty() or not bool(villager.get("coercion_escaped", false)) or _has_world_event(source_key):
		return
	var villager_name := str(villager.get("name", "Morador"))
	var profession := str(villager.get("role", "residente"))
	var location := str(village_name) if not str(village_name).is_empty() else "Vila local"
	var event_index := _add_world_event({
		"source_key": source_key,
		"type": COERCION_ESCAPE_EVENT_TYPE,
		"title": "Fuga e sabotagem na vila",
		"villager_id": villager_id,
		"cause": "%s fugiu após ser coagido a trabalhar como %s e sabotou a vila." % [villager_name, profession],
		"location": location,
		"position": _position_record(_cell_center(village_center)),
		"participants": [villager_name, location],
		"objective": "Reorganize o posto de trabalho e os moradores afetados.",
		"window": "Consequência registrada no dia %d." % world_day_count,
		"risk": "A fuga reduziu a reputação em 10 e a integridade da cidade em 12.",
		"reward": "Sem recompensa automática.",
	})
	_finish_world_event(event_index, "%s escapou e sabotou a vila; está hostil e livre." % villager_name, "villager_escape_sabotage")
