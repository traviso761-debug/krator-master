extends RefCounted
## THE THEATRE (2026-12-24): *In a vision once I saw.* The stage is one eye, its curtain the lid of it, and it is never quite shut. Whoever turns the crank wakes it:
## five spiral shafts turn and are the sea, a moon comes up behind the hill, and on a cloud with four ropes the Damsel is let down, and plays. She is of painted wood.
## One watches from boats, a boat to each of the four families that descend from him who saw her. Each has put up for a sail the eye he saw her with. The fourth's is shut:
## it was a vision, they say; that is the whole point *(p)*.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const NIGHT := "ta.#161a3e"
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(0.90, 0.955, 1.0)
const MID := -16.7                 # the middle of the room, and of the eye
const FRONT := 23.6                # the wall the eye is in: its two faces
const BACK := 24.0
const HALF := 3.8                  # half an eye
const DECK := 0.9                  # the stage


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the lids: the height of the upper and of the lower one, t from -1 (its western corner) to 1
static func upper(t: float) -> float:
	return 3.55 + 2.70 * pow(maxf(0.0, cos(PI * 0.5 * t)), 0.86)


static func lower(t: float) -> float:
	return 3.55 - 2.20 * cos(PI * 0.5 * t)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var ends := {"head": "persian", "orders": [[0.10, -0.05, "gilt"], [0.07, 0.0, "lq.#8c1c2e"]], "rev": NIGHT}
	var r := Rooms.dress(z, "harem.vision", {
		"floor": {"key": "pt.#123058"},
		"bands": [[0.0, 0.40, "cu.bk"], [0.40, 0.45, "gilt", 0.02], [0.45, 99.0, NIGHT]],
		"door": {"h": ends}, "ceil": {"k": "flat", "key": "nstar"}},
		{"win": {0: [{"x": 0.0, "y": 6.3, "w": 1.5, "h": 1.5, "head": "circle", "orders": [[0.13, -0.05, "gilt"], [0.05, 0.0, "lq.#8c1c2e"]], "rev": "gilt", "deep": 0.6, "open": true, "sill": "", "lamp": [DAY, 1.1, 12.0, 0.6]}]}})
	k.sol_floor(r["poly"], 0.0)
	_sea_floor(k)
	var play := _stage(z, k)
	_boats(z, k)
	_crank(z, k, play)
	z.probe(Vector3(MID, 3.4, 18.6), Vector3(8.9, 7.4, 10.2), {"interior": true, "box": true, "off": Vector3(0, -1.2, 0.6)})
	z.probe(Vector3(MID, 4.6, 27.5), Vector3(8.9, 8.2, 7.2), {"interior": true, "box": true, "off": Vector3(0, -0.6, -1.6)})
	z.area(Vector3(MID, 9.4, 18.4), Vector3.DOWN, 6.4, 7.0, Color(0.52, 0.60, 1.0), 0.085, 12.0, {"gi": 1.2, "fog": 0.3})


# ------------------------------------------------------------------ the sea, as far as the boats
static func _sea_floor(k: Cd) -> void:
	var hue := ["pt.#173f72", "pt.#1f5594", "pt.#123058", "pt.#2a68ab", "pt.#1a4880"]
	var crest := func(i: int, x: float) -> float:
		return 13.62 + 0.80 * i + 0.24 * absf(sin(PI * (x + 21.0) / 1.42 + i * PI * 0.5 + 0.35 * sin(i * 2.1)))
	var n := 62
	for i in range(0, 13):
		for j in n:
			var x0 := lerpf(-20.98, -12.42, float(j) / n)
			var x1 := lerpf(-20.98, -12.42, float(j + 1) / n)
			var a0: float = 13.62 if i == 0 else crest.call(i, x0)
			var a1: float = 13.62 if i == 0 else crest.call(i, x1)
			var b0: float = minf(FRONT - 0.02, float(crest.call(i + 1, x0)))
			var b1: float = minf(FRONT - 0.02, float(crest.call(i + 1, x1)))
			if a0 > FRONT - 0.03 or a1 > FRONT - 0.03:
				continue
			for q: Array in [[0.0, 0.045, "pt.#dfe9f2"], [0.045, 0.10, "pt.#6f9fce"], [0.10, 9.0, hue[i % 5]]]:
				var c0 := minf(b0, a0 + float(q[0]))
				var c1 := minf(b1, a1 + float(q[0]))
				var d0 := minf(b0, a0 + float(q[1]))
				var d1 := minf(b1, a1 + float(q[1]))
				if d0 - c0 < 1e-3 and d1 - c1 < 1e-3:
					continue
				k.quad(q[2], Vector3(x0, 0.005, d0), Vector3(x1, 0.005, d1), Vector3(x1, 0.005, c1), Vector3(x0, 0.005, c0), Vector3.UP)


