extends RefCounted
## PBR Jimjam + Longsong Interior Material Library & Jamṭōkku Script Frieze Generator for Godot-Native Skywatch.
## - True world-metre PBR shader (`_world_pbr_shader`) so every `BoxMesh` wall & `CylinderMesh` column tiles
##   strictly in metres (`brick` & `band_brick` = 1.92 m -> 0.24 x 0.08 m courses; `marble` = 2.40 m -> zero pinch seams!).
## - Loads Longsong PBR interior textures (`settlements/longsong/tex`: `books`, `rug`, `wood`, `paving`, `wall`, `redwash`,
##   `gilt`, `mosaic`, `mandala`, `valance`) for Longsong-grade interiors.
## - Canonical Jamṭōkku (`lore/tongues-of-krator.html`) rounded palm-leaf stacked syllable block-seal & Three-Wheels
##   embossed plaque generator (zero English text in-world!).

var mats: Dictionary = {}
var tex_cache: Dictionary = {}
var _books_mat_cache: Dictionary = {}
var _sign_mat_cache: Dictionary = {}

var _world_pbr_shader: Shader = null
var _uv_pbr_shader: Shader = null
var _lit_window_mat: ShaderMaterial = null
var _stained_glass_mat: ShaderMaterial = null
var _star_vault_mat: ShaderMaterial = null
var _canyon_terrain_mat: ShaderMaterial = null

# Canonical Jamṭōkku rounded palm-leaf alphabet (`lore/tongues-of-krator.html` lines 4876-4909, 40x40 cell)
const JT_CURL: String = "M11 7 Q5 1 3 7 Q2 12 8 11"
const JT_LONG: String = "M33 32 Q40 24 36 14"
const JT_VOWELS: String = "aeiou"
const JT_CONSONANTS: Array[String] = [
	"ch", "sh", "p", "b", "t", "ṭ", "d", "ḍ", "k", "g", "j", "s", "h", "f", "v", "m", "n", "ṅ", "l", "ḷ", "r", "y", "'"
]
const JT_GLYPHS: Dictionary = {
	"a": ["M29 13 Q9 6 8 22 Q8 35 20 34 Q30 32 30 18 Q30 30 34 35", false],
	"e": ["M10 22 Q32 22 30 14 Q24 6 14 10 Q6 16 8 26 Q12 36 30 32", false],
	"i": ["M20 15 Q16 27 20 34 Q24 38 30 32 M18 7 Q20 4 22 7 Q20 10 18 7", false],
	"o": ["M20 8 Q6 8 7 22 Q8 35 20 35 Q32 35 33 22 Q33 9 21 9 Q27 13 24 19", false],
	"u": ["M8 10 Q8 34 20 34 Q32 34 32 10 Q32 26 36 34", false],
	"p": ["M12 10 Q11 26 12 38 M12 13 Q30 5 30 18 Q30 30 12 24", false],
	"b": ["M11 4 Q10 20 11 33 Q26 40 30 26 Q32 14 12 18", false],
	"t": ["M8 15 Q20 11 32 15 M20 7 Q16 26 20 33 Q26 38 32 30", false],
	"ṭ": ["M8 15 Q20 11 32 15 M20 7 Q16 26 20 33 Q26 38 32 30", true],
	"d": ["M29 4 Q30 20 29 34 Q14 40 10 26 Q8 14 28 18", false],
	"ḍ": ["M29 4 Q30 20 29 34 Q14 40 10 26 Q8 14 28 18", true],
	"k": ["M11 4 Q10 22 11 36 M30 12 Q16 20 12 24 Q24 26 32 36", false],
	"g": ["M30 12 Q10 6 9 18 Q9 28 28 24 Q30 34 24 38 Q14 40 10 34", false],
	"ch": ["M32 12 Q20 4 10 14 Q4 26 14 34 Q24 38 32 30 M22 16 Q27 21 22 26", false],
	"j": ["M24 13 Q24 30 22 36 Q16 42 8 34 M22 5 Q24 2 26 5 Q24 8 22 5", false],
	"s": ["M30 10 Q18 4 12 12 Q8 20 20 22 Q32 24 28 32 Q22 40 8 32", false],
	"sh": ["M30 10 Q18 4 12 12 Q8 20 20 22 Q32 24 28 32 Q22 40 8 32", true],
	"h": ["M11 4 Q10 22 11 36 M11 22 Q20 12 28 18 Q32 24 30 36", false],
	"f": ["M29 8 Q18 3 18 14 Q18 28 16 38 M9 20 Q18 18 29 22", false],
	"v": ["M8 12 Q14 34 20 36 Q26 34 32 12 Q34 8 30 8", false],
	"m": ["M6 34 Q6 14 14 14 Q20 14 20 26 Q20 14 28 14 Q34 14 34 34", false],
	"n": ["M10 34 Q10 14 20 14 Q30 14 30 34", false],
	"ṅ": ["M10 34 Q10 14 20 14 Q30 14 30 34", true],
	"l": ["M18 4 Q16 24 18 32 Q22 38 30 34", false],
	"ḷ": ["M18 4 Q16 24 18 32 Q22 38 30 34", true],
	"r": ["M11 34 Q10 19 13 16 Q21 10 31 16", false],
	"y": ["M8 12 Q14 30 20 28 Q30 26 32 12 M20 28 Q20 38 12 38", false],
	"'": ["M17 10 Q27 14 22 22 Q17 28 22 33", false],
}


