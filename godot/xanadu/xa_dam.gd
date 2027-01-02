extends RefCounted
## THEODIGA'S BROKEN DAM, PLACED (krator/xa_region_ground.gd "THEODIGA'S BROKEN DAM IN THE ĀLPH'S GORGE"): kits/ancients' theodiga
## page exported by openworld/xanadu-sphere/tools/theodiga-export.js (godot/data/theodiga/dam: theodiga-today with ?thworld=1, the
## ruin, its canyon's faces and plateau sheets, its water: the lake at the Notch's sill, the overflow, the cascade, the plunge pool,
## the river) at 0.7 (DAM_S), the clergy's levels beside it (xa_theodiga.gd). The export's meshes stand about the ruin's foot, the
## page's +z down its canyon: placed at the axis on the foot, turned so +z runs down the Ālph, scaled DAM_S. The ground is cut to
## take it (set_dam) and the reservoir upstream of the page's canyon is Lake Theodiga, a laguna at its own level 10 m under
## Lake Erehwon's (add_laguna; its bowl and the basin between the two lakes: krator/xa_region_ground.gd THE THEODIGA LAKES).
##   xanadu_open.gd --drawn places it; --no-dam leaves it out
const XaRegion := preload("res://krator/xa_region_ground.gd")
## THE REAL PORT (settlements/theodiga/world, 2026-12-08): theodiga-today exported with ?thworld=1 (the ruin and the Dome today,
## without the page's shells, rooms and town), and the clergy's levels drawn at the world's scale by xa_theodiga.gd (full-size
## storeys in the 0.7 dam: the owner). The stand-in (godot/data/theodiga-dam, the plain ruin page) is retired.
const XaTheodiga := preload("res://xanadu/xa_theodiga.gd")
const XaTheodigaMount := preload("res://xanadu/xa_theodiga_mount.gd")
const SiteGate := preload("res://xanadu/xa_site_gate.gd")
const PATH := "res://data/theodiga/dam/world.json"
## the axis on the sphere (scale-model edit 52's: px 912.54, 1540.54, drawn), Lake Theodiga's level (the dam's sill at it: the
## foot follows), and the page's lake this far
## over the reservoir's laguna (the two planes meet at the page's canyon's upstream end: the page's on top, never co-planar)
## (in the 1:20 world since 2026-12-08: the 1:30 point -231127, -63303 carried through the real ground)
const AXIS_SPHERE := Vector2(-228908.0, -62151.0)
const LAKE := XaRegion.THEO_LEVEL
const PAGE_OVER := 0.2
const PAGE_CREST := 400.0             # the page's crest over its foot (77-dam.js H; TH_ARC_FRAME h = 280 at DAM_S)
## the reservoir's box (scene frame): Lake Theodiga's outline's (until 2026-12-08 the Ālph's arm from Lake Erehwon's last rows,
## x 4672, at Erehwon's level: one straight sheet over the basin)
## ONE WATER (the owner, 2026-12-08: "parity/continuity between the model's water and the lake water"): the page's own lake at the
## sill (0.2 m over the reservoir) fought the reservoir's plane for depth at a distance, in blotches; it is removed and the
## reservoir runs on to where it ended, the arch dam's upstream face (the page's lake's edge: w -113 at the crown, 33 at the
## abutments), clipped there (xa_region_ground add_laguna's clip, lake_edge's profile): its box grown over the page's lake (|u|
## to LAKE_HALF, from the block's upstream end), so no box edge stands in the canyon. A straight clip at the abutments' 33
## drew a band of water out of the arch's downstream face.
const LAKE_EDGE := 34.0               # the page's lake's furthest downstream reach (page metres along +z: the abutments)
const LAKE_HALF := 372.0              # its half-width (page metres, the page's 360 and a cell)


