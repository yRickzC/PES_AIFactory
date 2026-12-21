extends "res://scripts/game_module_51.gd"

const REMOTE_FACTORY_BUILDINGS: Array[String] = [
	"drill", "advanced_drill", "electric_drill", "belt", "fast_belt", "smelter",
	"wire_mill", "circuit_assembler", "power_generator", "power_pole", "heater",
	"cooler", "lava_foundation", "farm_plot", "fluid_pipe", "oil_tank", "pumpjack",
	"refinery", "storage_depot", "belt_splitter", "belt_merger", "belt_crossing",
]
const REMOTE_FACTORY_UI_REFRESH_SECONDS: float = 0.5

var _remote_factory_ui_timer: float = 0.0


func _build_active_planetary_surface() -> void:
	super._build_active_planetary_surface()
	if planetary_expedition_surface.is_empty():
		return
	planetary_expedition_surface["buildings"] = {}
	planetary_expedition_surface["lava_foundations"] = {}
	planetary_expedition_surface["power_consumer_states"] = {}
	planetary_expedition_surface["power_grid_status"] = {}
	_apply_saved_planetary_factory()


func _place_building(cell: Vector2i) -> void:
	if not _on_planetary_surface():
		super._place_building(cell)
		return
	if not REMOTE_FACTORY_BUILDINGS.has(selected_building):
		status_message = "Na superfície orbital, construa estruturas de fábrica e proteção térmica."
		return
	var previous := _enter_planetary_factory_context()
	super._place_building(cell)
	_leave_planetary_factory_context(previous)
	_save_active_planetary_surface()
	_refresh_planetary_factory_ui()


func _remove_building(cell: Vector2i) -> void:
	if not _on_planetary_surface():
		super._remove_building(cell)
		return
	var previous := _enter_planetary_factory_context()
	super._remove_building(cell)
	_leave_planetary_factory_context(previous)
	_save_active_planetary_surface()
	_refresh_planetary_factory_ui()


func _interact_surface_target() -> void:
	if not _on_planetary_surface():
		super._interact_surface_target()
		return
	var target := _nearest_planetary_factory_target(player.global_position, TILE_SIZE * 1.6)
	if target.x < 0:
		_mine_at_mouse()
		return
	var previous := _enter_planetary_factory_context()
	var kind := str(buildings[target].get("kind", ""))
	match kind:
		"power_generator": _refuel_power_generator(target)
		"storage_depot": _collect_storage_depot(target)
		"belt_splitter": _configure_belt_splitter_filter(target)
		"belt_merger": _cycle_belt_merger_priority(target)
		"smelter": _cycle_smelter_recipe(target)
	_leave_planetary_factory_context(previous)
	_save_active_planetary_surface()
	_refresh_planetary_factory_ui()


func _nearest_planetary_factory_target(position: Vector2, max_distance: float) -> Vector2i:
	var closest := Vector2i(-1, -1)
	var closest_distance := max_distance
	var factory_buildings: Dictionary = planetary_expedition_surface.get("buildings", {})
	for cell_variant in factory_buildings.keys():
		var cell: Vector2i = cell_variant
		var kind := str(factory_buildings[cell].get("kind", ""))
		if not ["power_generator", "storage_depot", "belt_splitter", "belt_merger", "smelter"].has(kind):
			continue
		var distance := position.distance_to(_cell_center(cell))
		if distance < closest_distance:
			closest = cell
			closest_distance = distance
	return closest


func _enter_planetary_factory_context() -> Dictionary:
	var previous := {
		"buildings": buildings,
		"terrain": terrain,
		"resources": resources,
		"biomes": biomes,
		"temperatures": biome_temperature_by_cell,
		"lava_foundations": lava_foundations,
		"power_states": power_consumer_states,
		"power_grid": power_grid_status,
		"city_buildings": city_buildings,
		"village_buildings": village_buildings,
		"villagers": villagers,
		"rail_train": rail_train,
		"vehicle_state": vehicle_state,
		"layer": current_layer,
	}
	buildings = planetary_expedition_surface.get("buildings", {})
	terrain = planetary_expedition_surface.get("terrain", {})
	resources = planetary_expedition_surface.get("resources", {})
	biomes = planetary_expedition_surface.get("biomes", {})
	biome_temperature_by_cell = planetary_expedition_surface.get("temperatures", {})
	lava_foundations = planetary_expedition_surface.get("lava_foundations", {})
	power_consumer_states = planetary_expedition_surface.get("power_consumer_states", {})
	power_grid_status = planetary_expedition_surface.get("power_grid_status", {})
	city_buildings = {}
	village_buildings = {}
	villagers = {}
	rail_train = _default_rail_train_state()
	vehicle_state = _default_vehicle_state()
	current_layer = "surface"
	return previous


