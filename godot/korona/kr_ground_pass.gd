extends RefCounted
## Dedicated Korona Multi-Province 1K-PBR Ground Shader Binder & 3D Micro-Relief Groundcover Pass
## (`godot/korona/kr_ground_pass.gd`).
##
## Upgrades both `Terrain` and `FarTerrain` onto `res://shaders/korona_ground.gdshader` with 6 verified
## hydrated 1K (`albedo + normal + roughness`) PBR material sets from `core/materials/library/`, and
## scatters station-specific 3D ground micro-relief MultiMeshes:
##   - Bevelled jointed orthoquartzite clint slabs & weathered sandstone plates (`summit`, `sima`, `silkhead`, `trench`)
##   - Raised 3D fibrous sphagnum-peat hummock cushions & twisted surface root mats (`hollow`, `planthell`, `sima`, `basin` bog, `gorge` oasis)
##   - Fallen rainforest leaf-litter clusters (`planthell`, `basin`, `sima`)
##   - Bevelled red-arkose ventifact cobbles & frost-shattered quartzite stone-ring clasts (`gorge`, `trench` east, `hoar`)

const KRand := preload("res://tests/rand/krand.gd")
const KrFlora := preload("res://korona/kr_flora.gd")
const KORONA_GROUND_SHADER := preload("res://shaders/korona_ground.gdshader")

const STATION_MODES: Dictionary = {
	"summit": 0,
	"sima": 1,
	"hollow": 2,
	"planthell": 3,
	"basin": 4,
	"gorge": 5,
	"trench": 6,
	"hoar": 7,
	"silkhead": 8,
}

var _tex_sets: Dictionary = {}
var _detail_mats: Dictionary = {}
var _detail_meshes: Dictionary = {}
var _water_shader: Shader = null


func ensure_resources(repo_root: String, tex_fn: Callable) -> void:
	if not _tex_sets.is_empty():
		return
	var lib := repo_root + "/core/materials/library/"
	for pair: Array in [
		["rock", "rock.quartzite.tepui"],
		["pave", "rock.lichen.circles"],
		["peat", "bark.coir"],
		["moss", "bark.mossy"],
		["arid", "rock.sandstone.bedded.red"],
		["scree", "rock.rubble.sturzstrom"],
	]:
		var key := str(pair[0])
		var dir := lib + str(pair[1])
		_tex_sets[key] = {
			"alb": tex_fn.call(dir + "/albedo.jpg", "albedo") as Texture2D,
			"nrm": tex_fn.call(dir + "/normal.jpg", "normal") as Texture2D,
			"rgh": tex_fn.call(dir + "/roughness.png", "data") as Texture2D,
		}

	_detail_mats["ortho_slab"] = _make_pbr_mat("pave", Color(0.25, 0.26, 0.28), 0.88, Vector3(0.45, 0.45, 0.45))
	_detail_mats["peat_hummock"] = _make_pbr_mat("moss", Color(0.26, 0.41, 0.16), 0.92, Vector3(0.65, 0.65, 0.65))
	_detail_mats["surface_root"] = _make_pbr_mat("peat", Color(0.26, 0.18, 0.11), 0.88, Vector3(0.85, 0.85, 0.85))
	_detail_mats["arkose_clast"] = _make_pbr_mat("arid", Color(0.66, 0.39, 0.24), 0.89, Vector3(0.55, 0.55, 0.55))
	_detail_mats["cryo_clast"] = _make_pbr_mat("scree", Color(0.34, 0.35, 0.38), 0.88, Vector3(0.60, 0.60, 0.60))

	_detail_meshes["ortho_slab"] = _build_bevelled_clast_mesh(Vector3(1.15, 0.22, 0.88), 0.22, 0.08, _detail_mats["ortho_slab"], 101)
	_detail_meshes["peat_hummock"] = _build_hummock_cushion_mesh(0.92, 0.30, _detail_mats["peat_hummock"], 203)
	_detail_meshes["surface_root"] = _build_twisted_root_mat_mesh(_detail_mats["surface_root"], 307)
	_detail_meshes["arkose_clast"] = _build_bevelled_clast_mesh(Vector3(0.68, 0.26, 0.52), 0.26, 0.13, _detail_mats["arkose_clast"], 409)
	_detail_meshes["cryo_clast"] = _build_bevelled_clast_mesh(Vector3(0.54, 0.20, 0.42), 0.20, 0.14, _detail_mats["cryo_clast"], 503)


