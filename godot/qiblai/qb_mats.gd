extends "res://sanctum/sn_mats.gd"
## QIBLAI SACRED PRECINCT MATERIALS (`godot/qiblai/qb_mats.gd`).
## Extends `SnMats` with rich, weathered mineral limewash, polychrome glazed tiles, beaten gilt copper,
## carved red timber, canonical Xanadu patterns, prismatic stained glass, raked gravel, architectural water,
## botanical foliage cards, animated Order banners, and hour-coupled electrified night glow.

const QS := "res://qiblai/shaders/"
const QbScript := preload("res://qiblai/qb_script.gd")

# Canonical 8 Orders (clockwise from North -Z: 0 N Crimson, 1 NE Saffron, 2 E Gold, 3 SE Green,
# 4 S Turquoise, 5 SW Blue, 6 W Violet, 7 NW White).
const ORDERS := [
	{
		"idx": 0, "id": "cr", "name": "Crimson", "house": "Order of the Flashing Eye",
		"wall": "862422", "trim": "d49430", "band": "481416", "tile": "7c1e20", "marble": "842828",
		"glow": Vector3(1.0, 0.36, 0.22), "banner_dev": 0,
	},
	{
		"idx": 1, "id": "sf", "name": "Saffron", "house": "History Monks (Order of Longsong)",
		"wall": "ba7434", "trim": "2a4e82", "band": "1c3862", "tile": "284e84", "marble": "b87d3c",
		"glow": Vector3(1.0, 0.66, 0.24), "banner_dev": 1, "device_hex": "2c548c",
	},
	{
		"idx": 2, "id": "go", "name": "Gold", "house": "Yellow Monastery (Order of the Beacon)",
		"wall": "b88e42", "trim": "822a22", "band": "563e1c", "tile": "be943c", "marble": "b48c44",
		"glow": Vector3(1.0, 0.80, 0.32), "banner_dev": 0,
	},
	{
		"idx": 3, "id": "gr", "name": "Green", "house": "Order of Viridian Thought",
		"wall": "385c44", "trim": "c48e3c", "band": "1e3828", "tile": "2c5c42", "marble": "385e46",
		"glow": Vector3(0.46, 0.90, 0.56), "banner_dev": 0,
	},
	{
		"idx": 4, "id": "tq", "name": "Turquoise", "house": "Iridescent Order",
		"wall": "2e5e5e", "trim": "dfd5c2", "band": "193c3e", "tile": "246866", "marble": "326262",
		"glow": Vector3(0.32, 0.88, 0.86), "banner_dev": 0,
	},
	{
		"idx": 5, "id": "bl", "name": "Blue", "house": "Order of the Azure Dream",
		"wall": "2e446e", "trim": "cca040", "band": "1a2846", "tile": "284270", "marble": "324872",
		"glow": Vector3(0.46, 0.66, 1.0), "banner_dev": 0,
	},
	{
		"idx": 6, "id": "vi", "name": "Violet", "house": "Order of the Violet Storm",
		"wall": "4c3856", "trim": "c29a42", "band": "2e1e36", "tile": "4a3454", "marble": "523c5c",
		"glow": Vector3(0.80, 0.54, 1.0), "banner_dev": 0,
	},
	{
		"idx": 7, "id": "wh", "name": "White", "house": "Order of the White Lily",
		"wall": "e4ddd0", "trim": "4a8064", "band": "642420", "tile": "54886c", "marble": "e2dbd0",
		"glow": Vector3(1.0, 0.90, 0.74), "banner_dev": 2,
	},
]

var _night_mats: Array = []
var _shaft_mats: Array = []
var _water_mats: Array = []
var _pat_tex_cache := {}
var _qshader_cache := {}


func _qshader(name: String) -> Shader:
	if not _qshader_cache.has(name):
		_qshader_cache[name] = load(QS + name + ".gdshader")
	return _qshader_cache[name] as Shader


func pat_tex(subpath: String, kind := "albedo") -> Texture2D:
	var id := "pat::" + subpath + "/" + kind
	if _pat_tex_cache.has(id):
		return _pat_tex_cache[id] as Texture2D
	var dir := ProjectSettings.globalize_path("res://").path_join("../core/materials/patterns/xanadu/" + subpath)
	var found := ""
	for ext: String in [".jpg", ".png"]:
		var p := dir.path_join(kind + ext)
		if FileAccess.file_exists(p):
			found = p
			break
	if found == "":
		_pat_tex_cache[id] = null
		return null
	var im := Image.load_from_file(found)
	if im == null or im.is_empty():
		_pat_tex_cache[id] = null
		return null
	if kind == "roughness":
		im.convert(Image.FORMAT_L8)
	elif im.detect_alpha() != Image.ALPHA_NONE:
		im.convert(Image.FORMAT_RGBA8)
	else:
		im.convert(Image.FORMAT_RGB8)
	im.generate_mipmaps(kind == "normal")
	var t := ImageTexture.create_from_image(im)
	_pat_tex_cache[id] = t
	return t