func _leave_planetary_factory_context(previous: Dictionary) -> void:
	planetary_expedition_surface["buildings"] = buildings
	planetary_expedition_surface["resources"] = resources
	planetary_expedition_surface["lava_foundations"] = lava_foundations
	planetary_expedition_surface["power_consumer_states"] = power_consumer_states
	planetary_expedition_surface["power_grid_status"] = power_grid_status
	buildings = previous["buildings"]
	terrain = previous["terrain"]
	resources = previous["resources"]
	biomes = previous["biomes"]
	biome_temperature_by_cell = previous["temperatures"]
	lava_foundations = previous["lava_foundations"]
	power_consumer_states = previous["power_states"]
	power_grid_status = previous["power_grid"]
	city_buildings = previous["city_buildings"]
	village_buildings = previous["village_buildings"]
	villagers = previous["villagers"]
	rail_train = previous["rail_train"]
	vehicle_state = previous["vehicle_state"]
	current_layer = str(previous["layer"])


func _advance_factory(delta: float) -> void:
	if not _on_planetary_surface():
		super._advance_factory(delta)
		return
	super._advance_factory(delta)
	_advance_planetary_factory_surface(delta)
	_remote_factory_ui_timer += delta
	if _remote_factory_ui_timer >= REMOTE_FACTORY_UI_REFRESH_SECONDS:
		_remote_factory_ui_timer = 0.0
		_refresh_planetary_factory_ui()


func _advance_planetary_factory_surface(delta: float) -> void:
	var previous := _enter_planetary_factory_context()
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
		if _advance_factory_extraction(cell, building, kind, delta, powered_consumers):
			continue
		if _advance_factory_logistics(cell, building, kind, delta):
			continue
		_advance_factory_processing(cell, building, kind, delta)
	_leave_planetary_factory_context(previous)


func is_walkable(world_position: Vector2) -> bool:
	if not _on_planetary_surface():
		return super.is_walkable(world_position)
	var cell := _world_to_cell(world_position)
	if not super.is_walkable(world_position):
		return false
	return int((planetary_expedition_surface.get("terrain", {}) as Dictionary).get(cell, TERRAIN_WATER)) != TERRAIN_LAVA or (planetary_expedition_surface.get("lava_foundations", {}) as Dictionary).has(cell)


func _draw_planetary_expedition() -> void:
	super._draw_planetary_expedition()
	if not _on_planetary_surface():
		return
	var factory_buildings: Dictionary = planetary_expedition_surface.get("buildings", {})
	var foundations: Dictionary = planetary_expedition_surface.get("lava_foundations", {})
	var half_view: Vector2 = get_viewport_rect().size / camera.zoom * 0.5
	var min_cell := _world_to_cell(camera.global_position - half_view) - Vector2i.ONE
	var max_cell := _world_to_cell(camera.global_position + half_view) + Vector2i.ONE
	for cell_variant in foundations.keys():
		var cell: Vector2i = cell_variant
		if _cell_is_visible(cell, min_cell, max_cell):
			_draw_remote_lava_foundation(cell)
	for cell_variant in factory_buildings.keys():
		var cell: Vector2i = cell_variant
		if _cell_is_visible(cell, min_cell, max_cell):
			_draw_remote_factory_building(cell, factory_buildings[cell])


func _cell_is_visible(cell: Vector2i, min_cell: Vector2i, max_cell: Vector2i) -> bool:
	return cell.x >= min_cell.x and cell.y >= min_cell.y and cell.x <= max_cell.x and cell.y <= max_cell.y


func _draw_remote_lava_foundation(cell: Vector2i) -> void:
	var tile_rect := Rect2(Vector2(cell) * TILE_SIZE, Vector2(TILE_SIZE, TILE_SIZE))
	var plate_rect := tile_rect.grow(-5.0)
	draw_rect(plate_rect, Color("4c5552"))
	draw_rect(plate_rect, Color("b9c2ad"), false, 2.0)
	for offset in [10.0, 20.0, 30.0]:
		draw_line(tile_rect.position + Vector2(4.0, offset), tile_rect.position + Vector2(44.0, offset), Color("7f9185"), 1.0)


