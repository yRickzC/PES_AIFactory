extends PanelContainer

signal action_requested(action: String)

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const PixelActorArt = preload("res://scripts/pixel_actor_art.gd")
const HudIconArt = preload("res://scripts/game_ui_icon_art.gd")

var _name_label: Label
var _role_label: Label
var _dialogue_label: Label
var _portrait: TextureRect
var _talk_button: Button
var _market_button: Button
var _work_button: Button
var _crew_button: Button
var _coerce_button: Button
var _close_button: Button
var _action_grid: GridContainer
var _touch_enabled := false
var _villager_id := ""


func setup(touch_enabled: bool) -> void:
	_touch_enabled = touch_enabled
	add_theme_stylebox_override("panel", PanelStyle.make(Color("e1d9b9", 0.99), Color("263c32")))
	mouse_filter = Control.MOUSE_FILTER_STOP
	var margin := MarginContainer.new()
	for key in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + key, 18 if not touch_enabled else 10)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)
	var heading := HBoxContainer.new()
	column.add_child(heading)
	var portrait_frame := PanelContainer.new()
	portrait_frame.custom_minimum_size = Vector2(82, 98) if not touch_enabled else Vector2(66, 78)
	portrait_frame.add_theme_stylebox_override("panel", PanelStyle.make(Color("244331"), Color("f0ca67")))
	heading.add_child(portrait_frame)
	_portrait = TextureRect.new()
	_portrait.custom_minimum_size = Vector2(74, 90) if not touch_enabled else Vector2(58, 72)
	_portrait.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_portrait.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_portrait.expand_mode = TextureRect.EXPAND_FIT_WIDTH_PROPORTIONAL
	_portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	portrait_frame.add_child(_portrait)
	var identity := VBoxContainer.new()
	identity.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identity.alignment = BoxContainer.ALIGNMENT_CENTER
	heading.add_child(identity)
	_name_label = _label("Morador", 21, Color("294b3d"))
	identity.add_child(_name_label)
	_role_label = _label("Aldeão", 12, Color("63735f"))
	identity.add_child(_role_label)
	var divider := HSeparator.new()
	column.add_child(divider)
	var dialogue_scroll := ScrollContainer.new()
	dialogue_scroll.name = "NpcDialogueScroll"
	dialogue_scroll.custom_minimum_size.y = 68.0 if touch_enabled else 72.0
	dialogue_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dialogue_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	dialogue_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	column.add_child(dialogue_scroll)
	_dialogue_label = _label("O morador observa você.", 16, Color("38493e"))
	_dialogue_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_dialogue_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dialogue_scroll.add_child(_dialogue_label)
	var crew_actions := GridContainer.new()
	crew_actions.columns = 2
	crew_actions.add_theme_constant_override("h_separation", 6)
	crew_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(crew_actions)
	_crew_button = _button("Tripulação")
	_crew_button.icon = HudIconArt.texture_for("crew")
	_crew_button.tooltip_text = "Recrutar este morador como tripulante."
	_crew_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_crew_button.pressed.connect(func(): action_requested.emit("npc_crew:" + _villager_id))
	crew_actions.add_child(_crew_button)
	_coerce_button = _button("Forçar")
	_coerce_button.icon = HudIconArt.texture_for("attack")
	_coerce_button.tooltip_text = "Forçar este morador a trabalhar."
	_coerce_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_coerce_button.pressed.connect(func(): action_requested.emit("npc_coerce:" + _villager_id))
	crew_actions.add_child(_coerce_button)
	_action_grid = GridContainer.new()
	_action_grid.name = "NpcActionGrid"
	_action_grid.columns = 4
	_action_grid.add_theme_constant_override("h_separation", 6)
	_action_grid.add_theme_constant_override("v_separation", 6)
	_action_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_child(_action_grid)
	_talk_button = _button("Conversar")
	_talk_button.icon = HudIconArt.texture_for("interact")
	_talk_button.tooltip_text = "Conversar e ouvir o pedido deste morador."
	_talk_button.add_theme_stylebox_override("normal", PanelStyle.make(Color("f3d27b"), Color("765b39")))
	_talk_button.pressed.connect(func(): action_requested.emit("npc_talk"))
	_market_button = _button("Banca")
	_market_button.icon = HudIconArt.texture_for("shop")
	_market_button.tooltip_text = "Abrir a banca para comprar e vender."
	_market_button.pressed.connect(func(): action_requested.emit("npc_market"))
	_work_button = _button("Contratar")
	_work_button.icon = HudIconArt.texture_for("drill")
	_work_button.tooltip_text = "Contratar ou dispensar este morador."
	_work_button.pressed.connect(func(): action_requested.emit("npc_work"))
	_close_button = _button("Fechar")
	_close_button.icon = HudIconArt.texture_for("close")
	_close_button.tooltip_text = "Fechar a conversa."
	_close_button.pressed.connect(func(): action_requested.emit("npc_close"))
	for button in [_talk_button, _market_button, _work_button, _close_button]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_action_grid.add_child(button)
	_update_action_columns()


