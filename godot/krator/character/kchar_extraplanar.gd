# Modular Godot 4.7 Forward+ Runtime for Extraplanar Entities & Kit VFX (`core/charactermodels/src/75-extraplanar.js` twin).
# Driven automatically by `KCharFigure` whenever any worn `kit.json` item carries `it["vfx"]`:
#   - Slices `ArrayMesh` surfaces into cached per-zone skinned surfaces + `BoneAttachment3D`-parented rigid kinetic pivots
#   - Binds dual-pass Forward+ shaders (`kchar_extraplanar_opaque.gdshader` + `kchar_extraplanar.gdshader` variants)
#   - Spawns bone-tracked GPU-billboarded FBM smoke emitters, 22 procedural 3D aura/particle/4D-tesseract systems & chrono-echoes
#   - Drives 60 Hz orbital/precessing/wave-chorus kinetics, legless entity hover poise, phase-fade (`vox_solus`) & power surges
class_name KCharExtraplanar
extends RefCounted

const OPAQUE_SHADER := preload("res://krator/character/kchar_extraplanar_opaque.gdshader")
const TRANS_SHADER := preload("res://krator/character/kchar_extraplanar.gdshader")
const PUSH_PARAMS := ["kcL", "kcEO", "kcP", "kcPO", "kcSl", "kcT", "kcS", "kcSH"]
const FLOAT_TORSOS := ["revenant", "djinn", "archon", "seraph", "medusa", "neutrino", "umbra", "urchin", "lotus", "oracle", "carillon", "tesseract", "wormhole", "eidolon"]
const TESS_SATS := [
	{"ang0":  0.18, "rad": 0.56, "y0":  0.50, "scale": 0.088, "rTube": 0.092, "wSpeed": 0.78, "phase": 0.0, "orbSpeed":  0.22, "hue": 0.00},
	{"ang0":  2.96, "rad": 0.58, "y0":  0.46, "scale": 0.092, "rTube": 0.092, "wSpeed": 0.86, "phase": 1.3, "orbSpeed": -0.20, "hue": 0.18},
	{"ang0":  0.52, "rad": 0.62, "y0":  0.04, "scale": 0.102, "rTube": 0.088, "wSpeed": 0.68, "phase": 2.5, "orbSpeed": -0.18, "hue": 0.35},
	{"ang0":  2.62, "rad": 0.60, "y0": -0.02, "scale": 0.096, "rTube": 0.088, "wSpeed": 0.92, "phase": 3.7, "orbSpeed":  0.21, "hue": 0.52},
	{"ang0": -0.35, "rad": 0.52, "y0": -0.44, "scale": 0.082, "rTube": 0.092, "wSpeed": 0.74, "phase": 4.9, "orbSpeed":  0.24, "hue": 0.68},
	{"ang0":  3.48, "rad": 0.52, "y0": -0.48, "scale": 0.080, "rTube": 0.092, "wSpeed": 0.82, "phase": 5.8, "orbSpeed": -0.23, "hue": 0.84},
	{"ang0":  1.57, "rad": 0.44, "y0":  0.66, "scale": 0.074, "rTube": 0.095, "wSpeed": 0.96, "phase": 2.1, "orbSpeed":  0.19, "hue": 0.42},
]
# [mode, add_bg, prio_bg, def_scale, z_off, cloud_params_or_empty, add_cl, cl_extra_dict]
const ORBIT_AURAS := {
	"seraph_glyphs":         [10, true,  2, 1.12, -0.15, [36, 0.46, 0.46, -0.56, 1.44, 0.145, 0.075, 0.18, 0.14, 0.28, 0.0, 8, false], true,  {"kx_cloud_motion": 1, "kx_climb": 0.20}],
	"dmt_chrysanthemum":     [20, false, 2, 1.52, -0.14, [18, 0.42, 0.50, -0.62, 1.38, 0.070, 0.045, 0.0,  0.0,  0.32, 0.0, 0, true],  true,  {"kx_cloud_motion": 1}],
	"op_art_starburst":      [21, false, 2, 1.44, -0.14, [18, 0.36, 0.52, -0.58, 1.48, 0.060, 0.075, 0.0,  0.0,  0.20, 0.0, 3, true],  false, {"kx_cloud_motion": 1}],
	"hyperspace_tunnel":     [22, false, 2, 1.50, -0.14, [16, 0.46, 0.48, -0.58, 1.32, 0.095, 0.060, 0.0,  0.0,  0.24, 0.0, 0, true],  true,  {"kx_cloud_motion": 1}],
	"op_art_wave_star":      [23, false, 2, 1.50, -0.14, [20, 0.30, 0.50, -0.64, 1.40, 0.055, 0.045, 0.28, 0.20, 1.0,  0.0, 2, true],  true,  {"kx_cloud_motion": 2, "kx_swirl": 0.0, "kx_spread": 0.0, "kx_climb": 0.45, "kx_quad_aspect": Vector2(0.55, 1.85)}],
	"iridescent_polychrome": [25, true,  3, 1.48, -0.14, [20, 0.38, 0.52, -0.62, 1.38, 0.065, 0.065, 0.0,  0.0,  0.22, 0.0, 0, true],  true,  {"kx_cloud_motion": 1}],
	"tolling_sonic_halo":    [26, true,  3, 1.48, -0.14, [18, 0.28, 0.45, 0.05,  0.55, 0.036, 0.026, 0.22, 0.14, 1.0,  0.0, 0, true],  false, {"kx_cloud_motion": 2, "kx_swirl": 0.0, "kx_spread": 0.48, "kx_climb": 0.26}],
	"twin_wormholes":        [28, false, 2, 1.54, -0.16, [], false, {}],
	"ascendant_light_veil":  [29, true,  3, 1.48, -0.14, [], true,  {}],
	"eclipse_head_corona":   [30, false, 3, 0.58, -0.025, [], false, {}],
}

## THE NIGHTMARE URCHIN'S HEAD is a real one (krator/creature/nightmare_urchin.gd: some six hundred thorns, sockets with a depth, a mouth that opens when it
## speaks) in the place of the flat starburst and of the orb that was drawn into it. Off (the old one is back at the next dressing):
## `KCharExtraplanar.real_urchin = false`, or the switch `urchin_head` (KFxSwitch; --fx-off=urchin_head)
static var real_urchin := true
const URCHIN := "res://krator/creature/nightmare_urchin.gd"
const URCHIN_AT := Vector3(0.0, 0.098, 0.010)      # the orb's middle from the head's joint (extraplanar_wave4.py, `hc`)

static var _sh_depth: Shader = null
static var _sh_unlit_mix: Shader = null
static var _sh_unlit_add: Shader = null
static var _quad_mesh: ArrayMesh = null
static var _ground_meshes: Dictionary = {}


static func _ensure_shaders() -> void:
	if _sh_depth != null:
		return
	var src: String = TRANS_SHADER.code; var tgt := "render_mode cull_disabled, depth_draw_never, blend_mix;"
	_sh_depth = Shader.new(); _sh_depth.code = src.replace(tgt, "render_mode cull_back, depth_draw_always, blend_mix;")
	_sh_unlit_mix = Shader.new(); _sh_unlit_mix.code = src.replace(tgt, "render_mode cull_disabled, depth_draw_never, blend_mix, specular_disabled;")
	_sh_unlit_add = Shader.new(); _sh_unlit_add.code = src.replace(tgt, "render_mode cull_disabled, depth_draw_never, blend_add, specular_disabled;")

static func _s(v: Variant, def := "") -> String:
	return String(v) if v != null else def

static func _sp(sm: ShaderMaterial, d: Dictionary) -> void:
	for k in d:
		sm.set_shader_parameter(k, d[k])

static func _col_lin(val: Variant, def_hex: String) -> Vector3:
	var s := _s(val, def_hex); var c := Color(s if s != "" else def_hex).srgb_to_linear()
	return Vector3(c.r, c.g, c.b)

static func _vec3_arr(val: Variant, def_v: Vector3) -> Vector3:
	return Vector3(float(val[0]), float(val[1]), float(val[2])) if (val is Array and (val as Array).size() >= 3) else def_v

static func _phi(i: int, m: float) -> float:
	return fmod(float(i) * m, 1.0)

static func _ext_torso_id(rec: Dictionary) -> String:
	var arm = rec.get("armour")
	return _s((arm as Dictionary).get("torso")) if arm is Dictionary else ""

static func _is_float_entity(rec: Dictionary) -> bool:
	var tid := _ext_torso_id(rec)
	if not tid.begins_with("ext"):
		return false
	for tok in FLOAT_TORSOS:
		if tid.contains(tok):
			return true
	return false

static func _plane_mesh(pos: PackedVector3Array, nrm_v: Vector3, box: AABB) -> ArrayMesh:
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos; arr[Mesh.ARRAY_NORMAL] = PackedVector3Array([nrm_v, nrm_v, nrm_v, nrm_v])
	arr[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr); m.custom_aabb = box; return m

static func _get_quad_mesh() -> ArrayMesh:
	if _quad_mesh == null:
		_quad_mesh = _plane_mesh(PackedVector3Array([Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]), Vector3.BACK, AABB(Vector3(-4.0, -3.5, -4.0), Vector3(8.0, 7.5, 8.0)))
	return _quad_mesh

