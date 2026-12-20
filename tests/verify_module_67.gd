extends "res://tests/verify_module_66.gd"

const LeapEquipment = preload("res://scripts/player_equipment_catalog.gd")
const LeapGearArt = preload("res://scripts/equipment_item_art.gd")
const LeapHudArt = preload("res://scripts/game_ui_icon_art.gd")
const LeapItemId := "vector_leap_charm"
const LEAP_GRASS := 0
const LEAP_WATER := 1
const LEAP_LAVA := 3


func _verify_core_37() -> bool:
	var old_save := _read_city_test_save()
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var player: Node = game.get_node("Player")
	player.set_process(false)
	var recipe := LeapEquipment.recipe_for_action("craft_vector_leap_charm")
	var art: Texture2D = LeapGearArt.texture_for(LeapItemId)
	var icon: Texture2D = LeapHudArt.texture_for("leap")
	var gear_ready: bool = LeapEquipment.can_equip("accessory_1", LeapItemId) and recipe.get("ingredients", []).size() == 3 and art.get_size() == Vector2(16.0, 16.0) and icon.get_size() == Vector2(16.0, 16.0) and (game.get("STORAGE_ITEM_KINDS") as Array).has(LeapItemId)
	var origin_cell: Vector2i = game.get("spawn_cell")
	var terrain: Dictionary = game.get("terrain")
	var resources: Dictionary = game.get("resources")
	var buildings: Dictionary = game.get("buildings")
	for offset in range(11):
		var cell := origin_cell + Vector2i(offset, 0)
		terrain[cell] = LEAP_GRASS
		resources.erase(cell)
		buildings.erase(cell)
	game.set("terrain", terrain)
	game.set("resources", resources)
	game.set("buildings", buildings)
	game.set("current_layer", "surface")
	player.global_position = game.call("_cell_center", origin_cell)
	player.set("look_direction", Vector2.RIGHT)
	var denied_without_gear := not bool(game.call("_try_player_jump"))
	var inventory: Dictionary = game.get("inventory")
	inventory["bronze_bar"] = 1
	inventory["circuit"] = 1
	inventory["nickel_wire"] = 1
	game.set("inventory", inventory)
	game.call("_on_mobile_action", "craft_vector_leap_charm")
	var crafted := int((game.get("inventory") as Dictionary).get(LeapItemId, 0)) == 1
	game.set("player_equipment", LeapEquipment.empty_equipment())
	var touch_ui: Node = (load("res://scripts/game_ui.gd") as Script).new()
	root.add_child(touch_ui)
	touch_ui.call("setup", game, true)
	touch_ui.action_requested.connect(Callable(game, "_on_mobile_action"))
	touch_ui.call("refresh", game)
	var action_pad: GridContainer = touch_ui.get("_action_pad")
	var jump_button: Button = action_pad.get_node("jump")
	var hidden_without_gear := not jump_button.visible
	var equipment := LeapEquipment.empty_equipment()
	equipment["accessory_1"] = LeapItemId
	game.set("player_equipment", equipment)
	touch_ui.call("refresh", game)
	var touch_ready := hidden_without_gear and jump_button.visible and jump_button.icon != null and jump_button.tooltip_text == "Salto duplo"
	var gap_cell := origin_cell + Vector2i.RIGHT
	var first_landing := origin_cell + Vector2i.RIGHT * 2
	var second_gap := origin_cell + Vector2i.RIGHT * 3
	var second_landing := origin_cell + Vector2i.RIGHT * 4
	terrain[gap_cell] = LEAP_WATER
	terrain[first_landing] = LEAP_GRASS
	terrain[second_gap] = LEAP_WATER
	terrain[second_landing] = LEAP_GRASS
	game.set("terrain", terrain)
	player.global_position = game.call("_cell_center", origin_cell)
	jump_button.emit_signal("pressed")
	var first_hop: bool = bool(player.call("is_leaping")) and player.get("leap_target_cell") == first_landing and bool(player.get("leap_boost_available"))
	player.call("_advance_leap", 0.12)
	var airborne_visual := float(player.get("leap_height")) > 0.0 and not is_equal_approx(float(player.global_position.x), float((game.call("_cell_center", origin_cell) as Vector2).x))
	terrain[second_landing] = LEAP_WATER
	game.set("terrain", terrain)
	var unsafe_boost_rejected := not bool(game.call("_try_player_jump")) and bool(player.get("leap_boost_available"))
	terrain[second_landing] = LEAP_GRASS
	game.set("terrain", terrain)
	var double_hop: bool = bool(game.call("_try_player_jump")) and player.get("leap_target_cell") == second_landing and not bool(player.get("leap_boost_available"))
	player.call("_advance_leap", 0.4)
	var landing_ok: bool = not bool(player.call("is_leaping")) and player.global_position.distance_to(game.call("_cell_center", second_landing)) < 0.1 and is_equal_approx(float(player.get("leap_height")), 0.0)
	player.global_position = game.call("_cell_center", origin_cell)
	var keyboard_event := InputEventKey.new()
	keyboard_event.pressed = true
	keyboard_event.keycode = KEY_ALT
	game.call("_input", keyboard_event)
	var keyboard_ready := bool(player.call("is_leaping"))
	touch_ui.call("refresh", game)
	var save_equipment: Dictionary = (game.get("player_equipment") as Dictionary).duplicate(true)
	game.call("_save_game")
	var save_contents := str(_read_city_test_save().get("contents", "{}"))
	var saved_payload: Variant = JSON.parse_string(save_contents)
	var save_ok: bool = saved_payload is Dictionary and saved_payload.get("player_equipment", {}) == save_equipment
	player.set("leap_remaining", 0.0)
	player.set("leap_height", 0.0)
	player.set("leap_boost_available", false)
	var invalid_origin := origin_cell + Vector2i.RIGHT * 5
	player.global_position = game.call("_cell_center", invalid_origin)
	terrain[invalid_origin + Vector2i.RIGHT] = LEAP_LAVA
	terrain[invalid_origin + Vector2i.RIGHT * 2] = LEAP_GRASS
	game.set("terrain", terrain)
	var lava_blocked := not bool(game.call("_try_player_jump"))
	terrain[invalid_origin + Vector2i.RIGHT] = LEAP_GRASS
	resources[invalid_origin + Vector2i.RIGHT] = {"kind": "wood", "remaining": 4}
	terrain[invalid_origin + Vector2i.RIGHT * 2] = LEAP_GRASS
	game.set("resources", resources)
	game.set("terrain", terrain)
	var tree_blocked := not bool(game.call("_try_player_jump"))
	resources.erase(invalid_origin + Vector2i.RIGHT)
	terrain[invalid_origin + Vector2i.RIGHT] = LEAP_WATER
	game.set("resources", resources)
	game.set("terrain", terrain)
	var built_landing := invalid_origin + Vector2i.RIGHT * 2
	buildings[built_landing] = {"kind": "wall"}
	game.set("buildings", buildings)
	var structure_blocked := not bool(game.call("_try_player_jump"))
	buildings.erase(built_landing)
	game.set("current_layer", "cave")
	var cave_blocked := not bool(game.call("_try_player_jump"))
	touch_ui.queue_free()
	game.queue_free()
	await process_frame
	_restore_city_test_save(old_save)
	return _expect(gear_ready and denied_without_gear and crafted and touch_ready and first_hop and airborne_visual and unsafe_boost_rejected and double_hop and landing_ok and keyboard_ready and lava_blocked and tree_blocked and structure_blocked and cave_blocked and save_ok, "Update 0.101 should craft and equip a 16px leap charm, reveal an icon touch action, double leap across safe water gaps, reject unsafe landings and persist equipment (gear=%s no_gear=%s crafted=%s touch=%s first=%s arc=%s unsafe=%s double=%s land=%s keyboard=%s lava=%s tree=%s structure=%s cave=%s save=%s)." % [gear_ready, denied_without_gear, crafted, touch_ready, first_hop, airborne_visual, unsafe_boost_rejected, double_hop, landing_ok, keyboard_ready, lava_blocked, tree_blocked, structure_blocked, cave_blocked, save_ok])
