extends RefCounted
## THE ROOM OF GIFTS (second draft, 2026-12-27). It had been an antique dealer's shop. Now it is what a hundred and ninety-four years of presents would come to: walls of leaf laid
## square by square and rubbed red where envoys have leaned waiting, a floor kept clear down the middle for whoever brings the next one, and on both sides what nobody has got round to
## unpacking: crates with the straw still in them, a cape of feathers, a block of salt, carpets in their ropes; and in the corner a thing as high as the lamp, sewn up in felt.
## Axes: the Wheel House's own.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const WARM := Color(1.0, 0.77, 0.49)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "wheel.gold", {
		"floor": {"key": "blk", "border": [[0.30, "mb.go"], [0.04, "brass"]]},
		"bands": [[0.0, 0.20, "blk"], [0.20, 0.26, "gilt", 0.02], [0.26, 99.0, "leafg.w"]],
		"door": {"g": {"orders": [[0.07, -0.05, "gilt"], [0.24, 0.05, "mi.g"], [0.06, 0.06, "gilt"]], "rev": "ta.go"}, "h": {"orders": [[0.07, -0.05, "gilt"], [0.24, 0.05, "mi.g"], [0.06, 0.06, "gilt"]], "rev": "ta.cr"}},
		"wall": [{"what": "niche", "w": 1.05, "h": 2.6, "y": 1.35, "head": "ogee", "gap": 0.55, "orders": [[0.05, -0.03, "gilt"], [0.09, 0.05, "lq.cr"]], "niche": {"back": "vt.cr", "hood": ["gilt", "lq.cr"], "edge": "gilt", "deep": 0.14, "tiers": 4, "cells": 5, "floor": "blk"}}],
		"corn": {"steps": ["lq.cr", "lq.ox"], "n": 3, "dx": 0.15, "dy": 0.16, "gold": "gilt"},
		"ceil": {"k": "coffer", "keys": ["lq.cr", "gilt", "mi.g", "gilt"], "cell": 1.5, "deep": 0.36}})
	_niches(z, r)
	Sets.carpet(z, r, "rg.suna", 4.5, 3.0, 0.0, -2.95, 90.0, "rp.cr")
	Sets.carpet(z, r, "rg.sunb", 4.5, 3.0, 0.0, 2.10, 90.0, "rp.cr")
	# the tree of birds on its block, by itself
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, -4.6, 0, -3.7)))
	k.prism("blk", Cd.ring(8, 1.05, Vector2.ZERO, PI / 8), 0.0, 0.40)
	k.band("gilt", Cd.ring(8, 1.06, Vector2.ZERO, PI / 8), Cd.ring(8, 1.00, Vector2.ZERO, PI / 8), 0.403)
	k.put(tree_of_birds(k), Transform3D(Basis.IDENTITY, Vector3(0, 0.40, 0)))
	k.sol_cyl(Vector3.ZERO, 1.05, 2.6)
	k.pop()
	z.omni(Rooms.p3(r, -3.7, 2.9, -2.7), WARM, 0.8, 4.5, {"gi": 1.0, "spec": 1.0})
	# the giant from Yuni
	k.push(Transform3D(Basis.IDENTITY, Rooms.p3(r, 4.5, 0, -3.6)))
	k.put(giant(k), Transform3D.IDENTITY)
	k.sol_cyl(Vector3.ZERO, 0.42, 1.3)
	k.sol_cyl(Vector3(0, 1.3, 0), 1.10, 1.2)
	k.pop()
	z.omni(Rooms.p3(r, 3.2, 2.9, -2.4), WARM, 0.55, 4.0, {"gi": 0.8, "spec": 1.4})
	# what has never been opened
	k.push(Transform3D(Basis(Vector3.UP, 0.55), Rooms.p3(r, -6.02, 0.0, -5.35)))
	k.bx("scrub", -0.62, 0.0, -0.46, -0.44, 0.12, 0.46, 0.008, "b")
	k.bx("scrub", 0.44, 0.0, -0.46, 0.62, 0.12, 0.46, 0.008, "b")
	k.put(Shed.shroud(k, "gift_sewn", [[2.86, 0.10, 0.07, 2.4, 0.10, 0.0], [2.80, 0.24, 0.19, 2.6, 0.10, 0.0], [2.42, 0.40, 0.27, 2.8, 0.06, 0.0], [2.05, 0.60, 0.34, 3.0, -0.03, 0.0], [1.72, 0.50, 0.33, 2.8, -0.05, 0.0], [1.18, 0.62, 0.40, 3.0, 0.0, 0.02],
		[0.72, 0.55, 0.42, 3.2, 0.0, 0.02], [0.18, 0.62, 0.43, 3.4, 0.0, 0.0], [0.0, 0.60, 0.42, 3.4, 0.0, 0.0]], {"seed": 417, "key": "sheet.d", "hem": 0.0, "n": 44, "cord": [2.34, 1.70, 1.16, 0.46], "tag": true}), Transform3D(Basis.IDENTITY, Vector3(0, 0.10, 0)))
	k.sol_box(-0.62, 0.0, -0.46, 0.62, 2.9, 0.46)
	k.pop()
	# by the west wall, half out of its crate: a jar as high as a child; the lid leans where they set it down
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.05), Rooms.p3(r, -5.98, 0.0, 2.55)))
	k.put(crate(k, 1.75, 0.86, 0.72, 5), Transform3D.IDENTITY)
	k.push(Transform3D(Basis(Vector3(0.25, 0, 1).normalized(), 0.62), Vector3(0.32, 0.50, 0.02)))
	k.put(Parts.painted_jar(k, 0.92), Transform3D(Basis(Vector3.UP, 0.4), Vector3(0, -0.10, 0)))
	k.pop()
	k.put(lid(k, 1.75, 0.86), Transform3D(Basis(Vector3.UP, PI * 0.5) * Basis(Vector3.RIGHT, -1.24), Vector3(-1.06, 0.02, 0.30)))
	k.sol_box(-1.16, 0.0, -0.45, 0.89, 0.80, 0.45)
	k.pop()
	# carpets as they came over the pass
	k.put(rolls(k), Transform3D(Basis(Vector3.UP, 0.10), Rooms.p3(r, -2.55, 0.0, 5.62)))
	k.push(Transform3D(Basis(Vector3.UP, 0.10), Rooms.p3(r, -2.55, 0.0, 5.62)))
	k.sol_box(-0.98, 0.0, -0.36, 0.98, 0.50, 0.36)
	k.pop()
	# by the east wall: the feathers, a block of salt on sacking, cloth by the bolt
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 - 0.12), Rooms.p3(r, 6.02, 0.0, 1.95)))
	k.put(cape(k), Transform3D.IDENTITY)
	k.sol_box(-0.55, 0.0, -0.30, 0.55, 1.9, 0.34)
	k.pop()
	z.omni(Rooms.p3(r, 4.9, 2.7, 1.7), WARM, 0.55, 3.6, {"gi": 0.8, "spec": 0.8})
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 + 0.20), Rooms.p3(r, 6.10, 0.0, 3.85)))
	k.put(salt(k), Transform3D.IDENTITY)
	k.sol_box(-0.50, 0.0, -0.36, 0.50, 0.95, 0.36)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, PI + 0.04), Rooms.p3(r, 2.75, 0.0, 5.62)))
	k.put(bolts(k), Transform3D.IDENTITY)
	k.sol_box(-0.95, 0.0, -0.30, 0.95, 0.85, 0.32)
	k.pop()
	Rooms.furnish(z, r, [["xanadu_common_ancient_clock", 4.75, 5.15, -150.0], ["lizardmen_court_egg_cradle", -4.6, 5.0, 150.0], ["islander_hikau_ancestor_shrine_cabinet", 2.75, -5.7, 0.0]])
	Sets.hung(z, r, "cords", 0.0, 0.0, 6.7, 2.7, 1.9, 9.0, {"r": 0.62, "n": 21, "key": "gilt", "shadow": true, "role": {}})
	for q: Array in [[0, -3.1], [0, 4.2], [2, -3.3], [2, 3.3]]:
		Sets.arm(z, r, q[0], q[1], 2.35, 0.45, 4.5, {"role": {}})
	z.probe(Rooms.p3(r, 0, 3.2, 0), Vector3(14.2, 6.8, 12.7), {"box": true, "interior": true, "off": Vector3(0, -1.0, 1.0)})
	z.thing({"id": "wheel.tree", "p": Rooms.p3(r, -4.6, 1.8, -3.7), "kind": "use", "reach": 2.6})
	z.thing({"id": "wheel.globe", "p": Rooms.p3(r, 4.5, 1.9, -3.6), "kind": "look", "reach": 2.8})
	z.thing({"id": "wheel.egg", "p": Rooms.p3(r, -4.6, 0.6, 5.0), "kind": "look"})
	z.thing({"id": "wheel.clock", "p": Rooms.p3(r, 4.75, 1.2, 5.15), "kind": "look"})
	z.thing({"id": "wheel.sewn", "p": Rooms.p3(r, -5.75, 1.6, -5.05), "kind": "look", "reach": 3.0})
	z.thing({"id": "wheel.cape", "p": Rooms.p3(r, 5.85, 1.3, 1.95), "kind": "look", "reach": 2.4})
	z.thing({"id": "wheel.salt", "p": Rooms.p3(r, 6.0, 0.7, 3.85), "kind": "look", "reach": 2.2})


