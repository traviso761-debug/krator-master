extends RefCounted
## THE TALAR (2026-12-24): the porch before the Hall of the Decree. Eighteen columns stand under it, and each was cut, turned, tiled or painted by another
## village of the Vale: no two alike but in their height. Over them a ceiling of small mirrors, on which the sun moves that the water throws up. The Hall's rill
## runs out under its door, down the middle of the porch, into a tray as still as glass; from its lip the water goes down to the court over three falls and three
## carved chutes, behind each fall eight small lamps in niches. The stairs go down either side of it, thirty-six risers, a maker to each.
## Axes: the world's, the zone's middle at (0, 4.5, 102): the court is to the north (-z), the Hall to the south.
const Cd := preload("res://citadel/cd_kit.gd")
const Cats := preload("res://citadel/cd_cats.gd")
const Sets := preload("res://citadel/cd_sets.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Shell := preload("res://citadel/cd_shell.gd")
const Flow := preload("res://citadel/cd_flow.gd")
const Relief := preload("res://citadel/cd_relief.gd")
const House := preload("res://citadel/cd_house.gd")
const Evening := preload("res://citadel/cd_evening.gd")
const Traces := preload("res://citadel/cd_traces.gd")
const Shed := preload("res://citadel/cd_yard_shed.gd")
const Hall := preload("res://citadel/cd_tile_hall.gd")

const EDGE := -6.0             # the palace floor's edge over the court
const BACK := 5.4              # the wall of the Hall
const PIER := 3.0              # how far forward the two great piers stand that carry the arch over the roof
const WINGS := 7.4             # the wings' fronts, at the back of the terraces
const HALF := 30.0             # the porch, from its middle to its end
const END := 62.0              # the terrace
const COL := 9.46              # the columns
const TOP := 10.0              # the ceiling
const ROOF := 11.5
const DOWN := 6.0              # the court lies so much lower
const RUN := 12.0              # the stairs
const SX := 9.0                # ... their middle, and half their width
const SW := 4.5
const OATH := -10.25           # the stone of the oath
const DAY := Color(0.80, 0.90, 1.0)
const WARM := Color(1.0, 0.78, 0.50)

## village by village, from the west along the front, then the row behind, then the two by the door: [how it is made, its half breadth, more]
const COLUMNS := [
	["andes", 0.40, {"bands": ["red", "buff.d", "red", "buff.d", "red", "buff.d", "red"], "key": "red", "bell": "buff.d"}],
	["twist", 0.37, {"key": "mb.#31493c", "base": "cal", "bell": "cal", "ropes": 6}],
	["talar", 0.40, {"bands": ["kash", "kash", "kash"], "key": "bron", "cells": ["gz.#1d4850", "cal"], "base": "cu.cm"}],
	["flute", 0.38, {"key": "cal", "bell": "cal"}],
	["twist", 0.38, {"key": "alab", "base": "cal", "bell": "alab", "ropes": 10, "way": -1.0}],
	["andes", 0.40, {"bands": ["lq.ox", "lq.ox", "lq.ox"], "key": "gilt", "bell": "lq.ox", "base": "cu.bk"}],
	["drum", 0.37, {"key": "maml", "bell": "ablaq", "base": "blk"}],
	["talar", 0.41, {"bands": ["cedar.d", "maho", "cedar.d", "maho"], "key": "maho", "cells": ["maho", "cedar.d"], "base": "cu.bk"}],
	["twist", 0.38, {"key": "maho", "base": "buff", "bell": "maho", "ropes": 4}],
	["flute", 0.38, {"key": "amaz.d", "base": "cal", "bell": "cal"}],
	["fitted", 0.40, {}],
	["andes", 0.39, {"bands": ["ammo.d", "blk", "ammo.d"], "key": "blk", "bell": "ammo.d", "base": "blk"}],
	["talar", 0.40, {"bands": ["haft", "kash", "haft", "kash"], "key": "bron", "cells": ["gz.#22355c", "gz.#1d4850", "cal"], "base": "cal"}],
	["flute", 0.38, {"key": "laz.d", "base": "blk", "bell": "blk"}],
	["twist", 0.38, {"key": "ony", "base": "blk", "bell": "ony", "ropes": 7, "way": -1.0}],
	["andes", 0.41, {"bands": ["ad.oc", "ad.oc", "ad.wh", "ad.oc", "ad.oc"], "key": "ad.oc", "bell": "ad.oc", "base": "adobe"}],
	["talar", 0.38, {"bands": ["mi", "mi", "mi"], "key": "gilt", "cells": ["mi.g", "gilt"], "base": "blk", "abacus": "gilt"}],
	["talar", 0.38, {"bands": ["opal", "cal", "opal", "cal"], "key": "cal", "cells": ["cal", "opal"], "base": "cal", "abacus": "cal"}]]


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## where the columns stand
static func spots() -> PackedVector2Array:
	var p := PackedVector2Array()
	for z: float in [-4.5, 0.0]:
		for x: float in [-27.0, -19.5, -12.0, -4.5, 4.5, 12.0, 19.5, 27.0]:
			p.append(v2(x, z))
	p.append(v2(-7.5, 4.0))
	p.append(v2(7.5, 4.0))
	return p


static func build(z: Node3D) -> void:
	var k: Cd = z.k
	_floor(z, k)
	_columns(z, k)
	_back(z, k)
	_ceiling(z, k)
	_eave(z, k)
	_stairs(z, k)
	_chadar(z, k)
	_foot(z, k)
	_things(z, k)
	_bundles(z, k)
	_terraces(z, k)
	_lamps(z)
	z.set_meta("start", [Vector3(0.0, 0.05, -2.2), 180.0])


# ------------------------------------------------------------------ the floor and what runs in it
const TRAY := [3.0, -5.86, -4.05]      # the still water at the head of the stairs: half its breadth, its lip, its back
const WATER := -0.08

static func _floor(z: Node3D, k: Cd) -> void:
	var rill := Cd.rect2(-0.18, TRAY[2], 0.18, 7.4)
	var tray := Cd.rect2(-TRAY[0], EDGE, TRAY[0], TRAY[2])
	# the porch: cream stone, a border of red sandstone, the rows of columns joined by bands of it
	var polys: Array = [Cd.rect2(-HALF, EDGE, HALF, BACK)]
	polys = Rooms.cut(polys[0], [rill, tray])
	var bands: Array = []
	for x: float in [-23.25, -15.75, 15.75, 23.25]:
		bands.append(Cd.rect2(x - 0.16, -5.55, x + 0.16, 4.95))
	for y: float in [-2.25, 2.0]:
		for s: float in [-1.0, 1.0]:
			bands.append(Cd.rect2(minf(s * 0.9, s * 29.55), y - 0.16, maxf(s * 0.9, s * 29.55), y + 0.16))
	var merged: Array = []
	for b: PackedVector2Array in bands:      # (where two bands cross only one is laid)
		var rest: Array = [b]
		for m: PackedVector2Array in merged:
			var nx: Array = []
			for q: PackedVector2Array in rest:
				nx.append_array(Geometry2D.clip_polygons(q, m))
			rest = nx
		for q: PackedVector2Array in rest:
			if absf(Cd.area2(q)) > 0.004:
				k.flat("reda", q, 0.0)
				merged.append(q)
	for p: PackedVector2Array in polys:
		for q: PackedVector2Array in Rooms.cut(p, merged):
			k.flat("cu.cm", q, 0.0)
	for x: float in [-23.25, -15.75, 15.75, 23.25]:      # an eight-pointed star where the bands meet
		for y: float in [-2.25, 2.0]:
			var st := Rooms.shape("star", 1.5, 1.5, v2(x, y))
			k.flat("blk", st, 0.004)
			k.band("brass", Cd.scaled(st, 1.05, v2(x, y)), st, 0.005)
	k.sol_box(-HALF, -0.5, EDGE, -TRAY[0], 0.0, BACK)
	k.sol_box(TRAY[0], -0.5, EDGE, HALF, 0.0, BACK)
	k.sol_box(-TRAY[0], -0.5, TRAY[2], TRAY[0], -0.01, BACK)
	# the threshold, the rill cut through it
	for s: float in [-1.0, 1.0]:
		k.flat("blk", Cd.rect2(minf(s * 0.18, s * 2.2), BACK, maxf(s * 0.18, s * 2.2), 6.72), 0.003)
	# the rill: marble sides, a hair of brass
	for s: float in [-1.0, 1.0]:
		k.quad("cal", Vector3(s * 0.18, -0.16, TRAY[2]), Vector3(s * 0.18, -0.16, 7.4), Vector3(s * 0.18, 0.0, 7.4), Vector3(s * 0.18, 0.0, TRAY[2]), Vector3(-s, 0, 0))
		k.bx("brass", minf(s * 0.18, s * 0.215), -0.01, TRAY[2], maxf(s * 0.18, s * 0.215), 0.004, 6.72, 0.0, "bns")
	Flow.ribbon(k, "wa.rill", PackedVector2Array([v2(0, 7.4), v2(0, TRAY[2] - 0.01)]), 0.36, -0.03)
	for y: float in [-0.9, 3.0]:      # two flat stones over it, for whoever crosses
		k.sb("cu.cm", -0.42, -0.02, y - 0.55, 0.42, 0.035, y + 0.55, 0.014, "b")
	# the tray: black stone, its water level with its rim, and nothing between it and the sky
	var t := Cd.rect2(-TRAY[0], TRAY[1], TRAY[0], TRAY[2])
	var o := Cd.inset(t, -0.20)
	k.flat("wa.black", t, WATER)
	k.flat("obs", t, -0.35)
	for q: Array in [[-TRAY[0] - 0.20, TRAY[1], -TRAY[0], TRAY[2] + 0.20], [TRAY[0], TRAY[1], TRAY[0] + 0.20, TRAY[2] + 0.20], [-TRAY[0], TRAY[2], -0.18, TRAY[2] + 0.20], [0.18, TRAY[2], TRAY[0], TRAY[2] + 0.20]]:
		k.bx("blk", q[0], -0.35, q[1], q[2], 0.012, q[3], 0.008, "b")
	assert(o.size() == 4)
	k.sol_box(-TRAY[0], -0.5, EDGE, TRAY[0], WATER - 0.02, TRAY[2])
	k.sol_box(-SX + SW, 0.0, EDGE - 0.05, SX - SW, 1.0, EDGE + 0.05)      # (nobody walks over the lip)


# ------------------------------------------------------------------ eighteen
static func _columns(z: Node3D, k: Cd) -> void:
	var at := spots()
	for j in at.size():
		var c: Array = COLUMNS[j]
		var o: Dictionary = (c[2] as Dictionary).duplicate()
		o["cap"] = 0.66
		o["name"] = "_v%d" % j
		var nm := _fitted(k, COL, float(c[1])) if str(c[0]) == "fitted" else k.column(str(c[0]), COL, float(c[1]), o)
		k.put(nm, Transform3D(Basis.IDENTITY, Vector3(at[j].x, 0.0, at[j].y)))
		# a ring of black stone let into the floor round its foot
		var r := float(c[1]) * 2.1 + 0.34
		k.band("blk", Cd.rect2(at[j].x - r, at[j].y - r, at[j].x + r, at[j].y + r), Cd.rect2(at[j].x - r + 0.09, at[j].y - r + 0.09, at[j].x + r - 0.09, at[j].y + r - 0.09), 0.003)
		k.bx("maho", at[j].x - 0.42, COL, at[j].y - 0.42, at[j].x + 0.42, 9.62, at[j].y + 0.42, 0.02, "t")
		z.thing({"id": "talar.col.%d" % j, "p": Vector3(at[j].x, 1.5, at[j].y), "kind": "look", "reach": 1.9})


## a round wall: courses of dark stones fitted dry, each cut to the one under it, so that none has only four corners; a hand thinner at the top than at the foot
static func _fitted(k: Cd, h: float, r: float) -> String:
	const NM := "col_fitted"
	if k.has_part(NM):
		return NM
	var p := k.piece(NM)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1111
	var top := h - 0.62
	var at := func(y: float) -> float: return r * lerpf(1.10, 0.86, y / top)
	# the courses: where each ends, and where its stones meet
	var ys := [0.0]
	while float(ys[-1]) < top - 0.95:
		ys.append(float(ys[-1]) + rng.randf_range(0.50, 0.74) * lerpf(1.12, 0.86, float(ys[-1]) / top))
	ys.append(top)
	var joints: Array = []
	var turn := 0.0
	for j in ys.size() - 1:
		var n := 4 if j % 3 else 5
		turn += PI / n + rng.randf_range(-0.12, 0.12)
		var one := PackedFloat32Array()
		for i in n:
			one.append(fposmod(turn + TAU * i / n + rng.randf_range(-0.16, 0.16), TAU))
		one.sort()
		joints.append(one)
	# where one course lies on another the line goes up and down: at each joint below it takes a step, and at one place more
	var steps: Array = [[]]
	for j in range(1, ys.size() - 1):
		var one: Array = []
		var up := rng.randf() < 0.5
		for a: float in joints[j - 1]:
			one.append([a, rng.randf_range(0.02, 0.095) * (1.0 if up else -1.0)])
			up = not up
		one.append([fposmod(float(one[0][0]) + 0.62, TAU), rng.randf_range(-0.05, 0.05)])
		one.sort_custom(func(q: Array, w: Array) -> bool: return float(q[0]) < float(w[0]))
		steps.append(one)
	steps.append([])
	var line := func(j: int, a: float) -> float:
		var one: Array = steps[j]
		if one.is_empty():
			return ys[j]
		var b := fposmod(a, TAU)
		var was: float = one[-1][1]
		for q: Array in one:
			var t := clampf((b - float(q[0])) / 0.045, 0.0, 1.0)
			if t <= 0.0:
				break
			was = lerpf(was, float(q[1]), t)
		return float(ys[j]) + was
	for j in ys.size() - 1:
		var one: PackedFloat32Array = joints[j]
		for i in one.size():
			var a0 := one[i]
			var a1 := one[(i + 1) % one.size()] + (TAU if i == one.size() - 1 else 0.0)
			var gap := 0.0035 / r
			var cols := PackedFloat32Array([a0 + gap, a0 + gap + 0.009 / r, a0 + gap + 0.030 / r])
			var m := maxi(3, ceili((a1 - a0 - 0.12 / r) / 0.11))
			for q in range(1, m):
				cols.append(lerpf(a0 + 0.06 / r, a1 - 0.06 / r, float(q) / m))
			cols.append_array([a1 - gap - 0.030 / r, a1 - gap - 0.009 / r, a1 - gap])
			for e in 2:      # (and where a line it touches takes a step)
				for q: Array in steps[j + e]:
					for d: float in [0.0, 0.045]:
						var a := a0 + fposmod(float(q[0]) + d - a0, TAU)
						if a > a0 + 0.07 / r and a < a1 - 0.07 / r:
							cols.append(a)
			cols.sort()
			var belly := rng.randf_range(0.0015, 0.0045)
			var rows: Array = []
			for w in 7:
				var row := PackedVector3Array()
				for a in cols:
					var lo: float = line.call(j, a)
					var hi: float = line.call(j + 1, a)
					lo += 0.0035
					hi -= 0.0035
					var y: float = [lo, lo + 0.009, lo + 0.030, (lo + hi) * 0.5, hi - 0.030, hi - 0.009, hi][w]
					var off := minf(minf(y - lo, hi - y), minf(a - a0 - gap, a1 - gap - a) * r)
					var d: float = at.call(y)
					d += -0.014 * pow(1.0 - clampf(off / 0.028, 0.0, 1.0), 2.0) + belly * smoothstep(0.0, 0.22, off)
					row.append(Vector3(cos(a) * d, y, sin(a) * d))
				rows.append(row)
			var key: String = ["cu.#57534c", "cu.#4b4a47", "cu.#645e52", "cu.#504c49"][rng.randi() % 4]
			var bf := p.buf(key)
			var n0 := bf.u.size()
			p.sheet(key, rows, false, -1.0)
			var u := bf.u
			var off2 := Vector2(rng.randf() * 7.0, rng.randf() * 7.0)
			for q in range(n0, u.size()):
				u[q] += off2
			bf.u = u
	p.lathe("cu.#262422", PackedVector2Array([v2(r * 1.10 - 0.020, 0.0), v2(r * 0.86 - 0.020, top)]), 24)      # (what one sees in the joints)
	# its head: three slabs of red stone, each a step wider
	for q: Array in [[0.40, 0.0, 0.17], [0.52, 0.17, 0.36], [0.66, 0.36, 0.62]]:
		p.prism("cu.#5b3a32", Cd.cruci(q[0], q[0], 2, float(q[0]) * 0.17), top + float(q[1]), top + float(q[2]), {"bot": true})
	for q: Array in [[r * 1.10 + 0.24, 0.0, 0.12], [r * 1.10 + 0.12, 0.12, 0.26]]:      # and its foot: two of the same, the wider below
		p.prism("cu.#5b3a32", Cd.cruci(q[0], q[0], 2, float(q[0]) * 0.17), q[1], q[2])
	return NM


# ------------------------------------------------------------------ the Hall's wall, as the porch sees it
static func _wall(k: Cd, x0: float, x1: float, zz: float, ops: Array, bands: Array, o := {}) -> void:
	for op: Dictionary in ops:
		op["s"] = x1 - float(op["x"])      # (one faces it from the north: it runs from east to west)
	k.wall2(v2(x0, zz), v2(x1, zz), v2((x0 + x1) * 0.5, zz - 5.0), 0.0, TOP, ops, bands, o)


static func _back(z: Node3D, k: Cd) -> void:
	var bands := [[0.0, 1.3, "poly", 0.05], [1.3, 1.42, "cu.bk", 0.09], [1.42, 7.6, "even"], [7.6, 7.68, "gilt", 0.03], [7.68, 8.9, "cv.wh"], [8.9, 8.98, "gilt", 0.03], [8.98, TOP, "cu.cm"]]
	# the door: four arches of tile, one in the other, lapis and turquoise by turns, a hair of alabaster between them. The arch over the roof is the same, four times as large
	var orders: Array = [[0.10, -0.08, "cal"], [0.24, 0.17, "gz.tq"], [0.06, 0.04, "cal"], [0.38, 0.20, "haft"], [0.06, 0.04, "cal"], [0.24, 0.17, "bk.t"], [0.06, 0.04, "cal"], [0.24, 0.15, "kash"], [0.06, 0.05, "gilt"]]
	_wall(k, -12.0, 12.0, BACK, [{"x": 0.0, "w": 4.4, "h": 8.0, "head": "persian", "n": 14, "deep": 1.30, "rev": "gn.wh", "sill": "", "orders": orders}], bands, {"t": 0.7})
	for s: float in [-1.0, 1.0]:
		k.sol_box(minf(s * (HALF - 0.4), s * HALF), 0.0, BACK, maxf(s * (HALF - 0.4), s * HALF), TOP, WINGS + 0.15)      # (the end of it, as far as the wing's front)
	for s: float in [-1.0, 1.0]:      # the two piers, a prayer wheel as tall as a house in each
		var a := minf(s * 12.0, s * 18.5)
		var b := maxf(s * 12.0, s * 18.5)
		_wall(k, a, b, PIER, [{"x": s * 15.25, "y": 0.62, "w": 3.1, "h": 6.6, "head": "persian", "n": 12, "deep": 1.7, "rev": "leafg", "sill": "blk", "shut": true, "orders": [[0.09, -0.06, "gilt"], [0.40, 0.10, "haft"], [0.07, 0.05, "gilt"]]}],
			[[0.0, 1.3, "poly", 0.05], [1.3, 1.42, "cu.bk", 0.09], [1.42, 8.9, "even"], [8.9, 8.98, "gilt", 0.03], [8.98, TOP, "cu.cm"]], {"solid": false})
		# (the wall's foot stops at the niche's sides: what lies under its sill is one block)
		k.bx("poly", s * 15.25 - 1.55, 0.0, PIER - 0.045, s * 15.25 + 1.55, 0.60, PIER + 0.3, 0.0, "bns")
		k.sol_box(a, 0.0, PIER, b, TOP, BACK)
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(s * 15.25, 0.62, PIER + 1.70)))
		k.skin("leafg.v", -1.55, 1.55, 0.0, 6.6, [], 0.0)      # (gold behind it, in the shade, and nobody has touched that)
		k.pop()
		for e: float in [-1.0, 1.0]:      # the pier's sides, back to the wall
			var x := s * 15.25 + e * 3.25
			k.on_wall(v2(x, PIER), v2(x, BACK), v2(x + e * 5.0, 4.0))
			for q: Array in bands:
				k.skin(q[2], 0.0, BACK - PIER, q[0], q[1], [], q[3] if q.size() > 3 else 0.0)
			Evening.tree(k, "narrow", (BACK - PIER) * 0.5, s * e > 0.0, 1.0, 0.0, BACK - PIER)
			k.pop()
		Evening.pier(k, PIER, a, b)
		var dr := "talarwheel"
		var p := Cd.new()
		Parts.drum_into(p, 1.08, 4.4, "copr", 48)
		p.song("ink.k", "air", 0.0, 0.0, 0.01)      # (a stuff the drum needs read)
		for j in 7:
			_letters(p, ["air", "xanadu", "circle", "loud", "air", "decree", "circle"][j], 1.085, 0.97 + 0.372 * j, 0.33)
		for j in 8:      # the bars one pushes
			var t := TAU * j / 8.0
			p.tube("gilt.2", PackedVector3Array([Vector3(cos(t) * 1.06, 0.42, sin(t) * 1.06), Vector3(cos(t) * 1.34, 0.42, sin(t) * 1.34)]), 0.022, 8, true)
		p.tube("gilt.2", _ring3(1.34, 0.42, 48), 0.030, 8)
		p.lathe("iron", PackedVector2Array([v2(0.09, -0.02), v2(0.09, 0.05), v2(0.0, 0.05)]), 12)
		var mv: Node3D = z.mover("%s_%s" % [dr, "w" if s < 0.0 else "e"], p, Transform3D(Basis.IDENTITY, Vector3(s * 15.25, 0.78, PIER + 0.56)), false)
		k.sol_cyl(Vector3(s * 15.25, 0.6, PIER + 0.56), 1.2, 4.4)
		k.lathe_at("blk", v2(s * 15.25, PIER + 0.56), PackedVector2Array([v2(0.50, 0.62), v2(0.46, 0.76), v2(0.0, 0.77)]), 32)
		var st := {"w": 0.10}
		z.tick(func(dt: float) -> void:
			st["w"] = move_toward(float(st["w"]), 0.10, dt * 0.16)
			mv.rotate_y(-dt * float(st["w"])))
		z.thing({"id": "talar.wheel", "p": Vector3(s * 15.25, 1.4, PIER - 0.6), "kind": "use", "reach": 2.0, "act": func() -> void: st["w"] = 1.3})
		# the wall's ends: the evening goes on there, and the seat under it runs the whole way
		_wall(k, minf(s * 18.5, s * HALF), maxf(s * 18.5, s * HALF), BACK, [], bands, {"t": 0.7})
	Evening.wall(k, BACK)
	z.thing({"id": "talar.wall", "p": Vector3(-6.6, 2.1, BACK - 0.05), "kind": "look", "reach": 5.0})
	z.thing({"id": "talar.turned", "p": Vector3(-Evening.HER, 2.05, BACK - 0.05), "kind": "look", "reach": 4.2})
	for q: Array in [[-HALF, -18.6, BACK], [18.6, HALF, BACK]]:
		_seat(k, q[0], q[1], q[2])
	_seat(k, 8.6, 11.9, BACK)
	# (on the other side there is no seat: there stood something already, when the porch was built)
	k.put(House.oath(k), Transform3D(Basis(Vector3.UP, PI), Vector3(OATH, 0.0, BACK - 0.10)))
	z.thing({"id": "talar.oath", "p": Vector3(OATH + 0.1, 1.62, BACK - 0.45), "kind": "look", "reach": 3.4})
	z.thing({"id": "talar.ninth", "p": Vector3(OATH - House.round_at(House.NINTH).x, House.round_at(House.NINTH).y, BACK - 0.41), "kind": "use", "reach": 1.9})
	# a cornice of cells under the ceiling, all along
	var line := PackedVector2Array([v2(-HALF, BACK), v2(-18.5, BACK), v2(-18.5, PIER), v2(-12.0, PIER), v2(-12.0, BACK), v2(12.0, BACK), v2(12.0, PIER), v2(18.5, PIER), v2(18.5, BACK), v2(HALF, BACK)])
	k.sweep("cu.cm", line, PackedVector2Array([v2(0.0, 9.30), v2(0.05, 9.32), v2(0.07, 9.42), v2(0.16, 9.52), v2(0.26, 9.56), v2(0.27, 9.72), v2(0.40, 9.80), v2(0.42, TOP)]), 0.0, {"at": v2(0, -40.0)})
	k.sweep("gilt", line, PackedVector2Array([v2(0.27, 9.70), v2(0.30, 9.73), v2(0.27, 9.76)]), 0.0, {"at": v2(0, -40.0)})


