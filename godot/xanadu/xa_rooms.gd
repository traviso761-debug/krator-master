extends RefCounted
## The Xanadu sphere's kit rooms (2026-12-05): the rooms of the Xanadu and Qiblai kit buildings, now that their packs are
## exported hollow (tools/kit_pack.py, the specs' 'hollow': kits/xanadu/kit_bundle.py hollow=True draws each def that has an
## interior set item with four walls round its rooms, cut at its doors and windows, the doors unlocked).
##
## The records are `res://data/xanadu/rooms/xanadu-rooms.json` (tools/kit_rooms.py: kits/interiors/sets/xanadu.js and
## qiblai.js instantiated at the origin as the hollow bodies were planned, with the walk records IX.walk.register writes,
## and each room probed in the pack: `open` when it is not inside a solid mass). In a lot's frame (+z its front, u along x).
##   walkable(key, v)        at least MIN_OPEN of the item's rooms are open in the pack (the rest are filled solid)
##   add_colliders(L, body)  the lot's walls (runs gapped at their doors), floors, stairs and entry flights, and a box for
##                           each room still in a solid mass; 0 (nothing added) when the lot is not walkable
##   plan_rooms(L, ...)      the lot's open rooms furnished by their kind (XaFurnish.plan_lot calls it)

const PATH := "res://data/xanadu/rooms/xanadu-rooms.json"
const EXTRA_PATHS: Array[String] = [
	"res://data/lower-lake-survey/lower-lake-rooms.json",
]
const MIN_OPEN := 0.5
## Scrap houses whose rooms the records call solid though they stand empty behind open doors (measured on the pack's faces,
## 2026-12-23): the probe counts the walls a ray crosses, and this kit draws many as single sheets. Each with the rooms that do
## stay shut: the court's stair drum and the bath's back rooms have a wall across them, a tank's loft no way up, and the kit draws no
## floor in a silo's upper room nor in the tower over its first storey, and no stair there.
const SCRAP_OPEN := {"xa_scrap_bazaar": [], "xa_scrap_hull": [], "xa_scrap_shacks": [], "xa_scrap_tank_house": ["xa_scrap_tank_house.top"], "xa_scrap_silos": ["xa_scrap_silos.silo1.bedroom"],
	"xa_scrap_tower": ["xa_scrap_tower.tower.barracks", "xa_scrap_tower.tower.store", "xa_scrap_tower.tower.barracks2",
		"xa_scrap_tower.tower.store2", "xa_scrap_tower.tower.barracks3", "xa_scrap_tower.tower.xa_prism_work"], "xa_scrap_court": ["xa_scrap_court.drum"], "xa_scrap_bath": ["xa_scrap_bath.wash", "xa_scrap_bath.hot"]}
const FLOOR_T := 0.2      # a storey's floor slab under its walking surface
const STAIR_T := 0.25     # a flight's slab under its pitch line
const ROOM_PAD := 0.12    # a room's furnished box inside its poly (the plaster and the skirting)

static var _doc: Dictionary = {}
static var _loaded := false
static var _shape_cache: Dictionary = {}
static var _mutex := Mutex.new()


static func reload() -> void:
	_mutex.lock()
	_loaded = false
	_doc = {}
	_shape_cache.clear()
	_mutex.unlock()


static func items() -> Dictionary:
	_mutex.lock()
	if not _loaded:
		_loaded = true
		if FileAccess.file_exists(PATH):
			var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
			if j is Dictionary:
				_doc = j
		var base_items: Dictionary = (_doc.get("items", {}) as Dictionary).duplicate()
		for ep: String in EXTRA_PATHS:
			if not FileAccess.file_exists(ep):
				continue
			var ej: Variant = JSON.parse_string(FileAccess.get_file_as_string(ep))
			if ej is Dictionary:
				var eitems: Dictionary = (ej as Dictionary).get("items", {})
				for ek: Variant in eitems.keys():
					base_items[ek] = eitems[ek]
		for key: String in SCRAP_OPEN:
			for R: Dictionary in (base_items.get(key, {}) as Dictionary).get("rooms", []):
				R["open"] = not str(R["id"]) in (SCRAP_OPEN[key] as Array)
		_doc["items"] = base_items
	var res: Dictionary = _doc.get("items", {})
	_mutex.unlock()
	return res


