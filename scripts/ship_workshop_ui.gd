extends CanvasLayer

signal action_requested(action: String)

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const ShipModuleArt = preload("res://scripts/ship_module_icon_art.gd")
const FINISH_COLORS: Array[Color] = [Color("55734d"), Color("8b6f4e"), Color("668d9d"), Color("a9a78c")]
const FINISH_NAMES: Array[String] = ["Musgo", "Cobre", "Aço", "Areia"]
const PART_ROWS: Array[Dictionary] = [
	{"label": "Computador", "kind": "core"},
	{"label": "Casco", "kind": "hull"},
	{"label": "Motor", "kind": "engine"},
	{"label": "Tanque", "kind": "tank"},
	{"label": "Carga", "kind": "cargo_hold"},
	{"label": "Alojamento", "kind": "crew_quarters"},
	{"label": "Fundição", "kind": "orbital_foundry"},
	{"label": "Hidroponia", "kind": "hydroponics"},
	{"label": "Canhão orbital", "kind": "ship_cannon"},
	{"label": "Cápsula", "kind": "boarding_pod"},
	{"label": "Scanner", "kind": "orbital_scanner"},
]

var _game: Node
var _root: Control
var _panel: PanelContainer
var _body_scroll: ScrollContainer
var _body: VBoxContainer
var _status: Label
var _stats: Label
var _flight_readiness: VBoxContainer
var _board: GridContainer
var _board_scroll: ScrollContainer
var _part_row: HBoxContainer
var _part_scroll: ScrollContainer
var _finish_row: HBoxContainer
var _cargo_item_selector: OptionButton
var _cargo_summary: Label
var _crew_summary: Label
var _cargo_load_button: Button
var _cargo_unload_button: Button
var _part_buttons: Dictionary = {}
var _finish_buttons: Array[Button] = []
var _remove_button: Button
var _refuel_button: Button
var _launch_button: Button
var _map_button: Button
var _route_button: Button
var _logic_button: Button
var _visual_button: Button


func setup(game: Node) -> void:
	_game = game
	layer = 10
	visible = false
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	var veil := ColorRect.new()
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.03, 0.05, 0.06, 0.84)
	veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(veil)
	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", PanelStyle.make(Color("1c2928", 0.98), Color("d2bb80")))
	_root.add_child(_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	_panel.add_child(column)
	var title := Label.new()
	title.text = "OFICINA ORBITAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color("f0d69c"))
	title.add_theme_font_size_override("font_size", 22)
	column.add_child(title)
	_body_scroll = ScrollContainer.new()
	_body_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_body_scroll)
	_body = VBoxContainer.new()
	_body.add_theme_constant_override("separation", 7)
	_body_scroll.add_child(_body)
	_stats = _label("Massa 0 · Empuxo 0 · Combustível 0/0")
	_body.add_child(_stats)
	_status = _label("Selecione uma peça e toque numa célula livre.")
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_child(_status)
	_flight_readiness = preload("res://scripts/ship_workshop_readiness.gd").new()
	_body.add_child(_flight_readiness)
	_flight_readiness.call("setup", game)
	var deck_row := HBoxContainer.new()
	_body.add_child(deck_row)
	_logic_button = _add_action_button(deck_row, "Deck lógico", "logic")
	_visual_button = _add_action_button(deck_row, "Deck visual", "visual")
	_logic_button.toggle_mode = true
	_visual_button.toggle_mode = true
	_part_scroll = ScrollContainer.new()
	_part_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_part_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_part_scroll.custom_minimum_size = Vector2(0.0, 52.0)
	_body.add_child(_part_scroll)
	_part_row = HBoxContainer.new()
	_part_row.add_theme_constant_override("separation", 4)
	_part_scroll.add_child(_part_row)
	for part in PART_ROWS:
		_add_part_button(str(part["label"]), str(part["kind"]))
	_remove_button = _button("Desmontar")
	_remove_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_remove_button.pressed.connect(func(): _game.call("_select_ship_module", "remove"); refresh())
	_part_row.add_child(_remove_button)
	_finish_row = HBoxContainer.new()
	_finish_row.add_theme_constant_override("separation", 6)
	_body.add_child(_finish_row)
	for index in range(FINISH_COLORS.size()):
		_add_finish_button(index)
	var cargo_row := HBoxContainer.new()
	cargo_row.add_theme_constant_override("separation", 4)
	_body.add_child(cargo_row)
	_cargo_item_selector = OptionButton.new()
	_cargo_item_selector.custom_minimum_size = Vector2(130.0, 46.0)
	_cargo_item_selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cargo_item_selector.add_theme_stylebox_override("normal", PanelStyle.make(Color("253435"), Color("9cae83")))
	_cargo_item_selector.item_selected.connect(_on_cargo_item_selected)
	cargo_row.add_child(_cargo_item_selector)
	_cargo_load_button = _add_action_button(cargo_row, "Carregar 1", "cargo_load")
	_cargo_unload_button = _add_action_button(cargo_row, "Retirar 1", "cargo_unload")
	_cargo_summary = _label("Carga 0/0")
	_body.add_child(_cargo_summary)
	_crew_summary = _label("Tripulação 0/0 · sem tripulante\nFundição orbital · sem fundição instalada")
	_crew_summary.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_body.add_child(_crew_summary)
	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 4)
	_body.add_child(action_row)
	_refuel_button = _add_action_button(action_row, "Abastecer", "refuel")
	_launch_button = _add_action_button(action_row, "Lançar", "launch")
	_map_button = _add_action_button(action_row, "Mapa", "map")
	_route_button = _add_action_button(action_row, "Rotas", "routes")
	_add_action_button(action_row, "Voltar", "close")
	_board_scroll = ScrollContainer.new()
	_board_scroll.custom_minimum_size = Vector2(0.0, 190.0)
	_body.add_child(_board_scroll)
	_board = GridContainer.new()
	_board.add_theme_constant_override("h_separation", 3)
	_board.add_theme_constant_override("v_separation", 3)
	_board_scroll.add_child(_board)
	action_requested.connect(Callable(game, "_on_ship_workshop_action"))
	get_viewport().size_changed.connect(_layout)
	_layout()


