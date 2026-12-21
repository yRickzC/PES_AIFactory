extends "res://scripts/game_module_09.gd"

const PeriodicIndustryRoutes = preload("res://scripts/periodic_industry_catalog.gd")

func _interact_farm_plot(cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(cell) or str(buildings[cell].get("kind", "")) != "farm_plot":
		return
	if player.global_position.distance_to(_cell_center(cell)) > TILE_SIZE * 1.6:
		status_message = "Chegue perto do canteiro para plantar ou colher."
		return
	var building: Dictionary = buildings[cell]
	var crop_state := str(building.get("crop_state", "empty"))
	match crop_state:
		"empty":
			if int(inventory.get("crop_seed", 0)) <= 0:
				status_message = "Falta uma semente para plantar no canteiro."
				return
			inventory["crop_seed"] = int(inventory.get("crop_seed", 0)) - 1
			building["crop_state"] = "growing"
			building["crop_timer"] = 0.0
			status_message = "Semente plantada; a fruta solar amadurece em %.0f s." % FARM_CROP_GROW_SECONDS
		"growing":
			var remaining := maxi(0, ceili(FARM_CROP_GROW_SECONDS - float(building.get("crop_timer", 0.0))))
			status_message = "A fruta solar ainda cresce: %d s restantes." % remaining
			return
		"ripe":
			inventory["field_food"] = int(inventory.get("field_food", 0)) + 2
			inventory["crop_seed"] = int(inventory.get("crop_seed", 0)) + 1
			building["crop_state"] = "empty"
			building["crop_timer"] = 0.0
			status_message = "Colheita: +2 frutas solares e +1 semente."
		_:
			building["crop_state"] = "empty"
			building["crop_timer"] = 0.0
			status_message = "O canteiro foi recuperado; plante uma nova semente."
	buildings[cell] = building
	queue_redraw()


func _eat_field_food() -> void:
	if bool(creature_battle.get("active", false)):
		status_message = "Comida de campo não pode ser usada durante uma batalha de criaturas."
		return
	if player_hp >= PLAYER_MAX_HP:
		status_message = "Sua vida já está cheia; a comida foi preservada."
		return
	if int(inventory.get("field_food", 0)) <= 0:
		status_message = "Você não tem comida de campo."
		return
	inventory["field_food"] = int(inventory.get("field_food", 0)) - 1
	var healed := mini(FARM_FOOD_HEAL, PLAYER_MAX_HP - player_hp)
	player_hp += healed
	status_message = "Fruta solar consumida: +%d de vida." % healed


func _nearest_market_trader_id() -> String:
	if current_layer != "surface":
		return ""
	var closest_id := ""
	var closest_distance := TILE_SIZE * MARKET_ACCESS_RADIUS_TILES
	for villager_id in villagers:
		var villager: Dictionary = villagers[villager_id]
		if str(villager.get("role", "")) != "trader":
			continue
		var distance := player.global_position.distance_to(Vector2(villager.get("position", Vector2.ZERO)))
		if distance < closest_distance:
			closest_distance = distance
			closest_id = str(villager_id)
	return closest_id


func _market_access_message() -> String:
	if current_layer != "surface":
		return "O mercado da vila só funciona na superfície."
	var trader_id := _nearest_market_trader_id()
	if trader_id.is_empty():
		return "Chegue perto do comerciante para abrir o mercado."
	var trader: Dictionary = villagers[trader_id]
	var trader_name := str(trader.get("name", "O comerciante"))
	if bool(trader.get("hostile", false)) or bool(trader.get("threatened", false)) or bool(trader.get("sheltering", false)):
		return "%s não está em condição de negociar." % trader_name
	if str(trader.get("request_state", "")) != "complete":
		return "Conclua o pedido de %s para ganhar acesso ao mercado." % trader_name
	if int(trader.get("relationship", 0)) < 20:
		return "%s exige relação 20 para negociar." % trader_name
	return ""


func _toggle_village_market() -> void:
	if market_open:
		_close_village_market("Mercado fechado.")
		return
	var access_message := _market_access_message()
	if not access_message.is_empty():
		status_message = access_message
		return
	market_open = true
	market_side = "buy"
	market_selection = 0
	player.set_process(false)
	status_message = "Banca aberta."
	_refresh_hud()


func _close_village_market(message: String) -> void:
	market_open = false
	market_side = "buy"
	market_selection = 0
	if is_instance_valid(player):
		player.set_process(true)
	status_message = message
	_refresh_hud()


func _handle_market_input(keycode: int) -> void:
	match keycode:
		KEY_O, KEY_ESCAPE:
			_close_village_market("Mercado fechado.")
		KEY_TAB:
			market_side = "sell" if market_side == "buy" else "buy"
			market_selection = 0
			status_message = "Lista de %s." % ("venda" if market_side == "sell" else "compra")
		KEY_UP:
			var offers := _market_offers()
			market_selection = posmod(market_selection - 1, offers.size())
		KEY_DOWN:
			var offers := _market_offers()
			market_selection = posmod(market_selection + 1, offers.size())
		KEY_ENTER, KEY_KP_ENTER:
			_trade_market_offer()
	_refresh_hud()


func _toggle_element_catalog() -> void:
	element_catalog_open = not element_catalog_open
	if element_catalog_open:
		market_open = false
		selected_building = ""
		status_message = "O catálogo acompanha os elementos já descobertos."
	else:
		status_message = "Catálogo fechado."
	_refresh_hud()
	queue_redraw()


func _handle_element_catalog_input(keycode: int) -> void:
	match keycode:
		KEY_I, KEY_ESCAPE:
			element_catalog_open = false
			status_message = "Catálogo fechado."
		KEY_UP:
			element_catalog_selection = posmod(element_catalog_selection - 1, maxi(1, periodic_elements.size()))
		KEY_DOWN:
			element_catalog_selection = posmod(element_catalog_selection + 1, maxi(1, periodic_elements.size()))
	_refresh_hud()


func _element_catalog_hud_text() -> String:
	if periodic_elements.is_empty():
		return "Tabela periódica indisponível.\n%s" % status_message
	element_catalog_selection = clampi(element_catalog_selection, 0, periodic_elements.size() - 1)
	var selected: Dictionary = periodic_elements[element_catalog_selection]
	var first_visible := clampi(element_catalog_selection - 4, 0, maxi(0, periodic_elements.size() - 9))
	var lines: Array[String] = ["Tabela periódica · %d/%d descobertos" % [_element_catalog_discovery_count(), periodic_elements.size()]]
	var source := str(selected.get("source", "mineral"))
	lines.append("Origem: %s · Produto: %s" % [_element_source_name(source).capitalize(), _item_name(str(selected.get("product_id", "")))])
	lines.append("Uso industrial: %s → %s" % [_item_name(PeriodicIndustryRoutes.output_for_source(source)), PeriodicIndustryRoutes.consumer_label_for_source(source)])
	for element_index in range(first_visible, mini(periodic_elements.size(), first_visible + 9)):
		var element: Dictionary = periodic_elements[element_index]
		var item_id := str(element.get("item_id", ""))
		var marker := ">" if element_index == element_catalog_selection else " "
		var discovery := "descoberto" if discovered_elements.has(item_id) else "não encontrado"
		lines.append("%s %03d %s  %s · %s" % [marker, int(element.get("z", 0)), str(element.get("symbol", "")), str(element.get("name", "")), discovery])
	lines.append("↑/↓ navegar · I/Esc fechar · depósito e barra são itens comerciáveis")
	lines.append(status_message)
	return "\n".join(lines)


func _market_offers() -> Array[Dictionary]:
	var offers: Array[Dictionary] = (MARKET_SELL_OFFERS if market_side == "sell" else MARKET_BUY_OFFERS).duplicate(true)
	var seen_items: Dictionary = {}
	for offer in offers:
		seen_items[str(offer.get("item", ""))] = true
	for element in periodic_elements:
		var item_id := str(element.get("item_id", ""))
		var product_id := str(element.get("product_id", ""))
		var can_offer_for_sale := market_side != "sell" or int(inventory.get(item_id, 0)) > 0
		if can_offer_for_sale and not seen_items.has(item_id):
			offers.append({"item": item_id, "price": _element_trade_price(item_id)})
			seen_items[item_id] = true
		can_offer_for_sale = market_side != "sell" or int(inventory.get(product_id, 0)) > 0
		if can_offer_for_sale and not seen_items.has(product_id):
			offers.append({"item": product_id, "price": _element_trade_price(product_id)})
			seen_items[product_id] = true
	return offers


func _trade_market_offer() -> bool:
	if not market_open:
		return false
	if not ["buy", "sell"].has(market_side):
		market_side = "buy"
		market_selection = 0
	var access_message := _market_access_message()
	if not access_message.is_empty():
		_close_village_market(access_message)
		return false
	var offers := _market_offers()
	if offers.is_empty():
		status_message = "Esta banca não tem ofertas."
		return false
	market_selection = clampi(market_selection, 0, offers.size() - 1)
	var offer: Dictionary = offers[market_selection]
	var item := str(offer.get("item", ""))
	var price := maxi(0, int(offer.get("price", 0)))
	var current_amount := maxi(0, int(inventory.get(item, 0)))
	var credits := maxi(0, int(inventory.get("credits", 0)))
	if market_side == "buy":
		if credits < price:
			status_message = "Faltam %d créditos para comprar %s." % [price - credits, _item_name(item)]
			return false
		inventory["credits"] = credits - price
		inventory[item] = current_amount + 1
		_mark_element_discovered(item)
		status_message = "Comprou 1 %s por %d créditos." % [_item_name(item), price]
		return true
	if current_amount <= 0:
		status_message = "Você não tem %s para vender." % _item_name(item)
		return false
	inventory[item] = current_amount - 1
	inventory["credits"] = credits + price
	_mark_element_discovered(item)
	status_message = "Vendeu 1 %s por %d créditos." % [_item_name(item), price]
	return true


func _market_hud_text() -> String:
	var trader_id := _nearest_market_trader_id()
	var trader_name := str(villagers.get(trader_id, {}).get("name", "Comerciante"))
	var offers := _market_offers()
	var side_name := "Comprar" if market_side == "buy" else "Vender"
	market_selection = clampi(market_selection, 0, offers.size() - 1)
	var first_visible := clampi(market_selection - 3, 0, maxi(0, offers.size() - 7))
	var lines: Array[String] = ["Mercado local · %s" % trader_name, "Créditos: %d" % int(inventory.get("credits", 0)), "%s · Tab alterna a lista · %d ofertas" % [side_name, offers.size()]]
	for offer_index in range(first_visible, mini(offers.size(), first_visible + 7)):
		var offer: Dictionary = offers[offer_index]
		var marker := ">" if offer_index == market_selection else " "
		lines.append("%s %d/%d. %s · %d cr" % [marker, offer_index + 1, offers.size(), _item_name(str(offer.get("item", ""))), int(offer.get("price", 0))])
	lines.append("↑/↓ escolher · Enter trocar 1")
	lines.append("O / Esc fechar · jogo pausado")
	lines.append(status_message)
	return "\n".join(lines)


func _interact_villager() -> void:
	var villager_id := _nearest_villager(player.global_position, TILE_SIZE * 1.6)
	if villager_id.is_empty():
		status_message = "Chegue perto de um morador para conversar."
		return
	var villager: Dictionary = villagers[villager_id]
	var relationship := int(villager.get("relationship", 0))
	if bool(villager.get("hostile", false)):
		status_message = "%s não confia em você; a intimidação fechou esta relação." % str(villager.get("name", "O morador"))
		return
	if villager_id == blacksmith_id and str(villager.get("request_state", "")) == "complete" and not blacksmith_upgrade_used:
		if village_reputation < BLACKSMITH_REPUTATION_REQUIREMENT or relationship < BLACKSMITH_RELATIONSHIP_REQUIREMENT:
			status_message = "O ferreiro exige reputação %d e relação %d; agora você tem %d e %d." % [BLACKSMITH_REPUTATION_REQUIREMENT, BLACKSMITH_RELATIONSHIP_REQUIREMENT, village_reputation, relationship]
			return
		if int(inventory.get("iron_plate", 0)) < 2:
			status_message = "O ferreiro melhora sua lâmina por 2 placas de ferro."
			return
		inventory["iron_plate"] = int(inventory.get("iron_plate", 0)) - 2
		melee_damage_bonus += 1
		blacksmith_upgrade_used = true
		status_message = "Lâmina afiada: ataques contra criaturas agora causam +1 de dano."
		return
	var request_state := str(villager.get("request_state", "available"))
	match request_state:
		"available":
			villager["request_state"] = "accepted"
			status_message = "%s pede %d %s. Traga e pressione E outra vez." % [str(villager.get("name", "O morador")), int(villager.get("request_quantity", 1)), _item_name(str(villager.get("request_item", "")))]
		"accepted":
			var item := str(villager.get("request_item", ""))
			var quantity := int(villager.get("request_quantity", 1))
			if int(inventory.get(item, 0)) < quantity:
				status_message = "%s ainda precisa de %d %s; você tem %d." % [str(villager.get("name", "O morador")), quantity, _item_name(item), int(inventory.get(item, 0))]
				return
			inventory[item] = int(inventory.get(item, 0)) - quantity
			inventory["bio_capsule"] = int(inventory.get("bio_capsule", 0)) + 1
			villager["request_state"] = "complete"
			villager["relationship"] = clampi(relationship + 20, -100, 100)
			village_reputation = clampi(village_reputation + 10, -100, 100)
			status_message = "%s agradece: +20 de relação, +10 de reputação e um bio-selo." % str(villager.get("name", "O morador"))
		"complete":
			status_message = "%s já agradeceu pelo pedido. Reputação da vila: %d." % [str(villager.get("name", "O morador")), village_reputation]
		"abandoned":
			status_message = "%s não quer retomar o pedido depois da intimidação." % str(villager.get("name", "O morador"))
		_:
			status_message = "%s não tem um pedido aberto." % str(villager.get("name", "O morador"))
	villagers[villager_id] = villager


func _toggle_villager_work_contract() -> void:
	var villager_id := _nearest_villager(player.global_position, TILE_SIZE * 1.6)
	if villager_id.is_empty():
		status_message = "Chegue perto do ferreiro ou fazendeiro para contratar ou dispensar."
		return
	var villager: Dictionary = villagers[villager_id]
	var role := str(villager.get("role", ""))
	if not ["blacksmith", "farmer"].has(role):
		status_message = "%s não tem posto automatizado neste update." % str(villager.get("name", "Esse morador"))
		return
	var assigned_cell: Vector2i = villager.get("job_building_cell", Vector2i(-1, -1))
	if assigned_cell.x >= 0 and assigned_cell.y >= 0:
		villager["job_building_cell"] = Vector2i(-1, -1)
		if _village_phase_for_clock(world_clock) == "work":
			villager["target_position"] = villager.get("work_position", villager.get("home_position", Vector2.ZERO))
			villager["routine_state"] = "walking"
		villagers[villager_id] = villager
		status_message = "%s foi dispensado e voltou ao posto da vila." % str(villager.get("name", "O morador"))
		return
	if bool(villager.get("hostile", false)) or bool(villager.get("threatened", false)):
		status_message = "%s não aceita um contrato enquanto estiver hostil ou ameaçado." % str(villager.get("name", "O morador"))
		return
	if str(villager.get("request_state", "")) != "complete" or int(villager.get("relationship", 0)) < 20:
		status_message = "Complete o pedido de %s e alcance relação 20 antes de contratar." % _villager_role_name(role)
		return
	var job_cell := Vector2i(-1, -1)
	if role == "blacksmith":
		job_cell = _nearest_free_smelter(villager)
		if job_cell.x < 0:
			status_message = "Construa uma fundidora livre e acessível em até %d tiles do posto do ferreiro." % int(BLACKSMITH_SMELTER_RADIUS_TILES)
			return
	else:
		job_cell = _nearest_free_farm_plot(villager)
		if job_cell.x < 0:
			status_message = "Construa um canteiro livre e acessível em até %d tiles do posto do fazendeiro." % int(FARMER_PLOT_RADIUS_TILES)
			return
	villager["job_building_cell"] = job_cell
	if _village_phase_for_clock(world_clock) == "work":
		villager["routine_phase"] = "work"
		villager["target_position"] = _villager_job_target(villager, job_cell)
		villager["routine_state"] = "walking"
	villagers[villager_id] = villager
	if role == "blacksmith":
		status_message = "%s contratado: +50%% de velocidade e abastece a fundidora com minérios de um depósito adjacente durante o expediente." % str(villager.get("name", "O ferreiro"))
	else:
		status_message = "%s contratado para cuidar do canteiro durante o expediente." % str(villager.get("name", "O fazendeiro"))


func _nearest_free_smelter(villager: Dictionary) -> Vector2i:
	var origin: Vector2 = villager.get("work_position", villager.get("position", Vector2.ZERO))
	var best_cell := Vector2i(-1, -1)
	var best_distance := TILE_SIZE * BLACKSMITH_SMELTER_RADIUS_TILES + 1.0
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		if str(buildings[cell].get("kind", "")) != "smelter" or _smelter_has_assigned_worker(cell):
			continue
		if _smelter_worker_target(cell).x < 0.0:
			continue
		var distance := origin.distance_to(_cell_center(cell))
		if distance <= TILE_SIZE * BLACKSMITH_SMELTER_RADIUS_TILES and distance < best_distance:
			best_cell = cell
			best_distance = distance
	return best_cell


func _smelter_worker_target(cell: Vector2i) -> Vector2:
	return _worksite_worker_target(cell)


func _farm_plot_worker_target(cell: Vector2i) -> Vector2:
	return _worksite_worker_target(cell)


func _worksite_worker_target(cell: Vector2i) -> Vector2:
	var offsets: Array[Vector2i] = [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1)]
	for offset in offsets:
		var target := _cell_center(cell + offset)
		if _is_wild_walkable(target):
			return target
	return Vector2(-1.0, -1.0)


func _smelter_has_assigned_worker(cell: Vector2i) -> bool:
	for villager in villagers.values():
		if villager.get("job_building_cell", Vector2i(-1, -1)) == cell:
			return true
	return false
