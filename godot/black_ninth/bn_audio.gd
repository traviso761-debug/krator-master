extends "res://sanctum/sn_audio.gd"
## THE SOUND OF THE BLACK NINTH, on the Sanctum's machinery (sn_audio.gd): no recording, every sound made here by a worker while one walks up the stair.
## The rule of the house holds for the ear as well: one thing to a room. The gorge has wind and wet flags; the temple a wheel that wants oil, and nine throats
## on one note; the way of the masks almost nothing; the ninth mask water; the sleepers one breath for twelve men, which stops when it hears one; the white
## room a tone one takes for one's own ears. What is under everything (the hum of the Guest) is there from the vats down, and in the sleepers' room.

const BnPlan := preload("res://black_ninth/bn_plan.gd")

## (how long and how much comes back is the plan's own `rev`) [damping, predelay ms], {bed: dB}, the floor
const ROOMS_9 := {
	"gorge": [[0.78, 60.0], {"blow": -12.0, "flags": -23.0}, "stone"],
	"court": [[0.70, 45.0], {"blow": -19.0, "flags": -22.0, "murmur": -21.0, "mules": -29.0}, "stone"],
	"temple": [[0.30, 70.0], {"turning": -17.0, "chant": -23.0, "air": -24.0}, "stone"],
	"kora": [[0.42, 40.0], {"air": -21.0, "turning": -34.0, "chant": -35.0}, "stone"],
	"mouth": [[0.22, 80.0], {"drip": -17.0, "stream": -22.0, "air": -23.0}, "stone"],
	"under": [[0.30, 60.0], {"drip": -20.0, "air": -22.0, "hum9": -31.0}, "stone"],
	"deep": [[0.20, 95.0], {"hum9": -13.0, "drip": -30.0}, "stone"],
	"quarters": [[0.62, 25.0], {"sleep.own": -25.0, "murmur": -27.0, "air": -28.0}, "wood"],
	"dojo": [[0.45, 35.0], {"drums": -21.0, "air": -26.0}, "wood"],
	"course": [[0.52, 45.0], {"blow": -16.0, "flags": -30.0, "creak": -22.0}, "wood"],
	"s2": [[0.70, 20.0], {"pens": -23.0, "air": -29.0}, "wood"],
	"s3": [[0.60, 22.0], {"coins": -23.0, "air": -29.0}, "wood"],
	"s4": [[0.70, 25.0], {"drip": -27.0, "herbs": -27.0, "air": -30.0}, "wood"],
	"s5": [[0.82, 20.0], {"coats": -26.0, "air": -31.0}, "wood"],
	"s6": [[0.50, 30.0], {"sleep": -14.0, "creak": -34.0, "hum9": -33.0}, "wood"],
	"s7": [[0.52, 35.0], {"blow": -24.0, "voices": -18.0}, "wood"],
	"s8": [[0.36, 30.0], {"white": -33.0}, "stone"],
	"s9": [[0.72, 20.0], {"blow": -25.0, "sand": -29.0}, "wood"],
	"shell": [[0.90, 20.0], {"blow": -11.0, "flags": -26.0}, "stone"],
}
const BEDS_9 := ["air", "blow", "murmur", "stream", "flags", "mules", "turning", "chant", "drip", "hum9", "sleep", "sleep.own", "drums", "creak", "pens", "coins", "herbs", "coats", "voices", "white", "sand"]
const CUES_9 := ["step.stone.0", "step.stone.1", "step.stone.2", "step.soft.0", "step.soft.1", "step.wood.0", "step.wood.1", "step.gravel.0", "step.gravel.1", "cloth", "paper", "wood", "take", "chime",
	"door", "gate", "latch", "chain", "slab", "coin", "drum", "horn", "wheel", "clack", "splash", "ladder", "rope", "water", "glass", "tick", "sing", "bell", "gong", "die", "steam", "churn", "beam", "laugh",
	"laugh.sleep", "bowl", "wind", "hiss", "deep.hum", "deep.stop", "deep.hold", "deep.nearer", "deep.push", "deep.set", "deep.thread", "deep.catch", "deep.gone"]


func _init() -> void:
	its_rooms = ROOMS_9
	its_beds = BEDS_9
	its_cues = CUES_9
	its_plan = BnPlan


## what a bed does besides being there
func level(n: String, to: float) -> float:
	if to < -79.0:
		return to
	match n:
		"turning":      # it stands while somebody holds its chain, and the pen stops with it
			var st: Dictionary = _meta("temple", "wheel", {})
			return to if st.is_empty() else lerpf(-60.0, to, clampf(float(st.get("v", 1.0)) * 2.5, 0.0, 1.0))
		"sleep":      # twelve breathe as one. When they hear a step they stop; when the Guest has gone each breathes for himself (`sleep.own` comes up in its place)
			if float(_meta("s6", "wake", 0.0)) >= 3.0 or bool(host.call("has", "guest.gone")):
				return -80.0
		"sleep.own":
			return to
		"hum9":      # nothing hums any more
			if bool(host.call("has", "guest.gone")):
				return -80.0
		"murmur", "chant", "pens", "coins", "voices", "drums":
			if bool(host.call("has", "stood.all")) and n == "chant":
				return to + 3.0
	return to


func enter(id: String) -> void:
	super.enter(id)
	if id == "s6" and host != null and bool(host.call("has", "guest.gone")):
		_want["sleep.own"] = -18.0


func _meta(zone: String, name_: String, d: Variant) -> Variant:
	var zs: Dictionary = host.get("zones")
	return (zs[zone] as Node).get_meta(name_, d) if zs.has(zone) else d


# ================================================================================================================ the making of it
func made(n: String) -> AudioStreamWAV:
	return make_9(n)


