class_name BenchWorld
extends Node3D

## Taller 3D procedural: banco de trabajo, teléfono protagonista, CRT,
## herramientas y ambiente de terror analógico. Además hospeda los
## minijuegos 3D y gestiona las transiciones de cámara.

signal minigame_finished(score: float, detail: String)

const CLIENT_LAYER_BIT := 2
const WORK_ANCHOR := Vector3(0.0, 0.827, -0.70)
const RAIN_SHADER := preload("res://scenes/3d/shaders/rain_window.gdshader")
const HEAT_PRY_SCRIPT := preload("res://scenes/3d/minigames/heat_pry_3d.gd")
const SCREWS_SCRIPT := preload("res://scenes/3d/minigames/screws_connector_3d.gd")
const CLEANING_SCRIPT := preload("res://scenes/3d/minigames/cleaning_3d.gd")
const SOLDER_SCRIPT := preload("res://scenes/3d/minigames/solder_joint_3d.gd")
const BENCH_CAMERA_POS := Vector3(0.0, 1.10, -0.18)
const BENCH_CAMERA_TARGET := Vector3(0.0, 0.86, -0.70)
const PHONE_CAMERA_POS := Vector3(0.0, 1.32, -0.22)
const PHONE_CAMERA_TARGET := Vector3(0.0, 0.86, -0.70)
const CRT_CAMERA_POS := Vector3(-0.218, 0.951, -0.834)
const CRT_CAMERA_TARGET := Vector3(-0.298, 0.951, -0.972)
const MINIGAME_CAMERA_POS := Vector3(0.0, 1.34, -0.42)
const MINIGAME_CAMERA_TARGET := Vector3(0.0, 0.87, -0.64)

var phone_screen: Node3D
var phone_back: Node3D
var back_cover: MeshInstance3D
var screws: Array[MeshInstance3D] = []
var battery: MeshInstance3D
var board: MeshInstance3D
var charging_port: MeshInstance3D
var target_screen: Node3D
var target_battery: Node3D
var target_port: Node3D
var target_board: Node3D
var target_speaker: Node3D
var target_camera: Node3D
var target_button: Node3D

var camera: Camera3D
var crt_display: CrtDisplay
var client_shadow: ClientActor

var _client_light: OmniLight3D
var _client_key_light: SpotLight3D
var _client_fill: OmniLight3D
var _upgrade_props: Dictionary = {}
var _client_departing := false
var _waiting_client_id := ""
var _horror_token := 0
var _horror_sprite: Sprite3D
var _horror_label: Label3D
var _horror_tween: Tween
var _blackout := false

var _phone_root: Node3D
var _cover_root: Node3D
var _screen_root: Node3D
var _corrosion_root: Node3D
var _target_arrows: Array[Dictionary] = []
var _fluorescent: OmniLight3D
var _tube_material: ShaderMaterial
var _success_light: OmniLight3D
var _success_particles: CPUParticles3D
var _work_light: SpotLight3D
var _rng := RandomNumberGenerator.new()
var _flicker_timer := 0.0
var _flicker_burst := 0
var _breath_time := 0.0
var _focus_mode := "bench"
var _focus_tween: Tween
var _camera_settled := false
var _camera_goal_position := BENCH_CAMERA_POS
var _camera_goal_target := BENCH_CAMERA_TARGET
var _camera_goal_fov := 54.0
var _camera_from_position := BENCH_CAMERA_POS
var _camera_from_target := BENCH_CAMERA_TARGET
var _camera_from_fov := 54.0
var _minigame: Node3D
var _minigame_active := false
var _auto_stop_timer: Timer


func _ready() -> void:
	_rng.seed = 20261130
	RoomBuilder.build_environment(self)
	RoomBuilder.build(self)
	ToolBenchBuilder.build(self)
	_build_phone()
	_build_crt()
	_build_client_presence()
	_build_lights()
	_exclude_room_lights_from_client()
	_build_effects()
	_build_horror_overlay()
	_build_camera()
	_build_auto_stop_timer()
	set_case(null, null)
	set_waiting_client(null)


func _process(delta: float) -> void:
	_update_flicker(delta)
	_update_target_arrows()
	_update_camera_breath(delta)
	_update_success_light(delta)


# ---------------------------------------------------------------------------
# API pública para la integración
# ---------------------------------------------------------------------------


func set_case(_case_model: CaseModel, fault: FaultModel) -> void:
	var is_screen := fault == null or fault.part_id == "screen"
	var cover_off := (
		fault != null
		and fault.id in ["battery", "oxidation", "camera", "speaker", "button", "solder"]
	)
	phone_screen.visible = is_screen
	phone_back.visible = not is_screen
	_cover_root.visible = not cover_off
	back_cover.visible = not cover_off
	_set_screws_visible(not cover_off)
	battery.visible = cover_off
	board.visible = cover_off
	_corrosion_root.visible = fault != null and fault.id == "oxidation"
	charging_port.visible = not is_screen

	_set_target_visible(target_screen, fault != null and fault.id == "screen")
	_set_target_visible(target_battery, fault != null and fault.id == "battery")
	_set_target_visible(target_port, fault != null and fault.id == "port")
	_set_target_visible(target_board, fault != null and fault.id in ["oxidation", "solder"])
	_set_target_visible(target_speaker, fault != null and fault.id == "speaker")
	_set_target_visible(target_camera, fault != null and fault.id == "camera")
	_set_target_visible(target_button, fault != null and fault.id == "button")

	if is_screen:
		_screen_root.visible = true


func set_waiting_client(client: ClientModel) -> void:
	if client_shadow == null:
		return
	var waiting := client != null
	if _client_light != null:
		_client_light.light_energy = 0.20 if waiting else 0.0
	if _client_key_light != null:
		_client_key_light.light_energy = 0.55 if waiting else 0.0
	if _client_fill != null:
		_client_fill.light_energy = 0.40 if waiting else 0.0
	if not waiting:
		_waiting_client_id = ""
		if not _client_departing:
			client_shadow.hide()
		return
	if client.id == _waiting_client_id and client_shadow.visible:
		return
	_waiting_client_id = client.id
	client_shadow.setup(client)
	client_shadow.place_at_waiting()


func play_client_horror(seconds: float = 0.9) -> void:
	if client_shadow == null or not client_shadow.visible:
		return
	client_shadow.play_horror(seconds)
	if crt_display != null:
		crt_display.pulse_glitch(0.55)


func play_client_arrival(client: ClientModel) -> void:
	if client_shadow == null or client == null:
		return
	_client_departing = false
	_waiting_client_id = client.id
	client_shadow.setup(client)
	client_shadow.walk_in()
	_phone_root.visible = false
	if not client_shadow.device_placed.is_connected(_reveal_phone):
		client_shadow.device_placed.connect(_reveal_phone)
	if _client_light != null:
		_client_light.light_energy = 0.25
	if _client_key_light != null:
		_client_key_light.light_energy = 0.70
	if _client_fill != null:
		_client_fill.light_energy = 0.50
	if crt_display != null:
		crt_display.pulse_glitch(0.55)
	var sfx := get_node_or_null("/root/Sfx")
	if sfx != null:
		sfx.play("knock")
	PropKit.floating_text(self, "TOC TOC", Color(1.0, 0.55, 0.3), Vector3(0.9, 1.45, -1.7), 18)


