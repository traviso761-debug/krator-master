## A town's ways as a graph (2026-12-17): where they meet, the pieces between, and the lanes a cart or a caravan keeps to.
## Pure data on the laid plan's ways ([{pts: [[x, z], ...], w, cls}], as tools/check_streets.py reads them); safe on a worker.
##   var G := KWays.graph(ways)            nodes (junctions and free ends) and edges (each way cut where another meets it)
##   KWays.mouths(G)                       each junction's arms and how far back each arm's strip stops (EsTown's patches)
##   KWays.route(G, from, to)              a lane path (keeping right) from the nearest way point to the nearest way point
##   var f := KWays.Follower.new(path)     f.advance(metres) -> {p: Vector2, dir: Vector2, done}
## EsTown.build_streets draws each edge as a strip stopped short of its junctions and fills each junction with one patch, in
## place of strips overlapping at every crossing (lifted apart by a stagger); a free end keeps its round cap.
## The ideas are godot-road-generator's (MIT, (c) 2024 Moo-Ack! Productions; THIRD_PARTY_NOTICES.md): its intersection
## n-gon and its lanes with agents that follow them. No code of it is here.
class_name KWays
extends RefCounted

const SNAP_M := 3.0          # an end this near another way (or half its width, if more) meets it there
const MERGE_M := 2.0         # junction points this near are one junction
const STRAIGHT_COS := -0.94  # two arms this near opposite (about 160 degrees) are one road going straight on


