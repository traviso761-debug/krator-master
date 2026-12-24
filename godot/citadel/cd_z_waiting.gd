extends RefCounted
## THE WAITING (2026-12-24): the west wing. Four rooms, each better than the last, along a loggia over the first garden: rust and felt for those who have come
## up from the court, blue tile and running water for merchants, green lacquer and gold for the great families, coloured glass and birds for envoys. One
## spends the longest time in them, so they are the best rooms in the house. Behind them a white corridor with a red line, from which it is all worked.
## Axes: the zone's own (-41, 4.5, 136): x east, z south, floors at 0.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const WARM := Color(1.0, 0.76, 0.48)
const DAY := Color(1.0, 0.97, 0.90)
const HUES := ["cr", "sf", "go", "gr", "tq", "bl", "vi", "wh"]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_loggia(z)
	_felt(z)
	_tile(z)
	_cabinet(z)
	_glass(z)
	_behind(z)
	_ledge(z)
	# one volume for the guests' rooms, one for what is behind them
	z.bounce(Vector3(-11.0, 4.2, 0.3), Vector3(21.2, 9.6, 53.0), {"sub": 2, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(10.0, 5.9, 0.4), Vector3(22.0, 13.0, 53.0), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("start", [Vector3(-19.4, 0.05, -22.0), 180.0])


# ------------------------------------------------------------------ the loggia
static func _loggia(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "waiting.loggia")
	Rooms.floor_(z, r, {"key": "zell", "border": [[0.28, "mb.gr"], [0.06, "brass"]]})
	Rooms.walls(z, r, {"bands": [[0.0, 0.14, "mb.gr"], [0.14, 1.5, "haft"], [1.5, 1.62, "gilt"], [1.62, 4.7, "ta.cm"], [4.7, 5.35, "ink.k"], [5.35, 99.0, "ta.cm"]],
		"frieze": {"ids": ["rills", "air", "incense"], "y": 4.72, "h": 0.60, "key": "ink.k"},
		"wall": [{"what": "hang", "key": "tp.rills", "w": 2.4, "h": 1.6, "y": 1.95, "gap": 1.0}, {"what": "hang", "key": "hg.damsel", "w": 1.4, "h": 2.1, "y": 1.95, "gap": 1.0}, {"what": "hang", "key": "tp.dome", "w": 2.4, "h": 1.6, "y": 1.95, "gap": 1.0}]}, {"only": [0, 1, 2], "h": 6.0})
	# the open side: sixteen ropes of stone in the eight colours, arches, the garden
	var n := 15
	var zs: Array = []
	var x := -17.8 - 3.2
	for j in n + 1:
		zs.append(-25.4 + 51.4 * j / n)
	for j in n + 1:
		var key := "ta." + str(HUES[j % 8])
		k.put(k.column("twist", 3.55, 0.165, {"key": key, "gold": "gilt", "name": "log_" + key, "base": "cu.cm", "bell": "gz.wh"}), Transform3D(Basis.IDENTITY, Vector3(x, 0.0, clampf(zs[j], -25.2, 25.8))))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(x, 0, 0)))      # (the arcade's x runs to the north)
	var xs: Array = []
	for j in n + 1:
		xs.append(-float(zs[n - j]))
	Sets.arcade(k, xs, 3.55, 6.05, {"t": 0.42, "key": "ta.wh", "edge": "gilt", "rev": "gn.wh", "gap": 0.40})
	k.pop()
	for j in n:
		if j == 7:
			continue
		k.parapet("cu.cm", "ja.w", PackedVector3Array([Vector3(x, 0, float(zs[j]) + 0.24), Vector3(x, 0, float(zs[j + 1]) - 0.24)]), 0.92, {"gold": "gilt"})
	Rooms.ceiling(z, r, r["poly"], 6.0, {"k": "beams", "beam": "lq.cr", "bracket": "lq.tq", "gap": 1.14, "w": 0.16, "h": 0.22, "board": "gceil"})
	for j in 5:
		var zz := -20.6 + 10.28 * j
		Sets.hung(z, r, "glass", 0.0, zz - 0.3, 6.0, 2.1, 1.2, 7.5, {"glow": "g.oil"})
	for j in 4:      # the birds have the garden on one side and the merchants on the other
		z.prop("xanadu_court_birdcage", Vector3(-18.35, 0, [-21.6, -5.6, 5.0, 24.6][j]), PI * 0.5)
	for j in 6:
		z.prop("xanadu_common_bench", Vector3(-18.25, 0, [-13.4, -11.0, 8.2, 11.2, 14.2, 17.6][j]), -PI * 0.5, 1.0, {"cr": HUES[j]})
	for j in 8:
		Sets.pot(z, r, ["osmanthus", "snail", "iris", "paddle", "firelily", "blood", "fern", "silver"][j], -1.05, -24.4 + 6.85 * j, 0.62, "gz." + str(HUES[(j * 3) % 8]), "gilt", 0.8)
	z.area(Vector3(-20.6, 2.9, 0.3), Vector3(1, -0.12, 0), 50.0, 4.0, DAY, 0.55, 14.0, {"role": "day", "gi": 1.5, "fog": 0.2, "spec": 0.3})
	z.probe(Vector3(-19.4, 3.0, 0.3), Vector3(3.6, 6.6, 52.0), {"interior": false, "box": true})
	z.sh.flat("shade", Cd.rect2(-21.4, -25.8, -17.4, 26.4), 6.6, true)
	z.thing({"id": "waiting.birds", "p": Vector3(-18.35, 1.4, -5.6), "kind": "look"})
	z.thing({"id": "waiting.columns", "p": Vector3(-20.9, 1.6, -4.9), "kind": "look"})


