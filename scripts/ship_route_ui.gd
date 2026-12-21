extends CanvasLayer

signal action_requested(action: String)

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const RouteMap = preload("res://scripts/ship_route_map.gd")
const HudLayout = preload("res://scripts/game_ui_layout.gd")

var _game: Node
var _root: Control
var _panel: Panel
var _title_label: Label
var _body_frame: Control
var _body_scroll: ScrollContainer
var _body: VBoxContainer
var _current_label: Label
var _cargo_label: Label
var _preview_label: Label
var _survey_label: Label
var _expedition_button: Button
var _map: RouteMap
var _destination_buttons: Dictionary = {}
var _travel_button: Button
var _survey_button: Button
var _inspect_cargo_button: Button
var _market_button: Button
var _refresh_elapsed: float = 0.0
var _destination_list: VBoxContainer
var _footer: GridContainer
var _layout_display_size: Vector2 = Vector2.ZERO

func setup(game: Node) -> void:
	_game = game
	layer = 11
	visible = false
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	var veil := ColorRect.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.025, 0.04, 0.05, 0.88)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(veil)
	_panel = Panel.new()
	_panel.add_theme_stylebox_override("panel", PanelStyle.make(Color("1c2928", 0.98), Color("d2bb80")))
	_root.add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 12.0
	column.offset_top = 12.0
	column.offset_right = -12.0
	column.offset_bottom = -12.0
	_panel.add_child(column)
	_title_label = _label("MAPA DO UNIVERSO", 21)
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_color_override("font_color", Color("f0d69c"))
	column.add_child(_title_label)
	_current_label = _label("Nave em órbita", 15)
	column.add_child(_current_label)
	_cargo_label = _label("Procurando tráfego local...", 13)
	_cargo_label.custom_minimum_size.y = 96.0
	column.add_child(_cargo_label)
	_body_frame = Control.new()
	_body_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_frame.custom_minimum_size.y = 0.0
	column.add_child(_body_frame)
	_body_scroll = ScrollContainer.new()
	_body_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_body_frame.add_child(_body_scroll)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 5)
	_body_scroll.add_child(_body)
	_map = RouteMap.new()
	_map.game = game
	_map.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body.add_child(_map)
	_preview_label = _label("Escolha um corpo para ver a estimativa de viagem.", 14)
	_preview_label.custom_minimum_size.y = 42.0
	_body.add_child(_preview_label)
	_survey_label = _label("Selecione um corpo para ver seus dados de reconhecimento.", 13)
	_survey_label.custom_minimum_size.y = 54.0
	_body.add_child(_survey_label)
	_survey_button = _button("Fazer levantamento · 1 combustível")
	_survey_button.custom_minimum_size.y = 38.0
	_survey_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_survey_button.pressed.connect(func(): action_requested.emit("survey"))
	_body.add_child(_survey_button)
	_expedition_button = _button("Descer com a cápsula")
	_expedition_button.custom_minimum_size.y = 38.0
	_expedition_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_expedition_button.visible = false
	_expedition_button.pressed.connect(func(): action_requested.emit("expedition"))
	_body.add_child(_expedition_button)
	_map.custom_minimum_size = Vector2(0.0, 145.0)
	_destination_list = VBoxContainer.new()
	_destination_list.add_theme_constant_override("separation", 4)
	_body.add_child(_destination_list)
	var system: Dictionary = game.call("_local_star_system")
	var galaxies: Array = system.get("galaxies", [])
	for galaxy_index in range(galaxies.size()):
		_add_destination_group(galaxy_index, galaxies[galaxy_index], system["bodies"])
	_footer = GridContainer.new()
	_footer.columns = 4
	_footer.add_theme_constant_override("h_separation", 6)
	_footer.add_theme_constant_override("v_separation", 6)
	column.add_child(_footer)
	_inspect_cargo_button = _button("Ver carga")
	_inspect_cargo_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inspect_cargo_button.pressed.connect(func(): action_requested.emit("inspect_cargo"))
	_footer.add_child(_inspect_cargo_button)
	_market_button = _button("Mercado")
	_market_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_market_button.pressed.connect(func(): action_requested.emit("market"))
	_footer.add_child(_market_button)
	_travel_button = _button("Viajar")
	_travel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_travel_button.pressed.connect(func(): action_requested.emit("travel"))
	_footer.add_child(_travel_button)
	var close_button := _button("Voltar")
	close_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close_button.pressed.connect(func(): action_requested.emit("close"))
	_footer.add_child(close_button)
	action_requested.connect(Callable(game, "_on_ship_route_action"))
	get_viewport().size_changed.connect(_layout)
	_layout()

