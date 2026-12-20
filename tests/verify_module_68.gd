extends "res://tests/verify_module_67.gd"

const HudIconArt = preload("res://scripts/game_ui_icon_art.gd")
const ActionIds := ["attack", "interact", "dodge", "skill", "cave", "eat", "jump", "routes"]
const ActionLabels := {"attack": "Atacar", "interact": "Usar", "dodge": "Esquiva", "skill": "Poder", "cave": "Caverna", "eat": "Comer", "jump": "Salto", "routes": ""}
const BuildIds := ["drill", "belt", "smelter", "advanced_drill", "wall", "watchtower", "settlement_beacon", "residential_house", "rover", "farm_plot", "pumpjack", "cooler"]


func _verify_core_38() -> bool:
	var art_ok := true
	for icon_id in ActionIds + BuildIds:
		var icon: Texture2D = HudIconArt.texture_for(icon_id)
		art_ok = art_ok and icon != null and icon.get_size() == Vector2(16.0, 16.0)
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	var touch_ui: Node = (load("res://scripts/game_ui.gd") as Script).new()
	root.add_child(touch_ui)
	touch_ui.call("setup", game, true)
	await process_frame
	var action_buttons: Dictionary = touch_ui.get("_action_buttons")
	var actions_ok := action_buttons.size() == ActionIds.size()
	for action_id in ActionIds:
		var button: Button = action_buttons.get(action_id)
		actions_ok = actions_ok and button != null and button.icon != null and button.text == ActionLabels[action_id] and not button.tooltip_text.is_empty()
	var build_buttons: Dictionary = touch_ui.get("_build_buttons")
	var builds_ok := build_buttons.size() == BuildIds.size()
	for build_id in BuildIds:
		var button: Button = build_buttons.get(build_id)
		builds_ok = builds_ok and button != null and button.icon != null and button.text == HudIconArt.short_label(build_id) and not button.tooltip_text.is_empty()
	var signal_payload := {"action": ""}
	touch_ui.action_requested.connect(func(action: String): signal_payload["action"] = action)
	(action_buttons["attack"] as Button).emit_signal("pressed")
	var activation_ok: bool = signal_payload["action"] == "attack"
	var width_ok := is_equal_approx(float((action_buttons["attack"] as Button).custom_minimum_size.x), 86.0)
	var compact_layout: Dictionary = HudLayout.calculate(Vector2(480.0, 320.0), true)
	var compact_no_overlap: bool = compact_layout["buildbar"].position.y >= compact_layout["status"].end.y and compact_layout["hotbar"].position.y >= compact_layout["buildbar"].end.y and compact_layout["actions"].position.y >= compact_layout["hotbar"].end.y and compact_layout["actions"].position.y >= compact_layout["buildbar"].end.y and compact_layout["actions"].end.y <= 320.0
	touch_ui.queue_free()
	game.queue_free()
	await process_frame
	return _expect(art_ok and actions_ok and builds_ok and activation_ok and width_ok and compact_no_overlap, "The touch HUD should show 16px action/building icons with concise labels, accessible tooltips and no compact-screen overlap (art=%s actions=%s builds=%s active=%s width=%s compact=%s)." % [art_ok, actions_ok, builds_ok, activation_ok, width_ok, compact_no_overlap])
