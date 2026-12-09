class_name MavsRefugeMaterials
extends RefCounted
## True 1:1 World-Metre PBR Material Library, Iridescent Hypertree Bark Shaders, Tribal Livery Palettes,
## Bioluminescent Glow-Fungus Lanterns & Canonical `Tł'aai` (`lore/tongues-of-krator.html` `KR.riders`)
## Normal-Mapped Carved Wood / Bronze Plaque Generator for Godot-Native Mav's Refuge (`Maabin Erepyuj`).
##
## Hard Invariants (`GODOT-LOOK-PLAN` + `godot-worldbuilding` pitfalls §6, §7, §14, §18):
##   - Zero untextured surfaces: every material binds real `albedo` + `normal` + `roughness` maps.
##   - Zero `pow(abs(n), vec3(k))` SPIR-V NaN fireflies: triplanar weights use pure multiplication `n2*n2*n2`.
##   - Zero opaque `ALPHA` writes: cutout foliage uses dedicated `ALPHA_SCISSOR_THRESHOLD`.
##   - Zero English text in-world: 100% canonical `Tł'aai` strokes (`ZB` + 4 Rider additions + 3-talon sign),
##     plus Yuni gate-capitals strictly inside the fenced Yuni Geomancer oil enclave.

var mats: Dictionary = {}
var tex_cache: Dictionary = {}
var decal_tex: Dictionary = {}
var _plaque_cache: Dictionary = {}
var _rain_ripple_mat: ShaderMaterial = null

var _world_pbr_shader: Shader = null
var _uv_pbr_shader: Shader = null
var _irid_bark_shader: Shader = null
var _ghost_bark_shader: Shader = null
var _jungle_terrain_shader: ShaderMaterial = null
var _lit_window_warm: ShaderMaterial = null
var _lit_window_cool: ShaderMaterial = null
var _lit_window_occupancy: ShaderMaterial = null

# Canonical Izani + Beast Rider (`Tł'aai`) vector stroke alphabet (`lore/tongues-of-krator.html` lines 5223-5315, cell 68x92)
const TLAAI_BASE_STROKES := {
	"a": [[[10,70,22,10],[22,10,38,10],[38,10,50,70]], [[16,44,44,44]]],
	"b": [[[14,10,14,70],[14,70,42,70],[42,70,50,62],[50,62,50,48],[50,48,42,40],[42,40,14,40]], [[14,10,38,10],[38,10,44,18],[44,18,44,32],[44,32,38,40]]],
	"ch":[[[48,10,18,10],[18,10,10,18],[10,18,10,62],[10,62,18,70],[18,70,48,70]], [[28,26,28,54],[28,54,42,54]]],
	"d": [[[12,10,12,70],[12,70,38,70],[38,70,50,58],[50,58,50,22],[50,22,38,10],[38,10,12,10]]],
	"e": [[[46,10,12,10],[12,10,12,70],[12,70,46,70]], [[12,40,34,40]]],
	"f": [[[12,70,12,10],[12,10,46,10]], [[12,36,36,36],[36,36,36,48]]],
	"g": [[[48,18,40,10],[40,10,18,10],[18,10,10,18],[10,18,10,62],[10,62,18,70],[18,70,48,70],[48,70,48,42],[48,42,30,42]]],
	"h": [[[12,10,12,70]], [[48,10,48,70]], [[12,44,48,36]]],
	"i": [[[22,10,38,10]], [[30,10,30,70]], [[22,70,38,70]]],
	"j": [[[20,10,48,10]], [[38,10,38,60],[38,60,28,70],[28,70,12,64]]],
	"k": [[[12,10,12,70]], [[46,10,12,44]], [[24,34,48,70]]],
	"l": [[[12,10,12,70],[12,70,48,70],[48,70,48,60]]],
	"m": [[[8,70,8,10],[8,10,30,40],[30,40,52,10],[52,10,52,70]]],
	"n": [[[12,70,12,10],[12,10,48,70],[48,70,48,10]]],
	"ñ": [[[12,70,12,10],[12,10,48,70],[48,70,48,10]], [[10,4,22,-2],[22,-2,36,4],[36,4,50,-2]]],
	"o": [[[22,10,38,10],[38,10,50,22],[50,22,50,58],[50,58,38,70],[38,70,22,70],[22,70,10,58],[10,58,10,22],[10,22,22,10]]],
	"p": [[[12,70,12,10],[12,10,42,10],[42,10,50,18],[50,18,50,34],[50,34,42,42],[42,42,12,42]]],
	"q": [[[22,10,38,10],[38,10,50,22],[50,22,50,58],[50,58,38,70],[38,70,22,70],[22,70,10,58],[10,58,10,22],[10,22,22,10]], [[30,54,30,80]]],
	"r": [[[12,70,12,10],[12,10,42,10],[42,10,50,18],[50,18,50,32],[50,32,42,40],[42,40,12,40]], [[30,40,50,70]]],
	"rr":[[[12,70,12,10],[12,10,42,10],[42,10,50,18],[50,18,50,32],[50,32,42,40],[42,40,12,40]], [[30,40,50,70]], [[22,40,22,70]]],
	"s": [[[48,10,18,10],[18,10,10,18],[10,18,10,32],[10,32,18,40],[18,40,42,40],[42,40,50,48],[50,48,50,62],[50,62,42,70],[42,70,10,70]]],
	"t": [[[8,10,52,10]], [[30,10,30,70]], [[22,70,38,70]]],
	"u": [[[12,10,12,58],[12,58,24,70],[24,70,36,70],[36,70,48,58],[48,58,48,10]]],
	"v": [[[8,10,30,70],[30,70,52,10]]],
	"x": [[[10,10,50,70]], [[50,10,10,70]], [[18,40,42,40]]],
	"y": [[[8,10,30,40],[52,10,30,40]], [[30,40,30,70]]],
	"z": [[[10,10,50,10],[50,10,10,70],[10,70,50,70]], [[20,40,40,40]]],
}

const TLAAI_KEYS: Array[String] = [
	"kh", "sh", "ch", "rr", "ñ", "ł", "ö", "ü", "ą", "ę", "į", "ǫ", "ų",
	"a", "b", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u", "v", "x", "y", "z",
]
const TLAAI_NASAL := {"ą": "a", "ę": "e", "į": "i", "ǫ": "o", "ų": "u"}


