extends RefCounted
## THE RILL ALPH THROUGH EREHWON (2026-12-25): the stonework of the channel settlements/xanadu/tools/bake_erewhon_ground.py
## cuts for it. The bake gives its line, its water's level and its walks' tops at every point (ground.json streams_lines
## "AlphRill"), and es_ground.gd draws the water; here is what holds the water and what crosses it.
##   the channel   a paved floor under a hand of water, a marble ledge at the water either side, a paved walk a step over it,
##                 and outside that a verge of the town's own ground. The ground's samples stand 4 m apart and the water is 4.2 m wide, so the bake's cut
##                 reaches past the walks: the verge lays back the ground it took
##   its source    a spring-head, a wall with an arched mouth, on the Caves of Ice's side
##   its mouth     a chute between kerbs down the shore's bank into the lake
##   its bridges   one wherever a street of the plan crosses it, found from the plan's own ways, so a way laid anew gets its
##                 own. The street rides over on a swell (es_town.gd lays its strip on level_at, er_town.gd _gy), the water
##                 runs under a low arch between two parapets
## Everything is in the world's metres. deck_at is what stands over the ground here: people, the walker's landing and the
## camera use it.

const Masonry := preload("res://erewhon/er_masonry.gd")

const LAP := 2.05               # the ledge's inner edge, lapping the water's own (2.1 m, and its faded margin past it)
const LEDGE_UP := 0.06          # the ledge's top over the water
const BED := 0.11               # the floor under it: the bake cuts the ground to 0.14 under the water at the least
const VERGE := 7.2              # how far out the verge meets the ground the bake left alone
const DEEP := 0.6               # stone carried under the ground it stands in
const WALKS_TO := -111.0        # the walks end at the shore's bank (world z)
const CHUTE_TO := -121.0        # and the kerbs under the lake
const CELL := 8.0

const LIFT := {"avenue": 0.15, "main": 0.135, "side": 0.12, "alley": 0.105}   # es_town.gd build_streets: a street over its bed
const SPAN := 2.3               # half a bridge's opening, square to the water
const RISE := 0.3               # its arch: the crown over the springing
const CROWN := 0.28             # the stone over the crown, under the street
const FLAT := 4.1               # half the swell's level top: over the water and both walks
const KERB := 0.06              # the kerb over the street's edge

var ground: RefCounted = null
var pts := PackedVector2Array()
var nor := PackedVector2Array()        # the left-hand side at each point, going down it
var wat := PackedFloat32Array()        # its water
var along := PackedFloat32Array()      # metres from the source
var tops: Array = []                   # its walks' tops: [left, right]
var reach: Array = []                  # its verges' reach: [left, right] (less inside a bend)
var walk := Vector2(2.45, 3.9)         # a walk's two edges, out from the water's middle
var bridges: Array = []
var cells := {}                        # CELL m cell -> [its segments, its bridges]
var stats := {"bridges": 0, "colliders": 0}


func _init(S: Dictionary, g: RefCounted, ways: Array) -> void:
	ground = g
	for p_v: Variant in (S["pts"] as Array):
		var p: Array = p_v
		pts.append(Vector2(float(p[0]), float(p[1])))
		wat.append(float(p[2]))
	var W: Dictionary = S["walk"]
	walk = Vector2(float(W["from"]), float(W["to"]))
	tops = [PackedFloat32Array(W["left"] as Array), PackedFloat32Array(W["right"] as Array)]
	var n := pts.size()
	along.append(0.0)
	for i in range(1, n):
		along.append(along[i - 1] + pts[i].distance_to(pts[i - 1]))
	for i in range(n):
		var d := (pts[mini(i + 1, n - 1)] - pts[maxi(i - 1, 0)]).normalized()
		nor.append(Vector2(d.y, -d.x))
	# on the inside of a bend the verge stops short of the bend's own centre, where its rows would cross
	var left := PackedFloat32Array()
	var right := PackedFloat32Array()
	for i in range(n):
		var a := maxi(i - 1, 0)
		var b := mini(i + 1, n - 1)
		var bend := (nor[b] - nor[a]).dot((pts[b] - pts[a]).normalized()) / maxf(along[b] - along[a], 0.1)
		left.append(minf(VERGE, 0.82 / maxf(-bend, 0.01)))
		right.append(minf(VERGE, 0.82 / maxf(bend, 0.01)))
	reach = [left, right]
	for i in range(n - 1):
		_mark(Rect2(pts[i], Vector2.ZERO).expand(pts[i + 1]).grow(VERGE + 0.5), 0, i)
	_find_bridges(ways)


func _mark(R: Rect2, kind: int, id: int) -> void:
	for j in range(floori(R.position.y / CELL), floori(R.end.y / CELL) + 1):
		for i in range(floori(R.position.x / CELL), floori(R.end.x / CELL) + 1):
			var k := Vector2i(i, j)
			if not cells.has(k):
				cells[k] = [[], []]
			((cells[k] as Array)[kind] as Array).append(id)


# ------------------------------------------------------------------------------------------------------------ its line
## the ground as it is drawn: a cell's two triangles, folded as es_ground.gd _chunk_mesh folds them
func _drawn(x: float, z: float) -> float:
	var c: float = ground.get("c_near")
	var half: float = ground.get("h_near")
	var n: int = ground.get("n_near")
	var H: PackedFloat32Array = ground.get("near")
	var fx := (x + half) / c
	var fz := (z + half) / c
	var i := clampi(int(floor(fx)), 0, n - 2)
	var j := clampi(int(floor(fz)), 0, n - 2)
	var u := fx - i
	var v := fz - j
	var h1 := H[j * n + i + 1]
	var h2 := H[(j + 1) * n + i]
	if u + v <= 1.0:
		var h0 := H[j * n + i]
		return h0 + (h1 - h0) * u + (h2 - h0) * v
	var h3 := H[(j + 1) * n + i + 1]
	return h3 + (h2 - h3) * (1.0 - u) + (h1 - h3) * (1.0 - v)


