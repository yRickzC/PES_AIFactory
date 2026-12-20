extends PanelContainer

signal action_requested(action: String)

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const EquipmentItemArt = preload("res://scripts/equipment_item_art.gd")
const PixelActorArt = preload("res://scripts/pixel_actor_art.gd")
const InventorySlotScript = preload("res://scripts/inventory_slot.gd")
const InventoryEquipmentPanelScript = preload("res://scripts/inventory_equipment_panel.gd")
const EquipmentCatalog = preload("res://scripts/player_equipment_catalog.gd")
const LayoutOps = preload("res://scripts/inventory_layout_ops.gd")

var _game: Node
var _touch_enabled := false
var _grid: GridContainer
var _hotbar_grid: GridContainer
var _inventory_body: VBoxContainer
var _recipe_page: VBoxContainer
var _view_toggle: Button
var _equipment_panel: Control
var _summary: Label
var _selection_hint: Label
var _split_button: Button
var _recipe_buttons: Dictionary = {}
var _craft_cells: Array[TextureRect] = []
var _craft_result: TextureRect
var _selected_slot: int = -1
var _layout_signature: String = ""
var _selected_recipe_action := "craft_pickaxe"


func setup(game: Node, touch_enabled: bool) -> void:
	_game = game
	_touch_enabled = touch_enabled
	add_theme_stylebox_override("panel", PanelStyle.make(Color("e1d9b9", 0.99), Color("263c32")))
	mouse_filter = Control.MOUSE_FILTER_STOP
	var margin := MarginContainer.new()
	for key in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + key, 12 if not touch_enabled else 7)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)
	var heading := HBoxContainer.new()
	column.add_child(heading)
	var title := _label("MOCHILA", 19, Color("294b3d"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	_view_toggle = _button("Receitas")
	_view_toggle.pressed.connect(_toggle_page)
	heading.add_child(_view_toggle)
	_summary = _label("0 tipos · 0 itens", 12, Color("526556"))
	heading.add_child(_summary)
	var close := _button("×")
	close.custom_minimum_size = Vector2(38, 34)
	close.pressed.connect(func(): action_requested.emit("close_inventory"))
	heading.add_child(close)
	_inventory_body = VBoxContainer.new()
	_inventory_body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_inventory_body.add_theme_constant_override("separation", 8)
	column.add_child(_inventory_body)
	var upper := HBoxContainer.new()
	upper.add_theme_constant_override("separation", 12)
	_inventory_body.add_child(upper)
	_build_equipment_preview(upper)
	_build_crafting(upper)
	_inventory_body.add_child(_label("MOCHILA · 9 × 3 espaços", 11, Color("315b43")))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_inventory_body.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = 9
	_grid.add_theme_constant_override("h_separation", 2 if touch_enabled else 3)
	_grid.add_theme_constant_override("v_separation", 3)
	scroll.add_child(_grid)
	var quick_heading := _label("BARRA RÁPIDA", 10, Color("526556"))
	_inventory_body.add_child(quick_heading)
	var hotbar_scroll := ScrollContainer.new()
	hotbar_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO if touch_enabled else ScrollContainer.SCROLL_MODE_DISABLED
	hotbar_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_inventory_body.add_child(hotbar_scroll)
	_hotbar_grid = GridContainer.new()
	_hotbar_grid.columns = 9
	_hotbar_grid.add_theme_constant_override("h_separation", 2 if touch_enabled else 3)
	hotbar_scroll.add_child(_hotbar_grid)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 5)
	_inventory_body.add_child(footer)
	_selection_hint = _label("Selecione um slot para dividir ou mover no toque.", 11, Color("526556"))
	_selection_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_selection_hint)
	_split_button = _button("Dividir")
	_split_button.pressed.connect(func(): _split_stack(_selected_slot))
	footer.add_child(_split_button)
	_recipe_page = VBoxContainer.new()
	_recipe_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_recipe_page.add_theme_constant_override("separation", 10)
	_recipe_page.add_child(_label("RECEITAS · escolha o item para ver os ingredientes", 14, Color("294b3d")))
	_recipe_page.visible = false
	column.add_child(_recipe_page)
	build_recipe_buttons(_recipe_page)
	refresh_inventory()


