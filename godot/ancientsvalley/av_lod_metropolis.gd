extends RefCounted
## ANCIENT'S VALLEY MULTI-TIER METROPOLIS LOD (`T0` / `T1 KSHELL` / `T1b Rubble` / `T2 Far` / `T3 Horizon`),
## MATERIAL-MERGED PROTOTYPE BAKER, CYCLOPEAN ANCIENT ENGINES, TRANSIT VIADUCTS, YARDS RAIL/ROUNDHOUSE &
## SOLERI TERRACES AQUEDUCT / HEX HONEYCOMBS (`godot/ancientsvalley/av_lod_metropolis.gd`).
##
## Preserves all 10 `LOD-WRITEUP.md` working invariants while cutting WebGL's `900-1,185` draw calls down to `< 240`
## and eliminating per-frame CPU `MultiMesh` buffer rewrites (`< 0.10 ms` per-frame CPU cost):
##   - **T0 (`0 .. nearR`)**: Material-merged 3D ruined architecture (`metropolis.glb` + `ancients.glb`) across all 7
##     ruin states (`intact, gutted, crown, broken, stump, skeleton, fallen`), chunked into `900 m` spatial quadrants.
##     Only quadrants within `340 m` of the camera cast directional shadows (`SHADOW_CASTING_SETTING_OFF` beyond!).
##   - **T1 (`0.85 * nearR .. 3,200 m`)**: Low-poly fluted architectural relief shells (`av_kshell.gdshader` `tier_mode = 1`)
##     clipped at exact `RUIN_CUT[state]` (`0` height jump at `T0 <-> T1`!), `skeleton` & `fallen` strictly excluded,
##     `SHADOW_CASTING_SETTING_OFF`, complementary IGN dither + aerial `above` override on GPU!
##   - **T1b (`0 .. 1,000 m` near / `1,000 .. 3,200 m` far)**: Un-leaned ground rubble heaps around ruined shafts.
##   - **T2 (`3,120 m+`) & T3 (`1,500 .. 3,350 m` south on `terraces`)**: Far skyline silhouettes (`fallen` squashed to `16 m`).

const KRand := preload("res://tests/rand/krand.gd")
const OrganicLoft := preload("res://krator/organic_loft.gd")
const KitPbrHydrator := preload("res://krator/kit_pbr_hydrator.gd")
const AV_KSHELL_SHADER := preload("res://shaders/av_kshell.gdshader")

const AV_NEAR_BASE := 600.0
const AV_FAR_SHELL := 3200.0
const QUADRANT_M := 900.0
const STILLED_CORE := Vector2(0.0, 420.0)
const STILLED_CORE_R := 220.0
const STILLED_HOLD_R := 2400.0

const TOWER_FAMILIES: Array[String] = [
	"spindle", "ledger", "organ", "wedge", "yoke", "reed", "telescope", "stalk",
	"swell", "terrace", "cupola", "crescent", "terrarium", "arcades", "pods", "spiral",
]

const INDUSTRIAL_HALLS: Array[String] = [
	"well", "tankyard", "spheres", "datacenter", "coolers", "gantry",
	"stacks", "rig", "foundry", "furnace", "robotics", "works",
]

const FARM_FAMILIES: Array[String] = [
	"pod", "vault", "stack", "hall", "market", "watertower", "aqueduct", "pumphouse",
]

const AV_NEARK: Dictionary = {
	"pods": 2.0, "stalk": 2.0,
	"organ": 1.8,
	"reed": 1.6, "arcades": 1.6, "spiral": 1.6, "telescope": 1.6,
	"terrarium": 1.5,
	"yoke": 1.4,
	"cupola": 1.3, "swell": 1.3,
	"wedge": 1.2, "crescent": 1.2, "terrace": 1.15,
	"spindle": 1.0, "ledger": 1.0,
}

const RUIN_CUT: Dictionary = {
	"intact": 1.00,
	"gutted": 0.96,
	"crown": 0.78,
	"broken": 0.56,
	"stump": 0.28,
	"skeleton": 0.92,
	"fallen": 0.74,
}


static func hash2(a: int, b: int, salt: int) -> float:
	return float(KRand._hash3(salt, a, b, 0)) * KRand.INV


static func elapsed_at_stilled(x: float, z: float) -> float:
	var r := Vector2(x, z).distance_to(STILLED_CORE)
	if r <= STILLED_CORE_R:
		return 0.0
	return clampf((r - STILLED_CORE_R) / (STILLED_HOLD_R - STILLED_CORE_R), 0.0, 1.0)


static func near_r_for_family(fam: String) -> float:
	return AV_NEAR_BASE * float(AV_NEARK.get(fam, 1.0))


static func can_shell_state(state: String) -> bool:
	return state != "skeleton" and state != "fallen"


static func build_tier_shader_materials(tex_cache: Dictionary, repo: String) -> Dictionary:
	## Builds deduplicated `ShaderMaterial`s for T0 (`tier_mode=0`), T1 (`tier_mode=1`), and T2/T3 (`tier_mode=2`).
	var c_dir := repo + "/core/materials/library/concrete.ancient"
	var m_dir := repo + "/core/materials/library/metal.rust.heavy"
	var c_alb: Texture2D = KitPbrHydrator.load_tex_cached(c_dir + "/albedo.jpg", tex_cache)
	var c_nrm: Texture2D = KitPbrHydrator.load_tex_cached(c_dir + "/normal.jpg", tex_cache)
	var c_rgh: Texture2D = KitPbrHydrator.load_tex_cached(c_dir + "/roughness.png", tex_cache)
	var m_alb: Texture2D = KitPbrHydrator.load_tex_cached(m_dir + "/albedo.jpg", tex_cache)
	var m_nrm: Texture2D = KitPbrHydrator.load_tex_cached(m_dir + "/normal.jpg", tex_cache)
	var m_rgh: Texture2D = KitPbrHydrator.load_tex_cached(m_dir + "/roughness.png", tex_cache)

	var out: Dictionary = {}
	for t_mode: int in [0, 1, 2]:
		for s_role: int in [0, 1, 2]:
			if t_mode >= 1 and s_role > 0:
				continue
			var sm := ShaderMaterial.new()
			sm.shader = AV_KSHELL_SHADER
			sm.set_shader_parameter("tier_mode", t_mode)
			sm.set_shader_parameter("surface_role", s_role)
			if c_alb != null:
				sm.set_shader_parameter("concrete_alb", c_alb)
			if c_nrm != null:
				sm.set_shader_parameter("concrete_nrm", c_nrm)
			if c_rgh != null:
				sm.set_shader_parameter("concrete_rgh", c_rgh)
			if m_alb != null:
				sm.set_shader_parameter("metal_alb", m_alb)
			if m_nrm != null:
				sm.set_shader_parameter("metal_nrm", m_nrm)
			if m_rgh != null:
				sm.set_shader_parameter("metal_rgh", m_rgh)
			out["t%d_r%d" % [t_mode, s_role]] = sm
	return out


static func bake_metropolis_lod_library(
	metro_protos: Dictionary,
	ancients_protos: Dictionary,
	tier_mats: Dictionary
) -> Dictionary:
	## Flattens every `metropolis.glb` & `ancients.glb` prototype once at boot into:
	##   - `t0`: `{ "<fam>:<state>": ArrayMesh }` (material-merged 2-3 surfaces max, base at `y = 0`)
	##   - `t1`: `{ "<fam>:<state>": ArrayMesh }` (fluted 32-tri relief shell clipped at exact `RUIN_CUT[state]`)
	##   - `t2`: `{ "<fam>:<state>": ArrayMesh }` (16-tri far silhouette prism; `fallen` squashed to `16 m`)
	##   - `dims`: `{ "<fam>": Vector3(hb_x, full_h, hb_z) }`
	var lib: Dictionary = {"t0": {}, "t1": {}, "t2": {}, "dims": {}}
	var all_sources: Array[Array] = []
	for f: String in TOWER_FAMILIES:
		all_sources.append([f, metro_protos.get(f + "#0", null), true])
	for f: String in FARM_FAMILIES:
		all_sources.append([f, metro_protos.get(f + "#0", null), false])
	for f: String in INDUSTRIAL_HALLS:
		all_sources.append([f, ancients_protos.get(f + "#0", null), false])

	for entry: Array in all_sources:
		var fam: String = str(entry[0])
		var src_node: Node3D = entry[1] as Node3D
		var is_tower: bool = bool(entry[2])
		var raw_tris := _extract_proto_triangles(src_node, fam)
		var dims: Vector3 = raw_tris["dims"]
		lib["dims"][fam] = dims

		var states: Array = (
			["intact", "gutted", "crown", "broken", "stump", "skeleton", "fallen"]
			if is_tower else ["intact", "gutted", "broken"]
		)
		for st_nm: String in states:
			var key := fam + ":" + st_nm
			var cut_k := float(RUIN_CUT.get(st_nm, 1.0))
			var cut_h := maxf(4.0, dims.y * cut_k)
			lib["t0"][key] = _build_t0_ruin_mesh(raw_tris, dims, st_nm, cut_h, tier_mats)
			if can_shell_state(st_nm):
				lib["t1"][key] = _build_t1_shell_mesh(fam, dims, cut_h, tier_mats["t1_r0"])
			var t2_h := minf(16.0, cut_h * 0.35) if st_nm == "fallen" else cut_h
			var t2_w := dims.x * (1.85 if st_nm == "fallen" else 1.0)
			lib["t2"][key] = _build_t2_far_mesh(Vector3(t2_w, t2_h, dims.z), tier_mats["t2_r0"])

	lib["t1_unit_round"] = _build_t1_shell_mesh("spindle", Vector3(1.0, 1.0, 1.0), 1.0, tier_mats["t1_r0"])
	lib["t1_unit_box"] = _build_t1_shell_mesh("ledger", Vector3(1.0, 1.0, 1.0), 1.0, tier_mats["t1_r0"])
	lib["rubble_near"] = _build_rubble_heap_mesh(true, tier_mats["t0_r0"], tier_mats["t0_r1"])
	lib["rubble_far"] = _build_rubble_heap_mesh(false, tier_mats["t1_r0"], null)
	lib["far_prism"] = _build_t2_far_mesh(Vector3(1.0, 1.0, 1.0), tier_mats["t2_r0"])
	return lib