func open() -> void:
	visible = true
	refresh()


func close() -> void:
	visible = false

func refresh() -> void:
	if _game == null or _current_label == null:
		return
	var system: Dictionary = _game.call("_local_star_system")
	var bodies: Dictionary = system["bodies"]
	var current_id := str(_game.get("ship_current_body_id"))
	var current: Dictionary = bodies.get(current_id, bodies["home_orbit"])
	_current_label.text = "%s · %s · órbita de %s · combustível %d/%d" % [str(current.get("galaxy_name", "Galáxia")), str(current.get("star_name", system["star_name"])), str(current["name"]), int(_game.get("ship_fuel")), int((_game.call("_ship_stats") as Dictionary)["capacity"])]
	_market_button.disabled = current_id != "dry_orbit"
	_market_button.text = "Mercado" if current_id == "dry_orbit" else "Sem posto"
	_refresh_cargo_status(bodies)
	for body_id_variant in _destination_buttons.keys():
		var body_id := str(body_id_variant)
		if not bodies.has(body_id):
			continue
		var body: Dictionary = bodies[body_id]
		var button: Button = _destination_buttons[body_id]
		var visited := bool((_game.get("ship_visited_bodies") as Dictionary).get(body_id, false))
		var galaxy_code := "G1" if str(body.get("galaxy_id", "galaxy_1")) == "galaxy_1" else "G2"
		button.text = "%s\n%s · %.2f UA\n%s · %s" % [str(body["name"]), str(body["kind"]), float(body["distance"]), galaxy_code, "visitado" if visited else "novo"]
		button.button_pressed = body_id == str(_game.get("ship_route_selected_body_id"))
	var selected_id := str(_game.get("ship_route_selected_body_id"))
	_map.selected_body_id = selected_id
	_map.queue_redraw()
	var preview: Dictionary = _game.call("_ship_route_preview", selected_id)
	var preview_reason := str(preview["reason"])
	if int(preview["cost"]) >= 0:
		var route_prefix := "Buraco negro" if str(preview.get("route_kind", "orbital")) == "black_hole" else "Rota %.2f UA" % float(preview["distance"])
		_preview_label.text = "%s · ida %d · volta %d · chegada %d/%d" % [route_prefix, int(preview["cost"]), int(preview["return_fuel"]), maxi(0, int(preview["fuel_after"])), int((_game.call("_ship_stats") as Dictionary)["capacity"])]
		if not preview_reason.is_empty():
			_preview_label.text += "\n" + preview_reason
	else:
		_preview_label.text = preview_reason
	_travel_button.disabled = not bool(preview["can_travel"])
	_refresh_survey_panel(selected_id)


func _refresh_survey_panel(body_id: String) -> void:
	var survey_status: Dictionary = _game.call("_orbital_survey_status", body_id)
	var surveyed := bool(survey_status.get("surveyed", false))
	var report: Dictionary = survey_status.get("report", {})
	var expedition_body := ["moon_orbit", "dry_orbit", "ice_orbit", "g2_moon_orbit", "g2_dry_orbit", "g2_ice_orbit"].has(body_id)
	var expedition_status: Dictionary = _game.call("_planetary_expedition_status", body_id)
	_expedition_button.visible = surveyed and expedition_body and bool(report.get("has_surface", false))
	_expedition_button.disabled = not bool(expedition_status.get("ready", false))
	_expedition_button.tooltip_text = str(expedition_status.get("message", ""))
	_expedition_button.text = "Descer · 1 combustível" if bool(expedition_status.get("ready", false)) else "Cápsula indisponível"
	if surveyed and not report.is_empty():
		_survey_label.text = _format_survey_report(report)
		if _expedition_button.visible:
			_survey_label.text += "\nCápsula: " + str(expedition_status.get("message", ""))
		_survey_button.text = "Levantamento registrado"
	else:
		_survey_label.text = "Sem dados de superfície. " + str(survey_status.get("message", ""))
		_survey_button.text = "Fazer levantamento · 1 combustível"
	_survey_button.disabled = not bool(survey_status.get("ready", false))
	_survey_button.tooltip_text = str(survey_status.get("message", ""))


