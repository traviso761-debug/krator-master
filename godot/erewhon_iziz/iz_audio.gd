extends Node
## SYNTHESIZED AUDIO ENGINE FOR EREWHON IZIZ EMBASSY & TRADE MISSION:
## Procedural 50-cycle transformer hum, Catulus servo tick-whir, silver/gold qud & Talent scale clink,
## Ancient-radio carrier crackle, Art Deco fan-screen latch click, electric breaker throw,
## halyard bell, solar taper flame, and subterranean iron vault weigh-cage chain.

const RATE := 22050
var _cache := {}
var _pool: Array[AudioStreamPlayer3D] = []
var _idx := 0


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 75.0
		p.unit_size = 6.5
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
		"servo", "radio": dur = 1.6
		"breaker", "vault": dur = 1.3
		"scale", "coin", "latch": dur = 0.9
		_: dur = 1.0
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
			"servo":
				var tick := 1.0 if fmod(t * 9.0, 1.0) < 0.22 else 0.0
				s = (0.32 * sin(TAU * (420.0 + 180.0 * sin(TAU * 3.0 * t)) * t) + 0.24 * tick * sin(TAU * 1320.0 * t)) * exp(-t * 0.9)
			"radio":
				var carrier := 0.28 * sin(TAU * (860.0 + 60.0 * sin(TAU * 5.0 * t)) * t)
				s = (carrier + 0.22 * noise * (0.4 + 0.6 * sin(TAU * 11.0 * t))) * exp(-t * 0.8)
			"breaker":
				var clunk := (0.55 * sin(TAU * 95.0 * t) + 0.30 * noise) * exp(-t * 10.0)
				var hum := 0.22 * sin(TAU * 100.0 * t) * exp(-t * 1.1)
				s = clunk + hum
			"scale", "coin":
				s = (0.46 * sin(TAU * 2520.0 * t) + 0.28 * sin(TAU * 3780.0 * t)) * exp(-t * 5.6)
			"latch":
				var c1 := 1.0 if fmod(t * 12.0, 1.0) < 0.18 else 0.0
				s = 0.36 * c1 * (sin(TAU * 780.0 * t) + 0.30 * noise)
			"vault":
				var ch := 0.44 * sin(TAU * 142.0 * t) * exp(-fmod(t, 0.26) * 13.0)
				s = ch + 0.20 * noise * exp(-t * 2.2)
			_:
				s = (0.36 * sin(TAU * 340.0 * t) + 0.14 * noise) * env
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