# ------------------------------------------------------------------ the eye
static func _stage(z: Node3D, k: Cd) -> Dictionary:
	# the wall, in its own frame: x from east to west, the eye's middle at 4.3
	var eye := PackedVector2Array()
	for i in 41:
		var t := -1.0 + i / 20.0
		eye.append(v2(4.3 + HALF * t, upper(t)))
	for i in range(39, 0, -1):
		var t := -1.0 + i / 20.0
		eye.append(v2(4.3 + HALF * t, lower(t)))
	var door := {"s": 0.92, "w": 0.90, "h": 2.10, "head": "flat", "orders": [[0.06, -0.02, "gilt"]], "rev": NIGHT, "deep": 0.40}
	var fr := Cd.wall_frame(v2(-21.0, FRONT), v2(-12.4, FRONT), v2(MID, 18.0), 0.0)
	k.push(fr)
	k.skin(NIGHT, 0.0, 8.6, 0.0, 10.0, [eye, Cd.hole(door)])
	k.bx("cu.bk", 1.46, 0.0, 0.0, 8.6, 0.40, 0.012, 0.0, "n")
	k.bx("gilt", 1.46, 0.40, 0.0, 8.6, 0.45, 0.022, 0.0, "n")
	k.opening(door)
	k.rule("lq.#8c1c2e", Cd.up3(eye, 0.0), Cd.up3(eye, -0.40), 1.0, true)
	k.mould("gilt", eye, Cd.prof_flat(0.0, 0.15, 0.07, 0.02), true)
	k.mould("lq.#8c1c2e", Cd.grow(eye, 0.15, true), Cd.prof_flat(0.0, 0.09, 0.03, 0.008), true)
	# the brow
	var brow := PackedVector2Array()
	for i in 33:
		var t := -1.0 + i / 16.0
		brow.append(v2(4.3 + 3.75 * t, 7.55 + 1.30 * cos(PI * 0.5 * t * 0.94)))
	for i in range(31, 0, -1):
		var t := -1.0 + i / 16.0
		brow.append(v2(4.3 + 3.75 * t, 7.55 + 1.30 * cos(PI * 0.5 * t * 0.94) - 0.46 * pow(1.0 - t * t, 0.7)))
	k.plate("lq.bk", brow, 0.030)
	k.mould("gilt", brow, Cd.prof_flat(0.0, 0.028, 0.045, 0.006), true)
	for i in 15:      # the lashes of the lower lid
		var t := lerpf(-0.80, 0.80, i / 14.0)
		var p := v2(4.3 + HALF * t, lower(t))
		var n := v2(sin(t * 1.0), -cos(t * 1.0))
		var l := 0.62 - 0.22 * absf(t)
		if p.x < 1.55:
			continue
		k.tube("gilt", PackedVector3Array([Vector3(p.x + n.x * 0.20, p.y + n.y * 0.20, 0.03), Vector3(p.x + n.x * (0.20 + l * 0.45), p.y + n.y * (0.20 + l * 0.45), 0.14), Vector3(p.x + n.x * (0.20 + l) + 0.10 * t, p.y + n.y * (0.20 + l) + 0.07, 0.17)]), [0.026, 0.016, 0.003], 7)
	# and in its corner a tear, which is a lamp
	k.push(Transform3D(Basis.IDENTITY, Vector3(4.3 - HALF - 0.02, 3.42, 0.14)))
	k.lathe("ln.ic", PackedVector2Array([v2(0.0, -0.62), v2(0.09, -0.59), v2(0.150, -0.50), v2(0.155, -0.41), v2(0.10, -0.24), v2(0.035, -0.09), v2(0.012, 0.0)]), 20)
	k.ball("gilt", Vector3(0, 0.01, 0), 0.028, 10)
	k.pop()
	k.pop()
	z.omni(Vector3(-12.9, 2.95, 23.2), Color(0.72, 0.86, 1.0), 0.55, 5.0, {"role": "eve", "by": 0.25, "gi": 1.0, "fog": 0.3})
	k.push(fr * Transform3D(Basis(Vector3.UP, PI), Vector3(8.6, 0.0, -0.40)))      # from behind it is laths and canvas
	var rev := PackedVector2Array()
	for q in eye:
		rev.append(v2(8.6 - q.x, q.y))
	var hole := Cd.moved(Cd.rect2(-0.45, 0.0, 0.45, 2.10), v2(8.6 - 0.92, 0.0))
	k.skin("bu.#b8a88a", 0.0, 8.6, 0.0, 10.0, [rev, hole])
	for x: float in [0.06, 2.0, 4.3, 6.6, 8.54]:
		k.bx("wood", x - 0.05, 6.45 if absf(x - 4.3) < 3.0 else 0.0, 0.0, x + 0.05, 10.0, 0.06, 0.006, "n")
	for y: float in [6.6, 8.4]:
		k.bx("wood", 0.0, y, 0.0, 8.6, y + 0.10, 0.045, 0.006, "n")
	k.pop()
	k.sol_box(-12.92, 0.0, FRONT, -12.4, 3.0, BACK)
	k.sol_box(-21.0, 0.0, FRONT, -13.77, 3.0, BACK)
	k.sol_box(-13.77, 2.10, FRONT, -12.92, 3.0, BACK)
	# the deck, with a way up at the side
	for q: Array in [[-21.0, BACK, -13.75, 31.0], [-13.75, 25.6, -12.4, 31.0]]:
		k.flat("plank", Cd.rect2(q[0], q[1], q[2], q[3]), DECK, true)
		k.sol_box(q[0], 0.0, q[1], q[2], DECK, q[3])
	k.quad("plank", Vector3(-13.75, 0.0, BACK), Vector3(-13.75, 0.0, 25.6), Vector3(-13.75, DECK, 25.6), Vector3(-13.75, DECK, BACK), Vector3.RIGHT)
	Sets.flight(z, Vector3(-13.08, DECK, 25.6), v2(0, -1), 1.32, DECK, 1.45, {"key": "plank", "nose": "wood"})
	# what is painted at the back
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(MID, 1.15, 30.62)))
	k.plate("pi.scene", Cd.rect2(-3.3, 0.0, 3.3, 5.5), 0.0, {"pic": true})
	k.bx("wood", -3.36, 5.48, -0.03, 3.36, 5.56, 0.03, 0.01)
	k.pop()
	for x: float in [-19.6, MID, -13.8]:
		k.tube("rope", PackedVector3Array([Vector3(x, 6.7, 30.62), Vector3(x, 9.3, 30.62)]), 0.010, 5)
	# caverns to the left and the right of it, three deep; on the right one can walk through them
	for j in 3:
		var zz: float = [25.95, 27.63, 29.45][j]
		var inn: float = [3.18, 3.02, 2.88][j]
		var key: String = ["pt.#11163a", "pt.#1b2450", "pt.#2a3672"][j]
		var pale: String = ["pt.#4a5fa8", "pt.#6278ba", "pt.#8296cc"][j]
		for s: float in [-1.0, 1.0]:
			var edge := PackedVector2Array()
			for i in 34:
				var y := DECK + 6.6 * i / 33.0
				edge.append(v2(inn + 0.20 * sin(y * 1.9 + j * 2.0 + s) + 0.10 * sin(y * 5.3 + j) - 0.55 * smoothstep(4.6, 7.4, y), y))
			var poly := edge.duplicate()
			if s > 0.0:
				poly.append_array(PackedVector2Array([v2(4.28, 7.5), v2(4.28, DECK + 2.25), v2(3.44, DECK + 2.25), v2(3.44, DECK)]))
			else:
				poly.append_array(PackedVector2Array([v2(4.28, 7.5), v2(4.28, DECK)]))
			k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(MID, 0.0, zz)))      # (its face to the house; x runs to the west)
			var out := PackedVector2Array()
			for q in poly:
				out.append(v2(-s * q.x, q.y))
			k.plate(key, out, 0.015)
			k.plate("bu.#b8a88a", out, -0.015, {"back": true})
			for u in 3:      # the bedding of the rock
				var l := PackedVector3Array()
				for q in edge:
					l.append(Vector3(-s * (q.x + 0.05 + 0.16 * u * (1.0 + 0.4 * sin(q.y * 2.3 + u))), q.y, 0.017))
				k.tube(pale, l, 0.012 - 0.003 * u, 4)
			k.pop()
	# clouds, hung from the grid
	for q: Array in [[25.05, 6.02, 3.4, -2.2, 0], [25.12, 6.20, 3.0, 0.4, 1], [25.05, 6.00, 3.4, 2.5, 2], [26.72, 5.62, 3.2, -1.5, 1], [26.78, 5.50, 3.6, 1.6, 0], [29.62, 5.62, 3.0, -1.9, 2], [29.68, 5.72, 3.2, 1.0, 0], [28.55, 5.95, 2.6, -0.3, 1]]:
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(MID - float(q[3]), q[1], q[0])))
		k.put(_cloud(k, float(q[2]), int(q[4]), "pt.#e9eef6" if float(q[0]) < 26.0 else "pt.#a9b9dc", "pt.#1d2650"), Transform3D.IDENTITY)
		for s: float in [-0.25, 0.25]:
			k.tube("rope", PackedVector3Array([Vector3(s * float(q[2]), 0.2, -0.01), Vector3(s * float(q[2]), 9.3 - float(q[1]), -0.01)]), 0.007, 4)
		k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(MID, DECK, 24.55)))      # the wave in front, which stands still
	var ground := PackedVector2Array([v2(-3.9, 0.0)])
	for i in 79:
		var x := -3.9 + 7.8 * i / 78.0
		ground.append(v2(x, 0.46 + 0.17 * absf(sin(x * 2.1)) + 0.05 * sin(x * 0.7)))
	ground.append(v2(3.9, 0.0))
	k.plate("pt.#173f72", ground, 0.02)
	k.plate("bu.#b8a88a", ground, -0.01, {"back": true})
	var foam := PackedVector3Array()
	for i in range(1, 80):
		foam.append(Vector3(ground[i].x, ground[i].y - 0.012, 0.024))
	k.tube("pt.#f0f4f8", foam, 0.017, 5)
	k.pop()
	# the grid overhead, its drums, and what weighs as much as a cloud
	for x: float in [-20.2, -18.0, -15.6, -13.2]:
		k.bx("wood", x - 0.06, 9.30, BACK, x + 0.06, 9.48, 31.0, 0.01)
	for zz: float in [24.8, 26.4, 28.0, 29.6]:
		k.bx("wood", -21.0, 9.12, zz - 0.05, -12.4, 9.30, zz + 0.05, 0.01)
	for q: Array in [[-19.3, 27.65], [-14.2, 27.65], [MID, 29.9]]:
		k.push(Transform3D(Basis(Vector3.BACK, PI * 0.5), Vector3(q[0], 9.62, q[1])))
		k.lathe("plank", PackedVector2Array([v2(0.0, -0.42), v2(0.30, -0.42), v2(0.30, -0.36), v2(0.17, -0.34), v2(0.17, 0.34), v2(0.30, 0.36), v2(0.30, 0.42), v2(0.0, 0.42)]), 20)
		for i in 9:
			k.lathe("rope", PackedVector2Array([v2(0.17, -0.30 + 0.05 * i), v2(0.195, -0.28 + 0.05 * i), v2(0.17, -0.26 + 0.05 * i)]), 16)
		k.pop()
	for i in 7:
		var y := 2.1 + 0.85 * fposmod(i * 0.618, 1.0) + DECK
		var zz := 25.2 + 0.72 * i
		k.tube("rope", PackedVector3Array([Vector3(-20.72, 9.3, zz), Vector3(-20.72, y, zz)]), 0.009, 5)
		k.lathe_at("bu.#8a744e", v2(-20.72, zz), PackedVector2Array([v2(0.0, y - 0.52), v2(0.10, y - 0.50), v2(0.135, y - 0.38), v2(0.12, y - 0.14), v2(0.045, y - 0.03), v2(0.05, y + 0.03), v2(0.0, y + 0.04)]), 12)
	k.put(Parts.cushion(k, "le.cr", 0.40, 0.40, 0.10, "brass"), Transform3D(Basis.IDENTITY, Vector3(-12.95, DECK + 0.42, 30.25)))      # whoever has to know when
	k.lathe_at("maho", v2(-12.95, 30.25), PackedVector2Array([v2(0.20, DECK), v2(0.18, DECK + 0.04), v2(0.05, DECK + 0.10), v2(0.05, DECK + 0.34), v2(0.20, DECK + 0.42), v2(0.0, DECK + 0.42)]), 16)
	# its lamps: shells along the foot, a blue one from above, one on her
	for i in 9:
		var x := MID - 3.0 + 0.75 * i
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(x, DECK, 24.34)))
		k.lathe("brass", PackedVector2Array([v2(0.05, 0.0), v2(0.05, 0.02), v2(0.015, 0.03), v2(0.015, 0.12)]), 10)
		k.lathe("brass", PackedVector2Array([v2(0.0, 0.10), v2(0.07, 0.13), v2(0.14, 0.21), v2(0.16, 0.30)]), 18, 0.0, PI)
		k.ball("g.amber", Vector3(0, 0.19, -0.02), 0.035, 10)
		k.pop()
	z.area(Vector3(MID, 1.30, 24.42), Vector3(0, 0.30, 1.0), 6.0, 0.25, Color(1.0, 0.80, 0.55), 2.2, 8.0, {"gi": 1.0, "fog": 0.5})
	z.area(Vector3(MID, 8.9, 27.4), Vector3(0, -1.0, 0.12), 6.0, 4.4, Color(0.42, 0.56, 1.0), 0.42, 10.0, {"gi": 1.0, "fog": 0.4})
	z.area(Vector3(MID, 1.20, 29.75), Vector3(0, 0.72, 1.0), 6.0, 0.30, Color(0.62, 0.74, 1.0), 2.0, 7.0, {"gi": 0.8, "fog": 0.2})
	z.spot(Vector3(MID, 5.9, 24.35), Vector3(MID, 4.15, 27.6), Color(1.0, 0.90, 0.74), 9.0, 7.0, 26.0, {"shadow": true, "gi": 0.6, "fog": 1.2})
	return _machine(z, k)


