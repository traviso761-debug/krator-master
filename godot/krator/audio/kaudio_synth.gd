# KAudioSynth: stand-ins for clips that are not on this machine, for the few families noise can stand for honestly: wind,
# rain, a fire's crackle, thunder, and a footstep per surface. Rendered once into an AudioStreamWAV (as the monastery's
# bell and the stations' chimes are: oidong/ov_monastery_audio.gd) and cached; seeded, so a run sounds the same twice.
# Anything else (voices, crowds, beasts, music) has no stand-in and stays silent.
#   KAudioSynth.FAMILIES                         what can be made
#   KAudioSynth.stream(family, variant := 0)     -> AudioStreamWAV, or null for a family that cannot be made
#   KAudioSynth.is_loop(family)
extends RefCounted

const RATE := 22050
const FAMILIES := ["wind", "rain", "fire", "thunder", "step.stone", "step.wood", "step.sand", "step.snow", "step.dirt"]
const LOOPS := ["wind", "rain", "fire"]
## a step per surface: [seconds, low-pass 0..1 (1 is open), thump Hz, thump share, grain (0 smooth .. 1 crunch)]
const STEP := {
	"stone": [0.11, 0.75, 150.0, 0.35, 0.0],
	"wood": [0.16, 0.35, 190.0, 0.7, 0.0],
	"sand": [0.22, 0.5, 90.0, 0.15, 0.35],
	"snow": [0.24, 0.6, 80.0, 0.1, 0.85],
	"dirt": [0.15, 0.22, 110.0, 0.5, 0.1],
}

static var _cache := {}


static func is_loop(family: String) -> bool:
	return LOOPS.has(family)


static func can_make(family: String) -> bool:
	return FAMILIES.has(family)


static func stream(family: String, variant: int = 0) -> AudioStreamWAV:
	if not FAMILIES.has(family):
		return null
	var key := "%s#%d" % [family, variant]
	if _cache.has(key):
		return _cache[key]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(key)
	var s: PackedFloat32Array
	match family:
		"wind":
			s = _wind(rng)
		"rain":
			s = _rain(rng)
		"fire":
			s = _fire(rng)
		"thunder":
			s = _thunder(rng)
		_:
			s = _step(rng, STEP[family.get_slice(".", 1)])
	var loop := is_loop(family)
	if loop:
		s = _seam(s, int(0.4 * RATE))
	var w := _wav(s, loop)
	_cache[key] = w
	return w


static func _wav(samples: PackedFloat32Array, loop: bool) -> AudioStreamWAV:
	var pcm := PackedByteArray()
	pcm.resize(samples.size() * 2)
	for i in samples.size():
		pcm.encode_s16(i * 2, clampi(int(samples[i] * 32767.0), -32768, 32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = pcm
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = samples.size()
	return wav


## the tail faded into the head, so a loop has no click (the last n samples are dropped)
static func _seam(s: PackedFloat32Array, n: int) -> PackedFloat32Array:
	var m := s.size() - n
	if m <= n:
		return s
	for i in n:
		var f := float(i) / float(n)
		s[i] = s[i] * f + s[m + i] * (1.0 - f)
	s.resize(m)
	return s


static func _norm(s: PackedFloat32Array, peak: float) -> PackedFloat32Array:
	var mx := 0.0001
	for i in s.size():
		mx = maxf(mx, absf(s[i]))
	var k := peak / mx
	for i in s.size():
		s[i] *= k
	return s


## air moving: low-passed noise whose brightness and loudness swell slowly (two gusts a loop)
static func _wind(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(6.4 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	var ph := rng.randf() * TAU
	for i in n:
		var t := float(i) / float(RATE)
		var gust := 0.55 + 0.3 * sin(TAU * t / 3.0 + ph) + 0.15 * sin(TAU * t / 1.0 + ph * 2.0)
		var a := 0.015 + 0.05 * gust
		lp += (rng.randf_range(-1.0, 1.0) - lp) * a
		lp2 += (lp - lp2) * 0.25
		s[i] = lp2 * (0.5 + 0.5 * gust)
	return _norm(s, 0.6)


## rain: a bright hiss with single drops on top
static func _rain(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(4.4 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var prev := 0.0
	var lp := 0.0
	var drop := 0.0
	for i in n:
		var w := rng.randf_range(-1.0, 1.0)
		var hp := w - prev
		prev = w
		lp += (hp - lp) * 0.6
		if rng.randf() < 0.004:
			drop = rng.randf_range(0.4, 1.0)
		drop *= 0.985
		s[i] = lp * 0.45 + rng.randf_range(-1.0, 1.0) * drop * 0.35
	return _norm(s, 0.55)


## a fire: a low roar and dry cracks
static func _fire(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(5.4 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var crack := 0.0
	for i in n:
		lp += (rng.randf_range(-1.0, 1.0) - lp) * 0.02
		if rng.randf() < 0.0009:
			crack = rng.randf_range(0.3, 1.0)
		crack *= 0.955
		s[i] = lp * 2.2 + rng.randf_range(-1.0, 1.0) * crack * 0.7
	return _norm(s, 0.6)


## thunder: a crack, then a rumble rolling off in a few swells
static func _thunder(rng: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(5.5 * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var lp2 := 0.0
	var b1 := rng.randf_range(0.7, 1.3)
	var b2 := rng.randf_range(1.8, 2.6)
	for i in n:
		var t := float(i) / float(RATE)
		var env := minf(1.0, t * 60.0) * exp(-t * 0.9)
		env += 0.5 * exp(-pow((t - b1) * 2.6, 2.0)) + 0.3 * exp(-pow((t - b2) * 2.0, 2.0))
		env *= clampf((5.5 - t) * 2.0, 0.0, 1.0)
		var a := 0.02 + 0.3 * exp(-t * 9.0)
		lp += (rng.randf_range(-1.0, 1.0) - lp) * a
		lp2 += (lp - lp2) * 0.35
		s[i] = lp2 * env
	return _norm(s, 0.85)


static func _step(rng: RandomNumberGenerator, p: Array) -> PackedFloat32Array:
	var n := int(float(p[0]) * RATE)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp := 0.0
	var grain := 1.0
	var hz := float(p[2]) * rng.randf_range(0.9, 1.12)
	for i in n:
		var t := float(i) / float(RATE)
		var u := t / float(p[0])
		var env := minf(1.0, t * 900.0) * pow(1.0 - u, 2.2)
		if float(p[4]) > 0.0 and i % 40 == 0:
			grain = 1.0 - float(p[4]) * rng.randf()
		lp += (rng.randf_range(-1.0, 1.0) - lp) * float(p[1])
		var thump := sin(TAU * hz * t) * exp(-t * 55.0)
		s[i] = (lp * grain * (1.0 - float(p[3])) + thump * float(p[3])) * env
	return _norm(s, 0.7)
