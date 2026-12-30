extends RefCounted
## THE OUTSIDES (2026-12-24). The citadel's walls lean in as they rise, as the Vale has always built: a foot of many-sided stone fitted without mortar, lime white
## over it, under the roof a band of brushwood dyed maroon between two rows of beam ends, a slate coping, gilt on the corners. The windows wear black frames
## that widen downward and a brow of cloth. A wall is a frame leaning back (x along it, y up it, z to whoever looks), so what is put on it leans with it.
const Cd := preload("res://citadel/cd_kit.gd")
const Rooms := preload("res://citadel/cd_rooms.gd")
const Parts := preload("res://citadel/cd_parts.gd")
const Plan := preload("res://citadel/cd_plan.gd")

const WHITE := {"lean": 0.05, "foot": [["poly", 1.5, 0.10]], "body": "pt.wh", "frieze": {"key": "pt.ma", "h": 1.0, "disc": 2.6}, "cap": "cu.bk", "crest": ""}
const PLAIN := {"lean": 0.04, "foot": [["cu.gy", 0.9, 0.06]], "body": "pt.wh", "frieze": {}, "cap": "cu.bk", "crest": ""}
const OCHRE := {"lean": 0.05, "foot": [["poly", 1.2, 0.08]], "body": "oc.w", "frieze": {"key": "pt.ma", "h": 0.8, "disc": 0.0}, "cap": "cu.bk", "crest": ""}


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
	if zz > 0.002:      # (it stands out: the edges round what is cut through it, or one sees the sky between it and the door's frame)
		var box := PackedVector2Array([v2(-1, ya), v2(-1, yb), v2(L + 1, yb), v2(L + 1, ya)])
		for h: PackedVector2Array in holes:
			for pl: PackedVector2Array in Geometry2D.intersect_polyline_with_polygon(h + PackedVector2Array([h[0]]) if h[0].y > 0.01 else h, box):
				k.rule(key, Cd.up3(pl, zz), Cd.up3(pl, -0.004), -1.0)
		# (and its own under and upper edge: seen from the foot of the wall there would be a line of sky below it)
		for e in 2:
			var y := ya if e == 0 else yb
			if y < 0.01:
				continue
			var cuts: Array = []
			for h: PackedVector2Array in holes:
				var x := Cd._across_y(h, y)
				if x.y > x.x:
					cuts.append(x)
			for s: Vector2 in Cd._sub([v2(e0 * y, L - e1 * y)], cuts):
				k.quad(key, Vector3(s.x, y, zz), Vector3(s.y, y, zz), Vector3(s.y, y, -0.004), Vector3(s.x, y, -0.004), Vector3.DOWN if e == 0 else Vector3.UP)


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
		var gaps: Array = []      # (its ledge stops at whatever opening it meets)
		for l: PackedVector2Array in holes:
			var bb := Rect2(l[0], Vector2.ZERO)
			for p in l:
				bb = bb.expand(p)
			if bb.position.y < y + h + 0.05 and bb.end.y > y + h - 0.02:
				gaps.append(v2(bb.position.x, bb.end.x))
		for s: Vector2 in Cd._sub([v2(e0 * (y + h), L - e1 * (y + h))], gaps):
			k.bx(str(q[0]), s.x, y + h - 0.02, 0.0, s.y, y + h + 0.05, float(q[2]) + 0.03, 0.02, "nb")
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
		var ways := ops.filter(func(q: Dictionary) -> bool: return bool(q.get("door", false)))
		for op: Dictionary in ways:
			var x0 := float(op["s"]) - float(op["w"]) * 0.5
			var x1 := float(op["s"]) + float(op["w"]) * 0.5
			var lo := float(op.get("y", 0.0))
			var hi := H      # (over the door: from its own floor, not the wall's foot, up to the next way through the same wall)
			var under: Array = []
			for q: Dictionary in ways:
				var a0 := float(q["s"]) - float(q["w"]) * 0.5
				var a1 := float(q["s"]) + float(q["w"]) * 0.5
				if q == op or a1 <= x0 or a0 >= x1:
					continue
				if float(q.get("y", 0.0)) > lo + float(op["h"]) * 0.5:
					hi = minf(hi, float(q["y"]))
				else:
					under.append(v2(a0, a1))
			iv.append(v2(x0, x1))
			k.sol_box(x0, lo + float(op["h"]) * 0.9, -float(o.get("t", 0.5)), x1, hi, 0.0)
			if lo > 1.0:      # (a way high up: beside whatever goes through under it there is wall)
				for s: Vector2 in Cd._sub([v2(x0, x1)], under):
					k.sol_box(s.x, 0.0, -float(o.get("t", 0.5)), s.y, lo, 0.0)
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


