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
	return loading() or _task != -1 or (lib_ok and (_centre.x == INF or _eye().distance_to(_centre) > MOVE))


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


## in a town's core, or on a trail (its tread and TRAIL_CLEAR either side)
func _in_house(x: float, z: float, pad: float) -> bool:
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
	if _centre.x == INF or c.distance_to(_centre) > MOVE:
		_request(c)
