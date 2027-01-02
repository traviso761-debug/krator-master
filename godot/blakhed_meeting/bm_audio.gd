extends Node
## SYNTHESIZED AUDIO ENGINE FOR BLAKHED MEETING GROUNDS (2027-01-02):
## Bronze Truce Bell, Double Hall War-Drum, peat hearth crackle, hemp peace-cord tie,
## water-and-salt ladle pour, iron weigh-beam clang, Ropewalk twister-jack click-whirr,
## mine-rail anvil ring, blue-ice saw rasp, Traveller copper hammer & cob hooves on Fairfell!

const RATE := 22050
var _cache := {}
var _pool: Array[AudioStreamPlayer3D] = []
var _idx := 0


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 86.0
		p.unit_size = 8.0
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
	var dur := 1.1
	match kind:
		"truce_bell": dur = 2.4
		"war_drum", "ropewalk", "ice_saw": dur = 1.6
		"anvil", "copper", "weigh_beam": dur = 1.3
		"cord", "pour", "coin", "slate", "hooves": dur = 1.0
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
			"truce_bell":
				# Deep rim-carrying bronze Truce Bell
				s = (0.44 * sin(TAU * 261.6 * t) + 0.28 * sin(TAU * 523.2 * t) + 0.16 * sin(TAU * 784.8 * t)) * exp(-t * 1.15)
			"war_drum":
				# Deep booming hide war-drum double cadence
				var hit1 := exp(-t * 5.2) * sin(TAU * (88.0 - 18.0 * minf(t, 0.4)) * t)
				var t2 := maxf(0.0, t - 0.42)
				var hit2 := (1.0 if t >= 0.42 else 0.0) * exp(-t2 * 4.8) * sin(TAU * (84.0 - 16.0 * minf(t2, 0.4)) * t2)
				s = 0.48 * (hit1 + 0.85 * hit2) + 0.08 * noise * exp(-t * 8.0)
			"ropewalk":
				# Rhythmic geared twister-jack click-whirr
				var cl := 1.0 if fmod(t * 13.0, 1.0) < 0.16 else 0.0
				s = (0.28 * cl * sin(TAU * 940.0 * t) + 0.16 * noise) * sin(PI * minf(t / dur, 1.0))
			"ice_saw":
				# Crisp steel saw-rasp biting cold glacier-blue ice
				var st := 0.5 + 0.5 * sin(TAU * 3.4 * t)
				s = (0.34 * noise * st + 0.14 * sin(TAU * 1420.0 * t) * st) * sin(PI * minf(t / dur, 1.0))
			"anvil":
				# Heavy salvaged mine-rail anvil ring
				s = (0.38 * sin(TAU * 1180.0 * t) + 0.26 * sin(TAU * 1760.0 * t) + 0.18 * sin(TAU * 2340.0 * t)) * exp(-t * 2.8)
			"copper":
				# Bright Traveller coppersmith hammer taps
				var tap := exp(-fmod(t, 0.28) * 18.0)
				s = tap * (0.34 * sin(TAU * 1480.0 * t) + 0.22 * sin(TAU * 2220.0 * t))
			"weigh_beam":
				# Iron chain & weigh-pan clank
				s = (0.32 * sin(TAU * 620.0 * t) + 0.24 * sin(TAU * 1080.0 * t) + 0.18 * noise) * exp(-t * 4.2)
			"hooves":
				# Cob trotting hooves drumming Fairfell turf
				var beat := exp(-fmod(t, 0.22) * 24.0)
				s = beat * (0.36 * noise + 0.28 * sin(TAU * 112.0 * t))
			"pour":
				s = (0.26 * noise + 0.16 * sin(TAU * (310.0 + 170.0 * t) * t)) * sin(PI * minf(t / dur, 1.0))
			"coin":
				s = (0.40 * sin(TAU * 2560.0 * t) + 0.24 * sin(TAU * 3840.0 * t)) * exp(-t * 6.5)
			"slate":
				s = (0.30 * noise + 0.24 * sin(TAU * 420.0 * t)) * exp(-t * 9.0)
			_:
				s = (0.28 * sin(TAU * 240.0 * t) + 0.16 * noise) * env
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
