extends "res://tests/verify_module_62.gd"

const WeaponCatalog = preload("res://scripts/player_weapon_catalog.gd")
const WeaponCombat = preload("res://scripts/player_weapon_combat.gd")
const TestPixelItemArt = preload("res://scripts/pixel_item_art.gd")
const TestPixelToolArt = preload("res://scripts/pixel_tool_art.gd")


func _verify_core_33() -> bool:
	var old_save := _read_city_test_save()
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var ui: Node = game.get("game_ui")
	ui.call("toggle_inventory")
	var panel: Control = ui.get("_inventory_panel")
	var recipe_book: RefCounted = panel.get("_recipe_book")
	var buttons: Dictionary = panel.get("_recipe_buttons")
	var inventory: Dictionary = game.get("inventory")
	inventory["wood"] = 1
	inventory["stone"] = 3
	game.set("inventory", inventory)
	panel.call("refresh_inventory")
	(buttons["craft_hammer"] as Button).emit_signal("pressed")
	inventory = game.get("inventory")
	var crafted := int(inventory.get("stone_hammer", 0)) == 1 and int(inventory.get("wood", -1)) == 0 and int(inventory.get("stone", -1)) == 0
	inventory["stone_sword"] = 1
	game.set("inventory", inventory)
	game.set("inventory_layout", [{"item_id": "stone_sword", "count": 1}, {"item_id": "stone_hammer", "count": 1}])
	game.set("selected_hotbar_index", 1)
	var player: Node2D = game.get("player")
	player.look_direction = Vector2.RIGHT
	game.set("melee_damage_bonus", 0)
	game.set("current_layer", "surface")
	var first_position := player.global_position + Vector2(24.0, 0.0)
	var second_position := player.global_position + Vector2(48.0, 0.0)
	game.set("wild_creatures", {
		"hammer_first": {"position": first_position, "health": 10, "max_health": 10, "template": "grazer", "state": "idle", "target_position": first_position},
		"hammer_second": {"position": second_position, "health": 12, "max_health": 12, "template": "grazer", "state": "idle", "target_position": second_position},
	})
	game.set("attack_cooldown", 0.0)
	game.call("_attack_nearest_wild_creature")
	var wildlife: Dictionary = game.get("wild_creatures")
	var basic_attack := int(wildlife["hammer_first"].get("health", 0)) == 7
	game.set("weapon_skill_cooldown", 0.0)
	WeaponCombat.use_hammer_skill(game)
	wildlife = game.get("wild_creatures")
	var area_skill := int(wildlife["hammer_first"].get("health", 0)) == 3 and int(wildlife["hammer_second"].get("health", 0)) == 8
	var knockback := Vector2(wildlife["hammer_first"].get("target_position", Vector2.ZERO)).distance_to(first_position) >= 70.0
	var selected := WeaponCatalog.equipped_weapon(game) == WeaponCatalog.HAMMER and bool(game.call("_hammer_skill_available"))
	var hammer_art := TestPixelItemArt.texture_for(WeaponCatalog.HAMMER) != null and TestPixelToolArt.texture_for(WeaponCatalog.HAMMER) != null
	game.set("current_layer", "cave")
	game.set("boss_position", player.global_position + Vector2(20.0, 0.0))
	game.set("boss_state", "idle")
	game.set("boss_state_timer", 0.0)
	game.set("boss_hp", BOSS_MAX_HP)
	game.set("boss_defeated", false)
	game.set("successful_player_dodges", 2)
	game.call("_advance_boss", 0.016)
	var adapted_boss := str(game.get("boss_attack_kind")) == "slam" and int(game.get("successful_player_dodges")) == 0 and str(game.get("status_message")).contains("leu suas esquivas")
	player.set("dodge_remaining", 0.3)
	game.set("boss_state", "slam")
	game.set("boss_state_timer", 0.2)
	var full_health := int(game.get("player_hp"))
	game.set("player_hp", full_health)
	game.call("_advance_boss", 0.02)
	var dodgeable: bool = int(game.get("player_hp")) == full_health and str(game.get("boss_state")) == "recover"
	game.call("_save_game")
	var file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.READ)
	var payload: Variant = JSON.parse_string(file.get_as_text()) if file != null else null
	if file != null:
		file.close()
	var saved := payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int((payload.get("inventory", {}) as Dictionary).get("stone_hammer", 0)) == 1
	if payload is Dictionary:
		var old_inventory: Dictionary = payload.get("inventory", {})
		old_inventory.erase("stone_hammer")
		payload["inventory"] = old_inventory
		payload["save_version"] = 57
		var legacy_file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.WRITE)
		if legacy_file != null:
			legacy_file.store_string(JSON.stringify(payload))
			legacy_file.close()
		game.call("_load_game")
		var loaded_inventory: Dictionary = game.get("inventory")
		saved = saved and loaded_inventory.has("stone_hammer") and int(loaded_inventory.get("stone_hammer", -1)) == 0
	_restore_city_test_save(old_save)
	game.queue_free()
	await process_frame
	return _expect(crafted and basic_attack and area_skill and knockback and selected and hammer_art and adapted_boss and dodgeable and saved, "Update 0.95 should craft and equip a distinct hammer, support its heavy attack and circular skill, preserve dodgeable boss adaptation, and migrate v57 to v58 (crafted=%s basic=%s area=%s knockback=%s selected=%s art=%s adapted=%s dodgeable=%s save=%s)." % [crafted, basic_attack, area_skill, knockback, selected, hammer_art, adapted_boss, dodgeable, saved])
