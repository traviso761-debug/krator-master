extends Node
## SYNTHESIZED AUDIO ENGINE FOR DALAB TRADE MISSION & BIO-HUB (2026-12-30):
## Procedural highland wind, biogel fermentation bubbles, sulfur valve hiss,
## grafting vat hydraulic hum, hormone-ration brass bell, Giant heavy tread,
## God-Terminal magnetic tape-reel relay chime, scales clink, and stone scrape.

const RATE := 22050
var _cache := {}
var _pool: Array[AudioStreamPlayer3D] = []
var _idx := 0


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 65.0
		p.unit_size = 6.0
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
	var dur := 0.9
	match kind:
		"graft", "terminal": dur = 2.0
		"valve", "steam": dur = 1.6
		"bell", "coin": dur = 1.1
		"giant_step", "stone": dur = 1.2
		"bubble": dur = 1.5
		_: dur = 0.85
	var n := int(dur * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var seed_v: int = kind.hash() & 0x7fffffff
	for i in n:
		var t := float(i) / float(RATE)
		var env := exp(-t * 2.6)
		var s := 0.0
		seed_v = int((seed_v * 1103515245 + 12345) & 0x7fffffff)
		var noise := (float(seed_v % 2000) / 1000.0) - 1.0
		match kind:
			"graft":
				# Deep medical harmonic hum + slow pneumatic exhale
				s = (0.45 * sin(TAU * 110.0 * t) + 0.25 * sin(TAU * 220.5 * t) + 0.14 * sin(TAU * 330.0 * t)) * sin(PI * minf(t / dur, 1.0)) + 0.08 * noise * exp(-t * 1.4)
			"terminal":
				# Crisp pre-Cataclysm tape-reel ticks + dual-tone cold optical chime
				var tick := 1.0 if int(t * 24.0) % 2 == 0 and fmod(t * 24.0, 1.0) < 0.18 else 0.0
				var chime := sin(TAU * 880.0 * t) * exp(-maxf(t - 0.55, 0.0) * 3.8) * (1.0 if t > 0.55 else 0.0)
				var chime2 := sin(TAU * 1318.5 * t) * exp(-maxf(t - 0.78, 0.0) * 3.4) * (1.0 if t > 0.78 else 0.0)
				s = 0.22 * tick * noise + 0.36 * chime + 0.28 * chime2
			"bell":
				# Sharp small brass hormone-ration bell
				s = (0.50 * sin(TAU * 1180.0 * t) + 0.28 * sin(TAU * 2375.0 * t) + 0.14 * sin(TAU * 3510.0 * t)) * exp(-t * 4.2)
			"valve", "steam":
				# Pressurized sulfur-steam hiss + brass wheel clunk
				var clunk := 0.35 * sin(TAU * 185.0 * t) * exp(-t * 18.0)
				s = clunk + 0.32 * noise * sin(PI * minf(t / dur, 1.0))
			"bubble":
				var f := 140.0 + 190.0 * fmod(t * 4.5, 1.0)
				s = 0.38 * sin(TAU * f * t) * exp(-t * 1.8) + 0.12 * noise * env
			"giant_step", "stone":
				s = (0.62 * sin(TAU * 52.0 * t) + 0.24 * noise) * exp(-t * 5.2)
			"coin":
				s = (0.42 * sin(TAU * 2640.0 * t) + 0.25 * sin(TAU * 3960.0 * t)) * exp(-t * 6.5)
			_:
				s = (0.35 * sin(TAU * 320.0 * t) + 0.18 * noise) * env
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
