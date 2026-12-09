extends RefCounted
## THEODIGA AT ITS REAL SITE: THE CLERGY'S LEVELS (the owner, 2026-12-08: "port theodiga model with interiors to the actual world
## location"; scale: "full storeys, 0.7 shell"). The dam stands in the Ālph's gorge at DAM_S (krator/xa_region_ground.gd), drawn
## from kits/ancients' theodiga-today page exported with ?thworld=1 (godot/data/theodiga/dam: the ruin and the Dome today, the
## page's shells and rooms and town left out) and placed by xa_dam.gd. Its inhabited levels are drawn HERE, at the world's own
## scale, from settlements/theodiga/world/bake_arc.py (godot/data/theodiga/theodiga-arc.json): the one plan
## (theodiga_blueprint.py) scaled whole, each unit's band of storeys refilled with full-size storeys (the crest's blocks and the
## gallery 3, the fin heads 7), the rooms planned on kits/ancients-interiors' plates and furnished in the Xanadu culture.
##   the floors      each storey's outline, a 0.3 m slab under it (the plates' aikSlab)
##   the partitions  each plate wall a run of 0.12 m boxes to the storey's clear height, a 2.15 m door gap and lintel where it has
##                   a door (8zz-interiors.js aikPolyWall)
##   the shell       TH_ARC_SHELL's walls (0.3 m, outside each storey's outline, opened at its ways out) and roofs, recorded by
##                   the bake: the dam's own skin round the rooms, flush with the scaled ruin round them
##   the furniture   the plan's records drawn by XaFurnish (the Xanadu subset pack, else the full catalog pack)
## Every record is in the dam group's frame (x east across the span, z downstream, y up from the foot) in world metres: the node
## takes the dam's position and yaw at scale 1. Colliders are boxes (walls, partitions) and the floors' own triangles with back
## faces on; one StaticBody3D a unit, so a body's shapes stay few (godot-worldbuilding pitfalls 5). The sealed levels are not
## here: they are 07's dungeon.
const XaFurnish := preload("res://xanadu/xa_furnish.gd")
const PATH := "res://data/theodiga/theodiga-arc.json"
const TEX_DIR := "res://data/theodiga/dam/tex"
const PROPS_DIR := "res://data/theodiga/props"   # its own subset pack: tools/vehicles_pack.py --export-glb catalog-props --only <the keys>
const ROOMS_VIS := 260.0              # the rooms, floors and partitions drawn within this of the camera (the shell always)
const FURN_VIS := 70.0

var data: Dictionary = {}
var stats := {"units": 0, "storeys": 0, "floor_tris": 0, "partition_boxes": 0, "shell_boxes": 0, "roofs": 0, "bodies": 0,
	"box_shapes": 0, "pieces": 0, "missing": [], "stairs": 0, "floor_pieces": 0}
var furnisher: RefCounted = null


static func load_data(path: String = PATH) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var J: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return J if J is Dictionary else {}


## the dam's concrete (its page pack's family), world-metre triplanar: a procedural box or slab carries no UVs
static func concrete(fam: String = "concrete") -> Material:
	var pj := TEX_DIR + "/pack.json"
	if FileAccess.file_exists(pj):
		var P: Variant = JSON.parse_string(FileAccess.get_file_as_string(pj))
		if P is Dictionary and ((P as Dictionary).get("families", {}) as Dictionary).has(fam):
			var F: Dictionary = (P["families"] as Dictionary)[fam]
			var sm: ShaderMaterial = KratorKmat._material(F, null, TEX_DIR, {}, false)
			sm.set_shader_parameter("world_uv", true)
			return sm
	var m := StandardMaterial3D.new()   # no pack: plain, and the test reports it
	m.albedo_color = Color(0.78, 0.76, 0.72)
	m.uv1_triplanar = true
	m.set_meta("krator_fallback", true)
	return m


# ------------------------------------------------------------------------------------------------ geometry (CW outward)
static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3) -> void:
	# Vulkan front faces wind clockwise seen from outside: ((b - a) x (c - a)) . n < 0
	if (b - a).cross(c - a).dot(n) > 0.0:
		var t := b
		b = c
		c = t
	for v: Vector3 in [a, b, c]:
		st.set_normal(n)
		st.add_vertex(v)


static func _quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	_tri(st, a, b, c, n)
	_tri(st, a, c, d, n)


## a box centred at p, turned ry about y, of size s (x along its run, y up, z through): its six faces, and its shape
static func box(st: SurfaceTool, p: Vector3, ry: float, s: Vector3) -> Transform3D:
	return box_b(st, p, Basis(Vector3.UP, ry), s)


