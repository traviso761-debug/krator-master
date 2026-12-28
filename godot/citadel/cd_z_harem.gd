extends RefCounted
## THE HOUSEHOLD OF THE DOME (2026-12-24). *A damsel with a dulcimer / In a vision once I saw.* Everybody outside imagines it as a place where one is looked at. It is the
## household that looks: every pane, hole and lens in it points outward *(p)*.
## Here: the Golden Way that comes down from the Dome between arms of bronze that hold the lamps, and the school, which is the inside of a dulcimer. The court and its game are in
## cd_harem_court.gd, the chamberlains' room of doors in cd_harem_lodge.gd, the Valide's salon in cd_harem_valide.gd and her night
## room in cd_harem_night.gd, the consorts' rooms in cd_harem_consorts.gd, the princes' in
## cd_harem_princes.gd, the theatre in cd_harem_vision.gd, the winter garden in cd_harem_winter.gd; the outside is cd_shell_harem.gd.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Valide := preload("res://citadel/cd_harem_valide.gd")
const Family := preload("res://citadel/cd_harem_consorts.gd")
const Night := preload("res://citadel/cd_harem_night.gd")
const Vision := preload("res://citadel/cd_harem_vision.gd")
const Winter := preload("res://citadel/cd_harem_winter.gd")
const Cast := preload("res://citadel/cd_cast.gd")
const Lodge := preload("res://citadel/cd_harem_lodge.gd")
const Court := preload("res://citadel/cd_harem_court.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Homes := preload("res://citadel/cd_yard_rooms.gd")
const WARM := Color(1.0, 0.78, 0.50)
const DAY := Color(0.90, 0.955, 1.0)
const EVE := {"role": "eve", "by": 0.0}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	Court.build(z)
	Lodge.build(z)
	_golden(z)
	_school(z)
	Valide.build(z)
	Night.build(z)
	Family.build(z)
	Vision.build(z)
	Winter.build(z)
	z.bounce(Vector3(4.3, 4.9, 22.3), Vector3(31.2, 10.8, 18.2), {"interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(4.3, 2.6, -19.0), Vector3(31.4, 6.2, 12.0), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(15.0, 3.5, 0.0), Vector3(9.8, 8.6, 24.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(28.2, 2.6, -21.0), Vector3(15.8, 6.6, 9.8), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-16.7, 2.6, 0.0), Vector3(9.2, 6.2, 24.8), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-16.7, 4.9, 22.3), Vector3(9.2, 11.0, 18.0), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(-9.0, 5.6, -36.0), Vector3(24.8, 12.4, 20.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("airs", [{"box": AABB(Vector3(-11.7, -1.0, -12.7), Vector3(21.4, 24.0, 25.4)), "out": true, "exp": 1.0, "fog": 0.4}])
	z.set_meta("start", [Vector3(-1.0, 0.05, 10.8), 0.0])


# ------------------------------------------------------------------ the Golden Way
## The road from the Dome is lined with gold leaf, and everything that has passed along it in three hundred years has taken some away: at the height of the litter's poles
## it is worn through to the red. The lamps used to be held by maids, all night, until somebody's mother had their arms cast and let them go to bed
static func _golden(z: Node3D) -> void:
	var k: Cd = z.k
	var P: PackedVector2Array = Rooms.rec(z, "harem.golden")["poly"]
	var up := func(q: Vector2, y: float) -> Vector3: return Vector3(q.x, y, q.y)
	var H0 := 1.6
	# across: t 0 the north side, 1 the south. A its section at the Dome, B at the lodge
	var sec: Array = [v2(0.0, 0.0), v2(0.0, 0.30), v2(0.0, 0.34), v2(0.0, 2.42), v2(0.0, 2.50)]
	for i in range(1, 16):
		var a := PI * i / 16.0
		sec.append(v2(0.5 - 0.5 * cos(a), 2.50 + 1.12 * pow(sin(a), 0.85)))
	sec.append_array([v2(1.0, 2.50), v2(1.0, 2.42), v2(1.0, 0.34), v2(1.0, 0.30), v2(1.0, 0.0)])
	var at := func(s: float, t: float, y: float) -> Vector3:
		return (up.call(P[0].lerp(P[1], t), H0 + y) as Vector3).lerp(up.call(P[3].lerp(P[2], t), y), s)
	var strip := func(key: String, i0: int, i1: int, sg: float) -> void:
		for c in 6:
			var A := PackedVector3Array()
			var B := PackedVector3Array()
			for i in range(i0, i1 + 1):
				A.append(at.call(c / 6.0, sec[i].x, sec[i].y))
				B.append(at.call((c + 1) / 6.0, sec[i].x, sec[i].y))
			k.rule(key, A, B, sg)
	strip.call("cu.bk", 0, 1, 1.0)
	strip.call("bron", 1, 2, 1.0)
	strip.call("bron", 3, 4, 1.0)
	strip.call("leafg.v", 4, 20, 1.0)
	strip.call("bron", 20, 21, 1.0)
	strip.call("bron", 22, 23, 1.0)
	strip.call("cu.bk", 23, 24, 1.0)
	var long := (at.call(0.0, 0.5, 0.0) as Vector3).distance_to(at.call(1.0, 0.5, 0.0) as Vector3)
	for t: float in [0.0, 1.0]:      # the walls: leaf on red, and as many years as it is old (shaders/cd_leafgold.gdshader)
		var mid: Vector3 = at.call(0.5, 0.5, 1.3)
		for c in 6:
			for i in 4:
				var h0 := lerpf(0.34, 2.42, i / 4.0)
				var h1 := lerpf(0.34, 2.42, (i + 1) / 4.0)
				var s0 := c / 6.0
				var s1 := (c + 1) / 6.0
				var a: Vector3 = at.call(s0, t, h0)
				var b: Vector3 = at.call(s1, t, h0)
				var d: Vector3 = at.call(s0, t, h1)
				var e: Vector3 = at.call(s1, t, h1)
				var u := Rect2(s0 * long + 40.0 * t, -h1, long / 6.0, h1 - h0)
				if (b - a).cross(d - a).dot(mid - a) > 0.0:
					k.piece_of("leafg", a, b, e, d, u)
				else:
					k.piece_of("leafg", b, a, d, e, Rect2(-u.end.x, u.position.y, u.size.x, u.size.y))
	# its ribs
	for j in 9:
		var s := (j + 0.5) / 9.0
		var pts := PackedVector3Array()
		var ns := PackedVector3Array()
		for i in range(4, 21):
			var p: Vector3 = at.call(s, sec[i].x, sec[i].y)
			pts.append(p)
			ns.append(((at.call(s, 0.5, 2.3) as Vector3) - p).normalized())
		k.strap("bron", pts, ns, 0.13, 0.045)
	# the ramp: dark stone, with coins let into it so that nobody slips
	var A := PackedVector3Array([at.call(0.0, 0.0, 0.0), at.call(0.0, 1.0, 0.0)])
	var B := PackedVector3Array([at.call(1.0, 0.0, 0.0), at.call(1.0, 1.0, 0.0)])
	for c in 8:
		var a := PackedVector3Array([A[0].lerp(B[0], c / 8.0), A[1].lerp(B[1], c / 8.0)])
		var b := PackedVector3Array([A[0].lerp(B[0], (c + 1) / 8.0), A[1].lerp(B[1], (c + 1) / 8.0)])
		k.rule("cu.#544a41", a, b, -1.0)
		k.sol_hull(PackedVector3Array([a[0], a[1], b[0], b[1], a[0] - Vector3(0, 0.5, 0), a[1] - Vector3(0, 0.5, 0), b[0] - Vector3(0, 0.5, 0), b[1] - Vector3(0, 0.5, 0)]))
		for t: float in [0.0, 1.0]:
			var o: Vector3 = ((at.call(0.5, t, 1.0) as Vector3) - (at.call(0.5, 0.5, 1.0) as Vector3)).normalized() * 0.4
			var q0: Vector3 = at.call(c / 8.0, t, -0.4)
			var q1: Vector3 = at.call((c + 1) / 8.0, t, -0.4)
			k.sol_hull(PackedVector3Array([q0, q1, q0 + o, q1 + o, q0 + Vector3(0, 4.2, 0), q1 + Vector3(0, 4.2, 0), q0 + o + Vector3(0, 4.2, 0), q1 + o + Vector3(0, 4.2, 0)]))
	var coin := "way_coin"
	if not k.has_part(coin):
		var p := k.piece(coin, 22.0)
		p.lathe("brass", PackedVector2Array([v2(0.050, 0.0), v2(0.048, 0.006), v2(0.041, 0.007), v2(0.039, 0.0045), v2(0.0, 0.005)]), 14)
	for i in 420:
		var s := fposmod(i * 0.6180339, 1.0) * 0.96 + 0.02
		var t := fposmod(i * 0.7548777, 1.0) * 0.90 + 0.05
		var n: Vector3 = ((at.call(s, 1.0, 0.0) as Vector3) - (at.call(s, 0.0, 0.0) as Vector3)).cross((at.call(1.0, t, 0.0) as Vector3) - (at.call(0.0, t, 0.0) as Vector3)).normalized()
		n = n if n.y > 0.0 else -n
		k.put(coin, Transform3D(Basis(Quaternion(Vector3.UP, n)) * Basis(Vector3.UP, i * 1.1), at.call(s, t, 0.001)))
	# one of them a child has been at, with a spoon, and has got it half way out
	var ln: Vector3 = ((at.call(0.5, 1.0, 0.0) as Vector3) - (at.call(0.5, 0.0, 0.0) as Vector3)).cross((at.call(1.0, 0.5, 0.0) as Vector3) - (at.call(0.0, 0.5, 0.0) as Vector3)).normalized()
	k.push(Transform3D(Basis(Quaternion(Vector3.UP, ln if ln.y > 0.0 else -ln)), at.call(0.5, 0.5, 0.0085)))
	k.lathe("cu.bk", PackedVector2Array([v2(0.060, 0.0), v2(0.0, 0.0002)]), 16)
	k.put(coin, Transform3D(Basis(Vector3.UP, 0.9) * Basis(Vector3.RIGHT, 0.40), Vector3(0.004, 0.016, -0.006)))
	for q: Array in [[0.052, 0.4, 0.060], [0.056, 0.7, 0.045], [0.050, 1.0, 0.070], [0.058, 1.25, 0.034], [0.054, 0.1, 0.028]]:      # (where the spoon slipped)
		var d0 := v2(cos(q[1]), sin(q[1]))
		var s0 := d0.orthogonal() * 0.0020
		k.flat("cu.#8d8273", PackedVector2Array([d0 * float(q[0]) - s0, d0 * (float(q[0]) + float(q[2])), d0 * float(q[0]) + s0]), 0.0004, true)
	k.pop()
	# its two ends
	for e in 2:
		var a := P[0] if e == 0 else P[2]
		var b := P[1] if e == 0 else P[3]
		var y := H0 if e == 0 else 0.0
		var mid := (P[0] + P[1] + P[2] + P[3]) * 0.25
		var fr := Cd.wall_frame(a, b, mid, y)
		var L := a.distance_to(b)
		var door := v2(34.1, -22.9) if e == 0 else v2(20.1, -19.0)
		var s := (fr.affine_inverse() * Vector3(door.x, y, door.y)).x
		var gap := absf((fr.affine_inverse() * Vector3(door.x, y, door.y)).z)
		var op := {"s": s, "w": 2.4, "h": 3.2, "head": "persian", "orders": [[0.10, -0.05, "bron"], [0.10, 0.03, "cu.bk"], [0.03, 0.03, "bron"]], "rev": "cu.#544a41", "deep": maxf(0.12, gap)}
		var out := PackedVector2Array()
		for q: Vector2 in sec:
			out.append(v2(q.x * L, q.y))
		k.push(fr)
		for poly: PackedVector2Array in Geometry2D.clip_polygons(out, Cd.hole(op)):
			k.plate("leafg.v", poly, 0.0)
		k.opening(op)
		k.walls_solid(L, 0.0, 4.2, [op], 0.4)
		k.pop()
	Rooms.shade_top(z, P, 5.6)
	for j in 4:      # (no sun in here)
		var a := P[j]
		var b := P[(j + 1) % 4]
		var o := (a + b) * 0.5 - (P[0] + P[1] + P[2] + P[3]) * 0.25
		o = o.normalized() * 0.4
		if j % 2:
			(z.sh as Cd).quad("shade", Vector3(a.x + o.x, -1.0, a.y + o.y), Vector3(b.x + o.x, -1.0, b.y + o.y), Vector3(b.x + o.x, 5.6, b.y + o.y), Vector3(a.x + o.x, 5.6, a.y + o.y), Vector3(o.x, 0, o.y))
	# the arms
	for t: float in [0.0, 1.0]:
		for j in 4:
			var s := 0.14 + 0.24 * j + (0.06 if t > 0.5 else 0.0)
			var p: Vector3 = at.call(s, t, 1.80)
			var n: Vector3 = ((at.call(s, 0.5, 1.80) as Vector3) - p).normalized()
			n.y = 0.0
			k.put(_arm(k), Transform3D(Basis.looking_at(-n.normalized(), Vector3.UP), p))
			if (j + int(t)) % 2 == 0:
				z.omni(p + n * 0.335 + Vector3(0, 0.115, 0), Color(1.0, 0.84, 0.62), 1.25, 5.5, {"shadow": j == 2, "gi": 1.2, "fog": 0.5, "flick": 0.7})
	z.probe(Vector3(28.2, 2.6, -21.0), Vector3(16.0, 6.4, 10.0), {"interior": true, "box": true, "ambc": Color(0.95, 0.80, 0.56), "ambe": 0.14})
	z.thing({"id": "harem.golden.arms", "p": at.call(0.38, 0.0, 1.9), "kind": "look", "reach": 3.4})
	z.thing({"id": "harem.golden.worn", "p": at.call(0.62, 1.0, 1.1), "kind": "look", "reach": 2.6})
	z.thing({"id": "harem.golden.coins", "p": at.call(0.5, 0.5, 0.1), "kind": "look", "reach": 2.4})


## an arm out of the wall, and on its open hand a dish with a flame. They were cast from life, all eight from left arms: with the right one was doing something else *(p)*.
## Where they come through, the leaf has gone down to the red
static func _arm(k: Cd) -> String:
	var nm := "lamp_arm"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	const S := 0.215      # (a hand, wrist to fingertip)
	for q: Array in [[0.128, 0.104, "pt.#6c382b", 0.0025, 1.0], [0.074, 0.070, "void", 0.0040, 0.35]]:
		var o := PackedVector2Array()
		for i in 48:
			var a := -TAU * i / 48.0
			var w := 1.0 + float(q[4]) * (0.10 * sin(a * 3.0 + 1.0) + 0.07 * sin(a * 7.0) + 0.04 * sin(a * 15.0 + 2.0))
			o.append(v2(-0.030 + cos(a) * float(q[0]) * w, -0.036 + sin(a) * float(q[1]) * w))
		p.plate(q[2], o, q[3])
	Cast.lay(p, "bron", "hand_lamp", Transform3D(Basis(Vector3.RIGHT, -0.05).scaled(Vector3.ONE * S), Vector3(0.0, 0.0, 1.16 * S)))
	p.push(Transform3D(Basis.IDENTITY, Vector3(0.006, 0.028, 1.52 * S)))
	p.lathe("bron", PackedVector2Array([v2(0.020, 0.0), v2(0.030, 0.006), v2(0.050, 0.016), v2(0.056, 0.028), v2(0.052, 0.030), v2(0.044, 0.020), v2(0.0, 0.016)]), 22)
	p.lathe("g.flame", PackedVector2Array([v2(0.0, 0.018), v2(0.010, 0.030), v2(0.010, 0.046), v2(0.005, 0.068), v2(0.0, 0.086)]), 10)
	p.pop()
	return nm


# ------------------------------------------------------------------ the damsels' school: inside the dulcimer
const WAIST := 0.80


## how far its sides come in, z metres from the middle: a waist, and round shoulders
static func side(w: float) -> float:
	var a := absf(w)
	var d := WAIST * (0.5 + 0.5 * cos(PI * clampf((a - 1.35) / 3.4, 0.0, 1.0)))
	if a > 10.4:
		d += 1.6 - sqrt(maxf(0.0, 1.6 * 1.6 - (a - 10.4) * (a - 10.4)))
	return d + 0.04


static func _school(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "harem.school")
	var X0 := 10.4
	var X1 := 19.6
	var H := 6.85
	k.sol_floor(r["poly"], 0.0)
	var ws := PackedFloat32Array()
	for i in 97:
		ws.append(lerpf(-12.0, 12.0, i / 96.0))
	# its back, in two matched halves with a line of stringing between, and its belly
	var plan := PackedVector2Array()
	for w in ws:
		plan.append(v2(X1 - side(w), w))
	for i in range(96, -1, -1):
		plan.append(v2(X0 + side(ws[i]), ws[i]))
	k.flat("mapl", plan, 0.0, true)
	for i in 34:      # ... and down the seam a strip of inlay, as in every good one: rods of brass, bone and ebony, sawn across like a loaf
		var u0 := 0.70 * i
		k.piece_of("bo.khat", Vector3(15.0 - 0.10, 0.004, -11.9 + u0), Vector3(15.0 - 0.10, 0.004, -11.2 + u0), Vector3(15.0 + 0.10, 0.004, -11.2 + u0), Vector3(15.0 + 0.10, 0.004, -11.9 + u0), Rect2(u0 * 0.825, 0.0, 0.70 * 0.825, 0.165))
	for j in 8:      # each half is glued up of five boards: no tree is as broad as that
		var x := 15.0 + (j - 3.5 + (0.5 if j > 3 else -0.5)) * 0.94
		for p: PackedVector2Array in Geometry2D.intersect_polygons(Cd.rect2(x - 0.005, -11.9, x + 0.005, 11.9), plan):
			k.flat("pt.#241c15", p, 0.003, true)
	for i in 9:      # the seam is held together from within, as in any other, by small diamonds of spruce
		var c := v2(15.0, -9.6 + 2.4 * i)
		if absf(c.y - 7.0) < 1.0:
			continue
		k.prism("spru", PackedVector2Array([c + v2(-0.26, 0.0), c + v2(0.0, -0.15), c + v2(0.26, 0.0), c + v2(0.0, 0.15)]), 0.0, 0.016)
	var roses := [v2(15.0, -5.4), v2(15.0, 5.4)]
	for poly: PackedVector2Array in Rooms.cut(plan, [Cd.moved(Cd.ring(48, 1.5), roses[0]), Cd.moved(Cd.ring(48, 1.5), roses[1])]):
		k.flat("spru", poly, H, false)
	# the ribs: two boards of figured wood bent over a hot iron
	var gap := 1.35
	for s: float in [-1.0, 1.0]:
		var X := X0 if s < 0.0 else X1
		for part in 2 if s < 0.0 else 1:
			var A := PackedVector3Array()
			var B := PackedVector3Array()
			for w in ws:
				if s < 0.0 and (part == 0 and w > -gap + 0.12 or part == 1 and w < gap - 0.12):
					continue
				var ww := clampf(w, -12.0, -gap) if s < 0.0 and part == 0 else (clampf(w, gap, 12.0) if s < 0.0 else w)
				A.append(Vector3(X - s * side(ww), 0.0, ww))
				B.append(Vector3(X - s * side(ww), H, ww))
			k.rule("mapl.s", A, B, s)
			# the lining, cut half through every hand's breadth so that it would take the bend
			for q: Array in [[0.0, 0.20], [H - 0.22, H]]:
				var a0 := PackedVector3Array()
				var a1 := PackedVector3Array()
				var b1 := PackedVector3Array()
				for p in A:
					var o := Vector3(-s * 0.075, 0, 0)
					a0.append(p + Vector3(0, q[0], 0) + o)
					a1.append(p + Vector3(0, q[1], 0) + o)
					b1.append(p + Vector3(0, q[1] if float(q[0]) == 0.0 else q[0], 0))
				k.rule("spru.s", a0, a1, s)
				if float(q[0]) == 0.0:
					k.rule("spru.s", a1, b1, s)
				else:
					k.rule("spru.s", b1, a0, s)
				for i in range(1, A.size()):
					if A[i].distance_to(A[i - 1]) < 0.02:
						continue
					var m := (A[i] + A[i - 1]) * 0.5
					var dir := (A[i] - A[i - 1]).normalized()
					var n := dir.cross(Vector3.UP)
					if n.dot(Vector3(15.0, 0, m.z * 0.6) - m) < 0.0:
						n = -n
					var c := m + Vector3(-s * 0.075, 0, 0) + n * 0.003
					k.quad("pt.#3a2412", c - dir * 0.006 + Vector3(0, float(q[0]) + 0.02, 0), c + dir * 0.006 + Vector3(0, float(q[0]) + 0.02, 0), c + dir * 0.006 + Vector3(0, float(q[1]) - 0.02, 0), c - dir * 0.006 + Vector3(0, float(q[1]) - 0.02, 0), n)
			for i in A.size() - 1:
				if i % 6 == 0:
					var b := mini(i + 6, A.size() - 1)
					var o := Vector3(s * 0.5, 0, 0)
					k.sol_hull(PackedVector3Array([A[i], A[b], A[i] + o, A[b] + o, B[i], B[b], B[i] + o, B[b] + o]))
	# the side at its waist is flat, and the way in goes through it
	var fr := Cd.wall_frame(v2(X0 + WAIST + 0.04, -12.0), v2(X0 + WAIST + 0.04, 12.0), v2(15.0, 0.0), 0.0)
	var op := {"s": 12.0, "w": 2.0, "h": 3.0, "head": "persian", "orders": [[0.10, -0.04, "wal"], [0.03, 0.0, "pt.#1f1914"]], "rev": "spru", "deep": X0 + WAIST + 0.04 - 9.7}
	k.push(fr)
	k.skin("mapl.s", 12.0 - gap, 12.0 + gap, 0.0, H, [Cd.hole(op)])
	k.opening(op)
	Rooms.border(k, op, "bo.khat", 0.12, 0.285, 0.006, 0.0, 0.165)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.sol_box(X0 - 0.6, 0.0, minf(s * 1.0, s * gap), X0 + WAIST + 0.04, 3.2, maxf(s * 1.0, s * gap))
	k.sol_box(X0 - 0.6, 2.75, -gap, X0 + WAIST + 0.04, 3.4, gap)
	# the end blocks; in the northern the door
	var st := {"door": {"h": {"head": "trap", "orders": [[0.10, -0.04, "wal"], [0.03, 0.0, "pt.#1f1914"]], "rev": "spru"}}}
	for j: int in [0, 2]:
		Valide._by_hand(z, r, j, st, float(r["h"]), func(holes: Array, L: float) -> void:
			k.skin("mapl.s", 1.55, L - 1.55, 0.0, H, holes)
			for q: Array in [[0.0, 0.22], [H - 0.22, H]]:
				if float(q[0]) > 0.1 or holes.is_empty():
					k.bx("spru", 1.4, q[0], 0.0, L - 1.4, q[1], 0.08, 0.01, "n"))
	for j: int in [1, 3]:
		var a: Vector2 = r["poly"][j]
		var b: Vector2 = r["poly"][(j + 1) % 4]
		Rooms._shade(z, a.distance_to(b), float(r["h"]) + 0.8, Cd.wall_frame(a, b, r["c"], 0.0), Rooms.doors(r, a, b, st))
	# the bars under the belly, thinned out towards their ends
	for w: float in [-10.6, -8.1, -2.7, 0.0, 2.7, 8.1, 10.6]:
		var x0 := X0 + side(w) + 0.02
		var x1 := X1 - side(w) - 0.02
		var under := PackedVector3Array()
		var over := PackedVector3Array()
		for i in 41:
			var t := i / 40.0
			var x := lerpf(x0, x1, t)
			var e := minf(t, 1.0 - t) * (x1 - x0)
			under.append(Vector3(x, H - 0.07 - 0.27 * smoothstep(0.25, 1.5, e), w))
			over.append(Vector3(x, H + 0.01, w))
		var d := Vector3(0, 0, 0.075)
		for s: float in [-1.0, 1.0]:
			var A := PackedVector3Array()
			var B := PackedVector3Array()
			for i in 41:
				A.append(under[i] + d * s)
				B.append(over[i] + d * s)
			k.rule("spru.s", A, B, s)
		var A := PackedVector3Array()
		var B := PackedVector3Array()
		for i in 41:
			A.append(under[i] - d)
			B.append(under[i] + d)
		k.rule("spru.s", A, B, 1.0)
	# six posts carry the strings' weight down through the box (the bridges stand over them, on the roof)
	for x: float in [13.7, 16.7]:
		for w: float in [-8.1, 0.0, 8.1]:
			k.lathe_at("spru", v2(x, w), PackedVector2Array([v2(0.13, 0.0), v2(0.13, 0.06), v2(0.095, 0.10), v2(0.10, 3.4), v2(0.095, H - 0.40), v2(0.13, H - 0.36), v2(0.13, H - 0.30)]), 20)
			k.sol_cyl(Vector3(x, 0, w), 0.13, 3.0)
	# the roses, and the light through them
	var nm := _rose(k)
	for j in 2:
		var c: Vector2 = roses[j]
		k.put(nm, Transform3D(Basis(Vector3.UP, PI) * Basis(Vector3.RIGHT, PI * 0.5), Vector3(c.x, H + 0.01, c.y)))
		k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
		k.lathe("spru", PackedVector2Array([v2(1.5, H), v2(1.5, H + 0.14)]), 48, 0.0, TAU, true)
		k.lathe("pt.wh", PackedVector2Array([v2(1.56, H + 0.14), v2(1.56, 8.30)]), 48, 0.0, TAU, true)
		k.band("spru", Cd.ring(48, 1.56), Cd.ring(48, 1.5), H + 0.14, true)
		for i in 48:      # and round it, let into the belly, the inlay
			var a0 := TAU * i / 48.0
			var a1 := TAU * (i + 1) / 48.0
			k.piece_of("bo.khat", Vector3(cos(a1) * 1.52, H - 0.004, sin(a1) * 1.52), Vector3(cos(a0) * 1.52, H - 0.004, sin(a0) * 1.52), Vector3(cos(a0) * 1.72, H - 0.004, sin(a0) * 1.72), Vector3(cos(a1) * 1.72, H - 0.004, sin(a1) * 1.72), Rect2(1.728 * (47 - i) / 48.0 * 5.0, 0.0, 1.728 * 5.0 / 48.0, 0.165))
		k.pop()
		k.lathe_at("win", c, PackedVector2Array([v2(0.0, 8.28), v2(1.56, 8.28)]), 48)
		z.area(Vector3(c.x, H - 0.25, c.y), Vector3.DOWN, 2.4, 2.4, Color(0.90, 0.95, 1.0), 1.25, 14.0, {"role": "day", "gi": 1.4, "fog": 0.7, "spec": 0.1})
		z.glass_sun("Rose%d" % j, Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(c.x, H + 0.02, c.y)), 3.0, 3.0, "gl_rosa", 62.0, Vector3(X0, 0, -12.0), Vector3(X1, H, 12.0), {"round": true, "k": 0.0018, "mean": Color(1.0, 0.90, 0.74), "back_r": 12.0})
	z.probe(Vector3(15.0, 3.4, 0.0), Vector3(9.4, 7.4, 24.2), {"interior": true, "box": true, "off": Vector3(-0.8, -0.6, 1.6)})
	# the maker's label, where one can read it through the southern rose from above, as on any other
	z.mats.call("like", "page.label", "page.b", {"size": Vector2(2.10, 1.30), "edge": Vector4(0.10, 0.10, 0.10, 0.09), "pitch": 0.066, "high": 0.046, "ruled": 0.0, "written": 0.0, "kind": 0})
	k.piece_of("page.label", Vector3(13.95, 0.010, 7.65), Vector3(16.05, 0.010, 7.65), Vector3(16.05, 0.010, 6.35), Vector3(13.95, 0.010, 6.35), Rect2(0, 0, 1, 1))
	k.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5), Vector3(15.0, 0.0145, 7.65)))
	k.song("ink.l", "damsel", -0.94, 0.78, 0.24, 0.0, 1.88)
	k.song("ink.l", "vision", -0.94, 0.42, 0.24, 0.0, 1.88)
	k.pop()
	for i in 9:
		k.flat("pt.#4a1d16", Cd.moved(Cd.ring(10, 0.014), v2(14.52 + 0.12 * i, 7.44)), 0.0135, true)
	_ten(z, k)
	_samyu(z, k)
	_bags(z, k)
	z.thing({"id": "harem.school.label", "p": Vector3(15.0, 0.1, 7.0), "kind": "read", "reach": 2.8})
	z.thing({"id": "harem.school.rose", "p": Vector3(15.0, 6.6, 5.4), "kind": "look", "reach": 9.0})
	z.thing({"id": "harem.school.posts", "p": Vector3(13.7, 1.6, 0.0), "kind": "look", "reach": 2.6})


