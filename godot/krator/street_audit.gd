## KSTREETAUDIT (2026-12-17; World Menagerie idea M4): the street check every laid town takes. Plain functions on a plan's
## records (`ways`, `lots`), no scene and no ground, so a test, a build and tools/check_streets.py all run the same rules
## (the Python twin reads the same JSON; tests/street_audit_test.gd runs both over every plan and the counts must agree).
## Take it by path: `const KStreetAudit := preload("res://krator/street_audit.gd")`; `KStreetAudit.audit(plan)`.
##
##   on_road    a building whose footprint (its `box` where it has one, else x, z, w x d, turned ry: w along (cos ry, -sin ry), d along (sin ry, cos ry)) reaches
##              more than TOL_ON m into a way's carriageway (half its width). Not counted: gardens, water lots, bridges, gates,
##              walk-through lots, stalls, walls; a tunnel way is not a road.
##   dead_ends  an open way's end that touches no other way (max(3 m, half the other's width)), stands at no footprint (a door,
##              gate or quay: DOOR_M) and is not at the town's edge: outside the hull of the lots' centres or within EDGE_M of it,
##              or, when `edge` is given (a polygon: the town's build area, shrunk by the caller), outside it. A closed ring has
##              no ends; the first end of a `door` way is its door.
## Both counts must be zero; tools/check_streets_baseline.json records what is left.

const TOL_ON := 1.0
const DOOR_M := 4.0
const EDGE_M := 30.0
const TOUCH_M := 3.0
const SKIP_FLAGS := ["garden", "water", "bridge", "gate", "walk_through"]
const CELL := 60.0


static func pts2(w: Dictionary) -> PackedVector2Array:
	var out := PackedVector2Array()
	for q: Variant in (w.get("pts", []) as Array):
		var a := q as Array
		out.append(Vector2(float(a[0]), float(a[a.size() - 1])))
	return out


static func is_building(L: Dictionary) -> bool:
	for f: String in SKIP_FLAGS:
		if L.get(f, false):
			return false
	return not (str(L.get("kind", "")) in ["garden", "stall"] or str(L.get("cls", "")) in ["garden", "wall"])


## the lot's footprint: its `box` where it has one (a kit piece's origin, x and z, is not its middle), else the lot itself
static func foot(L: Dictionary) -> Dictionary:
	var b: Variant = L.get("box", null)
	if b is Dictionary and (b as Dictionary).has("x") and (b as Dictionary).has("z") and (b as Dictionary).has("w") and (b as Dictionary).has("d"):
		return b
	return L


static func corners(L0: Dictionary) -> PackedVector2Array:
	var L := foot(L0)
	var ry := float(L.get("ry", 0.0) if L.get("ry", 0.0) != null else 0.0)
	var ax := Vector2(cos(ry), -sin(ry))
	var az := Vector2(sin(ry), cos(ry))
	var hw := float(L["w"]) * 0.5
	var hd := float(L["d"]) * 0.5
	var c := Vector2(float(L["x"]), float(L["z"]))
	return PackedVector2Array([c + ax * -hw + az * -hd, c + ax * hw + az * -hd, c + ax * hw + az * hd, c + ax * -hw + az * hd])


static func _cross(o: Vector2, a: Vector2, b: Vector2) -> float:
	return (a.x - o.x) * (b.y - o.y) - (a.y - o.y) * (b.x - o.x)


static func _pt_seg(p: Vector2, a: Vector2, b: Vector2) -> float:
	return Geometry2D.get_closest_point_to_segment(p, a, b).distance_to(p)


static func _seg_seg(a: Vector2, b: Vector2, c: Vector2, d: Vector2) -> float:
	var d1 := _cross(a, b, c)
	var d2 := _cross(a, b, d)
	var d3 := _cross(c, d, a)
	var d4 := _cross(c, d, b)
	if (d1 > 0.0) != (d2 > 0.0) and (d3 > 0.0) != (d4 > 0.0):
		return 0.0
	return minf(minf(_pt_seg(a, c, d), _pt_seg(b, c, d)), minf(_pt_seg(c, a, b), _pt_seg(d, a, b)))


static func _seg_rect(a: Vector2, b: Vector2, r: PackedVector2Array) -> float:
	if Geometry2D.is_point_in_polygon(a, r) or Geometry2D.is_point_in_polygon(b, r):
		return 0.0
	var m := INF
	for i in 4:
		m = minf(m, _seg_seg(a, b, r[i], r[(i + 1) % 4]))
	return m


static func _grid_add(g: Dictionary, item: Variant, lo: Vector2, hi: Vector2) -> void:
	for i in range(int(floorf(lo.x / CELL)), int(floorf(hi.x / CELL)) + 1):
		for j in range(int(floorf(lo.y / CELL)), int(floorf(hi.y / CELL)) + 1):
			var k := Vector2i(i, j)
			if not g.has(k):
				g[k] = []
			(g[k] as Array).append(item)