static var _panes: Array = []
static var _by: Dictionary = {}
static var _rooms: Dictionary = {}


static func _read() -> void:
	if _panes.is_empty():
		_by = JSON.parse_string(FileAccess.get_file_as_string("res://citadel/data/panes.json"))
		for id: String in _by:
			_panes.append_array(_by[id])
		_rooms = Plan.by_id(Plan.rooms())


## a zone's skylights: [x, y, z, 0, 0, across, 0, "eye", the glass]
static func eyes(id: String) -> Array:
	_read()
	return (_by.get(id, []) as Array).filter(func(q: Array) -> bool: return q[7] == "eye")


## what the rooms behind a wall ask of it: their windows (data/panes.json: tools/dump_panes.gd) and the doors that lead out through it, as openings.
## o: reach, brow: a hue or one for each, trim: the thin line within the black (gilt; wood where servants live), doors: {link's room: an opening's own look}
static func behind(z: Node3D, a: Vector2, b: Vector2, at: Vector2, y0: float, y1: float, st: Dictionary, o := {}) -> Array:
	_read()
	var fr: Transform3D = z.transform * frame(a, b, at, y0, st.get("lean", 0.05))
	var inv := fr.affine_inverse()
	var L := a.distance_to(b)
	var H := y1 - y0
	var reach: float = o.get("reach", 3.2)
	var out: Array = []
	var brow: Variant = o.get("brow", "wh")
	var trim: String = o.get("trim", "gilt")
	for q: Array in _panes:
		var p := inv * Vector3(q[0], q[1], q[2])
		if Vector3(q[3], 0, q[4]).dot(fr.basis.z) < 0.85 or p.x < 0.3 or p.x > L - 0.3 or p.y < -0.05 or p.y + float(q[6]) > H or p.z > 0.2 or p.z < -reach:
			continue
		var fill := str(q[8])
		if fill == "":
			continue
		var round_ := Cd.CLOSED.has(str(q[7]))
		var op := {"x": p.x - L * 0.5, "y": p.y, "w": q[5], "h": q[6], "head": q[7], "n": 24 if round_ else 8, "shut": true, "rev": "pt.bk", "deep": 0.46, "fill_d": 0.36, "fill": fill,
			"orders": [[0.24 if not round_ else 0.10, -0.03, "pt.bk"], [0.06, 0.08, trim]]}
		if fill.begins_with("gl."):
			op["fill"] = fill + (".e" if lit_early(p.x, p.y) else ".o")
		elif fill == "thin" or fill == "thin.s":
			op["fill"] = "thin.o"
		elif fill.begins_with("ja."):
			op["glow"] = "win.e" if lit_early(p.x, p.y) else "win"
		if not round_ and str(brow if brow is String else "wh") != "":
			op["brow"] = brow if brow is String else (brow as Array)[out.size() % (brow as Array).size()]
		op.merge((o.get("look", {}) as Dictionary).get(q[7], {}), true)
		out.append(op)
	for l: Array in Plan.LINKS:
		var A: Dictionary = _rooms.get(l[0], {})
		var B: Dictionary = _rooms.get(l[1], {})
		if A.is_empty() or B.is_empty():
			continue
		var ia := not bool(A.get("open", false))
		var ib := not bool(B.get("open", false))
		if ia == ib:
			continue
		var room: Dictionary = A if ia else B
		var p := inv * Vector3(l[2], room["y"], l[3])
		if p.x < 0.2 or p.x > L - 0.2 or p.z > 1.2 or p.z < -reach or p.y < -0.3 or p.y > H - 1.0:
			continue
		var great := str(l[7]) in ["g", "h"]
		var hue := str((o.get("hue", "tq")))
		var op := {"x": p.x - L * 0.5, "w": l[4], "h": l[5], "head": "persian" if great else "flat", "n": 12, "door": true, "shut": false, "rev": "cu.cm", "deep": maxf(0.3, -p.z + 0.03), "sill": "cu.bk",
			"orders": [[0.09, -0.05, "cal"], [0.24, 0.09, "gz." + hue], [0.05, 0.05, "cal"], [0.30, 0.06, "haft"], [0.05, 0.04, "gilt"]] if great else [[0.20, -0.03, "pt.bk"], [0.05, 0.06, trim]]}
		if p.y > 0.03:
			op["y"] = p.y
		op.merge((o.get("doors", {}) as Dictionary).get(room["id"], {}), true)
		out.append(op)
	return out


