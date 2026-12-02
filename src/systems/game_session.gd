extends Node

signal state_changed
signal game_started
signal day_started
signal day_ended
signal run_ended
signal menu_requested
signal toast_requested(message: String, kind: String)
signal minigame_requested(
	minigame_id: String, difficulty: float, tool_bonus: float, modifiers: Dictionary
)
signal celebration(kind: String, title: String, amount: int)
signal review_ready(review: Dictionary)

var content: ContentDB
var state: RunState
var meta: Dictionary = {}
var save_service: SaveService
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	content = ContentDB.new()
	save_service = SaveService.new()
	meta = save_service.load_meta()
	_ensure_meta_defaults()
	rng.randomize()
	for error in content.validate():
		push_error("Contenido: %s" % error)


func new_run() -> void:
	var seed := int(Time.get_unix_time_from_system()) + randi()
	if bool(meta.get("campaign_complete", false)):
		meta["campaign_week"] = 1
		meta["campaign_complete"] = false
		save_service.save_meta(meta)
	var unlocked: Array[String] = []
	for tool_id in meta.get("unlocked_tools", []):
		unlocked.append(str(tool_id))
	var upgrades: Array[String] = []
	for upgrade_id in meta.get("unlocked_upgrades", []):
		upgrades.append(str(upgrade_id))
	var week := clampi(int(meta.get("campaign_week", 1)), 1, GameData.CAMPAIGN_WEEKS)
	var contract := Campaign.contract_for_week(week)
	state = RunState.new()
	state.start(seed, unlocked, content.all_case_ids(), week, upgrades, str(contract.get("id", "")))
	rng.seed = seed
	_persist()
	emit_signal("game_started")
	emit_signal("state_changed")


func has_save() -> bool:
	return save_service.has_run()


func continue_run() -> bool:
	var loaded := save_service.load_run()
	if loaded == null:
		emit_signal("toast_requested", "No se pudo cargar la partida guardada.", "error")
		return false
	state = loaded
	rng.seed = state.rng_seed
	if state.rng_state != 0:
		rng.state = state.rng_state
	if state.run_over:
		emit_signal("run_ended")
	elif state.day_closed:
		emit_signal("day_ended")
	else:
		emit_signal("game_started")
	emit_signal("state_changed")
	return true


func has_active_run() -> bool:
	return state != null and not state.run_over


func persist() -> void:
	_persist()


func return_to_menu() -> void:
	if state != null and not state.run_over:
		_persist()
	emit_signal("menu_requested")


func select_case(case_id: String) -> void:
	if not _can_act():
		return
	if state.has_active_case():
		_toast("Termina o abandona el encargo actual.", "error")
		return
	if not state.queue.has(case_id):
		_toast("Ese encargo ya no está disponible.", "error")
		return
	var case_model := content.get_case(case_id)
	var client := content.get_client(case_model.client_id) if case_model != null else null
	var patience := Patience.initial(client, case_model)
	var archetype := "normal" if client == null else client.archetype
	var tip_bonus := 0 if client == null else client.tip_bonus
	state.start_case(case_id, patience, archetype, tip_bonus)
	Sfx.play("click")
	if client != null:
		_toast("Llega %s. «%s»" % [client.name, client.quote], "warning")
	_persist()
	emit_signal("state_changed")


func active_case_model() -> CaseModel:
	if state == null:
		return null
	return content.get_case(state.active_case_id())


func active_fault() -> FaultModel:
	var case_model := active_case_model()
	if case_model == null:
		return null
	return content.get_fault(case_model.fault_id)


func active_client() -> ClientModel:
	var case_model := active_case_model()
	if case_model == null:
		return null
	return content.get_client(case_model.client_id)