## one gift to a niche, and none like the next
static func _niches(z: Node3D, r: Dictionary) -> void:
	Sets.niches(z, r, func(j: int, u: Dictionary) -> void:
		z.k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, -0.18)))
		_gift(z.k, j, float(u["w"]))
		z.k.pop())


static func _gift(k: Cd, j: int, w: float) -> void:
	var at := Transform3D(Basis(Vector3.UP, 0.35 * sin(j * 2.6)), Vector3(0, 0, -0.17))
	match j % 8:
		0:
			k.put(Parts.ewer(k, 0.52, "silv"), at)
		1:      # knots, from over the mountains: somebody's reckoning
			k.put(Craft.quipu(k, w * 0.66, 0.95, 31 + j, ["wo.#7a2f22", "wo.#b5852f", "wo.#2c4a5e", "wo.#cfc3a4"]), Transform3D(Basis.IDENTITY, Vector3(0, 1.45, -0.20)))
		2:
			k.put(Parts.jar(k, 0.58, "gz.#7fa89a", "gz.#5c7f73"), at)
		3:
			k.put(Sets.perch(k, "gz.tq"), at * Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 1.35), Vector3.ZERO))
		4:      # bowls, one in the other
			for q in 5:
				k.put(Parts.cup(k, "gz.#d9d2bd" if q % 2 else "gz.#2a4a7c", 0.10 + 0.006 * (4 - q)), Transform3D(Basis.IDENTITY, Vector3(0.0, 0.028 * q, -0.17)))
		5:
			k.put(Parts.jar(k, 0.66, "lq.ox", "gilt"), at)
		6:      # a horn as long as an arm, on two rests
			var pts := PackedVector3Array()
			var fat := []
			for q in 12:
				var t := q / 11.0
				pts.append(Vector3(lerpf(-0.36, 0.34, t), 0.17 + 0.24 * t * t, -0.17))
				fat.append(lerpf(0.058, 0.010, t))
			k.tube("horn", pts, fat, 14, true)
			k.bx("gilt", -0.25, 0.0, -0.20, -0.22, 0.13, -0.14, 0.004, "b")
			k.bx("gilt", 0.08, 0.0, -0.20, 0.11, 0.20, -0.14, 0.004, "b")
		_:
			k.put(Parts.ewer(k, 0.44, "copr"), at)
			k.put(Parts.cup(k, "copr", 0.10), Transform3D(Basis.IDENTITY, Vector3(w * 0.24, 0, -0.12)))