## a hole where a passage of the rooms goes through an outer wall that nobody sees from without (it stands inside a neighbour): no surround, only lime
static func gap(x: float, y: float, w: float, h: float, deep := 0.5, rev := "lime.w") -> Dictionary:
	return {"x": x, "y": y, "w": w, "h": h, "head": "flat", "orders": [], "rev": rev, "deep": deep, "door": true, "shut": false, "sill": ""}


## behind every third window or so somebody cannot see any more what is on the table, an hour before the others
static func lit_early(x: float, y: float) -> bool:
	return absi(hash(Vector2i(roundi(x * 4.0), roundi(y * 4.0)))) % 3 == 0


## a window of the house's kind: black frame, lattice, a lamp behind it at night
static func window(x: float, y: float, w := 1.1, h := 1.7, o := {}) -> Dictionary:
	var op := {"x": x, "y": y, "w": w, "h": h, "head": "trap", "orders": [[0.20, -0.03, "pt.bk"]], "rev": "pt.bk", "deep": 0.42, "fill": "ja.k", "fill_d": 0.16, "pic": false, "shut": true, "glow": "win.e" if lit_early(x, y + w) else "win", "brow": "wh"}
	op.merge(o, true)
	return op


## a row of them, n across the wall's middle, `gap` apart
static func row(n: int, gap: float, y: float, w := 1.1, h := 1.7, o := {}) -> Array:
	var out: Array = []
	for j in n:
		out.append(window((j - (n - 1) * 0.5) * gap, y, w, h, o))
	return out


## a whole block on `poly` (its corners as seen from above, either way round). ops: {edge: [openings]}; o: {skip: [edges that stand against something], roof, gold: corners' finials,
## bare: true: no roof, wells: [polygons where a stair of the rooms goes up through it], hollow: [edges nobody runs into: the rooms behind have walls of their own there], from: {edge: the height of the lower roof it rises from}, reach: how far behind the wall its rooms may be; behind: false = plain, whatever is there}.
## The windows and doors of the rooms behind it are cut in it by themselves (`behind`)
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
		var foot := y0
		var ring := poly
		var st2 := st
		if (o.get("from", {}) as Dictionary).has(j):      # (it is seen from a lower roof up)
			foot = float((o["from"] as Dictionary)[j])
			ring = inset(poly, lean * (foot - y0), skip)
			st2 = st.duplicate()
			st2["foot"] = []
		var a := ring[j]
		var b := ring[(j + 1) % poly.size()]
		var m := (a + b) * 0.5
		var n := (b - a).orthogonal().normalized()
		if Geometry2D.is_point_in_polygon(m + n * 0.05, ring):
			n = -n
		var all: Array = ops.get(j, []).duplicate()
		if o.get("behind", true):
			all.append_array(behind(z, a, b, m + n * 5.0, foot, y1, st2, o))
		out.append(wall(z, a, b, m + n * 5.0, foot, y1, st2, all, {"ends": [not skip.has((j + poly.size() - 1) % poly.size()), not skip.has((j + 1) % poly.size())], "t": o.get("t", 0.5), "solid": o.get("solid", true) and not (o.get("hollow", []) as Array).has(j)}))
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