## the rose: rings, circles, leaves and a star, cut out of one thin board (tools/art.js gl_rosa is its shadow). 1.5 m in radius, facing +z
static func _rose(k: Cd) -> String:
	if k.has_part("rosa"):
		return "rosa"
	var p := k.piece("rosa", 0.0)
	var R := 1.5
	var flat_ring := func(c: Vector2, r: float, w: float, n: int, key: String, z0: float) -> void:
		p.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(c.x, c.y, 0.0)))
		p.lathe(key, PackedVector2Array([v2(r + w * 0.5, -0.05 + z0), v2(r + w * 0.5, z0), v2(r - w * 0.5, z0), v2(r - w * 0.5, -0.05 + z0)]), n)
		p.pop()
	for q: Array in [[0.985, 0.05], [0.72, 0.055], [0.42, 0.055], [0.17, 0.04]]:
		flat_ring.call(Vector2.ZERO, R * float(q[0]), float(q[1]), 60, "mapl", 0.0)
	for i in 24:
		var a := TAU * i / 24.0
		flat_ring.call(v2(cos(a), sin(a)) * R * 0.855, R * 0.100, 0.022, 18, "mapl", -0.004)
		p.lathe_z("mapl", Vector3(cos(a) * R * 0.855, sin(a) * R * 0.855, -0.03), R * 0.034, 0.025, 10)
	for i in 12:
		var a := TAU * (i + 0.5) / 12.0
		var d := v2(cos(a), sin(a))
		var n := v2(-d.y, d.x)
		var l := PackedVector2Array()
		for u in 13:
			var t := u / 12.0
			l.append(d * R * lerpf(0.42, 0.72, t) + n * R * 0.078 * sin(PI * t))
		for u in range(11, 0, -1):
			var t := u / 12.0
			l.append(d * R * lerpf(0.42, 0.72, t) - n * R * 0.078 * sin(PI * t))
		p.mould("mapl", l, PackedVector2Array([v2(0.0, -0.045), v2(0.0, 0.0), v2(0.022, 0.0), v2(0.022, -0.045)]), true)
		var b0 := d * R * 0.44
		var b1 := d * R * 0.70
		p.plate("mapl", PackedVector2Array([b0 - n * 0.008, b1 - n * 0.008, b1 + n * 0.008, b0 + n * 0.008]), -0.002)
		var s0 := v2(cos(TAU * i / 12.0), sin(TAU * i / 12.0)) * R * 0.42      # the star: every fifth joined
		var s1 := v2(cos(TAU * (i + 5) / 12.0), sin(TAU * (i + 5) / 12.0)) * R * 0.42
		var e := (s1 - s0).normalized()
		var m := v2(-e.y, e.x) * 0.012
		p.plate("mapl", PackedVector2Array([s0 - m, s1 - m, s1 + m, s0 + m]), -0.006 - 0.0004 * i)
	return "rosa"


