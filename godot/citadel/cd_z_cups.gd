extends RefCounted
## THE COURT OF CUPS (2026-12-24): a small white court that is played by water. A stair of eighty-one bowls, blue at the foot and white at the head, each let to
## overflow into the one below it, each tuned: the water comes from the tower by a pipe of its own, and the gardeners' boys lay a finger on it for a new tune.
## South of it, the valets' room, which is warm and has everybody's boots in it; and the room of what was given, where the chairs of eighteen kings stand in
## council round a milking stool. Axes: the zone's own (43, 4.5, 193): x east, z south, floors at 0.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Waiting := preload("res://citadel/cd_z_waiting.gd")
const Life := preload("res://citadel/cd_life.gd")
const DAY := Color(1.0, 0.97, 0.91)
const WARM := Color(1.0, 0.77, 0.49)
const SPRING := Vector2(1.0, -10.5)      # the stair of cups


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_court(z)
	_cups(z)
	_valets(z)
	_given(z)
	Life.carp(z, Vector3(SPRING.x, 0.40, SPRING.y), 11, {"ring": Vector2(3.30, 3.80), "size": Vector2(0.15, 0.25), "coats": [Life.GOLD, Life.RED, Life.RED, Life.RED_AND_WHITE], "deep": 0.10, "pace": 0.11})
	Life.flutter(z, 12, {"kinds": [Life.SWALLOWTAIL, Life.PALE, Life.FRITILLARY], "wide": Vector3(2.0, 1.4, 2.0)})
	z.bounce(Vector3(-9.0, 2.4, 11.8), Vector3(14.8, 5.6, 19.2), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(7.2, 2.4, 11.8), Vector3(16.4, 5.6, 19.2), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("airs", [{"box": AABB(Vector3(-16.2, -1.0, -22.2), Vector3(31.4, 21.0, 23.4)), "out": true, "exp": 1.0, "fog": 0.4}])
	z.set_meta("start", [Vector3(-1.0, 0.05, -20.6), 180.0])


# ------------------------------------------------------------------ the court
const FACE := {
	"bands": [[0.0, 0.14, "cu.gy"], [0.14, 1.20, "zell"], [1.20, 1.26, "cu.gy"], [1.26, 5.0, "pt.#a06258"], [5.0, 5.05, "trav"], [5.05, 5.8, "ink.b"], [5.8, 5.85, "trav"], [5.85, 99.0, "pt.#a06258"]],
	"frieze": {"ids": ["alph", "honey"], "y": 5.08, "h": 0.68, "key": "ink.b"},
	"door": {"h": {"orders": [[0.09, -0.05, "gilt"], [0.30, 0.05, "zell"], [0.07, 0.07, "gilt"]], "rev": "pt.wh"}, "s": {"orders": [[0.17, -0.025, "pt.bk"]], "rev": "pt.wh"}},
	"wall": []}

static func _court(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "cups.court")
	var poly: PackedVector2Array = r["poly"]
	# (blind windows in the old way: a black splayed frame, white shutters shut, an awning of pleated cloth)
	var shut := func(xs: Array, y: float) -> Array:
		var out: Array = []
		for x: float in xs:
			out.append({"x": x, "y": y, "w": 1.2, "h": 2.2, "head": "trap", "orders": [[0.24, -0.03, "pt.bk"]], "rev": "pt.bk", "fill": "lq.nv", "fill_d": 0.22})
		return out
	var tall := {0: 6.9, 1: 7.4, 2: 6.3, 3: 9.6}
	var ws := {0: [-11.4, -7.4, 6.4, 10.4, 13.6], 1: [-8.2, -3.0, 3.0, 8.2], 2: [-12.8, -1.6, 2.4, 12.0], 3: [-8.6, -4.0, 0.6]}
	for e in 4:
		var h: float = tall[e]
		var list: Array = shut.call(ws[e], 1.5)
		if e == 3:
			list.append_array(shut.call(ws[e], 6.5))
		var wall: Dictionary = Rooms.walls(z, r, FACE, {"only": [e], "h": h, "win": {e: list}})[e]
		_wall_pots(z, wall, e)
		Sets.on(z, r, e, func(L: float) -> void:
			for x: float in ws[e]:
				_awning(k, x, 3.95)
			# the head of the wall: a maroon band with gilt wheels, slates, a gilt line
			k.bx("pt.#37332e", -L * 0.5, h - 0.80, 0.0, L * 0.5, h - 0.10, 0.10, 0.0, "nb")
			k.bx("gilt", -L * 0.5, h - 0.82, 0.0, L * 0.5, h - 0.78, 0.13, 0.0, "nb")
			var n := roundi(L / 2.2)
			for j in n:
				k.put(k.wheel_part("bron", 8, 0.12), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.22), Vector3(-L * 0.5 + L * (j + 0.5) / n, h - 0.45, 0.11)))
			k.bx("cu.sl", -L * 0.5, h - 0.10, -0.6, L * 0.5, h + 0.02, 0.32, 0.0, "n")
			k.bx("cu.sl", -L * 0.5, h + 0.02, -0.6, L * 0.5, h + 0.16, 0.18, 0.0, "nb"))
	# the floor: a water of pebbles, wave behind wave in green and blue, and on it in white marble the rings that run out from the spring, as if it had just been touched: further and further
	# apart and thinner and thinner. A walk of white slabs for the litter
	k.sol_floor(poly, 0.0, 0.5)
	var c := SPRING
	var rad: Array = [4.6]      # (from an even one to the odd one after it lie the pebbles, and then the marble)
	while float(rad[-1]) < 24.0:
		var j := rad.size() / 2
		rad.append(float(rad[-1]) + 0.34 + 0.050 * j)
		rad.append(float(rad[-1]) + maxf(0.035, 0.150 - 0.006 * j))
	for j in range(1, rad.size()):
		var w := smoothstep(0.0, 9.0, float(j))
		var next := _ripple(rad[j], c, w)
		var prev := _ripple(rad[j - 1], c, smoothstep(0.0, 9.0, float(j - 1)))
		for q: PackedVector2Array in Cd.clip_band(prev, next, poly):
			k.flat("mb.wh" if j % 2 == 0 else "pb.scale", q, 0.0)
	var out := PackedVector2Array()      # (and between the first ring, which is round, and the pool, which has eight sides)
	var foot := PackedVector2Array()
	for i in 48:
		var a := TAU * i / 48.0
		out.append(c + v2(cos(a), sin(a)) * float(rad[0]))
		foot.append(c + v2(cos(a), sin(a)) * (4.44 * cos(PI / 8.0) / cos(a - roundf(a / (PI * 0.25)) * PI * 0.25)))
	k.band("slab", out, foot, -0.004)
	k.flat("slab", Cd.rect2(-3.0, -22.0, 1.0, -14.9), 0.012)
	k.flat("slab", Cd.rect2(-16.0, -1.8, -3.0, 0.99), 0.012)
	# four beds with a tree in each and everything under it in flower
	var beds := [[-10.6, -16.6, 2.4, "cherry", 0.62, ["flag", "coral", "bulb", "fern"]], [10.6, -16.8, 2.4, "maple", 0.66, ["firelily", "saffron", "fern", "iris"]], [-10.6, -6.4, 2.2, "arbutus", 0.6, ["blood", "bloom", "iris", "fern"]], [11.0, -4.6, 2.6, "cherry", 0.6, ["lobelia", "eve", "bulb", "fern"]]]
	for q: Array in beds:
		var at := v2(q[0], q[1])
		var R: float = q[2]
		var a := Cd.ring(8, R, at, PI / 8)
		k.prism("cu.gy", a, 0.0, 0.42, {"top": false})
		k.band("zell", a, Cd.ring(8, R - 0.28, at, PI / 8), 0.42)
		k.taper("cu.gy", Cd.ring(8, R - 0.28, at, PI / 8), 0.30, Cd.ring(8, R - 0.28, at, PI / 8), 0.42, {"top": false, "bot": false, "in": true})
		k.flat("soil", Cd.ring(8, R - 0.26, at, PI / 8), 0.36)
		k.sol_hull(_drum(at, R, 0.0, 0.42))
		var g: RefCounted = z.grow()
		g.put(q[3], Vector3(at.x, 0.36, at.y), INF, q[4])
		g.bed(q[5], Cd.ring(8, R - 0.5, at, PI / 8), 0.36, 0.52, {"s": 0.9})
		k.sol_cyl(Vector3(at.x, 0.3, at.y), 0.25, 2.4)
	# tubs of orange trees against the walls, blue and white
	for q: Array in [[-15.0, -20.8], [-6.0, -20.9], [5.0, -20.9], [14.0, -20.8], [14.0, -11.0], [13.9, 0.0], [2.6, 0.1], [-3.4, 0.1], [-14.9, -11.6]]:
		Sets.pot(z, {"c": Vector2.ZERO, "y": 0.0}, "topiary" if absf(float(q[0])) > 10.0 else "berry", q[0], q[1], 0.8, "gz.wh", "gz.nv", 0.15 if absf(float(q[0])) > 10.0 else 1.1)
	# seats in the sun, a rug, a tray; birds
	k.push(Transform3D(Basis.IDENTITY, Vector3(9.2, 0.0, -10.6)))
	k.put(Parts.rug(k, z.mats.call("pic", "rg.eye", 2.6, 3.9), 2.6, 3.9, "rp.nv"), Transform3D(Basis(Vector3.UP, 0.0), Vector3(0, 0.02, 0)))
	k.pop()
	Sets.round_seats(z, {"c": Vector2.ZERO, "y": 0.0}, 9.2, -10.6, 1.2, 5, ["sk.wh", "vt.nv", "da.tq"], 0.2, 0.7)
	Sets.tray(z, {"c": Vector2.ZERO, "y": 0.0}, 9.2, -10.6, ["fruit", "sweets"], {"r": 0.42, "h": 0.4, "ewer": true, "cups": 5})
	for q: Array in [["xanadu_common_bench", -14.9, -14.6, 90.0], ["xanadu_common_bench", -14.9, -8.6, 90.0], ["xanadu_court_birdcage", 6.6, -8.4, 20.0], ["xanadu_court_birdcage", 7.0, -13.0, 80.0], ["xanadu_court_nard_table", 12.2, -9.2, 80.0]]:
		z.prop(q[0], Vector3(q[1], 0.0, q[2]), deg_to_rad(q[3]))
	for q: Array in [[-3.6, -21.4], [1.6, -21.4], [-15.4, -2.4], [8.6, 0.4], [5.4, 0.4], [-10.4, 0.4]]:
		z.omni(Vector3(q[0], 2.8, q[1]), WARM, 0.9, 7.0, {"role": "eve", "by": 0.0, "fog": 0.4})
	z.thing({"id": "cups.birds", "p": Vector3(6.6, 1.4, -8.4), "kind": "look"})


