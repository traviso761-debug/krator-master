extends RefCounted
## THE OUTSIDES (2026-12-24). The citadel's walls lean in as they rise, as the Vale has always built: a foot of many-sided stone fitted without mortar, lime white
## over it, under the roof a band of brushwood dyed maroon between two rows of beam ends, a slate coping, gilt on the corners. The windows wear black frames
## that widen downward and a brow of cloth. A wall is a frame leaning back (x along it, y up it, z to whoever looks), so what is put on it leans with it.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")

const WHITE := {"lean": 0.05, "foot": [["poly", 1.5, 0.10]], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 1.0, "disc": 2.6}, "cap": "cu.bk", "crest": ""}
const PLAIN := {"lean": 0.04, "foot": [["cu.gy", 0.9, 0.06]], "body": "pt.wh", "frieze": {}, "cap": "cu.bk", "crest": ""}
const OCHRE := {"lean": 0.05, "foot": [["poly", 1.2, 0.08]], "body": "ad.oc", "frieze": {"key": "pt.ma", "h": 0.8, "disc": 0.0}, "cap": "cu.bk", "crest": ""}


static func v2(x: float, y: float) -> Vector2:
	return Vector2(x, y)


## the frame of a leaning wall: from a to b at height y, facing `at`
static func frame(a: Vector2, b: Vector2, at: Vector2, y: float, lean: float) -> Transform3D:
	var fr := Cd.wall_frame(a, b, at, y)
	fr.basis = fr.basis * Basis(Vector3.RIGHT, -atan(lean))
	return fr


## a course from ya to yb up a leaning wall L long: its ends follow the corners (e0, e1: how much each end comes in per metre up)
static func course(k: Cd, key: String, L: float, ya: float, yb: float, holes: Array, zz: float, e0: float, e1: float) -> void:
	k.skin(key, e0 * yb, L - e1 * yb, ya, yb, holes, zz)
	if e0 > 1e-4:
		k.plate(key, PackedVector2Array([v2(e0 * ya, ya), v2(e0 * yb, ya), v2(e0 * yb, yb)]), zz)
	if e1 > 1e-4:
		k.plate(key, PackedVector2Array([v2(L - e1 * yb, ya), v2(L - e1 * ya, ya), v2(L - e1 * yb, yb)]), zz)


## one leaning wall from y0 to y1. ops: openings {x: from the wall's middle, y, w, h, head, orders, fill..., glow: what is behind the lattice, brow: a hue, door: true}.
## o: {ends: [does the wall turn a corner here, there], t, solid}. Returns {fr, L, H}
static func wall(z: Node3D, a: Vector2, b: Vector2, at: Vector2, y0: float, y1: float, st: Dictionary, ops: Array = [], o := {}) -> Dictionary:
	var k: Cd = z.k
	var lean: float = st.get("lean", 0.05)
	var L := a.distance_to(b)
	var H := (y1 - y0) / cos(atan(lean))
	var fr := frame(a, b, at, y0, lean)
	var ends: Array = o.get("ends", [true, true])
	if fr.origin.distance_to(Vector3(a.x, y0, a.y)) > 0.01:
		ends = [ends[1], ends[0]]
	var e0 := lean if ends[0] else 0.0
	var e1 := lean if ends[1] else 0.0
	k.push(fr)
	var holes: Array = []
	for op: Dictionary in ops:
		op["s"] = L * 0.5 + float(op.get("x", 0.0))
		if op.get("bare", false):
			holes.append(Cd.hole(op))
			continue
		k.opening(op)
		holes.append(Cd.hole(op))
		if op.has("glow"):
			k.plate(str(op["glow"]), Cd.line_of(op), -float(op.get("fill_d", 0.2)) - 0.14)
		if op.get("brow", "") != "":
			k.put(brow(k, float(op["w"]) + 0.5, str(op["brow"])), Transform3D(Basis.IDENTITY, Vector3(op["s"], float(op.get("y", 0.0)) + float(op["h"]) + 0.12, 0.0)))
	var y := 0.0
	for q: Array in st.get("foot", []):      # [stone, how high, how far out]
		var h: float = q[1]
		course(k, q[0], L, y, y + h, holes, q[2], e0, e1)
		k.bx(str(q[0]), e0 * (y + h), y + h - 0.02, 0.0, L - e1 * (y + h), y + h + 0.05, float(q[2]) + 0.03, 0.02, "nb" if holes.is_empty() else "nb")
		y += h
	var fz: Dictionary = st.get("frieze", {})
	var top := H - (float(fz["h"]) + 0.36 if not fz.is_empty() else 0.0)
	var bands: Array = st.get("bands", [])
	for q: Array in bands:      # [from, to, stuff(, out)], measured down from the frieze if negative
		var ya := float(q[0]) if float(q[0]) >= 0.0 else top + float(q[0])
		var yb := float(q[1]) if float(q[1]) > 0.0 else top + float(q[1])
		if ya > y:
			course(k, str(st["body"]), L, y, ya, holes, 0.0, e0, e1)
		course(k, q[2], L, ya, yb, holes, q[3] if q.size() > 3 else 0.0, e0, e1)
		y = yb
	if top > y:
		course(k, str(st["body"]), L, y, top, holes, 0.0, e0, e1)
	if not fz.is_empty():
		_frieze(k, fz, L, top, H, e0, e1)
	if o.get("solid", true):
		var iv: Array = []
		for op: Dictionary in ops:
			if op.get("door", false):
				iv.append(v2(float(op["s"]) - float(op["w"]) * 0.5, float(op["s"]) + float(op["w"]) * 0.5))
				k.sol_box(float(op["s"]) - float(op["w"]) * 0.5, float(op["h"]) * 0.9, -float(o.get("t", 0.5)), float(op["s"]) + float(op["w"]) * 0.5, H, 0.0)
		for s: Vector2 in Cd._sub([v2(0.0, L)], iv):
			k.sol_box(s.x, 0.0, -float(o.get("t", 0.5)), s.y, H, 0.0)
	k.pop()
	return {"fr": fr, "L": L, "H": H, "e0": e0, "e1": e1}


