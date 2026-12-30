extends RefCounted
## A ROOM OF THE PLAN, BUILT AND DRESSED FROM A STYLE (2026-12-24). The doorways come from the plan (cd_plan.gd LINKS): a room draws each to the middle of
## the wall, the next room the other half. What a style says (all heights in metres over the room's floor):
##   floor   {key, border: [[wide, key]...], pic: [key, w, h, shape(, x, z)], uo}
##   bands   [[from, to, key(, how far it stands out)]...]: the wall from its foot up; `to` 99 is its head
##   door    {g, h, o, s, w, secret: op}: over DOORS below, by who uses it
##   wall    [unit...]: what stands along the free lengths of the wall, turn about: {what: niche|panel|blind|hang, w, h, y, gap, ...}
##   frieze  {ids, y, h, key, skip}: the Song                 corn    {honey|mould|steps ...}: the cornice under the ceiling
##   ceil    {k: flat|coffer|beams|dome|vault|tent|mirror|none, ...}
## Builders use the pieces one by one where a room has a mind of its own.
const Plan := preload("res://citadel/cd_plan.gd")
const Cd := preload("res://citadel/cd_kit.gd")
const Parts := preload("res://citadel/cd_parts.gd")

static var _by := {}


## the plan's record of a room in the axes of zone z: poly, y (its floor), h, c (its middle), links [{to, first, p, w, h, kind, who, o, i}]
static func rec(z: Node3D, rid: String) -> Dictionary:
	if _by.is_empty():
		_by = Plan.by_id(Plan.rooms())
	var R: Dictionary = _by[rid]
	var inv := z.transform.affine_inverse()
	var poly := PackedVector2Array()
	for p: Vector2 in R["poly"]:
		var v := inv * Vector3(p.x, 0.0, p.y)
		poly.append(Vector2(v.x, v.z).snappedf(0.0001))
	var b := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		b = b.expand(p)
	var links: Array = []
	for i in Plan.LINKS.size():
		var l: Array = Plan.LINKS[i]
		if l[0] != rid and l[1] != rid:
			continue
		var v := inv * Vector3(l[2], 0.0, l[3])
		links.append({"i": i, "to": l[1] if l[0] == rid else l[0], "first": l[0] == rid, "p": Vector2(v.x, v.z), "w": float(l[4]), "h": float(l[5]), "kind": l[6], "who": l[7], "o": l[8] if l.size() > 8 else {}})
	return {"id": rid, "poly": poly, "y": float(R["y"]) - z.position.y, "h": float(R["h"]), "c": b.get_center(), "b": b, "links": links, "name": R["name"]}


# ------------------------------------------------------------------ doorways
const DOORS := {
	"g": {"head": "persian", "orders": [[0.09, -0.05, "gilt"], [0.26, 0.05, "haft"], [0.07, 0.07, "gilt"]], "rev": "pt.cr"},
	"h": {"head": "persian", "orders": [[0.09, -0.05, "gilt"], [0.26, 0.05, "mbro"], [0.07, 0.07, "gilt"]], "rev": "ta.nv"},
	"o": {"head": "persian", "orders": [[0.20, -0.03, "pt.nv"], [0.06, 0.06, "gilt"]], "rev": "pt.wh"},
	"s": {"head": "trap", "orders": [[0.17, -0.025, "pt.bk"]], "rev": "pt.wh"},
	"w": {"head": "trap", "orders": [[0.20, -0.03, "cu.gy"]], "rev": "cu.gy"},
	"secret": {"head": "flat", "orders": [], "rev": "beam", "sill": "beam"},
}


## every doorway as it has been cut, for whoever hangs the leaves in it (cd_doors.gd): [the link, the room, the wall's frame, the opening]
static var cut_doors: Array = []


## the openings the plan puts in the wall from a to b of room r: [op...], each with its link
static func doors(r: Dictionary, a: Vector2, b: Vector2, st: Dictionary) -> Array:
	var out: Array = []
	var L := a.distance_to(b)
	var d := (b - a) / L
	var fr := Cd.wall_frame(a, b, r["c"])
	for l: Dictionary in r["links"]:
		if (st.get("skip", []) as Array).has(l["to"]) or str(l["kind"]) in ["stair", "ramp", "spiral", "hoist"] and not (st.get("cut", []) as Array).has(l["to"]):
			continue
		var p: Vector2 = l["p"]
		var t := (p - a).dot(d)
		var off := absf((p - a).cross(d))
		if t < float(l["w"]) * 0.5 - 0.06 or t > L - float(l["w"]) * 0.5 + 0.06 or off > float((l["o"] as Dictionary).get("deep", 1.8)) * 0.5 + 0.6:
			continue
		if _nearest(r["poly"], p, float(l["w"])) != _edge(r["poly"], a, b):
			continue
		var how := "secret" if l["kind"] == "secret" else str(l["who"])
		var op: Dictionary = (DOORS[how] as Dictionary).duplicate()
		op.merge(((st.get("door", {}) as Dictionary).get(how, {}) as Dictionary), true)
		op.merge(((st.get("at", {}) as Dictionary).get(l["to"], {}) as Dictionary), true)
		var X := Vector2(fr.basis.x.x, fr.basis.x.z)
		op["s"] = (p - Vector2(fr.origin.x, fr.origin.z)).dot(X)
		op["w"] = float(op.get("w", l["w"]))
		op["h"] = float(op.get("h", l["h"]))
		if (l["o"] as Dictionary).has("at_y"):
			op["y"] = float(l["o"]["at_y"]) - float((_by[r["id"]] as Dictionary)["y"])
			op["door"] = true
		op["deep"] = float(op.get("deep", maxf(off, 0.12)))
		if str(l["kind"]) == "door" and _pinched(op):
			op["head"] = "flat"
		op["link"] = l
		op["slack"] = Vector2(maxf(0.0, (float(l["w"]) - float(op["w"])) * 0.5), maxf(0.0, float(l["h"]) - float(op["h"])))      # (the way is wider or higher than it is cut here: cd_kit.gd _collar)
		out.append(op)
		if str(l["kind"]) in ["door", "secret", "arch"]:
			cut_doors.append([l, str(r["id"]), fr, op])
	return out


## an arch so low and narrow that no leaf one can go under would find room in it has a lintel instead
static func _pinched(op: Dictionary) -> bool:
	var head := str(op["head"])
	if head in ["flat", "trap", "step"]:
		return false
	var h: float = op["h"]
	var y := maxf(h - Cd.rise_of(head, op["w"]), minf(2.1, h - 0.2))
	return Cd._across_y(Cd.outline("persian" if head == "cusp" else head, op["w"], h, 10), y).y < 0.45


static func _edge(poly: PackedVector2Array, a: Vector2, b: Vector2) -> int:
	for j in poly.size():
		if poly[j].distance_to(a) < 1e-3 and poly[(j + 1) % poly.size()].distance_to(b) < 1e-3:
			return j
	return -1