static func _get_ground_mesh(span: float) -> ArrayMesh:
	var key := int(roundf(span * 100.0))
	if not _ground_meshes.has(key):
		var h := span * 0.5
		_ground_meshes[key] = _plane_mesh(PackedVector3Array([Vector3(-h, 0, -h), Vector3(h, 0, -h), Vector3(h, 0, h), Vector3(-h, 0, h)]), Vector3.UP, AABB(Vector3(-h - 0.5, -0.5, -h - 0.5), Vector3(span + 1.0, 1.0, span + 1.0)))
	return _ground_meshes[key]


static func _make_cloud_mesh(count: int, fn: Callable) -> ArrayMesh:
	var pos := PackedVector3Array(); pos.resize(count * 4); var nrm := PackedVector3Array(); nrm.resize(count * 4)
	var uvs := PackedVector2Array(); uvs.resize(count * 4); var idx := PackedInt32Array(); idx.resize(count * 6)
	var c0 := PackedFloat32Array(); c0.resize(count * 16); var c1 := PackedFloat32Array(); c1.resize(count * 16)
	var corners := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]
	for i in count:
		var qd: Dictionary = fn.call(i, count); var a: Array = qd["a"]; var b: Array = qd["b"]
		for c in 4:
			var v := i * 4 + c; pos[v] = Vector3.ZERO; nrm[v] = Vector3.BACK; uvs[v] = corners[c]
			for q in 4:
				c0[v * 4 + q] = float(a[q]); c1[v * 4 + q] = float(b[q])
		idx[i * 6] = i * 4; idx[i * 6 + 1] = i * 4 + 1; idx[i * 6 + 2] = i * 4 + 2
		idx[i * 6 + 3] = i * 4; idx[i * 6 + 4] = i * 4 + 2; idx[i * 6 + 5] = i * 4 + 3
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos; arr[Mesh.ARRAY_NORMAL] = nrm; arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_CUSTOM0] = c0; arr[Mesh.ARRAY_CUSTOM1] = c1; arr[Mesh.ARRAY_INDEX] = idx
	var flags: int = (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, flags)
	m.custom_aabb = AABB(Vector3(-4.0, -3.5, -4.0), Vector3(8.0, 7.5, 8.0)); return m

static func _orbit_cloud(p: Array) -> ArrayMesh:
	return _make_cloud_mesh(int(p[0]), func(i: int, n: int) -> Dictionary:
		var sd := _phi(i, 0.6180339887); var sgn := 1.0 if (i % 2) == 0 else -1.0
		var sz := float(p[5]) + float(p[6]) * (sd if bool(p[12]) else _phi(i, 0.56984))
		var v3 := float(i % int(p[11])) if int(p[11]) > 0 else 0.0
		return {"a": [(float(i) / float(n)) * TAU, float(p[1]) + float(p[2]) * _phi(i, 0.381966), float(p[3]) + float(p[4]) * _phi(i, 0.7548776), sz], "b": [sd, float(p[7]) + float(p[8]) * sd, sgn * (float(p[9]) + float(p[10]) * sd), v3]})


static func _make_tesseract_mesh(specs: Array) -> ArrayMesh:
	var n_inst := specs.size(); var n_sides := 6
	var v_per := 32 * (n_sides * 2) + 16 * 6; var i_per := 32 * (n_sides * 6) + 16 * 24
	var pos := PackedVector3Array(); pos.resize(n_inst * v_per); var nrm := PackedVector3Array(); nrm.resize(n_inst * v_per)
	var uv1 := PackedVector2Array(); uv1.resize(n_inst * v_per); var uv2 := PackedVector2Array(); uv2.resize(n_inst * v_per)
	var end_a := PackedFloat32Array(); end_a.resize(n_inst * v_per * 4); var end_b := PackedFloat32Array(); end_b.resize(n_inst * v_per * 4)
	var tube := PackedFloat32Array(); tube.resize(n_inst * v_per * 4); var inst0 := PackedFloat32Array(); inst0.resize(n_inst * v_per * 4)
	var idx := PackedInt32Array(); idx.resize(n_inst * i_per)
	var v4_list := []; var edges := []
	for m in 16:
		v4_list.append([1.0 if (m & 1) != 0 else -1.0, 1.0 if (m & 2) != 0 else -1.0, 1.0 if (m & 4) != 0 else -1.0, 1.0 if (m & 8) != 0 else -1.0])
		for b in 4:
			if m < (m ^ (1 << b)):
				edges.append([m, m ^ (1 << b)])
	var oct_dirs := [[1.0, 0.0, 0.0], [-1.0, 0.0, 0.0], [0.0, 1.0, 0.0], [0.0, -1.0, 0.0], [0.0, 0.0, 1.0], [0.0, 0.0, -1.0]]
	var oct_faces := [[0, 2, 4], [4, 2, 1], [1, 2, 5], [5, 2, 0], [4, 3, 0], [1, 3, 4], [5, 3, 1], [0, 3, 5]]
	var vp := 0; var ip := 0
	for ti in n_inst:
		var sp: Dictionary = specs[ti]; var r_tube := float(sp.get("rTube", 0.088))
		var u1 := Vector2(float(sp["wSpeed"]), float(sp["phase"])); var u2 := Vector2(float(sp["orbSpeed"]), float(sp["hue"]))
		var in0 := [float(sp["ang0"]), float(sp["rad"]), float(sp["y0"]), float(sp["scale"])]
		for ei in 32:
			var va: Array = v4_list[edges[ei][0]]; var vb: Array = v4_list[edges[ei][1]]; var bv := vp
			for ring in 2:
				for s in n_sides:
					var phi := float(s) / float(n_sides) * TAU
					pos[vp] = Vector3.ZERO; nrm[vp] = Vector3.UP; uv1[vp] = u1; uv2[vp] = u2
					for q in 4:
						end_a[vp * 4 + q] = va[q]; end_b[vp * 4 + q] = vb[q]; inst0[vp * 4 + q] = in0[q]
					tube[vp * 4] = float(ring); tube[vp * 4 + 1] = cos(phi); tube[vp * 4 + 2] = sin(phi); tube[vp * 4 + 3] = r_tube; vp += 1
			for s2 in n_sides:
				var sn := (s2 + 1) % n_sides
				idx[ip] = bv + s2; idx[ip + 1] = bv + n_sides + s2; idx[ip + 2] = bv + n_sides + sn; ip += 3
				idx[ip] = bv + s2; idx[ip + 1] = bv + n_sides + sn; idx[ip + 2] = bv + sn; ip += 3
		for vi in 16:
			var vc: Array = v4_list[vi]; var bc := vp
			for oi in 6:
				var od: Array = oct_dirs[oi]
				pos[vp] = Vector3.ZERO; nrm[vp] = Vector3.UP; uv1[vp] = u1; uv2[vp] = u2
				for q in 4:
					end_a[vp * 4 + q] = vc[q]; end_b[vp * 4 + q] = vc[q]; inst0[vp * 4 + q] = in0[q]
				tube[vp * 4] = od[0]; tube[vp * 4 + 1] = od[1]; tube[vp * 4 + 2] = od[2]; tube[vp * 4 + 3] = -r_tube * 1.12; vp += 1
			for fi in 8:
				idx[ip] = bc + oct_faces[fi][0]; idx[ip + 1] = bc + oct_faces[fi][1]; idx[ip + 2] = bc + oct_faces[fi][2]; ip += 3
	var arr := []; arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = pos; arr[Mesh.ARRAY_NORMAL] = nrm; arr[Mesh.ARRAY_TEX_UV] = uv1; arr[Mesh.ARRAY_TEX_UV2] = uv2
	arr[Mesh.ARRAY_CUSTOM0] = end_a; arr[Mesh.ARRAY_CUSTOM1] = end_b; arr[Mesh.ARRAY_CUSTOM2] = tube; arr[Mesh.ARRAY_CUSTOM3] = inst0; arr[Mesh.ARRAY_INDEX] = idx
	var flags: int = (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM3_SHIFT)
	var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, flags)
	m.custom_aabb = AABB(Vector3(-3.0, -3.0, -3.0), Vector3(6.0, 6.0, 6.0)); return m


static func _zone_mat_sig(z: Dictionary) -> String:
	var d := z.duplicate(); d.erase("name"); d.erase("t0"); d.erase("t1"); d.erase("kinetic")
	if _s(d.get("kind"), "standard") != "light_array":
		d.erase("v0"); d.erase("v1")
	return JSON.stringify(d)


static func _add_subset_surface(dst: ArrayMesh, arrays: Array, orig_bs: Array[Array], tris: PackedInt32Array, flags_base: int) -> void:
	if tris.is_empty():
		return
	var ix: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]; var nv: int = (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
	var remap := PackedInt32Array(); remap.resize(nv); remap.fill(-1)
	var keep := PackedInt32Array(); var nix := PackedInt32Array(); nix.resize(tris.size() * 3)
	for k in tris.size():
		var t3 := tris[k] * 3
		for c in 3:
			var ov := ix[t3 + c]; var nv_i := remap[ov]
			if nv_i < 0:
				nv_i = keep.size(); remap[ov] = nv_i; keep.append(ov)
			nix[k * 3 + c] = nv_i
	var out := []; out.resize(Mesh.ARRAY_MAX)
	for a in Mesh.ARRAY_MAX:
		out[a] = nix if a == Mesh.ARRAY_INDEX else (KCharFigure._pick(arrays[a], keep, nv) if arrays[a] != null else null)
	var bs_out: Array[Array] = []
	for sh in orig_bs:
		var s_arr := []; s_arr.resize(Mesh.ARRAY_MAX)
		for a in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TANGENT]:
			if sh[a] != null:
				s_arr[a] = KCharFigure._pick(sh[a], keep, nv)
		bs_out.append(s_arr)
	var flags := flags_base | (Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS if (out[Mesh.ARRAY_BONES] != null and (out[Mesh.ARRAY_BONES] as PackedInt32Array).size() == keep.size() * 8) else 0)
	dst.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, out, bs_out, {}, flags)