static func box_b(st: SurfaceTool, p: Vector3, B: Basis, s: Vector3) -> Transform3D:
	var hx := B.x * s.x * 0.5
	var hy := Vector3.UP * s.y * 0.5
	var hz := B.z * s.z * 0.5
	var c := [p - hx - hy - hz, p + hx - hy - hz, p + hx - hy + hz, p - hx - hy + hz,
		p - hx + hy - hz, p + hx + hy - hz, p + hx + hy + hz, p - hx + hy + hz]
	_quad(st, c[4], c[5], c[6], c[7], B.y)
	_quad(st, c[0], c[1], c[2], c[3], -B.y)
	_quad(st, c[0], c[1], c[5], c[4], -B.z)
	_quad(st, c[3], c[2], c[6], c[7], B.z)
	_quad(st, c[0], c[3], c[7], c[4], -B.x)
	_quad(st, c[1], c[2], c[6], c[5], B.x)
	return Transform3D(B, p)


## a slab: the polygon (x, z) from y0 to y0 + t; its collider goes to `top` as convex prisms (the polygon cut into convex
## pieces, each y0..y0 + t): volumetric, never a trimesh (the open world allows no ConcavePolygonShape3D: xanadu_open_test)
static func slab(st: SurfaceTool, poly: Array, y0: float, t: float, top: Array) -> int:
	var P := PackedVector2Array()
	for q_v: Variant in poly:
		P.append(Vector2(float((q_v as Array)[0]), float((q_v as Array)[1])))
	if P.size() >= 2 and P[0].distance_to(P[P.size() - 1]) < 1e-4:
		P.remove_at(P.size() - 1)
	var idx := Geometry2D.triangulate_polygon(P)
	if idx.is_empty():
		return 0
	var y1 := y0 + t
	for i in range(0, idx.size(), 3):
		var a := P[idx[i]]
		var b := P[idx[i + 1]]
		var c := P[idx[i + 2]]
		_tri(st, Vector3(a.x, y1, a.y), Vector3(b.x, y1, b.y), Vector3(c.x, y1, c.y), Vector3.UP)
		_tri(st, Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(c.x, y0, c.y), Vector3.DOWN)
	var pieces: Array = Geometry2D.decompose_polygon_in_convex(P)
	if pieces.is_empty():
		for i in range(0, idx.size(), 3):
			pieces.append(PackedVector2Array([P[idx[i]], P[idx[i + 1]], P[idx[i + 2]]]))
	for pc_v: Variant in pieces:
		var pts := PackedVector3Array()
		for q: Vector2 in (pc_v as PackedVector2Array):
			pts.append(Vector3(q.x, y1, q.y))
			pts.append(Vector3(q.x, y0, q.y))
		top.append(pts)
	var area := 0.0
	for i in range(P.size()):
		area += P[i].x * P[(i + 1) % P.size()].y - P[(i + 1) % P.size()].x * P[i].y
	for i in range(P.size()):
		var a := P[i]
		var b := P[(i + 1) % P.size()]
		var e := (b - a).normalized()
		var n2 := Vector2(e.y, -e.x) if area > 0.0 else Vector2(-e.y, e.x)
		_quad(st, Vector3(a.x, y0, a.y), Vector3(b.x, y0, b.y), Vector3(b.x, y1, b.y), Vector3(a.x, y1, a.y), Vector3(n2.x, 0.0, n2.y))
	return idx.size() / 3


## one plate wall (a polyline at y) as boxes to `top`, with its door's gap and lintel (8zz-interiors.js aikPolyWall)
static func partition(st: SurfaceTool, W: Dictionary, top: float, thick: float, door_h: float, shapes: Array) -> int:
	var pts: Array = W["pts"]
	var y := float(W["y"])
	var D: Variant = W.get("door")
	var gi := -1
	var gt := 0.0
	if D is Dictionary:
		var best := INF
		var at := Vector2(float((D["at"] as Array)[0]), float((D["at"] as Array)[1]))
		for i in range(pts.size() - 1):
			var a := Vector2(float(pts[i][0]), float(pts[i][1]))
			var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
			var L2 := maxf((b - a).length_squared(), 1e-9)
			var t := clampf((at - a).dot(b - a) / L2, 0.0, 1.0)
			var e := (a + (b - a) * t).distance_squared_to(at)
			if e < best:
				best = e
				gi = i
				gt = t
	var n := 0
	for i in range(pts.size() - 1):
		var a := Vector2(float(pts[i][0]), float(pts[i][1]))
		var b := Vector2(float(pts[i + 1][0]), float(pts[i + 1][1]))
		if i == gi:
			var L := a.distance_to(b)
			var h := minf(0.5, float((D as Dictionary)["w"]) * 0.5 / maxf(L, 1e-6))
			var pa := a.lerp(b, maxf(0.0, gt - h))
			var pb := a.lerp(b, minf(1.0, gt + h))
			n += _piece(st, a, pa, y, y + top, thick, shapes)
			n += _piece(st, pb, b, y, y + top, thick, shapes)
			if top > door_h + 0.1:
				n += _piece(st, pa, pb, y + door_h, y + top, thick, shapes)
		else:
			n += _piece(st, a, b, y, y + top, thick, shapes)
	return n


