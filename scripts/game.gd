extends "res://scripts/game_module_54.gd"

const HudLayout = preload("res://scripts/game_ui_layout.gd")

func _ready() -> void:
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_initialize_element_catalog()
	_generate_world()
	player.position = _cell_center(spawn_cell)
	normal_camera_zoom = camera.zoom * 1.3
	var touch_enabled := OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()
	var screen_scale := HudLayout.scale_factor(get_viewport_rect().size, Vector2(DisplayServer.window_get_size()), touch_enabled)
	normal_camera_zoom *= sqrt(screen_scale)
	camera.zoom = normal_camera_zoom
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	_create_hud()
	_ensure_pvp_session()
	_ensure_ship_workshop_ui()
	_ensure_ship_route_ui()
	_refresh_hud()
	queue_redraw()


func _process(delta: float) -> void:
	_advance_visual_feedback(delta)
	_advance_ship_foundry(delta)
	_advance_ship_hydroponics(delta)
	if market_open or element_catalog_open or orbital_outpost_open:
		_update_orbital_camera()
		_refresh_hud()
		queue_redraw()
		return
	_advance_factory(delta)
	_advance_combat(delta)
	_advance_wildlife(delta)
	_advance_village(delta)
	_advance_village_raid(delta)
	_advance_world_events(delta)
	_update_orbital_camera()
	_refresh_hud()
	queue_redraw()


func _toggle_debug_hud() -> void:
	if OS.has_feature("mobile") or DisplayServer.is_touchscreen_available() or hud_panel == null:
		return
	debug_hud_open = not debug_hud_open
	hud_panel.visible = debug_hud_open


