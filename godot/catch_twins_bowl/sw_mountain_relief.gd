extends RefCounted
## SE OUTER WALL & STALKER RANGE / GATE NEAR-MID-FAR MOUNTAINOUS RELIEF PASS
## (`godot/catch_twins_bowl/sw_mountain_relief.gd`).
##
## Upgrades all 7 `seouterwall` stations (`babalhawa`, `gatetarn`, `ambertarn`, `mirrorscarp`,
## `jadecrest`, `coppertarn`, `crest`) and all 4 `stalker-gate` stations (`defiles`, `gatehouse`,
## `north-col`, `vapora`) with 3-tier Near / Mid / Far 1K-PBR cordilleran mountain architecture:
##   - Near (0-90 m)   : Grounded angular frost-riven felsenmeer boulder fields, moraine ridges,
##                       talus scree blocks (deeply seated, zero floating rocks) & aufeis shore ice.
##   - Mid (90-450 m)  : Deeply rooted (-1.25*ry plinth) multi-arête cordilleran massifs with
##                       couloir-and-ledge 1K snow/rime shader (zero sugarloaf cones, zero floating
##                       snow shells!), Twin Godsgate tibasalt vs megabreccia Gate-Pylons, 150 m
##                       polished black `rock.pseudotachylite.mirror` fault-mirror wall (`mirrorscarp`),
##                       fluted `rock.limestone.karst` amphitheatre & cave resurgence cascade (`jadecrest`),
##                       malachite/azurite copper-skarn headwall & waterfall (`coppertarn`),
##                       titanium-basalt & orange palagonite cirque & Gate-Bell waterfall (`gatetarn`),
##                       stepped amber-opaline sinter terraces (`ambertarn`, `vapora`), and sheer
##                       strike-slip columnar/gneiss ramparts (`defiles`, `gatehouse`, `north-col`).
##   - Far (450-1650 m): Rime-and-couloir-snow cordilleran mountain horns & horst peaks framing the
##                       far skyline.

const CtbLiving := preload("res://catch_twins_bowl/ctb_caravans_and_fauna.gd")
const OhSereneFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const KRand := preload("res://tests/rand/krand.gd")

const CORDILLERAN_ROCK_SHADER_CODE := """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D rock_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_rough : filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D snow_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_rock_normal = false;
uniform bool has_rock_rough = false;
uniform bool has_snow_tex = false;

uniform vec3 rock_tint : source_color = vec3(0.66, 0.63, 0.59);
uniform vec3 strata_dark : source_color = vec3(0.32, 0.31, 0.30);
uniform float base_rough = 0.82;
uniform float base_metal = 0.04;
uniform float tri_scale = 0.052;
uniform float snow_amount = 1.0;

varying vec3 v_wpos;
varying vec3 v_wnrm;

vec4 tri_sample(sampler2D tex, vec3 p, vec3 w, float sc) {
	vec3 q = p * sc;
	return texture(tex, q.zy) * w.x + texture(tex, q.xz) * w.y + texture(tex, q.xy) * w.z;
}

void vertex() {
	v_wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wnrm = normalize((MODEL_NORMAL_MATRIX * NORMAL));
}

void fragment() {
	vec3 wn = normalize(v_wnrm);
	vec3 tw = pow(abs(wn), vec3(4.0));
	tw /= max(tw.x + tw.y + tw.z, 1e-4);

	// Dual-scale world-triplanar rock sampling (19 m geological blocks + 4.5 m close clasts -> never stretched!)
	vec3 r_mac = tri_sample(rock_albedo, v_wpos, tw, tri_scale).rgb;
	vec3 r_fin = tri_sample(rock_albedo, v_wpos + vec3(11.3, 4.7, 8.1), tw, tri_scale * 4.1).rgb;
	vec3 r_col = mix(r_mac, r_mac * (0.68 + 0.64 * r_fin), 0.55) * rock_tint;

	// Dipped alpine structural strata bands & darker recessed couloirs (`COLOR.g` = couloir depth)
	float dip = v_wpos.y * 0.075 + v_wpos.x * 0.012 - v_wpos.z * 0.009 + r_mac.g * 1.4;
	float band = 0.5 + 0.5 * sin(dip * 3.14159);
	r_col = mix(r_col, r_col * strata_dark * 1.85, smoothstep(0.62, 0.92, band) * 0.45);
	r_col *= mix(1.06, 0.74, COLOR.g);

	float rgh = base_rough;
	if (has_rock_rough) {
		rgh = clamp(base_rough * (0.72 + 0.52 * tri_sample(rock_rough, v_wpos, tw, tri_scale * 2.2).r), 0.12, 0.98);
	}

	// Couloir, ledge & high-arête alpine snow/rime accumulation (`COLOR.r` = height snowline, `COLOR.g` = couloir gully)
	float ledge = smoothstep(0.26, 0.68, wn.y);
	float couloir_snow = COLOR.g * smoothstep(0.18, 0.75, COLOR.r + 0.25) * smoothstep(-0.05, 0.42, wn.y);
	float crest_snow = smoothstep(0.46, 0.84, COLOR.r + ledge * 0.34 + (r_fin.r - 0.5) * 0.22);
	float sw = clamp(max(couloir_snow * 0.92, crest_snow * (0.38 + 0.62 * ledge)) * snow_amount, 0.0, 1.0);

	if (sw > 0.01) {
		vec3 s_col = vec3(0.90, 0.94, 0.99);
		if (has_snow_tex) {
			s_col *= (0.86 + 0.24 * tri_sample(snow_albedo, v_wpos, tw, 0.085).rgb);
		}
		r_col = mix(r_col, s_col, sw);
		rgh = mix(rgh, 0.44, sw);
	}

	if (has_rock_normal) {
		vec3 nt = tri_sample(rock_normal, v_wpos, tw, tri_scale * 2.4).rgb * 2.0 - 1.0;
		vec3 wn_pert = normalize(wn + vec3(nt.x * (tw.y + tw.z), nt.y * (tw.x + tw.z), nt.x * tw.x + nt.y * tw.y) * mix(0.55, 0.18, sw));
		if (!FRONT_FACING) wn_pert = -wn_pert;
		NORMAL = normalize((VIEW_MATRIX * vec4(wn_pert, 0.0)).xyz);
	} else if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}

	ALBEDO = r_col;
	ROUGHNESS = rgh;
	METALLIC = base_metal * (1.0 - sw);
	SPECULAR = mix(0.42, 0.54, sw);
}
"""

