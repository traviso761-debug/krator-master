extends RefCounted
## THE LONG PASSAGE (2026-12-24): a hundred and twenty metres between the guests' rooms and the Sultan's own, whitewashed, on a black floor. Its arches are
## painted, each in two colours, and each pair has moved a little on from the last: from madder at the garden end round to rose at the Chasm. Nobody in it
## can say where one colour became another. Axes: the zone's own (0, 4.5, 165.5).
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const SEQ := ["ma", "cr", "or", "sf", "go", "li", "gr", "em", "tq", "sy", "bl", "nv", "vi", "mg", "pk", "ro"]
const Y := 4.2            # where the vault springs
const A := 2.4            # half its width
const ZC := 0.1           # its middle
const DAY := Color(1.0, 0.97, 0.91)


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func hue(x: float) -> float:
	return clampf((x + 61.0) / 122.0, 0.0, 0.9999) * (SEQ.size() - 1)


static func build(z: Node3D) -> void:
	var W: Array = []
	for j in 21:
		W.append(-61.0 + 40.8 * j / 20.0)
	var M: Array = [-2.5, 2.5]
	for j in 8:
		M.append(2.5 + 16.5 * (j + 1) / 8.0)
		M.append(-2.5 - 16.5 * (j + 1) / 8.0)
	M.sort()
	var E: Array = []
	for j in 21:
		E.append(20.2 + 40.8 * j / 20.0)
	_part(z, "spine.west", W, 0)
	_part(z, "spine.mid", M, 1)
	_part(z, "spine.east", E, 2)
	for x: float in [-47.4, -26.0, 0.0, 26.0, 47.4]:
		z.probe(Vector3(x, 3.3, ZC), Vector3(24.5, 6.9, 5.4), {"box": true, "interior": true, "off": Vector3(0, -1.2, 0)})
	z.bounce(Vector3(-40.6, 3.2, ZC), Vector3(41.6, 7.2, 6.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(0.0, 3.2, ZC), Vector3(39.6, 7.2, 6.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(40.6, 3.2, ZC), Vector3(41.6, 7.2, 6.4), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("start", [Vector3(-58.0, 0.05, 0.1), 90.0])


static func _part(z: Node3D, rid: String, xs: Array, which: int) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, rid)
	# what is in the way of a pilaster or a niche on each side
	var taken := {1.0: [], -1.0: []}      # (1: the north side)
	for l: Dictionary in r["links"]:
		var p: Vector2 = l["p"]
		if absf(p.y - ZC) > 2.4:
			(taken[1.0 if p.y < ZC else -1.0] as Array).append(v2(p.x - float(l["w"]) * 0.5 - 0.46, p.x + float(l["w"]) * 0.5 + 0.46))
	var clear := func(s: float, a: float, b: float) -> bool:
		for q: Vector2 in taken[s]:
			if a < q.y and b > q.x:
				return false
		return true
	# the bays: what stands in each
	var more := {0: [], 2: []}
	var mid: float = (r["c"] as Vector2).x
	var n := xs.size() - 1
	for s: float in [1.0, -1.0]:
		for j in n:
			var a: float = xs[j]
			var b: float = xs[j + 1]
			var m := (a + b) * 0.5
			if not clear.call(s, a + 0.28, b - 0.28) or b - a > 4.0:
				continue
			var h := "ta." + str(SEQ[int(hue(m))])
			var what := (j + (1 if s < 0.0 else 0) + which) % 4
			if what == 0 or what == 2:
				(more[0 if s > 0.0 else 2] as Array).append({"x": (m - mid) * s, "y": 0.95, "w": 0.80, "h": 1.95, "head": "persian", "orders": [[0.045, -0.025, "gilt"]],
					"niche": {"back": h, "hood": ["gn.wh", h], "edge": "gilt", "deep": 0.32, "tiers": 4, "cells": 5, "floor": "cal"}, "bay": what})
	var st := {
		"bands": [[0.0, 0.14, "blk"], [0.14, 0.86, "cal"], [0.86, 0.92, "gilt"], [0.92, 3.5, "ta.wh"], [3.5, 3.56, "gilt"], [3.56, 99.0, "gn.wh"]], "wall_h": Y,
		"at": {"divan.lattice": {"deep": 0.42}, "chasm.hill": {"h": 3.6, "head": "persian"}, "wheel.gold": {"orders": [[0.09, -0.05, "gilt"], [0.26, 0.05, "gn.go"], [0.07, 0.07, "gilt"]]}}}
	var win := {}
	if which == 0:
		win = {3: [{"x": 0.0, "y": 1.1, "w": 2.6, "h": 4.3, "head": "persian", "orders": [[0.06, -0.03, "gilt"], [0.2, 0.05, "ta.ma"], [0.05, 0.05, "gilt"]], "rev": "ta.go", "fill": "gl.flame", "pic": true, "lamp": [Color(1.0, 0.72, 0.42), 3.2, 16.0, 0.8]}]}
	Rooms.floor_(z, r, {"key": "blk", "border": [[0.30, "cal"], [0.035, "brass"]]})
	r["walls"] = Rooms.walls(z, r, st, {"more": more, "only": [0, 2]})
	# the ends go up into the vault
	var line := Cd._vault_line("persian", A, Y, 8)
	for e: int in [1, 3]:
		var ops := Rooms.doors(r, r["poly"][e], r["poly"][(e + 1) % 4], st)
		if e == 3 and which == 0:
			var op: Dictionary = (win[3][0] as Dictionary).duplicate()
			op["s"] = 2.4
			op["window"] = true
			ops.append(op)
		var fr := Cd.wall_frame(r["poly"][e], r["poly"][(e + 1) % 4], r["c"], 0.0)
		k.push(fr)
		var out := PackedVector2Array([v2(0, 0)])
		for p in line:
			out.append(v2(p.x + A, p.y))
		out.append(v2(A * 2.0, 0))
		var holes: Array = []
		for op: Dictionary in ops:
			holes.append(Cd.hole(op))
			k.opening(op)
			if op.has("lamp"):
				Rooms._window(z, fr, op)
		_lunette(k, "ta.wh", out, holes)
		k.walls_solid(A * 2.0, 0.0, 6.5, ops, 0.5)
		k.pop()
		Rooms._shade(z, A * 2.0, 6.5, fr, ops)
	Rooms.ceiling(z, r, r["poly"], Y, {"k": "vault", "key": "ta.wh", "kind": "persian", "ribs": false})
	Sets.fill(z, r, ["bloom:iris", "jars", "bloom:osmanthus", "plate", "bloom:rainbowlily", "wheel", "bloom:fern", "jars"], {"s": 0.75, "jar": "gz.wh", "trim": "gilt"})
	# the arches
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, ZC)))      # (local z runs east, local x north to the plus)
	for j in xs.size():
		var x: float = xs[j]
		x = clampf(x, float(xs[0]) + 0.29, float(xs[-1]) - 0.29)
		var f := hue(x)
		var a := "ta." + str(SEQ[int(f)])
		var b := "ta." + str(SEQ[int(f) + 1])
		if j % 2 == 1:      # (every other arch turns the pair about, so that no seam shows)
			var t := a
			a = b
			b = t
		_arch(k, line, x, a, b, [clear.call(1.0, x - 0.29, x + 0.29), clear.call(-1.0, x - 0.29, x + 0.29)])
		k.pop()
		k.bx("mb." + str(SEQ[int(f)]), x - 0.07, -0.01, ZC - A + 0.36, x + 0.07, 0.004, ZC + A - 0.36, 0.0, "ewbns")
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, ZC)))
	k.pop()
	# light: eyes of coloured glass in the crown, lamps between them
	for j in n:
		var m := (float(xs[j]) + float(xs[j + 1])) * 0.5
		var big := float(xs[j + 1]) - float(xs[j]) > 4.0
		if big or j % 3 == 1:
			var R := 1.15 if big else 0.46
			_eye(z, m, R, "gl.wheel" if big else ("gl.warm" if j % 2 == 0 else "gl.cool"))
		elif j % 3 == 2 or j == n - 1:
			Sets.hung(z, r, "glass", m - mid, 0.0, 6.35, 2.35, 1.35, 7.5, {"s": 0.9})
	# and what is between the arches at the wall
	var q := 0
	for s: float in [1.0, -1.0]:
		for j in n:
			var a: float = xs[j]
			var b: float = xs[j + 1]
			var m := (a + b) * 0.5
			var what := (j + (1 if s < 0.0 else 0) + which) % 4
			if not clear.call(s, a + 0.28, b - 0.28) or b - a > 4.0 or what == 0 or what == 2:
				continue
			var h: String = SEQ[int(hue(m))]
			var zz := ZC - s * A
			var turn := 0.0 if s > 0.0 else PI
			if what == 1:
				z.prop("xanadu_common_bench", Vector3(m, 0, zz + s * 0.34), turn, 0.86, {"cr": h, "bl": h})
				var P: Array = ["po.pensive", "po.poet", "po.sitar", "po.staff", "po.triumph"]
				k.push(Transform3D(Basis(Vector3.UP, turn), Vector3(m, 1.45, zz)))
				var l := Cd.outline("persian", 1.02, 1.62, 8)
				k.plate(z.mats.call("pic", P[q % 5], 1.02, 1.62), l, 0.012, {"pic": true})
				k.mould("gilt", l, Cd.prof_rope(0.09, 0.05), true)
				k.pop()
				if q == 2:
					z.thing({"id": "spine.sultans", "p": Vector3(m, 1.9, zz + s * 0.3), "kind": "look"})
				q += 1
			else:
				z.prop("xanadu_court_censer" if j % 8 < 4 else "xanadu_court_candelabra", Vector3(m, 0, zz + s * 0.42), turn)
	if which == 0:
		z.thing({"id": "spine.window", "p": Vector3(-60.4, 2.0, ZC), "kind": "look", "reach": 3.2})
	if which == 1:
		z.thing({"id": "spine.crossing", "p": Vector3(0.0, 0.4, ZC), "kind": "look"})
	if which == 2:
		z.thing({"id": "spine.arches", "p": Vector3(40.4, 2.0, ZC - 2.0), "kind": "look"})


