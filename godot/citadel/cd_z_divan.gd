extends RefCounted
## THE DIVAN AND THE LIBRARY (2026-12-24): where the realm is governed and where it is written down. The Divan: a black room under a dome whose green and black gores
## turn as they rise; a ring of eight seats, no two alike, round the realm cut in stone; and high in each corner a lattice with a lamp behind it. The Sultan's ear
## is at one of them. The officers have never been told which. The Library: two storeys of cedar, two wheels of books that turn when they are leant on, and on the
## ceiling the whole Song in one line, wound inward until it breaks off, where the light comes in. Axes: the zone's own (-43, 4.5, 193): x east, z south.
const Cd := preload("res://citadel/cd_kit.gd")
const Cats := preload("res://citadel/cd_cats.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Craft := preload("res://citadel/cd_craft.gd")
const Regalia := preload("res://citadel/cd_regalia.gd")
const Song := preload("res://citadel/cd_song.gd")
const House := preload("res://citadel/cd_house.gd")
const Traces := preload("res://citadel/cd_traces.gd")
const Council := preload("res://citadel/cd_council.gd")
const Lib := preload("res://citadel/cd_library.gd")
const Bath := preload("res://citadel/cd_z_bath.gd")
const DAY := Color(1.0, 0.96, 0.88)
const WARM := Color(1.0, 0.77, 0.49)


const EYE := 0.80            # half as wide as the hole in the council's dome
const PEACOCK := "wd.#1c4d52"        # the library's posts

static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


static func build(z: Node3D) -> void:
	_divan(z)
	_ears(z)
	_ante(z)
	_library(z)
	z.bounce(Vector3(-5.0, 7.0, -12.0), Vector3(20.6, 15.6, 20.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(11.4, 3.0, -12.0), Vector3(10.6, 6.6, 20.6), {"sub": 1, "interior": true, "energy": 1.0, "prop": 0.7})
	z.bounce(Vector3(0.7, 5.2, 10.3), Vector3(32.2, 11.4, 22.2), {"sub": 2, "interior": true, "energy": 1.0, "prop": 0.7})
	z.set_meta("start", [Vector3(11.4, 0.05, -20.0), 180.0])


# ------------------------------------------------------------------ the council
static func _divan(z: Node3D) -> void:
	var k: Cd = z.k
	var c := v2(-5.0, -12.0)
	var TOP := 9.9
	var glass := func(x: float, w: float, h: float, art: String, e: float) -> Dictionary:
		return {"x": x, "y": 1.6, "w": w, "h": h, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.20, 0.05, "lq.bk"], [0.05, 0.05, "gilt"]], "rev": "blk", "fill": art, "fill_d": 0.5, "pic": true, "lamp": [Color(0.72, 1.0, 0.78), e, 14.0, 0.8]}
	var r := Rooms.dress(z, "divan.room", {
		"floor": {"key": "blk", "border": [[0.40, "verd"], [0.05, "gilt"]]},
		"bands": [[0.0, 0.3, "verd"], [0.3, 2.9, "blk"], [2.9, 2.935, "gilt"], [2.935, 6.04, "ta.dg"], [6.04, 6.08, "gilt"], [6.08, 7.0, "ink.k"], [7.0, 7.04, "gilt"], [7.04, 99.0, "gg.#1b4a38"]], "wall_h": TOP,
		"frieze": {"ids": ["savage"], "y": 6.13, "h": 0.82, "key": "ink.k"},
		"door": {"o": {"orders": [[0.08, -0.05, "gilt"], [0.26, 0.05, "lq.bk"], [0.06, 0.06, "gilt"]], "rev": "ta.dg"}},
		"skip": ["divan.lattice"], "wall": [{"what": "niche", "w": 0.95, "h": 2.0, "y": 3.35, "head": "cusp", "gap": 1.5, "orders": [[0.05, -0.03, "gilt"]], "niche": {"back": "lq.bk", "hood": ["gz.em", "blk"], "edge": "gilt", "tiers": 3, "cells": 5, "deep": 0.12, "floor": "verd"}}],
		"corn": {"steps": ["ta.dg", "blk"], "n": 3, "dx": 0.14, "dy": 0.14, "gold": "gilt"}, "ceil": {"k": "none"}},
		{"win": {0: [{"x": -8.0, "y": 6.6, "w": 0.94, "h": 2.12, "head": "flat", "orders": [], "rev": "maho", "deep": 0.30, "door": true, "sill": "plank"}],      # (behind the first oriel: his way in to it)
			3: [glass.call(0.0, 2.6, 4.0, "gl.tree", 1.5), glass.call(-5.2, 1.1, 3.6, "gl.cool", 0.9), glass.call(5.2, 1.1, 3.6, "gl.cool", 0.9)]}, "keep": {0: [[8.0, 5.0, 4.0, 4.0]], 2: [[8.0, 5.0, 4.0, 4.0], [-8.0, 5.0, 4.0, 4.0]], 1: [[8.0, 5.0, 4.0, 4.0], [-8.0, 5.0, 4.0, 4.0]], 3: [[-8.0, 5.0, 4.0, 4.0], [8.0, 5.0, 4.0, 4.0]]}})
	Sets.fill(z, r, ["books", "plate", "lamp", "jars"], {"jar": "gz.dg", "trim": "gilt", "s": 0.8, "max": 12})
	# the ceiling: black, an octagon of beams on eight columns, the dome's green and black turning up into it
	var R := 6.9
	var top: PackedVector2Array = r["top"]
	Rooms.flat_hole(k, "blk", top, Cd.ring(64, R + 0.5, c), TOP, false)
	k.honey_ring(["gz.#0f2c20", "lq.bk"], "gilt", c, PackedFloat32Array([R + 0.5, R + 0.25, R]), TOP, 0.42, 48, 0.0, TAU)
	k.whirl(["gz.#0d2a1e", "blk", "ta.#1b2620", "blk"], c, R, 3.5, TOP + 0.84, 32, 2.4, "gilt", {"rw": 0.022, "sub": 2, "rows": 20, "eye": EYE})
	# its whirl does not close. There is an eye in the middle, and over that the space between this dome and the other one, with a mirror in it that a weight turns after the sun
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, TOP + 0.84 + 3.46, c.y)))
	k.lathe("gilt", PackedVector2Array([v2(EYE + 0.05, 0.10), v2(EYE - 0.02, 0.10), v2(EYE - 0.04, 0.02), v2(EYE - 0.02, -0.06), v2(EYE + 0.06, -0.08), v2(EYE + 0.13, -0.05), v2(EYE + 0.16, 0.02)]), 48)
	k.lathe("lime", PackedVector2Array([v2(EYE + 0.02, 0.08), v2(EYE + 0.02, 1.5)]), 48, 0.0, TAU, true)
	k.flat("g.day", Cd.ring(48, EYE + 0.02), 1.5, false)
	k.tube("bron", PackedVector3Array([Vector3(-EYE - 0.02, 0.10, 0), Vector3(EYE + 0.02, 0.10, 0)]), 0.022, 10)      # (the lamp hangs from it)
	k.pop()
	(z.sh as Cd).lathe_at("shade", c, PackedVector2Array([v2(R + 0.8, TOP - 0.1), v2(R + 0.8, TOP + 3.0), v2(R * 0.5, TOP + 5.0), v2(0.0, TOP + 5.2)]), 24)
	Rooms.flat_hole(z.sh, "shade", Cd.inset(top, -0.6), Cd.ring(24, R + 0.78, c), TOP + 0.3, true)
	var post := k.column("twist", TOP - 0.62, 0.24, {"key": "blk", "gold": "gilt", "base": "verd", "name": "divan"})
	var oct := Cd.ring(8, 8.2, c, PI / 8)
	for j in 8:
		var a := oct[j]
		var b := oct[(j + 1) % 8]
		k.put(post, Transform3D(Basis.IDENTITY, Vector3(a.x, 0.0, a.y)))
		k.sol_cyl(Vector3(a.x, 0, a.y), 0.30, TOP)
		k.push(Cd.wall_frame(a, b, c, TOP - 0.62))
		var L := a.distance_to(b)
		k.bx("lq.bk", -0.12, 0.0, -0.20, L + 0.12, 0.62, 0.20, 0.0, "t")
		k.bx("gilt", -0.12, 0.10, -0.212, L + 0.12, 0.14, 0.212, 0.0, "tb")
		k.bx("gilt", -0.12, 0.48, -0.212, L + 0.12, 0.52, 0.212, 0.0, "tb")
		for q in 5:
			for s: float in [-1.0, 1.0]:
				k.put(k.wheel_part("gilt", 8, 0.08), Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI).scaled(Vector3.ONE * 0.13), Vector3(L * (q + 0.5) / 5.0, 0.31, s * 0.205)))
		k.pop()
	# the table is a ring with one piece out of it, toward the empty seat; whoever is questioned stands there. The realm lies inside it
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0.0, c.y)))
	k.band("verd", Cd.ring(64, 5.5), Cd.ring(64, 5.2), 0.004)
	k.band("gilt", Cd.ring(64, 5.2), Cd.ring(64, 5.14), 0.005)
	var gap := 0.36
	var a0 := PI + gap
	var a1 := PI * 3.0 - gap
	for q: Array in [["lq.bk", 2.45, 3.25, 0.70, 0.76], ["lq.#2c110d", 2.50, 3.20, 0.64, 0.70]]:
		_arc(k, q[0], q[1], q[2], q[3], q[4], a0, a1, 72)
	_arc(k, "gilt", 3.25, 3.262, 0.712, 0.745, a0, a1, 72)
	for j in 15:
		var a := lerpf(a0 + 0.05, a1 - 0.05, j / 14.0)
		k.push(Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 2.85, 0, sin(a) * 2.85)))
		k.bx("lq.#2c110d", -0.22, 0.0, -0.035, 0.22, 0.65, 0.035, 0.01, "t")
		k.bx("gilt", -0.23, 0.03, -0.045, 0.23, 0.07, 0.045, 0.0, "b")
		k.pop()
	for j in 24:
		var a := lerpf(a0, a1, (j + 0.5) / 24.0)
		k.push(Transform3D(Basis(Vector3.UP, -a), Vector3(cos(a) * 2.85, 0, sin(a) * 2.85)))
		k.sol_box(-0.42, 0.0, -0.36, 0.42, 0.78, 0.36)
		k.pop()
	k.prism("blk", Cd.ring(48, 1.98), 0.0, 0.40)
	k.band("gilt", Cd.ring(48, 1.99), Cd.ring(48, 1.90), 0.405)
	k.put(Craft.realm(k), Transform3D(Basis.IDENTITY, Vector3(0, 0.40, 0)))
	var low: Array = Craft.country["cat"]      # (on the Lower Lake)
	k.put(Cats.cat(k, "long", 4), Transform3D(Basis(Vector3.UP, 0.12).scaled(Vector3.ONE * 0.94), Vector3(low[0], 0.40 + float(low[1]), low[2])))
	z.thing({"id": "divan.cat", "p": Vector3(c.x + float(low[0]), 0.52, c.y + float(low[2])), "kind": "look", "reach": 3.4})
	k.sol_cyl(Vector3.ZERO, 1.98, 0.62)
	# what lies on it: papers, ink, a cup of oil before each, books
	z.mats.call("like", "council.0", "page.a", {"size": Vector2(0.20, 0.30), "fresh": 40.0})
	z.mats.call("like", "council.1", "page.b", {"size": Vector2(0.20, 0.30), "fresh": 40.0, "written": 0.55})
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var seats := [["#3b1a15", "persian"], ["#1c3024", "step"], ["#23201c", "ogee"], ["#1c2540", "round"], ["#4a1f18", "cusp"], ["#5b4222", "horse"], ["#1b3534", "persian"], ["#2c2033", "trap"]]
	for j in 8:
		var a := lerpf(a0 + 0.36, a1 - 0.36, j / 7.0)
		var d := v2(cos(a), sin(a))
		k.put(Council.chair(k, j, seats[j][0], seats[j][1]), Transform3D(Basis(Vector3.UP, -PI * 0.5 - a), Vector3(d.x * 4.15, 0.0, d.y * 4.15)))
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 - a), Vector3(d.x * 4.15, 0.0, d.y * 4.15)))
		k.sol_box(-0.62, 0.0, -0.55, 0.62, 0.45, 0.45)
		k.pop()
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 - a), Vector3(d.x * 2.86, 0.762, d.y * 2.86)))
		_desk(k, j, rng)
		k.pop()
		if j % 2 == 0:
			z.omni(Vector3(c.x + d.x * 2.75, 1.22, c.y + d.y * 2.75), Color(1.0, 0.82, 0.55), 0.85, 5.0, {"gi": 1.0, "fog": 0.6, "spec": 0.6, "role": "eve", "by": 0.14})
	k.pop()
	# over the stone hills the giant, where it belongs. At night it is all the light the country has
	var giant := Vector3(c.x, 0.0, c.y) + Council.HANGS
	var rise := TOP + 0.84 + 3.5 * sqrt(1.0 - pow(v2(Council.HANGS.x, Council.HANGS.z).length() / R, 2.0)) - Council.HANGS.y
	k.put(Council.giant(k, rise), Transform3D(Basis.IDENTITY, giant))
	k.lathe_at("gilt", v2(giant.x, giant.z), PackedVector2Array([v2(0.0, giant.y + rise - 0.10), v2(0.05, giant.y + rise - 0.08), v2(0.17, giant.y + rise - 0.03), v2(0.18, giant.y + rise + 0.06)]), 20)
	z.omni(giant, Color(0.56, 0.76, 1.0), 3.4, 12.0, {"shadow": true, "size": 0.35, "gi": 1.5, "fog": 0.7, "name": "Council", "role": "eve", "by": 0.0, "raw": true, "spec": 0.0})
	var stone: ShaderMaterial = z.mats.mat("agate")
	z.tick(func(_dt: float) -> void:
		var d: Dictionary = z.host.get("daylight") if z.host != null else {}
		if not d.is_empty():
			stone.set_shader_parameter("eve", d["dark"]))
	z.thing({"id": "divan.giant", "p": giant, "kind": "look", "reach": 5.0})
	z.area(Vector3(c.x, 5.0, c.y), Vector3(0, 1, 0), 3.0, 3.0, Color(0.78, 1.0, 0.76), 1.25, 13.0, {"gi": 1.0, "fog": 0.3, "spec": 0.6, "att": 0.7})
	_shaft(z, c, TOP + 0.84 + 3.5)
	# and in the afternoon the tree in the west window comes in over the empty seat, and lies on whoever is being asked
	z.glass_sun("Tree", Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-15.4, 3.6, c.y)), 2.6, 4.0, "gl_tree", 150.0, Vector3(-15.0, 0.0, -22.0), Vector3(5.0, TOP + 0.4, -2.0),
		{"k": 0.0014, "sat": 2.4, "mean": Color(0.62, 1.0, 0.66), "back": 0.6, "back_r": 8.0, "floor": 0.0})
	# the empty seat, on three steps under the window: he is always present
	for q: Array in [[1.9, 1.6, 0.0, 0.16], [1.62, 1.34, 0.16, 0.32], [1.36, 1.10, 0.32, 0.48]]:
		k.prism("verd", Cd.moved(Cd.rect2(-float(q[1]), -float(q[0]) - 0.3, float(q[1]), float(q[0]) + 0.3), v2(-13.2, c.y)), q[2], q[3])
	k.sol_box(-14.8, 0.0, c.y - 2.2, -11.6, 0.16, c.y + 2.2)
	k.sol_box(-14.6, 0.0, c.y - 1.7, -11.9, 0.48, c.y + 1.7)
	z.prop("xanadu_court_empty_seat", Vector3(-13.35, 0.48, c.y), PI * 0.5, 0.92, {"cr": "bk", "tq": "gr"})
	# the clerks sit along the south wall and hear nothing
	Rooms.furnish(z, r, [["xanadu_court_desk", -5.4, 8.6, 180.0], ["xanadu_court_desk", -2.6, 8.6, 180.0], ["xanadu_court_desk", 0.2, 8.6, 180.0], ["xanadu_court_desk", 3.0, 8.6, 180.0], ["xanadu_common_stool", -5.4, 9.4, 0.0], ["xanadu_common_stool", -2.6, 9.4, 0.0], ["xanadu_common_stool", 0.2, 9.4, 0.0], ["xanadu_common_stool", 3.0, 9.4, 0.0],
		["xanadu_court_ledger_chest", -4.6, -9.3, 0.0], ["xanadu_court_strongbox", -2.7, -9.3, 0.0], ["xanadu_court_ledger_chest", 0.0, -9.3, 0.0], ["xanadu_court_strongbox", 1.9, -9.3, 0.0], ["xanadu_common_alarm_gong", 8.9, -3.2, -90.0], ["xanadu_court_protector_pillar", 8.7, 4.6, -90.0]], {"tq": "gr", "cr": "bk"})
	for x: float in [-5.4, 0.2]:
		z.omni(Rooms.p3(r, x + 1.4, 1.5, 8.7), Color(1.0, 0.82, 0.55), 0.5, 4.5, {"gi": 1.0, "fog": 0.4})
	z.probe(Vector3(c.x, 5.0, c.y), Vector3(20.2, 10.4, 20.2), {"box": true, "interior": true, "off": Vector3(0, -2.6, 6.2)})
	z.thing({"id": "divan.eye", "p": Vector3(c.x, TOP + 4.0, c.y), "kind": "look", "reach": 15.0})
	z.thing({"id": "divan.realm", "p": Vector3(c.x, 0.9, c.y), "kind": "look", "reach": 3.6})
	z.thing({"id": "divan.seat", "p": Vector3(-13.0, 1.4, c.y), "kind": "look", "reach": 3.0})
	z.thing({"id": "divan.minutes", "p": Vector3(c.x + 2.86, 0.85, c.y), "kind": "read", "reach": 2.2})


