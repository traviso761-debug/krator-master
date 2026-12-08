extends "res://erehwon_vale/ev_flora.gd"
## THE XANADU SPHERE'S PLANTS on the open world's ground (xanadu_open.gd; 01-FLORA-AIR-PLAN.md P2). The Vale's placer
## (erehwon_vale/ev_flora.gd: the Xanadu library's 38 species, the kit's zones and its pass table) on the Oidong valley's
## lattices (oidong/ov_flora.gd: trees in 12 m cells to 1.5 km, the floor's clusters in 5 m cells to 190 m, on a worker),
## carried onto the streamed ground:
##   - THE SCENE'S FRAME. The node hangs under xanadu_open's SceneAnchor (at -origin), so its own coordinates are the scene
##     frame's: the lattices are keyed by scene metres and a rebase moves no plant. The region (krator/xa_region_ground.gd)
##     answers height_at, lake_at, wet_at and clim_at in the same frame; the camera is carried into it here.
##   - THE KEEP-OUTS. Each place's footprint (the drawn index's towns: [x, z, ground, radius], the bake's FOOT_R) is the
##     town's own (its gardens and orchards come with its kit), the trails' tread and a margin stay clear, as do the
##     rivers' channels (the wet field, as the Vale's).

const TRAIL_CLEAR := 5.0            # metres either side of a trail's line kept clear of trees and clusters
const TRAIL_BIN := 4.0
const TOWN_K := 0.92                # the footprint's reach (its edge grows into the country)
const CORE_K := 0.45                # the share of it kept clear: the town's core. Between core and edge its gardens and orchards
                                    # (the kit's XPLANT trees) stand among the country's: no bare 2 km disc round Erehwon
const GARDEN := 0.45                # the chance a planted cell of the ring is a garden tree
const SHADOW_R := 80.0              # the hero trees that cast shadows: those within this of the lattice's centre, in quadrants
                                    # round it (the sun's cascades reach 160 m and cull a quadrant behind the eye). The whole
                                    # 260 m hero ring in one shadowed node cost the meadow 10 ms once the crowns were whole
const XHERO_R := 110.0             # past this a hero tree draws as its mid prototype (ov_flora's 260 m cost the meadow ~2 ms
                                    # of leaves once the crowns were whole; the Oidong scenes keep theirs)
const XMOVE := 50.0                 # the eye's move that recomputes the lattice (ov_flora's 220 m left the shadowed heroes behind)

const XaMaquis := preload("res://xanadu/xa_maquis.gd")
## THE UPLANDS' MAQUIS (xanadu/xa_maquis.gd): the kit's plantDry mix on the dry zone's clusters, as the kit draws its share
## of each (the library's tuft 14 + 8 of the kit's grasses, its blood grass 10, the four shrubs 8, 8, 8 and 6 of 100, the
## limestone 7): every cluster cell of the zone planted, the maquis gathered where the patch field is up (its mounds stand
## in drifts, the tufts between them), so the ground reads as the station's garrigue, not bare tufts
const MAQUIS := [["xa_lavender", 0.08], ["xa_broom", 0.08], ["xa_cistus", 0.08], ["xa_rosemary", 0.06]]
var maquis_on := true

var region: RefCounted = null
var towns_r: Array = []             # [x, z, core r, footprint r] in the scene frame
var trail_bins := {}                # Vector2i (TRAIL_BIN cells, scene frame) -> true


