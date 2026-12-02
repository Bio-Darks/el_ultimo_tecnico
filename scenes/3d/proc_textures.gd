class_name ProcTextures
extends RefCounted

const SIZE := 64
const MATERIAL_SHADER := preload("res://scenes/3d/shaders/ps1_material.gdshader")

static var _white_texture: ImageTexture


static func white_texture() -> ImageTexture:
	if _white_texture != null:
		return _white_texture
	var image := Image.create(1, 1, false, Image.FORMAT_RGB8)
	image.fill(Color.WHITE)
	_white_texture = ImageTexture.create_from_image(image)
	return _white_texture


static func texture(style: String, seed: int = 1) -> ImageTexture:
	var image := Image.create(SIZE, SIZE, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	match style:
		"tile":
			_tile(image, rng)
		"wood":
			_wood(image, rng)
		"metal":
			_metal(image, rng)
		"board":
			_board(image, rng)
		"crt":
			_crt(image, rng)
		"screen":
			_screen(image, rng)
		"poster":
			_poster(image, rng)
		"mat":
			_mat(image, rng)
		"plastic":
			_plastic(image, rng)
		"concrete":
			_concrete(image, rng)
		"cork":
			_cork(image, rng)
		"rust":
			_rust(image, rng)
		"crack":
			_crack(image, rng)
		"skin":
			_skin(image, rng)
		"cloth":
			_cloth(image, rng)
		"hair":
			_hair(image, rng)
		_:
			_plaster(image, rng)
	return ImageTexture.create_from_image(image)


## Atlas facial de 128 px. La cara normal solo aporta piel, sombras y
## detalles; ojos, cejas y boca los pone la geometría 3D. La variante de
## horror pinta una sonrisa imposible que la mandíbula deja al descubierto.
static func face_texture(look: Dictionary, horror: bool = false) -> ImageTexture:
	var size := 128
	var image := Image.create(size, size, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(look.get("seed", 1)) + (911 if horror else 0)
	var skin := Color(str(look.get("skin", "b98a68")))
	if horror:
		skin = skin.lerp(Color(0.58, 0.56, 0.52), 0.55).darkened(0.12)
	_fill(image, skin, rng, 0.014)
	_face_vertical_light(image, size)
	_face_cheeks(image, size, skin)
	_face_sockets(image, size, skin, horror)
	_face_brow_shadow(image, size, skin, horror)
	_face_nose(image, size, skin)
	_face_stubble(image, size, look, rng)
	_face_freckles(image, size, look, rng)
	_face_scar(image, size, look)
	_face_wrinkles(image, size, look)
	_face_mouth_crease(image, size, skin)
	if horror:
		_face_horror_grin(image, size, rng)
		_face_horror_cracks(image, size, rng)
	return ImageTexture.create_from_image(image)


static func ghost_photo(seed: int = 1313) -> ImageTexture:
	var size := 64
	var image := Image.create(size, size, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	for y in size:
		for x in size:
			var noise := rng.randf_range(-0.035, 0.035)
			var base := 0.075 + noise
			var vignette := 1.0 - clampf(Vector2(x - 32, y - 32).length() / 46.0, 0.0, 0.75)
			image.set_pixel(
				x, y, Color(base * vignette, base * vignette * 0.92, base * vignette * 0.78)
			)
	for y in range(10, 54):
		for x in range(16, 48):
			var dx := float(x - 32) / 16.0
			var dy := float(y - 31) / 22.0
			if dx * dx + dy * dy < 1.0:
				var shade := 0.58 + rng.randf_range(-0.035, 0.035)
				image.set_pixel(x, y, Color(shade, shade * 0.92, shade * 0.78))
	for y in range(4, 30):
		for x in range(12, 52):
			var dx := float(x - 32) / 22.0
			var dy := float(y - 16) / 16.0
			if dx * dx + dy * dy < 1.0:
				image.set_pixel(x, y, Color(0.035, 0.028, 0.022))
	for eye in [Vector2(26, 29), Vector2(38, 29)]:
		for y in range(int(eye.y) - 2, int(eye.y) + 3):
			for x in range(int(eye.x) - 2, int(eye.x) + 3):
				image.set_pixel(x, y, Color(0.015, 0.012, 0.01))
	for y in range(39, 46):
		for x in range(27, 38):
			var dx := float(x - 32) / 6.0
			var dy := float(y - 42) / 3.5
			if dx * dx + dy * dy < 1.0:
				image.set_pixel(x, y, Color(0.04, 0.015, 0.012))
	for index in 9:
		var sx := rng.randi_range(0, size - 1)
		var sy := rng.randi_range(0, size - 1)
		var length := rng.randi_range(4, 14)
		for step in length:
			var px := clampi(sx + step, 0, size - 1)
			var py := clampi(sy + int(step * 0.4), 0, size - 1)
			image.set_pixel(px, py, Color(0.42, 0.38, 0.28))
	return ImageTexture.create_from_image(image)


static func make_material(
	style: String,
	seed: int = 1,
	tint: Color = Color.WHITE,
	uv_scale: Vector2 = Vector2.ONE,
	emission: Color = Color.BLACK,
	emission_energy: float = 0.0
) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = MATERIAL_SHADER
	material.set_shader_parameter("albedo_texture", texture(style, seed))
	material.set_shader_parameter("albedo_color", tint)
	material.set_shader_parameter("uv_scale", uv_scale)
	material.set_shader_parameter("emission_color", emission)
	material.set_shader_parameter("emission_energy", emission_energy)
	return material


static func make_color_material(
	color: Color,
	emission: Color = Color.BLACK,
	emission_energy: float = 0.0,
	unshaded: bool = false
) -> Material:
	if unshaded:
		var unshaded_material := StandardMaterial3D.new()
		unshaded_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		unshaded_material.albedo_color = color
		unshaded_material.emission_enabled = true
		unshaded_material.emission = emission if emission_energy > 0.0 else color
		unshaded_material.emission_energy_multiplier = maxf(1.0, emission_energy)
		unshaded_material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		return unshaded_material
	var material := ShaderMaterial.new()
	material.shader = MATERIAL_SHADER
	material.set_shader_parameter("albedo_texture", white_texture())
	material.set_shader_parameter("albedo_color", color)
	material.set_shader_parameter("emission_color", emission)
	material.set_shader_parameter("emission_energy", emission_energy)
	return material


static func make_transparent_material(
	color: Color, emission: Color = Color.BLACK, emission_energy: float = 0.0, unshaded: bool = true
) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = color
	material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	if unshaded:
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if emission_energy > 0.0:
		material.emission_enabled = true
		material.emission = emission
		material.emission_energy_multiplier = emission_energy
	return material


static func _plaster(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.29, 0.27, 0.23), rng, 0.055)
	for _i in 7:
		_stain(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			rng.randf_range(4.0, 18.0),
			Color(0.10, 0.09, 0.07),
			0.22
		)
	for _i in 4:
		_line(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Color(0.08, 0.07, 0.06),
			0.55
		)


static func _tile(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.16, 0.20, 0.17), rng, 0.045)
	for y in SIZE:
		for x in SIZE:
			if x % 16 < 2 or y % 16 < 2:
				image.set_pixel(x, y, Color(0.05, 0.06, 0.05))
			elif (int(x / 16) + int(y / 16)) % 2 == 0:
				var c := image.get_pixel(x, y)
				image.set_pixel(x, y, _shade(c, 0.018))
	for _i in 8:
		_stain(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			rng.randf_range(3.0, 11.0),
			Color(0.04, 0.06, 0.04),
			0.30
		)


static func _wood(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.22, 0.14, 0.09), rng, 0.025)
	for y in SIZE:
		var grain := sin(float(y) * 0.55) * 0.5 + sin(float(y) * 1.7) * 0.5
		if grain > 0.55:
			for x in SIZE:
				var c := image.get_pixel(x, y)
				image.set_pixel(x, y, _shade(c, -0.035))
	for _i in 3:
		_stain(
			image,
			Vector2i(rng.randi_range(8, SIZE - 8), rng.randi_range(8, SIZE - 8)),
			rng.randf_range(2.0, 5.0),
			Color(0.08, 0.04, 0.02),
			0.55
		)


