extends RefCounted
## ONE RESIDENT'S FIGURE (2026-12-23): a pleated robe, a mantle on the shoulders, sleeves that hang and hide the hands, a deep hood and
## a face that shows nothing: porcelain with its eyes shut, or a veil. Built as three poses (stood, sat, knelt) with the same vertices
## in the same order, so sn_folk.gd can lay one over another as shapes the shader goes between (shaders/sn_robe.gdshader). Facing +z,
## feet at the origin, 1.80 m to the top of the hood. `ao` is what the folds, the mantle and the sleeves keep from the light, a value a
## vertex, beside the kit's own arrays.

const Kit := preload("res://sanctum/sn_kit.gd")
const Parts := preload("res://sanctum/sn_parts.gd")

const FOLK := {      # kind: robe, stole, trim, face ("mask": porcelain, "veil": cloth over it), what else is worn
	"clerk": ["robe.a", "robe.k", "brass", "mask", ["satchel"]], "proxy": ["robe.g", "robe.k", "gilt", "mask", ["tablet"]], "censor": ["robe.k", "robe.g", "gilt", "mask", ["crown"]],
	"steward": ["robe.w", "robe.g", "gilt", "mask", ["fillet"]], "asker": ["robe.s", "robe.a", "", "veil", []], "asker2": ["robe.a", "robe.s", "", "veil", []], "quiet": ["robe.w", "robe.w", "brass", "veil", ["fillet"]]}

# height, half width, half depth, how far forward, how deep the pleats: the skirt of each pose, then the trunk they share (it sinks)
const SKIRT := {
	"stand": [[0.012, 0.315, 0.285, -0.025, 0.052], [0.06, 0.306, 0.276, -0.022, 0.052], [0.16, 0.290, 0.258, -0.016, 0.050], [0.30, 0.268, 0.234, -0.010, 0.047], [0.46, 0.246, 0.212, -0.004, 0.042],
		[0.62, 0.226, 0.190, 0.0, 0.036], [0.78, 0.206, 0.170, 0.0, 0.028], [0.90, 0.190, 0.152, 0.0, 0.019]],
	"sit": [[0.012, 0.285, 0.300, 0.215, 0.045], [0.08, 0.276, 0.300, 0.210, 0.045], [0.20, 0.262, 0.300, 0.200, 0.040], [0.32, 0.250, 0.302, 0.185, 0.030], [0.41, 0.240, 0.300, 0.165, 0.016],
		[0.465, 0.228, 0.272, 0.135, 0.008], [0.505, 0.208, 0.215, 0.075, 0.008], [0.535, 0.186, 0.160, 0.020, 0.008]],
	"kneel": [[0.012, 0.290, 0.385, -0.105, 0.050], [0.03, 0.286, 0.380, -0.100, 0.050], [0.06, 0.278, 0.366, -0.095, 0.045], [0.10, 0.266, 0.342, -0.085, 0.038], [0.135, 0.252, 0.305, -0.065, 0.030],
		[0.165, 0.236, 0.262, -0.045, 0.020], [0.19, 0.214, 0.210, -0.022, 0.012], [0.215, 0.192, 0.165, -0.005, 0.008]]}
const TRUNK := [[1.00, 0.172, 0.136, 0.0, 0.008], [1.06, 0.178, 0.142, 0.002, 0.010], [1.14, 0.190, 0.148, 0.004, 0.009], [1.24, 0.204, 0.148, 0.002, 0.007], [1.33, 0.214, 0.138, -0.002, 0.004],
	[1.40, 0.206, 0.116, -0.008, 0.002], [1.45, 0.166, 0.096, -0.010, 0.001], [1.50, 0.108, 0.084, -0.006, 0.0]]
## the mantle: its height at the side, before and behind, then half width, how far before, how far behind. It lies on the shoulders and
## falls from them; behind, it comes to a point under the shoulder blades
const MANTLE := [[1.195, 1.285, 1.110, 0.256, 0.150, 0.150], [1.135, 1.238, 1.022, 0.284, 0.178, 0.182], [1.145, 1.248, 1.034, 0.292, 0.188, 0.191], [1.235, 1.300, 1.165, 0.281, 0.184, 0.185],
	[1.322, 1.352, 1.290, 0.258, 0.168, 0.174], [1.383, 1.400, 1.385, 0.222, 0.142, 0.156], [1.424, 1.440, 1.443, 0.176, 0.119, 0.134], [1.462, 1.474, 1.490, 0.133, 0.102, 0.114], [1.512, 1.515, 1.535, 0.108, 0.094, 0.104]]
