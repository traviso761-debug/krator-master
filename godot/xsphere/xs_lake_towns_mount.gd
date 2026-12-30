extends RefCounted
## THE LAKE TOWNS MOUNTED IN THE OPEN WORLD (openworld/xanadu-sphere/handoffs/02-SETTLEMENTS.md step 1). Every lake town of
## godot/data/xanadu-lake/towns.json fitted to the ground this world draws (its frame.fit: "drawn" on the drawn world, "xs01" on
## the sphere's ground; tools/fit_lake_town.py --ground drawn|xs01) and in the town table (godot/data/xanadu-sphere/towns.json,
## its tune_key; xanadu_open._load_towns gives its seat in the scene frame, at its drawn point on the drawn world):
##   - THE GROUND: its page ground cut into the world's (krator/xa_region_ground.gd set_town_cuts, xs_lake_mount.gd cut_records)
##     at setup, before the first chunks, so every house stands where the page stands it;
##   - THE KEEP-OUTS: its lots (LOT_PAD round each footprint) and its ways (each carriageway and WAY_PAD) binned into the plants'
##     trail bins (xanadu/xa_flora.gd trail_bins: no tree, cluster or sward blade on them; the sampler and the bushes read the same);
##   - THE BUILD: the lake towns' own builder (xs_lake_town_build.gd, the one xanadu_lake_town.gd runs: the kit's houses, their
##     colliders, the plinths, the ways) on a worker when the camera comes within the row's mount_r, the node built out of the
##     tree in the town's frame and added whole under the anchor (xa_theodiga_mount.gd's pattern: one task at a time), dropped
##     past drop_r. Its ground is the world's carried into the town's frame, so the plinths and the ways stand on what is walked.
## The town's frame in the scene: x_scene = pin + Ry(rot)(R_pi x_town - centre) (xs_lake_mount.gd page_to_offset), heights the
## same (the page's over the lake's level, the world's lake at -520).
## Not here yet: the scene's water craft, its crowd and its gardens' own placer (xs_lake_flora.gd); the world's plants plant
## the ring round a town (xa_flora.gd's garden trees outside the core).

