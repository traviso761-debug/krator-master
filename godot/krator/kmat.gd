# Material-library surfaces back on a glTF region: three's GLTFExporter keeps only a library material's base PBR
# values (its hooks, its roughness map and the break-up are lost), but the material's extras still name it
# ({lib, fam}). This rebuilds each one from the build's own pack (tools/textures/pack.py: tex/pack.json and the
# processed maps, which already carry the tint, brightness and roughness lift) as the library surface (one of its three
# shaders: `variant`).
# Run after GLTFDocument.generate_scene; returns a summary for the spike's report.
class_name KratorKmat
extends RefCounted

# The library surface's three shaders (shaders/library_body.gdshaderinc; GODOT-LOOK-PLAN.md C5). One body, three render
# setups: a shader that writes ALPHA at all is drawn in the transparent pass, and one that culls no face rasterises both.
const LIB := preload("res://shaders/library.gdshader")                     # opaque, back faces culled
const LIB_TWOSIDED := preload("res://shaders/library_twosided.gdshader")   # opaque, both faces
const LIB_CUTOUT := preload("res://shaders/library_cutout.gdshader")       # both faces, an alpha scissor
# the share of a merged mesh's triangles that may wind against their normals before it is drawn on both faces
const WINDS_AGAINST_MAX := 0.01


# a library surface, whichever of the three shaders draws it
static func is_lib(sh: Shader) -> bool:
	return sh != null and (sh == LIB or sh == LIB_TWOSIDED or sh == LIB_CUTOUT)


# The shader a record takes: the cut-out for an alpha test with a map to cut by (without a map the test never ran), both
# faces where three draws both (doubleSided), else the opaque one with its back faces culled.
static func variant(double_sided: bool, alpha_test := 0.0, has_map := false) -> Shader:
	if alpha_test > 0.0 and has_map:
		return LIB_CUTOUT
	return LIB_TWOSIDED if double_sided else LIB


# A material's two-sided twin: the same parameters on LIB_TWOSIDED. Made once and kept on the material (meta
# krator_twosided), so every node that needs it shares one. Any other material comes back as it is.
static func twosided(m: Material) -> Material:
	var sm := m as ShaderMaterial
	if sm == null or sm.shader != LIB:
		return m
	if sm.has_meta("krator_twosided"):
		return sm.get_meta("krator_twosided")
	var t := sm.duplicate() as ShaderMaterial
	t.shader = LIB_TWOSIDED
	if t.has_meta("krator") and t.get_meta("krator") is Dictionary:
		var km: Dictionary = (t.get_meta("krator") as Dictionary).duplicate()
		km["shader"] = "library_twosided.gdshader"
		t.set_meta("krator", km)
	sm.set_meta("krator_twosided", t)
	return t


# A two-sided material's culled twin: the same parameters on LIB. For a mesh the export marks `closed` (a closed solid:
# GODOT-LOOK-PLAN.md section 13), whose back faces nothing can see. Kept on the material (meta krator_onesided).
static func onesided(m: Material) -> Material:
	var sm := m as ShaderMaterial
	if sm == null or sm.shader != LIB_TWOSIDED:
		return m
	if sm.has_meta("krator_onesided"):
		return sm.get_meta("krator_onesided")
	var t := sm.duplicate() as ShaderMaterial
	t.shader = LIB
	if t.has_meta("krator_twosided"):
		t.remove_meta("krator_twosided")
	if t.has_meta("krator") and t.get_meta("krator") is Dictionary:
		var km: Dictionary = (t.get_meta("krator") as Dictionary).duplicate()
		km["shader"] = "library.gdshader"
		t.set_meta("krator", km)
	t.set_meta("krator_twosided", sm)   # fit() puts a node back on both faces through this
	sm.set_meta("krator_onesided", t)
	return t


# A library or world-PBR material's beveled twin (never LIB_CUTOUT alpha cards or form_uv2 / unlit surfaces).
static func beveled(m: Material, bevel_m := 0.045) -> Material:
	var sm := m as ShaderMaterial
	if sm == null or sm.shader == null or sm.shader == LIB_CUTOUT:
		return m
	if sm.shader != LIB and sm.shader != LIB_TWOSIDED:
		if not sm.shader.code.contains("uniform bool crease_uv2"):
			return m
	if sm.get_shader_parameter("form_uv2") == true or sm.get_shader_parameter("unlit") == true:
		return m
	var cur_eb: Variant = sm.get_shader_parameter("edge_bevel")
	if sm.get_shader_parameter("crease_uv2") == true and (cur_eb is float or cur_eb is int) and is_equal_approx(float(cur_eb), bevel_m):
		return sm
	var mk := "krator_bevel_%d" % int(round(bevel_m * 10000.0))
	if sm.has_meta(mk):
		return sm.get_meta(mk)
	var t := sm.duplicate() as ShaderMaterial
	t.set_shader_parameter("crease_uv2", true)
	t.set_shader_parameter("edge_bevel", bevel_m)
	for k in ["krator_twosided", "krator_onesided"]:
		if t.has_meta(k):
			t.remove_meta(k)
	sm.set_meta(mk, t)
	return t


static func _uf_find(uf: PackedInt32Array, x: int) -> int:
	var r := x
	while uf[r] != r:
		r = uf[r]
	var cur := x
	while cur != r:
		var nxt := uf[cur]
		uf[cur] = r
		cur = nxt
	return r


