extends RefCounted
## Umapampa materials (settlements/umapampa/PLAN.md §3 & §7):
## Extends GuMaterials (carbonate drystone, ashlar, ichu thatch, painted lime, khipu friezes, water) and adds:
##   - Ancient Megalith materials (krator/kmegalith.gd, lunar_mode + cyan/amber/inlay)
##   - Highland-adapted Jimjamite fusion materials (zero clay brick): terracotta-red & fumarole-yellow limewash
##     over Guari drystone cores, white gypsum string-courses, dark cedar timber jali shutters, sheet-copper &
##     gilded-copper cupolas, striped Bright-Fair & Red-Pass awnings, charcoal Dasri goat-hair tents, Three-Wheels
##     ceremonial banners, and canonical Jamṭōkku block-seal lintel plaques (`sw_materials.gd`).

const GuMaterials := preload("res://guari/gu_materials.gd")
const SwMaterials := preload("res://skywatch/sw_materials.gd")
const KMegalith := preload("res://krator/kmegalith.gd")

var _sw: RefCounted = null
var mats: Dictionary = {}


func build(repo_root: String) -> Dictionary:
	var gm := GuMaterials.new()
	mats = gm.build(repo_root)
	KMegalith.build_materials(repo_root, mats)

	_sw = SwMaterials.new()
	_sw.set("_world_pbr_shader", SwMaterials._build_world_pbr_shader())
	mats["_sw"] = _sw

	var dir := repo_root + "/kits/guari/tex"
	var doc: Variant = KData.read_json(dir + "/pack.json")
	var fams: Dictionary = (doc as Dictionary).get("families", {}) if doc is Dictionary else {}
	var wp := func(fam: String, tint: Vector3, grey: bool, ns: float, macro: float) -> Material:
		var sc: Array = ((fams.get(fam, {}) as Dictionary).get("scale", [2.0, 2.0])) as Array
		return _sw.call("_make_world_pbr", dir, fams, fam, Vector2(float(sc[0]), float(sc[1])), tint, grey, 0.0, ns, macro)

	# Highland-adapted Jimjamite banded lime plaster (over thick Guari drystone cores; zero clay brick)
	mats["jj_lime_terracotta"] = wp.call("lime", Vector3(0.46, 0.14, 0.08), true, 0.72, 0.10)
	mats["jj_lime_sulfur"] = wp.call("lime", Vector3(0.64, 0.42, 0.10), true, 0.70, 0.10)
	mats["jj_lime_gypsum"] = wp.call("lime", Vector3(0.84, 0.80, 0.72), true, 0.65, 0.06)
	mats["jj_lime_turquoise"] = wp.call("lime", Vector3(0.11, 0.40, 0.38), true, 0.68, 0.08)
	mats["jj_jali_wood"] = wp.call("wood_carved", Vector3(0.32, 0.22, 0.16), false, 0.90, 0.06)

	# Sheet copper (weathered, patinated, gilded finials) and observatory sighting brass
	mats["jj_copper"] = SwMaterials._make_pbr_metal(Color(0.54, 0.25, 0.13), 0.84, 0.34)
	mats["jj_copper_patina"] = SwMaterials._make_pbr_metal(Color(0.20, 0.42, 0.36), 0.65, 0.44)
	mats["jj_copper_gilt"] = SwMaterials._make_pbr_metal(Color(0.76, 0.56, 0.18), 0.90, 0.24)
	mats["jj_brass"] = SwMaterials._make_pbr_metal(Color(0.62, 0.46, 0.18), 0.86, 0.28)

	# Recessed warm window apertures & fairground striped/goat-hair awnings
	mats["jj_window_lit"] = SwMaterials._build_lit_window_shader()
	mats["jj_awning_bright"] = SwMaterials._build_striped_awning_shader(Vector3(0.76, 0.48, 0.10), Vector3(0.12, 0.46, 0.44))
	mats["jj_awning_rust"] = SwMaterials._build_striped_awning_shader(Vector3(0.50, 0.12, 0.08), Vector3(0.74, 0.48, 0.14))
	var dasri_t := StandardMaterial3D.new()
	dasri_t.albedo_color = Color(0.11, 0.10, 0.09)
	dasri_t.roughness = 0.92
	dasri_t.cull_mode = BaseMaterial3D.CULL_DISABLED
	mats["jj_tent_dasri"] = dasri_t

	# Moon-Mirror Basin polished dark basalt & obsidian hearth trim
	var bas := StandardMaterial3D.new()
	bas.albedo_color = Color(0.08, 0.09, 0.11)
	bas.metallic = 0.08
	bas.roughness = 0.24
	mats["jj_basalt_mirror"] = bas

	# Jimjam Three-Wheels banner & amber Eighty-One brazier glow
	mats["jj_banner_wheels"] = _sw.call("_build_three_wheels_banner_mat")
	var ember := StandardMaterial3D.new()
	ember.albedo_color = Color(0.95, 0.45, 0.10)
	ember.emission_enabled = true
	ember.emission = Color(0.96, 0.42, 0.08)
	ember.emission_energy_multiplier = 2.4
	mats["jj_ember_glow"] = ember

	return mats


static func jamtokku_plaque(m: Dictionary, text: String, scheme := "oxblood") -> StandardMaterial3D:
	var sw_v: Variant = m.get("_sw")
	if sw_v != null:
		return sw_v.call("get_jamtokku_plaque_mat", text, scheme) as StandardMaterial3D
	return null
