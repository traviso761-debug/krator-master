extends RefCounted
## THE CHASM (2026-12-24). *But oh! that deep romantic chasm which slanted down the green hill athwart a cedarn cover! A savage place! as holy and enchanted
## as e'er beneath a waning moon was haunted by woman wailing for her demon-lover.*
## One image: a red gash with a white voice in it. The sandstone under the citadel lies open here, and at its head a stack of the same rock was left standing and cut into
## a mourner thirty-four metres high: a hood, a cape, a cloak down to the ground, every bed of the stone running on level through the folds. The cloak is empty. In the hood it is
## dark; and where there ought to be a body the river comes down. At sunset the Keeper turns it into a pipe, the Chasm falls silent, a house at her feet lights every lamp in the
## citadel, and in the empty cloak somebody sets down a light. One light: the noon sun straight down the length of it. Two ways over: a bridge of grass for
## officers, who swear their oath in the middle of it because it is not firm ground; a bridge of stone for soup. Under the kitchens' windows grow plants that
## eat flies. Zone axes: x east, z south, y the world's; the floor falls from -6.6 at the pool to -8.6 at the caves; the green hill is at 1.0, the palace's terrace at 4.5.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Garden := preload("res://citadel/cd_garden.gd")
const Bowl := preload("res://citadel/cd_z_bowl.gd")
const WARM := Color(1.0, 0.78, 0.50)
const COPE := "cu.#8b8475"               # what caps a wall here, and what a post wears
const WET := "gz.#143e46"
const EVE := {"role": "eve", "by": 0.0, "nogi": true}
const X0 := -17.1
const X1 := 18.2
const Z0 := -68.0
const Z1 := 76.0
const P := Vector2(-3.4, 56.0)           # the pool's middle
const POOL := -6.6
const LANDS := Vector2(-3.0, 61.3)       # where the river lands
const SHELF := -0.9                      # the lamp house's ledge, and the way behind the water
const KITCHEN := -20.0                   # where the kitchens' bridge goes over
const GRASS := -1.4                      # ... and the officers'
const TILE := 7.5
## how pale each forty-eighth of the stone's beds is: the pale ones are the hard ones, and stand out
const BEDS := [0.11, 0.26, 0.71, 0.96, 1.0, 0.97, 0.97, 0.79, 0.37, 0.22, 0.14, 0.2, 0.17, 0.08, 0.1, 0.14, 0.36, 0.75, 0.68, 0.73, 0.84, 0.83, 0.95, 0.88, 0.66, 0.41, 0.21, 0.1, 0.12, 0.17, 0.16, 0.16, 0.12, 0.15, 0.33,
	0.65, 0.83, 0.8, 0.72, 0.83, 0.79, 0.81, 0.81, 0.74, 0.17, 0.0, 0.11, 0.12]
## the foot of the rock, round from the caves' west jamb by the south to the east one: [x, z, where its ground ends (x, z), how far the top lies back]
const LOOP := [[-7.1, -58.9, -7.1, -68.0, 0.9], [-9.8, -58.5, -12.0, -68.0, 1.6], [-12.3, -56.2, -17.1, -68.0, 3.0], [-13.4, -51.0, -17.1, -52.0, 2.3], [-12.4, -43.0, -17.1, -43.0, 3.1], [-14.2, -36.0, -17.1, -36.0, 1.9],
	[-15.5, -32.0, -17.1, -32.0, 1.2], [-15.6, -25.0, -17.1, -25.0, 1.1], [-13.4, -22.4, -17.1, -22.4, 2.6], [-11.6, -20.0, -17.1, -20.0, 3.8], [-13.2, -12.0, -17.1, -12.0, 2.4], [-14.2, -4.0, -17.1, -4.0, 1.6], [-12.6, 5.0, -17.1, 5.0, 3.0], [-11.0, 13.0, -17.1, 13.0, 4.4],
	[-12.0, 21.0, -17.1, 21.0, 3.4], [-13.6, 29.0, -17.1, 29.0, 2.0], [-12.6, 37.0, -17.1, 37.0, 3.0], [-11.2, 44.0, -17.1, 44.0, 4.2], [-11.4, 50.0, -17.1, 52.0, 4.0], [-11.2, 56.0, -17.1, 62.0, 3.4],
	[-9.2, 61.4, -17.1, 76.0, 2.0], [-6.4, 63.5, -8.0, 76.0, 0.7], [-3.2, 64.0, -3.2, 76.0, 0.5], [0.4, 63.4, 3.0, 76.0, 0.6], [3.2, 61.0, 18.2, 76.0, 0.7], [4.6, 57.0, 18.2, 63.0, 0.5],
	[4.8, 51.0, 18.2, 53.0, 0.5], [5.6, 46.5, 18.2, 46.5, 1.6], [6.2, 43.0, 18.2, 43.0, 2.2], [6.3, 36.0, 18.2, 36.0, 2.2], [6.3, 28.0, 18.2, 28.0, 2.1], [6.3, 20.0, 18.2, 20.0, 2.3], [6.2, 12.0, 18.2, 12.0, 2.3],
	[5.6, 6.0, 18.2, 6.0, 2.9], [4.2, 1.0, 18.2, 1.0, 4.0], [2.6, -5.0, 18.2, -5.0, 5.4], [3.6, -12.0, 18.2, -12.0, 4.6], [2.4, -20.0, 18.2, -20.0, 5.8], [1.2, -27.0, 18.2, -27.0, 6.6], [2.8, -35.0, 18.2, -35.0, 5.4],
	[3.4, -43.0, 18.2, -43.0, 4.9], [2.2, -50.0, 18.2, -50.0, 5.8], [1.6, -54.8, 18.2, -58.0, 5.4], [0.4, -57.9, 18.2, -68.0, 3.0], [-0.9, -58.9, -0.9, -68.0, 0.9]]
## the stream's middle, and how high it stands along the way: four small steps between the pool and the dark
const STREAM := [Vector2(-3.2, 50.6), Vector2(-3.6, 48.4), Vector2(-4.6, 44), Vector2(-2.4, 37), Vector2(-4.8, 29.6), Vector2(-2.6, 22), Vector2(-3.8, 14), Vector2(-6.8, 6), Vector2(-7.6, -2), Vector2(-5.6, -9), Vector2(-7.2, -14.6),
	Vector2(-9.0, -20), Vector2(-9.6, -27), Vector2(-7.6, -35), Vector2(-5.8, -43), Vector2(-5.4, -51), Vector2(-5.0, -56), Vector2(-4.9, -60.5)]
const LEVEL := [[80.0, -6.6], [49.6, -6.6], [48.4, -7.05], [30.2, -7.18], [29.2, -7.42], [8.0, -7.53], [-13.6, -7.72], [-14.8, -8.05], [-40.0, -8.25], [-41.0, -8.5], [-62.0, -8.9]]
const PATHS := [[Vector2(5.0, 11.6), Vector2(4.4, 7), Vector2(3.0, 2.4), Vector2(0.4, -2.6), Vector2(-0.8, -8), Vector2(0.2, -14), Vector2(-1.0, -20), Vector2(-2.8, -27), Vector2(-2.0, -35), Vector2(-0.8, -43), Vector2(-1.8, -51), Vector2(-2.4, -56), Vector2(-2.5, -61)],
	[Vector2(4.4, 7), Vector2(3.2, 13), Vector2(2.7, 20), Vector2(2.6, 28), Vector2(2.9, 36), Vector2(2.6, 43), Vector2(1.2, 48.6)],
	[Vector2(3.0, 14.4), Vector2(-0.4, 15.0), Vector2(-3.8, 14.4), Vector2(-7.4, 13.0), Vector2(-9.2, 9.0), Vector2(-10.6, 2.0), Vector2(-11.4, -6.0), Vector2(-11.0, -13.0), Vector2(-10.9, -18.0)]]
## the terrace path: [from z, to z, height at the start, at the end]. Three flights of twelve, two ledges between them
const HOUSE := Vector2(6.6, 56.0)        # the lamp house, built into the bank, half of it over the water
const HR := 2.2
const HEARTHS := [113.4, 118.0, 122.6, 127.2, 131.8]      # where the kitchens' five fires look out (the world's z): cd_shell_palace cuts them in the terrace
const WALLWAY := [[46.6, 45.4, -0.9, -0.9], [45.4, 41.886, -0.9, -2.949], [41.886, 31.2, -2.949, -2.949], [31.2, 27.686, -2.949, -4.998], [27.686, 15.6, -4.998, -4.998], [15.6, 12.086, -4.998, -7.047]]

static var _ns: FastNoiseLite = null
static var _st: Garden.Near = null
static var _pa: Garden.Near = null
static var _side: Array = []            # for every quarter metre of z the two feet of the rock


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func _noise() -> FastNoiseLite:
	if _ns == null:
		_ns = FastNoiseLite.new()
		_ns.seed = 1797
		_ns.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
		_ns.frequency = 0.15
		_ns.fractal_octaves = 4
		_ns.fractal_gain = 0.48
	return _ns


static func _made() -> void:
	if _st != null:
		return
	_st = Garden.Near.new(Rect2(-19, -70, 40, 148), 0.25)
	_st.add(Garden.snake(STREAM, 0.5), 12.0)
	_pa = Garden.Near.new(Rect2(-19, -70, 40, 148), 0.25)
	for l: Array in PATHS:
		_pa.add(Garden.snake(l, 0.5), 5.0)
	_side = []
	var st := stations(0.4)
	for j in 500:
		var z := -59.0 + j * 0.25
		var xw := 99.0
		var xe := 99.0
		for i in st.size() - 1:
			var a: Vector2 = st[i][0]
			var b: Vector2 = st[i + 1][0]
			if (a.y - z) * (b.y - z) <= 0.0 and absf(a.y - b.y) > 1e-6:
				var x := lerpf(a.x, b.x, (z - a.y) / (b.y - a.y))
				if b.y > a.y:
					xw = x if xw > 90.0 else minf(xw, x)
				else:
					xe = x if xe > 90.0 else maxf(xe, x)
		_side.append(v2(xw, xe) if xw < 90.0 and xe < 90.0 else v2(9.0, -9.0))


## the rock's foot in steps: [place, outward, where its ground ends, how far back its top lies]
static func stations(step: float) -> Array:
	var pts := PackedVector2Array()
	var more: Array = []
	for j in LOOP.size() - 1:
		var q0: Array = LOOP[maxi(j - 1, 0)]
		var q1: Array = LOOP[j]
		var q2: Array = LOOP[j + 1]
		var q3: Array = LOOP[mini(j + 2, LOOP.size() - 1)]
		var a := v2(q1[0], q1[1])
		var b := v2(q2[0], q2[1])
		var n := maxi(1, roundi(a.distance_to(b) / step))
		for t in n:
			var u := float(t) / n
			pts.append(a.cubic_interpolate(b, v2(q0[0], q0[1]), v2(q3[0], q3[1]), u))
			more.append([v2(lerpf(q1[2], q2[2], u), lerpf(q1[3], q2[3], u)), lerpf(q1[4], q2[4], u)])
	pts.append(v2(LOOP[-1][0], LOOP[-1][1]))
	more.append([v2(LOOP[-1][2], LOOP[-1][3]), float(LOOP[-1][4])])
	var out: Array = []
	for j in pts.size():
		var d := (pts[mini(j + 1, pts.size() - 1)] - pts[maxi(j - 1, 0)]).normalized()
		if j == 0 or j == pts.size() - 1:
			d = v2(-1, 0)
		out.append([pts[j], v2(-d.y, d.x), more[j][0], more[j][1]])
	return out


## a bed's own height at a place (cd_rock.gdshader has the same)
static func bed_y(p: Vector3) -> float:
	return p.y + 0.45 * sin(p.z * 0.045 + 0.6) + 0.25 * sin(p.x * 0.11)


static func hard(p: Vector3) -> float:
	var v := fposmod(-bed_y(p) / TILE, 1.0) * 48.0
	var i := int(v)
	return lerpf(float(BEDS[i % 48]), float(BEDS[(i + 1) % 48]), v - i)


static func water(z: float) -> float:
	for j in LEVEL.size() - 1:
		if z >= float(LEVEL[j + 1][0]):
			return lerpf(LEVEL[j + 1][1], LEVEL[j][1], (z - float(LEVEL[j + 1][0])) / (float(LEVEL[j][0]) - float(LEVEL[j + 1][0])))
	return LEVEL[-1][1]


## the bridge of soup: how high its way lies
static func lane(x: float) -> float:
	return lerpf(-2.5, 0.0, clampf((x + 20.0) / 39.0, 0.0, 1.0))


## the walk along the green hill
static func yw(z: float) -> float:
	var y := lerpf(-0.9, 1.0, smoothstep(-66.0, -47.0, z))
	return lerpf(lane(13.6), y, smoothstep(1.8, 13.0, absf(z - KITCHEN)))


## the ground above the rock
static func top(x: float, z: float) -> float:
	var nb := _noise().get_noise_2d(x * 1.9, z * 1.9)
	if (z > 63.2 and z < 66.4 and x > -8.8 or z > 46.7 and z <= 63.2 and x > 3.0) and x < 8.6:
		return SHELF
	if x > -7.2 and x < 1.2 and z >= 66.4 and z < 72.4:      # (where the room behind the water is)
		return SHELF - 0.35
	if x > 3.0 or z > 66.0 and x > 0.0:
		var y := yw(z)
		var gap := 1.0
		for q: Array in [[GRASS, 1.8], [48.0, 1.5]]:
			gap = minf(gap, smoothstep(float(q[1]), float(q[1]) + 1.8, absf(z - float(q[0]))))
		gap *= smoothstep(2.0, 5.0, absf(z - KITCHEN)) * smoothstep(-66.0, -58.0, z) * (1.0 - smoothstep(62.0, 66.0, z))
		y += smoothstep(12.0, 9.8, x) * gap * (0.95 + 1.1 * nb) + smoothstep(15.6, 17.6, x) * 0.12 * (1.0 + nb)
		return lerpf(minf(lane(x) - 0.02, y), y, smoothstep(1.75, 2.1, absf(z - KITCHEN)))
	var w := lerpf(-0.95 + 0.3 * nb, -3.35 + 0.4 * nb, smoothstep(-65.0, -60.0, z))
	return lerpf(w, 1.10 + 0.25 * nb, smoothstep(60.0, 64.5, z))


## the floor of it
static func floor_y(x: float, z: float) -> float:
	_made()
	var w := water(z)
	var s := _st.at(x, z)
	var nb := _noise().get_noise_2d(x * 3.0 + 50.0, z * 3.0)
	var y := w + 0.14 + 0.36 * smoothstep(1.1, 2.6, s) + 0.75 * smoothstep(3.0, 8.0, s) + 0.34 * nb * smoothstep(1.2, 2.4, s)
	y = lerpf(w - 0.40, y, smoothstep(0.62, 1.30, s))
	var on := w + lerpf(0.26, 0.47, smoothstep(-58.0, -50.0, z))
	y = lerpf(on, y, maxf(smoothstep(0.75, 2.0, _pa.at(x, z)), 1.0 - smoothstep(0.9, 1.5, s)))
	var d := v2(x, z).distance_to(P)
	if d < 8.6 and z > 47.0:
		y = lerpf(POOL - 1.3, maxf(y, POOL + 0.10 + 0.25 * maxf(nb, 0.0)), smoothstep(5.2, 6.9, d + 0.9 * nb))
		if s < 1.3:
			y = minf(y, lerpf(w - 0.40, y, smoothstep(0.62, 1.30, s)))
		y = minf(y, lerpf(POOL - 1.1, y, smoothstep(1.7, 2.9, v2(x, z).distance_to(LANDS))))      # (what the fall has dug)
	return y


## what one walks on: the floor, the ground above, between them a wall one cannot climb
static func land(x: float, z: float) -> float:
	_made()
	var j := clampi(roundi((z + 59.0) * 4.0), 0, _side.size() - 1)
	var q: Vector2 = _side[j]
	var d := maxf(q.x - x, x - q.y)
	if q.x > q.y:
		d = 9.0
	if z < -58.9:      # (into the caves one may go)
		d = maxf(maxf(-7.0 - x, x + 1.0), 0.0) if z > -62.0 else 9.0
		if d <= 0.0:
			return floor_y(x, -58.9)
	elif z > 64.0:
		var e: Vector2 = _side[clampi(roundi((63.5 + 59.0) * 4.0), 0, _side.size() - 1)]
		d = maxf(maxf(e.x - x, x - e.y), (z - 64.0) * 3.0)
	if d <= 0.0:
		return floor_y(x, z)
	return minf(top(x, z), floor_y(clampf(x, -14.0, 6.0), clampf(z, -58.9, 63.0)) + d * 3.4)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	z.set_meta("start", [Vector3(13.6, 1.05, 4.0), 40.0])
	_ns = null
	_st = null
	_made()
	_rock(z, k)
	_floor(z, k)
	_river(z, k)
	_her(z, k)
	_behind(z, k)
	_second(z, k)
	_lamphouse(z, k)
	_wallway(z, k)
	_grass(z, k)
	_soup(z, k)
	_kitchens(z, k)
	_athwart(z, k)
	_waiting(z, k)
	_hill(z, k)
	_ropes(k)
	_cover(z, k)


