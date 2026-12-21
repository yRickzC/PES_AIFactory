extends "res://tests/verify_module_88.gd"

const BODY_IDS_59: Array[String] = ["moon_orbit", "dry_orbit", "temperate_orbit", "ice_orbit", "g2_moon_orbit", "g2_dry_orbit", "g2_temperate_orbit", "g2_ice_orbit"]


func _verify_core_59() -> bool:
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	game.set("world_seed", 184372)
	game.set("current_layer", "expedition")
	game.set("planetary_expedition_active", true)
	game.set("planetary_expedition_return_reserved", true)
	game.set("ship_orbital", true)
	game.set("ship_modules", _core59_test_modules())
	game.set("ship_fuel", 120)
	var survey_flags: Dictionary = {}
	for body_id in BODY_IDS_59:
		survey_flags[body_id] = true
	game.set("surveyed_body_ids", survey_flags)
	var inventory: Dictionary = game.get("inventory")
	inventory["stone_pickaxe"] = 1
	game.set("inventory", inventory)
	var home_position: Vector2 = game.get_node("Player").position
	var body_results: Array[Dictionary] = []
	var all_bodies_valid := true
	for body_index in range(BODY_IDS_59.size()):
		var result: Dictionary = _core59_audit_body(game, BODY_IDS_59[body_index], body_index)
		body_results.append(result)
		all_bodies_valid = all_bodies_valid and bool(result.get("ok", false))
	var saved_body_id: String = BODY_IDS_59.back()
	game.set("planetary_expedition_body_id", saved_body_id)
	game.set("planetary_expedition_layer", "surface")
	game.set("planetary_expedition_home_position", home_position)
	game.set("planetary_expedition_home_layer", "surface")
	game.set("ship_current_body_id", saved_body_id)
	var saved_expedition: Dictionary = game.call("_serialize_planetary_expedition")
	var saved_rows_match := _core59_saved_rows_match(saved_expedition, body_results)
	game.call("_deserialize_planetary_expedition", {"save_version": 51, "planetary_expedition": saved_expedition}, 51)
	var active_restored: bool = bool(game.get("planetary_expedition_active")) and str(game.get("planetary_expedition_body_id")) == saved_body_id
	var current_body_restored := _core59_loaded_vein_matches(game, body_results.back())
	var returned: bool = bool(game.call("_return_from_planetary_expedition"))
	var safe_return: bool = returned and not bool(game.get("planetary_expedition_active")) and str(game.get("current_layer")) == "surface" and game.get_node("Player").position == home_position
	game.set("planetary_expedition_body_id", BODY_IDS_59[0])
	game.call("_build_active_planetary_surface")
	var first_body_restored := _core59_loaded_vein_matches(game, body_results[0])
	game.queue_free()
	var success := all_bodies_valid and saved_rows_match and active_restored and current_body_restored and safe_return and first_body_restored
	if not success:
		print("0.128 multi-body vein audit: valid=%s rows=%s active=%s current=%s return=%s first=%s results=%s" % [all_bodies_valid, saved_rows_match, active_restored, current_body_restored, safe_return, first_body_restored, body_results])
	return _expect(success, "Update 0.129 should keep surface and cavern veins deterministic, linked, body-specific and persistent across all eight explorable bodies.")


func _core59_audit_body(game: Node, body_id: String, body_index: int) -> Dictionary:
	game.set("planetary_expedition_body_id", body_id)
	game.call("_build_active_planetary_surface")
	var first_surface: Dictionary = (game.get("planetary_expedition_surface") as Dictionary).duplicate(true)
	var first_cavern: Dictionary = (game.get("planetary_expedition_cavern") as Dictionary).duplicate(true)
	game.call("_build_active_planetary_surface")
	var second_surface: Dictionary = game.get("planetary_expedition_surface")
	var second_cavern: Dictionary = game.get("planetary_expedition_cavern")
	var deterministic: bool = first_surface.get("terrain", {}) == second_surface.get("terrain", {}) and first_surface.get("biomes", {}) == second_surface.get("biomes", {}) and first_surface.get("resources", {}) == second_surface.get("resources", {}) and first_cavern.get("terrain", {}) == second_cavern.get("terrain", {}) and first_cavern.get("rooms", []) == second_cavern.get("rooms", []) and first_cavern.get("resources", {}) == second_cavern.get("resources", {})
	var links_ok := _core59_links_are_valid(game, body_id)
	var surface_resources: Dictionary = (game.get("planetary_expedition_surface") as Dictionary).get("resources", {})
	var cavern_resources: Dictionary = (game.get("planetary_expedition_cavern") as Dictionary).get("resources", {})
	var source: Dictionary = cavern_resources if body_index % 2 == 0 else surface_resources
	var cells: Array = source.keys()
	var mined := false
	var vein_id := ""
	var remaining_after := -1
	if not cells.is_empty():
		var cell: Vector2i = cells[0]
		var deposit: Dictionary = source[cell]
		vein_id = str(deposit.get("vein_id", ""))
		var before := int(deposit.get("remaining", 0))
		game.set("planetary_expedition_layer", "cavern" if body_index % 2 == 0 else "surface")
		(game.get_node("Player") as Node2D).position = game.call("_cell_center", cell)
		mined = bool(game.call("_mine_cell", cell))
		remaining_after = before - 1
		mined = mined and before > 0 and _core59_vein_is_synced(game, vein_id, remaining_after)
	game.call("_save_active_planetary_surface")
	return {"ok": deterministic and links_ok and mined, "body_id": body_id, "vein_id": vein_id, "remaining": remaining_after, "deterministic": deterministic, "links": links_ok, "mined": mined}


