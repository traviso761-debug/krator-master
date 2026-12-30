extends RefCounted
## THE STABLE (second draft, 2026-12-24): seven glyptodonts and a calf, each as big as a hut, breathing in the half dark. They carry the court when it travels, and between two journeys
## they stand, and moss comes on those who have stood longest; the oldest has a garden on it which nobody brushes off any more, and from the hills, when it walks, it is taken for one *(p)*.
## The house is a barn: piers, dark timber, straw, high windows, and a runnel along the stalls that comes from the tank and goes on to the beds outside. On the end wall hang the
## beasts' travelling cloths. Behind it the hay lane, and the hay gate, which was cut to fit a cart properly loaded.
## Axes: the guard's own (cd_z_guard.gd).
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Fuel := preload("res://citadel/cd_yard_fuel.gd")
const Homes := preload("res://citadel/cd_yard_rooms.gd")
const Beast := preload("res://citadel/cd_beast.gd")
const FOOT := "cu.#59534a"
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
const WASHED := Vector3(1.4, 0.0, 9.72)              # where one of them stands to be scrubbed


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
	# the blue, and what twenty tons of horn have made of it as far up as their backs
	for q: Array in [["stall.d", "5a718a", 0.45, 1.70, 0.90], ["stall.u", "7893b2", 0.45, 1.95, 0.75], ["stall.p", "86a0bb", 0.55, 1.95, 0.95], ["stall.w", "7890aa", 0.35, 1.60, 0.85]]:
		z.mats.call("like", q[0], "pq.#" + str(q[1]), {"rub": Vector3(q[2], q[3], q[4]), "below": Vector3(0.300, 0.235, 0.165), "flake": 0.13, "tile": 3.6})
	var op := func(x: float, lit: float) -> Dictionary:
		return {"x": x, "y": 5.15, "w": 1.7, "h": 1.5, "head": "trap", "orders": [[0.14, -0.03, "pt.bk"]], "rev": "pt.wh", "deep": 0.62, "open": true, "sill": "cu.sl", "lamp": [DAY, lit, 13.0, 0.6]}
	var north: Array = []
	for i: int in [1, 3, 4, 5, 7]:
		north.append(op.call(bay(i) - mid, 1.7))
	var south: Array = []
	for i in range(1, 8):
		south.append(op.call(-(bay(i) - mid), 1.1))
	var r := Rooms.dress(z, "guard.stable", {
		"bands": [[0.0, 0.30, FOOT, 0.03], [0.30, 1.35, "stall.d"], [1.35, 1.41, "beam", 0.03], [1.41, 99.0, "stall.u"]],
		"door": {"o": {"w": 4.0, "h": 5.0, "head": "round", "n": 12, "orders": [[0.30, -0.05, "cu.gy"]], "rev": "cu.gy"}},
		"at": {"guard.hay": {"w": 3.2, "h": 4.15, "head": "round", "n": 12, "orders": [[0.26, -0.04, "cu.gy"]], "rev": "cu.gy"}}}, {"win": {0: north, 2: south}})
	z.thing({"id": "guard.stable.walls", "p": Vector3(bay(2), 2.5, 0.1), "kind": "look", "reach": 5.0})
	k.sol_floor(P, 0.0)
	# the floor: cobbles up the middle, slate under the straw
	k.flat("cobb", Cd.rect2(X0, NORTH, X1, SOUTH), 0.0, true)
	k.flat("cu.sl", Cd.rect2(X0, 0.0, X1, NORTH), 0.0, true)
	k.flat("cu.sl", Cd.rect2(X0, SOUTH, X1, RUN - 0.225), 0.0, true)
	k.flat("cu.sl", Cd.rect2(X0, RUN + 0.225, X1, D), 0.0, true)
	for s: float in [-1.0, 1.0]:
		k.bx("cu.gy", X0, -0.16, RUN + minf(s * 0.225, s * 0.38), X1, 0.014, RUN + maxf(s * 0.225, s * 0.38), 0.012, "b")
	k.flat("cu.bk", Cd.rect2(X0, RUN - 0.225, X1, RUN + 0.225), -0.15, true)
	Flow.ribbon(k, "wa.brook", PackedVector2Array([v2(X0 + 0.02, RUN), v2(-8.0, RUN), v2(4.0, RUN), v2(X1 - 0.02, RUN)]), 0.445, [-0.045, -0.05, -0.055, -0.06])
	# where it comes in: a spout of old copper; it goes out under a grating
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(X0, 0.92, RUN)))
	k.lathe_z("cu.gy", Vector3(0, 0, 0.0), 0.44, 0.07, 32)
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5 + 0.25), Vector3(0, 0, 0.05)))
	k.lathe("copr", PackedVector2Array([v2(0.27, 0.0), v2(0.26, 0.16), v2(0.20, 0.34), v2(0.12, 0.42), v2(0.075, 0.40)]), 24)
	k.pop()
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
			k.bx("cu.#8f8678", x - 0.05 if x < 0.0 else x - 0.34, 6.62, w - 0.26, x + 0.34 if x < 0.0 else x + 0.05, 7.08, w + 0.26, 0.03)
	for i in 28:
		var x := X0 + 38.0 * (i + 0.5) / 28.0
		k.bx("beam", x - 0.11, 7.50, -0.05, x + 0.11, 7.78, D + 0.05, 0.02)
	k.flat("smok.w", P, 7.78, false)
	Rooms.shade_top(z, P, 8.3)
	# between two stalls a wall one can lean on
	for i in range(1, 7):
		for w in 2:
			var a := 0.0 if w == 0 else SOUTH + 0.34
			var b := NORTH - 0.34 if w == 0 else D
			var x := X0 + BAY * i
			for q: Array in ([[a, b]] if w == 0 else [[a, RUN - 0.38], [RUN + 0.38, b]]):
				k.bx("stall.w", x - 0.13, 0.0, q[0], x + 0.13, 1.36, q[1], 0.0, "tb")
				var n := maxi(1, roundi((float(q[1]) - float(q[0])) / 2.1))      # (elm on top of it, three fingers thick, for they gnaw)
				for t in n:
					var e0 := lerpf(q[0], q[1], float(t) / n)
					var e1 := lerpf(q[0], q[1], float(t + 1) / n)
					k.bx("oak", x - 0.175 - 0.004 * (t % 2), 1.355, e0 + 0.002, x + 0.175 + 0.003 * ((t + i) % 2), 1.430 + 0.005 * ((t + i) % 3), e1 - 0.002, 0.020)
				k.sol_box(x - 0.15, 0.0, q[0], x + 0.15, 1.5, q[1])
	# the bars: two poles, in iron hooks. Those of the stall whose tenant is out lie on the floor
	for i in range(1, 8):
		_bars(k, bay(i), SOUTH - 0.42, i != 2)
	for i: int in [3, 4, 7]:
		_bars(k, bay(i), NORTH + 0.42, i != 3)
	# the calf has a board, for one can hardly step over it with a bucket; and beside the board a gap that is wide enough for a groom, and not for a calf
	var x5 := bay(5)
	for j in 2:
		k.bx("scrub.d", x5 - BAY * 0.5 + 0.30, 0.015 + 0.255 * j, NORTH + 0.38, x5 + BAY * 0.5 - 1.50, 0.255 + 0.255 * j, NORTH + 0.43, 0.012)
	for x: float in [x5 - BAY * 0.5 + 0.46, x5 - 0.2, x5 + BAY * 0.5 - 1.54]:
		k.bx("beam", x - 0.05, 0.0, NORTH + 0.43, x + 0.05, 0.60, NORTH + 0.52, 0.01, "b")
	k.sol_box(x5 - BAY * 0.5 + 0.30, 0.0, NORTH + 0.36, x5 + BAY * 0.5 - 1.49, 0.56, NORTH + 0.52)
	# lamps of horn, and what the beasts make of the light by day
	for i in 5:
		Sets.hung(z, r, "horn", -14.0 + 7.0 * i, 0.0, 7.08, 3.05, 1.7, 10.0, {"gi": 1.2, "fog": 0.8})
	for x: float in [-13.0, 1.0, 12.5]:
		z.probe(Vector3(x, 3.6, 9.0), Vector3(14.0 if x > -2.0 else 16.2, 8.4, 18.4), {"interior": true, "box": true})
	z.dust(Vector3(-2.0, 3.0, 9.0), Vector3(34.0, 5.0, 12.0), 260, Color(1.0, 0.92, 0.74), 0.010)
	# what they wear when the court travels, hung up between two journeys: a cloth of felt to a beast, with a border of brass
	Sets.on(z, r, 1, func(_L: float) -> void:
		for i in 7:
			k.put(_cloth(k, i % 3), Transform3D(Basis.IDENTITY, Vector3(-7.2 + 2.4 * i, 6.1, 0.14))))
	z.thing({"id": "guard.stable.cloths", "p": Vector3(X1 - 0.2, 4.0, 9.0), "kind": "look", "reach": 9.0})
	z.thing({"id": "guard.stable.water", "p": Vector3(X0 + 0.5, 0.9, RUN), "kind": "look", "reach": 3.0})