## A DOME ON ITS DRUM, as it stands over the roofs: a drum of n flat sides with a window in each, a line of the Song round it, a cornice, and then the dome,
## of any of the forms. o: r (the drum's), drum (its height), n, win: [w, h, sill], glass, dkey, line: an id of the Song, ink, dome: [form, r, h], keys, gores, lobe,
## rib, turn (radians: a dome wound like a turban), fin (the finial's height), gold, base: a step under the drum
static func cupola(z: Node3D, c: Vector2, y: float, o: Dictionary) -> float:
	var k: Cd = z.k
	var r: float = o["r"]
	var dh: float = o["drum"]
	var n: int = o.get("n", 16)
	var dkey := str(o.get("dkey", "pt.wh"))
	var gold := str(o.get("gold", "gilt"))
	var ring := Cd.ring(n, r / cos(PI / n), c, float(o.get("a0", 0.0)) + PI / n)
	var win: Array = o.get("win", [])
	var lh: float = o.get("line_h", 0.8 if o.has("line") else 0.0)
	for j in n:
		var a := ring[j]
		var b := ring[(j + 1) % n]
		var L := k.on_wall(a, b, (a + b) - c, y)
		var holes: Array = []
		if not win.is_empty():
			var op := {"s": L * 0.5, "y": win[2], "w": win[0], "h": win[1], "head": o.get("head", "persian"), "n": 8, "shut": true, "deep": 0.5, "rev": dkey, "fill_d": 0.4, "fill": str((o["glass"] as Array)[j % (o["glass"] as Array).size()]) + ".o",
				"orders": [[0.05, -0.04, gold], [0.14, 0.06, str(o.get("jamb", "gz.wh"))]]}
			k.opening(op)
			holes.append(Cd.hole(op))
		k.skin(dkey, 0.0, L, 0.0, dh - lh - 0.25, holes)
		k.pop()
	var top := dh - lh - 0.25
	var m := maxi(48, n * 4)
	if o.has("line"):
		k.lathe_at(gold, c, PackedVector2Array([v2(r + 0.02, y + top - 0.04), v2(r + 0.09, y + top - 0.02), v2(r + 0.09, y + top + 0.03), v2(r + 0.0, y + top + 0.04)]), m)
		var long := 0.0
		var ids: Array = o["line"]
		for id: String in ids:
			long += Cd.song_long(id, lh) + lh
		var R := r / cos(PI / n) + 0.03
		var times := maxi(1, floori(TAU * R / long))
		var gap := (TAU * R - times * (long - ids.size() * lh)) / (times * ids.size())
		var all: Array = []
		for t in times:
			all.append_array(ids)
		k.song_along(str(o.get("ink", "ink.b")), all, lh, func(s: float) -> Array:
			var a := -s / R      # (it reads from left to right to one who stands outside)
			return [Vector3(c.x + cos(a) * R, y + top, c.y + sin(a) * R), Vector3.UP], func(s: float) -> Vector3: return Vector3(cos(-s / R), 0, sin(-s / R)), 0.0, gap, 0.3)
	k.lathe_at(str(o.get("eave", "pt.wh")), c, PackedVector2Array([v2(r + 0.05, y + dh - 0.27), v2(r + 0.24, y + dh - 0.22), v2(r + 0.26, y + dh - 0.12), v2(r + 0.42, y + dh - 0.06), v2(r + 0.42, y + dh + 0.06), v2(r - 0.3, y + dh + 0.09)]), m)
	k.lathe_at(gold, c, PackedVector2Array([v2(r + 0.40, y + dh + 0.05), v2(r + 0.47, y + dh + 0.10), v2(r + 0.38, y + dh + 0.16), v2(r + 0.2, y + dh + 0.12)]), m)
	var dm: Array = o["dome"]
	var prof := Cd.dome_prof(str(dm[0]), dm[1], dm[2], int(o.get("rows", 18)))
	var at := Vector3(c.x, y + dh, c.y)
	if o.has("turn"):
		_wound(k, o["keys"], at, prof, o["gores"], o["turn"], o.get("lobe", 0.12), str(o.get("rib", "")), o.get("rw", 0.07))
	else:
		var more := {"lobe": o.get("lobe", 0.0), "per": o.get("per", 4)}
		if o.has("rib"):
			more["rib"] = o["rib"]
			more["rw"] = o.get("rw", 0.09)
			more["every"] = o.get("every", 1)
		k.dome(o["keys"], at, prof, o["gores"], more)
	if o.get("fin", 0.0) > 0.0:
		k.put(Parts.finial(k, float(o["fin"]), gold), Transform3D(Basis.IDENTITY, at + Vector3(0, float(dm[2]) - 0.12, 0)))
	if o.get("solid", true):
		k.sol_cyl(Vector3(c.x, y, c.y), r, dh + float(dm[2]) * 0.4)
	return y + dh + float(dm[2])


