extends "res://tests/verify_module_26.gd"

const HudLayout = preload("res://scripts/game_ui_layout.gd")


func _verify_mobile_interface(game: Node) -> bool:
	for viewport in [Vector2(320.0, 480.0), Vector2(480.0, 320.0)]:
		var layout: Dictionary = HudLayout.calculate(viewport, true)
		for key in ["status", "inventory", "help", "hotbar", "stick", "actions", "inventory_panel", "help_panel"]:
			var rect: Rect2 = layout[key]
			if not _expect(rect.position.x >= 0.0 and rect.position.y >= 0.0 and rect.end.x <= viewport.x and rect.end.y <= viewport.y, "Mobile %s should stay inside the %s viewport." % [key, viewport]):
				return false
		if not _expect(not layout["status"].intersects(layout["inventory"]) and not layout["inventory"].intersects(layout["help"]) and not layout["hotbar"].intersects(layout["stick"]) and not layout["hotbar"].intersects(layout["actions"]) and not layout["stick"].intersects(layout["actions"]), "Mobile controls and top UI should not overlap at %s." % viewport):
			return false
	var desktop: Dictionary = HudLayout.calculate(Vector2(1280.0, 720.0), false)
	if not _expect(desktop["hotbar"].position.y > desktop["status"].end.y and desktop["hotbar"].end.y <= 720.0, "The desktop hotbar should stay below the status and within the screen."):
		return false
	var touch_ui_script: Script = load("res://scripts/game_ui.gd")
	var touch_ui: Node = touch_ui_script.new()
	game.add_child(touch_ui)
	touch_ui.call("setup", game, true)
	var emitted_actions: Array[String] = []
	touch_ui.connect("action_requested", func(action: String): emitted_actions.append(action))
	var touch_stick: Control = touch_ui.get("_stick")
	var touch_start := InputEventScreenTouch.new()
	touch_start.pressed = true
	touch_start.position = touch_stick.size * 0.5 + Vector2(0.0, -float(touch_stick.get("_radius")) * 0.65)
	touch_stick.call("_gui_input", touch_start)
	var moved_direction := player_direction(game)
	if not _expect(moved_direction.y < -0.5 and touch_ui.get("_action_pad").get_child_count() == 8, "The mobile joystick should move immediately and expose the direct action buttons, including leap and orbital routes."):
		return false
	var touch_release := InputEventScreenTouch.new()
	touch_release.pressed = false
	touch_release.position = Vector2.ZERO
	touch_stick.call("_gui_input", touch_release)
	if not _expect(player_direction(game) == Vector2.ZERO, "Releasing the mobile joystick should stop movement."):
		return false
	(touch_ui.get("_action_pad").get_child(0) as Button).pressed.emit()
	if not _expect(emitted_actions == ["attack"], "The touch attack button should emit the same named action as desktop combat."):
		return false
	var ui: Node = game.get("game_ui")
	var player: Node = game.get_node("Player")
	if not _expect(not bool(game.get("hud_panel").visible), "The long debug panel should start closed."):
		return false
	game.call("_refresh_hud")
	if not _expect((game.get("hud_label") as Label).text.contains("0.58"), "The optional debug panel should show the current 0.58 build number."):
		return false
	ui.call("_on_move_direction", Vector2(0.7, 0.7))
	var inventory_button: Button = ui.get("_inventory_button")
	inventory_button.pressed.emit()
	var reset_direction: Vector2 = player.get("touch_direction")
	if not _expect(bool(ui.call("is_modal_open")) and reset_direction == Vector2.ZERO, "Opening the backpack should stop a held joystick and pause player controls."):
		return false
	var position_before_pause: Vector2 = player.position
	player.call("set_touch_direction", Vector2.RIGHT)
	player.call("_process", 0.1)
	if not _expect(player.position == position_before_pause and player_direction(game) == Vector2.ZERO, "Player movement should remain paused while the backpack is open."):
		return false
	var escape := InputEventKey.new()
	escape.pressed = true
	escape.keycode = KEY_ESCAPE
	game.call("_input", escape)
	if not _expect(not bool(ui.call("is_modal_open")), "Escape should close the backpack and return to play."):
		return false
	var help_button: Button = ui.get("_help_button")
	help_button.pressed.emit()
	if not _expect(bool(ui.call("is_modal_open")) and bool(ui.get("_help_panel").visible), "The visible help button should open the short how-to-play panel."):
		return false
	game.call("_input", escape)
	var build_buttons: Dictionary = ui.get("_build_buttons")
	(build_buttons["drill"] as Button).pressed.emit()
	if not _expect(str(game.get("selected_building")) == "drill", "A hotbar tap should select the matching build action."):
		return false
	var lava := PixelArt.terrain_texture("lava", "volcanic", 0).get_image()
	var rock := PixelArt.terrain_texture("rock", "forest", 0).get_image()
	var magma_pixels := 0
	var orange_rock_pixels := 0
	for y in range(16):
		for x in range(16):
			var lava_color := lava.get_pixel(x, y)
			var rock_color := rock.get_pixel(x, y)
			if lava_color.r > 0.9 and lava_color.g > 0.65:
				magma_pixels += 1
			if rock_color.r > 0.75 and rock_color.g < 0.5:
				orange_rock_pixels += 1
	if not _expect(lava.get_size() == Vector2i(16, 16) and rock.get_size() == Vector2i(16, 16) and magma_pixels >= 8 and orange_rock_pixels == 0, "Lava and rock should be distinct 16×16 pixel-art textures."):
		return false
	touch_ui.queue_free()
	return true


func player_direction(game: Node) -> Vector2:
	return game.get_node("Player").get("touch_direction")
