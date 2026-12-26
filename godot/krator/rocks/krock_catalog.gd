extends RefCounted
## The rock scatter's catalogue (the owner's rock packs, godot/assets/third-party/rocks; the plan: phase B of the rock
## placement research, side-session note rock-placement-research.md). Reads rocks.json (the hand-written classes, palettes,
## looks and recipes, and the measured meta godot/tools/rock_meta.gd writes), and makes on the main thread what the
## streamer draws:
##   variant(key, mirror)   one rock's mesh as the scatter draws it: a mirror twin when asked (winding reversed, never a negative
##                          scale in a MultiMesh), no vertex colours (the instance colour is the signal), indexed, tangents for a
##                          set with baked mesh maps, a baked occlusion and curvature in CUSTOM0 for a set without, generated
##                          LODs; and its convex hull's points for collision
##   material(set, geo, cover)   the rock surface with the instance signal on, one per set and look
## The planner (krock_scatter.gd) reads only data() and never a mesh: call data() on the main thread before it runs.

const KTP := preload("res://krator/kthirdparty.gd")
const DATA_PATH := "res://assets/third-party/rocks/rocks.json"
const RockMeta := preload("res://tools/rock_meta.gd")

## the scanned stones that lie in the repo itself (the hero slice's), one more set: they need no licensed pack
const OWN := "own"
const OWN_FILE := "res://data/hero/ground/rocks.bin"
const OWN_SCAN := "res://data/hero/ground/tex/scan_b3_"
const CRAG_FILE := "res://data/hero/ground/crags.bin"      # the same scans, those taken from in front closed to whole rocks (tools/hero_ground/bake_crags.py)
const OWN_LOOK := preload("res://shaders/near/field_stone.gdshader")
const CRAG_LOOK := preload("res://shaders/near/crag.gdshader")
const GRAIN := "granite"      # the soil whose picture is standing rock's grain (crag_walls)
const BiomeSoils := preload("res://krator/biome_soils.gd")
const CRAG_PIECES := ["cliff", "face1", "face2", "long", "tall", "block"]
const HeroGround := preload("res://krator/hero/ground/hero_ground.gd")

static var _data := {}
static var _variants := {}
static var _own_mat: ShaderMaterial = null
static var _crag_mats := {}


static func data() -> Dictionary:
	if _data.is_empty():
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		_data = v if v is Dictionary else {}
		var meta: Dictionary = _data.get_or_add("meta", {})
		# a rock rocks.json has not measured yet is measured here (the planner never loads a mesh)
		for key: String in (_data.get("rocks", {}) as Dictionary):
			if not meta.has(key) and set_on(key.get_slice("/", 0)):
				var m := KTP.rock_mesh(key.get_slice("/", 0), key.get_slice("/", 1))
				if m != null:
					meta[key] = RockMeta.measure(m)
	return _data


## the repo's own stones measured into data(), as the licensed ones are: is there any? (Main thread, before the planner runs)
static func own() -> bool:
	var D := data()
	if (D.get("sets", {}) as Dictionary).has(OWN):
		return _own_mat != null
	var c := Image.load_from_file(OWN_SCAN + "c.webp") if FileAccess.file_exists(OWN_SCAN + "c.webp") else null
	var n := Image.load_from_file(OWN_SCAN + "n.webp") if c != null else null
	var b := HeroGround.blob(OWN_FILE) if n != null else {}
	if D.is_empty() or b.is_empty():
		push_warning("krock_catalog: none of the repo's own stones (%s, %s*.webp: git lfs pull)" % [OWN_FILE, OWN_SCAN])
		return false
	(D["sets"] as Dictionary)[OWN] = {"on": true, "scale": {"*": [0.1, 4.0]}, "aniso_max": 1.35}
	var S: Array = b["head"]["surfaces"]
	var M := HeroGround.meshes(b)
	for i in S.size():
		var id := str((S[i] as Dictionary)["name"])
		if not id.begins_with("stone"):
			continue
		var key := OWN + "/" + id
		(D["rocks"] as Dictionary)[key] = {"kind": OWN, "geo": []}
		(D["meta"] as Dictionary)[key] = RockMeta.measure(M[i])
		var cs := M[i].create_convex_shape(true, true)
		_variants[key] = {"mesh": M[i], "hull": cs.points if cs != null else PackedVector3Array(), "arrays": [], "lods": ((S[i] as Dictionary).get("lods", []) as Array).size()}
	c.generate_mipmaps()
	n.generate_mipmaps()
	_own_mat = ShaderMaterial.new()
	_own_mat.shader = OWN_LOOK
	_own_mat.set_shader_parameter("scan_c", ImageTexture.create_from_image(c))
	_own_mat.set_shader_parameter("scan_n", ImageTexture.create_from_image(n))
	return true