static func _pier(k: Cd) -> String:
	var nm := "stable_pier"
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	var sq := func(w: float) -> PackedVector2Array:
		var c := w * 0.80
		return PackedVector2Array([v2(-c, -w), v2(c, -w), v2(w, -c), v2(w, c), v2(c, w), v2(-c, w), v2(-w, c), v2(-w, -c)])
	p.taper(FOOT, sq.call(0.42), 0.0, sq.call(0.40), 0.34, {"top": true})
	p.taper("stall.p", sq.call(0.355), 0.34, sq.call(0.285), 6.25, {})
	p.taper("cu.#8f8678", sq.call(0.30), 6.25, sq.call(0.40), 6.46, {"top": true, "bot": true})
	for q: Array in [[0.72, 6.46, 6.62], [1.02, 6.62, 6.80], [1.34, 6.80, 7.08]]:      # the corbels under the plate
		p.bx("beam", -float(q[0]), q[1], -0.17, q[0], q[2], 0.17, 0.05)
	return nm


## two bars: the lower one under their chins, the upper one over their heads, so that they are looked at, and look, between the two
const LOW_HIGH := [0.46, 1.79]      # (at 1.42 it had crossed every muzzle one met, eye to eye)


static func _bars(k: Cd, x: float, w: float, up: bool) -> void:
	var a := BAY * 0.5 - 0.36
	for s: float in [-1.0, 1.0]:
		for y: float in LOW_HIGH:
			k.tube("iron", PackedVector3Array([Vector3(x + s * (a + 0.03), y - 0.02, w + (0.10 if w > 9.0 else -0.10)), Vector3(x + s * (a - 0.02), y - 0.09, w), Vector3(x + s * (a - 0.02), y - 0.06, w + (-0.09 if w > 9.0 else 0.09)), Vector3(x + s * (a - 0.02), y + 0.05, w + (-0.10 if w > 9.0 else 0.10))]), 0.016, 6, true)
	for j in 2:
		var y: float = LOW_HIGH[j]
		var bent := 0.045 * sin(x * 3.1 + j * 2.0)      # (ash, split, not sawn; thinner in the middle, where chins and teeth have been at it)
		if up:
			k.tube("beam", PackedVector3Array([Vector3(x - a - 0.10, y, w), Vector3(x - a * 0.46, y + bent * 0.6, w)]), [0.040, 0.038], 9, true)
			k.tube("scrub", PackedVector3Array([Vector3(x - a * 0.46, y + bent * 0.6, w), Vector3(x - a * 0.2, y + bent * 0.8 - 0.006, w), Vector3(x + a * 0.05, y + bent - 0.012, w), Vector3(x + a * 0.3, y + bent * 0.8 - 0.004, w), Vector3(x + a * 0.5, y + bent * 0.6, w)]), [0.0375, 0.031, 0.027, 0.032, 0.0375], 9)
			k.tube("beam", PackedVector3Array([Vector3(x + a * 0.5, y + bent * 0.6, w), Vector3(x + a + 0.10, y, w)]), [0.038, 0.040], 9, true)
		else:
			k.tube("beam", PackedVector3Array([Vector3(x - a + 0.10, 0.042, w - 0.42 - 0.22 * j), Vector3(x + a - 0.15, 0.042, w - 0.55 + 0.05 * j)]), 0.040, 9, true)
	if up:
		k.sol_box(x - a, 0.4, w - 0.06, x + a, 1.86, w + 0.06)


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
static func _body(w: Cd, trim: String, skin: String, down: bool, bow: String, washed := "") -> void:
	var from := w.buf(skin).u.size()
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
	Beast.plain(w, skin, from, 0.62)
	for sx: float in [-1.0, 1.0]:
		for sz: float in [-1.0, 1.0]:
			if down:      # (folded under it: what shows is an elbow and a row of hoofs)
				w.push(Transform3D(Basis(Vector3.UP, sx * 0.30) * Basis(Vector3.RIGHT, 1.12).scaled_local(Vector3(1.0, 0.86, 1.0)), Vector3(sx * 0.80, 0.30, sz * 1.10 - 0.42)))
			else:
				w.push(Transform3D(Basis(Vector3.UP, sx * (0.16 if sz > 0.0 else 0.26)), Vector3(sx * 0.66, 0, sz * 0.86)))
			Beast.lay(w, "fore" if sz > 0.0 else "hind", washed if washed != "" and sx > 0.0 else skin)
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


