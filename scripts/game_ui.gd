extends CanvasLayer

signal action_requested(action: String)

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const HudLayout = preload("res://scripts/game_ui_layout.gd")
const HelpUI = preload("res://scripts/game_ui_help.gd")
const PLAYER_HP_MAX := 6

class VirtualStick extends Control:
	signal direction_changed(direction: Vector2)

	var _active := false
	var _direction := Vector2.ZERO
	var _pointer := Vector2.ZERO
	var _radius := 54.0

	func _notification(what: int) -> void:
		if what == NOTIFICATION_RESIZED:
			_radius = maxf(32.0, minf(size.x, size.y) * 0.39)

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
		draw_circle(_pointer, _radius * 0.39, Color("94bb76", 0.9))
		draw_circle(_pointer + Vector2(-4.0, -5.0), 5.0, Color("e5e8c8", 0.8))


var _game: Node
var _root: Control
var _touch_enabled := false
var _inventory_open := false
var _help_open := false
var _top_status: Label
var _status_hint: Label
var _status_panel: PanelContainer
var _inventory_panel: PanelContainer
var _inventory_list: Label
var _help_panel: PanelContainer
var _stick: VirtualStick
var _hotbar_scroll: ScrollContainer
var _quickbar: HBoxContainer
var _action_pad: GridContainer
var _inventory_button: Button
var _help_button: Button
var _build_buttons: Dictionary = {}
var _inventory_snapshot: Dictionary = {}
var _last_selected_building := ""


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
	_build_help()
	get_viewport().size_changed.connect(_layout)
	_layout()


func refresh(game: Node) -> void:
	_game = game
	if _top_status == null:
		return
	var player: Node2D = game.get_node("Player")
	var biome := str(game.call("_biome_name_at_cell", game.call("_world_to_cell", player.global_position)))
	var layer := "Caverna" if str(game.get("current_layer")) == "cave" else biome
	if _touch_enabled:
		layer = layer.left(9)
	_top_status.text = "♥ %d/%d · %s" % [int(game.get("player_hp")), PLAYER_HP_MAX, layer]
	var status := str(game.get("status_message"))
	if status.is_empty():
		status = _context_hint(game)
	elif _touch_enabled and status.length() > 18:
		status = status.left(17) + "…"
	_status_hint.text = status
	if _inventory_open:
		_refresh_inventory()
	_refresh_inventory_button()
	_refresh_build_buttons()


func contains_screen_point(point: Vector2) -> bool:
	return _contains_point(_root, point)


func is_modal_open() -> bool:
	return _inventory_open or _help_open

func close_modal() -> void:
	if _inventory_open:
		toggle_inventory()
	elif _help_open:
		toggle_help()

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
	_help_open = false
	_inventory_panel.visible = _inventory_open
	_help_panel.visible = false
	_on_move_direction(Vector2.ZERO)
	if _inventory_open:
		_root.move_child(_inventory_panel, _root.get_child_count() - 1)
		_refresh_inventory()
	HelpUI.update_button(_help_button, _help_open)
	refresh(_game)


func toggle_help() -> void:
	_help_open = not _help_open
	_inventory_open = false
	_inventory_panel.visible = false
	_help_panel.visible = _help_open
	_on_move_direction(Vector2.ZERO)
	if _help_open:
		_root.move_child(_help_panel, _root.get_child_count() - 1)
	HelpUI.update_button(_help_button, _help_open)
	refresh(_game)