static func _extract_proto_triangles(src: Node3D, fam: String) -> Dictionary:
	# Extracts world-baked vertices/normals grouped into 3 roles: 0=concrete, 1=metal, 2=glass.
	var buckets: Array = [[], [], []] # Each holds PackedVector3Array pairs [v0, n0, v1, n1, v2, n2...]
	var b_v: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	var b_n: Array[PackedVector3Array] = [PackedVector3Array(), PackedVector3Array(), PackedVector3Array()]
	var min_p := Vector3(1e9, 1e9, 1e9)
	var max_p := Vector3(-1e9, -1e9, -1e9)

	if src != null:
		var stack: Array[Node] = [src]
		while not stack.is_empty():
			var cur: Node = stack.pop_back()
			if cur is MeshInstance3D:
				var mi := cur as MeshInstance3D
				if mi.mesh != null:
					var xf := Transform3D.IDENTITY
					var w: Node = mi
					while w != null and w != src and w is Node3D:
						xf = (w as Node3D).transform * xf
						w = w.get_parent()
					var bas_n := xf.basis.inverse().transposed()
					for s_i: int in range(mi.mesh.get_surface_count()):
						var role := 0
						var mat := mi.get_surface_override_material(s_i)
						if mat == null:
							mat = mi.mesh.surface_get_material(s_i)
						if mat is StandardMaterial3D:
							var sm := mat as StandardMaterial3D
							if sm.metallic >= 0.25:
								role = 1
							elif sm.roughness <= 0.62 or sm.albedo_color.b > sm.albedo_color.r + 0.08:
								role = 2
						var arr := mi.mesh.surface_get_arrays(s_i)
						if arr.size() <= Mesh.ARRAY_VERTEX:
							continue
						var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
						if verts.is_empty():
							continue
						var nrms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if (arr.size() > Mesh.ARRAY_NORMAL and arr[Mesh.ARRAY_NORMAL] is PackedVector3Array) else PackedVector3Array()
						var idxs: PackedInt32Array = arr[Mesh.ARRAY_INDEX] if (arr.size() > Mesh.ARRAY_INDEX and arr[Mesh.ARRAY_INDEX] is PackedInt32Array) else PackedInt32Array()
						var use_idx := not idxs.is_empty()
						var tri_cnt := (idxs.size() if use_idx else verts.size()) / 3
						for ti: int in range(tri_cnt):
							var i0 := idxs[ti * 3] if use_idx else (ti * 3)
							var i1 := idxs[ti * 3 + 1] if use_idx else (ti * 3 + 1)
							var i2 := idxs[ti * 3 + 2] if use_idx else (ti * 3 + 2)
							var p0 := xf * verts[i0]
							var p1 := xf * verts[i1]
							var p2 := xf * verts[i2]
							min_p = min_p.min(p0).min(p1).min(p2)
							max_p = max_p.max(p0).max(p1).max(p2)
							var fn := (p1 - p0).cross(p2 - p0)
							if fn.length_squared() < 1e-9:
								continue
							fn = fn.normalized()
							var n0 := (bas_n * nrms[i0]).normalized() if i0 < nrms.size() and nrms[i0].length_squared() > 1e-5 else fn
							var n1 := (bas_n * nrms[i1]).normalized() if i1 < nrms.size() and nrms[i1].length_squared() > 1e-5 else fn
							var n2 := (bas_n * nrms[i2]).normalized() if i2 < nrms.size() and nrms[i2].length_squared() > 1e-5 else fn
							b_v[role].append(p0); b_v[role].append(p1); b_v[role].append(p2)
							b_n[role].append(n0); b_n[role].append(n1); b_n[role].append(n2)
			for ch: Node in cur.get_children():
				stack.append(ch)

	if min_p.x > max_p.x:
		min_p = Vector3(-16.0, 0.0, -16.0)
		max_p = Vector3(16.0, 96.0, 16.0)

	# Recenter XZ and seat base cleanly at `y = 0.0`
	var cx := 0.5 * (min_p.x + max_p.x)
	var cz := 0.5 * (min_p.z + max_p.z)
	var shift := Vector3(-cx, -min_p.y, -cz)
	for r_i: int in range(3):
		var pv := b_v[r_i]
		for vi: int in range(pv.size()):
			pv[vi] = pv[vi] + shift

	var hb_x := maxf(4.0, 0.5 * (max_p.x - min_p.x))
	var hb_z := maxf(4.0, 0.5 * (max_p.z - min_p.z))
	var full_h := maxf(8.0, max_p.y - min_p.y)
	buckets[0] = [b_v[0], b_n[0]]
	buckets[1] = [b_v[1], b_n[1]]
	buckets[2] = [b_v[2], b_n[2]]
	return {"buckets": buckets, "dims": Vector3(hb_x, full_h, hb_z), "fam": fam}


static func _build_t0_ruin_mesh(
	raw_tris: Dictionary,
	dims: Vector3,
	state: String,
	cut_h: float,
	tier_mats: Dictionary
) -> ArrayMesh:
	var out_mesh := ArrayMesh.new()
	if state == "skeleton":
		# Open structural pier & floor-spandrel steel/concrete skeleton frame (`aBand = -1`, excluded from solid T1 shells!)
		var st_sk := SurfaceTool.new()
		st_sk.begin(Mesh.PRIMITIVE_TRIANGLES)
		var hx := dims.x * 0.86
		var hz := dims.z * 0.86
		var cols: Array[Vector2] = [
			Vector2(-hx, -hz), Vector2(0.0, -hz), Vector2(hx, -hz),
			Vector2(-hx, 0.0), Vector2(0.0, 0.0), Vector2(hx, 0.0),
			Vector2(-hx, hz), Vector2(0.0, hz), Vector2(hx, hz),
		]
		var col_w := clampf(minf(hx, hz) * 0.14, 0.65, 2.2)
		for cp: Vector2 in cols:
			var ch := cut_h * (0.82 + 0.18 * absf(sin(cp.x * 0.37 + cp.y * 0.23)))
			_append_box(st_sk, Vector3(cp.x, ch * 0.5, cp.y), Vector3(col_w, ch * 0.5, col_w))
		var n_decks := maxi(3, int(cut_h / 14.0))
		for di: int in range(1, n_decks + 1):
			var dy := float(di) / float(n_decks) * cut_h * 0.94
			_append_box(st_sk, Vector3(0.0, dy, -hz), Vector3(hx, 0.48, col_w * 0.9))
			_append_box(st_sk, Vector3(0.0, dy, hz), Vector3(hx, 0.48, col_w * 0.9))
			_append_box(st_sk, Vector3(-hx, dy, 0.0), Vector3(col_w * 0.9, 0.48, hz))
			_append_box(st_sk, Vector3(hx, dy, 0.0), Vector3(col_w * 0.9, 0.48, hz))
		st_sk.commit(out_mesh)
		if out_mesh.get_surface_count() > 0:
			out_mesh.surface_set_material(0, tier_mats["t0_r1"])
		return out_mesh

	var is_fallen := (state == "fallen")
	var diag_slope := 0.24 if state == "broken" else (0.12 if state in ["crown", "stump"] else 0.0)
	var buckets: Array = raw_tris["buckets"]

	for role: int in range(3):
		if state in ["stump", "broken", "fallen"] and role == 2:
			# Shattered lower stumps & toppled hulls have blown-out dark window bays rather than intact glass
			continue
		var pair: Array = buckets[role]
		var pv: PackedVector3Array = pair[0]
		var pn: PackedVector3Array = pair[1]
		if pv.is_empty():
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var added := 0
		var tri_n := pv.size() / 3
		for ti: int in range(tri_n):
			var p0 := pv[ti * 3]
			var p1 := pv[ti * 3 + 1]
			var p2 := pv[ti * 3 + 2]
			var plane_y := cut_h + diag_slope * ((p0.x + p1.x + p2.x) * 0.3333)
			if p0.y > plane_y and p1.y > plane_y and p2.y > plane_y:
				continue
			p0.y = minf(p0.y, plane_y)
			p1.y = minf(p1.y, plane_y)
			p2.y = minf(p2.y, plane_y)
			var n0 := pn[ti * 3]
			var n1 := pn[ti * 3 + 1]
			var n2 := pn[ti * 3 + 2]
			if is_fallen:
				# Topple shaft onto its side (`+Y -> +X`, partially embedded in street rubble!)
				p0 = Vector3(p0.y * 0.85, maxf(-0.4, p0.x + dims.x * 0.52), p0.z)
				p1 = Vector3(p1.y * 0.85, maxf(-0.4, p1.x + dims.x * 0.52), p1.z)
				p2 = Vector3(p2.y * 0.85, maxf(-0.4, p2.x + dims.x * 0.52), p2.z)
				var fn := (p1 - p0).cross(p2 - p0)
				if fn.length_squared() < 1e-8:
					continue
				n0 = fn.normalized(); n1 = n0; n2 = n0
			elif (p1 - p0).cross(p2 - p0).length_squared() < 1e-8:
				continue
			st.set_normal(n0); st.set_uv(Vector2(p0.x + p0.z, p0.y) * 0.25); st.set_color(Color.WHITE); st.add_vertex(p0)
			st.set_normal(n1); st.set_uv(Vector2(p1.x + p1.z, p1.y) * 0.25); st.set_color(Color.WHITE); st.add_vertex(p1)
			st.set_normal(n2); st.set_uv(Vector2(p2.x + p2.z, p2.y) * 0.25); st.set_color(Color.WHITE); st.add_vertex(p2)
			added += 1

		# Add exposed rebar & shattered crown teeth on broken/crown/stump concrete/metal passes
		if not is_fallen and state in ["crown", "broken", "stump"] and role == 1:
			for ri: int in range(8):
				var ang := float(ri) * TAU / 8.0 + 0.3
				var rx := cos(ang) * dims.x * 0.58
				var rz := sin(ang) * dims.z * 0.58
				var bar_h := 2.4 + 2.2 * absf(sin(float(ri) * 2.1))
				_append_box(st, Vector3(rx, cut_h + bar_h * 0.4, rz), Vector3(0.18, bar_h * 0.5, 0.18))
				added += 12

		if added > 0:
			var surf_idx := out_mesh.get_surface_count()
			st.commit(out_mesh)
			if out_mesh.get_surface_count() > surf_idx:
				out_mesh.surface_set_material(surf_idx, tier_mats["t0_r%d" % role])

	if out_mesh.get_surface_count() == 0:
		var st_fb := SurfaceTool.new()
		st_fb.begin(Mesh.PRIMITIVE_TRIANGLES)
		_append_box(st_fb, Vector3(0.0, cut_h * 0.5, 0.0), Vector3(dims.x * 0.82, cut_h * 0.5, dims.z * 0.82))
		st_fb.commit(out_mesh)
		out_mesh.surface_set_material(0, tier_mats["t0_r0"])
	return out_mesh


static func _build_t1_shell_mesh(fam: String, dims: Vector3, cut_h: float, mat: Material) -> ArrayMesh:
	## Low-poly (`28-44` tri) stepped/fluted relief shell matching `fam`'s podium/shaft/crown silhouette and exact `cut_h`!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var is_round := fam in ["spindle", "telescope", "cupola", "terrarium", "stalk", "spiral", "pod", "spheres", "coolers"]
	if is_round:
		var segs := 10
		var h0 := minf(cut_h, dims.y * 0.22)
		var h1 := cut_h
		var r0 := maxf(dims.x, dims.z) * 0.94
		var r1 := r0 * (0.64 if fam in ["spindle", "telescope", "stalk"] else 0.84)
		_append_frustum_oct(st, 0.0, h0, r0, r0 * 0.90, segs)
		if h1 > h0 + 0.5:
			_append_frustum_oct(st, h0, h1, r0 * 0.90, r1, segs)
	else:
		var pod_h := cut_h * 0.22
		_append_box(st, Vector3(0.0, pod_h * 0.5, 0.0), Vector3(dims.x * 0.94, pod_h * 0.5, dims.z * 0.94))
		if cut_h > pod_h + 1.0:
			var sh_h := cut_h - pod_h
			var taper := 0.78 if fam in ["wedge", "reed", "terrace"] else 0.86
			_append_box(st, Vector3(0.0, pod_h + sh_h * 0.5, 0.0), Vector3(dims.x * taper, sh_h * 0.5, dims.z * taper))
	var m := st.commit()
	if m.get_surface_count() > 0:
		m.surface_set_material(0, mat)
	return m


static func _build_t2_far_mesh(dims: Vector3, mat: Material) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_frustum_oct(st, 0.0, dims.y, maxf(dims.x, dims.z) * 0.86, maxf(dims.x, dims.z) * 0.72, 6)
	var m := st.commit()
	if m.get_surface_count() > 0:
		m.surface_set_material(0, mat)
	return m