## a crate of rough boards w long, d deep, h high, open, full of straw that is coming out of it
static func crate(k: Cd, w: float, d: float, h: float, seed_: int) -> String:
	var nm := "crate_%d_%d_%d_%d" % [roundi(w * 100), roundi(d * 100), roundi(h * 100), seed_]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var rng := RandomNumberGenerator.new()
	rng.seed = 60 + seed_
	var n := 4
	for s: float in [-1.0, 1.0]:
		for j in n:
			var y0 := h * j / n + 0.004
			var y1 := h * (j + 1) / n - rng.randf_range(0.004, 0.012)
			var a := rng.randf_range(0.0, 0.03)
			p.bx("wal.p", -w * 0.5 - a, y0, s * d * 0.5 - 0.011, w * 0.5 + rng.randf_range(0.0, 0.03), y1, s * d * 0.5 + 0.011, 0.003, "")
			p.bx("wal.p", s * (w * 0.5 - 0.035) - 0.011, y0, -d * 0.5 + 0.011, s * (w * 0.5 - 0.035) + 0.011, y1, d * 0.5 - 0.011, 0.003, "ns")
		for x: float in [-w * 0.30, w * 0.30]:
			p.bx("oak", x - 0.045, 0.0, s * (d * 0.5 + 0.022) - 0.011, x + 0.045, h + 0.004, s * (d * 0.5 + 0.022) + 0.011, 0.003, "b")
			for y: float in [0.12, 0.42, 0.72, 0.92]:
				p.ball("fe", Vector3(x + rng.randf_range(-0.02, 0.02), h * y, s * (d * 0.5 + 0.034)), 0.006, 6, 1.0)
		var loop := PackedVector3Array()      # a rope to carry it by
		for i in 9:
			var t := i / 8.0
			loop.append(Vector3(s * (w * 0.5 - 0.02 + 0.055 * sin(PI * t)), h * 0.66 - 0.16 * sin(PI * t), lerpf(-0.13, 0.13, t)))
		p.tube("rope", loop, 0.011, 7)
	p.flat("scrub.d", Cd.rect2(-w * 0.5 + 0.03, -d * 0.5, w * 0.5 - 0.03, d * 0.5), 0.03)
	# the straw: a heap that the packers pressed down and that has risen again
	var rows: Array = []
	for i in 9:
		var row := PackedVector3Array()
		for j in 15:
			var u := j / 14.0 * 2.0 - 1.0
			var v := i / 8.0 * 2.0 - 1.0
			var up := (1.0 - pow(absf(u), 3.0)) * (1.0 - pow(absf(v), 3.0))
			row.append(Vector3(u * (w * 0.5 - 0.05), h * 0.74 + 0.20 * up + rng.randf_range(-0.022, 0.022), v * (d * 0.5 - 0.015)))
		rows.append(row)
	p.sheet("straw.k", rows, false, -1.0)
	for j in 150:
		var x := rng.randf_range(-0.98, 0.98) * w * 0.5
		var zz := rng.randf_range(-0.98, 0.98) * d * 0.5
		var a := rng.randf() * TAU
		var L := rng.randf_range(0.10, 0.30)
		var q := Vector3(x, h * 0.86 + 0.07 * rng.randf(), zz)
		var e := q + Vector3(cos(a), rng.randf_range(-0.25, 0.55), sin(a)) * L
		p.tube("straw.b", PackedVector3Array([q, (q + e) * 0.5 + Vector3(0, 0.025, 0), e]), 0.0024, 3)
	for j in 70:      # and what has fallen by the side
		var s := 1.0 if rng.randf() < 0.75 else -1.0
		var q := Vector3(rng.randf_range(-0.62, 0.62) * w, 0.004 + 0.012 * rng.randf(), s * (d * 0.5 + 0.03 + 0.34 * pow(rng.randf(), 1.8)))
		var a := rng.randf() * TAU
		p.tube("straw.b", PackedVector3Array([q, q + Vector3(cos(a), 0.05 * rng.randf(), sin(a)) * rng.randf_range(0.08, 0.24)]), 0.0024, 3)
	return nm


