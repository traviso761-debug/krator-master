extends RefCounted
## Clivobredos ("The Cliff Lungs") 3 km Pressure-Banded Colonial Flues & 25-Form 5-Stage Breath-Coupled
## Alien & Montane Flora Builder (`godot/clivobredos/cb_lung_flora.gd`).
##
## STRICT CANON INVARIANTS (owner rule, 2026-11-02):
##   1. NOTHING GLOWS: 0 emissive materials across all 25 forms (`emission_enabled == false`, zero shader EMISSION).
##   2. MATTE-ORGANIC BOTANICAL ROUGHNESS: dry chitin/bark/foliage `0.74..0.94` (`SPECULAR <= 0.16`, `clearcoat == false`);
##      only live weeping `lcollar`, `lcomb`, and travelling `lungsheen` damp film drop to `0.42..0.52`.
##   3. UNIVERSAL RIGHT-HANDED CHIRALITY (`hand = +1`) across all normal helical lungs, epibionts & `spiral_coilbark` trees,
##      contrasted against the `1-in-40` / guaranteed `husks` Left-Handed Mirror Lung (`Levtobredos`, `hand = -1`).
##   4. 100% CONNECTED GEOMETRY: tree limbs evaluated directly on trunk Catmull-Rom centerlines (`_eval_polyline`) with
##      3D compound leaf sprays; all 19 individual species built across 5 monotonic growth stages (`0..4`).

const KRand := preload("res://tests/rand/krand.gd")
const BreathStates := preload("res://krator/hazard/states/breath.gd")
const CLIVOBREDOS_LUNG_SHADER := preload("res://shaders/clivobredos_lung.gdshader")

const STAGE_NAMES: Array[String] = ["seedling", "juvenile", "establishing", "mature", "veteran"]

const SPECIES_LIST: Array[String] = [
	# Exhale-mouth & Gunglomagos breath-meadow guild (7)
	"fallout",
	"dewcoil",
	"rimecap",
	"sporesail",
	"warmcup",
	"frostlip",
	"sporerim",     # NEW ELABORATION 1: Anatlocoros noon-updraft ballistic spore-turret rosette
	# Intake-bell & dense-air scarp-foot guild (6)
	"holdclaw",
	"mistfunnel",
	"sumpfilter",
	"coldcup",      # NEW ELABORATION 2: Nixtokrateros winter cold-breath trap-rosette (`breath_mode = 3`)
	"etchskirt",    # NEW ELABORATION 3: Clivolicos lithophagic rock-dissolution terrace skirt
	"hyperjungle_ironbark",
	# Mid-flue, inner-bore, dead-husk & spiral cloud-belt guild (6)
	"ribwalk",
	"ventvalve",
	"gutterskin",
	"huskmoss",
	"borepleat",    # NEW ELABORATION 4: Innabredos inner-bore spiral condenser-velum
	"spiral_coilbark",
]

const RIBS: int = 6
const RIB_AMP: float = 0.055
const BONE_SRGB := Vector3(0.86, 0.83, 0.76)
const PALE_SRGB := Vector3(0.84, 0.80, 0.72)


static func build_all_prototypes(
	flora_protos: Dictionary,
	struct_meshes: Dictionary,
	repo_root: String,
	tex_fn: Callable,
	allow_lplant: bool = true
) -> Dictionary:
	var lib := repo_root + "/core/materials/library/"
	var mats := _build_materials(lib, tex_fn)

	# 1. Colonial Cliff-Lung Structural Prototype Meshes (`lring`, `lbore`, `ljoint`, `lhusk`, `lhuskbore`,
	#    `lmouth`, `lcollar`, `lcomb`, `ldrip`, `lbell`, `lhold`, `lfringe`, `lfringeout`, `lyoungtip`)
	struct_meshes["lring"] = _build_helical_tube_mesh(1.0, 36, 8, false, RIB_AMP, false, mats["lung_skin"])
	struct_meshes["lbore"] = _build_helical_tube_mesh(0.72, 24, 4, true, 0.06, false, mats["lung_bore"])
	struct_meshes["ljoint"] = _build_lathe_mesh([
		Vector2(0.98, -0.08), Vector2(1.11, -0.04), Vector2(1.14, 0.0), Vector2(1.11, 0.04),
		Vector2(0.98, 0.08), Vector2(0.84, 0.03), Vector2(0.80, 0.0), Vector2(0.84, -0.03), Vector2(0.98, -0.08)
	], 28, mats["lung_joint"])
	struct_meshes["lhusk"] = _build_helical_tube_mesh(1.0, 36, 8, false, RIB_AMP, true, mats["lung_husk"])
	struct_meshes["lhuskbore"] = _build_helical_tube_mesh(0.72, 20, 4, true, 0.05, true, mats["lung_huskbore"])
	struct_meshes["lmouth"] = _build_lathe_mesh([
		Vector2(1.00, 0.00), Vector2(1.03, 0.34), Vector2(1.14, 0.68), Vector2(1.34, 0.94),
		Vector2(1.52, 1.08), Vector2(1.58, 1.15), Vector2(1.46, 1.18), Vector2(1.22, 1.06),
		Vector2(0.92, 0.90), Vector2(0.76, 0.55)
	], 32, mats["lung_mouth"])
	struct_meshes["lcollar"] = _build_lathe_mesh([
		Vector2(0.58, 0.54), Vector2(0.88, 0.48), Vector2(1.18, 0.30),
		Vector2(1.36, 0.10), Vector2(1.44, -0.06), Vector2(1.40, -0.38)
	], 32, mats["lung_collar"])
	struct_meshes["lcomb"] = _build_throat_comb_mesh(mats["lung_comb"])
	struct_meshes["ldrip"] = _build_drip_bead_mesh(mats["lung_drip"])
	struct_meshes["lbell"] = _build_lathe_mesh([
		Vector2(1.00, 0.00), Vector2(1.08, 0.25), Vector2(1.25, 0.50), Vector2(1.58, 0.72),
		Vector2(2.08, 0.88), Vector2(2.56, 1.00), Vector2(2.70, 1.07), Vector2(2.56, 1.11),
		Vector2(2.26, 1.01), Vector2(1.65, 0.76)
	], 32, mats["lung_mouth"])
	struct_meshes["lhold"] = _build_holdfast_pillar_mesh(mats["lung_hold"])
	struct_meshes["lfringe"] = _build_strainer_fringe_mesh(mats["lung_fringe"])
	struct_meshes["lfringeout"] = _build_strainer_fringe_mesh(mats["lung_fringe_out"])
	struct_meshes["lyoungtip"] = _build_lathe_mesh([
		Vector2(1.00, 0.00), Vector2(0.95, 0.28), Vector2(0.84, 0.56), Vector2(0.68, 0.78),
		Vector2(0.58, 0.84), Vector2(0.48, 0.76), Vector2(0.42, 0.45)
	], 24, mats["lung_skin"])

	# 2. All 19 Individual 5-Stage (`0..4`) Native & Forest Species Prototypes
	for sp: String in SPECIES_LIST:
		var stages: Array[ArrayMesh] = []
		for st_idx: int in range(5):
			stages.append(_build_species_stage(sp, st_idx, mats))
		flora_protos[sp] = stages

	if allow_lplant:
		var lp_sw: Script = load("res://krator/lplant/lplant_swap.gd")
		var lp_spec: PackedStringArray = lp_sw.call("wanted", "cb")
		if not lp_spec.is_empty():
			lp_sw.call("swap_nested_stage_meshes", flora_protos, lp_spec, "cb", 7)
	return mats


static func _build_materials(lib: String, tex_fn: Callable) -> Dictionary:
	var mats: Dictionary = {}

	# Breath-animated ShaderMaterials (`clivobredos_lung.gdshader`, 0 EMISSION!)
	mats["lung_skin"] = _make_lung_shader_mat(lib + "organic.pleat.skin", tex_fn, 0, Color.WHITE, Vector2(2.2, 1.6), 0.78, 0.46, 0.014, 0.0, false, false)
	mats["lung_bore"] = _make_lung_shader_mat(lib + "bark.flesh.red", tex_fn, 0, Color(0.86, 0.78, 0.74), Vector2(2.4, 1.8), 0.62, 0.42, 0.0, 0.0, false, false)
	mats["lung_joint"] = _make_lung_shader_mat(lib + "organic.pleat.skin", tex_fn, 1, Color(0.90, 0.86, 0.82), Vector2(2.0, 1.0), 0.74, 0.48, -0.18, 0.0, false, false)
	mats["lung_fringe"] = _make_lung_shader_mat(lib + "bark.frill.ribbed", tex_fn, 2, Color.WHITE, Vector2(1.2, 2.2), 0.76, 0.54, 0.0, 0.78, true, false)
	mats["lung_fringe_out"] = _make_lung_shader_mat(lib + "bark.frill.ribbed", tex_fn, 3, Color.WHITE, Vector2(1.2, 2.2), 0.76, 0.54, 0.0, 0.78, true, false)

	mats["guild_funnel"] = _make_lung_shader_mat(lib + "organic.pleat.skin", tex_fn, 2, Color.WHITE, Vector2(1.8, 1.6), 0.76, 0.52, 0.0, 0.16, false, false)
	mats["guild_valve"] = _make_lung_shader_mat(lib + "organic.chitin", tex_fn, 1, Color.WHITE, Vector2(1.6, 1.6), 0.76, 0.54, 0.15, 0.0, false, false)
	mats["guild_vane"] = _make_lung_shader_mat(lib + "bark.frill.ribbed", tex_fn, 2, Color.WHITE, Vector2(1.4, 2.2), 0.78, 0.58, 0.0, 0.22, false, false)
	mats["guild_borepleat"] = _make_lung_shader_mat(lib + "bark.flesh.red", tex_fn, 2, Color.WHITE, Vector2(2.0, 1.8), 0.66, 0.46, 0.0, 0.14, false, false)
	mats["guild_coldcup"] = _make_lung_shader_mat(lib + "organic.chitin", tex_fn, 3, Color.WHITE, Vector2(1.8, 1.8), 0.76, 0.52, 0.0, 0.42, false, true)

	# Static 1K-PBR StandardMaterial3Ds (strictly 0 emission, `clearcoat_enabled = false`, matte-organic roughness!)
	mats["lung_husk"] = _make_std_pbr(lib + "bark.paperbark", tex_fn, Color.WHITE, 0.93, 0.10, Vector3(2.2, 1.8, 2.2))
	mats["lung_huskbore"] = _make_std_pbr(lib + "bark.ghostwood", tex_fn, Color(0.62, 0.58, 0.52), 0.90, 0.10, Vector3(2.0, 1.6, 2.0))
	mats["lung_mouth"] = _make_std_pbr(lib + "organic.pleat.skin", tex_fn, Color.WHITE, 0.76, 0.14, Vector3(2.0, 1.6, 2.0))
	mats["lung_collar"] = _make_std_pbr(lib + "rock.wet.dark", tex_fn, Color(0.24, 0.23, 0.22), 0.46, 0.18, Vector3(2.2, 2.2, 2.2))
	mats["lung_comb"] = _make_std_pbr(lib + "bark.honeycomb", tex_fn, Color(0.22, 0.20, 0.21), 0.50, 0.16, Vector3(2.8, 2.4, 2.8))
	mats["lung_drip"] = _make_std_pbr(lib + "rock.wet.dark", tex_fn, Color(0.68, 0.76, 0.80), 0.36, 0.22, Vector3(1.0, 1.0, 1.0))
	mats["lung_hold"] = _make_std_pbr(lib + "organic.chitin", tex_fn, Color.WHITE, 0.82, 0.14, Vector3(1.8, 1.8, 1.8))

	mats["guild_chitin"] = _make_std_pbr(lib + "organic.chitin", tex_fn, Color.WHITE, 0.80, 0.14, Vector3(1.8, 1.8, 1.8))
	mats["guild_flesh"] = _make_std_pbr(lib + "organic.pleat.skin", tex_fn, Color.WHITE, 0.74, 0.14, Vector3(1.8, 1.8, 1.8))
	mats["guild_velvet"] = _make_std_pbr(lib + "bark.snag.oyster", tex_fn, Color.WHITE, 0.90, 0.10, Vector3(2.2, 2.2, 2.2))
	mats["guild_crust"] = _make_std_pbr(lib + "rock.lichen.ledges", tex_fn, Color.WHITE, 0.86, 0.12, Vector3(2.0, 2.0, 2.0))
	mats["tree_spiral_bark"] = _make_std_pbr(lib + "bark.wrung", tex_fn, Color.WHITE, 0.88, 0.12, Vector3(1.4, 2.4, 1.4))
	mats["tree_iron_bark"] = _make_std_pbr(lib + "bark.whorled", tex_fn, Color.WHITE, 0.86, 0.12, Vector3(1.4, 2.4, 1.4))
	mats["foliage_matte"] = _make_std_pbr(lib + "foliage.tea.clipped", tex_fn, Color.WHITE, 0.82, 0.12, Vector3(1.8, 1.8, 1.8))
	mats["moss_beard"] = _make_std_pbr(lib + "bark.mossy", tex_fn, Color.WHITE, 0.92, 0.08, Vector3(2.2, 2.2, 2.2))

	return mats


static func _make_lung_shader_mat(
	mat_dir: String,
	tex_fn: Callable,
	mode: int,
	tint: Color,
	uv_sc: Vector2,
	dry_r: float,
	wet_r: float,
	bulge: float,
	bend: float,
	hanging: bool,
	unfurl: bool
) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = CLIVOBREDOS_LUNG_SHADER
	var alb := tex_fn.call(mat_dir + "/albedo.jpg", "albedo") as Texture2D
	var nrm := tex_fn.call(mat_dir + "/normal.jpg", "normal") as Texture2D
	var rgh := tex_fn.call(mat_dir + "/roughness.png", "data") as Texture2D
	sm.set_shader_parameter("breath_mode", mode)
	sm.set_shader_parameter("has_albedo_tex", alb != null)
	if alb != null:
		sm.set_shader_parameter("albedo_tex", alb)
	sm.set_shader_parameter("has_normal_tex", nrm != null)
	if nrm != null:
		sm.set_shader_parameter("normal_tex", nrm)
	sm.set_shader_parameter("has_rough_tex", rgh != null)
	if rgh != null:
		sm.set_shader_parameter("rough_tex", rgh)
	var lin_t := tint.srgb_to_linear()
	sm.set_shader_parameter("base_tint", Vector3(lin_t.r, lin_t.g, lin_t.b))
	sm.set_shader_parameter("uv_scale", uv_sc)
	sm.set_shader_parameter("dry_roughness", dry_r)
	sm.set_shader_parameter("wet_roughness", wet_r)
	sm.set_shader_parameter("specular_val", 0.14)
	sm.set_shader_parameter("bulge_amp", bulge)
	sm.set_shader_parameter("bend_amp", bend)
	sm.set_shader_parameter("hanging_fringe", hanging)
	sm.set_shader_parameter("radial_unfurl", unfurl)
	return sm