const KWorkers := preload("res://krator/kworkers.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaLakeHarbour := preload("res://xanadu/xa_lake_harbour.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaUpperLakeSim := preload("res://xanadu/xa_upper_lake_sim.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")

const FLOORS := ["SoloPlinths", "PlinthBody"]
const SIM_ON_WORKER := ["nav", "lots", "gathering", "people_open", "depots", "containers_open", "containers", "keeps",
	"people", "posts", "seats", "stocks", "accounts", "goods", "ledger", "clock", "supply", "warm"]

const KEEP_BIN := 4.0       # xa_flora.gd TRAIL_BIN: the bins are its trail bins
const LOT_PAD := 2.8        # metres kept clear round a lot's footprint (covers terrace decks + wall-hugging stone stairs)
const WAY_PAD := 1.0        # and either side of a way's carriageway
## THE PACK WARMED AHEAD (the lake pack is 0.5 GB: GLTFDocument parses it in ~110-140 s, the town's own build ~1 s): the parse
## starts on the worker when the eye comes within WARM_K x a town's mount_r, so the town is built in a second when it reaches
## mount_r. Kept across towns and drops (one parse a session)
const WARM_K := 2.5
## THE STAGED ADD (perf, 2026-12-14): a finished town was added whole under the anchor in one frame: its thousands of
## building and furniture MultiMeshes entering the render server and its 10,000 to 51,000 wall, floor and furniture shapes
## going onto the physics server at once (fps fell to ~2 as the towns popped in; Sanles-Si's add, 23,710 shapes, was a
## 156 ms frame on the RTX, staged its worst frame 33 ms). Now the bare town node goes in first and its parts
## follow a few at a time, STAGE_MS of main thread a frame: the MultiMeshes and meshes one node at a time, the queued shapes
## (xanadu/xa_shape_body.gd) split into one body a STAGE_CELL_M cell, a body at a time. The town counts as mounted (its
## node set) when the last part is in. mount_now (a shot's jump, a test) still adds a town whole.
const STAGE_MS := 4.0
const STAGE_CELL_M := 32.0

var region: RefCounted = null
var holder: Node3D = null            # the anchor: the scene frame
var towns: Array = []                # {key, id, name, town, pin (scene), xf (Transform3D town -> scene), mount_r, drop_r, node}
var cuts: Array = []                 # the cut records set on the region
var keep_bins := {}                  # Vector2i (KEEP_BIN, scene frame) -> true
var auto := DisplayServer.get_name() != "headless"
var with_sim := not OS.get_cmdline_user_args().has("--no-lake-towns-sim") and not OS.get_cmdline_user_args().has("--no-upper-lake-sim")
var with_crowd := DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--no-lake-towns-crowd")
var stats := {"towns": 0, "mounted": 0, "dropped": 0, "failed": 0, "build_ms": {}, "built": {}, "sims": {}}

var _city: KratorMultikitCity = null
var _task := -1
var _dress := -1
var _sim_queue: Array = []
var _warm_failed := false
var _job: Dictionary = {}
var _stage: Dictionary = {}          # the town being added over frames: {T, node, q: [[parent, child]], i, job, t0, frames, max_us}


## the towns of `table` (xanadu_open.towns_table: rows with sx, sz) fitted to `fit`; their cuts set and keep-outs binned
func setup(p_region: RefCounted, p_holder: Node3D, table: Array, fit: String) -> int:
	region = p_region
	holder = p_holder
	var by_key := {}
	for r_v: Variant in table:
		var r: Dictionary = r_v
		if str(r.get("kind", "")) == "lake-town" and r.has("tune_key"):
			by_key[str(r["tune_key"])] = r
	var J: Dictionary = KData.read_json(XsLakeMount.LAKE_TOWNS)
	var pins := {}
	for t_v: Variant in (J.get("towns", []) as Array):
		var t: Dictionary = t_v
		var key := str(t.get("key", ""))
		var fr: Dictionary = t.get("frame", {})
		if not by_key.has(key) or fr.is_empty() or str(fr.get("fit", "")) != fit or (t.get("lots", []) as Array).is_empty():
			continue
		var row: Dictionary = by_key[key]
		var pin := Vector2(float(row["sx"]), float(row["sz"]))
		pins[key] = pin
		var c: Array = fr.get("centre", [0.0, 0.0])
		var xf := Transform3D(Basis(Vector3.UP, float(fr.get("rot", 0.0))), Vector3(pin.x, 0.0, pin.y)) \
			* Transform3D(Basis.IDENTITY, Vector3(-float(c[0]), 0.0, -float(c[1]))) * Transform3D(Basis(Vector3.UP, PI), Vector3.ZERO)
		towns.append({"key": key, "id": str(row["id"]), "name": str(row.get("name", key)), "town": t, "pin": pin, "xf": xf,
			"mount_r": float(row.get("mount_r", 3500.0)), "drop_r": float(row.get("drop_r", 6000.0)), "node": null, "failed": false})
	# the cut: the pins are already the scene's
	cuts = XsLakeMount.cut_records(pins, func(x: float, z: float) -> Vector2: return Vector2(x, z), fit)
	# added to the region's cuts, never replacing them: the dam's town (xanadu/xa_theodiga_mount.gd: its terrace benches and its
	# fields) mounts first, and a replace here dropped its cuts, so the open world's slope stood 7 to 11 m over every terrace
	# house (2026-12-19). A record of this mount's own (a re-setup) is replaced by key
	if not cuts.is_empty():
		var mine := {}
		for r_v: Variant in cuts:
			mine[str((r_v as Dictionary).get("key", ""))] = true
		var all: Array = []
		for r_v: Variant in (region.get("town_cuts") as Array):
			if not mine.has(str((r_v as Dictionary).get("key", ""))):
				all.append(r_v)
		all.append_array(cuts)
		region.call("set_town_cuts", all)
	# the palette read here, on the main thread, before a worker asks it
	XaPbrMaterials.get_palette()
	stats["towns"] = towns.size()
	stats["cuts"] = cuts.size()
	return towns.size()


func _bin_keep(t: Dictionary, pin: Vector2) -> void:
	for e_v: Variant in XsLakeMount.world_lots(t, pin):
		var e: Dictionary = e_v
		var L: Dictionary = e["lot"]
		var w := float(L.get("w", 10.0)) + 2.0 * LOT_PAD
		var d := float(L.get("d", 10.0)) + 2.0 * LOT_PAD
		var p: Vector2 = e["p"]
		_stamp(p)
		var ca := cos(float(e["yaw"]))
		var sa := sin(float(e["yaw"]))
		var u := -w * 0.5
		while u <= w * 0.5 + 0.01:
			var v := -d * 0.5
			while v <= d * 0.5 + 0.01:
				_stamp(p + Vector2(u * ca + v * sa, -u * sa + v * ca))
				v += KEEP_BIN * 0.5
			u += KEEP_BIN * 0.5
	for w_v: Variant in XsLakeMount.world_ways(t, pin):
		var w: Dictionary = w_v
		var half := float(w["w"]) * 0.5 + WAY_PAD
		var pts: Array = w["pts"]
		for k in range(1, pts.size()):
			var a := Vector2(float(pts[k - 1][0]), float(pts[k - 1][1]))
			var b := Vector2(float(pts[k][0]), float(pts[k][1]))
			var dir := (b - a).normalized()
			var nrm := Vector2(-dir.y, dir.x)
			var m := maxi(1, int(ceil(a.distance_to(b) / (KEEP_BIN * 0.5))))
			for q in range(m + 1):
				var c := a.lerp(b, float(q) / m)
				_stamp(c)
				var s := -half
				while s <= half + 0.01:
					_stamp(c + nrm * s)
					s += KEEP_BIN * 0.5


func _stamp(p: Vector2) -> void:
	keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))] = true


