extends RefCounted
## Texture wiring helper (tests/texture_wiring_audit.gd; GODOT-LOOK-PLAN "zero untextured surfaces").
## Builds world-metre triplanar PBR materials (Skywatch's `_world_pbr_shader`, taken not copied) from ANY of the repo's
## texture packs (`<rel>/pack.json` families: map + normalMap + roughnessMap), so the towns' extra materials (tents, slag,
## salt, copper, gilt, basalt...) bind real albedo + normal + roughness textures instead of flat StandardMaterial3D colours.
##   KTexWire.world(repo_root, "settlements/jimjam/tex", "domeGold", Vector3(1.04, 0.92, 0.62), false, {"metal": 0.88})
## opts: tile (Vector2 m, default the family's pack scale), metal (float, default the family's), normal (0.9),
##       macro (0.08), rough_lift (default the family's roughLift), double (bool: cull_disabled for single-sheet cloth),
##       name (resource_name; default the family)
## Returns null when the pack or family is missing (callers keep their old material, and the audit reports it).

const SwMaterials := preload("res://skywatch/sw_materials.gd")

static var _packs := {}
static var _tex_cache := {}
static var _sh_back: Shader = null
static var _sh_double: Shader = null


static func enabled() -> bool:
	return OS.get_environment("KRATOR_TEXWIRE") != "0"


static func shader(double_sided := false) -> Shader:
	if _sh_back == null:
		_sh_back = SwMaterials._build_world_pbr_shader()
		_sh_double = Shader.new()
		_sh_double.code = _sh_back.code.replace("render_mode cull_back,", "render_mode cull_disabled,")
	return _sh_double if double_sided else _sh_back


static func pack(repo_root: String, rel: String) -> Dictionary:
	var dir := repo_root + "/" + rel
	if _packs.has(dir):
		return _packs[dir]
	var fams: Dictionary = {}
	var doc: Variant = KData.read_json(dir + "/pack.json")
	if doc is Dictionary and (doc as Dictionary).get("families") is Dictionary:
		fams = (doc as Dictionary)["families"]
	var p := {"dir": dir, "fams": fams}
	_packs[dir] = p
	return p


static func has_family(repo_root: String, rel: String, fam: String) -> bool:
	var p := pack(repo_root, rel)
	return (p["fams"] as Dictionary).has(fam)


static func world(repo_root: String, rel: String, fam: String, tint: Vector3, greyscale: bool, opts := {}) -> Material:
	var p := pack(repo_root, rel)
	var fams: Dictionary = p["fams"]
	var dir: String = p["dir"]
	if not fams.has(fam):
		push_warning("KTexWire: no family '%s' in %s" % [fam, rel])
		return null
	var fe: Dictionary = fams[fam]
	var files: Dictionary = fe.get("files", {}) if fe.get("files") is Dictionary else {}
	var map_f := str(files.get("map", ""))
	if map_f == "" or not FileAccess.file_exists(dir + "/" + map_f):
		push_warning("KTexWire: family '%s' in %s has no albedo map" % [fam, rel])
		return null
	var sm := ShaderMaterial.new()
	sm.shader = shader(bool(opts.get("double", false)))
	sm.resource_name = str(opts.get("name", fam))
	sm.set_shader_parameter("albedo_tex", KratorKmat._tex(dir + "/" + map_f, _tex_cache))
	sm.set_shader_parameter("has_albedo", true)
	var nrm_f := str(files.get("normalMap", ""))
	if nrm_f != "" and FileAccess.file_exists(dir + "/" + nrm_f):
		sm.set_shader_parameter("normal_tex", KratorKmat._tex(dir + "/" + nrm_f, _tex_cache, "normal"))
		sm.set_shader_parameter("has_normal", true)
		sm.set_shader_parameter("normal_scale", float(opts.get("normal", 0.9)))
	var rgh_f := str(files.get("roughnessMap", ""))
	if rgh_f != "" and FileAccess.file_exists(dir + "/" + rgh_f):
		sm.set_shader_parameter("rough_tex", KratorKmat._tex(dir + "/" + rgh_f, _tex_cache, "data"))
		sm.set_shader_parameter("has_rough", true)
	var tint_d: Dictionary = fe.get("tint", {}) if fe.get("tint") is Dictionary else {}
	var sc: Array = fe.get("scale", [2.0, 2.0]) if fe.get("scale") is Array else [2.0, 2.0]
	var tile: Vector2 = opts.get("tile", Vector2(float(sc[0]), float(sc[1] if sc.size() > 1 else sc[0])))
	sm.set_shader_parameter("greyscale_tint", greyscale)
	sm.set_shader_parameter("source_mean", float(tint_d.get("sourceMean", 0.5)))
	sm.set_shader_parameter("tile_m", tile)
	sm.set_shader_parameter("colour", tint)
	sm.set_shader_parameter("metal", float(opts.get("metal", float(fe.get("metal", 0.0)))))
	sm.set_shader_parameter("specular_k", float(opts.get("specular", float(fe.get("specular", 0.45)))))
	sm.set_shader_parameter("roughness_lift", float(opts.get("rough_lift", float(fe.get("roughLift", 0.08)))))
	sm.set_shader_parameter("macro_var", float(opts.get("macro", 0.08)))
	return sm


