extends "res://tests/verify_module_24.gd"


func _verify_ship_workshop(game: Node) -> bool:
	game.set("current_layer", "surface")
	game.set("orbital_survey_unlocked", false)
	game.set("orbital_map_active", false)
	game.set("ship_modules", {})
	game.set("ship_finishes", {})
	game.set("ship_fuel", 0)
	game.set("ship_orbital", false)
	game.set("shipyard_open", false)
	var pad_cell: Vector2i = game.get("spawn_cell") + Vector2i(5, 4)
	game.set("buildings", {pad_cell: _test_factory_building("orbital_launch_pad")})
	game.get_node("Player").position = _cell_center(pad_cell)
	var inventory: Dictionary = {
		"circuit": 1,
		"silicon_wafer": 1,
		"steel_plate": 5,
		"structural_alloy": 1,
		"nichrome_bar": 1,
		"bronze_bar": 1,
		"aluminum_plate": 2,
		"refined_fuel": 6,
	}
	game.set("inventory", inventory)
	game.call("_open_ship_workshop", pad_cell)
	if not _expect(not bool(game.get("shipyard_open")) and (game.get("inventory") as Dictionary) == inventory, "The ship workshop should stay locked until the orbital survey satellite launches."):
		return false
	game.set("orbital_survey_unlocked", true)
	game.call("_open_ship_workshop", pad_cell)
	var workshop: CanvasLayer = game.get("ship_workshop_ui")
	if not _expect(bool(game.get("shipyard_open")) and workshop.visible and (workshop.get("_panel") as Control).visible, "The launch pad should open a visible, touch-ready ship workshop after the satellite unlock."):
		return false
	var part_buttons: Dictionary = workshop.get("_part_buttons")
	(part_buttons["core"] as Button).emit_signal("pressed")
	if not _expect(str(game.get("status_message")).contains("2 circuito") or str(game.get("status_message")).contains("circuito"), "Selecting a ship part should explain its ingredient cost."):
		return false
	if not _press_ship_cell(workshop, game, Vector2i.ZERO):
		return false
	if not _expect((game.get("ship_modules") as Dictionary).is_empty() and int((game.get("inventory") as Dictionary).get("circuit", -1)) == 1 and str(game.get("status_message")).contains("Faltam materiais"), "A missing core ingredient should leave the grid and inventory unchanged."):
		return false
	inventory["circuit"] = 2
	game.set("inventory", inventory)
	if not _press_ship_cell(workshop, game, Vector2i.ZERO):
		return false
	if not _expect(str((game.get("ship_modules") as Dictionary).get(Vector2i.ZERO, "")) == "core" and int((game.get("inventory") as Dictionary).get("circuit", -1)) == 0, "Touching the center cell should install the unique core and charge its materials."):
		return false
	var launch_button: Button = workshop.get("_launch_button")
	launch_button.emit_signal("pressed")
	if not _expect(not bool(game.get("ship_orbital")) and str(game.get("status_message")).contains("1 casco"), "An incomplete ship should not launch and should explain its missing flight parts."):
		return false
	(part_buttons["core"] as Button).emit_signal("pressed")
	if not _press_ship_cell(workshop, game, Vector2i(1, 0)):
		return false
	if not _expect((game.get("ship_modules") as Dictionary).size() == 1, "The core should remain unique and cannot be moved away from the grid origin."):
		return false
	(part_buttons["hull"] as Button).emit_signal("pressed")
	if not _press_ship_cell(workshop, game, Vector2i(3, 3)):
		return false
	if not _expect((game.get("ship_modules") as Dictionary).size() == 1 and int((game.get("inventory") as Dictionary).get("steel_plate", 0)) == 5, "A disconnected ship part should be rejected without consuming materials."):
		return false
	if not _press_ship_cell(workshop, game, Vector2i(1, 0)):
		return false
	(part_buttons["engine"] as Button).emit_signal("pressed")
	if not _press_ship_cell(workshop, game, Vector2i(2, 0)):
		return false
	(part_buttons["tank"] as Button).emit_signal("pressed")
	if not _press_ship_cell(workshop, game, Vector2i(1, 1)):
		return false
	var stats: Dictionary = game.call("_ship_stats")
	if not _expect(bool(stats["ready"]) and int(stats["mass"]) == 12 and int(stats["thrust"]) == 12 and int(stats["capacity"]) == 4, "A connected core, hull, engine and tank should display a valid mass, thrust and fuel capacity."):
		return false
	(workshop.get("_remove_button") as Button).emit_signal("pressed")
	if not _press_ship_cell(workshop, game, Vector2i(1, 0)):
		return false
	if not _expect((game.get("ship_modules") as Dictionary).size() == 4 and str(game.get("status_message")).contains("separaria"), "Removing a structural link should be rejected when it would orphan other ship parts."):
		return false
	if not _press_ship_cell(workshop, game, Vector2i(1, 1)):
		return false
	if not _expect((game.get("ship_modules") as Dictionary).size() == 3 and int((game.get("inventory") as Dictionary).get("aluminum_plate", -1)) == 1, "Removing a connected tank should return only the rounded-down half-cost refund."):
		return false
	inventory = game.get("inventory")
	inventory["steel_plate"] = 1
	inventory["aluminum_plate"] = 2
	game.set("inventory", inventory)
	(part_buttons["tank"] as Button).emit_signal("pressed")
	if not _press_ship_cell(workshop, game, Vector2i(1, 1)):
		return false
	game.call("_build_ship_module", Vector2i(17, 0), "hull")
	if not _expect((game.get("ship_modules") as Dictionary).size() == 4 and str(game.get("status_message")).contains("limite"), "The configured ship grid boundary should reject an out-of-range part."):
		return false
	stats = game.call("_ship_stats")
	var original_stats := stats.duplicate(true)
	(workshop.get("_visual_button") as Button).emit_signal("pressed")
	(workshop.get("_finish_buttons") as Array)[2].emit_signal("pressed")
	if not _press_ship_cell(workshop, game, Vector2i.ZERO):
		return false
	if not _expect(int((game.get("ship_finishes") as Dictionary).get(Vector2i.ZERO, -1)) == 2 and game.call("_ship_stats") == original_stats, "Changing a visual finish should persist without changing flight stats."):
		return false
	(workshop.get("_refuel_button") as Button).emit_signal("pressed")
	if not _expect(int(game.get("ship_fuel")) == 4 and int((game.get("inventory") as Dictionary).get("refined_fuel", -1)) == 2, "Touch refueling should transfer fuel only up to the installed tank capacity."):
		return false
	(workshop.get("_launch_button") as Button).emit_signal("pressed")
	if not _expect(bool(game.get("ship_orbital")) and not bool(game.get("shipyard_open")) and int(game.get("ship_fuel")) == 3, "Touch launch should consume one fuel unit and lock the ship design in orbit."):
		return false
	var launched_modules: Dictionary = (game.get("ship_modules") as Dictionary).duplicate(true)
	game.call("_build_ship_module", Vector2i(3, 0), "hull")
	game.call("_select_ship_finish", 0)
	if not _expect((game.get("ship_modules") as Dictionary) == launched_modules and int((game.get("ship_finishes") as Dictionary).get(Vector2i.ZERO, -1)) == 2, "The orbital ship design should be read-only after launch."):
		return false
	(workshop.get("_map_button") as Button).emit_signal("pressed")
	if not _expect(bool(game.get("orbital_map_active")), "The orbital map action should show the launched ship's planet view."):
		return false
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "The ship workshop save should be readable."):
		return false
	var payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(payload is Dictionary and int(payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and bool(payload.get("ship_design", {}).get("orbital", false)) and str(payload.get("ship_design", {}).get("deck", "")) == "visual", "The current save should store the modular ship, finish, fuel, orbital state and active deck."):
		return false
	game.call("_load_game")
	if not _expect(bool(game.get("ship_orbital")) and not bool(game.get("orbital_map_active")) and int(game.get("ship_fuel")) == 3 and str(game.get("shipyard_deck")) == "visual" and int((game.get("ship_finishes") as Dictionary).get(Vector2i.ZERO, -1)) == 2, "Loading the current save should restore the ship design and finish while closing the map camera."):
		return false
	var legacy_payload: Dictionary = (payload as Dictionary).duplicate(true)
	legacy_payload["save_version"] = 36
	legacy_payload.erase("ship_design")
	save_file = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(save_file != null, "Could not write the v36 ship migration fixture."):
		return false
	save_file.store_string(JSON.stringify(legacy_payload))
	save_file.close()
	game.call("_load_game")
	if not _expect((game.get("ship_modules") as Dictionary).is_empty() and not bool(game.get("ship_orbital")) and bool(game.get("orbital_survey_unlocked")), "Loading a v36 save should keep the satellite unlock and start with no ship design."):
		return false
	return true


func _press_ship_cell(workshop: CanvasLayer, game: Node, cell: Vector2i) -> bool:
	var bounds: Array = game.call("_ship_grid_bounds")
	var columns := int(bounds[1]) - int(bounds[0]) + 1
	var child_index := (cell.y - int(bounds[2])) * columns + cell.x - int(bounds[0])
	var board: GridContainer = workshop.get("_board")
	if child_index < 0 or child_index >= board.get_child_count():
		return _expect(false, "The ship grid should expose the requested touch cell.")
	(board.get_child(child_index) as Button).emit_signal("pressed")
	return true