static func _build_rubble_heap_mesh(detailed: bool, conc_mat: Material, rebar_mat: Material) -> ArrayMesh:
	var st_c := SurfaceTool.new()
	st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Chamfered low-angle concrete rubble mound + tilted broken slab plates (un-leaned on ground!)
	_append_frustum_oct(st_c, -0.45, 2.4, 9.5, 4.2, 9 if detailed else 6)
	if detailed:
		_append_box_rot(st_c, Vector3(2.8, 1.35, -1.6), Vector3(2.6, 0.38, 1.9), Vector3(0.28, 0.5, -0.22))
		_append_box_rot(st_c, Vector3(-3.1, 1.15, 2.1), Vector3(2.2, 0.35, 1.7), Vector3(-0.24, 1.2, 0.31))
		_append_box_rot(st_c, Vector3(0.4, 2.25, 1.4), Vector3(1.8, 0.32, 1.5), Vector3(0.38, -0.7, 0.18))
	var m := st_c.commit()
	if m.get_surface_count() > 0 and conc_mat != null:
		m.surface_set_material(0, conc_mat)
	if detailed and rebar_mat != null:
		var st_r := SurfaceTool.new()
		st_r.begin(Mesh.PRIMITIVE_TRIANGLES)
		for bi: int in range(5):
			var ba := float(bi) * 1.256
			_append_box_rot(
				st_r,
				Vector3(cos(ba) * 2.4, 2.2, sin(ba) * 2.4),
				Vector3(0.09, 1.45, 0.09),
				Vector3(0.35 * sin(ba), ba, 0.32 * cos(ba))
			)
		var s_idx := m.get_surface_count()
		st_r.commit(m)
		if m.get_surface_count() > s_idx:
			m.surface_set_material(s_idx, rebar_mat)
	return m


static func _append_box(st: SurfaceTool, c: Vector3, h: Vector3) -> void:
	_append_box_rot(st, c, h, Vector3.ZERO)


static func _append_box_rot(st: SurfaceTool, c: Vector3, h: Vector3, euler: Vector3) -> void:
	var b := Basis.from_euler(euler) if euler.length_squared() > 1e-6 else Basis.IDENTITY
	var p: Array[Vector3] = [
		c + b * Vector3(-h.x, -h.y, -h.z),
		c + b * Vector3(h.x, -h.y, -h.z),
		c + b * Vector3(h.x, h.y, -h.z),
		c + b * Vector3(-h.x, h.y, -h.z),
		c + b * Vector3(-h.x, -h.y, h.z),
		c + b * Vector3(h.x, -h.y, h.z),
		c + b * Vector3(h.x, h.y, h.z),
		c + b * Vector3(-h.x, h.y, h.z),
	]
	var quads: Array[Array] = [
		[0, 1, 2, 3, b * Vector3(0, 0, -1)],
		[5, 4, 7, 6, b * Vector3(0, 0, 1)],
		[4, 0, 3, 7, b * Vector3(-1, 0, 0)],
		[1, 5, 6, 2, b * Vector3(1, 0, 0)],
		[3, 2, 6, 7, b * Vector3(0, 1, 0)],
		[4, 5, 1, 0, b * Vector3(0, -1, 0)],
	]
	for q: Array in quads:
		var n: Vector3 = (q[4] as Vector3).normalized()
		var v0: Vector3 = p[int(q[0])]
		var v1: Vector3 = p[int(q[1])]
		var v2: Vector3 = p[int(q[2])]
		var v3: Vector3 = p[int(q[3])]
		for vp_i: Vector3 in [v0, v2, v1, v0, v3, v2]:
			st.set_normal(n)
			st.set_uv(Vector2(vp_i.x + vp_i.z, vp_i.y) * 0.25)
			st.set_color(Color.WHITE)
			st.add_vertex(vp_i)


static func _append_frustum_oct(st: SurfaceTool, y0: float, y1: float, r0: float, r1: float, segs: int) -> void:
	for i: int in range(segs):
		var a0 := float(i) / float(segs) * TAU
		var a1 := float(i + 1) / float(segs) * TAU
		var c0 := cos(a0); var s0 := sin(a0)
		var c1 := cos(a1); var s1 := sin(a1)
		var b0 := Vector3(c0 * r0, y0, s0 * r0)
		var b1 := Vector3(c1 * r0, y0, s1 * r0)
		var t1 := Vector3(c1 * r1, y1, s1 * r1)
		var t0 := Vector3(c0 * r1, y1, s0 * r1)
		var n := ((b1 - b0).cross(t0 - b0)).normalized()
		if n.dot(Vector3(c0 + c1, 0.0, s0 + s1)) < 0.0:
			n = -n
		for vp_s: Vector3 in [b0, t1, b1, b0, t0, t1]:
			st.set_normal(n)
			st.set_uv(Vector2(vp_s.x + vp_s.z, vp_s.y) * 0.25)
			st.set_color(Color.WHITE)
			st.add_vertex(vp_s)
		var tc := Vector3(0.0, y1, 0.0)
		for vp_c: Vector3 in [tc, t1, t0]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(vp_c.x, vp_c.z) * 0.25)
			st.set_color(Color.WHITE)
			st.add_vertex(vp_c)


static func build_station_metropolis(
	root: Node3D,
	station_id: String,
	sampler: RefCounted,
	lod_lib: Dictionary,
	transit_protos: Dictionary,
	pylon_protos: Dictionary,
	vehicle_protos: Dictionary,
	mats: Dictionary
) -> Dictionary:
	## Plans and instantiates the multi-tier T0 / T1 / T1b / T2 / T3 metropolis, Ancient Engines,
	## transit viaducts, `yards` rail bench & roundhouse/turntable, `terraces` aqueduct & hex honeycombs,
	## and MultiMesh street vehicle wrecks.
	var city_root := Node3D.new()
	city_root.name = "AvMultiTierMetropolis"
	root.add_child(city_root)

	var records: Array[Dictionary] = []
	var rooftop_perches: Array[Dictionary] = []
	var facade_anchors: Array[Dictionary] = []
	var hex_pod_centers: Array[Vector3] = []
	var shadow_quadrants: Array[Dictionary] = []

	if station_id == "overlook":
		_plan_overlook_city(sampler, lod_lib, records)
	elif station_id == "stilled":
		_plan_stilled_city(sampler, lod_lib, records)
	elif station_id == "yards":
		_plan_yards_city(sampler, lod_lib, records)
	else:
		_plan_terraces_farm(sampler, lod_lib, records, hex_pod_centers)

	# Bucket records into `900 m` spatial quadrants per `(tier, mesh_key)` so frustum culling works in hardware!
	var t0_quads: Dictionary = {}
	var t1_quads: Dictionary = {}
	var t2_quads: Dictionary = {}
	var rubble_near_xf: Array[Transform3D] = []
	var rubble_far_xf: Array[Transform3D] = []

	var dims_map: Dictionary = lod_lib["dims"]
	var t0_map: Dictionary = lod_lib["t0"]
	var t1_map: Dictionary = lod_lib["t1"]
	var t2_map: Dictionary = lod_lib["t2"]

	var n_t0 := 0
	var n_t1 := 0
	var n_t2 := 0

	for rec: Dictionary in records:
		var fam: String = str(rec["family"])
		var state: String = str(rec["state"])
		var mkey := fam + ":" + state
		if not t0_map.has(mkey):
			continue
		var tx := float(rec["x"])
		var ty := float(rec["y"])
		var tz := float(rec["z"])
		var yaw := float(rec["yaw"])
		var tilt := float(rec["tilt"])
		var tilt_dir := float(rec["tilt_dir"])
		var sc_xz := float(rec.get("scale_xz", 1.0))
		var sc_y := float(rec.get("scale_y", 1.0))
		var weather_k := float(rec["weather_k"])
		var rust_seed := float(rec["rust_seed"])
		var near_r := float(rec["near_r"])
		var can_sh := can_shell_state(state)

		var raw_d: Vector3 = dims_map.get(fam, Vector3(16.0, 80.0, 16.0))
		var cut_h := maxf(4.0, raw_d.y * float(RUIN_CUT.get(state, 1.0)) * sc_y)
		var hb_w := maxf(raw_d.x, raw_d.z) * sc_xz
		var hb_packed := hb_w if can_sh else (hb_w + 1000.0)

		# Tower lean (`-yaw` convention); ground rubble stays strictly un-leaned!
		var b_rot := Basis(Vector3.UP, -yaw)
		if tilt > 0.001 and state != "intact":
			var axis := Vector3(cos(tilt_dir), 0.0, sin(tilt_dir)).normalized()
			b_rot = Basis(axis, tilt) * b_rot
		var xf_tower := Transform3D(b_rot.scaled(Vector3(sc_xz, sc_y, sc_xz)), Vector3(tx, ty - 0.65, tz))
		var cust := Color(near_r, cut_h, hb_packed, rust_seed)
		var tint: Color = rec["tint"]
		var col_inst := Color(tint.r, tint.g, tint.b, weather_k)

		var quad4 := "%s%s" % [("N" if tz < 0.0 else "S"), ("W" if tx < 0.0 else "E")]
		var dist_origin := Vector2(tx, tz).length()
		var is_near_core := (absf(tx) <= 440.0 and absf(tz) <= 440.0)
		var keep_t0 := (absf(tx) <= 1380.0 and absf(tz) <= 1380.0) if can_sh else (absf(tx) <= 1560.0 and absf(tz) <= 1560.0)
		if keep_t0:
			var q0_tag := "CORE" if is_near_core else quad4
			var k0 := q0_tag + "|" + mkey
			if not t0_quads.has(k0):
				t0_quads[k0] = {"mkey": mkey, "items": []}
			(t0_quads[k0]["items"] as Array).append([xf_tower, cust, col_inst, cut_h, hb_w])
			n_t0 += 1

		if can_sh:
			var is_round_sh := fam in ["spindle", "telescope", "cupola", "terrarium", "stalk", "spiral", "pod", "spheres", "coolers"]
			var sh_kind := "round" if is_round_sh else "box"
			var xf_sh := Transform3D(b_rot.scaled(Vector3(raw_d.x * sc_xz, cut_h, raw_d.z * sc_xz)), Vector3(tx, ty - 0.65, tz))
			var k1 := quad4 + "|" + sh_kind
			if not t1_quads.has(k1):
				t1_quads[k1] = {"sh_kind": sh_kind, "items": []}
			(t1_quads[k1]["items"] as Array).append([xf_sh, cust, col_inst, cut_h, hb_w])
			n_t1 += 1

		if dist_origin >= 2650.0 or (not can_sh and (absf(tx) > 1560.0 or absf(tz) > 1560.0)):
			var t2_h := minf(16.0, cut_h * 0.35) if state == "fallen" else cut_h
			var t2_w := raw_d.x * (1.85 if state == "fallen" else 1.0) * sc_xz
			var xf_t2 := Transform3D(Basis(Vector3.UP, -yaw).scaled(Vector3(t2_w, t2_h, raw_d.z * sc_xz)), Vector3(tx, ty - 0.65, tz))
			if not t2_quads.has(quad4):
				t2_quads[quad4] = {"items": []}
			(t2_quads[quad4]["items"] as Array).append([xf_t2, cust, col_inst, t2_h, hb_w])
			n_t2 += 1

		# T1b Un-Leaned Rubble Heaps (`0` inside Stilled Held Core or intact towers!)
		if state != "intact" and weather_k > 0.08 and dist_origin < 3150.0:
			var rub_sc := clampf(hb_w / 11.5, 0.75, 2.35)
			var xf_rub := Transform3D(Basis(Vector3.UP, rust_seed).scaled(Vector3(rub_sc, rub_sc * 0.85, rub_sc)), Vector3(tx, ty - 0.15, tz))
			if dist_origin < 1020.0:
				rubble_near_xf.append(xf_rub)
			if dist_origin >= 880.0:
				rubble_far_xf.append(xf_rub)

		# Record 5-ray verified rooftop perches STRICTLY on flat-roofed rectangular block slabs (`0` chimneyed halls or spires!)
		# & `+0.35 m` facade creeper anchors within `760 m` (`0` in Stilled Held Core!)
		if weather_k > 0.12 and dist_origin < 740.0 and state in ["gutted", "crown", "broken", "stump"] and hb_w >= 8.5:
			var is_flat_slab_tower := (station_id != "yards") and (fam in ["ledger", "arcades", "terrace"]) and (state in ["gutted", "stump"])
			if is_flat_slab_tower:
				var h_c := float(sampler.call("terrain_h", tx, tz))
				var h_e := float(sampler.call("terrain_h", tx + 1.2, tz))
				var h_w := float(sampler.call("terrain_h", tx - 1.2, tz))
				var h_n := float(sampler.call("terrain_h", tx, tz - 1.2))
				var h_s := float(sampler.call("terrain_h", tx, tz + 1.2))
				var spread := maxf(maxf(h_c, maxf(h_e, h_w)), maxf(h_n, h_s)) - minf(minf(h_c, minf(h_e, h_w)), minf(h_n, h_s))
				if spread <= 1.2 and tilt <= 0.035:
					rooftop_perches.append({
						"pos": Vector3(tx, ty - 0.65 + cut_h - 0.32, tz),
						"hb": hb_w * 0.62,
						"weather_k": weather_k,
						"seed": rust_seed,
					})
			var n_fac := 2 if dist_origin < 420.0 else 1
			for fi: int in range(n_fac):
				var side_ang := -yaw + float(fi) * PI * 0.5
				var nrm_out := Vector3(sin(side_ang), 0.0, cos(side_ang)).normalized()
				# Exact `+0.35 m` proud offset outside facade & `KSHELL` cage!
				var wall_r := hb_w * 0.86 + 0.35
				var fy := ty + minf(cut_h * 0.36, 16.0 + 8.0 * float(fi))
				if cut_h > 14.0:
					facade_anchors.append({
						"pos": Vector3(tx, fy, tz) + nrm_out * wall_r,
						"normal": nrm_out,
						"yaw": side_ang,
						"height": minf(cut_h - (fy - ty) - 1.5, 22.0),
						"weather_k": weather_k,
					})

	# Emit quadrant MultiMeshInstance3Ds with tight static `custom_aabb`s!
	var t0_holder := Node3D.new()
	t0_holder.name = "Tier0_Heroes"
	city_root.add_child(t0_holder)
	for k0: String in t0_quads.keys():
		var qd: Dictionary = t0_quads[k0]
		var mmi0 := _spawn_quadrant_multimesh(
			t0_holder,
			"T0_" + k0.replace("|", "_").replace(":", "_"),
			t0_map[str(qd["mkey"])] as Mesh,
			qd["items"] as Array,
			false
		)
		if mmi0 != null:
			var aabb0 := mmi0.custom_aabb
			var q_center := aabb0.position + aabb0.size * 0.5
			shadow_quadrants.append({"mmi": mmi0, "center": Vector2(q_center.x, q_center.z)})

	var t1_holder := Node3D.new()
	t1_holder.name = "Tier1_KShellRelief"
	city_root.add_child(t1_holder)
	for k1: String in t1_quads.keys():
		var qd1: Dictionary = t1_quads[k1]
		var m_t1: Mesh = (lod_lib["t1_unit_round"] if str(qd1["sh_kind"]) == "round" else lod_lib["t1_unit_box"]) as Mesh
		_spawn_quadrant_multimesh(
			t1_holder,
			"T1_KShell_" + k1.replace("|", "_"),
			m_t1,
			qd1["items"] as Array,
			false
		)

	var t2_holder := Node3D.new()
	t2_holder.name = "Tier2_FarSkyline"
	city_root.add_child(t2_holder)
	for k2: String in t2_quads.keys():
		var qd2: Dictionary = t2_quads[k2]
		_spawn_quadrant_multimesh(
			t2_holder,
			"T2_Far_" + k2,
			lod_lib["far_prism"] as Mesh,
			qd2["items"] as Array,
			false
		)

	# T1b Un-Leaned Rubble Heaps (`0..1,000 m` near + `1,000..3,200 m` far)
	var rub_holder := Node3D.new()
	rub_holder.name = "Tier1b_UnleanedRubble"
	city_root.add_child(rub_holder)
	var mmi_rn := _spawn_simple_multimesh(rub_holder, "RubbleNear_0_1000m", lod_lib["rubble_near"] as Mesh, rubble_near_xf, 0.0, 1000.0)
	if mmi_rn != null:
		mmi_rn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mmi_rf := _spawn_simple_multimesh(rub_holder, "RubbleFar_1000_3200m", lod_lib["rubble_far"] as Mesh, rubble_far_xf, 920.0, 3200.0)
	if mmi_rf != null:
		mmi_rf.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	# T3 Far-City Prisms on `terraces` (`1,480 .. 3,360 m` south across the lower valley floor!)
	var n_t3 := 0
	if station_id == "terraces":
		n_t3 = _build_terraces_far_city_prisms(city_root, sampler, lod_lib["far_prism"] as Mesh)

	# Cyclopean Ancient Engines, Transit Viaducts, Yards Rail/Roundhouse, Terraces Aqueduct/Pylons & MultiMesh Wrecks
	var infra_stats := _build_engines_transit_and_wrecks(
		city_root, station_id, sampler, transit_protos, pylon_protos, vehicle_protos, mats, rooftop_perches
	)

	return {
		"records": records,
		"rooftop_perches": rooftop_perches,
		"facade_anchors": facade_anchors,
		"hex_pod_centers": hex_pod_centers,
		"shadow_quadrants": shadow_quadrants,
		"t0_instances": n_t0,
		"t1_instances": n_t1,
		"t2_instances": n_t2,
		"t3_instances": n_t3,
		"rubble_near": rubble_near_xf.size(),
		"rubble_far": rubble_far_xf.size(),
		"engines": int(infra_stats.get("engines", 0)),
		"wrecks_near": int(infra_stats.get("wrecks_near", 0)),
		"wrecks_far": int(infra_stats.get("wrecks_far", 0)),
		"roundhouse": int(infra_stats.get("roundhouse", 0)),
		"aqueduct_modules": int(infra_stats.get("aqueduct_modules", 0)),
	}


