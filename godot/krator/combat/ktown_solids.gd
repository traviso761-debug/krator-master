class_name KTownSolids
extends RefCounted
## What stands in a fighter's way in a town (the owner, 2026-12-17: "NPCs must not walk through walls"): one list of a
## town's solids, built from the town's own records (its plan's lots and kit buildings' footprints, its wall runs, the
## modular houses' footprints, the furniture records), never written by hand for a site. A solid is a convex outline on
## the plan with the heights it stands between. One list serves everything that must not pass through a building:
## KNav bakes them into a side's navigation mesh (krator/hazard/knav.gd), KPartyCombat checks a straight leg against them,
## a fighter's step never ends inside one (krator/party/kparty_member.gd, krator/combat/kfight_body.gd), and arrows in
## flight are to hit them (segment_hit).
##
##   var S := KTownSolids.new()
##   S.add_box("lot:12", "house", Vector2(x, z), w, d, ry, y0, y1)     ry as a lot's: local (u, v) -> (u c + v s, -u s + v c)
##   S.add_lots(lots, dims_fn)  S.add_wall_runs(runs)  S.add_modhouses(houses)  S.add_furniture(records, dims)
##   S.inside(p, pad) -> the solid p stands in (grown by pad), {} when none
##   S.push_out(p, pad) -> p moved the shortest way out of any solid
##   S.step_out(was, now, pad) -> where a step from `was` toward `now` may end (slid along a wall, or held)
##   S.segment_hit(a, b, pad) -> the fraction of a -> b where it first enters a solid, -1 when it is clear
##   S.route(a, b, pad) -> [points] a straight way from a to b if clear, else round the solids' corners
##   S.in_rect(rect) -> the solids whose outline meets a plan rectangle (x, z)

const CELL := 16.0               # the index's cell (m)
const BODY_R := 0.3              # a fighter's body round its feet: a step never ends with it in a wall
const PLAN_PAD := 0.45           # how far a way kept clear of a solid passes its faces (the nav's agent radius, less a hand)
const ROUTE_SOLIDS_M := 25.0     # a detour looks at the solids this far round its ends
const ROUTE_NODES := 160         # ... and at most this many of their corners

var solids: Array = []           # [{id, kind, pts: PackedVector2Array (anticlockwise on x, z), n: [Vector2], c: PackedFloat32Array, y0, y1, box: Rect2}]
var rev := 0                     # bumped each time a solid is added or taken away (a nav keyed on it bakes again)
var _grid: Dictionary = {}       # Vector2i cell -> [index]
var _by_id: Dictionary = {}


# ------------------------------------------------------------------------------------------------ building it
## a convex outline (Vector2 x, z) standing from y0 to y1. Returns its index, -1 if it is no outline
func add_poly(id: String, kind: String, pts_in: Array, y0: float, y1: float) -> int:
	var pts := PackedVector2Array()
	for q: Variant in pts_in:
		pts.append(q as Vector2)
	if pts.size() < 3:
		return -1
	var area := 0.0
	for i in pts.size():
		var a := pts[i]
		var b := pts[(i + 1) % pts.size()]
		area += a.x * b.y - b.x * a.y
	if absf(area) < 1e-4:
		return -1
	if area < 0.0:
		pts.reverse()
	var ns: Array = []
	var cs := PackedFloat32Array()
	for i in pts.size():
		var a := pts[i]
		var e := pts[(i + 1) % pts.size()] - a
		var n := Vector2(e.y, -e.x).normalized()
		ns.append(n)
		cs.append(n.dot(a))
	var box := Rect2(pts[0], Vector2.ZERO)
	for q in pts:
		box = box.expand(q)
	var S := {"id": id, "kind": kind, "pts": pts, "n": ns, "c": cs, "y0": y0, "y1": y1, "box": box}
	var k := solids.size()
	solids.append(S)
	_by_id[id] = k
	var lo := Vector2i(floori(box.position.x / CELL), floori(box.position.y / CELL))
	var hi := Vector2i(floori(box.end.x / CELL), floori(box.end.y / CELL))
	for gx in range(lo.x, hi.x + 1):
		for gz in range(lo.y, hi.y + 1):
			var g := Vector2i(gx, gz)
			if not _grid.has(g):
				_grid[g] = []
			(_grid[g] as Array).append(k)
	rev += 1
	return k