## the set item of a def (its variant's own item first: the sets key some variants as key#v). A Xanadu slope house
## (`xa_mid_a~two-tall`, ~cellar .. ~two-tall: the kit's base house drawn hollow, unchanged and in the same frame, over its
## undercroft) has no item of its own: it takes its base house's rooms (its undercroft closed by add_colliders' CellarBase)
static func item(key: String, v: int = 0) -> Dictionary:
	var it := items()
	if it.has("%s#%d" % [key, v]):
		return it["%s#%d" % [key, v]]
	if it.has(key):
		return it[key]
	if "~" in key and not key.begins_with("xa_atl_"):
		var base := key.get_slice("~", 0)
		if it.has("%s#%d" % [base, v]):
			return it["%s#%d" % [base, v]]
		return it.get(base, {})
	return {}


## defs whose builder draws its own walls without a walk record (none: 78c/78d's Pleasure Domes now carry full OZ-aligned
## polygon rooms, fixtures, stairs and unblocked wall runs in xanadu-rooms.json)
const OWN_WALLS: Array[String] = []


static func walkable(key: String, v: int = 0) -> bool:
	if key in OWN_WALLS:
		return false
	var it := item(key, v)
	var rooms: Array = it.get("rooms", [])
	if rooms.is_empty():
		return false
	var n_open := 0
	for R_v: Variant in rooms:
		var R: Dictionary = R_v
		if not R.has("open"):
			return false   # never probed: not in a hollow pack
		if bool(R["open"]):
			n_open += 1
	if SCRAP_OPEN.has(key):
		return n_open > 0          # (the bath's great hall, though its back rooms are shut)
	return float(n_open) >= MIN_OPEN * float(rooms.size())


static func _xf(L: Dictionary) -> Transform3D:
	return Transform3D(Basis(Vector3.UP, float(L.get("ry", 0.0))), Vector3(float(L["x"]), float(L.get("y", 0.0)), float(L["z"])))


static func _box(body: Node, xf: Transform3D, c: Vector3, size: Vector3, nm: String) -> void:
	var bs := BoxShape3D.new()
	bs.size = Vector3(maxf(size.x, 0.05), maxf(size.y, 0.05), maxf(size.z, 0.05))
	if body.has_method("queue_shape"):
		body.call("queue_shape", bs, xf * Transform3D(Basis.IDENTITY, c))
		return
	var cs := CollisionShape3D.new()
	cs.name = nm
	cs.shape = bs
	cs.transform = xf * Transform3D(Basis.IDENTITY, c)
	body.add_child(cs)


static func _convex(body: Node, xf: Transform3D, pts: PackedVector3Array, nm: String) -> void:
	var cs := CollisionShape3D.new()
	cs.name = nm
	var sh := ConvexPolygonShape3D.new()
	sh.points = pts
	cs.shape = sh
	cs.transform = xf
	body.add_child(cs)


## A FLOOR THAT IS A RECTANGLE IS ONE BOX (2026-12-24): the rectangle of a four-cornered floor square to the axes, else none. Two
## triangular slabs filled the same space, 40,398 convex hulls in the rooms' record (19,670 of its 19,775 floors are rectangles),
## and the physics server sets a worker's hulls up on the main thread in one go: the open world's Erehwon City held a frame 2 to
## 5 s as its build began (tests/xa_room_floors_test.gd)
static func _rect_of(poly: PackedVector2Array) -> Rect2:
	if poly.size() != 4:
		return Rect2()
	var r := Rect2(poly[0], Vector2.ZERO)
	for q: Vector2 in poly:
		r = r.expand(q)
	if minf(r.size.x, r.size.y) < 0.05:
		return Rect2()
	for k in 4:
		var q := poly[k]
		var n := poly[(k + 1) % 4]
		# each point a corner of the box, each side along one axis
		if (not is_equal_approx(q.x, r.position.x) and not is_equal_approx(q.x, r.end.x)) \
				or (not is_equal_approx(q.y, r.position.y) and not is_equal_approx(q.y, r.end.y)) \
				or is_equal_approx(q.x, n.x) == is_equal_approx(q.y, n.y):
			return Rect2()
	return r