static func _get_sliced(b: Dictionary, it: Dictionary, skeleton: Skeleton3D) -> Dictionary:
	if b.has("kx_sliced"):
		return b["kx_sliced"]
	var orig_mesh: ArrayMesh = b["mesh"]
	var zones: Array = (it.get("vfx", {}) as Dictionary).get("zones", [])
	if orig_mesh.get_surface_count() == 0 or zones.is_empty():
		var empty_res := {"has_zones": false, "mesh": orig_mesh, "surfs": [], "kinetics": []}
		b["kx_sliced"] = empty_res; return empty_res
	var arrays := orig_mesh.surface_get_arrays(0)
	var ix: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]; var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
	var norms = arrays[Mesh.ARRAY_NORMAL]; var uvs = arrays[Mesh.ARRAY_TEX_UV]
	var n_tris := ix.size() / 3; var nb_shapes := orig_mesh.get_blend_shape_count()
	var empty_bs: Array[Array] = []
	var all_bs: Array[Array] = orig_mesh.surface_get_blend_shape_arrays(0) if nb_shapes > 0 else empty_bs
	var kx_mesh := ArrayMesh.new(); kx_mesh.blend_shape_mode = orig_mesh.blend_shape_mode
	for s in nb_shapes:
		kx_mesh.add_blend_shape(orig_mesh.get_blend_shape_name(s))
	var flags_base := Mesh.ARRAY_CUSTOM_RG_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT if arrays[Mesh.ARRAY_CUSTOM1] != null else 0
	var claimed := PackedByteArray(); claimed.resize(n_tris); claimed.fill(0)
	var sk_groups := {}; var sk_order := []; var kin_groups := {}; var kin_order := []
	for z_raw in zones:
		var z: Dictionary = z_raw; var t0 := maxi(0, int(z.get("t0", 0))); var t1 := mini(n_tris, int(z.get("t1", 0)))
		if t1 <= t0:
			continue
		for t in range(t0, t1):
			claimed[t] = 1
		var ms := _zone_mat_sig(z)
		if z.has("kinetic"):
			var kin: Dictionary = z["kinetic"]; var ks := JSON.stringify(kin)
			if not kin_groups.has(ks):
				kin_groups[ks] = {"kin": kin, "mats": {}, "mat_order": []}; kin_order.append(ks)
			var kg: Dictionary = kin_groups[ks]
			if not kg["mats"].has(ms):
				kg["mats"][ms] = {"z": z, "tris": PackedInt32Array()}; (kg["mat_order"] as Array).append(ms)
			var kt: PackedInt32Array = kg["mats"][ms]["tris"]
			for t in range(t0, t1):
				kt.append(t)
		else:
			if not sk_groups.has(ms):
				sk_groups[ms] = {"z": z, "tris": PackedInt32Array()}; sk_order.append(ms)
			var st: PackedInt32Array = sk_groups[ms]["tris"]
			for t in range(t0, t1):
				st.append(t)
	var rem_tris := PackedInt32Array()
	for t in n_tris:
		if claimed[t] == 0:
			rem_tris.append(t)
	var surf_defs := []
	if not rem_tris.is_empty():
		_add_subset_surface(kx_mesh, arrays, all_bs, rem_tris, flags_base); surf_defs.append({"kind": "rem", "z": {"kind": "standard"}})
	for ms2 in sk_order:
		_add_subset_surface(kx_mesh, arrays, all_bs, sk_groups[ms2]["tris"], flags_base); surf_defs.append({"kind": "zone", "z": sk_groups[ms2]["z"]})
	var kin_defs := []
	for ks in kin_order:
		var kg2: Dictionary = kin_groups[ks]; var kin2: Dictionary = kg2["kin"]
		var bone_nm := _s(kin2.get("bone"), "Head"); var bi := skeleton.find_bone(bone_nm)
		if bi < 0:
			bi = maxi(0, skeleton.find_bone("Head"))
		var inv_rest := skeleton.get_bone_global_rest(bi).affine_inverse()
		var vmin := Vector3(INF, INF, INF); var vmax := Vector3(-INF, -INF, -INF)
		for ms_k in kg2["mat_order"]:
			var tr_arr: PackedInt32Array = kg2["mats"][ms_k]["tris"]
			for q in tr_arr.size():
				for c in 3:
					var vp_b := inv_rest * verts[ix[tr_arr[q] * 3 + c]]
					vmin = vmin.min(vp_b); vmax = vmax.max(vp_b)
		var pivot_local := inv_rest * _vec3_arr(kin2["center_gl"], Vector3.ZERO) if kin2.has("center_gl") else 0.5 * (vmin + vmax)
		var k_mesh := ArrayMesh.new(); var k_surfs := []
		for ms_k in kg2["mat_order"]:
			var mg: Dictionary = kg2["mats"][ms_k]; var z_k: Dictionary = mg["z"]
			if _s(z_k.get("kind")) == "light_array":
				k_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _get_quad_mesh().surface_get_arrays(0))
				var z_la := z_k.duplicate(); z_la["v0"] = 0.0; z_la["v1"] = 1.0; k_surfs.append(z_la); continue
			var tr_arr2: PackedInt32Array = mg["tris"]; var remap := {}
			var p_out := PackedVector3Array(); var n_out := PackedVector3Array(); var u_out := PackedVector2Array()
			var i_out := PackedInt32Array(); i_out.resize(tr_arr2.size() * 3)
			for q in tr_arr2.size():
				for c in 3:
					var ovi := ix[tr_arr2[q] * 3 + c]; var nvi := int(remap.get(ovi, -1))
					if nvi < 0:
						nvi = p_out.size(); remap[ovi] = nvi
						p_out.append((inv_rest * verts[ovi]) - pivot_local)
						n_out.append((inv_rest.basis * (norms[ovi] as Vector3)).normalized() if norms != null else Vector3.UP)
						u_out.append(uvs[ovi] if uvs != null else Vector2.ZERO)
					i_out[q * 3 + c] = nvi
			var ka := []; ka.resize(Mesh.ARRAY_MAX)
			ka[Mesh.ARRAY_VERTEX] = p_out; ka[Mesh.ARRAY_NORMAL] = n_out; ka[Mesh.ARRAY_TEX_UV] = u_out; ka[Mesh.ARRAY_INDEX] = i_out
			k_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ka); k_surfs.append(z_k)
		k_mesh.custom_aabb = AABB(Vector3(-2.5, -2.5, -2.5), Vector3(5.0, 5.0, 5.0))
		var ax_local := (inv_rest.basis * _vec3_arr(kin2.get("axis_gl"), Vector3.UP)).normalized() if kin2.has("axis_gl") else (inv_rest.basis * Vector3.UP).normalized()
		kin_defs.append({
			"bone_idx": bi, "bone_name": bone_nm, "mesh": k_mesh, "surfs": k_surfs, "base_pos": pivot_local, "axis": ax_local, "up_axis": (inv_rest.basis * Vector3.UP).normalized(),
			"motion": _s(kin2.get("motion"), "bob"), "speed": float(kin2.get("speed", 1.4)), "amp": float(kin2.get("amp", 0.014)), "phase": float(kin2.get("phase", 0.0)), "precess": float(kin2.get("precess", 0.08)),
		})
	var res := {"has_zones": true, "mesh": kx_mesh, "surfs": surf_defs, "kinetics": kin_defs}
	b["kx_sliced"] = res; return res