## pots hung on a wall in rings of iron, a flower in each, the whole wall of them: three rows, clear of doors and windows
static func _wall_pots(z: Node3D, w: Dictionary, e: int) -> void:
	var k: Cd = z.k
	var g: RefCounted = z.grow()
	var L: float = w["L"]
	var fr: Transform3D = w["fr"]
	for row in 3:
		var y := 1.62 + 1.12 * row
		var n := int(L / 1.15)
		for j in n:
			var x := (j + (0.5 if row % 2 == 0 else 1.0)) * L / n
			if x > L - 0.5:
				continue
			var ok := true
			for op: Dictionary in w["ops"]:
				var lo := float(op.get("y", 0.0)) - 0.55
				if absf(x - float(op["s"])) < Rooms.half(op) + 0.42 and y > lo and y < lo + float(op["h"]) + 1.5:
					ok = false
			if not ok or (j * 7 + row * 3 + e) % 5 == 0:
				continue
			k.put(_wall_pot(k, ["gz.#1c2947", "gz.#bdb6a5", "terrw", "gz.#2a3c61"][(j + row * 2) % 4]), fr * Transform3D(Basis.IDENTITY, Vector3(x, y, 0.0)))
			g.put(["bulb", "poppy", "bloom", "lobelia", "coral", "trumpetflower", "daisy"][(j * 3 + row + e * 2) % 7], fr * Vector3(x, y + 0.10, 0.17), INF, 0.78)


