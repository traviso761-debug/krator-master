extends "res://krator/kbuild.gd"
## Disconnected-pieces check for krator/kmegalith.gd. Draws a megalith record into a KBuild that keeps every solid apart,
## joins solids that touch or overlap (convex hulls, separating axes, gaps up to TOL), and returns the solids that no chain
## of touching solids ties to the ground. Fallen blocks that lie on the ground pass; anything hanging in the air does not.
##
##   const KMegaCheck := preload("res://krator/kmegalith_check.gd")
##   var loose: Array = KMegaCheck.floating(rec)            # [] means every piece is held up
##   var loose2: Array = KMegaCheck.floating(rec, ground)   # ground: Callable (x, z) -> y

const KSolids := preload("res://krator/kmega_solids.gd")
const TOL := 0.05
const MAT_KEYS := ["mega_inert", "mega_dark", "mega_pale", "mega_cast", "mega_carved", "mega_relief_bone",
	"mega_relief_slate", "mega_relief_oxblood", "mega_relief_jade", "mega_glow_cyan", "mega_glow_amber",
	"mega_ruined_cyan", "mega_ruined_amber", "mega_lunar_cyan", "mega_bronze", "mega_iron", "mega_gold", "mega_copper", "mega_slit_cyan",
	"mega_slit_amber", "mega_slit_ruined_cyan", "mega_slit_ruined_amber", "mega_slit_lunar"]

var pieces: Array = []   # [{"key": String, "v": Array of Vector3 (builder space)}]
var _open := false


func tri(key: String, a: Vector3, b: Vector3, c: Vector3, n: Vector3, uva := Vector2.ZERO, uvb := Vector2.ZERO, uvc := Vector2.ZERO,
		na := Vector3.ZERO, nb := Vector3.ZERO, nc := Vector3.ZERO, u2a := Vector2.ZERO, u2b := Vector2.ZERO, u2c := Vector2.ZERO) -> void:
	super.tri(key, a, b, c, n, uva, uvb, uvc, na, nb, nc, u2a, u2b, u2c)
	if not _open:
		pieces.append({"key": key, "v": []})
	var t := xf()
	(pieces[pieces.size() - 1]["v"] as Array).append_array([t * a, t * b, t * c])


func _begin(key: String) -> void:
	pieces.append({"key": key, "v": []})
	_open = true


## a worn solid (kmega_solids.emit): one piece, with its own separating-axis record, moved into this builder's space
func hull(key: String, tris: Array, col: PackedVector3Array, collide := true, core := {}) -> void:
	_begin(key)
	super.hull(key, tris, col, collide, core)
	_open = false
	if core.is_empty():
		return
	var t := xf()
	var pts: Array = []
	var n: Array = []
	var e: Array = []
	for p: Vector3 in core["pts"]:
		pts.append(t * p)
	for p: Vector3 in core["n"]:
		n.append(t.basis * p)
	for p: Vector3 in core["e"]:
		e.append(t.basis * p)
	var last: Dictionary = pieces[pieces.size() - 1]
	last["sat"] = {"pts": pts, "n": n, "e": e, "box": KSolids.bounds(pts)}


func box(key: String, c: Vector3, s: Vector3, yaw := 0.0, collide := true, skip: Array = []) -> void:
	_begin(key)
	super.box(key, c, s, yaw, collide, skip)
	_open = false


func frustum(key: String, cx: float, cz: float, y0: float, y1: float, w0: float, d0: float, w1: float, d1: float, collide := true,
		top := true, bottom := false, top_key := "") -> void:
	_begin(key)
	super.frustum(key, cx, cz, y0, y1, w0, d0, w1, d1, collide, top, bottom, top_key)
	_open = false


func cone(key: String, cx: float, cz: float, y0: float, y1: float, r0: float, r1: float, n: int, top := true, bottom := false, collide := true) -> void:
	_begin(key)
	super.cone(key, cx, cz, y0, y1, r0, r1, n, top, bottom, collide)
	_open = false