var _mats: Dictionary = {}
var _mtn_mats: Dictionary = {}
var _mtn_shader: Shader = null
var _boulder_meshes: Array = []


static func _find_tex(folder: String, tex_fn: Callable, cands: Array, role: String) -> Texture2D:
	for c_v: Variant in cands:
		var p := folder + String(c_v)
		if FileAccess.file_exists(p):
			var t: Texture2D = tex_fn.call(p, role)
			if t != null:
				return t
	return null


func _make_cordilleran_mat(
	folder: String,
	snow_folder: String,
	tex_fn: Callable,
	tint: Color,
	strata_dk: Color,
	rough: float,
	snow_amt: float,
	tri_sc: float = 0.052
) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = _mtn_shader
	var alb := _find_tex(folder, tex_fn, ["/albedo.png", "/albedo.jpg", "/albedo.webp", "/color.jpg", "/color.png"], "albedo")
	var nrm := _find_tex(folder, tex_fn, ["/normal.png", "/normal.jpg", "/normal.webp"], "normal")
	var rgh := _find_tex(folder, tex_fn, ["/roughness.png", "/roughness.jpg", "/roughness.webp"], "data")
	var snw := _find_tex(snow_folder, tex_fn, ["/albedo.png", "/albedo.jpg", "/albedo.webp", "/color.jpg"], "albedo")
	if alb != null:
		sm.set_shader_parameter("rock_albedo", alb)
	if nrm != null:
		sm.set_shader_parameter("rock_normal", nrm)
		sm.set_shader_parameter("has_rock_normal", true)
	if rgh != null:
		sm.set_shader_parameter("rock_rough", rgh)
		sm.set_shader_parameter("has_rock_rough", true)
	if snw != null:
		sm.set_shader_parameter("snow_albedo", snw)
		sm.set_shader_parameter("has_snow_tex", true)
	sm.set_shader_parameter("rock_tint", Vector3(tint.r, tint.g, tint.b))
	sm.set_shader_parameter("strata_dark", Vector3(strata_dk.r, strata_dk.g, strata_dk.b))
	sm.set_shader_parameter("base_rough", rough)
	sm.set_shader_parameter("tri_scale", tri_sc)
	sm.set_shader_parameter("snow_amount", snow_amt)
	return sm


