extends "res://scripts/game_module_20.gd"

const SHIP_PART_COSTS: Dictionary = {
	"core": {"circuit": 2, "silicon_wafer": 1},
	"hull": {"steel_plate": 1, "structural_alloy": 1},
	"engine": {"steel_plate": 3, "nichrome_bar": 1, "bronze_bar": 1},
	"tank": {"steel_plate": 1, "aluminum_plate": 2},
	"cargo_hold": {"steel_plate": 2, "circuit": 1},
	"crew_quarters": {"steel_plate": 2, "wood": 2},
	"orbital_foundry": {"steel_plate": 3, "circuit": 2},
	"hydroponics": {"steel_plate": 2, "circuit": 1, "aluminum_plate": 1},
	"ship_cannon": {"steel_plate": 2, "circuit": 1},
	"boarding_pod": {"steel_plate": 1, "circuit": 1, "aluminum_plate": 1},
	"orbital_scanner": {"steel_plate": 2, "circuit": 2, "silicon_wafer": 1, "resonance_lattice": 1},
	"spectral_array": {"spectral_data": 2, "circuit": 2, "silicon_wafer": 1},
}
const SHIP_PART_MASS: Dictionary = {"core": 3, "hull": 1, "engine": 5, "tank": 3, "cargo_hold": 4, "crew_quarters": 4, "orbital_foundry": 7, "hydroponics": 6, "ship_cannon": 5, "boarding_pod": 3, "orbital_scanner": 3, "spectral_array": 1}
const SHIP_FINISH_COLORS: Array[Color] = [Color("55734d"), Color("8b6f4e"), Color("668d9d"), Color("a9a78c")]
const SHIP_FUEL_PER_TANK: int = 4
const SHIP_FOUNDRY_SECONDS_PER_BATCH: float = 3.0
const SHIP_HYDROPONICS_SECONDS_PER_BATCH: float = 90.0
const MAX_SHIP_CREW: int = 2
const MAX_SHIP_MODULES: int = 128
const MAX_SHIP_COORDINATE: int = 16

var ship_crew: Array[Dictionary] = []
var ship_foundry_progress: float = 0.0
var ship_hydroponics_progress: float = 0.0


func _ensure_ship_workshop_ui() -> void:
	if is_instance_valid(ship_workshop_ui):
		return
	var ui_script := preload("res://scripts/ship_workshop_ui.gd")
	ship_workshop_ui = ui_script.new()
	add_child(ship_workshop_ui)
	ship_workshop_ui.call("setup", self)


func _open_ship_workshop(pad_cell: Vector2i) -> void:
	if current_layer != "surface" or not buildings.has(pad_cell) or str(buildings[pad_cell].get("kind", "")) != "orbital_launch_pad":
		return
	if not orbital_survey_unlocked:
		status_message = "Lance o satélite de levantamento antes de abrir a oficina da nave."
		return
	if orbital_map_active:
		_toggle_orbital_map()
	shipyard_open = true
	player.call("set_touch_direction", Vector2.ZERO)
	ship_workshop_ui.call("open")
	queue_redraw()


func _close_ship_workshop() -> void:
	shipyard_open = false
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("close")
	player.call("set_touch_direction", Vector2.ZERO)
	queue_redraw()


func _on_ship_workshop_action(action: String) -> void:
	match action:
		"logic":
			shipyard_deck = "logic"
			status_message = "Deck lógico: selecione uma peça e toque numa célula livre."
		"visual":
			shipyard_deck = "visual"
			status_message = "Deck visual: escolha um acabamento e toque numa peça instalada."
		"refuel":
			_refuel_ship()
		"launch":
			_launch_player_ship()
		"routes":
			call("_ensure_ship_routes_open")
		"map":
			_close_ship_workshop()
			_toggle_orbital_map()
		"close":
			_close_ship_workshop()
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("refresh")
	_refresh_hud()
	queue_redraw()


func _select_ship_module(kind: String) -> void:
	if ship_orbital:
		status_message = "O projeto fica bloqueado depois que a nave entra em órbita."
		return
	if kind != "remove" and not SHIP_PART_COSTS.has(kind):
		return
	shipyard_selected_module = kind
	if kind == "remove":
		status_message = "Toque numa peça para desmontá-la."
	else:
		status_message = "Toque numa célula livre para %s (%s)." % [_ship_part_name(kind), _cost_text(SHIP_PART_COSTS[kind])]
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("refresh")


func _select_ship_finish(index: int) -> void:
	if ship_orbital or shipyard_deck != "visual":
		return
	shipyard_selected_finish = clampi(index, 0, SHIP_FINISH_COLORS.size() - 1)
	status_message = "Acabamento selecionado. Toque numa peça instalada."
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("refresh")