func build_all(repo_root: String) -> void:
	_world_pbr_shader = _build_world_pbr_shader()
	_uv_pbr_shader = _build_uv_pbr_shader()

	var jj_dir: String = repo_root + "/settlements/jimjam/tex"
	var jj_pack: Variant = KData.read_json(jj_dir + "/pack.json")
	var jj_fams: Dictionary = {}
	if jj_pack is Dictionary and (jj_pack as Dictionary).get("families") is Dictionary:
		jj_fams = (jj_pack as Dictionary)["families"] as Dictionary

	var ls_dir: String = repo_root + "/settlements/longsong/tex"
	var ls_pack: Variant = KData.read_json(ls_dir + "/pack.json")
	var ls_fams: Dictionary = {}
	if ls_pack is Dictionary and (ls_pack as Dictionary).get("families") is Dictionary:
		ls_fams = (ls_pack as Dictionary)["families"] as Dictionary

	# 1. Core Jimjam Architectural Masonry (True 1:1 World-Metre Scale: 1.92 m = 0.24 x 0.08 m bricks; 2.40 m marble!)
	mats["brick"] = _make_world_pbr(jj_dir, jj_fams, "brick", Vector2(1.92, 1.92), Vector3.ONE, false, 0.0, 0.90, 0.10)
	mats["band_brick"] = _make_world_pbr(jj_dir, jj_fams, "bandBrick", Vector2(1.92, 1.71), Vector3.ONE, false, 0.0, 0.90, 0.08)
	mats["brick_dark"] = _make_world_pbr(jj_dir, jj_fams, "brickDark", Vector2(1.70, 1.70), Vector3.ONE, false, 0.0, 0.90, 0.08)
	mats["brick_deep"] = _make_world_pbr(jj_dir, jj_fams, "brickDeep", Vector2(1.44, 1.20), Vector3.ONE, false, 0.0, 0.90, 0.08)
	mats["brick_ochre"] = _make_world_pbr(jj_dir, jj_fams, "brickYellow", Vector2(1.92, 1.92), Vector3.ONE, false, 0.0, 0.90, 0.08)
	mats["marble"] = _make_world_pbr(jj_dir, jj_fams, "marble", Vector2(2.40, 2.40), Vector3(1.0, 0.98, 0.95), false, 0.0, 0.85, 0.06)
	mats["marble_warm"] = _make_world_pbr(jj_dir, jj_fams, "marble", Vector2(2.20, 2.20), Vector3(0.98, 0.90, 0.78), false, 0.0, 0.85, 0.06)
	mats["ochre_plaster"] = _make_world_pbr(jj_dir, jj_fams, "ochre", Vector2(3.60, 3.60), Vector3.ONE, false, 0.0, 0.80, 0.10)
	mats["rubble"] = _make_world_pbr(jj_dir, jj_fams, "rubbleK", Vector2(2.20, 2.20), Vector3(0.76, 0.68, 0.62), false, 0.0, 0.95, 0.12)
	mats["basalt_plinth"] = _make_world_pbr(jj_dir, jj_fams, "concrete", Vector2(2.00, 2.00), Vector3(0.28, 0.30, 0.34), false, 0.0, 0.85, 0.08)
	mats["floor_flagstone"] = _make_world_pbr(ls_dir, ls_fams, "paving", Vector2(2.00, 2.00), Vector3(0.68, 0.62, 0.55), true, 0.0, 1.0, 0.10)
	# Sunray disc for round plazas (`UV 0..1` on top of circular discs!)
	mats["sunray_floor"] = _make_uv_pbr(jj_dir, jj_fams, "sunray", Vector2(1.0, 1.0), Vector3(1.0, 0.95, 0.86), false, 0.0, 0.85)
	mats["sunray_disc"] = mats["sunray_floor"]

	# 2. Curved Domes & Patterned Minaret Shafts (Seamless World-Metre Triplanar!)
	mats["domeGold"] = _make_world_pbr(jj_dir, jj_fams, "domeGold", Vector2(1.50, 1.63), Vector3(1.04, 0.92, 0.62), false, 0.88, 0.90, 0.04)
	mats["domeSlate"] = _make_world_pbr(jj_dir, jj_fams, "domeSlate", Vector2(1.50, 1.61), Vector3(0.84, 0.90, 0.95), false, 0.32, 0.90, 0.04)
	mats["domeTerracotta"] = _make_world_pbr(jj_dir, jj_fams, "domeTerracotta", Vector2(1.50, 1.62), Vector3.ONE, false, 0.05, 0.90, 0.05)
	mats["verdigris"] = _make_world_pbr(jj_dir, jj_fams, "verdigris", Vector2(2.00, 2.00), Vector3(0.78, 0.98, 0.90), false, 0.42, 0.85, 0.06)
	mats["teal_frieze"] = _make_world_pbr(jj_dir, jj_fams, "verdigris", Vector2(1.20, 1.20), Vector3(0.28, 0.78, 0.76), false, 0.18, 0.85, 0.04)

	for pat_k: String in ["shaft_spiral", "shaft_chevron", "shaft_diamond", "shaft_fleur", "shaft_tracery"]:
		mats[pat_k] = _make_world_pbr(jj_dir, jj_fams, pat_k, Vector2(1.35, 1.35), Vector3(1.0, 0.94, 0.86), false, 0.0, 0.95, 0.03)

	# 3. Longsong-Grade PBR Interior Materials (`settlements/longsong/tex`)
	# Real normal-mapped carved wood grain with true linear dark rosewood & golden teak colours!
	mats["timber_dark"] = _make_world_pbr(ls_dir, ls_fams, "wood", Vector2(1.40, 1.40), Vector3(0.068, 0.028, 0.014), true, 0.0, 1.0, 0.05)
	mats["timber_teak"] = _make_world_pbr(ls_dir, ls_fams, "wood", Vector2(1.45, 1.45), Vector3(0.160, 0.058, 0.022), true, 0.0, 1.0, 0.05)
	mats["timber_warm"] = _make_world_pbr(ls_dir, ls_fams, "wood", Vector2(1.55, 1.55), Vector3(0.275, 0.112, 0.038), true, 0.0, 0.95, 0.05)
	# Object-UV carved wood PBR for rotating doors (grain moves rigidly with door leaf — zero world-UV swimming!)
	mats["door_teak_uv"] = _make_uv_pbr(ls_dir, ls_fams, "wood", Vector2(2.40, 3.60), Vector3(0.185, 0.068, 0.025), true, 0.0, 1.0)
	mats["door_rosewood_uv"] = _make_uv_pbr(ls_dir, ls_fams, "wood", Vector2(2.40, 3.60), Vector3(0.068, 0.026, 0.012), true, 0.0, 1.0)
	mats["door_panel_uv"] = _make_uv_pbr(ls_dir, ls_fams, "wood", Vector2(3.00, 3.00), Vector3(0.245, 0.095, 0.032), true, 0.0, 0.95)
	mats["wood_floor"] = _make_world_pbr(ls_dir, ls_fams, "slat", Vector2(1.35, 1.35), Vector3(0.195, 0.082, 0.029), true, 0.0, 0.90, 0.06)
	mats["interior_paving"] = _make_world_pbr(ls_dir, ls_fams, "paving", Vector2(1.85, 1.85), Vector3(0.76, 0.71, 0.64), true, 0.0, 0.95, 0.06)
	mats["interior_ashlar"] = _make_world_pbr(ls_dir, ls_fams, "ashlar", Vector2(1.90, 1.90), Vector3(0.84, 0.80, 0.74), true, 0.0, 0.95, 0.06)
	mats["plaster_cream"] = _make_world_pbr(ls_dir, ls_fams, "wall", Vector2(2.60, 2.60), Vector3(0.92, 0.87, 0.78), true, 0.0, 0.85, 0.06)
	mats["plaster_ochre"] = _make_world_pbr(ls_dir, ls_fams, "wall", Vector2(2.60, 2.60), Vector3(0.88, 0.70, 0.44), true, 0.0, 0.85, 0.06)
	mats["redwash"] = _make_world_pbr(ls_dir, ls_fams, "redwash", Vector2(2.60, 2.60), Vector3.ONE, false, 0.0, 0.90, 0.06)
	mats["gilt_bronze"] = _make_world_pbr(ls_dir, ls_fams, "gilt", Vector2(1.15, 1.15), Vector3(1.05, 0.86, 0.42), false, 0.90, 1.0, 0.03)
	mats["mosaic_band"] = _make_world_pbr(ls_dir, ls_fams, "mosaic", Vector2(1.60, 0.92), Vector3.ONE, false, 0.08, 0.95, 0.0)
	mats["valance_cloth"] = _make_uv_pbr(ls_dir, ls_fams, "valance", Vector2(2.0, 1.0), Vector3.ONE, false, 0.0, 0.90)
	mats["mandala_floor"] = _make_uv_pbr(ls_dir, ls_fams, "mandala", Vector2(1.0, 1.0), Vector3.ONE, false, 0.05, 0.85)

	# Full-bordered woven Longsong carpets (`UV 0..1` across carpet top quad so borders frame all 4 edges!)
	mats["rug_crimson"] = _make_uv_pbr(ls_dir, ls_fams, "rug", Vector2(1.0, 1.0), Vector3(1.06, 0.94, 0.90), false, 0.0, 1.0)
	mats["rug_saffron"] = _make_uv_pbr(ls_dir, ls_fams, "rug", Vector2(1.0, 1.0), Vector3(1.12, 0.98, 0.74), false, 0.0, 1.0)
	mats["rug_indigo"] = _make_uv_pbr(ls_dir, ls_fams, "rug", Vector2(1.0, 1.0), Vector3(0.76, 0.88, 1.18), false, 0.0, 1.0)

	# Base Longsong `books` family stored for `get_books_mat(uv_scale)` per-shelf-pitch lookup!
	mats["_ls_dir"] = ls_dir
	mats["_ls_fams"] = ls_fams
	mats["books_default"] = get_books_mat(Vector2(1.6, 3.2))

	# 4. Astronomical Metals, Cane, Palm-Leaf Manuscripts, Silk & Glass
	mats["brass"] = _make_pbr_metal(Color(0.88, 0.68, 0.28), 0.92, 0.22)
	mats["brass_dark"] = _make_pbr_metal(Color(0.54, 0.40, 0.18), 0.86, 0.34)
	mats["copper_tube"] = _make_pbr_metal(Color(0.76, 0.44, 0.26), 0.88, 0.26)
	mats["iron_rail"] = _make_pbr_metal(Color(0.34, 0.37, 0.42), 0.42, 0.48)
	mats["cane_wicker"] = _make_pbr_metal(Color(0.76, 0.62, 0.36), 0.0, 0.78)
	mats["palm_paper"] = _make_pbr_metal(Color(0.88, 0.80, 0.58), 0.0, 0.74)
	mats["cotton_cream"] = _make_pbr_metal(Color(0.93, 0.89, 0.81), 0.0, 0.84)
	mats["silk_turquoise"] = _make_pbr_metal(Color(0.18, 0.60, 0.58), 0.06, 0.56)
	mats["silk_rose"] = _make_pbr_metal(Color(0.72, 0.24, 0.30), 0.06, 0.56)
	mats["terracotta_pot"] = _make_pbr_metal(Color(0.72, 0.35, 0.18), 0.0, 0.66)

	var lens_m := StandardMaterial3D.new()
	lens_m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lens_m.albedo_color = Color(0.24, 0.56, 0.78, 0.58)
	lens_m.metallic = 0.35
	lens_m.roughness = 0.05
	lens_m.emission_enabled = true
	lens_m.emission = Color(0.14, 0.34, 0.52)
	lens_m.emission_energy_multiplier = 0.45
	lens_m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["lens_glass"] = lens_m

	var clear_glass := StandardMaterial3D.new()
	clear_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	clear_glass.albedo_color = Color(0.58, 0.76, 0.84, 0.34)
	clear_glass.metallic = 0.18
	clear_glass.roughness = 0.07
	clear_glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["clear_glass"] = clear_glass

	var sun_m := StandardMaterial3D.new()
	sun_m.albedo_color = Color(1.0, 0.86, 0.42)
	sun_m.emission_enabled = true
	sun_m.emission = Color(1.0, 0.74, 0.24)
	sun_m.emission_energy_multiplier = 4.2
	sun_m.roughness = 0.18
	mats["orrery_sun"] = sun_m

	var giant_m := StandardMaterial3D.new()
	giant_m.albedo_color = Color(0.32, 0.62, 0.74)
	giant_m.metallic = 0.15
	giant_m.roughness = 0.36
	giant_m.emission_enabled = true
	giant_m.emission = Color(0.16, 0.36, 0.46)
	giant_m.emission_energy_multiplier = 0.55
	mats["orrery_giant"] = giant_m

	var ember_m := StandardMaterial3D.new()
	ember_m.albedo_color = Color(1.0, 0.52, 0.14)
	ember_m.emission_enabled = true
	ember_m.emission = Color(1.0, 0.46, 0.10)
	ember_m.emission_energy_multiplier = 3.6
	mats["ember_glow"] = ember_m

	var wick_m := StandardMaterial3D.new()
	wick_m.albedo_color = Color(1.0, 0.78, 0.32)
	wick_m.emission_enabled = true
	wick_m.emission = Color(1.0, 0.68, 0.22)
	wick_m.emission_energy_multiplier = 4.5
	mats["lamp_flame"] = wick_m

	mats["robe_crimson"] = _make_pbr_metal(Color(0.58, 0.13, 0.14), 0.0, 0.82)
	mats["robe_saffron"] = _make_pbr_metal(Color(0.84, 0.54, 0.14), 0.0, 0.80)
	mats["robe_indigo"] = _make_pbr_metal(Color(0.14, 0.22, 0.44), 0.0, 0.82)
	# the dormitory bunks' bedding (`sw_interiors.build_charpoy_bunk`), from the material library's cloth sets: a quilted
	# cover in each of the robes' dyes, and a coarse cotton gadda and bolster
	var lib_dir: String = repo_root + "/core/materials/library"
	for qd: Array in [["quilt_saffron", Color(0.84, 0.54, 0.14)], ["quilt_indigo", Color(0.20, 0.28, 0.52)], ["quilt_crimson", Color(0.62, 0.15, 0.16)], ["quilt_rose", Color(0.74, 0.30, 0.36)]]:
		mats[str(qd[0])] = _make_lib_pbr(lib_dir, "cloth.quilted", 0.596, Vector2(0.55, 0.55), (qd[1] as Color).srgb_to_linear())
	mats["gadda_cotton"] = _make_lib_pbr(lib_dir, "cloth.cotton.coarse", 0.537, Vector2(0.45, 0.45), Color(0.93, 0.89, 0.81).srgb_to_linear())
	mats["robe_ivory"] = _make_pbr_metal(Color(0.88, 0.84, 0.75), 0.0, 0.78)
	mats["skin_warm"] = _make_pbr_metal(Color(0.68, 0.48, 0.36), 0.0, 0.68)
	mats["dome_liner"] = _make_world_pbr(ls_dir, ls_fams, "vault", Vector2(2.20, 2.20), Vector3(0.42, 0.34, 0.28), true, 0.0, 0.90, 0.05)
	mats["awning_red"] = _build_striped_awning_shader(Vector3(0.68, 0.14, 0.12), Vector3(0.92, 0.84, 0.68))
	mats["awning_teal"] = _build_striped_awning_shader(Vector3(0.10, 0.44, 0.42), Vector3(0.90, 0.78, 0.44))

	# Three-Wheels Hanging Silk Banner Material (`jimjam_court_banner`)
	mats["banner_three_wheels"] = _build_three_wheels_banner_mat()

	_lit_window_mat = _build_lit_window_shader()
	mats["lit_window"] = _lit_window_mat

	_stained_glass_mat = _build_stained_glass_shader()
	mats["stained_glass"] = _stained_glass_mat

	_star_vault_mat = _build_star_vault_shader()
	mats["star_vault"] = _star_vault_mat

	_canyon_terrain_mat = _build_canyon_terrain_shader(jj_dir, jj_fams)
	mats["canyon_terrain"] = _canyon_terrain_mat


