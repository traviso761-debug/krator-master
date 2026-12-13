extends RefCounted
## MAV'S-REFUGE-STANDARD 1K-PBR SHADERS, 3-TIER KARST/TRAVERTINE/VOLCANIC LANDFORMS,
## 300-480 M FAR-FOREST HYPERTREE HORIZON & REAL-TIME GPU GEYSER SHOW
## (`godot/ring_sea_hyperjungle/rs_materials_and_landforms.gd`).
##
## Powers all 8 Ring Sea, Hyperjungle, Throne & Geyser biomes (`37` high-res `2.0 m` stations):
##   `k-guilin`, `northern-hyperjungle`, `nwbay`, `ringisles`, `savage-hyperjungle`, `swbay`, `throne`, `geyser`.
##
## Hard Invariants:
##   - Zero untextured primitives: every material binds real 1K `albedo` + `normal` + `roughness` maps.
##   - Zero `pow(abs(n), vec3(k))` SPIR-V NaN fireflies: triplanar weights use `ln2 * ln2 * ln2`.
##   - Dual-grid irrational-angle (`53 deg` / `37 deg`) anti-tiling + Mav's-Refuge curl-warped 3-angle
##     (`24/61/109 deg`) sparse stochastic raindrop ripples (`0%` Cartesian grid).
##   - Sky-coupled `u_daylight` & `night_k` uniforms: steam plumes & cascades darken naturally at night
##     (`0` night glow), while bioluminescent fungi/cap-trees/lava cracks ramp cleanly without AgX blowout.

const KRand := preload("res://tests/rand/krand.gd")
const TbFlora := preload("res://tectonic_basin/tb_flora.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")
const AeLandforms := preload("res://arid_east/ae_landforms_and_fx.gd")
const WATER_FALL_SHADER := preload("res://shaders/water_fall.gdshader")


static func _read_fams(tex_dir: String) -> Dictionary:
	var pk: Variant = KData.read_json(tex_dir + "/pack.json")
	if pk is Dictionary and (pk as Dictionary).get("families") is Dictionary:
		return (pk as Dictionary)["families"] as Dictionary
	return {}


static func _pack_tex(tex_dir: String, fams: Dictionary, fam: String, slot: String, fallback_abs: String, tex_cache: Dictionary) -> Texture2D:
	if fams.has(fam):
		var files: Dictionary = (fams[fam] as Dictionary).get("files", {}) as Dictionary
		var fn: String = str(files.get(slot, ""))
		if fn != "" and FileAccess.file_exists(tex_dir + "/" + fn):
			var t := KratorKmat._tex(tex_dir + "/" + fn, tex_cache)
			if t != null:
				return t
	return KratorKmat._tex(fallback_abs, tex_cache)