func _make_pbr_mat(set_key: String, tint: Color, rough_k: float, uv_sc: Vector3) -> StandardMaterial3D:
	var ts: Dictionary = _tex_sets[set_key]
	var m := StandardMaterial3D.new()
	m.albedo_color = tint
	m.albedo_texture = ts["alb"] as Texture2D
	if ts["nrm"] != null:
		m.normal_enabled = true
		m.normal_texture = ts["nrm"] as Texture2D
		m.normal_scale = 1.05
	if ts["rgh"] != null:
		m.roughness_texture = ts["rgh"] as Texture2D
	m.roughness = rough_k
	m.metallic = 0.0
	m.metallic_specular = 0.16
	m.uv1_triplanar = true
	m.uv1_world_triplanar = true
	m.uv1_scale = uv_sc
	return m


func apply_ground_shader(
	station_id: String,
	world_root: Node3D,
	far_root: Node3D,
	sampler: RefCounted
) -> Dictionary:
	var mode := int(STATION_MODES.get(station_id, 0))
	var upgraded := 0

	# 1. Core `Terrain` mesh (`2.0 m` grid)
	var gnode: Node3D = world_root.get_meta("ground") as Node3D if (world_root != null and world_root.has_meta("ground")) else null
	var t_mi: MeshInstance3D = gnode as MeshInstance3D if gnode is MeshInstance3D else (gnode.get_node_or_null("Terrain") as MeshInstance3D if gnode != null else null)
	if t_mi != null:
		var prev_mat := t_mi.material_override as ShaderMaterial
		if prev_mat == null and t_mi.mesh != null and t_mi.mesh.get_surface_count() > 0:
			prev_mat = t_mi.mesh.surface_get_material(0) as ShaderMaterial
		var kmat := _build_korona_ground_material(mode, prev_mat, sampler, false)
		t_mi.material_override = kmat
		upgraded += 1

	# 2. Outer `FarTerrain` mesh (`32.0 m` collar + horizon)
	if far_root != null:
		var f_mi := far_root.get_node_or_null("FarTerrain") as MeshInstance3D
		if f_mi != null:
			var prev_f := f_mi.material_override as ShaderMaterial
			if prev_f == null and f_mi.mesh != null and f_mi.mesh.get_surface_count() > 0:
				prev_f = f_mi.mesh.surface_get_material(0) as ShaderMaterial
			var kfmat := _build_korona_ground_material(mode, prev_f, sampler, true)
			f_mi.material_override = kfmat
			upgraded += 1

	# 3. Rippled, depth-faded Korona tannin blackwater & alpine tarn water sheets (`Water` + `FarWater`)
	var wmat := _build_korona_water_material(station_id)
	if gnode != null:
		var w_mi := gnode.get_node_or_null("Water") as MeshInstance3D
		if w_mi != null:
			w_mi.material_override = wmat
	if world_root != null:
		for w_path_str: String in ["Water", "PageFrame/Water"]:
			var w_holder := world_root.get_node_or_null(w_path_str)
			if w_holder == null:
				continue
			for ch_w: Node in w_holder.get_children():
				var mi_w := ch_w as MeshInstance3D
				if mi_w == null or not mi_w.has_meta("krator"):
					continue
				var km: Dictionary = mi_w.get_meta("krator")
				if str(km.get("kind", "")) != "fall" and not bool(km.get("bed", false)):
					mi_w.material_override = wmat
	if far_root != null:
		var fw_mi := far_root.get_node_or_null("FarWater") as MeshInstance3D
		if fw_mi != null:
			fw_mi.material_override = wmat

	return {"ground_surfaces_upgraded": upgraded, "station_mode": mode}


