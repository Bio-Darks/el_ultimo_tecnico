extends Node

signal state_changed
signal game_started
signal day_started
signal day_ended
signal run_ended
signal menu_requested
signal toast_requested(message: String, kind: String)
signal minigame_requested(minigame_id: String, difficulty: float, tool_bonus: float)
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
	var unlocked: Array[String] = []
	for tool_id in meta.get("unlocked_tools", []):
		unlocked.append(str(tool_id))
	state = RunState.new()
	state.start(seed, unlocked, content.all_case_ids())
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
	state.start_case(case_id)
	Sfx.play("click")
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
	if Diagnosis.is_correct(case_model, fault_id):
		state.set_diagnosis(fault_id, true)
		Sfx.play("success")
		_toast("Diagnóstico confirmado: %s." % content.get_fault(fault_id).name, "success")
	else:
		state.set_diagnosis(fault_id, false)
		state.add_reputation(-3)
		state.advance_time(20)
		state.add_test(
			"wrong_guess", "El cliente sigue con el mismo síntoma. Descarta esa hipótesis."
		)
		Sfx.play("error")
		_toast("No es esa avería. -20 min y -3 reputación.", "error")
	_persist()
	emit_signal("state_changed")
	_check_failure()


func select_part(quality: String) -> void:
	if not _can_act() or not state.has_active_case():
		return
	if not bool(state.active_case.get("diagnosis_correct", false)):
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
	_persist()
	emit_signal("state_changed")
	_toast("Pieza comprada: %s (-$%d)." % [part.name, cost], "info")


func start_repair() -> void:
	if not _can_act() or not state.has_active_case():
		return
	if not bool(state.active_case.get("diagnosis_correct", false)):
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
	var difficulty := Repair.difficulty_for(case_model, fault)
	var bonus := Repair.tool_bonus(fault, state)
	emit_signal("minigame_requested", fault.minigame, difficulty, bonus)


func finish_repair(score: float) -> void:
	if not _can_act() or not state.has_active_case():
		return
	var fault := active_fault()
	if fault == null:
		return
	var quality := str(state.active_case.get("part_quality", ""))
	var part := content.get_part(fault.part_id, quality)
	var result := Repair.outcome(score, part, rng)
	var perfect := Rewards.is_perfect(result)
	state.advance_time(int(result.get("time", 0)))
	state.add_reputation(int(result.get("reputation", 0)))
	state.set_repair_result(score, result)
	var success := bool(result.get("success", false))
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
	if state.cash >= GameData.RENT:
		state.add_cash(-GameData.RENT)
		_end_run(true, "Has pagado el alquiler. El barrio sigue teniendo un técnico.")
	else:
		_end_run(false, "No has podido pagar el alquiler. El taller cierra.")


func _pick_event_id() -> String:
	var events := content.all_events()
	if events.is_empty():
		return ""
	var candidates: Array[String] = []
	for event in events:
		if not state.event_history.has(event.id):
			candidates.append(event.id)
	if candidates.is_empty():
		for event in events:
			candidates.append(event.id)
	return candidates[rng.randi_range(0, candidates.size() - 1)]


func _end_run(victory: bool, reason: String) -> void:
	if state == null or state.run_over:
		return
	state.run_over = true
	state.victory = victory
	state.end_reason = reason
	state.day_closed = true
	state.pending_event_id = ""
	if victory:
		meta["runs_completed"] = int(meta.get("runs_completed", 0)) + 1
		var unlocked: Array = meta.get("unlocked_tools", [])
		if not unlocked.has("ultrasonic"):
			unlocked.append("ultrasonic")
			meta["new_unlock"] = "ultrasonic"
		else:
			meta["new_unlock"] = ""
		meta["unlocked_tools"] = unlocked
	else:
		meta["runs_attempted"] = int(meta.get("runs_attempted", 0)) + 1
		meta["new_unlock"] = ""
	meta["best_cash"] = maxi(int(meta.get("best_cash", 0)), state.cash)
	meta["last_result"] = "victory" if victory else "defeat"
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