func ensure_assets(lib_dir: String, tex_fn: Callable) -> void:
	if not _mats.is_empty():
		return
	_mtn_shader = Shader.new()
	_mtn_shader.code = CORDILLERAN_ROCK_SHADER_CODE

	var snow_dir := lib_dir + ("ground.snow011" if DirAccess.dir_exists_absolute(lib_dir + "ground.snow011") else "ice.glacier")

	# Standard 1K PBR materials for near boulders, terraces & mirror fault-scarp
	_mats["megabreccia"] = CtbLiving._make_pbr(lib_dir + "rock.megabreccia", tex_fn, Color(0.68, 0.65, 0.61), 0.84, 0.04, Vector3(0.14, 0.14, 0.14), true)
	_mats["tibasalt"] = CtbLiving._make_pbr(lib_dir + "rock.basalt.titanium", tex_fn, Color(0.42, 0.45, 0.50), 0.78, 0.06, Vector3(0.14, 0.14, 0.14), true)
	_mats["palagonite"] = CtbLiving._make_pbr(lib_dir + "rock.sandstone.bedded.red", tex_fn, Color(0.84, 0.50, 0.24), 0.82, 0.02, Vector3(0.14, 0.14, 0.14), true)
	_mats["columnar"] = CtbLiving._make_pbr(lib_dir + "rock.columnar", tex_fn, Color(0.40, 0.43, 0.48), 0.76, 0.06, Vector3(0.14, 0.14, 0.14), true)
	_mats["karst"] = CtbLiving._make_pbr(lib_dir + "rock.limestone.karst", tex_fn, Color(0.86, 0.85, 0.80), 0.76, 0.02, Vector3(0.12, 0.12, 0.12), true)
	_mats["malachite"] = CtbLiving._make_pbr(lib_dir + "rock.malachite", tex_fn, Color(0.38, 0.78, 0.60), 0.48, 0.12, Vector3(0.18, 0.18, 0.18), true)
	_mats["turquoise"] = CtbLiving._make_pbr(lib_dir + "rock.turquoise.vein", tex_fn, Color(0.40, 0.74, 0.84), 0.46, 0.10, Vector3(0.18, 0.18, 0.18), true)
	_mats["sinter_amber"] = CtbLiving._make_pbr(lib_dir + "ground.sinter.opaline", tex_fn, Color(0.94, 0.78, 0.52), 0.42, 0.04, Vector3(0.22, 0.22, 0.22), true)
	_mats["sinter_white"] = CtbLiving._make_pbr(lib_dir + "ground.sinter.opaline", tex_fn, Color(0.95, 0.94, 0.90), 0.40, 0.04, Vector3(0.22, 0.22, 0.22), true)

	# Dielectric dark obsidian-pseudotachylite fault-mirror (`metallic = 0.12` + `clearcoat` -> jet-black polished glass, NOT baby-blue sky chrome!)
	var mirror_dir := lib_dir + ("rock.pseudotachylite.mirror" if DirAccess.dir_exists_absolute(lib_dir + "rock.pseudotachylite.mirror") else "rock.hematite.mirror")
	var fmirror := CtbLiving._make_pbr(mirror_dir, tex_fn, Color(0.15, 0.17, 0.21), 0.15, 0.14, Vector3(0.08, 0.08, 0.08), true)
	fmirror.clearcoat_enabled = true
	fmirror.clearcoat_roughness = 0.09
	fmirror.cull_mode = BaseMaterial3D.CULL_BACK
	_mats["fault_mirror"] = fmirror

	# Cordilleran multi-scale triplanar + couloir-snow mountain massif materials (zero floating white snowcap shells!)
	var gran_dir := lib_dir + ("rock.granite.tor" if DirAccess.dir_exists_absolute(lib_dir + "rock.granite.tor") else "rock.megabreccia")
	_mtn_mats["megabreccia"] = _make_cordilleran_mat(gran_dir, snow_dir, tex_fn, Color(0.62, 0.59, 0.55), Color(0.26, 0.25, 0.27), 0.84, 1.0, 0.048)
	_mtn_mats["tibasalt"] = _make_cordilleran_mat(lib_dir + "rock.basalt.titanium", snow_dir, tex_fn, Color(0.42, 0.45, 0.50), Color(0.18, 0.20, 0.24), 0.78, 0.95, 0.052)
	_mtn_mats["palagonite"] = _make_cordilleran_mat(lib_dir + "rock.sandstone.bedded.red", snow_dir, tex_fn, Color(0.80, 0.48, 0.24), Color(0.38, 0.20, 0.12), 0.82, 0.22, 0.058)
	_mtn_mats["columnar"] = _make_cordilleran_mat(lib_dir + "rock.columnar", snow_dir, tex_fn, Color(0.40, 0.43, 0.48), Color(0.18, 0.20, 0.23), 0.76, 0.88, 0.055)
	_mtn_mats["karst"] = _make_cordilleran_mat(lib_dir + "rock.limestone.karst", snow_dir, tex_fn, Color(0.84, 0.83, 0.78), Color(0.44, 0.45, 0.43), 0.76, 0.72, 0.050)
	_mtn_mats["malachite"] = _make_cordilleran_mat(lib_dir + "rock.malachite", snow_dir, tex_fn, Color(0.32, 0.72, 0.54), Color(0.14, 0.34, 0.28), 0.52, 0.15, 0.065)
	_mtn_mats["turquoise"] = _make_cordilleran_mat(lib_dir + "rock.turquoise.vein", snow_dir, tex_fn, Color(0.34, 0.68, 0.78), Color(0.14, 0.30, 0.38), 0.50, 0.15, 0.065)
	_mtn_mats["fault_mirror"] = fmirror

	var aufeis := CtbLiving._make_pbr(lib_dir + "ice.aufeis", tex_fn, Color(0.74, 0.90, 0.98), 0.16, 0.04, Vector3(0.22, 0.22, 0.22), true)
	aufeis.clearcoat_enabled = true
	aufeis.clearcoat_roughness = 0.08
	_mats["aufeis_ice"] = aufeis

	var tarn_water := StandardMaterial3D.new()
	tarn_water.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tarn_water.albedo_color = Color(0.08, 0.34, 0.44, 0.90)
	tarn_water.roughness = 0.05
	tarn_water.metallic = 0.10
	tarn_water.clearcoat_enabled = true
	tarn_water.clearcoat_roughness = 0.04
	_mats["tarn_water"] = tarn_water

	_boulder_meshes.clear()
	for bi: int in range(3):
		_boulder_meshes.append(_build_angular_boulder_mesh(701 + bi * 37))


# ==============================================================================
# 1. DEEP-ROOTED 3D CORDILLERAN ARÊTE MASSIF, FAULT-MIRROR & BOULDER GEOMETRY
# ==============================================================================

static func _build_angular_boulder_mesh(seed_i: int) -> ArrayMesh:
	var B: Dictionary = RfGeo._new_buf()
	var rings := 7
	var segs := 12
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var phi := v * PI
		var sy := cos(phi) * 0.68 - 0.15
		var sr := sin(phi)
		if ri == rings:
			sy = -0.85; sr = 0.52
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var ang := u * TAU
			var fac := 0.76 + 0.26 * (1.0 - absf(sin(ang * 2.0 + float(seed_i) + v * 1.8))) + 0.14 * cos(ang * 4.0 - float(seed_i) * 0.6)
			var pos := Vector3(cos(ang) * sr * fac, -sy, sin(ang) * sr * fac * 0.88)
			V.append(pos)
			N.append(Vector3.UP)
			UV0.append(Vector2(u * 1.5, v * 1.2))
			C.append(Color.WHITE)
	var stride := segs + 1
	for r2: int in range(rings):
		for s2: int in range(segs):
			var a := base + r2 * stride + s2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			RfGeo._tri(B, a, b, c, Vector3.UP)
			RfGeo._tri(B, b, d, c, Vector3.UP)
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = OhSereneFauna.compute_smooth_normals(V, B["idx"])
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = B["idx"]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


