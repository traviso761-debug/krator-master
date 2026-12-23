extends Node3D
## STRONGBOW'S HOUSES, WHOLE. The design's export (strongbow-export.js) is the page as it draws from 3.5 km: core/lod's far copies stand
## for the town's big pieces (corners merged by cell: leaning walls, holes) and the panel courses, drawn only within 300 m of the eye,
## are not in it at all, so a house of it seen from its street has no ground-floor walls. This draws the town as the page itself does
## near: every building from the scrap Xanadu set (data/kits/xanadu-scrap.glb, the page's own kit) on its own plot, and takes the
## export's town out. Without the pack (a fresh checkout: kit packs are not committed) the export's stand-ins stay.
##   - people's sizes: the kit's houses are drawn at their own size whatever the design's scale. The serai alone is drawn at the
##     design's scale: it is built into the terminus hall's vault, which is the shell's.
##   - a house the hillside runs into (sb_human.gd level(): up to BURY at its back) has the hill taken out of it: `mask`, its rooms
##     and the yard from its door to the street, where the host neither draws the ground nor stops a walker with it. Round it, where
##     the ground stands over its floor, a stone wall holds the hill: up the outside of the house's own walls (a window under the
##     ground looks on stone), and as low walls beside the yard. All stand open, with their own rooms' walls.
##   - the kit draws no ground floors: boards are laid in the rooms.

