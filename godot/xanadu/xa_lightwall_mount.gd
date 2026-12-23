extends RefCounted
## Lāitwāl (`slaitwal0001`, pop. ~5,000) mounted on the Xanadu Sphere open world (`res://xanadu_open.tscn --drawn`),
## following `xa_pher_mount.gd` and `xa_south_sites_mount.gd`:
##   - Loads the full HTML export (`res://data/lightwall/town-{laid.json,ground.json,ground.bin}` built by
##     `settlements/lightwall/world/lay_town.js`);
##   - Registers a `XsLakeMount`-compatible `cut_record` (bench, 4-band Glazier terrace shelf, east spur,
##     and carved local Sinter Lake cove basin) before terrain chunks build;
##   - Keeps `XaFlora` / `MeadowSward` off all lots, streets, wall bands, agricultural fields, and cove water;
##   - Builds on a serialized `WorkerThreadPool` task within `mount_r` (`6,500 m`), drops cleanly past `drop_r` (`11,500 m`).

const KWorkers := preload("res://krator/kworkers.gd")
const XaLightwallTown := preload("res://xanadu/xa_lightwall_town.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")

const LAID_PATH := "res://data/lightwall/town-laid.json"
const GROUND_JSON := "res://data/lightwall/town-ground.json"
const GROUND_BIN := "res://data/lightwall/town-ground.bin"
const TABLE_ID := "slaitwal0001"
const KEEP_BIN := 4.0
const WARM_K := 2.0
const COVE_ID := "xd.laitwal.cove"
const COVE_ORIGIN_SPHERE := Vector2(-217592.7, -50414.3)
const COVE_DATUM_M := -112.0
const COVE_WATER_Y_REL := -0.2
const COVE_OFFSET := Vector2(0.0, 655.0)
const COVE_A := 960.0
const COVE_B := 225.0
const COVE_DEPTH := 5.5
const COVE_SEED := 2.4


## Register Lāitwāl's Sinter Lake cove as a native organic `xa_region_ground` lake
## BEFORE `carve_rivers()`, so `stream_runs()` breaks `xd.river.18` cleanly at the
## curved shore and `_update_water()` draws the animated lake shader with zero square edges.
static func register_cove(p_region: RefCounted) -> Dictionary:
	if p_region == null:
		return {}
	var os := COVE_ORIGIN_SPHERE
	var datum := COVE_DATUM_M
	var w_rel := COVE_WATER_Y_REL
	var cc := COVE_OFFSET
	var a := COVE_A
	var b := COVE_B
	var depth := COVE_DEPTH
	var seed := COVE_SEED
	if FileAccess.file_exists(LAID_PATH):
		var doc_v: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAID_PATH))
		if doc_v is Dictionary:
			var doc: Dictionary = doc_v
			var fr: Dictionary = doc.get("frame", {})
			var os_a: Array = fr.get("origin_sphere", [])
			if os_a.size() >= 2:
				os = Vector2(float(os_a[0]), float(os_a[1]))
			datum = float(fr.get("datum_m", datum))
			w_rel = float(fr.get("lake_y_rel", w_rel))
			var cv: Dictionary = doc.get("cove", {})
			var cl: Array = cv.get("center_local", [])
			if cl.size() >= 2:
				cc = Vector2(float(cl[0]), float(cl[1]))
			a = float(cv.get("a", a))
			b = float(cv.get("b", b))
			depth = float(cv.get("depth", depth))
			seed = float(cv.get("seed", seed))
	var sc: Vector2 = p_region.call("sphere_to_scene", os.x, os.y)
	var cove_c := sc + cc
	var level := datum + w_rel
	p_region.call("_add_lake_carve", cove_c, Vector2(1.0, 0.0), a, b, level, depth, seed)
	var box := [cove_c.x - 1350.0, sc.y + 408.0, cove_c.x + 1350.0, cove_c.y + 420.0]
	p_region.call("add_laguna", COVE_ID, level, box)
	if p_region.has_method("_shore_index"):
		p_region.call("_shore_index")
	return {
		"id": COVE_ID,
		"center": [cove_c.x, cove_c.y],
		"a": a,
		"b": b,
		"level": level,
		"depth": depth,
		"seed": seed,
		"box": box,
	}

var region: RefCounted = null
var holder: Node3D = null
var laid: Dictionary = {}
var seat_sc := Vector2.ZERO
var xf := Transform3D.IDENTITY
var datum_m := -112.0
var centre_local := Vector3(0.0, -104.0, 20.0)
var mount_r := 6500.0
var drop_r := 11500.0
var warm_r := 0.0

var town: RefCounted = null
var node: Node3D = null
var keep_bins := {}
var cut_record: Dictionary = {}
var auto := DisplayServer.get_name() != "headless"
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "keep_bins": 0}

