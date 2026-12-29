extends RefCounted
## THE HOUSE FROM OUTSIDE: every volume of ls_plan.gd with its skin on, as one sees it from the avenue, the terrace, the courts and its own roofs. Nothing here is walked on and nothing
## is solid: `front` and the courts have their own floors and their own colliders. What a zone has inside is where its outside says it is: a window here is a window there.
##
##   THE ORDER OF IT, from the foot up: the living rock with a white line folded across it (that is `front`: the Great Stair); white walls with black windows, where people are received;
##   the seven windows of the Hall of Forty; the brick drum under its cone, with the lantern that lets the day in; a red house where things are kept; a saffron one on top of it where
##   somebody is always awake. Each stands behind the one before it and looks over its head.

const Kit := preload("res://sanctum/sn_kit.gd")
const M := preload("res://longsong/ls_mason.gd")
const P := preload("res://longsong/ls_parts.gd")
const F := preload("res://longsong/ls_face.gd")

const C := Vector2(0, 92)
const WELCOME := [32.8, 38.4, 44.0, 49.6, 55.2]      # the five windows of the Hall of Welcome: 2.6 x 4.2, their sills at y 32.5
const GUESTS := [67.1, 72.0, 76.9]
const PANELS := [-58.0, -52.0, -46.0, -40.0, -34.0]      # what the Court of Open and Shut has toward the valley: panels one hears through


static func build(z: Node3D, k: Kit) -> void:
	_row(k)
	_hall(k)
	_drum(k)
	_east(k)
	_west(k)
	_south(k)
	_red(k, z)


static func V(x: float, y: float) -> Vector2: return Vector2(x, y)


## s of a place on a wall that faces north (x), or on one that faces east or west (z): the walls of `block` run the way one reads them
static func _sx(run: Variant, x: float) -> float:
	return run.L * 0.5 - (x - (run.p(run.L * 0.5, run.yf, 0.0) as Vector3).x)


static func _sz(run: Variant, zz: float) -> float:
	var m: Vector3 = run.p(run.L * 0.5, run.yf, 0.0)
	return run.L * 0.5 + (zz - m.z) * signf((run.t(0.0) as Vector3).z)