const SbHuman := preload("res://strongbow/sb_human.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const KIT := "xanadu-scrap"
const DIR := "res://data/kits"
## the plaza's buildings as the page sites them (settlements/strongbow/src/8ax1-sb-town.js sbFootKit): kit piece, turn
const EXTRAS := {"sb.plaza.gate": ["xa_scrap_gate", -PI / 2.0], "sb.plaza.shrine": ["xa_scrap_shrine", -PI / 2.0], "sb.plaza.pavilion": ["xa_scrap_pavilion", 0.0]}
const SERAI := Vector3(-132.24, 0.0, 75.0)     # page
const OVER := 0.06                             # a house's floor over its footing's top course (sb_refit.gd _footings), metres
const CHUNK_M := 160.0
const IN_HILL := 0.05                          # the slope this far over a house's floor somewhere on its plot: it is in the hill
const EDGE := 0.06                             # the mask ends this far outside a house's walls
## the kit's walls as it draws them (sheets, not solids; measured on the pack): x0, z0, x1, z1 at the ground; how far they lean in a
## metre up, x and z, to what height; 1: round behind z1 (its middle), as wide as it is deep. A kind not here keeps its hill: the silos
## (drums) and the granary (an open shed)
const WALLS := {
	"xa_scrap_house": [-3.99, -3.5, 3.99, 3.49, 0.09, 0.08, 3.6, 0], "xa_scrap_row": [-8.45, -4.0, 8.45, 4.0, 0.0, 0.0, 0.0, 0],
	"xa_scrap_court": [-13.0, -12.0, 13.0, 12.0, 0.0, 0.0, 0.0, 0], "xa_scrap_farm": [-10.49, -6.5, 12.9, 4.0, 0.1, 0.08, 3.6, 0],
	"xa_scrap_glint": [-3.5, -3.0, 3.5, 3.0, 0.0, 0.0, 0.0, 0], "xa_scrap_store": [-10.98, -5.49, 10.98, 5.48, 0.2, 0.1, 4.0, 0],
	"xa_scrap_guild_salvage": [-17.0, -7.0, 5.0, 7.0, 0.1, 0.07, 3.2, 0], "xa_scrap_guild_hall": [-9.04, -7.54, 9.04, 7.53, 0.09, 0.08, 5.0, 0],
	"xa_scrap_bazaar": [-15.0, -6.0, 15.0, 3.2, 0.0, 0.0, 0.0, 0], "xa_scrap_shacks": [-6.85, -2.04, 6.85, 2.08, 0.0, 0.0, 0.0, 0],
	"xa_scrap_hull": [-3.3, -4.5, 3.3, 4.5, 0.3, 0.0, 3.0, 0], "xa_scrap_tower": [-4.49, -4.49, 4.49, 4.49, 0.07, 0.07, 2.2, 0],
	"xa_scrap_bath": [-5.99, -13.0, 5.99, 6.9, 0.08, 0.0, 5.0, 0], "xa_scrap_tank_house": [-2.44, -2.44, 2.44, 0.0, 0.0, 0.0, 0.0, 1]}
const MASK_CELL := 0.5
const HOLD_STEP := 2.0                         # the stone holding the hill, in pieces this long at most

var metrics := {}
var lots: Array = []                           # KratorMultikitCity's, in this node's frame
var city_root: Node3D = null
var mask := {}                                 # x0, z0, cell, nx, nz, D (xa_region_ground.gd set_house_mask), this node's x, z
var _wait := 0.0


## true: the export's far copies stay, as without the pack (the A/B of a perf run)
static var off := false


static func has_kit() -> bool:
	return not off and FileAccess.file_exists("%s/%s.glb" % [DIR, KIT]) and FileAccess.file_exists("%s/%s.glb.json" % [DIR, KIT])


## the export's town out of the design (its buckets hold nothing else): how many buckets
static func strip(design: Node3D) -> int:
	var n := 0
	for b: Node in design.get_node("Buckets").get_children():
		if b is MeshInstance3D and SbHuman.is_town(b as MeshInstance3D):
			b.get_parent().remove_child(b)
			b.free()
			n += 1
	return n


## `plots`: SbHuman's, levelled; X: the design's place in this node's frame, k its scale. On any thread, out of the tree
## `feet`: a course of stone under each to the lowest ground on its plot (a host without footings of its own)
## `ground`: (x, z) -> the ground's height, this node's frame: a host whose hillside runs into the houses
func build(plots: Array, X: Transform3D, k: float, feet := false, ground := Callable()) -> void:
	var t0 := Time.get_ticks_msec()
	var meta: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string("%s/%s.glb.json" % [DIR, KIT])) as Dictionary)["prototypes"]
	var city := KratorMultikitCity.new(DIR, KIT)
	city.keep_arrays = false
	city.enable_lighting = false
	city.enable_fixtures = false
	city.chunk_m = CHUNK_M
	city.small_vis_m = 260.0
	city.shadow_near_m = 150.0
	city.shadow_min_h = 1.0
	city.mesh_lods = true
	var in_hill := 0
	for h: Dictionary in plots:
		var p: Dictionary = h["plot"]
		var ex: Array = EXTRAS.get(h["id"], [])
		var o: Vector2 = p["o"]
		var n: Vector2 = p["n"]
		var at := X * Vector3(o.x + SbHuman.PAGE.x, float(h["level"]) + (float(h["y"]) if bool(h["extra"]) else 0.0), o.y + SbHuman.PAGE.z)
		var key := str(ex[0]) if not ex.is_empty() else str(h["key"])
		if not meta.has(key + "#0"):
			metrics["unknown"] = int(metrics.get("unknown", 0)) + 1
			continue
		var M: Dictionary = meta[key + "#0"]
		var L := {"id": h["id"], "key": key, "kit": KIT, "v": 0, "x": at.x, "y": at.y + OVER, "z": at.z, "ry": float(ex[1]) if not ex.is_empty() else atan2(n.x, n.y),
			"w": float(M["w"]), "d": float(M["d"]), "h": float(M["h"]), "bounds": M["lighting"]["bounds"]}
		L["low"] = at.y + (float(h["low"]) - float(h["level"])) * k
		if ground.is_valid() and not bool(h["extra"]) and (float(h["high"]) - float(h["level"])) * k > IN_HILL:
			in_hill += 1
			if WALLS.has(key):
				var W := _walls(key)
				L["mask"] = Rect2(W.position - Vector2.ONE * EDGE, Vector2(W.size.x + 2.0 * EDGE, maxf(W.end.y, float(p["b"]) * k) - W.position.y + EDGE))
		lots.append(L)
		city.only_protos["%s:%s#0" % [KIT, key]] = true
	city.only_protos["%s:xa_scrap_serai#0" % KIT] = true
	city.ensure_kit(KIT)
	city_root = city.build_plan({"lots": lots})
	city_root.name = "Houses"
	add_child(city_root)
	city.chunk_m = 0.0
	var serai := city.build_plan({"lots": [{"id": "sb.hall.serai", "key": "xa_scrap_serai", "kit": KIT, "v": 0, "x": 0.0, "y": 0.0, "z": 0.0, "ry": 0.0}]})
	serai.name = "Serai"
	serai.transform = X * Transform3D(Basis.IDENTITY, SERAI + SbHuman.PAGE + Vector3(0.0, 0.03, 0.0))
	add_child(serai)
	if feet:
		_feet()
	var body: StaticBody3D = XaShapeBody.new()
	body.name = "HouseColliders"
	_floors()
	if lots.any(func(L: Dictionary) -> bool: return L.has("mask")):
		mask = _mask()
		_hold(ground, body)
	_collide(body, serai, meta["xa_scrap_serai#0"], k)
	var rep: Dictionary = city_root.get_meta("report")
	metrics.merge({"houses": lots.size(), "massing": int(rep["massing_lots"]) + int((serai.get_meta("report") as Dictionary)["massing_lots"]), "in_hill": in_hill,
		"multimeshes": int(rep["multimesh_nodes"]), "ms": Time.get_ticks_msec() - t0})