func run_test(test_id: String) -> void:
	if not _can_act():
		return
	if not state.has_active_case():
		return
	if state.has_test(test_id):
		_toast("Ya has hecho esa prueba.", "info")
		return
	var cash_cost := Diagnosis.test_cash_cost(test_id)
	if cash_cost > 0 and not state.can_afford(cash_cost):
		_toast("No te llega la caja para esa prueba.", "error")
		return
	var cost := Diagnosis.test_cost(test_id, state)
	state.advance_time(cost)
	if cash_cost > 0:
		state.add_cash(-cash_cost)
	var fault := active_fault()
	state.add_test(
		test_id, Diagnosis.clue_for(fault, test_id), Diagnosis.readings_for(fault, test_id)
	)
	Sfx.play("click")
	if _drain_patience(test_id):
		_persist()
		emit_signal("state_changed")
		return
	_persist()
	emit_signal("state_changed")
	if state.time_minutes > GameData.DAY_CLOSE_MINUTES:
		_toast("El taller está cerrado. Puedes terminar o cerrar el día.", "warning")
	else:
		_toast("Lecturas registradas: -%d min. La interpretación es tuya." % cost, "info")


func make_diagnosis(fault_id: String) -> void:
	if not _can_act() or not state.has_active_case():
		return
	if bool(state.active_case.get("diagnosis_correct", false)):
		return
	var case_model := active_case_model()
	if case_model == null:
		return
	var fault := active_fault()
	var client := active_client()
	if Diagnosis.is_correct(case_model, fault_id):
		state.set_diagnosis(fault_id, true)
		_roll_complication(case_model, fault, client)
		Sfx.play("success")
		if not _drain_patience("diagnosis"):
			_toast("Diagnóstico confirmado: %s." % content.get_fault(fault_id).name, "success")
	else:
		state.set_diagnosis(fault_id, false)
		state.add_reputation(-3)
		state.advance_time(20)
		state.add_test(
			"wrong_guess", "El cliente sigue con el mismo síntoma. Descarta esa hipótesis."
		)
		Sfx.play("error")
		if _drain_patience("wrong_guess"):
			_persist()
			emit_signal("state_changed")
			return
		_toast("No es esa avería. -20 min y -3 reputación.", "error")
	_persist()
	emit_signal("state_changed")
	_check_failure()


func inspect_repair() -> void:
	if not _can_act() or not state.has_active_case():
		return
	if not bool(state.active_case.get("diagnosis_correct", false)):
		return
	if bool(state.active_case.get("complication_inspected", false)):
		return
	state.advance_time(GameData.INSPECT_COST)
	state.reveal_complication()
	Sfx.play("click")
	if _drain_patience("inspect"):
		_persist()
		emit_signal("state_changed")
		return
	_persist()
	emit_signal("state_changed")
	_toast("Inspección terminada: causa secundaria revelada.", "info")


func select_route(route_id: String) -> void:
	if not _can_act() or not state.has_active_case():
		return
	if not bool(state.active_case.get("diagnosis_correct", false)):
		return
	if str(state.active_case.get("route_id", "")) != "":
		return
	var fault := active_fault()
	if fault == null:
		return
	var route := content.get_route(fault.id, route_id)
	if route == null or not RepairPlan.route_is_available(route, state):
		_toast("Esa ruta no está disponible.", "error")
		return
	if not state.can_afford(route.cost):
		_toast("No te llega la caja para esa ruta.", "error")
		return
	if route.cost > 0:
		state.add_cash(-route.cost)
	state.set_route(route.id, route.name, route.cost, route.time, route.risk, route.precision)
	Sfx.play("pop")
	if _drain_patience("route"):
		_persist()
		emit_signal("state_changed")
		return
	_persist()
	emit_signal("state_changed")
	_toast("Ruta elegida: %s. Ahora elige la pieza." % route.name, "info")


func select_part(quality: String) -> void:
	if not _can_act() or not state.has_active_case():
		return
	if not bool(state.active_case.get("diagnosis_correct", false)):
		return
	if str(state.active_case.get("route_id", "")) == "":
		_toast("Elige una ruta de reparación primero.", "error")
		return
	if str(state.active_case.get("part_quality", "")) != "":
		return
	var fault := active_fault()
	if fault == null:
		return
	var part := content.get_part(fault.part_id, quality)
	if part == null:
		return
	var cost := Economy.part_cost(part, state)
	if not state.can_afford(cost):
		_toast("No te llega la caja para esa pieza.", "error")
		return
	state.add_cash(-cost)
	state.set_part(quality, cost, part.name, part.reliability)
	Sfx.play("pop")
	if _drain_patience("part"):
		_persist()
		emit_signal("state_changed")
		return
	_persist()
	emit_signal("state_changed")
	_toast("Pieza comprada: %s (-$%d)." % [part.name, cost], "info")