## its lid: lies in x and z, its boards along x
static func lid(k: Cd, w: float, d: float) -> String:
	var nm := "cratelid_%d_%d" % [roundi(w * 100), roundi(d * 100)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	for j in 5:
		p.bx("wal.p", -w * 0.5 + 0.012 * sin(j * 3.1), 0.0, d * (j / 5.0) + 0.004, w * 0.5 + 0.012 * cos(j * 2.3), 0.021, d * ((j + 1) / 5.0) - 0.006, 0.003, "")
	for x: float in [-w * 0.32, w * 0.32]:
		p.bx("scrub.d", x - 0.05, 0.021, 0.02, x + 0.05, 0.042, d - 0.02, 0.003, "b")
	return nm


## six carpets in their ropes, three and two and one
static func rolls(k: Cd) -> String:
	if k.has_part("gift_rolls"):
		return "gift_rolls"
	var p := k.piece("gift_rolls")
	const R := 0.115
	var at := [v2(-0.235, R), v2(0.0, R), v2(0.236, R), v2(-0.117, R * 2.74), v2(0.119, R * 2.74), v2(0.003, R * 4.46)]
	var keys := ["rp.#6e2a22", "rp.#23364e", "rp.#8a6a2c", "rp.#4d5a34", "rp.#7a3a4c", "rp.#5c3b22"]
	for j in 6:
		var c: Vector2 = at[j]
		var x0 := -0.90 + 0.05 * sin(j * 2.7)
		var x1 := 0.90 + 0.05 * cos(j * 1.9)
		p.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, c.y, c.x)))
		p.lathe_z(str(keys[j]), Vector3(0, 0, x0), R - 0.002, x1 - x0, 24)
		for e: float in [x0, x1]:      # the end shows how it is wound
			var sp := PackedVector3Array()
			for i in 64:
				var t := i / 63.0
				var a := t * TAU * 5.0 + j
				sp.append(Vector3(cos(a), sin(a), 0) * lerpf(0.012, R - 0.008, t) + Vector3(0, 0, e + (0.003 if e > 0 else -0.003)))
			p.tube("wo.#c9bda0", sp, 0.0034, 4)
		p.pop()
		for x: float in [-0.52, 0.02, 0.55]:
			var loop := PackedVector3Array()
			for i in 17:
				var a := TAU * i / 16.0
				loop.append(Vector3(x + 0.02 * sin(a * 2.0 + j), c.y + cos(a) * (R + 0.004), c.x + sin(a) * (R + 0.004)))
			p.tube("rope", loop, 0.0065, 5)
	return "gift_rolls"


