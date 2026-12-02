class_name ClientBody
extends Node3D

## Cuerpo procedural de un cliente: torso con silueta, brazos y piernas con
## articulaciones, manos, ropa y accesorios. La cara se cuelga de HeadAnchor.

const HIP_Y := 0.78
const SHOULDER_Y := 1.36
const HEAD_Y := 1.455

var left_leg: Node3D
var right_leg: Node3D
var left_knee: Node3D
var right_knee: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_elbow: Node3D
var right_elbow: Node3D
var head_anchor: Node3D
var device: Node3D
var device_kind := "phone"

var _bob: Node3D
var _torso: Node3D
var _idle_time := 0.0
var _tension := 0.0
var _look: Dictionary = {}
var _skin: Color
var _coat_material: Material
var _shirt_material: Material
var _inner_material: Material
var _pants_material: Material
var _accent_material: Material
var _skin_material: Material


func build(profile: Dictionary, client_color: Color, kind: String = "phone") -> void:
	_look = profile.duplicate(true)
	device_kind = kind
	var height := float(_look.get("height", 1.0))
	scale = Vector3(1.0, height, 1.0)
	_skin = Color(str(_look.get("skin", "b98a68")))
	_coat_material = _cloth_material("coat", client_color.darkened(0.55))
	_shirt_material = _cloth_material("shirt", _shirt_color(client_color))
	_inner_material = _cloth_material("inner", _shirt_color(client_color).darkened(0.30))
	_pants_material = _cloth_material("pants", _pants_color())
	_accent_material = ProcTextures.make_color_material(
		client_color.lightened(0.18), client_color, 0.12
	)
	_skin_material = ProcTextures.make_material("skin", int(_look.get("seed", 1)), _skin_bright())
	_bob = Node3D.new()
	_bob.name = "Bob"
	add_child(_bob)
	_torso = Node3D.new()
	_torso.name = "Torso"
	_bob.add_child(_torso)
	_build_torso()
	_build_neck()
	_build_legs()
	_build_arms()
	_build_accessories(client_color)
	head_anchor = Node3D.new()
	head_anchor.name = "HeadAnchor"
	head_anchor.position = Vector3(0.0, HEAD_Y, 0.0)
	_bob.add_child(head_anchor)
	_build_device()


func set_tension(value: float) -> void:
	_tension = clampf(value, 0.0, 1.0)


func animate_walk(phase: float) -> void:
	var swing := sin(phase)
	left_leg.rotation.x = swing * 0.49
	right_leg.rotation.x = -swing * 0.49
	left_knee.rotation.x = maxf(0.0, -swing) * 0.42
	right_knee.rotation.x = maxf(0.0, swing) * 0.42
	left_arm.rotation.x = -swing * 0.31
	right_arm.rotation.x = swing * 0.18
	left_elbow.rotation.x = -maxf(0.0, swing) * 0.22 - 0.06
	right_elbow.rotation.x = -maxf(0.0, -swing) * 0.14 - 0.10
	_torso.rotation.z = swing * 0.035
	_torso.rotation.y = -swing * 0.04
	_bob.position.y = absf(swing) * 0.018


func animate_idle(delta: float) -> void:
	_idle_time += delta
	_bob.position.y = sin(_idle_time * 1.7) * 0.004
	_torso.rotation.z = lerpf(_torso.rotation.z, sin(_idle_time * 0.7) * 0.012, delta * 3.0)
	_torso.rotation.y = lerpf(_torso.rotation.y, 0.0, delta * 3.0)
	_torso.rotation.x = lerpf(_torso.rotation.x, _tension * 0.05, delta * 3.0)
	var fidget := sin(_idle_time * 2.1) * 0.02
	left_arm.rotation.x = lerpf(left_arm.rotation.x, fidget + _tension * 0.04, delta * 4.0)
	right_arm.rotation.x = lerpf(right_arm.rotation.x, -fidget * 0.5, delta * 4.0)
	left_elbow.rotation.x = lerpf(left_elbow.rotation.x, -0.08 - _tension * 0.10, delta * 4.0)
	right_elbow.rotation.x = lerpf(right_elbow.rotation.x, -0.12 - _tension * 0.08, delta * 4.0)
	left_leg.rotation.x = lerpf(left_leg.rotation.x, 0.0, delta * 5.0)
	right_leg.rotation.x = lerpf(right_leg.rotation.x, 0.0, delta * 5.0)
	left_knee.rotation.x = lerpf(left_knee.rotation.x, 0.0, delta * 5.0)
	right_knee.rotation.x = lerpf(right_knee.rotation.x, 0.0, delta * 5.0)


