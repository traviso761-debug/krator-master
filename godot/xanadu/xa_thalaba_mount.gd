extends RefCounted
## Thalaba (`shvo49k0y2`, `xan.thalaba`, spring-line market town & Rare Devisers' expedition head)
## mounted in the Xanadu Sphere open world (`res://xanadu_open.tscn --drawn`), following `xa_pher_mount.gd`:
##   - Placed at Thalaba's north-aligned upland bench origin (`xf`) under `SceneAnchor` so floating-origin
##     rebases carry the entire town, 4-kit buildings (`xanadu`, `xanadu-atitlan`, `thalaba`, `dalab`),
##     colliders, plinths, roads, Sipringz waterworks, Baoli Tank, Leat & Threshing Floors rigidly;
##   - Stamps all building footprints, street carriageways, the Central Market Square lawn, the Dalab Mission
##     courtyard, the 7 Springs, the Baoli Tank, the Leat, and the 3 Threshing Floors into `flora.trail_bins`
##     (`keep_plants`) so open-world trees/bushes/sward stay off plazas, waterworks, and streets;
##   - Warms kit GLBs ahead (`WARM_K * mount_r`), builds `ThalabaTown` on a `WorkerThreadPool` task within
##     `mount_r` (`6,000 m`), and drops cleanly past `drop_r` (`10,667 m`).

const XaThalabaTown := preload("res://xanadu/xa_thalaba_town.gd")

const LAID_PATH := "res://data/thalaba/town-laid.json"
const TABLE_ID := "shvo49k0y2"
const KEEP_BIN := 4.0
const LOT_PAD := 2.8
const WAY_PAD := 1.1
const WARM_K := 2.2

var region: RefCounted = null
var holder: Node3D = null
var laid: Dictionary = {}
var origin_sc := Vector2.ZERO
var xf := Transform3D.IDENTITY
var centre_local := Vector3(12.0, -65.0, 50.0)
var mount_r := 6000.0
var drop_r := 10667.0

var town: RefCounted = null
var node: Node3D = null
var keep_bins := {}
var auto := DisplayServer.get_name() != "headless"
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "keep_bins": 0}

var _city: KratorMultikitCity = null
var _task := -1
var _warm_failed := false
var _failed := false
var _job: Dictionary = {}


func setup(p_region: RefCounted, p_holder: Node3D, table: Array) -> bool:
	region = p_region
	holder = p_holder
	if region == null or holder == null or not FileAccess.file_exists(LAID_PATH):
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAID_PATH))
	if not (doc is Dictionary):
		return false
	laid = doc as Dictionary
	var fr: Dictionary = laid.get("frame", {})
	var os_sp: Array = fr.get("origin_sphere", [-238352.5, -73730.1])
	origin_sc = region.call("sphere_to_scene", float(os_sp[0]), float(os_sp[1]))
	var rot := float(fr.get("rot_rad", 0.0))
	var datum_m := float(fr.get("datum_m", -65.0))
	centre_local = Vector3(12.0, datum_m, 50.0)
	xf = Transform3D(Basis(Vector3.UP, rot), Vector3(origin_sc.x, 0.0, origin_sc.y))

	for r_v: Variant in table:
		var r: Dictionary = r_v
		if str(r.get("id", "")) == TABLE_ID:
			mount_r = float(r.get("mount_r", mount_r))
			drop_r = float(r.get("drop_r", drop_r))
			break

	XaThalabaTown.warm_materials()
	return true


func _stamp_scene(p: Vector2) -> void:
	keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))] = true


func _town_to_scene2(x: float, z: float) -> Vector2:
	var s := xf * Vector3(x, 0.0, z)
	return Vector2(s.x, s.z)


func _stamp_disc_town(cx: float, cz: float, r: float) -> void:
	var dx := -r
	while dx <= r + 0.01:
		var dz := -r
		while dz <= r + 0.01:
			if dx * dx + dz * dz <= r * r + 0.5:
				_stamp_scene(_town_to_scene2(cx + dx, cz + dz))
			dz += KEEP_BIN * 0.5
		dx += KEEP_BIN * 0.5