## a cloud on a board, as they are painted here: whorls on a long thin tail. Its foot at y 0, facing +z
static func _cloud(k: Cd, w: float, j: int, body: String, line: String) -> String:
	var nm := ("cloud_%d_%d_%s" % [roundi(w * 100.0), j, body]).replace("#", "")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var poly := PackedVector2Array()
	for i in 33:
		var t := -1.0 + i / 16.0
		poly.append(v2(t * w * 0.5, 0.055 * w * (1.0 - t * t)))
	for i in range(31, 0, -1):
		var t := -1.0 + i / 16.0
		poly.append(v2(t * w * 0.5, -0.030 * w * (1.0 - t * t)))
	var ball: Array = []
	var n := 5 + j
	for i in n:
		var t := (i + 0.5) / n * 2.0 - 1.0
		var r := w * (0.050 + 0.052 * cos(t * 1.35) + 0.010 * sin(i * 2.7 + j * 1.3))
		ball.append([v2(t * w * 0.27, r * 0.75), r])
	for i in n - 2:
		var t := (i + 0.5) / (n - 2) * 2.0 - 1.0
		var r := w * (0.052 + 0.030 * cos(t * 1.35) + 0.008 * sin(i * 3.1 + j))
		ball.append([v2(t * w * 0.17, w * 0.115 + r * 0.5 + w * 0.015 * cos(t * 2.0)), r])
	for q: Array in ball:
		var best := poly
		for u: PackedVector2Array in Geometry2D.merge_polygons(poly, Cd.moved(Cd.ring(26, q[1]), q[0])):
			if not Geometry2D.is_polygon_clockwise(u) and absf(Cd.area2(u)) > absf(Cd.area2(best)):
				best = u
			elif absf(Cd.area2(u)) > absf(Cd.area2(best)):
				best = u
		poly = best
	Parts.raised(p, body, poly, -0.02, 0.0, line)
	p.plate("bu.#b8a88a", poly, -0.02, {"back": true})
	p.mould(line, poly, Cd.prof_flat(-0.030, 0.030, 0.006, 0.001), true)
	for i in ball.size():
		var q: Array = ball[i]
		var c: Vector2 = q[0]
		var r: float = q[1]
		var l := PackedVector3Array()
		var s := -1.0 if i % 2 else 1.0
		for u in 34:
			var a := u / 33.0 * TAU * 1.65
			var rr := r * (0.86 - 0.74 * u / 33.0)
			l.append(Vector3(c.x + cos(a * s + 2.2) * rr, c.y + sin(a * s + 2.2) * rr, 0.004 + 0.0004 * i))
		p.tube(line, l, 0.0048 * w, 4)
	return nm


## a hull along z, its bow at +z, the water-line at y 0: half as long as L, half as wide as B, H high amidships
static func hull(k: Cd, out: String, inn: String, rim: String, L: float, B: float, H: float, spring := 0.4) -> void:
	var beam := func(t: float) -> float: return B * pow(maxf(0.0, 1.0 - pow(absf(t), 2.4)), 0.7)
	var sheer := func(t: float) -> float: return H * (1.0 + spring * t * t)
	for side in 2:
		var rows: Array = []
		for i in 29:
			var t := -1.0 + 2.0 * i / 28.0
			var row := PackedVector3Array()
			for j in 13:
				var a := PI * j / 12.0
				var keel := 0.02 + H * 0.45 * pow(absf(t), 3.0)
				row.append(Vector3(cos(a) * (float(beam.call(t)) - 0.02 * side), lerpf(sheer.call(t), keel + 0.02 * side, pow(sin(a), 0.6)), t * L))
			rows.append(row)
		k.sheet(out if side == 0 else inn, rows, false, -1.0 if side == 0 else 1.0)
	for s: float in [-1.0, 1.0]:
		var l := PackedVector3Array()
		for i in 29:
			var t := -1.0 + 2.0 * i / 28.0
			l.append(Vector3(s * (float(beam.call(t)) - 0.008), sheer.call(t), t * L))
		k.tube(rim, l, 0.026, 8, true)


