extends PanelContainer

signal action_requested(action: String)

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const PixelActorArt = preload("res://scripts/pixel_actor_art.gd")
const InventorySlotScript = preload("res://scripts/inventory_slot.gd")
const InventoryEquipmentPanelScript = preload("res://scripts/inventory_equipment_panel.gd")
const InventoryRecipeBookScript = preload("res://scripts/inventory_recipe_book.gd")
const LayoutOps = preload("res://scripts/inventory_layout_ops.gd")
const IconArt = preload("res://scripts/game_ui_icon_art.gd")
const HudLayout = preload("res://scripts/game_ui_layout.gd")

var _game: Node
var _touch_enabled := false
var _panel_width_hint := -1.0
var _grid: GridContainer
var _hotbar_grid: GridContainer
var _hotbar_scroll: ScrollContainer
var _inventory_body: VBoxContainer
var _recipe_page: VBoxContainer
var _view_toggle: Button
var _equipment_panel: Control
var _recipe_book: RefCounted
var _summary: Label
var _title_label: Label
var _selection_hint: Label
var _split_button: Button
var _recipe_buttons: Dictionary = {}
var _selected_slot: int = -1
var _layout_signature: String = ""
var _selected_recipe_action := "craft_pickaxe"


func setup(game: Node, touch_enabled: bool, display_width: float = -1.0) -> void:
	_game = game
	_touch_enabled = touch_enabled
	var measured_width := display_width
	if measured_width <= 0.0:
		measured_width = HudLayout.display_area_size(Vector2(DisplayServer.window_get_size())).x
	var stacked_layout := uses_stacked_layout(measured_width)
	_panel_width_hint = minf(420.0 if touch_enabled else 780.0, maxf(1.0, measured_width - 20.0))
	_recipe_book = InventoryRecipeBookScript.new()
	_recipe_book.call("setup", game, touch_enabled, stacked_layout)
	_recipe_book.connect("selection_requested", Callable(self, "_select_recipe"))
	_recipe_book.connect("craft_requested", Callable(self, "_on_recipe_pressed"))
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
	var title_icon := TextureRect.new()
	title_icon.name = "InventoryTitleIcon"
	title_icon.texture = IconArt.texture_for("backpack")
	title_icon.custom_minimum_size = Vector2(24.0, 24.0)
	title_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	title_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	title_icon.tooltip_text = "Inventário"
	heading.add_child(title_icon)
	_title_label = _label("INVENTÁRIO", 19, Color("294b3d"))
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.tooltip_text = "Inventário"
	heading.add_child(_title_label)
	_view_toggle = IconArt.create_button("recipe", "Abrir receitas", touch_enabled)
	_view_toggle.name = "InventoryRecipesToggle"
	_view_toggle.pressed.connect(_toggle_page)
	heading.add_child(_view_toggle)
	_summary = _label("0 tipos · 0 itens", 12, Color("526556"))
	if not stacked_layout:
		heading.add_child(_summary)
	var close := IconArt.create_button("close", "Fechar inventário", touch_enabled)
	close.name = "CloseInventoryButton"
	close.pressed.connect(func(): action_requested.emit("close_inventory"))
	heading.add_child(close)
	if stacked_layout:
		_summary.add_theme_font_size_override("font_size", 11)
		column.add_child(_summary)
	var page_scroll := ScrollContainer.new()
	page_scroll.name = "InventoryPageScroll"
	page_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	column.add_child(page_scroll)
	var pages := VBoxContainer.new()
	pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pages.size_flags_vertical = Control.SIZE_EXPAND_FILL
	page_scroll.add_child(pages)
	_inventory_body = VBoxContainer.new()
	_inventory_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inventory_body.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_inventory_body.add_theme_constant_override("separation", 8)
	pages.add_child(_inventory_body)
	var upper: BoxContainer = VBoxContainer.new() if stacked_layout else HBoxContainer.new()
	upper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	upper.add_theme_constant_override("separation", 7 if stacked_layout else 12)
	_inventory_body.add_child(upper)
	_build_equipment_preview(upper)
	_build_crafting(upper)
	var slots_heading := HBoxContainer.new()
	var slots_icon := TextureRect.new()
	slots_icon.texture = IconArt.texture_for("backpack")
	slots_icon.custom_minimum_size = Vector2(16.0, 16.0)
	slots_icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	slots_icon.tooltip_text = "Espaços do inventário"
	slots_heading.add_child(slots_icon)
	slots_heading.add_child(_label("%d espaços" % LayoutOps.BACKPACK_SLOT_COUNT, 11, Color("315b43")))
	_inventory_body.add_child(slots_heading)
	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size.y = 170.0
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_inventory_body.add_child(scroll)
	_grid = GridContainer.new()
	_grid.columns = backpack_columns_for_width(_panel_width_hint, touch_enabled)
	_grid.add_theme_constant_override("h_separation", 2 if touch_enabled else 3)
	_grid.add_theme_constant_override("v_separation", 3)
	scroll.add_child(_grid)
	var quick_heading := _label("BARRA RÁPIDA", 10, Color("526556"))
	_inventory_body.add_child(quick_heading)
	_hotbar_scroll = ScrollContainer.new()
	_hotbar_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_hotbar_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_hotbar_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_inventory_body.add_child(_hotbar_scroll)
	_hotbar_grid = GridContainer.new()
	_hotbar_grid.columns = quickbar_columns_for_width(_panel_width_hint, touch_enabled)
	_hotbar_grid.add_theme_constant_override("h_separation", 2 if touch_enabled else 3)
	_hotbar_grid.add_theme_constant_override("v_separation", 3)
	_hotbar_scroll.add_child(_hotbar_grid)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 5)
	_inventory_body.add_child(footer)
	_selection_hint = _label("Selecione um slot para dividir ou mover no toque.", 11, Color("526556"))
	_selection_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if touch_enabled else TextServer.AUTOWRAP_OFF
	_selection_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(_selection_hint)
	_split_button = _button("Dividir")
	_split_button.pressed.connect(func(): _split_stack(_selected_slot))
	footer.add_child(_split_button)
	_recipe_page = VBoxContainer.new()
	_recipe_page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_recipe_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_recipe_page.add_theme_constant_override("separation", 10)
	var recipe_heading := _label("RECEITAS · toque para ver ingredientes" if stacked_layout else "RECEITAS · escolha o item para ver os ingredientes", 12 if stacked_layout else 14, Color("294b3d"))
	recipe_heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	recipe_heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if stacked_layout:
		recipe_heading.tooltip_text = "Toque numa receita para ver ingredientes"
	_recipe_page.add_child(recipe_heading)
	_recipe_page.visible = false
	pages.add_child(_recipe_page)
	_recipe_book.call("build_list", _recipe_page)
	_recipe_buttons = _recipe_book.call("craft_buttons")
	_select_recipe(_selected_recipe_action)
	refresh_inventory()