## the page's lake's downstream edge (the arch's face) as (|u|, w) in scene metres, |u| rising: from the export's still water at
## the sill (its polygon's points below the canyon's upstream end, about the page's origin x), the furthest w at each |u|
static func lake_edge() -> PackedVector2Array:
	var J: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	var out := PackedVector2Array()
	if not (J is Dictionary):
		return PackedVector2Array([Vector2(0.0, LAKE_EDGE * XaRegion.DAM_S)])
	var ox := float(((J as Dictionary).get("origin", [0.0]) as Array)[0])
	var by_u := {}
	for s_v: Variant in ((J["water"] as Dictionary)["surfaces"] as Array):
		var s: Dictionary = s_v
		if str(s.get("kind")) != "still" or float(s.get("level", 0)) < 100.0:
			continue
		for p_v: Variant in (s["poly"] as Array):
			var p: Array = p_v
			if float(p[1]) < XaRegion.DAM_W0 / XaRegion.DAM_S + 50.0:
				continue
			var au := snappedf(absf(float(p[0]) - ox), 0.01)
			by_u[au] = maxf(float(by_u.get(au, -INF)), float(p[1]))
	var keys: Array = by_u.keys()
	keys.sort()
	for k: Variant in keys:
		out.append(Vector2(float(k), float(by_u[k])) * XaRegion.DAM_S)
	if out.is_empty():
		out.append(Vector2(0.0, LAKE_EDGE * XaRegion.DAM_S))
	return out


## the drawn bake's mapped dam axis in sphere metres, falling back to 1:20's AXIS_SPHERE
static func axis_sphere(region: RefCounted) -> Vector2:
	if region != null and region.get("idx") is Dictionary:
		var th: Variant = (region.get("idx") as Dictionary).get("theodiga")
		if th is Dictionary and (th as Dictionary).get("axis_sphere") is Array:
			var a: Array = (th as Dictionary)["axis_sphere"]
			if a.size() >= 2:
				return Vector2(float(a[0]), float(a[1]))
	return AXIS_SPHERE


## the reservoir's box: RESERVOIR and the page's lake's footprint in the dam's frame
static func reservoir_box(D: Dictionary, region: RefCounted = null) -> Array:
	var c: Vector2 = D["c"]
	var d: Vector2 = D["d"]
	var n: Vector2 = D["n"]
	var tc: Vector2 = (region.get("theo_c") as Vector2) if (region != null and region.get("theo_c") is Vector2) else XaRegion.THEO_C
	var R := maxf(XaRegion.THEO_A, XaRegion.THEO_B) * 1.3
	var bx := Rect2(tc.x - R, tc.y - R, 2.0 * R, 2.0 * R)
	for su: float in [-LAKE_HALF, LAKE_HALF]:
		for sw: float in [XaRegion.DAM_W0 / XaRegion.DAM_S - 40.0, LAKE_EDGE + 40.0]:
			bx = bx.expand(c + n * su * XaRegion.DAM_S + d * sw * XaRegion.DAM_S)
	return [bx.position.x, bx.position.y, bx.end.x, bx.end.y]


## the axis, the river's way there (from the drawn Ālph, xd.river.0) and the foot; {} when the river is not in the bake
static func site(region: RefCounted) -> Dictionary:
	var ax := axis_sphere(region)
	var c: Vector2 = region.call("sphere_to_scene", ax.x, ax.y)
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


static func _build_levels(W: Node3D, holder: Node3D) -> void:
	var A := XaTheodiga.new()
	A.build(holder)
	if W != null and is_instance_valid(W):
		W.set_meta("dam_rooms", A.stats)


static func ensure_levels(anchor: Node3D) -> void:
	if anchor == null:
		return
	var holder := anchor.get_node_or_null("TheodigaLevels") as Node3D
	if holder != null and holder.has_meta("gate_build"):
		var b: Callable = holder.get_meta("gate_build")
		holder.remove_meta("gate_build")
		b.call()
		holder.set_meta("gate_shown", true)
		holder.visible = true