## a box w x d (along its own u, v) about `centre`, turned by ry as a lot is
func add_box(id: String, kind: String, centre: Vector2, w: float, d: float, ry: float, y0: float, y1: float) -> int:
	if w <= 0.01 or d <= 0.01:
		return -1
	var c := cos(ry)
	var s := sin(ry)
	var pts: Array = []
	for q: Array in [[-0.5, -0.5], [0.5, -0.5], [0.5, 0.5], [-0.5, 0.5]]:
		var u := float(q[0]) * w
		var v := float(q[1]) * d
		pts.append(Vector2(centre.x + u * c + v * s, centre.y - u * s + v * c))
	return add_poly(id, kind, pts, y0, y1)


## a solid taken away (a house burnt down, a wall breached): it no longer stands in anyone's way
func remove(id: String) -> bool:
	if not _by_id.has(id):
		return false
	var k := int(_by_id[id])
	_by_id.erase(id)
	for g: Variant in _grid:
		(_grid[g] as Array).erase(k)
	solids[k] = {}
	rev += 1
	return true


## a town plan's lots ({id, x, z, ry, y, lo?}): dims_fn(L) -> Vector3(w, d, h), Vector3.ZERO for a lot walked through or
## on. `shrink`: the footprint's share that is wall (a kit piece's box takes its eaves and steps in)
func add_lots(lots: Array, dims_fn: Callable, shrink := 0.92, kind := "house") -> int:
	var n := 0
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var dm: Vector3 = dims_fn.call(L)
		if dm == Vector3.ZERO:
			continue
		var y := float(L.get("y", 0.0))
		var y0 := minf(y, float(L.get("lo", y))) - 0.3
		if add_box("lot:" + str(L.get("id", n)), kind, Vector2(float(L["x"]), float(L["z"])), dm.x * shrink, dm.y * shrink,
				float(L.get("ry", 0.0)), y0, y + dm.z) >= 0:
			n += 1
	return n


## a town wall's runs ({a: [x, z], b: [x, z], ya, yb, built, gate}): a gate's run is the way through, not a solid
func add_wall_runs(runs: Array, built_h: float, footing_h: float, thick: float) -> int:
	var n := 0
	for r_v: Variant in runs:
		var r: Dictionary = r_v
		if r.get("gate") != null:
			continue
		var a := Vector2(float((r["a"] as Array)[0]), float((r["a"] as Array)[1]))
		var b := Vector2(float((r["b"] as Array)[0]), float((r["b"] as Array)[1]))
		if a.distance_to(b) < 0.05:
			continue
		var yb := minf(float(r.get("ya", 0.0)), float(r.get("yb", 0.0)))
		var h := built_h if bool(r.get("built", true)) else footing_h
		# (along a -> b is the box's u: ry as a lot's, u = (cos ry, -sin ry))
		if add_box("wall:" + str(r.get("id", n)), "wall", (a + b) * 0.5, a.distance_to(b) + 0.4, thick, atan2(-(b - a).y, (b - a).x),
				yb - 0.6, yb + h) >= 0:
			n += 1
	return n


## modular houses (krator/modhouse/kmod_builder.gd records, {at: {x, z, ry, y?}, lot: {w, d}}) on their footprints
func add_modhouses(houses: Variant, ground: Callable = Callable(), h := 6.0) -> int:
	var n := 0
	var recs: Array = (houses as Dictionary).values() if houses is Dictionary else houses
	for rec_v: Variant in recs:
		var rec: Dictionary = rec_v
		if not rec.has("at") or not rec.has("lot"):
			continue
		var at: Dictionary = rec["at"]
		var fp := KModBuilder.footprint(rec)
		var y := float(at["y"]) if at.has("y") else (float(ground.call(float(at["x"]), float(at["z"]))) if ground.is_valid() else 0.0)
		if add_poly("house:" + str(rec.get("id", n)), "house", fp, y - 0.3, y + h) >= 0:
			n += 1
	return n