static func _metal(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.20, 0.21, 0.20), rng, 0.03)
	for _i in 12:
		_line(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Color(0.42, 0.43, 0.40),
			0.45
		)
	for _i in 4:
		_stain(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			rng.randf_range(3.0, 9.0),
			Color(0.35, 0.18, 0.08),
			0.35
		)


static func _board(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.035, 0.11, 0.06), rng, 0.02)
	for _i in 9:
		var y := rng.randi_range(4, SIZE - 4)
		_line(image, Vector2i(4, y), Vector2i(SIZE - 4, y), Color(0.20, 0.46, 0.23), 0.7)
	for _i in 6:
		var x := rng.randi_range(4, SIZE - 4)
		_line(image, Vector2i(x, 4), Vector2i(x, SIZE - 4), Color(0.16, 0.35, 0.19), 0.5)
	for _i in 10:
		_stain(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			rng.randf_range(2.0, 8.0),
			Color(0.20, 0.36, 0.10),
			0.55
		)
	for _i in 6:
		_stain(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			rng.randf_range(1.0, 4.0),
			Color(0.60, 0.48, 0.10),
			0.8
		)


static func _crt(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.01, 0.025, 0.015), rng, 0.01)
	for y in SIZE:
		if y % 2 == 0:
			for x in SIZE:
				var c := image.get_pixel(x, y)
				image.set_pixel(x, y, _shade(c, 0.025))
	for y in SIZE:
		for x in SIZE:
			var d := Vector2(float(x) - 32.0, float(y) - 32.0).length()
			if d < 18.0:
				var c := image.get_pixel(x, y)
				image.set_pixel(x, y, _shade(c, 0.04 * (1.0 - d / 18.0)))