## a dulcimer to hang on a wall or lay on a stand: strings up (+y), its long side to the front (+z)
static func dulcimer(k: Cd, body := "wal.p", s := 1.0) -> String:
	var nm := ("dulci_%s_%d" % [body, roundi(s * 100)]).replace("#", "")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.push(Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3.ZERO))
	var A := PackedVector2Array([v2(-0.27, -0.20), v2(0.27, -0.20), v2(0.47, 0.20), v2(-0.47, 0.20)])
	p.prism(body, A, 0.0, 0.070)
	p.flat("spru", Cd.inset(A, 0.018), 0.0715, true)
	# one rose, in the middle: a ring of small holes round a larger one
	p.flat("pt.#3b2c1e", Cd.moved(Cd.ring(28, 0.058), v2(0.0, 0.02)), 0.0730, true)
	for q: Array in [[0.060, 0.055], [0.030, 0.026]]:
		p.band("bron", Cd.moved(Cd.ring(28, q[0]), v2(0.0, 0.02)), Cd.moved(Cd.ring(28, q[1]), v2(0.0, 0.02)), 0.0745, true)
	p.flat("pt.bk", Cd.moved(Cd.ring(16, 0.026), v2(0.0, 0.02)), 0.0738, true)
	for i in 9:
		p.flat("pt.bk", Cd.moved(Cd.ring(9, 0.0085), v2(cos(TAU * i / 9.0) * 0.0425, 0.02 + sin(TAU * i / 9.0) * 0.0425)), 0.0738, true)
	for x: float in [0.285, 0.325]:      # the hammers lie beside each other, across the strings
		p.push(Transform3D(Basis(Vector3.UP, -0.10 - (x - 0.285)), Vector3(x, 0.0935, 0.0)))
		p.bx("wal", -0.005, 0.0, -0.15, 0.005, 0.009, 0.15, 0.002)
		p.pop()
	for i in 15:
		var w := lerpf(-0.17, 0.17, i / 14.0)
		var h := lerpf(0.27, 0.47, (w + 0.20) / 0.40) - 0.030
		p.tube("brass" if i % 2 else "silv", PackedVector3Array([Vector3(-h, 0.076, w), Vector3(-0.245, 0.0955, w), Vector3(0.245, 0.0955, w), Vector3(h, 0.076, w)]), 0.0012, 3)
		for x: float in [-1.0, 1.0]:
			p.bx("brass", x * h - 0.004, 0.07, w - 0.004, x * h + 0.004, 0.092, w + 0.004, 0.0)
	p.pop()
	return nm


