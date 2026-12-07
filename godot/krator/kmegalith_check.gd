extends "res://krator/kbuild.gd"
## Disconnected-pieces check for krator/kmegalith.gd. Draws a megalith record into a KBuild that keeps every solid apart,
## joins solids that touch or overlap (convex hulls, separating axes, gaps up to TOL), and returns the solids that no chain
## of touching solids ties to the ground. Fallen blocks that lie on the ground pass; anything hanging in the air does not.
##
##   const KMegaCheck := preload("res://krator/kmegalith_check.gd")
##   var loose: Array = KMegaCheck.floating(rec)            # [] means every piece is held up
##   var loose2: Array = KMegaCheck.floating(rec, ground)   # ground: Callable (x, z) -> y

const TOL := 0.05
const MAT_KEYS := ["mega_inert", "mega_dark", "mega_pale", "mega_cast", "mega_carved", "mega_relief_bone",
	"mega_relief_slate", "mega_relief_oxblood", "mega_relief_jade", "mega_glow_cyan", "mega_glow_amber",
	"mega_ruined_cyan", "mega_ruined_amber", "mega_lunar_cyan", "mega_bronze", "mega_iron", "mega_gold", "mega_copper", "mega_slit_cyan",
	"mega_slit_amber", "mega_slit_ruined_cyan", "mega_slit_ruined_amber", "mega_slit_lunar"]

var pieces: Array = []   # [{"key": String, "v": Array of Vector3 (builder space)}]
var _open := false


func tri(key: String, a: Vector3, b: Vector3, c: Vector3, n: Vector3, uva := Vector2.ZERO, uvb := Vector2.ZERO, uvc := Vector2.ZERO,
		na := Vector3.ZERO, nb := Vector3.ZERO, nc := Vector3.ZERO) -> void:
	super.tri(key, a, b, c, n, uva, uvb, uvc, na, nb, nc)
	if not _open:
		pieces.append({"key": key, "v": []})
	var t := xf()
	(pieces[pieces.size() - 1]["v"] as Array).append_array([t * a, t * b, t * c])


func _begin(key: String) -> void:
	pieces.append({"key": key, "v": []})
	_open = true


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
		if not (p["v"] as Array).is_empty():
			solids.append(_solid(p))
	var parent: Array = range(solids.size())
	for i in range(solids.size()):
		for j in range(i + 1, solids.size()):
			if _root(parent, i) == _root(parent, j):
				continue
			if not (solids[i]["box"] as AABB).grow(TOL).intersects(solids[j]["box"] as AABB):
				continue
			if _touch(solids[i], solids[j]):
				parent[_root(parent, i)] = _root(parent, j)
	var held := {}
	var gaps: Array = []
	for i in range(solids.size()):
		var gap := INF
		for v: Vector3 in solids[i]["pts"]:
			gap = minf(gap, v.y - float(ground.call(v.x, v.z)))
		gaps.append(gap)
		if gap <= TOL:
			held[_root(parent, i)] = true
	var out: Array = []
	for i in range(solids.size()):
		if not held.has(_root(parent, i)):
			var bx: AABB = solids[i]["box"]
			out.append({"key": solids[i]["key"], "at": bx.get_center(), "size": bx.size, "gap": gaps[i]})
	return out


static func _root(parent: Array, i: int) -> int:
	while parent[i] != i:
		parent[i] = parent[parent[i]]
		i = parent[i]
	return i


static func _add_dir(into: Dictionary, d: Vector3) -> void:
	if d.length_squared() < 1e-10:
		return
	var u := d.normalized()
	var k := Vector3i((u * 1000.0).round())
	if not into.has(k) and not into.has(-k):
		into[k] = u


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
		_add_dir(normals, (b - a).cross(c - a))
		for e: Vector3 in [b - a, c - b, a - c]:
			_add_dir(edges, e)
		for q: Vector3 in [a, b, c]:
			pts[Vector3i((q * 1000.0).round())] = q
			box = box.expand(q)
	return {"key": p["key"], "pts": pts.values(), "n": normals.values(), "e": edges.values(), "box": box}


static func _apart(a: Array, b: Array, axis: Vector3) -> bool:
	var a0 := INF
	var a1 := -INF
	for p: Vector3 in a:
		var d := p.dot(axis)
		a0 = minf(a0, d)
		a1 = maxf(a1, d)
	var b0 := INF
	var b1 := -INF
	for p: Vector3 in b:
		var d := p.dot(axis)
		b0 = minf(b0, d)
		b1 = maxf(b1, d)
	return b0 - a1 > TOL or a0 - b1 > TOL


static func _touch(A: Dictionary, Bs: Dictionary) -> bool:
	for n: Vector3 in A["n"]:
		if _apart(A["pts"], Bs["pts"], n):
			return false
	for n: Vector3 in Bs["n"]:
		if _apart(A["pts"], Bs["pts"], n):
			return false
	for ea: Vector3 in A["e"]:
		for eb: Vector3 in Bs["e"]:
			var x := ea.cross(eb)
			if x.length_squared() > 1e-8 and _apart(A["pts"], Bs["pts"], x.normalized()):
				return false
	return true
