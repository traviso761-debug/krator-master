extends RefCounted
## KLPLANT's library: a preset baked once into K variants (each with its LOD meshes) and the Realistic Tree material
## that draws them (shaders/realistic_tree.gdshader). Variants are cached per (preset, world seed, K): every field, test
## and graft that asks for the same plant shares the same meshes.
##   var lib := KLPlantLib.variants("bush", 7, 4)       # [{meshes: [lod0, lod1, lod2], tris, material, centre, radius, ...}]
##   var m := KLPlantLib.material(preset, centre, radius, {"large_wind_power": 0.0})

const KLPlant := preload("res://krator/lplant/lplant.gd")
const KLPresets := preload("res://krator/lplant/lplant_presets.gd")
const KRand := preload("res://tests/rand/krand.gd")
const KProcMesh := preload("res://krator/kproc_mesh.gd")
const SHADER := preload("res://shaders/realistic_tree.gdshader")

static var _cache := {}
static var _shared := {}


## the seed of variant v of a preset in a world: core/rand's hash of (the world, the preset's name, v)
static func variant_seed(world_seed: int, preset_name: String, v: int) -> int:
	return KRand.hash_ints(KRand.child(world_seed, preset_name), [v])


## K variants of a preset, baked once (the build is bounded by the preset's max_gen and max_modules)
static func variants(preset_name: String, world_seed: int, k: int, lods: int = 3) -> Array:
	var key := "%s|%d|%d|%d" % [preset_name, world_seed, k, lods]
	if _cache.has(key):
		return _cache[key]
	var pr := KLPresets.by_name(preset_name)
	var g := KLPlant.new(pr)
	var out: Array = []
	for v in range(k):
		var b := g.build(variant_seed(world_seed, preset_name, v), lods)
		b["seed"] = variant_seed(world_seed, preset_name, v)
		b["material"] = material(pr, b["centre"], b["radius"])
		out.append(b)
	_cache[key] = out
	return out


## the textures every material of the method shares: the light gradient (dark inside the crown, warm at its rim), the
## per-plant tint gradient, the wind noise
static func _shared_tex() -> Dictionary:
	if not _shared.is_empty():
		return _shared
	var lg := Gradient.new()
	lg.set_color(0, Color(0.30, 0.33, 0.30))
	lg.set_color(1, Color(1.0, 0.98, 0.92))
	lg.add_point(0.55, Color(0.72, 0.74, 0.68))
	var lt := GradientTexture1D.new()
	lt.gradient = lg
	var rg := Gradient.new()
	rg.set_color(0, Color(0.86, 0.92, 0.80))
	rg.set_color(1, Color(1.08, 1.02, 0.86))
	rg.add_point(0.5, Color(0.96, 1.0, 0.94))
	var rt := GradientTexture1D.new()
	rt.gradient = rg
	var nz := FastNoiseLite.new()
	nz.seed = 1213
	nz.frequency = 0.02
	var wt := NoiseTexture2D.new()
	wt.width = 256
	wt.height = 256
	wt.seamless = true
	wt.noise = nz
	var rn := Gradient.new()
	rn.set_color(0, Color(0.88, 0.88, 0.88))
	rn.set_color(1, Color(1.06, 1.04, 1.02))
	var rnt := GradientTexture1D.new()
	rnt.gradient = rn
	_shared = {"light": lt, "rand": rt, "rand_n": rnt, "wind": wt}
	return _shared


