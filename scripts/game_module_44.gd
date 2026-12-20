extends "res://scripts/game_module_43.gd"

const EXPEDITION_GUARDIAN_MAX_HP: int = 12
const EXPEDITION_GUARDIAN_REWARD_COUNT: int = 3

var expedition_guardian_phase: String = "idle"
var expedition_guardian_phase_timer: float = 0.0
var expedition_guardian_target: Vector2 = Vector2.ZERO
var expedition_guardian_hit_flash: float = 0.0
var expedition_guardian_pattern_index: int = 0
var expedition_guardian_perfect_dodges: int = 0


func _build_active_planetary_surface() -> void:
	super._build_active_planetary_surface()
	_restore_active_vault_state()


func _restore_active_vault_state() -> void:
	var cavern: Dictionary = planetary_expedition_cavern
	var vault: Dictionary = cavern.get("vault", {})
	if vault.is_empty():
		return
	var default_state := {"guardian_hp": EXPEDITION_GUARDIAN_MAX_HP, "guardian_defeated": false, "reward_claimed": false}
	var world_state: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {})
	var saved: Variant = world_state.get("dungeon", {})
	if saved is Dictionary and str(saved.get("id", "")) == str(vault.get("id", "")):
		default_state["guardian_hp"] = clampi(int(saved.get("guardian_hp", EXPEDITION_GUARDIAN_MAX_HP)), 0, EXPEDITION_GUARDIAN_MAX_HP)
		default_state["guardian_defeated"] = bool(saved.get("guardian_defeated", false)) or int(default_state["guardian_hp"]) <= 0
		default_state["reward_claimed"] = bool(saved.get("reward_claimed", false))
	for key in default_state:
		vault[key] = default_state[key]
	cavern["vault"] = vault
	planetary_expedition_cavern = cavern
	expedition_guardian_phase = "idle"
	expedition_guardian_phase_timer = 0.0
	expedition_guardian_target = Vector2.ZERO
	expedition_guardian_hit_flash = 0.0
	expedition_guardian_perfect_dodges = 0


func _save_active_planetary_surface() -> void:
	super._save_active_planetary_surface()
	_sync_active_vault_state()


func _sync_active_vault_state() -> void:
	var vault := _active_expedition_vault()
	if vault.is_empty() or planetary_expedition_body_id.is_empty():
		return
	var world_state: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {})
	world_state["dungeon"] = _serialize_vault_state(vault)
	planetary_expedition_worlds[planetary_expedition_body_id] = world_state


func _serialize_vault_state(vault: Dictionary) -> Dictionary:
	return {
		"id": str(vault.get("id", "")),
		"guardian_hp": clampi(int(vault.get("guardian_hp", EXPEDITION_GUARDIAN_MAX_HP)), 0, EXPEDITION_GUARDIAN_MAX_HP),
		"guardian_defeated": bool(vault.get("guardian_defeated", false)),
		"reward_claimed": bool(vault.get("reward_claimed", false)),
	}


func _serialize_planetary_expedition() -> Dictionary:
	_sync_active_vault_state()
	var payload := super._serialize_planetary_expedition()
	var rows: Array = payload.get("worlds", [])
	for row_variant in rows:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var world_state: Dictionary = planetary_expedition_worlds.get(str(row.get("body_id", "")), {})
		row["dungeon"] = world_state.get("dungeon", {}).duplicate(true)
	payload["worlds"] = rows
	return payload