func _input(event: InputEvent) -> void:
	if pvp_session_open:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE and pvp_session != null:
			pvp_session.call("close_panel")
		return
	if event is InputEventMouseButton and is_instance_valid(pvp_session) and bool(pvp_session.call("contains_ui_point", event.position)):
		return
	if orbital_outpost_open:
		if event is InputEventKey and event.pressed and not event.echo and [KEY_ESCAPE, KEY_M].has(event.keycode):
			_close_orbital_outpost()
		return
	if ship_routes_open:
		if event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_ESCAPE:
					_close_ship_routes()
				KEY_ENTER, KEY_KP_ENTER:
					_travel_to_selected_ship_route()
				KEY_C:
					_on_ship_route_action("inspect_cargo")
				KEY_M:
					_on_ship_route_action("market")
		return
	if shipyard_open:
		if event is InputEventKey and event.pressed and not event.echo:
			match event.keycode:
				KEY_ESCAPE:
					_close_ship_workshop()
				KEY_F:
					_refuel_ship()
				KEY_SPACE:
					_launch_player_ship()
				KEY_Z:
					_on_ship_workshop_action("map")
				KEY_N:
					_ensure_ship_routes_open()
		return
	if event is InputEventMouseButton and game_ui != null and bool(game_ui.call("contains_screen_point", event.position)):
		return
	if event is InputEventMouseButton and is_instance_valid(planetary_expedition_ui) and bool(planetary_expedition_ui.call("contains_screen_point", event.position)):
		return
	if market_open:
		if event is InputEventKey and event.pressed and not event.echo:
			_handle_market_input(event.keycode)
		return
	if element_catalog_open:
		if event is InputEventKey and event.pressed and not event.echo:
			_handle_element_catalog_input(event.keycode)
		return
	if game_ui != null and bool(game_ui.call("is_modal_open")):
		if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
			game_ui.call("close_modal")
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F3:
			if OS.has_feature("mobile") or DisplayServer.is_touchscreen_available():
				return
			if event.shift_pressed:
				_select_building("power_generator")
			else:
				_toggle_debug_hud()
			return
		if _vehicle_is_mounted() and not [KEY_V, KEY_E, KEY_F, KEY_ESCAPE, KEY_F6, KEY_F7].has(event.keycode):
			_toggle_vehicle()
			status_message = "Desça do rastreador para usar esta ação."
			return
		if event.keycode == KEY_F6 and event.shift_pressed:
			_select_building("settlement_beacon")
			return
		match event.keycode:
			KEY_ENTER, KEY_KP_ENTER:
				game_ui.call("toggle_inventory")
			KEY_E:
				if current_layer == "surface":
					_interact_surface_target_with_dialogue()
				elif current_layer == "expedition" and planetary_expedition_layer == "cavern":
					_interact_expedition_dungeon()
				else:
					_mine_at_mouse()
			KEY_M:
				if current_layer == "surface":
					_cycle_storage_depot_output_filter()
			KEY_V:
				_toggle_vehicle()
			KEY_K:
				_intimidate_nearest_villager()
			KEY_O:
				_toggle_village_market()
			KEY_I:
				_toggle_element_catalog()
			KEY_Z:
				_toggle_orbital_map()
			KEY_P:
				_toggle_villager_work_contract()
			KEY_F:
				_toggle_cave_layer()
			KEY_R:
				direction_index = (direction_index + 1) % DIRECTIONS.size()
				status_message = "Orientação: %s." % _direction_name(direction_index)
			KEY_1:
				_select_building("drill")
			KEY_2:
				_select_building("fast_belt" if event.shift_pressed else "belt")
			KEY_3:
				_select_building("belt_crossing" if event.shift_pressed else "smelter")
			KEY_4:
				_select_building("heater" if event.shift_pressed else "advanced_drill")
			KEY_5:
				_select_building("rail_track" if event.shift_pressed else "wall")
			KEY_6:
				_select_building("rail_locomotive" if event.shift_pressed else "watchtower")
			KEY_7:
				_select_building("rover")
			KEY_8:
				_select_building("farm_plot")
			KEY_9:
				_select_building("pumpjack")
			KEY_0:
				_select_building("lava_foundation" if event.shift_pressed else "fluid_pipe")
			KEY_F1:
				_select_building("oil_tank")
			KEY_F2:
				_select_building("cooler" if event.shift_pressed else "refinery")
			KEY_F4:
				_select_building("power_pole")
			KEY_F5:
				_select_building("orbital_launch_pad" if event.shift_pressed else "electric_drill")
			KEY_F8:
				_select_building("wire_mill")
			KEY_F9:
				_select_building("circuit_assembler")
			KEY_F10:
				_select_building("storage_depot")
			KEY_F11:
				_select_building("belt_splitter")
			KEY_F12:
				_select_building("belt_merger")
			KEY_Q:
					_craft_copper_wire()
			KEY_C:
					_craft_circuit()
			KEY_T:
				_craft_bio_capsule()
			KEY_J:
				_craft_bond_charm()
			KEY_L:
				game_ui.call("toggle_events")
			KEY_U:
				_toggle_bond_charm()
			KEY_Y:
				_craft_bond_tonic()
			KEY_H:
				_use_bond_tonic()
			KEY_N:
				if ship_orbital:
					_ensure_ship_routes_open()
				else:
					_eat_field_food()
			KEY_G:
				_capture_nearest_creature()
			KEY_B:
				_start_creature_battle()
			KEY_TAB:
				_cycle_companion()
			KEY_SPACE:
				_player_attack()
			KEY_ALT:
				_on_mobile_action("jump")
			KEY_X:
				if current_layer == "cave" or _in_expedition_cavern() or _hammer_skill_available() or (is_instance_valid(pvp_session) and bool(pvp_session.call("is_duel_active"))):
					_use_weapon_skill()
			KEY_SHIFT:
				if current_layer == "cave" or _in_expedition_cavern() or (is_instance_valid(pvp_session) and bool(pvp_session.call("is_duel_active"))):
					if _try_player_dodge():
						status_message = "Esquiva pronta."
					else:
						status_message = "Esquiva recarregando."
			KEY_ESCAPE:
				selected_building = ""
				status_message = "Construção cancelada."
			KEY_F6:
				_save_game()
			KEY_F7:
				_load_game()

	if event is InputEventMouseButton and event.pressed:
		if _vehicle_is_mounted():
			_toggle_vehicle()
			status_message = "Desça do rastreador para atacar ou construir."
			return
		var target_cell := _world_to_cell(get_global_mouse_position())
		if current_layer == "expedition":
			if event.button_index == MOUSE_BUTTON_LEFT:
				_mine_cell(target_cell)
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			if current_layer == "cave":
				_player_attack()
			elif current_layer == "surface" and not selected_building.is_empty():
				_place_building(target_cell)
			elif current_layer == "surface" and resources.has(target_cell):
				_mine_cell(target_cell)
			else:
				_player_attack()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_remove_building(target_cell)


func _ensure_pvp_session() -> void:
	if is_instance_valid(pvp_session):
		return
	pvp_session = (preload("res://scripts/pvp_session.gd") as Script).new()
	pvp_session.name = "PvpSession"
	add_child(pvp_session)
	pvp_session.call("setup", self)


func open_pvp_panel() -> void:
	if is_instance_valid(pvp_session):
		pvp_session.call("open_panel")