## a scissor stair's flight (bake_arc.js THE STAIRS): its steps drawn as a stepped mass on the storey's floor, walked on a
## ramp (one box whose top runs through the nosings: a CharacterBody3D does not step up 0.19 m risers on its own)
static func stair(st: SurfaceTool, f: Dictionary, shapes: Array) -> void:
	var a := Vector2(float(f["from"][0]), float(f["from"][1]))
	var b := Vector2(float(f["top"][0]), float(f["top"][1]))
	var y0 := float(f["y0"])
	var y1 := float(f["y1"])
	var n := int(f["steps"])
	var w := float(f["w"])
	var u := (b - a).normalized()
	var ry := atan2(-u.y, u.x)
	var tr := a.distance_to(b) / float(n)
	var rise := (y1 - y0) / float(n)
	for i in range(n):
		var c := a + u * (tr * (float(i) + 0.5))
		var top := y0 + rise * float(i + 1)
		var lo := maxf(y0, top - 0.6)    # a 0.6 m deep tread block, the flight open under (a soffit, not a solid ramp)
		box(st, Vector3(c.x, (lo + top) * 0.5, c.y), ry, Vector3(tr, top - lo, w))
	var X := Vector3(b.x - a.x, y1 - y0, b.y - a.y).normalized()
	var Z := Vector3(-u.y, 0.0, u.x)
	var Y := Z.cross(X)
	var L := Vector3(b.x - a.x, y1 - y0, b.y - a.y).length()
	var T := 0.2
	var mid := Vector3((a.x + b.x) * 0.5, (y0 + y1) * 0.5, (a.y + b.y) * 0.5) - Y * (T * 0.5)
	shapes.append([Transform3D(Basis(X, Y, Z), mid), Vector3(L, T, w)])
	# the guard rails round the opening in the floor above: on each long edge that faces floor (the landing's side always; the
	# far side too when the flight is on the middle strip, the back strip's flight beside it), 1 m high, on the floor's edge
	var Fr: Dictionary = f["frame"]
	var o := Vector2(float(Fr["o"][0]), float(Fr["o"][1]))
	var vv := Vector2(float(Fr["v"][0]), float(Fr["v"][1]))
	var tv: Array = Fr["tv"]
	var edges: Array = [float(tv[0]) - 0.03]
	if int(f["strip"]) == 1:
		edges.append(float(tv[1]) + 0.03)
	var sm := float(Fr["s0"]) + float(Fr["run"]) * 0.5
	for e_v: Variant in edges:
		var c2 := o + u * sm + vv * float(e_v)
		var rs := Vector3(float(Fr["run"]), 1.0, 0.05)
		shapes.append([box(st, Vector3(c2.x, y1 + 0.5, c2.y), ry, rs), rs])


static func _piece(st: SurfaceTool, a: Vector2, b: Vector2, y0: float, y1: float, th: float, shapes: Array) -> int:
	var L := a.distance_to(b)
	if L < 0.05 or y1 - y0 < 0.05:
		return 0
	var m := (a + b) * 0.5
	var s := Vector3(L, y1 - y0, th)
	var xf := box(st, Vector3(m.x, (y0 + y1) * 0.5, m.y), atan2(-(b.y - a.y), b.x - a.x), s)
	shapes.append([xf, s])
	return 1


