extends "res://tests/verify_module_45.gd"


func _verify_core_16() -> bool:
	var game: Node = await _city_test_game()
	var old_save := _read_city_test_save()
	var panel: Node = game.get("game_ui").get("_inventory_panel")
	var equipment_panel: Node = panel.get("_equipment_panel")
	var inventory: Dictionary = game.get("inventory")
	inventory["iron_plate"] = 1
	inventory["copper_wire"] = 2
	game.set("inventory", inventory)
	game.set("inventory_layout", panel.call("normalize_layout", [], inventory))
	panel.call("refresh_inventory")
	(panel.get("_recipe_buttons") as Dictionary)["craft_field_boots"].emit_signal("pressed")
	var crafted_boots := int((game.get("inventory") as Dictionary).get("field_boots", 0)) == 1 and int((game.get("inventory") as Dictionary).get("iron_plate", -1)) == 0 and int((game.get("inventory") as Dictionary).get("copper_wire", -1)) == 0
	var boots_index := _equipment_item_index(game, "field_boots")
	var boots_payload := {"source_index": boots_index}
	var drop_rules := boots_index >= 0 and bool(equipment_panel.call("_can_drop", "legs", boots_payload)) and not bool(equipment_panel.call("_can_drop", "accessory", boots_payload))
	equipment_panel.call("_drop", "legs", boots_payload)
	var boots_equipped := str((game.get("player_equipment") as Dictionary).get("legs", "")) == "field_boots" and int((game.get("inventory") as Dictionary).get("field_boots", -1)) == 0 and is_equal_approx(float(game.call("_equipment_movement_multiplier")), 1.15)
	if not _expect(crafted_boots and drop_rules and boots_equipped, "The backpack should craft boots, accept them only in the leg slot, and apply the 15% movement bonus when equipped."):
		game.queue_free()
		return false
	var inventory_after_boots: Dictionary = game.get("inventory")
	inventory_after_boots["circuit"] = 1
	inventory_after_boots["iron_plate"] = 1
	game.set("inventory", inventory_after_boots)
	game.set("inventory_layout", panel.call("normalize_layout", game.get("inventory_layout"), inventory_after_boots))
	panel.call("refresh_inventory")
	(panel.get("_recipe_buttons") as Dictionary)["craft_guard_brooch"].emit_signal("pressed")
	var brooch_index := _equipment_item_index(game, "guard_brooch")
	equipment_panel.call("_drop", "accessory", {"source_index": brooch_index})
	var crafted_brooch := int((game.get("inventory") as Dictionary).get("guard_brooch", 0)) == 0 and int((game.get("inventory") as Dictionary).get("circuit", -1)) == 0 and int((game.get("inventory") as Dictionary).get("iron_plate", -1)) == 0
	game.set("player_hp", 6)
	game.set("player_hurt_timer", 0.0)
	game.call("_damage_player", 2)
	var guard_reduction := int(game.get("player_hp")) == 5
	game.set("player_hp", 6)
	game.set("player_hurt_timer", 0.0)
	game.call("_damage_player", 1)
	var minimum_damage := int(game.get("player_hp")) == 5
	var both_equipped := str((game.get("player_equipment") as Dictionary).get("accessory", "")) == "guard_brooch" and guard_reduction and minimum_damage
	if not _expect(brooch_index >= 0 and crafted_brooch and both_equipped, "The guard brooch recipe should consume its ingredients, reduce a two-point hit to one, preserve one-point hits, and equip alongside the boots."):
		game.queue_free()
		return false
	game.set("creature_battle", {"active": true})
	equipment_panel.call("_on_slot_pressed", "legs")
	var battle_lock := str((game.get("player_equipment") as Dictionary).get("legs", "")) == "field_boots"
	game.set("creature_battle", {})
	equipment_panel.call("_on_slot_pressed", "legs")
	var boots_index_for_touch := _equipment_item_index(game, "field_boots")
	panel.set("_touch_enabled", true)
	panel.call("_on_slot_pressed", boots_index_for_touch)
	(equipment_panel.get("_slots") as Dictionary)["legs"].emit_signal("pressed")
	var touch_equip := str((game.get("player_equipment") as Dictionary).get("legs", "")) == "field_boots" and int(panel.get("_selected_slot")) == -1
	(panel.get("_recipe_buttons") as Dictionary)["craft_field_boots"].emit_signal("pressed")
	var no_free_craft := int((game.get("inventory") as Dictionary).get("field_boots", 0)) == 0 and str(game.get("status_message")).contains("precisam")
	if not _expect(battle_lock and touch_equip and no_free_craft, "Touch selection should equip the boots, equipment changes should pause during creature battles, and missing ingredients should not create items."):
		game.queue_free()
		return false
	var equipped_before_save: Dictionary = (game.get("player_equipment") as Dictionary).duplicate(true)
	game.call("_save_game")
	var save_payload: Dictionary = JSON.parse_string(str(_read_city_test_save().get("contents", "{}")))
	var save_ok: bool = int(save_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and save_payload.get("player_equipment", {}) == equipped_before_save
	game.set("player_equipment", {"legs": "", "accessory": ""})
	game.call("_load_game")
	var current_load_ok: bool = game.get("player_equipment") == equipped_before_save
	var legacy_payload: Dictionary = save_payload.duplicate(true)
	legacy_payload["save_version"] = 43
	legacy_payload.erase("player_equipment")
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(legacy_payload))
		file.close()
	game.call("_load_game")
	var legacy_load_ok: bool = game.get("player_equipment") == {"legs": "", "accessory": ""}
	_restore_city_test_save(old_save)
	game.queue_free()
	return _expect(save_ok and current_load_ok and legacy_load_ok, "Save v44 should preserve player gear, while a v43 save should load with empty equipment slots.")


func _equipment_item_index(game: Node, item_id: String) -> int:
	var layout: Array = game.get("inventory_layout")
	for index in range(layout.size()):
		if str((layout[index] as Dictionary).get("item_id", "")) == item_id:
			return index
	return -1