# ------------------------------------------------------------------ the rock
static func _off(p: Vector3, h: float, wd: float, over: float) -> float:
	var ns := _noise()
	var o := wd * (0.16 * h + 0.42 * smoothstep(0.34, 0.45, h) + 0.42 * smoothstep(0.70, 0.80, h))      # it goes up in two great steps
	o += 0.40 * (0.45 - hard(p))      # (a soft bed lies back, a hard one stands out)
	o -= 0.85 * ns.get_noise_3d(p.x, p.y * 1.5, p.z) + 0.30 * absf(ns.get_noise_3d(p.x * 3.1, p.y * 1.2, p.z * 3.1 + 40.0))
	o += 0.55 * exp(-pow((over - 0.55) / 0.55, 2.0))      # what the river has cut away at its foot
	return o


static func _rock(z: Node3D, k: Cd) -> void:
	const K := 32
	var st := stations(0.8)
	var ups: Array = []      # one line up the rock for every step along its foot
	var brink := PackedVector2Array()
	for q: Array in st:
		var p: Vector2 = q[0]
		var n: Vector2 = q[1]
		var wd: float = q[3]
		var g := floor_y(p.x, p.y)
		var e := p + n * wd
		var T := top(e.x, e.y)
		var line := PackedVector3Array()
		for r in K + 1:
			var y := lerpf(g - 0.9, T, float(r) / K)
			var h := clampf((y - g) / maxf(T - g, 0.1), 0.0, 1.0)
			var at := Vector3(p.x, y, p.y)
			var o := _off(at + Vector3(n.x, 0, n.y) * wd * h, h, wd, y - water(p.y))
			o = lerpf(wd, o, 1.0 - smoothstep(0.90, 1.0, h))      # (the brink itself is where it is said to be)
			line.append(at + Vector3(n.x, 0, n.y) * o)
		ups.append(line)
		brink.append(e)
	k.sheet("rockb", _turned(ups), false, -1.0)
	# over the caves' mouth
	var a: Array = st[-1]
	var b: Array = st[0]
	var over: Array = []
	for r in K + 1:
		var row := PackedVector3Array()
		for c in 25:
			var u := c / 24.0
			var p := (a[0] as Vector2).lerp(b[0], u)
			var g := floor_y(p.x, p.y)
			var T := top(p.x, p.y - 0.9)
			var arch := -8.5 + 4.25 * pow(maxf(1.0 - pow(absf(u * 2.0 - 1.0), 2.7), 0.0), 1.0 / 2.1)
			var y0 := maxf(g - 0.9, arch) if c > 0 and c < 24 else g - 0.9
			var y := lerpf(y0, T, float(r) / K)
			var h := clampf((y - g) / maxf(T - g, 0.1), 0.0, 1.0)
			var at := Vector3(p.x, y, p.y)
			var o := lerpf(0.9, _off(at + Vector3(0, 0, -1) * 0.9 * h, h, 0.9, y - water(p.y)), 1.0 - smoothstep(0.90, 1.0, h))
			o = lerpf(o, -0.25 + 0.2 * sin(u * 17.0), (1.0 - smoothstep(0.0, 0.16, float(r) / K)) * smoothstep(0.0, 0.12, u) * smoothstep(1.0, 0.88, u))
			row.append(at + Vector3(0, 0, -1) * o)
		over.append(row)
	k.sheet("rockb", over, false, -1.0)
	var lip: Array = []
	var l0: PackedVector3Array = over[0]
	for j in 3:
		var row := PackedVector3Array()
		for q in l0:
			row.append(Vector3(q.x, q.y, lerpf(q.z, -62.2, j / 2.0)))
		lip.append(row)
	k.sheet("rockb", lip, false, 1.0)
	# from the brink out: moss, and on the hill's side grass. (Where the ledge under the hill ends in a wall two rows lie close together)
	const FAR := [0.0, 0.05, 0.11, 0.18, 0.26, 0.35, 0.45, 0.56, 0.68, 0.80, 0.90, 1.0]
	var east := -1
	var on := -1
	for j in st.size():
		var p: Vector2 = st[j][0]
		if east < 0 and p.x > 3.0:
			east = j
		if east >= 0 and on < 0 and p.y < 46.7:
			on = j
	var outs: Array = []
	for j in st.size():
		var e: Vector2 = st[j][2]
		var line := PackedVector3Array()
		var step := -1.0      # how far along the ledge's wall stands
		if j < on and brink[j].x > -8.6:
			var d := e - brink[j]
			step = 1.0
			if d.x > 0.01:
				step = minf(step, (8.6 - brink[j].x) / d.x)
			if d.y > 0.01:
				step = minf(step, (66.4 - brink[j].y) / d.y)
		for r in 12:
			var t: float = FAR[r]
			if step > 0.0:
				var s0 := step - 0.06 / brink[j].distance_to(e)
				t = s0 * r / 4.0 if r < 5 else lerpf(step + 0.02 / brink[j].distance_to(e), 1.0, (r - 5) / 6.0)
			elif e.x < -16.0 and e.y < 60.0:
				t = r / 11.0
			var p := brink[j].lerp(e, t)
			line.append(Vector3(p.x, top(p.x, p.y), p.y))
		outs.append(line)
	var all := _turned(outs)
	for q: Array in [["rockb", 0, east, 0, 11], ["rockb", east, on, 0, 5], ["lawn", east, on, 5, 11], ["rockb", on, st.size() - 1, 0, 3], ["lawn", on, st.size() - 1, 3, 11]]:
		var some: Array = []
		for r in range(int(q[3]), int(q[4]) + 1):
			some.append((all[r] as PackedVector3Array).slice(int(q[1]), int(q[2]) + 1))
		k.sheet(str(q[0]), some, false, -1.0)
	# over the caves the ground goes on
	var cap: Array = []
	for r in 8:
		var row := PackedVector3Array()
		for c in 25:
			var u := c / 24.0
			var p := (a[0] as Vector2).lerp(b[0], u) + v2(0, -0.9)
			p.y = lerpf(p.y, Z0, r / 7.0)
			row.append(Vector3(p.x, top(p.x, p.y), p.y))
		cap.append(row)
	k.sheet("rockb", cap, false, -1.0)
	Garden.floor_(z, -17.5, -68.5, 18.5, 76.5, 0.5, land, "Chasm")


## lines made one way, taken the other: row r holds the r-th point of every line
static func _turned(lines: Array) -> Array:
	var out: Array = []
	for r in (lines[0] as PackedVector3Array).size():
		var row := PackedVector3Array()
		for l: PackedVector3Array in lines:
			row.append(l[r])
		out.append(row)
	return out


static func _floor(z: Node3D, k: Cd) -> void:
	var rows: Array = []
	for j in 250:
		var w := -59.6 + j * 0.5
		var row := PackedVector3Array()
		for i in 49:
			var x := -15.6 + i * 0.5
			row.append(Vector3(x, floor_y(x, w), w))
		rows.append(row)
	k.sheet("rockb", rows, false, -1.0)
	# the way along it: flat stones out of the same beds, set in the shingle
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for l: Array in PATHS:
		var line := Garden.snake(l, 0.4)
		var L := Garden.long(line)
		var s := 0.5
		while s < L - 0.3:
			var q := Garden.along(line, s)
			var p: Vector2 = q[0]
			var d: Vector2 = q[1]
			for t: float in ([-0.34, 0.36] if rng.randf() < 0.55 else [0.0]):
				var at := p + d.orthogonal() * (t + rng.randf_range(-0.06, 0.06))
				if _st.at(at.x, at.y) < 0.9:
					continue
				var up := Vector3(floor_y(at.x - 0.3, at.y) - floor_y(at.x + 0.3, at.y), 0.6, floor_y(at.x, at.y - 0.3) - floor_y(at.x, at.y + 0.3)).normalized()
				k.put(_flag(k, rng.randi() % 5, "rockd"), Transform3D(Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(1, 1, 1) * (1.0 if t != 0.0 else 1.45)), Vector3(at.x, floor_y(at.x, at.y) + 0.03, at.y)))
			s += rng.randf_range(0.62, 0.78)
	# where the third way crosses the water: seven stepping stones
	for j in 6:
		var t := j / 5.0
		var p := v2(lerpf(-1.9, -5.7, t), lerpf(14.9, 13.7, t))
		k.put(_flag(k, j, "rockd"), Transform3D(Basis(Vector3.UP, j * 2.1).scaled(Vector3(1.25, 6.0, 1.25)), Vector3(p.x, water(p.y) + 0.13, p.y)))
		k.sol_cyl(Vector3(p.x, water(p.y) - 0.5, p.y), 0.36, 0.63)
	# what has come down from the brink
	for q: Array in [[-10.2, 31.0, 1.9], [-8.6, 33.4, 1.1], [0.6, 24.6, 1.2], [-0.2, 41.5, 1.5], [-9.4, 40.0, 2.2], [-8.0, 46.0, 1.6], [2.4, -9.6, 1.3], [-10.6, 20.5, 1.8], [-1.0, 9.8, 1.0], [-4.6, -30.8, 1.1], [0.9, -30.6, 2.0],
			[-9.8, -40.6, 1.9], [1.5, -47.0, 1.5], [-9.6, -52.8, 2.1], [-1.4, 32.6, 0.9], [-5.9, 25.0, 0.8], [-4.9, -4.6, 0.8], [-10.2, 25.8, 1.0], [-8.8, -10.2, 1.0], [2.9, 49.8, 1.3], [-9.0, 50.4, 1.9]]:
		var s: float = q[2]
		var y := floor_y(q[0], q[1])
		k.put(Garden.boulder(k, int(absf(float(q[0]) * 7.0)), "rockd"), Transform3D(Basis(Vector3.UP, float(q[1])).scaled(Vector3(s * 1.5, s * 1.15, s * 1.35)), Vector3(q[0], y - 0.05, q[1])))
		k.sol_cyl(Vector3(q[0], y - 0.2, q[1]), s * 0.66, s * 0.42 + 0.2)
	for j in 260:
		var x := rng.randf_range(-13.5, 4.5)
		var w := rng.randf_range(-58.0, 50.0)
		var s := rng.randf_range(0.10, 0.42)
		if _pa.at(x, w) < 0.9 or _st.at(x, w) > 4.0 and rng.randf() < 0.5:
			continue
		k.put(Garden.boulder(k, j, "rockd"), Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(s * 1.4, s, s * 1.2)), Vector3(x, floor_y(x, w) - s * 0.06, w)))


## a flat stone about half a metre across, its top at 0
static func _flag(k: Cd, j: int, key: String) -> String:
	var nm := "flag_%s_%d" % [key, j % 5]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var l := PackedVector2Array()
	var n := 6 + j % 3
	for i in n:
		var a := TAU * i / n
		l.append(v2(cos(a), sin(a)) * (0.30 + 0.05 * sin(i * 2.4 + j * 1.7)))
	p.taper(key, l, -0.16, Cd.scaled(l, 0.94), 0.0, {"bot": false})
	return nm


