extends RefCounted

const PanelStyle = preload("res://scripts/ui_panel_style.gd")
const IconArt = preload("res://scripts/game_ui_icon_art.gd")


static func create(root: Control, toggle_callback: Callable, touch_enabled := false) -> Dictionary:
	var button := IconArt.create_button("help", "Ajuda", touch_enabled)
	button.pressed.connect(toggle_callback)
	root.add_child(button)
	var panel := PanelContainer.new()
	panel.visible = false
	panel.add_theme_stylebox_override("panel", PanelStyle.make(Color("1d2a2b", 0.98), Color("d2bb80")))
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	panel.add_child(column)
	var title := Label.new()
	title.text = "COMO JOGAR"
	title.add_theme_color_override("font_color", Color("f0d69c"))
	title.add_theme_font_size_override("font_size", 18)
	column.add_child(title)
	var instructions := Label.new()
	instructions.text = "MOVER · joystick esquerdo ou WASD\nCOLHER · toque/clique num recurso\nCONSTRUIR · escolha na barra e toque no terreno\nMOCHILA · confira itens e receitas\nCOMBATE · use as ações do lado direito\nSALTO · Alt ou ícone, com amuleto equipado"
	instructions.text += "\nROTAS · ícone no celular ou N após recuperar uma nave" if touch_enabled else "\nROTAS · pressione N depois de lançar ou recuperar uma nave"
	instructions.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	instructions.add_theme_color_override("font_color", Color("f2f0df"))
	instructions.add_theme_font_size_override("font_size", 14)
	column.add_child(instructions)
	var close := _button("Voltar ao jogo")
	close.pressed.connect(toggle_callback)
	column.add_child(close)
	return {"button": button, "panel": panel}


static func update_button(button: Button, is_open: bool) -> void:
	button.icon = IconArt.texture_for("close" if is_open else "help")
	button.tooltip_text = "Fechar ajuda" if is_open else "Ajuda"


static func _button(label: String) -> Button:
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
