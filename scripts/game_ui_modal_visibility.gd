extends RefCounted


static func apply(show_hud: bool, controls: Array[Control], settings_button: Control, stick: Control, actions: Control) -> void:
	for control in controls:
		if control != null:
			control.visible = show_hud
	if settings_button != null:
		settings_button.visible = show_hud
	if stick != null:
		stick.visible = show_hud
	if actions != null:
		actions.visible = show_hud