func _pos(t: float) -> Vector2:
	var i := clampi(int(floor(t)), 0, pts.size() - 2)
	return pts[i].lerp(pts[i + 1], t - i)


func _read(A: PackedFloat32Array, t: float) -> float:
	var i := clampi(int(floor(t)), 0, A.size() - 2)
	return lerpf(A[i], A[i + 1], t - i)


## the point of the line where it passes z going down, from its mouth back
func _t_at_z(z: float) -> float:
	for i in range(pts.size() - 2, 0, -1):
		if pts[i].y >= z:
			return i + clampf((pts[i].y - z) / maxf(pts[i].y - pts[i + 1].y, 0.01), 0.0, 1.0)
	return 0.0


## the nearest of its line to (x, z): [its place on the line, how far off to the left (minus to the right)], [] past its verges
func _near(x: float, z: float) -> Array:
	var c: Variant = cells.get(Vector2i(floori(x / CELL), floori(z / CELL)))
	if c == null:
		return []
	var q := Vector2(x, z)
	var best := INF
	var out: Array = []
	for i: int in ((c as Array)[0] as Array):
		var d := pts[i + 1] - pts[i]
		var f := clampf((q - pts[i]).dot(d) / d.length_squared(), 0.0, 1.0)
		var to := q - pts[i] - d * f
		if to.length_squared() < best:
			best = to.length_squared()
			var side := to.dot(Vector2(d.y, -d.x))
			out = [i + f, to.length() * (1.0 if side >= 0.0 else -1.0)]
	return out if best < VERGE * VERGE else []


## the water's level at a point of it, NAN off it
func water_at(x: float, z: float) -> float:
	var N := _near(x, z)
	return _read(wat, float(N[0])) if not N.is_empty() and absf(float(N[1])) <= 2.1 else NAN


## a line across it: {p, d (a metre out to the left), y, top, out}. `e`: the street's own line, where a bridge's face cuts it
func _row(t: float, e := Vector2.ZERO) -> Dictionary:
	var i := clampi(int(floor(t)), 0, pts.size() - 2)
	var d := nor[i].lerp(nor[i + 1], t - i).normalized()
	if e != Vector2.ZERO:
		d = e / e.dot(d)
	return {"p": _pos(t), "d": d, "y": _read(wat, t), "top": [_read(tops[0], t), _read(tops[1], t)], "out": [_read(reach[0], t), _read(reach[1], t)]}


func _rows(t0: float, t1: float, e0 := Vector2.ZERO, e1 := Vector2.ZERO) -> Array:
	var out: Array = [_row(t0, e0)]
	for i in range(ceili(t0), floori(t1) + 1):
		if along[i] - _read(along, t0) > 0.8 and _read(along, t1) - along[i] > 0.8:
			out.append(_row(float(i)))
	out.append(_row(t1, e1))
	return out


## its runs between the bridges, from the spring-head to the shore: [[first, last, the street's line at each]]
func _runs() -> Array:
	var B := bridges.duplicate()
	B.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["t"]) < float(b["t"]))
	var out: Array = []
	var t0 := 0.0
	var e0 := Vector2.ZERO
	for b: Dictionary in B:
		var f: Array = b["faces"]
		out.append([t0, float(f[0]), e0, b["dir"]])
		t0 = float(f[1])
		e0 = b["dir"]
	out.append([t0, _t_at_z(WALKS_TO), e0, Vector2.ZERO])
	return out


static func _at3(R: Dictionary, sg: float, o: float, y: float) -> Vector3:
	var q: Vector2 = (R["p"] as Vector2) + (R["d"] as Vector2) * (o * sg)
	return Vector3(q.x, y, q.y)


## the verge's height at `o` out from the water's middle: from the walk's outer edge to the ground at its reach
func _verge_y(R: Dictionary, sd: int, o: float) -> float:
	var sg := 1.0 if sd == 0 else -1.0
	var far: float = (R["out"] as Array)[sd]
	var e := _at3(R, sg, far, 0.0)
	var y1 := _drawn(e.x, e.z) - 0.1
	if o >= far:
		return y1
	var q := _at3(R, sg, o, 0.0)
	var y0: float = float((R["top"] as Array)[sd]) - 0.05
	return maxf(lerpf(y0, y1, (o - walk.y) / (far - walk.y)), _drawn(q.x, q.z) + 0.05 if o > walk.y + 0.01 else -INF)


# ------------------------------------------------------------------------------------------------------------ the bridges
func _find_bridges(ways: Array) -> void:
	var G: Dictionary = KWays.graph(ways)
	var stop := {}                   # "edge:end" -> how far along it a junction's patch reaches
	for J_v: Variant in KWays.mouths(G):
		for A: Dictionary in ((J_v as Dictionary)["arms"] as Array):
			stop["%d:%d" % [int(A["edge"]), int(A["end"])]] = float(A["r"])
	var edges: Array = G["edges"]
	for e in range(edges.size()):
		var ed: Dictionary = edges[e]
		var P: PackedVector2Array = ed["pts"]
		var s0 := 0.0
		var last := -INF
		for k in range(P.size() - 1):
			for i in range(pts.size() - 1):
				var x: Variant = Geometry2D.segment_intersects_segment(P[k], P[k + 1], pts[i], pts[i + 1])
				if x == null:
					continue
				var s := s0 + P[k].distance_to(x)
				if absf(s - last) < 3.0:
					continue         # (through a point of the line: both its segments are met)
				last = s
				var hw := float(ed["w"]) * 0.5
				var room := [s, float(ed["len"]) - s]
				for end in range(2):
					var r: Variant = stop.get("%d:%d" % [e, end])
					room[end] = float(room[end]) - float(r) - 0.1 if r != null else float(room[end]) + hw + 0.3
				_bridge(ed, k, x as Vector2, i + pts[i].distance_to(x) / pts[i].distance_to(pts[i + 1]), room)
			s0 += P[k].distance_to(P[k + 1])
	stats["bridges"] = bridges.size()


