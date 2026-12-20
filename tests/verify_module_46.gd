extends "res://tests/verify_module_45.gd"

const GearArt = preload("res://scripts/equipment_item_art.gd")


func _verify_core_16() -> bool:
	var game: Node = await _city_test_game()
	var old_save := _read_city_test_save()
	var panel: Node = game.get("game_ui").get("_inventory_panel")
	var equipment_panel: Node = panel.get("_equipment_panel")
	var slots: Dictionary = equipment_panel.get("_slots")
	var recipe_buttons: Dictionary = panel.get("_recipe_buttons")
	var inventory: Dictionary = game.get("inventory")
	inventory["iron_plate"] = 1
	inventory["copper_wire"] = 2
	game.set("inventory", inventory)
	game.set("inventory_layout", panel.call("normalize_layout", [], inventory))
	panel.call("refresh_inventory")
	(recipe_buttons["craft_field_boots"] as Button).emit_signal("pressed")
	var boots_index := _equipment_item_index(game, "field_boots")
	var boot_rules := boots_index >= 0 and bool(equipment_panel.call("_can_drop", "legs", {"source_index": boots_index})) and not bool(equipment_panel.call("_can_drop", "accessory_1", {"source_index": boots_index}))
	equipment_panel.call("_drop", "legs", {"source_index": boots_index})
	var boot_craft_ok := int((game.get("inventory") as Dictionary).get("field_boots", 0)) == 0 and is_equal_approx(float(game.call("_equipment_movement_multiplier")), 1.15)
	var starter_ok := _expect(boot_rules and boot_craft_ok, "Boots should craft, equip only in legs and raise player speed by 15%.")
	if not starter_ok:
		game.queue_free()
		return false
	inventory = game.get("inventory")
	inventory["circuit"] = 1
	inventory["iron_plate"] = 1
	game.set("inventory", inventory)
	game.set("inventory_layout", panel.call("normalize_layout", game.get("inventory_layout"), inventory))
	panel.call("refresh_inventory")
	(recipe_buttons["craft_guard_brooch"] as Button).emit_signal("pressed")
	var brooch_index := _equipment_item_index(game, "guard_brooch")
	equipment_panel.call("_drop", "accessory_1", {"source_index": brooch_index})
	game.set("player_hp", 6)
	game.set("player_hurt_timer", 0.0)
	game.call("_damage_player", 2)
	var brooch_ok := int(game.get("player_hp")) == 5 and str((game.get("player_equipment") as Dictionary).get("accessory_1", "")) == "guard_brooch"
	game.set("creature_battle", {"active": true})
	equipment_panel.call("_on_slot_pressed", "legs")
	var battle_lock := str((game.get("player_equipment") as Dictionary).get("legs", "")) == "field_boots"
	game.set("creature_battle", {})
	panel.set("_touch_enabled", true)
	equipment_panel.call("_on_slot_pressed", "legs")
	boots_index = _equipment_item_index(game, "field_boots")
	panel.call("_on_slot_pressed", boots_index)
	slots["legs"].emit_signal("pressed")
	var touch_equip := str((game.get("player_equipment") as Dictionary).get("legs", "")) == "field_boots" and int(panel.get("_selected_slot")) == -1
	(recipe_buttons["craft_field_boots"] as Button).emit_signal("pressed")
	var no_free_craft := int((game.get("inventory") as Dictionary).get("field_boots", 0)) == 0 and str(game.get("status_message")).contains("Faltam")
	if not _expect(brooch_ok and battle_lock and touch_equip and no_free_craft, "The brooch should mitigate damage, equipment should lock during battles, and touch should equip boots without free crafting."):
		game.queue_free()
		return false
	inventory = game.get("inventory")
	inventory["copper_plate"] = 8
	inventory["iron_plate"] = 9
	inventory["copper_wire"] = 5
	inventory["circuit"] = 2
	inventory["steel_plate"] = 1
	inventory["stone"] = 1
	game.set("inventory", inventory)
	game.set("inventory_layout", panel.call("normalize_layout", game.get("inventory_layout"), inventory))
	panel.call("refresh_inventory")
	for action in ["craft_copper_cap", "craft_iron_helmet", "craft_copper_cuirass", "craft_iron_vest", "craft_copper_greaves", "craft_iron_greaves", "craft_impulse_charm", "craft_runner_charm", "craft_prospector_charm"]:
		(recipe_buttons[action] as Button).emit_signal("pressed")
	panel.call("refresh_inventory")
	var head_slot: Button = slots.get("head")
	var catalog_ok := slots.size() == 6 and str(head_slot.text).contains("Cabeça") and head_slot.get_theme_color("font_color") == Color("294333") and recipe_buttons.has("craft_copper_cap") and recipe_buttons.has("craft_iron_helmet") and recipe_buttons.has("craft_copper_cuirass") and recipe_buttons.has("craft_iron_vest") and recipe_buttons.has("craft_copper_greaves") and recipe_buttons.has("craft_iron_greaves") and recipe_buttons.has("craft_impulse_charm") and recipe_buttons.has("craft_runner_charm") and recipe_buttons.has("craft_prospector_charm")
	var cap_index := _equipment_item_index(game, "copper_cap")
	var vest_index := _equipment_item_index(game, "iron_vest")
	var runner_index := _equipment_item_index(game, "runner_charm")
	var prospector_index := _equipment_item_index(game, "prospector_charm")
	var cap_rules := cap_index >= 0 and bool(equipment_panel.call("_can_drop", "head", {"source_index": cap_index})) and not bool(equipment_panel.call("_can_drop", "legs", {"source_index": cap_index}))
	equipment_panel.call("_drop", "head", {"source_index": cap_index})
	equipment_panel.call("_drop", "chest", {"source_index": vest_index})
	equipment_panel.call("_drop", "accessory_1", {"source_index": runner_index})
	var swap_returned_brooch := int((game.get("inventory") as Dictionary).get("guard_brooch", 0)) == 1
	var returned_brooch_index := _equipment_item_index(game, "guard_brooch")
	equipment_panel.call("_drop", "accessory_2", {"source_index": returned_brooch_index})
	prospector_index = _equipment_item_index(game, "prospector_charm")
	equipment_panel.call("_drop", "accessory_3", {"source_index": prospector_index})
	var equipped: Dictionary = game.get("player_equipment")
	var slots_ok := str(equipped.get("head", "")) == "copper_cap" and str(equipped.get("chest", "")) == "iron_vest" and str(equipped.get("accessory_1", "")) == "runner_charm" and str(equipped.get("accessory_2", "")) == "guard_brooch" and str(equipped.get("accessory_3", "")) == "prospector_charm"
	var stats_ok := int(game.call("_equipment_defense")) == 3 and is_equal_approx(float(game.call("_equipment_movement_multiplier")), 1.25) and is_equal_approx(float(game.call("_equipment_mining_reach_bonus")), 1.0)
	inventory = game.get("inventory")
	inventory["runner_charm"] = int(inventory.get("runner_charm", 0)) + 1
	game.set("inventory", inventory)
	game.set("inventory_layout", panel.call("normalize_layout", game.get("inventory_layout"), inventory))
	panel.call("refresh_inventory")
	var duplicate_index := _equipment_item_index(game, "runner_charm")
	var duplicate_rejected := duplicate_index >= 0 and not bool(equipment_panel.call("_can_drop", "accessory_3", {"source_index": duplicate_index}))
	var iron_helmet_index := _equipment_item_index(game, "iron_helmet")
	var copper_cuirass_index := _equipment_item_index(game, "copper_cuirass")
	var copper_greaves_index := _equipment_item_index(game, "copper_greaves")
	var iron_greaves_index := _equipment_item_index(game, "iron_greaves")
	var tier_items_ready := iron_helmet_index >= 0 and copper_cuirass_index >= 0 and copper_greaves_index >= 0 and iron_greaves_index >= 0
	var tier_slots_ok := tier_items_ready and bool(equipment_panel.call("_can_drop", "head", {"source_index": iron_helmet_index})) and bool(equipment_panel.call("_can_drop", "chest", {"source_index": copper_cuirass_index})) and bool(equipment_panel.call("_can_drop", "legs", {"source_index": copper_greaves_index})) and not bool(equipment_panel.call("_can_drop", "head", {"source_index": copper_cuirass_index}))
	if tier_slots_ok:
		equipment_panel.call("_drop", "head", {"source_index": iron_helmet_index})
		equipment_panel.call("_drop", "chest", {"source_index": copper_cuirass_index})
		equipment_panel.call("_drop", "legs", {"source_index": copper_greaves_index})
		iron_greaves_index = _equipment_item_index(game, "iron_greaves")
		equipment_panel.call("_drop", "legs", {"source_index": iron_greaves_index})
	var upgraded_loadout := (game.get("player_equipment") as Dictionary)
	var upgrade_ok := tier_slots_ok and str(upgraded_loadout.get("head", "")) == "iron_helmet" and str(upgraded_loadout.get("chest", "")) == "copper_cuirass" and str(upgraded_loadout.get("legs", "")) == "iron_greaves" and int(game.call("_equipment_defense")) == 5 and int((game.get("inventory") as Dictionary).get("field_boots", 0)) == 1 and int((game.get("inventory") as Dictionary).get("copper_greaves", 0)) == 1
	var impulse_index := _equipment_item_index(game, "impulse_charm")
	var impulse_ready := impulse_index >= 0 and bool(equipment_panel.call("_can_drop", "accessory_3", {"source_index": impulse_index}))
	if impulse_ready:
		equipment_panel.call("_drop", "accessory_3", {"source_index": impulse_index})
	var player: Node = game.get_node("Player")
	player.set("dodge_cooldown", 0.0)
	player.set("dodge_remaining", 0.0)
	var impulse_dodge_ok := impulse_ready and str((game.get("player_equipment") as Dictionary).get("accessory_3", "")) == "impulse_charm" and bool(game.call("_try_player_dodge")) and is_equal_approx(float(player.get("dodge_cooldown")), 1.05 * 0.65)
	equipment_panel.call("_on_slot_pressed", "accessory_3")
	player.set("dodge_cooldown", 0.0)
	player.set("dodge_remaining", 0.0)
	var base_dodge_ok := bool(game.call("_try_player_dodge")) and is_equal_approx(float(player.get("dodge_cooldown")), 1.05)
	var impulse_index_again := _equipment_item_index(game, "impulse_charm")
	if impulse_index_again >= 0:
		equipment_panel.call("_drop", "accessory_3", {"source_index": impulse_index_again})
	var full_layout: Array = []
	for index in range(36):
		full_layout.append({"item_id": "stone", "count": 64})
	equipment_panel.call("_insert_one", full_layout, "copper_cap")
	var full_bag_grew := full_layout.size() == 37 and str(full_layout[36].get("item_id", "")) == "copper_cap"
	var storage_items: Array = game.get("STORAGE_ITEM_KINDS")
	var storage_ok := storage_items.has("iron_helmet") and storage_items.has("copper_cuirass") and storage_items.has("copper_greaves") and storage_items.has("iron_greaves") and storage_items.has("impulse_charm")
	if not _expect(catalog_ok and cap_rules and swap_returned_brooch and slots_ok and stats_ok and duplicate_rejected and tier_slots_ok and upgrade_ok and impulse_dodge_ok and base_dodge_ok and storage_ok and full_bag_grew, "The 0.99 mobility accessory should craft, equip and speed up the local dodge while preserving armor slots and backpack behavior."):
		game.queue_free()
		return false
	var gear_art_ok := _gear_art_is_distinct()
	var equipped_before_save: Dictionary = (game.get("player_equipment") as Dictionary).duplicate(true)
	game.call("_save_game")
	var save_payload: Dictionary = JSON.parse_string(str(_read_city_test_save().get("contents", "{}")))
	var save_ok: bool = int(save_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and save_payload.get("player_equipment", {}) == equipped_before_save
	game.set("player_equipment", {"head": "", "chest": "", "legs": "", "accessory_1": "", "accessory_2": "", "accessory_3": ""})
	game.call("_load_game")
	var current_load_ok: bool = game.get("player_equipment") == equipped_before_save
	var legacy_payload: Dictionary = save_payload.duplicate(true)
	legacy_payload["save_version"] = 55
	legacy_payload["player_equipment"] = {"legs": "field_boots", "accessory": "guard_brooch"}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(legacy_payload))
		file.close()
	game.call("_load_game")
	var migrated: Dictionary = game.get("player_equipment")
	var migration_ok := str(migrated.get("legs", "")) == "field_boots" and str(migrated.get("accessory_1", "")) == "guard_brooch" and str(migrated.get("head", "")) == "" and str(migrated.get("chest", "")) == "" and str(migrated.get("accessory_2", "")) == "" and str(migrated.get("accessory_3", "")) == ""
	legacy_payload["save_version"] = 43
	legacy_payload.erase("player_equipment")
	file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(legacy_payload))
		file.close()
	game.call("_load_game")
	var empty_equipment: Dictionary = game.get("player_equipment")
	var legacy_empty_ok := empty_equipment.size() == 6 and str(empty_equipment.get("legs", "")) == "" and str(empty_equipment.get("accessory_1", "")) == ""
	_restore_city_test_save(old_save)
	game.queue_free()
	return _expect(gear_art_ok and save_ok and current_load_ok and migration_ok and legacy_empty_ok, "The current save should preserve player gear, migrate legacy boots/brooch fields from v55 and keep older saves empty.")


func _equipment_item_index(game: Node, item_id: String) -> int:
	var layout: Array = game.get("inventory_layout")
	for index in range(layout.size()):
		if str((layout[index] as Dictionary).get("item_id", "")) == item_id:
			return index
	return -1


func _gear_art_is_distinct() -> bool:
	var images: Array[PackedByteArray] = []
	for item_id in ["copper_cap", "iron_helmet", "copper_cuirass", "iron_vest", "copper_greaves", "iron_greaves", "impulse_charm", "runner_charm", "prospector_charm"]:
		var texture: Texture2D = GearArt.texture_for(item_id)
		if texture.get_size() != Vector2(16.0, 16.0):
			return false
		var image_data := texture.get_image().get_data()
		if images.has(image_data):
			return false
		images.append(image_data)
	return true
