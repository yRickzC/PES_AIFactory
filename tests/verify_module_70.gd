extends "res://tests/verify_module_69.gd"

const SurfaceGenerator = preload("res://scripts/planetary_expedition_world.gd")
const ExpeditionPanel = preload("res://scripts/planetary_expedition_ui.gd")
const SurveyReport = preload("res://scripts/orbital_survey_report.gd")


func _verify_core_40() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var game_ui: Node = game.get("game_ui")
	var backpack_button: Button = game_ui.get("_inventory_button")
	var settings_button: Button = (game_ui.get("_settings_ui") as RefCounted).call("button")
	var primary_controls_ok := backpack_button.icon != null and backpack_button.text.is_empty() and backpack_button.tooltip_text == "Inventário" and backpack_button.custom_minimum_size.x >= 40.0 and settings_button.icon != null and settings_button.tooltip_text.contains("Configurações")
	var body_ids := ["home_orbit", "moon_orbit", "dry_orbit", "ice_orbit", "rocky_orbit"]
	var expected_classes := ["home", "moon", "arid", "ice", "rocky"]
	var minimum_temperatures := [5, -46, 44, -100, -37]
	var maximum_temperatures := [27, 2, 78, -76, 27]
	var report_ok := true
	var surface_ok := true
	var generator = SurfaceGenerator.new()
	var report_generator = SurveyReport.new()
	var periodic_elements: Array = game.get("periodic_elements")
	for index in range(body_ids.size()):
		var body_id := str(body_ids[index])
		var body_class := str(expected_classes[index])
		var report: Dictionary
		var repeated_report: Dictionary
		if body_class == "rocky":
			report = report_generator.build(int(game.get("world_seed")), body_id, "planeta rochoso", periodic_elements)
			repeated_report = report_generator.build(int(game.get("world_seed")), body_id, "planeta rochoso", periodic_elements)
		else:
			report = game.call("_build_orbital_survey_report", body_id)
			repeated_report = game.call("_build_orbital_survey_report", body_id)
		var temperature := int(report.get("average_temperature_c", 1000))
		var report_biomes: Array = report.get("biomes", [])
		report_ok = report_ok and report == repeated_report and str(report.get("body_class", "")) == body_class and bool(report.get("has_surface", false)) and temperature >= int(minimum_temperatures[index]) and temperature <= int(maximum_temperatures[index]) and not report_biomes.is_empty() and report_biomes.size() <= 3
		var first_surface: Dictionary = generator.generate(78214, body_id, body_class, report, 80)
		var repeated_surface: Dictionary = generator.generate(78214, body_id, body_class, report, 80)
		var terrain: Dictionary = first_surface.get("terrain", {})
		var surface_biomes: Dictionary = first_surface.get("biomes", {})
		var spawn: Vector2i = first_surface.get("spawn", Vector2i.ZERO)
		var class_biomes_ok := true
		for biome_variant in surface_biomes.values():
			var biome := str(biome_variant)
			match body_class:
				"home": class_biomes_ok = class_biomes_ok and biome in ["frozen", "desert", "forest"]
				"moon": class_biomes_ok = class_biomes_ok and biome in ["highlands", "frozen", "volcanic"]
				"arid": class_biomes_ok = class_biomes_ok and biome in ["desert", "highlands", "volcanic"]
				"ice": class_biomes_ok = class_biomes_ok and biome in ["frozen", "highlands"]
				"rocky": class_biomes_ok = class_biomes_ok and biome in ["highlands", "desert", "forest"]
		surface_ok = surface_ok and first_surface == repeated_surface and terrain.size() == 6400 and surface_biomes.size() == 6400 and int(terrain.get(spawn, -1)) == 0 and class_biomes_ok
	var belt_report: Dictionary = game.call("_build_orbital_survey_report", "belt_orbit")
	var no_surface_ok := not bool(belt_report.get("has_surface", true)) and (belt_report.get("biomes", []) as Array).is_empty()
	game.set("planetary_expedition_body_id", "ice_orbit")
	game.set("surveyed_body_ids", {"ice_orbit": true})
	var ui: Node = ExpeditionPanel.new()
	root.add_child(ui)
	ui.call("setup", game)
	ui.call("open", "ice_orbit")
	var ice_report: Dictionary = game.call("_build_orbital_survey_report", "ice_orbit")
	var biome_label: Label = ui.get("_biome_label")
	var row: HBoxContainer = ui.get("_biome_row")
	var biome_icon: TextureRect = row.get_child(0)
	var ui_biomes_ok := row.visible and not biome_label.text.is_empty() and biome_label.text.begins_with("Biomas:") and biome_icon.texture != null and biome_icon.tooltip_text == "Biomas detectados"
	for biome_variant in ice_report.get("biomes", []):
		ui_biomes_ok = ui_biomes_ok and biome_label.text.contains(str(biome_variant))
	var column: VBoxContainer = ui.get("_column")
	var content_height := column.get_combined_minimum_size().y
	var layouts_ok := true
	for viewport in [Vector2(1280.0, 720.0), Vector2(390.0, 844.0), Vector2(480.0, 320.0)]:
		var rect: Rect2 = ExpeditionPanel.panel_rect(viewport, content_height)
		layouts_ok = layouts_ok and rect.position.x >= 0.0 and rect.position.y >= 0.0 and rect.end.x <= viewport.x and rect.end.y <= viewport.y
	var compact_rect: Rect2 = ExpeditionPanel.panel_rect(Vector2(480.0, 320.0), content_height)
	var compact_scroll_ok := compact_rect.size.y < content_height + 24.0 and (ui.get("_scroll") as ScrollContainer).vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO
	ui.queue_free()
	game.queue_free()
	await process_frame
	return _expect(primary_controls_ok and report_ok and surface_ok and no_surface_ok and ui_biomes_ok and layouts_ok and compact_scroll_ok, "Update 0.105 should keep icon-only inventory/settings buttons discoverable, report body-specific temperature/biomes, generate deterministic class-appropriate surfaces and keep expedition data scrollable on compact screens (controls=%s reports=%s surfaces=%s belt=%s panel=%s layouts=%s scroll=%s)." % [primary_controls_ok, report_ok, surface_ok, no_surface_ok, ui_biomes_ok, layouts_ok, compact_scroll_ok])