func _draw_remote_factory_building(cell: Vector2i, building: Dictionary) -> void:
	var center := _cell_center(cell)
	var kind := str(building.get("kind", ""))
	var size := Vector2(32.0, 32.0) if kind != "farm_plot" else Vector2(30.0, 30.0)
	draw_texture_rect(PixelItemArt.texture_for(kind), Rect2(center - size * 0.5, size), false)
	if ["drill", "advanced_drill", "electric_drill", "pumpjack", "fluid_pipe", "belt", "fast_belt", "belt_splitter", "belt_merger", "belt_crossing", "storage_depot", "smelter", "wire_mill", "circuit_assembler"].has(kind):
		_draw_direction_arrow(center, Vector2(DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]))
	if ["belt", "fast_belt", "belt_splitter", "belt_merger"].has(kind):
		_draw_cargo_icon(center, str(building.get("cargo", "")))
	elif kind == "belt_crossing":
		_draw_cargo_icon(center + Vector2(-6.0, 0.0), str(building.get("cross_horizontal_cargo", "")))
		_draw_cargo_icon(center + Vector2(6.0, 0.0), str(building.get("cross_vertical_cargo", "")))
	if kind == "power_generator":
		var charge := clampf(float(building.get("power_charge", 0)) / float(POWER_GENERATOR_CHARGE_CAPACITY), 0.0, 1.0)
		draw_rect(Rect2(center + Vector2(-12.0, 12.0), Vector2(24.0, 3.0)), Color("333b39"))
		if charge > 0.0:
			draw_rect(Rect2(center + Vector2(-12.0, 12.0), Vector2(24.0 * charge, 3.0)), Color("95c982"))
	var climate_paused := _building_needs_heat(kind) and _is_planetary_cell_cold_unheated(cell)
	if climate_paused or ["electric_drill", "pumpjack", "refinery", "heater", "cooler"].has(kind):
		var states: Dictionary = planetary_expedition_surface.get("power_consumer_states", {})
		var state := str(states.get(cell, "disconnected"))
		var color := Color("e87964") if climate_paused else Color("87c879") if state == "powered" else Color("e3a65f")
		_draw_status_light(center, color)


func _expedition_factory_summary() -> String:
	var factory_buildings: Dictionary = planetary_expedition_surface.get("buildings", {})
	if factory_buildings.is_empty():
		return "Sem estruturas · escolha um atalho de fábrica."
	var paused := 0
	for cell_variant in factory_buildings.keys():
		var cell: Vector2i = cell_variant
		var kind := str(factory_buildings[cell].get("kind", ""))
		if _building_needs_heat(kind) and _is_planetary_cell_cold_unheated(cell):
			paused += 1
	var grid: Dictionary = planetary_expedition_surface.get("power_grid_status", {})
	var summary := "%d estruturas · energia %d/%d" % [factory_buildings.size(), int(grid.get("powered", 0)), int(grid.get("demand", 0))]
	if paused > 0:
		summary += " · %d pausadas pelo clima" % paused
	return summary


func _is_planetary_cell_cold_unheated(cell: Vector2i) -> bool:
	var saved_biomes: Dictionary = biomes
	var saved_temperatures: Dictionary = biome_temperature_by_cell
	var saved_buildings: Dictionary = buildings
	var saved_power: Dictionary = power_consumer_states
	biomes = planetary_expedition_surface.get("biomes", {})
	biome_temperature_by_cell = planetary_expedition_surface.get("temperatures", {})
	buildings = planetary_expedition_surface.get("buildings", {})
	power_consumer_states = planetary_expedition_surface.get("power_consumer_states", {})
	var paused := super._is_cold_unheated(cell)
	biomes = saved_biomes
	biome_temperature_by_cell = saved_temperatures
	buildings = saved_buildings
	power_consumer_states = saved_power
	return paused


func _on_planetary_surface() -> bool:
	return current_layer == "expedition" and planetary_expedition_layer == "surface" and not planetary_expedition_surface.is_empty()


func _refresh_planetary_factory_ui() -> void:
	if is_instance_valid(planetary_expedition_ui) and planetary_expedition_active:
		planetary_expedition_ui.call("refresh", planetary_expedition_body_id)
	_refresh_hud()


func _save_active_planetary_surface() -> void:
	super._save_active_planetary_surface()
	if not planetary_expedition_active or planetary_expedition_surface.is_empty():
		return
	var world_state: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {})
	world_state["factory_buildings"] = _serialize_remote_factory_buildings(planetary_expedition_surface.get("buildings", {}))
	world_state["lava_foundations"] = _serialize_remote_lava_foundations(planetary_expedition_surface.get("lava_foundations", {}))
	planetary_expedition_worlds[planetary_expedition_body_id] = world_state


