extends "res://tests/verify_module_98.gd"


func _verify_core_68() -> bool:
	var game: Node = await _city_test_game()
	game.set("world_seed", 77421)
	game.set("ship_modules", {
		Vector2i.ZERO: "core",
		Vector2i(1, 0): "hull",
		Vector2i(2, 0): "engine",
		Vector2i(1, 1): "tank",
		Vector2i(2, 1): "cargo_hold",
		Vector2i(3, 1): "crew_quarters",
		Vector2i(3, 0): "orbital_foundry",
		Vector2i(4, 0): "engine",
		Vector2i(5, 0): "engine",
		Vector2i(6, 0): "engine",
	})
	game.set("ship_finishes", {})
	var crew: Array = game.get("ship_crew")
	crew.clear()
	crew.append({"id": "manifest_smith", "name": "Mira", "role": "blacksmith", "species_name": "Liri"})
	game.set("ship_orbital", true)
	game.set("ship_fuel", 3)
	game.set("ship_current_body_id", "home_orbit")
	game.set("ship_visited_bodies", {"home_orbit": true})
	game.set("orbital_survey_unlocked", true)
	game.set("shipyard_open", true)
	var inventory: Dictionary = game.get("inventory")
	inventory["iron_ore"] = 1
	game.set("inventory", inventory)
	var loaded := bool(game.call("_transfer_item_to_ship", "iron_ore"))
	game.call("_select_ship_route_destination", "moon_orbit")
	game.call("_travel_to_selected_ship_route")
	var traveled := str(game.get("ship_current_body_id")) == "moon_orbit"
	var delivered := bool(game.call("_transfer_item_from_ship", "iron_ore"))
	var manifest: Object = game.get("ship_cargo_manifest")
	var history: Array = manifest.get("history")
	var first_route: Dictionary = history[0] if not history.is_empty() else {}
	var delivery_ok := delivered and str(first_route.get("origin_body_id", "")) == "home_orbit" and str(first_route.get("destination_body_id", "")) == "moon_orbit" and str(first_route.get("result", "")) == "delivered"
	inventory = game.get("inventory")
	inventory["iron_ore"] = 1
	inventory["carbon_ore"] = 1
	game.set("inventory", inventory)
	var inputs_loaded := bool(game.call("_transfer_item_to_ship", "iron_ore")) and bool(game.call("_transfer_item_to_ship", "carbon_ore"))
	game.call("_advance_ship_foundry", 3.1)
	manifest = game.get("ship_cargo_manifest")
	history = manifest.get("history")
	var processed_count := 0
	for row_variant in history:
		var row: Dictionary = row_variant
		if str(row.get("result", "")) == "processed" and str(row.get("processed_as", "")) == "steel_plate" and str(row.get("destination_body_id", "")) == "moon_orbit":
			processed_count += 1
	var foundry_cargo: Dictionary = game.get("ship_cargo")
	var foundry_ok := inputs_loaded and processed_count == 2 and int(foundry_cargo.get("steel_plate", 0)) == 1
	var summary := str(game.call("_ship_cargo_manifest_summary"))
	var design: Dictionary = game.call("_serialize_ship_design")
	var save_ok := (design.get("cargo_manifest", {}).get("history", []) as Array).size() == 3 and summary.to_lower().contains("chapa de aço")
	game.set("ship_cargo", {})
	game.call("_deserialize_ship_design", {"ship_design": design}, CURRENT_SAVE_VERSION)
	manifest = game.get("ship_cargo_manifest")
	var reloaded_history: Array = manifest.get("history")
	var reload_ok := int((game.get("ship_cargo") as Dictionary).get("steel_plate", 0)) == 1 and reloaded_history.size() == 3
	var legacy_design: Dictionary = design.duplicate(true)
	legacy_design.erase("cargo_manifest")
	legacy_design["cargo"] = {"iron_ore": 2}
	game.call("_deserialize_ship_design", {"ship_design": legacy_design}, CURRENT_SAVE_VERSION - 1)
	manifest = game.get("ship_cargo_manifest")
	var legacy_ok := int((game.get("ship_cargo") as Dictionary).get("iron_ore", 0)) == 2 and (manifest.get("active_lots") as Array).is_empty() and (manifest.get("history") as Array).is_empty()
	game.queue_free()
	return _expect(loaded and traveled and delivery_ok and foundry_ok and save_ok and reload_ok and legacy_ok, "Update 0.138 should record real player cargo origin, orbital delivery and foundry processing; save/reload the manifest and preserve legacy cargo without inventing lots (loaded=%s traveled=%s delivery=%s foundry=%s save=%s reload=%s legacy=%s)." % [loaded, traveled, delivery_ok, foundry_ok, save_ok, reload_ok, legacy_ok])