static func uses_stacked_layout(display_width: float) -> bool:
	return display_width <= 380.0


func configure_panel_width(panel_width: float) -> void:
	_panel_width_hint = maxf(1.0, panel_width)
	if _title_label != null:
		_title_label.visible = not (_touch_enabled and _panel_width_hint < 260.0)
	if _grid != null:
		refresh_inventory()


func _toggle_page() -> void:
	var show_recipes := not _recipe_page.visible
	_recipe_page.visible = show_recipes
	_inventory_body.visible = not show_recipes
	_view_toggle.icon = IconArt.texture_for("backpack" if show_recipes else "recipe")
	_view_toggle.tooltip_text = "Voltar ao inventário" if show_recipes else "Abrir receitas"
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
	_recipe_book.call("build_preview", craft)


func _on_recipe_pressed(action: String) -> void:
	_select_recipe(action)
	if _recipe_page.visible:
		_toggle_page()
	action_requested.emit(action)


func _select_recipe(action: String) -> void:
	_selected_recipe_action = action
	_recipe_book.call("select_recipe", action)


func open() -> void:
	refresh_inventory()


func refresh_inventory() -> void:
	if _game == null or _grid == null:
		return
	_recipe_book.call("refresh")
	_equipment_panel.call("refresh")
	var inventory: Dictionary = _game.get("inventory")
	var saved_layout: Variant = _game.get("inventory_layout")
	var layout_source: Array = saved_layout if saved_layout is Array else []
	var layout := normalize_layout(layout_source, inventory)
	if layout != layout_source:
		_game.set("inventory_layout", layout.duplicate(true))
	var panel_width := _slot_view_width()
	var backpack_columns := backpack_columns_for_width(panel_width, _touch_enabled)
	var backpack_slot_side := slot_side_for_width(panel_width, _touch_enabled)
	var quickbar_columns := quickbar_columns_for_width(panel_width, _touch_enabled)
	var quickbar_slot_side := quickbar_slot_side_for_width(panel_width, _touch_enabled)
	var signature := "%d:%d:%.1f:%d:%.1f:%s" % [_selected_slot, backpack_columns, backpack_slot_side, quickbar_columns, quickbar_slot_side, JSON.stringify(layout)]
	if signature != _layout_signature:
		_layout_signature = signature
		_selected_slot = clampi(_selected_slot, -1, layout.size() - 1)
		_grid.columns = backpack_columns
		_hotbar_grid.columns = quickbar_columns
		_hotbar_scroll.custom_minimum_size.y = ceil(float(LayoutOps.HOTBAR_SLOT_COUNT) / float(quickbar_columns)) * quickbar_slot_side + float(ceil(float(LayoutOps.HOTBAR_SLOT_COUNT) / float(quickbar_columns)) - 1) * 3.0
		_update_summary(inventory)
		if _touch_enabled:
			_selection_hint.text = "Toque no destino" if _selected_slot >= 0 else "Toque em dois slots"
		else:
			_selection_hint.text = "Arraste para mover · botão direito divide uma pilha"
		_split_button.disabled = _selected_slot < 0 or int(layout[_selected_slot].get("count", 0)) < 2
		_clear_slots(_grid)
		_clear_slots(_hotbar_grid)
		for index in range(layout.size()):
			var parent_grid := _hotbar_grid if index < LayoutOps.HOTBAR_SLOT_COUNT else _grid
			var item_slot_side := quickbar_slot_side if parent_grid == _hotbar_grid else backpack_slot_side
			_add_slot(parent_grid, index, layout, item_slot_side)
	else:
		_update_summary(inventory)


