extends RefCounted
## THE FIFTEEN LANDMARKS, each as one knows it from far off. Drawn once, in its own metres (its foot at 0, its front to +z), and used three times over: cast in bronze on the stones of the
## valley underfoot (ls_roads.gd), from the house and from the next hamlet as what stands on the horizon, and as the measure for whoever builds the hamlet itself (ls_h_<id>.gd).
##   s: which stuff is what: stone, rock, white, gold, wood, cloth, leaf, ice, water, dark      small: for a casting (stouter, fewer, closer together)

const Kit := preload("res://sanctum/sn_kit.gd")
const F := preload("res://longsong/ls_face.gd")
const LsMats := preload("res://longsong/ls_mats.gd")

## how far each goes out from its middle, and how high it is, as a casting: metres
const SIZE := {"jang": [27.0, 19.0], "shingkha": [18.0, 25.0], "serpo": [7.0, 30.0], "shar": [5.2, 17.0], "nub": [8.4, 15.6], "lho": [9.6, 26.0], "tsomo": [6.4, 12.0], "nyima": [7.0, 14.0], "dzoling": [7.2, 11.0],
	"ngonpo": [12.0, 7.0], "drokri": [13.0, 14.0], "dongkar": [21.0, 41.0], "ribo": [9.5, 20.0], "chumig": [12.6, 9.0], "darling": [10.5, 19.0]}
const FAR := {"stone": "mk.stone", "rock": "mk.rock", "white": "mk.white", "gold": "mk.gold", "wood": "mk.wood", "cloth": "mk.cloth", "leaf": "mk.leaf", "ice": "mk.ice", "water": "mk.water", "dark": "mk.dark"}
const BRONZE := {"stone": "rd.brz", "rock": "rd.brz", "white": "rd.brz", "gold": "rd.gilt", "wood": "rd.brz", "cloth": "rd.brz", "leaf": "rd.brz", "ice": "rd.ice", "water": "rd.eye", "dark": "rd.brzd"}


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


static func materials(m: RefCounted) -> void:
	LsMats.variant(m, "m.brz2", "rd.brz", {"tile": 70.0, "nscale": 0.5})
	LsMats.variant(m, "m.brzd", "rd.brzd", {"tile": 70.0, "nscale": 0.5, "gain": 0.35})
	LsMats.variant(m, "m.gilt2", "rd.gilt", {"tile": 70.0, "nscale": 0.4})
	LsMats.variant(m, "m.alab", "rd.ice", {"tile": 40.0})
	LsMats.variant(m, "m.bas", "rd.eye", {"tint": Vector3(0.015, 0.085, 0.20), "tile": 40.0, "rough_mul": 0.25})


## ... and as they are seen across the valley
static func far_materials(m: RefCounted) -> void:
	for q: Array in [["m.gran", "mk.stone", {}], ["m.grand", "mk.rock", {}], ["m.white", "mk.white", {}], ["m.gilt2", "mk.gold", {}], ["m.timb", "mk.wood", {}], ["m.white", "mk.cloth", {}],
			["m.moss", "mk.leaf", {"tint": Vector3(0.36, 0.52, 0.16)}], ["m.alab", "mk.ice", {}], ["m.bas", "mk.water", {"tint": Vector3(0.04, 0.10, 0.13), "rough_mul": 0.3}], ["m.bas", "mk.dark", {}]]:
		LsMats.variant(m, q[0], q[1], (q[2] as Dictionary).merged({"tile": 14.0, "nscale": 0.3}))


## in bronze, no wider than `half` to either side of its middle and no higher than a hand
static func casting(k: Kit, id: String, half: float) -> void:
	var nm := "mk_" + id
	if not k.has_part(nm):
		mark(k.part(nm, 40.0), id, BRONZE, true)
	var q: Array = SIZE[id]
	var s := minf(half / float(q[0]), 0.235 / float(q[1]))
	k.put(nm, Transform3D(Basis.IDENTITY.scaled(Vector3(s, s, s)), Vector3(0, 0.002, 0)))