static func _nearest(poly: PackedVector2Array, p: Vector2, w: float) -> int:
	var best := -1
	var least := INF
	for j in poly.size():
		var a := poly[j]
		var b := poly[(j + 1) % poly.size()]
		var L := a.distance_to(b)
		var d := (b - a) / L
		var t := (p - a).dot(d)
		if t < w * 0.5 - 0.06 or t > L - w * 0.5 + 0.06:
			continue
		var off := absf((p - a).cross(d))
		if off < least:
			least = off
			best = j
	return best


## how much of the wall an opening takes on each side of its middle, orders and all
static func half(op: Dictionary) -> float:
	var g := float(op["w"]) * 0.5
	for q: Array in op.get("orders", []):
		g += float(q[0])
	return g


## the lengths of a wall L long that are free between the heights y0 and y1
static func clear_of(L: float, ops: Array, y0: float, y1: float, m := 0.12) -> Array:
	var cut: Array = []
	for op: Dictionary in ops:
		var lo := float(op.get("y", 0.0)) - 0.1
		if lo < y1 and lo + float(op["h"]) + 0.3 > y0:
			cut.append(Vector2(float(op["s"]) - half(op) - m, float(op["s"]) + half(op) + m))
	return Cd._sub([Vector2(0, L)], cut)


# ------------------------------------------------------------------ walls
static var tall := PackedStringArray()      # (doors that are higher than the wall they are cut in: tests/citadel_words_test.gd wants none)
## all the walls of a room. o: win: {edge: [op...]} (windows: `open`: the sun comes in; `lamp`: [colour, energy, range] the daylight it gives), more: {edge:
## [op...]}, only: [edges], keep: {edge: [[x, w, y, h]...]} (where no unit goes: a stair stands there), t (the colliders), y1. Returns [{a, b, L, fr, ops, h}...] an edge
static func walls(z: Node3D, r: Dictionary, st: Dictionary, o := {}) -> Array:
	var k: Cd = z.k
	var poly: PackedVector2Array = r["poly"]
	var y0: float = r["y"]
	var h: float = o.get("h", st.get("wall_h", r["h"]))
	var out: Array = []
	for j in poly.size():
		var a := poly[j]
		var b := poly[(j + 1) % poly.size()]
		var L := a.distance_to(b)
		var fr := Cd.wall_frame(a, b, r["c"], y0)
		var e := {"a": a, "b": b, "L": L, "fr": fr, "ops": [], "h": h}
		out.append(e)
		if (o.has("only") and not (o["only"] as Array).has(j)):
			continue
		var ops: Array = doors(r, a, b, st)
		for op: Dictionary in ops:
			if float(op.get("y", 0.0)) + float(op["h"]) > h - 0.02:
				tall.append("%s: the way to %s is %.2f m high, its wall %.2f" % [r["id"], op["link"]["to"], op["h"], h])
		for w: Dictionary in (o.get("win", {}) as Dictionary).get(j, []):
			var op: Dictionary = (st.get("win", {}) as Dictionary).duplicate()
			op.merge(w, true)
			op["s"] = L * 0.5 + float(op.get("x", 0.0))
			op["window"] = true
			if not op.has("y"):
				op["y"] = 1.0
			ops.append(op)
		for w: Dictionary in (o.get("more", {}) as Dictionary).get(j, []):
			var op := w.duplicate()
			op["s"] = L * 0.5 + float(op.get("x", 0.0))
			ops.append(op)
		var units: Array = [] if (o.get("bare", []) as Array).has(j) else st.get("wall", [])
		var full := ops.duplicate()
		for q: Array in (o.get("keep", {}) as Dictionary).get(j, []):
			full.append({"s": L * 0.5 + float(q[0]), "w": q[1], "y": q[2], "h": q[3]})
		var set_: Array = place(L, full, units)
		if not (o.get("bare", []) as Array).has(j):      # (a second row of them higher up)
			set_.append_array(place(L, full, st.get("wall2", [])))
		for u: Dictionary in set_:
			if str(u["what"]) == "niche" or str(u["what"]) == "blind":
				ops.append(u)
		e["ops"] = ops
		var bands: Array = []
		var each: Dictionary = (st["each"] as Array)[j] if st.has("each") else {}      # (a band that is of another stuff on every wall: {its key: this wall's})
		for q: Array in st["bands"]:
			var q2 := q.duplicate()
			q2[0] = float(q[0])
			q2[1] = minf(float(q[1]), h)
			q2[2] = each.get(q2[2], q2[2])
			if float(q2[1]) > float(q2[0]):
				bands.append(q2)
		for op: Dictionary in ops:      # (a door that is not to be seen goes in the wall's own stuffs: cd_doors.gd)
			if op.has("link") and str(op["link"]["kind"]) == "secret":
				op["bands"] = bands
		k.wall2(a, b, r["c"], 0.0, h, ops, bands, {"t": o.get("t", 0.5), "solid": false, "foot": y0})
		k.push(fr)
		k.walls_solid(L, 0.0, h, ops, o.get("t", 0.5))
		if not st.get("plain", false):
			for q: Array in bands:
				if FRAMES.has(str(q[2])) and float(q[1]) - float(q[0]) > 0.7:
					framed(k, L, float(q[0]), float(q[1]), ops, FRAMES[str(q[2])], q[3] if q.size() > 3 else 0.0)
		for u: Dictionary in set_:
			unit(z, k, u, h)
		if st.has("frieze"):
			var f: Dictionary = st["frieze"]
			if not (f.get("skip", []) as Array).has(j):
				# the letters stop at whatever opens in their height and go on behind it (2026-12-26: they had hung in the air across the arch of the Room of Gifts)
				var cuts: Array = []
				for op: Dictionary in ops:
					var line := Cd.hole(op)
					var lo := INF
					var hi := -INF
					for q in 5:
						var x := Cd._across_y(line, float(f["y"]) + float(f["h"]) * q / 4.0)
						if x.y > x.x:
							lo = minf(lo, x.x)
							hi = maxf(hi, x.y)
					if hi > lo:
						cuts.append(Vector2(lo - 0.10, hi + 0.10))
				var ids: Array = f["ids"]
				if ids[0] is Array:      # (each wall its own lines)
					ids = ids[j % ids.size()]
				var n := 0
				for s: Vector2 in Cd._sub([Vector2(0.0, L)], cuts):
					if s.y - s.x > 1.0:
						k.frieze(str(f.get("key", "ink.b")), ids.slice(n % ids.size()) + ids.slice(0, n % ids.size()), s.x, s.y - s.x, float(f["y"]), float(f["h"]), 0.012, {"gold": f.get("gold", "gilt"), "mark": f.get("mark", "wheel")})
					n += 1
		k.pop()
		for op: Dictionary in ops:
			if op.get("window", false):
				_window(z, fr, op)
		_shade(z, L, maxf(h, float(r["h"])) if st.has("ceil") else h, fr, ops)      # (up to the lid, however low the ceiling hangs: else the sun comes in between them)
	return out


