extends RefCounted
## What people walk on round the Kettle's shore and inside Da-wò-hò, drawn from the laid town's `extras.shore`
## (settlements/battered-port/bp-shore.js; the lanes on the beach are strips like every lane, bp_town.gd build_streets):
##   decks    the vault's quays: a flagstone floor on basalt walls down to the bed, a coping and bollards along the water
##   channel  the boats' way out under the barracks' forecourt: an arch through those quays to the bolt-hole's mouth
##   walks    built walks, level across: the wharf's link round the shell's end, the causeways on the spits' necks; a stretch steeper
##            than one in four is steps
##   stairs   the boom towers' stairs: three flights between parapets on two arches, from the spit up to the tower's door
##   gate     the postern through the vault's wall to the south beach; doors: a framed doorway in the rock; blocks: plain boxes
## and the flights of steps a lot of the town is laid with (its `steps`: a walk in its piece's own frame).
## A record is drawn, nothing is placed here. Every piece is solid down to the bed or the ground it stands in, and its colliders are
## volumes (boxes and convex hulls). The walker's collider on steps is the slope through the middle of their treads (`tread_line`).

const RISER := 0.176
const STEEP := 0.25
const COPE := 0.45            # m: the coping's width

var T: RefCounted             # bp_town.gd: its mesh cells, boxes and colliders
var S: Dictionary = {}
var stats := {"decks": 0, "walks": 0, "stairs": 0, "steps": 0}


func _init(town: RefCounted) -> void:
	T = town
	var ex: Variant = (town.get("laid") as Dictionary).get("extras", {})
	S = (ex as Dictionary).get("shore", {}) if ex is Dictionary else {}


func build() -> void:
	var holes: Array = [_channel_planes()] if S.has("channel") else []
	for d: Dictionary in S.get("decks", []):
		_deck(d, holes)
	if S.has("channel"):
		_channel(S["channel"])
	for w: Dictionary in S.get("walks", []):
		_walk(w)
	for L: Dictionary in T.call("_plan_lots"):
		for s: Dictionary in L.get("steps", []):
			_walk(_on_lot(L, s))
	for s: Dictionary in S.get("stairs", []):
		_tower_stair(s)
	if S.has("gate"):
		_gate(S["gate"])
	for d: Dictionary in S.get("doors", []):
		_door(d)
	for b: Dictionary in S.get("blocks", []):
		_block(b)


# ------------------------------------------------------------------------------------------------------------ cutting
## the sides of a prism, a convex outline carried along `e`: [[normal, distance], ...], a point inside where n.p <= distance for all
static func prism(ring: PackedVector3Array, e: Vector3) -> Array:
	var c := Vector3.ZERO
	for p in ring:
		c += p
	c /= ring.size()
	var out: Array = []
	for i in ring.size():
		var n := (ring[(i + 1) % ring.size()] - ring[i]).cross(e).normalized()
		if n.dot(ring[i] - c) < 0.0:
			n = -n
		out.append([n, n.dot(ring[i])])
	return out


## a flat convex polygon less a convex volume (`planes` as prism() gives them): the polygons left of it, itself if they do not meet
static func less(poly: PackedVector3Array, planes: Array) -> Array:
	var out: Array = []
	var rest := poly
	for pl: Array in planes:
		var n: Vector3 = pl[0]
		var d: float = pl[1]
		var inside := PackedVector3Array()
		var beyond := PackedVector3Array()
		for i in rest.size():
			var p := rest[i]
			var q := rest[(i + 1) % rest.size()]
			var dp := n.dot(p) - d
			var dq := n.dot(q) - d
			if dp <= 0.0:
				inside.append(p)
			if dp >= 0.0:
				beyond.append(p)
			if (dp < 0.0 and dq > 0.0) or (dp > 0.0 and dq < 0.0):
				var x := p.lerp(q, dp / (dp - dq))
				inside.append(x)
				beyond.append(x)
		if _area(beyond) > 1e-5:
			out.append(beyond)
		if _area(inside) <= 1e-5:
			return [poly]
		rest = inside
	return out


