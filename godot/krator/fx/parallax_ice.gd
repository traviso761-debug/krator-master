class_name KParallaxIce
extends RefCounted
## Ice with fake depth (parallax_ice.gdshader, NekotoArts's CC0 shader) for frozen water, ice sheets and glacier pools:
## a material for a flat mesh, with textures generated here when none are given.
##
##   var m := KParallaxIce.material()                                       procedural frost, bubbles and cracks
##   var m := KParallaxIce.material({"over": tex_a, "under": tex_b, "normal": tex_n, "depth": 0.15})
##   var sheet := KParallaxIce.sheet(parent, Vector3(x, y, z), Vector2(40, 40))   a plane of it
##
## Textures: the material library's own ice (core/materials/library: ice.glacier's milky surface over, ice.clear's deep
## blue cracks under, ice.clear's normal), as {"over_set": id, "under_set": id, "normal_set": id}. Where a set is missing
## (an LFS pointer in a skip-smudge checkout) the procedural noise below stands in, and says so once.

const SHADER := preload("res://krator/fx/parallax_ice.gdshader")
const DEFAULT_SETS := {"over_set": "ice.glacier", "under_set": "ice.clear", "normal_set": "ice.clear"}

static var _tex := {}
const _Hydrator := preload("res://krator/kit_pbr_hydrator.gd")
static var _lib_cache := {}
static var _warned := false


## a library set's map ("albedo" or "normal"), or null when it is not there (a pointer file reads as a broken image)
static func lib_tex(set_id: String, map: String) -> Texture2D:
	var p: String = _Hydrator.repo_root() + "/core/materials/library/" + set_id + "/" + map + ".jpg"
	var t: Texture2D = _Hydrator.load_tex_cached(p, _lib_cache)
	if t == null and not _warned:
		push_warning("KParallaxIce: %s not in this checkout (git lfs pull it); procedural ice stands in" % p)
		_warned = true
	return t


static func _noise_tex(key: String, ntype: int, freq: float, seed: int, normal := false, cell := false) -> NoiseTexture2D:
	if _tex.has(key):
		return _tex[key]
	var fn := FastNoiseLite.new()
	fn.noise_type = ntype
	fn.frequency = freq
	fn.seed = seed
	fn.fractal_type = FastNoiseLite.FRACTAL_FBM
	fn.fractal_octaves = 4
	if cell:
		fn.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
		fn.cellular_distance_function = FastNoiseLite.DISTANCE_EUCLIDEAN
		fn.fractal_type = FastNoiseLite.FRACTAL_NONE
	var t := NoiseTexture2D.new()
	t.width = 512
	t.height = 512
	t.seamless = true
	t.noise = fn
	t.generate_mipmaps = true
	if normal:
		t.as_normal_map = true
		t.bump_strength = 4.0
	_tex[key] = t
	return t


## the surface: pale frost, faintly mottled
static func frost() -> NoiseTexture2D:
	var t := _noise_tex("over", FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.012, 3)
	if t.color_ramp == null:
		var g := Gradient.new()
		g.set_color(0, Color(0.55, 0.62, 0.66))
		g.set_color(1, Color(0.92, 0.96, 0.98))
		t.color_ramp = g
	return t


## inside the ice: the cracks between cells, bright, on dark
static func cracks() -> NoiseTexture2D:
	var t := _noise_tex("under", FastNoiseLite.TYPE_CELLULAR, 0.018, 11, false, true)
	if t.color_ramp == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.06, 0.2, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1), Color(0.75, 0.85, 0.9), Color(0.25, 0.3, 0.34), Color(0.2, 0.24, 0.28)])
		t.color_ramp = g
	return t


static func surface_normal() -> NoiseTexture2D:
	return _noise_tex("normal", FastNoiseLite.TYPE_SIMPLEX_SMOOTH, 0.02, 5, true)


static func material(opts: Dictionary = {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = SHADER
	var over: Texture2D = opts.get("over", lib_tex(String(opts.get("over_set", DEFAULT_SETS["over_set"])), "albedo"))
	var under: Texture2D = opts.get("under", lib_tex(String(opts.get("under_set", DEFAULT_SETS["under_set"])), "albedo"))
	var nrm: Texture2D = opts.get("normal", lib_tex(String(opts.get("normal_set", DEFAULT_SETS["normal_set"])), "normal"))
	m.set_shader_parameter("over_texture", over if over != null else frost())
	m.set_shader_parameter("under_texture", under if under != null else cracks())
	m.set_shader_parameter("surface_normalmap", nrm if nrm != null else surface_normal())
	for k: String in ["depth", "deep_layer", "deep_ratio", "normal_depth", "roughness", "metallic", "specular", "refractive_index", "uv_m"]:
		if opts.has(k):
			m.set_shader_parameter(k, float(opts[k]))
	for k: String in ["top_color", "deep_color"]:
		if opts.has(k):
			m.set_shader_parameter(k, opts[k])
	return m


static func sheet(parent: Node, at: Vector3, size: Vector2, opts: Dictionary = {}) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size
	mi.mesh = pm
	mi.material_override = material(opts)
	mi.position = at
	parent.add_child(mi)
	return mi