## a strip with a picture (a `bo.*` border, `high` metres of it across) round an opening: from g0 to g1 outside its line, z before the wall, down to `foot`. The picture runs along the arch
static func border(k: Cd, op: Dictionary, key: String, g0: float, g1: float, z: float, foot: float, high := 0.32) -> void:
	var base := Cd.line_of(op)
	var a := Cd.grow(base, g1, false)
	var b := Cd.grow(base, g0, false)
	var gone := 0.0
	for j in a.size() - 1:
		var pa: Vector2 = a[j]
		var qa: Vector2 = a[j + 1]
		var pb: Vector2 = b[j]
		var qb: Vector2 = b[j + 1]
		if j == 0:
			pa.y = foot
			pb.y = foot
		if j == a.size() - 2:
			qa.y = foot
			qb.y = foot
		var n := maxi(1, roundi(pa.distance_to(qa) / 1.6))      # (long straight stretches in several pieces: a picture bends along the diagonal of what it is laid on)
		for i in n:
			var A0 := pa.lerp(qa, float(i) / n)
			var A1 := pa.lerp(qa, float(i + 1) / n)
			var B0 := pb.lerp(qb, float(i) / n)
			var B1 := pb.lerp(qb, float(i + 1) / n)
			var l := ((A0 + B0) * 0.5).distance_to((A1 + B1) * 0.5)
			k.piece_of(key, Vector3(B0.x, B0.y, z), Vector3(B1.x, B1.y, z), Vector3(A1.x, A1.y, z), Vector3(A0.x, A0.y, z), Rect2(gone, 0.0, l, high))
			gone += l


## A DADO OF TILE IS A CARPET ON A WALL (2026-12-27; it had run on behind every door like paper): each free stretch of it has a border of its own all round, whole tiles, and
## corners. In the wall's frame; ops: what is cut into the wall (the border stops at its outermost moulding); y0, y1 the dado's foot and head
const FRAMES := {"haft": "bo.turq", "kash": "bo.blue", "zell": "bo.blue", "mtur": "bo.blue", "lot.b": "bo.white", "zel.t": "bo.white", "zel.b": "bo.blue"}
static func framed(k: Cd, L: float, y0: float, y1: float, ops: Array, key: String, z := 0.0, w := 0.16) -> void:
	if not KFxSwitch.on("cd_framed"):
		return
	var cuts: Array = []
	for op: Dictionary in ops:
		var wide := 0.0
		for q: Array in op.get("orders", []):
			wide += float(q[0])
		var line := Cd.hole(op)
		var lo := INF
		var hi := -INF
		for q in 7:
			var x := Cd._across_y(line, lerpf(y0 + 0.01, y1 - 0.01, q / 6.0))
			if x.y > x.x:
				lo = minf(lo, x.x)
				hi = maxf(hi, x.y)
		if hi > lo:
			cuts.append(Vector2(lo - wide, hi + wide))
	var zz := z + 0.0035
	var strip := func(a: Vector2, along: Vector2, up: Vector2, l: float, n: int, u0: float) -> void:
		var b := a + along * l
		k.piece_of(key, Vector3(a.x, a.y, zz), Vector3(b.x, b.y, zz), Vector3(b.x + up.x * w, b.y + up.y * w, zz), Vector3(a.x + up.x * w, a.y + up.y * w, zz), Rect2(u0 * 0.16, 0.16, n * 0.16, 0.16))
	var j := 0
	for s: Vector2 in Cd._sub([Vector2(0.0, L)], cuts):
		var l := s.y - s.x - 2.0 * w
		var h := y1 - y0 - 2.0 * w
		if l < w:
			continue
		var n := maxi(1, roundi(l / w))
		var m := maxi(1, roundi(h / w))
		# (a wall's y runs up, and Vector2.DOWN is y = 1)
		strip.call(Vector2(s.x + w, y0), Vector2.RIGHT, Vector2.DOWN, l, n, j * 1.0)
		strip.call(Vector2(s.x + w, y1 - w), Vector2.RIGHT, Vector2.DOWN, l, n, j + 2.0)
		strip.call(Vector2(s.x + w, y0 + w), Vector2.DOWN, Vector2.LEFT, h, m, j + 1.0)
		strip.call(Vector2(s.y, y0 + w), Vector2.DOWN, Vector2.LEFT, h, m, j + 3.0)
		for q in 4:
			var c := Vector2(s.x if q % 2 == 0 else s.y - w, y0 if q < 2 else y1 - w)
			k.piece_of(key, Vector3(c.x, c.y, zz), Vector3(c.x + w, c.y, zz), Vector3(c.x + w, c.y + w, zz), Vector3(c.x, c.y + w, zz), Rect2(((q + j) % 4) * 0.16, 0.0, 0.16, 0.16))
		j += 1


## where the units go along a wall: as many as fit in each free length, evenly, the list's first in the middle and then turn about outward
static func place(L: float, ops: Array, units: Array) -> Array:
	var out: Array = []
	if units.is_empty():
		return out
	var most := 0.0
	var gap := 0.0
	var y0 := INF
	var y1 := 0.0
	for u: Dictionary in units:
		most = maxf(most, half(u) * 2.0)
		gap = maxf(gap, float(u.get("gap", 0.5)))
		y0 = minf(y0, float(u.get("y", 0.0)))
		y1 = maxf(y1, float(u.get("y", 0.0)) + float(u["h"]))
	for s: Vector2 in clear_of(L, ops, y0, y1):
		var F := s.y - s.x
		var n := floori((F - gap * 0.6) / (most + gap))
		if n < 1:
			continue
		for q in n:
			var u: Dictionary = (units[roundi(absf(q - (n - 1) * 0.5) - 0.25) % units.size()] as Dictionary).duplicate()
			u["s"] = s.x + F * (q + 0.5) / n
			u["shut"] = true
			u["of"] = n
			u["i"] = q      # (not `n`: that is how fine its arch is)
			out.append(u)
	return out