# Zero-triangle procedural edge-bevel UV2 baker: groups flat coplanar triangles into architectural faces
# (boxes, planks, beams, gables, hip wedges, cornices, frames, footings) and assigns normalized [-1..1]^2 face-edge
# coordinates in UV2 while leaving curved surfaces (domes, spheres, posts, stupas) at (0, 0) so they stay smooth.
# Never overwrites existing UV2 (such as core/export `form` or `wind` channels).
static func bake_crease_uv2(arrays: Array, max_verts := 300000) -> bool:
	if arrays.size() <= Mesh.ARRAY_TEX_UV2 or not (arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arrays[Mesh.ARRAY_NORMAL] is PackedVector3Array):
		return false
	if arrays[Mesh.ARRAY_TEX_UV2] is PackedVector2Array and (arrays[Mesh.ARRAY_TEX_UV2] as PackedVector2Array).size() > 0:
		return false
	var V: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var N: PackedVector3Array = arrays[Mesh.ARRAY_NORMAL]
	var n_v: int = V.size()
	if n_v < 3 or n_v != N.size() or n_v > max_verts or n_v > 0xFFFFFE:
		return false
	var has_idx: bool = arrays[Mesh.ARRAY_INDEX] is PackedInt32Array and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() >= 3
	var IDX: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if has_idx else PackedInt32Array()
	var n_tri: int = int(IDX.size() / 3) if has_idx else int(n_v / 3)
	if n_tri <= 0:
		return false

	var p0: Vector3 = V[0]
	var pos_map := {}
	var q_pos := PackedVector3Array()
	var qv := PackedInt32Array()
	qv.resize(n_v)
	for vi in n_v:
		var p: Vector3 = V[vi]
		var qx: int = int(round((p.x - p0.x) * 500.0)) & 0x1FFFFF
		var qy: int = int(round((p.y - p0.y) * 500.0)) & 0x1FFFFF
		var qz: int = int(round((p.z - p0.z) * 500.0)) & 0x1FFFFF
		var pkey: int = (qx << 42) | (qy << 21) | qz
		if pos_map.has(pkey):
			qv[vi] = int(pos_map[pkey])
		else:
			var nid: int = q_pos.size()
			pos_map[pkey] = nid
			q_pos.append(p)
			qv[vi] = nid

	var tri_flat := PackedByteArray()
	tri_flat.resize(n_tri)
	var tri_n := PackedVector3Array()
	tri_n.resize(n_tri)
	var uf := PackedInt32Array()
	uf.resize(n_tri)
	var edge_first := {}
	var any_flat := false

	for t in n_tri:
		uf[t] = t
		var i0: int = IDX[t * 3] if has_idx else t * 3
		var i1: int = IDX[t * 3 + 1] if has_idx else t * 3 + 1
		var i2: int = IDX[t * 3 + 2] if has_idx else t * 3 + 2
		var n0: Vector3 = N[i0]
		var n1: Vector3 = N[i1]
		var n2: Vector3 = N[i2]
		if n0.dot(n1) < 0.992 or n1.dot(n2) < 0.992 or n0.dot(n2) < 0.992:
			tri_flat[t] = 0
			continue
		var fn: Vector3 = (n0 + n1 + n2).normalized()
		if fn.length_squared() < 0.5:
			tri_flat[t] = 0
			continue
		tri_flat[t] = 1
		any_flat = true
		tri_n[t] = fn
		var q0: int = qv[i0]
		var q1: int = qv[i1]
		var q2: int = qv[i2]
		if q0 != q1:
			var ek01: int = (mini(q0, q1) << 24) | maxi(q0, q1)
			if edge_first.has(ek01):
				var pt01: int = int(edge_first[ek01])
				if tri_n[pt01].dot(fn) > 0.94:
					var ra0 := _uf_find(uf, pt01)
					var rb0 := _uf_find(uf, t)
					if ra0 != rb0:
						uf[rb0] = ra0
			else:
				edge_first[ek01] = t
		if q1 != q2:
			var ek12: int = (mini(q1, q2) << 24) | maxi(q1, q2)
			if edge_first.has(ek12):
				var pt12: int = int(edge_first[ek12])
				if tri_n[pt12].dot(fn) > 0.94:
					var ra1 := _uf_find(uf, pt12)
					var rb1 := _uf_find(uf, t)
					if ra1 != rb1:
						uf[rb1] = ra1
			else:
				edge_first[ek12] = t
		if q2 != q0:
			var ek20: int = (mini(q2, q0) << 24) | maxi(q2, q0)
			if edge_first.has(ek20):
				var pt20: int = int(edge_first[ek20])
				if tri_n[pt20].dot(fn) > 0.94:
					var ra2 := _uf_find(uf, pt20)
					var rb2 := _uf_find(uf, t)
					if ra2 != rb2:
						uf[rb2] = ra2
			else:
				edge_first[ek20] = t

	if not any_flat:
		return false

	var uv2 := PackedVector2Array()
	uv2.resize(n_v)
	var patches := {}
	for t in n_tri:
		if tri_flat[t] == 0:
			continue
		var r := _uf_find(uf, t)
		var pd: Dictionary
		if patches.has(r):
			pd = patches[r]
		else:
			pd = {"n": tri_n[t], "v_set": {}, "q_set": {}, "edges": {}}
			patches[r] = pd
		var vs: Dictionary = pd["v_set"]
		var qs: Dictionary = pd["q_set"]
		var ed: Dictionary = pd["edges"]
		var i0: int = IDX[t * 3] if has_idx else t * 3
		var i1: int = IDX[t * 3 + 1] if has_idx else t * 3 + 1
		var i2: int = IDX[t * 3 + 2] if has_idx else t * 3 + 2
		vs[i0] = true; vs[i1] = true; vs[i2] = true
		var q0: int = qv[i0]; var q1: int = qv[i1]; var q2: int = qv[i2]
		qs[q0] = true; qs[q1] = true; qs[q2] = true
		if q0 != q1:
			var pk01: int = (mini(q0, q1) << 24) | maxi(q0, q1)
			ed[pk01] = int(ed.get(pk01, 0)) + 1
		if q1 != q2:
			var pk12: int = (mini(q1, q2) << 24) | maxi(q1, q2)
			ed[pk12] = int(ed.get(pk12, 0)) + 1
		if q2 != q0:
			var pk20: int = (mini(q2, q0) << 24) | maxi(q2, q0)
			ed[pk20] = int(ed.get(pk20, 0)) + 1

	var wrote_any := false
	for rk in patches:
		var pd2: Dictionary = patches[rk]
		var np: Vector3 = pd2["n"]
		var qs2: Dictionary = pd2["q_set"]
		if qs2.size() < 3:
			continue
		var ed2: Dictionary = pd2["edges"]
		var best_dir := Vector3.ZERO
		var best_len_sq := 0.0
		for ek_v in ed2:
			if int(ed2[ek_v]) == 1:
				var ek_i: int = int(ek_v)
				var ea: int = (ek_i >> 24) & 0xFFFFFF
				var eb: int = ek_i & 0xFFFFFF
				var dv: Vector3 = q_pos[eb] - q_pos[ea]
				dv -= np * dv.dot(np)
				var lsq := dv.length_squared()
				if lsq > best_len_sq:
					best_len_sq = lsq
					best_dir = dv
		if best_len_sq < 1e-6:
			var up_ref := Vector3.UP if absf(np.y) < 0.9 else Vector3.RIGHT
			best_dir = up_ref.cross(np)
			best_len_sq = best_dir.length_squared()
		if best_len_sq < 1e-6:
			continue
		var t1: Vector3 = best_dir.normalized()
		var t2: Vector3 = np.cross(t1).normalized()

		var q_uv := {}
		if qs2.size() == 4:
			var q_list: Array = []
			for qk in qs2:
				var qp: Vector3 = q_pos[int(qk)]
				q_list.append({"q": int(qk), "x": qp.dot(t1), "y": qp.dot(t2)})
			q_list.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["y"]) < float(b["y"]))
			var bot0: Dictionary = q_list[0]
			var bot1: Dictionary = q_list[1]
			if float(bot0["x"]) > float(bot1["x"]):
				var tmp := bot0; bot0 = bot1; bot1 = tmp
			var top0: Dictionary = q_list[2]
			var top1: Dictionary = q_list[3]
			if float(top0["x"]) > float(top1["x"]):
				var tmp2 := top0; top0 = top1; top1 = tmp2
			var bot_w := float(bot1["x"]) - float(bot0["x"])
			var top_w := float(top1["x"]) - float(top0["x"])
			var max_w := maxf(bot_w, top_w)
			var min_w := minf(bot_w, top_w)
			var h_span := 0.5 * (float(top0["y"]) + float(top1["y"])) - 0.5 * (float(bot0["y"]) + float(bot1["y"]))
			if max_w > 0.02 and h_span > 0.02 and min_w >= 0.14 * max_w:
				q_uv[int(bot0["q"])] = Vector2(-1.0, -1.0)
				q_uv[int(bot1["q"])] = Vector2(1.0, -1.0)
				q_uv[int(top0["q"])] = Vector2(-1.0, 1.0)
				q_uv[int(top1["q"])] = Vector2(1.0, 1.0)

		var vs2: Dictionary = pd2["v_set"]
		if not q_uv.is_empty():
			for vk in vs2:
				var vi2 := int(vk)
				var qid := qv[vi2]
				if q_uv.has(qid):
					uv2[vi2] = q_uv[qid]
					wrote_any = true
		else:
			var x0 := INF; var x1 := -INF
			var y0 := INF; var y1 := -INF
			for qk2 in qs2:
				var qp2: Vector3 = q_pos[int(qk2)]
				var px := qp2.dot(t1)
				var py := qp2.dot(t2)
				x0 = minf(x0, px); x1 = maxf(x1, px)
				y0 = minf(y0, py); y1 = maxf(y1, py)
			var sx := x1 - x0
			var sy := y1 - y0
			if sx > 0.02 and sy > 0.02:
				for vk2 in vs2:
					var vi3 := int(vk2)
					var vp3: Vector3 = V[vi3]
					var u := clampf(-1.0 + 2.0 * (vp3.dot(t1) - x0) / sx, -1.0, 1.0)
					var v := clampf(-1.0 + 2.0 * (vp3.dot(t2) - y0) / sy, -1.0, 1.0)
					uv2[vi3] = Vector2(u, v)
					wrote_any = true

	if not wrote_any:
		return false
	arrays[Mesh.ARRAY_TEX_UV2] = uv2
	return true