static func _wall_pot(k: Cd, key: String) -> String:
	var nm := "wall_pot_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 0.17)))
	p.lathe(key, PackedVector2Array([v2(0.0, -0.13), v2(0.07, -0.13), v2(0.115, 0.05), v2(0.135, 0.12), v2(0.150, 0.125), v2(0.150, 0.15), v2(0.128, 0.15)]), 16)
	p.lathe("soil", PackedVector2Array([v2(0.13, 0.115), v2(0.0, 0.12)]), 12)
	p.tube("iron", PackedVector3Array([Vector3(-0.02, 0.06, -0.17), Vector3(-0.115, 0.06, -0.06), Vector3(-0.125, 0.06, 0.0), Vector3(-0.09, 0.06, 0.09), Vector3(0.0, 0.06, 0.127), Vector3(0.09, 0.06, 0.09), Vector3(0.125, 0.06, 0.0), Vector3(0.115, 0.06, -0.06), Vector3(0.02, 0.06, -0.17)]), 0.006, 4)
	p.pop()
	return nm


## a pleated awning over a window: its rail at height y
static func _awning(k: Cd, x: float, y: float) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(x, y, 0.0)))
	Parts.cloth(k, "sk.wh", 1.9, 0.75, 38, 4, func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * 1.9, -0.30 * v - 0.06 * pow(v, 6.0), 0.03 + 0.55 * v + 0.022 * sin(u * 62.0) * (0.4 + v)), true)
	Parts.cloth(k, "sk.nv", 1.92, 0.12, 38, 2, func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * 1.92, -0.33 - 0.10 * v, 0.585 + 0.022 * sin(u * 62.0) * 1.4), true)
	k.tube("beam", PackedVector3Array([Vector3(-0.97, 0.0, 0.03), Vector3(0.97, 0.0, 0.03)]), 0.018, 6, true)
	k.pop()


