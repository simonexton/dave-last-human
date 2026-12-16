extends AudioStreamPlayer

const RATE: int = 16000
var _bird: AudioStreamPlayer
var _next_call: float = 3.0


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		set_process(false)
		return
	if not stream:
		stream = _wind()
	play()
	_bird = AudioStreamPlayer.new()
	_bird.bus = bus
	_bird.volume_db = volume_db - 5
	_bird.stream = _chirp()
	add_child(_bird)


func _process(delta: float) -> void:
	_next_call -= delta
	if _next_call <= 0:
		_next_call = randf_range(6, 17)
		_bird.pitch_scale = randf_range(0.81, 1.24)
		_bird.play()


func _clip(data: PackedByteArray) -> AudioStreamWAV:
	var clip: AudioStreamWAV = AudioStreamWAV.new()
	clip.mix_rate = RATE
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.data = data
	return clip


func _wind() -> AudioStreamWAV:
	var noise: RandomNumberGenerator = RandomNumberGenerator.new()
	var data: PackedByteArray = PackedByteArray()
	var count: int = RATE * 13
	data.resize(count * 2)
	var low: float = 0
	var high: float = 0
	for i: int in count:
		var p: float = float(i) / count
		var sample: float = noise.randf_range(-1, 1)
		low = lerpf(low, sample, 0.038)
		high = lerpf(high, sample, 0.38)
		var gust: float = 0.63 + 0.23 * sin(TAU * p * 2) + 0.12 * sin(TAU * p * 5)
		var edge: float = smoothstep(0.0, 0.003, minf(p, 1.0 - p))
		data.encode_s16(2 * i, roundi(29000 * (low + high * 0.09) * gust * edge))
	var wind: AudioStreamWAV = _clip(data)
	wind.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wind.loop_end = count
	return wind


func _chirp() -> AudioStreamWAV:
	var data: PackedByteArray = PackedByteArray()
	var count: int = int(RATE * 0.69)
	data.resize(count * 2)
	var phase: float = 0.0
	for i: int in count:
		var t: float = float(i) / RATE
		var p: float = fmod(t, 0.23) / 0.23
		phase += TAU * (2100 + 520 * sin(p * PI) - 250 * t) / RATE
		data.encode_s16(i * 2, roundi(4300 * sin(phase) * pow(sin(PI * p), 4) * (1.0 - t)))
	return _clip(data)