static func _make_std_pbr(
	mat_dir: String,
	tex_fn: Callable,
	tint: Color,
	rough: float,
	spec: float,
	uv_sc: Vector3
) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.albedo_color = tint
	var alb := tex_fn.call(mat_dir + "/albedo.jpg", "albedo") as Texture2D
	var nrm := tex_fn.call(mat_dir + "/normal.jpg", "normal") as Texture2D
	var rgh := tex_fn.call(mat_dir + "/roughness.png", "data") as Texture2D
	if alb != null:
		m.albedo_texture = alb
	if nrm != null:
		m.normal_enabled = true
		m.normal_texture = nrm
		m.normal_scale = 0.95
	if rgh != null:
		m.roughness_texture = rgh
	m.roughness = rough
	m.metallic = 0.0
	m.metallic_specular = spec
	m.clearcoat_enabled = false
	m.emission_enabled = false
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.uv1_scale = uv_sc
	return m


static func get_animated_shader_materials(mats: Dictionary) -> Array[ShaderMaterial]:
	var out: Array[ShaderMaterial] = []
	for k: String in [
		"lung_skin", "lung_bore", "lung_joint", "lung_fringe", "lung_fringe_out",
		"guild_funnel", "guild_valve", "guild_vane", "guild_borepleat", "guild_coldcup",
	]:
		if mats.get(k) is ShaderMaterial:
			out.append(mats[k] as ShaderMaterial)
	return out


# ==============================================================================
# COLONIAL CLIFF-LUNG STRUCTURAL MESH BUILDERS
# ==============================================================================

static func _ridge(f: float) -> float:
	var c := 0.5 + 0.5 * cos(TAU * f)
	return c * c * c


static func _tri(st: SurfaceTool, a: Array, b: Array, c: Array) -> void:
	for v: Array in [a, b, c]:
		st.set_normal(v[1] as Vector3)
		st.set_uv(v[2] as Vector2)
		st.set_color(v[3] as Color)
		st.add_vertex(v[0] as Vector3)


static func _srgb_lin(r: float, g: float, b: float) -> Color:
	return Color(clampf(r, 0.0, 1.0), clampf(g, 0.0, 1.0), clampf(b, 0.0, 1.0)).srgb_to_linear()


static func _build_helical_tube_mesh(
	rad: float,
	nr: int,
	ny: int,
	inner: bool,
	rib_amp: float,
	split_husk: bool,
	mat: Material
) -> ArrayMesh:
	var rings: Array = []
	var cols: Array = []
	for j: int in range(ny + 1):
		var y := float(j) / float(ny)
		var row: Array[Vector3] = []
		var crow: Array[Color] = []
		for i: int in range(nr + 1):
			var a := float(i) / float(nr) * TAU
			var f := float(RIBS) * a / TAU + y
			var k_rib := int(floorf(f))
			var fr := f - float(k_rib)
			var rg := _ridge(fr)
			var curl := 0.0
			if split_husk:
				var m_rib := ((k_rib % RIBS) + RIBS) % RIBS
				if m_rib == 1 or m_rib == 4:
					curl = 0.12 * maxf(0.0, 1.0 - absf(fr - 0.5) * 3.0)
			var r := rad * (1.0 + (-1.0 if inner else 1.0) * rib_amp * rg + curl)
			row.append(Vector3(cos(a) * r, y, sin(a) * r))
			var cv := (0.72 + 0.28 * rg) if inner else (0.80 + 0.20 * rg - (0.10 if curl > 0.0 else 0.0))
			crow.append(Color(cv, cv, cv, 1.0))
		rings.append(row)
		cols.append(crow)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j2: int in range(ny):
		for i2: int in range(nr):
			if split_husk:
				var am := (float(i2) + 0.5) / float(nr) * TAU
				var ym := (float(j2) + 0.5) / float(ny)
				var fm := float(RIBS) * am / TAU + ym
				var km := ((int(floorf(fm)) % RIBS) + RIBS) % RIBS
				var frm := fm - floorf(fm)
				if (km == 1 or km == 4) and frm > 0.34 and frm < 0.66:
					continue
			var p00: Vector3 = rings[j2][i2]
			var p10: Vector3 = rings[j2][i2 + 1]
			var p01: Vector3 = rings[j2 + 1][i2]
			var p11: Vector3 = rings[j2 + 1][i2 + 1]
			var n00 := _tube_vert_normal(rings, nr, ny, j2, i2, inner)
			var n10 := _tube_vert_normal(rings, nr, ny, j2, i2 + 1, inner)
			var n01 := _tube_vert_normal(rings, nr, ny, j2 + 1, i2, inner)
			var n11 := _tube_vert_normal(rings, nr, ny, j2 + 1, i2 + 1, inner)
			var uv00 := Vector2(float(i2) / float(nr) * 4.0, float(j2) / float(ny) * 2.0)
			var uv10 := Vector2(float(i2 + 1) / float(nr) * 4.0, float(j2) / float(ny) * 2.0)
			var uv01 := Vector2(float(i2) / float(nr) * 4.0, float(j2 + 1) / float(ny) * 2.0)
			var uv11 := Vector2(float(i2 + 1) / float(nr) * 4.0, float(j2 + 1) / float(ny) * 2.0)
			var a00 := [p00, n00, uv00, cols[j2][i2]]
			var a10 := [p10, n10, uv10, cols[j2][i2 + 1]]
			var a01 := [p01, n01, uv01, cols[j2 + 1][i2]]
			var a11 := [p11, n11, uv11, cols[j2 + 1][i2 + 1]]
			if inner:
				_tri(st, a00, a01, a10)
				_tri(st, a10, a01, a11)
			else:
				_tri(st, a00, a10, a01)
				_tri(st, a10, a11, a01)
	st.generate_tangents()
	var am_out := st.commit()
	am_out.surface_set_material(0, mat)
	return am_out


static func _tube_vert_normal(rings: Array, nr: int, ny: int, j: int, i: int, inner: bool) -> Vector3:
	var im := (i % nr - 1 + nr) % nr
	var ip := (i % nr + 1) % nr
	var ic := i % nr
	var jm := maxi(0, j - 1)
	var jp := mini(ny, j + 1)
	var du := (rings[j][ip] as Vector3) - (rings[j][im] as Vector3)
	var dv := (rings[jp][ic] as Vector3) - (rings[jm][ic] as Vector3)
	var n := du.cross(dv) if inner else dv.cross(du)
	return n.normalized() if n.length_squared() > 1e-8 else Vector3.UP


static func _build_lathe_mesh(profile: Array, segs: int, mat: Material) -> ArrayMesh:
	var nv := profile.size() - 1
	var rings: Array = []
	for iv: int in range(nv + 1):
		var rp := profile[iv] as Vector2
		var v := float(iv) / float(maxi(nv, 1))
		var row: Array[Vector3] = []
		for iu: int in range(segs + 1):
			var a := float(iu % segs) / float(segs) * TAU
			var rib := 1.0 + 0.032 * _ridge(float(RIBS) * a / TAU + v * 0.45 - floorf(float(RIBS) * a / TAU + v * 0.45))
			row.append(Vector3(cos(a) * rp.x * rib, rp.y, sin(a) * rp.x * rib))
		rings.append(row)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for iv2: int in range(nv):
		var v0 := float(iv2) / float(nv)
		var v1 := float(iv2 + 1) / float(nv)
		for iu2: int in range(segs):
			var n00 := _tube_vert_normal(rings, segs, nv, iv2, iu2, false)
			var n10 := _tube_vert_normal(rings, segs, nv, iv2, iu2 + 1, false)
			var n01 := _tube_vert_normal(rings, segs, nv, iv2 + 1, iu2, false)
			var n11 := _tube_vert_normal(rings, segs, nv, iv2 + 1, iu2 + 1, false)
			var c0 := Color(0.84 + 0.16 * v0, 0.84 + 0.16 * v0, 0.84 + 0.16 * v0)
			var c1 := Color(0.84 + 0.16 * v1, 0.84 + 0.16 * v1, 0.84 + 0.16 * v1)
			var a00 := [rings[iv2][iu2], n00, Vector2(float(iu2) / float(segs) * 3.0, v0), c0]
			var a10 := [rings[iv2][iu2 + 1], n10, Vector2(float(iu2 + 1) / float(segs) * 3.0, v0), c0]
			var a01 := [rings[iv2 + 1][iu2], n01, Vector2(float(iu2) / float(segs) * 3.0, v1), c1]
			var a11 := [rings[iv2 + 1][iu2 + 1], n11, Vector2(float(iu2 + 1) / float(segs) * 3.0, v1), c1]
			_tri(st, a00, a10, a01)
			_tri(st, a10, a11, a01)
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


static func _build_throat_comb_mesh(mat: Material) -> ArrayMesh:
	# Inner wet black baleen comb sleeve (`18` radial comb fins projecting inward from `R = 0.89` to `0.73`)
	var nr := 54
	var ny := 5
	var rings: Array = []
	for j: int in range(ny + 1):
		var v := float(j) / float(ny)
		var y := 0.14 + v * 0.72
		var row: Array[Vector3] = []
		for i: int in range(nr + 1):
			var a := float(i % nr) / float(nr) * TAU
			var plate := pow(0.5 + 0.5 * cos(a * 18.0), 3.0) * sin(v * PI)
			var r := 0.89 - 0.15 * plate
			row.append(Vector3(cos(a) * r, y, sin(a) * r))
		rings.append(row)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j2: int in range(ny):
		for i2: int in range(nr):
			var n00 := _tube_vert_normal(rings, nr, ny, j2, i2, true)
			var n10 := _tube_vert_normal(rings, nr, ny, j2, i2 + 1, true)
			var n01 := _tube_vert_normal(rings, nr, ny, j2 + 1, i2, true)
			var n11 := _tube_vert_normal(rings, nr, ny, j2 + 1, i2 + 1, true)
			var a00 := [rings[j2][i2], n00, Vector2(float(i2) / float(nr) * 4.0, float(j2) / float(ny)), Color.WHITE]
			var a10 := [rings[j2][i2 + 1], n10, Vector2(float(i2 + 1) / float(nr) * 4.0, float(j2) / float(ny)), Color.WHITE]
			var a01 := [rings[j2 + 1][i2], n01, Vector2(float(i2) / float(nr) * 4.0, float(j2 + 1) / float(ny)), Color.WHITE]
			var a11 := [rings[j2 + 1][i2 + 1], n11, Vector2(float(i2 + 1) / float(nr) * 4.0, float(j2 + 1) / float(ny)), Color.WHITE]
			_tri(st, a00, a01, a10)
			_tri(st, a10, a01, a11)
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


static func _build_drip_bead_mesh(mat: Material) -> ArrayMesh:
	return _build_lathe_mesh([
		Vector2(0.01, -0.55), Vector2(0.36, -0.35), Vector2(0.48, -0.05),
		Vector2(0.34, 0.30), Vector2(0.12, 0.56), Vector2(0.01, 0.72)
	], 14, mat)


static func _build_holdfast_pillar_mesh(mat: Material) -> ArrayMesh:
	var nr := 20
	var ny := 7
	var rings: Array = []
	for j: int in range(ny + 1):
		var v := float(j) / float(ny)
		var r_base := lerpf(0.66, 0.35, pow(v, 0.72))
		var row: Array[Vector3] = []
		for i: int in range(nr + 1):
			var a := float(i % nr) / float(nr) * TAU
			var flute := 1.0 + 0.14 * cos(4.0 * (a - v * 0.65)) * (1.0 - v * 0.45)
			row.append(Vector3(cos(a) * r_base * flute, v, sin(a) * r_base * flute))
		rings.append(row)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j2: int in range(ny):
		for i2: int in range(nr):
			var n00 := _tube_vert_normal(rings, nr, ny, j2, i2, false)
			var n10 := _tube_vert_normal(rings, nr, ny, j2, i2 + 1, false)
			var n01 := _tube_vert_normal(rings, nr, ny, j2 + 1, i2, false)
			var n11 := _tube_vert_normal(rings, nr, ny, j2 + 1, i2 + 1, false)
			var a00 := [rings[j2][i2], n00, Vector2(float(i2) / float(nr), float(j2) / float(ny)), Color.WHITE]
			var a10 := [rings[j2][i2 + 1], n10, Vector2(float(i2 + 1) / float(nr), float(j2) / float(ny)), Color.WHITE]
			var a01 := [rings[j2 + 1][i2], n01, Vector2(float(i2) / float(nr), float(j2 + 1) / float(ny)), Color.WHITE]
			var a11 := [rings[j2 + 1][i2 + 1], n11, Vector2(float(i2 + 1) / float(nr), float(j2 + 1) / float(ny)), Color.WHITE]
			_tri(st, a00, a10, a01)
			_tri(st, a10, a11, a01)
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


static func _build_strainer_fringe_mesh(mat: Material) -> ArrayMesh:
	# Curved, tapered 3D strainer ribbon hanging from `y = 0.0` (bell lip root) down to `y = -1.0`
	var nu := 4
	var nv := 7
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var grid: Array = []
	for j: int in range(nv + 1):
		var v := float(j) / float(nv)
		var w := 0.19 * (1.0 - 0.84 * pow(v, 1.35))
		var row: Array[Vector3] = []
		for i: int in range(nu + 1):
			var u := float(i) / float(nu)
			var s := (u - 0.5) * 2.0
			var ridge_z := 0.045 * (1.0 - s * s) * (1.0 - 0.65 * v)
			var twist := v * 0.42
			var lx := s * w
			var lz := ridge_z
			row.append(Vector3(lx * cos(twist) - lz * sin(twist), -v, lx * sin(twist) + lz * cos(twist)))
		grid.append(row)
	for j2: int in range(nv):
		for i2: int in range(nu):
			var p00: Vector3 = grid[j2][i2]
			var p10: Vector3 = grid[j2][i2 + 1]
			var p01: Vector3 = grid[j2 + 1][i2]
			var p11: Vector3 = grid[j2 + 1][i2 + 1]
			var n := ((p01 - p00).cross(p10 - p00)).normalized()
			if n.length_squared() < 1e-6:
				n = Vector3.BACK
			var c0 := Color(1.0, 1.0, 1.0)
			var c1 := Color(0.86, 0.80, 0.92)
			_tri(st, [p00, n, Vector2(float(i2) / float(nu), float(j2) / float(nv)), c0],
				[p10, n, Vector2(float(i2 + 1) / float(nu), float(j2) / float(nv)), c0],
				[p01, n, Vector2(float(i2) / float(nu), float(j2 + 1) / float(nv)), c1])
			_tri(st, [p10, n, Vector2(float(i2 + 1) / float(nu), float(j2) / float(nv)), c0],
				[p11, n, Vector2(float(i2 + 1) / float(nu), float(j2 + 1) / float(nv)), c1],
				[p01, n, Vector2(float(i2) / float(nu), float(j2 + 1) / float(nv)), c1])
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


# ==============================================================================
# STATION LUNG LAYOUT & 3D COLONIAL FLUE SPAWNER
# ==============================================================================