## what stands on the wall at one of those places (in the wall's frame, its foot the floor). A niche has been cut already
static func unit(z: Node3D, k: Cd, u: Dictionary, h: float) -> void:
	var s: float = u["s"]
	var y: float = u.get("y", 0.0)
	match str(u["what"]):
		"panel":      # a painted field in a moulded frame
			var l := Cd.line_of(u)
			if u.get("key", "") != "":
				k.plate(str(u["key"]), l, 0.006, {"pic": u.get("pic", false)})
			k.mould(str(u.get("frame", "gilt")), l, Cd.prof_rope(u.get("fw", 0.07), u.get("fd", 0.035)), true)
		"blind":      # a shallow arch filled with one stuff (an op: `fill`, `fill_d`, `orders`): the wall has it already
			pass
		"part":      # something made for the wall, its foot at y: `part` a name, or a list to take in turn
			var nm: Variant = u["part"]
			k.put(str(nm[int(u.get("i", 0)) % (nm as Array).size()]) if nm is Array else str(nm), Transform3D(Basis.IDENTITY, Vector3(s, y, 0.0)))
		"hang":
			var w: float = u["w"]
			var key: String = z.mats.call("pic", u["key"], w, float(u["h"]))
			k.put(Parts.hanging(k, key, w, u["h"], u.get("rod", "gilt"), u.get("way", 0.0)), Transform3D(Basis.IDENTITY, Vector3(s, y, 0.0)))
	if u.has("lamp"):
		var q: Array = u["lamp"]      # [part, colour, energy, range, y, z]
		var at := (k.xf as Transform3D) * Vector3(s, q[4], q[5])
		k.put(str(q[0]), Transform3D(Basis.IDENTITY, Vector3(s, q[4], q[5])))
		z.omni(at + Vector3(0, 0.12, 0), q[1], q[2], q[3], {"role": "eve", "by": 0.7} if u.get("eve", false) else {})


## a window's own light: a panel of daylight just inside its glass; and what the sun may pass
static func _window(z: Node3D, fr: Transform3D, op: Dictionary) -> void:
	var pane := {"p": z.transform * (fr * Vector3(op["s"], float(op["y"]), 0.0)), "n": (z.transform.basis * -fr.basis.z), "w": op["w"], "h": op["h"], "head": op["head"], "fill": op.get("fill", "")}
	(z.panes as Array).append(pane)      # (tools/dump_panes.gd writes them down for the walls outside: cd_z_shells.gd)
	if op.has("lamp"):
		var q: Array = op["lamp"]
		var deep := float(op.get("fill_d", float(op.get("deep", 0.4)) * 0.7))
		z.area(fr * Vector3(op["s"], float(op["y"]) + float(op["h"]) * 0.5, -deep + 0.04), fr.basis.z, float(op["w"]) * 0.9, float(op["h"]) * 0.86, q[0], q[1], q[2], {"role": "day", "spec": 0.08, "fog": q[3] if q.size() > 3 else 0.6})


## what keeps the sun off a wall's back (cd_zone.gd `sh`): a face that looks outward half a metre behind it, cut where one goes or sees through
static func _shade(z: Node3D, L: float, h: float, fr: Transform3D, ops: Array) -> void:
	var s: Cd = z.sh
	var holes: Array = []
	for op: Dictionary in ops:
		if op.has("niche") or op.has("fill") and not op.get("open", false):
			continue
		holes.append(Cd.line_of(op))
	s.push(fr)
	s.skin("shade", -0.4, L + 0.4, -0.4, h + 0.5, holes, -0.5, {"back": true})
	s.pop()


static func shade_top(z: Node3D, poly: PackedVector2Array, y: float) -> void:
	(z.sh as Cd).flat("shade", Cd.inset(poly, -0.52), y, true)


# ------------------------------------------------------------------ floors
static func floor_(z: Node3D, r: Dictionary, f: Dictionary) -> void:
	var k: Cd = z.k
	var y: float = r["y"]
	var p: PackedVector2Array = r["poly"]
	var a := p
	var laid: String = sawn(z, str(f["key"])) if f.get("sawn", true) and not f.has("dots") else str(f["key"])
	for b: Array in f.get("border", []):
		var q := Cd.inset(a, b[0])
		k.band(str(b[1]), a, q, y)
		a = q
	var c: Vector2 = r["c"]
	# (the same stone once more, a finger under it and a hand wider: where a floor's long edge meets a wall made of many pieces there are cracks finer than a hair, and
	# the sky shone through them, a row of white dots along the foot of every dark wall)
	if KFxSwitch.on("cd_under"):
		for q: PackedVector2Array in cut(Cd.inset(p, -0.15), f.get("wells", [])):
			k.flat(str(f["key"]), q, y - 0.012, true, f.get("uo", Vector2.ZERO))
	var hole := PackedVector2Array()
	if f.has("pic"):
		var q: Array = f["pic"]
		var at := c + Vector2(q[4] if q.size() > 4 else 0.0, q[5] if q.size() > 5 else 0.0)
		hole = shape(str(q[3]), q[1], q[2], at)
		var pk: String = z.mats.call("pic", q[0], q[1], q[2], {"metres": true})
		k.flat(pk, hole, y, true, Vector2(q[1], q[2]) * 0.5 - at)
		if q.size() <= 6 or q[6]:
			k.band(str(f.get("rim", "brass")), Cd.scaled(hole, 1.0 + 0.10 / (float(q[1]) * 0.5), at), hole, y + 0.0015)
	if f.has("wells"):      # holes a stair goes down by
		var holes: Array = (f["wells"] as Array).duplicate()
		if not hole.is_empty():
			holes.append(hole)
		if f.has("dots"):
			_dotted(k, a, holes, f, y)
		else:
			for q: PackedVector2Array in cut(a, holes):
				k.flat(laid, q, y, true, f.get("uo", Vector2.ZERO))
		for q: PackedVector2Array in cut(p, f["wells"]):
			k.sol_floor(q, y)
		return
	flat_hole(k, laid, a, hole, y, true, f.get("uo", Vector2.ZERO))
	k.sol_floor(p, y)


## a polished stone, as a floor, is laid in slabs (cd_mats.gd "laid."); the same key for whatever is no polished stone or is laid already
static func sawn(z: Node3D, key: String) -> String:
	if not KFxSwitch.on("cd_slabs"):
		return key
	var s: Dictionary = z.mats.call("spec", key)
	var lib: String = s.get("lib", "")
	if s.has("cs") or s.has("s") or s.has("mat"):
		return key
	for q: String in ["stone.marble", "stone.travertine", "stone.soapstone", "stone.basalt.polished", "stone.onyx", "stone.porphyry", "stone.nephrite", "stone.amazonite", "stone.lapis", "rock.marble.white"]:
		if lib.begins_with(q) and not lib.contains("ashlar"):
			return "laid." + key
	return key


