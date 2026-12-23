extends RefCounted
## Shared Xanadu & East Rift World-Metre Triplanar PBR Material Library (`godot/xanadu/xa_pbr_materials.gd`).
## Binds real `core/materials/library/<family>/` textures via `SwMaterials._build_world_pbr_shader()`
## so every architectural interior & custom masonry mesh has full PBR albedo + normal + roughness maps
## with zero UV stretch and linear AgX colors.

const SwMaterials := preload("res://skywatch/sw_materials.gd")

const SPECS := {
	"marble_floor": {"fam": "paving.marble_mosaic_tiles", "tile": 2.2, "tint": Vector3(0.92, 0.90, 0.86), "grey": false, "ns": 1.0, "macro": 0.06, "metal": 0.0},
	"marble_wall": {"fam": "stone.marble.calacatta", "tile": 2.4, "tint": Vector3(0.90, 0.89, 0.86), "grey": false, "ns": 0.95, "macro": 0.05, "metal": 0.0},
	"marble_black": {"fam": "stone.marble.black", "tile": 2.2, "tint": Vector3(0.28, 0.28, 0.30), "grey": false, "ns": 0.95, "macro": 0.05, "metal": 0.0},
	"ashlar_plinth": {"fam": "stone.marble.ashlar", "tile": 2.2, "tint": Vector3(0.76, 0.72, 0.65), "grey": false, "ns": 1.05, "macro": 0.08, "metal": 0.0},
	"sandstone_ashlar": {"fam": "stone.sandstone.ashlar", "tile": 2.2, "tint": Vector3(0.74, 0.60, 0.44), "grey": false, "ns": 1.05, "macro": 0.09, "metal": 0.0},
	"yeseria_trim": {"fam": "stone.stucco.yeseria", "tile": 1.8, "tint": Vector3(0.88, 0.83, 0.72), "grey": false, "ns": 1.10, "macro": 0.06, "metal": 0.0},
	"ganch_plaster": {"fam": "plaster.ganch.carved", "tile": 2.0, "tint": Vector3(0.88, 0.85, 0.78), "grey": false, "ns": 1.05, "macro": 0.06, "metal": 0.0},
	"white_stucco": {"fam": "plaster.white_stucco_02", "tile": 2.4, "tint": Vector3(0.88, 0.87, 0.84), "grey": false, "ns": 0.90, "macro": 0.06, "metal": 0.0},
	"teal_tile": {"fam": "tile.kashi.teal_relief", "tile": 1.6, "tint": Vector3(0.20, 0.56, 0.62), "grey": false, "ns": 1.10, "macro": 0.05, "metal": 0.08},
	"turquoise_tile": {"fam": "tile.muqarnas.turquoise", "tile": 1.6, "tint": Vector3(0.18, 0.52, 0.58), "grey": false, "ns": 1.10, "macro": 0.05, "metal": 0.08},
	"azure_roof": {"fam": "roof.tile.zsolnay.teal", "tile": 1.8, "tint": Vector3(0.16, 0.34, 0.62), "grey": false, "ns": 1.05, "macro": 0.06, "metal": 0.10},
	"celadon_roof": {"fam": "roof.tile.celadon", "tile": 1.8, "tint": Vector3(0.32, 0.54, 0.46), "grey": false, "ns": 1.05, "macro": 0.06, "metal": 0.08},
	"gold_trim": {"fam": "metal.gold.sheet.beaten", "tile": 1.2, "tint": Vector3(0.88, 0.68, 0.22), "grey": false, "ns": 0.95, "macro": 0.04, "metal": 0.82},
	"bronze_trim": {"fam": "metal.bronze.cast", "tile": 1.2, "tint": Vector3(0.46, 0.34, 0.20), "grey": false, "ns": 0.95, "macro": 0.05, "metal": 0.72},
	"ancient_white": {"fam": "metal.ancient.white", "tile": 2.6, "tint": Vector3(0.84, 0.85, 0.86), "grey": false, "ns": 0.95, "macro": 0.06, "metal": 0.35},
	"crimson_carpet": {"fam": "cloth.rug.temple", "tile": 2.0, "tint": Vector3(0.68, 0.14, 0.12), "grey": false, "ns": 0.95, "macro": 0.04, "metal": 0.0},
	"azure_cloth": {"fam": "cloth.blanket.azure", "tile": 1.8, "tint": Vector3(0.16, 0.34, 0.64), "grey": false, "ns": 0.95, "macro": 0.04, "metal": 0.0},
	"timber_beam": {"fam": "wood.cedar.moorish", "tile": 1.8, "tint": Vector3(0.46, 0.30, 0.18), "grey": false, "ns": 1.05, "macro": 0.06, "metal": 0.0},
	"carved_wood": {"fam": "wood.carved.reddish", "tile": 1.6, "tint": Vector3(0.50, 0.24, 0.14), "grey": false, "ns": 1.05, "macro": 0.06, "metal": 0.0},
	"raw_beam": {"fam": "wood.beam", "tile": 1.8, "tint": Vector3(0.42, 0.28, 0.16), "grey": false, "ns": 1.00, "macro": 0.08, "metal": 0.0},
	"timber_floor": {"fam": "wood.old_wooden_floor_02", "tile": 2.0, "tint": Vector3(0.48, 0.34, 0.22), "grey": false, "ns": 1.00, "macro": 0.07, "metal": 0.0},
	"dream_mural": {"fam": "wall.mural.dream", "tile": 3.0, "tint": Vector3(0.42, 0.52, 0.72), "grey": false, "ns": 0.90, "macro": 0.04, "metal": 0.0},
	"temple_mural": {"fam": "wall.mural.temple", "tile": 3.0, "tint": Vector3(0.88, 0.78, 0.60), "grey": false, "ns": 0.85, "macro": 0.04, "metal": 0.05},
	"rubble_limewash": {"fam": "wall.rubble.limewash", "tile": 2.6, "tint": Vector3(0.68, 0.62, 0.53), "grey": false, "ns": 1.10, "macro": 0.08, "metal": 0.0},
	"terrace_stone": {"fam": "wall.rubble.limewash", "tile": 2.4, "tint": Vector3(0.35, 0.31, 0.26), "grey": false, "ns": 1.15, "macro": 0.10, "metal": 0.0},
	"slate_wall": {"fam": "wall.slate.coursed", "tile": 2.4, "tint": Vector3(0.38, 0.40, 0.44), "grey": false, "ns": 1.10, "macro": 0.09, "metal": 0.0},
	"flagstone": {"fam": "paving.flagstone", "tile": 2.2, "tint": Vector3(0.56, 0.54, 0.50), "grey": false, "ns": 1.05, "macro": 0.08, "metal": 0.0},
	# the temple halls' sets (2026-12-23, core/materials/patterns/xanadu)
	"temple_coffer": {"fam": "patterns/xanadu/coffer-ceiling", "tile": 1.3, "tint": Vector3(0.95, 0.95, 0.95), "grey": false, "ns": 0.90, "macro": 0.04, "metal": 0.0},
	"mandala_ceiling": {"fam": "ceiling.coffer.mandala", "tile": 1.6, "tint": Vector3(0.95, 0.95, 0.95), "grey": false, "ns": 0.90, "macro": 0.04, "metal": 0.0},
	"star_ceiling": {"fam": "ceiling.night.stars", "tile": 2.4, "tint": Vector3(0.95, 0.95, 0.95), "grey": false, "ns": 0.80, "macro": 0.04, "metal": 0.0},
	"wave_mosaic": {"fam": "patterns/xanadu/wave-mosaic", "tile": 0.9, "tint": Vector3(0.95, 0.95, 0.95), "grey": false, "ns": 0.80, "macro": 0.04, "metal": 0.0},
	"temple_tile_turquoise": {"fam": "patterns/xanadu/temple-tile-prismatic", "tile": 0.8, "tint": Vector3(0.06, 0.40, 0.42), "grey": false, "ns": 0.80, "macro": 0.04, "metal": 0.0},
	"temple_tile_crimson": {"fam": "patterns/xanadu/temple-tile-prismatic", "tile": 0.8, "tint": Vector3(0.40, 0.035, 0.03), "grey": false, "ns": 0.80, "macro": 0.04, "metal": 0.0},
	"alabaster": {"fam": "stone.alabaster", "tile": 2.0, "tint": Vector3(0.90, 0.86, 0.78), "grey": false, "ns": 0.90, "macro": 0.05, "metal": 0.0},
}