## one bridge: the street's own line through the crossing (`line`: [metres along, point], run on past an end), its half-width
## and its stone's, the ground it comes down to either end, and how far it swells between so that its arch clears the water
## and its bed clears the walks
func _bridge(ed: Dictionary, k: int, x: Vector2, t: float, room: Array) -> void:
	var P: PackedVector2Array = ed["pts"]
	var wide := str(ed["cls"]) in ["avenue", "main"]
	var hw := float(ed["w"]) * 0.5
	var b := {"way": int(ed["way"]), "wide": wide, "hw": hw, "W": maxf(hw * 1.08 + 0.1, hw + 0.3), "c": x, "t": t, "hump": 0.0,
		"dir": (P[k + 1] - P[k]).normalized(), "lift": float(LIFT.get(str(ed["cls"]), 0.06)) + 0.0015 * (int(ed["way"]) % 7),
		"rail": 0.92 if wide else 0.68}
	var line: Array = [[0.0, x]]
	for sg: int in [1, -1]:
		var q := x
		var u := 0.0
		var d: Vector2 = (b["dir"] as Vector2) * float(sg)
		var j := k + 1 if sg > 0 else k
		while j >= 0 and j < P.size() and u < 16.0:
			if P[j].distance_to(q) > 0.05:
				d = (P[j] - q).normalized()
				u += P[j].distance_to(q)
				q = P[j]
				if sg > 0:
					line.append([u, q])
				else:
					line.push_front([-u, q])
			j += sg
		if sg > 0:
			line.append([u + 20.0, q + d * 20.0])
		else:
			line.push_front([-u - 20.0, q + d * 20.0])
	b["line"] = line
	var most := 11.0 if wide else 9.0
	b["ua"] = minf(most, float(room[0]))
	b["ub"] = minf(most, float(room[1]))
	var ends: Array = []
	for u: float in [-float(b["ua"]), float(b["ub"])]:
		var h := PackedFloat32Array()
		for s: float in [-1.0, 0.0, 1.0]:
			var q := _at(b, u, s * hw)
			h.append(float(ground.call("height_at", q.x, q.y)))
		ends.append(h)
	b["ends"] = ends
	# where the water passes under its two faces (a little inside its stone) and, for the swell, between them
	var tf := [_face(b, -float(b["W"]) + 0.1), _face(b, float(b["W"]) - 0.1)]
	b["faces"] = [minf(tf[0], tf[1]), maxf(tf[0], tf[1])]
	var need := 0.3 if wide else 0.22
	for v: float in [-hw, 0.0, hw]:
		var X := _crossing(b, v)
		var lift: float = b["lift"]
		need = maxf(need, float(X["y"]) + (0.85 if wide else 0.75) - lift - level(b, float(X["u"]), v))
		for sd in range(2):
			for o: float in [walk.x, walk.y + 0.1]:
				var u := float(X["u"]) + o * float(X["left"]) * (1.0 if sd == 0 else -1.0)
				need = maxf(need, _read(tops[sd], float(X["t"])) + 0.07 - lift - level(b, u, v))
	b["hump"] = need
	var id := bridges.size()
	bridges.append(b)
	var W := float(b["W"])
	var R := Rect2(x, Vector2.ZERO)
	for u: float in [-float(b["ua"]), float(b["ub"])]:
		for v: float in [-W, W]:
			R = R.expand(_at(b, u, v))
	_mark(R.grow(0.5), 1, id)


## the point `u` along a bridge's street from the water's middle and `v` across it; at a bend of the street the two legs' sides meet
func _at(b: Dictionary, u: float, v: float) -> Vector2:
	var L: Array = b["line"]
	var i := 0
	while i < L.size() - 2 and u > float(L[i + 1][0]):
		i += 1
	var d := _leg(L, i)
	var n := Vector2(-d.y, d.x)
	var j := i + 1 if absf(u - float(L[i + 1][0])) < 1e-3 and i < L.size() - 2 else (i - 1 if absf(u - float(L[i][0])) < 1e-3 and i > 0 else i)
	if j != i:
		var e := _leg(L, j)
		var m := (n + Vector2(-e.y, e.x)).normalized()
		n = m / m.dot(n)
	return (L[i][1] as Vector2) + d * (u - float(L[i][0])) + n * v


static func _leg(L: Array, i: int) -> Vector2:
	return ((L[i + 1][1] as Vector2) - (L[i][1] as Vector2)).normalized()


## and back: (u, v) of a point of the world
func _uv(b: Dictionary, q: Vector2) -> Vector2:
	var L: Array = b["line"]
	var best := INF
	var out := Vector2.INF
	for i in range(L.size() - 1):
		var d := _leg(L, i)
		var to := q - (L[i][1] as Vector2)
		var len := float(L[i + 1][0]) - float(L[i][0])
		var s := clampf(to.dot(d), 0.0, len)
		var off := (to - d * s).length_squared()
		if off < best:
			best = off
			out = Vector2(float(L[i][0]) + s, to.dot(Vector2(-d.y, d.x)))
	return out


## the place on the rill's line that lies `v` across the street
func _face(b: Dictionary, v: float) -> float:
	var t0: float = b["t"]
	var up := 1.0 if _uv(b, _pos(t0 + 0.2)).y > _uv(b, _pos(t0 - 0.2)).y else -1.0
	var step := 0.05 * up * signf(v)
	var t := t0
	var a := 0.0
	for i in range(400):
		var c := _uv(b, _pos(t + step)).y
		if absf(c) >= absf(v):
			return t + step * clampf((v - a) / (c - a), 0.0, 1.0) if absf(c - a) > 1e-6 else t
		a = c
		t += step
	return t


