extends RefCounted
## THE STABLE (2026-12-24): *that dome in air* has four feet. The citadel's pack beasts are glyptodonts, each as big as a small house and shaped like one, and at some
## time somebody with a pot of paint over from the Dome saw what everybody afterwards said they had always seen. So there they stand in their stalls, a whole citadel,
## breathing: the water's tower, the Dome in Air (whole on the one side, as from the court, and on the other chalk), a tower of the wall, the shrine with the eyes, the
## gate, THE Dome, the night porch. When the court travels it walks among them, with the walls carried between them on poles, and has not left home *(p)*. One of them
## has never let itself be painted. It walks in the middle, and from the hills it is taken for the mountain. And there is a calf, which does not keep still.
## The house itself is as plain as a barn, for once: white piers, redwood, straw, and a runnel along the stalls that comes from the tank and goes on to the beds outside.
## Behind it the hay lane, and the hay gate, which was cut to fit a cart properly loaded.
## Axes: the guard's own (cd_z_guard.gd).
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Fuel := preload("res://citadel/cd_yard_fuel.gd")
const WARM := Color(1.0, 0.80, 0.54)
const DAY := Color(0.92, 0.96, 1.0)
const EVE := {"role": "eve", "by": 0.0}
const X0 := -21.0
const X1 := 17.0
const D := 18.0                                      # how deep the house is
const H := 8.0
const BAY := 5.4286
const NORTH := 6.2                                   # the two rows of piers
const SOUTH := 11.8
const RUN := 12.95                                   # the runnel's middle
const R := Vector3(1.20, 1.36, 1.52)                 # a beast's shell: half its width, its height over the rim, half its length
const RIM := 0.70                                    # and how high it is carried


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the middle of bay i, 1..7 from the west
static func bay(i: int) -> float:
	return X0 + BAY * (i - 0.5)


static func build(z: Node3D) -> void:
	_house(z)
	_beasts(z)
	_nursery(z)
	_store(z)
	_gear(z)
	_lane(z)
	_gate(z)


# ------------------------------------------------------------------ the house
static func _house(z: Node3D) -> void:
	var k: Cd = z.k
	var P := Cd.rect2(X0, 0.0, X1, D)
	var mid := (X0 + X1) * 0.5
	var op := func(x: float, lit: float) -> Dictionary:
		return {"x": x, "y": 5.15, "w": 1.7, "h": 1.5, "head": "trap", "orders": [[0.14, -0.03, "pt.bk"]], "rev": "pt.wh", "deep": 0.62, "open": true, "sill": "cu.sl", "lamp": [DAY, lit, 13.0, 0.6]}
	var north: Array = []
	for i: int in [1, 3, 4, 5, 7]:
		north.append(op.call(bay(i) - mid, 1.7))
	var south: Array = []
	for i in range(1, 8):
		south.append(op.call(-(bay(i) - mid), 1.1))
	var r := Rooms.dress(z, "guard.stable", {
		"bands": [[0.0, 0.30, "cu.bk", 0.03], [0.30, 1.35, "pt.#c9bfa8"], [1.35, 1.41, "maho", 0.03], [1.41, 99.0, "pt.#efe9dc"]],
		"door": {"o": {"w": 4.0, "h": 5.0, "head": "round", "n": 12, "orders": [[0.24, -0.05, "cal"], [0.06, 0.03, "lq.cr"]], "rev": "pt.wh"}},
		"at": {"guard.hay": {"w": 3.2, "h": 4.15, "head": "hay", "orders": [[0.14, -0.04, "maho"]], "rev": "plank"}}}, {"win": {0: north, 2: south}})
	k.sol_floor(P, 0.0)
	for s: float in [-1.0, 1.0]:      # (a cart's outline is narrow at the foot: what is drawn there is solid)
		k.sol_box(-12.86 + minf(s * 0.96, s * 1.62), 0.0, -1.4, -12.86 + maxf(s * 0.96, s * 1.62), 0.86, 0.05)
	# the floor: cobbles up the middle, slate under the straw
	k.flat("cobb", Cd.rect2(X0, NORTH, X1, SOUTH), 0.0, true)
	k.flat("cu.sl", Cd.rect2(X0, 0.0, X1, NORTH), 0.0, true)
	k.flat("cu.sl", Cd.rect2(X0, SOUTH, X1, RUN - 0.225), 0.0, true)
	k.flat("cu.sl", Cd.rect2(X0, RUN + 0.225, X1, D), 0.0, true)
	for s: float in [-1.0, 1.0]:
		k.bx("cu.gy", X0, -0.16, RUN + minf(s * 0.225, s * 0.38), X1, 0.014, RUN + maxf(s * 0.225, s * 0.38), 0.012, "b")
	k.flat("cu.bk", Cd.rect2(X0, RUN - 0.225, X1, RUN + 0.225), -0.15, true)
	Flow.ribbon(k, "wa.brook", PackedVector2Array([v2(X0 + 0.02, RUN), v2(-8.0, RUN), v2(4.0, RUN), v2(X1 - 0.02, RUN)]), 0.445, [-0.045, -0.05, -0.055, -0.06])
	# where it comes in: a beast's head of old copper; it goes out under a grating
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(X0, 0.92, RUN)))
	k.lathe_z("cu.gy", Vector3(0, 0, 0.0), 0.44, 0.07, 32)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 + 0.25), Vector3(0, 0, 0.05)))
	k.lathe("copr", PackedVector2Array([v2(0.27, 0.0), v2(0.26, 0.16), v2(0.20, 0.34), v2(0.12, 0.42), v2(0.075, 0.40)]), 24)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.ball("copr", Vector3(s * 0.17, 0.17, 0.16), 0.055, 10)
		k.ball("obs", Vector3(s * 0.19, 0.18, 0.19), 0.028, 8)
	k.pop()
	var f := Flow.new()
	f.arc(Vector3(X0 + 0.44, 0.78, RUN), Vector3(0.75, 0.0, 0.0), -0.05, 0.030, 0.045, 8, 12)
	f.build(z, "StableSpout", {"far": 40.0})
	Flow.foam(z, Vector3(X0 + 0.74, -0.03, RUN), 0.19)
	for i in 7:
		k.bx("iron", X1 - 0.34 + 0.05 * i, -0.05, RUN - 0.225, X1 - 0.32 + 0.05 * i, -0.02, RUN + 0.225, 0.0)
	# piers, plates and beams
	for i in range(1, 7):
		for w: float in [NORTH, SOUTH]:
			k.put(_pier(k), Transform3D(Basis.IDENTITY, Vector3(X0 + BAY * i, 0, w)))
			k.sol_box(X0 + BAY * i - 0.36, 0, w - 0.36, X0 + BAY * i + 0.36, 6.4, w + 0.36)
	for w: float in [NORTH, SOUTH]:
		k.bx("beam", X0 - 0.1, 7.08, w - 0.19, X1 + 0.1, 7.50, w + 0.19, 0.03)
		for x: float in [X0, X1]:
			k.bx("cal", x - 0.05 if x < 0.0 else x - 0.34, 6.62, w - 0.26, x + 0.34 if x < 0.0 else x + 0.05, 7.08, w + 0.26, 0.03)
	for i in 28:
		var x := X0 + 38.0 * (i + 0.5) / 28.0
		k.bx("beam", x - 0.11, 7.50, -0.05, x + 0.11, 7.78, D + 0.05, 0.02)
	k.flat("plank", P, 7.78, false)
	Rooms.shade_top(z, P, 8.3)
	# between two stalls a wall one can lean on
	for i in range(1, 7):
		for w in 2:
			var a := 0.0 if w == 0 else SOUTH + 0.34
			var b := NORTH - 0.34 if w == 0 else D
			var x := X0 + BAY * i
			for q: Array in ([[a, b]] if w == 0 else [[a, RUN - 0.38], [RUN + 0.38, b]]):
				k.bx("pt.#ddd3bd", x - 0.13, 0.0, q[0], x + 0.13, 1.36, q[1], 0.0, "tb")
				k.sweep("cal", PackedVector2Array([v2(x, q[0]), v2(x, q[1])]), PackedVector2Array([v2(0.16, 0.0), v2(0.17, 0.06), v2(0.12, 0.13), v2(0.0, 0.155), v2(-0.12, 0.13), v2(-0.17, 0.06), v2(-0.16, 0.0)]), 1.35, {"caps": true})
				k.sol_box(x - 0.15, 0.0, q[0], x + 0.15, 1.5, q[1])
	# the bars: two poles, in iron hooks. Those of the stall whose tenant is out lie on the floor
	for i in range(1, 8):
		_bars(k, bay(i), SOUTH - 0.42, true)
	for i: int in [3, 4, 5, 7]:
		_bars(k, bay(i), NORTH + 0.42, i != 3)
	# lamps of horn, and what the beasts make of the light by day
	for i in 5:
		Sets.hung(z, r, "glass", -14.0 + 7.0 * i, 0.0, 7.08, 2.75, 1.5, 10.0, {"s": 1.25, "glow": "g.amber", "key": "iron", "gi": 1.2, "fog": 0.8})
	for x: float in [-13.0, 1.0, 12.5]:
		z.probe(Vector3(x, 3.6, 9.0), Vector3(14.0 if x > -2.0 else 16.2, 8.4, 18.4), {"interior": true, "box": true})
	z.dust(Vector3(-2.0, 3.0, 9.0), Vector3(34.0, 5.0, 12.0), 260, Color(1.0, 0.92, 0.74), 0.010)
	# the wall one sees from every stall
	Sets.on(z, r, 1, func(_L: float) -> void:
		var l := PackedVector2Array([v2(-8.5, 2.05), v2(8.5, 2.05), v2(8.5, 6.70), v2(-8.5, 6.70)])
		k.plate("pi.progress", l, 0.016, {"pic": true})
		k.mould("maho", PackedVector2Array([v2(-8.5, 2.05), v2(-8.5, 6.70), v2(8.5, 6.70), v2(8.5, 2.05)]), Cd.prof_flat(0.0, 0.12, 0.05, 0.012), true))
	z.thing({"id": "guard.stable.mural", "p": Vector3(X1 - 0.1, 4.2, 9.0), "kind": "read", "reach": 11.0})
	z.thing({"id": "guard.stable.water", "p": Vector3(X0 + 0.5, 0.9, RUN), "kind": "look", "reach": 3.0})