var mats: Dictionary = {}
var _tex_cache: Dictionary = {}
var _shader: Shader = null
var _moonglass_shader: Shader = null
var _repo_root := ""

static var _shared_instance: RefCounted = null


static func get_palette() -> Dictionary:
	if _shared_instance == null:
		var inst := new()
		inst.build()
		_shared_instance = inst
	return _shared_instance.get("mats") as Dictionary


static func get_helper() -> RefCounted:
	if _shared_instance == null:
		var inst := new()
		inst.build()
		_shared_instance = inst
	return _shared_instance


static func resolve_repo_root() -> String:
	var p := ProjectSettings.globalize_path("res://").replace("\\", "/").trim_suffix("/")
	if DirAccess.dir_exists_absolute(p + "/core/materials/library"):
		return p
	var parent := p.get_base_dir()
	if DirAccess.dir_exists_absolute(parent + "/core/materials/library"):
		return parent
	return p


func _load_family_textures(fam: String) -> Dictionary:
	var res := {"albedo": null, "normal": null, "rough": null}
	if _repo_root == "":
		_repo_root = resolve_repo_root()
	if _repo_root == "" or fam == "":
		return res
	var fdir := _repo_root + ("/core/materials/" if fam.begins_with("patterns/") else "/core/materials/library/") + fam
	var meta_p := fdir + "/meta.json"
	if not FileAccess.file_exists(meta_p):
		return res
	var doc: Variant = KData.read_json(meta_p)
	if not (doc is Dictionary):
		return res
	var maps: Dictionary = (doc as Dictionary).get("maps", {}) as Dictionary
	var map_s := str(maps.get("map", ""))
	var nrm_s := str(maps.get("normalMap", ""))
	var rgh_s := str(maps.get("roughnessMap", ""))
	if map_s != "" and FileAccess.file_exists(fdir + "/" + map_s):
		res["albedo"] = KratorKmat._tex(fdir + "/" + map_s, _tex_cache)
	if nrm_s != "" and FileAccess.file_exists(fdir + "/" + nrm_s):
		res["normal"] = KratorKmat._tex(fdir + "/" + nrm_s, _tex_cache, "normal")
	if rgh_s != "" and FileAccess.file_exists(fdir + "/" + rgh_s):
		res["rough"] = KratorKmat._tex(fdir + "/" + rgh_s, _tex_cache, "data")
	return res