static func _walls(key: String) -> Rect2:
	var w: Array = WALLS[key]
	return Rect2(float(w[0]), float(w[1]), float(w[2]) - float(w[0]), float(w[3]) - float(w[1]))


## how far a point is from a rect's edge, under 0 inside
static func _rect_sd(r: Rect2, p: Vector2) -> float:
	var d := (p - r.get_center()).abs() - r.size * 0.5
	return Vector2(maxf(d.x, 0.0), maxf(d.y, 0.0)).length() + minf(maxf(d.x, d.y), 0.0)


## the same for a plot with a round back (a half circle as wide as the plot)
static func _round_sd(r: Rect2, p: Vector2) -> float:
	var c := Vector2(r.get_center().x, r.position.y + r.size.x * 0.5)
	return p.distance_to(c) - r.size.x * 0.5 if p.y < c.y else _rect_sd(r, p)


## the plots the hill is taken out of, one picture of them all
func _mask() -> Dictionary:
	var boxes := []
	var all := Rect2()
	for L: Dictionary in lots:
		if not L.has("mask"):
			continue
		var T := XaRooms._xf(L)
		var r: Rect2 = L["mask"]
		var b := Rect2(T.origin.x, T.origin.z, 0.0, 0.0)
		for q: Vector2 in [r.position, r.end, Vector2(r.position.x, r.end.y), Vector2(r.end.x, r.position.y)]:
			var w := T * Vector3(q.x, 0.0, q.y)
			b = b.expand(Vector2(w.x, w.z))
		b = b.grow(1.0 + MASK_CELL)
		boxes.append([b, T.affine_inverse(), r, int(WALLS[L["key"]][7]) == 1])
		all = b if boxes.size() == 1 else all.merge(b)
	var x0 := floorf(all.position.x) - 1.0
	var z0 := floorf(all.position.y) - 1.0
	var nx := int(ceilf((all.end.x + 1.0 - x0) / MASK_CELL))
	var nz := int(ceilf((all.end.y + 1.0 - z0) / MASK_CELL))
	var D := PackedByteArray()
	D.resize(nx * nz)
	D.fill(255)
	for e: Array in boxes:
		var b: Rect2 = e[0]
		var I: Transform3D = e[1]
		for j in range(int((b.position.y - z0) / MASK_CELL), int((b.end.y - z0) / MASK_CELL) + 1):
			for i in range(int((b.position.x - x0) / MASK_CELL), int((b.end.x - x0) / MASK_CELL) + 1):
				var q := I * Vector3(x0 + (float(i) + 0.5) * MASK_CELL, 0.0, z0 + (float(j) + 0.5) * MASK_CELL)
				var sd := _round_sd(e[2], Vector2(q.x, q.z)) if bool(e[3]) else _rect_sd(e[2], Vector2(q.x, q.z))
				var v := clampi(roundi((sd + 1.0) * 127.5), 0, 255)
				if v < D[j * nx + i]:
					D[j * nx + i] = v
	return {"x0": x0, "z0": z0, "cell": MASK_CELL, "nx": nx, "nz": nz, "D": D}