func play_client_departure() -> void:
	if client_shadow == null or not client_shadow.visible:
		return
	_client_departing = true
	client_shadow.walk_out()
	if _client_light != null:
		_client_light.light_energy = 0.0
	if _client_key_light != null:
		_client_key_light.light_energy = 0.0
	if _client_fill != null:
		_client_fill.light_energy = 0.0
	get_tree().create_timer(1.7).timeout.connect(_finish_client_departure)


func _finish_client_departure() -> void:
	if not _client_departing:
		return
	_client_departing = false
	if client_shadow != null:
		client_shadow.hide()
	_waiting_client_id = ""


func play_client_bark(text: String) -> void:
	if text == "":
		return
	var origin := Vector3(0.35, 1.9, -1.35)
	if client_shadow != null and client_shadow.visible:
		origin = client_shadow.global_position + Vector3(0, 1.9, 0)
		client_shadow.play_bark(text)
	PropKit.floating_text(self, text, Color(1.0, 0.78, 0.5), origin, 14)
	if crt_display != null:
		crt_display.pulse_glitch(0.3)


func _reveal_phone() -> void:
	_phone_root.visible = true


func set_client_tension(value: float) -> void:
	if client_shadow != null:
		client_shadow.set_tension(value)


func set_upgrades(upgrades: Array[String]) -> void:
	for id in _upgrade_props:
		var node: Node3D = _upgrade_props[id]
		if node != null:
			node.visible = upgrades.has(str(id))


func focus_bench(animated: bool = true) -> void:
	_focus("bench", animated)


func focus_phone(animated: bool = true) -> void:
	_focus("phone", animated)


func focus_crt(animated: bool = true) -> void:
	_focus("crt", animated)


func focus_client_beat(animated: bool = true) -> void:
	_focus("client_beat", animated)


func focus_client_face(animated: bool = true) -> void:
	_focus("client_face", animated)


func start_minigame(
	minigame_id: String, difficulty: float, tool_bonus: float, modifiers: Dictionary = {}
) -> Node3D:
	if _minigame != null:
		stop_minigame()
	_minigame_active = true
	_phone_root.visible = false
	crt_display.pulse_glitch(0.35)
	_focus("minigame", true)

	var script: Script = HEAT_PRY_SCRIPT
	if minigame_id == "screws_connector":
		script = SCREWS_SCRIPT
	elif minigame_id == "cleaning":
		script = CLEANING_SCRIPT
	elif minigame_id == "solder_joint":
		script = SOLDER_SCRIPT
	var game := script.new() as Node3D
	game.name = "RepairMinigame3D"
	game.position = WORK_ANCHOR + Vector3(0.0, 0.004, 0.0)
	if game.has_method("setup"):
		game.setup(difficulty, tool_bonus, modifiers)
	add_child(game)
	if game.has_signal("finished"):
		game.connect("finished", _on_minigame_finished)
	_minigame = game
	if game.has_method("start"):
		game.start()
	_schedule_horror_event(modifiers)
	return game


func stop_minigame() -> void:
	_horror_token += 1
	_clear_horror()
	_auto_stop_timer.stop()
	if _minigame != null and is_instance_valid(_minigame):
		if (
			_minigame.has_signal("finished")
			and _minigame.is_connected("finished", _on_minigame_finished)
		):
			_minigame.disconnect("finished", _on_minigame_finished)
		remove_child(_minigame)
		_minigame.queue_free()
	_minigame = null
	if _minigame_active:
		_minigame_active = false
		_phone_root.visible = true
		focus_bench(true)


func play_repair_success(perfect: bool) -> void:
	if _success_particles != null:
		_success_particles.position = WORK_ANCHOR + Vector3(0.0, 0.05, 0.0)
		_success_particles.color = (
			Color(1.0, 0.85, 0.35, 1.0) if perfect else Color(0.45, 1.0, 0.6, 1.0)
		)
		_success_particles.emitting = false
		_success_particles.emitting = true
	if _success_light != null:
		_success_light.light_color = (Color(1.0, 0.72, 0.28) if perfect else Color(0.35, 1.0, 0.45))
		_success_light.light_energy = 4.5
	if crt_display != null:
		crt_display.pulse_glitch(0.85)
	var text := "PERFECTO" if perfect else "REPARADO"
	PropKit.floating_text(
		self,
		text,
		Color(1.0, 0.84, 0.38) if perfect else Color(0.45, 1.0, 0.55),
		WORK_ANCHOR + Vector3(0.0, 0.16, 0.0),
		22
	)


func play_repair_failure() -> void:
	if _success_particles != null:
		_success_particles.position = WORK_ANCHOR + Vector3(0.0, 0.05, 0.0)
		_success_particles.color = Color(1.0, 0.16, 0.08, 1.0)
		_success_particles.emitting = false
		_success_particles.emitting = true
	if _success_light != null:
		_success_light.light_color = Color(1.0, 0.12, 0.04)
		_success_light.light_energy = 3.2
	if crt_display != null:
		crt_display.pulse_glitch(0.7)
	PropKit.floating_text(
		self, "FALLO", Color(1.0, 0.18, 0.1), WORK_ANCHOR + Vector3(0, 0.14, 0), 20
	)


func play_delivery_feedback(kind: String, amount: int) -> void:
	var color := Color(0.55, 1.0, 0.6)
	var text := "REPARADO"
	if kind == "cash" or kind == "money":
		color = Color(1.0, 0.82, 0.32)
		text = "+$%d" % amount
	elif kind == "reputation":
		color = Color(0.55, 1.0, 0.6) if amount >= 0 else Color(1.0, 0.3, 0.22)
		text = "REP %+d" % amount
	elif kind == "failure":
		color = Color(1.0, 0.25, 0.18)
		text = "FALLO"
	elif kind == "time":
		color = Color(0.65, 0.85, 1.0)
		text = "%d MIN" % amount
	PropKit.floating_text(self, text, color, WORK_ANCHOR + Vector3(0.0, 0.14, 0.0), 20)


# ---------------------------------------------------------------------------
# Construcción del taller
# ---------------------------------------------------------------------------


func _build_phone() -> void:
	_phone_root = Node3D.new()
	_phone_root.name = "Phone"
	_phone_root.position = WORK_ANCHOR
	_phone_root.scale = Vector3.ONE * 1.18
	add_child(_phone_root)
	phone_screen = Node3D.new()
	phone_screen.name = "ScreenFace"
	_phone_root.add_child(phone_screen)
	phone_back = Node3D.new()
	phone_back.name = "BackFace"
	_phone_root.add_child(phone_back)
	_build_phone_screen_face()
	_build_phone_back_face()