func _make_library_world_pbr(spec: Dictionary) -> ShaderMaterial:
	if _shader == null:
		_shader = SwMaterials._build_world_pbr_shader()
	var sm := ShaderMaterial.new()
	sm.shader = _shader
	var tile := float(spec.get("tile", 2.0))
	var tint: Vector3 = spec.get("tint", Vector3.ONE)
	sm.set_shader_parameter("tile_m", Vector2(tile, tile))
	sm.set_shader_parameter("colour", tint)
	sm.set_shader_parameter("greyscale_tint", bool(spec.get("grey", false)))
	sm.set_shader_parameter("source_mean", 0.5)
	sm.set_shader_parameter("metal", float(spec.get("metal", 0.0)))
	sm.set_shader_parameter("specular_k", 0.44)
	sm.set_shader_parameter("roughness_lift", 0.06)
	sm.set_shader_parameter("normal_scale", float(spec.get("ns", 1.0)))
	sm.set_shader_parameter("macro_var", float(spec.get("macro", 0.07)))

	var texs := _load_family_textures(str(spec.get("fam", "")))
	if texs["albedo"] != null:
		sm.set_shader_parameter("albedo_tex", texs["albedo"])
		sm.set_shader_parameter("has_albedo", true)
	if texs["normal"] != null:
		sm.set_shader_parameter("normal_tex", texs["normal"])
		sm.set_shader_parameter("has_normal", true)
	if texs["rough"] != null:
		sm.set_shader_parameter("rough_tex", texs["rough"])
		sm.set_shader_parameter("has_rough", true)
	return sm