## A cape of feathers from the forests under the eastern mountains, on a stand: yellow, with stepped crosses in blue and red, black at the hem. Every feather is there. It looks to +z
static func cape(k: Cd) -> String:
	if k.has_part("gift_cape"):
		return "gift_cape"
	var p := k.piece("gift_cape")
	p.lathe("wal", PackedVector2Array([v2(0.24, 0.0), v2(0.25, 0.02), v2(0.18, 0.05), v2(0.05, 0.08), v2(0.026, 0.14), v2(0.022, 1.52), v2(0.0, 1.54)]), 20)
	p.tube("wal", PackedVector3Array([Vector3(-0.36, 1.44, -0.03), Vector3(-0.18, 1.52, 0.0), Vector3(0.18, 1.52, 0.0), Vector3(0.36, 1.44, -0.03)]), 0.018, 8, true)
	# where a place on it is: a round it (from the left edge by the back... it hangs with its back to the room), t down it
	var skin := func(a: float, t: float) -> Vector3:
		var w := lerpf(0.15, 0.62, pow(t, 0.72))
		var dd := lerpf(0.10, 0.30, pow(t, 0.8))
		var f := 1.0 + 0.055 * t * sin(a * 9.0)
		return Vector3(-cos(a) * w * f, lerpf(1.56, 0.36, t) - 0.05 * pow(absf(cos(a)), 2.0) * (1.0 - t), sin(a) * dd * f - 0.02)
	const ROWS := 26
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in ROWS:
		var t := (i + 0.5) / ROWS
		var n := roundi(lerpf(12.0, 44.0, t))
		for j in n:
			var u := (j + (0.5 if i % 2 else 0.0) + 0.25) / (n + 0.5)
			var a := lerpf(-0.10, PI + 0.10, u)
			var c: Vector3 = skin.call(a, t)
			var dn := ((skin.call(a, minf(1.0, t + 0.03)) as Vector3) - (skin.call(a, maxf(0.0, t - 0.03)) as Vector3)).normalized()
			var sd := ((skin.call(a + 0.03, t) as Vector3) - (skin.call(a - 0.03, t) as Vector3)).normalized()
			var nn := sd.cross(dn).normalized()
			if nn.z < 0.0 and sin(a) > 0.3 or nn.dot(Vector3(-cos(a), 0, sin(a))) < 0.0:
				nn = -nn
			# the figure: three stepped crosses across it, two rows of them, on yellow; a black hem, a blue collar
			var key := "sk.#c99a22" if rng.randf() < 0.72 else "sk.#d8b04a"
			var gx := fposmod(u * 3.0, 1.0) - 0.5
			var gy := fposmod((t - 0.16) / 0.36, 1.0) - 0.5
			var ax := absf(gx) * 2.0
			var ay := absf(gy) * 2.0
			if t < 0.10:
				key = "sk.#1d5a78"
			elif t > 0.90:
				key = "sk.#17131a"
			elif t > 0.84:
				key = "sk.#8a2417"
			elif t > 0.16 and t < 0.84:
				var st := 0.86 if ay < 0.24 else (0.56 if ay < 0.52 else (0.26 if ay < 0.80 else 0.0))
				if ax < st:
					key = "sk.#17607a" if ax > st - 0.32 or ay > 0.52 else ("sk.#a5301c" if ax + ay > 0.22 else "sk.#17131a")
			var L := rng.randf_range(0.082, 0.098)
			var W := rng.randf_range(0.015, 0.019) * (1.0 + 0.3 * t)
			var q := c + nn * (0.004 + 0.002 * (j % 2))
			var tip := q + dn * L + nn * rng.randf_range(0.006, 0.020)
			var m := q.lerp(tip, 0.62) + nn * 0.005
			p.face(key, PackedVector3Array([q - sd * W * 0.45, q + sd * W * 0.45, m + sd * W, tip, m - sd * W]), nn)
	# what it is sewn to, seen from the side and from behind
	var rows: Array = []
	for i in 9:
		var row := PackedVector3Array()
		for j in 25:
			row.append((skin.call(lerpf(-0.12, PI + 0.12, j / 24.0), i / 8.0 * 0.97) as Vector3) * Vector3(0.985, 1.0, 0.97))
		rows.append(row)
	p.sheet("bu.#6d5a3a", rows, false, 1.0, true)
	p.tube("wo.#8a2417", PackedVector3Array([Vector3(-0.15, 1.545, -0.02), Vector3(-0.10, 1.57, 0.05), Vector3(0.0, 1.575, 0.08), Vector3(0.10, 1.57, 0.05), Vector3(0.15, 1.545, -0.02)]), 0.010, 6, true)
	return "gift_cape"