static func _spawn_quadrant_multimesh(
	parent: Node3D,
	node_name: String,
	mesh: Mesh,
	items: Array,
	cast_shad: bool
) -> MultiMeshInstance3D:
	if mesh == null or items.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.use_colors = true
	mm.mesh = mesh
	mm.instance_count = items.size()

	var min_b := Vector3(1e9, 1e9, 1e9)
	var max_b := Vector3(-1e9, -1e9, -1e9)
	for i: int in range(items.size()):
		var row: Array = items[i]
		var xf: Transform3D = row[0]
		var cust: Color = row[1]
		var col: Color = row[2]
		var cut_h := float(row[3])
		var hb_w := float(row[4]) + 8.0
		mm.set_instance_transform(i, xf)
		mm.set_instance_custom_data(i, cust)
		mm.set_instance_color(i, col)
		var p := xf.origin
		min_b = min_b.min(p - Vector3(hb_w, 4.0, hb_w))
		max_b = max_b.max(p + Vector3(hb_w, cut_h + 12.0, hb_w))

	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.custom_aabb = AABB(min_b, (max_b - min_b).max(Vector3(16.0, 16.0, 16.0)))
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if cast_shad else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return mmi


static func _spawn_simple_multimesh(
	parent: Node3D,
	node_name: String,
	mesh: Mesh,
	xforms: Array[Transform3D],
	vis_begin: float,
	vis_end: float
) -> MultiMeshInstance3D:
	if mesh == null or xforms.is_empty():
		return null
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	var min_b := Vector3(1e9, 1e9, 1e9)
	var max_b := Vector3(-1e9, -1e9, -1e9)
	for i: int in range(xforms.size()):
		var xf := xforms[i]
		mm.set_instance_transform(i, xf)
		min_b = min_b.min(xf.origin - Vector3(24.0, 6.0, 24.0))
		max_b = max_b.max(xf.origin + Vector3(24.0, 24.0, 24.0))
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.custom_aabb = AABB(min_b, (max_b - min_b).max(Vector3(16.0, 16.0, 16.0)))
	if vis_begin > 0.0:
		mmi.visibility_range_begin = vis_begin
		mmi.visibility_range_begin_margin = minf(80.0, vis_begin * 0.1)
	if vis_end > 0.0:
		mmi.visibility_range_end = vis_end
		mmi.visibility_range_end_margin = minf(120.0, vis_end * 0.1)
	if vis_begin > 0.0 or vis_end > 0.0:
		mmi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	parent.add_child(mmi)
	return mmi


static func _plan_overlook_city(sampler: RefCounted, _lod_lib: Dictionary, records: Array[Dictionary]) -> void:
	# 17-degree 165 m megalopolis lattice (`~780` skyscrapers across `±3,250 m`, avoiding lake `< 18.2 m`, Gyre, Strider & Dead Lobe core)
	var c17 := cos(deg_to_rad(17.0))
	var s17 := sin(deg_to_rad(17.0))
	var states: Array[String] = ["intact", "gutted", "crown", "broken", "stump", "skeleton", "fallen"]
	var weights: Array[float] = [0.04, 0.16, 0.22, 0.22, 0.16, 0.11, 0.09]

	for iu: int in range(-19, 20):
		for iw: int in range(-19, 20):
			var h0 := hash2(iu * 37 + 101, iw * 53 + 211, 8801)
			if h0 < 0.24:
				continue
			var u := float(iu) * 165.0 + (hash2(iu, iw, 8803) - 0.5) * 34.0
			var w := float(iw) * 165.0 + (hash2(iu, iw, 8807) - 0.5) * 34.0
			var x := u * c17 - w * s17
			var z := u * s17 + w * c17
			if absf(x) > 3320.0 or absf(z) > 3320.0:
				continue
			# Keep primary Overlook camera pocket, House `(208,-132)`, Gyre `(-1080,-440)`, Strider `(960,880)` & Dead Lobe `(540,-140)` clear
			if Vector2(x - 260.0, z + 190.0).length() < 56.0 or Vector2(x - 208.0, z + 132.0).length() < 42.0:
				continue
			if Vector2(x + 1080.0, z + 440.0).length() < 250.0 or Vector2(x - 960.0, z - 880.0).length() < 195.0:
				continue
			var dl_d := Vector2((x - 540.0) / 260.0, (z + 140.0) / 175.0).length()
			if dl_d < 0.72:
				continue
			var ty := float(sampler.call("terrain_h", x, z))
			var wy := float(sampler.call("water_h", x, z))
			if ty < 18.2 or wy > ty - 0.4:
				continue

			var fam_idx := int(floor(hash2(iu, iw, 8819) * float(TOWER_FAMILIES.size()))) % TOWER_FAMILIES.size()
			# Lakefront Babel SW cluster (`x < -200, z > 100`) favors tall `spindle`, `organ`, `stalk`, `pods`, `reed` spires!
			if x < -220.0 and z > 120.0 and h0 > 0.55:
				var talls: Array[String] = ["spindle", "organ", "stalk", "pods", "reed", "telescope"]
				fam_idx = TOWER_FAMILIES.find(talls[int(floor(hash2(iu, iw, 8821) * float(talls.size()))) % talls.size()])
			var fam := TOWER_FAMILIES[fam_idx]

			var st_pick := hash2(iu, iw, 8831)
			var st_nm := "broken"
			if dl_d < 1.18:
				st_nm = "stump" if st_pick < 0.58 else "fallen"
			else:
				var acc := 0.0
				for si: int in range(states.size()):
					acc += weights[si]
					if st_pick <= acc:
						st_nm = states[si]
						break

			var yaw := deg_to_rad(17.0) + float(int(floor(hash2(iu, iw, 8837) * 4.0))) * (PI * 0.5)
			var tilt := (0.015 + 0.065 * hash2(iu, iw, 8843)) if st_nm in ["broken", "stump", "gutted", "skeleton"] else 0.0
			var sc_y := lerpf(0.84, 1.24, hash2(iu, iw, 8849))
			var v_c := lerpf(0.56, 0.76, hash2(iu, iw, 8861))
			records.append({
				"x": x, "y": ty, "z": z,
				"family": fam, "state": st_nm,
				"yaw": yaw, "tilt": tilt, "tilt_dir": hash2(iu, iw, 8853) * TAU,
				"scale_xz": lerpf(0.88, 1.08, hash2(iu, iw, 8867)),
				"scale_y": sc_y,
				"near_r": near_r_for_family(fam),
				"weather_k": clampf(0.45 + 0.50 * hash2(iu, iw, 8873), 0.25, 1.0),
				"rust_seed": hash2(iu, iw, 8887) * 97.0,
				"tint": Color(v_c, v_c * 0.99, v_c * 0.96),
			})