## THE LIGHT THE REALM IS GOVERNED BY comes down through the eye of the dome and lies on the country in stone, and out of it, thrown back, comes all the light there is on eight faces. One
## patch in it is brighter, the mirror's own, and goes on over the hills with the hour, a valley or so between one question and the next
static func _shaft(z: Node3D, c: Vector2, y: float) -> void:
	var up := Vector3(c.x, y + 9.0, c.y)
	z.spot(up, Vector3(c.x, 0.5, c.y), DAY, 1.7, 27.0, 5.4, {"role": "day", "shadow": true, "att": 0.0, "edge": 1.5, "size": 0.10, "fog": 7.0, "spec": 0.0, "gi": 6.0, "name": "Shaft"})
	var core: Light3D = z.spot(up, Vector3(c.x, 0.5, c.y), Color(1.0, 0.94, 0.80), 3.0, 27.0, 1.62, {"role": "day", "shadow": true, "att": 0.0, "edge": 3.0, "size": 0.02, "fog": 0.0, "spec": 0.5, "gi": 2.0, "name": "Mirror"})
	z.omni(Vector3(c.x, 3.6, c.y), DAY, 3.4, 15.0, {"role": "day", "gi": 2.0, "fog": 0.3, "spec": 0.0, "att": 0.7, "size": 0.9})      # (what the white hills give back)
	(z.panes as Array).append({"p": z.transform * Vector3(c.x, y + 1.0, c.y), "n": Vector3.ZERO, "w": EYE * 2.0, "h": 0.0, "head": "eye", "fill": ""})
	var last := [-9.0]
	z.tick(func(_dt: float) -> void:
		var h := clampf(float(z.host.get("sim_hour") if z.host != null and "sim_hour" in z.host else 12.0), 5.5, 18.5)
		if absf(h - float(last[0])) < 0.03:      # (every two minutes, so that its shadow is drawn anew no more often than that)
			return
		last[0] = h
		var t := (h - 12.0) / 6.5
		core.transform = Transform3D(Basis.looking_at((Vector3(c.x + 1.30 * t, 0.5, c.y + 0.45 * sin(t * 5.0) + 0.15) - up).normalized(), Vector3.FORWARD), up))


