extends Node3D

const RATE: int = 16000


func _ready() -> void:
	_prepare($Arrival, 0.38)
	_prepare($Response, 0.34)
	_prepare($Idle, 0.31)
	_prepare($Sip, 0.23)
	_prepare($Step, 0.095)


func _prepare(player: AudioStreamPlayer3D, seconds: float) -> void:
	player.bus = &"SFX"
	if player.stream:
		return
	player.stream = make_sound(seconds, player == $Step, player == $Sip)


static func make_sound(seconds: float, step: bool = false, sip: bool = false) -> AudioStreamWAV:
	var clip: AudioStreamWAV = AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	var frames: int = roundi(seconds * RATE)
	var data: PackedByteArray = PackedByteArray()
	data.resize(frames * 2)
	var phase: float = 0.0
	var low: float = 0.0
	for i: int in range(frames):
		var p: float = float(i) / frames
		var noise: float = randf_range(-1.0, 1.0)
		low = lerpf(low, noise, 0.22)
		var sample: float
		if step:
			sample = low * exp(-5.0 * p)
		elif sip:
			phase += TAU * (580.0 + 460.0 * fmod(p * 2.0, 1.0)) / RATE
			sample = (low + 0.45 * sin(phase)) * pow(sin(TAU * p), 4.0)
		else:
			# A short nasal rasp with a rising attack and falling pitch.
			var pitch: float = 155.0 + 64.0 * sin(PI * pow(p, 0.54)) - 37.0 * p
			phase += TAU * (pitch + 21.0 * noise) / RATE
			var reed: float = sin(phase) + 0.54 * sin(phase * 3.0) + 0.35 * sin(phase * 5.0)
			sample = (0.54 * reed + 0.58 * low) * (1.0 - smoothstep(0.36, 1.0, p))
		sample *= smoothstep(0.0, 0.08, p)
		data.encode_s16(i * 2, roundi(28000.0 * clampf(sample, -1.0, 1.0)))
	clip.data = data
	return clip
