extends AudioStreamPlayer3D

## Original mechanical placeholders, timed against the 1.42 s travel.
const RATE: int = 16000
var _open: AudioStreamWAV
var _close: AudioStreamWAV


func _ready() -> void:
	_open = _make_clip(false)
	_close = _make_clip(true)


func run_mechanism(closing: bool) -> void:
	stream = _close if closing else _open
	play()


func _make_clip(closing: bool) -> AudioStreamWAV:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 321
	var data: PackedByteArray = PackedByteArray()
	var count: int = roundi(RATE * 1.54)
	data.resize(count * 2)
	var noise: float = 0.0
	for i: int in count:
		var t: float = float(i) / RATE
		noise = lerpf(noise, rng.randf_range(-1, 1), 0.21)
		var travel: float = 1.42 - t if closing else t
		var speed: float = sin(PI * clampf((travel - 0.39) / 0.91, 0, 1))
		var sample: float = noise * speed * (0.57 + 0.18 * sin(98 * travel))
		sample += _knock(t - 0.025, 480, noise) * 0.48
		sample += _knock(t - 0.115, 201, noise) * 0.55
		sample += _knock(t - 1.31, 105, noise) * 0.85
		if closing:
			sample += _knock(t - 1.395, 295, noise) * 0.75
		data.encode_s16(2 * i, roundi(clampf(sample, -1, 1) * 30000))
	var clip: AudioStreamWAV = AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.data = data
	return clip


func _knock(t: float, frequency: float, noise: float) -> float:
	if t < 0 or t > 0.14:
		return 0
	return (0.55 * sin(TAU * frequency * t) + noise) * smoothstep(0, 0.003, t) * exp(-43 * t)