## the outline of a ring of the pavement: an octagon near the spring, a circle further out
static func _ripple(r: float, c: Vector2, round_: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for j in 64:
		var a := TAU * j / 64.0
		var s := fposmod(a + PI / 8.0, PI / 4.0) - PI / 8.0
		out.append(c + v2(cos(a), sin(a)) * r * lerpf(cos(PI / 8.0) / cos(s), 1.0, round_))
	return out


static func _drum(c: Vector2, r: float, y0: float, y1: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	for p in Cd.ring(8, r, c, PI / 8):
		out.append(Vector3(p.x, y0, p.y))
		out.append(Vector3(p.x, y1, p.y))
	return out


# ------------------------------------------------------------------ the stair of cups
static func _bowl(k: Cd, key: String) -> String:
	var nm := "tuned_" + key
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe(key, PackedVector2Array([v2(0.0, 0.0), v2(0.075, 0.0), v2(0.070, 0.025), v2(0.10, 0.045), v2(0.185, 0.10), v2(0.225, 0.175), v2(0.215, 0.178)]), 28)
	p.lathe(key, PackedVector2Array([v2(0.215, 0.178), v2(0.175, 0.105), v2(0.09, 0.055), v2(0.0, 0.05)]), 28, 0.0, TAU, true)
	p.lathe("gilt", PackedVector2Array([v2(0.226, 0.170), v2(0.229, 0.177), v2(0.222, 0.183), v2(0.214, 0.180)]), 28)
	p.lathe("wa.pool", PackedVector2Array([v2(0.208, 0.166), v2(0.0, 0.166)]), 24)
	return nm


static func _cups(z: Node3D) -> void:
	var k: Cd = z.k
	var c := SPRING
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0.0, c.y)))
	# the pool it stands in: an octagon, its coping of blue tile and white stone
	var rim := Cd.ring(8, 4.45, Vector2.ZERO, PI / 8)
	var ins := Cd.ring(8, 3.95, Vector2.ZERO, PI / 8)
	k.prism("zell", rim, 0.0, 0.44, {"top": false})
	k.prism("cal", Cd.ring(8, 4.52, Vector2.ZERO, PI / 8), 0.44, 0.52, {"bot": false, "top": false})
	k.band("cal", Cd.ring(8, 4.52, Vector2.ZERO, PI / 8), ins, 0.52)
	k.band("gilt", Cd.ring(8, 4.28, Vector2.ZERO, PI / 8), Cd.ring(8, 4.23, Vector2.ZERO, PI / 8), 0.523)
	for j in 8:
		var a := ins[j]
		var b := ins[(j + 1) % 8]
		k.quad("lake", Vector3(a.x, -0.3, a.y), Vector3(b.x, -0.3, b.y), Vector3(b.x, 0.52, b.y), Vector3(a.x, 0.52, a.y), Vector3(-(a.x + b.x), 0, -(a.y + b.y)).normalized())
		k.sol_hull(PackedVector3Array([Vector3(a.x, 0.0, a.y), Vector3(b.x, 0.0, b.y), Vector3(a.x, 0.52, a.y), Vector3(b.x, 0.52, b.y), Vector3(rim[j].x, 0.0, rim[j].y), Vector3(rim[(j + 1) % 8].x, 0.0, rim[(j + 1) % 8].y), Vector3(rim[j].x, 0.52, rim[j].y), Vector3(rim[(j + 1) % 8].x, 0.52, rim[(j + 1) % 8].y)]))
	k.flat("lake", ins, -0.3)
	k.flat("wa.pool", ins, 0.40)
	# five steps of white stone on eight sides, a gilt stair-fret on every riser, a row of bowls on every tread
	var tiers := [[3.05, 0.92, 24, "gz.nv"], [2.42, 1.36, 20, "gz.bl"], [1.82, 1.80, 16, "gz.sy"], [1.24, 2.24, 12, "gz.tq"], [0.70, 2.68, 8, "gz.wh"]]
	var y0 := -0.3
	var n0 := 0
	for q: Array in tiers:
		var rr: float = q[0]
		var y1: float = q[1]
		var n: int = q[2]
		var a := Cd.ring(8, rr, Vector2.ZERO, PI / 8)
		k.prism("cal", a, y0, y1, {"bot": false})
		for j in 8:
			var p0 := a[j]
			var p1 := a[(j + 1) % 8]
			k.push(Cd.wall_frame(p0, p1, Vector2.ZERO, 0.0) * Transform3D(Basis(Vector3.UP, PI), Vector3(p0.distance_to(p1), 0, 0)))
			var L := p0.distance_to(p1)
			var m := maxi(2, roundi(L / 0.44))
			for i in m:
				var x := L * (i + 0.5) / m
				var w := L / m * 0.46
				var yy := y1 - 0.34
				for t: Array in [[-w, 0.0, w, 0.05], [-w, 0.05, -w + w * 0.5, 0.24], [-w * 0.5, 0.05, 0.0, 0.17], [0.0, 0.05, w * 0.5, 0.11]]:
					k.bx("gz.nv", x + float(t[0]), yy + float(t[1]), 0.0, x + float(t[2]), yy + float(t[3]), 0.012, 0.0, "n")
			k.pop()
		var flat_r := rr * cos(PI / 8.0) - 0.30
		for j in n:
			var t := TAU * (j + 0.5) / n
			var s := fposmod(t + PI / 8.0, PI / 4.0) - PI / 8.0
			var R := flat_r / cos(s)
			var key: String = q[3]
			k.put(_bowl(k, key), Transform3D(Basis(Vector3.UP, t), Vector3(cos(t) * R, y1, sin(t) * R)))
			# what runs over: a thread of water to the tread, and over its edge
			var o := Vector3(cos(t), 0, sin(t))
			var lip := o * (R + 0.225) + Vector3(0, y1 + 0.17, 0)
			var foot := o * (R + 0.34) + Vector3(0, y1 - (0.44 if n0 > 0 else 0.50) + 0.17, 0)
			k.tube("wa.foam", PackedVector3Array([lip, lip.lerp(foot, 0.35) + o * 0.045 + Vector3(0, 0.05, 0), lip.lerp(foot, 0.7) + o * 0.03, foot]), [0.012, 0.007, 0.006, 0.009], 5)
			if n0 == 0 and j % 2 == 0:
				z.thing({"id": "cups.bowl", "p": (k.xf as Transform3D) * Vector3(cos(t) * R, y1 + 0.2, sin(t) * R), "kind": "use", "reach": 2.4, "note": j / 2, "quiet": j > 0})
		y0 = y1 - 0.02
		n0 += n
	# at the head the last of them, the largest, with the spring in it
	k.lathe("gz.wh", PackedVector2Array([v2(0.0, 2.68), v2(0.13, 2.68), v2(0.09, 2.76), v2(0.10, 2.80), v2(0.36, 2.94), v2(0.44, 3.06), v2(0.42, 3.07)]), 36)
	k.lathe("gz.wh", PackedVector2Array([v2(0.42, 3.07), v2(0.33, 2.96), v2(0.10, 2.86), v2(0.0, 2.85)]), 36, 0.0, TAU, true)
	k.lathe("gilt", PackedVector2Array([v2(0.442, 3.05), v2(0.447, 3.065), v2(0.42, 3.078)]), 36)
	k.lathe("wa.pool", PackedVector2Array([v2(0.40, 3.045), v2(0.0, 3.045)]), 30)
	k.tube("wa.foam", PackedVector3Array([Vector3(0, 3.03, 0), Vector3(0, 3.20, 0), Vector3(0.01, 3.27, 0.01)]), [0.045, 0.022, 0.004], 8, true)
	k.sol_hull(_drum(Vector2.ZERO, 3.05, 0.0, 0.92))
	k.sol_hull(_drum(Vector2.ZERO, 1.9, 0.92, 2.6))
	k.pop()
	var g: RefCounted = z.grow()
	for q: Array in [["pad", 3.5, 0.6], ["lotus", 3.5, 1.0], ["pad", 3.5, 2.7], ["pad", 3.45, 4.1], ["lotus", 3.5, 4.5], ["pad", 3.5, 5.6]]:
		g.put(q[0], Vector3(c.x + cos(q[2]) * float(q[1]), 0.42, c.y + sin(q[2]) * float(q[1])), INF, 0.7)
	z.thing({"id": "cups.stair", "p": Vector3(c.x, 1.6, c.y), "kind": "look", "reach": 6.0})