## the maroon band: brushwood ends dyed, a row of white beam ends under it and over it, gilt wheels
static func _frieze(k: Cd, fz: Dictionary, L: float, y0: float, y1: float, e0: float, e1: float) -> void:
	var h: float = fz["h"]
	course(k, str(fz.get("line", "cu.bk")), L, y0, y0 + 0.18, [], 0.02, e0, e1)
	course(k, fz["key"], L, y0 + 0.18, y0 + 0.18 + h, [], 0.05, e0, e1)
	course(k, str(fz.get("line", "cu.bk")), L, y0 + 0.18 + h, y1, [], 0.02, e0, e1)
	var row := "ends_" + str(fz.get("end", "pt.wh"))
	if not k.has_part(row):
		var p := k.piece(row, 70.0)
		for j in 4:
			p.bx(str(fz.get("end", "pt.wh")), -0.5 + 0.25 * j + 0.06, 0.03, -0.01, -0.5 + 0.25 * j + 0.19, 0.14, 0.13, 0.0, "nb")
		p.bx("cu.bk", -0.5, 0.14, -0.01, 0.5, 0.18, 0.17, 0.0, "nb")
	for q: Array in [[y0, e0 * y0, L - e1 * y0], [y0 + 0.18 + h, e0 * y1, L - e1 * y1]]:
		var n := maxi(1, int(float(q[2]) - float(q[1])))
		var w := (float(q[2]) - float(q[1])) / n
		for j in n:
			k.put(row, Transform3D(Basis.from_scale(Vector3(w, 1.0, 1.0)), Vector3(float(q[1]) + w * (j + 0.5), q[0], 0.0)))
	var gap: float = fz.get("disc", 0.0)
	if gap > 0.0:
		var n := maxi(1, int((L - 1.0) / gap))
		for j in n:
			var x := L * 0.5 + (j - (n - 1) * 0.5) * (L - 1.0) / n
			k.put(k.wheel_part("gilt", 8, 0.16), Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * h * 0.36), Vector3(x, y0 + 0.18 + h * 0.5, 0.10)))
			k.lathe_z("cu.bk", Vector3(x, y0 + 0.18 + h * 0.5, 0.055), h * 0.40, 0.012, 20)