# ------------------------------------------------------------------ the water
static func _river(z: Node3D, k: Cd) -> void:
	var line := Garden.snake(STREAM, 0.6)
	var ys: Array = []
	for p in line:
		ys.append(water(p.y))
	Flow.ribbon(k, "wa.brook", line, 2.5, ys)
	k.flat("wa.tarn", Cd.ring(40, 7.6, P), POOL)
	var f := Flow.new()
	for q: Array in [[49.0, 0.44, -3.5], [29.7, 0.24, -4.7], [-14.2, 0.33, -7.1], [-40.5, 0.25, -6.3]]:      # the four small steps
		var zz: float = q[0]
		var e := PackedVector3Array()
		for j in 9:
			e.append(Vector3(float(q[2]) - 1.1 + 2.2 * j / 8.0, water(zz + 0.7) + 0.02, zz + 0.42 + 0.18 * sin(j * 1.9)))
		f.sheet(e, Vector3(0, 0.15, -1.1), water(zz - 0.8), {"seg": 6, "dense": 0.8, "air": 0.45, "grain": 1.8})
		Flow.foam(z, Vector3(q[2], water(zz - 0.9) + 0.03, zz - 0.45), 1.25)
	f.build(z, "Steps", {"rate": 1.1, "opacity": 0.85, "far": 90.0})
	# the Roar: inside the cloak, by day (what is turned off with the sun hangs from one node)
	var roar := Node3D.new()
	roar.name = "Roar"
	z.add_child(roar)
	var tears := Node3D.new()
	tears.name = "Weeping"
	z.add_child(tears)
	var lip := Vector3(HERX, TOP_ - 0.05, 63.25)      # (over that it is dark: one sees it come out of nothing)
	var g := Flow.new()
	for q: Array in [[0.0, 0.46, 0.0, -0.62, 0.90, 0.24, 1.2], [0.05, 0.36, 0.03, -0.50, 0.60, 0.55, 2.1], [-0.26, 0.24, -0.20, -0.58, 0.50, 0.50, 1.7], [0.28, 0.20, 0.18, -0.54, 0.50, 0.55, 1.6]]:
		var edge := PackedVector3Array()
		for j in 13:
			var t := j / 12.0 * 2.0 - 1.0
			edge.append(lip + Vector3(float(q[0]) + float(q[1]) * t, 0.0, 0.10 * t * t + 0.05 * sin(j * 1.7 + float(q[0]) * 9.0)))
		g.sheet(edge, Vector3(q[2], 0.0, q[3]), POOL, {"seg": 28, "dense": q[4], "air": q[5], "grain": q[6]})
	var rng := RandomNumberGenerator.new()
	rng.seed = 9
	for j in 26:
		g.arc(lip + Vector3(rng.randf_range(-0.5, 0.5), 0.0, rng.randf_range(-0.1, 0.2)), Vector3(rng.randf_range(-0.34, 0.34), 0.0, -rng.randf_range(0.30, 0.95)), POOL, 0.035, rng.randf_range(0.07, 0.19), 5, 18)
	g.build(z, "Fall", {"rate": 1.0, "opacity": 0.92, "far": 900.0, "on": roar})
	var foot := Vector3(LANDS.x, POOL, LANDS.y + 0.45)
	for q: Array in [[Vector3(0, 0.04, 0), 2.4], [Vector3(-1.1, 0.05, -0.5), 1.6], [Vector3(1.2, 0.05, -0.6), 1.5], [Vector3(0.2, 0.05, -2.0), 1.9]]:
		Flow.foam(z, foot + (q[0] as Vector3), q[1]).reparent(roar, false)
	for q: Array in [[Vector3(0, 0.1, 0), 1.5, {"amount": 420, "wide": 1.0, "spread": 58.0, "size": 0.42, "far": 110.0}], [Vector3(0, 0.3, -0.6), 3.0, {"amount": 260, "wide": 1.3, "spread": 40.0, "size": 0.30, "far": 90.0, "more": 0.6}]]:
		Flow.spray(z, foot + (q[0] as Vector3), q[1], q[2]).reparent(roar, false)
	for q: Array in [[Vector3(0, 0.9, -1.0), 2.8, 26, 3.8, 0.12], [Vector3(0, 5.0, 0.3), 0.9, 14, 2.6, 0.10], [Vector3(0, 0.7, -5.0), 3.6, 16, 4.4, 0.06]]:
		Garden.steam(z, foot + (q[0] as Vector3), q[1], {"n": q[2], "size": q[3], "up": 0.55, "a": q[4]}).reparent(roar, false)
	# by night the cloak drips for some hours: from the hood, from its two edges
	var w := Flow.new()
	for q: Array in [[0.0, 25.4, 0.0], [-0.95, 22.0, 0.0], [1.02, 22.3, 0.0], [-0.58, 14.5, 0.1], [0.62, 12.6, 0.1], [-0.98, 9.4, 0.1], [1.42, 6.2, 0.1], [-1.80, 1.6, 0.1]]:
		var y: float = q[1]
		var s := -1.0 if float(q[0]) < 0.0 else 1.0
		var c := _cut(s, y)
		var from := her(s, c[4], y, c) if y < 25.0 else Vector3(HERX, y + 0.35, c[1] - c[2] + 0.12)
		w.arc(from + Vector3(0, -0.05, -0.06), Vector3(0, 0, -0.05), POOL, 0.012, 0.018, 4, 16)
		Flow.foam(z, Vector3(from.x, POOL + 0.03, from.z - 0.2), 0.34).reparent(tears, false)
	w.build(z, "Tears", {"rate": 0.8, "opacity": 0.55, "far": 120.0, "on": tears})
	tears.visible = false
	# ... and where a body ought to be there is a light
	k.sb(COPE, HERX - 0.21, SHELF, 64.62, HERX + 0.21, SHELF + 0.52, 65.04, 0.03, "b")
	for q: Array in [[0.0, 0.0], [-0.13, 0.10], [0.12, 0.11]]:
		k.put(Bowl._cup(k), Transform3D(Basis.IDENTITY, Vector3(HERX + float(q[0]), SHELF + 0.52, 64.78 + float(q[1]))))
	z.omni(Vector3(HERX, SHELF + 0.95, 64.55), WARM, 2.6, 15.0, {"role": "eve", "by": 0.0, "nogi": true, "shadow": true, "cube": true, "size": 0.04})
	z.thing({"id": "chasm.light", "p": Vector3(HERX, SHELF + 0.8, 65.0), "kind": "look", "reach": 1.8})
	var t := [0.0]
	var house: Node = z.get("host")
	z.tick(func(dt: float) -> void:
		t[0] = float(t[0]) - dt
		if float(t[0]) > 0.0 or house == null:
			return
		t[0] = 1.0
		var dark := float((house.get("daylight") as Dictionary).get("dark", 0.0))
		roar.visible = dark < 0.5
		tears.visible = dark >= 0.5)
	for j in 3:
		k.flat("mist.%d" % (j + 1), Cd.ring(40, 9.5 + 2.0 * j, v2(P.x, P.y - 1.5 * j)), POOL + 0.35 + 0.50 * j)
	Garden.bow(z, Vector3(HERX, 1.0, 57.0), Vector3(10.0, 11.0, 8.0), 0.05)
	z.thing({"id": "chasm.fall", "p": Vector3(0.9, POOL + 1.6, 49.0), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the one who wails
## The rock at the Chasm's head was left standing and has been cut into a mourner, as they stand round the tombs of kings: a cloak down to the ground, a cape, a hood drawn
## forward over a bowed head. It is thirty-four metres high, and every bed of the red stone runs on level through all its folds, so that by daylight and from far away it is a cliff.
## There is nobody in it. The hood is dark all the way back; the hands that hold the cloak together do so from inside; and from there down it stands open, and where there
## ought to be a body the river comes down. Behind, where nobody looks but the masons, it was never finished: there it is still the rock.
const HERX := -3.0
## from the water up: [y, half her width, the middle of that oval (z), how far its front stands before that, how far its back behind]
const HER := [[-7.9, 6.30, 66.6, 5.35, 4.0], [-4.0, 5.92, 66.5, 4.95, 4.0], [0.0, 5.52, 66.4, 4.62, 4.0], [4.0, 5.16, 66.2, 4.40, 4.0], [8.0, 4.90, 65.95, 4.30, 4.0], [12.0, 4.66, 65.65, 4.36, 4.0], [15.0, 4.44, 65.3, 4.42, 4.0],
	[17.0, 4.24, 64.95, 4.46, 3.9], [18.6, 3.94, 64.55, 4.42, 3.8], [19.6, 3.58, 64.15, 4.30, 3.6], [20.4, 3.18, 63.75, 4.12, 3.4], [21.4, 2.78, 63.15, 3.92, 3.2], [22.6, 2.60, 62.55, 3.98, 3.15], [23.6, 2.57, 62.15, 4.10, 3.1],
	[24.6, 2.50, 61.85, 4.22, 3.0], [25.4, 2.32, 61.7, 4.18, 2.85], [26.2, 1.98, 61.65, 3.86, 2.55], [27.0, 1.44, 61.75, 3.10, 2.05], [27.6, 0.92, 61.95, 2.05, 1.45], [28.0, 0.46, 62.15, 1.05, 0.80], [28.2, 0.02, 62.3, 0.03, 0.03]]
## how far it stands open, half: the cloak, the cape (closed), the hood
const OPEN := [[-7.9, 2.95], [-2.0, 2.52], [2.0, 2.20], [6.0, 1.82], [9.6, 1.34], [12.4, 0.90], [14.2, 0.80], [14.9, 0.60], [15.25, 0.0], [20.45, 0.0], [20.9, 0.42], [21.6, 0.96], [22.6, 1.42], [23.6, 1.60], [24.4, 1.54], [25.1, 1.28],
	[25.7, 0.88], [26.2, 0.44], [26.5, 0.0], [28.2, 0.0]]
const WAY := 1.76                        # under this the way behind the water goes through her: the cloak's hem is lifted there
const WAY0 := 64.12
const TOP_ := 19.2                       # how high she is hollow

static var _pl: Array = []               # for each side the folds' own measures
static var _sky := 1.0                   # how much of the sky the last place asked for sees between the folds


## between the rows of a table, smoothly and without overshooting
static func _between(T: Array, y: float, q: int) -> float:
	var n := T.size()
	var i := 0
	while i < n - 2 and y > float(T[i + 1][0]):
		i += 1
	var y0: float = T[i][0]
	var h := float(T[i + 1][0]) - y0
	var a: float = T[i][q]
	var b: float = T[i + 1][q]
	var m := (b - a) / h
	var m0 := m
	var m1 := m
	if i > 0:
		var p := (a - float(T[i - 1][q])) / (y0 - float(T[i - 1][0]))
		m0 = 2.0 * p * m / (p + m) if p * m > 1e-9 else 0.0
	if i < n - 2:
		var p := (float(T[i + 2][q]) - b) / (float(T[i + 2][0]) - float(T[i + 1][0]))
		m1 = 2.0 * p * m / (p + m) if p * m > 1e-9 else 0.0
	var t := clampf((y - y0) / h, 0.0, 1.0)
	var t2 := t * t
	var t3 := t2 * t
	return a * (2.0 * t3 - 3.0 * t2 + 1.0) + m0 * h * (t3 - 2.0 * t2 + t) + b * (3.0 * t2 - 2.0 * t3) + m1 * h * (t3 - t2)


## how she is cut at the height y, on the side s: [half width, middle, before, behind, the angle at which the edge of the cloth stands]
static func _cut(s: float, y: float) -> PackedFloat32Array:
	var W := _between(HER, y, 1)
	var r := _between(OPEN, y, 1)
	if y < 14.5:      # (an edge that long does not hang straight)
		r += smoothstep(14.5, 8.0, y) * (0.13 * sin(y * 0.83 + s * 1.3) + 0.05 * sin(y * 2.1 + s * 2.0))
	return PackedFloat32Array([W, _between(HER, y, 2), _between(HER, y, 3), _between(HER, y, 4), asin(clampf(r / maxf(W, 0.02), 0.0, 0.98))])


## a place on her: s which side (1 east), th the angle from straight before her round to straight behind, y how high
static func her(s: float, th: float, y: float, c: PackedFloat32Array) -> Vector3:
	var back := th > PI * 0.5
	var D := c[3] if back else c[2]
	var n := v2(sin(th) / maxf(c[0], 0.05), -cos(th) / maxf(D, 0.05)).normalized()
	return Vector3(HERX + s * (c[0] * sin(th)), y, c[1] - D * cos(th)) + Vector3(s * n.x, 0, n.y) * _cloth(s, th, y, c)


## what the cloth does, in metres outward
static func _cloth(s: float, th: float, y: float, c: PackedFloat32Array) -> float:
	var ns := _noise()
	if _pl.is_empty():
		for q in 2:
			var rng := RandomNumberGenerator.new()
			rng.seed = 311 + q * 77
			var up := PackedFloat32Array()
			var dn := PackedFloat32Array()
			var at := PackedFloat32Array()
			for j in 16:
				up.append(rng.randf_range(-1.0, 1.0))
				dn.append(rng.randf_range(0.30, 1.15))
				at.append(rng.randf_range(6.0, 15.5))
			_pl.append([up, dn, at])
	var P: Array = _pl[0 if s > 0.0 else 1]
	var a := (th - c[4]) / (PI * 0.5 - c[4])      # 0 the edge, 1 her side
	var x := c[0] * sin(th)
	var hem := 15.15 + 1.75 * a + 0.28 * sin(a * 8.5 + s) + 0.12 * sin(a * 21.0)      # the cape's lower edge: higher over the arms than in front
	var cape := smoothstep(hem - 0.05, hem + 0.12, y)
	var o := 0.0
	# the cloak: pipes that begin under the cape or lower down, each with its own depth, and go deeper all the way to the ground
	var q := (a + 0.040 * sin(5.3 * a + s * 1.1) + 0.022 * sin(12.7 * a + 2.0) + 0.035 * ns.get_noise_2d(y * 0.55, s * 40.0) + 0.012 * ns.get_noise_2d(y * 1.7, a * 9.0 + s * 20.0)) * 8.2 + 0.32
	var i := clampi(roundi(q), 0, 15)
	var j := clampi(floori(q), 0, 15)
	var p := pow(absf(cos(PI * q)), 0.72)
	var full := lerpf(0.42, 0.92, smoothstep(13.0, -6.0, y))
	var go := lerpf(0.10, 1.0, smoothstep(float(P[2][j]) + 2.5, float(P[2][j]) - 5.0, y))
	o += (1.0 - cape) * lerpf(0.20 * float(P[0][i]) * smoothstep(16.0, 4.0, y), -full * float(P[1][j]) * go, 1.0 - p)
	_sky = 1.0 - (1.0 - cape) * smoothstep(0.15, 1.0, 1.0 - p) * clampf(full * float(P[1][j]) * go * 1.25, 0.0, 0.92)
	# her arms are folded under it: a long rise from the elbow to the breast, from which it all hangs
	var line := 9.3 + 3.3 * clampf(1.0 - a / 0.80, 0.0, 1.0)
	o += 0.62 * exp(-pow((y - line) / (1.35 if y > line else 2.4), 2.0)) * smoothstep(-0.10, 0.16, a) * smoothstep(1.10, 0.72, a)
	# the cape lies over that, thick at its edge, in a few wide folds
	var w := a * 5.2 + 0.25 * ns.get_noise_2d(y * 0.8, s * 13.0) + 0.6
	var wq := (1.0 - pow(absf(cos(PI * w)), 0.85)) * smoothstep(0.0, 0.10, a) * smoothstep(20.6, hem + 0.3, y)
	o += cape * (0.40 + 0.10 * exp(-pow((y - hem - 0.24) / 0.20, 2.0)) - 0.42 * wq)
	_sky *= 1.0 - 0.60 * cape * wq
	_sky *= 1.0 - 0.62 * (1.0 - cape) * exp(-maxf(hem - y, 0.0) / 0.55)      # (the cape's own shade)
	# ... hung in slack rings round the neck
	var ring := v2(x / 1.30, 20.9 - y).length()
	var slack := exp(-pow(ring / 3.1, 2.0)) * smoothstep(21.3, 20.5, y)
	o += 0.24 * cos(TAU * ring / 1.62 + 0.5 * s) * slack
	_sky *= 1.0 - 0.55 * slack * (0.5 - 0.5 * cos(TAU * ring / 1.62 + 0.5 * s))
	# the hood: folds that run from under the chin up and back over the head
	var hood := smoothstep(20.9, 21.9, y) * (1.0 - smoothstep(25.6, 27.2, y))
	var u := a * 2.7 - 0.24 * (y - 21.0) + 0.1 * s
	var hq := hood * (1.0 - pow(absf(cos(PI * u)), 0.8)) * smoothstep(0.05, 0.30, a)
	o -= 0.34 * hq
	_sky *= 1.0 - 0.60 * hq
	# every edge is rolled
	if y < hem - 0.1 or y > 20.5 and y < 26.45:
		o += 0.15 * exp(-pow(a / 0.050, 2.0)) - 0.07 * exp(-pow((a - 0.115) / 0.035, 2.0))
	# and then all that weather: the soft beds lie back
	var at := Vector3(HERX + s * x, y, c[1] - c[2] * cos(th))
	o -= 0.10 * (0.45 - hard(at)) + 0.14 * ns.get_noise_3d(at.x * 1.4, y * 1.6, at.z * 1.4) + 0.07 * absf(ns.get_noise_3d(at.x * 5.0, y * 2.2, at.z * 5.0 + 40.0))
	return o


## the same from inside: b 0 at the edge .. 1 where it meets the back wall (z), d how thick the cloth is
static func _lining(s: float, b: float, y: float, c: PackedFloat32Array, z: float, d: float) -> Vector3:
	var D := maxf(c[2] - d, 0.3)
	var W := maxf(c[0] - d, 0.3)
	var end := acos(clampf((c[1] - z) / D, -0.95, 0.999))
	var th := lerpf(minf(c[4] * c[0] / W, end), end, smoothstep(0.10, 1.0, b))
	var p := Vector3(HERX + s * W * sin(th), y, c[1] - D * cos(th))
	p += Vector3(-s * sin(th), 0, cos(th)) * 0.16 * _noise().get_noise_3d(p.x * 1.6, y * 1.6, p.z * 1.6 + 9.0) * smoothstep(0.1, 0.3, b)
	return her(s, c[4], y, c).lerp(p, smoothstep(0.0, 0.16, b))


static func _her(z: Node3D, k: Cd) -> void:
	const M := 124
	var ys := PackedFloat32Array()      # the rows, closer together toward the crown
	for r in 196:
		ys.append(28.2 - 35.9 * pow(1.0 - r / 195.0, 1.22))
	var lid := [PackedVector3Array(), PackedVector3Array()]
	for s: float in [-1.0, 1.0]:
		var low: Array = []       # what stands before the way,
		var cut: Array = []
		var low_in: Array = []
		var hi: Array = []        # what is over it,
		var hi_in: Array = []
		var low_s: Array = []
		var hi_s: Array = []
		var hood: Array = []
		var black: Array = []
		var crown: Array = []
		var heel: Array = []      # and what comes down again behind it
		for r in ys.size():
			for part in (2 if r > 0 and ys[r - 1] < WAY and ys[r] >= WAY else 1):      # (at the hem's height both end, to the centimetre)
				var y := ys[r]
				var under := y < WAY
				if part == 0 and r > 0 and ys[r - 1] < WAY and y >= WAY:
					y = WAY
					under = true
				elif part == 1:
					y = WAY
				var c := _cut(s, y)
				var t1 := acos(clampf((c[1] - WAY0) / c[2], -1.0, 1.0)) if under else lerpf(deg_to_rad(124.0), PI, smoothstep(16.0, 21.5, y))
				var row := PackedVector3Array()
				var see := PackedFloat32Array()
				var m := 74 if under else M
				for i in m + 1:
					row.append(her(s, lerpf(c[4], t1, float(i) / m), y, c))
					see.append(_sky)
				(low_s if under else hi_s).append(see)
				if under:
					low.append(row)
					var inn := PackedVector3Array()
					for i in 25:
						inn.append(_lining(s, i / 24.0, y, c, WAY0, 0.62))
					low_in.append(inn)
					cut.append(PackedVector3Array([row[m], row[m].lerp(inn[24], 0.5), inn[24]]))
				else:
					hi.append(row)
					if y > 25.8:
						crown.append(row)
					if y < TOP_ + 0.12:
						var inn := PackedVector3Array()
						for i in 33:
							inn.append(_lining(s, i / 32.0, y, c, 65.25, 0.62))
						for i in range(1, 8):
							inn.append(Vector3(lerpf(inn[32].x, HERX, i / 7.0), y, 65.25 + 0.18 * _noise().get_noise_2d(y * 2.0, i * 3.0)))
						hi_in.append(inn)
						if y > TOP_ - 0.12:
							lid[0 if s < 0.0 else 1] = inn
					elif y > 20.2:      # and further in there is nothing
						var gone := PackedVector3Array()
						var c1 := PackedFloat32Array([maxf(c[0] - 0.40, 0.01), c[1], maxf(c[2] - 0.40, 0.01), maxf(c[3] - 0.40, 0.01), 0.0])
						var from := 0.0 if c[4] < 0.02 else acos(clampf((c[1] - (c[1] - c[2] * cos(c[4]) + 0.80)) / c1[2], -0.95, 0.999))
						for i in 25:
							var th := lerpf(from, PI, i / 24.0)
							gone.append(Vector3(HERX + s * c1[0] * sin(th), y, c1[1] - (c1[3] if th > PI * 0.5 else c1[2]) * cos(th)))
						black.append(gone)
					if y > 20.48 and y < 26.48:
						var inn := PackedVector3Array()
						for i in 13:
							inn.append(_lining(s, i / 12.0, y, c, c[1] - c[2] * cos(c[4]) + 1.05, 0.42))
						hood.append(inn)
		for r in 8:
			var y := lerpf(0.55, WAY + 0.02, r / 7.0)
			var c := _cut(s, y)
			var row := PackedVector3Array()
			for i in 25:
				row.append(her(s, lerpf(acos(clampf((c[1] - 66.24) / c[2], -1.0, 1.0)), deg_to_rad(124.0), i / 24.0), y, c))
			heel.append(row)
		for q: Array in [["rockh", heel, -s], ["void", black, s], ["void", crown, s], ["rockv", low_in, s], ["rockv", hi_in, s], ["rockh", cut, -s], ["rockh", hood, s]]:
			k.sheet(q[0], q[1], false, q[2])
		for q: Array in [[low, low_s], [hi, hi_s]]:      # (the stone reads there how deep in a fold it lies)
			var b = k.buf("rockc")
			var at: int = b.v.size()
			k.sheet("rockc", q[0], false, -s)
			for see: PackedFloat32Array in q[1]:
				for u in see:
					b.u[at] = v2(u, 0.0)
					at += 1
		# nobody goes through her
		var c0 := _cut(s, 0.0)
		var foot := PackedVector3Array()
		for p: Vector3 in [her(s, c0[4], 0.0, c0), her(s, 0.62, 0.0, c0), her(s, 0.95, 0.0, c0), Vector3(HERX + s * 5.0, 0, WAY0), Vector3(HERX + s * 4.05, 0, WAY0), Vector3(HERX + s * 2.9, 0, 63.0)]:
			foot.append(Vector3(p.x, -7.6, p.z))
			foot.append(Vector3(p.x, WAY, p.z))
		k.sol_hull(foot)
	var shut := PackedVector2Array()      # what the water comes out of
	for p: Vector3 in lid[0]:
		shut.append(v2(p.x + 0.02, p.z))
	var other: PackedVector3Array = lid[1]
	for j in range(other.size() - 2, 0, -1):
		shut.append(v2(other[j].x - 0.02, other[j].z))
	k.flat("void", shut, TOP_, false)
	k.prism("wetr", PackedVector2Array([v2(HERX - 4.05, WAY0), v2(HERX + 4.05, WAY0), v2(HERX + 4.95, 65.4), v2(HERX - 4.95, 65.4)]), WAY - 0.02, WAY + 0.34)      # (the lintel over the way)
	# over the way, and at its south side, the raw rock she stands out of; its top lies as high as her shoulders
	k.flat("wetr", PackedVector2Array([v2(HERX - 5.0, WAY0), v2(HERX + 5.0, WAY0), v2(HERX + 5.9, 65.6), v2(HERX + 5.4, 68.6), v2(HERX + 4.3, 76.0), v2(HERX - 4.3, 76.0), v2(HERX - 5.4, 68.6), v2(HERX - 5.9, 65.6)]), WAY, false)
	for s: float in [-1.0, 1.0]:
		var side: Array = []
		for r in 40:
			var y := lerpf(0.3, 20.7, r / 39.0)
			var broad := lerpf(4.15, 5.05, smoothstep(1.0, 8.0, y)) * lerpf(1.0, 0.86, smoothstep(12.0, 20.7, y))
			var narrow := minf(broad, _between(HER, y, 1) * 0.90)
			var row := PackedVector3Array()
			for i in 23:
				var zz := lerpf(67.2, 76.0, i / 22.0)
				var hw := lerpf(narrow, broad, smoothstep(68.4, 72.0, zz))
				var p := Vector3(HERX + s * hw, y, zz)
				row.append(p + Vector3(s, 0, 0) * (0.9 * _noise().get_noise_3d(3.0 * s, y * 0.9, zz * 1.1) - 0.55 * (0.45 - hard(p)) + 0.25 * absf(_noise().get_noise_3d(9.0, y * 2.4, zz * 3.0)) - 1.3 * exp(-(zz - 67.2) * 1.3)))
			side.append(row)
		k.sheet("rockh", side, false, -s)
	var head: Array = []
	for r in 15:
		var row := PackedVector3Array()
		for i in 21:
			var zz := lerpf(66.0, 76.0, r / 14.0)
			var hw := lerpf(3.0, 4.75, smoothstep(68.4, 72.0, zz))
			var x := lerpf(-hw, hw, i / 20.0)
			row.append(Vector3(HERX + x, 20.15 + 0.75 * _noise().get_noise_2d(x * 1.7, zz * 1.7) - 0.9 * pow(absf(x) / hw, 3.0) - 0.045 * (zz - 66.0), zz))
		head.append(row)
	k.sheet("rockh", head, false, -1.0)
	k.sol_box(HERX - 5.7, WAY, WAY0, HERX + 5.7, 20.0, 76.0)
	var g: RefCounted = z.grow()      # what lives on her: only where she does not notice it
	for q: Array in [[-3.9, 20.0, 67.6, "ferng", 0.8], [3.7, 20.0, 67.9, "fern", 0.5], [2.4, 20.2, 69.4, "mossh", 1.2], [-2.6, 20.2, 70.2, "ferng", 0.9], [0.6, 20.2, 72.0, "themeda", 0.9], [3.6, 19.8, 73.4, "ferng", 0.8], [-3.8, 19.8, 74.0, "fern", 0.5]]:
		g.put(q[3], Vector3(HERX + float(q[0]), q[1], q[2]), INF, q[4])
	z.thing({"id": "chasm.her", "p": Vector3(1.0, POOL + 1.6, 44.0), "kind": "look", "reach": 3.0})
	z.thing({"id": "chasm.her2", "p": Vector3(13.6, 2.2, 45.0), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the room behind the water
static func _behind(z: Node3D, k: Cd) -> void:
	# the way in along the rock's back, wet; then a door as high as a man, and it is quiet
	k.flat("wetr", PackedVector2Array([v2(-8.8, 64.3), v2(8.6, 64.3), v2(8.6, 66.2), v2(-8.8, 66.2)]), SHELF + 0.012)
	k.sol_box(-8.8, SHELF - 0.5, 63.9, 8.6, SHELF + 0.012, 66.3)
	var y := SHELF + 0.02
	var r := Cd.rect2(-5.9, 66.7, -0.1, 70.9)
	k.flat("rockp", r, y)
	k.sol_box(-6.1, y - 0.6, 66.0, 0.1, y, 71.1)
	var door := {"s": 0.0, "w": 1.1, "h": 2.05, "head": "round", "n": 10, "orders": [[0.16, 0.05, "rockp"]], "rev": "rockp", "deep": 0.5, "sill": "rockp"}
	k.on_wall(v2(-7.2, 66.2), v2(1.2, 66.2), v2(-3.0, 60.0), y)      # its face, in the way behind the water
	var o1 := door.duplicate(true)
	o1["s"] = 4.2
	k.opening(o1)
	k.skin("rockh", 0.0, 8.4, 0.0, 2.75, [Cd.hole(o1)])
	k.pop()
	for q: Array in [[v2(-7.2, 66.2), v2(-3.55, 66.2)], [v2(-2.45, 66.2), v2(1.2, 66.2)]]:
		k.sol_box((q[0] as Vector2).x, y, 66.15, (q[1] as Vector2).x, 2.0, 66.7)
	k.sol_box(-3.55, y + 2.05, 66.15, -2.45, 2.0, 66.7)
	for q: Array in [[1.2, 8.6], [-8.8, -7.2]]:
		k.sb("poly", q[0], y - 0.6, 66.2, q[1], 1.06, 66.62, 0.0, "b")
		k.bx(COPE, q[0], 1.06, 66.12, q[1], 1.18, 66.7, 0.02, "")
	const H := 1.62      # where its walls end; over them a small dome, polished, all its beds in rings
	for j in 4:
		k.on_wall(r[j], r[(j + 1) % 4], v2(-3.0, 68.8), y)
		var L := r[j].distance_to(r[(j + 1) % 4])
		var ops: Array = []
		if j == 0:
			var o2 := door.duplicate(true)
			o2["s"] = L * 0.5
			o2["orders"] = [[0.12, 0.03, "rockp"]]
			o2["deep"] = 0.0
			ops.append(Cd.hole(o2))
			k.opening(o2)
		else:
			for s: float in ([L * 0.5 - 1.5, L * 0.5 + 1.5] if j == 2 else [L * 0.5]):
				var op := {"s": s, "y": 1.02, "w": 0.52, "h": 0.74, "head": "persian", "n": 8, "orders": [[0.04, 0.012, "rockp"]], "niche": {"back": "rockp", "hood": "rockp", "deep": 0.26, "floor": "rockp"}}
				ops.append(Cd.hole(op))
				k.niche(op)
				k.put(Bowl._cup(k), Transform3D(Basis.IDENTITY, Vector3(s, 1.022, -0.10)))
		k.skin("rockp", 0.0, L, 0.0, H, ops)
		k.pop()
	k.sol_box(-6.3, y, 66.7, -5.9, 2.0, 71.0)
	k.sol_box(-0.1, y, 66.7, 0.3, 2.0, 71.0)
	k.sol_box(-6.1, y, 70.9, 0.1, 2.0, 71.3)
	var dome: Array = []
	for j in 12:
		var t := j / 11.0
		var row := PackedVector3Array()
		for i in 49:
			var a := TAU * i / 48.0
			var c := cos(a)
			var s := sin(a)
			var sq := 1.0 / maxf(maxf(absf(c) / 2.9, absf(s) / 2.1), 1e-4)
			var rd := lerpf(sq, 2.0, smoothstep(0.0, 0.35, t)) * cos(t * PI * 0.5)
			row.append(Vector3(-3.0 + c * rd, y + H + sin(t * PI * 0.5) * 0.98, 68.8 + s * rd))
		dome.append(row)
	k.sheet("rockp", dome, true, 1.0)
	# a felt, two flat cushions that look at each other, one lamp between them; what is said here is heard by nobody at all
	k.put(Parts.rug(k, "wo.#3b2a22", 3.3, 2.0, "wo.#241914", ""), Transform3D(Basis.IDENTITY, Vector3(-3.0, y + 0.004, 68.9)))
	for s: float in [-1.0, 1.0]:
		for j in 2:
			k.put(Parts.cushion(k, ["wo.#4a3a2e", "wo.#2c211b"][j], 0.66, 0.66, 0.11, "wo.#1d1512"), Transform3D(Basis(Vector3.UP, 0.10 * j - 0.04 * s), Vector3(-3.0 + s * 1.12, y + 0.02 + 0.105 * j, 68.9)))
	k.sb("rockd", -3.24, y, 68.72, -2.76, y + 0.30, 69.08, 0.02, "b")
	k.put(Bowl._cup(k), Transform3D(Basis.from_scale(Vector3.ONE * 1.5), Vector3(-3.0, y + 0.30, 68.90)))
	z.omni(Vector3(-3.0, y + 0.62, 68.90), WARM, 1.15, 7.0, {"shadow": true, "cube": true, "size": 0.04, "nogi": true, "flick": true})
	z.probe(Vector3(-3.0, 0.4, 68.8), Vector3(6.4, 3.4, 4.8), {"interior": true, "box": true, "ambc": Color(0.9, 0.55, 0.36), "ambe": 0.22, "off": Vector3(0, 0.2, 0)})
	k.put(Parts.stand_lamp(k, 0.5, "g.oil", "bron"), Transform3D(Basis.IDENTITY, Vector3(5.6, SHELF, 65.4)))
	z.omni(Vector3(5.6, 0.0, 65.3), WARM, 0.9, 6.0, {"nogi": true})
	z.thing({"id": "chasm.behind", "p": Vector3(-3.0, 0.3, 68.9), "kind": "sit", "reach": 2.0})


# ------------------------------------------------------------------ how the water comes to her: a second channel, hung on the first one's arches
static func _second(z: Node3D, k: Cd) -> void:
	var zz := 73.5      # (world 239.5)
	var line := PackedVector2Array([v2(-67.4, zz), v2(-40.0, zz), v2(-6.6, zz)])
	var ys := [19.45, 19.30, 19.12]
	for q: Array in [[0.46, 0.62], [-0.62, -0.46]]:
		for j in 2:
			var a := Vector3(line[j].x, ys[j], zz)
			var b := Vector3(line[j + 1].x, ys[j + 1], zz)
			var o0 := Vector3(0, 0.24, q[0])
			var o1 := Vector3(0, 0.24, q[1])
			k.quad(COPE, a + o0, b + o0, b + o1, a + o1, Vector3.UP)
	for s: float in [-1.0, 1.0]:
		for j in 2:
			var a := Vector3(line[j].x, ys[j], zz + s * 0.62)
			var b := Vector3(line[j + 1].x, ys[j + 1], zz + s * 0.62)
			k.quad("bk.plain", a + Vector3(0, -0.70, 0), b + Vector3(0, -0.70, 0), b + Vector3(0, 0.24, 0), a + Vector3(0, 0.24, 0), Vector3(0, 0, s))
			a.z = zz + s * 0.46
			b.z = zz + s * 0.46
			k.quad(WET, a + Vector3(0, -0.40, 0), b + Vector3(0, -0.40, 0), b + Vector3(0, 0.24, 0), a + Vector3(0, 0.24, 0), Vector3(0, 0, -s))
	k.quad("bk.plain", Vector3(line[0].x, 18.75, zz - 0.62), Vector3(line[2].x, 18.42, zz - 0.62), Vector3(line[2].x, 18.42, zz + 0.62), Vector3(line[0].x, 18.75, zz + 0.62), Vector3.DOWN)
	Flow.ribbon(k, "wa.brook", line, 0.92, ys)
	var pier := 205.0
	while pier > 13.0:
		if pier < 76.0:
			var x := pier - 80.0
			for j in 3:
				k.bx(COPE, x - 0.55 + 0.06 * j, 18.40 - 0.45 * (j + 1), zz - 0.66 + 0.42 * j, x + 0.55 - 0.06 * j, 18.44 - 0.45 * j, 74.5, 0.02, "s")
		pier -= 192.0 / 23.0


# ------------------------------------------------------------------ the lamp house
static func _lamphouse(z: Node3D, k: Cd) -> void:
	var c := HOUSE
	var y := SHELF
	# the ledge under the hill: what holds the hill back, what one stands on, a rope along the edge
	k.sb("poly", 8.45, y - 0.5, 48.75, 8.85, 1.06, 66.3, 0.0, "b")      # (it begins behind the stair that comes down through it)
	k.bx(COPE, 8.38, 1.06, 48.75, 8.95, 1.18, 66.3, 0.02, "")
	for q: Array in [[4.75, 47.1, 53.4], [4.9, 53.4, 59.4], [4.1, 59.4, 61.4], [2.5, 61.4, 63.95]]:
		k.sol_box(q[0], y - 6.5, q[1], 8.6, y + 0.012, q[2])
	# a round house of fitted stone standing in the pool, a gallery round it on brackets, a lantern under a cap of lead on its head: the first of all the lamps to be lit
	var cuts := [[PI, 0.84, 0.58, 2.72], [deg_to_rad(271.0), 0.82, 0.0, 2.46]]      # [which way it looks, half its panel, from, to]: the window, the door
	var drum := func(key: String, prof: PackedVector2Array) -> void:      # (a ring of the wall, but for what is in their way; its courses run on from ring to ring)
		var mid: float = (prof[prof.size() - 2].y + prof[prof.size() - 1].y) * 0.5 - y
		var gaps: Array = []
		for q: Array in cuts:
			if mid > float(q[2]) and mid < float(q[3]):
				var half := asin((float(q[1]) - 0.03) / HR)
				gaps.append([float(q[0]) - half, float(q[0]) + half])
		var most := 0.0
		var long := 0.0
		for j in prof.size():
			most = maxf(most, prof[j].x)
			long += prof[j].distance_to(prof[j - 1]) if j > 0 else 0.0
		var b := k.buf(key)
		var n0 := b.u.size()
		k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
		if gaps.is_empty():
			k.lathe(key, prof, 120)
		for j in gaps.size():      # from the end of the one to the beginning of the next
			var a0: float = gaps[j][1]
			var a1: float = gaps[(j + 1) % gaps.size()][0]
			a1 += TAU if a1 <= a0 else 0.0
			k.lathe(key, prof, ceili((a1 - a0) / TAU * 120.0), a0, a1)
		k.pop()
		for j in range(n0, b.u.size()):
			b.u[j] = v2(b.u[j].x * HR / most, b.u[j].y + long - (prof[prof.size() - 1].y - y))
	drum.call("poly", PackedVector2Array([v2(HR + 0.72, POOL - 1.2), v2(HR + 0.52, POOL + 1.6), v2(HR + 0.16, y - 0.9), v2(HR + 0.05, y - 0.02)]))
	drum.call("poly", PackedVector2Array([v2(HR + 0.05, y - 0.02), v2(HR + 0.034, y + 0.58)]))
	drum.call("poly", PackedVector2Array([v2(HR + 0.034, y + 0.58), v2(HR + 0.02, y + 1.1)]))
	drum.call("tuffa", PackedVector2Array([v2(HR, y + 1.1), v2(HR - 0.020, y + 2.46)]))
	drum.call("tuffa", PackedVector2Array([v2(HR - 0.020, y + 2.46), v2(HR - 0.024, y + 2.72)]))
	drum.call("tuffa", PackedVector2Array([v2(HR - 0.024, y + 2.72), v2(HR - 0.03, y + 3.1)]))
	drum.call(COPE, PackedVector2Array([v2(HR + 0.02, y + 1.06), v2(HR + 0.06, y + 1.08), v2(HR + 0.06, y + 1.22), v2(HR, y + 1.24)]))
	k.lathe_at(COPE, c, PackedVector2Array([v2(HR - 0.03, y + 3.05), v2(HR + 0.24, y + 3.14), v2(HR + 0.24, y + 3.32), v2(HR - 0.2, y + 3.44), v2(1.2, y + 3.48)]), 48)
	k.sol_cyl(Vector3(c.x, y - 6.0, c.y), HR + 0.04, 9.4)
	for j in 24:      # beam ends under its cornice
		var a := TAU * j / 24.0
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(c.x, y + 2.96, c.y)))
		k.bx("cu.bk", -0.06, -0.10, HR - 0.06, 0.06, 0.08, HR + 0.20, 0.0, "nb")
		k.pop()
	var g0 := deg_to_rad(94.0)
	var g1 := deg_to_rad(266.0)
	for q: Array in [["cu.gy", HR, HR + 1.28, y + 0.02], [COPE, HR + 1.28, HR + 1.46, y + 0.05]]:
		var o_ := PackedVector2Array()
		var i_ := PackedVector2Array()
		for j in 33:
			var a := lerpf(g0, g1, j / 32.0)
			i_.append(c + v2(cos(a), sin(a)) * float(q[1]))
			o_.append(c + v2(cos(a), sin(a)) * float(q[2]))
		for j in 32:
			k.flat(str(q[0]), PackedVector2Array([i_[j], o_[j], o_[j + 1], i_[j + 1]]), q[3])
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	k.lathe(COPE, PackedVector2Array([v2(HR, y - 0.34), v2(HR + 1.30, y - 0.16), v2(HR + 1.46, y - 0.10), v2(HR + 1.46, y + 0.05)]), 40, g0, g1)
	k.pop()
	for j in 9:
		var a := lerpf(g0 + 0.08, g1 - 0.08, j / 8.0)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(c.x, y - 0.30, c.y)))
		for i in 3:
			k.bx("cu.gy", -0.15, -0.30 * (i + 1), HR - 0.1, 0.15, -0.30 * i + 0.02, HR + 1.12 - 0.36 * i, 0.03, "n")
		k.pop()
	for j in 12:
		var pts := PackedVector3Array()
		for i in 2:
			var a := lerpf(g0, g1, (j + i) / 12.0)
			for r: float in [HR - 0.2, HR + 1.5]:
				for h: float in [y - 0.3, y + 0.03]:
					pts.append(Vector3(c.x + cos(a) * r, h, c.y + sin(a) * r))
		k.sol_hull(pts)
	var edge := PackedVector3Array([Vector3(4.86, y, 47.15), Vector3(5.02, y, 50.2), Vector3(4.86, y, 52.95)])
	for j in 9:
		var a := deg_to_rad(lerpf(238.0, 122.0, j / 8.0))
		edge.append(Vector3(c.x + cos(a) * (HR + 1.37), y + 0.04, c.y + sin(a) * (HR + 1.37)))
	edge.append_array(PackedVector3Array([Vector3(4.65, y, 59.9), Vector3(4.05, y, 61.1), Vector3(2.9, y, 62.5), Vector3(1.75, y, 63.6), Vector3(1.05, y, 64.05)]))
	_rail(k, edge)
	_rail(k, PackedVector3Array([Vector3(0.75, y, 64.38), Vector3(-6.75, y, 64.38)]))      # (through her)
	# its window: the machine behind bars of bronze, warm at night; its door is shut
	for q: Array in [[PI, 1.24, 1.55, cuts[0]], [deg_to_rad(271.0), 1.0, 2.05, cuts[1]]]:      # (the wall is round and these are flat: a panel of dressed stone stands out of it, with a round of glaze in it)
		var a: float = q[0]
		var w: float = q[1]
		var half: float = q[3][1]
		var lo: float = q[3][2]
		var hi: float = q[3][3]
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 - a), Vector3(c.x + cos(a) * (HR + 0.07), y, c.y + sin(a) * (HR + 0.07))))
		var op := {"s": 0.0, "w": w, "h": q[2], "head": "persian", "n": 14, "orders": [[0.05, 0.05, "cu.#55514a"], [0.075, 0.025, "gz.#17646c"], [0.075, 0.05, COPE]], "rev": COPE, "fill": "win" if w > 1.2 else "wal", "fill_d": 0.36, "pic": false, "sill": COPE}
		if w > 1.2:
			op["y"] = 0.85
		k.opening(op)
		k.skin(COPE, -half, half, lo, hi, [Cd.hole(op)], 0.0)
		for s: float in [-1.0, 1.0]:
			k.quad(COPE, Vector3(s * half, lo, 0), Vector3(s * half, lo, -0.34), Vector3(s * half, hi, -0.34), Vector3(s * half, hi, 0), Vector3(s, 0, 0))
		k.quad(COPE, Vector3(-half, hi, 0), Vector3(half, hi, 0), Vector3(half, hi, -0.34), Vector3(-half, hi, -0.34), Vector3.UP)
		if lo > 0.1:
			k.quad(COPE, Vector3(-half, lo, 0), Vector3(half, lo, 0), Vector3(half, lo, -0.34), Vector3(-half, lo, -0.34), Vector3.DOWN)
			k.bx(COPE, -half - 0.05, lo - 0.08, -0.30, half + 0.05, lo + 0.03, 0.05, 0.015, "")
		k.bx(COPE, -half - 0.05, hi - 0.02, -0.30, half + 0.05, hi + 0.09, 0.06, 0.018, "")
		if w > 1.2:
			var arch := Cd.line_of(op)
			for i in 6:
				var x := -w * 0.5 + w * (i + 0.5) / 6.0
				var up := 0.0
				for j in arch.size():
					var u := arch[j]
					var u1 := arch[(j + 1) % arch.size()]
					if (u.x - x) * (u1.x - x) <= 0.0 and absf(u1.x - u.x) > 1e-5:
						up = maxf(up, lerpf(u.y, u1.y, (x - u.x) / (u1.x - u.x)))
				k.tube("bron", PackedVector3Array([Vector3(x, 0.85, -0.19), Vector3(x, up + 0.02, -0.19)]), 0.015, 8)
			for h: float in [1.12, 1.98]:
				k.tube("bron", PackedVector3Array([Vector3(-w * 0.5, h, -0.19), Vector3(w * 0.5, h, -0.19)]), 0.011, 6)
			var rot := Cd.new()      # it goes round: a wheel of coils, each wound with red wire, and a bright ring that something runs on
			rot.lathe_z("fe.b", Vector3(0, 0, -0.035), 0.46, 0.03, 40)
			rot.lathe_z("copr", Vector3(0, 0, -0.005), 0.125, 0.030, 28)
			rot.lathe_z("bron", Vector3(0, 0, 0.022), 0.060, 0.020, 20)
			for i in 9:
				rot.push(Transform3D(Basis(Vector3.BACK, TAU * i / 9.0), Vector3.ZERO))
				rot.bx("fe.b", -0.034, 0.150, -0.008, 0.034, 0.425, 0.020, 0.004)
				for n in 6:
					rot.tube("copr", PackedVector3Array([Vector3(-0.050, 0.185 + 0.040 * n, -0.002), Vector3(-0.046, 0.185 + 0.040 * n, 0.026), Vector3(0.046, 0.185 + 0.040 * n, 0.026), Vector3(0.050, 0.185 + 0.040 * n, -0.002)]), 0.0135, 6)
				rot.pop()
			for stuff: String in rot.bufs:
				z.wants.append(stuff)
			var wheel: Node3D = z.mover("LampWheel", rot, k.xf * Transform3D(Basis.IDENTITY, Vector3(0, 1.55, -0.275)), false)
			z.tick(func(dt: float) -> void: wheel.rotate_object_local(Vector3.BACK, dt * 2.2))
		else:
			for i in 4:
				k.bx("bron", -0.50, 0.22 + 0.44 * i, -0.37, 0.50, 0.29 + 0.44 * i, -0.345, 0.004, "n")
				for n in 7:
					k.ball("bron", Vector3(-0.42 + 0.14 * n, 0.255 + 0.44 * i, -0.345), 0.014, 8, 0.8)
			k.lathe_z("bron", Vector3(0.33, 0.98, -0.36), 0.050, 0.02, 18)
			var hoop := Cd.up3(Cd.ring(20, 0.062, v2(0.33, 0.92)), -0.325)
			hoop.append(hoop[0])
			k.tube("bron", hoop, 0.008, 6)
		k.pop()
	k.lathe_at("bron", c, PackedVector2Array([v2(1.24, y + 3.48), v2(1.40, y + 3.54), v2(1.40, y + 3.68), v2(1.24, y + 3.74)]), 32)
	for j in 8:      # the lantern: eight panes of the same plain glass
		var a0 := TAU * (j - 0.5) / 8.0
		var a1 := TAU * (j + 0.5) / 8.0
		var p0 := Vector3(c.x + cos(a0) * 1.24, 0, c.y + sin(a0) * 1.24)
		var p1 := Vector3(c.x + cos(a1) * 1.24, 0, c.y + sin(a1) * 1.24)
		var n := Vector3(cos(TAU * j / 8.0), 0, sin(TAU * j / 8.0))
		k.quad("ln.#e9c48a", p1 + Vector3(0, y + 3.72, 0), p0 + Vector3(0, y + 3.72, 0), p0 + Vector3(0, y + 5.5, 0), p1 + Vector3(0, y + 5.5, 0), n)
		k.tube("bron", PackedVector3Array([p0 + Vector3(0, y + 3.7, 0), p0 + Vector3(0, y + 5.55, 0)]), 0.05, 8)
		for h: float in [4.3, 4.9]:
			k.tube("bron", PackedVector3Array([p0 + Vector3(0, y + h, 0), p1 + Vector3(0, y + h, 0)]), 0.024, 6)
	k.lathe_at("rf.pb", c, PackedVector2Array([v2(1.30, y + 5.44), v2(1.62, y + 5.50), v2(1.66, y + 5.60), v2(1.36, y + 5.76), v2(1.28, y + 6.1), v2(0.98, y + 6.75), v2(0.45, y + 7.22), v2(0.12, y + 7.5), v2(0.0, y + 7.9)]), 32)
	k.lathe_at("bron", c, PackedVector2Array([v2(0.0, y + 7.4), v2(0.16, y + 7.45), v2(0.22, y + 7.6), v2(0.16, y + 7.75), v2(0.05, y + 7.82), v2(0.04, y + 8.6), v2(0.0, y + 8.7)]), 16)
	z.omni(Vector3(c.x, y + 4.6, c.y), Color(1.0, 0.86, 0.66), 5.0, 30.0, EVE)
	z.omni(Vector3(c.x - 3.2, y + 1.9, c.y), WARM, 1.6, 9.0, EVE)
	# the pipe that feeds it comes down beside her from the first channel; what it has done with the water it lets go into the pool
	var pts := PackedVector3Array([Vector3(2.6, 18.0, 75.0), Vector3(2.6, 18.0, 73.4), Vector3(2.6, 2.6, 73.4), Vector3(10.2, 1.6, 72.0), Vector3(10.2, 1.6, 57.0), Vector3(10.2, 0.3, c.y), Vector3(8.5, 0.3, c.y)])
	k.tube("bron", Cd.bend(pts, 0.6, 6), 0.21, 16)
	for q: Array in [[Vector3(2.6, 14.0, 73.4), 1], [Vector3(2.6, 10.0, 73.4), 1], [Vector3(2.6, 6.0, 73.4), 1], [Vector3(6.4, 2.1, 72.7), 0], [Vector3(10.2, 1.6, 68.0), 2], [Vector3(10.2, 1.6, 62.0), 2]]:
		var d := Vector3.UP if int(q[1]) == 1 else (Vector3(0, 0, 1) if int(q[1]) == 2 else Vector3(0.98, -0.13, -0.18).normalized())
		var m: Vector3 = q[0]
		k.tube("bron", PackedVector3Array([m - d * 0.09, m + d * 0.09]), 0.29, 16)
		if int(q[1]) == 2:
			k.bx("cu.gy", m.x - 0.35, 0.9, m.z - 0.28, m.x + 0.35, 1.42, m.z + 0.28, 0.03, "b")
	k.tube("bron", PackedVector3Array([Vector3(c.x - HR + 0.2, -3.0, c.y), Vector3(c.x - HR - 0.75, -3.05, c.y)]), [0.30, 0.34], 16)
	var node := Node3D.new()
	node.name = "Tailrace"
	z.add_child(node)
	var f := Flow.new()
	var e := PackedVector3Array()
	for j in 7:
		e.append(Vector3(c.x - HR - 0.77, -3.2 + 0.03 * absf(j - 3.0), c.y + (j - 3) * 0.085))
	f.sheet(e, Vector3(-1.5, 0.05, 0), POOL, {"seg": 14, "dense": 0.9, "air": 0.45})
	f.build(z, "Tail", {"rate": 1.1, "far": 160.0, "on": node})
	Flow.foam(z, Vector3(c.x - HR - 2.0, POOL + 0.05, c.y), 1.2).reparent(node, false)
	node.visible = false
	var house: Node = z.get("host")
	var t := [0.0]
	z.tick(func(dt: float) -> void:
		t[0] = float(t[0]) - dt
		if float(t[0]) > 0.0 or house == null:
			return
		t[0] = 1.0
		node.visible = float((house.get("daylight") as Dictionary).get("dark", 0.0)) >= 0.5)
	z.prop("xanadu_common_penstock_valve", Vector3(7.5, y, 61.0), PI * 1.25)
	z.prop("xanadu_common_stool", Vector3(7.7, y, 52.6), 0.4)
	z.thing({"id": "chasm.lamphouse", "p": Vector3(c.x - HR - 0.3, y + 1.4, c.y), "kind": "look", "reach": 2.2})
	z.thing({"id": "chasm.valve", "p": Vector3(7.2, y + 1.1, 60.7), "kind": "use", "reach": 2.0})