## the hood by its height: half width, how far back, how far before its edge comes. A head is in it, and the cloth is more than the head
## needs: it lies in a fold on the nape and has a peak to it, behind
const HOOD := [[-0.056, 0.134, 0.128, 0.052], [-0.024, 0.114, 0.126, 0.078], [0.012, 0.104, 0.134, 0.094], [0.060, 0.104, 0.138, 0.100], [0.115, 0.110, 0.140, 0.102], [0.165, 0.113, 0.146, 0.104],
	[0.205, 0.108, 0.148, 0.103], [0.236, 0.094, 0.142, 0.098], [0.260, 0.074, 0.128, 0.088], [0.276, 0.051, 0.108, 0.072], [0.286, 0.029, 0.086, 0.052], [0.2905, 0.012, 0.068, 0.030], [0.2925, 0.0, 0.056, 0.014]]
const DROP := {"stand": 0.0, "sit": 0.43, "kneel": 0.76}
const HANDS := {"stand": Vector3(0.0, 1.050, 0.222), "sit": Vector3(0.0, 1.005, 0.285), "kneel": Vector3(0.0, 1.150, 0.240)}
const LAP := {"stand": [[0.82, 0.076, 0.206], [0.56, 0.084, 0.252]], "sit": [[0.962, 0.076, 0.250], [0.890, 0.084, 0.455]], "kneel": [[0.968, 0.076, 0.226], [0.862, 0.084, 0.306]]}
const TILT := {"stand": 0.05, "sit": 0.24, "kneel": 0.55}
## three ways to stand, one a cut: hands in the sleeves before the breast; hands let down, the head as well; hands high, holding what he came
## with, and an eye on whoever is next to him. (A file of eighty in one pose is a file of one man.) Where the hands are, how far the head is
## bent, how far it is turned
const STANDS := [[Vector3(0.0, 1.050, 0.222), 0.05, 0.0], [Vector3(0.0, 0.932, 0.206), 0.19, -0.05], [Vector3(0.0, 1.112, 0.232), 0.11, 0.22]]

var k: Kit = Kit.new()
var tilt := 0.0
var ao := {}                 # key -> PackedFloat32Array


static func build(kind: String, pose: String, v: int, lod: int) -> RefCounted:
	var s: RefCounted = (load("res://sanctum/sn_person.gd") as Script).new()
	s.call("_build", kind, pose, v, lod)
	return s


## one of them into a kit of one's own (tools/see_part.gd)
static func see(kit: RefCounted, kind: String, pose: String, v: int) -> void:
	var s: RefCounted = (load("res://sanctum/sn_person.gd") as Script).new()
	s.set("k", kit)
	s.call("_build", kind, pose, v, 1)


## everything drawn in `key` since the last call is this much in the light
func _lit(key: String, a: float) -> void:
	var q: PackedFloat32Array = ao.get(key, PackedFloat32Array())
	var n: int = k.buf(key).v.size()
	while q.size() < n:
		q.append(a)
	ao[key] = q


## rows of points and, point for point, their light
func _sheet(key: String, rows: Array, lit: PackedFloat32Array, closed: bool, sg: float) -> void:
	_lit(key, 1.0)
	k.sheet(key, rows, closed, sg)
	var q: PackedFloat32Array = ao[key]
	q.append_array(lit)
	ao[key] = q


