extends Node

## Sonidos cortos generados en código, sin assets externos.
## El volumen es deliberadamente bajo: el juego se apoya en el texto y la lluvia.

const SAMPLE_RATE := 22050
const PLAYER_COUNT := 6

var muted: bool = false

var _players: Array[AudioStreamPlayer] = []
var _streams: Dictionary = {}
var _next_player := 0


func _ready() -> void:
	for _i in PLAYER_COUNT:
		var player := AudioStreamPlayer.new()
		player.volume_db = -10.0
		add_child(player)
		_players.append(player)
	_streams["click"] = _make_tone(880.0, 0.05, 0.22, "square")
	_streams["pop"] = _make_tone(520.0, 0.08, 0.28, "sine")
	_streams["success"] = _make_sequence([660.0, 880.0, 1100.0], 0.075, 0.28)
	_streams["error"] = _make_tone(180.0, 0.20, 0.32, "saw")
	_streams["screw"] = _make_tone(300.0, 0.04, 0.18, "square")
	_streams["clean"] = _make_noise(0.08, 0.12)
	_streams["cash"] = _make_cash_register()
	_streams["stamp"] = _make_tone(95.0, 0.09, 0.30, "saw")
	_streams["combo"] = _make_sequence([523.0, 659.0, 784.0, 1046.0], 0.055, 0.30)
	_streams["glitch"] = _make_glitch()
	_streams["perfect"] = _make_sequence([660.0, 990.0, 1320.0, 1760.0], 0.09, 0.30)
	_streams["knock"] = _make_knock()
	_streams["whisper"] = _make_whisper()


func play(sound_name: String) -> void:
	if muted:
		return
	if DisplayServer.get_name() == "headless":
		return
	if not _streams.has(sound_name):
		return
	var player := _players[_next_player]
	_next_player = (_next_player + 1) % _players.size()
	player.stream = _streams[sound_name]
	player.play()


func set_muted(value: bool) -> void:
	muted = value
	var bus := AudioServer.get_bus_index("Master")
	if bus >= 0:
		AudioServer.set_bus_mute(bus, muted)


func toggle_muted() -> bool:
	set_muted(not muted)
	return muted


func _make_tone(frequency: float, duration: float, volume: float, wave: String) -> AudioStreamWAV:
	var sample_count := int(duration * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i in sample_count:
		var t := float(i) / SAMPLE_RATE
		var envelope := 1.0 - float(i) / maxf(1.0, float(sample_count))
		var value := 0.0
		match wave:
			"square":
				value = 1.0 if sin(TAU * frequency * t) >= 0.0 else -1.0
			"saw":
				value = 2.0 * fmod(frequency * t, 1.0) - 1.0
			_:
				value = sin(TAU * frequency * t)
		var sample := int(clampf(value * envelope * volume, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	return _stream_from_data(data)


func _make_sequence(
	frequencies: Array[float], note_duration: float, volume: float
) -> AudioStreamWAV:
	var sample_count := int(note_duration * frequencies.size() * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i in sample_count:
		var t := float(i) / SAMPLE_RATE
		var segment := mini(int(t / note_duration), frequencies.size() - 1)
		var local_t := fmod(t, note_duration)
		var envelope := 1.0 - local_t / note_duration
		var value := sin(TAU * frequencies[segment] * t) * envelope * volume
		var sample := int(clampf(value, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	return _stream_from_data(data)


func _make_noise(duration: float, volume: float) -> AudioStreamWAV:
	var sample_count := int(duration * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12345
	for i in sample_count:
		var envelope := 1.0 - float(i) / maxf(1.0, float(sample_count))
		var value := rng.randf_range(-1.0, 1.0) * envelope * volume
		var sample := int(clampf(value, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	return _stream_from_data(data)


func _stream_from_data(data: PackedByteArray) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = data
	return stream


func _make_cash_register() -> AudioStreamWAV:
	var duration := 0.30
	var sample_count := int(duration * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	for i in sample_count:
		var t := float(i) / SAMPLE_RATE
		var bell := sin(TAU * 1320.0 * t) * exp(-t * 16.0) * 0.32
		var drawer := 0.0
		if t > 0.07:
			var local := t - 0.07
			drawer = sin(TAU * 140.0 * local) * exp(-local * 9.0) * 0.22
			drawer += rng.randf_range(-1.0, 1.0) * exp(-local * 14.0) * 0.10
		var value := bell + drawer
		var sample := int(clampf(value, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	return _stream_from_data(data)


func _make_knock() -> AudioStreamWAV:
	var duration := 0.22
	var sample_count := int(duration * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i in sample_count:
		var t := float(i) / SAMPLE_RATE
		var envelope := exp(-t * 22.0)
		var value := sin(TAU * 110.0 * t) * 0.35 * envelope
		value += sin(TAU * 180.0 * t) * 0.18 * envelope
		var sample := int(clampf(value, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	return _stream_from_data(data)


func _make_whisper() -> AudioStreamWAV:
	var duration := 1.4
	var sample_count := int(duration * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 909
	var held := 0.0
	for i in sample_count:
		var t := float(i) / SAMPLE_RATE
		if i % 180 == 0:
			held = rng.randf_range(-1.0, 1.0)
		var envelope := sin(PI * clampf(t / duration, 0.0, 1.0))
		var breath := held * (0.08 + 0.05 * sin(TAU * 1.7 * t))
		var voice := sin(TAU * 92.0 * t + sin(TAU * 3.1 * t)) * 0.025
		var value := (breath + voice) * envelope
		var sample := int(clampf(value, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	return _stream_from_data(data)


func _make_glitch() -> AudioStreamWAV:
	var duration := 0.28
	var sample_count := int(duration * SAMPLE_RATE)
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	var held := 0.0
	for i in sample_count:
		var t := float(i) / SAMPLE_RATE
		if i % 40 == 0:
			held = rng.randf_range(-1.0, 1.0)
		var envelope := 1.0 - float(i) / maxf(1.0, float(sample_count))
		var value := held * 0.20 * envelope + sin(TAU * 90.0 * t) * 0.08 * envelope
		var sample := int(clampf(value, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	return _stream_from_data(data)
