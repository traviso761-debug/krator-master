extends RefCounted
## Ruinsgate's works (settlements/ruinsgate/PLAN.md sections 2 and 4), records in (ground.json, ruinsgate-laid.json), nodes out:
##   THE RAIN LAKE  the blown pit flooded wall to wall (ground.json lake): one still-water plane (water_still.gdshader), its
##                  banks the pit's four cliffs
##   THE CISTERNS   the water board's covered tanks at the foot of each terraced catchment shelf above the cut: a masonry
##                  tank of reused Ancient blocks, its flagstone lid on a 0.25 m coping, a drawing hatch; each one box
##                  collider
##   THE OVERLOOK   the ley-line megalith mg_ruinsgate_overlook (KMegalith, from its record: ruined labyrinth cubes, amber)
const STILL_SHADER := preload("res://shaders/water_still.gdshader")
const KMegalith := preload("res://krator/kmegalith.gd")
const EsperTown := preload("res://esper/es_town.gd")

var stats := {"lake": 0, "cisterns": 0, "cistern_m3": 0.0, "megalith": 0, "colliders": 0}
var lake: MeshInstance3D = null
var body: StaticBody3D = null
var _mega_mats := {}


func build(town: RefCounted, ground: RefCounted, root: Node3D, water_root: Node3D) -> void:
	var meta: Dictionary = ground.get("meta")
	var laid: Dictionary = town.get("laid")
	body = StaticBody3D.new()
	body.name = "WorksCollision"
	root.add_child(body)
	var L: Dictionary = meta.get("lake", {})
	if not L.is_empty():
		var pm := PlaneMesh.new()
		var s := float(L["half"]) * 2.0 - 0.4
		pm.size = Vector2(s, s)
		var wm := ShaderMaterial.new()
		wm.shader = STILL_SHADER
		pm.material = wm
		lake = town.call("_mi", water_root, "RainLake", pm, false)
		lake.position = Vector3(0.0, float(L["y"]), 0.0)
		stats["lake"] = 1
	var block: Material = town.call("lib_mat", "concrete.ancient", 2.4)
	var lid: Material = town.call("lib_mat", "paving.flagstone", 2.4)
	var mb_b = EsperTown.MeshBuild.new()
	var mb_l = EsperTown.MeshBuild.new()
	for c_v: Variant in (laid.get("cisterns", []) as Array):
		var c: Dictionary = c_v
		var w := float(c["w"])
		var d := float(c["d"])
		var h := float(c["h"])
		var x := float(c["x"])
		var z := float(c["z"])
		var y := float(ground.call("height_at", x, z))
		for u: float in [-0.5, 0.5]:
			for v: float in [-0.5, 0.5]:
				y = minf(y, float(ground.call("height_at", x + u * w, z + v * d)))
		y -= 0.4   # its footing let into the shelf
		mb_b.box(Vector3(x, y + h * 0.5, z), Vector3(w * 0.5, h * 0.5, d * 0.5), Basis())
		mb_l.box(Vector3(x, y + h + 0.125, z), Vector3(w * 0.5 + 0.25, 0.125, d * 0.5 + 0.25), Basis())
		mb_l.box(Vector3(x - w * 0.3, y + h + 0.4, z), Vector3(0.6, 0.15, 0.6), Basis())   # the drawing hatch's cover
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = Vector3(w + 0.5, h + 0.25, d + 0.5)
		cs.shape = bs
		cs.position = Vector3(x, y + (h + 0.25) * 0.5, z)
		body.add_child(cs)
		stats["colliders"] += 1
		stats["cisterns"] += 1
		stats["cistern_m3"] = float(stats["cistern_m3"]) + float(c.get("litres", 0.0)) / 1000.0
	town.call("_mi", root, "CisternBlocks", mb_b.mesh(block))
	town.call("_mi", root, "CisternLids", mb_l.mesh(lid))
	var mg: Dictionary = laid.get("megalith", {})
	if not mg.is_empty():
		KMegalith.build_materials(str(town.get("repo_root")), _mega_mats)
		var gcb := func(x: float, z: float) -> float: return float(ground.call("height_at", x, z))
		var n := KMegalith.build(mg, _mega_mats, root, gcb)
		if n != null:
			n.name = "Overlook"
			stats["megalith"] = 1