static func mark(k: Kit, id: String, s: Dictionary, small := false) -> void:
	match id:
		"jang": _chains(k, s, small)
		"shingkha": _tree(k, s, small)
		"serpo": _tower(k, s, small)
		"shar": _eye(k, s, small)
		"nub": _hand(k, s, small)
		"lho": _ice(k, s, small)
		"tsomo": _drowned(k, s, small)
		"nyima": _mirror(k, s, small)
		"dzoling": _tusks(k, s, small)
		"ngonpo": _spring(k, s, small)
		"drokri": _herd(k, s, small)
		"dongkar": _giant(k, s, small)
		"ribo": _rock(k, s, small)
		"chumig": _organ(k, s, small)
		"darling": _masts(k, s, small)


static func _sq(h: float, d := -1.0) -> PackedVector2Array:
	return F.box(-h, -(h if d < 0.0 else d), h, h if d < 0.0 else d)


## THE NINE CHAINS: five one walks on, two for either hand
static func _chains(k: Kit, s: Dictionary, small: bool) -> void:
	var L := 23.0 if small else 92.0
	var fat := 0.42 if small else 0.11
	for e: float in [-1.0, 1.0]:
		k.push(k.at(Vector3(0, 0, L * e)))
		for x: float in [-1.0, 1.0]:      # (a tower is two, and what is over the way)
			k.taper(s["white"], F.box(minf(1.7 * x, 4.6 * x), -3.4, maxf(1.7 * x, 4.6 * x), 3.4), 0.0, F.box(minf(1.7 * x, 4.0 * x), -2.9, maxf(1.7 * x, 4.0 * x), 2.9), 11.0, {"top": false})
		k.bx(s["white"], -4.0, 8.0, -2.9, 4.0, 13.6, 2.9, 0.0, "t")
		k.bx(s["gold"], -4.3, 13.6, -3.2, 4.3, 14.6, 3.2, 0.15)
		k.taper(s["wood"], _sq(2.2, 1.6), 14.6, _sq(1.8, 1.3), 16.8, {"top": false})
		k.taper(s["gold"], _sq(3.2, 2.5), 16.8, _sq(0.5, 0.3), 19.0, {"bot": true})
		k.pop()
	var n := 16
	for c in 9:
		var under := c < 5
		var x: float = (-1.5 + 0.75 * c) if under else [-1.75, -1.85, 1.75, 1.85][c - 5]
		var lift: float = 0.0 if under else [1.3, 2.5, 1.3, 2.5][c - 5]
		var pts := PackedVector3Array()
		for j in n + 1:
			var t := float(j) / n * 2.0 - 1.0
			pts.append(Vector3(x, 1.4 + lift + (3.4 if small else 5.0) * t * t, L * t))
		k.tube(s["stone"] if small else s["dark"], pts, fat, 5)
	for j in n:      # what one treads on
		var t0 := (float(j) + 0.06) / n * 2.0 - 1.0
		var t1 := (float(j) + 0.94) / n * 2.0 - 1.0
		var g := 3.4 if small else 5.0
		var a := Vector3(0, 1.55 + g * t0 * t0, L * t0)
		var b := Vector3(0, 1.55 + g * t1 * t1, L * t1)
		for u: float in [0.0, -0.16]:
			k.quad(s["wood"], a + Vector3(-1.5, u, 0), a + Vector3(1.5, u, 0), b + Vector3(1.5, u, 0), b + Vector3(-1.5, u, 0), Vector3.UP if u == 0.0 else Vector3.DOWN)
	for e: float in [-1.0, 1.0]:
		k.bx(s["rock"], -5.4, -2.0, L * e - 4.4, 5.4, 0.05, L * e + 4.4, 0.3, "b")