static func _screen(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.008, 0.009, 0.012), rng, 0.012)
	for _i in 3:
		_line(
			image,
			Vector2i(rng.randi_range(4, 22), rng.randi_range(2, SIZE - 2)),
			Vector2i(rng.randi_range(34, SIZE - 4), rng.randi_range(2, SIZE - 2)),
			Color(0.18, 0.22, 0.24),
			0.65
		)
	for _i in 2:
		_line(
			image,
			Vector2i(rng.randi_range(2, SIZE - 2), rng.randi_range(4, 22)),
			Vector2i(rng.randi_range(2, SIZE - 2), rng.randi_range(34, SIZE - 4)),
			Color(0.16, 0.20, 0.22),
			0.5
		)


static func _poster(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.10, 0.09, 0.075), rng, 0.035)
	for y in range(8, 18):
		for x in range(6, SIZE - 6):
			image.set_pixel(x, y, Color(0.48, 0.08, 0.05))
	for y in range(24, 38):
		for x in range(10, 24):
			image.set_pixel(x, y, Color(0.52, 0.48, 0.38))
	for _i in 5:
		_stain(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			rng.randf_range(4.0, 12.0),
			Color(0.06, 0.05, 0.04),
			0.5
		)


static func _mat(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.11, 0.14, 0.115), rng, 0.004)
	for y in SIZE:
		for x in SIZE:
			if x % 16 == 0 or y % 16 == 0:
				var c := image.get_pixel(x, y)
				image.set_pixel(x, y, _shade(c, 0.018))
	for index in 5:
		_line(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Color(0.10, 0.13, 0.10),
			0.35
		)


static func _plastic(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.045, 0.048, 0.05), rng, 0.012)
	for _i in 8:
		_line(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Color(0.12, 0.13, 0.12),
			0.5
		)