# ------------------------------------------------------------------ the valets
const YOLK := "lw.#a68d58"
const NIGHT := "lw.#3f619c"
static func _valets(z: Node3D) -> void:
	var k: Cd = z.k
	var head := v2(-13.0, 10.0)
	var hole := Sets.well(head, v2(0, -1), 1.4, 7.0, 12.0, 2.5)
	var st: Dictionary = (Waiting.PLAIN as Dictionary).duplicate(true)
	st["floor"] = {"key": "scrub", "wells": [hole]}
	st["bands"] = [[0.0, 0.12, "beam"], [0.12, 99.0, YOLK]]
	st["ceil"] = {"k": "beams", "beam": "beam.k", "bracket": "beam.k", "gold": "beam.k", "gap": 1.3, "board": "wd.#8f7434"}
	var r := Rooms.dress(z, "cups.valets", st, {"win": {2: [{"x": -2.6, "y": 1.5, "w": 1.3, "h": 1.7, "head": "trap", "orders": [[0.17, -0.02, "pt.bk"]], "rev": "pt.wh", "fill": "gl.frost", "fill_d": 0.4, "lamp": [DAY, 3.0, 15.0, 0.6]}, {"x": 2.6, "y": 1.5, "w": 1.3, "h": 1.7, "head": "trap", "orders": [[0.17, -0.02, "pt.bk"]], "rev": "pt.wh", "fill": "gl.frost", "fill_d": 0.4, "lamp": [DAY, 3.0, 15.0, 0.6]}]}})
	# a line of brass down the middle of the floor, up either end and over: on this side sleep the four who carry him, and on that the two who dress him
	var mid: float = (r["c"] as Vector2).x
	var box := Rect2(r["poly"][0], Vector2.ZERO)
	for q: Vector2 in r["poly"]:
		box = box.expand(q)
	for j in 4:
		var L: Dictionary = r["walls"][j]
		var half: float = float(L["L"]) * 0.5
		if j == 1:
			continue
		var x0 := 0.0 if j == 3 else (0.0 if j == 0 else half)      # (from its left end: the north wall runs from west to east, the south wall back)
		var x1: float = float(L["L"]) if j == 3 else x0 + half
		var holes: Array = []
		for op: Dictionary in L["ops"]:
			var c := float(op["s"])
			var g := Rooms.half(op) - 0.02
			if c + g > x0 and c - g < x1:
				holes.append(Cd.moved(Cd.grow(Cd.outline(str(op["head"]), float(op["w"]), float(op["h"]), int(op.get("n", 1))), g - float(op["w"]) * 0.5, false), v2(c, float(op.get("y", 0.0)))))
		k.push(L["fr"])
		k.skin(NIGHT, x0, x1, 0.12, 5.0, holes, 0.005)
		if j != 3:
			k.bx("brass", half - 0.022, 0.12, 0.0, half + 0.022, 5.0, 0.012, 0.0, "n")
		k.pop()
	k.flat("wd.#33508a", Cd.rect2(box.position.x, box.position.y, mid, box.end.y), 4.994, false)
	k.bx("brass", mid - 0.022, 0.0, box.position.y, mid + 0.022, 0.004, box.end.y, 0.0, "b")
	k.bx("brass", mid - 0.022, 4.985, box.position.y, mid + 0.022, 5.0, box.end.y, 0.0, "t")
	z.thing({"id": "cups.halves", "p": Vector3(mid, 1.7, box.position.y + 0.05), "kind": "look", "reach": 3.4})
	# down to the servants' hall
	Sets.flight(z, Vector3(head.x, 0.0, head.y), v2(0, -1), 1.4, 7.0, 12.0, {"key": "cu.gy", "wall": "pt.wh", "head": 2.5, "hung": true, "rail": "brass", "sides": [-1.0]})
	k.flat("cu.gy", Cd.rect2(-13.7, -3.02, -12.3, -1.99), -7.0)      # (the last metre of it, to the hall's own wall)
	k.flat("pt.wh", Cd.rect2(-13.7, -3.02, -12.3, -1.99), -4.5, false)
	for s: float in [-1.0, 1.0]:
		k.quad("pt.wh", Vector3(-13.0 + 0.7 * s, -7.0, -3.02), Vector3(-13.0 + 0.7 * s, -7.0, -1.99), Vector3(-13.0 + 0.7 * s, -4.5, -1.99), Vector3(-13.0 + 0.7 * s, -4.5, -3.02), Vector3(-s, 0, 0))
	k.sol_floor(Cd.rect2(-13.9, -3.1, -12.1, -1.9), -7.0, 0.3)
	Sets.well_rail(z, hole, 0.0)
	# six beds in cupboards, three a side, one over the drawers of the next man's things
	for j in 3:
		for s: float in [-1.0, 1.0]:
			if s < 0.0 and j == 0:
				continue
			var zz := 12.9 + 2.55 * j
			k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 * s), Vector3(-2.0 if s > 0.0 else -16.0, 0.0, zz)))
			_cupboard(k, ["#17241f", "#1b2030", "#33230f"][(j + int(s > 0.0)) % 3], j + int(s > 0.0) * 3)
			z.bed(Vector3(-0.02, 0.77, 0.55), Vector3.LEFT)
			k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(-2.0, 0.0, 10.35)))
	_cupboard(k, "#3f1511", 7)
	z.bed(Vector3(-0.02, 0.77, 0.55), Vector3.LEFT)
	k.pop()
	# the long table: boots, brushes, somebody's cards; a line of bells on springs, each with a colour under it
	Rooms.furnish(z, r, [["xanadu_common_table", 0.6, -4.4, 90.0], ["xanadu_common_table", 0.6, -2.5, 90.0], ["xanadu_common_bench", -0.4, -4.0, 90.0], ["xanadu_common_bench", 1.6, -4.2, 90.0], ["xanadu_common_hearth", -1.4, 8.6, 180.0], ["xanadu_common_chest", 3.0, 8.7, 180.0], ["xanadu_common_wall_shelves", 5.6, -8.7, 0.0], ["xanadu_common_robe_rack", 5.6, -7.0, -90.0], ["xanadu_common_stool", -0.4, 6.0, 20.0], ["xanadu_common_stool", -2.2, 6.3, 70.0], ["xanadu_common_low_table", -1.4, 5.2, 0.0]], {"lacquer": "wal", "gold": "brass", "cloth": "wo.#6d4a2c", "wood": "wal", "ceramic": "cu.#6f695e"})
	for j in 7:
		k.put(Sets.boots(k, "le." + ["#4a1d16", "#17120f", "#3a2a1a", "#2b1713", "#201d1e", "#5b3f27", "#33241a"][j]), Transform3D(Basis(Vector3.UP, 0.2 * sin(j * 2.0)), Rooms.p3(r, 3.0 + 0.42 * j, 0.0, -8.75)))
	k.put(Sets.boots(k, "go"), Transform3D(Basis(Vector3.UP, 0.4), Rooms.p3(r, 0.6, 0.80, -4.6)))
	Sets.on(z, r, 1, func(_L: float) -> void:
		k.bx("beam", -8.3, 2.6, 0.0, -3.7, 2.78, 0.05, 0.004, "n")
		for j in 9:
			var x := -8.05 + 0.51 * j
			k.bx("pt." + str(["go", "sf", "gr", "tq", "bl", "vi", "wh", "cr", "ma"][j]), x - 0.10, 2.62, 0.045, x + 0.10, 2.76, 0.056, 0.0, "n")
			k.tube("iron", PackedVector3Array([Vector3(x, 2.78, 0.03), Vector3(x, 2.92, 0.05), Vector3(x + 0.02, 2.98, 0.12), Vector3(x + 0.03, 2.92, 0.17)]), 0.006, 5)
			k.lathe_at("brass", v2(x + 0.03, 0.17), PackedVector2Array([v2(0.0, 2.92), v2(0.025, 2.91), v2(0.04, 2.85), v2(0.055, 2.82), v2(0.0, 2.825)]), 14))
	Sets.hung(z, r, "glass", 0.6, -3.6, 4.7, 1.9, 2.2, 11.0, {"shadow": true, "role": {}})
	Sets.hung(z, r, "glass", -3.2, 4.6, 4.7, 1.9, 2.4, 11.0, {"role": {}})
	z.probe(Rooms.p3(r, 0, 2.4, 0), Vector3(14.2, 5.2, 18.8), {"box": true, "interior": true, "off": Vector3(1.0, -0.6, 0)})
	z.thing({"id": "cups.bells", "p": Vector3(-2.2, 2.0, 5.8), "kind": "look"})
	z.thing({"id": "cups.boots", "p": Rooms.p3(r, 0.6, 0.95, -4.6), "kind": "look"})