## THE MEETING TREE: sixteen boughs, and as much shade as a village needs
static func _tree(k: Kit, s: Dictionary, small: bool) -> void:
	k.tube(s["wood"], PackedVector3Array([Vector3(0, -0.4, 0), Vector3(0.1, 1.4, 0), Vector3(-0.1, 4.2, 0.1), Vector3(0, 7.4, 0)]), [2.9, 2.0, 1.7, 1.5], 12)
	for j in 16:
		var a := TAU * j / 16.0 + 0.18 * (F.rnd(j, 41) - 0.5)
		var d := Vector3(cos(a), 0, sin(a))
		var hi := j % 2 == 0
		var r := (12.4 if not hi else 9.0) + 1.6 * F.rnd(j, 42)
		var y := (10.6 if not hi else 16.6) + 1.6 * F.rnd(j, 43)
		k.tube(s["wood"], PackedVector3Array([Vector3(0, 5.6 + 0.05 * j, 0), d * r * 0.34 + Vector3(0, lerpf(6.8, y, 0.42), 0), d * r * 0.72 + Vector3(0, y - 1.0, 0), d * r + Vector3(0, y + 0.4, 0)]), [0.85, 0.62, 0.42, 0.22], 6)
		k.ball(s["leaf"], d * r * 1.02 + Vector3(0, y + 1.4, 0), 4.0 + 0.9 * F.rnd(j, 44), 12, 0.68)
	k.ball(s["leaf"], Vector3(0.4, 20.4, -0.3), 4.8, 14, 0.80)
	for j in 5:
		var a := TAU * j / 5.0 + 0.3
		k.ball(s["leaf"], Vector3(cos(a) * 5.4, 17.6 + F.rnd(j, 45), sin(a) * 5.4), 4.1, 12, 0.74)
	k.lathe(s["stone"], PackedVector2Array([V(4.6, 0.0), V(4.6, 0.75), V(4.6, 0.75), V(3.7, 0.80), V(3.7, 0.0)]), 20)      # (the seat round it)
	if small:
		k.lathe(s["rock"], PackedVector2Array([V(17.0, 0.0), V(16.4, 0.25), V(0.0, 0.35)]), 28)


## THE GOLDEN STAIR: a harvest on its end, and the way up it goes round
static func _tower(k: Kit, s: Dictionary, small: bool) -> void:
	k.lathe(s["gold"] if small else s["white"], PackedVector2Array([V(5.4, 0.0), V(4.9, 7.0), V(4.3, 14.0), V(3.7, 20.0), V(3.3, 24.6), V(3.3, 24.6), V(3.9, 25.0), V(3.9, 25.6), V(3.9, 25.6), V(3.3, 25.8), V(2.4, 27.4), V(1.1, 28.6), V(0.35, 29.0), V(0.30, 30.0), V(0.0, 30.1)]), 24)
	var pts := PackedVector3Array()
	var n := 3 * 26
	for j in n + 1:
		var u := float(j) / n
		var a := TAU * 3.25 * u
		var r := lerpf(5.55, 3.45, u) + 0.45
		pts.append(Vector3(sin(a) * r, lerpf(0.3, 24.8, u), cos(a) * r))
	k.tube(s["gold"], pts, 0.62 if small else 0.48, 5)
	for j in 14:
		var u := (j + 0.5) / 14.0
		var a := TAU * 3.25 * u
		var r := lerpf(5.42, 3.35, u)
		k.push(Transform3D(Basis(Vector3.UP, a), Vector3(sin(a) * r, lerpf(0.3, 24.8, u) + 1.7, cos(a) * r)))
		k.quad(s["dark"], Vector3(-0.35, -0.6, 0.10), Vector3(0.35, -0.6, 0.10), Vector3(0.35, 0.5, 0.06), Vector3(-0.35, 0.5, 0.06), Vector3.BACK)
		k.pop()