func _serialize_planetary_expedition() -> Dictionary:
	var payload := super._serialize_planetary_expedition()
	var rows: Array = payload.get("worlds", [])
	for row_variant in rows:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var state: Dictionary = planetary_expedition_worlds.get(str(row.get("body_id", "")), {})
		row["factory_buildings"] = (state.get("factory_buildings", []) as Array).duplicate(true)
		row["lava_foundations"] = (state.get("lava_foundations", []) as Array).duplicate(true)
	payload["worlds"] = rows
	return payload


func _deserialize_planetary_expedition(payload: Dictionary, saved_version: int) -> void:
	var expedition: Variant = payload.get("planetary_expedition", {})
	var rows: Array = expedition.get("worlds", []) if expedition is Dictionary else []
	super._deserialize_planetary_expedition(payload, saved_version)
	if saved_version < 59:
		return
	for row_variant in rows:
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var body_id := str(row.get("body_id", ""))
		if not EXPEDITION_SURFACE_BODIES.has(body_id):
			continue
		var state: Dictionary = planetary_expedition_worlds.get(body_id, {})
		state["factory_buildings"] = row.get("factory_buildings", [])
		state["lava_foundations"] = row.get("lava_foundations", [])
		planetary_expedition_worlds[body_id] = state
	if planetary_expedition_active:
		_apply_saved_planetary_factory()
		if not is_walkable(player.position):
			player.position = _cell_center(planetary_expedition_surface.get("spawn", Vector2i.ZERO))


func _apply_saved_planetary_factory() -> void:
	if planetary_expedition_surface.is_empty():
		return
	var state: Dictionary = planetary_expedition_worlds.get(planetary_expedition_body_id, {})
	var terrain_map: Dictionary = planetary_expedition_surface.get("terrain", {})
	var size := int(planetary_expedition_surface.get("size", 0))
	var foundations: Dictionary = {}
	for row_variant in state.get("lava_foundations", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var cell := Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
		if _cell_inside_surface(cell, size) and int(terrain_map.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA:
			foundations[cell] = true
	var factory_buildings: Dictionary = {}
	for row_variant in state.get("factory_buildings", []):
		if not row_variant is Dictionary:
			continue
		var row: Dictionary = row_variant
		var cell := Vector2i(int(row.get("x", -1)), int(row.get("y", -1)))
		var building_variant: Variant = row.get("data", {})
		if not building_variant is Dictionary or not _cell_inside_surface(cell, size):
			continue
		var building: Dictionary = building_variant.duplicate(true)
		var kind := str(building.get("kind", ""))
		if not REMOTE_FACTORY_BUILDINGS.has(kind) or int(terrain_map.get(cell, TERRAIN_WATER)) == TERRAIN_WATER:
			continue
		if int(terrain_map.get(cell, TERRAIN_WATER)) == TERRAIN_LAVA and not foundations.has(cell):
			continue
		building["direction"] = posmod(int(building.get("direction", 0)), DIRECTIONS.size())
		factory_buildings[cell] = building
	planetary_expedition_surface["lava_foundations"] = foundations
	planetary_expedition_surface["buildings"] = factory_buildings
	planetary_expedition_surface["power_consumer_states"] = {}
	planetary_expedition_surface["power_grid_status"] = {}


func _serialize_remote_factory_buildings(value: Variant) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if not value is Dictionary:
		return rows
	var factory_buildings: Dictionary = value
	var cells: Array = factory_buildings.keys()
	cells.sort_custom(Callable(self, "_power_cell_before"))
	for cell_variant in cells:
		var cell: Vector2i = cell_variant
		var building: Dictionary = factory_buildings[cell]
		if REMOTE_FACTORY_BUILDINGS.has(str(building.get("kind", ""))):
			rows.append({"x": cell.x, "y": cell.y, "data": building.duplicate(true)})
	return rows


func _serialize_remote_lava_foundations(value: Variant) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if not value is Dictionary:
		return rows
	var foundations: Dictionary = value
	var cells: Array = foundations.keys()
	cells.sort_custom(Callable(self, "_power_cell_before"))
	for cell_variant in cells:
		var cell: Vector2i = cell_variant
		rows.append({"x": cell.x, "y": cell.y})
	return rows


func _cell_inside_surface(cell: Vector2i, size: int) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < size and cell.y < size