# ------------------------------------------------------------------ the first row: where one is received
static func _row(k: Kit) -> void:
	# the way in: two towers, as at the gate, with the porter's round room in the foot of the one and the arms room in the foot of the other; between them a hollow, and in it a small dark
	# arch. What stands between their heads, for whoever comes along the water, is the lantern of the Assembly
	var ln := 0.07
	var y1 := 41.4
	var top := 56.6
	var xo := 12.4      # (their outer faces at y1; at the terrace 13.1)
	var xi := 3.9
	var zf := 13.1 + ln * (y1 - 42.5)
	var L := 2.0 * (xo + ln * (y1 - 30.0))
	var hollow := {"s": L * 0.5, "w": 5.6, "y": 31.0, "h": 6.4, "rise": 3.9, "deep": 1.6, "nosill": true, "rev": "m.gran", "n": 30}
	var slit := {"s": L * 0.5 + 7.5, "w": 0.62, "y": 33.9, "h": 1.5, "rise": 0.5, "deep": 1.6}
	var pyl := F.block(k, F.box(-xo, zf, xo, 26.6), 30.0, y1, {"t": 1.6, "skip": [2], "ops": {0: [hollow, slit]}, "bare": true, "roof": ""})
	var n: F.Slope = pyl[0]
	M.band(k, "m.gran", n, hollow, 0.0, 0.34, -0.10, 0.0, false, 31.0)
	M.band(k, "o.black", n, hollow, 0.34, 1.02, -0.035, 0.0, false, 31.0)
	M.band(k, "o.terra", n, hollow, 1.02, 1.17, -0.09, 0.0, false, 31.0)
	var back := M.Flat.new(V(3.6, 13.36), V(-3.6, 13.36), V(0, 0))
	var gate := {"s": 3.6, "w": 3.0, "h": 3.6, "y": 31.0, "rise": 2.1, "nosill": true, "n": 26}
	M.wall(k, "o.lime", back, 0.04, 31.0, 38.2, [gate], {"solid": false, "revkey": "m.gran"})
	M.band(k, "m.giltm", back, gate, 0.0, 0.07, -0.07, 0.0)
	M.band(k, "o.black", back, gate, 0.07, 0.46, -0.03, 0.0)
	M.band(k, "o.terra", back, gate, 0.46, 0.55, -0.06, 0.0)
	# the house's sign over it: a wheel of eight spokes, and in the middle an hourglass
	k.push(n.on(n.L * 0.5, 39.75, -0.02))
	k.lathe_z("o.black", Vector3(0, 0, 0.0), 1.42, 0.05, 48)
	k.push(k.at(Vector3(0, 0, 0.06)))
	P.wheel(k, 1.30, {"key": "m.gilt", "d": 0.12, "glass": false, "rim": 0.17, "hubr": 0.36})
	k.pop()
	k.push(Transform3D(Basis.from_scale(Vector3(0.62, 0.62, 1.6)), Vector3(0, 0, 0.17)))
	k.put(P.sigil(k, 6, "m.gilt", false), Transform3D.IDENTITY)
	k.pop()
	k.pop()
	# the wall between the towers
	F.block(k, F.box(-xi, zf + ln * 1.9, xi, 24.0), y1, y1 + 1.9, {"lean": ln, "skip": [1, 2, 3], "band": 0.86, "boss": 1.9})
	for e: float in [-1.0, 1.0]:
		F.window(k, n, _sx(n, 8.4 * e), 37.0, "m", true)
		# white as far as the roof of the Hall behind them, and then yellow: somebody is up there. (In the east one a lamp is kept for whoever is late.)
		var d0 := ln * (top - y1)
		var d1 := ln * (top - 49.4)
		var a := func(d: float) -> PackedVector2Array: return F.box(minf((xi + d0 - d) * e, (xo - d0 + d) * e), zf + d0 - d, maxf((xi + d0 - d) * e, (xo - d0 + d) * e), 23.0 - d0 + d)
		F.block(k, a.call(d1), y1, 49.4, {"lean": ln, "bare": true, "roof": "", "rows": [[0, 42.9, "g", 9.0, 1.0, 1.2], [1 if e > 0.0 else 3, 46.0, "m", 3.6, 0.3, 1.4]]})
		var up := F.block(k, a.call(0.0), 49.4, top, {"lean": ln, "key": "o.saff", "band": 0.95, "boss": 1.9, "rows": [[0, 51.0, "m", 2.5, 1.0, 1.1], [1 if e > 0.0 else 3, 51.0, "m", 2.7, 1.0, 1.1], [3 if e > 0.0 else 1, 51.0, "m", 2.7, 0.5, 1.1], [2, 51.0, "m", 2.5, 0.5, 1.1]]})
		for r: F.Slope in up:
			P.mould(k, "m.gran", r, 49.30, P.cornice(0.24, 0.17))
		k.put(F.finial(k, 2.9, true), k.at(Vector3((xi + xo) * 0.5 * e, top - 0.9, (zf + d0 + 23.0 - d0) * 0.5)))
	# (that lamp: it hangs out of the wall, between the windows)
	var lx := (xi + xo) * 0.5
	var lz := zf + ln * (top - y1) - ln * (top - 53.6)
	k.tube("m.iron", PackedVector3Array([Vector3(lx, 53.2, lz + 0.02), Vector3(lx, 53.55, lz - 0.55), Vector3(lx, 53.60, lz - 0.98)]), PackedFloat32Array([0.04, 0.034, 0.026]), 8, true)
	k.tube("m.iron", PackedVector3Array([Vector3(lx, 53.95, lz + 0.05), Vector3(lx, 53.62, lz - 0.86)]), 0.018, 6)
	k.put(P.lantern(k, 0.32, 0.27, 0.62, "g.oil"), k.at(Vector3(lx, 53.58, lz - 0.92)))
	# lower, to the left and right: panels of signs
	for e: float in [-1.0, 1.0]:
		var r: F.Slope = F.block(k, F.box(minf(e * 8.0, e * 27.0), 14.0, maxf(e * 8.0, e * 27.0), 26.6), 29.5, 38.0, {"lean": 0.06, "skip": [1, 2, 3], "boss": 3.1})[0]
		var s0 := _sx(r, 25.6 if e > 0.0 else -13.8)
		var s1 := _sx(r, 13.8 if e > 0.0 else -25.6)
		for j in 4:
			var a := lerpf(s0, s1, j / 4.0) + 0.16
			var b := lerpf(s0, s1, (j + 1) / 4.0) - 0.16
			P.strip(k, "o.black", r, 32.35, 35.25, 0.02, [], a - 0.16, b + 0.16)
			P.strip(k, "m.glyphw", r, 32.55, 35.05, 0.07, [], a, b)
		P.mould(k, "o.terra", r, 35.25, P.cornice(0.22, 0.16), [], s0 - 0.2, s1 + 0.2)
		P.mould(k, "o.terra", r, 32.13, P.cornice(0.22, 0.10), [], s0 - 0.2, s1 + 0.2)
	# the Hall of Welcome, east of it (to the left as one comes up): the five windows where one sits and looks at the valley
	var wel: F.Slope = F.block(k, F.box(26.6, 14.25, 64.2, 44.2), 23.0, 43.2, {"lean": 0.07, "skip": [1], "boss": 5.6, "band": 1.1})[0]
	for x: float in WELCOME:
		F.window(k, wel, _sx(wel, x), 32.5, "g", true)
	for x: float in [30.0, 35.6, 41.2, 46.8, 52.4, 58.0]:
		F.window(k, wel, _sx(wel, x), 39.0, "s", F.rnd(int(x), 3) < 0.4)
	# ... its guests
	var gu: F.Slope = F.block(k, F.box(63.8, 15.3, 80.2, 44.2), 20.0, 41.2, {"lean": 0.07, "skip": [1, 3], "hole": [65.0, 28.0, 79.0, 43.0], "boss": 4.0})[0]
	for x: float in GUESTS:
		F.window(k, gu, _sx(gu, x), 32.2, "l", true)
		F.window(k, gu, _sx(gu, x), 37.2, "s", F.rnd(int(x), 5) < 0.4)
	var et := F.block(k, F.box(79.8, 13.4, 92.2, 44.6), 6.0, 46.6, {"lean": 0.075, "skip": [], "boss": 3.4, "band": 1.1, "rows": [[0, 32.2, "l", 4.4, 1.0, 2.6], [0, 37.0, "m", 4.4, 0.5, 2.6], [0, 41.6, "m", 4.4, 0.5, 2.6]]})
	for zz: float in [22.8, 31.0, 39.2]:
		for q: float in [-1.5, 1.5]:
			F.window(k, et[3], _sz(et[3], zz + q), 32.2, "m", true)
			F.window(k, et[3], _sz(et[3], zz + q), 37.0, "m", false)
			F.window(k, et[3], _sz(et[3], zz + q), 41.6, "m", q > 0.0)
	for zz: float in [31.0, 39.0]:
		F.window(k, et[1], _sz(et[1], zz), 42.0, "s", true)
	for q: Vector2 in [V(80.6, 14.2), V(91.4, 14.2)]:
		k.put(F.finial(k, 1.7), k.at(Vector3(q.x, 46.54, q.y)))
	# the Court of Open and Shut, west: a blank wall with five panels in it. One hears them clap
	var deb := F.block(k, F.box(-64.2, 14.1, -26.6, 44.2), 23.0, 41.0, {"lean": 0.065, "skip": [3], "hole": [-62.0, 19.0, -30.0, 43.0], "boss": 6.0})
	var d: F.Slope = deb[0]
	for x: float in PANELS:
		var s := _sx(d, x)
		var op := {"s": s, "w": 3.0, "y": 32.6, "h": 4.6, "rise": 2.8, "n": 22}
		M.band(k, "o.terra", d, op, 0.0, 0.16, -0.10, 0.0, true)
		M.band(k, "o.black", d, op, 0.16, 0.50, -0.03, 0.0, true)
		M.pane(k, "o.dark", d, op, -0.010)
		M.pane(k, "x.glassw", d, op, -0.06, false, 2.3)
	# the Closed Ward: a wall without a window in it, but for one, and that is bricked up
	var clo := F.block(k, F.box(-87.6, 15.6, -63.8, 45.8), 20.0, 41.0, {"lean": 0.07, "skip": [3], "hole": [-86.4, 19.5, -66.0, 32.0], "boss": 0.0, "band": 0.7})
	var c: F.Slope = clo[0]
	var bw := {"s": _sx(c, -74.6), "w": 1.15, "y": 34.6, "h": 1.75, "head": "flat"}
	M.band(k, "o.black", c, bw, 0.0, 0.30, -0.03, 0.0, true)
	M.pane(k, "m.brickr", c, bw, -0.012)
	var wt := F.block(k, F.box(-94.4, 13.4, -87.2, 28.0), 6.0, 49.2, {"lean": 0.075, "boss": 2.6, "band": 1.1, "rows": [[0, 44.4, "s", 2.4, 0.7, 1.4], [1, 44.4, "s", 3.4, 0.4, 1.6], [3, 44.4, "s", 3.4, 0.2, 1.6], [2, 44.4, "s", 2.4, 0.3, 1.4], [0, 36.0, "s", 6.0, 0.4, 1.6], [0, 28.0, "s", 6.0, 0.0, 1.6]]})
	for q: Vector2 in [V(-93.7, 14.1), V(-87.9, 14.1)]:
		k.put(F.finial(k, 1.7), k.at(Vector3(q.x, 49.14, q.y)))
	if wt.is_empty():
		return
	# behind them: a lane at the height of the second terrace, from one end of the house to the other
	for q: Array in [[27.6, 44.0, 92.4, 53.0], [-92.0, 44.0, -27.6, 52.4]]:
		k.flat("m.flag", F.box(q[0], q[1], q[2], q[3]), 39.94)