func get_mat(key: String) -> Material:
	if mats.has(key) and mats[key] is Material:
		return mats[key] as Material
	return mats["brick"] as Material


func get_books_mat(uv_sc: Vector2, uv_off: Vector2 = Vector2.ZERO) -> Material:
	var ckey: String = "%.2f_%.2f_%.2f_%.2f" % [uv_sc.x, uv_sc.y, uv_off.x, uv_off.y]
	if _books_mat_cache.has(ckey):
		return _books_mat_cache[ckey] as Material
	var ls_dir: String = str(mats.get("_ls_dir", ""))
	var ls_fams: Dictionary = mats.get("_ls_fams", {}) as Dictionary
	var m: Material = _make_uv_pbr(ls_dir, ls_fams, "books", uv_sc, Vector3.ONE, false, 0.0, 1.0, uv_off)
	_books_mat_cache[ckey] = m
	return m


func update_time_of_day(sun_alt_rad: float, lighting_off: bool) -> void:
	var night_k: float = 0.0 if lighting_off else clampf((0.18 - sun_alt_rad) / 0.30, 0.0, 1.0)
	var day_k: float = clampf((sun_alt_rad + 0.08) / 0.35, 0.0, 1.0)
	if _lit_window_mat != null:
		_lit_window_mat.set_shader_parameter("night_glow", lerpf(0.0, 1.45, night_k))
	if _stained_glass_mat != null:
		var sg_e: float = 0.0 if lighting_off and night_k > 0.5 else lerpf(0.95, 0.85, day_k)
		_stained_glass_mat.set_shader_parameter("back_glow", sg_e)


# ---------------------------------------------------------------------------
# True World-Metre Architectural PBR Shader (Zero Box Stretch, Zero Column Seams!)
# ---------------------------------------------------------------------------
static func _build_world_pbr_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

uniform bool has_albedo = false;
uniform bool has_normal = false;
uniform bool has_rough = false;
uniform bool greyscale_tint = false;
uniform float source_mean = 0.5;

uniform vec2 tile_m = vec2(1.92, 1.92);
uniform vec3 colour = vec3(1.0, 1.0, 1.0);
uniform float metal = 0.0;
uniform float specular_k = 0.45;
uniform float roughness_lift = 0.08;
uniform float normal_scale = 0.90;
uniform float macro_var = 0.08;
uniform bool crease_uv2 = false;
uniform float edge_bevel : hint_range(0.0, 0.25) = 0.0;

varying vec3 v_pm;
varying vec3 v_ln;
varying vec3 v_wp;
varying vec2 v_ioff;
varying vec2 v_crease;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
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
	vec3 q0 = dFdx(VERTEX), q1 = dFdy(VERTEX);
	vec3 N_geom = length(NORMAL) > 1e-5 ? normalize(NORMAL) : vec3(0.0, 0.0, 1.0);
	float edge_wear = 0.0;
	if (crease_uv2 && edge_bevel > 0.0005) {
		vec3 q1perp = cross(q1, N_geom), q0perp = cross(N_geom, q0);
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
				N_geom = normalize(N_geom + tilt * aa_fade);
				NORMAL = N_geom;
			}
		}
	}

	vec3 ln = normalize(v_ln);
	vec3 bw = pow(abs(ln), vec3(6.0));
	bw /= max(bw.x + bw.y + bw.z, 1e-5);

	vec2 inv_t = 1.0 / max(tile_m, vec2(0.05));
	// Exact 1:1 metre UVs on walls of ANY BoxMesh size & seamless triplanar around CylinderMesh columns!
	vec2 uv_x = vec2(v_pm.z + v_ioff.x, -v_wp.y) * inv_t;
	vec2 uv_y = (v_pm.xz + v_ioff) * inv_t;
	vec2 uv_z = vec2(v_pm.x + v_ioff.y, -v_wp.y) * inv_t;

	vec3 alb = colour;
	if (has_albedo) {
		vec3 tx = texture(albedo_tex, uv_x).rgb * bw.x
		        + texture(albedo_tex, uv_y).rgb * bw.y
		        + texture(albedo_tex, uv_z).rgb * bw.z;
		if (greyscale_tint) {
			float lum = dot(tx, vec3(0.299, 0.587, 0.114)) / max(source_mean, 0.14);
			alb = clamp(colour * lum, vec3(0.01), vec3(1.5));
		} else {
			alb = tx * colour;
		}
	}

	float mac = 1.0 + (vnoise(v_wp.xz * 0.22 + vec2(v_wp.y * 0.19)) - 0.5) * (macro_var * 2.0);
	ALBEDO = alb * mac * (1.0 + 0.06 * edge_wear);
	METALLIC = metal;
	SPECULAR = specular_k;

	float rgh = 0.68;
	if (has_rough) {
		rgh = texture(rough_tex, uv_x).r * bw.x
		    + texture(rough_tex, uv_y).r * bw.y
		    + texture(rough_tex, uv_z).r * bw.z;
		rgh = clamp(rgh + roughness_lift, 0.06, 0.98);
	}
	ROUGHNESS = clamp(rgh - 0.045 * edge_wear, 0.05, 0.98);

	if (has_normal) {
		vec2 nx = (texture(normal_tex, uv_x).rg * 2.0 - 1.0) * normal_scale;
		vec2 ny = (texture(normal_tex, uv_y).rg * 2.0 - 1.0) * normal_scale;
		vec2 nz = (texture(normal_tex, uv_z).rg * 2.0 - 1.0) * normal_scale;
		vec3 dp_loc = vec3(0.0, -nx.y, nx.x * sign(ln.x)) * bw.x
		            + vec3(ny.x, 0.0, ny.y) * bw.y
		            + vec3(nz.x * sign(ln.z), -nz.y, 0.0) * bw.z;
		mat3 m_rot = mat3(normalize(MODEL_MATRIX[0].xyz), normalize(MODEL_MATRIX[1].xyz), normalize(MODEL_MATRIX[2].xyz));
		vec3 dp_view = mat3(VIEW_MATRIX) * m_rot * dp_loc;
		NORMAL = normalize(N_geom + dp_view * 0.55);
	}
}
"""
	return sh


static func _build_uv_pbr_shader() -> Shader:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D normal_tex : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rough_tex : hint_roughness_r, filter_linear_mipmap_anisotropic, repeat_enable;

uniform bool has_albedo = false;
uniform bool has_normal = false;
uniform bool has_rough = false;
uniform bool greyscale_tint = false;
uniform float source_mean = 0.5;

uniform vec2 uv_scale = vec2(1.0, 1.0);
uniform vec2 uv_offset = vec2(0.0, 0.0);
uniform vec3 colour = vec3(1.0, 1.0, 1.0);
uniform float metal = 0.0;
uniform float specular_k = 0.35;
uniform float normal_scale = 1.0;

void fragment() {
	vec2 uv = UV * uv_scale + uv_offset;
	vec3 alb = colour;
	if (has_albedo) {
		vec3 tx = texture(albedo_tex, uv).rgb;
		if (greyscale_tint) {
			float lum = dot(tx, vec3(0.299, 0.587, 0.114)) / max(source_mean, 0.14);
			alb = clamp(colour * lum, vec3(0.01), vec3(1.5));
		} else {
			alb = tx * colour;
		}
	}
	ALBEDO = alb;
	METALLIC = metal;
	SPECULAR = specular_k;
	ROUGHNESS = has_rough ? clamp(texture(rough_tex, uv).r + 0.06, 0.08, 0.98) : 0.72;
	if (has_normal) {
		NORMAL_MAP = texture(normal_tex, uv).rgb;
		NORMAL_MAP_DEPTH = normal_scale;
	}
}
"""
	return sh