func _build_phone_screen_face() -> void:
	var body := ProcTextures.make_color_material(Color(0.045, 0.052, 0.048))
	var bezel := ProcTextures.make_color_material(Color(0.015, 0.018, 0.015))
	var glass := ProcTextures.make_color_material(
		Color(0.012, 0.017, 0.021), Color(0.012, 0.025, 0.035), 0.6, true
	)
	PropKit.box(phone_screen, Vector3(0.2, 0.024, 0.36), Vector3(0, 0.012, 0), body)
	PropKit.box(phone_screen, Vector3(0.193, 0.004, 0.352), Vector3(0, 0.025, 0), bezel)
	_screen_root = Node3D.new()
	_screen_root.name = "ScreenGlass"
	_screen_root.position.y = 0.028
	phone_screen.add_child(_screen_root)
	PropKit.box(_screen_root, Vector3(0.186, 0.003, 0.34), Vector3(0, 0.0, 0), glass)
	var rim := ProcTextures.make_color_material(Color(0.065, 0.072, 0.068))
	PropKit.box(phone_screen, Vector3(0.194, 0.004, 0.008), Vector3(0, 0.03, -0.172), rim)
	PropKit.box(phone_screen, Vector3(0.194, 0.004, 0.008), Vector3(0, 0.03, 0.172), rim)
	PropKit.box(phone_screen, Vector3(0.008, 0.004, 0.344), Vector3(-0.097, 0.03, 0), rim)
	PropKit.box(phone_screen, Vector3(0.008, 0.004, 0.344), Vector3(0.097, 0.03, 0), rim)
	PropKit.torus(
		_screen_root,
		0.0075,
		0.0105,
		Vector3(0, 0.0025, -0.15),
		ProcTextures.make_color_material(Color(0.12, 0.13, 0.12)),
		Vector3.ZERO
	)
	for index in 6:
		PropKit.box(
			_screen_root,
			Vector3(0.17, 0.0004, 0.0012),
			Vector3(0, 0.0021, -0.12 + index * 0.048),
			ProcTextures.make_color_material(Color(0.02, 0.06, 0.07), Color(0.05, 0.18, 0.2), 0.12)
		)
	PropKit.box(
		_screen_root,
		Vector3(0.06, 0.0015, 0.002),
		Vector3(0, 0.0025, 0.138),
		ProcTextures.make_color_material(Color(0.10, 0.24, 0.28), Color(0.15, 0.5, 0.58), 0.5, true)
	)
	var flex := ProcTextures.make_color_material(
		Color(0.34, 0.18, 0.06), Color(0.2, 0.08, 0.02), 0.1
	)
	(
		PropKit
		. cable(
			phone_screen,
			PackedVector3Array(
				[
					Vector3(0.035, 0.002, 0.181),
					Vector3(0.06, 0.002, 0.215),
					Vector3(0.02, 0.002, 0.25),
					Vector3(-0.04, 0.002, 0.272),
				]
			),
			0.0018,
			flex,
			4
		)
	)
	PropKit.label(
		_screen_root,
		"SIN SEÑAL",
		Vector3(0, 0.0022, 0.03),
		11,
		Color(0.22, 0.62, 0.68),
		Vector3(-90, 0, 0),
		0.0011,
		2
	)
	var glitch_mat := ProcTextures.make_color_material(
		Color(0.06, 0.18, 0.20), Color(0.12, 0.5, 0.58), 0.3, true
	)
	PropKit.box(_screen_root, Vector3(0.08, 0.0008, 0.0014), Vector3(0, 0.002, -0.03), glitch_mat)
	PropKit.box(
		_screen_root, Vector3(0.035, 0.0008, 0.0014), Vector3(0.02, 0.002, 0.05), glitch_mat
	)
	PropKit.label(
		_screen_root,
		"BATERIA 0%",
		Vector3(0, 0.0022, 0.118),
		9,
		Color(0.18, 0.45, 0.5),
		Vector3(-90, 0, 0),
		0.0011
	)
	PropKit.sheen_quad(
		_screen_root, Vector2(0.178, 0.325), Vector3(0.0, 0.0018, 0.0), Vector3(90, 0, 0), 1.6
	)
	var screen_glow := OmniLight3D.new()
	screen_glow.name = "ScreenGlow"
	screen_glow.position = Vector3(0, 0.045, 0.02)
	screen_glow.light_color = Color(0.22, 0.52, 0.6)
	screen_glow.light_energy = 0.22
	screen_glow.omni_range = 0.24
	screen_glow.shadow_enabled = false
	phone_screen.add_child(screen_glow)
	PropKit.cylinder(
		_screen_root,
		0.008,
		0.003,
		Vector3(0, 0.002, -0.15),
		ProcTextures.make_color_material(Color(0.005, 0.005, 0.006)),
		Vector3.ZERO,
		8
	)
	PropKit.box(
		_screen_root,
		Vector3(0.045, 0.002, 0.005),
		Vector3(0, 0.002, -0.164),
		ProcTextures.make_color_material(Color(0.01, 0.01, 0.01))
	)
	var crack_mat := ProcTextures.make_color_material(
		Color(0.35, 0.42, 0.46), Color.BLACK, 0.0, true
	)
	var crack_origin := Vector3(-0.028, 0.0025, -0.1)
	for index in 5:
		var angle := -1.9 + index * 0.6
		var length := 0.035 + index * 0.008
		var crack := PropKit.box(
			_screen_root,
			Vector3(0.0011, 0.001, length),
			crack_origin + Vector3(-sin(angle) * length * 0.5, 0.0, cos(angle) * length * 0.5),
			crack_mat,
			Vector3(0, -rad_to_deg(angle), 0)
		)
		crack.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for index in 2:
		PropKit.box(
			_screen_root,
			Vector3(0.022 + index * 0.016, 0.001, 0.0012),
			crack_origin + Vector3(0.025 + index * 0.016, 0, 0.012 + index * 0.012),
			crack_mat,
			Vector3(0, 12 + index * 21, 0)
		)
	var button_mat := ProcTextures.make_color_material(Color(0.48, 0.50, 0.46))
	for side in [-1.0, 1.0]:
		PropKit.box(
			phone_screen,
			Vector3(0.006, 0.012, 0.05),
			Vector3(side * 0.102, 0.013, -0.05),
			button_mat
		)
		PropKit.box(
			phone_screen,
			Vector3(0.006, 0.008, 0.025),
			Vector3(side * 0.102, 0.013, 0.03),
			button_mat
		)
	target_screen = TargetMarkers.make_target_frame(
		Vector2(0.186, 0.34), Vector3(0.0, 0.03, 0.0), phone_screen
	)
	_track_target_arrow(target_screen)
	_screen_root.visible = true


