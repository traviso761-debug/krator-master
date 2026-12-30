extends RefCounted
## THE COURT OF CUPS (2026-12-24): a small white court that is played by water. A stair of eighty-one bowls, blue at the foot and white at the head, each let to
## overflow into the one below it, each tuned: the water comes from the tower by a pipe of its own, and the gardeners' boys lay a finger on it for a new tune.
## South of it, the valets' room, which is warm and has everybody's boots in it; and the room of what was given, where the chairs of eighteen kings stand in
## council round a milking stool. Axes: the zone's own (43, 4.5, 193): x east, z south, floors at 0.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Life := preload("res://citadel/cd_life.gd")
const Valets := preload("res://citadel/cd_cups_valets.gd")
const Given := preload("res://citadel/cd_cups_given.gd")
const DAY := Color(1.0, 0.97, 0.91)
const WARM := Color(1.0, 0.77, 0.49)
const SPRING := Vector2(1.0, -10.5)      # the stair of cups


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_court(z)
	_cups(z)
	Valets.draw(z)
	Given.draw(z)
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
