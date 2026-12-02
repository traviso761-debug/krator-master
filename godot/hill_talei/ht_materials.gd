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

var sw: RefCounted = null
var mats := {}

const PAINT := {"timber_red": Vector3(0.36, 0.085, 0.035), "timber_black": Vector3(0.04, 0.035, 0.03), "timber_cream": Vector3(0.62, 0.52, 0.36)}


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
	var water := ShaderMaterial.new()
	water.shader = load("res://shaders/water_still.gdshader")
	water.set_shader_parameter("colour", Vector3(0.025, 0.07, 0.075))
	mats["water"] = water
	return mats