func build_all(repo_root: String) -> void:
	_world_pbr_shader = _build_world_pbr_shader()
	_uv_pbr_shader = _build_uv_pbr_shader()
	_irid_bark_shader = _build_irid_bark_shader()
	_ghost_bark_shader = _build_ghost_bark_shader()

	var mr_dir: String = repo_root + "/settlements/mavs-refuge/tex"
	var mr_fams: Dictionary = _read_fams(mr_dir)
	var br_dir: String = repo_root + "/kits/beast-riders/tex"
	var br_fams: Dictionary = _read_fams(br_dir)
	var hj_dir: String = repo_root + "/biomes/hyperjungle/tex"
	var hj_fams: Dictionary = _read_fams(hj_dir)
	var ls_dir: String = repo_root + "/settlements/longsong/tex"
	var ls_fams: Dictionary = _read_fams(ls_dir)
	var lo_dir: String = repo_root + "/settlements/locus/tex"
	var lo_fams: Dictionary = _read_fams(lo_dir)
	var cat_dir: String = repo_root + "/kits/catalog/tex"
	var cat_fams: Dictionary = _read_fams(cat_dir)
	var hy_dir: String = repo_root + "/kits/hayrant/tex"
	var hy_fams: Dictionary = _read_fams(hy_dir)

	mats["_mr_dir"] = mr_dir
	mats["_mr_fams"] = mr_fams
	mats["_ls_dir"] = ls_dir
	mats["_ls_fams"] = ls_fams

	# 1. Core Canopy Structural Materials (`05-palette.js` calibrated to linear space over normalized `pack.json` albedos!)
	# `PAL.plank` (`0x9a7a52` / `0x8a6c48`), `PAL.timber` (`0x5e4630` / `0x4e3a28`), `PAL.wall` (`0xb89a6c`), `PAL.wallDark` (`0x6e5238`)
	mats["plank"]         = _make_world_pbr(mr_dir, mr_fams, "plank",   Vector2(2.80, 2.80), Vector3(0.42, 0.27, 0.13), false, 0.0, 0.96, 0.14)
	mats["plank_dark"]    = _make_world_pbr(mr_dir, mr_fams, "plank",   Vector2(2.40, 2.40), Vector3(0.24, 0.15, 0.075), false, 0.0, 1.00, 0.12)
	mats["plank_warm"]    = _make_world_pbr(mr_dir, mr_fams, "plank",   Vector2(2.60, 2.60), Vector3(0.52, 0.34, 0.16), false, 0.0, 0.92, 0.12)
	mats["timber"]        = _make_world_pbr(mr_dir, mr_fams, "timber",  Vector2(2.00, 3.40), Vector3(0.30, 0.18, 0.09), false, 0.0, 1.00, 0.10)
	mats["timber_dark"]   = _make_world_pbr(mr_dir, mr_fams, "timber",  Vector2(1.80, 3.00), Vector3(0.16, 0.095, 0.048), false, 0.0, 1.05, 0.10)
	mats["timber_red"]    = _make_world_pbr(mr_dir, mr_fams, "timber",  Vector2(1.80, 2.80), Vector3(0.46, 0.08, 0.055), false, 0.0, 0.95, 0.08)
	mats["wall_cane"]     = _make_world_pbr(mr_dir, mr_fams, "wall",    Vector2(2.80, 2.80), Vector3(0.56, 0.38, 0.19), false, 0.0, 0.92, 0.12)
	mats["wall_dark"]     = _make_world_pbr(mr_dir, mr_fams, "wall",    Vector2(2.60, 2.60), Vector3(0.26, 0.15, 0.075), false, 0.0, 0.96, 0.10)
	mats["wall_reed"]     = _make_world_pbr(br_dir, br_fams, "reed",    Vector2(2.20, 2.20), Vector3(0.54, 0.42, 0.22), false, 0.0, 0.92, 0.10)
	mats["rope"]          = _make_world_pbr(mr_dir, mr_fams, "rope",    Vector2(0.55, 0.55), Vector3(0.56, 0.44, 0.23), false, 0.0, 1.05, 0.06, 0.018)
	mats["thatch_warm"]   = _make_world_pbr(mr_dir, mr_fams, "thatch",  Vector2(2.50, 2.50), Vector3(0.56, 0.42, 0.17), false, 0.0, 1.00, 0.14, 0.036)
	mats["thatch_palm"]   = _make_world_pbr(mr_dir, mr_fams, "thatch",  Vector2(2.30, 2.30), Vector3(0.36, 0.44, 0.16), false, 0.0, 1.00, 0.14, 0.036)
	mats["thatch_soffit"] = _make_world_pbr(mr_dir, mr_fams, "thatch",  Vector2(2.40, 2.40), Vector3(0.34, 0.24, 0.10), false, 0.0, 1.05, 0.12, 0.032)
	mats["shingle_warm"]  = _make_world_pbr(mr_dir, mr_fams, "shingle", Vector2(2.00, 2.00), Vector3(0.34, 0.23, 0.13), false, 0.0, 1.00, 0.12, 0.042)
	mats["shingle_mahogany"]= _make_world_pbr(mr_dir, mr_fams, "shingle",Vector2(1.85, 1.85), Vector3(0.36, 0.145, 0.075), false, 0.02, 0.96, 0.12, 0.044)
	mats["mahogany_rich"] = _make_world_pbr(cat_dir, cat_fams, "mahogany", Vector2(1.90, 2.80), Vector3(0.40, 0.15, 0.078), false, 0.04, 0.86, 0.10, 0.034)
	mats["lacquer_crimson"]= _make_world_pbr(cat_dir, cat_fams, "lacquer", Vector2(1.60, 1.60), Vector3(0.56, 0.085, 0.065), false, 0.08, 0.72, 0.06, 0.028)
	mats["lacquer_deep"]  = _make_world_pbr(cat_dir, cat_fams, "lacquer", Vector2(1.60, 1.60), Vector3(0.34, 0.048, 0.045), false, 0.06, 0.76, 0.06, 0.028)
	mats["jade_emerald"]  = _make_world_pbr(cat_dir, cat_fams, "malachite",Vector2(1.50, 1.50), Vector3(0.08, 0.38, 0.22), false, 0.14, 0.78, 0.08, 0.028)
	mats["tarwood_ebony"] = _make_world_pbr(hy_dir, hy_fams, "tarwood",   Vector2(1.80, 2.60), Vector3(0.075, 0.058, 0.048), false, 0.02, 0.94, 0.08, 0.028)
	mats["formline_frieze"] = _build_formline_mat(cat_dir, cat_fams, mr_dir, mr_fams, false)
	mats["formline_gable"]  = _build_formline_mat(cat_dir, cat_fams, mr_dir, mr_fams, true)
	mats["shingle_emerald"]= _make_world_pbr(mr_dir, mr_fams, "shingle",Vector2(1.80, 1.80), Vector3(0.08, 0.32, 0.20), false, 0.08, 1.00, 0.10, 0.042)
	mats["shingle_slate"] = _make_world_pbr(mr_dir, mr_fams, "shingle", Vector2(1.90, 1.90), Vector3(0.20, 0.24, 0.30), false, 0.04, 1.00, 0.10, 0.042)
	mats["silk_canopy"]   = _make_world_pbr(br_dir, br_fams, "linen",   Vector2(1.80, 1.80), Vector3(0.76, 0.74, 0.70), false, 0.04, 0.78, 0.06, 0.0)
	mats["spider_web"]    = _make_spider_web_mat(br_dir, br_fams)
	mats["silk_cocoon"]   = _make_world_pbr(br_dir, br_fams, "linen",   Vector2(1.10, 1.10), Vector3(0.86, 0.90, 0.94), false, 0.05, 0.92, 0.08, 0.0)
	mats["crop_leaf"]     = _make_world_pbr(mr_dir, mr_fams, "leafy",   Vector2(2.10, 2.10), Vector3(0.14, 0.34, 0.065), false, 0.0, 0.95, 0.14, 0.0)
	mats["rock_gorge"]    = _make_world_pbr(mr_dir, mr_fams, "rock",    Vector2(4.20, 4.20), Vector3(0.32, 0.27, 0.22), false, 0.0, 1.12, 0.16, 0.110)
	mats["rock_wet"]      = _make_world_pbr(mr_dir, mr_fams, "rock",    Vector2(3.20, 3.20), Vector3(0.14, 0.12, 0.10), false, 0.06, 1.15, 0.12, 0.110)
	mats["sandstone_hearth"]= _make_world_pbr(br_dir, br_fams, "sandstone", Vector2(1.92, 1.92), Vector3(0.48, 0.28, 0.17), false, 0.0, 0.98, 0.10, 0.065)

	# 2. Four Hypertree Bark Materials (`05-palette.js` + Ghostwood birch lenticel flecks + desaturated Prism Gum!)
	mats["bark_ironbark"] = _make_world_pbr(mr_dir, mr_fams, "bark0", Vector2(10.0, 18.0), Vector3(0.42, 0.16, 0.085), false, 0.0, 1.20, 0.16, 0.0)
	mats["bark_ghostwood"]= _make_ghost_bark_mat(mr_dir, mr_fams)
	mats["bark_prismgum"] = _make_prism_bark_mat(mr_dir, mr_fams)
	mats["bark_baobab"]   = _make_world_pbr(mr_dir, mr_fams, "bark3", Vector2(10.0, 12.0), Vector3(0.48, 0.37, 0.26), false, 0.0, 1.22, 0.15, 0.0)
	mats["bark_deadwood"] = _make_world_pbr(mr_dir, mr_fams, "bark0", Vector2(6.0, 10.0),  Vector3(0.24, 0.16, 0.10), false, 0.0, 1.18, 0.16, 0.0)
	mats["bark_mahogany"] = _make_world_pbr(hj_dir, hj_fams, "bark4", Vector2(4.5, 7.0),   Vector3(0.34, 0.17, 0.095), false, 0.0, 1.15, 0.15, 0.0)
	mats["bark_banyan"]   = _make_world_pbr(hj_dir, hj_fams, "figbark", Vector2(4.0, 6.5), Vector3(0.36, 0.31, 0.23), false, 0.0, 1.12, 0.14, 0.0)
	mats["bark_cecropia"] = _make_world_pbr(hj_dir, hj_fams, "limb",  Vector2(2.6, 3.4),   Vector3(0.46, 0.40, 0.32), false, 0.0, 1.05, 0.12, 0.0)
	mats["bark_bamboo"]   = _make_world_pbr(hj_dir, hj_fams, "howlculm", Vector2(0.85, 1.25), Vector3(0.22, 0.42, 0.11), false, 0.0, 0.85, 0.06, 0.0)

	# 3. Species-Authentic Canopy, Dual-Tone Iridescent Prism Gum, Racemes, Pods & Multi-Species Hyperjungle Flora (`60-trees.js` + `62-jungle.js`)
	mats["foliage_ironbark"]  = _make_foliage_mat(hj_dir, hj_fams, "leaf0", mr_dir, mr_fams, Vector3(0.032, 0.115, 0.038), false, 0.28)
	mats["foliage_ghostwood"] = _make_foliage_mat(hj_dir, hj_fams, "leaf1", mr_dir, mr_fams, Vector3(0.36, 0.52, 0.085), false, 0.34)
	mats["foliage_prismgum"]  = _make_foliage_mat(hj_dir, hj_fams, "leaf2", mr_dir, mr_fams, Vector3(0.055, 0.38, 0.18), true, 0.32)
	mats["foliage_baobab"]    = _make_foliage_mat(hj_dir, hj_fams, "leaf3", mr_dir, mr_fams, Vector3(0.115, 0.24, 0.045), false, 0.26)
	mats["foliage_mahogany"]  = _make_foliage_mat(hj_dir, hj_fams, "leaf4", mr_dir, mr_fams, Vector3(0.048, 0.165, 0.038), false, 0.24)
	mats["foliage_banyan"]    = _make_foliage_mat(hj_dir, hj_fams, "leaf0", mr_dir, mr_fams, Vector3(0.036, 0.135, 0.042), false, 0.22)
	mats["foliage_cecropia"]  = _make_foliage_mat(hj_dir, hj_fams, "leaf5", mr_dir, mr_fams, Vector3(0.115, 0.285, 0.055), false, 0.26)
	mats["foliage_bamboo"]    = _make_foliage_mat(hj_dir, hj_fams, "howlleaf", mr_dir, mr_fams, Vector3(0.145, 0.34, 0.068), false, 0.30)
	mats["foliage_banana"]    = _make_foliage_mat(hj_dir, hj_fams, "leaf1", mr_dir, mr_fams, Vector3(0.125, 0.32, 0.048), false, 0.25)
	mats["foliage_bromeliad"] = _make_bromeliad_mat(hj_dir, hj_fams, mr_dir, mr_fams)
	mats["foliage_raceme"]    = _make_raceme_mat(hj_dir, hj_fams, mr_dir, mr_fams)
	mats["baobab_pod"]        = _make_baobab_pod_mat(mr_dir, mr_fams)
	mats["subcanopy_dome"]    = _make_subcanopy_dome_mat(mr_dir, mr_fams)
	mats["far_canopy_blob"]   = _make_far_canopy_mat(mr_dir, mr_fams)
	mats["foliage_palm"]      = _make_foliage_mat(hj_dir, hj_fams, "frond", mr_dir, mr_fams, Vector3(0.085, 0.24, 0.052), false, 0.22)
	mats["foliage_understory"]= _make_foliage_mat(hj_dir, hj_fams, "under", mr_dir, mr_fams, Vector3(0.055, 0.18, 0.042), false, 0.18)
	mats["foliage_aroid"]     = _make_foliage_mat(hj_dir, hj_fams, "under1", mr_dir, mr_fams, Vector3(0.072, 0.22, 0.055), false, 0.20)
	mats["foliage_liana"]     = _make_foliage_mat(hj_dir, hj_fams, "hang",  mr_dir, mr_fams, Vector3(0.068, 0.17, 0.048), false, 0.36)
	mats["foliage_liana_alt"] = _make_foliage_mat(hj_dir, hj_fams, "hang1", mr_dir, mr_fams, Vector3(0.088, 0.21, 0.052), false, 0.36)
	mats["moss_cushion"]      = _make_world_pbr(mr_dir, mr_fams, "leafy", Vector2(2.4, 2.4), Vector3(0.085, 0.20, 0.052), false, 0.0, 0.95, 0.16, 0.0)
	mats["bracket_fungus"]    = _make_world_pbr(hj_dir, hj_fams, "fungus", Vector2(1.2, 1.2), Vector3(0.46, 0.28, 0.18), false, 0.0, 0.95, 0.14, 0.0)
	_rain_ripple_mat          = _make_rain_ripple_mat()
	mats["rain_ripple_surface"] = _rain_ripple_mat
	_build_decal_stain_textures()

	# 4. Tribal Trademark Accents, Woven Tapestries & Banners (`LORE.md §6.6`)
	mats["gilt_bronze"]           = _make_world_pbr(ls_dir, ls_fams, "gilt",    Vector2(1.20, 1.20), Vector3(1.04, 0.84, 0.40), false, 0.88, 0.95, 0.04)
	mats["bone_ivory"]            = _make_world_pbr(hj_dir, hj_fams, "bonewood",Vector2(1.40, 1.40), Vector3(0.96, 0.91, 0.80), false, 0.00, 0.80, 0.05)
	mats["trim_quetzal_emerald"]  = _make_world_pbr(ls_dir, ls_fams, "gilt",    Vector2(1.30, 1.30), Vector3(0.18, 0.74, 0.50), false, 0.55, 0.90, 0.04)
	mats["trim_wingclaw_ochre"]   = _make_world_pbr(br_dir, br_fams, "timber",  Vector2(1.50, 1.50), Vector3(0.92, 0.56, 0.22), false, 0.05, 0.90, 0.05)
	mats["trim_dragonfly_teal"]   = _make_world_pbr(ls_dir, ls_fams, "gilt",    Vector2(1.30, 1.30), Vector3(0.20, 0.76, 0.82), false, 0.42, 0.88, 0.04)
	mats["trim_nightwing_indigo"] = _make_world_pbr(br_dir, br_fams, "timber",  Vector2(1.50, 1.50), Vector3(0.28, 0.32, 0.62), false, 0.08, 0.90, 0.05)
	mats["trim_spider_pearl"]     = _make_world_pbr(br_dir, br_fams, "linen",   Vector2(1.40, 1.40), Vector3(0.92, 0.96, 1.04), false, 0.12, 0.80, 0.04)
	mats["trim_raptor_crimson"]   = _make_world_pbr(br_dir, br_fams, "timber",  Vector2(1.50, 1.50), Vector3(0.76, 0.16, 0.16), false, 0.05, 0.90, 0.05)
	mats["trim_staghorn_amber"]   = _make_world_pbr(ls_dir, ls_fams, "gilt",    Vector2(1.40, 1.40), Vector3(0.84, 0.48, 0.16), false, 0.35, 0.90, 0.04)
	mats["trim_threehorn_ochre"]  = _make_world_pbr(br_dir, br_fams, "hide",    Vector2(1.50, 1.50), Vector3(0.86, 0.64, 0.32), false, 0.00, 0.90, 0.05)
	mats["trim_mammoth_magenta"]  = _make_world_pbr(br_dir, br_fams, "pelt",    Vector2(1.20, 1.20), Vector3(0.86, 0.28, 0.56), false, 0.00, 0.95, 0.05)
	mats["trim_crawler_ironwood"] = _make_world_pbr(lo_dir, lo_fams, "metal",   Vector2(1.40, 1.40), Vector3(0.46, 0.38, 0.30), false, 0.68, 0.95, 0.05)

	mats["banner_quetzal"]     = _make_uv_pbr(br_dir, br_fams, "jacquard", Vector2(1.0, 2.0), Vector3(0.16, 0.72, 0.46), false, 0.05, 0.85)
	mats["banner_wingclaw"]    = _make_uv_pbr(br_dir, br_fams, "navajo",   Vector2(1.0, 2.0), Vector3(0.94, 0.56, 0.20), false, 0.00, 0.85)
	mats["banner_dragonfly"]   = _make_uv_pbr(br_dir, br_fams, "brClothB", Vector2(1.0, 2.0), Vector3(0.22, 0.78, 0.84), false, 0.04, 0.85)
	mats["banner_nightwing"]   = _make_uv_pbr(br_dir, br_fams, "brClothC", Vector2(1.0, 2.0), Vector3(0.32, 0.30, 0.68), false, 0.00, 0.85)
	mats["banner_spider"]      = _make_uv_pbr(br_dir, br_fams, "linen",    Vector2(1.0, 2.0), Vector3(0.88, 0.96, 1.04), false, 0.06, 0.80)
	mats["banner_raptor"]      = _make_uv_pbr(br_dir, br_fams, "navajo",   Vector2(1.0, 2.0), Vector3(0.82, 0.18, 0.16), false, 0.00, 0.85)
	mats["banner_tiger"]       = _make_uv_pbr(br_dir, br_fams, "pelt",     Vector2(1.0, 2.0), Vector3(0.96, 0.88, 0.78), false, 0.00, 0.90)
	mats["banner_staghorn"]    = _make_uv_pbr(br_dir, br_fams, "brClothA", Vector2(1.0, 2.0), Vector3(0.86, 0.52, 0.18), false, 0.00, 0.85)
	mats["banner_threehorn"]   = _make_uv_pbr(br_dir, br_fams, "navajo",   Vector2(1.0, 2.0), Vector3(0.88, 0.68, 0.26), false, 0.00, 0.85)
	mats["banner_mammoth"]     = _make_uv_pbr(br_dir, br_fams, "pelt",     Vector2(1.0, 2.0), Vector3(0.86, 0.30, 0.58), false, 0.00, 0.90)
	mats["banner_longcrawler"] = _make_uv_pbr(br_dir, br_fams, "brClothD", Vector2(1.0, 2.0), Vector3(0.76, 0.44, 0.22), false, 0.00, 0.85)
	mats["banner_izani_quetzal"] = _make_uv_pbr(br_dir, br_fams, "jacquard", Vector2(1.0, 2.0), Vector3(0.58, 0.12, 0.11), false, 0.08, 0.82)
	mats["awning_striped_warm"]  = _make_uv_pbr(br_dir, br_fams, "navajo",   Vector2(1.6, 1.2), Vector3(0.84, 0.32, 0.18), false, 0.00, 0.86)
	mats["awning_striped_jade"]  = _make_uv_pbr(br_dir, br_fams, "jacquard", Vector2(1.6, 1.2), Vector3(0.14, 0.56, 0.38), false, 0.02, 0.86)

	# 5. Longsong-Grade Interior Materials & Swinging Object-UV Doors (`pitfalls.md §6-§7`)
	mats["door_wood_uv"]    = _make_uv_pbr(ls_dir, ls_fams, "wood", Vector2(2.20, 3.20), Vector3(0.20, 0.085, 0.034), true, 0.0, 1.0, Vector2.ZERO, 0.024)
	mats["door_carved_uv"]  = _make_uv_pbr(ls_dir, ls_fams, "wood", Vector2(2.40, 3.40), Vector3(0.32, 0.120, 0.045), true, 0.0, 1.0, Vector2.ZERO, 0.024)
	mats["rug_navajo"]      = _make_uv_pbr(br_dir, br_fams, "navajo", Vector2(1.0, 1.0), Vector3(1.02, 0.94, 0.88), false, 0.0, 0.95)
	mats["rug_crimson"]     = _make_uv_pbr(ls_dir, ls_fams, "rug",    Vector2(1.0, 1.0), Vector3(1.06, 0.92, 0.88), false, 0.0, 1.0)
	mats["rug_emerald"]     = _make_uv_pbr(ls_dir, ls_fams, "rug",    Vector2(1.0, 1.0), Vector3(0.72, 1.06, 0.88), false, 0.0, 1.0)
	mats["pelt_throw"]      = _make_uv_pbr(br_dir, br_fams, "pelt",   Vector2(1.0, 1.0), Vector3(0.96, 0.92, 0.86), false, 0.0, 0.95)
	mats["books_scrolls"]   = _make_uv_pbr(ls_dir, ls_fams, "books",  Vector2(1.6, 3.2), Vector3(0.96, 0.90, 0.78), false, 0.0, 1.0)
	mats["dye_indigo"]      = _make_uv_pbr(mr_dir, mr_fams, "cloth",  Vector2(1.4, 1.4), Vector3(0.14, 0.22, 0.64), false, 0.0, 0.85)
	mats["dye_annatto"]     = _make_uv_pbr(mr_dir, mr_fams, "cloth",  Vector2(1.4, 1.4), Vector3(0.92, 0.38, 0.12), false, 0.0, 0.85)
	mats["dye_bloodwood"]   = _make_uv_pbr(mr_dir, mr_fams, "cloth",  Vector2(1.4, 1.4), Vector3(0.68, 0.10, 0.12), false, 0.0, 0.85)

	# 6. Yuni Geomancer Oil Enclave Industrial Materials (`settlements/locus/tex`)
	mats["locus_steel"]     = _make_world_pbr(lo_dir, lo_fams, "metal",     Vector2(2.00, 2.00), Vector3(0.56, 0.58, 0.60), false, 0.78, 0.95, 0.06)
	mats["locus_rust"]      = _make_world_pbr(lo_dir, lo_fams, "rust",      Vector2(2.20, 2.20), Vector3(0.78, 0.46, 0.32), false, 0.52, 1.00, 0.10)
	mats["locus_corrugate"] = _make_world_pbr(lo_dir, lo_fams, "corrugate", Vector2(1.80, 1.80), Vector3(0.68, 0.66, 0.62), false, 0.65, 1.00, 0.08)
	mats["locus_concrete"]  = _make_world_pbr(lo_dir, lo_fams, "concrete",  Vector2(2.80, 2.80), Vector3(0.76, 0.74, 0.70), false, 0.00, 0.90, 0.08)

	# 7. Emissive Oil-Flame vs Cool Bioluminescent Glow-Fungus Lanterns (`KNOWN_ISSUES.md:89` fixed!) & Real Glass
	mats["lantern_warm"]    = _make_emissive_lantern(mr_dir, mr_fams, Color(1.0, 0.76, 0.36), Color(1.0, 0.64, 0.20), 2.2)
	mats["lantern_cool"]    = _make_emissive_lantern(mr_dir, mr_fams, Color(0.32, 0.96, 0.82), Color(0.18, 0.88, 0.74), 2.0)
	mats["lantern_electric"]= _make_emissive_lantern(lo_dir, lo_fams, Color(0.96, 0.94, 0.84), Color(0.98, 0.92, 0.76), 2.6)
	mats["glow_fungus"]     = _make_emissive_lantern(hj_dir, hj_fams, Color(0.24, 0.92, 0.78), Color(0.14, 0.82, 0.68), 1.65, "fungus")

	_lit_window_warm = _build_window_glass_shader(mr_dir, mr_fams, Vector3(1.0, 0.65, 0.25))
	_lit_window_cool = _build_window_glass_shader(mr_dir, mr_fams, Vector3(1.0, 0.74, 0.34))
	_lit_window_occupancy = _build_occupancy_window_shader(mr_dir, mr_fams)
	mats["window_warm"] = _lit_window_warm
	mats["window_cool"] = _lit_window_cool
	mats["window_occupancy"] = _lit_window_occupancy

	# 8. Red Laterite-Litter-Rock Hyperjungle Valley Terrain Material
	_jungle_terrain_shader = _build_jungle_terrain_shader(hj_dir, hj_fams, mr_dir, mr_fams, br_dir, br_fams)
	mats["jungle_terrain"] = _jungle_terrain_shader