## the water under the street at `v` across it: {t, u, y, left: metres along the street for one out to the rill's left}
func _crossing(b: Dictionary, v: float) -> Dictionary:
	var t := _face(b, v) if absf(v) > 0.01 else float(b["t"])
	var i := clampi(int(floor(t)), 0, pts.size() - 2)
	return {"t": t, "u": _uv(b, _pos(t)).x, "y": _read(wat, t), "left": 1.0 / (b["dir"] as Vector2).dot(nor[i].lerp(nor[i + 1], t - i).normalized())}


## a street's bed over its bridge: from the ground at one end straight to the other's, each with its own fall across, and the
## swell between them
func level(b: Dictionary, u: float, v: float) -> float:
	var ua: float = b["ua"]
	var ub: float = b["ub"]
	var k := clampf(v / float(b["hw"]), -1.4, 1.4)
	var h := PackedFloat32Array()
	for e: PackedFloat32Array in (b["ends"] as Array):
		h.append(e[1] + ((e[2] - e[1]) if k > 0.0 else (e[1] - e[0])) * k)
	var swell := 1.0 - smoothstep(FLAT, ub if u > 0.0 else ua, absf(u))
	return lerpf(h[0], h[1], clampf((u + ua) / (ua + ub), 0.0, 1.0)) + float(b["hump"]) * swell


func _on_bridge(x: float, z: float, past := 0.0) -> Array:
	var c: Variant = cells.get(Vector2i(floori(x / CELL), floori(z / CELL)))
	if c == null:
		return []
	for id: int in ((c as Array)[1] as Array):
		var b: Dictionary = bridges[id]
		var q := _uv(b, Vector2(x, z))
		if absf(q.y) <= float(b["W"]) + past and q.x >= -float(b["ua"]) and q.x <= float(b["ub"]):
			return [b, q]
	return []


## the bed of a street where a bridge carries it, NAN off them (er_town.gd _gy, while the streets are drawn)
func level_at(x: float, z: float) -> float:
	var B := _on_bridge(x, z, 0.4)
	return level(B[0], (B[1] as Vector2).x, (B[1] as Vector2).y) if not B.is_empty() else NAN


## how high a bridge's street lies over its bed: its own lift, let down to the ground over the last metre and a half
func _lift(b: Dictionary, u: float) -> float:
	return float(b["lift"]) * smoothstep(0.0, 1.5, minf(u + float(b["ua"]), float(b["ub"]) - u))


## what stands over the ground at a point: a bridge, a walk, a ledge, a verge, the channel's floor; NAN where the ground is
func deck_at(x: float, z: float) -> float:
	var B := _on_bridge(x, z)
	if not B.is_empty():
		var q: Vector2 = B[1]
		return level(B[0], q.x, q.y) + _lift(B[0], q.x)
	var N := _near(x, z)
	if N.is_empty() or z < CHUTE_TO or (z < WALKS_TO and absf(float(N[1])) >= LAP):
		return NAN
	var t: float = N[0]
	var o := absf(float(N[1]))
	var sd := 0 if float(N[1]) > 0.0 else 1
	if o < LAP:
		return _read(wat, t) - BED
	if o < walk.x:
		return _read(wat, t) + LEDGE_UP
	if o <= walk.y:
		return _read(tops[sd], t)
	return _verge_y(_row(t), sd, o) if o < _read(reach[sd], t) else NAN


## whether a straight walk from a to b goes into its channel anywhere but over a bridge, or on to a bridge or off it over its side.
## Its walks are walked on: a door may stand on one
func blocks(a: Vector2, b: Vector2) -> bool:
	var n := maxi(1, ceili(a.distance_to(b)))
	var was: Array = []
	for i in range(n + 1):
		var q := a.lerp(b, float(i) / n)
		var now: Array = []
		if cells.has(Vector2i(floori(q.x / CELL), floori(q.y / CELL))):
			now = _on_bridge(q.x, q.y)
			if now.is_empty():
				var N := _near(q.x, q.y)
				if not N.is_empty() and absf(float(N[1])) < walk.x + 0.3:
					return true
		if i > 0 and now.is_empty() != was.is_empty():
			var B := was if now.is_empty() else now
			var u := (B[1] as Vector2).x
			if u > -float(B[0]["ua"]) + 1.5 and u < float(B[0]["ub"]) - 1.5:
				return true
		was = now
	return false


## whether a thing that needs `m` metres round it stands clear of its channel, its verges and its bridges
func clear_of(x: float, z: float, m: float) -> bool:
	for o: Vector2 in [Vector2.ZERO, Vector2(m, 0.0), Vector2(-m, 0.0), Vector2(0.0, m), Vector2(0.0, -m)]:
		if not _near(x + o.x, z + o.y).is_empty() or not _on_bridge(x + o.x, z + o.y).is_empty():
			return false
	return true


# ------------------------------------------------------------------------------------------------------------ its drawing
func build(parent: Node3D) -> void:
	var M := Masonry.new()
	for r: Array in _runs():
		_draw_walks(M, _rows(float(r[0]), float(r[1]), r[2], r[3]))
	for b: Dictionary in bridges:       # the ledge goes on under a bridge
		_draw_ledge(M, _rows(float((b["faces"] as Array)[0]), float((b["faces"] as Array)[1]), b["dir"], b["dir"]))
	_draw_mouth(M)
	var F := _rows(0.0, _t_at_z(CHUTE_TO))
	for k in range(F.size() - 1):
		var ya := float(F[k]["y"]) - BED
		var yb := float(F[k + 1]["y"]) - BED
		M.face("flagstone", _at3(F[k], 1.0, LAP, ya), _at3(F[k + 1], 1.0, LAP, yb), _at3(F[k + 1], -1.0, LAP, yb), _at3(F[k], -1.0, LAP, ya), Vector3.UP)
	M.emit(parent, "RillWalks")
	_head(parent)
	_draw_verges(parent)