## a shell as it grows: plates of horn, every one a rosette, and moss on the north side of whoever has been standing about for long
static func _natural(w: Cd, seed_: int, moss: float) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	_shell(w, 40, 12, 0.0, func(_i: int, _j: int) -> String: return "glyp")
	var o := rng.randf() * TAU
	_scutes(w, func(b: float, a: float) -> String:      # (moss comes in patches, not in dots)
		var m := 0.5 + 0.5 * sin(b * 2.0 + o + 1.7 * sin(a * 3.0 + o)) * cos(a * 2.6 - o * 0.5)
		if m * smoothstep(0.25, 1.1, a) > 1.02 - moss:
			return "moss"
		return "glyp")


## a fern no longer than a hand: its fronds, h long, arch out of one place
static func _fern(k: Cd, rng: RandomNumberGenerator, h: float) -> void:
	for i in 8:
		var a := TAU * (i + rng.randf_range(-0.3, 0.3)) / 8.0
		var d := Vector3(cos(a), 0, sin(a))
		var side := Vector3(-d.z, 0, d.x)
		var at := func(t: float) -> Vector3: return d * h * (0.12 * t + 0.62 * t * t) + Vector3(0, h * (1.05 * t - 0.62 * t * t), 0)
		var rib := PackedVector3Array()
		for j in 6:
			rib.append(at.call(j / 5.0))
		k.tube("leaffern", rib, h * 0.010, 4)
		for j in 8:
			var t := 0.14 + 0.11 * j
			var p: Vector3 = at.call(t)
			var q: Vector3 = at.call(minf(1.0, t + 0.075))
			var l := h * 0.20 * sin(PI * minf(1.0, 0.18 + t * 0.86)) + h * 0.012
			for s: float in [-1.0, 1.0]:
				var tip := (p + q) * 0.5 + side * l * s + d * l * 0.30 - Vector3(0, l * 0.22, 0)
				k.quad("leaffern", p, q, tip, tip, Vector3.UP)
				k.quad("leaffern", q, p, tip, tip, Vector3.DOWN)