## a material from one of the library's sets (`core/materials/library/<set>`: its `meta.json` names the maps), on the
## world-metre triplanar shader, tinted from the set's grey by its mean brightness; flat `col` if the set is missing
func _make_lib_pbr(lib_dir: String, set_id: String, mean: float, tile_sz: Vector2, col: Color) -> Material:
	var sdir: String = lib_dir + "/" + set_id
	var meta: Variant = KData.read_json(sdir + "/meta.json")
	var maps: Dictionary = (meta as Dictionary).get("maps", {}) as Dictionary if meta is Dictionary else {}
	var fams := {set_id: {"files": maps, "tint": {"sourceMean": mean}}}
	return _make_world_pbr(sdir, fams, set_id, tile_sz, Vector3(col.r, col.g, col.b), true, 0.0, 0.9, 0.03)


func _make_world_pbr(
	tex_dir: String,
	fams: Dictionary,
	fam: String,
	tile_sz: Vector2,
	tint_col: Vector3,
	is_greyscale: bool,
	metal_override: float,
	nrm_scale: float,
	macro_v: float
) -> Material:
	if not fams.has(fam):
		return _make_pbr_metal(Color(tint_col.x, tint_col.y, tint_col.z), metal_override, 0.72)
	var fe: Dictionary = fams[fam] as Dictionary
	var files: Dictionary = fe.get("files", {}) if fe.get("files") is Dictionary else {}
	var map_f: String = str(files.get("map", ""))
	if map_f == "" or not FileAccess.file_exists(tex_dir + "/" + map_f):
		return _make_pbr_metal(Color(tint_col.x, tint_col.y, tint_col.z), metal_override, 0.72)

	var sm := ShaderMaterial.new()
	sm.shader = _world_pbr_shader
	sm.set_shader_parameter("albedo_tex", KratorKmat._tex(tex_dir + "/" + map_f, tex_cache))
	sm.set_shader_parameter("has_albedo", true)

	var nrm_f: String = str(files.get("normalMap", ""))
	if nrm_f != "" and FileAccess.file_exists(tex_dir + "/" + nrm_f):
		sm.set_shader_parameter("normal_tex", KratorKmat._tex(tex_dir + "/" + nrm_f, tex_cache))
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", nrm_scale)

	var rgh_f: String = str(files.get("roughnessMap", ""))
	if rgh_f != "" and FileAccess.file_exists(tex_dir + "/" + rgh_f):
		sm.set_shader_parameter("rough_tex", KratorKmat._tex(tex_dir + "/" + rgh_f, tex_cache))
		sm.set_shader_parameter("has_rough", true)

	var tint_d: Dictionary = fe.get("tint", {}) if fe.get("tint") is Dictionary else {}
	sm.set_shader_parameter("greyscale_tint", is_greyscale)
	sm.set_shader_parameter("source_mean", float(tint_d.get("sourceMean", 0.5)))
	sm.set_shader_parameter("tile_m", tile_sz)
	sm.set_shader_parameter("colour", tint_col)
	sm.set_shader_parameter("metal", maxf(float(fe.get("metal", 0.0)), metal_override))
	sm.set_shader_parameter("specular_k", float(fe.get("specular", 0.45)))
	sm.set_shader_parameter("roughness_lift", float(fe.get("roughLift", 0.08)))
	sm.set_shader_parameter("macro_var", macro_v)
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
	uv_off: Vector2 = Vector2.ZERO
) -> Material:
	if not fams.has(fam):
		return _make_pbr_metal(Color(tint_col.x, tint_col.y, tint_col.z), metal_override, 0.72)
	var fe: Dictionary = fams[fam] as Dictionary
	var files: Dictionary = fe.get("files", {}) if fe.get("files") is Dictionary else {}
	var map_f: String = str(files.get("map", ""))
	if map_f == "" or not FileAccess.file_exists(tex_dir + "/" + map_f):
		return _make_pbr_metal(Color(tint_col.x, tint_col.y, tint_col.z), metal_override, 0.72)

	var sm := ShaderMaterial.new()
	sm.shader = _uv_pbr_shader
	sm.set_shader_parameter("albedo_tex", KratorKmat._tex(tex_dir + "/" + map_f, tex_cache))
	sm.set_shader_parameter("has_albedo", true)

	var nrm_f: String = str(files.get("normalMap", ""))
	if nrm_f != "" and FileAccess.file_exists(tex_dir + "/" + nrm_f):
		sm.set_shader_parameter("normal_tex", KratorKmat._tex(tex_dir + "/" + nrm_f, tex_cache))
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", nrm_scale)

	var rgh_f: String = str(files.get("roughnessMap", ""))
	if rgh_f != "" and FileAccess.file_exists(tex_dir + "/" + rgh_f):
		sm.set_shader_parameter("rough_tex", KratorKmat._tex(tex_dir + "/" + rgh_f, tex_cache))
		sm.set_shader_parameter("has_rough", true)

	var tint_d: Dictionary = fe.get("tint", {}) if fe.get("tint") is Dictionary else {}
	sm.set_shader_parameter("greyscale_tint", is_greyscale)
	sm.set_shader_parameter("source_mean", float(tint_d.get("sourceMean", 0.5)))
	sm.set_shader_parameter("uv_scale", uv_sc)
	sm.set_shader_parameter("uv_offset", uv_off)
	sm.set_shader_parameter("colour", tint_col)
	sm.set_shader_parameter("metal", maxf(float(fe.get("metal", 0.0)), metal_override))
	sm.set_shader_parameter("specular_k", float(fe.get("specular", 0.35)))
	return sm