## THE EYE OF THE DAY: a stone on its edge, with a hole in it
static func _eye(k: Kit, s: Dictionary, small: bool) -> void:
	var n := 40
	var th := 1.5 if small else 1.15
	var c := V(0.35, 10.6)
	var rows: Array = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	for j in n + 1:
		var a := TAU * (j % n) / n
		var d := V(cos(a), sin(a))
		var out := 0.0      # its outline, from the hole's middle: broad below, a shoulder on one side, a point on the other
		var x := d.x
		var y := d.y
		out = 1e9
		for q: Array in [[V(0, -1), 10.8], [V(1, 0.10), 4.3], [V(-1, 0.05), 4.6], [V(0.55, 0.84), 5.4], [V(-0.35, 0.94), 6.2], [V(-0.9, 0.62), 5.4]]:
			var nn := (q[0] as Vector2).normalized()
			var dd := V(x, y).dot(nn)
			if dd > 0.001:
				out = minf(out, float(q[1]) / dd)
		out *= 0.98 + 0.03 * sin(a * 5.0 + 1.0)
		var o := c + d * out
		var o2 := c + d * (out - 0.45)
		var h := c + d * 1.55
		rows[0].append(Vector3(o.x, maxf(o.y, -0.3), 0.0))
		rows[1].append(Vector3(o2.x, maxf(o2.y, -0.3), th))
		rows[2].append(Vector3(h.x + d.x * 0.2, h.y + d.y * 0.2, th))
		rows[3].append(Vector3(h.x, h.y, 0.0))
		rows[4].append(Vector3(h.x + d.x * 0.2, h.y + d.y * 0.2, -th))
		rows[5].append(Vector3(o2.x, maxf(o2.y, -0.3), -th))
	for q: Array in [[0, 1], [1, 2], [2, 3], [3, 4], [4, 5], [5, 0]]:
		k.sheet(s["stone"], [rows[q[0]], rows[q[1]]], true, 1.0)
	k.taper(s["rock"], _sq(5.0, 3.4), -0.2, _sq(4.2, 2.6), 0.5)


## THE HAND: out of the ground as far as the wrist's end, and open
static func _hand(k: Kit, s: Dictionary, small: bool) -> void:
	var key: String = s["dark"] if not small else s["stone"]
	k.tube(key, PackedVector3Array([Vector3(0.4, -1.0, 0.0), Vector3(0.2, 1.4, 0.1), Vector3(0.0, 3.4, 0.0), Vector3(0.0, 5.2, -0.1), Vector3(0, 6.4, -0.2)]), [2.4, 2.9, 3.6, 3.7, 2.4], 12, true)
	for q: Array in [[-3.1, 5.0, 0.62, -0.26, 5.6], [-1.15, 6.0, 0.80, -0.08, 8.2], [0.95, 6.1, 0.84, 0.06, 9.0], [2.9, 5.6, 0.80, 0.20, 7.6]]:
		var a := Vector3(q[0], q[1], 0.0)
		var up := Vector3(q[3], 1.0, 0.0).normalized()
		var L: float = q[4]
		var pts := PackedVector3Array([a, a + up * L * 0.44 + Vector3(0, 0, 0.5), a + up * L * 0.76 + Vector3(0, -0.1, 1.5), a + up * L * 0.98 + Vector3(0, -0.5, 3.0)])
		k.tube(key, pts, [float(q[2]) * 1.22, float(q[2]) * 1.12, float(q[2]), float(q[2]) * 0.62], 8, true)
		for j: int in [1, 2]:
			k.ball(key, pts[j], float(q[2]) * 1.30, 10)
	var th := PackedVector3Array([Vector3(3.3, 2.6, 0.6), Vector3(5.4, 4.4, 1.6), Vector3(6.9, 6.8, 2.2), Vector3(7.4, 9.0, 2.9)])
	k.tube(key, th, [1.35, 1.15, 0.98, 0.60], 8, true)
	k.ball(key, th[1], 1.35, 10)
	k.ball(key, th[2], 1.15, 10)
	k.lathe(s["rock"], PackedVector2Array([V(7.6, 0.0), V(6.4, 0.5), V(4.0, 1.1), V(0.0, 1.5)]), 18)