static func layout_station_lungs(station_id: String, sampler: RefCounted) -> Dictionary:
	## Deterministic station-specific layout matching our 6 exported heightfields AND `LUNG.layout` (`41-biome-lung-data.js`).
	var out := {
		"lungs": [],
		"mouths": [],
		"bells": [],
		"husks": [],
		"lawns": [],
		"sphincters": [],
		"shed_husks": [],
	}
	var wx := 0.622
	var wz := 0.783

	var specs: Array = []
	match station_id:
		"mouths":
			specs = [
				{"id": "lung0", "ox": -8.0, "oz": -42.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 340.0, "step": 8.0, "r": 3.2, "dead": false, "young": false, "hand": 1, "well": Vector3(4.5, 2999.95, -26.5), "lawn": [168.0, 54.0]},
				{"id": "lung1", "ox": 118.0, "oz": -40.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 340.0, "step": 8.0, "r": 2.7, "dead": false, "young": false, "hand": 1, "well": Vector3(129.0, 2999.95, -24.5), "lawn": [136.0, 44.0]},
				{"id": "lung2_husk", "ox": -128.0, "oz": -42.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 320.0, "step": 8.0, "r": 2.9, "dead": true, "young": false, "hand": 1},
			]
		"bells":
			specs = [
				{"id": "lung_bell0", "ox": -12.0, "oz": 290.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 264.0, "step": 8.0, "r": 3.1, "dead": false, "young": false, "hand": 1, "cut_top": true, "has_bell": true},
				{"id": "lung_bell1", "ox": 86.0, "oz": 286.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 262.0, "step": 8.0, "r": 2.6, "dead": false, "young": false, "hand": 1, "cut_top": true, "has_bell": true},
				{"id": "lung_bell_husk", "ox": -105.0, "oz": 284.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 258.0, "step": 8.0, "r": 2.8, "dead": true, "young": false, "hand": 1, "cut_top": true, "has_bell": true},
				{"id": "lung_bell_young", "ox": 36.0, "oz": 146.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 118.0, "step": 6.0, "r": 1.65, "dead": false, "young": true, "hand": 1, "has_bell": true},
			]
		"stair":
			specs = [
				{"id": "lung_stair_main", "ox": -16.0, "oz": 276.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 552.0, "step": 8.0, "r": 3.5, "dead": false, "young": false, "hand": 1, "cut_top": true, "sin_x": [9.0, 0.013], "stair_lung": true},
				{"id": "lung_stair_east", "ox": 124.0, "oz": 268.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 530.0, "step": 9.0, "r": 2.5, "dead": false, "young": false, "hand": 1, "cut_top": true},
			]
		"husks":
			specs = [
				# Guaranteed Taboo Left-Handed Mirror Lung (`Levtobredos`, `hand == -1`, `mirror == true`) on level eastern paramo rim lip!
				{"id": "lung_mirror_levto", "ox": 64.0, "oz": 104.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 360.0, "step": 8.0, "r": 3.2, "dead": false, "young": false, "hand": -1, "well": Vector3(76.5, 2463.8, 115.5), "lawn": [118.0, 38.0]},
				# Severed upper stump of landslide-collapsed husk on western rim
				{"id": "lung_severed_west", "ox": -88.0, "oz": 88.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 115.0, "step": 8.0, "r": 3.2, "dead": true, "young": false, "hand": 1},
				# Stage 1, 2 & 3 Regenerating Young Pioneer Lungs climbing upslope from lower talus with pale steaming meristem tips!
				{"id": "lung_pioneer_s3", "ox": -22.0, "oz": 14.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 220.0, "step": 6.0, "r": 2.15, "dead": false, "young": true, "hand": 1, "has_bell": true},
				{"id": "lung_pioneer_s2", "ox": 16.0, "oz": -38.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 150.0, "step": 6.0, "r": 1.65, "dead": false, "young": true, "hand": 1, "has_bell": true},
				{"id": "lung_pioneer_s1", "ox": -44.0, "oz": -74.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 88.0, "step": 5.0, "r": 1.25, "dead": false, "young": true, "hand": 1, "has_bell": true},
			]
		"mariobredos":
			specs = [
				# Marios Bredos: Great Mouth (`bore ~ 5.6 m`, `yield ~ 19.8 m3/day`) supplying Mariobreduuelos!
				{"id": "lung_marios_bredos", "ox": -14.0, "oz": -76.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 230.0, "step": 8.0, "r": 4.0, "dead": false, "young": false, "hand": 1, "well": Vector3(-1.5, 3119.05, -55.0), "lawn": [195.0, 66.0], "stair_lung": true},
				{"id": "lung_mario_east", "ox": 122.0, "oz": -80.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 225.0, "step": 8.0, "r": 2.6, "dead": false, "young": false, "hand": 1, "lawn": [128.0, 40.0]},
			]
		"tin-flume":
			specs = [
				{"id": "lung_tf_east", "ox": 34.0, "oz": 284.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 240.0, "step": 8.0, "r": 2.9, "dead": false, "young": false, "hand": 1, "cut_top": true, "has_bell": true},
				{"id": "lung_tf_west", "ox": -78.0, "oz": 284.0, "nx": 0.0, "nz": -1.0, "d0": 0.0, "d1": 240.0, "step": 8.0, "r": 2.5, "dead": false, "young": false, "hand": 1, "cut_top": true, "has_bell": true},
			]

	for idx: int in range(specs.size()):
		var sp: Dictionary = specs[idx]
		var lid := str(sp["id"])
		var r := float(sp["r"])
		var wall := 0.28 * r
		var bore := 2.0 * (r - wall)
		var dead := bool(sp.get("dead", false))
		var young := bool(sp.get("young", false))
		var hand := int(sp.get("hand", 1))
		var cut_top := bool(sp.get("cut_top", false))
		var step_m := float(sp.get("step", 8.0))
		var d0 := float(sp.get("d0", 0.0))
		var d1 := float(sp.get("d1", 260.0))
		var ox := float(sp["ox"])
		var oz := float(sp["oz"])
		var nx := float(sp["nx"])
		var nz := float(sp["nz"])
		var sin_cfg: Array = sp.get("sin_x", [])

		var pts: Array[Vector3] = []
		var d := d0
		while d <= d1 + 0.01:
			var gz_p := oz + nz * d
			var gx_p := ox + nx * d
			if sin_cfg.size() == 2:
				gx_p += float(sin_cfg[0]) * sin(gz_p * float(sin_cfg[1]))
			var th := float(sampler.call("terrain_h", gx_p, gz_p))
			var nrm: Vector3 = sampler.call("terrain_normal", gx_p, gz_p, 2.0) if sampler.has_method("terrain_normal") else Vector3.UP
			nrm = nrm.normalized() if nrm.length_squared() > 1e-4 else Vector3.UP
			# Stand axis 0.76 * r off the scarp surface along terrain normal so back wall hugs rock & bore clears it cleanly!
			var p3 := Vector3(gx_p, th, gz_p) + nrm * (r * 0.76)
			pts.append(p3)
			d += step_m

		# Monotone height from foot (`pts[-1]`) up to top (`pts[0]`): bridges free across hollow/bench lips!
		for i_m: int in range(pts.size() - 2, -1, -1):
			if pts[i_m].y < pts[i_m + 1].y:
				pts[i_m].y = pts[i_m + 1].y
		if pts.size() < 4:
			continue

		# Build clonal pressure-banded `rings` from foot (`F[0]`) to top (`F[-1]`)
		var F: Array[Vector3] = pts.duplicate()
		F.reverse()
		var acc: Array[float] = [0.0]
		for fi: int in range(1, F.size()):
			acc.append(acc[fi - 1] + F[fi].distance_to(F[fi - 1]))
		var total_len := acc[acc.size() - 1]
		var rings: Array = []
		var s := 0.0
		var rn := 0
		while s < total_len - 1.0:
			var r_len := 22.0 + 26.0 * KRand.unit(KRand._hash3(0x1A6, idx, rn, 0xA5))
			if total_len - s - r_len < 10.0:
				r_len = total_len - s
			var p_a := _sample_poly_at(F, acc, s)
			var p_b := _sample_poly_at(F, acc, s + r_len)
			var p_mid := _sample_poly_at(F, acc, s + r_len * 0.5)
			var atm := BreathStates.lung_atm_at(p_mid.y)
			var band := BreathStates.lung_band_at(atm)
			var taper := 1.0 - (0.24 * clampf((s + r_len * 0.5) / maxf(total_len, 1.0), 0.0, 1.0) if young else 0.0)
			rings.append({
				"id": "%s.r%d" % [lid, rn],
				"lung": lid,
				"n": rn,
				"a": p_a,
				"b": p_b,
				"mid": p_mid,
				"s0": s,
				"s1": s + r_len,
				"len": r_len,
				"atm": atm,
				"band": int(band.get("i", 0)),
				"band_name": str(band.get("name", "sage")),
				"col": band.get("col", [0.44, 0.52, 0.38]),
				"r": r * taper,
				"dead": dead,
			})
			s += r_len
			rn += 1

		var lung_rec := {
			"id": lid,
			"r": r,
			"wall": wall,
			"bore": bore,
			"pts": pts,
			"F": F,
			"acc": acc,
			"len": total_len,
			"hand": hand,
			"mirror": hand < 0,
			"dead": dead,
			"young": young,
			"live": not dead,
			"cut_top": cut_top,
			"stair_lung": bool(sp.get("stair_lung", false)),
			"rings": rings,
			"atm0": float(rings[0]["atm"]),
			"atm1": float(rings[rings.size() - 1]["atm"]),
		}
		(out["lungs"] as Array).append(lung_rec)
		if dead:
			(out["husks"] as Array).append(lid)

		# Mouth on paramo lip (`!young && !cut_top`)
		if not young and not cut_top:
			var top_p := pts[0]
			var gy := float(sampler.call("terrain_h", top_p.x, top_p.z))
			var mr := r * 1.24
			var well_v: Vector3 = sp.get("well", Vector3(top_p.x + wx * mr * 2.2, gy - 0.5, top_p.z + wz * mr * 2.2))
			var yield_m3 := 0.0 if dead else _compute_yield_m3(bore)
			var m_rec := {
				"id": lid + ".mouth",
				"lung": lid,
				"x": top_p.x,
				"y": gy,
				"z": top_p.z,
				"r": mr,
				"collar": mr * 1.36,
				"lean": Vector2(wx, wz),
				"live": not dead,
				"mirror": hand < 0,
				"hand": hand,
				"yield": yield_m3,
				"atm": float(lung_rec["atm1"]),
				"well": well_v,
			}
			(out["mouths"] as Array).append(m_rec)
			lung_rec["mouth_rec"] = m_rec

			if not dead and sp.has("lawn"):
				var lw_arr: Array = sp["lawn"]
				var l_len := float(lw_arr[0])
				var l_wid := float(lw_arr[1])
				(out["lawns"] as Array).append({
					"id": lid + ".lawn",
					"lung": lid,
					"ox": top_p.x,
					"oz": top_p.z,
					"x": top_p.x + wx * (l_len * 0.5 + 8.0),
					"z": top_p.z + wz * (l_len * 0.5 + 8.0),
					"ax": wx,
					"az": wz,
					"len": l_len,
					"w": l_wid,
				})

		# Intake Bell at scarp foot (`has_bell`)
		if bool(sp.get("has_bell", false)):
			var foot_p := pts[pts.size() - 1]
			var br := r * 2.45
			var b_rec := {
				"id": lid + ".bell",
				"lung": lid,
				"x": foot_p.x,
				"y": foot_p.y,
				"z": foot_p.z,
				"r": br,
				"face": Vector2(nx, nz),
				"live": not dead,
				"hand": hand,
				"atm": float(lung_rec["atm0"]),
			}
			(out["bells"] as Array).append(b_rec)
			lung_rec["bell_rec"] = b_rec

		# Sphincters at ring joints (every 2nd ring in station space so rest platforms & `:sphincter` hazards sit inside the 640 m box!)
		if not dead:
			for ri: int in range(1, rings.size()):
				if ri % 2 == 0:
					var R_d: Dictionary = rings[ri]
					var sp_pt: Vector3 = R_d["a"]
					if absf(sp_pt.x) < 285.0 and absf(sp_pt.z) < 285.0:
						(out["sphincters"] as Array).append({
							"id": str(R_d["id"]) + ".sph",
							"lung": lid,
							"x": sp_pt.x,
							"y": sp_pt.y,
							"z": sp_pt.z,
							"r": float(R_d["r"]),
							"dir": ((R_d["b"] as Vector3) - (R_d["a"] as Vector3)).normalized(),
						})

	# Shed snapped pressure-banded `Huscos` ring-drums tumbled down sturzstrom talus (`husks`, `bells`, `stair`)
	if station_id in ["husks", "bells", "stair"]:
		var n_drums := 22 if station_id == "husks" else 7
		var rng_d := KRand.Stream.new(0x4855534B + station_id.hash())
		for di: int in range(n_drums):
			var dx := 0.0
			var dz := 0.0
			var birth_atm := 1.25
			if station_id == "husks":
				dx = lerpf(-68.0, 36.0, rng_d.next())
				dz = lerpf(-115.0, 66.0, rng_d.next())
				# Drums tumbled from higher up the scarp carry bone/rust/ochre/sage pressure bands onto lower talus!
				birth_atm = lerpf(1.04, 1.36, rng_d.next())
			elif station_id == "bells":
				dx = lerpf(-135.0, -58.0, rng_d.next()) if di % 2 == 0 else lerpf(-45.0, 115.0, rng_d.next())
				dz = lerpf(-42.0, 22.0, rng_d.next())
				birth_atm = lerpf(1.32, 1.54, rng_d.next())
			else:
				dx = 48.0 + lerpf(-22.0, 24.0, rng_d.next())
				dz = lerpf(-120.0, 110.0, rng_d.next())
				birth_atm = lerpf(1.14, 1.34, rng_d.next())
			var dy := float(sampler.call("terrain_h", dx, dz))
			var dr := lerpf(1.6, 3.1, rng_d.next())
			var dlen := lerpf(7.5, 16.5, rng_d.next())
			var band_d := BreathStates.lung_band_at(birth_atm)
			(out["shed_husks"] as Array).append({
				"x": dx,
				"y": dy + dr * 0.58,
				"z": dz,
				"r": dr,
				"len": dlen,
				"yaw": rng_d.next() * TAU,
				"pitch": (rng_d.next() - 0.5) * 0.34,
				"atm": birth_atm,
				"col": band_d.get("col", [0.62, 0.40, 0.24]),
			})

	return out


static func _compute_yield_m3(bore: float) -> float:
	var area := PI * bore * bore * 0.25
	var rho := 1.6
	var dawn := area * 2.5 * rho * 4.1e-3 * 5.0 * 3600.0 * 0.9
	var day := area * 8.0 * rho * 1.0e-3 * 8.0 * 3600.0 * 0.95
	return roundf(((dawn + day) / 1000.0) * 10.0) / 10.0


static func _sample_poly_at(pts: Array[Vector3], acc: Array[float], q: float) -> Vector3:
	var j := 0
	while j + 1 < acc.size() - 1 and acc[j + 1] < q:
		j += 1
	var denom := maxf(acc[j + 1] - acc[j], 1e-4)
	var t := clampf((q - acc[j]) / denom, 0.0, 1.0)
	return pts[j].lerp(pts[j + 1], t)


static func _basis_along_segment(dir: Vector3, nrm_hint: Vector3, sx: float, sy: float, sz: float) -> Basis:
	var vy := dir.normalized() if dir.length_squared() > 1e-6 else Vector3.UP
	var vz := nrm_hint - vy * nrm_hint.dot(vy)
	if vz.length_squared() < 1e-5:
		vz = Vector3.BACK - vy * vy.z
	vz = vz.normalized()
	var vx := vy.cross(vz).normalized()
	return Basis(vx * sx, vy * sy, vz * sz)