func _bin_keep() -> void:
	if laid.is_empty():
		return
	# 1. Lots + terrace/stair aprons
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ry := float(L.get("ry", 0.0))
		var ca := cos(ry)
		var sa := sin(ry)
		var w := float(L.get("w", 10.0)) + 2.0 * LOT_PAD
		var d := float(L.get("d", 10.0)) + 2.0 * LOT_PAD
		var u := -w * 0.5
		while u <= w * 0.5 + 0.01:
			var v := -d * 0.5
			while v <= d * 0.5 + 0.01:
				_stamp_scene(_town_to_scene2(lx + u * ca + v * sa, lz - u * sa + v * ca))
				v += KEEP_BIN * 0.5
			u += KEEP_BIN * 0.5
	# 2. Street & alley carriageways
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var half := float(w.get("w", 5.0)) * 0.5 + WAY_PAD
		var pts: Array = w.get("pts", [])
		for k in range(1, pts.size()):
			var a0: Array = pts[k - 1]
			var b0: Array = pts[k]
			var a := Vector2(float(a0[0]), float(a0[1]))
			var b := Vector2(float(b0[0]), float(b0[1]))
			var dir := (b - a).normalized()
			var nrm := Vector2(-dir.y, dir.x)
			var m := maxi(1, int(ceil(a.distance_to(b) / (KEEP_BIN * 0.5))))
			for q in range(m + 1):
				var c := a.lerp(b, float(q) / float(m))
				var s := -half
				while s <= half + 0.01:
					var tp := c + nrm * s
					_stamp_scene(_town_to_scene2(tp.x, tp.y))
					s += KEEP_BIN * 0.5
	# 3. Central Market Square oval
	var sqs: Dictionary = laid.get("squares", {})
	var msq: Dictionary = sqs.get("market", {})
	if not msq.is_empty():
		var cx := float(msq["cx"])
		var cz := float(msq["cz"])
		var rx := float(msq["rx"])
		var rz := float(msq["rz"])
		var dx := -rx
		while dx <= rx + 0.01:
			var dz := -rz
			while dz <= rz + 0.01:
				if (dx * dx) / maxf(1.0, rx * rx) + (dz * dz) / maxf(1.0, rz * rz) <= 1.04:
					_stamp_scene(_town_to_scene2(cx + dx, cz + dz))
				dz += KEEP_BIN * 0.5
			dx += KEEP_BIN * 0.5
	# 4. Sipringz Springs, Stepped Stone Baoli Tank, Leat & 3 Threshing Floors
	var ww: Dictionary = laid.get("waterworks", {})
	for sp_v: Variant in (ww.get("springs", []) as Array):
		var sp: Dictionary = sp_v
		_stamp_disc_town(float(sp["x"]), float(sp["z"]), float(sp.get("r", 3.4)) + 3.5)
	var baoli: Dictionary = ww.get("baoli", {})
	if not baoli.is_empty():
		var bx := float(baoli["cx"])
		var bz := float(baoli["cz"])
		var bw := float(baoli.get("w", 22.0)) * 0.5 + 4.0
		var bd := float(baoli.get("d", 18.0)) * 0.5 + 7.5
		var ux := -bw
		while ux <= bw + 0.01:
			var uz := -bd
			while uz <= bd + 0.01:
				_stamp_scene(_town_to_scene2(bx + ux, bz + uz))
				uz += KEEP_BIN * 0.5
			ux += KEEP_BIN * 0.5
	var leat: Array = ww.get("leat", [])
	for k2 in range(1, leat.size()):
		var p0: Array = leat[k2 - 1]
		var p1: Array = leat[k2]
		var la := Vector2(float(p0[0]), float(p0[2]))
		var lb := Vector2(float(p1[0]), float(p1[2]))
		var m2 := maxi(1, int(ceil(la.distance_to(lb) / (KEEP_BIN * 0.5))))
		for q2 in range(m2 + 1):
			var lc := la.lerp(lb, float(q2) / float(m2))
			_stamp_disc_town(lc.x, lc.y, 2.8)
	for tf_v: Variant in (ww.get("threshing_floors", []) as Array):
		var tf: Dictionary = tf_v
		_stamp_disc_town(float(tf["x"]), float(tf["z"]), float(tf.get("r", 9.2)) + 2.5)