static func _make_pbr_metal(col: Color, met: float, rgh: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic = met
	m.roughness = rgh
	return m


# ---------------------------------------------------------------------------
# Authentic Canonical Jamṭōkku Block-Seal & Three-Wheels Plaque Generator!
# Direct GDScript port of `lore/tongues-of-krator.html` (`jparse` + `LJ` + `JIMJAM_FX.wheels`).
# ---------------------------------------------------------------------------
func get_jamtokku_plaque_mat(jamtokku_text: String, style_scheme: String = "oxblood") -> StandardMaterial3D:
	var cache_k: String = style_scheme + "::" + jamtokku_text
	if _sign_mat_cache.has(cache_k):
		return _sign_mat_cache[cache_k] as StandardMaterial3D

	var words: Array = parse_jamtokku_blocks(jamtokku_text)
	var total_units: float = 2.6 # Flanking Three-Wheels emblems on left & right
	for wi: int in words.size():
		var w_arr: Array = words[wi] as Array
		for blk_v: Variant in w_arr:
			var blk: Dictionary = blk_v as Dictionary
			total_units += 0.55 if bool(blk.get("stop", false)) else 1.06
		if wi < words.size() - 1:
			total_units += 0.36

	var img_h: int = 160
	var img_w: int = clampi(int(round(total_units * 112.0)), 640, 1536)
	var bg_col: Color = Color(0.36, 0.09, 0.08) if style_scheme == "oxblood" else Color(0.14, 0.16, 0.20)
	var border_col := Color(0.90, 0.72, 0.26)
	var seal_frame_col := Color(0.68, 0.48, 0.20)
	var glyph_gold := Color(0.98, 0.84, 0.42)
	var curl_accent := Color(0.96, 0.58, 0.26)

	var img := Image.create(img_w, img_h, true, Image.FORMAT_RGBA8)
	img.fill(bg_col)
	var hgt := PackedFloat32Array()
	hgt.resize(img_w * img_h)
	hgt.fill(0.0)

	# Subtle carved stone/lacquer grain + double gilt border (`62-jj-culture.js` `jjCultSignMat`)
	for py: int in range(img_h):
		var v_grad: float = 0.92 + 0.14 * sin(float(py) / float(img_h) * PI)
		for px: int in range(img_w):
			var grn: float = 0.96 + 0.08 * fposmod(sin(float(px) * 12.9898 + float(py) * 78.233) * 43758.5453, 1.0)
			img.set_pixel(px, py, Color(bg_col.r * v_grad * grn, bg_col.g * v_grad * grn, bg_col.b * v_grad * grn, 1.0))

	_draw_rect_outline(img, hgt, 6.0, 6.0, float(img_w - 12), float(img_h - 12), 3.2, border_col, 0.85)
	_draw_rect_outline(img, hgt, 14.0, 14.0, float(img_w - 28), float(img_h - 28), 1.6, seal_frame_col, 0.55)

	# Left & Right Jimjam Emblem: Three Interlocking Count-Wheels (Sun 8, Week 7, Thirteen 13)
	var emb_r: float = float(img_h) * 0.27
	_draw_three_interlocking_wheels(img, hgt, Vector2(74.0, float(img_h) * 0.5), emb_r, border_col, 2.2)
	_draw_three_interlocking_wheels(img, hgt, Vector2(float(img_w) - 74.0, float(img_h) * 0.5), emb_r, border_col, 2.2)

	# Center row of stacked Jamṭōkku rounded syllable seal blocks!
	var avail_w: float = float(img_w) - 260.0
	var content_units: float = maxf(1.0, total_units - 2.6)
	var blk_sz: float = minf(float(img_h) - 44.0, avail_w / content_units * 0.96)
	var total_px_w: float = 0.0
	for wi2: int in words.size():
		var w_arr2: Array = words[wi2] as Array
		for bv2: Variant in w_arr2:
			var bd2: Dictionary = bv2 as Dictionary
			total_px_w += blk_sz * (0.52 if bool(bd2.get("stop", false)) else 1.05)
		if wi2 < words.size() - 1:
			total_px_w += blk_sz * 0.34

	var cur_x: float = (float(img_w) - total_px_w) * 0.5
	var top_y: float = (float(img_h) - blk_sz) * 0.5

	for wi3: int in words.size():
		var w_arr3: Array = words[wi3] as Array
		for bv3: Variant in w_arr3:
			var bd3: Dictionary = bv3 as Dictionary
			if bool(bd3.get("stop", false)):
				# Sentence-ending three small wheels (`STOP` in `tongues-of-krator.html` line 4930)
				var sc_s: float = blk_sz / 64.0
				var ox_s: float = cur_x - blk_sz * 0.06
				_draw_circle_ring(img, hgt, Vector2(ox_s + 20.0 * sc_s, top_y + 42.0 * sc_s), 6.5 * sc_s, 2.2 * sc_s, border_col, 0.9)
				_draw_circle_ring(img, hgt, Vector2(ox_s + 44.0 * sc_s, top_y + 42.0 * sc_s), 6.5 * sc_s, 2.2 * sc_s, border_col, 0.9)
				_draw_circle_ring(img, hgt, Vector2(ox_s + 32.0 * sc_s, top_y + 22.0 * sc_s), 6.5 * sc_s, 2.2 * sc_s, border_col, 0.9)
				cur_x += blk_sz * 0.52
			else:
				_draw_jamtokku_block(img, hgt, bd3, cur_x, top_y, blk_sz, seal_frame_col, glyph_gold, curl_accent)
				cur_x += blk_sz * 1.05
		if wi3 < words.size() - 1:
			cur_x += blk_sz * 0.34

	img.generate_mipmaps()
	var nrm_img: Image = _height_to_normal_image(img_w, img_h, hgt, 3.2)
	nrm_img.generate_mipmaps()

	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.normal_enabled = true
	sm.normal_texture = ImageTexture.create_from_image(nrm_img)
	sm.normal_scale = 1.15
	sm.metallic = 0.42
	sm.roughness = 0.36
	_sign_mat_cache[cache_k] = sm
	return sm


static func parse_jamtokku_blocks(text: String) -> Array:
	# Exact port of `jparse(text)` from `lore/tongues-of-krator.html` lines 4932-4968
	var s: String = text.to_lower()
	s = s.replace("’", "'").replace("‘", "'").replace("ng", "ṅ").replace("w", "v").replace("z", "s").replace("x", "ks").replace("q", "k")
	var long_map: Dictionary = {"ā": "a", "ē": "e", "ī": "i", "ō": "o", "ū": "u"}

	var raw_words: Array = []
	var cur: Array = []
	var i: int = 0
	var slen: int = s.length()
	while i < slen:
		var ch: String = s.substr(i, 1)
		if ch == " " or ch == "\t" or ch == "," or ch == ";" or ch == ":":
			if not cur.is_empty():
				raw_words.append(cur)
				cur = []
			i += 1
			continue
		if ch == "." or ch == "!" or ch == "?":
			cur.append({"p": true})
			raw_words.append(cur)
			cur = []
			i += 1
			continue
		if ch == "-":
			i += 1
			continue
		if ch == "c" and (i + 1 >= slen or s.substr(i + 1, 1) != "h"):
			cur.append({"c": "k"})
			i += 1
			continue
		if long_map.has(ch):
			cur.append({"v": str(long_map[ch]), "long": true})
			i += 1
			continue
		if ch == "a" and i + 1 < slen and (s.substr(i + 1, 1) == "i" or s.substr(i + 1, 1) == "u"):
			cur.append({"v": "a", "v2": s.substr(i + 1, 1), "long": false})
			i += 2
			continue
		if JT_VOWELS.contains(ch):
			cur.append({"v": ch, "long": false})
			i += 1
			continue
		var matched_c: String = ""
		for ck: String in JT_CONSONANTS:
			if s.substr(i, ck.length()) == ck:
				matched_c = ck
				break
		if matched_c != "":
			cur.append({"c": matched_c})
			i += matched_c.length()
			continue
		i += 1
	if not cur.is_empty():
		raw_words.append(cur)

	var out_words: Array = []
	for w_v: Variant in raw_words:
		var w: Array = w_v as Array
		var out_syls: Array = []
		var pend: Array = []
		var syl: Dictionary = {}
		for tok_v: Variant in w:
			var tok: Dictionary = tok_v as Dictionary
			if tok.has("v"):
				if not syl.is_empty():
					var keep_n: int = maxi(0, pend.size() - 1)
					var co_arr: Array = syl["co"] as Array
					for ki: int in range(keep_n):
						co_arr.append({"k": str((pend[ki] as Dictionary)["c"]), "long": false})
					out_syls.append(syl)
					pend = [pend[pend.size() - 1]] if pend.size() > 0 else []
				var on_arr: Array = []
				for pi: int in pend.size():
					on_arr.append({"k": str((pend[pi] as Dictionary)["c"]), "long": false})
				syl = {
					"on": on_arr,
					"v": {"k": str(tok["v"]), "long": bool(tok.get("long", false))},
					"v2": {"k": str(tok["v2"]), "long": false} if tok.has("v2") else null,
					"co": [],
				}
				pend = []
			elif tok.has("c"):
				pend.append(tok)
			elif bool(tok.get("p", false)):
				if not syl.is_empty():
					var co_arr2: Array = syl["co"] as Array
					for pi2: int in pend.size():
						co_arr2.append({"k": str((pend[pi2] as Dictionary)["c"]), "long": false})
					pend = []
					out_syls.append(syl)
					syl = {}
				elif not pend.is_empty():
					var bare_arr: Array = []
					for pi3: int in pend.size():
						bare_arr.append({"k": str((pend[pi3] as Dictionary)["c"]), "long": false})
					out_syls.append({"cons": bare_arr})
					pend = []
				out_syls.append({"stop": true})
		if not syl.is_empty():
			var co_arr3: Array = syl["co"] as Array
			for pi4: int in pend.size():
				co_arr3.append({"k": str((pend[pi4] as Dictionary)["c"]), "long": false})
			out_syls.append(syl)
		elif not pend.is_empty():
			var bare_arr2: Array = []
			for pi5: int in pend.size():
				bare_arr2.append({"k": str((pend[pi5] as Dictionary)["c"]), "long": false})
			out_syls.append({"cons": bare_arr2})
		if not out_syls.is_empty():
			out_words.append(out_syls)
	return out_words


func _draw_jamtokku_block(
	img: Image,
	hgt: PackedFloat32Array,
	syl: Dictionary,
	bx: float,
	by: float,
	bsz: float,
	frame_col: Color,
	glyph_col: Color,
	curl_col: Color
) -> void:
	var sc64: float = bsz / 64.0
	# Rounded seal border (`rect x=2 y=2 w=60 h=60 rx=13` in `tongues-of-krator.html` line 4925)
	_draw_rounded_seal_box(img, hgt, bx + 2.0 * sc64, by + 2.0 * sc64, 60.0 * sc64, 60.0 * sc64, 12.0 * sc64, maxf(1.3, 1.7 * sc64), frame_col, 0.55)

	if syl.has("cons"):
		_draw_jamtokku_row(img, hgt, syl["cons"] as Array, bx + 6.0 * sc64, by + 12.0 * sc64, 52.0 * sc64, 40.0 * sc64, glyph_col, curl_col)
		return

	var nuc: Array = [syl["v"]]
	if syl.get("v2") != null:
		nuc.append(syl["v2"])
	var on_arr: Array = syl["on"] as Array
	var co_arr: Array = syl["co"] as Array
	var top_items: Array = on_arr if not on_arr.is_empty() else nuc
	var bot_items: Array = []
	if not on_arr.is_empty():
		bot_items.append_array(nuc)
		bot_items.append_array(co_arr)
	else:
		bot_items.append_array(co_arr)

	if not bot_items.is_empty():
		_draw_jamtokku_row(img, hgt, top_items, bx + 6.0 * sc64, by + 5.0 * sc64, 52.0 * sc64, 29.0 * sc64, glyph_col, curl_col)
		_draw_jamtokku_row(img, hgt, bot_items, bx + 6.0 * sc64, by + 34.0 * sc64, 52.0 * sc64, 25.0 * sc64, glyph_col, curl_col)
	else:
		_draw_jamtokku_row(img, hgt, top_items, bx + 8.0 * sc64, by + 8.0 * sc64, 48.0 * sc64, 48.0 * sc64, glyph_col, curl_col)


func _draw_jamtokku_row(
	img: Image,
	hgt: PackedFloat32Array,
	items: Array,
	x0: float,
	y0: float,
	w: float,
	h: float,
	glyph_col: Color,
	curl_col: Color
) -> void:
	var n: int = items.size()
	if n == 0:
		return
	var cw: float = w / float(n)
	var sc: float = minf(cw * 0.86, h) / 40.0
	var sw: float = maxf(1.55, 3.4 * sc)
	for idx: int in range(n):
		var it: Dictionary = items[idx] as Dictionary
		var gk: String = str(it.get("k", ""))
		if not JT_GLYPHS.has(gk):
			continue
		var gspec: Array = JT_GLYPHS[gk] as Array
		var d_path: String = str(gspec[0])
		var has_curl: bool = bool(gspec[1])
		var is_long: bool = bool(it.get("long", false))
		var ox: float = x0 + float(idx) * cw + (cw - 40.0 * sc) * 0.5
		var oy: float = y0 + (h - 40.0 * sc) * 0.5

		# Stylus head-loop ring (`r = 2.6` at initial `M` point, except glottal catch `'`)
		if gk != "'":
			var toks: PackedStringArray = d_path.split(" ", false)
			if toks.size() >= 2 and toks[0].begins_with("M"):
				var hx: float = float(toks[0].substr(1))
				var hy: float = float(toks[1])
				_draw_circle_ring(img, hgt, Vector2(ox + hx * sc, oy + hy * sc), 2.6 * sc, sw * 0.85, glyph_col, 1.0)

		_draw_svg_quad_path(img, hgt, d_path, Vector2(ox, oy), sc, sw, glyph_col, 1.0)
		if has_curl:
			_draw_svg_quad_path(img, hgt, JT_CURL, Vector2(ox, oy), sc, sw * 0.92, curl_col, 1.0)
		if is_long:
			_draw_svg_quad_path(img, hgt, JT_LONG, Vector2(ox, oy), sc, sw * 0.92, curl_col, 1.0)


static func _draw_svg_quad_path(
	img: Image,
	hgt: PackedFloat32Array,
	path_s: String,
	origin: Vector2,
	sc: float,
	stroke_w: float,
	col: Color,
	elev: float
) -> void:
	var toks: PackedStringArray = path_s.split(" ", false)
	var cur := Vector2.ZERO
	var ti: int = 0
	while ti < toks.size():
		var t: String = toks[ti]
		if t.begins_with("M") and ti + 1 < toks.size():
			cur = origin + Vector2(float(t.substr(1)), float(toks[ti + 1])) * sc
			ti += 2
		elif t.begins_with("Q") and ti + 3 < toks.size():
			var cp: Vector2 = origin + Vector2(float(t.substr(1)), float(toks[ti + 1])) * sc
			var ep: Vector2 = origin + Vector2(float(toks[ti + 2]), float(toks[ti + 3])) * sc
			var p_prev: Vector2 = cur
			var steps: int = 18
			for si: int in range(1, steps + 1):
				var u: float = float(si) / float(steps)
				var om: float = 1.0 - u
				var pt: Vector2 = om * om * cur + 2.0 * om * u * cp + u * u * ep
				_draw_thick_seg(img, hgt, p_prev, pt, stroke_w * 0.5, col, elev)
				p_prev = pt
			cur = ep
			ti += 4
		else:
			ti += 1


static func _draw_three_interlocking_wheels(img: Image, hgt: PackedFloat32Array, center: Vector2, rad: float, col: Color, lw: float) -> void:
	# Canonical Jimjam Emblem (`JIMJAM_FX.wheels`: 8 spokes Sun, 7 spokes Week, 13 spokes Thirteen)
	var spoke_counts: Array[int] = [8, 7, 13]
	for k: int in range(3):
		var a: float = -PI * 0.5 + float(k) * TAU / 3.0
		var wc: Vector2 = center + Vector2(cos(a), sin(a)) * (rad * 0.52)
		var wr: float = rad * 0.58
		_draw_circle_ring(img, hgt, wc, wr, lw, col, 0.95)
		var ns: int = spoke_counts[k]
		for s: int in range(ns):
			var sa: float = float(s) * TAU / float(ns)
			_draw_thick_seg(img, hgt, wc, wc + Vector2(cos(sa), sin(sa)) * wr, lw * 0.42, col, 0.85)


static func _draw_rounded_seal_box(img: Image, hgt: PackedFloat32Array, x: float, y: float, w: float, h: float, rx: float, lw: float, col: Color, elev: float) -> void:
	var r: float = minf(rx, minf(w, h) * 0.45)
	var hw: float = lw * 0.5
	_draw_thick_seg(img, hgt, Vector2(x + r, y), Vector2(x + w - r, y), hw, col, elev)
	_draw_thick_seg(img, hgt, Vector2(x + r, y + h), Vector2(x + w - r, y + h), hw, col, elev)
	_draw_thick_seg(img, hgt, Vector2(x, y + r), Vector2(x, y + h - r), hw, col, elev)
	_draw_thick_seg(img, hgt, Vector2(x + w, y + r), Vector2(x + w, y + h - r), hw, col, elev)
	var corners: Array = [
		[Vector2(x + r, y + r), PI, PI * 1.5],
		[Vector2(x + w - r, y + r), PI * 1.5, TAU],
		[Vector2(x + w - r, y + h - r), 0.0, PI * 0.5],
		[Vector2(x + r, y + h - r), PI * 0.5, PI],
	]
	for cv: Variant in corners:
		var ca: Array = cv as Array
		var cc: Vector2 = ca[0] as Vector2
		var a0: float = float(ca[1])
		var a1: float = float(ca[2])
		var prev_p: Vector2 = cc + Vector2(cos(a0), sin(a0)) * r
		for ai: int in range(1, 9):
			var ang: float = lerpf(a0, a1, float(ai) / 8.0)
			var np: Vector2 = cc + Vector2(cos(ang), sin(ang)) * r
			_draw_thick_seg(img, hgt, prev_p, np, hw, col, elev)
			prev_p = np


static func _draw_rect_outline(img: Image, hgt: PackedFloat32Array, x: float, y: float, w: float, h: float, lw: float, col: Color, elev: float) -> void:
	var hw: float = lw * 0.5
	_draw_thick_seg(img, hgt, Vector2(x, y), Vector2(x + w, y), hw, col, elev)
	_draw_thick_seg(img, hgt, Vector2(x + w, y), Vector2(x + w, y + h), hw, col, elev)
	_draw_thick_seg(img, hgt, Vector2(x + w, y + h), Vector2(x, y + h), hw, col, elev)
	_draw_thick_seg(img, hgt, Vector2(x, y + h), Vector2(x, y), hw, col, elev)


static func _draw_circle_ring(img: Image, hgt: PackedFloat32Array, c: Vector2, rad: float, lw: float, col: Color, elev: float) -> void:
	var segs: int = clampi(int(rad * 1.8), 16, 48)
	var prev: Vector2 = c + Vector2(rad, 0.0)
	for i: int in range(1, segs + 1):
		var a: float = float(i) / float(segs) * TAU
		var nxt: Vector2 = c + Vector2(cos(a), sin(a)) * rad
		_draw_thick_seg(img, hgt, prev, nxt, lw * 0.5, col, elev)
		prev = nxt


static func _draw_thick_seg(img: Image, hgt: PackedFloat32Array, a: Vector2, b: Vector2, rad: float, col: Color, elev: float) -> void:
	var iw: int = img.get_width()
	var ih: int = img.get_height()
	var pad: float = rad + 1.2
	var x0: int = clampi(int(floorf(minf(a.x, b.x) - pad)), 0, iw - 1)
	var x1: int = clampi(int(ceilf(maxf(a.x, b.x) + pad)), 0, iw - 1)
	var y0: int = clampi(int(floorf(minf(a.y, b.y) - pad)), 0, ih - 1)
	var y1: int = clampi(int(ceilf(maxf(a.y, b.y) + pad)), 0, ih - 1)
	var ab: Vector2 = b - a
	var ab2: float = ab.length_squared()
	for py: int in range(y0, y1 + 1):
		var p_y: float = float(py) + 0.5
		for px: int in range(x0, x1 + 1):
			var p := Vector2(float(px) + 0.5, p_y)
			var t: float = clampf((p - a).dot(ab) / ab2, 0.0, 1.0) if ab2 > 1e-5 else 0.0
			var d: float = p.distance_to(a + ab * t)
			var alpha: float = clampf(rad + 0.65 - d, 0.0, 1.0)
			if alpha > 0.01:
				var dst: Color = img.get_pixel(px, py)
				img.set_pixel(px, py, dst.lerp(col, alpha))
				var hi: int = py * iw + px
				hgt[hi] = maxf(hgt[hi], elev * alpha)


static func _height_to_normal_image(iw: int, ih: int, hgt: PackedFloat32Array, strength: float) -> Image:
	var nimg := Image.create(iw, ih, false, Image.FORMAT_RGBA8)
	for py: int in range(ih):
		var ym: int = maxi(0, py - 1)
		var yp: int = mini(ih - 1, py + 1)
		for px: int in range(iw):
			var xm: int = maxi(0, px - 1)
			var xp: int = mini(iw - 1, px + 1)
			var dx: float = (hgt[py * iw + xp] - hgt[py * iw + xm]) * strength
			var dy: float = (hgt[yp * iw + px] - hgt[ym * iw + px]) * strength
			var n := Vector3(-dx, -dy, 1.0).normalized()
			nimg.set_pixel(px, py, Color(n.x * 0.5 + 0.5, n.y * 0.5 + 0.5, n.z * 0.5 + 0.5, 1.0))
	return nimg


func _build_three_wheels_banner_mat() -> StandardMaterial3D:
	# Silk crimson & turquoise ceremonial wall banner bearing Jimjam's Three Interlocking Wheels + 3 closing wheels!
	var iw: int = 256
	var ih: int = 448
	var img := Image.create(iw, ih, true, Image.FORMAT_RGBA8)
	var red_c := Color(0.58, 0.14, 0.12)
	var deep_c := Color(0.38, 0.08, 0.08)
	var turq_c := Color(0.18, 0.58, 0.56)
	var gold_c := Color(0.94, 0.76, 0.30)
	img.fill(red_c)
	var hgt := PackedFloat32Array()
	hgt.resize(iw * ih)
	hgt.fill(0.0)

	for py: int in range(ih):
		for px: int in range(iw):
			var c: Color = red_c
			if px < 20 or px >= iw - 20:
				c = deep_c
			if (py >= 18 and py < 30) or (py >= ih - 36 and py < ih - 24):
				c = turq_c
			img.set_pixel(px, py, c)

	_draw_rect_outline(img, hgt, 24.0, 36.0, float(iw - 48), float(ih - 76), 3.0, gold_c, 0.6)
	_draw_three_interlocking_wheels(img, hgt, Vector2(float(iw) * 0.5, float(ih) * 0.43), 86.0, gold_c, 4.2)
	for i: int in range(3):
		_draw_circle_ring(img, hgt, Vector2(float(iw) * (0.36 + float(i) * 0.14), float(ih) * 0.78), 9.0, 3.0, gold_c, 0.8)

	img.generate_mipmaps()
	var nimg: Image = _height_to_normal_image(iw, ih, hgt, 2.2)
	nimg.generate_mipmaps()
	var sm := StandardMaterial3D.new()
	sm.albedo_texture = ImageTexture.create_from_image(img)
	sm.normal_enabled = true
	sm.normal_texture = ImageTexture.create_from_image(nimg)
	sm.roughness = 0.72
	sm.metallic = 0.18
	sm.cull_mode = BaseMaterial3D.CULL_DISABLED
	return sm


# ---------------------------------------------------------------------------
# Bespoke Shaders: Striped Canvas, Lit Windows, Stained Glass, Star-Vault & Canyon Terrain
# ---------------------------------------------------------------------------
static func _build_striped_awning_shader(col_a: Vector3, col_b: Vector3) -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled;
uniform vec3 c_a = vec3(0.7, 0.15, 0.12);
uniform vec3 c_b = vec3(0.92, 0.84, 0.68);
varying vec3 v_wp;
void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	float s = step(0.5, fract((v_wp.x + v_wp.z) * 1.15));
	ALBEDO = mix(c_a, c_b, s);
	ROUGHNESS = 0.85;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	sm.set_shader_parameter("c_a", col_a)
	sm.set_shader_parameter("c_b", col_b)
	return sm


static func _build_lit_window_shader() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled;

uniform float night_glow = 0.45;
varying vec3 v_wp;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Godot 4 BoxMesh packs 6 faces into a 3x2 UV atlas — normalize per-face UV to [0..1]^2!
	vec2 fuv = fract(UV * vec2(3.0, 2.0));
	// Outer dark-rosewood casement frame + 3x3 leaded timber mullions + cusped Jimjam top arch
	float border = step(0.065, fuv.x) * step(fuv.x, 0.935) * step(0.065, fuv.y) * step(fuv.y, 0.935);
	vec2 g = fract(fuv * vec2(3.0, 3.0));
	float muntin = step(0.075, g.x) * step(g.x, 0.925) * step(0.075, g.y) * step(g.y, 0.925);
	float arch_y = 0.08 + 0.16 * pow(abs(fuv.x - 0.5) * 2.0, 1.7);
	float arch_mask = step(arch_y, fuv.y);
	float glass_mask = border * muntin * arch_mask;

	// Per-window oil-diya lamp intensity (some rooms sleep dimly, others have warm amber table lamps — never electric white!)
	float room_id = hash21(floor(v_wp.xz * 0.35 + vec2(v_wp.y * 0.45)));
	float room_on = mix(0.22, 0.95, smoothstep(0.12, 0.88, room_id));
	// Oil lamp sits low in the room (`fuv.y` near 1.0 bottom sill glows warmer/brighter; upper casement softens into shadow)
	float sill_falloff = mix(0.32, 1.05, pow(clamp(fuv.y, 0.0, 1.0), 1.35));
	float center_soft = 0.72 + 0.28 * (1.0 - abs(fuv.x - 0.5) * 1.6);

	vec3 frame_col = vec3(0.07, 0.035, 0.018);
	vec3 pane_day = vec3(0.09, 0.14, 0.19);
	vec3 oil_amber = mix(vec3(0.46, 0.15, 0.03), vec3(0.92, 0.40, 0.09), clamp(sill_falloff * center_soft, 0.0, 1.0));

	ALBEDO = mix(frame_col, mix(pane_day, oil_amber * 0.35, clamp(night_glow * 1.4, 0.0, 1.0)), glass_mask);
	ROUGHNESS = mix(0.72, 0.10, glass_mask);
	METALLIC = mix(0.08, 0.22, glass_mask);
	EMISSION = oil_amber * (glass_mask * night_glow * room_on * sill_falloff);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm


static func _build_stained_glass_shader() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled;

uniform float back_glow = 1.9;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453123);
}