func start_repair() -> void:
	if not _can_act() or not state.has_active_case():
		return
	if not bool(state.active_case.get("diagnosis_correct", false)):
		return
	if str(state.active_case.get("route_id", "")) == "":
		_toast("Elige una ruta de reparación primero.", "error")
		return
	if str(state.active_case.get("part_quality", "")) == "":
		_toast("Elige una pieza primero.", "error")
		return
	if bool(state.active_case.get("repair_done", false)):
		return
	var fault := active_fault()
	var case_model := active_case_model()
	if fault == null or case_model == null:
		return
	var route := content.get_route(fault.id, str(state.active_case.get("route_id", "")))
	if route == null:
		return
	var complication := _active_complication()
	var difficulty := Repair.difficulty_for(case_model, fault)
	difficulty += RepairPlan.difficulty_for(route, complication)
	var bonus := Repair.tool_bonus(fault, state)
	var minigame_id := route.minigame if route.minigame != "" else fault.minigame
	var modifiers := {
		"precision": RepairPlan.precision_for(route, complication),
		"route_name": route.name,
		"complication_name": "" if complication == null else complication.name,
		"fault_id": fault.id,
		"target": fault.target,
		"target_label": fault.name,
	}
	emit_signal("minigame_requested", minigame_id, difficulty, bonus, modifiers)


func finish_repair(score: float) -> void:
	if not _can_act() or not state.has_active_case():
		return
	var fault := active_fault()
	if fault == null:
		return
	var quality := str(state.active_case.get("part_quality", ""))
	var part := content.get_part(fault.part_id, quality)
	if part == null:
		return
	var route := content.get_route(fault.id, str(state.active_case.get("route_id", "")))
	var complication := _active_complication()
	var result := Repair.outcome(score, part, rng, route, complication)
	var perfect := Rewards.is_perfect(result)
	state.advance_time(int(result.get("time", 0)))
	state.add_reputation(int(result.get("reputation", 0)))
	state.set_repair_result(score, result)
	var success := bool(result.get("success", false))
	_drain_patience("repair")
	if bool(state.active_case.get("recording", false)):
		if success and not perfect:
			state.add_reputation(-1)
		elif not success:
			state.add_reputation(-2)
	if success and score > float(state.day_stats.get("best_score", 0.0)):
		state.day_stats["best_score"] = clampf(score, 0.0, 100.0)
	if success:
		Sfx.play("perfect" if perfect else "success")
		if perfect:
			emit_signal("celebration", "perfect", "PERFECTO", int(round(score)))
		else:
			emit_signal("celebration", "repair_success", str(result.get("message", "")), 0)
	else:
		state.streak = 0
		Sfx.play("glitch")
		emit_signal("celebration", "repair_failure", str(result.get("message", "")), 0)
	if bool(state.active_case.get("patience_lost", false)):
		_toast("El cliente ha perdido la paciencia. Aun así, puedes entregar.", "warning")
	_toast(str(result.get("message", "")), "success" if success else "error")
	_persist()
	emit_signal("state_changed")
	_check_failure()


