extends AudioStreamPlayer

@export var select_sound: AudioStream
@export var put_away_sound: AudioStream
@export var confirm_sound: AudioStream
@export var step_sound: AudioStream


func _ready() -> void:
	if not select_sound:
		select_sound = _tap(610.0, 0.07, 0.16)
	if not put_away_sound:
		put_away_sound = _tap(340.0, 0.09, 0.09)
	if not confirm_sound:
		confirm_sound = _tap(950.0, 0.08, 0.32)
	if not step_sound:
		step_sound = _tap(470.0, 0.13, 0.45)


func _tap(frequency: float, length: float, grit: float) -> AudioStreamWAV:
	var sound: AudioStreamWAV = AudioStreamWAV.new()
	sound.mix_rate = 22050
	sound.format = AudioStreamWAV.FORMAT_16_BITS
	var random: RandomNumberGenerator = RandomNumberGenerator.new()
	random.seed = 91
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(2 * int(length * sound.mix_rate))
	var noise: float = 0.0
	for i: int in range(bytes.size() / 2):
		var t: float = float(i) / sound.mix_rate
		noise = lerpf(noise, random.randf_range(-1.0, 1.0), 0.38)
		var body: float = sin(TAU * frequency * t * (1.0 - t * 2.0))
		var sample: float = body * 0.45 + noise * grit
		bytes.encode_s16(i * 2, int(30000.0 * sample * exp(-6.0 * t / length)))
	sound.data = bytes
	return sound


func selected(tool: ToolDefinition) -> void:
	stream = select_sound if tool else put_away_sound
	play()


func confirmed() -> void:
	stream = confirm_sound
	play()


func finished(_turns: int) -> void:
	stream = step_sound
	play()