## the scene, the region (scene-frame ground) and the camera (local frame)
func setup(p_scene: Node3D, p_ground: RefCounted, p_cam: Camera3D) -> bool:
	scene = p_scene
	ground = p_ground
	region = p_ground
	cam = p_cam
	var m: Dictionary = ground.get("meta")
	floor_m = LAKE
	kit = "xanadu"
	maquis_on = not OS.get_cmdline_user_args().has("--no-maquis")
	snow_m = float((m.get("climate", {}) as Dictionary).get("snowline_permanent_m", 99999.0))
	_keep_outs()
	# THE LIBRARY ON A WORKER (2.7 s warm from the cook's cache, 12 s cold: krator/cook.gd), so the scene opens at once and the
	# plants stand when it is read. The read needs the main thread's frames (a join from the main thread deadlocks it), so it
	# fills a helper of this script, never this node: nothing joins it, and a scene closed mid-read leaves only the helper
	if not FileAccess.file_exists(_lib_dir() + "protos.json") and not FileAccess.file_exists(_lib_dir() + "flora/protos.json"):
		push_warning("flora: no library at %s" % _lib_dir())
		return false
	var h: Node3D = (get_script() as GDScript).new()
	h.set("kit", kit)
	_lib_helper = h
	_lib_task = WorkerThreadPool.add_task(func() -> void:
		var t0 := Time.get_ticks_msec()
		h.set("lib_ok", h.call("_load_lib"))
		h.set("lib_ms", Time.get_ticks_msec() - t0))
	return true


var lib_ok := false                 # the library read
var lib_ms := -1
var _lib_task := -1
var _lib_helper: Node3D = null


## the helper's read done: its prototypes are this node's, and the first lattice is asked for
func _adopt_lib() -> void:
	WorkerThreadPool.wait_for_task_completion(_lib_task)
	_lib_task = -1
	lib_ok = bool(_lib_helper.get("lib_ok"))
	lib_ms = int(_lib_helper.get("lib_ms"))
	protos = _lib_helper.get("protos")
	by_species = _lib_helper.get("by_species")
	_lib_helper.free()
	if lib_ok and maquis_on:
		_add_maquis()
	_lib_helper = null
	# a lattice asked for while the library read was placed from no species: dropped, and the eye's asked for again
	if _task != -1:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
	_centre = Vector2(INF, INF)
	if lib_ok:
		_request(_eye())
	else:
		push_warning("flora: the library at %s did not load" % _lib_dir())


## still reading the library: a caller waits by letting frames pass (xanadu_open holds its shot batch), never by joining it
func loading() -> bool:
	return _lib_task != -1


## the plants round the eye are not standing yet: the library reading, a lattice computing, or the eye moved off the last one
func stale() -> bool:
	return loading() or _task != -1 or (lib_ok and (_centre.x == INF or _eye().distance_to(_centre) > XMOVE))


## no lattice while the library reads (it would place from no species and stand as the eye's: the first shot of a batch drew
## no plants, wind1 garden-walk-rain)
func _request(centre: Vector2) -> void:
	if loading():
		return
	super._request(centre)


func settle() -> void:
	if loading():
		return
	super.settle()


## the camera in the scene frame (x, z)
func _eye() -> Vector2:
	var s: Vector3 = region.call("local_to_scene", cam.global_position)
	return Vector2(s.x, s.z)


func _keep_outs() -> void:
	var idx: Dictionary = region.get("idx")
	var tw: Dictionary = idx.get("towns", {})
	for id: String in tw.keys():
		var v: Array = tw[id]
		var s: Vector2 = region.call("sphere_to_scene", float(v[0]), float(v[1]))
		var r := float(v[3]) if v.size() > 3 else 500.0
		towns_r.append([s.x, s.y, r * TOWN_K * CORE_K, r * TOWN_K])
	for tr_v: Variant in (idx.get("trails", []) as Array):
		var pts: Array = (tr_v as Dictionary)["pts"]
		for k in range(pts.size() - 1):
			var a: Vector2 = region.call("sphere_to_scene", float((pts[k] as Array)[0]), float((pts[k] as Array)[1]))
			var b: Vector2 = region.call("sphere_to_scene", float((pts[k + 1] as Array)[0]), float((pts[k + 1] as Array)[1]))
			var n := maxi(1, int(a.distance_to(b) / (TRAIL_BIN * 0.5)))
			for f in range(n + 1):
				var p := a.lerp(b, float(f) / n)
				trail_bins[Vector2i(floori(p.x / TRAIL_BIN), floori(p.y / TRAIL_BIN))] = true