## a wall with a vault's outline and openings in it
static func _lunette(k: Cd, key: String, out: PackedVector2Array, holes: Array) -> void:
	var hs: Array = []
	for h: PackedVector2Array in holes:
		var q := h.duplicate()
		if q[0].y < 0.01:      # a door: down through the floor's line
			q[0].y = -0.05
			q[-1].y = -0.05
		hs.append(q)
	for q: PackedVector2Array in Rooms.cut(out, hs):
		k.plate(key, q, 0.0)


static func _arch(k: Cd, line: PackedVector2Array, x: float, a: String, b: String, free: Array) -> void:
	var pts := PackedVector3Array()
	var nr := PackedVector3Array()
	for i in line.size():
		pts.append(Vector3(line[i].x, line[i].y, x))
		nr.append(Cd.on_vault(line, line[i].x)[1])
	k.strap(a, pts, nr, 0.56, 0.12)
	k.strap(b, pts, nr, 0.30, 0.24)
	for s: float in [-1.0, 1.0]:
		var p2 := PackedVector3Array()
		for p in pts:
			p2.append(p + Vector3(0, 0, s * 0.165))
		k.strap("gilt", p2, nr, 0.03, 0.135)
	for q in 2:
		var s := 1.0 if q == 0 else -1.0
		var y0 := 0.0 if free[q] else 3.35
		var x0 := s * A
		var x1 := s * (A - 0.12)
		var x2 := s * (A - 0.24)
		k.bx(a, minf(x0, x1), y0, x - 0.28, maxf(x0, x1), Y, x + 0.28, 0.0, "tb" if free[q] else "t")
		k.bx(b, minf(x0, x2), y0 + (0.0 if free[q] else 0.14), x - 0.15, maxf(x0, x2), Y, x + 0.15, 0.0, "tb" if free[q] else "t")
		k.bx("gilt", minf(x0, s * (A - 0.27)), Y - 0.09, x - 0.31, maxf(x0, s * (A - 0.27)), Y, x + 0.31, 0.0)
		if free[q]:
			k.bx("blk", minf(x0, s * (A - 0.30)), 0.0, x - 0.33, maxf(x0, s * (A - 0.30)), 0.20, x + 0.33, 0.02, "b")
			k.bx("gilt", minf(x0, s * (A - 0.27)), 0.20, x - 0.30, maxf(x0, s * (A - 0.27)), 0.24, x + 0.30, 0.0, "b")
			k.sol_box(minf(x0, x2), 0.0, x - 0.28, maxf(x0, x2), 3.0, x + 0.28)
		else:
			k.bx("gilt", minf(x0, s * (A - 0.16)), y0 - 0.07, x - 0.20, maxf(x0, s * (A - 0.16)), y0, x + 0.20, 0.0)
			k.bx("gilt", minf(x0, s * (A - 0.08)), y0 - 0.14, x - 0.11, maxf(x0, s * (A - 0.08)), y0 - 0.07, x + 0.11, 0.0)