func _build_phone_back_face() -> void:
	var body := ProcTextures.make_color_material(Color(0.075, 0.08, 0.075))
	var cover_mat := ProcTextures.make_color_material(Color(0.13, 0.14, 0.13))
	var metal := ProcTextures.make_color_material(Color(0.32, 0.32, 0.28))
	var dark := ProcTextures.make_color_material(Color(0.055, 0.06, 0.055))
	PropKit.box(phone_back, Vector3(0.2, 0.024, 0.36), Vector3(0, 0.012, 0), body)
	_cover_root = Node3D.new()
	_cover_root.name = "BackCoverAssembly"
	phone_back.add_child(_cover_root)
	back_cover = PropKit.box(
		_cover_root, Vector3(0.192, 0.004, 0.35), Vector3(0, 0.026, 0), cover_mat
	)
	var seam := ProcTextures.make_color_material(Color(0.10, 0.11, 0.10))
	PropKit.box(_cover_root, Vector3(0.194, 0.001, 0.002), Vector3(0, 0.0285, -0.174), seam)
	PropKit.box(_cover_root, Vector3(0.194, 0.001, 0.002), Vector3(0, 0.0285, 0.174), seam)
	PropKit.box(_cover_root, Vector3(0.002, 0.001, 0.35), Vector3(-0.095, 0.0285, 0), seam)
	PropKit.box(_cover_root, Vector3(0.002, 0.001, 0.35), Vector3(0.095, 0.0285, 0), seam)
	PropKit.box(
		_cover_root,
		Vector3(0.055, 0.008, 0.075),
		Vector3(-0.052, 0.031, -0.12),
		ProcTextures.make_material("metal", 139, Color(0.35, 0.37, 0.34))
	)
	for index in 2:
		PropKit.cylinder(
			_cover_root,
			0.011,
			0.006,
			Vector3(-0.062 + index * 0.022, 0.036, -0.128),
			dark,
			Vector3.ZERO,
			8
		)
	PropKit.box(
		_cover_root,
		Vector3(0.014, 0.002, 0.014),
		Vector3(-0.025, 0.036, -0.105),
		ProcTextures.make_color_material(Color(0.85, 0.78, 0.55), Color(1.0, 0.85, 0.55), 1.1, true)
	)
	var screw_positions := [
		Vector3(-0.076, 0.03, -0.15),
		Vector3(0.076, 0.03, -0.15),
		Vector3(-0.076, 0.03, 0.15),
		Vector3(0.076, 0.03, 0.15),
	]
	for screw_position in screw_positions:
		var screw := PropKit.cylinder(
			_cover_root, 0.0075, 0.004, screw_position, metal, Vector3.ZERO, 8
		)
		PropKit.box(
			_cover_root, Vector3(0.009, 0.001, 0.0016), screw_position + Vector3(0, 0.0025, 0), dark
		)
		screws.append(screw)
	PropKit.label(
		_cover_root,
		"NOVA 7",
		Vector3(0.0, 0.0292, 0.06),
		13,
		Color(0.14, 0.16, 0.14),
		Vector3(-90, 0, 0),
		0.0019
	)
	PropKit.torus(
		_cover_root,
		0.012,
		0.016,
		Vector3(0.0, 0.029, -0.035),
		ProcTextures.make_color_material(Color(0.10, 0.11, 0.10)),
		Vector3.ZERO
	)
	for index in 5:
		PropKit.box(
			_cover_root,
			Vector3(0.003, 0.0015, 0.0015),
			Vector3(-0.026 + index * 0.013, 0.029, 0.163),
			dark
		)
	PropKit.box(
		_cover_root,
		Vector3(0.07, 0.0015, 0.045),
		Vector3(0.0, 0.0285, 0.09),
		ProcTextures.make_material("poster", 149, Color(0.75, 0.72, 0.6))
	)
	for index in 5:
		PropKit.box(
			_cover_root,
			Vector3(0.0015, 0.0015, 0.035),
			Vector3(-0.028 + index * 0.014, 0.0292, 0.09),
			dark
		)
	# Componentes internos.
	board = PropKit.box(
		phone_back,
		Vector3(0.16, 0.002, 0.3),
		Vector3(0, 0.0255, 0.0),
		ProcTextures.make_color_material(Color(0.035, 0.09, 0.05))
	)
	var trace_mat := ProcTextures.make_color_material(Color(0.20, 0.16, 0.06))
	for index in 5:
		PropKit.box(
			phone_back,
			Vector3(0.12, 0.001, 0.0012),
			Vector3(0.0, 0.0268, 0.03 + index * 0.022),
			trace_mat
		)
	PropKit.box(
		phone_back,
		Vector3(0.055, 0.009, 0.04),
		Vector3(0.045, 0.031, 0.075),
		ProcTextures.make_color_material(Color(0.02, 0.025, 0.02))
	)
	PropKit.box(
		phone_back,
		Vector3(0.06, 0.006, 0.04),
		Vector3(-0.04, 0.03, 0.105),
		ProcTextures.make_color_material(Color(0.12, 0.13, 0.11))
	)
	battery = PropKit.box(
		phone_back,
		Vector3(0.118, 0.007, 0.135),
		Vector3(-0.01, 0.030, -0.055),
		ProcTextures.make_material("plastic", 157, Color(0.24, 0.25, 0.22))
	)
	PropKit.label(
		battery,
		"4.2V  3000mAh",
		Vector3(0, 0.0045, 0),
		9,
		Color(0.5, 0.5, 0.4),
		Vector3(-90, 0, 0),
		0.0014
	)
	PropKit.box(
		phone_back,
		Vector3(0.06, 0.006, 0.01),
		Vector3(0.0, 0.0305, -0.13),
		ProcTextures.make_material("metal", 161, Color(0.45, 0.45, 0.4))
	)
	PropKit.box(phone_back, Vector3(0.02, 0.002, 0.02), Vector3(-0.06, 0.027, 0.06), dark)
	PropKit.box(
		phone_back,
		Vector3(0.035, 0.003, 0.03),
		Vector3(0.05, 0.027, -0.09),
		ProcTextures.make_material("metal", 163, Color(0.7, 0.7, 0.64))
	)
	charging_port = PropKit.box(
		phone_back, Vector3(0.052, 0.004, 0.017), Vector3(0.0, 0.028, 0.179), dark
	)
	PropKit.box(
		phone_back,
		Vector3(0.036, 0.0015, 0.006),
		Vector3(0.0, 0.0305, 0.179),
		ProcTextures.make_material("metal", 167, Color(0.72, 0.66, 0.42))
	)
	for index in 4:
		PropKit.box(
			phone_back,
			Vector3(0.003, 0.0015, 0.012),
			Vector3(-0.015 + index * 0.01, 0.0305, 0.179),
			ProcTextures.make_color_material(Color(0.10, 0.08, 0.04))
		)
	for index in 7:
		PropKit.box(
			phone_back,
			Vector3(0.004, 0.002, 0.002),
			Vector3(-0.045 + index * 0.015, 0.0265, 0.16),
			dark
		)
	_corrosion_root = Node3D.new()
	_corrosion_root.name = "Corrosion"
	phone_back.add_child(_corrosion_root)
	var corrosion_mat := ProcTextures.make_color_material(Color(0.11, 0.15, 0.045))
	for index in 9:
		var patch := PropKit.cylinder(
			_corrosion_root,
			0.008 + (index % 3) * 0.004,
			0.001,
			Vector3(-0.055 + (index % 5) * 0.026, 0.0278, 0.055 + int(index / 5.0) * 0.035),
			corrosion_mat,
			Vector3.ZERO,
			7
		)
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_corrosion_root.visible = false

	var grille := ProcTextures.make_color_material(Color(0.02, 0.022, 0.02))
	for index in 5:
		PropKit.box(
			phone_back,
			Vector3(0.008, 0.002, 0.038),
			Vector3(0.02 + index * 0.012, 0.0305, 0.12),
			grille
		)
	PropKit.box(
		phone_back,
		Vector3(0.085, 0.003, 0.055),
		Vector3(0.04, 0.0285, 0.12),
		ProcTextures.make_color_material(Color(0.10, 0.11, 0.10))
	)
	var camera_lens := ProcTextures.make_color_material(
		Color(0.04, 0.09, 0.12), Color(0.12, 0.35, 0.45), 0.7, true
	)
	PropKit.torus(
		phone_back,
		0.016,
		0.022,
		Vector3(-0.052, 0.032, -0.122),
		ProcTextures.make_material("metal", 451, Color(0.55, 0.56, 0.50)),
		Vector3(90, 0, 0)
	)
	PropKit.cylinder(
		phone_back, 0.015, 0.003, Vector3(-0.052, 0.033, -0.122), camera_lens, Vector3.ZERO, 10
	)
	PropKit.box(
		phone_back,
		Vector3(0.018, 0.004, 0.07),
		Vector3(0.098, 0.031, -0.05),
		ProcTextures.make_color_material(Color(0.10, 0.12, 0.10))
	)
	target_battery = TargetMarkers.make_target(
		phone_back, Vector2(0.13, 0.15), Vector3(0.0, 0.04, -0.055)
	)
	target_port = TargetMarkers.make_target(
		phone_back, Vector2(0.075, 0.035), Vector3(0.0, 0.04, 0.179)
	)
	target_board = TargetMarkers.make_target(
		phone_back, Vector2(0.15, 0.1), Vector3(0.0, 0.036, 0.075)
	)
	target_speaker = TargetMarkers.make_target(
		phone_back, Vector2(0.09, 0.055), Vector3(0.05, 0.042, 0.12)
	)
	target_camera = TargetMarkers.make_target(
		phone_back, Vector2(0.09, 0.075), Vector3(-0.052, 0.045, -0.12)
	)
	target_button = TargetMarkers.make_target(
		phone_back, Vector2(0.035, 0.09), Vector3(0.098, 0.04, -0.05)
	)
	_track_target_arrow(target_battery)
	_track_target_arrow(target_port)
	_track_target_arrow(target_board)
	_track_target_arrow(target_speaker)
	_track_target_arrow(target_camera)
	_track_target_arrow(target_button)
	phone_back.visible = false