## the ways' graph: {nodes: [{p: Vector2, arms: [[edge, end]]}], edges: [{a, b, pts: PackedVector2Array, w, cls, way, len}]}.
## An arm's end is 0 where the edge starts at the node and 1 where it ends there.
static func graph(ways: Array, snap := SNAP_M) -> Dictionary:
	var lines: Array = []
	for w_v: Variant in ways:
		var w: Dictionary = w_v
		var pl := PackedVector2Array()
		for p_v: Variant in (w.get("pts", []) as Array):
			var q := Vector2(float((p_v as Array)[0]), float((p_v as Array)[1]))
			if pl.is_empty() or pl[-1].distance_to(q) > 0.05:
				pl.append(q)
		lines.append(pl)
	# each way's bounds: two ways apart are passed over whole (every segment against every other took a minute in a town of
	# 700 ways and 32,000 points: Jabal, 2026-12-23). A hair wide, for the ways that only touch
	var boxes: Array[Rect2] = []
	for pl: PackedVector2Array in lines:
		boxes.append(_bounds(pl).grow(0.05))
	# the cuts on each way: [arc length, point]; its own ends first
	var cuts: Array = []
	for i in lines.size():
		var pl: PackedVector2Array = lines[i]
		var c: Array = []
		if pl.size() >= 2:
			c.append([0.0, pl[0]])
			c.append([_len(pl), pl[-1]])
		cuts.append(c)
	for i in lines.size():
		var A: PackedVector2Array = lines[i]
		if A.size() < 2:
			continue
		for j in lines.size():
			if j == i or (lines[j] as PackedVector2Array).size() < 2:
				continue
			var B: PackedVector2Array = lines[j]
			var hw_b := float((ways[j] as Dictionary).get("w", 5.0)) * 0.5
			# an end of A on B (a T): cut B there and move A's end onto it
			for e in 2:
				var pe: Vector2 = A[0] if e == 0 else A[-1]
				if not boxes[j].grow(maxf(snap, hw_b)).has_point(pe):
					continue
				var nb := _nearest(B, pe)
				if float(nb["d"]) <= maxf(snap, hw_b):
					(cuts[j] as Array).append([float(nb["s"]), nb["p"]])
					var ce: Array = cuts[i]
					ce[0 if e == 0 else 1][1] = nb["p"]
			# A crossing B (an X), once a pair
			if j > i and boxes[i].intersects(boxes[j], true):
				var sa := 0.0
				for k in A.size() - 1:
					if not Rect2(A[k], Vector2.ZERO).expand(A[k + 1]).intersects(boxes[j], true):
						sa += A[k].distance_to(A[k + 1])
						continue
					var sb := 0.0
					for m in B.size() - 1:
						var x: Variant = Geometry2D.segment_intersects_segment(A[k], A[k + 1], B[m], B[m + 1])
						if x != null:
							var xp: Vector2 = x
							(cuts[i] as Array).append([sa + A[k].distance_to(xp), xp])
							(cuts[j] as Array).append([sb + B[m].distance_to(xp), xp])
						sb += B[m].distance_to(B[m + 1])
					sa += A[k].distance_to(A[k + 1])
	# the junctions: every cut point, merged within MERGE_M
	var nodes: Array = []
	var cells := {}          # MERGE_M cell -> the nodes in it: the first made within MERGE_M is in the point's cell or one beside it
	var node_of := func(p: Vector2) -> int:
		var c := Vector2i((p / MERGE_M).floor())
		var first := -1
		for dx in range(-1, 2):
			for dy in range(-1, 2):
				for n: int in (cells.get(c + Vector2i(dx, dy), []) as Array):
					if (first < 0 or n < first) and ((nodes[n] as Dictionary)["p"] as Vector2).distance_to(p) <= MERGE_M:
						first = n
		if first >= 0:
			return first
		nodes.append({"p": p, "arms": []})
		if not cells.has(c):
			cells[c] = []
		(cells[c] as Array).append(nodes.size() - 1)
		return nodes.size() - 1
	var edges: Array = []
	for i in lines.size():
		var pl: PackedVector2Array = lines[i]
		if pl.size() < 2:
			continue
		var c: Array = cuts[i]
		var ends: Array = [c[0], c[1]]
		var mids: Array = c.slice(2)
		mids.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
		var seq: Array = [ends[0]]
		var L := _len(pl)
		for m: Array in mids:
			if float(m[0]) > 0.3 and float(m[0]) < L - 0.3 and float(m[0]) - float((seq[-1] as Array)[0]) > 0.3:
				seq.append(m)
		seq.append(ends[1])
		var W: Dictionary = ways[i]
		for k in seq.size() - 1:
			var s0 := float((seq[k] as Array)[0])
			var s1 := float((seq[k + 1] as Array)[0])
			if s1 - s0 < 0.3:
				continue
			var pts := _sub(pl, s0, s1)
			pts[0] = (seq[k] as Array)[1]
			pts[-1] = (seq[k + 1] as Array)[1]
			var na: int = node_of.call(pts[0])
			var nb: int = node_of.call(pts[-1])
			pts[0] = (nodes[na] as Dictionary)["p"]
			pts[-1] = (nodes[nb] as Dictionary)["p"]
			# (a way that runs on a step past the way it meets is cut there twice, where it crosses and where its end is moved
			# to: the stub between is a loop on one junction, no strip, and its missing mouth left the junction unpaved)
			if na == nb and _len(pts) < 2.0 * maxf(snap, float(W.get("w", 5.0))):
				continue
			var e := edges.size()
			edges.append({"a": na, "b": nb, "pts": pts, "w": float(W.get("w", 5.0)), "cls": str(W.get("cls", "side")), "way": i, "len": _len(pts)})
			((nodes[na] as Dictionary)["arms"] as Array).append([e, 0])
			((nodes[nb] as Dictionary)["arms"] as Array).append([e, 1])
	return {"nodes": nodes, "edges": edges}