# Welds smooth normals across gentle rock/landform dihedral angles (`dot(fn_a, fn_b) >= cos_crease`) so curved spires,
# hoodoos, boulders, and pipes have zero polygonal prism facets, while preserving crisp split normals on structural
# cleavage faces / basalt columns / block edges AND baking `UV2` procedural bevel coordinates onto every sharp arris!
static func smooth_and_bevel_rock_mesh(src: ArrayMesh, cos_crease := 0.54) -> ArrayMesh:
	if src == null or src.get_surface_count() == 0 or src.surface_get_primitive_type(0) != Mesh.PRIMITIVE_TRIANGLES:
		return src
	var arr := src.surface_get_arrays(0)
	if not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array):
		return src
	var in_v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	if in_v.size() < 3:
		return src
	var has_idx: bool = arr[Mesh.ARRAY_INDEX] is PackedInt32Array and (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() >= 3
	var in_idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if has_idx else PackedInt32Array()
	var n_tri: int = int(in_idx.size() / 3) if has_idx else int(in_v.size() / 3)
	if n_tri <= 0:
		return src
	var has_col: bool = arr[Mesh.ARRAY_COLOR] is PackedColorArray and (arr[Mesh.ARRAY_COLOR] as PackedColorArray).size() == in_v.size()
	var in_c: PackedColorArray = arr[Mesh.ARRAY_COLOR] if has_col else PackedColorArray()
	var has_uv: bool = arr[Mesh.ARRAY_TEX_UV] is PackedVector2Array and (arr[Mesh.ARRAY_TEX_UV] as PackedVector2Array).size() == in_v.size()
	var in_uv: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV] if has_uv else PackedVector2Array()

	var out_v := PackedVector3Array(); out_v.resize(n_tri * 3)
	var out_n := PackedVector3Array(); out_n.resize(n_tri * 3)
	var out_c := PackedColorArray()
	if has_col:
		out_c.resize(n_tri * 3)
	var out_uv := PackedVector2Array()
	if has_uv:
		out_uv.resize(n_tri * 3)

	var p0: Vector3 = in_v[0]
	var pos_map := {}
	var pos_tris: Array = []
	var v_qid := PackedInt32Array(); v_qid.resize(n_tri * 3)
	var tri_fn := PackedVector3Array(); tri_fn.resize(n_tri)
	var tri_area_fn := PackedVector3Array(); tri_area_fn.resize(n_tri)

	for t: int in n_tri:
		var i0: int = in_idx[t * 3] if has_idx else t * 3
		var i1: int = in_idx[t * 3 + 1] if has_idx else t * 3 + 1
		var i2: int = in_idx[t * 3 + 2] if has_idx else t * 3 + 2
		var va := in_v[i0]; var vb := in_v[i1]; var vc := in_v[i2]
		out_v[t * 3] = va; out_v[t * 3 + 1] = vb; out_v[t * 3 + 2] = vc
		if has_col:
			out_c[t * 3] = in_c[i0]; out_c[t * 3 + 1] = in_c[i1]; out_c[t * 3 + 2] = in_c[i2]
		if has_uv:
			out_uv[t * 3] = in_uv[i0]; out_uv[t * 3 + 1] = in_uv[i1]; out_uv[t * 3 + 2] = in_uv[i2]
		# Godot front-face winding (clockwise from front): (vc - va) x (vb - va) points outward
		var afn := (vc - va).cross(vb - va)
		var len2 := afn.length_squared()
		tri_area_fn[t] = afn if len2 > 1e-12 else Vector3.UP
		tri_fn[t] = (afn / sqrt(len2)) if len2 > 1e-12 else Vector3.UP
		for k: int in 3:
			var pv := out_v[t * 3 + k]
			var qx: int = int(round((pv.x - p0.x) * 500.0)) & 0x1FFFFF
			var qy: int = int(round((pv.y - p0.y) * 500.0)) & 0x1FFFFF
			var qz: int = int(round((pv.z - p0.z) * 500.0)) & 0x1FFFFF
			var pkey: int = (qx << 42) | (qy << 21) | qz
			var qid: int
			if pos_map.has(pkey):
				qid = int(pos_map[pkey])
			else:
				qid = pos_tris.size()
				pos_map[pkey] = qid
				pos_tris.append(PackedInt32Array())
			v_qid[t * 3 + k] = qid
			var tl: PackedInt32Array = pos_tris[qid]
			tl.append(t)
			pos_tris[qid] = tl

	for t2: int in n_tri:
		var fn0 := tri_fn[t2]
		for k2: int in 3:
			var vi := t2 * 3 + k2
			var adj: PackedInt32Array = pos_tris[v_qid[vi]]
			var sum_n := Vector3.ZERO
			for at: int in adj:
				if fn0.dot(tri_fn[at]) >= cos_crease:
					sum_n += tri_area_fn[at]
			out_n[vi] = sum_n.normalized() if sum_n.length_squared() > 1e-12 else fn0

	var new_arr := []
	new_arr.resize(Mesh.ARRAY_MAX)
	new_arr[Mesh.ARRAY_VERTEX] = out_v
	new_arr[Mesh.ARRAY_NORMAL] = out_n
	if has_col:
		new_arr[Mesh.ARRAY_COLOR] = out_c
	if has_uv:
		new_arr[Mesh.ARRAY_TEX_UV] = out_uv
	if not bake_crease_uv2(new_arr):
		var zero_uv2 := PackedVector2Array()
		zero_uv2.resize(out_v.size())
		new_arr[Mesh.ARRAY_TEX_UV2] = zero_uv2
	var out_mesh := ArrayMesh.new()
	out_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, new_arr)
	var old_mat := src.surface_get_material(0)
	if old_mat != null:
		out_mesh.surface_set_material(0, old_mat)
	return out_mesh