# ------------------------------------------------------------------ the Hall of Forty
static func _hall(k: Kit) -> void:
	var ops: Array = [{"s": 0.0, "x": 0.0, "w": 5.0, "y": 36.9, "h": 10.3, "rise": 6.9, "n": 30}]
	for x: float in [-19.5, -13.0, -6.5, 6.5, 13.0, 19.5]:
		ops.append({"s": 0.0, "x": x, "w": 3.3, "y": 37.0, "h": 9.6, "rise": 6.2, "n": 24})
	var L := 2.0 * (28.6 + 0.045 * 14.2)
	for op: Dictionary in ops:
		op["s"] = L * 0.5 - float(op["x"])
		op.merge({"fill": "o.pane", "fill_d": 0.52, "net": "x.quarry", "net_d": 0.48, "rev": "o.lime", "deep": 0.6, "frame": ["m.beamd", 0.13, 0.16, 0.40]})
	var h := F.block(k, F.box(-28.6, 25.9, 28.6, 68.0), 36.0, 50.2, {"lean": 0.045, "t": 0.7, "ops": {0: ops}, "roof": "", "skip": [2], "boss": 6.5, "band": 1.2})
	var n: F.Slope = h[0]
	for op: Dictionary in ops:
		M.band(k, "m.mold", n, op, 0.0, 0.14, -0.08, 0.0, true)
		M.band(k, "o.black", n, op, 0.14, 0.62, -0.03, 0.0, true)
		M.band(k, "o.terra", n, op, 0.62, 0.74, -0.07, 0.0, true)
	for e: float in [-1.0, 1.0]:
		k.put(F.finial(k, 2.2), k.at(Vector3(e * 27.4, 50.14, 27.1)))


# ------------------------------------------------------------------ the drum, its cone, and the lantern
static func cone_y(r: float) -> float:
	return 57.40 + (24.6 - r) * 0.92