## the scanned cliff, faces and blocks standing rock is made of (krock_crag.gd), measured into data() too: are they here? (Main thread, before
## the planner runs.) Of another kind than the loose stones, so no other class ever draws one
static func crags() -> bool:
	if not _crag_mats.is_empty():
		return true
	if not own():
		return false
	var D := data()
	var b := HeroGround.blob(CRAG_FILE) if not OS.get_cmdline_user_args().has("--old-crag-backs") and FileAccess.file_exists(CRAG_FILE) else {}
	if b.is_empty():
		b = HeroGround.blob(OWN_FILE)
	var S: Array = b["head"]["surfaces"]
	var at := {}
	var names := []
	for i in S.size():
		var s: Dictionary = S[i]
		if CRAG_PIECES.has(s["name"]):
			at[s["name"]] = i
			var scan := "scan_%s%d" % [s["set"], int(s["layer"])]
			if not names.has(scan):
				names.append(scan)
	for n: String in names:
		for k: String in ["_c", "_n"]:
			var f := FileAccess.open(HeroGround.DIR + "tex/" + n + k + ".webp", FileAccess.READ)
			if f == null or f.get_length() < 1024:
				push_warning("krock_catalog: no standing rock, %s%s.webp is not here (git lfs pull)" % [n, k])
				return false
	var cs := HeroGround.pictures(names, "c")
	var ns := HeroGround.pictures(names, "n")
	var M := HeroGround.meshes(b)
	var tex := {}
	for i in names.size():
		tex[names[i]] = [ImageTexture.create_from_image(cs[i]), ImageTexture.create_from_image(ns[i])]
	for n: String in CRAG_PIECES:
		var i: int = at[n]
		var s: Dictionary = S[i]
		var bb: Array = s["aabb"]
		var key := OWN + "/" + n
		(D["rocks"] as Dictionary)[key] = {"kind": "crag", "geo": []}
		(D["meta"] as Dictionary)[key] = {"aabb": bb, "r": 0.5 * Vector2(bb[3], bb[5]).length(), "h": bb[4]}
		var shape := M[i].create_convex_shape(true, true)
		((D["meta"] as Dictionary)[key] as Dictionary)["sup"] = _feet(M[i], bb) + (Array(shape.points) if shape != null else [])
		((D["meta"] as Dictionary)[key] as Dictionary)["rim"] = _rim(M[i], bb) if FRONTS.has(n) else []
		_variants[key] = {"mesh": M[i], "hull": shape.points if shape != null else PackedVector3Array(), "arrays": [], "lods": (s.get("lods", []) as Array).size()}
		var m := ShaderMaterial.new()
		m.shader = CRAG_LOOK
		var t: Array = tex["scan_%s%d" % [s["set"], int(s["layer"])]]
		m.set_shader_parameter("scan_c", t[0])
		m.set_shader_parameter("scan_n", t[1])
		m.set_shader_parameter("tall", float(bb[4]))
		_crag_mats[n] = m
	return true


## what the scans lack comes from the soils' own pictures, where the ground is drawn by the biomes' soils (`ground`: its material,
## krator/biome_soils.gd): a grain for whoever stands before them, and for the sides no scan shows (two thirds of a cliff or a face: it was taken
## from in front) the wall of scans the land's own cliffs wear. Else the scans as they are
static func crag_walls(ground: Variant) -> void:
	var g := ground as ShaderMaterial
	var at: Variant = g.get_shader_parameter("bs_wide_at") if g != null else null
	var n := -1
	if at != null:
		var soils: Array = BiomeSoils.read(BiomeSoils.PACK + "soils.json").get("soils", [])
		for i in soils.size():
			if (soils[i] as Dictionary)["id"] == GRAIN:
				n = i
	for m: ShaderMaterial in _crag_mats.values():
		m.set_shader_parameter("soil_c", g.get_shader_parameter("bs_c") if n >= 0 else null)
		m.set_shader_parameter("soil_n", g.get_shader_parameter("bs_n") if n >= 0 else null)
		m.set_shader_parameter("grain_at", n)
		m.set_shader_parameter("wall_at", int(at) if n >= 0 else -1)