func _add_slot(parent_grid: GridContainer, index: int, layout: Array, item_slot_side: float) -> void:
	var slot: Button = InventorySlotScript.new()
	slot.call("bind", self, index, layout[index], index == _selected_slot, _touch_enabled, item_slot_side)
	parent_grid.add_child(slot)


func _slot_view_width() -> float:
	if _panel_width_hint > 0.0:
		return _panel_width_hint
	if size.x > 0.0:
		return size.x
	if is_inside_tree():
		return minf(420.0 if _touch_enabled else 780.0, maxf(1.0, get_viewport_rect().size.x - 20.0))
	return 320.0 if _touch_enabled else 1280.0


static func backpack_columns_for_width(panel_width: float, touch_enabled: bool) -> int:
	if not touch_enabled:
		return LayoutOps.BACKPACK_COLUMNS
	var grid_width := maxf(1.0, panel_width - 50.0)
	return clampi(floori((grid_width + 2.0) / 50.0), 3, LayoutOps.BACKPACK_COLUMNS)


static func quickbar_columns_for_width(panel_width: float, touch_enabled: bool) -> int:
	return mini(LayoutOps.HOTBAR_SLOT_COUNT, backpack_columns_for_width(panel_width, true)) if touch_enabled else LayoutOps.HOTBAR_SLOT_COUNT


static func slot_side_for_width(view_width: float, touch_enabled: bool) -> float:
	if not touch_enabled:
		return 36.0 if view_width <= 400.0 else 40.0
	var grid_width := maxf(1.0, view_width - 50.0)
	var columns := backpack_columns_for_width(view_width, true)
	var slot_gaps := float(columns - 1) * 2.0
	return clampf((grid_width - slot_gaps) / columns, 48.0, 76.0)


static func quickbar_slot_side_for_width(panel_width: float, touch_enabled: bool) -> float:
	return slot_side_for_width(panel_width, touch_enabled)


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