func _make_wall_mat(hex: String, lib := "plaster.limewash.red", tile := 2.8, pour := 0.36, flake := 0.32, spec := 0.28) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _qshader("qb_wall")
	m.set_shader_parameter("alb", tex(lib, "albedo"))
	m.set_shader_parameter("nrm", tex(lib, "normal"))
	m.set_shader_parameter("rgh", tex(lib, "roughness"))
	var a := avg(lib)
	m.set_shader_parameter("mean_l", maxf(0.08, a.r * 0.2126 + a.g * 0.7152 + a.b * 0.0722))
	m.set_shader_parameter("tint", lin(hex))
	m.set_shader_parameter("tile", tile)
	m.set_shader_parameter("pour", pour)
	m.set_shader_parameter("flake", flake)
	m.set_shader_parameter("spec", spec)
	return m


func _make_glow_mat(glow_v: Vector3, day_e := 0.08, night_e := 4.0, lib := "stone.alabaster", day_alb := Vector3(0.22, 0.22, 0.20), flick := 0.0, vary_w := 0.0, night_alb := Vector3(-1.0, -1.0, -1.0)) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _qshader("qb_glow")
	m.set_shader_parameter("alb", tex(lib, "albedo"))
	m.set_shader_parameter("day_albedo", day_alb)
	m.set_shader_parameter("night_albedo", night_alb)
	m.set_shader_parameter("glow_col", glow_v)
	m.set_shader_parameter("day_energy", day_e)
	m.set_shader_parameter("night_energy", night_e)
	m.set_shader_parameter("night_mix", 0.0)
	m.set_shader_parameter("flick", flick)
	m.set_shader_parameter("vary_world", vary_w)
	_night_mats.append(m)
	return m


