extends "res://tests/verify_module_55.gd"

const ExpeditionCavernGenerator = preload("res://scripts/planetary_expedition_cavern.gd")


func _verify_core_26() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("world_seed", 58085)
	game.set("planetary_expedition_body_id", "moon_orbit")
	game.set("surveyed_body_ids", {"moon_orbit": true})
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "moon_orbit")
	game.set("ship_modules", _expedition_test_modules(true))
	game.set("ship_fuel", 10000)
	game.set("planetary_expedition_active", true)
	game.set("planetary_expedition_return_reserved", true)
	game.call("_build_active_planetary_surface")
	game.set("current_layer", "expedition")
	game.set("planetary_expedition_layer", "cavern")
	var cavern: Dictionary = game.get("planetary_expedition_cavern")
	var vault: Dictionary = cavern.get("vault", {})
	var generator = ExpeditionCavernGenerator.new()
	var repeated := generator.generate(58085, "moon_orbit", game.get("planetary_expedition_surface"), 80)
	var same_vault: bool = not vault.is_empty() and vault.get("center") == repeated.get("vault", {}).get("center") and vault.get("gate_cell") == repeated.get("vault", {}).get("gate_cell") and str(vault.get("id", "")) == str(repeated.get("vault", {}).get("id", ""))
	var gate: Vector2i = vault.get("gate_cell", Vector2i(-1, -1))
	var cache: Vector2i = vault.get("cache_cell", Vector2i(-1, -1))
	var locked_gate: bool = not bool(game.call("is_walkable", game.call("_cell_center", gate)))
	var sealed_vault := not _expedition_vault_target_reachable(cavern, cavern.get("spawn", Vector2i.ZERO), cache, gate)
	var opened_vault := _expedition_vault_target_reachable(cavern, cavern.get("spawn", Vector2i.ZERO), cache, Vector2i(-1, -1))

	var inventory: Dictionary = game.get("inventory")
	inventory["stone_sword"] = 1
	game.set("inventory", inventory)
	var guardian_cell: Vector2i = vault.get("guardian_cell", Vector2i.ZERO)
	var guardian_position: Vector2 = game.call("_cell_center", guardian_cell)
	var player: Node2D = game.get_node("Player")
	player.position = guardian_position - Vector2(TILE_SIZE, 0.0)
	player.set("look_direction", Vector2.RIGHT)
	vault["guardian_hp"] = 4
	cavern["vault"] = vault
	game.set("planetary_expedition_cavern", cavern)
	game.set("expedition_guardian_phase", "idle")
	game.set("expedition_guardian_perfect_dodges", 2)
	game.call("_advance_expedition_guardian", 0.01)
	var adapted_guardian := str(game.get("expedition_guardian_phase")) == "tell_slam" and int(game.get("expedition_guardian_perfect_dodges")) == 0 and bool(vault.get("quick_warning", false)) and str(game.get("status_message")).contains("leu suas esquivas")
	game.call("_player_attack")
	var protected_window: bool = int(game.get("planetary_expedition_cavern").get("vault", {}).get("guardian_hp", -1)) == 4
	game.set("attack_cooldown", 0.0)
	game.set("expedition_guardian_phase", "recover")
	var active_vault: Dictionary = game.get("planetary_expedition_cavern").get("vault", {})
	active_vault["guardian_hp"] = 2
	game.call("_player_attack")
	var defeated: bool = bool(game.get("planetary_expedition_cavern").get("vault", {}).get("guardian_defeated", false)) and bool(game.call("is_walkable", game.call("_cell_center", gate)))

	var item_id := str(game.call("_expedition_guardian_reward_item"))
	player.position = game.call("_cell_center", cache)
	var inventory_before := int((game.get("inventory") as Dictionary).get(item_id, 0))
	game.call("_interact_expedition_dungeon")
	var reward_given: bool = not item_id.is_empty() and int((game.get("inventory") as Dictionary).get(item_id, 0)) == inventory_before + 3 and bool(game.get("planetary_expedition_cavern").get("vault", {}).get("reward_claimed", false))
	game.call("_interact_expedition_dungeon")
	var reward_once: bool = int((game.get("inventory") as Dictionary).get(item_id, 0)) == inventory_before + 3
	var saved: Dictionary = game.call("_serialize_planetary_expedition")
	var saved_dungeon: Dictionary = {}
	for row_variant in saved.get("worlds", []):
		if row_variant is Dictionary and str(row_variant.get("body_id", "")) == "moon_orbit":
			saved_dungeon = row_variant.get("dungeon", {})
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "moon_orbit")
	game.set("ship_modules", _expedition_test_modules(true))
	game.set("ship_fuel", 100)
	game.call("_deserialize_planetary_expedition", {"save_version": 52, "planetary_expedition": saved}, 52)
	var loaded_cavern: Dictionary = game.get("planetary_expedition_cavern")
	var loaded_vault: Dictionary = loaded_cavern.get("vault", {})
	var loaded_gate: bool = bool(game.call("is_walkable", game.call("_cell_center", gate)))
	var loaded_active: bool = bool(game.get("planetary_expedition_active"))
	var loaded_defeated: bool = bool(loaded_vault.get("guardian_defeated", false))
	var loaded_reward: bool = bool(loaded_vault.get("reward_claimed", false))
	var loaded_ok: bool = loaded_active and loaded_defeated and loaded_reward and loaded_gate

	var legacy := saved.duplicate(true)
	legacy["layer"] = "cavern"
	for row_variant in legacy.get("worlds", []):
		if row_variant is Dictionary:
			row_variant.erase("dungeon")
	game.call("_deserialize_planetary_expedition", {"save_version": 51, "planetary_expedition": legacy}, 51)
	var migrated_v51: Dictionary = game.get("planetary_expedition_cavern").get("vault", {})
	var migration_ok: bool = int(migrated_v51.get("guardian_hp", -1)) == 12 and not bool(migrated_v51.get("guardian_defeated", true)) and not bool(migrated_v51.get("reward_claimed", true))
	game.queue_free()
	return _expect(same_vault and locked_gate and sealed_vault and opened_vault and adapted_guardian and protected_window and defeated and reward_given and reward_once and saved_dungeon.get("guardian_defeated", false) and loaded_ok and migration_ok, "Update 0.85/0.95: seed=%s locked=%s sealed=%s open=%s adapted=%s protected=%s defeated=%s reward=%s once=%s saved=%s loaded=%s(active=%s defeated=%s reward=%s gate=%s) migrated=%s." % [same_vault, locked_gate, sealed_vault, opened_vault, adapted_guardian, protected_window, defeated, reward_given, reward_once, saved_dungeon.get("guardian_defeated", false), loaded_ok, loaded_active, loaded_defeated, loaded_reward, loaded_gate, migration_ok])


func _expedition_vault_target_reachable(cavern: Dictionary, start: Vector2i, target: Vector2i, blocked: Vector2i) -> bool:
	var terrain: Dictionary = cavern.get("terrain", {})
	var size := int(cavern.get("size", 0))
	var queue: Array[Vector2i] = [start]
	var visited: Dictionary = {start: true}
	var directions: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
	var head := 0
	while head < queue.size():
		var cell := queue[head]
		head += 1
		if cell == target:
			return true
		for direction in directions:
			var next := cell + direction
			if next == blocked or next.x < 0 or next.y < 0 or next.x >= size or next.y >= size or visited.has(next) or int(terrain.get(next, 2)) != 0:
				continue
			visited[next] = true
			queue.append(next)
	return false