# Returns a copy of `mesh` with crease UV2 baked onto eligible triangle surfaces (preserving cooked LODs & shadow_mesh),
# memoized in `cache` so shared MultiMesh prototypes are baked at most once.
static func bake_crease_uv2_mesh(mesh: Mesh, cache: Dictionary = {}, max_verts := 300000) -> Mesh:
	if mesh == null or not (mesh is ArrayMesh):
		return mesh
	if cache.has(mesh):
		return cache[mesh]
	var src := mesh as ArrayMesh
	var ns := src.get_surface_count()
	if ns == 0 or src.get_blend_shape_count() > 0:
		cache[mesh] = mesh
		return mesh
	var needs_any := false
	for s in ns:
		if src.surface_get_primitive_type(s) == Mesh.PRIMITIVE_TRIANGLES and (int(src.surface_get_format(s)) & Mesh.ARRAY_FORMAT_TEX_UV2) == 0 and src.surface_get_array_len(s) <= max_verts:
			needs_any = true
			break
	if not needs_any:
		cache[mesh] = mesh
		return mesh

	var baked_arrs: Array = []
	baked_arrs.resize(ns)
	var changed := false
	for s in ns:
		var arr := src.surface_get_arrays(s)
		if src.surface_get_primitive_type(s) == Mesh.PRIMITIVE_TRIANGLES and (int(src.surface_get_format(s)) & Mesh.ARRAY_FORMAT_TEX_UV2) == 0:
			if bake_crease_uv2(arr, max_verts):
				changed = true
		baked_arrs[s] = arr
	if not changed:
		cache[mesh] = mesh
		return mesh

	var out := ArrayMesh.new()
	for s in ns:
		out.add_surface_from_arrays(src.surface_get_primitive_type(s), baked_arrs[s])
		out.surface_set_name(s, src.surface_get_name(s))
		var smat := src.surface_get_material(s)
		if smat != null:
			out.surface_set_material(s, smat)
	# Preserve KratorCook LOD index lists and welded shadow_mesh (vertex indices 0..vc-1 are unchanged)
	var src_surfs = src.get("_surfaces")
	var out_surfs = out.get("_surfaces")
	if src_surfs is Array and out_surfs is Array and (src_surfs as Array).size() == (out_surfs as Array).size():
		var any_lods := false
		var patched := []
		for s in (out_surfs as Array).size():
			var d_out: Dictionary = ((out_surfs as Array)[s] as Dictionary).duplicate()
			var d_src: Dictionary = (src_surfs as Array)[s]
			if d_src.has("lods"):
				d_out["lods"] = d_src["lods"]
				any_lods = true
			patched.append(d_out)
		if any_lods:
			out.set("_surfaces", patched)
	if src.shadow_mesh != null and src.shadow_mesh.get_surface_count() == out.get_surface_count():
		out.shadow_mesh = src.shadow_mesh
	out.resource_name = src.resource_name
	cache[mesh] = out
	return out


