extends Node

const Shot = preload("res://scenes/cinematics/night_before/shot.gd")
const RATE: int = 16000
const LENGTHS: Dictionary[StringName, float] = {
	&"motor": 2.0, &"static": 0.48, &"tap": 0.19, &"door": 0.32,
	&"clack": 0.42, &"tick": 1.13, &"snore": 1.56, &"hum": 3.4
}
var _clips: Dictionary[StringName, AudioStreamWAV] = {}
var _motor: AudioStreamPlayer = AudioStreamPlayer.new()
var _effect: AudioStreamPlayer = AudioStreamPlayer.new()
var _mix: Tween


func _ready() -> void:
	for key: StringName in LENGTHS:
		_clips[key] = _synth(key)
	for player: AudioStreamPlayer in [_motor, _effect]:
		player.bus = &"SFX"
		player.volume_db = -20
		add_child(player)
	_motor.stream = _clips[&"motor"]
	_motor.volume_db = -45
	_motor.play()


func mix(shot: Shot) -> void:
	var driving: bool = shot.lane_start >= 0 or shot.space == 3
	var night: bool = shot.light == Preferences.TimeOfDay.NIGHT
	if _mix:
		_mix.kill()
	_mix = create_tween().set_parallel()
	_mix.tween_property(_motor, "volume_db", -22 if driving else -70, 0.45)
	if shot.brake:
		_mix.tween_property(_motor, "volume_db", -65, shot.seconds * 0.43).set_delay(shot.seconds * 0.52)
	_mix.tween_property($Wind, "volume_db", -38 if night else -23, 0.75)
	$Wind.set_process(not night and DisplayServer.get_name() != "headless")


func play_cue(key: StringName) -> void:
	_effect.stream = _clips[key]
	_effect.play()


func _synth(key: StringName) -> AudioStreamWAV:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 317
	var count: int = roundi(LENGTHS[key] * RATE)
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(count * 2)
	var filtered: float = 0
	for i: int in count:
		var t: float = float(i) / RATE
		var phase: float = TAU * t
		var noise: float = rng.randf_range(-1, 1)
		filtered = lerpf(filtered, noise, 0.14)
		var value: float
		match key:
			&"motor":
				value = 0.28 * sin(phase * 63 + 0.28 * sin(phase * 2)) + 0.1 * sin(phase * 126) + filtered * 0.45
			&"tap":
				value = 0.6 * sin(phase * 320) * exp(-t * 37) + filtered * 0.23
			&"static":
				value = (noise * 0.4 + filtered) * (0.54 + 0.39 * sin(phase * 14))
			&"hum":
				value = (sin(phase * 117) + sin(phase * 118.4)) * 0.17 * sin(PI * i / count)
			&"snore":
				value = sin(PI * i / count) * (0.3 * sin(phase * 86 + 2 * sin(phase * 22)) + filtered * 0.65)
			&"tick":
				value = sin(phase * 1240) * exp(-fmod(t, 1.0) * 68) * 0.54
			_:
				var hz: float = 94 if key == &"door" else 395
				var decay: float = exp(-t * 27)
				if key == &"clack" and t > 0.16:
					decay += exp(-(t - 0.16) * 42)
				value = (sin(phase * hz) * 0.6 + filtered) * decay
		var edge: float = smoothstep(0, 0.008, minf(t, LENGTHS[key] - t))
		bytes.encode_s16(i * 2, int(clampf(value, -1, 1) * 30000 * edge))
	var clip: AudioStreamWAV = AudioStreamWAV.new()
	clip.mix_rate = RATE
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.data = bytes
	if key == &"motor":
		clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
		clip.loop_end = count
	return clip