static func _ring3(r: float, y: float, n: int) -> PackedVector3Array:
	var o := PackedVector3Array()
	for j in n + 1:
		o.append(Vector3(cos(TAU * j / n) * r, y, sin(TAU * j / n) * r))
	return o


## a line of the Song round a drum, as often as it goes
static func _letters(p: Cd, id: String, r: float, y: float, h: float, key := "ink.k") -> void:
	var one := p.song_long(id, h) + h * 0.7
	var times := maxi(1, floori(TAU * r / one))
	var full := TAU * r / times
	for q in times:
		var n := maxi(4, ceili(full / 0.16))
		for j in n:      # (each a strip as wide as a hand, so that it goes round)
			var a0 := TAU * q / times + TAU / times * j / n
			var a1 := TAU * q / times + TAU / times * (j + 1) / n
			var u0 := float(j) / n * full / (one - h * 0.7)
			var u1 := float(j + 1) / n * full / (one - h * 0.7)
			var cut: Dictionary = Cd.Song.cut(id)
			var P := func(a: float, yy: float) -> Vector3: return Vector3(sin(a) * r, yy, cos(a) * r)
			var x0 := float(cut["x"]) + float(cut["w"]) * u0
			var x1 := float(cut["x"]) + float(cut["w"]) * u1
			if u1 > 1.0:      # (past the line's end: the sheet's bare edge)
				x0 = 1.02
				x1 = 1.02 + (u1 - u0) * float(cut["w"])
			p.piece_of(key, P.call(a0, y), P.call(a1, y), P.call(a1, y + h), P.call(a0, y + h), Rect2(x0, cut["y"], x1 - x0, cut["h"]))