## a bent slab: an arc from r0 to r1, y0 to y1, over the angles a0..a1
static func _arc(k: Cd, key: String, r0: float, r1: float, y0: float, y1: float, a0: float, a1: float, n: int) -> void:
	for j in n:
		var t0 := lerpf(a0, a1, float(j) / n)
		var t1 := lerpf(a0, a1, float(j + 1) / n)
		var p := func(r: float, t: float, y: float) -> Vector3: return Vector3(cos(t) * r, y, sin(t) * r)
		var m := (t0 + t1) * 0.5
		var o := Vector3(cos(m), 0, sin(m))
		k.quad(key, p.call(r0, t0, y1), p.call(r1, t0, y1), p.call(r1, t1, y1), p.call(r0, t1, y1), Vector3.UP)
		k.quad(key, p.call(r0, t0, y0), p.call(r1, t0, y0), p.call(r1, t1, y0), p.call(r0, t1, y0), Vector3.DOWN)
		k.quad(key, p.call(r1, t0, y0), p.call(r1, t1, y0), p.call(r1, t1, y1), p.call(r1, t0, y1), o)
		k.quad(key, p.call(r0, t0, y0), p.call(r0, t1, y0), p.call(r0, t1, y1), p.call(r0, t0, y1), -o)
	for t: float in [a0, a1]:
		var o := Vector3(-sin(t), 0, cos(t)) * (-1.0 if t == a0 else 1.0)
		k.quad(key, Vector3(cos(t) * r0, y0, sin(t) * r0), Vector3(cos(t) * r1, y0, sin(t) * r1), Vector3(cos(t) * r1, y1, sin(t) * r1), Vector3(cos(t) * r0, y1, sin(t) * r0), o)


## a ledger lying shut, its back toward +z: boards of dyed calf, worn at the corners, and between them the leaves
static func _bound(k: Cd, j: int) -> String:
	var nm := "council_book_%d" % j
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 14.0)
	var hide: String = ["le.#3f1a14", "le.#4d3320", "le.#1f2c3c", "le.#26352a", "le.#2f2219"][j]
	var w := 0.125 - 0.008 * (j % 3)
	p.bx("page.a", -w + 0.006, 0.005, -0.100, w - 0.006, 0.037, 0.088, 0.0, "tb")
	p.bx(hide, -w, 0.0, -0.106, w, 0.005, 0.098, 0.0015)
	p.bx(hide, -w, 0.037, -0.106, w, 0.042, 0.098, 0.0015)
	p.bx(hide, -w, 0.004, 0.090, w, 0.038, 0.100, 0.003)
	for x: float in [-0.6, 0.0, 0.6]:      # (the cords it is sewn on)
		p.bx(hide, x * w - 0.004, 0.003, 0.099, x * w + 0.004, 0.039, 0.103, 0.001)
	return nm


## what an officer has before him: the seat is behind (-z)
static func _desk(k: Cd, j: int, rng: RandomNumberGenerator) -> void:
	for q in rng.randi_range(1, 3):
		k.push(Transform3D(Basis(Vector3.UP, rng.randf_range(-0.5, 0.5)), Vector3(rng.randf_range(-0.28, 0.28), 0.0015 * (q + 1), rng.randf_range(-0.16, 0.06))))
		k.piece_of("council.%d" % (q % 2), Vector3(-0.10, 0.001, 0.15), Vector3(0.10, 0.001, 0.15), Vector3(0.10, 0.001, -0.15), Vector3(-0.10, 0.001, -0.15), Rect2(0, 0, 1, 1))
		k.pop()
	k.lathe_at("gz.nv", v2(0.36, -0.05), PackedVector2Array([v2(0.0, 0.0), v2(0.035, 0.0), v2(0.042, 0.03), v2(0.02, 0.05), v2(0.02, 0.055)]), 14)
	k.tube("sk.wh", PackedVector3Array([Vector3(0.36, 0.04, -0.05), Vector3(0.40, 0.18, -0.02), Vector3(0.47, 0.27, 0.02)]), [0.002, 0.010, 0.002], 5, true)
	match j % 4:
		0:
			for q in 4:
				k.push(Transform3D(Basis(Vector3.UP, 0.09 * sin(j * 3.0 + q * 2.3)), Vector3(-0.37, 0.045 * q, -0.01)))
				k.put_flat(_bound(k, (j + q * 3) % 5), Transform3D.IDENTITY, k)
				k.pop()
		1:
			k.put(Parts.cup(k, "silv", 0.08), Transform3D(Basis.IDENTITY, Vector3(-0.36, 0, 0.05)))
			k.put(Parts.cup(k, "silv", 0.08), Transform3D(Basis.IDENTITY, Vector3(-0.44, 0, -0.10)))
		2:
			k.lathe_z("brass", Vector3(-0.36, 0.05, 0.0), 0.05, 0.02, 20)
			k.lathe_at("mu.cm", v2(-0.38, 0.0), PackedVector2Array([v2(0.0, 0.16), v2(0.024, 0.16), v2(0.024, 0.0)]), 10)
		_:
			k.put(Parts.dish(k, "nuts", 0.10, "gz.wh"), Transform3D(Basis.IDENTITY, Vector3(-0.38, 0, 0.0)))
	# a cup of oil on a foot of bronze, for when the shaft has gone
	k.lathe_at("bron", v2(0.0, 0.24), PackedVector2Array([v2(0.0, 0.0), v2(0.062, 0.0), v2(0.058, 0.010), v2(0.020, 0.022), v2(0.010, 0.05), v2(0.014, 0.072), v2(0.010, 0.095), v2(0.024, 0.118), v2(0.0, 0.122)]), 18)
	Parts.oil_cup(k, Vector3(0.0, 0.222, 0.24), 0.98, "g.oil", "bron")