func _set_target_visible(target: Node3D, value: bool) -> void:
	if target == null:
		return
	target.visible = value


func _track_target_arrow(target: Node3D) -> void:
	if target == null:
		return
	var arrow := target.get_node_or_null("TargetArrow") as Label3D
	if arrow == null:
		return
	_target_arrows.append(
		{"node": arrow, "base": arrow.position.y, "phase": _rng.randf_range(0.0, TAU)}
	)


func _set_screws_visible(value: bool) -> void:
	for screw in screws:
		screw.visible = value


func _update_target_arrows() -> void:
	if _target_arrows.is_empty():
		return
	var time := Time.get_ticks_msec() / 1000.0
	for entry in _target_arrows:
		var label: Label3D = entry["node"]
		if not is_instance_valid(label):
			continue
		label.position.y = float(entry["base"]) + sin(time * 2.2 + float(entry["phase"])) * 0.008


# ---------------------------------------------------------------------------
# CRT, herramientas, luces y decoración
# ---------------------------------------------------------------------------


func _build_crt() -> void:
	crt_display = CrtDisplay.new()
	crt_display.name = "CRT"
	crt_display.position = Vector3(-0.36, 0.945, -1.08)
	crt_display.rotation_degrees = Vector3(0, 30, 0)
	crt_display.scale = Vector3(0.52, 0.52, 0.52)
	add_child(crt_display)
	(
		PropKit
		. cable(
			self,
			PackedVector3Array(
				[
					Vector3(-0.62, 0.84, -1.16),
					Vector3(-0.78, 0.9, -1.34),
					Vector3(-0.7, 0.84, -1.48),
				]
			),
			0.007,
			ProcTextures.make_color_material(Color(0.015, 0.017, 0.014)),
			5
		)
	)


# ---------------------------------------------------------------------------
# Cámara, efectos y feedback
# ---------------------------------------------------------------------------


func _build_client_presence() -> void:
	client_shadow = ClientActor.new()
	client_shadow.name = "WaitingClient"
	add_child(client_shadow)
	_client_light = OmniLight3D.new()
	_client_light.name = "ClientRim"
	_client_light.position = Vector3(0.35, 1.15, -1.55)
	_client_light.light_color = Color(0.85, 0.18, 0.08)
	_client_light.light_energy = 0.0
	_client_light.omni_range = 1.4
	_client_light.shadow_enabled = false
	_client_light.light_cull_mask = CLIENT_LAYER_BIT
	add_child(_client_light)
	_client_key_light = SpotLight3D.new()
	_client_key_light.name = "ClientKey"
	_client_key_light.position = Vector3(0.05, 1.85, 0.45)
	_client_key_light.light_color = Color(1.0, 0.93, 0.88)
	_client_key_light.light_energy = 0.0
	_client_key_light.spot_range = 3.2
	_client_key_light.spot_angle = 28.0
	_client_key_light.spot_attenuation = 0.9
	_client_key_light.shadow_enabled = false
	_client_key_light.light_cull_mask = CLIENT_LAYER_BIT
	add_child(_client_key_light)
	_client_key_light.look_at(Vector3(0.35, 1.48, -1.35), Vector3.UP)
	_client_fill = OmniLight3D.new()
	_client_fill.name = "ClientFill"
	_client_fill.position = Vector3(0.35, 1.15, -0.25)
	_client_fill.light_color = Color(1.0, 0.82, 0.80)
	_client_fill.light_energy = 0.0
	_client_fill.omni_range = 2.4
	_client_fill.shadow_enabled = false
	_client_fill.light_cull_mask = CLIENT_LAYER_BIT
	add_child(_client_fill)
	client_shadow.hide()
	_build_upgrade_props()


func _build_upgrade_props() -> void:
	var metal := ProcTextures.make_material("metal", 221, Color(0.46, 0.46, 0.4))
	var dark := ProcTextures.make_color_material(Color(0.035, 0.035, 0.03))
	var glass := ProcTextures.make_color_material(
		Color(0.05, 0.10, 0.11), Color(0.12, 0.35, 0.4), 0.5, true
	)
	var microscope := Node3D.new()
	microscope.name = "Microscope"
	microscope.position = Vector3(-0.58, 0.832, -1.1)
	microscope.rotation_degrees = Vector3(0, 18, 0)
	add_child(microscope)
	PropKit.box(microscope, Vector3(0.16, 0.035, 0.12), Vector3.ZERO, metal)
	PropKit.cylinder(microscope, 0.012, 0.28, Vector3(-0.03, 0.15, 0), metal, Vector3(0, 0, -12), 8)
	PropKit.box(microscope, Vector3(0.12, 0.012, 0.02), Vector3(0.03, 0.24, 0), metal)
	PropKit.cylinder(microscope, 0.018, 0.1, Vector3(0.07, 0.2, 0), dark, Vector3(0, 0, 8), 8)
	PropKit.cylinder(microscope, 0.012, 0.02, Vector3(0.08, 0.14, 0), glass, Vector3.ZERO, 8)
	PropKit.sphere(
		microscope,
		0.008,
		Vector3(0.08, 0.12, 0),
		ProcTextures.make_color_material(Color(0.5, 0.9, 0.6), Color(0.4, 1.0, 0.5), 1.2, true),
		6,
		4
	)
	microscope.visible = false
	_upgrade_props["microscope"] = microscope

	var agenda := Node3D.new()
	agenda.name = "Agenda"
	agenda.position = Vector3(-0.64, 0.832, -0.43)
	agenda.rotation_degrees = Vector3(0, -24, 0)
	add_child(agenda)
	PropKit.box(agenda, Vector3(0.2, 0.008, 0.14), Vector3.ZERO, dark)
	PropKit.box(
		agenda,
		Vector3(0.18, 0.004, 0.12),
		Vector3(0, 0.007, 0),
		ProcTextures.make_color_material(Color(0.55, 0.50, 0.38))
	)
	for index in 3:
		PropKit.box(
			agenda,
			Vector3(0.12, 0.001, 0.002),
			Vector3(-0.01, 0.01, -0.03 + index * 0.03),
			ProcTextures.make_color_material(Color(0.08, 0.09, 0.07))
		)
	PropKit.box(
		agenda,
		Vector3(0.035, 0.001, 0.02),
		Vector3(0.055, 0.011, 0.04),
		ProcTextures.make_color_material(Color(0.5, 0.08, 0.04), Color(0.8, 0.08, 0.04), 0.4, true)
	)
	agenda.visible = false
	_upgrade_props["agenda"] = agenda