func build_bridges(parent: Node3D) -> void:
	var M := Masonry.new()
	for b: Dictionary in bridges:
		_draw_bridge(M, b)
	M.emit(parent, "RillBridges")


func _band(M: Masonry, mat: String, A: Dictionary, B: Dictionary, sg: float, o0: float, a0: float, b0: float, o1: float, a1: float, b1: float, toward: Vector3) -> void:
	M.face(mat, _at3(A, sg, o0, a0), _at3(B, sg, o0, b0), _at3(B, sg, o1, b1), _at3(A, sg, o1, a1), toward)


static func _out(R: Dictionary, sg: float) -> Vector3:
	var d: Vector2 = R["d"]
	return Vector3(d.x, 0.0, d.y) * sg


func _draw_ledge(M: Masonry, R: Array) -> void:
	for k in range(R.size() - 1):
		var A: Dictionary = R[k]
		var B: Dictionary = R[k + 1]
		var ya := float(A["y"]) + LEDGE_UP
		var yb := float(B["y"]) + LEDGE_UP
		for sg: float in [1.0, -1.0]:
			_band(M, "marble_wall", A, B, sg, LAP, ya - 0.5, yb - 0.5, LAP, ya, yb, -_out(A, sg))
			_band(M, "marble_wall", A, B, sg, LAP, ya, yb, walk.x, ya, yb, Vector3.UP)


func _draw_walks(M: Masonry, R: Array) -> void:
	_draw_ledge(M, R)
	var hem := 0.24                 # the marble either side of the paving
	for k in range(R.size() - 1):
		var A: Dictionary = R[k]
		var B: Dictionary = R[k + 1]
		for sd in range(2):
			var sg := 1.0 if sd == 0 else -1.0
			var ta: float = (A["top"] as Array)[sd]
			var tb: float = (B["top"] as Array)[sd]
			_band(M, "marble_wall", A, B, sg, walk.x, float(A["y"]), float(B["y"]), walk.x, ta, tb, -_out(A, sg))
			_band(M, "marble_wall", A, B, sg, walk.x, ta, tb, walk.x + hem, ta, tb, Vector3.UP)
			_band(M, "flagstone", A, B, sg, walk.x + hem, ta, tb, walk.y - hem, ta, tb, Vector3.UP)
			_band(M, "marble_wall", A, B, sg, walk.y - hem, ta, tb, walk.y, ta, tb, Vector3.UP)
			_band(M, "marble_wall", A, B, sg, walk.y, ta, tb, walk.y, ta - DEEP, tb - DEEP, _out(A, sg))


## at the shore the walks end in a pier either side, and kerbs hold the water down the bank to under the lake
func _draw_mouth(M: Masonry) -> void:
	var t0 := _t_at_z(WALKS_TO)
	for P: Array in _mouth_piers():
		var at: Transform3D = P[0]
		var h: float = P[1]
		var K := Masonry.new(at)
		K.parts = M.parts           # (drawn with the rest)
		K.box("marble_wall", Vector3(-0.8, -1.2, -0.4), Vector3(0.8, h, 0.4), "y")
		K.box("ashlar_plinth", Vector3(-0.88, h, -0.48), Vector3(0.88, h + 0.14, 0.48))
		K.shaft("gold_trim", Vector3(0.0, h + 0.14, 0.0), 0.1, 0.16, 0.12)
		K.ball("gold_trim", Vector3(0.0, h + 0.44, 0.0), 0.24, 14)
	var R := _rows(t0, _t_at_z(CHUTE_TO))
	for k in range(R.size() - 1):
		var A: Dictionary = R[k]
		var B: Dictionary = R[k + 1]
		var ya := float(A["y"]) + 0.16
		var yb := float(B["y"]) + 0.16
		for sg: float in [1.0, -1.0]:
			_band(M, "marble_wall", A, B, sg, LAP, ya - 0.6, yb - 0.6, LAP, ya, yb, -_out(A, sg))
			_band(M, "marble_wall", A, B, sg, LAP, ya, yb, 2.75, ya, yb, Vector3.UP)
			_band(M, "marble_wall", A, B, sg, 2.75, ya, yb, 2.75, ya - 1.6, yb - 1.6, _out(A, sg))
	var E: Dictionary = R[R.size() - 1]
	for sg: float in [1.0, -1.0]:
		var y := float(E["y"]) + 0.16
		M.face("marble_wall", _at3(E, sg, LAP, y - 1.6), _at3(E, sg, LAP, y), _at3(E, sg, 2.75, y), _at3(E, sg, 2.75, y - 1.6),
			Vector3((E["d"] as Vector2).y, 0.0, -(E["d"] as Vector2).x) * -1.0)


## the two piers the walks end in: [their frame (z up the rill), their height over their foot]
func _mouth_piers() -> Array:
	var R := _row(_t_at_z(WALKS_TO))
	var out: Array = []
	for sd in range(2):
		var sg := 1.0 if sd == 0 else -1.0
		var p := _at3(R, sg, 3.2, float((R["top"] as Array)[sd]))
		var d: Vector2 = R["d"]
		out.append([Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), p), 0.55])
	return out


## THE SPRING-HEAD: a wall across the channel's head, the water out of an arched mouth in it
func _head_frame() -> Transform3D:
	var d := (pts[1] - pts[0]).normalized()
	return Transform3D(Basis(Vector3.UP, atan2(d.x, d.y)), Vector3(pts[0].x, wat[0], pts[0].y))