# ------------------------------------------------------------------------------------------------ drawing
## the clergy's levels under `parent`, in the dam group's frame (the caller places the node at the dam's foot and yaw, scale 1)
func build(parent: Node3D, mat: Material = null) -> Node3D:
	if data.is_empty():
		data = load_data()
	var root := Node3D.new()
	root.name = "TheodigaArc"
	parent.add_child(root)
	if data.is_empty():
		push_warning("xa_theodiga: no %s (settlements/theodiga/world/bake_arc.py)" % PATH)
		return root
	if mat == null:
		mat = concrete()
	stats["fallback_material"] = mat.has_meta("krator_fallback")
	var part: Dictionary = data.get("part", {"thick": 0.12, "door_h": 2.15})
	var slab_t := float(data.get("slab", 0.3))
	# the shell first: its boxes and roofs belong to no one unit's rooms (the dam's skin), drawn far
	var shell: Dictionary = data.get("shell", {})
	var s_st := SurfaceTool.new()
	s_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var s_shapes: Array = []
	var s_top: Array = []
	for w_v: Variant in (shell.get("walls", []) as Array):
		var w: Dictionary = w_v
		var p: Array = w["p"]
		var s: Array = w["s"]
		var sz := Vector3(float(s[0]), float(s[1]), float(s[2]))
		s_shapes.append([box(s_st, Vector3(float(p[0]), float(p[1]), float(p[2])), float(w["ry"]), sz), sz])
	for r_v: Variant in (shell.get("roofs", []) as Array):
		var r: Dictionary = r_v
		slab(s_st, r["poly"], float(r["y"]), float(r["t"]), s_top)
		stats["roofs"] += 1
	stats["shell_boxes"] = s_shapes.size()
	_finish(root, "Shell", s_st, mat, s_shapes, s_top, 0.0, false)
	# each unit: its floors and partitions (one mesh, drawn near), its colliders (one body)
	for b_v: Variant in (data.get("buildings", []) as Array):
		var b: Dictionary = b_v
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var shapes: Array = []
		var top: Array = []
		for s_v: Variant in (b["storeys"] as Array):
			var sd: Dictionary = s_v
			var y := float(sd["y"])
			# the floor: the outline, cut round the openings over the flights from below (bake_arc.js); the outline when it has none
			var fl: Array = sd.get("floors", [sd["outline"]])
			for q_v: Variant in fl:
				stats["floor_tris"] += slab(st, q_v, y - slab_t, slab_t, top)
				stats["floor_pieces"] += 1
			for W_v: Variant in (sd["walls"] as Array):
				stats["partition_boxes"] += partition(st, W_v, float(sd["h"]), float(part["thick"]), float(part["door_h"]), shapes)
			stats["storeys"] += 1
		for f_v: Variant in (b.get("stairs", []) as Array):
			stair(st, f_v, shapes)
			stats["stairs"] += 1
		_finish(root, str(b["id"]), st, mat, shapes, top, ROOMS_VIS, true)
		stats["units"] += 1
	# the furniture: the plan's records, drawn by the Xanadu furnisher (its pack, its colliders, 40 m cells)
	var recs: Array = data.get("furniture", [])
	if not recs.is_empty():
		furnisher = XaFurnish.new()
		if FileAccess.file_exists(PROPS_DIR + "/catalog-props.glb"):
			furnisher.set("loader", KratorVehiclesLoader.new(PROPS_DIR))
		var fr: Node3D = furnisher.call("draw", root, recs, "TheodigaFurniture", false, FURN_VIS)
		var fs: Dictionary = furnisher.get("stats")
		stats["pieces"] = int(fs.get("pieces", 0))
		stats["missing"] = fs.get("missing", [])
		stats["furniture_error"] = fs.get("error", "")
		if fr != null:
			_indoor(fr)
	return root


func _finish(root: Node3D, nm: String, st: SurfaceTool, mat: Material, shapes: Array, top: Array, vis: float, indoor: bool) -> void:
	var mesh := st.commit()
	if mesh.get_surface_count() > 0:
		mesh.surface_set_material(0, mat)
		var mi := MeshInstance3D.new()
		mi.name = nm.replace(".", "_") + "_mesh"
		mi.mesh = mesh
		if vis > 0.0:
			mi.visibility_range_end = vis
		mi.layers = 3 if indoor else 1   # lit by the sun's layer and the interiors' light (pitfalls 21)
		root.add_child(mi)
	if shapes.is_empty() and top.is_empty():
		return
	var body := StaticBody3D.new()
	body.name = nm.replace(".", "_") + "_body"
	root.add_child(body)
	for sh_v: Variant in shapes:
		var sh: Array = sh_v
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = sh[1]
		cs.shape = bs
		cs.transform = sh[0]
		body.add_child(cs)
	for pts_v: Variant in top:
		var cs := CollisionShape3D.new()
		var cv := ConvexPolygonShape3D.new()
		cv.points = pts_v
		cs.shape = cv
		body.add_child(cs)
		stats["floor_prisms"] = int(stats.get("floor_prisms", 0)) + 1
	stats["bodies"] += 1
	stats["box_shapes"] += shapes.size()


static func _indoor(n: Node) -> void:
	if n is VisualInstance3D:
		(n as VisualInstance3D).layers = 3
	for c in n.get_children():
		_indoor(c)


## the rooms' records (for the sim and the tests): [{id, kind, building, y, h, poly, doors, furnish}]
func rooms() -> Array:
	if data.is_empty():
		data = load_data()
	var out: Array = []
	for b_v: Variant in (data.get("buildings", []) as Array):
		for s_v: Variant in ((b_v as Dictionary)["storeys"] as Array):
			var sd: Dictionary = s_v
			for R_v: Variant in (sd["rooms"] as Array):
				var R: Dictionary = (R_v as Dictionary).duplicate()
				R["building"] = (b_v as Dictionary)["id"]
				R["y"] = float(sd["y"])
				R["h"] = float(sd["h"])
				out.append(R)
	return out
