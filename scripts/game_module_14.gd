extends "res://scripts/game_module_13.gd"

func _merger_priority_label(priority: int) -> String:
	match clampi(priority, 0, 2):
		1:
			return "prioriza a entrada esquerda"
		2:
			return "prioriza a entrada direita"
		_:
			return "alterna as entradas"


func _normalize_storage_buffer(value: Variant) -> Dictionary:
	var stored_items: Dictionary = {}
	if not value is Dictionary:
		return stored_items
	var remaining := STORAGE_DEPOT_CAPACITY
	for item in STORAGE_ITEM_KINDS:
		var item_count := clampi(int(value.get(item, 0)), 0, remaining)
		if item_count > 0:
			stored_items[item] = item_count
			remaining -= item_count
		if remaining <= 0:
			break
	return stored_items


func _storage_buffer_count(stored_items: Dictionary) -> int:
	var total := 0
	for item in stored_items:
		total += int(stored_items[item])
	return total


func _next_storage_output_item(stored_items: Dictionary, start_index: int) -> Dictionary:
	var item_total := STORAGE_ITEM_KINDS.size()
	if item_total <= 0:
		return {}
	for offset in range(item_total):
		var item_index := (posmod(start_index, item_total) + offset) % item_total
		var item := str(STORAGE_ITEM_KINDS[item_index])
		if int(stored_items.get(item, 0)) > 0:
			return {"item": item, "next_index": (item_index + 1) % item_total}
	return {}


func _storage_depot_output_choice(stored_items: Dictionary, start_index: int, output_filter: String) -> Dictionary:
	if output_filter.is_empty():
		return _next_storage_output_item(stored_items, start_index)
	var filter_index := STORAGE_ITEM_KINDS.find(output_filter)
	if filter_index < 0 or int(stored_items.get(output_filter, 0)) <= 0:
		return {}
	return {"item": output_filter, "next_index": (filter_index + 1) % STORAGE_ITEM_KINDS.size()}


func _blacksmith_smelter_supply_note(_cell: Vector2i, _building: Dictionary) -> String:
	return ""