# ------------------------------------------------------------------ the four families
const FAMILY := [["lq.#8c1c2e", "vt.#b3202c", "#b3202c"], ["lq.#1f6a5c", "vt.#1f7a68", "#1f8a72"], ["lq.#b87a1e", "vt.#d9a13a", "#d9a13a"], ["lq.#5a3a86", "vt.#6d48a0", "#7a52b8"]]


## the eye he saw her with, on a flat sail 1.7 wide and 1.35 high, its foot at y 0; the same from both sides. The fourth is shut
static func _sail(k: Cd, j: int) -> String:
	var nm := "eye_sail_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var hue: String = FAMILY[j][2]
	for s: float in [1.0, -1.0]:
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0, 0.042 * s)))      # (one before the mast and one behind)
		p.plate("mu.wh", Cd.rect2(-0.85, 0.0, 0.85, 1.35), 0.0)
		for q: Array in [[0.0, 0.10], [1.25, 1.35]]:
			p.plate("pt." + hue, Cd.rect2(-0.85, q[0], 0.85, q[1]), 0.002)
		var almond := PackedVector2Array()
		for i in 25:
			var t := -1.0 + i / 12.0
			almond.append(v2(0.68 * t, 0.66 + 0.40 * cos(PI * 0.5 * t)))
		for i in range(23, 0, -1):
			var t := -1.0 + i / 12.0
			almond.append(v2(0.68 * t, 0.66 - 0.30 * cos(PI * 0.5 * t)))
		if j < 3:
			p.plate("pt.#f6f0e2", almond, 0.003)
			for q: Array in [[0.275, "pt." + hue], [0.225, ["pt.#5a1018", "pt.#0f3f38", "pt.#7a4a10"][j]], [0.205, ["pt.#e0634a", "pt.#6fd0b0", "pt.#f4d07a"][j]], [0.13, "pt.bk"]]:
				p.plate(q[1], Cd.moved(Cd.ring(36, float(q[0])), v2(0.0, 0.70)), 0.004 + 0.002 * (0.28 - float(q[0])) / 0.03)
			for i in 20:
				var a := TAU * i / 20.0
				p.tube("pt." + hue, PackedVector3Array([Vector3(cos(a) * 0.14, 0.70 + sin(a) * 0.14, 0.0155), Vector3(cos(a) * 0.20, 0.70 + sin(a) * 0.20, 0.0155)]), 0.005, 4)
			p.plate("pt.wh", Cd.moved(Cd.ring(16, 0.040), v2(-0.055, 0.775)), 0.018)
			p.mould("pt.bk", almond, Cd.prof_flat(0.0, 0.030, 0.012, 0.002), true)
			for i in 11:
				var t := lerpf(-0.82, 0.82, i / 10.0)
				var c := Vector3(0.68 * t, 0.67 + 0.40 * cos(PI * 0.5 * t), 0.010)
				var n := Vector3(sin(t), cos(t), 0.0)
				p.tube("pt.bk", PackedVector3Array([c, c + n * 0.09 + Vector3(0.02 * t, 0, 0), c + n * 0.16 + Vector3(0.07 * t, 0, 0)]), [0.012, 0.008, 0.002], 5)
		else:      # shut
			var lid := PackedVector3Array()
			for i in 25:
				var t := -1.0 + i / 12.0
				lid.append(Vector3(0.68 * t, 0.74 - 0.24 * cos(PI * 0.5 * t), 0.008))
			p.tube("pt.bk", lid, 0.018, 6, true)
			var upper_ := PackedVector3Array()
			for i in 25:
				var t := -1.0 + i / 12.0
				upper_.append(Vector3(0.62 * t, 0.80 + 0.17 * cos(PI * 0.5 * t), 0.006))
			p.tube("pt." + hue, upper_, 0.010, 5, true)
			for i in 11:
				var t := lerpf(-0.86, 0.86, i / 10.0)
				var c := Vector3(0.68 * t, 0.74 - 0.24 * cos(PI * 0.5 * t), 0.010)
				var n := Vector3(sin(t * 0.8), -cos(t * 0.8), 0.0)
				p.tube("pt.bk", PackedVector3Array([c, c + n * 0.10, c + n * 0.17 + Vector3(0.05 * t, 0.03, 0)]), [0.012, 0.008, 0.002], 5)
		p.pop()
	for y: float in [0.0, 1.35]:
		p.tube("wood", PackedVector3Array([Vector3(-0.95, y, 0.0), Vector3(0.95, y, 0.0)]), 0.022, 8, true)
	return nm