## Builds a multi-ridged cordilleran arête massif / asymmetrical horn / planar fault-mirror escarpment
## deeply rooted (`-1.25 * ry`) into terrain with couloir-depth (`COLOR.g`) & snowline (`COLOR.r`) vertex data.
static func _build_mountain_massif(
	rx: float,
	ry: float,
	rz: float,
	seed_i: int,
	is_horn: bool = false,
	is_mirror: bool = false,
	has_snow: bool = true
) -> ArrayMesh:
	var B: Dictionary = RfGeo._new_buf()
	var rings := 18
	var segs := 32
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var base := V.size()
	var sf := float(seed_i)

	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var y_norm := lerpf(-1.85, 0.0, v / 0.36) if v < 0.36 else lerpf(0.0, 1.0, (v - 0.36) / 0.64)
		var u_up := clampf(y_norm, 0.0, 1.0)
		# Deeply rooted talus plinth (-1.85*ry) below y=0, natural pyramidal alpine crest taper above y=0 (no paper-thin needle tips!)
		var taper := 1.0 + 0.30 * pow(clampf(-y_norm / 1.85, 0.0, 1.0), 1.3) if y_norm < 0.0 else pow(clampf(1.0 - u_up * (0.88 if is_horn else 0.76), 0.09, 1.0), 0.78 if is_horn else 0.65)
		var bench := 1.0 + 0.04 * sin(u_up * 18.0 + sf * 0.9) * (1.0 - u_up * 0.55)

		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var ang := u * TAU
			var ca := cos(ang)
			var sa := sin(ang)

			# Sharp radial arête spurs & recessed glacial couloirs
			var r1 := 1.0 - absf(sin(ang * 2.0 + sf * 0.57 + u_up * 0.36))
			var r2 := 1.0 - absf(cos(ang * 3.0 - sf * 0.83 - u_up * 0.58))
			var r3 := 1.0 - absf(sin(ang * 5.0 + sf * 1.31 + u_up * 0.95))
			var arete := (0.62 + 0.34 * pow(r1, 0.85) + 0.20 * r2 + 0.09 * r3) * bench
			var couloir := clampf(1.0 - (0.58 * r1 + 0.42 * r2), 0.0, 1.0)

			# Asymmetric ridgeline crest with main horn + flanking shoulder gendarmes (gentle amplitude so triangles never invert!)
			var ridge_crest := 1.0 + (0.14 * cos(ang + sf * 0.7) + 0.10 * sin(ang * 2.0 - sf * 1.1) + 0.05 * cos(ang * 4.0 + sf * 1.7)) * smoothstep(0.25, 0.92, u_up)

			var px: float
			var pz: float
			var py: float
			if is_mirror:
				# Clean 3D fault-scarp block: steep 76 deg planar slickenside fault-mirror facing +Z (after yaw=PI, faces -Z toward camera!)
				var groove := 1.0 + 0.025 * sin(ca * 26.0 + sf * 1.4)
				var z_scale := (0.48 * groove) if sa > 0.0 else 1.05
				var m_taper := 1.0 + 0.22 * clampf(-y_norm / 1.85, 0.0, 1.0) if y_norm < 0.0 else lerpf(1.0, 0.28, pow(u_up, 0.86))
				var m_crest := 1.0 + (0.11 * sin(ca * 2.6 + sf) + 0.06 * cos(ca * 5.2 - sf * 0.8)) * smoothstep(0.35, 0.95, u_up)
				px = ca * rx * (0.86 + 0.16 * r2) * lerpf(1.06, 0.80, u_up)
				pz = sa * rz * z_scale * m_taper
				py = (y_norm * m_crest if y_norm > 0.0 else y_norm) * ry
				couloir = 0.0
			else:
				px = ca * rx * taper * arete + 0.11 * ry * u_up * sin(sf * 0.9)
				pz = sa * rz * taper * arete + 0.08 * ry * u_up * cos(sf * 1.1)
				py = (y_norm * ridge_crest if y_norm > 0.0 else y_norm) * ry

			var snow_h := clampf((u_up - 0.34) / 0.56, 0.0, 1.0) if (has_snow and not is_mirror) else 0.0
			V.append(Vector3(px, py, pz))
			N.append(Vector3.UP)
			UV0.append(Vector2(u * 4.0, v * 3.2))
			C.append(Color(snow_h, couloir, 1.0, 1.0))

	var stride := segs + 1
	var idx_arr: PackedInt32Array = B["idx"]
	for r_i: int in range(rings):
		for s_i: int in range(segs):
			var a := base + r_i * stride + s_i
			var b := a + 1
			var c := a + stride
			var d := c + 1
			# Godot clockwise front-face winding when viewed from outside: a -> b -> c and b -> d -> c
			idx_arr.append(a); idx_arr.append(b); idx_arr.append(c)
			idx_arr.append(b); idx_arr.append(d); idx_arr.append(c)
	B["idx"] = idx_arr

	var smooth_n := PackedVector3Array()
	smooth_n.resize(V.size())
	for ni: int in range(V.size()):
		smooth_n[ni] = Vector3.ZERO
	var tri_cnt := idx_arr.size() / 3
	for ti: int in range(tri_cnt):
		var ia := idx_arr[ti * 3]
		var ib := idx_arr[ti * 3 + 1]
		var ic := idx_arr[ti * 3 + 2]
		var fn := (V[ic] - V[ia]).cross(V[ib] - V[ia])
		smooth_n[ia] += fn
		smooth_n[ib] += fn
		smooth_n[ic] += fn
	for ni2: int in range(V.size()):
		var vn := smooth_n[ni2]
		smooth_n[ni2] = vn.normalized() if vn.length_squared() > 1e-10 else Vector3.UP
	for ri3: int in range(rings + 1):
		var i0 := base + ri3 * stride
		var i1 := i0 + segs
		var avg := (smooth_n[i0] + smooth_n[i1]).normalized()
		smooth_n[i0] = avg
		smooth_n[i1] = avg

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = smooth_n
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = B["idx"]
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


