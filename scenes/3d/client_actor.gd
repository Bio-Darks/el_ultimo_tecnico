class_name ClientActor
extends Node3D

## Cliente procedural: cuerpo con articulaciones y cara expresiva. Cruza el
## mostrador, deja el dispositivo y espera. La tensión y el horror los dirige
## la sesión; aquí solo se animan.

signal device_placed

const CLIENT_LAYER_BIT := 2
const WAITING_POSITION := Vector3(0.35, 0.0, -1.35)
const COUNTER_POSITION := Vector3(0.28, 0.0, -1.0)
const DOOR_POSITION := Vector3(1.62, 0.0, -2.15)
const WALK_IN_SECONDS := 1.55
const BACK_OFF_SECONDS := 0.45
const WALK_OUT_SECONDS := 1.45
const TURN_SECONDS := 0.18

var _visual: ClientBody
var _face: ClientFace
var _name_label: Label3D
var _blob_shadow: MeshInstance3D
var _client_id := ""
var _device_kind := "phone"
var _moving := false
var _walk_phase := 0.0
var _pending_tension := 0.0
var _move_tween: Tween
var _look_target := Vector3.ZERO


func _ready() -> void:
	visible = false


func setup(client: ClientModel, device_kind: String = "phone") -> void:
	if client == null:
		return
	var same_client := client.id == _client_id and _visual != null
	_device_kind = device_kind
	if same_client:
		_update_label(client)
		return
	_client_id = client.id
	_clear_visual()
	var look := ClientLooks.for_client(client.id)
	_visual = ClientBody.new()
	_visual.name = "ClientBody"
	add_child(_visual)
	_visual.build(look, client.color, _device_kind)
	_visual.set_tension(_pending_tension)
	_face = ClientFace.new()
	_face.name = "ClientFace"
	_visual.head_anchor.add_child(_face)
	_face.build(look)
	_face.set_tension(_pending_tension)
	_name_label = PropKit.billboard_label(
		self, "", Vector3(0.0, _visual.head_top() + 0.22, 0.0), 12, Color(1.0, 0.78, 0.5), 0.001, 2
	)
	_name_label.no_depth_test = false
	_update_label(client)
	_add_blob_shadow()
	_set_client_layer(self)


## Los luces de la sala excluyen la capa del cliente; así el actor tiene su
## propia iluminación y no se quema con los focos del banco.
func _set_client_layer(node: Node) -> void:
	if node is VisualInstance3D:
		(node as VisualInstance3D).layers = CLIENT_LAYER_BIT
	for child in node.get_children():
		_set_client_layer(child)


func _add_blob_shadow() -> void:
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.56, 0.40)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_texture = _blob_texture()
	material.albedo_color = Color(0.0, 0.0, 0.0, 0.55)
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_blob_shadow = MeshInstance3D.new()
	_blob_shadow.name = "BlobShadow"
	_blob_shadow.mesh = mesh
	_blob_shadow.material_override = material
	_blob_shadow.rotation_degrees = Vector3(-90, 0, 0)
	_blob_shadow.position = Vector3(0.0, 0.012, 0.0)
	_blob_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_blob_shadow)


func _blob_texture() -> GradientTexture2D:
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1.0, 1.0, 1.0, 1.0))
	gradient.set_color(1, Color(1.0, 1.0, 1.0, 0.0))
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = 32
	texture.height = 32
	return texture


func place_at_waiting() -> void:
	position = WAITING_POSITION
	rotation.y = 0.0
	visible = true
	_moving = false
	_walk_phase = 0.0
	if _visual != null:
		_visual.reset_limbs()
	if _face != null:
		_face.reset_expression()
	if _visual != null and _visual.device != null:
		_visual.device.visible = true