func deliver_case() -> void:
	if not _can_act() or not state.has_active_case():
		return
	if not bool(state.active_case.get("repair_done", false)):
		return
	var case_model := active_case_model()
	if case_model == null:
		return
	var result: Dictionary = state.active_case.get("repair_result", {})
	var client := active_client()
	var claim := Rewards.claim_for(state, case_model)
	var tip := Rewards.tip_for(state, result, claim)
	var review := Rewards.review_for(state, case_model, client, result, tip, claim)
	var payment := int(review.get("payment", case_model.budget))
	var reputation_base := Repair.delivery_reputation(state)
	var reputation_total := reputation_base + int(review.get("reputation_delta", 0))
	if bool(state.active_case.get("recording", false)):
		reputation_total += 2
		review["recording_bonus"] = 2
	var rival_choice := str(state.active_case.get("rival_choice", ""))
	if rival_choice == "denounce":
		reputation_total += 3
		review["rival_bonus"] = 3
	elif rival_choice == "silence":
		state.add_cash(15)
		reputation_total -= 1
		review["rival_bonus"] = -1
	if claim:
		state.claims += 1
	state.add_cash(payment + tip)
	state.add_reputation(reputation_total)
	var repair_score := float(state.active_case.get("repair_score", 0.0))
	state.record_delivery(tip, Rewards.is_perfect(result), repair_score, not claim)
	review["streak"] = state.streak
	review["reputation_total"] = reputation_total
	review["cash_total"] = payment + tip
	state.last_review = review
	state.complete_active_case()
	Sfx.play("cash")
	if claim:
		_toast(
			(
				"Diagnóstico incompleto: el cliente descuenta parte del pago. +$%d (%+d rep)."
				% [payment + tip, reputation_total]
			),
			"error"
		)
	else:
		_toast(
			"Entregado. +$%d · propina $%d · reputación %+d." % [payment, tip, reputation_total],
			"success"
		)
	_persist()
	emit_signal("state_changed")
	_emit_delivery_feedback(claim, tip, state.streak, payment)
	emit_signal("review_ready", review)
	_check_failure()


func _emit_delivery_feedback(claim: bool, tip: int, streak: int, payment: int) -> void:
	if claim:
		emit_signal("celebration", "claim", "DIAGNÓSTICO INCOMPLETO", 0)
		return
	if tip > 0:
		emit_signal("celebration", "tip", "PROPINA +$%d" % tip, tip)
	else:
		emit_signal("celebration", "delivery", "ENTREGADO", payment)
	if streak >= 2:
		emit_signal("celebration", "streak", "RACHA x%d" % streak, streak)


func abandon_case() -> void:
	if not _can_act() or not state.has_active_case():
		return
	state.add_reputation(-5)
	state.streak = 0
	state.expire_active_case()
	Sfx.play("error")
	_toast("Encargo abandonado. -5 reputación y racha a cero.", "error")
	_persist()
	emit_signal("state_changed")
	_check_failure()


func calm_client() -> void:
	if not _can_act() or not state.has_active_case():
		return
	if bool(state.active_case.get("calm_used", false)):
		return
	if bool(state.active_case.get("patience_lost", false)):
		return
	if not state.can_afford(GameData.CALM_CASH):
		_toast("No te llega la caja para calmarlo.", "error")
		return
	state.add_cash(-GameData.CALM_CASH)
	state.advance_time(GameData.CALM_COST)
	var archetype := str(state.active_case.get("client_archetype", "normal"))
	var restore := GameData.CALM_RESTORE + (10 if archetype == "dramatic" else 0)
	state.calm_client(restore)
	Sfx.play("pop")
	_persist()
	emit_signal("state_changed")
	_toast("Le invitas a un café. Paciencia +%d." % restore, "success")


func set_recording(allowed: bool) -> void:
	if not _can_act() or not state.has_active_case():
		return
	if bool(state.active_case.get("recording_decided", false)):
		return
	if str(state.active_case.get("client_archetype", "")) != "influencer":
		return
	state.set_recording(allowed)
	if allowed:
		state.add_reputation(1)
		_toast("Vane graba la reparación. Reputación +1; los fallos se notan más.", "warning")
	else:
		if _drain_patience("recording_forbidden"):
			_persist()
			emit_signal("state_changed")
			return
		_toast("Prohíbes la cámara. Vane se impacienta.", "warning")
	_persist()
	emit_signal("state_changed")