## a set drawn by the mesh's own UVs, for a surface the world-metre shader cannot lay: a column's wrap, one whole painted
## panel, a rug (`uv`: how many times the sheet repeats over the mesh's 0 to 1)
func make_uv_material(fam: String, uv: Vector2, tint := Color.WHITE) -> StandardMaterial3D:
	var texs := _load_family_textures(fam)
	var m := StandardMaterial3D.new()
	m.resource_name = fam
	m.albedo_color = tint
	m.albedo_texture = texs["albedo"]
	m.normal_enabled = texs["normal"] != null
	m.normal_texture = texs["normal"]
	m.normal_scale = 0.8
	m.roughness_texture = texs["rough"]
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	m.uv1_scale = Vector3(uv.x, uv.y, 1.0)
	return m


func make_tinted_marble(tint_lin: Vector3, tile := 2.4) -> ShaderMaterial:
	return _make_library_world_pbr({
		"fam": "stone.marble.calacatta",
		"tile": tile,
		"tint": tint_lin,
		"grey": true,
		"ns": 0.95,
		"macro": 0.05,
		"metal": 0.02,
	})


func make_moonglass_material(glow_strength := 0.85, tile := 1.6) -> ShaderMaterial:
	if _moonglass_shader == null:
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
uniform vec2 tile_m = vec2(1.6, 1.6);
uniform vec3 tint = vec3(0.88, 0.84, 0.72);
uniform vec3 glow_col = vec3(0.98, 0.80, 0.42);
uniform float glow_strength = 0.85;

varying vec3 v_pm;
varying vec3 v_ln;
varying vec3 v_wp;

void vertex() {
	vec3 msc = vec3(length(MODEL_MATRIX[0].xyz), length(MODEL_MATRIX[1].xyz), length(MODEL_MATRIX[2].xyz));
	v_pm = VERTEX * msc;
	v_ln = normalize(NORMAL);
	v_wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 ln = normalize(v_ln);
	vec3 wn2 = ln * ln;
	vec3 bw = wn2 * wn2;
	bw /= max(bw.x + bw.y + bw.z, 1e-5);
	vec2 inv_t = 1.0 / max(tile_m, vec2(0.1));
	vec2 uv_x = vec2(v_pm.z, -v_wp.y) * inv_t;
	vec2 uv_y = v_pm.xz * inv_t;
	vec2 uv_z = vec2(v_pm.x, -v_wp.y) * inv_t;

	vec3 alb = tint;
	if (has_albedo) {
		vec3 tx = texture(albedo_tex, uv_x).rgb * bw.x
		        + texture(albedo_tex, uv_y).rgb * bw.y
		        + texture(albedo_tex, uv_z).rgb * bw.z;
		alb = tx * tint;
	}
	float vein = 0.72 + 0.28 * sin(v_wp.y * 5.2 + v_wp.x * 2.1);
	ALBEDO = alb;
	ROUGHNESS = has_rough ? clamp(texture(rough_tex, uv_z).r * 0.55, 0.08, 0.55) : 0.22;
	SPECULAR = 0.75;
	EMISSION = alb * glow_col * glow_strength * vein;
	if (has_normal) {
		vec2 n = (texture(normal_tex, uv_z).rg * 2.0 - 1.0) * 0.6;
		vec3 dp = mat3(VIEW_MATRIX) * vec3(n.x * sign(ln.z), -n.y, 0.0);
		NORMAL = normalize(NORMAL + dp * 0.35);
	}
}
"""
		_moonglass_shader = sh
	var sm := ShaderMaterial.new()
	sm.shader = _moonglass_shader
	sm.set_shader_parameter("tile_m", Vector2(tile, tile))
	sm.set_shader_parameter("glow_strength", glow_strength)
	var texs := _load_family_textures("stone.alabaster")
	if texs["albedo"] != null:
		sm.set_shader_parameter("albedo_tex", texs["albedo"])
		sm.set_shader_parameter("has_albedo", true)
	if texs["normal"] != null:
		sm.set_shader_parameter("normal_tex", texs["normal"])
		sm.set_shader_parameter("has_normal", true)
	if texs["rough"] != null:
		sm.set_shader_parameter("rough_tex", texs["rough"])
		sm.set_shader_parameter("has_rough", true)
	return sm


func build(repo_root: String = "") -> Dictionary:
	_repo_root = repo_root if repo_root != "" else resolve_repo_root()
	mats.clear()
	for k: String in SPECS.keys():
		mats[k] = _make_library_world_pbr(SPECS[k] as Dictionary)
	mats["moonglass"] = make_moonglass_material(0.85, 1.6)
	return mats