func _build(kind: String, pose: String, v: int, lod: int) -> void:
	var f: Array = FOLK[kind]
	var hi := lod > 0
	var trim := "robe." + str(f[2]) if f[2] != "" else ""
	var g := RandomNumberGenerator.new()
	g.seed = 71 + v * 37 + hash(kind) % 1000
	var ph := g.randf() * TAU
	var p2 := g.randf() * TAU
	var drop: float = DROP[pose]
	var st: Array = STANDS[v % 3] if pose == "stand" else [HANDS[pose], TILT[pose], 0.0]
	# the robe
	var n := 88 if hi else 20
	var pl: float = [9.0, 8.0, 10.0][v % 3] if hi else 5.0
	var knee := PI * 0.5 + (0.42 if v % 2 == 0 else -0.42)          # (the leg one does not stand on)
	var rows: Array = []
	var lit := PackedFloat32Array()
	var up: Array = (SKIRT[pose] as Array) + (TRUNK as Array).map(func(r: Array) -> Array: return [float(r[0]) - drop, r[1], r[2], r[3], r[4]])
	for j in up.size():
		var r: Array = up[j]
		var row := PackedVector3Array()
		var y1 := float(r[0])
		for i in n + 1:
			var a := TAU * (i % n) / n
			var s := _fold(a, pl, ph, p2)
			var back := maxf(0.0, -sin(a))
			var amp := float(r[4]) * (0.70 + 0.55 * back + 0.28 * sin(3.0 * a + p2 * 1.7)) * (1.0 if hi else 0.6)
			var fold := (s - 0.55) * amp
			var px := cos(a) * (float(r[1]) + fold)
			var pz := float(r[3]) + sin(a) * (float(r[2]) + fold)
			if pose == "stand" and j < 8:
				pz -= 0.055 * back * smoothstep(0.42, 0.0, y1)                 # it trails a little
				var kn := exp(-pow((a - knee) / 0.40, 2.0)) * exp(-pow((y1 - 0.50) / 0.24, 2.0))
				pz += 0.030 * kn
				px += 0.012 * sin(PI * clampf(y1 / 0.9, 0.0, 1.0)) * (-1.0 if v % 2 == 0 else 1.0)
			row.append(Vector3(px, y1, pz))
			var L := 1.0 - 0.58 * (1.0 - s) * minf(1.0, amp / 0.036)
			var y0 := float((TRUNK[j - 8] as Array)[0]) if j >= 8 else 0.0
			if j >= 8 and y0 < 1.27:
				L *= 1.0 - 0.45 * smoothstep(0.1, 0.8, sin(a))                 # (behind the sleeves)
				L *= 1.0 - 0.35 * back * smoothstep(1.0, 1.2, y0)
			elif j >= 8:
				L *= 0.45                                                       # (under the mantle)
			lit.append(L * (0.80 if j == 0 else 1.0))
		rows.append(row)
	_sheet(f[0], rows, lit, true, -1.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, -drop, 0)))
	_sleeves(f, trim, st[0], hi)
	if hi and v % 3 == 2 and (f[4] as Array).is_empty():      # (those who ask: the paper it is written on)
		k.push(Transform3D(Basis(Vector3.UP, -0.12) * Basis(Vector3.RIGHT, -0.70), (st[0] as Vector3) + Vector3(-0.012, 0.022, 0.056)))
		k.bx("robe.w", -0.056, 0.0, 0.0, 0.056, 0.158, 0.005, 0.0)
		k.bx("robe.w", -0.056, 0.006, 0.005, 0.054, 0.082, 0.009, 0.0)      # (folded once, the lower half forward)
		k.pop()
	_stole(f, trim, LAP[pose], hi)
	if trim != "":
		k.push(Transform3D(Basis.IDENTITY.scaled(Vector3(1.0, 1.0, 0.80)), Vector3(0, 1.0, 0)))
		k.lathe(trim, PackedVector2Array([Vector2(0.171, -0.014), Vector2(0.183, -0.010), Vector2(0.183, 0.014), Vector2(0.171, 0.018)]), 24 if hi else 10)
		k.pop()
	_mantle(f, trim, hi, ph, p2)
	_worn(f, trim, hi)
	tilt = st[1]
	var head := Transform3D(Basis(Vector3.UP, st[2]) * Basis(Vector3.RIGHT, tilt), Vector3(0, 1.53, 0.0))
	k.push(head)
	_hood(f, trim, hi)
	k.pop()
	_fall(f, trim, hi, head, p2)
	k.pop()
	for key: String in k.bufs:
		_lit(key, 1.0)


## how far out the cloth stands at an angle, 0 to 1: folds of every width, where a pleater would have made them all one
static func _fold(a: float, m: float, p1: float, p2: float) -> float:
	return pow(0.5 + 0.5 * cos(m * (a + 0.17 * sin(2.0 * a + p1) + 0.09 * sin(5.0 * a + p2)) + p1), 0.72)