static func _drum(k: Kit) -> void:
	var run := F.Drum.new(C, 24.64, -7.5, 352.5, 39.5, 0.0, 3.75)
	var ops: Array = []
	for j in 24:
		if j != 0 and j != 12 and j != 18:
			ops.append({"s": run.at(15.0 * j), "w": 2.3, "y": 50.0, "h": 3.5, "rise": 2.5, "deep": 0.10, "fill": "o.pane", "fill_d": 0.10, "net": "x.glass", "net_d": 0.06, "net_y": 1.2})
	var door := {"s": run.at(0.0), "w": 2.0, "y": 49.0, "h": 2.8, "rise": 1.7, "deep": 0.05, "nosill": true}
	var eye := {"s": run.at(0.0), "w": 1.1, "y": 52.55, "h": 1.1, "rise": 0.55, "head": "round", "deep": 0.05}
	M.wall(k, "m.brick", run, 0.12, 39.5, 57.3, ops + [door, eye], {"solid": false, "revkey": "o.terra", "sillkey": "m.gran"})
	for op: Dictionary in ops + [door]:
		M.band(k, "o.terra", run, op, 0.0, 0.16, -0.10, 0.0, op != door, 49.0)
		M.band(k, "o.black", run, op, 0.16, 0.44, -0.03, 0.0, op != door, 49.0)
	M.band(k, "m.brass", run, eye, 0.0, 0.16, -0.12, 0.0, true)
	# half columns between the windows; signs over them; eaves
	if not k.has_part("oh_pil"):
		var q := k.part("oh_pil")
		q.bx("m.brick", -0.38, 0.0, -0.05, 0.38, 16.2, 0.26, 0.0, "bn")
		q.bx("m.gran", -0.50, 0.0, -0.05, 0.50, 0.9, 0.36, 0.03, "bn")
		q.bx("o.terra", -0.48, 14.7, -0.05, 0.48, 15.1, 0.36, 0.0, "n")
	for j in 24:
		k.put("oh_pil", run.on(run.at(15.0 * j + 7.5) if j < 23 else run.L, 39.6))
	P.strip(k, "m.glyphs", run, 54.75, 55.55, 0.05)
	P.mould(k, "o.terra", run, 54.50, P.cornice(0.2, 0.14))
	P.mould(k, "o.terra", run, 55.95, P.cornice(0.9, 0.62))
	k.lathe_at("m.beamd", C, PackedVector2Array([V(24.6, 57.02), V(26.1, 56.86), V(26.1, 56.86), V(26.1, 57.02)]), 144)
	F.cone(k, C, PackedVector2Array([V(26.1, 57.02), V(24.6, cone_y(24.6)), V(3.75, cone_y(3.75))]), {"seg": 144, "ribs": 24, "rib": 0.15, "vents": [[60.6, 12, 0.5], [66.4, 12, 0.0]]})
	# the lantern: sixteen posts and nothing between them but glass
	var y := cone_y(3.75)
	k.lathe_at("o.terra", C, PackedVector2Array([V(3.95, y - 0.35), V(4.02, y + 0.12), V(3.72, y + 0.30), V(3.72, y + 0.30), V(2.6, y + 0.34)]), 48)
	k.lathe_at("o.dark", C, PackedVector2Array([V(2.70, y + 0.3), V(2.70, 78.75)]), 32)
	if not k.has_part("oh_post"):
		k.part("oh_post", 0.0).bx("m.brz", -0.09, 0.0, -0.09, 0.09, 2.2, 0.09, 0.0, "tb")
	for j in 16:
		var a := TAU * j / 16.0
		k.put("oh_post", Transform3D(Basis(Vector3.UP, -a), Vector3(sin(a) * 3.1, y + 0.3, C.y - cos(a) * 3.1)))
	k.lathe_at("m.beamd", C, PackedVector2Array([V(2.7, 78.72), V(4.25, 78.62), V(4.25, 78.62), V(4.25, 78.80)]), 48)
	F.cone(k, C, PackedVector2Array([V(4.25, 78.80), V(0.30, 82.6)]), {"seg": 48, "ribs": 12, "rib": 0.08, "course": 0.4})
	k.put(F.finial(k, 4.8, true), k.at(Vector3(0, 82.3, C.y)))