## each junction (two arms or more) as its arms in turn round it (counter-clockwise from +x): [{node, p, arms: [{edge, end, dir,
## hw, r}]}], dir the arm's way out of the junction, r how far along it the arm's strip stops (its mouth). The mouths clear
## each other: an arm stops where its edge passes the next arm's edge on either side, at least half its width out, at most
## 0.45 of its length.
static func mouths(G: Dictionary) -> Array:
	var out: Array = []
	var nodes: Array = G["nodes"]
	var edges: Array = G["edges"]
	for n in nodes.size():
		var N: Dictionary = nodes[n]
		var arms_in: Array = N["arms"]
		if arms_in.size() < 2:
			continue
		var p: Vector2 = N["p"]
		var arms: Array = []
		for a_v: Variant in arms_in:
			var ed: Dictionary = edges[int((a_v as Array)[0])]
			var pts: PackedVector2Array = ed["pts"]
			var end := int((a_v as Array)[1])
			var q := _at(pts, minf(4.0, float(ed["len"]) * 0.4)) if end == 0 else _at(pts, float(ed["len"]) - minf(4.0, float(ed["len"]) * 0.4))
			var dir := (q - p).normalized() if q.distance_to(p) > 1e-4 else Vector2.RIGHT
			arms.append({"edge": int((a_v as Array)[0]), "end": end, "dir": dir, "hw": float(ed["w"]) * 0.5, "len": float(ed["len"]), "ang": dir.angle()})
		arms.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["ang"]) < float(b["ang"]))
		var k := arms.size()
		var hw_max := 0.0
		for A: Dictionary in arms:
			hw_max = maxf(hw_max, float(A["hw"]))
		for i in k:
			var A: Dictionary = arms[i]
			var r := float(A["hw"]) * 0.5
			for j in [(i + k - 1) % k, (i + 1) % k]:
				if j == i:
					continue
				var B: Dictionary = arms[j]
				var cs := (A["dir"] as Vector2).dot(B["dir"] as Vector2)
				if cs < STRAIGHT_COS:
					continue   # straight on: no corner between them
				var sn := absf((A["dir"] as Vector2).cross(B["dir"] as Vector2))
				# where A's side passes B's side: the corner, at this distance along A
				var d := (float(B["hw"]) + float(A["hw"]) * cs) / maxf(sn, 0.2)
				r = maxf(r, d)
			A["r"] = clampf(r + 0.4, float(A["hw"]) * 0.5, minf(3.0 * hw_max, float(A["len"]) * 0.45))
		out.append({"node": n, "p": p, "arms": arms})
	return out


## an edge's points with its ends stopped short by r0 (its start) and r1 (its end), metres along it
static func trimmed(pts: PackedVector2Array, r0: float, r1: float) -> PackedVector2Array:
	var L := _len(pts)
	if r0 + r1 >= L - 0.2:
		var m := (L - 0.2) / maxf(r0 + r1, 1e-3)
		r0 *= m
		r1 *= m
	return _sub(pts, r0, L - r1)