static func spawn_station_lungs(
	parent: Node3D,
	layout: Dictionary,
	struct_meshes: Dictionary,
	sampler: RefCounted
) -> Dictionary:
	var root := Node3D.new()
	root.name = "ClivobredosColonialLungs"
	parent.add_child(root)

	var bufs := {
		"lring": [], "lbore": [], "ljoint": [], "lhusk": [], "lhuskbore": [],
		"lmouth": [], "lcollar": [], "lcomb": [], "ldrip": [],
		"lbell": [], "lhold": [], "lfringe": [], "lfringeout": [], "lyoungtip": [],
	}
	var walk_body := StaticBody3D.new()
	walk_body.name = "WalkableLungBoresBody"
	root.add_child(walk_body)
	var walk_strips := 0

	for l_v: Variant in layout["lungs"]:
		var l: Dictionary = l_v
		var F: Array[Vector3] = l["F"]
		var acc: Array[float] = l["acc"]
		var total := float(l["len"])
		var rings: Array = l["rings"]
		var hand := float(int(l["hand"]))
		var dead := bool(l["dead"])
		var young := bool(l["young"])
		var ri := 0

		for i: int in range(F.size() - 1):
			var p_a := F[i]
			var p_b := F[i + 1]
			var mid_s := (acc[i] + acc[i + 1]) * 0.5
			while ri + 1 < rings.size() and mid_s > float(rings[ri]["s1"]):
				ri += 1
			var R: Dictionary = rings[ri]
			var seg_vec := p_b - p_a
			var seg_len := seg_vec.length()
			if seg_len < 0.05:
				continue
			var mid_p := (p_a + p_b) * 0.5
			if absf(mid_p.x) > 355.0 or absf(mid_p.z) > 355.0:
				continue
			var nrm: Vector3 = sampler.call("terrain_normal", mid_p.x, mid_p.z, 2.0) if sampler.has_method("terrain_normal") else Vector3.UP
			var rr := float(R["r"])
			if not dead and total - mid_s < 24.0:
				rr *= lerpf(0.82, 1.0, clampf((total - mid_s) / 24.0, 0.0, 1.0))

			var band_arr: Array = R["col"]
			var bc := Vector3(float(band_arr[0]), float(band_arr[1]), float(band_arr[2]))
			var tip_w := clampf(1.0 - (total - mid_s) / 24.0, 0.0, 1.0) if (not dead and total - mid_s < 24.0) else 0.0
			var c_srgb := bc.lerp(PALE_SRGB, tip_w * 0.78)
			if dead:
				c_srgb = bc.lerp(BONE_SRGB, 0.68)
			var col_lin := _srgb_lin(c_srgb.x, c_srgb.y, c_srgb.z)
			var lag := 0.85 * clampf(mid_s / maxf(total, 1.0), 0.0, 1.0)
			# Overlap segment length by +4% so helical seams never show hairline gaps on curves!
			var bas := _basis_along_segment(seg_vec, nrm, rr * hand, seg_len * 1.04, rr)
			var xf := Transform3D(bas, p_a)

			if dead:
				(bufs["lhusk"] as Array).append([xf, col_lin, Color.BLACK])
				(bufs["lhuskbore"] as Array).append([xf, _srgb_lin(0.56, 0.52, 0.45), Color.BLACK])
			else:
				var cust := Color(lag, 0.5, 0.5, 1.0)
				(bufs["lring"] as Array).append([xf, col_lin, cust])
				(bufs["lbore"] as Array).append([xf, _srgb_lin(0.84, 0.76, 0.72), cust])

			# Walkable `StaticBody3D` box strip along the lower bore floor inside core range!
			if absf(mid_p.x) < 260.0 and absf(mid_p.z) < 260.0:
				var cs := CollisionShape3D.new()
				var box := BoxShape3D.new()
				box.size = Vector3(rr * 1.15, 0.35, seg_len * 1.04)
				cs.shape = box
				var z_ax := seg_vec.normalized()
				var x_ax := Vector3.UP.cross(z_ax)
				x_ax = x_ax.normalized() if x_ax.length_squared() > 1e-4 else Vector3.RIGHT
				var y_ax := z_ax.cross(x_ax).normalized()
				cs.transform = Transform3D(Basis(x_ax, y_ax, z_ax), mid_p - y_ax * (rr * 0.52))
				walk_body.add_child(cs)
				walk_strips += 1

		# Sphincter joint collars at every clonal ring seam (`!dead`)
		if not dead:
			for rj: int in range(1, rings.size()):
				var Rj: Dictionary = rings[rj]
				var jp: Vector3 = Rj["a"]
				if absf(jp.x) > 330.0 or absf(jp.z) > 330.0:
					continue
				var dir_j := ((Rj["b"] as Vector3) - jp).normalized()
				var jr := float(Rj["r"])
				var jc_arr: Array = Rj["col"]
				var j_col := _srgb_lin(float(jc_arr[0]) * 0.86, float(jc_arr[1]) * 0.86, float(jc_arr[2]) * 0.86)
				var j_bas := _basis_along_segment(dir_j, Vector3.UP, jr * hand, jr, jr)
				(bufs["ljoint"] as Array).append([Transform3D(j_bas, jp), j_col, Color.BLACK])

		# Young regenerating pioneer lung growing-tip meristem nozzle!
		if young:
			var top_y := F[F.size() - 1]
			var prev_y := F[F.size() - 2]
			var t_dir := (top_y - prev_y).normalized()
			var tr := float((rings[rings.size() - 1] as Dictionary)["r"])
			var t_bas := _basis_along_segment(t_dir, Vector3.UP, tr * hand, tr * 1.35, tr)
			(bufs["lyoungtip"] as Array).append([
				Transform3D(t_bas, top_y - t_dir * 0.15),
				_srgb_lin(PALE_SRGB.x, PALE_SRGB.y, PALE_SRGB.z),
				Color(0.85, 0.5, 0.5, 1.0)
			])

		# Exhale Mouth (`Uxomouthos`), Weeping Collar, Baleen Throat Comb & Condensate Drip Beads
		if l.has("mouth_rec"):
			var Mo: Dictionary = l["mouth_rec"]
			var mx := float(Mo["x"])
			var my := float(Mo["y"])
			var mz := float(Mo["z"])
			var mr := float(Mo["r"])
			var lean: Vector2 = Mo["lean"]
			var m_ax := Vector3(lean.x * 0.40, 1.0, lean.y * 0.40).normalized()
			var m_bas := _basis_along_segment(m_ax, Vector3.BACK, mr * hand, mr * 1.28, mr)
			var b1_col: Array = BreathStates.lung_band_at(float(l["atm1"])).get("col", [0.80, 0.76, 0.68])
			var mc_srgb := BONE_SRGB if dead else Vector3(float(b1_col[0]), float(b1_col[1]), float(b1_col[2])).lerp(PALE_SRGB, 0.52)
			var y0 := my - mr * 0.26
			(bufs["lmouth"] as Array).append([Transform3D(m_bas, Vector3(mx, y0, mz)), _srgb_lin(mc_srgb.x, mc_srgb.y, mc_srgb.z), Color.BLACK])

			var col_r := float(Mo["collar"])
			var col_bas := Basis.IDENTITY.scaled(Vector3(col_r, mr * 0.56, col_r))
			var col_tint := _srgb_lin(0.58, 0.54, 0.48) if dead else Color.WHITE
			(bufs["lcollar"] as Array).append([Transform3D(col_bas, Vector3(mx, my - 0.18, mz)), col_tint, Color.BLACK])

			if not dead:
				(bufs["lcomb"] as Array).append([Transform3D(m_bas, Vector3(mx, y0, mz)), Color.WHITE, Color.BLACK])
				for dk: int in range(18):
					var da := float(dk) / 18.0 * TAU
					var drx := col_r * 1.22
					var dpx := mx + cos(da) * drx
					var dpz := mz + sin(da) * drx
					var dpy := float(sampler.call("terrain_h", dpx, dpz)) + 0.18
					(bufs["ldrip"] as Array).append([
						Transform3D(Basis.IDENTITY.scaled(Vector3(0.08, 0.11, 0.08)), Vector3(dpx, dpy, dpz)),
						Color.WHITE,
						Color.BLACK
					])

		# Intake Bell (`Andemouthos`), 4 Chitin Holdfast Pillars, Throat Comb & 28 Alternating Strainer Fringes
		if l.has("bell_rec"):
			var B: Dictionary = l["bell_rec"]
			var bx := float(B["x"])
			var by := float(B["y"])
			var bz := float(B["z"])
			var br := float(B["r"])
			var face: Vector2 = B["face"]
			var b_ax := Vector3(face.x * 0.72, 0.68, face.y * 0.72).normalized()
			var bs := br / 2.60
			var b_bas_unit := _basis_along_segment(b_ax, Vector3.UP, 1.0, 1.0, 1.0)
			var b_bas := _basis_along_segment(b_ax, Vector3.UP, bs * hand, bs * 1.40, bs)
			var b0_col: Array = BreathStates.lung_band_at(float(l["atm0"])).get("col", [0.20, 0.40, 0.44])
			var bc_srgb := BONE_SRGB if dead else Vector3(float(b0_col[0]), float(b0_col[1]), float(b0_col[2]))
			(bufs["lbell"] as Array).append([Transform3D(b_bas, Vector3(bx, by, bz)), _srgb_lin(bc_srgb.x, bc_srgb.y, bc_srgb.z), Color.BLACK])

			for hk: int in range(4):
				var ha := float(hk) / 4.0 * TAU + 0.42
				var hx := bx + cos(ha) * bs * 1.30
				var hz := bz + sin(ha) * bs * 1.30
				var hy := float(sampler.call("terrain_h", hx, hz))
				var hh := maxf(by - hy + 0.65 + bs * 0.25, 1.4)
				var h_bas := Basis.IDENTITY.scaled(Vector3(bs * 0.52, hh, bs * 0.52))
				(bufs["lhold"] as Array).append([Transform3D(h_bas, Vector3(hx, hy - 0.55, hz)), _srgb_lin(0.46, 0.36, 0.34), Color.BLACK])

			if not dead:
				var cb_bas := _basis_along_segment(b_ax, Vector3.UP, bs * 1.12 * hand, bs * 0.96, bs * 1.12)
				(bufs["lcomb"] as Array).append([Transform3D(cb_bas, Vector3(bx, by, bz)), Color.WHITE, Color.BLACK])
				for fk: int in range(28):
					var fa := float(fk) / 28.0 * TAU
					var lip_local := Vector3(cos(fa) * 2.52 * bs, 1.04 * bs * 1.40, sin(fa) * 2.52 * bs)
					var lip_w := b_bas_unit * lip_local
					var fp := Vector3(bx, by, bz) + lip_w
					var flen := bs * (1.65 + 0.75 * KRand.unit(KRand._hash3(0x1A6, fk, int(absf(bx)), 0xF51)))
					var f_yaw := atan2(lip_w.x, lip_w.z)
					var f_bas_rot := Basis(Vector3.UP, f_yaw)
					var f_bas := Basis(f_bas_rot.x * (bs * 0.95), f_bas_rot.y * flen, f_bas_rot.z * (bs * 0.95))
					var inw_w := (-lip_w.normalized() - b_ax * 0.45).normalized()
					var outw_w := (lip_w.normalized() + b_ax * 0.60).normalized()
					# Convert world bend direction into fringe local space (`f_bas_rot.inverse() * dir_w`)
					var loc_in := (f_bas_rot.inverse() * inw_w).normalized()
					var loc_out := (f_bas_rot.inverse() * outw_w).normalized()
					if fk % 2 == 0:
						var c_in := Color(0.0, loc_in.x * 0.5 + 0.5, loc_in.y * 0.5 + 0.5, loc_in.z * 0.5 + 0.5)
						(bufs["lfringe"] as Array).append([Transform3D(f_bas, fp), _srgb_lin(0.44, 0.30, 0.56), c_in])
					else:
						var c_out := Color(0.0, loc_out.x * 0.5 + 0.5, loc_out.y * 0.5 + 0.5, loc_out.z * 0.5 + 0.5)
						(bufs["lfringeout"] as Array).append([Transform3D(f_bas, fp), _srgb_lin(0.52, 0.38, 0.64), c_out])

	# Shed collapsed pressure-banded `Huscos` ring-drums on talus
	for sh_v: Variant in layout["shed_husks"]:
		var H: Dictionary = sh_v
		var hr := float(H["r"])
		var hlen := float(H["len"])
		var hyaw := float(H["yaw"])
		var hpitch := float(H["pitch"])
		var hdir := Vector3(sin(hyaw) * cos(hpitch), sin(hpitch), cos(hyaw) * cos(hpitch)).normalized()
		var hbas := _basis_along_segment(hdir, Vector3.UP, hr, hlen, hr)
		var hp0 := Vector3(float(H["x"]), float(H["y"]), float(H["z"])) - hdir * (hlen * 0.5)
		var hc_arr: Array = H["col"]
		var hc_srgb := Vector3(float(hc_arr[0]), float(hc_arr[1]), float(hc_arr[2])).lerp(BONE_SRGB, 0.64)
		var hxf := Transform3D(hbas, hp0)
		(bufs["lhusk"] as Array).append([hxf, _srgb_lin(hc_srgb.x, hc_srgb.y, hc_srgb.z), Color.BLACK])
		(bufs["lhuskbore"] as Array).append([hxf, _srgb_lin(0.54, 0.50, 0.44), Color.BLACK])

	var total_parts := 0
	for k: String in bufs.keys():
		var items: Array = bufs[k]
		if items.is_empty() or not struct_meshes.has(k):
			continue
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.use_custom_data = true
		mm.mesh = struct_meshes[k] as Mesh
		mm.instance_count = items.size()
		for ii: int in range(items.size()):
			var row: Array = items[ii]
			mm.set_instance_transform(ii, row[0] as Transform3D)
			mm.set_instance_color(ii, row[1] as Color)
			mm.set_instance_custom_data(ii, row[2] as Color)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("MM_Lung_" + k).validate_node_name()
		mmi.multimesh = mm
		root.add_child(mmi)
		total_parts += items.size()

	return {
		"lungs_count": (layout["lungs"] as Array).size(),
		"mouths_count": (layout["mouths"] as Array).size(),
		"bells_count": (layout["bells"] as Array).size(),
		"husks_count": (layout["husks"] as Array).size(),
		"shed_husks_count": (layout["shed_husks"] as Array).size(),
		"structural_instances": total_parts,
		"walk_bore_strips": walk_strips,
	}


# ==============================================================================
# 19 INDIVIDUAL 5-STAGE (`0..4`) SPECIES MESH BUILDERS
# ==============================================================================

