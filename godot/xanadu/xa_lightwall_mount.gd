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
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const XaLightwallTown := preload("res://xanadu/xa_lightwall_town.gd")
const PlacedLightwallSim := preload("res://xanadu/xa_placed_lightwall_sim.gd")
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
const SIM_ON_WORKER := ["climate", "nav", "lots", "gathering", "people_open", "depots", "containers_open",
	"containers", "keeps", "people", "posts", "seats", "stocks", "accounts", "ledger", "clock", "supply", "warm"]
const FLOORS := ["PlinthColliders", "LaitwalAssayFloor"]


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
var sim: Node3D = null
var crowd: Node3D = null
var people: Node3D = null
var keep_bins := {}
var cut_record: Dictionary = {}
var auto := DisplayServer.get_name() != "headless"
var with_sim := not OS.get_cmdline_user_args().has("--no-lightwall-sim")
var with_crowd := DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--no-crowd")
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "keep_bins": 0}

var _city: KratorMultikitCity = null
var _all_proto_lots: Array = []
var _task := -1
var _dress := -1
var _sim_new: Node3D = null
var _sim_steps: Array = []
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

	_all_proto_lots.clear()
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		L["y"] = datum_m + float(L.get("y", 0.0))
		if L.has("base"):
			L["base"] = datum_m + float(L["base"])
		_all_proto_lots.append(L)
	for b_v: Variant in (laid.get("boats", []) as Array):
		var b: Dictionary = (b_v as Dictionary).duplicate()
		b["y"] = datum_m + float(b.get("y", -0.16))
		if not b.has("kit"):
			b["kit"] = "xanadu"
		_all_proto_lots.append(b)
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
	var lw_ck := ""
	if KBuildCache.enabled():
		lw_ck = KBuildCache.key(["xa_lightwall_cut_v1", seat_sc, datum_m, KBuildCache.file_hash(GROUND_BIN), KBuildCache.file_hash(GROUND_JSON), KBuildCache.file_hash("res://xanadu/xa_lightwall_mount.gd")], ["res://krator/kbuild_cache.gd"])
		var cr := KBuildCache.load_entry("xa_lightwall_cut", lw_ck)
		if cr != null and cr.has_meta("d") and cr.get_meta("d") is Dictionary:
			return cr.get_meta("d")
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
	var rec_out := {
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
	if lw_ck != "":
		var sr := Resource.new()
		sr.set_meta("d", rec_out)
		KBuildCache.save_entry("xa_lightwall_cut", lw_ck, sr)
	return rec_out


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


func height_in_town_frame(x: float, z: float) -> float:
	if region == null:
		return float(town.call("height_at", x, z)) if town != null else datum_m
	var s := xf * Vector3(x, 0.0, z)
	return float(region.call("height_at", s.x, s.z))


func _height_fn() -> Callable:
	return Callable(self, "height_in_town_frame")


func _centre_global() -> Vector3:
	if holder == null:
		return xf * centre_local
	var hxf := holder.global_transform if holder.is_inside_tree() else holder.transform
	return hxf * (xf * centre_local)


func distance_to(cam_global: Vector3) -> float:
	if holder == null or not holder.is_inside_tree():
		return INF
	return _centre_global().distance_to(cam_global)


func is_busy() -> bool:
	return _task >= 0 or _sim_steps.size() > 1


func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree() or laid.is_empty():
		return
	var d := _centre_global().distance_to(cam_global)
	if node != null and is_instance_valid(node):
		_update_interior_cull(cam_global)
	if node != null and d > drop_r:
		if _task >= 0:
			KWorkers.join(_task)
			_task = -1
			_job = {}
		node.queue_free()
		node = null
		town = null
		stats["dropped"] = int(stats["dropped"]) + 1
		_sim_awake(false)
		return
	if _task < 0 and not _sim_steps.is_empty():
		_run_sim_steps(1)
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		KWorkers.join(_task)
		_task = -1
		_finish()
	if not auto or _failed or node != null:
		return
	if _city == null and not _warm_failed and d < maxf(mount_r * WARM_K, warm_r):
		_job = {"warm": true, "t0": Time.get_ticks_msec()}
		_task = KWorkers.track(WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "lightwall kit pack"), "lightwall kit pack")
		return
	if d < mount_r:
		var nd := Node3D.new()
		nd.name = "LaitwalTown"
		nd.transform = xf
		_job = {"node": nd, "t0": Time.get_ticks_msec()}
		_task = KWorkers.track(WorkerThreadPool.add_task(_build_worker.bind(_job), false, "lightwall town"), "lightwall town")