func _on_ship_cell_pressed(cell: Vector2i) -> void:
	if not shipyard_open or ship_orbital:
		return
	if shipyard_deck == "visual":
		if not ship_modules.has(cell):
			status_message = "O acabamento só pode ser aplicado a uma peça instalada."
		else:
			ship_finishes[cell] = shipyard_selected_finish
			status_message = "Acabamento aplicado; massa e empuxo não mudaram."
	elif shipyard_selected_module == "remove":
		_remove_ship_module(cell)
	else:
		_build_ship_module(cell, shipyard_selected_module)
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("refresh")
	queue_redraw()


func _build_ship_module(cell: Vector2i, kind: String) -> void:
	if ship_orbital or not SHIP_PART_COSTS.has(kind):
		return
	if ship_modules.size() >= MAX_SHIP_MODULES or abs(cell.x) > MAX_SHIP_COORDINATE or abs(cell.y) > MAX_SHIP_COORDINATE:
		status_message = "A grade atingiu o limite desta versão."
		return
	if ship_modules.has(cell):
		status_message = "Essa célula já tem uma peça."
		return
	if kind == "core":
		if not ship_modules.is_empty() or cell != Vector2i.ZERO:
			status_message = "O computador é único e precisa ficar na origem da grade."
			return
	elif not ship_modules.has(Vector2i.ZERO):
		status_message = "Instale primeiro o computador no centro da grade."
		return
	else:
		var connected := false
		for direction in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			if ship_modules.has(cell + direction):
				connected = true
				break
		if not connected:
			status_message = "Cada peça precisa tocar outra peça pelo lado."
			return
	var missing := _ship_missing_cost(kind)
	if not missing.is_empty():
		status_message = "Faltam materiais para %s: %s." % [_ship_part_name(kind), _cost_text(missing)]
		return
	for item in SHIP_PART_COSTS[kind]:
		inventory[item] = int(inventory.get(item, 0)) - int(SHIP_PART_COSTS[kind][item])
	ship_modules[cell] = kind
	ship_finishes[cell] = 0
	status_message = "%s instalada." % _ship_part_name(kind)


func _remove_ship_module(cell: Vector2i) -> void:
	if ship_orbital or not ship_modules.has(cell):
		status_message = "Não há uma peça desmontável nessa célula."
		return
	var remaining: Dictionary = ship_modules.duplicate()
	var kind := str(remaining[cell])
	var current_counts: Dictionary = _ship_stats()["counts"]
	if kind == "crew_quarters" and int(current_counts.get("crew_quarters", 0)) <= ship_crew.size():
		status_message = "Adicione outro alojamento antes de remover o usado pela tripulação."
		return
	if kind == "orbital_foundry" and _ship_has_crew_role("blacksmith") and int(current_counts.get("orbital_foundry", 0)) <= 1:
		status_message = "A tripulação precisa da fundição orbital para continuar trabalhando."
		return
	if kind == "hydroponics" and _ship_has_crew_role("farmer") and int(current_counts.get("hydroponics", 0)) <= 1:
		status_message = "O fazendeiro precisa da hidroponia orbital para continuar trabalhando."
		return
	remaining.erase(cell)
	if not _ship_layout_connected(remaining):
		status_message = "A remoção separaria peças ou deixaria a nave sem computador."
		return
	ship_modules = remaining
	ship_finishes.erase(cell)
	for item in SHIP_PART_COSTS[kind]:
		var refund := floori(float(SHIP_PART_COSTS[kind][item]) * 0.5)
		if refund > 0:
			inventory[item] = int(inventory.get(item, 0)) + refund
	status_message = "%s desmontada; metade arredondada dos materiais voltou ao inventário." % _ship_part_name(kind)


func _ship_layout_connected(modules: Dictionary) -> bool:
	if modules.is_empty():
		return true
	if not modules.has(Vector2i.ZERO) or str(modules[Vector2i.ZERO]) != "core":
		return false
	var visited: Dictionary = {Vector2i.ZERO: true}
	var frontier: Array[Vector2i] = [Vector2i.ZERO]
	while not frontier.is_empty():
		var cell: Vector2i = frontier.pop_front()
		for direction in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
			var neighbor: Vector2i = cell + Vector2i(direction)
			if modules.has(neighbor) and not visited.has(neighbor):
				visited[neighbor] = true
				frontier.append(neighbor)
	return visited.size() == modules.size()


func _ship_missing_cost(kind: String) -> Dictionary:
	var missing: Dictionary = {}
	for item in SHIP_PART_COSTS.get(kind, {}):
		var amount := int(SHIP_PART_COSTS[kind][item]) - int(inventory.get(item, 0))
		if amount > 0:
			missing[item] = amount
	return missing


