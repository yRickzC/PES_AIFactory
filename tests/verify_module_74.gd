extends "res://tests/verify_module_73.gd"

const MobileStatusLayout = preload("res://scripts/game_ui_layout.gd")
const EquipmentSlotCatalog = preload("res://scripts/player_equipment_catalog.gd")
const EquipmentSlotArt = preload("res://scripts/equipment_slot_icon_art.gd")
const EquipmentPanel = preload("res://scripts/inventory_equipment_panel.gd")


func _verify_core_44() -> bool:
	var mobile_layout: Dictionary = MobileStatusLayout.calculate(Vector2(390.0, 844.0), true)
	var compact_layout: Dictionary = MobileStatusLayout.calculate(Vector2(480.0, 320.0), true)
	var mobile_status_rect: Rect2 = mobile_layout["status"]
	var mobile_build_rect: Rect2 = mobile_layout["buildbar"]
	var compact_status_rect: Rect2 = compact_layout["status"]
	var layout_ok := is_equal_approx(mobile_status_rect.size.y, 98.0) and is_equal_approx(mobile_build_rect.position.y, 170.0) and compact_status_rect.size.y <= 56.0
	var starter_hint := MobileStatusLayout.touch_status_text("Colha madeira e pedra, fabrique ferramentas e monte sua primeira esteira.")
	var harvest_hint := MobileStatusLayout.touch_status_text("+1 pedra (3 restantes na jazida).")
	var climate_hint := MobileStatusLayout.touch_status_message("", "Toque para colher", "A máquina está fria e pausada.", "")
	var status_text_ok := starter_hint == "Toque em madeira ou pedra" and harvest_hint == "+1 pedra" and climate_hint == "A máquina está fria e…" and not starter_hint.contains("…")
	var accessory_images: Array[PackedByteArray] = []
	var icon_art_ok := true
	for slot_key in ["head", "chest", "legs", "accessory_1", "accessory_2", "accessory_3"]:
		var texture: Texture2D = EquipmentSlotArt.texture_for_slot(slot_key)
		icon_art_ok = icon_art_ok and texture != null and texture.get_size() == Vector2(16.0, 16.0)
		if slot_key.begins_with("accessory_") and texture != null:
			accessory_images.append(texture.get_image().get_data())
	var accessory_variants_ok := accessory_images.size() == 3 and accessory_images[0] != accessory_images[1] and accessory_images[1] != accessory_images[2]
	var game: Node = MAIN_SCENE.instantiate()
	root.add_child(game)
	await process_frame
	game.set_process(false)
	game.set("player_equipment", EquipmentSlotCatalog.empty_equipment())
	var panel: Node = EquipmentPanel.new()
	var inventory_owner := Control.new()
	root.add_child(panel)
	panel.call("setup", game, true, inventory_owner)
	var slots: Dictionary = panel.get("_slots")
	var empty_icons_ok := slots.size() == 6
	for slot_key_variant in slots:
		var slot_key := str(slot_key_variant)
		var slot: Button = slots[slot_key]
		empty_icons_ok = empty_icons_ok and slot.icon != null and slot.text == EquipmentSlotCatalog.slot_label(slot_key, true)
	var equipment := EquipmentSlotCatalog.empty_equipment()
	equipment["head"] = "copper_cap"
	game.set("player_equipment", equipment)
	panel.call("refresh")
	var equipped_head: Button = slots["head"]
	var equipped_icon_ok := equipped_head.icon != null and equipped_head.text == "Cabeça" and equipped_head.tooltip_text.contains("cobre")
	game.queue_free()
	panel.queue_free()
	inventory_owner.free()
	await process_frame
	return _expect(layout_ok and status_text_ok and icon_art_ok and accessory_variants_ok and empty_icons_ok and equipped_icon_ok, "Update 0.110 should keep the touch status concise, show six distinct equipment silhouettes, and preserve equipped item feedback (layout=%s hint=%s icons=%s accessory_colors=%s empty=%s equipped=%s)." % [layout_ok, status_text_ok, icon_art_ok, accessory_variants_ok, empty_icons_ok, equipped_icon_ok])