static func _pier(k: Cd) -> String:
	var nm := "stable_pier"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	var sq := func(w: float) -> PackedVector2Array:
		var c := w * 0.80
		return PackedVector2Array([v2(-c, -w), v2(c, -w), v2(w, -c), v2(w, c), v2(c, w), v2(-c, w), v2(-w, c), v2(-w, -c)])
	p.taper("cu.bk", sq.call(0.42), 0.0, sq.call(0.40), 0.34, {"top": true})
	p.taper("pt.#efe9dc", sq.call(0.355), 0.34, sq.call(0.285), 6.25, {})
	p.taper("pt.#a9432c", sq.call(0.362), 1.38, sq.call(0.360), 1.56, {"top": true, "bot": true})
	p.taper("cal", sq.call(0.30), 6.25, sq.call(0.40), 6.46, {"top": true, "bot": true})
	for q: Array in [[0.72, 6.46, 6.62], [1.02, 6.62, 6.80], [1.34, 6.80, 7.08]]:      # the corbels under the plate
		p.bx("beam", -float(q[0]), q[1], -0.17, q[0], q[2], 0.17, 0.05)
	return nm


static func _bars(k: Cd, x: float, w: float, up: bool) -> void:
	var a := BAY * 0.5 - 0.36
	for s: float in [-1.0, 1.0]:
		for y: float in [0.66, 1.16]:
			k.tube("iron", PackedVector3Array([Vector3(x + s * (a + 0.03), y - 0.02, w + (0.10 if w > 9.0 else -0.10)), Vector3(x + s * (a - 0.02), y - 0.09, w), Vector3(x + s * (a - 0.02), y - 0.06, w + (-0.09 if w > 9.0 else 0.09)), Vector3(x + s * (a - 0.02), y + 0.05, w + (-0.10 if w > 9.0 else 0.10))]), 0.016, 6, true)
	for j in 2:
		var y := 0.66 + 0.50 * j
		if up:
			k.tube("maho", PackedVector3Array([Vector3(x - a - 0.10, y, w), Vector3(x, y - 0.012, w), Vector3(x + a + 0.10, y, w)]), 0.055, 10, true)
		else:
			k.tube("maho", PackedVector3Array([Vector3(x - a + 0.10, 0.056, w - 0.42 - 0.22 * j), Vector3(x + a - 0.15, 0.056, w - 0.55 + 0.05 * j)]), 0.055, 10, true)
	if up:
		k.sol_box(x - a, 0.5, w - 0.06, x + a, 1.24, w + 0.06)


# ------------------------------------------------------------------ the beasts
## a point of the shell: a its height 0..PI/2, b round it (PI/2 = over the head)
static func _at(a: float, b: float, g := 0.0) -> Vector3:
	var q := pow(maxf(0.0, cos(a)), 0.62)
	return Vector3(cos(b) * (R.x + g) * q, RIM + (R.y + g) * pow(maxf(0.0, sin(a)), 0.9), sin(b) * (R.z + g) * q)


static func _nn(a: float, b: float) -> Vector3:
	var q := pow(maxf(0.0, cos(a)), 0.62)
	return Vector3(cos(b) * q / R.x, sin(a) / R.y, sin(b) * q / R.z).normalized()


## a frame on the shell to paint in: z out of it, y up it
static func _on(a: float, b: float, g := 0.0) -> Transform3D:
	var n := _nn(a, b)
	var up := (Vector3.UP - n * n.y).normalized() if absf(n.y) < 0.98 else (Vector3(0, 0, -1) - n * -n.z).normalized()
	return Transform3D(Basis(up.cross(n), up, n), _at(a, b, g))


## the shell itself: staves n, rows m, each patch in the stuff key(i, j) gives; tw winds the staves round it
static func _shell(w: Cd, n: int, m: int, tw: float, key: Callable) -> void:
	for j in m:
		for i in n:
			var b := w.buf(str(key.call(i, j)))
			var base := b.v.size()
			var c: Array = [[j, i], [j, i + 1], [j + 1, i + 1], [j + 1, i]]
			for q: Array in c:
				var t := float(q[0]) / m
				var a := t * PI * 0.5 * 0.995
				var th := TAU * float(q[1]) / n + tw * t
				var nn := (w.xf.basis * _nn(a, th)).normalized()
				var tg := (w.xf.basis * Vector3(-sin(th), 0, cos(th))).normalized()
				b.v.append(w.xf * _at(a, th))
				b.n.append(nn)
				b.t.append_array(PackedFloat32Array([tg.x, tg.y, tg.z, 1.0]))
				b.u.append(v2(float(q[1]) / n * 8.6, t * 2.2))
			for tri: Array in [[0, 1, 2], [0, 2, 3]]:
				var f := (b.v[base + tri[1]] - b.v[base + tri[0]]).cross(b.v[base + tri[2]] - b.v[base + tri[0]])
				if f.length() < 1e-9:
					continue
				if f.dot(b.n[base]) < 0.0:
					b.i.append_array(PackedInt32Array([base + tri[0], base + tri[1], base + tri[2]]))
				else:
					b.i.append_array(PackedInt32Array([base + tri[0], base + tri[2], base + tri[1]]))


static func _scute(w: Cd, key: String) -> String:
	var nm := "scute_" + key
	if w.has_part(nm):
		return nm
	var p := w.piece(nm, 26.0)
	p.lathe(key, PackedVector2Array([v2(0.132, -0.030), v2(0.126, 0.012), v2(0.100, 0.028), v2(0.074, 0.020), v2(0.052, 0.022), v2(0.030, 0.052), v2(0.0, 0.060)]), 8)
	return nm


## its plates, row on row: key(b, a) gives each its stuff ("" = none there)
static func _scutes(w: Cd, key: Callable, s := 1.0) -> void:
	for lv in 9:
		var a := (lv + 0.55) / 9.4 * PI * 0.5
		var n := maxi(5, roundi(30.0 * pow(cos(a), 0.62)))
		for i in n:
			var b := TAU * (i + 0.5 * (lv % 2)) / n
			var q := str(key.call(b, a))
			if q == "":
				continue
			var fr := _on(a, b)
			w.put(_scute(w, q), Transform3D(Basis(fr.basis.x, fr.basis.z, -fr.basis.y).scaled_local(Vector3.ONE * s * (1.0 - 0.10 * float(lv) / 9.0)), fr.origin))