func open() -> void:
	visible = true
	refresh()


func close() -> void:
	visible = false


func refresh() -> void:
	if _game == null or _board == null:
		return
	var stats: Dictionary = _game.call("_ship_stats")
	_stats.text = "Massa %d · Empuxo %d · Combustível %d/%d\nNúcleo %d · Casco %d · Motor %d · Tanque %d" % [int(stats["mass"]), int(stats["thrust"]), int(stats["fuel"]), int(stats["capacity"]), int(stats["counts"]["core"]), int(stats["counts"]["hull"]), int(stats["counts"]["engine"]), int(stats["counts"]["tank"])]
	_stats.text += "\nAlojamento %d · fundição %d · hidroponia %d" % [int(stats["counts"].get("crew_quarters", 0)), int(stats["counts"].get("orbital_foundry", 0)), int(stats["counts"].get("hydroponics", 0))]
	_stats.text += "\nCanhões %d · cápsulas %d" % [int(stats["counts"].get("ship_cannon", 0)), int(stats["counts"].get("boarding_pod", 0))]
	_stats.text += " · scanners %d" % int(stats["counts"].get("orbital_scanner", 0))
	_stats.text += "\nCarga %d/%d · massa da carga %d" % [int(stats.get("cargo_used", 0)), int(stats.get("cargo_capacity", 0)), int(stats.get("cargo_mass", 0))]
	var status_message := str(_game.get("status_message"))
	if bool(_game.get("ship_orbital")):
		status_message = "Nave em órbita · casco bloqueado e sem pouso. Gerencie a carga pela oficina; use Mapa para ver a órbita."
	_status.text = status_message
	_flight_readiness.call("refresh")
	var visual_deck := str(_game.get("shipyard_deck")) == "visual"
	_logic_button.button_pressed = not visual_deck
	_visual_button.button_pressed = visual_deck
	_part_scroll.visible = not visual_deck
	_finish_row.visible = visual_deck
	var read_only := bool(_game.get("ship_orbital"))
	for kind in _part_buttons:
		var button: Button = _part_buttons[kind]
		button.disabled = read_only
		button.button_pressed = str(_game.get("shipyard_selected_module")) == str(kind)
	_remove_button.disabled = read_only
	for finish_index in range(_finish_buttons.size()):
		_finish_buttons[finish_index].disabled = read_only
		_finish_buttons[finish_index].button_pressed = int(_game.get("shipyard_selected_finish")) == finish_index
	_refuel_button.disabled = read_only
	var launch_ready := bool(stats["ready"]) and int(stats["fuel"]) >= 1 and bool(_game.get("orbital_survey_unlocked")) and not bool(_game.get("ship_orbital"))
	_launch_button.disabled = not launch_ready
	_map_button.disabled = not bool(_game.get("orbital_survey_unlocked"))
	_route_button.visible = bool(_game.get("ship_orbital"))
	_route_button.disabled = not bool(_game.get("ship_orbital"))
	_refresh_cargo_controls(bool(stats["ready"]))
	refresh_foundry()
	_refresh_board()