func _head(parent: Node3D) -> void:
	var M := Masonry.new(_head_frame())       # x across, z down the rill, y over its water
	var hw := 5.0
	var z0 := -0.55
	var z1 := 0.75
	var top := 2.3
	var m := 2.12                              # half the mouth
	for sx: float in [-1.0, 1.0]:
		M.box("ashlar_plinth", Vector3(minf(m * sx, hw * sx), -DEEP, z0), Vector3(maxf(m * sx, hw * sx), top, z1), "yY")
		M.box("marble_wall", Vector3((hw - 0.45) * sx - 0.5, -DEEP, z0 - 0.08), Vector3((hw - 0.45) * sx + 0.5, top + 0.1, z1 + 0.1), "y")
		M.box("marble_wall", Vector3((hw - 0.45) * sx - 0.58, top + 0.1, z0 - 0.16), Vector3((hw - 0.45) * sx + 0.58, top + 0.24, z1 + 0.18))
		M.shaft("gold_trim", Vector3((hw - 0.45) * sx, top + 0.24, 0.1), 0.12, 0.2, 0.14)
		M.ball("gold_trim", Vector3((hw - 0.45) * sx, top + 0.58, 0.1), 0.28, 16)
	# over the mouth, a low arch with its marble ring
	var n := 10
	var spring := 0.62
	var rise := 0.62
	var arc := func(k: float) -> Vector3:
		var x := lerpf(-m, m, k)
		return Vector3(x, spring + rise * (1.0 - (x / m) * (x / m)), 0.0)
	for k in range(n):
		var a: Vector3 = arc.call(float(k) / n)
		var b: Vector3 = arc.call(float(k + 1) / n)
		M.hexa("ashlar_plinth", [Vector3(a.x, top, z0), Vector3(b.x, top, z0), Vector3(b.x, top, z1), Vector3(a.x, top, z1)],
			[Vector3(a.x, a.y, z0), Vector3(b.x, b.y, z0), Vector3(b.x, b.y, z1), Vector3(a.x, a.y, z1)], "t13")
		var ra := a + Vector3(a.x * 0.12, 0.26, 0.0)
		var rb := b + Vector3(b.x * 0.12, 0.26, 0.0)
		M.hexa("marble_wall", [Vector3(ra.x, ra.y, z1 - 0.1), Vector3(rb.x, rb.y, z1 - 0.1), Vector3(rb.x, rb.y, z1 + 0.06), Vector3(ra.x, ra.y, z1 + 0.06)],
			[Vector3(a.x, a.y - 0.02, z1 - 0.1), Vector3(b.x, b.y - 0.02, z1 - 0.1), Vector3(b.x, b.y - 0.02, z1 + 0.06), Vector3(a.x, a.y - 0.02, z1 + 0.06)], "013")
	M.box("marble_black", Vector3(-m, -DEEP, 0.02), Vector3(m, spring + rise + 0.05, 0.06), "xXyYz")      # the dark behind the mouth
	M.box("marble_wall", Vector3(-hw + 0.95, top, z0 - 0.08), Vector3(hw - 0.95, top + 0.16, z1 + 0.08), "xX")
	M.box("gold_trim", Vector3(-hw + 0.95, top - 0.14, z1), Vector3(hw - 0.95, top - 0.07, z1 + 0.03), "zxX")
	M.emit(parent, "RillSpringHead")


## the verges: the town's own ground (its material, its colours by the bake's wet and the slope), laid from the walks out to
## where the bake left it
func _draw_verges(parent: Node3D) -> void:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var C := PackedColorArray()
	var I := PackedInt32Array()
	var cols := 4
	for r: Array in _runs():
		var R := _rows(float(r[0]), float(r[1]), r[2], r[3])
		for sd in range(2):
			var sg := 1.0 if sd == 0 else -1.0
			var k0 := V.size()
			for A: Dictionary in R:
				for c in range(cols):
					var o := lerpf(walk.y, float((A["out"] as Array)[sd]), float(c) / float(cols - 1))
					var q := _at3(A, sg, o, 0.0)
					q.y = _verge_y(A, sd, o)
					var g := Vector3(float(ground.call("height_at", q.x - 4.0, q.z)) - float(ground.call("height_at", q.x + 4.0, q.z)), 8.0,
						float(ground.call("height_at", q.x, q.z - 4.0)) - float(ground.call("height_at", q.x, q.z + 4.0))).normalized()
					V.append(q)
					N.append(g)
					C.append(Color(float(ground.call("wet_at", q.x, q.z)), clampf((g.y - 0.95) / 0.045, 0.0, 1.0), 0.0, 1.0))
			for k in range(R.size() - 1):
				for c in range(cols - 1):
					var a := k0 + k * cols + c
					var b := a + cols
					if sd == 0:
						I.append_array([a, b, a + 1, a + 1, b, b + 1])
					else:
						I.append_array([a, a + 1, b, a + 1, b + 1, b])
	if I.is_empty():
		return
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = I
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mi := MeshInstance3D.new()
	mi.name = "RillVerges"
	mi.mesh = mesh
	mi.material_override = ground.get("mat_ground")
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


## how high the arch's underside stands at `q` of the half-opening from the water's middle (0 the crown, 1 the springing)
func _soffit(b: Dictionary, u: float, v: float, q: float) -> float:
	return level(b, u, v) + float(b["lift"]) - CROWN - RISE * q * q