# ------------------------------------------------------------------ four lattices, all alike, a lamp behind each
static func _ears(z: Node3D) -> void:
	var k: Cd = z.k
	var y := 6.6
	for j in 4:
		var sx := -1.0 if j % 2 == 0 else 1.0
		var sz := -1.0 if j < 2 else 1.0
		var cx := -5.0 + sx * 8.0
		var cz := -12.0 + sz * 8.0
		# (drawn in the axes of the north-west one, the only one that is a room)
		k.push(Transform3D(Basis(Vector3(-sx, 0, 0), Vector3.UP, Vector3(0, 0, -sz)) if sx * sz > 0.0 else Basis(Vector3(0, 0, -sz), Vector3.UP, Vector3(-sx, 0, 0)).orthonormalized(), Vector3(cx, y, cz)))
		_oriel(k, j == 0)
		k.pop()
		if j > 0:
			z.omni(Vector3(cx, y + 1.5, cz), Color(1.0, 0.70, 0.36), 0.55, 4.5, {"gi": 0.8, "fog": 0.8})
	var r := Rooms.rec(z, "divan.lattice")
	var plush := {"bands": [[0.0, 99.0, "vt.ma"]], "wall": [], "door": {"secret": {"orders": [], "rev": "maho", "head": "flat"}}, "at": {"spine.west": {"deep": 0.42, "orders": []}}}
	k.push(Transform3D(Basis.IDENTITY, Vector3(0.030, 0.0, 0.030)))      # (its two inner walls hang before the great room's own, which run on behind them)
	Rooms.walls(z, r, plush, {"only": [0, 3], "h": 3.0})
	k.pop()
	# the winding stair to it, in the thickness of the wall behind the passage
	var o := v2(-13.0, -23.5)
	var n := 37
	var from := -PI * 0.5 + 0.576      # (it begins beside the panel and ends beside the lattice's way in: before either there is a yard of level floor)
	k.helix("plank", o, 0.08, 1.0, 0.0, from, TAU / 16.0, 6.6 / n, n, {"thick": 0.05})
	k.helix_head("plank", o, 0.08, 1.06, 6.6, from + TAU / 16.0 * n, 1.44)
	var off := v2(cos(from + TAU / 16.0 * n + 1.42), sin(from + TAU / 16.0 * n + 1.42))
	k.tube("brass", PackedVector3Array([Vector3(o.x, 7.5, o.y), Vector3(o.x + off.x * 1.05, 7.5, o.y + off.y * 1.05)]), 0.017, 8)
	k.sol_hull(PackedVector3Array([Vector3(o.x, 6.6, o.y), Vector3(o.x, 7.6, o.y), Vector3(o.x + off.x * 1.05, 6.6, o.y + off.y * 1.05), Vector3(o.x + off.x * 1.05, 7.6, o.y + off.y * 1.05),
		Vector3(o.x - off.y * 0.04, 6.6, o.y + off.x * 0.04), Vector3(o.x - off.y * 0.04, 7.6, o.y + off.x * 0.04), Vector3(o.x + off.x * 1.05 - off.y * 0.04, 6.6, o.y + off.y * 1.05 + off.x * 0.04), Vector3(o.x + off.x * 1.05 - off.y * 0.04, 7.6, o.y + off.y * 1.05 + off.x * 0.04)]))
	k.sb("plank", o.x - 0.55, 6.45, o.y + 0.98, o.x + 0.55, 6.6, -21.95, 0.0)
	k.tube("beam", PackedVector3Array([Vector3(o.x, 0, o.y), Vector3(o.x, 9.4, o.y)]), 0.08, 12)
	for j in 24:
		var a := TAU * (j + 0.5) / 24.0
		var lo := 2.12 if absf(angle_difference(a, -PI * 0.5)) < 0.44 else 0.0      # (the panel from the passage, north)
		var hole := absf(angle_difference(a, PI * 0.5)) < 0.44      # (the way in to the lattice, south, at the head)
		k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5 - a), Vector3(o.x + cos(a) * 1.05, 0.0, o.y + sin(a) * 1.05)))
		var w := 1.05 * tan(PI / 24.0) + 0.002
		for q: Array in ([[0.0, 6.6], [6.6 + 2.1, 9.6]] if hole else [[lo, 9.6]]):
			k.quad("pt.oc", Vector3(-w, q[0], 0), Vector3(w, q[0], 0), Vector3(w, q[1], 0), Vector3(-w, q[1], 0), Vector3(0, 0, 1))
			k.sol_box(-w, q[0], -0.12, w, q[1], 0.0)
		k.pop()
	k.flat("pt.oc", Cd.ring(24, 1.06, o), 9.5, false)
	k.flat("plank", Cd.ring(24, 1.06, o), 0.0)
	k.sol_floor(Cd.ring(8, 1.2, o), 0.0)
	k.sol_box(o.x - 0.6, -0.3, o.y - 1.6, o.x + 0.6, 0.0, o.y - 0.8)      # (and under the panel, out to the passage's own floor)
	for q: Array in [[1.9, 0.6], [5.2, 2.6], [8.7, 1.2]]:
		z.omni(Vector3(o.x + 0.7 * cos(q[1]), q[0], o.y + 0.7 * sin(q[1])), WARM, 0.3, 3.0, {"nogi": true, "fog": 0.0})
	# what is in it: carpet on carpet, so that nobody below hears a foot; a couch; a tray; a brass flower at the lattice; a book of what has been said
	k.flat("rp.ma", Cd.rect2(-15.0, -22.0, -11.0, -18.0), y + 0.012)
	k.sol_box(-15.0, y - 0.3, -22.0, -11.0, y, -18.0)
	for q: Array in [["rg.andes", 2.0, 3.0, -13.0, -20.3, 0.2, 0.0], ["rg.eye", 1.6, 2.4, -12.6, -19.5, -0.3, 0.012]]:
		k.put(Parts.rug(k, z.mats.call("pic", q[0], q[1], q[2]), q[1], q[2]), Transform3D(Basis(Vector3.UP, q[5]), Vector3(q[3], y + 0.016 + float(q[6]), q[4])))
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-14.95, y, -19.4)))
	Parts.banquette(k, -1.3, 1.3, {"d": 0.95, "h": 0.36, "base": "maho", "bed": "vt.cr", "cushions": ["br.gold", "ab.red", "rd.plum"], "roll": "br.gold"})
	k.pop()
	k.put(Parts.tray_table(k, 0.26, 0.34, "brass"), Transform3D(Basis.IDENTITY, Vector3(-13.4, y + 0.02, -18.7)))
	k.put(Parts.dish(k, "sweets", 0.13, "gz.pk"), Transform3D(Basis.IDENTITY, Vector3(-13.45, y + 0.37, -18.72)))
	k.put(Parts.cup(k, "gz.pk", 0.08), Transform3D(Basis.IDENTITY, Vector3(-13.25, y + 0.37, -18.62)))
	k.put(Craft.ear(k), Transform3D(Basis(Vector3.UP, PI + 0.72), Vector3(-11.45, y + 1.12, -18.55)))
	k.lathe_at("maho", v2(-11.75, -18.95), PackedVector2Array([v2(0.12, y), v2(0.10, y + 0.03), v2(0.02, y + 0.08), v2(0.018, y + 1.0), v2(0.03, y + 1.03), v2(0.0, y + 1.04)]), 14)
	k.put(Parts.cushion(k, "vt.cr", 0.62, 0.62, 0.20, "gilt"), Transform3D(Basis(Vector3.UP, 0.7), Vector3(-12.35, y + 0.02, -19.35)))
	z.omni(Vector3(-13.6, y + 1.9, -20.6), Color(1.0, 0.70, 0.36), 0.7, 5.0, {"gi": 0.8, "fog": 0.8})
	z.prop("xanadu_court_rehal", Vector3(-12.1, y + 0.02, -20.9), 0.9, 0.9)
	z.thing({"id": "divan.ear", "p": Vector3(-11.8, y + 1.1, -18.9), "kind": "use"})
	z.thing({"id": "divan.heard", "p": Vector3(-12.1, y + 0.6, -20.9), "kind": "read"})


## a box in the corner on a corbel of cells: 4 by 4 by 3, its two open sides toward +x and +z, closed with black lattice; the origin the middle of its floor
static func _oriel(k: Cd, real: bool) -> void:
	k.bx("lq.bk", -2.0, -0.34, -2.0, 2.08, -0.02, 2.08, 0.0, "wn")
	k.bx("gilt", -2.0, -0.10, -2.0, 2.10, -0.05, 2.10, 0.0, "wntb")
	k.bx("lq.bk", -2.0, 2.98, -2.0, 2.08, 3.32, 2.08, 0.0, "wnt")
	k.bx("gilt", -2.0, 3.02, -2.0, 2.10, 3.07, 2.10, 0.0, "wntb")
	k.flat("ta.ma", Cd.rect2(-2.0, -2.0, 2.0, 2.0), 2.97, false)
	# (three stepped trays under it, each smaller: what carries it)
	for j in 4:
		var e := 1.75 - 0.42 * j
		k.bx("ta.dg" if j % 2 == 0 else "blk", -2.0, -0.34 - 0.30 * (j + 1), -2.0, e, -0.34 - 0.30 * j, e, 0.0, "wnt")
		k.bx("gilt", -2.0, -0.34 - 0.30 * j - 0.03, -2.0, e + 0.01, -0.34 - 0.30 * j, e + 0.01, 0.0, "wnt")
	var ja := "ja.k"
	for s in 2:
		k.push(Transform3D.IDENTITY if s == 0 else Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))
		for x: float in [-1.92, -0.64, 0.64, 1.96]:
			k.bx("lq.bk", x - 0.05, 0.0, 1.98, x + 0.05, 2.98, 2.08, 0.0, "tb")
		k.bx("lq.bk", -2.0, 0.0, 1.98, 2.0, 0.62, 2.06, 0.0, "tb")
		k.bx("gilt", -2.0, 0.60, 1.975, 2.0, 0.64, 2.085, 0.0)
		for x: float in [-1.28, 0.0, 1.30]:
			var l := Cd.moved(Cd.outline("persian", 1.14, 2.22, 7), v2(x, 0.66))
			k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0, 2.03)))
			k.plate(ja, l, 0.0, {"back": true})
			k.mould("gilt", l, Cd.prof_rope(0.04, 0.05), true)
			k.pop()
		if real:
			k.sol_box(-2.0, 0.0, 1.95, 2.05, 3.0, 2.08)
		k.pop()
	if not real:      # (nothing in it but a lamp)
		k.flat("blk", Cd.rect2(-2.0, -2.0, 2.0, 2.0), -0.016)
		k.quad("ta.ma", Vector3(-1.98, 0, -1.98), Vector3(2, 0, -1.98), Vector3(2, 3, -1.98), Vector3(-1.98, 3, -1.98), Vector3(0, 0, 1))
		k.quad("ta.ma", Vector3(-1.98, 0, 2), Vector3(-1.98, 0, -1.98), Vector3(-1.98, 3, -1.98), Vector3(-1.98, 3, 2), Vector3(1, 0, 0))
	k.put(Parts.bowl_lamp(k, 0.16, 0.7, "al.r"), Transform3D(Basis.IDENTITY, Vector3(-0.6, 2.97, -0.6)))