## a rope along an edge, on posts of the red stone: what one leans on and cannot fall over. pts: where the posts' feet run
static func _rail(k: Cd, pts: PackedVector3Array) -> void:
	for j in pts.size() - 1:
		var a := pts[j]
		var b := pts[j + 1]
		var n := maxi(1, roundi(a.distance_to(b) / 2.1))
		for t in n + (1 if j == pts.size() - 2 else 0):
			k.put(_post(k), Transform3D(Basis.IDENTITY, a.lerp(b, float(t) / n)))
		for t in n:
			var p := a.lerp(b, float(t) / n) + Vector3(0, 0.86, 0)
			var q := a.lerp(b, float(t + 1) / n) + Vector3(0, 0.86, 0)
			var sag := 0.055 * p.distance_to(q)
			k.tube("rope", PackedVector3Array([p, p.lerp(q, 0.25) - Vector3(0, sag * 0.72, 0), p.lerp(q, 0.5) - Vector3(0, sag, 0), p.lerp(q, 0.75) - Vector3(0, sag * 0.72, 0), q]), 0.030, 7)
		var side := Vector3(b.z - a.z, 0, a.x - b.x).normalized() * 0.06
		k.sol_hull(PackedVector3Array([a - side, a + side, a - side + Vector3(0, 1.05, 0), a + side + Vector3(0, 1.05, 0), b - side, b + side, b - side + Vector3(0, 1.05, 0), b + side + Vector3(0, 1.05, 0)]))