void fragment() {
	vec2 uv = UV;
	float lower_band = 1.0 - step(0.22, uv.y);
	vec2 cell_uv = uv * vec2(5.0, 8.0);
	vec2 cid = floor(cell_uv);
	vec2 cf = fract(cell_uv);
	float lead = step(0.055, cf.x) * step(cf.x, 0.945) * step(0.055, cf.y) * step(cf.y, 0.945);

	float h = hash21(cid);
	vec3 jewel = vec3(0.03, 0.09, 0.52);
	if (h > 0.80) {
		jewel = vec3(0.58, 0.04, 0.10);
	} else if (h > 0.62) {
		jewel = vec3(0.03, 0.42, 0.38);
	} else if (h > 0.44) {
		jewel = vec3(0.24, 0.05, 0.50);
	} else if (h > 0.28) {
		jewel = vec3(0.72, 0.38, 0.04);
	}
	if (lower_band > 0.5) {
		jewel = mix(vec3(0.78, 0.48, 0.10), vec3(0.95, 0.68, 0.22), h);
	}

	vec2 st_uv = uv * vec2(4.0, 5.0);
	vec2 st_id = floor(st_uv);
	vec2 st_f = fract(st_uv) - vec2(0.5);
	float sh_v = hash21(st_id + vec2(19.3, 7.1));
	float star_dot = smoothstep(0.11, 0.02, length(st_f - (vec2(sh_v, fract(sh_v * 13.7)) - 0.5) * 0.45)) * step(0.24, uv.y);
	float diag_line = smoothstep(0.018, 0.004, abs( sin(uv.x * 9.42 + uv.y * 4.2) * 0.16 + (uv.y - 0.58) )) * step(0.25, uv.y);

	vec3 glass_c = mix(jewel, vec3(1.0, 0.86, 0.42), clamp(star_dot + diag_line * 0.65, 0.0, 1.0));
	ALBEDO = mix(vec3(0.03, 0.03, 0.04), glass_c * 0.55, lead);
	ROUGHNESS = mix(0.78, 0.14, lead);
	EMISSION = glass_c * (lead * back_glow);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm


static func _build_star_vault_shader() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_disabled;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(269.5, 183.3))) * 43758.5453123);
}

