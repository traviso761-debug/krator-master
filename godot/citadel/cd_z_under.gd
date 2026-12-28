extends RefCounted
## THE HOUSEHOLD BELOW (zone "under"; origin (0, -2.5, 193) of the citadel, its floor at 0): where the palace is kept going from. It lies in the old terrace,
## under the Long Passage and what is south of it: dark fitted stone to the height of an arm, lime above it, shallow brick vaults on squat columns
## (cd_old.gd), and no gold anywhere. A room, a thing, and that thing too many times:
##   the long passage    twenty bells, each on a spring under one bay of the Long Passage overhead: down here they know where everybody is up there
##   the winch room      a tread-wheel, and the stone that weighs what the Sultan weighs
##   the servants' hall  one table out of one tree, thirty metres of it, and a hundred and twenty cups (cd_under_rooms.gd)
##   the men's loft      forty beds like a library; the women's: one quilt over forty (the same)
##   the linen cellar    a labyrinth of folded white; the lamp room: a thousand lamps and one flame (cd_under_stores.gd)

const Cd := preload("res://citadel/cd_kit.gd")
const Plan := preload("res://citadel/cd_plan.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Old := preload("res://citadel/cd_old.gd")
const Halls := preload("res://citadel/cd_under_rooms.gd")
const Stores := preload("res://citadel/cd_under_stores.gd")

const W := 2.4                      # half the passage's width
const SP := 3.0
const CR := 4.85
const MID := -27.4
const X0 := -60.0
const LONG := 120.0
const BAYS := 20
const BAY := 6.0
const COOL := Color(0.86, 0.92, 1.0)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_long(z)
	_pipes(z)
	_bells(z)
	_winch(z)
	Halls.build(z)
	Stores.build(z)
	z.set_meta("start", [Vector3(-57.0, 0.05, MID), -90.0])


static func arc(n := 14) -> PackedVector2Array:
	var h := CR - SP
	var R := (W * W + h * h) / (2.0 * h)
	var f := asin(W / R)
	var l := PackedVector2Array()
	for j in n + 1:
		var a := -f + 2.0 * f * j / n
		l.append(v2(sin(a) * R, CR - R + cos(a) * R))
	return l


## the passage's own frame: z along it from its west end, x towards the north
static func run() -> Transform3D:
	return Transform3D(Basis(Vector3(0, 0, -1), Vector3.UP, Vector3(1, 0, 0)), Vector3(X0, 0, MID))


# ------------------------------------------------------------------ the long passage
static func _long(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "under.long")
	var l := arc()
	k.push(run())
	k.rule("brk.w", Cd.up3(l, 0.0), Cd.up3(l, LONG), 1.0)
	var p := k.piece("underrib")
	var c := v2(0, CR - (W * W + (CR - SP) * (CR - SP)) / (2.0 * (CR - SP)))
	var nr := PackedVector3Array()
	for q in l:
		var d := (c - q).normalized()
		nr.append(Vector3(d.x, d.y, 0))
	p.strap("brk.w", Cd.up3(l, 0.0), nr, 0.46, 0.12)
	for s: float in [-1.0, 1.0]:
		p.taper("old.d", Cd.rect2(minf(s * W, s * (W - 0.03)), -0.19, maxf(s * W, s * (W - 0.03)), 0.19), 2.72, Cd.rect2(minf(s * W, s * (W - 0.17)), -0.25, maxf(s * W, s * (W - 0.17)), 0.25), 3.02, {"bot": true, "top": true})
	for j in range(1, BAYS):
		k.put("underrib", Transform3D(Basis.IDENTITY, Vector3(0, 0, BAY * j)))
	for e in 2:      # (the half-moons over its two end walls)
		k.push(Transform3D(Basis(Vector3.UP, PI * e), Vector3(0, 0, LONG * e)))
		var cap := PackedVector2Array(l)
		cap.reverse()
		k.plate("lime.c", cap, 0.0)
		k.pop()
	# a way down the middle of the flags that feet have polished
	for q: Array in [["flag", -W, -0.7], ["flag.w", -0.7, 0.7], ["flag", 0.7, W]]:
		k.rule(str(q[0]), PackedVector3Array([Vector3(q[1], 0, 0), Vector3(q[2], 0, 0)]), PackedVector3Array([Vector3(q[1], 0, LONG), Vector3(q[2], 0, LONG)]), -1.0)
	k.pop()
	k.sol_box(X0 - 1.4, -0.4, MID - W - 0.8, X0 + LONG + 0.4, 0.0, MID + W + 0.4)
	var P: PackedVector2Array = r["poly"]
	var style := {"door": {"s": Old.door({"h": 2.4})}}
	var look := {"e": 1.75, "reach": 10.5, "old": 2.3, "lean": 0.036, "hand": true, "deep": 0.060}
	for j in 4:
		var a := P[j]
		var b := P[(j + 1) % 4]
		var L := a.distance_to(b)
		var ops: Array = Rooms.doors(r, a, b, style)
		var o := look.merged({"seed": 40 + j})
		var at := func(x: float) -> float: return x - X0 if j == 0 else X0 + LONG - x      # (where a spot of the citadel's is along the north wall, or the south one)
		if j == 0:
			for x: float in [-51.0, -27.0, -3.0, 21.0, 45.0]:
				ops.append(Old.lamp(at.call(x)))
			for x: float in [-33.0, -21.0, 15.0]:
				ops.append(_niche(at.call(x)))
			# the stone with fourteen corners, or twelve, or fifteen
			var own := PackedVector2Array()
			for q: Vector2 in [v2(-0.72, -0.42), v2(-0.24, -0.45), v2(-0.22, -0.60), v2(0.34, -0.57), v2(0.35, -0.42), v2(0.74, -0.38), v2(0.72, 0.06), v2(0.56, 0.08), v2(0.58, 0.45), v2(0.12, 0.52), v2(0.10, 0.36), v2(-0.36, 0.39), v2(-0.38, 0.20), v2(-0.70, 0.22)]:
				own.append(q + v2(float(at.call(9.0)), 1.22))
			o["own"] = [own]
		elif j == 2:
			for x: float in [-37.6, -13.2, 9.0, 33.0, 57.0]:
				ops.append(Old.lamp(at.call(x)))
			for x: float in [-57.0, -9.0, 27.0, 51.0]:
				ops.append(_niche(at.call(x)))
		elif j == 1:
			ops.append(Old.slot(L * 0.5, 0.95, 1.3, 1.7, 0.5, 0.35))
		else:
			ops.append(Old.door({"s": L * 0.5, "w": 2.4, "h": 2.25, "deep": 1.2}))
		var fr := Old.wall(z, a, b, r["c"], SP, ops, o)
		if j == 1:
			Old.embrasure(z, fr, ops[ops.size() - 1], 2.35, [COOL, 1.9, 17.0, 1.6])
	Rooms.shade_top(z, P, 5.3)
	for q: Array in [[-57.0, MID + W], [-33.0, MID - W], [27.0, MID + W]]:      # (water, for whoever has run)
		var s := signf(MID - float(q[1]))
		k.put(Parts.jar(k, 0.42, "terrw", "terrw"), Transform3D(Basis.IDENTITY, Vector3(q[0], 1.204, float(q[1]) - s * 0.19)))
	z.thing({"id": "under.stone", "p": Vector3(9.0, 1.25, MID - W + 0.1), "kind": "look"})
	z.thing({"id": "under.walls", "p": Vector3(-9.0, 1.4, MID - W + 0.1), "kind": "look"})
	z.thing({"id": "under.end", "p": Vector3(59.4, 1.7, MID), "kind": "look", "reach": 8.0})


static func _niche(s: float) -> Dictionary:
	return {"s": s, "y": 1.20, "w": 0.52, "h": 0.80, "head": "trap", "orders": [[0.13, -0.065, "old.d"]], "deep": 0.36, "rev": "old.d", "fill": "old.d", "fill_d": 0.36, "pic": false, "shut": true}


## WHAT THE HOUSE DRINKS: three pipes of lead from the tank in the tower, along the north side on brackets; two of them go down to a cock of bronze where
## the lamp room and the kitchens want theirs. Each has a cord round it with as many knots as it is allowed barrels a day
static func _pipes(z: Node3D) -> void:
	var k: Cd = z.k
	var back := MID - W
	var lines := [[0.29, 2.99, 0.050], [0.43, 3.05, 0.040], [0.55, 3.13, 0.030]]
	for q: Array in lines:
		k.tube("rf.pb", PackedVector3Array([Vector3(X0 + 0.02, q[1], back + float(q[0])), Vector3(X0 + LONG - 0.02, q[1], back + float(q[0]))]), q[2], 10)
		var nm := "wiped_%d" % int(float(q[2]) * 1000)
		var p := k.piece(nm, 40.0)
		var a: float = q[2]
		p.lathe("rf.pb", PackedVector2Array([v2(a, -0.10), v2(a * 1.32, -0.05), v2(a * 1.46, 0.0), v2(a * 1.32, 0.05), v2(a, 0.10)]), 12)
		for j in 40:      # (a joint every three metres, wiped with a rag while the lead was soft)
			k.put(nm, Transform3D(Basis(Vector3(0, 0, 1), PI * 0.5), Vector3(X0 + 1.5 + 3.0 * j, q[1], back + float(q[0]))))
	for j in 39:
		var x := X0 + 3.0 + 3.0 * j
		if j % 2 == 1:      # (there a rib springs)
			continue
		k.bx("iron", x - 0.02, 2.895, back - 0.02, x + 0.02, 2.930, back + 0.62, 0.0)
		k.tube("iron", PackedVector3Array([Vector3(x, 2.55, back + 0.01), Vector3(x, 2.90, back + 0.50)]), 0.011, 6)
	for q: Array in [[-37.0, 0, 5], [37.4, 0, 17]]:
		var x: float = q[0]
		var a: Array = lines[int(q[1])]
		k.tube("rf.pb", Cd.bend(PackedVector3Array([Vector3(x, a[1], back + float(a[0])), Vector3(x, 2.60, back + float(a[0])), Vector3(x, 2.42, back + 0.12), Vector3(x, 0.0, back + 0.12)]), 0.10, 5), 0.042, 10)
		k.ball("bron", Vector3(x, 1.18, back + 0.12), 0.070, 14, 1.25)
		k.tube("bron", PackedVector3Array([Vector3(x, 1.18, back + 0.12), Vector3(x, 1.18, back + 0.25)]), 0.014, 8, true)
		k.tube("bron", PackedVector3Array([Vector3(x - 0.09, 1.18, back + 0.25), Vector3(x + 0.09, 1.18, back + 0.25)]), 0.013, 8, true)
		k.tube("rope", PackedVector3Array([Vector3(x + 0.03, 1.11, back + 0.18), Vector3(x + 0.035, 0.62, back + 0.20)]), 0.004, 5)
		for j in int(q[2]):
			k.ball("rope", Vector3(x + 0.032, 1.06 - 0.024 * j - 0.020 * int(j / 5), back + 0.19), 0.0085, 7)
		if int(q[2]) == 5:      # (one more than is allowed, in new string)
			k.ball("wo.#e6dcc2", Vector3(x + 0.033, 0.930, back + 0.191), 0.0062, 7)
			for s: float in [-1.0, 1.0]:
				k.tube("wo.#e6dcc2", PackedVector3Array([Vector3(x + 0.033, 0.930, back + 0.193), Vector3(x + 0.033 + s * 0.012, 0.922, back + 0.198), Vector3(x + 0.033 + s * 0.017, 0.908, back + 0.198)]), 0.0014, 4)
	z.thing({"id": "under.pipes", "p": Vector3(-37.0, 1.2, back + 0.2), "kind": "look"})
	z.hears("rill", Vector3(-37.0, 1.5, back + 0.2), 37.0, {"here": true, "pitch": 0.86})
	z.hears("mill", Vector3(-20.4, 2.0, -12.9), 62.0, {"here": true, "tread": true})      # (the wheel two men walk in, when the chair goes up or down)


## TWENTY BELLS. The Long Passage overhead is laid in twenty bays, and every bay's floor rests on an iron pin that comes through the vault; whoever steps on it
## makes it tremble, and so the spring at its foot, and the bell on that. So somebody who walks up there goes by down here as a wave of small sounds; two who
## stop to talk are a bell that will not be quiet. On the cord beside each hang its knots, one to twenty. One bell is tied up in a rag
static func _bells(z: Node3D) -> void:
	var bells: Array = []
	for j in BAYS:
		var b := Cd.new()
		b.bx("iron", -0.09, -0.012, -0.09, 0.09, 0.03, 0.09, 0.0)
		b.bx("iron", -0.012, -0.17, -0.012, 0.012, 0.0, 0.012, 0.0)
		var pts := PackedVector3Array()
		for i in 40:
			var a := 0.2 + PI * 3.25 * i / 39.0
			var q := 0.014 + 0.0262 * a / PI * 1.15
			pts.append(Vector3(cos(a) * q, -0.17 + sin(a) * q, 0.0))
		b.tube("steel", pts, 0.0055, 6)
		var e := pts[39]
		b.tube("iron", PackedVector3Array([e, e + Vector3(0, -0.05, 0)]), 0.005, 6)
		b.push(Transform3D(Basis.IDENTITY, e + Vector3(0, -0.05, 0)))
		b.lathe("brass", PackedVector2Array([v2(0.0, 0.0), v2(0.018, -0.002), v2(0.036, -0.016), v2(0.044, -0.045), v2(0.050, -0.085), v2(0.066, -0.118), v2(0.080, -0.130), v2(0.083, -0.137), v2(0.076, -0.137), v2(0.046, -0.095), v2(0.036, -0.040), v2(0.0, -0.022)]), 22)
		b.ball("iron", Vector3(0.0, -0.132, 0.0), 0.014, 8)
		if j == 13:
			b.lathe("linen", PackedVector2Array([v2(0.0, 0.012), v2(0.034, 0.006), v2(0.052, -0.018), v2(0.058, -0.050), v2(0.066, -0.090), v2(0.086, -0.125), v2(0.090, -0.150), v2(0.050, -0.172), v2(0.0, -0.178)]), 14)
			b.lathe("rope", PackedVector2Array([v2(0.060, -0.066), v2(0.066, -0.062), v2(0.069, -0.055), v2(0.062, -0.050)]), 14)
		b.pop()
		var n := j + 1
		var y := -0.17
		b.tube("rope", PackedVector3Array([Vector3(-0.035, y, 0.0), Vector3(-0.037, y - 0.10 - 0.030 * n - 0.030 * int(j / 5), 0.0)]), 0.003, 5)
		for i in n:
			b.ball("rope", Vector3(-0.036, y - 0.08 - 0.030 * i - 0.030 * int(i / 5), 0.0), 0.0090, 7)
		var at := Transform3D(Basis(Vector3.UP, PI * 0.5).scaled(Vector3.ONE * 1.55), Vector3(X0 + BAY * (j + 0.5), CR - 0.005, MID))
		var node: Node3D = z.mover("Bell%d" % j, b, at)
		bells.append({"n": node, "b": at.basis, "a": 0.0, "t": float(j) * 1.7, "x": at.origin.x})
	z.thing({"id": "under.bells", "p": Vector3(-3.0, 4.4, MID), "kind": "look", "reach": 7.0})
	z.thing({"id": "under.bells.rag", "p": Vector3(21.0, 4.4, MID), "kind": "look", "reach": 5.0})
	# who is up there: [second, how far along the passage]
	var who := [
		[[4.0, -61.0], [56.0, 2.0], [78.0, 2.0], [126.0, 61.0]],
		[[12.0, 61.0], [60.0, 4.2], [77.0, 4.2], [112.0, -40.0]],
		[[146.0, 61.0], [180.0, -61.0]]]
	var now := [0.0]
	z.tick(func(dt: float) -> void:
		now[0] = fmod(float(now[0]) + dt, 236.0)
		var t: float = now[0]
		for w: Array in who:
			var x := INF
			var on := 0.0
			for i in w.size() - 1:
				var t0: float = w[i][0]
				var t1: float = w[i + 1][0]
				if t >= t0 and t < t1:
					x = lerpf(w[i][1], w[i + 1][1], (t - t0) / (t1 - t0))
					var v := absf(float(w[i + 1][1]) - float(w[i][1])) / (t1 - t0)
					on = 1.0 if v > 0.1 and fmod(t, 0.72 / maxf(v, 0.8)) < dt else (0.34 if v <= 0.1 and fmod(t * 0.83 + sin(t * 1.9), 1.35) < dt else 0.0)
			if on > 0.0:
				var j := int(floorf((x - X0) / BAY))
				if j >= 0 and j < BAYS:
					bells[j]["a"] = maxf(float(bells[j]["a"]), 0.30 * on)
					if z.host != null and j != 13:
						z.host.sound("bell_small", z.to_global(Vector3(bells[j]["x"], CR - 0.4, MID)), 0.10 + 0.25 * on)
		for q: Dictionary in bells:
			q["t"] = float(q["t"]) + dt
			q["a"] = float(q["a"]) * exp(-dt * 2.1)
			(q["n"] as Node3D).basis = (q["b"] as Basis) * Basis(Vector3(0, 0, 1), float(q["a"]) * sin(float(q["t"]) * 34.0)))


# ------------------------------------------------------------------ the winch
## A TREAD-WHEEL as high as the room and, on the other end of its chain, A STONE. The stone has to weigh what the Sultan weighs, litter and all, or the bearers
## in the wheel would be hauling him instead of guiding him; so every new year he is weighed and a ring is put on. There are nineteen. The lamp stands behind the
## wheel, and when it turns the whole room does
static func _winch(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "under.winch")
	var P: PackedVector2Array = r["poly"]
	var H := 6.0
	k.flat("flag", P, 0.0)
	k.sol_floor(P, 0.0)
	for j in 4:
		var a := P[j]
		var b := P[(j + 1) % 4]
		var ops: Array = Rooms.doors(r, a, b, {"door": {"s": Old.door({"h": 2.3})}})
		if j == 1:
			ops.append(Old.lamp(3.0))
		Old.wall(z, a, b, r["c"], H, ops, {"seed": 71 + j, "old": 3.1, "e": 0.75, "reach": 7.5})
	# the ceiling: beams, and three slots in it for the chains
	var slots: Array = [Cd.rect2(-18.55, -14.1, -17.45, -11.9), Cd.rect2(-18.3, -19.1, -17.5, -17.3)]
	for q: PackedVector2Array in Rooms.cut(P, slots):
		k.flat("smok.w", q, H, false)
	for q: PackedVector2Array in slots:
		var m := (q[0] + q[2]) * 0.5
		for i in 4:
			var a := q[i]
			var b := q[(i + 1) % 4]
			var c := (a + b) * 0.5
			k.quad("beam.k", Vector3(a.x, H, a.y), Vector3(b.x, H, b.y), Vector3(b.x, H + 0.7, b.y), Vector3(a.x, H + 0.7, a.y), Vector3(m.x - c.x, 0, m.y - c.y).normalized())
		k.flat("void", q, H + 0.7, false)
	for i in 8:
		var x := -21.45 + 1.13 * i
		for q: Array in ([[-22.0, -9.2]] if absf(x + 18.0) > 0.75 else [[-22.0, -19.3], [-17.1, -14.3], [-11.7, -9.2]]):
			k.bx("beam.k", x - 0.13, H - 0.30, q[0], x + 0.13, H, q[1], 0.012, "t")
	Rooms.shade_top(z, P, H + 0.9)
	# the wheel. Its own frame: z along the axle, which lies at 2.5 m and runs east
	var at := Vector3(-20.45, 2.52, -13.0)
	var w := Cd.new()
	const R := 2.24
	for s: float in [-0.68, 0.68]:
		for j in 24:
			var a0 := TAU * j / 24.0
			var a1 := TAU * (j + 1) / 24.0
			var q0 := v2(cos(a0), sin(a0))
			var q1 := v2(cos(a1), sin(a1))
			for e: Array in [[R - 0.17, R, 0.045]]:
				var i0: Vector2 = q0 * float(e[0])
				var i1: Vector2 = q1 * float(e[0])
				var o0: Vector2 = q0 * float(e[1])
				var o1: Vector2 = q1 * float(e[1])
				var t: float = e[2]
				for f: float in [-1.0, 1.0]:
					w.quad("wal.p", Vector3(i0.x, i0.y, s + f * t), Vector3(o0.x, o0.y, s + f * t), Vector3(o1.x, o1.y, s + f * t), Vector3(i1.x, i1.y, s + f * t), Vector3(0, 0, f))
				w.quad("wal.p", Vector3(o0.x, o0.y, s - t), Vector3(o1.x, o1.y, s - t), Vector3(o1.x, o1.y, s + t), Vector3(o0.x, o0.y, s + t), Vector3(q0.x + q1.x, q0.y + q1.y, 0).normalized())
				w.quad("wal.p", Vector3(i0.x, i0.y, s - t), Vector3(i1.x, i1.y, s - t), Vector3(i1.x, i1.y, s + t), Vector3(i0.x, i0.y, s + t), -Vector3(q0.x + q1.x, q0.y + q1.y, 0).normalized())
		for j in 8:
			w.push(Transform3D(Basis(Vector3(0, 0, 1), TAU * j / 8.0), Vector3(0, 0, s)))
			w.bx("wal.p", 0.14, -0.055, -0.035, R - 0.15, 0.055, 0.035, 0.008)
			w.pop()
		w.lathe_z("iron", Vector3(0, 0, s - 0.05), 0.25, 0.10, 20)
	for j in 40:      # (the boards one treads on, a cleat on each)
		w.push(Transform3D(Basis(Vector3(0, 0, 1), TAU * (j + 0.5) / 40.0), Vector3.ZERO))
		w.bx("beam", R - 0.215, -0.155, -0.64, R - 0.180, 0.155, 0.64, 0.004)
		w.bx("beam", R - 0.245, -0.02, -0.60, R - 0.212, 0.02, 0.60, 0.004)
		w.pop()
	w.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 0, -1.42)))
	w.lathe("beam", PackedVector2Array([v2(0.0, 0.0), v2(0.15, 0.0), v2(0.16, 0.02), v2(0.16, 5.72), v2(0.15, 5.74), v2(0.0, 5.74)]), 10)
	w.lathe("wal.p", PackedVector2Array([v2(0.16, 1.90), v2(0.56, 1.90), v2(0.56, 1.98), v2(0.40, 1.98), v2(0.40, 3.18), v2(0.56, 3.18), v2(0.56, 3.26), v2(0.16, 3.26)]), 24)
	for j in 14:      # (the chain on its drum)
		w.lathe("iron", PackedVector2Array([v2(0.40, 2.01 + 0.081 * j), v2(0.435, 2.02 + 0.081 * j), v2(0.448, 2.045 + 0.081 * j), v2(0.435, 2.07 + 0.081 * j), v2(0.40, 2.08 + 0.081 * j)]), 20)
	w.pop()
	var wheel: Node3D = z.mover("Tread", w, Transform3D(Basis(Vector3.UP, PI * 0.5), at))
	for x: float in [-21.72, -16.45]:      # its two frames
		for s: float in [-1.0, 1.0]:
			k.tube("beam", PackedVector3Array([Vector3(x, 0.0, at.z + s * 1.25), Vector3(x, at.y - 0.10, at.z + s * 0.16)]), 0.085, 6)
		k.bx("beam", x - 0.12, 0.0, at.z - 1.5, x + 0.12, 0.16, at.z + 1.5, 0.012)
		k.bx("beam", x - 0.11, at.y - 0.34, at.z - 0.30, x + 0.11, at.y - 0.13, at.z + 0.30, 0.01)
		k.bx("iron", x - 0.12, at.y - 0.13, at.z - 0.24, x + 0.12, at.y + 0.19, at.z - 0.165, 0.0)
		k.bx("iron", x - 0.12, at.y - 0.13, at.z + 0.165, x + 0.12, at.y + 0.19, at.z + 0.24, 0.0)
		k.sol_box(x - 0.14, 0.0, at.z - 1.4, x + 0.14, 2.4, at.z + 1.4)
	k.sol_box(-21.3, 0.1, at.z - 2.1, -19.6, 4.6, at.z + 2.1)
	for q: float in [-0.44, 0.44]:
		_chain(k, Vector3(-18.0 + q * 0.5, at.y + 0.1, at.z + q), Vector3(-18.0 + q * 0.5, H + 0.7, at.z + q))
	# the stone, and what has been put on it
	var c := Cd.new()
	c.lathe("old.d", PackedVector2Array([v2(0.0, 0.0), v2(0.50, 0.0), v2(0.53, 0.03), v2(0.53, 0.98), v2(0.50, 1.01), v2(0.10, 1.01)]), 40)
	var y := 1.012
	var rng := RandomNumberGenerator.new()
	rng.seed = 280
	for j in 19:
		var h := rng.randf_range(0.032, 0.072)
		var q := 0.515 + rng.randf_range(-0.035, 0.045)
		var key: String = ["iron", "fe", "bron", "rf.pb", "iron", "fe"][rng.randi() % 6] if j < 18 else "brass"
		c.lathe(key, PackedVector2Array([v2(0.12, y), v2(q - 0.008, y), v2(q, y + 0.008), v2(q, y + h - 0.010), v2(q - 0.008, y + h - 0.002), v2(0.12, y + h - 0.002)]), 40)
		y += h
	c.tube("iron", PackedVector3Array([Vector3(0, 0.9, 0), Vector3(0, y + 0.22, 0)]), 0.035, 10, true)
	c.push(Transform3D(Basis.IDENTITY, Vector3(0, y + 0.34, 0)))
	c.tube("iron", _loop(0.12), 0.028, 9)
	c.pop()
	var up := y + 0.44
	_chain(c, Vector3(0, up, 0), Vector3(0, up + 5.6, 0))
	var hang := Vector3(-17.9, 0.62, -18.2)
	var stone: Node3D = z.mover("Weight", c, Transform3D(Basis(Vector3.UP, 0.4), hang))
	k.lathe_at("old.d", v2(hang.x, hang.z), PackedVector2Array([v2(0.90, 0.0), v2(0.90, 0.24), v2(0.86, 0.28), v2(0.70, 0.28), v2(0.66, 0.24), v2(0.66, 0.0)]), 32)
	k.sol_box(hang.x - 0.75, 0.0, hang.z - 0.75, hang.x + 0.75, 2.6, hang.z + 0.75)
	# how much he weighed: a cord for each year, on a rod by the door. Two of them are shorter than the one before
	k.tube("wal.p", PackedVector3Array([Vector3(-16.2, 2.32, -21.86), Vector3(-13.6, 2.32, -21.86)]), 0.022, 10, true)
	var len := 0.62
	for j in 19:
		len += -0.05 if j == 6 or j == 13 else 0.063
		var x := -16.08 + 0.13 * j
		k.tube("rope", PackedVector3Array([Vector3(x, 2.33, -21.83), Vector3(x + 0.004, 2.32 - len, -21.83)]), 0.0065, 6)
		for i in int(len / 0.16):
			k.ball("rope", Vector3(x + 0.002, 2.20 - 0.16 * i, -21.83), 0.013, 8)
	# the winders' stair up to the Room of Robes: its drum (the stair is the Sultan's zone's; this is what one sees of it from here)
	var o := Plan.WINDERS
	const R0 := Plan.WINDERS_R + 0.04
	const R1 := R0 + 0.16
	k.helix("oak", o, 0.09, Plan.WINDERS_R, 0.0, PI * 0.5, TAU / 16.0, 0.18, 26, {"thick": 0.05})
	k.tube("iron", PackedVector3Array([Vector3(o.x, 0, o.y), Vector3(o.x, H, o.y)]), 0.085, 14)
	for j in 20:
		var open := j >= 2 and j <= 7
		var a0 := TAU * j / 20.0
		var a1 := TAU * (j + 1) / 20.0
		var y0 := 2.2 if open else 0.0
		for q: Array in [[R0, -1.0, "pt.oc"], [R1, 1.0, "lime.c"]]:
			var p0 := o + v2(cos(a0), sin(a0)) * float(q[0])
			var p1 := o + v2(cos(a1), sin(a1)) * float(q[0])
			k.quad(str(q[2]), Vector3(p0.x, y0, p0.y), Vector3(p1.x, y0, p1.y), Vector3(p1.x, H, p1.y), Vector3(p0.x, H, p0.y), Vector3(cos((a0 + a1) * 0.5), 0, sin((a0 + a1) * 0.5)) * float(q[1]))
		if open:
			var m := func(a: float, q: float, yy: float) -> Vector3: return Vector3(o.x + cos(a) * q, yy, o.y + sin(a) * q)
			k.quad("lime.c", m.call(a0, R0, 2.2), m.call(a0, R1, 2.2), m.call(a1, R1, 2.2), m.call(a1, R0, 2.2), Vector3.DOWN)
		if j == 1 or j == 8:
			var a := a1 if j == 1 else a0
			var n := Vector3(-sin(a), 0, cos(a)) * (1.0 if j == 1 else -1.0)
			k.quad("lime.c", Vector3(o.x + cos(a) * R0, 0, o.y + sin(a) * R0), Vector3(o.x + cos(a) * R1, 0, o.y + sin(a) * R1), Vector3(o.x + cos(a) * R1, 2.2, o.y + sin(a) * R1), Vector3(o.x + cos(a) * R0, 2.2, o.y + sin(a) * R0), n)
		if not open:
			k.push(Transform3D(Basis(Vector3.UP, -(a0 + a1) * 0.5), Vector3(o.x, 0, o.y)))
			k.sol_box(R0 + 0.01, 0.0, -0.18, R1, H, 0.18)
			k.pop()
	z.omni(Vector3(o.x, 1.9, o.y + 0.35), Old.WARM, 0.25, 2.6, {"nogi": true, "fog": 0.0})
	# its lamp stands behind the wheel
	k.bx("iron", -21.98, 1.98, -13.72, -21.62, 2.00, -13.48, 0.0)
	k.put(Old.flame(k), Transform3D(Basis.IDENTITY, Vector3(-21.74, 2.004, -13.6)))
	z.omni(Vector3(-21.70, 2.13, -13.6), Old.WARM, 6.0, 16.0, {"nogi": true, "shadow": true, "spec": 0.5, "fog": 2.5, "flick": 0.25, "size": 0.015})
	z.probe(Vector3(-17.6, 2.6, -15.6), Vector3(8.6, 6.4, 12.6), {"box": true, "interior": true, "ambc": Color(0.72, 0.62, 0.53), "ambe": 0.13})
	var s := [0.0, 0.0, 0.0]      # (how long still, how fast, how far)
	z.use(Vector3(-19.4, 1.3, -14.6), "Put a shoulder to the wheel", func() -> bool:
		s[0] = 5.0
		if z.host != null:
			z.host.sound("brass_turn", z.to_global(at), 0.7)
		return true, {"reach": 3.2, "sub": "the brake is off by a hand's breadth"})
	z.tick(func(dt: float) -> void:
		s[0] = maxf(0.0, float(s[0]) - dt)
		var want := 0.42 if float(s[0]) > 0.0 else -0.45 * clampf(float(s[2]) * 0.6, 0.0, 1.0)
		s[1] = lerpf(float(s[1]), want, 1.0 - exp(-dt * 1.4))
		s[2] = maxf(0.0, float(s[2]) + float(s[1]) * dt)
		# (seven metres and a half of chain on a drum of 0.42: not quite three turns of the wheel, for which two men walk forty metres; three falls of it at the stone)
		var low: float = 1.0 - (z.host.call("hoist") as Vector3).x if z.host != null and z.host.has_method("hoist") else 0.0
		wheel.basis = Basis(Vector3.UP, PI * 0.5) * Basis(Vector3(0, 0, 1), -float(s[2]) - low * 7.4 / 0.42)
		stone.position.y = hang.y + 0.12 * float(s[2]) + low * 7.4 / 3.0)
	z.thing({"id": "under.wheel", "p": at, "kind": "use", "reach": 4.0})
	z.thing({"id": "under.weight", "p": hang + Vector3(0, 1.3, 0), "kind": "look", "reach": 3.4})
	z.thing({"id": "under.cords", "p": Vector3(-14.9, 1.6, -21.8), "kind": "look"})


static func _loop(r: float) -> PackedVector3Array:
	var l := PackedVector3Array()
	for j in 17:
		l.append(Vector3(cos(TAU * j / 16.0) * r, sin(TAU * j / 16.0) * r, 0.0))
	return l


## a chain between two spots one over the other
static func _chain(k: Cd, a: Vector3, b: Vector3) -> void:
	var nm := "underlink"
	if not k.has_part(nm):
		var p := k.piece(nm, 26.0)
		for j in 2:
			var l := PackedVector3Array()
			for i in 13:
				var q := TAU * i / 12.0
				l.append(Vector3(cos(q) * 0.021, sin(q) * 0.046 + (0.0 if j == 0 else 0.066), 0.0) if j == 0 else Vector3(0.0, sin(q) * 0.046 + 0.066, cos(q) * 0.021))
			p.tube("iron", l, 0.0085, 5)
	var n := int(a.distance_to(b) / 0.132)
	for j in n:
		k.put(nm, Transform3D(Basis.IDENTITY, a + Vector3(0, 0.05 + 0.132 * j, 0)))