static func _concrete(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.18, 0.18, 0.17), rng, 0.045)
	for _i in 5:
		_line(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Color(0.07, 0.07, 0.06),
			0.6
		)


static func _cork(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.20, 0.13, 0.075), rng, 0.055)
	for _i in 28:
		var center := Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE))
		var radius := rng.randf_range(0.7, 2.2)
		var tone := Color(0.34, 0.23, 0.13) if rng.randf() > 0.5 else Color(0.09, 0.065, 0.04)
		_stain(image, center, radius, tone, 0.55)


static func _rust(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.24, 0.16, 0.10), rng, 0.05)
	for _i in 8:
		_stain(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			rng.randf_range(4.0, 14.0),
			Color(0.48, 0.24, 0.07),
			0.55
		)
	for _i in 14:
		_line(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Color(0.10, 0.07, 0.045),
			0.5
		)


static func _crack(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.025, 0.032, 0.04), rng, 0.012)
	var origin := Vector2i(24, 26)
	for _i in 9:
		var target := Vector2i(rng.randi_range(2, SIZE - 2), rng.randi_range(2, SIZE - 2))
		_line(image, origin, target, Color(0.36, 0.43, 0.46), 0.65)
	for _i in 6:
		var from := Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE))
		var to := Vector2i(
			clampi(from.x + rng.randi_range(-16, 16), 0, SIZE),
			clampi(from.y + rng.randi_range(-16, 16), 0, SIZE)
		)
		_line(image, from, to, Color(0.22, 0.28, 0.32), 0.45)


static func _skin(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.88, 0.84, 0.80), rng, 0.018)
	for _i in 16:
		_stain(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			rng.randf_range(1.0, 4.0),
			Color(0.66, 0.56, 0.50),
			0.20
		)
	for _i in 8:
		_line(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Color(0.70, 0.64, 0.58),
			0.18
		)


static func _cloth(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.82, 0.82, 0.82), rng, 0.020)
	for y in SIZE:
		if y % 4 == 0:
			for x in SIZE:
				image.set_pixel(x, y, _shade(image.get_pixel(x, y), -0.025))
	for x in SIZE:
		if x % 6 == 0:
			for y in SIZE:
				image.set_pixel(x, y, _shade(image.get_pixel(x, y), -0.020))
	for _i in 7:
		_stain(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			rng.randf_range(2.0, 8.0),
			Color(0.40, 0.38, 0.34),
			0.26
		)
	for _i in 5:
		_line(
			image,
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Vector2i(rng.randi_range(0, SIZE), rng.randi_range(0, SIZE)),
			Color(0.72, 0.70, 0.66),
			0.22
		)


static func _hair(image: Image, rng: RandomNumberGenerator) -> void:
	_fill(image, Color(0.84, 0.80, 0.76), rng, 0.025)
	for _i in 22:
		var x := rng.randi_range(0, SIZE)
		_line(
			image,
			Vector2i(x, 0),
			Vector2i(clampi(x + rng.randi_range(-3, 3), 0, SIZE), SIZE),
			Color(0.66, 0.60, 0.52),
			0.28
		)
	for _i in 12:
		var x := rng.randi_range(0, SIZE)
		_line(
			image,
			Vector2i(x, 0),
			Vector2i(clampi(x + rng.randi_range(-2, 2), 0, SIZE), SIZE),
			Color(0.20, 0.17, 0.14),
			0.30
		)


static func _face_vertical_light(image: Image, size: int) -> void:
	for y in size:
		var shade := lerpf(0.035, -0.070, float(y) / float(size))
		for x in size:
			var edge := absf(float(x) / float(size) - 0.5) * 2.0
			var color := _shade(image.get_pixel(x, y), shade - edge * 0.030)
			image.set_pixel(x, y, color)