func _ship_part_name(kind: String) -> String:
	match kind:
		"core": return "computador"
		"hull": return "casco"
		"engine": return "motor"
		"tank": return "tanque"
		"cargo_hold": return "porão de carga"
		"crew_quarters": return "alojamento"
		"orbital_foundry": return "fundição orbital"
		"hydroponics": return "hidroponia orbital"
		"ship_cannon": return "canhão orbital"
		"boarding_pod": return "cápsula de abordagem"
		"orbital_scanner": return "scanner orbital"
		"spectral_array": return "matriz espectral"
		"remove": return "modo de desmontagem"
	return "peça"


func _ship_grid_bounds() -> Array[int]:
	var min_x := -3
	var max_x := 3
	var min_y := -3
	var max_y := 3
	for cell_variant in ship_modules:
		var cell: Vector2i = cell_variant
		min_x = mini(min_x, maxi(-MAX_SHIP_COORDINATE - 2, cell.x - 2))
		max_x = maxi(max_x, mini(MAX_SHIP_COORDINATE + 2, cell.x + 2))
		min_y = mini(min_y, maxi(-MAX_SHIP_COORDINATE - 2, cell.y - 2))
		max_y = maxi(max_y, mini(MAX_SHIP_COORDINATE + 2, cell.y + 2))
	var bounds: Array[int] = [min_x, max_x, min_y, max_y]
	return bounds


func _ship_stats() -> Dictionary:
	var counts: Dictionary = {"core": 0, "hull": 0, "engine": 0, "tank": 0, "cargo_hold": 0, "crew_quarters": 0, "orbital_foundry": 0, "hydroponics": 0, "ship_cannon": 0, "boarding_pod": 0, "orbital_scanner": 0, "spectral_array": 0}
	var mass := 0
	var thrust := 0
	var capacity := 0
	for kind_variant in ship_modules.values():
		var kind := str(kind_variant)
		if counts.has(kind):
			counts[kind] += 1
			mass += int(SHIP_PART_MASS[kind])
			if kind == "engine":
				thrust += 12
			elif kind == "tank":
				capacity += SHIP_FUEL_PER_TANK
	var reasons: Array[String] = []
	if int(counts["core"]) != 1:
		reasons.append("1 computador")
	if int(counts["hull"]) < 1:
		reasons.append("1 casco")
	if int(counts["engine"]) < 1:
		reasons.append("1 motor")
	if int(counts["tank"]) < 1:
		reasons.append("1 tanque")
	if ship_crew.size() > int(counts["crew_quarters"]):
		reasons.append("alojamento para a tripulação")
	if _ship_has_crew_role("blacksmith") and int(counts["orbital_foundry"]) < 1:
		reasons.append("fundição para o ferreiro")
	if _ship_has_crew_role("farmer") and int(counts["hydroponics"]) < 1:
		reasons.append("hidroponia para o fazendeiro")
	if thrust < mass:
		reasons.append("empuxo %d/%d" % [thrust, mass])
	return {
		"counts": counts,
		"mass": mass,
		"thrust": thrust,
		"capacity": capacity,
		"fuel": ship_fuel,
		"ready": reasons.is_empty(),
		"reasons": reasons,
	}


func _ship_has_crew_role(role: String) -> bool:
	for member in ship_crew:
		if str(member.get("role", "")) == role:
			return true
	return false


func _refuel_ship() -> void:
	if ship_orbital:
		status_message = "A nave já está em órbita; reabastecimento fica para a viagem espacial."
		return
	var stats := _ship_stats()
	var available_space := int(stats["capacity"]) - ship_fuel
	var available_fuel := maxi(0, int(inventory.get("refined_fuel", 0)))
	if available_space <= 0:
		status_message = "Instale um tanque ou complete os tanques antes de abastecer."
		return
	if available_fuel <= 0:
		status_message = "Falta combustível refinado no inventário."
		return
	var transferred := mini(available_space, available_fuel)
	ship_fuel += transferred
	inventory["refined_fuel"] = available_fuel - transferred
	status_message = "%d unidades de combustível transferidas para os tanques." % transferred


func _launch_player_ship() -> void:
	if ship_orbital:
		status_message = "A nave já está em órbita; o projeto desta versão não pousa."
		return
	if not orbital_survey_unlocked:
		status_message = "Lance o satélite de levantamento antes da primeira nave."
		return
	var stats := _ship_stats()
	if not bool(stats["ready"]):
		status_message = "Projeto não está pronto: %s." % ", ".join(stats["reasons"])
		return
	if ship_fuel < 1:
		status_message = "Abasteça pelo menos uma unidade de combustível refinado antes do lançamento."
		return
	ship_fuel -= 1
	ship_orbital = true
	shipyard_open = false
	if is_instance_valid(ship_workshop_ui):
		ship_workshop_ui.call("close")
	status_message = "Nave lançada e mantida em órbita; pressione Z ou use Mapa Orbital."
	queue_redraw()
	_refresh_hud()