## in a town's core, on a trail (its tread and TRAIL_CLEAR either side), or in Theodiga's canyon and gorge (xa_region_ground dam_keep)
func _in_house(x: float, z: float, pad: float) -> bool:
	if region != null and bool(region.call("dam_keep", x, z)):
		return true
	for t_v: Variant in towns_r:
		var t: Array = t_v
		var dx := x - float(t[0])
		var dz := z - float(t[1])
		var r := float(t[2]) + pad
		if dx * dx + dz * dz < r * r:
			return true
	var c := Vector2i(floori(x / TRAIL_BIN), floori(z / TRAIL_BIN))
	var reach := int(ceil((TRAIL_CLEAR + pad) / TRAIL_BIN))
	for dj in range(-reach, reach + 1):
		for di in range(-reach, reach + 1):
			if trail_bins.has(c + Vector2i(di, dj)):
				return true
	return false


## THE SPHERE'S HILLS. The Vale's zones are its station's: the vale stops at `up` 0.22 (some 570 m over the lake on the flat)
## and the dry zone wants dry air, so the rim's moist hillsides between them grew nothing (look2: bare hills round every town).
## Here the low country reaches up the hills (the vale to `up` 0.45, fading), and its groves clump into woods (the forest
## where the grove noise is up): meadow with copses, a little dream-like, never a carpet
const HILL_UP := Vector2(0.48, 0.20)     # `up` where the hills' vale is gone, and where it is whole
const HILL_VALE := 0.85
const HILL_WOOD := 0.75


func zones(x: float, z: float, y: float) -> Dictionary:
	var Z: Dictionary = super.zones(x, z, y)
	var hill := _sm(HILL_UP.x, HILL_UP.y, float(Z["up"])) * (1.0 - float(Z["crag"])) * (1.0 - float(Z["dry"]))
	Z["vale"] = maxf(float(Z["vale"]), HILL_VALE * hill)
	Z["forest"] = maxf(float(Z["forest"]), HILL_WOOD * hill * smoothstep(0.35, 0.8, float(Z["grove"])))
	return Z


## the four shrubs' prototypes into the pools' species (main thread: the meshes are built here, a few ms)
func _add_maquis() -> void:
	var P: Dictionary = XaMaquis.protos()
	for pkey: String in P.keys():
		protos[pkey] = P[pkey]
		var sp := pkey.get_slice("|", 1)
		if not by_species.has(sp):
			by_species[sp] = {"hero": [], "mid": [], "ug": []}
		(by_species[sp]["ug"] as Array).append(pkey)


## the dry zone's floor: the kit's plantDry shares, the maquis drifting with the patch field
func _dry_cluster(x: float, z: float, u: float, u2: float, patch: float) -> String:
	if not maquis_on or not by_species.has("xa_lavender"):
		return super._dry_cluster(x, z, u, u2, patch)
	var drift := 0.55 + 0.9 * smoothstep(0.35, 0.7, patch)
	var acc := 0.0
	for m: Array in MAQUIS:
		acc += float(m[1]) * drift
		if u < acc:
			return str(m[0])
	if u < acc + 0.22:
		return "xa_garrigue"
	if u < acc + 0.32:
		return "xa_blood"
	return "xa_boulder" if u > 0.975 else ""


## in a town's ring (outside its core, inside its footprint)
func _in_ring(x: float, z: float) -> bool:
	for t_v: Variant in towns_r:
		var t: Array = t_v
		var d := Vector2(x - float(t[0]), z - float(t[1])).length()
		if d >= float(t[2]) and d < float(t[3]):
			return true
	return false


## the country's tree, or in a town's ring on gentle ground a garden tree (the kit's orchard, shade and yard trees)
func _tree_species(x: float, z: float, y: float, u: float, u2: float) -> String:
	if _in_ring(x, z) and not _in_house(x, z, 0.0) and (ground.call("lake_at", x, z) as Dictionary).is_empty() 			and Vector2(x, z).length() >= CITY_R and _slope(x, z, y) < 0.3:
		var h := KRand.cell(SEED + 77, int(floor(x / 3.0)), int(floor(z / 3.0)))
		if KRand.unit(h) < GARDEN and u < 0.6:
			var kinds: Array = ["orchard", "shade", "tree"]
			var list: Array = XPLANT[kinds[int(KRand.unit(KRand.mix32(h + 1)) * 3.0) % 3]]
			var sp := str(list[int(u2 * list.size()) % list.size()])
			if by_species.has(sp):
				return sp
	return super._tree_species(x, z, y, u, u2)