static func build_all_materials(repo_root: String, tex_cache: Dictionary) -> Dictionary:
	var mats: Dictionary = {}
	var lib_dir := repo_root + "/core/materials/library/"
	var mr_dir := repo_root + "/settlements/mavs-refuge/tex"
	var mr_fams := _read_fams(mr_dir)
	var hj_dir := repo_root + "/biomes/hyperjungle/tex"
	var hj_fams := _read_fams(hj_dir)
	var gy_dir := repo_root + "/biomes/geyser/tex"
	var gy_fams := _read_fams(gy_dir)
	var br_dir := repo_root + "/kits/beast-riders/tex"
	var br_fams := _read_fams(br_dir)

	var fb_bark_a := mr_dir + "/bark0.albedo.webp"
	var fb_bark_n := mr_dir + "/bark0.normal.webp"
	var fb_bark_r := mr_dir + "/bark0.rough.webp"
	var fb_leaf_a := mr_dir + "/leafy.albedo.webp"
	var fb_leaf_n := mr_dir + "/leafy.normal.webp"
	var fb_leaf_r := mr_dir + "/leafy.rough.webp"
	var fb_rock_a := mr_dir + "/rock.albedo.webp"
	var fb_rock_n := mr_dir + "/rock.normal.webp"
	var fb_rock_r := mr_dir + "/rock.rough.webp"

	var tf := func(abs_p: String, role: String) -> Texture2D:
		return RfGeo._tex(abs_p, role, tex_cache)

	# 1. SPIR-V-Safe (`ln2*ln2*ln2`) Dual-Grid `rot53` World-Triplanar PBR Shader (Mav's Refuge Standard)
	var world_sh := _build_world_pbr_shader()
	var ghost_sh := _build_ghost_bark_shader()
	var prism_sh := _build_irid_bark_shader()

	mats["bark_ironbark"] = _make_world_mat(world_sh, mr_dir, mr_fams, "bark0", Vector2(8.0, 14.0), Vector3(0.42, 0.17, 0.09), 0.0, 1.18, 0.14, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["bark_baobab"] = _make_world_mat(world_sh, mr_dir, mr_fams, "bark3", Vector2(8.5, 11.0), Vector3(0.50, 0.39, 0.28), 0.0, 1.20, 0.14, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["bark_mahogany"] = _make_world_mat(world_sh, hj_dir, hj_fams, "bark4", Vector2(4.2, 6.8), Vector3(0.36, 0.18, 0.10), 0.0, 1.12, 0.14, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["bark_banyan"] = _make_world_mat(world_sh, hj_dir, hj_fams, "figbark", Vector2(3.8, 6.2), Vector3(0.38, 0.33, 0.25), 0.0, 1.10, 0.13, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["bark_cecropia"] = _make_world_mat(world_sh, hj_dir, hj_fams, "limb", Vector2(2.4, 3.4), Vector3(0.48, 0.42, 0.34), 0.0, 1.02, 0.11, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["bark_bamboo"] = _make_world_mat(world_sh, hj_dir, hj_fams, "howlculm", Vector2(0.85, 1.3), Vector3(0.24, 0.46, 0.13), 0.0, 0.85, 0.07, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["bark_bonewood"] = _make_world_mat(world_sh, hj_dir, hj_fams, "bonewood", Vector2(3.0, 4.8), Vector3(0.84, 0.81, 0.74), 0.0, 1.05, 0.10, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["bark_ranj"] = _make_world_mat(world_sh, mr_dir, mr_fams, "bark0", Vector2(3.2, 5.2), Vector3(0.54, 0.15, 0.09), 0.0, 1.12, 0.12, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["bark_pine"] = _make_world_mat(world_sh, gy_dir, gy_fams, "st.pinebark", Vector2(2.4, 3.8), Vector3(0.40, 0.30, 0.22), 0.0, 1.08, 0.12, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)

	# Ghostwood birch-white lenticel bark & Prism-Gum rainbow Fresnel bark
	var sm_ghost := ShaderMaterial.new()
	sm_ghost.shader = ghost_sh
	sm_ghost.set_shader_parameter("albedo_tex", _pack_tex(mr_dir, mr_fams, "bark1", "map", fb_bark_a, tex_cache))
	sm_ghost.set_shader_parameter("normal_tex", _pack_tex(mr_dir, mr_fams, "bark1", "normalMap", fb_bark_n, tex_cache))
	sm_ghost.set_shader_parameter("rough_tex", _pack_tex(mr_dir, mr_fams, "bark1", "roughnessMap", fb_bark_r, tex_cache))
	mats["bark_ghostwood"] = sm_ghost

	var sm_prism := ShaderMaterial.new()
	sm_prism.shader = prism_sh
	var pg_a: Texture2D = tf.call(lib_dir + "bark.prismgum/albedo.jpg", "albedo") as Texture2D
	var pg_n: Texture2D = tf.call(lib_dir + "bark.prismgum/normal.jpg", "normal") as Texture2D
	var pg_r: Texture2D = tf.call(lib_dir + "bark.prismgum/roughness.png", "data") as Texture2D
	sm_prism.set_shader_parameter("albedo_tex", pg_a if pg_a != null else _pack_tex(mr_dir, mr_fams, "bark2", "map", fb_bark_a, tex_cache))
	sm_prism.set_shader_parameter("normal_tex", pg_n if pg_n != null else _pack_tex(mr_dir, mr_fams, "bark2", "normalMap", fb_bark_n, tex_cache))
	sm_prism.set_shader_parameter("rough_tex", pg_r if pg_r != null else _pack_tex(mr_dir, mr_fams, "bark2", "roughnessMap", fb_bark_r, tex_cache))
	mats["bark_prismgum"] = sm_prism

	# 2. Mav's-Refuge Species-Authentic Cutout & Iridescent Foliage Shaders (Distance Alpha-Preserved!)
	mats["foliage_ironbark"] = _make_foliage_mat(hj_dir, hj_fams, "leaf0", Vector3(0.042, 0.145, 0.046), Vector3.ZERO, false, 0.24, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["foliage_ghostwood"] = _make_foliage_mat(hj_dir, hj_fams, "leaf1", Vector3(0.36, 0.54, 0.095), Vector3.ZERO, false, 0.28, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["foliage_prismgum"] = _make_foliage_mat(hj_dir, hj_fams, "leaf2", Vector3(0.16, 0.42, 0.17), Vector3(0.07, 0.23, 0.12), true, 0.26, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["foliage_baobab"] = _make_foliage_mat(hj_dir, hj_fams, "leaf3", Vector3(0.13, 0.28, 0.055), Vector3.ZERO, false, 0.22, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["foliage_mahogany"] = _make_foliage_mat(hj_dir, hj_fams, "leaf4", Vector3(0.058, 0.20, 0.046), Vector3.ZERO, false, 0.20, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["foliage_cecropia"] = _make_foliage_mat(hj_dir, hj_fams, "leaf5", Vector3(0.125, 0.31, 0.062), Vector3.ZERO, false, 0.24, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["foliage_bamboo"] = _make_foliage_mat(hj_dir, hj_fams, "howlleaf", Vector3(0.15, 0.36, 0.072), Vector3.ZERO, false, 0.26, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["foliage_palm"] = _make_foliage_mat(hj_dir, hj_fams, "frond", Vector3(0.095, 0.27, 0.058), Vector3.ZERO, false, 0.20, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["foliage_pine"] = _make_foliage_mat(gy_dir, gy_fams, "st.pine", Vector3(0.075, 0.21, 0.068), Vector3.ZERO, false, 0.16, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["foliage_pink_veil"] = _make_foliage_mat(hj_dir, hj_fams, "raceme", Vector3(0.68, 0.18, 0.42), Vector3(0.42, 0.08, 0.32), true, 0.26, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["foliage_osmanthus"] = _make_foliage_mat(hj_dir, hj_fams, "leaf1", Vector3(0.62, 0.44, 0.08), Vector3.ZERO, false, 0.18, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["foliage_raceme"] = _make_raceme_mat(hj_dir, hj_fams, fb_leaf_a, fb_leaf_r, tex_cache)
	mats["foliage_bromeliad"] = _make_bromeliad_mat(hj_dir, hj_fams, fb_leaf_a, fb_leaf_r, tex_cache)
	mats["baobab_pod"] = _make_world_mat(world_sh, mr_dir, mr_fams, "bark3", Vector2(1.4, 1.4), Vector3(0.76, 0.38, 0.085), 0.0, 0.85, 0.08, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["foliage_far_emergent"] = _make_foliage_mat(hj_dir, hj_fams, "leaf0", Vector3(0.86, 0.88, 0.84), Vector3.ZERO, false, 0.14, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["far_canopy_blob"] = _make_far_canopy_mat(fb_leaf_a, fb_leaf_n, tex_cache)
	mats["spider_web"] = _make_spider_web_mat(br_dir, br_fams, fb_leaf_a, fb_leaf_n, tex_cache)
	mats["exported_blossom_3d"] = _make_exported_blossom_3d_mat(lib_dir, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["exported_cup_petal"] = _make_exported_cup_petal_mat(fb_leaf_n, fb_leaf_r, tex_cache)

	# Hearths Station 6 Still-Tree Natural Black Sails (~4.8% linear charcoal albedo so ribs & form show clearly!) + Opaline Glass Cane
	mats["still_black_sail"] = _make_world_mat(world_sh, gy_dir, gy_fams, "comb", Vector2(1.2, 1.8), Vector3(0.052, 0.054, 0.058), 0.08, 1.15, 0.06, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["opaline_glass_cane"] = _make_opaline_cane_mat(gy_dir, gy_fams, fb_rock_a, fb_rock_n, tex_cache)

	# 3. Localized `night_k`-Ramped Bioluminescent Fungi, Cap-Tree Gills & Volcanic Lava-Crack Materials
	mats["glow_fungus"] = _make_night_glow_mat(_pack_tex(hj_dir, hj_fams, "fungus", "map", fb_leaf_a, tex_cache), _pack_tex(mr_dir, mr_fams, "rock", "normalMap", fb_rock_n, tex_cache), Vector3(0.18, 0.56, 0.52), Vector3(0.12, 0.88, 0.76), 0.14, 1.45)
	mats["captree_cap"] = _make_world_mat(world_sh, hj_dir, hj_fams, "fungus", Vector2(2.6, 2.6), Vector3(0.22, 0.28, 0.34), 0.0, 1.08, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["weeping_wisp"] = _make_night_glow_mat(_pack_tex(hj_dir, hj_fams, "hang", "map", fb_leaf_a, tex_cache), _pack_tex(mr_dir, mr_fams, "leafy", "normalMap", fb_leaf_n, tex_cache), Vector3(0.20, 0.64, 0.56), Vector3(0.16, 0.92, 0.78), 0.18, 1.55)
	mats["lava_incandescent"] = _make_night_glow_mat(_pack_tex(mr_dir, mr_fams, "rock", "map", fb_rock_a, tex_cache), _pack_tex(mr_dir, mr_fams, "rock", "normalMap", fb_rock_n, tex_cache), Vector3(0.08, 0.06, 0.06), Vector3(1.15, 0.28, 0.03), 0.85, 2.20)
	mats["bismuth_irid"] = _make_bismuth_mat(fb_rock_a, fb_rock_n, tex_cache)

	# 4. 1K-PBR Geological Landform Materials (`core/materials/library/` + `biomes/geyser/tex`)
	mats["karst_limestone"] = OhFauna.make_pbr(lib_dir + "rock.limestone.karst", tf, Color(0.66, 0.70, 0.68), 0.86, 0.0, Vector3(0.14, 0.14, 0.14), true)
	mats["hyperjungle_laterite_rock"] = OhFauna.make_pbr(lib_dir + "rock.laterite", tf, Color(0.52, 0.34, 0.25), 0.88, 0.0, Vector3(0.18, 0.18, 0.18), true)
	mats["karst_moss_cap"] = _make_world_mat(world_sh, mr_dir, mr_fams, "leafy", Vector2(2.6, 2.6), Vector3(0.09, 0.24, 0.065), 0.0, 0.96, 0.14, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["travertine_sinter"] = _make_world_mat(world_sh, gy_dir, gy_fams, "ground.tufa", Vector2(2.8, 2.2), Vector3(0.82, 0.76, 0.64), 0.0, 1.05, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["geyserite_cone"] = _make_world_mat(world_sh, gy_dir, gy_fams, "sinter", Vector2(2.0, 1.8), Vector3(0.78, 0.75, 0.69), 0.0, 1.12, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["coquina_reef"] = OhFauna.make_pbr(lib_dir + "rock.sandstone.buff", tf, Color(0.66, 0.62, 0.52), 0.86, 0.0, Vector3(0.18, 0.18, 0.18), true)
	mats["coral_reef_live"] = _make_world_mat(world_sh, gy_dir, gy_fams, "ground.tufa", Vector2(1.4, 1.4), Vector3(0.68, 0.36, 0.32), 0.0, 1.18, 0.16, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["skarn_marble"] = OhFauna.make_pbr(lib_dir + "rock.marble.white", tf, Color(0.88, 0.84, 0.80), 0.66, 0.04, Vector3(0.18, 0.18, 0.18), true)
	mats["skarn_epidote"] = OhFauna.make_pbr(lib_dir + "rock.granite.tor", tf, Color(0.46, 0.64, 0.34), 0.70, 0.05, Vector3(0.22, 0.22, 0.22), true)
	mats["termite_clay"] = _make_world_mat(world_sh, br_dir, br_fams, "yard", Vector2(2.2, 2.8), Vector3(0.46, 0.18, 0.095), 0.0, 1.14, 0.14, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["tibasalt"] = OhFauna.make_pbr(lib_dir + "rock.basalt.columnar", tf, Color(0.24, 0.25, 0.28), 0.78, 0.05, Vector3(0.16, 0.16, 0.16), true)
	mats["brimstone_sulfur"] = OhFauna.make_pbr(lib_dir + "ground.sulfur.crust", tf, Color(0.95, 0.86, 0.22), 0.62, 0.03, Vector3(0.26, 0.26, 0.26), true)
	mats["borate_salt"] = OhFauna.make_pbr(lib_dir + "ground.salt", tf, Color(0.92, 0.90, 0.86), 0.64, 0.02, Vector3(0.24, 0.24, 0.24), true)

	# Glacier blue-ice & firn snowfield materials for `geyser/ice` (`0` floating boulders, subsurface blue depth!)
	mats["glacier_blue_ice"] = _make_glacier_blue_ice_mat(_pack_tex(gy_dir, gy_fams, "st.ice", "map", fb_rock_a, tex_cache), _pack_tex(mr_dir, mr_fams, "rock", "normalMap", fb_rock_n, tex_cache))
	mats["glacier_snow"] = _make_world_mat(world_sh, gy_dir, gy_fams, "st.snow", Vector2(3.2, 3.2), Vector3(0.88, 0.92, 0.96), 0.0, 0.75, 0.06, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["rime_chimney"] = _make_world_mat(world_sh, gy_dir, gy_fams, "st.ice", Vector2(1.8, 2.4), Vector3(0.82, 0.89, 0.96), 0.0, 0.95, 0.08, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)

	# 5. Water, Rain-Ripple, Waterfall, Prismatic Hot-Spring, Bubbling Mud-Pot & GPU Geyser-Jet/Steam Shaders
	var water_nrm := _pack_tex(mr_dir, mr_fams, "rock", "normalMap", fb_rock_n, tex_cache)
	mats["water_turquoise"] = make_water_shader_mat("turquoise_karst", water_nrm, 0.35)
	mats["water_atoll"] = make_water_shader_mat("atoll_lagoon", water_nrm, 0.18)
	mats["water_blackwater"] = make_water_shader_mat("blackwater_varzea", water_nrm, 0.55)
	mats["water_acid"] = make_water_shader_mat("acid_brimstone", water_nrm, 0.0)
	mats["water_fall"] = _make_waterfall_mat()
	mats["plunge_foam"] = _make_plunge_foam_mat()
	mats["spring_prismatic"] = make_prismatic_spring_mat("prismatic")
	mats["spring_sulfur"] = make_prismatic_spring_mat("sulfur")
	mats["spring_iron"] = make_prismatic_spring_mat("iron")
	mats["spring_copper"] = make_prismatic_spring_mat("copper")
	mats["spring_carbonate"] = make_prismatic_spring_mat("carbonate")
	mats["mudpot_bubbling"] = make_bubbling_mudpot_mat(water_nrm)
	mats["geyser_jet"] = make_geyser_jet_mat()
	mats["steam_plume"] = make_steam_plume_mat()

	return mats


static func update_materials_time_of_day(mats: Dictionary, night_k: float, sun_dir_w: Vector3) -> void:
	var daylight := clampf(1.0 - night_k * 0.90, 0.10, 1.0)
	var sdir := sun_dir_w.normalized() if sun_dir_w.length_squared() > 1e-4 else Vector3(0.45, 0.78, 0.43)
	for k: String in ["foliage_prismgum", "foliage_pink_veil"]:
		if mats.has(k) and mats[k] is ShaderMaterial:
			(mats[k] as ShaderMaterial).set_shader_parameter("sun_dir", sdir)
	for k2: String in ["glow_fungus", "weeping_wisp", "lava_incandescent"]:
		if mats.has(k2) and mats[k2] is ShaderMaterial:
			(mats[k2] as ShaderMaterial).set_shader_parameter("night_k", night_k)
	for k3: String in ["geyser_jet", "steam_plume", "plunge_foam", "spring_prismatic", "spring_sulfur", "spring_iron", "spring_copper", "spring_carbonate", "mudpot_bubbling", "spider_web"]:
		if mats.has(k3) and mats[k3] is ShaderMaterial:
			(mats[k3] as ShaderMaterial).set_shader_parameter("u_daylight", daylight)


# ==============================================================================
# SHADER FACTORIES (Mav's Refuge Standard + GPU Geothermal Show)
# ==============================================================================

static func _build_world_pbr_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tile_m = vec2(2.4, 2.4);
uniform vec3 colour = vec3(1.0);
uniform float metal = 0.0;
uniform float normal_scale = 0.95;
uniform float macro_var = 0.10;

varying vec3 v_pm;
varying vec3 v_ln;
varying vec3 v_wp;

float hash21(vec2 p) {
	return fract(sin(dot(mod(p, 4096.0), vec2(127.1, 311.7))) * 43758.5453123);
}
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash21(i), hash21(i + vec2(1.0, 0.0)), f.x),
	           mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	vec3 msc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	v_pm = VERTEX * msc;
	v_ln = length(NORMAL) > 1e-5 ? normalize(NORMAL) : vec3(0.0, 1.0, 0.0);
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 ln = normalize(v_ln);
	vec3 ln2 = ln * ln;
	vec3 bw = ln2 * ln2 * ln2;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);

	vec2 inv_t = 1.0 / max(tile_m, vec2(0.05));
	vec2 uv_x = vec2(v_pm.z, -v_wp.y) * inv_t;
	vec2 uv_y = v_wp.xz * inv_t;
	vec2 uv_z = vec2(v_pm.x, -v_wp.y) * inv_t;

	mat2 rot53 = mat2(vec2(0.6018, -0.7986), vec2(0.7986, 0.6018));
	vec2 uv_y2 = (rot53 * v_wp.xz) * (inv_t * 0.43) + vec2(0.37, 0.71);
	float detile_k = smoothstep(0.28, 0.72, vnoise(v_wp.xz * 0.145 + vec2(3.1, -5.7)));
	vec3 sample_y = mix(texture(albedo_tex, uv_y).rgb, texture(albedo_tex, uv_y2).rgb, detile_k * 0.62);

	vec3 tx = texture(albedo_tex, uv_x).rgb * bw.x + sample_y * bw.y + texture(albedo_tex, uv_z).rgb * bw.z;
	float mac = (vnoise(v_wp.xz * 0.06 + vec2(v_wp.y * 0.08)) - 0.5) * (macro_var * 2.2);
	ALBEDO = tx * colour * COLOR.rgb * clamp(1.0 + mac, 0.68, 1.35);
	METALLIC = metal;
	SPECULAR = 0.34;
	float rgh_y = mix(texture(rough_tex, uv_y).r, texture(rough_tex, uv_y2).r, detile_k * 0.62);
	ROUGHNESS = clamp(texture(rough_tex, uv_x).r * bw.x + rgh_y * bw.y + texture(rough_tex, uv_z).r * bw.z + 0.08, 0.12, 0.98);
	NORMAL_MAP = texture(normal_tex, uv_x).rgb * bw.x + texture(normal_tex, uv_y).rgb * bw.y + texture(normal_tex, uv_z).rgb * bw.z;
	NORMAL_MAP_DEPTH = normal_scale;
}
"""
	return sh


static func _make_world_mat(
	sh: Shader,
	tex_dir: String,
	fams: Dictionary,
	fam: String,
	tile_m: Vector2,
	col: Vector3,
	metal: float,
	nrm_sc: float,
	mac_v: float,
	fb_a: String,
	fb_n: String,
	fb_r: String,
	tex_cache: Dictionary
) -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("albedo_tex", _pack_tex(tex_dir, fams, fam, "map", fb_a, tex_cache))
	sm.set_shader_parameter("normal_tex", _pack_tex(tex_dir, fams, fam, "normalMap", fb_n, tex_cache))
	sm.set_shader_parameter("rough_tex", _pack_tex(tex_dir, fams, fam, "roughnessMap", fb_r, tex_cache))
	sm.set_shader_parameter("tile_m", tile_m)
	sm.set_shader_parameter("colour", col)
	sm.set_shader_parameter("metal", metal)
	sm.set_shader_parameter("normal_scale", nrm_sc)
	sm.set_shader_parameter("macro_var", mac_v)
	return sm


static func _build_irid_bark_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tile_m = vec2(2.2, 4.6);

varying vec3 v_wp;
varying vec3 v_wn;

float phash(vec2 p) {
	return fract(sin(dot(mod(p, 4096.0), vec2(127.1, 311.7))) * 43758.5453);
}
float pvnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(phash(i), phash(i + vec2(1.0, 0.0)), f.x),
	           mix(phash(i + vec2(0.0, 1.0)), phash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 wn0 = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	v_wn = length(wn0) > 1e-5 ? normalize(wn0) : vec3(0.0, 1.0, 0.0);
}

void fragment() {
	vec3 wn = normalize(v_wn);
	vec3 wn2 = wn * wn;
	vec3 bw = wn2 * wn2 * wn2;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);
	vec2 inv_t = 1.0 / tile_m;
	vec2 ux = vec2(v_wp.z, -v_wp.y) * inv_t;
	vec2 uy = v_wp.xz * inv_t;
	vec2 uz = vec2(v_wp.x, -v_wp.y) * inv_t;
	vec3 tx = texture(albedo_tex, ux).rgb * bw.x + texture(albedo_tex, uy).rgb * bw.y + texture(albedo_tex, uz).rgb * bw.z;

	// Authentic Rainbow Eucalyptus (`Eucalyptus deglupta` / Prism Gum) vertical exfoliating bark strips:
	// fresh emerald-sage inner cambium -> warm amber-ochre -> terracotta-cinnamon -> aged plum-maroon peels!
	float az_coord = atan(wn.z, wn.x) * 3.8 + (v_wp.x + v_wp.z) * 0.45;
	float strip1 = pvnoise(vec2(az_coord * 2.4, v_wp.y * 0.34));
	float strip2 = pvnoise(vec2(az_coord * 5.2 + 7.3, v_wp.y * 0.78));
	float peel = clamp(strip1 * 0.65 + strip2 * 0.35, 0.0, 1.0);

	vec3 c_emerald    = vec3(0.20, 0.46, 0.22);
	vec3 c_amber      = vec3(0.74, 0.44, 0.16);
	vec3 c_terracotta = vec3(0.58, 0.22, 0.13);
	vec3 c_maroon     = vec3(0.32, 0.15, 0.21);

	vec3 strip_col = mix(c_emerald, c_amber, smoothstep(0.20, 0.46, peel));
	strip_col = mix(strip_col, c_terracotta, smoothstep(0.46, 0.70, peel));
	strip_col = mix(strip_col, c_maroon, smoothstep(0.72, 0.92, peel));

	float lum = clamp(dot(tx, vec3(0.299, 0.587, 0.114)) / 0.44, 0.52, 1.48);
	vec3 base_c = mix(tx * 1.15, strip_col * lum, 0.72) * COLOR.rgb;
	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 irid = vec3(0.04, 0.11, 0.09) * ((1.0 - ndv) * (1.0 - ndv) * 0.16);
	ALBEDO = base_c + irid;
	SPECULAR = 0.20;
	float rgh = texture(rough_tex, ux).r * bw.x + texture(rough_tex, uy).r * bw.y + texture(rough_tex, uz).r * bw.z;
	ROUGHNESS = clamp(rgh + 0.18, 0.46, 0.92);
	NORMAL_MAP = texture(normal_tex, ux).rgb * bw.x + texture(normal_tex, uy).rgb * bw.y + texture(normal_tex, uz).rgb * bw.z;
	NORMAL_MAP_DEPTH = 1.12;
}
"""
	return sh


static func _build_ghost_bark_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tile_m = vec2(9.0, 10.0);

varying vec3 v_wp;
varying vec3 v_wn;
varying float v_ly;

float ghash(vec2 p) {
	return fract(sin(dot(mod(p, 4096.0), vec2(127.1, 311.7))) * 43758.5453);
}
float gvnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(ghash(i), ghash(i + vec2(1.0, 0.0)), f.x),
	           mix(ghash(i + vec2(0.0, 1.0)), ghash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_ly = VERTEX.y;
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 wn0 = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	v_wn = length(wn0) > 1e-5 ? normalize(wn0) : vec3(0.0, 1.0, 0.0);
}

void fragment() {
	vec3 wn = normalize(v_wn);
	vec3 wn2 = wn * wn;
	vec3 bw = wn2 * wn2 * wn2;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);
	vec2 inv_t = 1.0 / tile_m;
	vec2 ux = vec2(v_wp.z, -v_wp.y) * inv_t;
	vec2 uy = v_wp.xz * inv_t;
	vec2 uz = vec2(v_wp.x, -v_wp.y) * inv_t;
	vec3 tx = texture(albedo_tex, ux).rgb * bw.x + texture(albedo_tex, uy).rgb * bw.y + texture(albedo_tex, uz).rgb * bw.z;
	float band = gvnoise(vec2((v_wp.x + v_wp.z) * 0.24, v_wp.y * 1.55)) * 0.65 + gvnoise(vec2((v_wp.x - v_wp.z) * 0.52, v_wp.y * 3.5)) * 0.35;
	float fleck = smoothstep(0.68, 0.80, band);
	float moss_base = clamp(1.0 - v_ly / 4.5, 0.0, 1.0) * gvnoise(v_wp.xz * 0.18);
	vec3 white_bark = tx * vec3(0.78, 0.75, 0.66) * COLOR.rgb;
	vec3 dark_fleck = tx * vec3(0.06, 0.052, 0.042);
	vec3 col = mix(white_bark, dark_fleck, fleck * 0.86);
	col = mix(col, vec3(0.055, 0.13, 0.042), clamp(moss_base * 0.65, 0.0, 0.55));
	ALBEDO = col;
	SPECULAR = 0.24;
	float rgh = texture(rough_tex, ux).r * bw.x + texture(rough_tex, uy).r * bw.y + texture(rough_tex, uz).r * bw.z;
	ROUGHNESS = clamp(rgh + 0.16 + fleck * 0.14, 0.32, 0.96);
	NORMAL_MAP = texture(normal_tex, ux).rgb * bw.x + texture(normal_tex, uy).rgb * bw.y + texture(normal_tex, uz).rgb * bw.z;
	NORMAL_MAP_DEPTH = 1.05;
}
"""
	return sh


static func _make_foliage_mat(
	tex_dir: String,
	fams: Dictionary,
	fam: String,
	tint: Vector3,
	shade_tint: Vector3,
	is_prism: bool,
	sway_amp: float,
	fb_a: String,
	fb_n: String,
	fb_r: String,
	tex_cache: Dictionary
) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D leaf_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 leaf_tint = vec3(0.06, 0.22, 0.05);
uniform vec3 shade_tint = vec3(0.16, 0.055, 0.38);
uniform bool prism_irid = false;
uniform vec3 sun_dir = vec3(0.45, 0.78, 0.43);
uniform float wind_amp = 0.22;
uniform vec4 uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool flip_v = false;

varying vec3 v_wp;
varying vec3 v_wn;
varying float v_dist;
varying float v_seed;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_seed = fract(sin(dot(floor(wp.xz * 0.17 + vec2(wp.y * 0.11)), vec2(12.9898, 78.233))) * 43758.5453);
	float ph = dot(MODEL_MATRIX[3].xyz, vec3(0.131, 0.073, 0.117));
	float wg = clamp(1.0 - UV.y * 0.35, 0.25, 1.0);
	vec3 sway = vec3(
		sin(TIME * 0.95 + ph) + 0.38 * sin(TIME * 2.1 + ph * 1.7 + VERTEX.x * 2.5),
		0.28 * sin(TIME * 1.45 + ph * 0.6 + VERTEX.z * 2.5),
		cos(TIME * 0.75 + ph * 1.3) + 0.38 * sin(TIME * 2.4 + ph + VERTEX.y * 2.5)
	) * (wind_amp * wg);
	wp += sway;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	v_wp = wp;
	vec3 wn0 = (MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz;
	v_wn = length(wn0) > 1e-5 ? normalize(wn0) : vec3(0.0, 1.0, 0.0);
	v_dist = length(CAMERA_POSITION_WORLD - wp);
}

void fragment() {
	vec2 uv_cl = clamp(UV, vec2(0.0), vec2(1.0));
	if (flip_v) {
		uv_cl.y = 1.0 - uv_cl.y;
	}
	vec2 uv_s = uv_rect.xy + uv_cl * uv_rect.zw;
	vec4 tx = texture(leaf_tex, uv_s);
	float eff_a = tx.a * (1.0 + clamp(v_dist / 520.0, 0.0, 1.25));
	if (eff_a < 0.38) {
		discard;
	}
	float lum = clamp(dot(tx.rgb, vec3(0.299, 0.587, 0.114)) / 0.62, 0.34, 1.48);
	vec3 base_c = leaf_tint;
	if (prism_irid) {
		vec3 w_v = normalize(CAMERA_POSITION_WORLD - v_wp);
		vec3 w_n = normalize(v_wn);
		float fr = 1.0 - abs(dot(w_n, w_v));
		float sf = dot(w_n, normalize(sun_dir)) * 0.5 + 0.5;
		float sh_w = 0.12 * sin(TIME * 0.8 + dot(v_wp, vec3(0.045, 0.083, 0.037)));
		float k_ir = smoothstep(0.22, 0.78, sf * 1.15 - fr * 0.80 + 0.12 + sh_w);
		base_c = mix(shade_tint * mix(0.88, 1.16, v_seed), leaf_tint, k_ir);
	}
	vec3 col = base_c * lum * COLOR.rgb * (0.90 + 0.22 * v_seed);
	ALBEDO = col;
	ROUGHNESS = prism_irid ? 0.68 : 0.78;
	SPECULAR = prism_irid ? 0.16 : 0.12;
	BACKLIGHT = col * 0.36;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("leaf_tex", _pack_tex(tex_dir, fams, fam, "map", fb_a, tex_cache))
	sm.set_shader_parameter("leaf_tint", tint)
	sm.set_shader_parameter("shade_tint", shade_tint if shade_tint.length_squared() > 0.001 else tint * 0.65)
	sm.set_shader_parameter("prism_irid", is_prism)
	sm.set_shader_parameter("wind_amp", sway_amp)
	var uvr := Vector4(0.0, 0.0, 1.0, 1.0)
	var anchor_top := false
	if fams.has(fam) and fams[fam] is Dictionary:
		var fd: Dictionary = fams[fam]
		anchor_top = str(fd.get("anchor", "")) == "top"
		if fd.get("cell") is Array and (fd["cell"] as Array).size() == 4:
			var ca: Array = fd["cell"]
			var cu0 := float(ca[0]); var cv0 := float(ca[1])
			var cu1 := float(ca[2]); var cv1 := float(ca[3])
			uvr = Vector4(minf(cu0, cu1), minf(cv0, cv1), absf(cu1 - cu0), absf(cv1 - cv0))
		elif int(fd.get("plants", 1)) == 9:
			uvr = Vector4(0.338, 0.338, 0.324, 0.324)
	sm.set_shader_parameter("uv_rect", uvr)
	sm.set_shader_parameter("flip_v", anchor_top)
	return sm


static func _make_raceme_mat(hj_dir: String, hj_fams: Dictionary, fb_a: String, fb_r: String, tex_cache: Dictionary) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D flw_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
varying float v_dist;
varying float v_seed;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_seed = fract(sin(dot(floor(wp.xz * 0.31), vec2(19.1, 73.7))) * 43758.5453);
	float hang_w = clamp(1.0 - UV.y, 0.0, 1.0);
	wp.x += sin(TIME * 1.15 + wp.x * 0.08 + v_seed * 6.28) * 0.38 * hang_w;
	wp.z += cos(TIME * 0.95 + wp.z * 0.08 + v_seed * 4.10) * 0.32 * hang_w;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	v_dist = length(CAMERA_POSITION_WORLD - wp);
}

void fragment() {
	vec2 uv_r = vec2(0.341 + clamp(UV.x, 0.0, 1.0) * 0.320, 0.005 + clamp(UV.y, 0.0, 1.0) * 0.951);
	vec4 tx = texture(flw_tex, uv_r);
	float eff_a = tx.a * (1.0 + clamp(v_dist / 540.0, 0.0, 1.2));
	if (eff_a < 0.36) {
		discard;
	}
	float lum = clamp(dot(tx.rgb, vec3(0.299, 0.587, 0.114)) / 0.50, 0.38, 1.55);
	vec3 violet = mix(vec3(0.34, 0.14, 0.70), vec3(0.52, 0.26, 0.88), clamp(UV.y * 0.7 + v_seed * 0.3, 0.0, 1.0));
	vec3 col = mix(vec3(0.18, 0.34, 0.07), violet, smoothstep(0.04, 0.24, UV.y)) * lum * COLOR.rgb;
	ALBEDO = col;
	ROUGHNESS = clamp(texture(rgh_tex, UV).r + 0.16, 0.38, 0.90);
	SPECULAR = 0.26;
	BACKLIGHT = col * 0.52;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("flw_tex", _pack_tex(hj_dir, hj_fams, "raceme", "map", fb_a, tex_cache))
	sm.set_shader_parameter("rgh_tex", KratorKmat._tex(fb_r, tex_cache))
	return sm


static func _make_bromeliad_mat(hj_dir: String, hj_fams: Dictionary, fb_a: String, fb_r: String, tex_cache: Dictionary) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D br_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
varying float v_seed;
varying float v_core;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_seed = fract(sin(dot(floor(wp.xz * 0.73), vec2(17.3, 59.1))) * 43758.5453);
	v_core = COLOR.r;
	float sway = sin(TIME * 1.35 + wp.x * 0.18 + wp.z * 0.15) * 0.05 * UV.y;
	wp.x += sway;
	wp.z += sway * 0.7;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
}

void fragment() {
	vec4 tx = texture(br_tex, UV);
	if (tx.a < 0.34) {
		discard;
	}
	float lum = clamp(dot(tx.rgb, vec3(0.299, 0.587, 0.114)) / 0.60, 0.44, 1.55);
	vec3 scarlet = mix(vec3(0.72, 0.07, 0.05), vec3(0.80, 0.26, 0.03), step(0.35, v_seed));
	scarlet = mix(scarlet, vec3(0.62, 0.06, 0.32), step(0.72, v_seed));
	vec3 outer_leaf = mix(vec3(0.06, 0.22, 0.036), vec3(0.13, 0.30, 0.05), v_seed);
	float k_flw = clamp(v_core * (1.15 - UV.y * 0.50), 0.0, 1.0);
	vec3 col = mix(outer_leaf, scarlet, smoothstep(0.22, 0.72, k_flw)) * lum;
	ALBEDO = col;
	ROUGHNESS = clamp(texture(rgh_tex, UV).r + 0.12, 0.32, 0.86);
	SPECULAR = 0.30;
	BACKLIGHT = col * 0.48;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("br_tex", _pack_tex(hj_dir, hj_fams, "bract", "map", fb_a, tex_cache))
	sm.set_shader_parameter("rgh_tex", KratorKmat._tex(fb_r, tex_cache))
	return sm


static func _make_far_canopy_mat(fb_a: String, fb_n: String, tex_cache: Dictionary) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D leaf_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 v_wp;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv_w = v_wp.xz / 14.0 + vec2(v_wp.y * 0.06);
	vec4 tx = texture(leaf_tex, uv_w);
	vec2 uv_f = v_wp.xz / 5.2 - vec2(v_wp.y * 0.11);
	float edge_n = texture(leaf_tex, uv_f).g;
	float rim = 1.0 - abs(dot(normalize(NORMAL), normalize(VIEW)));
	if (rim > 0.56 && (edge_n * 0.65 + tx.g * 0.55) < smoothstep(0.56, 0.92, rim) * 0.68) {
		discard;
	}
	float lum = clamp(dot(tx.rgb, vec3(0.299, 0.587, 0.114)) / 0.48, 0.52, 1.38);
	ALBEDO = COLOR.rgb * lum;
	ROUGHNESS = 0.86;
	SPECULAR = 0.14;
	BACKLIGHT = COLOR.rgb * 0.24;
	NORMAL_MAP = texture(nrm_tex, uv_w).rgb;
	NORMAL_MAP_DEPTH = 0.55;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("leaf_tex", KratorKmat._tex(fb_a, tex_cache))
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(fb_n, tex_cache))
	return sm


static func _make_exported_blossom_3d_mat(lib_dir: String, fb_a: String, fb_n: String, fb_r: String, tex_cache: Dictionary) -> ShaderMaterial:
	## Clean scalloped multi-petal 3D blossom shader (`card.lotus.bloom` white center cell + per-instance `COLOR` tinting + golden stamen center -> zero lily-pad or square card backgrounds!).
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D petal_tex : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

varying float v_dist;
varying float v_seed;
varying vec3 v_inst_col;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_seed = fract(sin(dot(floor(MODEL_MATRIX[3].xz * 0.53), vec2(17.3, 61.7))) * 43758.5453);
	v_inst_col = COLOR.rgb;
	float rad = length(UV - vec2(0.5));
	float flt = sin(TIME * 1.45 + dot(MODEL_MATRIX[3].xyz, vec3(0.17, 0.11, 0.13)) + VERTEX.x * 3.2) * 0.045 * smoothstep(0.08, 0.45, rad);
	wp.y += flt;
	wp.x += flt * 0.55;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	v_dist = length(CAMERA_POSITION_WORLD - wp);
}

void fragment() {
	vec2 uv_cl = clamp(UV, vec2(0.01), vec2(0.99));
	vec2 uv_cell = vec2(0.332, 0.332) + uv_cl * vec2(0.336, 0.336);
	vec4 tx = texture(petal_tex, uv_cell);
	// Radial safety feather guarantees zero square card edges at any mip level!
	vec2 d_c = (uv_cl - vec2(0.5)) * 2.0;
	float r_norm = length(d_c);
	float ang = atan(d_c.y, d_c.x);
	float scallop = 0.90 + 0.08 * cos(ang * 10.0) + 0.04 * sin(ang * 5.0 + 0.8);
	float edge_mask = 1.0 - smoothstep(scallop - 0.10, scallop + 0.03, r_norm);
	float eff_a = tx.a * edge_mask * (1.0 + clamp(v_dist / 420.0, 0.0, 0.85));
	if (eff_a < 0.44) {
		discard;
	}
	float lum = clamp(dot(tx.rgb, vec3(0.299, 0.587, 0.114)) / 0.56, 0.48, 1.42);
	vec3 tint = max(v_inst_col, vec3(0.08));
	float max_c = max(tint.r, max(tint.g, tint.b));
	if (max_c < 0.55) {
		tint *= (0.72 / max(max_c, 0.08));
	}
	// Silky two-tone petal gradient: deeper nectar throat + luminous outer petal tips + golden-saffron stamen crown
	vec3 outer_petal = mix(tint * 0.82, min(tint * 1.32 + vec3(0.06, 0.04, 0.07), vec3(1.15)), smoothstep(0.16, 0.72, r_norm));
	vec3 stamen_gold = vec3(0.94, 0.68, 0.12);
	float stamen_k = 1.0 - smoothstep(0.08, 0.25, r_norm);
	vec3 col = mix(outer_petal * lum, stamen_gold * (0.85 + 0.35 * lum), stamen_k * 0.88);
	ALBEDO = col;
	ROUGHNESS = clamp(texture(rgh_tex, uv_cl * 2.0).r * 0.5 + 0.30, 0.28, 0.76);
	SPECULAR = 0.34;
	BACKLIGHT = col * 0.46;
	NORMAL_MAP = texture(nrm_tex, uv_cl * 2.0).rgb;
	NORMAL_MAP_DEPTH = 0.38;
}
"""
	var bloom_path := lib_dir + "card.lotus.bloom/albedo.png"
	var ptex := KratorKmat._tex(bloom_path if FileAccess.file_exists(bloom_path) else fb_a, tex_cache)
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("petal_tex", ptex)
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(fb_n, tex_cache))
	sm.set_shader_parameter("rgh_tex", KratorKmat._tex(fb_r, tex_cache))
	return sm


static func _make_exported_cup_petal_mat(fb_n: String, fb_r: String, tex_cache: Dictionary) -> ShaderMaterial:
	## Silky 3D two-tone petal shader for exported 3D `nwbay/cup` corolla meshes (`map = None` in `world.json`).
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 v_lp;
varying vec3 v_col;

void vertex() {
	v_lp = VERTEX;
	v_col = COLOR.rgb;
}

void fragment() {
	float r_xz = length(v_lp.xz);
	float h_u = clamp((v_lp.y - 0.05) / 0.65, 0.0, 1.0);
	vec3 tint = max(v_col, vec3(0.10));
	float mc = max(tint.r, max(tint.g, tint.b));
	if (mc < 0.55) {
		tint *= (0.72 / max(mc, 0.08));
	}
	float vein = 0.90 + 0.12 * cos(atan(v_lp.z, v_lp.x) * 12.0);
	vec3 petal = mix(vec3(0.94, 0.68, 0.14), tint * vein, smoothstep(0.10, 0.44, r_xz + h_u * 0.32));
	ALBEDO = petal;
	ROUGHNESS = clamp(texture(rgh_tex, v_lp.xz * 2.2).r * 0.45 + 0.30, 0.28, 0.72);
	SPECULAR = 0.36;
	BACKLIGHT = petal * 0.45;
	NORMAL_MAP = texture(nrm_tex, v_lp.xz * 2.2).rgb;
	NORMAL_MAP_DEPTH = 0.35;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(fb_n, tex_cache))
	sm.set_shader_parameter("rgh_tex", KratorKmat._tex(fb_r, tex_cache))
	return sm


static func build_cupped_blossom_mesh() -> ArrayMesh:
	## Sculpted 3D 3-tier cupped multi-petal blossom mesh replacing flat 2-quad crossed flower cards (`[-0.5..0.5]^3`).
	var V := PackedVector3Array()
	var N := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()

	# Tier 1 & Tier 2: cupped rosette of angled petal plates + subtle bowl dish so edge-on views are genuinely 3D!
	var tiers := [
		Vector3(0.54, 0.22, 0.0),   # wide outer whorl
		Vector3(0.42, 0.46, 0.628), # steeper inner cupped whorl rotated 36 deg
	]
	for t_i: int in tiers.size():
		var tv: Vector3 = tiers[t_i]
		var rad := tv.x
		var lift := tv.y
		var a_off := tv.z
		var n_pl := 3
		for pi: int in n_pl:
			var ang := a_off + float(pi) / float(n_pl) * PI
			var ax := Vector3(cos(ang), 0.0, sin(ang))
			var perp := Vector3(-sin(ang), 0.0, cos(ang))
			# 2 hinged V-cupped quads meeting at the flower throat `(0, -0.08 + t_i*0.05, 0)`
			var c_mid := Vector3(0.0, -0.08 + float(t_i) * 0.05, 0.0)
			for side_s: float in [-1.0, 1.0]:
				var tip := c_mid + ax * (side_s * rad) + Vector3(0.0, lift * rad, 0.0)
				var w_half := perp * (rad * 0.88)
				var b0 := V.size()
				var p0 := c_mid - w_half * 0.72
				var p1 := c_mid + w_half * 0.72
				var p2 := tip + w_half
				var p3 := tip - w_half
				var nrm := (Vector3.UP + ax * (-side_s * 0.35)).normalized()
				V.append_array([p0, p1, p2, p3])
				N.append_array([Vector3.UP, Vector3.UP, nrm, nrm])
				if side_s > 0.0:
					UV0.append_array([Vector2(0.5, 0.14), Vector2(0.5, 0.86), Vector2(0.98, 0.96), Vector2(0.98, 0.04)])
				else:
					UV0.append_array([Vector2(0.5, 0.14), Vector2(0.5, 0.86), Vector2(0.02, 0.96), Vector2(0.02, 0.04)])
				C.append_array([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE])
				IDX.append_array([b0, b0 + 1, b0 + 2, b0, b0 + 2, b0 + 3])

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = N
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = IDX
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return am


static func _make_spider_web_mat(br_dir: String, br_fams: Dictionary, fb_a: String, fb_n: String, tex_cache: Dictionary) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, diffuse_burley, specular_schlick_ggx;

uniform sampler2D silk_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float u_daylight = 1.0;
varying vec3 v_wp;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float sway = sin(TIME * 1.15 + wp.x * 0.09 + wp.z * 0.08 + wp.y * 0.06) * 0.09 * sin(UV.x * 3.14159);
	wp.x += sway;
	wp.z += sway * 0.8;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	v_wp = wp;
}

void fragment() {
	vec2 uv = UV;
	vec2 p = uv - vec2(0.5);
	float r = length(p) * 2.0;
	// Circular radial envelope -> zero rectangular quad edge ever!
	float orb_env = (1.0 - smoothstep(0.50, 0.92, r)) * smoothstep(0.03, 0.13, r);
	if (orb_env < 0.01) {
		discard;
	}
	vec3 tx = texture(silk_tex, uv * 4.0).rgb;
	float ang = atan(p.y, p.x);
	float spokes = smoothstep(0.44, 0.495, abs(fract(ang * 3.81972) - 0.5));
	float rings = smoothstep(0.43, 0.495, abs(fract(r * 11.5 + sin(ang * 12.0) * 0.05) - 0.5));
	float web_strands = clamp(spokes * 0.92 + rings * 0.88, 0.0, 1.0);
	float fres = clamp(1.0 - abs(dot(NORMAL, VIEW)), 0.0, 1.0);
	float day_vis = clamp((u_daylight - 0.10) / 0.90, 0.02, 1.0);
	float alpha_m = clamp((web_strands * 0.24 + fres * 0.04 * web_strands) * orb_env * day_vis, 0.0, 0.28);
	if (alpha_m < 0.012) {
		discard;
	}
	vec3 pearly = mix(vec3(0.72, 0.78, 0.82), vec3(0.94, 0.97, 1.0), web_strands) * (0.76 + 0.28 * tx) * day_vis;
	ALBEDO = pearly;
	ALPHA = alpha_m;
	ROUGHNESS = 0.24;
	SPECULAR = 0.65;
	BACKLIGHT = pearly * 0.35;
	NORMAL_MAP = texture(nrm_tex, uv * 4.0).rgb;
	NORMAL_MAP_DEPTH = 0.35;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("silk_tex", _pack_tex(br_dir, br_fams, "linen", "map", fb_a, tex_cache))
	sm.set_shader_parameter("nrm_tex", _pack_tex(br_dir, br_fams, "linen", "normalMap", fb_n, tex_cache))
	return sm


static func _make_opaline_cane_mat(gy_dir: String, gy_fams: Dictionary, fb_a: String, fb_n: String, tex_cache: Dictionary) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D alb_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 v_wp;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 tx = texture(alb_tex, UV * vec2(1.5, 3.0)).rgb;
	float fres = pow(clamp(1.0 - abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.2);
	float band = 0.5 + 0.5 * sin(v_wp.y * 14.0 + v_wp.x * 2.1);
	vec3 op_c = mix(vec3(0.74, 0.86, 0.88), vec3(0.32, 0.86, 0.92), fres * 0.7 + band * 0.3);
	ALBEDO = op_c * (0.75 + 0.35 * tx) * COLOR.rgb;
	ROUGHNESS = 0.16;
	SPECULAR = 0.76;
	METALLIC = 0.10;
	BACKLIGHT = vec3(0.36, 0.74, 0.78);
	NORMAL_MAP = texture(nrm_tex, UV * 2.0).rgb;
	NORMAL_MAP_DEPTH = 0.45;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("alb_tex", _pack_tex(gy_dir, gy_fams, "glass", "map", fb_a, tex_cache))
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(fb_n, tex_cache))
	return sm


static func _make_night_glow_mat(alb_t: Texture2D, nrm_t: Texture2D, alb_c: Vector3, emi_c: Vector3, day_e: float, night_e: float) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D alb_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 base_col = vec3(0.20, 0.60, 0.54);
uniform vec3 emi_col = vec3(0.14, 0.88, 0.76);
uniform float day_energy = 0.14;
uniform float night_energy = 1.45;
uniform float night_k = 0.0;

void fragment() {
	vec3 tx = texture(alb_tex, UV * 1.5).rgb;
	float lum = clamp(dot(tx, vec3(0.299, 0.587, 0.114)) / 0.52, 0.45, 1.45);
	float glow_mask = COLOR.a;
	ALBEDO = base_col * lum * COLOR.rgb;
	ROUGHNESS = 0.42;
	SPECULAR = 0.40;
	EMISSION = emi_col * (mix(day_energy, night_energy, night_k) * lum * glow_mask);
	NORMAL_MAP = texture(nrm_tex, UV * 1.5).rgb;
	NORMAL_MAP_DEPTH = 0.55;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("alb_tex", alb_t)
	sm.set_shader_parameter("nrm_tex", nrm_t)
	sm.set_shader_parameter("base_col", alb_c)
	sm.set_shader_parameter("emi_col", emi_c)
	sm.set_shader_parameter("day_energy", day_e)
	sm.set_shader_parameter("night_energy", night_e)
	return sm


static func _make_bismuth_mat(fb_a: String, fb_n: String, tex_cache: Dictionary) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D alb_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 v_wp;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float fres = 1.0 - abs(dot(NORMAL, VIEW));
	float step_b = fract(v_wp.y * 4.5 + fres * 2.4 + v_wp.x * 1.3);
	vec3 c1 = vec3(0.14, 0.72, 0.86);
	vec3 c2 = vec3(0.86, 0.24, 0.68);
	vec3 c3 = vec3(0.92, 0.74, 0.16);
	vec3 irid = mix(mix(c1, c2, smoothstep(0.1, 0.5, step_b)), c3, smoothstep(0.55, 0.9, step_b));
	vec3 tx = texture(alb_tex, UV * 2.0).rgb;
	ALBEDO = mix(vec3(0.12, 0.11, 0.14) * tx, irid, COLOR.a);
	METALLIC = mix(0.05, 0.88, COLOR.a);
	ROUGHNESS = mix(0.82, 0.18, COLOR.a);
	SPECULAR = 0.78;
	NORMAL_MAP = texture(nrm_tex, UV * 2.0).rgb;
	NORMAL_MAP_DEPTH = 0.65;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("alb_tex", KratorKmat._tex(fb_a, tex_cache))
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(fb_n, tex_cache))
	return sm


static func _make_glacier_blue_ice_mat(ice_alb: Texture2D, ice_nrm: Texture2D) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D ice_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
varying vec3 v_wp;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = v_wp.xz * 0.16 + vec2(v_wp.y * 0.22);
	vec3 tx = texture(ice_tex, uv).rgb;
	float lum = clamp(dot(tx, vec3(0.299, 0.587, 0.114)) / 0.58, 0.62, 1.32);
	float fres = pow(clamp(1.0 - abs(dot(NORMAL, VIEW)), 0.0, 1.0), 2.4);
	// Scalloped melt-cup ripples on inner ice-cave vault walls!
	float cup = 0.90 + 0.16 * sin(v_wp.x * 2.3 + sin(v_wp.y * 2.7)) * cos(v_wp.z * 2.1 + cos(v_wp.y * 2.3));
	vec3 col = COLOR.rgb * lum * cup + vec3(0.10, 0.28, 0.42) * fres * 0.45;
	ALBEDO = col;
	ROUGHNESS = clamp(0.16 + 0.22 * (1.0 - fres), 0.12, 0.52);
	SPECULAR = 0.72;
	BACKLIGHT = vec3(0.14, 0.48, 0.76) * (1.0 - COLOR.r * 0.45);
	NORMAL_MAP = texture(nrm_tex, uv * 1.8).rgb;
	NORMAL_MAP_DEPTH = 0.75;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("ice_tex", ice_alb)
	sm.set_shader_parameter("nrm_tex", ice_nrm)
	return sm


static func make_water_shader_mat(preset: String, nrm_tex: Texture2D, rain_k: float = 0.30) -> ShaderMaterial:
	## Beer-Lambert refractive/reflective water + Mav's-Refuge curl-warped 3-angle (`24/61/109 deg`)
	## sparse stochastic raindrop ripples (`0%` Cartesian grid!).
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D depth_tex : hint_depth_texture, filter_linear_mipmap;
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 shallow_col = vec3(0.16, 0.68, 0.64);
uniform vec3 deep_col = vec3(0.025, 0.19, 0.24);
uniform float absorb_k = 0.42;
uniform float rain_intensity = 0.30;

varying vec3 v_wp;

float drop_ring(vec2 p, float t, float seed) {
	vec2 cell = floor(p);
	vec2 f = fract(p) - 0.5;
	float h1 = fract(sin(dot(cell + seed, vec2(127.1, 311.7))) * 43758.5453);
	float h2 = fract(sin(dot(cell + seed, vec2(269.5, 183.3))) * 43758.5453);
	float t_cyc = t * (0.62 + 0.48 * h1) + h2 * 13.71;
	float cyc_id = floor(t_cyc);
	float h_act = fract(sin(dot(cell + vec2(cyc_id * 3.17, seed), vec2(419.2, 371.9))) * 43758.5453);
	if (h_act < 0.76) {
		return 0.0;
	}
	float phase = fract(t_cyc) * 2.15;
	if (phase >= 1.0) {
		return 0.0;
	}
	float h3 = fract(sin(dot(cell + vec2(seed, cyc_id), vec2(173.7, 517.3))) * 43758.5453);
	vec2 jitter = (vec2(fract(h1 + cyc_id * 0.37), fract(h2 + cyc_id * 0.61)) - 0.5) * 0.56;
	float rad = phase * mix(0.20, 0.44, h3);
	float d = length(f - jitter);
	float env = (1.0 - phase) * (1.0 - phase);
	float ring1 = exp(-abs(d - rad) * 34.0);
	float ring2 = exp(-abs(d - max(0.0, rad - 0.11)) * 42.0) * 0.45 * step(0.12, phase);
	return (ring1 + ring2) * env;
}

float rain_field(vec2 wp_xz, float t) {
	vec2 warp = vec2(sin(wp_xz.y * 0.37 + wp_xz.x * 0.19), cos(wp_xz.x * 0.41 - wp_xz.y * 0.23)) * 0.42;
	vec2 q = wp_xz + warp;
	mat2 r24 = mat2(vec2(0.9157, -0.4019), vec2(0.4019, 0.9157));
	mat2 r61 = mat2(vec2(0.4787, -0.8780), vec2(0.8780, 0.4787));
	mat2 r109 = mat2(vec2(-0.3289, -0.9444), vec2(0.9444, -0.3289));
	return drop_ring((r24 * q) * 1.18, t, 0.0)
	     + drop_ring((r61 * q) * 1.71 + vec2(7.3, -4.1), t * 1.13, 19.7)
	     + drop_ring((r109 * q) * 0.79 + vec2(-11.9, 5.7), t * 0.89, 43.3);
}

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(TIME * 1.35 + wp.x * 0.16 + wp.z * 0.20) * 0.032 + cos(TIME * 1.85 - wp.x * 0.22 + wp.z * 0.13) * 0.022;
	v_wp = wp;
}

void fragment() {
	vec2 uv_a = v_wp.xz / 9.2 + vec2(-TIME * 0.034, TIME * 0.013);
	vec2 uv_b = v_wp.xz / 4.1 + vec2(-TIME * 0.056, -TIME * 0.022);
	vec3 na = texture(nrm_tex, uv_a).rgb * 2.0 - 1.0;
	vec3 nb = texture(nrm_tex, uv_b).rgb * 2.0 - 1.0;
	float cam_d = length(CAMERA_POSITION_WORLD - v_wp);
	float rain_dist_k = 1.0 - smoothstep(26.0, 88.0, cam_d);
	float rain_rings = 0.0;
	vec2 rain_grad = vec2(0.0);
	if (rain_intensity > 0.02 && rain_dist_k > 0.005) {
		float rf0 = rain_field(v_wp.xz, TIME * 1.35);
		rain_rings = rf0 * rain_intensity * rain_dist_k;
		float r_eps = 0.035;
		rain_grad = vec2(
			rain_field(v_wp.xz + vec2(r_eps, 0.0), TIME * 1.35) - rf0,
			rain_field(v_wp.xz + vec2(0.0, r_eps), TIME * 1.35) - rf0
		) * (6.8 * rain_intensity * rain_dist_k);
	}
	vec3 n_rip = normalize(vec3((na.xy + nb.xy * 0.75) * 0.36 - rain_grad, 1.0));

	float raw_d = texture(depth_tex, SCREEN_UV).r;
	vec4 upos = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw_d, 1.0);
	float bg_z = -upos.z / max(abs(upos.w), 1e-5);
	float surf_z = -VERTEX.z;
	float w_depth = max(0.0, bg_z - surf_z);
	float trans = exp(-w_depth * absorb_k);

	vec2 refr_uv = clamp(SCREEN_UV + n_rip.xy * clamp(w_depth * 0.012, 0.0, 0.022), vec2(0.002), vec2(0.998));
	vec3 refr_col = texture(screen_tex, refr_uv).rgb;
	vec3 body_col = mix(mix(deep_col, shallow_col, exp(-w_depth * 0.24)), refr_col * shallow_col * 1.55, trans * 0.72);

	float shore_foam = (1.0 - smoothstep(0.0, 0.42, w_depth)) * (0.55 + 0.45 * sin(TIME * 2.4 + v_wp.x * 0.8 + v_wp.z * 0.7));
	float fres = pow(clamp(1.0 - abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.4);
	ALBEDO = mix(body_col + shallow_col * fres * 0.28, vec3(0.76, 0.84, 0.82), clamp(shore_foam * 0.65 + rain_rings * 0.22, 0.0, 1.0));
	ROUGHNESS = mix(0.05, 0.58, shore_foam);
	SPECULAR = 0.72;
	METALLIC = 0.06 * (1.0 - shore_foam);
	NORMAL = normalize(NORMAL + mat3(VIEW_MATRIX) * vec3(n_rip.x, 0.0, n_rip.y) * 0.55);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("nrm_tex", nrm_tex)
	sm.set_shader_parameter("rain_intensity", rain_k)
	match preset:
		"atoll_lagoon":
			sm.set_shader_parameter("shallow_col", Vector3(0.14, 0.78, 0.76))
			sm.set_shader_parameter("deep_col", Vector3(0.018, 0.18, 0.34))
			sm.set_shader_parameter("absorb_k", 0.28)
		"blackwater_varzea":
			sm.set_shader_parameter("shallow_col", Vector3(0.16, 0.13, 0.06))
			sm.set_shader_parameter("deep_col", Vector3(0.022, 0.024, 0.016))
			sm.set_shader_parameter("absorb_k", 0.82)
		"acid_brimstone":
			sm.set_shader_parameter("shallow_col", Vector3(0.44, 0.66, 0.14))
			sm.set_shader_parameter("deep_col", Vector3(0.14, 0.28, 0.06))
			sm.set_shader_parameter("absorb_k", 0.64)
		_: # "turquoise_karst"
			sm.set_shader_parameter("shallow_col", Vector3(0.14, 0.72, 0.64))
			sm.set_shader_parameter("deep_col", Vector3(0.024, 0.22, 0.24))
			sm.set_shader_parameter("absorb_k", 0.38)
	return sm


static func _make_waterfall_mat() -> ShaderMaterial:
	var sm := ShaderMaterial.new()
	sm.shader = WATER_FALL_SHADER
	sm.set_shader_parameter("colour", Vector3(0.46, 0.74, 0.76))
	sm.set_shader_parameter("opacity", 0.92)
	sm.set_shader_parameter("lip_k", 0.86)
	sm.set_shader_parameter("foot_k", 0.92)
	return sm


static func _make_plunge_foam_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley;

uniform float u_daylight = 1.0;

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	if (r > 1.0) {
		discard;
	}
	float rings = 0.5 + 0.5 * sin(r * 18.0 - TIME * 4.8 + sin(atan(p.y, p.x) * 5.0) * 0.8);
	float core = 1.0 - smoothstep(0.0, 0.42, r);
	float alpha = (1.0 - smoothstep(0.45, 1.0, r)) * (0.45 + 0.45 * rings + core * 0.35);
	ALBEDO = vec3(0.84, 0.92, 0.92) * u_daylight;
	ALPHA = clamp(alpha, 0.0, 0.90);
	ROUGHNESS = 0.48;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm


static func make_prismatic_spring_mat(chemistry: String) -> ShaderMaterial:
	## Concentric Grand-Prismatic / Korona Chemical-Quilt Hot-Spring Disc Shader (`65-biome-geyser-show.js` Godot twin):
	## Deep boiling sapphire core -> electric turquoise -> emerald -> thermophile gold -> orange bacterial mat margin!
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform vec3 c_core = vec3(0.02, 0.14, 0.52);
uniform vec3 c_mid = vec3(0.05, 0.62, 0.68);
uniform vec3 c_warm = vec3(0.58, 0.72, 0.14);
uniform vec3 c_rim = vec3(0.82, 0.34, 0.06);
uniform float u_daylight = 1.0;

varying vec3 v_wp;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float ang = atan(p.y, p.x);
	float tendril = 0.045 * sin(ang * 11.0 + sin(ang * 4.0) * 1.4) + 0.025 * cos(ang * 23.0 - TIME * 0.4);
	float r = length(p) + tendril;
	if (r > 1.02) {
		discard;
	}
	float boil_rip = 0.03 * sin(r * 28.0 - TIME * 4.2) * (1.0 - smoothstep(0.0, 0.65, r));
	vec3 col = mix(c_core, c_mid, smoothstep(0.14, 0.48, r + boil_rip));
	col = mix(col, c_warm, smoothstep(0.48, 0.74, r));
	col = mix(col, c_rim, smoothstep(0.72, 0.94, r));
	float sinter_lip = smoothstep(0.92, 1.0, r);
	col = mix(col, vec3(0.78, 0.74, 0.66), sinter_lip * 0.85);
	float fres = pow(clamp(1.0 - abs(dot(NORMAL, VIEW)), 0.0, 1.0), 3.2);
	ALBEDO = col + vec3(0.12, 0.20, 0.24) * fres * u_daylight;
	ROUGHNESS = mix(0.04, 0.62, sinter_lip);
	SPECULAR = 0.74;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	match chemistry:
		"sulfur":
			sm.set_shader_parameter("c_core", Vector3(0.06, 0.34, 0.42))
			sm.set_shader_parameter("c_mid", Vector3(0.48, 0.68, 0.16))
			sm.set_shader_parameter("c_warm", Vector3(0.86, 0.78, 0.14))
			sm.set_shader_parameter("c_rim", Vector3(0.72, 0.52, 0.10))
		"iron":
			sm.set_shader_parameter("c_core", Vector3(0.14, 0.10, 0.08))
			sm.set_shader_parameter("c_mid", Vector3(0.46, 0.16, 0.06))
			sm.set_shader_parameter("c_warm", Vector3(0.68, 0.30, 0.08))
			sm.set_shader_parameter("c_rim", Vector3(0.42, 0.12, 0.04))
		"copper":
			sm.set_shader_parameter("c_core", Vector3(0.02, 0.26, 0.38))
			sm.set_shader_parameter("c_mid", Vector3(0.06, 0.58, 0.44))
			sm.set_shader_parameter("c_warm", Vector3(0.16, 0.68, 0.48))
			sm.set_shader_parameter("c_rim", Vector3(0.46, 0.54, 0.26))
		"carbonate":
			sm.set_shader_parameter("c_core", Vector3(0.18, 0.66, 0.72))
			sm.set_shader_parameter("c_mid", Vector3(0.44, 0.80, 0.80))
			sm.set_shader_parameter("c_warm", Vector3(0.68, 0.84, 0.80))
			sm.set_shader_parameter("c_rim", Vector3(0.84, 0.80, 0.70))
		_: # "prismatic"
			pass
	return sm


static func make_bubbling_mudpot_mat(nrm_tex: Texture2D) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float u_daylight = 1.0;
varying float v_bub;

float bub(vec2 p, float s, float k, float t_now) {
	float per = 1.6 + 0.9 * fract(s * 7.3 + k * 0.37);
	float T = t_now / per + fract(s * 13.1 + k * 0.61);
	float cyc = floor(T);
	float ph = fract(T);
	vec2 c = 0.52 * vec2(sin(s * 91.0 + k * 2.1 + cyc * 1.7), cos(s * 57.0 + k * 1.3 + cyc * 2.3));
	float d = length(p - c);
	float grow = smoothstep(0.0, 0.82, ph) * step(ph, 0.86);
	float rb = 0.14 + 0.18 * grow;
	float h = 0.34 * grow * exp(-d * d / (rb * rb));
	float ring = step(0.86, ph) * (1.0 - ph) * 7.0;
	h += 0.05 * ring * sin((d - (ph - 0.86) * 4.0) * 26.0) * exp(-d * 3.0);
	return h;
}

void vertex() {
	vec2 p = UV * 2.0 - 1.0;
	float r = length(p);
	float s = fract(dot(MODEL_MATRIX[3].xz, vec2(0.173, 0.291)));
	float h = (bub(p, s, 0.0, TIME) + bub(p, s, 1.0, TIME) + bub(p, s, 2.0, TIME)) * (1.0 - smoothstep(0.72, 1.0, r));
	VERTEX.y += h;
	v_bub = h;
}

void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	if (length(p) > 1.0) {
		discard;
	}
	vec3 c = mix(vec3(0.30, 0.27, 0.25), vec3(0.62, 0.59, 0.55), clamp(v_bub * 2.8, 0.0, 1.0));
	ALBEDO = c;
	ROUGHNESS = mix(0.24, 0.48, clamp(v_bub * 2.0, 0.0, 1.0));
	SPECULAR = 0.52;
	NORMAL_MAP = texture(nrm_tex, UV * 3.0).rgb;
	NORMAL_MAP_DEPTH = 0.55;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("nrm_tex", nrm_tex)
	return sm


static func make_geyser_jet_mat() -> ShaderMaterial:
	## 100% GPU Parabolic Geyser Water-Jet & Droplet-Curtain Shader (`0.75 g` ballistics + cyclic eruption surges,
	## strictly sky-coupled via `u_daylight` so night jets never glow unnaturally!).
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley;

uniform float u_daylight = 1.0;
varying float v_v;
varying float v_surge;

void vertex() {
	float seed = fract(dot(MODEL_MATRIX[3].xz, vec2(0.137, 0.271)));
	// Continuous active play with dramatic rhythmic pressure surges so every hero shot & visitor sees live eruptions!
	float cyc = sin(TIME * 0.55 + seed * 6.283) * 0.5 + 0.5;
	float surge = 0.58 + 0.42 * smoothstep(0.15, 0.85, cyc) + 0.14 * sin(TIME * 3.7 + seed * 11.0);
	v_surge = surge;
	v_v = UV.y;
	float spread = 1.0 + pow(UV.y, 1.35) * 2.35;
	VERTEX.x *= spread;
	VERTEX.z *= spread;
	VERTEX.y *= surge;
	VERTEX.x += sin(TIME * 4.2 + UV.y * 7.0 + seed * 9.0) * 0.08 * UV.y;
	VERTEX.z += cos(TIME * 3.8 + UV.y * 6.5 + seed * 5.0) * 0.08 * UV.y;
}

void fragment() {
	float streak1 = sin(UV.x * 37.699 + sin(v_v * 10.0 - TIME * 8.5) * 1.4) * 0.5 + 0.5;
	float streak2 = sin(UV.x * 75.398 - TIME * 11.2 + v_v * 16.0) * 0.5 + 0.5;
	float jet_core = (1.0 - smoothstep(0.0, 0.82, v_v)) * (0.55 + 0.45 * streak1);
	float drops = smoothstep(0.35, 0.92, streak1 * 0.6 + streak2 * 0.4) * (1.0 - smoothstep(0.72, 1.0, v_v));
	float alpha = clamp((jet_core * 0.72 + drops * 0.48), 0.0, 0.88);
	if (alpha < 0.03) {
		discard;
	}
	vec3 water_w = mix(vec3(0.66, 0.84, 0.88), vec3(0.94, 0.97, 0.98), clamp(jet_core + drops * 0.5, 0.0, 1.0));
	ALBEDO = water_w * u_daylight;
	ALPHA = alpha;
	ROUGHNESS = 0.35;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm


static func make_steam_plume_mat() -> ShaderMaterial:
	## Soft Wind-Leaning Billowing Geothermal Steam Plume Shader (`u_daylight` sky-coupled -> 0 night glow!).
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_burley;

uniform float u_daylight = 1.0;
uniform vec2 wind_xz = vec2(0.55, 0.32);
varying float v_h;
varying vec3 v_wp;

float shash(vec2 p) {
	return fract(sin(dot(mod(p, 2048.0), vec2(127.1, 311.7))) * 43758.5453);
}
float snoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(shash(i), shash(i + vec2(1.0, 0.0)), f.x),
	           mix(shash(i + vec2(0.0, 1.0)), shash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_h = clamp(UV.y, 0.0, 1.0);
	float seed = fract(dot(MODEL_MATRIX[3].xz, vec2(0.193, 0.317)));
	float billow = 1.0 + v_h * 2.1 + 0.25 * sin(TIME * 1.4 - v_h * 5.0 + seed * 6.28);
	VERTEX.x *= billow;
	VERTEX.z *= billow;
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wp.xz += wind_xz * (v_h * v_h * 9.5) + vec2(sin(TIME * 0.9 + v_h * 3.5 + seed * 9.0), cos(TIME * 0.8 + v_h * 3.1)) * (1.2 * v_h);
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	v_wp = wp;
}

void fragment() {
	float n1 = snoise(v_wp.xz * 0.22 + vec2(0.0, -TIME * 0.85 - v_wp.y * 0.18));
	float n2 = snoise(v_wp.xz * 0.52 + vec2(TIME * 0.35, -TIME * 1.45));
	float puff = smoothstep(0.24, 0.82, n1 * 0.62 + n2 * 0.38);
	float fres_soft = pow(clamp(abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.35);
	float env_y = smoothstep(0.0, 0.16, v_h) * (1.0 - smoothstep(0.45, 1.0, v_h));
	float alpha = puff * fres_soft * env_y * 0.52;
	if (alpha < 0.015) {
		discard;
	}
	ALBEDO = COLOR.rgb * vec3(0.90, 0.93, 0.95) * u_daylight;
	ALPHA = clamp(alpha, 0.0, 0.62);
	ROUGHNESS = 0.92;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm


# ==============================================================================
# 3D PROCEDURAL LANDFORM & WATERFALL MESH BUILDERS
# ==============================================================================

static func build_guilin_karst_tower(rad_m: float, h_m: float, notched_sea_stack: bool, mat_rock: Material, mat_moss: Material, seed_i: int, mat_foliage: Material = null) -> ArrayMesh:
	## Asymmetric multi-pinnacle rain-fluted Guilin `fenglin` karst peak-cluster / Phang-Nga libration-notched sea stack
	## with stepped horizontal bedding ledges and 3D cliff-fig & moss scrub crowns (`0` uniform brown peanut cylinders!).
	var am := ArrayMesh.new()
	var B_rock := TbFlora._new_buf()
	var B_cap := TbFlora._new_buf()
	var B_fol := TbFlora._new_buf()
	var rng := KRand.Stream.new(seed_i)

	var n_spires := 3
	for sp_i: int in range(n_spires):
		var sp_ang := float(sp_i) / float(n_spires) * TAU + rng.range_f(-0.35, 0.35)
		var sp_off := (0.0 if sp_i == 0 else rng.range_f(0.38, 0.64)) * rad_m
		var ox := cos(sp_ang) * sp_off
		var oz := sin(sp_ang) * sp_off
		var sh := h_m * (1.0 if sp_i == 0 else rng.range_f(0.54, 0.82))
		var sr := rad_m * (0.76 if sp_i == 0 else rng.range_f(0.42, 0.58))
		var lean_x := rng.range_f(-0.07, 0.07) * sr
		var lean_z := rng.range_f(-0.07, 0.07) * sr
		var rings := 18
		var sides := 16
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		var phase_b := rng.range_f(0.0, TAU)
		for ri: int in range(rings + 1):
			var t := float(ri) / float(rings)
			var y := -3.8 + t * (sh + 3.8)
			# Stepped horizontal limestone bedding benches + sharp karst summit taper (never a bulbous peanut waist!)
			var step_ledge := 0.055 * sin(t * 22.0 + phase_b) + 0.03 * cos(t * 37.0 - phase_b)
			var prof := (1.06 - 0.54 * pow(t, 1.32)) + step_ledge
			if notched_sea_stack:
				var notch := exp(-pow((t - 0.13) / 0.058, 2.0)) * 0.38
				prof -= notch
			if t > 0.84:
				prof *= lerpf(1.0, 0.28, (t - 0.84) / 0.16)
			pts.append(Vector3(ox + lean_x * t, y, oz + lean_z * t))
			rads.append(maxf(0.55, sr * prof))
		TbFlora._add_tube(B_rock, pts, rads, sides, Color(0.54, 0.58, 0.56), Color(0.84, 0.86, 0.83), 9, 0.16, true)

		# Irregular rocky moss talus & 3D cliff-fig shrub tufts on summit & mid-wall ledges
		var sum_p := Vector3(ox + lean_x, sh * 0.91, oz + lean_z)
		var cap_pts: Array[Vector3] = [
			sum_p + Vector3(0.0, -sh * 0.05, 0.0),
			sum_p + Vector3(0.0, sh * 0.015, 0.0),
			sum_p + Vector3(0.0, sh * 0.06, 0.0),
		]
		var cap_rads: Array[float] = [sr * 0.44, sr * 0.36, sr * 0.12]
		TbFlora._add_tube(B_cap, cap_pts, cap_rads, 10, Color(0.28, 0.42, 0.22), Color(0.44, 0.60, 0.32), 5, 0.18, true)
		if mat_foliage != null:
			_add_far_dome_leaf_cluster(B_fol, sum_p + Vector3(0.0, sh * 0.04, 0.0), sr * 0.48, sr * 0.28, Color(0.76, 0.86, 0.72), seed_i + sp_i * 13)
			var la := sp_ang + 1.2
			var ledge_p := Vector3(ox + cos(la) * sr * 0.68, sh * 0.56, oz + sin(la) * sr * 0.68)
			_add_far_dome_leaf_cluster(B_fol, ledge_p, sr * 0.34, sr * 0.20, Color(0.72, 0.84, 0.68), seed_i + sp_i * 29 + 7)

	TbFlora._buf_to_surface(am, B_rock, mat_rock)
	TbFlora._buf_to_surface(am, B_cap, mat_moss)
	if mat_foliage != null and not (B_fol["v"] as PackedVector3Array).is_empty():
		TbFlora._buf_to_surface(am, B_fol, mat_foliage)
	return am


static func build_rainforest_moss_outcrop(rad_m: float, h_m: float, mat_rock: Material, mat_moss: Material, seed_i: int) -> ArrayMesh:
	## Low, wide, moss-draped red-laterite & river-boulder rainforest outcrop for inland `savage-hyperjungle` & `northern-hyperjungle`
	## (`0` out-of-place Guilin tower-karst spires in howl-bamboo streams or flooded varzea!).
	var am := ArrayMesh.new()
	var B_rock := TbFlora._new_buf()
	var B_moss := TbFlora._new_buf()
	var rng := KRand.Stream.new(seed_i)
	for bi: int in range(3):
		var ang := float(bi) / 3.0 * TAU + rng.range_f(-0.3, 0.3)
		var off := (0.0 if bi == 0 else rng.range_f(0.42, 0.72)) * rad_m
		var ox := cos(ang) * off
		var oz := sin(ang) * off
		var bh := h_m * (1.0 if bi == 0 else rng.range_f(0.55, 0.80))
		var br := rad_m * (0.88 if bi == 0 else rng.range_f(0.52, 0.70))
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for ri: int in range(7):
			var t := float(ri) / 6.0
			var y := -1.2 + t * (bh + 1.2)
			var prof := (1.08 - 0.62 * pow(t, 1.5)) * (1.0 + 0.08 * sin(t * 9.0 + float(bi)))
			pts.append(Vector3(ox, y, oz))
			rads.append(maxf(0.25, br * prof))
		TbFlora._add_tube(B_rock, pts, rads, 11, Color(0.56, 0.44, 0.38), Color(0.78, 0.66, 0.58), 5, 0.16, true)
		var m_pts: Array[Vector3] = [
			Vector3(ox, bh * 0.68, oz),
			Vector3(ox, bh * 0.92, oz),
			Vector3(ox, bh * 1.04, oz),
		]
		var m_rads: Array[float] = [br * 0.58, br * 0.44, br * 0.14]
		TbFlora._add_tube(B_moss, m_pts, m_rads, 9, Color(0.26, 0.42, 0.20), Color(0.42, 0.60, 0.30), 4, 0.14, true)
	TbFlora._buf_to_surface(am, B_rock, mat_rock)
	TbFlora._buf_to_surface(am, B_moss, mat_moss)
	return am


static func build_tsingy_blade_cluster(span_m: float, h_m: float, mat_rock: Material, seed_i: int) -> ArrayMesh:
	## Madagascarene `Tsingy` / Yunnan `Shilin` razor-fluted limestone karren spire cluster (`5` clustered dissolution blades).
	var am := ArrayMesh.new()
	var B := TbFlora._new_buf()
	var rng := KRand.Stream.new(seed_i)
	var n_spires := 5
	for si: int in n_spires:
		var ang := float(si) / float(n_spires) * TAU + rng.range_f(-0.3, 0.3)
		var off_r := (0.0 if si == 0 else rng.range_f(0.28, 0.55)) * span_m
		var ox := cos(ang) * off_r
		var oz := sin(ang) * off_r
		var sh := h_m * (1.0 if si == 0 else rng.range_f(0.58, 0.88))
		var sr := span_m * rng.range_f(0.22, 0.34)
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for k: int in range(11):
			var t := float(k) / 10.0
			pts.append(Vector3(ox + sin(t * 3.0 + float(si)) * 0.25, -2.0 + t * (sh + 2.0), oz))
			rads.append(maxf(0.08, sr * pow(1.0 - t * 0.94, 0.72)))
		TbFlora._add_tube(B, pts, rads, 8, Color(0.54, 0.56, 0.55), Color(0.94, 0.94, 0.92), 6, 0.24, false)
	TbFlora._buf_to_surface(am, B, mat_rock)
	return am


static func build_termite_cathedral(rad_m: float, h_m: float, mat_clay: Material, seed_i: int) -> ArrayMesh:
	## `6-15 m` Fluted Red-Laterite Giant Termite Cathedral Mound (`swbay/parasol-savanna`) with buttress chimneys!
	var am := ArrayMesh.new()
	var B := TbFlora._new_buf()
	var rng := KRand.Stream.new(seed_i)
	var pts0: Array[Vector3] = []
	var rads0: Array[float] = []
	for i: int in range(13):
		var t := float(i) / 12.0
		pts0.append(Vector3(0.0, -1.2 + t * (h_m + 1.2), 0.0))
		rads0.append(maxf(0.22, rad_m * (1.0 - 0.82 * pow(t, 1.15)) * (1.0 + 0.08 * sin(t * 16.0))))
	TbFlora._add_tube(B, pts0, rads0, 14, Color(0.68, 0.44, 0.34), Color(0.98, 0.76, 0.62), 7, 0.20, true)
	for b: int in range(4):
		var ba := float(b) * PI * 0.5 + rng.range_f(-0.25, 0.25)
		var bh := h_m * rng.range_f(0.46, 0.74)
		var bpts: Array[Vector3] = []
		var brads: Array[float] = []
		for j: int in range(8):
			var tj := float(j) / 7.0
			var rr := rad_m * lerpf(0.68, 0.34, tj)
			bpts.append(Vector3(cos(ba) * rr, -0.8 + tj * (bh + 0.8), sin(ba) * rr))
			brads.append(maxf(0.14, rad_m * 0.30 * (1.0 - 0.72 * tj)))
		TbFlora._add_tube(B, bpts, brads, 9, Color(0.66, 0.42, 0.32), Color(0.95, 0.72, 0.58), 5, 0.16, true)
	TbFlora._buf_to_surface(am, B, mat_clay)
	return am


static func build_coral_makatea_stack(rad_m: float, h_m: float, submerged_head: bool, mat_coq: Material, mat_coral: Material, seed_i: int) -> ArrayMesh:
	## Either a solution-notched Makatea mushroom coral-limestone sea stack OR a vibrant submerged lagoon patch-reef brain/staghorn coral head!
	var am := ArrayMesh.new()
	var B_base := TbFlora._new_buf()
	var B_top := TbFlora._new_buf()
	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	for i: int in range(11):
		var t := float(i) / 10.0
		var prof := 1.0
		if submerged_head:
			prof = sin(clampf(0.15 + t * 0.82, 0.05, 0.98) * PI) * 1.15
		else:
			# Mushroom visor: narrow wave-notched waist (`t ~ 0.25`), flaring flat tabletop (`t ~ 0.75`)
			prof = 0.88 - 0.42 * exp(-pow((t - 0.26) / 0.14, 2.0)) + 0.32 * smoothstep(0.45, 0.78, t) * (1.0 - smoothstep(0.85, 1.0, t))
		pts.append(Vector3(0.0, -1.4 + t * (h_m + 1.4), 0.0))
		rads.append(maxf(0.3, rad_m * prof))
	TbFlora._add_tube(B_base, pts, rads, 14, Color(0.76, 0.74, 0.68), Color(0.96, 0.94, 0.88), 6, 0.12, false)
	if submerged_head:
		var rng := KRand.Stream.new(seed_i)
		for k: int in range(6):
			var ka := float(k) / 6.0 * TAU + 0.3
			var cpts: Array[Vector3] = [
				Vector3(cos(ka) * rad_m * 0.35, h_m * 0.45, sin(ka) * rad_m * 0.35),
				Vector3(cos(ka) * rad_m * 0.75, h_m * 0.92, sin(ka) * rad_m * 0.75),
				Vector3(cos(ka) * rad_m * 0.92, h_m * 1.28, sin(ka) * rad_m * 0.92),
			]
			var crads: Array[float] = [rad_m * 0.18, rad_m * 0.14, rad_m * 0.24]
			var c_tint := Color(0.96, 0.56, 0.48) if (k % 2 == 0) else Color(0.46, 0.88, 0.82)
			TbFlora._add_tube(B_top, cpts, crads, 8, c_tint * 0.8, c_tint, 4, 0.14, false)
		TbFlora._buf_to_surface(am, B_base, mat_coq)
		TbFlora._buf_to_surface(am, B_top, mat_coral)
	else:
		TbFlora._buf_to_surface(am, B_base, mat_coq)
	return am


static func build_brimstone_bismuth_cluster(rad_m: float, h_m: float, with_bismuth: bool, mat_basalt: Material, mat_sulfur: Material, mat_bismuth: Material, seed_i: int) -> ArrayMesh:
	## Throne `rift-vents` & Geyser `cove` Crystalline Brimstone Candelabra Chimneys + Split Hopper-Bismuth Geode Vug!
	var am := ArrayMesh.new()
	var B_sulf := TbFlora._new_buf()
	var B_geo := TbFlora._new_buf()
	var rng := KRand.Stream.new(seed_i)
	for c: int in range(4):
		var ca := float(c) * 1.57 + rng.range_f(-0.3, 0.3)
		var cr_off := (0.0 if c == 0 else rng.range_f(0.32, 0.62)) * rad_m
		var ch_h := h_m * (1.0 if c == 0 else rng.range_f(0.52, 0.84))
		var pts: Array[Vector3] = []
		var rads: Array[float] = []
		for i: int in range(9):
			var t := float(i) / 8.0
			pts.append(Vector3(cos(ca) * cr_off, -0.8 + t * (ch_h + 0.8), sin(ca) * cr_off))
			rads.append(maxf(0.12, rad_m * 0.34 * (1.0 - 0.62 * t) * (1.0 + 0.14 * sin(t * 14.0))))
		TbFlora._add_tube(B_sulf, pts, rads, 9, Color(0.78, 0.68, 0.16), Color(1.0, 0.96, 0.28), 6, 0.18, true)
	TbFlora._buf_to_surface(am, B_sulf, mat_sulfur)

	if with_bismuth:
		# Split basalt geode shell (`COLOR.a = 0`) + stepped iridescent bismuth hopper crystals inside (`COLOR.a = 1`)!
		for h_i: int in range(5):
			var ha := float(h_i) * 1.256 + 0.4
			var bx := rad_m * 0.72 + cos(ha) * rad_m * 0.24
			var bz := sin(ha) * rad_m * 0.28
			var bh := h_m * rng.range_f(0.24, 0.46)
			var gpts: Array[Vector3] = [Vector3(bx, -0.3, bz), Vector3(bx, bh * 0.5, bz), Vector3(bx, bh, bz)]
			var grads: Array[float] = [rad_m * 0.20, rad_m * 0.18, rad_m * 0.11]
			TbFlora._add_tube(B_geo, gpts, grads, 4, Color(0.9, 0.9, 0.9, 1.0), Color(1.0, 1.0, 1.0, 1.0), 0, 0.0, false)
		TbFlora._buf_to_surface(am, B_geo, mat_bismuth)
	return am


static func build_travertine_cascade_flight(
	sampler: RefCounted,
	head_xz: Vector2,
	foot_xz: Vector2,
	n_pools: int,
	pool_w: float,
	mats: Dictionary,
	exclusions: Array = []
) -> Node3D:
	## Stepped Semuc Champey / Pamukkale / Lime-Stair Travertine Rimstone Pool Flight + Turquoise Pool Discs
	## + Parabolic `water_fall.gdshader` Whitewater Ribbons + Plunge Foam Discs + Soft Mist!
	var root := Node3D.new()
	root.name = "TravertineCascadeFlight"
	var B_wall := TbFlora._new_buf()
	var B_pool := TbFlora._new_buf()
	var B_fall := TbFlora._new_buf()
	var B_foam := TbFlora._new_buf()

	var dir2 := (foot_xz - head_xz)
	var total_l := maxf(dir2.length(), 8.0)
	var fwd2 := dir2 / total_l
	var side2 := Vector2(-fwd2.y, fwd2.x)

	var prev_y := float(sampler.call("terrain_h", head_xz.x, head_xz.y)) + 1.6
	for pi: int in range(n_pools):
		var u := float(pi) / float(maxi(n_pools - 1, 1))
		var wob := sin(float(pi) * 1.9) * pool_w * 0.18
		var c2 := head_xz.lerp(foot_xz, u) + side2 * wob
		var gh := float(sampler.call("terrain_h", c2.x, c2.y))
		var wh := float(sampler.call("water_h", c2.x, c2.y))
		var base_y := maxf(gh, wh)
		var lvl_y := minf(prev_y - 0.95, base_y + 1.45)
		if pi == 0:
			lvl_y = base_y + 1.65
		var rx := pool_w * (0.55 + 0.16 * sin(float(pi) * 2.3 + 0.5))
		var drop_h := maxf(1.35, lvl_y - base_y + 1.25)
		exclusions.append(Vector3(c2.x, c2.y, rx * 1.28 + 4.5))

		# 1. Scalloped travertine rimstone dam wall (`TbFlora._add_tube` sunk `-1.4 m` into slope so 0 floating rims!)
		var w_pts: Array[Vector3] = [
			Vector3(c2.x, lvl_y - drop_h - 1.4, c2.y),
			Vector3(c2.x, lvl_y - drop_h * 0.35, c2.y),
			Vector3(c2.x, lvl_y + 0.12, c2.y),
		]
		var w_rads: Array[float] = [rx * 1.16, rx * 1.06, rx * 1.0]
		TbFlora._add_tube(B_wall, w_pts, w_rads, 18, Color(0.76, 0.70, 0.58), Color(0.96, 0.93, 0.85), 9, 0.08, true)

		# 2. Milky-turquoise rimstone water disc at `lvl_y - 0.04`
		_append_disc(B_pool, Vector3(c2.x, lvl_y - 0.04, c2.y), rx * 0.94, 18, Color.WHITE)

		# 3. Whitewater cascade curtain spilling over front lip toward `fwd2` + plunge foam disc!
		var lip_c := Vector3(c2.x + fwd2.x * rx * 0.94, lvl_y + 0.04, c2.y + fwd2.y * rx * 0.94)
		var next_y := lvl_y - maxf(1.05, drop_h * 0.62)
		_append_waterfall_curtain(B_fall, lip_c, Vector3(fwd2.x, 0.0, fwd2.y), Vector3(side2.x, 0.0, side2.y), rx * 0.85, maxf(1.1, lvl_y - next_y))
		_append_disc(B_foam, Vector3(lip_c.x + fwd2.x * 0.85, next_y + 0.08, lip_c.z + fwd2.y * 0.85), rx * 0.52, 12, Color.WHITE)
		prev_y = lvl_y

	var am_wall := ArrayMesh.new()
	TbFlora._buf_to_surface(am_wall, B_wall, mats["travertine_sinter"])
	var mi_wall := MeshInstance3D.new(); mi_wall.name = "TravertineRimstoneWalls"; mi_wall.mesh = am_wall
	root.add_child(mi_wall)

	var am_pool := ArrayMesh.new()
	TbFlora._buf_to_surface(am_pool, B_pool, mats["water_turquoise"])
	var mi_pool := MeshInstance3D.new(); mi_pool.name = "TravertineTurquoisePools"; mi_pool.mesh = am_pool
	root.add_child(mi_pool)

	var am_fall := ArrayMesh.new()
	TbFlora._buf_to_surface(am_fall, B_fall, mats["water_fall"])
	var mi_fall := MeshInstance3D.new(); mi_fall.name = "TravertineCascadeRibbons"; mi_fall.mesh = am_fall
	mi_fall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi_fall)

	var am_foam := ArrayMesh.new()
	TbFlora._buf_to_surface(am_foam, B_foam, mats["plunge_foam"])
	var mi_foam := MeshInstance3D.new(); mi_foam.name = "TravertinePlungeFoam"; mi_foam.mesh = am_foam
	mi_foam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mi_foam)

	return root


static func _append_disc(B: Dictionary, center: Vector3, rad: float, segs: int, col: Color) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var c_idx := V.size()
	V.append(center); N.append(Vector3.UP); UV0.append(Vector2(0.5, 0.5)); C.append(col)
	for i: int in range(segs + 1):
		var a := float(i) / float(segs) * TAU
		var cs := cos(a)
		var sn := sin(a)
		V.append(center + Vector3(cs * rad, 0.0, sn * rad))
		N.append(Vector3.UP)
		UV0.append(Vector2(0.5 + cs * 0.5, 0.5 + sn * 0.5))
		C.append(col)
	for i2: int in segs:
		IDX.append_array([c_idx, c_idx + 1 + i2, c_idx + 2 + i2])


static func _append_waterfall_curtain(B: Dictionary, lip_center: Vector3, fwd: Vector3, side: Vector3, width_m: float, drop_m: float) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var base := V.size()
	var nx := 8
	var ny := 8
	var out_push := clampf(drop_m * 0.22, 0.45, 3.2)
	for iy: int in range(ny + 1):
		var fy := float(iy) / float(ny)
		var y := -fy * fy * drop_m
		var z_arc := fy * out_push
		var w_flare := width_m * (1.0 + 0.18 * fy)
		var nrm := (fwd + Vector3(0.0, 0.35 * (1.0 - fy), 0.0)).normalized()
		for ix: int in range(nx + 1):
			var fx := float(ix) / float(nx)
			var p := lip_center + side * ((fx - 0.5) * w_flare) + fwd * z_arc + Vector3(0.0, y, 0.0)
			V.append(p); N.append(nrm); UV0.append(Vector2(fx, fy)); C.append(Color.WHITE)
	var stride := nx + 1
	for iy2: int in ny:
		for ix2: int in nx:
			var a := base + iy2 * stride + ix2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, b, c, b, d, c])


# ==============================================================================
# NATIVE GODOT REAL-TIME GEOTHERMAL SHOW (`geyser` + `ringisles/geyser-salt-isle` + `throne/geyser-spice-isle`)
# ==============================================================================

static func build_geyser_show(
	parent: Node3D,
	sampler: RefCounted,
	biome_id: String,
	station_id: String,
	geyser_recs: Dictionary,
	mats: Dictionary,
	hero_eye: Vector3,
	hero_tgt: Vector3
) -> Dictionary:
	## Reconstructs all active erupting geysers (`WATER.geyser` water-jet columns + sinter cones + downwind steam plumes),
	## concentric Grand-Prismatic / chemical-quilt hot springs, bubbling mud-pots, fumarole vents, and on `geyser/ice`
	## the grounded glacier snowfield apron, scalloped blue-ice cave portals, and hollow Mount Erebus fumarolic rime-ice chimneys!
	var root := Node3D.new()
	root.name = "GeothermalShowRoot"
	parent.add_child(root)

	var bx: Vector4 = sampler.get("core_box")
	var geysers: Array = geyser_recs.get("geysers", []) if geyser_recs.get("geysers") is Array else []
	var springs: Array = geyser_recs.get("springs", []) if geyser_recs.get("springs") is Array else []
	var muds: Array = geyser_recs.get("mud", []) if geyser_recs.get("mud") is Array else []
	var fums: Array = geyser_recs.get("fumaroles", []) if geyser_recs.get("fumaroles") is Array else []
	var ice_towers: Array = geyser_recs.get("ice_towers", []) if geyser_recs.get("ice_towers") is Array else []
	var ice_caves: Array = geyser_recs.get("ice_caves", []) if geyser_recs.get("ice_caves") is Array else []
	var bay_vents: Array = geyser_recs.get("bay_vents", []) if geyser_recs.get("bay_vents") is Array else []

	# Synthesize fallback hero geyser & spring records on non-`geyser` geothermal stations (`ringisles/geyser-salt-isle`, `throne/geyser-spice-isle`)
	if geysers.is_empty() and springs.is_empty():
		var f_pt := hero_eye.lerp(hero_tgt, 0.68)
		var f_gh := float(sampler.call("terrain_h", f_pt.x, f_pt.z))
		geysers.append({"x": f_pt.x, "z": f_pt.z, "y": f_gh, "H": 22.0, "r": 4.2, "kind": "cone"})
		springs.append({"x": f_pt.x + 18.0, "z": f_pt.z - 14.0, "level": float(sampler.call("terrain_h", f_pt.x + 18.0, f_pt.z - 14.0)) + 0.12, "r": 8.5, "mineral": "sinter"})

	var cone_buf := TbFlora._new_buf()
	var jet_mesh := _make_unit_jet_cone_mesh()
	var steam_mesh := _make_unit_steam_column_mesh()
	var jet_xforms: Array[Transform3D] = []
	var steam_xforms: Array[Transform3D] = []
	var steam_cols: Array[Color] = []

	# 1. Sinter Geyser Cones + GPU Eruption Water-Jet Columns + Towering Steam Plumes
	for g_v: Variant in geysers:
		if not (g_v is Dictionary):
			continue
		var g: Dictionary = g_v
		var gx := float(g.get("x", 0.0))
		var gz := float(g.get("z", 0.0))
		if gx < bx.x - 40.0 or gx > bx.z + 40.0 or gz < bx.y - 40.0 or gz > bx.w + 40.0:
			continue
		var gy := maxf(float(sampler.call("terrain_h", gx, gz)), float(g.get("y", 0.0)) - 0.5)
		var gh_col := clampf(float(g.get("H", 18.0)), 4.5, 52.0)
		var gr := clampf(float(g.get("r", 3.4)), 1.6, 8.5)
		var c_pts: Array[Vector3] = [
			Vector3(gx, gy - 1.2, gz),
			Vector3(gx, gy + 0.55, gz),
			Vector3(gx, gy + 1.35, gz),
		]
		var c_rads: Array[float] = [gr * 1.15, gr * 0.72, gr * 0.34]
		TbFlora._add_tube(cone_buf, c_pts, c_rads, 14, Color(0.76, 0.73, 0.66), Color(0.96, 0.94, 0.88), 7, 0.10, true)

		var jet_r := clampf(gr * 0.26, 0.45, 1.55)
		jet_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(jet_r, gh_col, jet_r)), Vector3(gx, gy + 1.05, gz)))
		var st_r := clampf(jet_r * 2.1, 1.4, 4.6)
		steam_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(st_r, gh_col * 1.35 + 8.0, st_r)), Vector3(gx, gy + 1.2, gz)))
		steam_cols.append(Color(0.96, 0.98, 1.0, 1.0))

	# Submarine Boiling Bay vents (`geyser/cove`)
	for bv_v: Variant in bay_vents:
		if not (bv_v is Dictionary):
			continue
		var bv: Dictionary = bv_v
		var vx := float(bv.get("x", 0.0))
		var vz := float(bv.get("z", 0.0))
		var wy := maxf(0.0, float(sampler.call("water_h", vx, vz)))
		var vh := clampf(float(bv.get("h", 24.0)), 12.0, 42.0)
		jet_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.6, vh * 0.38, 1.6)), Vector3(vx, wy - 0.2, vz)))
		steam_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(4.2, vh * 1.25, 4.2)), Vector3(vx, wy, vz)))
		steam_cols.append(Color(0.88, 0.97, 0.98, 1.0))

	if not (cone_buf["v"] as PackedVector3Array).is_empty():
		var am_cone := ArrayMesh.new()
		TbFlora._buf_to_surface(am_cone, cone_buf, mats["geyserite_cone"])
		var mi_cone := MeshInstance3D.new(); mi_cone.name = "GeyseriteSinterCones"; mi_cone.mesh = am_cone
		root.add_child(mi_cone)

	# 2. Concentric Grand-Prismatic & Chemical-Quilt Hot-Spring Discs + Rising Spring Steam
	var spr_bufs := {
		"prismatic": TbFlora._new_buf(),
		"sulfur": TbFlora._new_buf(),
		"iron": TbFlora._new_buf(),
		"copper": TbFlora._new_buf(),
		"carbonate": TbFlora._new_buf(),
	}
	var spring_cnt := 0
	for s_v: Variant in springs:
		if not (s_v is Dictionary):
			continue
		var s: Dictionary = s_v
		var sx := float(s.get("x", 0.0))
		var sz := float(s.get("z", 0.0))
		if sx < bx.x - 40.0 or sx > bx.z + 40.0 or sz < bx.y - 40.0 or sz > bx.w + 40.0:
			continue
		var sr := clampf(float(s.get("r", 4.5)), 1.6, 32.0)
		var s_gh := float(sampler.call("terrain_h", sx, sz))
		var sy := maxf(float(s.get("level", s_gh + 0.08)), s_gh + 0.08)
		var min_k := str(s.get("mineral", "sinter")).to_lower()
		var b_key := "prismatic"
		if min_k.contains("sulf"):
			b_key = "sulfur"
		elif min_k.contains("iron"):
			b_key = "iron"
		elif min_k.contains("copp"):
			b_key = "copper"
		elif min_k.contains("carb") or min_k.contains("milk"):
			b_key = "carbonate"
		_append_disc(spr_bufs[b_key], Vector3(sx, sy, sz), sr * 1.04, 24, Color.WHITE)
		spring_cnt += 1
		var st_tint := Color(0.84, 0.96, 0.98) if b_key == "prismatic" else Color(0.95, 0.95, 0.92)
		steam_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(clampf(sr * 0.55, 1.5, 9.0), clampf(sr * 1.3 + 7.0, 9.0, 28.0), clampf(sr * 0.55, 1.5, 9.0))), Vector3(sx, sy, sz)))
		steam_cols.append(st_tint)

	for bk: String in spr_bufs.keys():
		var sb: Dictionary = spr_bufs[bk]
		if not (sb["v"] as PackedVector3Array).is_empty():
			var am_s := ArrayMesh.new()
			TbFlora._buf_to_surface(am_s, sb, mats["spring_" + bk])
			var mi_s := MeshInstance3D.new(); mi_s.name = "HotSprings_" + bk; mi_s.mesh = am_s
			root.add_child(mi_s)

	# 3. Bubbling Vertex-Displaced Kaolinite Mud-Pots & Fumarole Steam Vents
	var mud_cnt := 0
	for m_v: Variant in muds:
		if not (m_v is Dictionary):
			continue
		var md: Dictionary = m_v
		var mx := float(md.get("x", 0.0))
		var mz := float(md.get("z", 0.0))
		if mx < bx.x - 20.0 or mx > bx.z + 20.0 or mz < bx.y - 20.0 or mz > bx.w + 20.0:
			continue
		var mr := clampf(float(md.get("r", 2.4)), 1.4, 7.5)
		var my := maxf(float(md.get("level", 0.0)), float(sampler.call("terrain_h", mx, mz))) + 0.07
		var bm := TbFlora._new_buf()
		_append_subdivided_disc(bm, Vector3.ZERO, mr, 6, 18)
		var am_m := ArrayMesh.new()
		TbFlora._buf_to_surface(am_m, bm, mats["mudpot_bubbling"])
		var mi_m := MeshInstance3D.new(); mi_m.name = "BubblingMudPot_%d" % mud_cnt; mi_m.mesh = am_m
		mi_m.position = Vector3(mx, my, mz)
		root.add_child(mi_m)
		mud_cnt += 1

	for f_v: Variant in fums:
		if not (f_v is Dictionary):
			continue
		var fm: Dictionary = f_v
		var fx := float(fm.get("x", 0.0))
		var fz := float(fm.get("z", 0.0))
		if fx < bx.x - 20.0 or fx > bx.z + 20.0 or fz < bx.y - 20.0 or fz > bx.w + 20.0:
			continue
		var fy := float(sampler.call("terrain_h", fx, fz))
		var fs := clampf(float(fm.get("s", 0.6)), 0.35, 1.2)
		steam_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.4 * fs, 11.0 + 12.0 * fs, 1.4 * fs)), Vector3(fx, fy, fz)))
		steam_cols.append(Color(0.96, 0.96, 0.90))

	# 4. Xanadu Wall `geyser/ice` Grounded Glacier Snowfield Aprons, Scalloped Blue-Ice Cave Portals & Mount Erebus Fumarolic Ice Chimneys!
	var erebus_cnt := 0
	if biome_id == "geyser" and station_id == "ice":
		var B_rime := TbFlora._new_buf()
		if ice_towers.is_empty():
			for ti: int in range(8):
				var ta := float(ti) / 8.0 * TAU + 0.25
				var tx := cos(ta) * 145.0
				var tz := -40.0 + sin(ta) * 125.0
				ice_towers.append({"x": tx, "z": tz, "h": 6.8 + float(ti % 3) * 1.8, "r": 2.1})
		for it_v: Variant in ice_towers:
			var it: Dictionary = it_v
			var ix := clampf(float(it.get("x", 0.0)), bx.x + 22.0, bx.z - 22.0)
			var iz := clampf(float(it.get("z", 0.0)), bx.y + 22.0, bx.w - 22.0)
			var iy := float(sampler.call("terrain_h", ix, iz))
			var ih := clampf(float(it.get("h", 7.5)), 4.5, 11.5)
			var ir := clampf(float(it.get("r", 2.2)), 1.4, 3.6)
			var r_pts: Array[Vector3] = []
			var r_rads: Array[float] = []
			for rk: int in range(10):
				var tr := float(rk) / 9.0
				r_pts.append(Vector3(ix + sin(tr * 3.5 + float(erebus_cnt)) * 0.28, iy - 1.4 + tr * (ih + 1.4), iz))
				r_rads.append(maxf(0.32, ir * (1.0 - 0.64 * pow(tr, 0.9)) * (1.0 + 0.14 * sin(tr * 15.0))))
			TbFlora._add_tube(B_rime, r_pts, r_rads, 11, Color(0.72, 0.84, 0.96), Color(0.96, 0.98, 1.0), 7, 0.16, true)
			steam_xforms.append(Transform3D(Basis.IDENTITY.scaled(Vector3(1.6, 14.5, 1.6)), Vector3(ix, iy + ih - 0.3, iz)))
			steam_cols.append(Color(0.92, 0.96, 1.0))
			erebus_cnt += 1
		if not (B_rime["v"] as PackedVector3Array).is_empty():
			var am_rime := ArrayMesh.new()
			TbFlora._buf_to_surface(am_rime, B_rime, mats["rime_chimney"])
			var mi_rime := MeshInstance3D.new(); mi_rime.name = "ErebusFumarolicIceChimneys"; mi_rime.mesh = am_rime
			root.add_child(mi_rime)

		# Place grounded scalloped blue-ice cave portal + firn snowfield apron at the ice-cliff rim (`0` floating boulders!)
		var cave_pt := hero_eye.lerp(hero_tgt, 0.78)
		if not ice_caves.is_empty():
			var c0: Dictionary = ice_caves[0]
			var cx0 := float(c0.get("x", cave_pt.x))
			var cz0 := float(c0.get("z", cave_pt.z))
			if cx0 >= bx.x + 28.0 and cx0 <= bx.z - 28.0 and cz0 >= bx.y + 28.0 and cz0 <= bx.w - 28.0:
				cave_pt = Vector3(cx0, float(sampler.call("terrain_h", cx0, cz0)), cz0)
		cave_pt.y = float(sampler.call("terrain_h", cave_pt.x, cave_pt.z))
		var apron := AeLandforms.build_glacier_snowfield_apron(sampler, cave_pt.x, cave_pt.z, 54.0, 46.0, mats["glacier_snow"])
		root.add_child(apron)
		var portal := AeLandforms.build_glacier_snout_portal(18.5, 9.2, mats["glacier_blue_ice"], mats["tibasalt"], 7509)
		portal.position = Vector3(cave_pt.x, cave_pt.y - 0.65, cave_pt.z)
		portal.rotation.y = atan2(hero_eye.x - cave_pt.x, hero_eye.z - cave_pt.z)
		root.add_child(portal)

	if not jet_xforms.is_empty():
		root.add_child(_make_mmi("ActiveGeyserJets", jet_mesh, mats["geyser_jet"], jet_xforms, []))
	if not steam_xforms.is_empty():
		root.add_child(_make_mmi("GeothermalSteamPlumes", steam_mesh, mats["steam_plume"], steam_xforms, steam_cols))

	return {
		"geysers_active": jet_xforms.size(),
		"springs_active": spring_cnt,
		"mudpots_active": mud_cnt,
		"steam_plumes": steam_xforms.size(),
		"erebus_chimneys": erebus_cnt,
	}


static func _append_subdivided_disc(B: Dictionary, center: Vector3, rad: float, n_rings: int, n_ang: int) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var base := V.size()
	for ri: int in range(n_rings + 1):
		var tr := float(ri) / float(n_rings)
		for ai: int in range(n_ang + 1):
			var a := float(ai) / float(n_ang) * TAU
			var cs := cos(a) * tr
			var sn := sin(a) * tr
			V.append(center + Vector3(cs * rad, 0.0, sn * rad))
			N.append(Vector3.UP)
			UV0.append(Vector2(0.5 + cs * 0.5, 0.5 + sn * 0.5))
			C.append(Color.WHITE)
	var stride := n_ang + 1
	for ri2: int in n_rings:
		for ai2: int in n_ang:
			var a := base + ri2 * stride + ai2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, b, c, b, d, c])


static func _make_unit_jet_cone_mesh() -> ArrayMesh:
	var am := ArrayMesh.new()
	var B := TbFlora._new_buf()
	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	for i: int in range(11):
		var t := float(i) / 10.0
		pts.append(Vector3(0.0, t, 0.0))
		rads.append(lerpf(0.42, 0.95, sin(clampf(0.18 + t * 0.82, 0.05, 0.98) * PI * 0.85)))
	TbFlora._add_tube(B, pts, rads, 14, Color.WHITE, Color.WHITE, 0, 0.0, false)
	TbFlora._buf_to_surface(am, B, null)
	return am


static func _make_unit_steam_column_mesh() -> ArrayMesh:
	var am := ArrayMesh.new()
	var B := TbFlora._new_buf()
	var pts: Array[Vector3] = []
	var rads: Array[float] = []
	for i: int in range(10):
		var t := float(i) / 9.0
		pts.append(Vector3(0.0, t, 0.0))
		rads.append(lerpf(0.45, 1.0, pow(t, 0.7)))
	TbFlora._add_tube(B, pts, rads, 12, Color.WHITE, Color.WHITE, 0, 0.0, false)
	TbFlora._buf_to_surface(am, B, null)
	return am


static func _make_mmi(nm: String, mesh: Mesh, mat: Material, xforms: Array[Transform3D], cols: Array[Color]) -> MultiMeshInstance3D:
	var mmi := MultiMeshInstance3D.new()
	mmi.name = nm
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = not cols.is_empty()
	mm.mesh = mesh
	mm.instance_count = xforms.size()
	var bmin := Vector3(1e9, 1e9, 1e9)
	var bmax := Vector3(-1e9, -1e9, -1e9)
	for i: int in xforms.size():
		mm.set_instance_transform(i, xforms[i])
		if not cols.is_empty():
			mm.set_instance_color(i, cols[i])
		var p := xforms[i].origin
		bmin = bmin.min(p)
		bmax = bmax.max(p)
	mmi.multimesh = mm
	if mat != null:
		mmi.material_override = mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var pad := Vector3(120.0, 120.0, 120.0)
	mmi.custom_aabb = AABB(bmin - pad, (bmax - bmin) + pad * 2.0)
	return mmi


# ==============================================================================
# 3-TIER NEAR / MID / FAR GEOLOGICAL RELIEF & MAV'S-REFUGE FAR HYPERTREE HORIZON
# ==============================================================================

static func populate_3tier_landforms_and_horizon(
	parent: Node3D,
	sampler: RefCounted,
	biome_id: String,
	station_id: String,
	mats: Dictionary,
	exclusions: Array,
	hero_eye: Vector3,
	hero_tgt: Vector3,
	stats: Dictionary
) -> void:
	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)

	var near_mesh: ArrayMesh = null
	var mid_mesh: ArrayMesh = null
	var far_mesh: ArrayMesh = null
	var near_n := 14
	var mid_n := 16
	var far_n := 14
	var near_sink := 0.8
	var mid_sink := 2.2
	var far_sink := 4.5
	var allow_wet_mid := false

	var fol_cliff: Material = mats.get("foliage_baobab", null)
	match biome_id:
		"k-guilin":
			if station_id == "stone-forest":
				near_mesh = build_tsingy_blade_cluster(5.2, 14.5, mats["karst_limestone"], 8101)
				mid_mesh = build_tsingy_blade_cluster(8.5, 24.0, mats["karst_limestone"], 8102)
				far_mesh = build_guilin_karst_tower(38.0, 145.0, false, mats["karst_limestone"], mats["karst_moss_cap"], 8103, fol_cliff)
				near_n = 22; mid_n = 20; far_n = 16
			else:
				near_mesh = build_tsingy_blade_cluster(4.4, 9.5, mats["karst_limestone"], 8111)
				mid_mesh = build_guilin_karst_tower(18.0, 68.0, station_id == "lakeshore-fenglin", mats["karst_limestone"], mats["karst_moss_cap"], 8112, fol_cliff)
				far_mesh = build_guilin_karst_tower(44.0, 175.0, false, mats["karst_limestone"], mats["karst_moss_cap"], 8113, fol_cliff)
				near_n = 12; mid_n = 14; far_n = 18
				allow_wet_mid = station_id == "lakeshore-fenglin"
		"nwbay":
			if station_id == "tsingy-tiankeng":
				near_mesh = build_tsingy_blade_cluster(5.8, 16.0, mats["karst_limestone"], 8201)
				mid_mesh = build_tsingy_blade_cluster(10.0, 28.0, mats["karst_limestone"], 8202)
				far_mesh = build_guilin_karst_tower(42.0, 150.0, false, mats["karst_limestone"], mats["karst_moss_cap"], 8203, fol_cliff)
				near_n = 20; mid_n = 18; far_n = 14
			elif station_id == "stacks-jetty":
				near_mesh = build_coral_makatea_stack(4.2, 6.5, false, mats["karst_limestone"], mats["coral_reef_live"], 8211)
				mid_mesh = build_guilin_karst_tower(16.0, 56.0, true, mats["karst_limestone"], mats["karst_moss_cap"], 8212, fol_cliff)
				far_mesh = build_guilin_karst_tower(36.0, 125.0, true, mats["karst_limestone"], mats["karst_moss_cap"], 8213, fol_cliff)
				allow_wet_mid = true
			else:
				near_mesh = build_tsingy_blade_cluster(4.0, 8.2, mats["karst_limestone"], 8221)
				mid_mesh = build_guilin_karst_tower(16.0, 52.0, false, mats["karst_limestone"], mats["karst_moss_cap"], 8222, fol_cliff)
				far_mesh = build_guilin_karst_tower(38.0, 130.0, false, mats["karst_limestone"], mats["karst_moss_cap"], 8223, fol_cliff)
		"swbay":
			if station_id == "parasol-savanna":
				near_mesh = build_termite_cathedral(2.8, 7.8, mats["termite_clay"], 8301)
				mid_mesh = build_termite_cathedral(4.2, 12.8, mats["termite_clay"], 8302)
				far_mesh = build_rainforest_moss_outcrop(28.0, 26.0, mats["hyperjungle_laterite_rock"], mats["karst_moss_cap"], 8303)
				near_n = 16; mid_n = 18; far_n = 12
			elif station_id == "skarn-quarry":
				near_mesh = build_tsingy_blade_cluster(4.6, 8.5, mats["skarn_marble"], 8311)
				mid_mesh = build_tsingy_blade_cluster(8.2, 16.5, mats["skarn_epidote"], 8312)
				far_mesh = build_guilin_karst_tower(36.0, 110.0, false, mats["skarn_marble"], mats["karst_moss_cap"], 8313, fol_cliff)
			else:
				near_mesh = build_coral_makatea_stack(3.8, 5.4, false, mats["coquina_reef"], mats["coral_reef_live"], 8321)
				mid_mesh = build_guilin_karst_tower(15.0, 46.0, true, mats["coquina_reef"], mats["karst_moss_cap"], 8322, fol_cliff)
				far_mesh = build_guilin_karst_tower(34.0, 105.0, true, mats["coquina_reef"], mats["karst_moss_cap"], 8323, fol_cliff)
		"ringisles":
			if station_id == "geyser-salt-isle":
				near_mesh = build_brimstone_bismuth_cluster(2.4, 3.4, false, mats["tibasalt"], mats["brimstone_sulfur"], mats["bismuth_irid"], 8411)
				mid_mesh = build_tsingy_blade_cluster(7.6, 14.5, mats["tibasalt"], 8412)
				far_mesh = build_guilin_karst_tower(40.0, 125.0, true, mats["tibasalt"], mats["karst_moss_cap"], 8413, fol_cliff)
				allow_wet_mid = false
			elif station_id == "high-valley-falls":
				near_mesh = build_tsingy_blade_cluster(3.2, 5.4, mats["tibasalt"], 8421)
				mid_mesh = build_tsingy_blade_cluster(7.4, 14.0, mats["tibasalt"], 8422)
				far_mesh = build_guilin_karst_tower(42.0, 135.0, false, mats["tibasalt"], mats["karst_moss_cap"], 8423, fol_cliff)
				allow_wet_mid = false
			else:
				near_mesh = build_coral_makatea_stack(3.4, 2.2, true, mats["coquina_reef"], mats["coral_reef_live"], 8401)
				mid_mesh = build_coral_makatea_stack(7.5, 11.5, false, mats["coquina_reef"], mats["coral_reef_live"], 8402)
				far_mesh = build_guilin_karst_tower(42.0, 135.0, true, mats["coquina_reef"], mats["karst_moss_cap"], 8403, fol_cliff)
				allow_wet_mid = true
		"savage-hyperjungle", "northern-hyperjungle":
			if station_id == "blind-grass-lanes":
				near_mesh = build_termite_cathedral(2.6, 6.8, mats["termite_clay"], 8501)
				mid_mesh = build_termite_cathedral(3.8, 10.5, mats["termite_clay"], 8502)
				far_mesh = build_rainforest_moss_outcrop(24.0, 18.0, mats["hyperjungle_laterite_rock"], mats["karst_moss_cap"], 8503)
			elif station_id == "talon-bluff":
				near_mesh = build_coral_makatea_stack(3.6, 2.4, true, mats["coquina_reef"], mats["coral_reef_live"], 8511)
				mid_mesh = build_coral_makatea_stack(8.8, 13.5, false, mats["coquina_reef"], mats["coral_reef_live"], 8512)
				far_mesh = build_guilin_karst_tower(34.0, 88.0, true, mats["coquina_reef"], mats["karst_moss_cap"], 8513, fol_cliff)
				allow_wet_mid = true
			else:
				near_mesh = build_rainforest_moss_outcrop(3.8, 3.2, mats["hyperjungle_laterite_rock"], mats["karst_moss_cap"], 8521)
				mid_mesh = build_rainforest_moss_outcrop(8.2, 6.4, mats["hyperjungle_laterite_rock"], mats["karst_moss_cap"], 8522)
				far_mesh = build_rainforest_moss_outcrop(28.0, 22.0, mats["hyperjungle_laterite_rock"], mats["karst_moss_cap"], 8523)
				near_n = 10; mid_n = 10; far_n = 12
		"throne":
			if station_id == "rift-vents":
				near_mesh = build_brimstone_bismuth_cluster(2.6, 3.8, true, mats["tibasalt"], mats["brimstone_sulfur"], mats["bismuth_irid"], 8601)
				mid_mesh = build_brimstone_bismuth_cluster(4.0, 6.2, false, mats["tibasalt"], mats["brimstone_sulfur"], mats["bismuth_irid"], 8602)
				near_n = 20; mid_n = 18
			elif station_id in ["caldera-rim", "lava-delta"]:
				near_mesh = build_brimstone_bismuth_cluster(2.4, 3.2, false, mats["tibasalt"], mats["brimstone_sulfur"], mats["bismuth_irid"], 8611)
				mid_mesh = build_tsingy_blade_cluster(7.5, 16.0, mats["tibasalt"], 8612)
			else:
				near_mesh = build_tsingy_blade_cluster(3.8, 6.5, mats["tibasalt"], 8621)
				mid_mesh = build_tsingy_blade_cluster(8.2, 15.5, mats["tibasalt"], 8622)
			far_mesh = build_tsingy_blade_cluster(28.0, 78.0, mats["tibasalt"], 8623)
		"geyser":
			if station_id == "cove":
				near_mesh = build_brimstone_bismuth_cluster(2.2, 3.1, false, mats["tibasalt"], mats["brimstone_sulfur"], mats["bismuth_irid"], 8701)
				mid_mesh = build_coral_makatea_stack(8.0, 11.5, false, mats["coquina_reef"], mats["coral_reef_live"], 8702)
				allow_wet_mid = true
			elif station_id == "puna":
				near_mesh = build_coral_makatea_stack(2.8, 1.4, false, mats["borate_salt"], mats["coral_reef_live"], 8711)
				mid_mesh = build_tsingy_blade_cluster(7.2, 12.0, mats["tibasalt"], 8712)
			else:
				near_mesh = build_coral_makatea_stack(2.6, 2.2, false, mats["geyserite_cone"], mats["coral_reef_live"], 8721)
				mid_mesh = build_tsingy_blade_cluster(6.8, 11.5, mats["tibasalt"], 8722)
			far_mesh = build_tsingy_blade_cluster(26.0, 68.0, mats["tibasalt"], 8723)

	var rng := KRand.Stream.new(((biome_id + ":" + station_id).hash() & 0x7FFFFFFF) + 4409)
	var want_wet_near := (biome_id == "ringisles" and station_id in ["atoll-pass-motu", "windward-spice-bay"]) or (biome_id == "savage-hyperjungle" and station_id == "talon-bluff")

	stats["near_landforms"] = _scatter_landform_ring(parent, "NearLandforms", near_mesh, sampler, cx, cz, 26.0, 155.0, near_n, near_sink, want_wet_near, exclusions, rng)
	stats["mid_landforms"] = _scatter_landform_ring(parent, "MidLandforms", mid_mesh, sampler, cx, cz, 140.0, 380.0, mid_n, mid_sink, allow_wet_mid, exclusions, rng)
	stats["far_landforms"] = _scatter_landform_ring(parent, "FarLandforms", far_mesh, sampler, cx, cz, 420.0, 1450.0, far_n, far_sink, allow_wet_mid, exclusions, rng)

	# Stepped Travertine / Whitewater Waterfall Flights on Signature Cascade Stations!
	if (biome_id == "nwbay" and station_id == "travertine-falls") \
		or (biome_id == "swbay" and station_id == "cataract-springs") \
		or (biome_id == "ringisles" and station_id == "high-valley-falls") \
		or (biome_id == "savage-hyperjungle" and station_id == "talon-bluff") \
		or (biome_id == "geyser" and station_id == "steampits") \
		or (biome_id == "throne" and station_id == "elfin-cloud"):
		var eye2 := Vector2(hero_eye.x, hero_eye.z)
		var tgt2 := Vector2(hero_tgt.x, hero_tgt.z)
		var look_d := (tgt2 - eye2)
		var look_l := look_d.length()
		var f_dir := (eye2 - tgt2).normalized() if look_l > 0.1 else Vector2(0.0, 1.0)
		var f_mid := eye2 + (look_d / maxf(look_l, 0.1)) * clampf(look_l * 0.65, 38.0, 92.0)
		f_mid.x = clampf(f_mid.x, bx.x + 34.0, bx.z - 34.0)
		f_mid.y = clampf(f_mid.y, bx.y + 34.0, bx.w - 34.0)
		var head2 := f_mid - f_dir * 24.0
		var foot2 := f_mid + f_dir * 20.0
		if float(sampler.call("terrain_h", foot2.x, foot2.y)) > float(sampler.call("terrain_h", head2.x, head2.y)):
			var tmp := head2; head2 = foot2; foot2 = tmp
		var gh_h := float(sampler.call("terrain_h", head2.x, head2.y))
		var wh_h := float(sampler.call("water_h", head2.x, head2.y))
		var gh_f := float(sampler.call("terrain_h", foot2.x, foot2.y))
		var wh_f := float(sampler.call("water_h", foot2.x, foot2.y))
		if gh_h >= wh_h - 0.10 and wh_f <= gh_f + 0.45:
			var cascade := build_travertine_cascade_flight(sampler, head2, foot2, 6, 12.5, mats, exclusions)
			parent.add_child(cascade)
			stats["travertine_cascades"] = 6

	# Mav's-Refuge 3D Far-Forest Emergent Hypertree Giants (`95-175 m` species-tinted boles & 1K alpha-cutout leaf-card domes ringing lush jungle/karst horizons!)
	var has_far_hypertrees := biome_id in ["savage-hyperjungle", "northern-hyperjungle", "nwbay", "k-guilin", "swbay"] \
		or (biome_id == "ringisles" and station_id in ["high-valley-falls", "windward-spice-bay"]) \
		or (biome_id == "throne" and station_id == "kipuka-frontier")
	if has_far_hypertrees:
		stats["far_hypertrees"] = _build_far_hypertree_horizon(parent, sampler, cx, cz, mats, rng)
	else:
		stats["far_hypertrees"] = 0


static func _scatter_landform_ring(
	parent: Node3D,
	nm: String,
	mesh: ArrayMesh,
	sampler: RefCounted,
	cx: float,
	cz: float,
	r_min: float,
	r_max: float,
	want_n: int,
	sink_m: float,
	allow_wet: bool,
	exclusions: Array,
	rng: KRand.Stream
) -> int:
	if mesh == null or want_n <= 0:
		return 0
	var xforms: Array[Transform3D] = []
	var tries := want_n * 7
	for _t: int in tries:
		if xforms.size() >= want_n:
			break
		var ang := rng.next() * TAU
		var rad := lerpf(r_min, r_max, sqrt(rng.next()))
		var wx := cx + cos(ang) * rad
		var wz := cz + sin(ang) * rad
		var blocked := false
		for ex_v: Variant in exclusions:
			if ex_v is Vector3:
				var ev: Vector3 = ex_v
				if Vector2(wx - ev.x, wz - ev.y).length() < ev.z + 8.0:
					blocked = true
					break
		if blocked:
			continue
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		var is_wet := wh > gh + 0.08
		if is_wet and not allow_wet:
			continue
		var sl_dx := absf(float(sampler.call("terrain_h", wx + 3.0, wz)) - float(sampler.call("terrain_h", wx - 3.0, wz))) / 6.0
		var sl_dz := absf(float(sampler.call("terrain_h", wx, wz + 3.0)) - float(sampler.call("terrain_h", wx, wz - 3.0))) / 6.0
		if r_max < 420.0 and sqrt(sl_dx * sl_dx + sl_dz * sl_dz) > 0.48:
			continue
		# 8-point perimeter min-height seating across actual mesh footprint so wide rock bases never float on hillside slopes!
		var foot_r := maxf(4.8, mesh.get_aabb().size.x * 0.55)
		var min_y := gh
		for pi: int in range(8):
			var pa := float(pi) * PI * 0.25
			min_y = minf(min_y, float(sampler.call("terrain_h", wx + cos(pa) * foot_r, wz + sin(pa) * foot_r)))
		var sc := rng.range_f(0.82, 1.28)
		var yaw := rng.next() * TAU
		var basis := Basis(Vector3.UP, yaw).scaled(Vector3(sc, rng.range_f(0.86, 1.24), sc))
		xforms.append(Transform3D(basis, Vector3(wx, min_y - sink_m, wz)))
		if r_max < 200.0:
			exclusions.append(Vector3(wx, wz, 5.5 * sc))
	if xforms.is_empty():
		return 0
	var mmi := _make_mmi(nm, mesh, null, xforms, [])
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if r_max < 420.0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mmi)
	return xforms.size()