func _deserialize_planetary_expedition(payload: Dictionary, saved_version: int) -> void:
	super._deserialize_planetary_expedition(payload, saved_version)
	var expedition: Variant = payload.get("planetary_expedition", {})
	if saved_version < 52:
		for body_id in EXPEDITION_SURFACE_BODIES:
			var legacy_world: Dictionary = planetary_expedition_worlds.get(body_id, {})
			legacy_world.erase("dungeon")
			planetary_expedition_worlds[body_id] = legacy_world
	if not expedition is Dictionary or not expedition.has("worlds") or not expedition["worlds"] is Array:
		_restore_active_vault_state()
		return
	for row_variant in expedition["worlds"]:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var body_id := str(row.get("body_id", ""))
		if not EXPEDITION_SURFACE_BODIES.has(body_id):
			continue
		var world_state: Dictionary = planetary_expedition_worlds.get(body_id, {})
		var dungeon: Variant = row.get("dungeon", {}) if saved_version >= 52 else {}
		if dungeon is Dictionary and not dungeon.is_empty():
			world_state["dungeon"] = dungeon.duplicate(true)
		else:
			world_state.erase("dungeon")
		planetary_expedition_worlds[body_id] = world_state
	_restore_active_vault_state()


func _advance_combat(delta: float) -> void:
	super._advance_combat(delta)
	if _in_expedition_cavern():
		_advance_expedition_guardian(delta)


func _advance_expedition_guardian(delta: float) -> void:
	expedition_guardian_hit_flash = maxf(0.0, expedition_guardian_hit_flash - delta)
	var vault := _active_expedition_vault()
	if vault.is_empty() or bool(vault.get("guardian_defeated", false)):
		return
	var guardian_position := _expedition_guardian_position(vault)
	var distance := player.global_position.distance_to(guardian_position)
	if expedition_guardian_phase == "idle":
		if distance <= TILE_SIZE * 8.0:
			expedition_guardian_pattern_index += 1
			var adapted := expedition_guardian_perfect_dodges >= 2
			var kind := "slam" if adapted else ("charge" if expedition_guardian_pattern_index % 2 == 1 else "slam")
			if adapted:
				expedition_guardian_perfect_dodges = 0
			expedition_guardian_target = player.global_position
			expedition_guardian_phase = "tell_%s" % kind
			expedition_guardian_phase_timer = 0.0
			var quick_warning := adapted or int(vault.get("guardian_hp", EXPEDITION_GUARDIAN_MAX_HP)) <= EXPEDITION_GUARDIAN_MAX_HP / 2
			expedition_guardian_phase_timer = 0.0
			status_message = ("O guardião leu suas esquivas e prepara uma onda de impacto." if adapted else "O guardião prepara %s; esquive e ataque durante a recuperação." % ("uma investida" if kind == "charge" else "uma onda de impacto"))
			if quick_warning:
				vault["quick_warning"] = true
			else:
				vault.erase("quick_warning")
		return
	expedition_guardian_phase_timer += delta
	var warning_duration := 0.56 if bool(vault.get("quick_warning", false)) else 0.82
	if expedition_guardian_phase.begins_with("tell_") and expedition_guardian_phase_timer >= warning_duration:
		expedition_guardian_phase = "charge" if expedition_guardian_phase == "tell_charge" else "slam"
		expedition_guardian_phase_timer = 0.0
		return
	if expedition_guardian_phase == "charge":
		_advance_guardian_charge(delta, guardian_position)
	elif expedition_guardian_phase == "slam" and expedition_guardian_phase_timer >= 0.18:
		if player.global_position.distance_to(guardian_position) <= TILE_SIZE * 1.55:
			_register_guardian_attack_hit(1)
		_enter_guardian_recovery()
	elif expedition_guardian_phase == "recover" and expedition_guardian_phase_timer >= 0.9:
		expedition_guardian_phase = "idle"
		expedition_guardian_phase_timer = 0.0
		vault.erase("quick_warning")