func ramp(key: String, p0: Vector3, p1: Vector3, w: float, t: float, ph := 0.0, key_wall := "", collide := true) -> void:
	_begin(key)
	super.ramp(key, p0, p1, w, t, ph, key_wall, collide)
	_open = false


static func _flat(_x: float, _z: float) -> float:
	return 0.0


static func floating(rec: Dictionary, ground: Callable = Callable()) -> Array:
	var g := ground if ground.is_valid() else Callable(_flat_ground())
	var mats := {}
	for k: String in MAT_KEYS:
		mats[k] = null
	var B: RefCounted = load("res://krator/kmegalith_check.gd").new()
	load("res://krator/kmegalith.gd").draw_into(rec, mats, null, g, B, Vector3.ZERO)
	return B.loose(g)


static func eye_stone_floating(rec: Dictionary, ground: Callable = Callable()) -> Array:
	var g := ground if ground.is_valid() else Callable(_flat_ground())
	var mats := {}
	for k: String in MAT_KEYS:
		mats[k] = null
	var B: RefCounted = load("res://krator/kmegalith_check.gd").new()
	load("res://krator/kmegalith.gd").draw_eye_stone(rec, mats, g, B, Vector3.ZERO)
	return B.loose(g)


## the material keys a record's solids use: {key: true}
static func keys(rec: Dictionary) -> Dictionary:
	var mats := {}
	for k: String in MAT_KEYS:
		mats[k] = null
	var B: RefCounted = load("res://krator/kmegalith_check.gd").new()
	load("res://krator/kmegalith.gd").draw_into(rec, mats, null, _flat_ground(), B, Vector3.ZERO)
	var out := {}
	for p: Dictionary in B.pieces:
		out[p["key"]] = true
	return out


static func _flat_ground() -> Callable:
	return func(_x: float, _z: float) -> float: return 0.0


## the solids not tied to the ground: [{"key", "at": centre, "size", "gap": height of its lowest point over the ground}]
func loose(ground: Callable) -> Array:
	var solids: Array = []
	for p: Dictionary in pieces:
		if p.has("sat"):
			var r: Dictionary = (p["sat"] as Dictionary).duplicate()
			r["key"] = p["key"]
			solids.append(r)
		elif not (p["v"] as Array).is_empty():
			solids.append(_solid(p))
	var held := {}
	var gaps: Array = []
	gaps.resize(solids.size())
	var groups := KSolids.clusters(solids)
	for g in range(groups.size()):
		for i: int in groups[g]:
			var gap := INF
			for v: Vector3 in solids[i]["pts"]:
				gap = minf(gap, v.y - float(ground.call(v.x, v.z)))
			gaps[i] = gap
			if gap <= TOL:
				held[g] = true
	var out: Array = []
	for g in range(groups.size()):
		if held.has(g):
			continue
		for i: int in groups[g]:
			var bx: AABB = solids[i]["box"]
			out.append({"key": solids[i]["key"], "at": bx.get_center(), "size": bx.size, "gap": gaps[i]})
	return out


## the separating-axis record of a piece gathered triangle by triangle
static func _solid(p: Dictionary) -> Dictionary:
	var pts := {}
	var normals := {}
	var edges := {}
	var v: Array = p["v"]
	var box := AABB(v[0], Vector3.ZERO)
	for i in range(0, v.size(), 3):
		var a: Vector3 = v[i]
		var b: Vector3 = v[i + 1]
		var c: Vector3 = v[i + 2]
		KSolids._add_dir(normals, (b - a).cross(c - a))
		for e: Vector3 in [b - a, c - b, a - c]:
			KSolids._add_dir(edges, e)
		for q: Vector3 in [a, b, c]:
			pts[Vector3i((q * 1000.0).round())] = q
			box = box.expand(q)
	return {"key": p["key"], "pts": pts.values(), "n": normals.values(), "e": edges.values(), "box": box}
