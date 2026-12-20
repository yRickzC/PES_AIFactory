extends RefCounted

const Weapons = preload("res://scripts/player_weapon_catalog.gd")
const HAMMER_SKILL_COOLDOWN := 3.4
const HAMMER_SKILL_RADIUS := 62.0
const HAMMER_SKILL_DAMAGE := 4
const HAMMER_KNOCKBACK := 76.0


static func use_hammer_skill(game: Node) -> void:
	if float(game.get("weapon_skill_cooldown")) > 0.0:
		game.set("status_message", "Impacto pesado recarregando: %.1f s." % float(game.get("weapon_skill_cooldown")))
		return
	game.set("weapon_skill_cooldown", HAMMER_SKILL_COOLDOWN)
	var player: Node2D = game.get("player")
	player.play_action(Weapons.HAMMER)
	if str(game.get("current_layer")) == "cave":
		_strike_cave_guardian(game)
	elif str(game.get("current_layer")) == "expedition" and bool(game.call("_in_expedition_cavern")):
		_strike_expedition_guardian(game)
	else:
		_strike_wildlife(game)
	game.call("queue_redraw")


static func _strike_cave_guardian(game: Node) -> void:
	if bool(game.get("boss_defeated")) or not _can_reach_cave_guardian(game):
		game.set("status_message", "A pancada precisa de um inimigo ao alcance.")
		return
	var damage := HAMMER_SKILL_DAMAGE + int(game.get("melee_damage_bonus"))
	game.call("_damage_boss", damage)
	if not bool(game.get("boss_defeated")):
		game.set("status_message", "Martelo atinge o Guardião com impacto pesado (%d de dano)." % damage)


static func _can_reach_cave_guardian(game: Node) -> bool:
	var player: Node2D = game.get("player")
	var boss_position: Vector2 = game.get("boss_position")
	var distance := player.global_position.distance_to(boss_position)
	if distance > HAMMER_SKILL_RADIUS:
		return false
	var steps := maxi(1, ceili(distance / 8.0))
	for index in range(1, steps):
		var sample := player.global_position.lerp(boss_position, float(index) / float(steps))
		var cell: Vector2i = game.call("_world_to_cell", sample)
		if bool(game.call("_is_cave_wall", cell)):
			return false
	return true


static func _strike_expedition_guardian(game: Node) -> void:
	var vault: Dictionary = game.call("_active_expedition_vault")
	if vault.is_empty() or bool(vault.get("guardian_defeated", false)):
		game.set("status_message", "A ruína está silenciosa; procure o cofre aberto.")
		return
	var player: Node2D = game.get("player")
	var guardian_position: Vector2 = game.call("_expedition_guardian_position", vault)
	if player.global_position.distance_to(guardian_position) > HAMMER_SKILL_RADIUS:
		game.set("status_message", "Aproxime-se do guardião para acertar a pancada pesada.")
		return
	player.look_direction = (guardian_position - player.global_position).normalized()
	game.call("_strike_expedition_guardian", HAMMER_SKILL_RADIUS, HAMMER_SKILL_DAMAGE + int(game.get("melee_damage_bonus")), true)
	player.play_action(Weapons.HAMMER)


static func _strike_wildlife(game: Node) -> void:
	if bool((game.get("creature_battle") as Dictionary).get("active", false)):
		game.set("status_message", "Deixe seu companheiro lutar antes de usar o martelo.")
		return
	var original_layer := str(game.get("current_layer"))
	var context: Dictionary = {}
	if original_layer == "expedition":
		context = game.call("_begin_expedition_fauna_context")
	var player: Node2D = game.get("player")
	var wildlife: Dictionary = game.get("wild_creatures")
	var hit_count := 0
	var bonus := int(game.get("melee_damage_bonus"))
	for creature_id_variant in wildlife.keys():
		var creature_id := str(creature_id_variant)
		var creature: Dictionary = wildlife[creature_id]
		var position: Vector2 = creature.get("position", Vector2.ZERO)
		var offset := position - player.global_position
		var health := int(creature.get("health", 0))
		if health <= 0 or offset.length() > HAMMER_SKILL_RADIUS:
			continue
		health = maxi(0, health - HAMMER_SKILL_DAMAGE - bonus)
		creature["health"] = health
		creature["hit_timer"] = 0.24
		creature["state"] = "exhausted" if health <= 0 else ("hunting" if str(creature.get("template", "")) == "stalker" else "fleeing")
		creature["target_position"] = position + (offset.normalized() * HAMMER_KNOCKBACK)
		if health <= 0:
			creature["recovery_timer"] = 30.0
		wildlife[creature_id] = creature
		hit_count += 1
	game.set("wild_creatures", wildlife)
	if original_layer == "expedition":
		game.call("_end_expedition_fauna_context", context)
		var expedition_ui: Variant = game.get("planetary_expedition_ui")
		if is_instance_valid(expedition_ui):
			expedition_ui.call("refresh")
	if hit_count == 0:
		game.set("status_message", "Nenhuma criatura ao alcance do impacto.")
	else:
		game.set("status_message", "Impacto circular acertou %d criatura(s) e as afastou." % hit_count)