func refresh_foundry() -> void:
	if _game != null and _crew_summary != null:
		_crew_summary.text = str(_game.call("_ship_foundry_work_summary"))


func _refresh_cargo_controls(ship_ready: bool) -> void:
	var inventory: Dictionary = _game.get("inventory")
	var cargo: Dictionary = _game.get("ship_cargo")
	var storage_kinds: Variant = _game.get("STORAGE_ITEM_KINDS")
	var selected_kind := str(_game.get("ship_cargo_selected_item"))
	var kinds: Array[String] = []
	if storage_kinds is Array:
		for kind_variant in storage_kinds:
			var kind := str(kind_variant)
			if int(inventory.get(kind, 0)) > 0 or int(cargo.get(kind, 0)) > 0:
				kinds.append(kind)
	_cargo_item_selector.clear()
	var selected_index := -1
	for kind in kinds:
		var label := str(_game.call("_item_name", kind))
		_cargo_item_selector.add_item("%s · %d/%d" % [label, int(inventory.get(kind, 0)), int(cargo.get(kind, 0))])
		var index := _cargo_item_selector.item_count - 1
		_cargo_item_selector.set_item_metadata(index, kind)
		if kind == selected_kind:
			selected_index = index
	if selected_index < 0 and _cargo_item_selector.item_count > 0:
		selected_index = 0
	if selected_index >= 0:
		_cargo_item_selector.select(selected_index)
		_game.set("ship_cargo_selected_item", str(_cargo_item_selector.get_item_metadata(selected_index)))
	else:
		_game.set("ship_cargo_selected_item", "")
		_cargo_item_selector.add_item("Sem itens para transferir")
	_cargo_item_selector.disabled = _cargo_item_selector.item_count <= 1 and selected_index < 0
	var stats: Dictionary = _game.call("_ship_stats")
	var capacity := int(stats.get("cargo_capacity", 0))
	var used := int(stats.get("cargo_used", 0))
	var kind := str(_game.get("ship_cargo_selected_item"))
	var can_edit := bool(_game.get("shipyard_open"))
	_cargo_load_button.disabled = not can_edit or not ship_ready or capacity <= used or int(inventory.get(kind, 0)) <= 0
	_cargo_unload_button.disabled = not can_edit or int(cargo.get(kind, 0)) <= 0
	_cargo_summary.text = "Carga da nave: %d/%d itens · %d massa" % [used, capacity, int(stats.get("cargo_mass", 0))]
	var manifest_summary := str(_game.call("_ship_cargo_manifest_summary"))
	if not manifest_summary.is_empty():
		_cargo_summary.text += "\n" + manifest_summary


func _on_cargo_item_selected(index: int) -> void:
	if index < 0 or index >= _cargo_item_selector.item_count:
		return
	_game.set("ship_cargo_selected_item", str(_cargo_item_selector.get_item_metadata(index)))
	var stats: Dictionary = _game.call("_ship_stats")
	_refresh_cargo_controls(bool(stats["ready"]))


