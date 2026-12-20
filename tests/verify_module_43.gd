extends "res://tests/verify_module_42.gd"

const PixelActorArt = preload("res://scripts/pixel_actor_art.gd")
const PixelItemArt = preload("res://scripts/pixel_item_art.gd")


func _verify_core_13() -> bool:
	var player_down := PixelActorArt.player_texture(0, 0, false).get_image()
	var player_left := PixelActorArt.player_texture(1, 0, false).get_image()
	var player_action := PixelActorArt.player_texture(0, 1, true).get_image()
	if not _expect(player_down.get_size() == Vector2i(40, 52) and player_down.get_data() != player_left.get_data() and player_down.get_data() != player_action.get_data(), "Player art should have distinct facing and swing poses at a readable sprite size."):
		return false
	var item_ids: Array[String] = ["wood", "stone", "copper_ore", "stone_pickaxe", "belt", "circuit", "field_food"]
	var item_signatures: Array[PackedByteArray] = []
	for item_id in item_ids:
		var texture := PixelItemArt.texture_for(item_id)
		if not _expect(texture.get_size() == Vector2(16.0, 16.0), "Inventory item %s should use a compact 16×16 pixel icon." % item_id):
			return false
		item_signatures.append(texture.get_image().get_data())
	for index in range(item_signatures.size()):
		for other in range(index + 1, item_signatures.size()):
			if not _expect(item_signatures[index] != item_signatures[other], "Items should have distinct art instead of sharing a generic placeholder."):
				return false
	var machine_ids: Array[String] = ["drill", "belt", "belt_splitter", "belt_merger", "belt_crossing", "smelter"]
	var machine_signatures: Array[PackedByteArray] = []
	for machine_id in machine_ids:
		machine_signatures.append(PixelItemArt.texture_for(machine_id).get_image().get_data())
	for index in range(machine_signatures.size()):
		for other in range(index + 1, machine_signatures.size()):
			if not _expect(machine_signatures[index] != machine_signatures[other], "Factory buildings and belt junctions should be visually distinguishable."):
				return false
	var tree_image := PixelArt.tree_texture(0).get_image()
	if not _expect(tree_image.get_width() > 16 and tree_image.get_height() > 16, "A world tree should read as a canopy and trunk spanning more than one tile."):
		return false
	var grazer := PixelActorArt.creature_texture("grazer", 0, 2, 0, false).get_image()
	var skitter := PixelActorArt.creature_texture("skitter", 0, 2, 0, false).get_image()
	var stalker := PixelActorArt.creature_texture("stalker", 0, 2, 0, false).get_image()
	var hit_grazer := PixelActorArt.creature_texture("grazer", 0, 2, 0, true).get_image()
	if not _expect(grazer.get_size() == Vector2i(32, 32) and grazer.get_data() != skitter.get_data() and grazer.get_data() != stalker.get_data() and grazer.get_data() != hit_grazer.get_data(), "Creatures should have separate silhouettes and a visible hit flash."):
		return false
	var mobile_columns := InventoryPanelScript.backpack_columns_for_width(300.0, true)
	var mobile_slot_side := InventoryPanelScript.slot_side_for_width(300.0, true)
	var scaled_mobile_columns := InventoryPanelScript.backpack_columns_for_width(208.0, true)
	var scaled_mobile_slot_side := InventoryPanelScript.slot_side_for_width(208.0, true)
	if not _expect(mobile_columns == 5 and mobile_slot_side >= 48.0 and mobile_columns * mobile_slot_side + (mobile_columns - 1) * 2.0 <= 250.0 and scaled_mobile_columns == 3 and scaled_mobile_slot_side >= 48.0 and InventoryPanelScript.backpack_columns_for_width(1280.0, false) == 9 and InventoryPanelScript.slot_side_for_width(1280.0, false) == 40.0, "Backpack columns should reflow to 48 px mobile drag targets at normal and enlarged UI scales while retaining nine desktop columns."):
		return false
	var moved := InventoryPanelScript.move_stacks([{"item_id": "wood", "count": 3}, {}], 0, 1)
	var split := InventoryPanelScript.split_stack_amount([{"item_id": "wood", "count": 4}, {}], 0, 1)
	if not _expect((moved[0] as Dictionary).is_empty() and int((moved[1] as Dictionary).get("count", 0)) == 3 and int((split[0] as Dictionary).get("count", 0)) == 3 and int((split[1] as Dictionary).get("count", 0)) == 1, "Inventory stacks should move and split through the grid interaction model."):
		return false
	return true
