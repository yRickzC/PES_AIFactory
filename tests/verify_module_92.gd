extends "res://tests/verify_module_91.gd"

const CatalogGameUI = preload("res://scripts/game_ui.gd")
const CatalogLayout = preload("res://scripts/game_ui_layout.gd")


func _verify_core_61() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var companions: Array[Dictionary] = [
		_creature_row("wild_a", "Mira", "grazer", "forest", 5, 7, 0),
		_creature_row("wild_b", "Vespa", "skitter", "desert", 4, 6, 2),
		_creature_row("wild_c", "Bruma", "stalker", "frozen", 6, 8, 1),
	]
	game.set("creature_catalog", [])
	game.set("selected_companion_id", "")
	var desktop_ui: Node = game.get("game_ui")
	var catalog: Control = desktop_ui.get("_companion_catalog")
	var button: Button = catalog.call("button")
	var button_ok := button.icon != null and button.icon.get_size() == Vector2(16.0, 16.0) and button.text.is_empty() and button.tooltip_text == "Companheiros"
	button.emit_signal("pressed")
	var panel: Control = catalog.call("panel")
	var empty_ok := panel.visible and bool((catalog.get("_empty_state") as Control).visible) and not bool((catalog.get("_scroll") as Control).visible)
	game.set("creature_catalog", companions)
	game.set("selected_companion_id", "wild_a")
	desktop_ui.call("refresh", game)
	var cards: GridContainer = catalog.get("_grid")
	var open_ok := panel.visible and bool(desktop_ui.call("is_modal_open")) and cards.get_child_count() == 3 and cards.columns >= 1
	var second_card: Button
	for card_variant in cards.get_children():
		var card := card_variant as Button
		if str(card.get_meta("creature_id", "")) == "wild_b":
			second_card = card
	var card_art_ok := second_card != null and second_card.get_child_count() == 1 and (second_card.get_child(0).get_child(0).get_child(0) as TextureRect).texture != null
	if second_card != null:
		second_card.emit_signal("pressed")
	await process_frame
	var selection_ok := str(game.get("selected_companion_id")) == "wild_b" and str(game.get("status_message")).contains("Vespa")
	selection_ok = selection_ok and cards.get_child_count() == 3
	var saved_companion: Dictionary = game.call("_serialize_companion", companions[1])
	var restored_companion: Dictionary = game.call("_deserialize_companion", saved_companion)
	var habitat_saved := str(restored_companion.get("habitat_biome", "")) == "desert"
	var previous_save := _read_city_test_save()
	game.call("_save_game")
	game.set("selected_companion_id", "wild_a")
	game.call("_load_game")
	var saved_rows: Array = game.get("creature_catalog")
	var selected_saved := str(game.get("selected_companion_id")) == "wild_b"
	var saved_habitat := false
	for row_variant in saved_rows:
		if str(row_variant.get("id", "")) == "wild_b":
			saved_habitat = str(row_variant.get("habitat_biome", "")) == "desert"
	_restore_city_test_save(previous_save)
	habitat_saved = habitat_saved and selected_saved and saved_habitat
	desktop_ui.call("close_modal")
	var close_ok := not panel.visible and not bool(desktop_ui.call("is_modal_open"))
	close_ok = close_ok and bool((desktop_ui.get("_status_panel") as Control).visible)
	var touch_ui: Node = CatalogGameUI.new()
	root.add_child(touch_ui)
	touch_ui.call("setup", game, true)
	var touch_catalog: Control = touch_ui.get("_companion_catalog")
	var touch_button: Button = touch_catalog.call("button")
	touch_button.emit_signal("pressed")
	var touch_panel: Control = touch_catalog.call("panel")
	var touch_scroll: ScrollContainer = touch_catalog.get("_scroll")
	var touch_ok := touch_button.custom_minimum_size.x >= 44.0 and touch_panel.visible and (touch_catalog.get("_grid") as GridContainer).columns == 2 and touch_scroll.vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO and touch_scroll.horizontal_scroll_mode == ScrollContainer.SCROLL_MODE_DISABLED
	touch_ui.call("close_modal")
	var layout_ok := _catalog_layouts_fit()
	touch_ui.queue_free()
	game.queue_free()
	await process_frame
	return _expect(button_ok and empty_ok and open_ok and card_art_ok and selection_ok and habitat_saved and close_ok and touch_ok and layout_ok, "Update 0.130 should add an icon-first responsive creature catalog that shows procedural portraits, selects and saves companions across desktop and mobile (button=%s empty=%s open=%s cards=%s selection=%s save=%s close=%s touch=%s layout=%s)." % [button_ok, empty_ok, open_ok, card_art_ok, selection_ok, habitat_saved, close_ok, touch_ok, layout_ok])


func _creature_row(creature_id: String, creature_name: String, template: String, habitat: String, health: int, max_health: int, bond_xp: int) -> Dictionary:
	return {
		"id": creature_id, "name": creature_name, "template": template,
		"species_seed": 148, "color_index": 2, "health": health,
		"max_health": max_health, "bond_xp": bond_xp,
		"evolution_stage": 0, "ability_unlocked": bond_xp >= 2,
		"ability_name": "Passo Veloz", "affinity": "vento",
		"habitat_biome": habitat, "bond_charm_equipped": false,
	}


func _catalog_layouts_fit() -> bool:
	var samples := [
		{"size": Vector2(1280.0, 720.0), "touch": false},
		{"size": Vector2(390.0, 844.0), "touch": true},
		{"size": Vector2(320.0, 568.0), "touch": true},
		{"size": Vector2(480.0, 320.0), "touch": true},
	]
	for sample_variant in samples:
		var sample: Dictionary = sample_variant
		var size: Vector2 = sample["size"]
		var layout: Dictionary = CatalogLayout.calculate(size, bool(sample["touch"]))
		var button: Rect2 = layout["companions"]
		var panel: Rect2 = layout["companions_panel"]
		var status: Rect2 = layout["status"]
		var buildbar: Rect2 = layout["buildbar"]
		if button.position.x < 0.0 or button.position.y < 0.0 or button.end.x > size.x or button.end.y > size.y:
			return false
		if panel.position.x < 0.0 or panel.position.y < 0.0 or panel.end.x > size.x or panel.end.y > size.y or button.intersects(status) or button.intersects(buildbar):
			return false
	return true