func _toggle_page() -> void:
	var show_recipes := not _recipe_page.visible
	_recipe_page.visible = show_recipes
	_inventory_body.visible = not show_recipes
	_view_toggle.text = "Mochila" if show_recipes else "Receitas"
	if not show_recipes:
		refresh_inventory()


func _build_equipment_preview(parent: Control) -> void:
	var side := VBoxContainer.new()
	side.custom_minimum_size = Vector2(106, 0) if not _touch_enabled else Vector2(75, 0)
	side.add_theme_constant_override("separation", 4)
	parent.add_child(side)
	side.add_child(_label("EQUIPAMENTO", 9, Color("526556")))
	var portrait := TextureRect.new()
	portrait.texture = PixelActorArt.player_portrait()
	portrait.custom_minimum_size = Vector2(74, 82) if not _touch_enabled else Vector2(50, 59)
	portrait.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	side.add_child(portrait)
	_equipment_panel = InventoryEquipmentPanelScript.new()
	_equipment_panel.call("setup", _game, _touch_enabled, self)
	side.add_child(_equipment_panel)


func _build_crafting(parent: Control) -> void:
	var craft := VBoxContainer.new()
	craft.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	craft.add_theme_constant_override("separation", 4)
	parent.add_child(craft)
	craft.add_child(_label("FABRICAÇÃO", 11, Color("294b3d")))
	var recipe_layout := HBoxContainer.new()
	recipe_layout.add_theme_constant_override("separation", 7)
	craft.add_child(recipe_layout)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 2)
	recipe_layout.add_child(grid)
	for index in range(4):
		var cell := Panel.new()
		cell.custom_minimum_size = Vector2(34, 30) if _touch_enabled else Vector2(40, 34)
		cell.add_theme_stylebox_override("panel", PanelStyle.make(Color("b9b9a2"), Color("43594a")))
		var icon := TextureRect.new()
		icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
		icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(icon)
		_craft_cells.append(icon)
		grid.add_child(cell)
	var arrow := _label("➜", 23, Color("718373"))
	arrow.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	recipe_layout.add_child(arrow)
	var output := Panel.new()
	output.custom_minimum_size = Vector2(47, 45)
	output.add_theme_stylebox_override("panel", PanelStyle.make(Color("f5e7ae"), Color("6f793e")))
	_craft_result = TextureRect.new()
	_craft_result.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_craft_result.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_craft_result.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_craft_result.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_craft_result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	output.add_child(_craft_result)
	recipe_layout.add_child(output)
	var note := _label("2×2 · ferramentas e materiais básicos", 10, Color("607260"))
	craft.add_child(note)
	_select_recipe("craft_pickaxe")


func build_recipe_buttons(parent: Control) -> void:
	var recipes := GridContainer.new()
	recipes.columns = 3 if not _touch_enabled else 2
	recipes.add_theme_constant_override("h_separation", 4)
	recipes.add_theme_constant_override("v_separation", 4)
	parent.add_child(recipes)
	_add_recipe(recipes, "Picareta", "craft_pickaxe", "2 madeira + 2 pedra")
	_add_recipe(recipes, "Espada", "craft_sword", "2 madeira + 1 pedra")
	_add_recipe(recipes, "Esteira", "craft_belt", "1 madeira + 1 pedra")
	_add_recipe(recipes, "Fio Cu", "craft_wire", "1 placa de cobre")
	_add_recipe(recipes, "Circuito", "craft_circuit", "2 fios + 1 placa de ferro")
	_add_recipe(recipes, "Bio-selo", "craft_capsule", "madeira + pedra")
	for recipe in EquipmentCatalog.recipes():
		_add_recipe(recipes, str(recipe.get("title", "")), str(recipe.get("action", "")), str(recipe.get("cost", "")))


