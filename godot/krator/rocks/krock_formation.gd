extends RefCounted
## Composite rock formations (rock placement research, section 3.4): a few meshes of one set laid together and baked once into
## one mesh, so forty meshes give hundreds of silhouettes. The recipes are rocks.json "recipes":
##   tor      2-5 boulders stacked, each smaller and flattened, offset under a quarter of the one below, the joints sunk
##   outcrop  a cliff or large piece buried 45-65 %, 2-4 boulders leaning on its foot, 3-6 chips round it
##   rubble   8-20 small rocks in any orientation, each dropped onto what is under it (a heuristic, not a physics settle)
## layout() is pure data (the planner calls it on a worker: the formation's support points seat it like any rock);
## bake() makes the mesh and the collision hulls on the main thread, cached by (recipe, geology, seed). The packs' licences
## forbid repackaging, so a bake lives in memory only, never a committed resource.

const KRand := preload("res://tests/rand/krand.gd")
const Cat := preload("res://krator/rocks/krock_catalog.gd")
const RockMeta := preload("res://tools/rock_meta.gd")

static var _layouts := {}
static var _bakes := {}
static var _lmutex := Mutex.new()


static func sup_of(D: Dictionary, key: String, mir: bool) -> Array:
	var m: Dictionary = (D.get("meta", {}) as Dictionary).get(key, {})
	var out: Array = []
	for p: Array in (m.get("sup", []) as Array):
		out.append(Vector3(-float(p[0]) if mir else float(p[0]), float(p[1]), float(p[2])))
	return out


static func _min_y(sup: Array, b: Basis) -> float:
	var y := INF
	for p: Vector3 in sup:
		y = minf(y, (b * p).y)
	return y


static func _max_y(sup: Array, b: Basis) -> float:
	var y := -INF
	for p: Vector3 in sup:
		y = maxf(y, (b * p).y)
	return y


static func _pick(D: Dictionary, s: KRand.Stream, kinds: Array, geo: String, set_id: String) -> String:
	var pool: Array = []
	for k: String in kinds:
		for key: String in Cat.rocks_for(D, k, geo):
			if set_id == "" or key.begins_with(set_id + "/"):
				pool.append(key)
	if pool.is_empty() and geo != "":
		return _pick(D, s, kinds, "", set_id)
	return "" if pool.is_empty() else str(pool[s.int_in(0, pool.size() - 1)])


static func _basis(yaw: float, sc: Vector3, tilt: Basis = Basis.IDENTITY) -> Basis:
	return Basis(Vector3.UP, yaw) * tilt * Basis.from_scale(sc)


static func _random_rot(s: KRand.Stream) -> Basis:
	var q := Quaternion(Vector3(s.range_f(-1, 1), s.range_f(-1, 1), s.range_f(-1, 1)).normalized(), s.range_f(0.0, TAU))
	return Basis(q)


static func _part(D: Dictionary, key: String, mir: bool, target_r: float, sy_k: float) -> Dictionary:
	var m: Dictionary = (D.get("meta", {}) as Dictionary).get(key, {})
	var sb := Cat.scale_bounds(D, key)
	var s := clampf(target_r / maxf(float(m.get("r", 1.0)), 0.05), sb.x, sb.y)
	return {"key": key, "mir": mir, "s": s, "sy": s * sy_k, "h": float(m.get("h", 1.0)) * s * sy_k, "sup": sup_of(D, key, mir)}