func walk_in() -> void:
	position = DOOR_POSITION
	rotation.y = _yaw_towards(COUNTER_POSITION)
	visible = true
	_moving = true
	_walk_phase = 0.0
	if _face != null:
		_face.reset_expression()
	if _visual != null and _visual.device != null:
		_visual.device.visible = true
	if _move_tween != null and _move_tween.is_valid():
		_move_tween.kill()
	_move_tween = create_tween()
	_move_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_move_tween.tween_property(self, "position", COUNTER_POSITION, WALK_IN_SECONDS)
	_move_tween.tween_callback(_stop_walking)
	_move_tween.tween_callback(place_device_on_counter)
	_move_tween.tween_interval(0.35)
	_move_tween.tween_property(self, "position", WAITING_POSITION, BACK_OFF_SECONDS)
	_add_turn(0.0, 0.3)


func walk_out() -> void:
	_moving = true
	if _move_tween != null and _move_tween.is_valid():
		_move_tween.kill()
	_move_tween = create_tween()
	_move_tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_turn_towards(DOOR_POSITION)
	_move_tween.tween_property(self, "position", DOOR_POSITION, WALK_OUT_SECONDS)
	_move_tween.tween_callback(_stop_walking)
	_move_tween.tween_callback(disappear)


func disappear() -> void:
	visible = false
	_moving = false
	_client_id = ""


func place_device_on_counter() -> void:
	if _visual == null or _visual.device == null:
		return
	_visual.device.visible = true
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	if _visual.right_arm != null:
		tween.tween_property(_visual.right_arm, "rotation_degrees:x", -62.0, 0.25)
		tween.tween_property(_visual.right_arm, "rotation_degrees:x", 0.0, 0.35)
	tween.tween_callback(
		func() -> void:
			_visual.device.visible = false
			device_placed.emit()
	)


func set_tension(value: float) -> void:
	_pending_tension = clampf(value, 0.0, 1.0)
	if _face != null:
		_face.set_tension(_pending_tension)
	if _visual != null:
		_visual.set_tension(_pending_tension)


func play_bark(text: String) -> void:
	if _face == null:
		return
	var seconds := clampf(0.8 + float(text.length()) * 0.018, 0.8, 2.2)
	_face.talk(seconds)


func play_horror(seconds: float = 0.9) -> void:
	if _face == null:
		return
	_face.play_horror(seconds)


func _clear_visual() -> void:
	if _visual != null:
		_visual.queue_free()
		_visual = null
	if _name_label != null:
		_name_label.queue_free()
		_name_label = null
	if _blob_shadow != null:
		_blob_shadow.queue_free()
		_blob_shadow = null
	_face = null


func _update_label(client: ClientModel) -> void:
	if _name_label == null:
		return
	_name_label.text = "%s\n%s" % [client.name.to_upper(), client.tag.to_upper()]
	_name_label.modulate = Color(1.0, 0.82, 0.55)


## Devuelve el yaw necesario para mirar hacia `target` desde la posición actual.
## El modelo se construye mirando a +Z.
func _yaw_towards(target: Vector3) -> float:
	var offset := target - position
	return atan2(offset.x, offset.z)


func _turn_towards(target: Vector3) -> void:
	_add_turn(_yaw_towards(target), TURN_SECONDS)


## Añade un giro al tween actual por el camino angular más corto.
func _add_turn(target_yaw: float, seconds: float) -> void:
	var delta := wrapf(target_yaw - rotation.y, -PI, PI)
	_move_tween.tween_property(self, "rotation:y", rotation.y + delta, seconds)


func _stop_walking() -> void:
	_moving = false
	if _visual != null:
		_visual.reset_limbs()


func _process(delta: float) -> void:
	if _visual == null or _face == null:
		return
	if _moving:
		_walk_phase += delta * 8.0
		_visual.animate_walk(_walk_phase)
		_look_target = global_position + global_transform.basis.z * 2.0
	else:
		_visual.animate_idle(delta)
		var camera := get_viewport().get_camera_3d()
		if camera != null:
			_look_target = camera.global_position
		else:
			_look_target = global_position + Vector3(0.0, 0.0, 2.0)
	_face.update(delta, _look_target)