static func less_all(poly: PackedVector3Array, holes: Array) -> Array:
	var parts: Array = [poly]
	for h: Array in holes:
		var next: Array = []
		for p: PackedVector3Array in parts:
			next.append_array(less(p, h))
		parts = next
	return parts


static func _area(p: PackedVector3Array) -> float:
	var a := Vector3.ZERO
	for i in range(1, p.size() - 1):
		a += (p[i] - p[0]).cross(p[i + 1] - p[0])
	return a.length() * 0.5


## a flat convex polygon facing `n`, less the holes through it
func _face(mat: String, poly: PackedVector3Array, n: Vector3, holes: Array = []) -> void:
	for p: PackedVector3Array in less_all(poly, holes):
		var mb: RefCounted = T.call("_mb", mat, p[0].x, p[0].z)
		for i in range(1, p.size() - 1):
			mb.call("tri", p[0], p[i], p[i + 1], n)


## the line `o` metres to the side of a line (its left, looking along it with z down the page), mitred at the bends
static func beside(line: PackedVector2Array, o: float) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in line.size():
		var a := (line[i] - line[i - 1]).normalized() if i > 0 else (line[1] - line[0]).normalized()
		var b := (line[i + 1] - line[i]).normalized() if i < line.size() - 1 else a
		var na := Vector2(a.y, -a.x)
		var m := (na + Vector2(b.y, -b.x)).normalized()
		out.append(line[i] + m * (o / maxf(m.dot(na), 0.4)))
	return out


static func _v2(p: Variant) -> Vector2:
	return Vector2(float((p as Array)[0]), float((p as Array)[1]))


static func _up(p: Vector2, y: float) -> Vector3:
	return Vector3(p.x, y, p.y)


# ------------------------------------------------------------------------------------------------------------ the vault's holes
## what is left out of the vault's shell for them: the postern's passage (bp_town.gd build_vault adds the bolt-hole's mouth)
func shell_holes() -> Array:
	var out: Array = []
	if S.has("gate"):
		var g: Dictionary = S["gate"]
		var a := _v2(g["a"])
		var u := (_v2(g["b"]) - a).normalized()
		var n := Vector2(-u.y, u.x) * (float(g["w"]) * 0.5 + 0.05)
		var y0 := float(g["y"]) - 0.4
		var y1 := float(g["y"]) + float(g["h"]) + 0.05
		var P := prism(PackedVector3Array([_up(a - n, y0), _up(a - n, y1), _up(a + n, y1), _up(a + n, y0)]), _up(u, 0.0))
		P.append([-_up(u, 0.0), -_up(u, 0.0).dot(_up(a - u * 3.0, 0.0))])   # (not the wall across the basin)
		out.append(P)
	return out


## the boats' arch as an outline across its line at x: [[z off the line, y], ...] from the north wall's foot over the crown to the south's
func _arch(c: Dictionary, foot: float) -> PackedVector2Array:
	var hw := float(c["w"]) * 0.5
	var sp := float(c["spring"])
	var out := PackedVector2Array([Vector2(-hw, foot)])
	for k in 13:
		var t := PI * k / 12.0
		out.append(Vector2(-hw * cos(t), sp + (float(c["crown"]) - sp) * sin(t)))
	out.append(Vector2(hw, foot))
	return out


func _channel_planes() -> Array:
	var c: Dictionary = S["channel"]
	var ring := PackedVector3Array()
	for p in _arch(c, -40.0):
		ring.append(Vector3(float(c["x0"]), p.y, float(c["z0"]) + p.x))
	return prism(ring, Vector3(float(c["x1"]) - float(c["x0"]), 0.0, float(c["z1"]) - float(c["z0"])))


