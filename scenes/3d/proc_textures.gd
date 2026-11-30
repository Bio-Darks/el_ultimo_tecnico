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
		_:
			_plaster(image, rng)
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


static func _fill(image: Image, base: Color, rng: RandomNumberGenerator, variation: float) -> void:
	for y in SIZE:
		for x in SIZE:
			var noise := rng.randf_range(-variation, variation)
			image.set_pixel(x, y, _shade(base, noise))


static func _stain(
	image: Image, center: Vector2i, radius: float, color: Color, strength: float
) -> void:
	var r := int(ceil(radius))
	for y in range(maxi(0, center.y - r), mini(SIZE, center.y + r + 1)):
		for x in range(maxi(0, center.x - r), mini(SIZE, center.x + r + 1)):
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
	for i in steps:
		var t := float(i) / float(steps)
		var x := int(round(lerpf(float(from.x), float(to.x), t)))
		var y := int(round(lerpf(float(from.y), float(to.y), t)))
		if x < 0 or x >= SIZE or y < 0 or y >= SIZE:
			continue
		image.set_pixel(x, y, image.get_pixel(x, y).lerp(color, strength))


static func _shade(color: Color, amount: float) -> Color:
	return Color(
		clampf(color.r + amount, 0.0, 1.0),
		clampf(color.g + amount, 0.0, 1.0),
		clampf(color.b + amount, 0.0, 1.0),
		1.0
	)