func _draw_bridge(M: Masonry, b: Dictionary) -> void:
	var hw: float = b["hw"]
	var W: float = b["W"]
	var ua: float = b["ua"]
	var ub: float = b["ub"]
	var lift: float = b["lift"]
	var p3 := func(u: float, v: float, y: float) -> Vector3:
		var q := _at(b, u, v)
		return Vector3(q.x, y, q.y)
	var post := 4.35 if bool(b["wide"]) else 4.2
	for sg: float in [-1.0, 1.0]:
		var X := _crossing(b, (W - 0.1) * sg)
		var u0: float = X["u"]
		var open := SPAN * absf(float(X["left"]))
		# its side: the kerb at the street's edge down to the ground, and over the water down to the arch
		var us: Array[float] = [-ua, ub]
		for q in range(-4, 5):
			us.append(u0 + open * q / 4.0)
		for u: float in [-9.0, -7.4, -5.8, -FLAT, FLAT, 5.8, 7.4, 9.0]:
			if u > -ua + 0.3 and u < ub - 0.3:
				us.append(u)
		for e: Array in (b["line"] as Array):
			if float(e[0]) > -ua + 0.3 and float(e[0]) < ub - 0.3 and absf(float(e[0])) > open + 0.5:
				us.append(float(e[0]))
		us.sort()
		for i in range(us.size() - 1):
			var a := us[i]
			var c := us[i + 1]
			if c - a < 0.02:
				continue
			var over := absf((a + c) * 0.5 - u0) < open
			var T := [level(b, a, hw * sg) + lift + KERB, level(b, c, hw * sg) + lift + KERB]
			var F: Array = []
			for u: float in [a, c]:
				if over:
					F.append(_soffit(b, u, hw * sg, absf(u - u0) / open))
				else:
					var q := _at(b, u, W * sg)
					F.append(minf(_drawn(q.x, q.y) - DEEP, float(X["y"]) - DEEP if absf(u - u0) < walk.y + 1.0 else INF))
			M.hexa("ashlar_plinth", [p3.call(a, (hw - 0.04) * sg, T[0]), p3.call(c, (hw - 0.04) * sg, T[1]), p3.call(c, W * sg, T[1]), p3.call(a, W * sg, T[0])],
				[p3.call(a, (hw - 0.04) * sg, F[0]), p3.call(c, (hw - 0.04) * sg, F[1]), p3.call(c, W * sg, F[1]), p3.call(a, W * sg, F[0])],
				("b" if not over else "") + ("" if i == 0 else "3") + ("" if i == us.size() - 2 else "1"))
		# its parapet between two posts, a gilt ball on each
		var rail: float = b["rail"]
		var y0 := level(b, -post, hw * sg) + lift + KERB
		var y1 := level(b, post, hw * sg) + lift + KERB
		M.hexa("ashlar_plinth", [p3.call(-post, (hw + 0.02) * sg, y0 + rail), p3.call(post, (hw + 0.02) * sg, y1 + rail), p3.call(post, (W - 0.06) * sg, y1 + rail), p3.call(-post, (W - 0.06) * sg, y0 + rail)],
			[p3.call(-post, (hw + 0.02) * sg, y0 - 0.1), p3.call(post, (hw + 0.02) * sg, y1 - 0.1), p3.call(post, (W - 0.06) * sg, y1 - 0.1), p3.call(-post, (W - 0.06) * sg, y0 - 0.1)], "tb13")
		M.hexa("marble_wall", [p3.call(-post, (hw - 0.05) * sg, y0 + rail + 0.12), p3.call(post, (hw - 0.05) * sg, y1 + rail + 0.12), p3.call(post, (W + 0.01) * sg, y1 + rail + 0.12), p3.call(-post, (W + 0.01) * sg, y0 + rail + 0.12)],
			[p3.call(-post, (hw - 0.05) * sg, y0 + rail), p3.call(post, (hw - 0.05) * sg, y1 + rail), p3.call(post, (W + 0.01) * sg, y1 + rail), p3.call(-post, (W + 0.01) * sg, y0 + rail)], "13")
		var h := (W - hw) * 0.5 + 0.09
		for e: Array in [[-post, y0], [post, y1]]:
			var c: Vector3 = p3.call(float(e[0]), (hw + W) * 0.5 * sg, float(e[1]))
			var d: Vector2 = b["dir"]
			var K := Masonry.new(Transform3D(Basis(Vector3.UP, atan2(-d.y, d.x)), c))
			K.parts = M.parts
			K.box("marble_wall", Vector3(-h, -0.9, -h), Vector3(h, rail + 0.26, h), "y")
			K.box("marble_wall", Vector3(-h - 0.05, rail + 0.26, -h - 0.05), Vector3(h + 0.05, rail + 0.36, h + 0.05))
			K.shaft("gold_trim", Vector3(0.0, rail + 0.36, 0.0), 0.08, h * 0.5, h * 0.36)
			K.ball("gold_trim", Vector3(0.0, rail + 0.4 + h * 0.62, 0.0), h * 0.66, 14)
	# under it: the arch from face to face and the walls it springs from, and over the arch a slab under the street (the
	# street's strip casts no shadow)
	var vs := [-W + 0.02, 0.0, W - 0.02]
	for j in range(2):
		var va: float = vs[j]
		var vb: float = vs[j + 1]
		var A := _crossing(b, va)
		var B := _crossing(b, vb)
		var oa := SPAN * absf(float(A["left"]))
		var ob := SPAN * absf(float(B["left"]))
		var n := 8
		for i in range(n):
			var q0 := float(i) / n * 2.0 - 1.0
			var q1 := float(i + 1) / n * 2.0 - 1.0
			var c := func(X: Dictionary, o: float, v: float, q: float) -> Vector3:
				var u := float(X["u"]) + o * q
				return p3.call(u, v, _soffit(b, u, v, q))
			M.face("ashlar_plinth", c.call(A, oa, va, q0), c.call(A, oa, va, q1), c.call(B, ob, vb, q1), c.call(B, ob, vb, q0), Vector3.DOWN)
		for q: float in [-1.0, 1.0]:
			var ea := float(A["u"]) + oa * q
			var eb := float(B["u"]) + ob * q
			var d: Vector2 = (b["dir"] as Vector2) * -q
			M.face("ashlar_plinth", p3.call(ea, va, float(A["y"]) - 0.5), p3.call(ea, va, _soffit(b, ea, va, 1.0)), p3.call(eb, vb, _soffit(b, eb, vb, 1.0)), p3.call(eb, vb, float(B["y"]) - 0.5), Vector3(d.x, 0.0, d.y))
		M.face("ashlar_plinth", p3.call(-FLAT, va, level(b, -FLAT, va) + lift - 0.08), p3.call(FLAT, va, level(b, FLAT, va) + lift - 0.08),
			p3.call(FLAT, vb, level(b, FLAT, vb) + lift - 0.08), p3.call(-FLAT, vb, level(b, -FLAT, vb) + lift - 0.08), Vector3.UP)