## (static: the test and the tools listen to it without a house)
static func make_9(n: String) -> AudioStreamWAV:
	var g := RandomNumberGenerator.new()
	g.seed = hash("black ninth " + n)
	match n:
		# ---- beds
		"blow": return _wav(_wind(g), LOW, true)
		"stream": return _wav(_water(g), RATE, true)
		"flags": return _wav(_flags(g), LOW, true)
		"mules": return _wav(_mules(g), RATE, true)
		"turning": return _wav(_turning(g), LOW, true)
		"chant": return _wav(_chant(g), LOW, true)
		"drip": return _wav(_drip(g), RATE, true)
		"hum9": return _wav(_hum9(), LOW, true)
		"sleep": return _wav(_sleep(g, true), LOW, true)
		"sleep.own": return _wav(_sleep(g, false), LOW, true)
		"drums": return _wav(_heart(g), LOW, true)
		"creak": return _wav(_creak(g), LOW, true)
		"pens": return _wav(_pens(g), RATE, true)
		"coins": return _wav(_coins(g), RATE, true)
		"herbs": return _wav(_rustle(g, 2100.0, 0.55), LOW, true)
		"coats": return _wav(_rustle(g, 900.0, 0.8), LOW, true)
		"voices": return _wav(_voices(g), LOW, true)
		"white": return _wav(_white(), RATE, true)
		"sand": return _wav(_sand(g), LOW, true)
		# ---- cues
		"door": return _wav(_leaf(g, 0.75, 118.0, 0.45), RATE)
		"gate": return _wav(_leaf(g, 1.9, 58.0, 1.0), RATE)
		"latch": return _wav(_hits(g, 0.42, [[0.0, 1710.0, 0.5, 0.012], [0.0, 540.0, 0.6, 0.02], [0.085, 610.0, 0.8, 0.03], [0.085, 2240.0, 0.4, 0.016], [0.088, 190.0, 0.6, 0.03]], 3400.0, 0.10), RATE)
		"chain": return _wav(_chain(g), RATE)
		"slab": return _wav(_slab(g), RATE)
		"coin": return _wav(_hits(g, 0.9, [[0.0, 3120.0, 0.9, 0.09], [0.0, 5210.0, 0.6, 0.07], [0.0, 7430.0, 0.35, 0.05], [0.11, 3190.0, 0.5, 0.08], [0.11, 5320.0, 0.4, 0.06], [0.19, 3150.0, 0.28, 0.07], [0.245, 3170.0, 0.16, 0.06]], 6000.0, 0.02), RATE)
		"drum": return _wav(_drum(g), RATE)
		"horn": return _wav(_horn(g), RATE)
		"wheel": return _wav(_wheels(g), RATE)
		"clack": return _wav(_hits(g, 0.30, [[0.0, 830.0, 1.0, 0.016], [0.0, 1340.0, 0.7, 0.011], [0.0, 2470.0, 0.3, 0.006], [0.0, 240.0, 0.4, 0.02]], 3000.0, 0.12), RATE)
		"tick": return _wav(_hits(g, 0.10, [[0.0, 1950.0, 0.7, 0.006], [0.0, 3300.0, 0.4, 0.004]], 5000.0, 0.10), RATE)
		"splash": return _wav(_splash(g), RATE)
		"ladder": return _wav(_ladder(g), RATE)
		"rope": return _wav(_rope(g), RATE)
		"water": return _wav(_pour(g), RATE)
		"glass": return _wav(_struck([[932.0, 1.0, 1.0], [2110.0, 0.6, 0.7], [3390.0, 0.35, 0.45], [5020.0, 0.2, 0.3]], 1.6, 0.2), RATE)
		"sing": return _wav(_nightingale(g), RATE)
		"bell": return _wav(_struck([[738.0, 1.0, 1.7], [881.0, 0.55, 1.4], [1770.0, 0.6, 0.9], [2620.0, 0.3, 0.5], [4010.0, 0.15, 0.3]], 2.4, 0.1), RATE)
		"gong": return _wav(_gong(g), RATE)
		"bowl": return _wav(_struck([[263.0, 1.0, 5.0], [264.1, 0.8, 5.0], [721.0, 0.5, 3.4], [723.2, 0.4, 3.4], [1391.0, 0.22, 1.8], [2263.0, 0.1, 0.9]], 4.4, 1.0), RATE)
		"die": return _wav(_dice(g), RATE)
		"steam": return _wav(_hiss(g, 2.6, 1.0), RATE)
		"churn": return _wav(_churn(g), RATE)
		"beam": return _wav(_beam(g), RATE)
		"laugh": return _wav(_laugh(g, 104.0, 6, 0.0), LOW)
		"laugh.sleep": return _wav(_laugh(g, 88.0, 4, 0.7), LOW)
		"wind": return _wav(_gust(g), LOW)
		# ---- the Guest
		"deep.hum": return _wav(_swell(1.0, 3.2, 1.0), LOW)
		"deep.stop": return _wav(_swell(0.35, 1.2, 0.72), LOW)
		"deep.nearer": return _wav(_swell(1.0, 2.6, 1.32), LOW)
		"deep.hold": return _wav(_hold(g), LOW)
		"deep.push": return _wav(_push(g), LOW)
		"deep.set": return _wav(_struck([[1567.0, 0.8, 2.6], [2093.0, 0.6, 2.2], [523.0, 0.5, 3.6], [65.4, 1.0, 4.0], [98.0, 0.7, 4.0]], 4.6, 0.6), RATE)
		"deep.thread": return _wav(_thread(g), RATE)
		"deep.catch": return _wav(_catch(g), RATE)
		"deep.gone": return _wav(_gone_away(g), RATE)
	return make(n)


## struck things: [when, Hz, how loud, how long]; and a breath of noise at each stroke
static func _hits(g: RandomNumberGenerator, sec: float, q: Array, hz: float, air: float) -> PackedFloat32Array:
	var s := _buf(sec, RATE)
	var n := _noise(g, s.size(), RATE, hz, 300.0)
	var last := -1.0
	for h: Array in q:
		_add(s, int(float(h[0]) * RATE), float(h[1]) * g.randf_range(0.99, 1.01), h[2], h[3], RATE)
		if float(h[0]) > last:
			last = h[0]
			var a := int(last * RATE)
			for i in mini(int(0.03 * RATE), s.size() - a):
				s[a + i] += n[a + i] * air * 6.0 * exp(-float(i) / (0.006 * RATE))
	return s