## a block of salt as it was sawn out of the mountain, rose and grey, on sacking; the tongues of the beasts that carried it have been at one corner
static func salt(k: Cd) -> String:
	if k.has_part("gift_salt"):
		return "gift_salt"
	var p := k.piece("gift_salt")
	p.bx("scrub.d", -0.46, 0.0, -0.30, -0.30, 0.09, 0.30, 0.006, "b")
	p.bx("scrub.d", 0.30, 0.0, -0.30, 0.46, 0.09, 0.30, 0.006, "b")
	var f := func(u: float, v: float) -> Vector3:
		var x := (u - 0.5) * 1.16
		var zz := (v - 0.5) * 0.92
		var ox := absf(x) - 0.41
		var oz := absf(zz) - 0.275
		var y := 0.10 - maxf(0.0, maxf(ox, oz)) * 0.55 - 0.006 * sin(x * 21.0) * sin(zz * 17.0)
		return Vector3(clampf(x, -0.47, 0.47), maxf(y, 0.02), clampf(zz, -0.34, 0.34))
	Parts.cloth(p, "bu.#7d6a48", 1.16, 0.92, 20, 16, f, true, true)
	# the block, a hand's breadth of facets at every edge
	var ring := func(y: float, w: float, d: float, wob: float) -> PackedVector3Array:
		var out := PackedVector3Array()
		for j in 24:
			var a := TAU * j / 24.0
			var e := 0.30
			var x := signf(cos(a)) * pow(absf(cos(a)), e) * w
			var zz := signf(sin(a)) * pow(absf(sin(a)), e) * d
			var lick := 0.10 * exp(-pow((a - 0.7) / 0.42, 2.0) - pow((y - 0.74) / 0.13, 2.0))
			out.append(Vector3(x * (1.0 - lick) + wob * sin(j * 5.3 + y * 31.0), y + 0.5 * wob * sin(j * 3.1), zz * (1.0 - lick) + wob * cos(j * 4.1 + y * 23.0)))
		return out
	var rows: Array = []
	for q: Array in [[0.105, 0.37, 0.245], [0.13, 0.395, 0.262], [0.34, 0.392, 0.258], [0.52, 0.398, 0.262], [0.66, 0.388, 0.255], [0.76, 0.380, 0.248], [0.83, 0.366, 0.236], [0.852, 0.345, 0.215], [0.857, 0.0, 0.0]]:
		var l: PackedVector3Array = ring.call(q[0], q[1], q[2], 0.007 if float(q[1]) > 0.0 else 0.0)
		l.append(l[0])
		rows.append(l)
	p.sheet("salt.h", rows, true, -1.0)
	return "gift_salt"