static func _plan_stilled_city(sampler: RefCounted, _lod_lib: Dictionary, records: Array[Dictionary]) -> void:
	# Concentric decay rings centered on `STILLED_CORE = (0, 420)` (`r <= 220 m` -> 100% `intact` & `weather_k = 0.0`!)
	var c17 := cos(deg_to_rad(17.0))
	var s17 := sin(deg_to_rad(17.0))
	for iu: int in range(-19, 20):
		for iw: int in range(-19, 20):
			var h0 := hash2(iu * 41 + 17, iw * 59 + 43, 9101)
			if h0 < 0.22:
				continue
			var u := float(iu) * 165.0 + (hash2(iu, iw, 9103) - 0.5) * 24.0
			var w := float(iw) * 165.0 + (hash2(iu, iw, 9109) - 0.5) * 24.0
			var x := u * c17 - w * s17
			var z := u * s17 + w * c17
			if absf(x) > 3320.0 or absf(z) > 3320.0:
				continue
			# Keep sightline avenue along `x ≈ 0` (`|x| < 36`) open from north rim `(0, -480)` straight into Held Core `(0, 420)`!
			if absf(x) < 38.0 and z > -540.0 and z < 520.0:
				continue
			var r_c := Vector2(x, z).distance_to(STILLED_CORE)
			var elapsed := elapsed_at_stilled(x, z)
			var severity := elapsed * 3.75
			var ty := float(sampler.call("terrain_h", x, z))
			var fam := TOWER_FAMILIES[int(floor(hash2(iu, iw, 9127) * float(TOWER_FAMILIES.size()))) % TOWER_FAMILIES.size()]

			var st_nm := "intact"
			var weather_k := 0.0
			var tilt := 0.0
			if r_c <= STILLED_CORE_R:
				# Strictly 100% intact, zero rust/scorch, zero lean inside the Held Core!
				st_nm = "intact"
				weather_k = 0.0
			elif r_c < 620.0:
				st_nm = "intact" if hash2(iu, iw, 9133) < 0.35 else "gutted"
				weather_k = lerpf(0.14, 0.36, elapsed * 3.0)
			elif r_c < 1250.0:
				var p1 := hash2(iu, iw, 9137)
				st_nm = "gutted" if p1 < 0.28 else ("crown" if p1 < 0.72 else "broken")
				weather_k = lerpf(0.38, 0.68, elapsed)
				tilt = 0.025 * p1
			elif r_c < 1950.0:
				var p2 := hash2(iu, iw, 9141)
				st_nm = "broken" if p2 < 0.42 else ("skeleton" if p2 < 0.68 else "stump")
				weather_k = lerpf(0.68, 0.90, elapsed)
				tilt = 0.055 * p2
			else:
				var p3 := hash2(iu, iw, 9151)
				st_nm = "stump" if p3 < 0.48 else ("fallen" if p3 < 0.80 else "skeleton")
				weather_k = 0.96
				tilt = 0.075 * p3

			var yaw := deg_to_rad(17.0) + float(int(floor(hash2(iu, iw, 9157) * 4.0))) * (PI * 0.5)
			var v_c := 0.82 if r_c <= STILLED_CORE_R else lerpf(0.74, 0.52, elapsed)
			records.append({
				"x": x, "y": ty, "z": z,
				"family": fam, "state": st_nm,
				"yaw": yaw, "tilt": tilt, "tilt_dir": atan2(z - STILLED_CORE.y, x - STILLED_CORE.x),
				"scale_xz": 0.95,
				"scale_y": lerpf(0.86, 1.18, hash2(iu, iw, 9161)),
				"near_r": near_r_for_family(fam),
				"weather_k": weather_k,
				"severity": severity,
				"elapsed": elapsed,
				"dist_core": r_c,
				"rust_seed": hash2(iu, iw, 9173) * 91.0,
				"tint": Color(v_c, v_c, v_c * 1.02),
			})


static func _plan_yards_city(sampler: RefCounted, _lod_lib: Dictionary, records: Array[Dictionary]) -> void:
	# 12 Ancient industrial halls in two E-W superblock rows (`z = -255` & `z = +225`, facing the freight corridor!) + flank midrises
	for hi: int in range(INDUSTRIAL_HALLS.size()):
		var hall_fam := INDUSTRIAL_HALLS[hi]
		var col_i := hi % 6
		var is_south := hi >= 6
		var hx := -520.0 + float(col_i) * 210.0
		var hz := 228.0 if is_south else -258.0
		var hy := float(sampler.call("terrain_h", hx, hz))
		var h_state := "gutted" if (hi % 3 != 2) else "broken"
		records.append({
			"x": hx, "y": hy, "z": hz,
			"family": hall_fam, "state": h_state,
			"yaw": PI if is_south else 0.0,
			"tilt": 0.0, "tilt_dir": 0.0,
			"scale_xz": 1.0, "scale_y": 1.0,
			"near_r": 680.0,
			"weather_k": 0.78,
			"rust_seed": float(hi) * 7.3 + 11.0,
			"tint": Color(0.58, 0.54, 0.50),
		})

	# Outer industrial midrise blocks (`|z| > 370` or `|x| > 720`)
	var ind_towers: Array[String] = ["ledger", "arcades", "wedge", "yoke", "terrace", "cupola"]
	for ix: int in range(-14, 15):
		for iz: int in range(-14, 15):
			var x := float(ix) * 220.0 + (hash2(ix, iz, 9301) - 0.5) * 32.0
			var z := float(iz) * 220.0 + (hash2(ix, iz, 9307) - 0.5) * 32.0
			if absf(z + 15.0) < 350.0 and absf(x) < 720.0:
				continue
			if Vector2(x - 480.0, z + 480.0).length() < 190.0 or Vector2(x, z - 480.0).length() < 190.0 or Vector2(x - 1120.0, z - 460.0).length() < 195.0:
				continue
			if hash2(ix, iz, 9311) < 0.34:
				continue
			var ty := float(sampler.call("terrain_h", x, z))
			var fam := ind_towers[int(floor(hash2(ix, iz, 9319) * float(ind_towers.size()))) % ind_towers.size()]
			var p := hash2(ix, iz, 9323)
			var st_nm := "gutted" if p < 0.35 else ("broken" if p < 0.72 else "stump")
			records.append({
				"x": x, "y": ty, "z": z,
				"family": fam, "state": st_nm,
				"yaw": float(int(floor(hash2(ix, iz, 9329) * 4.0))) * (PI * 0.5),
				"tilt": 0.02 * p, "tilt_dir": p * TAU,
				"scale_xz": 0.92, "scale_y": lerpf(0.72, 0.96, hash2(ix, iz, 9337)),
				"near_r": near_r_for_family(fam),
				"weather_k": 0.85,
				"rust_seed": p * 83.0,
				"tint": Color(0.54, 0.50, 0.46),
			})


static func _plan_terraces_farm(
	sampler: RefCounted,
	_lod_lib: Dictionary,
	records: Array[Dictionary],
	hex_pod_centers: Array[Vector3]
) -> void:
	# 1. Civic Hub at `(0, -36)` (`hall`, `market`, `vault` rows)
	for spec: Array in [
		["hall", 0.0, -42.0, 0.0, "gutted"],
		["market", -44.0, -18.0, 0.45, "intact"],
		["market", 46.0, -20.0, -0.45, "gutted"],
		["vault", -58.0, -68.0, 0.0, "intact"],
		["vault", 58.0, -68.0, 0.0, "gutted"],
		["pumphouse", -62.0, -218.0, 0.0, "intact"],
		["watertower", 64.0, -216.0, 0.0, "gutted"],
	]:
		var fx := float(spec[1])
		var fz := float(spec[2])
		var fy := float(sampler.call("terrain_h", fx, fz))
		records.append({
			"x": fx, "y": fy, "z": fz,
			"family": str(spec[0]), "state": str(spec[4]),
			"yaw": float(spec[3]), "tilt": 0.0, "tilt_dir": 0.0,
			"scale_xz": 1.0, "scale_y": 1.0,
			"near_r": 720.0,
			"weather_k": 0.34,
			"rust_seed": absf(fx * 0.3 + fz * 0.7),
			"tint": Color(0.76, 0.74, 0.69),
		})

	# 2. 4 x 19-Pod Hexagonal Growing-Dome Honeycombs (`44 m` hex pitch on the 4 graded honeycomb benches!)
	var hc_centers: Array[Vector2] = [
		Vector2(-235.0, 115.0),
		Vector2(240.0, 105.0),
		Vector2(-255.0, -295.0),
		Vector2(260.0, -285.0),
	]
	var pitch := 34.0
	for hci: int in range(hc_centers.size()):
		var c2 := hc_centers[hci]
		for q: int in range(-2, 3):
			for r: int in range(-2, 3):
				if absi(q + r) > 2:
					continue
				var px := c2.x + pitch * (float(q) + 0.5 * float(r))
				var pz := c2.y + pitch * (0.8660254 * float(r))
				var py := float(sampler.call("terrain_h", px, pz))
				hex_pod_centers.append(Vector3(px, py, pz))
				records.append({
					"x": px, "y": py, "z": pz,
					"family": "pod", "state": "intact" if ((q + r + hci) % 3 != 0) else "gutted",
					"yaw": float(hci) * 0.52, "tilt": 0.0, "tilt_dir": 0.0,
					"scale_xz": 0.88, "scale_y": 0.88,
					"near_r": 760.0,
					"weather_k": 0.30,
					"rust_seed": float(hci * 19 + q * 5 + r + 30),
					"tint": Color(0.74, 0.76, 0.72),
				})

	# 3. Downhill Soleri `stack` & `vault` farm clusters across the mid-slope (`z in [-180, 950]`)
	for ci: int in range(44):
		var cx := -1150.0 + float(ci % 11) * 230.0 + (hash2(ci, 1, 9501) - 0.5) * 48.0
		var cz := 180.0 + float(ci / 11) * 210.0 + (hash2(ci, 2, 9507) - 0.5) * 42.0
		var cy := float(sampler.call("terrain_h", cx, cz))
		var f_nm := "stack" if (ci % 2 == 0) else "vault"
		records.append({
			"x": cx, "y": cy, "z": cz,
			"family": f_nm, "state": "gutted" if (ci % 3 != 0) else "broken",
			"yaw": 0.0, "tilt": 0.0, "tilt_dir": 0.0,
			"scale_xz": 1.0, "scale_y": 1.0,
			"near_r": 680.0,
			"weather_k": 0.42,
			"rust_seed": float(ci) * 3.7,
			"tint": Color(0.72, 0.70, 0.66),
		})