## two rows of painted beam ends stepping out, a board, a strip of cloth pleated under it, for a window w wide
static func brow(k: Cd, w: float, hue := "wh") -> String:
	var nm := "brow_%d_%s" % [int(w * 100), hue]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm, 90.0)
	var n := maxi(3, int(w / 0.2))
	for r in 2:
		for j in n + r:
			var x := (j + 0.5) / (n + r) * (w + 0.12 * r) - (w + 0.12 * r) * 0.5
			p.bx(["lq.cr", "lq.nv"][r], x - 0.045, 0.02 + 0.13 * r, -0.01, x + 0.045, 0.11 + 0.13 * r, 0.13 + 0.12 * r, 0.0, "nb")
		p.bx(["pt.wh", "cu.bk"][r], -w * 0.5 - 0.06 * r - 0.03, 0.11 + 0.13 * r, -0.01, w * 0.5 + 0.06 * r + 0.03, 0.15 + 0.13 * r, 0.17 + 0.13 * r, 0.0, "n")
	Parts.cloth(p, "mu." + hue, w + 0.10, 0.34, maxi(8, n * 2), 2, func(u: float, v: float) -> Vector3:
		return Vector3((u - 0.5) * (w + 0.10), 0.14 - v * 0.34, 0.31 + 0.025 * sin(u * n * TAU) * v + 0.03 * v), true, true)
	p.bx("mu.nv", -w * 0.5 - 0.05, -0.215, 0.315, w * 0.5 + 0.05, -0.165, 0.37, 0.0, "")
	return nm


## a window of the house's kind: black frame, lattice, a lamp behind it at night
static func window(x: float, y: float, w := 1.1, h := 1.7, o := {}) -> Dictionary:
	var op := {"x": x, "y": y, "w": w, "h": h, "head": "trap", "orders": [[0.20, -0.03, "pt.bk"]], "rev": "pt.bk", "deep": 0.42, "fill": "ja.k", "fill_d": 0.16, "pic": false, "shut": true, "glow": "win", "brow": "wh"}
	op.merge(o, true)
	return op


## a row of them, n across the wall's middle, `gap` apart
static func row(n: int, gap: float, y: float, w := 1.1, h := 1.7, o := {}) -> Array:
	var out: Array = []
	for j in n:
		out.append(window((j - (n - 1) * 0.5) * gap, y, w, h, o))
	return out


## a whole block on `poly` (its corners as seen from above, either way round). ops: {edge: [openings]}; o: {skip: [edges that stand against something], roof, gold: corners' finials,
## bare: true: no roof}
static func block(z: Node3D, poly: PackedVector2Array, y0: float, y1: float, st: Dictionary, ops := {}, o := {}) -> Array:
	var k: Cd = z.k
	var lean: float = st.get("lean", 0.05)
	var c := Vector2.ZERO
	for p in poly:
		c += p / poly.size()
	var out: Array = []
	var skip: Array = o.get("skip", [])
	for j in poly.size():
		if skip.has(j):
			continue
		var a := poly[j]
		var b := poly[(j + 1) % poly.size()]
		var m := (a + b) * 0.5
		var n := (b - a).orthogonal().normalized()
		if Geometry2D.is_point_in_polygon(m + n * 0.05, poly):
			n = -n
		out.append(wall(z, a, b, m + n * 5.0, y0, y1, st, ops.get(j, []), {"ends": [not skip.has((j + poly.size() - 1) % poly.size()), not skip.has((j + 1) % poly.size())], "t": o.get("t", 0.5), "solid": o.get("solid", true)}))
	var top := inset(poly, lean * (y1 - y0), skip)
	coping(z, top, y1, st, o)
	return out


## the polygon drawn in by d on every side but those in skip
static func inset(poly: PackedVector2Array, d: float, skip: Array) -> PackedVector2Array:
	var n := poly.size()
	var ccw := 1.0 if Cd.area2(poly) > 0.0 else -1.0
	var out := PackedVector2Array()
	for j in n:
		var p := poly[(j + n - 1) % n]
		var q := poly[j]
		var r := poly[(j + 1) % n]
		var e0 := (q - p).normalized()
		var e1 := (r - q).normalized()
		var n0 := v2(-e0.y, e0.x) * ccw * (0.0 if skip.has((j + n - 1) % n) else d)
		var n1 := v2(-e1.y, e1.x) * ccw * (0.0 if skip.has(j) else d)
		var hit: Variant = Geometry2D.line_intersects_line(p + n0, e0, q + n1, e1)
		out.append(hit if hit != null else q + n0)
	return out