static func _grid_near(g: Dictionary, lo: Vector2, hi: Vector2) -> Array:
	var seen := {}
	var out: Array = []
	for i in range(int(floorf(lo.x / CELL)), int(floorf(hi.x / CELL)) + 1):
		for j in range(int(floorf(lo.y / CELL)), int(floorf(hi.y / CELL)) + 1):
			for it: Variant in g.get(Vector2i(i, j), []):
				var key := hash(it)
				if not seen.has(key):
					seen[key] = true
					out.append(it)
	return out


## {on_road: [text], dead_ends: [text], buildings, ends}; edge: optional polygon of the town's build area
static func audit(plan: Dictionary, edge := PackedVector2Array()) -> Dictionary:
	var ways: Array = []
	for w_v: Variant in (plan.get("ways", []) as Array):
		var w: Dictionary = w_v
		if str(w.get("cls", "")) != "tunnel" and (w.get("pts", []) as Array).size() >= 2:
			ways.append(w)
	var lots: Array = []
	for L_v: Variant in (plan.get("lots", []) as Array):
		var L: Dictionary = L_v
		if L.has("w") and L.has("d"):
			lots.append(L)
	var segs: Dictionary = {}
	var wid: Array = []
	var wpts: Array = []
	for wi in ways.size():
		var p := pts2(ways[wi])
		wpts.append(p)
		wid.append(float((ways[wi] as Dictionary).get("w", 4.0)))
		for k in range(p.size() - 1):
			var a := p[k]
			var b := p[k + 1]
			_grid_add(segs, [wi, a, b], Vector2(minf(a.x, b.x) - 20.0, minf(a.y, b.y) - 20.0), Vector2(maxf(a.x, b.x) + 20.0, maxf(a.y, b.y) + 20.0))
	var on_road: Array = []
	var rects: Array = []
	var centres := PackedVector2Array()
	var lot_grid: Dictionary = {}
	var n_b := 0
	for L: Dictionary in lots:
		var r := corners(L)
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		for c in r:
			lo = Vector2(minf(lo.x, c.x), minf(lo.y, c.y))
			hi = Vector2(maxf(hi.x, c.x), maxf(hi.y, c.y))
		_grid_add(lot_grid, [r, 0, 0], lo, hi)
		rects.append(r)
		if not is_building(L):
			continue
		n_b += 1
		centres.append(Vector2(float(foot(L)["x"]), float(foot(L)["z"])))
		var worst := 0.0
		var worst_w := -1
		for s_v: Variant in _grid_near(segs, lo, hi):
			var s := s_v as Array
			var depth := float(wid[s[0]]) * 0.5 - _seg_rect(s[1], s[2], r)
			if depth > TOL_ON and depth > worst:
				worst = depth
				worst_w = s[0]
		if worst_w >= 0:
			var w: Dictionary = ways[worst_w]
			on_road.append("%s on %s (%.1f m into a %.0f m way)" % [str(L.get("id", L.get("key", "?"))), str(w.get("id", w.get("tag", worst_w))), worst, float(wid[worst_w])])
	var hl := Geometry2D.convex_hull(centres)
	if hl.size() > 1:
		hl.remove_at(hl.size() - 1)  # the hull repeats its first point
	var dead: Array = []
	var ends := 0
	for wi in ways.size():
		var w: Dictionary = ways[wi]
		if bool(w.get("closed", false)):
			continue
		var p: PackedVector2Array = wpts[wi]
		for end in 2:
			if str(w.get("tag", "")) == "door" and end == 0:
				continue
			var e := p[0] if end == 0 else p[p.size() - 1]
			ends += 1
			var touched := false
			for s_v: Variant in _grid_near(segs, e - Vector2.ONE, e + Vector2.ONE):
				var s := s_v as Array
				if int(s[0]) != wi and _pt_seg(e, s[1], s[2]) < maxf(TOUCH_M, float(wid[s[0]]) * 0.5):
					touched = true
					break
			if touched:
				continue
			var door := false
			for r_v: Variant in _grid_near(lot_grid, e - Vector2.ONE * DOOR_M, e + Vector2.ONE * DOOR_M):
				var r := (r_v as Array)[0] as PackedVector2Array
				if Geometry2D.is_point_in_polygon(e, r):
					door = true
				for i in 4:
					if _pt_seg(e, r[i], r[(i + 1) % 4]) < DOOR_M:
						door = true
			if door:
				continue
			if edge.size() >= 3:
				if not Geometry2D.is_point_in_polygon(e, edge):
					continue
			elif hl.size() >= 3:
				if not Geometry2D.is_point_in_polygon(e, hl):
					continue
				var dm := INF
				for i in hl.size():
					dm = minf(dm, _pt_seg(e, hl[i], hl[(i + 1) % hl.size()]))
				if dm < EDGE_M:
					continue
			dead.append("%s end %d at %d,%d" % [str(w.get("id", w.get("tag", wi))), end, int(e.x), int(e.y)])
	return {"on_road": on_road, "dead_ends": dead, "buildings": n_b, "ends": ends}