## THE LANES: a path from the way point nearest `from` to the way point nearest `to`, along the shortest run of edges, in the
## lane on the right of the way it travels (a quarter of the way's width off its line; on the line itself where a way is under
## 4 m), turning through each junction on a curve. Empty where the two are not joined.
static func route(G: Dictionary, from: Vector2, to: Vector2, keep_right := true) -> PackedVector2Array:
	var edges: Array = G["edges"]
	var nodes: Array = G["nodes"]
	if edges.is_empty():
		return PackedVector2Array()
	var sa := _snap_edge(G, from)
	var sb := _snap_edge(G, to)
	var ea: Dictionary = edges[int(sa["edge"])]
	var eb: Dictionary = edges[int(sb["edge"])]
	# Dijkstra on the nodes, seeded from both ends of the start edge
	var dist := {}
	var prev := {}
	var open := {}
	# (a closed way cut only at its seam starts and ends on one node: that node takes the nearer way round)
	var to_a := float(sa["s"])
	var to_b := float(ea["len"]) - float(sa["s"])
	dist[int(ea["a"])] = to_a
	dist[int(ea["b"])] = minf(to_b, float(dist[int(ea["a"])])) if int(ea["a"]) == int(ea["b"]) else to_b
	open[int(ea["a"])] = true
	open[int(ea["b"])] = true
	while not open.is_empty():
		var u := -1
		var best := INF
		for o_v: Variant in open.keys():
			if float(dist[o_v]) < best:
				best = float(dist[o_v])
				u = int(o_v)
		open.erase(u)
		for a_v: Variant in ((nodes[u] as Dictionary)["arms"] as Array):
			var e := int((a_v as Array)[0])
			var ed: Dictionary = edges[e]
			var v := int(ed["b"]) if int((a_v as Array)[1]) == 0 else int(ed["a"])
			var nd := best + float(ed["len"])
			if nd < float(dist.get(v, INF)):
				dist[v] = nd
				prev[v] = [u, e]
				open[v] = true
	# the end edge, entered from its nearer-in-total end
	var via_a := float(dist.get(int(eb["a"]), INF)) + float(sb["s"])
	var via_b := float(dist.get(int(eb["b"]), INF)) + float(eb["len"]) - float(sb["s"])
	var same := int(sa["edge"]) == int(sb["edge"])
	var direct := absf(float(sb["s"]) - float(sa["s"])) if same else INF
	var pieces: Array = []   # [edge, s_from, s_to]
	if direct <= minf(via_a, via_b):
		pieces.append([int(sa["edge"]), float(sa["s"]), float(sb["s"])])
	else:
		if is_inf(minf(via_a, via_b)):
			return PackedVector2Array()
		var last := int(eb["a"]) if via_a <= via_b else int(eb["b"])
		pieces.append([int(sb["edge"]), 0.0 if via_a <= via_b else float(eb["len"]), float(sb["s"])])
		var n := last
		while prev.has(n):
			var pr: Array = prev[n]
			var ed2: Dictionary = edges[int(pr[1])]
			var fwd := int(ed2["b"]) == n
			pieces.push_front([int(pr[1]), 0.0 if fwd else float(ed2["len"]), float(ed2["len"]) if fwd else 0.0])
			n = int(pr[0])
		# from the start point to the first node: along the start edge toward that node
		var first_node := n
		var toward_a := first_node == int(ea["a"]) and (first_node != int(ea["b"]) or to_a <= to_b)
		pieces.push_front([int(sa["edge"]), float(sa["s"]), 0.0 if toward_a else float(ea["len"])])
	var out := PackedVector2Array()
	for pc: Array in pieces:
		var ed3: Dictionary = edges[int(pc[0])]
		var s0 := float(pc[1])
		var s1 := float(pc[2])
		if absf(s1 - s0) < 0.05:
			continue
		var sub := _sub(ed3["pts"], minf(s0, s1), maxf(s0, s1))
		if s1 < s0:
			sub.reverse()
		var off := float(ed3["w"]) * 0.25 if keep_right and float(ed3["w"]) >= 4.0 else 0.0
		sub = _offset(sub, off)
		if not out.is_empty() and sub.size() > 0:
			out = _join(out, sub, minf(6.0, float(ed3["w"])))
		else:
			out.append_array(sub)
	return out


## the path's length (m)
static func length(pts: PackedVector2Array) -> float:
	return _len(pts)


## A cart's or a caravan's place along a lane path: advance(metres) moves it on and gives {p, dir, done}. (caravan_spawner.gd
## pose_along_polyline poses a hitched rig on the same path in 3D: KWays.lift(path, height))
class Follower extends RefCounted:
	var path: PackedVector2Array
	var s := 0.0
	var total := 0.0
	var _seg := 0
	var _seg_s := 0.0

	func _init(p_path: PackedVector2Array) -> void:
		path = p_path
		total = KWays.length(path)

	func advance(m: float) -> Dictionary:
		s = clampf(s + m, 0.0, total)
		if path.size() < 2:
			return {"p": path[0] if path.size() > 0 else Vector2.ZERO, "dir": Vector2.RIGHT, "done": true}
		while _seg < path.size() - 2 and _seg_s + path[_seg].distance_to(path[_seg + 1]) < s:
			_seg_s += path[_seg].distance_to(path[_seg + 1])
			_seg += 1
		var a := path[_seg]
		var b := path[_seg + 1]
		var L := maxf(a.distance_to(b), 1e-5)
		return {"p": a.lerp(b, clampf((s - _seg_s) / L, 0.0, 1.0)), "dir": (b - a) / L, "done": s >= total - 1e-4}


## a lane path on the ground: each point at height(x, z) + up
static func lift(path: PackedVector2Array, height: Callable, up := 0.0) -> PackedVector3Array:
	var out := PackedVector3Array()
	for q in path:
		out.append(Vector3(q.x, float(height.call(q.x, q.y)) + up, q.y))
	return out