## THE FIFTH SAMYU'S DULCIMER, in the middle of the room, between the two roses, on its stand and on a silk: whoever comes in by the waist walks straight up to it. Nobody has said that it is
## not to be touched
static func _samyu(z: Node3D, k: Cd) -> void:
	var c := Vector3(15.28, 0.0, 0.0)
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), c))      # (its long side, and whoever plays it, to the west)
	var W := "lq.#3d0d0d"
	for s: float in [-1.0, 1.0]:      # two crosses with lions' feet that are only feet, and a rail between them
		for e: float in [-1.0, 1.0]:
			k.tube("wal", PackedVector3Array([Vector3(s * 0.40, 0.012, e * 0.205), Vector3(s * 0.40, 0.030, e * 0.195), Vector3(s * 0.40, 0.31, 0.0), Vector3(s * 0.40, 0.585, e * -0.185)]), [0.026, 0.017, 0.020, 0.015], 9, true)
			k.ball("gilt.2", Vector3(s * 0.40, 0.012, e * 0.205), 0.024, 10, 0.55)
		k.lathe_at("gilt.2", v2(s * 0.40, 0.0), PackedVector2Array([v2(0.0, 0.284), v2(0.026, 0.290), v2(0.026, 0.330), v2(0.0, 0.336)]), 12)
	k.tube("wal", PackedVector3Array([Vector3(-0.40, 0.31, 0), Vector3(0.40, 0.31, 0)]), 0.013, 8)
	for e: float in [-1.0, 1.0]:
		k.bx("wal", -0.50, 0.575, e * 0.185 - 0.020, 0.50, 0.600, e * 0.185 + 0.020, 0.005)
	# the silk under it: it hangs down before and behind
	k.put(_scarf(k), Transform3D(Basis.IDENTITY, Vector3(0, 0.602, 0)))
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.610, 0)))
	var A := PackedVector2Array([v2(-0.36, -0.235), v2(0.36, -0.235), v2(0.62, 0.235), v2(-0.62, 0.235)])
	var high := 0.086
	k.prism(W, A, 0.0, high)
	for i in 4:      # the inlay round its sides
		var a := A[i]
		var b := A[(i + 1) % 4]
		var n := v2(b.y - a.y, a.x - b.x).normalized() * 0.0012
		var L := a.distance_to(b)
		k.piece_of("bo.khat", Vector3(b.x + n.x, 0.018, b.y + n.y), Vector3(a.x + n.x, 0.018, a.y + n.y), Vector3(a.x + n.x, 0.068, a.y + n.y), Vector3(b.x + n.x, 0.068, b.y + n.y), Rect2(0.0, 0.0, L * 3.3, 0.165))
	k.flat("spru", Cd.inset(A, 0.020), high + 0.0012, true)
	for s: float in [-1.0, 1.0]:      # two roses of gilt paper, eight spokes and a ring of holes
		var q := v2(s * 0.235, 0.045)
		k.flat("pt.bk", Cd.moved(Cd.ring(30, 0.066), q), high + 0.0020, true)
		k.band("gilt.2", Cd.moved(Cd.ring(30, 0.070), q), Cd.moved(Cd.ring(30, 0.061), q), high + 0.0032, true)
		k.band("gilt.2", Cd.moved(Cd.ring(24, 0.030), q), Cd.moved(Cd.ring(24, 0.024), q), high + 0.0030, true)
		for i in 8:
			var d := v2(cos(TAU * i / 8.0), sin(TAU * i / 8.0))
			var t := v2(-d.y, d.x) * 0.0022
			k.flat("gilt.2", PackedVector2Array([q + d * 0.010 - t, q + d * 0.062 - t, q + d * 0.062 + t, q + d * 0.010 + t]), high + 0.0028, true)
			k.band("gilt.2", Cd.moved(Cd.ring(10, 0.0100), q + d.rotated(PI / 8.0) * 0.0465), Cd.moved(Cd.ring(10, 0.0066), q + d.rotated(PI / 8.0) * 0.0465), high + 0.0026, true)
	for x: float in [-0.315, 0.0, 0.315]:      # three bridges of horn on ebony
		k.bx("pt.bk", x - 0.008, high, -0.215, x + 0.008, high + 0.012, 0.215, 0.002, "b")
		k.bx("horn", x - 0.003, high + 0.012, -0.215, x + 0.003, high + 0.022, 0.215, 0.001, "b")
	for i in 17:      # seventeen strings of three wires; the pins on the one side are brass, on the other they have heads of turquoise
		var w := lerpf(-0.200, 0.200, i / 16.0)
		var hw := lerpf(0.36, 0.62, (w + 0.235) / 0.47) - 0.034
		for t in 3:
			var ww := w + (t - 1) * 0.0034
			k.tube("brass" if i % 2 else "silv", PackedVector3Array([Vector3(-hw, high + 0.010, ww), Vector3(-0.315, high + 0.0222, ww), Vector3(0.0, high + 0.0222, ww), Vector3(0.315, high + 0.0222, ww), Vector3(hw, high + 0.010, ww)]), 0.0007, 3)
		k.bx("brass", -hw - 0.003, high, w - 0.006, -hw + 0.003, high + 0.013, w + 0.006, 0.001, "b")
		k.tube("brass", PackedVector3Array([Vector3(hw, high, w), Vector3(hw, high + 0.030, w)]), 0.0024, 6)
		k.ball("gz.#1f8a86", Vector3(hw, high + 0.034, w), 0.0058, 8)
	for s: float in [-1.0, 1.0]:      # his hammers: horn, with a little red felt on the one side, for playing softly
		k.push(Transform3D(Basis(Vector3.UP, s * 0.13 + PI * 0.5), Vector3(0.10 + s * 0.012, high + 0.0275, -0.02 + 0.055 * s)))
		k.tube("horn", PackedVector3Array([Vector3(-0.13, 0.0, 0.0), Vector3(0.0, 0.004, 0.0), Vector3(0.115, 0.0, 0.0), Vector3(0.130, 0.008, 0.0)]), [0.0040, 0.0026, 0.0030, 0.0042], 7, true)
		k.bx("wo.#7a1a18", 0.112, -0.0050, -0.004, 0.134, -0.0008, 0.004, 0.001)
		k.pop()
	k.pop()
	k.sol_box(-0.62, 0.0, -0.24, 0.62, 0.72, 0.24)
	k.pop()
	z.spot(c + Vector3(-0.6, H_LAMP - 0.4, 0.0), c + Vector3(0, 0.6, 0), Color(1.0, 0.88, 0.70), 2.0, 8.0, 15.0, {"shadow": true, "edge": 1.4, "gi": 0.4, "fog": 0.9, "spec": 0.8})
	z.thing({"id": "harem.school.samyu", "p": c + Vector3(-0.1, 0.72, 0.0), "kind": "use", "reach": 2.4, "act": func() -> void:
		if z.host != null:
			z.host.sound("dulcimer", z.to_global(c + Vector3(0, 0.7, 0)), 0.8)})