func resolve_rival(choice: String) -> void:
	if not _can_act() or not state.has_active_case():
		return
	if str(state.active_case.get("client_archetype", "")) != "rival":
		return
	if not bool(state.active_case.get("complication_known", false)):
		return
	if str(state.active_case.get("rival_choice", "")) != "":
		return
	if choice != "denounce" and choice != "silence":
		return
	state.set_rival_choice(choice)
	if choice == "denounce":
		state.add_reputation(3)
		_toast("Denuncias el sabotaje de Gustavo. Reputación +3.", "success")
	else:
		_toast("Cobras $15 y callas. Reputación -1 al entregar.", "warning")
	_persist()
	emit_signal("state_changed")


func reject_case(case_id: String) -> void:
	if not _can_act() or state.has_active_case():
		return
	if state.rejections_left <= 0:
		_toast("La agenda ya no te deja rechazar más encargos hoy.", "error")
		return
	if not state.reject_case(case_id):
		return
	Sfx.play("click")
	_persist()
	emit_signal("state_changed")
	_toast("Encargo rechazado. Quedan %d rechazos hoy." % state.rejections_left, "info")


func get_campaign_info() -> Dictionary:
	var meta_week := clampi(int(meta.get("campaign_week", 1)), 1, GameData.CAMPAIGN_WEEKS)
	var info := {
		"week": meta_week,
		"fame": 0,
		"next_unlock": {},
		"unlock_progress": {},
		"contract": {},
		"campaign_complete": false,
		"last_grade": "C",
		"last_fame": 0,
		"best_grade": "C",
	}
	if state != null and not state.run_over:
		info["week"] = state.week
		info["contract"] = Campaign.contract_progress(state)
		info["last_grade"] = Campaign.grade_for(state)
	else:
		var contract := Campaign.contract_for_week(meta_week)
		if not contract.is_empty():
			contract["current"] = 0
			contract["complete"] = false
			info["contract"] = contract
		if state != null:
			info["last_grade"] = Campaign.grade_for(state)
	info["fame"] = maxi(0, int(meta.get("fame", 0)))
	info["next_unlock"] = Campaign.next_unlock(meta)
	info["unlock_progress"] = Campaign.unlock_progress(meta)
	info["campaign_complete"] = bool(meta.get("campaign_complete", false))
	info["last_grade"] = str(meta.get("last_grade", info["last_grade"]))
	info["last_fame"] = int(meta.get("last_fame", 0))
	info["best_grade"] = str(meta.get("best_grade", "C"))
	return info


func get_next_day_preview() -> Array[String]:
	if state == null or not state.upgrades.has("agenda"):
		return []
	var index := clampi(state.day, 0, GameData.CASES_PER_DAY.size() - 1)
	return state.preview_next_day_queue(int(GameData.CASES_PER_DAY[index]))


func _drain_patience(action: String) -> bool:
	if state == null or not state.has_active_case():
		return false
	if bool(state.active_case.get("repair_done", false)):
		state.drain_patience(action)
		return bool(state.active_case.get("patience_lost", false))
	state.drain_patience(action)
	if not bool(state.active_case.get("patience_lost", false)):
		return false
	var client := active_client()
	var name := "El cliente" if client == null else client.name
	state.add_reputation(-5)
	state.streak = 0
	state.expire_active_case()
	Sfx.play("error")
	_toast("%s se ha cansado y se marcha. -5 reputación." % name, "error")
	_check_failure()
	return true


func _roll_complication(case_model: CaseModel, fault: FaultModel, client: ClientModel) -> void:
	if fault == null:
		return
	var chance := RepairPlan.complication_chance(state, case_model, fault, client)
	var complication := RepairPlan.roll_complication(fault, rng, chance)
	var known := state.upgrades.has("microscope")
	if complication == null:
		state.set_complication("", "", "", "", 0, 0.0, 0.0, known)
		return
	state.set_complication(
		complication.id,
		complication.name,
		complication.text,
		complication.hint,
		complication.extra_time,
		complication.difficulty,
		complication.risk,
		known
	)


func _active_complication() -> ComplicationModel:
	if state == null or not state.has_active_case():
		return null
	var complication_id := str(state.active_case.get("complication_id", ""))
	if complication_id == "":
		return null
	var fault := active_fault()
	if fault == null:
		return null
	return fault.get_complication(complication_id)