static func _make_zone_mat(src_garment: ShaderMaterial, m0: BaseMaterial3D, z: Dictionary, it: Dictionary, slot_str: String, skinned: bool, mats_out: Array) -> ShaderMaterial:
	_ensure_shaders()
	var kind := _s(z.get("kind"), "standard")
	if kind == "standard" and not _s(it.get("id")).begins_with("ext") and skinned and src_garment != null:
		return src_garment
	var sm := ShaderMaterial.new(); var is_trans := kind in ["fresnel_ghost", "neutrino_phase", "light_array"]
	if not is_trans:
		sm.shader = OPAQUE_SHADER
	elif kind == "light_array":
		sm.shader = _sh_unlit_add; sm.render_priority = 4
	elif kind == "fresnel_ghost" and bool(z.get("depth_write", false)):
		sm.shader = _sh_depth; sm.render_priority = 3
	else:
		sm.shader = TRANS_SHADER; sm.render_priority = 3
	if m0 != null:
		sm.set_shader_parameter("tex", m0.albedo_texture)
		if not is_trans:
			sm.set_shader_parameter("albedo", src_garment.get_shader_parameter("albedo") if src_garment != null else m0.albedo_color)
			if m0.normal_enabled and m0.normal_texture != null:
				_sp(sm, {"ntex": m0.normal_texture, "nscale": m0.normal_scale})
			_sp(sm, {"rough": m0.roughness, "metal": m0.metallic})
			var orm_t: Texture2D = m0.orm_texture if m0 is ORMMaterial3D else m0.roughness_texture
			if orm_t == null and m0 is StandardMaterial3D:
				orm_t = (m0 as StandardMaterial3D).metallic_texture
			if orm_t != null:
				_sp(sm, {"has_orm": true, "orm_tex": orm_t})
	if not is_trans:
		var d_col := Color(KCharFigure.SLOT_DEBUG_HEX.get(slot_str, "#FFFFFF")).srgb_to_linear()
		sm.set_shader_parameter("debug_rgb", Vector3(d_col.r, d_col.g, d_col.b))
	var no_push := (not skinned) or bool(z.get("no_push", false))
	sm.set_shader_parameter("kx_no_push", 1.0 if no_push else 0.0)
	if not no_push and src_garment != null:
		for p in PUSH_PARAMS:
			sm.set_shader_parameter(p, src_garment.get_shader_parameter(p))
	match kind:
		"standard": sm.set_shader_parameter("kx_mode", 0)
		"nebula_rift": _sp(sm, {"kx_mode": 1, "kx_col_a": _col_lin(z.get("core_color"), "#fff6d8"), "kx_col_b": _col_lin(z.get("arm_color", z.get("arm1_color")), "#7cf4ff"), "kx_col_c": _col_lin(z.get("nebula_color", z.get("arm2_color")), "#5b2cff"), "kx_col_d": _col_lin(z.get("gold_color"), "#ffb84a"), "kx_void": _col_lin(z.get("void_color"), "#020109"), "kx_center_y": float(z.get("center_y", 1.02)), "kx_scale": float(z.get("galaxy_scale", 2.8)), "kx_mirror": 1.0 if bool(z.get("mirror", false)) else 0.0})
		"fresnel_ghost": _sp(sm, {"kx_mode": 2, "kx_col_a": _col_lin(z.get("core_color"), "#0b1224"), "kx_col_b": _col_lin(z.get("rim_color"), "#6cf6ff"), "kx_col_c": _col_lin(z.get("accent_color"), "#c89bff"), "kx_opacity": float(z.get("opacity", 0.62)), "kx_power": float(z.get("power", 2.2)), "kx_gain": float(z.get("rim_gain", 1.85)), "kx_prism": float(z.get("prism", 0.0)), "kx_constellation": float(z.get("constellation", 0.0))})
		"alpha_erosion": _sp(sm, {"kx_mode": 3, "kx_col_c": _col_lin(z.get("edge_color"), "#7a42ff"), "kx_void": _col_lin(z.get("smoke_color"), "#0c0a12"), "kx_y_top": float(z.get("y_top", 0.62)), "kx_y_bot": float(z.get("y_bot", 0.04)), "kx_swirl": float(z.get("swirl", 0.0)), "kx_unlit": 1.0 if bool(z.get("unlit", false)) else 0.0})
		"accretion_disc": _sp(sm, {"kx_mode": 4, "kx_col_a": _col_lin(z.get("inner_color"), "#fff2c6"), "kx_col_d": _col_lin(z.get("mid_color"), "#d88b3c"), "kx_col_c": _col_lin(z.get("outer_color"), "#4c5eff")})
		"neutrino_phase": _sp(sm, {"kx_mode": 7, "kx_col_a": _col_lin(z.get("core_color"), "#061538"), "kx_col_b": _col_lin(z.get("cherenkov_color"), "#38f6ff"), "kx_col_c": _col_lin(z.get("muon_color"), "#2068ff"), "kx_col_d": _col_lin(z.get("tau_color"), "#b04cff"), "kx_opacity": float(z.get("opacity", 0.56)), "kx_power": float(z.get("power", 2.05)), "kx_gain": float(z.get("rim_gain", 2.15))})
		"light_array": _sp(sm, {"kx_mode": 8, "kx_billboard": 1, "kx_col_a": _col_lin(z.get("core_color"), "#eaffff"), "kx_col_b": _col_lin(z.get("primary_color"), "#3cf6ff"), "kx_col_c": _col_lin(z.get("secondary_color"), "#2874ff"), "kx_col_d": _col_lin(z.get("accent_color"), "#b458ff"), "kx_scale": float(z.get("halo_scale", 0.64)), "kx_swirl": float(z.get("spin", 1.0)), "kx_z_off": float(z.get("z_offset", -0.18)), "kx_gain": float(z.get("gain", 1.75)), "kx_v0": float(z.get("v0", 0.0)), "kx_v1": float(z.get("v1", 1.0))})
		"psychedelic_surface": _sp(sm, {"kx_mode": 24, "kx_sub_mode": float(z.get("sub_mode", 0.0)), "kx_gain": float(z.get("gain", 1.35)), "kx_scale": float(z.get("scale", 1.0)), "kx_col_d": _col_lin(z.get("trim_color"), "#ffd258")})
		"eclipse_void": _sp(sm, {"kx_mode": 31, "kx_col_b": _col_lin(z.get("rim_color"), "#ffd668"), "kx_gain": float(z.get("rim_gain", 1.75))})
		"solar_veins": _sp(sm, {"kx_mode": 32, "kx_gain": float(z.get("gain", 1.42))})
		_: _sp(sm, {"kx_mode": 5, "kx_col_a": _col_lin(z.get("color"), "#ffffff"), "kx_gain": float(z.get("gain", 1.85)), "kx_pulse": float(z.get("pulse", 0.18))})
	mats_out.append(sm); return sm


static func _spawn_mi(parent: Node3D, mesh: Mesh, sh: Shader, mode: int, sub: float, bill: int, prio: int, mats_out: Array, extra := {}) -> ShaderMaterial:
	var sm := ShaderMaterial.new(); sm.shader = sh; sm.render_priority = prio
	_sp(sm, {"kx_mode": mode, "kx_sub_mode": sub, "kx_billboard": bill, "kx_no_push": 1.0}); _sp(sm, extra)
	var mi := MeshInstance3D.new(); mi.mesh = mesh; mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; mi.material_override = sm
	parent.add_child(mi); mats_out.append(sm); return sm

static func _build_emitter(root_node: Node3D, spec: Dictionary, skeleton: Skeleton3D, mats_out: Array) -> Dictionary:
	_ensure_shaders()
	var mesh := _make_cloud_mesh(int(spec.get("count", 42)), func(i: int, n: int) -> Dictionary:
		return {"a": [1.0 - (float(i) + 0.5) / float(n), _phi(i, 0.6180339887), 0.82 + 0.38 * _phi(i, 0.381966), 1.0 if (i % 2) == 0 else -1.0], "b": [0.0, 0.0, 0.0, 0.0]})
	var holder := Node3D.new(); root_node.add_child(holder)
	_spawn_mi(holder, mesh, _sh_unlit_mix, 6, 0.0, 3, 6, mats_out, {
		"kx_cloud_motion": 0, "kx_rate": float(spec.get("rate", 0.38)), "kx_size0": float(spec.get("size0", 0.105)), "kx_size1": float(spec.get("size1", 0.330)),
		"kx_drift": _vec3_arr(spec.get("drift"), Vector3(0.24, 0.54, -0.06)), "kx_spread": float(spec.get("spread", 0.055)), "kx_opacity": float(spec.get("opacity", 0.84)),
		"kx_col_a": _col_lin(spec.get("core_color"), "#08070c"), "kx_col_b": _col_lin(spec.get("mist_color"), "#6e6c78"), "kx_col_c": _col_lin(spec.get("ember_color"), "#4c2278")})
	return {"holder": holder, "bone_idx": maxi(0, skeleton.find_bone(_s(spec.get("bone"), "Neck"))), "offset": _vec3_arr(spec.get("offset"), Vector3.ZERO)}

static func _add_ground(holder: Node3D, span: float, sh: Shader, mode: int, sub: float, mats_out: Array) -> Node3D:
	var g := Node3D.new(); holder.add_child(g); _spawn_mi(g, _get_ground_mesh(span), sh, mode, sub, 2, 1, mats_out); return g