# ------------------------------------------------------------------ rust and felt
static func _felt(z: Node3D) -> void:
	var k: Cd = z.k
	var nook := {"what": "niche", "w": 0.86, "h": 1.25, "y": 1.15, "head": "trap", "gap": 0.75, "orders": [[0.12, 0.05, "pt.bk"]], "niche": {"back": "ad.or", "deep": 0.34, "floor": "beam"}}
	var r := Rooms.dress(z, "waiting.felt", {
		"floor": {"key": "terr", "border": [[0.55, "ad.ma"], [0.05, "brass"], [0.42, "greca"], [0.05, "brass"]]},
		"bands": [[0.0, 0.16, "reda"], [0.16, 2.72, "ad.ma"], [2.72, 2.80, "ad.go"], [2.80, 3.42, "geom"], [3.42, 3.50, "ad.go"], [3.50, 6.1, "ad.or"], [6.1, 6.8, "sfret"], [6.8, 99.0, "ad.ma"]],
		"wall": [nook, {"what": "niche", "w": 0.86, "h": 1.25, "y": 1.15, "head": "trap", "gap": 0.75, "orders": [[0.12, 0.05, "pt.bk"]], "niche": {"back": "ad.tq", "deep": 0.34, "floor": "beam"}}],
		"corn": {"steps": ["ad.ma", "ad.or", "ad.go"], "n": 3, "dx": 0.20, "dy": 0.22},
		"ceil": {"k": "tent", "keys": ["da.ma", "vt.or", "da.cr", "vt.go"], "h": 2.3, "sag": 0.28, "split": 3, "ring": 0.85, "rim": "beam"}})
	Sets.fill(z, r, ["jars", "lamp", "jars", "bowl", "books", "lamp"], {"light": [Color(1.0, 0.62, 0.28), 0.35, 3.6]})
	# four posts of whole trees carry the ring the tent hangs from; weavings of the four quarters between them and on the walls
	for q: Array in [[-3.9, -3.9], [3.9, -3.9], [3.9, 3.9], [-3.9, 3.9]]:
		k.put(k.column("andes", 6.7, 0.20, {"key": "lq.cr", "gold": "gilt.2", "base": "reda", "bell": "ad.go", "name": "felt_post"}), Transform3D(Basis.IDENTITY, Rooms.p3(r, q[0], 0, q[1])))
	for q in 4:
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.5 * q), Rooms.p3(r, 0, 0, 0)))
		k.bx("lq.cr", -4.25, 6.70, 3.78, 4.25, 6.95, 4.02, 0.02)
		for s: float in [-1.0, 1.0]:
			k.bx("gilt.2", -4.26, 6.72 + 0.0, 3.90 + s * 0.123, 4.26, 6.76, 3.90 + s * 0.126, 0.0)
		k.pop()
	for j in 4:
		Sets.on(z, r, j, func(L: float) -> void:
			for q in 4:
				var x := -L * 0.5 + L * (q + 0.5) / 4
				k.put(Parts.hanging(k, ["kale", "lake", "harl", "geom"][(q + j) % 4], 1.7, 2.1, "gilt.2"), Transform3D(Basis.IDENTITY, Vector3(x, 3.75, 0.0))))
	# what light there is comes down the smoke hole and out of the stove
	z.area(Vector3(-9.3, 9.0, -17.5), Vector3(0, -1, 0), 1.5, 1.5, DAY, 9.0, 11.0, {"role": "day", "gi": 1.6, "fog": 1.6, "spec": 0.4})
	k.push(Transform3D(Basis.IDENTITY, Vector3(-9.3, 0, -17.5)))
	k.lathe("beam", PackedVector2Array([v2(0.88, 9.24), v2(0.80, 9.30), v2(0.80, 9.9)]), 32, 0.0, TAU, true)
	for j in 4:      # (a cross of slats in the ring, as a tent has)
		k.push(Transform3D(Basis(Vector3.UP, PI * 0.25 * j), Vector3.ZERO))
		k.bx("beam", -0.86, 9.30, -0.025, 0.86, 9.36, 0.025, 0.0)
		k.pop()
	k.pop()
	# the stove: a beast of the salt road, its belly full of fire
	k.push(Transform3D(Basis(Vector3.UP, 0.5), Vector3(-9.3, 0, -17.5)))
	k.prism("reda", Cd.ring(8, 1.75, Vector2.ZERO, PI / 8), 0.0, 0.20)
	k.band("brass", Cd.ring(8, 1.76, Vector2.ZERO, PI / 8), Cd.ring(8, 1.66, Vector2.ZERO, PI / 8), 0.203)
	k.put(Parts.glyptodont(k, 2.7, "copr", "iron", "brass"), Transform3D(Basis.IDENTITY, Vector3(0, 0.20, 0)))
	for s: float in [-1.0, 1.0]:
		for j in 3:
			k.lathe_z("g.ember", Vector3(s * 0.0 + (j - 1) * 0.001, 0.0, 0.0), 0.001, 0.001, 6) if false else null
			var a := Vector3(s * 0.905, 0.62, -0.42 + 0.42 * j)
			k.ball("g.ember", a, 0.085, 12, 1.0)
			k.tube("brass", PackedVector3Array([a + Vector3(s * 0.055, 0.10, 0.0), a + Vector3(s * 0.075, 0.0, 0.10), a + Vector3(s * 0.055, -0.10, 0.0), a + Vector3(s * 0.075, 0.0, -0.10), a + Vector3(s * 0.055, 0.10, 0.0)]), 0.014, 6)
	k.tube("copr", PackedVector3Array([Vector3(0, 1.15, -0.55), Vector3(0, 1.75, -0.75), Vector3(0, 2.6, -0.4), Vector3(0, 3.4, 0.0), Vector3(0, 9.6, 0.0)]), 0.11, 14)
	for y: float in [3.6, 5.6, 7.6]:
		k.lathe("brass", PackedVector2Array([v2(0.115, y), v2(0.135, y + 0.03), v2(0.115, y + 0.06)]), 16)
	k.sol_box(-0.95, 0.2, -1.5, 0.95, 1.4, 1.5)
	k.sol_box(-1.6, 0.0, -1.6, 1.6, 0.2, 1.6)
	k.pop()
	z.omni(Vector3(-9.3, 0.75, -16.0), Color(1.0, 0.42, 0.14), 2.2, 9.0, {"shadow": true, "cube": true, "size": 0.10, "gi": 1.6, "fog": 1.0, "name": "Stove"})
	z.omni(Vector3(-9.3, 0.75, -19.0), Color(1.0, 0.42, 0.14), 1.4, 7.0, {"gi": 1.4, "fog": 0.8, "name": "Stove2"})
	# benches of earth one sinks into, all round
	var o := {"base": "ad.ma", "bed": "vt.ma", "d": 1.05, "h": 0.30, "cushions": ["rp.or", "da.go", "rp.cr", "da.tq", "rp.ma"], "roll": "da.go"}
	Sets.seat(z, r, 1, -7.2, -1.0, o)
	Sets.seat(z, r, 1, 1.0, 7.2, o)
	Sets.seat(z, r, 0, -7.2, -1.4, o)
	Sets.seat(z, r, 0, 2.4, 6.4, o)
	Sets.seat(z, r, 2, 1.8, 6.3, o)
	Sets.seat(z, r, 2, -7.2, -1.8, o)
	Sets.wheel_of_rugs(z, r, ["rg.andes"], 8, 0.0, 0.0, 2.05, 1.7, 2.7, ["rp.cr", "rp.sf", "rp.go", "rp.gr", "rp.tq", "rp.bl", "rp.vi", "rp.wh"], 0.0)
	Sets.round_seats(z, r, 0.0, 0.0, 2.35, 12, ["rp.or", "da.go", "rp.ma", "da.cr"], 0.13, 0.6)
	for q: Array in [[-6.0, 5.6, "cr"], [-5.55, 5.75, "bl"], [-5.1, 5.6, "gr"], [-4.6, 5.8, "go"], [6.0, -6.4, "vi"], [5.5, -6.3, "ma"]]:
		Sets.put(z, r, Sets.boots(k, q[2]), q[0], q[1], 170.0 + 13.0 * float(q[0]))
	Sets.tray(z, r, 5.2, -2.4, ["bread", "nuts", "fruit"], {"key": "copr", "plate": "copr"})
	Sets.tray(z, r, -5.6, -5.0, ["bread", "soup"], {"key": "copr", "plate": "copr"})
	Sets.tray(z, r, 5.2, 4.0, ["nuts", "sweets"], {"key": "copr", "plate": "copr"})
	z.prop("xanadu_common_tea_copper", Vector3(-14.6, 0, -11.2), PI * 0.75)
	z.prop("xanadu_common_water_clock", Vector3(-3.0, 0, -11.4), PI)
	for q: Array in [[0, -5.4], [0, 5.2], [2, 4.0], [1, 0.0]]:
		Sets.arm(z, r, q[0], q[1], 2.95, 0.55, 5.0, {"key": "copr"})
	z.probe(Vector3(-9.3, 4.4, -17.5), Vector3(15.2, 9.6, 15.2), {"box": true, "interior": true, "off": Vector3(4.0, -2.4, 4.0)})
	z.thing({"id": "waiting.stove", "p": Vector3(-9.3, 1.0, -17.5), "kind": "look", "reach": 2.8})
	z.thing({"id": "waiting.clock", "p": Vector3(-3.0, 1.0, -11.4), "kind": "look"})


