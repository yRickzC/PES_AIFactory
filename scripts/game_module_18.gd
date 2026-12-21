extends "res://scripts/game_module_17.gd"

func _village_hud_text() -> String:
	var phase := _village_phase_for_clock(world_clock)
	var phase_name := "em casa"
	match phase:
		"work":
			phase_name = "trabalho"
		"gathering":
			phase_name = "encontro"
	var hour := floori(fposmod(world_clock, VILLAGE_DAY_LENGTH) / VILLAGE_DAY_LENGTH * 24.0)
	var village_delta := _cell_center(village_center) - player.global_position
	var distance_tiles := roundi(village_delta.length() / TILE_SIZE)
	var locator_text := "ao seu redor"
	if distance_tiles > 4:
		if absf(village_delta.x) > absf(village_delta.y):
			locator_text = "a %d tiles a %s" % [distance_tiles, "leste" if village_delta.x > 0.0 else "oeste"]
		else:
			locator_text = "a %d tiles ao %s" % [distance_tiles, "sul" if village_delta.y > 0.0 else "norte"]
	var nearby_id := _nearest_villager(player.global_position, TILE_SIZE * 2.1)
	var nearby_text := "Nenhum morador próximo"
	if not nearby_id.is_empty():
		var villager: Dictionary = villagers[nearby_id]
		var request_text := "pedido concluído"
		match str(villager.get("request_state", "available")):
			"available":
				request_text = "E para conhecer o pedido"
			"accepted":
				request_text = "precisa de %d %s" % [int(villager.get("request_quantity", 1)), _item_name(str(villager.get("request_item", "")))]
			"abandoned":
				request_text = "pedido perdido"
		if str(villager.get("role", "")) == "scout" and str(villager.get("request_state", "")) == "complete":
			match scout_rumor_state:
				"available": request_text = "E para ouvir rumor da dungeon"
				"accepted": request_text = "pista da dungeon ativa"
				"complete": request_text = "rumor concluído"
		var relation_state := "hostil" if bool(villager.get("hostile", false)) else "relação %d" % int(villager.get("relationship", 0))
		nearby_text = "%s (%s) · %s · %s · %s" % [str(villager.get("name", "Morador")), str(villager.get("species_name", "Espécie desconhecida")), _villager_role_name(str(villager.get("role", ""))), relation_state, request_text]
	var service_text := "ferreiro: melhoria usada" if blacksmith_upgrade_used else "ferreiro: +1 dano por 2 placas Fe"
	var blacksmith_job_text := "Ferreiro sem contrato · P contratar"
	var blacksmith: Dictionary = villagers.get(blacksmith_id, {})
	if not blacksmith.is_empty():
		var job_cell: Vector2i = blacksmith.get("job_building_cell", Vector2i(-1, -1))
		if job_cell.x >= 0 and job_cell.y >= 0:
			var active_worker := not _active_smelter_worker(job_cell).is_empty()
			var job_state := "bônus +50% ativo" if active_worker else "bônus pausado fora do posto/horário"
			blacksmith_job_text = "%s · fundidora: %s" % [str(blacksmith.get("name", "Ferreiro")), job_state]
		else:
			blacksmith_job_text = "%s · P contratar após concluir o pedido" % str(blacksmith.get("name", "Ferreiro"))
	var farmer_job_text := "Nenhum fazendeiro na vila"
	for villager_variant in villagers.values():
		var farmer: Dictionary = villager_variant
		if str(farmer.get("role", "")) != "farmer":
			continue
		var farm_cell: Vector2i = farmer.get("job_building_cell", Vector2i(-1, -1))
		if farm_cell.x >= 0 and farm_cell.y >= 0:
			var is_working := not _active_farm_worker(farm_cell).is_empty()
			var farm_state := "cuidando do canteiro" if is_working else "aguardando expediente/posto"
			farmer_job_text = "%s · %s" % [str(farmer.get("name", "Fazendeiro")), farm_state]
		else:
			farmer_job_text = "%s · P contratar após concluir o pedido" % str(farmer.get("name", "Fazendeiro"))
		break
	var wall_count := _city_building_count("wall")
	var tower_count := _city_building_count("watchtower")
	var raid_state := str(village_raid.get("state", "locked"))
	var raid_text := "Sem invasão ativa."
	match raid_state:
		"locked":
			if not boss_defeated and _village_raid_distance_tiles() <= VILLAGE_RAID_RADIUS_TILES:
				raid_text = "Dungeon %s pode atacar o %s após o dia 1 e a descoberta da vila." % [dungeon_id, _raid_target_name()]
			elif boss_defeated:
				raid_text = "Dungeon %s neutralizada; sem invasão." % dungeon_id
			else:
				raid_text = "Dungeon distante; nenhum distrito está ameaçado."
		"warning":
			raid_text = "ALERTA %s → %s (%s) · invasão em %.0f s!" % [dungeon_id, _raid_target_name(), _raid_direction_text(), ceil(float(village_raid.get("warning_timer", 0.0)))]
		"active":
			raid_text = "Invasão em %s · de %s · invasores %d." % [_raid_target_name(), dungeon_id, raid_units.size()]
		"repelled":
			raid_text = "Invasão de %s repelida." % dungeon_id
		"reached_town":
			raid_text = "Grupo de %s alcançou %s; integridade reduzida." % [dungeon_id, _raid_target_name()]
	return "\n%s · dia %d, %02d:00 · %s · reputação %d · %s\n%s · vila %s\nVila %d/100 · defesa %d · muralhas %d · torres %d\n%s\n%s\n%s\nE conversar/entregar · K intimidar · P trabalho/coagir após intimidação" % [village_name, world_day_count, hour, phase_name, village_reputation, service_text, nearby_text, locator_text, city_integrity, _village_defense_rating(), wall_count, tower_count, raid_text, blacksmith_job_text, farmer_job_text]