static func _build_species_stage(sp: String, stage_idx: int, mats: Dictionary) -> ArrayMesh:
	var st_scale: float = [0.28, 0.50, 0.74, 1.00, 1.28][clampi(stage_idx, 0, 4)]
	match sp:
		"fallout":
			return _build_fallout_stage(stage_idx, st_scale, mats["foliage_matte"])
		"dewcoil":
			return _build_dewcoil_stage(stage_idx, st_scale, mats["guild_flesh"])
		"rimecap":
			return _build_rimecap_stage(stage_idx, st_scale, mats["guild_crust"])
		"sporesail":
			return _build_sporesail_stage(stage_idx, st_scale, mats["guild_vane"])
		"warmcup":
			return _build_warmcup_stage(stage_idx, st_scale, mats["guild_flesh"])
		"frostlip":
			return _build_frostlip_stage(stage_idx, st_scale, mats["guild_crust"])
		"sporerim":
			return _build_sporerim_stage(stage_idx, st_scale, mats["guild_chitin"])
		"holdclaw":
			return _build_holdclaw_stage(stage_idx, st_scale, mats["guild_chitin"])
		"mistfunnel":
			return _build_mistfunnel_stage(stage_idx, st_scale, mats["guild_funnel"])
		"sumpfilter":
			return _build_sumpfilter_stage(stage_idx, st_scale, mats["guild_flesh"])
		"coldcup":
			return _build_coldcup_stage(stage_idx, st_scale, mats["guild_coldcup"])
		"etchskirt":
			return _build_etchskirt_stage(stage_idx, st_scale, mats["guild_crust"])
		"ribwalk":
			return _build_ribwalk_stage(stage_idx, st_scale, mats["guild_chitin"])
		"ventvalve":
			return _build_ventvalve_stage(stage_idx, st_scale, mats["guild_valve"])
		"gutterskin":
			return _build_gutterskin_stage(stage_idx, st_scale, mats["guild_flesh"])
		"huskmoss":
			return _build_huskmoss_stage(stage_idx, st_scale, mats["guild_velvet"])
		"borepleat":
			return _build_borepleat_stage(stage_idx, st_scale, mats["guild_borepleat"])
		"spiral_coilbark":
			return _build_spiral_tree_stage(stage_idx, st_scale, true, mats)
		"hyperjungle_ironbark":
			return _build_spiral_tree_stage(stage_idx, st_scale, false, mats)
	return _build_rimecap_stage(stage_idx, st_scale, mats["guild_crust"])


static func _append_tube(
	st: SurfaceTool,
	pts: Array[Vector3],
	rads: Array[float],
	segs: int,
	col_base: Color,
	col_tip: Color,
	twist_turns: float = 0.0,
	flute_n: int = 0,
	flute_amp: float = 0.0
) -> void:
	var rings: Array = []
	var u_vals: Array[float] = []
	for i: int in range(pts.size()):
		var u := float(i) / float(maxi(pts.size() - 1, 1))
		u_vals.append(u)
		var tang: Vector3
		if i == 0:
			tang = (pts[1] - pts[0]).normalized()
		elif i == pts.size() - 1:
			tang = (pts[i] - pts[i - 1]).normalized()
		else:
			tang = (pts[i + 1] - pts[i - 1]).normalized()
		if tang.length_squared() < 1e-5:
			tang = Vector3.UP
		var up_ref := Vector3.BACK if absf(tang.y) > 0.90 else Vector3.UP
		var side := up_ref.cross(tang).normalized()
		var nrm_up := tang.cross(side).normalized()
		var r := rads[i]
		var ring: Array = []
		var c_ring := col_base.lerp(col_tip, u)
		for s: int in range(segs + 1):
			var a := float(s % segs) / float(segs) * TAU
			var fl := 1.0 + (flute_amp * cos(float(flute_n) * (a - u * twist_turns * TAU)) if flute_n > 0 else 0.0)
			var dir := side * cos(a) + nrm_up * sin(a)
			ring.append([pts[i] + dir * (r * fl), dir, Vector2(float(s) / float(segs), u * 2.2), c_ring])
		rings.append(ring)
	for i2: int in range(rings.size() - 1):
		for s2: int in range(segs):
			_tri(st, rings[i2][s2], rings[i2 + 1][s2], rings[i2][s2 + 1])
			_tri(st, rings[i2][s2 + 1], rings[i2 + 1][s2], rings[i2 + 1][s2 + 1])


static func _append_leaf_blade(
	st: SurfaceTool,
	origin: Vector3,
	dir_fwd: Vector3,
	dir_up: Vector3,
	len_m: float,
	wid_m: float,
	droop: float,
	col_base: Color,
	col_tip: Color
) -> void:
	var fwd := dir_fwd.normalized() if dir_fwd.length_squared() > 1e-5 else Vector3.FORWARD
	var side := dir_up.cross(fwd)
	side = side.normalized() if side.length_squared() > 1e-5 else Vector3.RIGHT
	var up := fwd.cross(side).normalized()

	var nu := 4
	var nv := 5
	var grid: Array = []
	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv)
		var env := sin(pow(v, 0.72) * PI)
		var row: Array[Vector3] = []
		for iu: int in range(nu + 1):
			var s := (float(iu) / float(nu) - 0.5) * 2.0
			var camber := 0.04 * len_m * (1.0 - s * s) * sin(v * PI)
			var p := origin + fwd * (v * len_m) + side * (s * wid_m * 0.5 * env) + up * (camber - droop * v * v * len_m)
			row.append(p)
		grid.append(row)
	for iv2: int in range(nv):
		var c0 := col_base.lerp(col_tip, float(iv2) / float(nv))
		var c1 := col_base.lerp(col_tip, float(iv2 + 1) / float(nv))
		for iu2: int in range(nu):
			var p00: Vector3 = grid[iv2][iu2]
			var p10: Vector3 = grid[iv2][iu2 + 1]
			var p01: Vector3 = grid[iv2 + 1][iu2]
			var p11: Vector3 = grid[iv2 + 1][iu2 + 1]
			var n := ((p01 - p00).cross(p10 - p00)).normalized()
			if n.length_squared() < 1e-6:
				n = up
			_tri(st, [p00, n, Vector2(0.0, 0.0), c0], [p10, n, Vector2(1.0, 0.0), c0], [p01, n, Vector2(0.0, 1.0), c1])
			_tri(st, [p10, n, Vector2(1.0, 0.0), c0], [p11, n, Vector2(1.0, 1.0), c1], [p01, n, Vector2(0.0, 1.0), c1])


static func _append_param_grid(
	st: SurfaceTool,
	nu: int,
	nv: int,
	wrap_u: bool,
	eval_fn: Callable
) -> void:
	var pts: Array = []
	var cols: Array = []
	for iv: int in range(nv + 1):
		var v := float(iv) / float(nv)
		var prow: Array[Vector3] = []
		var crow: Array[Color] = []
		for iu: int in range(nu + 1):
			var u := float(iu % nu) / float(nu) if (wrap_u and iu == nu) else float(iu) / float(nu)
			var res: Array = eval_fn.call(u, v)
			prow.append(res[0] as Vector3)
			crow.append(res[1] as Color)
		pts.append(prow)
		cols.append(crow)

	for iv2: int in range(nv):
		for iu2: int in range(nu):
			var n00 := _grid_nrm(pts, nu, nv, iv2, iu2, wrap_u)
			var n10 := _grid_nrm(pts, nu, nv, iv2, iu2 + 1, wrap_u)
			var n01 := _grid_nrm(pts, nu, nv, iv2 + 1, iu2, wrap_u)
			var n11 := _grid_nrm(pts, nu, nv, iv2 + 1, iu2 + 1, wrap_u)
			var uv00 := Vector2(float(iu2) / float(nu), float(iv2) / float(nv))
			var uv10 := Vector2(float(iu2 + 1) / float(nu), float(iv2) / float(nv))
			var uv01 := Vector2(float(iu2) / float(nu), float(iv2 + 1) / float(nv))
			var uv11 := Vector2(float(iu2 + 1) / float(nu), float(iv2 + 1) / float(nv))
			_tri(st, [pts[iv2][iu2], n00, uv00, cols[iv2][iu2]],
				[pts[iv2][iu2 + 1], n10, uv10, cols[iv2][iu2 + 1]],
				[pts[iv2 + 1][iu2], n01, uv01, cols[iv2 + 1][iu2]])
			_tri(st, [pts[iv2][iu2 + 1], n10, uv10, cols[iv2][iu2 + 1]],
				[pts[iv2 + 1][iu2 + 1], n11, uv11, cols[iv2 + 1][iu2 + 1]],
				[pts[iv2 + 1][iu2], n01, uv01, cols[iv2 + 1][iu2]])


static func _grid_nrm(pts: Array, nu: int, nv: int, iv: int, iu: int, wrap_u: bool) -> Vector3:
	var um := ((iu % nu - 1 + nu) % nu) if wrap_u else maxi(0, iu - 1)
	var up := ((iu % nu + 1) % nu) if wrap_u else mini(nu, iu + 1)
	var uc := (iu % nu) if wrap_u else iu
	var vm := maxi(0, iv - 1)
	var vp := mini(nv, iv + 1)
	var du := (pts[iv][up] as Vector3) - (pts[iv][um] as Vector3)
	var dv := (pts[vp][uc] as Vector3) - (pts[vm][uc] as Vector3)
	var n := dv.cross(du)
	return n.normalized() if n.length_squared() > 1e-8 else Vector3.UP


static func _commit_st(st: SurfaceTool, mat: Material) -> ArrayMesh:
	st.generate_tangents()
	var am := st.commit()
	am.surface_set_material(0, mat)
	return am


static func _build_fallout_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 1. fallout (`Gunglomagos`): lush broad-leaf hyperjungle seedlings sprouted in warm exhale plume (`3..11` stems, multi-tier cambered fronds!)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_stems := 2 + stage_idx * 2
	var c_stem := _srgb_lin(0.28, 0.48, 0.16)
	var c_leaf := _srgb_lin(0.20, 0.58, 0.14)
	var c_tip := _srgb_lin(0.54, 0.66, 0.22) if stage_idx >= 3 else _srgb_lin(0.34, 0.70, 0.20)
	for k: int in range(n_stems):
		var a := float(k) * 2.39996 + 0.35
		var off := (0.14 * sc * sqrt(float(k) / float(maxi(n_stems, 1)))) if k > 0 else 0.0
		var ox := cos(a) * off
		var oz := sin(a) * off
		var h := (0.56 + 0.16 * float(k % 3)) * sc
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for s: int in range(5):
			var u := float(s) / 4.0
			pts.append(Vector3(ox + cos(a) * 0.11 * sc * u * u, -0.03 + h * u, oz + sin(a) * 0.11 * sc * u * u))
			rads.append(lerpf(0.032, 0.012, u) * sc)
		_append_tube(st, pts, rads, 7 + stage_idx, c_stem, c_leaf)
		var n_leaves := 4 + mini(stage_idx, 3)
		for li: int in range(n_leaves):
			var la := a + float(li) * (TAU / float(n_leaves)) + 0.35
			var tier_u := 0.72 if (li % 2 == 1 and stage_idx >= 1) else 1.0
			var top_p: Vector3 = (_eval_polyline(pts, rads, tier_u))[0]
			_append_leaf_blade(
				st, top_p,
				Vector3(cos(la), 0.28 + 0.16 * float(li % 2), sin(la)), Vector3.UP,
				0.54 * sc, 0.27 * sc, 0.26, c_leaf, c_tip
			)
	return _commit_st(st, mat)


static func _build_dewcoil_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 2. dewcoil (`Deuocoilos`): right-handed spiral crozier stalk(s) holding condensate droplets in their curl!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_coils := 1 + (stage_idx / 2)
	var c_base := _srgb_lin(0.42, 0.36, 0.30)
	var c_curl := _srgb_lin(0.62, 0.56, 0.46)
	var c_drop := _srgb_lin(0.72, 0.80, 0.84)
	for ci: int in range(n_coils):
		var yaw := float(ci) * 2.15
		var ca := cos(yaw)
		var sa := sin(yaw)
		var c_sc := sc * (1.0 if ci == 0 else 0.76)
		var off_x := (0.14 * sc * ca) if ci > 0 else 0.0
		var off_z := (0.14 * sc * sa) if ci > 0 else 0.0
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		var n_stem := 7
		for k: int in range(n_stem + 1):
			var u := float(k) / float(n_stem)
			pts.append(Vector3(off_x, -0.02 + u * 0.46 * c_sc, off_z))
			rads.append(lerpf(0.046, 0.032, u) * c_sc)
		var n_sp := 22 + stage_idx * 4
		for k2: int in range(1, n_sp + 1):
			var t := float(k2) / float(n_sp)
			var ang := PI - t * TAU * (0.95 + 0.12 * float(stage_idx))
			var rr := 0.21 * c_sc * (1.0 - 0.76 * t)
			var lx := (0.21 * c_sc + cos(ang) * rr)
			var ly := 0.44 * c_sc + sin(ang) * rr
			var lz := 0.035 * c_sc * t # right-handed helical offset!
			pts.append(Vector3(off_x + lx * ca - lz * sa, ly, off_z + lx * sa + lz * ca))
			rads.append(lerpf(0.031, 0.011, t) * c_sc)
		_append_tube(st, pts, rads, 10, c_base, c_curl, 1.2, 5, 0.08)
		# Nestled condensate droplets inside curl
		for di: int in range(2 + mini(stage_idx, 2)):
			var idx_d := n_stem + 3 + di * 4
			if idx_d < pts.size():
				_append_ellipsoid(st, pts[idx_d] + Vector3(0.0, 0.025 * c_sc, 0.0), Vector3.ONE * (0.024 * c_sc), 8, 6, c_drop)
	return _commit_st(st, mat)


static func _build_rimecap_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 3. rimecap (`Argantocapos`): whorled frost-crusted cushion dome at breath-meadow border
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var nu := 18 + stage_idx * 3
	var nv := 8 + stage_idx
	var c_low := _srgb_lin(0.42, 0.44, 0.40)
	var c_rime := _srgb_lin(0.82, 0.85, 0.90)
	_append_param_grid(st, nu, nv, true, func(u: float, v: float) -> Array:
		var a := u * TAU
		var phi := v * PI * 0.5
		var whorl := 1.0 + 0.10 * cos(float(5 + stage_idx) * (a - v * 1.1)) * cos(phi)
		var r := 0.56 * sc * cos(phi) * whorl
		var y := -0.02 + 0.34 * sc * pow(sin(phi), 0.82) * whorl
		var w := smoothstep(0.38, 0.92, sin(phi))
		return [Vector3(cos(a) * r, y, sin(a) * r), c_low.lerp(c_rime, w)]
	)
	return _commit_st(st, mat)


static func _build_sporesail_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 4. sporesail (`Venosaglos`): tall right-handed helical chitinous plume-vane fin (`breath_mode = 2`)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_vanes := 1 + (1 if stage_idx >= 3 else 0)
	var c_base := _srgb_lin(0.52, 0.36, 0.26)
	var c_edge := _srgb_lin(0.78, 0.58, 0.42)
	for vi: int in range(n_vanes):
		var vsc := sc * (1.0 if vi == 0 else 0.68)
		var ox := 0.18 * sc if vi > 0 else 0.0
		_append_param_grid(st, 10 + stage_idx, 12 + stage_idx * 2, false, func(u: float, v: float) -> Array:
			var s := (u - 0.5) * 2.0
			var w_env := sin(pow(v, 0.65) * PI * 0.94) * (0.40 + 0.05 * cos(5.0 * v)) * vsc
			var tw := v * TAU * (0.38 + 0.04 * float(stage_idx))
			var x0 := s * w_env
			var z0 := (0.065 * (1.0 - s * s) + 0.02 * cos(6.0 * s)) * vsc
			var lean := 0.16 * v * v * vsc
			var px := ox + x0 * cos(tw) - z0 * sin(tw)
			var pz := x0 * sin(tw) + z0 * cos(tw) + lean
			var py := -0.02 + 1.18 * v * vsc
			return [Vector3(px, py, pz), c_base.lerp(c_edge, clampf(absf(s) * 0.65 + v * 0.35, 0.0, 1.0))]
		)
	return _commit_st(st, mat)