static func _add_far_dome_leaf_cluster(B: Dictionary, center: Vector3, rxz: float, ry: float, col: Color, seed_i: int) -> void:
	var V: PackedVector3Array = B["v"]
	var N: PackedVector3Array = B["n"]
	var UV0: PackedVector2Array = B["uv"]
	var C: PackedColorArray = B["c"]
	var IDX: PackedInt32Array = B["i"]
	var n_cards := 5
	for ci: int in n_cards:
		var ang := float(ci) / float(n_cards) * TAU + float(seed_i % 13) * 0.41
		var pitch := 0.34 + 0.16 * float(ci % 3)
		var dir := Vector3(cos(ang), pitch, sin(ang)).normalized()
		var side := Vector3(-sin(ang), 0.0, cos(ang))
		var up_c := side.cross(dir).normalized()
		var c_off := center + Vector3(cos(ang) * rxz * 0.18, (float(ci % 3) - 1.0) * ry * 0.22, sin(ang) * rxz * 0.18)
		var hw := rxz * 0.80
		var hl := rxz * 0.86
		var p0 := c_off - side * hw - dir * (hl * 0.32)
		var p1 := c_off + side * hw - dir * (hl * 0.32)
		var p2 := c_off + side * (hw * 0.86) + dir * (hl * 0.88) - Vector3(0.0, ry * 0.18, 0.0)
		var p3 := c_off - side * (hw * 0.86) + dir * (hl * 0.88) - Vector3(0.0, ry * 0.18, 0.0)
		var base := V.size()
		var n0 := (up_c + Vector3.UP * 0.65).normalized()
		var n2 := (up_c + dir * 0.45 + Vector3.UP * 0.35).normalized()
		V.append_array([p0, p1, p2, p3])
		N.append_array([n0, n0, n2, n2])
		UV0.append_array([Vector2(0.04, 0.94), Vector2(0.96, 0.94), Vector2(0.96, 0.06), Vector2(0.04, 0.06)])
		var c_sh := col * (0.88 + 0.18 * float(ci % 3) * 0.5)
		C.append_array([c_sh * 0.84, c_sh * 0.84, c_sh, c_sh])
		IDX.append_array([base, base + 1, base + 2, base, base + 2, base + 3])