static func _read_fams(tex_dir: String) -> Dictionary:
	var pk: Variant = KData.read_json(tex_dir + "/pack.json")
	if pk is Dictionary and (pk as Dictionary).get("families") is Dictionary:
		return (pk as Dictionary)["families"] as Dictionary
	return {}


func get_mat(key: String) -> Material:
	if mats.has(key) and mats[key] is Material:
		return mats[key] as Material
	return mats["timber"] as Material


func update_time_of_day(sun_alt_rad: float, eclipse_factor: float = 0.0, lighting_off: bool = false, sun_dir_w: Vector3 = Vector3(0.45, 0.78, 0.43)) -> void:
	var night_k: float = clampf((0.20 - sun_alt_rad) / 0.32, 0.0, 1.0)
	night_k = maxf(night_k, eclipse_factor * 0.88)
	if lighting_off:
		night_k = 0.0
	# Calibrated pre-industrial oil-lamp & tallow window warmth (`pitfalls.md §7`: ~0.48-0.62 avoids AgX blowout!)
	if _lit_window_warm != null:
		_lit_window_warm.set_shader_parameter("night_glow", lerpf(0.01, 0.58, night_k))
	if _lit_window_cool != null:
		_lit_window_cool.set_shader_parameter("night_glow", lerpf(0.01, 0.54, night_k))
	if _lit_window_occupancy != null:
		_lit_window_occupancy.set_shader_parameter("night_glow", lerpf(0.0, 0.64, night_k))
	if mats.has("foliage_prismgum") and mats["foliage_prismgum"] is ShaderMaterial:
		(mats["foliage_prismgum"] as ShaderMaterial).set_shader_parameter("sun_dir", sun_dir_w.normalized())


# ---------------------------------------------------------------------------
# Shaders (SPIR-V Safe Triplanar `n2*n2*n2`, Iridescent Bark, Cutout Foliage)
# ---------------------------------------------------------------------------
static func _build_world_pbr_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

uniform bool greyscale_tint = false;
uniform float source_mean = 0.5;
uniform vec2 tile_m = vec2(2.4, 2.4);
uniform vec3 colour = vec3(1.0);
uniform float metal = 0.0;
uniform float specular_k = 0.35;
uniform float roughness_lift = 0.08;
uniform float normal_scale = 0.90;
uniform float macro_var = 0.08;
uniform bool crease_uv2 = true;
uniform float edge_bevel : hint_range(0.0, 0.18) = 0.045;

varying vec3 v_pm;
varying vec3 v_ln;
varying vec3 v_wp;
varying vec2 v_ioff;
varying vec2 v_crease;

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
	v_ln = normalize(NORMAL);
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_ioff = vec2(dot(MODEL_MATRIX[3].xz, vec2(0.618, 0.382)), dot(MODEL_MATRIX[3].xz, vec2(0.382, 0.854)));
	v_crease = crease_uv2 ? UV2 : vec2(0.0);
}

void fragment() {
	vec3 N_geom = length(NORMAL) > 1e-5 ? normalize(NORMAL) : vec3(0.0, 0.0, 1.0);
	float edge_wear = 0.0;
	if (crease_uv2 && edge_bevel > 0.0005) {
		vec3 q0 = dFdx(VERTEX);
		vec3 q1 = dFdy(VERTEX);
		vec3 q1perp = cross(q1, N_geom);
		vec3 q0perp = cross(N_geom, q0);
		float area2 = dot(cross(q0, q1), N_geom);
		if (abs(area2) > 1e-10) {
			float inv_a = 1.0 / area2;
			vec2 dc_dx = dFdx(v_crease);
			vec2 dc_dy = dFdy(v_crease);
			vec3 gu = q1perp * (dc_dx.x * inv_a) + q0perp * (dc_dy.x * inv_a);
			vec3 gv = q1perp * (dc_dx.y * inv_a) + q0perp * (dc_dy.y * inv_a);
			float lu = length(gu);
			float lv = length(gv);
			float px_m = sqrt(max(dot(q0, q0), dot(q1, q1)));
			float aa_fade = 1.0 - smoothstep(edge_bevel * 0.70, edge_bevel * 2.40, px_m);
			if (aa_fade > 0.001 && (lu + lv) > 1e-4) {
				vec3 tilt = vec3(0.0);
				if (lu > 1e-4) {
					float r_u = min(edge_bevel, 0.34 / lu);
					float d_u = max(0.0, 1.0 - abs(v_crease.x)) / lu;
					float w_u = smoothstep(r_u, 0.0, d_u);
					tilt += (gu / lu) * (sign(v_crease.x) * w_u * 0.76);
					edge_wear = max(edge_wear, w_u);
				}
				if (lv > 1e-4) {
					float r_v = min(edge_bevel, 0.34 / lv);
					float d_v = max(0.0, 1.0 - abs(v_crease.y)) / lv;
					float w_v = smoothstep(r_v, 0.0, d_v);
					tilt += (gv / lv) * (sign(v_crease.y) * w_v * 0.76);
					edge_wear = max(edge_wear, w_v);
				}
				edge_wear *= aa_fade;
				N_geom = normalize(N_geom + tilt * aa_fade);
			}
		}
	}

	vec3 ln = normalize(v_ln);
	vec3 ln2 = ln * ln;
	vec3 bw = ln2 * ln2 * ln2;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);

	vec2 inv_t = 1.0 / max(tile_m, vec2(0.05));
	vec2 uv_x = vec2(v_pm.z + v_ioff.x, -v_wp.y) * inv_t;
	vec2 uv_y = (v_pm.xz + v_ioff) * inv_t;
	vec2 uv_z = vec2(v_pm.x + v_ioff.y, -v_wp.y) * inv_t;

	// Anti-tile dual-grid rotated domain breakup (`pack.json` `breakup.cell = 5` parity):
	// Eliminates repetitive periodic wood/roof blotches on wide platform decks from 20–400 m!
	mat2 rot53 = mat2(vec2(0.6018, -0.7986), vec2(0.7986, 0.6018));
	vec2 uv_y2 = (rot53 * v_wp.xz) * (inv_t * 0.43) + vec2(0.37, 0.71);
	float detile_k = smoothstep(0.28, 0.72, vnoise(v_wp.xz * 0.145 + vec2(3.1, -5.7)));
	vec3 sample_y = mix(texture(albedo_tex, uv_y).rgb, texture(albedo_tex, uv_y2).rgb, detile_k * 0.62);

	vec3 tx = texture(albedo_tex, uv_x).rgb * bw.x
	        + sample_y * bw.y
	        + texture(albedo_tex, uv_z).rgb * bw.z;
	vec3 alb = colour;
	if (greyscale_tint) {
		float lum = dot(tx, vec3(0.299, 0.587, 0.114)) / max(source_mean, 0.14);
		alb = clamp(colour * lum, vec3(0.01), vec3(1.5));
	} else {
		alb = tx * colour;
	}

	// Multi-frequency plank-run & weathered board tone breakup + subtle beveled arris wear
	float board_strip = (hash21(vec2(floor(v_wp.x * 2.2), floor(v_wp.z * 0.18))) - 0.5) * (bw.y * 0.12);
	float mac_lo = (vnoise(v_wp.xz * 0.055 + vec2(v_wp.y * 0.08)) - 0.5) * (macro_var * 1.6);
	float mac_hi = (vnoise(v_wp.xz * 0.21 + vec2(11.3, -4.7)) - 0.5) * (macro_var * 1.4);
	vec3 final_alb = alb * clamp(1.0 + mac_lo + mac_hi + board_strip, 0.68, 1.35);
	if (edge_wear > 0.001) {
		final_alb *= 1.0 + 0.075 * edge_wear;
	}
	ALBEDO = final_alb;
	METALLIC = metal;
	SPECULAR = specular_k;

	float rgh_y = mix(texture(rough_tex, uv_y).r, texture(rough_tex, uv_y2).r, detile_k * 0.62);
	float rgh = texture(rough_tex, uv_x).r * bw.x
	          + rgh_y * bw.y
	          + texture(rough_tex, uv_z).r * bw.z;
	float final_rgh = clamp(rgh + roughness_lift, 0.08, 0.98);
	if (edge_wear > 0.001) {
		final_rgh = clamp(final_rgh - 0.05 * edge_wear, 0.08, 0.98);
	}
	ROUGHNESS = final_rgh;

	vec2 nx = (texture(normal_tex, uv_x).rg * 2.0 - 1.0) * normal_scale;
	vec2 ny = (mix(texture(normal_tex, uv_y).rg, texture(normal_tex, uv_y2).rg, detile_k * 0.62) * 2.0 - 1.0) * normal_scale;
	vec2 nz = (texture(normal_tex, uv_z).rg * 2.0 - 1.0) * normal_scale;
	vec3 dp_loc = vec3(0.0, -nx.y, nx.x * (ln.x >= 0.0 ? 1.0 : -1.0)) * bw.x
	            + vec3(ny.x, 0.0, ny.y) * bw.y
	            + vec3(nz.x * (ln.z >= 0.0 ? 1.0 : -1.0), -nz.y, 0.0) * bw.z;
	mat3 m_rot = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
	vec3 dp_view = mat3(VIEW_MATRIX) * m_rot * dp_loc;
	NORMAL = normalize(N_geom + dp_view * 0.52);
}
"""
	return sh


static func _build_uv_pbr_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

uniform bool greyscale_tint = false;
uniform float source_mean = 0.5;
uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec2 uv_offset = vec2(0.0, 0.0);
uniform vec3 colour = vec3(1.0);
uniform float metal = 0.0;
uniform float specular_k = 0.30;
uniform float normal_scale = 0.90;
uniform bool crease_uv2 = false;
uniform float edge_bevel : hint_range(0.0, 0.18) = 0.0;

varying vec2 v_crease;

void vertex() {
	v_crease = crease_uv2 ? UV2 : vec2(0.0);
}

void fragment() {
	vec3 N_geom = length(NORMAL) > 1e-5 ? normalize(NORMAL) : vec3(0.0, 0.0, 1.0);
	float edge_wear = 0.0;
	if (crease_uv2 && edge_bevel > 0.0005) {
		vec3 q0 = dFdx(VERTEX);
		vec3 q1 = dFdy(VERTEX);
		vec3 q1perp = cross(q1, N_geom);
		vec3 q0perp = cross(N_geom, q0);
		float area2 = dot(cross(q0, q1), N_geom);
		if (abs(area2) > 1e-10) {
			float inv_a = 1.0 / area2;
			vec2 dc_dx = dFdx(v_crease);
			vec2 dc_dy = dFdy(v_crease);
			vec3 gu = q1perp * (dc_dx.x * inv_a) + q0perp * (dc_dy.x * inv_a);
			vec3 gv = q1perp * (dc_dx.y * inv_a) + q0perp * (dc_dy.y * inv_a);
			float lu = length(gu);
			float lv = length(gv);
			float px_m = sqrt(max(dot(q0, q0), dot(q1, q1)));
			float aa_fade = 1.0 - smoothstep(edge_bevel * 0.70, edge_bevel * 2.40, px_m);
			if (aa_fade > 0.001 && (lu + lv) > 1e-4) {
				vec3 tilt = vec3(0.0);
				if (lu > 1e-4) {
					float r_u = min(edge_bevel, 0.34 / lu);
					float d_u = max(0.0, 1.0 - abs(v_crease.x)) / lu;
					float w_u = smoothstep(r_u, 0.0, d_u);
					tilt += (gu / lu) * (sign(v_crease.x) * w_u * 0.72);
					edge_wear = max(edge_wear, w_u);
				}
				if (lv > 1e-4) {
					float r_v = min(edge_bevel, 0.34 / lv);
					float d_v = max(0.0, 1.0 - abs(v_crease.y)) / lv;
					float w_v = smoothstep(r_v, 0.0, d_v);
					tilt += (gv / lv) * (sign(v_crease.y) * w_v * 0.72);
					edge_wear = max(edge_wear, w_v);
				}
				edge_wear *= aa_fade;
				NORMAL = normalize(N_geom + tilt * aa_fade);
			}
		}
	}

	vec2 uv = UV * uv_scale + uv_offset;
	vec3 tx = texture(albedo_tex, uv).rgb;
	vec3 alb = tx * colour;
	if (greyscale_tint) {
		float lum = dot(tx, vec3(0.299, 0.587, 0.114)) / max(source_mean, 0.14);
		alb = clamp(colour * lum, vec3(0.01), vec3(1.5));
	}
	ALBEDO = alb * (1.0 + 0.065 * edge_wear);
	METALLIC = metal;
	SPECULAR = specular_k;
	ROUGHNESS = clamp(texture(rough_tex, uv).r + 0.06 - 0.045 * edge_wear, 0.10, 0.98);
	NORMAL_MAP = texture(normal_tex, uv).rgb;
	NORMAL_MAP_DEPTH = normal_scale;
}
"""
	return sh