## the cut, the reservoir and the ruin under `parent` (the scene's anchor); the ruin's node, or null
static func place(region: RefCounted, parent: Node3D, defer_levels: bool = false) -> Node3D:
	var s := site(region)
	if s.is_empty():
		push_warning("xa_dam: the Ālph (xd.river.0) is not near the axis in this bake")
		return null
	var D: Dictionary = region.call("set_dam", s["c"], s["way"], float(s["foot"]))
	region.call("add_laguna", "xd.theodiga.reservoir", LAKE, reservoir_box(D, region), [D["c"], D["d"], D["n"], lake_edge()])
	# the crest terrace (A+: Gate Square, the Warden's House, the hostels) cut at the crest's level beside its east end
	region.call("set_theodiga_terrace", float(s["foot"]) + PAGE_CREST * XaRegion.DAM_S)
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
	# the clergy's levels: the dam's frame at scale 1 (their records are world metres), beside the ruin under the anchor
	if not OS.get_cmdline_user_args().has("--no-dam-rooms"):
		var holder := Node3D.new()
		holder.name = "TheodigaLevels"
		holder.position = W.position
		holder.rotation = W.rotation
		parent.add_child(holder)
		W.set_meta("dam_levels", holder)
		if defer_levels:
			SiteGate.register_deferred(holder, levels_box(), _build_levels.bind(W, holder))
		else:
			_build_levels(W, holder)
			SiteGate.register(holder, levels_box())
	# the town on the east bench (settlements/theodiga/world/lay_town.js), mounted from the town table on a worker by
	# update_town (xanadu_open's _process): in the dam frame, beside the levels. --no-dam-town
	if not OS.get_cmdline_user_args().has("--no-dam-town"):
		var th := Node3D.new()
		th.name = "TheodigaTownFrame"
		th.position = W.position
		th.rotation = W.rotation
		parent.add_child(th)
		var M := XaTheodigaMount.new()
		if M.setup(th):
			W.set_meta("town_mount", M)
			SiteGate.register(th, M.box)
	if not OS.get_cmdline_user_args().has("--dam-page-rock"):
		W.set_meta("dam_rock_removed", strip_rock(W))
	if not OS.get_cmdline_user_args().has("--dam-page-water"):
		W.set_meta("dam_water_buckets_removed", strip_water_buckets(W))
		W.set_meta("dam_water_matched", match_water(region, W))
	if not OS.get_cmdline_user_args().has("--dam-page-flow"):
		W.set_meta("dam_flow", strengthen_flow(W))
	if not OS.get_cmdline_user_args().has("--dam-page-water") and not OS.get_cmdline_user_args().has("--dam-page-river"):
		W.set_meta("dam_river_joined", join_river(region, W))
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
## the rock map is known by its image, not its id: a texture's id is its place in the page's export order, and the theodiga-today
## export (?thworld=1, 2026-12-08) has the same rock as png12. The sha1 of its data URL's text; the id the fallback
const ROCK_PNG_SHA1 := "8f0269919561"


## the export's rock map id: the texture whose image is the rock's, else ROCK_MAP
static func rock_map(J: Dictionary) -> String:
	var T: Variant = J.get("textures", [])
	var L: Array = T if T is Array else (T as Dictionary).values()
	for t_v: Variant in L:
		if t_v is Dictionary and str((t_v as Dictionary).get("png", "")).sha1_text().begins_with(ROCK_PNG_SHA1):
			return str((t_v as Dictionary)["id"])
	return ROCK_MAP


## THE DISTANCE GATE (the coordinator, 2026-12-11; xs01's perf hunt 67bbf9197): the clergy's levels (about 4,000 nodes) and the
## town were drawn from everywhere in the open world. Like the stations (xa_site_gate.gd), each is shown within SiteGate.SHOW
## (2.4 km) of its box's edge and hidden past SiteGate.HIDE (2.7 km), the gap holding the last state. The ruin (TheodigaDam: its
## silhouette, its concrete and water) is not gated: it reads from across the lake. The town's mount stays on its own radii
## (it is built at 9 km, under the haze, and shown when the gate opens). xanadu_open's gate_sites calls this.
const GATED := ["TheodigaLevels", "TheodigaTownFrame"]