## cloth by the bolt, laid on a bench the way it was counted
static func bolts(k: Cd) -> String:
	if k.has_part("gift_bolts"):
		return "gift_bolts"
	var p := k.piece("gift_bolts")
	p.bx("wal", -0.92, 0.30, -0.28, 0.92, 0.345, 0.28, 0.008, "")
	for x: float in [-0.78, 0.78]:
		p.bx("wal", x - 0.04, 0.0, -0.25, x + 0.04, 0.30, 0.25, 0.006, "tb")
	var keys := ["br.gold", "da.#8a1f2c", "ab.blue", "da.#1f5a4a", "ab.gold", "da.#d9cda8", "da.#4a2a62", "br.gold", "ab.red", "da.#1d3f74"]
	for j in 10:
		var row := 0 if j < 6 else (1 if j < 9 else 2)
		var i: int = [j, j - 6, j - 9][row]
		var x: float = [-0.72 + 0.285 * i, -0.42 + 0.29 * i, 0.02][row]
		var y := 0.345 + [0.072, 0.200, 0.327][row] as float
		p.push(Transform3D(Basis(Vector3.UP, 0.05 * sin(j * 3.7)), Vector3(x, y, 0.02 * sin(j * 2.3))))
		p.lathe_z(str(keys[j]), Vector3(0, 0, -0.29), 0.070, 0.58, 20)
		for e: float in [-0.292, 0.292]:
			p.lathe_z("maho", Vector3(0, 0, e - 0.012), 0.016, 0.024, 10)
		p.pop()
	return "gift_bolts"


## The giant, black iron in bands, and its five rings laid level round it. It stands a little over one's eyes, so that they open. The foot is a tripod
static func giant(k: Cd) -> String:
	if k.has_part("gift_giant"):
		return "gift_giant"
	var p := k.piece("gift_giant")
	const Y := 1.94
	const R := 0.47
	var prof := PackedVector2Array()
	for i in 41:
		var a := -PI * 0.5 + PI * i / 40.0
		prof.append(v2(maxf(0.0, cos(a) * R), Y + sin(a) * R))
	var keys := ["iron", "fe", "iron", "steel", "fe", "iron", "steel", "iron", "fe", "iron"]
	for j in 10:      # (its clouds: every band polished another way)
		p.lathe(str(keys[j]), prof.slice(j * 4, j * 4 + 5), 48)
	var rings := [[0.60, 0.70, "silv"], [0.715, 0.86, "brass"], [0.885, 0.93, "silv"], [0.955, 1.05, "copp.o"], [1.075, 1.09, "silv"]]
	for q: Array in rings:
		p.band(str(q[2]), Cd.ring(72, q[1]), Cd.ring(72, q[0]), Y + 0.002, true)
		p.band(str(q[2]), Cd.ring(72, q[1]), Cd.ring(72, q[0]), Y - 0.002, false)
	for j in 6:      # what carries them: wires no thicker than a straw
		var a := TAU * j / 6.0
		p.tube("steel", PackedVector3Array([Vector3(cos(a) * (R - 0.01), Y, sin(a) * (R - 0.01)), Vector3(cos(a) * 1.085, Y, sin(a) * 1.085)]), 0.0028, 5)
	p.lathe("iron", PackedVector2Array([v2(0.020, 0.52), v2(0.045, 0.56), v2(0.026, 0.62), v2(0.020, 1.36), v2(0.05, 1.42), v2(0.12, Y - R + 0.035)]), 16)
	for j in 3:
		var a := TAU * j / 3.0 + 0.4
		var d := Vector3(cos(a), 0, sin(a))
		p.tube("iron", PackedVector3Array([Vector3(0, 0.62, 0), d * 0.12 + Vector3(0, 0.50, 0), d * 0.27 + Vector3(0, 0.22, 0), d * 0.38 + Vector3(0, 0.03, 0), d * 0.42 + Vector3(0, 0.012, 0)]), [0.022, 0.022, 0.018, 0.015, 0.022], 9, true)
	return "gift_giant"