static func _build_irid_bark_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec2 tile_m = vec2(18.0, 24.0);

varying vec3 v_wp;
varying vec3 v_wn;

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wn = normalize(v_wn);
	vec3 wn2 = wn * wn;
	vec3 bw = wn2 * wn2;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);
	vec2 inv_t = 1.0 / tile_m;
	vec2 ux = vec2(v_wp.z, -v_wp.y) * inv_t;
	vec2 uy = v_wp.xz * inv_t;
	vec2 uz = vec2(v_wp.x, -v_wp.y) * inv_t;

	vec3 tx = texture(albedo_tex, ux).rgb * bw.x + texture(albedo_tex, uy).rgb * bw.y + texture(albedo_tex, uz).rgb * bw.z;
	// Desaturate 35% per KNOWN_ISSUES.md:51 & calibrate linear richness (`PAL.bark[2]`)
	float lum = dot(tx, vec3(0.299, 0.587, 0.114));
	vec3 base_c = mix(tx, vec3(lum), 0.35) * vec3(0.44, 0.38, 0.34);
	// Subtle tropical rainbow-eucalyptus oil-film fresnel shift
	float ndv = clamp(dot(NORMAL, VIEW), 0.0, 1.0);
	vec3 irid = vec3(0.08, 0.24, 0.22) * ((1.0 - ndv) * (1.0 - ndv) * 0.20);
	ALBEDO = base_c + irid;
	SPECULAR = 0.32;
	float rgh = texture(rough_tex, ux).r * bw.x + texture(rough_tex, uy).r * bw.y + texture(rough_tex, uz).r * bw.z;
	ROUGHNESS = clamp(rgh + 0.12, 0.28, 0.94);
	NORMAL_MAP = texture(normal_tex, ux).rgb * bw.x + texture(normal_tex, uy).rgb * bw.y + texture(normal_tex, uz).rgb * bw.z;
	NORMAL_MAP_DEPTH = 0.95;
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
uniform vec2 tile_m = vec2(11.0, 12.0);

varying vec3 v_wp;
varying vec3 v_wn;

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
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 wn = normalize(v_wn);
	vec3 wn2 = wn * wn;
	vec3 bw = wn2 * wn2;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);
	vec2 inv_t = 1.0 / tile_m;
	vec2 ux = vec2(v_wp.z, -v_wp.y) * inv_t;
	vec2 uy = v_wp.xz * inv_t;
	vec2 uz = vec2(v_wp.x, -v_wp.y) * inv_t;

	vec3 tx = texture(albedo_tex, ux).rgb * bw.x + texture(albedo_tex, uy).rgb * bw.y + texture(albedo_tex, uz).rgb * bw.z;
	// Ghostwood birch-white bark (`0xe6e2d4` / `0xd8d3c2`) streaked with dark horizontal lenticel flecks (`0x3a362e`, `60-trees.js:35,39`)!
	float band = gvnoise(vec2((v_wp.x + v_wp.z) * 0.22, v_wp.y * 1.45)) * 0.65 + gvnoise(vec2((v_wp.x - v_wp.z) * 0.48, v_wp.y * 3.40)) * 0.35;
	float fleck = smoothstep(0.68, 0.80, band);
	float moss_base = clamp(1.0 - (v_wp.y + 4.0) / 22.0, 0.0, 1.0) * gvnoise(v_wp.xz * 0.12);
	vec3 white_bark = tx * vec3(0.76, 0.73, 0.64);
	vec3 dark_fleck = tx * vec3(0.055, 0.048, 0.038);
	vec3 col = mix(white_bark, dark_fleck, fleck * 0.88);
	col = mix(col, vec3(0.045, 0.095, 0.035), clamp(moss_base * 0.65, 0.0, 0.55));
	ALBEDO = col;
	SPECULAR = 0.24;
	float rgh = texture(rough_tex, ux).r * bw.x + texture(rough_tex, uy).r * bw.y + texture(rough_tex, uz).r * bw.z;
	ROUGHNESS = clamp(rgh + 0.16 + fleck * 0.14, 0.32, 0.96);
	NORMAL_MAP = texture(normal_tex, ux).rgb * bw.x + texture(normal_tex, uy).rgb * bw.y + texture(normal_tex, uz).rgb * bw.z;
	NORMAL_MAP_DEPTH = 1.05;
}
"""
	return sh


func _make_ghost_bark_mat(mr_dir: String, mr_fams: Dictionary) -> Material:
	var fe: Dictionary = mr_fams.get("bark1", {}) as Dictionary
	var files: Dictionary = fe.get("files", {}) as Dictionary
	var sm := ShaderMaterial.new()
	sm.shader = _ghost_bark_shader
	sm.set_shader_parameter("albedo_tex", KratorKmat._tex(mr_dir + "/" + str(files.get("map", "bark1.albedo.webp")), tex_cache))
	sm.set_shader_parameter("normal_tex", KratorKmat._tex(mr_dir + "/" + str(files.get("normalMap", "bark1.normal.webp")), tex_cache))
	sm.set_shader_parameter("rough_tex", KratorKmat._tex(mr_dir + "/" + str(files.get("roughnessMap", "bark1.rough.webp")), tex_cache))
	return sm


func _make_prism_bark_mat(mr_dir: String, mr_fams: Dictionary) -> Material:
	var fe: Dictionary = mr_fams.get("bark2", {}) as Dictionary
	var files: Dictionary = fe.get("files", {}) as Dictionary
	var sm := ShaderMaterial.new()
	sm.shader = _irid_bark_shader
	sm.set_shader_parameter("albedo_tex", KratorKmat._tex(mr_dir + "/" + str(files.get("map", "bark2.albedo.webp")), tex_cache))
	sm.set_shader_parameter("normal_tex", KratorKmat._tex(mr_dir + "/" + str(files.get("normalMap", "bark2.normal.webp")), tex_cache))
	sm.set_shader_parameter("rough_tex", KratorKmat._tex(mr_dir + "/" + str(files.get("roughnessMap", "bark2.rough.webp")), tex_cache))
	return sm


func _make_foliage_mat(
	hj_dir: String,
	hj_fams: Dictionary,
	fam: String,
	mr_dir: String,
	mr_fams: Dictionary,
	tint: Vector3,
	is_prism: bool,
	sway_amp: float
) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D leaf_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;
uniform vec3 leaf_tint = vec3(0.05, 0.20, 0.05);
uniform vec3 shade_tint = vec3(0.145, 0.048, 0.36);
uniform bool prism_irid = false;
uniform vec3 sun_dir = vec3(0.45, 0.78, 0.43);
uniform float wind_amp = 0.28;

varying vec3 v_wp;
varying vec3 v_cnrm;
varying float v_dist;
varying float v_seed;
varying float v_cvar;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_seed = fract(sin(dot(floor(wp.xz * 0.17 + vec2(wp.y * 0.11)), vec2(12.9898, 78.233))) * 43758.5453);
	float ph = dot(MODEL_MATRIX[3].xyz, vec3(0.131, 0.073, 0.117));
	float wg = clamp(1.0 - UV.y * 0.35, 0.35, 1.0);
	vec3 sway = vec3(
		sin(TIME * 0.95 + ph) + 0.42 * sin(TIME * 2.2 + ph * 1.7 + VERTEX.x * 3.5),
		0.35 * sin(TIME * 1.5 + ph * 0.6 + VERTEX.z * 3.5),
		cos(TIME * 0.75 + ph * 1.3) + 0.42 * sin(TIME * 2.6 + ph + VERTEX.y * 3.5)
	) * (wind_amp * wg);
	wp += sway;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	v_wp = wp;
	vec3 ic_n = INSTANCE_CUSTOM.xyz;
	if ( dot(ic_n, ic_n) > 0.04 ) {
		v_cnrm = normalize(ic_n);
		NORMAL = normalize((inverse(MODEL_MATRIX) * vec4(v_cnrm, 0.0)).xyz);
	} else {
		v_cnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	}
	v_cvar = INSTANCE_CUSTOM.a;
	v_dist = length(CAMERA_POSITION_WORLD - wp);
}

void fragment() {
	vec4 tx = texture(leaf_tex, UV);
	// Distance alpha-preservation (`60-trees.js:163`): keeps distant hypertree crowns full & billowing instead of mip-eroding!
	float eff_a = tx.a * (1.0 + clamp(v_dist / 520.0, 0.0, 1.25));
	if (eff_a < 0.40) {
		discard;
	}
	float lum = clamp(dot(tx.rgb, vec3(0.299, 0.587, 0.114)) / 0.66, 0.28, 1.45);
	vec3 base_c = leaf_tint;
	if (prism_irid) {
		// Canonical Prism Gum (`sp=2`, `60-trees.js:169-174`): sun-facing emerald (`0x2c8a5e`) <-> shade/grazing royal violet (`0x5a3690`)!
		vec3 w_v = normalize(CAMERA_POSITION_WORLD - v_wp);
		vec3 w_n = normalize(v_cnrm);
		float fr = 1.0 - abs(dot(w_n, w_v));
		float sf = dot(w_n, normalize(sun_dir)) * 0.5 + 0.5;
		float sh = 0.14 * sin(TIME * 0.8 + dot(v_wp, vec3(0.045, 0.083, 0.037))) + 0.07 * sin(TIME * 1.8 + dot(v_wp, vec3(-0.19, 0.12, 0.15)));
		float k_ir = smoothstep(0.22, 0.78, sf * 1.15 - fr * 0.82 + 0.10 + sh + (v_cvar - 0.5) * 0.18);
		vec3 v_purp = shade_tint * mix(0.88, 1.18, v_seed);
		base_c = mix(v_purp, leaf_tint, k_ir);
	}
	vec3 col = base_c * lum * COLOR.rgb * (0.90 + 0.22 * v_seed);
	ALBEDO = col;
	ROUGHNESS = clamp(texture(rgh_tex, UV).r + 0.20, 0.44, 0.94);
	SPECULAR = prism_irid ? 0.30 : 0.20;
	BACKLIGHT = col * 0.38;
	NORMAL_MAP = texture(nrm_tex, UV).rgb;
	NORMAL_MAP_DEPTH = 0.45;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var use_dir: String = mr_dir
	var map_f: String = "leafy.albedo.webp"
	if hj_fams.has(fam):
		var files: Dictionary = (hj_fams[fam] as Dictionary).get("files", {}) as Dictionary
		var cand: String = str(files.get("map", ""))
		if cand != "" and FileAccess.file_exists(hj_dir + "/" + cand):
			use_dir = hj_dir
			map_f = cand
	var mr_leaf: Dictionary = (mr_fams.get("leafy", {}) as Dictionary).get("files", {}) as Dictionary
	sm.set_shader_parameter("leaf_tex", KratorKmat._tex(use_dir + "/" + map_f, tex_cache))
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(mr_dir + "/" + str(mr_leaf.get("normalMap", "leafy.normal.webp")), tex_cache))
	sm.set_shader_parameter("rgh_tex", KratorKmat._tex(mr_dir + "/" + str(mr_leaf.get("roughnessMap", "leafy.rough.webp")), tex_cache))
	sm.set_shader_parameter("leaf_tint", tint)
	sm.set_shader_parameter("prism_irid", is_prism)
	sm.set_shader_parameter("wind_amp", sway_amp)
	return sm


func _make_raceme_mat(hj_dir: String, hj_fams: Dictionary, mr_dir: String, mr_fams: Dictionary) -> ShaderMaterial:
	# Ghostwood hanging violet wisteria flower racemes (`raceme.albedo.webp` + `PAL.flower` `0x9a6ad8` / `0xb48af0`)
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
	float hang_w = clamp(-VERTEX.y, 0.0, 1.0);
	wp.x += sin(TIME * 1.15 + wp.x * 0.08 + v_seed * 6.28) * 0.65 * hang_w;
	wp.z += cos(TIME * 0.95 + wp.z * 0.08 + v_seed * 4.10) * 0.55 * hang_w;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	v_dist = length(CAMERA_POSITION_WORLD - wp);
}

void fragment() {
	vec4 tx = texture(flw_tex, UV);
	float eff_a = tx.a * (1.0 + clamp(v_dist / 540.0, 0.0, 1.2));
	if (eff_a < 0.38) {
		discard;
	}
	float lum = clamp(dot(tx.rgb, vec3(0.299, 0.587, 0.114)) / 0.50, 0.35, 1.55);
	vec3 violet = mix(vec3(0.32, 0.14, 0.68), vec3(0.48, 0.24, 0.86), clamp(UV.y * 0.7 + v_seed * 0.3, 0.0, 1.0));
	// Top stem green transition near attachment (`UV.y < 0.16`)
	vec3 stem_c = vec3(0.18, 0.32, 0.06);
	vec3 col = mix(stem_c, violet, smoothstep(0.04, 0.22, UV.y)) * lum * COLOR.rgb;
	ALBEDO = col;
	ROUGHNESS = clamp(texture(rgh_tex, UV).r + 0.18, 0.40, 0.90);
	SPECULAR = 0.26;
	BACKLIGHT = col * 0.52;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var rf: Dictionary = (hj_fams.get("raceme", {}) as Dictionary).get("files", {}) as Dictionary
	var rmap: String = hj_dir + "/" + str(rf.get("map", "raceme.albedo.webp"))
	if not FileAccess.file_exists(rmap):
		rmap = mr_dir + "/leafy.albedo.webp"
	var mr_leaf: Dictionary = (mr_fams.get("leafy", {}) as Dictionary).get("files", {}) as Dictionary
	sm.set_shader_parameter("flw_tex", KratorKmat._tex(rmap, tex_cache))
	sm.set_shader_parameter("rgh_tex", KratorKmat._tex(mr_dir + "/" + str(mr_leaf.get("roughnessMap", "leafy.rough.webp")), tex_cache))
	return sm


func _make_baobab_pod_mat(mr_dir: String, mr_fams: Dictionary) -> ShaderMaterial:
	# Hanging golden-orange Baobab pods on dark woody stalks (`PAL.fruit` `0xe0862a` / `0xd06a20`, `60-trees.js:207,436`)
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D bark_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w = clamp(-VERTEX.y, 0.0, 1.0);
	wp.x += sin(TIME * 0.9 + wp.x * 0.09) * 0.35 * w;
	wp.z += cos(TIME * 0.8 + wp.z * 0.09) * 0.30 * w;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
}

void fragment() {
	vec3 tx = texture(bark_tex, UV * 2.0).rgb;
	float lum = clamp(dot(tx, vec3(0.299, 0.587, 0.114)) / 0.55, 0.45, 1.35);
	// `COLOR.a < 0.5` = dark stalk, `COLOR.a >= 0.5` = golden-orange gourd pod!
	vec3 pod_c = COLOR.rgb * lum;
	ALBEDO = pod_c;
	ROUGHNESS = 0.68;
	SPECULAR = 0.24;
	NORMAL_MAP = texture(nrm_tex, UV * 2.0).rgb;
	NORMAL_MAP_DEPTH = 0.65;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var bf: Dictionary = (mr_fams.get("bark3", {}) as Dictionary).get("files", {}) as Dictionary
	sm.set_shader_parameter("bark_tex", KratorKmat._tex(mr_dir + "/" + str(bf.get("map", "bark3.albedo.webp")), tex_cache))
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(mr_dir + "/" + str(bf.get("normalMap", "bark3.normal.webp")), tex_cache))
	return sm


func _make_subcanopy_dome_mat(mr_dir: String, mr_fams: Dictionary) -> ShaderMaterial:
	# Lush dark-emerald rainforest sub-canopy mushroom/umbrella dome shader (`62-jungle.js:519-545`, `PAL.under` `0x1e3a20`..`0x305a30`)
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D leaf_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rgh_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_ln;
varying float v_up_k;

void vertex() {
	v_ln = NORMAL;
	v_up_k = clamp(NORMAL.y * 0.65 + 0.45, 0.12, 1.10);
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float sway = sin(TIME * 0.85 + wp.x * 0.05 + wp.z * 0.04) * 0.18 * clamp(VERTEX.y + 0.5, 0.0, 1.0);
	wp.x += sway;
	wp.z += sway * 0.7;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	v_wp = wp;
}

void fragment() {
	vec2 uv_w = v_wp.xz / 3.2 + vec2(v_wp.y * 0.15);
	vec3 tx = texture(leaf_tex, uv_w).rgb;
	float lum = clamp(dot(tx, vec3(0.299, 0.587, 0.114)) / 0.48, 0.45, 1.45);
	// Rich self-shadowed dark underside (`CONE` in `62-jungle.js:528`) rising to emerald sunlit crown top!
	vec3 col = COLOR.rgb * lum * mix(0.28, 1.15, v_up_k);
	ALBEDO = col;
	ROUGHNESS = clamp(texture(rgh_tex, uv_w).r + 0.24, 0.52, 0.96);
	SPECULAR = 0.18;
	BACKLIGHT = col * 0.22;
	NORMAL_MAP = texture(nrm_tex, uv_w).rgb;
	NORMAL_MAP_DEPTH = 0.85;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var lf: Dictionary = (mr_fams.get("leafy", {}) as Dictionary).get("files", {}) as Dictionary
	sm.set_shader_parameter("leaf_tex", KratorKmat._tex(mr_dir + "/" + str(lf.get("map", "leafy.albedo.webp")), tex_cache))
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(mr_dir + "/" + str(lf.get("normalMap", "leafy.normal.webp")), tex_cache))
	sm.set_shader_parameter("rgh_tex", KratorKmat._tex(mr_dir + "/" + str(lf.get("roughnessMap", "leafy.rough.webp")), tex_cache))
	return sm


func _make_bromeliad_mat(hj_dir: String, hj_fams: Dictionary, mr_dir: String, mr_fams: Dictionary) -> ShaderMaterial:
	# Scarlet, crimson-orange & magenta rainforest bromeliad / heliconia rosettes (`bract.albedo.webp`)!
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
	float sway = sin(TIME * 1.35 + wp.x * 0.18 + wp.z * 0.15) * 0.06 * UV.y;
	wp.x += sway;
	wp.z += sway * 0.7;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
}

void fragment() {
	vec4 tx = texture(br_tex, UV);
	if (tx.a < 0.36) {
		discard;
	}
	float lum = clamp(dot(tx.rgb, vec3(0.299, 0.587, 0.114)) / 0.62, 0.42, 1.55);
	vec3 scarlet = mix(vec3(0.68, 0.065, 0.045), vec3(0.76, 0.24, 0.028), step(0.35, v_seed));
	scarlet = mix(scarlet, vec3(0.58, 0.055, 0.28), step(0.72, v_seed));
	vec3 outer_leaf = mix(vec3(0.055, 0.20, 0.032), vec3(0.12, 0.28, 0.045), v_seed);
	float k_flw = clamp(v_core * (1.15 - UV.y * 0.55), 0.0, 1.0);
	vec3 col = mix(outer_leaf, scarlet, smoothstep(0.18, 0.72, k_flw)) * lum;
	ALBEDO = col;
	ROUGHNESS = clamp(texture(rgh_tex, UV).r + 0.12, 0.32, 0.86);
	SPECULAR = 0.30;
	BACKLIGHT = col * 0.48;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var bf: Dictionary = (hj_fams.get("bract", {}) as Dictionary).get("files", {}) as Dictionary
	var bmap: String = hj_dir + "/" + str(bf.get("map", "bract.albedo.webp"))
	if not FileAccess.file_exists(bmap):
		bmap = mr_dir + "/leafy.albedo.webp"
	var mr_leaf: Dictionary = (mr_fams.get("leafy", {}) as Dictionary).get("files", {}) as Dictionary
	sm.set_shader_parameter("br_tex", KratorKmat._tex(bmap, tex_cache))
	sm.set_shader_parameter("rgh_tex", KratorKmat._tex(mr_dir + "/" + str(mr_leaf.get("roughnessMap", "leafy.rough.webp")), tex_cache))
	return sm


func _make_far_canopy_mat(mr_dir: String, mr_fams: Dictionary) -> ShaderMaterial:
	# Feathered-silhouette species-authentic 3D far-forest canopy clouds (`60-trees.js:505-545`)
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
	// Erode grazing sphere silhouettes into organic leafy bough edges!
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
	var lf: Dictionary = (mr_fams.get("leafy", {}) as Dictionary).get("files", {}) as Dictionary
	sm.set_shader_parameter("leaf_tex", KratorKmat._tex(mr_dir + "/" + str(lf.get("map", "leafy.albedo.webp")), tex_cache))
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(mr_dir + "/" + str(lf.get("normalMap", "leafy.normal.webp")), tex_cache))
	return sm


func _make_spider_web_mat(br_dir: String, br_fams: Dictionary) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, diffuse_burley, specular_schlick_ggx;

uniform sampler2D silk_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float sway = sin(TIME * 1.15 + wp.x * 0.09 + wp.z * 0.08 + wp.y * 0.06) * 0.14 * sin(UV.x * 3.14159);
	wp.x += sway;
	wp.z += sway * 0.8;
	VERTEX = (inverse(MODEL_MATRIX) * vec4(wp, 1.0)).xyz;
	v_wp = wp;
}

void fragment() {
	vec2 uv = UV;
	vec3 tx = texture(silk_tex, uv * 4.0).rgb;
	vec2 p = uv - vec2(0.5);
	float r = length(p) * 2.0;
	float ang = atan(p.y, p.x);

	// Glistening giant-spider orb-web radial spokes + concentric spiral capture rings + sheet gossamer!
	float spokes = smoothstep(0.32, 0.48, abs(fract(ang * 2.86479) - 0.5)); // 18 radial spokes
	float rings = smoothstep(0.30, 0.48, abs(fract(r * 8.5 + sin(ang * 9.0) * 0.07) - 0.5));
	vec2 sheet_g = abs(fract((v_wp.xz + vec2(v_wp.y)) * 1.15) - 0.5);
	float cross_threads = smoothstep(0.40, 0.49, max(sheet_g.x, sheet_g.y));

	float web_strands = clamp(spokes * 0.92 + rings * 0.88 + cross_threads * 0.36, 0.0, 1.0);
	float fres = clamp(1.0 - abs(dot(NORMAL, VIEW)), 0.0, 1.0);
	float alpha_m = clamp(0.045 + web_strands * 0.88 + fres * 0.12, 0.0, 0.95);

	vec3 pearly = mix(vec3(0.78, 0.84, 0.90), vec3(1.02, 1.04, 1.08), web_strands) * (0.78 + 0.32 * tx);
	ALBEDO = pearly;
	EMISSION = vec3(0.16, 0.22, 0.26) * (web_strands * 0.55 + fres * 0.28);
	ALPHA = alpha_m;
	ROUGHNESS = 0.20;
	SPECULAR = 0.72;
	BACKLIGHT = pearly * 0.75;
	NORMAL_MAP = texture(nrm_tex, uv * 4.0).rgb;
	NORMAL_MAP_DEPTH = 0.45;
}
"""
	var files: Dictionary = (br_fams.get("linen", {}) as Dictionary).get("files", {}) as Dictionary
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("silk_tex", KratorKmat._tex(br_dir + "/" + str(files.get("map", "linen.albedo.webp")), tex_cache))
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(br_dir + "/" + str(files.get("normalMap", "linen.normal.webp")), tex_cache))
	return sm


