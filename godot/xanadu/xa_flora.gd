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
const TOWN_K := 0.92                # the footprint's share kept clear (its edge grows into the country)

var region: RefCounted = null
var towns_r: Array = []             # [x, z, r] in the scene frame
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
	if not _load_lib():
		return false
	_request(_eye())
	return true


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
		towns_r.append([s.x, s.y, r * TOWN_K])
	for tr_v: Variant in (idx.get("trails", []) as Array):
		var pts: Array = (tr_v as Dictionary)["pts"]
		for k in range(pts.size() - 1):
			var a: Vector2 = region.call("sphere_to_scene", float((pts[k] as Array)[0]), float((pts[k] as Array)[1]))
			var b: Vector2 = region.call("sphere_to_scene", float((pts[k + 1] as Array)[0]), float((pts[k + 1] as Array)[1]))
			var n := maxi(1, int(a.distance_to(b) / (TRAIL_BIN * 0.5)))
			for f in range(n + 1):
				var p := a.lerp(b, float(f) / n)
				trail_bins[Vector2i(floori(p.x / TRAIL_BIN), floori(p.y / TRAIL_BIN))] = true


## in a town's footprint, or on a trail (its tread and TRAIL_CLEAR either side)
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


func _process(_dt: float) -> void:
	if _task != -1:
		if WorkerThreadPool.is_task_completed(_task):
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_apply(_res)
		return
	if cam == null or region == null:
		return
	var c := _eye()
	if _centre.x == INF or c.distance_to(_centre) > MOVE:
		_request(c)