## a bed in a painted cupboard, 2.4 long, 1.1 deep, drawers under it, a curtain half drawn; the back on the wall at the origin, front to +z
static func _cupboard(k: Cd, trim: String, seed_: int) -> void:
	k.bx("lq.#24130d", -1.22, 0.0, 0.0, 1.22, 0.62, 1.10, 0.0, "nb")
	k.bx("lq.#24130d", -1.22, 2.22, 0.0, 1.22, 2.55, 1.10, 0.0, "n")
	for s: float in [-1.0, 1.0]:
		k.bx("lq.#24130d", minf(s * 1.22, s * 1.06), 0.62, 0.0, maxf(s * 1.22, s * 1.06), 2.22, 1.10, 0.0, "ntb")
	k.quad("wal", Vector3(-1.06, 0.62, 0.03), Vector3(1.06, 0.62, 0.03), Vector3(1.06, 2.22, 0.03), Vector3(-1.06, 2.22, 0.03), Vector3(0, 0, 1))
	k.flat("lq." + trim, Cd.rect2(-1.06, 0.0, 1.06, 1.06), 2.22, false)
	for q: Array in [[-1.224, 2.52, 1.224, 2.60, 1.16], [-1.224, 2.18, 1.224, 2.24, 1.12], [-1.224, 0.58, 1.224, 0.64, 1.12]]:
		k.bx("bron", q[0], q[1], 0.0, q[2], q[3], q[4], 0.0, "n")
	for j in 3:
		var x := -0.80 + 0.80 * j
		k.bx("lq." + trim, x - 0.36, 0.10, 1.095, x + 0.36, 0.52, 1.112, 0.004, "n")
		k.lathe_z("bron", Vector3(x, 0.31, 1.12), 0.03, 0.02, 12)
		k.bx("lq." + trim, x - 0.36, 2.28, 1.095, x + 0.36, 2.48, 1.112, 0.004, "n")
	k.put(Parts.cushion(k, "mu.cm", 2.06, 0.98, 0.14, "mu.cm"), Transform3D(Basis.IDENTITY, Vector3(0, 0.62, 0.55)))
	k.put(Parts.cushion(k, ["ab.blue", "ab.gold", "ab.red", "ab.green"][seed_ % 4], 1.35, 1.00, 0.11), Transform3D(Basis(Vector3.UP, 0.03 * sin(seed_ * 3.0)), Vector3(-0.32, 0.72, 0.56)))
	k.put(Parts.pillow(k, "mu.wh", 0.66, 0.38, 0.13), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0.79, 0.755, 0.54)))
	Parts.cloth(k, "da." + trim, 0.95, 1.52, 24, 8, func(u: float, v: float) -> Vector3:
		return Vector3(-1.03 + 0.62 * u + (0.02 * sin(v * 5.0)), 2.18 - 1.50 * v, 1.02 + 0.035 * sin(u * 34.0) * (0.6 + 0.4 * v)), true)
	k.tube("brass", PackedVector3Array([Vector3(-1.06, 2.17, 1.02), Vector3(1.06, 2.17, 1.02)]), 0.010, 6)
	k.sol_box(-1.22, 0.0, 0.0, 1.22, 0.74, 1.10)
	k.sol_box(-1.22, 0.74, 0.0, -1.06, 2.5, 1.10)
	k.sol_box(1.06, 0.74, 0.0, 1.22, 2.5, 1.10)