## THE WINTER TOWER: what has run down a rope for sixty nights
static func _ice(k: Kit, s: Dictionary, _small: bool) -> void:
	var rows: Array = []
	for i in 15:
		var u := i / 14.0
		var row := PackedVector3Array()
		for j in 29:
			var a := TAU * (j % 28) / 28.0
			var r := lerpf(9.4, 0.25, pow(u, 0.62)) * (1.0 + 0.085 * cos(a * 7.0 + 3.0 * u) + 0.05 * cos(a * 13.0 - 5.0 * u + 1.0))
			row.append(Vector3(cos(a) * r, 26.0 * u, sin(a) * r))
		rows.append(row)
	k.sheet(s["ice"], rows, true, -1.0)
	for j in 6:
		var a := TAU * j / 6.0 + 0.4
		k.tube(s["wood"], PackedVector3Array([Vector3(cos(a) * 9.2, -0.3, sin(a) * 9.2), Vector3(cos(a) * 1.0, 20.0, sin(a) * 1.0)]), 0.22, 5)


## THE DROWNED HOUSE: the upper half of a chorten, and the lake
static func _drowned(k: Kit, s: Dictionary, small: bool) -> void:
	if small:
		k.lathe(s["stone"], PackedVector2Array([V(6.4, 0.0), V(6.4, 0.9), V(6.4, 0.9), V(5.8, 0.9), V(5.8, 0.9), V(5.8, 0.55), V(5.8, 0.55), V(0.0, 0.55)]), 28)
		k.lathe(s["water"], PackedVector2Array([V(5.8, 0.72), V(0.0, 0.72)]), 28)
	var y := 0.4 if small else -0.4
	for q: Array in [[4.0, 0.0, 1.2], [3.2, 1.2, 2.3], [2.5, 2.3, 3.2]]:
		k.taper(s["white"], _sq(q[0]), y + float(q[1]), _sq(float(q[0]) * 0.95), y + float(q[2]))
	k.lathe(s["white"], PackedVector2Array([V(1.75, y + 3.2), V(2.15, y + 4.4), V(2.25, y + 5.3), V(1.7, y + 6.1), V(0.8, y + 6.4)]), 18)
	k.bx(s["gold"], -0.85, y + 6.3, -0.85, 0.85, y + 7.1, 0.85, 0.08)
	for j in 7:
		k.lathe(s["gold"], PackedVector2Array([V(0.40 - 0.03 * j, y + 7.1 + 0.42 * j), V(0.78 - 0.085 * j, y + 7.2 + 0.42 * j), V(0.76 - 0.085 * j, y + 7.36 + 0.42 * j), V(0.34 - 0.03 * j, y + 7.52 + 0.42 * j)]), 12)
	k.ball(s["gold"], Vector3(0, y + 10.5, 0), 0.42, 10)


## THE BORROWED SUN: a mirror of bronze, hung so that a child can turn it
static func _mirror(k: Kit, s: Dictionary, small: bool) -> void:
	for x: float in [-1.0, 1.0]:
		k.tube(s["wood"], PackedVector3Array([Vector3(6.4 * x, 0, 1.8), Vector3(5.9 * x, 8.0, 0.0)]), 0.42 if small else 0.28, 6)
		k.tube(s["wood"], PackedVector3Array([Vector3(6.4 * x, 0, -3.4), Vector3(5.9 * x, 8.0, 0.0)]), 0.42 if small else 0.28, 6)
	k.push(Transform3D(Basis(Vector3.RIGHT, -0.42), Vector3(0, 7.9, 0)))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))      # (turned about +z)
	k.lathe(s["gold"], PackedVector2Array([V(5.2, 0.48), V(4.4, 0.34), V(2.4, 0.16), V(0.0, 0.10)]), 32)
	k.lathe(s["stone"], PackedVector2Array([V(0.0, -0.45), V(4.0, -0.25), V(5.6, -0.10), V(5.75, 0.25), V(5.6, 0.50), V(5.2, 0.48)]), 32)
	k.pop()
	k.pop()
	k.tube(s["wood"], PackedVector3Array([Vector3(-6.2, 7.9, 0), Vector3(-5.6, 7.9, 0)]), 0.35, 6)
	k.tube(s["wood"], PackedVector3Array([Vector3(6.2, 7.9, 0), Vector3(5.6, 7.9, 0)]), 0.35, 6)
	k.taper(s["rock"], _sq(7.0, 4.2), -0.4, _sq(6.6, 3.8), 0.3)