# ------------------------------------------------------------------ blue tile and running water
static func _tile(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.rec(z, "waiting.tile")
	var y := 0.0
	# the floor in two halves, a rill between them from the wall to the garden
	for s: float in [-1.0, 1.0]:
		var a := Cd.rect2(-16.8, -8.8 if s < 0 else -1.78, -1.8, -2.22 if s < 0 else 5.0)
		var b := Cd.inset(a, 0.42)
		k.band("laz", a, b, y)
		k.band("gilt", b, Cd.inset(b, 0.035), y)
		var c := Cd.inset(b, 0.035)
		k.flat("moon", c, y)
		k.quad("mb.wh", Vector3(-16.8, y - 0.16, -2.0 + s * 0.22), Vector3(-1.8, y - 0.16, -2.0 + s * 0.22), Vector3(-1.8, y, -2.0 + s * 0.22), Vector3(-16.8, y, -2.0 + s * 0.22), Vector3(0, 0, -s))
	k.sol_floor(r["poly"], y - 0.02)
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(0, 0, -2.0)))      # (its water runs to -z of its own frame: west)
	k.flat("gz.tq", Cd.rect2(-0.22, -16.8, 0.22, -1.8), y - 0.15)
	k.flat("wa.run", Cd.rect2(-0.22, -16.8, 0.22, -1.8), y - 0.055)
	k.pop()
	var st := {
		"bands": [[0.0, 0.16, "laz"], [0.16, 2.5, "mbro"], [2.5, 2.62, "gilt"], [2.62, 5.5, "kash"], [5.5, 5.58, "gilt"], [5.58, 6.5, "ink.b"], [6.5, 6.58, "gilt"], [6.58, 99.0, "bann"]],
		"frieze": {"ids": ["sea", "caverns"], "y": 5.60, "h": 0.88, "key": "ink.b"},
		"wall": [{"what": "niche", "w": 1.15, "h": 2.3, "y": 2.95, "head": "persian", "gap": 0.8, "orders": [[0.05, -0.03, "gilt"], [0.18, 0.03, "zell"], [0.05, 0.05, "gilt"]], "niche": {"back": "gz.wh", "hood": ["gz.tq", "gz.bl"], "edge": "gilt", "deep": 0.34, "tiers": 4, "cells": 5, "floor": "gz.wh"}}],
		"corn": {"honey": ["gz.tq", "gz.bl", "gz.wh"], "edge": "gilt", "tiers": 3, "wide": 0.5, "hi": 0.34, "out": 0.22},
		"ceil": {"k": "dome", "r": 4.7, "soffit": "gz.bl", "keys": ["gz.tq", "gz.bl"], "gores": 24, "lobe": 0.05, "ring": ["gz.wh", "gz.tq"], "tiers": 3, "drum": 1.5, "dkey": "gz.nv", "glass": "gl.river", "panes": 16, "h": 4.3, "rib": "gilt", "eye": "gilt", "eye_r": 0.55}}
	var spring := {"x": -0.1, "y": 0.32, "w": 2.7, "h": 4.9, "head": "persian", "orders": [[0.06, -0.05, "gilt"], [0.34, 0.05, "haft"], [0.06, 0.06, "gilt"], [0.18, 0.04, "gz.wh"], [0.05, 0.05, "gilt"]],
		"niche": {"back": "mbro", "hood": ["gz.wh", "gz.tq", "gz.bl"], "edge": "gilt", "deep": 0.75, "tiers": 6, "cells": 9, "floor": "gz.wh"}}
	r["walls"] = Rooms.walls(z, r, st, {"more": {1: [spring]}})
	Sets.fill(z, r, ["bloom:shangri", "jars", "bloom:cherry", "plate", "bloom:bell"], {"s": 0.17, "jar": "gz.wh", "trim": "gz.nv"})
	var top := Rooms.cornice(k, r["poly"], 8.0, st["corn"])
	Rooms.ceiling(z, r, top, 8.0, st["ceil"])
	# where the water comes from: a slab of carved scales it runs down
	Sets.on(z, r, 1, func(_L: float) -> void:
		k.push(Transform3D(Basis.IDENTITY, Vector3(-0.1, 0, -0.10)))
		var slab: Array = []
		for j in 25:
			var t := j / 24.0
			slab.append(PackedVector3Array([Vector3(-0.46, 1.95 - 1.55 * t, 0.10 + 0.34 * t + 0.022 * absf(sin(t * 34.0))), Vector3(0.46, 1.95 - 1.55 * t, 0.10 + 0.34 * t + 0.022 * absf(sin(t * 34.0)))]))
		k.sheet("mb.tq", slab, false, -1.0)
		var wet: Array = []
		for q: PackedVector3Array in slab:
			wet.append(PackedVector3Array([q[0] + Vector3(0.03, 0.004, 0.012), q[1] + Vector3(-0.03, 0.004, 0.012)]))
		k.sheet("wa.fall", wet, false, -1.0)
		for s: float in [-1.0, 1.0]:
			k.bx("mb.wh", minf(s * 0.46, s * 0.56), 0.0, 0.0, maxf(s * 0.46, s * 0.56), 2.02, 0.50, 0.01, "bn")
		k.bx("mb.wh", -0.75, 0.0, 0.42, 0.75, 0.34, 1.14, 0.015, "b")
		k.flat("wa.pool", Cd.rect2(-0.66, 0.50, 0.66, 1.05), 0.345)
		k.bx("gilt", -0.77, 0.30, 0.40, 0.77, 0.345, 0.50, 0.0, "b")
		k.sol_box(-0.76, 0.0, 0.0, 0.76, 0.4, 1.15)
		k.sol_box(-0.56, 0.0, 0.0, 0.56, 2.0, 0.5)
		k.pop())
	# light: the drum's blue glass, and day by the loggia's door
	z.area(Vector3(-9.3, 11.4, -1.9), Vector3(0, -1, 0), 7.0, 7.0, Color(0.72, 0.90, 1.0), 1.1, 15.0, {"role": "day", "gi": 1.6, "fog": 0.4, "spec": 0.4})
	Sets.hung(z, r, "wheel", 0.0, 0.0, 13.5, 8.9, 2.3, 11.0, {"r": 1.5, "n": 24, "shadow": false})
	for q: Array in [[0, -4.6], [0, 4.6], [2, -4.6], [2, 4.6]]:
		Sets.arm(z, r, q[0], q[1], 2.15, 0.7, 5.0)
	for q: Array in [[-3.9, -4.6], [3.9, -4.6], [3.9, 4.6], [-3.9, 4.6]]:
		pass
	# the merchants' places: four carpets, each with its low table, its scales and its samples
	var pal: Array = ["bl", "tq", "go", "wh"]
	for j in 4:
		var x := [-4.4, 4.0, -4.4, 4.0][j] as float
		var zz := [-3.3, -3.3, 3.7, 3.7][j] as float
		Sets.carpet(z, r, "rg.eye", 2.6, 3.6, x, zz, 90.0, "rp." + str(pal[j]))
		z.prop("xanadu_court_low_table", Rooms.p3(r, x, 0.012, zz), 0.0)
		Sets.round_seats(z, r, x, zz, 1.15, 4, ["vt.tq", "da.bl", "sk.wh", "da.go"], 0.78 + j * 0.2)
	Sets.tray(z, r, -1.4, -4.6, ["sweets", "fruit", "nuts"], {})
	Sets.tray(z, r, 1.2, 4.9, ["melon", "sweets"], {})
	z.prop("xanadu_assay_balance", Rooms.p3(r, 4.0, 0.42, -3.3), 0.4, 0.6) if false else null
	for q: Array in [[-6.4, -5.8, "shangri"], [6.2, -5.9, "cherry"], [-6.4, 5.9, "bell"], [6.2, 5.9, "shangri"]]:
		Sets.pot(z, r, q[2], q[0], q[1], 0.95, "gz.bl", "gz.wh", 0.38)
	for q: Array in [[-6.9, -2.2, "iris"], [-6.9, 2.4, "fern"], [6.7, -2.4, "silver"], [6.7, 2.2, "iris"]]:
		Sets.pot(z, r, q[2], q[0], q[1], 0.6, "gz.tq", "gilt", 0.85)
	z.probe(Vector3(-9.3, 5.0, -1.9), Vector3(15.2, 13.0, 14.0), {"box": true, "interior": true, "off": Vector3(0, -2.6, 2.0)})
	z.thing({"id": "waiting.salsabil", "p": Vector3(-2.4, 1.2, -2.0), "kind": "look"})
	z.thing({"id": "waiting.tiles", "p": Vector3(-9.3, 1.6, -8.5), "kind": "look"})


