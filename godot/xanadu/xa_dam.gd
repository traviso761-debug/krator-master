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
	if not OS.get_cmdline_user_args().has("--dam-page-rock"):
		W.set_meta("dam_ground_dressed", dress_ground(region, W))
	# KRATOR_DAM_PAGE=0: the ground's cut and the reservoir without the page's meshes (to judge the cut on its own)
	if OS.get_environment("KRATOR_DAM_PAGE") == "0":
		W.visible = false
	return W


## THE PAGE'S ROCK DRAWN AS THE GROUND (the owner, 2026-12-08: "make theodiga cliff walls and 'ground' take the color of underlying
## surface so that brown color doesn't stick out so much"). The page's canyon faces and plateau sheets share its rock map (the
## export's materials with map ROCK_MAP); their meshes are drawn with the ground's own material (the region's mat_ground) and
## given the ground's vertex channels where they stand (the climate, wet, the lithology's rock colour, the bed: what a chunk's
## vertex carries, eh_region_ground _chunk_arrays), so the faces shade as the ground's cliffs and the sheets as its slopes,
## in the same rock and grass. The ruin, its concrete and bronze keep the page's materials.
##   --dam-page-rock keeps the page's brown (the before)
const ROCK_MAP := "tex:theodiga:png13"
const DRESS_CELL := 8.0               # the channels read once per 8 m cell (the chunks' finest is 4 m; the climate's 32 m)


## the buckets dressed (their glb node names)
static func dress_ground(region: RefCounted, W: Node3D) -> Array:
	var J: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	var mat_g: Variant = region.get("mat_ground")
	if not (J is Dictionary) or mat_g == null:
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
	# the scene frame of a mesh's vertices: the ground's root and the ruin stand under the same anchor
	var to_scene: Transform3D = W.transform
	var groot: Variant = region.get("root")
	if groot is Node3D and (groot as Node3D).is_inside_tree() and W.is_inside_tree():
		to_scene = (groot as Node3D).global_transform.affine_inverse() * W.global_transform
	var cache := {}
	var done: Array = []
	for mi_v: Variant in W.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		if not names.has(str(mi.name)) or mi.mesh == null:
			continue
		var in_w := Transform3D()
		var nd: Node = mi
		while nd != W and nd is Node3D:
			in_w = (nd as Node3D).transform * in_w
			nd = nd.get_parent()
		var xf: Transform3D = to_scene * in_w
		var out := ArrayMesh.new()
		for si in range(mi.mesh.get_surface_count()):
			var arr: Array = mi.mesh.surface_get_arrays(si)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var NR: PackedVector3Array = arr[Mesh.ARRAY_NORMAL] if arr[Mesh.ARRAY_NORMAL] != null else PackedVector3Array()
			var nv := V.size()
			var C := PackedColorArray()
			var UV := PackedVector2Array()
			var UV2 := PackedVector2Array()
			var LC := PackedByteArray()
			var BD := PackedFloat32Array()
			C.resize(nv)
			UV.resize(nv)
			UV2.resize(nv)
			LC.resize(nv * 4)
			BD.resize(nv * 4)
			for k in range(nv):
				var p := xf * V[k]
				var ny := (xf.basis * NR[k]).normalized().y if NR.size() == nv else 1.0
				var key := Vector2i(int(floor(p.x / DRESS_CELL)), int(floor(p.z / DRESS_CELL)))
				var ch: Array = cache.get(key, [])
				if ch.is_empty():
					var cx := (key.x + 0.5) * DRESS_CELL
					var cz := (key.y + 0.5) * DRESS_CELL
					var cl: Vector3 = region.call("clim_at", cx, cz)
					ch = [cl, float(region.call("wet_at", cx, cz)), region.call("rock_colour_at", cx, cz, cl), region.call("bed_at", cx, cz)]
					cache[key] = ch
				var cl2: Vector3 = ch[0]
				var rc: Color = ch[2]
				var bd: Vector2 = ch[3]
				C[k] = Color(float(ch[1]), clampf((ny - 0.95) / 0.045, 0.0, 1.0), 0.0, 1.0)
				UV[k] = Vector2(cl2.x / 4080.0, (cl2.y + 40.0) / 63.75)
				UV2[k] = Vector2(cl2.z, 0.0)
				LC[k * 4] = int(clampf(rc.r, 0.0, 1.0) * 255.0)
				LC[k * 4 + 1] = int(clampf(rc.g, 0.0, 1.0) * 255.0)
				LC[k * 4 + 2] = int(clampf(rc.b, 0.0, 1.0) * 255.0)
				LC[k * 4 + 3] = 255
				BD[k * 4] = bd.x
				BD[k * 4 + 1] = bd.y
				BD[k * 4 + 3] = 1.0
			arr[Mesh.ARRAY_COLOR] = C
			arr[Mesh.ARRAY_TEX_UV] = UV
			arr[Mesh.ARRAY_TEX_UV2] = UV2
			arr[Mesh.ARRAY_CUSTOM0] = LC
			arr[Mesh.ARRAY_CUSTOM1] = BD
			arr[Mesh.ARRAY_TANGENT] = null
			var fl := (Mesh.ARRAY_CUSTOM_RGBA8_UNORM << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
			out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr, [], {}, fl)
		mi.mesh = out
		mi.material_override = mat_g
		done.append(str(mi.name))
	return done

