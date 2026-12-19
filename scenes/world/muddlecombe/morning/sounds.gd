extends RefCounted

## Short, non-musical foley. Independent of the world's random sequence.
static func play(parent: Node, kind: String, seconds: float) -> void:
	var rng: RandomNumberGenerator = RandomNumberGenerator.new()
	rng.seed = 317
	var clip: AudioStreamWAV = AudioStreamWAV.new()
	clip.mix_rate = 16000
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	var bytes: PackedByteArray = PackedByteArray()
	bytes.resize(int(seconds*clip.mix_rate)*2)
	var filtered: float = 0
	for i: int in bytes.size()/2:
		var t: float = float(i)/clip.mix_rate
		var noise: float = rng.randf_range(-1,1)
		filtered = lerpf(filtered,noise,.16)
		var sample: float = noise*(.28+.14*sin(49*t))
		match kind:
			"metal": sample = (sin(3070*t)+sin(4173*t)+noise)*exp(-16*t)
			"whistle": sample = .41*sin(5026*t+sin(20*t)*2)+filtered
			"water": sample = filtered*(1.1+.6*sin(34*t))+.08*sin(2160*t+7*sin(t*57))
			"murmur":
				var hum: float = sin(844*t+4*sin(23*t))+.56*sin(1285*t+8*sin(15*t))
				sample = (hum*.044+filtered*.21)*(.6+.32*sin(t*21))*(.68+.31*sin(7*t))
			"heat": sample = filtered*.74+noise*.06
			"cough": sample = filtered*maxf(0,sin(24*t))*2.5
			"tape": sample = noise*maxf(0,sin(470*t+sin(45*t)*6))
		var fade: float = clampf(minf(t*100,(seconds-t)*9),0,1)
		bytes.encode_s16(i*2,int(sample*fade*6700))
	clip.data = bytes
	var audio: AudioStreamPlayer = AudioStreamPlayer.new()
	audio.bus = &"Ambience" if kind=="murmur" else &"SFX"
	audio.stream = clip
	parent.add_child(audio)
	audio.finished.connect(audio.queue_free)
	audio.play()
