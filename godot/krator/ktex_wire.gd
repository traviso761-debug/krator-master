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