func _make_city() -> KratorMultikitCity:
	return XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), _all_proto_lots)


func _update_interior_cull(cam_global: Vector3) -> void:
	var hi := node.get_node_or_null("LaitwalHeroInteriors") as Node3D
	if hi == null or not hi.has_meta("cull_origin"):
		return
	if OS.get_cmdline_user_args().has("--no-city-hlod"):
		if not hi.visible:
			hi.visible = true
			hi.set_meta("cull_near", true)
		return
	var near := bool(hi.get_meta("cull_near", true))
	var d_hi := (node.global_transform * (hi.get_meta("cull_origin") as Vector3)).distance_to(cam_global)
	var want := d_hi < (130.0 if near else 112.0)
	if want != near:
		hi.set_meta("cull_near", want)
		hi.visible = want


func mount_now() -> void:
	if holder == null or laid.is_empty():
		return
	if node != null:
		_sim_now()
		return
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		_finish()
		if node != null:
			_sim_now()
			return
	if _city == null:
		_city = _make_city()
	var nd := Node3D.new()
	nd.name = "LaitwalTown"
	nd.transform = xf
	_job = {"node": nd, "t0": Time.get_ticks_msec()}
	_build_worker(_job)
	_finish()
	_sim_now()


func _warm_worker(J: Dictionary) -> void:
	J["city"] = _make_city()


func _build_worker(J: Dictionary) -> void:
	var T := XaLightwallTown.new()
	if not T.load_data():
		return
	if _city == null:
		_city = _make_city()
	var prev_chunk := _city.chunk_m
	_city.chunk_m = 320.0
	T.build(J["node"] as Node3D, _city, _height_fn())
	_city.chunk_m = prev_chunk
	J["town"] = T


func _finish() -> void:
	if _job.is_empty():
		return
	if bool(_job.get("sim", false)):
		stats["sim_worker_ms"] = Time.get_ticks_msec() - int(_job["t0"])
		_job = {}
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
	var J := _job
	_job = {}
	node = J["node"] as Node3D
	town = J["town"] as RefCounted
	XaLightwallTown.add_lamp_lights(node, laid, _height_fn())
	holder.add_child(node)
	stats["mounted"] = int(stats["mounted"]) + 1
	stats["build_ms"] = Time.get_ticks_msec() - int(J["t0"])
	stats["built"] = (town.get("stats") as Dictionary).duplicate()
	print("xa_lightwall_mount: Laitwal mounted in %d ms: %s" % [int(stats["build_ms"]), str(stats["built"])])
	if with_sim:
		if people == null:
			_start_sim()
		else:
			_sim_awake(true)