func _format_survey_report(report: Dictionary) -> String:
	var temperature := "%d °C de média estimada" % int(report.get("average_temperature_c", 0)) if bool(report.get("has_surface", false)) else "sem superfície planetária"
	var biomes: Array = report.get("biomes", [])
	var biome_text := ", ".join(biomes) if not biomes.is_empty() else "sem biomas"
	var signatures: Array[String] = []
	for signature_variant in report.get("element_signatures", []):
		if signature_variant is Dictionary:
			signatures.append("%s · %s" % [str(signature_variant.get("symbol", "?")), _source_name(str(signature_variant.get("source", "mineral")))])
	var signature_text := " · ".join(signatures) if not signatures.is_empty() else "nenhuma assinatura detectada"
	return "LEVANTAMENTO · %s\nAtmosfera: %s · %s\nTemperatura: %s\nBiomas: %s\nAssinaturas: %s" % [str(report.get("body_kind", "corpo orbital")), str(report.get("atmosphere", "desconhecida")), str(report.get("habitability", "desconhecida")), temperature, biome_text, signature_text]


func _source_name(source: String) -> String:
	match source:
		"volatile": return "volátil"
		"radioactive": return "radioativo"
		"anomaly": return "anomalia"
	return "mineral"


func _process(delta: float) -> void:
	if not visible:
		return
	_refresh_elapsed += delta
	if _refresh_elapsed >= 1.0:
		_refresh_elapsed = 0.0
		refresh()