# ------------------------------------------------------------------ east: where the house eats and sleeps and mends
static func _east(k: Kit) -> void:
	# the washing place, under a cone of its own
	var lav := F.Drum.new(V(26, 66), 5.75, 0, 360, 39.5, 0.0, 15.0)
	M.wall(k, "m.brick", lav, 0.1, 39.5, 50.3, [], {"solid": false})
	P.mould(k, "o.terra", lav, 49.9, P.cornice(0.4, 0.3))
	F.cone(k, V(26, 66), PackedVector2Array([V(6.5, 50.25), V(0.9, 55.2)]), {"seg": 48, "ribs": 8, "rib": 0.09})
	k.lathe_at("o.dark", V(26, 66), PackedVector2Array([V(0.8, 55.0), V(0.8, 55.8)]), 16)
	F.cone(k, V(26, 66), PackedVector2Array([V(1.25, 55.75), V(0.12, 56.9)]), {"seg": 24, "course": 0.4})
	k.put(F.finial(k, 1.4), k.at(Vector3(26, 56.8, 66)))
	# the Refectory: eight windows, and the longest roof in the house
	var ops: Array = []
	var L := 2.0 * (19.4 + 0.05 * 17.0)
	for b in 8:
		ops.append({"s": L * 0.5 - (-15.75 + 4.5 * b), "w": 2.9, "y": 41.3, "h": 8.95, "rise": 5.35, "fill": "o.pane", "fill_d": 0.42, "net": "x.quarry", "net_d": 0.38, "deep": 0.5, "n": 20})
	var t := F.block(k, F.box(32.6, 52.9, 71.4, 79.3), 39.0, 56.0, {"lean": 0.05, "t": 0.6, "ops": {0: ops}, "roof": "", "bare": true, "rows": [[2, 47.0, "m", 4.5, 0.7]]})
	for op: Dictionary in ops:
		M.band(k, "m.mold", t[0], op, 0.0, 0.12, -0.07, 0.0, true)
		M.band(k, "o.black", t[0], op, 0.12, 0.50, -0.03, 0.0, true)
	for r: F.Slope in t:
		P.mould(k, "o.terra", r, 54.0, P.cornice(0.3, 0.2))
		P.strip(k, "m.glyphs", r, 54.35, 55.15, 0.04)
	F.hip(k, 32.6, 52.9, 71.4, 79.3, 56.0, 9.0, {"steps": 2, "over": 1.3, "fin": 2.2, "lights": 1.0})
	# the kitchen: the beehive, eight flues round it, and seven of them smoke
	var kc := V(83, 66)
	var kr := F.Drum.new(kc, 9.35, 0, 360, 39.0, 0.0, 7.5)
	M.wall(k, "m.brick", kr, 0.1, 39.0, 45.3, [], {"solid": false})
	P.mould(k, "o.terra", kr, 44.95, P.cornice(0.4, 0.3))
	var prof := PackedVector2Array([V(10.0, 45.2)])
	for j in 12:
		var u := j / 11.0
		prof.append(V(9.1 - 7.24 * pow(u, 1.62), 45.4 + 8.8 * u))
	F.cone(k, kc, prof, {"seg": 72, "ribs": 8, "rib": 0.12})
	k.lathe_at("o.dark", kc, PackedVector2Array([V(1.55, 54.0), V(1.55, 55.3)]), 24)
	for j in 8:
		var a := TAU * j / 8.0
		k.put("oh_post", Transform3D(Basis(Vector3.UP, -a).scaled(Vector3(1, 0.62, 1)), Vector3(kc.x + sin(a) * 1.75, 54.0, kc.y - cos(a) * 1.75)))
	F.cone(k, kc, PackedVector2Array([V(2.35, 55.25), V(0.2, 57.4)]), {"seg": 32, "ribs": 8, "rib": 0.06, "course": 0.4})
	k.put(F.finial(k, 1.8), k.at(Vector3(kc.x, 57.2, kc.y)))
	for j in 8:
		var a := TAU * (j + 0.5) / 8.0
		k.push(k.at(Vector3(kc.x + sin(a) * 8.0, 0, kc.y - cos(a) * 8.0)))
		k.lathe("m.brick", PackedVector2Array([V(0.62, 45.4), V(0.46, 52.0), V(0.46, 52.0), V(0.60, 52.2), V(0.60, 52.2), V(0.60, 52.5), V(0.60, 52.5), V(0.42, 52.6), V(0.30, 52.6), V(0.30, 52.0)]), 14)
		F.cone(k, V(0, 0), PackedVector2Array([V(0.72, 53.05), V(0.05, 53.6)]), {"seg": 14, "course": 0.3})
		for e in 4:
			k.push(Transform3D(Basis(Vector3.UP, TAU * e / 4.0), Vector3.ZERO))
			k.bx("o.terra", -0.06, 52.55, 0.40, 0.06, 53.1, 0.50, 0.0, "tb")
			k.pop()
		k.pop()
	F.block(k, F.box(70.8, 43.4, 92.0, 57.6), 39.0, 45.7, {"lean": 0.05, "band": 0.5, "boss": 0.0, "rows": [[0, 41.2, "m", 3.2, 0.9], [3, 41.2, "m", 3.2, 0.9]]})
	F.block(k, F.box(70.8, 57.0, 76.0, 75.6), 39.0, 45.4, {"lean": 0.0, "band": 0.0, "skip": [0, 1, 2, 3]})
	F.block(k, F.box(73.0, 75.2, 92.4, 83.4), 39.0, 45.3, {"lean": 0.05, "band": 0.5, "boss": 0.0, "rows": [[3, 41.2, "s", 2.8, 0.9]]})
	# the Sleeping House: a hundred and eight cells, a window to each
	F.block(k, F.box(29.8, 83.0, 92.4, 114.4), 39.0, 53.6, {"lean": 0.05, "boss": 6.0, "rows": [[0, 41.1, "s", 3.2, 0.55, 2.0], [0, 44.3, "s", 3.2, 0.55, 2.0], [0, 47.5, "s", 3.2, 0.55, 2.0], [3, 44.3, "s", 4.2, 0.5, 2.0], [3, 47.5, "s", 4.2, 0.5, 2.0]]})
	F.hip(k, 32.0, 91.2, 90.0, 92.8, 53.2, 0.7, {"over": 0.35, "fin": 0.0})      # the light over its street
	# the Restoration Halls: a saw of brick, its teeth to the sun
	F.block(k, F.box(29.0, 114.2, 92.0, 134.4), 39.0, 46.5, {"lean": 0.05, "band": 0.5, "boss": 0.0, "skip": [2], "rows": [[3, 41.4, "l", 3.6, 0.8]]})
	for q: Array in [[30.0, 5, 6.0], [61.4, 5, 5.7]]:
		for row in 4:
			for b in int(q[1]):
				_tooth(k, float(q[0]) + (b + 0.5) * float(q[2]), 115.8 + 4.35 * row, float(q[2]))
	F.block(k, F.box(80.8, 133.8, 92.0, 150.8), 39.0, 45.9, {"lean": 0.05, "band": 0.5, "boss": 0.0, "rows": [[2, 41.4, "m", 3.2, 0.8], [3, 41.4, "m", 3.4, 0.8]]})
	k.push(k.at(Vector3(76.3, 0, 124.3)))      # the kiln's chimney
	k.lathe("m.brickr", PackedVector2Array([V(1.25, 46.0), V(0.82, 59.0), V(0.82, 59.0), V(1.02, 59.3), V(1.02, 59.3), V(1.02, 59.8), V(1.02, 59.8), V(0.6, 59.9), V(0.5, 59.0)]), 20)
	k.pop()
	# Brother Silence, over the books: the last windows in the house to go dark, and one of them does not
	F.block(k, F.box(30.2, 133.6, 81.6, 151.6), 39.0, 66.4, {"lean": 0.05, "boss": 5.0, "rows": [[2, 41.6, "m", 4.0, 0.3, 2.4], [2, 47.4, "m", 4.0, 0.3, 2.4], [2, 53.6, "m", 4.0, 0.4, 2.4], [2, 59.2, "l", 4.6, 0.8, 2.6], [0, 59.2, "l", 4.6, 0.8, 14.0, 2.6], [0, 53.6, "s", 4.6, 0.2, 14.0, 2.6], [3, 59.2, "l", 4.6, 0.8, 2.6]]})
	# the Run, along the back of everything
	F.block(k, F.box(92.2, 44.0, 97.0, 159.6), 28.0, 44.4, {"lean": 0.04, "band": 0.0, "boss": 0.0, "rows": [[3, 41.0, "s", 6.0, 0.6, 3.0]]})
	F.block(k, F.box(96.4, 84.6, 105.6, 99.4), 28.0, 45.8, {"lean": 0.06, "band": 0.5, "boss": 0.0, "rows": [[3, 41.4, "m", 3.4, 0.9]]})


