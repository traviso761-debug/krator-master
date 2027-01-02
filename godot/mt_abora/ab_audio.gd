extends Node
## SYNTHESIZED AUDIO ENGINE FOR THE SUMMIT OF MT. ABORA PILGRIMAGE SHRINE:
## Hammered cedar-and-brass 7-bridge dulcimer sustain echoing across the 640 m caldera,
## rock-cut brass Gīt prayer-wheel draft chime, alpine crest wind whistle, SE winch clack,
## simmering butter-tea pour, brass armillary ratchet, and crater-mirror honey-milk libation.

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
	var dur := 1.1
	match kind:
		"dulcimer", "dulcimer_eighth": dur = 2.6
		"cyan_pass", "shadow_pass": dur = 2.2
		"wheels", "armillary": dur = 1.5
		"hoist", "libation": dur = 1.4
		"pour", "coin", "chime": dur = 1.0
		_: dur = 0.9
	var n := int(dur * RATE)
	var data := PackedByteArray()
	data.resize(n * 2)
	var seed_v: int = kind.hash() & 0x7fffffff
	for i in n:
		var t := float(i) / float(RATE)
		var env := exp(-t * 2.1)
		var s := 0.0
		seed_v = int((seed_v * 1103515245 + 12345) & 0x7fffffff)
		var noise := (float(seed_v % 2000) / 1000.0) - 1.0
		match kind:
			"dulcimer":
				# 7-bridge hammered dulcimer arpeggio (D4-A4-B4-D5-E5-F#5-A5) with open caldera echo!
				var env1 := exp(-t * 1.4)
				var env2 := exp(-maxf(t - 0.18, 0.0) * 1.5) if t > 0.18 else 0.0
				s = 0.30 * (sin(TAU * 293.66 * t) + 0.45 * sin(TAU * 587.33 * t)) * env1 \
				  + 0.26 * (sin(TAU * 440.0 * t) + 0.40 * sin(TAU * 659.25 * t)) * env2
			"dulcimer_eighth":
				# Resolved 8th-peg antiphonal harmonic chord (pure silver octave + fifth!)
				var swell := sin(PI * minf(t / dur, 1.0))
				s = (0.32 * sin(TAU * 293.66 * t) + 0.28 * sin(TAU * 440.0 * t) + 0.24 * sin(TAU * 587.33 * t) + 0.18 * sin(TAU * 880.0 * t)) * swell
			"cyan_pass":
				var swell := sin(PI * minf(t / dur, 1.0))
				s = (0.34 * sin(TAU * 246.94 * t) + 0.28 * sin(TAU * 369.99 * t) + 0.22 * sin(TAU * 493.88 * t)) * swell
			"shadow_pass":
				var swell := sin(PI * minf(t / dur, 1.0))
				s = (0.36 * sin(TAU * 164.81 * t) + 0.28 * sin(TAU * 246.94 * t) + 0.22 * sin(TAU * 311.13 * t)) * swell
			"wheels":
				var tap := 1.0 if fmod(t * 13.0, 1.0) < 0.16 else 0.0
				s = 0.24 * tap * (sin(TAU * 540.0 * t) + 0.35 * noise) * exp(-t * 1.3) + 0.28 * sin(TAU * 880.0 * t) * exp(-t * 2.8)
			"armillary":
				var click := 1.0 if fmod(t * 16.0, 1.0) < 0.14 else 0.0
				s = 0.25 * click * sin(TAU * 1320.0 * t) * exp(-t * 2.0) + 0.30 * sin(TAU * 987.77 * t) * exp(-maxf(t - 0.3, 0.0) * 3.0)
			"hoist":
				var clack := 1.0 if fmod(t * 8.0, 1.0) < 0.18 else 0.0
				s = 0.34 * clack * sin(TAU * 190.0 * t) * exp(-t * 1.4) + 0.14 * noise * env
			"libation", "pour":
				s = 0.24 * noise * sin(PI * minf(t / dur, 1.0)) + 0.20 * sin(TAU * (340.0 + 160.0 * t) * t) * env
			"chime":
				s = (0.40 * sin(TAU * 587.33 * t) + 0.26 * sin(TAU * 880.0 * t)) * exp(-t * 1.8)
			"coin":
				s = (0.40 * sin(TAU * 2480.0 * t) + 0.24 * sin(TAU * 3720.0 * t)) * exp(-t * 6.0)
			_:
				s = (0.28 * sin(TAU * 260.0 * t) + 0.14 * noise) * env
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