func _make_stained_mat(tint_v: Vector3, tile_sz := Vector2(2.4, 2.4), day_g := 1.25, night_g := 3.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = _qshader("qb_stained")
	m.set_shader_parameter("alb", tex("glass.stained.prismatic", "albedo"))
	m.set_shader_parameter("tile_m", tile_sz)
	m.set_shader_parameter("tint", tint_v)
	m.set_shader_parameter("day_glow", day_g)
	m.set_shader_parameter("night_glow", night_g)
	m.set_shader_parameter("night_mix", 0.0)
	_night_mats.append(m)
	return m


func _make_pat_pbr(subpath: String, tile := 1.6, tint_hex := "ffffff", rough_mul := 0.72, spec := 0.45, metal := 0.05) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://sanctum/shaders/sn_stone.gdshader")
	var ta := pat_tex(subpath, "albedo")
	var tn := pat_tex(subpath, "normal")
	var tr := pat_tex(subpath, "roughness")
	if ta != null:
		m.set_shader_parameter("alb", ta)
	if tn != null:
		m.set_shader_parameter("nrm", tn)
	if tr != null:
		m.set_shader_parameter("rgh", tr)
	m.set_shader_parameter("tile", tile)
	m.set_shader_parameter("tint", lin(tint_hex))
	m.set_shader_parameter("mean_l", 0.5)
	m.set_shader_parameter("macro_k", 0.12)
	m.set_shader_parameter("nscale", 0.55)
	m.set_shader_parameter("rough_mul", rough_mul)
	m.set_shader_parameter("rough_min", 0.16)
	m.set_shader_parameter("spec", spec)
	m.set_shader_parameter("metal", metal)
	return m


func setup_qiblai() -> void:
	common()
	# Preload core library families on worker threads for fast startup
	var preload_keys := [
		"qb.ashlar", "qb.plinth", "qb.sand", "qb.basalt", "qb.wet", "qb.marble.w", "qb.marble.k",
		"qb.gilt", "qb.gilt.m", "qb.copper", "qb.mantra", "qb.bronze", "qb.iron", "qb.verd",
		"qb.timber", "qb.timber.r", "qb.lacq.r", "qb.lacq.k", "qb.plank", "qb.banco",
		"qb.soil", "qb.moss", "qb.tea", "qb.rug.cr", "qb.rug.go", "qb.linen", "qb.azure.cloth",
		"qb.kora.floor", "qb.ave.floor", "qb.court.floor", "qb.temple.floor", "qb.roof.gilt", "qb.roof.tq", "qb.roof.cel",
	]
	# Register declarative stone/metal/wood/floor specs first so load_all pulls them
	add("qb.ashlar", {"lib": "stone.sandstone.ashlar", "blocks": true, "tile": 2.4, "tint": "e4dac6", "macro_k": 0.42, "nscale": 0.58, "rough_add": 0.16, "rough_min": 0.68, "spec": 0.22})
	add("qb.cut.stone", {"lib": "stone.travertine", "tile": 2.6, "tint": "dfd4be", "macro_k": 0.48, "nscale": 0.56, "rough_add": 0.20, "rough_min": 0.74, "spec": 0.18})
	add("qb.rock.grey", {"lib": "stone.ghat.wet", "tile": 2.0, "tint": "6e726e", "macro_k": 0.55, "nscale": 0.95, "rough_mul": 0.92, "rough_min": 0.84, "spec": 0.12})
	add("qb.rock.slate", {"lib": "stone.basalt.polished", "tile": 2.2, "tint": "54585c", "macro_k": 0.52, "nscale": 0.88, "rough_mul": 0.94, "rough_min": 0.86, "spec": 0.10})
	add("qb.plinth", {"lib": "stone.travertine", "tile": 2.6, "tint": "d8ccb4", "macro_k": 0.48, "nscale": 0.62, "rough_add": 0.24, "rough_min": 0.74, "spec": 0.18})
	add("qb.sand", {"lib": "stone.sandstone.ashlar", "tile": 2.4, "tint": "d6b48a", "macro_k": 0.55, "nscale": 0.62, "rough_min": 0.70, "spec": 0.22})
	add("qb.basalt", {"lib": "stone.basalt.polished", "tile": 2.2, "tint": "9aa2ae", "macro_k": 0.42, "nscale": 0.48, "rough_mul": 0.88, "rough_min": 0.72, "spec": 0.18})
	add("qb.wet", {"lib": "stone.ghat.wet", "tile": 2.0, "tint": "767c76", "macro_k": 0.5, "nscale": 0.85, "rough_mul": 0.38, "rough_min": 0.18, "spec": 0.56})
	add("qb.marble.w", {"lib": "stone.marble.calacatta", "tile": 2.6, "turn_k": 0.7, "tint": "eee8dc", "rough_mul": 0.68, "rough_min": 0.48, "nscale": 0.16, "spec": 0.30})
	add("qb.marble.matte", {"lib": "stone.travertine", "tile": 2.8, "turn_k": 0.5, "tint": "e2d8c4", "rough_mul": 0.94, "rough_min": 0.76, "nscale": 0.38, "spec": 0.15})
	add("qb.marble.k", {"lib": "stone.marble.black", "tile": 2.4, "turn_k": 0.7, "tint": "383940", "rough_mul": 0.66, "rough_min": 0.48, "nscale": 0.18, "spec": 0.32})
	add("qb.alab", {"lib": "stone.alabaster", "tile": 1.8, "tint": "f2ead6", "rough_mul": 0.65, "nscale": 0.22})
	add("qb.yeseria", {"lib": "stone.stucco.yeseria", "tile": 1.6, "tint": "ece3cf", "macro_k": 0.22, "nscale": 0.95})
	add("qb.ganch", {"lib": "plaster.ganch.carved", "tile": 1.8, "tint": "f0e6d2", "macro_k": 0.22, "nscale": 0.92})
	add("qb.gilt", {"lib": "metal.gold.sheet.beaten", "tile": 1.4, "metal": 0.85, "tint": "f4cc5e", "rough_mul": 0.76, "rough_add": 0.12, "rough_min": 0.26, "nscale": 0.34, "macro_k": 0.20})
	add("qb.gilt.m", {"lib": "metal.gilt.leaf", "tile": 1.4, "metal": 0.82, "tint": "ecc052", "rough_mul": 0.75, "rough_add": 0.24, "nscale": 0.28, "macro_k": 0.2})
	add("qb.copper", {"lib": "metal.copper.weathered.streaked", "tile": 1.8, "metal": 0.78, "tint": "d48454", "rough_mul": 0.78, "nscale": 0.42})
	add("qb.mantra", {"lib": "metal.copper.mantra", "tile": 1.4, "metal": 0.74, "tint": "e2a458", "rough_mul": 0.62, "nscale": 0.68})
	add("qb.bronze", {"lib": "metal.bronze.cast", "tile": 1.4, "metal": 0.82, "tint": "9a7c52", "rough_mul": 0.72, "nscale": 0.38})
	add("qb.iron", {"lib": "metal.iron.pitted", "tile": 1.4, "metal": 0.85, "tint": "484c52", "rough_mul": 0.82, "nscale": 0.48})
	add("qb.verd", {"lib": "metal.bronze.verdigris", "tile": 1.8, "metal": 0.45, "tint": "76a89c", "rough_mul": 0.85, "nscale": 0.36})
	add("qb.timber", {"lib": "wood.cedar.moorish", "tile": 1.8, "tint": "7c5234", "macro_k": 0.34, "nscale": 0.68, "rough_add": 0.24, "rough_min": 0.72, "spec": 0.14})
	add("qb.timber.r", {"lib": "wood.carved.reddish", "tile": 1.6, "tint": "7a3222", "macro_k": 0.32, "nscale": 0.74, "rough_add": 0.28, "rough_min": 0.76, "spec": 0.14})
	add("qb.lacq.r", {"lib": "wood.lacquer.crimson", "tile": 1.6, "tint": "a2221a", "macro_k": 0.22, "nscale": 0.26, "rough_mul": 0.46, "spec": 0.56})
	add("qb.lacq.k", {"lib": "wood.lacquer.black", "tile": 1.6, "tint": "282428", "macro_k": 0.22, "nscale": 0.24, "rough_mul": 0.48, "spec": 0.54})
	add("qb.plank", {"lib": "wood.old_wooden_floor_02", "tile": 2.0, "tint": "9c744c", "macro_k": 0.35, "nscale": 0.58})
	add("qb.banco", {"lib": "earth.banco", "tile": 2.4, "tint": "c88a56", "macro_k": 0.55, "nscale": 0.78, "rough_add": 0.16})
	add("qb.soil", {"lib": "earth.banco", "tile": 1.6, "tint": "966c48", "macro_k": 0.52, "nscale": 0.96, "rough_min": 0.96, "spec": 0.03})
	add("qb.moss", {"lib": "ground.moss002", "tile": 2.0, "tint": "5a7d3e", "macro_k": 0.72, "nscale": 0.95, "rough_min": 0.90, "spec": 0.05})
	add("qb.lawn", {"lib": "ground.moss002", "tile": 4.2, "tint": "7c9452", "macro_k": 0.95, "nscale": 0.96, "rough_min": 0.94, "spec": 0.03})
	add("qb.terra", {"lib": "earth.banco", "tile": 1.6, "tint": "b46a46", "macro_k": 0.38, "nscale": 0.68, "rough_min": 0.74, "spec": 0.16})
	add("qb.skin", {"lib": "stone.travertine", "tile": 1.2, "tint": "c99874", "macro_k": 0.14, "nscale": 0.18, "rough_min": 0.66, "spec": 0.20})
	add("qb.sand.pit", {"lib": "ground.gravel019", "tile": 1.8, "tint": "c6ae84", "macro_k": 0.50, "nscale": 0.88, "rough_min": 0.92, "spec": 0.06})
	add("qb.ash", {"lib": "stone.basalt.polished", "tile": 1.2, "tint": "222022", "macro_k": 0.40, "nscale": 0.85, "rough_min": 0.94, "spec": 0.06})
	add("qb.tea", {"lib": "foliage.tea.clipped", "tile": 1.2, "tint": "467e38", "macro_k": 0.38, "nscale": 1.05, "rough_min": 0.82, "spec": 0.10})
	add("qb.lotus.pad", {"lib": "foliage.tea.clipped", "tile": 1.0, "tint": "366e3a", "macro_k": 0.24, "nscale": 0.55, "rough_min": 0.64, "spec": 0.18})
	add("qb.bark", {"lib": "bark.cedar.red", "tile": 1.4, "tint": "8a5c44", "macro_k": 0.45, "nscale": 1.0, "rough_min": 0.84, "spec": 0.08})
	add("qb.rug.cr", {"lib": "cloth.rug.temple", "tile": 2.2, "tint": "a6221c", "rough_add": 0.25, "spec": 0.12})
	add("qb.rug.go", {"lib": "cloth.rug.pile", "tile": 2.0, "tint": "c68c28", "rough_add": 0.25, "spec": 0.12})
	add("qb.linen", {"lib": "cloth.cotton.muslin", "tile": 1.2, "tint": "f4eee2", "rough_add": 0.35, "rough_min": 0.94, "spec": 0.04})
	add("qb.jade.cloth", {"lib": "cloth.cotton.muslin", "tile": 1.2, "tint": "5c9074", "rough_add": 0.32, "rough_min": 0.90, "spec": 0.06})
	add("qb.azure.cloth", {"lib": "cloth.blanket.azure", "tile": 1.4, "tint": "2c56a8", "rough_add": 0.30, "rough_min": 0.88, "spec": 0.06})
	add("qb.roof.gilt", {"lib": "roof.scale.gilt", "tile": 0.84, "metal": 0.74, "tint": "e8ba48", "rough_mul": 0.78, "rough_add": 0.12, "rough_min": 0.30, "nscale": 0.82})
	add("qb.roof.tq", {"lib": "roof.tile.zsolnay.teal", "tile": 0.86, "metal": 0.04, "tint": "1c8682", "rough_mul": 0.72, "rough_min": 0.48, "nscale": 0.82, "spec": 0.34})
	add("qb.roof.cel", {"lib": "roof.tile.celadon", "tile": 0.86, "metal": 0.08, "tint": "468864", "rough_mul": 0.50, "nscale": 0.84, "spec": 0.52})
	add("qb.roof.slate", {"lib": "roof.scale.slate", "tile": 0.88, "tint": "445670", "rough_mul": 0.70, "nscale": 0.82})
	add("qb.tile.tq", {"lib": "tile.kashi.teal_relief", "tile": 1.4, "tint": "229e9a", "rough_mul": 0.42, "nscale": 0.85, "spec": 0.64})
	add("qb.tile.muq", {"lib": "tile.muqarnas.turquoise", "tile": 1.4, "tint": "1a8c8c", "rough_mul": 0.46, "nscale": 0.88, "spec": 0.60})
	add("qb.stars", {"lib": "ceiling.night.stars", "tile": 2.4, "tint": "d8e2ff", "macro_k": 0.15, "nscale": 0.42})
	add("qb.mural.dream", {"lib": "wall.mural.dream", "tile": 3.0, "tint": "88a4dc", "macro_k": 0.12, "nscale": 0.35})
	add("qb.mural.temple", {"lib": "wall.mural.temple", "tile": 3.0, "tint": "eccca0", "macro_k": 0.12, "nscale": 0.35})
	add("qb.ceramic.tq", {"lib": "ceramic.glaze", "tile": 1.4, "tint": "1a9894", "rough_mul": 0.35, "rough_min": 0.12, "spec": 0.65})
	add("qb.ceramic.vi", {"lib": "ceramic.glaze", "tile": 1.4, "tint": "642a96", "rough_mul": 0.35, "rough_min": 0.12, "spec": 0.65})

	# Laid stone floors using `sn_floor` shader (matte weathered stone with low `spec = 0.14` -> ZERO SSR cyan sky-mirror patches in `28`!)
	add("qb.kora.floor", {
		"s": "sn_floor", "lib": "stone.travertine", "lib2": "stone.sandstone.ashlar",
		"tile": 2.6, "slab": Vector2(2.4, 1.8), "pat": 3, "p0": 4.8, "p1": 0.52,
		"tint": "e2d5bc", "tint2": "d2c4a8", "rough_mul": 0.92, "rough_add": 0.20, "spec": 0.14,
		"joint": 0.015, "joint_metal": 0.15, "joint_col": Vector3(0.28, 0.24, 0.18), "vary": 0.14,
	})
	add("qb.ave.floor", {
		"s": "sn_floor", "lib": "paving.flagstone", "lib2": "stone.travertine",
		"tile": 2.4, "slab": Vector2(1.8, 1.4), "pat": 3, "p0": 3.2, "p1": 0.55,
		"tint": "c6bcab", "tint2": "dad0bc", "rough_mul": 0.92, "rough_add": 0.18, "spec": 0.14,
		"joint": 0.018, "joint_metal": 0.0, "joint_col": Vector3(0.14, 0.13, 0.11), "vary": 0.14,
	})
	add("qb.court.floor", {
		"s": "sn_floor", "lib": "stone.travertine", "lib2": "stone.sandstone.ashlar",
		"tile": 2.6, "slab": Vector2(2.0, 1.4), "pat": 3, "p0": 3.6, "p1": 0.48,
		"tint": "dfd4be", "tint2": "cfc2aa", "rough_mul": 0.96, "rough_add": 0.28, "spec": 0.12,
		"joint": 0.014, "joint_metal": 0.0, "joint_col": Vector3(0.18, 0.16, 0.13), "vary": 0.12,
	})
	add("qb.temple.floor", {
		"s": "sn_floor", "lib": "stone.marble.black", "lib2": "stone.marble.calacatta",
		"tile": 2.6, "slab": Vector2(2.0, 2.0), "pat": 0,
		"tint": "363842", "tint2": "e8e2d4", "rough_mul": 0.82, "rough_add": 0.25,
		"joint": 0.014, "joint_metal": 0.9, "joint_col": Vector3(0.72, 0.54, 0.18), "vary": 0.16, "spec": 0.20,
	})

	load_all(preload_keys)

	# Weathered limewash architectural base plaster (warm mineral discipline — clamped below night glare albedo!)
	add("qb.wash", {"mat": _make_wall_mat("d8ceba", "plaster.white_stucco_02", 3.4, 0.26, 0.16, 0.10)})
	add("qb.wash.in", {"mat": _make_wall_mat("d6c8b0", "plaster.white_stucco_02", 3.2, 0.10, 0.12, 0.10)})
	add("qb.redwall", {"mat": _make_wall_mat("842220", "plaster.limewash.red", 3.2, 0.26, 0.18, 0.12)})
	add("qb.band", {"mat": _make_wall_mat("461618", "plaster.limewash.red", 2.4, 0.20, 0.14, 0.12)})
	add("qb.ochre", {"mat": _make_wall_mat("c89030", "plaster.ochre", 3.0, 0.24, 0.16, 0.12)})
	add("qb.order.blue", {"mat": _make_wall_mat("2a528a", "plaster.limewash.red", 3.0, 0.24, 0.16, 0.14)})

	# All 8 Canonical Orders: aged hand-troweled mineral limewash (ZERO uniform flat plastic CGI paint in `23`/`25`/`24`!)
	for ord_d: Dictionary in ORDERS:
		var oid: String = str(ord_d["id"])
		var flk := 0.20 if oid in ["gr", "tq", "bl", "vi"] else 0.16
		var pr := 0.28 if oid in ["gr", "tq", "bl", "vi"] else 0.22
		add("w." + oid, {"mat": _make_wall_mat(str(ord_d["wall"]), "plaster.white_stucco_02" if oid in ["tq", "vi", "go", "gr", "bl", "wh"] else "plaster.limewash.red", 3.4, pr, flk, 0.10)})
		add("wi." + oid, {"mat": _make_wall_mat(str(ord_d["wall"]), "plaster.white_stucco_02", 3.2, 0.0, 0.08, 0.18)})
		add("b." + oid, {"mat": _make_wall_mat(str(ord_d["band"]), "plaster.white_stucco_02", 2.4, 0.14, 0.10, 0.18)})
		add("tr." + oid, {"mat": _make_wall_mat(str(ord_d["trim"]), "plaster.ochre", 2.4, 0.12, 0.10, 0.20)})
		add("t." + oid, {"mat": _make_pat_pbr("temple-tile-prismatic", 1.1, str(ord_d["tile"]), 0.48, 0.50, 0.05)})
		add("m." + oid, {"lib": "stone.marble.calacatta", "tile": 2.2, "sat": 0.12, "tint": str(ord_d["marble"]), "rough_mul": 0.62, "rough_min": 0.44, "nscale": 0.18, "spec": 0.32})
		add("mp." + oid, {"lib": "stone.travertine", "tile": 2.4, "sat": 0.14, "tint": str(ord_d["marble"]), "rough_mul": 0.92, "rough_min": 0.72, "nscale": 0.38, "spec": 0.14})
		add("g." + oid, {"mat": _make_glow_mat(ord_d["glow"] as Vector3, 0.14, 1.85, "glass.frosted", Vector3(0.24, 0.24, 0.24)), "lit": 1.0, "cast": false})
		add("st." + oid, {"mat": _make_stained_mat(lin(str(ord_d["wall"])) * 0.78 + Vector3(0.32, 0.32, 0.32), Vector2(2.2, 2.2), 1.55, 1.85), "lit": 1.0, "cast": false})

		# Animated silk/brocade banner
		var bm := ShaderMaterial.new()
		bm.shader = _qshader("qb_banner")
		bm.set_shader_parameter("alb", tex("cloth.brocade.damask", "albedo"))
		bm.set_shader_parameter("nrm", tex("cloth.brocade.damask", "normal"))
		bm.set_shader_parameter("primary", lin(str(ord_d["wall"])))
		bm.set_shader_parameter("border_col", lin("e4b030"))
		bm.set_shader_parameter("band_col", lin(str(ord_d["band"])))
		bm.set_shader_parameter("device_col", lin(str(ord_d.get("device_hex", ord_d["trim"]))))
		bm.set_shader_parameter("device_kind", int(ord_d["banner_dev"]))
		add("bn." + oid, {"mat": bm, "cast": true})

		# Vivid Chromatic Prismatic Light Shaft (saturated jewel color per Order by day; 100% OFF at midnight in `06`!)
		var shm := ShaderMaterial.new()
		shm.shader = _qshader("qb_shaft")
		shm.set_shader_parameter("beam_color", ord_d["glow"] as Vector3)
		shm.set_shader_parameter("intensity", 0.42)
		shm.set_shader_parameter("night_scale", 0.0)
		shm.set_shader_parameter("night_mix", 0.0)
		_shaft_mats.append(shm)
		add("sh." + oid, {"mat": shm, "lit": 1.0, "cast": false})
		# Daytime-only Stained-Glass Floor Caustic Pool matching each Order's jewel hue (OFF at midnight!)
		var cam := ShaderMaterial.new()
		cam.shader = _qshader("qb_shaft")
		cam.set_shader_parameter("beam_color", ord_d["glow"] as Vector3)
		cam.set_shader_parameter("intensity", 0.56)
		cam.set_shader_parameter("night_scale", 0.0)
		cam.set_shader_parameter("night_mix", 0.0)
		_shaft_mats.append(cam)
		add("ca." + oid, {"mat": cam, "lit": 1.0, "cast": false})

	# Prismatic stained glass (multi-color leaded glass — rich backlit by day, glowing jewel lantern by night!)
	add("qb.stained", {"mat": _make_stained_mat(Vector3(1.05, 1.05, 1.05), Vector2(2.6, 2.6), 1.65, 1.85), "lit": 1.0, "cast": false})

	# Electrified lamps, varied exterior windows, interior night-accurate exterior windows, burning embers & volumetric curling flames + smoke!
	add("qb.lamp", {"mat": _make_glow_mat(Vector3(1.0, 0.74, 0.36), 0.12, 3.6, "glass.frosted", Vector3(0.76, 0.72, 0.64)), "lit": 1.0, "cast": false})
	add("qb.lamp.in", {"mat": _make_glow_mat(Vector3(1.0, 0.74, 0.38), 1.15, 3.4, "stone.alabaster", Vector3(0.84, 0.78, 0.68)), "lit": 1.0, "cast": false})
	add("qb.win", {"mat": _make_glow_mat(Vector3(1.0, 0.68, 0.32), 0.0, 2.55, "glass.moonglass.leaded", Vector3(0.05, 0.07, 0.10), 0.0, 1.0), "lit": 1.0, "cast": false})
	# Interior-facing window pane: soft sunlit sky glow by day, DEEP DARK STARRY MIDNIGHT GLASS at night (zero pale bounce!)
	add("qb.win.in", {"mat": _make_glow_mat(Vector3(0.08, 0.12, 0.24), 1.05, 0.03, "glass.moonglass.leaded", Vector3(0.84, 0.82, 0.76), 0.0, 0.0, Vector3(0.012, 0.018, 0.034)), "lit": 1.0, "cast": false})
	add("qb.ember", {"mat": _make_glow_mat(Vector3(1.0, 0.16, 0.005), 0.28, 1.15, "stone.basalt.polished", Vector3(0.05, 0.015, 0.008), 1.0), "lit": 1.0, "cast": false})
	var fm := ShaderMaterial.new()
	fm.shader = _qshader("qb_fire")
	fm.set_shader_parameter("is_smoke", 0.0)
	fm.set_shader_parameter("intensity", 2.75)
	add("qb.flame", {"mat": fm, "lit": 1.0, "cast": false})
	var smk := ShaderMaterial.new()
	smk.shader = _qshader("qb_fire")
	smk.set_shader_parameter("is_smoke", 1.0)
	smk.set_shader_parameter("speed", 1.4)
	add("qb.smoke", {"mat": smk, "lit": 0.0, "cast": false})
	add("qb.star.glow", {"mat": _make_glow_mat(Vector3(0.75, 0.84, 1.0), 0.12, 1.25, "stone.alabaster", Vector3(0.45, 0.54, 0.72)), "lit": 1.0, "cast": false})

	# Canonical Xanadu pattern surfaces
	add("qb.coffer", {"mat": _make_pat_pbr("coffer-ceiling", 1.8, "ffffff", 0.55, 0.42, 0.08)})
	add("qb.haft", {"mat": _make_pat_pbr("haft-rangi", 1.6, "ffffff", 0.36, 0.62, 0.06)})
	add("qb.zellige", {"mat": _make_pat_pbr("zellige-star", 1.5, "ffffff", 0.38, 0.62, 0.06)})
	add("qb.wave", {"mat": _make_pat_pbr("wave-mosaic", 1.2, "ffffff", 0.44, 0.55, 0.04)})
	add("qb.wheel.broc", {"mat": _make_pat_pbr("prismarchy-eight-spoke", 1.5, "ffffff", 0.76, 0.20, 0.12)})

	# Damsel with Dulcimer focal mural with CANONICAL BROKEN WHEEL shader restoration (`qb_damsel.gdshader`, `07`, `33`)!
	var dm := ShaderMaterial.new()
	dm.shader = _qshader("qb_damsel")
	dm.set_shader_parameter("alb", pat_tex("damsel-mural", "albedo"))
	dm.set_shader_parameter("nrm", pat_tex("damsel-mural", "normal"))
	dm.set_shader_parameter("normal_scale", 0.55)
	add("qb.damsel", {"mat": dm})

	var hm := StandardMaterial3D.new()
	hm.resource_name = "qb_hanging_damsel"
	hm.albedo_texture = pat_tex("hanging-damsel-dulcimer", "albedo")
	hm.roughness = 0.78
	add("qb.hang.damsel", {"mat": hm})

	# Carved marble jali lattice screen
	var jm := ShaderMaterial.new()
	jm.shader = _qshader("qb_jali")
	jm.set_shader_parameter("alb", pat_tex("jali", "albedo"))
	jm.set_shader_parameter("tile_m", Vector2(1.6, 1.6))
	jm.set_shader_parameter("tint", lin("f0e8d8"))
	add("qb.jali", {"mat": jm})

	var jw := jm.duplicate() as ShaderMaterial
	jw.set_shader_parameter("tint", lin("7e4c2e"))
	add("qb.jali.wood", {"mat": jw})

	# Canonical Xanadui Script Plaques, 8 UNIQUE Order Stanzas, Hospital Mercy Oath & Mantra Drum Wraps (ZERO English, ZERO 8x copy-paste!)
	add("qb.scr.gate", {"mat": QbScript.plaque_material(QbScript.TEXT_GATE, "maroon_gold", 768, 224)})
	add("qb.scr.hall", {"mat": QbScript.plaque_material(QbScript.TEXT_HALL, "maroon_gold", 768, 224)})
	add("qb.scr.stele", {"mat": QbScript.plaque_material(QbScript.TEXT_SONG, "stone_gold", 1024, 320)})
	add("qb.scr.frieze", {"mat": QbScript.plaque_material(QbScript.TEXT_SONG, "parchment_ink", 1024, 224)})
	add("qb.scr.drum", {"mat": QbScript.plaque_material(QbScript.TEXT_SONG, "copper_mantra", 1024, 512)})
	add("qb.scr.heal", {"mat": QbScript.plaque_material(QbScript.TEXT_HEAL, "maroon_gold", 896, 224)})
	for oi_s in range(8):
		add("qb.scr.ord.%d" % oi_s, {"mat": QbScript.plaque_material(str(QbScript.ORDER_VERSES[oi_s]), "maroon_gold", 1024, 240)})

	# Architectural mirror-reflective water shaders (calm natural stone beds -> ZERO repeating paisley wallpaper in `13`!)
	for wspec: Array in [
		["qb.water.tq", "stone.ghat.wet", Vector3(0.09, 0.34, 0.32), Vector3(0.006, 0.036, 0.044), Vector2(0.0, 0.0), 0.24],
		["qb.water.flow", "stone.ghat.wet", Vector3(0.12, 0.42, 0.44), Vector3(0.010, 0.048, 0.056), Vector2(0.0, 0.82), 0.32],
		["qb.water.bl", "stone.basalt.polished", Vector3(0.04, 0.10, 0.28), Vector3(0.004, 0.010, 0.036), Vector2(0.0, 0.0), 0.22],
		["qb.water.clear", "stone.travertine", Vector3(0.36, 0.40, 0.36), Vector3(0.010, 0.036, 0.040), Vector2(0.0, 0.20), 0.34],
	]:
		var wm := ShaderMaterial.new()
		wm.shader = _qshader("qb_water")
		wm.set_shader_parameter("bed", tex(str(wspec[1]), "albedo"))
		wm.set_shader_parameter("bed_tint", wspec[2])
		wm.set_shader_parameter("body_col", wspec[3])
		wm.set_shader_parameter("flow", wspec[4])
		wm.set_shader_parameter("clarity", float(wspec[5]))
		wm.set_shader_parameter("night_mix", 0.0)
		_water_mats.append(wm)
		add(str(wspec[0]), {"mat": wm, "cast": false})

	# Raked mineral gravel (NE Stone Garden) — rock positions populated by qb_gardens.gd
	var rm := ShaderMaterial.new()
	rm.shader = _qshader("qb_rake")
	rm.set_shader_parameter("alb", tex("ground.gravel019", "albedo"))
	rm.set_shader_parameter("nrm", tex("ground.gravel019", "normal"))
	rm.set_shader_parameter("dye", Vector3(0.56, 0.52, 0.44))
	rm.set_shader_parameter("gap", 0.34)
	add("qb.raked", {"mat": rm})

	# Botanical foliage cards (exact atlas grid per texture: 1x1 full sprig for cherry/violet/broadleaf -> ZERO floating cropped petals in `17`!; 3x3 atlas for ginkgo/white/tea/fern/reed/lotus!)
	for lspec: Array in [
		["lf.ginkgo", "card.ginkgo", "e6c446", 0.022, 0.42, Vector2(3.0, 3.0)],
		["lf.cherry", "card.blossom.cherry", "e46878", 0.022, 0.44, Vector2(1.0, 1.0)],
		["lf.white", "card.blossom.white", "f2eee2", 0.020, 0.42, Vector2(3.0, 3.0)],
		["lf.green", "card.broadleaf", "4c8840", 0.022, 0.40, Vector2(1.0, 1.0)],
		["lf.cypress", "card.crop.tea", "2e6234", 0.014, 0.32, Vector2(3.0, 3.0)],
		["lf.willow", "card.broadleaf", "609a4c", 0.028, 0.42, Vector2(1.0, 1.0)],
		["lf.violet", "card.blossom.cherry", "9e68cc", 0.022, 0.44, Vector2(1.0, 1.0)],
		["lf.tea", "card.crop.tea", "448038", 0.016, 0.35, Vector2(3.0, 3.0)],
		["lf.fern", "card.fern.porcelain", "448042", 0.018, 0.42, Vector2(3.0, 3.0)],
		["lf.reed", "card.reed", "628442", 0.030, 0.38, Vector2(3.0, 3.0)],
		["lf.lotus.pad", "card.lotus", "84a072", 0.004, 0.22, Vector2(3.0, 3.0)],
		["lf.lotus.blm", "card.lotus.bloom", "f4e6e2", 0.008, 0.38, Vector2(3.0, 3.0)],
	]:
		var lm := ShaderMaterial.new()
		lm.shader = _qshader("qb_leaf")
		lm.set_shader_parameter("alb", tex(str(lspec[1]), "albedo"))
		lm.set_shader_parameter("grid", lspec[5] as Vector2)
		lm.set_shader_parameter("tint", lin(str(lspec[2])))
		lm.set_shader_parameter("sway", float(lspec[3]))
		lm.set_shader_parameter("back", float(lspec[4]))
		lm.set_shader_parameter("night_mix", 0.0)
		lm.set_shader_parameter("night_dim", 0.56 if str(lspec[0]) == "lf.lotus.blm" else 0.16)
		_night_mats.append(lm)
		add(str(lspec[0]), {"mat": lm, "cast": true})


func set_time(night_f: float) -> void:
	var nf := clampf(night_f, 0.0, 1.0)
	for m_v: Variant in _night_mats:
		(m_v as ShaderMaterial).set_shader_parameter("night_mix", nf)
	for s_v: Variant in _shaft_mats:
		(s_v as ShaderMaterial).set_shader_parameter("night_mix", nf)
	for w_v: Variant in _water_mats:
		(w_v as ShaderMaterial).set_shader_parameter("night_mix", nf)