func _advance_guardian_charge(delta: float, guardian_position: Vector2) -> void:
	var direction := (expedition_guardian_target - guardian_position).normalized()
	var distance := 235.0 * delta
	var steps := maxi(1, ceili(distance / (TILE_SIZE * 0.22)))
	var vault := _active_expedition_vault()
	for _step in range(steps):
		guardian_position += direction * (distance / float(steps))
		if not is_walkable(guardian_position):
			_enter_guardian_recovery()
			return
		vault["guardian_position"] = guardian_position
		if player.global_position.distance_to(guardian_position) <= TILE_SIZE * 0.78:
			if player.is_dodging():
				expedition_guardian_perfect_dodges += 1
				status_message = "Esquiva perfeita: a investida passou."
			else:
				_register_guardian_attack_hit(2)
			_enter_guardian_recovery()
			return
	if expedition_guardian_phase_timer >= 0.55 or guardian_position.distance_to(expedition_guardian_target) <= 8.0:
		_enter_guardian_recovery()


func _register_guardian_attack_hit(damage: int) -> void:
	if player.is_dodging():
		expedition_guardian_perfect_dodges += 1
		status_message = "Esquiva perfeita: o golpe passou."
	else:
		_damage_player(damage)


func _enter_guardian_recovery() -> void:
	expedition_guardian_phase = "recover"
	expedition_guardian_phase_timer = 0.0


func _player_attack() -> void:
	if _in_expedition_cavern():
		_strike_expedition_guardian(52.0, 2 if int(inventory.get("stone_sword", 0)) > 0 else 1, false)
		return
	super._player_attack()


func _use_weapon_skill() -> void:
	if _in_expedition_cavern():
		if weapon_skill_cooldown > 0.0:
			status_message = "Habilidade da lâmina recarregando: %.1f s." % weapon_skill_cooldown
			return
		weapon_skill_cooldown = 2.8 if weapon_skill_level == 1 else 2.3
		_strike_expedition_guardian(104.0, 3 if weapon_skill_level > 1 else 2, true)
		return
	super._use_weapon_skill()


func _strike_expedition_guardian(reach: float, damage: int, skill: bool) -> void:
	var vault := _active_expedition_vault()
	if vault.is_empty() or bool(vault.get("guardian_defeated", false)):
		status_message = "A ruína está silenciosa; procure o cofre aberto."
		return
	player.play_action("stone_sword" if int(inventory.get("stone_sword", 0)) > 0 else "")
	if not skill and attack_cooldown > 0.0:
		status_message = "A lâmina ainda está se recuperando."
		return
	if not skill:
		attack_cooldown = 0.42
	if not _can_hit_expedition_guardian(reach):
		status_message = "Aproxime-se, vire para o guardião e aguarde a janela de recuperação."
		return
	if expedition_guardian_phase != "recover":
		status_message = "O guardião está protegido; espere a recuperação após o golpe."
		return
	_damage_expedition_guardian(damage)


func _can_hit_expedition_guardian(reach: float) -> bool:
	var vault := _active_expedition_vault()
	if vault.is_empty():
		return false
	var to_guardian := _expedition_guardian_position(vault) - player.global_position
	var distance := to_guardian.length()
	if distance > reach:
		return false
	if player.look_direction.normalized().dot(to_guardian.normalized()) < 0.35:
		return false
	var step_count := maxi(1, ceili(distance / (TILE_SIZE * 0.25)))
	for step_index in range(1, step_count):
		var sample := player.global_position + to_guardian * (float(step_index) / float(step_count))
		if not is_walkable(sample):
			return false
	return true


func _damage_expedition_guardian(amount: int) -> void:
	var vault := _active_expedition_vault()
	if vault.is_empty() or bool(vault.get("guardian_defeated", false)):
		return
	vault["guardian_hp"] = maxi(0, int(vault.get("guardian_hp", EXPEDITION_GUARDIAN_MAX_HP)) - amount)
	expedition_guardian_hit_flash = 0.24
	world_impact_timers[_expedition_guardian_cell(vault)] = 0.22
	if int(vault["guardian_hp"]) <= 0:
		vault["guardian_defeated"] = true
		vault["guardian_hp"] = 0
		expedition_guardian_phase = "defeated"
		status_message = "Guardião vencido. A passagem da ruína e o cofre estão abertos."
		_sync_active_vault_state()
	else:
		status_message = "Golpe certeiro no guardião (%d/%d)." % [int(vault["guardian_hp"]), EXPEDITION_GUARDIAN_MAX_HP]
	planetary_expedition_cavern["vault"] = vault
	if is_instance_valid(planetary_expedition_ui):
		planetary_expedition_ui.call("refresh")
	queue_redraw()