# ------------------------------------------------------------------ green lacquer and gold
static func _cabinet(z: Node3D) -> void:
	var k: Cd = z.k
	var hole := {"what": "niche", "w": 0.62, "h": 0.95, "y": 2.75, "head": "ogee", "gap": 0.30, "orders": [[0.05, 0.03, "gilt"]], "niche": {"back": "lq.dg", "deep": 0.24, "floor": "gilt"}}
	var r := Rooms.dress(z, "waiting.cabinet", {
		"floor": {"key": "cedar", "border": [[0.35, "maho"], [0.04, "brass"], [0.24, "cedar"], [0.04, "brass"]]},
		"bands": [[0.0, 0.22, "maho"], [0.22, 0.28, "gilt"], [0.28, 2.45, "lq.dg"], [2.45, 2.56, "gilt"], [2.56, 4.0, "lq.dg"], [4.0, 4.55, "ink.k"], [4.55, 99.0, "lq.gr"]],
		"door": {"g": {"orders": [[0.07, -0.05, "gilt"], [0.24, 0.05, "lq.gr"], [0.06, 0.06, "gilt"]], "rev": "lq.go"}, "secret": {"rev": "lq.dg"}},
		"frieze": {"ids": ["flashing", "ancestral"], "y": 4.02, "h": 0.51, "key": "ink.k"},
		"wall": [hole],
		"corn": {"mould": "gilt", "h": 0.42, "d": 0.26},
		"ceil": {"k": "coffer", "keys": ["lq.dg", "gilt", "lq.gr", "gilt"], "cell": 1.16, "deep": 0.42}})
	# the wall under the niches: gardens in gold on green
	for j in 4:
		Sets.on(z, r, j, func(L: float) -> void:
			var free: Array = []
			var ops: Array = (r["walls"][j] as Dictionary)["ops"]
			for q: Vector2 in Rooms.clear_of(L, ops, 0.3, 2.4, 0.16):
				free.append(q)
			for q: Vector2 in free:
				var F := q.y - q.x
				var n := maxi(1, roundi(F / 1.7))
				if F < 0.7:
					continue
				for i in n:
					var w := F / n - 0.16
					var x := q.x + F * (i + 0.5) / n - L * 0.5
					var l := Cd.moved(Cd.outline("cusp" if w > 1.1 else "ogee", w, 1.78, 8), v2(x, 0.50))
					k.plate(z.mats.call("pic", ["pi.vase", "pi.vaset"][i % 2], w, 1.78), l, 0.006, {"pic": true})
					k.mould("gilt", l, Cd.prof_rope(0.06, 0.035), true))
	# blue and white in the niches, in such numbers that nobody has ever counted them twice alike
	for j in 4:
		for u: Dictionary in (r["walls"][j] as Dictionary)["ops"]:
			if str(u.get("what", "")) != "niche":
				continue
			k.push((r["walls"][j] as Dictionary)["fr"])
			var nm := Parts.jar(k, 0.46 + 0.10 * float(int(u["n"]) % 3), ["gz.wh", "gz.nv", "gz.tq", "neph"][int(u["n"]) % 4], ["gz.nv", "gilt", "gz.wh", "gilt"][int(u["n"]) % 4])
			k.put(nm, Transform3D(Basis(Vector3.UP, float(u["n"])), Vector3(float(u["s"]), float(u["y"]), -0.10)))
			k.pop()
	Sets.hung(z, r, "wheel", 0.0, 0.0, 6.9, 3.5, 1.9, 9.0, {"r": 0.95, "n": 16, "role": {}, "shadow": true})
	for q: Array in [[0, -4.6], [0, 4.6], [2, -5.0], [2, 4.4], [3, -3.6], [3, 3.6]]:
		Sets.arm(z, r, q[0], q[1], 2.05, 0.42, 4.2, {"role": {}})
	var o := {"base": "lq.dg", "bed": "vt.dg", "cushions": ["da.go", "vt.gr", "sk.go", "da.cr"], "roll": "da.go", "d": 0.95, "h": 0.32}
	Sets.seat(z, r, 3, -4.5, 4.5, o)
	Sets.seat(z, r, 1, 1.0, 4.4, o)
	Sets.seat(z, r, 1, -4.4, -1.0, o)
	Sets.carpet(z, r, "rg.eye", 3.4, 5.0, 0.0, 0.0, 90.0, "rp.dg")
	z.prop("xanadu_court_card_cabinet", Rooms.p3(r, 4.4, 0, -4.4), 0.0)
	z.prop("xanadu_court_astrolabe", Rooms.p3(r, -5.0, 0, -4.2), 0.0)
	z.prop("xanadu_court_armillary", Rooms.p3(r, 0.0, 0, 0.0), 0.3)
	Sets.tray(z, r, -3.9, 1.8, ["sweets", "fruit"], {"key": "gilt"})
	Sets.tray(z, r, -3.9, -1.8, ["nuts", "sweets"], {"key": "gilt"})
	Sets.tray(z, r, 3.9, 2.4, ["fruit"], {"key": "gilt"})
	Sets.round_seats(z, r, 0.0, 0.0, 2.0, 6, ["vt.gr", "da.go"], 0.5)
	z.probe(Vector3(-10.7, 3.2, 11.1), Vector3(12.4, 7.2, 10.0), {"box": true, "interior": true, "off": Vector3(2.0, -1.0, 2.0)})
	z.thing({"id": "waiting.jars", "p": Vector3(-14.0, 2.6, 6.4), "kind": "look"})
	z.thing({"id": "waiting.visitors", "p": Rooms.p3(r, 4.4, 1.0, -4.4), "kind": "read"})