# ------------------------------------------------------------------------------------------------------------ its volumes
func add_colliders(body: StaticBody3D) -> int:
	var n0 := body.get_child_count()
	var I := Transform3D.IDENTITY
	for r: Array in _runs():
		var R := _rows(float(r[0]), float(r[1]), r[2], r[3])
		for sd in range(2):
			var sg := 1.0 if sd == 0 else -1.0
			var ledge := func(A: Dictionary) -> Vector3: return _at3(A, sg, (LAP + walk.x) * 0.5, float(A["y"]) + LEDGE_UP)
			var path := func(A: Dictionary) -> Vector3: return _at3(A, sg, (walk.x + walk.y) * 0.5, float((A["top"] as Array)[sd]))
			for E: Array in _spans(R, ledge):
				Masonry.ramp(body, I, E[0], E[1], (walk.x - LAP) * 0.5, 0.6)
			for E: Array in _spans(R, path):
				Masonry.ramp(body, I, E[0], E[1], (walk.y - walk.x) * 0.5, 1.0)
			for k in range(R.size() - 1):
				var q: Array = []
				for P: Array in [[R[k], false], [R[k], true], [R[k + 1], true], [R[k + 1], false]]:
					var A: Dictionary = P[0]
					var o: float = float((A["out"] as Array)[sd]) if bool(P[1]) else walk.y
					q.append(_at3(A, sg, o, _verge_y(A, sd, o)))
				Masonry.slab(body, q, 0.5)
	for E: Array in _spans(_rows(0.0, _t_at_z(CHUTE_TO)), func(A: Dictionary) -> Vector3: return _at3(A, 1.0, 0.0, float(A["y"]) - BED)):
		Masonry.ramp(body, I, E[0], E[1], LAP, 0.5)
	for b: Dictionary in bridges:
		_collide_bridge(body, b)
	# the mouth's piers and kerbs, the spring-head's wall
	for P: Array in _mouth_piers():
		Masonry.solid(body, P[0], Vector3(-0.8, -1.2, -0.4), Vector3(0.8, float(P[1]) + 0.6, 0.4))
	var C := _rows(_t_at_z(WALKS_TO), _t_at_z(CHUTE_TO))
	for sg: float in [1.0, -1.0]:
		for E: Array in _spans(C, func(A: Dictionary) -> Vector3: return _at3(A, sg, 2.4, float(A["y"]) + 0.16)):
			Masonry.ramp(body, I, E[0], E[1], 0.35, 1.2)
	Masonry.solid(body, _head_frame(), Vector3(-5.0, -DEEP, -0.55), Vector3(5.0, 2.46, 0.75))
	stats["colliders"] = body.get_child_count() - n0
	return stats["colliders"]


## a line through the rows as few straight pieces as keep within 3 cm of it, each run on a hand past its ends
static func _spans(R: Array, at: Callable) -> Array:
	var P: Array[Vector3] = []
	for A: Dictionary in R:
		P.append(at.call(A))
	var out: Array = []
	var a := 0
	while a < P.size() - 1:
		var c := a + 1
		while c + 1 < P.size():
			var straight := true
			for i in range(a + 1, c + 1):
				var near := Geometry3D.get_closest_point_to_segment(P[i], P[a], P[c + 1])
				if near.distance_to(P[i]) > 0.03:
					straight = false
					break
			if not straight:
				break
			c += 1
		var d := (P[c] - P[a]).normalized() * 0.1
		out.append([P[a] - d, P[c] + d])
		a = c
	return out


func _collide_bridge(body: StaticBody3D, b: Dictionary) -> void:
	var W: float = b["W"]
	var ua: float = b["ua"]
	var ub: float = b["ub"]
	var hw: float = b["hw"]
	var top := func(u: float, v: float) -> Vector3:
		var q := _at(b, u, v)
		return Vector3(q.x, level(b, u, v) + _lift(b, u), q.y)
	var us: Array[float] = [-ua, -ua + 0.8, ub - 0.8, ub, -FLAT, FLAT]
	for e: Array in (b["line"] as Array):
		if float(e[0]) > -ua + 0.4 and float(e[0]) < ub - 0.4:
			us.append(float(e[0]))
	us.sort()
	var cut: Array[float] = [us[0]]
	for u: float in us:
		var n := ceili((u - cut[-1]) / 1.7)
		var from := cut[-1]
		if u - from < 0.05:
			continue
		for i in range(1, n + 1):
			cut.append(lerpf(from, u, float(i) / n))
	for i in range(cut.size() - 1):
		for half: Array in [[-W, 0.0], [0.0, W]]:
			Masonry.slab(body, [top.call(cut[i], half[0]), top.call(cut[i + 1], half[0]), top.call(cut[i + 1], half[1]), top.call(cut[i], half[1])], 0.4)
	var post := (4.35 if bool(b["wide"]) else 4.2) + (W - hw) * 0.5 + 0.09
	for sg: float in [-1.0, 1.0]:
		var e: Array[Vector3] = []
		for u: float in [-post, post]:
			var q := _at(b, u, (hw + W) * 0.5 * sg)
			e.append(Vector3(q.x, level(b, u, hw * sg) + float(b["lift"]) + KERB + float(b["rail"]) + 0.12, q.y))
		Masonry.ramp(body, Transform3D.IDENTITY, e[0], e[1], (W - hw) * 0.5 + 0.04, float(b["rail"]) + 0.4)