func _factory_status() -> String:
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		if str(building.get("kind", "")) != "circuit_assembler" or int(building.get("circuit_output", 0)) <= 0:
			continue
		var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
		if buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", ""))) and not str(buildings[output_cell].get("cargo", "")).is_empty():
			return "Montadora aguardando saída: circuito pendente."
		return "Montadora enviando circuito pendente."
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		var splitter_cargo := str(building.get("cargo", ""))
		if str(building.get("kind", "")) != "belt_splitter" or splitter_cargo.is_empty():
			continue
		var splitter_filter := str(building.get("splitter_filter_item", ""))
		if not STORAGE_ITEM_KINDS.has(splitter_filter):
			splitter_filter = ""
		var preferred_sides: Array = []
		if splitter_filter.is_empty():
			var next_output := clampi(int(building.get("splitter_next_output", 0)), 0, 1)
			preferred_sides = [next_output, 1 - next_output]
		else:
			preferred_sides = [0 if splitter_cargo == splitter_filter else 1]
		var output_directions := _splitter_output_directions(int(building.get("direction", 0)))
		for side_index_variant in preferred_sides:
			var side_index := int(side_index_variant)
			var output_direction: int = output_directions[side_index]
			var output_cell := cell + DIRECTIONS[output_direction]
			if not buildings.has(output_cell):
				continue
			var output_belt: Dictionary = buildings[output_cell]
			if _is_belt_kind(str(output_belt.get("kind", ""))) and int(output_belt.get("direction", -1)) == output_direction and str(output_belt.get("cargo", "")).is_empty():
				if not splitter_filter.is_empty():
					var side_label := "esquerda" if side_index == 0 else "direita"
					return "Distribuidor enviando %s à saída %s." % [_item_name(splitter_cargo), side_label]
				return "Distribuidor enviando %s." % _item_name(splitter_cargo)
		if not splitter_filter.is_empty():
			return "Distribuidor aguardando espaço na saída atribuída pelo filtro."
		return "Distribuidor aguardando espaço nas saídas."
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		var merger_cargo := str(building.get("cargo", ""))
		if str(building.get("kind", "")) != "belt_merger" or merger_cargo.is_empty():
			continue
		var merger_input_priority := clampi(int(building.get("merger_input_priority", 0)), 0, 2)
		var merger_priority_text := _merger_priority_label(merger_input_priority)
		var output_direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
		var output_cell := cell + DIRECTIONS[output_direction]
		if buildings.has(output_cell):
			var output_belt: Dictionary = buildings[output_cell]
			if _is_belt_kind(str(output_belt.get("kind", ""))) and int(output_belt.get("direction", -1)) == output_direction and str(output_belt.get("cargo", "")).is_empty():
				return "Combinador %s; enviando %s." % [merger_priority_text, _item_name(merger_cargo)]
		return "Combinador %s; aguardando espaço na esteira de saída." % merger_priority_text
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		if str(building.get("kind", "")) != "belt_crossing":
			continue
		for axis in ["horizontal", "vertical"]:
			var crossing_cargo_key := "cross_%s_cargo" % axis
			var crossing_direction_key := "cross_%s_direction" % axis
			var crossing_cargo := str(building.get(crossing_cargo_key, ""))
			if crossing_cargo.is_empty():
				continue
			var flow_direction := posmod(int(building.get(crossing_direction_key, 0)), DIRECTIONS.size())
			var output_cell := cell + DIRECTIONS[flow_direction]
			if buildings.has(output_cell):
				var output_belt: Dictionary = buildings[output_cell]
				if _is_belt_kind(str(output_belt.get("kind", ""))) and int(output_belt.get("direction", -1)) == flow_direction and str(output_belt.get("cargo", "")).is_empty():
					return "Cruzamento enviando %s pelo eixo %s." % [_item_name(crossing_cargo), axis]
			return "Cruzamento aguardando espaço na saída do eixo %s." % axis
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		if str(building.get("kind", "")) != "storage_depot":
			continue
		var depot_items := _normalize_storage_buffer(building.get("stored_items", {}))
		var depot_count := _storage_buffer_count(depot_items)
		var output_filter := str(building.get("storage_output_filter", ""))
		if not output_filter.is_empty() and int(depot_items.get(output_filter, 0)) <= 0:
			return "Depósito filtrando %s; aguardando estoque." % _item_name(output_filter)
		if depot_count <= 0:
			continue
		var output_direction := posmod(int(building.get("direction", 0)), DIRECTIONS.size())
		var output_cell := cell + DIRECTIONS[output_direction]
		if not buildings.has(output_cell) or not _is_belt_kind(str(buildings[output_cell].get("kind", ""))):
			continue
		var output_belt: Dictionary = buildings[output_cell]
		if int(output_belt.get("direction", -1)) != output_direction:
			return "Depósito bloqueado: alinhe a esteira com a seta."
		var output_choice := _storage_depot_output_choice(depot_items, int(building.get("storage_output_next_item", 0)), output_filter)
		var output_item := str(output_choice.get("item", ""))
		if output_item.is_empty():
			continue
		if str(output_belt.get("cargo", "")).is_empty():
			return "Depósito enviando %s; %d/%d guardados." % [_item_name(output_item), depot_count, STORAGE_DEPOT_CAPACITY]
		return "Depósito aguardando espaço na saída; %d/%d guardados." % [depot_count, STORAGE_DEPOT_CAPACITY]
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		if _is_belt_kind(str(building.get("kind", ""))) and not str(building.get("cargo", "")).is_empty():
			var next_cell := cell + DIRECTIONS[int(building.get("direction", 0))]
			if not buildings.has(next_cell):
				return "Esteira bloqueada: falta máquina adiante."
			var destination: Dictionary = buildings[next_cell]
			var destination_kind := str(destination.get("kind", ""))
			if destination_kind == "smelter" and _ore_buffer_count(destination.get("ore_buffer", {})) >= 6:
				return "Esteira parada: fila da fundidora cheia."
			if destination_kind == "wire_mill":
				if not ["copper_plate", NICKEL_INGOT_ID].has(str(building.get("cargo", ""))):
					return "Estiradora bloqueada: aceita placa de cobre ou barra de níquel."
				if not str(destination.get("cargo", "")).is_empty() or int(destination.get("wire_output", 0)) > 0:
					return "Estiradora aguardando espaço na entrada."
			if destination_kind == "circuit_assembler":
				var input_buffer := _normalize_circuit_input_buffer(destination.get("input_buffer", {}))
				var belt_cargo := str(building.get("cargo", ""))
				if int(destination.get("circuit_output", 0)) > 0:
					return "Montadora aguardando saída: circuito pendente."
				if ["copper_wire", "nickel_wire"].has(belt_cargo) and _circuit_wire_count(input_buffer) >= 2:
					return "Montadora aguardando espaço para fios."
				if belt_cargo == "iron_plate" and int(input_buffer.get("iron_plate", 0)) >= 1:
					return "Montadora aguardando espaço para placa."
				if not ["copper_wire", "nickel_wire", "iron_plate"].has(belt_cargo):
					return "Montadora bloqueada: aceita fios de cobre ou níquel e placas de ferro."
			if destination_kind == "belt_splitter":
				var splitter_direction := posmod(int(destination.get("direction", 0)), DIRECTIONS.size())
				if cell != next_cell - DIRECTIONS[splitter_direction]:
					return "Distribuidor bloqueado: alinhe a esteira à entrada traseira."
				if not STORAGE_ITEM_KINDS.has(str(building.get("cargo", ""))):
					return "Distribuidor bloqueado: item desconhecido."
				if not str(destination.get("cargo", "")).is_empty():
					return "Distribuidor aguardando espaço no buffer."
			if destination_kind == "belt_merger":
				var merger_direction := posmod(int(destination.get("direction", 0)), DIRECTIONS.size())
				var lateral_inputs := _merger_input_directions(merger_direction)
				var side_index := -1
				for candidate_side in range(lateral_inputs.size()):
					if next_cell + DIRECTIONS[lateral_inputs[candidate_side]] == cell:
						side_index = candidate_side
						break
				if side_index < 0:
					return "Combinador bloqueado: use uma esteira lateral."
				if not STORAGE_ITEM_KINDS.has(str(building.get("cargo", ""))):
					return "Combinador bloqueado: item desconhecido."
				if not str(destination.get("cargo", "")).is_empty():
					return "Combinador aguardando espaço no buffer."
			if destination_kind == "storage_depot":
				if not STORAGE_ITEM_KINDS.has(str(building.get("cargo", ""))):
					return "Depósito bloqueado: item desconhecido no inventário."
				if _storage_buffer_count(_normalize_storage_buffer(destination.get("stored_items", {}))) >= STORAGE_DEPOT_CAPACITY:
					return "Depósito cheio: a esteira aguarda espaço."
	for cell_variant in buildings.keys():
		var cell: Vector2i = cell_variant
		var building: Dictionary = buildings[cell]
		var kind := str(building.get("kind", ""))
		if kind == "drill" or kind == "advanced_drill" or kind == "electric_drill":
			var deposit: Dictionary = resources.get(cell, {})
			if int(deposit.get("remaining", 0)) <= 0:
				return "Mineradora parada: jazida esgotada."
			if kind == "electric_drill" and str(power_consumer_states.get(cell, "disconnected")) != "powered":
				return "Perfuradora elétrica sem energia."
			var front := cell + DIRECTIONS[int(building.get("direction", 0))]
			if not buildings.has(front) or not _is_belt_kind(str(buildings[front].get("kind", ""))):
				return "Mineradora aguardando uma esteira na seta."
			return "%s ligada." % _building_name(kind)
		if kind == "smelter":
			var count := _ore_buffer_count(building.get("ore_buffer", {}))
			var recipe_mode := _normalize_smelter_recipe_mode(building.get("smelter_recipe_mode", "automatic"))
			var mode_name := _smelter_recipe_mode_name(recipe_mode)
			var product_kind := _smelter_product(building.get("ore_buffer", {}), recipe_mode)
			if product_kind.is_empty():
				var supply_note := _blacksmith_smelter_supply_note(cell, building)
				return "Fundidora (%s) aguardando minérios compatíveis; fila: %d. %s" % [mode_name, count, supply_note]
			var product_name := _item_name(product_kind)
			var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
			if float(building.get("timer", 0.0)) >= 2.2 and buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", ""))) and not str(buildings[output_cell].get("cargo", "")).is_empty():
				return "Fundidora (%s) aguardando espaço para %s na esteira." % [mode_name, product_name]
			var worker: Dictionary = _active_smelter_worker(cell)
			if not worker.is_empty():
				return "%s opera a fundidora (%s): +50%%; produz %s; fila %d." % [str(worker.get("name", "O ferreiro")), mode_name, product_name, count]
			return "Fundidora (%s) produz %s; fila: %d." % [mode_name, product_name, count]
		if kind == "belt_splitter":
			var splitter_filter := str(building.get("splitter_filter_item", ""))
			if STORAGE_ITEM_KINDS.has(splitter_filter):
				return "Distribuidor filtrando %s; E perto para limpar ou trocar." % _item_name(splitter_filter)
			return "Distribuidor aguardando carga; E perto com item na traseira configura o filtro."
		if kind == "belt_merger":
			var merger_input_priority := clampi(int(building.get("merger_input_priority", 0)), 0, 2)
			return "Combinador %s; E perto para mudar." % _merger_priority_label(merger_input_priority)
		if kind == "belt_crossing":
			return "Cruzamento: canais horizontal e vertical independentes."
		if kind == "wire_mill":
			var pending_wires := clampi(int(building.get("wire_output", 0)), 0, 2)
			var pending_wire_kind := str(building.get("wire_output_kind", "copper_wire"))
			if pending_wires > 0:
				var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
				if buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", ""))) and not str(buildings[output_cell].get("cargo", "")).is_empty():
					if pending_wire_kind == "nickel_wire":
						return "Estiradora aguardando saída: %d fios de níquel pendentes." % pending_wires
					return "Estiradora aguardando saída: %d fios pendentes." % pending_wires
				if pending_wire_kind == "nickel_wire":
					return "Estiradora enviando fios de níquel: %d pendentes." % pending_wires
				return "Estiradora enviando fios: %d pendentes." % pending_wires
			if str(building.get("cargo", "")) == "copper_plate":
				return "Estiradora processando uma placa de cobre."
			if str(building.get("cargo", "")) == NICKEL_INGOT_ID:
				return "Estiradora processando uma barra de níquel."
			return "Estiradora aguardando placa de cobre ou barra de níquel."
		if kind == "circuit_assembler":
			var input_buffer := _normalize_circuit_input_buffer(building.get("input_buffer", {}))
			var pending_circuit := clampi(int(building.get("circuit_output", 0)), 0, 1)
			if pending_circuit > 0:
				var output_cell := cell + DIRECTIONS[posmod(int(building.get("direction", 0)), DIRECTIONS.size())]
				if buildings.has(output_cell) and _is_belt_kind(str(buildings[output_cell].get("kind", ""))) and not str(buildings[output_cell].get("cargo", "")).is_empty():
					return "Montadora aguardando saída: circuito pendente."
				return "Montadora enviando circuito pendente."
			var copper_wire_count := int(input_buffer.get("copper_wire", 0))
			var nickel_wire_count := int(input_buffer.get("nickel_wire", 0))
			var wire_count := copper_wire_count + nickel_wire_count
			var plate_count := int(input_buffer.get("iron_plate", 0))
			if _circuit_recipe_ready(input_buffer):
				var remaining := maxf(0.0, CIRCUIT_ASSEMBLER_SECONDS - float(building.get("timer", 0.0)))
				return "Montadora processando circuito: %.1f s restantes." % remaining
			return "Montadora aguardando: %d/2 fios (Cu %d, Ni %d), %d/1 placa." % [wire_count, copper_wire_count, nickel_wire_count, plate_count]
		if kind == "storage_depot":
			var stored_items := _normalize_storage_buffer(building.get("stored_items", {}))
			var stored_count := _storage_buffer_count(stored_items)
			if stored_count <= 0:
				return "Depósito vazio: direcione uma esteira para ele."
			var contents: Array[String] = []
			for item in stored_items:
				contents.append("%s %d" % [_item_name(str(item)), int(stored_items[item])])
			if stored_count >= STORAGE_DEPOT_CAPACITY:
				return "Depósito cheio %d/%d: %s · E recolher." % [stored_count, STORAGE_DEPOT_CAPACITY, ", ".join(contents)]
			return "Depósito %d/%d: %s · E recolher." % [stored_count, STORAGE_DEPOT_CAPACITY, ", ".join(contents)]
	return "Fábrica ociosa: conecte uma mineradora, esteira e fundidora."


