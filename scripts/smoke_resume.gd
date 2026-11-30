extends SceneTree

## Herramienta de desarrollo: valida guardar y reanudar en el cierre de día.
## Uso: godot --headless --path . -s scripts/smoke_resume.gd


func _initialize() -> void:
	var session := root.get_node_or_null("GameSession")
	if session == null:
		push_error("GameSession no está cargado.")
		quit(1)
		return
	await process_frame
	await process_frame
	session.new_run()
	if not session.state.queue.is_empty():
		session.select_case(session.state.queue[0])
	session.close_day()
	var saved_day: int = session.state.day
	var saved_closed: bool = session.state.day_closed
	var saved_pending: String = session.state.pending_event_id
	session.state = null
	var resumed: bool = session.continue_run()
	print(
		(
			"RESUME=%s DAY=%d CLOSED=%s PENDING=%s"
			% [resumed, session.state.day, session.state.day_closed, session.state.pending_event_id]
		)
	)
	if (
		not resumed
		or session.state.day != saved_day
		or not saved_closed
		or not session.state.day_closed
	):
		push_error("La reanudación no conservó el cierre de día.")
		session.save_service.delete_run()
		quit(1)
		return
	if session.state.day_closed:
		var event = session.get_pending_event()
		if event != null:
			session.resolve_event(0)
		session.start_next_day()
	print(
		(
			"NEXT_DAY=%d CLOSED=%s QUEUE=%d"
			% [session.state.day, session.state.day_closed, session.state.queue.size()]
		)
	)
	if session.state.day != saved_day + 1 or session.state.day_closed:
		push_error("No se pudo pasar al día siguiente tras reanudar.")
		session.save_service.delete_run()
		quit(1)
		return
	if saved_pending == "":
		push_error("El cierre de día no guardó un evento pendiente.")
	session.save_service.delete_run()
	quit()