# ------------------------------------------------------------------ the officers' anteroom: the balance of the realm in beads
static func _ante(z: Node3D) -> void:
	var k: Cd = z.k
	var pane := Cd.rect2(9.6, -18.5, 13.2, -5.5)
	var r := Rooms.dress(z, "divan.ante", {
		"floor": {"key": "wal", "border": [[0.32, "beam.k"], [0.03, "brass"]]},
		"bands": [[0.0, 0.2, "basp"], [0.2, 1.1, "marq"], [1.1, 1.15, "gilt.2"], [1.15, 4.7, "da.#7b6a47"], [4.7, 4.74, "gilt.2"], [4.74, 5.4, "ink.r"], [5.4, 99.0, "ta.#7c2618"]],
		"frieze": {"ids": ["savage"], "y": 4.80, "h": 0.55, "key": "ink.r"},
		"door": {"o": {"orders": [[0.08, -0.05, "gilt"], [0.22, 0.05, "lq.bk"], [0.05, 0.05, "gilt"]], "rev": "wal"}},
		"wall": [], "corn": {"mould": "wal", "h": 0.24, "d": 0.16}, "ceil": {"k": "none"}}, {"bare": [1]})
	# a glazed ceiling: a well of light over the counting frame
	Rooms.flat_hole(k, "ta.#7c2618", r["top"], pane, 6.0, false)
	k.sweep("gilt", pane, PackedVector2Array([v2(0.10, 0.0), v2(0.10, -0.08), v2(-0.02, -0.14), v2(-0.10, -0.08), v2(-0.10, 0.02)]), 6.0, {"closed": true})
	for j in 4:
		var z0 := -18.5 + 13.0 * j / 4.0
		var key: String = z.mats.call("pic", ["gl.warm", "gl.flame", "gl.warm", "gl.tree"][j], 3.6, 3.25)
		k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3(11.4, 6.02, z0 + 1.625)))
		k.plate(key, Cd.rect2(-1.8, -1.625, 1.8, 1.625), 0.0, {"pic": true})
		k.pop()
		k.bx("gilt", 9.6, 5.94, z0 - 0.05, 13.2, 6.03, z0 + 0.05, 0.0, "tew")
	z.area(Vector3(11.4, 5.85, -12.0), Vector3(0, -1, 0), 3.2, 12.0, Color(1.0, 0.90, 0.72), 0.55, 11.0, {"role": "day", "gi": 1.6, "fog": 0.7, "spec": 0.12})
	Rooms.flat_hole(z.sh, "shade", Cd.inset(r["poly"], -0.6), PackedVector2Array(), 6.3, true)
	# the counting frame, six metres of it, and what is needed to work it
	Sets.on(z, r, 1, func(_L: float) -> void:
		for j in 4:      # (four rows of them, sixty rods to a row: a row for each officer of state, and what is owed is in red)
			k.put(Craft.abacus(k, 6.6, 0.72, 64, 1 + j), Transform3D(Basis.IDENTITY, Vector3(-2.2, 1.34 + 0.735 * j, 0.0)))
		k.sol_box(-5.6, 0.0, 0.0, 1.2, 1.3, 0.3)
		k.bx("maho", -5.7, 0.0, 0.0, 1.3, 1.28, 0.34, 0.012, "nb")
		k.bx("gilt", -5.72, 1.22, 0.0, 1.32, 1.26, 0.35, 0.0, "nb")
		k.put(Craft.ladder(k, 3.6, 0.5), Transform3D(Basis.IDENTITY, Vector3(0.2, 0.0, 0.92))))
	z.thing({"id": "divan.abacus", "p": Vector3(15.8, 2.0, -14.2), "kind": "use", "reach": 3.0})
	# hats and swords stay out here
	Sets.on(z, r, 3, func(L: float) -> void:
		k.bx("maho", -L * 0.5 + 0.4, 1.86, 0.0, -2.0, 1.98, 0.04, 0.005, "n")
		for j in 8:
			var x := -L * 0.5 + 0.8 + 0.88 * j
			if x < -2.2:
				k.tube("brass", PackedVector3Array([Vector3(x, 1.92, 0.02), Vector3(x, 1.95, 0.16), Vector3(x, 2.0, 0.19)]), 0.012, 7, true)
				if j < 8:
					k.put(Craft.turban(k, ["mu.cm", "mu.wh"][j % 2], ["gz.#3d0f0e", "gz.#14211d"][j / 3 % 2]), Transform3D(Basis(Vector3.RIGHT, 0.12), Vector3(x, 1.94, 0.15)))
				k.push(Transform3D(Basis(Vector3.BACK, PI), Vector3(x + 0.30, 1.90, 0.09)))
				k.put(Regalia.sword(k), Transform3D.IDENTITY)
				k.pop())
	Sets.seat(z, r, 3, 2.0, 9.4, {"base": "wal", "bed": "vt.#3a1210", "cushions": ["rd.madder", "ab.red", "rd.madder"], "roll": "da.#6b5a3c", "d": 0.8})
	Rooms.furnish(z, r, [["xanadu_court_desk", -0.2, -5.4, 90.0], ["xanadu_common_stool", -1.1, -5.4, 0.0], ["xanadu_court_desk", -0.2, 0.0, 90.0], ["xanadu_common_stool", -1.1, 0.0, 0.0], ["xanadu_court_desk", -0.2, 5.4, 90.0], ["xanadu_common_stool", -1.1, 5.4, 0.0],
		["xanadu_court_ledger_chest", 4.55, 5.2, -90.0], ["xanadu_court_ledger_chest", 4.55, 7.0, -90.0], ["xanadu_common_water_clock", 3.9, -8.6, -30.0], ["xanadu_court_card_cabinet", -3.6, 9.4, 180.0]], {"tq": "ma"})
	Sets.carpet(z, r, "rg.river", 2.4, 3.6, -3.0, 5.4, 0.0, "rp.ma")
	for zz: float in [-5.4, 0.0, 5.4]:
		Sets.stand(z, r, -0.9, zz - 1.2, 1.5, 0.7, 5.0, {"role": {"role": "eve", "by": 0.6}})
	z.probe(Rooms.p3(r, 0, 2.8, 0), Vector3(10.4, 6.2, 20.4), {"box": true, "interior": true, "off": Vector3(-1.0, -0.8, -2.0)})


## a cup of oil in a ring of iron, on an arm from the side of a desk
static func _ledge_lamp(k: Cd) -> String:
	if not k.has_part("ledge_lamp"):
		var p := k.piece("ledge_lamp", 26.0)
		Parts.oil_cup(p, Vector3(0, 0.13, 0), 0.9, "g.oil", "bron")
		p.tube("bron", PackedVector3Array([Vector3(0, -0.10, 0), Vector3(0, -0.13, 0.02), Vector3(0, -0.12, 0.05)]), 0.007, 6)
		p.tube("bron", PackedVector3Array([Vector3(0, 0.02, 0), Vector3(0, -0.10, 0)]), 0.006, 6)
	return "ledge_lamp"



# ------------------------------------------------------------------ the library
const LX := [-15.0, 16.4]
const LZ := [-0.4, 21.0]
const GY := 4.7            # the gallery's floor
const GW := 3.0            # how deep it is

