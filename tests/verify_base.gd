extends "res://tests/verify_api.gd"

const MAIN_SCENE: PackedScene = preload("res://scenes/main.tscn")
const PixelArt = preload("res://scripts/pixel_art.gd")
const SAVE_PATH: String = "user://pes_aifactory_save.json"
const TILE_SIZE: float = 32.0
const TERRAIN_LAVA: int = 3
const BIOME_FROZEN: String = "frozen"
const BELT_SECONDS: float = 0.65
const BOSS_MAX_HP: int = 8
const CREATURE_BOND_SKILL_THRESHOLD: int = 2
const CURRENT_SAVE_VERSION: int = 58
var check_context: Dictionary = {}