func _make_emissive_lantern(tex_dir: String, fams: Dictionary, alb: Color, emi: Color, energy: float, fam_key: String = "cloth") -> StandardMaterial3D:
	var use_fam: String = fam_key if fams.has(fam_key) else (fams.keys()[0] if not fams.is_empty() else "")
	var m := StandardMaterial3D.new()
	m.albedo_color = alb
	m.roughness = 0.42
	m.emission_enabled = true
	m.emission = emi
	m.emission_energy_multiplier = energy
	if use_fam != "":
		var files: Dictionary = (fams[use_fam] as Dictionary).get("files", {}) as Dictionary
		var mf: String = str(files.get("map", ""))
		var nf: String = str(files.get("normalMap", ""))
		var rf: String = str(files.get("roughnessMap", ""))
		if mf != "" and FileAccess.file_exists(tex_dir + "/" + mf):
			m.albedo_texture = KratorKmat._tex(tex_dir + "/" + mf, tex_cache)
		if nf != "" and FileAccess.file_exists(tex_dir + "/" + nf):
			m.normal_enabled = true
			m.normal_texture = KratorKmat._tex(tex_dir + "/" + nf, tex_cache)
		if rf != "" and FileAccess.file_exists(tex_dir + "/" + rf):
			m.roughness_texture = KratorKmat._tex(tex_dir + "/" + rf, tex_cache)
	return m


func _build_window_glass_shader(mr_dir: String, mr_fams: Dictionary, glow_rgb: Vector3) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D pane_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform vec3 warm_rgb = vec3(1.0, 0.66, 0.26);
uniform float night_glow = 0.05;

varying float v_hash;