# ------------------------------------------------------------------ glass and birds
static func _glass(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := {"w": 1.7, "h": 3.4, "y": 0.75, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.12, 0.05, "lq.vi"], [0.04, 0.05, "gilt"]], "rev": "lq.vi", "fill_d": 0.30}
	var win := {3: [], 0: []}
	for q: Array in [[-3.2, "gl.flame"], [2.6, "gl.tree"]]:
		var o := pane.duplicate()
		o.merge({"x": q[0], "fill": q[1], "pic": true, "lamp": [Color(1.0, 0.86, 0.66), 1.5, 9.0, 0.5]}, true)
		(win[3] as Array).append(o)
	for q in 3:      # over the loggia's roof the sky itself, in four colours
		var o := {"w": 1.5, "h": 1.15, "y": 6.35, "x": -2.9 + 2.9 * q, "head": "cusp", "orders": [[0.05, 0.03, "gilt"]], "rev": "lq.cr", "fill_d": 0.30, "fill": ["gl.warm", "gl.river", "gl.warm"][q], "pic": true, "lamp": [DAY, 2.0, 9.0, 0.5]}
		(win[3] as Array).append(o)
	var r := Rooms.dress(z, "waiting.glass", {
		"floor": {"key": "cal", "border": [[0.30, "blk"], [0.05, "gilt"]], "pic": ["fi.star", 5.6, 5.6, "oct"]},
		"bands": [[0.0, 0.18, "blk"], [0.18, 0.62, "gn.pk"], [0.62, 0.70, "gilt"], [0.70, 4.75, "gn.pk"], [4.75, 4.83, "gilt"], [4.83, 5.75, "mi.h"], [5.75, 5.83, "gilt"], [5.83, 99.0, "gn.or"]],
		"door": {"g": {"orders": [[0.05, -0.05, "gilt"], [0.24, 0.05, "mi.g"], [0.05, 0.06, "gilt"]], "rev": "lq.mg"}, "secret": {"rev": "ta.pk"}},
		"wall": [{"what": "niche", "w": 1.05, "h": 3.0, "y": 0.95, "head": "cusp", "gap": 0.55, "orders": [[0.05, -0.02, "gilt"], [0.14, 0.04, "lq.tq"], [0.04, 0.04, "gilt"]], "niche": {"back": "mi.h", "hood": ["mi.g", "gn.wh"], "edge": "gilt", "deep": 0.30, "tiers": 3, "cells": 5, "floor": "mb.pk"}}],
		"corn": {"honey": ["mi.g", "ta.pk", "ta.or"], "edge": "gilt", "tiers": 3, "wide": 0.42, "hi": 0.30, "out": 0.20},
		"ceil": {"k": "mirror", "key": "mi.h", "cell": 1.3}}, {"win": win})
	Sets.fill(z, r, ["bloom:rainbowlily", "bird", "bloom:trumpetflower", "plate"], {"s": 0.8, "jar": "gz.pk", "trim": "gilt"})
	Sets.hung(z, r, "star", 0.0, 0.0, 8.0, 3.9, 1.7, 9.0, {"r": 0.55, "shadow": true})
	for q: Array in [[-3.4, 0.4, "cr"], [3.2, -0.6, "tq"]]:
		Sets.hung(z, r, "star", q[0], q[1], 8.0, 4.7, 0.5, 5.0, {"r": 0.30})
	var o := {"base": "lq.mg", "bed": "vt.mg", "cushions": ["da.or", "sk.pk", "da.tq", "sk.go", "da.vi"], "roll": "sk.or", "d": 0.92}
	Sets.seat(z, r, 0, 1.7, 5.9, o)
	Sets.seat(z, r, 0, -5.9, -1.7, o)
	Sets.seat(z, r, 1, -4.2, -0.9, o)
	Sets.seat(z, r, 2, -5.9, -1.8, o)
	for q: Array in [[4.9, -0.6, 0.3], [-4.8, 3.2, 1.2], [4.9, 3.4, 2.0]]:
		z.prop("xanadu_court_birdcage", Rooms.p3(r, q[0], 0, q[1]), q[2], 1.15)
	z.prop("xanadu_court_fountain_basin", Rooms.p3(r, 0, 0, 0), 0.0)
	for q: Array in [[-3.0, -1.7, "tq", "cr"], [3.0, 2.0, "vi", "go"]]:
		Sets.put(z, r, Sets.qalian(k, "gz." + str(q[2]), q[3]), q[0], q[1], 40.0)
	Sets.tray(z, r, -3.2, -2.6, ["sweets", "fruit", "sweets"], {"key": "gilt"})
	Sets.tray(z, r, 3.1, -2.6, ["fruit", "nuts", "sweets"], {"key": "gilt"})
	Sets.tray(z, r, 2.9, 2.6, ["melon", "sweets"], {"key": "gilt"})
	Sets.round_seats(z, r, 0.0, 0.0, 2.3, 8, ["sk.or", "vt.mg", "sk.tq", "vt.vi"], 0.2)
	Sets.pot(z, r, "nacrelily", -5.2, -3.4, 0.7, "gz.wh", "gilt", 0.9)
	Sets.pot(z, r, "glassfin", 5.3, 1.4, 0.7, "gz.pk", "gilt", 0.9)
	Sets.pot(z, r, "prismfern", -5.3, 0.8, 0.6, "gz.wh", "gilt", 0.9)
	z.probe(Vector3(-10.7, 4.0, 21.6), Vector3(12.4, 8.4, 9.0), {"box": true, "interior": true, "off": Vector3(1.0, -1.0, 1.0)})
	z.thing({"id": "waiting.panes", "p": Vector3(-16.4, 2.0, 24.2), "kind": "look"})
	z.thing({"id": "waiting.fountain", "p": Rooms.p3(r, 0, 0.9, 0), "kind": "look"})


