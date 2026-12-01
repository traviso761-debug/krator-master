extends RefCounted
## A valley hamlet (godot/oidong.gd), drawn from the Xanadu kit's pack (res://data/kits/xanadu.glb, made by
## tools/kit_pack.py; krator/multikit_city.gd lays its prototypes out as it does a city's lots): the valley's villages are
## the Xanadu row in the region's own plan (openworld/oidong-highrift/src/48-world-site.js), and the kit is the hybrid the
## project's Godot rules ask for (native ground and set pieces, the packed cultural kit for the vernacular buildings).
## A hamlet here is a LANE along the contour with the houses fronting it from both sides (two farmhouses, the poorer and
## the middling houses, the granary, the dairy, the pens, a teahouse), the wayside shrine at the lane's upper end and the
## farmyard and the corral behind the rows. Every piece stands on the ground under it (the lowest of its footprint's five
## points, so no corner hangs), and a piece whose footprint falls more than 1.8 m, or touches water, is left out.
## PLACEMENT ONLY: no people, no interiors, no fields yet; this draws a proposal's site (tools/valley_places.py), it moves
## nothing in the region's plan or the sim. With no pack in the checkout (godot/data/kits/*.glb is git-ignored) nothing is
## drawn and the scene says so in its metrics.

const KIT := "xanadu"
const PACK := "res://data/kits/xanadu.glb"
## the rows: [key, width along the lane, depth back from it] in the order they stand, from the lane's lower end
const LEFT := [["xa_farmhouse", 30.0, 26.0], ["xa_poor_a", 18.0, 16.0], ["xa_granary", 16.0, 16.0], ["xa_poor_c", 14.0, 13.0], ["xa_teahouse", 16.0, 16.0]]
const RIGHT := [["xa_mid_a", 14.0, 14.0], ["xa_poor_b", 20.0, 14.0], ["xa_dairy", 10.0, 7.0], ["xa_farmhouse", 30.0, 26.0], ["xa_pens", 14.0, 14.0]]
const LANE_HALF := 4.5        # the lane's half width, to the houses' fronts
const GAP := 7.0


static func pack_present() -> bool:
	return FileAccess.file_exists(PACK) and FileAccess.file_exists(PACK + ".json")