static func _boats(z: Node3D, k: Cd) -> void:
	for j in 4:
		var c := Vector3([-19.25, -14.75, -19.45, -14.55][j], 0.0, [21.15, 21.5, 16.9, 16.9][j])
		var turn: float = [0.17, -0.20, 0.10, -0.10][j]
		var F: Array = FAMILY[j]
		k.push(Transform3D(Basis(Vector3.UP, turn), c))
		k.push(Transform3D(Basis(Vector3.BACK, [0.02, -0.03, 0.015, -0.02][j]), Vector3(0, -0.02, 0)))
		hull(k, F[0], "plank", "gilt", 1.60, 0.68, 0.50, 0.42)
		# a bow that curls over and holds a lamp in the curl
		var bow := PackedVector3Array()
		for i in 25:
			var t := i / 24.0
			var a := lerpf(-0.9, 4.2, t)
			var rr := lerpf(0.52, 0.09, pow(t, 0.8))
			bow.append(Vector3(0, 1.12 + sin(a) * rr, 1.62 + 0.10 - 0.02 - cos(a) * rr * 0.80 + 0.30))
		k.tube("gilt", bow, [0.045, 0.042, 0.040, 0.038, 0.036, 0.034, 0.032, 0.030, 0.029, 0.028, 0.027, 0.026, 0.025, 0.024, 0.023, 0.022, 0.021, 0.020, 0.019, 0.018, 0.017, 0.016, 0.015, 0.014, 0.012], 9, true)
		k.tube("gilt", PackedVector3Array([Vector3(0, 0.46, 1.36), Vector3(0, 0.62, 1.56), bow[0]]), [0.05, 0.048, 0.045], 9)
		k.ball("g.amber", Vector3(0, 1.14, 1.98), 0.062, 14)
		var stern := PackedVector3Array()
		for i in 17:
			var t := i / 16.0
			var a := lerpf(-0.7, 3.4, t)
			var rr := lerpf(0.36, 0.08, t)
			stern.append(Vector3(0, 0.86 + sin(a) * rr, -1.58 + cos(a) * rr * 0.7 - 0.22))
		k.tube("gilt", stern, 0.026, 8, true)
		# two thwarts, padded
		for q: Array in [[-0.62, 0.90], [0.28, 1.04]]:
			k.bx("maho", -float(q[1]) * 0.60, 0.28, float(q[0]) - 0.24, float(q[1]) * 0.60, 0.33, float(q[0]) + 0.24, 0.01)
			k.put(Parts.cushion(k, F[1], float(q[1]) * 1.16, 0.50, 0.17, "gilt"), Transform3D(Basis.IDENTITY, Vector3(0, 0.33, q[0])))
			for s: float in [-1.0, 1.0]:
				k.put(Parts.cushion(k, [["vt.#e6b95a", "vt.#7a1430"], ["vt.#e6d8bb", "vt.#0f3f38"], ["vt.#7a1430", "vt.#f0e6cc"], ["vt.#e6d8bb", "vt.#3a2460"]][j][0 if s < 0.0 else 1], 0.42, 0.38, 0.14, "gilt"), Transform3D(Basis(Vector3.UP, 0.3 * s) * Basis(Vector3.RIGHT, -1.05), Vector3(s * float(q[1]) * 0.30, 0.66, float(q[0]) - 0.27)))
		k.flat("rp.#3a2a4a", Cd.rect2(-0.36, -0.36, 0.36, 0.02), 0.075, true)
		# the mast at the stern, and what it carries
		k.tube("wood", PackedVector3Array([Vector3(0, 0.08, -1.10), Vector3(0, 3.46, -1.10)]), 0.032, 9, true)
		k.ball("gilt", Vector3(0, 3.50, -1.10), 0.055, 12)
		k.put(_sail(k, j), Transform3D(Basis.IDENTITY, Vector3(0, 1.88, -1.10)))
		for s: float in [-1.0, 1.0]:
			k.tube("rope", PackedVector3Array([Vector3(s * 0.94, 3.23, -1.10), Vector3(0, 3.44, -1.10)]), 0.007, 5)
			k.tube("rope", PackedVector3Array([Vector3(s * 0.94, 1.88, -1.10), Vector3(s * 0.40, 0.62, -1.18)]), 0.007, 5)
		k.pop()
		k.sol_box(-0.60, 0.0, -1.35, 0.60, 0.42, 1.35)
		for s: float in [-1.0, 1.0]:      # the foam it lies in
			for i in 5:
				var zz := -1.25 + 0.62 * i
				var x := s * (0.62 + 0.14 * cos(zz * 1.2))
				var l := PackedVector3Array()
				for u in 21:
					var a := u / 20.0 * TAU * 1.3
					var rr := 0.17 * (1.0 - 0.8 * u / 20.0)
					l.append(Vector3(x + s * 0.04 + cos(a) * rr, 0.014, zz + sin(a) * rr * s))
				k.tube("pt.#f0f4f8", l, 0.012, 4)
		k.sb("maho", 0.86 * (1.0 if c.x < MID else -1.0) - 0.20, 0.0, -0.55, 0.86 * (1.0 if c.x < MID else -1.0) + 0.20, 0.20, -0.05, 0.02)
		k.pop()
		var at := Transform3D(Basis(Vector3.UP, turn), c)
		z.omni(at * Vector3(0, 1.22, 1.9), WARM, 0.75, 4.6, {"shadow": j < 2, "gi": 1.2, "fog": 0.4, "flick": 0.3})
		z.thing({"id": "harem.vision.boat.%d" % (j + 1), "p": at * Vector3(0, 0.7, 0.0), "kind": "sit", "reach": 2.2})
		z.thing({"id": "harem.vision.sail.%d" % (j + 1), "p": at * Vector3(0, 2.5, -1.03), "kind": "look", "reach": 4.6})


# ------------------------------------------------------------------ the machine
static func _machine(z: Node3D, k: Cd) -> Dictionary:
	# five shafts that are the sea
	var shafts: Array = []
	for i in 5:
		var w := Cd.new()
		var A := 0.35
		var B := 0.15
		var turn := func(x: float) -> float: return TAU * x / 2.5
		for half in 2:
			var rows: Array = []
			for u in 65:
				var x := lerpf(-3.28, 3.28, u / 64.0)
				var th: float = turn.call(x)
				var row := PackedVector3Array()
				for v in 11:
					var f := PI * (half + v / 10.0)
					var a := cos(f) * A
					var b := sin(f) * B
					row.append(Vector3(x, a * cos(th) - b * sin(th), a * sin(th) + b * cos(th)))
				rows.append(row)
			w.sheet(["pt.#1f5a9c", "pt.#173f72"][half] if i % 2 == 0 else ["pt.#2a72b4", "pt.#1b4f8a"][half], rows, false, 1.0)
			var l := PackedVector3Array()
			var l2 := PackedVector3Array()
			for u in 65:
				var x := lerpf(-3.28, 3.28, u / 64.0)
				var th: float = float(turn.call(x)) + PI * half
				l.append(Vector3(x, cos(th) * (A + 0.004), sin(th) * (A + 0.004)))
				l2.append(Vector3(x, cos(th + 0.24) * A * 0.86, sin(th + 0.24) * A * 0.86))
			w.tube("pt.#f0f4f8", l, 0.020, 5, true)
			w.tube("pt.#8fb8dc", l2, 0.010, 4, true)
		w.tube("iron", PackedVector3Array([Vector3(-3.46, 0, 0), Vector3(3.46, 0, 0)]), 0.024, 8, true)
		var c := Vector3(MID, 1.36 + 0.09 * i, 25.42 + 0.87 * i + (0.06 if i > 1 else 0.0) + (0.10 if i > 2 else 0.0))
		shafts.append(z.mover("Wave%d" % i, w, Transform3D(Basis(Vector3.RIGHT, 1.3 * i), c), false))
		for s: float in [-1.0, 1.0]:      # the trestles they turn in
			k.bx("wood", c.x + s * 3.40 - 0.04, DECK, c.z - 0.05, c.x + s * 3.40 + 0.04, c.y + 0.05, c.z + 0.05, 0.01)
			k.tube("wood", PackedVector3Array([Vector3(c.x + s * 3.40, DECK, c.z - 0.24), Vector3(c.x + s * 3.40, c.y - 0.06, c.z)]), 0.022, 6)
	# somebody in a boat, asleep
	var b := Cd.new()
	_dreamer(b)
	var boat: Node3D = z.mover("Dreamer", b, Transform3D(Basis(Vector3.UP, PI), Vector3(-18.3, 1.62, 26.82)), false)
	# a moon
	var m := Cd.new()
	m.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
	m.plate("g.moon", Cd.ring(48, 0.42), 0.012)
	m.mould("gilt", Cd.ring(48, 0.42), Cd.prof_flat(0.0, 0.03, 0.02, 0.004), true)
	for i in 16:
		var a := TAU * i / 16.0
		m.push(Transform3D(Basis(Vector3.BACK, a), Vector3.ZERO))
		m.plate("gilt", PackedVector2Array([v2(-0.022, 0.48), v2(0.022, 0.48), v2(0.0, 0.62 if i % 2 else 0.56)]), 0.0)
		m.pop()
	m.pop()
	var moon: Node3D = z.mover("Moon", m, Transform3D(Basis.IDENTITY, Vector3(-14.75, 1.7, 30.2)), false)
	# and she
	var d := Cd.new()
	_damsel(d)
	var car: Node3D = z.mover("Damsel", d, Transform3D(Basis(Vector3.UP, PI), Vector3(MID, 8.6, 27.55)), false)
	var arms: Array = []
	for s: float in [-1.0, 1.0]:
		var h := Cd.new()
		_arm(h, s)
		var n: Node3D = z.mover("Hammer%d" % (1 if s > 0.0 else 0), h, Transform3D.IDENTITY, false)
		z.remove_child(n)
		car.add_child(n)
		n.transform = Transform3D(Basis.IDENTITY, Vector3(s * 0.205, 0.985, 0.03))
		arms.append(n)
	return {"shafts": shafts, "boat": boat, "moon": moon, "car": car, "arms": arms, "lid": _lid(z)}


