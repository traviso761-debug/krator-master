extends RefCounted
## Native Kimr architectural PBR material builder (`godot/kimr/km_materials.gd`).
## Loads textures directly from `core/materials/library/<family>/` via `SwMaterials._build_world_pbr_shader()`
## (world-metre triplanar PBR, zero UV stretch, linear AgX colours).

const SwMaterials := preload("res://skywatch/sw_materials.gd")

const SPECS := {
	"adobe": {"fam": "earth.adobe", "tile": 2.0, "tint": Vector3(0.62, 0.44, 0.28), "grey": true, "ns": 1.0, "macro": 0.12, "metal": 0.0},
	"adobe_pale": {"fam": "earth.adobe.pale", "tile": 2.0, "tint": Vector3(0.74, 0.62, 0.48), "grey": true, "ns": 0.95, "macro": 0.11, "metal": 0.0},
	"kaolin": {"fam": "plaster.white_stucco_02", "tile": 2.2, "tint": Vector3(0.86, 0.84, 0.78), "grey": false, "ns": 0.85, "macro": 0.07, "metal": 0.0},
	"basalt_rock": {"fam": "rock.basalt.flowbanded", "tile": 3.0, "tint": Vector3(0.36, 0.34, 0.33), "grey": false, "ns": 1.15, "macro": 0.14, "metal": 0.0},
	"stone_course": {"fam": "rock.old_stone_wall", "tile": 2.4, "tint": Vector3(0.56, 0.50, 0.43), "grey": false, "ns": 1.10, "macro": 0.12, "metal": 0.0},
	"dung_wall": {"fam": "earth.dung.stack", "tile": 1.8, "tint": Vector3(0.42, 0.34, 0.24), "grey": false, "ns": 1.0, "macro": 0.10, "metal": 0.0},
	"timber": {"fam": "wood.beam", "tile": 1.6, "tint": Vector3(0.38, 0.26, 0.16), "grey": false, "ns": 0.95, "macro": 0.08, "metal": 0.0},
	"bone_ivory": {"fam": "bone.ivory", "tile": 1.4, "tint": Vector3(0.84, 0.78, 0.66), "grey": false, "ns": 0.85, "macro": 0.06, "metal": 0.0},
	"bone_horn": {"fam": "bone.horn", "tile": 1.2, "tint": Vector3(0.24, 0.20, 0.16), "grey": false, "ns": 0.90, "macro": 0.05, "metal": 0.0},
	"hide_screen": {"fam": "hide.pachyderm", "tile": 1.6, "tint": Vector3(0.46, 0.32, 0.20), "grey": false, "ns": 0.95, "macro": 0.08, "metal": 0.0},
	"shell_dome": {"fam": "shell.glyptodont", "tile": 1.5, "tint": Vector3(0.58, 0.50, 0.40), "grey": false, "ns": 1.05, "macro": 0.08, "metal": 0.0},
	"earth_floor": {"fam": "earth.floor.packed", "tile": 2.0, "tint": Vector3(0.50, 0.40, 0.30), "grey": false, "ns": 0.95, "macro": 0.10, "metal": 0.0},
}

var mats: Dictionary = {}
var _tex_cache: Dictionary = {}
var _shader: Shader = null


func _make_library_world_pbr(repo_root: String, spec: Dictionary) -> Material:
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
	sm.set_shader_parameter("specular_k", 0.42)
	sm.set_shader_parameter("roughness_lift", 0.06)
	sm.set_shader_parameter("normal_scale", float(spec.get("ns", 1.0)))
	sm.set_shader_parameter("macro_var", float(spec.get("macro", 0.08)))

	var fam := str(spec.get("fam", ""))
	if repo_root != "" and fam != "":
		var fdir := repo_root + "/core/materials/library/" + fam
		var meta_p := fdir + "/meta.json"
		if FileAccess.file_exists(meta_p):
			var doc: Variant = KData.read_json(meta_p)
			if doc is Dictionary:
				var maps: Dictionary = (doc as Dictionary).get("maps", {}) as Dictionary
				var alb_p := fdir + "/" + str(maps.get("map", ""))
				var nrm_p := fdir + "/" + str(maps.get("normalMap", ""))
				var rgh_p := fdir + "/" + str(maps.get("roughnessMap", ""))
				if str(maps.get("map", "")) != "" and FileAccess.file_exists(alb_p):
					var ta := KratorKmat._tex(alb_p, _tex_cache)
					if ta != null:
						sm.set_shader_parameter("albedo_tex", ta)
						sm.set_shader_parameter("has_albedo", true)
				if str(maps.get("normalMap", "")) != "" and FileAccess.file_exists(nrm_p):
					var tn := KratorKmat._tex(nrm_p, _tex_cache)
					if tn != null:
						sm.set_shader_parameter("normal_tex", tn)
						sm.set_shader_parameter("has_normal", true)
				if str(maps.get("roughnessMap", "")) != "" and FileAccess.file_exists(rgh_p):
					var tr := KratorKmat._tex(rgh_p, _tex_cache)
					if tr != null:
						sm.set_shader_parameter("rough_tex", tr)
						sm.set_shader_parameter("has_rough", true)
	return sm


func build(repo_root: String = "") -> Dictionary:
	mats.clear()
	for k: String in SPECS.keys():
		mats[k] = _make_library_world_pbr(repo_root, SPECS[k] as Dictionary)

	var ember := StandardMaterial3D.new()
	ember.albedo_color = Color(0.88, 0.34, 0.08)
	ember.roughness = 0.85
	ember.emission_enabled = true
	ember.emission = Color(0.95, 0.40, 0.08)
	ember.emission_energy_multiplier = 2.6
	mats["hearth_ember"] = ember
	return mats


static func build_all(repo_root: String = "") -> Dictionary:
	var m := new()
	return m.build(repo_root)