## a silk of two metres laid over the stand's rails: down in front of it, and down behind
static func _scarf(k: Cd) -> String:
	if not k.has_part("samyu_silk"):
		var p := k.piece("samyu_silk", 40.0)
		p.push(Transform3D(Basis(Vector3.RIGHT, 0.0), Vector3.ZERO))
		var line := func(v: float) -> Vector2:      # (z and y along it)
			var t := v * 1.02 - 0.51
			var e := absf(t)
			return Vector2(signf(t) * minf(e, 0.212 + 0.02 * minf(1.0, maxf(0.0, e - 0.212) * 6.0)), -maxf(0.0, e - 0.205))
		for up: bool in [true, false]:
			var rows: Array = []
			for i in 27:
				var v := i / 26.0
				var q: Vector2 = line.call(v)
				var row := PackedVector3Array()
				for j in 25:
					var x := (j / 24.0 - 0.5) * 0.92
					var hang := maxf(0.0, -q.y)
					row.append(Vector3(x * (1.0 - 0.10 * hang), q.y, q.x + signf(q.x) * hang * (0.030 + 0.045 * sin(x * 21.0 + signf(q.x))) + (0.0 if up else 0.0)))
				rows.append(row)
			p.sheet("br.suns", rows, false, -1.0 if up else 1.0)
		p.pop()
	return "samyu_silk"