## the lowest and the highest ground under a footprint (its centre and four corners)
static func _footing(height_fn: Callable, c: Vector2, ux: Vector2, uz: Vector2, hw: float, hd: float) -> Vector2:
	var lo := INF
	var hi := -INF
	for q: Vector2 in [Vector2.ZERO, Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p := c + ux * (q.x * hw) + uz * (q.y * hd)
		var h := float(height_fn.call(p.x, p.y))
		lo = minf(lo, h)
		hi = maxf(hi, h)
	return Vector2(lo, hi)


## a hamlet's lots round `centre` (x, z), its lane along `yaw` (radians: the lane's direction is (cos, sin) in x, z).
## `wet_fn(x, z)` is the bake's wet field (over 0.9: water or a bank), `lake_fn(x, z)` returns a Dictionary (not empty: water).
## Returns {"lots": [...], "boxes": [[x, z, ry, half width, half depth]...], "left_out": n, "lane": [a, b]}
static func plan(id: String, centre: Vector2, yaw: float, height_fn: Callable, wet_fn: Callable, lake_fn: Callable) -> Dictionary:
	var u := Vector2(cos(yaw), sin(yaw))          # along the lane
	var n := Vector2(-u.y, u.x)                    # to its left
	var lots: Array = []
	var boxes: Array = []
	var left_out := 0
	var total_l := 0.0
	for e: Array in LEFT:
		total_l += float(e[1]) + GAP
	var k := 0
	for side: Array in [[LEFT, 1.0], [RIGHT, -1.0]]:
		var s := -total_l * 0.5
		for e: Array in (side[0] as Array):
			var w := float(e[1])
			var d := float(e[2])
			var c := centre + u * (s + w * 0.5) + n * (float(side[1]) * (LANE_HALF + d * 0.5))
			s += w + GAP
			# the piece's own +z faces the lane: its local x along the lane
			var front := -n * float(side[1])
			var ry := atan2(front.x, front.y)
			if _try(lots, boxes, id, k, str(e[0]), c, ry, w, d, height_fn, wet_fn, lake_fn):
				k += 1
			else:
				left_out += 1
	# the wayside shrine on the lane's axis past its upper end, the farmyard behind the left row, the corral behind the right
	for e: Array in [["xa_wayside_shrine", 6.0, 6.0, u * (total_l * 0.5 + 12.0), atan2(-u.x, -u.y)],
			["xa_farm", 56.0, 44.0, n * (LANE_HALF + 26.0 + 14.0 + 22.0) - u * 10.0, atan2(-n.x, -n.y)],
			["xa_corral", 20.0, 20.0, -n * (LANE_HALF + 26.0 + 10.0 + 10.0) + u * 22.0, atan2(n.x, n.y)]]:
		var off: Vector2 = e[3]
		if _try(lots, boxes, id, k, str(e[0]), centre + off, float(e[4]), float(e[1]), float(e[2]), height_fn, wet_fn, lake_fn):
			k += 1
		else:
			left_out += 1
	return {"lots": lots, "boxes": boxes, "left_out": left_out, "lane": [centre - u * (total_l * 0.5 + 6.0), centre + u * (total_l * 0.5 + 6.0)], "centre": centre}


static func _try(lots: Array, boxes: Array, id: String, k: int, key: String, c: Vector2, ry: float, w: float, d: float,
		height_fn: Callable, wet_fn: Callable, lake_fn: Callable) -> bool:
	var ux := Vector2(cos(ry), -sin(ry))           # the piece's local x on the ground (Basis(UP, ry) turns +x to (cos, 0, -sin))
	var uz := Vector2(sin(ry), cos(ry))            # its local z
	var ft := _footing(height_fn, c, ux, uz, w * 0.5, d * 0.5)
	if ft.y - ft.x > 1.8 or float(wet_fn.call(c.x, c.y)) > 0.9 or not (lake_fn.call(c.x, c.y) as Dictionary).is_empty():
		return false
	lots.append({"id": "%s/%d" % [id, k], "kit": KIT, "key": key, "v": 0, "x": c.x, "y": ft.x - 0.05, "z": c.y, "ry": ry, "w": w, "d": d})
	boxes.append([c.x, c.y, ry, w * 0.5 + 1.5, d * 0.5 + 1.5])
	return true


## whether (x, z) lies in one of a plan's footprints (its `boxes`): the plants and the sward keep out of the houses
static func inside(boxes: Array, x: float, z: float) -> bool:
	for b_v: Variant in boxes:
		var b: Array = b_v
		var dx := x - float(b[0])
		var dz := z - float(b[1])
		if absf(dx) > 40.0 or absf(dz) > 40.0:
			continue
		var ry := float(b[2])
		var lx := dx * cos(ry) - dz * sin(ry)
		var lz := dx * sin(ry) + dz * cos(ry)
		if absf(lx) <= float(b[3]) and absf(lz) <= float(b[4]):
			return true
	return false


## the lots drawn from the pack (krator/multikit_city.gd: one MultiMesh a prototype's surface); null with no pack
static func build(parent: Node3D, lots: Array) -> Node3D:
	if not pack_present() or lots.is_empty():
		return null
	var city := KratorMultikitCity.new("res://data/kits", KIT)
	var want := {}
	for L_v: Variant in lots:
		want["%s:%s#0" % [KIT, str((L_v as Dictionary)["key"])]] = true
	city.only_protos = want
	var node := city.build_plan({"lots": lots})
	node.name = "Hamlet"
	parent.add_child(node)
	node.set_meta("lots", lots.size())
	node.set_meta("missing", city.missing_kits.keys())
	return node