## the stone seat along the wall, felt on it here and there
static func _seat(k: Cd, x0: float, x1: float, zz: float) -> void:
	k.sb("cu.bk", x0, 0.36, zz - 0.56, x1, 0.45, zz - 0.03, 0.018, "bs")
	k.bx("poly", x0 + 0.05, 0.0, zz - 0.48, x1 - 0.05, 0.36, zz - 0.03, 0.0, "bst")
	var n := maxi(1, int((x1 - x0) / 1.7))
	var hues := ["ma", "nv", "ma", "br", "nv", "ma"]
	for j in n:
		var x := x0 + (x1 - x0) * (j + 0.5) / n
		k.put(Parts.rug(k, "br.wheel" if j % 3 == 0 else ("br.horn" if j % 3 == 1 else "rp." + str(hues[j % 6])), 1.25, 0.50), Transform3D(Basis.IDENTITY, Vector3(x, 0.45, zz - 0.30)))


# ------------------------------------------------------------------ the ceiling
static func _ceiling(z: Node3D, k: Cd) -> void:
	var xs := [-HALF, -27.0, -19.5, -12.0, -4.5, 4.5, 12.0, 19.5, 27.0, HALF]
	var zs := [-5.4, -4.5, 0.0, 4.0, BACK]
	# the great beams along the rows, the lesser across; their undersides are painted
	for y: float in [-4.5, 0.0, 4.0]:
		k.bx("maho", -HALF, 9.62, y - 0.23, HALF, TOP + 0.02, y + 0.23, 0.02, "tew")
		k.bx("marq", -HALF, 9.612, y - 0.17, HALF, 9.63, y + 0.17, 0.0, "tewns")
		for e: float in [-1.0, 1.0]:
			k.bx("gilt", -HALF, 9.90, y + e * 0.235 - 0.02, HALF, 9.94, y + e * 0.235 + 0.02, 0.008, "ew")
	for x: float in [-27.0, -19.5, -12.0, -4.5, 4.5, 12.0, 19.5, 27.0]:
		var z1: float = BACK if absf(x) < 11.0 or absf(x) > 19.0 else PIER
		k.bx("maho", x - 0.17, 9.70, -5.4, x + 0.17, TOP + 0.02, z1, 0.02, "tns")
	k.bx("maho", -HALF, 9.62, -5.64, HALF, TOP + 0.02, -5.4, 0.02, "tew")
	# between them mirrors, no bigger than a thumb, in a net of gilt; under them the sun off the water
	for a in xs.size() - 1:
		for b in zs.size() - 1:
			var x0 := float(xs[a]) + (0.17 if a > 0 else 0.0)
			var x1 := float(xs[a + 1]) - (0.17 if a < xs.size() - 2 else 0.0)
			var y0 := float(zs[b]) + (0.23 if b > 0 else 0.0)
			var y1 := float(zs[b + 1]) - (0.23 if b < zs.size() - 2 else 0.0)
			if b == 3 and absf((x0 + x1) * 0.5) > 11.9 and absf((x0 + x1) * 0.5) < 18.6:
				continue
			var p := Cd.rect2(x0, y0, x1, y1)
			if (x1 - x0) > 5.0 and (y1 - y0) > 3.0:
				# a frame of painted cedar, a gilt rod, and in it the glass
				var fr := Cd.inset(p, 0.44)
				k.band("cedar", p, fr, TOP - 0.05, false)
				for e: Array in [[x0 + 0.44, y0 + 0.44, x1 - 0.44, y0 + 0.47], [x0 + 0.44, y1 - 0.47, x1 - 0.44, y1 - 0.44], [x0 + 0.44, y0 + 0.44, x0 + 0.47, y1 - 0.44], [x1 - 0.47, y0 + 0.44, x1 - 0.44, y1 - 0.44]]:
					k.bx("gilt", e[0], TOP - 0.085, e[1], e[2], TOP + 0.01, e[3], 0.010, "t")
				k.flat("ai.l", fr, TOP, false)
				# (a star of white glass in the blue; a smaller one, of lacquer, hangs in it)
				var c := v2((x0 + x1) * 0.5, (y0 + y1) * 0.5)
				var st := Rooms.shape("star", 2.9, 2.9, c)
				k.prism("gilt", st, TOP - 0.05, TOP + 0.01, {"bot": false, "top": false})
				k.band("gilt", st, Cd.scaled(st, 0.955, c), TOP - 0.05, false)
				k.flat("ai.t", Cd.scaled(st, 0.955, c), TOP - 0.042, false)
				var s2 := Cd.scaled(st, 0.36, c)
				k.taper("gilt", Cd.scaled(st, 0.10, c), TOP - 0.16, s2, TOP - 0.045, {"bot": true, "top": false})
			else:
				k.flat("ai.l", p, TOP, false)
			k.flat("cau.sun", p, TOP - 0.17, false)


