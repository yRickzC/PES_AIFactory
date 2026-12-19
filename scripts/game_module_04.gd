extends "res://scripts/game_module_03.gd"


func _village_raid_target_cell() -> Vector2i:
	return village_center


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
		elif kind == "settlement_beacon":
			draw_rect(Rect2(center + Vector2(-11, -10), Vector2(22, 22)), Color("426762"))
			draw_line(center + Vector2(0, -10), center + Vector2(0, 9), Color("d5e6b7"), 3.0)
			draw_colored_polygon(PackedVector2Array([center + Vector2(1, -9), center + Vector2(11, -6), center + Vector2(1, -2)]), Color("edca76"))
			draw_circle(center + Vector2(0, -12), 3.0, Color("8bd2c0"))
	if str(village_raid.get("state", "locked")) == "warning":
		var target := _cell_center(_village_raid_target_cell())
		draw_arc(target, 28.0, 0.0, TAU, 32, Color("e9ad57"), 2.0)
		draw_line(target, _cell_center(dungeon_center), Color(0.91, 0.38, 0.29, 0.55), 2.0)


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
	if resource_kind == "wood":
		return
	var variant := posmod(source_cell.x * 13 + source_cell.y * 23 + world_seed, 4)
	var sprite := PixelArt.resource_texture(resource_kind, variant)
	var size := Vector2(28.0, 28.0) if resource_kind == "stone" else Vector2(25.0, 25.0)
	draw_texture_rect(sprite, Rect2(center - size * 0.5, size), false)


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
