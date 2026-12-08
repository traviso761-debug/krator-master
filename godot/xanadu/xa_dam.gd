extends RefCounted
## THEODIGA'S BROKEN DAM, PLACED (krator/xa_region_ground.gd "THEODIGA'S BROKEN DAM IN THE ĀLPH'S GORGE"): kits/ancients' theodiga
## page exported by openworld/xanadu-sphere/tools/theodiga-export.js (godot/data/theodiga-dam: the ruin, its canyon's faces and
## plateau sheets, its water: the lake at the Notch's sill, the overflow, the cascade, the plunge pool, the river) at half scale, a
## stand-in for massing and staging until the Theodiga session's model lands. The export's meshes stand about the ruin's foot, the
## page's +z down its canyon: placed at the axis on the foot, turned so +z runs down the Ālph, scaled DAM_S. The ground is cut to
## take it (set_dam) and the reservoir upstream of the page's canyon is a laguna at Lake Erehwon's level (add_laguna).
##   xanadu_open.gd --drawn places it; --no-dam leaves it out
const XaRegion := preload("res://krator/xa_region_ground.gd")
const PATH := "res://data/theodiga-dam/world.json"
## the axis on the sphere (scale-model edit 52's: px 912.54, 1540.54, drawn), Lake Erehwon's level, and the page's lake this far
## over the reservoir's laguna (the two planes meet at the page's canyon's upstream end: the page's on top, never co-planar)
const AXIS_SPHERE := Vector2(-231127.0, -63303.0)
const LAKE := -520.01
const PAGE_OVER := 0.2
## the reservoir's box (scene frame): the Ālph's arm from Lake Erehwon's last rows (x 4672 at z -1744..-1672) to the page's canyon,
## its +z edge short of the floor below the dam (w > 0 starts at z 826 for |u| <= DAM_UI)
const RESERVOIR := [4700.0, -1800.0, 7150.0, 800.0]


## the axis, the river's way there (from the drawn Ālph, xd.river.0) and the foot; {} when the river is not in the bake
static func site(region: RefCounted) -> Dictionary:
	var c: Vector2 = region.call("sphere_to_scene", AXIS_SPHERE.x, AXIS_SPHERE.y)
	var best := INF
	var way := Vector2.ZERO
	for r_v: Variant in ((region.get("idx") as Dictionary).get("rivers", []) as Array):
		var r: Dictionary = r_v
		if str(r.get("id", "")) != "xd.river.0":
			continue
		var P: Array = r["pts"]
		for k in range(P.size()):
			var q: Vector2 = region.call("sphere_to_scene", float((P[k] as Array)[0]), float((P[k] as Array)[1]))
			var dd := q.distance_to(c)
			if dd < best:
				best = dd
				var a: Array = P[maxi(k - 3, 0)]
				var b: Array = P[mini(k + 3, P.size() - 1)]
				way = Vector2(float(b[0]) - float(a[0]), float(b[1]) - float(a[1])).normalized()
	if best > 300.0 or way == Vector2.ZERO:
		return {}
	return {"c": c, "way": way, "foot": LAKE + PAGE_OVER - XaRegion.DAM_SILL, "river_off": best}


## the cut, the reservoir and the ruin under `parent` (the scene's anchor); the ruin's node, or null
static func place(region: RefCounted, parent: Node3D) -> Node3D:
	var s := site(region)
	if s.is_empty():
		push_warning("xa_dam: the Ālph (xd.river.0) is not near the axis in this bake")
		return null
	var D: Dictionary = region.call("set_dam", s["c"], s["way"], float(s["foot"]))
	region.call("add_laguna", "xd.theodiga.reservoir", LAKE, RESERVOIR)
	if not FileAccess.file_exists(PATH):
		push_warning("xa_dam: no export at %s (openworld/xanadu-sphere/tools/theodiga-export.js)" % PATH)
		return null
	var cell_was: Variant = KratorBiome.cell
	var W: Node3D = KratorWorld.build(PATH)
	KratorBiome.cell = cell_was           # the import sets the page's LOD cell globally: the sphere keeps its own
	W.name = "TheodigaDam"
	var c: Vector2 = s["c"]
	W.position = Vector3(c.x, float(s["foot"]), c.y)
	W.rotation = Vector3(0.0, float(D["yaw"]), 0.0)
	W.scale = Vector3.ONE * XaRegion.DAM_S
	parent.add_child(W)
	W.set_meta("dam_site", s)
	return W