## the plants' keep-outs (xa_flora.gd's trail bins, the same dictionary the sward's sampler reads): call after its setup
func keep_plants(flora: Object) -> void:
	if flora == null:
		return
	for T_v: Variant in towns:
		_bin_keep((T_v as Dictionary)["town"], (T_v as Dictionary)["pin"])
	stats["keep_bins"] = keep_bins.size()
	var tb: Dictionary = flora.get("trail_bins")
	tb.merge(keep_bins)


## a town's height in its own frame: the world's ground under it (the cut makes it the page's under the lots and ways)
func _height_fn(T: Dictionary) -> Callable:
	var xf: Transform3D = T["xf"]
	var rg := region
	return func(x: float, z: float) -> float:
		var s := xf * Vector3(x, 0.0, z)
		return float(rg.call("height_at", s.x, s.z))


func _centre_global(T: Dictionary) -> Vector3:
	var p: Vector2 = T["pin"]
	return holder.global_transform * Vector3(p.x, XsLakeTownBuild.LAKE_LVL, p.y)


## each frame: a finished build added, the nearest town within its mount_r started, a town past its drop_r dropped
func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree():
		return
	for T_v: Variant in towns:
		var T: Dictionary = T_v
		if T["node"] != null and _centre_global(T).distance_to(cam_global) > float(T["drop_r"]):
			(T["node"] as Node).queue_free()
			T["node"] = null
			stats["dropped"] += 1
			_sim_awake(T, false)
	if _dress >= 0 and KWorkers.pump(_dress):
		KWorkers.join(_dress)
		_dress = -1
	if not _stage.is_empty():
		var ST: Dictionary = _stage["T"]
		if _centre_global(ST).distance_to(cam_global) > float(ST["drop_r"]):
			_stage_cancel()
			stats["dropped"] += 1
		else:
			_stage_step(STAGE_MS)
			if not _stage.is_empty():
				return
	if _task < 0 and not _sim_queue.is_empty():
		_run_sim_queue(1)
		if not _sim_queue.is_empty():
			return
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		KWorkers.join(_task)
		_task = -1
		_finish()
		if not _stage.is_empty():
			return
	var best: Dictionary = {}
	var bd := INF
	for T_v: Variant in towns:
		var T: Dictionary = T_v
		var d := _centre_global(T).distance_to(cam_global)
		if T["node"] == null and not bool(T["failed"]) and not T.has("staging") and d < float(T["mount_r"]) and d < bd:
			bd = d
			best = T
	if not auto:
		return
	if _city == null and not _warm_failed:
		for T_v: Variant in towns:
			var T: Dictionary = T_v
			if _centre_global(T).distance_to(cam_global) < maxf(float(T["mount_r"]) * WARM_K, float(T.get("warm_r", 0.0))):
				_job = {"warm": true, "t0": Time.get_ticks_msec()}
				_task = KWorkers.track(WorkerThreadPool.add_task(_warm.bind(_job), false, "lake towns' pack"), "lake towns' pack")
				return
	if best.is_empty():
		return
	_job = _new_job(best)
	_job["staged"] = true
	_task = KWorkers.track(WorkerThreadPool.add_task(_build.bind(_job), false, "lake town %s" % best["key"]), "lake town %s" % best["key"])