static func _face_cheeks(image: Image, size: int, skin: Color) -> void:
	_stain(
		image,
		Vector2i(int(size * 0.20), int(size * 0.54)),
		size * 0.10,
		skin.lightened(0.045),
		0.18
	)
	_stain(
		image,
		Vector2i(int(size * 0.80), int(size * 0.54)),
		size * 0.10,
		skin.lightened(0.045),
		0.18
	)
	_stain(
		image, Vector2i(int(size * 0.50), int(size * 0.90)), size * 0.09, skin.darkened(0.06), 0.14
	)


static func _face_sockets(image: Image, size: int, skin: Color, horror: bool) -> void:
	var socket := Color(0.015, 0.012, 0.010) if horror else Color(0.10, 0.075, 0.060)
	var strength := 0.92 if horror else 0.36
	for side in [0.30, 0.70]:
		_stain(image, Vector2i(int(size * side), int(size * 0.355)), size * 0.10, socket, strength)
	for side in [0.30, 0.70]:
		var x := int(size * side)
		_line(
			image,
			Vector2i(x - int(size * 0.07), int(size * 0.465)),
			Vector2i(x + int(size * 0.07), int(size * 0.475)),
			skin.darkened(0.30),
			0.32
		)


static func _face_brow_shadow(image: Image, size: int, skin: Color, horror: bool) -> void:
	var color := Color(0.015, 0.012, 0.010) if horror else skin.darkened(0.42)
	var strength := 0.70 if horror else 0.34
	_line(
		image,
		Vector2i(int(size * 0.20), int(size * 0.225)),
		Vector2i(int(size * 0.39), int(size * 0.185)),
		color,
		strength
	)
	_line(
		image,
		Vector2i(int(size * 0.61), int(size * 0.185)),
		Vector2i(int(size * 0.80), int(size * 0.225)),
		color,
		strength
	)


static func _face_nose(image: Image, size: int, skin: Color) -> void:
	var shadow := skin.darkened(0.22)
	_line(
		image,
		Vector2i(int(size * 0.49), int(size * 0.34)),
		Vector2i(int(size * 0.49), int(size * 0.56)),
		shadow,
		0.30
	)
	_line(
		image,
		Vector2i(int(size * 0.51), int(size * 0.34)),
		Vector2i(int(size * 0.51), int(size * 0.56)),
		skin.lightened(0.05),
		0.22
	)
	_stain(image, Vector2i(int(size * 0.45), int(size * 0.565)), size * 0.022, shadow, 0.55)
	_stain(image, Vector2i(int(size * 0.55), int(size * 0.565)), size * 0.022, shadow, 0.55)
	_stain(image, Vector2i(int(size * 0.50), int(size * 0.50)), size * 0.045, shadow, 0.10)


static func _face_stubble(
	image: Image, size: int, look: Dictionary, rng: RandomNumberGenerator
) -> void:
	var amount := clampf(float(look.get("stubble", 0.0)), 0.0, 1.0)
	if amount <= 0.0:
		return
	var dots := int(amount * 260.0)
	var jaw := Color(str(look.get("skin", "b98a68"))).darkened(0.30)
	for _i in dots:
		var x := rng.randi_range(int(size * 0.12), int(size * 0.88))
		var y := rng.randi_range(int(size * 0.60), int(size * 0.96))
		image.set_pixel(x, y, image.get_pixel(x, y).lerp(jaw, 0.35 * amount))
	for side in [0.16, 0.84]:
		_line(
			image,
			Vector2i(int(size * side), int(size * 0.58)),
			Vector2i(int(size * (0.30 if side < 0.5 else 0.70)), int(size * 0.90)),
			jaw,
			0.16 * amount
		)