## The golden tree: an old one, that has stood in the wind. It leans, its boughs go out flat and to one side, its leaves are beaten as thin as leaves; twenty birds in enamel sit where
## birds would. 2.3 m
static func tree_of_birds(k: Cd) -> String:
	if k.has_part("tree_of_birds"):
		return "tree_of_birds"
	var hues := ["#2c6a74", "#7a2a24", "#b98a2c", "#2f4a7c", "#5a6b34", "#7d4a6a", "#c7bda2", "#8a4a22"]
	var bird := {}
	for h: String in hues:
		bird[h] = Sets.bird(k, "gz." + h, "gilt")
	var p := k.piece("tree_of_birds")
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	p.lathe("bron", PackedVector2Array([v2(0.46, 0.0), v2(0.44, 0.04), v2(0.30, 0.09), v2(0.0, 0.12)]), 28)      # (the ground it stands in, bronze)
	var trunk := [Vector3(0.02, 0.06, 0.0), Vector3(0.07, 0.34, 0.03), Vector3(0.00, 0.66, 0.06), Vector3(-0.09, 0.98, 0.02), Vector3(-0.05, 1.30, -0.05), Vector3(0.08, 1.58, -0.04)]
	var fat := [0.105, 0.075, 0.068, 0.060, 0.046, 0.030]
	var line := PackedVector3Array()
	var wide := []
	for i in 5:
		for q in 5:
			line.append((trunk[i] as Vector3).cubic_interpolate(trunk[i + 1], trunk[maxi(i - 1, 0)], trunk[mini(i + 2, 5)], q / 5.0))
			wide.append(lerpf(fat[i], fat[i + 1], q / 5.0))
	line.append(trunk[5])
	wide.append(fat[5])
	p.tube("gilt", line, wide, 12, true)
	for j in 5:      # its roots
		var a := TAU * j / 5.0 + 0.3
		p.tube("gilt", PackedVector3Array([Vector3(cos(a) * 0.05, 0.20, sin(a) * 0.05), Vector3(cos(a) * 0.15, 0.11, sin(a) * 0.15), Vector3(cos(a) * 0.30, 0.07, sin(a) * 0.30)]), [0.034, 0.024, 0.008], 7, true)
	# boughs: [where they leave the trunk, how far round, how long, how much they rise]
	var tips: Array = []
	for q: Array in [[9, 0.3, 0.95, 0.20], [11, 2.6, 0.62, 0.30], [14, 5.5, 0.88, 0.26], [15, 1.4, 0.70, 0.34], [18, 3.6, 0.66, 0.30], [19, 0.0, 0.98, 0.16], [21, 5.0, 0.60, 0.30], [22, 2.2, 0.72, 0.26], [24, 0.7, 0.66, 0.24], [25, 4.0, 0.46, 0.30], [25, 5.8, 0.50, 0.34]]:
		var b0 := line[int(q[0])]
		var d := Vector3(cos(q[1]), 0, sin(q[1]))
		var sd := Vector3(-d.z, 0, d.x)
		var L: float = q[2]
		var bough := PackedVector3Array()
		for i in 9:
			var t := i / 8.0
			bough.append(b0 + d * L * t + Vector3(0, float(q[3]) * (1.7 * t - 0.9 * t * t), 0) + sd * 0.07 * sin(t * 5.0 + float(q[1]) * 3.0))
		p.tube("gilt", bough, [0.034, 0.029, 0.025, 0.021, 0.017, 0.014, 0.011, 0.008, 0.005], 7, true)
		for i in range(3, 9):
			for s: float in [-1.0, 1.0]:
				if rng.randf() < 0.18:
					continue
				var c := bough[i]
				var out := (d * rng.randf_range(0.5, 1.0) + sd * s * rng.randf_range(0.5, 1.0) + Vector3(0, rng.randf_range(0.05, 0.5), 0)).normalized()
				var l2 := rng.randf_range(0.12, 0.24) * (1.15 - 0.06 * i)
				var e := c + out * l2
				p.tube("gilt", PackedVector3Array([c, c.lerp(e, 0.5) + Vector3(0, 0.018, 0), e]), [0.007, 0.005, 0.0025], 5, true)
				if i > 3 and i < 8:
					tips.append([c.lerp(e, 0.45) + Vector3(0, 0.022, 0), out])
				for m in 7:      # leaves of beaten gold, each hung its own way
					var t := 0.25 + 0.75 * m / 6.0
					var at := c.lerp(e, t) + Vector3(0, 0.010, 0)
					var g := (out * rng.randf_range(0.2, 1.0) + Vector3(rng.randf_range(-1, 1), rng.randf_range(-0.9, 0.35), rng.randf_range(-1, 1))).normalized()
					var w := g.cross(Vector3.UP if absf(g.y) < 0.9 else Vector3.RIGHT).normalized()
					var nn := w.cross(g).normalized()
					var ll := rng.randf_range(0.040, 0.062)
					var P := PackedVector3Array([at, at + g * ll * 0.42 + w * ll * 0.24, at + g * ll, at + g * ll * 0.42 - w * ll * 0.24])
					p.face("gilt", P, nn)
					p.face("gilt", P, -nn)
	for n in 20:
		var t: Array = tips[(n * tips.size()) / 20]
		p.put_flat(bird[hues[(n * 3) % 8]], Transform3D(Basis(Vector3.UP, rng.randf() * TAU), t[0]), k)
	return "tree_of_birds"
