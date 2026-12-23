extends RefCounted
## Self-contained, relocatable open-world mount for The Caves of Ice Sanctuary (`er.caves`).
## Designed as a plug-and-play drop-in unit:
##   - Reads `pin_sphere` from `res://data/caves-of-ice/site-laid.json` (or accepts any `pin_override_sphere`
##     at runtime via `setup(...)` / `relocate_to_sphere(...)`);
##   - Automatically samples the live open-world ground height (`datum_y`) AND uphill gradient (`rot_rad`)
##     at the target pin so the cavern hood always nestles into the mountain slope and the cavern mouth
##     always opens downhill onto its sanctuary forecourt;
##   - Generates a localized `XsLakeMount`-compatible `town_cut` record (`±160 m`, eased to 0 at its rim)
##     so moving the Caves of Ice kilometres away later requires changing ONLY `pin_sphere`!

const KWorkers := preload("res://krator/kworkers.gd")
const XaCavesOfIceTown := preload("res://xanadu/xa_caves_of_ice_town.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")

const LAID_PATH := "res://data/caves-of-ice/site-laid.json"
const GROUND_META_PATH := "res://data/caves-of-ice/site-ground.json"
const GROUND_BIN_PATH := "res://data/caves-of-ice/site-ground.bin"
const KEEP_BIN := 4.0
const LOT_PAD := 3.0
const WAY_PAD := 1.2
const WARM_K := 2.2

var region: RefCounted = null
var holder: Node3D = null
var laid: Dictionary = {}
var ground_meta: Dictionary = {}
var pin_sphere := Vector2(-239375.0, -63615.0)
var origin_sc := Vector2.ZERO
var rot_rad := 0.0
var datum_y := -315.0
var xf := Transform3D.IDENTITY
var centre_local := Vector3(0.0, 0.0, 10.0)
var mount_r := 5000.0
var drop_r := 9000.0
var warm_r := 0.0         # the pack's warm distance when the open world narrows mount_r (xanadu_open.gd _narrow_detail_radii)

var town: RefCounted = null
var node: Node3D = null
var keep_bins := {}
var cut_record: Dictionary = {}
var auto := DisplayServer.get_name() != "headless"
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "keep_bins": 0}

var _city: KratorMultikitCity = null
var _task := -1
var _warm_failed := false
var _failed := false
var _job: Dictionary = {}


func setup(p_region: RefCounted, p_holder: Node3D, pin_override_sphere: Vector2 = Vector2(INF, INF)) -> bool:
	region = p_region
	holder = p_holder
	if region == null or holder == null or not FileAccess.file_exists(LAID_PATH) or not FileAccess.file_exists(GROUND_META_PATH):
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAID_PATH))
	var gdoc: Variant = JSON.parse_string(FileAccess.get_file_as_string(GROUND_META_PATH))
	if not (doc is Dictionary) or not (gdoc is Dictionary):
		return false
	laid = doc as Dictionary
	ground_meta = gdoc as Dictionary
	var fr: Dictionary = laid.get("frame", {})
	var ps: Array = fr.get("pin_sphere", [-239375.0, -63615.0])
	pin_sphere = pin_override_sphere if pin_override_sphere.x < 1.0e18 else Vector2(float(ps[0]), float(ps[1]))
	_configure_pin(pin_sphere, bool(fr.get("auto_orient_uphill", true)), float(fr.get("rot_rad", 0.0)))
	XaCavesOfIceTown.warm_materials()
	return true


func _configure_pin(p_sphere: Vector2, auto_uphill: bool, fallback_rot: float) -> void:
	pin_sphere = p_sphere
	origin_sc = region.call("sphere_to_scene", pin_sphere.x, pin_sphere.y)
	datum_y = float(region.call("height_at", origin_sc.x, origin_sc.y))
	if auto_uphill:
		var e := 22.0
		var gx := float(region.call("height_at", origin_sc.x + e, origin_sc.y)) - float(region.call("height_at", origin_sc.x - e, origin_sc.y))
		var gz := float(region.call("height_at", origin_sc.x, origin_sc.y + e)) - float(region.call("height_at", origin_sc.x, origin_sc.y - e))
		if Vector2(gx, gz).length() > 0.35:
			# Local +Z points uphill along (gx, gz): under Basis(UP, rot), local (0, 0, 1) -> (sin(rot), 0, cos(rot))
			rot_rad = atan2(gx, gz)
		else:
			rot_rad = fallback_rot
	else:
		rot_rad = fallback_rot
	centre_local = Vector3(0.0, datum_y, 8.0)
	xf = Transform3D(Basis(Vector3.UP, rot_rad), Vector3(origin_sc.x, 0.0, origin_sc.y))
	cut_record = _build_cut_record()
	keep_bins.clear()