## a tooth of the restorers' roof: straight at its foot, round at its glass, and in every glass the wheel
static func _tooth(k: Kit, x: float, zz: float, bay: float) -> void:
	var nm := "oh_tooth%d" % int(bay * 10.0)
	if not k.has_part(nm):
		var q := k.part(nm, 0.0)
		var hw := bay * 0.5 - 0.14
		var n := 14
		var a := PackedVector3Array()
		var b := PackedVector3Array()
		var g := PackedVector3Array()
		for i in n + 1:
			var u := -1.0 + 2.0 * i / n
			var y := 3.0 * (1.0 - u * u)
			a.append(Vector3(u * hw, y + 0.12, -0.12))
			g.append(Vector3(u * (hw - 0.16), maxf(0.0, y - 0.14), -0.02))
			b.append(Vector3(u * hw, 0.10, 4.2))
		q.sheet("m.brickr", [a, b], false, -1.0, false)
		q.sheet("o.terra", [g, a], false, -1.0, false)
		q.face("o.dark", g, Vector3.FORWARD)
		q.push(Transform3D(Basis(Vector3.UP, PI), Vector3(0, 1.25, -0.05)))
		P.wheel(q, 1.02, {"key": "o.terra", "d": 0.05, "glass": false, "rim": 0.10})
		q.pop()
	k.put(nm, k.at(Vector3(x, 45.9, zz)))


# ------------------------------------------------------------------ west: where it is taught, and tried, and where it is quiet
static func _west(k: Kit) -> void:
	# the Garden of Days is a roof itself: what one sees of it is a wall round it, low toward the valley
	F.block(k, F.box(-63.4, 51.0, -28.6, 77.6), 38.0, 45.6, {"lean": 0.05, "band": 0.0, "boss": 0.0, "roof": "", "skip": [0, 2, 3]})
	F.block(k, F.box(-63.4, 50.9, -28.6, 77.6), 38.0, 40.95, {"lean": 0.05, "band": 0.0, "boss": 0.0, "roof": "", "skip": [1, 2, 3]})
	# the Floor, under a roof as steep as it can be held
	F.block(k, F.box(-88.0, 45.6, -67.2, 70.4), 38.0, 50.6, {"lean": 0.06, "bare": true, "roof": "", "rows": [[0, 46.4, "m", 3.6, 0.8, 2.0], [1, 46.4, "m", 3.6, 0.8, 2.0]]})
	F.hip(k, -88.0, 45.6, -67.2, 70.4, 50.6, 8.4, {"steps": 2, "over": 1.6, "fin": 2.0, "lights": 0.9})
	F.block(k, F.box(-67.6, 45.4, -63.0, 70.6), 38.0, 45.6, {"lean": 0.0, "band": 0.0, "boss": 0.0})
	F.block(k, F.box(-91.8, 69.8, -62.9, 78.2), 38.0, 45.4, {"lean": 0.05, "band": 0.5, "boss": 0.0, "rows": [[1, 41.2, "m", 3.0, 0.7]]})
	F.block(k, F.box(-91.9, 32.6, -86.6, 70.8), 24.0, 45.0, {"lean": 0.05, "band": 0.5, "boss": 0.0, "rows": [[1, 39.0, "s", 9.0, 0.3, 3.0]]})
	# the tower that breathes for the Stacks: nothing in it but wind
	_louvre(k, V(-96.2, 74.0))
	# the House of Forms; on its back the Garden of Held Water
	F.block(k, F.box(-91.8, 77.6, -29.4, 113.6), 38.0, 50.1, {"lean": 0.05, "sink": 1.12, "boss": 5.0, "rows": [[0, 41.4, "m", 3.4, 0.6, 2.0], [1, 41.4, "l", 4.4, 0.6, 2.4], [2, 41.4, "m", 3.4, 0.6, 2.0]]})
	F.block(k, F.box(-47.4, 80.4, -28.8, 103.6), 48.5, 58.0, {"lean": 0.05, "bare": true, "roof": "", "key": "o.saff", "rows": [[2, 51.0, "l", 4.0, 0.8, 2.0], [0, 54.6, "s", 3.4, 0.5, 2.0]]})
	F.hip(k, -47.4, 80.4, -28.8, 103.6, 58.0, 6.6, {"over": 1.4, "fin": 1.8})
	F.block(k, F.box(-91.6, 78.6, -46.6, 101.4), 48.5, 54.2, {"lean": 0.05, "band": 0.6, "boss": 0.0, "hole": [-76.0, 80.0, -47.4, 100.0], "skip": [3], "rows": [[1, 50.4, "m", 3.6, 0.5, 2.0], [2, 50.4, "m", 3.6, 0.5, 2.0, 32.0]]})
	# the Catalogue: eight waves of brick, and what comes in between them. (ls_z_catalogue.gd has the same waves from below)
	F.block(k, F.box(-91.8, 114.2, -62.6, 150.6), 38.0, 53.8, {"lean": 0.05, "boss": 5.0, "rows": [[1, 47.0, "l", 4.4, 0.8, 2.4], [2, 47.0, "l", 4.4, 0.8, 2.4], [1, 41.4, "m", 4.4, 0.5, 2.4]]})
	F.block(k, F.box(-63.4, 114.6, -28.6, 150.4), 38.0, 48.6, {"lean": 0.05, "band": 0.0, "boss": 0.0, "roof": "", "skip": [1]})
	var ns := 32
	for i in 8:
		for j in 6:
			for c in ns:
				var pt: Array = []
				var nn: Array = []
				var uv: Array = []
				for q: Array in [[c, j], [c + 1, j], [c + 1, j + 1], [c, j + 1]]:
					var s := -1.0 + 2.0 * float(q[0]) / ns
					var u := float(q[1]) / 6.0
					pt.append(_wave(i, s, u))
					var a := _wave(i, s + 0.004, u) - _wave(i, s - 0.004, u)
					var b := _wave(i, s, u + 0.004) - _wave(i, s, u - 0.004)
					var nq := a.cross(b).normalized()
					nn.append(nq if nq.y > 0.0 else -nq)
					uv.append(V(s * 18.2, -4.175 * (i + u)))
				M.q4(k, "m.tile", pt, nn, uv)
		var lo := PackedVector3Array()      # the crescent that looks north, over the back of the wave before
		var hi := PackedVector3Array()
		for c in ns + 1:
			var s := -1.0 + 2.0 * c / ns
			hi.append(_wave(i, s, 0.0) + Vector3(0, -0.04, 0.04))
			lo.append(Vector3(hi[c].x, minf(hi[c].y - 0.02, _wave(i - 1, clampf(hi[c].x + 46.0, -16.25, 16.25) / 16.3, 1.0).y - 0.05) if i > 0 else 48.4, hi[c].z))
		k.sheet("o.dark", [lo, hi], false, -1.0, false)
	k.put(F.finial(k, 1.8), k.at(Vector3(-46, 53.9, 115.8)))