func _refresh_board() -> void:
	for child in _board.get_children():
		_board.remove_child(child)
		child.queue_free()
	var bounds: Array = _game.call("_ship_grid_bounds")
	var min_x := int(bounds[0])
	var max_x := int(bounds[1])
	var min_y := int(bounds[2])
	var max_y := int(bounds[3])
	_board.columns = max_x - min_x + 1
	for y in range(min_y, max_y + 1):
		for x in range(min_x, max_x + 1):
			_board.add_child(_make_cell_button(Vector2i(x, y)))


func _make_cell_button(cell: Vector2i) -> Button:
	var button := _button("")
	button.custom_minimum_size = Vector2(44.0, 44.0)
	button.add_theme_font_size_override("font_size", 11)
	var kind := str((_game.get("ship_modules") as Dictionary).get(cell, ""))
	var visual_deck := str(_game.get("shipyard_deck")) == "visual"
	if kind.is_empty():
		button.text = "+" if cell == Vector2i.ZERO else ""
		button.add_theme_stylebox_override("normal", PanelStyle.make(Color("253435"), Color("617771")))
	else:
		button.text = _module_label(kind) if not visual_deck else "■"
		var finish_index := clampi(int((_game.get("ship_finishes") as Dictionary).get(cell, 0)), 0, FINISH_COLORS.size() - 1)
		var fill := FINISH_COLORS[finish_index] if visual_deck else Color("3b514d")
		button.add_theme_stylebox_override("normal", PanelStyle.make(fill, Color("d2bb80")))
	button.disabled = bool(_game.get("ship_orbital"))
	button.pressed.connect(func(): _game.call("_on_ship_cell_pressed", cell); refresh())
	return button


func _module_label(kind: String) -> String:
	match kind:
		"core": return "CPU"
		"hull": return "Casco"
		"engine": return "Motor"
		"tank": return "Tanque"
		"cargo_hold": return "Porão"
		"crew_quarters": return "Aloj."
		"orbital_foundry": return "Fundição"
		"hydroponics": return "Hidroponia"
		"ship_cannon": return "Canhão"
		"boarding_pod": return "Cápsula"
	return "?"


func _add_part_button(label: String, kind: String) -> void:
	var button := _button(label)
	button.custom_minimum_size = Vector2(68.0, 46.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.icon = ShipModuleArt.texture_for(kind)
	button.add_theme_constant_override("icon_max_width", 18)
	button.tooltip_text = label
	button.toggle_mode = true
	button.pressed.connect(func(): _game.call("_select_ship_module", kind); refresh())
	_part_row.add_child(button)
	_part_buttons[kind] = button


func _add_finish_button(index: int) -> void:
	var button := _button(FINISH_NAMES[index])
	button.custom_minimum_size = Vector2(66.0, 46.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.toggle_mode = true
	button.add_theme_stylebox_override("normal", PanelStyle.make(FINISH_COLORS[index], Color("d2bb80")))
	button.pressed.connect(func(): _game.call("_select_ship_finish", index); refresh())
	_finish_row.add_child(button)
	_finish_buttons.append(button)


func _add_action_button(parent: Control, label: String, action: String) -> Button:
	var button := _button(label)
	button.custom_minimum_size = Vector2(64.0, 46.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(func(): action_requested.emit(action))
	parent.add_child(button)
	return button


func _button(label: String) -> Button:
	var button := Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", Color("f6eed2"))
	button.add_theme_stylebox_override("normal", PanelStyle.make(Color("344b43"), Color("9cae83")))
	button.add_theme_stylebox_override("hover", PanelStyle.make(Color("496452"), Color("d2bb80")))
	button.add_theme_stylebox_override("pressed", PanelStyle.make(Color("806943"), Color("eed18d")))
	return button


func _label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("f2f0df"))
	label.add_theme_font_size_override("font_size", 15)
	return label


func _layout() -> void:
	if _panel == null:
		return
	var viewport := get_viewport().get_visible_rect().size
	var panel_size := Vector2(minf(920.0, viewport.x - 20.0), minf(860.0, viewport.y - 20.0))
	_panel.position = (viewport - panel_size) * 0.5
	_panel.size = panel_size
	_board_scroll.custom_minimum_size.y = clampf(viewport.y * 0.27, 90.0, 220.0)