func _channel(c: Dictionary) -> void:
	var foot: float = INF
	for d: Dictionary in S["decks"]:
		foot = minf(foot, float(d["base"]))
	var ring := _arch(c, foot)
	var x0 := float(c["x0"])
	var x1 := float(c["x1"])
	var z0 := float(c["z0"])
	var z1 := float(c["z1"])
	for i in range(ring.size() - 1):
		var p := ring[i]
		var q := ring[i + 1]
		var n := Vector3(0.0, -(q.x - p.x), q.y - p.y).normalized()
		if n.dot(Vector3(0.0, float(c["spring"]) - (p.y + q.y) * 0.5, -(p.x + q.x) * 0.5)) < 0.0:
			n = -n
		_face("basalt", PackedVector3Array([Vector3(x0, p.y, z0 + p.x), Vector3(x0, q.y, z0 + q.x), Vector3(x1, q.y, z1 + q.x), Vector3(x1, p.y, z1 + p.x)]), n)
	# its ring of voussoirs over the water, a hand proud of the quay
	for i in range(1, ring.size() - 2):
		var p2 := ring[i]
		var q2 := ring[i + 1]
		var mid := Vector2(0.0, float(c["spring"]))
		var po := p2 + (p2 - mid).normalized() * 0.42
		var qo := q2 + (q2 - mid).normalized() * 0.42
		_slab("tuff", [p2, q2, qo, po], func(v: Vector2, o: float) -> Vector3: return Vector3(x0 + o, v.y, z0 + v.x), 0.0, 0.07)


## a thin slab: a flat outline [Vector2 x 4] carried from o0 to o1 by `at`, its front and its four sides
func _slab(mat: String, q: Array, at: Callable, o0: float, o1: float) -> void:
	var f := PackedVector3Array()
	var b := PackedVector3Array()
	var c := Vector3.ZERO
	for v: Vector2 in q:
		f.append(at.call(v, o1))
		b.append(at.call(v, o0))
		c += f[-1] / q.size()
	_face(mat, f, (f[0] - b[0]).normalized())
	for i in q.size():
		var j := (i + 1) % q.size()
		var n := ((f[j] - f[i]).cross(b[i] - f[i])).normalized()
		_face(mat, PackedVector3Array([f[i], f[j], b[j], b[i]]), n if n.dot(f[i] - c) > 0.0 else -n)


# ------------------------------------------------------------------------------------------------------------ decks
func _deck(d: Dictionary, holes: Array) -> void:
	var pts := PackedVector2Array()
	for p_v: Variant in d["pts"]:
		var p := _v2(p_v)
		if pts.is_empty() or pts[-1].distance_to(p) > 0.02:
			pts.append(p)
	var y := float(d["y"])
	var base := float(d["base"])
	var idx := Geometry2D.triangulate_polygon(pts)
	if idx.is_empty():
		push_error("bp_shore: %s has no floor (its outline crosses itself)" % d["id"])
		return
	for t in range(0, idx.size(), 3):
		_face(str(d["top"]), PackedVector3Array([_up(pts[idx[t]], y), _up(pts[idx[t + 1]], y), _up(pts[idx[t + 2]], y)]), Vector3.UP)
	for i in pts.size():
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		var n := Vector2((b - a).y, -(b - a).x).normalized()
		if Geometry2D.is_point_in_polygon((a + b) * 0.5 + n * 0.01, pts):
			n = -n
		_face("basalt", PackedVector3Array([_up(a, y), _up(b, y), _up(b, base), _up(a, base)]), _up(n, 0.0), holes)
	# the coping along the water, a hair proud of the flags, and bollards on it
	var line := PackedVector2Array()
	for p_v: Variant in d.get("edge", []):
		line.append(_v2(p_v))
	if line.size() > 1:
		var inward := COPE
		var probe := beside(line, 0.05)
		if not Geometry2D.is_point_in_polygon((probe[0] + probe[1]) * 0.5, pts):
			inward = -COPE
		var ins := beside(line, inward)
		var lip := beside(line, -signf(inward) * 0.06)
		var y1 := y + 0.03
		for i in range(line.size() - 1):
			var n2 := (lip[i] - ins[i]).normalized()
			_face("tuff", PackedVector3Array([_up(ins[i], y1), _up(ins[i + 1], y1), _up(lip[i + 1], y1), _up(lip[i], y1)]), Vector3.UP)
			_face("tuff", PackedVector3Array([_up(lip[i], y1), _up(lip[i + 1], y1), _up(lip[i + 1], y - 0.25), _up(lip[i], y - 0.25)]),
				_up((line[i + 1] - line[i]).orthogonal().normalized() * signf((line[i + 1] - line[i]).orthogonal().dot(n2)), 0.0))
			_face("tuff", PackedVector3Array([_up(lip[i], y - 0.25), _up(lip[i + 1], y - 0.25), _up(line[i + 1], y - 0.25), _up(line[i], y - 0.25)]), Vector3.DOWN)
			_face("tuff", PackedVector3Array([_up(ins[i], y1), _up(ins[i + 1], y1), _up(ins[i + 1], y), _up(ins[i], y)]),
				_up(-(line[i + 1] - line[i]).orthogonal().normalized() * signf((line[i + 1] - line[i]).orthogonal().dot(n2)), 0.0))
			var L := line[i].distance_to(line[i + 1])
			var m := int(L / 8.0)
			for k in m:
				var at := beside(PackedVector2Array([line[i], line[i + 1]]), inward * 0.5)
				var p := at[0].lerp(at[1], (k + 0.5) / m)
				T.call("_box", "iron", _up(p, y + 0.36), Vector3(0.14, 0.36, 0.14), 0.4)
				T.call("_box", "iron", _up(p, y + 0.68), Vector3(0.2, 0.06, 0.2), 0.4)
	# what holds the walker: hulls down to the bed, or to `solid` over the boats' arch with the walls beside it
	var under := float(d.get("solid", base))
	for c: PackedVector2Array in Geometry2D.decompose_polygon_in_convex(pts):
		_hull(c, under, y)
	if d.has("solid") and S.has("channel"):
		var ch: Dictionary = S["channel"]
		var e := Vector2(float(ch["x1"]) - float(ch["x0"]), float(ch["z1"]) - float(ch["z0"]))
		var o := Vector2(0.0, float(ch["w"]) * 0.5)
		var c0 := Vector2(float(ch["x0"]), float(ch["z0"])) - e
		var way := PackedVector2Array([c0 - o, c0 + o, c0 + e * 3.0 + o, c0 + e * 3.0 - o])
		for piece: PackedVector2Array in Geometry2D.clip_polygons(pts, way):
			for c: PackedVector2Array in Geometry2D.decompose_polygon_in_convex(piece):
				_hull(c, base, under)
	stats["decks"] += 1


