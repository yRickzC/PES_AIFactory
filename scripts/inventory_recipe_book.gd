extends RefCounted

signal selection_requested(action: String)
signal craft_requested(action: String)

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const EquipmentItemArt = preload("res://scripts/equipment_item_art.gd")
const EquipmentCatalog = preload("res://scripts/player_equipment_catalog.gd")

var _game: Node
var _touch_enabled := false
var _compact_layout := false
var _recipes: Array[Dictionary] = []
var _craft_buttons: Dictionary = {}
var _select_buttons: Dictionary = {}
var _status_labels: Dictionary = {}
var _preview_cards: Array[Dictionary] = []
var _list_rows: VBoxContainer
var _selected_action := "craft_pickaxe"


func setup(game: Node, touch_enabled: bool, compact_layout := false) -> void:
	_game = game
	_touch_enabled = touch_enabled
	_compact_layout = compact_layout
	_recipes = [
		_recipe("craft_pickaxe", "Picareta", "stone_pickaxe", "2 madeira + 2 pedra", ["wood", "wood", "stone", "stone"]),
		_recipe("craft_sword", "Espada", "stone_sword", "2 madeira + 1 pedra", ["wood", "wood", "stone"]),
		_recipe("craft_hammer", "Martelo de pedra", "stone_hammer", "1 madeira + 3 pedras", ["wood", "stone", "stone", "stone"]),
		_recipe("craft_belt", "Esteira", "belt", "1 madeira + 1 pedra", ["wood", "stone"]),
		_recipe("craft_wire", "Fio Cu", "copper_wire", "1 placa de cobre", ["copper_plate"]),
		_recipe("craft_circuit", "Circuito", "circuit", "2 fios + 1 placa de ferro", ["copper_wire", "copper_wire", "iron_plate"]),
		_recipe("craft_capsule", "Bio-selo", "bio_capsule", "2 madeira + 2 pedra", ["wood", "wood", "stone", "stone"]),
	]
	for recipe_variant in EquipmentCatalog.recipes():
		_recipes.append(recipe_variant)


func build_preview(parent: Control) -> void:
	parent.add_child(_label("FABRICAÇÃO", 11, Color("294b3d")))
	var preview := PanelContainer.new()
	preview.add_theme_stylebox_override("panel", PanelStyle.make(Color("f0e8cb"), Color("71866a")))
	parent.add_child(preview)
	_add_preview(preview)


func build_list(parent: Control) -> void:
	var detail := PanelContainer.new()
	detail.add_theme_stylebox_override("panel", PanelStyle.make(Color("f0e8cb"), Color("71866a")))
	parent.add_child(detail)
	_add_preview(detail)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	parent.add_child(scroll)
	_list_rows = VBoxContainer.new()
	_list_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_rows.add_theme_constant_override("separation", 5)
	scroll.add_child(_list_rows)
	for recipe in _recipes:
		_add_recipe_row(recipe)
	refresh()


func _add_preview(parent: Control) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	var icon := TextureRect.new()
	var icon_side := 32.0 if _compact_layout else 40.0
	icon.custom_minimum_size = Vector2(icon_side, icon_side)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var text_column := VBoxContainer.new()
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.add_theme_constant_override("separation", 1)
	row.add_child(text_column)
	var title := _label("Receita", 13, Color("294b3d"))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_column.add_child(title)
	var cost := _label("", 10, Color("526556"))
	cost.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_column.add_child(cost)
	var status := _label("", 9, Color("41754b"))
	text_column.add_child(status)
	_preview_cards.append({"icon": icon, "title": title, "cost": cost, "status": status})