void fragment() {
	float r = clamp(UV.y, 0.0, 1.0);
	float ang = UV.x * 6.2831853;
	vec2 polar = vec2(cos(ang), sin(ang)) * r;

	vec3 sky_indigo = mix(vec3(0.015, 0.032, 0.085), vec3(0.055, 0.085, 0.16), smoothstep(0.15, 1.0, r));
	float lat_rings = smoothstep(0.014, 0.003, abs(fract(r * 5.0) - 0.5) / 5.0);
	float mer_ribs = smoothstep(0.012, 0.002, abs(fract(UV.x * 12.0) - 0.5) / max(0.2, r * 3.2));
	float brass_grid = clamp(lat_rings * 0.55 + mer_ribs * 0.45, 0.0, 1.0);

	vec2 sg1 = polar * 26.0;
	vec2 id1 = floor(sg1);
	vec2 f1 = fract(sg1) - 0.5;
	float h1 = hash21(id1);
	vec2 off1 = (vec2(h1, fract(h1 * 17.3)) - 0.5) * 0.62;
	float d1 = length(f1 - off1);
	float twinkle = 0.78 + 0.22 * sin(TIME * 2.4 + h1 * 40.0);
	float stars_big = smoothstep(0.11, 0.015, d1) * step(0.42, h1) * twinkle;

	vec2 sg2 = polar * 58.0;
	vec2 id2 = floor(sg2);
	vec2 f2 = fract(sg2) - 0.5;
	float h2 = hash21(id2 + vec2(41.2, 93.7));
	float stars_fine = smoothstep(0.13, 0.02, length(f2 - (vec2(h2, fract(h2 * 29.1)) - 0.5) * 0.55)) * step(0.55, h2);

	vec3 base_c = mix(sky_indigo, vec3(0.62, 0.46, 0.18), brass_grid * 0.65);
	vec3 star_emit = vec3(1.0, 0.86, 0.48) * (stars_big * 3.4 + stars_fine * 1.4) + vec3(0.55, 0.40, 0.14) * (brass_grid * 0.35);
	ALBEDO = base_c;
	ROUGHNESS = mix(0.62, 0.28, brass_grid);
	METALLIC = brass_grid * 0.75;
	EMISSION = star_emit;
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	return sm


func _build_canyon_terrain_shader(jj_dir: String, jj_fams: Dictionary) -> ShaderMaterial:
	var rock_tex: Texture2D = null
	var rock_nrm: Texture2D = null
	if jj_fams.has("rubbleK"):
		var rf: Dictionary = (jj_fams["rubbleK"] as Dictionary).get("files", {}) as Dictionary
		var rm: String = str(rf.get("map", ""))
		var rn: String = str(rf.get("normalMap", ""))
		if rm != "" and FileAccess.file_exists(jj_dir + "/" + rm):
			rock_tex = KratorKmat._tex(jj_dir + "/" + rm, tex_cache)
		if rn != "" and FileAccess.file_exists(jj_dir + "/" + rn):
			rock_nrm = KratorKmat._tex(jj_dir + "/" + rn, tex_cache)

	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform sampler2D rock_albedo : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform sampler2D rock_normal : hint_normal, filter_linear_mipmap_anisotropic, repeat_enable;
uniform bool has_rock_tex = false;

varying vec3 v_wp;
varying vec3 v_wn;
varying vec4 v_col;

float hash2(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash2(i), hash2(i + vec2(1.0, 0.0)), f.x),
	           mix(hash2(i + vec2(0.0, 1.0)), hash2(i + vec2(1.0, 1.0)), f.x), f.y);
}

