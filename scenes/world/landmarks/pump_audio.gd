extends Node3D

# Assign a stream on any player to replace its procedural fallback.
const RATE: int = 16000


func _ready() -> void:
	_prepare($Handle, 0.17)
	_prepare($Squeak, 0.49)
	_prepare($Sputter, 0.86)
	_prepare($Flow, 1.1)
	_prepare($Splash, 0.31)
	_prepare($Drip, 0.19)


func _prepare(player: AudioStreamPlayer3D, seconds: float) -> void:
	player.bus = &"SFX"
	if player.stream:
		return
	var clip: AudioStreamWAV = AudioStreamWAV.new()
	clip.mix_rate = RATE
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	var frames: int = roundi(RATE * seconds)
	var samples: PackedByteArray = PackedByteArray()
	samples.resize(frames * 2)
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 138
	var low: float = 0.0
	var phase: float = 0.0
	for i: int in range(frames):
		var t: float = float(i) / RATE
		var p: float = t / seconds
		var noise: float = rng.randf_range(-1.0, 1.0)
		low = lerpf(low, noise, 0.19)
		var sample: float = 0.0
		match player.name:
			&"Handle":
				sample = (sin(TAU * 124.0 * t) + low) * exp(-5.5 * p)
			&"Squeak":
				phase += TAU * (470.0 + 155.0 * sin(PI * p) + noise * 46.0) / RATE
				sample = (sin(phase) + 0.28 * sin(phase * 2.0)) * sin(p * PI) * (0.58 + low)
			&"Sputter":
				sample = (low + 0.18 * sin(TAU * t * (90.0 + low))) * maxf(0.0, sin(15.0 * p) + 0.32)
			&"Flow":
				sample = (low + noise * 0.09) * (0.8 + 0.12 * sin(37.0 * t))
			&"Splash":
				sample = (noise - low) * exp(-4.0 * p)
			&"Drip":
				sample = sin(TAU * t * (430.0 + 690.0 * p)) * exp(-5.5 * p)
		var fade: float = minf(1.0, minf(t, seconds - t) * 250.0)
		samples.encode_s16(i * 2, roundi(clampf(sample * fade, -1.0, 1.0) * 30000.0))
	clip.data = samples
	if player == $Flow:
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_end = frames
	player.stream = clip