## "dots": [size, [keys]]: large slabs with their corners cut off, and where four of them meet a small stone of another kind. The grain of every other slab lies across
static func _dotted(k: Cd, poly: PackedVector2Array, holes: Array, f: Dictionary, y: float) -> void:
	var size: float = f["dots"][0]
	var small: Array = f["dots"][1]
	const G := 0.0022
	var b := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		b = b.expand(p)
	for q: PackedVector2Array in cut(poly, holes):
		k.flat("pt.#3d362c", q, y - 0.0035)
	var nx := maxi(1, roundi(b.size.x / size))
	var nz := maxi(1, roundi(b.size.y / size))
	var s := Vector2(b.size.x / nx, b.size.y / nz)
	var e := size * 0.16
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var lay := func(key: String, l: PackedVector2Array, uo: Vector2, across: bool) -> void:
		var list: Array = Geometry2D.intersect_polygons(poly, l)
		for h: PackedVector2Array in holes:
			var next: Array = []
			for q: PackedVector2Array in list:
				next.append_array(Geometry2D.clip_polygons(q, h))
			list = next
		for q: PackedVector2Array in list:
			if absf(Cd.area2(q)) < 4e-4:
				continue
			if across:
				var t := PackedVector2Array()
				for p in q:
					t.append(Vector2(-p.y, p.x))
				k.push(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3.ZERO))
				k.flat(key, t, y, true, uo)
				k.pop()
			else:
				k.flat(key, q, y, true, uo)
	for i in nx + 1:
		for j in nz + 1:
			var a := b.position + Vector2(s.x * i, s.y * j)
			lay.call(str(small[(i + j) % small.size()]), PackedVector2Array([a + Vector2(0, -e + G), a + Vector2(e - G, 0), a + Vector2(0, e - G), a + Vector2(-e + G, 0)]), Vector2(rng.randf(), rng.randf()) * 7.0, false)
			if i < nx and j < nz:
				var c := a + s
				lay.call(str(f["key"]), PackedVector2Array([Vector2(a.x + e, a.y + G), Vector2(c.x - e, a.y + G), Vector2(c.x - G, a.y + e), Vector2(c.x - G, c.y - e), Vector2(c.x - e, c.y - G), Vector2(a.x + e, c.y - G),
					Vector2(a.x + G, c.y - e), Vector2(a.x + G, a.y + e)]), Vector2(rng.randf(), rng.randf()) * 9.0, (i + j) % 2 == 1)


static func shape(kind: String, w: float, h: float, c: Vector2) -> PackedVector2Array:
	match kind:
		"round":
			return Cd.ring(48, w * 0.5, c)
		"oct":
			return Cd.ring(8, w * 0.5 / cos(PI / 8), c, PI / 8)
		"star":
			var p := PackedVector2Array()
			for j in 16:
				var a := TAU * j / 16
				p.append(c + Vector2(cos(a), sin(a)) * w * 0.5 * (1.0 if j % 2 == 0 else 0.765))
			return p
	return Cd.rect2(c.x - w * 0.5, c.y - h * 0.5, c.x + w * 0.5, c.y + h * 0.5)


## A WALL THAT GOES ROUND, seen from within: radius r about c, from s0 to s1 along the arc (s runs from the angle a0 on, to the right as one looks at it), y0 to y1; the holes are outlines in
## (s, y). It is cut in upright strips, and its light goes round with it
static func bent(k: Cd, key: String, c: Vector2, r: float, a0: float, s0: float, s1: float, y0: float, y1: float, holes: Array, step := 0.30) -> void:
	var n := maxi(1, ceili((s1 - s0) / step))
	var boxes: Array = []
	for h: PackedVector2Array in holes:
		var b := Rect2(h[0], Vector2.ZERO)
		for p in h:
			b = b.expand(p)
		boxes.append(b)
	for i in n:
		var u0 := lerpf(s0, s1, float(i) / n)
		var u1 := lerpf(s0, s1, float(i + 1) / n)
		var strip := Rect2(u0, y0, u1 - u0, y1 - y0)
		var mine: Array = []
		for q in holes.size():
			if (boxes[q] as Rect2).intersects(strip):
				mine.append(holes[q])
		var am := a0 + (u0 + u1) * 0.5 / r
		for poly: PackedVector2Array in cut(Cd.rect2(u0, y0, u1, y1), mine):
			var tri := Geometry2D.triangulate_polygon(poly)
			for t in range(0, tri.size(), 3):
				var pts := PackedVector3Array()
				for e in 3:
					var p := poly[tri[t + e]]
					var a := a0 + p.x / r
					pts.append(Vector3(c.x + cos(a) * r, p.y, c.y + sin(a) * r))
				var bf = k.buf(key)
				var from: int = bf.v.size()
				k.face(key, pts, Vector3(-cos(am), 0.0, -sin(am)))
				for e in range(from, bf.v.size()):
					var w: Vector3 = k.xf.affine_inverse() * (bf.v[e] as Vector3)
					bf.n[e] = (k.xf.basis * Vector3(c.x - w.x, 0.0, c.y - w.z)).normalized()


## a polygon less some holes, in pieces without holes in them
static func cut(poly: PackedVector2Array, holes: Array) -> Array:
	var out: Array = [poly]
	for h: PackedVector2Array in holes:
		var b := Rect2(h[0], Vector2.ZERO)
		for p in h:
			b = b.expand(p)
		var c := b.get_center()
		var next: Array = []
		for a: PackedVector2Array in out:
			for s in 2:
				for part: PackedVector2Array in Geometry2D.intersect_polygons(a, Cd.rect2(-1e3 if s == 0 else c.x, -1e3, c.x if s == 0 else 1e3, 1e3)):
					for q: PackedVector2Array in Geometry2D.clip_polygons(part, h):
						if absf(Cd.area2(q)) > 1e-4:
							next.append(q)
		out = next
	return out


## a level face with a hole in it (cut through the hole's middle, so that no piece has one)
static func flat_hole(k: Cd, key: String, poly: PackedVector2Array, hole: PackedVector2Array, y: float, up := true, uo := Vector2.ZERO) -> void:
	if hole.is_empty():
		k.flat(key, poly, y, up, uo)
		return
	var b := Rect2(hole[0], Vector2.ZERO)
	for p in hole:
		b = b.expand(p)
	var c := b.get_center()
	for s in 2:
		var side := Cd.rect2(-1e3 if s == 0 else c.x, -1e3, c.x if s == 0 else 1e3, 1e3)
		for part: PackedVector2Array in Geometry2D.intersect_polygons(poly, side):
			for q: PackedVector2Array in Geometry2D.clip_polygons(part, hole):
				if absf(Cd.area2(q)) > 1e-4:
					k.flat(key, q, y, up, uo)