func _add_recipe(parent: Control, title: String, action: String, recipe: String) -> void:
	var button := _button(title)
	button.custom_minimum_size = Vector2(112, 38) if not _touch_enabled else Vector2(88, 36)
	button.icon = EquipmentItemArt.texture_for(_recipe_item_id(action))
	button.expand_icon = true
	button.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.tooltip_text = recipe
	button.pressed.connect(_on_recipe_pressed.bind(action))
	_recipe_buttons[action] = button
	parent.add_child(button)
	if action == _selected_recipe_action:
		button.add_theme_stylebox_override("normal", PanelStyle.make(Color("c9e58d"), Color("41684a")))


func _recipe_item_id(action: String) -> String:
	match action:
		"craft_pickaxe": return "stone_pickaxe"
		"craft_sword": return "stone_sword"
		"craft_belt": return "belt"
		"craft_wire": return "copper_wire"
		"craft_circuit": return "circuit"
		"craft_capsule": return "bio_capsule"
	var gear_recipe := EquipmentCatalog.recipe_for_action(action)
	if not gear_recipe.is_empty():
		return str(gear_recipe.get("item_id", ""))
	return ""


func _on_recipe_pressed(action: String) -> void:
	_select_recipe(action)
	if _recipe_page.visible:
		_toggle_page()
	action_requested.emit(action)


func _select_recipe(action: String) -> void:
	_selected_recipe_action = action
	var ingredients: Array[String] = []
	var result := ""
	match action:
		"craft_pickaxe": ingredients = ["wood", "wood", "stone", "stone"]; result = "stone_pickaxe"
		"craft_sword": ingredients = ["wood", "wood", "stone"]; result = "stone_sword"
		"craft_belt": ingredients = ["wood", "stone"]; result = "belt"
		"craft_wire": ingredients = ["copper_plate"]; result = "copper_wire"
		"craft_circuit": ingredients = ["copper_wire", "copper_wire", "iron_plate"]; result = "circuit"
		"craft_capsule": ingredients = ["wood", "wood", "stone", "stone"]; result = "bio_capsule"
	var gear_recipe := EquipmentCatalog.recipe_for_action(action)
	if result.is_empty() and not gear_recipe.is_empty():
		for ingredient in gear_recipe.get("ingredients", []):
			ingredients.append(str(ingredient))
		result = str(gear_recipe.get("item_id", ""))
	for index in range(_craft_cells.size()):
		var item_id := ingredients[index] if index < ingredients.size() else ""
		_craft_cells[index].texture = EquipmentItemArt.texture_for(item_id) if not item_id.is_empty() else null
	_craft_result.texture = EquipmentItemArt.texture_for(result) if not result.is_empty() else null
	for action_id in _recipe_buttons:
		var button: Button = _recipe_buttons[action_id]
		var selected := str(action_id) == action
		button.add_theme_stylebox_override("normal", PanelStyle.make(Color("c9e58d"), Color("41684a")) if selected else PanelStyle.make(Color("f0e8cb"), Color("60755d")))


func open() -> void:
	refresh_inventory()


func refresh_inventory() -> void:
	if _game == null or _grid == null:
		return
	_equipment_panel.call("refresh")
	var inventory: Dictionary = _game.get("inventory")
	var saved_layout: Variant = _game.get("inventory_layout")
	var layout_source: Array = saved_layout if saved_layout is Array else []
	var layout := normalize_layout(layout_source, inventory)
	if layout != layout_source:
		_game.set("inventory_layout", layout.duplicate(true))
	var signature := "%d:%s" % [_selected_slot, JSON.stringify(layout)]
	if signature != _layout_signature:
		_layout_signature = signature
		_selected_slot = clampi(_selected_slot, -1, layout.size() - 1)
		_update_summary(inventory)
		_selection_hint.text = "Slot %d · toque outro slot para mover" % (_selected_slot + 1) if _touch_enabled and _selected_slot >= 0 else "Clique e arraste · botão direito divide uma pilha"
		_split_button.disabled = _selected_slot < 0 or int(layout[_selected_slot].get("count", 0)) < 2
		_clear_slots(_grid)
		_clear_slots(_hotbar_grid)
		for index in range(layout.size()):
			_add_slot(_hotbar_grid if index < 9 else _grid, index, layout)
	else:
		_update_summary(inventory)