static func _library(z: Node3D) -> void:
	var k: Cd = z.k
	var c := v2(0.7, 10.3)
	var well := Cd.rect2(-12.0, 2.6, 13.4, 18.0)
	var spir := [v2(-10.85, 3.75), v2(12.25, 16.85)]
	var win := func(x: float, y: float, h: float) -> Dictionary:
		return {"x": x, "y": y, "w": 1.5, "h": h, "head": "persian", "orders": [[0.05, -0.03, "gilt"], [0.12, 0.04, "wal"]], "rev": "wal", "fill": "thin.h", "pic": false, "fill_d": 0.55, "lamp": [DAY, 2.6, 11.0, 0.7]}
	var south: Array = []
	for x: float in [-11.4, -3.8, 3.8, 11.4]:
		south.append(win.call(x, 0.55, 3.0))
		south.append(win.call(x, GY + 0.9, 2.9))
	var west: Array = []
	for x: float in [-5.2, 5.2]:
		west.append(win.call(x, 0.55, 3.0))
		west.append(win.call(x, GY + 0.9, 2.9))
	# (the floor is painted with the History Monks' yellow, and one can read off it to which of the two wheels people go)
	z.mats.call("like", "boards.lib", "boards", {"coat": "94702c", "wood": "80715b", "broad": 0.31, "longest": 4.6, "wide": 0.52, "worn": 0.20, "gi": Color(0.27, 0.17, 0.05)})
	var trod := []
	for q: Array in [[11.4, -0.6, 10.6, 4.4], [10.6, 4.4, 8.7, 6.2], [11.2, 0.4, 9.6, 5.8], [8.7, 6.2, 4.6, 8.4], [4.6, 8.4, 2.6, 9.6], [8.7, 6.2, 12.4, 9.8], [12.4, 9.8, 9.4, 14.2], [9.4, 14.2, 4.9, 12.0]]:
		trod.append(Vector4(q[0], q[1], q[2], q[3]))
	var boards: ShaderMaterial = z.mats.mat("boards.lib")
	boards.set_shader_parameter("way", trod)
	boards.set_shader_parameter("ways", trod.size())
	z.thing({"id": "divan.floor", "p": Vector3(9.8, 0.02, 4.9), "kind": "look", "reach": 3.0})
	var r := Rooms.dress(z, "divan.library", {
		"floor": {"key": "boards.lib", "border": [[0.45, "wal"], [0.05, "brass"]]},
		"bands": [[0.0, 0.2, "maho"], [0.2, 99.0, "ta.#57304f"]], "wall_h": 10.0,
		"door": {"o": {"orders": [[0.08, -0.05, "gilt"], [0.22, 0.05, "maho"], [0.05, 0.05, "gilt"]], "rev": "wal"}},
		"wall": [], "corn": {"steps": ["maho", "wal"], "n": 2, "dx": 0.12, "dy": 0.12, "gold": "gilt"}, "ceil": {"k": "none"}},
		{"win": {2: south, 3: west}})
	# the presses: every wall, both floors, between the windows
	var made: Array = []
	for j in 5:
		made.append([Craft.bookcase(k, 1.2, 4.0, 10, j, {"scrolls": j == 3, "wood": "wal", "tome": "tome"}), Craft.bookcase(k, 1.2, 4.2, 10, j + 5, {"scrolls": j == 1, "wood": "wal", "tome": "tome", "silk": 0.55})])
	var count := 0
	for e in 4:
		var w: Dictionary = r["walls"][e]
		var L: float = w["L"]
		for f in 2:
			var y0 := 0.0 if f == 0 else GY
			var free: Array = Rooms.clear_of(L, w["ops"], y0, y0 + 4.1, 0.10)
			k.push((w["fr"] as Transform3D) * Transform3D(Basis.IDENTITY, Vector3(0, y0, 0)))
			for s: Vector2 in free:
				var a := maxf(s.x, 0.42)
				var b := minf(s.y, L - 0.42)
				var n := floori((b - a) / 1.2)
				var off := a + (b - a - 1.2 * n) * 0.5
				for q in n:
					count += 1
					k.put(str(made[(count * 7 + e * 3) % 5][f]), Transform3D(Basis.IDENTITY, Vector3(off + 1.2 * (q + 0.5), 0.0, 0.0)))
				if n > 0:
					k.sol_box(off, 0.0, 0.0, off + 1.2 * n, 4.1, 0.40)
					k.tube("brass", PackedVector3Array([Vector3(off, 3.55, 0.46), Vector3(off + 1.2 * n, 3.55, 0.46)]), 0.012, 7, true)
			k.pop()
	r["bays"] = count
	# window seats
	for x: float in [-11.4, -3.8, 3.8, 11.4]:
		Sets.seat(z, r, 2, -x - 0.72, -x + 0.72, {"d": 0.55, "h": 0.44, "base": "maho", "bed": "vt.#141a34", "cushions": ["ab.gold", "rd.madder"]})
	# the gallery: a shelf of cedar all round on slender posts that go on to the ceiling
	var out: PackedVector2Array = r["poly"]
	k.band("wal", out, well, GY)
	k.band("cedar.d", out, well, GY - 0.24, false)
	k.sweep(PEACOCK, well, PackedVector2Array([v2(0.0, -0.26), v2(0.04, -0.26), v2(0.04, 0.02), v2(0.0, 0.02)]), GY, {"closed": true})
	k.sweep("gilt", well, PackedVector2Array([v2(0.04, -0.20), v2(0.055, -0.18), v2(0.04, -0.16)]), GY, {"closed": true})
	for q: Array in [[-15.0, -0.4, 16.4, 2.6], [-15.0, 18.0, 16.4, 21.0], [-15.0, 2.6, -12.0, 18.0], [13.4, 2.6, 16.4, 18.0]]:
		k.sol_box(q[0], GY - 0.26, q[1], q[2], GY, q[3])
	# one order over the other: the lower carries the gallery's beam on brackets, and on the block over each stands one of the upper, which goes on to the ceiling
	z.mats.call("like", "lib.post", PEACOCK, {"nscale": 0.30, "flake": 0.88, "cloud": 0.55})
	var post := k.column("talar", GY - 0.46, 0.145, {"key": "lib.post", "gold": "gilt", "base": "blk", "cap": 0.34, "cells": ["lib.post", "wal"], "abacus": "wal", "name": "library"})
	var upper := k.column("talar", 10.0 - GY - 0.02, 0.115, {"key": "lib.post", "gold": "gilt", "base": "wal", "cap": 0.30, "cells": ["lib.post", "wal"], "abacus": "wal", "name": "libup"})
	var where: Array = []
	for j in 8:
		for zz: float in [2.6, 18.0]:
			where.append([v2(-12.0 + 25.4 * j / 7.0, zz), true])
	for zz: float in [6.45, 10.3, 14.15]:
		for x: float in [-12.0, 13.4]:
			where.append([v2(x, zz), false])
	var arm := _bracket(k)
	for q: Array in where:
		var at_ := Vector3((q[0] as Vector2).x, 0.0, (q[0] as Vector2).y)
		k.put(post, Transform3D(Basis.IDENTITY, at_))
		k.put(upper, Transform3D(Basis.IDENTITY, at_ + Vector3(0, GY + 0.02, 0)))
		k.bx("wal", at_.x - 0.27, GY - 0.46, at_.z - 0.27, at_.x + 0.27, GY + 0.02, at_.z + 0.27, 0.012, "b")
		k.sol_cyl(at_, 0.17, 10.0)
		for s: float in [0.0, PI]:
			k.put(arm, Transform3D(Basis(Vector3.UP, s + (0.0 if q[1] else PI * 0.5)), at_ + Vector3(0, GY - 0.46, 0)))
	for zz: float in [2.6, 18.0]:
		k.bx("wal", -12.1, GY - 0.46, zz - 0.10, 13.5, GY - 0.24, zz + 0.10, 0.008, "t")
		for s: float in [-1.0, 1.0]:
			k.bx("gilt", -12.0, GY - 0.36, zz + s * 0.100 - 0.004, 13.4, GY - 0.34, zz + s * 0.100 + 0.004, 0.0, "ew")
	for x: float in [-12.0, 13.4]:
		k.bx("wal", x - 0.10, GY - 0.46, 2.7, x + 0.10, GY - 0.24, 17.9, 0.008, "t")
		for s: float in [-1.0, 1.0]:
			k.bx("gilt", x + s * 0.100 - 0.004, GY - 0.36, 2.7, x + s * 0.100 + 0.004, GY - 0.34, 17.9, 0.0, "ns")
	# its rail, open where the two winding stairs come up
	k.parapet("maho", "ja.g", PackedVector3Array([Vector3(-9.7, GY, 2.68), Vector3(13.32, GY, 2.68), Vector3(13.32, GY, 15.7)]), 1.0, {"gold": "brass", "solid": true})
	k.parapet("maho", "ja.g", PackedVector3Array([Vector3(11.1, GY, 17.92), Vector3(-11.92, GY, 17.92), Vector3(-11.92, GY, 4.9)]), 1.0, {"gold": "brass", "solid": true})
	for j in 2:
		var o: Vector2 = spir[j]
		var n := 26
		var a0 := (0.0 if j == 0 else PI) + 0.35
		# (its last step comes out on the gallery's edge)
		k.helix("wal", o, 0.07, 0.98, 0.0, a0, TAU / 16.0, GY / n, n, {"thick": 0.045})
		k.tube("brass", PackedVector3Array([Vector3(o.x, 0, o.y), Vector3(o.x, GY + 1.05, o.y)]), 0.07, 14, true)
		k.helix_guard(o, 0.96, 0.95, 0.0, a0, TAU / 16.0, GY / n, 1, n - 3, 1)
		k.helix_rail("brass", o, 0.95, 0.0, a0, TAU / 16.0, GY / n, 0, n - 2, 0.94, 1, 0.016)
	# ceiling: boards and gilt round it, and in the midst of it the Song, one line from end to end, winding in toward the light
	var R := 7.35
	Rooms.flat_hole(k, "gceil", r["top"], Cd.ring(72, R, c), 10.0, false)
	k.sweep("gilt", Cd.ring(72, R, c), PackedVector2Array([v2(0.10, 0.0), v2(0.10, -0.08), v2(0.0, -0.14), v2(-0.08, -0.08), v2(-0.08, 0.02)]), 10.0, {"closed": true})
	var eye := 1.35
	var pitch := 0.735
	var h := 0.60
	# r(s): the foot of the letters after s metres of the line, the turns `pitch` apart
	var r0 := R - 0.10 - h
	var at := func(s: float) -> Array:
		var rr := sqrt(maxf(0.01, r0 * r0 - pitch * s / PI))
		var turn := TAU * (r0 - rr) / pitch
		var d := Vector3(sin(turn), 0, cos(turn))
		return [Vector3(c.x, 9.985, c.y) + d * rr, d]
	var ids: Array = []
	for q: Dictionary in Song.LINES:
		ids.append(q["id"])
	var total := 0.0
	for id: String in ids:
		total += k.song_long(id, h) + 0.55
	var room := PI * (r0 * r0 - pow(eye + 0.25, 2.0)) / pitch
	var end := k.song_along("ink.sky", ids, h * minf(1.0, room / total) if total > room else h, at, func(_s: float) -> Vector3: return Vector3.DOWN, 0.0, 0.55, 0.16)
	r["song"] = [total, room, end]
	Lib.heaven(k, "ink.sky", c, R, eye, 9.996, h)
	# where it begins: at a star of gold leaf, a hand before the first letter
	var first: Array = at.call(-0.62)
	var star := (first[0] as Vector3) + (first[1] as Vector3) * h * 0.5
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), star))
	k.plate("gsun", Bath.star8(0.24), 0.004)
	k.mould("gilt", Bath.star8(0.24), Cd.prof_flat(0.0, 0.020, 0.020, 0.006), true)
	k.plate("ta.nv", Bath.star8(0.10), 0.008)
	k.pop()
	k.lathe_at("gilt", c, PackedVector2Array([v2(eye, 9.98), v2(eye + 0.12, 9.94), v2(eye + 0.16, 9.97), v2(eye + 0.16, 10.0)]), 48)
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	k.lathe("lime", PackedVector2Array([v2(eye, 9.98), v2(eye, 12.0)]), 48, 0.0, TAU, true)
	k.pop()
	# the mirror on the roof, that keeps the sun in the hole
	k.push(Transform3D(Basis(Vector3.RIGHT, 0.62), Vector3(c.x, 12.6, c.y)))
	k.push(Transform3D(Basis(Vector3.RIGHT, PI * 0.5), Vector3.ZERO))
	k.lathe_z("g.day", Vector3.ZERO, 1.15, 0.05, 40)
	k.lathe_z("brass", Vector3(0, 0, -0.05), 1.24, 0.08, 40)
	k.pop()
	k.pop()
	Rooms.shade_top(z, r["poly"], 10.5)
	(z.panes as Array).append({"p": z.transform * Vector3(c.x, 12.0, c.y), "n": Vector3.ZERO, "w": eye * 2.0, "h": 0.0, "head": "eye", "fill": ""})
	z.spot(Vector3(c.x, 13.0, c.y), Vector3(c.x, 0.0, c.y), DAY, 1.0, 16.0, 5.8, {"role": "day", "shadow": true, "att": 0.0, "edge": 1.5, "size": 0.10, "fog": 11.0, "spec": 0.0, "name": "Heliostat", "gi": 19.0})
	z.spot(Vector3(c.x, 0.98, c.y), Vector3(c.x, 6.0, c.y), DAY, 1.9, 13.0, 84.0, {"role": "day", "gi": 2.2, "fog": 0.4, "spec": 0.0, "edge": 0.6})      # (what the page gives back goes up from it: it must not shine on the page)
	z.omni(Vector3(c.x, 4.4, c.y), DAY, 1.0, 13.0, {"role": "day", "nogi": true, "fog": 0.2, "spec": 0.0})
	# the reading table under it, and the book that is open on it
	k.push(Transform3D(Basis.IDENTITY, Vector3(c.x, 0, c.y)))
	k.lathe("maho", PackedVector2Array([v2(0.0, 0.0), v2(0.95, 0.0), v2(0.92, 0.08), v2(0.40, 0.16), v2(0.30, 0.42), v2(0.55, 0.66), v2(1.62, 0.70), v2(1.66, 0.74), v2(1.62, 0.78)]), 48)
	k.lathe("wo.#1c4a4b", PackedVector2Array([v2(1.62, 0.78), v2(0.0, 0.785)]), 48)      # (peacock cloth: on a white one the sun is all that one reads)
	k.band("gilt", Cd.ring(48, 1.64), Cd.ring(48, 1.56), 0.787)
	k.sol_cyl(Vector3.ZERO, 1.62, 0.79)
	_great_book(k)
	z.thing({"id": "divan.great", "p": Vector3(c.x - 0.34, 0.90, c.y + 0.02), "kind": "look", "reach": 2.6})
	z.thing({"id": "divan.glasses", "p": Vector3(c.x - 0.11, 0.87, c.y + 0.55), "kind": "look", "reach": 2.4})
	k.put(Cats.cat(k, "half", 0), Transform3D(Basis(Vector3.UP, 2.2), Vector3(0.27, 0.857, 0.0)))      # (on the lines that are wanted, over the picture, in the one piece of sun)
	z.thing({"id": "divan.cat.book", "p": Vector3(c.x + 0.34, 0.95, c.y + 0.22), "kind": "look", "reach": 2.6})
	k.pop()
	Sets.round_seats(z, r, 0.0, 0.0, 2.25, 6, ["vt.nv", "vt.cr", "da.go"], 0.5, 0.66)
	# the two wheels: what is so, and what is said. The same shelves, and the same backs to the books: only the lacquer tells which is which, to whoever has been told
	for q: Array in [[-7.3, "cr", "So"], [8.7, "nv", "Said"]]:
		var kit := Cd.new()
		kit.put(Craft.book_wheel(kit, 2.15, 7.4, q[1]), Transform3D.IDENTITY)
		kit.sol_cyl(Vector3(0, 0.34, 0), 2.32, 7.0)
		var at_ := Vector3(q[0], 0.0, c.y)
		var turner: Node3D = z.mover("Books" + str(q[2]), kit, Transform3D(Basis.IDENTITY, at_), true)
		k.push(Transform3D(Basis.IDENTITY, at_))
		k.lathe("blk", PackedVector2Array([v2(2.75, 0.0), v2(2.75, 0.06), v2(2.62, 0.10), v2(0.0, 0.10)]), 48)
		k.lathe("brass", PackedVector2Array([v2(1.2, 0.10), v2(1.2, 0.30), v2(0.9, 0.34)]), 40)
		k.pop()
		var st := {"a": 0.0, "v": 0.0}
		z.tick(func(dt: float) -> void:
			if absf(float(st["v"])) < 0.0004:
				return
			st["a"] = fposmod(float(st["a"]) + float(st["v"]) * dt, TAU)
			st["v"] = float(st["v"]) * exp(-dt * 0.42)
			turner.transform = Transform3D(Basis(Vector3.UP, st["a"]), at_))
		z.thing({"id": "divan.wheel" + str(q[2]).to_lower(), "p": at_ + Vector3(0, 1.2, 0), "kind": "use", "reach": 3.4, "act": func() -> void: st["v"] = minf(1.1, float(st["v"]) + 0.55)})
	# the rest of it: desks in the windows, a globe, the card presses, the case the monks sent back
	z.mats.call("like", "held.a", "page.b", {"size": Vector2(0.17, 0.235), "edge": Vector4(0.020, 0.030, 0.018, 0.040), "pitch": 0.0140, "high": 0.0098, "written": 0.62, "fresh": 40.0})
	z.mats.call("like", "held.b", "page.b", {"size": Vector2(0.17, 0.235), "edge": Vector4(0.020, 0.024, 0.018, 0.026), "pitch": 0.0140, "high": 0.0092, "written": 0.0})
	z.mats.call("like", "year.a", "page.b", {"size": Vector2(0.25, 0.345), "edge": Vector4(0.026, 0.030, 0.022, 0.034), "pitch": 0.0158, "high": 0.0116, "fresh": 40.0})
	z.mats.call("like", "year.b", "page.b", {"size": Vector2(0.25, 0.345), "edge": Vector4(0.022, 0.030, 0.026, 0.034), "pitch": 0.0158, "high": 0.0116, "written": 0.80, "fresh": 40.0})
	for q: Array in [["held", -2.6, 0.33, House.book(k, "held_book", 0.17, 0.235, Vector2(0.007, 0.030), ["held.a", "held.b"], "vt.#26313f")], ["lizard", 2.6, -0.33, House.book(k, "year_book", 0.25, 0.345, Vector2(0.026, 0.034), ["year.a", "year.b"], "le.#4a1f17", Rect2(0.13, 0.565, 0.40, 0.034))]]:
		var at_ := Rooms.p3(r, q[1], 0.0, -4.6)
		k.put(House.desk(k, "desk_" + str(q[0]), "maho", q[3]), Transform3D(Basis(Vector3.UP, PI + float(q[2])), at_))
		var side := -signf(float(q[1]))      # (a cup of oil on the ledge, on the side away from the great lamp)
		k.put(_ledge_lamp(k), Transform3D(Basis.IDENTITY, at_ + Vector3(side * 0.40, 1.12, 0.10)))
		z.omni(at_ + Vector3(side * 0.36, 1.42, -0.02), WARM, 0.55, 2.6, {"gi": 0.8, "fog": 0.2, "spec": 0.4})
		z.thing({"id": "divan." + str(q[0]), "p": at_ + Vector3(0, 1.10, -0.05), "kind": "read", "reach": 2.0})
	Rooms.furnish(z, r, [["xanadu_court_card_cabinet", 0.0, -5.7, 0.0], ["xanadu_common_relic_case", 0.0, 5.9, 180.0], ["xanadu_common_reader_seat", -3.4, 5.0, 150.0], ["xanadu_common_reader_seat", 3.4, 5.0, 210.0],
		["xanadu_court_astrolabe", 11.2, 5.0, 0.0], ["xanadu_court_armillary", -11.2, -4.6, 0.0], ["xanadu_court_map_table", 13.9, 0.0, 90.0]], {"tq": "nv"})
	_upstairs(z, r)
	Lib.copying(z, k, Transform3D(Basis.IDENTITY, Vector3(0.7, 0.0, 5.1)))      # (half way between the two wheels, with the light before it)
	Lib.binding(z, k, Transform3D(Basis(Vector3.UP, PI * 0.5 + 0.10), Vector3(-9.9, 0.0, 15.6)))
	k.put(Lib.bench(k, 1.5, "vt.#4a1720"), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-13.0, 0.0, 10.0)))
	Sets.carpet(z, r, "rg.river", 4.0, 6.0, 0.0, 0.0, 90.0, "rp.cr")
	for q: Array in [[6.4, -9.5, 0.0], [-7.4, 9.5, PI], [14.5, -3.6, -PI * 0.5]]:
		k.put(Craft.ladder(k, 3.7, 0.55), Transform3D(Basis(Vector3.UP, q[2]), Rooms.p3(r, q[0], 0.0, q[1])))
	var own := {"role": {"role": "eve", "by": 0.30}, "fog": 0.4}
	for q: Array in [[-13.5, -7.0, "horn", {"s": 1.6}], [-13.5, 7.0, "gourd", {"s": 1.5}], [13.9, -7.0, "bowl", {"r": 0.24}], [13.9, 7.0, "hoop", {"r": 0.24, "n": 4}], [13.6, 0.0, "hoop", {"r": 0.36, "n": 6, "key": "bron"}], [-5.0, -9.0, "star", {"r": 0.22, "key": "bron"}], [5.0, -9.0, "bowl", {"r": 0.20, "stone": "al.r"}], [-7.6, 9.0, "hoop", {"r": 0.20, "n": 3, "key": "iron"}], [0.0, 9.0, "horn", {"s": 1.3}], [7.6, 9.0, "gourd", {"s": 1.8}]]:      # (each reader brings their own)
		Sets.hung(z, r, q[2], q[0], q[1], GY - 0.26, 1.0, 3.2, 8.5, (q[3] as Dictionary).merged(own))
	for q: Array in [[-11.2, -6.2], [11.2, -6.2], [-11.2, 6.2], [11.2, 6.2]]:
		Sets.hung(z, r, "star", q[0], q[1], 10.0, 2.3, 2.4, 9.0, {"r": 0.30, "key": "bron", "role": {"role": "eve", "by": 0.35}, "fog": 0.4})
	for q: Array in [[-7.3, -5.4], [8.7 - 0.7, -5.4], [-7.3, 5.4], [8.0, 5.4]]:
		z.omni(Rooms.p3(r, q[0], 6.2, q[1]), WARM, 1.5, 10.0, {"role": "eve", "by": 0.8, "gi": 1.4, "fog": 0.3, "spec": 0.4})
	z.area(Vector3(c.x, 6.6, c.y), Vector3(0, 1, 0), 9.0, 9.0, Color(1.0, 0.88, 0.70), 1.7, 6.5, {"gi": 1.4, "fog": 0.0, "spec": 0.4})
	for x: float in [-7.8, 7.8]:
		z.probe(Rooms.p3(r, x, 5.0, 0), Vector3(15.8, 10.4, 21.6), {"box": true, "interior": true, "off": Vector3(0, -2.6, -5.6)})
	z.thing({"id": "divan.song", "p": Vector3(c.x, 1.0, c.y), "kind": "read", "reach": 3.0})
	z.thing({"id": "divan.returned", "p": Rooms.p3(r, 0.0, 1.0, 5.9), "kind": "read"})