func _hull(plan: PackedVector2Array, y0: float, y1: float) -> void:
	var h := PackedVector3Array()
	for p in plan:
		h.append(_up(p, y0))
		h.append(_up(p, y1))
	T.call("_col_hull", h)


# ------------------------------------------------------------------------------------------------------------ walks
## a walk along [[x, z, y], ...], `w` wide and level across, its sides down to `base`
func _walk(w: Dictionary) -> void:
	var line := PackedVector2Array()
	var ys: Array[float] = []
	for p_v: Variant in w["pts"]:
		line.append(_v2(p_v))
		ys.append(float((p_v as Array)[2]))
	var hw := float(w["w"]) * 0.5
	var base := float(w["base"])
	var Lf := beside(line, hw)
	var Rt := beside(line, -hw)
	for i in range(line.size() - 1):
		var ya := ys[i]
		var yb := ys[i + 1]
		var run := line[i].distance_to(line[i + 1])
		var fwd := _up((line[i + 1] - line[i]).normalized(), 0.0)
		var side := Vector3(fwd.z, 0.0, -fwd.x)       # (to the left, as `beside` has it)
		var n := maxi(1, ceili(absf(yb - ya) / RISER)) if absf(yb - ya) / run > STEEP else 0
		var tops: Array = []                           # [from t, to t, height there, height here]
		if n == 0:
			tops.append([0.0, 1.0, ya, yb])
		for s in n:
			var h := lerpf(ya, yb, float(s + 1) / n) if yb > ya else lerpf(ya, yb, float(s) / n)
			tops.append([float(s) / n, float(s + 1) / n, h, h])
		var mat := str(w["top"]) if n == 0 else "tuff"
		for s in tops.size():
			var t: Array = tops[s]
			var la := Lf[i].lerp(Lf[i + 1], t[0])
			var lb := Lf[i].lerp(Lf[i + 1], t[1])
			var ra := Rt[i].lerp(Rt[i + 1], t[0])
			var rb := Rt[i].lerp(Rt[i + 1], t[1])
			_face(mat, PackedVector3Array([_up(la, t[2]), _up(lb, t[3]), _up(rb, t[3]), _up(ra, t[2])]), Vector3.UP)
			_face("basalt", PackedVector3Array([_up(la, t[2]), _up(lb, t[3]), _up(lb, base), _up(la, base)]), side)
			_face("basalt", PackedVector3Array([_up(ra, t[2]), _up(rb, t[3]), _up(rb, base), _up(ra, base)]), -side)
			if n > 0:
				var before: float = ya if s == 0 else tops[s - 1][3]
				if absf(before - t[2]) > 0.001:
					_face(mat, PackedVector3Array([_up(la, before), _up(la, t[2]), _up(ra, t[2]), _up(ra, before)]), -fwd if t[2] > before else fwd)
				if s == tops.size() - 1 and absf(t[3] - yb) > 0.001:
					_face(mat, PackedVector3Array([_up(lb, yb), _up(lb, t[3]), _up(rb, t[3]), _up(rb, yb)]), fwd if t[3] > yb else -fwd)
				stats["steps"] += 1
		if i == 0:
			_face("basalt", PackedVector3Array([_up(Lf[0], ya), _up(Rt[0], ya), _up(Rt[0], base), _up(Lf[0], base)]), -fwd)
		if i == line.size() - 2:
			_face("basalt", PackedVector3Array([_up(Lf[-1], yb), _up(Rt[-1], yb), _up(Rt[-1], base), _up(Lf[-1], base)]), fwd)
		var solid := PackedVector3Array([_up(Lf[i], base), _up(Lf[i + 1], base), _up(Rt[i + 1], base), _up(Rt[i], base)])
		for q: Vector2 in tread_line(ya, yb, n):
			solid.append_array([_up(Lf[i].lerp(Lf[i + 1], q.x), q.y), _up(Rt[i].lerp(Rt[i + 1], q.x), q.y)])
		T.call("_col_hull", solid)
	stats["walks"] += 1