## a leaf of wood on iron pins: it complains, and it lands
static func _leaf(g: RandomNumberGenerator, sec: float, hz: float, weight: float) -> PackedFloat32Array:
	var tail := 0.5 + 0.4 * weight
	var s := _buf(sec + tail, RATE)
	var ph := 0.0
	var air := _noise(g, s.size(), RATE, 420.0, 80.0)
	for i in s.size():
		var t := float(i) / RATE
		var e := smoothstep(0.0, 0.12, t) * smoothstep(sec, sec - 0.18, t)
		if e <= 0.0:
			continue
		# (stick and slip: a saw whose pitch wanders)
		ph += (hz * 2.1 + hz * 1.3 * sin(TAU * t * 1.1 / sec) + hz * 0.4 * sin(TAU * t * 5.3)) / RATE
		var saw := fposmod(ph, 1.0) * 2.0 - 1.0
		var grip := maxf(0.0, sin(TAU * t * 2.7 / sec + 0.6))
		s[i] = air[i] * e * 1.1 + saw * saw * saw * 0.16 * e * grip
	var at := int(sec * RATE)
	_add(s, at, hz, 0.9 * weight + 0.25, 0.05 + 0.06 * weight, RATE, -60.0)
	_add(s, at, hz * 3.3, 0.30, 0.03, RATE)
	_add(s, at + int(0.02 * RATE), hz * 7.1, 0.10, 0.012, RATE)
	return s