static func _face_freckles(
	image: Image, size: int, look: Dictionary, rng: RandomNumberGenerator
) -> void:
	var amount := clampf(float(look.get("freckles", 0.0)), 0.0, 1.0)
	if amount <= 0.0:
		return
	var color := Color(str(look.get("skin", "b98a68"))).darkened(0.24)
	for _i in int(amount * 46.0):
		var x := rng.randi_range(int(size * 0.20), int(size * 0.80))
		var y := rng.randi_range(int(size * 0.42), int(size * 0.62))
		image.set_pixel(x, y, color)
		if x + 1 < size:
			image.set_pixel(x + 1, y, color)


static func _face_scar(image: Image, size: int, look: Dictionary) -> void:
	if not bool(look.get("scar", false)):
		return
	var from := Vector2i(int(size * 0.23), int(size * 0.30))
	var to := Vector2i(int(size * 0.35), int(size * 0.56))
	_line(image, from, to, Color(0.74, 0.66, 0.58), 0.72)
	_line(image, from + Vector2i(1, 0), to + Vector2i(1, 0), Color(0.34, 0.20, 0.16), 0.46)


static func _face_wrinkles(image: Image, size: int, look: Dictionary) -> void:
	var amount := clampf(float(look.get("wrinkles", 0.0)), 0.0, 1.0)
	if amount <= 0.0:
		return
	var color := Color(str(look.get("skin", "b98a68"))).darkened(0.34)
	for offset in [-0.035, 0.0, 0.035]:
		_line(
			image,
			Vector2i(int(size * (0.32 + offset)), int(size * 0.175)),
			Vector2i(int(size * (0.46 + offset)), int(size * 0.160)),
			color,
			0.26 * amount
		)
	for side in [0.22, 0.78]:
		for offset in [-0.025, 0.0, 0.025]:
			var x := int(size * side)
			_line(
				image,
				Vector2i(x, int(size * (0.350 + offset))),
				Vector2i(
					x + (int(size * 0.05) * (1 if side < 0.5 else -1)), int(size * (0.370 + offset))
				),
				color,
				0.20 * amount
			)


static func _face_mouth_crease(image: Image, size: int, skin: Color) -> void:
	var color := skin.darkened(0.34)
	_line(
		image,
		Vector2i(int(size * 0.41), int(size * 0.640)),
		Vector2i(int(size * 0.59), int(size * 0.640)),
		color,
		0.28
	)
	_line(
		image,
		Vector2i(int(size * 0.36), int(size * 0.615)),
		Vector2i(int(size * 0.41), int(size * 0.640)),
		color,
		0.18
	)
	_line(
		image,
		Vector2i(int(size * 0.64), int(size * 0.615)),
		Vector2i(int(size * 0.59), int(size * 0.640)),
		color,
		0.18
	)


static func _face_horror_grin(image: Image, size: int, rng: RandomNumberGenerator) -> void:
	_ellipse(
		image,
		Vector2i(int(size * 0.50), int(size * 0.64)),
		size * 0.34,
		size * 0.100,
		Color(0.012, 0.006, 0.006),
		0.98
	)
	for x in range(int(size * 0.18), int(size * 0.82), int(size * 0.035)):
		var teeth_color := Color(0.86, 0.82, 0.66)
		if rng.randf() < 0.25:
			teeth_color = Color(0.64, 0.58, 0.40)
		_rect(image, x + 1, int(size * 0.575), int(size * 0.026), int(size * 0.038), teeth_color)
		_rect(image, x + 1, int(size * 0.665), int(size * 0.026), int(size * 0.036), teeth_color)
	_line(
		image,
		Vector2i(int(size * 0.16), int(size * 0.60)),
		Vector2i(int(size * 0.09), int(size * 0.52)),
		Color(0.02, 0.01, 0.01),
		0.85
	)
	_line(
		image,
		Vector2i(int(size * 0.84), int(size * 0.60)),
		Vector2i(int(size * 0.91), int(size * 0.52)),
		Color(0.02, 0.01, 0.01),
		0.85
	)


