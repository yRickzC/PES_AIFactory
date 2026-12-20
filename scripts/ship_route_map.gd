extends Control

var game: Node
var selected_body_id: String = ""


func _draw() -> void:
	if game == null:
		return
	var system: Dictionary = game.call("_local_star_system")
	var bodies: Dictionary = system["bodies"]
	for galaxy_variant in system.get("galaxies", []):
		if not galaxy_variant is Dictionary:
			continue
		var galaxy: Dictionary = galaxy_variant
		var center := _point(galaxy.get("map_position", Vector2(0.5, 0.5)))
		for orbit_radius in [0.12, 0.2, 0.29, 0.39, 0.47]:
			var orbit_ratio := float(orbit_radius) / 0.47
			var orbit_x := size.x * 0.18 * orbit_ratio
			var orbit_y := size.y * 0.18 * orbit_ratio
			var points := PackedVector2Array()
			for step in range(49):
				var angle := TAU * float(step) / 48.0
				points.append(center + Vector2(cos(angle) * orbit_x, sin(angle) * orbit_y))
			draw_polyline(points, Color("96a99c", 0.25), 1.0, true)
		var label_position := center + Vector2(-64.0, -size.y * 0.18 - 7.0)
		draw_string(ThemeDB.fallback_font, label_position, str(galaxy.get("name", "Galáxia")), HORIZONTAL_ALIGNMENT_CENTER, 128.0, 10, Color("f0d69c"))
	for route_variant in system["routes"]:
		if not route_variant is Dictionary:
			continue
		var route: Dictionary = route_variant
		var from_id := str(route.get("from", ""))
		var to_id := str(route.get("to", ""))
		if not bodies.has(from_id) or not bodies.has(to_id):
			continue
		var from_point := _body_point(bodies[from_id])
		var to_point := _body_point(bodies[to_id])
		if str(route.get("kind", "orbital")) == "black_hole":
			_draw_black_hole_route(from_point, to_point)
		else:
			draw_line(from_point, to_point, Color("c3b47e", 0.38), 2.0, true)
	for galaxy_variant in system.get("galaxies", []):
		if not galaxy_variant is Dictionary:
			continue
		var galaxy: Dictionary = galaxy_variant
		var center := _point(galaxy.get("map_position", Vector2(0.5, 0.5)))
		draw_circle(center, 10.0, Color("efd184"))
		draw_circle(center, 5.0, Color("fff0bd"))
	for body_id_variant in bodies.keys():
		var body_id := str(body_id_variant)
		var body: Dictionary = bodies[body_id]
		var point := _body_point(body)
		var color := Color("9abb86") if body_id == str(game.get("ship_current_body_id")) else Color("80aeb9")
		var radius := 7.0 if body_id == selected_body_id else 5.0
		if bool((game.get("ship_visited_bodies") as Dictionary).get(body_id, false)):
			color = Color("d5bd82")
		draw_circle(point, radius + 3.0 if body_id == selected_body_id else radius + 1.0, Color("14201f"))
		draw_circle(point, radius, color)
		var surveyed: Dictionary = game.get("surveyed_body_ids")
		if bool(surveyed.get(body_id, false)):
			draw_arc(point, radius + 4.0, 0.0, TAU, 24, Color("8ad3a8"), 1.5, true)
func _draw_black_hole_route(from_point: Vector2, to_point: Vector2) -> void:
	var gate_point := (from_point + to_point) * 0.5
	draw_line(from_point, gate_point, Color("8e80c2", 0.75), 2.0, true)
	draw_line(gate_point, to_point, Color("8e80c2", 0.75), 2.0, true)
	draw_circle(gate_point, 10.0, Color("111521"))
	draw_arc(gate_point, 13.0, 0.2, TAU + 0.2, 32, Color("b79ee9"), 2.0, true)
	draw_arc(gate_point, 6.0, PI, TAU + PI, 24, Color("6ab7c3"), 1.5, true)


func _body_point(body: Dictionary) -> Vector2:
	return _point(body.get("map_position", Vector2(0.5, 0.5)))


func _point(value: Variant) -> Vector2:
	var normalized: Vector2 = value
	return Vector2(normalized.x * size.x, normalized.y * size.y)