## THE TUSK GATE: whose they were was large
static func _tusks(k: Kit, s: Dictionary, _small: bool) -> void:
	for x: float in [-1.0, 1.0]:
		var pts := PackedVector3Array()
		var rr: Array = []
		for j in 12:
			var u := j / 11.0
			var a := lerpf(-0.45, 1.75, u)
			pts.append(Vector3((5.3 * cos(a) - 0.6 + (-1.0 if x > 0.0 else -0.6) * smoothstep(0.75, 1.0, u)) * x, 3.4 + 7.0 * sin(a) + (0.5 if x > 0.0 else 0.0) * u, 0.35 * x * u))
			rr.append(lerpf(0.72, 0.13, pow(u, 1.4)))
		k.tube(s["white"], pts, rr, 10, true)
		k.taper(s["stone"], F.box(3.1 * x - 1.5, -1.6, 3.1 * x + 3.1 * maxf(x, 0.0) + 0.1, 1.6) if x > 0.0 else F.box(-6.3, -1.6, -1.6, 1.6), 0.0, F.box(3.6, -1.2, 5.8, 1.2) if x > 0.0 else F.box(-5.8, -1.2, -2.6, 1.2), 1.7)
	k.taper(s["rock"], _sq(7.0, 2.6), -0.4, _sq(6.7, 2.3), 0.12)


## THE BLUE EYE: a spring that has built its own basins
static func _spring(k: Kit, s: Dictionary, small: bool) -> void:
	var q := [[0.0, 0.0, 12.0, 0.0, 1.1], [-1.2, -1.0, 9.6, 1.1, 2.3], [0.6, -1.9, 7.4, 2.3, 3.6], [-0.3, -2.6, 5.4, 3.6, 4.9], [0.2, -3.0, 3.8, 4.9, 6.2]]
	for j in q.size():
		var c: Array = q[j]
		var top := j == q.size() - 1
		var rows: Array = []
		for p: Array in [[1.02, 0.0], [1.0, 0.55], [1.05, 0.92], [1.0, 1.02], [0.93, 1.0], [0.88, 0.86]]:
			var row := PackedVector3Array()
			for i in 37:
				var a := TAU * (i % 36) / 36.0
				var r := float(c[2]) * float(p[0]) * (1.0 + 0.05 * sin(a * 3.0 + j * 2.0) + 0.03 * sin(a * 7.0 + j))
				row.append(Vector3(float(c[0]) + cos(a) * r, lerpf(c[3], c[4], p[1]), float(c[1]) + sin(a) * r * 0.86))
			rows.append(row)
		k.sheet(s["white"], rows, true, -1.0)
		var disc := PackedVector2Array()
		for i in 24:
			var a := TAU * i / 24.0
			disc.append(V(float(c[0]) + cos(a) * float(c[2]) * 0.93, float(c[1]) + sin(a) * float(c[2]) * 0.80))
		if Geometry2D.is_polygon_clockwise(disc):
			disc.reverse()
		k.flat(s["water"] if top or not small else s["white"], disc, lerpf(c[3], c[4], 0.90))