func close_day() -> void:
	if not _can_act() or state.day_closed:
		return
	if state.has_active_case():
		state.add_reputation(-5)
		state.streak = 0
		state.expire_active_case()
	var overtime := state.overtime_minutes()
	if overtime > 0:
		state.add_reputation(-int(ceil(float(overtime) / 30.0)))
	state.add_cash(-Economy.daily_expenses())
	state.day_closed = true
	if int(state.flags.get("part_discount_day", -1)) <= state.day:
		state.flags.erase("part_discount")
		state.flags.erase("part_discount_day")
	if state.cash < 0:
		_end_run(false, "La caja está en números rojos. El taller no aguanta.")
		return
	if state.day >= GameData.MAX_DAYS:
		_resolve_final_day()
		return
	state.pending_event_id = _pick_event_id()
	state.flags["last_event_result"] = ""
	_persist()
	emit_signal("day_ended")


func get_pending_event() -> EventModel:
	if state == null or state.pending_event_id == "":
		return null
	return content.get_event(state.pending_event_id)


func resolve_event(option_index: int) -> void:
	if not _can_resolve_day():
		return
	var event := get_pending_event()
	if event == null:
		return
	if option_index < 0 or option_index >= event.options.size():
		return
	var option: Dictionary = event.options[option_index]
	var effects: Dictionary = option.get("effects", {})
	var cash_delta := int(effects.get("cash", 0))
	if cash_delta < 0 and not state.can_afford(-cash_delta):
		_toast("No te llega la caja para esa opción.", "error")
		return
	state.add_cash(cash_delta)
	state.add_reputation(int(effects.get("reputation", 0)))
	if effects.has("part_discount"):
		state.flags["part_discount"] = float(effects["part_discount"])
		state.flags["part_discount_day"] = state.day + 1
	if effects.has("time_penalty"):
		state.flags["next_day_time_penalty"] = int(effects["time_penalty"])
	if effects.has("fame"):
		state.fame_earned += maxi(0, int(effects["fame"]))
	if effects.has("rent_modifier"):
		state.rent_modifier += int(effects["rent_modifier"])
	if effects.has("next_day_extra_case"):
		state.flags["next_day_extra_case"] = int(effects["next_day_extra_case"])
	if effects.has("flag"):
		state.flags[str(effects["flag"])] = true
	if effects.has("client_flag") and effects["client_flag"] is Dictionary:
		var client_flags: Dictionary = effects["client_flag"]
		for key in client_flags:
			state.flags["client_%s" % str(key)] = client_flags[key]
	state.event_history.append(event.id)
	state.pending_event_id = ""
	var result_text := str(option.get("result", ""))
	state.flags["last_event_result"] = result_text
	Sfx.play("pop")
	_persist()
	emit_signal("state_changed")
	if state.cash < 0:
		_end_run(false, "La caja está en números rojos. El taller no aguanta.")
		return
	_check_failure()


func buy_tool(tool_id: String) -> void:
	if not _can_resolve_day():
		return
	if state.owned_tools.has(tool_id):
		return
	var tool := content.get_tool(tool_id)
	if tool == null or tool.meta:
		return
	if not state.can_afford(tool.cost):
		_toast("No te llega la caja para esa herramienta.", "error")
		return
	state.add_cash(-tool.cost)
	state.owned_tools.append(tool_id)
	Sfx.play("success")
	_toast("Herramienta instalada: %s." % tool.name, "success")
	_persist()
	emit_signal("state_changed")


func start_next_day() -> void:
	if not _can_resolve_day():
		return
	if state.day >= GameData.MAX_DAYS:
		return
	state.advance_day()
	Sfx.play("click")
	_persist()
	emit_signal("day_started")
	emit_signal("state_changed")


func get_event_result() -> String:
	if state == null:
		return ""
	return str(state.flags.get("last_event_result", ""))


func get_new_unlock() -> String:
	return str(meta.get("new_unlock", ""))


func get_meta_runs() -> int:
	return int(meta.get("runs_completed", 0))


func get_meta_best_cash() -> int:
	return int(meta.get("best_cash", 0))