# ------------------------------------------------------------------ the room of what was given
## for a man who will not stand if he can sit, eighteen kings had the same idea
const CHAIRS := ["voth_court_sun_throne", "iziz_vassal_governor_throne", "br_court_quetzal_council_throne", "kimr_court_hawrog_skull_throne", "korona_court_tepui_whistle_throne", "tabisti_court_ahedman_throne_divan",
	"ria_sovereign_throne", "vrivolci_hero_council_throne", "pirates_ruephus_catamaran_throne", "ext_porcelain_rib_throne", "dv_throne_mepe", "fellgang_court_horned_seat", "coyote_court_runnerbird_throne_bench", "guari_court_bench_throne", "hykkousoi_court_nacre_throne",
	"yuni_court_hyperboloid_throne", "yonni_court_twin_throne", "islander_buffalo_horn_chief_stool"]

const RUNNERS := ["kl.brown", "ab.blue", "rd.madder", "kl.hen", "ab.green", "kl.sadu", "rd.plum", "ab.red", "kl.awayo", "rd.sea", "kl.cold", "ab.gold"]
static func _given(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "cups.given")
	var m: Vector2 = r["c"]
	var pane := Cd.ring(8, 1.7, m, PI / 8)
	r = Rooms.dress(z, "cups.given", {
		"floor": {"key": "laid.cal", "border": [[0.55, "porph"], [0.03, "brass"]]},
		"bands": [[0.0, 0.25, "porph"], [0.25, 99.0, "ta.ma"]], "wall_h": 5.0,
		"door": {"h": {"orders": [[0.08, -0.05, "gilt"], [0.20, 0.05, "ta.bk"]], "rev": "ta.ma"}}, "wall": [], "ceil": {"k": "none"}})
	Rooms.flat_hole(k, "ta.ma", r["poly"], pane, 5.0, false)
	k.push(Transform3D(Basis.IDENTITY, Vector3(m.x, 0, m.y)))
	for j in 8:
		var a := (pane[j] - m)
		var b := (pane[(j + 1) % 8] - m)
		k.quad("pt.wh", Vector3(a.x, 5.0, a.y), Vector3(b.x, 5.0, b.y), Vector3(b.x, 6.4, b.y), Vector3(a.x, 6.4, a.y), Vector3(-(a.x + b.x), 0, -(a.y + b.y)).normalized())
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 6.3, 0)))
	k.plate("gl.frost", Cd.moved(Cd.outline("oct", 3.6, 3.6), v2(0, -1.8)), 0.0)
	k.pop()
	k.sweep("gilt", Cd.ring(8, 1.7, Vector2.ZERO, PI / 8), PackedVector2Array([v2(0.09, 0.0), v2(0.09, -0.07), v2(0.0, -0.10), v2(-0.05, 0.0)]), 5.0, {"closed": true, "flip": true})
	k.pop()
	Rooms.shade_top(z, r["poly"], 6.6)
	z.spot(Vector3(m.x, 6.2, m.y), Vector3(m.x, 0.0, m.y), DAY, 1.9, 11.0, 49.0, {"role": "day", "shadow": true, "size": 0.9, "att": 0.6, "edge": 1.4, "fog": 0.7, "spec": 0.0, "name": "Stool", "gi": 5.0})
	z.omni(Vector3(m.x, 4.6, m.y), WARM, 0.8, 12.0, {"role": "eve", "by": 0.0, "gi": 1.4})
	# in council, on the spokes of a red wheel, about a milking stool
	var n := CHAIRS.size()
	for j in n:
		var a := PI * 0.5 + TAU * (j + 0.5) / n
		var d := v2(cos(a), sin(a))
		var e := pow(pow(absf(d.x) / 6.1, 4.0) + pow(absf(d.y) / 7.5, 4.0), -0.25)
		var p := m + d * e
		if p.distance_to(v2(7.0, 2.6)) < 2.3:
			continue
		k.push(Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)), Vector3(m.x, 0, m.y)))
		var far := e - 0.86
		k.put(Parts.rug(k, RUNNERS[j % RUNNERS.size()], 0.58, far - 2.12, "wo.#1c1512", "wo.#8f8468"), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.0, (far + 2.12) * 0.5)))
		k.bx("blk", -0.95, 0.0, e - 0.85, 0.95, 0.14, e + 0.85, 0.01, "b")
		k.bx("brass", -0.16, 0.03, e - 0.862, 0.16, 0.11, e - 0.848, 0.0, "s")
		k.sol_box(-0.95, 0.0, e - 0.85, 0.95, 1.1, e + 0.85)
		k.pop()
		if j % 2 == 0:
			z.omni(Vector3(p.x - d.x * 0.9, 2.7, p.y - d.y * 0.9), WARM, 0.75, 3.6, {"gi": 0.5, "fog": 0.0, "spec": 0.8})
		if j == 11:      # one is not to be looked at yet
			_sheeted(k, Vector3(p.x, 0.14, p.y), atan2(-d.x, -d.y))
			z.thing({"id": "cups.sheet", "p": Vector3(p.x, 1.2, p.y), "kind": "look"})
		else:
			var s := 0.80 if j == 0 else 1.0
			z.prop(CHAIRS[j], Vector3(p.x, 0.14, p.y), atan2(-d.x, -d.y), s)
			z.thing({"id": "cups.chair." + CHAIRS[j], "p": Vector3(p.x, 1.0, p.y), "kind": "look", "reach": 2.2})
	k.push(Transform3D(Basis(Vector3.UP, 0.4), Vector3(m.x, 0, m.y)))
	k.lathe("porph", PackedVector2Array([v2(1.62, 0.0), v2(1.62, 0.003), v2(1.58, 0.003)]), 56)
	k.lathe("felt.b", PackedVector2Array([v2(0.62, 0.0), v2(0.62, 0.010), v2(0.61, 0.014), v2(0.0, 0.014)]), 32)
	k.lathe("beam", PackedVector2Array([v2(0.0, 0.33), v2(0.13, 0.33), v2(0.15, 0.35), v2(0.15, 0.37), v2(0.12, 0.375), v2(0.0, 0.362)]), 20)
	for j in 3:
		var a := TAU * j / 3.0
		k.tube("beam", PackedVector3Array([Vector3(cos(a) * 0.17, 0.012, sin(a) * 0.17), Vector3(cos(a) * 0.08, 0.34, sin(a) * 0.08)]), 0.017, 8)
	k.pop()
	z.thing({"id": "cups.stool", "p": Vector3(m.x, 0.4, m.y), "kind": "sit"})
	z.probe(Rooms.p3(r, 0, 2.4, 0), Vector3(15.8, 5.2, 18.8), {"box": true, "interior": true, "off": Vector3(0, -0.6, 0)})