## an eye in the crown: a gilt well, a round of coloured glass, the day through it
static func _eye(z: Node3D, x: float, R: float, glass: String) -> void:
	var k: Cd = z.k
	var line := Cd._vault_line("persian", A, Y, 16)
	var y := float(Cd.on_vault(line, R + 0.06)[0])
	k.push(Transform3D(Basis.IDENTITY, Vector3(x, 0, ZC)))
	k.lathe("gilt", PackedVector2Array([v2(R + 0.02, y + 0.30), v2(R + 0.10, y + 0.02), v2(R + 0.10, y - 0.08), v2(R + 0.03, y - 0.13), v2(R - 0.02, y - 0.06), v2(R - 0.02, y + 0.16)]), 40)
	k.pop()
	var disc := Cd.ring(40, R, v2(x, ZC))
	k.flat(z.mats.call("pic", glass, R * 2.0, R * 2.0, {"metres": true}), disc, y + 0.05, false, Vector2(R - x, R + ZC))
	(z.panes as Array).append({"p": z.transform * Vector3(x, y, ZC), "n": Vector3.ZERO, "w": R * 2.0, "h": 0.0, "head": "eye", "fill": glass})
	z.area(Vector3(x, y - 0.02, ZC), Vector3(0, -1, 0), R * 1.7, R * 1.7, Color(1.0, 0.95, 0.88), 5.0 if R > 1.0 else 9.0, 10.0, {"role": "day", "gi": 1.6, "fog": 0.5, "spec": 0.5})
