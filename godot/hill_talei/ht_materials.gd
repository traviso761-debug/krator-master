extends RefCounted
## The Hill Talei's materials (kits/hill-talei/PLAN.md section 4; biomes/ehighlands/PLAN-PLATEAU.md G2): the kit's library pack
## (kits/hill-talei/tex: python3 tools/textures/pack.py kits/hill-talei) as world-metre triplanar PBR on Skywatch's shader
## (skywatch/sw_materials.gd: taken, not copied).
##   drystone   the baserri's walls; slab the stone-slab roofs and the txabola's corbelled courses; cyclopean the towers
##   tombrock   the painted cliffs' bedded sandstone; ashlar the carved doorways, the lintels, the altar and the podium
##   timber_*   the sanctuary's painted wood (a grey detail map coloured): terracotta red, black, cream. They have no clay:
##              what the Etruscans did in terracotta they paint on timber and stone
##   beam       the plain wood (the water wheel, the lintels' backing, the floors); thatch the lesser roofs; flags the squares
## Colours are linear (godot/CLAUDE.md rule 4: AgX).

const SwMaterials := preload("res://skywatch/sw_materials.gd")
const HtPatterns := preload("res://hill_talei/ht_patterns.gd")
const KMegalith := preload("res://krator/kmegalith.gd")
const PAINTED_STONE_SHADER := preload("res://hill_talei/ht_painted_stone.gdshader")

var sw: RefCounted = null
var mats := {}

const PAINT := {"timber_red": Vector3(0.36, 0.085, 0.035), "timber_black": Vector3(0.04, 0.035, 0.03), "timber_cream": Vector3(0.62, 0.52, 0.36)}
const STONE_PAINTS := {
	"drystone_teal": [Vector3(0.02, 0.34, 0.31), Vector3(0.85, 0.82, 0.76), Color(0.03, 0.36, 0.33), Color(0.85, 0.82, 0.76), Vector3(0.028, 0.033, 0.040), Color(0.035, 0.040, 0.048), Vector3(0.68, 0.38, 0.045)],
	"drystone_red": [Vector3(0.50, 0.055, 0.025), Vector3(0.86, 0.83, 0.77), Color(0.54, 0.065, 0.030), Color(0.86, 0.83, 0.77), Vector3(0.036, 0.028, 0.026), Color(0.045, 0.035, 0.032), Vector3(0.025, 0.36, 0.33)],
	"drystone_ochre": [Vector3(0.58, 0.28, 0.03), Vector3(0.85, 0.82, 0.75), Color(0.62, 0.31, 0.038), Color(0.85, 0.82, 0.75), Vector3(0.046, 0.030, 0.020), Color(0.055, 0.036, 0.025), Vector3(0.48, 0.06, 0.028)],
	"drystone_cream": [Vector3(0.04, 0.14, 0.28), Vector3(0.88, 0.86, 0.81), Color(0.055, 0.17, 0.32), Color(0.88, 0.86, 0.81), Vector3(0.026, 0.028, 0.034), Color(0.032, 0.034, 0.042), Vector3(0.66, 0.36, 0.04)],
}