# ------------------------------------------------------------------ the way down
static func _wallway(z: Node3D, k: Cd) -> void:
	Sets.flight(z, Vector3(8.95, 1.0, 48.0), v2(-1, 0), 1.5, 1.9, 3.219, {"key": "cu.gy"})
	k.sb("poly", 5.72, -1.4, 47.0, 9.4, SHELF + 0.01, 47.25, 0.0, "tb")
	for s: float in [-1.0, 1.0]:      # the cut it lies in
		var zz := 48.0 + s * 0.90
		for j in 5:
			var x0 := 5.95 + 0.67 * j
			var h := minf(1.12, SHELF + 1.9 * (x0 + 0.67 - 5.73) / 3.219 + 0.75)
			k.bx("poly", x0, SHELF, zz - 0.15, x0 + 0.67, h - 0.09, zz + 0.15, 0.0, "bt")
			k.bx(COPE, x0 - 0.02, h - 0.09, zz - 0.18, x0 + 0.69, h, zz + 0.18, 0.012, "")
			k.sol_box(x0, SHELF, zz - 0.15, x0 + 0.67, h, zz + 0.15)
	k.flat("cu.gy", Cd.rect2(4.55, 45.4, 6.4, 47.1), SHELF + 0.014)
	k.bx("cu.gy", 4.80, SHELF - 0.36, 47.04, 6.4, SHELF + 0.014, 47.66, 0.008, "b")      # (and a hand's breadth past the joint: the ledge's own ground does not come quite to it)
	k.sol_box(4.45, -8.0, 45.4, 7.0, SHELF + 0.014, 47.2)
	var rail := PackedVector3Array()
	for q: Array in WALLWAY:
		var a: float = q[0]
		var b: float = q[1]
		var ya: float = q[2]
		var yb: float = q[3]
		var foot := floor_y(4.0, b) - 0.7
		if ya == yb:
			k.on_wall(v2(4.45, a), v2(4.45, b), v2(-9, (a + b) * 0.5), foot)
			k.skin("poly", 0.0, a - b, 0.0, ya - foot - 0.12, [])
			k.bx(COPE, 0.0, ya - foot - 0.12, -0.3, a - b, ya - foot, 0.07, 0.015, "ewn")
			k.pop()
			if a < 46.0:
				k.flat("cu.gy", Cd.rect2(4.74, b, 6.9, a), ya)
				k.sol_box(4.45, foot, b, 7.2, ya, a)
		else:
			Sets.flight(z, Vector3(5.45, ya, a), v2(0, -1), 2.0, ya - yb, a - b, {"key": "cu.gy"})
			_flank(k, 4.45, b, yb, a, ya, foot, -1.0)
			k.sol_box(4.45, foot, b, 7.2, yb, a)
		for y: Array in [[a, ya], [b, yb]]:
			var p := Vector3(4.55, float(y[1]) + 0.02, y[0])
			if rail.is_empty() or rail[-1].distance_to(p) > 0.3:
				rail.append(p)
	_rail(k, rail)
	# on the first ledge: a grotto of ferns, somebody's small altar in it
	_grotto(z, k, Vector3(6.35, -2.949, 36.6), 2.2, false)
	k.put(Parts.chorten(k, 0.9, "pt.wh", "bron"), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(6.75, -2.949 + 0.42, 36.6)))
	for j in 5:
		k.put(Bowl._cup(k), Transform3D(Basis.IDENTITY, Vector3(6.36, -2.949 + 0.425, 36.6 + (j - 2) * 0.17)))
	k.push(Transform3D(Basis(Vector3.UP, 0.10), Vector3(6.48, -2.949 + 0.428, 36.62)))      # and the ladle
	k.lathe_at("copr", v2(0.0, -0.215), PackedVector2Array([v2(0.0, 0.004), v2(0.028, 0.007), v2(0.044, 0.020), v2(0.050, 0.038), v2(0.046, 0.038), v2(0.040, 0.022), v2(0.0, 0.010)]), 20)
	k.tube("fe", PackedVector3Array([Vector3(0, 0.036, -0.167), Vector3(0, 0.050, -0.12), Vector3(0, 0.030, 0.06), Vector3(0, 0.012, 0.215), Vector3(0.012, 0.010, 0.235), Vector3(0.018, 0.010, 0.220)]), 0.0048, 7, true)
	k.pop()
	z.omni(Vector3(6.0, -2.0, 36.6), WARM, 0.8, 4.5, {"nogi": true})
	z.thing({"id": "chasm.altar", "p": Vector3(6.3, -1.9, 36.6), "kind": "look", "reach": 2.2})
	# on the second: the siphon that sobs. A basin fills behind the stone, goes over, and draws a breath after it
	_grotto(z, k, Vector3(6.35, -4.998, 21.4), 2.0, true)
	z.thing({"id": "chasm.siphon", "p": Vector3(6.2, -3.9, 21.4), "kind": "look", "reach": 2.2})
	# a seat with a view of the face
	k.put(Garden.bench(k, 1.6, "rockd"), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(6.08, -4.998, 26.4)))
	z.thing({"id": "chasm.bench", "p": Vector3(5.95, -4.4, 26.4), "kind": "sit", "reach": 1.8})
	for q: Array in [[Vector3(6.3, SHELF, 46.4)], [Vector3(6.2, -2.949, 32.0)], [Vector3(6.2, -4.998, 16.4)]]:
		Garden.lamp(z, q[0], 1.35, "g.amber", "bron", 1.3, 8.0)