## what the other nineteen are carried home in: bags of silk, each on its peg by its owner's place. No mother has asked another what colour she was taking
static func _bags(z: Node3D, k: Cd) -> void:
	var hues := ["da.#7d2b26", "rd.sea", "da.#2c5745", "ab.gold", "da.#543a6e", "ab.blue"]
	var at := [-8.95, -7.05, -5.15, 5.15, 7.05, 8.95]
	for i in 6:
		var w: float = at[i]
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(10.4 + side(w) + 0.004, 0.0, w)))
		k.tube("wal", PackedVector3Array([Vector3(0, 2.44, 0.0), Vector3(0, 2.46, 0.075), Vector3(0, 2.50, 0.10)]), [0.016, 0.012, 0.015], 8, true)
		k.put(_bag(k, hues[i], i), Transform3D(Basis(Vector3(0, 0, 1), 0.03 * sin(i * 2.7)), Vector3(0, 2.42, 0.055)))
		k.pop()
	for w: float in [-8.0, -4.2, 4.2, 8.0]:      # over every second place an oil lamp on an arm
		var fr := Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(10.4 + side(w) + 0.004, 2.05, w))
		k.put(Parts.arm_lamp(k, "g.oil", "bron"), fr)
		z.omni(fr * Vector3(0, 0.34, 0.46), Color(1.0, 0.82, 0.60), 0.8, 4.5, {"role": "eve", "by": 0.05, "gi": 0.8, "fog": 0.4, "spec": 0.5})