static func _build_warmcup_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 5. warmcup (`Tepekrateros`): cluster of `1..4` rosy-cream right-handed fluted steam-condensate chalices
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cfgs := [[0.0, 0.0, 1.0], [0.30, 0.16, 0.78], [-0.26, 0.22, 0.68], [0.06, -0.28, 0.60]]
	var n_cups := mini(1 + stage_idx, cfgs.size())
	var c_foot := _srgb_lin(0.64, 0.48, 0.44)
	var c_lip := _srgb_lin(0.90, 0.78, 0.74)
	var c_pool := _srgb_lin(0.32, 0.52, 0.54)
	for ci: int in range(n_cups):
		var cfg: Array = cfgs[ci]
		var ox := float(cfg[0]) * sc
		var oz := float(cfg[1]) * sc
		var csc := float(cfg[2]) * sc
		_append_param_grid(st, 16 + stage_idx * 2, 8, true, func(u: float, v: float) -> Array:
			var a := u * TAU
			var tw := v * 0.68
			var flute := 1.0 + 0.09 * cos(7.0 * (a - tw)) * v
			var r := (0.10 + 0.32 * pow(v, 1.42)) * flute * csc
			var y := (-0.02 + 0.86 * v + 0.035 * sin(7.0 * (a - tw)) * v) * csc
			return [Vector3(ox + cos(a) * r, y, oz + sin(a) * r), c_foot.lerp(c_lip, v)]
		)
		# Warm condensate meniscus disc inside cup
		_append_disc(st, Vector3(ox, 0.60 * csc, oz), 0.25 * csc, 14, c_pool)
	return _commit_st(st, mat)


static func _build_frostlip_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 6. frostlip (`Argantolavos`): curled frost-rimmed right-handed involute chitinous scroll anchored at y <= 0
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_body := _srgb_lin(0.56, 0.58, 0.64)
	var c_frost := _srgb_lin(0.88, 0.91, 0.96)
	_append_param_grid(st, 18 + stage_idx * 3, 8, false, func(u: float, v: float) -> Array:
		var a := u * TAU * (1.15 + 0.12 * float(stage_idx))
		var r := 0.48 * sc * (1.0 - 0.66 * u)
		var y := -0.03 + (0.68 * v) * sc * (1.0 - 0.16 * u) + 0.03 * sc * u * v
		var rime := smoothstep(0.52, 0.96, v)
		return [Vector3(cos(a) * r, y, sin(a) * r), c_body.lerp(c_frost, rime)]
	)
	return _commit_st(st, mat)


static func _build_sporerim_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 7. NEW ELABORATION 1 — sporerim (`Anatlocoros`): breath-timed noon-updraft ballistic spore-turret rosette!
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_turrets := 2 + stage_idx
	var c_base := _srgb_lin(0.44, 0.30, 0.38)
	var c_neck := _srgb_lin(0.76, 0.62, 0.46)
	var c_pore := _srgb_lin(0.88, 0.78, 0.54)
	for ti: int in range(n_turrets):
		var ang := float(ti) / float(n_turrets) * TAU + 0.3
		var dist := (0.16 * sc) if ti > 0 else 0.0
		var ox := cos(ang) * dist
		var oz := sin(ang) * dist
		var tsc := sc * (1.0 if ti == 0 else 0.80)
		_append_param_grid(st, 14, 9, true, func(u: float, v: float) -> Array:
			var a := u * TAU
			var bulb := sin(pow(v, 0.72) * PI * 0.92)
			var rib := 1.0 + 0.11 * cos(6.0 * (a - v * 0.85))
			var r := (0.06 + 0.17 * bulb + 0.04 * smoothstep(0.82, 1.0, v)) * rib * tsc
			var y := -0.02 + 0.66 * v * tsc
			return [Vector3(ox + cos(a) * r + cos(ang) * 0.06 * v * tsc, y, oz + sin(a) * r + sin(ang) * 0.06 * v * tsc),
				c_base.lerp(c_neck, v).lerp(c_pore, smoothstep(0.80, 1.0, v))]
		)
	return _commit_st(st, mat)


static func _build_holdclaw_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 8. holdclaw (`Garbocingos`): central tendon boss + `3..6` right-handed twisted chitinous root-talons gripping rock
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_boss := _srgb_lin(0.52, 0.38, 0.34)
	var c_claw := _srgb_lin(0.32, 0.24, 0.22)
	_append_ellipsoid(st, Vector3(0.0, 0.08 * sc, 0.0), Vector3(0.28, 0.22, 0.28) * sc, 14, 8, c_boss)
	var n_claws := 3 + mini(stage_idx, 3)
	for k: int in range(n_claws):
		var a0 := float(k) / float(n_claws) * TAU + 0.35
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for j: int in range(8):
			var t := float(j) / 7.0
			var ang := a0 + t * 0.62 # right-handed talon curve!
			var rr := (0.14 + t * 0.84) * sc
			var yy := (0.18 * (1.0 - t) + 0.10 * sin(t * PI) - 0.04 * t * t) * sc
			pts.append(Vector3(cos(ang) * rr, yy, sin(ang) * rr))
			rads.append(lerpf(0.11, 0.022, pow(t, 0.85)) * sc)
		_append_tube(st, pts, rads, 10, c_boss, c_claw, 0.5, 4, 0.09)
	return _commit_st(st, mat)


static func _build_mistfunnel_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 9. mistfunnel (`Nantocornos`): right-handed fluted intake-draft trumpet with droplet hood (`breath_mode = 2`)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_stalk := _srgb_lin(0.24, 0.38, 0.42)
	var c_hood := _srgb_lin(0.42, 0.62, 0.64)
	_append_param_grid(st, 18 + stage_idx * 2, 10 + stage_idx, true, func(u: float, v: float) -> Array:
		var a := u * TAU
		var tw := v * TAU * 0.46
		var r := (0.10 + 0.05 * sin(v * PI) + 0.44 * pow(v, 2.05)) * (1.0 + 0.11 * cos(8.0 * (a - tw))) * sc
		var hood := 1.0 + 0.25 * v * maxf(0.0, cos(a - tw * 0.3))
		var lean := 0.16 * v * v * sc
		return [Vector3(cos(a) * r + lean, (-0.02 + 1.04 * v * sc) * hood, sin(a) * r), c_stalk.lerp(c_hood, v)]
	)
	return _commit_st(st, mat)


static func _build_sumpfilter_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 10. sumpfilter (`Lutosagros`): radially pleated fleshy floor mat in a right-handed whorl around central sieve pore
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_pore := _srgb_lin(0.20, 0.28, 0.26)
	var c_ridge := _srgb_lin(0.42, 0.56, 0.48)
	_append_param_grid(st, 22 + stage_idx * 2, 8 + stage_idx, true, func(u: float, v: float) -> Array:
		var a := u * TAU
		var r := (0.08 + 0.88 * v) * sc
		var pleat := cos(float(10 + stage_idx * 2) * (a - 0.78 * v))
		var y := -0.02 + (0.14 * sin(v * PI * 0.88) + 0.036 * pleat * (0.3 + 0.7 * v)) * sc
		return [Vector3(cos(a) * r, y, sin(a) * r), c_pore.lerp(c_ridge, clampf((0.5 + 0.5 * pleat) * v, 0.0, 1.0))]
	)
	return _commit_st(st, mat)


static func _build_coldcup_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 11. NEW ELABORATION 2 — coldcup (`Nixtokrateros`): winter cold-breath trap-rosette (`breath_mode = 3, radial_unfurl = true`)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_petals := 5 + stage_idx
	var c_throat := _srgb_lin(0.32, 0.26, 0.48)
	var c_petal := _srgb_lin(0.68, 0.76, 0.88)
	_append_ellipsoid(st, Vector3(0.0, 0.08 * sc, 0.0), Vector3(0.20, 0.14, 0.20) * sc, 12, 7, c_throat)
	for pi: int in range(n_petals):
		var a0 := float(pi) / float(n_petals) * TAU
		_append_param_grid(st, 6, 8, false, func(u: float, v: float) -> Array:
			var s := (u - 0.5) * 2.0
			var ang := a0 + s * (0.32 - 0.16 * v) + v * 0.28 # right-handed overlap!
			var r := (0.14 + 0.36 * sin(v * PI * 0.65)) * sc
			var y := -0.01 + 0.72 * v * sc
			return [Vector3(cos(ang) * r, y, sin(ang) * r), c_throat.lerp(c_petal, v)]
		)
	return _commit_st(st, mat)


static func _build_etchskirt_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 12. NEW ELABORATION 3 — etchskirt (`Clivolicos`): lithophagic acid rock-dissolution concentric terraced skirt
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_tiers := 2 + (stage_idx / 2)
	var c_inner := _srgb_lin(0.46, 0.34, 0.44)
	var c_outer := _srgb_lin(0.68, 0.58, 0.44)
	for ti: int in range(n_tiers):
		var t_r := sc * (1.0 - float(ti) * 0.24)
		var y_off := float(ti) * 0.075 * sc
		_append_param_grid(st, 20 + stage_idx * 2, 6, true, func(u: float, v: float) -> Array:
			var a := u * TAU
			var scallop := 1.0 + 0.12 * cos(9.0 * (a - v * 0.45 + float(ti))) * v
			var r := (0.12 + 0.68 * v) * t_r * scallop
			var y := -0.03 + y_off + (0.18 * (1.0 - v)) * sc
			return [Vector3(cos(a) * r, y, sin(a) * r), c_inner.lerp(c_outer, v)]
		)
	return _commit_st(st, mat)


static func _build_ribwalk_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 13. ribwalk (`Costovijos`): tiered cartilaginous shelf-brackets stepping upward in a right-handed spiral
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_shelves := 2 + mini(stage_idx, 3)
	var c_root := _srgb_lin(0.46, 0.38, 0.30)
	var c_margin := _srgb_lin(0.74, 0.66, 0.50)
	for k: int in range(n_shelves):
		var y0 := float(k) * 0.22 * sc
		var a_off := float(k) * 0.44
		var ssc := sc * (1.0 - 0.10 * float(k))
		_append_param_grid(st, 12, 6, false, func(u: float, v: float) -> Array:
			var a := (u - 0.5) * PI * 1.08 + a_off
			var r := (0.08 + 0.72 * v) * ssc
			var rib := 0.024 * cos(9.0 * a) * v * ssc
			var dome := 0.09 * sin(u * PI) * (1.0 - v * 0.65) * ssc
			var y := -0.01 + y0 + dome + rib - 0.05 * v * v * ssc
			return [Vector3(sin(a) * r, y, cos(a) * r), c_root.lerp(c_margin, v)]
		)
	return _commit_st(st, mat)


static func _build_ventvalve_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 14. ventvalve (`Anatlovos`): imbricated pressure-relief valve pads overlapping right-handed (`breath_mode = 1`)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_pads := 2 + mini(stage_idx, 3)
	var c_hinge := _srgb_lin(0.48, 0.36, 0.28)
	var c_lip := _srgb_lin(0.72, 0.58, 0.46)
	for k: int in range(n_pads):
		var a0 := float(k) / float(n_pads) * TAU + 0.2
		_append_param_grid(st, 10, 6, false, func(u: float, v: float) -> Array:
			var loc := (u - 0.5) * 2.0
			var a := a0 + loc * 0.56 + 0.24 * v
			var r := (0.10 + 0.64 * v) * sc
			var dome := (0.18 * sin(v * PI) * (1.0 - 0.35 * loc * loc) + 0.045 * float(k)) * sc
			return [Vector3(cos(a) * r, -0.01 + dome, sin(a) * r), c_hinge.lerp(c_lip, v)]
		)
	return _commit_st(st, mat)


static func _build_gutterskin_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 15. gutterskin (`Rinolinos`): right-handed spiral U-channelled condensate drainage trough
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_trough := _srgb_lin(0.28, 0.42, 0.34)
	var c_rim := _srgb_lin(0.50, 0.64, 0.50)
	_append_param_grid(st, 10, 12 + stage_idx * 2, false, func(u: float, v: float) -> Array:
		var s := (u - 0.5) * 2.0
		var tw := v * 0.72
		var x0 := s * 0.38 * sc
		var z0 := 0.22 * (1.0 - s * s) * sc
		var px := sin(tw) * 0.14 * sc + x0 * cos(tw * 0.5) - z0 * sin(tw * 0.5)
		var pz := cos(tw) * 0.08 * sc + x0 * sin(tw * 0.5) + z0 * cos(tw * 0.5)
		return [Vector3(px, -0.02 + 1.10 * v * sc, pz), c_trough.lerp(c_rim, absf(s))]
	)
	return _commit_st(st, mat)


static func _build_huskmoss_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 16. huskmoss (`Marvosamos`): grey-ochre decomposer velvet cushion studded with right-handed coiled sporocarp clubs
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var c_felt := _srgb_lin(0.54, 0.50, 0.36)
	var c_club := _srgb_lin(0.76, 0.68, 0.46)
	_append_param_grid(st, 16, 7, true, func(u: float, v: float) -> Array:
		var a := u * TAU
		var bump := 1.0 + 0.09 * cos(6.0 * (a - 0.9 * v))
		var r := 0.54 * sc * v * bump
		var y := -0.02 + 0.24 * sc * cos(v * PI * 0.5) * bump
		return [Vector3(cos(a) * r, y, sin(a) * r), c_felt.lerp(c_club, 1.0 - v)]
	)
	var n_clubs := 2 + stage_idx * 2
	for k: int in range(n_clubs):
		var a0 := float(k) / float(n_clubs) * TAU + 0.4
		var rr := (0.12 + 0.22 * float(k % 2)) * sc
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for j: int in range(7):
			var t := float(j) / 6.0
			var ca := a0 + t * TAU * 0.85
			var cr := 0.05 * sc * (1.0 - 0.45 * t)
			pts.append(Vector3(cos(a0) * rr + cos(ca) * cr, 0.12 * sc + t * 0.30 * sc, sin(a0) * rr + sin(ca) * cr))
			rads.append(lerpf(0.032, 0.044 if j == 5 else 0.018, t) * sc)
		_append_tube(st, pts, rads, 8, c_felt, c_club)
	return _commit_st(st, mat)


static func _build_borepleat_stage(stage_idx: int, sc: float, mat: Material) -> ArrayMesh:
	# 17. NEW ELABORATION 4 — borepleat (`Innabredos`): inner-bore spiral condenser-velum gill curtain (`breath_mode = 2`)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_curtains := 2 + mini(stage_idx, 3)
	var c_root := _srgb_lin(0.46, 0.28, 0.32)
	var c_gill := _srgb_lin(0.76, 0.58, 0.52)
	for ci: int in range(n_curtains):
		var z_off := (float(ci) - float(n_curtains - 1) * 0.5) * 0.14 * sc
		_append_param_grid(st, 14, 8, false, func(u: float, v: float) -> Array:
			var s := (u - 0.5) * 2.0
			var ripple := 0.055 * sin(u * PI * 7.0 + float(ci) * 1.4) * v * sc
			var w := 0.48 * sc * (1.0 - 0.25 * v)
			var y := -0.02 + 0.76 * v * sc * (1.0 - 0.28 * s * s)
			return [Vector3(s * w, y, z_off + ripple + 0.08 * v * v * sc), c_root.lerp(c_gill, v)]
		)
	return _commit_st(st, mat)


