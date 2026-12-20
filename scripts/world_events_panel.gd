extends PanelContainer

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const HudIconArt = preload("res://scripts/game_ui_icon_art.gd")

signal close_requested

var _game: Node
var _touch_enabled := false
var _cards: VBoxContainer
var _close_button: Button


func setup(game: Node, touch_enabled: bool) -> void:
	_game = game
	_touch_enabled = touch_enabled
	add_theme_stylebox_override("panel", PanelStyle.make(Color("20312c"), Color("a9bd91")))
	mouse_filter = Control.MOUSE_FILTER_STOP
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	margin.add_child(column)
	var header := HBoxContainer.new()
	column.add_child(header)
	var title := Label.new()
	title.text = "Diário de eventos"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_color_override("font_color", Color("fff2cf"))
	title.add_theme_font_size_override("font_size", 20 if not touch_enabled else 17)
	header.add_child(title)
	_close_button = Button.new()
	_close_button.text = "Fechar"
	_close_button.icon = HudIconArt.texture_for("close")
	_close_button.tooltip_text = "Fechar o diário de eventos."
	_close_button.pressed.connect(func(): close_requested.emit())
	_style_button(_close_button)
	header.add_child(_close_button)
	var subtitle := Label.new()
	subtitle.text = "Registros surgem de encontros e rotas que existem no mundo."
	subtitle.add_theme_color_override("font_color", Color("d6dfc3"))
	subtitle.add_theme_font_size_override("font_size", 12)
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(subtitle)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	_cards = VBoxContainer.new()
	_cards.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards.add_theme_constant_override("separation", 7)
	scroll.add_child(_cards)


func refresh(game: Node) -> void:
	_game = game
	if _cards == null:
		return
	for child in _cards.get_children():
		_cards.remove_child(child)
		child.queue_free()
	var events: Array = game.call("_get_world_event_history")
	events.reverse()
	var shown := 0
	for event_variant in events:
		if not event_variant is Dictionary:
			continue
		if shown >= 12:
			break
		_add_event_card(event_variant)
		shown += 1
	if shown == 0:
		var empty := Label.new()
		empty.text = "Ainda não há encontros registrados. Explore perto da vila ou observe o tráfego orbital."
		empty.add_theme_color_override("font_color", Color("d6dfc3"))
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_cards.add_child(empty)