## furniture records ({key, x, y, z, ry}: xanadu/xa_furnish.gd's, a square's street pieces): dims key -> Vector2(w, d), the
## catalog's; `walk_on` the keys walked over (rugs). A piece is a solid from its floor to a table's height
func add_furniture(records: Array, dims: Dictionary, walk_on: Array = [], h := 1.0) -> int:
	var n := 0
	for r_v: Variant in records:
		var r: Dictionary = r_v
		var key := str(r.get("key", ""))
		if key in walk_on or not dims.has(key):
			continue
		var wd: Vector2 = dims[key]
		var y := float(r.get("y", 0.0))
		if add_box("furn:%s@%.2f,%.2f" % [key, float(r["x"]), float(r["z"])], "furniture", Vector2(float(r["x"]), float(r["z"])),
				maxf(wd.x, 0.2), maxf(wd.y, 0.2), float(r.get("ry", 0.0)), y - 0.2, y + h) >= 0:
			n += 1
	return n


# ------------------------------------------------------------------------------------------------ asking it
## the solids whose cells are near (x, z) within r
func near(x: float, z: float, r: float) -> Array:
	var out: Array = []
	var seen := {}
	for gx in range(floori((x - r) / CELL), floori((x + r) / CELL) + 1):
		for gz in range(floori((z - r) / CELL), floori((z + r) / CELL) + 1):
			for k: int in _grid.get(Vector2i(gx, gz), []):
				if not seen.has(k):
					seen[k] = true
					out.append(k)
	return out


## the solids whose outline box meets a plan rectangle (position x, z; size w, d)
func in_rect(rect: Rect2) -> Array:
	var out: Array = []
	var c := rect.get_center()
	for k: int in near(c.x, c.y, rect.size.length() * 0.5 + CELL):
		if (solids[k]["box"] as Rect2).intersects(rect, true):
			out.append(solids[k])
	return out


## how deep p is in solid k on the plan: negative inside (the distance to its nearest face), positive outside
func depth(k: int, x: float, z: float) -> float:
	var S: Dictionary = solids[k]
	var ns: Array = S["n"]
	var cs: PackedFloat32Array = S["c"]
	var p := Vector2(x, z)
	var m := -INF
	for i in ns.size():
		m = maxf(m, (ns[i] as Vector2).dot(p) - cs[i])
	return m


func _at_height(S: Dictionary, y: float) -> bool:
	return is_nan(y) or (y > float(S["y0"]) - 1.0 and y < float(S["y1"]) - 0.3)


## the solid p stands in (its outline grown by pad), {} when none. p.y NAN: any height
func inside(p: Vector3, pad := 0.0) -> Dictionary:
	for k: int in near(p.x, p.z, pad + 0.01):
		var S: Dictionary = solids[k]
		if S.is_empty() or not _at_height(S, p.y):
			continue
		if depth(k, p.x, p.z) < pad:
			return S
	return {}


## p moved out of every solid it stands in (grown by pad), each time by the nearest face
func push_out(p: Vector3, pad := 0.0) -> Vector3:
	var q := p
	for _it in 8:
		var hit := -1
		for k: int in near(q.x, q.z, pad + 0.01):
			var S: Dictionary = solids[k]
			if S.is_empty() or not _at_height(S, q.y):
				continue
			if depth(k, q.x, q.z) < pad:
				hit = k
				break
		if hit < 0:
			return q
		var S2: Dictionary = solids[hit]
		var ns: Array = S2["n"]
		var cs: PackedFloat32Array = S2["c"]
		var bi := 0
		var bm := -INF
		for i in ns.size():
			var m := (ns[i] as Vector2).dot(Vector2(q.x, q.z)) - cs[i]
			if m > bm:
				bm = m
				bi = i
		var n: Vector2 = ns[bi]
		var go := pad - bm + 0.02
		q.x += n.x * go
		q.z += n.y * go
	return q


## where a step from `was` toward `now` may end: `now` when it is clear of every solid (by pad); else slid along the wall
## (one axis held); else held at `was`. One that was already inside (stood there by a hand, a knock-down) is put out
func step_out(was: Vector3, now: Vector3, pad := BODY_R) -> Vector3:
	if inside(now, pad).is_empty():
		return now
	if not inside(was, pad).is_empty():
		return push_out(now, pad)
	for q: Vector3 in [Vector3(now.x, now.y, was.z), Vector3(was.x, now.y, now.z)]:
		if inside(q, pad).is_empty():
			return q
	return was