static func _build_terraces_far_city_prisms(parent: Node3D, sampler: RefCounted, prism_mesh: Mesh) -> int:
	## Builds `T3` distant metropolis skyline prisms (`z in [1,520 .. 3,360 m]` south on the valley floor below the farm belt!).
	var items: Array = []
	for ix: int in range(-18, 19):
		for iz: int in range(8, 19):
			var h0 := hash2(ix, iz, 9601)
			if h0 < 0.22:
				continue
			var x := float(ix) * 180.0 + (hash2(ix, iz, 9607) - 0.5) * 44.0
			var z := float(iz) * 180.0 + (hash2(ix, iz, 9613) - 0.5) * 44.0
			if absf(x) > 3360.0 or z > 3360.0:
				continue
			var y := float(sampler.call("terrain_h", x, z))
			var pw := lerpf(16.0, 32.0, hash2(ix, iz, 9619))
			var ph := lerpf(48.0, 210.0, pow(hash2(ix, iz, 9623), 1.5))
			var xf := Transform3D(Basis.from_scale(Vector3(pw, ph, pw)), Vector3(x, y - 1.0, z))
			# Negative `near_r = -1380.0` signals T3 far-city mode (`fade-in` starting at `1,380 m`!)
			var cust := Color(-1380.0, ph, pw, h0 * 77.0)
			var col := Color(0.56, 0.55, 0.54, 0.72)
			items.append([xf, cust, col, ph, pw])
	var mmi := _spawn_quadrant_multimesh(parent, "Tier3_TerracesFarValleyCity", prism_mesh, items, false)
	if mmi != null:
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return items.size()


static func _build_engines_transit_and_wrecks(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	transit_protos: Dictionary,
	pylon_protos: Dictionary,
	vehicle_protos: Dictionary,
	mats: Dictionary,
	rooftop_perches: Array[Dictionary]
) -> Dictionary:
	var stats := {
		"engines": 0,
		"wrecks_near": 0,
		"wrecks_far": 0,
		"roundhouse": 0,
		"aqueduct_modules": 0,
	}
	var conc_mat: Material = mats.get("ancient_concrete", null)
	var steel_mat: Material = mats.get("rusted_steel", null)
	var dark_mat: Material = mats.get("dark_machinery", null)

	# 1. Cyclopean Material-Merged Ancient Engines (`3` surfaces max across the entire page!)
	var eng_root := Node3D.new()
	eng_root.name = "CyclopeanAncientEngines"
	parent.add_child(eng_root)
	if station_id == "overlook":
		_spawn_engine_gyre(eng_root, Vector2(-1080.0, -440.0), sampler, conc_mat, steel_mat)
		_spawn_engine_strider(eng_root, Vector2(960.0, 880.0), sampler, conc_mat, steel_mat)
		stats["engines"] = 2
	elif station_id == "yards":
		_spawn_engine_hive(eng_root, Vector2(480.0, -480.0), sampler, conc_mat, steel_mat)
		_spawn_engine_star(eng_root, Vector2(0.0, 480.0), sampler, conc_mat, steel_mat)
		_spawn_engine_iris(eng_root, Vector2(1120.0, 460.0), sampler, conc_mat, steel_mat, dark_mat)
		stats["engines"] = 3

	# 2. Station-Specific Transit, Rail Yard / Roundhouse, or Aqueduct / Pylons
	if station_id in ["overlook", "stilled"]:
		_build_elevated_viaduct_network(parent, station_id, sampler, transit_protos, conc_mat, steel_mat, rooftop_perches)
		var w_counts := _build_street_vehicle_wrecks(parent, station_id, sampler, vehicle_protos, steel_mat, conc_mat)
		stats["wrecks_near"] = int(w_counts[0])
		stats["wrecks_far"] = int(w_counts[1])
	elif station_id == "yards":
		_build_yards_rail_roundhouse_and_tanks(parent, sampler, vehicle_protos, conc_mat, steel_mat, dark_mat)
		stats["roundhouse"] = 1
		var wy_counts := _build_street_vehicle_wrecks(parent, station_id, sampler, vehicle_protos, steel_mat, conc_mat)
		stats["wrecks_near"] = int(wy_counts[0])
		stats["wrecks_far"] = int(wy_counts[1])
	elif station_id == "terraces":
		stats["aqueduct_modules"] = _build_terraces_aqueduct_and_pylons(parent, sampler, pylon_protos, conc_mat, steel_mat)

	return stats


static func _spawn_engine_gyre(parent: Node3D, pos2: Vector2, sampler: RefCounted, conc_mat: Material, steel_mat: Material) -> void:
	# The Gyre: 380 m cyclopean canted ring standing on edge with massive concrete abutments & inner stator blades
	var gy := float(sampler.call("terrain_h", pos2.x, pos2.y))
	var st_c := SurfaceTool.new(); st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_m := SurfaceTool.new(); st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_frustum_oct(st_c, -4.0, 48.0, 72.0, 46.0, 12)
	var ring_r := 185.0
	var segs := 32
	var ring_center := Vector3(0.0, 192.0, 0.0)
	var cant := Basis.from_euler(Vector3(0.18, 0.42, 0.14))
	for i: int in range(segs):
		if i in [11, 12]:
			continue # War-shattered upper gap in the outer ring!
		var a0 := (float(i) + 0.5) / float(segs) * TAU
		var p_mid := ring_center + cant * Vector3(cos(a0) * ring_r, sin(a0) * ring_r, 0.0)
		var tang_e := Vector3(0.18, 0.42, a0 + PI * 0.5)
		_append_box_rot(st_c, p_mid, Vector3(19.0, 11.0, 13.0), tang_e)
		if i % 3 == 0:
			var p_in := ring_center + cant * Vector3(cos(a0) * (ring_r * 0.55), sin(a0) * (ring_r * 0.55), 0.0)
			_append_box_rot(st_m, (p_mid + p_in) * 0.5, Vector3(4.2, ring_r * 0.24, 4.2), Vector3(0.18, 0.42, a0))
	_append_frustum_oct(st_m, 168.0, 216.0, 26.0, 26.0, 12)
	var m := st_c.commit()
	if conc_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, conc_mat)
	var s1 := m.get_surface_count()
	st_m.commit(m)
	if steel_mat != null and m.get_surface_count() > s1:
		m.surface_set_material(s1, steel_mat)
	var mi := MeshInstance3D.new()
	mi.name = "AncientEngine_TheGyre"
	mi.mesh = m
	mi.position = Vector3(pos2.x, gy, pos2.y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func _spawn_engine_strider(parent: Node3D, pos2: Vector2, sampler: RefCounted, conc_mat: Material, steel_mat: Material) -> void:
	# The Strider: 210 m tall 4-legged cyclopean walker colossus frozen mid-stride over the east ruins
	var sy := float(sampler.call("terrain_h", pos2.x, pos2.y))
	var st_c := SurfaceTool.new(); st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_m := SurfaceTool.new(); st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
	var body_y := 148.0
	_append_box_rot(st_c, Vector3(0.0, body_y, 0.0), Vector3(46.0, 24.0, 68.0), Vector3(-0.04, 0.35, 0.02))
	_append_frustum_oct(st_m, body_y + 22.0, body_y + 56.0, 32.0, 16.0, 10)
	var feet: Array[Vector2] = [
		Vector2(-78.0, -92.0), Vector2(82.0, -68.0), Vector2(-72.0, 96.0), Vector2(92.0, 112.0),
	]
	for fi: int in range(feet.size()):
		var fp := feet[fi]
		var fy_loc := float(sampler.call("terrain_h", pos2.x + fp.x, pos2.y + fp.y)) - sy
		var hip := Vector3(fp.x * 0.42, body_y - 14.0, fp.y * 0.48)
		var knee := Vector3(fp.x * 0.84, (body_y + fy_loc) * 0.56 + 18.0, fp.y * 0.84)
		var foot := Vector3(fp.x, fy_loc - 1.5, fp.y)
		OrganicLoft.append_tube_to_st(st_m, [hip, knee, foot], [9.5, 7.2, 11.0], [Color.WHITE, Color.WHITE, Color.WHITE], 8, 2)
		_append_frustum_oct(st_c, fy_loc - 2.0, fy_loc + 8.0, 18.0, 12.0, 8)
	var m := st_c.commit()
	if conc_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, conc_mat)
	var s1 := m.get_surface_count()
	st_m.commit(m)
	if steel_mat != null and m.get_surface_count() > s1:
		m.surface_set_material(s1, steel_mat)
	var mi := MeshInstance3D.new()
	mi.name = "AncientEngine_TheStrider"
	mi.mesh = m
	mi.position = Vector3(pos2.x, sy, pos2.y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func _spawn_engine_hive(parent: Node3D, pos2: Vector2, sampler: RefCounted, conc_mat: Material, steel_mat: Material) -> void:
	var hy := float(sampler.call("terrain_h", pos2.x, pos2.y))
	var st_c := SurfaceTool.new(); st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_m := SurfaceTool.new(); st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
	for tier: int in range(4):
		var y0 := float(tier) * 38.0 - 1.5
		var r0 := 118.0 - float(tier) * 22.0
		_append_frustum_oct(st_c, y0, y0 + 36.0, r0, r0 * 0.88, 6)
	for ci: int in range(6):
		var a := float(ci) * TAU / 6.0
		_append_box(st_m, Vector3(cos(a) * 48.0, 88.0, sin(a) * 48.0), Vector3(8.0, 86.0, 8.0))
	var m := st_c.commit()
	if conc_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, conc_mat)
	var s1 := m.get_surface_count(); st_m.commit(m)
	if steel_mat != null and m.get_surface_count() > s1:
		m.surface_set_material(s1, steel_mat)
	var mi := MeshInstance3D.new()
	mi.name = "AncientEngine_TheHive"
	mi.mesh = m
	mi.position = Vector3(pos2.x, hy, pos2.y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func _spawn_engine_star(parent: Node3D, pos2: Vector2, sampler: RefCounted, conc_mat: Material, steel_mat: Material) -> void:
	var sy := float(sampler.call("terrain_h", pos2.x, pos2.y))
	var st_c := SurfaceTool.new(); st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_m := SurfaceTool.new(); st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_frustum_oct(st_c, -2.0, 126.0, 44.0, 24.0, 12)
	for sp_i: int in range(12):
		var a := float(sp_i) * TAU / 12.0
		_append_box_rot(st_m, Vector3(cos(a) * 76.0, 62.0, sin(a) * 76.0), Vector3(54.0, 12.0, 7.5), Vector3(0.14, -a, 0.22))
	var m := st_c.commit()
	if conc_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, conc_mat)
	var s1 := m.get_surface_count(); st_m.commit(m)
	if steel_mat != null and m.get_surface_count() > s1:
		m.surface_set_material(s1, steel_mat)
	var mi := MeshInstance3D.new()
	mi.name = "AncientEngine_TheStar"
	mi.mesh = m
	mi.position = Vector3(pos2.x, sy, pos2.y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func _spawn_engine_iris(parent: Node3D, pos2: Vector2, sampler: RefCounted, conc_mat: Material, steel_mat: Material, dark_mat: Material) -> void:
	var iy := float(sampler.call("terrain_h", pos2.x, pos2.y))
	var st_c := SurfaceTool.new(); st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_m := SurfaceTool.new(); st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
	for bi: int in range(16):
		var a := float(bi) * TAU / 16.0
		_append_box_rot(st_c, Vector3(cos(a) * 98.0, 14.0, sin(a) * 98.0), Vector3(24.0, 18.0, 16.0), Vector3(0.0, -a, -0.25))
		_append_box_rot(st_m, Vector3(cos(a + 0.16) * 58.0, 8.0, sin(a + 0.16) * 58.0), Vector3(34.0, 3.5, 9.0), Vector3(0.0, -(a + 0.45), 0.08))
	var m := st_c.commit()
	if conc_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, conc_mat)
	var s1 := m.get_surface_count(); st_m.commit(m)
	if (steel_mat if steel_mat != null else dark_mat) != null and m.get_surface_count() > s1:
		m.surface_set_material(s1, steel_mat if steel_mat != null else dark_mat)
	var mi := MeshInstance3D.new()
	mi.name = "AncientEngine_TheIris"
	mi.mesh = m
	mi.position = Vector3(pos2.x, iy, pos2.y)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)


