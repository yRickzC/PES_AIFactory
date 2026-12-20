extends "res://scripts/game_module_47.gd"

const COERCION_ESCAPE_DAYS: int = 2
const COERCION_RELATION_PENALTY: int = 15
const COERCION_REPUTATION_PENALTY: int = 8
const COERCION_ESCAPE_REPUTATION_PENALTY: int = 10
const COERCION_CITY_DAMAGE: int = 12


func _on_mobile_action(action: String) -> void:
	if action.begins_with("npc_coerce:"):
		_coerce_villager_to_work(action.get_slice(":", 1))
		_refresh_hud()
		queue_redraw()
		return
	super._on_mobile_action(action)


func _toggle_villager_work_contract() -> void:
	var villager_id := _nearest_villager(player.global_position, TILE_SIZE * 1.6)
	if villager_id.is_empty():
		super._toggle_villager_work_contract()
		return
	var villager: Dictionary = villagers.get(villager_id, {})
	if bool(villager.get("coerced", false)):
		super._toggle_villager_work_contract()
		villager = villagers.get(villager_id, {})
		villager["coerced"] = false
		villager["coercion_strain"] = 0
		villagers[villager_id] = villager
		status_message = "%s foi dispensado; o trabalho coagido foi encerrado." % str(villager.get("name", "O morador"))
		return
	if bool(villager.get("threatened", false)):
		_coerce_villager_to_work(villager_id)
		return
	super._toggle_villager_work_contract()


func _villager_coercion_status(villager_id: String) -> String:
	if not villagers.has(villager_id):
		return ""
	var villager: Dictionary = villagers[villager_id]
	if bool(villager.get("coercion_escaped", false)):
		return "Bloqueado: este morador já escapou e não pode ser coagido novamente."
	if bool(villager.get("coerced", false)):
		return "Ativo: resistência %d/%d dias. Dispense pelo botão de trabalho para encerrar." % [int(villager.get("coercion_strain", 0)), COERCION_ESCAPE_DAYS]
	if not bool(villager.get("threatened", false)):
		return ""
	var role := str(villager.get("role", ""))
	if not ["blacksmith", "farmer"].has(role):
		return "Bloqueado: só ferreiros e fazendeiros podem ser coagidos."
	if bool(villager.get("sheltering", false)):
		return "Bloqueado: espere o morador sair do abrigo."
	var job_cell: Vector2i = villager.get("job_building_cell", Vector2i(-1, -1))
	if not _villager_job_matches_building(villager, job_cell):
		job_cell = _nearest_free_smelter(villager) if role == "blacksmith" else _nearest_free_farm_plot(villager)
	if job_cell.x < 0:
		return "Bloqueado: construa um posto livre perto do local de trabalho do morador."
	return "Pronto: -15 relação, -8 reputação. Após 2 dias, fuga: -10 reputação e -12 integridade da vila."


func _villager_work_contract_status(villager_id: String) -> String:
	if villagers.has(villager_id) and bool(villagers[villager_id].get("coerced", false)):
		return "Trabalho coercivo · resistência %d/%d dias; produção durante o expediente." % [int(villagers[villager_id].get("coercion_strain", 0)), COERCION_ESCAPE_DAYS]
	return super._villager_work_contract_status(villager_id)