## the lid, and its lashes, which go up and down with it
static func _lid(z: Node3D) -> Array:
	var out: Array = []
	var fr := Cd.wall_frame(v2(-21.0, FRONT), v2(-12.4, FRONT), v2(MID, 18.0), 0.0)
	var mats: Array = []
	for part in 2:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		if part == 0:
			var nx := 132
			var ny := 10
			for i in nx + 1:
				var t := -1.0 + 2.0 * i / nx
				t = signf(t) * pow(absf(t), 0.92)
				for j in ny + 1:
					var v := j / float(ny)
					st.set_normal(Vector3.BACK)
					st.set_uv(v2(4.3 + HALF * t, v * (upper(t) - lower(t))))
					st.set_uv2(v2(upper(t), 0.0))
					st.add_vertex(Vector3(4.3 + HALF * t, lerpf(upper(t), lower(t) + 0.02, v), -0.17))
			for i in nx:
				for j in ny:
					var a := i * (ny + 1) + j
					var b := a + ny + 1
					for q: int in [a, b, b + 1, a, b + 1, a + 1]:
						st.add_index(q)
		else:
			var n := 0
			for i in 63:
				var t := lerpf(-0.94, 0.94, i / 62.0)
				var x := 4.3 + HALF * t
				var l := (0.46 if i % 2 else 0.40) * (1.0 - 0.45 * t * t)
				for u in 7:
					var f := u / 6.0
					var w := 0.021 * (1.0 - f) + 0.0015
					for s: float in [-1.0, 1.0]:
						st.set_normal(Vector3.BACK)
						st.set_uv(v2(x, 0.0))
						st.set_uv2(v2(upper(t), -l * sin(f * 1.35) + 0.20 * f * f * f))
						st.add_vertex(Vector3(x + s * w + 0.16 * t * f, lower(t) + 0.04, -0.10 + 0.26 * f))
				for u in 6:
					for q: int in [n, n + 1, n + 3, n, n + 3, n + 2]:
						st.add_index(q + u * 2)
				n += 14
		var m := ShaderMaterial.new()
		m.shader = load("res://citadel/shaders/cd_lid.gdshader")
		m.set_shader_parameter("grain", (z.get("mats") as RefCounted).call("tex", "cloth.velvet", "albedo"))
		if part == 1:
			m.set_shader_parameter("tint", Color("d9a441"))
			m.set_shader_parameter("low", Color("8a5a18"))
			m.set_shader_parameter("shine", 1.0)
		m.set_shader_parameter("open", 0.30)
		var mi := MeshInstance3D.new()
		mi.name = ["Lid", "Lashes"][part]
		mi.mesh = st.commit()
		mi.material_override = m
		mi.layers = z.call("layers")
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.custom_aabb = AABB(Vector3(0.0, 0.5, -0.6), Vector3(8.6, 6.6, 1.2))
		mi.transform = fr
		z.add_child(mi)
		mats.append(m)
	out = mats
	return out


## the one it is all dreamt by: a painted board, 1.9 m long, seen from +z, sailing to +x
static func _dreamer(b: Cd) -> void:
	var red := "pt.#a3202f"
	var l := PackedVector2Array()
	for i in 21:
		var t := -1.0 + i / 10.0
		l.append(v2(0.95 * t, 0.42 + 0.20 * absf(t) * absf(t) * absf(t)))
	for i in range(19, 0, -1):
		var t := -1.0 + i / 10.0
		l.append(v2(0.95 * t * (0.86 + 0.14 * absf(t) * absf(t)), 0.42 + 0.20 * absf(t) * absf(t) * absf(t) - 0.42 * pow(maxf(0.0, 1.0 - t * t), 0.6)))
	Parts.raised(b, red, l, -0.03, 0.03, "pt.#5a1018")
	b.plate("bu.#b8a88a", l, -0.03, {"back": true})
	var rail := PackedVector3Array()
	for i in 21:
		rail.append(Vector3(l[i].x, l[i].y - 0.02, 0.034))
	b.tube("gilt", rail, 0.018, 6, true)
	for i in 5:
		b.tube("pt.#5a1018", PackedVector3Array([Vector3(-0.72 + 0.03 * i, 0.38 - 0.07 * i, 0.033), Vector3(0.0, 0.33 - 0.075 * i, 0.033), Vector3(0.72 - 0.03 * i, 0.38 - 0.07 * i, 0.033)]), 0.006, 4)
	b.plate("pt.wh", Cd.moved(Cd.ring(20, 0.062), v2(0.74, 0.34)), 0.036)      # (its eye is open)
	b.plate("pt.bk", Cd.moved(Cd.ring(16, 0.030), v2(0.755, 0.34)), 0.039)
	b.tube("wood", PackedVector3Array([Vector3(0.22, 0.30, 0.0), Vector3(0.22, 1.86, 0.0)]), 0.020, 7, true)
	var sail := PackedVector2Array([v2(0.18, 0.62), v2(0.18, 1.78)])
	for i in range(1, 9):
		var t := i / 8.0
		sail.append(v2(0.18 - 0.86 * sin(PI * 0.5 * t), lerpf(1.78, 0.74, t)))
	Parts.raised(b, "pt.#f0e6cc", sail, -0.012, 0.012, "pt.#a08a5a")
	b.plate("pt.#f0e6cc", sail, -0.012, {"back": true})
	for i in 3:
		b.plate(red, PackedVector2Array([v2(0.18, 0.86 + 0.30 * i), v2(0.18, 0.98 + 0.30 * i), v2(-0.10 - 0.10 * (2 - i), 0.96 + 0.28 * i), v2(-0.12 - 0.12 * (2 - i), 0.84 + 0.28 * i)]), 0.0145)
	# he lies on his back, a book on his chest, a cap on his head and his mouth open
	b.push(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, 0.030)))
	b.plate("pt.#2c5a8c", PackedVector2Array([v2(-0.62, 0.42), v2(-0.60, 0.52), v2(-0.42, 0.60), v2(-0.10, 0.56), v2(0.16, 0.50), v2(0.52, 0.56), v2(0.62, 0.48), v2(0.62, 0.42)]), 0.012)
	b.plate("pt.#d9a988", Cd.moved(Cd.ring(24, 0.105), v2(0.70, 0.60)), 0.014)
	b.plate("pt.#7a2a20", Cd.moved(Cd.ring(12, 0.022), v2(0.735, 0.655)), 0.017)
	b.tube("pt.#3a2412", PackedVector3Array([Vector3(0.655, 0.645, 0.018), Vector3(0.672, 0.628, 0.018), Vector3(0.692, 0.640, 0.018)]), 0.005, 4)
	b.plate("pt.#f0f4f8", PackedVector2Array([v2(0.73, 0.70), v2(0.80, 0.64), v2(0.83, 0.55), v2(0.92, 0.50), v2(1.06, 0.36), v2(1.02, 0.52), v2(0.92, 0.66), v2(0.82, 0.73)]), 0.018)
	b.ball("pt.cr", Vector3(1.06, 0.34, 0.02), 0.030, 9)
	b.plate("pt.#f6e9b8", PackedVector2Array([v2(0.10, 0.58), v2(0.30, 0.55), v2(0.36, 0.66), v2(0.22, 0.62), v2(0.10, 0.70)]), 0.020)
	b.tube("pt.wh", PackedVector3Array([Vector3(0.02, 0.60, 0.024), Vector3(-0.04, 0.72, 0.024), Vector3(-0.12, 0.80, 0.024)]), [0.004, 0.012, 0.002], 5)      # (his pen)
	b.pop()