## the side of a straight stair that runs along z, seen from the west (look -1) or the east (1): from its foot (z zb, level yb) to its head
static func _flank(k: Cd, x: float, zb: float, yb: float, za: float, ya: float, foot: float, look: float) -> void:
	var n := maxi(1, roundi((ya - yb) / 0.17))
	for j in n:
		var z0 := lerpf(zb, za, float(j) / n)
		var z1 := lerpf(zb, za, float(j + 1) / n)
		var y := yb + (ya - yb) * j / n
		k.quad("poly", Vector3(x, foot, z0), Vector3(x, foot, z1), Vector3(x, y, z1), Vector3(x, y, z0), Vector3(look, 0, 0))


static func _post(k: Cd) -> String:
	var nm := "chasm_post"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.taper("rockd", Cd.rect2(-0.09, -0.09, 0.09, 0.09), -0.05, Cd.rect2(-0.07, -0.07, 0.07, 0.07), 0.94, {"bot": false})
	p.taper(COPE, Cd.rect2(-0.10, -0.10, 0.10, 0.10), 0.94, Cd.rect2(-0.02, -0.02, 0.02, 0.02), 1.06, {"bot": false})
	return nm


## a hollow in the rock's foot: a stone hood, a basin or a sill. p: the middle of its foot on the wall's line; it looks west
static func _grotto(z: Node3D, k: Cd, p: Vector3, w: float, wet: bool) -> void:
	k.push(Transform3D(Basis(Vector3(0, 0, 1), Vector3.UP, Vector3(-1, 0, 0)), p))
	var op := {"s": 0.0, "y": 0.42, "w": w, "h": 2.05, "head": "round", "n": 16, "orders": [[0.22, 0.10, "rockh"]], "niche": {"back": "wetr" if wet else "moss.n", "hood": "rockh", "deep": 0.62, "floor": "wetr"}}
	k.niche(op)
	k.skin("rockh", -w * 0.5 - 0.75, w * 0.5 + 0.75, 0.0, 3.0, [Cd.hole(op)], 0.10)
	for s: float in [-1.0, 1.0]:
		k.bx("rockh", s * (w * 0.5 + 0.75) - 0.18, 0.0, -0.6, s * (w * 0.5 + 0.75) + 0.18, 3.1, 0.24, 0.05, "nb")
	k.bx("rockh", -w * 0.5 - 1.0, 3.0, -0.6, w * 0.5 + 1.0, 3.3, 0.34, 0.06, "n")
	if wet:
		var inn := Cd.rect2(-w * 0.5 + 0.12, 0.14, w * 0.5 - 0.12, 0.60)      # (no deeper: the ledge is two metres broad, and one goes past)
		k.prism("cu.gy", Cd.rect2(-w * 0.5 - 0.06, -0.02, w * 0.5 + 0.06, 0.74), 0.0, 0.52, {"top": false, "bot": false})
		k.band(COPE, Cd.rect2(-w * 0.5 - 0.08, -0.02, w * 0.5 + 0.08, 0.76), inn, 0.52)
		k.prism(WET, inn, 0.1, 0.52, {"top": false, "bot": false, "in": true})
		k.flat("wa.pool", inn, 0.42)
		k.sol_box(-w * 0.5 - 0.06, 0.0, -0.1, w * 0.5 + 0.06, 0.52, 0.74)
		# the ear-shaped mouth it breathes through
		k.lathe_z("bron", Vector3(0, 1.45, -0.50), 0.30, 0.10, 26)
		k.lathe_z("blk", Vector3(0, 1.45, -0.44), 0.19, 0.055, 24)
		k.tube("bron", PackedVector3Array([Vector3(0, 1.16, -0.52), Vector3(0, 1.0, -0.36), Vector3(0, 0.96, -0.16)]), [0.07, 0.06, 0.07], 10, true)
	else:
		k.bx("rockh", -w * 0.5 - 0.06, 0.0, -0.1, w * 0.5 + 0.06, 0.42, 0.16, 0.03, "nb")
		k.sol_box(-w * 0.5 - 0.06, 0.0, -0.1, w * 0.5 + 0.06, 0.42, 0.16)
	var g: RefCounted = z.grow()
	for j in 26:
		var s := g.rng.randf_range(-1.0, 1.0) as float
		var hi: float = 3.32 if j % 3 > 0 else 0.44
		var q := Vector3(s * (w * 0.5 + 0.8), hi, g.rng.randf_range(-0.35, 0.10) if hi > 1.0 else -0.45)
		if hi < 1.0:
			q.x = s * w * 0.40
		if wet and hi < 1.0:
			continue
		g.put(["fern", "ferng", "mossh", "ferng"][j % 4], k.xf * q, INF, 0.55 if hi < 1.0 else 0.8)
	if wet:
		var f := Flow.new()
		for j in 3:
			f.arc(k.xf * Vector3(0.02 * (j - 1), 0.95, -0.15), k.xf.basis * Vector3(0.05 * (j - 1), 0.1, 0.55), p.y + 0.42, 0.018, 0.05, 6, 10)
		f.build(z, "Sob", {"rate": 1.0, "far": 60.0})
	k.pop()


# ------------------------------------------------------------------ the bridge of grass
static func grass_y(t: float) -> float:
	return lerpf(4.46, 1.03, t) - 4.0 * 1.45 * t * (1.0 - t)


static func _grass(z: Node3D, k: Cd) -> void:
	var a := -15.7
	var b := 9.3
	var at := func(t: float, side: float, up: float) -> Vector3: return Vector3(lerpf(a, b, t), grass_y(t) + up, GRASS + side)
	const N := 50
	# a landing on brackets on the palace's side; on the hill's two pillars, a lintel: one goes in to an oath by a door
	k.sb("cu.#8b8475", -17.8, 4.22, GRASS - 2.0, a + 0.1, 4.49, GRASS + 2.0, 0.03, "")
	for s: float in [-1.0, 1.0]:
		k.sb("poly", -17.75, 4.49, GRASS + s * 1.86 - 0.14, a - 0.35, 5.42, GRASS + s * 1.86 + 0.14, 0.0, "b")
		k.bx("cu.#8b8475", -17.75, 5.42, GRASS + s * 1.86 - 0.19, a - 0.33, 5.52, GRASS + s * 1.86 + 0.19, 0.02, "")
	for s: float in [-1.4, 0.0, 1.4]:
		for j in 3:
			k.bx("cu.gy", -17.8, 4.22 - 0.42 * (j + 1), GRASS + s - 0.2, -15.9 - 0.62 * j, 4.23 - 0.42 * j, GRASS + s + 0.2, 0.03, "w")
	for q: Array in [[a + 0.05, 4.49, 0], [b + 0.25, 1.0, 1]]:
		for s: float in [-1.0, 1.0]:
			var x: float = q[0]
			var y: float = q[1]
			k.push(Transform3D(Basis.IDENTITY, Vector3(x, y - (0.0 if int(q[2]) == 0 else 1.5), GRASS + s * 1.16)))
			var h := 1.16 if int(q[2]) == 0 else 4.2
			k.taper("poly", Cd.rect2(-0.42, -0.36, 0.42, 0.36), 0.0, Cd.rect2(-0.32, -0.27, 0.32, 0.27), h, {"bot": false, "topkey": "cu.#8b8475"})
			k.sol_box(-0.42, 0.0, -0.36, 0.42, h, 0.36)
			for u: float in ([0.30, 0.86] if int(q[2]) == 0 else [2.0, 2.62]):      # turns of the hand rope and of the foot rope round it
				for i in 4:
					var r := 0.44
					var ring := PackedVector3Array()
					for c in 13:
						var th := TAU * c / 12.0
						ring.append(Vector3(cos(th) * r, u - 0.13 + 0.075 * i, sin(th) * (r - 0.05)))
					k.tube("rope", ring, 0.042, 6)
			k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(b + 0.25, 3.7, GRASS)))
	k.bx("poly", -1.72, 0.0, -0.36, 1.72, 0.52, 0.36, 0.04)
	k.bx("cu.#8b8475", -1.86, 0.52, -0.44, 1.86, 0.66, 0.44, 0.03)
	for s: float in [1.0, -1.0]:
		k.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3.ZERO))
		var id := "chasm"
		var h := 0.24
		var L := k.song_long(id, h)
		var cut := minf(L, 3.1)
		k.song("ink.v", id, -cut * 0.5, 0.14, h * cut / L, 0.365, cut)
		k.pop()
	k.pop()
	# four ropes under the foot, one for each hand, all of twisted grass
	for q: Array in [[-0.60, -0.05, 0.062], [-0.20, -0.06, 0.062], [0.20, -0.06, 0.062], [0.60, -0.05, 0.062], [-0.80, 1.02, 0.058], [0.80, 1.02, 0.058]]:
		var pts := PackedVector3Array()
		for j in N + 1:
			pts.append(at.call(j / float(N), q[0], q[1]))
		k.tube("rope", pts, q[2], 9)
		var tail := 1.0 if float(q[1]) > 0.5 else 0.0      # they run on to rings in the wall and in the ground
		k.tube("rope", PackedVector3Array([pts[0], Vector3(a, 4.49 + tail * 1.12, pts[0].z * 1.0), Vector3(-17.6, 4.3 + tail * 0.5, pts[0].z)]), q[2], 7)
		k.tube("rope", PackedVector3Array([pts[N], Vector3(b + 0.3, 1.02 + tail * 1.05, pts[N].z), Vector3(b + 2.6, 0.95, pts[N].z)]), q[2], 7)
	# what one treads on: sticks across, a mat of plaited straw along
	var mat: Array = []
	for j in N * 2 + 1:
		var t := j / float(N * 2)
		mat.append(PackedVector3Array([at.call(t, -0.62, 0.045), at.call(t, 0.0, 0.030 + 0.012 * (j % 2)), at.call(t, 0.62, 0.045)]))
	k.sheet("plait", mat, false, 1.0, true)
	for j in N + 1:
		var t := j / float(N)
		k.tube("woodw", PackedVector3Array([at.call(t, -0.74, 0.0), at.call(t, 0.74, 0.0)]), 0.026, 6, true)
	# the sides are laced
	for s: float in [-1.0, 1.0]:
		for j in N * 2:
			var t0 := j / float(N * 2)
			var t1 := (j + 1) / float(N * 2)
			var up := j % 2 == 0
			k.tube("rope", PackedVector3Array([at.call(t0, s * (0.62 if up else 0.80), 0.0 if up else 1.02), at.call(t1, s * (0.80 if up else 0.62), 1.02 if up else 0.0)]), 0.016, 5)
		for j in 13:      # and hung with wool: a knot for every officer who has sworn here and is still alive
			var t := (j + 0.5) / 13.0
			var p: Vector3 = at.call(t, s * 0.84, 1.0)
			k.put(_knot(k, ["ox", "cm", "br", "ox", "bk", "cm", "br"][j % 7]), Transform3D(Basis(Vector3.UP, s * PI * 0.5 - PI * 0.5), p))
	for j in 25:
		var t0 := j / 25.0
		var t1 := (j + 1) / 25.0
		var pts := PackedVector3Array()
		for t: float in [t0, t1]:
			for s: float in [-0.78, 0.78]:
				pts.append(at.call(t, s, 0.05))
				pts.append(at.call(t, s, -0.25))
		k.sol_hull(pts)
		for s: float in [-1.0, 1.0]:
			var w := PackedVector3Array()
			for t: float in [t0, t1]:
				for q: Array in [[0.76, 0.0], [0.90, 0.0], [0.76, 1.15], [0.90, 1.15]]:
					w.append(at.call(t, s * float(q[0]), q[1]))
			k.sol_hull(w)
	# the stone that hangs from the middle of it and keeps it still
	var mid: Vector3 = at.call(0.52, 0.0, 0.0)
	for s: float in [-1.0, 1.0]:
		k.tube("rope", PackedVector3Array([mid + Vector3(0, -0.06, s * 0.6), mid + Vector3(0, -1.5, s * 0.12), mid + Vector3(0, -1.9, 0)]), 0.03, 6)
	k.put(Garden.boulder(k, 2, "rockd"), Transform3D(Basis(Vector3.UP, 0.7).scaled(Vector3(0.95, 1.3, 0.95)), mid + Vector3(0, -2.25, 0)))
	z.thing({"id": "chasm.bridge", "p": Vector3(b + 0.9, 2.2, GRASS + 1.2), "kind": "look", "reach": 2.4})
	z.thing({"id": "chasm.oath", "p": mid + Vector3(0, 1.0, 0.8), "kind": "use", "reach": 2.2})
	Garden.lamp(z, Vector3(b + 1.5, 1.0, GRASS - 2.1), 1.5, "g.amber", "bron", 1.6, 9.0)
	z.omni(Vector3(-16.4, 6.4, GRASS), WARM, 1.4, 8.0, EVE)
	k.put(Parts.arm_lamp(k, "g.amber", "bron"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-17.66, 6.3, GRASS - 2.2)))


static func _knot(k: Cd, hue: String) -> String:
	var nm := "oath_knot_" + hue
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.ball("vt." + hue, Vector3(0, -0.06, 0), 0.055, 10)
	for j in 7:
		var a := TAU * j / 7.0
		p.tube("vt." + hue, PackedVector3Array([Vector3(0, -0.10, 0), Vector3(cos(a) * 0.035, -0.20, sin(a) * 0.035), Vector3(cos(a) * 0.045, -0.34 - 0.03 * (j % 3), sin(a) * 0.045)]), 0.012, 4)
	return nm


# ------------------------------------------------------------------ the bridge of soup
static func _soup(z: Node3D, k: Cd) -> void:
	# two arches on a pier in the stream, whitewashed over, black where the smoke goes; its way climbs a hand in a metre and a half
	const XA := -20.0
	const XB := 19.0
	var sl := 2.5 / 39.0
	k.push(Transform3D(Basis(Vector3(1, sl, 0), Vector3.UP, Vector3(0, 0, 1)), Vector3(XA, -2.5, KITCHEN)))      # (sheared: x along it, y from its way up)
	var arch := Cd.outline("persian", 7.6, 6.7, 20)
	var h0 := -7.6
	const END := 29.2      # (the parapets stop where the hill begins)
	const ALL := 39.0
	var holes: Array = []
	for m: float in [10.9, 20.1]:
		holes.append(Cd.moved(arch, v2(m, -7.32)))
	for s: float in [1.0, -1.0]:
		var hh: Array = []
		for p: PackedVector2Array in holes:
			var q := PackedVector2Array()
			for u in p:
				q.append(v2(u.x if s > 0.0 else ALL - u.x, u.y))
			if s < 0.0:
				q.reverse()
			hh.append(q)
		k.push(Transform3D(Basis(Vector3(s, 0, 0), Vector3.UP, Vector3(0, 0, s)), Vector3(0.0 if s > 0.0 else ALL, 0, s * 1.62)))
		var from := 2.9 if s > 0.0 else ALL - END
		var to := END if s > 0.0 else ALL - 2.9
		k.skin("pt.wh", from, to, h0, -0.30, hh)
		k.bx("cu.gy", from, -0.30, -0.2, to, -0.08, 0.13, 0.02, "n")
		var bits: Array = [[from, to]] if s > 0.0 else [[from, ALL - 6.35], [ALL - 5.05, to]]      # (on its north side a gap: there the scullions go down)
		for q: Array in bits:
			k.skin("pt.wh", q[0], q[1], -0.08, 0.98)
			k.bx("pt.wh", q[0], -0.08, -0.38, q[1], 0.98, -0.005, 0.0, "sb")      # (its outer side is the skin; what is wanted here is the inner)
			k.bx(COPE, q[0], 0.98, -0.44, q[1], 1.08, 0.06, 0.02, "")
		for q: PackedVector2Array in hh:
			k.voussoirs([COPE, "cu.#7b7468"], q, 0.42, -4.45, 0.05, 0.40, 0.0, "")
		for j in 13:      # what the soup needs to see: a hole in the parapet every three steps
			var x := 4.4 + j * 1.95
			if s < 0.0:
				x = ALL - x
				if x > ALL - 6.9 and x < ALL - 4.5:
					continue
			k.bx("void", x - 0.055, 0.12, -0.02, x + 0.055, 0.42, 0.004, 0.0, "")
		k.pop()
		k.bx(COPE, END - 0.25, -0.1, s * 1.43 - 0.26, END + 0.27, 1.28, s * 1.43 + 0.26, 0.03, "b")
	for p: PackedVector2Array in holes:
		k.throat("cu.gy", p, -1.62, 1.62)
	k.flat("cobb", Cd.rect2(0.0, -1.24, ALL, 1.24), 0.01)
	# the pier parts the water
	k.prism("cu.gy", PackedVector2Array([v2(14.7, -1.7), v2(15.5, -2.9), v2(16.3, -1.7), v2(16.3, 1.7), v2(15.5, 2.9), v2(14.7, 1.7)]), h0, -4.0, {"topkey": COPE})
	k.pop()
	# what one stands on, and what one cannot fall over
	for q: Array in [[XA, XB, -1.62, 1.62, -0.3, 0.01], [XA, -15.0, -1.62, -1.24, 0.0, 1.1], [-13.7, 9.4, -1.62, -1.24, 0.0, 1.1], [XA, 9.4, 1.24, 1.62, 0.0, 1.1]]:
		var pts := PackedVector3Array()
		for x: float in [q[0], q[1]]:
			for zz: float in [q[2], q[3]]:
				pts.append(Vector3(x, lane(x) + float(q[4]), KITCHEN + zz))
				pts.append(Vector3(x, lane(x) + float(q[5]), KITCHEN + zz))
		k.sol_hull(pts)
	k.sol_box(-5.3, -9.0, KITCHEN - 1.7, -3.7, -6.0, KITCHEN + 1.7)
	# where the hill's own walk crosses it the parapets stop
	z.thing({"id": "chasm.soup", "p": Vector3(-4.0, lane(-4.0) + 1.2, KITCHEN + 1.0), "kind": "look", "reach": 2.4})
	for x: float in [-10.0, 6.0]:
		Garden.lamp(z, Vector3(x, lane(x) + 1.06, KITCHEN - 1.43), 0.9, "g.oil", "bron", 1.2, 8.0)


