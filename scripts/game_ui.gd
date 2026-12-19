extends CanvasLayer

signal action_requested(action: String)

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const PLAYER_HP_MAX := 6

class VirtualStick extends Control:
	signal direction_changed(direction: Vector2)

	var _active := false
	var _direction := Vector2.ZERO
	var _pointer := Vector2.ZERO
	var _radius := 54.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		set_process_input(true)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventScreenTouch:
			_active = event.pressed
			_update_direction_in_space(event.position if event.pressed else Vector2.ZERO, false)
			accept_event()
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			_active = event.pressed
			_update_direction_in_space(event.position if event.pressed else Vector2.ZERO, false)
			accept_event()
		elif event is InputEventScreenDrag or event is InputEventMouseMotion:
			if _active:
				_update_direction_in_space(event.position, false)
				accept_event()

	func _input(event: InputEvent) -> void:
		if not _active:
			return
		if event is InputEventScreenDrag or event is InputEventMouseMotion:
			_update_direction(event.position)
		elif event is InputEventScreenTouch and not event.pressed:
			_active = false
			_update_direction(Vector2.ZERO)
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			_active = false
			_update_direction(Vector2.ZERO)

	func _update_direction(pointer_position: Vector2) -> void:
		_update_direction_in_space(pointer_position, true)

	func _update_direction_in_space(pointer_position: Vector2, is_global: bool) -> void:
		if not _active:
			_direction = Vector2.ZERO
			_pointer = size * 0.5
		else:
			var local := pointer_position
			if is_global:
				local = get_global_transform_with_canvas().affine_inverse() * pointer_position
			var offset := local - size * 0.5
			_direction = (offset / _radius).limit_length(1.0)
			if _direction.length() < 0.12:
				_direction = Vector2.ZERO
			_pointer = size * 0.5 + _direction * _radius
		direction_changed.emit(_direction)
		queue_redraw()

	func _draw() -> void:
		var center := size * 0.5
		draw_circle(center + Vector2(0.0, 3.0), _radius + 3.0, Color(0.02, 0.04, 0.05, 0.34))
		draw_circle(center, _radius, Color(0.08, 0.13, 0.14, 0.7))
		draw_arc(center, _radius - 1.0, 0.0, TAU, 32, Color("b9c49a"), 2.0, false)
		draw_circle(_pointer, 23.0, Color("94bb76", 0.9))
		draw_circle(_pointer + Vector2(-4.0, -5.0), 5.0, Color("e5e8c8", 0.8))


var _game: Node
var _root: Control
var _touch_enabled := false
var _inventory_open := false
var _top_status: Label
var _status_hint: Label
var _inventory_panel: PanelContainer
var _inventory_list: Label
var _stick: VirtualStick
var _quickbar: HBoxContainer
var _action_pad: GridContainer
var _inventory_button: Button
var _inventory_snapshot: Dictionary = {}


func setup(game: Node, enable_touch: bool) -> void:
	_game = game
	_touch_enabled = enable_touch
	_root = Control.new()
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_build_top_status()
	_build_inventory()
	_build_quickbar()
	if _touch_enabled:
		_build_touch_controls()
	get_viewport().size_changed.connect(_layout)
	_layout()


func refresh(game: Node) -> void:
	_game = game
	if _top_status == null:
		return
	var player: Node2D = game.get_node("Player")
	var biome := str(game.call("_biome_name_at_cell", game.call("_world_to_cell", player.global_position)))
	var layer := "Caverna" if str(game.get("current_layer")) == "cave" else biome
	_top_status.text = "♥ %d/%d   ·   %s   ·   Seed %d" % [int(game.get("player_hp")), PLAYER_HP_MAX, layer, int(game.get("world_seed"))]
	var status := str(game.get("status_message"))
	_status_hint.text = status if not status.is_empty() else _context_hint(game)
	if _inventory_open:
		_refresh_inventory()
	if _inventory_button != null:
		_inventory_button.text = "Fechar bolsa" if _inventory_open else "Inventário  [Enter]"


func contains_screen_point(point: Vector2) -> bool:
	return _contains_point(_root, point)


func _contains_point(node: Node, point: Vector2) -> bool:
	for child in node.get_children():
		if child is Control:
			if not child.is_visible_in_tree():
				continue
			if child.mouse_filter != Control.MOUSE_FILTER_IGNORE and child.get_global_rect().has_point(point):
				return true
		if _contains_point(child, point):
			return true
	return false


func toggle_inventory() -> void:
	_inventory_open = not _inventory_open
	_inventory_panel.visible = _inventory_open
	if _inventory_open:
		_refresh_inventory()
	refresh(_game)


func _build_top_status() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", PanelStyle.make(Color("20312c"), Color("a9bd91")))
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	panel.add_child(column)
	_top_status = Label.new()
	_top_status.add_theme_color_override("font_color", Color("fff2cf"))
	_top_status.add_theme_font_size_override("font_size", 17)
	_top_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_top_status.text = "♥ 6/6 · Floresta"
	column.add_child(_top_status)
	_status_hint = Label.new()
	_status_hint.add_theme_color_override("font_color", Color("d6dfc3"))
	_status_hint.add_theme_font_size_override("font_size", 13)
	_status_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_hint.text = "Mover · colher · construir"
	column.add_child(_status_hint)
	_inventory_button = _button("Inventário  [Enter]")
	_inventory_button.pressed.connect(toggle_inventory)
	_root.add_child(_inventory_button)


