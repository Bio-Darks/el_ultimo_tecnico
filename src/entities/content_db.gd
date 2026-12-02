class_name ContentDB
extends RefCounted

var device: DeviceModel

var _faults: Dictionary = {}
var _parts: Dictionary = {}
var _clients: Dictionary = {}
var _cases: Dictionary = {}
var _tools: Dictionary = {}
var _events: Dictionary = {}
var _routes: Dictionary = {}


func _init() -> void:
	device = DeviceModel.new(GameData.DEVICE)
	_build_faults()
	_build_parts()
	_build_clients()
	_build_cases()
	_build_tools()
	_build_events()
	_build_routes()


func _build_faults() -> void:
	for fault_id in GameData.FAULTS:
		var fault := FaultModel.new(GameData.FAULTS[fault_id])
		_faults[fault.id] = fault


func _build_parts() -> void:
	for part_id in GameData.PARTS:
		var family: Dictionary = {}
		for quality in GameData.PARTS[part_id]:
			var part := PartModel.new(GameData.PARTS[part_id][quality])
			family[quality] = part
		_parts[part_id] = family


func _build_clients() -> void:
	for client_id in GameData.CLIENTS:
		var client := ClientModel.new(GameData.CLIENTS[client_id])
		_clients[client.id] = client


func _build_cases() -> void:
	for case_id in GameData.CASES:
		var case_model := CaseModel.new(GameData.CASES[case_id])
		_cases[case_model.id] = case_model


func _build_tools() -> void:
	for tool_id in GameData.TOOLS:
		var tool := ToolModel.new(GameData.TOOLS[tool_id])
		_tools[tool.id] = tool


func _build_events() -> void:
	for event_id in GameData.EVENTS:
		var event := EventModel.new(GameData.EVENTS[event_id])
		_events[event.id] = event


func _build_routes() -> void:
	for fault_id in GameData.REPAIR_ROUTES:
		var routes: Array[RepairRouteModel] = []
		for route_data in GameData.REPAIR_ROUTES[fault_id]:
			routes.append(RepairRouteModel.new(route_data))
		_routes[fault_id] = routes


func get_fault(fault_id: String) -> FaultModel:
	var fault: FaultModel = _faults.get(fault_id)
	return fault


func get_client(client_id: String) -> ClientModel:
	var client: ClientModel = _clients.get(client_id)
	return client


func get_case(case_id: String) -> CaseModel:
	var case_model: CaseModel = _cases.get(case_id)
	return case_model


func get_tool(tool_id: String) -> ToolModel:
	var tool: ToolModel = _tools.get(tool_id)
	return tool


func get_event(event_id: String) -> EventModel:
	var event: EventModel = _events.get(event_id)
	return event


func get_part(part_id: String, quality: String) -> PartModel:
	var family: Dictionary = _parts.get(part_id, {})
	var part: PartModel = family.get(quality)
	return part


func get_part_options(part_id: String) -> Array[PartModel]:
	var result: Array[PartModel] = []
	var family: Dictionary = _parts.get(part_id, {})
	for quality in ["original", "compatible", "used", "standard"]:
		if family.has(quality):
			result.append(family[quality])
	return result


func get_routes(fault_id: String) -> Array[RepairRouteModel]:
	var result: Array[RepairRouteModel] = []
	var routes: Array = _routes.get(fault_id, [])
	for route in routes:
		result.append(route)
	return result


func get_route(fault_id: String, route_id: String) -> RepairRouteModel:
	for route in get_routes(fault_id):
		if route.id == route_id:
			return route
	return null


func get_complication(fault_id: String, complication_id: String) -> ComplicationModel:
	var fault := get_fault(fault_id)
	if fault == null:
		return null
	return fault.get_complication(complication_id)


func all_case_ids() -> Array[String]:
	var result: Array[String] = []
	for case_id in _cases:
		result.append(str(case_id))
	return result


func all_cases() -> Array[CaseModel]:
	var result: Array[CaseModel] = []
	for case_model in _cases.values():
		result.append(case_model)
	return result


func all_faults() -> Array[FaultModel]:
	var result: Array[FaultModel] = []
	for fault in _faults.values():
		result.append(fault)
	return result


func shop_tools() -> Array[ToolModel]:
	var result: Array[ToolModel] = []
	for tool in _tools.values():
		if not tool.meta:
			result.append(tool)
	return result


func all_events() -> Array[EventModel]:
	var result: Array[EventModel] = []
	for event in _events.values():
		result.append(event)
	return result


