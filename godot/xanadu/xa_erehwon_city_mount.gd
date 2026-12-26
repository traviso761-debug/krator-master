extends RefCounted
## Erehwon City (`s57bkv9741`, Grand Capital of the Sultanate of Xanadu, pop. 35,000)
## mounted in the Xanadu Sphere open world (`res://xanadu_open.tscn --drawn`):
##   - Registers Erehwon City's `XsLakeMount`-compatible `town_cut` record (`town-ground.f32`) onto
##     `XaRegionGround` so the Pleasure Dome of the Bay Islet, Lake Gate Harbour Quays, Lower Char-Bagh
##     Basin, Mid-Bluff Grand Bath & Grand Temple Terrace, Two-Flight Golden Way, Walled Citadel Plateau,
##     Prison Rock-Cut Spur, and Alph Meltwater Channel blend seamlessly into the open-world terrain;
##   - Stamps all lots, 8 m Public & Temple Gardens, ways, and organic hillside focal squares into
##     `flora.trail_bins` (`keep_plants`);
##   - Warms kit GLBs ahead and builds `ErehwonCity` on a serialized `WorkerThreadPool` task.

const XaErehwonCityTown := preload("res://xanadu/xa_erehwon_city_town.gd")
const CdPlace := preload("res://citadel/cd_place.gd")

const LAID_PATH := "res://data/erehwon-city/town-laid.json"
const GROUND_META_PATH := "res://data/erehwon-city/town-ground.json"
const GROUND_BIN_PATH := "res://data/erehwon-city/town-ground.bin"
const TABLE_ID := "s57bkv9741"
const KEEP_BIN := 4.0
const LOT_PAD := 2.4
const WAY_PAD := 1.2
const WARM_K := 1.8

var region: RefCounted = null
var holder: Node3D = null
var laid: Dictionary = {}
var ground_meta: Dictionary = {}
var origin_sc := Vector2.ZERO
var xf := Transform3D.IDENTITY
var centre_local := Vector3(0.0, -490.0, 200.0)
var mount_r := 7500.0
var drop_r := 13000.0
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


func setup(p_region: RefCounted, p_holder: Node3D, table: Array) -> bool:
	region = p_region
	holder = p_holder
	if region == null or holder == null or not FileAccess.file_exists(LAID_PATH) or not FileAccess.file_exists(GROUND_META_PATH):
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAID_PATH))
	var gdoc: Variant = JSON.parse_string(FileAccess.get_file_as_string(GROUND_META_PATH))
	if not (doc is Dictionary) or not (gdoc is Dictionary):
		return false
	laid = CdPlace.trim(doc as Dictionary) if CdPlace.on() else doc as Dictionary      # (--citadel: without the old palace)
	ground_meta = gdoc as Dictionary
	var fr: Dictionary = laid.get("frame", {})
	var os_sp: Array = fr.get("origin_sphere", [-238000.0, -64200.0])
	origin_sc = region.call("sphere_to_scene", float(os_sp[0]), float(os_sp[1]))
	var rot := float(fr.get("rot_rad", 0.0))
	xf = Transform3D(Basis(Vector3.UP, rot), Vector3(origin_sc.x, 0.0, origin_sc.y))

	for r_v: Variant in table:
		var r: Dictionary = r_v
		if str(r.get("id", "")) == TABLE_ID:
			mount_r = maxf(mount_r, float(r.get("mount_r", mount_r)))
			drop_r = maxf(drop_r, float(r.get("drop_r", drop_r)))
			break

	cut_record = _build_cut_record(rot)
	XaErehwonCityTown.warm_materials()
	return true