func _build_korona_water_material(station_id: String) -> ShaderMaterial:
	if _water_shader == null:
		_water_shader = Shader.new()
		_water_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D depth_tex : hint_depth_texture, repeat_disable, filter_nearest;
uniform vec3 shallow_col = vec3(0.11, 0.065, 0.025);
uniform vec3 deep_col = vec3(0.018, 0.012, 0.007);
uniform float ripple_amp = 0.095;
uniform float rough_base = 0.085;

varying vec3 v_wp;

float kw_hash(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

float kw_vn(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(kw_hash(i), kw_hash(i + vec2(1.0, 0.0)), u.x),
		mix(kw_hash(i + vec2(0.0, 1.0)), kw_hash(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float kw_wave(vec2 p, float t) {
	vec2 p1 = p * 1.35 + vec2(t * 0.22, -t * 0.16);
	vec2 p2 = vec2(p.x * 0.80 - p.y * 0.60, p.x * 0.60 + p.y * 0.80) * 2.85 + vec2(-t * 0.19, t * 0.24);
	vec2 p3 = p * 6.20 + vec2(t * 0.35, t * 0.28);
	return 0.52 * kw_vn(p1) + 0.32 * kw_vn(p2) + 0.16 * kw_vn(p3);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float dist = length(v_wp - CAMERA_POSITION_WORLD);
	float fade = 1.0 - smoothstep(45.0, 260.0, dist);
	float t = TIME;
	float eps = 0.07;
	float h0 = kw_wave(v_wp.xz, t);
	float hx = kw_wave(v_wp.xz + vec2(eps, 0.0), t) - h0;
	float hz = kw_wave(v_wp.xz + vec2(0.0, eps), t) - h0;
	vec3 wn = normalize(vec3(-hx / eps * ripple_amp * fade, 1.0, -hz / eps * ripple_amp * fade));

	// Depth-based Beer-Lambert tea/mineral water absorption & soft shoreline contact
	float raw_d = texture(depth_tex, SCREEN_UV).r;
	vec4 ndc = vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
	vec4 view_bg = INV_PROJECTION_MATRIX * ndc;
	view_bg.xyz /= max(abs(view_bg.w), 1e-6);
	float water_d = max(0.0, (-view_bg.z) - (-VERTEX.z));

	float d_absorb = 1.0 - exp(-water_d * 2.1);
	float shore_alpha = smoothstep(0.0, 0.16, water_d);
	vec3 wcol = mix(shallow_col, deep_col, clamp(d_absorb, 0.0, 1.0));

	vec3 v_dir = normalize(CAMERA_POSITION_WORLD - v_wp);
	float fres = pow(1.0 - clamp(dot(wn, v_dir), 0.0, 1.0), 4.0);

	ALBEDO = wcol;
	NORMAL = normalize((VIEW_MATRIX * vec4(wn, 0.0)).xyz);
	ROUGHNESS = mix(rough_base, 0.18, 1.0 - fade);
	METALLIC = 0.0;
	SPECULAR = mix(0.28, 0.52, fres);
	ALPHA = clamp(mix(0.68, 0.96, max(d_absorb, fres * 0.75)) * mix(0.35, 1.0, shore_alpha), 0.0, 0.98);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = _water_shader
	var shallow := Vector3(0.11, 0.062, 0.022) # humic amber-tea blackwater (`summit`, `sima`, `hollow`, `planthell`)
	var deep := Vector3(0.016, 0.011, 0.006)
	var amp := 0.085
	match station_id:
		"basin":
			shallow = Vector3(0.055, 0.105, 0.092)
			deep = Vector3(0.014, 0.036, 0.042)
			amp = 0.105
		"gorge":
			shallow = Vector3(0.065, 0.095, 0.072)
			deep = Vector3(0.018, 0.032, 0.026)
			amp = 0.075
		"hoar":
			shallow = Vector3(0.065, 0.125, 0.155)
			deep = Vector3(0.016, 0.042, 0.062)
			amp = 0.070
	sm.set_shader_parameter("shallow_col", shallow)
	sm.set_shader_parameter("deep_col", deep)
	sm.set_shader_parameter("ripple_amp", amp)
	sm.set_shader_parameter("rough_base", 0.085)
	return sm


func _build_korona_ground_material(
	mode: int,
	prev_mat: ShaderMaterial,
	sampler: RefCounted,
	is_far: bool
) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = KORONA_GROUND_SHADER
	sm.set_shader_parameter("station_mode", mode)
	sm.set_shader_parameter("use_vc", true)

	for sk: String in ["rock", "pave", "peat", "moss", "arid", "scree"]:
		var ts: Dictionary = _tex_sets[sk]
		sm.set_shader_parameter(sk + "_alb", ts["alb"])
		sm.set_shader_parameter(sk + "_nrm", ts["nrm"])
		sm.set_shader_parameter(sk + "_rgh", ts["rgh"])

	if prev_mat != null:
		for pname: String in [
			"has_nc_tex", "normal_cav_tex", "nc_box", "nc_dims",
			"has_far_col_tex", "far_col_tex", "far_col_box",
		]:
			var pv: Variant = prev_mat.get_shader_parameter(pname)
			if pv != null:
				sm.set_shader_parameter(pname, pv)
	elif not is_far and sampler != null and sampler.has_method("build_core_nc_texture"):
		var nc_tex: ImageTexture = sampler.call("build_core_nc_texture")
		if nc_tex != null:
			sm.set_shader_parameter("has_nc_tex", true)
			sm.set_shader_parameter("normal_cav_tex", nc_tex)
			sm.set_shader_parameter("nc_box", Vector4(
				float(sampler.get("c_x0")),
				float(sampler.get("c_z0")),
				1.0 / maxf(float(sampler.get("c_step")), 0.5),
				0.0
			))
			sm.set_shader_parameter("nc_dims", Vector2(float(sampler.get("c_nx")), float(sampler.get("c_nz"))))
	return sm


func scatter_ground_micro_relief(
	parent: Node3D,
	station_id: String,
	sampler: RefCounted,
	cam_2d: Vector2
) -> int:
	if parent == null or sampler == null:
		return 0
	var rng := KRand.Stream.new(0x4B524744 + station_id.hash())
	var grp := Node3D.new()
	grp.name = "KoronaDedicatedGroundRelief"
	parent.add_child(grp)

	var bufs := {
		"ortho_slab": [],
		"peat_hummock": [],
		"surface_root": [],
		"arkose_clast": [],
		"cryo_clast": [],
	}

	var total := 0
	var n_samples := 280
	for _i: int in range(n_samples):
		# Concentrate 65% of micro-relief within 115 m of hero vantage and 35% across the full 240 m station
		var near_bias := rng.next() < 0.65
		var ang := rng.next() * TAU
		var rad := (4.5 + sqrt(rng.next()) * 108.0) if near_bias else (12.0 + sqrt(rng.next()) * 215.0)
		var c_orig := cam_2d if near_bias else Vector2.ZERO
		var wx := clampf(c_orig.x + cos(ang) * rad, -232.0, 232.0)
		var wz := clampf(c_orig.y + sin(ang) * rad, -232.0, 232.0)
		if Vector2(wx, wz).distance_to(cam_2d) < 3.2:
			continue

		var th := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		if not is_finite(th) or (is_finite(wh) and wh > th - 0.06):
			continue
		var sl := float(sampler.call("slope_deg", wx, wz)) if sampler.has_method("slope_deg") else 0.0
		if sl > 26.0:
			continue

		var kind := ""
		var sc := 0.75 + rng.next() * 0.65
		var sink := 0.04
		match station_id:
			"summit", "silkhead":
				var gcol: Color = sampler.call("ground_color_linear", wx, wz)
				if (gcol.g - gcol.b) > 0.02:
					kind = "peat_hummock"
					sink = 0.06
				else:
					kind = "ortho_slab"
					sc = 0.80 + rng.next() * 0.85
					sink = 0.07
			"sima":
				kind = "ortho_slab" if th > 1835.0 else ("peat_hummock" if rng.next() < 0.72 else "surface_root")
				sink = 0.06
			"hollow":
				var gcol_h: Color = sampler.call("ground_color_linear", wx, wz)
				if gcol_h.r > 0.15 and gcol_h.b > 0.12:
					kind = "ortho_slab" # bevelled stepping slab along safe Ham causeway
					sc = 0.65 + rng.next() * 0.35
				else:
					kind = "peat_hummock"
					sc = 0.85 + rng.next() * 0.75
				sink = 0.06
			"planthell":
				if Vector2(wx + 56.0, wz - 62.0).length() < 22.0:
					continue
				if Vector2(wx + 255.0, wz + 245.0).length() < 245.0:
					kind = "cryo_clast"
					sc = 0.90 + rng.next() * 0.95
				else:
					kind = "surface_root" if rng.next() < 0.52 else "peat_hummock"
					sc = 0.85 + rng.next() * 0.65
				sink = 0.05
			"basin":
				if Vector2(wx + 96.0, wz - 78.0).length() < 48.0:
					kind = "peat_hummock"
				elif th < 380.2:
					kind = "ortho_slab"
					sc = 0.55 + rng.next() * 0.45
				else:
					if rng.next() < 0.45:
						continue
					kind = "surface_root"
					sc = 0.65 + rng.next() * 0.45
				sink = 0.06
			"gorge":
				if Vector2(wx - 10.0, wz + 12.0).length() < 40.0:
					kind = "peat_hummock"
				else:
					kind = "arkose_clast"
					sc = 0.75 + rng.next() * 0.95
				sink = 0.06
			"trench":
				var r_x := 18.0 * sin(wz * 0.011)
				var dx := wx - r_x
				if absf(dx) < 26.0:
					kind = "ortho_slab"
					sc = 0.70 + rng.next() * 0.65
				elif dx < -26.0:
					kind = "peat_hummock"
				else:
					kind = "arkose_clast"
				sink = 0.06
			"hoar":
				var gcol_hr: Color = sampler.call("ground_color_linear", wx, wz)
				if gcol_hr.b > 0.52:
					continue # keep snow drifts clean
				kind = "cryo_clast"
				sc = 0.70 + rng.next() * 0.85
				sink = 0.05

		if kind == "":
			continue
		var nrm: Vector3 = sampler.call("terrain_normal", wx, wz, 1.5) if sampler.has_method("terrain_normal") else Vector3.UP
		var up := nrm.normalized() if nrm.length_squared() > 0.01 else Vector3.UP
		var yaw := rng.next() * TAU
		var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
		var right := up.cross(fwd)
		right = right.normalized() if right.length_squared() > 1e-4 else Vector3.RIGHT
		fwd = right.cross(up).normalized()
		var bas := Basis(right * sc, up * (sc * (0.85 + rng.next() * 0.3)), fwd * sc)
		(bufs[kind] as Array).append(Transform3D(bas, Vector3(wx, th - sink, wz)))
		total += 1

	for k: String in bufs.keys():
		var arr_xf: Array = bufs[k]
		if arr_xf.is_empty() or not _detail_meshes.has(k):
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _detail_meshes[k] as Mesh
		mm.instance_count = arr_xf.size()
		for idx: int in range(arr_xf.size()):
			mm.set_instance_transform(idx, arr_xf[idx] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("MM_Ground_" + k).validate_node_name()
		mmi.multimesh = mm
		grp.add_child(mmi)
	return total


# ==============================================================================
# HIGH-DETAIL BEVELLED CLAST, SPHAGNUM HUMMOCK & SURFACE ROOT-MAT MESH BUILDERS
# ==============================================================================

static func _build_bevelled_clast_mesh(
	half_ext: Vector3,
	bevel_frac: float,
	disp_amp: float,
	mat: Material,
	seed_i: int
) -> ArrayMesh:
	# Chamfer-bevelled superellipsoid rock slab/clast (`24 x 14` grid) with flat cleaved top/sides
	# and smooth rounded-chamfer edges (`p = 3.6` superquadric + 3D rock fracture displacement).
	var nu := 24
	var nv := 14
	var exp_p := clampf(2.2 + (1.0 - bevel_frac) * 3.2, 2.4, 5.2)
	var p_inv := 2.0 / exp_p
	var rings: Array = []
	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv)
		var phi := lerpf(-PI * 0.48, PI * 0.5, v)
		var cp := cos(phi)
		var sp := sin(phi)
		var sy := signf(sp) * pow(maxf(absf(sp), 1e-4), p_inv)
		var r_lat := pow(maxf(absf(cp), 1e-4), p_inv)
		var row: Array[Vector3] = []
		for iu: int in range(nu + 1):
			var u_mod := iu % nu
			var th := float(u_mod) / float(nu) * TAU
			var ct := cos(th)
			var st_a := sin(th)
			var sx := signf(ct) * pow(maxf(absf(ct), 1e-4), p_inv) * r_lat
			var sz := signf(st_a) * pow(maxf(absf(st_a), 1e-4), p_inv) * r_lat
			var n1 := KRand.unit(KRand._hash3(seed_i, iv * 31 + u_mod, 7, 13)) - 0.5
			var n2 := sin(th * 3.0 + float(seed_i) * 0.7) * 0.35 + cos(phi * 4.0 - th * 2.0) * 0.25
			var warp := 1.0 + disp_amp * (n1 * 0.65 + n2 * 0.35)
			var pt := Vector3(sx * half_ext.x * warp, (sy * 0.5 + 0.5) * (half_ext.y * 2.0), sz * half_ext.z * warp)
			row.append(pt)
		rings.append(row)
	return _commit_grid_mesh(rings, nu, nv, mat)


static func _build_hummock_cushion_mesh(rad: float, h_m: float, mat: Material, seed_i: int) -> ArrayMesh:
	var nu := 32
	var nv := 14
	var rings: Array = []
	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv)
		var phi := v * PI * 0.5
		var r_k := cos(phi)
		var y_k := sin(phi)
		var row: Array[Vector3] = []
		for iu: int in range(nu + 1):
			var u_mod := iu % nu
			var th := float(u_mod) / float(nu) * TAU
			var lobe := 1.0 + 0.12 * sin(th * 5.0 + float(seed_i)) + 0.07 * cos(th * 3.0 - v * 2.5) + 0.035 * sin(th * 9.0 + v * 4.0)
			var tuft := 0.016 * sin(th * 11.0 + v * 6.0 + float(seed_i)) * sin(v * PI)
			var px := cos(th) * rad * r_k * lobe
			var pz := sin(th) * rad * 0.88 * r_k * lobe
			var py := h_m * pow(maxf(y_k, 0.0), 0.78) + tuft - (1.0 - v) * 0.045
			row.append(Vector3(px, py, pz))
		rings.append(row)
	return _commit_grid_mesh(rings, nu, nv, mat)


static func _build_twisted_root_mat_mesh(mat: Material, seed_i: int) -> ArrayMesh:
	# 3 diverging sinuate buttress/bog surface roots merged into one smooth ArrayMesh
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for bi: int in range(3):
		var base_a := float(bi) * (TAU / 3.0) + float(seed_i % 7) * 0.25
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for s: int in range(9):
			var u := float(s) / 8.0
			var dist := u * 1.45
			var wig := sin(u * PI * 2.2 + float(bi) * 1.7) * 0.18 * u
			var ang := base_a + wig
			var py := lerpf(0.11, -0.04, u * u) + sin(u * PI) * 0.04
			pts.append(Vector3(cos(ang) * dist, py, sin(ang) * dist))
			rads.append(lerpf(0.095, 0.022, u))
		_append_tube_chain(st, pts, rads, 10)
	st.generate_normals()
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


static func _append_tube_chain(st: SurfaceTool, pts: Array[Vector3], rads: Array[float], segs: int) -> void:
	var rings: Array = []
	for i: int in range(pts.size()):
		var tang: Vector3
		if i == 0:
			tang = (pts[1] - pts[0]).normalized()
		elif i == pts.size() - 1:
			tang = (pts[i] - pts[i - 1]).normalized()
		else:
			tang = (pts[i + 1] - pts[i - 1]).normalized()
		if tang.length_squared() < 1e-4:
			tang = Vector3.FORWARD
		var up_ref := Vector3.UP if absf(tang.y) < 0.92 else Vector3.RIGHT
		var side := up_ref.cross(tang).normalized()
		var nrm_up := tang.cross(side).normalized()
		var r := rads[i]
		var ring: Array = []
		for s: int in range(segs + 1):
			var a := float(s % segs) / float(segs) * TAU
			var dir := side * cos(a) + nrm_up * sin(a)
			ring.append([pts[i] + dir * r, dir, Vector2(float(s) / float(segs), float(i) * 0.35), Color.WHITE])
		rings.append(ring)
	for i2: int in range(rings.size() - 1):
		for s2: int in range(segs):
			KrFlora._tri(st, rings[i2][s2], rings[i2 + 1][s2], rings[i2][s2 + 1])
			KrFlora._tri(st, rings[i2][s2 + 1], rings[i2 + 1][s2], rings[i2 + 1][s2 + 1])


static func _commit_grid_mesh(rings: Array, nu: int, nv: int, mat: Material) -> ArrayMesh:
	var nrm_grid: Array = []
	for iv: int in range(nv + 1):
		var nrow: Array[Vector3] = []
		var iv_m := maxi(0, iv - 1)
		var iv_p := mini(nv, iv + 1)
		for iu: int in range(nu + 1):
			var u_mod := iu % nu
			var u_m := (u_mod - 1 + nu) % nu
			var u_p := (u_mod + 1) % nu
			var du := (rings[iv][u_p] as Vector3) - (rings[iv][u_m] as Vector3)
			var dv := (rings[iv_p][u_mod] as Vector3) - (rings[iv_m][u_mod] as Vector3)
			var n := dv.cross(du)
			if n.length_squared() < 1e-8:
				n = Vector3.UP
			else:
				n = n.normalized()
			nrow.append(n)
		nrm_grid.append(nrow)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iv2: int in range(nv):
		for iu2: int in range(nu):
			var p00: Vector3 = rings[iv2][iu2]
			var p10: Vector3 = rings[iv2][iu2 + 1]
			var p01: Vector3 = rings[iv2 + 1][iu2]
			var p11: Vector3 = rings[iv2 + 1][iu2 + 1]
			var a00 := [p00, nrm_grid[iv2][iu2], Vector2(p00.x, p00.z) * 0.5, Color.WHITE]
			var a10 := [p10, nrm_grid[iv2][iu2 + 1], Vector2(p10.x, p10.z) * 0.5, Color.WHITE]
			var a01 := [p01, nrm_grid[iv2 + 1][iu2], Vector2(p01.x, p01.z) * 0.5, Color.WHITE]
			var a11 := [p11, nrm_grid[iv2 + 1][iu2 + 1], Vector2(p11.x, p11.z) * 0.5, Color.WHITE]
			KrFlora._tri(st, a00, a10, a01)
			KrFlora._tri(st, a10, a11, a01)
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am