func _add_slot(parent_grid: GridContainer, index: int, layout: Array) -> void:
	var slot: Button = InventorySlotScript.new()
	var view_width := get_viewport_rect().size.x if is_inside_tree() else (320.0 if _touch_enabled else 1280.0)
	slot.call("bind", self, index, layout[index], index == _selected_slot, _touch_enabled, slot_side_for_width(view_width, _touch_enabled))
	parent_grid.add_child(slot)


static func slot_side_for_width(view_width: float, touch_enabled: bool) -> float:
	if not touch_enabled:
		return 52.0
	var panel_width := minf(420.0, maxf(1.0, view_width - 20.0))
	return clampf((panel_width - 50.0) / 9.0, 26.0, 37.0)


func _clear_slots(parent_grid: GridContainer) -> void:
	for child in parent_grid.get_children():
		parent_grid.remove_child(child)
		child.queue_free()


static func normalize_layout(saved_layout: Array, inventory: Dictionary) -> Array:
	return LayoutOps.normalize_layout(saved_layout, inventory)


static func move_stacks(saved_layout: Array, source_index: int, target_index: int) -> Array:
	return LayoutOps.move_stacks(saved_layout, source_index, target_index)


static func split_stack(saved_layout: Array, slot_index: int) -> Array:
	return LayoutOps.split_stack(saved_layout, slot_index)


static func split_stack_amount(saved_layout: Array, slot_index: int, requested_amount: int = 0) -> Array:
	return LayoutOps.split_stack_amount(saved_layout, slot_index, requested_amount)

func _get_drag_payload(index: int) -> Variant:
	var layout: Array = _game.get("inventory_layout")
	if index < 0 or index >= layout.size() or (layout[index] as Dictionary).is_empty():
		return null
	_selected_slot = index
	return {"source_index": index}

func _can_drop(target_index: int, data: Variant) -> bool:
	if not data is Dictionary or not data.has("source_index"):
		return false
	var layout: Array = _game.get("inventory_layout")
	var source_index := int(data["source_index"])
	return source_index >= 0 and source_index < layout.size() and target_index >= 0 and target_index < layout.size() and source_index != target_index

func _drop(target_index: int, data: Variant) -> void:
	if _can_drop(target_index, data):
		_apply_layout(move_stacks(_game.get("inventory_layout"), int(data["source_index"]), target_index))

func _on_slot_pressed(index: int) -> void:
	if not _touch_enabled:
		_selected_slot = index
		_layout_signature = ""
		refresh_inventory()
		return
	if _selected_slot < 0 or _selected_slot == index:
		_selected_slot = index if _selected_slot < 0 else -1
		_layout_signature = ""
		refresh_inventory()
		return
	_apply_layout(move_stacks(_game.get("inventory_layout"), _selected_slot, index))
	_selected_slot = -1
	refresh_inventory()


func _split_stack(index: int, one_item: bool = false) -> void:
	if index < 0:
		return
	_apply_layout(split_stack_amount(_game.get("inventory_layout"), index, 1 if one_item else 0))
	refresh_inventory()


func _apply_layout(layout: Array) -> void:
	_game.set("inventory_layout", layout.duplicate(true))
	_layout_signature = ""


func _update_summary(inventory: Dictionary) -> void:
	var kinds := 0
	var total := 0
	for amount in inventory.values():
		if int(amount) > 0:
			kinds += 1
			total += int(amount)
	_summary.text = "%d tipos · %d itens" % [kinds, total]


func _display_name(item_id: String) -> String:
	return str(_game.call("_item_name", item_id)) if _game != null else item_id


func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label


func _button(value: String) -> Button:
	var button := Button.new()
	button.text = value
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 12)
	button.add_theme_color_override("font_color", Color("294333"))
	button.add_theme_stylebox_override("normal", PanelStyle.make(Color("e6eddb"), Color("778a72")))
	button.add_theme_stylebox_override("hover", PanelStyle.make(Color("f4e5aa"), Color("688e63")))
	button.add_theme_stylebox_override("pressed", PanelStyle.make(Color("a9ce87"), Color("51745c")))
	return button