## what one walks on from height `ya` to `yb` by `n` steps, as points [how far along, height]: the slope through the middle of the
## treads, level over the upper half of the topmost, so that feet are nowhere more than half a riser off them (`n` 0: no steps)
static func tread_line(ya: float, yb: float, n: int) -> PackedVector2Array:
	if n < 1:
		return PackedVector2Array([Vector2(0.0, ya), Vector2(1.0, yb)])
	var half := absf(yb - ya) * 0.5 / n
	if yb > ya:
		return PackedVector2Array([Vector2(0.0, ya + half), Vector2(1.0 - 0.5 / n, yb), Vector2(1.0, yb)])
	return PackedVector2Array([Vector2(0.0, ya), Vector2(0.5 / n, ya), Vector2(1.0, yb + half)])


## a flight of steps laid in a piece's frame, [[across, out to the front, up from its foot], ...], as a walk of the town's. One whose
## last point has no height goes on that way until it is down on the ground
func _on_lot(L: Dictionary, s: Dictionary) -> Dictionary:
	var pts: Array = []
	var base := INF
	for p: Array in s["pts"]:
		var at := Vector2(float(L["x"]), float(L["z"])) + Vector2(float(p[0]), float(p[1])).rotated(-float(L["ry"]))
		var y := float(L["y"])
		if p[2] != null:
			y += float(p[2])
		else:
			var from := _v2(pts[-1])
			var out := (at - from).normalized() * 0.28
			var n := 0
			while n < 60 and (n == 0 or float(T.call("_gy", at.x, at.y)) < y):
				n += 1
				at = from + out * n
				y = float(pts[-1][2]) - RISER * n
			y = float(T.call("_gy", at.x, at.y))
		base = minf(base, minf(y, float(T.call("_gy", at.x, at.y))))
		pts.append([at.x, at.y, y])
	return {"w": s["w"], "base": base - 0.5, "top": "tuff", "pts": pts}