# ------------------------------------------------------------------ under the kitchens' windows
static func _kitchens(z: Node3D, k: Cd) -> void:
	# fire behind the five arches as long as the kitchens themselves are put away
	var far: Cd = z.stand_in("kitchen")
	far.quad("cu.bk", Vector3(-19.5, -4.4, -56.0), Vector3(-19.5, -4.4, -18.3), Vector3(-19.5, 4.2, -18.3), Vector3(-19.5, 4.2, -56.0), Vector3(1, 0, 0))
	var dark: Cd = z.stand_in("sea")
	var hole: Array = []
	for j in 6:
		var row := PackedVector3Array()
		var t := j / 5.0
		for i in 17:
			var a := PI * i / 16.0
			row.append(Vector3(-4.0 - 2.6 * t + cos(a) * lerpf(3.0, 1.2, t), lerpf(-9.2, -8.6, t) + sin(a) * lerpf(4.9, 2.2, t), -61.9 - 11.0 * t))
		hole.append(row)
	dark.sheet("cave", hole, false, 1.0)
	dark.quad("blk", Vector3(-9.0, -9.6, -72.8), Vector3(-4.0, -9.6, -72.8), Vector3(-4.0, -5.0, -72.8), Vector3(-9.0, -5.0, -72.8), Vector3(0, 0, 1))
	dark.quad("blk", Vector3(-9.0, -8.95, -61.8), Vector3(0.0, -8.95, -61.8), Vector3(0.0, -8.95, -73.0), Vector3(-9.0, -8.95, -73.0), Vector3.UP)
	for Z: float in HEARTHS:
		far.quad("win.r", Vector3(-19.4, -2.4, Z - 166.0 - 1.6), Vector3(-19.4, -2.4, Z - 166.0 + 1.6), Vector3(-19.4, 2.6, Z - 166.0 + 1.6), Vector3(-19.4, 2.6, Z - 166.0 - 1.6), Vector3(1, 0, 0))
	for q: Array in [[118.0, 1.2], [128.0, 1.2]]:
		z.omni(Vector3(-15.6, 0.6, float(q[0]) - 166.0), Color(1.0, 0.62, 0.32), q[1], 9.0, {"role": "eve", "by": 0.25, "nogi": true})
	# a crane out of the wash-house door, a copper pail for the coldest water there is
	var hz := 138.6 - 166.0
	k.bx("woodw", -18.6, 0.62, hz - 0.11, -9.9, 0.86, hz + 0.11, 0.02)
	k.tube("woodw", PackedVector3Array([Vector3(-16.8, -1.5, hz), Vector3(-12.6, 0.62, hz)]), 0.09, 8, true)
	k.push(Transform3D(Basis.IDENTITY, Vector3(-10.1, 0.48, hz)))
	k.lathe_z("bron", Vector3(0, 0, -0.05), 0.20, 0.10, 20)
	k.pop()
	var pail := Cd.new()
	pail.lathe("copr", PackedVector2Array([v2(0.0, 0.0), v2(0.19, 0.0), v2(0.25, 0.42), v2(0.27, 0.44), v2(0.24, 0.44), v2(0.185, 0.03), v2(0.0, 0.03)]), 22)
	pail.tube("bron", PackedVector3Array([Vector3(-0.25, 0.42, 0), Vector3(-0.17, 0.66, 0), Vector3(0, 0.74, 0), Vector3(0.17, 0.66, 0), Vector3(0.25, 0.42, 0)]), 0.014, 6)
	pail.tube("rope", PackedVector3Array([Vector3(0, 0.74, 0), Vector3(0, 0.95, 0)]), 0.02, 6)
	var low := water(hz) + 0.05
	var mv: Node3D = z.mover("Pail", pail, Transform3D(Basis.IDENTITY, Vector3(-9.9, -2.2, hz)))
	var line := MeshInstance3D.new()
	line.name = "PailRope"
	var cy := CylinderMesh.new()
	cy.top_radius = 0.018
	cy.bottom_radius = 0.018
	cy.height = 1.0
	cy.radial_segments = 6
	cy.rings = 1
	line.mesh = cy
	line.material_override = z.mats.mat("rope")
	line.layers = z.call("layers")
	z.add_child(line)
	var st := {"y": -2.2, "to": -2.2, "wait": 0.0}
	z.tick(func(dt: float) -> void:
		if float(st["wait"]) > 0.0:
			st["wait"] = float(st["wait"]) - dt
			if float(st["wait"]) <= 0.0:
				st["to"] = -2.2
		st["y"] = move_toward(st["y"], st["to"], dt * 1.1)
		if float(st["y"]) <= low + 0.01 and float(st["wait"]) <= 0.0 and float(st["to"]) < -3.0:
			st["wait"] = 2.0
		mv.position.y = st["y"]
		var up := 0.48
		var dn := float(st["y"]) + 0.95
		line.position = Vector3(-9.9, (up + dn) * 0.5, hz)
		line.scale = Vector3(1, maxf(0.01, up - dn), 1))
	z.thing({"id": "chasm.pail", "p": Vector3(-9.9, water(hz) + 1.5, hz + 0.8), "kind": "use", "reach": 2.6, "act": func() -> void: st["to"] = low})
	# the scullions' steps, and the flat rocks where every pan in the house is laid out to dry: from the bridge a field of small suns
	var sy := lane(-14.35) + 0.01
	k.sb("cu.gy", -15.12, sy - 0.4, KITCHEN - 3.0, -13.62, sy, KITCHEN - 1.60, 0.02, "")
	k.sb("poly", -15.05, -8.6, KITCHEN - 2.98, -13.68, sy - 0.4, KITCHEN - 1.62, 0.0, "tb")
	var fz := KITCHEN - 3.0
	var gy := floor_y(-14.35, fz - 9.0) + 0.02
	var run := (sy - gy) * 12.0 / 7.0
	Sets.flight(z, Vector3(-14.35, sy, fz), v2(0, -1), 1.25, sy - gy, run, {"key": "cu.gy", "rail": "bron", "sides": [-1.0, 1.0]})
	_flank(k, -13.725, fz - run, gy, fz, sy, gy - 1.2, 1.0)
	_flank(k, -14.975, fz - run, gy, fz, sy, gy - 1.2, -1.0)
	k.tube("bron", PackedVector3Array([Vector3(-13.68, sy + 0.92, fz), Vector3(-13.68, sy + 0.92, KITCHEN - 1.62)]), 0.024, 8, true)
	k.sol_box(-13.72, sy, fz, -13.64, sy + 1.0, KITCHEN - 1.62)
	k.sol_box(-15.12, sy, fz, -15.04, sy + 1.0, KITCHEN - 1.62)
	var rng := RandomNumberGenerator.new()
	rng.seed = 21
	for j in 46:
		var x := -12.4 + rng.randf() * 2.2 + 0.5 * sin(j * 0.7)
		var w := lerpf(-33.4, -46.0, (j + rng.randf()) / 46.0)
		if _st.at(x, w) < 1.4:
			x = -12.6
		var r := rng.randf_range(0.14, 0.42)
		var tilt := Basis(Vector3(rng.randf_range(-1, 1), 0, rng.randf_range(-1, 1)).normalized(), rng.randf_range(0.05, 0.35))
		k.put(_pan(k, j % 4), Transform3D(tilt.scaled(Vector3.ONE * r), Vector3(x, floor_y(x, w) + 0.05 + 0.05 * r, w)))
	z.prop("xanadu_common_bench", Vector3(-12.2, floor_y(-12.2, -32.0), -32.0), 0.3)
	k.put(Garden.boulder(k, 1, "rockd"), Transform3D(Basis.from_scale(Vector3(2.6, 0.9, 1.9)), Vector3(-10.9, water(-36.0) - 0.1, -36.4)))
	z.thing({"id": "chasm.pans", "p": Vector3(-11.6, -6.6, -37.0), "kind": "look", "reach": 3.0})


## a pan a metre wide, face up: 0 a pan with a handle, 1 a cauldron on its side, 2 a tray, 3 a lid
static func _pan(k: Cd, j: int) -> String:
	var nm := "pan_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	match j:
		0:
			p.lathe("copr", PackedVector2Array([v2(0.0, 0.0), v2(0.72, 0.0), v2(0.98, 0.34), v2(1.02, 0.36), v2(0.94, 0.35), v2(0.70, 0.05), v2(0.0, 0.05)]), 26)
			p.tube("iron", PackedVector3Array([Vector3(0.95, 0.30, 0), Vector3(1.6, 0.44, 0), Vector3(2.3, 0.42, 0)]), [0.06, 0.045, 0.06], 7, true)
		1:
			p.push(Transform3D(Basis(Vector3(0, 0, 1), 1.15), Vector3(0, 0.62, 0)))
			p.lathe("copr", PackedVector2Array([v2(0.0, -0.75), v2(0.55, -0.66), v2(0.90, -0.30), v2(0.95, 0.10), v2(0.78, 0.40), v2(0.84, 0.46), v2(0.74, 0.44), v2(0.86, 0.10), v2(0.80, -0.28), v2(0.48, -0.60), v2(0.0, -0.68)]), 26)
			p.pop()
		2:
			p.lathe("copp", PackedVector2Array([v2(0.0, 0.02), v2(0.90, 0.02), v2(1.0, 0.09), v2(1.04, 0.09), v2(0.92, 0.0)]), 30)
			p.lathe("copr", PackedVector2Array([v2(0.0, 0.05), v2(0.34, 0.03), v2(0.38, 0.02)]), 24)
		_:
			p.lathe("copp", PackedVector2Array([v2(1.0, 0.0), v2(0.96, 0.10), v2(0.60, 0.30), v2(0.12, 0.42), v2(0.10, 0.54), v2(0.15, 0.62), v2(0.0, 0.68)]), 26)
	return nm


# ------------------------------------------------------------------ athwart: the cedar that fell and has not noticed
static func _athwart(z: Node3D, k: Cd) -> void:
	var a := Vector3(11.0, 1.72, 22.6)
	var b := Vector3(-15.4, -2.75, 19.4)
	var d := (b - a).normalized()
	var L := a.distance_to(b)
	var side := d.cross(Vector3.UP).normalized()
	var up := side.cross(d).normalized()
	var rows: Array = []
	for j in 61:
		var t := j / 60.0
		var c := a + d * L * t - Vector3(0, 0.55 * sin(t * PI), 0)
		var r := lerpf(0.78, 0.46, t) * (1.0 + 0.55 * exp(-t * 26.0))
		var row := PackedVector3Array()
		for i in 33:
			var th := TAU * i / 32.0
			var q := r * (1.0 + 0.045 * cos(th * 9.0 + t * 5.0) + 0.03 * cos(th * 17.0 - t * 11.0) + 0.10 * exp(-t * 20.0) * cos(th * 5.0))
			var y := sin(th) * q
			y = minf(y, r * 0.80)      # (the top of it has been dressed with an adze to walk on)
			row.append(c + side * cos(th) * q + up * y)
		rows.append(row)
	k.sheet("bark.c", rows, true, -1.0)
	for e: Array in [[0, a], [60, b]]:
		var c := Vector3.ZERO
		var row: PackedVector3Array = rows[e[0]]
		for q in row:
			c += q / row.size()
		var mid := PackedVector3Array()
		for q in row:
			mid.append(c + (q - c) * 0.02)
		var fan: Array = [row, mid]
		k.sheet("endg", fan, true, -1.0 if int(e[0]) == 60 else 1.0)
	var walk: Array = []
	for j in 41:
		var t := lerpf(0.03, 0.985, j / 40.0)
		var c := a + d * L * t - Vector3(0, 0.55 * sin(t * PI), 0)
		var r := lerpf(0.78, 0.46, t)
		var w := minf(0.40, r * 0.72)
		walk.append(PackedVector3Array([c + side * -w + up * (r * 0.80 + 0.012), c + side * w + up * (r * 0.80 + 0.012)]))
	k.sheet("beam", walk, false, 1.0)
	for j in 26:
		var pts := PackedVector3Array()
		for q: float in [j / 26.0, (j + 1) / 26.0]:
			var c := a + d * L * q - Vector3(0, 0.55 * sin(q * PI), 0)
			var r := lerpf(0.78, 0.46, q)
			for s: float in [-0.55, 0.55]:
				pts.append(c + side * s + up * r * 0.81)
				pts.append(c + side * s - up * r * 0.5)
		k.sol_hull(pts)
	# its roots stand up on the hill, the earth still in them
	var rng := RandomNumberGenerator.new()
	rng.seed = 6
	k.push(Transform3D(Basis(side, up, -d), a - d * 0.30))
	k.put(Garden.boulder(k, 1, "soil"), Transform3D(Basis.from_scale(Vector3(1.9, 1.75, 0.75)), Vector3(0, -0.85, 0.0)))
	for j in 34:
		var th := TAU * (j + rng.randf_range(-0.4, 0.4)) / 34.0
		var o := Vector3(cos(th), sin(th), 0.0)
		var l := rng.randf_range(0.9, 2.2) * (0.6 if sin(th) < -0.35 else 1.0)
		var bend := Vector3(rng.randf_range(-0.45, 0.45), rng.randf_range(-0.45, 0.45), rng.randf_range(0.1, 0.9))
		var r := rng.randf_range(0.05, 0.13)
		var p0 := o * 0.45 + Vector3(0, 0, 0.15)
		var p2 := o * (0.5 + l * 0.55) + bend * 0.45 * l
		var p3 := o * (0.5 + l * 0.80) + bend * 0.95 * l + Vector3(0, -0.12 * l, 0)
		k.tube("bark.c", PackedVector3Array([p0, o * (0.5 + l * 0.28) + bend * 0.10 * l, p2, p3]), [r * 1.5, r, r * 0.55, 0.012], 7)
		for i in 2:
			var off := Vector3(rng.randf_range(-0.6, 0.6), rng.randf_range(-0.7, 0.4), rng.randf_range(-0.2, 0.5)) * 0.5 * l
			k.tube("bark.c", PackedVector3Array([p2, p2 + off * 0.5 + o * 0.12, p2 + off]), [r * 0.45, r * 0.28, 0.006], 5)
	k.pop()
	k.put(Garden.boulder(k, 3, "rockd"), Transform3D(Basis.from_scale(Vector3(1.6, 1.3, 1.6)), a - d * 0.55 + Vector3(0, -0.6, 0)))
	k.sol_cyl(a - d * 0.7 - Vector3(0, 1.8, 0), 0.9, 3.2)
	# a hand rope on iron pins along the north side
	var last := Vector3.INF
	for j in 12:
		var t := lerpf(0.05, 0.96, j / 11.0)
		var c := a + d * L * t - Vector3(0, 0.55 * sin(t * PI), 0)
		var r := lerpf(0.78, 0.46, t)
		var p := c + side * (-0.52 if side.z > 0.0 else 0.52) * (r / 0.62) + up * r * 0.55
		k.tube("iron", PackedVector3Array([p, p + Vector3(0, 1.15, 0)]), 0.022, 7, true)
		var h := p + Vector3(0, 1.12, 0)
		if last != Vector3.INF:
			k.tube("rope", PackedVector3Array([last, last.lerp(h, 0.5) - Vector3(0, 0.14, 0), h]), 0.026, 6)
			k.sol_hull(PackedVector3Array([last, last - Vector3(0, 1.3, 0), h, h - Vector3(0, 1.3, 0), last + Vector3(0, 0, 0.05), h + Vector3(0, 0, 0.05), last + Vector3(0, -1.3, 0.05), h + Vector3(0, -1.3, 0.05)]))
		last = h
	# and out of its upper side have grown five young trees, straight up
	var g: RefCounted = z.grow()
	var bodies: int = g.body.size()
	for q: Array in [[0.16, 0.95], [0.33, 1.2], [0.52, 0.8], [0.70, 1.05], [0.86, 0.75]]:
		var t: float = q[0]
		var c := a + d * L * t - Vector3(0, 0.55 * sin(t * PI), 0)
		var r := lerpf(0.78, 0.46, t)
		g.put("cedar.s", c + side * (0.62 if side.z > 0.0 else -0.62) * (r / 0.62) + up * r * 0.25, INF, q[1])
	g.body.resize(bodies)      # (they give way to whoever goes over)
	z.thing({"id": "chasm.cedar", "p": Vector3(11.8, 2.4, 24.6), "kind": "look", "reach": 2.8})