func _core59_links_are_valid(game: Node, body_id: String) -> bool:
	var surface: Dictionary = game.get("planetary_expedition_surface")
	var cavern: Dictionary = game.get("planetary_expedition_cavern")
	var veins: Dictionary = surface.get("veins", {})
	var surface_resources: Dictionary = surface.get("resources", {})
	var cavern_resources: Dictionary = cavern.get("resources", {})
	if veins.is_empty() or surface_resources.size() != veins.size() or cavern_resources.is_empty():
		return false
	var surface_veins: Dictionary = {}
	for cell_variant in surface_resources:
		var deposit: Dictionary = surface_resources[cell_variant]
		var vein_id := str(deposit.get("vein_id", ""))
		if not veins.has(vein_id) or not vein_id.begins_with("vein_%s_" % body_id):
			return false
		surface_veins[vein_id] = true
	var cavern_veins: Dictionary = {}
	for cell_variant in cavern_resources:
		var deposit: Dictionary = cavern_resources[cell_variant]
		var vein_id := str(deposit.get("vein_id", ""))
		if not surface_veins.has(vein_id) or not veins.has(vein_id):
			return false
		var vein: Dictionary = veins[vein_id]
		if str(deposit.get("kind", "")) != str(vein.get("kind", "")) or int(deposit.get("remaining", -1)) != int(vein.get("remaining", -2)):
			return false
		cavern_veins[vein_id] = true
	return cavern_veins.size() == veins.size()


func _core59_vein_is_synced(game: Node, vein_id: String, remaining: int) -> bool:
	if vein_id.is_empty():
		return false
	var surface_resources: Dictionary = (game.get("planetary_expedition_surface") as Dictionary).get("resources", {})
	var cavern_resources: Dictionary = (game.get("planetary_expedition_cavern") as Dictionary).get("resources", {})
	var surface_match := false
	var cavern_match := false
	for deposit_variant in surface_resources.values():
		var deposit: Dictionary = deposit_variant
		if str(deposit.get("vein_id", "")) == vein_id:
			surface_match = int(deposit.get("remaining", -1)) == remaining
	for deposit_variant in cavern_resources.values():
		var deposit: Dictionary = deposit_variant
		if str(deposit.get("vein_id", "")) == vein_id:
			cavern_match = int(deposit.get("remaining", -1)) == remaining
	return surface_match and cavern_match


func _core59_saved_rows_match(saved: Dictionary, body_results: Array[Dictionary]) -> bool:
	var rows: Array = saved.get("worlds", [])
	for result in body_results:
		var vein_found := false
		for row_variant in rows:
			if not row_variant is Dictionary or str(row_variant.get("body_id", "")) != str(result.get("body_id", "")):
				continue
			for vein_variant in row_variant.get("veins", []):
				if vein_variant is Dictionary and str(vein_variant.get("id", "")) == str(result.get("vein_id", "")) and int(vein_variant.get("remaining", -1)) == int(result.get("remaining", -2)):
					vein_found = true
					break
			if vein_found:
				break
		if not vein_found:
			return false
	return true


func _core59_loaded_vein_matches(game: Node, result: Dictionary) -> bool:
	var veins: Dictionary = (game.get("planetary_expedition_surface") as Dictionary).get("veins", {})
	var vein_id := str(result.get("vein_id", ""))
	return veins.has(vein_id) and int(veins[vein_id].get("remaining", -1)) == int(result.get("remaining", -2)) and _core59_vein_is_synced(game, vein_id, int(result.get("remaining", -2)))


func _core59_test_modules() -> Dictionary:
	return {Vector2i.ZERO: "core", Vector2i(1, 0): "hull", Vector2i(2, 0): "engine", Vector2i(3, 0): "engine", Vector2i(4, 0): "engine", Vector2i(5, 0): "tank", Vector2i(6, 0): "tank", Vector2i(7, 0): "orbital_scanner", Vector2i(8, 0): "boarding_pod"}
