extends SceneTree

## Herramienta de desarrollo: recorre los cuatro casos nuevos (altavoz,
## cámara, botón y soldadura) por la lógica de sesión, sin UI.
## Uso: godot --headless --path . -s scripts/smoke_new_faults.gd

const CASES := ["c_nina_speaker", "c_sol_camera", "c_ivo_button", "c_rafa_solder"]


func _initialize() -> void:
	var session := root.get_node_or_null("GameSession")
	if session == null:
		push_error("GameSession no está cargado.")
		quit(1)
		return
	await _wait_frames(2)
	var results := {}
	for case_id in CASES:
		session.new_run()
		session.state.queue.clear()
		session.state.queue.append(case_id)
		session.select_case(case_id)
		var case_model = session.active_case_model()
		var fault = session.active_fault()
		session.run_test("visual")
		session.run_test("multimeter")
		session.make_diagnosis(case_model.fault_id)
		var route = session.content.get_routes(fault.id)[0]
		session.select_route(route.id)
		var part = session.content.get_part_options(fault.part_id)[0]
		session.select_part(part.quality)
		session.rng.seed = 4242
		session.start_repair()
		session.finish_repair(95.0)
		results[case_id] = {
			"fault": fault.id,
			"route": route.id,
			"minigame": route.minigame,
			"done": bool(session.state.active_case.get("repair_done", false)),
			"score": float(session.state.active_case.get("repair_score", 0.0)),
		}
		if bool(session.state.active_case.get("repair_done", false)):
			session.deliver_case()
	print("NEW_FAULTS_OK=%s" % JSON.stringify(results))
	session.save_service.delete_run()
	await _wait_frames(2)
	quit()


func _wait_frames(count: int) -> void:
	for _i in count:
		await process_frame