static func _bag(k: Cd, key: String, j: int) -> String:
	var nm := ("dulcibag_%s" % key).replace("#", "").replace(".", "_")
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	# [how far down, half its width to the left and to the right, how thick]: a neck drawn together, and in it something with one side slanting
	var rows: Array = []
	for q: Array in [[0.055, 0.055, 0.055, 0.040], [0.095, 0.062, 0.060, 0.044], [0.130, 0.034, 0.034, 0.030], [0.165, 0.060, 0.062, 0.044], [0.215, 0.135, 0.150, 0.052], [0.260, 0.172, 0.186, 0.056], [0.42, 0.186, 0.200, 0.058], [0.62, 0.200, 0.214, 0.060], [0.85, 0.214, 0.230, 0.062], [1.06, 0.226, 0.242, 0.060], [1.12, 0.216, 0.232, 0.050], [1.145, 0.150, 0.170, 0.020], [1.150, 0.02, 0.02, 0.004]]:
		var row := PackedVector3Array()
		var soft := smoothstep(0.42, 0.13, float(q[0])) + 0.18
		for i in 41:
			var a := TAU * (i % 40) / 40.0
			var c := cos(a)
			var s := sin(a)
			var x := signf(c) * pow(absf(c), 0.55) * (float(q[2]) if c > 0.0 else float(q[1]))
			var zz := signf(s) * pow(absf(s), 0.62) * float(q[3])
			var fold := 1.0 + 0.10 * soft * sin(a * 9.0 + j) + 0.02 * sin(a * 4.0 + float(q[0]) * 7.0 + j)
			row.append(Vector3(x * fold, -float(q[0]) + 0.006 * soft * sin(a * 5.0 + j), maxf(zz * fold, -0.047)))
		rows.append(row)
	p.sheet(key, rows, true, 1.0)
	var ring := PackedVector3Array()
	for i in 17:
		var a := TAU * i / 16.0
		ring.append(Vector3(cos(a) * 0.037, -0.130, sin(a) * 0.033))
	p.tube("wo.#54201a", ring, 0.006, 6)
	p.tube("wo.#54201a", PackedVector3Array([Vector3(-0.03, -0.130, 0.01), Vector3(-0.012, -0.03, 0.02), Vector3(0.0, 0.052, 0.018), Vector3(0.012, -0.03, 0.02), Vector3(0.03, -0.130, 0.01)]), 0.0045, 6)
	p.tube("wo.#54201a", PackedVector3Array([Vector3(0.02, -0.132, 0.034), Vector3(0.035, -0.20, 0.060), Vector3(0.045, -0.30, 0.066)]), 0.0038, 5)
	p.put_flat(_knob(k), Transform3D(Basis.IDENTITY, Vector3(0.045, -0.30, 0.066)), k)
	return nm


static func _knob(k: Cd) -> String:
	if not k.has_part("bagknob"):
		var p := k.piece("bagknob", 20.0)
		p.ball("wo.#54201a", Vector3(0, -0.008, 0), 0.011, 10)
		for i in 12:
			var a := TAU * i / 12.0
			p.tube("wo.#54201a", PackedVector3Array([Vector3(cos(a) * 0.006, -0.014, sin(a) * 0.006), Vector3(cos(a) * 0.010, -0.05, sin(a) * 0.010), Vector3(cos(a) * 0.009, -0.092, sin(a) * 0.009)]), 0.0016, 4)
	return "bagknob"