## what is on top: a slate coping, a low wall behind it, the flat roof, gilt on the corners
static func coping(z: Node3D, top: PackedVector2Array, y: float, st: Dictionary, o := {}) -> void:
	var k: Cd = z.k
	var cap := str(st.get("cap", "cu.bk"))
	var skip: Array = o.get("skip", [])
	var out := inset(top, -0.22, skip)
	var inn := inset(top, 0.36, skip)
	k.band(cap, out, inn, y + 0.14)
	for j in top.size():
		var a := out[j]
		var b := out[(j + 1) % top.size()]
		var c := inn[j]
		var d := inn[(j + 1) % top.size()]
		var n := (b - a).orthogonal().normalized()
		if Geometry2D.is_point_in_polygon((a + b) * 0.5 + n * 0.3, top):
			n = -n
		if not skip.has(j):
			k.quad(cap, Vector3(a.x, y - 0.02, a.y), Vector3(b.x, y - 0.02, b.y), Vector3(b.x, y + 0.14, b.y), Vector3(a.x, y + 0.14, a.y), Vector3(n.x, 0, n.y))
			var ta := top[j]
			var tb := top[(j + 1) % top.size()]
			k.quad(cap, Vector3(a.x, y - 0.02, a.y), Vector3(b.x, y - 0.02, b.y), Vector3(tb.x, y - 0.02, tb.y), Vector3(ta.x, y - 0.02, ta.y), Vector3.DOWN)
			k.quad(str(st["body"]), Vector3(c.x, y - 0.6, c.y), Vector3(d.x, y - 0.6, d.y), Vector3(d.x, y + 0.14, d.y), Vector3(c.x, y + 0.14, c.y), Vector3(-n.x, 0, -n.y))
	if not o.get("bare", false):
		var hole: PackedVector2Array = o.get("hole", PackedVector2Array())
		Rooms.flat_hole(k, str(o.get("roof", "ramm")), inn, hole, y - 0.6, true)
		if o.get("solid", true) and hole.is_empty():
			for p: PackedVector2Array in Geometry2D.decompose_polygon_in_convex(inn):
				k.sol_floor(p, y - 0.6, 0.4)
	if st.get("crest", "") != "":
		for j in top.size():
			if not skip.has(j):
				k.crest(str(st["crest"]), PackedVector2Array([top[j], top[(j + 1) % top.size()]]), y + 0.14, 0.62, 0.66, {"kind": "step", "t": 0.3})
	var gold: String = o.get("gold", "gilt")
	if gold != "":
		for j in top.size():
			if skip.has(j) and skip.has((j + top.size() - 1) % top.size()):
				continue
			var q := inset(top, 0.10, skip)[j]
			k.put(banner(k, gold), Transform3D(Basis.IDENTITY, Vector3(q.x, y + 0.14, q.y)))


## a victory banner: a gilt drum in three skirts under a cap, as tall as a man
static func banner(k: Cd, gold := "gilt") -> String:
	var nm := "victory_" + gold
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.lathe("cu.bk", PackedVector2Array([v2(0.34, 0.0), v2(0.34, 0.16), v2(0.28, 0.22), v2(0.0, 0.22)]), 14)
	p.lathe(gold, PackedVector2Array([v2(0.24, 0.22), v2(0.27, 0.62), v2(0.23, 0.66), v2(0.26, 1.02), v2(0.22, 1.06), v2(0.25, 1.40), v2(0.30, 1.44), v2(0.28, 1.52), v2(0.16, 1.58), v2(0.07, 1.66), v2(0.10, 1.76), v2(0.05, 1.86), v2(0.0, 2.06)]), 16)
	for j in 8:
		var a := TAU * j / 8.0
		p.tube("vt.ma", PackedVector3Array([Vector3(cos(a) * 0.262, 0.60, sin(a) * 0.262), Vector3(cos(a) * 0.268, 0.24, sin(a) * 0.268)]), 0.018, 5)
	return nm
