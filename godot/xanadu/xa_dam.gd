extends RefCounted
## THEODIGA'S BROKEN DAM, PLACED (krator/xa_region_ground.gd "THEODIGA'S BROKEN DAM IN THE ĀLPH'S GORGE"): kits/ancients' theodiga
## page exported by openworld/xanadu-sphere/tools/theodiga-export.js (godot/data/theodiga-dam: the ruin, its canyon's faces and
## plateau sheets, its water: the lake at the Notch's sill, the overflow, the cascade, the plunge pool, the river) at 0.7 (DAM_S), a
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
	if not OS.get_cmdline_user_args().has("--dam-page-rock"):
		W.set_meta("dam_rock_removed", strip_rock(W))
	# KRATOR_DAM_PAGE=0: the ground's cut and the reservoir without the page's meshes (to judge the cut on its own)
	if OS.get_environment("KRATOR_DAM_PAGE") == "0":
		W.visible = false
	return W


## THE PAGE'S ROCK REMOVED (the owner, 2026-12-08: "there's still some transparency in the cliff walls ... what if we just deleted
## the cliff walls that came in the original model"): the page's canyon faces and its floor and plateau sheets share its rock map
## (the export's materials with map ROCK_MAP); their buckets are freed, and the ground's cut is the canyon (its floor at the foot,
## its walls, its plateau held at the rim over the dam's ends). The ruin, its concrete and bronze, and its water stay.
##   --dam-page-rock keeps them (the page's brown)
const ROCK_MAP := "tex:theodiga:png13"


## the buckets removed (their glb node names)
static func strip_rock(W: Node3D) -> Array:
	var J: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not (J is Dictionary):
		return []
	var rock := {}
	for m_v: Variant in ((J as Dictionary).get("materials", []) as Array):
		if str((m_v as Dictionary).get("map", "")) == ROCK_MAP:
			rock[str((m_v as Dictionary)["id"])] = true
	var names: Array = []
	for b_v: Variant in ((J as Dictionary).get("buckets", []) as Array):
		var bk: Dictionary = b_v
		if rock.has(str(bk.get("material", ""))):
			names.append(str((bk.get("glb", {}) as Dictionary).get("node", "")))
	var done: Array = []
	for mi_v: Variant in W.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		if names.has(str(mi.name)):
			done.append(str(mi.name))
			mi.get_parent().remove_child(mi)
			mi.queue_free()
	return done