## what carries it: legs, belly, tail, the fringe of bosses round the rim. down: it is lying
static func _body(w: Cd, trim: String, skin: String, down: bool, bow: String) -> void:
	for i in 44:
		var b := TAU * (i + 0.5) / 44.0
		w.ball(trim, _at(0.0, b, 0.012) + Vector3(0, -0.01, 0), 0.098, 8, 0.86)
	var rim := PackedVector2Array()
	for i in 32:
		rim.append(v2(cos(TAU * i / 32.0) * R.x * 0.985, sin(TAU * i / 32.0) * R.z * 0.985))
	w.flat(skin, rim, RIM - 0.03, false)
	w.push(Transform3D(Basis.from_scale(Vector3(R.x * 0.86, 0.34 if not down else 0.55, R.z * 0.90)), Vector3(0, RIM, 0)))
	w.lathe(skin, PackedVector2Array([v2(0.0, -1.0), v2(0.40, -0.92), v2(0.72, -0.69), v2(0.94, -0.34), v2(1.0, 0.0)]), 26)
	w.pop()
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			var c := Vector3(sx * 0.66, 0, sz * 0.86)
			if down:
				c = Vector3(sx * 0.80, -0.0, sz * 1.10 + 0.14)
				w.push(Transform3D(Basis.from_scale(Vector3(1.0, 0.62, 1.55)), c))
				w.ball(skin, Vector3(0, 0.22, 0), 0.24, 14, 1.0)
				w.pop()
			else:
				Parts.turn(w, skin, [[0.0, 0.0], [0.255, 0.0], [0.275, 0.07], [0.215, 0.22], [0.225, 0.44], [0.31, 0.80]], 16, c)
			for t in 3:
				w.push(Transform3D(Basis.from_scale(Vector3(0.80, 0.70, 1.15)), c + Vector3((t - 1) * 0.145, 0.06, 0.24 if not down else 0.40)))
				w.ball("cal.o", Vector3.ZERO, 0.085, 9)
				w.pop()
	# the tail, in rings, and a ribbon round it: they will tie one to anything
	for j in 8:
		var t := j / 7.0
		var c := Vector3(0.10 * sin(t * 2.4), RIM + 0.10 - (0.46 if not down else 0.55) * t * t, -R.z - 0.02 - 0.98 * t)
		w.push(Transform3D(Basis(Vector3.RIGHT, -PI * 0.5 - 0.55 * t), c))
		var r := lerpf(0.30, 0.105, t)
		w.lathe("glyp", PackedVector2Array([v2(r * 0.72, -0.09), v2(r, -0.05), v2(r, 0.05), v2(r * 0.80, 0.10), v2(0.0, 0.11)]), 14)
		w.pop()
	if bow != "":
		var q := Vector3(0.075, RIM - 0.12, -R.z - 0.72)
		var ring := PackedVector3Array()
		for i in 17:
			ring.append(q + Vector3(cos(TAU * i / 16.0) * 0.185, sin(TAU * i / 16.0) * 0.185, 0.02 * sin(TAU * i / 16.0)))
		w.tube(bow, ring, 0.020, 6)
		for s: float in [-1.0, 1.0]:
			var loop := PackedVector3Array()
			for i in 11:
				var t := i / 10.0
				loop.append(q + Vector3(s * 0.17 * sin(t * PI), 0.19 + 0.085 * sin(t * TAU) * 0.8 + 0.04 * sin(t * PI), 0.0))
			w.tube(bow, loop, [0.012, 0.020, 0.026, 0.030, 0.031, 0.031, 0.030, 0.027, 0.022, 0.017, 0.012], 6, true)
			w.tube(bow, PackedVector3Array([q + Vector3(0, 0.19, 0.01), q + Vector3(s * 0.10, 0.06, 0.05), q + Vector3(s * 0.16, -0.10, 0.03)]), [0.014, 0.022, 0.024], 6, true)


## the head, from the neck (the origin) forward along +z; asleep or not
static func _head(w: Cd, skin: String, trim: String, collar: String, asleep: bool) -> void:
	var rows: Array = []
	for j in 11:
		var t := j / 10.0
		var hw: float = [0.33, 0.365, 0.385, 0.385, 0.37, 0.345, 0.32, 0.30, 0.275, 0.215, 0.0][j]
		var hh: float = [0.34, 0.385, 0.41, 0.405, 0.385, 0.35, 0.315, 0.285, 0.25, 0.185, 0.0][j]
		var row := PackedVector3Array()
		for i in 25:
			var b := TAU * i / 24.0
			row.append(Vector3(cos(b) * hw, sin(b) * hh * (1.0 if sin(b) > 0.0 else 1.10) - 0.06 * t, 0.96 * t - 0.12))
		rows.append(row)
	w.sheet(skin, rows, true, 1.0)
	for s: float in [-1.0, 1.0]:
		var e := Vector3(s * 0.318, 0.115, 0.40)
		w.ball("obs", e, 0.062, 14)
		if not asleep:
			w.ball("pt.wh", e + Vector3(s * 0.044, 0.030, 0.034), 0.0105, 6)
		w.push(Transform3D(Basis(Vector3.UP, s * 1.15) * Basis(Vector3.RIGHT, 0.95 if asleep else -0.10), e))      # the lid, with lashes on it
		w.lathe(skin, PackedVector2Array([v2(0.078, 0.0), v2(0.072, 0.034), v2(0.050, 0.062), v2(0.0, 0.080)]), 14)
		for i in 7:
			var a := PI * 0.5 + (i - 3) * 0.24
			w.tube("pt.bk", PackedVector3Array([Vector3(cos(a) * 0.076, 0.004, sin(a) * 0.076), Vector3(cos(a) * 0.112, 0.006, sin(a) * 0.112), Vector3(cos(a) * 0.134, 0.026, sin(a) * 0.134)]), [0.0045, 0.0035, 0.0015], 4)
		w.pop()
		w.push(Transform3D(Basis(Vector3.BACK, -s * 0.55) * Basis(Vector3.RIGHT, -0.35), Vector3(s * 0.30, 0.31, 0.06)))      # an ear
		w.lathe(skin, PackedVector2Array([v2(0.030, -0.03), v2(0.066, 0.05), v2(0.060, 0.13), v2(0.022, 0.195), v2(0.0, 0.20)]), 10)
		w.pop()
		w.ball("obs", Vector3(s * 0.105, -0.035, 0.775), 0.030, 8)
	var lip := PackedVector3Array()
	for i in 13:
		var a := lerpf(-1.15, 1.15, i / 12.0)
		lip.append(Vector3(sin(a) * 0.315, -0.185 - 0.02 * cos(a * 2.0), 0.48 + cos(a) * 0.29))
	w.tube("pt.#3a2b22", lip, 0.009, 5)
	for lv in 5:      # its cap of plates
		var n := 5 - lv if lv > 1 else 5
		for i in n:
			var u := (i - (n - 1) * 0.5)
			w.ball(trim, Vector3(u * 0.135, 0.375 - 0.030 * u * u - 0.032 * lv, -0.02 + 0.128 * lv), 0.076, 8, 0.62)
	if collar != "":
		var ring := PackedVector3Array()
		for i in 33:
			ring.append(Vector3(cos(TAU * i / 32.0) * 0.40, sin(TAU * i / 32.0) * 0.44 - 0.02, -0.01))
		w.tube(collar, ring, 0.040, 8)
		for i in 9:
			var a := PI * 1.5 + (i - 4) * 0.33
			w.ball("gilt", Vector3(cos(a) * 0.445, sin(a) * 0.485 - 0.02, 0.03), 0.047, 10)