func validate() -> Array[String]:
	var errors: Array[String] = []

	if _faults.size() != 8:
		errors.append("Se esperaban 8 averías y hay %d." % _faults.size())
	if _cases.size() != 15:
		errors.append("Se esperaban 15 casos y hay %d." % _cases.size())
	if _clients.size() != 11:
		errors.append("Se esperaban 11 clientes y hay %d." % _clients.size())
	if _tools.size() != 4:
		errors.append("Se esperaban 4 herramientas y hay %d." % _tools.size())
	if _events.size() != 8:
		errors.append("Se esperaban 8 eventos y hay %d." % _events.size())
	if _routes.size() != 8:
		errors.append("Se esperaban rutas para 8 averías y hay %d." % _routes.size())

	for fault in _faults.values():
		var fault_model: FaultModel = fault
		if not _parts.has(fault_model.part_id):
			errors.append(
				"La avería %s apunta a una familia de piezas inexistente." % fault_model.id
			)
		if fault_model.minigame not in ["heat_pry", "screws_connector", "cleaning", "solder_joint"]:
			errors.append(
				(
					"La avería %s usa un minijuego desconocido: %s."
					% [fault_model.id, fault_model.minigame]
				)
			)
		if device.get_component(fault_model.target).is_empty():
			errors.append(
				(
					"La avería %s apunta a un componente inexistente: %s."
					% [fault_model.id, fault_model.target]
				)
			)
		for test_id in GameData.TESTS:
			if not fault_model.test_data.has(test_id):
				errors.append(
					"La avería %s no tiene datos para la prueba %s." % [fault_model.id, test_id]
				)
				continue
			var test_data: Dictionary = fault_model.test_data[test_id]
			if str(test_data.get("summary", "")) == "":
				errors.append("La avería %s no resume la prueba %s." % [fault_model.id, test_id])
			var readings: Array = test_data.get("readings", [])
			if readings.size() < 2:
				errors.append(
					"La avería %s necesita al menos dos lecturas en %s." % [fault_model.id, test_id]
				)
		if fault_model.symptoms.is_empty():
			errors.append("La avería %s no tiene síntomas." % fault_model.id)
		if fault_model.symptom_tags.size() < 2:
			errors.append("La avería %s no comparte etiquetas de síntomas." % fault_model.id)
		if fault_model.expected_evidence.is_empty():
			errors.append("La avería %s no declara evidencia esperada." % fault_model.id)

	for fault_id in _faults:
		var routes: Array = _routes.get(fault_id, [])
		if routes.size() < 2:
			errors.append("La avería %s necesita al menos dos rutas de reparación." % fault_id)
		for route in routes:
			var route_model: RepairRouteModel = route
			if route_model.id == "":
				errors.append("La avería %s tiene una ruta sin id." % fault_id)
			if (
				route_model.minigame
				not in ["heat_pry", "screws_connector", "cleaning", "solder_joint"]
			):
				errors.append(
					(
						"La ruta %s de %s usa un minijuego desconocido: %s."
						% [route_model.id, fault_id, route_model.minigame]
					)
				)
			if route_model.requires_upgrade != "":
				var known_upgrades := ["microscope", "soldering_station", "agenda"]
				if route_model.requires_upgrade not in known_upgrades:
					errors.append(
						(
							"La ruta %s pide una mejora desconocida: %s."
							% [route_model.id, route_model.requires_upgrade]
						)
					)
		var fault_model: FaultModel = _faults[fault_id]
		if fault_model.complications.is_empty():
			errors.append("La avería %s no tiene causa secundaria." % fault_id)
		if fault_model.complication_hint == "":
			errors.append("La avería %s no telegrafía su causa secundaria." % fault_id)

	for part_id in _parts:
		var family: Dictionary = _parts[part_id]
		if family.is_empty():
			errors.append("La familia de piezas %s está vacía." % part_id)
		if part_id not in ["cleaning", "solder"] and family.size() < 3:
			errors.append("La familia de piezas %s no tiene las tres calidades." % part_id)
		if part_id in ["cleaning", "solder"] and not family.has("standard"):
			errors.append("La familia %s no tiene kit estándar." % part_id)

	var used_faults: Dictionary = {}
	var used_clients: Dictionary = {}
	for case_model in _cases.values():
		var case_data: CaseModel = case_model
		if not _clients.has(case_data.client_id):
			errors.append("El caso %s apunta a un cliente inexistente." % case_data.id)
		if not _faults.has(case_data.fault_id):
			errors.append("El caso %s apunta a una avería inexistente." % case_data.id)
			continue
		used_faults[case_data.fault_id] = true
		used_clients[case_data.client_id] = true
		if case_data.budget <= 0:
			errors.append("El caso %s no paga nada." % case_data.id)
		if case_data.difficulty < 1 or case_data.difficulty > 3:
			errors.append("El caso %s tiene dificultad fuera de rango." % case_data.id)
		var fault_model: FaultModel = _faults[case_data.fault_id]
		var options := get_part_options(fault_model.part_id)
		if options.is_empty():
			errors.append("El caso %s no tiene piezas disponibles." % case_data.id)
			continue
		var cheapest := 999999
		for part in options:
			cheapest = mini(cheapest, part.cost)
		if cheapest >= case_data.budget:
			errors.append("El caso %s no cubre ni la pieza más barata." % case_data.id)

	for fault_id in _faults:
		if not used_faults.has(fault_id):
			errors.append("La avería %s no aparece en ningún caso." % fault_id)
	for client_id in _clients:
		if not used_clients.has(client_id):
			errors.append("El cliente %s no aparece en ningún caso." % client_id)

	for tool in _tools.values():
		var tool_model: ToolModel = tool
		if tool_model.cost <= 0:
			errors.append("La herramienta %s no tiene coste." % tool_model.id)
		if tool_model.effect not in ["heat", "screws", "diagnosis", "clean"]:
			errors.append("La herramienta %s tiene un efecto desconocido." % tool_model.id)

	for event in _events.values():
		var event_model: EventModel = event
		if event_model.options.size() < 2:
			errors.append("El evento %s necesita al menos dos opciones." % event_model.id)
		if event_model.min_week < 1 or event_model.min_week > GameData.CAMPAIGN_WEEKS:
			errors.append("El evento %s tiene una semana mínima fuera de rango." % event_model.id)

	return errors