func build(repo_root: String) -> Dictionary:
	sw = SwMaterials.new()
	sw.set("_world_pbr_shader", SwMaterials._build_world_pbr_shader())
	sw.set("_uv_pbr_shader", SwMaterials._build_uv_pbr_shader())
	var dir := repo_root + "/kits/hill-talei/tex"
	var doc: Variant = KData.read_json(dir + "/pack.json")
	var fams: Dictionary = (doc as Dictionary).get("families", {}) if doc is Dictionary else {}
	var wp := func(fam: String, tint: Vector3, grey: bool, ns: float, macro: float) -> Material:
		var sc: Array = ((fams.get(fam, {}) as Dictionary).get("scale", [2.0, 2.0])) as Array
		return sw.call("_make_world_pbr", dir, fams, fam, Vector2(float(sc[0]), float(sc[1])), tint, grey, 0.0, ns, macro)
	for k: String in PAINT.keys():
		mats[k] = wp.call("timber", PAINT[k], true, 0.8, 0.06)
	mats["drystone"] = wp.call("drystone", Vector3(0.90, 0.88, 0.86), false, 1.0, 0.10)
	mats["slab"] = wp.call("slab", Vector3(0.92, 0.90, 0.88), false, 1.0, 0.10)
	mats["cyclopean"] = wp.call("cyclopean", Vector3(1.05, 1.0, 0.94), false, 1.0, 0.12)
	mats["tombrock"] = wp.call("tombrock", Vector3(0.95, 0.90, 0.86), false, 1.0, 0.08)
	mats["ashlar"] = wp.call("ashlar", Vector3(0.86, 0.76, 0.64), false, 0.9, 0.08)
	mats["beam"] = wp.call("beam", Vector3(0.78, 0.70, 0.62), false, 0.8, 0.06)
	mats["thatch"] = wp.call("thatch", Vector3(0.86, 0.78, 0.62), false, 1.0, 0.12)
	mats["flags"] = wp.call("flags", Vector3(0.88, 0.84, 0.80), false, 0.9, 0.08)
	_add_painted_stone(dir, fams)
	KMegalith.build_materials(repo_root, mats)
	var water := ShaderMaterial.new()
	water.shader = load("res://shaders/water_still.gdshader")
	water.set_shader_parameter("colour", Vector3(0.025, 0.07, 0.075))
	mats["water"] = water
	return mats


func _add_painted_stone(dir: String, fams: Dictionary) -> void:
	var fe: Dictionary = fams.get("drystone", {}) as Dictionary
	var files: Dictionary = fe.get("files", {}) as Dictionary
	var alb_p: String = dir + "/" + str(files.get("map", ""))
	var nrm_p: String = dir + "/" + str(files.get("normalMap", ""))
	var rgh_p: String = dir + "/" + str(files.get("roughnessMap", ""))
	var alb: Texture2D = KratorKmat._tex(alb_p, sw.tex_cache) if FileAccess.file_exists(alb_p) else null
	var nrm: Texture2D = KratorKmat._tex(nrm_p, sw.tex_cache) if FileAccess.file_exists(nrm_p) else null
	var rgh: Texture2D = KratorKmat._tex(rgh_p, sw.tex_cache) if FileAccess.file_exists(rgh_p) else null
	var murals := HtPatterns.mural_array_tex(8)
	var heroes := HtPatterns.hero_medallion_array_tex(4)
	for k: String in STONE_PAINTS.keys():
		var spec: Array = STONE_PAINTS[k]
		var sm := ShaderMaterial.new()
		sm.shader = PAINTED_STONE_SHADER
		if alb != null:
			sm.set_shader_parameter("albedo_tex", alb)
		if nrm != null:
			sm.set_shader_parameter("normal_tex", nrm)
		if rgh != null:
			sm.set_shader_parameter("rough_tex", rgh)
		sm.set_shader_parameter("mural_array", murals)
		sm.set_shader_parameter("mural_layers", 8.0)
		sm.set_shader_parameter("hero_array", heroes)
		sm.set_shader_parameter("hero_layers", 4.0)
		sm.set_shader_parameter("paint_col", spec[0])
		sm.set_shader_parameter("wash_col", spec[1])
		sm.set_shader_parameter("accent_col", spec[4])
		sm.set_shader_parameter("third_col", spec[6])
		mats[k] = sm

		var fk := k.replace("drystone_", "frieze_")
		var fm := StandardMaterial3D.new()
		var tc: Vector3 = spec[6]
		fm.albedo_texture = HtPatterns.frieze_band_tex(spec[2], spec[3], spec[5], Color(tc.x, tc.y, tc.z))
		fm.roughness = 0.85
		fm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		mats[fk] = fm