func _vehicle_hud_text() -> String:
	if not bool(vehicle_state.get("exists", false)):
		return "\nRastreador: ausente · construir com 7"
	var state_text := "montado" if _vehicle_is_mounted() else "estacionado"
	var fuel := int(vehicle_state.get("fuel", 0))
	var fuel_text := "tanque vazio · E abastecer: C %d / R %d" % [int(inventory.get("carbon_ore", 0)), int(inventory.get("refined_fuel", 0))] if fuel <= 0 else "%d/%d energia · C %d / R %d · próximo consumo em %.0f s" % [fuel, VEHICLE_FUEL_CAPACITY, int(inventory.get("carbon_ore", 0)), int(inventory.get("refined_fuel", 0)), maxf(0.0, VEHICLE_FUEL_SECONDS - float(vehicle_state.get("fuel_timer", 0.0)))]
	return "\nRastreador %s · %s" % [state_text, fuel_text]


func _farm_plot_hud_text() -> String:
	var status := "nenhum canteiro próximo"
	var cell := _nearest_farm_plot(player.global_position, TILE_SIZE * 1.6)
	if cell.x >= 0:
		var building: Dictionary = buildings[cell]
		match str(building.get("crop_state", "empty")):
			"growing":
				var remaining := maxi(0, ceili(FARM_CROP_GROW_SECONDS - float(building.get("crop_timer", 0.0))))
				status = "crescendo · %d s · E consultar" % remaining
			"ripe":
				status = "maduro · E colher"
			_:
				status = "vazio · E plantar"
	return "\nVida %d/%d · sementes %d · frutas solares %d\nCanteiro próximo: %s" % [player_hp, PLAYER_MAX_HP, int(inventory.get("crop_seed", 0)), int(inventory.get("field_food", 0)), status]