# ------------------------------------------------------------------ the roof's edge: cells under it, the Song along it, a crest
static func _eave(z: Node3D, k: Cd) -> void:
	var line := PackedVector2Array([v2(-HALF - 0.0, -5.6), v2(HALF + 0.0, -5.6)])
	var front := PackedVector2Array([v2(-HALF - 0.9, BACK), v2(-HALF - 0.9, -6.7), v2(HALF + 0.9, -6.7), v2(HALF + 0.9, BACK)])
	# the soffit steps out over the edge in three rows of cells
	k.honey(["gn.wh", "gz.tq", "gn.wh"], "gilt", line, 9.62, 3, 0.46, 0.20, 0.36, {"closed": false, "at": v2(0, -40.0)})
	k.quad("maho", Vector3(-HALF - 0.9, 10.22, -6.7), Vector3(HALF + 0.9, 10.22, -6.7), Vector3(HALF + 0.9, 10.22, -5.5), Vector3(-HALF - 0.9, 10.22, -5.5), Vector3.DOWN)
	for s: float in [-1.0, 1.0]:      # the ends: a gable of boards over the way to the terraces, the ceiling's edge closed
		var x := s * HALF
		k.quad("maho", Vector3(x, 10.22, -6.7), Vector3(x + s * 0.9, 10.22, -6.7), Vector3(x + s * 0.9, 10.22, BACK), Vector3(x, 10.22, BACK), Vector3.DOWN)
		k.bx("maho", minf(x, x + s * 0.12), 9.62, -5.6, maxf(x, x + s * 0.12), 10.24, BACK, 0.02, "t")
		k.on_wall(v2(x + s * 0.9, -6.7), v2(x + s * 0.9, BACK), v2(x + s * 9.0, 0.0), 10.22)
		_fascia(k, BACK + 6.7)
		k.pop()
	k.on_wall(front[1], front[2], v2(0, -40.0), 10.22)
	_fascia(k, HALF * 2.0 + 1.8)
	k.pop()
	k.band("cu.bk", _grow3(front, 0.10), _grow3(front, -0.5), ROOF + 0.02)
	for q: Array in [[0, 1, Vector3(-1, 0, 0)], [1, 2, Vector3(0, 0, -1)], [2, 3, Vector3(1, 0, 0)]]:
		var o := _grow3(front, 0.10)
		var a := o[q[0]]
		var b := o[q[1]]
		k.quad("cu.bk", Vector3(a.x, ROOF - 0.12, a.y), Vector3(b.x, ROOF - 0.12, b.y), Vector3(b.x, ROOF + 0.02, b.y), Vector3(a.x, ROOF + 0.02, a.y), q[2])
		k.quad("cu.bk", Vector3(front[q[0]].x, ROOF - 0.12, front[q[0]].y), Vector3(front[q[1]].x, ROOF - 0.12, front[q[1]].y), Vector3(b.x, ROOF - 0.12, b.y), Vector3(a.x, ROOF - 0.12, a.y), Vector3.DOWN)
	k.crest("pt.wh", PackedVector2Array([v2(-HALF - 0.75, -6.55), v2(HALF + 0.75, -6.55)]), ROOF + 0.02, 0.70, 0.62, {"kind": "step", "t": 0.26})
	for s: float in [-1.0, 1.0]:
		k.crest("pt.wh", PackedVector2Array([v2(s * (HALF + 0.75), -6.2), v2(s * (HALF + 0.75), BACK)]), ROOF + 0.02, 0.70, 0.62, {"kind": "step", "t": 0.26})
	k.flat("clay", Cd.rect2(-HALF - 0.4, -6.2, HALF + 0.4, BACK), ROOF - 0.10)
	k.sol_floor(Cd.rect2(-HALF - 0.9, -6.7, HALF + 0.9, BACK), ROOF - 0.10, 0.8)
	# mats against the sun, one from column to column, rolled up under the eave; two are let down as far as somebody wanted them this morning
	for q: Array in [[-23.25, 2.3], [-15.75, 0.0], [-8.25, 0.0], [8.25, 0.35], [15.75, 0.0], [23.25, 1.2]]:
		k.put(_mat(k, q[1]), Transform3D(Basis(Vector3.UP, PI), Vector3(q[0], 9.56, -5.24)))


## a plaited mat for the sun, 6.3 m broad and 5.6 long, let down by so much: the rest is a roll at its foot, held in three slings of cord
static func _mat(k: Cd, down: float) -> String:
	var nm := "talar_mat_%d" % roundi(down * 100)
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	var W := 6.3
	var R := sqrt(maxf(0.2, 5.6 - down) * 0.013 / PI)
	var sag := func(x: float) -> float: return -0.030 * pow(absf(sin((x / W + 0.5) * PI * 3.0)), 1.4) - 0.012 * sin(x * 0.9 + down)
	p.tube("oak", PackedVector3Array([Vector3(-W * 0.5 - 0.1, 0, 0), Vector3(W * 0.5 + 0.1, 0, 0)]), 0.032, 8, true)
	var foot := -down - R - 0.05
	if down > 0.02:
		Parts.cloth(p, "reedm", W, down + 0.05, 36, 6, func(u: float, v: float) -> Vector3:
			var x := (u - 0.5) * W
			return Vector3(x, -v * (down + 0.05) + sag.call(x) * v, -0.012 + 0.018 * sin(x * 1.3) * v), true, true)
		for e: float in [-1.0, 1.0]:      # (bound in blue along its sides)
			p.bx("wo.#1f2f57", minf(e * W * 0.5, e * (W * 0.5 - 0.09)), foot, -0.020, maxf(e * W * 0.5, e * (W * 0.5 - 0.09)), 0.0, -0.004, 0.0, "")
	var line := PackedVector3Array()
	for j in 37:
		var x := W * (j / 36.0 - 0.5)
		line.append(Vector3(x, foot + sag.call(x), 0.0))
	p.tube("reedm", line, R, 16, false)
	for e: float in [-1.0, 1.0]:      # its ends: bound in blue, and in them one sees how often it goes round
		p.tube("wo.#1f2f57", PackedVector3Array([Vector3(e * (W * 0.5 - 0.10), foot + sag.call(e * W * 0.5), 0), Vector3(e * W * 0.5, foot + sag.call(e * W * 0.5), 0)]), R + 0.008, 16, false)
		p.push(Transform3D(Basis(Vector3.UP, e * PI * 0.5), Vector3(e * W * 0.5, foot + sag.call(e * W * 0.5), 0)))
		var n := int(R / 0.013)
		for j in n:
			var r := R * (1.0 - float(j) / n)
			p.lathe_z("reedm" if j % 2 == 0 else "wd.#5b4a30", Vector3(0, 0, -0.001 - 0.0015 * j), r, 0.004, 18)
		p.pop()
	for x: float in [-W / 3.0, 0.0, W / 3.0]:      # the slings: down before it, round under it, and up behind
		var y := foot + float(sag.call(x))
		var c := PackedVector3Array([Vector3(x, 0.03, 0.030)])
		for j in 11:
			var a := PI * j / 10.0
			c.append(Vector3(x, y - sin(a) * (R + 0.007), cos(a) * (R + 0.007)))
		c.append(Vector3(x, 0.03, -0.030))
		p.tube("wo.#7a261c", c, 0.0085, 6)
	# the pull: three cords in one, a turn round nothing, and a tassel for whoever has to reach it
	var pull := PackedVector3Array()
	for j in 12:
		var t := j / 11.0
		pull.append(Vector3(W * 0.5 - 0.42 + 0.03 * sin(t * 5.0), 0.02 - t * (2.9 + down * 0.4), 0.055 + 0.02 * sin(t * 9.0)))
	p.tube("wo.#7a261c", pull, 0.011, 6)
	Parts.tassel(p, "wo.#7a261c", pull[11], 1.5)
	return nm


static func _grow3(l: PackedVector2Array, d: float) -> PackedVector2Array:
	return PackedVector2Array([l[0] + v2(-d, 0), l[1] + v2(-d, -d), l[2] + v2(d, -d), l[3] + v2(d, 0)])


static func _fascia(k: Cd, L: float) -> void:
	k.skin("cu.bk", 0.0, L, 0.0, 0.10, [], 0.0)
	k.skin("ink.t", 0.0, 0.01, 0.10, 0.12, [], -0.02)
	k.frieze("ink.b", ["air", "xanadu"], 0.0, L, 0.10, 0.92, 0.0, {"gold": "gilt"})
	k.skin("cu.bk", 0.0, L, 1.02, 1.18, [], 0.0)
	k.bx("gilt", 0.0, 0.06, 0.0, L, 0.115, 0.03, 0.01, "nbew")
	k.bx("gilt", 0.0, 1.00, 0.0, L, 1.055, 0.03, 0.01, "nbew")