func reset_limbs() -> void:
	for node in [
		left_leg, right_leg, left_knee, right_knee, left_arm, right_arm, left_elbow, right_elbow
	]:
		if node != null:
			node.rotation = Vector3.ZERO
	if _bob != null:
		_bob.position.y = 0.0
	if _torso != null:
		_torso.rotation = Vector3.ZERO


func head_top() -> float:
	return HEAD_Y + 0.26


func _build_torso() -> void:
	PropKit.cylinder(
		_torso, 0.145, 0.18, Vector3(0.0, HIP_Y, 0.0), _pants_material, Vector3.ZERO, 8
	)
	var chest := PropKit.cone(
		_torso, 0.165, 0.215, 0.58, Vector3(0.0, 1.10, 0.0), _coat_material, Vector3.ZERO, 8
	)
	chest.scale = Vector3(1.0, 1.0, 0.66)
	var shoulders := float(_look.get("shoulders", 1.0))
	PropKit.box(
		_torso, Vector3(0.42 * shoulders, 0.10, 0.22), Vector3(0.0, SHOULDER_Y, 0.0), _coat_material
	)
	PropKit.box(_torso, Vector3(0.12, 0.22, 0.020), Vector3(0.0, 1.22, 0.108), _inner_material)
	PropKit.box(
		_torso,
		Vector3(0.060, 0.24, 0.020),
		Vector3(-0.082, 1.24, 0.120),
		_coat_material,
		Vector3(0, 0, 12)
	)
	PropKit.box(
		_torso,
		Vector3(0.060, 0.24, 0.020),
		Vector3(0.082, 1.24, 0.120),
		_coat_material,
		Vector3(0, 0, -12)
	)
	PropKit.box(_torso, Vector3(0.20, 0.045, 0.20), Vector3(0.0, 1.425, 0.0), _accent_material)
	var waist := float(_look.get("build", 1.0))
	PropKit.box(
		_torso,
		Vector3(0.34 * waist, 0.035, 0.22),
		Vector3(0.0, 0.835, 0.0),
		ProcTextures.make_color_material(Color(0.035, 0.032, 0.028))
	)
	PropKit.box(_torso, Vector3(0.045, 0.045, 0.015), Vector3(0.0, 0.835, 0.118), _accent_material)
	for side in [-1.0, 1.0]:
		PropKit.box(
			_torso, Vector3(0.085, 0.10, 0.012), Vector3(side * 0.105, 0.93, 0.113), _coat_material
		)
		PropKit.box(
			_torso,
			Vector3(0.065, 0.012, 0.012),
			Vector3(side * 0.105, 0.985, 0.120),
			_accent_material
		)
	for index in 3:
		PropKit.box(
			_torso,
			Vector3(0.020, 0.020, 0.010),
			Vector3(0.0, 1.34 - index * 0.075, 0.126),
			_accent_material
		)
	_build_shoulder_details()


func _build_neck() -> void:
	PropKit.cylinder(_bob, 0.044, 0.10, Vector3(0.0, 1.455, 0.0), _skin_material, Vector3.ZERO, 6)


func _build_shoulder_details() -> void:
	for side in [-1.0, 1.0]:
		PropKit.box(
			_torso,
			Vector3(0.12, 0.14, 0.02),
			Vector3(side * 0.19, 1.30, 0.09),
			_coat_material,
			Vector3(0, 0, side * 8.0)
		)


func _build_legs() -> void:
	left_leg = _make_leg(-0.105)
	right_leg = _make_leg(0.105)
	left_knee = left_leg.get_node("Knee")
	right_knee = right_leg.get_node("Knee")


