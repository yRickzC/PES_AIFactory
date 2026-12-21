extends RefCounted

const HudLayout = preload("res://scripts/game_ui_layout.gd")
const GameUi = preload("res://scripts/game_ui.gd")


static func create(game: Node) -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 5
	game.add_child(canvas)
	var panel := Panel.new()
	game.set("hud_panel", panel)
	panel.position = Vector2(16.0, 16.0)
	panel.size = Vector2(660.0, 744.0)
	panel.visible = false
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.045, 0.055, 0.94)
	style.border_color = Color("b7c7a4")
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)
	canvas.add_child(panel)
	var label := Label.new()
	game.set("hud_label", label)
	label.position = Vector2(14.0, 10.0)
	label.size = Vector2(630.0, 724.0)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color", Color("f2f0df"))
	label.add_theme_font_size_override("font_size", 14)
	panel.add_child(label)
	var ui: Node = GameUi.new()
	game.set("game_ui", ui)
	game.add_child(ui)
	ui.connect("action_requested", Callable(game, "_on_mobile_action"))
	ui.call("setup", game, HudLayout.touch_available())
	var alarm := AudioStreamPlayer.new()
	alarm.name = "VillageRaidAlarm"
	alarm.stream = load("res://assets/audio/village_raid_alert.wav")
	alarm.bus = "SFX"
	game.set("raid_alarm_player", alarm)
	game.add_child(alarm)
