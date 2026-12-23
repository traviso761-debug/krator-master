extends RefCounted
## The debris trail along Kyrene's whole track (openworld/kyrene-fall/PLAN.md section 4), a cell at a time: what lies in a cell is a hash of
## (class, cell, index), so any cell can be made alone, in any order, and is always the same. Positions are absolute metres (px x 2000).
## How thick: fall.json "trail" (the re-entry's landing ranges), a spread across the track, clumps, thinner where people have been picking.

const KRand := preload("res://tests/rand/krand.gd")
const TRACK := Vector2(0.5980, -0.8015)
const CELL := {"sheet": 125.0, "car": 250.0, "house": 500.0}
const SIZE := {"sheet": Vector2(0.4, 3.0), "car": Vector2(3.0, 8.0), "house": Vector2(8.0, 40.0)}
const SEED := {"sheet": 71, "car": 72, "house": 73}

var _t: Dictionary
var _end := Vector2.ZERO
var _clump := FastNoiseLite.new()


func _init(fall: Dictionary) -> void:
	_t = fall.trail
	_end = Vector2(fall.end[0], fall.end[1])
	_clump.seed = 404
	_clump.frequency = 1.0 / 1600.0
	_clump.fractal_octaves = 3


## pieces a km2 of a class at an absolute place
func density(kind: String, x: float, z: float) -> float:
	var c: Dictionary = _t.classes[kind]
	var px := x / 2000.0
	var py := z / 2000.0
	var short := ((_end.x - px) * TRACK.x + (_end.y - py) * TRACK.y) * 2.0
	var cross := ((px - _end.x) * -TRACK.y + (py - _end.y) * TRACK.x) * 2.0
	if short < 0.0 or short >= 1000.0:
		return 0.0
	var a: Array = c.by_20km
	var k := int(short / 20.0)
	var d: float = c.peak_km2 * lerpf(a[k], a[mini(k + 1, a.size() - 1)], short / 20.0 - k) * exp(-0.5 * pow(cross / c.sigma_km, 2.0))
	if d < 0.002:
		return 0.0
	for q in _t.keep:
		if Vector2(px - q[0], py - q[1]).length() * 2.0 < q[2]:
			return 0.0
	for q in _t.picked:                                                         # carried off, more the nearer home
		var r: float = Vector2(px - q[0], py - q[1]).length() * 2.0 / q[2]
		if r < 1.0:
			d *= 0.15 + 0.85 * r
	return d * clampf(1.15 + 2.6 * _clump.get_noise_2d(fposmod(x, 1.0e6), fposmod(z, 1.0e6)), 0.55, 3.2)


## the pieces of one cell: [x, z, size m, shape 0-1, yaw]
func cell(kind: String, cx: int, cz: int) -> Array:
	var s: float = CELL[kind]
	var want := density(kind, (cx + 0.5) * s, (cz + 0.5) * s) * s * s / 1.0e6
	var sd: int = SEED[kind]
	var n := int(want) + (1 if KRand.unit(KRand.hash_ints(sd, [cx, cz, -1])) < want - floorf(want) else 0)
	var out := []
	for i in n:
		var u := func(k: int) -> float: return KRand.unit(KRand.hash_ints(sd, [cx, cz, i, k]))
		var z: Vector2 = SIZE[kind]
		out.append([(cx + u.call(0)) * s, (cz + u.call(1)) * s, z.x * pow(z.y / z.x, pow(u.call(2), 1.7)), u.call(3), TAU * u.call(4)])
	return out


## everything of a class within r metres of an absolute place
func near(kind: String, x: float, z: float, r: float) -> Array:
	var s: float = CELL[kind]
	var out := []
	for cz in range(floori((z - r) / s), floori((z + r) / s) + 1):
		for cx in range(floori((x - r) / s), floori((x + r) / s) + 1):
			for p in cell(kind, cx, cz):
				if (p[0] - x) * (p[0] - x) + (p[1] - z) * (p[1] - z) < r * r:
					out.append(p)
	return out


## what a big piece shed as it struck: pieces thrown on along the track and a little to either side, [x, z, size m, shape 0-1, yaw]
static func spill(x: float, z: float, d: float) -> Array:
	var at := [roundi(x * 4.0), roundi(z * 4.0)]
	var u := func(i: int, k: int) -> float: return KRand.unit(KRand.hash_ints(75, at + [i, k]))
	var out := []
	for i in mini(150, int((14.0 + 2.6 * pow(d, 0.75)) * (0.5 + u.call(-1, 0)))):
		var on := d * (-0.7 + 3.6 * pow(u.call(i, 0), 1.5))
		var off := d * (0.40 + 0.16 * maxf(0.0, on / d)) * sqrt(-2.0 * log(maxf(1e-6, u.call(i, 1)))) * cos(TAU * u.call(i, 2))
		if Vector2(on, off).length() < d * 0.42:
			continue
		var w := TRACK * on + Vector2(-TRACK.y, TRACK.x) * off
		out.append([x + w.x, z + w.y, 0.5 * pow(clampf(d * 0.33, 2.0, 14.0) / 0.5, pow(u.call(i, 3), 1.3)), u.call(i, 4), TAU * u.call(i, 5)])
	return out


func towers(x: float, z: float, r: float) -> Array:
	var out := []
	for i in _t.towers.size():
		var t: Array = _t.towers[i]
		if Vector2(t[0] * 2000.0 - x, t[1] * 2000.0 - z).length() < r:
			out.append([t[0] * 2000.0, t[1] * 2000.0, float(t[2]), KRand.unit(KRand.hash_ints(74, [i, 0])), atan2(-TRACK.y, TRACK.x) + 1.2 * (KRand.unit(KRand.hash_ints(74, [i, 1])) - 0.5)])
	return out