## the seven that are domes, by their stalls from the west
static func _paint(w: Cd, kind: int) -> void:
	match kind:
		1:      # the water's tower: hoops of gold on tiles
			_shell(w, 40, 15, 0.0, func(_i: int, j: int) -> String: return "gilt" if j % 3 == 2 else ("pt.#3f97a8" if j % 3 == 0 else "pt.#58adbb"))
			_scutes(w, func(_b: float, a: float) -> String: return "gilt" if fposmod(a * 5.3, 1.0) > 0.62 else "pt.#8fd0d6")
		2:      # the Dome in Air: finished on the one side
			_shell(w, 34, 12, 0.0, func(_i: int, j: int) -> String: return "pt.#9fd0dd" if j < 11 else "gilt")
			for i in 34:
				var b := TAU * i / 34.0
				var line := PackedVector3Array()
				for j in 15:
					line.append(_at(j / 14.0 * PI * 0.5 * 0.97, b, 0.012))
				if cos(b) > 0.05:
					w.tube("gilt", line, 0.030, 7)
				else:
					w.tube("pt.wh", line, 0.006, 4)
			_scutes(w, func(b: float, _a: float) -> String: return "pt.#c9e6ec" if cos(b) > 0.05 else "glyp", 0.62)
		3:      # a tower of the wall, asleep
			_shell(w, 48, 14, 0.0, func(i: int, j: int) -> String: return "pt.wh" if j == 9 else ("pt.#157f86" if j > 9 else ("pt.#a33526" if (i + j) % 2 else "pt.#97301f")))
			_scutes(w, func(_b: float, a: float) -> String: return "" if a > 0.30 and a < 0.86 else ("pt.#1f9aa0" if a > 1.02 else ("pt.wh" if a > 0.90 else "pt.#b34031")))
			for i in 12:
				w.push(_on(0.56, TAU * (i + 0.5) / 12.0, 0.012))
				w.plate("pt.wh", Cd.moved(Cd.outline("trap", 0.36, 0.44, 2), v2(0, -0.22)), 0.0)
				w.plate("pt.bk", Cd.moved(Cd.outline("trap", 0.25, 0.34, 2), v2(0, -0.18)), 0.008)
				w.pop()
			for i in 16:
				var b := TAU * i / 16.0
				w.push(_on(1.30, b, -0.02))
				w.bx("pt.wh", -0.055, -0.03, -0.05, 0.055, 0.05, 0.16, 0.008)
				w.pop()
		4:      # the shrine that looks at one
			_shell(w, 40, 14, 0.0, func(_i: int, j: int) -> String: return "pt.cr" if j == 1 else ("gilt.2" if j >= 9 and j < 11 else ("gilt" if j == 13 else "pt.wh")))
			_scutes(w, func(b: float, a: float) -> String: return "" if a > 0.30 and a < 0.96 and absf(angle_difference(b, PI * 0.5)) < 0.95 else ("gilt" if a > 0.98 else "pt.#efe8dc"))
			for s: float in [-1.0, 1.0]:
				w.push(_on(0.60, PI * 0.5 - s * 0.40, 0.035))
				_painted_eye(w, s, 0.80, "pt.bl")
				w.pop()
			var nose := PackedVector3Array()
			for i in 9:
				var t := i / 8.0
				var fr := _on(lerpf(0.62, 0.34, t), PI * 0.5 + 0.09 * sin(t * TAU), 0.03)
				nose.append(fr.origin)
			w.tube("pt.bk", nose, 0.016, 6, true)
			for j in 13:      # and thirteen rings to its spire
				var y := RIM + R.y + 0.03 + 0.045 * j
				w.lathe("gilt", PackedVector2Array([v2(0.0, y - 0.004), v2(0.20 - 0.012 * j, y), v2(0.205 - 0.012 * j, y + 0.022), v2(0.0, y + 0.03)]), 20)
		5:      # the gate: its own head comes out of the mouth
			_shell(w, 40, 12, 0.0, func(_i: int, j: int) -> String: return "pt.wh" if j == 10 else ("gilt" if j == 11 else "pt.#a33526"))
			_scutes(w, func(b: float, a: float) -> String: return "" if absf(angle_difference(b, PI * 0.5)) < 1.05 and a < 1.05 else ("pt.wh" if a > 1.25 else "pt.#b8483a"))
			w.push(Transform3D(Basis.IDENTITY, Vector3(0, RIM + 0.16, R.z + 0.10)))      # the mouth: a black dish with a gilt lip and a row of teeth
			w.push(Transform3D(Basis(Vector3.RIGHT, -0.38), Vector3.ZERO))
			w.lathe_z("pt.bk", Vector3(0, 0, -0.20), 0.66, 0.10, 40)
			var ring := PackedVector3Array()
			for i in 41:
				ring.append(Vector3(cos(TAU * i / 40.0) * 0.67, sin(TAU * i / 40.0) * 0.67, -0.10))
			w.tube("gilt", ring, 0.052, 8)
			for i in 9:
				var a := PI * 0.5 + (i - 4) * 0.27
				w.push(Transform3D(Basis(Vector3.BACK, a - PI * 0.5), Vector3(cos(a) * 0.65, sin(a) * 0.65, -0.075)))
				w.plate("cal", PackedVector2Array([v2(-0.075, 0.02), v2(0.075, 0.02), v2(0.030, -0.17), v2(-0.030, -0.17)]), 0.0)
				w.pop()
			w.pop()
			w.pop()
			for s: float in [-1.0, 1.0]:
				w.push(_on(0.80, PI * 0.5 - s * 0.56, 0.05))
				_painted_eye(w, s, 0.92, "gilt")
				w.pop()
		6:      # THE Dome
			_shell(w, 48, 16, 1.25, func(i: int, j: int) -> String: return "gilt" if j == 15 else ("pt.wh" if (i / 3) % 2 else "pt.#17161a"))
			_scutes(w, func(b: float, a: float) -> String:
				var t := a / (PI * 0.5 * 0.995)
				return "gilt" if t > 0.90 else ("pt.#fbf7ee" if posmod(floori((b - 1.25 * t) / TAU * 16.0), 2) else "pt.#26242a"), 0.72)
		7:      # the porch where it is always night
			_shell(w, 40, 12, 0.0, func(_i: int, _j: int) -> String: return "pt.#18204c")
			_scutes(w, func(b: float, a: float) -> String: return ["pt.#27336e", "gilt", "pt.#27336e", "pt.wh", "pt.#27336e"][absi(roundi(b * 11.0 + a * 17.0)) % 5], 0.86)
			for i in 26:
				w.push(_on(0.20 + 0.18 * float((i * 7) % 7), i * 2.399, 0.030))
				_star(w, "gilt.2" if i % 3 else "pt.wh", 0.075 + 0.05 * float(i % 3))
				w.pop()
			w.push(_on(0.66, PI * 0.5 - 0.50, 0.030))
			var moon := PackedVector2Array()
			for i in 17:
				moon.append(v2(cos(PI * 0.5 + PI * i / 16.0), sin(PI * 0.5 + PI * i / 16.0)) * 0.24)
			for i in range(15, 0, -1):
				moon.append(v2(cos(PI * 0.5 + PI * i / 16.0) * 0.14 + 0.0, sin(PI * 0.5 + PI * i / 16.0) * 0.24))
			w.plate("gilt", moon, 0.0)
			w.pop()


static func _painted_eye(w: Cd, s: float, q: float, iris: String) -> void:
	w.push(Transform3D(Basis(Vector3.BACK, s * 0.10).scaled(Vector3(q, q, q)), Vector3.ZERO))
	var lid := func(a: float, b: float) -> PackedVector2Array:
		var l := PackedVector2Array()
		for i in 13:
			var t := i / 12.0
			l.append(v2(lerpf(-a, a, t), b * pow(sin(t * PI), 0.8)))
		for i in range(11, 0, -1):
			var t := i / 12.0
			l.append(v2(lerpf(-a, a, t), -b * 0.62 * pow(sin(t * PI), 0.8)))
		return l
	w.plate("pt.bk", lid.call(0.40, 0.200), 0.0)
	w.plate("pt.wh", lid.call(0.355, 0.160), 0.010)
	w.lathe_z(iris, Vector3(0, 0.022, 0.012), 0.118, 0.008, 24)
	w.lathe_z("pt.bk", Vector3(0, 0.022, 0.020), 0.055, 0.006, 18)
	w.lathe_z("pt.wh", Vector3(0.030, 0.052, 0.026), 0.017, 0.004, 10)
	var brow := PackedVector3Array()
	for i in 9:
		var t := i / 8.0
		brow.append(Vector3(lerpf(-0.42, 0.42, t) , 0.215 + 0.115 * sin(t * PI) + 0.03 * t * s, 0.004))
	w.tube("pt.bk", brow, [0.008, 0.018, 0.024, 0.026, 0.026, 0.024, 0.020, 0.014, 0.006], 6, true)
	w.pop()


static func _star(w: Cd, key: String, r: float) -> void:
	var l := PackedVector2Array()
	for i in 10:
		var a := PI * 0.5 + TAU * i / 10.0
		l.append(v2(cos(a), sin(a)) * r * (1.0 if i % 2 == 0 else 0.42))
	w.plate(key, l, 0.0)