## the stone that holds the hill back round each plot, wherever the ground stands over its floor: up the outside of the house's own
## walls (leaning with them), beside its yard a low wall a little over the ground, and along the street's edge but for the way in
func _hold(ground: Callable, body: Node) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 0
	for L: Dictionary in lots:
		if not L.has("mask"):
			continue
		var T := XaRooms._xf(L)
		var r: Rect2 = L["mask"]
		var W := _walls(L["key"])
		var w0: Array = WALLS[L["key"]]
		var zf := minf(W.end.y, r.end.y)      # the yard starts here
		var A := r.position
		var B := r.end
		var In := W.grow(0.03)
		# [from, to, the way out with its thickness, over the ground, its inner face's lean]
		var runs := [[Vector2(A.x, zf), Vector2(A.x, B.y), Vector2(-0.3, 0), 0.3, 0.0], [Vector2(B.x, zf), Vector2(B.x, B.y), Vector2(0.3, 0), 0.3, 0.0],
			[Vector2(A.x - 0.3, B.y - 0.3), Vector2(-1.2, B.y - 0.3), Vector2(0, 0.3), 0.3, 0.0], [Vector2(1.2, B.y - 0.3), Vector2(B.x + 0.3, B.y - 0.3), Vector2(0, 0.3), 0.3, 0.0]]
		if int(w0[7]) == 0:
			runs.append_array([[In.position - Vector2(0.17, 0), Vector2(In.end.x + 0.17, In.position.y), Vector2(0, -0.17), 0.06, float(w0[5])],
				[In.position, Vector2(In.position.x, zf), Vector2(-0.17, 0), 0.06, float(w0[4])], [Vector2(In.end.x, In.position.y), Vector2(In.end.x, zf), Vector2(0.17, 0), 0.06, float(w0[4])]])
		for e: Array in runs:
			var a: Vector2 = e[0]
			var ab := (e[1] as Vector2) - a
			var out: Vector2 = e[2]
			if ab.length() < 0.1 or (out.y > 0.0 and ab.x < 0.0):
				continue
			var m := int(ceilf(ab.length() / HOLD_STEP))
			var hs := PackedFloat32Array()
			for i in m + 1:
				var q := a + ab * (float(i) / float(m)) + out
				var w := T * Vector3(q.x, 0.0, q.y)
				hs.append(float(ground.call(w.x, w.z)) - T.origin.y)
			for i in m:
				if maxf(hs[i], hs[i + 1]) < (0.3 if out.y > 0.0 else 0.05):
					continue
				_prism(st, body, T, a + ab * (float(i) / float(m)), a + ab * (float(i + 1) / float(m)), out, maxf(hs[i], 0.0) + float(e[3]), maxf(hs[i + 1], 0.0) + float(e[3]), float(e[4]), float(w0[6]))
				n += 1
	metrics["hold"] = n
	if n == 0:
		return
	var mi := MeshInstance3D.new()
	mi.name = "HillWalls"
	mi.mesh = st.commit()
	mi.material_override = XaPbrMaterials.get_palette().get("slate_wall") as Material
	add_child(mi)


## a piece of wall from a to b, `w` thick, ha and hb high at its ends, 0.4 m into the footing: drawn and solid. Its inner face leans
## in `lean` a metre up to `to`, against the wall of the house it stands behind
static func _prism(st: SurfaceTool, body: Node, T: Transform3D, a: Vector2, b: Vector2, w: Vector2, ha: float, hb: float, lean := 0.0, to := 0.0) -> void:
	var P := PackedVector3Array()
	var back := w.normalized() * lean
	for q: Array in [[a, ha, 1.0], [b, hb, 1.0], [b + w, hb, 0.0], [a + w, ha, 0.0]]:
		var p: Vector2 = q[0]
		var h := float(q[1])
		var t := p - back * minf(h, to) * float(q[2])
		var u := p + back * 0.4 * float(q[2])      # (on the same line under the floor, or it would cut through the wall at its foot)
		P.append(Vector3(u.x, -0.4, u.y))
		P.append(Vector3(t.x, h, t.y))
	var mid := Vector3.ZERO
	for p: Vector3 in P:
		mid += p / 8.0
	for f: Array in [[0, 1, 3, 2], [2, 3, 5, 4], [4, 5, 7, 6], [6, 7, 1, 0], [1, 7, 5, 3]]:
		var v := PackedVector3Array([P[int(f[0])], P[int(f[1])], P[int(f[2])], P[int(f[3])]])
		var nr := (v[2] - v[0]).cross(v[1] - v[0]).normalized()
		if nr.dot(v[0] - mid) < 0.0:
			nr = -nr
			v.reverse()
		var u := (v[1] - v[0]).normalized()
		for i: int in [0, 1, 2, 0, 2, 3]:
			var d := v[i] - v[0]
			st.set_normal(T.basis * nr)
			st.set_uv(Vector2(d.dot(u), d.dot(u.cross(nr))))
			st.add_vertex(T * v[i])
	var sh := ConvexPolygonShape3D.new()
	sh.points = P
	body.call("queue_shape", sh, T)