static func _build_elevated_viaduct_network(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	transit_protos: Dictionary,
	conc_mat: Material,
	steel_mat: Material,
	rooftop_perches: Array[Dictionary]
) -> void:
	# Two elevated transit guideways (N-S across NW drowned inlet + E-W inner ring) with terrain-seated piers (`terrain_h - 1.5 m`)!
	var tr_root := Node3D.new()
	tr_root.name = "ElevatedTransitViaducts"
	parent.add_child(tr_root)

	var st_c := SurfaceTool.new(); st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_m := SurfaceTool.new(); st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
	var span_m := 36.0
	var corridors: Array[Array] = [
		[Vector2(-155.0, -1080.0), Vector2(-155.0, 1080.0), 18.0],
		[Vector2(-1080.0, -245.0), Vector2(1080.0, -245.0), 22.5],
	]
	for ci: int in range(corridors.size()):
		var p_a: Vector2 = corridors[ci][0]
		var p_b: Vector2 = corridors[ci][1]
		var deck_agl := float(corridors[ci][2])
		var total_len := p_a.distance_to(p_b)
		var steps := int(floor(total_len / span_m))
		var dir2 := (p_b - p_a).normalized()
		var yaw := atan2(dir2.x, dir2.y)
		var deck_y_ref := float(sampler.call("terrain_h", (p_a.x + p_b.x) * 0.5, (p_a.y + p_b.y) * 0.5)) + deck_agl
		if station_id == "overlook":
			deck_y_ref = maxf(deck_y_ref, 44.0 + float(ci) * 6.5)

		for si: int in range(steps):
			var p0 := p_a + dir2 * (float(si) * span_m)
			var p_mid := p0 + dir2 * (span_m * 0.5)
			var ground_y := float(sampler.call("terrain_h", p0.x, p0.y))
			var in_hold := (station_id == "stilled" and p_mid.distance_to(STILLED_CORE) <= STILLED_CORE_R + 40.0)
			var collapsed := (not in_hold) and (hash2(ci * 97 + si, si * 13, 9701) < 0.16)

			# Continuous deep concrete pier seated `-1.8 m` below terrain/lakebed (`0` floating piers over drowned inlet!)
			var pier_top := deck_y_ref - (3.5 if collapsed else 0.8)
			var pier_h := maxf(4.0, pier_top - (ground_y - 1.8))
			_append_box_rot(st_c, Vector3(p0.x, (ground_y - 1.8) + pier_h * 0.5, p0.y), Vector3(2.1, pier_h * 0.5, 3.2), Vector3(0.0, yaw, 0.0))
			_append_box_rot(st_c, Vector3(p0.x, pier_top, p0.y), Vector3(5.6, 0.95, 2.6), Vector3(0.0, yaw, 0.0))

			if not collapsed:
				_append_box_rot(st_c, Vector3(p_mid.x, deck_y_ref, p_mid.y), Vector3(5.8, 1.15, span_m * 0.49), Vector3(0.0, yaw, 0.0))
				_append_box_rot(st_m, Vector3(p_mid.x, deck_y_ref + 1.35, p_mid.y), Vector3(5.5, 0.35, span_m * 0.49), Vector3(0.0, yaw, 0.0))
				if not in_hold and si % 3 == 1 and p_mid.length() < 620.0:
					rooftop_perches.append({
						"pos": Vector3(p_mid.x, deck_y_ref + 1.05, p_mid.y),
						"hb": 3.2,
						"weather_k": 0.65,
						"seed": float(si * 7 + ci),
					})

	var m := st_c.commit()
	if conc_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, conc_mat)
	var s1 := m.get_surface_count(); st_m.commit(m)
	if steel_mat != null and m.get_surface_count() > s1:
		m.surface_set_material(s1, steel_mat)
	var mi := MeshInstance3D.new()
	mi.name = "ViaductGuidewayMerged"
	mi.mesh = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tr_root.add_child(mi)

	# Seat 2 packed `ancient-transit.glb` stations (`at_elevated_station#0`, `at_subway_station#0`)
	if transit_protos.has("at_subway_station#0"):
		var sub_pos := Vector2(82.0, -96.0) if station_id == "overlook" else Vector2(-95.0, 120.0)
		KitPbrHydrator.spawn_seated_kit_proto(
			tr_root, transit_protos, "at_subway_station#0", "AncientSubwayMouth",
			sub_pos.x, sub_pos.y, 0.30, 1.0, sampler, conc_mat
		)


static func _build_yards_rail_roundhouse_and_tanks(
	parent: Node3D,
	sampler: RefCounted,
	vehicle_protos: Dictionary,
	conc_mat: Material,
	steel_mat: Material,
	dark_mat: Material
) -> void:
	# 8 fanning E-W freight rail sidings + connecting lead into 13 m sunken turntable & 12-stall semicircular roundhouse at `(60, -24)`!
	var yd_root := Node3D.new()
	yd_root.name = "YardsRailRoundhouseAndTanks"
	parent.add_child(yd_root)

	var st_c := SurfaceTool.new(); st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_m := SurfaceTool.new(); st_m.begin(Mesh.PRIMITIVE_TRIANGLES)

	var tt_c := Vector2(60.0, -24.0)
	var tt_y := float(sampler.call("terrain_h", tt_c.x, tt_c.y))

	# 8 E-W sidings (`z = -124 .. -40`, merged into 1 single draw call instead of 30!)
	var car_xforms: Array[Transform3D] = []
	for tr_i: int in range(8):
		var tz := -128.0 + float(tr_i) * 11.5
		for seg: int in range(-18, 18):
			var sx := float(seg) * 36.0
			var sy := float(sampler.call("terrain_h", sx, tz))
			_append_box(st_m, Vector3(sx, sy + 0.14, tz - 0.72), Vector3(18.0, 0.12, 0.09))
			_append_box(st_m, Vector3(sx, sy + 0.14, tz + 0.72), Vector3(18.0, 0.12, 0.09))
			if seg >= -10 and seg <= 8 and hash2(tr_i, seg, 9801) < 0.36 and Vector2(sx, tz).distance_to(tt_c) > 48.0:
				car_xforms.append(Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(sx, sy + 0.18, tz)))

	# Connecting lead track from siding #7 straight into the `(60, -24)` turntable pit (`KNOWN_ISSUES.md` fix!)
	var lead_a := Vector2(-28.0, -47.5)
	var lead_dir := (tt_c - lead_a).normalized()
	var lead_len := lead_a.distance_to(tt_c) - 13.0
	var lead_yaw := atan2(lead_dir.x, lead_dir.y)
	var lead_mid := lead_a + lead_dir * (lead_len * 0.5)
	_append_box_rot(st_m, Vector3(lead_mid.x, tt_y + 0.14, lead_mid.y), Vector3(0.85, 0.12, lead_len * 0.5), Vector3(0.0, lead_yaw, 0.0))

	# 13 m Turntable pit ring, rotating bridge girder & 12-stall semicircular industrial Roundhouse (`(60, -24)`)
	_append_frustum_oct(st_c, tt_y - 1.2, tt_y + 0.35, 14.2, 13.4, 20)
	_append_box_rot(st_m, Vector3(tt_c.x, tt_y + 0.48, tt_c.y), Vector3(1.85, 0.45, 12.6), Vector3(0.0, 0.58, 0.0))
	for st_i: int in range(12):
		var sa := -0.35 + float(st_i) * 0.24
		var dir_s := Vector2(cos(sa), sin(sa))
		# Radial track into stall
		var tr_p := tt_c + dir_s * 24.0
		var sy_s := float(sampler.call("terrain_h", tr_p.x, tr_p.y))
		_append_box_rot(st_m, Vector3(tr_p.x, sy_s + 0.14, tr_p.y), Vector3(11.0, 0.12, 0.78), Vector3(0.0, -sa, 0.0))
		# Stall bay walls & pitched clerestory roof
		var bay_p := tt_c + dir_s * 34.0
		var by_s := float(sampler.call("terrain_h", bay_p.x, bay_p.y))
		_append_box_rot(st_c, Vector3(bay_p.x, by_s + 4.4, bay_p.y + 3.8 * cos(sa)), Vector3(11.5, 4.8, 0.42), Vector3(0.0, -sa, 0.0))
		var back_p := tt_c + dir_s * 45.2
		_append_box_rot(st_c, Vector3(back_p.x, by_s + 4.4, back_p.y), Vector3(0.55, 4.8, 4.6), Vector3(0.0, -sa, 0.0))
		if st_i % 4 != 2: # 3 war-damaged open roof stalls for light shafts!
			_append_box_rot(st_m, Vector3(bay_p.x, by_s + 9.2, bay_p.y), Vector3(12.0, 0.38, 4.8), Vector3(0.0, -sa, 0.06))

	# 2 Cylindrical Tank Farms, 3 Overhead Pipe Racks & 5 Tall Smokestacks (`70-95 m`)
	for tf_i: int in range(24):
		var tx := (-280.0 if tf_i < 12 else 260.0) + float(tf_i % 4) * 24.0
		var tz := (140.0 if tf_i < 12 else -168.0) + float((tf_i % 12) / 4) * 24.0
		var ty := float(sampler.call("terrain_h", tx, tz))
		_append_frustum_oct(st_m, ty - 0.8, ty + 13.5, 8.2, 8.0, 12)
	for sk_i: int in range(5):
		var skx := -380.0 + float(sk_i) * 195.0
		var skz := -210.0 if (sk_i % 2 == 0) else 185.0
		var sky := float(sampler.call("terrain_h", skx, skz))
		var skh := 72.0 + float(sk_i % 3) * 11.0
		_append_frustum_oct(st_c, sky - 1.2, sky + skh, 4.8, 2.6, 10)
	for pr_i: int in range(-10, 11):
		var px := float(pr_i) * 42.0
		var pz := 42.0
		var py := float(sampler.call("terrain_h", px, pz))
		_append_box(st_m, Vector3(px, py + 4.2, pz - 1.8), Vector3(0.35, 4.6, 0.35))
		_append_box(st_m, Vector3(px, py + 4.2, pz + 1.8), Vector3(0.35, 4.6, 0.35))
		_append_box(st_m, Vector3(px + 21.0, py + 8.2, pz), Vector3(21.2, 0.45, 1.9))

	var m := st_c.commit()
	if conc_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, conc_mat)
	var s1 := m.get_surface_count(); st_m.commit(m)
	if (steel_mat if steel_mat != null else dark_mat) != null and m.get_surface_count() > s1:
		m.surface_set_material(s1, steel_mat if steel_mat != null else dark_mat)
	var mi := MeshInstance3D.new()
	mi.name = "YardsRailRoundhouseMerged"
	mi.mesh = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	yd_root.add_child(mi)

	# Freight & tank cars along the 8 sidings (`MultiMesh`, `1` draw call for all 52 cars!)
	var car_mesh := _build_ancient_rail_tanker_mesh(steel_mat, dark_mat)
	if car_mesh != null and not car_xforms.is_empty():
		var mmi_cars := _spawn_simple_multimesh(yd_root, "YardsFreightConsistMultiMesh", car_mesh, car_xforms, 0.0, 1600.0)
		if mmi_cars != null:
			mmi_cars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


