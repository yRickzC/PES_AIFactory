extends SceneTree

func _initialize() -> void: pass
func _run_checks() -> void: pass
func _build_line(game: Node, deposit_cell: Vector2i, direction_index: int = 0) -> bool: return false
func _wait_for_count(game: Node, item: String, target: int, max_ticks: int) -> bool: return false
func _cell_center(cell: Vector2i) -> Vector2: return Vector2.ZERO
func _dungeon_layout_is_valid(game: Node) -> bool: return false
func _verify_city_defense(game: Node) -> bool: return false
func _find_city_test_cell(game: Node) -> Vector2i: return Vector2i.ZERO
func _verify_vehicle(game: Node) -> bool: return false
func _verify_villager_employment(game: Node) -> bool: return false
func _verify_farming(game: Node) -> bool: return false
func _verify_farmer_employment(game: Node) -> bool: return false
func _find_farm_test_cell(game: Node, origin: Vector2) -> Vector2i: return Vector2i.ZERO
func _find_vehicle_test_cell(game: Node) -> Vector2i: return Vector2i.ZERO
func _verify_local_market(game: Node) -> bool: return false
func _verify_oil_industry(game: Node) -> bool: return false
func _crude_deposit_snapshot(game: Node) -> Dictionary: return {}
func _find_generator_covering_consumers(game: Node, first_consumer: Vector2i, second_consumer: Vector2i) -> Vector2i: return Vector2i.ZERO
func _verify_power_grid(game: Node) -> bool: return false
func _verify_fuel_belt_logistics(game: Node) -> bool: return false
func _verify_electric_drilling(game: Node) -> bool: return false
func _verify_copper_wire_mill(game: Node) -> bool: return false
func _verify_wire_output_logistics(game: Node) -> bool: return false
func _verify_circuit_assembler(game: Node) -> bool: return false
func _verify_nickel_wire_and_circuit(game: Node) -> bool: return false
func _verify_circuit_assembler_belt_output(game: Node) -> bool: return false
func _verify_storage_depot(game: Node) -> bool: return false
func _verify_storage_depot_output(game: Node) -> bool: return false
func _verify_storage_depot_output_filter(game: Node) -> bool: return false
func _verify_rail_train(game: Node) -> bool: return false
func _verify_belt_splitter(game: Node) -> bool: return false
func _verify_belt_merger(game: Node) -> bool: return false
func _verify_belt_merger_priority(game: Node) -> bool: return false
func _verify_belt_splitter_filter(game: Node) -> bool: return false
func _verify_fast_belt(game: Node) -> bool: return false
func _verify_smelter_steel_alloy(game: Node) -> bool: return false
func _ore_buffer_count_for_test(ore_buffer: Dictionary) -> int: return 0
func _verify_smelter_recipe_modes(game: Node) -> bool: return false
func _verify_nichrome_alloy(game: Node) -> bool: return false
func _verify_bronze_locomotive(game: Node) -> bool: return false
func _verify_lava_foundations(game: Node) -> bool: return false
func _verify_environmental_heaters(game: Node) -> bool: return false
func _verify_orbital_survey(game: Node) -> bool: return false
func _verify_silicon_save_migration(game: Node) -> bool: return false
func _verify_aluminum_save_migration(game: Node) -> bool: return false
func _verify_periodic_catalog(game: Node) -> bool: return false
func _verify_belt_crossing(game: Node) -> bool: return false
func _storage_count_for_test(stored_items: Dictionary) -> int: return 0
func _test_factory_building(kind: String, direction: int = 0) -> Dictionary: return {}
func _first_crude_deposit_cell(game: Node) -> Vector2i: return Vector2i.ZERO
func _expect(condition: bool, message: String) -> bool: return false
func _verify_core_01() -> bool: return false
func _verify_core_02() -> bool: return false
func _verify_core_03() -> bool: return false
func _verify_core_04() -> bool: return false