# does any instance of a MultiMesh mirror its mesh (a negative determinant)? Neither three nor Godot flips the winding of
# one instance, but the scene export bakes a mirrored InstancedMesh's own matrix into every instance (core/export
# 10-core-export-scene.js), where three had flipped the whole mesh
static func mirrored(mm: MultiMesh) -> bool:
	if mm == null or mm.transform_format != MultiMesh.TRANSFORM_3D:
		return false
	var st := 12 + (4 if mm.use_colors else 0) + (4 if mm.use_custom_data else 0)
	var buf := mm.buffer
	var n := mini(mm.instance_count, buf.size() / st)
	for i in n:
		var b := i * st
		if Vector3(buf[b], buf[b + 4], buf[b + 8]).cross(Vector3(buf[b + 1], buf[b + 5], buf[b + 9])).dot(Vector3(buf[b + 2], buf[b + 6], buf[b + 10])) < 0.0:
			return true
	return false


# The share of a mesh's triangles that wind against their own normals, on at most `cap` of them, evenly spaced (Godot's
# front face is clockwise). The scene export bakes each mesh's world matrix into a bucket's vertices and leaves the
# index order alone, so a mirrored mesh, which three drew with its winding flipped, arrives inside out.
## src: the mesh's import data (the glTF's ImporterMesh, its arrays on the CPU), read instead of the rendering server's copy
## of the mesh (a readback from the GPU, and with the rendering on its own thread a wait for it). Ignored when its
## surfaces don't line up with the mesh's (2026-12-14; tests/kit_cpu_arrays_test.gd)
static func winds_against(mesh: Mesh, cap := 2000, src: ImporterMesh = null) -> float:
	if mesh == null:
		return 0.0
	if src != null and src.get_surface_count() != mesh.get_surface_count():
		src = null
	var rev := 0
	var tested := 0
	for s in mesh.get_surface_count():
		var arr := src.get_surface_arrays(s) if src != null else mesh.surface_get_arrays(s)
		if arr.size() <= Mesh.ARRAY_INDEX or not (arr[Mesh.ARRAY_VERTEX] is PackedVector3Array) or not (arr[Mesh.ARRAY_NORMAL] is PackedVector3Array):
			continue
		var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var nv: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		if nv.size() != v.size():
			continue
		var has_idx: bool = arr[Mesh.ARRAY_INDEX] is PackedInt32Array and (arr[Mesh.ARRAY_INDEX] as PackedInt32Array).size() > 0
		var idx: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if has_idx else PackedInt32Array()
		var tris := (idx.size() if has_idx else v.size()) / 3
		var step := maxi(1, int(ceil(float(tris) / float(maxi(cap, 1)))))
		for t in range(0, tris, step):
			var i0 := idx[t * 3] if has_idx else t * 3
			var i1 := idx[t * 3 + 1] if has_idx else t * 3 + 1
			var i2 := idx[t * 3 + 2] if has_idx else t * 3 + 2
			var g := (v[i2] - v[i0]).cross(v[i1] - v[i0])
			if g.length_squared() < 1e-14:
				continue
			tested += 1
			if g.dot(nv[i0] + nv[i1] + nv[i2]) < 0.0:
				rev += 1
	return float(rev) / float(tested) if tested > 0 else 0.0


# Back-face culling only where it is safe: a node drawn on the opaque, back-culled shader moves to its two-sided twin
# when its instances are mirrored (a MultiMesh) or too many of its triangles wind against their normals (a merged
# mesh). Returns why it moved, or "" when the node is left as it was (any other material is).
static func fit(gi: GeometryInstance3D) -> String:
	if gi == null:
		return ""
	var sm := gi.material_override as ShaderMaterial
	if sm == null or sm.shader != LIB:
		return ""
	var why := ""
	if gi is MultiMeshInstance3D:
		if mirrored((gi as MultiMeshInstance3D).multimesh):
			why = "mirrored instances"
	elif gi is MeshInstance3D:
		var share := winds_against((gi as MeshInstance3D).mesh)
		if share > WINDS_AGAINST_MAX:
			why = "%.1f%% of its triangles wind against their normals" % (share * 100.0)
	if why != "":
		gi.material_override = twosided(sm)
	return why