## a pine as high as a hand, and older than one would think: it has had the wind from one side
static func _pine(k: Cd, rng: RandomNumberGenerator, h: float) -> void:
	k.tube("bark.c", PackedVector3Array([Vector3(0, -0.01, 0), Vector3(h * 0.05, h * 0.30, 0), Vector3(h * 0.02, h * 0.62, h * 0.03), Vector3(h * 0.12, h * 0.97, h * 0.02)]), [h * 0.060, h * 0.046, h * 0.030, h * 0.010], 7)
	for i in 13:
		var t := 0.34 + 0.05 * i
		var a := i * 2.39996
		var d := Vector3(cos(a), 0.30, sin(a)).normalized()
		var from := Vector3(h * 0.08 * t, h * t, h * 0.02)
		var l := h * (0.52 - 0.40 * (t - 0.34) / 0.65) * (1.0 + 0.35 * d.x)
		k.tube("bark.c", PackedVector3Array([from, from + d * l]), [h * 0.016, h * 0.007], 5)
		for j in 26:
			var p := from + d * l * lerpf(0.38, 1.0, j / 25.0)
			var n := (d * 0.5 + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.1, 1.2), rng.randf_range(-1, 1))).normalized()
			k.tube("leaffern", PackedVector3Array([p, p + n * h * 0.13]), h * 0.0042, 3)