## the formation's parts and its seat: {set, parts: [{key, mir, xf}], sup: [Vector3], r, h}; {} when the palette has nothing
static func layout(D: Dictionary, recipe: String, geo: String, seed_i: int) -> Dictionary:
	var lk := "%s|%s|%d" % [recipe, geo, seed_i]
	_lmutex.lock()
	var have: Variant = _layouts.get(lk)
	_lmutex.unlock()
	if have != null:
		return have
	var R: Dictionary = (D.get("recipes", {}) as Dictionary).get(recipe, {})
	var s := KRand.Stream.new(KRand.hash_ints(KRand.child(0x524F434B, "formation." + recipe), [seed_i, KRand.child(0, geo)]))
	var parts: Array = []
	var set_id := ""
	if recipe == "tor":
		var n := s.int_in(int(R["parts"][0]), int(R["parts"][1]))
		var r := s.range_f(float(R["base_r"][0]), float(R["base_r"][1]))
		var below_top := 0.0
		var below_xz := Vector2.ZERO
		var below_r := 0.0
		for i in n:
			var key := _pick(D, s, R["kinds"], geo, set_id)
			if key == "":
				break
			set_id = key.get_slice("/", 0)
			var P := _part(D, key, s.chance(0.5), r, float(R["flatten"]) * s.range_f(0.9, 1.1))
			var b := _basis(s.range_f(0.0, TAU), Vector3(P["s"] * s.range_f(0.9, 1.1), P["sy"], P["s"] * s.range_f(0.9, 1.1)))
			var off := Vector2.ZERO if i == 0 else below_xz + Vector2.from_angle(s.range_f(0.0, TAU)) * below_r * s.range_f(0.0, float(R["offset"]))
			var y := (0.0 if i == 0 else below_top) - _min_y(P["sup"], b) - float(R["sink"]) * float(P["h"])
			parts.append({"key": key, "mir": P["mir"], "xf": Transform3D(b, Vector3(off.x, y, off.y)), "sup": P["sup"]})
			below_top = y + _max_y(P["sup"], b)
			below_xz = off
			below_r = r
			r *= s.range_f(float(R["shrink"][0]), float(R["shrink"][1]))
	elif recipe == "outcrop":
		var key := _pick(D, s, R["core_kinds"], geo, "")
		if key != "":
			set_id = key.get_slice("/", 0)
			var cr := s.range_f(float(R["core_r"][0]), float(R["core_r"][1]))
			var P := _part(D, key, s.chance(0.5), cr, s.range_f(0.85, 1.1))
			var b := _basis(s.range_f(0.0, TAU), Vector3(P["s"], P["sy"], P["s"] * s.range_f(0.85, 1.15)))
			var y := -_min_y(P["sup"], b) - s.range_f(float(R["core_bury"][0]), float(R["core_bury"][1])) * float(P["h"])
			parts.append({"key": key, "mir": P["mir"], "xf": Transform3D(b, Vector3(0.0, y, 0.0)), "sup": P["sup"]})
			var nf := s.int_in(int(R["foot"][0]), int(R["foot"][1]))
			var a0 := s.range_f(0.0, TAU)
			for i in nf:
				var fk := _pick(D, s, R["foot_kinds"], geo, set_id)
				if fk == "":
					break
				var fr := s.range_f(float(R["foot_r"][0]), float(R["foot_r"][1]))
				var F := _part(D, fk, s.chance(0.5), fr, s.range_f(0.7, 1.0))
				var fb := _basis(s.range_f(0.0, TAU), Vector3(F["s"], F["sy"], F["s"]), Basis(Vector3(1, 0, 0), s.range_f(-0.3, 0.3)))
				var at := Vector2.from_angle(a0 + TAU * (float(i) + s.range_f(-0.25, 0.25)) / float(nf)) * cr * s.range_f(0.72, 0.95)
				parts.append({"key": fk, "mir": F["mir"], "xf": Transform3D(fb, Vector3(at.x, -_min_y(F["sup"], fb) - 0.25 * float(F["h"]), at.y)), "sup": F["sup"]})
			for i in s.int_in(int(R["chips"][0]), int(R["chips"][1])):
				var ck := _pick(D, s, R["chip_kinds"], geo, set_id)
				if ck == "":
					break
				var C := _part(D, ck, s.chance(0.5), s.range_f(float(R["chip_r"][0]), float(R["chip_r"][1])), s.range_f(0.6, 1.0))
				var cb := _random_rot(s) * Basis.from_scale(Vector3(C["s"], C["sy"], C["s"]))
				var at := Vector2.from_angle(s.range_f(0.0, TAU)) * cr * s.range_f(1.05, 1.5)
				parts.append({"key": ck, "mir": C["mir"], "xf": Transform3D(cb, Vector3(at.x, -_min_y(C["sup"], cb) - 0.3 * float(C["h"]), at.y)), "sup": C["sup"]})
	elif recipe == "rubble":
		var n := s.int_in(int(R["parts"][0]), int(R["parts"][1]))
		var spread := s.range_f(float(R["spread_r"][0]), float(R["spread_r"][1]))
		var placed: Array = []    # [xz, r, top]
		for i in n:
			var key := _pick(D, s, R["kinds"], geo, set_id)
			if key == "":
				break
			set_id = key.get_slice("/", 0)
			var pr := s.range_f(float(R["part_r"][0]), float(R["part_r"][1]))
			var P := _part(D, key, s.chance(0.5), pr, s.range_f(0.7, 1.0))
			var b := _random_rot(s) * Basis.from_scale(Vector3(P["s"], P["sy"], P["s"]))
			var at := Vector2.from_angle(s.range_f(0.0, TAU)) * spread * sqrt(s.next()) * (1.0 - 0.5 * float(i) / float(n))
			var rest := 0.0
			for q: Array in placed:
				if at.distance_to(q[0]) < (pr + float(q[1])) * 0.7:
					rest = maxf(rest, float(q[2]) - 0.3 * float(P["h"]))
			var y := rest - _min_y(P["sup"], b) - 0.15 * float(P["h"])
			parts.append({"key": key, "mir": P["mir"], "xf": Transform3D(b, Vector3(at.x, y, at.y)), "sup": P["sup"]})
			placed.append([at, pr, y + _max_y(P["sup"], b)])
	var out := {}
	if not parts.is_empty():
		var pts: Array = []
		for p: Dictionary in parts:
			for v: Vector3 in (p["sup"] as Array):
				pts.append((p["xf"] as Transform3D) * v)
			p.erase("sup")
		var dirs := RockMeta.dirs26()
		var sup: Array = []
		var rr := 0.0
		var lo := INF
		var hi := -INF
		for d: Vector3 in dirs:
			var best := Vector3.ZERO
			var bd := -INF
			for v: Vector3 in pts:
				if v.dot(d) > bd:
					bd = v.dot(d)
					best = v
			sup.append(best)
		for v: Vector3 in pts:
			rr = maxf(rr, Vector2(v.x, v.z).length())
			lo = minf(lo, v.y)
			hi = maxf(hi, v.y)
		out = {"set": set_id, "parts": parts, "sup": sup, "r": rr, "h": hi - lo}
	_lmutex.lock()
	_layouts[lk] = out
	_lmutex.unlock()
	return out


