extends "res://tests/verify_module_71.gd"

const FactorySurfaceGenerator = preload("res://scripts/planetary_expedition_world.gd")
const FactoryExpeditionPanel = preload("res://scripts/planetary_expedition_ui.gd")


func _verify_core_42() -> bool:
	var generator = FactorySurfaceGenerator.new()
	var report := {"profile_seed": 78214, "element_signatures": [{"item_id": "iron_ore", "source": "mineral"}]}
	var arid_surface: Dictionary = generator.generate(78214, "dry_orbit", "arid", report, 80)
	var repeated_arid: Dictionary = generator.generate(78214, "dry_orbit", "arid", report, 80)
	var arid_terrain: Dictionary = arid_surface.get("terrain", {})
	var arid_spawn: Vector2i = arid_surface.get("spawn", Vector2i.ZERO)
	var lava_cells: Array[Vector2i] = []
	var lava_safe := true
	for cell_variant in arid_terrain:
		var cell: Vector2i = cell_variant
		if int(arid_terrain[cell]) == 3:
			lava_cells.append(cell)
			lava_safe = lava_safe and cell.distance_to(arid_spawn) >= 10.0
	var generator_ok := arid_surface == repeated_arid and (arid_surface.get("temperatures", {}) as Dictionary).size() == 6400 and int(arid_terrain.get(arid_spawn, -1)) == 0 and not lava_cells.is_empty() and lava_safe

	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var ice_report := {"profile_seed": 78214, "element_signatures": [{"item_id": "iron_ore", "source": "mineral"}]}
	var surface: Dictionary = generator.generate(78214, "ice_orbit", "ice", ice_report, 80)
	var spawn: Vector2i = surface.get("spawn", Vector2i.ZERO)
	var cold_cell := spawn + Vector2i(-2, 0)
	var belt_cell := cold_cell + Vector2i.RIGHT
	var heater_cell := spawn
	var generator_cell := spawn + Vector2i.DOWN
	var hot_cell := spawn + Vector2i.DOWN * 2
	var cooler_cell := spawn + Vector2i(-1, 2)
	var surface_terrain: Dictionary = surface.get("terrain", {})
	var surface_biomes: Dictionary = surface.get("biomes", {})
	var surface_temperatures: Dictionary = surface.get("temperatures", {})
	var surface_resources: Dictionary = surface.get("resources", {})
	for cell in [cold_cell, belt_cell, heater_cell, generator_cell, hot_cell, cooler_cell]:
		surface_terrain[cell] = 0
		surface_biomes[cell] = "highlands"
		surface_temperatures[cell] = 0.5
		surface_resources.erase(cell)
	surface_biomes[cold_cell] = "frozen"
	surface_temperatures[cold_cell] = 0.1
	surface_resources[cold_cell] = {"kind": "iron_ore", "remaining": 8, "maximum": 8}
	surface_biomes[hot_cell] = "volcanic"
	surface_temperatures[hot_cell] = 0.95
	surface_resources[hot_cell] = {"kind": "copper_ore", "remaining": 8, "maximum": 8}
	surface["terrain"] = surface_terrain
	surface["biomes"] = surface_biomes
	surface["temperatures"] = surface_temperatures
	surface["resources"] = surface_resources
	game.set("current_layer", "expedition")
	game.set("planetary_expedition_layer", "surface")
	game.set("planetary_expedition_active", true)
	game.set("planetary_expedition_body_id", "ice_orbit")
	game.set("planetary_expedition_surface", surface)
	game.set("planetary_expedition_worlds", {})
	game.set("surveyed_body_ids", {"ice_orbit": true})
	var player: Node2D = game.get("player")
	player.position = game.call("_cell_center", spawn)
	var stock: Dictionary = game.get("inventory")
	for item in {"wood": 8, "stone": 10, "iron_plate": 12, "steel_plate": 6, "circuit": 8, "aluminum_plate": 4, "belt": 2, "carbon_ore": 2}:
		stock[str(item)] = int(stock.get(str(item), 0)) + int({"wood": 8, "stone": 10, "iron_plate": 12, "steel_plate": 6, "circuit": 8, "aluminum_plate": 4, "belt": 2, "carbon_ore": 2}[item])
	game.set("inventory", stock)
	var home_buildings: Dictionary = game.get("buildings")
	home_buildings[Vector2i(1, 1)] = {"kind": "sentinel"}
	game.set("buildings", home_buildings)
	var home_before := home_buildings.duplicate(true)
	game.set("selected_building", "drill")
	game.call("_place_building", cold_cell)
	game.set("selected_building", "belt")
	game.call("_place_building", belt_cell)
	game.call("_advance_factory", 2.0)
	var active_surface: Dictionary = game.get("planetary_expedition_surface")
	var remote_buildings: Dictionary = active_surface.get("buildings", {})
	var remote_resources: Dictionary = active_surface.get("resources", {})
	var cold_drill: Dictionary = remote_buildings.get(cold_cell, {})
	var paused_by_cold := is_equal_approx(float(cold_drill.get("timer", -1.0)), 0.0) and int(remote_resources.get(cold_cell, {}).get("remaining", 0)) == 8
	game.set("selected_building", "power_generator")
	game.call("_place_building", generator_cell)
	game.set("selected_building", "heater")
	game.call("_place_building", heater_cell)
	active_surface = game.get("planetary_expedition_surface")
	remote_buildings = active_surface.get("buildings", {})
	var generator_building: Dictionary = remote_buildings.get(generator_cell, {})
	generator_building["power_charge"] = 6
	remote_buildings[generator_cell] = generator_building
	active_surface["buildings"] = remote_buildings
	game.set("planetary_expedition_surface", active_surface)
	game.call("_advance_factory", 2.0)
	active_surface = game.get("planetary_expedition_surface")
	remote_buildings = active_surface.get("buildings", {})
	remote_resources = active_surface.get("resources", {})
	var active_heater := str((active_surface.get("power_consumer_states", {}) as Dictionary).get(heater_cell, "")) == "powered"
	var extraction_ok := active_heater and int(remote_resources.get(cold_cell, {}).get("remaining", 8)) < 8 and str(remote_buildings.get(belt_cell, {}).get("cargo", "")) == "iron_ore"

	game.set("selected_building", "drill")
	game.call("_place_building", hot_cell)
	game.call("_advance_factory", 0.5)
	active_surface = game.get("planetary_expedition_surface")
	remote_buildings = active_surface.get("buildings", {})
	var hot_drill: Dictionary = remote_buildings.get(hot_cell, {})
	var paused_by_heat := is_equal_approx(float(hot_drill.get("timer", -1.0)), 0.0)
	game.set("selected_building", "cooler")
	game.call("_place_building", cooler_cell)
	game.call("_advance_factory", 0.5)
	active_surface = game.get("planetary_expedition_surface")
	remote_buildings = active_surface.get("buildings", {})
	hot_drill = remote_buildings.get(hot_cell, {})
	var active_cooler := str((active_surface.get("power_consumer_states", {}) as Dictionary).get(cooler_cell, "")) == "powered"
	var hot_machine_resumed := active_cooler and float(hot_drill.get("timer", 0.0)) > 0.0

	var ui: Node = FactoryExpeditionPanel.new()
	root.add_child(ui)
	ui.call("setup", game)
	ui.call("open", "ice_orbit")
	var factory_status: Label = ui.get("_factory_status")
	var factory_row: HBoxContainer = factory_status.get_parent()
	var factory_icon: TextureRect = factory_row.get_child(0)
	var icon_ok := factory_icon.texture != null and factory_icon.texture.get_size() == Vector2(16.0, 16.0) and factory_icon.tooltip_text == "Fábrica local, energia e clima" and not factory_status.text.is_empty()
	var compact_panel: Rect2 = FactoryExpeditionPanel.panel_rect(Vector2(480.0, 320.0), (ui.get("_column") as VBoxContainer).get_combined_minimum_size().y)
	var panel_scroll_ok := compact_panel.size.y <= 304.0 and (ui.get("_scroll") as ScrollContainer).vertical_scroll_mode == ScrollContainer.SCROLL_MODE_AUTO
	var serialized: Dictionary = game.call("_serialize_planetary_expedition")
	var saved_rows: Array = serialized.get("worlds", [])
	var saved_factory_count := 0
	for row_variant in saved_rows:
		if row_variant is Dictionary and str(row_variant.get("body_id", "")) == "ice_orbit":
			saved_factory_count = (row_variant.get("factory_buildings", []) as Array).size()
	var remote_saved := saved_factory_count >= 6 and home_buildings == home_before

	var restore_game: Node = MAIN_SCENE.instantiate()
	root.add_child(restore_game)
	await process_frame
	restore_game.set_process(false)
	restore_game.set("world_seed", game.get("world_seed"))
	var saved_expedition: Dictionary = serialized.duplicate(true)
	saved_expedition["active"] = false
	saved_expedition["return_reserved"] = false
	restore_game.call("_deserialize_planetary_expedition", {"planetary_expedition": saved_expedition}, 59)
	var loaded_worlds: Dictionary = restore_game.get("planetary_expedition_worlds")
	var loaded_ice: Dictionary = loaded_worlds.get("ice_orbit", {})
	restore_game.set("planetary_expedition_body_id", "ice_orbit")
	restore_game.set("planetary_expedition_surface", generator.generate(78214, "ice_orbit", "ice", ice_report, 80))
	restore_game.call("_apply_saved_planetary_factory")
	var restored_buildings: Dictionary = (restore_game.get("planetary_expedition_surface") as Dictionary).get("buildings", {})
	var restored_ok := restored_buildings.size() >= 6 and restored_buildings.has(generator_cell) and restored_buildings.has(cooler_cell)
	restore_game.call("_deserialize_planetary_expedition", {"planetary_expedition": saved_expedition}, 58)
	restore_game.set("planetary_expedition_body_id", "ice_orbit")
	restore_game.set("planetary_expedition_surface", generator.generate(78214, "ice_orbit", "ice", ice_report, 80))
	restore_game.call("_apply_saved_planetary_factory")
	var migrated_buildings: Dictionary = (restore_game.get("planetary_expedition_surface") as Dictionary).get("buildings", {})
	var old_save_migration_ok := migrated_buildings.is_empty()

	var lava_game: Node = MAIN_SCENE.instantiate()
	root.add_child(lava_game)
	await process_frame
	lava_game.set_process(false)
	var volcanic: Dictionary = generator.generate(78214, "dry_orbit", "arid", report, 80)
	lava_game.set("current_layer", "expedition")
	lava_game.set("planetary_expedition_layer", "surface")
	lava_game.set("planetary_expedition_active", true)
	lava_game.set("planetary_expedition_body_id", "dry_orbit")
	lava_game.set("planetary_expedition_surface", volcanic)
	lava_game.set("planetary_expedition_worlds", {})
	var lava_cell: Vector2i = lava_cells[0] if not lava_cells.is_empty() else arid_spawn
	(lava_game.get("player") as Node2D).position = lava_game.call("_cell_center", lava_cell)
	var lava_stock: Dictionary = lava_game.get("inventory")
	for item in {"steel_plate": 4, "nichrome_bar": 2, "iron_plate": 4, "circuit": 2}:
		lava_stock[str(item)] = int(lava_stock.get(str(item), 0)) + int({"steel_plate": 4, "nichrome_bar": 2, "iron_plate": 4, "circuit": 2}[item])
	lava_game.set("inventory", lava_stock)
	lava_game.set("selected_building", "power_generator")
	lava_game.call("_place_building", lava_cell)
	var lava_active_surface: Dictionary = lava_game.get("planetary_expedition_surface")
	var blocked_lava_build := not ((lava_active_surface.get("buildings", {}) as Dictionary).has(lava_cell))
	lava_game.set("selected_building", "lava_foundation")
	lava_game.call("_place_building", lava_cell)
	lava_active_surface = lava_game.get("planetary_expedition_surface")
	var foundation_built := (lava_active_surface.get("lava_foundations", {}) as Dictionary).has(lava_cell)
	lava_game.set("selected_building", "power_generator")
	lava_game.call("_place_building", lava_cell)
	lava_active_surface = lava_game.get("planetary_expedition_surface")
	var lava_building_works := (lava_active_surface.get("buildings", {}) as Dictionary).has(lava_cell) and bool(lava_game.call("is_walkable", lava_game.call("_cell_center", lava_cell)))

	for node in [ui, game, restore_game, lava_game]:
		node.queue_free()
	await process_frame
	return _expect(generator_ok and paused_by_cold and extraction_ok and paused_by_heat and hot_machine_resumed and icon_ok and panel_scroll_ok and remote_saved and restored_ok and old_save_migration_ok and blocked_lava_build and foundation_built and lava_building_works, "Update 0.107 should generate safe volcanic surfaces, apply local heat/cold, run remote power and production, persist factories per body, migrate v58 saves and show an icon-led compact status (world=%s cold=%s heater=%s hot=%s cooler=%s icon=%s scroll=%s save=%s restored=%s v58=%s lava_block=%s foundation=%s machine=%s)." % [generator_ok, paused_by_cold, extraction_ok, paused_by_heat, hot_machine_resumed, icon_ok, panel_scroll_ok, remote_saved, restored_ok, old_save_migration_ok, blocked_lava_build, foundation_built, lava_building_works])