## THE TILES (P5 perf gate, 2026-12-07). The Vale's placer draws each prototype as one MultiMesh over the lattice's whole
## 3 km disc, so nothing was culled: every tree behind the eye was drawn, the hero ones in every shadow pass (the open meadow
## 43 fps on the RTX lane, 21 ms with the sward off). Here the far ("mid") prototypes, 260 m to 1.5 km, are cut into the four
## quadrants round the lattice's centre, each its own MultiMeshInstance3D with a tight box: the camera's frustum and the
## shadow cascades take only the quadrants they see. The near ones (hero trees to 260 m, the ground's clusters to 190 m) stay
## one node each. Not finer: every node on the foliage and bark shaders takes 16 slots of the instance-uniform buffer (65536),
## and 1 km tiles overflowed it in the meadow (some 3,700 flora nodes; an overflowing node draws nothing). The lattice, its
## hashes and its counts are the Vale's, unchanged
## --flora-untiled: the Vale's one MultiMesh a prototype, for an A/B in the perf gate
var UNTILED := OS.get_cmdline_user_args().has("--flora-untiled")
var tile_pools := {}                # "pkey" (near) or "pkey@q" (far, quadrant q) -> Array of MultiMeshInstance3D (one a part)
var tile_boxes := {}                # the same keys -> AABB of its instances (padded by the prototype's height)


func _tile_pool(tkey: String, pkey: String) -> Array:
	if tile_pools.has(tkey):
		return tile_pools[tkey]
	var nodes := []
	var no_shadow := OS.get_cmdline_user_args().has("--flora-no-shadow")
	var ON := GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	var OFF := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# shadows: the near heroes' tiles (_compute: "@s<quadrant>") and the ground's boulders and stones. A near hero casts from
	# its mid prototype (the same tree at a third of the cards), drawn shadows-only beside the hero, which casts none: the
	# hero's leaf cards in the sun's cascades were what the meadow's frame could not afford (fill, 2026-12-07)
	var draws := [[pkey, OFF]]
	if pkey.begins_with("ug|oid_boulder") or pkey.begins_with("ug|oid_stones"):
		draws = [[pkey, OFF if no_shadow else ON]]
	elif tkey.contains("@s") and not no_shadow:
		var mid := pkey.left(pkey.length() - 1) + "1"
		draws = [[pkey, OFF], [mid, GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY]] if protos.has(mid) else [[pkey, ON]]
	var pi := 0
	for dr: Array in draws:
		for pt_v: Variant in ((protos.get(str(dr[0]), {}) as Dictionary).get("parts", []) as Array):
			var pt: Dictionary = pt_v
			var mmi := MultiMeshInstance3D.new()
			mmi.name = ("Flora_%s_%d" % [tkey.replace("|", "_").replace("@", "_").replace(",", "_"), pi]).validate_node_name()
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_colors = bool(pt.get("use_colors", false))
			mm.mesh = pt["mesh"]
			mm.instance_count = 0
			mmi.multimesh = mm
			mmi.material_override = pt["material"]
			mmi.cast_shadow = dr[1]
			add_child(mmi)
			nodes.append(mmi)
			pi += 1
	tile_pools[tkey] = nodes
	return nodes


