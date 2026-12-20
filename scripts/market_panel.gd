extends PanelContainer

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const PixelArt = preload("res://scripts/pixel_art.gd")
const HudIconArt = preload("res://scripts/game_ui_icon_art.gd")

var _game: Node
var _list: VBoxContainer
var _credits: Label
var _status: Label
var _mode_button: Button
var _trade_button: Button
var _close_button: Button
var _signature := ""
var _touch_enabled := false


func setup(game: Node, touch_enabled: bool) -> void:
	_game = game
	_touch_enabled = touch_enabled
	add_theme_stylebox_override("panel", PanelStyle.make(Color("e5e9dd", 0.99), Color("52775e")))
	mouse_filter = Control.MOUSE_FILTER_STOP
	var margin := MarginContainer.new()
	for key in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + key, 14 if not touch_enabled else 8)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 7)
	margin.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := _label("BANCA LOCAL", 19, Color("294b3d"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_credits = _label("0 créditos", 13, Color("7a6337"))
	header.add_child(_credits)
	_mode_button = _button("Comprar")
	_mode_button.icon = HudIconArt.texture_for("shop")
	_mode_button.tooltip_text = "Alternar entre comprar e vender."
	_mode_button.pressed.connect(_toggle_mode)
	column.add_child(_mode_button)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 3)
	scroll.add_child(_list)
	_status = _label("Escolha uma oferta.", 12, Color("516252"))
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(_status)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 6)
	column.add_child(footer)
	_trade_button = _button("Trocar 1")
	_trade_button.icon = HudIconArt.texture_for("trade")
	_trade_button.tooltip_text = "Executar a troca da oferta selecionada."
	_trade_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_trade_button.pressed.connect(_trade_selected)
	footer.add_child(_trade_button)
	_close_button = _button("Fechar")
	_close_button.icon = HudIconArt.texture_for("close")
	_close_button.tooltip_text = "Fechar a banca."
	_close_button.pressed.connect(func(): _game.call("_close_village_market", "Banca fechada."))
	footer.add_child(_close_button)


func refresh(game: Node) -> void:
	_game = game
	var side := str(game.get("market_side"))
	_mode_button.text = "Vender" if side == "sell" else "Comprar"
	_mode_button.tooltip_text = "Vender itens da mochila." if side == "sell" else "Comprar itens da banca."
	_credits.text = "%d créditos" % int((game.get("inventory") as Dictionary).get("credits", 0))
	var offers: Array = game.call("_market_offers")
	var signature := "%s:%d:%s" % [side, int(game.get("market_selection")), JSON.stringify(offers)]
	if signature == _signature:
		_status.text = str(game.get("status_message"))
		return
	_signature = signature
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	for index in range(offers.size()):
		var offer: Dictionary = offers[index]
		var item_id := str(offer.get("item", ""))
		var row := Button.new()
		row.custom_minimum_size.y = 38.0 if not _touch_enabled else 34.0
		row.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.text = "%s   ·   %d cr" % [str(game.call("_item_name", item_id)).capitalize(), int(offer.get("price", 0))]
		row.icon = PixelArt.inventory_texture(item_id)
		row.expand_icon = true
		row.tooltip_text = "%s · %d créditos por unidade" % [str(game.call("_item_name", item_id)), int(offer.get("price", 0))]
		row.add_theme_stylebox_override("normal", PanelStyle.make(Color("dfe7d6"), Color("9cab8f")))
		row.add_theme_stylebox_override("hover", PanelStyle.make(Color("f5e9b8"), Color("6e966d")))
		if index == int(game.get("market_selection")):
			row.add_theme_stylebox_override("normal", PanelStyle.make(Color("bfd997"), Color("4f7856")))
		row.pressed.connect(_select_offer.bind(index))
		_list.add_child(row)
	_status.text = str(game.get("status_message"))
	_trade_button.disabled = offers.is_empty()


func _select_offer(index: int) -> void:
	_game.set("market_selection", index)
	refresh(_game)


func _toggle_mode() -> void:
	_game.set("market_side", "sell" if str(_game.get("market_side")) == "buy" else "buy")
	_game.set("market_selection", 0)
	_game.set("status_message", "Lista de %s." % ("venda" if str(_game.get("market_side")) == "sell" else "compra"))
	refresh(_game)


func _trade_selected() -> void:
	_game.call("_trade_market_offer")
	_game.call("_refresh_hud")
	refresh(_game)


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
	button.custom_minimum_size = Vector2(85, 38) if not _touch_enabled else Vector2(75, 34)
	button.add_theme_constant_override("icon_max_width", 18)
	button.add_theme_color_override("font_color", Color("294333"))
	button.add_theme_stylebox_override("normal", PanelStyle.make(Color("edf0e4"), Color("718970")))
	button.add_theme_stylebox_override("hover", PanelStyle.make(Color("f4e4a7"), Color("59865f")))
	button.add_theme_stylebox_override("pressed", PanelStyle.make(Color("b9d48d"), Color("4b7354")))
	return button
