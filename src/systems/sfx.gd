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