func keep_plants(flora: Object) -> void:
	if flora == null or laid.is_empty():
		return
	if keep_bins.is_empty():
		_bin_keep()
	stats["keep_bins"] = keep_bins.size()
	var tb: Dictionary = flora.get("trail_bins")
	tb.merge(keep_bins)


func height_in_town_frame(x: float, z: float) -> float:
	var s := xf * Vector3(x, 0.0, z)
	return float(region.call("height_at", s.x, s.z))


func centre_global() -> Vector3:
	if holder == null:
		return xf * centre_local
	var hxf := holder.global_transform if holder.is_inside_tree() else holder.transform
	return hxf * (xf * centre_local)


func distance_to(cam_global: Vector3) -> float:
	if holder == null or not holder.is_inside_tree():
		return INF
	return centre_global().distance_to(cam_global)


func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree() or laid.is_empty():
		return
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_finish()
	var d := distance_to(cam_global)
	if node != null and d > drop_r:
		node.queue_free()
		node = null
		town = null
		stats["dropped"] += 1
		return
	if not auto or node != null or _failed:
		return
	if _city == null and not _warm_failed and d < mount_r * WARM_K:
		_job = {"warm": true, "t0": Time.get_ticks_msec()}
		_task = WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "thalaba kit pack")
		return
	if d < mount_r:
		_job = _new_build_job()
		_task = WorkerThreadPool.add_task(_build_worker.bind(_job), false, "thalaba town")


func mount_now() -> void:
	if holder == null or laid.is_empty() or node != null:
		return
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_finish()
		if node != null:
			return
	if _city == null:
		var T0 := XaThalabaTown.new()
		if not T0.load_data():
			_failed = true
			stats["failed"] += 1
			return
		_city = T0.new_city()
	_job = _new_build_job()
	_build_worker(_job)
	_finish()


func _new_build_job() -> Dictionary:
	var nd := Node3D.new()
	nd.name = "ThalabaTown"
	nd.transform = xf
	return {"node": nd, "t0": Time.get_ticks_msec()}


func _warm_worker(J: Dictionary) -> void:
	var T0 := XaThalabaTown.new()
	if not T0.load_data():
		return
	J["city"] = T0.new_city()


func _build_worker(J: Dictionary) -> void:
	var T := XaThalabaTown.new()
	if not T.load_data():
		return
	if _city == null:
		_city = T.new_city()
	T.build(J["node"] as Node3D, _city, Callable(self, "height_in_town_frame"))
	J["town"] = T


func _finish() -> void:
	if _job.is_empty():
		return
	if bool(_job.get("warm", false)):
		_city = _job.get("city")
		if _city == null:
			_warm_failed = true
			stats["failed"] += 1
		else:
			stats["warm_ms"] = Time.get_ticks_msec() - int(_job["t0"])
		_job = {}
		return
	if _job.get("town") == null:
		_failed = true
		stats["failed"] += 1
		push_warning("xa_thalaba_mount: Thalaba town did not build (check res://data/thalaba/town-laid.json & kits)")
		_job = {}
		return
	node = _job["node"] as Node3D
	town = _job["town"] as RefCounted
	XaThalabaTown.add_lamp_lights(node, laid, Callable(self, "height_in_town_frame"), 24)
	holder.add_child(node)
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(_job["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	_job = {}