# ------------------------------------------------------------------ cornices
## under the ceiling at y: returns the line the ceiling starts from. c: {honey: [keys], edge, span, tiers, wide, hi, out} or {steps: key, n, dx, dy, gold}
## or {mould: key, h, d}
static func cornice(k: Cd, poly: PackedVector2Array, y: float, c: Dictionary) -> PackedVector2Array:
	if c.has("honey"):
		var t: int = c.get("tiers", 3)
		var hi: float = c.get("hi", 0.36)
		var foot := y - t * hi
		k.sweep(str(c.get("edge", "gilt")), poly, PackedVector2Array([Vector2(0.0, -0.10), Vector2(0.035, -0.08), Vector2(0.035, -0.02), Vector2(0.0, 0.0)]), foot, {"closed": true})
		return k.honey(c["honey"], str(c.get("edge", "gilt")), poly, foot, t, c.get("wide", 0.44), hi, c.get("out", 0.21), {"closed": true, "span": c.get("span", "")})
	if c.has("steps"):
		var n: int = c.get("n", 3)
		var dx: float = c.get("dx", 0.14)
		var dy: float = c.get("dy", 0.16)
		for j in n:
			k.sweep(str((c["steps"] as Array)[j % (c["steps"] as Array).size()]), poly, PackedVector2Array([Vector2(dx * j, 0), Vector2(dx * (j + 1), 0), Vector2(dx * (j + 1), dy)]), y - dy * (n - j), {"closed": true})
			if c.has("gold"):
				k.sweep(str(c["gold"]), poly, PackedVector2Array([Vector2(dx * (j + 1), dy * 0.35), Vector2(dx * (j + 1) + 0.018, dy * 0.42), Vector2(dx * (j + 1) + 0.018, dy * 0.58), Vector2(dx * (j + 1), dy * 0.65)]), y - dy * (n - j), {"closed": true})
		return Cd.inset(poly, dx * n)
	if c.has("mould"):
		var h: float = c.get("h", 0.3)
		var d: float = c.get("d", 0.18)
		k.sweep(str(c["mould"]), poly, PackedVector2Array([Vector2(0, -h), Vector2(d * 0.25, -h * 0.92), Vector2(d * 0.25, -h * 0.7), Vector2(d * 0.75, -h * 0.35), Vector2(d, -h * 0.28), Vector2(d, 0)]), y, {"closed": true})
		return Cd.inset(poly, d)
	return poly