static func _beasts(z: Node3D) -> void:
	var k: Cd = z.k
	var list: Array = []      # [body, head, phase, does it drink, asleep]
	var skins: Array = ["hide", "hide.#7d6a58", "hide.#93795f"]
	for i in range(1, 8):
		var asleep := i == 3
		var at := Vector3(bay(i) + 0.22 * sin(i * 2.7), -0.40 if asleep else 0.0, 15.42)
		var fr := Transform3D(Basis(Vector3.UP, PI + 0.10 * sin(i * 1.9)), at)
		var w := Cd.new()
		var trim: String = ["", "gilt", "gilt", "pt.wh", "gilt", "gilt", "pt.wh", "gilt"][i]
		_paint(w, i)
		_body(w, trim, skins[i % 3], asleep, ["", "sk.pk", "sk.nv", "sk.wh", "sk.pk", "sk.nv", "sk.pk", "sk.nv"][i])
		var body: Node3D = z.mover("Dome%d" % i, w, fr)
		var h := Cd.new()
		_head(h, skins[i % 3], "glyp" if i % 2 else "cal.o", ["", "le.tq", "le.bl", "le.cr", "le.go", "le.cr", "le.bk", "le.nv"][i], asleep)
		var neck := Vector3(0, RIM + 0.10, R.z - 0.02)
		var head: Node3D = z.mover("Head%d" % i, h, fr * Transform3D(Basis.IDENTITY, neck))
		list.append([body, head, i * 1.37, not asleep, asleep, fr, neck])
		k.sol_box(at.x - R.x, 0.0, at.z - R.z, at.x + R.x, 2.0, at.z + R.z)
		k.put(_straw(k, i % 3), Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(bay(i), 0.004, 15.7)))
		z.thing({"id": "guard.stable.dome%d" % i, "p": Vector3(at.x, 1.7, at.z - 0.7), "kind": "look", "reach": 5.0})
	# and one that nobody has painted: bigger, older, with moss on it, and a flag that some child has got up there
	var at4 := Vector3(bay(4) + 0.1, 0.0, 2.62)
	var big := Transform3D(Basis(Vector3.UP, -0.10).scaled(Vector3(1.12, 1.15, 1.10)), at4)
	var m := Cd.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	_shell(m, 40, 12, 0.0, func(_i: int, _j: int) -> String: return "glyp")
	_scutes(m, func(_b: float, a: float) -> String: return "moss" if rng.randf() < 0.75 * smoothstep(0.7, 1.35, a) else ("glyp" if rng.randf() > 0.12 else "cal.o"), 1.06)
	_body(m, "glyp", "hide.#6f6254", false, "")
	for i in 34:
		var fr := _on(rng.randf_range(0.95, 1.5), rng.randf() * TAU, 0.0)
		m.push(fr * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		m.lathe("moss", PackedVector2Array([v2(rng.randf_range(0.09, 0.20), -0.02), v2(0.07, 0.05), v2(0.0, 0.065)]), 9)
		m.pop()
	m.push(Transform3D(Basis(Vector3.BACK, 0.14), Vector3(-0.2, RIM + R.y - 0.03, 0.3)))
	m.tube("wood", PackedVector3Array([Vector3.ZERO, Vector3(0, 0.62, 0)]), 0.010, 6)
	m.quad("sk.cr", Vector3(0, 0.60, 0.003), Vector3(0.30, 0.52, 0.003), Vector3(0.30, 0.50, 0.003), Vector3(0, 0.38, 0.003), Vector3(0, 0, 1))
	m.quad("sk.cr", Vector3(0, 0.60, -0.003), Vector3(0.30, 0.52, -0.003), Vector3(0.30, 0.50, -0.003), Vector3(0, 0.38, -0.003), Vector3(0, 0, -1))
	m.pop()
	var mh := Cd.new()
	_head(mh, "hide.#6f6254", "glyp", "", false)
	list.append([z.mover("Mountain", m, big), z.mover("MountainHead", mh, big * Transform3D(Basis.IDENTITY, Vector3(0, RIM + 0.06, R.z - 0.02))), 4.0, false, false, big, Vector3(0, RIM + 0.06, R.z - 0.02)])
	k.sol_box(at4.x - 1.35, 0.0, at4.z - 1.7, at4.x + 1.35, 2.2, at4.z + 1.7)
	k.put(_straw(k, 0), Transform3D(Basis(Vector3.UP, 0.4), Vector3(bay(4), 0.004, 2.7)))
	_trough(k, Vector3(bay(4) - 1.7, 0, 5.2))
	z.thing({"id": "guard.stable.mountain", "p": Vector3(at4.x, 1.9, at4.z + 0.8), "kind": "look", "reach": 5.0})
	z.set_meta("beasts", list)
	var t := [0.0]
	z.tick(func(dt: float) -> void:
		t[0] = float(t[0]) + dt
		var now := float(t[0])
		for q: Array in list:
			var br := sin(now * (0.55 if q[4] else 0.80) + float(q[2]))
			var fr: Transform3D = q[5]
			(q[0] as Node3D).transform = fr * Transform3D(Basis.from_scale(Vector3(1.0 + 0.006 * br, 1.0 + 0.012 * br, 1.0)), Vector3.ZERO)
			var nod := 0.05 * sin(now * 0.37 + float(q[2]) * 2.0)
			var look := 0.16 * sin(now * 0.21 + float(q[2]) * 3.1) * smoothstep(-0.2, 0.5, sin(now * 0.11 + float(q[2])))
			if q[4]:
				nod = 0.34 + 0.012 * br
				look = 0.0
			elif q[3]:      # it goes down to the water, stays a while, and thinks about it
				nod += 0.80 * smoothstep(0.55, 0.80, sin(now * 0.13 + float(q[2]) * 1.9))
			(q[1] as Node3D).transform = fr * Transform3D(Basis(Vector3.UP, look) * Basis(Vector3.RIGHT, nod), (q[6] as Vector3) + Vector3(0, 0.008 * br, 0)))


## a bed of straw, 4.4 by 4.6, thicker where nobody lies
static func _straw(k: Cd, j: int) -> String:
	var nm := "straw_bed_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	var n := 40
	var rows: Array = []
	for i in 9:
		var t := i / 8.0
		var row := PackedVector3Array()
		for q in n + 1:
			var a := TAU * (q % n) / n
			var e := 1.0 + 0.07 * sin(a * 5.0 + j) + 0.05 * sin(a * 11.0 + j * 2.0) + 0.03 * sin(a * 23.0)
			row.append(Vector3(cos(a) * 2.15 * t * e, (0.075 + 0.05 * sin(a * 3.0 + j + t * 5.0)) * pow(maxf(0.0, 1.0 - pow(t, 5.0)), 0.5) * lerpf(0.4, 1.0, t), sin(a) * 1.95 * t * e))
		rows.append(row)
	p.sheet("hay", rows, true, 1.0)
	for i in 46:
		var a := i * 2.399
		var d := 2.1 * sqrt((i + 0.5) / 46.0) + 0.12
		p.put_flat(_wisp(k, i % 3), Transform3D(Basis(Vector3.UP, i * 1.9), Vector3(cos(a) * d, 0.05 * (1.0 - d / 2.6), sin(a) * d * 0.92)), k)
	return nm


static func _wisp(k: Cd, j: int) -> String:
	var nm := "wisp_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 22.0)
	var rng := RandomNumberGenerator.new()
	rng.seed = 60 + j
	for i in 9:
		var a := rng.randf() * TAU
		var l := rng.randf_range(0.07, 0.17)
		var c := Vector3(rng.randf_range(-0.06, 0.06), rng.randf_range(0.004, 0.022), rng.randf_range(-0.06, 0.06))
		var d := Vector3(cos(a), rng.randf_range(-0.06, 0.12), sin(a)) * l
		var s := Vector3(-sin(a), 0, cos(a)) * 0.0035
		p.quad("hay", c - d - s, c + d - s, c + d + s, c - d + s, Vector3.UP)
	return nm


static func _trough(k: Cd, at: Vector3) -> void:
	k.push(Transform3D(Basis.IDENTITY, at))
	k.taper("cu.gy", Cd.rect2(-0.62, -0.30, 0.62, 0.30), 0.0, Cd.rect2(-0.68, -0.36, 0.68, 0.36), 0.44, {})
	k.band("cu.gy", Cd.rect2(-0.68, -0.36, 0.68, 0.36), Cd.rect2(-0.56, -0.24, 0.56, 0.24), 0.44, true)
	k.taper("cu.gy", Cd.rect2(-0.50, -0.18, 0.50, 0.18), 0.12, Cd.rect2(-0.56, -0.24, 0.56, 0.24), 0.44, {"in": true})
	k.flat("wa.tarn", Cd.rect2(-0.545, -0.225, 0.545, 0.225), 0.36, true)
	k.sol_box(-0.68, 0, -0.36, 0.68, 0.44, 0.36)
	k.pop()


# ------------------------------------------------------------------ the calf
static func _nursery(z: Node3D) -> void:
	var k: Cd = z.k
	var c := Vector3(bay(5) - 0.35, 0.0, 3.0)
	var s := 0.50
	var w := Cd.new()
	w.push(Transform3D(Basis.from_scale(Vector3.ONE * s), Vector3.ZERO))
	# three staves of it are done. For the rest there is chalk; it does not hold still for chalk either
	var done := func(b: float, a: float) -> String:
		var t := a / (PI * 0.5)
		var q := posmod(floori((b - 1.0 * t + 0.10 * sin(a * 9.0)) / TAU * 12.0), 12)
		return ["pt.pk", "pt.wh", "pt.pk", "pt.wh"][q] if q < 4 and not (q == 3 and t < 0.45) else "glyp"
	_shell(w, 36, 12, 1.0, func(i: int, j: int) -> String: return str(done.call(TAU * (i + 0.5) / 36.0 + 1.0 * (j + 0.5) / 12.0, (j + 0.5) / 12.0 * PI * 0.5)))
	_scutes(w, done)
	for i in range(4, 12):
		var line := PackedVector3Array()
		for j in 17:
			var t := j / 16.0 * 0.96
			line.append(_at(t * PI * 0.5, TAU * i / 12.0 + 1.0 * t + 0.045 * sin(t * 13.0 + i * 2.0) * (1.0 - t), 0.062))
		w.tube("pt.wh", line, 0.010, 4)
	_body(w, "glyp", "hide.#a98a6c", false, "sk.pk")
	w.pop()
	var fr := Transform3D(Basis(Vector3.UP, 0.42), c)
	var body: Node3D = z.mover("Calf", w, fr)
	var h := Cd.new()
	h.push(Transform3D(Basis.from_scale(Vector3.ONE * s * 1.12), Vector3.ZERO))
	_head(h, "hide.#a98a6c", "glyp", "sk.cr", false)
	h.pop()
	var neck := Vector3(0, RIM + 0.14, R.z - 0.04) * s
	var head: Node3D = z.mover("CalfHead", h, fr * Transform3D(Basis.IDENTITY, neck))
	k.sol_box(c.x - 0.75, 0, c.z - 0.85, c.x + 0.75, 1.1, c.z + 0.85)
	var t := [0.0]
	z.tick(func(dt: float) -> void:      # it fidgets
		t[0] = float(t[0]) + dt
		var now := float(t[0])
		var fid := smoothstep(0.75, 0.9, sin(now * 0.43)) * sin(now * 9.0)
		var f2 := Transform3D(fr.basis * Basis(Vector3.UP, 0.030 * fid), fr.origin)
		body.transform = f2 * Transform3D(Basis.from_scale(Vector3(1.0, 1.0 + 0.014 * sin(now * 1.7), 1.0)), Vector3.ZERO)
		head.transform = f2 * Transform3D(Basis(Vector3.UP, 0.30 * sin(now * 0.61)) * Basis(Vector3.RIGHT, 0.10 * sin(now * 0.97)), neck))
	k.put(_straw(k, 1), Transform3D(Basis(Vector3.UP, 2.1).scaled(Vector3(0.86, 1.0, 0.86)), Vector3(bay(5) - 0.2, 0.004, 2.9)))
	# what one paints with: pots, brushes, a plank to sit on, a bowl of melon to be spent slowly
	var pots: Array = ["pk", "wh", "cr", "sf", "go", "tq", "bl", "nv"]
	for i in 8:
		var p := Vector3(c.x - 1.62 + 0.27 * (i % 4) - 0.10 * (i / 4), 0.0, c.z + 1.25 + 0.28 * (i / 4))
		k.push(Transform3D(Basis.IDENTITY, p))
		k.lathe("ad.#9a5b38", PackedVector2Array([v2(0.075, 0.0), v2(0.105, 0.05), v2(0.110, 0.12), v2(0.092, 0.16), v2(0.098, 0.17), v2(0.084, 0.168), v2(0.080, 0.12)]), 18)
		k.lathe("pt." + str(pots[i]), PackedVector2Array([v2(0.084, 0.142), v2(0.0, 0.145)]), 16)
		if i % 3 == 0:
			k.tube("wood", PackedVector3Array([Vector3(0.02, 0.10, 0.01), Vector3(0.11, 0.36, 0.05)]), 0.007, 6, true)
			k.tube("pt." + str(pots[i]), PackedVector3Array([Vector3(0.095, 0.325, 0.045), Vector3(0.118, 0.395, 0.055)]), [0.011, 0.002], 6)
		for q in 3:      # (some of it is on the floor)
			k.lathe_at("pt." + str(pots[(i + q) % 8]), v2(0.17 * sin(i * 2.0 + q * 2.1), 0.16 * cos(i * 1.3 + q * 1.7)), PackedVector2Array([v2(0.018 + 0.016 * float((i + q) % 3), 0.0025), v2(0.0, 0.003)]), 10)
		k.pop()
	for s2: float in [-1.0, 1.0]:
		k.sb("plank", c.x + 1.55 + s2 * 0.62 - 0.03, 0.0, c.z - 0.75, c.x + 1.55 + s2 * 0.62 + 0.03, 0.42, c.z - 0.45, 0.004)
	k.sb("plank", c.x + 0.72, 0.42, c.z - 0.76, c.x + 2.38, 0.46, c.z - 0.44, 0.005)
	k.put(Parts.dish(k, "melon", 0.20), Transform3D(Basis.IDENTITY, Vector3(c.x + 0.75, 0.01, c.z + 1.55)))
	k.put(Shed.bucket(k, "copp"), Transform3D(Basis.IDENTITY, Vector3(c.x + 1.3, 0, c.z + 1.4)))
	# the drawing it is being done from: a dome from above, its staves numbered in pips
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x + 0.2, 2.35, 0.03)))
	k.bx("pp.wh", -0.72, -0.62, 0.0, 0.72, 0.62, 0.006, 0.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.02, 0.008)))
	for i in 12:
		var l := PackedVector2Array()
		for q in 9:
			var u := q / 8.0
			l.append(v2(cos(TAU * i / 12.0 + 1.0 * u), sin(TAU * i / 12.0 + 1.0 * u)) * 0.50 * (1.0 - u * 0.94))
		for q in range(8, -1, -1):
			var u := q / 8.0
			l.append(v2(cos(TAU * (i + 1) / 12.0 + 1.0 * u), sin(TAU * (i + 1) / 12.0 + 1.0 * u)) * 0.50 * (1.0 - u * 0.94))
		k.plate("pt.pk" if i % 2 == 0 else "pt.#fdf8ee", l, 0.0)
	k.pop()
	for i in 12:
		var a := TAU * (i + 0.5) / 12.0
		for q in 1 + i % 3:
			k.lathe_z("pt.bk", Vector3(cos(a) * 0.55 + 0.024 * q, 0.02 + sin(a) * 0.55, 0.006), 0.008, 0.002, 7)
	for q: Array in [[-0.66, 0.56], [0.66, 0.56], [-0.66, -0.56], [0.66, -0.56]]:
		k.ball("iron", Vector3(q[0], q[1], 0.008), 0.014, 7)
	k.pop()
	z.thing({"id": "guard.stable.calf", "p": c + Vector3(0, 0.9, 0.3), "kind": "look", "reach": 4.0})
	z.thing({"id": "guard.stable.paint", "p": c + Vector3(-1.3, 0.2, 1.35), "kind": "take", "reach": 2.4})
	z.use(c + Vector3(0.75, 0.3, 1.55), "Give it a piece of melon", func() -> bool:
		z.host.toast("It holds still for exactly as long as the melon lasts.")
		return true, {"reach": 3.6, "sub": "it is being painted"})