func _add_event_card(event: Dictionary) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", PanelStyle.make(Color("2a3d35"), Color("71866b")))
	_cards.add_child(card)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 3)
	card.add_child(content)
	var heading := Label.new()
	var state := "EM ANDAMENTO" if str(event.get("state", "")) == "active" else "CONCLUÍDO"
	heading.text = "%s  ·  %s" % [str(event.get("title", "Evento")), state]
	heading.add_theme_color_override("font_color", Color("ffe08f") if state == "EM ANDAMENTO" else Color("b8c8a0"))
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(heading)
	_add_text(content, str(event.get("cause", "")))
	_add_text(content, "Local: %s" % str(event.get("location", "desconhecido")))
	_add_text(content, "Quem: %s" % ", ".join(PackedStringArray(event.get("participants", []))))
	_add_text(content, "Objetivo: %s" % str(event.get("objective", "")))
	_add_text(content, "Janela: %s" % str(event.get("window", "")))
	_add_text(content, "Risco: %s" % str(event.get("risk", "")))
	_add_text(content, "Recompensa: %s" % str(event.get("reward", "")))
	if not str(event.get("result", "")).is_empty():
		_add_text(content, "Resultado: %s" % str(event.get("result", "")))
	if not str(event.get("inspection_result", "")).is_empty():
		_add_text(content, str(event.get("inspection_result", "")))
	var manifest: Dictionary = event.get("manifest", {})
	if str(event.get("type", "")) == "cargo_sighting" and str(event.get("state", "")) == "active":
		var inspect_button := Button.new()
		inspect_button.text = "Manifesto inspecionado" if bool(event.get("inspected", false)) else "Inspecionar manifesto"
		inspect_button.icon = HudIconArt.texture_for("investigate")
		inspect_button.tooltip_text = "Consultar carga, origem e destino do cargueiro."
		inspect_button.disabled = bool(event.get("inspected", false))
		_style_button(inspect_button)
		inspect_button.pressed.connect(func(): _inspect_cargo_manifest(str(event.get("shipment_id", ""))))
		content.add_child(inspect_button)
		var shipment_id := str(event.get("shipment_id", ""))
		var hull := int(event.get("combat_hull", 3))
		if hull > 0:
			var attack_status: Dictionary = _game.call("_cargo_interception_status", shipment_id)
			_add_text(content, str(attack_status.get("message", "")))
			var attack_button := Button.new()
			attack_button.text = "Disparar canhão · casco %d/3" % hull
			attack_button.icon = HudIconArt.texture_for("attack")
			attack_button.tooltip_text = "Atacar o cargueiro com o canhão da nave."
			attack_button.disabled = not bool(attack_status.get("ready", false))
			_style_button(attack_button)
			attack_button.pressed.connect(func(): _attack_cargo_shipment(shipment_id))
			content.add_child(attack_button)
		else:
			var boarding_status: Dictionary = _game.call("_cargo_boarding_status", shipment_id)
			_add_text(content, str(boarding_status.get("message", "")))
			var boarding_button := Button.new()
			boarding_button.text = "Abordar e transferir carga"
			boarding_button.icon = HudIconArt.texture_for("interact")
			boarding_button.tooltip_text = "Abordar o cargueiro e transferir itens."
			boarding_button.disabled = not bool(boarding_status.get("ready", false))
			_style_button(boarding_button)
			boarding_button.pressed.connect(func(): _board_cargo_shipment(shipment_id))
			content.add_child(boarding_button)
	if bool(event.get("inspected", false)):
		var original_manifest: Dictionary = event.get("original_manifest", manifest)
		if not original_manifest.is_empty():
			var cargo_rows: Array[String] = []
			for item_id in original_manifest:
				cargo_rows.append("%d %s" % [int(original_manifest[item_id]), str(_game.call("_item_name", str(item_id)))])
			_add_text(content, "Manifesto original: %s" % ", ".join(PackedStringArray(cargo_rows)))
		if not manifest.is_empty() and manifest != original_manifest:
			var remaining_rows: Array[String] = []
			for item_id in manifest:
				remaining_rows.append("%d %s" % [int(manifest[item_id]), str(_game.call("_item_name", str(item_id)))])
			_add_text(content, "Restante no destroço: %s" % ", ".join(PackedStringArray(remaining_rows)))
		var chain: Array = event.get("production_chain", [])
		if not chain.is_empty():
			_add_text(content, "Produção: %s" % " → ".join(PackedStringArray(chain)))
		var demand := str(event.get("demand_reason", ""))
		if not demand.is_empty():
			_add_text(content, "Demanda: %s" % demand)
		var history: Array = event.get("history", [])
		if not history.is_empty():
			var bodies: Dictionary = _game.call("_local_star_system").get("bodies", {})
			var stops: Array[String] = []
			for stop_variant in history:
				if stop_variant is Dictionary:
					var body_id := str(stop_variant.get("body_id", ""))
					if bodies.has(body_id):
						stops.append(str(bodies[body_id].get("name", body_id)))
			if not stops.is_empty():
				_add_text(content, "Trechos observados: %s" % " → ".join(PackedStringArray(stops)))
	elif str(event.get("type", "")) == "cargo_sighting":
		_add_text(content, "Manifesto desconhecido até a inspeção.")


func _inspect_cargo_manifest(shipment_id: String) -> void:
	if bool(_game.call("_inspect_cargo_shipment", shipment_id)):
		_game.call("_mark_cargo_event_inspected", shipment_id)
		refresh(_game)


func _attack_cargo_shipment(shipment_id: String) -> void:
	_game.call("_attack_cargo_shipment", shipment_id)
	refresh(_game)


func _board_cargo_shipment(shipment_id: String) -> void:
	_game.call("_board_cargo_shipment", shipment_id)
	refresh(_game)


func _add_text(parent: Node, text: String) -> void:
	if text.is_empty():
		return
	var label := Label.new()
	label.text = text
	label.add_theme_color_override("font_color", Color("d6dfc3"))
	label.add_theme_font_size_override("font_size", 12 if _touch_enabled else 13)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(label)


func _style_button(button: Button) -> void:
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
	button.add_theme_constant_override("icon_max_width", 18)
	button.add_theme_font_size_override("font_size", 13)
	button.add_theme_color_override("font_color", Color("f6eed2"))
	button.add_theme_stylebox_override("normal", PanelStyle.make(Color("344b43"), Color("9cae83")))
	button.add_theme_stylebox_override("hover", PanelStyle.make(Color("496452"), Color("d2bb80")))