func _add_recipe_row(recipe: Dictionary) -> void:
	var action := str(recipe.get("action", ""))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list_rows.add_child(row)
	var selector := Button.new()
	selector.custom_minimum_size = Vector2(0, 66 if _touch_enabled else 60)
	selector.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selector.focus_mode = Control.FOCUS_NONE
	selector.add_theme_stylebox_override("normal", PanelStyle.make(Color("f0e8cb"), Color("71866a")))
	selector.add_theme_stylebox_override("hover", PanelStyle.make(Color("f7edbf"), Color("e8a94c")))
	var content := HBoxContainer.new()
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var content_margin := 4.0 if _compact_layout else 7.0
	content.offset_left = content_margin
	content.offset_top = 2.0
	content.offset_right = -content_margin
	content.offset_bottom = -2.0
	content.add_theme_constant_override("separation", 5 if _compact_layout else 8)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	selector.add_child(content)
	var icon := TextureRect.new()
	var icon_side := 24.0 if _compact_layout else 32.0
	icon.custom_minimum_size = Vector2(icon_side, icon_side)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	icon.texture = EquipmentItemArt.texture_for(str(recipe.get("item_id", "")))
	content.add_child(icon)
	var details := VBoxContainer.new()
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation", 1)
	content.add_child(details)
	var title := _label(str(recipe.get("title", action)), 12, Color("294b3d"))
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(title)
	var cost := _label(str(recipe.get("cost", "")), 9, Color("526556"))
	cost.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details.add_child(cost)
	var status := _label("", 9, Color("41754b"))
	details.add_child(status)
	selector.pressed.connect(func(): selection_requested.emit(action))
	row.add_child(selector)
	var craft := Button.new()
	craft.text = "Fazer" if _compact_layout else "Fabricar"
	craft.tooltip_text = "%s · fabricar" % str(recipe.get("title", action))
	craft.custom_minimum_size = Vector2(64 if _compact_layout else 88, 66 if _touch_enabled else 60)
	craft.focus_mode = Control.FOCUS_NONE
	craft.add_theme_font_size_override("font_size", 9 if _compact_layout else 10)
	craft.add_theme_stylebox_override("normal", PanelStyle.make(Color("c9e58d"), Color("527a4d")))
	craft.add_theme_stylebox_override("hover", PanelStyle.make(Color("e0efb1"), Color("527a4d")))
	craft.pressed.connect(func(): craft_requested.emit(action))
	row.add_child(craft)
	_craft_buttons[action] = craft
	_select_buttons[action] = selector
	_status_labels[action] = status


func select_recipe(action: String) -> void:
	if _recipe_for(action).is_empty():
		return
	_selected_action = action
	refresh()


func craft_buttons() -> Dictionary:
	return _craft_buttons.duplicate()


func refresh() -> void:
	if _game == null:
		return
	var inventory: Dictionary = _game.get("inventory")
	for recipe in _recipes:
		var action := str(recipe.get("action", ""))
		var ready := _can_craft(recipe, inventory)
		if _status_labels.has(action):
			var row_status: Label = _status_labels[action]
			row_status.text = "Pode fabricar" if ready else "Faltam materiais"
			row_status.add_theme_color_override("font_color", Color("41754b") if ready else Color("a35843"))
		if _select_buttons.has(action):
			var selector: Button = _select_buttons[action]
			var background := Color("c9e58d") if action == _selected_action else Color("f0e8cb")
			var border := Color("41684a") if action == _selected_action else Color("71866a")
			selector.add_theme_stylebox_override("normal", PanelStyle.make(background, border))
			selector.tooltip_text = "%s · %s" % [str(recipe.get("title", action)), str(recipe.get("cost", ""))]
	var selected_recipe := _recipe_for(_selected_action)
	var selected_ready := _can_craft(selected_recipe, inventory)
	for card in _preview_cards:
		(card["icon"] as TextureRect).texture = EquipmentItemArt.texture_for(str(selected_recipe.get("item_id", "")))
		(card["title"] as Label).text = str(selected_recipe.get("title", ""))
		(card["cost"] as Label).text = str(selected_recipe.get("cost", ""))
		var card_status: Label = card["status"]
		card_status.text = "Pode fabricar" if selected_ready else "Faltam materiais"
		card_status.add_theme_color_override("font_color", Color("41754b") if selected_ready else Color("a35843"))


func _can_craft(recipe: Dictionary, inventory: Dictionary) -> bool:
	var needed: Dictionary = {}
	for item_variant in recipe.get("ingredients", []):
		var item_id := str(item_variant)
		needed[item_id] = int(needed.get(item_id, 0)) + 1
	for item_id in needed:
		if int(inventory.get(item_id, 0)) < int(needed[item_id]):
			return false
	return true


func _recipe_for(action: String) -> Dictionary:
	for recipe in _recipes:
		if str(recipe.get("action", "")) == action:
			return recipe
	return {}


func _recipe(action: String, title: String, item_id: String, cost: String, ingredients: Array) -> Dictionary:
	return {"action": action, "title": title, "item_id": item_id, "cost": cost, "ingredients": ingredients}


func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label