func _make_leg(x: float) -> Node3D:
	var root := Node3D.new()
	root.name = "Leg"
	root.position = Vector3(x, HIP_Y, 0.0)
	add_child(root)
	var thigh := PropKit.cone(
		root, 0.070, 0.082, 0.36, Vector3(0.0, -0.18, 0.0), _pants_material, Vector3.ZERO, 6
	)
	thigh.scale = Vector3(1.0, 1.0, 0.92)
	var knee := Node3D.new()
	knee.name = "Knee"
	knee.position = Vector3(0.0, -0.36, 0.0)
	root.add_child(knee)
	var shin := PropKit.cone(
		knee, 0.052, 0.060, 0.34, Vector3(0.0, -0.17, 0.0), _pants_material, Vector3.ZERO, 6
	)
	shin.scale = Vector3(1.0, 1.0, 0.92)
	var shoe := PropKit.box(
		knee,
		Vector3(0.105, 0.070, 0.205),
		Vector3(0.0, -0.385, 0.035),
		ProcTextures.make_color_material(Color(0.025, 0.024, 0.021))
	)
	PropKit.box(
		shoe,
		Vector3(0.108, 0.018, 0.22),
		Vector3(0.0, -0.034, 0.0),
		ProcTextures.make_color_material(Color(0.012, 0.012, 0.010))
	)
	return root


func _build_arms() -> void:
	left_arm = _make_arm(-0.225)
	right_arm = _make_arm(0.225)
	left_elbow = left_arm.get_node("Elbow")
	right_elbow = right_arm.get_node("Elbow")


func _make_arm(x: float) -> Node3D:
	var root := Node3D.new()
	root.name = "Arm"
	root.position = Vector3(x, SHOULDER_Y - 0.02, 0.0)
	_bob.add_child(root)
	var upper := PropKit.cone(
		root, 0.048, 0.058, 0.28, Vector3(0.0, -0.14, 0.0), _coat_material, Vector3.ZERO, 6
	)
	upper.scale = Vector3(1.0, 1.0, 0.92)
	var elbow := Node3D.new()
	elbow.name = "Elbow"
	elbow.position = Vector3(0.0, -0.28, 0.0)
	root.add_child(elbow)
	var forearm := PropKit.cone(
		elbow, 0.038, 0.046, 0.25, Vector3(0.0, -0.125, 0.0), _coat_material, Vector3.ZERO, 6
	)
	forearm.scale = Vector3(1.0, 1.0, 0.92)
	var hand := PropKit.box(
		elbow, Vector3(0.06, 0.085, 0.045), Vector3(0.0, -0.285, 0.0), _skin_material
	)
	PropKit.box(
		hand,
		Vector3(0.022, 0.050, 0.032),
		Vector3(0.0, 0.010, 0.030),
		_skin_material,
		Vector3(0, 0, 0)
	)
	PropKit.box(
		hand,
		Vector3(0.012, 0.035, 0.020),
		Vector3(-0.036, 0.0, 0.0),
		_skin_material,
		Vector3(0, 0, -20)
	)
	return root