## Los focos del taller iluminan todo menos al cliente. El cliente tiene su
## propio juego de luces (clave, relleno y contorno) para que la cara se lea
## sin quemarse con los focos del banco.
func _exclude_room_lights_from_client() -> void:
	var client_lights := ["ClientRim", "ClientKey", "ClientFill"]
	_exclude_lights_recursive(self, client_lights)


func _exclude_lights_recursive(node: Node, client_lights: Array) -> void:
	for child in node.get_children():
		if child is Light3D and not client_lights.has(str(child.name)):
			(child as Light3D).light_cull_mask &= ~CLIENT_LAYER_BIT
		_exclude_lights_recursive(child, client_lights)


func _build_lights() -> void:
	var tube_mesh := PropKit.box(
		self,
		Vector3(1.25, 0.035, 0.07),
		Vector3(0.0, 2.56, -0.9),
		ProcTextures.make_color_material(Color(0.75, 0.88, 0.7), Color(0.8, 1.0, 0.72), 2.0, true)
	)
	tube_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_tube_material = tube_mesh.material_override as ShaderMaterial
	_fluorescent = OmniLight3D.new()
	_fluorescent.name = "Fluorescent"
	_fluorescent.position = Vector3(0.0, 2.32, -0.9)
	_fluorescent.light_color = Color(0.64, 0.80, 0.65)
	_fluorescent.light_energy = 0.52
	_fluorescent.omni_range = 6.5
	_fluorescent.shadow_enabled = true
	_fluorescent.shadow_bias = 0.08
	add_child(_fluorescent)
	_work_light = ToolBenchBuilder.build_lamp(self, WORK_ANCHOR)

	var door_light := OmniLight3D.new()
	door_light.name = "DoorLight"
	door_light.position = Vector3(1.5, 1.5, -2.05)
	door_light.light_color = Color(0.95, 0.07, 0.03)
	door_light.light_energy = 0.3
	door_light.omni_range = 1.9
	door_light.shadow_enabled = false
	add_child(door_light)

	var window_light := OmniLight3D.new()
	window_light.name = "WindowLight"
	window_light.position = Vector3(-1.9, 0.98, -2.1)
	window_light.light_color = Color(0.10, 0.24, 0.42)
	window_light.light_energy = 1.3
	window_light.omni_range = 3.2
	window_light.shadow_enabled = false
	add_child(window_light)

	var fill := OmniLight3D.new()
	fill.name = "RoomFill"
	fill.position = Vector3(0.25, 1.9, -0.2)
	fill.light_color = Color(0.26, 0.31, 0.27)
	fill.light_energy = 0.35
	fill.omni_range = 4.5
	fill.shadow_enabled = false
	add_child(fill)

	var back_glow := OmniLight3D.new()
	back_glow.name = "BackGlow"
	back_glow.position = Vector3(0.4, 1.18, -1.9)
	back_glow.light_color = Color(0.40, 0.44, 0.31)
	back_glow.light_energy = 0.9
	back_glow.omni_range = 3.2
	back_glow.shadow_enabled = false
	add_child(back_glow)

	var desk_fill := OmniLight3D.new()
	desk_fill.name = "DeskFill"
	desk_fill.position = Vector3(0.0, 1.16, -0.42)
	desk_fill.light_color = Color(1.0, 0.76, 0.52)
	desk_fill.light_energy = 0.22
	desk_fill.omni_range = 2.1
	desk_fill.shadow_enabled = false
	add_child(desk_fill)

	var work_fill := OmniLight3D.new()
	work_fill.name = "WorkFill"
	work_fill.position = Vector3(0.02, 1.2, -0.68)
	work_fill.light_color = Color(1.0, 0.80, 0.58)
	work_fill.light_energy = 0.82
	work_fill.omni_range = 1.9
	work_fill.shadow_enabled = false
	add_child(work_fill)

	var tool_fill := OmniLight3D.new()
	tool_fill.name = "ToolFill"
	tool_fill.position = Vector3(0.52, 1.05, -0.95)
	tool_fill.light_color = Color(1.0, 0.68, 0.42)
	tool_fill.light_energy = 0.8
	tool_fill.omni_range = 1.45
	tool_fill.shadow_enabled = false
	add_child(tool_fill)

	var front_fill := OmniLight3D.new()
	front_fill.name = "FrontFill"
	front_fill.position = Vector3(0.0, 1.05, -0.05)
	front_fill.light_color = Color(0.8, 0.88, 0.78)
	front_fill.light_energy = 0.28
	front_fill.omni_range = 2.2
	front_fill.shadow_enabled = false
	add_child(front_fill)


func _build_horror_overlay() -> void:
	_horror_sprite = Sprite3D.new()
	_horror_sprite.name = "GhostPhoto"
	_horror_sprite.texture = ProcTextures.ghost_photo()
	_horror_sprite.pixel_size = 0.0045
	_horror_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_horror_sprite.no_depth_test = true
	_horror_sprite.position = WORK_ANCHOR + Vector3(0.0, 0.28, 0.05)
	_horror_sprite.visible = false
	add_child(_horror_sprite)
	_horror_label = PropKit.billboard_label(
		self, "", WORK_ANCHOR + Vector3(0.0, 0.28, 0.02), 18, Color(0.9, 0.18, 0.12), 0.0012, 2
	)
	_horror_label.no_depth_test = true
	_horror_label.visible = false


func _schedule_horror_event(modifiers: Dictionary) -> void:
	_horror_token += 1
	var token := _horror_token
	var fault_id := str(modifiers.get("fault_id", ""))
	if fault_id not in ["screen", "camera", "speaker", "oxidation", "solder"]:
		return
	var delay := _rng.randf_range(3.2, 6.2)
	await get_tree().create_timer(delay).timeout
	if token != _horror_token or not _minigame_active:
		return
	if _rng.randf() > 0.65:
		return
	var roll := _rng.randf()
	var kind := "whisper"
	if fault_id in ["screen", "camera"]:
		if roll < 0.6:
			kind = "photo"
		elif roll < 0.85:
			kind = "blackout"
	else:
		if roll < 0.4:
			kind = "whisper"
		elif roll < 0.75:
			kind = "blackout"
		else:
			kind = "photo"
	_play_horror_event(kind)