func _mine_cell(cell: Vector2i) -> bool:
	if _in_expedition_cavern() and _active_expedition_vault().has("guardian_cell"):
		var vault := _active_expedition_vault()
		var guardian_cell := _expedition_guardian_cell(vault)
		if not bool(vault.get("guardian_defeated", false)) and cell.distance_to(guardian_cell) <= 1:
			var to_guardian := _expedition_guardian_position(vault) - player.global_position
			if to_guardian.length() > 0.0:
				player.look_direction = to_guardian.normalized()
			_strike_expedition_guardian(70.0, 2 if int(inventory.get("stone_sword", 0)) > 0 else 1, false)
			return true
	return super._mine_cell(cell)


func is_walkable(world_position: Vector2) -> bool:
	if _in_expedition_cavern():
		var vault := _active_expedition_vault()
		if not vault.is_empty() and not bool(vault.get("guardian_defeated", false)) and _world_to_cell(world_position) == vault.get("gate_cell", Vector2i(-1, -1)):
			return false
	return super.is_walkable(world_position)


func _interact_expedition_dungeon() -> void:
	var vault := _active_expedition_vault()
	if not _in_expedition_cavern() or vault.is_empty():
		return
	if not bool(vault.get("guardian_defeated", false)):
		status_message = "A ruína segue selada. Encontre o guardião antes de abrir o cofre."
		return
	var cache_cell: Vector2i = vault.get("cache_cell", Vector2i.ZERO)
	if player.global_position.distance_to(_cell_center(cache_cell)) > TILE_SIZE * 1.8:
		status_message = "O cofre aberto está no salão da ruína."
		return
	if bool(vault.get("reward_claimed", false)):
		status_message = "O cofre da ruína já foi esvaziado."
		return
	var item_id := _expedition_guardian_reward_item()
	if item_id.is_empty():
		status_message = "O relatório deste corpo não encontrou uma assinatura para a recompensa."
		return
	inventory[item_id] = int(inventory.get(item_id, 0)) + EXPEDITION_GUARDIAN_REWARD_COUNT
	vault["reward_claimed"] = true
	planetary_expedition_cavern["vault"] = vault
	_mark_element_discovered(item_id)
	_sync_active_vault_state()
	status_message = "+%d %s · recompensa do guardião." % [EXPEDITION_GUARDIAN_REWARD_COUNT, _item_name(item_id)]
	if is_instance_valid(planetary_expedition_ui):
		planetary_expedition_ui.call("refresh")
	queue_redraw()


func _expedition_guardian_reward_item() -> String:
	var veins: Dictionary = planetary_expedition_surface.get("veins", {})
	var ids: Array = veins.keys()
	ids.sort()
	for id_variant in ids:
		var vein: Dictionary = veins[id_variant]
		var kind := str(vein.get("kind", ""))
		if periodic_element_by_id.has(kind):
			return kind
	return ""


func _in_expedition_cavern() -> bool:
	return current_layer == "expedition" and planetary_expedition_layer == "cavern"


func _active_expedition_vault() -> Dictionary:
	return planetary_expedition_cavern.get("vault", {}) if _in_expedition_cavern() or current_layer == "expedition" else {}


func _expedition_guardian_cell(vault: Dictionary) -> Vector2i:
	return vault.get("guardian_cell", Vector2i.ZERO)


func _expedition_guardian_position(vault: Dictionary) -> Vector2:
	return Vector2(vault.get("guardian_position", _cell_center(_expedition_guardian_cell(vault))))