## an arm of the brackets under the gallery's beam, reaching out along +x from the post: sawn out of one plank in three scallops, its edge gilt. Its foot at the capital's head
static func _bracket(k: Cd) -> String:
	if k.has_part("lib_arm"):
		return "lib_arm"
	var p := k.piece("lib_arm", 40.0)
	var low: Array = []
	for q in 3:      # (from the wall of the post outward: three bites, each shallower)
		var x0 := 0.20 + 0.21 * q
		var y0 := -0.30 + 0.10 * q
		for i in 7:
			var a := PI * 0.5 * i / 6.0
			low.append(v2(x0 + 0.21 * sin(a), y0 + 0.10 * (1.0 - cos(a))))
	var poly := PackedVector2Array([v2(0.20, 0.0)])
	for q: Vector2 in low:
		poly.append(q)
	poly.append(v2(0.83, 0.0))
	for s: float in [-1.0, 1.0]:
		p.push(Transform3D(Basis(Vector3.UP, 0.0 if s > 0.0 else PI), Vector3(0, 0, s * 0.055)))
		var face_ := PackedVector2Array()
		for q: Vector2 in poly:
			face_.append(v2(q.x * s, q.y))
		p.plate("lib.post", face_, 0.0)
		p.pop()
	for i in low.size() - 1:
		var a: Vector2 = low[i]
		var b: Vector2 = low[i + 1]
		if a.distance_to(b) < 0.0005:
			continue
		var n := Vector3(b.y - a.y, -(b.x - a.x), 0.0).normalized()
		p.quad("lib.post", Vector3(a.x, a.y, 0.055), Vector3(b.x, b.y, 0.055), Vector3(b.x, b.y, -0.055), Vector3(a.x, a.y, -0.055), n)
		for s: float in [-1.0, 1.0]:
			p.quad("gilt", Vector3(a.x, a.y, s * 0.0562), Vector3(b.x, b.y, s * 0.0562), Vector3(b.x, b.y + 0.014, s * 0.0562), Vector3(a.x, a.y + 0.014, s * 0.0562), Vector3(0, 0, s))
	return "lib_arm"