func _play_horror_event(kind: String) -> void:
	var token := _horror_token
	if _horror_tween != null and _horror_tween.is_valid():
		_horror_tween.kill()
	match kind:
		"photo":
			_horror_sprite.visible = true
			_horror_sprite.modulate = Color(1, 1, 1, 0)
			_horror_sprite.scale = Vector3.ONE * 0.72
			_horror_tween = create_tween()
			_horror_tween.tween_property(_horror_sprite, "modulate:a", 0.92, 0.12)
			_horror_tween.parallel().tween_property(_horror_sprite, "scale", Vector3.ONE, 0.35)
			_horror_tween.tween_interval(1.25)
			_horror_tween.tween_property(_horror_sprite, "modulate:a", 0.0, 0.22)
			_horror_tween.tween_callback(_horror_sprite.hide)
			if crt_display != null:
				crt_display.pulse_glitch(1.1)
			if client_shadow != null and client_shadow.visible:
				client_shadow.play_horror(1.2)
			var sfx := get_node_or_null("/root/Sfx")
			if sfx != null:
				sfx.play("whisper")
		"blackout":
			_blackout = true
			if _work_light != null:
				_work_light.light_energy = 0.0
			if crt_display != null:
				crt_display.pulse_glitch(1.2)
			var sfx := get_node_or_null("/root/Sfx")
			if sfx != null:
				sfx.play("glitch")
			await get_tree().create_timer(1.25).timeout
			if token != _horror_token:
				return
			_blackout = false
			if _work_light != null:
				_work_light.light_energy = 2.2
		_:
			_horror_label.text = ["NO ESTÁS SOLO", "AYUDA", "NO MIRES"][_rng.randi_range(0, 2)]
			_horror_label.visible = true
			_horror_label.modulate = Color(1, 1, 1, 0)
			_horror_tween = create_tween()
			_horror_tween.tween_property(_horror_label, "modulate:a", 1.0, 0.18)
			_horror_tween.tween_interval(1.1)
			_horror_tween.tween_property(_horror_label, "modulate:a", 0.0, 0.3)
			_horror_tween.tween_callback(_horror_label.hide)
			if crt_display != null:
				crt_display.pulse_glitch(0.9)
			var sfx := get_node_or_null("/root/Sfx")
			if sfx != null:
				sfx.play("whisper")


func _clear_horror() -> void:
	_blackout = false
	if _work_light != null:
		_work_light.light_energy = 2.2
	if _horror_sprite != null:
		_horror_sprite.visible = false
	if _horror_label != null:
		_horror_label.visible = false
	if _horror_tween != null and _horror_tween.is_valid():
		_horror_tween.kill()


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "BenchCamera"
	camera.fov = 54.0
	camera.near = 0.008
	camera.far = 40.0
	add_child(camera)
	camera.global_position = BENCH_CAMERA_POS
	camera.look_at(BENCH_CAMERA_TARGET, Vector3.UP)
	camera.current = true


func _focus(mode: String, animated: bool) -> void:
	_focus_mode = mode
	var target_camera := _resolve_camera()
	if target_camera == null:
		return
	var pose := _camera_pose(mode)
	var goal_position: Vector3 = pose["position"]
	var goal_target: Vector3 = pose["target"]
	var goal_fov: float = pose["fov"]
	if _focus_tween != null and _focus_tween.is_valid():
		_focus_tween.kill()
	_camera_from_position = target_camera.global_position
	_camera_from_target = target_camera.global_position - target_camera.global_transform.basis.z
	_camera_from_fov = target_camera.fov
	_camera_goal_position = goal_position
	_camera_goal_target = goal_target
	_camera_goal_fov = goal_fov
	_camera_settled = false
	if not animated:
		_apply_camera_pose(1.0)
		_camera_settled = true
		return
	_focus_tween = create_tween()
	_focus_tween.set_trans(Tween.TRANS_CUBIC)
	_focus_tween.set_ease(Tween.EASE_IN_OUT)
	_focus_tween.tween_method(_apply_camera_pose, 0.0, 1.0, 0.62)
	_focus_tween.tween_callback(_on_camera_settled)


func _apply_camera_pose(weight: float) -> void:
	var target_camera := _resolve_camera()
	if target_camera == null:
		return
	target_camera.global_position = _camera_from_position.lerp(_camera_goal_position, weight)
	var look_target := _camera_from_target.lerp(_camera_goal_target, weight)
	target_camera.fov = lerpf(_camera_from_fov, _camera_goal_fov, weight)
	target_camera.look_at(look_target, Vector3.UP)


func _on_camera_settled() -> void:
	_camera_settled = true
	_breath_time = 0.0


func _update_camera_breath(delta: float) -> void:
	if not _camera_settled:
		return
	var target_camera := _resolve_camera()
	if target_camera == null:
		return
	_breath_time += delta
	var amount := 0.0012
	if _focus_mode == "minigame":
		amount = 0.00035
	var sway := Vector3(
		sin(_breath_time * 0.47) * amount,
		sin(_breath_time * 0.71 + 1.3) * amount * 0.6,
		sin(_breath_time * 0.31 + 0.4) * amount * 0.4
	)
	target_camera.global_position = _camera_goal_position + sway
	target_camera.look_at(_camera_goal_target + sway * 0.35, Vector3.UP)


func _camera_pose(mode: String) -> Dictionary:
	match mode:
		"phone":
			return {
				"position": PHONE_CAMERA_POS,
				"target": PHONE_CAMERA_TARGET,
				"fov": 52.0,
			}
		"crt":
			return {
				"position": CRT_CAMERA_POS,
				"target": CRT_CAMERA_TARGET,
				"fov": 66.0,
			}
		"client_beat":
			return {
				"position": Vector3(0.35, 1.55, 0.08),
				"target": Vector3(0.35, 1.51, -1.35),
				"fov": 34.0,
			}
		"client_face":
			return {
				"position": Vector3(0.35, 1.58, -0.18),
				"target": Vector3(0.35, 1.56, -1.35),
				"fov": 26.0,
			}
		"minigame":
			return {
				"position": MINIGAME_CAMERA_POS,
				"target": MINIGAME_CAMERA_TARGET,
				"fov": 50.0,
			}
		_:
			return {
				"position": BENCH_CAMERA_POS,
				"target": BENCH_CAMERA_TARGET,
				"fov": 54.0,
			}


func _resolve_camera() -> Camera3D:
	var viewport_camera := get_viewport().get_camera_3d()
	if viewport_camera != null:
		return viewport_camera
	return camera


func _build_auto_stop_timer() -> void:
	_auto_stop_timer = Timer.new()
	_auto_stop_timer.name = "MinigameAutoStop"
	_auto_stop_timer.one_shot = true
	_auto_stop_timer.wait_time = 2.0
	_auto_stop_timer.timeout.connect(_on_auto_stop_timeout)
	add_child(_auto_stop_timer)


func _on_minigame_finished(score: float, detail: String) -> void:
	minigame_finished.emit(score, detail)
	if score >= 50.0:
		play_repair_success(score >= 75.0)
	else:
		play_repair_failure()
	_auto_stop_timer.start()