static func _beasts(z: Node3D) -> void:
	var k: Cd = z.k
	var list: Array = []      # [body, head, phase, does it drink, asleep]
	var skins: Array = ["pach.#8a7360", "pach.#7d6a58", "pach.#93795f"]
	for i in range(1, 8):
		var asleep := i == 3
		var out := i == 2      # (it is Tuesday's, and Tuesday's is whichever they have got to)
		var at := WASHED if out else Vector3(bay(i) + 0.22 * sin(i * 2.7), -0.40 if asleep else 0.0, 15.42)
		var fr := Transform3D(Basis(Vector3.UP, PI * 0.5 - 0.05 if out else PI + 0.10 * sin(i * 1.9)), at)
		var w := Cd.new()
		if out:
			_washing(z, k, w)
		else:
			_natural(w, 900 + i, [0.0, 0.18, 0.55, 0.30, 0.10, 0.42, 0.22, 0.06][i])
		_body(w, "glyp", skins[i % 3], asleep, "", "pach.w" if out else "")
		if i == 6:      # the Vizier's garden gate has been along it
			for s: Array in [[0.0, 0.0075, 1.0], [0.030, 0.0045, 0.8], [-0.024, 0.0035, 0.55]]:
				var line := PackedVector3Array()
				for q in 46:
					var t := q / 45.0
					if t > float(s[2]):
						break
					line.append(_at(0.62 + float(s[0]) + 0.10 * sin(t * 2.6) + 0.012 * sin(t * 23.0), lerpf(PI * 0.5 + 0.15, PI * 0.5 + 2.65, t), 0.012 + 0.006 * sin(t * 41.0)))
				w.tube("horn", line, float(s[1]), 5, true)
		var body: Node3D = z.mover("Dome%d" % i, w, fr)
		var h := Cd.new()
		Beast.head(h, skins[i % 3], "le.#3f2616", asleep)
		var neck := Vector3(0, RIM + 0.10, R.z - 0.02)
		var head: Node3D = z.mover("Head%d" % i, h, fr * Transform3D(Basis.IDENTITY, neck))
		list.append([body, head, i * 1.37, not asleep and not out, asleep, fr, neck])
		if out:
			k.sol_box(at.x - R.z - 0.5, 0.0, at.z - R.x, at.x + R.z + 0.5, 2.0, at.z + R.x)
		else:
			k.sol_box(at.x - R.x, 0.0, at.z - R.z, at.x + R.x, 2.0, at.z + R.z)
		k.put(_straw(k, i % 3), Transform3D(Basis(Vector3.UP, i * 1.3), Vector3(bay(i), 0.004, 15.7)))
		z.thing({"id": "guard.stable.dome%d" % i, "p": Vector3(at.x, 1.7, at.z) + (Vector3(0.7, 0, 0) if out else Vector3(0, 0, -0.7)), "kind": "look", "reach": 5.0})
	# and the oldest: bigger, with a garden on it, which nobody brushes off any more
	var at4 := Vector3(bay(4) + 0.1, 0.0, 2.62)
	var big := Transform3D(Basis(Vector3.UP, -0.10).scaled(Vector3(1.12, 1.15, 1.10)), at4)
	var m := Cd.new()
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	_shell(m, 40, 12, 0.0, func(_i: int, _j: int) -> String: return "glyp")
	_scutes(m, func(_b: float, a: float) -> String: return "moss" if rng.randf() < 0.75 * smoothstep(0.7, 1.35, a) else "glyp", 1.06)
	_body(m, "glyp", "pach.#6f6254", false, "")
	for i in 34:
		var fr := _on(rng.randf_range(0.95, 1.5), rng.randf() * TAU, 0.0)
		m.push(fr * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		m.lathe("moss", PackedVector2Array([v2(rng.randf_range(0.09, 0.20), -0.02), v2(0.07, 0.05), v2(0.0, 0.065)]), 9)
		m.pop()
	for i in 11:      # ferns
		m.push(_on(rng.randf_range(1.02, 1.42), rng.randf() * TAU, 0.02) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
		_fern(m, rng, rng.randf_range(0.13, 0.24))
		m.pop()
	m.push(_on(1.30, 2.1, 0.02) * Transform3D(Basis(Vector3.RIGHT, PI * 0.5) * Basis(Vector3.UP, 0.6), Vector3.ZERO))      # and the pine
	_pine(m, rng, 0.19)
	m.pop()
	var mh := Cd.new()
	Beast.head(mh, "pach.#6f6254", "", false)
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


## one of them in the lane, half washed: as far as they have come its plates are brown and shine, and beyond that they are the colour of the road
static func _washing(_z: Node3D, k: Cd, w: Cd) -> void:
	var wet := func(b: float, a: float) -> bool:      # (they do the one side first, from the top)
		return cos(b) > -0.10 + 0.16 * sin(a * 7.0) + 0.10 * sin(a * 17.0 + 1.0) - 0.55 * smoothstep(0.9, 1.5, a)
	_shell(w, 40, 12, 0.0, func(i: int, j: int) -> String: return "glyp.w" if wet.call(TAU * (i + 0.5) / 40.0, (j + 0.5) / 12.0 * PI * 0.5) else "glyp")
	_scutes(w, func(b: float, a: float) -> String: return "glyp.w" if wet.call(b, a) else "glyp")
	Beast.lather(w, func(u: float, v: float) -> Transform3D:
		var q := _on(lerpf(1.34, 0.06, v), lerpf(-1.30, 1.62, u), 0.026)
		return Transform3D(Basis(q.basis.x, q.basis.z, -q.basis.y), q.origin), 96, 64, 31, 0.50, 0.075, Vector2(0.085, 0.21), -0.004)
	# the ground is wet as far as the runnel
	_z.mats.call("like", "spilt.stable", "spilt", {"at": Vector4(WASHED.x - 0.1, WASHED.z + 0.25, 2.55, 1.75)})
	k.flat("spilt.stable", Cd.rect2(WASHED.x - 4.1, NORTH + 0.02, WASHED.x + 4.0, SOUTH - 0.01), 0.004, true)
	for q: Array in [[-0.4, 1.22, 3.2, 1.0, 7], [0.9, -1.52, 2.4, 1.1, 8]]:
		Beast.lather(k, func(u: float, v: float) -> Transform3D: return Transform3D(Basis.IDENTITY, WASHED + Vector3(float(q[0]) + (u - 0.5) * float(q[2]), 0.004, float(q[1]) + (v - 0.5) * float(q[3]))), 60, 32, int(q[4]), 0.44, 0.030, Vector2(0.11, 0.17), -0.002)
	for q: Array in [[1.95, -1.55], [-2.05, 0.95]]:
		k.put(Shed.pail(k), Transform3D(Basis(Vector3.UP, float(q[0])), WASHED + Vector3(q[0], 0.004, q[1])))
		k.sol_cyl(WASHED + Vector3(q[0], 0.0, q[1]), 0.18, 0.4)
	k.push(Transform3D(Basis(Vector3.UP, 0.05), WASHED + Vector3(-1.05, 0.0, -1.58)))      # to stand on
	for s: float in [-1.0, 1.0]:
		k.bx("scrub.d", s * 0.52 - 0.025, 0.0, -0.15, s * 0.52 + 0.025, 0.40, 0.15, 0.006, "b")
	k.bx("scrub.d", -0.66, 0.40, -0.16, 0.66, 0.44, 0.16, 0.006)
	k.sol_box(-0.66, 0.0, -0.16, 0.66, 0.44, 0.16)
	k.pop()


## a bed of straw, 4.0 by 3.6, lain flat in the middle
static func _straw(k: Cd, j: int) -> String:
	var nm := "straw_bed_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 0.0)
	const N := 60
	var far := func(a: float) -> float: return 1.0 + 0.11 * sin(a * 2.0 + j * 1.7) + 0.075 * sin(a * 3.0 + j * 2.9) + 0.035 * sin(a * 7.0 + j) + 0.02 * sin(a * 13.0 + j * 5.0)
	var high := func(a: float, t: float) -> float:      # (lain flat in the middle, pushed up round it)
		return (0.055 + 0.105 * exp(-pow((t - 0.72) / 0.20, 2.0)) * (0.75 + 0.45 * sin(a * 3.0 + j * 1.3) + 0.25 * sin(a * 8.0 - j)) + 0.018 * sin(a * 17.0 + t * 23.0)) * sqrt(maxf(0.0, 1.0 - pow(t, 6.0)))
	var rows: Array = []
	for i in 14:
		var t := i / 13.0
		var row := PackedVector3Array()
		for q in N + 1:
			var a := TAU * (q % N) / N
			var e: float = far.call(a)
			row.append(Vector3(cos(a) * 1.98 * t * e, float(high.call(a, t)), sin(a) * 1.80 * t * e))
		rows.append(row)
	var hay := p.buf("hay")
	var first := hay.v.size()
	p.sheet("hay", rows, true, 1.0)
	for i in range(first, hay.v.size()):      # (as it was shaken out, and not in rings)
		hay.u[i] = v2(hay.v[i].x, hay.v[i].z).rotated(0.7 + j * 1.1)
	var rng := RandomNumberGenerator.new()
	rng.seed = 410 + j
	for i in 290:      # and it does not end anywhere: it becomes less
		var a := rng.randf() * TAU
		var t := sqrt(rng.randf()) * 0.98 if i < 150 else 0.93 + 0.13 * -log(maxf(0.02, rng.randf())) * (0.55 + 0.45 * sin(a * 3.0 + j * 2.0) * sin(a * 5.0 + 1.0))
		var e: float = far.call(a)
		p.put_flat(_wisp(k, i % 3), Transform3D(Basis(Vector3.UP, i * 1.9) * Basis(Vector3.RIGHT, 0.10 * sin(i * 2.3)), Vector3(cos(a) * 1.98 * t * e, float(high.call(a, minf(t, 0.985))) if t < 1.0 else 0.0, sin(a) * 1.80 * t * e)), k)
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
	_natural(w, 41, 0.0)
	_body(w, "glyp", "pach.#a98a6c", false, "")
	w.pop()
	var fr := Transform3D(Basis(Vector3.UP, 0.42), c)
	var body: Node3D = z.mover("Calf", w, fr)
	var h := Cd.new()
	h.push(Transform3D(Basis.from_scale(Vector3.ONE * s * 1.12), Vector3.ZERO))
	Beast.head(h, "pach.#a98a6c", "rope", false, true)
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
	k.put(Shed.basket(k, "root", 0.20), Transform3D(Basis.IDENTITY, Vector3(c.x + 0.75, 0.01, c.z + 1.55)))
	k.put(Shed.pail(k), Transform3D(Basis.IDENTITY, Vector3(c.x + 1.3, 0, c.z + 1.4)))
	z.thing({"id": "guard.stable.calf", "p": c + Vector3(0, 0.9, 0.3), "kind": "look", "reach": 4.0})
	z.use(c + Vector3(0.75, 0.3, 1.55), "Give it a piece of melon", func() -> bool:
		return true, {"reach": 3.6, "sub": "it was born in the spring"})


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
			if i in [0, 18] or j in [0, 11]:      # (down to the boards: from the stalls one looks up at its edge)
				e = -0.02
			row.append(Vector3(lerpf(a + 0.05, b + 0.05, u), 3.38 + e * (1.10 + 0.16 * sin(u * 9.0 + j) + 0.12 * cos(j * 1.9)), lerpf(0.05, 4.9, t)))
		heap.append(row)
	k.sheet("hay", heap, false, -1.0)
	for i in 60:
		k.put(_wisp(k, i % 3), Transform3D(Basis(Vector3(sin(i * 1.3), 0.4, cos(i * 2.1)).normalized(), i * 1.1), Vector3(a + 0.3 + 4.6 * fposmod(i * 0.618, 1.0), 3.40 - 0.10 * (i % 2), 5.2 + 0.5 * fposmod(i * 0.37, 1.0))))
	for i in 110:      # and what hangs over the edge
		k.put(_wisp(k, i % 3), Transform3D(Basis(Vector3.UP, i * 2.4) * Basis(Vector3.RIGHT, 1.25 + 0.3 * sin(i * 1.7)), Vector3(a + 0.1 + (b - a) * fposmod(i * 0.618, 1.0), 3.34 - 0.20 * pow(fposmod(i * 0.41, 1.0), 1.5), NORTH - 0.51 + 0.03 * sin(i * 3.0))))
	for q: Array in [[a + 0.2, 1.0], [b, -1.0]]:      # its posts take hold of the beam
		k.tube("beam", PackedVector3Array([Vector3(q[0], 2.05, NORTH - 0.50), Vector3(float(q[0]) + 0.80 * float(q[1]), 2.88, NORTH - 0.50)]), 0.050, 6)
	k.put(Craft.ladder(k, 3.9), Transform3D(Basis(Vector3.UP, 0.0), Vector3(b - 0.75, 0.0, NORTH + 0.42)))
	for q: Array in [[-1.36, 0.36, 0.1, 0], [-1.13, 0.31, -0.25, 2], [-0.17, 0.34, 0.3, 1], [0.10, 0.40, 1.1, 3]]:      # and four pairs of shoes
		k.put(Homes._shoes(k, q[3]), Transform3D(Basis(Vector3.UP, q[2]), Vector3(b + float(q[0]), 0.004, NORTH + float(q[1]))))
	# bins under it: what a citadel eats in a day
	for i in 3:
		var x := a + 0.95 + 1.55 * i
		k.sol_box(x - 0.66, 0.0, 0.08, x + 0.66, 0.86, 1.10)
		for q: Array in [[x - 0.66, 0.08, x + 0.66, 0.12], [x - 0.66, 1.06, x + 0.66, 1.10], [x - 0.66, 0.12, x - 0.62, 1.06], [x + 0.62, 0.12, x + 0.66, 1.06]]:
			k.bx("plank", q[0], 0.0, q[1], q[2], 0.86, q[3], 0.006, "b")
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
			k.flat("food.crust" if i == 1 else "food.nut", Cd.rect2(x - 0.62, 0.12, x + 0.62, 1.06), 0.79, true)
			for q in 14:
				k.push(Transform3D(Basis.IDENTITY, Vector3(x - 0.5 + fposmod(q * 0.618, 1.0), 0.80, 0.2 + 0.78 * fposmod(q * 0.37, 1.0))))
				k.lathe("food.crust" if i == 1 else "food.nut", PackedVector2Array([v2(0.20, -0.015), v2(0.11, 0.035), v2(0.0, 0.05)]), 10)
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
	# the court's tents, rolled on their poles
	for i in 7:
		k.push(Transform3D(Basis(Vector3.BACK, -0.10 - 0.02 * (i % 3)), Vector3(c - 2.10 + 0.40 * i, 0.0, 0.46 + 0.10 * (i % 2))))
		k.tube("beam", PackedVector3Array([Vector3(0, 0, 0), Vector3(0, 3.15, 0)]), 0.026, 8, true)
		k.lathe("wo.br" if i % 3 else "wo.ma", PackedVector2Array([v2(0.0, 0.42), v2(0.13, 0.42), v2(0.155, 0.44), v2(0.150, 1.10), v2(0.158, 1.72), v2(0.13, 1.75), v2(0.0, 1.75)]), 20)
		for y: float in [0.70, 1.32]:
			k.lathe("leath", PackedVector2Array([v2(0.156, y - 0.02), v2(0.166, y - 0.015), v2(0.166, y + 0.015), v2(0.156, y + 0.02)]), 20)
		k.pop()
	k.sol_box(c - 2.4, 0.0, 0.0, c + 0.6, 2.6, 0.75)
	# the pack frames, three on a rail
	for i in 3:
		var x := c + 1.05 + 0.55 * i
		for s: float in [-1.0, 1.0]:
			k.tube("beam", PackedVector3Array([Vector3(x - 0.20, 0.0, 0.55 + s * 0.42), Vector3(x + 0.10, 1.25, 0.55 + s * 0.30)]), 0.030, 7, true)
			for y: float in [0.25, 0.95]:
				k.tube("beam", PackedVector3Array([Vector3(x - 0.14 + 0.24 * y, y, 0.55 - 0.44), Vector3(x - 0.14 + 0.24 * y, y, 0.55 + 0.44)]), 0.022, 6, true)
		k.tube("rope", PackedVector3Array([Vector3(x - 0.08, 0.5, 0.18), Vector3(x + 0.04, 0.9, 0.55), Vector3(x - 0.06, 0.55, 0.92)]), 0.012, 5)
	k.sol_box(c + 0.75, 0.0, 0.0, c + 2.45, 1.3, 1.05)
	# collars with their bells, on pegs; shake them and seven heads come up
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(X1 - 0.01, 0, 3.1)))
	k.bx("beam", -2.2, 1.78, 0.0, 2.2, 1.88, 0.05, 0.008)
	for i in 6:
		var x := -1.9 + 0.76 * i
		k.tube("beam", PackedVector3Array([Vector3(x, 1.83, 0.04), Vector3(x, 1.86, 0.15)]), 0.014, 6, true)
		var ring := PackedVector3Array()
		for j in 25:
			var a := TAU * j / 24.0
			ring.append(Vector3(x + sin(a) * 0.235, 1.55 + cos(a) * 0.30, 0.085 + 0.02 * cos(a)))
		k.tube("leath", ring, 0.030, 7)
		for j in 7:
			var a := PI + (j - 3) * 0.36
			k.ball("brass", Vector3(x + sin(a) * 0.268, 1.55 + cos(a) * 0.335, 0.105), 0.036, 9)
	k.pop()
	z.prop("xanadu_common_stool", Vector3(c - 1.4, 0, 3.6), 0.3)
	k.put(Shed.bucket(k, "wood"), Transform3D(Basis.IDENTITY, Vector3(c - 0.6, 0, 3.9)))
	# the stall next to it is swept: whoever lives there is out with the cart
	k.put(_straw(k, 2), Transform3D(Basis(Vector3.UP, 1.0), Vector3(bay(3), 0.004, 2.8)))
	z.figure("res://data/citadel/props/cd_stable_trough_tack.glb", Vector3(bay(3) - 1.45, 0.0, 5.05), 0.0, 1.25)
	k.sol_box(bay(3) - 2.21, 0.0, 4.58, bay(3) - 0.69, 1.25, 5.52)
	z.use(Vector3(X1 - 0.2, 1.6, 3.1), "Shake the bells", func() -> bool:
		z.host.sound("bell_small", z.to_global(Vector3(X1 - 0.2, 1.6, 3.1)), 0.0)
		return true, {"reach": 2.6, "sub": "it means: we are going"})
	z.thing({"id": "guard.stable.bells", "p": Vector3(X1 - 0.2, 1.6, 3.1), "kind": "use", "reach": 2.6})
	z.thing({"id": "guard.stable.frames", "p": Vector3(c + 1.6, 0.9, 0.6), "kind": "look", "reach": 3.0})