## the fraction of the way a -> b where it first enters a solid (grown by pad): -1 when it is clear. A solid a stands in is
## not counted (a way out of one is no way into it)
func segment_hit(a: Vector3, b: Vector3, pad := 0.0) -> float:
	var best := -1.0
	var a2 := Vector2(a.x, a.z)
	var d2 := Vector2(b.x - a.x, b.z - a.z)
	var mid := (a2 + Vector2(b.x, b.z)) * 0.5
	for k: int in near(mid.x, mid.y, d2.length() * 0.5 + pad + 0.01):
		var S: Dictionary = solids[k]
		if S.is_empty() or not (_at_height(S, a.y) or _at_height(S, b.y)):
			continue
		var ns: Array = S["n"]
		var cs: PackedFloat32Array = S["c"]
		var t0 := 0.0
		var t1 := 1.0
		var starts_in := true
		var clear := false
		for i in ns.size():
			var n: Vector2 = ns[i]
			var num := cs[i] + pad - n.dot(a2)
			var den := n.dot(d2)
			if num < 0.0:
				starts_in = false
			if absf(den) < 1e-9:
				if num < 0.0:
					clear = true
					break
				continue
			var t := num / den
			if den > 0.0:
				t1 = minf(t1, t)
			else:
				t0 = maxf(t0, t)
			if t0 > t1:
				clear = true
				break
		if clear or starts_in:
			continue
		if best < 0.0 or t0 < best:
			best = t0
	return best


## a way from a to b that crosses no solid (kept pad off their faces): [b] when the straight line is clear; else round the
## nearby solids' corners (the shortest way on their corners' visibility graph); [] when nothing joins them. b in a solid
## is put out of it first
func route(a: Vector3, b0: Vector3, pad := PLAN_PAD) -> Array:
	var b := push_out(b0, pad + 0.02)
	if segment_hit(a, b, pad) < 0.0:
		return [b]
	# the corners of the solids round the two ends, set off their faces by a little more than pad
	var box := Rect2(Vector2(a.x, a.z), Vector2.ZERO).expand(Vector2(b.x, b.z)).grow(ROUTE_SOLIDS_M)
	var nodes: Array = [a, b]
	var mid := (a + b) * 0.5
	var cands: Array = []
	for S_v: Variant in in_rect(box):
		var S: Dictionary = S_v
		var pts: PackedVector2Array = S["pts"]
		var ns: Array = S["n"]
		var cnt := pts.size()
		for i in cnt:
			var n1: Vector2 = ns[(i - 1 + cnt) % cnt]
			var n2: Vector2 = ns[i]
			var off := (n1 + n2) * ((pad + 0.12) / maxf(0.2, 1.0 + n1.dot(n2)))
			var q2 := pts[i] + off
			var q := Vector3(q2.x, a.y + (b.y - a.y) * 0.5, q2.y)
			if inside(Vector3(q.x, NAN, q.z), pad).is_empty():
				cands.append(q)
	cands.sort_custom(func(p: Vector3, q: Vector3) -> bool: return p.distance_squared_to(mid) < q.distance_squared_to(mid))
	nodes.append_array(cands.slice(0, ROUTE_NODES))
	# A* from a (0) to b (1), the edges tested as they are reached
	var N := nodes.size()
	var G := PackedFloat32Array()
	G.resize(N)
	G.fill(INF)
	var came := PackedInt32Array()
	came.resize(N)
	came.fill(-1)
	var closed := PackedByteArray()
	closed.resize(N)
	G[0] = 0.0
	var open: Array = [[(a as Vector3).distance_to(b), 0]]
	while not open.is_empty():
		var bi := 0
		for k in range(1, open.size()):
			if float(open[k][0]) < float(open[bi][0]):
				bi = k
		var cur := int(open[bi][1])
		open.remove_at(bi)
		if closed[cur] == 1:
			continue
		closed[cur] = 1
		if cur == 1:
			break
		var pc: Vector3 = nodes[cur]
		for nx in N:
			if closed[nx] == 1 or nx == cur:
				continue
			var pn: Vector3 = nodes[nx]
			var ng := G[cur] + pc.distance_to(pn)
			if ng >= G[nx]:
				continue
			if segment_hit(pc, pn, pad) >= 0.0:
				continue
			G[nx] = ng
			came[nx] = cur
			open.append([ng + pn.distance_to(b), nx])
	if came[1] < 0:
		return []
	var out: Array = []
	var c := 1
	while c != 0:
		out.push_front(nodes[c])
		c = came[c]
	return out