func _build_accessories(client_color: Color) -> void:
	var accessories: Array = _look.get("accessories", [])
	for accessory in accessories:
		match str(accessory):
			"scarf":
				PropKit.cylinder(
					_torso,
					0.105,
					0.035,
					Vector3(0.0, 1.430, 0.0),
					_accent_material,
					Vector3.ZERO,
					8
				)
				PropKit.box(
					_torso,
					Vector3(0.055, 0.22, 0.025),
					Vector3(-0.055, 1.31, 0.118),
					_accent_material,
					Vector3(0, 0, 8)
				)
			"apron":
				PropKit.box(
					_torso,
					Vector3(0.23, 0.48, 0.020),
					Vector3(0.0, 1.02, 0.126),
					ProcTextures.make_material(
						"cloth", int(_look.get("seed", 1)) + 21, Color(0.30, 0.32, 0.28)
					)
				)
			"cardigan":
				PropKit.box(
					_torso,
					Vector3(0.10, 0.50, 0.030),
					Vector3(-0.12, 1.10, 0.118),
					_coat_material,
					Vector3(0, 0, 4)
				)
				PropKit.box(
					_torso,
					Vector3(0.10, 0.50, 0.030),
					Vector3(0.12, 1.10, 0.118),
					_coat_material,
					Vector3(0, 0, -4)
				)
			"camera":
				var strap := ProcTextures.make_material(
					"cloth", int(_look.get("seed", 1)) + 23, Color(0.18, 0.15, 0.12)
				)
				PropKit.box(_torso, Vector3(0.46, 0.020, 0.018), Vector3(0.0, 1.36, 0.116), strap)
				PropKit.box(
					_torso,
					Vector3(0.14, 0.10, 0.09),
					Vector3(0.0, 1.15, 0.145),
					ProcTextures.make_color_material(Color(0.025, 0.025, 0.022))
				)
				PropKit.cylinder(
					_torso,
					0.030,
					0.050,
					Vector3(0.0, 1.15, 0.195),
					ProcTextures.make_color_material(
						Color(0.015, 0.05, 0.06), Color(0.1, 0.4, 0.5), 0.4, true
					),
					Vector3(90, 0, 0),
					8
				)
			"backpack":
				PropKit.box(
					_torso,
					Vector3(0.24, 0.34, 0.12),
					Vector3(0.0, 1.12, -0.18),
					ProcTextures.make_material(
						"cloth", int(_look.get("seed", 1)) + 25, Color(0.16, 0.18, 0.16)
					)
				)
				for side in [-1.0, 1.0]:
					PropKit.box(
						_torso,
						Vector3(0.035, 0.34, 0.020),
						Vector3(side * 0.12, 1.18, 0.115),
						ProcTextures.make_color_material(Color(0.06, 0.06, 0.05))
					)
			"toolbag":
				PropKit.box(
					_torso,
					Vector3(0.20, 0.16, 0.10),
					Vector3(-0.25, 0.72, 0.02),
					ProcTextures.make_material(
						"cloth", int(_look.get("seed", 1)) + 27, Color(0.16, 0.16, 0.14)
					)
				)
				PropKit.box(
					_torso,
					Vector3(0.10, 0.09, 0.012),
					Vector3(-0.25, 0.72, 0.078),
					ProcTextures.make_color_material(Color(0.30, 0.22, 0.10))
				)
			"ring_light":
				var ring_mat := ProcTextures.make_color_material(
					Color(0.88, 0.82, 0.62), Color(1.0, 0.88, 0.58), 1.4, true
				)
				PropKit.torus(
					_torso, 0.040, 0.055, Vector3(-0.24, 0.92, 0.10), ring_mat, Vector3(90, 0, 0)
				)
				PropKit.box(
					_torso, Vector3(0.018, 0.15, 0.018), Vector3(-0.24, 0.80, 0.10), ring_mat
				)
	_build_badge(client_color)


func _build_badge(client_color: Color) -> void:
	var badge := ProcTextures.make_color_material(
		client_color.lightened(0.25), client_color.lightened(0.1), 0.2
	)
	PropKit.box(_torso, Vector3(0.055, 0.035, 0.008), Vector3(0.10, 1.17, 0.128), badge)


func _build_device() -> void:
	device = Node3D.new()
	device.name = "ClientDevice"
	device.position = Vector3(0.0, -0.290, 0.050)
	device.rotation_degrees = Vector3(90, 0, 0)
	right_arm.get_node("Elbow").add_child(device)
	var size := Vector3(0.11, 0.012, 0.20) if device_kind == "phone" else Vector3(0.15, 0.012, 0.23)
	var mesh := PropKit.box(
		device,
		size,
		Vector3.ZERO,
		ProcTextures.make_color_material(
			Color(0.02, 0.03, 0.03), Color(0.18, 0.55, 0.45), 0.8, true
		)
	)
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _cloth_material(key: String, fallback: Color) -> Material:
	var raw := str(_look.get(key, ""))
	var color := Color(raw) if Color.html_is_valid(raw) else fallback
	var tint := Color(
		minf(1.0, color.r * 1.18), minf(1.0, color.g * 1.18), minf(1.0, color.b * 1.18), 1.0
	)
	var seed := int(_look.get("seed", 1)) + key.length() * 7
	return ProcTextures.make_material("cloth", seed, tint)


func _shirt_color(client_color: Color) -> Color:
	if Color.html_is_valid(str(_look.get("shirt", ""))):
		return Color(str(_look.get("shirt")))
	return client_color.darkened(0.25)


func _pants_color() -> Color:
	if Color.html_is_valid(str(_look.get("pants", ""))):
		return Color(str(_look.get("pants")))
	return Color(0.10, 0.10, 0.09)


func _skin_bright() -> Color:
	return Color(
		minf(1.0, _skin.r * 0.92), minf(1.0, _skin.g * 0.92), minf(1.0, _skin.b * 0.92), 1.0
	)