# ------------------------------------------------------------------ behind it all
const PLAIN := {"floor": {"key": "terr"}, "bands": [[0.0, 0.12, "pt.sl"], [0.12, 1.15, "pt.cm"], [1.15, 1.21, "pt.cr"], [1.21, 99.0, "pt.wh"]], "ceil": {"k": "beams", "beam": "beam", "bracket": "beam", "gold": "beam", "gap": 1.3, "board": "ramm"}}
static func _behind(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "waiting.back", PLAIN)
	for j in 6:
		Sets.arm(z, r, 1, -21.0 + 8.4 * j, 2.15, 0.8, 6.0, {"key": "iron", "role": {}})
	Sets.shelves(z, r, 1, -23.6, -20.4, 2.1, ["cloth", "tea"], {"d": 0.34})
	Sets.shelves(z, r, 1, 10.4, 14.4, 2.1, ["plate", "lamps", "jars"], {"d": 0.34})
	for q: Array in [[-0.95, -8.6], [-0.95, 4.4], [-0.95, 14.6]]:
		z.prop("xanadu_common_stool", Rooms.p3(r, q[0], 0, q[1]), 0.3)
	for q: Array in [[0, "xanadu_common_robe_rack", 1.0, -24.2, 0.0]]:
		z.prop(q[1], Rooms.p3(r, q[2], 0, q[3]), q[4])
	# the board of bells: a bell for every room, a tongue of its own colour on each
	Sets.on(z, r, 1, func(_L: float) -> void:
		k.bx("maho", -2.6, 1.5, 0.0, 0.2, 2.2, 0.03, 0.006, "n")
		for j in 9:
			var x := -2.45 + 0.31 * j
			k.push(Transform3D(Basis.IDENTITY, Vector3(x, 2.02, 0.10)))
			k.lathe("brass", PackedVector2Array([v2(0.055, -0.11), v2(0.045, -0.08), v2(0.03, -0.02), v2(0.0, 0.0)]), 14)
			k.tube("vt." + str(HUES[j % 8]), PackedVector3Array([Vector3(0, -0.10, 0), Vector3(0, -0.30, 0)]), 0.007, 6)
			k.pop())
	z.thing({"id": "waiting.bells", "p": Vector3(2.0, 1.8, -0.8), "kind": "use"})
	z.probe(Vector3(0.8, 1.8, 0.5), Vector3(3.0, 4.0, 51.4), {"box": true, "interior": true})

	# the ushers' own room: what they know, and where they sit down
	var u := Rooms.dress(z, "waiting.ushers", PLAIN)
	z.prop("xanadu_works_scribe_desk", Rooms.p3(u, -5.2, 0, 1.0), PI * 0.5)
	z.prop("xanadu_works_scribe_desk", Rooms.p3(u, -5.2, 0, 3.6), PI * 0.5)
	z.prop("xanadu_common_robe_rack", Rooms.p3(u, 0.0, 0, -5.7), 0.0)
	z.prop("xanadu_common_robe_rack", Rooms.p3(u, 2.2, 0, -5.7), 0.0)
	z.prop("xanadu_common_relic_case", Rooms.p3(u, 7.6, 0, -4.0), -PI * 0.5)
	z.prop("xanadu_common_tea_copper", Rooms.p3(u, 7.4, 0, 1.0), -PI * 0.5)
	Sets.carpet(z, u, "rp.cr", 3.0, 4.6, 2.0, 1.0, 0.0, "rp.go")
	z.prop("xanadu_court_table", Rooms.p3(u, 2.0, 0, 1.0), PI * 0.5)
	for j in 6:
		z.prop("xanadu_common_stool", Rooms.p3(u, 2.0 + (1.15 if j % 2 == 0 else -1.15), 0, -0.4 + 1.3 * (j / 2)), 0.4 * j)
	for j in 3:
		z.prop("xanadu_court_pallet", Rooms.p3(u, -6.9 + 2.0 * j, 0, -4.9), 0.0)
	Sets.shelves(z, u, 2, -8.0, -4.2, 2.2, ["books", "scrolls", "tea"])
	z.prop("xanadu_common_weapon_rack", Rooms.p3(u, -7.8, 0, 5.9), PI)
	Sets.hung(z, u, "glass", 2.0, 1.0, 5.0, 2.5, 1.7, 9.0, {"role": {}, "shadow": true, "key": "iron"})
	Sets.hung(z, u, "glass", -5.2, 2.2, 5.0, 2.6, 1.2, 7.0, {"role": {}, "key": "iron"})
	z.probe(Rooms.p3(u, 0, 2.5, 0), Vector3(17.2, 5.6, 13.2), {"box": true, "interior": true})
	z.thing({"id": "waiting.rules", "p": Rooms.p3(u, -5.2, 1.0, 1.0), "kind": "read"})

	# the head of the back stair: it goes down to the lamp room
	var s := Rooms.rec(z, "waiting.stair")
	var hole := Cd.rect2(11.0, -11.0 + 0.2, 13.0, 1.0)
	Rooms.flat_hole(k, "terr", s["poly"], Cd.rect2(11.1, -7.4, 12.9, 1.0), 0.0)
	k.sol_floor(Cd.rect2(3.4, -10.8, 11.1, 1.0), 0.0)
	k.sol_floor(Cd.rect2(12.9, -10.8, 20.4, 1.0), 0.0)
	k.sol_floor(Cd.rect2(11.1, -10.8, 12.9, -7.4), 0.0)
	Rooms.walls(z, s, PLAIN)
	Rooms.ceiling(z, s, s["poly"], 5.0, PLAIN["ceil"])
	Sets.flight(z, Vector3(12.0, 0.0, -7.4), v2(0, 1), 1.8, 7.0, 21.0, {"key": "cu.gy", "wall": "pt.wh", "head": 2.7, "land": 1.4})
	k.parapet("beam", "ja.k", PackedVector3Array([Vector3(11.0, 0, -7.3), Vector3(11.0, 0, 0.9)]), 1.0, {"gold": "iron"})
	k.parapet("beam", "ja.k", PackedVector3Array([Vector3(13.0, 0, -7.3), Vector3(13.0, 0, 0.9)]), 1.0, {"gold": "iron"})
	Sets.hung(z, s, "glass", 0.0, -2.0, 5.0, 2.2, 1.7, 10.0, {"role": {}, "key": "iron"})
	Sets.shelves(z, s, 0, -7.9, -3.0, 2.4, ["lamps", "jars", "cloth"])
	Sets.shelves(z, s, 0, 3.2, 8.0, 2.4, ["cloth", "jars"])
	z.prop("xanadu_common_workbench", Rooms.p3(s, 6.8, 0, 2.0), -PI * 0.5)
	z.prop("xanadu_common_tool_rack", Rooms.p3(s, 8.1, 0, -1.2), -PI * 0.5)
	z.probe(Rooms.p3(s, 0, 2.5, 0), Vector3(17.2, 5.6, 12.0), {"box": true, "interior": true})
	if hole.is_empty():
		return

	# the silver room: it is counted every night, and is never the same
	var v := Rooms.dress(z, "waiting.silver", PLAIN)
	Sets.shelves(z, v, 0, -8.2, 8.2, 2.9, ["plate", "plate", "jars", "plate"], {"n": 5})
	Sets.shelves(z, v, 2, -8.2, 8.2, 2.9, ["plate", "jars", "plate"], {"n": 5})
	z.prop("xanadu_court_table", Rooms.p3(v, -2.4, 0, 0), 0.0)
	z.prop("xanadu_court_table", Rooms.p3(v, 2.4, 0, 0), 0.0)
	for j in 6:
		z.prop("xanadu_common_stool", Rooms.p3(v, -3.4 + 1.36 * j, 0, 1.1 if j % 2 == 0 else -1.1), 0.7 * j)
	z.prop("xanadu_court_strongbox", Rooms.p3(v, 7.7, 0, -2.6), -PI * 0.5)
	z.prop("xanadu_court_strongbox", Rooms.p3(v, 7.7, 0, 0.0), -PI * 0.5)
	z.prop("xanadu_court_ledger_chest", Rooms.p3(v, 7.7, 0, 2.6), -PI * 0.5)
	Sets.hung(z, v, "glass", -2.4, 0.0, 5.0, 2.6, 1.7, 8.0, {"role": {}, "key": "iron", "shadow": true})
	Sets.hung(z, v, "glass", 2.6, 0.0, 5.0, 2.6, 1.5, 8.0, {"role": {}, "key": "iron"})
	z.probe(Rooms.p3(v, 0, 2.5, 0), Vector3(17.2, 5.6, 12.0), {"box": true, "interior": true})
	z.thing({"id": "waiting.silver", "p": Rooms.p3(v, 7.4, 0.9, 2.6), "kind": "read"})