## the formation as one mesh (main thread): {mesh, hulls: [PackedVector3Array] (one per part, in the formation's frame), set}
static func bake(D: Dictionary, recipe: String, geo: String, seed_i: int) -> Dictionary:
	var bk := "%s|%s|%d" % [recipe, geo, seed_i]
	if _bakes.has(bk):
		return _bakes[bk]
	var L := layout(D, recipe, geo, seed_i)
	if L.is_empty():
		_bakes[bk] = {}
		return {}
	var maps := Cat.has_mesh_maps(str(L["set"]))
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var T := PackedFloat32Array()
	var UV := PackedVector2Array()
	var UV2 := PackedVector2Array()
	var C0 := PackedByteArray()
	var IX := PackedInt32Array()
	var hulls: Array = []
	var ok_uv := true
	var ok_uv2 := true
	for p: Dictionary in (L["parts"] as Array):
		var va := Cat.variant(str(p["key"]), bool(p["mir"]))
		if va.is_empty():
			continue
		var a: Array = va["arrays"]
		var xf: Transform3D = p["xf"]
		var nb := xf.basis.inverse().transposed()
		var base := V.size()
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
		for i in v.size():
			V.append(xf * v[i])
			N.append((nb * n[i]).normalized())
		if a[Mesh.ARRAY_TANGENT] is PackedFloat32Array:
			var t: PackedFloat32Array = a[Mesh.ARRAY_TANGENT]
			for i in v.size():
				var tv := (xf.basis * Vector3(t[i * 4], t[i * 4 + 1], t[i * 4 + 2])).normalized()
				T.append_array(PackedFloat32Array([tv.x, tv.y, tv.z, t[i * 4 + 3]]))
		ok_uv = ok_uv and a[Mesh.ARRAY_TEX_UV] is PackedVector2Array
		ok_uv2 = ok_uv2 and a[Mesh.ARRAY_TEX_UV2] is PackedVector2Array
		if a[Mesh.ARRAY_TEX_UV] is PackedVector2Array:
			UV.append_array(a[Mesh.ARRAY_TEX_UV])
		if a[Mesh.ARRAY_TEX_UV2] is PackedVector2Array:
			UV2.append_array(a[Mesh.ARRAY_TEX_UV2])
		if a[Mesh.ARRAY_CUSTOM0] is PackedByteArray:
			C0.append_array(a[Mesh.ARRAY_CUSTOM0])
		for i: int in (a[Mesh.ARRAY_INDEX] as PackedInt32Array):
			IX.append(base + i)
		var hp := PackedVector3Array()
		for q: Vector3 in (va["hull"] as PackedVector3Array):
			hp.append(xf * q)
		hulls.append(hp)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_INDEX] = IX
	if maps and T.size() == V.size() * 4:
		arr[Mesh.ARRAY_TANGENT] = T
	if ok_uv and UV.size() == V.size():
		arr[Mesh.ARRAY_TEX_UV] = UV
	if ok_uv2 and UV2.size() == V.size():
		arr[Mesh.ARRAY_TEX_UV2] = UV2
	var c0 := not maps and C0.size() == V.size() * 4
	if c0:
		arr[Mesh.ARRAY_CUSTOM0] = C0
	var out := {"mesh": Cat.lod_mesh(arr, c0), "hulls": hulls, "set": L["set"]}
	_bakes[bk] = out
	return out