## THE STONE HERD: they stand with their backs to the wind. How many, is another matter
static func _herd(k: Kit, s: Dictionary, small: bool) -> void:
	var n := 11 if small else 41
	for j in n:
		var a := j * 2.39996
		var r := (3.4 if small else 9.0) * sqrt(float(j)) * (0.95 + 0.2 * F.rnd(j, 71))
		var h := lerpf(5.0, 13.6, F.rnd(j, 72)) * (1.0 if small else 0.9)
		if j == 0:
			h = 13.8
		var w := lerpf(1.1, 1.8, F.rnd(j, 73))
		k.push(Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, 0.05 * (F.rnd(j, 74) - 0.5)), Vector3(cos(a) * r, -0.3, sin(a) * r)))
		k.lathe(s["rock"], PackedVector2Array([V(w * 1.7, 0.0), V(w * 1.15, h * 0.18), V(w * 0.86, h * 0.45), V(w * 0.70, h * 0.70), V(w * 0.52, h * 0.80), V(w * 0.52, h * 0.80), V(w * 1.10, h * 0.84), V(w * 1.22, h * 0.91), V(w * 0.85, h * 0.985), V(0.0, h)]), 9)
		k.pop()
	if small:
		k.lathe(s["rock"], PackedVector2Array([V(13.0, -0.4), V(12.4, 0.1), V(0.0, 0.3)]), 24)


## THE ONE WITHOUT A FACE: forty-one metres, sitting, and they have not decided
static func _giant(k: Kit, s: Dictionary, small: bool) -> void:
	k.taper(s["white"], _sq(20.0, 13.0), 0.0, _sq(18.6, 11.8), 4.4)
	k.taper(s["gold"] if small else s["white"], _sq(19.2, 12.4), 4.4, _sq(19.2, 12.4), 5.4, {"bot": true})
	for x: float in [-1.0, 1.0]:      # legs, crossed
		k.tube(s["white"], PackedVector3Array([Vector3(4.6 * x, 9.0, -1.0), Vector3(13.6 * x, 8.4, 4.4), Vector3(12.4 * x, 7.2, 8.6), Vector3(-1.0 * x, 7.0, 10.2)]), [4.4, 4.2, 3.4, 2.2], 12, true)
		k.tube(s["white"], PackedVector3Array([Vector3(7.0 * x, 27.4, -1.2), Vector3(10.6 * x, 21.0, 0.0), Vector3(11.0 * x, 14.6, 4.0), Vector3(11.4 * x, 12.4, 8.4)]), [3.1, 2.6, 2.1, 1.5], 10, true)
	k.tube(s["white"], PackedVector3Array([Vector3(0, 5.6, -2.0), Vector3(0, 13.0, -2.0), Vector3(0, 20.0, -1.8), Vector3(0, 26.4, -1.6), Vector3(0, 29.2, -1.6), Vector3(0, 31.4, -1.4)]), [8.6, 7.6, 7.4, 8.2, 5.4, 2.9], 16, true)
	k.ball(s["white"], Vector3(0, 35.4, -1.0), 4.5, 20, 1.22)
	k.ball(s["white"], Vector3(0, 40.2, -1.6), 1.5, 12, 0.8)


## THE GOLDEN ROCK: about to fall
static func _rock(k: Kit, s: Dictionary, _small: bool) -> void:
	var rows: Array = []
	for i in 7:
		var u := i / 6.0
		var row := PackedVector3Array()
		for j in 21:
			var a := TAU * (j % 20) / 20.0
			var r := lerpf(9.4, 6.4, pow(u, 0.7)) * (1.0 + 0.10 * sin(a * 3.0 + u * 4.0) + 0.05 * sin(a * 8.0 + 2.0))
			row.append(Vector3(cos(a) * r - 1.2 * (1.0 - u), 8.6 * u, sin(a) * r * 0.84))
		rows.append(row)
	k.sheet(s["rock"], rows, true, -1.0)
	var lid := PackedVector2Array()
	for j in 20:
		lid.append(V((rows[6] as PackedVector3Array)[j].x, (rows[6] as PackedVector3Array)[j].z))
	if Geometry2D.is_polygon_clockwise(lid):
		lid.reverse()
	k.flat(s["rock"], lid, 8.6)
	k.ball(s["gold"], Vector3(4.0, 12.7, 0.6), 4.35, 22, 0.98)
	k.push(k.at(Vector3(3.6, 16.6, 0.6)))
	k.lathe(s["gold"], PackedVector2Array([V(1.25, 0.0), V(1.0, 0.8), V(0.42, 1.5), V(0.16, 2.6), V(0.0, 3.4)]), 12)
	k.pop()