## the Vale's lattice, then (still on the worker) each prototype's buffer split by tile: R["tiles"], tkey -> [pkey, buffer, box]
func _compute(centre: Vector2) -> Dictionary:
	var R: Dictionary = super._compute(centre)
	if UNTILED:
		return R
	var P: Dictionary = R["pools"]
	var T := {}
	for pkey: String in P.keys():
		var buf: PackedFloat32Array = P[pkey]
		var H := float((protos.get(pkey, {}) as Dictionary).get("H", 20.0))
		var reach := H * 1.3 + 4.0
		# the hero prototypes (to HERO_R) and the ground's clusters (to UG_R) stand round the eye: one node each
		var near := pkey.ends_with("|2") or pkey.begins_with("ug|")
		var mid_key := pkey.left(pkey.length() - 1) + "1" if pkey.ends_with("|2") else ""
		if mid_key != "" and not protos.has(mid_key):
			mid_key = ""
		for k in int(buf.size() / 12):
			var x := buf[k * 12 + 3]
			var y := buf[k * 12 + 7]
			var z := buf[k * 12 + 11]
			var tkey := pkey
			var draw := pkey
			var quad := (1 if x >= centre.x else 0) + (2 if z >= centre.y else 0)
			var d := Vector2(x, z).distance_to(centre)
			if not near:
				tkey = "%s@%d" % [pkey, quad]
			elif mid_key != "" and d > XHERO_R:
				draw = mid_key
				tkey = "%s@h%d" % [mid_key, quad]
			elif pkey.ends_with("|2") and d <= SHADOW_R:
				tkey = "%s@s%d" % [pkey, quad]
			if not T.has(tkey):
				T[tkey] = [draw, [], AABB(Vector3(x, y, z), Vector3.ZERO), buf]
			var e: Array = T[tkey]
			# the instance's index (an Array is shared; a packed array taken out of one is a copy, and appending to it
			# filled nothing: every tile drew empty, perf8)
			(e[1] as Array).append(k)
			e[2] = (e[2] as AABB).merge(AABB(Vector3(x - reach, y - 2.0, z - reach), Vector3(2.0 * reach, reach + 2.0, 2.0 * reach)))
	# each tile's buffer filled once from its indices
	for tkey: String in T.keys():
		var e: Array = T[tkey]
		var idx: Array = e[1]
		var src: PackedFloat32Array = e[3]
		var out := PackedFloat32Array()
		out.resize(idx.size() * 12)
		for n in idx.size():
			var k := int(idx[n])
			for q in 12:
				out[n * 12 + q] = src[k * 12 + q]
		T[tkey] = [e[0], out, e[2]]
	R["tiles"] = T
	return R


func _apply(R: Dictionary) -> void:
	if UNTILED:
		super._apply(R)
		return
	_centre = R["centre"]
	var T: Dictionary = R["tiles"]
	# a tile the lattice left is freed, never hidden: a hidden node still holds its 16 slots of the instance-uniform buffer
	for tkey: String in tile_pools.keys():
		if not T.has(tkey):
			for mmi_v: Variant in (tile_pools[tkey] as Array):
				(mmi_v as MultiMeshInstance3D).queue_free()
			tile_pools.erase(tkey)
			tile_boxes.erase(tkey)
	for tkey: String in T.keys():
		var e: Array = T[tkey]
		var buf: PackedFloat32Array = e[1]
		var cnt := int(buf.size() / 12)
		tile_boxes[tkey] = e[2]
		for mmi_v: Variant in _tile_pool(tkey, str(e[0])):
			var mmi := mmi_v as MultiMeshInstance3D
			var mm := mmi.multimesh
			mm.instance_count = cnt
			if mm.use_colors:
				var cb := PackedFloat32Array()
				cb.resize(cnt * 16)
				for k in cnt:
					for q in 12:
						cb[k * 16 + q] = buf[k * 12 + q]
					cb[k * 16 + 12] = 1.0
					cb[k * 16 + 13] = 1.0
					cb[k * 16 + 14] = 1.0
					cb[k * 16 + 15] = 1.0
				mm.buffer = cb
			else:
				mm.buffer = buf
			mmi.position = Vector3.ZERO
			mmi.custom_aabb = e[2]
			mmi.visible = cnt > 0
	counts["trees"] = int((R["n"] as Dictionary)["trees"])
	counts["clusters"] = int((R["n"] as Dictionary)["clusters"])
	counts["planted"] = int((R["n"] as Dictionary).get("planted", 0))
	ready_once = true


func _process(_dt: float) -> void:
	if _lib_task != -1:
		if WorkerThreadPool.is_task_completed(_lib_task):
			_adopt_lib()
		return
	if _task != -1:
		if WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_apply(_res)
		return
	if cam == null or region == null or not lib_ok:
		return
	var c := _eye()
	if _centre.x == INF or c.distance_to(_centre) > XMOVE:
		_request(c)