# ------------------------------------------------------------------------------------------------------------ the boom towers' stairs
## a stair out along `dir` from a tower's middle: `prof` its line [[how far out, height], ...] from the door down to the foot, solid
## between its two faces but for the arches, a parapet on each side
func _tower_stair(r: Dictionary) -> void:
	var o0 := Vector2(float(r["x"]), float(r["z"]))
	var u := _v2(r["dir"])
	var nn := Vector2(-u.y, u.x)
	var at := func(s: float, o: float, y: float) -> Vector3: return _up(o0 + u * s + nn * o, y)
	var n3 := _up(nn, 0.0)
	var u3 := _up(u, 0.0)
	var hw := float(r["w"]) * 0.5
	var wall := float(r["wall"])
	var ho := hw + wall
	var ph := float(r["parapet"])
	var bed := float(r["bed"])
	var prof: Array = r["prof"]
	var holes: Array = []
	var rings: Array = []
	for a: Dictionary in r["arches"]:
		var rad := (float(a["s1"]) - float(a["s0"])) * 0.5
		var mid := Vector2((float(a["s0"]) + float(a["s1"])) * 0.5, float(a["spring"]))
		var ring := PackedVector2Array([Vector2(mid.x - rad, bed - 4.0)])
		for k in 13:
			ring.append(mid + Vector2(-cos(PI * k / 12.0), sin(PI * k / 12.0)) * rad)
		ring.append(Vector2(mid.x + rad, bed - 4.0))
		var ring3 := PackedVector3Array()
		for p in ring:
			ring3.append(at.call(p.x, 0.0, p.y))
		holes.append(prism(ring3, n3))
		rings.append([ring, mid])
	for i in range(prof.size() - 1):
		var s0 := float(prof[i][0])
		var y0 := float(prof[i][1])
		var s1 := float(prof[i + 1][0])
		var y1 := float(prof[i + 1][1])
		for sg: float in [-1.0, 1.0]:
			_face("basalt", PackedVector3Array([at.call(s0, ho * sg, y0 + ph), at.call(s1, ho * sg, y1 + ph), at.call(s1, ho * sg, bed), at.call(s0, ho * sg, bed)]), n3 * sg, holes)
			_face("basalt", PackedVector3Array([at.call(s0, hw * sg, y0 + ph), at.call(s1, hw * sg, y1 + ph), at.call(s1, hw * sg, y1 - 0.1), at.call(s0, hw * sg, y0 - 0.1)]), -n3 * sg)
			# the parapet's cap, and a string course where the floor lies behind it
			var over := 0.06
			T.call("_beam", "tuff", at.call(s0, (hw + wall * 0.5) * sg, y0 + ph + over), at.call(s1, (hw + wall * 0.5) * sg, y1 + ph + over), wall + 0.14, over * 2.0)
			T.call("_beam", "tuff", at.call(s0, (ho + 0.03) * sg, y0 - 0.1), at.call(s1, (ho + 0.03) * sg, y1 - 0.1), 0.12, 0.2)
			T.call("_col_beam", at.call(s0, (hw + wall * 0.5) * sg, y0 + ph), at.call(s1, (hw + wall * 0.5) * sg, y1 + ph), wall, ph + 0.4)
		if absf(y0 - y1) < 0.01:
			_face("tuff", PackedVector3Array([at.call(s0, -hw, y0), at.call(s1, -hw, y0), at.call(s1, hw, y0), at.call(s0, hw, y0)]), Vector3.UP)
		else:
			var steps := int(r["risers"])
			for k in steps:
				var a0 := lerpf(s1, s0, float(k) / steps)
				var a1 := lerpf(s1, s0, float(k + 1) / steps)
				var h0 := lerpf(y1, y0, float(k) / steps)
				var h1 := lerpf(y1, y0, float(k + 1) / steps)
				_face("tuff", PackedVector3Array([at.call(a0, -hw, h1), at.call(a1, -hw, h1), at.call(a1, hw, h1), at.call(a0, hw, h1)]), Vector3.UP)
				_face("tuff", PackedVector3Array([at.call(a0, -hw, h0), at.call(a0, -hw, h1), at.call(a0, hw, h1), at.call(a0, hw, h0)]), u3)
				stats["steps"] += 1
		var solid := PackedVector3Array([at.call(s0, -ho, y0 - 1.0), at.call(s0, ho, y0 - 1.0), at.call(s1, ho, y1 - 1.0), at.call(s1, -ho, y1 - 1.0)])
		for q: Vector2 in tread_line(y1, y0, int(r["risers"]) if absf(y0 - y1) >= 0.01 else 0):
			solid.append_array([at.call(lerpf(s1, s0, q.x), -ho, q.y), at.call(lerpf(s1, s0, q.x), ho, q.y)])
		T.call("_col_hull", solid)
	# its foot, open between the parapets' ends
	var sf := float(prof[-1][0])
	var yf := float(prof[-1][1])
	_face("basalt", PackedVector3Array([at.call(sf, -ho, yf), at.call(sf, ho, yf), at.call(sf, ho, bed), at.call(sf, -ho, bed)]), u3)
	for sg: float in [-1.0, 1.0]:
		_face("basalt", PackedVector3Array([at.call(sf, hw * sg, yf), at.call(sf, ho * sg, yf), at.call(sf, ho * sg, yf + ph), at.call(sf, hw * sg, yf + ph)]), u3)
	# the arches: the barrel between the two faces, a ring of voussoirs a hand proud of each
	for rg: Array in rings:
		var ring: PackedVector2Array = rg[0]
		var mid: Vector2 = rg[1]
		for i in range(ring.size() - 1):
			var p := ring[i]
			var q := ring[i + 1]
			var c := (p + q) * 0.5
			var inw := Vector2(mid.x - c.x, (mid.y - c.y) if i > 0 and i < ring.size() - 2 else 0.0).normalized()
			_face("basalt", PackedVector3Array([at.call(p.x, -ho, p.y), at.call(q.x, -ho, q.y), at.call(q.x, ho, q.y), at.call(p.x, ho, p.y)]), u3 * inw.x + Vector3.UP * inw.y)
			if i == 0 or i == ring.size() - 2:
				continue
			for sg: float in [-1.0, 1.0]:
				_slab("tuff", [p, q, q + (q - mid).normalized() * 0.5, p + (p - mid).normalized() * 0.5],
					func(v: Vector2, o: float) -> Vector3: return at.call(v.x, (ho + o) * sg, v.y), 0.0, 0.07)
	# the piers between them: a wider foot to stand in the water, and what stops a swimmer
	var ends: Array = [float(prof[0][0])]
	for a: Dictionary in r["arches"]:
		ends.append_array([float(a["s0"]), float(a["s1"])])
	ends.append(sf)
	var line_y := func(s: float) -> float:
		for i in range(prof.size() - 1):
			if s <= float(prof[i + 1][0]):
				return lerpf(float(prof[i][1]), float(prof[i + 1][1]), inverse_lerp(float(prof[i][0]), float(prof[i + 1][0]), s))
		return yf
	for k in range(0, ends.size(), 2):
		var s0 := float(ends[k])
		var s1 := float(ends[k + 1])
		var top := minf(line_y.call(s0), line_y.call(s1)) - 0.5
		T.call("_col_hull", PackedVector3Array([at.call(s0, -ho, top), at.call(s0, ho, top), at.call(s1, ho, top), at.call(s1, -ho, top),
			at.call(s0, -ho, bed), at.call(s0, ho, bed), at.call(s1, ho, bed), at.call(s1, -ho, bed)]))
		if k > 0 and k < ends.size() - 2:
			var sc := (s0 + s1) * 0.5
			var c3: Vector3 = at.call(sc, 0.0, (bed + 1.5) * 0.5)
			T.call("_battered", "basalt", Vector3(c3.x, 0.0, c3.z), atan2(u.x, u.y), ho + 0.5, (s1 - s0) * 0.5 + 0.45, bed, 1.5, 0.6)
			T.call("_col_box", c3, Vector3(ho * 2.0 + 1.0, 1.5 - bed, s1 - s0 + 0.9), Basis(Vector3.UP, atan2(u.x, u.y)))
	stats["stairs"] += 1