## the arms, bent before the breast, each hand in the other's sleeve: the left cuff goes over the right, and hangs
func _sleeves(f: Array, trim: String, hands: Vector3, hi: bool) -> void:
	for s: float in [-1.0, 1.0]:
		var over := s > 0.0
		var way := PackedVector3Array([Vector3(s * 0.160, 1.330, -0.010), Vector3(s * 0.240, 1.078, 0.006), hands + Vector3(-0.050, 0.004, 0.012)])
		if not over:      # (this one goes in at the other's mouth: a turn at the wrist)
			way = PackedVector3Array([Vector3(s * 0.160, 1.330, -0.010), Vector3(s * 0.240, 1.078, 0.012), hands + Vector3(-0.112, 0.004, -0.020), hands + Vector3(0.045, 0.004, -0.064)])
		var arm := Kit.bend(way, 0.12, 5 if hi else 1)
		var m := arm.size()
		var seg := 16 if hi else 6
		var rows: Array = []
		var lit := PackedFloat32Array()
		var last := []
		var tan: Array[Vector3] = []
		var top: Array[Vector3] = []
		for q in m:
			tan.append((arm[mini(q + 1, m - 1)] - arm[maxi(q - 1, 0)]).normalized())
			top.append(Vector3.UP)
		for q in range(m - 1, -1, -1):
			var ref: Vector3 = Vector3.UP if q == m - 1 else top[q + 1]
			top[q] = (ref - tan[q] * ref.dot(tan[q])).normalized()
		for j in m + 2:
			var q := mini(j, m - 1)
			var t := float(q) / (m - 1)
			var T := tan[q]
			var u := top[q]
			var sd := T.cross(u).normalized()
			var r := lerpf(0.050, 0.074, smoothstep(0.15, 0.62, t)) * (1.0 if over else lerpf(1.0, 0.76, smoothstep(0.55, 0.95, t)))
			var hang := (0.150 if over else 0.012) * smoothstep(0.52, 1.0, t)
			var c := arm[q]
			var shut := 1.0
			if j == m:          # turned in at the cuff, and away into the dark
				shut = 0.84
				c -= T * 0.012
			elif j == m + 1:
				shut = 0.02
				c -= T * 0.080 + u * hang * 0.35
			var row := PackedVector3Array()
			for i in seg + 1:
				var a := TAU * (i % seg) / seg
				var y := sin(a) * r if sin(a) > 0.0 else sin(a) * (r + hang)
				row.append(c + (sd * cos(a) * r * (1.0 - 0.30 * smoothstep(0.0, 1.0, -sin(a)) * smoothstep(0.5, 1.0, t)) + u * y) * shut)
				lit.append((1.0 - 0.50 * smoothstep(0.0, -1.0, sin(a)) * smoothstep(0.25, 0.6, t)) * lerpf(0.40, 1.0, smoothstep(0.05, 0.30, t)) * (1.0 if j < m else (0.45 if j == m else 0.05)))
			rows.append(row)
			if j < m:
				last = [row, T]
		_sheet(f[0], rows, lit, true, -1.0)
		if trim != "" and hi and over:      # an edge of it in metal thread
			var a0: PackedVector3Array = last[0]
			var T0: Vector3 = last[1]
			var o := PackedVector3Array()
			var o2 := PackedVector3Array()
			var mid := Vector3.ZERO
			for i in seg:
				mid += a0[i] / seg
			for i in seg + 1:
				o.append(mid + (a0[i] - mid) * 1.035 - T0 * 0.016)
				o2.append(mid + (a0[i] - mid) * 1.035 + T0 * 0.002)
			k.sheet(trim, [o, o2], true, -1.0)