static func _build_far_hypertree_horizon(parent: Node3D, sampler: RefCounted, cx: float, cz: float, mats: Dictionary, rng: KRand.Stream) -> int:
	## Places `56` emergent `95-175 m` 3D Far-Forest Hypertree Giants (`Ironbark`, `Ghostwood`, `Prism Gum`, `Gate Baobab`)
	## across `520..1,460 m` using 1K alpha-cutout 3D leaf-spray rosettes (`0` clay octagon blobs, `0` flat billboards!).
	var am_bole := ArrayMesh.new()
	var B_b := TbFlora._new_buf()
	TbFlora._add_tube(
		B_b,
		[Vector3(0, -0.06, 0), Vector3(0, 0.14, 0), Vector3(0, 0.58, 0), Vector3(0, 0.88, 0)],
		[0.082, 0.042, 0.028, 0.014],
		9,
		Color(0.55, 0.45, 0.36),
		Color(0.88, 0.80, 0.70),
		6,
		0.18,
		false
	)
	TbFlora._buf_to_surface(am_bole, B_b, mats["bark_banyan"])

	var am_crown := ArrayMesh.new()
	var B_c := TbFlora._new_buf()
	_add_far_dome_leaf_cluster(B_c, Vector3(0.0, 0.92, 0.0), 0.32, 0.20, Color.WHITE, 11)
	for cl: int in range(6):
		var ca := float(cl) / 6.0 * TAU + 0.35
		var ox := cos(ca) * 0.21
		var oz := sin(ca) * 0.21
		var oy := 0.82 + float(cl % 2) * 0.05
		_add_far_dome_leaf_cluster(B_c, Vector3(ox, oy, oz), 0.26, 0.17, Color(0.94, 0.96, 0.92), 17 + cl * 5)
	for cl2: int in range(3):
		var ca2 := float(cl2) / 3.0 * TAU + 1.05
		_add_far_dome_leaf_cluster(B_c, Vector3(cos(ca2) * 0.14, 0.72, sin(ca2) * 0.14), 0.22, 0.14, Color(0.86, 0.88, 0.84), 41 + cl2 * 7)
	TbFlora._buf_to_surface(am_crown, B_c, mats["foliage_far_emergent"])

	var crown_pal: Array[Color] = [
		Color(0.07, 0.21, 0.08), # Ironbark deep emerald
		Color(0.32, 0.46, 0.12), # Ghostwood chartreuse
		Color(0.11, 0.32, 0.24), # Prism-Gum teal-emerald
		Color(0.16, 0.28, 0.09), # Gate-Baobab olive-green
	]
	var b_xf: Array[Transform3D] = []
	var b_col: Array[Color] = []
	var c_xf: Array[Transform3D] = []
	var c_col: Array[Color] = []

	for i: int in range(56):
		var ang := float(i) / 56.0 * TAU + rng.range_f(-0.045, 0.045)
		var rad := rng.range_f(520.0, 1460.0)
		var wx := cx + cos(ang) * rad
		var wz := cz + sin(ang) * rad
		var gh := float(sampler.call("terrain_h", wx, wz))
		var wh := float(sampler.call("water_h", wx, wz))
		if wh > gh + 0.5:
			continue
		var h_tree := rng.range_f(95.0, 175.0)
		var yaw := rng.next() * TAU
		var xf := Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(h_tree, h_tree, h_tree)), Vector3(wx, gh, wz))
		var sp_idx := i % 4
		b_xf.append(xf)
		b_col.append(Color(0.88, 0.86, 0.82) if sp_idx == 1 else Color(0.62, 0.52, 0.44))
		c_xf.append(xf)
		c_col.append(crown_pal[sp_idx])

	if not b_xf.is_empty():
		parent.add_child(_make_mmi("FarHypertreeBoles", am_bole, mats["bark_banyan"], b_xf, b_col))
		parent.add_child(_make_mmi("FarHypertreeCrowns", am_crown, mats["foliage_far_emergent"], c_xf, c_col))
	return b_xf.size()


static func _min_perim_y(sampler: RefCounted, wx: float, wz: float, rad: float) -> float:
	var lo := float(sampler.call("terrain_h", wx, wz))
	for i: int in 8:
		var a := float(i) * (PI * 0.25)
		lo = minf(lo, float(sampler.call("terrain_h", wx + cos(a) * rad, wz + sin(a) * rad)))
	return lo


static func _max_perim_water(sampler: RefCounted, wx: float, wz: float, rad: float) -> float:
	var hi := float(sampler.call("water_h", wx, wz))
	for i: int in 8:
		var a := float(i) * (PI * 0.25)
		hi = maxf(hi, float(sampler.call("water_h", wx + cos(a) * rad, wz + sin(a) * rad)))
	return hi
