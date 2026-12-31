extends Node
## SYNTHESIZED AUDIO ENGINE FOR SEKRIḌ CRIMSON MONASTERY & VICTORY SHRINE (2026-12-30):
## Procedural shutter-clack of the rooftop Speculum Heliographs, bronze belfry watch-bell,
## deep bass monastic long-horn & Great Victory Prayer Wheel rumble, Shang-bronze bianzhong chime,
## Deviser brass acoustic horn resonance, butter-tea pour, and chilled rainwater cistern ripple.

const RATE := 22050
var _cache := {}
var _pool: Array[AudioStreamPlayer3D] = []
var _idx := 0


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer3D.new()
		p.max_distance = 75.0
		p.unit_size = 7.5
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
	var dur := 1.2
	match kind:
		"longhorn", "acoustic_horn": dur = 2.4
		"heliograph", "belfry_bell": dur = 1.8
		"wheel", "chime": dur = 1.6
		"water", "pour", "polish": dur = 1.2
		_: dur = 1.0
	var n := int(dur * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var seed_v: int = kind.hash() & 0x7fffffff
	for i in n:
		var t := float(i) / float(RATE)
		var env := exp(-t * 2.2)
		var s := 0.0
		seed_v = int((seed_v * 1103515245 + 12345) & 0x7fffffff)
		var noise := (float(seed_v % 2000) / 1000.0) - 1.0
		match kind:
			"heliograph":
				# Brisk metallic 3-pulse speculum shutter-clack + high watch-bell ring
				var pulse := 1.0 if (t < 0.14 or (t > 0.28 and t < 0.42) or (t > 0.56 and t < 0.72)) else 0.0
				s = 0.34 * pulse * (sin(TAU * 1640.0 * t) + 0.35 * noise) * exp(-fmod(t, 0.28) * 14.0) \
					+ 0.30 * sin(TAU * 880.0 * t) * exp(-maxf(t - 0.72, 0.0) * 3.0)
			"belfry_bell":
				# Deep resonant bronze watch-bell (293.7 + 587.3 + 880 Hz)
				s = (0.42 * sin(TAU * 293.66 * t) + 0.28 * sin(TAU * 587.33 * t) + 0.16 * sin(TAU * 880.0 * t)) * exp(-t * 1.4)
			"longhorn":
				# Deep crimson Dukhang bass long-horn & throat-chant harmonic drone (110 + 165 + 220 Hz)
				var swell := sin(PI * minf(t / dur, 1.0))
				s = (0.40 * sin(TAU * 110.0 * t) + 0.28 * sin(TAU * 165.0 * t) + 0.20 * sin(TAU * 220.0 * t) + 0.08 * sin(TAU * 330.0 * t)) * swell
			"acoustic_horn":
				# Rare Deviser 800 BP bronze-and-brass resonant sweep unlocking the crypt light-chute!
				var swell := sin(PI * minf(t / dur, 1.0))
				var f0 := 261.63 + 45.0 * sin(TAU * 1.2 * t)
				s = (0.36 * sin(TAU * f0 * t) + 0.28 * sin(TAU * 392.0 * t) + 0.22 * sin(TAU * 523.25 * t)) * swell
			"wheel":
				# Heavy oiled bronze spindle turning + wooden clerestory louver creak
				var clack := 1.0 if fmod(t * 9.0, 1.0) < 0.18 else 0.0
				s = 0.28 * clack * (sin(TAU * 480.0 * t) + 0.4 * noise) * exp(-t * 1.1) + 0.24 * sin(TAU * 196.0 * t) * exp(-t * 1.8)
			"chime":
				# Authentic Shang-bronze bianzhong twin-tone ritual bell chime
				s = (0.40 * sin(TAU * 440.0 * t) + 0.30 * sin(TAU * 554.37 * t) + 0.18 * sin(TAU * 880.0 * t)) * exp(-t * 1.7)
			"polish":
				# Rhythmic rouge-wheel speculum burnishing hiss + bright metallic ping
				s = 0.22 * noise * (0.5 + 0.5 * sin(TAU * 6.0 * t)) * exp(-t * 1.5) + 0.26 * sin(TAU * 1320.0 * t) * exp(-maxf(t - 0.55, 0.0) * 5.0)
			"water", "pour":
				s = 0.24 * noise * sin(PI * minf(t / dur, 1.0)) + 0.18 * sin(TAU * (310.0 + 160.0 * t) * t) * env
			"coin":
				s = (0.40 * sin(TAU * 2480.0 * t) + 0.26 * sin(TAU * 3720.0 * t)) * exp(-t * 6.2)
			_:
				s = (0.30 * sin(TAU * 260.0 * t) + 0.14 * noise) * env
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