## two bands down the front, over the lap of one who sits
func _stole(f: Array, trim: String, lap: Array, hi: bool) -> void:
	for s: float in [-1.0, 1.0]:
		var pts: Array = []
		var lit := PackedFloat32Array()
		# height, how far from the middle, how far before, and the light there
		var way: Array = [[1.545, 0.058, 0.040, 0.3], [1.508, 0.063, 0.094, 0.5], [1.462, 0.070, 0.117, 0.8], [1.42, 0.074, 0.140, 1.0], [1.37, 0.080, 0.166, 1.0], [1.31, 0.083, 0.191, 1.0], [1.245, 0.082, 0.204, 1.0], [1.18, 0.078, 0.184, 0.7],
			[1.09, 0.073, 0.168, 0.5], [1.0, 0.070, 0.162, 0.55], lap[0] + [0.9], lap[1] + [1.0]]
		var fine := 3 if hi else 1
		for j in way.size():
			for e in (fine if j < way.size() - 1 else 1):
				var w := float(e) / fine
				var a: Array = way[j]
				var b: Array = way[mini(j + 1, way.size() - 1)]
				var a0: Array = way[maxi(j - 1, 0)]
				var b1: Array = way[mini(j + 2, way.size() - 1)]
				var q := Vector3(a[1], a[0], a[2]).cubic_interpolate(Vector3(b[1], b[0], b[2]), Vector3(a0[1], a0[0], a0[2]), Vector3(b1[1], b1[0], b1[2]), w)
				pts.append(PackedVector3Array([Vector3(s * (q.x + 0.038), q.y, q.z - 0.012), Vector3(s * q.x, q.y, q.z), Vector3(s * (q.x - 0.038), q.y, q.z + 0.004)]))
				for i in 3:
					lit.append(lerpf(a[3], b[3], w))
		_sheet(f[1], pts, lit, false, s)
		if trim != "" and hi:
			var ly := float(lap[1][0])
			var lz := float(lap[1][2])
			k.bx(trim, minf(s * 0.044, s * 0.124), ly - 0.020, lz - 0.010, maxf(s * 0.044, s * 0.124), ly + 0.004, lz + 0.016, 0.0)


func _mantle(f: Array, trim: String, hi: bool, p1: float, p2: float) -> void:
	var n := 60 if hi else 14
	var fall := func(a: float) -> float: return _fold(a + 0.4, 6.0 if hi else 3.0, p2, p1)
	var ring := func(r: Array, grow: float, dy: float) -> PackedVector3Array:
		var row := PackedVector3Array()
		for i in n + 1:
			var a := TAU * (i % n) / n
			var fr := pow(maxf(0.0, sin(a)), 1.4)
			var bk := pow(maxf(0.0, -sin(a)), 1.4)
			var y := lerpf(lerpf(float(r[0]), float(r[1]), fr), float(r[2]), bk)
			var low := smoothstep(1.40, 1.20, y)
			var s := (float(fall.call(a)) - 0.5) * 0.026 * low * (0.55 + 0.45 * bk) + grow
			var d := lerpf(float(r[4]), float(r[5]), smoothstep(0.35, -0.35, sin(a)))
			row.append(Vector3(cos(a) * (float(r[3]) + s), y + dy, sin(a) * (d + s) - 0.004))
		return row
	var rows: Array = []
	var lit := PackedFloat32Array()
	for j in MANTLE.size():
		rows.append(ring.call(MANTLE[j], 0.0, 0.0))
		for i in n + 1:
			var a := TAU * (i % n) / n
			lit.append(float([0.25, 0.7, 0.95, 1.0, 1.0, 1.0, 0.90, 0.68, 0.45][j]) * (1.0 - 0.42 * (1.0 - float(fall.call(a))) * float([0.0, 0.9, 1.0, 1.0, 0.55, 0.15, 0.0, 0.0, 0.0][j])))
	_sheet(f[0], rows, lit, true, -1.0)
	if trim != "" and hi:
		k.sheet(trim, [ring.call(MANTLE[2], 0.0025, -0.006), ring.call(MANTLE[2], 0.0028, 0.010)], true, -1.0)