void vertex() {
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	v_wn = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	v_col = COLOR;
}

void fragment() {
	vec3 wn = normalize(v_wn);
	float upness = clamp(wn.y, 0.0, 1.0);
	float n_macro = vnoise(v_wp.xz * 0.035);
	float n_det = vnoise(v_wp.xz * 0.24);

	vec3 bw = pow(abs(wn), vec3(4.0));
	bw /= max(bw.x + bw.y + bw.z, 1e-4);
	float sc = 0.095;
	vec3 rt = vec3(0.55);
	if (has_rock_tex) {
		rt = texture(rock_albedo, v_wp.zy * sc).rgb * bw.x
		   + texture(rock_albedo, v_wp.xz * sc).rgb * bw.y
		   + texture(rock_albedo, v_wp.xy * sc).rgb * bw.z;
	}

	float strata_y = v_wp.y + n_macro * 5.5 + sin(v_wp.x * 0.04) * 3.0;
	float band1 = 0.5 + 0.5 * sin(strata_y * 0.85);
	float band2 = 0.5 + 0.5 * sin(strata_y * 2.3 + 1.4);
	vec3 cliff_warm = mix(vec3(0.36, 0.18, 0.12), vec3(0.62, 0.34, 0.20), band1 * 0.72 + band2 * 0.28);
	cliff_warm = mix(cliff_warm, vec3(0.24, 0.22, 0.24), smoothstep(82.0, 130.0, v_wp.y) * 0.38);
	vec3 cliff_col = cliff_warm * mix(vec3(0.85), rt * 1.65, 0.58);

	vec3 lush_grass = mix(vec3(0.09, 0.26, 0.08), vec3(0.18, 0.38, 0.12), n_macro);
	lush_grass = mix(lush_grass, vec3(0.26, 0.44, 0.15), n_det * 0.45);
	float moss_ledge = smoothstep(0.60, 0.84, upness);

	float road_k = clamp(v_col.r, 0.0, 1.0);
	float wet_k = clamp(v_col.g, 0.0, 1.0);
	float field_k = clamp(v_col.b, 0.0, 1.0);

	vec3 surf = mix(cliff_col, lush_grass, moss_ledge);
	// Ploughed alpine farm terraces: rich dark loam furrows alternating with golden frostoat & emerald tuber strips!
	float patch_id = hash2(floor((v_wp.xz + vec2(6.0, 3.0)) / vec2(26.0, 18.0)));
	float furrow = 0.5 + 0.5 * sin((patch_id > 0.5 ? v_wp.z : v_wp.x) * 6.8 + n_det * 1.1);
	vec3 loam_dark = vec3(0.16, 0.11, 0.075);
	vec3 crop_gold = vec3(0.42, 0.34, 0.13);
	vec3 crop_herb = vec3(0.17, 0.34, 0.11);
	vec3 ridge_tint = patch_id > 0.62 ? crop_gold : (patch_id > 0.28 ? crop_herb : mix(loam_dark * 1.45, crop_gold, 0.45));
	vec3 field_col = mix(loam_dark, ridge_tint, smoothstep(0.28, 0.82, furrow));
	surf = mix(surf, field_col, field_k * moss_ledge);

	// Dressed mountain-pass highway cobbles & warm sandstone border kerbs
	vec2 cob_uv = v_wp.xz * vec2(1.45, 1.15);
	vec2 cob_f = abs(fract(cob_uv + vec2(fract(floor(cob_uv.y) * 0.5), 0.0)) - 0.5);
	float mortar = smoothstep(0.41, 0.48, max(cob_f.x, cob_f.y));
	float kerb_band = smoothstep(0.18, 0.42, road_k) * (1.0 - smoothstep(0.55, 0.80, road_k));
	vec3 path_col = mix(vec3(0.46, 0.38, 0.30), vec3(0.59, 0.49, 0.39), n_det) * mix(0.88, 1.12, rt.r);
	path_col = mix(path_col, vec3(0.26, 0.21, 0.17), mortar * 0.42);
	path_col = mix(path_col, vec3(0.66, 0.55, 0.42), kerb_band * 0.55);
	surf = mix(surf, path_col, road_k);
	surf = mix(surf, surf * vec3(0.42, 0.48, 0.50), wet_k * 0.75);

	ALBEDO = surf;
	ROUGHNESS = mix(mix(mix(0.86, 0.78, moss_ledge), 0.92, field_k), 0.22, wet_k);
	SPECULAR = mix(0.35, 0.65, wet_k);
}
"""
	var sm := ShaderMaterial.new()
	sm.shader = sh
	if rock_tex != null:
		sm.set_shader_parameter("rock_albedo", rock_tex)
		sm.set_shader_parameter("has_rock_tex", true)
	if rock_nrm != null:
		sm.set_shader_parameter("rock_normal", rock_nrm)
	return sm