# ------------------------------------------------------------------------------------------------------------ the postern, doors, blocks
func _gate(g: Dictionary) -> void:
	var a := _v2(g["a"])
	var b := _v2(g["b"])
	var u := (b - a).normalized()
	var n := Vector2(-u.y, u.x)
	var L := a.distance_to(b)
	var ry := atan2(u.x, u.y)
	var B := Basis(Vector3.UP, ry)
	var hw := float(g["w"]) * 0.5
	var jamb := float(g["jamb"])
	var y1 := float(g["y"]) + float(g["h"])
	var top := float(g["top"])
	var base := float(g["base"])
	var c := (a + b) * 0.5
	for sg: float in [-1.0, 1.0]:
		var p := c + n * (hw + jamb * 0.5) * sg
		var half := Vector3(jamb * 0.5, (y1 - base) * 0.5, L * 0.5)
		T.call("_box", "basalt", _up(p, (y1 + base) * 0.5), half, ry)
		T.call("_col_box", _up(p, (y1 + base) * 0.5), half * 2.0, B)
	var lh := Vector3(hw + jamb, (top - y1) * 0.5, L * 0.5)
	T.call("_box", "basalt", _up(c, (y1 + top) * 0.5), lh, ry)
	T.call("_col_box", _up(c, (y1 + top) * 0.5), lh * 2.0, B)
	T.call("_box", "tuff", _up(c, top + 0.14), Vector3(hw + jamb + 0.16, 0.14, L * 0.5 + 0.16), ry)
	# the frame of its outer mouth, the slab over it chiselled blank as every lintel of the exiles'
	var f := b + u * 0.05
	for sg: float in [-1.0, 1.0]:
		T.call("_box", "tuff", _up(f + n * (hw + 0.17) * sg, float(g["y"]) + float(g["h"]) * 0.5), Vector3(0.17, float(g["h"]) * 0.5, 0.09), ry)
	T.call("_box", "tuff", _up(f, y1 + 0.2), Vector3(hw + 0.5, 0.2, 0.12), ry)
	T.call("_box", "basalt", _up(f, y1 + 0.75), Vector3(0.55, 0.3, 0.1), ry)