## the way up to the hall's west gallery: a stair about a well, twelve metres of white and one long lamp
static func _ledge(z: Node3D) -> void:
	var k: Cd = z.k
	var r := Rooms.dress(z, "waiting.ledge", {"floor": {"key": "cal", "border": [[0.4, "mb.gr"], [0.05, "brass"]], "pic": ["fi.rose", 4.0, 4.0, "round"]},
		"bands": [[0.0, 0.2, "mb.gr"], [0.2, 1.5, "gn.wh"], [1.5, 1.6, "gilt"], [1.6, 9.6, "ta.wh"], [9.6, 10.6, "gn.go"], [10.6, 99.0, "ta.vi"]],
		"wall": [], "corn": {"steps": ["ta.vi", "ta.mg"], "n": 3, "dx": 0.18, "dy": 0.2, "gold": "gilt"},
		"ceil": {"k": "flat", "key": "nstar", "border": [[0.3, "gilt"]]}})
	# three flights round the room to a landing at nine metres, by the gallery's door (22.7, 17.0)
	var key := "cal"
	var w := 1.7
	var open := {"key": key, "nose": "gilt.2", "open": true, "soffit": "ta.wh", "line": "gilt"}
	Sets.flight(z, Vector3(19.2, 3.0, 24.95), v2(-1, 0), w, 3.0, 6.4, open)
	k.sb(key, 18.7, 2.7, 24.1, 20.4, 3.0, 25.95, 0.0)
	Sets.flight(z, Vector3(19.55, 6.0, 17.9), v2(0, 1), w, 3.0, 6.2, open)
	k.sb(key, 18.7, 5.7, 15.2, 20.4, 6.0, 17.9, 0.0)
	Sets.flight(z, Vector3(12.2, 9.0, 16.1), v2(1, 0), w, 3.0, 6.5, open)
	k.sb(key, 10.6, 8.7, 15.2, 12.2, 9.0, 19.4, 0.0)
	k.sb(key, 10.6, 8.7, 17.6, 20.38, 9.0, 19.4, 0.0)
	# what holds it up
	for q: Array in [[13.0, 24.3, 0.6], [16.0, 24.3, 1.9], [18.85, 24.2, 2.7], [18.85, 21.0, 4.2], [18.85, 18.0, 5.7], [15.6, 16.8, 7.1], [12.3, 19.2, 8.7], [15.6, 19.2, 8.7]]:
		k.put(k.column("flute", q[2], 0.12, {"key": "mb.vi", "gold": "gilt", "name": "led_%d" % roundi(float(q[2]) * 10)}), Transform3D(Basis.IDENTITY, Vector3(q[0], 0, q[1])))
	for q: Array in [[Vector3(12.8, 0.0, 24.18), Vector3(19.0, 2.95, 24.18)], [Vector3(18.78, 3.0, 24.1), Vector3(18.78, 6.0, 17.9)], [Vector3(18.7, 6.0, 16.90), Vector3(12.2, 9.0, 16.90)], [Vector3(12.2, 9.0, 16.9), Vector3(12.2, 9.0, 17.6)], [Vector3(12.2, 9.0, 17.6), Vector3(20.3, 9.0, 17.6)], [Vector3(10.65, 9.0, 19.35), Vector3(20.3, 9.0, 19.35)], [Vector3(10.65, 9.0, 15.3), Vector3(10.65, 9.0, 19.35)]]:
		k.parapet("cal", "ja.g", PackedVector3Array([q[0], q[1]]), 0.95, {"gold": "gilt", "bay": 1.0})
	# one long lamp: nine stars on nine cords, turning down the well
	for j in 9:
		var a := 0.9 * j
		Sets.hung(z, r, "star", 1.0 + 0.95 * cos(a), 1.6 + 0.95 * sin(a), 12.0, 2.6 + 0.86 * j, [1.4, 0.0, 0.0, 0.0, 1.3, 0.0, 0.0, 0.0, 1.2][j], 10.0, {"r": 0.20 + 0.03 * (j % 3), "role": {}})
	for q: Array in [[0, -4.6, "tp.ice"], [0, 0.2, "tp.damsel"], [3, 0.0, "tp.dome2"]]:
		Sets.on(z, r, q[0], func(_L: float) -> void: k.put(Parts.hanging(k, z.mats.call("pic", q[2], 3.9, 2.6), 3.9, 2.6, "gilt"), Transform3D(Basis.IDENTITY, Vector3(q[1], 4.2, 0.0))))
	z.prop("xanadu_court_statue", Rooms.p3(r, -5.6, 0, -3.4), PI * 0.75)
	z.prop("xanadu_court_bookcase", Rooms.p3(r, -8.0, 0, 3.0), PI * 0.5)
	z.probe(Rooms.p3(r, 0, 6.0, 0), Vector3(17.2, 12.4, 11.0), {"box": true, "interior": true})