## at once on the main thread (a shot's jump, a test): `key` the town's, else every town within its mount_r of `at` (global)
func mount_now(key: String = "", at := Vector3.INF) -> int:
	if _dress >= 0:
		KWorkers.join(_dress)
		_dress = -1
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		_finish()
	if not _stage.is_empty():
		_stage_step(-1.0)
	_run_sim_queue(1 << 20)
	var n := 0
	for T_v: Variant in towns:
		var T: Dictionary = T_v
		if bool(T["failed"]):
			continue
		if key != "" and str(T["key"]) != key and str(T["id"]) != key:
			continue
		if key == "" and (at == Vector3.INF or _centre_global(T).distance_to(at) > float(T["mount_r"])):
			continue
		if T["node"] != null:
			if with_sim:
				if T.get("people") == null:
					_start_sim(T, true)
					_run_sim_queue(1 << 20)
				else:
					_sim_awake(T, true)
			continue
		_job = _new_job(T)
		_job["sync"] = true
		_build(_job)
		_finish(true)
		_run_sim_queue(1 << 20)
		n += 1
	return n


func is_busy() -> bool:
	return _task >= 0 or not _stage.is_empty() or _sim_queue.size() > 1


func any_crowd_dressing() -> bool:
	for T_v: Variant in towns:
		var cr := (T_v as Dictionary).get("crowd") as Node3D
		if cr == null or not is_instance_valid(cr) or not cr.is_inside_tree():
			continue
		var specs: Variant = cr.get("spawn_specs")
		if specs is Array and int(cr.get("_spawn_cursor")) < (specs as Array).size():
			return true
		if int(cr.get("_wear_task")) >= 0:
			return true
	return false


func node_of(key: String) -> Node3D:
	for T_v: Variant in towns:
		if str((T_v as Dictionary)["key"]) == key:
			return (T_v as Dictionary)["node"]
	return null


func town_of(key: String) -> Dictionary:
	for T_v: Variant in towns:
		if str((T_v as Dictionary)["key"]) == key:
			return T_v
	return {}


func _new_job(T: Dictionary) -> Dictionary:
	var nd := Node3D.new()
	nd.name = "LakeTown_" + str(T["key"]).replace("-", "_")
	nd.transform = T["xf"]
	return {"T": T, "node": nd, "t0": Time.get_ticks_msec(), "height": _height_fn(T)}


## on the worker: the node out of the tree, in the town's frame
func _build(J: Dictionary) -> void:
	var T: Dictionary = J["T"]
	var t: Dictionary = T["town"]
	var lots := XsLakeTownBuild.page_lots(t)
	var ways: Array = t.get("ways", []) as Array
	_ensure_city()
	var nd: Node3D = J["node"]
	var t0 := Time.get_ticks_msec()
	var st: Dictionary = XsLakeTownBuild.build_buildings(nd, lots, _city, J["height"], ways)
	var t1 := Time.get_ticks_msec()
	var wst := {}
	st["street_strips"] = XsLakeTownBuild.build_ways(nd, ways, J["height"], lots, wst)
	st["street_ways"] = int(wst.get("street_ways", 0))
	# THE PIERS (xanadu/xa_lake_harbour.gd: the page's own plan, in the town's frame, on this world's ground): none without
	# the licensed packs
	var recs := XaLakeHarbour.town_plan(lots, _city, J["height"], XsLakeTownBuild.LAKE_LVL, XaLakeHarbour.TOWN_ROUTE)
	if not recs.is_empty():
		var hroot := Node3D.new()
		hroot.name = "Harbour"
		nd.add_child(hroot)
		st["harbour_pieces"] = XaLakeHarbour.build(hroot, recs)
		st["harbour_audit"] = XaLakeHarbour.audit(recs, J["height"], XsLakeTownBuild.LAKE_LVL, XaLakeHarbour.TOWN_ROUTE)
	st["page_lots"] = lots.size()
	var t2 := Time.get_ticks_msec()
	# the staged add's queue made here, off the main thread (the town is not in the tree yet): 90 ms on the main thread
	if bool(J.get("staged", false)):
		var q: Array = []
		_strip(nd, q)
		J["q"] = q
	st["worker_ms"] = {"buildings": t1 - t0, "ways": t2 - t1, "stage_queue": Time.get_ticks_msec() - t2,
		"from_job": t0 - int(J["t0"])}
	J["stats"] = st