static func _build_terraces_aqueduct_and_pylons(
	parent: Node3D,
	sampler: RefCounted,
	pylon_protos: Dictionary,
	conc_mat: Material,
	steel_mat: Material
) -> int:
	# 25-module 3-arch Soleri contour aqueduct along `z = -238` (`x = -600 .. +600`, piers seated to `terrain_h - 1.8 m`) + 2 pylon lines!
	var aq_root := Node3D.new()
	aq_root.name = "SoleriContourAqueductAndPylons"
	parent.add_child(aq_root)

	var st_c := SurfaceTool.new(); st_c.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_m := SurfaceTool.new(); st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_mods := 25
	var mod_len := 48.0
	var z_aq := -238.0
	var channel_y := float(sampler.call("terrain_h", 0.0, z_aq)) + 16.5

	for mi_i: int in range(n_mods):
		var x0 := -600.0 + float(mi_i) * mod_len
		var xm := x0 + mod_len * 0.5
		var gy := float(sampler.call("terrain_h", x0, z_aq))
		var broken_span := (mi_i in [6, 17])
		var pier_top := channel_y - (4.0 if broken_span else 0.8)
		var pier_h := maxf(5.0, pier_top - (gy - 1.8))
		_append_box(st_c, Vector3(x0, (gy - 1.8) + pier_h * 0.5, z_aq), Vector3(2.4, pier_h * 0.5, 3.1))
		if not broken_span:
			# Upper flume trough + 3 sub-arch spandrels
			_append_box(st_c, Vector3(xm, channel_y, z_aq), Vector3(mod_len * 0.5, 1.45, 2.7))
			for sub: int in range(1, 3):
				var sx := x0 + float(sub) * (mod_len / 3.0)
				var sgy := float(sampler.call("terrain_h", sx, z_aq))
				var sp_h := maxf(3.0, (channel_y - 1.2) - (sgy - 1.4))
				_append_box(st_c, Vector3(sx, (sgy - 1.4) + sp_h * 0.5, z_aq), Vector3(1.15, sp_h * 0.5, 2.2))

	# 2 Downslope Lattice Power-Pylon Lines (`x = -410` & `x = +415`) with catenary cables
	var pylon_mesh := _extract_single_proto_mesh(pylon_protos, ["anc_pyl_slab#0", "anc_pyl_hoop#0", "anc_pyl_fort#0"], steel_mat)
	var pylon_xfs: Array[Transform3D] = []
	for line_x: float in [-410.0, 415.0]:
		var prev_top := Vector3.ZERO
		var has_prev := false
		for pi: int in range(-4, 11):
			var pz := float(pi) * 165.0
			var py := float(sampler.call("terrain_h", line_x, pz))
			var leaning := (pi % 5 == 3)
			var b_p := Basis.from_euler(Vector3(0.14 if leaning else 0.0, 0.0, 0.08 if leaning else 0.0))
			pylon_xfs.append(Transform3D(b_p, Vector3(line_x, py - 0.8, pz)))
			var cur_top := Vector3(line_x, py + 24.0, pz)
			if has_prev and not leaning:
				var sag_mid := (prev_top + cur_top) * 0.5 - Vector3(0.0, 4.2, 0.0)
				OrganicLoft.append_tube_to_st(st_m, [prev_top, sag_mid, cur_top], [0.10, 0.09, 0.10], [Color.WHITE, Color.WHITE, Color.WHITE], 4, 2)
			prev_top = cur_top
			has_prev = true

	var m := st_c.commit()
	if conc_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, conc_mat)
	var s1 := m.get_surface_count(); st_m.commit(m)
	if steel_mat != null and m.get_surface_count() > s1:
		m.surface_set_material(s1, steel_mat)
	var mi := MeshInstance3D.new()
	mi.name = "AqueductAndCatenariesMerged"
	mi.mesh = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	aq_root.add_child(mi)

	if pylon_mesh != null and not pylon_xfs.is_empty():
		var mmi_p := _spawn_simple_multimesh(aq_root, "AncientPylonLinesMultiMesh", pylon_mesh, pylon_xfs, 0.0, 2600.0)
		if mmi_p != null:
			mmi_p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	return n_mods


static func _build_street_vehicle_wrecks(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	vehicle_protos: Dictionary,
	rust_mat: Material,
	clean_mat: Material
) -> Array[int]:
	## Converts WebGL's `150-500` draw-call `AVW` street wreck object pool into **2 MultiMesh draw calls**
	## (`0..450 m` detailed hull MultiMesh + `450..1,350 m` far rusted hulk MultiMesh — eliminating the `450 m` pop!).
	var wr_root := Node3D.new()
	wr_root.name = "StreetVehicleWrecksMultiMesh"
	parent.add_child(wr_root)

	var hull_mesh := _build_ancient_saloon_hull_mesh(true, rust_mat, clean_mat)
	var clean_hull := _build_ancient_saloon_hull_mesh(false, clean_mat, rust_mat)
	var far_box_st := SurfaceTool.new(); far_box_st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_append_box(far_box_st, Vector3(0.0, 0.72, 0.0), Vector3(1.05, 0.68, 2.25))
	var far_mesh := far_box_st.commit()
	if rust_mat != null and far_mesh.get_surface_count() > 0:
		far_mesh.surface_set_material(0, rust_mat)

	var near_xfs: Array[Transform3D] = []
	var far_xfs: Array[Transform3D] = []
	var frozen_core_xfs: Array[Transform3D] = []
	var c17 := cos(deg_to_rad(17.0))
	var s17 := sin(deg_to_rad(17.0))

	var n_target := 110 if station_id == "yards" else 340
	for wi: int in range(n_target):
		var on_u := (wi % 2 == 0)
		var lane := float((wi % 17) - 8) * (495.0 if station_id == "yards" else 165.0)
		var along := (hash2(wi, 3, 9901) - 0.5) * 2550.0
		var u := lane + (3.2 if wi % 4 < 2 else -3.2) if on_u else along
		var w := along if on_u else (lane + (3.2 if wi % 4 < 2 else -3.2))
		var x := u if station_id == "yards" else (u * c17 - w * s17)
		var z := w if station_id == "yards" else (u * s17 + w * c17)
		if absf(x) > 1340.0 or absf(z) > 1340.0:
			continue
		var ty := float(sampler.call("terrain_h", x, z))
		var wy := float(sampler.call("water_h", x, z))
		if wy > ty - 0.25:
			continue
		var yaw := (0.0 if on_u else PI * 0.5) + (0.0 if station_id == "yards" else deg_to_rad(17.0))
		if station_id == "stilled" and Vector2(x, z).distance_to(STILLED_CORE) <= STILLED_CORE_R:
			# Inside Stilled Held Core: upright, unrusted Ancient traffic frozen cleanly in lane!
			frozen_core_xfs.append(Transform3D(Basis(Vector3.UP, yaw), Vector3(x, ty + 0.02, z)))
			continue
		yaw += (hash2(wi, 7, 9907) - 0.5) * 0.65
		var b_w := Basis.from_euler(Vector3((hash2(wi, 11, 9911) - 0.5) * 0.14, yaw, (hash2(wi, 13, 9917) - 0.5) * 0.18))
		var xf := Transform3D(b_w, Vector3(x, ty - 0.08, z))
		near_xfs.append(xf)
		far_xfs.append(xf)

	if hull_mesh != null and not near_xfs.is_empty():
		var mmi_n := _spawn_simple_multimesh(wr_root, "WrecksNear_0_450m", hull_mesh, near_xfs, 0.0, 450.0)
		if mmi_n != null:
			mmi_n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if not far_xfs.is_empty():
		var mmi_f := _spawn_simple_multimesh(wr_root, "WrecksFar_450_1350m", far_mesh, far_xfs, 415.0, 1350.0)
		if mmi_f != null:
			mmi_f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if clean_hull != null and not frozen_core_xfs.is_empty():
		var mmi_c := _spawn_simple_multimesh(wr_root, "StilledCoreFrozenTraffic", clean_hull, frozen_core_xfs, 0.0, 950.0)
		if mmi_c != null:
			mmi_c.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return [near_xfs.size(), far_xfs.size()]


static func _extract_single_proto_mesh(protos: Dictionary, keys: Array[String], override_mat: Material) -> ArrayMesh:
	var src: Node3D = null
	for k: String in keys:
		if protos.has(k):
			src = protos[k] as Node3D
			if src != null:
				break
	if src == null:
		return null
	var raw := _extract_proto_triangles(src, "proto")
	var buckets: Array = raw["buckets"]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cnt := 0
	for r_i: int in range(3):
		var pair: Array = buckets[r_i]
		var pv: PackedVector3Array = pair[0]
		var pn: PackedVector3Array = pair[1]
		for vi: int in range(pv.size()):
			var vp_ex := pv[vi]
			st.set_normal(pn[vi])
			st.set_uv(Vector2(vp_ex.x + vp_ex.z, vp_ex.y) * 0.25)
			st.set_color(Color.WHITE)
			st.add_vertex(vp_ex)
			cnt += 1
	if cnt == 0:
		return null
	var m := st.commit()
	if override_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, override_mat)
	return m


static func _build_ancient_rail_tanker_mesh(steel_mat: Material, dark_mat: Material) -> ArrayMesh:
	var st_m := SurfaceTool.new(); st_m.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_d := SurfaceTool.new(); st_d.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Bogie chassis & flatbed frame (`13.6 m` freight tank car)
	_append_box(st_d, Vector3(0.0, 0.62, 0.0), Vector3(1.42, 0.24, 6.6))
	_append_box(st_d, Vector3(0.0, 0.34, -4.4), Vector3(1.28, 0.32, 1.15))
	_append_box(st_d, Vector3(0.0, 0.34, 4.4), Vector3(1.28, 0.32, 1.15))
	# Horizontal pressure tank barrel + dome valve
	var pts: Array[Vector3] = [Vector3(0.0, 2.05, -5.8), Vector3(0.0, 2.05, 0.0), Vector3(0.0, 2.05, 5.8)]
	OrganicLoft.append_tube_to_st(st_m, pts, [1.28, 1.32, 1.28], [Color.WHITE, Color.WHITE, Color.WHITE], 12, 2)
	_append_frustum_oct(st_m, 3.25, 3.85, 0.62, 0.48, 8)
	var m := st_m.commit()
	if steel_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, steel_mat)
	var s1 := m.get_surface_count(); st_d.commit(m)
	if (dark_mat if dark_mat != null else steel_mat) != null and m.get_surface_count() > s1:
		m.surface_set_material(s1, dark_mat if dark_mat != null else steel_mat)
	return m


static func _build_ancient_saloon_hull_mesh(wrecked: bool, body_mat: Material, trim_mat: Material) -> ArrayMesh:
	var st_b := SurfaceTool.new(); st_b.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_t := SurfaceTool.new(); st_t.begin(Mesh.PRIMITIVE_TRIANGLES)
	var crush_y := 0.78 if wrecked else 1.0
	# Streamlined Ancient pod/saloon lower chassis + upper greenhouse cabin + wheel pods
	_append_box(st_b, Vector3(0.0, 0.52 * crush_y, 0.0), Vector3(1.02, 0.34 * crush_y, 2.35))
	_append_box_rot(st_b, Vector3(0.0, 1.06 * crush_y, -0.15), Vector3(0.86, 0.30 * crush_y, 1.32), Vector3(0.06 if wrecked else 0.0, 0.0, -0.08 if wrecked else 0.0))
	for wx: float in [-0.96, 0.96]:
		for wz: float in [-1.45, 1.45]:
			_append_box(st_t, Vector3(wx, 0.28, wz), Vector3(0.18, 0.28, 0.36))
	var m := st_b.commit()
	if body_mat != null and m.get_surface_count() > 0:
		m.surface_set_material(0, body_mat)
	var s1 := m.get_surface_count(); st_t.commit(m)
	if trim_mat != null and m.get_surface_count() > s1:
		m.surface_set_material(s1, trim_mat)
	return m