static func _build_spiral_tree_stage(stage_idx: int, sc: float, is_cloud_spiral: bool, mats: Dictionary) -> ArrayMesh:
	# 18 & 19. `spiral_coilbark` (right-handed helical cloud-forest tree with hanging moss beards)
	#          and `hyperjungle_ironbark` (dense-air scarp-foot fluted plank-buttress emergent tree).
	#          100% spline-evaluated branch roots (`_eval_polyline`) + 3D multi-blade compound leaf sprays!
	var st_bark := SurfaceTool.new()
	st_bark.begin(Mesh.PRIMITIVE_TRIANGLES)
	var st_leaf := SurfaceTool.new()
	st_leaf.begin(Mesh.PRIMITIVE_TRIANGLES)

	var h_tot := (6.2 if is_cloud_spiral else 10.6) * sc
	var r_base := (0.34 if is_cloud_spiral else 0.54) * sc
	var c_bark0 := _srgb_lin(0.32, 0.26, 0.20) if is_cloud_spiral else _srgb_lin(0.28, 0.23, 0.19)
	var c_bark1 := _srgb_lin(0.44, 0.38, 0.30) if is_cloud_spiral else _srgb_lin(0.38, 0.33, 0.28)
	var c_leaf0 := _srgb_lin(0.16, 0.42, 0.14) if is_cloud_spiral else _srgb_lin(0.13, 0.37, 0.10)
	var c_leaf1 := _srgb_lin(0.32, 0.58, 0.22) if is_cloud_spiral else _srgb_lin(0.28, 0.54, 0.17)

	# 1. Main Trunk Centerline (`pts`, `rads`) — right-handed corkscrew sway on `spiral_coilbark`!
	var trunk_pts: Array[Vector3] = []
	var trunk_rads: Array[float] = []
	var n_t := 11 + stage_idx * 2
	for i: int in range(n_t + 1):
		var u := float(i) / float(n_t)
		var hel_a := u * TAU * (1.25 if is_cloud_spiral else 0.35)
		var hel_r := (0.30 if is_cloud_spiral else 0.12) * sc * sin(u * PI * 0.85)
		trunk_pts.append(Vector3(cos(hel_a) * hel_r, -0.14 + h_tot * u, sin(hel_a) * hel_r))
		var buttress := 1.65 * pow(1.0 - minf(u / 0.24, 1.0), 2.0) if not is_cloud_spiral else 0.42 * (1.0 - minf(u / 0.20, 1.0))
		trunk_rads.append(maxf(0.042 * sc, r_base * (1.0 - 0.76 * pow(u, 0.82)) * (1.0 + buttress)))

	_append_tube(
		st_bark, trunk_pts, trunk_rads, 14, c_bark0, c_bark1,
		2.2 if is_cloud_spiral else 0.55,
		6 if is_cloud_spiral else 5,
		0.13 if is_cloud_spiral else 0.20
	)

	# 2. Primary & Forked Secondary Branches with Dense Layered 3D Foliage Dome Clusters!
	var n_branches := 5 + stage_idx * 2
	var leaf_l := (1.15 if is_cloud_spiral else 1.75) * sc
	var leaf_w := (0.52 if is_cloud_spiral else 0.78) * sc
	for bi: int in range(n_branches):
		var u_b := lerpf(0.38, 0.96, float(bi) / float(maxi(n_branches - 1, 1)))
		var root_info := _eval_polyline(trunk_pts, trunk_rads, u_b)
		var b_origin: Vector3 = root_info[0]
		var b_r0 := float(root_info[1]) * 0.64
		var b_ang := float(bi) * 2.39996 + (0.4 if is_cloud_spiral else 0.1) # golden-angle right-handed phyllotaxis!
		var b_len := h_tot * lerpf(0.46, 0.26, (u_b - 0.38) / 0.60)

		var b_pts: Array[Vector3] = []
		var b_rads: Array[float] = []
		for bs: int in range(7):
			var bu := float(bs) / 6.0
			var cur_a := b_ang + bu * (0.55 if is_cloud_spiral else 0.22)
			var rad_out := b_len * bu
			var lift := b_len * (0.32 * bu + 0.12 * sin(bu * PI))
			b_pts.append(b_origin + Vector3(cos(cur_a) * rad_out, lift, sin(cur_a) * rad_out))
			b_rads.append(maxf(0.022 * sc, lerpf(b_r0, b_r0 * 0.24, bu)))
		_append_tube(st_bark, b_pts, b_rads, 9, c_bark1, c_bark1 * 0.92, 0.8, 4, 0.06)

		# Forked secondary lateral sub-branch (`stage_idx >= 1`) anchored watertight inside `b_pts` at `bu = 0.48`
		if stage_idx >= 1:
			var sub_root := _eval_polyline(b_pts, b_rads, 0.48)
			var sub_o: Vector3 = sub_root[0]
			var sub_r0 := float(sub_root[1]) * 0.68
			var sub_a := b_ang + (0.68 if bi % 2 == 0 else -0.68)
			var sub_len := b_len * 0.56
			var sub_pts: Array[Vector3] = [
				sub_o,
				sub_o + Vector3(cos(sub_a) * sub_len * 0.52, sub_len * 0.20, sin(sub_a) * sub_len * 0.52),
				sub_o + Vector3(cos(sub_a + 0.2) * sub_len, sub_len * 0.30, sin(sub_a + 0.2) * sub_len),
			]
			var sub_rads: Array[float] = [sub_r0, sub_r0 * 0.58, maxf(0.016 * sc, sub_r0 * 0.26)]
			_append_tube(st_bark, sub_pts, sub_rads, 7, c_bark1, c_bark1 * 0.90)
			for s_u: float in [0.65, 1.0]:
				var sp_sub: Vector3 = (_eval_polyline(sub_pts, sub_rads, s_u))[0]
				for sli: int in range(6):
					var sla := sub_a + float(sli) / 6.0 * TAU
					_append_leaf_blade(
						st_leaf, sp_sub,
						Vector3(cos(sla), 0.14 + 0.26 * float(sli % 2), sin(sla)), Vector3.UP,
						leaf_l * 0.88, leaf_w * 0.88, 0.28, c_leaf0, c_leaf1
					)

		# Dense 3D Compound Leaf Spray Rosettes along primary branch (`bu = 0.44, 0.64, 0.84, 1.00`)
		for sp_u: float in [0.44, 0.64, 0.84, 1.0]:
			var sp_info := _eval_polyline(b_pts, b_rads, sp_u)
			var sp_p: Vector3 = sp_info[0]
			var n_blades := 7 + mini(stage_idx, 3)
			for li: int in range(n_blades):
				var la := b_ang + float(li) / float(n_blades) * TAU + sp_u * 0.7
				var pitch := 0.08 + 0.24 * float(li % 3)
				_append_leaf_blade(
					st_leaf, sp_p,
					Vector3(cos(la), pitch, sin(la)), Vector3.UP,
					leaf_l, leaf_w, 0.28, c_leaf0, c_leaf1
				)

		# Cloud-belt hanging bryophyte beard-moss drapes (`spiral_coilbark`, stages 1..4)
		if is_cloud_spiral and stage_idx >= 1 and bi % 2 == 0:
			var m_info := _eval_polyline(b_pts, b_rads, 0.62)
			var mp: Vector3 = m_info[0]
			_append_leaf_blade(
				st_leaf, mp,
				Vector3(cos(b_ang) * 0.15, -1.0, sin(b_ang) * 0.15), Vector3.RIGHT,
				0.92 * sc, 0.24 * sc, 0.05,
				_srgb_lin(0.36, 0.52, 0.28), _srgb_lin(0.52, 0.64, 0.38)
			)

	# Full Multi-Tiered Apical Crown Dome at trunk apex (`trunk_pts[-1]`)
	var apex_p := trunk_pts[trunk_pts.size() - 1]
	for ai: int in range(10 + stage_idx * 2):
		var aa := float(ai) / float(10 + stage_idx * 2) * TAU
		var ap_pitch := 0.18 + 0.32 * float(ai % 3)
		_append_leaf_blade(
			st_leaf, apex_p - Vector3(0.0, 0.14 * float(ai % 2) * sc, 0.0),
			Vector3(cos(aa), ap_pitch, sin(aa)), Vector3.UP,
			leaf_l * 0.96, leaf_w * 0.96, 0.26, c_leaf0, c_leaf1
		)

	st_bark.generate_tangents()
	var am := st_bark.commit()
	am.surface_set_material(0, mats["tree_spiral_bark" if is_cloud_spiral else "tree_iron_bark"])

	st_leaf.generate_tangents()
	st_leaf.commit(am)
	am.surface_set_material(1, mats["foliage_matte"])
	return am


static func _eval_polyline(pts: Array[Vector3], rads: Array[float], u: float) -> Array:
	var f := clampf(u, 0.0, 1.0) * float(pts.size() - 1)
	var i0 := clampi(int(floorf(f)), 0, pts.size() - 2)
	var t := f - float(i0)
	return [pts[i0].lerp(pts[i0 + 1], t), lerpf(rads[i0], rads[i0 + 1], t)]


static func _append_ellipsoid(st: SurfaceTool, center: Vector3, radii: Vector3, nu: int, nv: int, col: Color) -> void:
	_append_param_grid(st, nu, nv, true, func(u: float, v: float) -> Array:
		var a := u * TAU
		var phi := (v - 0.5) * PI
		var lp := Vector3(cos(phi) * cos(a) * radii.x, sin(phi) * radii.y, cos(phi) * sin(a) * radii.z)
		return [center + lp, col]
	)


static func _append_disc(st: SurfaceTool, center: Vector3, rad: float, segs: int, col: Color) -> void:
	var n := Vector3.UP
	for i: int in range(segs):
		var a0 := float(i) / float(segs) * TAU
		var a1 := float(i + 1) / float(segs) * TAU
		var p0 := center + Vector3(cos(a0) * rad, 0.0, sin(a0) * rad)
		var p1 := center + Vector3(cos(a1) * rad, 0.0, sin(a1) * rad)
		_tri(st, [center, n, Vector2(0.5, 0.5), col], [p1, n, Vector2(1.0, 0.5), col], [p0, n, Vector2(0.0, 0.5), col])


# ==============================================================================
# STATION 5-STAGE FLORA & GUILD EPIBIONT MULTI-MESH SCATTERER
# ==============================================================================

