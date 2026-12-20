extends "res://scripts/game_api.gd"

const PixelArt = preload("res://scripts/pixel_art.gd")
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
const URANIUM_INGOT_ID: String = "element_092_u_ingot"
const SMELTER_RECIPE_MODES: Array[String] = ["automatic", "copper_plate", "iron_plate", "steel_plate", "silicon_wafer", "aluminum_plate", "nichrome_bar", "bronze_bar", "spectrum_analysis", "periodic_refining"]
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
	"settlement_beacon": {"wood": 8, "stone": 6, "iron_plate": 2},
	"residential_house": {"wood": 8, "stone": 4},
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
const BASE_STORAGE_ITEM_KINDS: Array = ["wood", "stone", "copper_ore", "carbon_ore", "iron_ore", "copper_plate", "iron_plate", "copper_wire", "circuit", "bio_capsule", "bond_charm", "bond_tonic", "crop_seed", "field_food", "credits", "crude_oil", "refined_fuel", "steel_plate", "silicon_ore", "silicon_wafer", "aluminum_ore", "aluminum_plate", "stone_pickaxe", "stone_sword", "stone_hammer", "belt", "field_boots", "guard_brooch", "copper_cap", "iron_helmet", "copper_cuirass", "iron_vest", "copper_greaves", "iron_greaves", "impulse_charm", "runner_charm", "prospector_charm", "spectral_data", "structural_alloy", "isotope_cell", "resonance_lattice"]
const REFINED_FUEL_VALUE: int = 3
const RAIL_TRAIN_CAPACITY: int = 8
const RAIL_TRAIN_FUEL_CAPACITY: int = 4
const RAIL_TRAIN_TRANSFER_SECONDS: float = BELT_SECONDS
const RAIL_TRAIN_MOVE_SECONDS: float = BELT_SECONDS
const POWER_GENERATOR_CAPACITY: int = 2
const POWER_GENERATOR_CHARGE_CAPACITY: int = 6
const URANIUM_FUEL_VALUE: int = 6
const POWER_GENERATOR_SECONDS_PER_CHARGE: float = 60.0
const POWER_POLE_RANGE: int = 4
const POWER_CONSUMER_RANGE: int = 2
const HEATER_RANGE: int = 4
const FACTORY_MINIMUM_TEMPERATURE: float = 0.28
const FACTORY_MAXIMUM_TEMPERATURE: float = 0.82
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
	"cooler": {"aluminum_plate": 2, "steel_plate": 1, "circuit": 1},
	"orbital_launch_pad": {"steel_plate": 6, "circuit": 3, "aluminum_plate": 2},
	"lava_foundation": {"steel_plate": 2, "nichrome_bar": 1},
	"belt": {"belt": 1},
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
var ship_modules: Dictionary = {}
var ship_finishes: Dictionary = {}
var ship_fuel: int = 0
var ship_orbital: bool = false
var shipyard_open: bool = false
var shipyard_deck: String = "logic"
var shipyard_selected_module: String = "core"
var shipyard_selected_finish: int = 0
var ship_workshop_ui: CanvasLayer
var ship_current_body_id: String = "home_orbit"
var ship_visited_bodies: Dictionary = {"home_orbit": true}
var ship_route_selected_body_id: String = "home_orbit"
var ship_routes_open: bool = false
var ship_route_ui: CanvasLayer
var ship_cargo_inspection_log: Array[Dictionary] = []
var orbital_outpost_open: bool = false
var orbital_outpost_ui: CanvasLayer
var orbital_outpost_state: Dictionary = {}

var world_seed: int = DEFAULT_SEED
var spawn_cell: Vector2i = Vector2i(40, 40)
var cave_entrance: Vector2i = Vector2i(42, 40)
var current_layer: String = "surface"
var selected_building: String = ""
var direction_index: int = 0
var goal_complete: bool = false
var status_message: String = "Colha madeira e pedra, fabrique ferramentas e monte sua primeira esteira."

var terrain: Dictionary = {}
var biomes: Dictionary = {}
var biome_temperature_by_cell: Dictionary = {}
var biome_moisture_by_cell: Dictionary = {}
var biome_blend_by_cell: Dictionary = {}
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
	"wood": 0, "stone": 0,
	"copper_ore": 0, "carbon_ore": 0, "iron_ore": 0, "silicon_ore": 0, "aluminum_ore": 0,
	"copper_plate": 0, "iron_plate": 0, "steel_plate": 0, "copper_wire": 0, "circuit": 0,
	"silicon_wafer": 0, "aluminum_plate": 0,
	"bio_capsule": 0,
	"stone_pickaxe": 0, "stone_sword": 0, "stone_hammer": 0,
	"belt": 0,
	"bond_charm": 0, "bond_tonic": 0, "field_boots": 0, "guard_brooch": 0,
	"copper_cap": 0, "iron_helmet": 0, "copper_cuirass": 0, "iron_vest": 0,
	"copper_greaves": 0, "iron_greaves": 0, "impulse_charm": 0, "runner_charm": 0, "prospector_charm": 0,
	"crop_seed": 0, "field_food": 0, "credits": 0,
	"crude_oil": 0, "refined_fuel": 0,
	"nichrome_bar": 0,
	"nickel_wire": 0,
	"bronze_bar": 0,
	"spectral_data": 0,
	"structural_alloy": 0, "isotope_cell": 0, "resonance_lattice": 0,
}
var inventory_layout: Array = []
var player_equipment: Dictionary = {"head": "", "chest": "", "legs": "", "accessory_1": "", "accessory_2": "", "accessory_3": ""}
var selected_hotbar_index: int = 0
var world_impact_timers: Dictionary = {}
var boss_hit_timer: float = 0.0
var market_open: bool = false
var market_side: String = "buy"
var market_selection: int = 0
var power_consumer_states: Dictionary = {}
var power_grid_status: Dictionary = {"capacity": 0, "demand": 0, "powered": 0, "unpowered": 0, "unconnected": 0}
var hud_label: Label
var hud_panel: Panel
var game_ui: CanvasLayer
var debug_hud_open: bool = false
var pvp_session: Node
var pvp_session_open: bool = false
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
var city_arrival_sequence: int = 0
var city_last_arrival_day: int = -1
var village_paths: Dictionary = {}
var villagers: Dictionary = {}
var village_reputation: int = 0
var scout_rumor_state: String = "available"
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