func _build_cut_record(rot: float) -> Dictionary:
	if not FileAccess.file_exists(GROUND_BIN_PATH):
		return {}
	var gn := int(ground_meta.get("nx", 801))
	var gcell := float(ground_meta.get("step", 4.0))
	var ghalf := float(ground_meta.get("half", 1600.0))
	var level := float(ground_meta.get("lake_level_m", -520.0))
	var raw := FileAccess.get_file_as_bytes(GROUND_BIN_PATH)
	if raw.size() < gn * gn * 2:
		return {}
	var grid := PackedFloat32Array()
	grid.resize(gn * gn)
	for idx in range(gn * gn):
		var q := raw.decode_s16(idx * 2)
		grid[idx] = 0.0 if q == -32768 else float(q) * 0.1

	var cut_cell := 20.0
	var mn := int(round(2.0 * ghalf / cut_cell)) + 1
	var mask := PackedFloat32Array()
	mask.resize(mn * mn)
	for j in range(mn):
		var lz := -ghalf + float(j) * cut_cell
		for i in range(mn):
			var lx := -ghalf + float(i) * cut_cell
			# Full weight across urban amphitheatre + Pleasure Dome Bay Islet (-20, -560) + East Lighthouse Headland,
			# smoothly easing into uncut open-world caldera flanks by 1,280..1,560 m
			var d_city := Vector2(lx / 1180.0, (lz - 260.0) / 1020.0).length()
			var d_isl := Vector2((lx + 20.0) / 170.0, (lz + 560.0) / 150.0).length()
			var w := maxf(1.0 - smoothstep(0.84, 1.24, d_city), 1.0 - smoothstep(0.75, 1.35, d_isl))
			var edge := 1.0 - smoothstep(ghalf - 240.0, ghalf - 24.0, maxf(absf(lx), absf(lz)))
			mask[j * mn + i] = w * edge

	var bx := Rect2(origin_sc, Vector2.ZERO)
	for sx: float in [-ghalf, ghalf]:
		for sz: float in [-ghalf, ghalf]:
			var p3 := xf * Vector3(sx, 0.0, sz)
			bx = bx.expand(Vector2(p3.x, p3.z))

	return {
		"key": "erehwon_city",
		"pin": origin_sc,
		"rot": rot + PI,
		"c0": 0.0,
		"c1": 0.0,
		"level": level,
		"grid": grid,
		"gn": gn,
		"gcell": gcell,
		"ghalf": ghalf,
		"mn": mn,
		"mask": mask,
		"box": bx,
	}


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
		var pad := 1.2 if bool(L.get("garden", false)) else LOT_PAD
		var w := float(L.get("w", 8.0)) + 2.0 * pad
		var d := float(L.get("d", 8.0)) + 2.0 * pad
		var u := -w * 0.5
		while u <= w * 0.5 + 0.01:
			var v := -d * 0.5
			while v <= d * 0.5 + 0.01:
				_stamp_scene(_town_to_scene2(lx + u * ca + v * sa, lz - u * sa + v * ca))
				v += KEEP_BIN * 0.5
			u += KEEP_BIN * 0.5
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var half := float(w.get("w", 6.0)) * 0.5 + WAY_PAD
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
	for fs_v: Variant in (laid.get("focal_squares", []) as Array):
		var fs: Dictionary = fs_v
		var cx := float(fs["cx"])
		var cz := float(fs["cz"])
		var r := float(fs.get("r", 24.0)) + 3.0
		var dx := -r
		while dx <= r + 0.01:
			var dz := -r
			while dz <= r + 0.01:
				if dx * dx + dz * dz <= r * r:
					_stamp_scene(_town_to_scene2(cx + dx, cz + dz))
				dz += KEEP_BIN * 0.5
			dx += KEEP_BIN * 0.5


func keep_plants(flora: Object) -> void:
	if flora == null or laid.is_empty():
		return
	if keep_bins.is_empty():
		_bin_keep()
	stats["keep_bins"] = keep_bins.size()
	var tb: Dictionary = flora.get("trail_bins")
	tb.merge(keep_bins)


## the town's ways in the scene frame (the road grade's: krator/kroad_grade.gd, xanadu_open.gd)
func ways_scene() -> Array:
	var out: Array = []
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = (w_v as Dictionary).duplicate()
		var pts: Array = []
		for p_v: Variant in (w.get("pts", []) as Array):
			var s := _town_to_scene2(float((p_v as Array)[0]), float((p_v as Array)[1]))
			pts.append([s.x, s.y])
		w["pts"] = pts
		out.append(w)
	return out


## the building lots' footprints in the scene's frame, as the road grade keeps them (krator/kroad_grade.gd: {c, ax, az},
## a centre and two half-axes; gardens left out)
func lots_scene() -> Array:
	var out: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if bool(L.get("garden", false)) or str(L.get("kind", "")) == "garden":
			continue
		var ry := float(L.get("ry", 0.0))
		var c := Vector2(float(L["x"]), float(L["z"]))
		var ax := Vector2(cos(ry), -sin(ry)) * float(L.get("w", 4.0)) * 0.5
		var az := Vector2(sin(ry), cos(ry)) * float(L.get("d", 4.0)) * 0.5
		var cs := _town_to_scene2(c.x, c.y)
		out.append({"c": cs, "ax": _town_to_scene2(c.x + ax.x, c.y + ax.y) - cs, "az": _town_to_scene2(c.x + az.x, c.y + az.y) - cs})
	return out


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
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_finish()
	if not auto or node != null or _failed:
		return
	if _city == null and not _warm_failed and d < maxf(mount_r * WARM_K, warm_r):
		_job = {"warm": true, "t0": Time.get_ticks_msec()}
		_task = WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "erehwon city kit pack")
		return
	if d < mount_r:
		_job = _new_build_job()
		_task = WorkerThreadPool.add_task(_build_worker.bind(_job), false, "erehwon city")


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
		var T0 := XaErehwonCityTown.new()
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
	nd.name = "ErehwonCity"
	nd.transform = xf
	return {"node": nd, "t0": Time.get_ticks_msec()}


func _warm_worker(J: Dictionary) -> void:
	var T0 := XaErehwonCityTown.new()
	if not T0.load_data():
		return
	J["city"] = T0.new_city()


func _build_worker(J: Dictionary) -> void:
	var T := XaErehwonCityTown.new()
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
		push_warning("xa_erehwon_city_mount: Erehwon City did not build")
		_job = {}
		return
	node = _job["node"] as Node3D
	town = _job["town"] as RefCounted
	XaErehwonCityTown.add_lamp_lights(node, laid, Callable(self, "height_in_town_frame"), 28)
	holder.add_child(node)
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(_job["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	_job = {}