void vertex() {
	vec3 wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_hash = fract(sin(dot(floor(wp.xz * 0.25 + vec2(wp.y * 0.3)), vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 fuv = fract(UV * vec2(3.0, 2.0));
	float mullion = step(0.06, fuv.x) * step(fuv.x, 0.94) * step(0.06, fuv.y) * step(fuv.y, 0.94);
	vec3 tx = texture(pane_tex, fuv).rgb;
	float stagger = smoothstep(0.24, 0.88, night_glow * (0.45 + 0.85 * v_hash));
	vec3 dark_horn = vec3(0.062, 0.048, 0.036) * (0.75 + 0.35 * tx);
	vec3 lit_horn = warm_rgb * (0.42 + 0.22 * tx);
	ALBEDO = mix(vec3(0.11, 0.075, 0.050), mix(dark_horn, lit_horn, stagger), mullion);
	ROUGHNESS = mix(0.72, mix(0.46, 0.24, stagger), mullion);
	METALLIC = 0.03;
	SPECULAR = 0.22;
	EMISSION = warm_rgb * (night_glow * stagger * mullion * (0.82 + 0.34 * UV.y));
	NORMAL_MAP = texture(nrm_tex, fuv).rgb;
	NORMAL_MAP_DEPTH = 0.22;
}
"""
	var files: Dictionary = (mr_fams.get("wall", {}) as Dictionary).get("files", {}) as Dictionary
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("pane_tex", KratorKmat._tex(mr_dir + "/" + str(files.get("map", "wall.albedo.webp")), tex_cache))
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(mr_dir + "/" + str(files.get("normalMap", "wall.normal.webp")), tex_cache))
	sm.set_shader_parameter("warm_rgb", glow_rgb)
	return sm


func _build_occupancy_window_shader(mr_dir: String, mr_fams: Dictionary) -> ShaderMaterial:
	## Per-room occupancy & sleeping window shader (`MultiMesh` `INSTANCE_CUSTOM`):
	##   - `INSTANCE_CUSTOM.r`: `occ_lit` (`1.0` when room is occupied & awake, `0.0` when sleeping or unoccupied!)
	##   - `INSTANCE_CUSTOM.g`: warm hearth-amber (`0.0`) <-> golden tallow/oil lamp (`1.0`) variation
	##   - `INSTANCE_CUSTOM.b`: subtle oil-flame breath phase (`0.0 .. 1.0`)
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D pane_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D nrm_tex : hint_normal, filter_linear_mipmap, repeat_enable;
uniform float night_glow = 0.0;

varying vec3 v_cust;

void vertex() {
	v_cust = INSTANCE_CUSTOM.rgb;
}

void fragment() {
	vec2 fuv = fract(UV * vec2(2.0, 2.0));
	float mullion = step(0.06, fuv.x) * step(fuv.x, 0.94) * step(0.06, fuv.y) * step(fuv.y, 0.94);
	vec3 tx = texture(pane_tex, fuv).rgb;
	float occ_lit = clamp(v_cust.r, 0.0, 1.0);
	float lamp_on = clamp(night_glow * 1.56, 0.0, 1.0) * occ_lit;
	float breath = 0.94 + 0.06 * sin(TIME * 2.4 + v_cust.b * 6.28318);
	vec3 warm_col = mix(vec3(1.0, 0.56, 0.18), vec3(1.0, 0.75, 0.35), clamp(v_cust.g, 0.0, 1.0));
	vec3 dark_pane = vec3(0.058, 0.045, 0.034) * (0.76 + 0.34 * tx);
	vec3 lit_pane = warm_col * (0.44 + 0.24 * tx);
	ALBEDO = mix(vec3(0.10, 0.068, 0.045), mix(dark_pane, lit_pane, lamp_on), mullion);
	ROUGHNESS = mix(0.74, mix(0.48, 0.24, lamp_on), mullion);
	METALLIC = 0.02;
	SPECULAR = 0.20;
	float room_grad = 0.76 + 0.42 * clamp(1.0 - UV.y, 0.0, 1.0);
	EMISSION = warm_col * (night_glow * occ_lit * breath * room_grad * mullion * 1.15);
	NORMAL_MAP = texture(nrm_tex, fuv).rgb;
	NORMAL_MAP_DEPTH = 0.22;
}
"""
	var files: Dictionary = (mr_fams.get("wall", {}) as Dictionary).get("files", {}) as Dictionary
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("pane_tex", KratorKmat._tex(mr_dir + "/" + str(files.get("map", "wall.albedo.webp")), tex_cache))
	sm.set_shader_parameter("nrm_tex", KratorKmat._tex(mr_dir + "/" + str(files.get("normalMap", "wall.normal.webp")), tex_cache))
	return sm


func _build_jungle_terrain_shader(hj_dir: String, hj_fams: Dictionary, mr_dir: String, mr_fams: Dictionary, br_dir: String, br_fams: Dictionary) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D litter_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D litter_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D litter_rgh : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D rock_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_rgh : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

uniform sampler2D yard_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D yard_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D yard_rgh : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

varying vec3 v_wp;
varying vec3 v_wn;
varying vec4 v_col;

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
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_col = COLOR; // R = trail/yard wear, G = wet riverbank/cataract, B = mossy root shade
}

void fragment() {
	vec3 wn = normalize(v_wn);
	float slope = 1.0 - clamp(wn.y, 0.0, 1.0);
	float rock_w = clamp(smoothstep(0.20, 0.48, slope) + v_col.g * 0.48, 0.0, 1.0);
	float patch_n = vnoise(v_wp.xz * 0.085) * 0.65 + vnoise(v_wp.xz * 0.24 + vec2(17.3, -9.1)) * 0.35;
	float moss_k = clamp(v_col.b * 0.72 + smoothstep(0.42, 0.78, patch_n) * (1.0 - v_col.r * 0.82), 0.0, 1.0);
	float trail_w = clamp(v_col.r * (0.68 + 0.32 * patch_n) * (1.0 - rock_w * 0.65), 0.0, 1.0);

	// Dual-scale rotated anti-tile UVs so close-up Gate Yards & riverbanks never show grid repetition!
	mat2 rot37 = mat2(vec2(0.7986, -0.6018), vec2(0.6018, 0.7986));
	vec2 uv_l = v_wp.xz / 3.6;
	vec2 uv_l2 = (rot37 * v_wp.xz) / 9.8 + vec2(0.37, 0.61);
	vec2 uv_r = v_wp.xz / 5.4;
	vec2 uv_y = v_wp.xz / 3.8;
	vec2 uv_y2 = (rot37 * v_wp.xz) / 11.4 + vec2(0.51, 0.19);
	float mix_det = smoothstep(0.30, 0.70, vnoise(v_wp.xz * 0.19));

	vec3 lit_s = mix(texture(litter_alb, uv_l).rgb, texture(litter_alb, uv_l2).rgb, mix_det);
	vec3 yrd_s = mix(texture(yard_alb, uv_y).rgb, texture(yard_alb, uv_y2).rgb, mix_det);
	vec3 rck_s = texture(rock_alb, uv_r).rgb;

	// True linear `05-palette.js` Tharnish red-laterite soil (`0x7a3a26`), dark forest humus (`0x3e321f`) & lush moss (`0x34502a`)!
	vec3 c_humus = lit_s * vec3(0.115, 0.078, 0.036);
	vec3 c_moss  = lit_s * vec3(0.068, 0.165, 0.048);
	vec3 c_lit   = mix(c_humus, c_moss, moss_k);
	vec3 c_yrd   = mix(yrd_s * vec3(0.28, 0.088, 0.044), c_humus, smoothstep(0.55, 0.90, patch_n) * 0.45);
	vec3 c_rck   = rck_s * mix(vec3(0.24, 0.20, 0.17), vec3(0.095, 0.085, 0.075), v_col.g);

	float mac = 0.80 + 0.36 * vnoise(v_wp.xz * 0.035);
	vec3 alb = mix(mix(c_lit, c_yrd, trail_w), c_rck, rock_w) * mac;
	ALBEDO = alb;

	float rgh_l = mix(texture(litter_rgh, uv_l).r, texture(litter_rgh, uv_l2).r, mix_det);
	float rgh_y = mix(texture(yard_rgh, uv_y).r, texture(yard_rgh, uv_y2).r, mix_det);
	float rgh = mix(mix(rgh_l, rgh_y, trail_w), texture(rock_rgh, uv_r).r, rock_w);
	ROUGHNESS = clamp(mix(rgh + 0.22, 0.22, v_col.g * 0.78), 0.18, 0.98);
	SPECULAR = mix(0.18, 0.46, v_col.g);

	vec3 nrm_l = mix(texture(litter_nrm, uv_l).rgb, texture(litter_nrm, uv_l2).rgb, mix_det);
	vec3 nrm_y = mix(texture(yard_nrm, uv_y).rgb, texture(yard_nrm, uv_y2).rgb, mix_det);
	vec3 nrm = mix(mix(nrm_l, nrm_y, trail_w), texture(rock_nrm, uv_r).rgb, rock_w);
	NORMAL_MAP = nrm;
	NORMAL_MAP_DEPTH = 1.05;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	var lit_f: Dictionary = (hj_fams.get("ground.litter", {}) as Dictionary).get("files", {}) as Dictionary
	var rck_f: Dictionary = (mr_fams.get("rock", {}) as Dictionary).get("files", {}) as Dictionary
	var yrd_f: Dictionary = (br_fams.get("yard", {}) as Dictionary).get("files", {}) as Dictionary
	var leaf_f: Dictionary = (mr_fams.get("leafy", {}) as Dictionary).get("files", {}) as Dictionary

	var lit_map: String = hj_dir + "/" + str(lit_f.get("map", "ground.litter.albedo.webp"))
	if not FileAccess.file_exists(lit_map):
		lit_map = mr_dir + "/" + str(leaf_f.get("map", "leafy.albedo.webp"))
	var lit_nrm: String = hj_dir + "/" + str(lit_f.get("normalMap", ""))
	if not FileAccess.file_exists(lit_nrm):
		lit_nrm = mr_dir + "/" + str(leaf_f.get("normalMap", "leafy.normal.webp"))
	var lit_rgh: String = hj_dir + "/" + str(lit_f.get("roughnessMap", ""))
	if not FileAccess.file_exists(lit_rgh):
		lit_rgh = mr_dir + "/" + str(leaf_f.get("roughnessMap", "leafy.rough.webp"))

	sm.set_shader_parameter("litter_alb", KratorKmat._tex(lit_map, tex_cache))
	sm.set_shader_parameter("litter_nrm", KratorKmat._tex(lit_nrm, tex_cache))
	sm.set_shader_parameter("litter_rgh", KratorKmat._tex(lit_rgh, tex_cache))

	sm.set_shader_parameter("rock_alb", KratorKmat._tex(mr_dir + "/" + str(rck_f.get("map", "rock.albedo.webp")), tex_cache))
	sm.set_shader_parameter("rock_nrm", KratorKmat._tex(mr_dir + "/" + str(rck_f.get("normalMap", "rock.normal.webp")), tex_cache))
	sm.set_shader_parameter("rock_rgh", KratorKmat._tex(mr_dir + "/" + str(rck_f.get("roughnessMap", "rock.rough.webp")), tex_cache))

	sm.set_shader_parameter("yard_alb", KratorKmat._tex(br_dir + "/" + str(yrd_f.get("map", "yard.albedo.webp")), tex_cache))
	sm.set_shader_parameter("yard_nrm", KratorKmat._tex(br_dir + "/" + str(yrd_f.get("normalMap", "yard.normal.webp")), tex_cache))
	sm.set_shader_parameter("yard_rgh", KratorKmat._tex(br_dir + "/" + str(yrd_f.get("roughnessMap", "yard.rough.webp")), tex_cache))
	return sm


func _make_world_pbr(
	tex_dir: String,
	fams: Dictionary,
	fam: String,
	tile_sz: Vector2,
	tint_col: Vector3,
	is_greyscale: bool,
	metal_override: float,
	nrm_scale: float,
	macro_v: float,
	bevel_m: float = 0.045
) -> Material:
	var use_dir: String = tex_dir
	var use_fams: Dictionary = fams
	var use_fam: String = fam
	if not use_fams.has(use_fam):
		use_dir = str(mats.get("_mr_dir", tex_dir))
		use_fams = mats.get("_mr_fams", {}) as Dictionary
		use_fam = "timber"
	var fe: Dictionary = use_fams.get(use_fam, {}) as Dictionary
	var files: Dictionary = fe.get("files", {}) as Dictionary
	var map_f: String = str(files.get("map", "timber.albedo.webp"))
	var nrm_f: String = str(files.get("normalMap", "timber.normal.webp"))
	var rgh_f: String = str(files.get("roughnessMap", "timber.rough.webp"))

	var sm := ShaderMaterial.new()
	sm.shader = _world_pbr_shader
	sm.set_shader_parameter("albedo_tex", KratorKmat._tex(use_dir + "/" + map_f, tex_cache))
	sm.set_shader_parameter("normal_tex", KratorKmat._tex(use_dir + "/" + nrm_f, tex_cache))
	sm.set_shader_parameter("rough_tex", KratorKmat._tex(use_dir + "/" + rgh_f, tex_cache))

	var tint_d: Dictionary = fe.get("tint", {}) if fe.get("tint") is Dictionary else {}
	sm.set_shader_parameter("greyscale_tint", is_greyscale)
	sm.set_shader_parameter("source_mean", float(tint_d.get("sourceMean", 0.5)))
	sm.set_shader_parameter("tile_m", tile_sz)
	sm.set_shader_parameter("colour", tint_col)
	sm.set_shader_parameter("metal", maxf(float(fe.get("metal", 0.0)), metal_override))
	sm.set_shader_parameter("specular_k", float(fe.get("specular", 0.35)))
	sm.set_shader_parameter("roughness_lift", float(fe.get("roughLift", 0.08)))
	sm.set_shader_parameter("normal_scale", nrm_scale)
	sm.set_shader_parameter("macro_var", macro_v)
	sm.set_shader_parameter("crease_uv2", bevel_m > 0.0005)
	sm.set_shader_parameter("edge_bevel", bevel_m)
	return sm


func _make_uv_pbr(
	tex_dir: String,
	fams: Dictionary,
	fam: String,
	uv_sc: Vector2,
	tint_col: Vector3,
	is_greyscale: bool,
	metal_override: float,
	nrm_scale: float,
	uv_off: Vector2 = Vector2.ZERO,
	bevel_m: float = 0.0
) -> Material:
	var use_dir: String = tex_dir
	var use_fams: Dictionary = fams
	var use_fam: String = fam
	if not use_fams.has(use_fam):
		use_dir = str(mats.get("_mr_dir", tex_dir))
		use_fams = mats.get("_mr_fams", {}) as Dictionary
		use_fam = "cloth"
	var fe: Dictionary = use_fams.get(use_fam, {}) as Dictionary
	var files: Dictionary = fe.get("files", {}) as Dictionary
	var map_f: String = str(files.get("map", "cloth.albedo.webp"))
	var nrm_f: String = str(files.get("normalMap", "cloth.normal.webp"))
	var rgh_f: String = str(files.get("roughnessMap", "cloth.rough.webp"))

	var sm := ShaderMaterial.new()
	sm.shader = _uv_pbr_shader
	sm.set_shader_parameter("albedo_tex", KratorKmat._tex(use_dir + "/" + map_f, tex_cache))
	sm.set_shader_parameter("normal_tex", KratorKmat._tex(use_dir + "/" + nrm_f, tex_cache))
	sm.set_shader_parameter("rough_tex", KratorKmat._tex(use_dir + "/" + rgh_f, tex_cache))

	var tint_d: Dictionary = fe.get("tint", {}) if fe.get("tint") is Dictionary else {}
	sm.set_shader_parameter("greyscale_tint", is_greyscale)
	sm.set_shader_parameter("source_mean", float(tint_d.get("sourceMean", 0.5)))
	sm.set_shader_parameter("uv_scale", uv_sc)
	sm.set_shader_parameter("uv_offset", uv_off)
	sm.set_shader_parameter("colour", tint_col)
	sm.set_shader_parameter("metal", maxf(float(fe.get("metal", 0.0)), metal_override))
	sm.set_shader_parameter("specular_k", float(fe.get("specular", 0.30)))
	sm.set_shader_parameter("normal_scale", nrm_scale)
	sm.set_shader_parameter("crease_uv2", bevel_m > 0.0005)
	sm.set_shader_parameter("edge_bevel", bevel_m)
	return sm


## True 3D chamfered box mesh with UV2 crease coordinates and intact [0..1] front/back inscription UVs
## for carved `Tł'aai` lintel plaques, Council Speakers' Stones, pedestals, and lift counterweights!
static func make_chamfered_box_mesh(size: Vector3, bevel_m: float = 0.026) -> ArrayMesh:
	var hx: float = size.x * 0.5
	var hy: float = size.y * 0.5
	var hz: float = size.z * 0.5
	var b: float = minf(bevel_m, minf(hx, minf(hy, hz)) * 0.38)
	var ix: float = hx - b
	var iy: float = hy - b
	var iz: float = hz - b

	# 3-slice superbox profile along Z (`-hz`, `-iz`, `+iz`, `+hz`) with 8-vertex chamfered XY octagon loop!
	var loops: Array = []
	var z_cfg: Array = [
		[-hz, 0.0, 0.0],
		[-hz, ix,  iy],
		[-iz, hx,  hy],
		[ iz, hx,  hy],
		[ hz, ix,  iy],
		[ hz, 0.0, 0.0],
	]
	var oct_signs: Array = [
		[ 1.0, -1.0,  1.0,  0.0],
		[ 1.0,  1.0,  1.0,  0.0],
		[ 1.0,  1.0,  0.0,  1.0],
		[-1.0,  1.0,  0.0,  1.0],
		[-1.0,  1.0, -1.0,  0.0],
		[-1.0, -1.0, -1.0,  0.0],
		[-1.0, -1.0,  0.0, -1.0],
		[ 1.0, -1.0,  0.0, -1.0],
	]
	for zc_v: Variant in z_cfg:
		var zc: Array = zc_v
		var zv: float = float(zc[0])
		var rx: float = float(zc[1])
		var ry: float = float(zc[2])
		var ring := PackedVector3Array()
		for os_v: Variant in oct_signs:
			var os: Array = os_v
			var px: float = 0.0
			var py: float = 0.0
			if rx > 0.0 or ry > 0.0:
				var sx: float = float(os[0])
				var sy: float = float(os[1])
				var nx_h: float = float(os[2])
				var ny_h: float = float(os[3])
				if absf(nx_h) > 0.5:
					px = sx * rx
					py = sy * maxf(0.0, ry - (b if rx == hx else 0.0))
				else:
					px = sx * maxf(0.0, rx - (b if ry == hy else 0.0))
					py = sy * ry
			ring.append(Vector3(px, py, zv))
		loops.append(ring)

	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for li: int in range(loops.size() - 1):
		var r0: PackedVector3Array = loops[li]
		var r1: PackedVector3Array = loops[li + 1]
		for j: int in range(8):
			var j2: int = (j + 1) % 8
			var p00: Vector3 = r0[j]
			var p10: Vector3 = r0[j2]
			var p11: Vector3 = r1[j2]
			var p01: Vector3 = r1[j]
			if p00.distance_to(p10) < 1e-6 and p01.distance_to(p11) < 1e-6:
				continue
			var fn: Vector3 = (p10 - p00).cross(p01 - p00)
			if fn.length_squared() < 1e-10:
				fn = (p11 - p00).cross(p01 - p00)
			if fn.length_squared() < 1e-10:
				continue
			# Point normal outward from origin
			var mid: Vector3 = (p00 + p10 + p11 + p01) * 0.25
			if fn.dot(mid) < 0.0:
				fn = -fn
			fn = fn.normalized()
			var uv_fn := func(p: Vector3) -> Vector2:
				if absf(fn.z) > 0.45:
					var sg_z: float = 1.0 if fn.z >= 0.0 else -1.0
					return Vector2(clampf(p.x * sg_z / maxf(size.x, 0.01) + 0.5, 0.0, 1.0), clampf(0.5 - p.y / maxf(size.y, 0.01), 0.0, 1.0))
				return Vector2(p.x + p.z, -p.y) * 0.5
			var u00: Vector2 = uv_fn.call(p00)
			var u10: Vector2 = uv_fn.call(p10)
			var u11: Vector2 = uv_fn.call(p11)
			var u01: Vector2 = uv_fn.call(p01)
			MavsRefugeTerrainTrees._emit_quad_outward(
				st,
				p00, fn, u00,
				p10, fn, u10,
				p11, fn, u11,
				p01, fn, u01,
				Vector2(-1.0, -1.0), Vector2(1.0, -1.0), Vector2(1.0, 1.0), Vector2(-1.0, 1.0)
			)
	return st.commit()


# ---------------------------------------------------------------------------
# Canonical `Tł'aai` (`KR.riders`, `lore/tongues-of-krator.html`) Normal-Mapped Plaque Generator
# Zero English `Label3D`s! Parses Romanized Tł'aai into exact `ZB` + 4 Rider marks + 3-Talon Slash!
# ---------------------------------------------------------------------------
static func tokenize_tlaai(roman_text: String) -> Array:
	var s: String = roman_text.to_lower()
	# Replace 'c' not followed by 'h' with 'k' per `rtok` (`tongues-of-krator.html:5295`)
	var norm_s: String = ""
	for ci: int in range(s.length()):
		var ch: String = s.substr(ci, 1)
		if ch == "c" and (ci + 1 >= s.length() or s.substr(ci + 1, 1) != "h"):
			norm_s += "k"
		else:
			norm_s += ch

	var words: Array = []
	var cur: Array = []
	var i: int = 0
	while i < norm_s.length():
		var c: String = norm_s.substr(i, 1)
		if c in [" ", "\t", ",", ";", ":"]:
			if not cur.is_empty():
				words.append(cur)
				cur = []
			i += 1
			continue
		if c in [".", "!", "?"]:
			cur.append({"stop": true})
			i += 1
			continue
		if c == "-":
			i += 1
			continue
		if c == "'" or c == "’":
			cur.append({"tick": true})
			i += 1
			continue
		var matched: String = ""
		for k: String in TLAAI_KEYS:
			if norm_s.substr(i, k.length()) == k:
				matched = k
				break
		if matched == "":
			i += 1
			continue
		i += matched.length()
		if matched == "kh":
			cur.append({"base": "h", "extra": []})
		elif matched == "sh":
			cur.append({"base": "x", "extra": []})
		elif matched == "ł":
			cur.append({"base": "l", "extra": [[2, 50, 30, 28]]})
		elif matched == "ö":
			cur.append({"base": "o", "extra": [[10, 40, 50, 40]]})
		elif matched == "ü":
			cur.append({"base": "u", "extra": [[12, 38, 48, 38]]})
		elif TLAAI_NASAL.has(matched):
			cur.append({"base": str(TLAAI_NASAL[matched]), "extra": [[42, 70, 46, 82], [46, 82, 34, 84]]})
		else:
			cur.append({"base": matched, "extra": []})
	if not cur.is_empty():
		words.append(cur)
	return words


static func _draw_thick_seg(hmap: PackedFloat32Array, mask: PackedFloat32Array, w: int, h: int, x0: float, y0: float, x1: float, y1: float, rad: float, hi_val: float = 1.0) -> void:
	var min_x: int = maxi(1, int(floorf(minf(x0, x1) - rad - 1.5)))
	var max_x: int = mini(w - 2, int(ceilf(maxf(x0, x1) + rad + 1.5)))
	var min_y: int = maxi(1, int(floorf(minf(y0, y1) - rad - 1.5)))
	var max_y: int = mini(h - 2, int(ceilf(maxf(y0, y1) + rad + 1.5)))
	var vx: float = x1 - x0
	var vy: float = y1 - y0
	var l2: float = vx * vx + vy * vy
	for py: int in range(min_y, max_y + 1):
		for px: int in range(min_x, max_x + 1):
			var wx: float = float(px) + 0.5 - x0
			var wy: float = float(py) + 0.5 - y0
			var t: float = clampf((wx * vx + wy * vy) / l2, 0.0, 1.0) if l2 > 1e-5 else 0.0
			var d: float = Vector2(wx - vx * t, wy - vy * t).length()
			if d <= rad + 1.0:
				var cov: float = clampf(1.0 - maxf(0.0, d - rad * 0.55) / maxf(0.4, rad * 0.65), 0.0, 1.0)
				var idx: int = py * w + px
				hmap[idx] = maxf(hmap[idx], cov)
				mask[idx] = maxf(mask[idx], cov * hi_val)


func get_tlaai_plaque_mat(tlaai_text: String, style_scheme: String = "quetzal") -> StandardMaterial3D:
	var ckey: String = style_scheme + "::" + tlaai_text
	if _plaque_cache.has(ckey):
		return _plaque_cache[ckey] as StandardMaterial3D

	var words: Array = tokenize_tlaai(tlaai_text)
	var units: float = 2.4 # Left & right 3-talon slash marks (`tongues-of-krator.html:2201`)
	for wi: int in range(words.size()):
		var wd: Array = words[wi]
		for tk_v: Variant in wd:
			var tk: Dictionary = tk_v
			units += 0.36 if bool(tk.get("tick", false)) else (0.55 if bool(tk.get("stop", false)) else 0.92)
		if wi < words.size() - 1:
			units += 0.42

	var img_h: int = 96
	var img_w: int = clampi(int(roundf(units * 52.0)), 256, 1024)
	var hmap := PackedFloat32Array()
	var mask := PackedFloat32Array()
	hmap.resize(img_w * img_h)
	mask.resize(img_w * img_h)
	hmap.fill(0.0)
	mask.fill(0.0)

	# Carved border frame
	_draw_thick_seg(hmap, mask, img_w, img_h, 6.0, 6.0, float(img_w - 6), 6.0, 2.2, 0.7)
	_draw_thick_seg(hmap, mask, img_w, img_h, 6.0, float(img_h - 6), float(img_w - 6), float(img_h - 6), 2.2, 0.7)
	_draw_thick_seg(hmap, mask, img_w, img_h, 6.0, 6.0, 6.0, float(img_h - 6), 2.2, 0.7)
	_draw_thick_seg(hmap, mask, img_w, img_h, float(img_w - 6), 6.0, float(img_w - 6), float(img_h - 6), 2.2, 0.7)

	var scale_k: float = float(img_w - 36) / maxf(2.0, units * 56.0)
	var cy_off: float = 12.0
	var sy_k: float = (float(img_h) - 24.0) / 88.0
	var cur_x: float = 18.0

	# Left 3-Talon Beast Rider Claw Sign (`M10 6 L20 48 M24 4 L32 48 M38 6 L44 48`)
	for sl: Array in [[10, 10, 20, 74], [24, 8, 32, 74], [38, 10, 44, 74]]:
		_draw_thick_seg(hmap, mask, img_w, img_h, cur_x + float(sl[0]) * scale_k, cy_off + float(sl[1]) * sy_k, cur_x + float(sl[2]) * scale_k, cy_off + float(sl[3]) * sy_k, 2.4, 1.0)
	cur_x += 64.0 * scale_k

	for wi: int in range(words.size()):
		var wd: Array = words[wi]
		for tk_v: Variant in wd:
			var tk: Dictionary = tk_v
			if bool(tk.get("tick", false)):
				_draw_thick_seg(hmap, mask, img_w, img_h, cur_x + 8.0 * scale_k, cy_off + 10.0 * sy_k, cur_x + 8.0 * scale_k, cy_off + 32.0 * sy_k, 2.2, 1.0)
				cur_x += 20.0 * scale_k
			elif bool(tk.get("stop", false)):
				_draw_thick_seg(hmap, mask, img_w, img_h, cur_x + 14.0 * scale_k, cy_off + 46.0 * sy_k, cur_x + 22.0 * scale_k, cy_off + 54.0 * sy_k, 2.6, 1.0)
				_draw_thick_seg(hmap, mask, img_w, img_h, cur_x + 22.0 * scale_k, cy_off + 54.0 * sy_k, cur_x + 14.0 * scale_k, cy_off + 62.0 * sy_k, 2.6, 1.0)
				cur_x += 30.0 * scale_k
			else:
				var bkey: String = str(tk.get("base", "a"))
				var paths: Array = TLAAI_BASE_STROKES.get(bkey, TLAAI_BASE_STROKES["a"])
				for poly_v: Variant in paths:
					for seg_v: Variant in poly_v:
						var sg: Array = seg_v
						_draw_thick_seg(hmap, mask, img_w, img_h,
							cur_x + float(sg[0]) * scale_k, cy_off + float(sg[1]) * sy_k,
							cur_x + float(sg[2]) * scale_k, cy_off + float(sg[3]) * sy_k, 2.3, 0.85)
				for ex_v: Variant in tk.get("extra", []):
					var ex: Array = ex_v
					_draw_thick_seg(hmap, mask, img_w, img_h,
						cur_x + float(ex[0]) * scale_k, cy_off + float(ex[1]) * sy_k,
						cur_x + float(ex[2]) * scale_k, cy_off + float(ex[3]) * sy_k, 2.4, 1.0)
				cur_x += 52.0 * scale_k
		if wi < words.size() - 1:
			# Diamond word-dot (`DOT` at y=40)
			_draw_thick_seg(hmap, mask, img_w, img_h, cur_x + 8.0 * scale_k, cy_off + 38.0 * sy_k, cur_x + 14.0 * scale_k, cy_off + 44.0 * sy_k, 2.2, 0.9)
			cur_x += 24.0 * scale_k

	# Right flanking 3-Talon Claw Sign
	cur_x += 8.0 * scale_k
	for sl2: Array in [[10, 10, 20, 74], [24, 8, 32, 74], [38, 10, 44, 74]]:
		_draw_thick_seg(hmap, mask, img_w, img_h, cur_x + float(sl2[0]) * scale_k, cy_off + float(sl2[1]) * sy_k, cur_x + float(sl2[2]) * scale_k, cy_off + float(sl2[3]) * sy_k, 2.4, 1.0)

	# Palette by tribal style
	var bg_col := Color(0.14, 0.08, 0.05)
	var fg_col := Color(0.92, 0.72, 0.26)
	var hi_col := Color(0.20, 0.82, 0.56)
	var met_v: float = 0.35
	match style_scheme:
		"spider":
			bg_col = Color(0.10, 0.14, 0.22)
			fg_col = Color(0.88, 0.94, 1.0)
			hi_col = Color(0.28, 0.90, 0.82)
			met_v = 0.22
		"raptor", "wingclaw":
			bg_col = Color(0.18, 0.07, 0.06)
			fg_col = Color(0.94, 0.84, 0.66)
			hi_col = Color(0.88, 0.24, 0.18)
			met_v = 0.18
		"longcrawler":
			bg_col = Color(0.16, 0.11, 0.07)
			fg_col = Color(0.90, 0.68, 0.30)
			hi_col = Color(0.92, 0.48, 0.18)
			met_v = 0.42
		"yuni_gate":
			bg_col = Color(0.18, 0.20, 0.22)
			fg_col = Color(0.94, 0.88, 0.72)
			hi_col = Color(0.88, 0.62, 0.20)
			met_v = 0.55

	var alb_img := Image.create(img_w, img_h, false, Image.FORMAT_RGBA8)
	var nrm_img := Image.create(img_w, img_h, false, Image.FORMAT_RGBA8)
	var rgh_img := Image.create(img_w, img_h, false, Image.FORMAT_R8)

	for py: int in range(img_h):
		var grain: float = 0.92 + 0.16 * sin(float(py) * 0.55)
		for px: int in range(img_w):
			var idx: int = py * img_w + px
			var hv: float = hmap[idx]
			var mv: float = mask[idx]
			var c_base: Color = bg_col * grain
			var c_ink: Color = fg_col.lerp(hi_col, clampf((mv - 0.88) * 6.5, 0.0, 1.0))
			alb_img.set_pixel(px, py, c_base.lerp(c_ink, hv))
			rgh_img.set_pixel(px, py, Color(lerpf(0.76, 0.28, hv), 0.0, 0.0, 1.0))

			var hx0: float = hmap[py * img_w + maxi(0, px - 1)]
			var hx1: float = hmap[py * img_w + mini(img_w - 1, px + 1)]
			var hy0: float = hmap[maxi(0, py - 1) * img_w + px]
			var hy1: float = hmap[mini(img_h - 1, py + 1) * img_w + px]
			var nvec := Vector3((hx0 - hx1) * 2.4, (hy0 - hy1) * 2.4, 1.0).normalized()
			nrm_img.set_pixel(px, py, Color(nvec.x * 0.5 + 0.5, nvec.y * 0.5 + 0.5, nvec.z * 0.5 + 0.5, 1.0))

	alb_img.generate_mipmaps()
	nrm_img.generate_mipmaps()
	rgh_img.generate_mipmaps()

	var m := StandardMaterial3D.new()
	m.albedo_texture = ImageTexture.create_from_image(alb_img)
	m.normal_enabled = true
	m.normal_texture = ImageTexture.create_from_image(nrm_img)
	m.roughness_texture = ImageTexture.create_from_image(rgh_img)
	m.metallic = met_v
	m.roughness = 0.85
	_plaque_cache[ckey] = m
	return m


func set_rain_intensity(rain_k: float) -> void:
	if _rain_ripple_mat != null:
		_rain_ripple_mat.set_shader_parameter("rain_intensity", clampf(rain_k, 0.0, 1.0))


func _make_rain_ripple_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_back, diffuse_burley, specular_schlick_ggx;

uniform float rain_intensity = 0.0;
varying vec3 v_wp;

float drop_ring(vec2 p, float t, float seed) {
	vec2 cell = floor(p);
	vec2 f = fract(p) - 0.5;
	float h1 = fract(sin(dot(cell + seed, vec2(127.1, 311.7))) * 43758.5453);
	float h2 = fract(sin(dot(cell + seed, vec2(269.5, 183.3))) * 43758.5453);
	float t_cyc = t * (0.65 + 0.45 * h1) + h2 * 11.37;
	float cyc_id = floor(t_cyc);
	float h_act = fract(sin(dot(cell + vec2(cyc_id * 2.93, seed), vec2(419.2, 371.9))) * 43758.5453);
	if (h_act < 0.74) {
		return 0.0;
	}
	float phase = fract(t_cyc) * 2.10;
	if (phase >= 1.0) {
		return 0.0;
	}
	float h3 = fract(sin(dot(cell + vec2(seed, cyc_id), vec2(173.7, 517.3))) * 43758.5453);
	vec2 jitter = (vec2(fract(h1 + cyc_id * 0.41), fract(h2 + cyc_id * 0.59)) - 0.5) * 0.56;
	float rad = phase * mix(0.18, 0.44, h3);
	float d = length(f - jitter);
	return exp(-abs(d - rad) * 36.0) * (1.0 - phase) * (1.0 - phase);
}

float puddle_rain_field(vec2 wp_xz, float t) {
	vec2 warp = vec2(sin(wp_xz.y * 0.43 + wp_xz.x * 0.21), cos(wp_xz.x * 0.39 - wp_xz.y * 0.27)) * 0.38;
	vec2 q = wp_xz + warp;
	mat2 r27 = mat2(vec2(0.8910, -0.4540), vec2(0.4540, 0.8910));
	mat2 r68 = mat2(vec2(0.3746, -0.9272), vec2(0.9272, 0.3746));
	mat2 r115 = mat2(vec2(-0.4226, -0.9063), vec2(0.9063, -0.4226));
	return drop_ring((r27 * q) * 1.42, t, 0.0)
	     + drop_ring((r68 * q) * 1.97 + vec2(5.7, -3.1), t * 1.14, 17.3)
	     + drop_ring((r115 * q) * 1.03 - vec2(8.3, 4.9), t * 0.91, 41.9);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (rain_intensity <= 0.015) {
		discard;
	}
	float dist_k = 1.0 - smoothstep(16.0, 58.0, length(CAMERA_POSITION_WORLD - v_wp));
	float e_fade = smoothstep(0.50, 0.34, length(UV - vec2(0.5)));
	float rf0 = puddle_rain_field(v_wp.xz, TIME * 1.38);
	float rings = clamp(rf0 * rain_intensity * dist_k, 0.0, 1.4);

	float eps = 0.032;
	float rx = puddle_rain_field(v_wp.xz + vec2(eps, 0.0), TIME * 1.38) - rf0;
	float rz = puddle_rain_field(v_wp.xz + vec2(0.0, eps), TIME * 1.38) - rf0;
	vec3 nrm = normalize(vec3(-rx * 6.5 * rain_intensity * dist_k, -rz * 6.5 * rain_intensity * dist_k, 1.0));

	float puddle_mask = smoothstep(0.28, 0.72, 0.5 + 0.5 * sin(v_wp.x * 0.42 + cos(v_wp.z * 0.37) * 2.1));
	ALBEDO = mix(vec3(0.05, 0.07, 0.08), vec3(0.68, 0.76, 0.82), clamp(rings * 0.42, 0.0, 1.0));
	ALPHA = clamp((puddle_mask * 0.22 * rain_intensity + rings * 0.48) * e_fade, 0.0, 0.78);
	ROUGHNESS = mix(0.05, 0.28, clamp(rings, 0.0, 1.0));
	SPECULAR = 0.88;
	METALLIC = 0.12;
	NORMAL_MAP = nrm * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 0.85;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.render_priority = 2
	return sm


func _build_decal_stain_textures() -> void:
	# Bake 5 crisp 128x128 RGBA + Normal + ORM Decal textures (muddy Beast convoy ruts, damp moss drips,
	# Silk Loft prism-dye spills, Yuni Geomancer crude-oil stains, and Moot campfire char/ash rings)
	var kinds: Array[String] = ["mud_ruts", "wet_moss", "dye_spill", "crude_oil", "char_ash"]
	var sz: int = 128
	for kind: String in kinds:
		var alb := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
		var orm := Image.create(sz, sz, false, Image.FORMAT_RGBA8) # R=AO, G=Roughness, B=Metallic
		for py: int in range(sz):
			var v: float = (float(py) / float(sz - 1)) * 2.0 - 1.0
			for px: int in range(sz):
				var u: float = (float(px) / float(sz - 1)) * 2.0 - 1.0
				var rad: float = sqrt(u * u + v * v)
				var edge_fade: float = clampf(1.0 - smoothstep(0.58, 0.98, rad), 0.0, 1.0)
				var n1: float = 0.5 + 0.5 * sin(u * 9.5 + cos(v * 8.2) * 2.4)
				var n2: float = 0.5 + 0.5 * cos(v * 15.0 - sin(u * 13.0) * 1.9)
				var col := Color(0.1, 0.1, 0.1, 0.0)
				var ao_v: float = 0.72
				var rgh_v: float = 0.65
				var met_v: float = 0.0
				match kind:
					"mud_ruts":
						var rut_l: float = exp(-pow((u + 0.36 + 0.05 * sin(v * 5.0)) / 0.17, 2.0))
						var rut_r: float = exp(-pow((u - 0.36 + 0.05 * cos(v * 5.0)) / 0.17, 2.0))
						var end_f: float = clampf(1.0 - smoothstep(0.65, 0.98, absf(v)), 0.0, 1.0)
						var a_m: float = clampf((maxf(rut_l, rut_r) * 0.92 + n1 * n2 * 0.35 * edge_fade) * end_f, 0.0, 0.88)
						col = Color(0.11, 0.075, 0.042, a_m)
						ao_v = lerpf(1.0, 0.52, a_m)
						rgh_v = lerpf(0.78, 0.22, maxf(rut_l, rut_r))
					"wet_moss":
						var blotch: float = clampf((n1 * 0.65 + n2 * 0.45 - 0.22) * edge_fade, 0.0, 0.82)
						col = Color(0.055 + 0.04 * n2, 0.155 + 0.07 * n1, 0.045, blotch)
						ao_v = lerpf(1.0, 0.58, blotch)
						rgh_v = 0.38
					"dye_spill":
						var splat: float = clampf(smoothstep(0.32, 0.75, edge_fade * (0.55 + 0.45 * sin(atan2(v, u) * 6.0 + n1 * 3.0))), 0.0, 0.86)
						var hue_t: float = clampf(u * 0.5 + 0.5, 0.0, 1.0)
						var c_dye := Color(0.12, 0.56, 0.64).lerp(Color(0.68, 0.14, 0.38), hue_t)
						col = Color(c_dye.r, c_dye.g, c_dye.b, splat)
						rgh_v = 0.26
					"crude_oil":
						var pool: float = clampf(smoothstep(0.28, 0.72, edge_fade * (0.62 + 0.38 * n1)), 0.0, 0.94)
						col = Color(0.018, 0.020, 0.024, pool)
						ao_v = lerpf(1.0, 0.35, pool)
						rgh_v = 0.06
						met_v = 0.25
					"char_ash":
						var soot: float = clampf(edge_fade * (0.72 + 0.28 * n2), 0.0, 0.92)
						var ash_ring: float = exp(-pow((rad - 0.46) / 0.14, 2.0))
						var base_s := Color(0.03, 0.028, 0.026).lerp(Color(0.28, 0.26, 0.24), ash_ring * 0.65)
						col = Color(base_s.r, base_s.g, base_s.b, soot)
						ao_v = 0.45
						rgh_v = 0.94
				alb.set_pixel(px, py, col)
				orm.set_pixel(px, py, Color(ao_v, rgh_v, met_v, col.a))
		alb.generate_mipmaps()
		orm.generate_mipmaps()
		decal_tex[kind] = {
			"albedo": ImageTexture.create_from_image(alb),
			"orm": ImageTexture.create_from_image(orm),
		}


func _build_formline_mat(cat_dir: String, cat_fams: Dictionary, mr_dir: String, mr_fams: Dictionary, gable_mode: bool) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled, diffuse_burley, specular_schlick_ggx;

uniform sampler2D wood_alb : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wood_nrm : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D wood_rgh : hint_default_white, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool gable_pediment = false;

varying vec3 v_wp;

float fl_ovoid(vec2 p, vec2 half_sz, float corner_r) {
	// Classic NW-Coast / Quetzal Formline ovoid: slightly arched top, flattened base
	p.y -= 0.12 * half_sz.y * (1.0 - clamp((p.x / max(half_sz.x, 1e-4)) * (p.x / max(half_sz.x, 1e-4)), 0.0, 1.0));
	vec2 q = abs(p) - (half_sz - vec2(corner_r));
	return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - corner_r;
}

float fl_uform(vec2 p, vec2 sz) {
	vec2 q = vec2(abs(p.x) - sz.x * 0.62, p.y);
	float arch = length(vec2(q.x, max(0.0, q.y - sz.y * 0.25))) - sz.x * 0.38;
	float legs = max(abs(q.x) - sz.x * 0.24, max(-p.y - sz.y * 0.85, p.y - sz.y * 0.30));
	return min(arch, legs);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 wuv = UV;
	vec3 grain = texture(wood_alb, wuv * vec2(2.4, 1.6)).rgb;
	vec3 nrm = texture(wood_nrm, wuv * vec2(2.4, 1.6)).rgb;
	float rgh = texture(wood_rgh, wuv * vec2(2.4, 1.6)).r;

	// Base carved rich Mahogany ground
	vec3 mahog = grain * vec3(0.38, 0.135, 0.068);
	vec3 ebony = grain * vec3(0.055, 0.042, 0.036);
	vec3 crimson = mix(vec3(0.54, 0.072, 0.052), grain * vec3(0.72, 0.10, 0.07), 0.35);
	vec3 emerald = mix(vec3(0.065, 0.36, 0.20), grain * vec3(0.11, 0.48, 0.26), 0.30);
	vec3 gilt = vec3(0.86, 0.66, 0.26);

	vec2 fp;
	if (gable_pediment) {
		// Symmetric Heraldic Quetzal-Serpent Formline across UV [0..1]x[0..1] gable tympanum
		fp = vec2((UV.x - 0.5) * 2.4, (UV.y - 0.38) * 1.9);
	} else {
		// Repeating Horizontal Formline Frieze Band (world-scaled if UV is unstretched, else tiled UV)
		float rx = fract(UV.x * 3.0) * 2.0 - 1.0;
		float ry = clamp(UV.y, 0.0, 1.0) * 2.0 - 1.0;
		fp = vec2(rx, ry * 0.88);
	}

	float d_outer_ov = fl_ovoid(fp, vec2(0.58, 0.40), 0.18);
	float d_inner_ov = fl_ovoid(fp - vec2(0.0, -0.02), vec2(0.32, 0.20), 0.10);
	float d_eye_pupil = fl_ovoid(fp - vec2(0.0, -0.02), vec2(0.14, 0.09), 0.05);
	float d_wing_u = fl_uform(vec2(abs(fp.x) - 0.76, fp.y * 0.92), vec2(0.28, 0.42));
	float d_split_cleft = abs(abs(fp.x) - 0.76) - 0.045;

	// Border rails at top & bottom of frieze
	float border_band = smoothstep(0.04, 0.01, 1.0 - abs(UV.y * 2.0 - 1.0) - 0.06);
	float gilt_pinstripe = exp(-pow((abs(UV.y * 2.0 - 1.0) - 0.84) / 0.028, 2.0));

	// Layer composition: Mahogany ground -> Crimson secondary U-forms & inner eye-ring -> Emerald tertiary eye/cleft -> Ebony primary formline
	vec3 col = mahog;
	float met = 0.03;
	float rough = clamp(rgh * 0.84 + 0.12, 0.24, 0.88);
	float relief = 0.0;

	// Secondary Crimson U-wing & ovoid ring
	float m_wing = 1.0 - smoothstep(-0.015, 0.015, d_wing_u);
	col = mix(col, crimson, m_wing);
	relief += m_wing * 0.35;

	// Primary Ebony Formline Ovoid body (thick outer ring)
	float m_prim_ov = (1.0 - smoothstep(-0.015, 0.015, d_outer_ov)) * smoothstep(-0.015, 0.015, d_inner_ov + 0.09);
	col = mix(col, ebony, m_prim_ov);
	relief += m_prim_ov * 0.65;

	// Secondary Crimson Eyelid Ring inside ovoid
	float m_crim_ring = (1.0 - smoothstep(-0.012, 0.012, d_inner_ov + 0.08)) * smoothstep(-0.012, 0.012, d_eye_pupil);
	col = mix(col, crimson, m_crim_ring);
	relief += m_crim_ring * 0.45;

	// Tertiary Emerald-Jade Eye Core & Wing Feather Clefts
	float m_jade_core = 1.0 - smoothstep(-0.012, 0.012, d_eye_pupil);
	float m_jade_cleft = m_wing * (1.0 - smoothstep(0.0, 0.02, d_split_cleft));
	float m_jade = clamp(m_jade_core + m_jade_cleft, 0.0, 1.0);
	col = mix(col, emerald, m_jade);
	rough = mix(rough, 0.26, m_jade);
	relief += m_jade * 0.55;

	// Ebony border rails + Gilt-Bronze pinstripe highlight
	col = mix(col, crimson, border_band * 0.85);
	col = mix(col, gilt, clamp(gilt_pinstripe, 0.0, 1.0) * 0.78);
	met = mix(met, 0.78, clamp(gilt_pinstripe, 0.0, 1.0) * 0.78);

	// Carved wood bevel normal perturbation from relief field
	vec2 r_grad = vec2(dFdx(relief), dFdy(relief)) * 2.6;
	vec3 carved_n = normalize(vec3((nrm.xy * 2.0 - 1.0) * 0.55 - r_grad, 1.0));

	ALBEDO = col;
	ROUGHNESS = rough;
	METALLIC = met;
	SPECULAR = 0.42;
	NORMAL_MAP = carved_n * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 0.75;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("gable_pediment", gable_mode)
	var use_dir: String = cat_dir
	var mf: Dictionary = (cat_fams.get("mahogany", {}) as Dictionary).get("files", {}) as Dictionary
	if mf.is_empty():
		use_dir = mr_dir
		mf = (mr_fams.get("timber", {}) as Dictionary).get("files", {}) as Dictionary
	sm.set_shader_parameter("wood_alb", KratorKmat._tex(use_dir + "/" + str(mf.get("map", "timber.albedo.webp")), tex_cache))
	sm.set_shader_parameter("wood_nrm", KratorKmat._tex(use_dir + "/" + str(mf.get("normalMap", "timber.normal.webp")), tex_cache))
	sm.set_shader_parameter("wood_rgh", KratorKmat._tex(use_dir + "/" + str(mf.get("roughnessMap", "timber.rough.webp")), tex_cache))
	return sm