## the levels' box in the dam frame: the page's canyon (they stand inside the dam and its abutments)
static func levels_box() -> Vector4:
	return Vector4(-XaRegion.DAM_UO, XaRegion.DAM_W0, XaRegion.DAM_UO, XaRegion.DAM_W1)


## the gate, the camera at cam_global: [shown, hidden, changed]
static func gate(anchor: Node3D, cam_global: Vector3) -> Array:
	var out := [0, 0, 0]
	if anchor == null:
		return out
	var p := anchor.to_local(cam_global)
	for nm: String in GATED:
		var look := anchor.get_node_or_null(nm) as Node3D
		if look == null or not look.has_meta("gate_box"):
			continue
		var d := SiteGate.distance(look, p)
		if look.has_meta("gate_build") and d <= SiteGate.BUILD:
			var b: Callable = look.get_meta("gate_build")
			look.remove_meta("gate_build")
			b.call()
			look.set_meta("gate_shown", true)
			look.visible = true
		var was := bool(look.get_meta("gate_shown", true))
		var now := SiteGate.shown_at(d, was)
		if now != was:
			out[2] += 1
			look.set_meta("gate_shown", now)
			look.visible = now
		out[0 if now else 1] += 1
	return out


## each frame (xanadu_open._process): the town mounted on a worker within the table's mount_r, dropped past drop_r
static func update_town(anchor: Node3D, cam_global: Vector3) -> void:
	var W := anchor.get_node_or_null("TheodigaDam") if anchor != null else null
	if W != null and W.has_meta("town_mount") and bool((W.get_meta("town_mount") as RefCounted).get("auto")):
		(W.get_meta("town_mount") as RefCounted).call("update", cam_global)


## the buckets removed (their glb node names)
static func strip_rock(W: Node3D) -> Array:
	var J: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not (J is Dictionary):
		return []
	var rock := {}
	var rmap := rock_map(J)
	for m_v: Variant in ((J as Dictionary).get("materials", []) as Array):
		if str((m_v as Dictionary).get("map", "")) == rmap:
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

## THE PAGE'S WATER BAKED INTO ITS BUCKETS, REMOVED (the owner, 2026-12-16: "a clear line where the lake water meets the theodiga
## model's water"; its glints "repetitive"): the export draws each water twice, once as the page's water (Water: water_still,
## water_flow, water_fall, water_plunge, matched to the region's below) and once baked into a material bucket on the library
## shader (bucket_9 "water:The lake, at the Notch's sill, water:The plunge pool", 0.2 m over the reservoir; the overflow and the
## river, the cascade, its plunge). The baked copies' glossy tiled map stood in an even lattice of glints and met the reservoir at
## a line: every bucket whose parts are all water ("water:" labels) is freed. Returns their glb node names
static var _part_kinds := RegEx.create_from_string("(?:^|, )([A-Za-z_]+):")
static func strip_water_buckets(W: Node3D) -> Array:
	var J: Variant = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if not (J is Dictionary):
		return []
	var names: Array = []
	for b_v: Variant in ((J as Dictionary).get("buckets", []) as Array):
		var bk: Dictionary = b_v
		# its parts' kinds (each part "kind:name", the name free to hold a comma: "water:The lake, at the Notch's sill")
		var found := _part_kinds.search_all(str(bk.get("label", "")))
		var all_water := not found.is_empty()
		for m: RegExMatch in found:
			if m.get_string(1) != "water":
				all_water = false
		if all_water:
			names.append(str((bk.get("glb", {}) as Dictionary).get("node", "")))
	var done: Array = []
	for mi_v: Variant in W.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		if names.has(str(mi.name)) and mi.get_parent() != null and mi.get_parent().name == "Buckets":
			done.append(str(mi.name))
			mi.get_parent().remove_child(mi)
			mi.queue_free()
	return done