func _serialize_wild_creature(creature: Dictionary) -> Dictionary:
	return {
		"id": str(creature.get("id", "")),
		"species_id": str(creature.get("species_id", "")),
		"species_seed": int(creature.get("species_seed", 0)),
		"template": str(creature.get("template", "grazer")),
		"name": str(creature.get("name", "")),
		"position": _vector_to_array(creature.get("position", Vector2.ZERO)),
		"target_position": _vector_to_array(creature.get("target_position", Vector2.ZERO)),
		"health": int(creature.get("health", 1)),
		"max_health": int(creature.get("max_health", 1)),
		"speed": float(creature.get("speed", 40.0)),
		"damage": int(creature.get("damage", 1)),
		"ability_name": str(creature.get("ability_name", "Ritmo Selvagem")),
		"color_index": int(creature.get("color_index", 0)),
		"habitat_biome": str(creature.get("habitat_biome", "")),
		"state": str(creature.get("state", "roaming")),
		"hunger": float(creature.get("hunger", 0.0)),
		"think_timer": float(creature.get("think_timer", 0.0)),
		"attack_timer": float(creature.get("attack_timer", 0.0)),
		"recovery_timer": float(creature.get("recovery_timer", 0.0)),
		"rest_timer": float(creature.get("rest_timer", 0.0)),
		"rest_heal_timer": float(creature.get("rest_heal_timer", 0.0)),
		"decision_seed": int(creature.get("decision_seed", 1)),
		"decision_count": int(creature.get("decision_count", 0)),
		"target_id": str(creature.get("target_id", "")),
		"bond_xp": int(creature.get("bond_xp", 0)),
		"ability_unlocked": bool(creature.get("ability_unlocked", false)),
	}