## Shared Shape3D template per `(key, v)` prototype so 2,000+ mounted houses reuse ~3,000 Shape3D RIDs instead of overflowing 65,536
const SHAPE_COST := 65536   # one shape as the limiter counts it: about 250 a frame
static func _proto_shapes(key: String, v: int) -> Dictionary:
	var ck := "%s#%d" % [key, v]
	_mutex.lock()
	if _shape_cache.has(ck):
		var cached: Dictionary = _shape_cache[ck]
		_mutex.unlock()
		return cached
	_mutex.unlock()
	var it := item(key, v)
	var entries: Array = []
	var walk: Dictionary = it.get("walk", {})
	for b_v: Variant in (walk.get("blocks", []) as Array):
		var b: Array = b_v   # [x0, x1, z0, z1, y0, y1]
		var bs := BoxShape3D.new()
		bs.size = Vector3(maxf(float(b[1]) - float(b[0]), 0.05), maxf(float(b[5]) - float(b[4]), 0.05), maxf(float(b[3]) - float(b[2]), 0.05))
		var c := Vector3((float(b[0]) + float(b[1])) * 0.5, (float(b[4]) + float(b[5])) * 0.5, (float(b[2]) + float(b[3])) * 0.5)
		entries.append([bs, Transform3D(Basis.IDENTITY, c), "RoomWall"])
	for f_v: Variant in (walk.get("floors", []) as Array):
		var f: Dictionary = f_v
		var y: float = float(f["y"])
		var poly := PackedVector2Array()
		for p_v: Variant in (f["pts"] as Array):
			poly.append(Vector2(float((p_v as Array)[0]), float((p_v as Array)[1])))
		var rc := _rect_of(poly)
		if rc.has_area():
			var bs_f := BoxShape3D.new()
			bs_f.size = Vector3(rc.size.x, FLOOR_T, rc.size.y)
			entries.append([bs_f, Transform3D(Basis.IDENTITY, Vector3(rc.get_center().x, y - FLOOR_T * 0.5, rc.get_center().y)), "RoomFloor"])
			continue
		var tri := Geometry2D.triangulate_polygon(poly)
		for t in range(0, tri.size(), 3):
			var pts := PackedVector3Array()
			for k in range(3):
				var q: Vector2 = poly[tri[t + k]]
				pts.append(Vector3(q.x, y, q.y))
				pts.append(Vector3(q.x, y - FLOOR_T, q.y))
			var sh := ConvexPolygonShape3D.new()
			sh.points = pts
			entries.append([sh, Transform3D.IDENTITY, "RoomFloor"])
	for s_v: Variant in (walk.get("strips", []) as Array):
		var s: Dictionary = s_v   # a: [x, z, y], b: [x, z, y]
		var a: Array = s["a"]
		var b: Array = s["b"]
		var run := Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1]))
		if run.length() < 0.05:
			continue
		var side := Vector2(-run.y, run.x).normalized() * float(s.get("w", 0.8)) * 0.5
		var pts := PackedVector3Array()
		for e: Array in [a, b]:
			for sg: float in [-1.0, 1.0]:
				var q := Vector2(float(e[0]), float(e[1])) + side * sg
				pts.append(Vector3(q.x, float(e[2]), q.y))
				pts.append(Vector3(q.x, float(e[2]) - STAIR_T, q.y))
		var sh_s := ConvexPolygonShape3D.new()
		sh_s.points = pts
		entries.append([sh_s, Transform3D.IDENTITY, "RoomStair"])
	for R_v: Variant in (it.get("rooms", []) as Array):
		var R: Dictionary = R_v
		if bool(R.get("open", true)):
			continue
		var bx: Array = R["box"]
		var bs_r := BoxShape3D.new()
		bs_r.size = Vector3(maxf(float(bx[2]) - float(bx[0]), 0.05), maxf(float(R["h"]), 0.05), maxf(float(bx[3]) - float(bx[1]), 0.05))
		var c_r := Vector3((float(bx[0]) + float(bx[2])) * 0.5, float(R["y"]) + float(R["h"]) * 0.5, (float(bx[1]) + float(bx[3])) * 0.5)
		entries.append([bs_r, Transform3D(Basis.IDENTITY, c_r), "RoomSolid"])
	var min_ry := INF
	var rx0 := INF
	var rx1 := -INF
	var rz0 := INF
	var rz1 := -INF
	for R2_v: Variant in (it.get("rooms", []) as Array):
		var R2: Dictionary = R2_v
		min_ry = minf(min_ry, float(R2.get("y", 0.0)))
		var bx2: Array = R2["box"]
		rx0 = minf(rx0, float(bx2[0]))
		rz0 = minf(rz0, float(bx2[1]))
		rx1 = maxf(rx1, float(bx2[2]))
		rz1 = maxf(rz1, float(bx2[3]))
	var built := {"entries": entries, "min_ry": min_ry, "rx0": rx0, "rx1": rx1, "rz0": rz0, "rz1": rz1}
	_mutex.lock()
	_shape_cache[ck] = built
	_mutex.unlock()
	# a worker's shapes are set up on the main thread at the next physics step: a slice of them a frame (the upload limiter's)
	KratorCook.upload_throttle(entries.size() * SHAPE_COST)
	return built