static func _wave(i: int, s: float, t: float) -> Vector3:
	var x := 16.3 - 0.9 * (0.5 - 0.5 * cos(TAU * t))
	var c := 13.0 + 0.8 * cos(PI * t)
	return Vector3(-46.0 + x * s * 1.012, 48.4 + (c - 8.4) * (1.0 - s * s) + 0.24, 115.6 + 4.175 * (i + t))


static func _louvre(k: Kit, c: Vector2) -> void:
	var r := 2.5
	var ops := {}
	for j in 4:
		ops[j] = [{"s": 0.0, "w": 2.3, "y": 62.0, "h": 8.6, "rise": 3.4, "deep": 0.5, "rev": "m.brick"}]
	var h := 74.0 - 26.0
	for j in 4:
		(ops[j][0] as Dictionary)["s"] = r + 0.03 * h
	var runs := F.block(k, F.box(c.x - r, c.y - r, c.x + r, c.y + r), 26.0, 74.0, {"key": "m.brick", "lean": 0.03, "t": 0.6, "ops": ops, "bare": true, "roof": ""})
	for j in 4:
		var run: F.Slope = runs[j]
		var op: Dictionary = ops[j][0]
		M.band(k, "o.terra", run, op, 0.0, 0.16, -0.08, 0.0, true)
		M.pane(k, "o.dark", run, op, 0.5)
		for i in 15:
			var y := 62.25 + 0.56 * i
			var hw := (M.top(op, op["s"], op["s"]) - y) / float(op["rise"])
			var w := 1.12 * minf(1.0, sqrt(clampf(hw, 0.02, 1.0)))
			var x: Transform3D = run.on(op["s"], y)
			k.push(x)
			k.quad("o.terra", Vector3(-w, 0, 0.02), Vector3(w, 0, 0.02), Vector3(w, 0.34, -0.30), Vector3(-w, 0.34, -0.30), Vector3(0, 0.7, 0.7).normalized())
			k.quad("o.terra", Vector3(-w, -0.05, 0.02), Vector3(w, -0.05, 0.02), Vector3(w, 0.0, 0.02), Vector3(-w, 0.0, 0.02), Vector3.BACK)
			k.pop()
		for y: float in [45.0, 53.0]:
			F.window(k, run, op["s"], y, "s", false)
		P.strip(k, "m.glyphs", run, 59.6, 60.4, 0.05)
		P.mould(k, "o.terra", run, 73.3, P.cornice(0.6, 0.4))
	F.hip(k, c.x - r, c.y - r, c.x + r, c.y + r, 74.0, 3.6, {"over": 0.8, "fin": 2.4})


# ------------------------------------------------------------------ south: where the house keeps its washing
static func _south(k: Kit) -> void:
	F.block(k, F.box(-22.4, 154.8, 95.0, 159.4), 34.0, 44.3, {"lean": 0.04, "band": 0.0, "boss": 0.0, "skip": [0], "rows": [[2, 41.0, "s", 7.0, 0.5, 3.0]]})
	F.block(k, F.box(24.8, 158.8, 59.2, 171.2), 34.0, 46.6, {"lean": 0.05, "band": 0.5, "boss": 0.0, "rows": [[1, 41.6, "m", 3.4, 0.6], [2, 41.6, "m", 3.4, 0.6]]})
	F.block(k, F.box(24.8, 170.4, 77.2, 191.2), 30.0, 42.3, {"lean": 0.05, "band": 0.0, "boss": 0.0, "hole": [26.0, 171.0, 76.0, 190.0], "sink": 0.4, "skip": [0]})