func _refresh_hud() -> void:
	if game_ui != null:
		game_ui.refresh(self)
	if hud_label == null:
		return
	if element_catalog_open:
		hud_panel.size = Vector2(660.0, 340.0)
		hud_label.size = Vector2(630.0, 320.0)
		hud_label.text = _element_catalog_hud_text()
		return
	if market_open:
		hud_panel.size = Vector2(460.0, 300.0)
		hud_label.size = Vector2(430.0, 280.0)
		hud_label.text = _market_hud_text()
		return
	var selected_text := "nenhuma"
	if not selected_building.is_empty():
		selected_text = "%s (%s)" % [_building_name(selected_building), _cost_text(_building_cost(selected_building))]
	var goal_text := "Produza um circuito e uma chapa de aço para instalar a mineradora avançada."
	if goal_complete:
		goal_text = "Objetivo completo: a mineradora avançada está instalada."
	var movement_controls := "WASD mover · Mouse mirar · E colher · F caverna"
	var action_controls := "1 mineradora · 2 esteira · Shift+2 rápida · 3 fundidora · Shift+3 cruzamento · 4 avançada · F5 elétrica · F8 estiradora · F9 montadora · F10 depósito · R orientar antes de construir · Q fio · C circuito"
	var combat_text := ""
	if current_layer == "cave":
		movement_controls = "WASD mover · Mouse mirar · F voltar à superfície"
		action_controls = "Espaço/clique atacar · Shift esquivar · X habilidade · N comer"
		var boss_text := "vencido · saída aberta" if boss_defeated else "%d/%d HP" % [boss_hp, BOSS_MAX_HP]
		var skill_text := "%.1f s" % weapon_skill_cooldown if weapon_skill_cooldown > 0.0 else "pronta"
		combat_text = "\nVida %d/%d · Guardião %s · Arco Nv.%d: %s" % [player_hp, PLAYER_MAX_HP, boss_text, weapon_skill_level, skill_text]
		goal_text = "Vença o guardião para melhorar o arco e abrir a saída."
		if boss_defeated:
			goal_text = "Guardião vencido: saída aberta; habilidade melhorada."
		hud_panel.size = Vector2(660.0, 340.0)
		hud_label.size = Vector2(630.0, 320.0)
	else:
		movement_controls = "WASD mover · Mouse mirar · E interagir/colher · F caverna"
		action_controls += "\nF11 distribuidor de correias"
		action_controls += "\nE perto do distribuidor: definir/limpar filtro"
		action_controls += "\nF12 combinador de correias"
		action_controls += "\nE perto do combinador: alternar/priorizar entradas"
		action_controls += "\nE perto da fundidora: AUTO → Cu → Fe → AÇO → Si → Al → NiCr → BR → SPEC → PER"
		action_controls += "\n5 muralha · 6 torre · Shift+F6 marco urbano · clique construir · direito desmontar"
		action_controls += "\n7 rastreador · V montar/estacionar · E abastecer"
		action_controls += "\n8 canteiro · N comer fruta solar"
		action_controls += "\n9 bomba · 0 tubo · F1 tanque · F2 refinaria · R direção"
		action_controls += "\nShift+F3 gerador · E abastecer: carbono, refinado ou urânio · Shift+F2 resfriador · F4 poste · Shift+4 aquecedor · Shift+F5 base orbital · F3 painel técnico"
		action_controls += "\nDepósito: seta + esteira exporta · M filtra · E recolhe tudo"
		action_controls += "\nTrem: Shift+5 trilho · Shift+6 locomotiva · E abastece perto"
		action_controls += "\nF5 perfuradora elétrica · Shift+0 fundação refratária · Z mapa após satélite"
		action_controls += "\nT bio-selo · G capturar · B batalha · Tab companheiro · K intimidar · atacar"
		action_controls += "\nJ amuleto · U equipar · Y tônico · H usar em batalha"
		action_controls += "\nP contratar/dispensar · O mercado · I catálogo periódico"
		combat_text = _wildlife_hud_text() + _village_hud_text() + _vehicle_hud_text() + _farm_plot_hud_text() + _power_grid_hud_text() + _fuel_logistics_hud_text() + "\n" + _rail_train_hud_text()
		hud_panel.size = Vector2(660.0, 744.0)
		hud_label.size = Vector2(630.0, 724.0)
	var raw_items := "Cu %d · C %d · Fe %d · Si %d · Al %d · U %d · petróleo %d" % [int(inventory.get("copper_ore", 0)), int(inventory.get("carbon_ore", 0)), int(inventory.get("iron_ore", 0)), int(inventory.get("silicon_ore", 0)), int(inventory.get("aluminum_ore", 0)), int(inventory.get("element_092_u_ore", 0)), int(inventory.get("crude_oil", 0))]
	var processed_items := "bronze %d · placa Cu %d · placa Fe %d · aço %d · wafer Si %d · placa Al %d · fio Cu %d · fio Ni %d · circuito %d · combustível %d · barra U %d" % [int(inventory.get("bronze_bar", 0)), int(inventory.get("copper_plate", 0)), int(inventory.get("iron_plate", 0)), int(inventory.get("steel_plate", 0)), int(inventory.get("silicon_wafer", 0)), int(inventory.get("aluminum_plate", 0)), int(inventory.get("copper_wire", 0)), int(inventory.get("nickel_wire", 0)), int(inventory.get("circuit", 0)), int(inventory.get("refined_fuel", 0)), int(inventory.get(URANIUM_INGOT_ID, 0))]
	var player_cell := _world_to_cell(player.global_position)
	var biome_text := "Bioma: %s · T %.2f · U %.2f · célula %d,%d" % [_biome_name_at_cell(player_cell), float(biome_temperature_by_cell.get(player_cell, 0.5)), float(biome_moisture_by_cell.get(player_cell, 0.5)), player_cell.x, player_cell.y]
	var release_version := str(ProjectSettings.get_setting("application/config/version", "dev"))
	hud_label.text = "AIFactory | Dados do desenvolvedor %s\nSeed %d · %s · %s\n%s\n%s%s\nClique construir · direito desmontar · F6 salvar · F7 carregar · Esc cancelar\nMadeira %d · pedra %d · créditos %d · minério: %s\nProcessados: %s · bio-selos %d\nProdução: %s\nFluidos: %s\nFábrica: %s\nConstrução: %s\n%s" % [release_version, world_seed, _layer_name(), biome_text, movement_controls, action_controls, combat_text, int(inventory.get("wood", 0)), int(inventory.get("stone", 0)), int(inventory.get("credits", 0)), raw_items, processed_items, int(inventory.get("bio_capsule", 0)), _factory_status(), _fluid_factory_status(), selected_text, goal_text, status_message]


