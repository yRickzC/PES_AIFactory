extends CanvasLayer

signal action_requested(action: String)

const PanelStyle = preload("res://scripts/ui_panel_style.gd")

var _game: Node
var _panel: PanelContainer
var _summary: Label
var _sell_plate_button: Button
var _buy_fuel_button: Button
var _transfer_fuel_button: Button
var _signal_status: Label
var _signal_start_button: Button
var _signal_hide_button: Button
var _signal_cards: Array[Button] = []


func setup(game: Node) -> void:
	_game = game
	layer = 12
	visible = false
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	var veil := ColorRect.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.025, 0.04, 0.05, 0.9)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(veil)
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", PanelStyle.make(Color("1c2928", 0.99), Color("d2bb80")))
	root.add_child(_panel)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel.add_child(scroll)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(column)
	var title := _label("ENTREPOSTO ORBITAL", 22)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("f0d69c"))
	column.add_child(title)
	_summary = _label("Consultando estoque...", 15)
	_summary.custom_minimum_size.y = 142.0
	column.add_child(_summary)
	_sell_plate_button = _button("Vender placa de ferro")
	_sell_plate_button.pressed.connect(func(): action_requested.emit("sell_iron_plate"))
	column.add_child(_sell_plate_button)
	_buy_fuel_button = _button("Comprar combustível refinado")
	_buy_fuel_button.pressed.connect(func(): action_requested.emit("buy_refined_fuel"))
	column.add_child(_buy_fuel_button)
	_transfer_fuel_button = _button("Abastecer a nave")
	_transfer_fuel_button.pressed.connect(func(): action_requested.emit("transfer_fuel"))
	column.add_child(_transfer_fuel_button)
	var cantina_title := _label("CANTINA · MEMÓRIA DO MANIFESTO", 17)
	cantina_title.add_theme_color_override("font_color", Color("f0d69c"))
	column.add_child(cantina_title)
	_signal_status = _label("A mesa aguarda os sinais de um cargueiro.", 14)
	_signal_status.custom_minimum_size.y = 36.0
	column.add_child(_signal_status)
	_signal_start_button = _button("Começar partida")
	_signal_start_button.pressed.connect(func(): action_requested.emit("signal_start"))
	column.add_child(_signal_start_button)
	var signal_grid := GridContainer.new()
	signal_grid.columns = 4
	signal_grid.add_theme_constant_override("h_separation", 6)
	signal_grid.add_theme_constant_override("v_separation", 6)
	column.add_child(signal_grid)
	for index in range(8):
		var card_index := index
		var card := _button("?")
		card.custom_minimum_size = Vector2(82.0, 54.0)
		card.add_theme_font_size_override("font_size", 14)
		card.pressed.connect(func(): action_requested.emit("signal_pick_%d" % card_index))
		_signal_cards.append(card)
		signal_grid.add_child(card)
	_signal_hide_button = _button("Fechar cartas")
	_signal_hide_button.pressed.connect(func(): action_requested.emit("signal_hide_mismatch"))
	column.add_child(_signal_hide_button)
	var close_button := _button("Voltar ao mapa orbital")
	close_button.pressed.connect(func(): action_requested.emit("close"))
	column.add_child(close_button)
	action_requested.connect(Callable(game, "_on_orbital_outpost_action"))
	get_viewport().size_changed.connect(_layout)
	_layout()


func open() -> void:
	visible = true
	refresh()


func close() -> void:
	visible = false


func refresh() -> void:
	if _game == null or _summary == null:
		return
	var data: Dictionary = _game.call("_orbital_outpost_data")
	var fuel_ship: Dictionary = data["fuel_cargo_ship"]
	var fuel_route: Dictionary = fuel_ship["route"]
	var fuel_manifest: Dictionary = fuel_ship["manifest"]
	var fuel_quantity := int(fuel_manifest.get("refined_fuel", 0))
	_summary.text = "%s · órbita de %s · dia %d\nCréditos: %d\nCompra placas de ferro por %d cr · demanda restante %d/%d\nVende combustível refinado por %d cr · estoque %d/%d\nTanques da nave: %d/%d · combustível no inventário: %d\n%s: %d un. · %s\n%s: %s → %s: %s\nPróxima entrega em %.2f dias" % [str(data["name"]), str(data["body_name"]), int(data["restock_day"]) + 1, int(data["credits"]), int(data["iron_plate_price"]), int(data["iron_plate_demand"]), int(data["iron_plate_demand_limit"]), int(data["refined_fuel_price"]), int(data["fuel_stock"]), int(data["fuel_stock_limit"]), int(data["ship_fuel"]), int(data["ship_fuel_capacity"]), int(data["refined_fuel_inventory"]), str(fuel_ship["ship_name"]), fuel_quantity, str(fuel_ship["phase"]), str(fuel_route["origin_facility"]), str(fuel_route["origin_name"]), str(fuel_route["destination_facility"]), str(fuel_route["destination_name"]), float(fuel_ship["next_arrival_days"])]
	_sell_plate_button.text = "Vender placa · %d cr" % int(data["iron_plate_price"])
	_sell_plate_button.disabled = int(data["iron_plate_inventory"]) <= 0 or int(data["iron_plate_demand"]) <= 0
	_buy_fuel_button.text = "Comprar combustível · %d cr" % int(data["refined_fuel_price"])
	_buy_fuel_button.disabled = int(data["fuel_stock"]) <= 0 or int(data["credits"]) < int(data["refined_fuel_price"])
	_transfer_fuel_button.disabled = int(data["refined_fuel_inventory"]) <= 0 or int(data["ship_fuel"]) >= int(data["ship_fuel_capacity"])
	_refresh_signal_game(data.get("signal_game", {}))


func _refresh_signal_game(state: Dictionary) -> void:
	_signal_status.text = str(state.get("status_text", "A mesa aguarda os sinais de um cargueiro."))
	var can_start := bool(state.get("can_start", false))
	_signal_start_button.disabled = not can_start
	var status := str(state.get("status", ""))
	if can_start:
		_signal_start_button.text = "Começar partida"
	elif ["playing", "mismatch"].has(status):
		_signal_start_button.text = "Partida em andamento"
	elif status == "complete":
		_signal_start_button.text = "Rumor registrado"
	else:
		_signal_start_button.text = "Aguardando cargueiro"
	_signal_hide_button.visible = bool(state.get("can_hide", false))
	var cards: Array = state.get("cards", [])
	var opened: Array = state.get("opened", [])
	var matched: Array = state.get("matched", [])
	var can_pick := bool(state.get("can_pick", false)) and opened.size() < 2
	for index in range(_signal_cards.size()):
		var card := _signal_cards[index]
		var visible_card := opened.has(index) or matched.has(index)
		card.text = str(_game.call("_item_name", str(cards[index]))) if visible_card and index < cards.size() else "?"
		card.disabled = not can_pick or visible_card


func _button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size.y = 46.0
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 15)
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
	var panel_size := Vector2(minf(560.0, viewport.x - 18.0), minf(520.0, viewport.y - 18.0))
	_panel.position = (viewport - panel_size) * 0.5
	_panel.size = panel_size