var _city: KratorMultikitCity = null
var _all_proto_lots: Array = []
var _task := -1
var _warm_failed := false
var _failed := false
var _job: Dictionary = {}


func setup(p_region: RefCounted, p_holder: Node3D, table: Array = []) -> bool:
	region = p_region
	holder = p_holder
	if region == null or holder == null or not FileAccess.file_exists(LAID_PATH):
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAID_PATH))
	if not (doc is Dictionary):
		return false
	laid = doc as Dictionary
	var fr: Dictionary = laid.get("frame", {})
	var os: Array = fr.get("origin_sphere", [-217592.7, -50414.3])
	seat_sc = region.call("sphere_to_scene", float(os[0]), float(os[1]))
	datum_m = float(fr.get("datum_m", -112.0))
	var rot := float(fr.get("rot_rad", 0.0))
	xf = Transform3D(Basis(Vector3.UP, rot), Vector3(seat_sc.x, 0.0, seat_sc.y))
	var cl: Array = fr.get("centre_local", [0.0, datum_m + 8.0, 20.0])
	centre_local = Vector3(float(cl[0]), float(cl[1]), float(cl[2]))
	mount_r = float(fr.get("mount_r", mount_r))
	drop_r = float(fr.get("drop_r", drop_r))

	for r_v: Variant in table:
		var r: Dictionary = r_v
		if str(r.get("id", "")) == TABLE_ID:
			mount_r = maxf(mount_r, float(r.get("mount_r", mount_r)))
			drop_r = maxf(drop_r, float(r.get("drop_r", drop_r)))
			break

	var tmp := XaLightwallTown.new()
	if tmp.load_data():
		_all_proto_lots = tmp.all_proto_lots()
	cut_record = _build_cut_record()
	XaLightwallTown.warm_materials()
	stats["lots"] = (laid.get("lots", []) as Array).size()
	stats["fields"] = (laid.get("fields", []) as Array).size()
	stats["cut_ok"] = not cut_record.is_empty()
	return true


## Pack rectangular town-ground.{json,bin} (x: -1120..1120, z: -440..720) into a square
## `XsLakeMount.cut_h`-compatible record (ghalf = 1120, gn = 561, gcell = 4.0).
func _build_cut_record() -> Dictionary:
	if not FileAccess.file_exists(GROUND_JSON) or not FileAccess.file_exists(GROUND_BIN):
		return {}
	var gm_v: Variant = JSON.parse_string(FileAccess.get_file_as_string(GROUND_JSON))
	if not (gm_v is Dictionary):
		return {}
	var gm: Dictionary = gm_v
	var src_nx := int(gm.get("nx", 0))
	var src_nz := int(gm.get("nz", 0))
	var src_x0 := float(gm.get("x0", -1120.0))
	var src_z0 := float(gm.get("z0", -440.0))
	var src_z1 := float(gm.get("z1", 720.0))
	var gcell := float(gm.get("step", 4.0))
	var raw := FileAccess.get_file_as_bytes(GROUND_BIN)
	if src_nx <= 1 or src_nz <= 1 or raw.size() < src_nx * src_nz * 2:
		return {}

	var ghalf := 1120.0
	var gn := int(round(2.0 * ghalf / gcell)) + 1
	var grid := PackedFloat32Array()
	grid.resize(gn * gn)
	for j in range(gn):
		var lz := -ghalf + float(j) * gcell
		if lz < src_z0 or lz > src_z1:
			continue
		var sj := clampi(int(round((lz - src_z0) / gcell)), 0, src_nz - 1)
		for i in range(gn):
			var si := clampi(i, 0, src_nx - 1)
			var q := raw.decode_s16((sj * src_nx + si) * 2)
			grid[j * gn + i] = 0.0 if q == -32768 else float(q) * 0.1

	var cut_cell := 20.0
	var mn := int(round(2.0 * ghalf / cut_cell)) + 1
	var mask := PackedFloat32Array()
	mask.resize(mn * mn)
	for j in range(mn):
		var lz := -ghalf + float(j) * cut_cell
		var wz := smoothstep(src_z0 + 8.0, src_z0 + 75.0, lz) * (1.0 - smoothstep(src_z1 - 65.0, src_z1 - 8.0, lz))
		for i in range(mn):
			var lx := -ghalf + float(i) * cut_cell
			var wx := 1.0 - smoothstep(ghalf - 90.0, ghalf - 8.0, absf(lx))
			mask[j * mn + i] = clampf(wx * wz, 0.0, 1.0)

	var bx := Rect2(seat_sc - Vector2(ghalf, ghalf), Vector2(ghalf * 2.0, ghalf * 2.0))
	return {
		"key": "lightwall_full",
		"pin": seat_sc,
		"rot": PI,
		"c0": 0.0,
		"c1": 0.0,
		"level": datum_m,
		"grid": grid,
		"gn": gn,
		"gcell": gcell,
		"ghalf": ghalf,
		"mn": mn,
		"mask": mask,
		"box": bx,
	}