## what tells one office from another at ten metres
func _worn(f: Array, trim: String, hi: bool) -> void:
	for w: String in f[4]:
		match w:
			"tablet":        # the number of the one a proxy speaks for, in porcelain on the breast
				k.push(Transform3D(Basis(Vector3.RIGHT, -0.10), Vector3(0, 1.205, 0.212)))
				k.bx(trim, -0.062, -0.082, -0.008, 0.062, 0.082, 0.006, 0.004 if hi else 0.0)
				k.bx("robe.mask", -0.052, -0.072, 0.0, 0.052, 0.072, 0.012, 0.003 if hi else 0.0, "n")
				if hi:
					for j in 5:
						k.bx("robe.k", -0.034, 0.044 - 0.024 * j, 0.011, [0.030, 0.034, 0.012, 0.034, 0.022][j], 0.052 - 0.024 * j, 0.0135, 0.0, "n")
				k.pop()
			"satchel":       # a flat case at the hip, its strap over the other shoulder
				k.push(Transform3D(Basis(Vector3.UP, -1.15), Vector3(-0.232, 0.93, 0.075)))
				k.bx("robe.k", -0.13, -0.10, -0.022, 0.13, 0.08, 0.030, 0.008 if hi else 0.0)
				k.bx(trim, -0.018, -0.035, 0.028, 0.018, 0.0, 0.036, 0.0)
				k.pop()
				if hi:
					var a := PackedVector3Array()
					var b := PackedVector3Array()
					for q: Array in [[-0.200, 1.00, 0.030], [-0.165, 1.075, 0.092], [-0.112, 1.145, 0.158], [-0.045, 1.215, 0.214], [0.030, 1.29, 0.216], [0.085, 1.352, 0.190], [0.122, 1.400, 0.156], [0.140, 1.452, 0.112], [0.128, 1.500, 0.060]]:
						a.append(Vector3(q[0], float(q[1]) + 0.022, q[2]))
						b.append(Vector3(float(q[0]) + 0.012, float(q[1]) - 0.018, float(q[2]) + 0.004))
					k.sheet("robe.k", [a, b], false, -1.0)


## the cloth that hangs from the crown to the shoulder blades: a hood alone is a helmet from behind, and most of a crowd is seen from
## behind. It is held by the band where one is worn, and lies on the mantle
func _fall(f: Array, trim: String, hi: bool, head: Transform3D, p2: float) -> void:
	var band: bool = "fillet" in f[4] or "crown" in f[4]
	var n := 11 if hi else 4
	var m := 30 if hi else 8
	var rows: Array = []
	var lit := PackedFloat32Array()
	for j in n + 1:
		rows.append(PackedVector3Array())
	var cols: Array = []
	for i in m + 1:
		var u := 2.0 * i / m - 1.0
		var pts: Array = []
		for q: Array in [[0.186 if band else 0.222, 82.0, 0.002], [0.120, 80.0, 0.014], [0.040, 72.0, 0.036]]:      # over the hood
			var y := float(q[0])
			var r := 0
			while r < HOOD.size() - 2 and float((HOOD[r + 1] as Array)[0]) < y:
				r += 1
			var e := inverse_lerp(float((HOOD[r] as Array)[0]), float((HOOD[r + 1] as Array)[0]), y)
			var hw := lerpf((HOOD[r] as Array)[1], (HOOD[r + 1] as Array)[1], e) + float(q[2])
			var hd := lerpf((HOOD[r] as Array)[2], (HOOD[r + 1] as Array)[2], e) + float(q[2])
			var a := PI * 0.5 - u * deg_to_rad(q[1])
			pts.append(head * Vector3(cos(a) * hw, y, -sin(a) * hd))
		for q: Array in [[6, 66.0, 0.040], [5, 63.0, 0.032], [4, 60.0, 0.030], [3, 56.0, 0.032]]:      # over the mantle
			var r: Array = MANTLE[q[0]]
			var a := PI * 0.5 - u * deg_to_rad(q[1])
			var bk := pow(maxf(0.0, sin(a)), 1.4)
			pts.append(Vector3(cos(a) * (float(r[3]) + float(q[2])), lerpf(float(r[0]), float(r[2]), bk) + (0.035 * u * u if int(q[0]) == 3 else 0.0), -sin(a) * (float(r[5]) + float(q[2]))))
		cols.append(pts)
	for j in n + 1:
		var t := float(j) / n * 6.0
		var s := mini(int(t), 5)
		var w := t - s
		var row: PackedVector3Array = rows[j]
		for i in m + 1:
			var c: Array = cols[i]
			var p: Vector3 = (c[s] as Vector3).cubic_interpolate(c[s + 1], c[maxi(s - 1, 0)], c[mini(s + 2, 6)], w)
			var u := 2.0 * i / m - 1.0
			var g := 0.5 + 0.5 * cos(u * 11.0 + 1.1 * sin(u * 4.0 + p2) + p2)
			var amp := (0.022 if hi else 0.012) * smoothstep(0.12, 0.75, float(j) / n) * (1.0 - 0.6 * u * u)
			p += Vector3(p.x, 0.0, p.z).normalized() * (g - 0.42) * amp
			row.append(p)
			lit.append((1.0 - 0.45 * (1.0 - g) * smoothstep(0.15, 0.6, float(j) / n)) * (1.0 - 0.22 * exp(-pow((float(j) / n - 0.42) / 0.12, 2.0))) * (0.75 if absf(u) > 0.97 else 1.0))
		rows[j] = row
	_sheet(f[0], rows, lit, false, 1.0)
	if trim != "" and hi:      # its hem
		var lo: PackedVector3Array = rows[n]
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		for i in m + 1:
			var o := Vector3(lo[i].x, 0.0, lo[i].z).normalized() * 0.003
			a.append(lo[i] + o + Vector3(0, 0.014, 0))
			b.append(lo[i] + o + Vector3(0, -0.002, 0))
		k.sheet(trim, [a, b], false, 1.0)