func _start_sim() -> void:
	people = Node3D.new()
	people.name = "LightwallPeople"
	people.transform = xf
	holder.add_child(people)
	var cr: Node3D = null
	if with_crowd and KratorSimCrowd.has_character_pieces():
		cr = KratorSimCrowd.new()
		cr.name = "LightwallSimCrowd"
		cr.set("mode", "lightwall")
		cr.set("ground_fn", Callable(self, "height_in_town_frame"))
		cr.set("cloth_hero_dist", 0.0)
	_sim_new = PlacedLightwallSim.new()
	_sim_new.name = "LightwallSim"
	_sim_new.set("budget_ms", PlacedLightwallSim.TICK_MS)
	var day := 30.0
	var hour := 9.5
	var host := holder.get_parent()
	while host != null and not ("sky" in host and host.get("sky") != null):
		host = host.get_parent()
	if host != null:
		day = float((host.get("sky") as Object).get("day"))
		hour = float((host.get("sky") as Object).get("hour"))
		if host.has_method("open_nearest_town_trade") and _sim_new.has_signal("trade_requested"):
			var h_ref := host
			var s_ref := _sim_new
			_sim_new.connect("trade_requested", func(_pid: String) -> void: h_ref.call("open_nearest_town_trade", s_ref))
	var a: Array = PlacedLightwallSim.adapt(laid, Callable(self, "height_in_town_frame"))
	var on_worker: Array = []
	for st: Array in _sim_new.call("setup_steps", a[0], a[1], day, hour, cr):
		if SIM_ON_WORKER.has(str(st[0])):
			on_worker.append(st)
			continue
		if str(st[0]) == "caravans":
			_sim_steps.append(func() -> void: people.add_child(_sim_new))
		_sim_steps.append(_sim_new.call.bind("run_step", st))
	_sim_steps.append(func() -> void:
		if cr != null:
			people.add_child(cr)
		crowd = cr
		sim = _sim_new
		_sim_new = null
		_tell_floors())
	_job = {"sim": true, "t0": Time.get_ticks_msec()}
	_task = KWorkers.track(WorkerThreadPool.add_task(_sim_worker.bind(_sim_new, on_worker), false, "lightwall city people"), "lightwall city people")
	if cr != null:
		_dress = KWorkers.track(WorkerThreadPool.add_task(KratorSimCrowd.prewarm.bind(_sim_new.call("pool_specs")), false, "lightwall city clothes"), "lightwall city clothes")


func _sim_worker(sm: Node3D, steps: Array) -> void:
	for st: Array in steps:
		sm.call("run_step", st)


func _run_sim_steps(n: int) -> void:
	for _k in range(mini(n, _sim_steps.size())):
		if _sim_steps.size() == 1 and _dress >= 0:
			return
		var t := Time.get_ticks_usec()
		(_sim_steps.pop_front() as Callable).call()
		stats["sim_step_ms_max"] = maxf(float(stats.get("sim_step_ms_max", 0.0)), (Time.get_ticks_usec() - t) / 1000.0)
	if sim != null and _sim_steps.is_empty():
		stats["sim"] = sim.call("city_report")


func _sim_now() -> void:
	if _dress >= 0:
		KWorkers.join(_dress)
		_dress = -1
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		_finish()
	_run_sim_steps(_sim_steps.size())


func _tell_floors() -> void:
	if sim == null or node == null:
		return
	var out := {}
	for b: Node in node.find_children("*", "CollisionObject3D", true, false):
		if not FLOORS.has(str(b.name)):
			out[(b as CollisionObject3D).get_rid()] = true
	if people != null:
		for b2: Node in people.find_children("*", "CollisionObject3D", true, false):
			out[(b2 as CollisionObject3D).get_rid()] = true
	sim.set("not_floor", out)


func _sim_awake(on: bool) -> void:
	if people == null:
		return
	if on:
		_tell_floors()
	people.visible = on
	people.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


func tick(dt: float, day: float, hour: float, cam: Vector3) -> void:
	if _dress >= 0 and KWorkers.pump(_dress):
		KWorkers.join(_dress)
		_dress = -1
	if _dress < 0 and _task < 0 and node != null and _sim_steps.size() == 1:
		_run_sim_steps(1)
	if sim == null or node == null or not is_instance_valid(sim) or not people.visible:
		return
	sim.call("tick_frame", dt, day, hour, people.global_transform.affine_inverse() * cam)