## one city for every town this world mounts (the lake pack is parsed once)
func _ensure_city() -> void:
	if _city != null and _city.kit_dir == XsLakeTownBuild.kit_dir():
		return
	var every: Array = []
	for U_v: Variant in towns:
		every.append_array(((U_v as Dictionary)["town"] as Dictionary).get("lots", []) as Array)
	var tc := Time.get_ticks_msec()
	_city = XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), every)
	stats["city_ms"] = Time.get_ticks_msec() - tc


func _warm(J: Dictionary) -> void:
	_ensure_city()
	J["ok"] = _city != null and not _city.loaded_kits.is_empty()


## `whole`: add the town in this frame (mount_now), else stage it over frames
func _finish(whole := false) -> void:
	if _job.is_empty():
		return
	if bool(_job.get("sim", false)):
		stats["sim_worker_ms"] = Time.get_ticks_msec() - int(_job["t0"])
		_job = {}
		return
	if _job.has("warm"):
		if not bool(_job.get("ok", false)):
			_warm_failed = true
			push_warning("xs_lake_towns_mount: the lake pack did not load (godot/data/xanadu-lake/kits, git-ignored)")
		stats["warm_ms"] = Time.get_ticks_msec() - int(_job["t0"])
		_job = {}
		return
	var T: Dictionary = _job["T"]
	if not _job.has("stats") or int((_job["stats"] as Dictionary).get("lots_placed", 0)) == 0:
		T["failed"] = true
		stats["failed"] += 1
		push_warning("xs_lake_towns_mount: %s did not build (the lake pack: godot/data/xanadu-lake/kits, git-ignored)" % T["key"])
		(_job["node"] as Node).free()
		_job = {}
		return
	if not whole:
		_stage_begin(T, _job)
		_job = {}
		return
	var sync_sim := bool(_job.get("sync", false))
	T["node"] = _job["node"]
	var ta := Time.get_ticks_usec()
	holder.add_child(T["node"] as Node)
	if not stats.has("add_ms"):
		stats["add_ms"] = {}
	(stats["add_ms"] as Dictionary)[T["key"]] = snappedf((Time.get_ticks_usec() - ta) / 1000.0, 0.1)
	stats["mounted"] += 1
	(stats["build_ms"] as Dictionary)[T["key"]] = Time.get_ticks_msec() - int(_job["t0"])
	(stats["built"] as Dictionary)[T["key"]] = _job["stats"]
	_job = {}
	if with_sim:
		if T.get("people") == null:
			_start_sim(T, sync_sim)
		else:
			_sim_awake(T, true)


## the town's parts taken off its node into a queue (parent first), its queued shapes split into cell bodies; the bare node
## added under the anchor and the first STAGE_MS of parts with it
func _stage_begin(T: Dictionary, J: Dictionary) -> void:
	var nd: Node3D = J["node"]
	var q: Array = J.get("q", [])
	if not J.has("q"):
		_strip(nd, q)
	T["staging"] = true
	_stage = {"T": T, "node": nd, "q": q, "i": 0, "job": J, "t0": Time.get_ticks_usec(), "frames": 0, "max_us": 0}
	var ta := Time.get_ticks_usec()
	holder.add_child(nd)
	_stage["max_us"] = Time.get_ticks_usec() - ta
	_stage_step(STAGE_MS)