func _hood(f: Array, trim: String, hi: bool) -> void:
	var hn := HOOD.size()
	var hm := 27 if hi else 10
	var rows: Array = []
	var lit := PackedFloat32Array()
	for j in hn:
		var h: Array = HOOD[j]
		var y := float(h[0])
		var t := float(j) / (hn - 1)
		var gap := (6.0 + 33.0 * pow(clampf((y + 0.030) / 0.100, 0.0, 1.0), 0.6)) * sqrt(maxf(0.0, 1.0 - pow(clampf((y - 0.130) / 0.104, 0.0, 1.0), 2.2)))
		var row := PackedVector3Array()
		for i in hm:          # from one cheek round the back to the other
			var e := float(i) / (hm - 1)
			var a := deg_to_rad(-90.0 + gap + (360.0 - 2.0 * gap) * e)
			var sa := sin(a)          # (behind: +1)
			var edge := smoothstep(0.14, 0.0, minf(e, 1.0 - e))
			var back := maxf(0.0, sa)
			var fold := (0.0060 * sin(e * 27.0) * (1.0 - t) + 0.0045 * sin(e * 61.0) * back) * (smoothstep(0.0, 0.08, minf(e, 1.0 - e)) if hi else 0.0)      # (none at the two edges: over the brow they are one)
			var nape := 0.020 * exp(-pow((y - 0.012) / 0.026, 2.0)) * smoothstep(0.35, 0.95, back)      # it lies in a fold there
			var d := float(h[2]) if sa > 0.0 else float(h[3])
			row.append(Vector3(cos(a) * (float(h[1]) + fold), y + 0.010 * edge * t * (1.0 - smoothstep(0.75, 0.96, t)) - 0.016 * nape / 0.020, -sa * (d + fold + nape) + 0.012 * edge * (1.0 - 0.5 * t)))
			lit.append((0.50 + 0.50 * smoothstep(-0.05, 0.05, y)) * (1.0 - 0.25 * edge) * (1.0 - 0.45 * exp(-pow((y - 0.050) / 0.018, 2.0)) * back))
		rows.append(row)
	var b0: int = k.buf(f[0]).v.size()
	_sheet(f[0], rows, lit, false, 1.0)
	var bf: Variant = k.buf(f[0])
	for j in range(8, hn):       # (over the brow the two edges are one: one normal for both, or there is a seam; and the last row is a line, which has none of its own)
		var i0 := b0 + j * hm
		var nn: Vector3 = (bf.n[i0] + bf.n[i0 + hm - 1]).normalized()
		bf.n[i0] = nn
		bf.n[i0 + hm - 1] = nn
	for i in hm:
		bf.n[b0 + (hn - 1) * hm + i] = (k.xf.basis * ((rows[hn - 1] as PackedVector3Array)[i] - Vector3(0, 0.22, -0.02))).normalized()
	if hi:
		var rim := PackedVector3Array()
		var top := 8          # (the row at which the two edges meet, over the brow)
		for j in range(1, top):
			rim.append((rows[j] as PackedVector3Array)[0])
		rim.append(((rows[top - 1] as PackedVector3Array)[0] + (rows[top - 1] as PackedVector3Array)[hm - 1]) * 0.5 + Vector3(0, 0.006, 0.002))
		for j in range(1, top):
			rim.append((rows[top - j] as PackedVector3Array)[hm - 1])
		rim.append((rows[1] as PackedVector3Array)[0])
		k.tube(f[0], Kit.bend(rim, 0.012, 2), 0.0085, 6)
		_lit(f[0], 0.9)
	for w: String in f[4]:
		if w == "fillet" or w == "crown":
			for q: Array in ([[0.186, 0.012]] if w == "fillet" else [[0.172, 0.016], [0.206, 0.010]]):
				var o: Array = []
				for dy: float in [0.0, q[1]]:
					var row := PackedVector3Array()
					for i in (28 if hi else 10) + 1:
						var a := TAU * i / (28.0 if hi else 10.0)
						row.append(Vector3(cos(a) * 0.1165, float(q[0]) + dy, -sin(a) * (0.1575 if sin(a) > 0.0 else 0.1215)))
					o.append(row)
				k.sheet(trim, o, true, 1.0)
			if w == "crown":      # three steps at the brow
				for q: Array in [[0.036, 0.168, 0.226], [0.024, 0.226, 0.250], [0.012, 0.250, 0.272]]:
					k.bx(trim, -float(q[0]), q[1], 0.114, q[0], q[2], 0.127, 0.002 if hi else 0.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.122, 0.030)))
	if f[3] == "mask":
		var hw := 0.078
		Parts.face(k, "robe.mask", hw, 0.070, 18 if hi else 5, 26 if hi else 7)
		_lit("robe.mask", 1.0)
		if hi:                    # the eyes, shut, and the line of the mouth
			for s: float in [-1.0, 1.0]:
				_line(hw, func(t: float) -> Vector2: return Vector2(s * lerpf(0.14, 0.62, t), Parts.Face.lash(lerpf(0.14, 0.62, t))), 0.028)
				_line(hw, func(t: float) -> Vector2: return Vector2(s * lerpf(0.10, 0.70, t), Parts.Face.brow(lerpf(0.10, 0.70, t)) + 0.012), 0.018)
			_line(hw, func(t: float) -> Vector2: return Vector2(lerpf(-0.27, 0.27, t), Parts.Face.lip(absf(lerpf(-0.27, 0.27, t)))), 0.016)
	else:                         # a cloth over it, to the breast: there is somebody there
		var hw := 0.080
		var veil: Array = []
		var vl := PackedFloat32Array()
		var ny := 15 if hi else 5
		var nx := 12 if hi else 5
		for j in ny + 1:
			var y := lerpf(-2.55, 1.10, float(j) / ny)
			var row := PackedVector3Array()
			for i in nx + 1:
				var x := lerpf(-1.0, 1.0, float(i) / nx)
				var fz := maxf(Parts.face_z(x * 0.80, maxf(y, -0.95)), 0.0)
				# from the brow it lies on the face as far as the tip of the nose; from there it hangs, over the hood's edge and down to the breast
				var hang := smoothstep(-0.10, -0.85, y)
				var fall := maxf(0.0, -0.10 - y) * hw
				var wave := sin(x * 6.1 + 0.7) * smoothstep(-0.5, -2.0, y)
				var z := lerpf(0.010 + 0.052 * fz + 0.020 * (1.0 - x * x), 0.093 - 0.020 * x * x + 0.006 * wave, hang) + tan(tilt) * fall * 0.80
				row.append(Vector3(x * hw * (1.0 + 0.10 * hang), (y - 0.16 * hang * (1.0 - x * x)) * hw, z + 0.034 * smoothstep(-1.5, -2.5, y)))
				vl.append((0.80 + 0.20 * smoothstep(0.0, 0.5, fz)) * (1.0 - 0.30 * smoothstep(-0.5, -1.4, y) * maxf(0.0, -wave)))
			veil.append(row)
		_sheet(f[1], veil, vl, false, 1.0)
	k.pop()


## a dark line drawn on the mask, along fn(0..1) in the face's own units
func _line(hw: float, fn: Callable, w: float) -> void:
	var a := PackedVector3Array()
	var b := PackedVector3Array()
	for i in 8:
		var t := i / 7.0
		var q: Vector2 = fn.call(t)
		var h := w * sin(clampf(t, 0.06, 0.94) * PI) * 0.5
		a.append(Vector3(q.x * hw, (q.y - h) * hw, Parts.face_z(q.x, q.y - h) * 0.070 + 0.0018))
		b.append(Vector3(q.x * hw, (q.y + h) * hw, Parts.face_z(q.x, q.y + h) * 0.070 + 0.0018))
	k.sheet("robe.k", [a, b], false, 1.0)