func _serialize_companion(creature: Dictionary) -> Dictionary:
	var row := _serialize_wild_creature(creature)
	row.erase("position")
	row.erase("target_position")
	row.erase("state")
	row.erase("hunger")
	row.erase("think_timer")
	row.erase("attack_timer")
	row.erase("decision_seed")
	row.erase("decision_count")
	row.erase("target_id")
	row["evolution_stage"] = clampi(int(creature.get("evolution_stage", 0)), 0, 1)
	row["bond_charm_equipped"] = bool(creature.get("bond_charm_equipped", false))
	row["origin_body_id"] = str(creature.get("origin_body_id", "home_world"))
	return row


func _deserialize_wild_creature(row: Dictionary) -> Dictionary:
	var creature := _deserialize_companion(row)
	if creature.is_empty():
		return {}
	creature["position"] = _array_to_vector(row.get("position", []), _cell_center(spawn_cell))
	creature["target_position"] = _array_to_vector(row.get("target_position", row.get("position", [])), creature["position"])
	creature["state"] = str(row.get("state", "roaming"))
	creature["hunger"] = clampf(float(row.get("hunger", 0.0)), 0.0, 1.0)
	creature["think_timer"] = maxf(0.0, float(row.get("think_timer", 0.0)))
	creature["attack_timer"] = maxf(0.0, float(row.get("attack_timer", 0.0)))
	creature["recovery_timer"] = maxf(0.0, float(row.get("recovery_timer", 0.0)))
	creature["rest_timer"] = maxf(0.0, float(row.get("rest_timer", 0.0)))
	creature["rest_heal_timer"] = maxf(0.0, float(row.get("rest_heal_timer", 0.0)))
	creature["decision_seed"] = int(row.get("decision_seed", creature.get("species_seed", 1)))
	creature["decision_count"] = maxi(0, int(row.get("decision_count", 0)))
	creature["target_id"] = str(row.get("target_id", ""))
	return creature