## the Damsel on her cloud, her face to +z; the cloud's foot is at y 0 and she sits a hand over it. Dark, as the Song has her, and dressed for the south
static func _damsel(d: Cd) -> void:
	for q: Array in [[2.7, 2, 0.0, 0.10, 0.44], [2.1, 1, -0.55, 0.06, 0.52], [2.1, 0, 0.60, 0.02, 0.48]]:
		d.put(_cloud(d, q[0], q[1], "pt.#f0f4f8", "pt.#2a4a8c"), Transform3D(Basis.IDENTITY, Vector3(q[2], q[3], q[4])))
	d.put(_cloud(d, 2.9, 2, "pt.#c9d6ee", "pt.#2a4a8c"), Transform3D(Basis.IDENTITY, Vector3(0.1, 0.42, -0.34)))
	d.bx("wood", -0.62, 0.36, -0.30, 0.62, 0.42, 0.40, 0.01)
	d.lathe("vt.#b3202c", PackedVector2Array([v2(0.50, 0.42), v2(0.54, 0.47), v2(0.50, 0.55), v2(0.0, 0.57)]), 28)
	# skirts: she sits with her legs under her
	d.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.84)), Vector3(0, 0.55, 0.02)))
	d.lathe("sk.#f4ecd8", PackedVector2Array([v2(0.445, 0.0), v2(0.460, 0.03), v2(0.400, 0.11), v2(0.270, 0.19), v2(0.165, 0.27), v2(0.125, 0.33)]), 30)
	for y: Array in [[0.462, 0.018], [0.430, 0.075]]:
		d.lathe("gilt", PackedVector2Array([v2(float(y[0]) - 0.012, float(y[1]) - 0.008), v2(float(y[0]) + 0.004, float(y[1])), v2(float(y[0]) - 0.014, float(y[1]) + 0.010)]), 30)
	d.pop()
	d.push(Transform3D(Basis.from_scale(Vector3(1.0, 1.0, 0.72)), Vector3(0, 0.0, 0.0)))
	d.lathe("sk.#1f3f9c", PackedVector2Array([v2(0.122, 0.86), v2(0.130, 0.93), v2(0.160, 1.04), v2(0.168, 1.10), v2(0.150, 1.16), v2(0.090, 1.195), v2(0.052, 1.205)]), 24)
	d.lathe("gilt", PackedVector2Array([v2(0.120, 0.855), v2(0.138, 0.868), v2(0.138, 0.892), v2(0.120, 0.905)]), 24)
	d.pop()
	for i in 3:      # beads
		var l := PackedVector3Array()
		for u in 15:
			var a := lerpf(0.35, PI - 0.35, u / 14.0)
			l.append(Vector3(cos(a) * (0.070 + 0.022 * i), 1.205 - 0.055 - 0.036 * i * sin(a) - 0.016 * i + 0.03 * absf(cos(a)), 0.050 + 0.052 * sin(a)))
		d.tube(["gilt", "gz.cr", "gilt"][i], l, 0.0075, 5)
	var skin := "pt.#6a3f28"
	d.lathe(skin, PackedVector2Array([v2(0.050, 1.17), v2(0.040, 1.22), v2(0.042, 1.27)]), 16)
	d.push(Transform3D(Basis.from_scale(Vector3(0.90, 1.16, 0.96)), Vector3(0, 1.355, 0.008)))
	d.ball(skin, Vector3.ZERO, 0.098, 20)
	d.pop()
	for s: float in [-1.0, 1.0]:
		d.tube("pt.#1a0f0a", PackedVector3Array([Vector3(s * 0.018, 1.366, 0.103), Vector3(s * 0.036, 1.359, 0.0975), Vector3(s * 0.056, 1.366, 0.086)]), 0.0032, 4)      # (her eyes are on the strings)
		d.tube("pt.#1a0f0a", PackedVector3Array([Vector3(s * 0.014, 1.394, 0.100), Vector3(s * 0.036, 1.404, 0.093), Vector3(s * 0.060, 1.396, 0.079)]), 0.0028, 4)
		d.ball("gilt", Vector3(s * 0.093, 1.31, 0.010), 0.014, 8)
		d.ball("gilt", Vector3(s * 0.093, 1.275, 0.010), 0.018, 8)
	d.tube(skin, PackedVector3Array([Vector3(0, 1.385, 0.100), Vector3(0, 1.348, 0.116), Vector3(0, 1.340, 0.106)]), [0.006, 0.011, 0.008], 6)
	d.tube("pt.#a3202f", PackedVector3Array([Vector3(-0.020, 1.304, 0.0985), Vector3(0, 1.300, 0.1035), Vector3(0.020, 1.304, 0.0985)]), [0.004, 0.0075, 0.004], 6)
	d.push(Transform3D(Basis.from_scale(Vector3(1.05, 1.0, 1.0)), Vector3(0, 1.405, -0.030)))      # her hair, gathered high
	d.ball("pt.#0f0a0c", Vector3.ZERO, 0.108, 18)
	d.ball("pt.#0f0a0c", Vector3(0, 0.125, -0.02), 0.070, 14)
	d.lathe("gilt", PackedVector2Array([v2(0.060, 0.075), v2(0.072, 0.082), v2(0.060, 0.092)]), 18)
	d.pop()
	d.push(Transform3D(Basis(Vector3.RIGHT, -0.15), Vector3(0, 1.43, 0.066)))      # a moon in it
	d.plate("gilt", PackedVector2Array([v2(-0.060, 0.02), v2(-0.055, 0.055), v2(-0.038, 0.030), v2(0.0, 0.016), v2(0.038, 0.030), v2(0.055, 0.055), v2(0.060, 0.02), v2(0.035, -0.008), v2(0.0, -0.016), v2(-0.035, -0.008)]), 0.0)
	d.pop()
	Parts.cloth(d, "mu.#f4ecd8", 0.52, 0.95, 12, 12, func(u: float, v: float) -> Vector3:
		var a := (u - 0.5) * lerpf(2.2, 2.9, v)
		var rr := lerpf(0.118, 0.40, pow(v, 1.4))
		return Vector3(sin(a) * rr, 1.50 - 0.93 * v, -0.045 - cos(a) * rr * lerpf(0.9, 0.62, v)), true, true)
	# the dulcimer on her knees
	d.put((load("res://citadel/cd_z_harem.gd") as Script).call("dulcimer", d, "maho", 0.86), Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, 0.10), Vector3(0, 0.765, 0.30)))
	# what it hangs by
	for s: float in [-1.0, 1.0]:
		for w: float in [-0.26, 0.36]:
			d.tube("rope", PackedVector3Array([Vector3(s * 0.60, 0.40, w), Vector3(s * 0.60, 6.2, w)]), 0.009, 5)
	var rays := 18
	for i in rays:
		var a := lerpf(-1.25, 1.25, i / float(rays - 1))
		d.push(Transform3D(Basis(Vector3.BACK, a), Vector3(0, 1.30, -0.30)))
		d.plate("gilt", PackedVector2Array([v2(-0.016, 0.34), v2(0.016, 0.34), v2(0.0, 0.74 if i % 2 else 0.60)]), 0.0)
		d.plate("gilt", PackedVector2Array([v2(-0.016, 0.34), v2(0.016, 0.34), v2(0.0, 0.74 if i % 2 else 0.60)]), -0.006, {"back": true})
		d.pop()