func _refresh_cargo_status(bodies: Dictionary) -> void:
	var route: Dictionary = _game.call("_local_cargo_route")
	var vessel: Dictionary = _game.call("_active_cargo_ship")
	var display_size := _layout_display_size if _layout_display_size.x > 0.0 else HudLayout.display_area_size(Vector2(DisplayServer.window_get_size()))
	var compact := display_size.x < 560.0 or display_size.y < 380.0
	var body_id := str(vessel.get("body_id", ""))
	var loaded := bool(vessel.get("loaded", false))
	var manifest: Dictionary = vessel.get("manifest", {})
	var quantity := int(manifest.get("iron_plate", 0))
	var history := _cargo_history_text(vessel.get("history", []), bodies)
	var fuel_vessel: Dictionary = _game.call("_active_fuel_cargo_ship")
	var fuel_route: Dictionary = fuel_vessel["route"]
	var fuel_manifest: Dictionary = fuel_vessel["manifest"]
	var fuel_cargo := int(fuel_manifest.get("refined_fuel", 0))
	var intergalactic_route: Dictionary = _game.call("_intergalactic_cargo_route")
	var intergalactic_vessel: Dictionary = _game.call("_active_intergalactic_cargo_ship")
	var intergalactic_manifest: Dictionary = intergalactic_vessel.get("manifest", {})
	var intergalactic_quantity := int(intergalactic_manifest.get("iron_plate", 0))
	var shipyard: Dictionary = _game.call("_intergalactic_shipyard_status")
	var intergalactic_body := str(intergalactic_vessel.get("body_id", ""))
	var intergalactic_location := str(bodies.get(intergalactic_body, {}).get("name", intergalactic_body))
	if compact:
		var local_status := "interceptado" if bool(vessel.get("intercepted", false)) else "destroço" if bool(vessel.get("disabled", false)) else "em rota" if loaded else "vazio"
		_cargo_label.text = "Local %s · %d placas de ferro · cascos\nRefinaria: combustível refinado %d · G2 %d · cinturão→estaleiro · minério %d · fundidas %d · demanda %d" % [local_status, quantity, fuel_cargo, intergalactic_quantity, int(shipyard.get("factory_ore_remaining", 0)), int(shipyard.get("factory_plates_smelted", 0)), int(shipyard.get("shipyard_demand", 0))]
		_cargo_label.custom_minimum_size.y = 44.0
		_cargo_label.add_theme_font_size_override("font_size", 8)
	else:
		_cargo_label.custom_minimum_size.y = 96.0
		_cargo_label.add_theme_font_size_override("font_size", 13)
	if not compact and bool(vessel.get("intercepted", false)):
		_cargo_label.text = "%s interceptado · destino sem remessa\nOrigem: %s · destino: %s\nHistórico: %s" % [str(route["ship_name"]), str(route["origin_name"]), str(route["destination_name"]), history]
	elif not compact and bool(vessel.get("disabled", false)):
		_cargo_label.text = "%s desabilitado · %d placas no destroço\nOrigem: %s → destino: %s\nHistórico: %s" % [str(route["ship_name"]), quantity, str(route["origin_name"]), str(route["destination_name"]), history]
	elif not compact and loaded:
		_cargo_label.text = "%s · %d placas de ferro\n%s: %s → %s: %s\nMina: %d minério · %d fundidas · %d reserva · demanda %d\nRota: %s" % [str(route["ship_name"]), quantity, str(route["origin_facility"]), str(route["origin_name"]), str(route["destination_facility"]), str(route["destination_name"]), int(shipyard.get("factory_ore_remaining", 0)), int(shipyard.get("factory_plates_smelted", 0)), int(shipyard.get("source_stock", 0)), int(shipyard.get("shipyard_demand", 0)), history]
	elif not compact:
		_cargo_label.text = "%s vazio · minério %d · fundidas %d · reserva %d\nDemanda %d · retorna de %s\nHistórico: %s" % [str(route["ship_name"]), int(shipyard.get("factory_ore_remaining", 0)), int(shipyard.get("factory_plates_smelted", 0)), int(shipyard.get("source_stock", 0)), int(shipyard.get("shipyard_demand", 0)), str(route["destination_name"]), history]
	var inspections: Array = _game.get("ship_cargo_inspection_log")
	if not compact and not inspections.is_empty():
		var latest: Dictionary = inspections.back()
		var saved_manifest: Dictionary = latest.get("manifest", {})
		var saved_origin_id := str(latest.get("origin_body_id", ""))
		var saved_destination_id := str(latest.get("destination_body_id", ""))
		var saved_origin := str(bodies.get(saved_origin_id, {}).get("name", saved_origin_id))
		var saved_destination := str(bodies.get(saved_destination_id, {}).get("name", saved_destination_id))
		var saved_history := _cargo_history_text(latest.get("history", []), bodies)
		_cargo_label.text += "\nComputador: %d placas registradas · %s → %s\nHistórico salvo: %s" % [int(saved_manifest.get("iron_plate", 0)), saved_origin, saved_destination, saved_history]
	elif compact and not inspections.is_empty():
		_cargo_label.text += " · Histórico salvo"
	var fuel_status := "%d combustível refinado · %s" % [fuel_cargo, str(fuel_vessel["phase"])]
	if not compact:
		_cargo_label.text += "\n%s · %s em %s\n%s: %s → %s: %s · próxima entrega em %.2f dias" % [str(fuel_vessel["ship_name"]), fuel_status, str(bodies.get(str(fuel_vessel["body_id"]), {}).get("name", fuel_vessel["body_id"])), str(fuel_route["origin_facility"]), str(fuel_route["origin_name"]), str(fuel_route["destination_facility"]), str(fuel_route["destination_name"]), float(fuel_vessel["next_arrival_days"])]
	if not compact and not intergalactic_route.is_empty():
		_cargo_label.text += "\nBuraco negro: %d placas · %s → %s" % [intergalactic_quantity, str(intergalactic_route["origin_name"]), str(intergalactic_route["destination_name"])]
		_cargo_label.text += "\nTrecho: %s · estaleiro reparou %d casco(s)" % [intergalactic_location, int(shipyard.get("repairs_completed", 0))]
		_cargo_label.text += "\nOrigem: %d placas · demanda restante: %d" % [int(shipyard.get("source_stock", 0)), int(shipyard.get("shipyard_demand", 0))]
	var local_can_inspect := loaded and body_id == str(_game.get("ship_current_body_id"))
	var intergalactic_can_inspect := bool(intergalactic_vessel.get("loaded", false)) and str(intergalactic_vessel.get("body_id", "")) == str(_game.get("ship_current_body_id"))
	var can_inspect := local_can_inspect or intergalactic_can_inspect
	_inspect_cargo_button.disabled = not can_inspect
	if bool(vessel.get("intercepted", false)):
		_inspect_cargo_button.text = "Remessa interceptada"
	elif bool(vessel.get("disabled", false)):
		_inspect_cargo_button.text = "Carga no destroço"
	elif intergalactic_can_inspect and not local_can_inspect:
		_inspect_cargo_button.text = "Ver carga G2"
	else:
		_inspect_cargo_button.text = "Ver carga" if can_inspect else "Cargueiro distante"
	_map.queue_redraw()