# ------------------------------------------------------------------ ceilings
## over `top` (the cornice's line) at y
static func ceiling(z: Node3D, r: Dictionary, top: PackedVector2Array, y: float, c: Dictionary) -> void:
	var k: Cd = z.k
	var b := Rect2(top[0], Vector2.ZERO)
	for p in top:
		b = b.expand(p)
	var m := b.get_center()
	match str(c.get("k", "flat")):
		"none":
			return
		"flat":
			var a := top
			for q: Array in c.get("border", []):
				var i := Cd.inset(a, q[0])
				k.band(str(q[1]), a, i, y - 0.002, false)
				a = i
			var hole := PackedVector2Array()
			if c.has("pic"):
				var q: Array = c["pic"]
				hole = shape(str(q[3]), q[1], q[2], m)
				k.flat(str(z.mats.call("pic", q[0], q[1], q[2], {"metres": true})), hole, y, false, Vector2(float(q[1]) * 0.5 - m.x, float(q[2]) * 0.5 + m.y))
				k.sweep(str(c.get("rim", "gilt")), hole, PackedVector2Array([Vector2(0.05, 0.0), Vector2(0.05, -0.05), Vector2(-0.02, -0.07), Vector2(-0.07, -0.05), Vector2(-0.07, 0.0)]), y, {"closed": true})
			flat_hole(k, str(c["key"]), a, hole, y, false)
		"mirror":      # little mirrors in gilt plaster, a lattice of gilt stars over them
			k.flat(str(c.get("key", "mi.h")), top, y, false)
			var n := maxi(2, roundi(b.size.x / float(c.get("cell", 1.6))))
			var n2 := maxi(2, roundi(b.size.y / float(c.get("cell", 1.6))))
			for j in n + 1:
				var x := b.position.x + b.size.x * j / n
				k.bx(str(c.get("gold", "gilt")), x - 0.03, y - 0.05, b.position.y, x + 0.03, y + 0.01, b.end.y, 0.0, "tns")
			for j in n2 + 1:
				var x := b.position.y + b.size.y * j / n2
				k.bx(str(c.get("gold", "gilt")), b.position.x, y - 0.052, x - 0.03, b.end.x, y + 0.01, x + 0.03, 0.0, "tew")
		"coffer":
			var s: float = c.get("cell", 1.5)
			var n := maxi(1, roundi(b.size.x / s))
			var n2 := maxi(1, roundi(b.size.y / s))
			var w := b.size.x / n
			var d := b.size.y / n2
			var keys: Array = c["keys"]      # [the beams, the steps, the field, the star]
			var nm := "coffer_%s_%d_%d" % [str(keys), roundi(w * 100), roundi(d * 100)]
			if not k.has_part(nm):
				var p := k.piece(nm)
				var e := Cd.rect2(-w * 0.5, -d * 0.5, w * 0.5, d * 0.5)
				var e1 := Cd.inset(e, 0.09)
				p.band(str(keys[0]), e, e1, -0.22, false)
				var up: float = c.get("deep", 0.36)
				p.sweep(str(keys[0]), e1, PackedVector2Array([Vector2(0, -0.22), Vector2(0, -0.10), Vector2(0.10, -0.10), Vector2(0.10, 0.02)]), 0.0, {"closed": true})
				p.sweep(str(keys[1]), e1, PackedVector2Array([Vector2(0.10, 0.02), Vector2(0.20, 0.02), Vector2(0.20, up - 0.22)]), 0.0, {"closed": true})
				p.flat(str(keys[2]), Cd.inset(e1, 0.20), up - 0.22, false)
				if keys.size() > 3:
					var sr := minf(w, d) * 0.22
					var star := shape("star", sr * 2.0, sr * 2.0, Vector2.ZERO)
					p.taper(str(keys[3]), Cd.scaled(star, 0.45), up - 0.31, star, up - 0.222, {"bot": true, "top": false})
			for i in n:
				for j in n2:
					k.put(nm, Transform3D(Basis.IDENTITY, Vector3(b.position.x + w * (i + 0.5), y, b.position.y + d * (j + 0.5))))
		"beams":      # painted beams the short way, boards over them, a carved bracket under each end
			var along := b.size.x > b.size.y      # (the room is longer in x: the beams run in z)
			var L := b.size.y if along else b.size.x
			var M := b.size.x if along else b.size.y
			var bw: float = c.get("w", 0.20)
			var bh: float = c.get("h", 0.28)
			var n := maxi(2, roundi(M / float(c.get("gap", 1.05))))
			var key: String = c.get("beam", "lq.cr")
			var wells: Array = []      # (as boxes: along the beams from x to y, across them from z to w)
			for w2: PackedVector2Array in c.get("wells", []):
				var bb := Rect2(w2[0], Vector2.ZERO)
				for p2 in w2:
					bb = bb.expand(p2)
				wells.append(Vector4(bb.position.y - m.y, bb.end.y - m.y, bb.position.x, bb.end.x) if along else Vector4(bb.position.x - m.x, bb.end.x - m.x, bb.position.y, bb.end.y))
			for j in n:
				var u := (j + 0.5) / n
				var across := b.position.x + b.size.x * u if along else b.position.y + b.size.y * u
				var free: Array = [Vector2(-L * 0.5, L * 0.5)]
				for w4: Vector4 in wells:
					if across > w4.z - bw * 0.5 and across < w4.w + bw * 0.5:
						free = Cd._sub(free, [Vector2(w4.x - bw, w4.y + bw)])
				for f: Vector2 in free:
					if f.y - f.x > 0.35:
						var at := Vector3(across, y, m.y + (f.x + f.y) * 0.5) if along else Vector3(m.x + (f.x + f.y) * 0.5, y, across)
						k.put(_beam(k, key, f.y - f.x, bw, bh, c, f.x <= -L * 0.5 + 0.01, f.y >= L * 0.5 - 0.01), Transform3D(Basis(Vector3.UP, -PI * 0.5) if along else Basis.IDENTITY, at))
			for w4: Vector4 in wells:      # the timbers round a stair's well, that carry the cut ends
				for s2 in 2:
					var v := w4.x - bw * 0.5 if s2 == 0 else w4.y + bw * 0.5
					if absf(v) < L * 0.5 - bw:
						var q0 := Vector3(maxf(w4.z - bw, b.position.x), y, m.y + v) if along else Vector3(m.x + v, y, maxf(w4.z - bw, b.position.y))
						var q1 := Vector3(minf(w4.w + bw, b.end.x), y, m.y + v) if along else Vector3(m.x + v, y, minf(w4.w + bw, b.end.y))
						var hb := Vector3(0, 0, bw * 0.5) if along else Vector3(bw * 0.5, 0, 0)
						k.bx(key, q0.x - hb.x, y - bh - 0.02, q0.z - hb.z, q1.x + hb.x, y + 0.01, q1.z + hb.z, 0.0, "t")
					var a := w4.z - bw * 0.5 if s2 == 0 else w4.w + bw * 0.5
					var lo := b.position.x if along else b.position.y
					if a > lo + bw and a < lo + M - bw:
						if along:
							k.bx(key, a - bw * 0.5, y - bh, maxf(m.y + w4.x, b.position.y), a + bw * 0.5, y + 0.01, minf(m.y + w4.y, b.end.y), 0.0, "tns")
						else:
							k.bx(key, maxf(m.x + w4.x, b.position.x), y - bh, a - bw * 0.5, minf(m.x + w4.y, b.end.x), y + 0.01, a + bw * 0.5, 0.0, "tew")
			for q: PackedVector2Array in cut(top, (c.get("wells", []) as Array) + (c.get("open", []) as Array)):      # ("open": there are beams there, and no boards)
				k.flat(str(c["board"]), q, y, false)
		"tent":
			k.tent(c["keys"], top, y, m, c.get("h", 1.6), c.get("sag", 0.35), c.get("split", 2), c.get("ring", 0.25))
			var R := float(c.get("ring", 0.25))      # (and a boss under the ring they are gathered in)
			k.lathe_at(str(c.get("rim", "gilt")), m, PackedVector2Array([Vector2(0.0, y + float(c.get("h", 1.6)) - 0.20), Vector2(0.030, y + float(c.get("h", 1.6)) - 0.17), Vector2(0.045, y + float(c.get("h", 1.6)) - 0.11), Vector2(R * 0.72, y + float(c.get("h", 1.6)) - 0.075), Vector2(R + 0.05, y + float(c.get("h", 1.6)) - 0.045), Vector2(R + 0.05, y + float(c.get("h", 1.6)) + 0.02), Vector2(0.0, y + float(c.get("h", 1.6)) + 0.03)]), 24)
			k.sweep(str(c.get("rim", "gilt")), top, PackedVector2Array([Vector2(0, -0.10), Vector2(0.05, -0.08), Vector2(0.05, 0.02)]), y, {"closed": true})
			shade_top(z, r["poly"], r["y"] + r["h"] + 0.4)
			return
		"vault":      # a pointed barrel along the longer side, ribbed; its two end walls go up into it
			var along := b.size.y >= b.size.x
			var a := (b.size.x if along else b.size.y) * 0.5
			var Z := (b.size.y if along else b.size.x) * 0.5
			var kind: String = c.get("kind", "persian")
			k.push(Transform3D(Basis.IDENTITY if along else Basis(Vector3.UP, PI * 0.5), Vector3(m.x, 0, m.y)))
			var press: float = c.get("press", 1.0)
			k.barrel(str(c["key"]), kind, a, y, -Z, Z, {"press": press})
			var l := Cd._vault_line(kind, a, y, 8, press)
			var n := maxi(1, roundi(Z * 2.0 / float(c.get("gap", 2.4))))
			for j in (n + 1 if c.get("ribs", true) else 0):
				var zz := clampf(-Z + 2.0 * Z * j / n, -Z + 0.12, Z - 0.12)
				var q := PackedVector3Array()
				var nr := PackedVector3Array()
				for i in l.size():
					q.append(Vector3(l[i].x, l[i].y, zz))
					nr.append(Cd.on_vault(l, l[i].x)[1])
				k.strap(str(c.get("rib", "gilt")), q, nr, c.get("rw", 0.22), c.get("rd", 0.12))
			for s: float in ([-1.0, 1.0] if str(c.get("end", c["key"])) != "" else []):      # ("": the end walls go up into it themselves)
				k.push(Transform3D(Basis(Vector3.UP, 0.0 if s < 0 else PI), Vector3(0, 0, s * Z)))
				k.plate(str(c.get("end", c["key"])), l, 0.0)
				k.pop()
			k.pop()
			shade_top(z, r["poly"], y + Cd.rise_of(kind, a * 2.0) * press + 0.5)
			return
		"dome":
			dome_over(z, top, y, c)
			return
	shade_top(z, r["poly"], r["y"] + r["h"] + 0.45)


## a painted beam L long (x), a gilt line along its cheeks, a stepped bracket under each end that rests on a wall
static func _beam(k: Cd, key: String, L: float, bw: float, bh: float, c: Dictionary, west: bool, east: bool) -> String:
	var nm := "beam_%s_%d_%d_%d%d" % [key, roundi(L * 100), roundi(bw * 100), int(west), int(east)]
	if k.has_part(nm):
		return nm
	var p := k.piece(nm)
	p.bx(key, -L * 0.5, -bh, -bw * 0.5, L * 0.5, 0.01, bw * 0.5, 0.0, "tew")
	var g: String = c.get("gold", "gilt")
	for s: float in [-1.0, 1.0]:
		p.bx(g, -L * 0.5, -bh * 0.62, s * bw * 0.5 - (0.0 if s > 0 else 0.008), L * 0.5, -bh * 0.38, s * bw * 0.5 + (0.008 if s > 0 else 0.0), 0.0, "ew" + ("n" if s > 0 else "s"))
		if not (west if s < 0.0 else east):
			continue
		for j in 3:
			var x0 := L * 0.5 - 0.62 + 0.17 * j
			p.bx(str(c.get("bracket", "lq.bl")), minf(s * x0, s * L * 0.5), -bh - 0.09 * (j + 1), -bw * 0.42, maxf(s * x0, s * L * 0.5), -bh - 0.09 * j, bw * 0.42, 0.0, "t" + ("e" if s > 0 else "w"))
			p.bx(g, minf(s * x0, s * (x0 - 0.012)), -bh - 0.09 * (j + 1), -bw * 0.42, maxf(s * x0, s * (x0 - 0.012)), -bh - 0.09 * j, bw * 0.42, 0.0, "t" + ("e" if s > 0 else "w"))
	return nm