func _draw() -> void:
	if terrain.is_empty():
		return
	if current_layer == "expedition":
		_draw_planetary_expedition()
		return
	var viewport_size: Vector2 = get_viewport_rect().size / camera.zoom
	var half_view := viewport_size * 0.5
	var min_cell := _world_to_cell(camera.global_position - half_view) - Vector2i(1, 1)
	var max_cell := _world_to_cell(camera.global_position + half_view) + Vector2i(1, 1)
	min_cell.x = clampi(min_cell.x, 0, WORLD_SIZE - 1)
	min_cell.y = clampi(min_cell.y, 0, WORLD_SIZE - 1)
	max_cell.x = clampi(max_cell.x, 0, WORLD_SIZE - 1)
	max_cell.y = clampi(max_cell.y, 0, WORLD_SIZE - 1)

	for y in range(min_cell.y, max_cell.y + 1):
		for x in range(min_cell.x, max_cell.x + 1):
			var cell := Vector2i(x, y)
			var tile_rect := Rect2(Vector2(cell) * TILE_SIZE, Vector2(TILE_SIZE, TILE_SIZE))
			var biome := str(biomes.get(cell, BIOME_FOREST))
			var pattern_variant := posmod(cell.x * 17 + cell.y * 31 + world_seed, 16)
			var biome_blend: Dictionary = biome_blend_by_cell.get(cell, {})
			var secondary_biome := str(biome_blend.get("secondary_biome", ""))
			var blend_weight := float(biome_blend.get("blend_weight", 0.0))
			var ground := PixelArt.terrain_texture(_pixel_terrain_kind(cell), biome, pattern_variant, secondary_biome, blend_weight)
			draw_texture_rect(ground, tile_rect, false)
			var grid_alpha := 0.025 if selected_building.is_empty() else 0.07
			draw_rect(tile_rect, Color(0.015, 0.025, 0.035, grid_alpha), false, 1.0)
			if current_layer == "surface" and lava_foundations.has(cell):
				_draw_lava_foundation(tile_rect)

			var can_draw_resource := resources.has(cell) and (current_layer == "surface" or ORE_KINDS.has(str(resources[cell].get("kind", ""))))
			if current_layer == "cave" and _is_cave_wall(cell):
				can_draw_resource = false
			if can_draw_resource:
				_draw_resource(cell, tile_rect)
			if cell == cave_entrance:
				_draw_cave_entrance(tile_rect)
				if current_layer == "cave" and (cell == dungeon_gate_cell or cell == dungeon_reward_cell):
					_draw_dungeon_marker(cell, tile_rect)
			if buildings.has(cell):
				_draw_building(cell, tile_rect, buildings[cell])

	if current_layer == "cave":
		_draw_boss()
	else:
		_draw_village()
		_draw_city_buildings()
		_draw_vehicle()
		_draw_rail_train()
		_draw_wildlife()
		_draw_raid_units()
	_draw_player_goal()
	_draw_ship_orbit()
	if not selected_building.is_empty():
		var hovered_cell := _world_to_cell(get_global_mouse_position())
		var preview := Rect2(Vector2(hovered_cell) * TILE_SIZE, Vector2(TILE_SIZE, TILE_SIZE))
		var preview_color := Color(0.9, 0.95, 0.75, 0.25)
		if selected_building == "rover" and not _can_place_rover(hovered_cell):
			preview_color = Color(0.95, 0.3, 0.25, 0.35)
		elif selected_building == "rail_locomotive" and not _can_place_rail_locomotive(hovered_cell):
			preview_color = Color(0.95, 0.3, 0.25, 0.35)
		elif selected_building == "lava_foundation" and not _can_place_lava_foundation(hovered_cell):
			preview_color = Color(0.95, 0.3, 0.25, 0.35)
		elif int(terrain.get(hovered_cell, TERRAIN_WATER)) == TERRAIN_LAVA and not lava_foundations.has(hovered_cell):
			preview_color = Color(0.95, 0.3, 0.25, 0.35)
		elif CITY_BUILDING_COSTS.has(selected_building) and not _can_place_city_building_preview(hovered_cell):
			preview_color = Color(0.95, 0.3, 0.25, 0.35)
		elif selected_building == "farm_plot" and (int(terrain.get(hovered_cell, TERRAIN_WATER)) != TERRAIN_GRASS or resources.has(hovered_cell) or buildings.has(hovered_cell) or city_buildings.has(hovered_cell) or village_buildings.has(hovered_cell)):
			preview_color = Color(0.95, 0.3, 0.25, 0.35)
		draw_rect(preview, preview_color)