## on the far side of it, where the trunk rests on the palace's own ledge, somebody has a seat; nobody knows who fills the second cup
static func _waiting(z: Node3D, k: Cd) -> void:
	var c := Vector3(-16.95, -2.44, 19.5)
	k.sb("poly", X0 - 0.1, -4.6, 16.6, -14.6, c.y - 0.12, 22.6, 0.0, "tb")
	k.sb("cu.gy", X0 - 0.1, c.y - 0.12, 16.55, -14.52, c.y, 22.65, 0.03, "b")
	_rail(k, PackedVector3Array([Vector3(-16.7, c.y, 16.72), Vector3(-14.7, c.y, 16.72), Vector3(-14.7, c.y, 18.55)]))
	_rail(k, PackedVector3Array([Vector3(-14.7, c.y, 20.35), Vector3(-14.7, c.y, 22.45), Vector3(-16.7, c.y, 22.45)]))
	k.push(Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)), c))
	k.bx("rockd", -1.0, 0.0, -1.0, 1.0, 0.44, 0.34, 0.03, "b")
	k.sol_box(-1.0, 0.0, -1.0, 1.0, 0.44, 0.34)
	for s: float in [-0.48, 0.48]:
		k.put(Parts.cushion(k, "wo.#4a3a2e", 0.9, 0.62, 0.10, "wo.#241914"), Transform3D(Basis.IDENTITY, Vector3(s, 0.44, -0.15)))
	k.put(Parts.cup(k, "gz.#2f4a40", 0.10), Transform3D(Basis.IDENTITY, Vector3(-0.06, 0.445, 0.20)))
	k.put(Parts.cup(k, "gz.#2f4a40", 0.10), Transform3D(Basis.IDENTITY, Vector3(0.12, 0.445, 0.24)))
	k.lathe_at("food.soup", v2(0.12, 0.24), PackedVector2Array([v2(0.0385, 0.445 + 0.086), v2(0.0, 0.445 + 0.086)]), 18)      # that one is full
	k.pop()
	k.put(Parts.horn_lamp(k, 1.35, 0.52), Transform3D(Basis.IDENTITY, Vector3(-16.45, 0.42, 19.5)))
	k.tube("bron", PackedVector3Array([Vector3(-17.2, 0.30, 19.5), Vector3(-16.8, 0.52, 19.5), Vector3(-16.42, 0.45, 19.5)]), 0.022, 7, true)
	z.omni(Vector3(-16.2, -0.5, 19.5), WARM, 1.1, 6.0, {"nogi": true, "shadow": true, "cube": true})
	z.thing({"id": "chasm.lover", "p": Vector3(-16.2, -1.8, 19.5), "kind": "sit", "reach": 2.2})


# ------------------------------------------------------------------ the green hill
static func _hill(z: Node3D, k: Cd) -> void:
	# its walk: grey gravel between two lines of slate, dipping to let the soup go by
	const F0 := -8.0      # (before the Vizier's front nothing grows: from kerb to wall it is raked)
	const F1 := 25.0
	var court: Array = []
	for j in 34:
		var w := lerpf(F0, F1, j / 33.0)
		var row := PackedVector3Array()
		for i in 5:
			var x := lerpf(14.90, 18.70, i / 4.0)
			row.append(Vector3(x, maxf(top(x, w), yw(w)) + 0.020, w))
		court.append(row)
	k.sheet("grav", court, false, -1.0)
	for w: float in [F0, F1]:
		k.bx("cu.sl", 14.93, yw(w) - 0.1, w - 0.09, 18.5, yw(w) + 0.16, w + 0.09, 0.01, "b")
	for q: Array in [["grav", 12.45, 14.75, 0.012], ["cu.sl", 12.27, 12.45, 0.035], ["cu.sl", 14.75, 14.93, 0.035]]:
		var rows: Array = []
		for j in 134:
			var w := lerpf(-67.8, 66.0, j / 133.0)
			var y := yw(w) + float(q[3])
			rows.append(PackedVector3Array([Vector3(q[1], y, w), Vector3(q[2], y, w)]))
		k.sheet(str(q[0]), rows, false, -1.0)
		if str(q[0]) == "cu.sl":
			for x: float in [q[1], q[2]]:
				var side: Array = []
				for j in 134:
					var w := lerpf(-67.8, 66.0, j / 133.0)
					side.append(PackedVector3Array([Vector3(x, yw(w) - 0.10, w), Vector3(x, yw(w) + 0.035, w)]))
				k.sheet("cu.sl", side, false, 1.0, true)
	for q: Array in [[9.6, 12.27, GRASS, 1.6], [9.0, 12.27, 48.0, 1.5]]:      # and its side ways: to the bridge, to the stair
		k.flat("grav", Cd.rect2(q[0], float(q[2]) - float(q[3]) * 0.5, q[1], float(q[2]) + float(q[3]) * 0.5), 1.014)
	# seats that look over the edge; lamps
	for w: float in [-34.0, 10.0, 34.0]:
		k.put(Garden.bench(k, 1.7, "cu.sl"), Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(15.5, yw(w) + 0.01, w)))
		z.thing({"id": "chasm.hill.bench", "p": Vector3(15.3, yw(w) + 0.6, w), "kind": "sit", "reach": 1.8})
	for w: float in [-52.0, -28.0, 14.0, 30.0, 45.0, 60.0]:
		Garden.lamp(z, Vector3(15.2, yw(w), w), 1.5, "g.amber", "bron", 1.4, 9.0)
	# a hedge along the ministries' side
	var way: Array = []      # (between them the way to the Vizier's garden)
	for j in 5:
		var w := -12.0 + lerpf(-0.86, 0.86, j / 4.0)
		var row := PackedVector3Array()
		for i in 5:
			var x := lerpf(14.90, 18.25, i / 4.0)
			row.append(Vector3(x, maxf(top(x, w), yw(w)) + 0.022, w))
		way.append(row)
	k.sheet("grav", way, false, -1.0)
	for q: Array in [[-60.0, -24.0], [-16.4, -13.2], [-10.8, -7.0]]:
		z.grow().hedge(k, Vector3(17.7, top(17.7, (float(q[0]) + float(q[1])) * 0.5) - 0.1, q[0]), Vector3(17.7, top(17.7, (float(q[0]) + float(q[1])) * 0.5) - 0.1, q[1]), 0.8, 1.3)
	var g: RefCounted = z.grow()
	var ns := FastNoiseLite.new()
	ns.seed = 3
	ns.frequency = 0.10
	Garden.field(z, Rect2(15.1, -60.0, 2.2, 126.0), 0.42, func(x: float, w: float) -> Variant:
		if w > F0 - 0.3 and w < F1 + 0.3 or absf(w + 12.0) < 1.0 or absf(w - KITCHEN) < 3.0 or absf(w + 34.0) < 1.3 or absf(w - 34.0) < 1.3 or x < 15.4 and g.rng.randf() < 0.5:
			return ""
		var u := ns.get_noise_2d(x * 3.0, w)
		if x > 16.4:
			return "sprig"
		return ["themeda", 0.7] if u > 0.16 else (["fern", 0.7] if u > -0.10 else ["ferng", 0.6]), top)
	Garden.field(z, Rect2(9.0, -60.0, 3.1, 126.0), 0.55, func(x: float, w: float) -> Variant:
		if absf(w - KITCHEN) < 3.2 or absf(w - GRASS) < 1.7 or absf(w - 48.0) < 1.6 or w > 47.0 and x < 9.4 or absf(w - 22.6) < 1.5:
			return ""
		var u := ns.get_noise_2d(x * 2.0 + 90.0, w)
		return "fern" if u > 0.10 else (["themeda", 0.8] if u > -0.04 else ("mossh" if g.rng.randf() < 0.4 else "")), top)


## along the brink, a long step back from it, posts of oak and two ropes. Where a way goes over they leave off; behind the walk's south end they close it
static func _ropes(k: Cd) -> void:
	var p := k.piece("ropepost", 90.0)
	p.bx("oak.d", -0.05, -0.35, -0.05, 0.05, 0.98, 0.05, 0.008, "b")
	p.taper("oak.d", Cd.rect2(-0.05, -0.05, 0.05, 0.05), 0.98, Cd.rect2(-0.014, -0.014, 0.014, 0.014), 1.025, {"bot": false})
	for run: PackedVector2Array in [PackedVector2Array([v2(9.05, -67.7), v2(9.05, -22.1)]), PackedVector2Array([v2(9.05, -17.9), v2(9.05, -3.0)]), PackedVector2Array([v2(9.05, 0.15), v2(9.05, 21.7)]),
			PackedVector2Array([v2(9.05, 23.3), v2(9.05, 47.05)]), PackedVector2Array([v2(9.05, 48.98), v2(9.05, 66.3), v2(18.2, 66.3)])]:
		var last := Vector3.INF
		for c in run.size() - 1:
			var n := ceili(run[c].distance_to(run[c + 1]) / 1.7)      # (the brink is lumpy: any longer and the rope runs into the grass)
			for j in range(0 if c == 0 else 1, n + 1):
				var w := run[c].lerp(run[c + 1], float(j) / n)
				var q := Vector3(w.x, top(w.x, w.y), w.y)
				k.put("ropepost", Transform3D(Basis(Vector3.UP, sin((w.x + w.y) * 7.0) * 0.16), q))
				if last != Vector3.INF:
					var m := last.lerp(q, 0.5)
					var hump := maxf(top(m.x, m.z) - m.y, 0.0)      # (it is drawn tighter over a hump)
					for h: Array in [[0.90, 0.050], [0.46, 0.035]]:
						var l := PackedVector3Array()
						for i in 9:
							var t := i / 8.0
							l.append(last.lerp(q, t) + Vector3(0, float(h[0]) + (hump * 0.6 - float(h[1]) * (0.7 + 0.5 * absf(sin(w.y * 3.0)))) * sin(t * PI), 0))
						k.tube("rope", l, 0.013, 6)
					var side := Vector3(q.z - last.z, 0, last.x - q.x).normalized() * 0.04
					m.y += hump
					for e: Array in [[last, m], [m, q]]:
						var h8 := PackedVector3Array()
						for u: Vector3 in e:
							for s: float in [-1.0, 1.0]:
								h8.append(u + side * s - Vector3(0, 0.4, 0))
								h8.append(u + side * s + Vector3(0, 0.95, 0))
						k.sol_hull(h8)
				last = q


# ------------------------------------------------------------------ what grows in it
static func _cover(z: Node3D, k: Cd) -> void:
	var g: RefCounted = z.grow()
	var rng: RandomNumberGenerator = g.rng
	# cedars on both brinks, leaning over until they meet
	for q: Array in [[9.9, -62.0, 0.20, 1.0], [10.6, -52.0, 0.26, 1.15], [9.7, -42.0, 0.18, 0.9], [10.4, -31.0, 0.24, 1.2], [10.8, -11.5, 0.22, 1.0], [9.9, 27.6, 0.25, 1.15],
			[10.4, 62.0, 0.10, 1.1], [-15.6, -52.0, -0.20, 0.8], [-15.5, -9.6, -0.24, 0.85], [-15.2, 31.0, -0.23, 0.9], [-15.6, 41.0, -0.18, 1.1], [-15.4, 52.0, -0.22, 1.0], [-11.0, 68.5, 0.0, 1.15], [-14.6, 71.5, 0.0, 0.95],
			[6.4, 71.0, 0.0, 1.05], [11.4, 72.6, 0.0, 1.2], [-9.0, -64.5, 0.0, 1.0], [2.2, -64.6, 0.05, 1.1]]:
		var x: float = q[0]
		var w: float = q[1]
		var key: String = "pagfir" if int(absf(w)) % 3 != 1 else "cedar"
		var s := float(q[3]) * (0.72 if key == "pagfir" else 0.60)
		var p := Vector3(x, top(x, w) - 0.25, w)
		if not g.at.has(key):
			g.at[key] = []
		(g.at[key] as Array).append(Transform3D(Basis(Vector3(0, 0, 1), q[2]) * Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * s), p))
		g.body.append([p, 0.34 * float(q[3]), 2.6])
		for j in 6:      # roots that hold on to the edge
			var th := TAU * j / 6.0 + w
			var l := rng.randf_range(0.8, 1.8)
			var e := p + Vector3(cos(th) * l, 0, sin(th) * l)
			k.tube("bark.c", PackedVector3Array([p + Vector3(cos(th) * 0.18, 0.55, sin(th) * 0.18), p + Vector3(cos(th) * 0.5, 0.30, sin(th) * 0.5), Vector3(e.x, top(e.x, e.z) - 0.12, e.z)]), [0.13, 0.10, 0.03], 7, true)
	# ferns wherever the rock has a step: taken from its own two ledges
	var st := stations(0.8)
	for j in st.size():
		var p: Vector2 = st[j][0]
		var n: Vector2 = st[j][1]
		var wd: float = st[j][3]
		if wd < 1.2 or p.y > 44.0 and p.x > 0.0:
			continue
		var gy := floor_y(p.x, p.y)
		var T := top(p.x + n.x * wd, p.y + n.y * wd)
		for h: float in [0.46, 0.81]:
			if p.x > 5.4 and p.y > 11.0 and p.y < 46.0 and h < 0.5:
				continue
			for i in 2:
				var y := lerpf(gy, T, h)
				var at := Vector3(p.x, y, p.y)
				var o := _off(at + Vector3(n.x, 0, n.y) * wd * h, h, wd, y - water(p.y)) - 0.10
				var key: String = ["fern", "ferng", "mossh", "curtain2", "fern", "mossh"][rng.randi() % 6]
				if rng.randf() < 0.72:
					g.put(key, at + Vector3(n.x, 0, n.y) * o + Vector3(-n.y, 0, n.x) * rng.randf_range(-0.4, 0.4), INF, rng.randf_range(0.7, 1.25))
	# the floor: ferns by the walls, stones by the water; and from the soup bridge down to the caves, where the kitchens' flies come, the ones that eat
	var ns := FastNoiseLite.new()
	ns.seed = 8
	ns.frequency = 0.09
	Garden.field(z, Rect2(-13.8, -57.5, 19.6, 107.0), 0.62, func(x: float, w: float) -> Variant:
		var j := clampi(roundi((w + 59.0) * 4.0), 0, _side.size() - 1)
		var q: Vector2 = _side[j]
		var edge := minf(x - q.x, q.y - x)
		var s := _st.at(x, w)
		if edge < 0.15 or s < 1.25 or _pa.at(x, w) < 0.85 or x > 4.1 and w > 11.0 or x < -10.0 and w < -30.0 and w > -47.0 or x < -13.2 and w < -20.0:
			return ""
		var u := ns.get_noise_2d(x * 1.6, w)
		if w < -6.0 and s < 4.6:
			if u > 0.17:
				return ["cobra", 1.0]
			if u > 0.02:
				return ["wine", 0.9]
			if u > -0.10:
				return ["ferng", 1.1]
			return ["fern", 1.0] if g.rng.randf() < 0.4 else ""
		if edge < 2.6 and u > -0.22:
			return ["fern", 1.25] if g.rng.randf() < 0.7 else ["ferng", 1.2]
		return "ferng" if u > 0.24 else "", floor_y)
	# long green hair of its own, over the edges
	for q: Array in [[-13.8, 60.4], [-9.4, 64.2], [2.6, 63.6]]:
		for j in 5:
			g.put("curtain", Vector3(float(q[0]) + rng.randf_range(-0.8, 0.8), top(q[0], q[1]) + 0.05, float(q[1]) + rng.randf_range(-0.5, 0.5)), INF, rng.randf_range(0.9, 1.4))
	z.thing({"id": "chasm.eaters", "p": Vector3(-3.4, -7.0, -24.0), "kind": "look", "reach": 2.6})
	var post := v2(-3.35, -55.2)      # by the mouth a slate in a frame, for the names of whoever is in there; and it is wiped
	k.push(Transform3D(Basis(Vector3.UP, 0.30), Vector3(post.x, floor_y(post.x, post.y), post.y)))
	for s: float in [-1.0, 1.0]:
		k.tube("wal", PackedVector3Array([Vector3(s * 0.40, -0.3, -0.03), Vector3(s * 0.40, 1.72, -0.03)]), 0.028, 8, true)
	k.bx("cu.sl", -0.40, 0.92, -0.030, 0.40, 1.58, -0.008, 0.0)
	for q: Array in [[-0.44, 0.86, 0.44, 0.92], [-0.44, 1.58, 0.44, 1.64], [-0.44, 0.92, -0.38, 1.58], [0.38, 0.92, 0.44, 1.58]]:
		k.bx("wal", q[0], q[1], -0.045, q[2], q[3], 0.008, 0.004)
	k.bx("wal", -0.44, 0.835, 0.0, 0.44, 0.862, 0.075, 0.004)
	k.tube("pt.wh", PackedVector3Array([Vector3(0.12, 0.868, 0.045), Vector3(0.175, 0.868, 0.052)]), 0.0055, 7, true)
	k.ball("mu.#a59a84", Vector3(-0.21, 0.884, 0.040), 0.042, 9, 0.50)      # and the rag it was done with
	k.ball("mu.#b3a88f", Vector3(-0.165, 0.880, 0.048), 0.028, 8, 0.55)
	k.sol_box(-0.44, 0.0, -0.08, 0.44, 1.7, 0.06)
	k.pop()
	z.thing({"id": "chasm.cave", "p": Vector3(-2.9, -6.8, -55.0), "kind": "look", "reach": 3.0})
	z.dust(Vector3(-3.0, -3.0, 44.0), Vector3(16.0, 8.0, 26.0), 90, Color(0.9, 0.97, 1.0), 0.012)