## boards in the ground-floor rooms: the kit draws the upper storeys' floors, but leaves the lowest to the ground it stands on
func _floors() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_normal(Vector3.UP)
	var n := 0
	for L: Dictionary in lots:
		if not WALLS.has(L["key"]) or int(WALLS[L["key"]][7]) == 1:
			continue
		var T := XaRooms._xf(L)
		var W := _walls(L["key"]).grow(-0.02)
		# a room's floor out to the drawn walls round it (a court's stop short of its yard)
		var out := 0.48 if L["key"] == "xa_scrap_court" else 0.75
		for f: Dictionary in ((XaRooms.item(L["key"], 0).get("walk", {}) as Dictionary).get("floors", []) as Array):
			if float(f["y"]) > 0.3:
				continue
			var r := Rect2()
			for q: Array in f["pts"]:
				var v := Vector2(float(q[0]), float(q[1]))
				r = Rect2(v, Vector2.ZERO) if r == Rect2() else r.expand(v)
			r = r.grow(out).intersection(W)
			if r.size.x < 0.5 or r.size.y < 0.5:
				continue
			var c := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
			for i: int in [0, 1, 2, 0, 2, 3]:
				var v: Vector2 = c[i]
				st.set_uv(v)
				st.add_vertex(T * Vector3(v.x, float(f["y"]) + 0.004, v.y))
			n += 1
	metrics["floors"] = n
	if n == 0:
		return
	var mi := MeshInstance3D.new()
	mi.name = "Floors"
	mi.mesh = st.commit()
	mi.material_override = XaPbrMaterials.get_palette().get("timber_floor") as Material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)


func _feet() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 0
	for L: Dictionary in lots:
		var top := float(L["y"]) - 0.02
		if top - float(L["low"]) < 0.1:
			continue
		var b: Array = L["bounds"]
		var h := top - float(L["low"]) + 0.5
		var box := BoxMesh.new()
		box.size = Vector3(float(b[3]) - float(b[0]), h, float(b[5]) - float(b[2]))
		st.append_from(box, 0, XaRooms._xf(L) * Transform3D(Basis.IDENTITY, Vector3((float(b[0]) + float(b[3])) * 0.5, -0.02 - h * 0.5, (float(b[2]) + float(b[5])) * 0.5)))
		n += 1
	metrics["feet"] = n
	if n == 0:
		return
	var mi := MeshInstance3D.new()
	mi.name = "Footings"
	mi.mesh = st.commit()
	mi.material_override = XaPbrMaterials.get_palette().get("slate_wall") as Material
	add_child(mi)


## the walker's: a house's own rooms (xanadu/xa_rooms.gd), or a box for one whose rooms the kit fills solid
func _collide(body: StaticBody3D, serai: Node3D, sm: Dictionary, k: float) -> void:
	var hollow := 0
	for L: Dictionary in lots:
		if XaRooms.add_colliders(L, body) > 0:
			hollow += 1
			continue
		_box(body, XaRooms._xf(L), L["bounds"], 1.0)
	_box(body, Transform3D(Basis.IDENTITY, serai.transform.origin), sm["lighting"]["bounds"], k)
	metrics["hollow"] = hollow
	metrics["shapes"] = int(body.get("shape_count"))
	for c: Node in body.call("split", CHUNK_M):
		body.add_child(c)
	add_child(body)     # (last: a shape body takes its queued shapes as it enters the tree)


static func _box(body: Node, at: Transform3D, b: Array, k: float) -> void:
	var s := BoxShape3D.new()
	var lo := Vector3(b[0], b[1], b[2]) * k
	var hi := Vector3(b[3], b[4], b[5]) * k
	# the walls, less the steps and awnings the bounds hold before the front
	hi.z = maxf(lo.z + 1.0, hi.z - 0.9 * k)
	s.size = hi - lo
	body.call("queue_shape", s, at * Transform3D(Basis.IDENTITY, (lo + hi) * 0.5))


func _process(dt: float) -> void:
	_wait -= dt
	if _wait > 0.0 or city_root == null:
		return
	_wait = 0.25
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		KratorMultikitCity.update_shadow_stand_ins(city_root, cam.global_position)