func _fluid_factory_status() -> String:
	var pump_count := 0
	var pipe_count := 0
	var loaded_pipe_count := 0
	var tank_count := 0
	var stored_crude := 0
	var refinery_count := 0
	for building_variant in buildings.values():
		var building: Dictionary = building_variant
		match str(building.get("kind", "")):
			"pumpjack":
				pump_count += 1
			"fluid_pipe":
				pipe_count += 1
				if not str(building.get("fluid_cargo", "")).is_empty():
					loaded_pipe_count += 1
			"oil_tank":
				tank_count += 1
				stored_crude += clampi(int(building.get("crude_oil", 0)), 0, OIL_TANK_CAPACITY)
			"refinery":
				refinery_count += 1
	if pump_count + pipe_count + tank_count + refinery_count == 0:
		return "bomba 9 · tubo 0 · tanque F1 · refinaria F2"
	return "bombas %d · tubos %d (%d carregados) · tanques %d · petróleo %d/%d · refinarias %d" % [pump_count, pipe_count, loaded_pipe_count, tank_count, stored_crude, tank_count * OIL_TANK_CAPACITY, refinery_count]


func _world_to_cell(world_position: Vector2) -> Vector2i:
	return Vector2i(floori(world_position.x / TILE_SIZE), floori(world_position.y / TILE_SIZE))


func _cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell) * TILE_SIZE + Vector2(TILE_SIZE * 0.5, TILE_SIZE * 0.5)


func _layer_name() -> String:
	return "Superfície" if current_layer == "surface" else "Caverna"


func _village_raid_distance_tiles() -> float:
	return _cell_center(_village_raid_target_cell()).distance_to(_cell_center(dungeon_center)) / TILE_SIZE


func _raid_direction_text() -> String:
	var toward_dungeon := _cell_center(dungeon_center) - _cell_center(_village_raid_target_cell())
	if absf(toward_dungeon.x) > absf(toward_dungeon.y):
		return "leste" if toward_dungeon.x > 0.0 else "oeste"
	return "sul" if toward_dungeon.y > 0.0 else "norte"


