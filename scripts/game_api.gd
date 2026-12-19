extends Node2D

func _ready() -> void: pass
func _process(delta: float) -> void: pass
func _input(event: InputEvent) -> void: pass
func _draw() -> void: pass
func _on_mobile_action(action: String) -> void: pass
func _mine_nearest_cave_resource() -> void: pass
func _sync_tree_canopies() -> void: pass
func _pixel_terrain_kind(cell: Vector2i) -> String: return ""
func _draw_building(cell: Vector2i, tile_rect: Rect2, building: Dictionary) -> void: pass
func _draw_player_goal() -> void: pass
func _default_rail_train_state() -> Dictionary: return {}
func _scan_rail_side(start_cell: Vector2i, direction: int) -> Dictionary: return {}
func _rail_station_has_only_route_link(station: Vector2i, link_direction: int) -> bool: return false
func _build_rail_route(start_cell: Vector2i, direction: int) -> Dictionary: return {}
func _can_place_rail_locomotive(cell: Vector2i) -> bool: return false
func _place_rail_locomotive(cell: Vector2i) -> void: pass
func _rail_train_station_at_index(track_index: int) -> Vector2i: return Vector2i.ZERO
func _begin_rail_train_trip() -> void: pass
func _save_game() -> void: pass
func _interact_farm_plot(cell: Vector2i) -> void: pass
func _eat_field_food() -> void: pass
func _nearest_market_trader_id() -> String: return ""
func _market_access_message() -> String: return ""
func _toggle_village_market() -> void: pass
func _close_village_market(message: String) -> void: pass
func _handle_market_input(keycode: int) -> void: pass
func _toggle_element_catalog() -> void: pass
func _handle_element_catalog_input(keycode: int) -> void: pass
func _element_catalog_hud_text() -> String: return ""
func _market_offers() -> Array[Dictionary]: return []
func _trade_market_offer() -> bool: return false
func _market_hud_text() -> String: return ""
func _interact_villager() -> void: pass
func _toggle_villager_work_contract() -> void: pass
func _nearest_free_smelter(villager: Dictionary) -> Vector2i: return Vector2i.ZERO
func _smelter_worker_target(cell: Vector2i) -> Vector2: return Vector2.ZERO
func _farm_plot_worker_target(cell: Vector2i) -> Vector2: return Vector2.ZERO
func _worksite_worker_target(cell: Vector2i) -> Vector2: return Vector2.ZERO
func _smelter_has_assigned_worker(cell: Vector2i) -> bool: return false
func _initialize_element_catalog() -> void: pass
func _element_item_id(atomic_number: int, symbol: String) -> String: return ""
func _element_product_id(atomic_number: int, symbol: String) -> String: return ""
func _element_source_name(source: String) -> String: return ""
func _element_info_for_item(item_id: String) -> Dictionary: return {}
func _element_trade_price(item_id: String) -> int: return 0
func _mark_element_discovered(item_id: String) -> void: pass
func _element_catalog_discovery_count() -> int: return 0
func _toggle_orbital_map() -> void: pass
func _update_orbital_camera() -> void: pass
func _generate_world() -> void: pass
func _ensure_lava_patch(noise: FastNoiseLite) -> void: pass
func _ensure_frozen_patch(noise: FastNoiseLite) -> void: pass
func _biome_from_signal(signal_value: float) -> String: return ""
func _resource_spawn_multiplier(biome: String, resource_kind: String) -> float: return 0.0
func _biome_name_at_cell(cell: Vector2i) -> String: return ""
func _is_cold_unheated(cell: Vector2i) -> bool: return false
func _initialize_village_raid() -> void: pass
func _set_resource(cell: Vector2i, kind: String, amount: int) -> void: pass
func _interact_surface_target() -> void: pass
func _nearest_power_generator_cell(position: Vector2, max_distance: float) -> Vector2i: return Vector2i.ZERO
func _nearest_orbital_launch_pad(position: Vector2, max_distance: float) -> Vector2i: return Vector2i.ZERO
func _nearest_storage_depot(position: Vector2, max_distance: float) -> Vector2i: return Vector2i.ZERO
func _nearest_belt_splitter_cell(position: Vector2, max_distance: float) -> Vector2i: return Vector2i.ZERO
func _nearest_belt_merger_cell(position: Vector2, max_distance: float) -> Vector2i: return Vector2i.ZERO
func _nearest_smelter_cell(position: Vector2, max_distance: float) -> Vector2i: return Vector2i.ZERO
func _cycle_smelter_recipe(cell: Vector2i) -> void: pass
func _cycle_belt_merger_priority(cell: Vector2i) -> void: pass
func _configure_belt_splitter_filter(cell: Vector2i) -> void: pass
func _collect_storage_depot(cell: Vector2i) -> void: pass
func _cycle_storage_depot_output_filter() -> void: pass
func _next_stored_filter_item(stored_items: Dictionary, current_filter: String) -> String: return ""
func _refuel_power_generator(cell: Vector2i) -> void: pass
func _launch_survey_satellite(cell: Vector2i) -> void: pass
func _nearest_farm_plot(position: Vector2, max_distance: float) -> Vector2i: return Vector2i.ZERO
func _advance_factory_extraction(cell: Vector2i, building: Dictionary, kind: String, delta: float, powered_consumers: Dictionary) -> bool: return false
func _advance_factory_logistics(cell: Vector2i, building: Dictionary, kind: String, delta: float) -> bool: return false
func _nearest_free_farm_plot(villager: Dictionary) -> Vector2i: return Vector2i.ZERO
func _farm_plot_has_assigned_worker(cell: Vector2i) -> bool: return false
func _villager_job_matches_building(villager: Dictionary, cell: Vector2i) -> bool: return false
func _villager_meets_work_requirements(villager: Dictionary) -> bool: return false
func _villager_job_target(villager: Dictionary, cell: Vector2i) -> Vector2: return Vector2.ZERO
func _active_smelter_worker(cell: Vector2i) -> Dictionary: return {}
func _active_farm_worker(cell: Vector2i) -> Dictionary: return {}
func _clear_villager_work_contracts(cell: Vector2i) -> void: pass
func _validate_villager_job_assignments() -> void: pass
func _intimidate_nearest_villager() -> void: pass
func _decide_creature_behavior(creature_id: String, creature: Dictionary) -> void: pass
func _creature_choose_roam_target(creature: Dictionary) -> void: pass
func _closest_wild_prey(position: Vector2, max_distance: float, ignore_id: String) -> String: return ""
func _closest_wild_creature(position: Vector2, max_distance: float, required_template: String, ignore_id: String) -> String: return ""
func _move_creature_position(position: Vector2, target: Vector2, speed: float, delta: float) -> Vector2: return Vector2.ZERO
func _find_open_creature_position(position: Vector2) -> Vector2: return Vector2.ZERO
func _is_wild_walkable(position: Vector2) -> bool: return false
func _craft_bio_capsule() -> void: pass
func _craft_bond_charm() -> void: pass
func _toggle_bond_charm() -> void: pass
func _craft_bond_tonic() -> void: pass
func _use_bond_tonic() -> void: pass
func _creature_level(creature: Dictionary) -> int: return 0
func _creature_affinity(template: String) -> String: return ""
func _has_creature_affinity_advantage(attacker: Dictionary, defender: Dictionary) -> bool: return false
func _player_attack() -> void: pass
func _attack_nearest_wild_creature() -> void: pass
func _advance_wildlife(delta: float) -> void: pass
func _advance_companion_recovery(delta: float) -> void: pass
func _advance_village(delta: float) -> void: pass
func _village_raid_is_eligible() -> bool: return false
func _advance_village_raid(delta: float) -> void: pass
func _start_village_raid() -> void: pass
func _spawn_village_raiders() -> void: pass
func _advance_village_tower(delta: float) -> void: pass
func _resolve_village_raid(result: String) -> void: pass
func _set_village_sheltering(is_sheltering: bool) -> void: pass
func _attack_nearest_raid_unit() -> bool: return false
func _village_phase_for_clock(clock_value: float) -> String: return ""
func _villager_phase_target(villager: Dictionary, phase: String) -> Vector2: return Vector2.ZERO
func _nearest_villager(position: Vector2, max_distance: float) -> String: return ""
func _advance_factory_processing(cell: Vector2i, building: Dictionary, kind: String, delta: float) -> bool: return false
func _village_hud_text() -> String: return ""
func _vehicle_hud_text() -> String: return ""
func _farm_plot_hud_text() -> String: return ""
func _refresh_hud() -> void: pass
func _fluid_factory_status() -> String: return ""
func _world_to_cell(world_position: Vector2) -> Vector2i: return Vector2i.ZERO
func _cell_center(cell: Vector2i) -> Vector2: return Vector2.ZERO
func _layer_name() -> String: return ""
func _village_raid_distance_tiles() -> float: return 0.0
func _raid_direction_text() -> String: return ""
func _building_cost(kind: String) -> Dictionary: return {}
func _villager_role_name(role: String) -> String: return ""
func _building_name(kind: String) -> String: return ""
func _item_name(kind: String) -> String: return ""
func _direction_name(index: int) -> String: return ""
func _cost_text(cost: Dictionary) -> String: return ""
func _load_game() -> void: pass
func _create_hud() -> void: pass
func _local_cargo_route() -> Dictionary: return {}
func _active_cargo_ship() -> Dictionary: return {}
func _inspect_active_cargo_ship() -> bool: return false
func _cargo_interception_status(shipment_id: String) -> Dictionary: return {}
func _attack_cargo_shipment(shipment_id: String) -> bool: return false
func _cargo_boarding_status(shipment_id: String) -> Dictionary: return {}
func _board_cargo_shipment(shipment_id: String) -> bool: return false
func _serialize_ship_cargo_log() -> Array[Dictionary]: return []
func _deserialize_ship_cargo_log(payload: Dictionary, saved_version: int) -> void: pass
func _open_orbital_outpost() -> void: pass
func _close_orbital_outpost() -> void: pass
func _on_orbital_outpost_action(action: String) -> void: pass
func _orbital_outpost_data() -> Dictionary: return {}
func _serialize_orbital_outpost() -> Dictionary: return {}
func _deserialize_orbital_outpost(payload: Dictionary, saved_version: int) -> void: pass
func _wildlife_hud_text() -> String: return ""
func _merger_priority_label(priority: int) -> String: return ""
func _normalize_storage_buffer(value: Variant) -> Dictionary: return {}
func _storage_buffer_count(stored_items: Dictionary) -> int: return 0
func _next_storage_output_item(stored_items: Dictionary, start_index: int) -> Dictionary: return {}
func _storage_depot_output_choice(stored_items: Dictionary, start_index: int, output_filter: String) -> Dictionary: return {}
func _factory_status() -> String: return ""
func _serialize_wild_creature(creature: Dictionary) -> Dictionary: return {}
func _serialize_companion(creature: Dictionary) -> Dictionary: return {}
func _deserialize_wild_creature(row: Dictionary) -> Dictionary: return {}
func _creature_attack_damage(attacker: Dictionary, defender: Dictionary, base_damage: int, use_charm: bool = false) -> int: return 0
func _capture_nearest_creature() -> void: pass
func _cycle_companion() -> void: pass
func _companion_index(creature_id: String) -> int: return 0
func _start_creature_battle() -> void: pass
func _advance_creature_battle(delta: float) -> void: pass
func _use_weapon_skill() -> void: pass
func _can_hit_boss(reach: float) -> bool: return false
func _damage_boss(amount: int) -> void: pass
func _damage_player(amount: int) -> void: pass
func _craft_copper_wire() -> void: pass
func _craft_circuit() -> void: pass
func _rail_train_uses_cell(cell: Vector2i) -> bool: return false
func _remove_building(cell: Vector2i) -> void: pass
func _remove_city_building(cell: Vector2i) -> void: pass
func _draw_village() -> void: pass
func _draw_city_buildings() -> void: pass
func _draw_vehicle() -> void: pass
func _draw_raid_units() -> void: pass
func _draw_villager(position: Vector2, villager: Dictionary) -> void: pass
func _draw_resource(cell: Vector2i, tile_rect: Rect2) -> void: pass
func _draw_periodic_element_deposit(center: Vector2, element: Dictionary) -> void: pass
func _draw_cave_ore_pillar(center: Vector2, kind: String) -> void: pass
func _draw_cave_entrance(tile_rect: Rect2) -> void: pass
func _draw_dungeon_marker(cell: Vector2i, tile_rect: Rect2) -> void: pass
func _draw_boss() -> void: pass
func _draw_wildlife() -> void: pass
func _draw_creature_actor(position: Vector2, creature: Dictionary, is_companion: bool, displayed_health: int = -1) -> void: pass
func _rebuild_cave_resource_pillars() -> void: pass
func _generate_silicon_deposits() -> void: pass
func _is_valid_silicon_spawn(cell: Vector2i) -> bool: return false
func _generate_aluminum_deposits() -> void: pass
func _is_valid_aluminum_spawn(cell: Vector2i) -> bool: return false
func _generate_periodic_element_deposits() -> void: pass
func _periodic_element_biome_affinity(element: Dictionary) -> String: return ""
func _is_valid_periodic_element_spawn(cell: Vector2i) -> bool: return false
func _generate_oil_deposits() -> void: pass
func _oil_cell_has_clear_lane(cell: Vector2i) -> bool: return false
func _oil_cell_can_host_building(cell: Vector2i) -> bool: return false
func _surface_reachable_cells(start: Vector2i) -> Dictionary: return {}
func _generate_dungeon() -> void: pass
func _generate_wildlife() -> void: pass
func _deserialize_companion(row: Dictionary) -> Dictionary: return {}
func _serialize_creature_battle() -> Dictionary: return {}
func _deserialize_creature_battle(value: Variant) -> Dictionary: return {}
func _vector_to_array(value: Variant) -> Array[float]: return []
func _array_to_vector(value: Variant, fallback: Vector2) -> Vector2: return Vector2.ZERO
func _serialize_villager(villager: Dictionary) -> Dictionary: return {}
func _deserialize_villager(row: Dictionary, generated: Dictionary, saved_version: int = 28) -> Dictionary: return {}
func _serialize_raid_unit(unit: Dictionary) -> Dictionary: return {}
func _deserialize_raid_unit(row: Dictionary) -> Dictionary: return {}
func _deserialize_village_raid(value: Variant, generated: Dictionary) -> Dictionary: return {}
func _serialize_rail_train() -> Dictionary: return {}
func _array_to_cell(value: Variant, fallback: Vector2i) -> Vector2i: return Vector2i.ZERO
func _deserialize_rail_train(value: Variant) -> Dictionary: return {}
func _serialize_vehicle_state() -> Dictionary: return {}
func _deserialize_vehicle_state(value: Variant) -> Dictionary: return {}
func _find_wildlife_spawn(rng: RandomNumberGenerator, occupied: Array[Vector2i], template: String) -> Vector2i: return Vector2i.ZERO
func _wildlife_habitat_weight(template: String, cell: Vector2i) -> float: return 0.0
func _is_biome_border(cell: Vector2i) -> bool: return false
func _is_valid_wildlife_spawn(cell: Vector2i, occupied: Array[Vector2i]) -> bool: return false
func _make_creature(template: String, species_seed: int, spawn: Vector2i) -> Dictionary: return {}
func _creature_template_stats(template: String, species_seed: int) -> Dictionary: return {}
func _generated_creature_name(species_seed: int) -> String: return ""
func _generate_village() -> void: pass
func _find_village_center() -> Vector2i: return Vector2i.ZERO
func _is_valid_village_site(center: Vector2i) -> bool: return false
func _rotate_village_offset(offset: Vector2i, rotations: int) -> Vector2i: return Vector2i.ZERO
func _generated_villager_name(name_seed: int) -> String: return ""
func _generated_intelligent_species(species_seed: int) -> Dictionary: return {}
func is_walkable(world_position: Vector2) -> bool: return false
func _is_cave_wall(cell: Vector2i) -> bool: return false
func _tile_color(cell: Vector2i) -> Color: return Color()
func _draw_lava_foundation(tile_rect: Rect2) -> void: pass
func _has_advanced_drill() -> bool: return false
func _power_cell_before(a: Vector2i, b: Vector2i) -> bool: return false
func _is_power_consumer(kind: String) -> bool: return false
func _building_needs_heat(kind: String) -> bool: return false
func _advance_power_grid(delta: float) -> Dictionary: return {}
func _power_grid_hud_text() -> String: return ""
func _fuel_logistics_hud_text() -> String: return ""
func _advance_factory(delta: float) -> void: pass
func _ore_buffer_count(ore_buffer: Dictionary) -> int: return 0
func _first_buffered_ore(ore_buffer: Dictionary) -> String: return ""
func _smelter_product(ore_buffer: Dictionary, mode: String = "automatic") -> String: return ""
func _smelter_input_ores(ore_buffer: Dictionary, product_kind: String) -> Array: return []
func _normalize_smelter_recipe_mode(value: Variant) -> String: return ""
func _smelter_recipe_mode_name(mode: String) -> String: return ""
func _smelter_recipe_badge_text(mode: String) -> String: return ""
func _smelter_recipe_badge_rect(tile_rect: Rect2, output_direction: Vector2i) -> Rect2: return Rect2()
func _normalize_circuit_input_buffer(value: Variant) -> Dictionary: return {}
func _circuit_wire_count(input_buffer: Dictionary) -> int: return 0
func _circuit_recipe_ready(input_buffer: Dictionary) -> bool: return false
func _splitter_output_directions(direction: int) -> Array[int]: return []
func _is_belt_kind(kind: String) -> bool: return false
func _merger_input_directions(direction: int) -> Array[int]: return []
func _is_crossing_flow_direction(direction: int, horizontal: bool) -> bool: return false
func _advance_belt_crossing_channel(cell: Vector2i, building: Dictionary, cargo_key: String, direction_key: String, next_input_key: String, input_directions: Array) -> void: pass
func _advance_rail_train(delta: float) -> void: pass
func _rail_train_world_position() -> Vector2: return Vector2.ZERO
func _draw_rail_train() -> void: pass
func _rail_train_hud_text() -> String: return ""
func _select_building(kind: String) -> void: pass
func _place_building(cell: Vector2i) -> void: pass
func _can_place_lava_foundation(cell: Vector2i) -> bool: return false
func _place_lava_foundation(cell: Vector2i) -> void: pass
func _default_vehicle_state() -> Dictionary: return {}
func _can_place_rover(cell: Vector2i) -> bool: return false
func _place_rover(cell: Vector2i) -> void: pass
func _vehicle_is_mounted() -> bool: return false
func _is_near_vehicle() -> bool: return false
func _toggle_vehicle() -> void: pass
func _refuel_vehicle() -> void: pass
func _refuel_rail_train() -> void: pass
func _vehicle_movement_multiplier() -> float: return 0.0
func _advance_vehicle_fuel(delta: float, moved: bool) -> void: pass
func _remove_rover(cell: Vector2i) -> void: pass
func _place_city_building(cell: Vector2i) -> void: pass
func _city_building_count(kind: String) -> int: return 0
func _village_defense_rating() -> int: return 0
func _mine_at_mouse() -> void: pass
func _mine_cell(cell: Vector2i) -> bool: return false
func _toggle_cave_layer() -> void: pass
func _advance_combat(delta: float) -> void: pass
func _advance_boss(delta: float) -> void: pass