## ten of the twenty sleep here (the others have mothers in the town), and each of the ten has a hole the size of a coin beside her pillow, to look out by. Ten beds alike; what
## stands beside them is not
static func _ten(z: Node3D, k: Cd) -> void:
	for i in 10:
		var w := -10.05 + 2.23 * i
		var x := 19.6 - maxf(side(w - 0.5), side(w + 0.5)) - 0.14
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(x, 0.0, w)))      # (its head to the wall: +z is into the room, the wall behind)
		k.sb("wal", -0.50, 0.20, 0.0, 0.50, 0.30, 2.02, 0.012)
		for s: float in [-1.0, 1.0]:
			for y: float in [0.04, 1.98]:
				k.bx("wal", s * 0.465 - 0.030, 0.0, y - 0.030, s * 0.465 + 0.030, 0.42 if y > 1.0 else 0.84, y + 0.030, 0.006, "b")
		k.bx("wal", -0.44, 0.36, 0.030, 0.44, 0.80, 0.052, 0.005)
		k.put(Parts.cushion(k, "mu.cm", 0.92, 1.90, 0.15, "mu.cm"), Transform3D(Basis.IDENTITY, Vector3(0, 0.30, 1.02)))
		k.put(Parts.cushion(k, ["ab.red", "ab.blue", "ab.gold", "ab.green"][i % 4], 0.97, 1.26, 0.085, "wo.#3a3733"), Transform3D(Basis.IDENTITY, Vector3(0, 0.435, 1.35)))
		k.put(Parts.pillow(k, "mu.cm", 0.60, 0.37, 0.12), Transform3D(Basis(Vector3.UP, 0.12 * sin(i * 2.3)), Vector3(0.02, 0.44, 0.34)))
		z.bed(Vector3(0, 0.46, 1.12), Vector3.BACK)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.UP, PI if i % 3 == 0 else 0.0), Vector3(0, 1.62, 0.02)))      # hers, over her bed
		k.put(dulcimer(k), Transform3D.IDENTITY)
		k.pop()
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.30, 0.98, 0.012)))      # the hole
		k.lathe("bron", PackedVector2Array([v2(0.050, 0.0), v2(0.049, 0.007), v2(0.042, 0.010), v2(0.038, 0.004), v2(0.038, -0.10)]), 18)
		k.lathe("win", PackedVector2Array([v2(0.038, -0.09), v2(0.0, -0.09)]), 18)
		k.pop()
		# what she has beside her
		k.sb("wal", 0.62, 0.0, 0.08, 1.12, 0.46, 0.50, 0.008)
		k.bx("wal", 0.66, 0.06, 0.498, 1.08, 0.42, 0.510, 0.005, "n")
		k.lathe_z("iron", Vector3(0.87, 0.30, 0.510), 0.013, 0.016, 10)
		var at := Vector3(0.87, 0.462, 0.30)
		match i:
			0:
				k.put(Parts.cup(k, "cu.#3b3733", 0.08), Transform3D(Basis.IDENTITY, at))
			1:      # a ball of wool and what it is becoming
				k.ball("wo.#a79d8a", at + Vector3(0.08, 0.045, 0), 0.045, 14)
				k.bx("wo.#a79d8a", 0.68, 0.462, 0.12, 0.84, 0.472, 0.38, 0.004)
				for s: float in [-0.012, 0.014]:
					k.tube("beam", PackedVector3Array([Vector3(0.70, 0.477, 0.36 + s), Vector3(0.96, 0.480, 0.24 - s)]), 0.0024, 5, true)
			2:      # a comb, and a bowl of water
				k.bx("wal.p", 0.72, 0.462, 0.17, 0.84, 0.466, 0.205, 0.001)
				for b in 17:
					k.bx("wal.p", 0.723 + 0.007 * b, 0.462, 0.205, 0.7265 + 0.007 * b, 0.4655, 0.245, 0.0)
				k.lathe_at("cu.#6b655a", v2(0.97, 0.32), PackedVector2Array([v2(0.045, 0.462), v2(0.085, 0.500), v2(0.092, 0.520), v2(0.086, 0.520), v2(0.040, 0.474), v2(0.0, 0.472)]), 24)
				k.lathe_at("wa.black", v2(0.97, 0.32), PackedVector2Array([v2(0.074, 0.505), v2(0.0, 0.505)]), 24)
			3:
				for b in 4:
					k.bx(["le.#4a2018", "le.#241f1b", "le.#3a3427", "le.#241f1b"][b], 0.70 + 0.01 * b, 0.462 + 0.036 * b, 0.14, 0.92 - 0.008 * b, 0.496 + 0.036 * b, 0.42, 0.004)
			4:      # a glass with one dry stalk in it
				k.lathe_at("glass", v2(at.x, at.z), PackedVector2Array([v2(0.026, at.y), v2(0.034, at.y + 0.03), v2(0.020, at.y + 0.10), v2(0.017, at.y + 0.15), v2(0.021, at.y + 0.158)]), 16)
				k.tube("willow", PackedVector3Array([at + Vector3(0.0, 0.02, 0), at + Vector3(0.012, 0.18, 0.0), at + Vector3(0.05, 0.36, 0.02), at + Vector3(0.12, 0.49, 0.03)]), [0.0022, 0.0020, 0.0016, 0.0010], 5)
				for b in 5:
					k.tube("willow", PackedVector3Array([at + Vector3(0.05 + 0.014 * b, 0.36 + 0.026 * b, 0.02), at + Vector3(0.05 + 0.014 * b + 0.05 * sin(b * 2.0), 0.41 + 0.026 * b, 0.02 + 0.04 * cos(b * 2.0))]), [0.0012, 0.0008], 4)
			5:
				k.put(Winter._light(k), Transform3D(Basis.IDENTITY, at))
			6:      # letters
				for b in 7:
					k.bx("page.a", 0.72 + 0.012 * sin(b * 2.0), 0.462 + 0.004 * b, 0.16, 0.94 + 0.012 * sin(b * 2.0), 0.4655 + 0.004 * b, 0.40, 0.0)
				k.tube("rope", PackedVector3Array([Vector3(0.70, 0.466, 0.28), Vector3(0.71, 0.492, 0.28), Vector3(0.95, 0.492, 0.28), Vector3(0.96, 0.466, 0.28)]), 0.0022, 5)
			7:
				k.put(Parts.jar(k, 0.17, "cu.#6b5a4a", "cu.#6b5a4a"), Transform3D(Basis.IDENTITY, at))
			8:      # hers is packed. It has been for some time
				k.bx("wo.#6d6455", 0.66, 0.462, 0.12, 1.06, 0.62, 0.46, 0.06)
				k.tube("rope", PackedVector3Array([Vector3(0.645, 0.462, 0.29), Vector3(0.655, 0.60, 0.29), Vector3(0.70, 0.627, 0.29), Vector3(1.02, 0.627, 0.29), Vector3(1.065, 0.60, 0.29), Vector3(1.075, 0.462, 0.29)]), 0.006, 6)
				k.tube("rope", PackedVector3Array([Vector3(0.86, 0.462, 0.105), Vector3(0.86, 0.60, 0.115), Vector3(0.86, 0.628, 0.17), Vector3(0.86, 0.628, 0.41), Vector3(0.86, 0.60, 0.465), Vector3(0.86, 0.462, 0.475)]), 0.006, 6)
			9:      # nothing
				pass
		k.put(Homes._shoes(k, i % 3), Transform3D(Basis(Vector3.UP, PI + 0.4 * sin(i * 1.9)).scaled(Vector3.ONE * 0.86), Vector3(-0.30, 0.0, 2.24)))
		k.pop()
		z.thing({"id": "harem.school.bed.%d" % (i + 1), "p": Vector3(x - 1.0, 0.6, w), "kind": "sit", "reach": 1.8})
	# where they play: along the other side, one behind the other
	for i in 8:
		var w: float = [-9.9, -8.0, -6.1, -4.2, 4.2, 6.1, 8.0, 9.9][i]
		var x := 10.4 + side(w) + 1.45
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, w)))      # (+z to the east; whoever plays sits with her back to the side)
		for s: float in [-1.0, 1.0]:
			k.tube("wal", PackedVector3Array([Vector3(s * 0.30, 0.0, -0.16), Vector3(s * 0.22, 0.44, 0.10)]), 0.014, 7, true)
			k.tube("wal", PackedVector3Array([Vector3(s * 0.30, 0.0, 0.16), Vector3(s * 0.22, 0.44, -0.10)]), 0.014, 7, true)
		k.put(dulcimer(k), Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.44, 0)))
		k.sol_box(-0.46, 0.0, -0.20, 0.46, 0.55, 0.20)
		k.put(Parts.cushion(k, "wo.#3b2a22", 0.60, 0.54, 0.13, "wo.#3b2a22"), Transform3D(Basis.IDENTITY, Vector3(0, 0.0, -0.72)))
		for s: float in [-1.0, 1.0]:      # her two hammers
			k.tube("wal.p", PackedVector3Array([Vector3(s * 0.10, 0.562, -0.10), Vector3(s * 0.05, 0.566, 0.10)]), [0.0030, 0.0046], 6, true)
		k.pop()
		if i % 2:
			z.use(Vector3(x, 0.7, w), "Try the strings", func() -> bool:
				if z.host != null:
					z.host.sound("dulcimer", z.to_global(Vector3(x, 0.7, w)), 0.8)
				return true, {"reach": 1.9, "sub": "somebody is always listening"})
	# her mistress teaches from the end. On the bench behind her stands the one that nobody plays, under its sheet
	k.sb("cu.#1d1b19", 14.40, 0.40, 10.76, 15.60, 0.465, 11.28, 0.006, "")
	for x: float in [14.50, 15.50]:
		k.bx("cu.#1d1b19", x - 0.04, 0.0, 10.80, x + 0.04, 0.41, 11.24, 0.006, "tb")
	k.put(Shed.shroud(k, "school_sheet", [[0.575, 0.36, 0.13, 4.0], [0.570, 0.43, 0.185, 5.0], [0.530, 0.47, 0.215, 5.0], [0.482, 0.52, 0.250, 4.6], [0.472, 0.60, 0.270, 5.0], [0.452, 0.632, 0.292, 5.0], [0.30, 0.645, 0.305, 4.6], [0.0, 0.69, 0.35, 4.0]], {"key": "sheet.a", "seed": 8, "n": 30, "hem": 0.11, "tag": false}), Transform3D(Basis(Vector3.UP, PI), Vector3(15.0, 0.0, 11.02)))
	k.put(Parts.cushion(k, "wo.#3b2a22", 0.84, 0.72, 0.13, "wo.#3b2a22"), Transform3D(Basis.IDENTITY, Vector3(15.0, 0.0, 9.55)))
	for w: float in [-9.0, 9.0]:      # by night two dishes of oil under the bars
		k.put(Vision._lamp(k), Transform3D(Basis.IDENTITY.scaled(Vector3(1.6, 1.6, 1.6)), Vector3(12.9, 3.35, w)))
		k.tube("bron", PackedVector3Array([Vector3(12.9, 3.34, w), Vector3(12.9, H_LAMP + 0.30, w)]), 0.004, 5)
		z.omni(Vector3(12.9, 2.62, w), Color(1.0, 0.84, 0.62), 2.0, 10.0, {"role": "eve", "by": 0.04, "gi": 1.2, "fog": 0.5, "shadow": w < 0.0})
	z.thing({"id": "harem.school.holes", "p": Vector3(19.0, 1.0, -3.4), "kind": "look", "reach": 2.4})
	z.thing({"id": "harem.school.sheet", "p": Vector3(15.0, 0.7, 11.0), "kind": "look", "reach": 3.6})
	z.thing({"id": "harem.school.packed", "p": Vector3(18.6, 0.7, 7.8), "kind": "look", "reach": 2.2})


const H_LAMP := 6.52