## a dome wound like a turban: gores that swell and lean over as they rise
static func _wound(k: Cd, keys: Array, at: Vector3, prof: PackedVector2Array, gores: int, turn: float, lobe: float, rib: String, rw: float) -> void:
	var m := prof.size() - 1
	for g in gores:
		var rows: Array = []
		var line := PackedVector3Array()
		for j in m + 1:
			var row := PackedVector3Array()
			var lean := turn * float(j) / m
			for i in 5:
				var t := i / 4.0
				var a := TAU * (g + t) / gores + lean
				var r := prof[j].x * (1.0 + lobe * (sin(PI * t) - 0.5))
				row.append(at + Vector3(cos(a) * r, prof[j].y, sin(a) * r))
			rows.append(row)
			line.append(row[0])
		k.sheet(str(keys[g % keys.size()]), rows, false, -1.0)
		if rib != "":
			k.tube(rib, line, rw, 6)


## A ROOF OF THE OLD KIND: hipped, hollow as a tent is hollow, its corners turned up; gilt tiles, a ridge with its finial. hw, hd: half its eaves; h: to the ridge
static func hipped(k: Cd, key: String, c: Vector3, hw: float, hd: float, h: float, o := {}) -> void:
	var rl: float = o.get("ridge", maxf(0.0, hw - hd) + hd * 0.12)      # half the ridge, along x
	var lift: float = o.get("lift", h * 0.16)
	var gold := str(o.get("gold", "gilt"))
	var at := func(side: int, u: float, t: float) -> Vector3:
		var e := [v2(u * hw, -hd), v2(hw, u * hd), v2(-u * hw, hd), v2(-hw, -u * hd)][side] as Vector2
		var i := [v2(u * rl, 0.0), v2(rl, 0.0), v2(-u * rl, 0.0), v2(-rl, 0.0)][side] as Vector2
		var p := e.lerp(i, t)
		return c + Vector3(p.x, h * (0.42 * t + 0.58 * t * t) + lift * pow(absf(u), 5.0) * pow(1.0 - t, 2.0), p.y)
	for side in 4:
		var rows: Array = []
		for j in 9:
			var row := PackedVector3Array()
			for i in 13:
				row.append(at.call(side, i / 6.0 - 1.0, j / 8.0))
			rows.append(row)
		var q0: PackedVector3Array = rows[0]
		var q1: PackedVector3Array = rows[1]
		var up := (q0[1] - q0[0]).cross(q1[0] - q0[0]).y
		k.sheet(key, rows, false, 1.0 if up > 0.0 else -1.0)
		var low: Array = []      # its under side, of boards
		for j in 3:
			var row := PackedVector3Array()
			for i in 13:
				var p: Vector3 = at.call(side, i / 6.0 - 1.0, 0.0)
				row.append(p.lerp(Vector3(c.x + (p.x - c.x) * 0.55, c.y - 0.05, c.z + (p.z - c.z) * 0.55), j / 2.0) - Vector3(0, 0.10, 0))
			low.append(row)
		var l0: PackedVector3Array = low[0]
		var l1: PackedVector3Array = low[1]
		k.sheet(str(o.get("under", "lq.cr")), low, false, -1.0 if (l0[1] - l0[0]).cross(l1[0] - l0[0]).y > 0.0 else 1.0)
		var edge := PackedVector3Array()
		var hip := PackedVector3Array()
		for i in 13:
			edge.append((at.call(side, i / 6.0 - 1.0, 0.0) as Vector3) - Vector3(0, 0.05, 0))
		for j in 9:
			hip.append(at.call(side, 1.0, j / 8.0))
		k.tube(gold, edge, 0.075, 6)
		k.tube(gold, hip, 0.09, 6)
		var tip: Vector3 = at.call(side, 1.0, 0.0)
		var out := (tip - c) * Vector3(1, 0, 1)
		out = out.normalized()
		k.tube(gold, PackedVector3Array([tip, tip + out * 0.35 + Vector3(0, 0.12, 0), tip + out * 0.55 + Vector3(0, 0.42, 0), tip + out * 0.42 + Vector3(0, 0.66, 0)]), [0.10, 0.09, 0.06, 0.02], 8)
	if o.get("shut", false):      # (over a porch or a smoke hole one stands right under the middle of it)
		k.flat(str(o.get("under", "lq.cr")), Cd.rect2(c.x - hw * 0.56, c.z - hd * 0.56, c.x + hw * 0.56, c.z + hd * 0.56), c.y - 0.15, false)
	k.tube(gold, PackedVector3Array([c + Vector3(-rl - 0.1, h, 0), c + Vector3(rl + 0.1, h, 0)]), 0.13, 8, true)
	for x: float in ([] if float(o.get("fin", 1.5)) <= 0.0 else [0.0] if rl < 1.0 else [-rl, 0.0, rl]):
		k.put(Parts.finial(k, float(o.get("fin", 1.5)) * (1.0 if x == 0.0 else 0.62), gold), Transform3D(Basis.IDENTITY, c + Vector3(x, h + 0.05, 0)))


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
		var wells: Array = o.get("wells", [])      # (a hall goes up through this roof: seen from its topmost landing the deck lay across it)
		if st.has("pave") and not o.has("roof"):      # a terrace: eight-sided slabs with a small glazed one where four meet, and a border
			var pave: Array = st["pave"]
			var field := inset(top, 0.36 + 0.62, skip)
			var holes: Array = wells + ([hole] if not hole.is_empty() else [])
			for q: PackedVector2Array in Rooms.cut(inn, [field] + wells):
				k.flat(str(pave[3]), q, y - 0.6)
			Rooms._dotted(k, field, holes, {"key": pave[0], "dots": [pave[1], pave[2]]}, y - 0.6)
		else:
			for q: PackedVector2Array in Rooms.cut(inn, wells):
				Rooms.flat_hole(k, str(o.get("roof", "clay")), q, hole, y - 0.6, true)
		if o.get("solid", true) and hole.is_empty():
			for q: PackedVector2Array in Rooms.cut(inn, wells):
				for p: PackedVector2Array in Geometry2D.decompose_polygon_in_convex(q):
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
