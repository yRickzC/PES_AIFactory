extends "res://scripts/game_module_30.gd"


func _city_building_near_district(cell: Vector2i) -> bool:
	if Vector2(cell).distance_to(Vector2(village_center)) <= VILLAGE_BUILD_RADIUS_TILES:
		return true
	for city_cell_variant in city_buildings:
		var city_cell: Vector2i = city_cell_variant
		if str(city_buildings[city_cell].get("kind", "")) == "settlement_beacon" and Vector2(cell).distance_to(Vector2(city_cell)) <= VILLAGE_BUILD_RADIUS_TILES:
			return true
	return false


func _can_place_city_building_preview(cell: Vector2i) -> bool:
	var is_settlement_beacon := selected_building == "settlement_beacon"
	if current_layer != "surface" or cell.x < 0 or cell.y < 0 or cell.x >= WORLD_SIZE or cell.y >= WORLD_SIZE:
		return false
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 7.0 or is_settlement_beacon == _city_building_near_district(cell):
		return false
	if city_buildings.has(cell) or village_buildings.has(cell) or buildings.has(cell) or int(terrain.get(cell, TERRAIN_WATER)) == TERRAIN_WATER:
		return false
	if resources.has(cell) and int(resources[cell].get("remaining", 0)) > 0:
		return false
	return not is_settlement_beacon or int(terrain.get(cell, TERRAIN_WATER)) != TERRAIN_LAVA or lava_foundations.has(cell)