func _building_cost(kind: String) -> Dictionary:
	if CITY_BUILDING_COSTS.has(kind):
		return CITY_BUILDING_COSTS[kind]
	if VEHICLE_COSTS.has(kind):
		return VEHICLE_COSTS[kind]
	return BUILDING_COSTS.get(kind, {})


func _villager_role_name(role: String) -> String:
	match role:
		"farmer":
			return "agricultora"
		"blacksmith":
			return "ferreiro"
		"trader":
			return "comerciante"
		"scout":
			return "explorador"
	return "morador"


func _building_name(kind: String) -> String:
	match kind:
		"wall":
			return "Muralha"
		"watchtower":
			return "Torre de vigia"
		"settlement_beacon":
			return "Marco urbano"
		"rover":
			return "Rastreador"
		"drill":
			return "Mineradora"
		"advanced_drill":
			return "Mineradora avançada"
		"electric_drill":
			return "Perfuradora elétrica"
		"heater":
			return "Aquecedor"
		"cooler":
			return "Resfriador"
		"orbital_launch_pad":
			return "Base orbital"
		"lava_foundation":
			return "Fundação refratária"
		"belt":
			return "Esteira"
		"fast_belt":
			return "Esteira rápida"
		"smelter":
			return "Fundidora"
		"wire_mill":
			return "Estiradora de fio"
		"circuit_assembler":
			return "Montadora de circuitos"
		"belt_splitter":
			return "Distribuidor de correias"
		"belt_merger":
			return "Combinador de correias"
		"belt_crossing":
			return "Cruzamento de esteiras"
		"rail_track":
			return "Trilho"
		"rail_locomotive":
			return "Locomotiva de carga"
		"storage_depot":
			return "Depósito de carga"
		"farm_plot":
			return "Canteiro"
		"pumpjack":
			return "Bomba extratora"
		"fluid_pipe":
			return "Tubo de fluido"
		"oil_tank":
			return "Tanque de petróleo"
		"refinery":
			return "Refinaria"
		"power_generator":
			return "Gerador"
		"power_pole":
			return "Poste elétrico"
	return kind


func _item_name(kind: String) -> String:
	match kind:
		"wood":
			return "madeira"
		"stone":
			return "pedra"
		"copper_ore":
			return "minério de cobre"
		"carbon_ore":
			return "minério de carbono"
		"iron_ore":
			return "minério de ferro"
		"silicon_ore":
			return "minério de silício"
		"aluminum_ore":
			return "minério de alumínio"
		"crude_oil":
			return "petróleo bruto"
		"refined_fuel":
			return "combustível refinado"
		"copper_plate":
			return "placa de cobre"
		"iron_plate":
			return "placa de ferro"
		"steel_plate":
			return "chapa de aço"
		"silicon_wafer":
			return "wafer de silício"
		"aluminum_plate":
			return "placa de alumínio"
		"nichrome_bar":
			return "barra de nicromo"
		"bronze_bar":
			return "barra de bronze"
		"copper_wire":
			return "fio de cobre"
		"nickel_wire":
			return "fio de níquel"
		"circuit":
			return "circuito"
		"crop_seed":
			return "semente de cultivo"
		"field_food":
			return "comida de campo"
		"bio_capsule":
			return "bio-selo"
		"stone_pickaxe":
			return "picareta de pedra"
		"stone_sword":
			return "espada de pedra"
		"belt":
			return "esteira"
		"field_boots":
			return "botas de trilha"
		"guard_brooch":
			return "broche de guarda"
	var element: Dictionary = _element_info_for_item(kind)
	if not element.is_empty():
		var element_name := str(element.get("name", "elemento")).to_lower()
		if periodic_element_by_product_id.has(kind):
			return "barra de %s" % element_name
		return "recurso bruto de %s" % element_name
	return kind


func _direction_name(index: int) -> String:
	match index:
		0:
			return "direita"
		1:
			return "baixo"
		2:
			return "esquerda"
		_:
			return "cima"


func _cost_text(cost: Dictionary) -> String:
	var parts: Array[String] = []
	for item in cost:
		parts.append("%d %s" % [int(cost[item]), _item_name(str(item))])
	return ", ".join(parts)
