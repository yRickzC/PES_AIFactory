extends "res://tests/verify_module_54.gd"

const ExpeditionCavernGen = preload("res://scripts/planetary_expedition_cavern.gd")


func _verify_core_25() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("world_seed", 91427)
	game.set("planetary_expedition_body_id", "moon_orbit")
	game.set("surveyed_body_ids", {"moon_orbit": true})
	game.call("_build_active_planetary_surface")
	var surface: Dictionary = game.get("planetary_expedition_surface")
	var first_cavern: Dictionary = game.get("planetary_expedition_cavern")
	var generator = ExpeditionCavernGen.new()
	var repeated_cavern: Dictionary = generator.generate(91427, "moon_orbit", surface, 80)
	var terrain_stable: bool = first_cavern.get("terrain", {}) == repeated_cavern.get("terrain", {}) and first_cavern.get("rooms", []) == repeated_cavern.get("rooms", []) and first_cavern.get("surface_entrance", Vector2i.ZERO) == repeated_cavern.get("surface_entrance", Vector2i.ONE)
	var rooms_reachable := _expedition_rooms_reachable(first_cavern)
	var vein_count := (surface.get("veins", {}) as Dictionary).size()
	var cave_resources: Dictionary = first_cavern.get("resources", {})
	var mine_cell := Vector2i(-1, -1)
	for cell_variant in cave_resources:
		mine_cell = cell_variant
		break

	game.set("planetary_expedition_active", true)
	game.set("planetary_expedition_return_reserved", true)
	game.set("current_layer", "expedition")
	var inventory: Dictionary = game.get("inventory")
	inventory["stone_pickaxe"] = 1
	game.set("inventory", inventory)
	game.get_node("Player").position = game.call("_cell_center", first_cavern.get("surface_entrance", Vector2i.ZERO))
	game.call("_ensure_planetary_expedition_ui")
	var ui: Node = game.get("planetary_expedition_ui")
	ui.call("open", "moon_orbit")
	(ui.get("_layer_button") as Button).emit_signal("pressed")
	var entered_cavern: bool = str(game.get("planetary_expedition_layer")) == "cavern" and bool(game.call("is_walkable", game.get_node("Player").position))
	var resources_after_entry: Dictionary = game.get("planetary_expedition_cavern").get("resources", {})
	var deposit: Dictionary = resources_after_entry.get(mine_cell, {})
	var vein_id := str(deposit.get("vein_id", ""))
	var remaining_before := int((game.get("planetary_expedition_surface").get("veins", {}) as Dictionary).get(vein_id, {}).get("remaining", -1))
	game.get_node("Player").position = game.call("_cell_center", mine_cell)
	var inventory_before := int((game.get("inventory") as Dictionary).get(str(deposit.get("kind", "")), 0))
	var mined := bool(game.call("_mine_cell", mine_cell))
	var surface_resources: Dictionary = game.get("planetary_expedition_surface").get("resources", {})
	var surface_remaining := -1
	for surface_cell in surface_resources:
		var surface_deposit: Dictionary = surface_resources[surface_cell]
		if str(surface_deposit.get("vein_id", "")) == vein_id:
			surface_remaining = int(surface_deposit.get("remaining", -1))
	var cavern_remaining := int((game.get("planetary_expedition_cavern").get("resources", {}) as Dictionary).get(mine_cell, {}).get("remaining", -1))
	var synced_mining: bool = mined and remaining_before > 0 and surface_remaining == remaining_before - 1 and cavern_remaining == remaining_before - 1 and int((game.get("inventory") as Dictionary).get(str(deposit.get("kind", "")), 0)) == inventory_before + 1

	game.get_node("Player").position = game.call("_cell_center", first_cavern.get("spawn", Vector2i.ZERO))
	ui.call("refresh")
	(ui.get("_layer_button") as Button).emit_signal("pressed")
	var exited_cavern: bool = str(game.get("planetary_expedition_layer")) == "surface" and game.get_node("Player").position == game.call("_cell_center", first_cavern.get("surface_entrance", Vector2i.ZERO))
	ui.call("refresh")
	(ui.get("_layer_button") as Button).emit_signal("pressed")
	game.get_node("Player").position = game.call("_cell_center", first_cavern.get("spawn", Vector2i.ZERO))
	var saved: Dictionary = game.call("_serialize_planetary_expedition")
	var saved_layer_ok := str(saved.get("layer", "")) == "cavern"
	var saved_vein_count := 0
	for row_variant in saved.get("worlds", []):
		if row_variant is Dictionary and str(row_variant.get("body_id", "")) == "moon_orbit":
			saved_vein_count = (row_variant.get("veins", []) as Array).size()
	game.set("ship_orbital", true)
	game.set("ship_current_body_id", "moon_orbit")
	game.set("ship_modules", _expedition_test_modules(true))
	game.set("ship_fuel", 100)
	game.call("_deserialize_planetary_expedition", {"save_version": 51, "planetary_expedition": saved}, 51)
	var loaded_veins: Dictionary = (game.get("planetary_expedition_surface") as Dictionary).get("veins", {})
	var loaded_remaining := int(loaded_veins.get(vein_id, {}).get("remaining", -1))
	var load_ok: bool = bool(game.get("planetary_expedition_active")) and str(game.get("planetary_expedition_layer")) == "cavern" and bool(game.call("is_walkable", game.get_node("Player").position)) and loaded_remaining == remaining_before - 1
	game.queue_free()
	return _expect(terrain_stable and rooms_reachable and vein_count > 0 and entered_cavern and synced_mining and exited_cavern and saved_layer_ok and saved_vein_count == vein_count and load_ok, "Update 0.84 should build a deterministic connected cavern, share one mineral reserve between surface and cave, expose touch controls and restore layer/mining state in save v51.")


func _expedition_rooms_reachable(cavern: Dictionary) -> bool:
	var terrain: Dictionary = cavern.get("terrain", {})
	var size := int(cavern.get("size", 0))
	var queue: Array[Vector2i] = [cavern.get("spawn", Vector2i.ZERO)]
	var visited: Dictionary = {queue[0]: true}
	var directions: Array[Vector2i] = [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP]
	var head := 0
	while head < queue.size():
		var cell := queue[head]
		head += 1
		for direction in directions:
			var next := cell + direction
			if next.x < 0 or next.y < 0 or next.x >= size or next.y >= size or visited.has(next) or int(terrain.get(next, 2)) != 0:
				continue
			visited[next] = true
			queue.append(next)
	for center_variant in cavern.get("rooms", []):
		if not visited.has(center_variant):
			return false
	return true