func _place_massif(
	parent: Node3D,
	sampler: RefCounted,
	wx: float,
	wz: float,
	rx: float,
	ry: float,
	rz: float,
	mat_key: String,
	seed_i: int,
	yaw: float = 0.0,
	is_horn: bool = false,
	is_mirror: bool = false,
	rime_cap: bool = false
) -> Node3D:
	var full_r := maxf(rx, rz) * 1.28
	var gy := minf(
		CtbLiving._min_corner_y(sampler, wx, wz, full_r * 0.5),
		CtbLiving._min_corner_y(sampler, wx, wz, full_r)
	)
	var grp := Node3D.new()
	grp.name = "MountainMassif_%d" % seed_i
	grp.position = Vector3(wx, gy, wz)
	grp.rotation.y = yaw
	parent.add_child(grp)

	var mi := MeshInstance3D.new()
	mi.mesh = _build_mountain_massif(rx, ry, rz, seed_i, is_horn, is_mirror, rime_cap)
	mi.material_override = _mtn_mats.get(mat_key, _mats.get(mat_key))
	grp.add_child(mi)
	return grp


func _add_waterfall(
	parent: Node3D,
	nm: String,
	lip: Vector3,
	foot: Vector3,
	lip_w: float,
	foot_w: float,
	pool_r: float
) -> void:
	OhSereneFauna.build_station_waterfall(parent, nm, lip, foot, lip_w, foot_w, pool_r)


# ==============================================================================
# 2. NEAR-LOD FELSENMEER BOULDER FIELDS & FAR-LOD CORDILLERAN SKYLINE HORNS
# ==============================================================================