# the underside of a scan: the lowest point of each of FEET columns of its box. It is cut off as raggedly as it was broken, up to half its height
# between one end and the other, so its box says little of where it touches the ground
const FEET := Vector2i(8, 4)

static func _feet(m: ArrayMesh, bb: Array) -> Array:
	var low: Array = []
	low.resize(FEET.x * FEET.y)
	var kx := FEET.x / float(bb[3]) * 0.9999
	var kz := FEET.y / float(bb[5]) * 0.9999
	for p: Vector3 in (m.surface_get_arrays(0)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
		var c := clampi(int((p.z - float(bb[2])) * kz), 0, FEET.y - 1) * FEET.x + clampi(int((p.x - float(bb[0])) * kx), 0, FEET.x - 1)
		if low[c] == null or p.y < (low[c] as Vector3).y:
			low[c] = p
	return low.filter(func(p: Variant) -> bool: return p != null)


# the lower edge of the front of a scan that was taken from in front: its lowest point in each of the middle RIM columns of RIM + 2, and its two lower
# corners, which are the first in the air where the slope falls away before it and to one side (by the columns alone a corner of a ledge stood half a
# metre up). It lies up to a seventh of the scan's height over the underside, whose lowest points are behind
const FRONTS := ["cliff", "face1", "face2"]
const RIM := 6

static func _rim(m: ArrayMesh, bb: Array) -> Array:
	var low: Array = []
	low.resize(RIM + 2)
	var A := m.surface_get_arrays(0)
	var V: PackedVector3Array = A[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = A[Mesh.ARRAY_NORMAL]
	var U: PackedVector2Array = A[Mesh.ARRAY_TEX_UV]
	var left := V[0]
	var right := V[0]
	for i in V.size():
		var v := V[i]
		if v.z - v.y - v.x > left.z - left.y - left.x:
			left = v
		if v.z - v.y + v.x > right.z - right.y + right.x:
			right = v
		if U[i].x < 1.5 and N[i].z > 0.35:      # (what the scan shows, and looks this way)
			var c := clampi(int((v.x - float(bb[0])) / float(bb[3]) * (RIM + 2)), 0, RIM + 1)
			if low[c] == null or v.y < (low[c] as Vector3).y:
				low[c] = v
	return low.slice(1, RIM + 1).filter(func(p: Variant) -> bool: return p != null) + [left, right]


static func set_on(set_id: String) -> bool:
	# on in rocks.json, and its files here (every rock set is in the licensed submodule: without it nothing is scattered)
	return bool(((_data.get("sets", {}) as Dictionary).get(set_id, {}) as Dictionary).get("on", false)) and KTP.set_present(set_id)


## the enabled rocks of a kind that suit a geology ("set/rock" keys, in rocks.json order)
static func rocks_for(D: Dictionary, kind: String, geo: String) -> Array:
	var out: Array = []
	var R: Dictionary = D.get("rocks", {})
	var S: Dictionary = D.get("sets", {})
	for key: String in R:
		var e: Dictionary = R[key]
		if str(e.get("kind")) != kind or not bool((S.get(key.get_slice("/", 0), {}) as Dictionary).get("on", false)):
			continue
		if not (D.get("meta", {}) as Dictionary).has(key):
			continue
		if geo == "" or (e.get("geo", []) as Array).has(geo) or (geo == "redsand" and (e.get("geo", []) as Array).has("sandstone")):
			out.append(key)
	return out


## the scale bounds a set allows a rock of a kind
static func scale_bounds(D: Dictionary, key: String) -> Vector2:
	var sc: Dictionary = ((D.get("sets", {}) as Dictionary).get(key.get_slice("/", 0), {}) as Dictionary).get("scale", {})
	var kind := str(((D.get("rocks", {}) as Dictionary).get(key, {}) as Dictionary).get("kind", ""))
	var b: Array = sc.get(kind, sc.get("*", [0.5, 2.0]))
	return Vector2(float(b[0]), float(b[1]))


static func look_record(D: Dictionary, geo: String, cover: String) -> Dictionary:
	var L: Dictionary = D.get("looks", {})
	var rec := {"primary": str((L.get("primary", {}) as Dictionary).get(geo, "rock.granite.tor"))}
	rec.merge((L.get("cover", {}) as Dictionary).get(cover, {}))
	return rec


static func material(set_id: String, geo: String, cover: String) -> ShaderMaterial:
	if set_id == OWN:
		return _crag_mats[geo] if cover == "crag" else _own_mat
	var D := data()
	var has_maps := not (((KTP.cfg().get("rock_sets", {}) as Dictionary).get(set_id, {}) as Dictionary).get("mesh_maps", {}) as Dictionary).is_empty()
	return KTP.rock_material_def(set_id, "scatter:%s_%s" % [geo, cover], look_record(D, geo, cover),
		{"use_instance": true, "has_custom0": not has_maps})


static func has_mesh_maps(set_id: String) -> bool:
	return not (((KTP.cfg().get("rock_sets", {}) as Dictionary).get(set_id, {}) as Dictionary).get("mesh_maps", {}) as Dictionary).is_empty()


## one rock as the scatter draws it: {mesh, hull (PackedVector3Array, the convex hull's points), arrays (the indexed,
## mirrored, signal-baked surface before its LODs, for the formation bake)}
static func variant(key: String, mirror: bool) -> Dictionary:
	var vk := key + ("|m" if mirror else "")
	if _variants.has(vk):
		return _variants[vk]
	var set_id := key.get_slice("/", 0)
	var base := KTP.rock_mesh(set_id, key.get_slice("/", 1))
	if base == null:
		_variants[vk] = {}
		return {}
	var arrays := surface_arrays(base, Transform3D(Basis.FLIP_X, Vector3.ZERO) if mirror else Transform3D.IDENTITY, has_mesh_maps(set_id))
	var mesh := lod_mesh(arrays, not has_mesh_maps(set_id))
	var hull := PackedVector3Array()
	var cs := mesh.create_convex_shape(true, true)
	if cs != null:
		hull = cs.points
	var out := {"mesh": mesh, "hull": hull, "arrays": arrays, "lods": last_lods}
	_variants[vk] = out
	return out


## a mesh's surfaces as one indexed triangle surface, transformed (a mirror reverses the winding), its vertex colours dropped,
## then tangents (a set with baked maps: its normal atlas needs them, and a mirror flips their handedness) or the baked
## CUSTOM0 occlusion and curvature (a set without)
static func surface_arrays(src: ArrayMesh, xf: Transform3D, maps: bool) -> Array:
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV := PackedVector2Array()
	var UV2 := PackedVector2Array()
	var has_uv := true
	var has_uv2 := true
	var nb := xf.basis.inverse().transposed()
	var flip := xf.basis.determinant() < 0.0
	for s in src.get_surface_count():
		var a := src.surface_get_arrays(s)
		var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL] if a[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
		var uv: PackedVector2Array = a[Mesh.ARRAY_TEX_UV] if a[Mesh.ARRAY_TEX_UV] != null else PackedVector2Array()
		var uv2: PackedVector2Array = a[Mesh.ARRAY_TEX_UV2] if a[Mesh.ARRAY_TEX_UV2] != null else PackedVector2Array()
		has_uv = has_uv and uv.size() == v.size()
		has_uv2 = has_uv2 and uv2.size() == v.size()
		var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX] if a[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var cnt := ix.size() if not ix.is_empty() else v.size()
		for t in range(0, cnt - 2, 3):
			var tri := [t, t + 2, t + 1] if flip else [t, t + 1, t + 2]
			for k: int in tri:
				var i: int = ix[k] if not ix.is_empty() else k
				V.append(xf * v[i])
				N.append((nb * n[i]).normalized() if n.size() == v.size() else Vector3.UP)
				if has_uv:
					UV.append(uv[i])
				if has_uv2:
					UV2.append(uv2[i])
	var st := SurfaceTool.new()
	var tmp := ArrayMesh.new()
	var a2 := []
	a2.resize(Mesh.ARRAY_MAX)
	a2[Mesh.ARRAY_VERTEX] = V
	a2[Mesh.ARRAY_NORMAL] = N
	if has_uv:
		a2[Mesh.ARRAY_TEX_UV] = UV
	if has_uv2:
		a2[Mesh.ARRAY_TEX_UV2] = UV2
	tmp.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a2)
	st.create_from(tmp, 0)
	st.index()
	if maps and has_uv:
		st.generate_tangents()
	var out := st.commit_to_arrays()
	if not maps:
		out[Mesh.ARRAY_CUSTOM0] = bake_oc(out)
	return out


## per vertex: R = an occlusion (lower and concave darker), G = curvature (convex brighter), as the baked oc atlas of the Godot
## pack reads (rock_triplanar.gdshader: AO = oc.r, curvature lightening = oc.g). Neighbours found through the welded position
static func bake_oc(a: Array) -> PackedByteArray:
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var ix: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	var lo := INF
	var hi := -INF
	for p in v:
		lo = minf(lo, p.y)
		hi = maxf(hi, p.y)
	var qid := PackedInt32Array()
	qid.resize(v.size())
	var qmap := {}
	for i in v.size():
		var key := Vector3i(roundi(v[i].x * 500.0), roundi(v[i].y * 500.0), roundi(v[i].z * 500.0))
		if not qmap.has(key):
			qmap[key] = qmap.size()
		qid[i] = int(qmap[key])
	var acc := PackedFloat32Array()
	acc.resize(qmap.size())
	var cnt := PackedInt32Array()
	cnt.resize(qmap.size())
	var qn := PackedVector3Array()
	qn.resize(qmap.size())
	for i in v.size():
		qn[qid[i]] += n[i]
	for t in range(0, ix.size() - 2, 3):
		for e in 3:
			var a0 := ix[t + e]
			var b0 := ix[t + (e + 1) % 3]
			for pr in [[a0, b0], [b0, a0]]:
				var pa: int = pr[0]
				var pb: int = pr[1]
				var d := v[pb] - v[pa]
				var L := d.length()
				if L > 1e-6:
					var q := qid[pa]
					acc[q] += d.dot(qn[q].normalized()) / L
					cnt[q] += 1
	var out := PackedByteArray()
	out.resize(v.size() * 4)
	var h := maxf(hi - lo, 1e-3)
	for i in v.size():
		var q := qid[i]
		var conc := acc[q] / float(maxi(cnt[q], 1))    # over 0: the neighbours rise above the tangent plane (a hollow)
		var curv := clampf(0.5 - conc * 1.4, 0.0, 1.0)
		var t := (v[i].y - lo) / h
		var ao := lerpf(0.62, 1.0, smoothstep(0.0, 0.45, t)) * lerpf(0.72, 1.0, clampf(1.0 - maxf(conc, 0.0) * 2.2, 0.0, 1.0))
		out[i * 4] = clampi(roundi(ao * 255.0), 0, 255)
		out[i * 4 + 1] = clampi(roundi(curv * 255.0), 0, 255)
		out[i * 4 + 2] = 0
		out[i * 4 + 3] = 255
	return out


static var _lod_args := -1
static var last_lods := 0


## the arrays as a mesh with generated LODs (ImporterMesh: the GPU picks a level by screen size)
static func lod_mesh(arrays: Array, custom0: bool) -> ArrayMesh:
	var flags := (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) if custom0 else 0
	var im := ImporterMesh.new()
	im.add_surface(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, null, "", flags)
	if _lod_args < 0:
		_lod_args = 3
		for m: Dictionary in ClassDB.class_get_method_list("ImporterMesh", true):
			if str(m["name"]) == "generate_lods":
				_lod_args = (m["args"] as Array).size()
	if _lod_args == 3:
		im.call("generate_lods", 60.0, 25.0, [])
	elif _lod_args == 2:
		im.call("generate_lods", 60.0, [])
	last_lods = im.get_surface_lod_count(0)
	var mesh := im.get_mesh()
	if mesh == null:
		mesh = ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays, [], {}, flags)
	return mesh