## put() for a material-library set (core/materials/library/<set_id>/: albedo, normal, roughness) with no build's pack
static func put_library(mats: Dictionary, key: String, repo_root: String, set_id: String, tint: Vector3, opts := {}) -> void:
	var rel := "core/materials/library/" + set_id
	_packs[repo_root + "/" + rel] = {"dir": repo_root + "/" + rel, "fams": {set_id: {"files": {"map": "albedo.jpg",
		"normalMap": "normal.jpg", "roughnessMap": "roughness.png"}}}}
	put(mats, key, repo_root, rel, set_id, tint, false, opts)


static var _means := {}


## A flat StandardMaterial3D given a library set's surface, its own colour kept: the set's albedo is divided by its mean, so what
## it adds is grain, not a hue; laid triplanar in the mesh's own metres (a piece that moves carries its grain with it).
## Colour, metal and every other setting stay the caller's; the set's roughness map swings about the caller's roughness.
## Returns m, untouched when the set is missing (reported) or KRATOR_TEXWIRE=0
static func dress(m: StandardMaterial3D, set_id: String, tile := 1.0) -> StandardMaterial3D:
	if not enabled():
		return m
	var dir := ProjectSettings.globalize_path("res://").path_join("../core/materials/library/" + set_id).simplify_path()
	if not _means.has(set_id):
		var img: Image = null
		var rgh: Image = null
		if FileAccess.file_exists(dir + "/albedo.jpg") and FileAccess.file_exists(dir + "/roughness.png"):
			img = _image(dir + "/albedo.jpg")
			rgh = _image(dir + "/roughness.png")
		_means[set_id] = [_mean(img, true), _mean(rgh, false)] if img != null and rgh != null else []
	var mean: Array = _means[set_id]
	if mean.is_empty():
		push_warning("KTexWire: no library set '%s'" % set_id)
		return m
	var mc: Color = mean[0]
	var lin := m.albedo_color.srgb_to_linear()
	var k := Color(minf(lin.r / maxf(mc.r, 0.01), 4.0), minf(lin.g / maxf(mc.g, 0.01), 4.0), minf(lin.b / maxf(mc.b, 0.01), 4.0)).linear_to_srgb()
	k.a = m.albedo_color.a
	m.albedo_color = k
	m.albedo_texture = KratorKmat._tex(dir + "/albedo.jpg", _tex_cache)
	m.normal_enabled = true
	m.normal_texture = KratorKmat._tex(dir + ("/normal.jpg" if FileAccess.file_exists(dir + "/normal.jpg") else "/normal.png"), _tex_cache, "normal")
	m.normal_scale = 0.8
	m.roughness_texture = KratorKmat._tex(dir + "/roughness.png", _tex_cache, "data")
	m.roughness_texture_channel = BaseMaterial3D.TEXTURE_CHANNEL_RED
	m.roughness = clampf(m.roughness / maxf((mean[1] as Color).r, 0.05), 0.0, 1.0)
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE / maxf(tile, 0.05)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m


# the file behind a path, an LFS pointer followed to its object (which has no extension: read by its content)
static func _image(p: String) -> Image:
	var b := FileAccess.get_file_as_bytes(KratorCook.resolve_lfs_path(p))
	var im := Image.new()
	var err := im.load_png_from_buffer(b) if b.size() > 4 and b[0] == 0x89 else im.load_jpg_from_buffer(b)
	return im if err == OK else null


static func _mean(src: Image, srgb: bool) -> Color:
	var im := src.duplicate() as Image
	im.convert(Image.FORMAT_RGB8)
	im.generate_mipmaps()
	im.resize(32, 32, Image.INTERPOLATE_TRILINEAR)
	var s := Vector3.ZERO
	for y in 32:
		for x in 32:
			var c := im.get_pixel(x, y)
			if srgb:
				c = c.srgb_to_linear()
			s += Vector3(c.r, c.g, c.b)
	s /= 1024.0
	return Color(s.x, s.y, s.z)


## world() into mats[key] only when it builds (the old material stays as the fallback otherwise).
## KRATOR_TEXWIRE=0 skips the wiring (A/B "before" screenshots and audits)
static func put(mats: Dictionary, key: String, repo_root: String, rel: String, fam: String, tint: Vector3, greyscale: bool, opts := {}) -> void:
	if not enabled():
		return
	var o := opts.duplicate()
	if not o.has("name"):
		o["name"] = key
	var m := world(repo_root, rel, fam, tint, greyscale, o)
	if m != null:
		mats[key] = m
