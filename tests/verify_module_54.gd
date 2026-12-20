extends "res://tests/verify_module_53.gd"

const VisualPixelArt = preload("res://scripts/pixel_art.gd")
const PixelPlayerArt = preload("res://scripts/pixel_player_art.gd")
const VisualActorArt = preload("res://scripts/pixel_actor_art.gd")
const PixelToolArt = preload("res://scripts/pixel_tool_art.gd")
const VisualInventoryPanelScript = preload("res://scripts/inventory_panel.gd")
const NpcDialogueScript = preload("res://scripts/npc_dialogue_panel.gd")
const PanelStyle = preload("res://scripts/ui_panel_style.gd")


func _verify_core_24() -> bool:
	var player_texture: Texture2D = PixelPlayerArt.texture_for(0, 0, false)
	var tree_texture: Texture2D = VisualPixelArt.tree_texture(7)
	var pickaxe_texture: Texture2D = PixelToolArt.texture_for("stone_pickaxe")
	if not _expect(player_texture.get_size() == Vector2(40, 52), "The player should render with a human-sized 40×52 pixel sprite."):
		return false
	if not _expect(tree_texture.get_size() == Vector2(32, 40) and pickaxe_texture.get_size() == Vector2(16, 20), "Tree and held-tool sprites should retain their crisp pixel-art dimensions."):
		return false
	var creature_shapes: Array[Texture2D] = [
		VisualActorArt.creature_texture("grazer", 0, 91),
		VisualActorArt.creature_texture("skitter", 1, 92),
		VisualActorArt.creature_texture("stalker", 2, 93),
	]
	var shapes_distinct := true
	for left in range(creature_shapes.size()):
		for right in range(left + 1, creature_shapes.size()):
			if creature_shapes[left].get_image().get_data() == creature_shapes[right].get_image().get_data():
				shapes_distinct = false
	if not _expect(shapes_distinct, "Grazer, skitter and stalker sprites should have different silhouettes and details."):
		return false
	var grass_a := VisualPixelArt.terrain_texture("grass", "forest", 2).get_image().get_data()
	var grass_b := VisualPixelArt.terrain_texture("grass", "forest", 13).get_image().get_data()
	if not _expect(grass_a != grass_b, "Terrain tiles should have varied deterministic pixel patterns."):
		return false
	var item_ids: Array[String] = ["wood", "field_food", "copper_ore", "stone_pickaxe", "belt", "circuit"]
	var item_signatures: Dictionary = {}
	for item_id in item_ids:
		var icon := VisualPixelArt.inventory_texture(item_id)
		item_signatures[icon.get_image().get_data()] = true
	if not _expect(item_signatures.size() == item_ids.size(), "Common inventory items should use individually readable icons."):
		return false
	var panel := VisualInventoryPanelScript.new()
	root.add_child(panel)
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	await process_frame
	game.set_process(false)
	var starting_inventory: Dictionary = game.get("inventory")
	var starting_item_total := 0
	for amount_variant in starting_inventory.values():
		starting_item_total += maxi(0, int(amount_variant))
	var starts_empty_without_machines := starting_item_total == 0 and int(starting_inventory.get("belt", 0)) == 0
	game.set("inventory", {"wood": 1, "stone": 1})
	game.call("_craft_belt")
	var belt_needs_crafting := int((game.get("inventory") as Dictionary).get("belt", 0)) == 1
	belt_needs_crafting = belt_needs_crafting and int((game.get("inventory") as Dictionary).get("wood", 0)) == 0 and int((game.get("inventory") as Dictionary).get("stone", 0)) == 0
	if not _expect(starts_empty_without_machines and belt_needs_crafting, "A new world should start empty, and the first belt should only appear after crafting."):
		return false
	panel.call("setup", game, false)
	var hotbar: GridContainer = panel.get("_hotbar_grid")
	var backpack: GridContainer = panel.get("_grid")
	var npc_panel := NpcDialogueScript.new()
	npc_panel.call("setup", false)
	var framed_ui := npc_panel is PanelContainer and panel is PanelContainer and hotbar.columns == 9 and backpack.columns == 9
	framed_ui = framed_ui and hotbar.get_child_count() == 9 and backpack.get_child_count() == 36
	var style := PanelStyle.make(Color("e1d9b9"), Color("263c32"))
	framed_ui = framed_ui and style.get_border_width(SIDE_LEFT) == 4 and style.shadow_size == 5
	if not _expect(framed_ui, "Inventory and NPC interfaces should use framed windows, a 36-slot backpack and a nine-slot hotbar."):
		return false
	game.queue_free()
	panel.queue_free()
	npc_panel.free()
	return true
