extends "res://tests/verify_module_08.gd"

func _verify_local_market(game: Node) -> bool:
	game.set("world_seed", 67120)
	game.call("_generate_world")
	game.set("current_layer", "surface")
	var player: Node2D = game.get_node("Player")
	var villagers: Dictionary = game.get("villagers")
	var trader_id := ""
	for villager_id in villagers:
		if str(villagers[villager_id].get("role", "")) == "trader":
			trader_id = str(villager_id)
			break
	if not _expect(not trader_id.is_empty(), "The seeded village should include a trader for the local market."):
		return false
	var trader: Dictionary = villagers[trader_id]
	player.position = Vector2(trader.get("position", Vector2.ZERO))
	var inventory: Dictionary = game.get("inventory")
	for item in inventory:
		inventory[item] = 0
	inventory["crop_seed"] = 1
	inventory["credits"] = 0
	game.set("inventory", inventory)
	game.set("market_open", false)
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")) and str(game.get("status_message")).contains("pedido"), "The trader should keep the market closed until the player completes its request."):
		return false
	player.position += Vector2(96.0, 0.0)
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")) and str(game.get("status_message")).contains("perto"), "The local market should require the player to stand near its trader."):
		return false
	player.position = Vector2(trader.get("position", Vector2.ZERO))
	trader["request_state"] = "complete"
	trader["relationship"] = 19
	villagers[trader_id] = trader
	game.set("villagers", villagers)
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")) and str(game.get("status_message")).contains("relação 20"), "The trader should require relationship 20 even if its request is complete."):
		return false
	trader["relationship"] = 20
	trader["threatened"] = true
	villagers[trader_id] = trader
	game.set("villagers", villagers)
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")), "A threatened trader should not open the market."):
		return false
	trader["threatened"] = false
	trader["hostile"] = true
	villagers[trader_id] = trader
	game.set("villagers", villagers)
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")), "A hostile trader should not open the market."):
		return false
	trader["hostile"] = false
	trader["sheltering"] = true
	villagers[trader_id] = trader
	game.set("villagers", villagers)
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")), "A trader sheltering from danger should not open the market."):
		return false
	trader["sheltering"] = false
	villagers[trader_id] = trader
	game.set("villagers", villagers)
	game.set("current_layer", "cave")
	game.call("_toggle_village_market")
	if not _expect(not bool(game.get("market_open")), "The village market should only be available on the surface."):
		return false
	game.set("current_layer", "surface")
	var market_event := InputEventKey.new()
	market_event.pressed = true
	market_event.keycode = KEY_O
	game.call("_input", market_event)
	if not _expect(bool(game.get("market_open")) and not player.is_processing(), "A trusted nearby trader should open the market and stop player movement."):
		return false
	var clock_before := float(game.get("world_clock"))
	game.call("_process", 3.0)
	if not _expect(is_equal_approx(float(game.get("world_clock")), clock_before), "The simulation should pause while the market is open."):
		return false
	var hud: Label = game.get("hud_label")
	if not _expect(hud.text.contains("Créditos: 0") and hud.text.contains("madeira") and hud.text.contains("Enter trocar 1"), "The market panel should show the balance, offers and keyboard controls."):
		return false
	market_event.keycode = KEY_TAB
	game.call("_input", market_event)
	if not _expect(str(game.get("market_side")) == "sell", "Tab should switch from buying to selling while the market is open."):
		return false
	market_event.keycode = KEY_UP
	game.call("_input", market_event)
	if not _expect(int(game.get("market_selection")) == 6, "The market selection should wrap upward through the expanded offer list."):
		return false
	market_event.keycode = KEY_DOWN
	game.call("_input", market_event)
	if not _expect(int(game.get("market_selection")) == 0, "The market selection should wrap downward through the offer list."):
		return false
	market_event.keycode = KEY_TAB
	game.call("_input", market_event)
	inventory = game.get("inventory")
	inventory["credits"] = 4
	game.set("inventory", inventory)
	market_event.keycode = KEY_ENTER
	game.call("_input", market_event)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("wood", 0)) == 1 and int(inventory.get("credits", -1)) == 0, "Buying one wood should debit exactly four credits and add one item."):
		return false
	inventory["credits"] = 3
	game.set("inventory", inventory)
	game.call("_input", market_event)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("wood", 0)) == 1 and int(inventory.get("credits", -1)) == 3, "An unaffordable purchase should leave the balance and inventory unchanged."):
		return false
	inventory["credits"] = 4
	game.set("inventory", inventory)
	game.set("market_selection", 3)
	game.call("_input", market_event)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("field_food", 0)) == 1 and int(inventory.get("credits", -1)) == 0, "Buying food should cost four credits and add one unit."):
		return false
	market_event.keycode = KEY_TAB
	game.call("_input", market_event)
	market_event.keycode = KEY_ENTER
	game.call("_input", market_event)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("field_food", 0)) == 0 and int(inventory.get("credits", -1)) == 2, "Buying food for four and selling it for two should lose credits, not create an arbitrage loop."):
		return false
	inventory["copper_plate"] = 1
	inventory["circuit"] = 1
	game.set("inventory", inventory)
	game.set("market_selection", 1)
	game.call("_input", market_event)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("copper_plate", 0)) == 0 and int(inventory.get("credits", -1)) == 7, "Selling a copper plate should add five credits and remove exactly one plate."):
		return false
	game.set("market_selection", 3)
	game.call("_input", market_event)
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("circuit", 0)) == 0 and int(inventory.get("credits", -1)) == 23, "Selling a circuit should add its listed value and consume one circuit."):
		return false
	market_event.keycode = KEY_ESCAPE
	game.call("_input", market_event)
	if not _expect(not bool(game.get("market_open")) and player.is_processing(), "Escape should close the market and restore player movement."):
		return false
	market_event.keycode = KEY_O
	game.call("_input", market_event)
	game.call("_input", market_event)
	if not _expect(not bool(game.get("market_open")) and player.is_processing(), "O should also toggle the market closed after opening it."):
		return false
	inventory = game.get("inventory")
	inventory["credits"] = 37
	game.set("inventory", inventory)
	game.call("_save_game")
	var save_file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not _expect(save_file != null, "Could not read the local market save."):
		return false
	var saved_payload: Variant = JSON.parse_string(save_file.get_as_text())
	save_file.close()
	if not _expect(saved_payload is Dictionary and int(saved_payload.get("save_version", 0)) == CURRENT_SAVE_VERSION and int(saved_payload.get("inventory", {}).get("credits", -1)) == 37, "The market balance should persist in save version 31."):
		return false
	game.set("market_open", false)
	game.call("_load_game")
	if not _expect(int((game.get("inventory") as Dictionary).get("credits", -1)) == 37 and not bool(game.get("market_open")), "Loading v26 should restore credits but keep the market interface closed."):
		return false
	var legacy_v10: Dictionary = (saved_payload as Dictionary).duplicate(true)
	legacy_v10["save_version"] = 10
	var legacy_inventory: Dictionary = legacy_v10.get("inventory", {}).duplicate(true)
	legacy_inventory.erase("credits")
	legacy_v10["inventory"] = legacy_inventory
	var legacy_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(legacy_file != null, "Could not create a save-version-10 market migration fixture."):
		return false
	legacy_file.store_string(JSON.stringify(legacy_v10))
	legacy_file.close()
	inventory = game.get("inventory")
	inventory["credits"] = 99
	game.set("inventory", inventory)
	game.call("_load_game")
	inventory = game.get("inventory")
	if not _expect(int(inventory.get("credits", -1)) == 0 and int(inventory.get("wood", 0)) == int(legacy_inventory.get("wood", 0)) and (game.get("villagers") as Dictionary).size() == 4, "A v10 save without credits should migrate to zero credits without losing inventory or villagers."):
		return false
	var invalid_payload: Dictionary = (saved_payload as Dictionary).duplicate(true)
	var invalid_inventory: Dictionary = invalid_payload.get("inventory", {}).duplicate(true)
	invalid_inventory["credits"] = -12
	invalid_payload["inventory"] = invalid_inventory
	var invalid_file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not _expect(invalid_file != null, "Could not create an invalid-credit migration fixture."):
		return false
	invalid_file.store_string(JSON.stringify(invalid_payload))
	invalid_file.close()
	game.call("_load_game")
	if not _expect(int((game.get("inventory") as Dictionary).get("credits", -1)) == 0, "Loading a negative credit balance should clamp it to zero."):
		return false
	return true