## a beast's travelling cloth hung from a pole: felt, a border of another, two rows of brass
static func _cloth(k: Cd, j: int) -> String:
	var nm := "beastcloth_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 60.0)
	var a: String = ["wo.ma", "wo.br", "wo.ox"][j]
	var b: String = ["wo.br", "wo.cm", "wo.cm"][j]
	p.tube("beam", PackedVector3Array([Vector3(-1.12, 0.0, 0), Vector3(1.12, 0.0, 0)]), 0.030, 8, true)
	var on := func(u: float, v: float, o: float) -> Vector3: return Vector3(-1.02 + 2.04 * u, -0.02 - 3.1 * v, 0.045 + 0.030 * sin(u * 17.0) * v + 0.012 * sin(u * 41.0 + v * 3.0) * v + o)
	Parts.cloth(p, a, 2.04, 3.1, 40, 14, func(u: float, v: float) -> Vector3: return on.call(u, v, 0.0), true, true)
	for q: Array in [[0.02, 0.09, 0.03, 0.97], [0.91, 0.98, 0.03, 0.97], [0.09, 0.91, 0.87, 0.97], [0.09, 0.91, 0.03, 0.08]]:
		Parts.cloth(p, b, 2.04 * (float(q[1]) - float(q[0])), 3.1 * (float(q[3]) - float(q[2])), 22, 10, func(u: float, v: float) -> Vector3: return on.call(lerpf(q[0], q[1], u), lerpf(q[2], q[3], v), 0.005), true)
	for i in 14:
		for v: float in [0.82, 0.76]:
			var at: Vector3 = on.call(0.13 + 0.74 * i / 13.0, v, 0.006)
			p.lathe_z("brass", at, 0.042, 0.012, 12)
			p.ball("brass", at + Vector3(0, 0, 0.012), 0.016, 7)
	return nm