## a script-less node's children come off into the queue (each followed by its own parts); a node with a script keeps its
## children (its _ready may look for them), a body keeps its shapes, and a shape body's queued shapes become cell bodies
static func _strip(n: Node, q: Array) -> void:
	var open := n.get_script() == null and not (n is CollisionObject3D)
	for c: Node in n.get_children():
		var cells: Array = []
		if c.has_method("split"):
			cells = c.call("split", STAGE_CELL_M)
		if open:
			n.remove_child(c)
			q.append([n, c])
			_strip(c, q)
		for b_v: Variant in cells:
			q.append([c, b_v])


## parts added until `budget_ms` of this frame is spent (< 0: all of them); the town mounted when the last is in
func _stage_step(budget_ms: float) -> void:
	var q: Array = _stage["q"]
	var i := int(_stage["i"])
	var t0 := Time.get_ticks_usec()
	while i < q.size():
		var u: Array = q[i]
		i += 1
		(u[0] as Node).add_child(u[1] as Node)
		if budget_ms >= 0.0 and Time.get_ticks_usec() - t0 > int(budget_ms * 1000.0):
			break
	_stage["i"] = i
	_stage["frames"] = int(_stage["frames"]) + 1
	_stage["max_us"] = maxi(int(_stage["max_us"]), Time.get_ticks_usec() - t0)
	if i < q.size():
		return
	var T: Dictionary = _stage["T"]
	var J: Dictionary = _stage["job"]
	T.erase("staging")
	T["node"] = _stage["node"]
	stats["mounted"] += 1
	(stats["build_ms"] as Dictionary)[T["key"]] = Time.get_ticks_msec() - int(J["t0"])
	(stats["built"] as Dictionary)[T["key"]] = J["stats"]
	if not stats.has("stage"):
		stats["stage"] = {}
	(stats["stage"] as Dictionary)[T["key"]] = {"parts": q.size(), "frames": int(_stage["frames"]),
		"max_ms": snappedf(int(_stage["max_us"]) / 1000.0, 0.1), "ms": (Time.get_ticks_usec() - int(_stage["t0"])) / 1000}
	_stage = {}
	if with_sim:
		if T.get("people") == null:
			_start_sim(T, false)
		else:
			_sim_awake(T, true)


## a town dropped before it was all in: the parts not yet added freed with it
func _stage_cancel() -> void:
	var q: Array = _stage["q"]
	for k in range(int(_stage["i"]), q.size()):
		var c: Node = (q[k] as Array)[1]
		if is_instance_valid(c) and c.get_parent() == null:
			c.free()
	(_stage["node"] as Node).queue_free()
	(_stage["T"] as Dictionary).erase("staging")
	_stage = {}