# The names the K5 split used (claude/kit-graphics-k1k5; merged with this file's three-shader version 2026-11-23): kept
# for code written against them. shader_for picks by the alpha test alone, as K5 did; variant() also weighs the faces.
static func is_library(sh: Shader) -> bool:
	return is_lib(sh)


static func shader_for(alpha_test: float) -> Shader:
	return LIB_CUTOUT if alpha_test > 0.0 else LIB


static func apply(scene: Node, state: GLTFState, tex_dir: String, bevel_m := 0.045) -> Dictionary:
	var out := {"replaced": 0, "families": {}, "unmatched": {}}
	var pack = KData.read_json(tex_dir + "/pack.json")
	if not (pack is Dictionary):
		out["error"] = "no pack at " + tex_dir
		return out
	var fams: Dictionary = pack["families"]
	var by_lib := {}
	for f in fams:
		if not by_lib.has(fams[f]["lib"]):
			by_lib[fams[f]["lib"]] = f
	var gmats: Array = state.json.get("materials", [])
	var imported: Array = state.get_materials()
	var swap := {}
	var cache := {}
	for i in min(gmats.size(), imported.size()):
		var ex: Dictionary = gmats[i].get("extras", {})
		if not ex.has("lib"):
			continue
		var fam = ex.get("fam")
		if fam == null or not fams.has(fam):
			fam = by_lib.get(ex["lib"])
		if fam == null:
			out["unmatched"][ex["lib"]] = true
			continue
		swap[imported[i]] = _material(fams[fam], imported[i], tex_dir, cache, gmats[i].get("doubleSided", false), not ex.get("uvMetres", false))
		out["families"][fam] = out["families"].get(fam, 0) + 1
	# the catalog furniture's render families (extras {family}): vertex-coloured meshes with no UVs, whose map is a
	# DETAIL map the page projects triplanar from the mesh's own position (girder/src/48-detail.js), scaled by
	# 1/tile and brightened by 1/mean^2.2 so the vertex colours keep their brightness; those colours are sRGB values
	# the page linearises in its vertex shader (core/furnish srgbHook). StandardMaterial3D has all three built in
	for i in min(gmats.size(), imported.size()):
		var ex: Dictionary = gmats[i].get("extras", {})
		if not ex.has("family") or not (imported[i] is BaseMaterial3D):
			continue
		var bm := imported[i] as BaseMaterial3D
		bm.vertex_color_use_as_albedo = true
		bm.vertex_color_is_srgb = true
		var F = fams.get("f_" + str(ex["family"]))
		if F == null or bm.albedo_texture == null:
			out["unmatched"]["f_" + str(ex["family"])] = true
			continue
		var tile: float = F.get("scale", [1.0])[0]
		var mean: float = F.get("tint", {}).get("mean", 0.5)
		bm.uv1_triplanar = true
		bm.uv1_triplanar_sharpness = 4.0
		bm.uv1_scale = Vector3.ONE / max(tile, 0.01)
		# albedo_color is sRGB: 1/mean decodes to about 1/mean^2.2 in linear, the page's gain
		var g: float = 1.0 / max(mean, 0.05)
		bm.albedo_color = Color(g, g, g, bm.albedo_color.a)
		out["detail"] = out.get("detail", 0) + 1
	var stack: Array[Node] = [scene]
	while stack.size() > 0:
		var n: Node = stack.pop_back()
		var mesh: Mesh = null
		if n is MeshInstance3D:
			mesh = (n as MeshInstance3D).mesh
		elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh:
			mesh = (n as MultiMeshInstance3D).multimesh.mesh
		if mesh:
			var bmesh := bake_crease_uv2_mesh(mesh, cache) if bevel_m > 0.0 else mesh
			if bmesh != mesh:
				if n is MeshInstance3D:
					(n as MeshInstance3D).mesh = bmesh
				elif n is MultiMeshInstance3D and (n as MultiMeshInstance3D).multimesh:
					(n as MultiMeshInstance3D).multimesh.mesh = bmesh
				mesh = bmesh
			for s in mesh.get_surface_count():
				var m := mesh.surface_get_material(s)
				if m and swap.has(m):
					var nm: ShaderMaterial = swap[m]
					if n is MultiMeshInstance3D:   # an instanced primitive: three tiles it in world units (applyWorldUV)
						if not cache.has(nm):
							var w := nm.duplicate() as ShaderMaterial
							w.set_shader_parameter("world_uv", true)
							w.set_shader_parameter("flip_v", false)   # wuv_box's own v, as before (see _material)
							cache[nm] = w
						nm = cache[nm]
						out["world_uv"] = out.get("world_uv", 0) + 1
						if nm.shader == LIB and mirrored((n as MultiMeshInstance3D).multimesh):   # the culled faces would be the visible ones
							nm = twosided(nm) as ShaderMaterial
							out["mirrored"] = out.get("mirrored", 0) + 1
					if (int(mesh.surface_get_format(s)) & Mesh.ARRAY_FORMAT_TANGENT) != 0:   # M10: the mesh's own frame for the normal map
						var tkey := [nm, "tangents"]
						if not cache.has(tkey):
							var tm := nm.duplicate() as ShaderMaterial
							tm.set_shader_parameter("mesh_tangents", true)
							cache[tkey] = tm
						nm = cache[tkey]
						out["tangents"] = out.get("tangents", 0) + 1
					if bevel_m > 0.0 and (int(mesh.surface_get_format(s)) & Mesh.ARRAY_FORMAT_TEX_UV2) != 0 and nm.shader != LIB_CUTOUT:
						nm = beveled(nm, bevel_m) as ShaderMaterial
					mesh.surface_set_material(s, nm)
					out["replaced"] += 1
		for c in n.get_children():
			stack.append(c)
	return out