# ------------------------------------------------------------------ fodder, and the loft over it
static func _store(z: Node3D) -> void:
	var k: Cd = z.k
	var a := X0
	var b := X0 + BAY - 0.36
	k.sb("plank", a, 3.30, 0.0, b + 0.2, 3.38, NORTH - 0.5, 0.0)
	for i in 6:
		k.bx("beam", a + 0.45 + 0.92 * i, 3.10, 0.0, a + 0.59 + 0.92 * i, 3.30, NORTH - 0.36, 0.01)
	k.bx("beam", a, 2.86, NORTH - 0.62, b + 0.3, 3.10, NORTH - 0.38, 0.02)
	for x: float in [a + 0.2, b]:
		k.sb("beam", x - 0.1, 0.0, NORTH - 0.60, x + 0.1, 2.86, NORTH - 0.40, 0.015)
	var heap: Array = []      # the hay in it
	for j in 12:
		var t := j / 11.0
		var row := PackedVector3Array()
		for i in 19:
			var u := i / 18.0
			var e := pow(maxf(0.0, sin(clampf(t, 0.02, 0.98) * PI)), 0.35) * pow(maxf(0.0, sin(clampf(u, 0.02, 0.98) * PI)), 0.35)
			row.append(Vector3(lerpf(a + 0.05, b + 0.05, u), 3.38 + e * (1.10 + 0.16 * sin(u * 9.0 + j) + 0.12 * cos(j * 1.9)), lerpf(0.05, 4.9, t)))
		heap.append(row)
	k.sheet("hay", heap, false, -1.0)
	for i in 60:
		k.put(_wisp(k, i % 3), Transform3D(Basis(Vector3(sin(i * 1.3), 0.4, cos(i * 2.1)).normalized(), i * 1.1), Vector3(a + 0.3 + 4.6 * fposmod(i * 0.618, 1.0), 3.40 - 0.10 * (i % 2), 5.2 + 0.5 * fposmod(i * 0.37, 1.0))))
	k.put(Craft.ladder(k, 3.9), Transform3D(Basis(Vector3.UP, 0.0), Vector3(b - 0.75, 0.0, NORTH + 0.42)))
	# bins under it: what a citadel eats in a day
	for i in 3:
		var x := a + 0.95 + 1.55 * i
		k.sb("plank", x - 0.66, 0.0, 0.08, x + 0.66, 0.86, 1.10, 0.015)
		k.bx("iron", x - 0.67, 0.30, 0.09, x + 0.67, 0.35, 1.115, 0.004)
		k.push(Transform3D(Basis(Vector3.RIGHT, 1.05), Vector3(x, 0.86, 0.12)))      # (the lids stand against the wall)
		k.bx("plank", -0.68, -0.02, -0.02, 0.68, 0.02, 1.0, 0.008)
		k.pop()
		if i == 0:
			for q in 9:
				k.push(Transform3D(Basis(Vector3(0.3, 1, 0.2).normalized(), q), Vector3(x - 0.42 + 0.42 * (q % 3), 0.80 + 0.05 * (q % 2), 0.32 + 0.27 * (q / 3))))
				k.ball("food.rind", Vector3.ZERO, 0.165, 14, 0.94)
				k.pop()
		else:
			k.flat("food.green" if i == 1 else "food.saff", Cd.rect2(x - 0.62, 0.12, x + 0.62, 1.06), 0.80, true)
			for q in 14:
				k.push(Transform3D(Basis.IDENTITY, Vector3(x - 0.5 + fposmod(q * 0.618, 1.0), 0.80, 0.2 + 0.78 * fposmod(q * 0.37, 1.0))))
				k.lathe("food.green" if i == 1 else "food.saff", PackedVector2Array([v2(0.20, -0.01), v2(0.11, 0.035), v2(0.0, 0.05)]), 10)
				k.pop()
	for i in 5:
		k.put(Shed.sack(k, i % 4), Transform3D(Basis(Vector3.UP, 0.5 * i), Vector3(a + 0.75 + 0.62 * i, 0, 2.45 + 0.3 * (i % 2))))
	k.put(Shed.basket(k, "food.green", 0.34), Transform3D(Basis.IDENTITY, Vector3(b - 1.6, 0, 3.9)))
	for i in 3:
		k.put(_fork(k), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -0.13), Vector3(a + 0.24, 0.0, 3.6 + 0.34 * i)))
	z.omni(Vector3(a + 2.4, 2.6, 3.2), WARM, 0.7, 6.0, {"role": "eve", "by": 0.25, "gi": 1.0, "fog": 0.4})
	z.thing({"id": "guard.stable.loft", "p": Vector3(a + 2.6, 3.8, 5.0), "kind": "look", "reach": 5.0})
	z.thing({"id": "guard.stable.bins", "p": Vector3(a + 2.5, 0.9, 1.1), "kind": "open", "reach": 2.6})


static func _fork(k: Cd) -> String:
	var nm := "hay_fork"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 40.0)
	p.tube("wood", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 1.35, 0.012)]), 0.017, 7, true)
	for i in 3:
		var x := (i - 1) * 0.085
		p.tube("wood", PackedVector3Array([Vector3(0, 1.30, 0.010), Vector3(x * 0.8, 1.46, 0.0), Vector3(x, 1.62, 0.02), Vector3(x * 1.05, 1.80, 0.07)]), [0.014, 0.012, 0.010, 0.005], 6)
	return nm