func _start_sim(T: Dictionary, sync_now: bool = false) -> void:
	var tkey := str(T["key"])
	var ppl := Node3D.new()
	ppl.name = ("LakeTownPeople_" + tkey).validate_node_name()
	ppl.transform = T["xf"] as Transform3D
	holder.add_child(ppl)
	T["people"] = ppl
	var h_fn := _height_fn(T)
	var cr: Node3D = null
	if with_crowd and KratorSimCrowdScript.has_character_pieces():
		cr = KratorSimCrowdScript.new()
		cr.name = ("LakeTownCrowd_" + tkey).validate_node_name()
		cr.set("mode", "gihon")
		cr.set("external_sim_driven", true)
		cr.set("ground_fn", h_fn)
		cr.set("cloth_hero_dist", 0.0)
	var sm := XaUpperLakeSim.new()
	sm.name = ("LakeTownSim_" + tkey).validate_node_name()
	sm.set("site_key", tkey)
	sm.set("trade_kind", tkey)
	sm.set("budget_ms", XaUpperLakeSim.TICK_MS)
	T["sim_new"] = sm
	var day := 30.0
	var hour := 9.5
	var host := holder.get_parent()
	while host != null and not ("sky" in host and host.get("sky") != null):
		host = host.get_parent()
	if host != null:
		day = float((host.get("sky") as Object).get("day"))
		hour = float((host.get("sky") as Object).get("hour"))
		if host.has_method("open_nearest_town_trade") and sm.has_signal("trade_requested"):
			var h_ref := host
			var s_ref := sm
			sm.connect("trade_requested", func(_pid: String) -> void: h_ref.call("open_nearest_town_trade", s_ref))
	var a: Array = XaUpperLakeSim.adapt_lake_town_doc(T["town"] as Dictionary, h_fn, str(T.get("name", tkey)))
	var on_worker: Array = []
	for st: Array in sm.call("setup_steps", a[0], a[1], day, hour, cr):
		if SIM_ON_WORKER.has(str(st[0])):
			on_worker.append(st)
			continue
		if str(st[0]) == "caravans":
			_sim_queue.append({"wait_dress": false, "fn": func() -> void: ppl.add_child(sm)})
		_sim_queue.append({"wait_dress": false, "fn": sm.call.bind("run_step", st)})
	_sim_queue.append({"wait_dress": true, "fn": func() -> void:
		if cr != null:
			ppl.add_child(cr)
		T["crowd"] = cr
		T["sim"] = sm
		T["sim_new"] = null
		T["asleep"] = false
		_tell_floors(T)
		(stats["sims"] as Dictionary)[tkey] = sm.call("city_report")})
	if sync_now:
		_sim_worker(sm, on_worker)
		if cr != null:
			KratorSimCrowdScript.prewarm(sm.call("pool_specs"))
		_run_sim_queue(1 << 20)
	else:
		_job = {"sim": true, "t0": Time.get_ticks_msec()}
		_task = KWorkers.track(WorkerThreadPool.add_task(_sim_worker.bind(sm, on_worker), false, "lake town people " + tkey), "lake town people " + tkey)
		if cr != null:
			_dress = KWorkers.track(WorkerThreadPool.add_task(KratorSimCrowdScript.prewarm.bind(sm.call("pool_specs")), false, "lake town clothes " + tkey), "lake town clothes " + tkey)


func _sim_worker(sm: Node3D, steps: Array) -> void:
	for st: Array in steps:
		sm.call("run_step", st)


func _run_sim_queue(n: int) -> void:
	for _k in range(mini(n, _sim_queue.size())):
		var item: Dictionary = _sim_queue[0]
		if bool(item.get("wait_dress", false)) and _dress >= 0:
			return
		_sim_queue.pop_front()
		var t := Time.get_ticks_usec()
		(item["fn"] as Callable).call()
		stats["sim_step_ms_max"] = maxf(float(stats.get("sim_step_ms_max", 0.0)), (Time.get_ticks_usec() - t) / 1000.0)


func _tell_floors(T: Dictionary) -> void:
	var sm: Node3D = T.get("sim")
	var nd: Node3D = T.get("node")
	if sm == null or nd == null or not is_instance_valid(sm) or not is_instance_valid(nd):
		return
	var out := {}
	for b: Node in nd.find_children("*", "CollisionObject3D", true, false):
		if not FLOORS.has(str(b.name)):
			out[(b as CollisionObject3D).get_rid()] = true
	var ppl: Node3D = T.get("people")
	if ppl != null and is_instance_valid(ppl):
		for b2: Node in ppl.find_children("*", "CollisionObject3D", true, false):
			out[(b2 as CollisionObject3D).get_rid()] = true
	sm.set("not_floor", out)


func _sim_awake(T: Dictionary, on: bool) -> void:
	var ppl: Node3D = T.get("people")
	if ppl == null or not is_instance_valid(ppl):
		return
	T["asleep"] = not on
	if on:
		_tell_floors(T)
	ppl.visible = on
	ppl.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


func tick(dt: float, day: float, hour: float, cam_global: Vector3) -> void:
	if _dress >= 0 and KWorkers.pump(_dress):
		KWorkers.join(_dress)
		_dress = -1
	if _dress < 0 and _task < 0 and _stage.is_empty() and not _sim_queue.is_empty():
		_run_sim_queue(1)
	for T_v: Variant in towns:
		var T: Dictionary = T_v
		var nd: Node3D = T.get("node")
		var sm: Node3D = T.get("sim")
		var ppl: Node3D = T.get("people")
		if nd == null or sm == null or ppl == null or not is_instance_valid(sm) or not ppl.visible:
			continue
		sm.call("tick_frame", dt, day, hour, ppl.global_transform.affine_inverse() * cam_global)