func _cargo_history_text(history_value: Variant, bodies: Dictionary) -> String:
	if not history_value is Array:
		return "sem paradas"
	var names: Array[String] = []
	for row_variant in history_value:
		if not row_variant is Dictionary:
			continue
		var body_id := str(row_variant.get("body_id", ""))
		if bodies.has(body_id):
			names.append(str(bodies[body_id]["name"]))
	return " → ".join(names) if not names.is_empty() else "sem paradas"


func _add_destination_group(galaxy_index: int, galaxy_value: Variant, bodies: Dictionary) -> void:
	if not galaxy_value is Dictionary:
		return
	var galaxy: Dictionary = galaxy_value
	var heading := _label("GALÁXIA %d · %s" % [galaxy_index + 1, str(galaxy.get("name", "sem nome"))], 13)
	heading.add_theme_color_override("font_color", Color("f0d69c"))
	heading.tooltip_text = "Estrela " + str(galaxy.get("star_name", ""))
	_destination_list.add_child(heading)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 5)
	grid.add_theme_constant_override("v_separation", 5)
	_destination_list.add_child(grid)
	for body_variant in bodies.values():
		if not body_variant is Dictionary:
			continue
		var body: Dictionary = body_variant
		if str(body.get("galaxy_id", "")) == str(galaxy.get("id", "")):
			_add_destination_button(body, grid)


func _add_destination_button(body: Dictionary, grid: GridContainer) -> void:
	var body_id := str(body["id"])
	var button := _button("Destino")
	button.custom_minimum_size = Vector2(118.0, 58.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.toggle_mode = true
	button.pressed.connect(func(): _game.call("_select_ship_route_destination", body_id))
	grid.add_child(button)
	_destination_buttons[body_id] = button


func _button(label: String) -> Button:
	var button := Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", Color("f6eed2"))
	button.add_theme_stylebox_override("normal", PanelStyle.make(Color("344b43"), Color("9cae83")))
	button.add_theme_stylebox_override("hover", PanelStyle.make(Color("496452"), Color("d2bb80")))
	button.add_theme_stylebox_override("pressed", PanelStyle.make(Color("806943"), Color("eed18d")))
	return button


func _label(value: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("f2f0df"))
	label.add_theme_font_size_override("font_size", font_size)
	return label


func _layout() -> void:
	if _panel == null:
		return
	var viewport := get_viewport().get_visible_rect().size
	var display := HudLayout.display_area_size(Vector2(DisplayServer.window_get_size()))
	_apply_layout(viewport, display)
	if _game != null:
		refresh()


func _apply_layout(viewport: Vector2, display: Vector2) -> void:
	var scale := HudLayout.scale_factor(viewport, display, true)
	var layout_size := viewport / scale
	_layout_display_size = display
	_root.scale = Vector2.ONE * scale
	var compact_landscape := layout_size.y < 380.0
	_title_label.add_theme_font_size_override("font_size", 17 if compact_landscape else 21)
	_current_label.add_theme_font_size_override("font_size", 11 if compact_landscape else 15)
	_body_frame.custom_minimum_size.y = 40.0 if compact_landscape else 0.0
	_body_frame.clip_contents = true
	_body_scroll.clip_contents = true
	var panel_size := Vector2(minf(820.0, layout_size.x - 18.0), minf(760.0, layout_size.y - 18.0))
	_panel.position = (layout_size - panel_size) * 0.5
	_panel.size = panel_size
	var column: VBoxContainer = _panel.get_child(0)
	column.add_theme_constant_override("separation", 2 if compact_landscape else 7)
	_footer.columns = 2 if layout_size.x < 560.0 else 4
	for child in _footer.get_children():
		if child is Button:
			child.custom_minimum_size.y = 44.0 if compact_landscape else 58.0
			child.add_theme_font_size_override("font_size", 10 if compact_landscape else 14)
			var content_margin := 0.0 if compact_landscape else 12.0
			for state in ["normal", "hover", "pressed"]:
				var style := child.get_theme_stylebox(state) as StyleBoxFlat
				if style != null:
					style.set_content_margin_all(content_margin)
	_map.custom_minimum_size.y = 70.0 if compact_landscape else clampf(layout_size.y * 0.32, 110.0, 230.0)