## a dome over a square or any room: the ceiling round it, a ring of cells, a drum with little windows, the dome. c: r, keys (its gores), gores, soffit, ring
## (the cells' keys), drum (its height), dkey, h (the dome's), rib, eye (what is at its crown), glow (light from the drum's windows), kind
static func dome_over(z: Node3D, top: PackedVector2Array, y: float, c: Dictionary) -> void:
	var k: Cd = z.k
	var b := Rect2(top[0], Vector2.ZERO)
	for p in top:
		b = b.expand(p)
	var m := b.get_center() + (c.get("off", Vector2.ZERO) as Vector2)
	var R: float = c["r"]
	var seg: int = c.get("seg", 48)
	var ring_: Array = c.get("ring", [])
	var t: int = c.get("tiers", 3)
	var hi: float = c.get("hi", 0.4)
	var out: float = c.get("out", 0.24)
	var r0 := R + (t * out if not ring_.is_empty() else 0.0)
	flat_hole(k, str(c["soffit"]), top, Cd.ring(seg, r0, m), y, false)
	var y1 := y
	if not ring_.is_empty():
		var rs := PackedFloat32Array()
		for j in t + 1:
			rs.append(r0 - out * j)
		k.honey_ring(ring_, str(c.get("edge", "gilt")), m, rs, y, hi, c.get("cells", maxi(12, roundi(TAU * r0 / (hi * 1.15)))), 0.0, TAU, {"span": c.get("span", "")})
		y1 = y + t * hi
	var dh: float = c.get("drum", 0.0)
	k.push(Transform3D(Basis.IDENTITY, Vector3(m.x, y1, m.y)))
	if dh > 0.0:
		k.lathe(str(c.get("dkey", c["soffit"])), PackedVector2Array([Vector2(R, 0), Vector2(R, dh)]), seg, 0.0, TAU, true)
		var g: String = c.get("gold", "gilt")
		k.lathe(g, PackedVector2Array([Vector2(R, 0.0), Vector2(R - 0.05, 0.03), Vector2(R - 0.05, 0.10), Vector2(R, 0.13)]), seg, 0.0, TAU, true)
		k.lathe(g, PackedVector2Array([Vector2(R, dh - 0.13), Vector2(R - 0.05, dh - 0.10), Vector2(R - 0.05, dh - 0.03), Vector2(R, dh)]), seg, 0.0, TAU, true)
		if c.has("glass"):
			var n: int = c.get("panes", 12)
			var w := TAU * R / n * 0.42
			var wh := dh * 0.66
			var art_: Array = c["glass"] if c["glass"] is Array else [c["glass"]]
			for j in n:
				var pk: String = z.mats.call("pic", art_[j % art_.size()], w, wh)
				var a := TAU * (j + 0.5) / n
				k.push(Cd.facing_in(a, dh * 0.17, R * cos(PI / seg) - 0.004))
				var l := Cd.outline("persian", w, wh, 5)
				k.plate(pk, l, 0.004, {"pic": true})
				k.mould(g, l, Cd.prof_rope(0.06, 0.05), true)
				k.pop()
	var prof := Cd.dome_prof(str(c.get("kind", "persian")), R, c.get("h", R * 0.95), 14)
	if c.has("cells_dome"):
		k.honey_dome(c["cells_dome"], str(c.get("edge", "gilt")), Vector2.ZERO, R, float(c.get("eye_r", 0.5)), dh, c.get("h", R * 0.95), c.get("dtiers", 7), c.get("dcells", 24), 0.0, TAU, {"span": c.get("span", ""), "hue": c.get("hue", Callable())})
	else:
		k.dome(c["keys"], Vector3(0, dh, 0), prof, c.get("gores", 16), {"inward": true, "rib": c.get("rib", "gilt"), "rw": c.get("rw", 0.09), "lobe": c.get("lobe", 0.0), "every": c.get("every", 1)})
	if c.has("eye"):      # a gilt boss, or a picture, at the crown
		var er: float = c.get("eye_r", 0.5)
		k.lathe(str(c["eye"]), PackedVector2Array([Vector2(0.0, -0.16), Vector2(er * 0.5, -0.10), Vector2(er, 0.02), Vector2(er * 1.06, 0.10)]), 32)
	k.pop()
	(z.sh as Cd).lathe_at("shade", m, PackedVector2Array([Vector2(R + 0.9, y - 0.1), Vector2(R + 0.9, y1 + dh + float(c.get("h", R)) * 0.6), Vector2(R * 0.5, y1 + dh + float(c.get("h", R)) + 0.9), Vector2(0.0, y1 + dh + float(c.get("h", R)) + 1.0)]), 24)
	flat_hole(z.sh, "shade", Cd.inset(top, -0.6), Cd.ring(24, R + 0.88, m), y + 0.3, true)


# ------------------------------------------------------------------ the whole of it
## a room from its style; returns its record with `walls` and `top`
static func dress(z: Node3D, rid: String, st: Dictionary, o := {}) -> Dictionary:
	var r := rec(z, rid)
	var h: float = st.get("wall_h", r["h"])
	if st.has("floor"):
		floor_(z, r, st["floor"])
	r["walls"] = walls(z, r, st, o)
	r["bands"] = st.get("bands", [])
	var top: PackedVector2Array = r["poly"]
	if st.has("corn"):
		top = cornice(z.k, top, r["y"] + h, st["corn"])
	r["top"] = top
	if st.has("ceil"):
		ceiling(z, r, top, r["y"] + h, st["ceil"])
	return r


## furniture by the room's own middle: [[key, x, z, yaw in degrees(, y, size)]...]
static func furnish(z: Node3D, r: Dictionary, list: Array, pal := {}) -> void:
	for q: Array in list:
		z.prop(str(q[0]), Vector3((r["c"] as Vector2).x + float(q[1]), float(r["y"]) + (float(q[4]) if q.size() > 4 else 0.0), (r["c"] as Vector2).y + float(q[2])), deg_to_rad(float(q[3])), float(q[5]) if q.size() > 5 else 1.0, pal)


static func p3(r: Dictionary, x: float, y: float, z_: float) -> Vector3:
	return Vector3((r["c"] as Vector2).x + x, float(r["y"]) + y, (r["c"] as Vector2).y + z_)