## THE PAGE'S STILL WATER AS THE REGION'S LAKES (the owner, 2026-12-08: "can we get parity/continuity between the model's water and
## the lake water?"): the page's lake at the Notch's sill (and its pool under the cascade) ran water_still on the page's own colour,
## a green 0.018 0.058 0.05, and its own ripples, beside the reservoir's laguna in the region's lake colour with the wind's chop:
## two waters meeting at a line. Each still water of the page takes the region's lake material (es_ground _lake: its colour,
## roughness 0.05) and stands under the region's water node, where xanadu_open's wind pass roughens it with the lakes (its
## breakup in the world's frame, so the two sheets' patterns run on across the join). The flowing water (the overflow, the
## cascade, the river, the plunge) keeps the page's rig.
##   --dam-page-water keeps the page's (the before)
const STILL_SHADER := "water_still.gdshader"


## THE BREACH RUNS HARD (the owner, 2026-12-14: "the alph ought to be wider with a stronger flow, including through the breach at
## theodiga"): the page's flowing water (the overflow at the Notch and the river below: water_flow; the cascade: water_fall) takes
## the Ālph's current (XaRegion.RIVER_PROFILE xd.river.0's flow): its ribbons run faster and whiter, its curtain falls heavier.
##   --dam-page-flow keeps the page's. Returns {flow: names, fall: names, k}
static func strengthen_flow(W: Node3D) -> Dictionary:
	var k := float((XaRegion.RIVER_PROFILE.get("xd.river.0", {}) as Dictionary).get("flow", 1.0))
	var out := {"flow": [], "fall": [], "k": k}
	for mi_v: Variant in W.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		var m0 := mi.get_active_material(0) as ShaderMaterial
		if m0 == null or m0.shader == null:
			continue
		var sp := m0.shader.resource_path
		if sp.ends_with("water_flow.gdshader"):
			var m := m0.duplicate() as ShaderMaterial
			m.set_shader_parameter("flow_k", k)
			m.set_shader_parameter("foam_k", 0.18 * k)
			KWaterBake.vary_material(m)   # its glints in no lattice (krator/water_bake.gd)
			mi.material_override = m
			(out["flow"] as Array).append(str(mi.name))
		elif sp.ends_with("water_fall.gdshader"):
			var m2 := m0.duplicate() as ShaderMaterial
			m2.set_shader_parameter("fall_k", 1.0 + 0.3 * k)
			mi.material_override = m2
			(out["fall"] as Array).append(str(mi.name))
	return out


## THE ĀLPH FROM THE CASCADE'S FOOT (the owner, 2026-12-16: "the theodiga stream doesn't connect to the river. we need to
## reconcile and visually unify them seamlessly"): the page's river below the cascade (its flowing water at the foot) ran 357 m
## down the canyon and stopped; the region's Ālph began again 95 m on and 60 m to one side, in its own colour, current and look.
## The page's river gives its course and widths to the Ālph (krator/xa_region_ground.gd stream_runs' lead): from its pool's middle,
## under the cascade, down the page's line, the region's ribbon running on into the gorge as one water. The page's river and its
## pool are removed (the plunge's foam and the cascade stay over the ribbon's head, HEAD_UNDER under the pool's level).
##   --dam-page-river (or --dam-page-water) keeps the page's. Returns {rows, removed, head: [x, y, z], width}
const RIVER_ID := "xd.river.0"
const HEAD_UNDER := 0.05              # the ribbon's head this far under the pool's level (the plunge's foam over it, not in it)
const HEAD_RUN := 60.0                # from there it settles to the ribbons' own clearance over the floor over this
const RIBBON_CLEAR := 0.24            # the region's ribbons ride this over their line (eh_region_ground's streams' lift)
const LEAD_BIN := 24.0                # the page's river read in bins this long down the canyon
const HEAD_BACK := 22.0               # the ribbon's head starts this far up the canyon from the pool's middle
const PLUNGE_K := 0.5                 # the plunge's churn faded out at this of the head's width from its middle (the page's disc
                                      # ran 90 m across, over the floor beside the river, its own shade on a hard edge)