# VRAM compression of a loaded map (GRAPHIC-LOAD.md, recommendation 4): on by default since 2026-10-26, BC7 (BPTC) on a
# desktop GPU that has it, ASTC on mobile; KRATOR_VRAM=none keeps RGBA8 (the behaviour before), =s3tc (BC1/BC3), =bptc or
# =astc picks one. At load, not as an import preset: the maps are read at run time from an export's tex/ (webp and png
# through Image.load_*_from_buffer), never imported as resources, so a preset would not reach them. A renderer that reports
# no such format (the headless dummy) keeps RGBA8. role: albedo (sRGB), normal (two channels) or data (roughness, linear)
static func vram(img: Image, role := "albedo") -> void:
	if img.get_width() < 4 or img.get_height() < 4 or (img.get_width() % 4) != 0 or (img.get_height() % 4) != 0:
		return
	var m := vram_mode()
	if m == "none":
		return
	var mode := Image.COMPRESS_S3TC if m == "s3tc" else (Image.COMPRESS_BPTC if m == "bptc" else Image.COMPRESS_ASTC)
	var src := Image.COMPRESS_SOURCE_NORMAL if role == "normal" else (Image.COMPRESS_SOURCE_GENERIC if role == "data" else Image.COMPRESS_SOURCE_SRGB)
	img.compress(mode, src)


# the compression in force: KRATOR_VRAM when set, else none headless, else bptc on desktop and astc on mobile where the
# GPU has it, else none. Headless (2026-12-16): Godot 4.7.2's headless dummy renderer reports bptc, so every headless test
# BC7-compressed every map (~20 s of a native building test's load, for maps nothing draws), and the parallel first
# decode+compress is where the intermittent 0xC0000005 load crash sat (0ab8c87e6). A headless run that wants the
# compression (the cook test) sets KRATOR_VRAM
static func vram_mode() -> String:
	var m := OS.get_environment("KRATOR_VRAM")
	if m != "":
		return m if m in ["none", "s3tc", "bptc", "astc"] else "none"
	if DisplayServer.get_name() == "headless":
		return "none"
	if OS.has_feature("mobile"):
		return "astc" if RenderingServer.has_os_feature("astc") else "none"
	return "bptc" if RenderingServer.has_os_feature("bptc") else "none"


## THE SHARED MAPS (perf, 2026-12-14): every map loaded once a session by (path, role), for every caller. The kit packs'
## material upgrade (krator/multikit_city.gd) called _material with a fresh cache per material, so each of a pack's
## materials decoded (and in a window BC7-compressed) its maps again, and the four lake-town packs, all on kits/xanadu/tex,
## did it four times over: 123 s of the lake towns' 191 s parse, and a separate VRAM copy of each map per material.
## A texture is never written after it is made, so sharing it is safe; the mutex makes the lookup safe from the workers.
static var _tex_shared := {}
static var _tex_mx := Mutex.new()
static var _first_map_done := false   # prefetch: the process's first map made on the calling thread, alone
static var _first_mx := Mutex.new()


## the maps a batch of materials will ask for, decoded on every core at once into the shared maps (perf, 2026-12-14): a
## pack's 177 maps decoded one after another were 40 s of the lake towns' parse headless (no cook) and a long first load
## in a window. jobs: [[path, role], ...]; returns how many were made. Safe from a worker: a group started there goes in front (KWorkers.group)
static func prefetch(jobs: Array) -> int:
	var todo: Array = []
	var seen := {}
	_tex_mx.lock()
	for j_v: Variant in jobs:
		var j: Array = j_v
		var sk := str(j[0]) + "|" + str(j[1])
		if not _tex_shared.has(sk) and not seen.has(sk):
			seen[sk] = true
			todo.append(j)
	_tex_mx.unlock()
	if todo.is_empty():
		return 0
	# THE FIRST MAP ON THIS THREAD (2026-12-16, a guard): Godot 4.7.2 crashed now and then (0xC0000005, every time at the
	# same address in the engine) in a process's first group of maps decoded and BC7-compressed on every core at once: the
	# native packs' test, wr_g0_test and a decode probe, each at its first group and never in a later one. Not reproduced
	# on demand (0 in 10 fresh processes after), so not proven; the engine's first image work runs here, alone, before
	# the group fans out, in case a first-use set-up in the decoder or compressor is what races. One map, once a process
	var made := 0
	_first_mx.lock()   # a second caller meanwhile waits for it
	if not _first_map_done:
		var p0 := str(todo[0][0])
		var r0 := str(todo[0][1])
		var t0: Texture2D = KratorCook.texture_file(p0, r0)
		if t0 != null:
			t0.set_meta("_kmat_src", [p0, r0])
			_tex_mx.lock()
			if not _tex_shared.has(p0 + "|" + r0):
				_tex_shared[p0 + "|" + r0] = t0
			_tex_mx.unlock()
		_first_map_done = true
		todo = todo.slice(1)
		made = 1
	_first_mx.unlock()
	if todo.is_empty():
		return made
	var one := func(i: int) -> void:
		var p := str(todo[i][0])
		var role := str(todo[i][1])
		var t: Texture2D = KratorCook.texture_file(p, role)
		if t == null:
			return
		t.set_meta("_kmat_src", [p, role])
		_tex_mx.lock()
		if not _tex_shared.has(p + "|" + role):
			_tex_shared[p + "|" + role] = t
		_tex_mx.unlock()
	const KWorkers := preload("res://krator/kworkers.gd")
	KWorkers.join_group(KWorkers.group(one, todo.size(), -1, false, "krator maps"))
	return todo.size() + made