# ------------------------------------------------------------------ thirty-six risers, twice
static func _stairs(z: Node3D, k: Cd) -> void:
	var n := 36
	var h := DOWN / n
	var g := RUN / n
	for s: float in [-1.0, 1.0]:
		var c := s * SX
		for j in n:
			var y := -h * (j + 1)
			var zz := EDGE - g * j
			for e: float in [-1.0, 1.0]:      # half of a riser, and the other half
				var x0 := c - (0.0 if e < 0.0 else -SW)      # (seen from the north its left hand is to the east)
				var x1 := c - (SW if e < 0.0 else 0.0)
				k.quad(["kash", "haft", "kash", "bk.t", "haft", "kash", "mtur"][(j * 3 + int(s > 0.0)) % 7], Vector3(x0, y, zz), Vector3(x1, y, zz), Vector3(x1, y + h - 0.035, zz), Vector3(x0, y + h - 0.035, zz), Vector3(0, 0, -1))
			if j < n - 1:
				_tread(k, c, y, zz - g - 0.018, zz, j * 2 + int(s > 0.0))
			else:
				k.flat("cu.cm", Cd.rect2(c - SW, zz - g, c + SW, zz), y + 0.002)
		k.bx("cu.cm", c - SW, -0.035, EDGE - 0.018, c + SW, 0.0, EDGE + 0.02, 0.007, "ewsb")
		_mended(k, c, s, n, h, g)
		# before the lowest step a sill of dark stone, as deep as a stride, on which everybody looks up (the yard's paving ends there: cd_z_court.gd _holes)
		k.flat("cu.sl", Cd.rect2(minf(s * 3.0, s * 14.8), EDGE - RUN - 0.60, maxf(s * 3.0, s * 14.8), EDGE - RUN), -DOWN)
		k.flat("cu.cm", Cd.rect2(minf(s * 3.0, s * 14.8), EDGE - RUN - 0.60, maxf(s * 3.0, s * 14.8), EDGE - RUN - 0.54), -DOWN + 0.002)
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(c, 0.0, EDGE)))
		k.sol_hull(PackedVector3Array([Vector3(-SW, 0, 0), Vector3(SW, 0, 0), Vector3(-SW, -0.5, 0), Vector3(SW, -0.5, 0), Vector3(-SW, -DOWN, RUN), Vector3(SW, -DOWN, RUN), Vector3(-SW, -DOWN - 0.5, RUN), Vector3(SW, -DOWN - 0.5, RUN)]))      # (a slab: the Lung is under it)
		k.pop()
	# in the walls on either hand, a figure to every second step, go up the people who made them
	var tops := []
	for j in 4:
		tops.append([3.0 * j, 3.0 * (j + 1), 1.105 - 1.5 * j - 0.16])
	for s: float in [-1.0, 1.0]:
		for hand in 2:      # (first the one on the right of whoever goes up)
			var x := s * SX + (-SW + 0.004 if hand == 0 else SW - 0.004)
			Relief.climb(k, "makers", Vector3(x, 0.0, EDGE), Vector3.FORWARD, Vector3(1.0 if hand == 0 else -1.0, 0, 0), g, h, range(hand, 36, 2), tops)
			if hand == 0:      # (the eighteenth step)
				z.thing({"id": "talar.makers", "p": Vector3(x, -19.0 * h + 0.65, EDGE - 19.0 * g), "kind": "look", "reach": 2.6})
	# on their outer sides the day of the first Sultan, in registers that climb with the strides: at the top a chair, under it eight companies, and to the west, last and lowest, a ninth that was dressed off again.
	# (to the east there is a door in its place)
	for s: float in [-1.0, 1.0]:
		var x := s * 14.804
		var last := EDGE - 0.38
		Relief.register(k, "nine", Vector3(x, -0.55, last - 2.48), Vector3.BACK, Vector3(s, 0, 0), [9], 0.0, Relief.CROP)
		Relief.register(k, "nine", Vector3(x, -2.05, last - 5.52), Vector3.BACK, Vector3(s, 0, 0), [1, 0], Relief.WIDE)
		Relief.register(k, "nine", Vector3(x, -3.55, last - 8.42), Vector3.BACK, Vector3(s, 0, 0), [4, 3, 2], 2.83)
		if s < 0.0:
			Relief.register(k, "nine", Vector3(x, -5.05, last - 11.70), Vector3.BACK, Vector3(s, 0, 0), [8, 7, 6, 5], 2.98)
			z.thing({"id": "talar.nine", "p": Vector3(x - 0.05, -4.30, last - 8.8), "kind": "look", "reach": 3.6})
		else:
			Relief.register(k, "nine", Vector3(x, -5.05, EDGE - 3.42 - 8.70), Vector3.BACK, Vector3(s, 0, 0), [7, 6, 5], 2.97)
			z.thing({"id": "talar.eight", "p": Vector3(x + 0.05, -4.30, EDGE - 7.8), "kind": "look", "reach": 3.6})
	# the walls beside them go down with the steps in four strides, a pot of flowers on every one
	var pots := ["bush", "snow", "bush", "snow"]
	for s: float in [-1.0, 1.0]:
		for q: Array in [[3.0, 4.5, false], [13.5, 14.8, true]]:
			var x0 := minf(s * float(q[0]), s * float(q[1]))
			var x1 := maxf(s * float(q[0]), s * float(q[1]))
			for j in 4:
				var y1 := 1.105 - 1.5 * j      # (so high that the band of the makers goes through under the coping, cd_relief.gd)
				var za := EDGE - 3.0 * j + (0.30 if j == 0 else 0.0)
				var zb := EDGE - 3.0 * (j + 1) - (0.5 if j == 3 else 0.0)
				var foot := -DOWN
				var lung := s > 0.0 and bool(q[2]) and j < 2      # (the Lung's door goes through the eastern one)
				var over := not bool(q[2]) and j < 2      # (the two in the middle stand on its beams)
				k.bx("reda", x0, -3.2 if over else -3.72 if lung else foot, zb, x1, y1 - 0.16, za, 0.0, "t" + ("" if lung or over else "b") + ("s" if j > 0 else ""))
				if over:
					k.sol_box(x0, -3.2, zb, x1, y1, za)
					if j == 1:
						k.sb("reda", x0, foot, zb, x1, -3.2, -10.95, 0.0, "tb")
				if lung:
					k.bx("reda", x0, foot, zb if j == 1 else -8.12, x1, -3.72, za if j == 0 else -9.08, 0.0, "tb")
					k.sol_box(x0, foot, zb if j == 1 else -8.12, x1, -3.72, za if j == 0 else -9.08)
					k.sol_box(x0, -3.72, zb, x1, y1, za)
					if j == 0:      # (the way through is limed like the room it leads to: red upon red, it looked like a frame painted on the wall)
						for e: Array in [[-8.124, -1.0], [-9.076, 1.0]]:
							for q3: Array in [[foot, foot + 1.0, "poly"], [foot + 1.0, -3.72, "wax.w"]]:
								k.quad(q3[2], Vector3(x0, q3[0], e[0]), Vector3(x1, q3[0], e[0]), Vector3(x1, q3[1], e[0]), Vector3(x0, q3[1], e[0]), Vector3(0, 0, e[1]))
						k.flat("wax.w", Cd.rect2(x0, -9.08, x1, -8.12), -3.724, false)
				k.bx("cu.cm", x0 - 0.06, y1 - 0.16, zb - 0.06, x1 + 0.06, y1, za + (0.0 if j > 0 else 0.06), 0.02, "s" if j > 0 else "")
				if not lung and not over:
					k.sol_box(x0, foot, zb, x1, y1, za)
				var pz := (za + zb) * 0.5 - (0.0 if j < 3 else 0.2)
				var px := (x0 + x1) * 0.5
				k.put(Parts.jar(k, 0.62, "gz.tq", "bron"), Transform3D(Basis.IDENTITY, Vector3(px, y1, pz)))
				if s < 0.0 and q[2] and j == 1:      # (from two in the afternoon it has the sun)
					k.put(Cats.cat(k, "long", 0), Transform3D(Basis(Vector3.UP, 2.9), Vector3(px + 0.10, y1 + 0.002, pz + 0.95)))
				z.grow().put(pots[(j + (2 if q[2] else 0)) % 4], Vector3(px, y1 + 0.58, pz), INF, 0.42 if (j + (2 if q[2] else 0)) % 2 == 0 else 1.5)
	_block(k)


## how far the stone has gone at x (from the stairs' middle), t from the riser behind (0) to the nosing (1): up on the one hand and down on the other, and a little where the children go
static func _hollow(x: float, t: float, j: int) -> float:
	var o := 0.0
	for q: Array in [[-1.72, 0.44, 0.0165], [1.66, 0.47, 0.0175], [-3.55, 0.30, 0.0060]]:
		var d := (x - float(q[0]) - 0.13 * sin(j * 1.9 + float(q[0]))) / (float(q[1]) * (1.0 + 0.16 * sin(j * 2.7)))
		o += float(q[2]) * (1.0 + 0.30 * sin(j * 3.1 + float(q[0]) * 2.0)) * exp(-d * d)
	return o * lerpf(0.40, 1.0, t * t)


## a tread, 9 m of it: hollowed where people walk, its nosing rounded over and lowest there
static func _tread(k: Cd, c: float, y: float, z0: float, z1: float, j: int) -> void:
	var xs := PackedFloat32Array([-SW])
	var x := -SW
	while x < SW - 0.001:
		x = minf(SW, x + (0.16 if absf(absf(x + 0.08) - 1.7) < 1.1 or absf(x + 3.5) < 0.6 else 0.55))
		xs.append(x)
	var b := k.buf("cu.cm")
	var from := b.v.size()
	var rows: Array = []
	for t: float in [0.0, 0.35, 0.72, 0.965]:
		var row := PackedVector3Array()
		for q in xs:
			row.append(Vector3(c + q, y - _hollow(q, t, j), lerpf(z1, z0, t)))
		rows.append(row)
	k.sheet("cu.cm", rows, false, 1.0)
	if b.n[from].y < 0.0:
		push_error("citadel: a tread that looks down")
	k.lie_flat("cu.cm", from)
	rows = []
	for q2: Array in [[0.965, 0.0], [0.99, 0.0035], [1.0, 0.0105], [1.0, 0.035]]:      # over the nosing and down
		var row := PackedVector3Array()
		for q in xs:
			var o := _hollow(q, 0.965, j)
			row.append(Vector3(c + q, y - (maxf(float(q2[1]) + o * (1.0 - float(q2[1]) / 0.035), float(q2[1]))), lerpf(z1, z0, float(q2[0]))))
		rows.append(row)
	k.sheet("cu.cm", rows, false, 1.0)