## THE WATER ORGAN: fifteen spouts, and one long trough
static func _organ(k: Kit, s: Dictionary, small: bool) -> void:
	k.taper(s["white"], F.box(-12.4, -2.2, 12.4, 0.0), 0.0, F.box(-12.2, -1.9, 12.2, -0.25), 7.4)
	k.bx(s["gold"], -12.6, 7.4, -2.2, 12.6, 8.0, 0.10, 0.08)
	k.taper(s["wood"], F.box(-12.4, -2.1, 12.4, 0.05), 8.0, F.box(-11.8, -1.5, 11.8, -0.5), 8.9)
	for j in 15:
		var x := (j - 7) * 1.60
		var y := 3.0 + 2.9 * (1.0 - absf(j - 7) / 7.0)
		k.tube(s["gold"], PackedVector3Array([Vector3(x, y, -0.4), Vector3(x, y + 0.15, 0.7), Vector3(x, y - 0.15, 1.2)]), 0.30 if small else 0.20, 6, true)
		k.tube(s["water"], PackedVector3Array([Vector3(x, y - 0.2, 1.2), Vector3(x, lerpf(y, 1.3, 0.45), 1.75), Vector3(x, 1.0, 2.1)]), 0.17 if small else 0.10, 5)
	k.bx(s["stone"], -12.4, 0.0, 0.9, 12.4, 1.2, 1.35, 0.05, "b")
	k.bx(s["stone"], -12.4, 0.0, 3.0, 12.4, 1.2, 3.45, 0.05, "b")
	for e: float in [-1.0, 1.0]:
		k.bx(s["stone"], minf(12.0 * e, 12.45 * e), 0.0, 1.35, maxf(12.0 * e, 12.45 * e), 1.2, 3.0, 0.05, "b")
	k.flat(s["water"], F.box(-12.0, 1.35, 12.0, 3.0), 0.95)


## THE THOUSAND MASTS
static func _masts(k: Kit, s: Dictionary, small: bool) -> void:
	var n := 30 if small else 260
	for j in n:
		var a := j * 2.39996
		var r := (1.75 if small else 2.4) * sqrt(float(j) + 0.3)
		var h := lerpf(11.0, 18.6, F.rnd(j, 81)) * (1.0 - 0.25 * r / ((1.75 if small else 2.4) * sqrt(float(n))))
		var p := Vector3(cos(a) * r, -0.2, sin(a) * r)
		var tip := p + Vector3(0.5 * (F.rnd(j, 82) - 0.5), h, 0.5 * (F.rnd(j, 83) - 0.5))
		k.tube(s["wood"], PackedVector3Array([p, tip]), 0.17 if small else 0.07, 4)
		var w := 1.1 if small else 0.75      # (a cloth down its whole length, all blown one way)
		var t := p.lerp(tip, 0.30)
		for sd: float in [1.0, -1.0]:
			var nn := Vector3(0.12, 0, sd).normalized()
			k.quad(s["cloth"], t + nn * 0.01, t + Vector3(w, -0.15, 0.10) + nn * 0.01, tip + Vector3(w * 0.8, -0.5, 0.12) + nn * 0.01, tip + Vector3(0, -0.2, 0) + nn * 0.01, nn)
	if small:
		k.lathe(s["rock"], PackedVector2Array([V(10.5, -0.2), V(10.0, 0.2), V(0.0, 0.4)]), 24)