func _build_cut_record() -> Dictionary:
	if not FileAccess.file_exists(GROUND_BIN_PATH):
		return {}
	var gn := int(ground_meta.get("nx", 81))
	var gcell := float(ground_meta.get("step", 4.0))
	var ghalf := float(ground_meta.get("half", 160.0))
	var raw := FileAccess.get_file_as_bytes(GROUND_BIN_PATH)
	if raw.size() < gn * gn * 2:
		return {}
	var grid := PackedFloat32Array()
	grid.resize(gn * gn)
	for j_g in range(gn):
		var gz := -ghalf + float(j_g) * gcell
		for i_g in range(gn):
			var gx := -ghalf + float(i_g) * gcell
			var idx := j_g * gn + i_g
			var q := raw.decode_s16(idx * 2)
			var hv := 0.0 if q == -32768 else float(q) * 0.1
			# Depress terrain under the walk-in xa_ice_cave cavern floor & sacred spring pool (x in [-10, 10], z in [16, 36])
			# while keeping z=12 (-0.2 m) flush at the cavern mouth threshold and mountain flanks rising outside x = +-12 m.
			if absf(gx) <= 10.0 and gz >= 16.0 and gz <= 36.0:
				hv = minf(hv, -0.85)
			grid[idx] = hv

	var cut_cell := 20.0
	var mn := int(round(2.0 * ghalf / cut_cell)) + 1
	var mask := PackedFloat32Array()
	mask.resize(mn * mn)
	for j in range(mn):
		var lz := -ghalf + float(j) * cut_cell
		for i in range(mn):
			var lx := -ghalf + float(i) * cut_cell
			var d := Vector2(lx / 62.0, (lz - 8.0) / 76.0).length()
			var w := 1.0 - smoothstep(0.76, 1.55, d)
			var edge := 1.0 - smoothstep(ghalf - 44.0, ghalf - 8.0, maxf(absf(lx), absf(lz)))
			mask[j * mn + i] = w * edge

	var bx := Rect2(origin_sc, Vector2.ZERO)
	for sx: float in [-ghalf, ghalf]:
		for sz: float in [-ghalf, ghalf]:
			var p3 := xf * Vector3(sx, 0.0, sz)
			bx = bx.expand(Vector2(p3.x, p3.z))

	return {
		"key": "caves_of_ice",
		"pin": origin_sc,
		"rot": rot_rad + PI,
		"c0": 0.0,
		"c1": 0.0,
		"level": datum_y,
		"grid": grid,
		"gn": gn,
		"gcell": gcell,
		"ghalf": ghalf,
		"mn": mn,
		"mask": mask,
		"box": bx,
	}


## Relocate the entire Caves of Ice unit to a new sphere pin at runtime (re-orienting uphill, updating town_cuts, and remounting)
func relocate_to_sphere(new_pin_sphere: Vector2) -> void:
	var was_mounted := node != null
	if node != null:
		node.free()
		node = null
		town = null
	# Strip old cut record before sampling natural ground at new pin
	var existing: Array = []
	for r_v: Variant in (region.get("town_cuts") as Array):
		var r: Dictionary = r_v
		if str(r.get("key", "")) != "caves_of_ice":
			existing.append(r)
	region.call("set_town_cuts", existing)
	var fr: Dictionary = laid.get("frame", {})
	_configure_pin(new_pin_sphere, bool(fr.get("auto_orient_uphill", true)), float(fr.get("rot_rad", 0.0)))
	if not cut_record.is_empty():
		existing.append(cut_record)
		region.call("set_town_cuts", existing)
	if was_mounted:
		mount_now()


func _stamp_scene(p: Vector2) -> void:
	keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))] = true


func _town_to_scene2(x: float, z: float) -> Vector2:
	var s := xf * Vector3(x, 0.0, z)
	return Vector2(s.x, s.z)


func _bin_keep() -> void:
	if laid.is_empty():
		return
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
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var half := float(w.get("w", 4.5)) * 0.5 + WAY_PAD
		var pts: Array = w.get("pts", [])
		for k in range(1, pts.size()):
			var a := Vector2(float(pts[k - 1][0]), float(pts[k - 1][1]))
			var b := Vector2(float(pts[k][0]), float(pts[k][1]))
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
		return xf * Vector3(0.0, datum_y, 8.0)
	var hxf := holder.global_transform if holder.is_inside_tree() else holder.transform
	return hxf * (xf * Vector3(0.0, datum_y, 8.0))


func distance_to(cam_global: Vector3) -> float:
	if holder == null or not holder.is_inside_tree():
		return INF
	return centre_global().distance_to(cam_global)


func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree() or laid.is_empty():
		return
	var d := distance_to(cam_global)
	if node != null and d > drop_r:
		if _task >= 0:
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_job = {}
		node.queue_free()
		node = null
		town = null
		stats["dropped"] += 1
		return
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_finish()
	if not auto or node != null or _failed:
		return
	if _city == null and not _warm_failed and d < maxf(mount_r * WARM_K, warm_r):
		_job = {"warm": true, "t0": Time.get_ticks_msec()}
		_task = WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "caves of ice kit pack")
		return
	if d < mount_r:
		_job = _new_build_job()
		_task = WorkerThreadPool.add_task(_build_worker.bind(_job), false, "caves of ice sanctuary")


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
		var T0 := XaCavesOfIceTown.new()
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
	nd.name = "CavesOfIceSanctuary"
	nd.transform = xf
	return {"node": nd, "t0": Time.get_ticks_msec()}


func _warm_worker(J: Dictionary) -> void:
	var T0 := XaCavesOfIceTown.new()
	if not T0.load_data():
		return
	J["city"] = T0.new_city()


func _build_worker(J: Dictionary) -> void:
	var T := XaCavesOfIceTown.new()
	if not T.load_data():
		return
	T.datum_m = datum_y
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
		push_warning("xa_caves_of_ice_mount: Caves of Ice sanctuary did not build")
		_job = {}
		return
	node = _job["node"] as Node3D
	town = _job["town"] as RefCounted
	XaCavesOfIceTown.add_lamp_lights(node, laid, Callable(self, "height_in_town_frame"))
	holder.add_child(node)
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(_job["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	_job = {}
