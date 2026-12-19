extends Node2D

const TILE_SIZE: float = 32.0
const WORLD_SIZE: int = 80
const DEFAULT_SEED: int = 73421
const PERIODIC_ELEMENT_DATA_PATH: String = "res://data/periodic_elements.json"
const PLAYER_MAX_HP: int = 6
const BOSS_MAX_HP: int = 8
const TERRAIN_GRASS: int = 0
const TERRAIN_WATER: int = 1
const TERRAIN_ROCK: int = 2
const TERRAIN_LAVA: int = 3
const BIOME_FOREST: String = "forest"
const BIOME_DESERT: String = "desert"
const BIOME_HIGHLANDS: String = "highlands"
const BIOME_VOLCANIC: String = "volcanic"
const BIOME_FROZEN: String = "frozen"
const BIOME_NAMES: Dictionary = {
	BIOME_FOREST: "Floresta",
	BIOME_DESERT: "Deserto",
	BIOME_HIGHLANDS: "Terras altas",
	BIOME_VOLCANIC: "Vulcânico",
	BIOME_FROZEN: "Congelado",
}
const BIOME_RESOURCE_MULTIPLIERS: Dictionary = {
	BIOME_FOREST: {"wood": 1.7, "stone": 0.8, "copper_ore": 0.8, "carbon_ore": 0.8, "iron_ore": 0.7, "silicon_ore": 0.35, "aluminum_ore": 0.7},
	BIOME_DESERT: {"wood": 0.35, "stone": 1.1, "copper_ore": 1.55, "carbon_ore": 1.55, "iron_ore": 0.85, "silicon_ore": 1.5, "aluminum_ore": 1.45},
	BIOME_HIGHLANDS: {"wood": 0.65, "stone": 1.45, "copper_ore": 0.85, "carbon_ore": 0.85, "iron_ore": 1.6, "silicon_ore": 1.15, "aluminum_ore": 1.0},
	BIOME_VOLCANIC: {"wood": 0.1, "stone": 1.8, "copper_ore": 1.15, "carbon_ore": 1.2, "iron_ore": 1.4, "silicon_ore": 0.8, "aluminum_ore": 1.25},
	BIOME_FROZEN: {"wood": 0.35, "stone": 1.2, "copper_ore": 0.9, "carbon_ore": 1.2, "iron_ore": 1.1, "silicon_ore": 1.35, "aluminum_ore": 0.9},
}
const LEGACY_ORE_KINDS: Array[String] = ["copper_ore", "carbon_ore", "iron_ore", "silicon_ore", "aluminum_ore"]
const LEGACY_ORE_TO_PRODUCT: Dictionary = {
	"copper_ore": "copper_plate",
	"carbon_ore": "copper_plate",
	"iron_ore": "iron_plate",
	"silicon_ore": "silicon_wafer",
	"aluminum_ore": "aluminum_plate",
}
const LEGACY_ELEMENT_ITEM_IDS: Dictionary = {"C": "carbon_ore", "Al": "aluminum_ore", "Si": "silicon_ore", "Fe": "iron_ore", "Cu": "copper_ore"}
const LEGACY_ELEMENT_PRODUCT_IDS: Dictionary = {"C": "copper_plate", "Al": "aluminum_plate", "Si": "silicon_wafer", "Fe": "iron_plate", "Cu": "copper_plate"}
const NICKEL_ORE_ID: String = "element_028_ni_ore"
const NICKEL_INGOT_ID: String = "element_028_ni_ingot"
const CHROMIUM_ORE_ID: String = "element_024_cr_ore"
const TIN_ORE_ID: String = "element_050_sn_ore"
const BRONZE_BAR_ID: String = "bronze_bar"
const SMELTER_RECIPE_MODES: Array[String] = ["automatic", "copper_plate", "iron_plate", "steel_plate", "silicon_wafer", "aluminum_plate", "nichrome_bar", "bronze_bar"]
const DIRECTIONS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]
const WILDLIFE_SPAWN_SEQUENCE: Array[String] = ["grazer", "grazer", "grazer", "skitter", "skitter", "stalker", "stalker"]
const CREATURE_NAME_PREFIXES: Array[String] = ["va", "mo", "ki", "ra", "zu", "te", "lo", "shi"]
const CREATURE_NAME_MIDDLES: Array[String] = ["na", "ri", "vo", "ka", "lu", "mi", "sha", "do"]
const CREATURE_NAME_SUFFIXES: Array[String] = ["ri", "mon", "tek", "va", "shi", "no", "lum", "ra"]
const CREATURE_BATTLE_RADIUS: float = 8.0 * TILE_SIZE
const CREATURE_BOND_SKILL_THRESHOLD: int = 2
const CREATURE_EVOLUTION_THRESHOLD: int = 4
const CREATURE_EVOLUTION_HEALTH_BONUS: int = 2
const CREATURE_TONIC_COOLDOWN: float = 4.0
const CREATURE_TONIC_HEAL: int = 2
const VILLAGE_DAY_LENGTH: float = 240.0
const VILLAGE_NPC_ROLES: Array[String] = ["farmer", "blacksmith", "trader", "scout"]
const WILDLIFE_HABITAT_WEIGHTS: Dictionary = {
	"grazer": {BIOME_FOREST: 1.0, BIOME_DESERT: 0.18, BIOME_HIGHLANDS: 0.78, BIOME_VOLCANIC: 0.28, BIOME_FROZEN: 0.62},
	"skitter": {BIOME_FOREST: 0.42, BIOME_DESERT: 1.0, BIOME_HIGHLANDS: 0.25, BIOME_VOLCANIC: 0.18, BIOME_FROZEN: 0.44},
	"stalker": {BIOME_FOREST: 0.84, BIOME_DESERT: 0.32, BIOME_HIGHLANDS: 0.84, BIOME_VOLCANIC: 0.24, BIOME_FROZEN: 0.7},
}
const VILLAGER_NAME_PREFIXES: Array[String] = ["Aru", "Bel", "Cai", "Daro", "Ena", "Feli", "Gora", "Ivo", "Luma", "Miri"]
const VILLAGER_NAME_SUFFIXES: Array[String] = ["nari", "veth", "lora", "dun", "savi", "melo", "rune", "tali", "voren", "kesh"]
const INTELLIGENT_SPECIES_PREFIXES: Array[String] = ["ka", "ve", "lo", "zi", "ra", "mu", "tha", "shi", "dre", "no", "ela", "qui"]
const INTELLIGENT_SPECIES_MIDDLES: Array[String] = ["na", "ri", "vo", "ka", "lu", "mi", "sha", "do", "ze", "ta", "qua", "bro"]
const INTELLIGENT_SPECIES_SUFFIXES: Array[String] = ["ri", "mon", "tek", "va", "shi", "no", "lum", "ra", "eth", "ka", "veth", "zen"]
const INTELLIGENT_SPECIES_PALETTES: Array[Color] = [Color("e3c69d"), Color("c88f68"), Color("8aab8a"), Color("77aeb4"), Color("a58cc4"), Color("d4ba72"), Color("ad7681"), Color("7e98c3")]
const INTELLIGENT_SPECIES_FORMS: Array[String] = ["long_ears", "horns", "crest", "frills"]
const VILLAGE_SOCIAL_OFFSETS: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1)]
const BLACKSMITH_REPUTATION_REQUIREMENT: int = 20
const BLACKSMITH_RELATIONSHIP_REQUIREMENT: int = 15
const BLACKSMITH_SMELTER_RADIUS_TILES: float = 10.0
const BLACKSMITH_SMELTER_SPEED_MULTIPLIER: float = 1.5
const FARMER_PLOT_RADIUS_TILES: float = 10.0
const FARM_CROP_GROW_SECONDS: float = 90.0
const FARM_FOOD_HEAL: int = 2
const MARKET_ACCESS_RADIUS_TILES: float = 1.6
const MARKET_BUY_OFFERS: Array[Dictionary] = [
	{"item": "wood", "price": 4},
	{"item": "stone", "price": 4},
	{"item": "crop_seed", "price": 5},
	{"item": "field_food", "price": 4},
	{"item": "nichrome_bar", "price": 30},
	{"item": "nickel_wire", "price": 18},
	{"item": "bronze_bar", "price": 24},
]
const MARKET_SELL_OFFERS: Array[Dictionary] = [
	{"item": "field_food", "price": 2},
	{"item": "copper_plate", "price": 5},
	{"item": "iron_plate", "price": 8},
	{"item": "circuit", "price": 16},
	{"item": "nichrome_bar", "price": 20},
	{"item": "nickel_wire", "price": 12},
	{"item": "bronze_bar", "price": 16},
]
const CITY_BUILDING_COSTS: Dictionary = {
	"wall": {"wood": 2, "stone": 3},
	"watchtower": {"wood": 5, "stone": 4, "iron_plate": 1},
}
const VEHICLE_COSTS: Dictionary = {
	"rover": {"iron_plate": 6, "circuit": 2, "wood": 4},
	"rail_locomotive": {"steel_plate": 4, "circuit": 2, "bronze_bar": 2},
}
const VILLAGE_BUILD_RADIUS_TILES: int = 10
const VILLAGE_RAID_RADIUS_TILES: int = 16
const VILLAGE_RAID_WARNING_SECONDS: float = 12.0
const VILLAGE_RAID_TOWER_WARNING_BONUS: float = 8.0
const VILLAGE_RAIDER_HP: int = 4
const VILLAGE_RAIDER_SPEED: float = 42.0
const VEHICLE_FUEL_CAPACITY: int = 4
const VEHICLE_FUEL_SECONDS: float = 45.0
const VEHICLE_SPEED_MULTIPLIER: float = 1.6
const OIL_TANK_CAPACITY: int = 8
const PUMPJACK_SECONDS: float = 3.0
const FLUID_PIPE_SECONDS: float = 0.8
const REFINERY_SECONDS: float = 6.0
const ELECTRIC_DRILL_SECONDS: float = 0.55
const BELT_SECONDS: float = 0.65
const FAST_BELT_SECONDS: float = 0.35
const WIRE_MILL_SECONDS: float = 1.0
const CIRCUIT_ASSEMBLER_SECONDS: float = 1.5
const STORAGE_DEPOT_CAPACITY: int = 20
const BASE_STORAGE_ITEM_KINDS: Array = ["wood", "stone", "copper_ore", "carbon_ore", "iron_ore", "copper_plate", "iron_plate", "copper_wire", "circuit", "bio_capsule", "bond_charm", "bond_tonic", "crop_seed", "field_food", "credits", "crude_oil", "refined_fuel", "steel_plate", "silicon_ore", "silicon_wafer", "aluminum_ore", "aluminum_plate"]
const REFINED_FUEL_VALUE: int = 3
const RAIL_TRAIN_CAPACITY: int = 8
const RAIL_TRAIN_FUEL_CAPACITY: int = 4
const RAIL_TRAIN_TRANSFER_SECONDS: float = BELT_SECONDS
const RAIL_TRAIN_MOVE_SECONDS: float = BELT_SECONDS
const POWER_GENERATOR_CAPACITY: int = 2
const POWER_GENERATOR_CHARGE_CAPACITY: int = 6
const POWER_GENERATOR_SECONDS_PER_CHARGE: float = 60.0
const POWER_POLE_RANGE: int = 4
const POWER_CONSUMER_RANGE: int = 2
const HEATER_RANGE: int = 4
const ORBITAL_SATELLITE_COST: Dictionary = {
	"steel_plate": 2,
	"circuit": 4,
	"aluminum_plate": 3,
	"silicon_wafer": 2,
	"refined_fuel": 3,
}
const BUILDING_COSTS: Dictionary = {
	"drill": {"wood": 3, "stone": 4},
	"advanced_drill": {"circuit": 1, "iron_plate": 1, "steel_plate": 1, "silicon_wafer": 1, "nichrome_bar": 1, "stone": 4},
	"electric_drill": {"iron_plate": 3, "circuit": 2},
	"heater": {"steel_plate": 2, "circuit": 1},
	"orbital_launch_pad": {"steel_plate": 6, "circuit": 3, "aluminum_plate": 2},
	"lava_foundation": {"steel_plate": 2, "nichrome_bar": 1},
	"belt": {"wood": 1, "stone": 1},
	"fast_belt": {"iron_plate": 2, "circuit": 1, "aluminum_plate": 1},
	"belt_splitter": {"iron_plate": 2, "circuit": 1},
	"belt_merger": {"iron_plate": 2, "circuit": 1},
	"belt_crossing": {"iron_plate": 2, "circuit": 1},
	"rail_track": {"iron_plate": 1, "wood": 1},
	"smelter": {"wood": 2, "stone": 3},
	"wire_mill": {"iron_plate": 2, "circuit": 1},
	"circuit_assembler": {"iron_plate": 2, "circuit": 1},
	"storage_depot": {"wood": 4, "stone": 2},
	"farm_plot": {"wood": 2, "stone": 1},
	"pumpjack": {"iron_plate": 2, "circuit": 1},
	"fluid_pipe": {"iron_plate": 1, "copper_plate": 1},
	"oil_tank": {"iron_plate": 3, "stone": 2},
	"refinery": {"iron_plate": 4, "circuit": 2},
	"power_generator": {"iron_plate": 3, "circuit": 1},
	"power_pole": {"copper_wire": 2, "wood": 1},
}

@onready var player: Node2D = $Player
@onready var camera: Camera2D = $Player/Camera2D
var normal_camera_zoom: Vector2 = Vector2.ONE
var orbital_survey_unlocked: bool = false
var orbital_map_active: bool = false

var world_seed: int = DEFAULT_SEED
var spawn_cell: Vector2i = Vector2i(40, 40)
var cave_entrance: Vector2i = Vector2i(42, 40)
var current_layer: String = "surface"
var selected_building: String = ""
var direction_index: int = 0
var goal_complete: bool = false
var status_message: String = "Colha madeira e pedra; depois automatize o cobre."

var terrain: Dictionary = {}
var biomes: Dictionary = {}
var lava_foundations: Dictionary = {}
var resources: Dictionary = {}
var cave_resource_pillars: Dictionary = {}
var buildings: Dictionary = {}
var ORE_KINDS: Array[String] = []
var ORE_TO_PLATE: Dictionary = {}
var STORAGE_ITEM_KINDS: Array = []
var periodic_elements: Array[Dictionary] = []
var periodic_element_by_id: Dictionary = {}
var periodic_element_by_product_id: Dictionary = {}
var discovered_elements: Dictionary = {}
var element_catalog_open: bool = false
var element_catalog_selection: int = 0
var rail_train: Dictionary = {"exists": false, "route": [], "cargo": [], "fuel": 0}
var terrain_noise: FastNoiseLite
var copper_noise: FastNoiseLite
var carbon_noise: FastNoiseLite
var iron_noise: FastNoiseLite
var cave_noise: FastNoiseLite
var inventory: Dictionary = {
	"wood": 4, "stone": 4,
	"copper_ore": 0, "carbon_ore": 0, "iron_ore": 0, "silicon_ore": 0, "aluminum_ore": 0,
	"copper_plate": 0, "iron_plate": 0, "steel_plate": 0, "copper_wire": 0, "circuit": 0,
	"silicon_wafer": 0, "aluminum_plate": 0,
	"bio_capsule": 0,
	"bond_charm": 0, "bond_tonic": 0,
	"crop_seed": 1, "field_food": 0, "credits": 0,
	"crude_oil": 0, "refined_fuel": 0,
	"nichrome_bar": 0,
	"nickel_wire": 0,
	"bronze_bar": 0,
}
var market_open: bool = false
var market_side: String = "buy"
var market_selection: int = 0
var power_consumer_states: Dictionary = {}
var power_grid_status: Dictionary = {"capacity": 0, "demand": 0, "powered": 0, "unpowered": 0, "unconnected": 0}
var hud_label: Label
var hud_panel: Panel
var raid_alarm_player: AudioStreamPlayer
var cave_carved_cells: Dictionary = {}
var dungeon_floor_cells: Dictionary = {}
var dungeon_wall_cells: Dictionary = {}
var dungeon_center: Vector2i = Vector2i.ZERO
var dungeon_gate_cell: Vector2i = Vector2i.ZERO
var dungeon_reward_cell: Vector2i = Vector2i.ZERO
var dungeon_layout_id: int = 0
var dungeon_id: String = ""
var boss_position: Vector2 = Vector2.ZERO
var boss_target: Vector2 = Vector2.ZERO
var boss_hp: int = BOSS_MAX_HP
var boss_defeated: bool = false
var boss_state: String = "idle"
var boss_state_timer: float = 0.0
var boss_pattern_index: int = 0
var boss_attack_kind: String = "charge"
var boss_telegraph_duration: float = 0.82
var successful_player_dodges: int = 0
var player_hp: int = PLAYER_MAX_HP
var player_hurt_timer: float = 0.0
var attack_cooldown: float = 0.0
var weapon_skill_cooldown: float = 0.0
var weapon_skill_level: int = 1
var wild_creatures: Dictionary = {}
var creature_catalog: Array[Dictionary] = []
var selected_companion_id: String = ""
var creature_battle: Dictionary = {}
var village_id: String = ""
var village_name: String = ""
var village_center: Vector2i = Vector2i.ZERO
var village_layout_id: int = 0
var village_buildings: Dictionary = {}
var city_buildings: Dictionary = {}
var village_paths: Dictionary = {}
var villagers: Dictionary = {}
var village_reputation: int = 0
var world_clock: float = 0.0
var world_day_count: int = 0
var village_discovered: bool = false
var city_integrity: int = 100
var village_raid: Dictionary = {}
var raid_units: Dictionary = {}
var raid_tower_timer: float = 0.0
var vehicle_state: Dictionary = {}
var blacksmith_id: String = ""
var blacksmith_upgrade_used: bool = false
var melee_damage_bonus: int = 0


func _ready() -> void:
	_initialize_element_catalog()
	_generate_world()
	player.position = _cell_center(spawn_cell)
	normal_camera_zoom = camera.zoom
	camera.position_smoothing_enabled = true
	camera.position_smoothing_speed = 7.0
	_create_hud()
	_refresh_hud()
	queue_redraw()


func _initialize_element_catalog() -> void:
	ORE_KINDS = LEGACY_ORE_KINDS.duplicate()
	ORE_TO_PLATE = LEGACY_ORE_TO_PRODUCT.duplicate(true)
	STORAGE_ITEM_KINDS = BASE_STORAGE_ITEM_KINDS.duplicate()
	periodic_elements.clear()
	periodic_element_by_id.clear()
	periodic_element_by_product_id.clear()
	var file := FileAccess.open(PERIODIC_ELEMENT_DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("Não foi possível abrir o catálogo periódico de elementos.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Array:
		push_error("O catálogo periódico não contém uma lista válida.")
		return
	for row_variant in parsed:
		if not row_variant is Dictionary:
			continue
		var element: Dictionary = row_variant.duplicate(true)
		var atomic_number := int(element.get("z", 0))
		var symbol := str(element.get("symbol", ""))
		if atomic_number < 1 or atomic_number > 118 or symbol.is_empty():
			continue
		var item_id := _element_item_id(atomic_number, symbol)
		var product_id := _element_product_id(atomic_number, symbol)
		element["item_id"] = item_id
		element["product_id"] = product_id
		periodic_elements.append(element)
		periodic_element_by_id[item_id] = element
		periodic_element_by_product_id[product_id] = element
		if not ORE_KINDS.has(item_id):
			ORE_KINDS.append(item_id)
		ORE_TO_PLATE[item_id] = product_id
		if not STORAGE_ITEM_KINDS.has(item_id):
			STORAGE_ITEM_KINDS.append(item_id)
		if not STORAGE_ITEM_KINDS.has(product_id):
			STORAGE_ITEM_KINDS.append(product_id)
		if not inventory.has(item_id):
			inventory[item_id] = 0
		if not inventory.has(product_id):
			inventory[product_id] = 0
	if not STORAGE_ITEM_KINDS.has("nichrome_bar"):
		STORAGE_ITEM_KINDS.append("nichrome_bar")
	if not STORAGE_ITEM_KINDS.has("nickel_wire"):
		STORAGE_ITEM_KINDS.append("nickel_wire")
	if not STORAGE_ITEM_KINDS.has(BRONZE_BAR_ID):
		STORAGE_ITEM_KINDS.append(BRONZE_BAR_ID)
	discovered_elements.clear()
	element_catalog_selection = 0


func _element_item_id(atomic_number: int, symbol: String) -> String:
	if LEGACY_ELEMENT_ITEM_IDS.has(symbol):
		return str(LEGACY_ELEMENT_ITEM_IDS[symbol])
	return "element_%03d_%s_ore" % [atomic_number, symbol.to_lower()]


func _element_product_id(atomic_number: int, symbol: String) -> String:
	if LEGACY_ELEMENT_PRODUCT_IDS.has(symbol):
		return str(LEGACY_ELEMENT_PRODUCT_IDS[symbol])
	return "element_%03d_%s_ingot" % [atomic_number, symbol.to_lower()]


func _element_source_name(source: String) -> String:
	match source:
		"volatile":
			return "volátil"
		"radioactive":
			return "radioativo"
		"anomaly":
			return "anomalia"
	return "mineral"


func _element_info_for_item(item_id: String) -> Dictionary:
	if periodic_element_by_id.has(item_id):
		return periodic_element_by_id[item_id]
	return periodic_element_by_product_id.get(item_id, {})


func _element_trade_price(item_id: String) -> int:
	var element: Dictionary = _element_info_for_item(item_id)
	if element.is_empty():
		return 0
	var atomic_number := int(element.get("z", 1))
	var source := str(element.get("source", "mineral"))
	var price := 2 + floori(float(atomic_number) / 8.0)
	if source == "volatile":
		price = maxi(2, price - 1)
	elif source == "radioactive":
		price += 5
	elif source == "anomaly":
		price += 10
	if periodic_element_by_product_id.has(item_id):
		price *= 2
	return clampi(price, 2, 99)


func _mark_element_discovered(item_id: String) -> void:
	if periodic_element_by_product_id.has(item_id):
		for element in periodic_elements:
			if str(element.get("product_id", "")) == item_id:
				discovered_elements[str(element.get("item_id", ""))] = true
		return
	if periodic_element_by_id.has(item_id):
		discovered_elements[item_id] = true


func _element_catalog_discovery_count() -> int:
	return discovered_elements.size()


func _process(delta: float) -> void:
	if market_open or element_catalog_open:
		_update_orbital_camera()
		_refresh_hud()
		queue_redraw()
		return
	_advance_factory(delta)
	_advance_combat(delta)
	_advance_wildlife(delta)
	_advance_village(delta)
	_advance_village_raid(delta)
	_update_orbital_camera()
	_refresh_hud()
	queue_redraw()


func _toggle_orbital_map() -> void:
	if current_layer != "surface":
		status_message = "A visão orbital só está disponível na superfície."
		return
	if not orbital_survey_unlocked:
		status_message = "Lance um satélite de levantamento para liberar a visão do planeta."
		return
	orbital_map_active = not orbital_map_active
	if orbital_map_active:
		var world_pixels := float(WORLD_SIZE) * TILE_SIZE
		var viewport_size := get_viewport_rect().size
		var map_zoom := minf(viewport_size.x / world_pixels, viewport_size.y / world_pixels)
		camera.position_smoothing_enabled = false
		camera.zoom = Vector2.ONE * map_zoom
		camera.global_position = Vector2(world_pixels * 0.5, world_pixels * 0.5)
		status_message = "Visão orbital ativada; Z volta à câmera do jogador."
	else:
		camera.zoom = normal_camera_zoom
		camera.position = Vector2.ZERO
		camera.position_smoothing_enabled = true
		status_message = "Visão orbital fechada."
	queue_redraw()


func _update_orbital_camera() -> void:
	if orbital_map_active:
		var world_pixels := float(WORLD_SIZE) * TILE_SIZE
		camera.global_position = Vector2(world_pixels * 0.5, world_pixels * 0.5)


func _input(event: InputEvent) -> void:
	if market_open:
		if event is InputEventKey and event.pressed and not event.echo:
			_handle_market_input(event.keycode)
		return
	if element_catalog_open:
		if event is InputEventKey and event.pressed and not event.echo:
			_handle_element_catalog_input(event.keycode)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if _vehicle_is_mounted() and not [KEY_V, KEY_E, KEY_F, KEY_ESCAPE, KEY_F6, KEY_F7].has(event.keycode):
			_toggle_vehicle()
			status_message = "Desça do rastreador para usar esta ação."
			return
		match event.keycode:
			KEY_E:
				if current_layer == "surface":
					_interact_surface_target()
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
				_select_building("refinery")
			KEY_F3:
				_select_building("power_generator")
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
			KEY_U:
				_toggle_bond_charm()
			KEY_Y:
				_craft_bond_tonic()
			KEY_H:
				_use_bond_tonic()
			KEY_N:
				_eat_field_food()
			KEY_G:
				_capture_nearest_creature()
			KEY_B:
				_start_creature_battle()
			KEY_TAB:
				_cycle_companion()
			KEY_SPACE:
				_player_attack()
			KEY_X:
				if current_layer == "cave":
					_use_weapon_skill()
			KEY_SHIFT:
				if current_layer == "cave":
					if player.try_dodge():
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
		if event.button_index == MOUSE_BUTTON_LEFT:
			if current_layer == "cave":
				_player_attack()
			elif current_layer == "surface" and not selected_building.is_empty():
				_place_building(target_cell)
			else:
				_player_attack()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_remove_building(target_cell)


func _generate_world() -> void:
	if market_open:
		_close_village_market("Mercado fechado ao gerar um mundo.")
	terrain.clear()
	biomes.clear()
	lava_foundations.clear()
	resources.clear()
	cave_resource_pillars.clear()
	buildings.clear()
	rail_train = _default_rail_train_state()
	power_consumer_states.clear()
	power_grid_status = {"capacity": 0, "demand": 0, "powered": 0, "unpowered": 0, "unconnected": 0}
	wild_creatures.clear()
	creature_catalog.clear()
	selected_companion_id = ""
	creature_battle.clear()
	village_id = ""
	village_name = ""
	village_center = Vector2i.ZERO
	village_layout_id = 0
	village_buildings.clear()
	city_buildings.clear()
	village_paths.clear()
	villagers.clear()
	village_reputation = 0
	world_clock = 0.0
	world_day_count = 0
	village_discovered = false
	city_integrity = 100
	village_raid.clear()
	raid_units.clear()
	raid_tower_timer = 0.0
	vehicle_state = _default_vehicle_state()
	blacksmith_id = ""
	blacksmith_upgrade_used = false
	melee_damage_bonus = 0

	terrain_noise = FastNoiseLite.new()
	terrain_noise.seed = world_seed
	terrain_noise.frequency = 0.055
	terrain_noise.fractal_octaves = 3
	var biome_noise := FastNoiseLite.new()
	biome_noise.seed = world_seed + 1307
	biome_noise.frequency = 0.038
	biome_noise.fractal_octaves = 2
	var lava_noise := FastNoiseLite.new()
	lava_noise.seed = world_seed + 1789
	lava_noise.frequency = 0.095
	lava_noise.fractal_octaves = 2

	copper_noise = FastNoiseLite.new()
	copper_noise.seed = world_seed + 41
	copper_noise.frequency = 0.13
	carbon_noise = FastNoiseLite.new()
	carbon_noise.seed = world_seed + 113
	carbon_noise.frequency = 0.12
	iron_noise = FastNoiseLite.new()
	iron_noise.seed = world_seed + 239
	iron_noise.frequency = 0.10

	cave_noise = FastNoiseLite.new()
	cave_noise.seed = world_seed + 907
	cave_noise.frequency = 0.11
	cave_noise.fractal_octaves = 2

	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed
	for y in range(WORLD_SIZE):
		for x in range(WORLD_SIZE):
			var cell := Vector2i(x, y)
			var height := terrain_noise.get_noise_2d(float(x), float(y))
			var tile := TERRAIN_GRASS
			if x < 2 or y < 2 or x >= WORLD_SIZE - 2 or y >= WORLD_SIZE - 2 or height < -0.30:
				tile = TERRAIN_WATER
			elif height > 0.34:
				tile = TERRAIN_ROCK
			var biome := _biome_from_signal(biome_noise.get_noise_2d(float(x), float(y)))
			if tile != TERRAIN_WATER and biome == BIOME_VOLCANIC and lava_noise.get_noise_2d(float(x), float(y)) > 0.42:
				tile = TERRAIN_LAVA
			terrain[cell] = tile
			biomes[cell] = biome

			if tile == TERRAIN_GRASS and rng.randf() < 0.028 * _resource_spawn_multiplier(biome, "wood"):
				_set_resource(cell, "wood", rng.randi_range(3, 5))
			elif tile == TERRAIN_ROCK and rng.randf() < 0.052 * _resource_spawn_multiplier(biome, "stone"):
				_set_resource(cell, "stone", rng.randi_range(3, 6))

			if tile != TERRAIN_WATER and not resources.has(cell):
				var copper_signal := copper_noise.get_noise_2d(float(x), float(y))
				var carbon_signal := carbon_noise.get_noise_2d(float(x), float(y))
				var iron_signal := iron_noise.get_noise_2d(float(x), float(y))
				if copper_signal > 0.53 and rng.randf() < 0.12 * _resource_spawn_multiplier(biome, "copper_ore"):
					_set_resource(cell, "copper_ore", rng.randi_range(14, 28))
				elif carbon_signal > 0.55 and rng.randf() < 0.13 * _resource_spawn_multiplier(biome, "carbon_ore"):
					_set_resource(cell, "carbon_ore", rng.randi_range(14, 28))
				elif iron_signal > 0.57 and rng.randf() < 0.13 * _resource_spawn_multiplier(biome, "iron_ore"):
					_set_resource(cell, "iron_ore", rng.randi_range(14, 28))

	# A small guaranteed clearing and starter resources keep this seed playable.
	for dy in range(-3, 4):
		for dx in range(-3, 4):
			var safe_cell := spawn_cell + Vector2i(dx, dy)
			terrain[safe_cell] = TERRAIN_GRASS
			biomes[safe_cell] = BIOME_FOREST
			if abs(dx) <= 1 and abs(dy) <= 1:
				resources.erase(safe_cell)

	_set_resource(spawn_cell + Vector2i(-2, 2), "wood", 6)
	_set_resource(spawn_cell + Vector2i(-2, -2), "stone", 6)
	var starter_ore := spawn_cell + Vector2i(5, 0)
	for dx in range(3, 9):
		for dy in range(-6, 7):
			var starter_platform := spawn_cell + Vector2i(dx, dy)
			terrain[starter_platform] = TERRAIN_GRASS
			biomes[starter_platform] = BIOME_FOREST
			resources.erase(starter_platform)
	terrain[starter_ore] = TERRAIN_ROCK
	_set_resource(starter_ore, "copper_ore", 24)
	var starter_carbon := spawn_cell + Vector2i(5, -4)
	var starter_iron := spawn_cell + Vector2i(5, 4)
	terrain[starter_carbon] = TERRAIN_ROCK
	terrain[starter_iron] = TERRAIN_ROCK
	_set_resource(starter_carbon, "carbon_ore", 24)
	_set_resource(starter_iron, "iron_ore", 24)
	_ensure_lava_patch(lava_noise)
	_ensure_frozen_patch(biome_noise)
	terrain[cave_entrance] = TERRAIN_GRASS
	resources.erase(cave_entrance)
	_generate_dungeon()
	_generate_village()
	_generate_oil_deposits()
	_generate_wildlife()
	_generate_silicon_deposits()
	_generate_aluminum_deposits()
	_generate_periodic_element_deposits()
	_rebuild_cave_resource_pillars()
	_initialize_village_raid()


func _ensure_lava_patch(noise: FastNoiseLite) -> void:
	var best_score := -INF
	var best_cell := Vector2i(-1, -1)
	for y in range(3, WORLD_SIZE - 3):
		for x in range(3, WORLD_SIZE - 3):
			var origin := Vector2i(x, y)
			var cells: Array[Vector2i] = [origin, origin + Vector2i(1, 0), origin + Vector2i(0, 1), origin + Vector2i(1, 1)]
			var score := 0.0
			var valid := true
			for cell in cells:
				if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or Vector2(cell).distance_to(Vector2(spawn_cell)) <= 12.0:
					valid = false
					break
				score += noise.get_noise_2d(float(cell.x), float(cell.y))
			if valid and score > best_score:
				best_score = score
				best_cell = origin
	if best_cell.x < 0:
		return
	var patch_offsets: Array[Vector2i] = [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]
	for offset in patch_offsets:
		var cell: Vector2i = best_cell + offset
		terrain[cell] = TERRAIN_LAVA
		biomes[cell] = BIOME_VOLCANIC


func _ensure_frozen_patch(noise: FastNoiseLite) -> void:
	var best_score := INF
	var best_cell := Vector2i(-1, -1)
	for y in range(3, WORLD_SIZE - 3):
		for x in range(3, WORLD_SIZE - 3):
			var origin := Vector2i(x, y)
			var cells: Array[Vector2i] = [origin, origin + Vector2i(1, 0), origin + Vector2i(0, 1), origin + Vector2i(1, 1)]
			var score := 0.0
			var valid := true
			for cell in cells:
				if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA or str(biomes.get(cell, BIOME_FOREST)) == BIOME_VOLCANIC or Vector2(cell).distance_to(Vector2(spawn_cell)) <= 14.0:
					valid = false
					break
				score += noise.get_noise_2d(float(cell.x), float(cell.y))
			if valid and score < best_score:
				best_score = score
				best_cell = origin
	if best_cell.x < 0:
		return
	for offset in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
		biomes[best_cell + offset] = BIOME_FROZEN


func _biome_from_signal(signal_value: float) -> String:
	if signal_value < -0.42:
		return BIOME_FROZEN
	if signal_value < -0.16:
		return BIOME_DESERT
	if signal_value > 0.36:
		return BIOME_VOLCANIC
	if signal_value > 0.16:
		return BIOME_HIGHLANDS
	return BIOME_FOREST


func _resource_spawn_multiplier(biome: String, resource_kind: String) -> float:
	var multipliers: Dictionary = BIOME_RESOURCE_MULTIPLIERS.get(biome, {})
	return float(multipliers.get(resource_kind, 1.0))


func _biome_name_at_cell(cell: Vector2i) -> String:
	var biome := str(biomes.get(cell, BIOME_FOREST))
	return str(BIOME_NAMES.get(biome, BIOME_NAMES[BIOME_FOREST]))


func _is_cold_unheated(cell: Vector2i) -> bool:
	if str(biomes.get(cell, "")) != BIOME_FROZEN:
		return false
	for heater_cell_variant in buildings.keys():
		var heater_cell: Vector2i = heater_cell_variant
		if str(buildings[heater_cell].get("kind", "")) != "heater" or str(power_consumer_states.get(heater_cell, "disconnected")) != "powered":
			continue
		if absi(heater_cell.x - cell.x) + absi(heater_cell.y - cell.y) <= HEATER_RANGE:
			return false
	return true


func _initialize_village_raid() -> void:
	village_raid = {
		"id": "raid_%s_%s" % [village_id, dungeon_id],
		"state": "locked",
		"source_dungeon_id": dungeon_id,
		"warning_timer": 0.0,
		"warning_total": VILLAGE_RAID_WARNING_SECONDS,
		"tower_timer": 0.0,
	}


func _set_resource(cell: Vector2i, kind: String, amount: int) -> void:
	resources[cell] = {
		"kind": kind,
		"remaining": amount,
		"deposit_id": "%s_%d_%d" % [kind, cell.x, cell.y],
	}


func _rebuild_cave_resource_pillars() -> void:
	cave_resource_pillars.clear()
	for cell_variant in resources.keys():
		var cell: Vector2i = cell_variant
		var deposit: Dictionary = resources[cell]
		var kind := str(deposit.get("kind", ""))
		if not ORE_KINDS.has(kind):
			continue
		var deposit_id := str(deposit.get("deposit_id", ""))
		if deposit_id.is_empty():
			deposit_id = "%s_%d_%d" % [kind, cell.x, cell.y]
			deposit["deposit_id"] = deposit_id
			resources[cell] = deposit
		cave_resource_pillars[cell] = {"deposit_id": deposit_id, "surface_cell": cell}


func _generate_silicon_deposits() -> void:
	var silicon_noise := FastNoiseLite.new()
	silicon_noise.seed = world_seed + 337
	silicon_noise.frequency = 0.085
	silicon_noise.fractal_octaves = 2
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed + 601
	if rng.seed == 0:
		rng.seed = 1
	var deposit_count := 0
	for y in range(WORLD_SIZE):
		for x in range(WORLD_SIZE):
			var cell := Vector2i(x, y)
			if not _is_valid_silicon_spawn(cell) or silicon_noise.get_noise_2d(float(x), float(y)) < 0.52:
				continue
			var biome := str(biomes.get(cell, BIOME_FOREST))
			if rng.randf() >= 0.08 * _resource_spawn_multiplier(biome, "silicon_ore"):
				continue
			_set_resource(cell, "silicon_ore", rng.randi_range(12, 24))
			terrain[cell] = TERRAIN_ROCK
			deposit_count += 1
	if deposit_count > 0:
		return
	for radius in range(12, 36):
		for offset_y in range(-radius, radius + 1):
			for offset_x in range(-radius, radius + 1):
				if absi(offset_x) != radius and absi(offset_y) != radius:
					continue
				var cell := spawn_cell + Vector2i(offset_x, offset_y)
				if not _is_valid_silicon_spawn(cell):
					continue
				_set_resource(cell, "silicon_ore", 18)
				terrain[cell] = TERRAIN_ROCK
				return


func _is_valid_silicon_spawn(cell: Vector2i) -> bool:
	if cell.x < 5 or cell.y < 5 or cell.x >= WORLD_SIZE - 5 or cell.y >= WORLD_SIZE - 5:
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or resources.has(cell) or buildings.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
		return false
	var world_position := _cell_center(cell)
	if world_position.distance_to(_cell_center(spawn_cell)) < TILE_SIZE * 12.0:
		return false
	if world_position.distance_to(_cell_center(village_center)) < TILE_SIZE * 9.0:
		return false
	if world_position.distance_to(_cell_center(dungeon_center)) < TILE_SIZE * 7.0:
		return false
	for creature_variant in wild_creatures.values():
		if world_position.distance_to(Vector2(creature_variant.get("position", Vector2.ZERO))) < TILE_SIZE * 1.5:
			return false
	return true


func _generate_aluminum_deposits() -> void:
	var aluminum_noise := FastNoiseLite.new()
	aluminum_noise.seed = world_seed + 419
	aluminum_noise.frequency = 0.09
	aluminum_noise.fractal_octaves = 2
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed + 809
	if rng.seed == 0:
		rng.seed = 1
	var deposit_count := 0
	for y in range(WORLD_SIZE):
		for x in range(WORLD_SIZE):
			var cell := Vector2i(x, y)
			if not _is_valid_aluminum_spawn(cell) or aluminum_noise.get_noise_2d(float(x), float(y)) < 0.50:
				continue
			var biome := str(biomes.get(cell, BIOME_FOREST))
			if rng.randf() >= 0.085 * _resource_spawn_multiplier(biome, "aluminum_ore"):
				continue
			_set_resource(cell, "aluminum_ore", rng.randi_range(12, 24))
			terrain[cell] = TERRAIN_ROCK
			deposit_count += 1
	if deposit_count > 0:
		return
	for radius in range(12, 36):
		for offset_y in range(-radius, radius + 1):
			for offset_x in range(-radius, radius + 1):
				if absi(offset_x) != radius and absi(offset_y) != radius:
					continue
				var cell := spawn_cell + Vector2i(offset_x, offset_y)
				if not _is_valid_aluminum_spawn(cell):
					continue
				_set_resource(cell, "aluminum_ore", 18)
				terrain[cell] = TERRAIN_ROCK
				return


func _is_valid_aluminum_spawn(cell: Vector2i) -> bool:
	if cell.x < 5 or cell.y < 5 or cell.x >= WORLD_SIZE - 5 or cell.y >= WORLD_SIZE - 5:
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or resources.has(cell) or buildings.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
		return false
	var world_position := _cell_center(cell)
	if world_position.distance_to(_cell_center(spawn_cell)) < TILE_SIZE * 12.0:
		return false
	if world_position.distance_to(_cell_center(village_center)) < TILE_SIZE * 9.0:
		return false
	if world_position.distance_to(_cell_center(dungeon_center)) < TILE_SIZE * 7.0:
		return false
	for creature_variant in wild_creatures.values():
		if world_position.distance_to(Vector2(creature_variant.get("position", Vector2.ZERO))) < TILE_SIZE * 1.5:
			return false
	return true


func _generate_periodic_element_deposits() -> void:
	var available_cells: Array[Vector2i] = []
	for y in range(5, WORLD_SIZE - 5):
		for x in range(5, WORLD_SIZE - 5):
			var cell := Vector2i(x, y)
			if _is_valid_periodic_element_spawn(cell):
				available_cells.append(cell)
	for element in periodic_elements:
		var item_id := str(element.get("item_id", ""))
		if item_id.is_empty() or LEGACY_ORE_KINDS.has(item_id):
			continue
		var atomic_number := int(element.get("z", 1))
		var source := str(element.get("source", "mineral"))
		var deposit_count := 2 if source == "mineral" and atomic_number <= 20 else 1
		var preferred_biome := _periodic_element_biome_affinity(element)
		var rng := RandomNumberGenerator.new()
		rng.seed = world_seed + atomic_number * 104729 + 401
		if rng.seed == 0:
			rng.seed = atomic_number + 1
		for _deposit_index in range(deposit_count):
			if available_cells.is_empty():
				return
			var regional_cells: Array[Vector2i] = []
			for candidate_cell in available_cells:
				if str(biomes.get(candidate_cell, BIOME_FOREST)) == preferred_biome:
					regional_cells.append(candidate_cell)
			var candidate_pool: Array[Vector2i] = regional_cells if not regional_cells.is_empty() else available_cells
			var available_index := rng.randi_range(0, candidate_pool.size() - 1)
			var cell: Vector2i = candidate_pool[available_index]
			available_cells.erase(cell)
			var amount := rng.randi_range(12, 18)
			if source == "volatile":
				amount = rng.randi_range(8, 14)
			elif source == "radioactive":
				amount = rng.randi_range(5, 9)
			elif source == "anomaly":
				amount = rng.randi_range(2, 5)
			_set_resource(cell, item_id, amount)
			terrain[cell] = TERRAIN_GRASS if source == "volatile" else TERRAIN_ROCK


func _periodic_element_biome_affinity(element: Dictionary) -> String:
	var source := str(element.get("source", "mineral"))
	if source == "volatile":
		return BIOME_DESERT
	if source == "radioactive" or source == "anomaly":
		return BIOME_HIGHLANDS
	match posmod(int(element.get("z", 1)), 3):
		0:
			return BIOME_FOREST
		1:
			return BIOME_DESERT
	return BIOME_HIGHLANDS


func _is_valid_periodic_element_spawn(cell: Vector2i) -> bool:
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or resources.has(cell):
		return false
	var world_position := _cell_center(cell)
	if world_position.distance_to(_cell_center(spawn_cell)) < TILE_SIZE * 12.0:
		return false
	if world_position.distance_to(_cell_center(village_center)) < TILE_SIZE * 9.0:
		return false
	if world_position.distance_to(_cell_center(dungeon_center)) < TILE_SIZE * 7.0:
		return false
	for creature_variant in wild_creatures.values():
		if world_position.distance_to(Vector2(creature_variant.get("position", Vector2.ZERO))) < TILE_SIZE * 1.5:
			return false
	return true


func _generate_oil_deposits() -> void:
	var oil_noise := FastNoiseLite.new()
	oil_noise.seed = world_seed + 503
	oil_noise.frequency = 0.055
	oil_noise.fractal_octaves = 2
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed + 701
	var reachable := _surface_reachable_cells(spawn_cell)
	var near_candidates: Array[Vector2i] = []
	var starter_oil_cell := Vector2i(-1, -1)
	for y in range(WORLD_SIZE):
		for x in range(WORLD_SIZE):
			var cell := Vector2i(x, y)
			var distance := Vector2(cell).distance_to(Vector2(spawn_cell))
			if distance < 14.0 or distance > 24.0 or not reachable.has(cell):
				continue
			if not _oil_cell_has_clear_lane(cell):
				continue
			if village_center != Vector2i.ZERO and Vector2(cell).distance_to(Vector2(village_center)) < 8.0:
				continue
			near_candidates.append(cell)
	if not near_candidates.is_empty():
		var starter_index := posmod(world_seed * 31 + 17, near_candidates.size())
		starter_oil_cell = near_candidates[starter_index]
		_set_resource(starter_oil_cell, "crude_oil", rng.randi_range(18, 24))

	for y in range(WORLD_SIZE):
		for x in range(WORLD_SIZE):
			var cell := Vector2i(x, y)
			if Vector2(cell).distance_to(Vector2(spawn_cell)) < 9.0 or resources.has(cell):
				continue
			if starter_oil_cell.x >= 0 and Vector2(cell).distance_to(Vector2(starter_oil_cell)) < 4.0:
				continue
			if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or not _oil_cell_has_clear_lane(cell):
				continue
			if village_center != Vector2i.ZERO and Vector2(cell).distance_to(Vector2(village_center)) < 8.0:
				continue
			if oil_noise.get_noise_2d(float(x), float(y)) > 0.73 and rng.randf() < 0.018:
				_set_resource(cell, "crude_oil", rng.randi_range(12, 22))


func _oil_cell_has_clear_lane(cell: Vector2i) -> bool:
	for direction_index_value in range(DIRECTIONS.size()):
		var direction: Vector2i = DIRECTIONS[direction_index_value]
		var pipe_cell := cell + direction
		var tank_cell := pipe_cell + direction
		var refinery_cell := tank_cell + DIRECTIONS[(direction_index_value + 1) % DIRECTIONS.size()]
		if _oil_cell_can_host_building(pipe_cell) and _oil_cell_can_host_building(tank_cell) and _oil_cell_can_host_building(refinery_cell):
			return true
	return false


func _oil_cell_can_host_building(cell: Vector2i) -> bool:
	return (
		cell.x >= 0 and cell.y >= 0 and cell.x < WORLD_SIZE and cell.y < WORLD_SIZE
		and int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_WATER
		and not resources.has(cell) and not buildings.has(cell)
		and not village_buildings.has(cell) and not city_buildings.has(cell)
		and not village_paths.has(cell)
	)


func _surface_reachable_cells(start: Vector2i) -> Dictionary:
	var reachable: Dictionary = {}
	if int(terrain.get(start, TERRAIN_WATER)) == TERRAIN_WATER:
		return reachable
	var queue: Array[Vector2i] = [start]
	reachable[start] = true
	var queue_index := 0
	while queue_index < queue.size():
		var current: Vector2i = queue[queue_index]
		queue_index += 1
		for direction in DIRECTIONS:
			var next_cell := current + direction
			if next_cell.x < 0 or next_cell.y < 0 or next_cell.x >= WORLD_SIZE or next_cell.y >= WORLD_SIZE:
				continue
			if reachable.has(next_cell) or int(terrain.get(next_cell, TERRAIN_WATER)) == TERRAIN_WATER:
				continue
			reachable[next_cell] = true
			queue.append(next_cell)
	return reachable


func _generate_dungeon() -> void:
	cave_carved_cells.clear()
	dungeon_floor_cells.clear()
	dungeon_wall_cells.clear()
	dungeon_layout_id = posmod(world_seed, 3)
	dungeon_id = "vein_guardian_%d" % world_seed
	var horizontal_offset := posmod(floori(float(world_seed) / 9.0), 9) - 4
	var vertical_offset := posmod(world_seed, 9) - 4
	dungeon_center = spawn_cell + Vector2i(20 + horizontal_offset, vertical_offset)
	var half_width := 5
	var half_height := 4
	match dungeon_layout_id:
		1:
			half_width = 6
			half_height = 3
		2:
			half_width = 5
			half_height = 5

	for y_offset in range(-half_height - 1, half_height + 2):
		for x_offset in range(-half_width - 1, half_width + 2):
			var cell := dungeon_center + Vector2i(x_offset, y_offset)
			var inside_room: bool = abs(x_offset) <= half_width and abs(y_offset) <= half_height
			if inside_room:
				var is_pillar: bool = dungeon_layout_id == 2 and ((abs(x_offset) == 3 and y_offset == 0) or (x_offset == 0 and abs(y_offset) == 2))
				var is_clipped_corner: bool = dungeon_layout_id == 1 and abs(x_offset) == half_width and abs(y_offset) == half_height
				if is_pillar or is_clipped_corner:
					dungeon_wall_cells[cell] = true
				else:
					dungeon_floor_cells[cell] = true
			elif abs(x_offset) == half_width + 1 or abs(y_offset) == half_height + 1:
				dungeon_wall_cells[cell] = true

	var west_door := dungeon_center + Vector2i(-half_width - 1, 0)
	dungeon_wall_cells.erase(west_door)
	dungeon_floor_cells[west_door] = true
	dungeon_gate_cell = dungeon_center + Vector2i(half_width + 1, 0)
	dungeon_wall_cells[dungeon_gate_cell] = true
	dungeon_reward_cell = dungeon_center + Vector2i(half_width + 3, 0)
	for x in range(dungeon_gate_cell.x + 1, dungeon_reward_cell.x + 1):
		var exit_floor := Vector2i(x, dungeon_center.y)
		dungeon_wall_cells.erase(exit_floor)
		dungeon_floor_cells[exit_floor] = true
		for wall_y in [-1, 1]:
			var exit_wall := Vector2i(x, dungeon_center.y + wall_y)
			dungeon_floor_cells.erase(exit_wall)
			dungeon_wall_cells[exit_wall] = true
	for wall_y in [-1, 1]:
		dungeon_wall_cells[dungeon_gate_cell + Vector2i(0, wall_y)] = true

	var corridor_y := cave_entrance.y
	for x in range(cave_entrance.x, west_door.x + 1):
		var horizontal_cell := Vector2i(x, corridor_y)
		dungeon_wall_cells.erase(horizontal_cell)
		cave_carved_cells[horizontal_cell] = true
	for y in range(mini(corridor_y, west_door.y), maxi(corridor_y, west_door.y) + 1):
		var vertical_cell := Vector2i(west_door.x, y)
		dungeon_wall_cells.erase(vertical_cell)
		cave_carved_cells[vertical_cell] = true

	boss_position = _cell_center(dungeon_center)
	boss_target = boss_position
	boss_hp = BOSS_MAX_HP
	boss_defeated = false
	boss_state = "idle"
	boss_state_timer = 0.0
	boss_pattern_index = 0
	boss_attack_kind = "charge"
	boss_telegraph_duration = 0.82
	successful_player_dodges = 0
	player_hp = PLAYER_MAX_HP
	player_hurt_timer = 0.0
	attack_cooldown = 0.0
	weapon_skill_cooldown = 0.0
	weapon_skill_level = 1


func _generate_wildlife() -> void:
	wild_creatures.clear()
	creature_catalog.clear()
	creature_battle.clear()
	selected_companion_id = ""
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed * 7919 + 104729
	if rng.seed == 0:
		rng.seed = 1
	var occupied: Array[Vector2i] = []
	for creature_index in range(WILDLIFE_SPAWN_SEQUENCE.size()):
		var template := WILDLIFE_SPAWN_SEQUENCE[creature_index]
		var spawn_cell := _find_wildlife_spawn(rng, occupied, template)
		if spawn_cell == Vector2i(-1, -1):
			continue
		occupied.append(spawn_cell)
		var species_seed := world_seed * 37 + (creature_index + 1) * 1543
		var creature := _make_creature(template, species_seed, spawn_cell)
		wild_creatures[str(creature["id"])] = creature


func _find_wildlife_spawn(rng: RandomNumberGenerator, occupied: Array[Vector2i], template: String) -> Vector2i:
	var fallback_cell := Vector2i(-1, -1)
	var fallback_weight := -1.0
	for _attempt in range(160):
		var candidate := spawn_cell + Vector2i(rng.randi_range(-23, 23), rng.randi_range(-23, 23))
		if not _is_valid_wildlife_spawn(candidate, occupied):
			continue
		var habitat_weight := _wildlife_habitat_weight(template, candidate)
		if habitat_weight > fallback_weight:
			fallback_cell = candidate
			fallback_weight = habitat_weight
		if rng.randf() <= habitat_weight:
			return candidate
	for radius in range(10, 24):
		for y_offset in range(-radius, radius + 1):
			for x_offset in range(-radius, radius + 1):
				var candidate := spawn_cell + Vector2i(x_offset, y_offset)
				if not _is_valid_wildlife_spawn(candidate, occupied):
					continue
				var habitat_weight := _wildlife_habitat_weight(template, candidate)
				if habitat_weight > fallback_weight:
					fallback_cell = candidate
					fallback_weight = habitat_weight
	return fallback_cell


func _wildlife_habitat_weight(template: String, cell: Vector2i) -> float:
	var biome := str(biomes.get(cell, BIOME_FOREST))
	var weights: Dictionary = WILDLIFE_HABITAT_WEIGHTS.get(template, {})
	var weight := float(weights.get(biome, 0.0))
	if template == "skitter" and biome == BIOME_FOREST and _is_biome_border(cell):
		weight = maxf(weight, 0.82)
	return weight


func _is_biome_border(cell: Vector2i) -> bool:
	var biome := str(biomes.get(cell, BIOME_FOREST))
	for direction in DIRECTIONS:
		if str(biomes.get(cell + direction, biome)) != biome:
			return true
	return false


func _is_valid_wildlife_spawn(cell: Vector2i, occupied: Array[Vector2i]) -> bool:
	if cell.x < 3 or cell.y < 3 or cell.x >= WORLD_SIZE - 3 or cell.y >= WORLD_SIZE - 3:
		return false
	var distance_from_spawn := _cell_center(cell).distance_to(_cell_center(spawn_cell))
	if distance_from_spawn < TILE_SIZE * 10.0 or distance_from_spawn > TILE_SIZE * 24.0:
		return false
	if _cell_center(cell).distance_to(_cell_center(cave_entrance)) < TILE_SIZE * 7.0:
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_GRASS or resources.has(cell) or buildings.has(cell):
		return false
	if dungeon_floor_cells.has(cell) or dungeon_wall_cells.has(cell) or cave_carved_cells.has(cell):
		return false
	if village_buildings.has(cell) or city_buildings.has(cell) or village_paths.has(cell):
		return false
	if _cell_center(cell).distance_to(_cell_center(village_center)) < TILE_SIZE * 6.0:
		return false
	for existing_cell in occupied:
		if _cell_center(cell).distance_to(_cell_center(existing_cell)) < TILE_SIZE * 3.2:
			return false
	return true


func _make_creature(template: String, species_seed: int, spawn: Vector2i) -> Dictionary:
	var stats := _creature_template_stats(template, species_seed)
	var species_name := _generated_creature_name(species_seed)
	var creature_id := "wild_%d_%s_%d_%d" % [world_seed, template, spawn.x, spawn.y]
	return {
		"id": creature_id,
		"species_id": "%s_%d" % [template, species_seed],
		"species_seed": species_seed,
		"template": template,
		"name": species_name,
		"position": _cell_center(spawn),
		"target_position": _cell_center(spawn),
		"health": int(stats["max_health"]),
		"max_health": int(stats["max_health"]),
		"speed": float(stats["speed"]),
		"damage": int(stats["damage"]),
		"ability_name": str(stats["ability_name"]),
		"color_index": int(stats["color_index"]),
		"affinity": str(stats["affinity"]),
		"state": "roaming",
		"hunger": 0.25 + float(posmod(species_seed, 6)) * 0.1,
		"think_timer": float(posmod(species_seed, 5)) * 0.08,
		"attack_timer": float(posmod(species_seed, 7)) * 0.12,
		"recovery_timer": 0.0,
		"rest_timer": 0.0,
		"rest_heal_timer": 0.0,
		"decision_seed": species_seed,
		"decision_count": 0,
		"bond_xp": 0,
		"ability_unlocked": false,
		"evolution_stage": 0,
		"bond_charm_equipped": false,
	}


func _creature_template_stats(template: String, species_seed: int) -> Dictionary:
	var max_health := 6
	var speed := 46.0
	var ability_name := "Ritmo Selvagem"
	var affinity := "flora"
	match template:
		"grazer":
			max_health = 7 + posmod(species_seed, 2)
			speed = 42.0 + float(posmod(floori(float(species_seed) / 3.0), 9))
			ability_name = "Investida de Pasto"
			affinity = "flora"
		"skitter":
			max_health = 5 + posmod(species_seed, 2)
			speed = 55.0 + float(posmod(floori(float(species_seed) / 5.0), 12))
			ability_name = "Passo Veloz"
			affinity = "vento"
		"stalker":
			max_health = 6 + posmod(species_seed, 2)
			speed = 48.0 + float(posmod(floori(float(species_seed) / 7.0), 10))
			ability_name = "Bote Curto"
			affinity = "mineral"
	return {
		"max_health": max_health,
		"speed": speed,
		"damage": 1,
		"ability_name": ability_name,
		"affinity": affinity,
		"color_index": posmod(species_seed, 5),
	}


func _generated_creature_name(species_seed: int) -> String:
	var prefix := CREATURE_NAME_PREFIXES[posmod(species_seed, CREATURE_NAME_PREFIXES.size())]
	var middle_index := posmod(floori(float(species_seed) / 11.0), CREATURE_NAME_MIDDLES.size())
	var suffix_index := posmod(floori(float(species_seed) / 37.0), CREATURE_NAME_SUFFIXES.size())
	return (prefix + CREATURE_NAME_MIDDLES[middle_index] + CREATURE_NAME_SUFFIXES[suffix_index]).capitalize()


func _generate_village() -> void:
	village_buildings.clear()
	village_paths.clear()
	villagers.clear()
	village_layout_id = posmod(world_seed, 4)
	village_center = _find_village_center()
	village_id = "village_%d_%d_%d" % [world_seed, village_center.x, village_center.y]
	village_name = "Vila %s" % _generated_villager_name(world_seed + 9071)
	var home_offsets: Array[Vector2i] = [Vector2i(-2, -2), Vector2i(2, -2), Vector2i(-2, 2), Vector2i(2, 2)]
	var work_offsets: Array[Vector2i] = [Vector2i(-2, 0), Vector2i(0, -2), Vector2i(2, 0), Vector2i(0, 2)]
	for cell_y in range(-3, 4):
		for cell_x in range(-3, 4):
			var cell := village_center + Vector2i(cell_x, cell_y)
			terrain[cell] = TERRAIN_GRASS
			resources.erase(cell)
	for offset in range(-3, 4):
		village_paths[village_center + Vector2i(offset, 0)] = true
		village_paths[village_center + Vector2i(0, offset)] = true
	village_buildings[village_center] = {"kind": "meeting"}
	var requests: Dictionary = {
		"farmer": {"item": "wood", "quantity": 3},
		"blacksmith": {"item": "iron_plate", "quantity": 2},
		"trader": {"item": "copper_plate", "quantity": 2},
		"scout": {"item": "stone", "quantity": 3},
	}
	for npc_index in range(VILLAGE_NPC_ROLES.size()):
		var role := VILLAGE_NPC_ROLES[npc_index]
		var home_cell := village_center + _rotate_village_offset(home_offsets[npc_index], village_layout_id)
		var work_cell := village_center + _rotate_village_offset(work_offsets[npc_index], village_layout_id)
		var social_cell := village_center + _rotate_village_offset(VILLAGE_SOCIAL_OFFSETS[npc_index], village_layout_id)
		var villager_id := "%s_npc_%d" % [village_id, npc_index]
		var species_seed := world_seed * 73 + (npc_index + 1) * 2017
		var species := _generated_intelligent_species(species_seed)
		var request: Dictionary = requests[role]
		var home_position := _cell_center(home_cell)
		var work_position := _cell_center(work_cell)
		village_buildings[home_cell] = {"kind": "home", "npc_id": villager_id}
		village_buildings[work_cell] = {"kind": role, "npc_id": villager_id}
		villagers[villager_id] = {
			"id": villager_id,
			"name": _generated_villager_name(species_seed),
			"species_id": species["species_id"],
			"species_seed": species["species_seed"],
			"species_name": species["species_name"],
			"species_palette": species["species_palette"],
			"species_color": species["species_color"],
			"species_form": species["species_form"],
			"role": role,
			"home_position": home_position,
			"work_position": work_position,
			"social_position": _cell_center(social_cell),
			"position": home_position,
			"target_position": home_position,
			"routine_phase": "home",
			"routine_state": "at_home",
			"relationship": 0,
			"request_state": "available",
			"request_item": str(request["item"]),
			"request_quantity": int(request["quantity"]),
			"threatened": false,
			"job_building_cell": Vector2i(-1, -1),
		}
		if role == "blacksmith":
			blacksmith_id = villager_id


func _find_village_center() -> Vector2i:
	var rng := RandomNumberGenerator.new()
	rng.seed = world_seed * 6151 + 3049
	if rng.seed == 0:
		rng.seed = 1
	for _attempt in range(256):
		var candidate := spawn_cell + Vector2i(rng.randi_range(-25, 25), rng.randi_range(-25, 25))
		if _is_valid_village_site(candidate):
			return candidate
	for y in range(8, WORLD_SIZE - 8, 2):
		for x in range(8, WORLD_SIZE - 8, 2):
			var candidate := Vector2i(x, y)
			if _is_valid_village_site(candidate):
				return candidate
	return spawn_cell + Vector2i(16, 0)


func _is_valid_village_site(center: Vector2i) -> bool:
	if center.x < 5 or center.y < 5 or center.x >= WORLD_SIZE - 5 or center.y >= WORLD_SIZE - 5:
		return false
	var world_position := _cell_center(center)
	if world_position.distance_to(_cell_center(spawn_cell)) < TILE_SIZE * 13.0:
		return false
	if world_position.distance_to(_cell_center(cave_entrance)) < TILE_SIZE * 9.0:
		return false
	for cell_y in range(-3, 4):
		for cell_x in range(-3, 4):
			var cell := center + Vector2i(cell_x, cell_y)
			if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER or int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA:
				return false
			if resources.has(cell) and ORE_KINDS.has(str(resources[cell].get("kind", ""))):
				return false
	for creature_id in wild_creatures:
		var creature: Dictionary = wild_creatures[creature_id]
		if world_position.distance_to(Vector2(creature.get("position", Vector2.ZERO))) < TILE_SIZE * 5.0:
			return false
	return true


func _rotate_village_offset(offset: Vector2i, rotations: int) -> Vector2i:
	var rotated := offset
	for _turn in range(rotations):
		rotated = Vector2i(-rotated.y, rotated.x)
	return rotated


func _generated_villager_name(name_seed: int) -> String:
	var first := VILLAGER_NAME_PREFIXES[posmod(name_seed, VILLAGER_NAME_PREFIXES.size())]
	var second_index := posmod(floori(float(name_seed) / 13.0), VILLAGER_NAME_SUFFIXES.size())
	return "%s %s" % [first, VILLAGER_NAME_SUFFIXES[second_index].capitalize()]


func _generated_intelligent_species(species_seed: int) -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = species_seed if species_seed != 0 else 1
	var first := INTELLIGENT_SPECIES_PREFIXES[rng.randi_range(0, INTELLIGENT_SPECIES_PREFIXES.size() - 1)]
	var middle := INTELLIGENT_SPECIES_MIDDLES[rng.randi_range(0, INTELLIGENT_SPECIES_MIDDLES.size() - 1)]
	var last := INTELLIGENT_SPECIES_SUFFIXES[rng.randi_range(0, INTELLIGENT_SPECIES_SUFFIXES.size() - 1)]
	var palette_index := rng.randi_range(0, INTELLIGENT_SPECIES_PALETTES.size() - 1)
	var form_index := rng.randi_range(0, INTELLIGENT_SPECIES_FORMS.size() - 1)
	return {
		"species_id": "intelligent_%d" % species_seed,
		"species_seed": species_seed,
		"species_name": "%s%s%s" % [first.capitalize(), middle, last],
		"species_palette": palette_index,
		"species_color": INTELLIGENT_SPECIES_PALETTES[palette_index],
		"species_form": INTELLIGENT_SPECIES_FORMS[form_index],
	}


func is_walkable(world_position: Vector2) -> bool:
	var cell := _world_to_cell(world_position)
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		return false
	if current_layer == "surface":
		var terrain_kind := int(terrain.get(cell, TERRAIN_WATER))
		return terrain_kind != TERRAIN_WATER and (terrain_kind != TERRAIN_LAVA or lava_foundations.has(cell))
	if _is_cave_wall(cell):
		return false
	if not boss_defeated and world_position.distance_to(boss_position) < TILE_SIZE * 0.55:
		return false
	return true


func _is_cave_wall(cell: Vector2i) -> bool:
	if cell.x < 1 or cell.y < 1 or cell.x >= WORLD_SIZE - 1 or cell.y >= WORLD_SIZE - 1:
		return true
	if cell == dungeon_gate_cell:
		return not boss_defeated
	if dungeon_wall_cells.has(cell):
		return true
	if dungeon_floor_cells.has(cell) or cave_carved_cells.has(cell):
		return false
	if abs(cell.x - spawn_cell.x) <= 4 and abs(cell.y - spawn_cell.y) <= 4:
		return false
	if cell.y == spawn_cell.y and cell.x >= spawn_cell.x - 2 and cell.x <= spawn_cell.x + 8:
		return false
	if resources.has(cell) and ORE_KINDS.has(str(resources[cell].get("kind", ""))):
		return false
	return cave_noise.get_noise_2d(float(cell.x), float(cell.y)) > 0.24


func _draw() -> void:
	if terrain.is_empty():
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
			var tile_color := _tile_color(cell)
			draw_rect(tile_rect, tile_color)
			draw_rect(tile_rect, Color(0.03, 0.05, 0.06, 0.16), false, 1.0)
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
		elif CITY_BUILDING_COSTS.has(selected_building) and (Vector2(hovered_cell).distance_to(Vector2(village_center)) > VILLAGE_BUILD_RADIUS_TILES or city_buildings.has(hovered_cell) or village_buildings.has(hovered_cell)):
			preview_color = Color(0.95, 0.3, 0.25, 0.35)
		elif selected_building == "farm_plot" and (int(terrain.get(hovered_cell, TERRAIN_WATER)) != TERRAIN_GRASS or resources.has(hovered_cell) or buildings.has(hovered_cell) or city_buildings.has(hovered_cell) or village_buildings.has(hovered_cell)):
			preview_color = Color(0.95, 0.3, 0.25, 0.35)
		draw_rect(preview, preview_color)


func _tile_color(cell: Vector2i) -> Color:
	if current_layer == "surface":
		if village_paths.has(cell):
			return Color("9b805e") if (cell.x + cell.y) % 2 == 0 else Color("8c7355")
		var biome := str(biomes.get(cell, BIOME_FOREST))
		match int(terrain.get(cell, TERRAIN_WATER)):
			TERRAIN_GRASS:
				match biome:
					BIOME_FROZEN:
						return Color("c5d7d8") if (cell.x + cell.y) % 2 == 0 else Color("b7cbce")
					BIOME_DESERT:
						return Color("9a8351") if (cell.x + cell.y) % 2 == 0 else Color("90784b")
					BIOME_HIGHLANDS:
						return Color("6f8061") if (cell.x + cell.y) % 2 == 0 else Color("68785b")
					BIOME_VOLCANIC:
						return Color("54534a") if (cell.x + cell.y) % 2 == 0 else Color("4e4d45")
					_:
						return Color("527c52") if (cell.x + cell.y) % 2 == 0 else Color("4d754d")
			TERRAIN_ROCK:
				match biome:
					BIOME_FROZEN:
						return Color("768c96") if (cell.x + cell.y) % 2 == 0 else Color("6c828d")
					BIOME_DESERT:
						return Color("9c8b70") if (cell.x + cell.y) % 2 == 0 else Color("8f8067")
					BIOME_HIGHLANDS:
						return Color("687480") if (cell.x + cell.y) % 2 == 0 else Color("626d79")
					BIOME_VOLCANIC:
						return Color("615249") if (cell.x + cell.y) % 2 == 0 else Color("584a42")
					_:
						return Color("777e79") if (cell.x + cell.y) % 2 == 0 else Color("707873")
			TERRAIN_LAVA:
				return Color("d45c32") if (cell.x + cell.y) % 2 == 0 else Color("bd492d")
			_:
				return Color("315e79") if (cell.x + cell.y) % 2 == 0 else Color("2d5872")
	if cell == dungeon_gate_cell:
		return Color("343b3c") if boss_defeated else Color("704b3d")
	if dungeon_wall_cells.has(cell):
		return Color("34343a") if (cell.x + cell.y) % 2 == 0 else Color("302f35")
	if dungeon_floor_cells.has(cell):
		return Color("665b50") if (cell.x + cell.y) % 2 == 0 else Color("5d544b")
	if cave_carved_cells.has(cell):
		return Color("55504b") if (cell.x + cell.y) % 2 == 0 else Color("4f4a46")
	if _is_cave_wall(cell):
		return Color("252b32") if (cell.x + cell.y) % 2 == 0 else Color("20262d")
	return Color("504d4b") if (cell.x + cell.y) % 2 == 0 else Color("494745")


func _draw_lava_foundation(tile_rect: Rect2) -> void:
	var plate := Rect2(tile_rect.position + Vector2(2.0, 2.0), tile_rect.size - Vector2(4.0, 4.0))
	draw_rect(plate, Color("59666a"))
	for offset in [-9.0, 0.0, 9.0]:
		draw_line(Vector2(tile_rect.position.x + 5.0, tile_rect.position.y + tile_rect.size.y * 0.5 + offset), Vector2(tile_rect.position.x + tile_rect.size.x - 5.0, tile_rect.position.y + tile_rect.size.y * 0.5 + offset), Color("91a0a1"), 1.0)
	for bolt in [Vector2(5.0, 5.0), Vector2(tile_rect.size.x - 5.0, 5.0), Vector2(5.0, tile_rect.size.y - 5.0), tile_rect.size - Vector2(5.0, 5.0)]:
		draw_circle(tile_rect.position + bolt, 1.5, Color("d5c995"))


func _draw_village() -> void:
	for cell_variant in village_buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = village_buildings[cell]
		var center := _cell_center(cell)
		var kind := str(building.get("kind", "home"))
		if kind == "home":
			draw_rect(Rect2(center + Vector2(-11, -5), Vector2(22, 16)), Color("b48b61"))
			draw_colored_polygon(PackedVector2Array([center + Vector2(-14, -5), center + Vector2(0, -17), center + Vector2(14, -5)]), Color("764e42"))
			draw_rect(Rect2(center + Vector2(-3, 2), Vector2(6, 9)), Color("49393a"))
		elif kind == "meeting":
			draw_circle(center, 10.0, Color("604d42"))
			draw_circle(center, 5.0, Color("e08b4e"))
			draw_circle(center, 2.0, Color("ffd07b"))
		else:
			var work_color := Color("82986b")
			match kind:
				"blacksmith":
					work_color = Color("716770")
				"trader":
					work_color = Color("b38d55")
				"scout":
					work_color = Color("657f92")
			draw_rect(Rect2(center + Vector2(-11, -7), Vector2(22, 14)), work_color)
			draw_line(center + Vector2(-7, -2), center + Vector2(7, -2), Color("eee0ba"), 2.0)
		if kind == "blacksmith":
			draw_circle(center + Vector2(0, -12), 3.0, Color("e58f55"))
	for villager_id in villagers:
		var villager: Dictionary = villagers[villager_id]
		_draw_villager(villager.get("position", Vector2.ZERO), villager)


func _draw_city_buildings() -> void:
	for cell_variant in city_buildings:
		var cell: Vector2i = cell_variant
		var kind := str(city_buildings[cell].get("kind", ""))
		var center := _cell_center(cell)
		if kind == "wall":
			draw_rect(Rect2(center + Vector2(-14, -11), Vector2(28, 22)), Color("757a78"))
			draw_rect(Rect2(center + Vector2(-14, -11), Vector2(28, 5)), Color("a7aaa0"))
			draw_line(center + Vector2(-9, -9), center + Vector2(-9, 11), Color("565c5b"), 2.0)
			draw_line(center + Vector2(0, -9), center + Vector2(0, 11), Color("565c5b"), 2.0)
			draw_line(center + Vector2(9, -9), center + Vector2(9, 11), Color("565c5b"), 2.0)
		elif kind == "watchtower":
			draw_rect(Rect2(center + Vector2(-10, -3), Vector2(20, 22)), Color("936a4a"))
			draw_rect(Rect2(center + Vector2(-13, -8), Vector2(26, 7)), Color("d0b074"))
			draw_colored_polygon(PackedVector2Array([center + Vector2(-14, -8), center + Vector2(0, -20), center + Vector2(14, -8)]), Color("754c43"))
			draw_circle(center + Vector2(0, -10), 3.0, Color("f0d279"))
	if str(village_raid.get("state", "locked")) == "warning":
		draw_arc(_cell_center(village_center), 28.0, 0.0, TAU, 32, Color("e9ad57"), 2.0)
		draw_line(_cell_center(village_center), _cell_center(dungeon_center), Color(0.91, 0.38, 0.29, 0.55), 2.0)


func _draw_vehicle() -> void:
	if not bool(vehicle_state.get("exists", false)):
		return
	var vehicle_position: Vector2 = player.global_position if _vehicle_is_mounted() else vehicle_state.get("position", Vector2.ZERO)
	for wheel_offset in [Vector2(-10.0, -9.0), Vector2(10.0, -9.0), Vector2(-10.0, 9.0), Vector2(10.0, 9.0)]:
		draw_circle(vehicle_position + wheel_offset, 4.0, Color("252a2e"))
	draw_rect(Rect2(vehicle_position + Vector2(-14.0, -8.0), Vector2(28.0, 16.0)), Color("537b86"))
	draw_rect(Rect2(vehicle_position + Vector2(-5.0, -6.0), Vector2(11.0, 12.0)), Color("a6c6bc"))
	draw_line(vehicle_position + Vector2(12.0, 0.0), vehicle_position + Vector2(18.0, 0.0), Color("f1ce78"), 3.0)
	if _vehicle_is_mounted():
		draw_circle(vehicle_position + Vector2(0.0, 0.0), 3.0, Color("f1ce78"))


func _draw_raid_units() -> void:
	if str(village_raid.get("state", "locked")) != "active":
		return
	for unit_id in raid_units:
		var unit: Dictionary = raid_units[unit_id]
		var position: Vector2 = unit.get("position", Vector2.ZERO)
		draw_colored_polygon(PackedVector2Array([
			position + Vector2(0, -12), position + Vector2(10, -3), position + Vector2(7, 9),
			position + Vector2(0, 12), position + Vector2(-8, 7), position + Vector2(-10, -4),
		]), Color("9f5260"))
		draw_circle(position + Vector2(-3, -2), 1.8, Color("ffd17b"))
		draw_circle(position + Vector2(4, -2), 1.8, Color("ffd17b"))
		var bar := Rect2(position + Vector2(-11, -20), Vector2(22, 4))
		draw_rect(bar, Color("211f24"))
		draw_rect(Rect2(bar.position, Vector2(bar.size.x * float(unit.get("health", 0)) / float(VILLAGE_RAIDER_HP), bar.size.y)), Color("dc6b62"))


func _draw_villager(position: Vector2, villager: Dictionary) -> void:
	var color := Color("78a56f")
	match str(villager.get("role", "")):
		"blacksmith":
			color = Color("b56f59")
		"trader":
			color = Color("d3ad64")
		"scout":
			color = Color("6b9db1")
	if bool(villager.get("hostile", false)):
		color = Color("bd5d58")
	var skin_color: Color = villager.get("species_color", Color("e3c69d"))
	var species_shadow := skin_color.darkened(0.28)
	match str(villager.get("species_form", "")):
		"long_ears":
			draw_line(position + Vector2(-3, -8), position + Vector2(-7, -14), species_shadow, 2.5)
			draw_line(position + Vector2(3, -8), position + Vector2(7, -14), species_shadow, 2.5)
		"horns":
			draw_line(position + Vector2(-3, -9), position + Vector2(-6, -13), species_shadow, 2.5)
			draw_line(position + Vector2(3, -9), position + Vector2(6, -13), species_shadow, 2.5)
		"crest":
			draw_circle(position + Vector2(-2, -10), 2.0, species_shadow)
			draw_circle(position + Vector2(2, -10), 2.0, species_shadow)
		"frills":
			draw_circle(position + Vector2(-5, -6), 2.0, species_shadow)
			draw_circle(position + Vector2(5, -6), 2.0, species_shadow)
	draw_circle(position + Vector2(0, -5), 5.0, skin_color)
	draw_rect(Rect2(position + Vector2(-5, 0), Vector2(10, 11)), color)
	draw_line(position + Vector2(-5, 3), position + Vector2(-9, 7), color.lightened(0.15), 2.0)
	draw_line(position + Vector2(5, 3), position + Vector2(9, 7), color.lightened(0.15), 2.0)
	if int(villager.get("relationship", 0)) >= 20:
		draw_circle(position + Vector2(0, -15), 2.0, Color("9ee49b"))
	elif bool(villager.get("hostile", false)):
		draw_circle(position + Vector2(0, -15), 2.0, Color("ed726c"))


func _draw_resource(cell: Vector2i, tile_rect: Rect2) -> void:
	var source_cell := cell
	var is_cave_pillar := current_layer == "cave" and cave_resource_pillars.has(cell)
	if is_cave_pillar:
		var pillar: Dictionary = cave_resource_pillars[cell]
		source_cell = pillar.get("surface_cell", cell)
	if not resources.has(source_cell):
		return
	var entry: Dictionary = resources[source_cell]
	if int(entry.get("remaining", 0)) <= 0:
		return
	var center := tile_rect.position + tile_rect.size * 0.5
	if is_cave_pillar:
		_draw_cave_ore_pillar(center, str(entry.get("kind", "")))
		return
	var resource_kind := str(entry.get("kind", ""))
	if periodic_element_by_id.has(resource_kind) and not LEGACY_ORE_KINDS.has(resource_kind):
		_draw_periodic_element_deposit(center, periodic_element_by_id[resource_kind])
		return
	match str(entry.get("kind", "")):
		"wood":
			draw_rect(Rect2(center + Vector2(-3, 4), Vector2(6, 11)), Color("805638"))
			draw_circle(center + Vector2(0, -2), 10.0, Color("4b9b57"))
			draw_circle(center + Vector2(-5, 0), 5.0, Color("68ad62"))
		"stone":
			draw_colored_polygon(PackedVector2Array([center + Vector2(-11, 7), center + Vector2(-8, -6), center + Vector2(0, -10), center + Vector2(10, -5), center + Vector2(11, 7)]), Color("b4b7b0"))
			draw_line(center + Vector2(-4, -3), center + Vector2(3, -5), Color("d4d5ce"), 2.0)
		"copper_ore":
			draw_circle(center, 10.0, Color("a96a43"))
			draw_circle(center + Vector2(-4, -2), 3.0, Color("e8a160"))
			draw_circle(center + Vector2(4, 4), 2.5, Color("dd8c52"))
		"carbon_ore":
			draw_colored_polygon(PackedVector2Array([center + Vector2(-10, 7), center + Vector2(-7, -7), center + Vector2(1, -10), center + Vector2(10, -4), center + Vector2(8, 8)]), Color("38434b"))
			draw_circle(center + Vector2(-3, -2), 2.5, Color("9cb9bf"))
		"iron_ore":
			draw_colored_polygon(PackedVector2Array([center + Vector2(-10, 6), center + Vector2(-7, -7), center + Vector2(2, -9), center + Vector2(10, -3), center + Vector2(9, 8)]), Color("9aa5a2"))
			draw_circle(center + Vector2(3, -2), 2.5, Color("d8ded3"))
		"silicon_ore":
			draw_colored_polygon(PackedVector2Array([center + Vector2(-10, 6), center + Vector2(-8, -6), center + Vector2(0, -10), center + Vector2(9, -5), center + Vector2(10, 6), center + Vector2(2, 10)]), Color("728995"))
			draw_circle(center + Vector2(-3, -2), 2.5, Color("d2e8e2"))
			draw_circle(center + Vector2(4, 3), 2.0, Color("b3d5d8"))
		"aluminum_ore":
			draw_colored_polygon(PackedVector2Array([center + Vector2(-10, 7), center + Vector2(-8, -5), center + Vector2(0, -10), center + Vector2(10, -4), center + Vector2(8, 7), center + Vector2(0, 10)]), Color("8799a7"))
			draw_circle(center + Vector2(-3, -2), 2.5, Color("e0edf2"))
			draw_circle(center + Vector2(4, 3), 2.0, Color("c4d5df"))
		"crude_oil":
			draw_colored_polygon(PackedVector2Array([center + Vector2(-11, 0), center + Vector2(-7, -6), center + Vector2(1, -7), center + Vector2(9, -3), center + Vector2(11, 2), center + Vector2(4, 7), center + Vector2(-7, 6)]), Color("302b30"))
			draw_circle(center + Vector2(-3, -1), 2.5, Color("62534b"))


func _draw_periodic_element_deposit(center: Vector2, element: Dictionary) -> void:
	var atomic_number := int(element.get("z", 1))
	var tint := Color.from_hsv(fposmod(float(atomic_number) * 0.618034, 1.0), 0.58, 0.78)
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-11, 5), center + Vector2(-8, -7), center + Vector2(0, -11),
		center + Vector2(9, -5), center + Vector2(10, 6), center + Vector2(1, 10),
	]), tint)
	draw_circle(center + Vector2(-4, -2), 2.0, tint.lightened(0.32))
	draw_string(ThemeDB.fallback_font, center + Vector2(-10, 4), str(element.get("symbol", "?")), HORIZONTAL_ALIGNMENT_CENTER, 20.0, 9, Color("f7f3dd"))


func _draw_cave_ore_pillar(center: Vector2, kind: String) -> void:
	var rock_color := Color("62696d")
	var seam_color := Color("e8a160")
	match kind:
		"carbon_ore":
			rock_color = Color("343e46")
			seam_color = Color("a5c3ca")
		"iron_ore":
			rock_color = Color("737d7d")
			seam_color = Color("d8ded3")
		"silicon_ore":
			rock_color = Color("5f7681")
			seam_color = Color("c5e5e4")
		"aluminum_ore":
			rock_color = Color("778b99")
			seam_color = Color("e0edf2")
	draw_colored_polygon(PackedVector2Array([
		center + Vector2(-6.0, 9.0),
		center + Vector2(-7.0, -7.0),
		center + Vector2(-3.0, -13.0),
		center + Vector2(4.0, -12.0),
		center + Vector2(7.0, -6.0),
		center + Vector2(6.0, 9.0),
	]), rock_color)
	draw_line(center + Vector2(-7.0, -7.0), center + Vector2(-3.0, -13.0), Color("a0aaad"), 1.5)
	draw_line(center + Vector2(3.0, -9.0), center + Vector2(1.0, -3.0), seam_color, 2.0)
	draw_line(center + Vector2(-1.0, 5.0), center + Vector2(3.0, 1.0), seam_color, 2.0)
	draw_line(center + Vector2(-6.0, 9.0), center + Vector2(6.0, 9.0), Color("34393d"), 2.0)


func _draw_cave_entrance(tile_rect: Rect2) -> void:
	var center := tile_rect.position + tile_rect.size * 0.5
	draw_circle(center, 12.0, Color("252127"))
	draw_arc(center, 14.0, 0.0, TAU, 24, Color("d1bb7d"), 2.0)
	draw_circle(center + Vector2(0, -1), 6.0, Color("111418"))


func _draw_dungeon_marker(cell: Vector2i, tile_rect: Rect2) -> void:
	var center := tile_rect.position + tile_rect.size * 0.5
	if cell == dungeon_gate_cell:
		if boss_defeated:
			draw_arc(center, 11.0, PI, TAU, 16, Color("91d5b2"), 3.0)
		else:
			draw_rect(Rect2(center + Vector2(-8, -12), Vector2(4, 24)), Color("b8815d"))
			draw_rect(Rect2(center + Vector2(4, -12), Vector2(4, 24)), Color("b8815d"))
			draw_line(center + Vector2(-8, 0), center + Vector2(8, 0), Color("e0bd84"), 2.0)
	elif boss_defeated:
		draw_circle(center, 9.0, Color("4d927c"))
		draw_circle(center, 4.0, Color("a5edc6"))


func _draw_boss() -> void:
	if boss_defeated:
		return
	var boss_color := Color("8e5650")
	if boss_state == "telegraph":
		boss_color = Color("db8354")
	elif boss_state == "recover":
		boss_color = Color("a99778")
	if boss_state == "telegraph":
		if boss_attack_kind == "charge":
			draw_line(boss_position, boss_target, Color(0.92, 0.31, 0.24, 0.55), 7.0)
		else:
			draw_arc(boss_position, 74.0, 0.0, TAU, 32, Color(0.96, 0.47, 0.23, 0.8), 3.0)
	elif boss_state == "slam":
		draw_circle(boss_position, 74.0, Color(0.95, 0.36, 0.2, 0.24))
	draw_colored_polygon(PackedVector2Array([
		boss_position + Vector2(-15, -5), boss_position + Vector2(-11, -18), boss_position + Vector2(-3, -9),
		boss_position + Vector2(4, -19), boss_position + Vector2(13, -8), boss_position + Vector2(16, 6),
		boss_position + Vector2(7, 16), boss_position + Vector2(-9, 14), boss_position + Vector2(-17, 5),
	]), boss_color)
	draw_circle(boss_position + Vector2(-5, -2), 2.5, Color("f7d685"))
	draw_circle(boss_position + Vector2(5, -2), 2.5, Color("f7d685"))
	var bar_rect := Rect2(boss_position + Vector2(-19, -28), Vector2(38, 5))
	draw_rect(bar_rect, Color("211f24"))
	draw_rect(Rect2(bar_rect.position, Vector2(bar_rect.size.x * float(boss_hp) / float(BOSS_MAX_HP), bar_rect.size.y)), Color("d65f54"))


func _draw_wildlife() -> void:
	var active_battle := bool(creature_battle.get("active", false))
	var battling_wild_id := str(creature_battle.get("wild_id", "")) if active_battle else ""
	for id_variant in wild_creatures.keys():
		var creature_id := str(id_variant)
		if creature_id == battling_wild_id:
			continue
		var creature: Dictionary = wild_creatures[creature_id]
		_draw_creature_actor(creature.get("position", Vector2.ZERO), creature, false)
	var companion_index := _companion_index(selected_companion_id)
	if companion_index >= 0:
		var companion: Dictionary = creature_catalog[companion_index]
		var companion_position := player.global_position + Vector2(-24.0, 19.0)
		if active_battle and str(creature_battle.get("companion_id", "")) == selected_companion_id:
			companion_position = creature_battle.get("companion_position", companion_position)
		_draw_creature_actor(companion_position, companion, true)
	if active_battle and wild_creatures.has(battling_wild_id):
		var opponent: Dictionary = wild_creatures[battling_wild_id]
		_draw_creature_actor(creature_battle.get("wild_position", opponent.get("position", Vector2.ZERO)), opponent, false, int(creature_battle.get("wild_hp", 1)))


func _draw_creature_actor(position: Vector2, creature: Dictionary, is_companion: bool, displayed_health: int = -1) -> void:
	var template := str(creature.get("template", "grazer"))
	var color_index := int(creature.get("color_index", 0))
	var body_color := Color("91b771")
	match color_index:
		1:
			body_color = Color("81b8ab")
		2:
			body_color = Color("c4a268")
		3:
			body_color = Color("a77cb4")
		4:
			body_color = Color("d18469")
	if is_companion:
		body_color = Color("73bdd0")
	if str(creature.get("state", "")) == "hunting":
		body_color = body_color.lerp(Color("e66a52"), 0.25)
	var body := PackedVector2Array()
	match template:
		"skitter":
			body = PackedVector2Array([position + Vector2(0, -10), position + Vector2(10, 0), position + Vector2(0, 10), position + Vector2(-10, 0)])
		"stalker":
			body = PackedVector2Array([position + Vector2(-11, 7), position + Vector2(-9, -6), position + Vector2(-2, -12), position + Vector2(4, -7), position + Vector2(10, -9), position + Vector2(12, 5), position + Vector2(4, 11), position + Vector2(-5, 11)])
		_:
			body = PackedVector2Array([position + Vector2(-10, -4), position + Vector2(-5, -10), position + Vector2(5, -10), position + Vector2(10, -4), position + Vector2(9, 7), position + Vector2(0, 11), position + Vector2(-9, 7)])
	draw_colored_polygon(body, body_color)
	if template == "grazer":
		draw_line(position + Vector2(-5, -6), position + Vector2(-8, -13), body_color.lightened(0.28), 2.0)
		draw_line(position + Vector2(5, -6), position + Vector2(8, -13), body_color.lightened(0.28), 2.0)
	draw_circle(position + Vector2(-3, -1), 1.5, Color("20262a"))
	draw_circle(position + Vector2(3, -1), 1.5, Color("20262a"))
	if is_companion:
		draw_arc(position, 14.0, 0.0, TAU, 20, Color("9fe8f2"), 2.0)
	if int(creature.get("evolution_stage", 0)) > 0:
		draw_arc(position, 18.0, 0.0, TAU, 24, Color("f3d278"), 2.5)
	var hp := int(creature.get("health", 1)) if displayed_health < 0 else displayed_health
	var max_health := maxi(1, int(creature.get("max_health", 1)))
	if hp < max_health or is_companion:
		var bar := Rect2(position + Vector2(-10.0, -17.0), Vector2(20.0, 3.0))
		draw_rect(bar, Color("202127"))
		if hp > 0:
			draw_rect(Rect2(bar.position, Vector2(bar.size.x * float(hp) / float(max_health), bar.size.y)), Color("8ed17b") if is_companion else Color("e27b64"))


func _draw_building(cell: Vector2i, tile_rect: Rect2, building: Dictionary) -> void:
	var center := tile_rect.position + tile_rect.size * 0.5
	var kind := str(building.get("kind", ""))
	var outer := Rect2(tile_rect.position + Vector2(3, 3), tile_rect.size - Vector2(6, 6))
	if kind == "rail_track":
		draw_rect(outer, Color("5b5142"))
		var horizontal := false
		for direction in [0, 2]:
			var neighbor := cell + DIRECTIONS[direction]
			if buildings.has(neighbor) and ["rail_track", "storage_depot"].has(str(buildings[neighbor].get("kind", ""))):
				horizontal = true
				break
		if horizontal:
			for offset in [-8.0, 8.0]:
				draw_line(center + Vector2(-14.0, offset), center + Vector2(14.0, offset), Color("c3b9a2"), 2.0)
			for offset in [-10.0, 0.0, 10.0]:
				draw_line(center + Vector2(offset, -11.0), center + Vector2(offset, 11.0), Color("79694f"), 2.0)
		else:
			for offset in [-8.0, 8.0]:
				draw_line(center + Vector2(offset, -14.0), center + Vector2(offset, 14.0), Color("c3b9a2"), 2.0)
			for offset in [-10.0, 0.0, 10.0]:
				draw_line(center + Vector2(-11.0, offset), center + Vector2(11.0, offset), Color("79694f"), 2.0)
		return
	if kind == "drill" or kind == "advanced_drill" or kind == "electric_drill":
		var drill_color := Color("4d6673") if kind == "drill" else Color("8a7251") if kind == "advanced_drill" else Color("477d86")
		draw_rect(outer, drill_color)
		draw_circle(center, 7.0, Color("c5d1ce"))
		draw_line(center, center + Vector2(DIRECTIONS[int(building.get("direction", 0))]) * 12.0, Color("f3cc76"), 3.0)
		if kind == "advanced_drill" or kind == "electric_drill":
			draw_circle(center, 3.0, Color("f3d877"))
		if kind == "electric_drill":
			var drill_state := str(power_consumer_states.get(cell, "disconnected"))
			var drill_state_color := Color("87c879") if drill_state == "powered" else Color("e3a65f") if drill_state == "unpowered" else Color("858b8d")
			draw_circle(center + Vector2(10, -10), 3.0, drill_state_color)
		return
	match kind:
		"pumpjack":
			draw_rect(outer, Color("62584c"))
			draw_rect(Rect2(center + Vector2(-3, -10), Vector2(6, 20)), Color("302f35"))
			draw_line(center + Vector2(-8, -8), center + Vector2(8, -8), Color("d2b276"), 3.0)
			draw_line(center, center + Vector2(DIRECTIONS[int(building.get("direction", 0))]) * 11.0, Color("e5c176"), 2.0)
		"fluid_pipe":
			draw_rect(outer, Color("52636a"))
			var fluid_arrow := Vector2(DIRECTIONS[int(building.get("direction", 0))])
			draw_line(center - fluid_arrow * 8.0, center + fluid_arrow * 8.0, Color("c7d0c8"), 3.0)
			if not str(building.get("fluid_cargo", "")).is_empty():
				draw_circle(center, 4.0, Color("302b30"))
		"oil_tank":
			draw_rect(outer, Color("68757a"))
			draw_rect(Rect2(center + Vector2(-8, -8), Vector2(16, 16)), Color("3c4549"))
			var tank_fill := clampf(float(building.get("crude_oil", 0)) / float(OIL_TANK_CAPACITY), 0.0, 1.0)
			if tank_fill > 0.0:
				draw_rect(Rect2(center + Vector2(-6, 6.0 - tank_fill * 12.0), Vector2(12, tank_fill * 12.0)), Color("393038"))
		"refinery":
			draw_rect(outer, Color("665f69"))
			draw_rect(Rect2(center + Vector2(-8, -7), Vector2(16, 14)), Color("42454b"))
			draw_circle(center, 4.0, Color("e5a15a"))
		"power_generator":
			draw_rect(outer, Color("496b62"))
			draw_rect(Rect2(center + Vector2(-8, -8), Vector2(16, 16)), Color("344940"))
			draw_circle(center, 5.0, Color("a8d2a1") if int(building.get("power_charge", 0)) > 0 else Color("777d79"))
			var charge_fraction := clampf(float(building.get("power_charge", 0)) / float(POWER_GENERATOR_CHARGE_CAPACITY), 0.0, 1.0)
			draw_rect(Rect2(tile_rect.position + Vector2(4, 25), Vector2(24, 3)), Color("333b39"))
			if charge_fraction > 0.0:
				draw_rect(Rect2(tile_rect.position + Vector2(4, 25), Vector2(24.0 * charge_fraction, 3)), Color("95c982"))
		"power_pole":
			draw_rect(outer, Color("485257"))
			draw_line(center + Vector2(0, -10), center + Vector2(0, 10), Color("d1bd87"), 3.0)
			draw_line(center + Vector2(-8, -5), center + Vector2(8, -5), Color("d1bd87"), 3.0)
		"orbital_launch_pad":
			draw_rect(outer, Color("56616b"))
			draw_rect(Rect2(center + Vector2(-9.0, -7.0), Vector2(18.0, 14.0)), Color("333e46"))
			draw_line(center + Vector2(-11.0, 9.0), center + Vector2(11.0, 9.0), Color("d6b06a"), 2.0)
			draw_circle(center, 4.0, Color("80c6bb") if orbital_survey_unlocked else Color("82919a"))
		"heater":
			draw_rect(outer, Color("53636a"))
			draw_circle(center, 7.0, Color("b44e32"))
			draw_line(center + Vector2(-3.0, 4.0), center + Vector2(-1.0, -4.0), Color("ffd18a"), 2.0)
			draw_line(center + Vector2(2.0, 4.0), center + Vector2(4.0, -3.0), Color("ffe1a5"), 2.0)
		"belt", "fast_belt":
			var belt_kind := str(building.get("kind", "belt"))
			draw_rect(outer, Color("557e8d") if belt_kind == "fast_belt" else Color("a17645"))
			var arrow := Vector2(DIRECTIONS[int(building.get("direction", 0))])
			draw_line(center - arrow * 8.0, center + arrow * 8.0, Color("b8ecf0") if belt_kind == "fast_belt" else Color("f2d6a3"), 3.0)
			if not str(building.get("cargo", "")).is_empty():
				draw_circle(center, 4.0, Color("df8d54"))
		"belt_splitter":
			draw_rect(outer, Color("755f48"))
			draw_rect(Rect2(center + Vector2(-5.0, -5.0), Vector2(10.0, 10.0)), Color("49413a"))
			var splitter_direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
			var splitter_forward := Vector2(DIRECTIONS[splitter_direction])
			var splitter_left := Vector2(DIRECTIONS[posmod(splitter_direction - 1, DIRECTIONS.size())])
			var splitter_right := Vector2(DIRECTIONS[posmod(splitter_direction + 1, DIRECTIONS.size())])
			draw_line(center - splitter_forward * 11.0, center, Color("f2d6a3"), 3.0)
			draw_line(center, center + splitter_left * 11.0, Color("c7d6a1"), 3.0)
			draw_line(center, center + splitter_right * 11.0, Color("c7d6a1"), 3.0)
			if not str(building.get("cargo", "")).is_empty():
				draw_circle(center, 3.5, Color("df8d54"))
		"belt_merger":
			draw_rect(outer, Color("526b66"))
			draw_rect(Rect2(center + Vector2(-5.0, -5.0), Vector2(10.0, 10.0)), Color("374a47"))
			var merger_direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
			var merger_forward := Vector2(DIRECTIONS[merger_direction])
			var merger_left := Vector2(DIRECTIONS[posmod(merger_direction - 1, DIRECTIONS.size())])
			var merger_right := Vector2(DIRECTIONS[posmod(merger_direction + 1, DIRECTIONS.size())])
			draw_line(center + merger_left * 11.0, center, Color("c7d6a1"), 3.0)
			draw_line(center + merger_right * 11.0, center, Color("c7d6a1"), 3.0)
			draw_line(center, center + merger_forward * 11.0, Color("f2d6a3"), 3.0)
			if not str(building.get("cargo", "")).is_empty():
				draw_circle(center, 3.5, Color("df8d54"))
		"belt_crossing":
			draw_rect(outer, Color("4c5f62"))
			var horizontal_color := Color("f0d49a")
			var vertical_color := Color("9bd1dc")
			draw_line(center + Vector2(-13.0, 0.0), center + Vector2(-3.0, 0.0), horizontal_color, 4.0)
			draw_line(center + Vector2(3.0, 0.0), center + Vector2(13.0, 0.0), horizontal_color, 4.0)
			draw_line(center + Vector2(0.0, -13.0), center + Vector2(0.0, -3.0), vertical_color, 4.0)
			draw_line(center + Vector2(0.0, 3.0), center + Vector2(0.0, 13.0), vertical_color, 4.0)
			draw_rect(Rect2(center + Vector2(-3.0, -3.0), Vector2(6.0, 6.0)), Color("303b3e"))
			var horizontal_cargo := str(building.get("cross_horizontal_cargo", ""))
			if not horizontal_cargo.is_empty():
				var horizontal_direction := Vector2(DIRECTIONS[posmod(int(building.get("cross_horizontal_direction", 0)), DIRECTIONS.size())])
				draw_circle(center + horizontal_direction * 7.0, 3.0, Color("df8d54"))
			var vertical_cargo := str(building.get("cross_vertical_cargo", ""))
			if not vertical_cargo.is_empty():
				var vertical_direction := Vector2(DIRECTIONS[posmod(int(building.get("cross_vertical_direction", 0)), DIRECTIONS.size())])
				draw_circle(center + vertical_direction * 7.0, 3.0, Color("8ec5c3"))
		"smelter":
			draw_rect(outer, Color("65616a"))
			draw_circle(center, 8.0, Color("eb8552"))
			draw_circle(center, 4.0, Color("ffc77a"))
			var smelter_output_direction: Vector2i = DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
			draw_line(center, center + Vector2(smelter_output_direction) * 12.0, Color("f0d49a"), 2.0)
			var recipe_mode := _normalize_smelter_recipe_mode(building.get("smelter_recipe_mode", "automatic"))
			var badge_color := Color("888d94")
			match recipe_mode:
				"copper_plate":
					badge_color = Color("68b4c0")
				"iron_plate":
					badge_color = Color("d0aa65")
				"steel_plate":
					badge_color = Color("d9825f")
			var badge_rect := _smelter_recipe_badge_rect(tile_rect, smelter_output_direction)
			draw_rect(badge_rect, Color("25272a"))
			draw_rect(badge_rect, badge_color, false, 1.0)
			draw_string(ThemeDB.fallback_font, badge_rect.position + Vector2(1.0, 7.5), _smelter_recipe_badge_text(recipe_mode), HORIZONTAL_ALIGNMENT_LEFT, badge_rect.size.x - 2.0, 7, Color("fff3df"))
		"wire_mill":
			draw_rect(outer, Color("536777"))
			draw_circle(center, 7.0, Color("d2ad6b"), false, 3.0)
			draw_circle(center, 2.5, Color("d2ad6b"))
			draw_line(center + Vector2(-10.0, 0.0), center + Vector2(10.0, 0.0), Color("b5c7ce"), 2.0)
			var output_arrow := Vector2(DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())])
			draw_line(center + output_arrow * 4.0, center + output_arrow * 13.0, Color("f0d49a"), 2.0)
		"circuit_assembler":
			draw_rect(outer, Color("535f69"))
			draw_rect(Rect2(center + Vector2(-8.0, -7.0), Vector2(16.0, 14.0)), Color("343f49"))
			draw_circle(center, 4.0, Color("8ec5c3"))
			var circuit_output_arrow := Vector2(DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())])
			draw_line(center + circuit_output_arrow * 4.0, center + circuit_output_arrow * 13.0, Color("f0d49a"), 2.0)
		"storage_depot":
			draw_rect(outer, Color("685e4b"))
			draw_rect(Rect2(center + Vector2(-9.0, -8.0), Vector2(18.0, 16.0)), Color("827456"))
			draw_line(center + Vector2(-5.0, -2.0), center + Vector2(5.0, -2.0), Color("d4c293"), 2.0)
			draw_line(center + Vector2(-5.0, 3.0), center + Vector2(5.0, 3.0), Color("d4c293"), 2.0)
			var depot_arrow := Vector2(DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())])
			var depot_arrow_tip := center + depot_arrow * 13.0
			var depot_arrow_side := Vector2(-depot_arrow.y, depot_arrow.x)
			draw_line(center + depot_arrow * 4.0, depot_arrow_tip, Color("f0d49a"), 2.5)
			draw_line(depot_arrow_tip, depot_arrow_tip - depot_arrow * 4.0 + depot_arrow_side * 3.0, Color("f0d49a"), 2.0)
			draw_line(depot_arrow_tip, depot_arrow_tip - depot_arrow * 4.0 - depot_arrow_side * 3.0, Color("f0d49a"), 2.0)
			if not str(building.get("storage_output_filter", "")).is_empty():
				draw_circle(center + Vector2(7.0, -7.0), 3.0, Color("76d8c4"))
				draw_circle(center + Vector2(7.0, -7.0), 3.0, Color("eff6d6"), false, 1.0)
		"farm_plot":
			draw_rect(outer, Color("71553b"))
			draw_rect(Rect2(outer.position + Vector2(4.0, 4.0), outer.size - Vector2(8.0, 8.0)), Color("8d6947"))
			var crop_state := str(building.get("crop_state", "empty"))
			if crop_state == "growing":
				draw_line(center + Vector2(0.0, 7.0), center + Vector2(0.0, -5.0), Color("85bf69"), 3.0)
				draw_circle(center + Vector2(-4.0, -2.0), 3.0, Color("9bd47d"))
				draw_circle(center + Vector2(4.0, -4.0), 3.0, Color("9bd47d"))
			elif crop_state == "ripe":
				draw_line(center + Vector2(0.0, 8.0), center + Vector2(0.0, -6.0), Color("85bf69"), 3.0)
				draw_circle(center + Vector2(-5.0, -4.0), 4.0, Color("f4be58"))
				draw_circle(center + Vector2(5.0, -2.0), 4.0, Color("f4be58"))
			else:
				draw_circle(center, 3.0, Color("d2ba85"))
	if kind == "pumpjack" or kind == "refinery" or kind == "heater":
		var consumer_state := str(power_consumer_states.get(cell, "disconnected"))
		var state_color := Color("87c879") if consumer_state == "powered" else Color("e3a65f") if consumer_state == "unpowered" else Color("858b8d")
		draw_circle(center + Vector2(10, -10), 3.0, state_color)


func _draw_player_goal() -> void:
	var world_rect := Rect2(Vector2.ZERO, Vector2(WORLD_SIZE, WORLD_SIZE) * TILE_SIZE)
	draw_rect(world_rect, Color("141a1d"), false, 4.0)


func _default_rail_train_state() -> Dictionary:
	return {
		"exists": false,
		"route": [],
		"station_a": Vector2i(-1, -1),
		"station_b": Vector2i(-1, -1),
		"axis_direction": 0,
		"track_index": 0,
		"target_index": 0,
		"phase": "",
		"travel_direction": 0,
		"travel_progress": 0.0,
		"timer": 0.0,
		"cargo": [],
		"fuel": 0,
	}


func _scan_rail_side(start_cell: Vector2i, direction: int) -> Dictionary:
	if not buildings.has(start_cell) or str(buildings[start_cell].get("kind", "")) != "rail_track":
		return {"valid": false, "error": "A locomotiva precisa ficar sobre um trilho."}
	var track_cells: Array = [start_cell]
	var cursor := start_cell
	var side_directions: Array[int] = [posmod(direction + 1, DIRECTIONS.size()), posmod(direction + 3, DIRECTIONS.size())]
	for _step in range(WORLD_SIZE):
		for side_direction in side_directions:
			var side_cell := cursor + DIRECTIONS[side_direction]
			if not buildings.has(side_cell):
				continue
			var side_kind := str(buildings[side_cell].get("kind", ""))
			if side_kind == "rail_track" or side_kind == "storage_depot":
				return {"valid": false, "error": "A linha não pode ter curvas ou ramificações."}
		var next_cell := cursor + DIRECTIONS[direction]
		if not buildings.has(next_cell):
			return {"valid": false, "error": "A linha precisa terminar em dois depósitos conectados."}
		var next_kind := str(buildings[next_cell].get("kind", ""))
		if next_kind == "storage_depot":
			return {"valid": true, "station": next_cell, "tracks": track_cells}
		if next_kind != "rail_track":
			return {"valid": false, "error": "A linha precisa ser contínua até os dois depósitos."}
		track_cells.append(next_cell)
		cursor = next_cell
	return {"valid": false, "error": "A rota ficou maior que o limite do mundo."}


func _rail_station_has_only_route_link(station: Vector2i, link_direction: int) -> bool:
	for direction in range(DIRECTIONS.size()):
		if direction == link_direction:
			continue
		var neighbor := station + DIRECTIONS[direction]
		if not buildings.has(neighbor):
			continue
		var neighbor_kind := str(buildings[neighbor].get("kind", ""))
		if neighbor_kind == "rail_track" or neighbor_kind == "storage_depot":
			return false
	return true


func _build_rail_route(start_cell: Vector2i, direction: int) -> Dictionary:
	if direction < 0 or direction >= DIRECTIONS.size():
		return {"valid": false, "error": "Escolha uma orientação válida para a locomotiva."}
	var forward := _scan_rail_side(start_cell, direction)
	if not bool(forward.get("valid", false)):
		return forward
	var reverse_direction := posmod(direction + 2, DIRECTIONS.size())
	var backward := _scan_rail_side(start_cell, reverse_direction)
	if not bool(backward.get("valid", false)):
		return backward
	var station_a: Vector2i = backward.get("station", Vector2i(-1, -1))
	var station_b: Vector2i = forward.get("station", Vector2i(-1, -1))
	if station_a == station_b:
		return {"valid": false, "error": "A rota precisa ligar dois depósitos distintos."}
	if not _rail_station_has_only_route_link(station_a, direction) or not _rail_station_has_only_route_link(station_b, reverse_direction):
		return {"valid": false, "error": "Cada depósito da rota precisa ter uma única ligação de trilho."}
	var route: Array = []
	var backward_tracks: Array = backward.get("tracks", [])
	for index in range(backward_tracks.size() - 1, -1, -1):
		route.append(backward_tracks[index])
	var forward_tracks: Array = forward.get("tracks", [])
	for index in range(1, forward_tracks.size()):
		route.append(forward_tracks[index])
	if route.size() < 2:
		return {"valid": false, "error": "A rota precisa de pelo menos dois segmentos de trilho."}
	return {"valid": true, "route": route, "station_a": station_a, "station_b": station_b, "axis_direction": direction}


func _can_place_rail_locomotive(cell: Vector2i) -> bool:
	if current_layer != "surface" or bool(rail_train.get("exists", false)) or not buildings.has(cell):
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA and not lava_foundations.has(cell):
		return false
	if str(buildings[cell].get("kind", "")) != "rail_track" or player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		return false
	for item in VEHICLE_COSTS["rail_locomotive"]:
		if int(inventory.get(item, 0)) < int(VEHICLE_COSTS["rail_locomotive"][item]):
			return false
	return bool(_build_rail_route(cell, direction_index).get("valid", false))


func _place_rail_locomotive(cell: Vector2i) -> void:
	if current_layer != "surface":
		status_message = "A locomotiva só pode ser instalada na superfície."
		return
	if bool(rail_train.get("exists", false)):
		status_message = "Este mundo já tem uma locomotiva de carga."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA and not lava_foundations.has(cell):
		status_message = "Prepare o trilho sobre lava com uma fundação refratária."
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para instalar a locomotiva."
		return
	var route_data := _build_rail_route(cell, direction_index)
	if not bool(route_data.get("valid", false)):
		status_message = str(route_data.get("error", "A rota do trem não é válida."))
		return
	var cost: Dictionary = VEHICLE_COSTS["rail_locomotive"]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			status_message = "Faltam materiais: %s." % _cost_text(cost)
			return
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) - int(cost[item])
	var route: Array = route_data["route"]
	var track_index: int = route.find(cell)
	var last_index := route.size() - 1
	var target_index := 0 if track_index <= last_index - track_index else last_index
	var phase := "loading" if track_index == target_index else "approach"
	rail_train = {
		"exists": true,
		"route": route,
		"station_a": route_data["station_a"],
		"station_b": route_data["station_b"],
		"axis_direction": int(route_data["axis_direction"]),
		"track_index": track_index,
		"target_index": target_index,
		"phase": phase,
		"travel_direction": -1 if target_index == 0 else 1,
		"travel_progress": 0.0,
		"timer": 0.0,
		"cargo": [],
		"fuel": 0,
	}
	status_message = "Locomotiva instalada. Use E perto dela para abastecer e leve carga entre os depósitos."
	queue_redraw()


func _rail_train_station_at_index(track_index: int) -> Vector2i:
	var route: Array = rail_train.get("route", [])
	if route.is_empty():
		return Vector2i(-1, -1)
	return rail_train.get("station_a", Vector2i(-1, -1)) if track_index <= 0 else rail_train.get("station_b", Vector2i(-1, -1))


func _begin_rail_train_trip() -> void:
	if not bool(rail_train.get("exists", false)):
		return
	var route: Array = rail_train.get("route", [])
	var last_index := route.size() - 1
	var track_index := clampi(int(rail_train.get("track_index", 0)), 0, last_index)
	var target_index := last_index if track_index == 0 else 0
	rail_train["target_index"] = target_index
	rail_train["travel_direction"] = 1 if target_index > track_index else -1
	rail_train["travel_progress"] = 0.0
	rail_train["timer"] = 0.0
	if int(rail_train.get("fuel", 0)) <= 0:
		rail_train["phase"] = "waiting_fuel"
		status_message = "O trem aguarda combustível na estação."
		return
	rail_train["fuel"] = int(rail_train.get("fuel", 0)) - 1
	rail_train["phase"] = "moving"
	status_message = "O trem partiu com carga para o outro depósito."


func _advance_rail_train(delta: float) -> void:
	if not bool(rail_train.get("exists", false)):
		return
	var phase := str(rail_train.get("phase", ""))
	var route: Array = rail_train.get("route", [])
	if route.size() < 2:
		return
	var checked_track_index := clampi(int(rail_train.get("track_index", 0)), 0, route.size() - 1)
	if phase == "approach" or phase == "moving":
		var current_cell: Vector2i = route[checked_track_index]
		var next_index := checked_track_index + int(rail_train.get("travel_direction", 1))
		if _is_cold_unheated(current_cell) or (next_index >= 0 and next_index < route.size() and _is_cold_unheated(route[next_index])):
			return
	else:
		var station_cell := _rail_train_station_at_index(checked_track_index)
		if _is_cold_unheated(station_cell):
			return
	if phase == "approach" or phase == "moving":
		var progress := clampf(float(rail_train.get("travel_progress", 0.0)) + delta / RAIL_TRAIN_MOVE_SECONDS, 0.0, float(route.size()))
		var travel_direction := int(rail_train.get("travel_direction", 1))
		var target_index := clampi(int(rail_train.get("target_index", 0)), 0, route.size() - 1)
		var track_index := int(rail_train.get("track_index", 0))
		while progress >= 1.0 and track_index != target_index:
			track_index += travel_direction
			progress -= 1.0
			if track_index == target_index:
				progress = 0.0
				phase = "loading" if phase == "approach" or (rail_train.get("cargo", []) as Array).is_empty() else "unloading"
				rail_train["timer"] = 0.0
				break
		rail_train["track_index"] = track_index
		rail_train["travel_progress"] = progress
		rail_train["phase"] = phase
		return
	if phase == "waiting_fuel":
		return
	var timer := float(rail_train.get("timer", 0.0)) + delta
	while timer >= RAIL_TRAIN_TRANSFER_SECONDS:
		timer -= RAIL_TRAIN_TRANSFER_SECONDS
		phase = str(rail_train.get("phase", ""))
		var track_index := int(rail_train.get("track_index", 0))
		var station_cell := _rail_train_station_at_index(track_index)
		if not buildings.has(station_cell) or str(buildings[station_cell].get("kind", "")) != "storage_depot":
			return
		var station: Dictionary = buildings[station_cell]
		var cargo: Array = rail_train.get("cargo", [])
		if phase == "loading":
			if cargo.size() >= RAIL_TRAIN_CAPACITY:
				_begin_rail_train_trip()
				return
			var stored_items := _normalize_storage_buffer(station.get("stored_items", {}))
			var choice := _storage_depot_output_choice(stored_items, int(station.get("storage_output_next_item", 0)), str(station.get("storage_output_filter", "")))
			var item := str(choice.get("item", ""))
			if item.is_empty():
				if not cargo.is_empty():
					_begin_rail_train_trip()
					return
				timer = 0.0
				break
			stored_items[item] = int(stored_items.get(item, 0)) - 1
			if int(stored_items[item]) <= 0:
				stored_items.erase(item)
			cargo.append(item)
			station["stored_items"] = stored_items
			station["storage_output_next_item"] = int(choice.get("next_index", 0))
			buildings[station_cell] = station
			rail_train["cargo"] = cargo
		elif phase == "unloading":
			if cargo.is_empty():
				_begin_rail_train_trip()
				return
			var stored_items := _normalize_storage_buffer(station.get("stored_items", {}))
			if _storage_buffer_count(stored_items) >= STORAGE_DEPOT_CAPACITY:
				status_message = "O trem aguarda espaço no depósito de destino."
				timer = 0.0
				break
			var item := str(cargo[0])
			if not STORAGE_ITEM_KINDS.has(item):
				cargo.remove_at(0)
				rail_train["cargo"] = cargo
				continue
			stored_items[item] = int(stored_items.get(item, 0)) + 1
			station["stored_items"] = stored_items
			buildings[station_cell] = station
			cargo.remove_at(0)
			rail_train["cargo"] = cargo
			if cargo.is_empty():
				_begin_rail_train_trip()
				return
	rail_train["phase"] = phase
	rail_train["timer"] = minf(timer, RAIL_TRAIN_TRANSFER_SECONDS - 0.001)


func _rail_train_world_position() -> Vector2:
	if not bool(rail_train.get("exists", false)):
		return Vector2.ZERO
	var route: Array = rail_train.get("route", [])
	if route.is_empty():
		return Vector2.ZERO
	var track_index := clampi(int(rail_train.get("track_index", 0)), 0, route.size() - 1)
	var position := _cell_center(route[track_index])
	var phase := str(rail_train.get("phase", ""))
	var progress := clampf(float(rail_train.get("travel_progress", 0.0)), 0.0, 1.0)
	var next_index := track_index + int(rail_train.get("travel_direction", 0))
	if (phase == "approach" or phase == "moving") and progress > 0.0 and next_index >= 0 and next_index < route.size():
		position = position.lerp(_cell_center(route[next_index]), progress)
	return position


func _draw_rail_train() -> void:
	if not bool(rail_train.get("exists", false)):
		return
	var center := _rail_train_world_position()
	var direction: Vector2 = DIRECTIONS[int(rail_train.get("axis_direction", 0))]
	var half_length := Vector2(11.0, 6.0) if direction.x != 0.0 else Vector2(6.0, 11.0)
	draw_rect(Rect2(center - half_length, half_length * 2.0), Color("333940"))
	var cabin_center := center - direction * 3.0
	var cabin_half := Vector2(5.0, 4.0) if direction.x != 0.0 else Vector2(4.0, 5.0)
	draw_rect(Rect2(cabin_center - cabin_half, cabin_half * 2.0), Color("a17c4e"))
	draw_circle(center + direction * 7.0, 3.0, Color("edbd62"))
	draw_rect(Rect2(center - Vector2(10.0, 10.0), Vector2(20.0, 2.0)), Color("181c20"))


func _rail_train_hud_text() -> String:
	if not bool(rail_train.get("exists", false)):
		return "Trem: ausente · trilho Shift+5 · locomotiva Shift+6"
	var phase := str(rail_train.get("phase", ""))
	var phase_label := "carregando"
	match phase:
		"approach":
			phase_label = "indo à estação"
		"moving":
			phase_label = "em trânsito"
		"unloading":
			phase_label = "descarregando"
		"waiting_fuel":
			phase_label = "aguardando combustível"
	var destination := _rail_train_station_at_index(int(rail_train.get("target_index", rail_train.get("track_index", 0))))
	if phase == "loading" or phase == "unloading":
		destination = _rail_train_station_at_index(int(rail_train.get("track_index", 0)))
	return "Trem: %s · destino %d,%d · carga %d/%d · combustível %d/%d" % [phase_label, destination.x, destination.y, (rail_train.get("cargo", []) as Array).size(), RAIL_TRAIN_CAPACITY, int(rail_train.get("fuel", 0)), RAIL_TRAIN_FUEL_CAPACITY]


func _select_building(kind: String) -> void:
	selected_building = kind
	if kind == "rover":
		status_message = "Rastreador selecionado; clique em uma célula livre da superfície."
	elif kind == "rail_locomotive":
		status_message = "Locomotiva selecionada; R orienta uma linha reta entre dois depósitos."
	elif kind == "rail_track":
		status_message = "Trilho selecionado; conecte dois depósitos com uma linha reta."
	elif kind == "lava_foundation":
		status_message = "Fundação refratária selecionada; só pode ser montada sobre lava."
	elif kind == "heater":
		status_message = "Aquecedor selecionado; conecte à rede para aquecer até 4 células em alcance ortogonal."
	elif kind == "orbital_launch_pad":
		status_message = "Base orbital selecionada; instale em terreno livre para lançar o satélite."
	else:
		status_message = "%s selecionada; R gira e clique coloca." % _building_name(kind)


func _place_building(cell: Vector2i) -> void:
	if selected_building == "lava_foundation":
		_place_lava_foundation(cell)
		return
	if selected_building == "rover":
		_place_rover(cell)
		return
	if selected_building == "rail_locomotive":
		_place_rail_locomotive(cell)
		return
	if CITY_BUILDING_COSTS.has(selected_building):
		_place_city_building(cell)
		return
	if current_layer != "surface":
		status_message = "Máquinas de superfície ainda não podem ser colocadas na caverna."
		return
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para construir."
		return
	if buildings.has(cell):
		status_message = "Esse espaço já está ocupado."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER:
		status_message = "Não dá para construir na água."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA and not lava_foundations.has(cell):
		status_message = "Prepare a lava com uma fundação refratária antes de construir."
		return
	if selected_building == "farm_plot":
		if int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_GRASS:
			status_message = "O canteiro precisa ficar em grama aberta."
			return
		if resources.has(cell):
			status_message = "O canteiro precisa de grama sem recurso."
			return
		if city_buildings.has(cell) or village_buildings.has(cell):
			status_message = "O canteiro precisa de uma célula livre, fora de construções da vila."
			return

	var deposit: Dictionary = resources.get(cell, {})
	if selected_building == "drill" or selected_building == "advanced_drill" or selected_building == "electric_drill":
		if deposit.is_empty() or not ORE_KINDS.has(str(deposit.get("kind", ""))) or int(deposit.get("remaining", 0)) <= 0:
			status_message = "A mineradora precisa ficar sobre um depósito de minério ativo."
			return
	elif selected_building == "pumpjack":
		if deposit.is_empty() or str(deposit.get("kind", "")) != "crude_oil" or int(deposit.get("remaining", 0)) <= 0:
			status_message = "A bomba extratora precisa ficar sobre uma jazida ativa de petróleo."
			return
	elif not deposit.is_empty() and int(deposit.get("remaining", 0)) > 0:
		status_message = "Coloque a máquina em um espaço livre."
		return

	var cost: Dictionary = BUILDING_COSTS[selected_building]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			status_message = "Faltam materiais: %s." % _cost_text(cost)
			return
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) - int(cost[item])

	buildings[cell] = {
		"kind": selected_building,
		"direction": direction_index,
		"cargo": "",
		"wire_output": 0,
		"wire_output_kind": "",
		"input_buffer": {},
		"circuit_output": 0,
		"splitter_next_output": 0,
		"splitter_filter_item": "",
		"merger_next_input": 0,
		"merger_input_priority": 0,
		"storage_output_next_item": 0,
		"storage_output_filter": "",
		"cross_horizontal_cargo": "",
		"cross_horizontal_direction": 0,
		"cross_horizontal_next_input": 0,
		"cross_vertical_cargo": "",
		"cross_vertical_direction": 0,
		"cross_vertical_next_input": 0,
		"stored_items": {},
		"ore_buffer": {},
		"smelter_recipe_mode": "automatic",
		"timer": 0.0,
		"crop_state": "empty",
		"crop_timer": 0.0,
		"fluid_cargo": "",
		"fluid_timer": 0.0,
		"crude_oil": 0,
		"power_charge": 0,
		"power_timer": 0.0,
	}
	if selected_building == "advanced_drill":
		goal_complete = true
		status_message = "Mineradora avançada instalada: circuito e aço agora impulsionam a mineração."
	elif selected_building == "power_generator":
		status_message = "Gerador instalado. Use E perto dele para abastecer e F4 para conduzir energia."
	elif selected_building == "power_pole":
		status_message = "Poste instalado. Postes conectados ampliam o alcance da rede."
	elif selected_building == "wire_mill":
		status_message = "Estiradora colocada. Alimente-a com uma esteira e use R para orientar a saída de fios."
	elif selected_building == "circuit_assembler":
		status_message = "Montadora colocada. Alimente-a com dois fios de cobre e uma placa de ferro."
	elif selected_building == "storage_depot":
		status_message = "Depósito colocado. R antes da colocação orienta a saída; conecte uma esteira na seta. E recolhe tudo."
	elif selected_building == "belt_splitter":
		status_message = "Distribuidor colocado. Alimente pela traseira e conecte uma esteira em cada lado."
	elif selected_building == "belt_merger":
		status_message = "Combinador colocado. Alimente pelos lados e conecte uma esteira à saída frontal."
	elif selected_building == "belt_crossing":
		status_message = "Cruzamento colocado. Os canais horizontal e vertical seguem separados."
	else:
		status_message = "%s colocada. Conecte uma esteira na direção da seta." % _building_name(selected_building)
	queue_redraw()


func _can_place_lava_foundation(cell: Vector2i) -> bool:
	if current_layer != "surface" or cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_LAVA or lava_foundations.has(cell):
		return false
	if buildings.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
		return false
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		return false
	var cost: Dictionary = BUILDING_COSTS["lava_foundation"]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			return false
	return true


func _place_lava_foundation(cell: Vector2i) -> void:
	if current_layer != "surface":
		status_message = "Fundação refratária só pode ser montada na superfície."
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para preparar a lava."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_LAVA:
		status_message = "A fundação refratária só se fixa sobre lava."
		return
	if lava_foundations.has(cell) or buildings.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
		status_message = "Essa célula já está preparada ou ocupada."
		return
	var cost: Dictionary = BUILDING_COSTS["lava_foundation"]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			status_message = "Faltam materiais: %s." % _cost_text(cost)
			return
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) - int(cost[item])
	lava_foundations[cell] = true
	status_message = "Fundação refratária instalada. A lava agora aceita caminhada e máquinas."
	queue_redraw()


func _default_vehicle_state() -> Dictionary:
	return {
		"exists": false,
		"position": _cell_center(spawn_cell),
		"fuel": 0,
		"fuel_timer": 0.0,
		"mounted": false,
	}


func _can_place_rover(cell: Vector2i) -> bool:
	if current_layer != "surface" or bool(vehicle_state.get("exists", false)):
		return false
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		return false
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		return false
	if buildings.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER:
		return false
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA and not lava_foundations.has(cell):
		return false
	if int(resources.get(cell, {}).get("remaining", 0)) > 0:
		return false
	return true


func _place_rover(cell: Vector2i) -> void:
	if current_layer != "surface":
		status_message = "O rastreador só pode ser montado na superfície."
		return
	if bool(vehicle_state.get("exists", false)):
		status_message = "Já existe um rastreador neste mundo."
		return
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		status_message = "Essa posição fica fora do mundo."
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para montar o rastreador."
		return
	if buildings.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
		status_message = "O rastreador precisa de uma célula livre."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER:
		status_message = "O rastreador não pode ficar na água."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA and not lava_foundations.has(cell):
		status_message = "Prepare a lava com uma fundação antes de montar o rastreador."
		return
	if int(resources.get(cell, {}).get("remaining", 0)) > 0:
		status_message = "Mova o rastreador para fora dos depósitos de recurso."
		return
	var cost: Dictionary = VEHICLE_COSTS["rover"]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			status_message = "Faltam materiais: %s." % _cost_text(cost)
			return
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) - int(cost[item])
	vehicle_state = {
		"exists": true,
		"position": _cell_center(cell),
		"fuel": 0,
		"fuel_timer": 0.0,
		"mounted": false,
	}
	status_message = "Rastreador montado. Abasteça com carbono ou combustível refinado e pressione V para dirigir."
	queue_redraw()


func _vehicle_is_mounted() -> bool:
	return bool(vehicle_state.get("exists", false)) and bool(vehicle_state.get("mounted", false))


func _is_near_vehicle() -> bool:
	if current_layer != "surface" or not bool(vehicle_state.get("exists", false)):
		return false
	var vehicle_position: Vector2 = vehicle_state.get("position", Vector2.ZERO)
	return player.global_position.distance_to(vehicle_position) <= TILE_SIZE * 1.5


func _toggle_vehicle() -> void:
	if current_layer != "surface":
		status_message = "O rastreador só pode ser usado na superfície."
		return
	if creature_battle.get("active", false):
		status_message = "Encerre a batalha de criaturas antes de dirigir."
		return
	if not bool(vehicle_state.get("exists", false)):
		status_message = "Monte um rastreador antes de dirigir."
		return
	if _vehicle_is_mounted():
		vehicle_state["mounted"] = false
		vehicle_state["position"] = player.global_position
		status_message = "Rastreador estacionado."
		queue_redraw()
		return
	if not _is_near_vehicle():
		status_message = "Chegue até 1,5 tiles do rastreador para montar."
		return
	if int(vehicle_state.get("fuel", 0)) <= 0:
		status_message = "Abasteça o rastreador com carbono antes de dirigir."
		return
	vehicle_state["mounted"] = true
	vehicle_state["position"] = player.global_position
	selected_building = ""
	status_message = "Rastreador ligado: velocidade +60%."
	queue_redraw()


func _refuel_vehicle() -> void:
	if not bool(vehicle_state.get("exists", false)):
		return
	if not _is_near_vehicle():
		status_message = "Chegue perto do rastreador para abastecer."
		return
	var current_fuel := clampi(int(vehicle_state.get("fuel", 0)), 0, VEHICLE_FUEL_CAPACITY)
	var free_capacity := VEHICLE_FUEL_CAPACITY - current_fuel
	if free_capacity <= 0:
		status_message = "O tanque do rastreador já está cheio."
		return
	if int(inventory.get("refined_fuel", 0)) > 0 and free_capacity >= 2:
		inventory["refined_fuel"] = int(inventory.get("refined_fuel", 0)) - 1
		var refined_gain := mini(REFINED_FUEL_VALUE, free_capacity)
		vehicle_state["fuel"] = current_fuel + refined_gain
		status_message = "Combustível refinado abasteceu %d pontos: %d/%d." % [refined_gain, int(vehicle_state["fuel"]), VEHICLE_FUEL_CAPACITY]
		queue_redraw()
		return
	if int(inventory.get("carbon_ore", 0)) > 0:
		inventory["carbon_ore"] = int(inventory.get("carbon_ore", 0)) - 1
		vehicle_state["fuel"] = current_fuel + 1
		status_message = "Rastreador abastecido com carbono: %d/%d." % [int(vehicle_state["fuel"]), VEHICLE_FUEL_CAPACITY]
		queue_redraw()
		return
	if int(inventory.get("refined_fuel", 0)) <= 0:
		status_message = "Falta carbono para abastecer o rastreador."
		return
	inventory["refined_fuel"] = int(inventory.get("refined_fuel", 0)) - 1
	vehicle_state["fuel"] = current_fuel + free_capacity
	status_message = "Combustível refinado completou %d pontos: %d/%d." % [free_capacity, int(vehicle_state["fuel"]), VEHICLE_FUEL_CAPACITY]
	queue_redraw()


func _refuel_rail_train() -> void:
	if not bool(rail_train.get("exists", false)):
		return
	if current_layer != "surface" or player.global_position.distance_to(_rail_train_world_position()) > TILE_SIZE * 1.6:
		status_message = "Chegue perto da locomotiva para abastecer o trem."
		return
	var fuel := clampi(int(rail_train.get("fuel", 0)), 0, RAIL_TRAIN_FUEL_CAPACITY)
	var free_capacity := RAIL_TRAIN_FUEL_CAPACITY - fuel
	if free_capacity <= 0:
		status_message = "A reserva do trem já está cheia."
		return
	var refined_fuel := int(inventory.get("refined_fuel", 0))
	var carbon := int(inventory.get("carbon_ore", 0))
	if refined_fuel > 0 and free_capacity >= REFINED_FUEL_VALUE:
		inventory["refined_fuel"] = refined_fuel - 1
		fuel += REFINED_FUEL_VALUE
		status_message = "Combustível refinado abasteceu três trechos do trem."
	elif carbon > 0:
		inventory["carbon_ore"] = carbon - 1
		fuel += 1
		status_message = "Carbono abasteceu um trecho do trem."
	elif refined_fuel > 0:
		inventory["refined_fuel"] = refined_fuel - 1
		fuel += mini(REFINED_FUEL_VALUE, free_capacity)
		status_message = "Combustível refinado completou a reserva disponível."
	else:
		status_message = "Falta carbono ou combustível refinado para o trem."
		return
	rail_train["fuel"] = clampi(fuel, 0, RAIL_TRAIN_FUEL_CAPACITY)
	if str(rail_train.get("phase", "")) == "waiting_fuel":
		rail_train["fuel"] = int(rail_train["fuel"]) - 1
		rail_train["phase"] = "moving"
		status_message = "Trem abastecido; a viagem foi retomada."
	queue_redraw()


func _vehicle_movement_multiplier() -> float:
	if current_layer == "surface" and _vehicle_is_mounted() and int(vehicle_state.get("fuel", 0)) > 0:
		return VEHICLE_SPEED_MULTIPLIER
	return 1.0


func _advance_vehicle_fuel(delta: float, moved: bool) -> void:
	if not _vehicle_is_mounted():
		return
	vehicle_state["position"] = player.global_position
	if current_layer != "surface" or int(vehicle_state.get("fuel", 0)) <= 0:
		vehicle_state["mounted"] = false
		vehicle_state["fuel_timer"] = 0.0
		return
	if not moved:
		return
	var fuel_timer := float(vehicle_state.get("fuel_timer", 0.0)) + delta
	var fuel := int(vehicle_state.get("fuel", 0))
	while fuel_timer >= VEHICLE_FUEL_SECONDS and fuel > 0:
		fuel_timer -= VEHICLE_FUEL_SECONDS
		fuel -= 1
	vehicle_state["fuel"] = fuel
	vehicle_state["fuel_timer"] = fuel_timer if fuel > 0 else 0.0
	if fuel <= 0:
		vehicle_state["mounted"] = false
		status_message = "O carbono acabou; o rastreador parou e você seguiu a pé."
		queue_redraw()


func _remove_rover(cell: Vector2i) -> void:
	if current_layer != "surface" or _vehicle_is_mounted():
		status_message = "Estacione o rastreador antes de desmontá-lo."
		return
	var vehicle_position: Vector2 = vehicle_state.get("position", Vector2.ZERO)
	if _world_to_cell(vehicle_position) != cell:
		return
	if player.global_position.distance_to(vehicle_position) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para desmontar o rastreador."
		return
	for item in VEHICLE_COSTS["rover"]:
		inventory[item] = int(inventory.get(item, 0)) + int(floor(float(VEHICLE_COSTS["rover"][item]) * 0.5))
	vehicle_state = _default_vehicle_state()
	status_message = "Rastreador desmontado; metade dos materiais foi recuperada."
	queue_redraw()


func _place_city_building(cell: Vector2i) -> void:
	if current_layer != "surface":
		status_message = "As defesas da vila só podem ser construídas na superfície."
		return
	if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		status_message = "Essa posição fica fora do mundo."
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para construir."
		return
	if Vector2(cell).distance_to(Vector2(village_center)) > VILLAGE_BUILD_RADIUS_TILES:
		status_message = "Construa até %d tiles do centro da vila." % VILLAGE_BUILD_RADIUS_TILES
		return
	if city_buildings.has(cell) or village_buildings.has(cell) or buildings.has(cell):
		status_message = "Esse espaço já está ocupado."
		return
	if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER:
		status_message = "Não dá para construir na água."
		return
	if resources.has(cell) and int(resources[cell].get("remaining", 0)) > 0:
		status_message = "Não cubra um recurso; construa em um espaço livre."
		return
	if selected_building == "watchtower" and _city_building_count("watchtower") > 0:
		status_message = "Esta vila já tem uma torre de vigia."
		return
	var cost: Dictionary = CITY_BUILDING_COSTS[selected_building]
	for item in cost:
		if int(inventory.get(item, 0)) < int(cost[item]):
			status_message = "Faltam materiais: %s." % _cost_text(cost)
			return
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) - int(cost[item])
	city_buildings[cell] = {"kind": selected_building}
	status_message = "%s construída; defesa da vila agora é %d." % [_building_name(selected_building), _village_defense_rating()]
	queue_redraw()


func _city_building_count(kind: String) -> int:
	var count := 0
	for building in city_buildings.values():
		if str(building.get("kind", "")) == kind:
			count += 1
	return count


func _village_defense_rating() -> int:
	return mini(5, _city_building_count("wall")) + _city_building_count("watchtower") * 2


func _mine_at_mouse() -> void:
	var cell := _world_to_cell(get_global_mouse_position())
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 3.5:
		status_message = "Aponte para um recurso próximo."
		return
	_mine_cell(cell)


func _mine_cell(cell: Vector2i) -> bool:
	var source_cell := cell
	if current_layer == "cave" and cave_resource_pillars.has(cell):
		var pillar: Dictionary = cave_resource_pillars[cell]
		var linked_cell: Vector2i = pillar.get("surface_cell", cell)
		if resources.has(linked_cell) and str(resources[linked_cell].get("deposit_id", "")) == str(pillar.get("deposit_id", "")):
			source_cell = linked_cell
	if not resources.has(source_cell):
		status_message = "Não há recurso nesse ponto."
		return false
	if current_layer == "cave" and _is_cave_wall(cell):
		status_message = "A parede selada da dungeon não pode ser minerada."
		return false
	var deposit: Dictionary = resources[source_cell]
	var remaining := int(deposit.get("remaining", 0))
	if remaining <= 0:
		status_message = "Esse depósito se esgotou."
		return false
	var kind := str(deposit.get("kind", ""))
	if kind == "crude_oil":
		status_message = "Petróleo bruto exige uma bomba extratora."
		return false
	deposit["remaining"] = remaining - 1
	resources[source_cell] = deposit
	inventory[kind] = int(inventory.get(kind, 0)) + 1
	_mark_element_discovered(kind)
	status_message = "+1 %s (%d restantes na jazida)." % [_item_name(kind), remaining - 1]
	queue_redraw()
	return true


func _toggle_cave_layer() -> void:
	if player.global_position.distance_to(_cell_center(cave_entrance)) > TILE_SIZE * 1.7:
		status_message = "A entrada da caverna está marcada pelo círculo dourado."
		return
	if _vehicle_is_mounted():
		vehicle_state["mounted"] = false
		vehicle_state["position"] = player.global_position
	current_layer = "cave" if current_layer == "surface" else "surface"
	status_message = "Camada: %s. Jazidas mantêm a mesma posição; a sala do guardião fica além do túnel." % _layer_name()
	queue_redraw()


func _advance_combat(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	weapon_skill_cooldown = maxf(0.0, weapon_skill_cooldown - delta)
	player_hurt_timer = maxf(0.0, player_hurt_timer - delta)
	if current_layer == "cave" and not boss_defeated:
		_advance_boss(delta)


func _advance_boss(delta: float) -> void:
	if boss_defeated:
		return
	var distance_to_player := player.global_position.distance_to(boss_position)
	if boss_state == "idle":
		if distance_to_player <= TILE_SIZE * 8.0:
			boss_pattern_index += 1
			boss_attack_kind = "charge" if boss_pattern_index % 2 == 1 else "slam"
			boss_target = player.global_position
			boss_state = "telegraph"
			boss_state_timer = 0.0
			var second_phase := boss_hp <= BOSS_MAX_HP / 2
			if successful_player_dodges >= 2:
				boss_telegraph_duration = 0.58 if not second_phase else 0.42
				successful_player_dodges = 0
				status_message = "O Guardião antecipou suas esquivas: o próximo aviso será mais curto."
			else:
				boss_telegraph_duration = 0.82 if not second_phase else 0.55
				status_message = "O Guardião prepara uma %s." % ("investida" if boss_attack_kind == "charge" else "onda de impacto")
		return

	boss_state_timer += delta
	if boss_state == "telegraph":
		if boss_state_timer >= boss_telegraph_duration:
			boss_state = "charge" if boss_attack_kind == "charge" else "slam"
			boss_state_timer = 0.0
	elif boss_state == "charge":
		var direction := (boss_target - boss_position).normalized()
		var charge_speed := 255.0 if boss_hp > BOSS_MAX_HP / 2 else 315.0
		var charge_distance := charge_speed * delta
		var charge_steps := maxi(1, ceili(charge_distance / (TILE_SIZE * 0.25)))
		for _step in range(charge_steps):
			var next_boss_position := boss_position + direction * (charge_distance / float(charge_steps))
			if _is_cave_wall(_world_to_cell(next_boss_position)):
				boss_state = "recover"
				boss_state_timer = 0.0
				return
			boss_position = next_boss_position
			if player.global_position.distance_to(boss_position) <= TILE_SIZE * 0.85:
				if player.is_dodging():
					successful_player_dodges += 1
					status_message = "Esquiva perfeita: a investida passou."
				else:
					_damage_player(2)
				boss_state = "recover"
				boss_state_timer = 0.0
				return
		if boss_state_timer >= 0.55 or boss_position.distance_to(boss_target) <= 7.0:
			boss_state = "recover"
			boss_state_timer = 0.0
	elif boss_state == "slam":
		if boss_state_timer >= 0.18:
			if player.global_position.distance_to(boss_position) <= 74.0:
				if player.is_dodging():
					successful_player_dodges += 1
					status_message = "Esquiva perfeita: a onda de impacto passou."
				else:
					_damage_player(1)
			boss_state = "recover"
			boss_state_timer = 0.0
	elif boss_state == "recover" and boss_state_timer >= (0.95 if boss_hp > BOSS_MAX_HP / 2 else 0.62):
		boss_state = "idle"
		boss_state_timer = 0.0


func _player_attack() -> void:
	if current_layer == "surface":
		if _attack_nearest_raid_unit():
			return
		_attack_nearest_wild_creature()
		return
	if boss_defeated:
		status_message = "A sala do guardião está livre; siga pela saída aberta."
		return
	if attack_cooldown > 0.0:
		status_message = "A lâmina ainda está se recuperando."
		return
	attack_cooldown = 0.42
	if not _can_hit_boss(52.0):
		status_message = "O golpe não alcançou o guardião; aproxime-se e mire nele."
		return
	_damage_boss(1)
	if not boss_defeated:
		status_message = "Golpe acertou o Guardião de Veio (%d/%d)." % [boss_hp, BOSS_MAX_HP]


func _attack_nearest_wild_creature() -> void:
	if creature_battle.get("active", false):
		status_message = "Deixe seu companheiro lutar; você não causa dano nessa batalha."
		return
	if attack_cooldown > 0.0:
		status_message = "O golpe ainda está se recuperando."
		return
	var target_id := _closest_wild_creature(player.global_position, 54.0, "", "")
	if target_id.is_empty():
		status_message = "Nenhuma criatura ao alcance do golpe."
		return
	var creature: Dictionary = wild_creatures[target_id]
	var to_target: Vector2 = creature.get("position", Vector2.ZERO) - player.global_position
	if player.look_direction.normalized().dot(to_target.normalized()) < 0.35:
		status_message = "Vire-se para acertar a criatura que está atrás de você."
		return
	if int(creature.get("health", 0)) <= 0:
		status_message = "%s está exausta; tente capturá-la com G." % str(creature.get("name", "A criatura"))
		return
	attack_cooldown = 0.42
	var damage := 1 + melee_damage_bonus
	creature["health"] = maxi(0, int(creature.get("health", 1)) - damage)
	creature["state"] = "fleeing" if str(creature.get("template", "")) != "stalker" else "hunting"
	creature["target_position"] = creature.get("position", Vector2.ZERO) + (to_target.normalized() * -TILE_SIZE * 4.0)
	if int(creature["health"]) <= 0:
		creature["state"] = "exhausted"
		creature["recovery_timer"] = 30.0
		status_message = "%s caiu exausta. Use G antes que se recupere." % str(creature.get("name", "A criatura"))
	else:
		status_message = "Golpe acertou %s com %d de dano (%d/%d)." % [str(creature.get("name", "criatura")), damage, int(creature["health"]), int(creature.get("max_health", 1))]
	wild_creatures[target_id] = creature
	queue_redraw()


func _advance_wildlife(delta: float) -> void:
	if current_layer != "surface":
		return
	if creature_battle.get("active", false):
		_advance_creature_battle(delta)
		return
	_advance_companion_recovery(delta)
	var creature_ids: Array = wild_creatures.keys()
	for id_variant in creature_ids:
		var creature_id := str(id_variant)
		if not wild_creatures.has(creature_id):
			continue
		var creature: Dictionary = wild_creatures[creature_id]
		var health := int(creature.get("health", 0))
		var max_health := int(creature.get("max_health", 1))
		if health <= 0:
			creature["recovery_timer"] = maxf(0.0, float(creature.get("recovery_timer", 0.0)) - delta)
			if float(creature["recovery_timer"]) <= 0.0:
				creature["health"] = maxi(1, ceili(float(max_health) * 0.5))
				creature["state"] = "resting"
				creature["recovery_timer"] = 5.0
			wild_creatures[creature_id] = creature
			continue

		creature["think_timer"] = float(creature.get("think_timer", 0.0)) - delta
		creature["attack_timer"] = maxf(0.0, float(creature.get("attack_timer", 0.0)) - delta)
		creature["hunger"] = clampf(float(creature.get("hunger", 0.0)) + delta * 0.006, 0.0, 1.0)
		if float(creature["think_timer"]) <= 0.0:
			creature["think_timer"] = 0.48
			_decide_creature_behavior(creature_id, creature)
		var state := str(creature.get("state", "roaming"))
		if state == "feeding":
			creature["hunger"] = maxf(0.0, float(creature.get("hunger", 0.0)) - delta * 0.18)
			if float(creature["hunger"]) <= 0.12:
				creature["state"] = "resting"
				creature["rest_timer"] = 0.0
		elif state == "resting":
			creature["rest_timer"] = float(creature.get("rest_timer", 0.0)) + delta
			creature["rest_heal_timer"] = float(creature.get("rest_heal_timer", 0.0)) + delta
			if float(creature["rest_heal_timer"]) >= 3.0 and int(creature.get("health", 0)) < max_health:
				creature["health"] = mini(max_health, int(creature["health"]) + 1)
				creature["rest_heal_timer"] = 0.0
			if float(creature["rest_timer"]) >= 4.0:
				creature["rest_timer"] = 0.0
				creature["state"] = "seeking" if float(creature.get("hunger", 0.0)) >= 0.5 else "roaming"
				_creature_choose_roam_target(creature)
		else:
			var speed := float(creature.get("speed", 40.0))
			if state == "fleeing":
				speed *= 1.35
			creature["position"] = _move_creature_position(creature.get("position", Vector2.ZERO), creature.get("target_position", Vector2.ZERO), speed, delta)
			if str(creature.get("template", "")) == "stalker" and state == "hunting":
				var prey_id := str(creature.get("target_id", ""))
				if wild_creatures.has(prey_id):
					var prey: Dictionary = wild_creatures[prey_id]
					if Vector2(creature.get("position", Vector2.ZERO)).distance_to(Vector2(prey.get("position", Vector2.ZERO))) <= 24.0 and float(creature.get("attack_timer", 0.0)) <= 0.0:
						prey["health"] = maxi(0, int(prey.get("health", 1)) - int(creature.get("damage", 1)))
						creature["attack_timer"] = 1.15
						if int(prey["health"]) <= 0:
							prey["state"] = "exhausted"
							prey["recovery_timer"] = 18.0
							creature["hunger"] = 0.0
							creature["state"] = "roaming"
							if player.global_position.distance_to(Vector2(prey.get("position", Vector2.ZERO))) < TILE_SIZE * 6.0:
								status_message = "%s derrubou %s; ela vai se recuperar." % [str(creature.get("name", "Um predador")), str(prey.get("name", "uma presa"))]
						wild_creatures[prey_id] = prey
		wild_creatures[creature_id] = creature


func _advance_companion_recovery(delta: float) -> void:
	for companion_index in range(creature_catalog.size()):
		var companion: Dictionary = creature_catalog[companion_index]
		var health := int(companion.get("health", 0))
		var max_health := maxi(1, int(companion.get("max_health", 1)))
		if health < max_health:
			companion["recovery_timer"] = float(companion.get("recovery_timer", 0.0)) + delta
			if float(companion["recovery_timer"]) >= 3.0:
				companion["health"] = mini(max_health, health + 1)
				companion["recovery_timer"] = 0.0
		else:
			companion["recovery_timer"] = 0.0
		creature_catalog[companion_index] = companion


func _advance_village(delta: float) -> void:
	if villagers.is_empty():
		return
	var advanced_clock := world_clock + delta
	world_day_count += floori(advanced_clock / VILLAGE_DAY_LENGTH)
	world_clock = fposmod(advanced_clock, VILLAGE_DAY_LENGTH)
	var phase := _village_phase_for_clock(world_clock)
	for villager_id in villagers.keys():
		var villager: Dictionary = villagers[villager_id]
		if bool(villager.get("sheltering", false)):
			var shelter: Vector2 = villager.get("home_position", villager.get("position", Vector2.ZERO))
			var current_position: Vector2 = villager.get("position", shelter)
			villager["target_position"] = shelter
			villager["position"] = current_position.move_toward(shelter, 58.0 * delta)
			villager["routine_state"] = "sheltering"
			villagers[villager_id] = villager
			continue
		if str(villager.get("routine_phase", "")) != phase:
			villager["routine_phase"] = phase
			villager["target_position"] = _villager_phase_target(villager, phase)
			villager["routine_state"] = "walking"
		var position: Vector2 = villager.get("position", Vector2.ZERO)
		var target: Vector2 = villager.get("target_position", position)
		if position.distance_to(target) > 5.0:
			villager["position"] = _move_creature_position(position, target, 58.0, delta)
			villager["routine_state"] = "walking"
		else:
			match phase:
				"work":
					villager["routine_state"] = "working"
				"gathering":
					villager["routine_state"] = "socializing"
				_:
					villager["routine_state"] = "at_home"
		villagers[villager_id] = villager


func _village_raid_is_eligible() -> bool:
	return not boss_defeated and not dungeon_id.is_empty() and _village_raid_distance_tiles() <= VILLAGE_RAID_RADIUS_TILES


func _advance_village_raid(delta: float) -> void:
	if current_layer == "surface" and not village_discovered and player.global_position.distance_to(_cell_center(village_center)) <= TILE_SIZE * VILLAGE_BUILD_RADIUS_TILES:
		village_discovered = true
	var state := str(village_raid.get("state", "locked"))
	if state == "locked":
		if village_discovered and world_day_count >= 1 and _village_raid_is_eligible():
			_start_village_raid()
		return
	if state == "warning":
		var warning_timer := maxf(0.0, float(village_raid.get("warning_timer", 0.0)) - delta)
		village_raid["warning_timer"] = warning_timer
		if warning_timer <= 0.0:
			village_raid["state"] = "active"
			_spawn_village_raiders()
			status_message = "As criaturas da dungeon chegaram à vila; derrote-as antes que alcancem o centro."
		queue_redraw()
		return
	if state != "active":
		return
	_advance_village_tower(delta)
	var wall_count := mini(5, _city_building_count("wall"))
	var movement_factor := maxf(0.55, 1.0 - float(wall_count) * 0.09)
	for unit_id in raid_units.keys():
		if not raid_units.has(unit_id):
			continue
		var unit: Dictionary = raid_units[unit_id]
		var position: Vector2 = unit.get("position", _cell_center(dungeon_center))
		var destination := _cell_center(village_center)
		unit["position"] = position.move_toward(destination, VILLAGE_RAIDER_SPEED * movement_factor * delta)
		raid_units[unit_id] = unit
		if Vector2(unit["position"]).distance_to(destination) <= 22.0:
			_resolve_village_raid("reached_town")
			return
	if raid_units.is_empty():
		_resolve_village_raid("repelled")
	queue_redraw()


func _start_village_raid() -> void:
	var tower_count := _city_building_count("watchtower")
	village_raid["state"] = "warning"
	village_raid["warning_total"] = VILLAGE_RAID_WARNING_SECONDS + float(tower_count) * VILLAGE_RAID_TOWER_WARNING_BONUS
	village_raid["warning_timer"] = float(village_raid["warning_total"])
	raid_units.clear()
	raid_tower_timer = 1.0
	_set_village_sheltering(true)
	if raid_alarm_player != null and raid_alarm_player.stream != null:
		raid_alarm_player.play()
	status_message = "Alerta: rastros da dungeon %s apontam para a vila. Prepare a defesa." % dungeon_id
	queue_redraw()


func _spawn_village_raiders() -> void:
	for unit_index in range(2):
		var unit_id := "%s_raider_%d" % [str(village_raid.get("id", "raid")), unit_index]
		var offset := Vector2(-1.0 if unit_index == 0 else 1.0, 0.0) * TILE_SIZE
		raid_units[unit_id] = {
			"id": unit_id,
			"position": _cell_center(dungeon_center) + offset,
			"health": VILLAGE_RAIDER_HP,
			"max_health": VILLAGE_RAIDER_HP,
		}


func _advance_village_tower(delta: float) -> void:
	if _city_building_count("watchtower") == 0:
		return
	raid_tower_timer = maxf(0.0, raid_tower_timer - delta)
	if raid_tower_timer > 0.0:
		return
	raid_tower_timer = 4.0
	var nearest_id := ""
	var nearest_distance := TILE_SIZE * 8.0
	for unit_id in raid_units:
		var unit: Dictionary = raid_units[unit_id]
		var distance := Vector2(unit.get("position", Vector2.ZERO)).distance_to(_cell_center(village_center))
		if distance < nearest_distance:
			nearest_distance = distance
			nearest_id = str(unit_id)
	if nearest_id.is_empty():
		return
	var target: Dictionary = raid_units[nearest_id]
	target["health"] = int(target.get("health", 1)) - 1
	if int(target["health"]) <= 0:
		raid_units.erase(nearest_id)
		if raid_units.is_empty():
			_resolve_village_raid("repelled")
	else:
		raid_units[nearest_id] = target


func _resolve_village_raid(result: String) -> void:
	if not ["active", "warning"].has(str(village_raid.get("state", ""))):
		return
	if result == "reached_town":
		var walls := mini(5, _city_building_count("wall"))
		var towers := _city_building_count("watchtower")
		var damage := maxi(5, 25 - walls * 3 - towers * 5)
		city_integrity = maxi(1, city_integrity - damage)
		village_reputation = clampi(village_reputation - 5, -100, 100)
		status_message = "A invasão chegou ao centro: vila -%d de integridade e -5 de reputação. Ela resistiu." % damage
	else:
		village_reputation = clampi(village_reputation + 5, -100, 100)
		status_message = "A invasão da dungeon foi repelida: +5 de reputação da vila."
	village_raid["state"] = result
	village_raid["warning_timer"] = 0.0
	raid_units.clear()
	_set_village_sheltering(false)
	queue_redraw()


func _set_village_sheltering(is_sheltering: bool) -> void:
	for villager_id in villagers.keys():
		var villager: Dictionary = villagers[villager_id]
		villager["sheltering"] = is_sheltering
		if is_sheltering:
			villager["routine_state"] = "sheltering"
		else:
			villager["routine_phase"] = ""
		villagers[villager_id] = villager


func _attack_nearest_raid_unit() -> bool:
	if str(village_raid.get("state", "locked")) != "active":
		return false
	var closest_id := ""
	var closest_distance := 54.0
	for unit_id in raid_units:
		var unit: Dictionary = raid_units[unit_id]
		var distance := player.global_position.distance_to(Vector2(unit.get("position", Vector2.ZERO)))
		if distance < closest_distance:
			closest_id = str(unit_id)
			closest_distance = distance
	if closest_id.is_empty():
		return false
	if creature_battle.get("active", false):
		status_message = "Encerre a batalha de criaturas antes de atacar os invasores."
		return true
	if attack_cooldown > 0.0:
		status_message = "O golpe ainda está se recuperando."
		return true
	var unit: Dictionary = raid_units[closest_id]
	var to_target: Vector2 = Vector2(unit.get("position", Vector2.ZERO)) - player.global_position
	if player.look_direction.normalized().dot(to_target.normalized()) < 0.35:
		status_message = "Vire-se para acertar o invasor."
		return true
	attack_cooldown = 0.42
	unit["health"] = maxi(0, int(unit.get("health", 1)) - 1 - melee_damage_bonus)
	if int(unit["health"]) <= 0:
		raid_units.erase(closest_id)
		if raid_units.is_empty():
			_resolve_village_raid("repelled")
		else:
			status_message = "Um invasor caiu; faltam %d." % raid_units.size()
	else:
		raid_units[closest_id] = unit
		status_message = "Invasor atingido (%d/%d HP)." % [int(unit["health"]), VILLAGE_RAIDER_HP]
	queue_redraw()
	return true


func _village_phase_for_clock(clock_value: float) -> String:
	var day_progress := fposmod(clock_value, VILLAGE_DAY_LENGTH) / VILLAGE_DAY_LENGTH
	if day_progress < 0.20 or day_progress >= 0.90:
		return "home"
	if day_progress < 0.75:
		return "work"
	return "gathering"


func _villager_phase_target(villager: Dictionary, phase: String) -> Vector2:
	match phase:
		"work":
			var job_cell: Vector2i = villager.get("job_building_cell", Vector2i(-1, -1))
			if _villager_job_matches_building(villager, job_cell) and _villager_meets_work_requirements(villager):
				var worker_target := _villager_job_target(villager, job_cell)
				if worker_target.x >= 0.0 and worker_target.y >= 0.0:
					return worker_target
			return villager.get("work_position", villager.get("home_position", Vector2.ZERO))
		"gathering":
			return villager.get("social_position", _cell_center(village_center))
		_:
			return villager.get("home_position", Vector2.ZERO)


func _nearest_villager(position: Vector2, max_distance: float) -> String:
	if current_layer != "surface":
		return ""
	var closest_id := ""
	var closest_distance := max_distance
	for villager_id in villagers:
		var villager: Dictionary = villagers[villager_id]
		var distance := position.distance_to(Vector2(villager.get("position", Vector2.ZERO)))
		if distance < closest_distance:
			closest_distance = distance
			closest_id = str(villager_id)
	return closest_id


func _interact_surface_target() -> void:
	var action := ""
	var best_distance := INF
	if _is_near_vehicle():
		action = "vehicle"
		best_distance = player.global_position.distance_to(Vector2(vehicle_state.get("position", Vector2.ZERO)))
	var villager_id := _nearest_villager(player.global_position, TILE_SIZE * 1.6)
	if not villager_id.is_empty():
		var villager_position: Vector2 = villagers[villager_id].get("position", Vector2.ZERO)
		var villager_distance := player.global_position.distance_to(villager_position)
		if villager_distance < best_distance:
			action = "villager"
			best_distance = villager_distance
	var farm_cell := _nearest_farm_plot(player.global_position, TILE_SIZE * 1.6)
	if farm_cell.x >= 0:
		var farm_distance := player.global_position.distance_to(_cell_center(farm_cell))
		if farm_distance < best_distance:
			action = "farm_plot"
			best_distance = farm_distance
	var generator_cell := _nearest_power_generator_cell(player.global_position, TILE_SIZE * 1.6)
	if generator_cell.x >= 0:
		var generator_distance := player.global_position.distance_to(_cell_center(generator_cell))
		if generator_distance < best_distance:
			action = "power_generator"
			best_distance = generator_distance
	var launch_pad_cell := _nearest_orbital_launch_pad(player.global_position, TILE_SIZE * 1.6)
	if launch_pad_cell.x >= 0:
		var launch_pad_distance := player.global_position.distance_to(_cell_center(launch_pad_cell))
		if launch_pad_distance < best_distance:
			action = "orbital_launch_pad"
			best_distance = launch_pad_distance
	if bool(rail_train.get("exists", false)):
		var train_distance := player.global_position.distance_to(_rail_train_world_position())
		if train_distance < TILE_SIZE * 1.6 and train_distance < best_distance:
			action = "rail_train"
			best_distance = train_distance
	var depot_cell := _nearest_storage_depot(player.global_position, TILE_SIZE * 1.6)
	if depot_cell.x >= 0:
		var depot_distance := player.global_position.distance_to(_cell_center(depot_cell))
		if depot_distance < best_distance:
			action = "storage_depot"
			best_distance = depot_distance
	var splitter_cell := _nearest_belt_splitter_cell(player.global_position, TILE_SIZE * 1.6)
	if splitter_cell.x >= 0:
		var splitter_distance := player.global_position.distance_to(_cell_center(splitter_cell))
		if splitter_distance < best_distance:
			action = "belt_splitter"
			best_distance = splitter_distance
	var merger_cell := _nearest_belt_merger_cell(player.global_position, TILE_SIZE * 1.6)
	if merger_cell.x >= 0:
		var merger_distance := player.global_position.distance_to(_cell_center(merger_cell))
		if merger_distance < best_distance:
			action = "belt_merger"
			best_distance = merger_distance
	var smelter_cell := _nearest_smelter_cell(player.global_position, TILE_SIZE * 1.6)
	if smelter_cell.x >= 0:
		var smelter_distance := player.global_position.distance_to(_cell_center(smelter_cell))
		if smelter_distance < best_distance:
			action = "smelter"
			best_distance = smelter_distance
	match action:
		"vehicle":
			_refuel_vehicle()
		"villager":
			_interact_villager()
		"farm_plot":
			_interact_farm_plot(farm_cell)
		"power_generator":
			_refuel_power_generator(generator_cell)
		"orbital_launch_pad":
			_launch_survey_satellite(launch_pad_cell)
		"rail_train":
			_refuel_rail_train()
		"storage_depot":
			_collect_storage_depot(depot_cell)
		"belt_splitter":
			_configure_belt_splitter_filter(splitter_cell)
		"belt_merger":
			_cycle_belt_merger_priority(merger_cell)
		"smelter":
			_cycle_smelter_recipe(smelter_cell)
		_:
			_mine_at_mouse()


func _nearest_power_generator_cell(position: Vector2, max_distance: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "power_generator":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _nearest_orbital_launch_pad(position: Vector2, max_distance: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "orbital_launch_pad":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _nearest_storage_depot(position: Vector2, max_distance: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "storage_depot":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _nearest_belt_splitter_cell(position: Vector2, max_distance: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "belt_splitter":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _nearest_belt_merger_cell(position: Vector2, max_distance: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "belt_merger":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _nearest_smelter_cell(position: Vector2, max_distance: float) -> Vector2i:
	if current_layer != "surface":
		return Vector2i(-1, -1)
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "smelter":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _cycle_smelter_recipe(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "smelter":
		return
	var smelter: Dictionary = buildings[cell]
	var recipe_mode := _normalize_smelter_recipe_mode(smelter.get("smelter_recipe_mode", "automatic"))
	var recipe_index := SMELTER_RECIPE_MODES.find(recipe_mode)
	recipe_mode = SMELTER_RECIPE_MODES[(recipe_index + 1) % SMELTER_RECIPE_MODES.size()]
	smelter["smelter_recipe_mode"] = recipe_mode
	smelter["timer"] = 0.0
	buildings[cell] = smelter
	status_message = "Fundidora agora em modo %s." % _smelter_recipe_mode_name(recipe_mode)
	queue_redraw()


func _cycle_belt_merger_priority(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "belt_merger":
		return
	var merger: Dictionary = buildings[cell]
	var input_priority := clampi(int(merger.get("merger_input_priority", 0)), 0, 2)
	input_priority = (input_priority + 1) % 3
	merger["merger_input_priority"] = input_priority
	buildings[cell] = merger
	status_message = "Combinador agora %s." % _merger_priority_label(input_priority)
	queue_redraw()


func _configure_belt_splitter_filter(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "belt_splitter":
		return
	var splitter: Dictionary = buildings[cell]
	var splitter_cargo := str(splitter.get("cargo", ""))
	if not splitter_cargo.is_empty():
		status_message = "Espere o buffer do distribuidor esvaziar antes de mudar o filtro."
		return
	var splitter_direction := posmod(int(splitter.get("direction", 0)), DIRECTIONS.size())
	var input_cell := cell - DIRECTIONS[splitter_direction]
	var filter_candidate := ""
	if buildings.has(input_cell):
		var input_belt: Dictionary = buildings[input_cell]
		var input_cargo := str(input_belt.get("cargo", ""))
		if not input_cargo.is_empty():
			if not _is_belt_kind(str(input_belt.get("kind", ""))) or int(input_belt.get("direction", -1)) != splitter_direction or not STORAGE_ITEM_KINDS.has(input_cargo):
				status_message = "Ajuste o filtro com um item válido na esteira traseira alinhada."
				return
			filter_candidate = input_cargo
	var current_filter := str(splitter.get("splitter_filter_item", ""))
	if not STORAGE_ITEM_KINDS.has(current_filter):
		current_filter = ""
	if filter_candidate.is_empty() or filter_candidate == current_filter:
		splitter["splitter_filter_item"] = ""
		status_message = "Filtro do distribuidor removido; as saídas voltarão a alternar." if not current_filter.is_empty() else "O distribuidor já está sem filtro."
	else:
		splitter["splitter_filter_item"] = filter_candidate
		status_message = "Filtro definido: %s sai à esquerda; os outros itens à direita." % _item_name(filter_candidate)
	buildings[cell] = splitter
	queue_redraw()


func _collect_storage_depot(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "storage_depot":
		return
	var stored_items := _normalize_storage_buffer(buildings[cell].get("stored_items", {}))
	if stored_items.is_empty():
		status_message = "O depósito está vazio."
		return
	var total := _storage_buffer_count(stored_items)
	for item in stored_items:
		inventory[item] = int(inventory.get(item, 0)) + int(stored_items[item])
	var depot: Dictionary = buildings[cell]
	depot["stored_items"] = {}
	buildings[cell] = depot
	status_message = "Você recolheu %d itens do depósito." % total


func _cycle_storage_depot_output_filter() -> void:
	var cell := _nearest_storage_depot(player.global_position, TILE_SIZE * 1.6)
	if cell.x < 0:
		status_message = "Aproxime-se de um depósito para configurar o filtro."
		return
	var depot: Dictionary = buildings[cell]
	var stored_items := _normalize_storage_buffer(depot.get("stored_items", {}))
	var stocked_items: Array = []
	for item_variant in STORAGE_ITEM_KINDS:
		var item := str(item_variant)
		if int(stored_items.get(item, 0)) > 0:
			stocked_items.append(item)
	var current_filter := str(depot.get("storage_output_filter", ""))
	var next_filter := ""
	if stocked_items.is_empty():
		if current_filter.is_empty():
			status_message = "Guarde um item no depósito antes de configurar o filtro."
			return
	elif current_filter.is_empty():
		next_filter = str(stocked_items[0])
	else:
		var current_stock_index := stocked_items.find(current_filter)
		if current_stock_index >= 0:
			if current_stock_index + 1 < stocked_items.size():
				next_filter = str(stocked_items[current_stock_index + 1])
		else:
			next_filter = _next_stored_filter_item(stored_items, current_filter)
	depot["storage_output_filter"] = next_filter
	buildings[cell] = depot
	status_message = "Filtro do depósito removido; a saída voltou ao modo justo." if next_filter.is_empty() else "Filtro do depósito: %s." % _item_name(next_filter)
	queue_redraw()


func _next_stored_filter_item(stored_items: Dictionary, current_filter: String) -> String:
	var item_total := STORAGE_ITEM_KINDS.size()
	if item_total <= 0:
		return ""
	var current_index := STORAGE_ITEM_KINDS.find(current_filter)
	var start_index := (current_index + 1) % item_total if current_index >= 0 else 0
	for offset in range(item_total):
		var item_index := (start_index + offset) % item_total
		var item := str(STORAGE_ITEM_KINDS[item_index])
		if int(stored_items.get(item, 0)) > 0:
			return item
	return ""


func _refuel_power_generator(cell: Vector2i) -> void:
	if not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "power_generator":
		return
	var generator: Dictionary = buildings[cell]
	var charge := clampi(int(generator.get("power_charge", 0)), 0, POWER_GENERATOR_CHARGE_CAPACITY)
	var free_charge := POWER_GENERATOR_CHARGE_CAPACITY - charge
	if free_charge <= 0:
		status_message = "O gerador está com a carga cheia."
		return
	var refined_fuel := int(inventory.get("refined_fuel", 0))
	var carbon := int(inventory.get("carbon_ore", 0))
	if refined_fuel > 0 and free_charge >= REFINED_FUEL_VALUE:
		inventory["refined_fuel"] = refined_fuel - 1
		charge += REFINED_FUEL_VALUE
		status_message = "Combustível refinado abasteceu 3 unidades de carga."
	elif carbon > 0:
		inventory["carbon_ore"] = carbon - 1
		charge += 1
		status_message = "Carbono abasteceu 1 unidade de carga."
	elif refined_fuel > 0:
		inventory["refined_fuel"] = refined_fuel - 1
		charge += mini(REFINED_FUEL_VALUE, free_charge)
		status_message = "Combustível refinado completou a carga disponível."
	else:
		status_message = "Falta carbono ou combustível refinado no inventário."
		return
	generator["power_charge"] = clampi(charge, 0, POWER_GENERATOR_CHARGE_CAPACITY)
	generator["power_timer"] = clampf(float(generator.get("power_timer", 0.0)), 0.0, POWER_GENERATOR_SECONDS_PER_CHARGE - 0.001)
	buildings[cell] = generator
	queue_redraw()


func _launch_survey_satellite(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "orbital_launch_pad":
		return
	if orbital_survey_unlocked:
		status_message = "O satélite de levantamento já está em órbita. Pressione Z para consultar o planeta."
		return
	var missing: Dictionary = {}
	for item in ORBITAL_SATELLITE_COST:
		var required := int(ORBITAL_SATELLITE_COST[item])
		var available := int(inventory.get(item, 0))
		if available < required:
			missing[item] = required - available
	if not missing.is_empty():
		status_message = "Faltam materiais para o satélite: %s." % _cost_text(missing)
		return
	for item in ORBITAL_SATELLITE_COST:
		inventory[item] = int(inventory.get(item, 0)) - int(ORBITAL_SATELLITE_COST[item])
	orbital_survey_unlocked = true
	status_message = "Satélite lançado; pressione Z para ver o planeta inteiro."
	queue_redraw()


func _nearest_farm_plot(position: Vector2, max_distance: float) -> Vector2i:
	var closest_cell := Vector2i(-1, -1)
	var closest_distance := max_distance
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "farm_plot":
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest_cell = cell
			closest_distance = distance
	return closest_cell


func _interact_farm_plot(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "farm_plot":
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 1.6:
		status_message = "Chegue perto do canteiro para plantar ou colher."
		return
	var building: Dictionary = buildings[cell]
	var crop_state := str(building.get("crop_state", "empty"))
	match crop_state:
		"empty":
			if int(inventory.get("crop_seed", 0)) <= 0:
				status_message = "Falta uma semente para plantar no canteiro."
				return
			inventory["crop_seed"] = int(inventory.get("crop_seed", 0)) - 1
			building["crop_state"] = "growing"
			building["crop_timer"] = 0.0
			status_message = "Semente plantada; a fruta solar amadurece em %.0f s." % FARM_CROP_GROW_SECONDS
		"growing":
			var remaining := maxi(0, ceili(FARM_CROP_GROW_SECONDS - float(building.get("crop_timer", 0.0))))
			status_message = "A fruta solar ainda cresce: %d s restantes." % remaining
			return
		"ripe":
			inventory["field_food"] = int(inventory.get("field_food", 0)) + 2
			inventory["crop_seed"] = int(inventory.get("crop_seed", 0)) + 1
			building["crop_state"] = "empty"
			building["crop_timer"] = 0.0
			status_message = "Colheita: +2 frutas solares e +1 semente."
		_:
			building["crop_state"] = "empty"
			building["crop_timer"] = 0.0
			status_message = "O canteiro foi recuperado; plante uma nova semente."
	buildings[cell] = building
	queue_redraw()


func _eat_field_food() -> void:
	if bool(creature_battle.get("active", false)):
		status_message = "Comida de campo não pode ser usada durante uma batalha de criaturas."
		return
	if player_hp >= PLAYER_MAX_HP:
		status_message = "Sua vida já está cheia; a comida foi preservada."
		return
	if int(inventory.get("field_food", 0)) <= 0:
		status_message = "Você não tem comida de campo."
		return
	inventory["field_food"] = int(inventory.get("field_food", 0)) - 1
	var healed := mini(FARM_FOOD_HEAL, PLAYER_MAX_HP - player_hp)
	player_hp += healed
	status_message = "Fruta solar consumida: +%d de vida." % healed


func _nearest_market_trader_id() -> String:
	if current_layer != "surface":
		return ""
	var closest_id := ""
	var closest_distance := TILE_SIZE * MARKET_ACCESS_RADIUS_TILES
	for villager_id in villagers:
		var villager: Dictionary = villagers[villager_id]
		if str(villager.get("role", "")) != "trader":
			continue
		var distance := player.global_position.distance_to(Vector2(villager.get("position", Vector2.ZERO)))
		if distance < closest_distance:
			closest_distance = distance
			closest_id = str(villager_id)
	return closest_id


func _market_access_message() -> String:
	if current_layer != "surface":
		return "O mercado da vila só funciona na superfície."
	var trader_id := _nearest_market_trader_id()
	if trader_id.is_empty():
		return "Chegue perto do comerciante para abrir o mercado."
	var trader: Dictionary = villagers[trader_id]
	var trader_name := str(trader.get("name", "O comerciante"))
	if bool(trader.get("hostile", false)) or bool(trader.get("threatened", false)) or bool(trader.get("sheltering", false)):
		return "%s não está em condição de negociar." % trader_name
	if str(trader.get("request_state", "")) != "complete":
		return "Conclua o pedido de %s para ganhar acesso ao mercado." % trader_name
	if int(trader.get("relationship", 0)) < 20:
		return "%s exige relação 20 para negociar." % trader_name
	return ""


func _toggle_village_market() -> void:
	if market_open:
		_close_village_market("Mercado fechado.")
		return
	var access_message := _market_access_message()
	if not access_message.is_empty():
		status_message = access_message
		return
	market_open = true
	market_side = "buy"
	market_selection = 0
	player.set_process(false)
	status_message = "Banca aberta."
	_refresh_hud()


func _close_village_market(message: String) -> void:
	market_open = false
	market_side = "buy"
	market_selection = 0
	if is_instance_valid(player):
		player.set_process(true)
	status_message = message
	_refresh_hud()


func _handle_market_input(keycode: int) -> void:
	match keycode:
		KEY_O, KEY_ESCAPE:
			_close_village_market("Mercado fechado.")
		KEY_TAB:
			market_side = "sell" if market_side == "buy" else "buy"
			market_selection = 0
			status_message = "Lista de %s." % ("venda" if market_side == "sell" else "compra")
		KEY_UP:
			var offers := _market_offers()
			market_selection = posmod(market_selection - 1, offers.size())
		KEY_DOWN:
			var offers := _market_offers()
			market_selection = posmod(market_selection + 1, offers.size())
		KEY_ENTER, KEY_KP_ENTER:
			_trade_market_offer()
	_refresh_hud()


func _toggle_element_catalog() -> void:
	element_catalog_open = not element_catalog_open
	if element_catalog_open:
		market_open = false
		selected_building = ""
		status_message = "O catálogo acompanha os elementos já descobertos."
	else:
		status_message = "Catálogo fechado."
	_refresh_hud()
	queue_redraw()


func _handle_element_catalog_input(keycode: int) -> void:
	match keycode:
		KEY_I, KEY_ESCAPE:
			element_catalog_open = false
			status_message = "Catálogo fechado."
		KEY_UP:
			element_catalog_selection = posmod(element_catalog_selection - 1, maxi(1, periodic_elements.size()))
		KEY_DOWN:
			element_catalog_selection = posmod(element_catalog_selection + 1, maxi(1, periodic_elements.size()))
	_refresh_hud()


func _element_catalog_hud_text() -> String:
	if periodic_elements.is_empty():
		return "Tabela periódica indisponível.\n%s" % status_message
	element_catalog_selection = clampi(element_catalog_selection, 0, periodic_elements.size() - 1)
	var selected: Dictionary = periodic_elements[element_catalog_selection]
	var first_visible := clampi(element_catalog_selection - 4, 0, maxi(0, periodic_elements.size() - 9))
	var lines: Array[String] = ["Tabela periódica · %d/%d descobertos" % [_element_catalog_discovery_count(), periodic_elements.size()]]
	lines.append("Origem: %s · Produto: %s" % [_element_source_name(str(selected.get("source", "mineral"))).capitalize(), _item_name(str(selected.get("product_id", "")))])
	for element_index in range(first_visible, mini(periodic_elements.size(), first_visible + 9)):
		var element: Dictionary = periodic_elements[element_index]
		var item_id := str(element.get("item_id", ""))
		var marker := ">" if element_index == element_catalog_selection else " "
		var discovery := "descoberto" if discovered_elements.has(item_id) else "não encontrado"
		lines.append("%s %03d %s  %s · %s" % [marker, int(element.get("z", 0)), str(element.get("symbol", "")), str(element.get("name", "")), discovery])
	lines.append("↑/↓ navegar · I/Esc fechar · depósito e barra são itens comerciáveis")
	lines.append(status_message)
	return "\n".join(lines)


func _market_offers() -> Array[Dictionary]:
	var offers: Array[Dictionary] = (MARKET_SELL_OFFERS if market_side == "sell" else MARKET_BUY_OFFERS).duplicate(true)
	var seen_items: Dictionary = {}
	for offer in offers:
		seen_items[str(offer.get("item", ""))] = true
	for element in periodic_elements:
		var item_id := str(element.get("item_id", ""))
		var product_id := str(element.get("product_id", ""))
		var can_offer_for_sale := market_side != "sell" or int(inventory.get(item_id, 0)) > 0
		if can_offer_for_sale and not seen_items.has(item_id):
			offers.append({"item": item_id, "price": _element_trade_price(item_id)})
			seen_items[item_id] = true
		can_offer_for_sale = market_side != "sell" or int(inventory.get(product_id, 0)) > 0
		if can_offer_for_sale and not seen_items.has(product_id):
			offers.append({"item": product_id, "price": _element_trade_price(product_id)})
			seen_items[product_id] = true
	return offers


func _trade_market_offer() -> bool:
	if not market_open:
		return false
	if not ["buy", "sell"].has(market_side):
		market_side = "buy"
		market_selection = 0
	var access_message := _market_access_message()
	if not access_message.is_empty():
		_close_village_market(access_message)
		return false
	var offers := _market_offers()
	if offers.is_empty():
		status_message = "Esta banca não tem ofertas."
		return false
	market_selection = clampi(market_selection, 0, offers.size() - 1)
	var offer: Dictionary = offers[market_selection]
	var item := str(offer.get("item", ""))
	var price := maxi(0, int(offer.get("price", 0)))
	var current_amount := maxi(0, int(inventory.get(item, 0)))
	var credits := maxi(0, int(inventory.get("credits", 0)))
	if market_side == "buy":
		if credits < price:
			status_message = "Faltam %d créditos para comprar %s." % [price - credits, _item_name(item)]
			return false
		inventory["credits"] = credits - price
		inventory[item] = current_amount + 1
		_mark_element_discovered(item)
		status_message = "Comprou 1 %s por %d créditos." % [_item_name(item), price]
		return true
	if current_amount <= 0:
		status_message = "Você não tem %s para vender." % _item_name(item)
		return false
	inventory[item] = current_amount - 1
	inventory["credits"] = credits + price
	_mark_element_discovered(item)
	status_message = "Vendeu 1 %s por %d créditos." % [_item_name(item), price]
	return true


func _market_hud_text() -> String:
	var trader_id := _nearest_market_trader_id()
	var trader_name := str(villagers.get(trader_id, {}).get("name", "Comerciante"))
	var offers := _market_offers()
	var side_name := "Comprar" if market_side == "buy" else "Vender"
	market_selection = clampi(market_selection, 0, offers.size() - 1)
	var first_visible := clampi(market_selection - 3, 0, maxi(0, offers.size() - 7))
	var lines: Array[String] = ["Mercado local · %s" % trader_name, "Créditos: %d" % int(inventory.get("credits", 0)), "%s · Tab alterna a lista · %d ofertas" % [side_name, offers.size()]]
	for offer_index in range(first_visible, mini(offers.size(), first_visible + 7)):
		var offer: Dictionary = offers[offer_index]
		var marker := ">" if offer_index == market_selection else " "
		lines.append("%s %d/%d. %s · %d cr" % [marker, offer_index + 1, offers.size(), _item_name(str(offer.get("item", ""))), int(offer.get("price", 0))])
	lines.append("↑/↓ escolher · Enter trocar 1")
	lines.append("O / Esc fechar · jogo pausado")
	lines.append(status_message)
	return "\n".join(lines)


func _interact_villager() -> void:
	var villager_id := _nearest_villager(player.global_position, TILE_SIZE * 1.6)
	if villager_id.is_empty():
		status_message = "Chegue perto de um morador para conversar."
		return
	var villager: Dictionary = villagers[villager_id]
	var relationship := int(villager.get("relationship", 0))
	if bool(villager.get("hostile", false)):
		status_message = "%s não confia em você; a intimidação fechou esta relação." % str(villager.get("name", "O morador"))
		return
	if villager_id == blacksmith_id and str(villager.get("request_state", "")) == "complete" and not blacksmith_upgrade_used:
		if village_reputation < BLACKSMITH_REPUTATION_REQUIREMENT or relationship < BLACKSMITH_RELATIONSHIP_REQUIREMENT:
			status_message = "O ferreiro exige reputação %d e relação %d; agora você tem %d e %d." % [BLACKSMITH_REPUTATION_REQUIREMENT, BLACKSMITH_RELATIONSHIP_REQUIREMENT, village_reputation, relationship]
			return
		if int(inventory.get("iron_plate", 0)) < 2:
			status_message = "O ferreiro melhora sua lâmina por 2 placas de ferro."
			return
		inventory["iron_plate"] = int(inventory.get("iron_plate", 0)) - 2
		melee_damage_bonus += 1
		blacksmith_upgrade_used = true
		status_message = "Lâmina afiada: ataques contra criaturas agora causam +1 de dano."
		return
	var request_state := str(villager.get("request_state", "available"))
	match request_state:
		"available":
			villager["request_state"] = "accepted"
			status_message = "%s pede %d %s. Traga e pressione E outra vez." % [str(villager.get("name", "O morador")), int(villager.get("request_quantity", 1)), _item_name(str(villager.get("request_item", "")))]
		"accepted":
			var item := str(villager.get("request_item", ""))
			var quantity := int(villager.get("request_quantity", 1))
			if int(inventory.get(item, 0)) < quantity:
				status_message = "%s ainda precisa de %d %s; você tem %d." % [str(villager.get("name", "O morador")), quantity, _item_name(item), int(inventory.get(item, 0))]
				return
			inventory[item] = int(inventory.get(item, 0)) - quantity
			inventory["bio_capsule"] = int(inventory.get("bio_capsule", 0)) + 1
			villager["request_state"] = "complete"
			villager["relationship"] = clampi(relationship + 20, -100, 100)
			village_reputation = clampi(village_reputation + 10, -100, 100)
			status_message = "%s agradece: +20 de relação, +10 de reputação e um bio-selo." % str(villager.get("name", "O morador"))
		"complete":
			status_message = "%s já agradeceu pelo pedido. Reputação da vila: %d." % [str(villager.get("name", "O morador")), village_reputation]
		"abandoned":
			status_message = "%s não quer retomar o pedido depois da intimidação." % str(villager.get("name", "O morador"))
		_:
			status_message = "%s não tem um pedido aberto." % str(villager.get("name", "O morador"))
	villagers[villager_id] = villager


func _toggle_villager_work_contract() -> void:
	var villager_id := _nearest_villager(player.global_position, TILE_SIZE * 1.6)
	if villager_id.is_empty():
		status_message = "Chegue perto do ferreiro ou fazendeiro para contratar ou dispensar."
		return
	var villager: Dictionary = villagers[villager_id]
	var role := str(villager.get("role", ""))
	if not ["blacksmith", "farmer"].has(role):
		status_message = "%s não tem posto automatizado neste update." % str(villager.get("name", "Esse morador"))
		return
	var assigned_cell: Vector2i = villager.get("job_building_cell", Vector2i(-1, -1))
	if assigned_cell.x >= 0 and assigned_cell.y >= 0:
		villager["job_building_cell"] = Vector2i(-1, -1)
		if _village_phase_for_clock(world_clock) == "work":
			villager["target_position"] = villager.get("work_position", villager.get("home_position", Vector2.ZERO))
			villager["routine_state"] = "walking"
		villagers[villager_id] = villager
		status_message = "%s foi dispensado e voltou ao posto da vila." % str(villager.get("name", "O morador"))
		return
	if bool(villager.get("hostile", false)) or bool(villager.get("threatened", false)):
		status_message = "%s não aceita um contrato enquanto estiver hostil ou ameaçado." % str(villager.get("name", "O morador"))
		return
	if str(villager.get("request_state", "")) != "complete" or int(villager.get("relationship", 0)) < 20:
		status_message = "Complete o pedido de %s e alcance relação 20 antes de contratar." % _villager_role_name(role)
		return
	var job_cell := Vector2i(-1, -1)
	if role == "blacksmith":
		job_cell = _nearest_free_smelter(villager)
		if job_cell.x < 0:
			status_message = "Construa uma fundidora livre e acessível em até %d tiles do posto do ferreiro." % int(BLACKSMITH_SMELTER_RADIUS_TILES)
			return
	else:
		job_cell = _nearest_free_farm_plot(villager)
		if job_cell.x < 0:
			status_message = "Construa um canteiro livre e acessível em até %d tiles do posto do fazendeiro." % int(FARMER_PLOT_RADIUS_TILES)
			return
	villager["job_building_cell"] = job_cell
	if _village_phase_for_clock(world_clock) == "work":
		villager["routine_phase"] = "work"
		villager["target_position"] = _villager_job_target(villager, job_cell)
		villager["routine_state"] = "walking"
	villagers[villager_id] = villager
	if role == "blacksmith":
		status_message = "%s contratado para a fundidora: +50%% de velocidade quando estiver trabalhando." % str(villager.get("name", "O ferreiro"))
	else:
		status_message = "%s contratado para cuidar do canteiro durante o expediente." % str(villager.get("name", "O fazendeiro"))


func _nearest_free_smelter(villager: Dictionary) -> Vector2i:
	var origin: Vector2 = villager.get("work_position", villager.get("position", Vector2.ZERO))
	var best_cell := Vector2i(-1, -1)
	var best_distance := TILE_SIZE * BLACKSMITH_SMELTER_RADIUS_TILES + 1.0
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "smelter" or _smelter_has_assigned_worker(cell):
			continue
		if _smelter_worker_target(cell).x < 0.0:
			continue
		var distance := origin.distance_to(_cell_center(cell))
		if distance <= TILE_SIZE * BLACKSMITH_SMELTER_RADIUS_TILES and distance < best_distance:
			best_cell = cell
			best_distance = distance
	return best_cell


func _smelter_worker_target(cell: Vector2i) -> Vector2:
	return _worksite_worker_target(cell)


func _farm_plot_worker_target(cell: Vector2i) -> Vector2:
	return _worksite_worker_target(cell)


func _worksite_worker_target(cell: Vector2i) -> Vector2:
	var offsets: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1)]
	for offset in offsets:
		var target := _cell_center(cell + offset)
		if _is_wild_walkable(target):
			return target
	return Vector2(-1.0, -1.0)


func _smelter_has_assigned_worker(cell: Vector2i) -> bool:
	for villager in villagers.values():
		if villager.get("job_building_cell", Vector2i(-1, -1)) == cell:
			return true
	return false


func _nearest_free_farm_plot(villager: Dictionary) -> Vector2i:
	var origin: Vector2 = villager.get("work_position", villager.get("position", Vector2.ZERO))
	var best_cell := Vector2i(-1, -1)
	var best_distance := TILE_SIZE * FARMER_PLOT_RADIUS_TILES + 1.0
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "farm_plot" or _farm_plot_has_assigned_worker(cell):
			continue
		if _farm_plot_worker_target(cell).x < 0.0:
			continue
		var distance := origin.distance_to(_cell_center(cell))
		if distance <= TILE_SIZE * FARMER_PLOT_RADIUS_TILES and distance < best_distance:
			best_cell = cell
			best_distance = distance
	return best_cell


func _farm_plot_has_assigned_worker(cell: Vector2i) -> bool:
	for villager in villagers.values():
		if villager.get("job_building_cell", Vector2i(-1, -1)) == cell:
			return true
	return false


func _villager_job_matches_building(villager: Dictionary, cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or not buildings.has(cell):
		return false
	var role := str(villager.get("role", ""))
	var kind := str(buildings[cell].get("kind", ""))
	return (role == "blacksmith" and kind == "smelter") or (role == "farmer" and kind == "farm_plot")


func _villager_meets_work_requirements(villager: Dictionary) -> bool:
	return str(villager.get("request_state", "")) == "complete" and int(villager.get("relationship", 0)) >= 20 and not bool(villager.get("hostile", false)) and not bool(villager.get("threatened", false)) and not bool(villager.get("sheltering", false))


func _villager_job_target(villager: Dictionary, cell: Vector2i) -> Vector2:
	if str(villager.get("role", "")) == "farmer":
		return _farm_plot_worker_target(cell)
	return _smelter_worker_target(cell)


func _active_smelter_worker(cell: Vector2i) -> Dictionary:
	if not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "smelter" or _village_phase_for_clock(world_clock) != "work":
		return {}
	var worker_target := _smelter_worker_target(cell)
	if worker_target.x < 0.0:
		return {}
	for villager in villagers.values():
		if villager.get("job_building_cell", Vector2i(-1, -1)) != cell:
			continue
		if str(villager.get("role", "")) != "blacksmith" or not _villager_meets_work_requirements(villager):
			continue
		if str(villager.get("routine_state", "")) != "working":
			continue
		var worker_position: Vector2 = villager.get("position", Vector2.ZERO)
		if worker_position.distance_to(worker_target) <= 5.0:
			return villager
	return {}


func _active_farm_worker(cell: Vector2i) -> Dictionary:
	if not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "farm_plot" or _village_phase_for_clock(world_clock) != "work":
		return {}
	var worker_target := _farm_plot_worker_target(cell)
	if worker_target.x < 0.0:
		return {}
	for villager in villagers.values():
		if villager.get("job_building_cell", Vector2i(-1, -1)) != cell or str(villager.get("role", "")) != "farmer":
			continue
		if not _villager_meets_work_requirements(villager) or str(villager.get("routine_state", "")) != "working":
			continue
		var worker_position: Vector2 = villager.get("position", Vector2.ZERO)
		if worker_position.distance_to(worker_target) <= 5.0:
			return villager
	return {}


func _clear_villager_work_contracts(cell: Vector2i) -> void:
	for villager_id in villagers.keys():
		var villager: Dictionary = villagers[villager_id]
		if villager.get("job_building_cell", Vector2i(-1, -1)) != cell:
			continue
		villager["job_building_cell"] = Vector2i(-1, -1)
		if _village_phase_for_clock(world_clock) == "work":
			villager["target_position"] = villager.get("work_position", villager.get("home_position", Vector2.ZERO))
			villager["routine_state"] = "walking"
		villagers[villager_id] = villager


func _validate_villager_job_assignments() -> void:
	var claimed_cells: Dictionary = {}
	for villager_id in villagers.keys():
		var villager: Dictionary = villagers[villager_id]
		var cell: Vector2i = villager.get("job_building_cell", Vector2i(-1, -1))
		if cell.x < 0 or cell.y < 0:
			continue
		if not _villager_job_matches_building(villager, cell) or _villager_job_target(villager, cell).x < 0.0 or claimed_cells.has(cell):
			villager["job_building_cell"] = Vector2i(-1, -1)
			if _village_phase_for_clock(world_clock) == "work":
				villager["target_position"] = villager.get("work_position", villager.get("home_position", Vector2.ZERO))
				villager["routine_state"] = "walking"
			villagers[villager_id] = villager
			continue
		claimed_cells[cell] = true


func _intimidate_nearest_villager() -> void:
	var villager_id := _nearest_villager(player.global_position, TILE_SIZE * 1.6)
	if villager_id.is_empty():
		status_message = "Não há morador perto para intimidar."
		return
	var villager: Dictionary = villagers[villager_id]
	if bool(villager.get("threatened", false)):
		status_message = "%s já sabe que você é uma ameaça e não cede mais." % str(villager.get("name", "O morador"))
		return
	villager["threatened"] = true
	villager["relationship"] = clampi(int(villager.get("relationship", 0)) - 20, -100, 100)
	if ["available", "accepted"].has(str(villager.get("request_state", ""))):
		villager["request_state"] = "abandoned"
	if int(villager["relationship"]) <= -20:
		villager["hostile"] = true
	village_reputation = clampi(village_reputation - 5, -100, 100)
	villagers[villager_id] = villager
	status_message = "Você intimidou %s: relação -20, reputação da vila -5; o pedido foi perdido." % str(villager.get("name", "O morador"))


func _decide_creature_behavior(creature_id: String, creature: Dictionary) -> void:
	var template := str(creature.get("template", ""))
	var position: Vector2 = creature.get("position", Vector2.ZERO)
	if template == "stalker" and int(creature.get("health", 0)) <= ceili(float(int(creature.get("max_health", 1))) * 0.35):
		if str(creature.get("state", "")) != "fleeing":
			var away_from_player: Vector2 = position - player.global_position
			if away_from_player.length_squared() < 1.0:
				away_from_player = Vector2.UP
			creature["state"] = "fleeing"
			creature["target_position"] = position + away_from_player.normalized() * TILE_SIZE * 4.0
			return
		if position.distance_to(Vector2(creature.get("target_position", position))) > 24.0:
			return
		creature["state"] = "resting"
		creature["rest_timer"] = 0.0
		return
	var predator_id := _closest_wild_creature(position, TILE_SIZE * 4.0, "stalker", creature_id)
	if template != "stalker" and not predator_id.is_empty():
		var predator: Dictionary = wild_creatures[predator_id]
		var away: Vector2 = position - Vector2(predator.get("position", position))
		if away.length_squared() < 1.0:
			away = Vector2.RIGHT
		creature["state"] = "fleeing"
		creature["target_position"] = position + away.normalized() * TILE_SIZE * 5.0
		return
	if template != "stalker" and position.distance_to(player.global_position) < TILE_SIZE * 2.2:
		var away_from_player: Vector2 = position - player.global_position
		if away_from_player.length_squared() < 1.0:
			away_from_player = Vector2.UP
		creature["state"] = "fleeing"
		creature["target_position"] = position + away_from_player.normalized() * TILE_SIZE * 4.0
		return
	if template == "stalker":
		var prey_id := _closest_wild_prey(position, TILE_SIZE * 5.0, creature_id)
		if not prey_id.is_empty():
			var prey: Dictionary = wild_creatures[prey_id]
			creature["state"] = "hunting"
			creature["target_id"] = prey_id
			creature["target_position"] = prey.get("position", position)
			return
		if str(creature.get("state", "")) == "hunting":
			creature["state"] = "roaming"
			creature.erase("target_id")
		if float(creature.get("hunger", 0.0)) > 0.75:
			creature["state"] = "resting"
			return
		_creature_choose_roam_target(creature)
		return
	var current_state := str(creature.get("state", ""))
	if current_state == "feeding":
		return
	if current_state == "resting":
		return
	if position.distance_to(Vector2(creature.get("target_position", position))) < 14.0:
		creature["state"] = "feeding" if float(creature.get("hunger", 0.0)) >= 0.5 else "resting"
		creature["think_timer"] = 1.0
	else:
		creature["state"] = "seeking" if float(creature.get("hunger", 0.0)) >= 0.5 else "roaming"
		if str(creature.get("state", "")) != "seeking" and position.distance_to(Vector2(creature.get("target_position", position))) < TILE_SIZE:
			_creature_choose_roam_target(creature)


func _creature_choose_roam_target(creature: Dictionary) -> void:
	var rng := RandomNumberGenerator.new()
	var decision_seed := int(creature.get("decision_seed", 1)) + int(creature.get("decision_count", 0)) * 104729
	rng.seed = decision_seed if decision_seed != 0 else 1
	creature["decision_count"] = int(creature.get("decision_count", 0)) + 1
	var origin_cell := _world_to_cell(creature.get("position", Vector2.ZERO))
	var target := Vector2(creature.get("position", Vector2.ZERO))
	for _attempt in range(12):
		var candidate := origin_cell + Vector2i(rng.randi_range(-6, 6), rng.randi_range(-6, 6))
		if _is_wild_walkable(_cell_center(candidate)):
			target = _cell_center(candidate)
			break
	creature["target_position"] = target


func _closest_wild_prey(position: Vector2, max_distance: float, ignore_id: String) -> String:
	var closest_id := ""
	var closest_distance := max_distance
	for id_variant in wild_creatures.keys():
		var creature_id := str(id_variant)
		if creature_id == ignore_id:
			continue
		var creature: Dictionary = wild_creatures[creature_id]
		if not ["grazer", "skitter"].has(str(creature.get("template", ""))) or int(creature.get("health", 0)) <= 0:
			continue
		var distance := position.distance_to(Vector2(creature.get("position", Vector2.ZERO)))
		if distance < closest_distance:
			closest_distance = distance
			closest_id = creature_id
	return closest_id


func _closest_wild_creature(position: Vector2, max_distance: float, required_template: String, ignore_id: String) -> String:
	var closest_id := ""
	var closest_distance := max_distance
	for id_variant in wild_creatures.keys():
		var creature_id := str(id_variant)
		if creature_id == ignore_id:
			continue
		var creature: Dictionary = wild_creatures[creature_id]
		if not required_template.is_empty() and str(creature.get("template", "")) != required_template:
			continue
		if not required_template.is_empty() and int(creature.get("health", 0)) <= 0:
			continue
		if str(creature.get("state", "")) == "battle":
			continue
		var distance := position.distance_to(Vector2(creature.get("position", Vector2.ZERO)))
		if distance < closest_distance:
			closest_distance = distance
			closest_id = creature_id
	return closest_id


func _move_creature_position(position: Vector2, target: Vector2, speed: float, delta: float) -> Vector2:
	var difference := target - position
	if difference.length() <= 1.0:
		return position
	var direction := difference.normalized()
	var distance := minf(difference.length(), speed * delta)
	var steps := maxi(1, ceili(distance / (TILE_SIZE * 0.25)))
	var result := position
	for _step in range(steps):
		var candidate := result + direction * (distance / float(steps))
		if not _is_wild_walkable(candidate):
			break
		result = candidate
	return result


func _find_open_creature_position(position: Vector2) -> Vector2:
	var origin_cell := _world_to_cell(position)
	var offsets: Array[Vector2i] = [
		Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1),
		Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1), Vector2i(1, -1),
		Vector2i(2, 0), Vector2i(0, 2), Vector2i(-2, 0), Vector2i(0, -2),
	]
	for offset in offsets:
		var candidate := _cell_center(origin_cell + offset)
		if _is_wild_walkable(candidate):
			return candidate
	return _cell_center(spawn_cell)


func _is_wild_walkable(position: Vector2) -> bool:
	var cell := _world_to_cell(position)
	if cell.x < 1 or cell.y < 1 or cell.x >= WORLD_SIZE - 1 or cell.y >= WORLD_SIZE - 1:
		return false
	var terrain_kind := int(terrain.get(cell, TERRAIN_WATER))
	if terrain_kind == TERRAIN_WATER or (terrain_kind == TERRAIN_LAVA and not lava_foundations.has(cell)):
		return false
	if resources.has(cell):
		var resource: Dictionary = resources[cell]
		if str(resource.get("kind", "")) in ["wood", "stone"] and int(resource.get("remaining", 0)) > 0:
			return false
	return true


func _craft_bio_capsule() -> void:
	if int(inventory.get("wood", 0)) < 1 or int(inventory.get("stone", 0)) < 1:
		status_message = "Um bio-selo precisa de 1 madeira e 1 pedra."
		return
	inventory["wood"] = int(inventory.get("wood", 0)) - 1
	inventory["stone"] = int(inventory.get("stone", 0)) - 1
	inventory["bio_capsule"] = int(inventory.get("bio_capsule", 0)) + 1
	status_message = "Bio-selo montado. Aproxime-se de uma criatura para capturá-la."


func _craft_bond_charm() -> void:
	if creature_battle.get("active", false):
		status_message = "Prepare o amuleto antes da batalha."
		return
	if int(inventory.get("circuit", 0)) < 1 or int(inventory.get("iron_plate", 0)) < 1:
		status_message = "O amuleto de vínculo precisa de 1 circuito e 1 placa de ferro."
		return
	inventory["circuit"] = int(inventory.get("circuit", 0)) - 1
	inventory["iron_plate"] = int(inventory.get("iron_plate", 0)) - 1
	inventory["bond_charm"] = int(inventory.get("bond_charm", 0)) + 1
	status_message = "Amuleto de vínculo montado. Pressione U para equipá-lo."


func _toggle_bond_charm() -> void:
	if creature_battle.get("active", false):
		status_message = "Só é possível trocar equipamento fora de batalha."
		return
	var companion_index := _companion_index(selected_companion_id)
	if companion_index < 0:
		status_message = "Capture uma criatura antes de equipar o amuleto."
		return
	var companion: Dictionary = creature_catalog[companion_index]
	if bool(companion.get("bond_charm_equipped", false)):
		companion["bond_charm_equipped"] = false
		inventory["bond_charm"] = int(inventory.get("bond_charm", 0)) + 1
		status_message = "%s guardou o amuleto de vínculo." % str(companion.get("name", "Seu companheiro"))
	else:
		if int(inventory.get("bond_charm", 0)) <= 0:
			status_message = "Sem amuleto; pressione J para montar um."
			return
		companion["bond_charm_equipped"] = true
		inventory["bond_charm"] = int(inventory.get("bond_charm", 0)) - 1
		status_message = "%s equipou o amuleto: +1 de dano." % str(companion.get("name", "Seu companheiro"))
	creature_catalog[companion_index] = companion


func _craft_bond_tonic() -> void:
	if creature_battle.get("active", false):
		status_message = "Prepare o tônico antes da batalha."
		return
	if int(inventory.get("bio_capsule", 0)) < 1 or int(inventory.get("wood", 0)) < 1:
		status_message = "Um tônico precisa de 1 bio-selo e 1 madeira."
		return
	inventory["bio_capsule"] = int(inventory.get("bio_capsule", 0)) - 1
	inventory["wood"] = int(inventory.get("wood", 0)) - 1
	inventory["bond_tonic"] = int(inventory.get("bond_tonic", 0)) + 1
	status_message = "Tônico de recuperação preparado. Pressione H durante uma batalha."


func _use_bond_tonic() -> void:
	if not creature_battle.get("active", false):
		status_message = "O tônico só pode ser usado durante uma batalha de criaturas."
		return
	var cooldown := float(creature_battle.get("tonic_cooldown", 0.0))
	if cooldown > 0.0:
		status_message = "Tônico recarregando: %.1f s." % cooldown
		return
	if int(inventory.get("bond_tonic", 0)) <= 0:
		status_message = "Sem tônico; pressione Y para preparar um antes da próxima batalha."
		return
	var companion_index := _companion_index(str(creature_battle.get("companion_id", "")))
	if companion_index < 0:
		status_message = "O companheiro desta batalha não está no catálogo."
		return
	var companion: Dictionary = creature_catalog[companion_index]
	var current_health := int(creature_battle.get("companion_hp", 0))
	var max_health := int(companion.get("max_health", 1))
	if current_health >= max_health:
		status_message = "O companheiro já está com a vida cheia."
		return
	var restored_health := mini(max_health, current_health + CREATURE_TONIC_HEAL)
	creature_battle["companion_hp"] = restored_health
	creature_battle["tonic_cooldown"] = CREATURE_TONIC_COOLDOWN
	inventory["bond_tonic"] = int(inventory.get("bond_tonic", 0)) - 1
	status_message = "Tônico usado: %d/%d HP. A batalha continua." % [restored_health, max_health]


func _creature_level(creature: Dictionary) -> int:
	return clampi(1 + floori(float(int(creature.get("bond_xp", 0))) / float(CREATURE_BOND_SKILL_THRESHOLD)), 1, 3)


func _creature_affinity(template: String) -> String:
	return str(_creature_template_stats(template, 1).get("affinity", "flora"))


func _has_creature_affinity_advantage(attacker: Dictionary, defender: Dictionary) -> bool:
	var attacker_affinity := _creature_affinity(str(attacker.get("template", "grazer")))
	var defender_affinity := _creature_affinity(str(defender.get("template", "grazer")))
	return (attacker_affinity == "flora" and defender_affinity == "mineral") or (attacker_affinity == "mineral" and defender_affinity == "vento") or (attacker_affinity == "vento" and defender_affinity == "flora")


func _creature_attack_damage(attacker: Dictionary, defender: Dictionary, base_damage: int, use_charm: bool = false) -> int:
	var damage := maxi(1, base_damage)
	if use_charm and bool(attacker.get("bond_charm_equipped", false)):
		damage += 1
	if _has_creature_affinity_advantage(attacker, defender):
		damage += 1
	return damage


func _capture_nearest_creature() -> void:
	if current_layer != "surface":
		status_message = "A fauna só aparece na superfície neste update."
		return
	if creature_battle.get("active", false):
		status_message = "Espere a batalha terminar antes de capturar."
		return
	if int(inventory.get("bio_capsule", 0)) <= 0:
		status_message = "Sem bio-selo: pressione T para montar um com madeira e pedra."
		return
	var creature_id := _closest_wild_creature(player.global_position, TILE_SIZE * 2.1, "", "")
	if creature_id.is_empty():
		status_message = "Chegue perto de uma criatura antes de usar o bio-selo."
		return
	var wild: Dictionary = wild_creatures[creature_id]
	var health := int(wild.get("health", 0))
	var capture_threshold := ceili(float(int(wild.get("max_health", 1))) * 0.5)
	var calm := ["feeding", "resting"].has(str(wild.get("state", "")))
	if health > capture_threshold and not calm:
		status_message = "%s ainda está alerta. Espere enquanto se alimenta ou enfraqueça-a." % str(wild.get("name", "A criatura"))
		return
	inventory["bio_capsule"] = int(inventory.get("bio_capsule", 0)) - 1
	wild["health"] = maxi(ceili(float(int(wild.get("max_health", 1))) * 0.5), health)
	wild["bond_xp"] = 0
	wild["ability_unlocked"] = false
	wild["state"] = "resting"
	wild["rest_timer"] = 0.0
	wild["recovery_timer"] = 0.0
	creature_catalog.append(wild.duplicate(true))
	wild_creatures.erase(creature_id)
	if selected_companion_id.is_empty():
		selected_companion_id = creature_id
	status_message = "%s registrada no catálogo. Pressione B perto de um predador para batalhar." % str(wild.get("name", "Criatura"))
	queue_redraw()


func _cycle_companion() -> void:
	if creature_catalog.is_empty():
		status_message = "Seu catálogo ainda está vazio; capture uma criatura primeiro."
		return
	var current_index := _companion_index(selected_companion_id)
	var next_index := posmod(current_index + 1, creature_catalog.size())
	selected_companion_id = str(creature_catalog[next_index].get("id", ""))
	status_message = "Companheiro selecionado: %s." % str(creature_catalog[next_index].get("name", "criatura"))
	queue_redraw()


func _companion_index(creature_id: String) -> int:
	if creature_id.is_empty():
		return -1
	for index in range(creature_catalog.size()):
		if str(creature_catalog[index].get("id", "")) == creature_id:
			return index
	return -1


func _start_creature_battle() -> void:
	if current_layer != "surface":
		status_message = "As batalhas de criaturas acontecem na superfície neste update."
		return
	if creature_battle.get("active", false):
		status_message = "A batalha automática já está acontecendo."
		return
	var companion_index := _companion_index(selected_companion_id)
	if companion_index < 0:
		status_message = "Capture uma criatura antes de iniciar uma batalha."
		return
	var companion: Dictionary = creature_catalog[companion_index]
	if int(companion.get("health", 0)) <= 0:
		status_message = "%s precisa descansar antes de lutar." % str(companion.get("name", "Seu companheiro"))
		return
	var wild_id := _closest_wild_creature(player.global_position, CREATURE_BATTLE_RADIUS, "stalker", "")
	if wild_id.is_empty():
		status_message = "Nenhum predador por perto. Siga os rastros e tente novamente."
		return
	var wild: Dictionary = wild_creatures[wild_id]
	if int(wild.get("health", 0)) <= 0:
		status_message = "O predador está se recuperando; escolha outro encontro."
		return
	var companion_start := _find_open_creature_position(player.global_position - Vector2(TILE_SIZE, 0.0))
	var wild_start := _find_open_creature_position(player.global_position + Vector2(TILE_SIZE, 0.0))
	creature_battle = {
		"active": true,
		"companion_id": selected_companion_id,
		"wild_id": wild_id,
		"companion_position": companion_start,
		"wild_position": wild_start,
		"companion_hp": int(companion.get("health", companion.get("max_health", 1))),
		"wild_hp": int(wild.get("health", 1)),
		"companion_attack_timer": 0.35,
		"wild_attack_timer": 0.75,
		"companion_ability_timer": 2.0,
		"wild_ability_timer": 2.5,
		"tonic_cooldown": 0.0,
		"elapsed": 0.0,
	}
	wild["state"] = "battle"
	wild_creatures[wild_id] = wild
	status_message = "%s enfrenta %s. Eles atacarão por conta própria." % [str(companion.get("name", "Seu companheiro")), str(wild.get("name", "o predador"))]
	queue_redraw()


func _advance_creature_battle(delta: float) -> void:
	if not creature_battle.get("active", false):
		return
	var companion_index := _companion_index(str(creature_battle.get("companion_id", "")))
	var wild_id := str(creature_battle.get("wild_id", ""))
	if companion_index < 0 or not wild_creatures.has(wild_id):
		creature_battle.clear()
		return
	var companion: Dictionary = creature_catalog[companion_index]
	var wild: Dictionary = wild_creatures[wild_id]
	var companion_position: Vector2 = creature_battle.get("companion_position", player.global_position)
	var wild_position: Vector2 = creature_battle.get("wild_position", wild.get("position", player.global_position))
	creature_battle["elapsed"] = float(creature_battle.get("elapsed", 0.0)) + delta
	creature_battle["companion_attack_timer"] = maxf(0.0, float(creature_battle.get("companion_attack_timer", 0.0)) - delta)
	creature_battle["wild_attack_timer"] = maxf(0.0, float(creature_battle.get("wild_attack_timer", 0.0)) - delta)
	creature_battle["companion_ability_timer"] = maxf(0.0, float(creature_battle.get("companion_ability_timer", 0.0)) - delta)
	creature_battle["wild_ability_timer"] = maxf(0.0, float(creature_battle.get("wild_ability_timer", 0.0)) - delta)
	creature_battle["tonic_cooldown"] = maxf(0.0, float(creature_battle.get("tonic_cooldown", 0.0)) - delta)
	var distance := companion_position.distance_to(wild_position)
	if distance > 24.0:
		companion_position = _move_creature_position(companion_position, wild_position, float(companion.get("speed", 45.0)), delta)
		wild_position = _move_creature_position(wild_position, companion_position, float(wild.get("speed", 45.0)), delta)
		distance = companion_position.distance_to(wild_position)
	var ally_hp := int(creature_battle.get("companion_hp", companion.get("health", 1)))
	var enemy_hp := int(creature_battle.get("wild_hp", wild.get("health", 1)))
	if distance <= 27.0 and float(creature_battle["companion_attack_timer"]) <= 0.0:
		var ally_damage := 1
		if bool(companion.get("ability_unlocked", false)) and float(creature_battle["companion_ability_timer"]) <= 0.0:
			ally_damage = 2
			creature_battle["companion_ability_timer"] = 3.2
			status_message = "%s usa %s!" % [str(companion.get("name", "Seu companheiro")), str(companion.get("ability_name", "sua habilidade"))]
		ally_damage = _creature_attack_damage(companion, wild, ally_damage, true)
		enemy_hp = maxi(0, enemy_hp - ally_damage)
		creature_battle["companion_attack_timer"] = 0.82
	if enemy_hp > 0 and distance <= 27.0 and float(creature_battle["wild_attack_timer"]) <= 0.0:
		var enemy_damage := int(wild.get("damage", 1))
		if float(creature_battle["wild_ability_timer"]) <= 0.0:
			enemy_damage += 1
			creature_battle["wild_ability_timer"] = 3.5
		enemy_damage = _creature_attack_damage(wild, companion, enemy_damage)
		ally_hp = maxi(0, ally_hp - enemy_damage)
		creature_battle["wild_attack_timer"] = 0.96
	creature_battle["companion_position"] = companion_position
	creature_battle["wild_position"] = wild_position
	creature_battle["companion_hp"] = ally_hp
	creature_battle["wild_hp"] = enemy_hp
	if enemy_hp <= 0:
		companion["health"] = maxi(1, ally_hp)
		companion["bond_xp"] = int(companion.get("bond_xp", 0)) + 1
		var skill_unlocked_now := not bool(companion.get("ability_unlocked", false)) and int(companion["bond_xp"]) >= CREATURE_BOND_SKILL_THRESHOLD
		if skill_unlocked_now:
			companion["ability_unlocked"] = true
		var evolved_now := int(companion.get("evolution_stage", 0)) < 1 and int(companion["bond_xp"]) >= CREATURE_EVOLUTION_THRESHOLD
		if evolved_now:
			companion["evolution_stage"] = 1
			companion["max_health"] = int(companion.get("max_health", 1)) + CREATURE_EVOLUTION_HEALTH_BONUS
			companion["health"] = mini(int(companion["max_health"]), int(companion["health"]) + CREATURE_EVOLUTION_HEALTH_BONUS)
		wild["health"] = 0
		wild["state"] = "exhausted"
		wild["position"] = wild_position
		wild["recovery_timer"] = 30.0
		creature_catalog[companion_index] = companion
		wild_creatures[wild_id] = wild
		creature_battle.clear()
		if evolved_now:
			status_message = "%s evoluiu ao alcançar o nível 3: +%d vida máxima." % [str(companion.get("name", "Seu companheiro")), CREATURE_EVOLUTION_HEALTH_BONUS]
		elif skill_unlocked_now:
			status_message = "%s venceu: vínculo nível 2 desbloqueou %s." % [str(companion.get("name", "Seu companheiro")), str(companion.get("ability_name", "uma habilidade"))]
		else:
			status_message = "%s venceu e ganhou 1 ponto de vínculo (%d/%d)." % [str(companion.get("name", "Seu companheiro")), int(companion["bond_xp"]), CREATURE_BOND_SKILL_THRESHOLD]
	elif ally_hp <= 0:
		companion["health"] = 1
		wild["health"] = enemy_hp
		wild["position"] = wild_position
		wild["state"] = "resting"
		wild["think_timer"] = 6.0
		creature_catalog[companion_index] = companion
		wild_creatures[wild_id] = wild
		creature_battle.clear()
		status_message = "%s recuou ferido. Ele ficará no catálogo e se recuperará." % str(companion.get("name", "Seu companheiro"))
	queue_redraw()


func _use_weapon_skill() -> void:
	if weapon_skill_cooldown > 0.0:
		status_message = "Habilidade da lâmina recarregando: %.1f s." % weapon_skill_cooldown
		return
	weapon_skill_cooldown = 2.8 if weapon_skill_level == 1 else 2.3
	var reach := 76.0 if weapon_skill_level == 1 else 104.0
	if not _can_hit_boss(reach):
		status_message = "A habilidade errou; o guardião está fora do arco."
		return
	var damage := 2 if weapon_skill_level == 1 else 3
	_damage_boss(damage)
	if not boss_defeated:
		status_message = "Arco de lâmina acertou (%d/%d)." % [boss_hp, BOSS_MAX_HP]


func _can_hit_boss(reach: float) -> bool:
	if boss_defeated:
		return false
	var to_boss := boss_position - player.global_position
	var distance := to_boss.length()
	if distance > reach:
		return false
	var direction := to_boss / distance if distance > 0.0 else Vector2.ZERO
	var step_count := maxi(1, ceili(distance / (TILE_SIZE * 0.25)))
	for step_index in range(1, step_count):
		var sample_position := player.global_position + direction * (distance * float(step_index) / float(step_count))
		if _is_cave_wall(_world_to_cell(sample_position)):
			return false
	return player.look_direction.normalized().dot(to_boss.normalized()) >= 0.45


func _damage_boss(amount: int) -> void:
	if boss_defeated:
		return
	boss_hp = maxi(0, boss_hp - amount)
	if boss_hp == 0:
		boss_defeated = true
		boss_state = "defeated"
		boss_state_timer = 0.0
		weapon_skill_level = 2
		weapon_skill_cooldown = 0.0
		status_message = "Guardião vencido: o Núcleo de Veio melhorou sua habilidade e abriu a saída."
	queue_redraw()


func _damage_player(amount: int) -> void:
	if player.is_dodging() or player_hurt_timer > 0.0:
		return
	successful_player_dodges = 0
	player_hp = maxi(0, player_hp - amount)
	player_hurt_timer = 0.7
	if player_hp <= 0:
		player_hp = PLAYER_MAX_HP
		player.position = _cell_center(cave_entrance)
		player_hurt_timer = 0.0
		status_message = "Você caiu; voltou à entrada. A fábrica, inventário e dano no guardião foram preservados."
	else:
		status_message = "Você recebeu dano; vida: %d/%d." % [player_hp, PLAYER_MAX_HP]


func _craft_copper_wire() -> void:
	if int(inventory.get("copper_plate", 0)) < 1:
		status_message = "Falta uma placa condutora para fabricar fio de cobre."
		return
	inventory["copper_plate"] = int(inventory["copper_plate"]) - 1
	inventory["copper_wire"] = int(inventory.get("copper_wire", 0)) + 2
	status_message = "Uma placa virou dois fios de cobre."


func _craft_circuit() -> void:
	if _circuit_wire_count(inventory) < 2 or int(inventory.get("iron_plate", 0)) < 1:
		status_message = "Circuito precisa de dois fios condutores e uma placa de ferro."
		return
	var copper_wires_used := mini(2, int(inventory.get("copper_wire", 0)))
	var nickel_wires_used := 2 - copper_wires_used
	inventory["copper_wire"] = int(inventory.get("copper_wire", 0)) - copper_wires_used
	inventory["nickel_wire"] = int(inventory.get("nickel_wire", 0)) - nickel_wires_used
	inventory["iron_plate"] = int(inventory["iron_plate"]) - 1
	inventory["circuit"] = int(inventory.get("circuit", 0)) + 1
	status_message = "Circuito montado. Use 4 para instalar uma mineradora avançada."


func _rail_train_uses_cell(cell: Vector2i) -> bool:
	if not bool(rail_train.get("exists", false)):
		return false
	if cell == rail_train.get("station_a", Vector2i(-1, -1)) or cell == rail_train.get("station_b", Vector2i(-1, -1)):
		return true
	return (rail_train.get("route", []) as Array).has(cell)


func _remove_building(cell: Vector2i) -> void:
	if bool(vehicle_state.get("exists", false)) and _world_to_cell(Vector2(vehicle_state.get("position", Vector2.ZERO))) == cell:
		_remove_rover(cell)
		return
	if city_buildings.has(cell):
		_remove_city_building(cell)
		return
	if current_layer != "surface":
		return
	if not buildings.has(cell):
		if not lava_foundations.has(cell):
			return
		if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
			status_message = "Chegue mais perto para desmontar."
			return
		var foundation_cost: Dictionary = BUILDING_COSTS["lava_foundation"]
		for item in foundation_cost:
			var foundation_refund := int(floor(float(foundation_cost[item]) * 0.5))
			inventory[item] = int(inventory.get(item, 0)) + foundation_refund
		lava_foundations.erase(cell)
		status_message = "Fundação refratária desmontada."
		queue_redraw()
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para desmontar."
		return
	var building: Dictionary = buildings[cell]
	var kind := str(building.get("kind", ""))
	if (kind == "rail_track" or kind == "storage_depot") and _rail_train_uses_cell(cell):
		status_message = "Mantenha os trilhos e os dois depósitos da rota enquanto o trem estiver instalado."
		return
	var cost: Dictionary = BUILDING_COSTS.get(kind, {})
	for item in cost:
		var refund := int(floor(float(cost[item]) * 0.5))
		inventory[item] = int(inventory.get(item, 0)) + refund
	var cargo := str(building.get("cargo", ""))
	if not cargo.is_empty():
		inventory[cargo] = int(inventory.get(cargo, 0)) + 1
	if kind == "belt_crossing":
		for crossing_cargo_key in ["cross_horizontal_cargo", "cross_vertical_cargo"]:
			var crossing_cargo := str(building.get(crossing_cargo_key, ""))
			if STORAGE_ITEM_KINDS.has(crossing_cargo):
				inventory[crossing_cargo] = int(inventory.get(crossing_cargo, 0)) + 1
	if kind == "wire_mill":
		var pending_wires := clampi(int(building.get("wire_output", 0)), 0, 2)
		var pending_wire_kind := str(building.get("wire_output_kind", ""))
		if pending_wires > 0 and not ["copper_wire", "nickel_wire"].has(pending_wire_kind):
			pending_wire_kind = "copper_wire"
		if pending_wires > 0:
			inventory[pending_wire_kind] = int(inventory.get(pending_wire_kind, 0)) + pending_wires
	elif kind == "circuit_assembler":
		var input_buffer := _normalize_circuit_input_buffer(building.get("input_buffer", {}))
		for item in input_buffer:
			inventory[item] = int(inventory.get(item, 0)) + int(input_buffer[item])
		inventory["circuit"] = int(inventory.get("circuit", 0)) + clampi(int(building.get("circuit_output", 0)), 0, 1)
	elif kind == "storage_depot":
		var stored_items := _normalize_storage_buffer(building.get("stored_items", {}))
		for item in stored_items:
			inventory[item] = int(inventory.get(item, 0)) + int(stored_items[item])
	var ore_buffer: Variant = building.get("ore_buffer", {})
	if ore_buffer is Dictionary:
		for ore_kind in ore_buffer:
			inventory[ore_kind] = int(inventory.get(ore_kind, 0)) + int(ore_buffer[ore_kind])
	elif int(ore_buffer) > 0:
		inventory["copper_ore"] = int(inventory.get("copper_ore", 0)) + int(ore_buffer)
	var fluid_cargo := str(building.get("fluid_cargo", ""))
	if fluid_cargo == "crude_oil":
		inventory["crude_oil"] = int(inventory.get("crude_oil", 0)) + 1
	if kind == "oil_tank":
		inventory["crude_oil"] = int(inventory.get("crude_oil", 0)) + clampi(int(building.get("crude_oil", 0)), 0, OIL_TANK_CAPACITY)
	if kind == "farm_plot":
		match str(building.get("crop_state", "empty")):
			"growing":
				inventory["crop_seed"] = int(inventory.get("crop_seed", 0)) + 1
			"ripe":
				inventory["crop_seed"] = int(inventory.get("crop_seed", 0)) + 1
				inventory["field_food"] = int(inventory.get("field_food", 0)) + 2
	if kind == "smelter" or kind == "farm_plot":
		_clear_villager_work_contracts(cell)
	buildings.erase(cell)
	goal_complete = _has_advanced_drill()
	status_message = "%s desmontada; metade dos materiais foi recuperada." % _building_name(kind)
	queue_redraw()


func _remove_city_building(cell: Vector2i) -> void:
	if current_layer != "surface" or player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0:
		status_message = "Chegue mais perto para desmontar."
		return
	var kind := str(city_buildings[cell].get("kind", ""))
	var cost: Dictionary = CITY_BUILDING_COSTS.get(kind, {})
	for item in cost:
		inventory[item] = int(inventory.get(item, 0)) + int(floor(float(cost[item]) * 0.5))
	city_buildings.erase(cell)
	status_message = "%s desmontada; metade dos materiais voltou ao inventário." % _building_name(kind)
	queue_redraw()


func _has_advanced_drill() -> bool:
	for building in buildings.values():
		if str(building.get("kind", "")) == "advanced_drill":
			return true
	return false


func _power_cell_before(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or (a.y == b.y and a.x < b.x)


func _is_power_consumer(kind: String) -> bool:
	return kind == "pumpjack" or kind == "refinery" or kind == "electric_drill" or kind == "heater"


func _building_needs_heat(kind: String) -> bool:
	return not ["power_generator", "power_pole", "heater"].has(kind)


func _advance_power_grid(delta: float) -> Dictionary:
	var conductor_cells: Array = []
	var generator_cells: Array = []
	var consumer_cells: Array = []
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var kind := str(buildings[cell].get("kind", ""))
		if kind == "power_generator" or kind == "power_pole":
			conductor_cells.append(cell)
			if kind == "power_generator":
				generator_cells.append(cell)
		elif _is_power_consumer(kind):
			consumer_cells.append(cell)
	conductor_cells.sort_custom(Callable(self, "_power_cell_before"))
	generator_cells.sort_custom(Callable(self, "_power_cell_before"))
	consumer_cells.sort_custom(Callable(self, "_power_cell_before"))

	var unvisited: Dictionary = {}
	for cell in conductor_cells:
		unvisited[cell] = true
	var networks: Array[Dictionary] = []
	var conductor_network_ids: Dictionary = {}
	for first_cell_variant in conductor_cells:
		var first_cell: Vector2i = first_cell_variant
		if not unvisited.has(first_cell):
			continue
		unvisited.erase(first_cell)
		var pending: Array[Vector2i] = [first_cell]
		var nodes: Array[Vector2i] = []
		var network_generators: Array[Vector2i] = []
		while not pending.is_empty():
			var current: Vector2i = pending.pop_back()
			nodes.append(current)
			if str(buildings[current].get("kind", "")) == "power_generator":
				network_generators.append(current)
			for offset_y in range(-POWER_POLE_RANGE, POWER_POLE_RANGE + 1):
				for offset_x in range(-POWER_POLE_RANGE, POWER_POLE_RANGE + 1):
					if absi(offset_x) + absi(offset_y) > POWER_POLE_RANGE:
						continue
					var neighbor := current + Vector2i(offset_x, offset_y)
					if unvisited.has(neighbor):
						unvisited.erase(neighbor)
						pending.append(neighbor)
		nodes.sort_custom(Callable(self, "_power_cell_before"))
		network_generators.sort_custom(Callable(self, "_power_cell_before"))
		var network_index := networks.size()
		for conductor_cell in nodes:
			conductor_network_ids[conductor_cell] = network_index
		networks.append({"nodes": nodes, "generators": network_generators, "consumers": []})

	power_consumer_states.clear()
	var connected_demand := 0
	for consumer_cell in consumer_cells:
		power_consumer_states[consumer_cell] = "disconnected"
		var best_network := -1
		var best_distance := POWER_CONSUMER_RANGE + 1
		for offset_y in range(-POWER_CONSUMER_RANGE, POWER_CONSUMER_RANGE + 1):
			for offset_x in range(-POWER_CONSUMER_RANGE, POWER_CONSUMER_RANGE + 1):
				var distance := absi(offset_x) + absi(offset_y)
				if distance > POWER_CONSUMER_RANGE:
					continue
				var conductor_cell: Vector2i = consumer_cell + Vector2i(offset_x, offset_y)
				if not conductor_network_ids.has(conductor_cell):
					continue
				var network_index := int(conductor_network_ids[conductor_cell])
				if distance < best_distance or (distance == best_distance and (best_network < 0 or network_index < best_network)):
					best_network = network_index
					best_distance = distance
		if best_network >= 0:
			var selected_network: Dictionary = networks[best_network]
			var consumers: Array = selected_network["consumers"]
			consumers.append(consumer_cell)
			selected_network["consumers"] = consumers
			networks[best_network] = selected_network
			power_consumer_states[consumer_cell] = "unpowered"
			connected_demand += 1

	var powered_consumers: Dictionary = {}
	var active_generators: Dictionary = {}
	var active_capacity := 0
	for network in networks:
		var network_consumers: Array = network["consumers"]
		network_consumers.sort_custom(Callable(self, "_power_cell_before"))
		var consumer_index := 0
		for generator_cell in network["generators"]:
			var generator: Dictionary = buildings[generator_cell]
			if int(generator.get("power_charge", 0)) <= 0:
				continue
			active_capacity += POWER_GENERATOR_CAPACITY
			var available_slots := POWER_GENERATOR_CAPACITY
			var supplied_consumer := false
			while available_slots > 0 and consumer_index < network_consumers.size():
				var consumer_cell: Vector2i = network_consumers[consumer_index]
				power_consumer_states[consumer_cell] = "powered"
				powered_consumers[consumer_cell] = true
				consumer_index += 1
				available_slots -= 1
				supplied_consumer = true
			if supplied_consumer:
				active_generators[generator_cell] = true

	for generator_cell in generator_cells:
		var generator: Dictionary = buildings[generator_cell]
		var charge := clampi(int(generator.get("power_charge", 0)), 0, POWER_GENERATOR_CHARGE_CAPACITY)
		var timer := clampf(float(generator.get("power_timer", 0.0)), 0.0, POWER_GENERATOR_SECONDS_PER_CHARGE - 0.001)
		if active_generators.has(generator_cell) and charge > 0:
			timer += maxf(0.0, delta)
			var charges_to_burn := mini(charge, floori(timer / POWER_GENERATOR_SECONDS_PER_CHARGE))
			charge -= charges_to_burn
			timer -= float(charges_to_burn) * POWER_GENERATOR_SECONDS_PER_CHARGE
			if charge <= 0:
				timer = 0.0
		generator["power_charge"] = charge
		generator["power_timer"] = timer
		buildings[generator_cell] = generator

	var powered_count := powered_consumers.size()
	power_grid_status = {
		"capacity": active_capacity,
		"demand": connected_demand,
		"powered": powered_count,
		"unpowered": maxi(0, connected_demand - powered_count),
		"unconnected": consumer_cells.size() - connected_demand,
	}
	return powered_consumers


func _power_grid_hud_text() -> String:
	return "\nEnergia %d/%d consumidores · capacidade %d · %d sem energia · %d fora da rede" % [int(power_grid_status.get("powered", 0)), int(power_grid_status.get("demand", 0)), int(power_grid_status.get("capacity", 0)), int(power_grid_status.get("unpowered", 0)), int(power_grid_status.get("unconnected", 0))]


func _fuel_logistics_hud_text() -> String:
	var refined_fuel_on_belts := 0
	var blocked_refineries := 0
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		var kind := str(building.get("kind", ""))
		if _is_belt_kind(kind) and str(building.get("cargo", "")) == "refined_fuel":
			refined_fuel_on_belts += 1
		elif kind == "refinery" and float(building.get("timer", 0.0)) >= REFINERY_SECONDS:
			var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
			if buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", ""))) and not str(buildings[output_cell].get("cargo", "")).is_empty():
				blocked_refineries += 1
	if refined_fuel_on_belts == 0 and blocked_refineries == 0:
		return ""
	return "\nCombustível na esteira %d · refinarias aguardando saída %d" % [refined_fuel_on_belts, blocked_refineries]


func _advance_factory(delta: float) -> void:
	var powered_consumers := _advance_power_grid(delta)
	var cells: Array = buildings.keys()
	cells.sort_custom(Callable(self, "_power_cell_before"))
	for cell_variant in cells:
		var cell: Vector2i = cell_variant
		if not buildings.has(cell):
			continue
		var building: Dictionary = buildings[cell]
		var kind := str(building.get("kind", ""))
		if _building_needs_heat(kind) and _is_cold_unheated(cell):
			continue
		if kind == "drill" or kind == "advanced_drill":
			building["timer"] = float(building.get("timer", 0.0)) + delta
			var drill_rate := 1.7 if kind == "drill" else 0.85
			if float(building["timer"]) >= drill_rate:
				var direction := DIRECTIONS[int(building.get("direction", 0))]
				var belt_cell := cell + direction
				var deposit: Dictionary = resources.get(cell, {})
				var ore_kind := str(deposit.get("kind", ""))
				if buildings.has(belt_cell) and _is_belt_kind(str(buildings[belt_cell].get("kind", ""))) and str(buildings[belt_cell].get("cargo", "")).is_empty() and ORE_KINDS.has(ore_kind) and int(deposit.get("remaining", 0)) > 0:
					deposit["remaining"] = int(deposit["remaining"]) - 1
					resources[cell] = deposit
					_mark_element_discovered(ore_kind)
					var belt: Dictionary = buildings[belt_cell]
					belt["cargo"] = ore_kind
					belt["timer"] = 0.0
					building["timer"] = 0.0
			buildings[cell] = building
		elif kind == "electric_drill":
			if not bool(powered_consumers.get(cell, false)):
				continue
			var deposit: Dictionary = resources.get(cell, {})
			var ore_kind := str(deposit.get("kind", ""))
			if not ORE_KINDS.has(ore_kind) or int(deposit.get("remaining", 0)) <= 0:
				building["timer"] = 0.0
			else:
				building["timer"] = minf(float(building.get("timer", 0.0)) + delta, ELECTRIC_DRILL_SECONDS)
				var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
				var output_ready := buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", ""))) and str(buildings[output_cell].get("cargo", "")).is_empty()
				if output_ready and float(building["timer"]) >= ELECTRIC_DRILL_SECONDS:
					deposit["remaining"] = int(deposit["remaining"]) - 1
					resources[cell] = deposit
					_mark_element_discovered(ore_kind)
					var output_belt: Dictionary = buildings[output_cell]
					output_belt["cargo"] = ore_kind
					output_belt["timer"] = 0.0
					buildings[output_cell] = output_belt
					building["timer"] = 0.0
			buildings[cell] = building
		elif kind == "pumpjack":
			if not bool(powered_consumers.get(cell, false)):
				continue
			var deposit: Dictionary = resources.get(cell, {})
			var output_cell := cell + DIRECTIONS[int(building.get("direction", 0))]
			var output_ready := buildings.has(output_cell) and str(buildings[output_cell].get("kind", "")) == "fluid_pipe" and str(buildings[output_cell].get("fluid_cargo", "")).is_empty()
			if str(deposit.get("kind", "")) == "crude_oil" and int(deposit.get("remaining", 0)) > 0:
				building["timer"] = minf(float(building.get("timer", 0.0)) + delta, PUMPJACK_SECONDS)
				if output_ready and float(building["timer"]) >= PUMPJACK_SECONDS:
					deposit["remaining"] = int(deposit["remaining"]) - 1
					resources[cell] = deposit
					var output_pipe: Dictionary = buildings[output_cell]
					output_pipe["fluid_cargo"] = "crude_oil"
					output_pipe["fluid_timer"] = 0.0
					buildings[output_cell] = output_pipe
					building["timer"] = 0.0
			else:
				building["timer"] = 0.0
			buildings[cell] = building
		elif kind == "fluid_pipe":
			var fluid_cargo := str(building.get("fluid_cargo", ""))
			if fluid_cargo.is_empty():
				building["fluid_timer"] = 0.0
			else:
				building["fluid_timer"] = minf(float(building.get("fluid_timer", 0.0)) + delta, FLUID_PIPE_SECONDS)
				if float(building["fluid_timer"]) >= FLUID_PIPE_SECONDS:
					var destination_cell := cell + DIRECTIONS[int(building.get("direction", 0))]
					if buildings.has(destination_cell):
						var destination: Dictionary = buildings[destination_cell]
						var accepted := false
						if str(destination.get("kind", "")) == "fluid_pipe" and str(destination.get("fluid_cargo", "")).is_empty():
							destination["fluid_cargo"] = fluid_cargo
							destination["fluid_timer"] = 0.0
							accepted = true
						elif str(destination.get("kind", "")) == "oil_tank" and int(destination.get("crude_oil", 0)) < OIL_TANK_CAPACITY:
							destination["crude_oil"] = int(destination.get("crude_oil", 0)) + 1
							accepted = true
						if accepted:
							buildings[destination_cell] = destination
							building["fluid_cargo"] = ""
							building["fluid_timer"] = 0.0
			buildings[cell] = building
		elif kind == "refinery":
			if not bool(powered_consumers.get(cell, false)):
				continue
			var input_tank_cell := Vector2i(-1, -1)
			for direction in DIRECTIONS:
				var tank_cell := cell + direction
				if buildings.has(tank_cell) and str(buildings[tank_cell].get("kind", "")) == "oil_tank" and int(buildings[tank_cell].get("crude_oil", 0)) >= 2:
					input_tank_cell = tank_cell
					break
			var can_refine_from_tank := input_tank_cell.x >= 0
			var can_refine_from_inventory := int(inventory.get("crude_oil", 0)) >= 2
			if can_refine_from_tank or can_refine_from_inventory:
				building["timer"] = minf(float(building.get("timer", 0.0)) + delta, REFINERY_SECONDS)
				if float(building["timer"]) >= REFINERY_SECONDS:
					var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
					var has_output_belt := buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", "")))
					var output_belt: Dictionary = buildings[output_cell] if has_output_belt else {}
					var output_ready := not has_output_belt or str(output_belt.get("cargo", "")).is_empty()
					if output_ready:
						building["timer"] = 0.0
						if can_refine_from_tank and buildings.has(input_tank_cell):
							var input_tank: Dictionary = buildings[input_tank_cell]
							input_tank["crude_oil"] = int(input_tank.get("crude_oil", 0)) - 2
							buildings[input_tank_cell] = input_tank
						else:
							inventory["crude_oil"] = int(inventory.get("crude_oil", 0)) - 2
						if has_output_belt:
							output_belt["cargo"] = "refined_fuel"
							output_belt["timer"] = 0.0
							buildings[output_cell] = output_belt
						else:
							inventory["refined_fuel"] = int(inventory.get("refined_fuel", 0)) + 1
			else:
				building["timer"] = 0.0
			buildings[cell] = building
		elif _is_belt_kind(kind):
			var cargo := str(building.get("cargo", ""))
			if cargo.is_empty():
				continue
			building["timer"] = float(building.get("timer", 0.0)) + delta
			var belt_interval := FAST_BELT_SECONDS if kind == "fast_belt" else BELT_SECONDS
			if float(building["timer"]) >= belt_interval:
				var destination_cell := cell + DIRECTIONS[int(building.get("direction", 0))]
				if buildings.has(destination_cell):
					var destination: Dictionary = buildings[destination_cell]
					if _is_belt_kind(str(destination.get("kind", ""))) and str(destination.get("cargo", "")).is_empty():
						destination["cargo"] = cargo
						destination["timer"] = 0.0
						buildings[destination_cell] = destination
						building["cargo"] = ""
						building["timer"] = 0.0
					elif str(destination.get("kind", "")) == "smelter" and ORE_KINDS.has(cargo):
						var ore_buffer: Dictionary = destination.get("ore_buffer", {})
						if _ore_buffer_count(ore_buffer) < 6:
							ore_buffer[cargo] = int(ore_buffer.get(cargo, 0)) + 1
							destination["ore_buffer"] = ore_buffer
							buildings[destination_cell] = destination
							building["cargo"] = ""
							building["timer"] = 0.0
					elif str(destination.get("kind", "")) == "wire_mill" and ["copper_plate", NICKEL_INGOT_ID].has(cargo) and str(destination.get("cargo", "")).is_empty() and int(destination.get("wire_output", 0)) <= 0:
						destination["cargo"] = cargo
						destination["timer"] = 0.0
						buildings[destination_cell] = destination
						building["cargo"] = ""
						building["timer"] = 0.0
					elif str(destination.get("kind", "")) == "circuit_assembler":
						var input_buffer := _normalize_circuit_input_buffer(destination.get("input_buffer", {}))
						var circuit_output := clampi(int(destination.get("circuit_output", 0)), 0, 1)
						var accepted := false
						if circuit_output <= 0 and ["copper_wire", "nickel_wire"].has(cargo) and _circuit_wire_count(input_buffer) < 2:
							input_buffer[cargo] = int(input_buffer.get(cargo, 0)) + 1
							accepted = true
						elif circuit_output <= 0 and cargo == "iron_plate" and int(input_buffer.get("iron_plate", 0)) < 1:
							input_buffer["iron_plate"] = int(input_buffer.get("iron_plate", 0)) + 1
							accepted = true
						if accepted:
							destination["input_buffer"] = input_buffer
							buildings[destination_cell] = destination
							building["cargo"] = ""
							building["timer"] = 0.0
					elif str(destination.get("kind", "")) == "belt_splitter":
						var splitter_direction := posmod(int(destination.get("direction", 0)), DIRECTIONS.size())
						var splitter_input_cell := destination_cell - DIRECTIONS[splitter_direction]
						if cell == splitter_input_cell and str(destination.get("cargo", "")).is_empty() and STORAGE_ITEM_KINDS.has(cargo):
							destination["cargo"] = cargo
							destination["splitter_next_output"] = clampi(int(destination.get("splitter_next_output", 0)), 0, 1)
							buildings[destination_cell] = destination
							building["cargo"] = ""
							building["timer"] = 0.0
					elif str(destination.get("kind", "")) == "storage_depot":
						var stored_items := _normalize_storage_buffer(destination.get("stored_items", {}))
						var storage_count := _storage_buffer_count(stored_items)
						if STORAGE_ITEM_KINDS.has(cargo) and storage_count < STORAGE_DEPOT_CAPACITY:
							stored_items[cargo] = int(stored_items.get(cargo, 0)) + 1
							destination["stored_items"] = stored_items
							buildings[destination_cell] = destination
							building["cargo"] = ""
							building["timer"] = 0.0
					elif str(destination.get("kind", "")) == "power_generator":
						var fuel_charge := 1 if cargo == "carbon_ore" else REFINED_FUEL_VALUE if cargo == "refined_fuel" else 0
						var generator_charge := clampi(int(destination.get("power_charge", 0)), 0, POWER_GENERATOR_CHARGE_CAPACITY)
						if fuel_charge > 0 and POWER_GENERATOR_CHARGE_CAPACITY - generator_charge >= fuel_charge:
							destination["power_charge"] = generator_charge + fuel_charge
							buildings[destination_cell] = destination
							building["cargo"] = ""
							building["timer"] = 0.0
				buildings[cell] = building
		elif kind == "belt_splitter":
			var splitter_cargo := str(building.get("cargo", ""))
			var next_output := clampi(int(building.get("splitter_next_output", 0)), 0, 1)
			var splitter_filter := str(building.get("splitter_filter_item", ""))
			if not STORAGE_ITEM_KINDS.has(splitter_filter):
				splitter_filter = ""
			if not splitter_cargo.is_empty():
				var output_directions := _splitter_output_directions(int(building.get("direction", 0)))
				var output_attempts := 2 if splitter_filter.is_empty() else 1
				for attempt in range(output_attempts):
					var side_index := (next_output + attempt) % 2
					if not splitter_filter.is_empty():
						side_index = 0 if splitter_cargo == splitter_filter else 1
					var output_direction: int = output_directions[side_index]
					var output_cell := cell + DIRECTIONS[output_direction]
					if not buildings.has(output_cell):
						continue
					var output_belt: Dictionary = buildings[output_cell]
					if not _is_belt_kind(str(output_belt.get("kind", ""))) or int(output_belt.get("direction", -1)) != output_direction or not str(output_belt.get("cargo", "")).is_empty():
						continue
					output_belt["cargo"] = splitter_cargo
					output_belt["timer"] = 0.0
					buildings[output_cell] = output_belt
					building["cargo"] = ""
					if splitter_filter.is_empty():
						next_output = 1 - next_output
					break
			building["splitter_next_output"] = next_output
			building["splitter_filter_item"] = splitter_filter
			buildings[cell] = building
		elif kind == "belt_merger":
			var merger_cargo := str(building.get("cargo", ""))
			var next_input := clampi(int(building.get("merger_next_input", 0)), 0, 1)
			var merger_input_priority := clampi(int(building.get("merger_input_priority", 0)), 0, 2)
			if not merger_cargo.is_empty():
				var output_direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
				var output_cell := cell + DIRECTIONS[output_direction]
				if buildings.has(output_cell):
					var output_belt: Dictionary = buildings[output_cell]
					if _is_belt_kind(str(output_belt.get("kind", ""))) and int(output_belt.get("direction", -1)) == output_direction and str(output_belt.get("cargo", "")).is_empty():
						output_belt["cargo"] = merger_cargo
						output_belt["timer"] = 0.0
						buildings[output_cell] = output_belt
						building["cargo"] = ""
			else:
				var input_directions := _merger_input_directions(int(building.get("direction", 0)))
				var input_order: Array = [next_input, 1 - next_input]
				if merger_input_priority > 0:
					var priority_side := merger_input_priority - 1
					input_order = [priority_side, 1 - priority_side]
				for attempt in range(2):
					var side_index := int(input_order[attempt])
					var input_direction: int = input_directions[side_index]
					var input_cell := cell + DIRECTIONS[input_direction]
					if not buildings.has(input_cell):
						continue
					var input_belt: Dictionary = buildings[input_cell]
					if not _is_belt_kind(str(input_belt.get("kind", ""))) or int(input_belt.get("direction", -1)) != posmod(input_direction + 2, DIRECTIONS.size()):
						continue
					var input_cargo := str(input_belt.get("cargo", ""))
					if input_cargo.is_empty() or not STORAGE_ITEM_KINDS.has(input_cargo):
						continue
					building["cargo"] = input_cargo
					input_belt["cargo"] = ""
					input_belt["timer"] = 0.0
					buildings[input_cell] = input_belt
					if merger_input_priority == 0:
						next_input = 1 - side_index
					break
			building["merger_next_input"] = next_input
			building["merger_input_priority"] = merger_input_priority
			buildings[cell] = building
		elif kind == "belt_crossing":
			var horizontal_inputs: Array = [DIRECTIONS.find(Vector2i(-1, 0)), DIRECTIONS.find(Vector2i(1, 0))]
			var vertical_inputs: Array = [DIRECTIONS.find(Vector2i(0, -1)), DIRECTIONS.find(Vector2i(0, 1))]
			_advance_belt_crossing_channel(cell, building, "cross_horizontal_cargo", "cross_horizontal_direction", "cross_horizontal_next_input", horizontal_inputs)
			_advance_belt_crossing_channel(cell, building, "cross_vertical_cargo", "cross_vertical_direction", "cross_vertical_next_input", vertical_inputs)
			buildings[cell] = building
		elif kind == "storage_depot":
			var depot_items := _normalize_storage_buffer(building.get("stored_items", {}))
			var depot_output_direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
			var depot_output_cell := cell + DIRECTIONS[depot_output_direction]
			if buildings.has(depot_output_cell):
				var depot_output_belt: Dictionary = buildings[depot_output_cell]
				if _is_belt_kind(str(depot_output_belt.get("kind", ""))) and int(depot_output_belt.get("direction", -1)) == depot_output_direction and str(depot_output_belt.get("cargo", "")).is_empty():
					var depot_output_choice := _storage_depot_output_choice(depot_items, int(building.get("storage_output_next_item", 0)), str(building.get("storage_output_filter", "")))
					var depot_output_item := str(depot_output_choice.get("item", ""))
					if not depot_output_item.is_empty():
						depot_items[depot_output_item] = int(depot_items.get(depot_output_item, 0)) - 1
						if int(depot_items[depot_output_item]) <= 0:
							depot_items.erase(depot_output_item)
						depot_output_belt["cargo"] = depot_output_item
						depot_output_belt["timer"] = 0.0
						buildings[depot_output_cell] = depot_output_belt
						building["stored_items"] = depot_items
						building["storage_output_next_item"] = int(depot_output_choice.get("next_index", 0))
			buildings[cell] = building
		elif kind == "smelter":
			var ore_buffer: Dictionary = building.get("ore_buffer", {})
			var recipe_mode := _normalize_smelter_recipe_mode(building.get("smelter_recipe_mode", "automatic"))
			var product_kind := _smelter_product(ore_buffer, recipe_mode)
			if not product_kind.is_empty():
				var worker_multiplier := BLACKSMITH_SMELTER_SPEED_MULTIPLIER if not _active_smelter_worker(cell).is_empty() else 1.0
				building["timer"] = minf(float(building.get("timer", 0.0)) + delta * worker_multiplier, 2.2)
				var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
				var has_output_belt := buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", "")))
				var output_belt: Dictionary = buildings[output_cell] if has_output_belt else {}
				var output_ready := not has_output_belt or str(output_belt.get("cargo", "")).is_empty()
				if float(building["timer"]) >= 2.2 and output_ready:
					building["timer"] = 0.0
					for required_ore in _smelter_input_ores(ore_buffer, product_kind):
						ore_buffer[required_ore] = int(ore_buffer[required_ore]) - 1
						if int(ore_buffer[required_ore]) <= 0:
							ore_buffer.erase(required_ore)
					if has_output_belt:
						output_belt["cargo"] = product_kind
						output_belt["timer"] = 0.0
						buildings[output_cell] = output_belt
					else:
						inventory[product_kind] = int(inventory.get(product_kind, 0)) + 1
			else:
				building["timer"] = 0.0
			building["ore_buffer"] = ore_buffer
			buildings[cell] = building
		elif kind == "wire_mill":
			var cargo := str(building.get("cargo", ""))
			var wire_output := clampi(int(building.get("wire_output", 0)), 0, 2)
			var wire_output_kind := str(building.get("wire_output_kind", ""))
			if wire_output > 0 and not ["copper_wire", "nickel_wire"].has(wire_output_kind):
				wire_output_kind = "copper_wire"
			var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
			var has_output_belt := buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", "")))
			var output_belt: Dictionary = buildings[output_cell] if has_output_belt else {}
			if wire_output > 0:
				building["timer"] = 0.0
				if has_output_belt:
					if str(output_belt.get("cargo", "")).is_empty():
						output_belt["cargo"] = wire_output_kind
						output_belt["timer"] = 0.0
						buildings[output_cell] = output_belt
						wire_output -= 1
				else:
					inventory[wire_output_kind] = int(inventory.get(wire_output_kind, 0)) + wire_output
					wire_output = 0
				if wire_output <= 0:
					wire_output_kind = ""
			elif ["copper_plate", NICKEL_INGOT_ID].has(cargo):
				var output_wire_kind := "copper_wire" if cargo == "copper_plate" else "nickel_wire"
				building["timer"] = minf(float(building.get("timer", 0.0)) + delta, WIRE_MILL_SECONDS)
				if float(building["timer"]) >= WIRE_MILL_SECONDS:
					building["cargo"] = ""
					building["timer"] = 0.0
					if has_output_belt:
						wire_output = 2
						wire_output_kind = output_wire_kind
					else:
						inventory[output_wire_kind] = int(inventory.get(output_wire_kind, 0)) + 2
			else:
				building["timer"] = 0.0
			building["wire_output"] = wire_output
			building["wire_output_kind"] = wire_output_kind
			buildings[cell] = building
		elif kind == "circuit_assembler":
			var input_buffer := _normalize_circuit_input_buffer(building.get("input_buffer", {}))
			var circuit_output := clampi(int(building.get("circuit_output", 0)), 0, 1)
			var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
			var has_output_belt := buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", "")))
			var output_belt: Dictionary = buildings[output_cell] if has_output_belt else {}
			if circuit_output > 0:
				building["timer"] = 0.0
				if has_output_belt:
					if str(output_belt.get("cargo", "")).is_empty():
						output_belt["cargo"] = "circuit"
						output_belt["timer"] = 0.0
						buildings[output_cell] = output_belt
						circuit_output = 0
				else:
					inventory["circuit"] = int(inventory.get("circuit", 0)) + circuit_output
					circuit_output = 0
			elif _circuit_recipe_ready(input_buffer):
				building["timer"] = minf(float(building.get("timer", 0.0)) + delta, CIRCUIT_ASSEMBLER_SECONDS)
				if float(building["timer"]) >= CIRCUIT_ASSEMBLER_SECONDS:
					var copper_wires_used := mini(2, int(input_buffer.get("copper_wire", 0)))
					var nickel_wires_used := 2 - copper_wires_used
					input_buffer["copper_wire"] = int(input_buffer.get("copper_wire", 0)) - copper_wires_used
					input_buffer["nickel_wire"] = int(input_buffer.get("nickel_wire", 0)) - nickel_wires_used
					input_buffer["iron_plate"] = int(input_buffer["iron_plate"]) - 1
					input_buffer = _normalize_circuit_input_buffer(input_buffer)
					building["timer"] = 0.0
					if has_output_belt:
						if str(output_belt.get("cargo", "")).is_empty():
							output_belt["cargo"] = "circuit"
							output_belt["timer"] = 0.0
							buildings[output_cell] = output_belt
						else:
							circuit_output = 1
					else:
						inventory["circuit"] = int(inventory.get("circuit", 0)) + 1
			else:
				building["timer"] = 0.0
			building["input_buffer"] = input_buffer
			building["circuit_output"] = circuit_output
			buildings[cell] = building
		elif kind == "farm_plot":
			var crop_state := str(building.get("crop_state", "empty"))
			if not ["empty", "growing", "ripe"].has(crop_state):
				crop_state = "empty"
				building["crop_timer"] = 0.0
			if crop_state == "growing":
				var crop_timer := minf(FARM_CROP_GROW_SECONDS, float(building.get("crop_timer", 0.0)) + delta)
				building["crop_timer"] = crop_timer
				if crop_timer >= FARM_CROP_GROW_SECONDS:
					crop_state = "ripe"
					building["crop_state"] = crop_state
			var farmer := _active_farm_worker(cell)
			if crop_state == "empty" and not farmer.is_empty() and int(inventory.get("crop_seed", 0)) > 0:
				inventory["crop_seed"] = int(inventory.get("crop_seed", 0)) - 1
				building["crop_state"] = "growing"
				building["crop_timer"] = 0.0
				status_message = "%s plantou uma semente no canteiro." % str(farmer.get("name", "O fazendeiro"))
			elif crop_state == "ripe" and not farmer.is_empty():
				inventory["field_food"] = int(inventory.get("field_food", 0)) + 2
				inventory["crop_seed"] = int(inventory.get("crop_seed", 0)) + 1
				building["crop_state"] = "empty"
				building["crop_timer"] = 0.0
				status_message = "%s colheu duas frutas solares e guardou uma semente." % str(farmer.get("name", "O fazendeiro"))
			buildings[cell] = building
	_advance_rail_train(delta)


func _ore_buffer_count(ore_buffer: Dictionary) -> int:
	var total := 0
	for ore_kind in ore_buffer:
		total += int(ore_buffer[ore_kind])
	return total


func _first_buffered_ore(ore_buffer: Dictionary) -> String:
	for ore_kind in ORE_KINDS:
		if int(ore_buffer.get(ore_kind, 0)) > 0:
			return ore_kind
	return ""


func _smelter_product(ore_buffer: Dictionary, mode: String = "automatic") -> String:
	match _normalize_smelter_recipe_mode(mode):
		"copper_plate":
			return "copper_plate" if int(ore_buffer.get("copper_ore", 0)) > 0 or int(ore_buffer.get("carbon_ore", 0)) > 0 else ""
		"iron_plate":
			return "iron_plate" if int(ore_buffer.get("iron_ore", 0)) > 0 else ""
		"steel_plate":
			return "steel_plate" if int(ore_buffer.get("iron_ore", 0)) > 0 and int(ore_buffer.get("carbon_ore", 0)) > 0 else ""
		"silicon_wafer":
			return "silicon_wafer" if int(ore_buffer.get("silicon_ore", 0)) > 0 else ""
		"aluminum_plate":
			return "aluminum_plate" if int(ore_buffer.get("aluminum_ore", 0)) > 0 else ""
		"nichrome_bar":
			return "nichrome_bar" if int(ore_buffer.get(NICKEL_ORE_ID, 0)) >= 2 and int(ore_buffer.get(CHROMIUM_ORE_ID, 0)) >= 2 else ""
		"bronze_bar":
			return BRONZE_BAR_ID if int(ore_buffer.get("copper_ore", 0)) >= 2 and int(ore_buffer.get(TIN_ORE_ID, 0)) >= 1 else ""
	if int(ore_buffer.get(NICKEL_ORE_ID, 0)) >= 2 and int(ore_buffer.get(CHROMIUM_ORE_ID, 0)) >= 2:
		return "nichrome_bar"
	if int(ore_buffer.get("iron_ore", 0)) > 0 and int(ore_buffer.get("carbon_ore", 0)) > 0:
		return "steel_plate"
	if int(ore_buffer.get("copper_ore", 0)) >= 2 and int(ore_buffer.get(TIN_ORE_ID, 0)) >= 1:
		return BRONZE_BAR_ID
	var ore_kind := _first_buffered_ore(ore_buffer)
	return str(ORE_TO_PLATE.get(ore_kind, ""))


func _smelter_input_ores(ore_buffer: Dictionary, product_kind: String) -> Array:
	match product_kind:
		"nichrome_bar":
			return [NICKEL_ORE_ID, NICKEL_ORE_ID, CHROMIUM_ORE_ID, CHROMIUM_ORE_ID] if int(ore_buffer.get(NICKEL_ORE_ID, 0)) >= 2 and int(ore_buffer.get(CHROMIUM_ORE_ID, 0)) >= 2 else []
		"bronze_bar":
			return ["copper_ore", "copper_ore", TIN_ORE_ID] if int(ore_buffer.get("copper_ore", 0)) >= 2 and int(ore_buffer.get(TIN_ORE_ID, 0)) >= 1 else []
		"steel_plate":
			return ["iron_ore", "carbon_ore"] if int(ore_buffer.get("iron_ore", 0)) > 0 and int(ore_buffer.get("carbon_ore", 0)) > 0 else []
		"iron_plate":
			return ["iron_ore"] if int(ore_buffer.get("iron_ore", 0)) > 0 else []
		"copper_plate":
			if int(ore_buffer.get("copper_ore", 0)) > 0:
				return ["copper_ore"]
			return ["carbon_ore"] if int(ore_buffer.get("carbon_ore", 0)) > 0 else []
		"silicon_wafer":
			return ["silicon_ore"] if int(ore_buffer.get("silicon_ore", 0)) > 0 else []
		"aluminum_plate":
			return ["aluminum_ore"] if int(ore_buffer.get("aluminum_ore", 0)) > 0 else []
	for ore_kind in ORE_KINDS:
		if str(ORE_TO_PLATE.get(ore_kind, "")) == product_kind and int(ore_buffer.get(ore_kind, 0)) > 0:
			return [ore_kind]
	return []


func _normalize_smelter_recipe_mode(value: Variant) -> String:
	var mode := str(value)
	return mode if SMELTER_RECIPE_MODES.has(mode) else "automatic"


func _smelter_recipe_mode_name(mode: String) -> String:
	match _normalize_smelter_recipe_mode(mode):
		"copper_plate":
			return "Chapa de cobre"
		"iron_plate":
			return "Chapa de ferro"
		"steel_plate":
			return "Aço"
		"silicon_wafer":
			return "Wafer de silício"
		"aluminum_plate":
			return "Placa de alumínio"
		"nichrome_bar":
			return "Liga de níquel-cromo"
		"bronze_bar":
			return "Bronze"
	return "Automático"


func _smelter_recipe_badge_text(mode: String) -> String:
	match _normalize_smelter_recipe_mode(mode):
		"copper_plate":
			return "Cu"
		"iron_plate":
			return "Fe"
		"steel_plate":
			return "AÇO"
		"silicon_wafer":
			return "Si"
		"aluminum_plate":
			return "Al"
		"nichrome_bar":
			return "NiCr"
		"bronze_bar":
			return "BR"
	return "AUTO"


func _smelter_recipe_badge_rect(tile_rect: Rect2, output_direction: Vector2i) -> Rect2:
	var badge_position := tile_rect.position + Vector2((tile_rect.size.x - 20.0) * 0.5, 2.0)
	if output_direction.y < 0:
		badge_position.y = tile_rect.position.y + tile_rect.size.y - 12.0
	return Rect2(badge_position, Vector2(20.0, 10.0))


func _normalize_circuit_input_buffer(value: Variant) -> Dictionary:
	var input_buffer: Dictionary = {}
	if not value is Dictionary:
		return input_buffer
	var copper_wire_count := clampi(int(value.get("copper_wire", 0)), 0, 2)
	var nickel_wire_count := clampi(int(value.get("nickel_wire", 0)), 0, 2 - copper_wire_count)
	var plate_count := clampi(int(value.get("iron_plate", 0)), 0, 1)
	if copper_wire_count > 0:
		input_buffer["copper_wire"] = copper_wire_count
	if nickel_wire_count > 0:
		input_buffer["nickel_wire"] = nickel_wire_count
	if plate_count > 0:
		input_buffer["iron_plate"] = plate_count
	return input_buffer


func _circuit_wire_count(input_buffer: Dictionary) -> int:
	return maxi(0, int(input_buffer.get("copper_wire", 0))) + maxi(0, int(input_buffer.get("nickel_wire", 0)))


func _circuit_recipe_ready(input_buffer: Dictionary) -> bool:
	return _circuit_wire_count(input_buffer) >= 2 and int(input_buffer.get("iron_plate", 0)) >= 1


func _splitter_output_directions(direction: int) -> Array[int]:
	var forward := posmod(direction, DIRECTIONS.size())
	return [posmod(forward - 1, DIRECTIONS.size()), posmod(forward + 1, DIRECTIONS.size())]


func _is_belt_kind(kind: String) -> bool:
	return kind == "belt" or kind == "fast_belt"


func _merger_input_directions(direction: int) -> Array[int]:
	var forward := posmod(direction, DIRECTIONS.size())
	return [posmod(forward - 1, DIRECTIONS.size()), posmod(forward + 1, DIRECTIONS.size())]


func _is_crossing_flow_direction(direction: int, horizontal: bool) -> bool:
	var flow: Vector2i = DIRECTIONS[posmod(direction, DIRECTIONS.size())]
	return flow.y == 0 if horizontal else flow.x == 0


func _advance_belt_crossing_channel(cell: Vector2i, building: Dictionary, cargo_key: String, direction_key: String, next_input_key: String, input_directions: Array) -> void:
	var crossing_cargo := str(building.get(cargo_key, ""))
	var next_input := clampi(int(building.get(next_input_key, 0)), 0, 1)
	var horizontal := cargo_key == "cross_horizontal_cargo"
	if not crossing_cargo.is_empty():
		var flow_direction := posmod(int(building.get(direction_key, 0)), DIRECTIONS.size())
		if not STORAGE_ITEM_KINDS.has(crossing_cargo) or not _is_crossing_flow_direction(flow_direction, horizontal):
			return
		var output_cell := cell + DIRECTIONS[flow_direction]
		if buildings.has(output_cell):
			var output_belt: Dictionary = buildings[output_cell]
			if _is_belt_kind(str(output_belt.get("kind", ""))) and int(output_belt.get("direction", -1)) == flow_direction and str(output_belt.get("cargo", "")).is_empty():
				output_belt["cargo"] = crossing_cargo
				output_belt["timer"] = 0.0
				buildings[output_cell] = output_belt
				building[cargo_key] = ""
		building[next_input_key] = next_input
		return

	for attempt in range(2):
		var side_index := (next_input + attempt) % 2
		var input_direction := int(input_directions[side_index])
		var input_cell := cell + DIRECTIONS[input_direction]
		if not buildings.has(input_cell):
			continue
		var input_belt: Dictionary = buildings[input_cell]
		if not _is_belt_kind(str(input_belt.get("kind", ""))) or int(input_belt.get("direction", -1)) != posmod(input_direction + 2, DIRECTIONS.size()):
			continue
		var input_cargo := str(input_belt.get("cargo", ""))
		if input_cargo.is_empty() or not STORAGE_ITEM_KINDS.has(input_cargo):
			continue
		var input_interval := FAST_BELT_SECONDS if str(input_belt.get("kind", "")) == "fast_belt" else BELT_SECONDS
		if float(input_belt.get("timer", 0.0)) < input_interval:
			continue
		building[cargo_key] = input_cargo
		building[direction_key] = posmod(input_direction + 2, DIRECTIONS.size())
		building[next_input_key] = 1 - side_index
		input_belt["cargo"] = ""
		input_belt["timer"] = 0.0
		buildings[input_cell] = input_belt
		break
	building[next_input_key] = clampi(int(building.get(next_input_key, next_input)), 0, 1)


func _merger_priority_label(priority: int) -> String:
	match clampi(priority, 0, 2):
		1:
			return "prioriza a entrada esquerda"
		2:
			return "prioriza a entrada direita"
		_:
			return "alterna as entradas"


func _normalize_storage_buffer(value: Variant) -> Dictionary:
	var stored_items: Dictionary = {}
	if not value is Dictionary:
		return stored_items
	var remaining := STORAGE_DEPOT_CAPACITY
	for item in STORAGE_ITEM_KINDS:
		var item_count := clampi(int(value.get(item, 0)), 0, remaining)
		if item_count > 0:
			stored_items[item] = item_count
			remaining -= item_count
		if remaining <= 0:
			break
	return stored_items


func _storage_buffer_count(stored_items: Dictionary) -> int:
	var total := 0
	for item in stored_items:
		total += int(stored_items[item])
	return total


func _next_storage_output_item(stored_items: Dictionary, start_index: int) -> Dictionary:
	var item_total := STORAGE_ITEM_KINDS.size()
	if item_total <= 0:
		return {}
	for offset in range(item_total):
		var item_index := (posmod(start_index, item_total) + offset) % item_total
		var item := str(STORAGE_ITEM_KINDS[item_index])
		if int(stored_items.get(item, 0)) > 0:
			return {"item": item, "next_index": (item_index + 1) % item_total}
	return {}


func _storage_depot_output_choice(stored_items: Dictionary, start_index: int, output_filter: String) -> Dictionary:
	if output_filter.is_empty():
		return _next_storage_output_item(stored_items, start_index)
	var filter_index := STORAGE_ITEM_KINDS.find(output_filter)
	if filter_index < 0 or int(stored_items.get(output_filter, 0)) <= 0:
		return {}
	return {"item": output_filter, "next_index": (filter_index + 1) % STORAGE_ITEM_KINDS.size()}


func _factory_status() -> String:
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		if str(building.get("kind", "")) != "circuit_assembler" or int(building.get("circuit_output", 0)) <= 0:
			continue
		var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
		if buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", ""))) and not str(buildings[output_cell].get("cargo", "")).is_empty():
			return "Montadora aguardando saída: circuito pendente."
		return "Montadora enviando circuito pendente."
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		var splitter_cargo := str(building.get("cargo", ""))
		if str(building.get("kind", "")) != "belt_splitter" or splitter_cargo.is_empty():
			continue
		var splitter_filter := str(building.get("splitter_filter_item", ""))
		if not STORAGE_ITEM_KINDS.has(splitter_filter):
			splitter_filter = ""
		var preferred_sides: Array = []
		if splitter_filter.is_empty():
			var next_output := clampi(int(building.get("splitter_next_output", 0)), 0, 1)
			preferred_sides = [next_output, 1 - next_output]
		else:
			preferred_sides = [0 if splitter_cargo == splitter_filter else 1]
		var output_directions := _splitter_output_directions(int(building.get("direction", 0)))
		for side_index_variant in preferred_sides:
			var side_index := int(side_index_variant)
			var output_direction: int = output_directions[side_index]
			var output_cell := cell + DIRECTIONS[output_direction]
			if not buildings.has(output_cell):
				continue
			var output_belt: Dictionary = buildings[output_cell]
			if _is_belt_kind(str(output_belt.get("kind", ""))) and int(output_belt.get("direction", -1)) == output_direction and str(output_belt.get("cargo", "")).is_empty():
				if not splitter_filter.is_empty():
					var side_label := "esquerda" if side_index == 0 else "direita"
					return "Distribuidor enviando %s à saída %s." % [_item_name(splitter_cargo), side_label]
				return "Distribuidor enviando %s." % _item_name(splitter_cargo)
		if not splitter_filter.is_empty():
			return "Distribuidor aguardando espaço na saída atribuída pelo filtro."
		return "Distribuidor aguardando espaço nas saídas."
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		var merger_cargo := str(building.get("cargo", ""))
		if str(building.get("kind", "")) != "belt_merger" or merger_cargo.is_empty():
			continue
		var merger_input_priority := clampi(int(building.get("merger_input_priority", 0)), 0, 2)
		var merger_priority_text := _merger_priority_label(merger_input_priority)
		var output_direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
		var output_cell := cell + DIRECTIONS[output_direction]
		if buildings.has(output_cell):
			var output_belt: Dictionary = buildings[output_cell]
			if _is_belt_kind(str(output_belt.get("kind", ""))) and int(output_belt.get("direction", -1)) == output_direction and str(output_belt.get("cargo", "")).is_empty():
				return "Combinador %s; enviando %s." % [merger_priority_text, _item_name(merger_cargo)]
		return "Combinador %s; aguardando espaço na esteira de saída." % merger_priority_text
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		if str(building.get("kind", "")) != "belt_crossing":
			continue
		for axis in ["horizontal", "vertical"]:
			var crossing_cargo_key := "cross_%s_cargo" % axis
			var crossing_direction_key := "cross_%s_direction" % axis
			var crossing_cargo := str(building.get(crossing_cargo_key, ""))
			if crossing_cargo.is_empty():
				continue
			var flow_direction := posmod(int(building.get(crossing_direction_key, 0)), DIRECTIONS.size())
			var output_cell := cell + DIRECTIONS[flow_direction]
			if buildings.has(output_cell):
				var output_belt: Dictionary = buildings[output_cell]
				if _is_belt_kind(str(output_belt.get("kind", ""))) and int(output_belt.get("direction", -1)) == flow_direction and str(output_belt.get("cargo", "")).is_empty():
					return "Cruzamento enviando %s pelo eixo %s." % [_item_name(crossing_cargo), axis]
			return "Cruzamento aguardando espaço na saída do eixo %s." % axis
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		if str(building.get("kind", "")) != "storage_depot":
			continue
		var depot_items := _normalize_storage_buffer(building.get("stored_items", {}))
		var depot_count := _storage_buffer_count(depot_items)
		var output_filter := str(building.get("storage_output_filter", ""))
		if not output_filter.is_empty() and int(depot_items.get(output_filter, 0)) <= 0:
			return "Depósito filtrando %s; aguardando estoque." % _item_name(output_filter)
		if depot_count <= 0:
			continue
		var output_direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
		var output_cell := cell + DIRECTIONS[output_direction]
		if not buildings.has(output_cell) or not _is_belt_kind(str(buildings[output_cell].get("kind", ""))):
			continue
		var output_belt: Dictionary = buildings[output_cell]
		if int(output_belt.get("direction", -1)) != output_direction:
			return "Depósito bloqueado: alinhe a esteira com a seta."
		var output_choice := _storage_depot_output_choice(depot_items, int(building.get("storage_output_next_item", 0)), output_filter)
		var output_item := str(output_choice.get("item", ""))
		if output_item.is_empty():
			continue
		if str(output_belt.get("cargo", "")).is_empty():
			return "Depósito enviando %s; %d/%d guardados." % [_item_name(output_item), depot_count, STORAGE_DEPOT_CAPACITY]
		return "Depósito aguardando espaço na saída; %d/%d guardados." % [depot_count, STORAGE_DEPOT_CAPACITY]
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		if _is_belt_kind(str(building.get("kind", ""))) and not str(building.get("cargo", "")).is_empty():
			var next_cell := cell + DIRECTIONS[int(building.get("direction", 0))]
			if not buildings.has(next_cell):
				return "Esteira bloqueada: falta máquina adiante."
			var destination: Dictionary = buildings[next_cell]
			var destination_kind := str(destination.get("kind", ""))
			if destination_kind == "smelter" and _ore_buffer_count(destination.get("ore_buffer", {})) >= 6:
				return "Esteira parada: fila da fundidora cheia."
			if destination_kind == "wire_mill":
				if not ["copper_plate", NICKEL_INGOT_ID].has(str(building.get("cargo", ""))):
					return "Estiradora bloqueada: aceita placa de cobre ou barra de níquel."
				if not str(destination.get("cargo", "")).is_empty() or int(destination.get("wire_output", 0)) > 0:
					return "Estiradora aguardando espaço na entrada."
			if destination_kind == "circuit_assembler":
				var input_buffer := _normalize_circuit_input_buffer(destination.get("input_buffer", {}))
				var belt_cargo := str(building.get("cargo", ""))
				if int(destination.get("circuit_output", 0)) > 0:
					return "Montadora aguardando saída: circuito pendente."
				if ["copper_wire", "nickel_wire"].has(belt_cargo) and _circuit_wire_count(input_buffer) >= 2:
					return "Montadora aguardando espaço para fios."
				if belt_cargo == "iron_plate" and int(input_buffer.get("iron_plate", 0)) >= 1:
					return "Montadora aguardando espaço para placa."
				if not ["copper_wire", "nickel_wire", "iron_plate"].has(belt_cargo):
					return "Montadora bloqueada: aceita fios de cobre ou níquel e placas de ferro."
			if destination_kind == "belt_splitter":
				var splitter_direction := posmod(int(destination.get("direction", 0)), DIRECTIONS.size())
				if cell != next_cell - DIRECTIONS[splitter_direction]:
					return "Distribuidor bloqueado: alinhe a esteira à entrada traseira."
				if not STORAGE_ITEM_KINDS.has(str(building.get("cargo", ""))):
					return "Distribuidor bloqueado: item desconhecido."
				if not str(destination.get("cargo", "")).is_empty():
					return "Distribuidor aguardando espaço no buffer."
			if destination_kind == "belt_merger":
				var merger_direction := posmod(int(destination.get("direction", 0)), DIRECTIONS.size())
				var lateral_inputs := _merger_input_directions(merger_direction)
				var side_index := -1
				for candidate_side in range(lateral_inputs.size()):
					if next_cell + DIRECTIONS[lateral_inputs[candidate_side]] == cell:
						side_index = candidate_side
						break
				if side_index < 0:
					return "Combinador bloqueado: use uma esteira lateral."
				if not STORAGE_ITEM_KINDS.has(str(building.get("cargo", ""))):
					return "Combinador bloqueado: item desconhecido."
				if not str(destination.get("cargo", "")).is_empty():
					return "Combinador aguardando espaço no buffer."
			if destination_kind == "storage_depot":
				if not STORAGE_ITEM_KINDS.has(str(building.get("cargo", ""))):
					return "Depósito bloqueado: item desconhecido no inventário."
				if _storage_buffer_count(_normalize_storage_buffer(destination.get("stored_items", {}))) >= STORAGE_DEPOT_CAPACITY:
					return "Depósito cheio: a esteira aguarda espaço."
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		var kind := str(building.get("kind", ""))
		if kind == "drill" or kind == "advanced_drill" or kind == "electric_drill":
			var deposit: Dictionary = resources.get(cell, {})
			if int(deposit.get("remaining", 0)) <= 0:
				return "Mineradora parada: jazida esgotada."
			if kind == "electric_drill" and str(power_consumer_states.get(cell, "disconnected")) != "powered":
				return "Perfuradora elétrica sem energia."
			var front := cell + DIRECTIONS[int(building.get("direction", 0))]
			if not buildings.has(front) or not _is_belt_kind(str(buildings[front].get("kind", ""))):
				return "Mineradora aguardando uma esteira na seta."
			return "%s ligada." % _building_name(kind)
		if kind == "smelter":
			var count := _ore_buffer_count(building.get("ore_buffer", {}))
			var recipe_mode := _normalize_smelter_recipe_mode(building.get("smelter_recipe_mode", "automatic"))
			var mode_name := _smelter_recipe_mode_name(recipe_mode)
			var product_kind := _smelter_product(building.get("ore_buffer", {}), recipe_mode)
			if product_kind.is_empty():
				return "Fundidora (%s) aguardando minérios compatíveis; fila: %d." % [mode_name, count]
			var product_name := _item_name(product_kind)
			var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
			if float(building.get("timer", 0.0)) >= 2.2 and buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", ""))) and not str(buildings[output_cell].get("cargo", "")).is_empty():
				return "Fundidora (%s) aguardando espaço para %s na esteira." % [mode_name, product_name]
			var worker: Dictionary = _active_smelter_worker(cell)
			if not worker.is_empty():
				return "%s opera a fundidora (%s): +50%%; produz %s; fila %d." % [str(worker.get("name", "O ferreiro")), mode_name, product_name, count]
			return "Fundidora (%s) produz %s; fila: %d." % [mode_name, product_name, count]
		if kind == "belt_splitter":
			var splitter_filter := str(building.get("splitter_filter_item", ""))
			if STORAGE_ITEM_KINDS.has(splitter_filter):
				return "Distribuidor filtrando %s; E perto para limpar ou trocar." % _item_name(splitter_filter)
			return "Distribuidor aguardando carga; E perto com item na traseira configura o filtro."
		if kind == "belt_merger":
			var merger_input_priority := clampi(int(building.get("merger_input_priority", 0)), 0, 2)
			return "Combinador %s; E perto para mudar." % _merger_priority_label(merger_input_priority)
		if kind == "belt_crossing":
			return "Cruzamento: canais horizontal e vertical independentes."
		if kind == "wire_mill":
			var pending_wires := clampi(int(building.get("wire_output", 0)), 0, 2)
			var pending_wire_kind := str(building.get("wire_output_kind", "copper_wire"))
			if pending_wires > 0:
				var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
				if buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", ""))) and not str(buildings[output_cell].get("cargo", "")).is_empty():
					if pending_wire_kind == "nickel_wire":
						return "Estiradora aguardando saída: %d fios de níquel pendentes." % pending_wires
					return "Estiradora aguardando saída: %d fios pendentes." % pending_wires
				if pending_wire_kind == "nickel_wire":
					return "Estiradora enviando fios de níquel: %d pendentes." % pending_wires
				return "Estiradora enviando fios: %d pendentes." % pending_wires
			if str(building.get("cargo", "")) == "copper_plate":
				return "Estiradora processando uma placa de cobre."
			if str(building.get("cargo", "")) == NICKEL_INGOT_ID:
				return "Estiradora processando uma barra de níquel."
			return "Estiradora aguardando placa de cobre ou barra de níquel."
		if kind == "circuit_assembler":
			var input_buffer := _normalize_circuit_input_buffer(building.get("input_buffer", {}))
			var pending_circuit := clampi(int(building.get("circuit_output", 0)), 0, 1)
			if pending_circuit > 0:
				var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
				if buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", ""))) and not str(buildings[output_cell].get("cargo", "")).is_empty():
					return "Montadora aguardando saída: circuito pendente."
				return "Montadora enviando circuito pendente."
			var copper_wire_count := int(input_buffer.get("copper_wire", 0))
			var nickel_wire_count := int(input_buffer.get("nickel_wire", 0))
			var wire_count := copper_wire_count + nickel_wire_count
			var plate_count := int(input_buffer.get("iron_plate", 0))
			if _circuit_recipe_ready(input_buffer):
				var remaining := maxf(0.0, CIRCUIT_ASSEMBLER_SECONDS - float(building.get("timer", 0.0)))
				return "Montadora processando circuito: %.1f s restantes." % remaining
			return "Montadora aguardando: %d/2 fios (Cu %d, Ni %d), %d/1 placa." % [wire_count, copper_wire_count, nickel_wire_count, plate_count]
		if kind == "storage_depot":
			var stored_items := _normalize_storage_buffer(building.get("stored_items", {}))
			var stored_count := _storage_buffer_count(stored_items)
			if stored_count <= 0:
				return "Depósito vazio: direcione uma esteira para ele."
			var contents: Array[String] = []
			for item in stored_items:
				contents.append("%s %d" % [_item_name(str(item)), int(stored_items[item])])
			if stored_count >= STORAGE_DEPOT_CAPACITY:
				return "Depósito cheio %d/%d: %s · E recolher." % [stored_count, STORAGE_DEPOT_CAPACITY, ", ".join(contents)]
			return "Depósito %d/%d: %s · E recolher." % [stored_count, STORAGE_DEPOT_CAPACITY, ", ".join(contents)]
	return "Fábrica ociosa: conecte uma mineradora, esteira e fundidora."


func _serialize_wild_creature(creature: Dictionary) -> Dictionary:
	return {
		"id": str(creature.get("id", "")),
		"species_id": str(creature.get("species_id", "")),
		"species_seed": int(creature.get("species_seed", 0)),
		"template": str(creature.get("template", "grazer")),
		"name": str(creature.get("name", "")),
		"position": _vector_to_array(creature.get("position", Vector2.ZERO)),
		"target_position": _vector_to_array(creature.get("target_position", Vector2.ZERO)),
		"health": int(creature.get("health", 1)),
		"max_health": int(creature.get("max_health", 1)),
		"speed": float(creature.get("speed", 40.0)),
		"damage": int(creature.get("damage", 1)),
		"ability_name": str(creature.get("ability_name", "Ritmo Selvagem")),
		"color_index": int(creature.get("color_index", 0)),
		"state": str(creature.get("state", "roaming")),
		"hunger": float(creature.get("hunger", 0.0)),
		"think_timer": float(creature.get("think_timer", 0.0)),
		"attack_timer": float(creature.get("attack_timer", 0.0)),
		"recovery_timer": float(creature.get("recovery_timer", 0.0)),
		"rest_timer": float(creature.get("rest_timer", 0.0)),
		"rest_heal_timer": float(creature.get("rest_heal_timer", 0.0)),
		"decision_seed": int(creature.get("decision_seed", 1)),
		"decision_count": int(creature.get("decision_count", 0)),
		"target_id": str(creature.get("target_id", "")),
		"bond_xp": int(creature.get("bond_xp", 0)),
		"ability_unlocked": bool(creature.get("ability_unlocked", false)),
	}


func _serialize_companion(creature: Dictionary) -> Dictionary:
	var row := _serialize_wild_creature(creature)
	row.erase("position")
	row.erase("target_position")
	row.erase("state")
	row.erase("hunger")
	row.erase("think_timer")
	row.erase("attack_timer")
	row.erase("decision_seed")
	row.erase("decision_count")
	row.erase("target_id")
	row["evolution_stage"] = clampi(int(creature.get("evolution_stage", 0)), 0, 1)
	row["bond_charm_equipped"] = bool(creature.get("bond_charm_equipped", false))
	return row


func _deserialize_wild_creature(row: Dictionary) -> Dictionary:
	var creature := _deserialize_companion(row)
	if creature.is_empty():
		return {}
	creature["position"] = _array_to_vector(row.get("position", []), _cell_center(spawn_cell))
	creature["target_position"] = _array_to_vector(row.get("target_position", row.get("position", [])), creature["position"])
	creature["state"] = str(row.get("state", "roaming"))
	creature["hunger"] = clampf(float(row.get("hunger", 0.0)), 0.0, 1.0)
	creature["think_timer"] = maxf(0.0, float(row.get("think_timer", 0.0)))
	creature["attack_timer"] = maxf(0.0, float(row.get("attack_timer", 0.0)))
	creature["recovery_timer"] = maxf(0.0, float(row.get("recovery_timer", 0.0)))
	creature["rest_timer"] = maxf(0.0, float(row.get("rest_timer", 0.0)))
	creature["rest_heal_timer"] = maxf(0.0, float(row.get("rest_heal_timer", 0.0)))
	creature["decision_seed"] = int(row.get("decision_seed", creature.get("species_seed", 1)))
	creature["decision_count"] = maxi(0, int(row.get("decision_count", 0)))
	creature["target_id"] = str(row.get("target_id", ""))
	return creature


func _deserialize_companion(row: Dictionary) -> Dictionary:
	var template := str(row.get("template", ""))
	if not ["grazer", "skitter", "stalker"].has(template):
		return {}
	var species_seed := int(row.get("species_seed", 1))
	var stats := _creature_template_stats(template, species_seed)
	var creature_id := str(row.get("id", ""))
	if creature_id.is_empty():
		return {}
	var bond_xp := maxi(0, int(row.get("bond_xp", 0)))
	var has_saved_evolution := row.has("evolution_stage")
	var evolution_stage := clampi(int(row.get("evolution_stage", 0)), 0, 1)
	if bond_xp >= CREATURE_EVOLUTION_THRESHOLD:
		evolution_stage = 1
	var expected_max_health := int(stats["max_health"]) + CREATURE_EVOLUTION_HEALTH_BONUS * evolution_stage
	var max_health := maxi(expected_max_health, int(row.get("max_health", expected_max_health)))
	var saved_health := int(row.get("health", max_health))
	if not has_saved_evolution and bond_xp >= CREATURE_EVOLUTION_THRESHOLD:
		saved_health += CREATURE_EVOLUTION_HEALTH_BONUS
	return {
		"id": creature_id,
		"species_id": str(row.get("species_id", "%s_%d" % [template, species_seed])),
		"species_seed": species_seed,
		"template": template,
		"name": str(row.get("name", _generated_creature_name(species_seed))),
		"health": clampi(saved_health, 0, max_health),
		"max_health": max_health,
		"speed": maxf(10.0, float(row.get("speed", stats["speed"]))),
		"damage": clampi(int(row.get("damage", stats["damage"])), 1, 3),
		"ability_name": str(row.get("ability_name", stats["ability_name"])),
		"affinity": str(stats["affinity"]),
		"color_index": posmod(int(row.get("color_index", stats["color_index"])), 5),
		"bond_xp": bond_xp,
		"evolution_stage": evolution_stage,
		"bond_charm_equipped": bool(row.get("bond_charm_equipped", false)),
		"recovery_timer": maxf(0.0, float(row.get("recovery_timer", 0.0))),
		"ability_unlocked": bool(row.get("ability_unlocked", bond_xp >= CREATURE_BOND_SKILL_THRESHOLD)),
	}


func _serialize_creature_battle() -> Dictionary:
	if not creature_battle.get("active", false):
		return {}
	var row := creature_battle.duplicate(true)
	row["companion_position"] = _vector_to_array(creature_battle.get("companion_position", Vector2.ZERO))
	row["wild_position"] = _vector_to_array(creature_battle.get("wild_position", Vector2.ZERO))
	return row


func _deserialize_creature_battle(value: Variant) -> Dictionary:
	if not value is Dictionary or not bool(value.get("active", false)):
		return {}
	var row: Dictionary = value
	return {
		"active": true,
		"companion_id": str(row.get("companion_id", "")),
		"wild_id": str(row.get("wild_id", "")),
		"companion_position": _array_to_vector(row.get("companion_position", []), player.global_position),
		"wild_position": _array_to_vector(row.get("wild_position", []), player.global_position),
		"companion_hp": maxi(0, int(row.get("companion_hp", 1))),
		"wild_hp": maxi(0, int(row.get("wild_hp", 1))),
		"companion_attack_timer": maxf(0.0, float(row.get("companion_attack_timer", 0.0))),
		"wild_attack_timer": maxf(0.0, float(row.get("wild_attack_timer", 0.0))),
		"companion_ability_timer": maxf(0.0, float(row.get("companion_ability_timer", 0.0))),
		"wild_ability_timer": maxf(0.0, float(row.get("wild_ability_timer", 0.0))),
		"tonic_cooldown": clampf(float(row.get("tonic_cooldown", 0.0)), 0.0, CREATURE_TONIC_COOLDOWN),
		"elapsed": maxf(0.0, float(row.get("elapsed", 0.0))),
	}


func _vector_to_array(value: Variant) -> Array[float]:
	var vector: Vector2 = value if value is Vector2 else Vector2.ZERO
	return [vector.x, vector.y]


func _array_to_vector(value: Variant, fallback: Vector2) -> Vector2:
	if value is Array and value.size() >= 2:
		return Vector2(float(value[0]), float(value[1]))
	return fallback


func _serialize_villager(villager: Dictionary) -> Dictionary:
	var job_cell: Vector2i = villager.get("job_building_cell", Vector2i(-1, -1))
	return {
		"id": str(villager.get("id", "")),
		"name": str(villager.get("name", "")),
		"species_id": str(villager.get("species_id", "")),
		"species_seed": int(villager.get("species_seed", 0)),
		"species_name": str(villager.get("species_name", "")),
		"species_palette": clampi(int(villager.get("species_palette", 0)), 0, INTELLIGENT_SPECIES_PALETTES.size() - 1),
		"species_form": str(villager.get("species_form", "long_ears")),
		"role": str(villager.get("role", "farmer")),
		"home_position": _vector_to_array(villager.get("home_position", Vector2.ZERO)),
		"work_position": _vector_to_array(villager.get("work_position", Vector2.ZERO)),
		"social_position": _vector_to_array(villager.get("social_position", Vector2.ZERO)),
		"position": _vector_to_array(villager.get("position", Vector2.ZERO)),
		"target_position": _vector_to_array(villager.get("target_position", Vector2.ZERO)),
		"routine_phase": str(villager.get("routine_phase", "home")),
		"routine_state": str(villager.get("routine_state", "at_home")),
		"sheltering": bool(villager.get("sheltering", false)),
		"relationship": int(villager.get("relationship", 0)),
		"request_state": str(villager.get("request_state", "available")),
		"request_item": str(villager.get("request_item", "")),
		"request_quantity": int(villager.get("request_quantity", 1)),
		"threatened": bool(villager.get("threatened", false)),
		"hostile": bool(villager.get("hostile", false)),
		"job_building_cell": [job_cell.x, job_cell.y] if job_cell.x >= 0 and job_cell.y >= 0 else [],
	}


func _deserialize_villager(row: Dictionary, generated: Dictionary, saved_version: int = 28) -> Dictionary:
	var villager := generated.duplicate(true)
	villager["name"] = str(row.get("name", generated.get("name", "Morador")))
	if saved_version >= 28:
		var species_seed := int(row.get("species_seed", generated.get("species_seed", 1)))
		var species := _generated_intelligent_species(species_seed)
		var palette_index := clampi(int(row.get("species_palette", species.get("species_palette", 0))), 0, INTELLIGENT_SPECIES_PALETTES.size() - 1)
		var species_form := str(row.get("species_form", species.get("species_form", "long_ears")))
		if not INTELLIGENT_SPECIES_FORMS.has(species_form):
			species_form = str(species.get("species_form", "long_ears"))
		species["species_id"] = str(row.get("species_id", species.get("species_id", "")))
		if str(species["species_id"]).is_empty():
			species["species_id"] = str(species.get("species_id", ""))
		species["species_name"] = str(row.get("species_name", species.get("species_name", "Espécie desconhecida")))
		if str(species["species_name"]).is_empty():
			species["species_name"] = str(species.get("species_name", "Espécie desconhecida"))
		species["species_seed"] = species_seed
		species["species_palette"] = palette_index
		species["species_color"] = INTELLIGENT_SPECIES_PALETTES[palette_index]
		species["species_form"] = species_form
		villager.merge(species, true)
	villager["home_position"] = _array_to_vector(row.get("home_position", []), generated.get("home_position", Vector2.ZERO))
	villager["work_position"] = _array_to_vector(row.get("work_position", []), generated.get("work_position", Vector2.ZERO))
	villager["social_position"] = _array_to_vector(row.get("social_position", []), generated.get("social_position", Vector2.ZERO))
	villager["position"] = _array_to_vector(row.get("position", []), generated.get("position", Vector2.ZERO))
	villager["target_position"] = _array_to_vector(row.get("target_position", []), generated.get("target_position", Vector2.ZERO))
	var phase := str(row.get("routine_phase", "home"))
	if not ["home", "work", "gathering"].has(phase):
		phase = "home"
	villager["routine_phase"] = phase
	var routine_state := str(row.get("routine_state", "at_home"))
	if not ["walking", "working", "socializing", "at_home", "sheltering"].has(routine_state):
		routine_state = "at_home"
	villager["routine_state"] = routine_state
	villager["sheltering"] = bool(row.get("sheltering", false))
	villager["relationship"] = clampi(int(row.get("relationship", 0)), -100, 100)
	var request_state := str(row.get("request_state", "available"))
	if not ["available", "accepted", "complete", "abandoned"].has(request_state):
		request_state = "available"
	villager["request_state"] = request_state
	var request_item := str(row.get("request_item", generated.get("request_item", "wood")))
	if not ["wood", "stone", "iron_plate", "copper_plate"].has(request_item):
		request_item = str(generated.get("request_item", "wood"))
	villager["request_item"] = request_item
	villager["request_quantity"] = clampi(int(row.get("request_quantity", generated.get("request_quantity", 1))), 1, 10)
	villager["threatened"] = bool(row.get("threatened", false))
	villager["hostile"] = bool(row.get("hostile", int(villager["relationship"]) <= -20))
	var job_cell := Vector2i(-1, -1)
	var saved_job_cell: Variant = row.get("job_building_cell", [])
	if saved_job_cell is Array and saved_job_cell.size() >= 2:
		var candidate_cell := Vector2i(int(saved_job_cell[0]), int(saved_job_cell[1]))
		if candidate_cell.x >= 0 and candidate_cell.y >= 0 and candidate_cell.x < WORLD_SIZE and candidate_cell.y < WORLD_SIZE:
			job_cell = candidate_cell
	villager["job_building_cell"] = job_cell
	return villager


func _serialize_raid_unit(unit: Dictionary) -> Dictionary:
	return {
		"id": str(unit.get("id", "")),
		"position": _vector_to_array(unit.get("position", Vector2.ZERO)),
		"health": int(unit.get("health", 0)),
		"max_health": int(unit.get("max_health", VILLAGE_RAIDER_HP)),
	}


func _deserialize_raid_unit(row: Dictionary) -> Dictionary:
	var unit_id := str(row.get("id", ""))
	if unit_id.is_empty():
		return {}
	return {
		"id": unit_id,
		"position": _array_to_vector(row.get("position", []), _cell_center(dungeon_center)),
		"health": clampi(int(row.get("health", VILLAGE_RAIDER_HP)), 0, VILLAGE_RAIDER_HP),
		"max_health": VILLAGE_RAIDER_HP,
	}


func _deserialize_village_raid(value: Variant, generated: Dictionary) -> Dictionary:
	if not value is Dictionary:
		return generated.duplicate(true)
	var row: Dictionary = value
	var raid := generated.duplicate(true)
	var state := str(row.get("state", "locked"))
	if not ["locked", "warning", "active", "repelled", "reached_town"].has(state):
		state = "locked"
	raid["id"] = str(row.get("id", generated.get("id", "")))
	raid["source_dungeon_id"] = str(row.get("source_dungeon_id", generated.get("source_dungeon_id", dungeon_id)))
	raid["state"] = state
	raid["warning_total"] = clampf(float(row.get("warning_total", VILLAGE_RAID_WARNING_SECONDS)), 0.0, VILLAGE_RAID_WARNING_SECONDS + VILLAGE_RAID_TOWER_WARNING_BONUS)
	raid["warning_timer"] = clampf(float(row.get("warning_timer", 0.0)), 0.0, float(raid["warning_total"]))
	return raid


func _serialize_rail_train() -> Dictionary:
	if not bool(rail_train.get("exists", false)):
		return {"exists": false}
	var route_rows: Array = []
	for cell_variant in rail_train.get("route", []):
		var cell: Vector2i = cell_variant
		route_rows.append([cell.x, cell.y])
	var station_a: Vector2i = rail_train.get("station_a", Vector2i(-1, -1))
	var station_b: Vector2i = rail_train.get("station_b", Vector2i(-1, -1))
	var cargo: Array = []
	for item_variant in rail_train.get("cargo", []):
		var item := str(item_variant)
		if STORAGE_ITEM_KINDS.has(item) and cargo.size() < RAIL_TRAIN_CAPACITY:
			cargo.append(item)
	return {
		"exists": true,
		"route": route_rows,
		"station_a": [station_a.x, station_a.y],
		"station_b": [station_b.x, station_b.y],
		"axis_direction": posmod(int(rail_train.get("axis_direction", 0)), DIRECTIONS.size()),
		"track_index": int(rail_train.get("track_index", 0)),
		"target_index": int(rail_train.get("target_index", 0)),
		"phase": str(rail_train.get("phase", "")),
		"travel_direction": int(rail_train.get("travel_direction", 0)),
		"travel_progress": clampf(float(rail_train.get("travel_progress", 0.0)), 0.0, 0.999),
		"timer": clampf(float(rail_train.get("timer", 0.0)), 0.0, RAIL_TRAIN_TRANSFER_SECONDS - 0.001),
		"cargo": cargo,
		"fuel": clampi(int(rail_train.get("fuel", 0)), 0, RAIL_TRAIN_FUEL_CAPACITY),
	}


func _array_to_cell(value: Variant, fallback: Vector2i) -> Vector2i:
	if value is Array and value.size() >= 2:
		return Vector2i(int(value[0]), int(value[1]))
	return fallback


func _deserialize_rail_train(value: Variant) -> Dictionary:
	if not value is Dictionary or not bool(value.get("exists", false)):
		return _default_rail_train_state()
	var row: Dictionary = value
	var cargo: Array = []
	var saved_cargo: Variant = row.get("cargo", [])
	if saved_cargo is Array:
		for item_variant in saved_cargo:
			var item := str(item_variant)
			if STORAGE_ITEM_KINDS.has(item) and cargo.size() < RAIL_TRAIN_CAPACITY:
				cargo.append(item)
	var saved_route: Array = []
	var route_data: Variant = row.get("route", [])
	if route_data is Array:
		for cell_variant in route_data:
			var cell := _array_to_cell(cell_variant, Vector2i(-1, -1))
			if cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
				saved_route.clear()
				break
			saved_route.append(cell)
	var track_index := clampi(int(row.get("track_index", 0)), 0, maxi(0, saved_route.size() - 1))
	var axis_direction := posmod(int(row.get("axis_direction", 0)), DIRECTIONS.size())
	var restored_route := _build_rail_route(saved_route[track_index], axis_direction) if saved_route.size() >= 2 else {}
	var station_a := _array_to_cell(row.get("station_a", []), Vector2i(-1, -1))
	var station_b := _array_to_cell(row.get("station_b", []), Vector2i(-1, -1))
	var route_matches: bool = bool(restored_route.get("valid", false)) and (restored_route.get("route", []) as Array) == saved_route and restored_route.get("station_a", Vector2i(-1, -1)) == station_a and restored_route.get("station_b", Vector2i(-1, -1)) == station_b
	var phase := str(row.get("phase", ""))
	if not route_matches or not ["approach", "loading", "moving", "unloading", "waiting_fuel"].has(phase):
		for item in cargo:
			inventory[item] = int(inventory.get(item, 0)) + 1
		return _default_rail_train_state()
	var target_index := clampi(int(row.get("target_index", 0)), 0, saved_route.size() - 1)
	var travel_direction := -1 if int(row.get("travel_direction", 1)) < 0 else 1
	return {
		"exists": true,
		"route": saved_route,
		"station_a": station_a,
		"station_b": station_b,
		"axis_direction": axis_direction,
		"track_index": track_index,
		"target_index": target_index,
		"phase": phase,
		"travel_direction": travel_direction,
		"travel_progress": clampf(float(row.get("travel_progress", 0.0)), 0.0, 0.999),
		"timer": clampf(float(row.get("timer", 0.0)), 0.0, RAIL_TRAIN_TRANSFER_SECONDS - 0.001),
		"cargo": cargo,
		"fuel": clampi(int(row.get("fuel", 0)), 0, RAIL_TRAIN_FUEL_CAPACITY),
	}


func _serialize_vehicle_state() -> Dictionary:
	var vehicle_position: Vector2 = player.global_position if _vehicle_is_mounted() else vehicle_state.get("position", _cell_center(spawn_cell))
	return {
		"exists": bool(vehicle_state.get("exists", false)),
		"position": _vector_to_array(vehicle_position),
		"fuel": clampi(int(vehicle_state.get("fuel", 0)), 0, VEHICLE_FUEL_CAPACITY),
		"fuel_timer": clampf(float(vehicle_state.get("fuel_timer", 0.0)), 0.0, VEHICLE_FUEL_SECONDS - 0.001),
		"mounted": _vehicle_is_mounted(),
	}


func _deserialize_vehicle_state(value: Variant) -> Dictionary:
	if not value is Dictionary or not bool(value.get("exists", false)):
		return _default_vehicle_state()
	var row: Dictionary = value
	var fallback_position: Vector2 = _cell_center(spawn_cell)
	var vehicle_position := _array_to_vector(row.get("position", []), fallback_position)
	vehicle_position.x = clampf(vehicle_position.x, TILE_SIZE, float(WORLD_SIZE - 1) * TILE_SIZE)
	vehicle_position.y = clampf(vehicle_position.y, TILE_SIZE, float(WORLD_SIZE - 1) * TILE_SIZE)
	var fuel := clampi(int(row.get("fuel", 0)), 0, VEHICLE_FUEL_CAPACITY)
	return {
		"exists": true,
		"position": vehicle_position,
		"fuel": fuel,
		"fuel_timer": clampf(float(row.get("fuel_timer", 0.0)), 0.0, VEHICLE_FUEL_SECONDS - 0.001) if fuel > 0 else 0.0,
		"mounted": bool(row.get("mounted", false)) and fuel > 0,
	}


func _save_game() -> void:
	inventory["credits"] = maxi(0, int(inventory.get("credits", 0)))
	inventory["crude_oil"] = maxi(0, int(inventory.get("crude_oil", 0)))
	inventory["refined_fuel"] = maxi(0, int(inventory.get("refined_fuel", 0)))
	var resource_rows: Array = []
	for cell_variant in resources.keys():
		var cell: Vector2i = cell_variant
		var resource: Dictionary = resources[cell]
		resource_rows.append({"x": cell.x, "y": cell.y, "kind": resource["kind"], "remaining": resource["remaining"], "deposit_id": resource["deposit_id"]})
	var building_rows: Array = []
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		var kind := str(building.get("kind", ""))
		var wire_output := clampi(int(building.get("wire_output", 0)), 0, 2) if kind == "wire_mill" else 0
		var wire_output_kind := str(building.get("wire_output_kind", "")) if kind == "wire_mill" and wire_output > 0 else ""
		if wire_output > 0 and not ["copper_wire", "nickel_wire"].has(wire_output_kind):
			wire_output_kind = "copper_wire"
		var input_buffer := _normalize_circuit_input_buffer(building.get("input_buffer", {})) if kind == "circuit_assembler" else {}
		var circuit_output := clampi(int(building.get("circuit_output", 0)), 0, 1) if kind == "circuit_assembler" else 0
		var splitter_next_output := clampi(int(building.get("splitter_next_output", 0)), 0, 1) if kind == "belt_splitter" else 0
		var splitter_filter_item := str(building.get("splitter_filter_item", "")) if kind == "belt_splitter" else ""
		if not STORAGE_ITEM_KINDS.has(splitter_filter_item):
			splitter_filter_item = ""
		var merger_next_input := clampi(int(building.get("merger_next_input", 0)), 0, 1) if kind == "belt_merger" else 0
		var merger_input_priority := clampi(int(building.get("merger_input_priority", 0)), 0, 2) if kind == "belt_merger" else 0
		var cross_horizontal_cargo := str(building.get("cross_horizontal_cargo", "")) if kind == "belt_crossing" else ""
		var cross_horizontal_direction := posmod(int(building.get("cross_horizontal_direction", 0)), DIRECTIONS.size()) if kind == "belt_crossing" else 0
		var cross_horizontal_next_input := clampi(int(building.get("cross_horizontal_next_input", 0)), 0, 1) if kind == "belt_crossing" else 0
		if not STORAGE_ITEM_KINDS.has(cross_horizontal_cargo) or not _is_crossing_flow_direction(cross_horizontal_direction, true):
			cross_horizontal_cargo = ""
		var cross_vertical_cargo := str(building.get("cross_vertical_cargo", "")) if kind == "belt_crossing" else ""
		var cross_vertical_direction := posmod(int(building.get("cross_vertical_direction", 0)), DIRECTIONS.size()) if kind == "belt_crossing" else 0
		var cross_vertical_next_input := clampi(int(building.get("cross_vertical_next_input", 0)), 0, 1) if kind == "belt_crossing" else 0
		if not STORAGE_ITEM_KINDS.has(cross_vertical_cargo) or not _is_crossing_flow_direction(cross_vertical_direction, false):
			cross_vertical_cargo = ""
		var stored_items := _normalize_storage_buffer(building.get("stored_items", {})) if kind == "storage_depot" else {}
		var storage_output_next_item := clampi(int(building.get("storage_output_next_item", 0)), 0, STORAGE_ITEM_KINDS.size() - 1) if kind == "storage_depot" else 0
		var storage_output_filter := str(building.get("storage_output_filter", "")) if kind == "storage_depot" else ""
		if not STORAGE_ITEM_KINDS.has(storage_output_filter):
			storage_output_filter = ""
		var smelter_recipe_mode := _normalize_smelter_recipe_mode(building.get("smelter_recipe_mode", "automatic")) if kind == "smelter" else "automatic"
		var building_timer := clampf(float(building.get("timer", 0.0)), 0.0, CIRCUIT_ASSEMBLER_SECONDS) if kind == "circuit_assembler" and _circuit_recipe_ready(input_buffer) else 0.0 if kind == "circuit_assembler" else float(building.get("timer", 0.0))
		building_rows.append({"x": cell.x, "y": cell.y, "kind": building["kind"], "direction": building["direction"], "cargo": building["cargo"], "wire_output": wire_output, "wire_output_kind": wire_output_kind, "input_buffer": input_buffer, "circuit_output": circuit_output, "splitter_next_output": splitter_next_output, "splitter_filter_item": splitter_filter_item, "merger_next_input": merger_next_input, "merger_input_priority": merger_input_priority, "cross_horizontal_cargo": cross_horizontal_cargo, "cross_horizontal_direction": cross_horizontal_direction, "cross_horizontal_next_input": cross_horizontal_next_input, "cross_vertical_cargo": cross_vertical_cargo, "cross_vertical_direction": cross_vertical_direction, "cross_vertical_next_input": cross_vertical_next_input, "stored_items": stored_items, "storage_output_next_item": storage_output_next_item, "storage_output_filter": storage_output_filter, "ore_buffer": building["ore_buffer"], "smelter_recipe_mode": smelter_recipe_mode, "timer": building_timer, "crop_state": str(building.get("crop_state", "empty")), "crop_timer": float(building.get("crop_timer", 0.0)), "fluid_cargo": str(building.get("fluid_cargo", "")), "fluid_timer": float(building.get("fluid_timer", 0.0)), "crude_oil": clampi(int(building.get("crude_oil", 0)), 0, OIL_TANK_CAPACITY), "power_charge": clampi(int(building.get("power_charge", 0)), 0, POWER_GENERATOR_CHARGE_CAPACITY), "power_timer": clampf(float(building.get("power_timer", 0.0)), 0.0, POWER_GENERATOR_SECONDS_PER_CHARGE - 0.001)})
	var wild_rows: Array = []
	for creature_id in wild_creatures:
		wild_rows.append(_serialize_wild_creature(wild_creatures[creature_id]))
	var companion_rows: Array = []
	for creature in creature_catalog:
		companion_rows.append(_serialize_companion(creature))
	var villager_rows: Array = []
	for villager_id in villagers:
		villager_rows.append(_serialize_villager(villagers[villager_id]))
	var city_building_rows: Array = []
	for cell_variant in city_buildings:
		var cell: Vector2i = cell_variant
		city_building_rows.append({"x": cell.x, "y": cell.y, "kind": str(city_buildings[cell].get("kind", ""))})
	var lava_foundation_rows: Array = []
	for cell_variant in lava_foundations:
		var cell: Vector2i = cell_variant
		if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA:
			lava_foundation_rows.append({"x": cell.x, "y": cell.y})
	var raid_unit_rows: Array = []
	for unit_id in raid_units:
		raid_unit_rows.append(_serialize_raid_unit(raid_units[unit_id]))
	var element_discoveries: Array[String] = []
	for element in periodic_elements:
		var item_id := str(element.get("item_id", ""))
		if discovered_elements.has(item_id):
			element_discoveries.append(item_id)
	var payload := {
		"save_version": 36,
		"orbital_survey_unlocked": orbital_survey_unlocked,
		"seed": world_seed,
		"layer": current_layer,
		"player": [player.position.x, player.position.y],
		"player_hp": player_hp,
		"inventory": inventory.duplicate(true),
		"element_discoveries": element_discoveries,
		"resources": resource_rows,
		"buildings": building_rows,
		"lava_foundations": lava_foundation_rows,
		"rail_train": _serialize_rail_train(),
		"dungeon_id": dungeon_id,
		"dungeon_layout_id": dungeon_layout_id,
		"boss_hp": boss_hp,
		"boss_defeated": boss_defeated,
		"boss_pattern_index": boss_pattern_index,
		"weapon_skill_level": weapon_skill_level,
		"wild_creatures": wild_rows,
		"creature_catalog": companion_rows,
		"selected_companion_id": selected_companion_id,
		"creature_battle": _serialize_creature_battle(),
		"village_id": village_id,
		"village_name": village_name,
		"village_center": [village_center.x, village_center.y],
		"village_layout_id": village_layout_id,
		"village_reputation": village_reputation,
		"world_clock": world_clock,
		"villagers": villager_rows,
		"blacksmith_upgrade_used": blacksmith_upgrade_used,
		"melee_damage_bonus": melee_damage_bonus,
		"city_buildings": city_building_rows,
		"city_integrity": city_integrity,
		"world_day_count": world_day_count,
		"village_discovered": village_discovered,
		"village_raid": village_raid.duplicate(true),
		"raid_units": raid_unit_rows,
		"raid_tower_timer": raid_tower_timer,
		"vehicle_state": _serialize_vehicle_state(),
	}
	var file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.WRITE)
	if file == null:
		status_message = "Não consegui abrir o arquivo de save."
		return
	file.store_string(JSON.stringify(payload))
	status_message = "Jogo salvo com seed %d." % world_seed


func _load_game() -> void:
	if market_open:
		_close_village_market("Mercado fechado ao carregar o save.")
	if not FileAccess.file_exists("user://pes_aifactory_save.json"):
		status_message = "Ainda não existe save. Use F6 para salvar."
		return
	var file := FileAccess.open("user://pes_aifactory_save.json", FileAccess.READ)
	if file == null:
		status_message = "Não consegui ler o arquivo de save."
		return
	var payload: Variant = JSON.parse_string(file.get_as_text())
	if not payload is Dictionary:
		status_message = "O arquivo de save não é válido."
		return
	var saved_version := int(payload.get("save_version", 0))
	orbital_survey_unlocked = saved_version >= 36 and bool(payload.get("orbital_survey_unlocked", false))
	orbital_map_active = false
	camera.zoom = normal_camera_zoom
	camera.position = Vector2.ZERO
	camera.position_smoothing_enabled = true
	world_seed = int(payload.get("seed", DEFAULT_SEED))
	_generate_world()
	if saved_version >= 35:
		var saved_foundations: Variant = payload.get("lava_foundations", [])
		if saved_foundations is Array:
			for row_variant in saved_foundations:
				if not row_variant is Dictionary:
					continue
				var row: Dictionary = row_variant
				var cell := Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
				if cell.x >= 0 and cell.y >= 0 and cell.x < WORLD_SIZE and cell.y < WORLD_SIZE and int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA:
					lava_foundations[cell] = true
	var generated_oil_resources: Dictionary = {}
	var generated_silicon_resources: Dictionary = {}
	var generated_aluminum_resources: Dictionary = {}
	var generated_periodic_resources: Dictionary = {}
	for cell_variant in resources.keys():
		var cell: Vector2i = cell_variant
		var resource_kind := str(resources[cell].get("kind", ""))
		if resource_kind == "crude_oil":
			generated_oil_resources[cell] = (resources[cell] as Dictionary).duplicate(true)
		elif resource_kind == "silicon_ore":
			generated_silicon_resources[cell] = (resources[cell] as Dictionary).duplicate(true)
		elif resource_kind == "aluminum_ore":
			generated_aluminum_resources[cell] = (resources[cell] as Dictionary).duplicate(true)
		elif periodic_element_by_id.has(resource_kind) and not LEGACY_ORE_KINDS.has(resource_kind):
			generated_periodic_resources[cell] = (resources[cell] as Dictionary).duplicate(true)
	if saved_version >= 5:
		world_clock = fposmod(float(payload.get("world_clock", 0.0)), VILLAGE_DAY_LENGTH)
		village_reputation = clampi(int(payload.get("village_reputation", 0)), -100, 100)
		blacksmith_upgrade_used = bool(payload.get("blacksmith_upgrade_used", false))
		melee_damage_bonus = clampi(int(payload.get("melee_damage_bonus", 0)), 0, 1)
		if blacksmith_upgrade_used:
			melee_damage_bonus = maxi(1, melee_damage_bonus)
		var saved_villagers: Variant = payload.get("villagers", [])
		if saved_villagers is Array:
			for row_variant in saved_villagers:
				if not row_variant is Dictionary:
					continue
				var row: Dictionary = row_variant
				var villager_id := str(row.get("id", ""))
				if villagers.has(villager_id):
					villagers[villager_id] = _deserialize_villager(row, villagers[villager_id], saved_version)
	if saved_version >= 6:
		city_integrity = clampi(int(payload.get("city_integrity", 100)), 1, 100)
		world_day_count = maxi(0, int(payload.get("world_day_count", 0)))
		village_discovered = bool(payload.get("village_discovered", false))
		village_raid = _deserialize_village_raid(payload.get("village_raid", {}), village_raid)
		raid_tower_timer = clampf(float(payload.get("raid_tower_timer", 0.0)), 0.0, 10.0)
		city_buildings.clear()
		var saved_city_buildings: Variant = payload.get("city_buildings", [])
		if saved_city_buildings is Array:
			for row_variant in saved_city_buildings:
				if not row_variant is Dictionary:
					continue
				var row: Dictionary = row_variant
				var kind := str(row.get("kind", ""))
				if not CITY_BUILDING_COSTS.has(kind):
					continue
				var cell := Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
				if cell.x >= 0 and cell.y >= 0 and cell.x < WORLD_SIZE and cell.y < WORLD_SIZE:
					city_buildings[cell] = {"kind": kind}
		raid_units.clear()
		var saved_raid_units: Variant = payload.get("raid_units", [])
		if saved_raid_units is Array:
			for row_variant in saved_raid_units:
				if not row_variant is Dictionary:
					continue
				var unit := _deserialize_raid_unit(row_variant)
				if not unit.is_empty() and int(unit.get("health", 0)) > 0:
					raid_units[str(unit["id"])] = unit
	if saved_version >= 7:
		vehicle_state = _deserialize_vehicle_state(payload.get("vehicle_state", {}))
	resources.clear()
	cave_resource_pillars.clear()
	for row_variant in payload.get("resources", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var cell := Vector2i(int(row.get("x", 0)), int(row.get("y", 0)))
		if saved_version < 12 and str(row.get("kind", "")) == "crude_oil":
			continue
		resources[cell] = {"kind": str(row.get("kind", "")), "remaining": int(row.get("remaining", 0)), "deposit_id": str(row.get("deposit_id", ""))}
	if saved_version < 12:
		for cell_variant in generated_oil_resources:
			if not resources.has(cell_variant):
				resources[cell_variant] = generated_oil_resources[cell_variant]
	var saved_building_cells: Dictionary = {}
	var saved_building_rows: Variant = payload.get("buildings", [])
	if saved_building_rows is Array:
		for building_variant in saved_building_rows:
			if building_variant is Dictionary:
				saved_building_cells[Vector2i(int(building_variant.get("x", -1)), int(building_variant.get("y", -1)))] = true
	if saved_version < 29:
		for cell_variant in generated_silicon_resources:
			var cell: Vector2i = cell_variant
			if resources.has(cell) or saved_building_cells.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
				continue
			resources[cell] = generated_silicon_resources[cell]
	if saved_version < 30:
		for cell_variant in generated_aluminum_resources:
			var cell: Vector2i = cell_variant
			if resources.has(cell) or saved_building_cells.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
				continue
			resources[cell] = generated_aluminum_resources[cell]
	if saved_version < 31:
		for cell_variant in generated_periodic_resources:
			var cell: Vector2i = cell_variant
			if resources.has(cell) or saved_building_cells.has(cell) or city_buildings.has(cell) or village_buildings.has(cell):
				continue
			resources[cell] = generated_periodic_resources[cell]
	_rebuild_cave_resource_pillars()
	buildings.clear()
	for row_variant in payload.get("buildings", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var cell := Vector2i(int(row.get("x", 0)), int(row.get("y", 0)))
		var saved_buffer: Variant = row.get("ore_buffer", {})
		var ore_buffer: Dictionary = {}
		if saved_buffer is Dictionary:
			ore_buffer = saved_buffer.duplicate(true)
		elif int(saved_buffer) > 0:
			# Save 0.1 used a single integer for the copper-only smelter queue.
			ore_buffer["copper_ore"] = int(saved_buffer)
		var kind := str(row.get("kind", ""))
		if saved_version < 12 and ["pumpjack", "fluid_pipe", "oil_tank", "refinery"].has(kind):
			continue
		if saved_version < 13 and ["power_generator", "power_pole"].has(kind):
			continue
		var crop_state := str(row.get("crop_state", "empty"))
		if not ["empty", "growing", "ripe"].has(crop_state):
			crop_state = "empty"
		var crop_timer := clampf(float(row.get("crop_timer", 0.0)), 0.0, FARM_CROP_GROW_SECONDS)
		if crop_state == "ripe" or (kind == "farm_plot" and crop_timer >= FARM_CROP_GROW_SECONDS):
			crop_state = "ripe"
			crop_timer = FARM_CROP_GROW_SECONDS
		elif crop_state == "empty":
			crop_timer = 0.0
		var fluid_cargo := str(row.get("fluid_cargo", ""))
		if kind != "fluid_pipe" or fluid_cargo != "crude_oil":
			fluid_cargo = ""
		var fluid_timer := clampf(float(row.get("fluid_timer", 0.0)), 0.0, FLUID_PIPE_SECONDS - 0.001) if not fluid_cargo.is_empty() else 0.0
		var tank_crude := clampi(int(row.get("crude_oil", 0)), 0, OIL_TANK_CAPACITY) if kind == "oil_tank" else 0
		var power_charge := clampi(int(row.get("power_charge", 0)), 0, POWER_GENERATOR_CHARGE_CAPACITY) if kind == "power_generator" else 0
		var power_timer := clampf(float(row.get("power_timer", 0.0)), 0.0, POWER_GENERATOR_SECONDS_PER_CHARGE - 0.001) if kind == "power_generator" else 0.0
		var wire_output := clampi(int(row.get("wire_output", 0)), 0, 2) if saved_version >= 14 and kind == "wire_mill" else 0
		var wire_output_kind := str(row.get("wire_output_kind", "")) if saved_version >= 33 and kind == "wire_mill" and wire_output > 0 else "copper_wire" if wire_output > 0 else ""
		if wire_output > 0 and not ["copper_wire", "nickel_wire"].has(wire_output_kind):
			wire_output_kind = "copper_wire"
		var input_buffer := _normalize_circuit_input_buffer(row.get("input_buffer", {})) if saved_version >= 15 and kind == "circuit_assembler" else {}
		var circuit_output := clampi(int(row.get("circuit_output", 0)), 0, 1) if saved_version >= 17 and kind == "circuit_assembler" else 0
		var splitter_next_output := clampi(int(row.get("splitter_next_output", 0)), 0, 1) if saved_version >= 18 and kind == "belt_splitter" else 0
		var splitter_filter_item := str(row.get("splitter_filter_item", "")) if saved_version >= 20 and kind == "belt_splitter" else ""
		if not STORAGE_ITEM_KINDS.has(splitter_filter_item):
			splitter_filter_item = ""
		var merger_next_input := clampi(int(row.get("merger_next_input", 0)), 0, 1) if saved_version >= 19 and kind == "belt_merger" else 0
		var merger_input_priority := clampi(int(row.get("merger_input_priority", 0)), 0, 2) if saved_version >= 21 and kind == "belt_merger" else 0
		var cross_horizontal_cargo := str(row.get("cross_horizontal_cargo", "")) if saved_version >= 22 and kind == "belt_crossing" else ""
		var cross_horizontal_direction := posmod(int(row.get("cross_horizontal_direction", 0)), DIRECTIONS.size()) if saved_version >= 22 and kind == "belt_crossing" else 0
		var cross_horizontal_next_input := clampi(int(row.get("cross_horizontal_next_input", 0)), 0, 1) if saved_version >= 22 and kind == "belt_crossing" else 0
		if not STORAGE_ITEM_KINDS.has(cross_horizontal_cargo) or not _is_crossing_flow_direction(cross_horizontal_direction, true):
			cross_horizontal_cargo = ""
		var cross_vertical_cargo := str(row.get("cross_vertical_cargo", "")) if saved_version >= 22 and kind == "belt_crossing" else ""
		var cross_vertical_direction := posmod(int(row.get("cross_vertical_direction", 0)), DIRECTIONS.size()) if saved_version >= 22 and kind == "belt_crossing" else 0
		var cross_vertical_next_input := clampi(int(row.get("cross_vertical_next_input", 0)), 0, 1) if saved_version >= 22 and kind == "belt_crossing" else 0
		if not STORAGE_ITEM_KINDS.has(cross_vertical_cargo) or not _is_crossing_flow_direction(cross_vertical_direction, false):
			cross_vertical_cargo = ""
		var stored_items := _normalize_storage_buffer(row.get("stored_items", {})) if saved_version >= 16 and kind == "storage_depot" else {}
		var storage_output_next_item := clampi(int(row.get("storage_output_next_item", 0)), 0, STORAGE_ITEM_KINDS.size() - 1) if saved_version >= 23 and kind == "storage_depot" else 0
		var storage_output_filter := str(row.get("storage_output_filter", "")) if saved_version >= 24 and kind == "storage_depot" else ""
		if not STORAGE_ITEM_KINDS.has(storage_output_filter):
			storage_output_filter = ""
		var smelter_recipe_mode := _normalize_smelter_recipe_mode(row.get("smelter_recipe_mode", "automatic")) if saved_version >= 26 and kind == "smelter" else "automatic"
		var building_timer := maxf(0.0, float(row.get("timer", 0.0)))
		if kind == "smelter":
			building_timer = clampf(building_timer, 0.0, 2.2)
		elif kind == "wire_mill":
			building_timer = clampf(building_timer, 0.0, WIRE_MILL_SECONDS)
		elif kind == "circuit_assembler":
			building_timer = clampf(building_timer, 0.0, CIRCUIT_ASSEMBLER_SECONDS) if _circuit_recipe_ready(input_buffer) else 0.0
		elif kind == "pumpjack":
			building_timer = clampf(building_timer, 0.0, PUMPJACK_SECONDS - 0.001)
		elif kind == "refinery":
			building_timer = clampf(building_timer, 0.0, REFINERY_SECONDS - 0.001)
		elif kind == "electric_drill":
			building_timer = clampf(building_timer, 0.0, ELECTRIC_DRILL_SECONDS - 0.001)
		elif kind == "fluid_pipe" or kind == "oil_tank":
			building_timer = 0.0
		buildings[cell] = {"kind": kind, "direction": posmod(int(row.get("direction", 0)), DIRECTIONS.size()), "cargo": str(row.get("cargo", "")), "wire_output": wire_output, "wire_output_kind": wire_output_kind, "input_buffer": input_buffer, "circuit_output": circuit_output, "splitter_next_output": splitter_next_output, "splitter_filter_item": splitter_filter_item, "merger_next_input": merger_next_input, "merger_input_priority": merger_input_priority, "cross_horizontal_cargo": cross_horizontal_cargo, "cross_horizontal_direction": cross_horizontal_direction, "cross_horizontal_next_input": cross_horizontal_next_input, "cross_vertical_cargo": cross_vertical_cargo, "cross_vertical_direction": cross_vertical_direction, "cross_vertical_next_input": cross_vertical_next_input, "stored_items": stored_items, "storage_output_next_item": storage_output_next_item, "storage_output_filter": storage_output_filter, "ore_buffer": ore_buffer, "smelter_recipe_mode": smelter_recipe_mode, "timer": building_timer, "crop_state": crop_state, "crop_timer": crop_timer, "fluid_cargo": fluid_cargo, "fluid_timer": fluid_timer, "crude_oil": tank_crude, "power_charge": power_charge, "power_timer": power_timer}
	for cell in buildings:
		if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA:
			lava_foundations[cell] = true
	for cell in city_buildings:
		if int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA:
			lava_foundations[cell] = true
	if bool(vehicle_state.get("exists", false)):
		var rover_cell := _world_to_cell(Vector2(vehicle_state.get("position", Vector2.ZERO)))
		if int(terrain.get(rover_cell, TERRAIN_WATER)) == TERRAIN_LAVA:
			lava_foundations[rover_cell] = true
	var saved_player_position: Variant = payload.get("player", [])
	if saved_player_position is Array and saved_player_position.size() >= 2:
		var saved_player_cell := _world_to_cell(Vector2(float(saved_player_position[0]), float(saved_player_position[1])))
		if int(terrain.get(saved_player_cell, TERRAIN_WATER)) == TERRAIN_LAVA:
			lava_foundations[saved_player_cell] = true
	_validate_villager_job_assignments()
	var loaded_inventory: Variant = payload.get("inventory", {})
	if loaded_inventory is Dictionary:
		inventory = loaded_inventory.duplicate(true)
		for item in ["wood", "stone", "copper_ore", "carbon_ore", "iron_ore", "silicon_ore", "aluminum_ore", "copper_plate", "iron_plate", "steel_plate", "silicon_wafer", "aluminum_plate", "copper_wire", "nickel_wire", "circuit", "bio_capsule", "bond_charm", "bond_tonic", "crop_seed", "field_food", "credits", "crude_oil", "refined_fuel", "nichrome_bar", "bronze_bar"]:
			if not inventory.has(item):
				inventory[item] = 1 if item == "crop_seed" else 0
		for element in periodic_elements:
			var element_item_id := str(element.get("item_id", ""))
			var element_product_id := str(element.get("product_id", ""))
			if not inventory.has(element_item_id):
				inventory[element_item_id] = 0
			if not inventory.has(element_product_id):
				inventory[element_product_id] = 0
		inventory["credits"] = maxi(0, int(inventory.get("credits", 0)))
		inventory["crude_oil"] = maxi(0, int(inventory.get("crude_oil", 0)))
		inventory["refined_fuel"] = maxi(0, int(inventory.get("refined_fuel", 0)))
	discovered_elements.clear()
	var saved_element_discoveries: Variant = payload.get("element_discoveries", [])
	if saved_version >= 31 and saved_element_discoveries is Array:
		for item_id_variant in saved_element_discoveries:
			var item_id := str(item_id_variant)
			if periodic_element_by_id.has(item_id):
				discovered_elements[item_id] = true
	for element in periodic_elements:
		var discovered_item_id := str(element.get("item_id", ""))
		if int(inventory.get(discovered_item_id, 0)) > 0:
			discovered_elements[discovered_item_id] = true
	rail_train = _deserialize_rail_train(payload.get("rail_train", {})) if saved_version >= 27 else _default_rail_train_state()
	creature_catalog.clear()
	var saved_catalog: Variant = payload.get("creature_catalog", [])
	if saved_catalog is Array:
		for row_variant in saved_catalog:
			if row_variant is Dictionary:
				var companion := _deserialize_companion(row_variant)
				if not companion.is_empty():
					creature_catalog.append(companion)
	if payload.has("wild_creatures") and payload["wild_creatures"] is Array:
		wild_creatures.clear()
		for row_variant in payload["wild_creatures"]:
			if row_variant is Dictionary:
				var wild_creature := _deserialize_wild_creature(row_variant)
				if not wild_creature.is_empty():
					wild_creatures[str(wild_creature["id"])] = wild_creature
	selected_companion_id = str(payload.get("selected_companion_id", ""))
	if _companion_index(selected_companion_id) < 0 and not creature_catalog.is_empty():
		selected_companion_id = str(creature_catalog[0].get("id", ""))
	creature_battle = _deserialize_creature_battle(payload.get("creature_battle", {}))
	current_layer = "cave" if str(payload.get("layer", "surface")) == "cave" else "surface"
	var saved_position: Variant = payload.get("player", [player.position.x, player.position.y])
	if saved_position is Array and saved_position.size() >= 2:
		player.position = Vector2(float(saved_position[0]), float(saved_position[1]))
	if _vehicle_is_mounted():
		if current_layer == "surface":
			vehicle_state["position"] = player.global_position
		else:
			vehicle_state["mounted"] = false
	player_hp = clampi(int(payload.get("player_hp", PLAYER_MAX_HP)), 1, PLAYER_MAX_HP)
	boss_hp = clampi(int(payload.get("boss_hp", BOSS_MAX_HP)), 0, BOSS_MAX_HP)
	boss_defeated = bool(payload.get("boss_defeated", boss_hp <= 0))
	if boss_defeated:
		boss_hp = 0
		boss_state = "defeated"
		weapon_skill_level = maxi(2, int(payload.get("weapon_skill_level", 1)))
	else:
		if boss_hp <= 0:
			boss_hp = BOSS_MAX_HP
		boss_state = "idle"
		weapon_skill_level = clampi(int(payload.get("weapon_skill_level", 1)), 1, 2)
	boss_pattern_index = maxi(0, int(payload.get("boss_pattern_index", 0)))
	boss_state_timer = 0.0
	player_hurt_timer = 0.0
	attack_cooldown = 0.0
	weapon_skill_cooldown = 0.0
	goal_complete = _has_advanced_drill()
	status_message = "Save carregado. Seed %d restaurada." % world_seed
	_advance_power_grid(0.0)
	queue_redraw()


func _create_hud() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 5
	add_child(canvas)
	var panel := Panel.new()
	hud_panel = panel
	panel.position = Vector2(16.0, 16.0)
	panel.size = Vector2(660.0, 340.0)
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.055, 0.075, 0.085, 0.92)
	panel_style.border_color = Color("899b89")
	panel_style.set_border_width_all(1)
	panel_style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", panel_style)
	canvas.add_child(panel)
	hud_label = Label.new()
	hud_label.position = Vector2(14.0, 10.0)
	hud_label.size = Vector2(630.0, 320.0)
	hud_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud_label.add_theme_color_override("font_color", Color("f2f0df"))
	hud_label.add_theme_font_size_override("font_size", 14)
	panel.add_child(hud_label)
	raid_alarm_player = AudioStreamPlayer.new()
	raid_alarm_player.name = "VillageRaidAlarm"
	raid_alarm_player.stream = load("res://assets/audio/village_raid_alert.wav")
	raid_alarm_player.volume_db = -13.0
	add_child(raid_alarm_player)


func _wildlife_hud_text() -> String:
	var companion_index := _companion_index(selected_companion_id)
	var companion_text := "sem companheiro"
	if companion_index >= 0:
		var companion: Dictionary = creature_catalog[companion_index]
		var ability_text := str(companion.get("ability_name", "habilidade")) if bool(companion.get("ability_unlocked", false)) else "habilidade no vínculo %d" % CREATURE_BOND_SKILL_THRESHOLD
		var form_text := " · forma evoluída" if int(companion.get("evolution_stage", 0)) > 0 else ""
		var charm_text := " · amuleto" if bool(companion.get("bond_charm_equipped", false)) else ""
		companion_text = "%s · %s Nv.%d · vínculo %d · %s · vida %d/%d%s%s" % [str(companion.get("name", "criatura")), _creature_affinity(str(companion.get("template", "grazer"))).capitalize(), _creature_level(companion), int(companion.get("bond_xp", 0)), ability_text, int(companion.get("health", 0)), int(companion.get("max_health", 1)), form_text, charm_text]
	var support_text := "%d amuletos · %d tônicos" % [int(inventory.get("bond_charm", 0)), int(inventory.get("bond_tonic", 0))]
	if creature_battle.get("active", false):
		var battle_wild: Dictionary = wild_creatures.get(str(creature_battle.get("wild_id", "")), {})
		var battle_companion_index := _companion_index(str(creature_battle.get("companion_id", "")))
		var battle_companion: Dictionary = creature_catalog[battle_companion_index] if battle_companion_index >= 0 else {}
		var battle_companion_name := str(battle_companion.get("name", "companheiro"))
		var battle_companion_affinity := _creature_affinity(str(battle_companion.get("template", "grazer"))).capitalize()
		var battle_wild_affinity := _creature_affinity(str(battle_wild.get("template", "grazer"))).capitalize()
		var cooldown := float(creature_battle.get("tonic_cooldown", 0.0))
		var cooldown_text := "recarga %.1f s" % cooldown if cooldown > 0.0 else "H disponível"
		return "\nFauna %d · catálogo %d · bio-selos %d\nBatalha: %s (%s) %d HP × %s (%s) %d HP\nCompanheiro: %s\nSuporte: %s · %s" % [wild_creatures.size(), creature_catalog.size(), int(inventory.get("bio_capsule", 0)), battle_companion_name, battle_companion_affinity, int(creature_battle.get("companion_hp", 0)), str(battle_wild.get("name", "predador")), battle_wild_affinity, int(creature_battle.get("wild_hp", 0)), companion_text, support_text, cooldown_text]
	var nearby_id := _closest_wild_creature(player.global_position, TILE_SIZE * 2.2, "", "")
	var nearby_text := "nenhuma por perto"
	if not nearby_id.is_empty():
		var nearby: Dictionary = wild_creatures[nearby_id]
		nearby_text = "%s · %d/%d HP · %s" % [str(nearby.get("name", "criatura")), int(nearby.get("health", 0)), int(nearby.get("max_health", 1)), str(nearby.get("state", "roaming"))]
	return "\nFauna %d · catálogo %d · bio-selos %d\nCompanheiro: %s\nCriatura próxima: %s\nSuporte: %s · J amuleto · U equipar · Y tônico" % [wild_creatures.size(), creature_catalog.size(), int(inventory.get("bio_capsule", 0)), companion_text, nearby_text, support_text]


func _village_hud_text() -> String:
	var phase := _village_phase_for_clock(world_clock)
	var phase_name := "em casa"
	match phase:
		"work":
			phase_name = "trabalho"
		"gathering":
			phase_name = "encontro"
	var hour := floori(fposmod(world_clock, VILLAGE_DAY_LENGTH) / VILLAGE_DAY_LENGTH * 24.0)
	var village_delta := _cell_center(village_center) - player.global_position
	var distance_tiles := roundi(village_delta.length() / TILE_SIZE)
	var locator_text := "ao seu redor"
	if distance_tiles > 4:
		if absf(village_delta.x) > absf(village_delta.y):
			locator_text = "a %d tiles a %s" % [distance_tiles, "leste" if village_delta.x > 0.0 else "oeste"]
		else:
			locator_text = "a %d tiles ao %s" % [distance_tiles, "sul" if village_delta.y > 0.0 else "norte"]
	var nearby_id := _nearest_villager(player.global_position, TILE_SIZE * 2.1)
	var nearby_text := "Nenhum morador próximo"
	if not nearby_id.is_empty():
		var villager: Dictionary = villagers[nearby_id]
		var request_text := "pedido concluído"
		match str(villager.get("request_state", "available")):
			"available":
				request_text = "E para conhecer o pedido"
			"accepted":
				request_text = "precisa de %d %s" % [int(villager.get("request_quantity", 1)), _item_name(str(villager.get("request_item", "")))]
			"abandoned":
				request_text = "pedido perdido"
		var relation_state := "hostil" if bool(villager.get("hostile", false)) else "relação %d" % int(villager.get("relationship", 0))
		nearby_text = "%s (%s) · %s · %s · %s" % [str(villager.get("name", "Morador")), str(villager.get("species_name", "Espécie desconhecida")), _villager_role_name(str(villager.get("role", ""))), relation_state, request_text]
	var service_text := "ferreiro: melhoria usada" if blacksmith_upgrade_used else "ferreiro: +1 dano por 2 placas Fe"
	var blacksmith_job_text := "Ferreiro sem contrato · P contratar"
	var blacksmith: Dictionary = villagers.get(blacksmith_id, {})
	if not blacksmith.is_empty():
		var job_cell: Vector2i = blacksmith.get("job_building_cell", Vector2i(-1, -1))
		if job_cell.x >= 0 and job_cell.y >= 0:
			var active_worker := not _active_smelter_worker(job_cell).is_empty()
			var job_state := "bônus +50% ativo" if active_worker else "bônus pausado fora do posto/horário"
			blacksmith_job_text = "%s · fundidora: %s" % [str(blacksmith.get("name", "Ferreiro")), job_state]
		else:
			blacksmith_job_text = "%s · P contratar após concluir o pedido" % str(blacksmith.get("name", "Ferreiro"))
	var farmer_job_text := "Nenhum fazendeiro na vila"
	for villager_variant in villagers.values():
		var farmer: Dictionary = villager_variant
		if str(farmer.get("role", "")) != "farmer":
			continue
		var farm_cell: Vector2i = farmer.get("job_building_cell", Vector2i(-1, -1))
		if farm_cell.x >= 0 and farm_cell.y >= 0:
			var is_working := not _active_farm_worker(farm_cell).is_empty()
			var farm_state := "cuidando do canteiro" if is_working else "aguardando expediente/posto"
			farmer_job_text = "%s · %s" % [str(farmer.get("name", "Fazendeiro")), farm_state]
		else:
			farmer_job_text = "%s · P contratar após concluir o pedido" % str(farmer.get("name", "Fazendeiro"))
		break
	var wall_count := _city_building_count("wall")
	var tower_count := _city_building_count("watchtower")
	var raid_state := str(village_raid.get("state", "locked"))
	var raid_text := "Sem invasão ativa."
	match raid_state:
		"locked":
			if not boss_defeated and _village_raid_distance_tiles() <= VILLAGE_RAID_RADIUS_TILES:
				raid_text = "Dungeon %s pode atacar após o dia 1 e a descoberta da vila." % dungeon_id
			elif boss_defeated:
				raid_text = "Dungeon %s neutralizada; sem invasão." % dungeon_id
			else:
				raid_text = "Dungeon distante; esta vila não está ameaçada."
		"warning":
			raid_text = "ALERTA de %s ao %s · invasão em %.0f s!" % [dungeon_id, _raid_direction_text(), ceil(float(village_raid.get("warning_timer", 0.0)))]
		"active":
			raid_text = "Invasão ativa de %s · invasores %d · enfrente-os." % [dungeon_id, raid_units.size()]
		"repelled":
			raid_text = "Invasão de %s repelida." % dungeon_id
		"reached_town":
			raid_text = "Grupo de %s alcançou a vila; integridade reduzida." % dungeon_id
	return "\n%s · dia %d, %02d:00 · %s · reputação %d · %s\n%s · vila %s\nVila %d/100 · defesa %d · muralhas %d · torres %d\n%s\n%s\n%s\nE conversar/entregar · K intimidar · P trabalho" % [village_name, world_day_count, hour, phase_name, village_reputation, service_text, nearby_text, locator_text, city_integrity, _village_defense_rating(), wall_count, tower_count, raid_text, blacksmith_job_text, farmer_job_text]


func _vehicle_hud_text() -> String:
	if not bool(vehicle_state.get("exists", false)):
		return "\nRastreador: ausente · construir com 7"
	var state_text := "montado" if _vehicle_is_mounted() else "estacionado"
	var fuel := int(vehicle_state.get("fuel", 0))
	var fuel_text := "tanque vazio · E abastecer: C %d / R %d" % [int(inventory.get("carbon_ore", 0)), int(inventory.get("refined_fuel", 0))] if fuel <= 0 else "%d/%d energia · C %d / R %d · próximo consumo em %.0f s" % [fuel, VEHICLE_FUEL_CAPACITY, int(inventory.get("carbon_ore", 0)), int(inventory.get("refined_fuel", 0)), maxf(0.0, VEHICLE_FUEL_SECONDS - float(vehicle_state.get("fuel_timer", 0.0)))]
	return "\nRastreador %s · %s" % [state_text, fuel_text]


func _farm_plot_hud_text() -> String:
	var status := "nenhum canteiro próximo"
	var cell := _nearest_farm_plot(player.global_position, TILE_SIZE * 1.6)
	if cell.x >= 0:
		var building: Dictionary = buildings[cell]
		match str(building.get("crop_state", "empty")):
			"growing":
				var remaining := maxi(0, ceili(FARM_CROP_GROW_SECONDS - float(building.get("crop_timer", 0.0))))
				status = "crescendo · %d s · E consultar" % remaining
			"ripe":
				status = "maduro · E colher"
			_:
				status = "vazio · E plantar"
	return "\nVida %d/%d · sementes %d · frutas solares %d\nCanteiro próximo: %s" % [player_hp, PLAYER_MAX_HP, int(inventory.get("crop_seed", 0)), int(inventory.get("field_food", 0)), status]


func _refresh_hud() -> void:
	if hud_label == null:
		return
	if element_catalog_open:
		hud_panel.size = Vector2(660.0, 340.0)
		hud_label.size = Vector2(630.0, 320.0)
		hud_label.text = _element_catalog_hud_text()
		return
	if market_open:
		hud_panel.size = Vector2(460.0, 300.0)
		hud_label.size = Vector2(430.0, 280.0)
		hud_label.text = _market_hud_text()
		return
	var selected_text := "nenhuma"
	if not selected_building.is_empty():
		selected_text = "%s (%s)" % [_building_name(selected_building), _cost_text(_building_cost(selected_building))]
	var goal_text := "Produza um circuito e uma chapa de aço para instalar a mineradora avançada."
	if goal_complete:
		goal_text = "Objetivo completo: a mineradora avançada está instalada."
	var movement_controls := "WASD mover · Mouse mirar · E colher · F caverna"
	var action_controls := "1 mineradora · 2 esteira · Shift+2 rápida · 3 fundidora · Shift+3 cruzamento · 4 avançada · F5 elétrica · F8 estiradora · F9 montadora · F10 depósito · R orientar antes de construir · Q fio · C circuito"
	var combat_text := ""
	if current_layer == "cave":
		movement_controls = "WASD mover · Mouse mirar · F voltar à superfície"
		action_controls = "Espaço/clique atacar · Shift esquivar · X habilidade · N comer"
		var boss_text := "vencido · saída aberta" if boss_defeated else "%d/%d HP" % [boss_hp, BOSS_MAX_HP]
		var skill_text := "%.1f s" % weapon_skill_cooldown if weapon_skill_cooldown > 0.0 else "pronta"
		combat_text = "\nVida %d/%d · Guardião %s · Arco Nv.%d: %s" % [player_hp, PLAYER_MAX_HP, boss_text, weapon_skill_level, skill_text]
		goal_text = "Vença o guardião para melhorar o arco e abrir a saída."
		if boss_defeated:
			goal_text = "Guardião vencido: saída aberta; habilidade melhorada."
		hud_panel.size = Vector2(660.0, 340.0)
		hud_label.size = Vector2(630.0, 320.0)
	else:
		movement_controls = "WASD mover · Mouse mirar · E interagir/colher · F caverna"
		action_controls += "\nF11 distribuidor de correias"
		action_controls += "\nE perto do distribuidor: definir/limpar filtro"
		action_controls += "\nF12 combinador de correias"
		action_controls += "\nE perto do combinador: alternar/priorizar entradas"
		action_controls += "\nE perto da fundidora: AUTO → Cu → Fe → AÇO → Si → Al → NiCr → BR"
		action_controls += "\n5 muralha · 6 torre · clique construir · direito desmontar"
		action_controls += "\n7 rastreador · V montar/estacionar · E abastecer"
		action_controls += "\n8 canteiro · N comer fruta solar"
		action_controls += "\n9 bomba · 0 tubo · F1 tanque · F2 refinaria · R direção"
		action_controls += "\nF3 gerador · F4 poste · Shift+4 aquecedor · Shift+F5 base orbital · E abastecer"
		action_controls += "\nDepósito: seta + esteira exporta · M filtra · E recolhe tudo"
		action_controls += "\nTrem: Shift+5 trilho · Shift+6 locomotiva · E abastece perto"
		action_controls += "\nF5 perfuradora elétrica · Shift+0 fundação refratária · Z mapa após satélite"
		action_controls += "\nT bio-selo · G capturar · B batalha · Tab companheiro · K intimidar · atacar"
		action_controls += "\nJ amuleto · U equipar · Y tônico · H usar em batalha"
		action_controls += "\nP contratar/dispensar · O mercado · I catálogo periódico"
		combat_text = _wildlife_hud_text() + _village_hud_text() + _vehicle_hud_text() + _farm_plot_hud_text() + _power_grid_hud_text() + _fuel_logistics_hud_text() + "\n" + _rail_train_hud_text()
		hud_panel.size = Vector2(660.0, 744.0)
		hud_label.size = Vector2(630.0, 724.0)
	var raw_items := "Cu %d · C %d · Fe %d · Si %d · Al %d · petróleo %d" % [int(inventory.get("copper_ore", 0)), int(inventory.get("carbon_ore", 0)), int(inventory.get("iron_ore", 0)), int(inventory.get("silicon_ore", 0)), int(inventory.get("aluminum_ore", 0)), int(inventory.get("crude_oil", 0))]
	var processed_items := "bronze %d · placa Cu %d · placa Fe %d · aço %d · wafer Si %d · placa Al %d · fio Cu %d · fio Ni %d · circuito %d · combustível %d" % [int(inventory.get("bronze_bar", 0)), int(inventory.get("copper_plate", 0)), int(inventory.get("iron_plate", 0)), int(inventory.get("steel_plate", 0)), int(inventory.get("silicon_wafer", 0)), int(inventory.get("aluminum_plate", 0)), int(inventory.get("copper_wire", 0)), int(inventory.get("nickel_wire", 0)), int(inventory.get("circuit", 0)), int(inventory.get("refined_fuel", 0))]
	var biome_text := "Bioma: %s" % _biome_name_at_cell(_world_to_cell(player.global_position))
	hud_label.text = "PES_AIFactory | Primeiro planeta 0.46\nSeed %d · %s · %s\n%s\n%s%s\nClique construir · direito desmontar · F6 salvar · F7 carregar · Esc cancelar\nMadeira %d · pedra %d · créditos %d · minério: %s\nProcessados: %s · bio-selos %d\nProdução: %s\nFluidos: %s\nFábrica: %s\nConstrução: %s\n%s" % [world_seed, _layer_name(), biome_text, movement_controls, action_controls, combat_text, int(inventory.get("wood", 0)), int(inventory.get("stone", 0)), int(inventory.get("credits", 0)), raw_items, processed_items, int(inventory.get("bio_capsule", 0)), _factory_status(), _fluid_factory_status(), selected_text, goal_text, status_message]


func _fluid_factory_status() -> String:
	var pump_count := 0
	var pipe_count := 0
	var loaded_pipe_count := 0
	var tank_count := 0
	var stored_crude := 0
	var refinery_count := 0
	for building_variant in buildings.values():
		var building: Dictionary = building_variant
		match str(building.get("kind", "")):
			"pumpjack":
				pump_count += 1
			"fluid_pipe":
				pipe_count += 1
				if not str(building.get("fluid_cargo", "")).is_empty():
					loaded_pipe_count += 1
			"oil_tank":
				tank_count += 1
				stored_crude += clampi(int(building.get("crude_oil", 0)), 0, OIL_TANK_CAPACITY)
			"refinery":
				refinery_count += 1
	if pump_count + pipe_count + tank_count + refinery_count == 0:
		return "bomba 9 · tubo 0 · tanque F1 · refinaria F2"
	return "bombas %d · tubos %d (%d carregados) · tanques %d · petróleo %d/%d · refinarias %d" % [pump_count, pipe_count, loaded_pipe_count, tank_count, stored_crude, tank_count * OIL_TANK_CAPACITY, refinery_count]


func _world_to_cell(world_position: Vector2) -> Vector2i:
	return Vector2i(floori(world_position.x / TILE_SIZE), floori(world_position.y / TILE_SIZE))


func _cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell) * TILE_SIZE + Vector2(TILE_SIZE * 0.5, TILE_SIZE * 0.5)


func _layer_name() -> String:
	return "Superfície" if current_layer == "surface" else "Caverna"


func _village_raid_distance_tiles() -> float:
	return _cell_center(village_center).distance_to(_cell_center(dungeon_center)) / TILE_SIZE


func _raid_direction_text() -> String:
	var toward_dungeon := _cell_center(dungeon_center) - _cell_center(village_center)
	if absf(toward_dungeon.x) > absf(toward_dungeon.y):
		return "leste" if toward_dungeon.x > 0.0 else "oeste"
	return "sul" if toward_dungeon.y > 0.0 else "norte"


func _building_cost(kind: String) -> Dictionary:
	if CITY_BUILDING_COSTS.has(kind):
		return CITY_BUILDING_COSTS[kind]
	if VEHICLE_COSTS.has(kind):
		return VEHICLE_COSTS[kind]
	return BUILDING_COSTS.get(kind, {})


func _villager_role_name(role: String) -> String:
	match role:
		"farmer":
			return "agricultora"
		"blacksmith":
			return "ferreiro"
		"trader":
			return "comerciante"
		"scout":
			return "explorador"
	return "morador"


func _building_name(kind: String) -> String:
	match kind:
		"wall":
			return "Muralha"
		"watchtower":
			return "Torre de vigia"
		"rover":
			return "Rastreador"
		"drill":
			return "Mineradora"
		"advanced_drill":
			return "Mineradora avançada"
		"electric_drill":
			return "Perfuradora elétrica"
		"heater":
			return "Aquecedor"
		"orbital_launch_pad":
			return "Base orbital"
		"lava_foundation":
			return "Fundação refratária"
		"belt":
			return "Esteira"
		"fast_belt":
			return "Esteira rápida"
		"smelter":
			return "Fundidora"
		"wire_mill":
			return "Estiradora de fio"
		"circuit_assembler":
			return "Montadora de circuitos"
		"belt_splitter":
			return "Distribuidor de correias"
		"belt_merger":
			return "Combinador de correias"
		"belt_crossing":
			return "Cruzamento de esteiras"
		"rail_track":
			return "Trilho"
		"rail_locomotive":
			return "Locomotiva de carga"
		"storage_depot":
			return "Depósito de carga"
		"farm_plot":
			return "Canteiro"
		"pumpjack":
			return "Bomba extratora"
		"fluid_pipe":
			return "Tubo de fluido"
		"oil_tank":
			return "Tanque de petróleo"
		"refinery":
			return "Refinaria"
		"power_generator":
			return "Gerador"
		"power_pole":
			return "Poste elétrico"
	return kind


func _item_name(kind: String) -> String:
	match kind:
		"wood":
			return "madeira"
		"stone":
			return "pedra"
		"copper_ore":
			return "minério de cobre"
		"carbon_ore":
			return "minério de carbono"
		"iron_ore":
			return "minério de ferro"
		"silicon_ore":
			return "minério de silício"
		"aluminum_ore":
			return "minério de alumínio"
		"crude_oil":
			return "petróleo bruto"
		"refined_fuel":
			return "combustível refinado"
		"copper_plate":
			return "placa de cobre"
		"iron_plate":
			return "placa de ferro"
		"steel_plate":
			return "chapa de aço"
		"silicon_wafer":
			return "wafer de silício"
		"aluminum_plate":
			return "placa de alumínio"
		"nichrome_bar":
			return "barra de nicromo"
		"bronze_bar":
			return "barra de bronze"
		"copper_wire":
			return "fio de cobre"
		"nickel_wire":
			return "fio de níquel"
		"circuit":
			return "circuito"
		"crop_seed":
			return "semente de cultivo"
		"field_food":
			return "comida de campo"
		"bio_capsule":
			return "bio-selo"
	var element: Dictionary = _element_info_for_item(kind)
	if not element.is_empty():
		var element_name := str(element.get("name", "elemento")).to_lower()
		if periodic_element_by_product_id.has(kind):
			return "barra de %s" % element_name
		return "recurso bruto de %s" % element_name
	return kind


func _direction_name(index: int) -> String:
	match index:
		0:
			return "direita"
		1:
			return "baixo"
		2:
			return "esquerda"
		_:
			return "cima"


func _cost_text(cost: Dictionary) -> String:
	var parts: Array[String] = []
	for item in cost:
		parts.append("%d %s" % [int(cost[item]), _item_name(str(item))])
	return ", ".join(parts)