func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		_update_action_columns()


func _update_action_columns() -> void:
	if _action_grid == null:
		return
	var columns := 2 if _touch_enabled and size.x < 400.0 else 4
	if _action_grid.columns != columns:
		_action_grid.columns = columns


func open(villager: Dictionary, work_status: String = "", crew_status: String = "", coercion_status: String = "") -> void:
	_villager_id = str(villager.get("id", ""))
	_name_label.text = str(villager.get("name", "Morador"))
	var role := str(villager.get("role", "farmer"))
	var species := str(villager.get("species_name", "Espécie nativa"))
	_role_label.text = "%s · %s · relação %d" % [species, _role_name(role), int(villager.get("relationship", 0))]
	_portrait.texture = PixelActorArt.villager_texture(villager, posmod(floori(float(Time.get_ticks_msec()) / 220.0), 2))
	_market_button.visible = role == "trader"
	_work_button.visible = ["blacksmith", "farmer"].has(role)
	_crew_button.visible = ["blacksmith", "farmer"].has(role)
	_crew_button.disabled = not crew_status.begins_with("Pronto:")
	_crew_button.tooltip_text = crew_status
	_coerce_button.visible = ["blacksmith", "farmer"].has(role) and (bool(villager.get("threatened", false)) or bool(villager.get("coerced", false)) or bool(villager.get("coercion_escaped", false)))
	_coerce_button.disabled = not coercion_status.begins_with("Pronto:")
	_coerce_button.text = "Forçar trabalho" if coercion_status.begins_with("Pronto:") else "Coagido" if bool(villager.get("coerced", false)) else "Já escapou" if bool(villager.get("coercion_escaped", false)) else "Indisponível"
	_coerce_button.tooltip_text = coercion_status
	var job_cell: Vector2i = villager.get("job_building_cell", Vector2i(-1, -1))
	_work_button.text = "Dispensar" if job_cell.x >= 0 and job_cell.y >= 0 else "Contratar"
	_work_button.tooltip_text = work_status
	var details: Array[String] = []
	if _work_button.visible and not work_status.is_empty():
		details.append(work_status)
	if _crew_button.visible and not crew_status.is_empty():
		details.append(crew_status)
	if not coercion_status.is_empty():
		details.append(coercion_status)
	_dialogue_label.text = _dialogue_for(villager) + ("\n\n" + "\n".join(details) if not details.is_empty() else "")
	_talk_button.text = "Conversar"
	_talk_button.tooltip_text = "Conversar e receber o pedido ou resposta do morador."


func _dialogue_for(villager: Dictionary) -> String:
	if bool(villager.get("hostile", false)):
		return "Está irritado com você e não quer conversar."
	var state := str(villager.get("request_state", "available"))
	match state:
		"available":
			return "Tenho um pedido que pode ajudar a nossa relação. Quer ouvir os detalhes?"
		"accepted":
			return "Ainda estou esperando %d %s." % [int(villager.get("request_quantity", 1)), str(villager.get("request_item", "recursos")).replace("_", " ")]
		"complete":
			return "Obrigado por me ajudar. A vila se lembra do que você fez."
		"abandoned":
			return "Prefiro manter distância depois do que aconteceu."
		_:
			return "A rotina do dia mantém a vila funcionando."


func _role_name(role: String) -> String:
	match role:
		"farmer": return "Fazendeiro"
		"blacksmith": return "Ferreiro"
		"trader": return "Comerciante"
		"scout": return "Batedor"
		_: return "Morador"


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
	button.custom_minimum_size = Vector2(92, 42) if not _touch_enabled else Vector2(76, 44)
	button.add_theme_constant_override("icon_max_width", 18)
	button.add_theme_color_override("font_color", Color("284333"))
	button.add_theme_stylebox_override("normal", PanelStyle.make(Color("edf0e4"), Color("718970")))
	button.add_theme_stylebox_override("hover", PanelStyle.make(Color("f4e4a7"), Color("59865f")))
	button.add_theme_stylebox_override("pressed", PanelStyle.make(Color("b9d48d"), Color("4b7354")))
	return button