## the lot's hollow colliders into `body` (volumetric: boxes and convex slabs, godot/CLAUDE.md rule 3); how many shapes
static func add_colliders(L: Dictionary, body: Node) -> int:
	var key := str(L.get("key", ""))
	var v := int(L.get("v", 0))
	if body == null or not walkable(key, v):
		return 0
	var tpl := _proto_shapes(key, v)
	var xf := _xf(L)
	var entries: Array = tpl["entries"]
	var n := 0
	# an XaShapeBody takes its shapes straight onto the physics server (no CollisionShape3D node a wall: perf pass 2026-12-11)
	var direct := body.has_method("queue_shape")
	for e_v: Variant in entries:
		var e: Array = e_v
		if direct:
			body.call("queue_shape", e[0] as Shape3D, xf * (e[1] as Transform3D))
			n += 1
			continue
		var cs := CollisionShape3D.new()
		cs.name = str(e[2])
		cs.shape = e[0] as Shape3D
		cs.transform = xf * (e[1] as Transform3D)
		body.add_child(cs)
		n += 1
	# a +cellar slope house's low 1.2 m cellar base below y = 0 has no planned room (solid masonry under the floor):
	# close only the masonry body footprint below the lowest room floor so nobody walks under the house slab
	var min_ry := float(tpl["min_ry"])
	var rx0 := float(tpl["rx0"])
	var rx1 := float(tpl["rx1"])
	var rz0 := float(tpl["rz0"])
	var rz1 := float(tpl["rz1"])
	var base_rel := float(L.get("base", L.get("y", 0.0))) - float(L.get("y", 0.0))
	if min_ry < INF and base_rel < min_ry - 0.45 and rx1 > rx0 + 0.5 and rz1 > rz0 + 0.5:
		var ch := (min_ry - FLOOR_T) - base_rel
		if ch > 0.25:
			_box(body, xf, Vector3((rx0 + rx1) * 0.5, base_rel + ch * 0.5, (rz0 + rz1) * 0.5),
				Vector3((rx1 - rx0) + 0.5, ch, (rz1 - rz0) + 0.5), "CellarBase")
			n += 1
	return n


## the furnished box of a room [x0, floor, z0, x1, ceiling, z1] in the lot's frame
static func room_box(R: Dictionary) -> Array:
	var bx: Array = R["box"]
	var y: float = float(R["y"])
	return [float(bx[0]) + ROOM_PAD, y, float(bx[1]) + ROOM_PAD, float(bx[2]) - ROOM_PAD, y + float(R["h"]), float(bx[3]) - ROOM_PAD]


## disjoint furnished sub-boxes of a room (an L-, U- or C-shaped room's decomposed rects, so nothing is placed into a
## neighbor's stairwell or over an open mezzanine void; a rectangular room's single room_box)
static func room_boxes(R: Dictionary) -> Array:
	if not R.has("rects"):
		return [room_box(R)]
	var y: float = float(R["y"])
	var y1: float = y + float(R["h"])
	var out: Array = []
	for q_v: Variant in (R["rects"] as Array):
		var q: Array = q_v
		out.append([float(q[0]) + ROOM_PAD, y, float(q[1]) + ROOM_PAD, float(q[2]) - ROOM_PAD, y1, float(q[3]) - ROOM_PAD])
	return out if not out.is_empty() else [room_box(R)]