func all_proto_lots() -> Array:
	return _all_proto_lots


func keep_plants(flora: Object) -> void:
	if flora == null or laid.is_empty():
		return
	if keep_bins.is_empty():
		# Suppress wild flora over the town bench, fields, 4-band Glazier wall & harbor front only;
		# the organic south/east/west cove shorelines stay natural and `lake_at` keeps trees out of water.
		var x := -1000.0
		while x <= 1000.0:
			var z := -330.0
			while z <= 440.0:
				var p := xf * Vector3(x, 0.0, z)
				keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.z / KEEP_BIN))] = true
				z += KEEP_BIN
			x += KEEP_BIN
	stats["keep_bins"] = keep_bins.size()
	var tb: Dictionary = flora.get("trail_bins")
	tb.merge(keep_bins)


func _height_fn() -> Callable:
	var xf_l := xf
	var rg := region
	return func(x: float, z: float) -> float:
		var s := xf_l * Vector3(x, 0.0, z)
		return float(rg.call("height_at", s.x, s.z))


func _centre_global() -> Vector3:
	if holder == null:
		return xf * centre_local
	var hxf := holder.global_transform if holder.is_inside_tree() else holder.transform
	return hxf * (xf * centre_local)


func distance_to(cam_global: Vector3) -> float:
	if holder == null or not holder.is_inside_tree():
		return INF
	return _centre_global().distance_to(cam_global)


func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree() or laid.is_empty():
		return
	var d := _centre_global().distance_to(cam_global)
	if node != null and d > drop_r:
		if _task >= 0:
			WorkerThreadPool.wait_for_task_completion(_task)
			_task = -1
			_job = {}
		node.queue_free()
		node = null
		town = null
		stats["dropped"] = int(stats["dropped"]) + 1
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_finish()
	if not auto or _failed or node != null:
		return
	if _city == null and not _warm_failed and d < maxf(mount_r * WARM_K, warm_r):
		_job = {"warm": true, "t0": Time.get_ticks_msec()}
		_task = WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "lightwall kit pack")
		return
	if d < mount_r:
		var nd := Node3D.new()
		nd.name = "LaitwalTown"
		nd.transform = xf
		_job = {"node": nd, "t0": Time.get_ticks_msec()}
		_task = WorkerThreadPool.add_task(_build_worker.bind(_job), false, "lightwall town")


func _make_city() -> KratorMultikitCity:
	var c := XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), _all_proto_lots)
	# Lāitwāl spans ~2 km; raising chunk_m from 96 -> 320 cuts overview MultiMesh draw calls ~5-8x
	# strictly on Lāitwāl's own city instance without touching any other town.
	c.chunk_m = 320.0
	return c


func mount_now() -> void:
	if holder == null or laid.is_empty():
		return
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_finish()
	if node != null:
		return
	if _city == null:
		_city = _make_city()
	var nd := Node3D.new()
	nd.name = "LaitwalTown"
	nd.transform = xf
	_job = {"node": nd, "t0": Time.get_ticks_msec()}
	_build_worker(_job)
	_finish()


func _warm_worker(J: Dictionary) -> void:
	J["city"] = _make_city()


func _build_worker(J: Dictionary) -> void:
	var T := XaLightwallTown.new()
	if not T.load_data():
		return
	if _city == null:
		_city = _make_city()
	T.build(J["node"] as Node3D, _city, _height_fn())
	J["town"] = T


func _finish() -> void:
	if _job.is_empty():
		return
	if bool(_job.get("warm", false)):
		_city = _job.get("city")
		if _city == null:
			_warm_failed = true
			stats["failed"] = int(stats["failed"]) + 1
		else:
			stats["warm_ms"] = Time.get_ticks_msec() - int(_job["t0"])
		_job = {}
		return
	if _job.get("town") == null:
		_failed = true
		stats["failed"] = int(stats["failed"]) + 1
		push_warning("xa_lightwall_mount: Laitwal did not build")
		_job = {}
		return
	node = _job["node"] as Node3D
	town = _job["town"] as RefCounted
	XaLightwallTown.add_lamp_lights(node, laid, _height_fn())
	holder.add_child(node)
	stats["mounted"] = int(stats["mounted"]) + 1
	stats["build_ms"] = Time.get_ticks_msec() - int(_job["t0"])
	stats["built"] = (town.get("stats") as Dictionary).duplicate()
	print("xa_lightwall_mount: Laitwal mounted in %d ms: %s" % [int(stats["build_ms"]), str(stats["built"])])
	_job = {}