static func scatter_station_flora(
	parent: Node3D,
	station_id: String,
	layout: Dictionary,
	flora_protos: Dictionary,
	sampler: RefCounted,
	avoid_2d: Array = []
) -> Dictionary:
	var root := Node3D.new()
	root.name = "Clivobredos5StageFlora"
	parent.add_child(root)

	var rng := KRand.Stream.new(0x4342464C + station_id.hash())
	var buckets: Dictionary = {} # key: "sp|stage" -> Array[Transform3D]
	var sp_counts: Dictionary = {}
	var stage_counts: Array[int] = [0, 0, 0, 0, 0]

	var add_inst := func(sp: String, st_i: int, xf: Transform3D) -> void:
		var si := clampi(st_i, 0, 4)
		var k := "%s|%d" % [sp, si]
		if not buckets.has(k):
			buckets[k] = []
		(buckets[k] as Array).append(xf)
		sp_counts[sp] = int(sp_counts.get(sp, 0)) + 1
		stage_counts[si] += 1

	# 1. Exhale-Mouth & SE `Gunglomagos` Breath-Meadow Plumes (`fallout`, `dewcoil`, `rimecap`,
	#    `sporesail`, `warmcup`, `frostlip`, `sporerim`, `etchskirt`)
	for m_v: Variant in layout["mouths"]:
		var M: Dictionary = m_v
		var mx := float(M["x"])
		var mz := float(M["z"])
		var mr := float(M["r"])
		var col_r := float(M["collar"])
		var hand := float(int(M.get("hand", 1)))

		# `etchskirt` around every mouth base (live or dead mineral dissolution ring!)
		for ek: int in range(7):
			var ea := float(ek) / 7.0 * TAU + 0.25
			var ex := mx + cos(ea) * (col_r * 1.08)
			var ez := mz + sin(ea) * (col_r * 1.08)
			var ey := float(sampler.call("terrain_h", ex, ez))
			add_inst.call("etchskirt", ek % 5, _ground_xf(ex, ey, ez, ea, hand, 0.95 + 0.25 * rng.next(), sampler))

		if not bool(M["live"]):
			continue

		# `sporerim` (*Anatlocoros*) noon-puff turrets + `dewcoil`s + `warmcup`s ringing live mouth collar
		for sk: int in range(12):
			var sa := float(sk) / 12.0 * TAU
			var sr := col_r * (1.20 + 0.35 * rng.next())
			var sx := mx + cos(sa) * sr
			var sz := mz + sin(sa) * sr
			if _is_wet_or_blocked(sx, sz, sampler, avoid_2d):
				continue
			var sy := float(sampler.call("terrain_h", sx, sz))
			var sp_pick := "sporerim" if sk % 3 == 0 else ("warmcup" if sk % 3 == 1 else "dewcoil")
			add_inst.call(sp_pick, (sk + 2) % 5, _ground_xf(sx, sy, sz, sa, hand, 0.90 + 0.30 * rng.next(), sampler))

	for lw_v: Variant in layout["lawns"]:
		var W: Dictionary = lw_v
		var wx := float(W["x"])
		var wz := float(W["z"])
		var ax := float(W["ax"])
		var az := float(W["az"])
		var l_len := float(W["len"])
		var l_wid := float(W["w"])
		var n_pts := int(roundf(l_len * l_wid / 7.5))
		for k: int in range(n_pts):
			var a := rng.next() * 2.0 - 1.0
			var b := rng.next() * 2.0 - 1.0
			var qq := sqrt(a * a + b * b)
			if qq > 1.16:
				continue
			var px := wx + ax * (a * l_len * 0.5) - az * (b * l_wid * 0.5)
			var pz := wz + az * (a * l_len * 0.5) + ax * (b * l_wid * 0.5)
			if absf(px) > 295.0 or absf(pz) > 295.0 or _is_wet_or_blocked(px, pz, sampler, avoid_2d):
				continue
			var py := float(sampler.call("terrain_h", px, pz))
			var yaw := atan2(az, ax) + (rng.next() - 0.5) * 0.8
			# Stages decrease outward from lush mature/veteran plume core (`qq < 0.45`) to frost-stunted seedlings at rim (`qq > 0.85`)!
			var st_lawn := clampi(int(roundf((1.0 - clampf(qq, 0.0, 1.0)) * 4.0)), 0, 4)
			if qq < 0.86:
				var r_in := rng.next()
				if r_in < 0.68:
					add_inst.call("fallout", st_lawn, _ground_xf(px, py, pz, rng.next() * TAU, 1.0, 0.85 + 0.35 * rng.next(), sampler))
				elif r_in < 0.82:
					add_inst.call("sporesail", st_lawn, _ground_xf(px, py, pz, yaw, 1.0, 0.90 + 0.30 * rng.next(), sampler))
				elif r_in < 0.92:
					add_inst.call("warmcup", st_lawn, _ground_xf(px, py, pz, rng.next() * TAU, 1.0, 0.85 + 0.30 * rng.next(), sampler))
				else:
					add_inst.call("dewcoil", st_lawn, _ground_xf(px, py, pz, rng.next() * TAU, 1.0, 0.85 + 0.30 * rng.next(), sampler))
			else:
				var sp_edge := "rimecap" if rng.next() < 0.58 else "frostlip"
				add_inst.call(sp_edge, k % 5, _ground_xf(px, py, pz, yaw, 1.0, 0.85 + 0.35 * rng.next(), sampler))

	# 2. Intake-Bell & Lower Scarp-Foot Guild (`holdclaw`, `mistfunnel`, `sumpfilter`, `coldcup`, `etchskirt`)
	for b_v: Variant in layout["bells"]:
		var B: Dictionary = b_v
		var bx := float(B["x"])
		var bz := float(B["z"])
		var br := float(B["r"])
		var hand_b := float(int(B.get("hand", 1)))
		for bk: int in range(28):
			var ba := float(bk) / 28.0 * TAU + rng.next() * 0.2
			var rad_b := br * (0.95 + 1.45 * rng.next())
			var px := bx + cos(ba) * rad_b
			var pz := bz + sin(ba) * rad_b
			if absf(px) > 290.0 or absf(pz) > 290.0 or _is_wet_or_blocked(px, pz, sampler, avoid_2d):
				continue
			var py := float(sampler.call("terrain_h", px, pz))
			var sp_b := "mistfunnel"
			if bk % 5 == 0:
				sp_b = "holdclaw"
			elif bk % 5 == 1:
				sp_b = "sumpfilter"
			elif bk % 5 == 2:
				sp_b = "coldcup"
			elif bk % 5 == 3:
				sp_b = "etchskirt"
			var face_bell := atan2(bz - pz, bx - px)
			add_inst.call(sp_b, bk % 5, _ground_xf(px, py, pz, face_bell, hand_b, 0.88 + 0.32 * rng.next(), sampler))

	# 3. Colonial Lung Epibionts & Inner-Bore Velum (`ribwalk`, `ventvalve`, `gutterskin`, `borepleat`, `huskmoss`, `holdclaw`)
	for l_v: Variant in layout["lungs"]:
		var l: Dictionary = l_v
		var F: Array[Vector3] = l["F"]
		var dead_l := bool(l["dead"])
		var hand_l := float(int(l["hand"]))
		var lr := float(l["r"])
		for i: int in range(1, F.size() - 1):
			var p := F[i]
			if absf(p.x) > 275.0 or absf(p.z) > 275.0:
				continue
			var dir := (F[i + 1] - F[i - 1]).normalized()
			var lat := Vector3.UP.cross(dir)
			lat = lat.normalized() if lat.length_squared() > 1e-4 else Vector3.RIGHT
			var out_up := dir.cross(lat).normalized()

			if dead_l:
				# `huskmoss` (*Marvosamos*) digesting dead `huscos` ribs!
				for side_s: float in [-1.0, 1.0]:
					var hp := p + (lat * (side_s * 0.65) + out_up * 0.72).normalized() * (lr * 0.98)
					var h_bas := _basis_along_segment(out_up, dir, hand_l * 0.95, 0.95, 0.95)
					add_inst.call("huskmoss", (i + int(side_s + 2.0)) % 5, Transform3D(h_bas, hp))
			else:
				# Outer seam `ribwalk`, `ventvalve`, `gutterskin`, `holdclaw` + inner-bore `borepleat`!
				var side_k := -1.0 if (i % 2 == 0) else 1.0
				var surf_n := (lat * (side_k * 0.82) + out_up * 0.56).normalized()
				var ep_pos := p + surf_n * (lr * 0.98)
				var ep_bas := _basis_along_segment(dir, surf_n, hand_l * 0.95, 0.95, 0.95)
				if i % 3 == 0:
					add_inst.call("ribwalk", i % 5, Transform3D(ep_bas, ep_pos))
				elif i % 3 == 1:
					var vv_bas := _basis_along_segment(surf_n, dir, hand_l * 0.90, 0.90, 0.90)
					add_inst.call("ventvalve", i % 5, Transform3D(vv_bas, ep_pos))
				else:
					add_inst.call("gutterskin", i % 5, Transform3D(ep_bas, ep_pos))

				# Anchor `holdclaw`s where lung hugs rock benches
				if i % 4 == 0:
					var gx := p.x + side_k * lr * 1.15
					var gz := p.z
					var gy := float(sampler.call("terrain_h", gx, gz))
					if absf(p.y - gy) < lr * 1.6:
						add_inst.call("holdclaw", i % 5, _ground_xf(gx, gy, gz, float(i) * 1.3, hand_l, 0.95, sampler))

				# Inner-bore `borepleat` (*Innabredos*) spiral condenser-vela along wet lower inner walls!
				if i % 2 == 0:
					var in_n := (-lat * (side_k * 0.85) + out_up * 0.35).normalized()
					var bp_pos := p - in_n * (lr * 0.66)
					var bp_bas := _basis_along_segment(in_n, dir, hand_l * 0.85, 0.85, 0.85)
					add_inst.call("borepleat", i % 5, Transform3D(bp_bas, bp_pos))

	# `huskmoss` on tumbled shed `huscos` ring-drums
	for di: int in range((layout["shed_husks"] as Array).size()):
		var H: Dictionary = layout["shed_husks"][di]
		var hr := float(H["r"])
		for mk: int in range(3):
			var ma := float(mk) * 2.1 + float(di)
			var mp := Vector3(float(H["x"]) + cos(ma) * hr * 0.45, float(H["y"]) + hr * 0.92, float(H["z"]) + sin(ma) * hr * 0.45)
			add_inst.call("huskmoss", (di + mk) % 5, Transform3D(Basis(Vector3.UP, ma), mp))

	# 4. 5-Stage Forest, Riparian, Cloud-Belt, Landslide & Irrigated Terrace Guilds!
	if station_id in ["bells", "tin-flume"]:
		var n_trees := 175 if station_id == "bells" else 155
		var z_cap := 24.0 if station_id == "bells" else 42.0
		for ti: int in range(n_trees):
			var tx := lerpf(-265.0, 265.0, rng.next())
			var tz := lerpf(-265.0, z_cap, rng.next())
			if _is_wet_or_blocked(tx, tz, sampler, avoid_2d):
				continue
			if station_id == "tin-flume" and absf(tx - (-22.0 + 16.0 * sin(tz * 0.015))) < 17.5:
				continue
			var near_bell := false
			for bv: Variant in layout["bells"]:
				var Bd: Dictionary = bv
				if Vector2(tx, tz).distance_to(Vector2(float(Bd["x"]), float(Bd["z"]))) < float(Bd["r"]) * 2.1:
					near_bell = true
					break
			if near_bell:
				continue
			var ty := float(sampler.call("terrain_h", tx, tz))
			var sl := float(sampler.call("slope_deg", tx, tz, 2.0)) if sampler.has_method("slope_deg") else 0.0
			if sl > 36.0:
				continue
			# Bias toward lush establishing/mature/veteran rainforest canopy while preserving all 5 stages!
			var st_tr := ti % 5 if ti < 35 else clampi(2 + int(floorf(rng.next() * 3.0)), 0, 4)
			add_inst.call("hyperjungle_ironbark", st_tr, Transform3D(Basis(Vector3.UP, rng.next() * TAU), Vector3(tx, ty - 0.14, tz)))

		# Lush hyperjungle & riparian gravel-bank understory (`fallout`, `mistfunnel`, `sumpfilter`, `etchskirt`)
		for ui: int in range(185):
			var ux := lerpf(-235.0, 235.0, rng.next())
			var uz := lerpf(-235.0, z_cap + 6.0, rng.next())
			if station_id == "tin-flume" and ui < 75:
				# Concentrate lush riparian fern/funnel clumps along both banks of Gowld Bruk stream!
				uz = lerpf(-160.0, 44.0, rng.next())
				var st_cx := -22.0 + 16.0 * sin(uz * 0.015)
				var bank_s := -1.0 if (ui % 2 == 0) else 1.0
				ux = st_cx + bank_s * lerpf(10.5, 22.0, rng.next())
			if _is_wet_or_blocked(ux, uz, sampler, avoid_2d):
				continue
			var uy := float(sampler.call("terrain_h", ux, uz))
			var usp: String = str(["fallout", "mistfunnel", "sumpfilter", "fallout", "etchskirt"][ui % 5])
			add_inst.call(usp, (ui + 2) % 5, _ground_xf(ux, uy, uz, rng.next() * TAU, 1.0, 0.90 + 0.35 * rng.next(), sampler))

	if station_id in ["stair", "husks", "mouths"]:
		var n_sp_trees := 230 if station_id == "stair" else (84 if station_id == "husks" else 34)
		for si2: int in range(n_sp_trees):
			var sx2 := lerpf(-255.0, 255.0, rng.next())
			var sz2 := lerpf(-245.0, 235.0, rng.next())
			if station_id == "husks":
				# Cloud-forest spiral trees cling to north scarp spurs below the +2,464 m paramo rim (`z < 45 m`) flanking central chute
				sz2 = lerpf(-245.0, 42.0, rng.next())
				if absf(sx2 + 10.0) < 34.0:
					continue
			elif station_id == "mouths":
				# Stunted krummholz spiral trees on sheltered north scarp benches below the +3,001 m paramo lip (`z < -85 m`)
				sz2 = lerpf(-255.0, -88.0, rng.next())
			if _is_wet_or_blocked(sx2, sz2, sampler, avoid_2d):
				continue
			if station_id == "stair":
				var r1_x := -16.0 + 9.0 * sin(sz2 * 0.013)
				var r2_x := 48.0 + 7.0 * cos(sz2 * 0.015)
				if absf(sx2 - r1_x) < 11.5 or absf(sx2 - r2_x) < 9.5:
					continue
			var sl2 := float(sampler.call("slope_deg", sx2, sz2, 2.0)) if sampler.has_method("slope_deg") else 0.0
			if sl2 > 54.0:
				continue
			var sy2 := float(sampler.call("terrain_h", sx2, sz2))
			var st_sp := si2 % 5 if si2 < 40 else clampi(2 + int(floorf(rng.next() * 3.0)), 0, 4)
			add_inst.call("spiral_coilbark", st_sp, Transform3D(Basis(Vector3.UP, rng.next() * TAU), Vector3(sx2, sy2 - 0.14, sz2)))

	# Cloud-belt ravine & landslide pioneer understory (`stair`, `husks`)
	if station_id in ["stair", "husks"]:
		var n_cu := 190 if station_id == "stair" else 145
		for ci2: int in range(n_cu):
			var cx2 := lerpf(-220.0, 220.0, rng.next())
			var cz2 := lerpf(-210.0, 180.0 if station_id == "stair" else 75.0, rng.next())
			if _is_wet_or_blocked(cx2, cz2, sampler, avoid_2d):
				continue
			var cy2 := float(sampler.call("terrain_h", cx2, cz2))
			var csp := ""
			if station_id == "stair":
				csp = str(["fallout", "mistfunnel", "dewcoil", "sumpfilter", "sporesail"][ci2 % 5])
			else:
				csp = str(["huskmoss", "fallout", "etchskirt", "sporesail", "rimecap"][ci2 % 5])
			add_inst.call(csp, (ci2 + 1) % 5, _ground_xf(cx2, cy2, cz2, rng.next() * TAU, 1.0, 0.88 + 0.35 * rng.next(), sampler))

	# Paramo moorland cushions & fog-irrigated `Rinolinos` crop terrace beds (`mariobredos`, `mouths`)
	if station_id in ["mariobredos", "mouths"]:
		for pi2: int in range(150):
			var px2 := lerpf(-220.0, 220.0, rng.next())
			var pz2 := lerpf(-60.0 if station_id == "mouths" else -120.0, 220.0, rng.next())
			if _is_wet_or_blocked(px2, pz2, sampler, avoid_2d):
				continue
			var py2 := float(sampler.call("terrain_h", px2, pz2))
			var psp: String = str(["rimecap", "frostlip", "warmcup", "dewcoil"][pi2 % 4])
			add_inst.call(psp, pi2 % 5, _ground_xf(px2, py2, pz2, rng.next() * TAU, 1.0, 0.85 + 0.35 * rng.next(), sampler))

		if station_id == "mariobredos":
			# Cultivated fog-irrigated crop rows inside the 4 stepped drystone terraces (`x = -2..58, z = -35..+18`)!
			for ti_r: int in range(4):
				var row_z := -34.0 + float(ti_r) * 15.0
				for xi_c: int in range(16):
					var crop_x := -1.0 + float(xi_c) * 3.6 + (rng.next() - 0.5) * 0.6
					var crop_z := row_z + (rng.next() - 0.5) * 4.2
					var crop_y := float(sampler.call("terrain_h", crop_x, crop_z))
					var crop_sp := "fallout" if (xi_c + ti_r) % 3 != 0 else "warmcup"
					add_inst.call(crop_sp, 2 + ((xi_c + ti_r) % 3), _ground_xf(crop_x, crop_y, crop_z, rng.next() * TAU, 1.0, 0.82 + 0.25 * rng.next(), sampler))

	var total_inst := 0
	for bkey: String in buckets.keys():
		var parts := bkey.split("|")
		var sp_k := parts[0]
		var st_k := int(parts[1])
		var xfs: Array = buckets[bkey]
		if xfs.is_empty() or not flora_protos.has(sp_k):
			continue
		var stages_arr: Array = flora_protos[sp_k]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = stages_arr[st_k] as Mesh
		mm.instance_count = xfs.size()
		for ii: int in range(xfs.size()):
			mm.set_instance_transform(ii, xfs[ii] as Transform3D)
		var mmi := MultiMeshInstance3D.new()
		mmi.name = ("MM_CbFlora_%s_s%d" % [sp_k, st_k]).validate_node_name()
		mmi.multimesh = mm
		root.add_child(mmi)
		total_inst += xfs.size()

	return {
		"total_flora_instances": total_inst,
		"species_counts": sp_counts,
		"stage_counts": stage_counts,
	}


static func _is_wet_or_blocked(x: float, z: float, sampler: RefCounted, avoid_2d: Array) -> bool:
	var th := float(sampler.call("terrain_h", x, z))
	var wh := float(sampler.call("water_h", x, z))
	if wh > th - 0.12:
		return true
	for av: Variant in avoid_2d:
		if av is Vector3 and Vector2(x, z).distance_to(Vector2((av as Vector3).x, (av as Vector3).y)) < (av as Vector3).z:
			return true
	return false


static func _ground_xf(x: float, y: float, z: float, yaw: float, hand: float, sc: float, sampler: RefCounted) -> Transform3D:
	var nrm: Vector3 = sampler.call("terrain_normal", x, z, 1.5) if sampler.has_method("terrain_normal") else Vector3.UP
	var up := Vector3.UP.lerp(nrm.normalized() if nrm.length_squared() > 1e-4 else Vector3.UP, 0.45).normalized()
	var fwd := Vector3(sin(yaw), 0.0, cos(yaw))
	var right := up.cross(fwd)
	right = right.normalized() if right.length_squared() > 1e-4 else Vector3.RIGHT
	fwd = right.cross(up).normalized()
	return Transform3D(Basis(right * (sc * hand), up * sc, fwd * sc), Vector3(x, y - 0.02, z))