static func _chain(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _buf(1.5, RATE)
	var t := 0.0
	for q in 22:
		t += g.randf_range(0.02, 0.085)
		var at := int(t * RATE)
		if at >= s.size() - 200:
			break
		var a := g.randf_range(0.2, 0.9) * (1.0 - 0.6 * t / 1.5)
		var f := g.randf_range(1150.0, 1900.0)
		_add(s, at, f, a, g.randf_range(0.02, 0.06), RATE)
		_add(s, at, f * 2.71, a * 0.6, 0.025, RATE)
		_add(s, at, f * 4.32, a * 0.3, 0.012, RATE)
	return s


## stone on stone, and the end of it
static func _slab(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _buf(2.3, RATE)
	var a := _noise(g, s.size(), RATE, 340.0, 50.0)
	var b := _noise(g, s.size(), RATE, 2600.0, 700.0)
	for i in s.size():
		var t := float(i) / RATE
		var e := smoothstep(0.0, 0.10, t) * smoothstep(1.30, 1.05, t)
		var grit := 0.6 + 0.4 * sin(TAU * 17.0 * t + 3.0 * sin(TAU * 2.3 * t))
		s[i] = (a[i] * 2.4 + b[i] * 0.35 * grit) * e * grit
	var at := int(1.24 * RATE)
	_add(s, at, 47.0, 1.0, 0.16, RATE, -12.0)
	_add(s, at, 96.0, 0.6, 0.07, RATE)
	_add(s, at, 310.0, 0.14, 0.03, RATE)
	return s


static func _drum(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _buf(1.9, RATE)
	var skin := _noise(g, s.size(), RATE, 1500.0, 200.0)
	var ph := 0.0
	for i in s.size():
		var t := float(i) / RATE
		ph += (58.0 + 46.0 * exp(-t / 0.035)) / RATE
		s[i] = sin(TAU * ph) * exp(-t / 0.42) + 0.35 * sin(TAU * ph * 1.59) * exp(-t / 0.20) + skin[i] * 1.5 * exp(-t / 0.012)
	return s


## a horn four metres long, out of doors: it comes up, it is not quite in tune with itself, and it falls off its note at the end
static func _horn(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _buf(4.4, RATE)
	var br := _noise(g, s.size(), RATE, 700.0, 90.0)
	var p1 := 0.0
	var p2 := 0.0
	for i in s.size():
		var t := float(i) / RATE
		var e := smoothstep(0.0, 0.55, t) * smoothstep(4.35, 3.55, t)
		var f := 61.0 * (0.93 + 0.07 * smoothstep(0.0, 0.5, t) - 0.10 * smoothstep(3.6, 4.35, t)) * (1.0 + 0.006 * sin(TAU * 4.6 * t))
		p1 += f / RATE
		p2 += f * 1.0065 / RATE
		var v := 0.0
		for h in 9:
			var a := [0.55, 1.0, 0.85, 0.62, 0.45, 0.30, 0.22, 0.14, 0.10][h] as float
			a *= 1.0 if h < 2 else smoothstep(0.1 * h, 0.1 * h + 0.6, t)
			v += a * (sin(TAU * p1 * (h + 1)) + 0.7 * sin(TAU * p2 * (h + 1) + h))
		s[i] = v * e * (0.9 + 0.1 * sin(TAU * 23.0 * t)) * 0.3 + br[i] * e * 0.7
	return s


## a row of prayer wheels set going: pawls that click, faster and then slower
static func _wheels(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _noise(g, int(3.4 * RATE), RATE, 190.0, 40.0)
	for i in s.size():
		var t := float(i) / RATE
		s[i] *= 1.0 * smoothstep(0.0, 0.3, t) * smoothstep(3.3, 1.6, t)
	var t := 0.05
	while t < 3.2:
		var v := 1.0 - 0.86 * smoothstep(0.5, 3.2, t)
		_add(s, int(t * RATE), g.randf_range(880.0, 1250.0), 0.32 * v + 0.05, 0.007, RATE)
		_add(s, int(t * RATE), g.randf_range(260.0, 330.0), 0.20 * v, 0.014, RATE)
		t += (0.036 + 0.15 * pow(t / 3.2, 2.0)) * g.randf_range(0.8, 1.25)
	return s


static func _splash(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _noise(g, int(1.7 * RATE), RATE, 2900.0, 250.0)
	for i in s.size():
		var t := float(i) / RATE
		s[i] *= 1.4 * minf(1.0, t * 60.0) * exp(-t / 0.16) + 0.25 * smoothstep(0.1, 0.25, t) * exp(-t / 0.35)
	_add(s, 0, 92.0, 0.9, 0.06, RATE, 160.0)
	for q in 70:
		var t := 0.12 + 1.3 * pow(g.randf(), 1.6)
		_add(s, int(t * RATE), g.randf_range(380.0, 1700.0), g.randf_range(0.02, 0.10) * (1.5 - t), g.randf_range(0.008, 0.03), RATE, g.randf_range(500.0, 8000.0))
	return s


static func _ladder(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _buf(1.9, RATE)
	for q in 4:
		var t := 0.10 + 0.42 * q + g.randf_range(-0.03, 0.03)
		_add(s, int(t * RATE), g.randf_range(150.0, 190.0), 0.8, 0.03, RATE, -120.0)
		_add(s, int(t * RATE), g.randf_range(480.0, 620.0), 0.25, 0.014, RATE)
		# and the pole takes the weight
		var f := g.randf_range(300.0, 420.0)
		var ph := 0.0
		for i in int(0.16 * RATE):
			var u := float(i) / (0.16 * RATE)
			var at := int((t + 0.09) * RATE) + i
			if at < s.size():
				ph += f * (1.0 + 0.35 * u) / RATE
				s[at] += (fposmod(ph, 1.0) * 2.0 - 1.0) * 0.07 * sin(PI * u)
	return s


## a rope that takes a weight
static func _rope(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _noise(g, int(1.5 * RATE), RATE, 1300.0, 250.0)
	var ph := 0.0
	var tk := 0.0
	for i in s.size():
		var t := float(i) / RATE
		ph += (24.0 + 30.0 * smoothstep(0.0, 1.0, t)) / RATE
		var c := fposmod(ph, 1.0)
		tk = tk * 0.94 + (1.0 if c < 0.012 else 0.0) * g.randf_range(-0.6, 0.6)
		s[i] = (s[i] * 0.45 * (0.3 + 0.7 * c) + tk) * smoothstep(0.0, 0.1, t) * smoothstep(1.45, 0.9, t)
	return s


## poured out of something into something
static func _pour(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _noise(g, int(1.9 * RATE), RATE, 2400.0, 500.0)
	for i in s.size():
		var t := float(i) / RATE
		s[i] *= 0.14 * smoothstep(0.0, 0.15, t) * smoothstep(1.7, 1.3, t)
	for q in 170:
		var t := 0.05 + 1.5 * g.randf()
		_add(s, int(t * RATE), (420.0 + 620.0 * t) * g.randf_range(0.8, 1.35), g.randf_range(0.03, 0.12), g.randf_range(0.008, 0.024), RATE, g.randf_range(0.0, 5000.0))
	return s


## the floor of the sixth storey: iron on iron under a board, like a small bird
static func _nightingale(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _buf(0.62, RATE)
	for q in 3:
		var t0 := [0.0, 0.17, 0.27][q] as float
		var f := [2350.0, 2720.0, 2480.0][q] as float
		var len := [0.13, 0.08, 0.16][q] as float
		var ph := 0.0
		for i in int(len * RATE):
			var u := float(i) / (len * RATE)
			ph += f * (1.0 + 0.22 * u - 0.10 * u * u + 0.012 * sin(TAU * 38.0 * u * len / 0.13)) / RATE
			s[int(t0 * RATE) + i] += (sin(TAU * ph) + 0.35 * sin(TAU * 2.0 * ph)) * pow(sin(PI * u), 0.7) * [0.8, 0.5, 0.7][q]
	_add(s, 0, 130.0, 0.35, 0.03, RATE)
	return s


static func _gong(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _buf(6.0, RATE)
	var parts: Array = []
	for q in 15:
		parts.append([92.0 * [1.0, 1.52, 2.03, 2.71, 3.34, 4.12, 4.9, 5.63, 6.4, 7.5, 8.7, 9.9, 11.6, 13.4, 15.8][q] * g.randf_range(0.99, 1.01), 1.0 / (1.0 + 0.30 * q), 2.4 / (1.0 + 0.18 * q), 0.03 * q])
	for i in s.size():
		var t := float(i) / RATE
		var v := 0.0
		for p: Array in parts:
			# (the high ones bloom after the stroke)
			v += float(p[1]) * sin(TAU * float(p[0]) * t) * exp(-t / float(p[2])) * smoothstep(0.0, 0.004 + float(p[3]), t)
		s[i] = v * smoothstep(6.0, 5.2, t)
	return s


static func _dice(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _buf(1.0, RATE)
	var t := 0.0
	for q in 11:
		var a := 1.0 - 0.07 * q
		_add(s, int(t * RATE), g.randf_range(1500.0, 2300.0), 0.5 * a, 0.007, RATE)
		_add(s, int(t * RATE), g.randf_range(300.0, 420.0), 0.35 * a, 0.015, RATE)
		t += g.randf_range(0.03, 0.10) * (1.0 + 0.05 * q)
	return s


## butter, tea and salt, in a tube, with a plunger
static func _churn(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _noise(g, int(1.6 * RATE), RATE, 900.0, 120.0)
	for i in s.size():
		var t := fposmod(float(i) / RATE, 0.78)
		s[i] *= 1.6 * sin(PI * clampf(t / 0.34, 0.0, 1.0)) * (0.7 + 0.3 * sin(TAU * 27.0 * t))
	for q in 2:
		_add(s, int((0.30 + 0.78 * q) * RATE), 84.0, 0.8, 0.05, RATE, 60.0)
		for b in 9:
			_add(s, int((0.34 + 0.78 * q + 0.03 * b) * RATE), g.randf_range(300.0, 700.0), 0.10, 0.014, RATE, 1500.0)
	return s


static func _beam(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _leaf(g, 1.5, 44.0, 1.0)
	var a := int(1.5 * RATE)
	var dust := _noise(g, s.size() - a, RATE, 1800.0, 300.0)
	for i in dust.size():
		s[a + i] += dust[i] * 0.6 * exp(-float(i) / (0.20 * RATE))
	return s


## one who has seen this happen before. breath: how much of it is only air
static func _laugh(g: RandomNumberGenerator, f0: float, n: int, breath: float) -> PackedFloat32Array:
	var s := _buf(0.24 * n + 0.6, LOW)
	var air := _noise(g, s.size(), LOW, 1700.0, 400.0)
	var ph := 0.0
	var y1 := 0.0
	var y2 := 0.0
	var u1 := 0.0
	var u2 := 0.0
	var ca := 2.0 * 0.968 * cos(TAU * 640.0 / LOW)
	var cb := 2.0 * 0.950 * cos(TAU * 1120.0 / LOW)
	for i in s.size():
		var t := float(i) / LOW
		var q := int(t / 0.24)
		var u := fposmod(t, 0.24) / 0.24
		var e := pow(sin(PI * clampf(u / 0.62, 0.0, 1.0)), 0.8) * pow(0.80, q) if q < n else 0.0
		ph += f0 * (1.32 - 0.07 * q - 0.18 * u) / LOW
		var x := ((fposmod(ph, 1.0) * 2.0 - 1.0) * (1.0 - breath) + air[i] * 5.0 * (0.25 + breath)) * e
		var a := x + ca * y1 - 0.937 * y2
		y2 = y1
		y1 = a
		var b := x + cb * u1 - 0.9025 * u2
		u2 = u1
		u1 = b
		s[i] = a * 0.06 + b * 0.05
	return s


static func _gust(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(3.4 * LOW)
	var lo := _noise(g, n, LOW, 420.0, 60.0)
	var hi := _noise(g, n, LOW, 1700.0, 600.0)
	for i in n:
		var t := float(i) / LOW
		var e := smoothstep(0.0, 1.0, t) * smoothstep(3.4, 1.5, t)
		lo[i] = (lo[i] + hi[i] * e * 0.7) * e
	return lo


# ---------------------------------------------------------------------------------------------------------------- the Guest
## what it sounds like: a chord that is not one, five notes of which no two agree, with a beat in it every nine tenths of a second
static func _guest(t: float, up: float) -> float:
	return sin(TAU * 41.2 * up * t) + 0.8 * sin(TAU * 42.3 * up * t) + 0.45 * sin(TAU * 61.9 * up * t + 0.6 * sin(TAU * 0.31 * t)) + 0.30 * sin(TAU * 87.6 * up * t) + 0.16 * sin(TAU * 131.4 * up * t + 1.4 * sin(TAU * 0.17 * t)) + 0.05 * sin(TAU * 523.0 * up * t) * (0.5 + 0.5 * sin(TAU * t / 5.3))


static func _hum9() -> PackedFloat32Array:
	var s := _buf(14.0, LOW)
	for i in s.size():
		var t := float(i) / LOW
		s[i] = _guest(t, 1.0) * (0.85 + 0.15 * sin(TAU * t / 7.0))
	return s


## the hum coming up out of nothing or going into it: how long it rises, how long it falls, and what it does to its note on the way
static func _swell(up: float, down: float, bend: float) -> PackedFloat32Array:
	var s := _buf(up + down, LOW)
	var ph := 0.0
	for i in s.size():
		var t := float(i) / LOW
		ph += lerpf(1.0, bend, smoothstep(up * 0.4, up + down * 0.8, t)) / LOW
		s[i] = _guest(ph, 1.0) * smoothstep(0.0, up, t) * smoothstep(up + down, up, t)
	return s


## it holds one: the hum, shut off, and one's own blood
static func _hold(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _buf(4.2, LOW)
	var n := _noise(g, s.size(), LOW, 90.0, 20.0)
	for i in s.size():
		var t := float(i) / LOW
		var b := fposmod(t, 0.86)
		var beat := exp(-b / 0.07) * sin(TAU * 46.0 * b) + 0.7 * (exp(-(b - 0.24) / 0.07) * sin(TAU * 40.0 * (b - 0.24)) if b > 0.24 else 0.0)
		s[i] = _guest(t, 1.0) * 0.35 * smoothstep(0.32, 0.0, t) + (beat * 1.1 + n[i] * 0.4) * smoothstep(0.35, 0.6, t) * smoothstep(4.2, 3.2, t)
	return s


static func _push(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _buf(2.4, LOW)
	var n := _noise(g, s.size(), LOW, 150.0, 20.0)
	var ph := 0.0
	for i in s.size():
		var t := float(i) / LOW
		ph += (26.0 + 30.0 * exp(-t / 0.10)) / LOW
		s[i] = sin(TAU * ph) * exp(-t / 0.55) * minf(1.0, t * 90.0) + n[i] * 2.0 * exp(-t / 0.35)
	return s


## one of the threads, under a finger: it is longer than the room
static func _thread(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _buf(3.6, RATE)
	var period := int(RATE / 87.3)
	var line := PackedFloat32Array()
	line.resize(period)
	for i in period:
		line[i] = g.randf() * 2.0 - 1.0
	var last := 0.0
	var j := 0
	for i in s.size():
		var v := line[j]
		last = (v + last) * 0.5
		line[j] = lerpf(v, last, 0.55) * 0.9985
		j = (j + 1) % period
		var t := float(i) / RATE
		s[i] = v * smoothstep(3.6, 2.4, t) + 0.10 * sin(TAU * 1396.0 * t) * exp(-t / 0.9)
	return s


static func _catch(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _thread(g)
	s.resize(int(0.9 * RATE))
	for i in s.size():
		s[i] *= exp(-float(i) / (0.05 * RATE))
	_add(s, int(0.05 * RATE), 210.0, 0.6, 0.02, RATE, -600.0)
	_add(s, int(0.05 * RATE), 2900.0, 0.3, 0.008, RATE)
	return s


## it is not there any more. The hall's air goes in where it was, all the threads run out one after another, and then one hears how quiet it is
static func _gone_away(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(6.5 * RATE)
	var s := _noise(g, n, RATE, 520.0, 40.0)
	var whip := _noise(g, n, RATE, 3100.0, 1200.0)
	var silk := _noise(g, n, RATE, 1650.0, 650.0)
	for i in n:
		var t := float(i) / RATE
		var e := smoothstep(0.0, 2.2, t) * smoothstep(2.62, 2.45, t)
		s[i] = s[i] * e * e * 3.0 + _guest(t, 1.0 + 0.9 * smoothstep(0.0, 2.5, t)) * 0.16 * smoothstep(0.0, 0.4, t) * smoothstep(2.5, 2.2, t)
	_add(s, int(2.5 * RATE), 38.0, 0.9, 0.30, RATE, -6.0)
	for q in 34:
		var u := float(q) / 34.0
		var t := 2.60 + 2.85 * pow(u, 1.45) + g.randf_range(-0.012, 0.012)
		var at := int(t * RATE)
		var a := (0.42 if q < 6 else 0.32) * (1.0 - 0.78 * u) * g.randf_range(0.7, 1.2)
		var snap_len := mini(int(0.045 * RATE), n - at)
		var d_whip := g.randf_range(0.0022, 0.0055) * RATE
		var d_silk := g.randf_range(0.014, 0.032) * RATE
		for i in snap_len:
			s[at + i] += whip[at + i] * a * 2.2 * exp(-float(i) / d_whip) + silk[at + i] * a * 0.55 * exp(-float(i) / d_silk)
		_add(s, at, g.randf_range(135.0, 235.0), a * 0.28, 0.010, RATE, -420.0)
		if q < 5:
			_add(s, at, g.randf_range(76.0, 112.0), a * 0.45, 0.024, RATE, -180.0)
	return s


# ---------------------------------------------------------------------------------------------------------------- beds
## wet cloth in a wind that has nothing else to do
static func _flags(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(11.5 * LOW)
	var s := _noise(g, n, LOW, 1500.0, 220.0)
	var lo := _noise(g, n, LOW, 130.0, 30.0)
	var e := 0.0
	var next := 0
	for i in n:
		if i >= next:
			e += g.randf_range(0.3, 1.0)
			var gust := 0.5 + 0.5 * sin(TAU * float(i) / LOW / 5.5)
			next = i + int(LOW * g.randf_range(0.05, 0.13) * lerpf(4.0, 0.9, gust))
		e *= 0.9987
		s[i] = s[i] * e * e + lo[i] * e * 1.4
	return s


## beasts standing: a harness clink now and then, a hoof on stone, a breath through a nose
static func _mules(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(13.0 * RATE)
	var s := _buf(13.0, RATE)
	var iron := _noise(g, n, RATE, 3400.0, 1400.0)
	for q in 11:
		var at := int(g.randf() * (n - RATE))
		var f := g.randf_range(2150.0, 3250.0)
		for b in g.randi_range(1, 3):
			var p := at + int(g.randf_range(0.06, 0.16) * b * RATE)
			var a := g.randf_range(0.045, 0.11)
			var m := mini(int(0.018 * RATE), n - p)
			for i in m:
				s[p + i] += iron[p + i] * a * 2.4 * exp(-float(i) / (0.0045 * RATE))
			_add(s, p, f, a * 0.75, 0.0065, RATE)
			_add(s, p, f * 1.63, a * 0.42, 0.0040, RATE)
			_add(s, p, g.randf_range(130.0, 190.0), a * 0.55, 0.010, RATE, -120.0)
	for q in 11:
		var at := int(g.randf() * (n - RATE))
		_add(s, at, g.randf_range(82.0, 118.0), g.randf_range(0.35, 0.65), 0.022, RATE, -120.0)
		_add(s, at + 220, g.randf_range(1600.0, 2400.0), 0.09, 0.004, RATE)
	for q in 3:
		var at := int(g.randf() * (n - RATE))
		var br := _noise(g, int(0.6 * RATE), RATE, 900.0, 200.0)
		for i in br.size():
			var t := float(i) / br.size()
			s[at + i] += br[i] * sin(PI * t) * (0.6 + 0.4 * sin(TAU * 26.0 * t)) * 1.6
	return s


## the great wheel: five metres of black timber on an iron pin, turning the wrong way. Every spoke of it has its own complaint; the ninth is a dry one
static func _turning(g: RandomNumberGenerator) -> PackedFloat32Array:
	var sec := 15.0
	var s := _noise(g, int(sec * LOW), LOW, 85.0, 20.0)
	var grit := _noise(g, int(sec * LOW), LOW, 520.0, 110.0)
	for i in s.size():
		s[i] *= 1.4
	for q in 9:
		var t0 := 0.7 + q * 1.52
		var len := 0.55 if q < 8 else 0.16
		var rate_s := (16.0 + 3.5 * ((q * 5) % 9)) if q < 8 else 42.0
		var body_f := (210.0 + 24.0 * ((q * 3) % 7)) if q < 8 else 520.0
		var c1 := 2.0 * 0.945 * cos(TAU * body_f / LOW)
		var c2 := 2.0 * 0.910 * cos(TAU * body_f * 1.78 / LOW)
		var y1 := 0.0
		var y2 := 0.0
		var u1 := 0.0
		var u2 := 0.0
		var ph := 0.0
		var m := int(len * LOW)
		var base := int(t0 * LOW)
		var amp := 0.18 + 0.06 * (q % 3)
		for i in m:
			var u := float(i) / m
			var prev := ph
			ph += rate_s * (0.75 + 0.65 * u + 0.18 * sin(TAU * 3.0 * u + q)) / LOW
			var slip := 1.0 if int(floorf(ph)) > int(floorf(prev)) else 0.0
			var x := (slip * g.randf_range(0.55, 1.0) + grit[base + i] * 0.35) * pow(sin(PI * u), 0.7)
			var a := x + c1 * y1 - 0.893 * y2
			y2 = y1
			y1 = a
			var b := x + c2 * u1 - 0.828 * u2
			u2 = u1
			u1 = b
			s[base + i] += (a * 0.12 + b * 0.06) * amp
		_add(s, int((t0 + len) * LOW), 58.0, 0.30 if q < 8 else 0.65, 0.075, LOW)
	return s


## nine throats on one note, and the ninth is a fourth below the others: no words can be made out
static func _chant(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(12.0 * LOW)
	var s := PackedFloat32Array()
	s.resize(n)
	for v in 9:
		var f := 73.4 * (0.7492 if v == 8 else 1.0) * g.randf_range(0.994, 1.006)
		var ph := g.randf()
		var y1 := 0.0
		var y2 := 0.0
		var u1 := 0.0
		var u2 := 0.0
		var a0 := g.randf() * TAU
		var amp := 0.7 if v == 8 else g.randf_range(0.35, 0.8)
		var breath := g.randf_range(0.0, 12.0)
		for i in n:
			var t := float(i) / LOW
			ph += f * (1.0 + 0.004 * sin(TAU * 5.1 * t + a0)) / LOW
			var c := fposmod(ph, 1.0)
			var x := (c * 2.0 - 1.0) * (1.0 if c < 0.6 else 0.4) * amp
			# (each takes breath in his own time, so that the note never stops)
			var b := fposmod(t - breath, 6.0)
			x *= smoothstep(0.0, 0.5, b) * smoothstep(6.0, 5.5, b)
			# the mouth goes slowly from one shape to the next and back
			var o := 0.5 + 0.5 * sin(TAU * t / 6.0 + a0 * 0.3)
			var ca := 1.93 * cos(TAU * lerpf(330.0, 520.0, o) / LOW)
			var cb := 1.90 * cos(TAU * lerpf(820.0, 1250.0, o) / LOW)
			var a := x + ca * y1 - 0.931 * y2
			y2 = y1
			y1 = a
			var d := x + cb * u1 - 0.9025 * u2
			u2 = u1
			u1 = d
			s[i] += a * 0.05 + d * 0.02
	return _even(s)


## (a throat pushes more than it pulls: what is left over on one side is no sound, and is taken out)
static func _even(s: PackedFloat32Array) -> PackedFloat32Array:
	var last := 0.0
	var y := 0.0
	for i in s.size():
		var x := s[i]
		y = x - last + 0.995 * y
		last = x
		s[i] = y
	return s


static func _drip(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(12.0 * RATE)
	var s := _buf(12.0, RATE)
	for q in 23:
		var at := int(g.randf() * (n - RATE))
		var f := g.randf_range(620.0, 1500.0)
		var a := g.randf_range(0.10, 0.7)
		_add(s, at, f, a, g.randf_range(0.02, 0.05), RATE, g.randf_range(1500.0, 6000.0))
		_add(s, at + 900, f * 1.4, a * 0.4, 0.02, RATE, 3000.0)
	return s


## men asleep. as_one: twelve chests that go up and down together, at the pace the nets are drawn at (bn_z_s6.gd `_breathe`: once in 4.55 s); else each by
## himself, and one of them snores
static func _sleep(g: RandomNumberGenerator, as_one: bool) -> PackedFloat32Array:
	var all := 3.0 * 4.553
	var n := int((all + 0.5) * LOW)
	var out := PackedFloat32Array()
	out.resize(n)
	for v in (3 if as_one else 6):
		var a := _noise(g, n, LOW, 760.0 + 90.0 * v, 190.0)
		var b := _noise(g, n, LOW, 420.0 + 40.0 * v, 70.0)
		var T := 4.553 if as_one else g.randf_range(3.6, 6.8)
		T = all / roundf(all / T)
		var off := 0.02 * v if as_one else g.randf() * T
		var amp := 1.0 if as_one else g.randf_range(0.4, 0.9)
		var ph := 0.0
		for i in n:
			var t := fposmod(float(i) / LOW - off, T) / T
			var up := smoothstep(0.0, 0.12, t) * smoothstep(0.33, 0.24, t)
			var dn := smoothstep(0.36, 0.44, t) * smoothstep(0.82, 0.50, t)
			var x := a[i] * up * 0.8 + b[i] * dn * 1.7
			if not as_one and v == 0:
				ph += (52.0 + 9.0 * t) / LOW
				x += (fposmod(ph, 1.0) * 2.0 - 1.0) * up * 0.10
			out[i] += x * amp
	return out


## one drum a long way under the floor, at the pace of a heart that has been running and is not going to say so
static func _heart(g: RandomNumberGenerator) -> PackedFloat32Array:
	var sec := 9.6
	var s := _noise(g, int(sec * LOW), LOW, 110.0, 25.0)
	for i in s.size():
		s[i] *= 0.25
	for q in 12:
		var t := 0.8 * q + 0.05
		_add(s, int(t * LOW), 56.0, 0.9 if q % 4 == 0 else 0.55, 0.13, LOW, -20.0)
		if q % 4 != 3:
			_add(s, int((t + 0.25) * LOW), 50.0, 0.30, 0.09, LOW, -20.0)
	return s


## ropes and timber that hold something up, over air
static func _creak(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(12.5 * LOW)
	var s := _noise(g, n, LOW, 160.0, 40.0)
	var grit := _noise(g, n, LOW, 680.0, 140.0)
	for i in n:
		s[i] *= 0.3
	for q in 13:
		var at := int(g.randf() * (n - LOW))
		var len := g.randf_range(0.18, 0.55)
		var rate_s := g.randf_range(14.0, 38.0)
		var dir := g.randf_range(-0.35, 0.55)
		var body_f := g.randf_range(240.0, 540.0)
		var amp := g.randf_range(0.08, 0.22)
		var c1 := 2.0 * 0.94 * cos(TAU * body_f / LOW)
		var y1 := 0.0
		var y2 := 0.0
		var ph := 0.0
		var m := int(len * LOW)
		for i in m:
			var u := float(i) / m
			var prev := ph
			ph += rate_s * (1.0 + dir * u) / LOW
			var slip := 1.0 if int(floorf(ph)) > int(floorf(prev)) else 0.0
			var x := (slip * g.randf_range(0.5, 1.0) + grit[at + i] * 0.30) * sin(PI * u)
			var a := x + c1 * y1 - 0.884 * y2
			y2 = y1
			y1 = a
			s[at + i] += a * 0.14 * amp
	return s


## eight people copying one book badly, in one room
static func _pens(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(10.0 * RATE)
	var s := _noise(g, n, RATE, 5200.0, 1700.0)
	var e := PackedFloat32Array()
	e.resize(n)
	for p in 5:
		var i := int(g.randf() * RATE)
		var far := g.randf_range(0.25, 1.0)
		while i < n:
			for q in g.randi_range(4, 14):      # a word: strokes
				var len := int(g.randf_range(0.035, 0.11) * RATE)
				for j in mini(len, n - i):
					e[i + j] += far * sin(PI * float(j) / len)
				i += int(len * g.randf_range(1.05, 1.5))
				if i >= n:
					break
			i += int(g.randf_range(0.25, 1.4) * RATE)
	for i in n:
		s[i] *= e[i]
	return s


## the counting: a column of coins pushed together, a bead moved, and never a word
static func _coins(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(11.0 * RATE)
	var s := _buf(11.0, RATE)
	var i := 0
	while i < n - RATE:
		var at := i
		if g.randf() < 0.6:
			for q in g.randi_range(3, 9):
				var f := g.randf_range(2900.0, 3500.0)
				_add(s, at, f, g.randf_range(0.05, 0.22), 0.035, RATE)
				_add(s, at, f * 1.66, 0.08, 0.022, RATE)
				at += int(g.randf_range(0.07, 0.14) * RATE)
		else:
			for q in g.randi_range(2, 5):
				_add(s, at, g.randf_range(1200.0, 1700.0), g.randf_range(0.05, 0.14), 0.006, RATE)
				at += int(g.randf_range(0.09, 0.16) * RATE)
		i = at + int(g.randf_range(0.15, 0.9) * RATE)
	return s


## leaves, or two hundred coats, that move when nobody has touched them
static func _rustle(g: RandomNumberGenerator, hz: float, slow: float) -> PackedFloat32Array:
	var n := int(12.0 * LOW)
	var s := _noise(g, n, LOW, hz, hz * 0.28)
	for i in n:
		var t := float(i) / LOW
		var e := 0.10 + pow(maxf(0.0, 0.5 + 0.5 * sin(TAU * t / 6.0 + 1.3 * sin(TAU * t / 4.0))), 3.0)
		s[i] *= e * (1.0 - slow * 0.4 * (0.5 + 0.5 * sin(TAU * 7.0 * t + 4.0 * sin(TAU * 1.5 * t))))
	return s


## three who speak from behind a cloth, one after another, and all three with the same words
static func _voices(g: RandomNumberGenerator) -> PackedFloat32Array:
	var n := int(14.4 * LOW)
	var out := PackedFloat32Array()
	out.resize(n)
	var said: Array = []      # the sentence: [how long, first shape, second, how loud, how it bends]
	for q in 11:
		said.append([g.randf_range(0.13, 0.27), g.randf_range(300.0, 700.0), g.randf_range(850.0, 1800.0), g.randf_range(0.5, 1.0), g.randf_range(-0.12, 0.05)])
	for v in 3:
		var f0 := [96.0, 143.0, 178.0][v] as float
		var i := int((0.4 + 4.7 * v) * LOW)
		var ph := 0.0
		var y1 := 0.0
		var y2 := 0.0
		var u1 := 0.0
		var u2 := 0.0
		for w: Array in said:
			var len := int(float(w[0]) * LOW * [1.10, 1.0, 1.05][v])
			var ca := 2.0 * 0.965 * cos(TAU * float(w[1]) / LOW)
			var cb := 2.0 * 0.945 * cos(TAU * float(w[2]) / LOW)
			for j in mini(len, n - i):
				var t := float(j) / len
				ph += f0 * (1.0 + float(w[4]) * t) / LOW
				var x := (fposmod(ph, 1.0) * 2.0 - 1.0) * sin(PI * t) * float(w[3])
				var a := x + ca * y1 - 0.9312 * y2
				y2 = y1
				y1 = a
				var b := x + cb * u1 - 0.893 * u2
				u2 = u1
				u1 = b
				out[i + j] += a * 0.05 + b * 0.03
			i += len
	return out


## a white room: what one's own ears do when nothing else does anything
static func _white() -> PackedFloat32Array:
	var s := _buf(10.5, RATE)
	for i in s.size():
		var t := float(i) / RATE
		s[i] = sin(TAU * 5274.0 * t) * (0.6 + 0.4 * sin(TAU * t / 5.0)) + 0.5 * sin(TAU * 5281.0 * t) + 0.8 * sin(TAU * 58.3 * t) * (0.7 + 0.3 * sin(TAU * t / 10.0))
	return s


## sand, a grain at a time, on a map of a country
static func _sand(g: RandomNumberGenerator) -> PackedFloat32Array:
	var s := _noise(g, int(9.0 * LOW), LOW, 4200.0, 1500.0)
	for i in s.size():
		var t := float(i) / LOW
		s[i] *= 0.35 + 0.25 * sin(TAU * t / 3.0) + (0.9 if g.randf() < 0.004 else 0.0)
	return s