## tiles that somebody put in from another step, or from another house, when one had come off; and four that nobody has put in yet
static func _mended(k: Cd, c: float, s: float, n: int, h: float, g: float) -> void:
	var t := h - 0.035
	var keys := ["haft", "gz.nv", "kash", "gz.tq", "bk.t", "gz.#b08a3c", "mtur", "gz.wh"]
	for q in 15:
		var j := (q * 11 + (3 if s > 0.0 else 7)) % (n - 1)
		var x := c - SW + t * float(4 + (q * 17 + int(s) * 5) % 58)
		var y := -h * (j + 1)
		var zz := EDGE - g * j - 0.0016
		if absf(x - c) > SW - 0.2:
			continue
		if q % 4 == 3:      # (gone: the bed of clay, broken at one corner)
			k.face("ad.#8c5a40", PackedVector3Array([Vector3(x, y + 0.002, zz), Vector3(x - t * 0.96, y + 0.002, zz), Vector3(x - t * 1.02, y + t * 0.55, zz), Vector3(x - t * 0.80, y + t * 0.99, zz), Vector3(x + 0.004, y + t * 0.97, zz)]), Vector3(0, 0, -1))
		else:
			k.quad(keys[(q * 3 + int(s > 0.0)) % keys.size()], Vector3(x, y, zz), Vector3(x - t, y, zz), Vector3(x - t, y + t, zz), Vector3(x, y + t, zz), Vector3(0, 0, -1))


## the stair block's two flanks, with the Lung's door in the eastern
static func _block(k: Cd) -> void:
	k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(14.86, -DOWN, -8.6)))      # the Lung's door, seen from the yard: a trapezoid of black stone
	k.mould("cu.bk", Cd.outline("trap", 1.0, 2.24, 2), Cd.prof_flat(0.0, 0.17, 0.05, 0.012), false)
	k.pop()
	k.push(Transform3D(Basis(Vector3.UP, -PI * 0.5), Vector3(14.86, -DOWN, -8.6)))      # (and to whoever comes out it has a back)
	k.skin("cu.bk", -0.66, 0.66, 0.0, 2.40, [Cd.outline("trap", 1.0, 2.24, 2)], 0.0)
	k.pop()
	for s: float in [-1.0, 1.0]:
		k.quad("poly", Vector3(s * 13.45, -DOWN, EDGE), Vector3(s * 13.45, -DOWN, EDGE - 0.02), Vector3(s * 13.45, 0.0, EDGE - 0.02), Vector3(s * 13.45, 0.0, EDGE), Vector3(s, 0, 0))


# ------------------------------------------------------------------ the water between them
const FALL := 1.0              # each fall
const STAGE := 11.0 / 3.0      # from one lip to the next
const STEP := 1.92             # ... and how much lower it lies
const WIDE := 2.5              # half the water's breadth

static func _chadar(z: Node3D, k: Cd) -> void:
	var f := Flow.new()
	var spr: Array = []
	for i in 3:
		var ze := EDGE - 0.12 - STAGE * i
		var ye := WATER - STEP * i
		# the lip, a sill of black stone that the water comes over
		k.bx("blk", -3.0, ye - 0.22, ze, 3.0, ye - 0.012, ze + (0.30 if i == 0 else 0.46), 0.03, "bs" if i > 0 else "bs")
		# behind the fall eight niches, a lamp in each
		var wall_z := ze + 0.16
		var holes: Array = []
		k.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0.0, ye - FALL, wall_z)))
		for q in 8:
			var op := {"s": -2.1875 + 0.625 * q, "y": 0.13, "w": 0.38, "h": 0.62, "head": "persian", "n": 6, "deep": 0.22, "rev": "gz.wh", "shut": true}
			k.opening(op)
			holes.append(Cd.hole(op))
			k.plate("gz.wh", Cd.line_of(op), -0.22)
			k.push(Transform3D(Basis.IDENTITY, Vector3(op["s"], 0.13, -0.11)))
			k.lathe("sy.sf", PackedVector2Array([v2(0.0, 0.03), v2(0.05, 0.03), v2(0.085, 0.11), v2(0.075, 0.20), v2(0.045, 0.26), v2(0.05, 0.29)]), 12)
			k.lathe("gilt", PackedVector2Array([v2(0.075, 0.0), v2(0.05, 0.03), v2(0.0, 0.03)]), 10)
			k.pop()
		k.skin("cal", -3.0, 3.0, 0.0, FALL - 0.2, holes, 0.0)
		k.pop()
		# the fall, thin enough to see the lamps through
		var edge := PackedVector3Array()
		for q in 26:
			edge.append(Vector3(WIDE - WIDE * 2.0 * q / 25.0, ye, ze))
		f.sheet(edge, Vector3(0, 0, -0.42), ye - FALL + 0.02, {"dense": 0.62, "air": 0.08, "seg": 6, "grain": 0.55})
		# the trough it falls in, the chute that takes it on
		var zt := ze - 0.62
		var zn := ze - STAGE
		k.flat("wa.foam", Cd.rect2(-WIDE - 0.05, zt, WIDE + 0.05, wall_z), ye - FALL + 0.03)
		Flow.ribbon(k, "wa.chute", PackedVector2Array([v2(0, zt), v2(0, zn + (0.46 if i < 2 else 0.0))]), WIDE * 2.0 + 0.1, PackedFloat32Array([ye - FALL + 0.03, ye - STEP + 0.0]))
		for s: float in [-1.0, 1.0]:      # a rope of white marble along each side
			var x := s * (WIDE + 0.20)
			k.tube("cal", PackedVector3Array([Vector3(x, ye - FALL + 0.12, wall_z), Vector3(x, ye - FALL + 0.12, zt), Vector3(x, ye - STEP + 0.09, zn + 0.1)]), 0.13, 12)
			k.quad("reda", Vector3(s * 3.0, ye - FALL - 0.02, wall_z), Vector3(s * 3.0, ye - STEP - 0.02, zn), Vector3(s * (WIDE + 0.1), ye - STEP - 0.02, zn), Vector3(s * (WIDE + 0.1), ye - FALL - 0.02, wall_z), Vector3(0, 1, 0))
		spr.append(Vector3(0.0, ye - FALL + 0.08, ze - 0.28))
		k.sol_hull(PackedVector3Array([Vector3(-3, ye - FALL, ze), Vector3(3, ye - FALL, ze), Vector3(-3, ye - STEP, zn), Vector3(3, ye - STEP, zn), Vector3(-3, ye - FALL - 0.55, ze), Vector3(3, ye - FALL - 0.55, ze), Vector3(-3, ye - STEP - 0.55, zn), Vector3(3, ye - STEP - 0.55, zn)]))      # (this too: a slab)
	f.build(z, "Falls", {"rate": 1.2, "opacity": 0.72, "tint": Vector3(0.42, 0.66, 0.70), "flutter": 0.008})
	for p: Vector3 in spr:
		for x: float in [-1.6, 0.0, 1.6]:
			Flow.spray(z, p + Vector3(x, 0, 0), 0.16, {"amount": 60, "wide": 0.5, "spread": 55.0, "size": 0.32, "far": 45.0})
	# the pool at its foot, from which it goes on to the fountain
	var p0 := Cd.rect2(-3.6, -21.0, 3.6, -17.1)
	var kerb := Cd.inset(p0, -0.42)
	k.band("cu.cm", kerb, p0, -DOWN + 0.40)
	for j in 4:
		var a := kerb[j]
		var b := kerb[(j + 1) % 4]
		var c := p0[j]
		var d := p0[(j + 1) % 4]
		var m := (a + b) * 0.5 - v2(0, -19.05)
		var o := Vector3(signf(m.x) if absf(m.x) > 1.0 else 0.0, 0, 0) if absf(m.x) > 1.0 else Vector3(0, 0, signf(m.y))
		k.quad("reda", Vector3(a.x, -DOWN, a.y), Vector3(b.x, -DOWN, b.y), Vector3(b.x, -DOWN + 0.40, b.y), Vector3(a.x, -DOWN + 0.40, a.y), o)
		k.quad("gz.tq", Vector3(c.x, -DOWN - 0.3, c.y), Vector3(d.x, -DOWN - 0.3, d.y), Vector3(d.x, -DOWN + 0.40, d.y), Vector3(c.x, -DOWN + 0.40, c.y), -o)
	k.flat("wa.pool", p0, -DOWN + 0.16)
	k.flat("wa.foam", Cd.rect2(-WIDE, -18.0, WIDE, -17.1), -DOWN + 0.165)
	k.sol_box(-4.02, -DOWN, -21.42, 4.02, -DOWN + 0.40, -17.1)
	# and goes out of it over a gilt lip in the kerb, into the channel that runs to the fountain
	k.bx("blk", -0.42, -DOWN + 0.15, -21.426, 0.42, -DOWN + 0.31, -21.40, 0.0)
	k.bx("gilt", -0.47, -DOWN + 0.10, -21.60, 0.47, -DOWN + 0.15, -21.40, 0.012)
	for x: float in [-0.47, 0.42]:
		k.bx("gilt", x, -DOWN + 0.10, -21.60, x + 0.05, -DOWN + 0.33, -21.40, 0.01)
	var lip := Flow.new()
	lip.sheet(PackedVector3Array([Vector3(-0.40, -DOWN + 0.17, -21.59), Vector3(0.40, -DOWN + 0.17, -21.59)]), Vector3(0, 0, -0.55), -DOWN - 0.04)
	lip.build(z, "KerbLip", {"rate": 1.4, "opacity": 0.8})


