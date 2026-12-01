extends SceneTree

## Herramienta de desarrollo: juega una run completa sin UI para validar el flujo.
## Uso: godot --headless --path . -s scripts/smoke_run.gd


func _initialize() -> void:
	var session := root.get_node_or_null("GameSession")
	if session == null:
		push_error("GameSession no está cargado.")
		quit(1)
		return
	await process_frame
	await process_frame
	session.new_run()
	session.rng.seed = 12345
	var guard := 0
	while not session.state.run_over and guard < 20:
		guard += 1
		var played := 0
		while (
			played < 2
			and not session.state.queue.is_empty()
			and not session.state.run_over
			and not session.state.day_closed
		):
			var case_id = session.state.queue[0]
			session.select_case(case_id)
			if not session.state.has_active_case():
				break
			session.run_test("visual")
			session.run_test("multimeter")
			var case_model = session.active_case_model()
			if case_model == null:
				break
			session.make_diagnosis(case_model.fault_id)
			var fault = session.content.get_fault(case_model.fault_id)
			var routes = session.content.get_routes(fault.id)
			var best_route = null
			for route in routes:
				if session.state.cash < route.cost:
					continue
				if best_route == null or route.risk < best_route.risk:
					best_route = route
			if best_route != null:
				session.select_route(best_route.id)
			var chosen = null
			for part in session.content.get_part_options(fault.part_id):
				if session.state.cash >= Economy.part_cost(part, session.state):
					chosen = part
					break
			if chosen == null:
				session.close_day()
				break
			session.select_part(chosen.quality)
			session.rng.seed = 4242
			session.finish_repair(95.0)
			if bool(session.state.active_case.get("repair_done", false)):
				session.deliver_case()
				played += 1
			else:
				session.abandon_case()
				break
		if session.state.run_over:
			break
		session.close_day()
		if session.state.run_over:
			break
		if session.state.day < GameData.MAX_DAYS:
			var event = session.get_pending_event()
			if event != null:
				var option_index := 0
				var effects: Dictionary = event.options[option_index].get("effects", {})
				var cost := -int(effects.get("cash", 0))
				if cost > session.state.cash:
					option_index = 1
				session.resolve_event(option_index)
			session.start_next_day()
	print(
		(
			"RUN_OVER=%s VICTORY=%s DAY=%d CASH=%d REP=%d COMPLETED=%d TIPS=%d PERFECT=%d STREAK=%d"
			% [
				session.state.run_over,
				session.state.victory,
				session.state.day,
				session.state.cash,
				session.state.reputation,
				session.state.completed_cases.size(),
				session.state.tips_earned,
				session.state.perfect_repairs,
				session.state.streak,
			]
		)
	)
	quit()