static func join_river(region: RefCounted, W: Node3D) -> Dictionary:
	var D: Dictionary = region.get("dam")
	var A := W.get_parent_node_3d()
	var wn: Variant = region.get("water_node")
	if D.is_empty() or A == null or not W.is_inside_tree() or not (wn is Node3D):
		return {}
	var to_scene := A.global_transform.affine_inverse()
	var c: Vector2 = D["c"]
	var d: Vector2 = D["d"]
	var n: Vector2 = D["n"]
	var foot := W.position.y
	# the page's river: its flowing water at the foot reaching furthest down the canyon
	var river: MeshInstance3D = null
	var best := 0.0
	for mi_v: Variant in W.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		var m0 := mi.get_active_material(0) as ShaderMaterial
		if m0 == null or m0.shader == null or not m0.shader.resource_path.ends_with("water_flow.gdshader"):
			continue
		var ab: AABB = to_scene * mi.global_transform * mi.get_aabb()
		if absf(ab.position.y - foot) > 3.0 or ab.size.y > 3.0:
			continue
		if ab.size.x + ab.size.z > best:
			best = ab.size.x + ab.size.z
			river = mi
	# its pool: the still water at the foot (match_water moved it under the region's water node)
	var pool: MeshInstance3D = null
	for mi_v: Variant in (wn as Node3D).get_children():
		var mp := mi_v as MeshInstance3D
		if mp == null or not str(mp.name).begins_with("TheodigaDam_"):
			continue
		var abp: AABB = to_scene * mp.global_transform * mp.get_aabb()
		if absf(abp.position.y - foot) < 3.0:
			pool = mp
	if river == null or pool == null:
		return {}
	var pab: AABB = to_scene * pool.global_transform * pool.get_aabb()
	var head := pab.get_center()
	var level := pab.end.y
	var hq := Vector2(head.x - c.x, head.z - c.y)
	var head_w := hq.dot(d)
	# the river's vertices in the dam's frame, binned down the canyon: each bin's middle across it and its width
	var bins := {}
	var xf := to_scene * river.global_transform
	for si in river.mesh.get_surface_count():
		for v: Vector3 in (river.mesh.surface_get_arrays(si)[Mesh.ARRAY_VERTEX] as PackedVector3Array):
			var g := xf * v
			var q := Vector2(g.x - c.x, g.z - c.y)
			var u := q.dot(n)
			var w := q.dot(d)
			var k := floori(w / LEAD_BIN)
			var B: Array = bins.get(k, [INF, -INF, 0.0, 0])
			bins[k] = [minf(B[0], u), maxf(B[1], u), float(B[2]) + w, int(B[3]) + 1]
	var keys := bins.keys()
	keys.sort()
	var widths: Array = []
	for k2: Variant in keys:
		widths.append(float(bins[k2][1]) - float(bins[k2][0]))
	var ws := widths.duplicate()
	ws.sort()
	var wmid := float(ws[ws.size() / 2]) if not ws.is_empty() else 0.0
	# the rows: from HEAD_BACK up the canyon from the pool's middle (under the curtain, so the plunge's churn lies on water all
	# round), the pool's middle (the cascade's foot), then the river's bins below it (its tapered ends left out)
	var head_wd := minf(pab.size.x, pab.size.z) * 0.9
	var back := Vector2(head.x, head.z) - d * HEAD_BACK
	var rows: Array = [[back.x, back.y, 0.0, head_wd], [head.x, head.z, 0.0, head_wd]]
	for i in keys.size():
		var B2: Array = bins[keys[i]]
		var w2 := float(B2[2]) / float(B2[3])
		if w2 < head_w + LEAD_BIN or float(widths[i]) < 0.6 * wmid:
			continue
		var u2 := (float(B2[0]) + float(B2[1])) * 0.5
		var p := c + n * u2 + d * w2
		rows.append([p.x, p.y, 0.0, float(widths[i])])
	# the levels: the head under the pool's level, settling to the floor's clearance over HEAD_RUN (the line's level is the
	# ribbon's less its lift)
	var along := 0.0
	for r in rows.size():
		var R: Array = rows[r]
		if r > 0:
			along += Vector2(float(R[0]), float(R[1])).distance_to(Vector2(float(rows[r - 1][0]), float(rows[r - 1][1])))
		var floor_h := float(region.call("height_at", float(R[0]), float(R[1])))
		R[2] = lerpf(level - HEAD_UNDER - RIBBON_CLEAR, floor_h, smoothstep(0.0, HEAD_RUN, along))
	D["lead"] = {"id": RIVER_ID, "pts": rows}
	var plunge := _fit_plunge(W, head_wd * PLUNGE_K)
	var eased := int(region.call("ease_dam_lead"))
	var removed := [str(river.name), str(pool.name)]
	var matched: Array = W.get_meta("dam_water_matched", [])
	matched.erase(str(pool.name))
	W.set_meta("dam_water_matched", matched)
	for mr: Node in [river, pool]:
		mr.get_parent().remove_child(mr)
		mr.queue_free()
	return {"rows": rows.size(), "eased": eased, "plunge": plunge, "removed": removed, "head": [head.x, level - HEAD_UNDER, head.z], "width": wmid}