## a chair under a dust sheet
static func _sheeted(k: Cd, p: Vector3, yaw: float) -> void:
	k.push(Transform3D(Basis(Vector3.UP, yaw), p))
	var form := func(x: float, zz: float) -> float:
		var back := smoothstep(0.62, 0.50, absf(x)) * smoothstep(-0.62, -0.50, zz) * smoothstep(-0.18, -0.30, zz)
		var seat := smoothstep(0.74, 0.60, absf(x)) * smoothstep(-0.70, -0.55, zz) * smoothstep(0.68, 0.52, zz)
		var horn := 0.0
		for s: float in [-1.0, 0.0, 1.0]:
			horn += (0.42 if s == 0.0 else 0.62) * exp(-(pow(x - s * 0.40, 2.0) + pow(zz + 0.40, 2.0)) * 60.0)
		return maxf(0.56 * seat, 1.55 * back) + horn
	var rows: Array = []
	for i in 41:
		var row := PackedVector3Array()
		for j in 41:
			var x := -1.05 + 2.10 * j / 40.0
			var zz := -0.95 + 1.90 * i / 40.0
			var y: float = form.call(x, zz)
			var out := maxf(absf(x) / 0.72, absf(zz) / 0.68)
			var fold := 0.05 * sin(atan2(zz, x) * 17.0) * smoothstep(0.8, 1.3, out)
			row.append(Vector3(x * (1.0 - fold), maxf(0.02 + 0.02 * absf(sin(x * 9.0 + zz * 7.0)), y), zz * (1.0 - fold)))
		rows.append(row)
	k.sheet("mu.wh", rows, false, -1.0, true)
	k.pop()