## the maps _material would load for a pack family F in tex_dir, as prefetch jobs
static func maps_of(F: Dictionary, tex_dir: String) -> Array:
	var files: Dictionary = F.get("files", {})
	var out: Array = []
	if files.has("map"):
		out.append([tex_dir + "/" + str(files["map"]), "albedo"])
	if int(F.get("packVersion", 1)) == 2 and files.has("nrcMap"):
		out.append([tex_dir + "/" + str(files["nrcMap"]), "data"])
	else:
		if files.has("normalMap"):
			out.append([tex_dir + "/" + str(files["normalMap"]), "normal"])
		if files.has("roughnessMap"):
			out.append([tex_dir + "/" + str(files["roughnessMap"]), "data"])
	return out


## forget the shared maps (a test or a tool that loads many worlds in one process)
static func clear_shared_maps() -> void:
	_tex_mx.lock()
	_tex_shared.clear()
	_tex_mx.unlock()


static func _tex(path: String, cache: Dictionary, role := "albedo") -> Texture2D:
	if cache.has(path):
		return cache[path]
	var sk := path + "|" + role
	_tex_mx.lock()
	var t: Texture2D = _tex_shared.get(sk)
	_tex_mx.unlock()
	if t == null:
		t = KratorCook.texture_file(path, role)   # decoded, mipmapped and compressed once (krator/cook.gd)
		if t != null:
			t.set_meta("_kmat_src", [path, role])
		_tex_mx.lock()
		if _tex_shared.has(sk):
			t = _tex_shared[sk]   # another thread made it first: keep one copy
		elif t != null:
			_tex_shared[sk] = t
		_tex_mx.unlock()
	cache[path] = t
	return t


# flip_v: three loads a library map with flipY (core/export/09-core-export-adapters.js says so for the world exports, and
# world_import.gd turns it into flip_v), so its v = 1 is the image's top and glTF carries three's UVs as they are. Without
# the flip every pack map with an up (a banner, a sign, a face frieze, roof tiles' lap) drew upside down. UVs kit_pack
# synthesized in metres (extras uvMetres: v = -y, already the image's top up) and the instanced world-box UVs keep it off
static func _material(F: Dictionary, old: Material, tex_dir: String, cache: Dictionary, double_sided: bool, flip_v := false) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = variant(double_sided)   # glTF carries three's side per material; a pack family has no alpha test
	sm.set_shader_parameter("flip_v", flip_v)
	var files: Dictionary = F.get("files", {})
	if files.has("map"):
		sm.set_shader_parameter("albedo_tex", _tex(tex_dir + "/" + files["map"], cache))
	if int(F.get("packVersion", 1)) == 2 and files.has("nrcMap"):
		sm.set_shader_parameter("use_nrc", true)
		sm.set_shader_parameter("nrc_tex", _tex(tex_dir + "/" + files["nrcMap"], cache, "data"))
		sm.set_shader_parameter("normal_enc", 1 if str(F.get("normalEncoding", "xy6")) == "oct8" else 0)
		sm.set_shader_parameter("pom_depth", float(F.get("pomDepth", 0.0)))
		var mv: Array = F.get("mipVariance", [])
		if mv.size() >= 8:
			sm.set_shader_parameter("mip_var_lo", Vector4(float(mv[0]), float(mv[1]), float(mv[2]), float(mv[3])))
			sm.set_shader_parameter("mip_var_hi", Vector4(float(mv[4]), float(mv[5]), float(mv[6]), float(mv[7])))
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("has_rough", true)
	else:
		sm.set_shader_parameter("use_nrc", false)
		sm.set_shader_parameter("has_normal", files.has("normalMap"))
		if files.has("normalMap"):
			sm.set_shader_parameter("normal_tex", _tex(tex_dir + "/" + files["normalMap"], cache, "normal"))
		sm.set_shader_parameter("has_rough", files.has("roughnessMap"))
		if files.has("roughnessMap"):
			sm.set_shader_parameter("rough_tex", _tex(tex_dir + "/" + files["roughnessMap"], cache, "data"))
	sm.set_shader_parameter("normal_scale", float(F.get("normalScale", 1.0)))
	sm.set_shader_parameter("weather_k", KratorWeather.amounts(F.get("lib")))   # the weathering stack's amounts, by class
	var d_sc = F.get("scale", [2.0, 2.0])
	KratorDetail.set_on(sm, KratorWeather.class_of(F.get("lib")) if files.has("map") else "", Vector2(float(d_sc[0]), float(d_sc[1])))
	sm.set_shader_parameter("metal", float(F.get("metal", 0.0)))
	sm.set_shader_parameter("specular_k", float(F.get("specular", 0.5)))
	var sc = F.get("scale", [2.0, 2.0])   # metres per tile
	sm.set_shader_parameter("tile_m", Vector2(float(sc[0]), float(sc[1])))
	var b = F.get("breakup")
	if b is Dictionary:
		sm.set_shader_parameter("bu_mix", float(b.get("mix", 0.0)))
		sm.set_shader_parameter("bu_macro", float(b.get("macro", 0.0)))
		sm.set_shader_parameter("bu_cell", float(b.get("cell", 8.0)))
	if old is BaseMaterial3D:   # the glTF texture transform (KHR_texture_transform) the importer put on the old material
		sm.set_shader_parameter("uv_scale", (old as BaseMaterial3D).uv1_scale)
		sm.set_shader_parameter("uv_offset", (old as BaseMaterial3D).uv1_offset)
	sm.set_meta("krator", {"lib": F.get("lib"), "double_sided": double_sided, "pack_version": int(F.get("packVersion", 1))})
	return sm

