extends "res://scripts/game_module_26.gd"

const SCOUT_RUMOR_CREDIT_REWARD := 8
const SCOUT_RUMOR_REPUTATION_REWARD := 5
const SCOUT_RUMOR_RELATION_REWARD := 10


func _scout_villager_id() -> String:
	for villager_id_variant in villagers:
		var villager: Dictionary = villagers[villager_id_variant]
		if str(villager.get("role", "")) == "scout":
			return str(villager_id_variant)
	return ""


func _interact_villager() -> void:
	var villager_id := _nearest_villager(player.global_position, TILE_SIZE * 1.6)
	if villager_id.is_empty():
		super._interact_villager()
		return
	var villager: Dictionary = villagers[villager_id]
	if str(villager.get("role", "")) != "scout" or str(villager.get("request_state", "")) != "complete":
		super._interact_villager()
		return
	if bool(villager.get("hostile", false)):
		status_message = "%s não confia em você; a intimidação fechou esta relação." % str(villager.get("name", "O explorador"))
		_refresh_hud()
		return
	match scout_rumor_state:
		"available":
			scout_rumor_state = "accepted"
			status_message = "Rumor aceito. Derrote o guardião e volte ao explorador."
		"accepted":
			if boss_defeated:
				_complete_scout_rumor(villager_id, villager)
			else:
				status_message = "Derrote o guardião e volte ao explorador."
		"complete":
			status_message = "O explorador já pagou pelo relatório da dungeon."
		_:
			scout_rumor_state = "available"
			status_message = "O explorador tem rastros para verificar. Pressione E para ouvir o rumor."
	villagers[villager_id] = villager
	_refresh_hud()


func _scout_rumor_objective_text(compact: bool = false) -> String:
	if scout_rumor_state == "available":
		var scout_id := _scout_villager_id()
		var nearby_id := _nearest_villager(player.global_position, TILE_SIZE * 2.1)
		var scout: Dictionary = villagers.get(scout_id, {})
		if scout_id == nearby_id and str(scout.get("request_state", "")) == "complete" and not bool(scout.get("hostile", false)):
			return "E: ouvir rumor" if compact else "E: converse com o explorador para ouvir o rumor."
		return ""
	if scout_rumor_state != "accepted":
		return ""
	if boss_defeated:
		return "Volte ao explorador para registrar a dungeon."
	var delta := dungeon_center - village_center
	var direction := "norte" if abs(delta.y) >= abs(delta.x) and delta.y < 0 else "sul" if abs(delta.y) >= abs(delta.x) else "leste" if delta.x > 0 else "oeste"
	var distance := maxi(1, roundi(Vector2(delta).length()))
	if compact:
		return "Pista: ~%d %s" % [distance, direction]
	return "Pista: dungeon de %s, ~%d tiles a %s." % [_biome_name_at_cell(dungeon_center), distance, direction]


func _complete_scout_rumor(villager_id: String, villager: Dictionary) -> void:
	scout_rumor_state = "complete"
	inventory["credits"] = int(inventory.get("credits", 0)) + SCOUT_RUMOR_CREDIT_REWARD
	village_reputation = clampi(village_reputation + SCOUT_RUMOR_REPUTATION_REWARD, -100, 100)
	villager["relationship"] = clampi(int(villager.get("relationship", 0)) + SCOUT_RUMOR_RELATION_REWARD, -100, 100)
	villagers[villager_id] = villager
	status_message = "Relatório confirmado: +%d créditos, +%d reputação e +%d relação." % [SCOUT_RUMOR_CREDIT_REWARD, SCOUT_RUMOR_REPUTATION_REWARD, SCOUT_RUMOR_RELATION_REWARD]