func _scatter_near_felsenmeer(
	parent: Node3D,
	sampler: RefCounted,
	focus: Vector2,
	cam_2d: Vector2,
	tgt_2d: Vector2,
	mat_key: String,
	count: int,
	rad_max: float,
	seed_i: int,
	shelf_y: float = NAN
) -> int:
	var bx: Vector4 = sampler.get("core_box")
	var rng := KRand.Stream.new(seed_i)
	var buckets: Array = [[], [], []]
	var placed := 0
	var tries := 0
	var seg := tgt_2d - cam_2d
	var sl2 := maxf(seg.length_squared(), 1.0)

	while placed < count and tries < count * 8:
		tries += 1
		var r := 11.0 + pow(rng.next(), 0.72) * rad_max
		var a := rng.next() * TAU
		var px := clampf(focus.x + cos(a) * r, bx.x + 8.0, bx.z - 8.0)
		var pz := clampf(focus.y + sin(a) * r, bx.y + 8.0, bx.w - 8.0)
		var u := clampf((Vector2(px, pz) - cam_2d).dot(seg) / sl2, 0.0, 1.0)
		if Vector2(px, pz).distance_to(cam_2d + seg * u) < 8.5 and u < 0.75:
			continue
		if Vector2(px, pz).distance_to(focus) < 12.0:
			continue
		var th := float(sampler.call("terrain_h", px, pz))
		var wh := float(sampler.call("water_h", px, pz))
		if not is_nan(shelf_y) and Vector2(px, pz).distance_to(focus) < rad_max:
			th = maxf(th, shelf_y)
		if not is_finite(th) or wh > th - 0.05:
			continue
		var sx := 0.75 + pow(rng.next(), 1.7) * 2.8
		var sy := sx * (0.55 + rng.next() * 0.55)
		var sz := sx * (0.75 + rng.next() * 0.45)
		var gy := CtbLiving._min_corner_y(sampler, px, pz, maxf(sx, sz) * 0.65) - 0.20 * sy
		if not is_nan(shelf_y) and Vector2(px, pz).distance_to(focus) < rad_max:
			gy = maxf(gy, shelf_y - 0.20 * sy)
		var basis := Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3(sx, sy, sz))
		(buckets[placed % 3] as Array).append(Transform3D(basis, Vector3(px, gy + sy * 0.34, pz)))
		placed += 1

	var grp := Node3D.new()
	grp.name = "NearFelsenmeerAndTalus"
	parent.add_child(grp)
	for bi: int in range(3):
		var xfs: Array = buckets[bi]
		if xfs.is_empty():
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = _boulder_meshes[bi] as Mesh
		mm.instance_count = xfs.size()
		for i: int in range(xfs.size()):
			mm.set_instance_transform(i, xfs[i] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "FelsenmeerMM_%d" % bi
		mmi.multimesh = mm
		mmi.material_override = _mats[mat_key]
		mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		grp.add_child(mmi)
	return placed


func _build_far_cordilleran_ring(
	parent: Node3D,
	sampler: RefCounted,
	center: Vector2,
	primary_mat: String,
	ring_r: float,
	peak_h: float,
	count: int,
	seed_i: int,
	skip_angle_rad: float = NAN
) -> int:
	var grp := Node3D.new()
	grp.name = "FarCordilleranPeakRing"
	parent.add_child(grp)
	var rng := KRand.Stream.new(seed_i)
	var built := 0
	for i: int in range(count):
		var ang := float(i) / float(count) * TAU + (rng.next() - 0.5) * 0.22
		if not is_nan(skip_angle_rad) and absf(angle_difference(ang, skip_angle_rad)) < 0.52:
			continue
		var dist := ring_r * (0.86 + rng.next() * 0.32)
		var px := center.x + cos(ang) * dist
		var pz := center.y + sin(ang) * dist
		var rx := 155.0 + rng.next() * 95.0
		var rz := 125.0 + rng.next() * 85.0
		var ry := peak_h * (0.78 + rng.next() * 0.44)
		_place_massif(grp, sampler, px, pz, rx, ry, rz, primary_mat, seed_i + i * 13, ang + PI * 0.5, true, false, true)
		built += 1
	return built


# ==============================================================================
# 3. APPLY FULL NEAR / MID / FAR MOUNTAIN PASS PER STATION
# ==============================================================================

func build_station_relief(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	hero_eye: Vector3,
	hero_tgt: Vector3,
	stats: Dictionary
) -> void:
	var root := Node3D.new()
	root.name = "CordilleranMountainRelief"
	parent.add_child(root)

	var cam_2d := Vector2(hero_eye.x, hero_eye.z)
	var tgt_2d := Vector2(hero_tgt.x, hero_tgt.z)
	var near_rocks := 0
	var mid_massifs := 0
	var far_peaks := 0

	if biome_id == "seouterwall":
		match station_id:
			"babalhawa":
				# Twin Godsgate Gate-Pylons (`tibasalt` + orange palagonite west vs `megabreccia` east) framing the saddle!
				_place_massif(root, sampler, -155.0, -108.0, 82.0, 128.0, 66.0, "tibasalt", 301, 0.35, true, false, true)
				_place_massif(root, sampler, -122.0, -76.0, 38.0, 48.0, 30.0, "palagonite", 302, 0.45, false, false, false)
				_place_massif(root, sampler, 158.0, -102.0, 86.0, 136.0, 68.0, "megabreccia", 303, -0.40, true, false, true)
				_place_massif(root, sampler, 174.0, 68.0, 72.0, 98.0, 58.0, "megabreccia", 304, -0.85, false, false, true)
				mid_massifs += 4
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2.ZERO, cam_2d, tgt_2d, "megabreccia", 68, 135.0, 309)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2.ZERO, "megabreccia", 780.0, 275.0, 10, 310, 2.35)

			"gatetarn":
				# Oasis 1: Bowed 145 m Titanium-Basalt & Orange Palagonite Cirque Headwall, Crisp Gate-Bell Waterfall & Shimmering Tarn!
				for ci: int in range(5):
					var hx := -515.0 + float(ci) * 84.0
					var hz := -535.0 + absf(float(ci) - 2.0) * 28.0
					_place_massif(root, sampler, hx, hz, 72.0, 122.0 + float(ci % 2) * 20.0, 52.0, "tibasalt", 320 + ci, 0.12 * float(ci - 2), true, false, true)
					if ci % 2 == 1:
						_place_massif(root, sampler, hx, hz + 32.0, 46.0, 42.0, 28.0, "palagonite", 330 + ci, 0.2, false, false, false)
				var tarn_y := float(sampler.call("terrain_h", -348.0, -395.0)) + 0.35
				var tarn := MeshInstance3D.new()
				var pm := CylinderMesh.new()
				pm.top_radius = 86.0; pm.bottom_radius = 82.0; pm.height = 0.45; pm.radial_segments = 32
				tarn.mesh = pm
				tarn.material_override = _mats["tarn_water"]
				tarn.position = Vector3(-348.0, tarn_y - 0.15, -395.0)
				root.add_child(tarn)

				var g_lip_y := float(sampler.call("terrain_h", -348.0, -518.0)) + 82.0
				_add_waterfall(root, "GateBellCirqueFall", Vector3(-348.0, g_lip_y, -518.0), Vector3(-348.0, tarn_y + 0.1, -462.0), 14.0, 24.0, 28.0)
				mid_massifs += 8
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(-342.0, -284.0), cam_2d, tgt_2d, "tibasalt", 68, 135.0, 338)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2(-360.0, -320.0), "tibasalt", 820.0, 285.0, 9, 339, 2.4)

			"ambertarn":
				# Oasis 2: Stepped Amber & Opaline Rimstone Terraces descending into Amber-Sinter Tarn + Megabreccia Feeder-Dike Crags
				for ti: int in range(6):
					var u := float(ti) / 5.0
					var sx := lerpf(276.0, 148.0, u)
					var sz := lerpf(-334.0, -304.0, u)
					var sy := maxf(0.1, float(sampler.call("terrain_h", sx, sz)))
					var step_disc := MeshInstance3D.new()
					var cm := CylinderMesh.new()
					cm.top_radius = 13.0 + float(ti) * 1.6
					cm.bottom_radius = cm.top_radius + 2.0
					cm.height = 1.35
					cm.radial_segments = 24
					step_disc.mesh = cm
					step_disc.material_override = _mats["sinter_amber" if (ti % 2 == 0) else "sinter_white"]
					step_disc.position = Vector3(sx, sy - 0.25 + (1.0 - u) * 0.95, sz)
					root.add_child(step_disc)
				_place_massif(root, sampler, 355.0, -485.0, 82.0, 124.0, 62.0, "megabreccia", 341, -0.45, true, false, true)
				_place_massif(root, sampler, 95.0, -515.0, 88.0, 132.0, 66.0, "tibasalt", 342, 0.25, true, false, true)
				mid_massifs += 4
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(228.0, -256.0), cam_2d, tgt_2d, "megabreccia", 52, 125.0, 348)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2(120.0, -280.0), "megabreccia", 840.0, 270.0, 9, 349, 3.1)

			"mirrorscarp":
				# Oasis 3: 150 m Uphill-Facing Polished Black Pseudotachylite Fault-Mirror (`rock.pseudotachylite.mirror`) + Flanking Cordilleran Horns!
				for mi_i: int in range(5):
					var fx := -50.0 + float(mi_i) * 92.0
					var fz := 688.0 + sin(float(mi_i) * 0.8) * 10.0
					_place_massif(root, sampler, fx, fz, 62.0, 132.0 + float(mi_i % 2) * 16.0, 36.0, "fault_mirror", 360 + mi_i, PI, false, true, false)
				# Flanking rime-dusted megabreccia horst shoulders behind and beside the obsidian fault-mirror
				_place_massif(root, sampler, -145.0, 710.0, 84.0, 158.0, 68.0, "megabreccia", 366, 0.35, true, false, true)
				_place_massif(root, sampler, 405.0, 705.0, 86.0, 162.0, 68.0, "megabreccia", 367, -0.35, true, false, true)
				mid_massifs += 7
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(132.0, 424.0), cam_2d, tgt_2d, "megabreccia", 72, 145.0, 368)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2(120.0, 480.0), "megabreccia", 880.0, 285.0, 9, 369, -2.6)

			"jadecrest":
				# Oasis 4: +4,380 m Jade-Karst Polje — Broad Dry Karst Shore Terrace `(180, -560)` + Semi-Circular Fluted Limestone Amphitheatre & Resurgence Fall!
				var shelf := MeshInstance3D.new()
				var scm := CylinderMesh.new()
				scm.top_radius = 68.0; scm.bottom_radius = 82.0; scm.height = 3.2; scm.radial_segments = 28
				shelf.mesh = scm
				shelf.material_override = _mats["karst"]
				shelf.position = Vector3(180.0, -0.35, -555.0)
				root.add_child(shelf)

				# 175 m northern amphitheatre arc of fluted `rock.limestone.karst` towers (well behind both camp & camera!)
				for ki: int in range(6):
					var ka := lerpf(-2.45, -0.68, float(ki) / 5.0)
					var kx := 180.0 + cos(ka) * 176.0
					var kz := -555.0 + sin(ka) * 168.0
					_place_massif(root, sampler, kx, kz, 54.0, 108.0 + float(ki % 3) * 18.0, 44.0, "karst", 380 + ki, ka + PI * 0.5, true, false, true)
				# Resurgence karst cavern cascade plunging down the north limestone cliff into the milky-emerald Jade Tarn!
				_add_waterfall(root, "JadeKarstResurgenceSpring", Vector3(198.0, 48.0, -706.0), Vector3(192.0, 0.25, -648.0), 11.0, 18.0, 24.0)
				mid_massifs += 7
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(180.0, -555.0), cam_2d, tgt_2d, "karst", 44, 62.0, 388, 1.25)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2(40.0, -480.0), "karst", 840.0, 265.0, 9, 389, 2.2)

			"coppertarn":
				# Oasis 5: 150 m Megabreccia Cirque Veined with Malachite & Azurite Copper Skarn + Crisp Verdigris Waterfall!
				for cpi: int in range(5):
					var cx2 := 15.0 + float(cpi) * 64.0
					var cz2 := -578.0 + absf(float(cpi) - 2.0) * 26.0
					_place_massif(root, sampler, cx2, cz2, 66.0, 130.0 + float(cpi % 2) * 20.0, 48.0, "megabreccia", 400 + cpi, -0.25, true, false, true)
					var skarn_key := "malachite" if (cpi % 2 == 0) else "turquoise"
					_place_massif(root, sampler, cx2 - 8.0, cz2 + 28.0, 30.0, 62.0, 20.0, skarn_key, 410 + cpi, -0.20, false, false, false)
				_add_waterfall(root, "CopperVeinSkarnFall", Vector3(144.0, 78.0, -542.0), Vector3(134.0, 0.25, -474.0), 14.0, 22.0, 28.0)
				mid_massifs += 10
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(204.0, -396.0), cam_2d, tgt_2d, "megabreccia", 60, 118.0, 418)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2(-60.0, -320.0), "megabreccia", 820.0, 285.0, 9, 419, 2.9)

			"crest":
				# High SE Outer Wall Cordilleran Divide (+4,450 m): Jagged Connected Rime-Feathered Arête Spires & Scree Couloirs
				for cri: int in range(5):
					var rx2 := -395.0 + float(cri) * 82.0
					var rz2 := -1055.0 + sin(float(cri) * 1.1) * 28.0
					_place_massif(root, sampler, rx2, rz2, 74.0, 132.0 + float(cri % 3) * 22.0, 56.0, "megabreccia", 430 + cri, 0.25 * float(cri), true, false, true)
				mid_massifs += 5
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(-240.0, -896.0), cam_2d, tgt_2d, "megabreccia", 74, 140.0, 438)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2(-240.0, -896.0), "megabreccia", 820.0, 295.0, 10, 439)

	elif biome_id == "stalker-gate":
		match station_id:
			"defiles":
				# 85 m Strike-Slip Canyon: High Rim Fault Palisades Perched Along the Upper Canyon Shoulders (`|z| ~ 175 m`)!
				for di: int in range(5):
					var dx := -150.0 + float(di) * 78.0
					var meander := 52.0 * sin(dx * 0.0055) + 22.0 * cos(dx * 0.013 + 0.8)
					_place_massif(root, sampler, dx, meander - 178.0, 68.0, 145.0 + float(di % 2) * 24.0, 52.0, "columnar" if (di % 2 == 0) else "megabreccia", 500 + di, 0.15, true, false, true)
					_place_massif(root, sampler, dx + 18.0, meander + 182.0, 70.0, 138.0 + float((di + 1) % 2) * 22.0, 54.0, "megabreccia" if (di % 2 == 0) else "columnar", 510 + di, -0.20, true, false, true)
				mid_massifs += 10
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(6.0, -22.0), cam_2d, tgt_2d, "megabreccia", 54, 120.0, 518)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2.ZERO, "megabreccia", 780.0, 315.0, 10, 519, 0.0)

			"gatehouse":
				# Four-Way Tectonic X-Junction: Four Towering Corner Fault Bastions Framing the Converging Pass Corridors!
				for q_pt: Vector2 in [Vector2(-178.0, -172.0), Vector2(182.0, -168.0), Vector2(-184.0, 176.0), Vector2(176.0, 178.0)]:
					_place_massif(root, sampler, q_pt.x, q_pt.y, 82.0, 156.0, 68.0, "megabreccia", 530 + int(absf(q_pt.x)), atan2(q_pt.y, q_pt.x), true, false, true)
					_place_massif(root, sampler, q_pt.x * 0.76, q_pt.y * 0.76, 40.0, 64.0, 32.0, "columnar", 540 + int(absf(q_pt.y)), 0.4, false, false, false)
				mid_massifs += 8
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(36.0, 28.0), cam_2d, tgt_2d, "megabreccia", 56, 130.0, 548)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2.ZERO, "megabreccia", 800.0, 305.0, 10, 549)

			"north-col":
				# +2,460 m North Col & Gate Tarn: Grounded Horst Buttress Spurs at the Flat Basin Toe (`x = 108..116 m`) + Aufeis Tarn Collar + Outer Skyline Horns!
				for ni: int in range(4):
					var nz2 := -108.0 + float(ni) * 68.0
					_place_massif(root, sampler, 112.0 + sin(float(ni)) * 8.0, nz2, 36.0, 58.0 + float(ni % 2) * 14.0, 30.0, "megabreccia", 560 + ni, -0.35, true, false, true)
				_place_massif(root, sampler, 46.0, -148.0, 40.0, 62.0, 34.0, "columnar", 568, 0.25, true, false, true)
				for ai: int in range(7):
					var aa := -1.2 + float(ai) * 0.42
					var ax := 36.0 + cos(aa) * 54.0
					var az := -18.0 + sin(aa) * 44.0
					var slab := MeshInstance3D.new()
					var acm := CylinderMesh.new()
					acm.top_radius = 4.5; acm.bottom_radius = 5.2; acm.height = 0.36; acm.radial_segments = 9
					slab.mesh = acm
					slab.material_override = _mats["aufeis_ice"]
					slab.position = Vector3(ax, 2460.05, az)
					slab.rotation.y = aa
					slab.scale = Vector3(1.4, 1.0, 0.8)
					root.add_child(slab)
				mid_massifs += 5
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(-56.0, 42.0), cam_2d, tgt_2d, "megabreccia", 64, 128.0, 575)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2.ZERO, "megabreccia", 1120.0, 420.0, 10, 576)

			"vapora":
				# +1,910 m Lake Vapora Pull-Apart Geothermal Caldera: Grounded Volcanic Toe Spurs (`r ~ 178 m`), Steaming Sinter Shore & High Caldera Skyline!
				for vi: int in range(5):
					var va := -1.35 + float(vi) * 0.56
					var vx := cos(va) * 178.0
					var vz := sin(va) * 172.0
					_place_massif(root, sampler, vx, vz, 38.0, 54.0 + float(vi % 2) * 14.0, 32.0, "tibasalt" if (vi % 2 == 0) else "columnar", 580 + vi, va + PI * 0.5, true, false, false)
				# Stepped opaline & amber hydrothermal sinter aprons along the NE/SW Lake Vapora shore
				for si2: int in range(5):
					var sa2 := -0.9 + float(si2) * 0.38
					var sx2 := cos(sa2) * 116.0
					var sz2 := sin(sa2) * 110.0
					var sdisc := MeshInstance3D.new()
					var scm2 := CylinderMesh.new()
					scm2.top_radius = 10.5; scm2.bottom_radius = 12.5; scm2.height = 0.95; scm2.radial_segments = 20
					sdisc.mesh = scm2
					sdisc.material_override = _mats["sinter_white" if (si2 % 2 == 0) else "sinter_amber"]
					sdisc.position = Vector3(sx2, 1910.25, sz2)
					root.add_child(sdisc)
				mid_massifs += 5
				near_rocks += _scatter_near_felsenmeer(root, sampler, Vector2(-118.0, 74.0), cam_2d, tgt_2d, "megabreccia", 52, 115.0, 588)
				far_peaks += _build_far_cordilleran_ring(root, sampler, Vector2.ZERO, "megabreccia", 1140.0, 410.0, 10, 589)

	stats["mountain_near_boulders"] = near_rocks
	stats["mountain_mid_massifs"] = mid_massifs
	stats["mountain_far_peaks"] = far_peaks
