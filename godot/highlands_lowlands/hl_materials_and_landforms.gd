extends RefCounted
## HIGHLANDS & LOWLANDS 5-BIOME 1K-PBR MATERIALS, WATER, BIOME BIOLUMINESCENCE & 3-TIER LANDFORMS
## (`godot/highlands_lowlands/hl_materials_and_landforms.gd`).
##
## Powers all 5 Highlands & Lowlands biomes (`22` high-res `2.0 m` walkable stations):
##   1. `swhighlands` (`7`: `caverns`, `coast`, `folds`, `pillars`, `rainwall`, `span`, `treeline`)
##   2. `swlowlands`  (`3`: `delta`, `gorge`, `plain`)
##   3. `nwlowlands`  (`2`: `lowlands`, `margins`)
##   4. `nhighlands`  (`5`: `alpine`, `bogs`, `foothills`, `montane`, `oldgrowth`)
##   5. `shighlands`  (`5`: `cloud`, `conifers`, `fellfield`, `ordeal`, `shumar`)
##
## Hard Visual & Lore Invariants:
##   - SPIR-V-safe (`ln2*ln2*ln2`) 1K-PBR materials bound to each biome's real `tex/pack.json` + `core/materials/library/`.
##   - Sky-coupled `u_daylight` & `night_k` uniforms: `volumetric_fog_emission_energy == 0.0` at all hours;
##     localized night bioluminescence strictly on canonical species (`swhighlands` orange glow-tubes / violet weeping-wisps /
##     yellow cell-lamp seeps; `nwlowlands` violet glow-willows; `nhighlands` amber bell-bulbs & violet lantern-pods;
##     `0` night emissives on `swlowlands`, `shighlands`, and `nhighlands/alpine`).
##   - Preserves `swhighlands/pillars` bare `62x60 m` Watch Pillar top, `0` running water on `swhighlands/treeline`,
##     and right-handed (`+1`) spiral torsion across all `shighlands` tors & periglacial stone spirals.

const KRand := preload("res://tests/rand/krand.gd")
const RsLandforms := preload("res://ring_sea_hyperjungle/rs_materials_and_landforms.gd")
const SwMountainRelief := preload("res://catch_twins_bowl/sw_mountain_relief.gd")
const OhFauna := preload("res://oidong_highrift/oh_serene_fauna.gd")
const RfGeo := preload("res://rift/rf_alien_flora.gd")