## the largest box inside a round room's slices (a drum's rects are strips 0.3-1.3 m deep, none of which takes a piece by
## itself): over each run of slices touching in v, the box their common u span makes; [] when none is MIN_SIDE both ways.
## XaFurnish takes it only for a room none of whose room_boxes takes a piece (2026-12-16: the scrap drum houses)
## keep ([u, v, half_u, half_v], keepouts below): each candidate cut clear of them first (the larger side kept), so a door's
## swing that fills the biggest box leaves the strip beside it (2026-12-17: the bunk drum, 2.4 x 1.8 m, its door's swing over
## every place a 2 m bunk lay; the west wall's 1.0 x 2.1 m strip takes it). need: a piece the box must take, either way round
## (the bed: the widest box may be 5 cm too narrow for it where a box one slice shorter is not)
## pad: the plaster kept off the wall (ROOM_PAD; the bunk drum's retry takes 4 cm against its sheet-steel wall, where 12 left
## no box its 1 x 2.15 m pallet fits with plan_room's 5 cm round it)
static func inscribed_box(R: Dictionary, min_side: float = 1.6, keep: Array = [], need := Vector2.ZERO, pad := ROOM_PAD) -> Array:
	if not R.has("rects"):
		return []
	var rs: Array = (R["rects"] as Array).duplicate()
	rs.sort_custom(func(a: Array, b: Array) -> bool: return float(a[1]) < float(b[1]))
	var best: Array = []
	var best_a := 0.0
	var y: float = float(R["y"])
	for i in range(rs.size()):
		var u0: float = float(rs[i][0])
		var u1: float = float(rs[i][2])
		var v1: float = float(rs[i][3])
		for j in range(i, rs.size()):
			if j > i:
				if float(rs[j][1]) > v1 + 0.02:
					break
				u0 = maxf(u0, float(rs[j][0]))
				u1 = minf(u1, float(rs[j][2]))
				v1 = maxf(v1, float(rs[j][3]))
			var bx := _clear_of([u0 + pad, float(rs[i][1]) + pad, u1 - pad, v1 - pad], keep, min_side)
			if bx.is_empty():
				continue
			var w := float(bx[2]) - float(bx[0])
			var d := float(bx[3]) - float(bx[1])
			var takes := need == Vector2.ZERO or (w >= need.x - 0.02 and d >= need.y - 0.02) or (w >= need.y - 0.02 and d >= need.x - 0.02)
			if takes and w >= min_side and d >= min_side and w * d > best_a:
				best_a = w * d
				best = [float(bx[0]), y, float(bx[1]), float(bx[2]), y + float(R["h"]), float(bx[3])]
	return best


## a box [u0, v0, u1, v1] cut clear of each keepout it meets: of the four sides left round the keepout, the largest with both
## sides min_side or more ([] when none)
static func _clear_of(bx: Array, keep: Array, min_side: float) -> Array:
	var b := bx.duplicate()
	for k_v: Variant in keep:
		var k: Array = k_v
		var k0u := float(k[0]) - float(k[2])
		var k1u := float(k[0]) + float(k[2])
		var k0v := float(k[1]) - float(k[3])
		var k1v := float(k[1]) + float(k[3])
		if k1u <= float(b[0]) or k0u >= float(b[2]) or k1v <= float(b[1]) or k0v >= float(b[3]):
			continue
		var best: Array = []
		var ba := 0.0
		for c: Array in [[b[0], b[1], minf(b[2], k0u), b[3]], [maxf(b[0], k1u), b[1], b[2], b[3]],
				[b[0], b[1], b[2], minf(b[3], k0v)], [b[0], maxf(b[1], k1v), b[2], b[3]]]:
			var w := float(c[2]) - float(c[0])
			var d := float(c[3]) - float(c[1])
			if w >= min_side - 1e-6 and d >= min_side - 1e-6 and w * d > ba:
				ba = w * d
				best = c
		if best.is_empty():
			return []
		b = best
	return b


## what a piece in this room must keep clear of, as [u, v, half_u, half_v]: its doors' swing (1.4 m into the room each side
## of the wall, the opening's width and 0.45 m more along it), every flight that rises in it or lands in it, and built-in fixtures
static func keepouts(it: Dictionary, R: Dictionary) -> Array:
	var out: Array = []
	for d_v: Variant in (R.get("doors", []) as Array):
		var d: Dictionary = d_v
		var at: Array = d["at"]
		var nrm: Array = d.get("n", [0, 1])
		var hw: float = float(d.get("w", 1.0)) * 0.5 + 0.45
		var across := absf(float(nrm[0])) > 0.7   # the wall runs along z: the swing goes along x
		out.append([float(at[0]), float(at[1]), 1.4 if across else hw, hw if across else 1.4])
	for fx_v: Variant in (R.get("fixtures", []) as Array):
		var fx: Array = fx_v
		if fx.size() >= 4:
			out.append([float(fx[0]), float(fx[1]), float(fx[2]) + 0.15, float(fx[3]) + 0.15])
	var y0: float = float(R["y"]) - 0.1
	var y1: float = float(R["y"]) + float(R["h"])
	for s_v: Variant in ((it.get("walk", {}) as Dictionary).get("strips", []) as Array):
		var s: Dictionary = s_v
		var a: Array = s["a"]
		var b: Array = s["b"]
		if maxf(float(a[2]), float(b[2])) < y0 or minf(float(a[2]), float(b[2])) > y1:
			continue
		var hw: float = float(s.get("w", 0.8)) * 0.5 + 0.3
		var cu: float = (float(a[0]) + float(b[0])) * 0.5
		var cv: float = (float(a[1]) + float(b[1])) * 0.5
		out.append([cu, cv, absf(float(b[0]) - float(a[0])) * 0.5 + hw, absf(float(b[1]) - float(a[1])) * 0.5 + hw])
	return out