## one of her arms from the elbow, which is at the origin; it strikes by turning about x
static func _arm(h: Cd, s: float) -> void:
	h.tube("sk.#1f3f9c", PackedVector3Array([Vector3(-s * 0.055, 0.135, -0.040), Vector3(0, 0.0, 0.0)]), [0.052, 0.046], 10, true)
	h.tube("sk.#1f3f9c", PackedVector3Array([Vector3(0, 0.0, 0.0), Vector3(-s * 0.03, -0.028, 0.09)]), [0.046, 0.060], 10, true)
	h.tube("gilt", PackedVector3Array([Vector3(-s * 0.029, -0.0275, 0.082), Vector3(-s * 0.031, -0.0285, 0.095)]), 0.0635, 12, true)
	h.tube("pt.#6a3f28", PackedVector3Array([Vector3(-s * 0.02, -0.02, 0.06), Vector3(-s * 0.075, -0.056, 0.205)]), [0.026, 0.018], 9, true)
	h.push(Transform3D(Basis.from_scale(Vector3(0.9, 0.7, 1.25)), Vector3(-s * 0.082, -0.062, 0.226)))
	h.ball("pt.#6a3f28", Vector3.ZERO, 0.026, 10)
	h.pop()
	h.tube("cal", PackedVector3Array([Vector3(-s * 0.078, -0.050, 0.205), Vector3(-s * 0.105, -0.085, 0.36)]), [0.005, 0.004], 6, true)
	h.ball("vt.#b3202c", Vector3(-s * 0.107, -0.090, 0.366), 0.013, 8)


# ------------------------------------------------------------------ whoever turns it
static func _crank(z: Node3D, k: Cd, P: Dictionary) -> void:
	var c := Vector3(-20.05, 1.12, 23.30)
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(c.x, 0.0, FRONT)))      # (+z into the room)
	k.lathe_z("brass", Vector3(0, c.y, 0.0), 0.16, 0.05, 20)
	k.bx("lq.#8c1c2e", -0.10, 0.45, 0.0, 0.10, c.y - 0.14, 0.05, 0.01, "n")
	k.pop()
	var w := Cd.new()
	w.push(Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO))
	var hoop := PackedVector3Array()
	for i in 41:
		hoop.append(Vector3(cos(TAU * i / 40.0) * 0.46, sin(TAU * i / 40.0) * 0.46, 0.0))
	w.tube("lq.#8c1c2e", hoop, 0.030, 10)
	for i in 8:
		var a := TAU * i / 8.0
		w.tube("gilt", PackedVector3Array([Vector3(cos(a) * 0.05, sin(a) * 0.05, 0.0), Vector3(cos(a) * 0.45, sin(a) * 0.45, 0.0)]), 0.015, 8)
	w.lathe_z("gilt", Vector3(0, 0, -0.04), 0.085, 0.09, 18)
	w.tube("iron", PackedVector3Array([Vector3(0, 0, 0.0), Vector3(0, 0, -0.32)]), 0.024, 8, true)
	w.tube("brass", PackedVector3Array([Vector3(0.40, 0, 0.0), Vector3(0.40, 0, 0.17)]), 0.012, 8, true)
	w.tube("maho", PackedVector3Array([Vector3(0.40, 0, 0.05), Vector3(0.40, 0, 0.11), Vector3(0.40, 0, 0.17)]), [0.019, 0.026, 0.020], 10, true)
	w.pop()
	var wheel: Node3D = z.mover("Crank", w, Transform3D(Basis.IDENTITY, c), false)
	k.sol_box(c.x - 0.3, 0.0, 23.1, c.x + 0.3, 1.5, FRONT)
	z.omni(Vector3(-19.7, 2.1, 22.5), WARM, 0.45, 3.6, {"gi": 0.9, "fog": 0.2})
	k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(-19.35, 1.95, FRONT)))
	k.put(Parts.arm_lamp(k, "g.amber", "gilt"), Transform3D.IDENTITY)
	k.pop()
	var st := {"t": -1.0, "roll": 0.0, "way": 1.0, "played": 0}
	var smooth := func(a: float, b: float, x: float) -> float: return smoothstep(a, b, x)
	z.tick(func(dt: float) -> void:
		if float(st["t"]) < 0.0:
			return
		st["t"] = float(st["t"]) + dt
		var t: float = st["t"]
		var lid: float = 0.30 + 0.70 * float(smooth.call(0.0, 3.4, t)) - 0.70 * float(smooth.call(46.5, 51.0, t))
		for m: ShaderMaterial in P["lid"]:
			m.set_shader_parameter("open", lid)
		wheel.rotation.z = TAU * 2.2 * (float(smooth.call(0.0, 3.6, t)) - float(smooth.call(46.5, 51.0, t)))
		var run: float = float(smooth.call(1.4, 4.0, t)) * (1.0 - float(smooth.call(45.0, 48.5, t)))
		st["roll"] = float(st["roll"]) + dt * run
		var roll: float = st["roll"]
		for i in 5:
			((P["shafts"] as Array)[i] as Node3D).rotation.x = 1.3 * i + roll * (0.95 - 0.07 * i) * (1.0 if i % 2 else -1.0)
		var boat: Node3D = P["boat"]
		var over: float = smooth.call(2.5, 46.0, t)
		over = over if float(st["way"]) > 0.0 else 1.0 - over
		boat.position = Vector3(lerpf(-18.3, -15.0, over), 1.62 + 0.055 * sin(roll * 1.9), 26.82)
		boat.basis = Basis(Vector3.UP, PI) * Basis(Vector3.BACK, 0.07 * sin(roll * 1.4))
		var up: float = float(smooth.call(4.5, 17.0, t)) * (1.0 - float(smooth.call(35.0, 45.0, t)))
		(P["moon"] as Node3D).position = Vector3(-14.75 + 0.55 * sin(up * PI * 0.5) + 0.35 * up, lerpf(1.7, 5.05, up), 30.2)
		var down: float = float(smooth.call(6.5, 18.5, t)) * (1.0 - float(smooth.call(33.0, 44.0, t)))
		var car: Node3D = P["car"]
		car.position = Vector3(MID + 0.03 * sin(t * 0.9), lerpf(8.6, 3.05, down), 27.55)
		car.rotation.z = 0.012 * sin(t * 1.1)
		var hit := down > 0.97
		for i in 2:
			((P["arms"] as Array)[i] as Node3D).rotation.x = (0.13 * maxf(0.0, sin(t * 6.4 + PI * i + 0.7 * sin(t * 1.7))) if hit else 0.05) * -1.0
		if hit and int(st["played"]) < 3 and t > 18.6 + 4.6 * int(st["played"]):
			st["played"] = int(st["played"]) + 1
			if z.host != null:
				z.host.sound("dulcimer", car.position, 1.0)
		if t > 51.2:
			st["t"] = -1.0
			st["way"] = -float(st["way"]))
	z.use(Vector3(c.x, 1.15, 22.95), "Turn the crank", func() -> bool:
		if float(st["t"]) >= 0.0:
			return false
		st["t"] = 0.0
		st["played"] = 0
		if z.host != null:
			z.host.sound("brass_turn", c, 0.9)
		return true, {"reach": 2.4, "sub": "it will wake her"})
	z.set_meta("vision", st)      # (the drawings and the pictures can start it)
	z.thing({"id": "harem.vision.crank", "p": c, "kind": "use", "reach": 3.0})
	z.thing({"id": "harem.vision.eye", "p": Vector3(MID, 3.6, FRONT), "kind": "look", "reach": 9.0})
	z.thing({"id": "harem.vision.damsel", "p": Vector3(MID, 4.0, 27.5), "kind": "look", "reach": 9.0})
	z.thing({"id": "harem.vision.waves", "p": Vector3(-14.0, 1.6, 27.2), "kind": "look", "reach": 2.6})
	z.thing({"id": "harem.vision.dreamer", "p": Vector3(-16.7, 2.2, 26.8), "kind": "look", "reach": 7.0})
	z.thing({"id": "harem.vision.prompter", "p": Vector3(-12.95, 1.5, 30.2), "kind": "sit", "reach": 2.0})