# ------------------------------------------------------------------ the Red House, and what stands on it
static func _red(k: Kit, z: Node3D) -> void:
	var y1 := 77.2
	var lean := 0.055
	var hw := 31.4 + lean * (y1 - 39.0)
	var log := {"s": hw, "w": 12.4, "y": 67.0, "h": 4.3, "head": "flat", "deep": 3.6, "rev": "o.saff"}      # where the abbot stands
	var r := F.block(k, F.box(-31.4, 112.8, 31.4, 152.6), 39.0, y1, {"key": "o.red", "lean": lean, "t": 3.6, "ops": {0: [log]}, "sink": 1.23, "band": 1.7, "boss": 3.9, "gaps": {3: [Vector2(0, 0)]},
		"rows": [[1, 50.6, "m", 4.4, 0.5, 2.4], [1, 59.6, "l", 4.4, 0.7, 2.4], [1, 68.4, "l", 4.4, 0.7, 2.4], [3, 68.4, "l", 4.4, 0.7, 2.4], [2, 41.4, "s", 4.4, 0.3, 2.4], [2, 50.6, "m", 4.4, 0.4, 2.4], [2, 59.6, "l", 4.4, 0.6, 2.4], [2, 68.4, "l", 4.4, 0.6, 2.4]]})
	var n: F.Slope = r[0]
	for e: float in [-1.0, 1.0]:
		for j in 5:
			F.window(k, n, hw + e * (9.3 + 4.5 * j), 68.4, "l", (j + int(e)) % 3 != 0)
			F.window(k, n, hw + e * (11.5 + 4.5 * j) if j < 4 else hw + e * 27.3, 61.2, "m", j % 2 == 0)
	M.band(k, "o.black", n, log, 0.0, 0.5, -0.03, 0.0, true)
	for j in 5:      # its posts and its rail
		var x: Transform3D = n.on(hw - 6.0 + 3.0 * j, 67.0, 0.4)
		k.push(x)
		k.bx("m.beam", -0.14, 0.0, -0.14, 0.14, 4.3, 0.14, 0.03, "tb")
		k.bx("m.gilt", -0.75, 3.75, -0.10, 0.75, 4.3, 0.10, 0.02, "t")
		k.pop()
	var rail: Transform3D = n.on(hw, 67.0, 0.2)
	k.push(rail)
	for y: float in [0.25, 0.65, 1.02]:
		k.bx("m.beam", -6.2, y - 0.04, -0.05, 6.2, y + 0.04, 0.05, 0.0, "ew")
	k.pop()
	var bk := Kit.new()      # (what one sees in it as long as nobody has gone up there)
	bk.quad("o.saff", Vector3(6.4, 67.0, 117.0), Vector3(-6.4, 67.0, 117.0), Vector3(-6.4, 71.4, 117.0), Vector3(6.4, 71.4, 117.0), Vector3.FORWARD)
	bk.quad("o.pane", Vector3(4.0, 67.3, 116.98), Vector3(-4.0, 67.3, 116.98), Vector3(-4.0, 70.4, 116.98), Vector3(4.0, 70.4, 116.98), Vector3.FORWARD)
	var nd: Node3D = z.call("mover", "Loggia", bk, Transform3D.IDENTITY, false)
	var host: Node = z.get("host")
	z.call("tick", func(_dt: float) -> void:
		var a: Node3D = (host.get("zones") as Dictionary).get("abbot")
		nd.visible = a == null or not a.visible)
	# signs of gold under the band, all round: from far off one line
	for run: F.Slope in r:
		P.strip(k, "m.saff", run, 73.0, 73.95, 0.05)
		P.mould(k, "m.giltm", run, 72.9, P.cornice(0.10, 0.09))
		P.mould(k, "m.giltm", run, 73.95, P.cornice(0.10, 0.09))
	for q: Vector2 in [V(-30.2, 114.0), V(30.2, 114.0), V(-30.2, 151.4), V(30.2, 151.4)]:
		k.put(F.finial(k, 2.6), k.at(Vector3(q.x, y1 - 0.06, q.y)))
	# the Hall of Hours: the top storey, and three roofs
	F.block(k, F.box(-15.0, 115.6, 15.0, 142.4), 75.5, 86.4, {"key": "o.saff", "lean": 0.045, "bare": true, "roof": "", "rows": [[0, 78.0, "g", 4.6, 0.9, 1.6], [1, 78.0, "g", 4.6, 0.9, 1.6], [3, 78.0, "g", 4.6, 0.9, 1.6]]})
	for run: F.Slope in F.rect_runs(-15.0, 115.6, 15.0, 142.4, 86.4):
		P.strip(k, "o.brush", run, 84.9, 86.2, 0.10)
		P.mould(k, "m.giltm", run, 84.8, P.cornice(0.12, 0.16))
	var top := F.hip(k, -15.0, 115.6, 15.0, 142.4, 86.4, 10.5, {"steps": 3, "over": 1.9, "lights": 1.2, "fin": 0.0})
	k.put(F.finial(k, 6.0, true), k.at(Vector3(0, top - 0.2, 129.0)))
	# where they watch the sky: a cone with a slot in it, and the shutter stands open
	var oc := V(0, 146.4)
	var od := F.Drum.new(oc, 5.3, 0, 360, 75.6, 0.0, 15.0)
	M.wall(k, "m.brick", od, 0.1, 75.6, 84.4, [], {"solid": false})
	P.mould(k, "o.terra", od, 84.0, P.cornice(0.4, 0.3))
	F.cone(k, oc, PackedVector2Array([V(6.0, 84.35), V(0.5, 91.0)]), {"seg": 48, "ribs": 12, "rib": 0.09})
	k.put(F.finial(k, 1.8), k.at(Vector3(0, 90.7, 146.4)))
	# the Eastern Watch: white, thin, and with one lamp
	var pts := PackedVector2Array()
	for j in 8:
		var a := deg_to_rad(22.5 - 45.0 * j)
		pts.append(V(38.0 + 5.0 * sin(a), 142.0 - 5.0 * cos(a)))
	F.block(k, pts, 39.0, 94.6, {"lean": 0.022, "boss": 1.9, "band": 1.1, "rows": [[-1, 78.2, "m", 9.0, 0.5, 0.9], [-1, 88.4, "m", 9.0, 1.0, 0.9], [-1, 69.0, "s", 9.0, 0.2, 0.9]]})
	F.cone(k, V(38, 142), PackedVector2Array([V(4.0, 94.1), V(0.3, 99.4)]), {"seg": 32, "ribs": 8, "rib": 0.08, "course": 0.45})
	k.put(F.finial(k, 2.4), k.at(Vector3(38, 99.0, 142)))