# ------------------------------------------------------------------ the palace's foot over the court
static func _foot(z: Node3D, k: Cd) -> void:
	var st := {"lean": 0.045, "foot": [["poly", 4.1, 0.0]], "body": "poly", "frieze": {"key": "pt.ma", "h": 0.62, "disc": 2.8}, "cap": "cu.bk"}
	for s: float in [-1.0, 1.0]:
		var ops: Array = []
		for j in 11:      # niches that narrow upward, as the Andes cut them
			ops.append({"x": s * (-23.1 + 4.35 * j + 5.0), "y": 1.05, "w": 1.25, "h": 2.15, "head": "trap", "shut": true, "deep": 0.40, "rev": "lw.#4c2b28", "fill": "lw.#43272a", "fill_d": 0.39, "pic": false, "orders": [[0.14, -0.05, "reda"]]})
		Shell.wall(z, v2(minf(s * 14.8, s * END), EDGE - 0.27), v2(maxf(s * 14.8, s * END), EDGE - 0.27), v2(s * 30.0, -30.0), -DOWN, -0.02, st, _within(ops, (END - 14.8) * 0.5), {"ends": [false, false], "t": 0.8})
		for j in 11:      # a jar in each, no two neighbours alike; in two of them there is none (one has been broken, and one has never been delivered)
			var x := s * (56.5 - 4.35 * j)
			if absf(x) > 15.6 and j != (4 if s < 0.0 else 6):
				var q := (j * 5 + (2 if s > 0.0 else 0)) % 6
				k.put(Hall.vase(k, q, ["gz.tq", "gz.nv", "gz.wh", "gz.#b08a3c", "gz.#23614a", "gz.nv", "gz.tq"][(j * 3 + int(s > 0.0)) % 7]), Transform3D(Basis(Vector3.UP, 0.4 * j).scaled(Vector3.ONE * 0.62), Vector3(x + 0.05 * sin(j * 2.3), -DOWN + 1.052, EDGE - 0.27 + 0.047 + 0.205)))
		k.bx("reda", minf(s * 13.5, s * END), -0.14, EDGE - 0.12, maxf(s * 13.5, s * END), 0.004, EDGE + 0.45, 0.02, "bs")
		# along its foot, where the yard's paving ends, the eaves drip into a gutter of stones out of the river
		k.flat("river.d", Cd.rect2(minf(s * 14.8, s * END), EDGE - 0.60, maxf(s * 14.8, s * END), EDGE - 0.10), -DOWN - 0.018)
		k.bx("cu.sl", minf(s * 14.8, s * END), -DOWN - 0.06, EDGE - 0.68, maxf(s * 14.8, s * END), -DOWN + 0.006, EDGE - 0.59, 0.004, "bewn")
		k.sol_box(minf(s * 14.8, s * END), -DOWN - 0.5, EDGE - 0.68, maxf(s * 14.8, s * END), -DOWN, EDGE)
		# the parapet
		var y := EDGE + 0.12
		k.parapet("cu.cm", "ja.w", PackedVector3Array([Vector3(s * 14.6, 0, y), Vector3(s * END, 0, y)]), 1.02, {"gold": "gilt", "bay": 1.9})


static func _within(ops: Array, half: float) -> Array:
	return ops.filter(func(o: Dictionary) -> bool: return absf(float(o["x"])) + float(o["w"]) * 0.5 + 0.2 < half)


# ------------------------------------------------------------------ what stands under the porch
static func _things(z: Node3D, k: Cd) -> void:
	# the noon gong, east of the door: two posts of dark wood, a beam turned up at either end, the disc, the ram on its ropes
	var g := "noongong"
	var p := k.piece(g)
	for s: float in [-1.0, 1.0]:
		p.bx("maho", s * 1.12 - 0.10, 0.0, -0.10, s * 1.12 + 0.10, 2.95, 0.10, 0.02, "b")
		p.bx("maho", s * 1.12 - 0.14, 0.0, -0.52, s * 1.12 + 0.14, 0.22, 0.52, 0.03, "b")
		p.tube("gilt", PackedVector3Array([Vector3(s * 1.12, 0.9, 0), Vector3(s * 1.12, 0.94, 0)]), 0.155, 12, true)
		p.tube("gilt", PackedVector3Array([Vector3(s * 1.3, 2.92, 0), Vector3(s * 1.48, 3.0, 0), Vector3(s * 1.58, 3.16, 0), Vector3(s * 1.52, 3.30, 0)]), [0.09, 0.08, 0.055, 0.02], 10)
	p.bx("maho", -1.36, 2.78, -0.12, 1.36, 3.0, 0.12, 0.03)
	p.bx("gilt", -1.38, 2.86, -0.13, 1.38, 2.92, 0.13, 0.01)
	for q: Array in [["copp", 0.90, 0.00, 0.05], ["gbeat", 0.84, 0.05, 0.012], ["copp", 0.60, 0.06, 0.012], ["gbeat", 0.54, 0.07, 0.014], ["copp", 0.27, 0.08, 0.03], ["gbeat", 0.21, 0.11, 0.05]]:
		p.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 1.62, 0)))      # (it faces the court)
		p.lathe_z(q[0], Vector3(0, 0, q[2]), q[1], q[3], 56)
		p.pop()
	p.lathe_z("copp", Vector3(0, 1.62, 0), 0.90, 0.03, 56)
	for s: float in [-1.0, 1.0]:
		p.tube("sk.cr", PackedVector3Array([Vector3(s * 0.45, 2.8, 0), Vector3(s * 0.42, 2.36, 0)]), 0.014, 6)
	p.sol_box(-1.3, 0.0, -0.5, 1.3, 3.0, 0.5)
	k.put(g, Transform3D(Basis.IDENTITY, Vector3(5.75, 0.0, 4.55)))
	var ram := Cd.new()
	ram.tube("maho", PackedVector3Array([Vector3(0, 0, -0.62), Vector3(0, 0, 0.62)]), 0.075, 12, true)
	ram.tube("vt.cr", PackedVector3Array([Vector3(0, 0, 0.60), Vector3(0, 0, 0.72)]), 0.10, 12, true)
	for e: float in [-0.35, 0.35]:
		ram.tube("sk.cr", PackedVector3Array([Vector3(0, 0.07, e), Vector3(0, 1.38, e * 0.3)]), 0.010, 5)
	var hang := Vector3(5.75, 3.0, 3.40)
	k.bx("maho", 5.69, 2.94, 3.0, 5.81, 3.04, 4.6, 0.02)
	var mv: Node3D = z.mover("Ram", ram, Transform3D(Basis.IDENTITY, hang - Vector3(0, 1.38, 0)), false)
	var sw := {"t": 99.0}
	z.tick(func(dt: float) -> void:
		if float(sw["t"]) < 6.0:
			sw["t"] = float(sw["t"]) + dt
			var a := 0.34 * exp(-float(sw["t"]) * 0.55) * sin(float(sw["t"]) * 2.7)
			mv.position = hang + Vector3(0, -1.38 * cos(a), 1.38 * sin(a)))
	z.thing({"id": "talar.gong", "p": Vector3(5.75, 1.5, 3.7), "kind": "use", "reach": 2.0, "act": func() -> void: sw["t"] = 0.0})
	# west of it the ewers: a basin on a foot, five spouts of brass, towels
	var e := "ewers"
	var q := k.piece(e)
	q.lathe("cal", PackedVector2Array([v2(0.42, 0.0), v2(0.42, 0.08), v2(0.20, 0.16), v2(0.16, 0.50), v2(0.30, 0.62), v2(0.92, 0.80), v2(0.95, 0.90), v2(0.86, 0.90), v2(0.76, 0.82), v2(0.0, 0.74)]), 32)
	q.lathe("wa.pool", PackedVector2Array([v2(0.85, 0.86), v2(0.0, 0.86)]), 32)
	q.lathe("gilt", PackedVector2Array([v2(0.16, 0.74), v2(0.10, 0.90), v2(0.13, 1.15), v2(0.22, 1.32), v2(0.18, 1.46), v2(0.05, 1.58), v2(0.09, 1.68), v2(0.0, 1.84)]), 24)
	for j in 5:
		var t := TAU * j / 5.0
		q.tube("gilt", PackedVector3Array([Vector3(cos(t) * 0.18, 1.32, sin(t) * 0.18), Vector3(cos(t) * 0.34, 1.40, sin(t) * 0.34), Vector3(cos(t) * 0.44, 1.32, sin(t) * 0.44)]), 0.018, 6, true)
	q.sol_cyl(Vector3.ZERO, 0.95, 0.9)
	k.put(e, Transform3D(Basis.IDENTITY, Vector3(-5.6, 0, 3.6)))
	var fl := Flow.new()
	for j in 5:
		var t := TAU * j / 5.0
		fl.arc(Vector3(-5.6 + cos(t) * 0.44, 1.31, 3.6 + sin(t) * 0.44), Vector3(cos(t) * 0.35, 0.0, sin(t) * 0.35), 0.87, 0.009, 0.014, 5, 7)
	fl.build(z, "Ewers", {"rate": 1.1, "far": 40.0, "flutter": 0.003})
	z.thing({"id": "talar.ewers", "p": Vector3(-5.6, 1.1, 3.6), "kind": "use", "reach": 1.9})
	# the towels, on a stool beside it: a red thread for the first, two for the second
	k.push(Transform3D(Basis(Vector3.UP, 0.22), Vector3(-6.94, 0.0, 3.72)))
	k.lathe("cu.sl", PackedVector2Array([v2(0.17, 0.0), v2(0.17, 0.03), v2(0.09, 0.08), v2(0.08, 0.46), v2(0.20, 0.52), v2(0.23, 0.54), v2(0.23, 0.58), v2(0.0, 0.58)]), 28)
	k.sol_cyl(Vector3.ZERO, 0.22, 0.75)
	for j in 5:
		k.push(Transform3D(Basis(Vector3.UP, 0.05 * sin(j * 2.3)), Vector3(0.004 * sin(j * 4.1), 0.581 + 0.031 * j, 0.0)))
		k.bx(["mu.#c9bfa6", "mu.#c2b79c"][j % 2], -0.150, 0.0, -0.105, 0.150, 0.030, 0.105, 0.012)
		for i in j + 1:
			k.bx("wo.#6e2a22", -0.128 + 0.012 * i, 0.0288, -0.1052, -0.123 + 0.012 * i, 0.0304, 0.1052, 0.0, "b")
			k.bx("wo.#6e2a22", -0.128 + 0.012 * i, 0.004, -0.1056, -0.123 + 0.012 * i, 0.026, -0.1040, 0.0)
		k.pop()
	k.pop()
	z.thing({"id": "talar.lip", "p": Vector3(0, 0.3, -4.6), "kind": "look", "reach": 2.6})
	z.thing({"id": "talar.stair", "p": Vector3(9.0, 0.2, -6.4), "kind": "look", "reach": 2.4})
	z.thing({"id": "talar.ceiling", "p": Vector3(-8.25, 2.6, -2.2), "kind": "look", "reach": 2.2})
	# the usher's place: a desk one sits at on the floor, a carpet, the book of who may go in
	k.put(Parts.rug(k, z.mats.call("pic", "rg.andes", 2.0, 3.0), 2.0, 3.0), Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-10.2, 0.0, 1.9)))
	z.prop("xanadu_court_desk", Vector3(-10.2, 0.02, 1.9), PI, 1.0, {"lacquer": "wal", "jade": "serp"})
	z.thing({"id": "talar.book", "p": Vector3(-10.2, 0.8, 1.5), "kind": "read", "reach": 1.9})
	# where the litter rests: a low bench of stone, long enough for its poles
	for zz: float in [0.75, 3.15]:
		k.sol_box(10.0 - 0.95, 0.0, zz - 0.14, 10.0 + 0.95, 0.42, zz + 0.14)
		k.bx("blk", 10.0 - 0.95, 0.0, zz - 0.14, 10.0 + 0.95, 0.33, zz + 0.14, 0.0, "bt")
		var cuts := [-0.95]      # a bed for either pole, cut deeper twice: each cutting is narrower than the one before
		for s: float in [-0.62, 0.62]:
			cuts.append_array([s - 0.105, s - 0.078, s - 0.050, s + 0.050, s + 0.078, s + 0.105])
		cuts.append(0.95)
		for i in cuts.size() - 1:
			k.bx("blk" if i % 6 == 0 else "cu.bk", 10.0 + float(cuts[i]), 0.33, zz - 0.14, 10.0 + float(cuts[i + 1]), [0.42, 0.398, 0.372, 0.345, 0.372, 0.398][i % 6], zz + 0.14, 0.006 if i % 6 == 0 else 0.0, "b")
	z.thing({"id": "talar.rest", "p": Vector3(10.0, 0.6, 1.9), "kind": "look", "reach": 2.0})