func is_tool_owned(tool_id: String) -> bool:
	return state != null and state.owned_tools.has(tool_id)


func _resolve_final_day() -> void:
	var rent := state.current_rent()
	if state.cash >= rent:
		state.add_cash(-rent)
		_end_run(true, "Has pagado el alquiler. El barrio sigue teniendo un técnico.")
	else:
		_end_run(false, "No has podido pagar el alquiler de $%d. El taller cierra." % rent)


func _pick_event_id() -> String:
	var events := content.all_events()
	if events.is_empty():
		return ""
	var candidates: Array[String] = []
	for event in events:
		if event.min_week > state.week:
			continue
		if event.requires_flag != "" and not state.flags.has(event.requires_flag):
			continue
		if not state.event_history.has(event.id):
			candidates.append(event.id)
	if candidates.is_empty():
		for event in events:
			if event.min_week > state.week:
				continue
			if event.requires_flag != "" and not state.flags.has(event.requires_flag):
				continue
			candidates.append(event.id)
	if candidates.is_empty():
		return ""
	return candidates[rng.randi_range(0, candidates.size() - 1)]


func _end_run(victory: bool, reason: String) -> void:
	if state == null or state.run_over:
		return
	state.run_over = true
	state.victory = victory
	state.end_reason = reason
	state.day_closed = true
	state.pending_event_id = ""
	state.active_case = {}
	state.queue.clear()
	var result := Campaign.apply_run(meta, state)
	meta["last_result"] = "victory" if victory else "defeat"
	meta["last_grade"] = str(result.get("grade", "C"))
	meta["last_fame"] = int(result.get("fame_gained", 0))
	save_service.save_meta(meta)
	save_service.delete_run()
	emit_signal("run_ended")


func _check_failure() -> void:
	if state == null or state.run_over:
		return
	if state.reputation <= 0:
		_end_run(false, "La reputación llegó a cero. El barrio dejó de confiar en ti.")


func _can_act() -> bool:
	return state != null and not state.run_over and not state.day_closed


func _can_resolve_day() -> bool:
	return state != null and not state.run_over and state.day_closed


func _persist() -> void:
	if state == null or state.run_over:
		return
	state.rng_state = rng.state
	save_service.save_run(state)


func _toast(message: String, kind: String) -> void:
	emit_signal("toast_requested", message, kind)


func _ensure_meta_defaults() -> void:
	if not meta.has("unlocked_tools") or not (meta["unlocked_tools"] is Array):
		meta["unlocked_tools"] = []
	if not meta.has("unlocked_upgrades") or not (meta["unlocked_upgrades"] is Array):
		meta["unlocked_upgrades"] = []
	if not meta.has("runs_completed"):
		meta["runs_completed"] = 0
	if not meta.has("runs_attempted"):
		meta["runs_attempted"] = 0
	if not meta.has("best_cash"):
		meta["best_cash"] = 0
	if not meta.has("last_result"):
		meta["last_result"] = ""
	if not meta.has("new_unlock"):
		meta["new_unlock"] = ""
	if not meta.has("fame"):
		meta["fame"] = 0
	if not meta.has("campaign_week"):
		meta["campaign_week"] = 1
	if not meta.has("campaign_complete"):
		meta["campaign_complete"] = false
	if not meta.has("contracts_done") or not (meta["contracts_done"] is Array):
		meta["contracts_done"] = []
	if not meta.has("best_grade"):
		meta["best_grade"] = "C"
	if not meta.has("last_grade"):
		meta["last_grade"] = "C"
	if not meta.has("last_fame"):
		meta["last_fame"] = 0
	if not meta.has("client_flags") or not (meta["client_flags"] is Dictionary):
		meta["client_flags"] = {}
	if not meta.has("building_flags") or not (meta["building_flags"] is Dictionary):
		meta["building_flags"] = {}
	meta["campaign_week"] = clampi(int(meta["campaign_week"]), 1, GameData.CAMPAIGN_WEEKS)
	meta["fame"] = maxi(0, int(meta["fame"]))