# ------------------------------------------------------------------ the hay lane
static func _lane(z: Node3D) -> void:
	var k: Cd = z.k
	var P := PackedVector2Array([v2(-22.42, -13.6), v2(-18.9, -13.6), v2(-18.9, -5.0), v2(-5.0, -5.0), v2(-5.0, -1.36), v2(-22.42, -1.36)])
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
	var l := Cd.outline("round", 1.95, 2.5, 9)
	l[0] = Vector2(l[1].x * 0.94, 0.50)      # (its sides go down between the cart's own)
	l[l.size() - 1] = Vector2(l[l.size() - 2].x * 0.94, 0.50)
	for j in 9:
		var t := j / 8.0
		var s := pow(maxf(0.0, 1.0 - pow(absf(2.0 * t - 1.0), 4.0)), 0.5)
		var row := PackedVector3Array()
		for i in l.size():
			var q := l[i]
			row.append(Vector3(q.x * (0.80 + 0.20 * s) + 0.04 * sin(i * 2.0 + j), 0.96 + maxf(0.0, q.y - 0.52) * (0.35 + 0.65 * s) * (1.0 - 0.45 * smoothstep(0.5, 1.0, t)), lerpf(-2.62, -0.34, t)))
		load.append(row)
	for e: int in [0, 8]:      # (its two ends)
		var end := PackedVector3Array()
		end.resize((load[1] as PackedVector3Array).size())
		end.fill(Vector3(0.0, 1.02, -2.60 if e == 0 else -0.36))
		if e == 0:
			load.push_front(end)
		else:
			load.append(end)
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
	k.put(Shed.lantern(k, "wh", 0), Transform3D(Basis.IDENTITY, Vector3(-19.25, 3.3, -5.4)))
	z.omni(Vector3(-9.5, 3.3, -2.3), WARM, 1.8, 10.0, {"role": "eve", "by": 0.0, "nogi": true, "fog": 0.4})
	k.put(Shed.lantern(k, "wh", 0), Transform3D(Basis.IDENTITY, Vector3(-9.5, 3.4, -1.75)))
	z.thing({"id": "guard.hay.stack", "p": Vector3(c.x, 0.8, c.y + 1.2), "kind": "sit", "reach": 2.6})
	z.thing({"id": "guard.hay.cart", "p": at + Vector3(-1.4, 1.6, 0), "kind": "look", "reach": 4.0})
	z.thing({"id": "guard.hay.beast", "p": at + Vector3(1.5, 0.9, 0.3), "kind": "look", "reach": 3.0})


# ------------------------------------------------------------------ the hay gate (its stone is cd_shell_guard.gd's)
static func _gate(z: Node3D) -> void:
	var k: Cd = z.k
	k.sol_floor(Cd.rect2(-31.2, -10.9, -22.4, -7.5), 0.0)
	# what every load has left on the edges since the gate was cut
	var l := Cd.outline("round", 3.2, 4.15, 14)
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
	for q: Array in [[-23.4, 0.005, -7.98, 0.4], [-24.6, 0.005, -7.95, -0.9], [-24.9, 0.005, -7.93, 2.0], [-26.4, 0.005, -10.42, 2.6], [-28.2, 0.005, -10.40, 0.2], [-28.5, 0.005, -7.96, 1.2], [-29.6, 0.005, -10.44, -2.0]]:
		k.put(_sparrow(k), Transform3D(Basis(Vector3.UP, q[3]), Vector3(q[0], q[1], q[2])))
	for x: float in [-25.0, -28.4]:
		k.put(Shed.lantern(k, "wh", 2), Transform3D(Basis.IDENTITY, Vector3(x, 3.62, -9.2)))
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