static func _build_aura(root_node: Node3D, spec: Dictionary, skeleton: Skeleton3D, mats_out: Array) -> Dictionary:
	_ensure_shaders()
	var kind := _s(spec.get("kind")); var holder := Node3D.new(); root_node.add_child(holder)
	var b_idx := maxi(0, skeleton.find_bone(_s(spec.get("bone"), "Spine1"))); var off := _vec3_arr(spec.get("offset"), Vector3.ZERO)
	var ground_mi: Node3D = null; var q_mesh := _get_quad_mesh()
	if ORBIT_AURAS.has(kind):
		var oa: Array = ORBIT_AURAS[kind]
		var bg_ex := {"kx_scale": float(spec.get("scale", oa[3])), "kx_z_off": float(oa[4])}
		if kind == "seraph_glyphs":
			bg_ex["kx_gain"] = float(spec.get("gain", 1.05)) * 0.72
		_spawn_mi(holder, q_mesh, _sh_unlit_add if bool(oa[1]) else _sh_unlit_mix, int(oa[0]), 0.0, 1, int(oa[2]), mats_out, bg_ex)
		var ca: Array = oa[5]
		if not ca.is_empty():
			_spawn_mi(holder, _orbit_cloud(ca), _sh_unlit_add if bool(oa[6]) else _sh_unlit_mix, int(oa[0]), 1.0, 3, 5, mats_out, oa[7])
		return {"kind": kind, "holder": holder, "bone_idx": b_idx, "offset": off, "ground": null}
	match kind:
		"rainbow_aura":
			_spawn_mi(holder, q_mesh, _sh_unlit_add, 9, 0.0, 1, 2, mats_out, {"kx_scale": float(spec.get("scale", 1.12)), "kx_z_off": -0.14, "kx_gain": float(spec.get("gain", 1.35))})
			var cm := _make_cloud_mesh(28, func(i: int, n: int) -> Dictionary:
				var f := float(i) / float(n); var s := 1.0 if (i % 2) == 0 else -1.0
				return {"a": [f * TAU, 0.34 + 0.36 * _phi(i, 0.618034), -0.68 + 1.48 * _phi(i, 0.381966), 0.09 + 0.07 * _phi(i, 0.754877)], "b": [f, 0.28, s * (0.55 + 0.45 * _phi(i, 0.29)), 0.0]}
			)
			_spawn_mi(holder, cm, _sh_unlit_add, 9, 1.0, 3, 5, mats_out, {"kx_cloud_motion": 1, "kx_quad_aspect": Vector2(0.72, 1.45), "kx_climb": 0.38, "kx_rot_speed": 0.8})
		"shifting_masks":
			_spawn_mi(holder, _orbit_cloud([16, 0.42, 0.36, -0.38, 1.18, 0.145, 0.055, 0.14, 0.10, 0.30, 0.20, 3, false]), _sh_unlit_mix, 11, 0.0, 3, 5, mats_out, {"kx_cloud_motion": 1, "kx_climb": 0.14, "kx_tilt_amp": 0.16})
		"gravity_lens":
			var sc := float(spec.get("scale", 1.0)); var acc := _s(spec.get("tint")) == "accretion"
			var cg := Vector3(0.72, 0.56, 1.0) if acc else Vector3(0.48, 0.86, 1.0)
			var ca2 := Vector3(1.0, 0.72, 0.36) if acc else Vector3(0.55, 0.78, 1.0)
			var cw := Vector3(0.42, 0.92, 1.0) if acc else Vector3(0.82, 0.62, 1.0)
			_spawn_mi(holder, q_mesh, _sh_unlit_mix, 12, 0.0, 1, 1, mats_out, {"kx_scale": sc, "kx_z_off": -0.11, "kx_col_b": cg})
			_spawn_mi(holder, q_mesh, _sh_unlit_add, 12, 1.0, 1, 3, mats_out, {"kx_scale": sc, "kx_z_off": -0.09, "kx_col_c": ca2, "kx_col_d": cw})
			_spawn_mi(holder, q_mesh, _sh_unlit_add, 12, 2.0, 1, 6, mats_out, {"kx_z_off": 0.16, "kx_col_c": ca2})
		"brimstone_aura":
			_spawn_mi(holder, _orbit_cloud([22, 0.20, 0.34, -0.82, 1.45, 0.24, 0.18, 0.34, 0.18, 1.0, 0.0, 0, true]), _sh_unlit_mix, 14, 0.0, 3, 2, mats_out, {"kx_cloud_motion": 2, "kx_swirl": 1.2, "kx_spread": 0.14, "kx_climb": 0.55})
			_spawn_mi(holder, _make_cloud_mesh(38, func(i: int, n: int) -> Dictionary:
				var sd := _phi(i, 0.6180339887); var ic := 1.0 if i >= 22 else 0.0
				return {"a": [(float(i) / float(n)) * TAU, (0.28 + 0.48 * _phi(i, 0.381966)) if ic > 0.5 else (0.20 + 0.30 * _phi(i, 0.381966)), -0.88 + 1.50 * _phi(i, 0.7548776), (0.045 + 0.035 * sd) if ic > 0.5 else (0.26 + 0.16 * sd)], "b": [sd, 0.48 + 0.32 * sd, 1.0 if (i % 2) == 0 else -1.0, ic]}), _sh_unlit_add, 14, 1.0, 3, 4, mats_out, {"kx_cloud_motion": 2, "kx_swirl": 1.5, "kx_spread": 0.04, "kx_climb": 0.65, "kx_quad_aspect": Vector2(0.82, 1.65)})
			ground_mi = _add_ground(holder, 1.55, _sh_unlit_add, 14, 2.0, mats_out)
		"vox_shimmer":
			_spawn_mi(holder, q_mesh, _sh_unlit_add, 15, 0.0, 1, 3, mats_out, {"kx_scale": float(spec.get("scale", 1.16)), "kx_z_off": -0.06})
			_spawn_mi(holder, _make_cloud_mesh(30, func(i: int, n: int) -> Dictionary:
				var sd := _phi(i, 0.6180339887)
				return {"a": [(sd - 0.5) * 0.68, -0.78 + 1.56 * _phi(i, 0.381966), (_phi(i, 0.7548776) - 0.5) * 0.42, 0.08 + 0.09 * sd], "b": [sd, 1.4 + 1.6 * sd, 1.0, float(i) / float(n)]}), _sh_unlit_add, 15, 1.0, 3, 5, mats_out, {"kx_cloud_motion": 3, "kx_quad_aspect": Vector2(0.45, 1.85)})
		"obscuring_fog":
			ground_mi = _add_ground(holder, 3.4, _sh_unlit_mix, 16, 0.0, mats_out)
			_spawn_mi(holder, _make_cloud_mesh(36, func(i: int, n: int) -> Dictionary:
				var sd := _phi(i, 0.6180339887); var lw := 1.0 if i < 22 else 0.0
				return {"a": [(float(i) / float(n)) * TAU, (0.28 + 1.18 * _phi(i, 0.381966)) if lw > 0.5 else (0.22 + 0.68 * _phi(i, 0.381966)), (-0.92 + 0.62 * _phi(i, 0.7548776)) if lw > 0.5 else (-0.35 + 0.95 * _phi(i, 0.7548776)), (0.48 + 0.28 * sd) if lw > 0.5 else (0.36 + 0.22 * sd)], "b": [sd, 0.12 + 0.08 * sd, 1.0 if (i % 2) == 0 else -1.0, lw]}), _sh_unlit_mix, 16, 1.0, 3, 4, mats_out, {"kx_cloud_motion": 2, "kx_swirl": 0.55, "kx_spread": 0.26, "kx_climb": 0.18, "kx_quad_aspect": Vector2(1.45, 0.85)})
		"shadow_swarm":
			_spawn_mi(holder, q_mesh, _sh_unlit_mix, 17, 0.0, 1, 2, mats_out, {"kx_scale": float(spec.get("scale", 1.38)), "kx_quad_aspect": Vector2(0.85, 1.18), "kx_z_off": -0.10})
			_spawn_mi(holder, _make_cloud_mesh(44, func(i: int, n: int) -> Dictionary:
				var sd := _phi(i, 0.6180339887)
				return {"a": [(float(i) / float(n)) * TAU, 0.24 + 0.58 * _phi(i, 0.381966), -0.82 + 1.68 * _phi(i, 0.7548776), 0.085 + 0.075 * sd], "b": [sd, 0.28 + 0.22 * sd, 1.0 if (i % 2) == 0 else -1.0, 1.0 if i < 26 else 0.0]}), _sh_unlit_mix, 17, 1.0, 3, 5, mats_out, {"kx_cloud_motion": 2, "kx_swirl": 1.15, "kx_spread": 0.42, "kx_climb": 0.24, "kx_tilt_amp": 0.25})
		"white_tendril_flame":
			var wgain := float(spec["gain"]) * 0.48 if spec.has("gain") else 0.58
			_spawn_mi(holder, _make_cloud_mesh(32, func(i: int, n: int) -> Dictionary:
				var sd := _phi(i, 0.6180339887); var sp := 1.0 if i >= 20 else 0.0
				return {"a": [(float(i) / float(n)) * TAU, (0.24 + 0.48 * _phi(i, 0.381966)) if sp > 0.5 else (0.20 + 0.34 * _phi(i, 0.381966)), (-0.05 + 0.95 * _phi(i, 0.7548776)) if sp > 0.5 else (0.06 + 0.62 * _phi(i, 0.7548776)), (0.040 + 0.030 * sd) if sp > 0.5 else (0.22 + 0.14 * sd)], "b": [sd, 0.34 + 0.22 * sd, 1.0 if (i % 2) == 0 else -1.0, sp]}), _sh_unlit_add, 18, 0.0, 3, 5, mats_out, {"kx_cloud_motion": 2, "kx_swirl": 0.55, "kx_spread": 0.14, "kx_climb": 0.68, "kx_quad_aspect": Vector2(0.70, 2.05), "kx_gain": wgain})
			ground_mi = _add_ground(holder, 1.85, _sh_unlit_add, 18, 1.0, mats_out)
		"spiky_dark_array":
			var usc := float(spec.get("scale", 0.96))
			_spawn_mi(holder, q_mesh, _sh_unlit_mix, 19, 0.0, 1, 2, mats_out, {"kx_scale": usc * 1.08, "kx_z_off": -0.11})
			_spawn_mi(holder, q_mesh, _sh_unlit_mix, 19, 1.0, 1, 5, mats_out, {"kx_scale": usc, "kx_z_off": -0.03})
			_spawn_mi(holder, _orbit_cloud([22, 0.16, 0.42, -0.45, 0.82, 0.14, 0.12, 0.24, 0.18, 1.0, 0.0, 0, true]), _sh_unlit_mix, 19, 2.0, 3, 4, mats_out, {"kx_cloud_motion": 2, "kx_swirl": 0.45, "kx_spread": 0.18, "kx_climb": -0.22, "kx_quad_aspect": Vector2(0.55, 1.65)})
		"hologram_fracture":
			var sat_sm := ShaderMaterial.new(); sat_sm.shader = OPAQUE_SHADER; _sp(sat_sm, {"kx_mode": 33, "kx_no_push": 1.0, "kx_z_bias": -0.08})
			var sat_mi := MeshInstance3D.new(); sat_mi.mesh = _make_tesseract_mesh(TESS_SATS); sat_mi.material_override = sat_sm
			holder.add_child(sat_mi); mats_out.append(sat_sm)
			var m_spec := [{"ang0": 0.0, "rad": 0.0, "y0": 0.14, "scale": 0.34, "rTube": 0.042, "wSpeed": 0.52, "phase": 0.6, "orbSpeed": 0.12, "hue": 0.15}]
			_spawn_mi(holder, _make_tesseract_mesh(m_spec), TRANS_SHADER, 27, 0.0, 0, 2, mats_out, {"kx_z_off": -0.32})
		"solar_corona":
			_spawn_mi(holder, q_mesh, _sh_unlit_mix, 30, 1.0, 1, 2, mats_out, {"kx_scale": float(spec.get("scale", 1.62)), "kx_quad_aspect": Vector2(0.82, 1.12), "kx_z_off": -0.18})
			var spm := _make_cloud_mesh(24, func(i: int, n: int) -> Dictionary:
				var sd := _phi(i, 0.6180339887)
				return {"a": [(float(i) / float(n)) * TAU, 0.28 + 0.22 * _phi(i, 0.381966), -0.74 + 1.40 * _phi(i, 0.7548776), 0.12 + 0.10 * sd], "b": [sd, 0.30 + 0.22 * sd, 1.0 if (i % 2) == 0 else -1.0, 1.0 if i < 14 else 0.0]}
			)
			_spawn_mi(holder, spm, _sh_unlit_mix, 30, 2.0, 3, 4, mats_out, {"kx_cloud_motion": 2, "kx_swirl": 0.26, "kx_spread": 0.14, "kx_climb": 0.22, "kx_quad_aspect": Vector2(1.10, 1.30)})
			ground_mi = _add_ground(holder, 2.1, _sh_unlit_mix, 30, 3.0, mats_out)
	return {"kind": kind, "holder": holder, "bone_idx": b_idx, "offset": off, "ground": ground_mi}


