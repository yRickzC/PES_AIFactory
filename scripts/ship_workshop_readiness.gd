extends VBoxContainer

const ItemArt = preload("res://scripts/pixel_item_art.gd")
const ModuleArt = preload("res://scripts/ship_module_icon_art.gd")

var _game: Node
var _cost_rows: VBoxContainer
var _flight_rows: VBoxContainer


func setup(game: Node) -> void:
	_game = game
	add_theme_constant_override("separation", 2)
	var cost_title := _heading("MATERIAIS DA PEÇA")
	add_child(cost_title)
	_cost_rows = VBoxContainer.new()
	_cost_rows.add_theme_constant_override("separation", 1)
	add_child(_cost_rows)
	add_child(_heading("PRONTIDÃO DE VOO"))
	_flight_rows = VBoxContainer.new()
	_flight_rows.add_theme_constant_override("separation", 1)
	add_child(_flight_rows)
	refresh()


func refresh() -> void:
	if not is_instance_valid(_game) or _cost_rows == null or _flight_rows == null:
		return
	_clear(_cost_rows)
	_clear(_flight_rows)
	_refresh_materials()
	_refresh_flight()


func _refresh_materials() -> void:
	var kind := str(_game.get("shipyard_selected_module"))
	var breakdown: Array = _game.call("_shipyard_material_breakdown", kind)
	if breakdown.is_empty():
		_note(_cost_rows, "Escolha uma peça para ver os materiais.")
		return
	for row_variant in breakdown:
		var row: Dictionary = row_variant
		var item := str(row.get("item", ""))
		var required := int(row.get("required", 0))
		var carried := int(row.get("carried", 0))
		var depot := int(row.get("depot", 0))
		var available := carried + depot
		var name := str(_game.call("_item_name", item))
		var detail := "%d/%d · mochila %d · estaleiro %d" % [mini(required, available), required, carried, depot]
		var tip := "Requer %d. Mochila: %d. Depósitos próximos: %d. Falta: %d." % [required, carried, depot, maxi(0, required - available)]
		_add_row(_cost_rows, ItemArt.texture_for(item), name, detail, available >= required, tip)


func _refresh_flight() -> void:
	var stats: Dictionary = _game.call("_ship_stats")
	var counts: Dictionary = stats.get("counts", {})
	var mass := int(stats.get("mass", 0))
	var thrust := int(stats.get("thrust", 0))
	var capacity := int(stats.get("capacity", 0))
	var fuel := int(stats.get("fuel", 0))
	var checks: Array[Dictionary] = [
		{"icon": "core", "name": "Computador", "ready": int(counts.get("core", 0)) == 1, "detail": "%d/1" % int(counts.get("core", 0))},
		{"icon": "hull", "name": "Casco", "ready": int(counts.get("hull", 0)) >= 1, "detail": "%d/1" % int(counts.get("hull", 0))},
		{"icon": "engine", "name": "Empuxo / massa", "ready": int(counts.get("engine", 0)) > 0 and thrust >= mass, "detail": "%d / %d" % [thrust, mass]},
		{"icon": "tank", "name": "Tanques", "ready": capacity > 0, "detail": "%d combustível" % capacity},
		{"icon": "fuel", "name": "Lançamento", "ready": fuel >= 1, "detail": "%d/1 combustível" % fuel},
		{"icon": "orbital_scanner", "name": "Satélite", "ready": bool(_game.get("orbital_survey_unlocked")), "detail": "liberado" if bool(_game.get("orbital_survey_unlocked")) else "necessário"},
	]
	for check in checks:
		_add_row(_flight_rows, ModuleArt.texture_for(str(check["icon"])), str(check["name"]), str(check["detail"]), bool(check["ready"]), str(check["name"]))
	var reasons: Array = stats.get("reasons", [])
	var known := ["1 computador", "1 casco", "1 motor", "1 tanque"]
	for reason_variant in reasons:
		var reason := str(reason_variant)
		var handled := known.has(reason) or reason.begins_with("empuxo")
		if not handled:
			_add_row(_flight_rows, ModuleArt.texture_for("crew_quarters"), "Tripulação / sistemas", reason, false, reason)


func _add_row(parent: VBoxContainer, texture: Texture2D, name: String, detail: String, ready: bool, tip: String) -> void:
	var row := HBoxContainer.new()
	row.custom_minimum_size.y = 26.0
	row.tooltip_text = tip
	var status := Label.new()
	status.text = "✓" if ready else "!"
	status.custom_minimum_size.x = 20.0
	status.add_theme_color_override("font_color", Color("a8d08d") if ready else Color("e6a477"))
	status.add_theme_font_size_override("font_size", 14)
	row.add_child(status)
	var icon := TextureRect.new()
	icon.texture = texture
	icon.custom_minimum_size = Vector2(20.0, 20.0)
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	row.add_child(icon)
	var text := Label.new()
	text.text = "%s · %s" % [name, detail]
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text.add_theme_font_size_override("font_size", 12)
	text.add_theme_color_override("font_color", Color("f2f0df") if ready else Color("e6c5a4"))
	text.tooltip_text = tip
	row.add_child(text)
	parent.add_child(row)


func _heading(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_color_override("font_color", Color("f0d69c"))
	label.add_theme_font_size_override("font_size", 12)
	return label


func _note(parent: VBoxContainer, value: String) -> void:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 12)
	parent.add_child(label)


func _clear(parent: VBoxContainer) -> void:
	for child in parent.get_children():
		parent.remove_child(child)
		child.queue_free()