func _coerce_villager_to_work(villager_id: String) -> void:
	var coercion_status := _villager_coercion_status(villager_id)
	if not coercion_status.begins_with("Pronto:"):
		status_message = coercion_status if not coercion_status.is_empty() else "Intimide um ferreiro ou fazendeiro para abrir a rota coerciva."
		return
	var villager: Dictionary = villagers[villager_id]
	var role := str(villager.get("role", ""))
	var job_cell: Vector2i = villager.get("job_building_cell", Vector2i(-1, -1))
	if not _villager_job_matches_building(villager, job_cell):
		job_cell = _nearest_free_smelter(villager) if role == "blacksmith" else _nearest_free_farm_plot(villager)
	if job_cell.x < 0:
		status_message = "Não há posto livre compatível para o trabalho coagido."
		return
	villager["job_building_cell"] = job_cell
	villager["coerced"] = true
	villager["coercion_strain"] = 0
	villager["coercion_escaped"] = false
	villager["relationship"] = clampi(int(villager.get("relationship", 0)) - COERCION_RELATION_PENALTY, -100, 100)
	villager["request_state"] = "abandoned" if ["available", "accepted"].has(str(villager.get("request_state", ""))) else str(villager.get("request_state", "complete"))
	if _village_phase_for_clock(world_clock) == "work":
		villager["routine_phase"] = "work"
		villager["target_position"] = _villager_job_target(villager, job_cell)
		villager["routine_state"] = "walking"
	village_reputation = clampi(village_reputation - COERCION_REPUTATION_PENALTY, -100, 100)
	villagers[villager_id] = villager
	status_message = "%s foi coagido a trabalhar: relação -15, reputação -8. Após dois dias de resistência, ele fugirá e sabotará a vila." % str(villager.get("name", "O morador"))


func _villager_meets_work_requirements(villager: Dictionary) -> bool:
	if bool(villager.get("coerced", false)):
		return not bool(villager.get("coercion_escaped", false)) and not bool(villager.get("sheltering", false))
	return super._villager_meets_work_requirements(villager)


func _advance_village(delta: float) -> void:
	var previous_day := world_day_count
	super._advance_village(delta)
	for villager_id in villagers.keys():
		var villager: Dictionary = villagers[villager_id]
		if bool(villager.get("coerced", false)):
			var elapsed_days := maxi(0, world_day_count - previous_day)
			villager["coercion_strain"] = mini(COERCION_ESCAPE_DAYS, int(villager.get("coercion_strain", 0)) + elapsed_days)
			if int(villager["coercion_strain"]) >= COERCION_ESCAPE_DAYS:
				_escape_coerced_villager(villager_id, villager)
				continue
			villagers[villager_id] = villager
		elif bool(villager.get("coercion_escaped", false)):
			_advance_escaped_villager(delta, villager_id, villager)


func _escape_coerced_villager(villager_id: String, villager: Dictionary) -> void:
	var position: Vector2 = villager.get("position", Vector2.ZERO)
	var direction := position - _cell_center(village_center)
	if direction.length_squared() < 1.0:
		direction = Vector2.RIGHT
	var target := position + direction.normalized() * TILE_SIZE * 12.0
	var world_edge := float(WORLD_SIZE - 1) * TILE_SIZE
	target = Vector2(clampf(target.x, 0.0, world_edge), clampf(target.y, 0.0, world_edge))
	villager["coerced"] = false
	villager["coercion_escaped"] = true
	villager["coercion_strain"] = COERCION_ESCAPE_DAYS
	villager["job_building_cell"] = Vector2i(-1, -1)
	villager["city_resident"] = false
	villager["hostile"] = true
	villager["target_position"] = target
	villager["coercion_escape_target"] = target
	villager["routine_state"] = "fleeing"
	village_reputation = clampi(village_reputation - COERCION_ESCAPE_REPUTATION_PENALTY, -100, 100)
	city_integrity = maxi(0, city_integrity - COERCION_CITY_DAMAGE)
	for cell_variant in city_buildings.keys():
		var cell: Vector2i = cell_variant
		var home: Dictionary = city_buildings[cell]
		if str(home.get("resident_id", "")) == villager_id:
			home["resident_id"] = ""
			home["vacant_since_day"] = world_day_count
			city_buildings[cell] = home
	villagers[villager_id] = villager
	status_message = "%s escapou e sabotou a vila: reputação -10, integridade -12. Não poderá ser coagido novamente." % str(villager.get("name", "O morador"))


func _advance_escaped_villager(delta: float, villager_id: String, villager: Dictionary) -> void:
	var target: Vector2 = villager.get("coercion_escape_target", villager.get("target_position", villager.get("position", Vector2.ZERO)))
	var position: Vector2 = villager.get("position", target)
	villager["target_position"] = target
	villager["position"] = position.move_toward(target, 58.0 * delta)
	villager["routine_state"] = "fleeing"
	villagers[villager_id] = villager