static func _build_urchin_head(root_node: Node3D, spec: Dictionary, fig: KCharFigure, mi: MeshInstance3D, kinetics: Array) -> Dictionary:
	var holder := Node3D.new(); holder.name = "UrchinHead"; root_node.add_child(holder)
	var gd: GDScript = load(URCHIN); var how: Dictionary = (gd.get_script_constant_map()["HEAD"] as Dictionary).duplicate(true)
	how.merge({"auto": false, "layers": mi.layers}, true)
	if fig.crowd_lite:
		how.merge({"spines": [48, 96, 150], "hair": 12, "detail": 0.34}, true)
	var u: Node3D = gd.call("make", how); u.position = URCHIN_AT; holder.add_child(u)
	(u.get("pace") as Dictionary).merge({"gape": 10.0, "lid": 4.0, "lean": 0.8, "quake": 6.0}, true)
	for n: Node in u.find_children("*", "GeometryInstance3D", true, false):      # (its thorns throw the shadow. The rest lies in it)
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if fig._shadow_casting and String(n.name) in ["Ball", "Long", "Middle"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# what it takes the place of is not hidden but on no layer: whether it is visible says whether it is worn
	for kn in kinetics:
		if (kn as Dictionary)["src_mi"] == mi:
			kn["hid"] = true
	var was := mi.layers; mi.layers = 0
	var b_idx := maxi(0, fig.skeleton.find_bone(_s(spec.get("bone"), "Head")))
	return {"kind": "urchin_head", "holder": holder, "bone_idx": b_idx, "offset": Vector3.ZERO, "ground": null, "urchin": u, "was": was,
		"turned": fig.skeleton.get_bone_global_rest(b_idx).basis.orthonormalized().inverse()}


## the person's own mouth, its lining and its teeth (KCharFigure, _mouth_bag): the old orb was shut, but this one opens, and they were seen in it
static func _own_mouth(fig: KCharFigure, seen: bool) -> void:
	var m := fig.skeleton.get_node_or_null("MouthBag") as Node3D
	if m != null:
		m.visible = seen


static func _step_urchin_head(fig: KCharFigure, au: Dictionary, dt: float, pwr: float) -> void:
	var h: Node3D = au["holder"]; var u: Node3D = au["urchin"]
	var mi: MeshInstance3D = au["src_mi"] if is_instance_valid(au["src_mi"]) else null
	h.visible = mi != null and mi.visible
	_own_mouth(fig, not h.visible or fig.debug_mode != 0)
	if not h.visible or fig.debug_mode != 0:
		return
	if mi.layers != 0:      # (somebody has moved the whole figure to other layers)
		au["was"] = mi.layers; u.call("set_layers", mi.layers); mi.layers = 0
	var g := fig._gp(int(au["bone_idx"])); h.transform = Transform3D(g.basis.orthonormalized() * (au["turned"] as Basis), g.origin)
	var talk: float = clampf(fig.talk_open, 0.0, 1.0)
	(u.get("want") as Dictionary).merge({"lid": 0.85, "grin": 0.75, "gape": maxf(clampf(pwr, 0.0, 1.0) * 0.8, talk), "spread": 1.0, "quake": 1.0 + 2.5 * pwr, "glow": 1.0 + 0.4 * pwr}, true)
	# it looks at whoever looks at it, as far round as its own head goes
	var cam := fig.get_viewport().get_camera_3d() if fig.is_inside_tree() else null
	var there := false
	if cam != null:
		var p := u.global_transform.affine_inverse() * cam.global_position
		there = p.length() < 9.0 and absf(atan2(p.x, p.z)) < 1.7
		if there:
			u.call("attend", cam.global_position, clampf(1.0 - p.length() / 4.0, 0.0, 0.8), true)
	if not there:
		u.call("alone")
	u.call("step", dt)


static func _build_chrono_trail(fig: KCharFigure, root_node: Node3D, want: Dictionary, mats_out: Array) -> Dictionary:
	_ensure_shaders()
	var holder := Node3D.new(); root_node.add_child(holder)
	var n_bones := fig.skeleton.get_bone_count(); var lags := [4, 9, 15, 22]; var alphas := [0.46, 0.34, 0.23, 0.14]; var ghosts := []
	for g in 4:
		var g_frac := float(g) / 3.0; var sk := Skeleton3D.new()
		for b in n_bones:
			sk.add_bone(fig.skeleton.get_bone_name(b))
		for b in n_bones:
			sk.set_bone_parent(b, fig.skeleton.get_bone_parent(b)); sk.set_bone_rest(b, fig.skeleton.get_bone_rest(b))
			sk.set_bone_pose_position(b, fig.skeleton.get_bone_pose_position(b)); sk.set_bone_pose_rotation(b, fig.skeleton.get_bone_pose_rotation(b))
		holder.add_child(sk)
		var sm := ShaderMaterial.new(); sm.shader = TRANS_SHADER; sm.render_priority = 1
		_sp(sm, {"kx_mode": 13, "kx_no_push": 1.0, "kx_prism": g_frac * 0.72, "kx_gain": 1.45 - 0.30 * g_frac, "kx_opacity": alphas[g]}); mats_out.append(sm)
		for src_mi_v in want:
			var src_mi := src_mi_v as MeshInstance3D; var pt: Dictionary = src_mi.get_meta("part")
			if _s(pt.get("role")) != "armour" or src_mi.skin == null or src_mi.mesh == null or src_mi.mesh.get_surface_count() == 0:
				continue
			var g_mi := MeshInstance3D.new(); g_mi.mesh = src_mi.mesh; g_mi.skin = src_mi.skin
			g_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g_mi.material_override = sm
			var shapes: PackedInt32Array = (src_mi.get_meta("built") as Dictionary)["shapes"]
			for s in shapes.size():
				g_mi.set_blend_shape_value(s, src_mi.get_blend_shape_value(s))
			sk.add_child(g_mi); g_mi.skeleton = NodePath("..")
		ghosts.append({"skel": sk, "lag": lags[g]})
	var gear_holder := Node3D.new(); root_node.add_child(gear_holder)
	var gm := _make_cloud_mesh(26, func(i: int, _n: int) -> Dictionary:
		var sd := _phi(i, 0.6180339887)
		return {"a": [(sd - 0.5) * 0.56, -0.55 + 1.35 * _phi(i, 0.381966), -0.08 - 0.14 * sd, 0.065 + 0.065 * _phi(i, 0.7548776)], "b": [sd, 0.42 + 0.25 * sd, 1.0 if (i % 2) == 0 else -1.0, 0.0]}
	)
	_spawn_mi(gear_holder, gm, _sh_unlit_add, 34, 0.0, 3, 4, mats_out, {"kx_cloud_motion": 3, "kx_drift": Vector3(0.0, 0.10, -0.68)})
	return {"holder": holder, "gear_holder": gear_holder, "sp2_idx": maxi(0, fig.skeleton.find_bone("Spine2")), "ghosts": ghosts, "ring": [], "head_idx": 0, "accum": 0.0, "n_bones": n_bones}


static func restore_meshes(fig: KCharFigure) -> void:
	for id in fig._live:
		var mi_all: MeshInstance3D = fig._live[id]; var b_all: Dictionary = mi_all.get_meta("built")
		if mi_all.mesh != b_all["mesh"]:
			mi_all.mesh = b_all["mesh"]

static func _free_nd(nd: Variant) -> void:
	if nd != null and is_instance_valid(nd):
		var n := nd as Node3D
		if n.get_parent() != null:
			n.get_parent().remove_child(n)
		n.free()

static func clear(fig: KCharFigure) -> void:
	if fig._kx.is_empty():
		return
	var st: Dictionary = fig._kx
	for au_v in st.get("auras", []):
		var au: Dictionary = au_v
		if au.has("was") and is_instance_valid(au["src_mi"]) and (au["src_mi"] as MeshInstance3D).layers == 0:
			(au["src_mi"] as MeshInstance3D).layers = int(au["was"])
		if au.has("urchin"):
			_own_mouth(fig, true)
	_free_nd(st.get("root"))
	for att_v in st.get("atts", {}).values():
		_free_nd(att_v)
	fig._kx = {}

static func set_debug_mode(fig: KCharFigure, mode: int) -> void:
	if not fig._kx.is_empty() and fig._kx.get("root") != null and is_instance_valid(fig._kx["root"]):
		(fig._kx["root"] as Node3D).visible = (mode == 0)
		for au_v in fig._kx.get("auras", []):
			var au: Dictionary = au_v
			if au.has("was") and is_instance_valid(au["src_mi"]):
				(au["src_mi"] as MeshInstance3D).layers = int(au["was"]) if mode != 0 else 0
				_own_mouth(fig, mode != 0)


static func sync(fig: KCharFigure, want: Dictionary, w: PackedFloat64Array) -> void:
	var prev_time := float(fig._kx.get("time", 0.0))
	var pinned_pwr = fig._kx.get("pinned_power", null); var pinned_ph = fig._kx.get("pinned_phase", null)
	clear(fig)
	var any_vfx := false
	for mi_v in want:
		if fig._item_of((mi_v as MeshInstance3D).get_meta("part")).has("vfx"):
			any_vfx = true; break
	var is_ext_fig := _ext_torso_id(fig.record).begins_with("ext") or _s(fig.record.get("people")) == "extraplanar"
	if not any_vfx and not _is_float_entity(fig.record):
		return
	if is_ext_fig:
		for mi_b in want:
			var mib := mi_b as MeshInstance3D
			if _s((mib.get_meta("part") as Dictionary).get("role")) == "base":
				for s in mib.mesh.get_surface_count():
					var ov := mib.get_surface_override_material(s)
					if ov is ShaderMaterial and (ov as ShaderMaterial).shader == KCharFigure.SKIN_SHADER:
						_sp(ov as ShaderMaterial, {"albedo": Color(0.03, 0.04, 0.07, 1.0), "backlight_col": Vector3(0.01, 0.03, 0.08), "rough": 0.42})
	var root_node := Node3D.new(); root_node.name = "KExtraplanarVFX"
	root_node.visible = (fig.debug_mode == 0); fig.skeleton.add_child(root_node)
	var atts := {}; var kinetics := []; var emitters := []; var auras := []; var chrono_trails := []; var mats := []; var has_phase_fade := false
	for mi_v in want:
		var mi := mi_v as MeshInstance3D; var pt: Dictionary = mi.get_meta("part"); var it := fig._item_of(pt)
		if not it.has("vfx"):
			continue
		var vfx: Dictionary = it["vfx"]; var b: Dictionary = mi.get_meta("built")
		var orig_m0 := (b["mesh"] as ArrayMesh).surface_get_material(0) as BaseMaterial3D
		var base_gm := mi.get_surface_override_material(0) as ShaderMaterial
		var slot_s := _s(pt.get("slot")); var sliced := _get_sliced(b, it, fig.skeleton)
		if bool(sliced["has_zones"]):
			if base_gm != null:
				fig._push_mats.erase(base_gm)
			var smesh: ArrayMesh = sliced["mesh"]; mi.mesh = smesh
			if smesh.get_surface_count() > 0:
				var shapes: PackedInt32Array = b["shapes"]
				for s in shapes.size():
					mi.set_blend_shape_value(s, w[shapes[s]])
			var surfs: Array = sliced["surfs"]
			for si in surfs.size():
				var sd: Dictionary = surfs[si]; var zm := _make_zone_mat(base_gm, orig_m0, sd["z"], it, slot_s, true, mats)
				mi.set_surface_override_material(si, zm)
				if zm != base_gm and not bool(sd["z"].get("no_push", false)) and slot_s in ["torso", "legs", "feet"]:
					if base_gm != null:
						zm.set_meta("cloth", base_gm.get_meta("cloth", ""))
					fig._push_mats.append(zm)
				if zm != base_gm and zm.shader == OPAQUE_SHADER:
					fig._debug_mats.append({"mat": zm, "next_pass": null})
			for kd_v in sliced["kinetics"]:
				var kd: Dictionary = kd_v; var bi := int(kd["bone_idx"])
				if not atts.has(bi):
					var att := BoneAttachment3D.new(); att.name = "KXBone_" + _s(kd["bone_name"])
					fig.skeleton.add_child(att); att.bone_idx = bi; att.transform = fig._gp(bi); atts[bi] = att
				var pivot := Node3D.new(); pivot.position = kd["base_pos"]
				var k_mi := MeshInstance3D.new(); k_mi.mesh = kd["mesh"]
				var k_surfs: Array = kd["surfs"]; var any_op := false
				for ksi in k_surfs.size():
					var k_mat := _make_zone_mat(null, orig_m0, k_surfs[ksi], it, slot_s, false, mats)
					k_mi.set_surface_override_material(ksi, k_mat)
					if k_mat.shader == OPAQUE_SHADER:
						any_op = true; fig._debug_mats.append({"mat": k_mat, "next_pass": null})
				k_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if any_op else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				pivot.add_child(k_mi); (atts[bi] as Node3D).add_child(pivot)
				kinetics.append({"src_mi": mi, "pivot": pivot, "mesh_inst": k_mi, "base_pos": kd["base_pos"], "axis": kd["axis"], "up_axis": kd["up_axis"], "motion": kd["motion"], "speed": kd["speed"], "amp": kd["amp"], "phase": kd["phase"], "precess": kd["precess"]})
		for es_v in vfx.get("emitters", []):
			var em := _build_emitter(root_node, es_v, fig.skeleton, mats); em["src_mi"] = mi; emitters.append(em)
		for as_v in vfx.get("auras", []):
			var as_d: Dictionary = as_v; var ak := _s(as_d.get("kind"))
			if ak == "":
				continue
			if ak == "vox_shimmer":
				has_phase_fade = true
			var entry: Dictionary
			if ak == "spiky_dark_array" and _s(it.get("id")).ends_with("_urchin_head") and real_urchin and KFxSwitch.on("urchin_head"):
				entry = _build_urchin_head(root_node, as_d, fig, mi, kinetics)
			else:
				entry = _build_chrono_trail(fig, root_node, want, mats) if ak == "chrono_trail" else _build_aura(root_node, as_d, fig.skeleton, mats)
			entry["src_mi"] = mi
			if ak == "chrono_trail":
				chrono_trails.append(entry)
			else:
				auras.append(entry)
	if has_phase_fade or is_ext_fig:
		for mi_v2 in want:
			var mi2 := mi_v2 as MeshInstance3D; var pt2: Dictionary = mi2.get_meta("part")
			if _s(pt2.get("role")) != "armour":
				continue
			var it2 := fig._item_of(pt2)
			if not _s(it2.get("id")).begins_with("ext") or it2.has("vfx"):
				continue
			var orig_m2 := ((mi2.get_meta("built") as Dictionary)["mesh"] as ArrayMesh).surface_get_material(0) as BaseMaterial3D
			var base_gm2 := mi2.get_surface_override_material(0) as ShaderMaterial; var slot2 := _s(pt2.get("slot"))
			var zm2 := _make_zone_mat(base_gm2, orig_m2, {"kind": "standard"}, it2, slot2, true, mats)
			if base_gm2 != null:
				fig._push_mats.erase(base_gm2)
			mi2.set_surface_override_material(0, zm2)
			if slot2 in ["torso", "legs", "feet"]:
				if base_gm2 != null:
					zm2.set_meta("cloth", base_gm2.get_meta("cloth", ""))
				fig._push_mats.append(zm2)
			fig._debug_mats.append({"mat": zm2, "next_pass": null})
	fig._kx = {
		"root": root_node, "atts": atts, "kinetics": kinetics, "emitters": emitters, "auras": auras, "chrono": chrono_trails, "mats": mats,
		"time": prev_time, "power": 0.0, "phase": 1.0, "pinned_power": pinned_pwr, "pinned_phase": pinned_ph, "surge_peak": 0.0, "surge_hold": 0.0,
		"has_phase_fade": has_phase_fade, "is_float": _is_float_entity(fig.record),
	}
	fig._leg_caps(); fig.set_process(true); update(fig, 0.0)


static func pre_cloth(fig: KCharFigure, dt: float) -> void:
	if fig._kx.is_empty() or dt < 0.0 or not bool(fig._kx.get("is_float", false)):
		return
	var t := float(fig._kx["time"]); var J: Array = fig.skel["joints"]
	if fig._clip == "":
		fig.skeleton.set_bone_pose_position(fig._hips, fig.morph["t"][fig._hips])
		var sp0 := fig.skeleton.find_bone("Spine")
		if sp0 >= 0:
			fig.skeleton.set_bone_pose_rotation(sp0, KChar._q(J[sp0]["r"]))
	var hp := fig.skeleton.get_bone_pose_position(fig._hips)
	fig.skeleton.set_bone_pose_position(fig._hips, hp + Vector3(0.0, 0.085 + 0.042 * sin(t * 2.4), 0.0))
	var sp := fig.skeleton.find_bone("Spine")
	if sp >= 0:
		fig.skeleton.set_bone_pose_rotation(sp, (fig.skeleton.get_bone_pose_rotation(sp) * Quaternion(Vector3.RIGHT, 0.065 + 0.025 * sin(t * 1.8))).normalized())
	for bn in ["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg"]:
		var bi := fig.skeleton.find_bone(bn)
		if bi >= 0:
			fig.skeleton.set_bone_pose_rotation(bi, fig.skeleton.get_bone_pose_rotation(bi).slerp(KChar._q(J[bi]["r"]), 0.72))


static func _step_chrono(fig: KCharFigure, tr: Dictionary, step_dt: float, t: float) -> void:
	var n_bones := int(tr["n_bones"]); var ring: Array = tr["ring"]; var hips_pos := fig._gp(fig._hips).origin
	tr["accum"] = float(tr["accum"]) + step_dt
	var first_fill := ring.is_empty()
	if first_fill or float(tr["accum"]) >= 0.032:
		tr["accum"] = 0.0; var pos_snap := []; var rot_snap := []; pos_snap.resize(n_bones); rot_snap.resize(n_bones)
		for b in n_bones:
			pos_snap[b] = fig.skeleton.get_bone_pose_position(b); rot_snap[b] = fig.skeleton.get_bone_pose_rotation(b)
		if first_fill:
			for _f in 28:
				ring.append({"pos": pos_snap.duplicate(), "rot": rot_snap.duplicate(), "root": hips_pos})
			tr["head_idx"] = 0
		else:
			var hi := (int(tr["head_idx"]) + 1) % 28; tr["head_idx"] = hi; ring[hi] = {"pos": pos_snap, "rot": rot_snap, "root": hips_pos}
	(tr["gear_holder"] as Node3D).position = fig._gp(int(tr["sp2_idx"])).origin
	var ghosts: Array = tr["ghosts"]; var n_g := ghosts.size()
	for g in n_g:
		var gh: Dictionary = ghosts[g]; var sk: Skeleton3D = gh["skel"]
		var snap: Dictionary = ring[(int(tr["head_idx"]) - int(gh["lag"]) + 56) % 28]
		var s_pos: Array = snap["pos"]; var s_rot: Array = snap["rot"]
		for b in mini(n_bones, sk.get_bone_count()):
			sk.set_bone_pose_position(b, s_pos[b]); sk.set_bone_pose_rotation(b, s_rot[b])
		var slip_w := maxf(0.0, 1.0 - hips_pos.distance_to(snap["root"] as Vector3) / 0.22); var lag_f := float(g + 1) / float(n_g)
		sk.position = Vector3((-0.20 - 0.045 * sin(t * 1.5 + float(g))) * lag_f * 1.85 * slip_w, 0.028 * lag_f * slip_w, (-0.26 - 0.045 * cos(t * 1.2)) * lag_f * 1.85 * slip_w) if slip_w > 0.001 else Vector3.ZERO
		sk.rotation = Vector3(0.0, 0.11 * lag_f * slip_w * sin(t * 1.1), 0.0) if slip_w > 0.001 else Vector3.ZERO


static func update(fig: KCharFigure, dt: float) -> void:
	if fig._kx.is_empty():
		return
	var st: Dictionary = fig._kx; var step_dt := clampf(dt, 0.0, 0.1) if dt > 0.0 else 0.0
	if step_dt > 0.0:
		st["time"] = float(st["time"]) + step_dt
		if fig._clip == "" and bool(st.get("is_float", false)):
			pre_cloth(fig, step_dt); fig._cloth_step(step_dt); fig._leg_caps()
	var t := float(st["time"])
	if st["pinned_power"] != null:
		st["power"] = float(st["pinned_power"])
	else:
		var clip_pwr := 0.0; var cname := fig._clip.to_lower()
		if cname != "" and not cname.contains("idle") and not cname.contains("stand") and not cname.contains("guard") and not cname.contains("breath"):
			clip_pwr = 0.95 if (cname.contains("burst") or cname.contains("blast") or cname.contains("cast") or cname.contains("beam") or cname.contains("strike") or cname.contains("attack") or cname.contains("slash")) else 0.62
		if float(st["surge_hold"]) > 0.0:
			st["surge_hold"] = maxf(0.0, float(st["surge_hold"]) - step_dt)
		elif step_dt > 0.0:
			st["surge_peak"] = maxf(0.0, float(st["surge_peak"]) - step_dt * 1.15)
		var target_pwr := maxf(float(st["surge_peak"]), clip_pwr); var rate := 8.5 if target_pwr > float(st["power"]) else 2.6
		st["power"] = float(st["power"]) + (target_pwr - float(st["power"])) * (minf(1.0, step_dt * rate) if step_dt > 0.0 else 1.0)
	if st["pinned_phase"] != null:
		st["phase"] = float(st["pinned_phase"])
	elif bool(st["has_phase_fade"]):
		var rw := 0.5 + 0.5 * sin(t * 1.85 + 1.35); var sv := rw * rw * (3.0 - 2.0 * rw)
		st["phase"] = clampf(0.52 + 0.48 * sv + 0.05 * sin(t * 16.0) * (1.0 - absf(sv * 2.0 - 1.0)), 0.48, 1.0)
	else:
		st["phase"] = 1.0
	var pwr := float(st["power"]); var ph := float(st["phase"])
	for sm_v in st["mats"]:
		var sm := sm_v as ShaderMaterial
		sm.set_shader_parameter("kx_time", t); sm.set_shader_parameter("kx_power_use", pwr); sm.set_shader_parameter("kx_phase_fade", ph)
	var atts: Dictionary = st["atts"]
	for bi_k in atts:
		(atts[bi_k] as Node3D).transform = fig._gp(int(bi_k))
	var pwr_spd := 1.0 + 1.15 * pwr
	for kn_v in st["kinetics"]:
		var kn: Dictionary = kn_v; var src_mi: MeshInstance3D = kn["src_mi"]
		var on := is_instance_valid(src_mi) and src_mi.visible and not kn.has("hid")
		var pivot: Node3D = kn["pivot"]; var k_mi: MeshInstance3D = kn["mesh_inst"]; pivot.visible = on
		if not on:
			continue
		var motion: String = kn["motion"]; var spd := float(kn["speed"]); var amp := float(kn["amp"]); var phs := float(kn["phase"])
		var up_ax: Vector3 = kn["up_axis"]; var ax: Vector3 = kn["axis"]; var base_p: Vector3 = kn["base_pos"]
		if motion == "orbit":
			var q := Quaternion(ax, t * spd * pwr_spd + phs)
			if absf(float(kn["precess"])) > 1e-5:
				q = (Quaternion(up_ax, sin(t * 0.9 + phs) * float(kn["precess"])) * q).normalized()
			k_mi.quaternion = q; pivot.position = base_p + up_ax * (sin(t * 1.6 + phs) * amp)
		elif motion == "chorus_wave":
			pivot.position = base_p + up_ax * (sin(t * spd + phs) * amp); k_mi.quaternion = Quaternion(ax, cos(t * spd * 0.8 + phs) * 0.085)
		elif motion == "crystal_float":
			pivot.position = base_p + up_ax * (sin(t * spd + phs) * amp)
			k_mi.rotation = Vector3(sin(t * 1.1 + phs) * 0.14, t * 0.65 * (-1.0 if phs > 2.0 else 1.0) + phs, cos(t * 0.9 + phs) * 0.12)
		else:
			pivot.position = base_p + up_ax * (sin(t * spd + phs) * amp); k_mi.quaternion = Quaternion(up_ax, sin(t * 0.7 + phs) * 0.08)
	var floor_local_y := (0.018 - fig.skeleton.position.y) / maxf(fig.size, 0.1)
	for em_v in st["emitters"]:
		var em: Dictionary = em_v; var on_e := is_instance_valid(em["src_mi"]) and (em["src_mi"] as MeshInstance3D).visible
		var holder_e: Node3D = em["holder"]; holder_e.visible = on_e
		if on_e:
			holder_e.position = fig._gp(int(em["bone_idx"])).origin + (em["offset"] as Vector3)
	for au_v in st["auras"]:
		var au: Dictionary = au_v
		if au.has("urchin"):
			_step_urchin_head(fig, au, step_dt, pwr)
			continue
		var on_a := is_instance_valid(au["src_mi"]) and (au["src_mi"] as MeshInstance3D).visible
		var holder_a: Node3D = au["holder"]; holder_a.visible = on_a
		if on_a:
			var off_a: Vector3 = au["offset"]; holder_a.position = fig._gp(int(au["bone_idx"])).origin + off_a
			if au["ground"] != null:
				(au["ground"] as Node3D).position = Vector3(-off_a.x, floor_local_y - holder_a.position.y, -off_a.z)
	for ct_v in st["chrono"]:
		var ct: Dictionary = ct_v; var on_c := is_instance_valid(ct["src_mi"]) and (ct["src_mi"] as MeshInstance3D).visible
		(ct["holder"] as Node3D).visible = on_c; (ct["gear_holder"] as Node3D).visible = on_c
		if on_c:
			_step_chrono(fig, ct, step_dt, t)