## a doorway in the rock, facing south: the frame standing out of the leaning wall, a plank leaf set back in it
func _door(d: Dictionary) -> void:
	var x := float(d["x"])
	var z := float(d["z"])
	var y := float(d["y"])
	var w := float(d["w"])
	var h := float(d["h"])
	var j := float(d["jamb"])
	var top := float(d["top"])
	var back := float(d["back"])
	for sg: float in [-1.0, 1.0]:
		T.call("_box", "tuff", Vector3(x + (w + j) * 0.5 * sg, y + h * 0.5, z - back * 0.5), Vector3(j * 0.5, h * 0.5, back * 0.5))
	T.call("_box", "tuff", Vector3(x, y + h + top * 0.5, z - back * 0.5), Vector3(w * 0.5 + j + 0.08, top * 0.5, back * 0.5 + 0.08))
	T.call("_box", "basalt", Vector3(x, y + h + top + 0.3, z - 0.2), Vector3(0.5, 0.3, 0.2))
	T.call("_box", "planks", Vector3(x, y + h * 0.5, z - 0.34), Vector3(w * 0.5, h * 0.5, 0.05))
	for k in 2:
		T.call("_box", "iron", Vector3(x, y + h * (0.22 + 0.56 * k), z - 0.28), Vector3(w * 0.48, 0.05, 0.015))
	T.call("_col_box", Vector3(x, y + (h + top) * 0.5, z - back * 0.5 - 0.15), Vector3(w + j * 2.0, h + top, back - 0.3))


func _block(b: Dictionary) -> void:
	var q: Array = b["box"]
	var lo := Vector3(float(q[0]), float(b["y0"]), float(q[1]))
	var hi := Vector3(float(q[2]), float(b["y1"]), float(q[3]))
	T.call("_box", str(b["mat"]), (lo + hi) * 0.5, (hi - lo) * 0.5)
	T.call("_col_box", (lo + hi) * 0.5, hi - lo)
	if b.has("walk"):
		# the kit's own deck on it, for the walker's feet (the lot's collider is a slab under that)
		var k: Array = b["walk"]
		var l2 := Vector3(float(k[0]), hi.y, float(k[1]))
		var h2 := Vector3(float(k[2]), float(k[4]), float(k[3]))
		T.call("_col_box", (l2 + h2) * 0.5, h2 - l2)