# ------------------------------------------------------------------ what people bring
## whoever comes to the Hall brings something. It stands at the foot of the western stair in the cloth it was brought in, the porters take it up, and what comes down again is the cloth (tools/places.py `bundles`)
static func _bundles(z: Node3D, k: Cd) -> void:
	var put := func(nm: String, x: float, y: float, zz: float, yaw: float, w: float, d: float, h: float, s: float) -> void:
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3.ONE * s), Vector3(x, y, zz))
		k.put(nm, xf)
		k.push(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, y, zz)))
		k.sol_box(-w * 0.5, 0.0, -d * 0.5, w * 0.5, h, d * 0.5)
		k.pop()
	var low := -DOWN + 0.004
	put.call(Traces.bale(k, "kl.hen", 0.78, 0.48, 0.42), -14.16, low, -18.40, 0.06, 0.78, 0.48, 0.42, 1.0)
	put.call(Traces.bale(k, "ab.blue", 0.60, 0.42, 0.34), -14.22, low + 0.42, -18.38, -0.12, 0.60, 0.42, 0.34, 1.0)
	put.call(Traces.bundle(k, "ab.gold"), -13.66, low, -18.54, 0.7, 0.52, 0.42, 0.34, 1.42)
	put.call(Traces.bundle(k, "rd.sea"), -14.90, low, -18.66, -0.4, 0.60, 0.46, 0.38, 1.62)
	put.call(Traces.bundle(k, "ab.red"), -14.32, low, -19.00, 0.25, 0.44, 0.34, 0.28, 1.16)
	k.put(Shed.basket(k, "egg", 0.20), Transform3D(Basis(Vector3.UP, 1.1), Vector3(-13.78, low, -18.98)))
	k.sol_cyl(Vector3(-13.78, low, -18.98), 0.19, 0.22)
	# (hers: she sits on it, and then she knows where it is)
	put.call(Traces.bale(k, "rd.madder", 0.74, 0.50, 0.42), -15.95, low, -19.30, 0.16, 0.74, 0.50, 0.42, 1.0)
	k.put(Traces.bundle(k, "ab.green"), Transform3D(Basis(Vector3.UP, 0.9), Vector3(-15.42, low, -19.10)))
	k.put(Parts.rug(k, "kl.sadu", 0.78, 0.62, "", ""), Transform3D(Basis(Vector3.UP, 0.5), Vector3(-16.72, low + 0.002, -19.42)))
	# above, by the parapet: what has got so far; and the cloths, washed and folded, that nobody has come for
	put.call(Traces.bale(k, "kl.brown", 0.72, 0.46, 0.40), -17.30, 0.0, -5.28, 0.04, 0.72, 0.46, 0.40, 1.0)
	put.call(Traces.bundle(k, "ab.blue"), -17.98, 0.0, -5.30, -0.5, 0.52, 0.40, 0.34, 1.42)
	put.call(Traces.bundle(k, "rd.plum"), -17.34, 0.40, -5.28, 0.4, 0.40, 0.30, 0.25, 1.06)
	var y := 0.0
	for q: Array in [["ab.red", 5], ["wo.#2b4a5e", 3], ["ab.gold", 4], ["mu.#b9a88a", 3], ["ab.green", 5], ["wo.#6e2a22", 3], ["ab.blue", 4], ["wo.#40603c", 2], ["ab.red", 3]]:
		k.put(Parts.folded(k, q[0], 0.46, 0.34, q[1], 0.013), Transform3D(Basis(Vector3.UP, 0.09 * sin(y * 31.0)), Vector3(-16.36, y, -5.36)))
		y += 0.013 * float(q[1]) + 0.004
	k.sol_box(-16.60, 0.0, -5.54, -16.12, y, -5.18)
	z.thing({"id": "talar.bundles", "p": Vector3(-16.5, 0.4, -5.34), "kind": "look", "reach": 2.3})


# ------------------------------------------------------------------ the two terraces
static func _terraces(z: Node3D, k: Cd) -> void:
	for s: float in [-1.0, 1.0]:
		var a := minf(s * HALF, s * END)
		var b := maxf(s * HALF, s * END)
		var r := Cd.rect2(a, EDGE, b, WINGS)
		var c := v2(s * 46.0, 0.7)
		# red and cream, laid as waves that go out from a tree
		var bed := Cd.ring(8, 1.5, c, PI / 8)
		var last := Cd.ring(8, 1.86, c, PI / 8)
		k.band("cu.cm", last, bed, 0.42)
		k.prism("reda", last, 0.0, 0.42, {"top": false})
		k.flat("soil", bed, 0.36)
		k.sol_cyl(Vector3(c.x, 0, c.y), 1.86, 0.42)
		var rest: Array = [r]
		var radii := [1.86, 2.5, 2.8, 3.7, 4.0, 5.3, 5.6]
		for j in radii.size() - 1:
			k.band("reda" if j % 2 == 0 else "cu.cm", Cd.ring(8, radii[j + 1], c, PI / 8), Cd.ring(8, radii[j], c, PI / 8), 0.0)
		rest = Geometry2D.clip_polygons(r, Cd.ring(8, 5.6, c, PI / 8))
		_paved(k, r, Cd.ring(8, 5.6, c, PI / 8))
		k.sol_box(a, -0.5, EDGE, b, 0.0, WINGS)
		z.grow().put("parrotia" if s < 0.0 else "maple", Vector3(c.x, 0.36, c.y), INF, 0.72 if s < 0.0 else 0.95)
		z.grow().bed(["cup.wh", "sprig", "iris"], Cd.ring(8, 1.35, c, PI / 8), 0.36, 0.34)
		for x: float in [36.0, 56.0]:
			k.put(Parts.jar(k, 0.95, "gz.nv", "bron"), Transform3D(Basis.IDENTITY, Vector3(s * x, 0, -4.6)))
			z.grow().put("cloud", Vector3(s * x, 0.88, -4.6), INF, 0.32)
			k.sb("cu.cm", s * (x + 2.6) - 0.95, 0.40, -5.2, s * (x + 2.6) + 0.95, 0.47, -4.75, 0.015)
			for e: float in [-0.7, 0.7]:
				k.bx("reda", s * (x + 2.6) + e - 0.12, 0.0, -5.15, s * (x + 2.6) + e + 0.12, 0.40, -4.8, 0.0, "bt")
		k.parapet("cu.cm", "ja.w", PackedVector3Array([Vector3(s * (END - 0.12), 0, EDGE + 0.12), Vector3(s * (END - 0.12), 0, WINGS - (4.0 if s < 0.0 else 0.0))]), 1.02, {"gold": "gilt", "bay": 1.9})
		z.thing({"id": "talar.tree", "p": Vector3(c.x, 1.2, c.y), "kind": "look", "reach": 2.6})
		assert(not rest.is_empty())


## a floor with one hole in it, cut into four pieces about the hole's middle (a ring cannot be filled in one)
static func _paved(k: Cd, r: PackedVector2Array, hole: PackedVector2Array) -> void:
	var c := v2(0, 0)
	for p in hole:
		c += p / hole.size()
	var b := Rect2(r[0], Vector2.ZERO)
	for p in r:
		b = b.expand(p)
	for q: PackedVector2Array in [Cd.rect2(b.position.x, b.position.y, c.x, b.end.y), Cd.rect2(c.x, b.position.y, b.end.x, b.end.y)]:
		for piece: PackedVector2Array in Geometry2D.clip_polygons(q, hole):
			if absf(Cd.area2(piece)) > 0.01:
				k.flat("cu.cm", piece, 0.0)


# ------------------------------------------------------------------ evening
static func _lamps(z: Node3D) -> void:
	var r := Rooms.rec(z, "talar.loggia")
	var m := v2((float(r["b"].position.x) + float(r["b"].end.x)) * 0.5, (float(r["b"].position.y) + float(r["b"].end.y)) * 0.5)
	for x: float in [-23.25, -15.75, -8.25, 0.0, 8.25, 15.75, 23.25]:
		Sets.hung(z, r, "hoop", x - m.x, -2.25 - m.y, TOP - 0.12, 4.6, 5.0, 13.0, {"r": 1.15, "n": 18, "key": "bron", "role": {"role": "eve"}, "shadow": absf(x) < 9.0, "spec": 0.12})
	for x: float in [-10.0, 10.0]:
		z.omni(Vector3(x, 5.2, 1.0), WARM, 2.2, 11.0, {"role": "eve"})
	for i in 3:      # the lamps behind the water
		z.omni(Vector3(0.0, WATER - STEP * i - 0.55, EDGE - 0.9 - STAGE * i), Color(1.0, 0.74, 0.62), 1.4, 5.5, {"role": "eve"})