## what stands on the gallery
static func _upstairs(z: Node3D, r: Dictionary) -> void:
	for q: Array in [["xanadu_court_desk", -14.0, 0.0, 90.0], ["xanadu_common_stool", -13.1, 0.0, 0.0], ["xanadu_common_scroll_rack", 14.2, 2.0, -90.0], ["xanadu_common_workbench", 14.0, -1.4, -90.0], ["xanadu_common_books", 13.9, -1.0, 20.0], ["xanadu_common_stool", 13.0, -1.4, 0.0], ["xanadu_common_press", 14.0, -4.2, -90.0]]:
		z.prop(q[0], Rooms.p3(r, q[1], GY, q[2]), deg_to_rad(q[3]))


## a book a metre and a quarter across, open; its foot on the table
static func _great_book(k: Cd) -> void:
	k.push(Transform3D(Basis.IDENTITY, Vector3(0, 0.786, 0.25)))
	k.put(House.book(k, "great_book", 0.62, 0.84, Vector2(0.060, 0.085), ["great.a", "great.b"], "vt.cr"), Transform3D.IDENTITY)
	k.tube("sk.cr", PackedVector3Array([Vector3(0.008, 0.052, -0.42), Vector3(0.012, 0.056, 0.10), Vector3(0.02, 0.054, 0.415), Vector3(0.035, 0.040, 0.450), Vector3(0.05, 0.006, 0.52), Vector3(0.08, 0.004, 0.66)]), 0.005, 6)
	k.put(Traces.spectacles(k), Transform3D(Basis(Vector3.UP, 0.34), Vector3(-0.115, 0.0600, 0.298)))
	k.pop()