func _build_top_status() -> void:
	_status_panel = PanelContainer.new()
	_status_panel.add_theme_stylebox_override("panel", PanelStyle.make(Color("20312c"), Color("a9bd91")))
	_status_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_status_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 2)
	_status_panel.add_child(column)
	_top_status = Label.new()
	_top_status.add_theme_color_override("font_color", Color("fff2cf"))
	_top_status.add_theme_font_size_override("font_size", 14 if _touch_enabled else 17)
	_top_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_top_status.text = "♥ 6/6 · Floresta"
	column.add_child(_top_status)
	_status_hint = Label.new()
	_status_hint.add_theme_color_override("font_color", Color("d6dfc3"))
	_status_hint.add_theme_font_size_override("font_size", 11 if _touch_enabled else 13)
	_status_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status_hint.text = "Toque no mundo para colher"
	column.add_child(_status_hint)
	_inventory_button = _button("Mochila")
	_inventory_button.pressed.connect(toggle_inventory)
	_root.add_child(_inventory_button)
	_help_button = _button("Ajuda")
	_help_button.pressed.connect(toggle_help)
	_root.add_child(_help_button)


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
	_hotbar_scroll = ScrollContainer.new()
	_hotbar_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	_hotbar_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_hotbar_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.add_child(_hotbar_scroll)
	_quickbar = HBoxContainer.new()
	_quickbar.add_theme_constant_override("separation", 6)
	_hotbar_scroll.add_child(_quickbar)
	_add_build_button("1 · Mina", "drill")
	_add_build_button("2 · Esteira", "belt")
	_add_build_button("3 · Fundidora", "smelter")
	_add_build_button("4 · Mina+", "advanced_drill")
	_add_build_button("5 · Cultivo", "farm_plot")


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
	_add_action_button(_action_pad, "Atacar", "attack", Vector2(74.0, 38.0))
	_add_action_button(_action_pad, "Interagir", "interact", Vector2(74.0, 38.0))
	_add_action_button(_action_pad, "Esquiva", "dodge", Vector2(74.0, 38.0))
	_add_action_button(_action_pad, "Habilidade", "skill", Vector2(74.0, 38.0))
	_add_action_button(_action_pad, "Caverna", "cave", Vector2(74.0, 38.0))
	_add_action_button(_action_pad, "Comida", "eat", Vector2(74.0, 38.0))


func _add_action_button(parent: Control, label: String, action: String, button_size := Vector2(78.0, 46.0)) -> Button:
	var button := _button(label)
	button.custom_minimum_size = button_size
	button.pressed.connect(func(): action_requested.emit(action))
	parent.add_child(button)
	return button


func _add_build_button(label: String, kind: String) -> void:
	var button := _button(label)
	button.custom_minimum_size = Vector2(82.0, 40.0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.pressed.connect(func(): _game.call("_select_building", kind))
	button.text = label.substr(label.find("·") + 1).strip_edges() if _touch_enabled else label
	_build_buttons[kind] = button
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


func _build_help() -> void:
	var help := HelpUI.create(_root, Callable(self, "toggle_help"))
	_help_button = help["button"]
	_help_panel = help["panel"]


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


func _refresh_inventory_button() -> void:
	if _inventory_button == null:
		return
	var total := 0
	var inventory: Dictionary = _game.get("inventory")
	for amount in inventory.values():
		total += maxi(0, int(amount))
	_inventory_button.text = "Fechar" if _inventory_open else "Mochila %d" % total


func _refresh_build_buttons() -> void:
	var selected := str(_game.get("selected_building"))
	if selected == _last_selected_building:
		return
	_last_selected_building = selected
	for kind_variant in _build_buttons:
		var selected_kind := str(kind_variant) == selected
		var button: Button = _build_buttons[kind_variant]
		var bg := Color("806943") if selected_kind else Color("344b43")
		var border := Color("ffe08f") if selected_kind else Color("9cae83")
		button.add_theme_stylebox_override("normal", PanelStyle.make(bg, border))


func _context_hint(game: Node) -> String:
	var selected := str(game.get("selected_building"))
	if not selected.is_empty():
		return "Toque p/ construir" if _touch_enabled else "Clique no terreno para construir"
	if str(game.get("current_layer")) == "cave":
		return "Ações à direita" if _touch_enabled else "Atacar, esquivar ou usar habilidade"
	return "Toque para colher" if _touch_enabled else "Clique em recurso para colher"


func _on_move_direction(direction: Vector2) -> void:
	if _game != null:
		(_game.get_node("Player") as Node).call("set_touch_direction", direction)


func _layout() -> void:
	if _root == null:
		return
	var viewport := get_viewport().get_visible_rect().size
	var layout: Dictionary = HudLayout.calculate(viewport, _touch_enabled)
	_status_panel.position = layout["status"].position
	_status_panel.size = layout["status"].size
	_inventory_button.position = layout["inventory"].position
	_inventory_button.size = layout["inventory"].size
	_help_button.position = layout["help"].position
	_help_button.size = layout["help"].size
	_hotbar_scroll.position = layout["hotbar"].position
	_hotbar_scroll.size = layout["hotbar"].size
	if _touch_enabled:
		_stick.position = layout["stick"].position
		_stick.size = layout["stick"].size
		_action_pad.position = layout["actions"].position
		_action_pad.size = layout["actions"].size
	_inventory_panel.position = layout["inventory_panel"].position
	_inventory_panel.size = layout["inventory_panel"].size
	_help_panel.position = layout["help_panel"].position
	_help_panel.size = layout["help_panel"].size