static func _face_horror_cracks(image: Image, size: int, rng: RandomNumberGenerator) -> void:
	for _i in 5:
		var from := Vector2i(
			rng.randi_range(int(size * 0.10), int(size * 0.90)),
			rng.randi_range(int(size * 0.12), int(size * 0.50))
		)
		var to := Vector2i(
			clampi(from.x + rng.randi_range(-int(size * 0.12), int(size * 0.12)), 0, size - 1),
			clampi(from.y + rng.randi_range(int(size * 0.08), int(size * 0.22)), 0, size - 1)
		)
		_line(image, from, to, Color(0.02, 0.012, 0.012), 0.72)
	for _i in 4:
		var x := rng.randi_range(int(size * 0.18), int(size * 0.82))
		var y := rng.randi_range(int(size * 0.50), int(size * 0.82))
		_line(
			image,
			Vector2i(x, y),
			Vector2i(x + rng.randi_range(-4, 4), y + rng.randi_range(5, 14)),
			Color(0.24, 0.04, 0.04),
			0.55
		)


static func _rect(image: Image, x: int, y: int, width: int, height: int, color: Color) -> void:
	for py in range(y, y + height):
		for px in range(x, x + width):
			if px >= 0 and px < image.get_width() and py >= 0 and py < image.get_height():
				image.set_pixel(px, py, color)


static func _ellipse(
	image: Image, center: Vector2i, rx: float, ry: float, color: Color, strength: float
) -> void:
	var start_x := maxi(0, center.x - int(ceil(rx)))
	var end_x := mini(image.get_width(), center.x + int(ceil(rx)) + 1)
	var start_y := maxi(0, center.y - int(ceil(ry)))
	var end_y := mini(image.get_height(), center.y + int(ceil(ry)) + 1)
	for y in range(start_y, end_y):
		for x in range(start_x, end_x):
			var nx := (float(x) - float(center.x)) / maxf(1.0, rx)
			var ny := (float(y) - float(center.y)) / maxf(1.0, ry)
			var distance := nx * nx + ny * ny
			if distance > 1.0:
				continue
			var factor := (1.0 - distance) * strength
			image.set_pixel(x, y, image.get_pixel(x, y).lerp(color, factor))


static func _fill(image: Image, base: Color, rng: RandomNumberGenerator, variation: float) -> void:
	var width := image.get_width()
	var height := image.get_height()
	for y in height:
		for x in width:
			var noise := rng.randf_range(-variation, variation)
			image.set_pixel(x, y, _shade(base, noise))


static func _stain(
	image: Image, center: Vector2i, radius: float, color: Color, strength: float
) -> void:
	var r := int(ceil(radius))
	var width := image.get_width()
	var height := image.get_height()
	for y in range(maxi(0, center.y - r), mini(height, center.y + r + 1)):
		for x in range(maxi(0, center.x - r), mini(width, center.x + r + 1)):
			var distance := Vector2(float(x - center.x), float(y - center.y)).length()
			if distance > radius:
				continue
			var factor := (1.0 - distance / radius) * strength
			image.set_pixel(x, y, image.get_pixel(x, y).lerp(color, factor))


static func _line(
	image: Image, from: Vector2i, to: Vector2i, color: Color, strength: float
) -> void:
	var steps := maxi(absi(to.x - from.x), absi(to.y - from.y))
	if steps <= 0:
		return
	var width := image.get_width()
	var height := image.get_height()
	for i in steps:
		var t := float(i) / float(steps)
		var x := int(round(lerpf(float(from.x), float(to.x), t)))
		var y := int(round(lerpf(float(from.y), float(to.y), t)))
		if x < 0 or x >= width or y < 0 or y >= height:
			continue
		image.set_pixel(x, y, image.get_pixel(x, y).lerp(color, strength))


static func _shade(color: Color, amount: float) -> Color:
	return Color(
		clampf(color.r + amount, 0.0, 1.0),
		clampf(color.g + amount, 0.0, 1.0),
		clampf(color.b + amount, 0.0, 1.0),
		1.0
	)