# ------------------------------------------------------------------------------------------------------------ helpers
static func _len(pl: PackedVector2Array) -> float:
	var L := 0.0
	for k in range(1, pl.size()):
		L += pl[k - 1].distance_to(pl[k])
	return L


static func _bounds(pl: PackedVector2Array) -> Rect2:
	if pl.is_empty():
		return Rect2()
	var r := Rect2(pl[0], Vector2.ZERO)
	for q in pl:
		r = r.expand(q)
	return r


## the point s metres along
static func _at(pl: PackedVector2Array, s: float) -> Vector2:
	var acc := 0.0
	for k in range(1, pl.size()):
		var L := pl[k - 1].distance_to(pl[k])
		if acc + L >= s:
			return pl[k - 1].lerp(pl[k], clampf((s - acc) / maxf(L, 1e-6), 0.0, 1.0))
		acc += L
	return pl[-1]


## the polyline from s0 to s1 metres along
static func _sub(pl: PackedVector2Array, s0: float, s1: float) -> PackedVector2Array:
	var out := PackedVector2Array([_at(pl, s0)])
	var acc := 0.0
	for k in range(1, pl.size()):
		acc += pl[k - 1].distance_to(pl[k])
		if acc > s0 + 1e-4 and acc < s1 - 1e-4:
			out.append(pl[k])
	out.append(_at(pl, s1))
	return out


## the nearest point of a polyline to p: {p, s (metres along), d}
static func _nearest(pl: PackedVector2Array, p: Vector2) -> Dictionary:
	var best := {"p": pl[0], "s": 0.0, "d": p.distance_to(pl[0])}
	var acc := 0.0
	for k in range(1, pl.size()):
		var q := Geometry2D.get_closest_point_to_segment(p, pl[k - 1], pl[k])
		var d := p.distance_to(q)
		if d < float(best["d"]):
			best = {"p": q, "s": acc + pl[k - 1].distance_to(q), "d": d}
		acc += pl[k - 1].distance_to(pl[k])
	return best


static func _snap_edge(G: Dictionary, p: Vector2) -> Dictionary:
	var best := {"edge": 0, "s": 0.0, "d": INF}
	var edges: Array = G["edges"]
	for e in edges.size():
		var nb := _nearest((edges[e] as Dictionary)["pts"], p)
		if float(nb["d"]) < float(best["d"]):
			best = {"edge": e, "s": float(nb["s"]), "d": float(nb["d"])}
	return best


## a polyline moved `off` metres to the right of its travel (mitred at its bends)
static func _offset(pl: PackedVector2Array, off: float) -> PackedVector2Array:
	if absf(off) < 1e-4 or pl.size() < 2:
		return pl
	var out := PackedVector2Array()
	for k in pl.size():
		var d0 := (pl[k] - pl[k - 1]).normalized() if k > 0 else (pl[1] - pl[0]).normalized()
		var d1 := (pl[k + 1] - pl[k]).normalized() if k < pl.size() - 1 else d0
		var t := (d0 + d1).normalized() if (d0 + d1).length_squared() > 1e-6 else d1
		var rn := Vector2(t.y, -t.x)
		var m := clampf(1.0 / maxf(rn.dot(Vector2(d1.y, -d1.x)), 0.5), 1.0, 2.0)
		out.append(pl[k] + rn * off * m)
	return out


## two lane pieces joined through a junction on a quadratic curve: each trimmed back `r` from its junction end
static func _join(a: PackedVector2Array, b: PackedVector2Array, r: float) -> PackedVector2Array:
	var La := _len(a)
	var Lb := _len(b)
	var ta := minf(r, La * 0.45)
	var tb := minf(r, Lb * 0.45)
	var a2 := _sub(a, 0.0, La - ta)
	var b2 := _sub(b, tb, Lb)
	var p0 := a2[-1]
	var p2 := b2[0]
	var c := (a[-1] + b[0]) * 0.5
	for i in range(1, 6):
		var t := float(i) / 6.0
		a2.append(p0 * (1.0 - t) * (1.0 - t) + c * 2.0 * (1.0 - t) * t + p2 * t * t)
	a2.append_array(b2)
	return a2