# ------------------------------------------------------------------ the rest of the citadel: what is carried between the beasts
static func _gear(z: Node3D) -> void:
	var k: Cd = z.k
	var c := bay(7)
	# the walls, rolled on their poles, and one length of them hung up to air
	for i in 6:
		k.push(Transform3D(Basis(Vector3.BACK, -0.10 - 0.02 * (i % 3)), Vector3(c - 2.10 + 0.40 * i, 0.0, 0.46 + 0.10 * (i % 2))))
		k.tube("maho", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 3.15, 0)]), 0.026, 8, true)
		k.lathe("wo.#a33526", PackedVector2Array([v2(0.0, 0.42), v2(0.13, 0.42), v2(0.155, 0.44), v2(0.150, 1.10), v2(0.158, 1.72), v2(0.13, 1.75), v2(0.0, 1.75)]), 20)
		k.lathe("wo.#fbf4e2", PackedVector2Array([v2(0.152, 1.50), v2(0.160, 1.52), v2(0.162, 1.70), v2(0.152, 1.72)]), 20)
		k.ball("gilt", Vector3(0, 3.20, 0), 0.065, 12)
		for y: float in [0.70, 1.32]:
			k.lathe("leath", PackedVector2Array([v2(0.156, y - 0.02), v2(0.166, y - 0.015), v2(0.166, y + 0.015), v2(0.156, y + 0.02)]), 20)
		k.pop()
	k.push(Transform3D(Basis.IDENTITY, Vector3(c - 2.2, 4.55, 0.10)))
	k.tube("maho", PackedVector3Array([Vector3(-0.15, 0.0, 0), Vector3(4.55, 0.0, 0)]), 0.026, 8, true)
	Parts.cloth(k, "wo.#a33526", 4.4, 1.55, 40, 8, func(u: float, v: float) -> Vector3:
		return Vector3(4.4 * u, -0.05 * sin(u * PI) - 1.55 * v, 0.035 * sin(u * 26.0) * (0.3 + v)), true)
	var lay := func(u: float, y: float) -> Vector3: return Vector3(4.4 * u, -0.05 * sin(u * PI) + y, 0.035 * sin(u * 26.0) * (0.3 - y / 1.55) + 0.006)
	var strip := func(key: String, ya: float, yb: float) -> void:
		var A := PackedVector3Array()
		var B := PackedVector3Array()
		for i in 41:
			A.append(lay.call(i / 40.0, ya))
			B.append(lay.call(i / 40.0, yb))
		k.sheet(key, [A, B], false, 1.0)
	strip.call("wo.#fbf4e2", -0.42, -0.31)
	for j in 6:
		strip.call("wo.#6f2018", -0.60 - 0.16 * j, -0.585 - 0.16 * j)
	for i in 11:      # its teeth
		var u := (i + 0.5) / 11.0
		for q: Array in [[0.034, -0.24, -0.10], [0.017, -0.10, -0.02]]:
			var a: Vector3 = lay.call(u - float(q[0]), q[1])
			var b: Vector3 = lay.call(u + float(q[0]), q[1])
			var e: Vector3 = lay.call(u + float(q[0]), q[2])
			var g: Vector3 = lay.call(u - float(q[0]), q[2])
			k.quad("wo.#fbf4e2", a + Vector3(0, 0, 0.004), b + Vector3(0, 0, 0.004), e + Vector3(0, 0, 0.004), g + Vector3(0, 0, 0.004), Vector3(0, 0, 1))
	k.pop()
	# the finials. They go on last, on the morning
	k.sb("maho", c - 0.30, 0.0, 0.05, c + 2.30, 0.10, 0.75, 0.01)
	for y: float in [0.86, 1.72]:
		k.bx("maho", c - 0.30, y, 0.05, c + 2.30, y + 0.05, 0.62, 0.008)
	for x: float in [c - 0.32, c + 2.30]:
		k.bx("maho", x, 0.0, 0.05, x + 0.05, 2.75, 0.64, 0.01)
	k.sol_box(c - 0.32, 0.0, 0.0, c + 2.35, 2.7, 0.75)
	for i in 7:
		var p := Vector3(c + 0.02 + 0.62 * (i % 4), 0.91 if i < 4 else 1.77, 0.34)
		if i == 5:      # (where the shrine's goes: it wears its own)
			k.lathe_at("vt.cr", v2(p.x, p.z), PackedVector2Array([v2(0.13, p.y), v2(0.13, p.y + 0.02), v2(0.0, p.y + 0.02)]), 16)
			continue
		k.put(Parts.finial(k, [0.66, 0.74, 0.58, 0.70, 0.80, 0.6, 0.84][i], "gilt", i % 2 == 0), Transform3D(Basis.IDENTITY, p))
	# collars with their bells, on pegs; shake them and seven heads come up
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X1 - 0.01, 0, 3.1)))
	k.bx("maho", -2.2, 1.78, 0.0, 2.2, 1.88, 0.05, 0.008)
	for i in 6:
		var x := -1.9 + 0.76 * i
		k.tube("maho", PackedVector3Array([Vector3(x, 1.83, 0.04), Vector3(x, 1.86, 0.15)]), 0.014, 6, true)
		var ring := PackedVector3Array()
		for j in 25:
			var a := TAU * j / 24.0
			ring.append(Vector3(x + sin(a) * 0.235, 1.55 + cos(a) * 0.30, 0.085 + 0.02 * cos(a)))
		k.tube(["le.cr", "le.bl", "le.go", "le.tq", "le.vi", "le.gr"][i], ring, 0.030, 7)
		for j in 7:
			var a := PI + (j - 3) * 0.36
			k.ball("gilt", Vector3(x + sin(a) * 0.268, 1.55 + cos(a) * 0.335, 0.105), 0.036, 9)
	k.pop()
	# a saddle cloth or two over the wall, a stool, a brush the size of a cat
	for q: Array in [[X0 + BAY * 6.0, 2.2, "wo.#7b2cbf"], [X0 + BAY * 6.0, 4.0, "wo.#c4182c"]]:
		var rows: Array = []
		for j in 11:
			var a := lerpf(-1.0, 1.0, j / 10.0)
			var row := PackedVector3Array()
			for i in 9:
				row.append(Vector3(float(q[0]) + (0.175 if absf(a) > 0.24 else 0.72 * absf(a)) * signf(a), 1.525 - maxf(0.0, absf(a) - 0.24) * 0.95 - 0.10 * maxf(0.0, absf(a) - 0.1) * float(absf(a) <= 0.24), float(q[1]) + 0.13 * (i - 4)))
			rows.append(row)
		k.sheet(q[2], rows, false, 1.0)
	z.prop("xanadu_common_stool", Vector3(c - 1.4, 0, 3.6), 0.3)
	k.put(Shed.bucket(k, "wood"), Transform3D(Basis.IDENTITY, Vector3(c - 0.6, 0, 3.9)))
	# the stall next to it is swept: whoever lives there is out with the cart
	k.put(_straw(k, 2), Transform3D(Basis(Vector3.UP, 1.0), Vector3(bay(3), 0.004, 2.8)))
	_trough(k, Vector3(bay(3) - 1.5, 0, 5.2))
	z.use(Vector3(X1 - 0.2, 1.6, 3.1), "Shake the bells", func() -> bool:
		z.host.sound("bell_small", z.to_global(Vector3(X1 - 0.2, 1.6, 3.1)), 0.0)
		z.host.toast("Seven domes turn round.")
		return true, {"reach": 2.6, "sub": "it means: we are going"})
	z.thing({"id": "guard.stable.bells", "p": Vector3(X1 - 0.2, 1.6, 3.1), "kind": "use", "reach": 2.6})
	z.thing({"id": "guard.stable.finials", "p": Vector3(c + 1.0, 1.5, 0.4), "kind": "look", "reach": 3.4})
	z.thing({"id": "guard.stable.walls", "p": Vector3(c - 1.0, 2.6, 0.3), "kind": "look", "reach": 4.4})