## the Realistic Tree material for one variant: its crown's centre and reach set (the page left
## distance_from_center_factor without a default), the preset's library card and bark
static func material(pr: Dictionary, centre: Vector3, radius: float, over: Dictionary = {}) -> ShaderMaterial:
	var sh := _shared_tex()
	var m := ShaderMaterial.new()
	m.shader = SHADER
	var leaf := _leaf_tex(str(pr.get("leaf", "card.orchard.small")))
	if leaf != null:
		m.set_shader_parameter("leaf_texture", leaf)
		m.set_shader_parameter("leaf_scattering_texture", leaf)
	# the bark: a library set, or a kit's own map by its path (its relief then from the library set bark_n names),
	# its pattern's contrast raised about its mean by bark_con
	var bark := str(pr.get("bark", "bark.smooth"))
	var ba := _leaf_tex(bark, float(pr.get("bark_con", 1.0)), float(pr.get("bark_sat", 1.0)))
	var bn := KProcMesh.tex(str(pr.get("bark_n", bark)) if bark.contains("/") else bark, "normal")
	if ba != null:
		m.set_shader_parameter("trunk_albedo", ba)
	if bn != null:
		m.set_shader_parameter("trunk_normal", bn)
	var bt: Color = pr.get("bark_tint", Color.WHITE)
	m.set_shader_parameter("trunk_tint", Vector3(bt.r, bt.g, bt.b))
	m.set_shader_parameter("light_gradient", sh["light"])
	# the per-plant gradient is greenish (a leaf's): a preset of another colour asks for a neutral one
	m.set_shader_parameter("random_gradient", sh["rand_n"] if bool(pr.get("neutral_rand", false)) else sh["rand"])
	m.set_shader_parameter("wind_texture", sh["wind"])
	m.set_shader_parameter("leaf_atlas_cells", 3.0 if int(pr.get("leaf_cells", 9)) == 9 else 1.0)
	var tint: Color = pr.get("tint", Color.WHITE)
	m.set_shader_parameter("leaf_tint", Vector3(tint.r, tint.g, tint.b))
	m.set_shader_parameter("scatter_tint", Vector3(tint.r * 1.5, tint.g * 1.4, tint.b * 0.8))
	m.set_shader_parameter("leaf_center_position", centre)
	m.set_shader_parameter("distance_from_center_factor_offset", -centre)
	m.set_shader_parameter("distance_from_center_factor", maxf(0.1, radius))
	# a leaf's own wind is small: a bush is 1.5 m, the page's tree twenty (0.08 lifts an outer card's tip ~5 cm at most)
	m.set_shader_parameter("wind_power", float(pr.get("wind_power", 0.08)))
	m.set_shader_parameter("random_scale_power", 0.16)
	# a preset's own shader values (a pale blossom wants more front light than a green leaf)
	var psh: Dictionary = pr.get("shader", {})
	for k: String in psh.keys():
		m.set_shader_parameter(k, psh[k])
	for k: String in over.keys():
		m.set_shader_parameter(k, over[k])
	return m


static var _sheet_cache := {}


## a leaf sheet: a library set's albedo by its id, or a kit's own sheet by its path from the repo's root (a 3 x 3 atlas,
## e.g. biomes/xanadu/tex/willow.albedo.webp: the frost willow's hanging fronds, which no library card draws; or a kit's
## bark, biomes/xanadu/tex/bark0.albedo.webp, the whorl stripes). con > 1 spreads each channel about its mean (a pattern's
## contrast, its mean kept, so the species' tint still lands)
static func _leaf_tex(id: String, con: float = 1.0, sat: float = 1.0) -> Texture2D:
	if not id.contains("/"):
		return KProcMesh.tex(id, "albedo")
	var ck := "%s|%.2f|%.2f" % [id, con, sat]
	if _sheet_cache.has(ck):
		return _sheet_cache[ck]
	var p := ProjectSettings.globalize_path("res://").path_join("../" + id)
	var t: Texture2D = null
	if FileAccess.file_exists(p) and FileAccess.get_file_as_bytes(p).size() > 2048:
		var img := Image.load_from_file(p)
		if img != null and not img.is_empty():
			if absf(con - 1.0) > 0.01 or absf(sat - 1.0) > 0.01:
				_spread_contrast(img, con, sat)
			img.generate_mipmaps()
			t = ImageTexture.create_from_image(img)
	if t == null:
		push_warning("KLPLANT: sheet %s missing (an LFS pointer? git lfs pull --include=%s)" % [id, id])
	_sheet_cache[ck] = t
	return t


## con spreads each channel about its mean; sat then spreads each pixel's channels about its own grey (its colour)
static func _spread_contrast(img: Image, con: float, sat: float = 1.0) -> void:
	img.convert(Image.FORMAT_RGBA8)
	var d := img.get_data()
	var mean := [0.0, 0.0, 0.0]
	var npx := d.size() / 4
	for i in range(npx):
		for c in 3:
			mean[c] += d[i * 4 + c]
	for c in 3:
		mean[c] /= float(maxi(1, npx))
	for i in range(npx):
		var v := [0.0, 0.0, 0.0]
		for c in 3:
			var m: float = mean[c]
			v[c] = m + (float(d[i * 4 + c]) - m) * con
		var g: float = (v[0] + v[1] + v[2]) / 3.0
		for c in 3:
			d[i * 4 + c] = clampi(int(g + (float(v[c]) - g) * sat), 0, 255)
	img.set_data(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8, d)


static func clear_cache() -> void:
	_cache.clear()
