extends Node
## SYNTHESIZED AUDIO ENGINE FOR GĀRDANS-BRĀIT TRIO-MEGALITH SHRINE (2026-12-30):
## Procedural orchard rill babble, cascading 64 copper prayer-wheel clatter,
## crystalline singing-stone harmonic thirds (cyan sunlit & minor-fifth shadow pass!),
## bronze rill water-weir sluice, brass astrolabe ratchet, acoustic baffle chime, and choir hum.

const RATE := 22050
var _cache := {}
var _pool: Array[AudioStreamPlayer3D] = []
var _idx := 0


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 70.0
		p.unit_size = 7.0
		add_child(p)
		_pool.append(p)


func play(kind: String, pos: Vector3, vol := 1.0) -> void:
	if _pool.is_empty():
		return
	var stream: AudioStreamWAV = _get_wav(kind)
	var p: AudioStreamPlayer3D = _pool[_idx % _pool.size()]
	_idx += 1
	p.stop()
	p.stream = stream
	p.global_position = pos
	p.volume_db = linear_to_db(clampf(vol, 0.05, 1.4))
	p.play()


func _get_wav(kind: String) -> AudioStreamWAV:
	if _cache.has(kind):
		return _cache[kind] as AudioStreamWAV
	var dur := 1.0
	match kind:
		"stone_chord", "shadow_chord": dur = 2.2
		"weir", "water": dur = 1.6
		"wheels", "astrolabe": dur = 1.4
		"baffle", "chime": dur = 1.8
		"coin", "pour": dur = 1.0
		_: dur = 0.9
	var n := int(dur * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var seed_v: int = kind.hash() & 0x7fffffff
	for i in n:
		var t := float(i) / float(RATE)
		var env := exp(-t * 2.4)
		var s := 0.0
		seed_v = int((seed_v * 1103515245 + 12345) & 0x7fffffff)
		var noise := (float(seed_v % 2000) / 1000.0) - 1.0
		match kind:
			"stone_chord":
				# Pure crystalline major-third harmonic chord (220 + 277.2 + 440 + 659.3 Hz)
				var swell := sin(PI * minf(t / dur, 1.0))
				s = (0.34 * sin(TAU * 220.0 * t) + 0.28 * sin(TAU * 277.18 * t) + 0.22 * sin(TAU * 440.0 * t) + 0.14 * sin(TAU * 659.25 * t)) * swell
			"shadow_chord":
				# Haunting urgent minor-fifth umbra choir chord (146.8 + 220 + 311.1 + 440 Hz)
				var swell := sin(PI * minf(t / dur, 1.0))
				s = (0.36 * sin(TAU * 146.83 * t) + 0.28 * sin(TAU * 220.0 * t) + 0.24 * sin(TAU * 311.13 * t) + 0.14 * sin(TAU * 440.0 * t)) * swell
			"wheels":
				# Cascading dry wooden/copper prayer-wheel clatter + Decree chime
				var tap := 1.0 if fmod(t * 14.0, 1.0) < 0.15 else 0.0
				s = 0.25 * tap * (sin(TAU * 620.0 * t) + 0.4 * noise) * exp(-t * 1.4) + 0.30 * sin(TAU * 987.7 * t) * exp(-t * 3.0)
			"weir", "water":
				# Heavy bronze sluice gate clunk + surging turquoise rill rush
				var clunk := 0.38 * sin(TAU * 135.0 * t) * exp(-t * 12.0)
				s = clunk + 0.30 * noise * sin(PI * minf(t / dur, 1.0))
			"astrolabe":
				# Crisp brass geared alidade clicks + bright meridian ping
				var click := 1.0 if fmod(t * 18.0, 1.0) < 0.12 else 0.0
				s = 0.26 * click * sin(TAU * 1480.0 * t) * exp(-t * 2.0) + 0.32 * sin(TAU * 1046.5 * t) * exp(-maxf(t - 0.35, 0.0) * 3.2)
			"baffle", "chime":
				# Focused parabolic hammered-bronze bell resonance unlocking crypt drawer
				s = (0.44 * sin(TAU * 523.25 * t) + 0.30 * sin(TAU * 659.25 * t) + 0.22 * sin(TAU * 783.99 * t)) * exp(-t * 1.6)
			"coin":
				s = (0.42 * sin(TAU * 2640.0 * t) + 0.25 * sin(TAU * 3960.0 * t)) * exp(-t * 6.5)
			"pour":
				s = 0.24 * noise * sin(PI * minf(t / dur, 1.0)) + 0.18 * sin(TAU * (320.0 + 180.0 * t) * t) * env
			_:
				s = (0.32 * sin(TAU * 280.0 * t) + 0.16 * noise) * env
		var iv := clampi(int(s * 24000.0), -32767, 32767)
		data[i * 2] = iv & 0xff
		data[i * 2 + 1] = (iv >> 8) & 0xff
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = data
	_cache[kind] = wav
	return wav