func _on_auto_stop_timeout() -> void:
	if _minigame_active:
		stop_minigame()


func _update_flicker(delta: float) -> void:
	if _fluorescent == null:
		return
	if _blackout:
		_fluorescent.light_energy = 0.0
		if _tube_material != null:
			_tube_material.set_shader_parameter("emission_energy", 0.0)
		return
	_flicker_timer -= delta
	if _flicker_timer > 0.0:
		return
	var energy := 1.35
	if _flicker_burst > 0:
		_flicker_burst -= 1
		energy = _rng.randf_range(0.05, 0.4)
		_flicker_timer = _rng.randf_range(0.035, 0.09)
	else:
		energy = _rng.randf_range(1.15, 1.55)
		_flicker_timer = _rng.randf_range(0.6, 2.6)
		if _rng.randf() < 0.22:
			_flicker_burst = _rng.randi_range(3, 9)
	_fluorescent.light_energy = energy
	if _tube_material != null:
		_tube_material.set_shader_parameter("emission_energy", 0.4 + energy * 1.1)


func _update_success_light(delta: float) -> void:
	if _success_light == null:
		return
	_success_light.light_energy = maxf(0.0, _success_light.light_energy - delta * 10.0)


func _build_effects() -> void:
	var dust := CPUParticles3D.new()
	dust.name = "WorkDust"
	dust.amount = 70
	dust.lifetime = 11.0
	dust.preprocess = 11.0
	dust.position = Vector3(0.1, 1.18, -0.8)
	dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	dust.emission_box_extents = Vector3(0.48, 0.24, 0.42)
	dust.direction = Vector3(0.0, 1.0, 0.0)
	dust.spread = 60.0
	dust.gravity = Vector3(0.0, 0.003, 0.0)
	dust.initial_velocity_min = 0.004
	dust.initial_velocity_max = 0.018
	dust.scale_amount_min = 0.6
	dust.scale_amount_max = 1.4
	dust.color = Color(0.95, 0.86, 0.62, 0.32)
	var dust_quad := QuadMesh.new()
	dust_quad.size = Vector2(0.0035, 0.0035)
	dust.mesh = dust_quad
	dust.material_override = PropKit.particle_material(Color.WHITE, 1.1, false)
	dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dust)

	var window_dust := CPUParticles3D.new()
	window_dust.name = "WindowDust"
	window_dust.amount = 36
	window_dust.lifetime = 9.0
	window_dust.preprocess = 9.0
	window_dust.position = Vector3(-1.5, 1.16, -2.02)
	window_dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	window_dust.emission_box_extents = Vector3(0.3, 0.28, 0.12)
	window_dust.direction = Vector3(-0.2, 0.3, 0.9)
	window_dust.spread = 45.0
	window_dust.gravity = Vector3(0.0, -0.002, 0.0)
	window_dust.initial_velocity_min = 0.006
	window_dust.initial_velocity_max = 0.022
	window_dust.scale_amount_min = 0.6
	window_dust.scale_amount_max = 1.3
	window_dust.color = Color(0.55, 0.72, 0.9, 0.3)
	var window_quad := QuadMesh.new()
	window_quad.size = Vector2(0.003, 0.003)
	window_dust.mesh = window_quad
	window_dust.material_override = PropKit.particle_material(Color.WHITE, 0.9, true)
	window_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(window_dust)

	_success_particles = CPUParticles3D.new()
	_success_particles.name = "RepairSparkles"
	_success_particles.amount = 40
	_success_particles.lifetime = 1.1
	_success_particles.one_shot = true
	_success_particles.emitting = false
	_success_particles.position = WORK_ANCHOR + Vector3(0.0, 0.05, 0.0)
	_success_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	_success_particles.emission_sphere_radius = 0.08
	_success_particles.direction = Vector3(0.0, 1.0, 0.0)
	_success_particles.spread = 55.0
	_success_particles.gravity = Vector3(0.0, -0.9, 0.0)
	_success_particles.initial_velocity_min = 0.15
	_success_particles.initial_velocity_max = 0.55
	_success_particles.scale_amount_min = 0.6
	_success_particles.scale_amount_max = 1.6
	_success_particles.color = Color(1.0, 0.84, 0.38, 1.0)
	var spark_quad := QuadMesh.new()
	spark_quad.size = Vector2(0.014, 0.014)
	_success_particles.mesh = spark_quad
	_success_particles.material_override = PropKit.particle_material(Color.WHITE, 1.5, true)
	_success_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_success_particles)

	_success_light = OmniLight3D.new()
	_success_light.name = "SuccessFlash"
	_success_light.position = WORK_ANCHOR + Vector3(0.0, 0.18, 0.0)
	_success_light.light_color = Color(0.4, 1.0, 0.5)
	_success_light.light_energy = 0.0
	_success_light.omni_range = 1.6
	_success_light.shadow_enabled = false
	add_child(_success_light)

	var rain_splash := CPUParticles3D.new()
	rain_splash.name = "WindowRainSplash"
	rain_splash.amount = 30
	rain_splash.lifetime = 0.45
	rain_splash.preprocess = 0.45
	rain_splash.position = Vector3(-1.9, 0.52, -2.15)
	rain_splash.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain_splash.emission_box_extents = Vector3(0.4, 0.01, 0.1)
	rain_splash.direction = Vector3(0.0, 1.0, 0.2)
	rain_splash.spread = 55.0
	rain_splash.gravity = Vector3(0.0, -1.6, 0.1)
	rain_splash.initial_velocity_min = 0.06
	rain_splash.initial_velocity_max = 0.22
	rain_splash.scale_amount_min = 0.4
	rain_splash.scale_amount_max = 1.0
	rain_splash.color = Color(0.5, 0.7, 0.95, 0.42)
	var splash_quad := QuadMesh.new()
	splash_quad.size = Vector2(0.003, 0.003)
	rain_splash.mesh = splash_quad
	rain_splash.material_override = PropKit.particle_material(Color.WHITE, 0.9, true)
	rain_splash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain_splash)

	var lamp_motes := CPUParticles3D.new()
	lamp_motes.name = "LampMotes"
	lamp_motes.amount = 28
	lamp_motes.lifetime = 7.0
	lamp_motes.preprocess = 7.0
	lamp_motes.position = Vector3(0.55, 1.15, -0.95)
	lamp_motes.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	lamp_motes.emission_sphere_radius = 0.24
	lamp_motes.direction = Vector3(0.0, -1.0, 0.0)
	lamp_motes.spread = 30.0
	lamp_motes.gravity = Vector3(0.0, 0.002, 0.0)
	lamp_motes.initial_velocity_min = 0.003
	lamp_motes.initial_velocity_max = 0.012
	lamp_motes.scale_amount_min = 0.5
	lamp_motes.scale_amount_max = 1.2
	lamp_motes.color = Color(1.0, 0.86, 0.6, 0.35)
	var mote_quad := QuadMesh.new()
	mote_quad.size = Vector2(0.003, 0.003)
	lamp_motes.mesh = mote_quad
	lamp_motes.material_override = PropKit.particle_material(Color.WHITE, 1.2, false)
	lamp_motes.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lamp_motes)