# ------------------------------------------------------------------ the hay lane
static func _lane(z: Node3D) -> void:
	var k: Cd = z.k
	var P := PackedVector2Array([v2(-22.42, -13.6), v2(-18.9, -13.6), v2(-18.9, -5.0), v2(-5.0, -5.0), v2(-5.0, -1.36), v2(-21.4, -1.36), v2(-22.42, -4.0)])
	k.flat("cobb", P, 0.0, true)
	k.sol_floor(P, 0.0)
	# two ruts, from the gate round the corner to the hay door
	for s: float in [-1.0, 1.0]:
		var line := PackedVector2Array([v2(-22.42, -9.2 + s * 0.84)])
		var off := 1.6 - s * 0.84
		for i in 11:
			var a := PI * 0.5 * i / 10.0
			line.append(v2(-22.0, -7.6) + v2(sin(a), -cos(a)) * off)
		line.append(v2(-22.0 + off, -5.6))
		for i in 11:
			var a := PI * 0.5 * i / 10.0
			line.append(v2(-18.6, -5.4) + v2(-cos(a) * (3.4 - off), sin(a) * (3.4 - off)) * v2(1.0, 0.66))
		line.append(v2(-13.4, line[-1].y))
		Flow.ribbon(k, "rutt", line, 0.20, 0.006)
	for i in 190:      # what has come off
		var p := v2(-21.9 + 2.6 * fposmod(i * 0.618, 1.0), -13.2 + 11.4 * fposmod(i * 0.414, 1.0)) if i < 80 else v2(-21.0 + 15.6 * fposmod(i * 0.618, 1.0), -4.8 + 3.3 * fposmod(i * 0.414, 1.0))
		k.put(_wisp(k, i % 3), Transform3D(Basis(Vector3.UP, i * 2.1), Vector3(p.x, 0.006, p.y)))
	# the stack, at the blind end, with somebody's shape in it
	var c := v2(-20.6, -12.0)
	var rows: Array = []
	for j in 15:
		var t := j / 14.0
		var row := PackedVector3Array()
		for i in 33:
			var a := TAU * (i % 32) / 32.0
			var q := 1.42 * pow(maxf(0.0, 1.0 - pow(t, 1.8)), 0.62) * (1.0 + 0.045 * sin(a * 7.0 + j) + 0.03 * sin(a * 13.0 - j * 2.0))
			var y := 2.75 * t
			var lie := exp(-pow(angle_difference(a, PI * 0.5) / 0.62, 2.0) - pow((y - 0.62) / 0.42, 2.0))
			row.append(Vector3(c.x + cos(a) * q, y, c.y + sin(a) * (q - 0.52 * lie)))
		rows.append(row)
	k.sheet("hay", rows, true, -1.0)
	k.sol_cyl(Vector3(c.x, 0, c.y - 0.15), 1.05, 2.2)
	k.tube("wood", PackedVector3Array([Vector3(c.x, 2.4, c.y), Vector3(c.x, 3.35, c.y)]), 0.035, 8, true)
	k.lathe_at("iron", c, PackedVector2Array([v2(0.42, 2.62), v2(0.0, 2.98)]), 18)
	k.put(_fork(k), Transform3D(Basis(Vector3.BACK, 0.55) * Basis(Vector3.RIGHT, 0.2), Vector3(c.x + 1.55, 0.0, c.y + 0.9)))
	# a cart that is being unloaded, and the one who lives in the third stall
	var at := Vector3(-17.35, 0.0, -3.98)
	k.put(Shed.cart(k, "", true), Transform3D(Basis(Vector3.UP, PI * 0.5), at))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), at))
	k.sol_box(-0.86, 0.0, -2.7, 0.86, 1.5, -0.2)
	k.sol_box(-0.62, 0.0, 0.3, 0.62, 1.2, 2.4)
	var load: Array = []
	var l := Cd.outline("hay", 1.95, 2.6)
	for j in 9:
		var t := j / 8.0
		var s := pow(maxf(0.0, 1.0 - pow(absf(2.0 * t - 1.0), 4.0)), 0.5)
		var row := PackedVector3Array()
		for i in range(1, l.size() - 1):
			var q := l[i]
			row.append(Vector3(q.x * (0.80 + 0.20 * s) + 0.04 * sin(i * 2.0 + j), 0.96 + maxf(0.0, q.y - 0.52) * (0.35 + 0.65 * s) * (1.0 - 0.45 * smoothstep(0.5, 1.0, t)), lerpf(-2.62, -0.34, t)))
		load.append(row)
	k.sheet("hay", load, false, -1.0)
	k.put(_fork(k), Transform3D(Basis(Vector3.RIGHT, 2.5), Vector3(0.2, 2.85, -1.0)))
	k.pop()
	for i in 4:
		k.put(Fuel.hen(k, i), Transform3D(Basis(Vector3.UP, i * 1.9), Vector3(-9.0 + 0.8 * i + 0.3 * sin(i * 3.0), 0.0, -4.2 + 0.5 * (i % 3))))
	k.put(Craft.ladder(k, 3.2), Transform3D(Basis(Vector3.UP, 0.0), Vector3(-7.4, 0.0, -4.30)))
	for i in 3:
		k.put(Fuel.barrel(k, 0.30, 0.78), Transform3D(Basis(Vector3.UP, i * 1.1), Vector3(-5.55 - 0.70 * i, 0, -4.62)))
		k.sol_cyl(Vector3(-5.55 - 0.70 * i, 0, -4.62), 0.30, 0.8)
	z.omni(Vector3(-20.6, 3.3, -6.0), WARM, 2.0, 11.0, {"role": "eve", "by": 0.0, "nogi": true, "fog": 0.4})
	k.put(Shed.lantern(k, "go", 0), Transform3D(Basis.IDENTITY, Vector3(-19.25, 3.3, -5.4)))
	z.omni(Vector3(-9.5, 3.3, -2.3), WARM, 1.8, 10.0, {"role": "eve", "by": 0.0, "nogi": true, "fog": 0.4})
	k.put(Shed.lantern(k, "go", 0), Transform3D(Basis.IDENTITY, Vector3(-9.5, 3.4, -1.75)))
	z.thing({"id": "guard.hay.stack", "p": Vector3(c.x, 0.8, c.y + 1.2), "kind": "sit", "reach": 2.6})
	z.thing({"id": "guard.hay.cart", "p": at + Vector3(-1.4, 1.6, 0), "kind": "look", "reach": 4.0})
	z.thing({"id": "guard.hay.beast", "p": at + Vector3(1.5, 0.9, 0.3), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the hay gate (its stone is cd_shell_guard.gd's)
static func _gate(z: Node3D) -> void:
	var k: Cd = z.k
	k.sol_floor(Cd.rect2(-31.2, -10.9, -22.4, -7.5), 0.0)
	# what every load has left on the edges since the gate was cut
	var l := Cd.outline("hay", 3.2, 4.15)
	for j in 2:
		var x: float = [-22.44, -30.98][j]
		for i in 90:
			var q := 1.0 + (l.size() - 3.0) * fposmod(i * 0.618, 1.0)
			var a := l[int(q)].lerp(l[int(q) + 1], fposmod(q, 1.0))
			if a.y < 0.95:
				continue
			var d := Vector3(0, -a.y + 2.0, a.x).normalized()
			k.put(_wisp(k, i % 3), Transform3D(Basis(Vector3(1, 0.2 * sin(i * 1.7), 0).normalized(), i * 0.7) * Basis(Vector3.BACK, 1.2 * sin(i * 2.3)), Vector3(x + 0.10 * sin(i * 1.9), a.y + d.y * 0.02 - 0.02, -9.2 + a.x * 0.985)))
	# and who lives on that
	for q: Array in [[-23.4, 0.875, -7.98, 0.4], [-24.6, 0.875, -7.95, -0.9], [-24.9, 0.875, -7.93, 2.0], [-26.4, 0.875, -10.42, 2.6], [-28.2, 0.875, -10.40, 0.2], [-28.5, 0.875, -7.96, 1.2], [-29.6, 0.875, -10.44, -2.0]]:
		k.put(_sparrow(k), Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], q[1], q[2])))
	for x: float in [-25.0, -28.4]:
		k.put(Shed.lantern(k, "go", 2), Transform3D(Basis.IDENTITY, Vector3(x, 3.62, -9.2)))
		z.omni(Vector3(x, 3.1, -9.2), WARM, 1.5, 6.5, {"role": "eve", "by": 0.10, "nogi": true, "fog": 0.4})
	z.probe(Vector3(-26.8, 2.1, -9.2), Vector3(8.6, 4.4, 3.4), {"interior": true, "box": true, "ambc": Color(0.95, 0.86, 0.70), "ambe": 0.30})
	z.thing({"id": "guard.hay.gate", "p": Vector3(-26.8, 2.6, -9.2), "kind": "look", "reach": 7.0})
	z.thing({"id": "guard.hay.sparrows", "p": Vector3(-24.7, 0.95, -7.95), "kind": "look", "reach": 3.0})


static func _sparrow(k: Cd) -> String:
	var nm := "sparrow"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 26.0)
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.42).scaled_local(Vector3(0.030, 0.031, 0.052)), Vector3(0, 0.050, 0)))
	p.ball("wo.#8a6442", Vector3.ZERO, 1.0, 14)
	p.pop()
	p.push(Transform3D(Basis(Vector3.RIGHT, -0.42).scaled_local(Vector3(0.026, 0.026, 0.040)), Vector3(0, 0.043, 0.010)))
	p.ball("wo.#d8c8ac", Vector3.ZERO, 1.0, 12)
	p.pop()
	p.ball("wo.#7a5234", Vector3(0, 0.090, 0.034), 0.023, 12)
	p.lathe_z("pt.bk", Vector3(0, 0.088, 0.055), 0.006, 0.013, 6)
	for s: float in [-1.0, 1.0]:
		p.ball("obs", Vector3(s * 0.017, 0.095, 0.045), 0.0042, 6)
		p.tube("pt.#a5673a", PackedVector3Array([Vector3(s * 0.010, 0.022, 0.008), Vector3(s * 0.012, 0.0, 0.012)]), 0.0022, 4)
		p.quad("wo.#5a3d28", Vector3(s * 0.028, 0.070, 0.010), Vector3(s * 0.031, 0.040, 0.0), Vector3(s * 0.016, 0.030, -0.066), Vector3(s * 0.014, 0.050, -0.060), Vector3(s, 0.4, 0))
	p.quad("wo.#5a3d28", Vector3(-0.012, 0.036, -0.045), Vector3(0.012, 0.036, -0.045), Vector3(0.015, 0.020, -0.105), Vector3(-0.015, 0.020, -0.105), Vector3.UP)
	return nm