## the plunge's churn (water_plunge.gdshader) faded out at `r` scene metres from its middle (plunge_fade, in the frame its
## shader reads: the mesh's own when plunge_local, else the world's). Its fade radius in that frame, or 0 without a plunge
static func _fit_plunge(W: Node3D, r: float) -> float:
	for mi_v: Variant in W.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		var m0 := mi.get_active_material(0) as ShaderMaterial
		if m0 == null or m0.shader == null or not m0.shader.resource_path.ends_with("water_plunge.gdshader"):
			continue
		var m := m0.duplicate() as ShaderMaterial
		var wp: Variant = m.get_shader_parameter("wk_plunge")
		var local := bool(m.get_shader_parameter("plunge_local"))
		var ctr := Vector2(wp.x, wp.y) if wp is Vector4 else Vector2.ZERO
		var rr := r
		if local:
			rr = r / maxf(mi.global_transform.basis.x.length(), 1e-3)
		elif not (wp is Vector4):
			var g := mi.global_transform * mi.get_aabb().get_center()
			ctr = Vector2(g.x, g.z)
		m.set_shader_parameter("plunge_fade", Vector3(ctr.x, ctr.y, rr))
		mi.material_override = m
		return rr
	return 0.0


## the still waters matched (their names)
static func match_water(region: RefCounted, W: Node3D) -> Array:
	var wn: Variant = region.get("water_node")
	if not (wn is Node3D):
		return []
	var done: Array = []
	for mi_v: Variant in W.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		var m0 := mi.get_active_material(0) as ShaderMaterial
		if m0 == null or m0.shader == null or not m0.shader.resource_path.ends_with(STILL_SHADER):
			continue
		# the lake at the sill (over 50 m above the foot) is the reservoir's now (ONE WATER above): removed
		if mi.is_inside_tree() and (mi.global_transform * mi.get_aabb().get_center()).y - W.global_position.y > 50.0:
			W.set_meta("dam_lake_removed", str(mi.name))
			mi.get_parent().remove_child(mi)
			mi.queue_free()
			continue
		var mat := ShaderMaterial.new()
		mat.shader = m0.shader
		mat.set_shader_parameter("colour", region.get("lake_colour"))
		mat.set_shader_parameter("roughness", 0.05)
		mi.material_override = mat
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var gx := mi.global_transform if mi.is_inside_tree() else Transform3D()
		var in_tree := mi.is_inside_tree() and (wn as Node3D).is_inside_tree()
		if in_tree:
			mi.get_parent().remove_child(mi)
			(wn as Node3D).add_child(mi)
			mi.global_transform = gx
			mi.name = "TheodigaDam_" + str(mi.name)
		done.append(str(mi.name))
	return done