static func build_all_materials(repo_root: String, tex_cache: Dictionary) -> Dictionary:
	var mats: Dictionary = {}
	var lib_dir := repo_root + "/core/materials/library/"
	var mr_dir := repo_root + "/settlements/mavs-refuge/tex"
	var mr_fams := RsLandforms._read_fams(mr_dir)

	var swh_dir := repo_root + "/biomes/swhighlands/tex"
	var swh_fams := RsLandforms._read_fams(swh_dir)
	var swl_dir := repo_root + "/biomes/swlowlands/tex"
	var swl_fams := RsLandforms._read_fams(swl_dir)
	var nwl_dir := repo_root + "/biomes/nwlowlands/tex"
	var nwl_fams := RsLandforms._read_fams(nwl_dir)
	var nh_dir := repo_root + "/biomes/nhighlands/tex"
	var nh_fams := RsLandforms._read_fams(nh_dir)
	var sh_dir := repo_root + "/biomes/shighlands/tex"
	var sh_fams := RsLandforms._read_fams(sh_dir)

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

	var world_sh := RsLandforms._build_world_pbr_shader()

	# ------------------------------------------------------------------
	# 1. BARKS & STEMS (All 5 Biomes)
	# ------------------------------------------------------------------
	# SW Highlands xeno-fungoid stems
	mats["swh_cord_bark"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "swcord", Vector2(2.6, 4.2), Vector3(0.46, 0.42, 0.36), 0.0, 1.16, 0.14, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["swh_pillar_stem"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "swpillar", Vector2(2.4, 3.8), Vector3(0.74, 0.71, 0.65), 0.0, 1.12, 0.12, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["swh_whorl_stem"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "swwhorl", Vector2(2.0, 3.4), Vector3(0.34, 0.44, 0.42), 0.0, 1.10, 0.12, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["swh_bottle_bark"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "swbottle", Vector2(2.8, 3.6), Vector3(0.58, 0.48, 0.36), 0.0, 1.14, 0.14, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["swh_anemone_stem"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "coneStalk", Vector2(1.8, 2.8), Vector3(0.54, 0.50, 0.44), 0.0, 1.08, 0.12, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)

	# SW Lowlands two-tone red/crimson/cork/cypress barks
	mats["swl_furrow_oak"] = RsLandforms._make_world_mat(world_sh, swl_dir, swl_fams, "bk.furrow", Vector2(3.6, 5.4), Vector3(0.40, 0.35, 0.29), 0.0, 1.20, 0.14, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["swl_mottle_cypress"] = RsLandforms._make_world_mat(world_sh, swl_dir, swl_fams, "bk.mottle", Vector2(3.2, 5.2), Vector3(0.46, 0.41, 0.35), 0.0, 1.14, 0.13, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["swl_flay_madrone"] = RsLandforms._make_world_mat(world_sh, swl_dir, swl_fams, "bk.flay", Vector2(2.4, 3.8), Vector3(0.66, 0.26, 0.16), 0.0, 1.12, 0.15, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["swl_lacquer_red"] = RsLandforms._make_world_mat(world_sh, swl_dir, swl_fams, "bk.lacquer", Vector2(2.2, 3.6), Vector3(0.58, 0.15, 0.11), 0.0, 1.05, 0.12, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["swl_cork_oak"] = RsLandforms._make_world_mat(world_sh, swl_dir, swl_fams, "bk.cork", Vector2(2.6, 4.0), Vector3(0.54, 0.45, 0.34), 0.0, 1.22, 0.14, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["swl_cane_culm"] = RsLandforms._make_world_mat(world_sh, swl_dir, swl_fams, "bk.cane", Vector2(0.9, 1.5), Vector3(0.56, 0.22, 0.14), 0.0, 0.92, 0.08, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)

	# NW Lowlands pale/blue/silver vertical barks
	mats["nwl_bluegum_bark"] = RsLandforms._make_world_mat(world_sh, nwl_dir, nwl_fams, "bk.bluegum", Vector2(3.8, 6.4), Vector3(0.56, 0.64, 0.68), 0.0, 1.08, 0.12, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["nwl_ghost_bark"] = RsLandforms._make_world_mat(world_sh, nwl_dir, nwl_fams, "bk.ghost", Vector2(3.4, 5.8), Vector3(0.82, 0.83, 0.80), 0.0, 1.04, 0.10, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["nwl_silver_bark"] = RsLandforms._make_world_mat(world_sh, nwl_dir, nwl_fams, "bk.silver", Vector2(2.6, 4.4), Vector3(0.70, 0.73, 0.76), 0.0, 1.06, 0.11, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["nwl_sky_culm"] = RsLandforms._make_world_mat(world_sh, nwl_dir, nwl_fams, "bk.ring", Vector2(0.85, 1.4), Vector3(0.28, 0.56, 0.58), 0.0, 0.88, 0.08, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["nwl_paper_bark"] = RsLandforms._make_world_mat(world_sh, nwl_dir, nwl_fams, "bk.paper", Vector2(2.4, 3.8), Vector3(0.76, 0.72, 0.65), 0.0, 1.15, 0.12, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)

	# N Highlands old-growth conifer, sequoia, moss-maple & xeno trumpet barks
	mats["nh_spruce_bark"] = RsLandforms._make_world_mat(world_sh, nh_dir, nh_fams, "nbark0", Vector2(3.4, 5.6), Vector3(0.36, 0.31, 0.27), 0.0, 1.18, 0.13, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["nh_cedar_bark"] = RsLandforms._make_world_mat(world_sh, nh_dir, nh_fams, "nbark1", Vector2(3.2, 5.4), Vector3(0.44, 0.30, 0.22), 0.0, 1.16, 0.13, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["nh_ember_sequoia"] = RsLandforms._make_world_mat(world_sh, nh_dir, nh_fams, "nbark2", Vector2(4.2, 6.8), Vector3(0.58, 0.23, 0.13), 0.0, 1.24, 0.15, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["nh_maple_bark"] = RsLandforms._make_world_mat(world_sh, nh_dir, nh_fams, "nbark4", Vector2(2.6, 4.2), Vector3(0.34, 0.39, 0.30), 0.0, 1.14, 0.13, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["nh_trumpet_arm"] = RsLandforms._make_world_mat(world_sh, nh_dir, nh_fams, "nbark6", Vector2(2.2, 3.6), Vector3(0.24, 0.28, 0.25), 0.0, 1.16, 0.14, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["nh_whitebark"] = RsLandforms._make_world_mat(world_sh, nh_dir, nh_fams, "nbark8", Vector2(2.0, 3.2), Vector3(0.74, 0.72, 0.67), 0.0, 1.12, 0.12, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)

	# S Highlands right-handed (+1) spiral barks
	mats["sh_rope_bark"] = RsLandforms._make_world_mat(world_sh, sh_dir, sh_fams, "bark.rope", Vector2(2.2, 3.8), Vector3(0.56, 0.28, 0.18), 0.0, 1.20, 0.13, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["sh_helix_bark"] = RsLandforms._make_world_mat(world_sh, sh_dir, sh_fams, "bark.helix", Vector2(2.4, 4.0), Vector3(0.42, 0.36, 0.31), 0.0, 1.18, 0.13, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["sh_wrung_xeno"] = RsLandforms._make_world_mat(world_sh, sh_dir, sh_fams, "bark.wrung", Vector2(2.0, 3.4), Vector3(0.22, 0.36, 0.40), 0.0, 1.16, 0.13, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["sh_skirt_groundsel"] = RsLandforms._make_world_mat(world_sh, sh_dir, sh_fams, "bark.skirt", Vector2(1.4, 2.2), Vector3(0.46, 0.38, 0.27), 0.0, 1.22, 0.14, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["sh_poplar_bark"] = RsLandforms._make_world_mat(world_sh, sh_dir, sh_fams, "bark.poplar", Vector2(2.2, 3.6), Vector3(0.68, 0.67, 0.62), 0.0, 1.10, 0.11, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)
	mats["sh_juniper_bark"] = RsLandforms._make_world_mat(world_sh, sh_dir, sh_fams, "bark.juniper", Vector2(1.8, 2.8), Vector3(0.48, 0.35, 0.26), 0.0, 1.18, 0.13, fb_bark_a, fb_bark_n, fb_bark_r, tex_cache)

	# ------------------------------------------------------------------
	# 2. FOLIAGE, FUNGOID CAPS, IRIDESCENT FRILLS & NIGHT BIOLUMINESCENCE
	# ------------------------------------------------------------------
	# SW Highlands xeno-fungoid caps, tentacles, pads & localized night glow
	mats["swh_cup_pad"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "pad", Vector2(1.8, 1.8), Vector3(0.22, 0.44, 0.30), 0.0, 1.05, 0.12, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["swh_parasol_blue"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "cap", Vector2(2.2, 2.2), Vector3(0.20, 0.34, 0.54), 0.0, 1.08, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["swh_pillar_cap_magenta"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "cap", Vector2(2.4, 2.4), Vector3(0.56, 0.18, 0.36), 0.0, 1.10, 0.14, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["swh_cone_cap"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "coneCap", Vector2(2.0, 2.0), Vector3(0.44, 0.34, 0.24), 0.0, 1.12, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["swh_gold_eggs"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "eggs", Vector2(0.9, 0.9), Vector3(0.84, 0.64, 0.16), 0.0, 0.95, 0.10, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["swh_anemone_teal"] = RsLandforms._make_foliage_mat(swh_dir, swh_fams, "coral", Vector3(0.10, 0.52, 0.48), Vector3(0.06, 0.24, 0.36), true, 0.24, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["swh_whorl_bristle"] = RsLandforms._make_foliage_mat(swh_dir, swh_fams, "whorl", Vector3(0.11, 0.36, 0.34), Vector3.ZERO, false, 0.18, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["swh_glass_leaf"] = RsLandforms._make_foliage_mat(swh_dir, swh_fams, "glass", Vector3(0.54, 0.74, 0.76), Vector3(0.22, 0.46, 0.54), true, 0.30, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["swh_coral_red"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "coral", Vector2(1.4, 1.4), Vector3(0.68, 0.22, 0.16), 0.0, 1.10, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)

	var swh_glow_tex := RsLandforms._pack_tex(swh_dir, swh_fams, "coral", "map", fb_leaf_a, tex_cache)
	var def_nrm := RsLandforms._pack_tex(mr_dir, mr_fams, "rock", "normalMap", fb_rock_n, tex_cache)
	mats["swh_glow_orange"] = RsLandforms._make_night_glow_mat(swh_glow_tex, def_nrm, Vector3(0.56, 0.28, 0.12), Vector3(1.10, 0.44, 0.08), 0.06, 1.55)
	mats["swh_wisp_violet"] = RsLandforms._make_night_glow_mat(swh_glow_tex, def_nrm, Vector3(0.34, 0.24, 0.52), Vector3(0.64, 0.28, 0.98), 0.06, 1.50)
	mats["swh_cell_yellow"] = RsLandforms._make_night_glow_mat(swh_glow_tex, def_nrm, Vector3(0.48, 0.46, 0.14), Vector3(0.92, 0.78, 0.14), 0.05, 1.35)

	# SW Lowlands (`0` night emissives!)
	mats["swl_oak_leaf"] = RsLandforms._make_foliage_mat(swl_dir, swl_fams, "oakleaf", Vector3(0.16, 0.34, 0.11), Vector3.ZERO, false, 0.22, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["swl_cypress_feather"] = RsLandforms._make_foliage_mat(swl_dir, swl_fams, "feather", Vector3(0.18, 0.36, 0.14), Vector3.ZERO, false, 0.24, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["swl_beard_moss"] = RsLandforms._make_foliage_mat(swl_dir, swl_fams, "beard", Vector3(0.36, 0.44, 0.32), Vector3.ZERO, false, 0.26, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["swl_crimson_crown"] = RsLandforms._make_foliage_mat(swl_dir, swl_fams, "broad", Vector3(0.48, 0.12, 0.12), Vector3.ZERO, false, 0.20, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["swl_palm_frond"] = RsLandforms._make_foliage_mat(swl_dir, swl_fams, "palmfrond", Vector3(0.14, 0.34, 0.09), Vector3.ZERO, false, 0.22, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["swl_chaparral_leaf"] = RsLandforms._make_foliage_mat(swl_dir, swl_fams, "glossy", Vector3(0.20, 0.32, 0.14), Vector3.ZERO, false, 0.18, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)

	# NW Lowlands (+ `night_k`-gated violet glow-willows!)
	mats["nwl_glossy_crown"] = RsLandforms._make_foliage_mat(nwl_dir, nwl_fams, "glossy", Vector3(0.15, 0.34, 0.28), Vector3.ZERO, false, 0.22, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["nwl_sky_bamboo_leaf"] = RsLandforms._make_foliage_mat(nwl_dir, nwl_fams, "lance", Vector3(0.18, 0.44, 0.40), Vector3.ZERO, false, 0.26, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["nwl_palm_frond"] = RsLandforms._make_foliage_mat(nwl_dir, nwl_fams, "palmfrond", Vector3(0.16, 0.36, 0.14), Vector3.ZERO, false, 0.22, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["nwl_seapen_lilac"] = RsLandforms._make_foliage_mat(nwl_dir, nwl_fams, "pen", Vector3(0.64, 0.44, 0.58), Vector3(0.32, 0.18, 0.42), true, 0.26, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	var nwl_veil_tex := RsLandforms._pack_tex(nwl_dir, nwl_fams, "bloom", "map", fb_leaf_a, tex_cache)
	mats["nwl_glow_willow_violet"] = RsLandforms._make_night_glow_mat(nwl_veil_tex, def_nrm, Vector3(0.42, 0.34, 0.58), Vector3(0.62, 0.30, 1.02), 0.05, 1.48)

	# N Highlands (+ `night_k`-gated amber bell-bulbs & violet lantern-pods!)
	mats["nh_conifer_needle"] = RsLandforms._make_foliage_mat(nh_dir, nh_fams, "needle", Vector3(0.08, 0.24, 0.10), Vector3.ZERO, false, 0.16, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["nh_cedar_spray"] = RsLandforms._make_foliage_mat(nh_dir, nh_fams, "spray", Vector3(0.10, 0.28, 0.11), Vector3.ZERO, false, 0.18, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["nh_maple_leaf"] = RsLandforms._make_foliage_mat(nh_dir, nh_fams, "maple", Vector3(0.20, 0.40, 0.12), Vector3.ZERO, false, 0.26, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["nh_moss_drape"] = RsLandforms._make_foliage_mat(nh_dir, nh_fams, "drape", Vector3(0.24, 0.46, 0.16), Vector3.ZERO, false, 0.28, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["nh_larch_gold"] = RsLandforms._make_foliage_mat(nh_dir, nh_fams, "larch", Vector3(0.48, 0.42, 0.12), Vector3.ZERO, false, 0.22, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["nh_trumpet_irid"] = RsLandforms._make_foliage_mat(nh_dir, nh_fams, "fin", Vector3(0.12, 0.40, 0.44), Vector3(0.36, 0.12, 0.54), true, 0.26, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["nh_fern_frond"] = RsLandforms._make_foliage_mat(nh_dir, nh_fams, "frond", Vector3(0.14, 0.36, 0.11), Vector3.ZERO, false, 0.24, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["nh_cottongrass"] = RsLandforms._make_foliage_mat(nh_dir, nh_fams, "cotton", Vector3(0.84, 0.84, 0.78), Vector3.ZERO, false, 0.24, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["nh_sun_wheel"] = RsLandforms._make_foliage_mat(nh_dir, nh_fams, "wheel", Vector3(0.58, 0.46, 0.14), Vector3.ZERO, false, 0.22, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	var nh_bulb_tex := RsLandforms._pack_tex(nh_dir, nh_fams, "bulb", "map", fb_leaf_a, tex_cache)
	mats["nh_bell_amber"] = RsLandforms._make_night_glow_mat(nh_bulb_tex, def_nrm, Vector3(0.58, 0.40, 0.14), Vector3(1.06, 0.62, 0.12), 0.05, 1.50)
	mats["nh_pod_violet"] = RsLandforms._make_night_glow_mat(nh_bulb_tex, def_nrm, Vector3(0.38, 0.26, 0.54), Vector3(0.64, 0.30, 0.98), 0.05, 1.45)

	# S Highlands right-handed (+1) spiral guild (`0` night emissives!)
	mats["sh_frill_irid"] = RsLandforms._make_foliage_mat(sh_dir, sh_fams, "strap", Vector3(0.10, 0.46, 0.44), Vector3(0.14, 0.34, 0.56), true, 0.26, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["sh_volute_scroll"] = RsLandforms._make_foliage_mat(sh_dir, sh_fams, "leaf.snail", Vector3(0.24, 0.42, 0.26), Vector3(0.34, 0.28, 0.14), true, 0.22, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["sh_groundsel_rosette"] = RsLandforms._make_foliage_mat(sh_dir, sh_fams, "leaf.groundsel", Vector3(0.24, 0.40, 0.22), Vector3.ZERO, false, 0.22, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["sh_pine_needle"] = RsLandforms._make_foliage_mat(sh_dir, sh_fams, "needle.pine", Vector3(0.10, 0.26, 0.12), Vector3.ZERO, false, 0.16, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["sh_fir_needle"] = RsLandforms._make_foliage_mat(sh_dir, sh_fams, "needle.spruce", Vector3(0.09, 0.24, 0.15), Vector3.ZERO, false, 0.16, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["sh_juniper_needle"] = RsLandforms._make_foliage_mat(sh_dir, sh_fams, "needle.juniper", Vector3(0.14, 0.28, 0.18), Vector3.ZERO, false, 0.16, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["sh_poplar_gold"] = RsLandforms._make_foliage_mat(sh_dir, sh_fams, "leaf.poplar", Vector3(0.46, 0.44, 0.14), Vector3.ZERO, false, 0.24, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["sh_apricot_blossom"] = RsLandforms._make_foliage_mat(sh_dir, sh_fams, "leaf.apricot", Vector3(0.76, 0.48, 0.52), Vector3.ZERO, false, 0.24, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["sh_cushion_dome"] = RsLandforms._make_world_mat(world_sh, sh_dir, sh_fams, "surface.cushion", Vector2(0.9, 0.9), Vector3(0.28, 0.42, 0.22), 0.0, 1.15, 0.12, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)

	# ------------------------------------------------------------------
	# 3. GEOLOGICAL LANDFORM, GLACIER, CLOUD-SEA & CORDILLERAN MATERIALS
	# ------------------------------------------------------------------
	mats["liesegang_sandstone"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "pillarRock", Vector2(4.2, 4.2), Vector3(0.68, 0.52, 0.36), 0.0, 1.16, 0.14, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["karst_fold_limestone"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "caveRock", Vector2(3.8, 3.8), Vector3(0.66, 0.66, 0.62), 0.0, 1.14, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["carbonate_shelf"] = OhFauna.make_pbr(lib_dir + "rock.sandstone.buff", tf, Color(0.76, 0.71, 0.59), 0.82, 0.0, Vector3(0.16, 0.16, 0.16), true)
	mats["blue_marl_rock"] = RsLandforms._make_world_mat(world_sh, nwl_dir, nwl_fams, "rockMarl", Vector2(3.6, 3.2), Vector3(0.46, 0.54, 0.60), 0.0, 1.12, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["termite_red_clay"] = RsLandforms._make_world_mat(world_sh, nwl_dir, nwl_fams, "groundDry", Vector2(1.8, 2.2), Vector3(0.52, 0.26, 0.15), 0.0, 1.18, 0.14, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["megabreccia_rock"] = RsLandforms._make_world_mat(world_sh, nh_dir, nh_fams, "rock.megabreccia", Vector2(4.4, 4.4), Vector3(0.56, 0.54, 0.51), 0.0, 1.18, 0.14, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["slickrock_dome"] = RsLandforms._make_world_mat(world_sh, nh_dir, nh_fams, "ground.slab", Vector2(5.2, 5.2), Vector3(0.68, 0.61, 0.50), 0.0, 1.10, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["sphagnum_dome"] = RsLandforms._make_world_mat(world_sh, nh_dir, nh_fams, "ground.sphagnum", Vector2(1.8, 1.8), Vector3(0.52, 0.56, 0.24), 0.0, 1.12, 0.15, fb_leaf_a, fb_leaf_n, fb_leaf_r, tex_cache)
	mats["black_peat_hag"] = RsLandforms._make_world_mat(world_sh, nh_dir, nh_fams, "ground.peat", Vector2(2.2, 1.8), Vector3(0.18, 0.14, 0.10), 0.0, 1.20, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["spiral_granite"] = RsLandforms._make_world_mat(world_sh, sh_dir, sh_fams, "stone.granite", Vector2(3.8, 3.8), Vector3(0.64, 0.63, 0.60), 0.0, 1.16, 0.13, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["ablaq_basalt"] = RsLandforms._make_world_mat(world_sh, sh_dir, sh_fams, "rock.basalt", Vector2(3.2, 3.6), Vector3(0.20, 0.21, 0.24), 0.04, 1.18, 0.10, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["ablaq_limestone"] = RsLandforms._make_world_mat(world_sh, sh_dir, sh_fams, "rock.limestone", Vector2(3.4, 3.0), Vector3(0.76, 0.69, 0.56), 0.0, 1.12, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["drystone_wall"] = RsLandforms._make_world_mat(world_sh, swh_dir, swh_fams, "wallStone", Vector2(1.8, 1.4), Vector3(0.56, 0.54, 0.50), 0.0, 1.20, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["girder_concrete"] = RsLandforms._make_world_mat(world_sh, nh_dir, nh_fams, "towerConcrete", Vector2(3.2, 3.2), Vector3(0.54, 0.55, 0.52), 0.0, 1.12, 0.12, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["girder_rust"] = RsLandforms._make_world_mat(world_sh, nh_dir, nh_fams, "towerRust", Vector2(2.4, 2.4), Vector3(0.46, 0.24, 0.14), 0.32, 1.16, 0.14, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)

	var ice_alb := RsLandforms._pack_tex(sh_dir, sh_fams, "ice.glacier", "map", fb_rock_a, tex_cache)
	mats["cirque_glacier_ice"] = RsLandforms._make_glacier_blue_ice_mat(ice_alb, def_nrm)
	mats["cirque_snow"] = RsLandforms._make_world_mat(world_sh, sh_dir, sh_fams, "ground.snow", Vector2(3.4, 3.4), Vector3(0.88, 0.92, 0.96), 0.0, 0.76, 0.06, fb_rock_a, fb_rock_n, fb_rock_r, tex_cache)
	mats["cloud_sea_billow"] = _make_cloud_sea_mat()

	# Cordilleran eroded-mountain materials for distant/mid alpine ranges & Godthrone wall
	var mtn_sh := SwMountainRelief.create_cordilleran_shader()
	var snow_dir := lib_dir + ("ground.snow011" if DirAccess.dir_exists_absolute(lib_dir + "ground.snow011") else "ice.glacier")
	var gran_dir := lib_dir + ("rock.granite.tor" if DirAccess.dir_exists_absolute(lib_dir + "rock.granite.tor") else "rock.megabreccia")
	var scree_dir := lib_dir + "rock.megabreccia"
	mats["mtn_megabreccia"] = SwMountainRelief.make_eroded_cordilleran_mat(
		mtn_sh, gran_dir, snow_dir, scree_dir, tf,
		Color(0.56, 0.55, 0.52), Color(0.26, 0.27, 0.30), Color(0.66, 0.64, 0.59), Color(0.20, 0.28, 0.17),
		0.42, 0.82, 1.05, 0.045, false
	)
	mats["mtn_shigh_granite"] = SwMountainRelief.make_eroded_cordilleran_mat(
		mtn_sh, gran_dir, snow_dir, scree_dir, tf,
		Color(0.62, 0.61, 0.59), Color(0.28, 0.29, 0.32), Color(0.70, 0.68, 0.64), Color(0.28, 0.31, 0.21),
		0.38, 0.80, 1.10, 0.044, false
	)
	mats["mtn_godthrone_wall"] = SwMountainRelief.make_eroded_cordilleran_mat(
		mtn_sh, lib_dir + "rock.basalt.titanium", snow_dir, scree_dir, tf,
		Color(0.26, 0.27, 0.31), Color(0.12, 0.13, 0.16), Color(0.40, 0.39, 0.38), Color(0.26, 0.25, 0.20),
		0.24, 0.82, 0.92, 0.042, false
	)

	# ------------------------------------------------------------------
	# 4. BEER-LAMBERT + 3-ANGLE RAINDROP-RIPPLE WATER & WATERFALLS
	# ------------------------------------------------------------------
	mats["water_karst_clear"] = RsLandforms.make_water_shader_mat("turquoise_karst", def_nrm, 0.32)
	mats["water_klir_green"] = RsLandforms.make_water_shader_mat("turquoise_karst", def_nrm, 0.18)
	mats["water_bayou_tea"] = RsLandforms.make_water_shader_mat("blackwater_varzea", def_nrm, 0.28)
	mats["water_jade_lake"] = RsLandforms.make_water_shader_mat("atoll_lagoon", def_nrm, 0.16)
	mats["water_alpine_tarn"] = RsLandforms.make_water_shader_mat("turquoise_karst", def_nrm, 0.08)
	mats["water_fall"] = RsLandforms._make_waterfall_mat()
	mats["plunge_foam"] = RsLandforms._make_plunge_foam_mat()

	return mats


static func _make_cloud_sea_mat() -> ShaderMaterial:
	## Sky-coupled `1,250 m` undercast cumulus cloud-sea shader (`shighlands/cloud` northern drop-off).
	## Zero self-emission at night (`u_daylight` scales brightness cleanly down to dark starlit cloud tops!).
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform float u_daylight = 1.0;
varying vec3 v_wp;

float chash(vec2 p) {
	return fract(sin(dot(mod(p, 4096.0), vec2(127.1, 311.7))) * 43758.5453123);
}
float cvnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(chash(i), chash(i + vec2(1.0, 0.0)), f.x),
	           mix(chash(i + vec2(0.0, 1.0)), chash(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	vec2 d = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz;
	float billow = cvnoise(d * 0.0085 + vec2(TIME * 0.012, 0.0)) * 22.0
		+ cvnoise(d * 0.024 - vec2(0.0, TIME * 0.018)) * 8.5;
	VERTEX.y += billow;
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float n1 = cvnoise(v_wp.xz * 0.011 + vec2(TIME * 0.010, 1.7));
	float n2 = cvnoise(v_wp.xz * 0.034 - vec2(2.3, TIME * 0.015));
	float puff = clamp(0.58 * n1 + 0.42 * n2, 0.0, 1.0);
	vec3 day_col = mix(vec3(0.62, 0.68, 0.76), vec3(0.95, 0.96, 0.98), smoothstep(0.24, 0.82, puff));
	vec3 night_col = mix(vec3(0.03, 0.04, 0.06), vec3(0.08, 0.10, 0.14), smoothstep(0.28, 0.82, puff));
	ALBEDO = mix(night_col, day_col, clamp(u_daylight, 0.0, 1.0));
	ROUGHNESS = 0.94;
	METALLIC = 0.0;
	SPECULAR = 0.12;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm


static func update_materials_time_of_day(mats: Dictionary, biome_id: String, station_id: String, night_k: float, sun_dir_w: Vector3) -> void:
	var daylight := clampf(1.0 - night_k * 0.90, 0.08, 1.0)
	var sdir := sun_dir_w.normalized() if sun_dir_w.length_squared() > 1e-4 else Vector3(0.45, 0.78, 0.43)
	for ik: String in ["swh_anemone_teal", "swh_glass_leaf", "nwl_seapen_lilac", "nh_trumpet_irid", "sh_frill_irid", "sh_volute_scroll"]:
		if mats.has(ik) and mats[ik] is ShaderMaterial:
			(mats[ik] as ShaderMaterial).set_shader_parameter("sun_dir", sdir)

	# Strict per-biome night bioluminescence gating (`0` glow on swlowlands, shighlands, and nhighlands/alpine!)
	var eff_nk := night_k
	if biome_id in ["swlowlands", "shighlands"] or (biome_id == "nhighlands" and station_id == "alpine"):
		eff_nk = 0.0
	for gk: String in ["swh_glow_orange", "swh_wisp_violet", "swh_cell_yellow", "nwl_glow_willow_violet", "nh_bell_amber", "nh_pod_violet"]:
		if mats.has(gk) and mats[gk] is ShaderMaterial:
			(mats[gk] as ShaderMaterial).set_shader_parameter("night_k", eff_nk)

	for dk: String in ["cloud_sea_billow", "plunge_foam"]:
		if mats.has(dk) and mats[dk] is ShaderMaterial:
			(mats[dk] as ShaderMaterial).set_shader_parameter("u_daylight", daylight)


# ==============================================================================
# PROCEDURAL GEOLOGICAL MESH BUILDERS (Right-Spiral Tors, Pillars, Termite Mounds)
# ==============================================================================

static func build_right_spiral_tor_mesh(rad_m: float, height_m: float, turns: float, seed_i: int) -> ArrayMesh:
	## Right-handed (`+1` chirality: counter-clockwise climbing `+theta` with `+y`) helically-jointed granite tor
	## (`Whorl Stone`, `Coil Stone`, `Whorl Crown` in `shighlands`).
	var rings := 26
	var segs := 28
	var V := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()
	var sf := float(seed_i) * 0.613

	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var y := lerpf(-height_m * 0.32, height_m, smoothstep(0.0, 0.14, v) * (0.14 + 0.86 * v))
		var h_u := clampf((v - 0.12) / 0.88, 0.0, 1.0)
		var base_r := rad_m * (1.16 - 0.58 * pow(h_u, 1.35))
		if ri == rings:
			base_r *= 0.12
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var ang := u * TAU
			# Right-handed (+1) climbing helical bench & furrow (`ang - h_u * turns * TAU`)
			var helix_phase := ang - h_u * turns * TAU + sf
			var ledge := 0.16 * sin(helix_phase) + 0.07 * cos(helix_phase * 2.0)
			var crag := (SwMountainRelief._ridged_fbm(cos(ang) * 1.8 + sf, h_u * 3.2 + sin(ang) * 1.8, 3) - 0.5) * 0.22
			var r_here := maxf(0.25, base_r * (1.0 + ledge + crag * (1.0 - 0.5 * float(ri == rings))))
			V.append(Vector3(cos(ang) * r_here, y, sin(ang) * r_here * 0.92))
			UV0.append(Vector2(u * 4.0, v * 3.5))
			var shade := clampf(0.84 + 0.24 * (0.5 + 0.5 * sin(helix_phase)), 0.65, 1.12)
			C.append(Color(shade, shade, shade, 1.0))

	var stride := segs + 1
	for r2: int in range(rings):
		for s2: int in range(segs):
			var a := r2 * stride + s2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, b, c, b, d, c])

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = OhFauna.compute_smooth_normals(V, IDX)
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = IDX
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


static func build_liesegang_pillar_mesh(rad_m: float, height_m: float, seed_i: int) -> ArrayMesh:
	## Zhangjiajie-style vertically fluted Liesegang quartz-sandstone tower with stepped horizontal bedding ledges.
	var rings := 22
	var segs := 20
	var V := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()
	var sf := float(seed_i) * 0.77

	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var y := lerpf(-height_m * 0.26, height_m, v)
		var step_b := 1.0 + 0.08 * sin(v * 19.0 + sf) - 0.14 * pow(clampf(v, 0.0, 1.0), 1.8)
		if ri == rings:
			step_b *= 0.58
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var ang := u * TAU
			var flute := 0.86 + 0.18 * absf(sin(ang * 3.0 + sf)) + 0.08 * cos(ang * 5.0 - sf * 1.3)
			var r_here := rad_m * step_b * flute
			V.append(Vector3(cos(ang) * r_here, y if ri < rings else height_m * 1.01, sin(ang) * r_here))
			UV0.append(Vector2(u * 3.0, v * 6.0))
			# Diagonal Liesegang rust/buff banding in vertex tint
			var diag := 0.5 + 0.5 * sin(v * 14.0 + cos(ang) * 2.4 + sf)
			var col := Color(0.84, 0.68, 0.52).lerp(Color(1.06, 0.94, 0.82), diag)
			C.append(col)

	var stride := segs + 1
	for r2: int in range(rings):
		for s2: int in range(segs):
			var a := r2 * stride + s2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, b, c, b, d, c])

	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = OhFauna.compute_smooth_normals(V, IDX)
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = IDX
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


static func build_fluted_termite_mound_mesh(seed_i: int) -> ArrayMesh:
	## Fluted Pantanal/Llanos clay termite-mound spire (`nwlowlands/margins`).
	var rings := 12
	var segs := 14
	var V := PackedVector3Array()
	var UV0 := PackedVector2Array()
	var C := PackedColorArray()
	var IDX := PackedInt32Array()
	var sf := float(seed_i) * 0.93
	for ri: int in range(rings + 1):
		var v := float(ri) / float(rings)
		var y := lerpf(-0.45, 1.0, v)
		var r0 := (1.0 - 0.84 * pow(v, 1.15))
		for si: int in range(segs + 1):
			var u := float(si) / float(segs)
			var ang := u * TAU
			var buttress := 1.0 + 0.30 * pow(absf(sin(ang * 3.0 + sf)), 1.6) * (1.0 - v * 0.7)
			var rr := maxf(0.05, r0 * buttress)
			V.append(Vector3(cos(ang) * rr, y, sin(ang) * rr))
			UV0.append(Vector2(u * 2.0, v * 2.0))
			C.append(Color.WHITE)
	var stride := segs + 1
	for r2: int in range(rings):
		for s2: int in range(segs):
			var a := r2 * stride + s2
			var b := a + 1
			var c := a + stride
			var d := c + 1
			IDX.append_array([a, b, c, b, d, c])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = V
	arr[Mesh.ARRAY_NORMAL] = OhFauna.compute_smooth_normals(V, IDX)
	arr[Mesh.ARRAY_TEX_UV] = UV0
	arr[Mesh.ARRAY_COLOR] = C
	arr[Mesh.ARRAY_INDEX] = IDX
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return mesh


static func _min_perimeter_y(sampler: RefCounted, wx: float, wz: float, rad: float) -> float:
	var best := float(sampler.call("terrain_h", wx, wz))
	for i: int in range(8):
		var a := float(i) / 8.0 * TAU
		var h := float(sampler.call("terrain_h", wx + cos(a) * rad, wz + sin(a) * rad))
		if is_finite(h):
			best = minf(best, h)
	return best


static func _place_eroded_cordillera(
	parent: Node3D,
	sampler: RefCounted,
	toe_wx: float,
	toe_wz: float,
	span_x: float,
	depth_z: float,
	height_y: float,
	mat: Material,
	seed_i: int,
	yaw: float,
	has_snow: bool = true
) -> MeshInstance3D:
	var gy := SwMountainRelief.min_range_footprint_y(sampler, toe_wx, toe_wz, span_x, depth_z, yaw)
	var mi := MeshInstance3D.new()
	mi.name = "HlCordillera_%d" % seed_i
	mi.mesh = SwMountainRelief.build_eroded_range_mesh(span_x, depth_z, height_y, seed_i, 3.8, 54.0, -1.0, 0.1, 0.14, has_snow)
	mi.material_override = mat
	mi.position = Vector3(toe_wx, gy - 1.5, toe_wz)
	mi.rotation.y = yaw
	parent.add_child(mi)
	return mi


# ==============================================================================
# 5-BIOME / 22-STATION GEOLOGICAL LANDFORM STAGING
# ==============================================================================

static func stage_station_landforms(
	parent: Node3D,
	biome_id: String,
	station_id: String,
	sampler: RefCounted,
	mats: Dictionary,
	cam_eye: Vector3,
	cam_tgt: Vector3,
	stats: Dictionary
) -> void:
	var root := Node3D.new()
	root.name = "HighlandsLowlandsLandforms"
	parent.add_child(root)

	var bx: Vector4 = sampler.get("core_box")
	var cx := 0.5 * (bx.x + bx.z)
	var cz := 0.5 * (bx.y + bx.w)
	var fwd2 := (Vector2(cam_tgt.x - cam_eye.x, cam_tgt.z - cam_eye.z))
	if fwd2.length_squared() < 1.0:
		fwd2 = Vector2(0.0, -1.0)
	fwd2 = fwd2.normalized()
	var right2 := Vector2(-fwd2.y, fwd2.x)
	var look_yaw := atan2(fwd2.x, fwd2.y) + PI
	var rng := KRand.Stream.new((biome_id + "/" + station_id).hash())
	var built := 0

	# Grounded near/mid 1K-PBR angular boulder & outcrop scatter outside camera lens corridor
	var rock_mat_key := "karst_fold_limestone"
	match biome_id:
		"swhighlands":
			rock_mat_key = "liesegang_sandstone" if station_id in ["pillars", "span", "coast"] else ("megabreccia_rock" if station_id == "treeline" else "karst_fold_limestone")
		"swlowlands":
			rock_mat_key = "carbonate_shelf"
		"nwlowlands":
			rock_mat_key = "blue_marl_rock"
		"nhighlands":
			rock_mat_key = "slickrock_dome" if station_id in ["montane", "foothills"] else ("black_peat_hag" if station_id == "bogs" else "megabreccia_rock")
		"shighlands":
			rock_mat_key = "ablaq_basalt" if station_id in ["shumar", "ordeal"] else "spiral_granite"

	var b_mesh := SwMountainRelief._build_angular_boulder_mesh(411 + absi(station_id.hash()) % 97)
	var b_xfs: Array[Transform3D] = []
	var want_boulders := 18 if biome_id in ["swlowlands", "nwlowlands"] else 46
	if station_id == "bogs":
		want_boulders = 14
	var tries := 0
	while b_xfs.size() < want_boulders and tries < want_boulders * 9:
		tries += 1
		var px := lerpf(bx.x + 14.0, bx.z - 14.0, rng.next())
		var pz := lerpf(bx.y + 14.0, bx.w - 14.0, rng.next())
		if Vector2(px - cam_eye.x, pz - cam_eye.z).length() < 13.0:
			continue
		var th := float(sampler.call("terrain_h", px, pz))
		var wh := float(sampler.call("water_h", px, pz))
		if not is_finite(th) or wh > th - 0.15:
			continue
		var sx := 0.85 + pow(rng.next(), 1.6) * 3.1
		var sy := sx * (0.48 + rng.next() * 0.56)
		var sz := sx * (0.76 + rng.next() * 0.42)
		var gy := _min_perimeter_y(sampler, px, pz, maxf(sx, sz) * 0.65)
		var basis := Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3(sx, sy, sz))
		b_xfs.append(Transform3D(basis, Vector3(px, gy + sy * 0.22, pz)))
	if not b_xfs.is_empty():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = b_mesh
		mm.instance_count = b_xfs.size()
		for i: int in b_xfs.size():
			mm.set_instance_transform(i, b_xfs[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "GroundedOutcropBoulders"
		mmi.multimesh = mm
		mmi.material_override = mats[rock_mat_key]
		root.add_child(mmi)
		built += 1

	# Biome & Station Signature 3D Landforms
	if biome_id == "swhighlands":
		if station_id in ["pillars", "span"]:
			# Flanking freestanding Liesegang-banded sandstone towers outside the bare Watch Pillar core (`r > 105 m` from cam)
			var p_mesh := build_liesegang_pillar_mesh(11.5, 68.0, 901)
			for pi: int in range(6):
				var side_s := -1.0 if (pi % 2 == 0) else 1.0
				var dist_f := 115.0 + float(pi) * 38.0
				var lat_f := side_s * (68.0 + float(pi % 3) * 34.0)
				var wp2 := Vector2(cam_eye.x, cam_eye.z) + fwd2 * dist_f + right2 * lat_f
				var gy_p := _min_perimeter_y(sampler, wp2.x, wp2.y, 14.0)
				var pmi := MeshInstance3D.new()
				pmi.name = "LiesegangTower_%d" % pi
				pmi.mesh = p_mesh
				pmi.material_override = mats["liesegang_sandstone"]
				var h_sc := 0.78 + rng.next() * 0.64
				pmi.scale = Vector3(0.85 + rng.next() * 0.4, h_sc, 0.85 + rng.next() * 0.4)
				pmi.position = Vector3(wp2.x, gy_p - 4.0, wp2.y)
				pmi.rotation.y = rng.next() * TAU
				root.add_child(pmi)
				built += 1
		elif station_id == "rainwall":
			# Rain-fluted karst pinnacles & drowned lake snags
			var k_mesh := build_liesegang_pillar_mesh(7.5, 42.0, 917)
			for ki: int in range(5):
				var side_k := -1.0 if (ki % 2 == 0) else 1.0
				var kp2 := Vector2(cam_eye.x, cam_eye.z) + fwd2 * (88.0 + float(ki) * 32.0) + right2 * (side_k * (52.0 + float(ki) * 18.0))
				var gy_k := _min_perimeter_y(sampler, kp2.x, kp2.y, 9.0)
				var kmi := MeshInstance3D.new()
				kmi.mesh = k_mesh
				kmi.material_override = mats["karst_fold_limestone"]
				kmi.position = Vector3(kp2.x, gy_k - 3.0, kp2.y)
				kmi.rotation.y = float(ki) * 1.1
				root.add_child(kmi)
				built += 1
		elif station_id == "treeline":
			# High waterless megabreccia cirque headwall (`0` waterfalls, `0` running water!)
			var hw2 := Vector2(cx, cz) + fwd2 * 360.0
			_place_eroded_cordillera(root, sampler, hw2.x, hw2.y, 960.0, 310.0, 205.0, mats["mtn_megabreccia"], 931, look_yaw, true)
			built += 1
		elif station_id == "caverns":
			# Localized orange glow-tube & yellow cell-lamp clusters around collapse-doline cavern rim
			var gt_mesh := CylinderMesh.new()
			gt_mesh.top_radius = 0.09; gt_mesh.bottom_radius = 0.14; gt_mesh.height = 1.1; gt_mesh.radial_segments = 8
			for gi: int in range(14):
				var ga := float(gi) / 14.0 * TAU
				var gp := Vector2(cam_tgt.x, cam_tgt.z) + Vector2(cos(ga), sin(ga)) * (10.0 + rng.next() * 14.0)
				var gth := float(sampler.call("terrain_h", gp.x, gp.y))
				var gmi := MeshInstance3D.new()
				gmi.mesh = gt_mesh
				gmi.material_override = mats["swh_glow_orange" if (gi % 2 == 0) else "swh_cell_yellow"]
				gmi.position = Vector3(gp.x, gth + 0.35, gp.y)
				gmi.rotation = Vector3((rng.next() - 0.5) * 0.25, ga, (rng.next() - 0.5) * 0.25)
				root.add_child(gmi)
			built += 1

	elif biome_id == "swlowlands":
		if station_id == "gorge":
			# Stepped carbonate-shelf canyon bluff buttresses & weeping tufa spring alcove
			for bi: int in [-1, 1]:
				var bp := Vector2(cam_eye.x, cam_eye.z) + fwd2 * 155.0 + right2 * (float(bi) * 118.0)
				var bgy := _min_perimeter_y(sampler, bp.x, bp.y, 26.0)
				var bmi := MeshInstance3D.new()
				bmi.mesh = SwMountainRelief._build_mountain_massif(48.0, 52.0, 38.0, 945 + bi, false, false, false)
				bmi.material_override = mats["carbonate_shelf"]
				bmi.position = Vector3(bp.x, bgy - 2.0, bp.y)
				root.add_child(bmi)
				built += 1
			var sp_p := Vector2(cam_eye.x, cam_eye.z) + fwd2 * 128.0 + right2 * 64.0
			var sp_top := float(sampler.call("terrain_h", sp_p.x, sp_p.y)) + 16.0
			var sp_bot := maxf(float(sampler.call("water_h", sp_p.x, sp_p.y)), float(sampler.call("terrain_h", sp_p.x, sp_p.y)) - 1.0)
			OhFauna.build_station_waterfall(root, "TufaAlcoveSpringFall", Vector3(sp_p.x, sp_top, sp_p.y), Vector3(sp_p.x - right2.x * 8.0, sp_bot, sp_p.y - right2.y * 8.0), 4.5, 7.5, 10.0)
			built += 1

	elif biome_id == "nwlowlands":
		if station_id == "margins":
			# Fluted Pantanal/Llanos clay termite-mound islands scattered across dry floodplain rises
			var tm_mesh := build_fluted_termite_mound_mesh(961)
			var tm_xfs: Array[Transform3D] = []
			for ti: int in range(38):
				var tx := lerpf(bx.x + 22.0, bx.z - 22.0, rng.next())
				var tz := lerpf(bx.y + 22.0, bx.w - 22.0, rng.next())
				if Vector2(tx - cam_eye.x, tz - cam_eye.z).length() < 16.0:
					continue
				var tth := float(sampler.call("terrain_h", tx, tz))
				var twh := float(sampler.call("water_h", tx, tz))
				if twh > tth - 0.25:
					continue
				var tr := 1.1 + rng.next() * 1.3
				var th_m := 2.2 + rng.next() * 2.1
				var tgy := _min_perimeter_y(sampler, tx, tz, tr)
				tm_xfs.append(Transform3D(Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3(tr, th_m, tr)), Vector3(tx, tgy, tz)))
			if not tm_xfs.is_empty():
				var tmm := MultiMesh.new()
				tmm.transform_format = MultiMesh.TRANSFORM_3D
				tmm.mesh = tm_mesh
				tmm.instance_count = tm_xfs.size()
				for i2: int in tm_xfs.size():
					tmm.set_instance_transform(i2, tm_xfs[i2])
				var tmmi := MultiMeshInstance3D.new()
				tmmi.name = "PantanalTermiteMounds"
				tmmi.multimesh = tmm
				tmmi.material_override = mats["termite_red_clay"]
				root.add_child(tmmi)
				built += 1
		else:
			# Distant Inner Wall foothills across the northern lake basin
			var nw_far := Vector2(cx, cz) + fwd2 * 820.0
			_place_eroded_cordillera(root, sampler, nw_far.x, nw_far.y, 1450.0, 380.0, 220.0, mats["mtn_megabreccia"], 967, look_yaw, true)
			built += 1

	elif biome_id == "nhighlands":
		if station_id == "alpine":
			# Towering shattered-megabreccia snow-couloir cirque headwall embracing the proglacial cirque tarn!
			var cirq_p := Vector2(cam_tgt.x, cam_tgt.z) + fwd2 * 285.0
			_place_eroded_cordillera(root, sampler, cirq_p.x, cirq_p.y, 980.0, 320.0, 215.0, mats["mtn_megabreccia"], 971, look_yaw, true)
			built += 1
		elif station_id == "oldgrowth":
			# Distant Inner Wall snow-couloir divide rising behind the old-growth crag waterfall
			var og_p := Vector2(cam_tgt.x, cam_tgt.z) + fwd2 * 640.0
			_place_eroded_cordillera(root, sampler, og_p.x, og_p.y, 1320.0, 360.0, 240.0, mats["mtn_megabreccia"], 977, look_yaw, true)
			built += 1
		elif station_id == "montane":
			# Rounded Sierra-style jointed sandstone slickrock dome on flank
			var dm_p := Vector2(cam_eye.x, cam_eye.z) + fwd2 * 215.0 + right2 * 115.0
			var dm_y := _min_perimeter_y(sampler, dm_p.x, dm_p.y, 44.0)
			var dmi := MeshInstance3D.new()
			dmi.name = "SandstoneExfoliationDome"
			dmi.mesh = SwMountainRelief._build_mountain_massif(62.0, 44.0, 52.0, 981, false, false, false)
			dmi.material_override = mats["slickrock_dome"]
			dmi.position = Vector3(dm_p.x, dm_y - 2.0, dm_p.y)
			root.add_child(dmi)
			built += 1
		elif station_id == "bogs":
			# Raised-bog sphagnum hummock cushions around dry mire margins
			var hm_mesh := SphereMesh.new()
			hm_mesh.radius = 1.25; hm_mesh.height = 1.05; hm_mesh.radial_segments = 12; hm_mesh.rings = 6
			var hm_xfs: Array[Transform3D] = []
			for hi: int in range(54):
				var hx := lerpf(bx.x + 18.0, bx.z - 18.0, rng.next())
				var hz := lerpf(bx.y + 18.0, bx.w - 18.0, rng.next())
				var hth := float(sampler.call("terrain_h", hx, hz))
				var hwh := float(sampler.call("water_h", hx, hz))
				if hwh > hth - 0.12 or Vector2(hx - cam_eye.x, hz - cam_eye.z).length() < 10.0:
					continue
				var sc_h := 0.75 + rng.next() * 1.15
				hm_xfs.append(Transform3D(Basis(Vector3.UP, rng.next() * TAU).scaled(Vector3(sc_h, sc_h * 0.52, sc_h * 0.9)), Vector3(hx, hth - 0.08, hz)))
			if not hm_xfs.is_empty():
				var hmm := MultiMesh.new()
				hmm.transform_format = MultiMesh.TRANSFORM_3D
				hmm.mesh = hm_mesh
				hmm.instance_count = hm_xfs.size()
				for i3: int in hm_xfs.size():
					hmm.set_instance_transform(i3, hm_xfs[i3])
				var hmmi := MultiMeshInstance3D.new()
				hmmi.name = "SphagnumBogHummocks"
				hmmi.multimesh = hmm
				hmmi.material_override = mats["sphagnum_dome"]
				root.add_child(hmmi)
				built += 1

	elif biome_id == "shighlands":
		if station_id in ["cloud", "conifers", "fellfield"]:
			# Signature Right-Handed (+1) Helical Granite Tor (`Whorl Stone` / `Coil Stone` / `Whorl Crown`)
			var tor_r := 18.0 if station_id != "fellfield" else 28.0
			var tor_h := 32.0 if station_id != "fellfield" else 56.0
			var tor_p := Vector2(cam_eye.x, cam_eye.z) + fwd2 * 112.0 + right2 * 54.0
			var tor_y := _min_perimeter_y(sampler, tor_p.x, tor_p.y, tor_r)
			var tmi := MeshInstance3D.new()
			tmi.name = "RightSpiralGraniteTor"
			tmi.mesh = build_right_spiral_tor_mesh(tor_r, tor_h, 2.4, 991)
			tmi.material_override = mats["spiral_granite"]
			tmi.position = Vector3(tor_p.x, tor_y - 1.5, tor_p.y)
			root.add_child(tmi)
			built += 1

		if station_id == "cloud":
			# Permanent `1,250 m` billowing white cloud-sea north of the southern Inner Wall scarp (`z < bx.y - 120`)
			var c_plane := PlaneMesh.new()
			c_plane.size = Vector2(3600.0, 2200.0)
			c_plane.subdivide_width = 72
			c_plane.subdivide_depth = 48
			var cmi := MeshInstance3D.new()
			cmi.name = "UndercastHyperjungleCloudSea"
			cmi.mesh = c_plane
			cmi.material_override = mats["cloud_sea_billow"]
			var rim_y := float(sampler.call("terrain_h", cx, bx.y + 24.0))
			cmi.position = Vector3(cx, rim_y - 115.0, bx.y - 1180.0)
			cmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			root.add_child(cmi)
			built += 1

		if station_id == "fellfield":
			# High glaciated divide cirque range + curving-crevasse blue-ice glacier snout & right-handed frost stone spirals!
			var ff_p := Vector2(cam_tgt.x, cam_tgt.z) + fwd2 * 270.0
			_place_eroded_cordillera(root, sampler, ff_p.x, ff_p.y, 960.0, 320.0, 210.0, mats["mtn_shigh_granite"], 995, look_yaw, true)
			_build_right_stone_spirals(root, sampler, cam_eye + Vector3(fwd2.x * 34.0, 0.0, fwd2.y * 34.0), mats["spiral_granite"], 7, 18.0, 1003)
			built += 2
		elif station_id == "ordeal":
			# Towering dark 9.5 km Godthrone shield-wall silhouette looming to the SE (`+X, +Z`) + frost-sorted stone spirals!
			var gt_dir := Vector2(0.72, 0.69).normalized()
			var gt_pos := Vector2(cx, cz) + gt_dir * 1050.0
			var gt_yaw := atan2(-gt_dir.x, -gt_dir.y)
			_place_eroded_cordillera(root, sampler, gt_pos.x, gt_pos.y, 2200.0, 560.0, 460.0, mats["mtn_godthrone_wall"], 1009, gt_yaw, true)
			_build_right_stone_spirals(root, sampler, cam_eye + Vector3(fwd2.x * 32.0, 0.0, fwd2.y * 32.0), mats["ablaq_basalt"], 8, 22.0, 1013)
			built += 2
		elif station_id == "shumar":
			# Stepped natural *ablaq* alternating dark-basalt & pale-limestone gorge shelves
			for si3: int in range(3):
				var sp3 := Vector2(cam_eye.x, cam_eye.z) + fwd2 * (120.0 + float(si3) * 45.0) + right2 * (78.0 if (si3 % 2 == 0) else -82.0)
				var sgy3 := _min_perimeter_y(sampler, sp3.x, sp3.y, 18.0)
				for tier_i: int in range(4):
					var disc := MeshInstance3D.new()
					var cm := CylinderMesh.new()
					cm.top_radius = 18.0 - float(tier_i) * 3.2
					cm.bottom_radius = cm.top_radius + 1.8
					cm.height = 4.6
					cm.radial_segments = 14
					disc.mesh = cm
					disc.material_override = mats["ablaq_basalt" if (tier_i % 2 == 0) else "ablaq_limestone"]
					disc.position = Vector3(sp3.x, sgy3 + float(tier_i) * 4.4, sp3.y)
					root.add_child(disc)
				built += 1

	stats["landforms_built"] = built


static func _build_right_stone_spirals(
	parent: Node3D,
	sampler: RefCounted,
	center_w: Vector3,
	mat: Material,
	n_spirals: int,
	spread_r: float,
	seed_i: int
) -> void:
	## Right-handed (`+1` counter-clockwise outward Archimedes spiral) frost-sorted periglacial cobble spirals
	## (`shighlands/fellfield` & `shighlands/ordeal`).
	var rng := KRand.Stream.new(seed_i)
	var cob_mesh := SwMountainRelief._build_angular_boulder_mesh(seed_i + 17)
	var xfs: Array[Transform3D] = []
	for si: int in range(n_spirals):
		var a0 := float(si) / float(n_spirals) * TAU + rng.next() * 0.4
		var rr := 4.0 + rng.next() * spread_r
		var sx := center_w.x + cos(a0) * rr
		var sz := center_w.z + sin(a0) * rr
		var th0 := float(sampler.call("terrain_h", sx, sz))
		var wh0 := float(sampler.call("water_h", sx, sz))
		if not is_finite(th0) or wh0 > th0 - 0.15:
			continue
		var max_r := 1.6 + rng.next() * 1.4
		var stones := 26
		for k: int in range(stones):
			var u := float(k) / float(stones - 1)
			# Right-handed (+1) outward spiral: theta increases CCW (`+`) with radius
			var th_ang := a0 + u * 2.35 * TAU
			var rad := 0.22 + u * max_r
			var px := sx + cos(th_ang) * rad
			var pz := sz + sin(th_ang) * rad
			var py := float(sampler.call("terrain_h", px, pz))
			var cs := 0.14 + u * 0.22
			xfs.append(Transform3D(Basis(Vector3.UP, th_ang).scaled(Vector3(cs * 1.2, cs * 0.65, cs)), Vector3(px, py + cs * 0.18, pz)))
	if not xfs.is_empty():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = cob_mesh
		mm.instance_count = xfs.size()
		for i: int in xfs.size():
			mm.set_instance_transform(i, xfs[i])
		var mmi := MultiMeshInstance3D.new()
		mmi.name = "RightHandedPeriglacialStoneSpirals"
		mmi.multimesh = mm
		mmi.material_override = mat
		parent.add_child(mmi)