func _build_inventory() -> void:
	_inventory_panel = PanelContainer.new()
	_inventory_panel.visible = false
	_inventory_panel.add_theme_stylebox_override("panel", PanelStyle.make(Color("1d2a2b", 0.97), Color("d2bb80")))
	_inventory_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_inventory_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	_inventory_panel.add_child(column)
	var title := Label.new()
	title.text = "MOCHILA · itens carregados"
	title.add_theme_color_override("font_color", Color("f0d69c"))
	title.add_theme_font_size_override("font_size", 19)
	column.add_child(title)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(scroll)
	_inventory_list = Label.new()
	_inventory_list.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_inventory_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inventory_list.add_theme_color_override("font_color", Color("f2f0df"))
	_inventory_list.add_theme_font_size_override("font_size", 16)
	scroll.add_child(_inventory_list)
	var craft_row := HBoxContainer.new()
	column.add_child(craft_row)
	_add_action_button(craft_row, "Fio Cu", "craft_wire")
	_add_action_button(craft_row, "Circuito", "craft_circuit")
	_add_action_button(craft_row, "Bio-selo", "craft_capsule")
	var close := _button("Voltar ao jogo")
	close.pressed.connect(toggle_inventory)
	column.add_child(close)


func _build_quickbar() -> void:
	_quickbar = HBoxContainer.new()
	_quickbar.add_theme_constant_override("separation", 6)
	_root.add_child(_quickbar)
	_add_build_button("1 · Mina", "drill")
	_add_build_button("2 · Esteira", "belt")
	_add_build_button("3 · Forja", "smelter")
	_add_build_button("4 · Mina+", "advanced_drill")
	_add_build_button("5 · Plantar", "farm_plot")


func _build_touch_controls() -> void:
	_stick = VirtualStick.new()
	_stick.custom_minimum_size = Vector2(136.0, 136.0)
	_stick.direction_changed.connect(_on_move_direction)
	_root.add_child(_stick)
	_action_pad = GridContainer.new()
	_action_pad.columns = 2
	_action_pad.add_theme_constant_override("h_separation", 6)
	_action_pad.add_theme_constant_override("v_separation", 6)
	_root.add_child(_action_pad)
	_add_action_button(_action_pad, "Atacar", "attack")
	_add_action_button(_action_pad, "Interagir", "interact")
	_add_action_button(_action_pad, "Esquiva", "dodge")
	_add_action_button(_action_pad, "Habilidade", "skill")
	_add_action_button(_action_pad, "Caverna", "cave")
	_add_action_button(_action_pad, "Comida", "eat")


func _add_action_button(parent: Control, label: String, action: String) -> Button:
	var button := _button(label)
	button.custom_minimum_size = Vector2(78.0, 46.0)
	button.pressed.connect(func(): action_requested.emit(action))
	parent.add_child(button)
	return button


func _add_build_button(label: String, kind: String) -> void:
	var button := _button(label)
	button.custom_minimum_size = Vector2(82.0, 44.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(func(): _game.call("_select_building", kind))
	_quickbar.add_child(button)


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


func _refresh_inventory() -> void:
	var inventory: Dictionary = _game.get("inventory")
	if inventory == _inventory_snapshot:
		return
	_inventory_snapshot = inventory.duplicate()
	var keys: Array = inventory.keys()
	keys.sort_custom(func(a: Variant, b: Variant) -> bool:
		return str(_game.call("_item_name", str(a))) < str(_game.call("_item_name", str(b)))
	)
	var lines: Array[String] = []
	for item_variant in keys:
		var item := str(item_variant)
		var count := int(inventory.get(item, 0))
		if count > 0 or ["wood", "stone", "copper_ore", "iron_ore", "carbon_ore", "circuit"].has(item):
			lines.append("%s   × %d" % [str(_game.call("_item_name", item)), count])
	_inventory_list.text = "\n".join(lines) if not lines.is_empty() else "A mochila está vazia. Colha recursos pelo mundo."
	_inventory_list.custom_minimum_size.y = maxf(220.0, float(lines.size()) * 26.0)


func _context_hint(game: Node) -> String:
	var selected := str(game.get("selected_building"))
	if not selected.is_empty():
		return "Construindo %s · toque no terreno" % str(game.call("_building_name", selected))
	if str(game.get("current_layer")) == "cave":
		return "Caverna · atacar, esquivar ou usar habilidade"
	return "Mover no joystick · toque em recurso para colher · escolha uma construção"


func _on_move_direction(direction: Vector2) -> void:
	if _game != null:
		(_game.get_node("Player") as Node).call("set_touch_direction", direction)


func _layout() -> void:
	if _root == null:
		return
	var viewport := get_viewport().get_visible_rect().size
	var margin := 12.0
	var top_width := minf(460.0, viewport.x * 0.56)
	_root.get_child(0).position = Vector2(margin, margin)
	_root.get_child(0).size = Vector2(top_width, 68.0)
	_inventory_button.position = Vector2(viewport.x - 150.0 - margin, margin)
	_inventory_button.size = Vector2(150.0, 48.0)
	var quickbar_y := 90.0 if _touch_enabled else viewport.y - 70.0
	_quickbar.position = Vector2(maxf(12.0, (viewport.x - 470.0) * 0.5), quickbar_y)
	_quickbar.size = Vector2(minf(470.0, viewport.x - 24.0), 52.0)
	if _touch_enabled:
		_stick.position = Vector2(18.0, viewport.y - 176.0)
		_stick.size = Vector2(136.0, 136.0)
		_action_pad.position = Vector2(viewport.x - 188.0, viewport.y - 200.0)
		_action_pad.size = Vector2(176.0, 146.0)
	_inventory_panel.position = Vector2(maxf(12.0, viewport.x * 0.5 - 220.0), maxf(84.0, viewport.y * 0.5 - 270.0))
	_inventory_panel.size = Vector2(minf(440.0, viewport.x - 24.0), minf(540.0, viewport.y - 110.0))
