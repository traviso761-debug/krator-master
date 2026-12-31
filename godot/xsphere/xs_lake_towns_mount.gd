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
const MaitiBathhouseOpen := preload("res://maiti_bathhouse/mb_open_mount.gd")
const GardansBraitShrineOpen := preload("res://gardans_brait/gb_open_mount.gd")
const XaUpperLakeSim := preload("res://xanadu/xa_upper_lake_sim.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")

const FLOORS := ["SoloPlinths", "PlinthBody", "MaitiBathhouseBodies", "GardansBraitShrineBodies"]
const MAITI_LOCAL_POS := Vector3(14.0, -519.65, 34.0)
const MAITI_LOCAL_YAW := PI
const GARDANS_LOCAL_POS := Vector3(0.0, -491.5, 195.0)
const GARDANS_LOCAL_YAW := 0.0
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
var _mb_mats: RefCounted = null
var _gb_mats: RefCounted = null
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
	_carve_lake_town_landmarks(cuts)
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
	if not OS.get_cmdline_user_args().has("--no-maiti-bathhouse"):
		_mb_mats = MaitiBathhouseOpen.warm_materials()
	if not OS.get_cmdline_user_args().has("--no-gardans-brait"):
		_gb_mats = GardansBraitShrineOpen.warm_materials()
	stats["towns"] = towns.size()
	stats["cuts"] = cuts.size()
	return towns.size()


func _carve_lake_town_landmarks(cut_list: Array) -> void:
	for r_v: Variant in cut_list:
		var r: Dictionary = r_v
		var key := str(r.get("key", ""))
		if key == "hot-bath" and not OS.get_cmdline_user_args().has("--no-maiti-bathhouse"):
			var gn := int(r["gn"]); var gcell := float(r["gcell"]); var ghalf := float(r["ghalf"])
			var grid: PackedFloat32Array = r["grid"]
			var ix0 := clampi(int(floor((-32.0 + ghalf) / gcell)), 0, gn - 1)
			var ix1 := clampi(int(ceil((60.0 + ghalf) / gcell)), 0, gn - 1)
			var iz0 := clampi(int(floor((-8.0 + ghalf) / gcell)), 0, gn - 1)
			var iz1 := clampi(int(ceil((78.0 + ghalf) / gcell)), 0, gn - 1)
			for iz in range(iz0, iz1 + 1):
				var pz := -ghalf + float(iz) * gcell
				var row := iz * gn
				for ix in range(ix0, ix1 + 1):
					var px := -ghalf + float(ix) * gcell
					if px >= -30.0 and px <= 26.0 and pz >= 6.0 and pz <= 70.0:
						grid[row + ix] = minf(grid[row + ix], -4.15)
					else:
						grid[row + ix] = minf(grid[row + ix], 0.45)
			r["grid"] = grid
		elif key == "garden" and not OS.get_cmdline_user_args().has("--no-gardans-brait"):
			var gn2 := int(r["gn"]); var gcell2 := float(r["gcell"]); var ghalf2 := float(r["ghalf"])
			var grid2: PackedFloat32Array = r["grid"]
			var jx0 := clampi(int(floor((-45.0 + ghalf2) / gcell2)), 0, gn2 - 1)
			var jx1 := clampi(int(ceil((45.0 + ghalf2) / gcell2)), 0, gn2 - 1)
			var jz0 := clampi(int(floor((156.0 + ghalf2) / gcell2)), 0, gn2 - 1)
			var jz1 := clampi(int(ceil((244.0 + ghalf2) / gcell2)), 0, gn2 - 1)
			for iz2 in range(jz0, jz1 + 1):
				var pz2 := -ghalf2 + float(iz2) * gcell2
				var row2 := iz2 * gn2
				for ix2 in range(jx0, jx1 + 1):
					var px2 := -ghalf2 + float(ix2) * gcell2
					if px2 >= -25.0 and px2 <= 16.0 and pz2 >= 160.0 and pz2 <= 216.0:
						grid2[row2 + ix2] = minf(grid2[row2 + ix2], 24.10)
					else:
						grid2[row2 + ix2] = minf(grid2[row2 + ix2], 28.20)
			r["grid"] = grid2


static func _is_lake_landmark_overlap_lot(tkey: String, L: Dictionary) -> bool:
	var lx := float(L.get("x", 0.0))
	var lz := float(L.get("z", 0.0))
	if tkey == "hot-bath" and not OS.get_cmdline_user_args().has("--no-maiti-bathhouse"):
		return lx >= -33.0 and lx <= 61.0 and lz >= -12.0 and lz <= 78.0
	if tkey == "garden" and not OS.get_cmdline_user_args().has("--no-gardans-brait"):
		return lx >= -46.0 and lx <= 46.0 and lz >= 155.0 and lz <= 244.0
	return false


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
		var T: Dictionary = T_v
		_bin_keep(T["town"], T["pin"])
		var tkey_k := str(T["key"])
		var txf_k: Transform3D = T["xf"]
		if tkey_k == "hot-bath" and not OS.get_cmdline_user_args().has("--no-maiti-bathhouse"):
			var bx := -32.0
			while bx <= 60.01:
				var bz := -10.0
				while bz <= 78.01:
					var sp := txf_k * Vector3(bx, 0.0, bz)
					_stamp(Vector2(sp.x, sp.z))
					bz += KEEP_BIN * 0.5
				bx += KEEP_BIN * 0.5
		elif tkey_k == "garden" and not OS.get_cmdline_user_args().has("--no-gardans-brait"):
			var gx := -45.0
			while gx <= 45.01:
				var gz := 156.0
				while gz <= 244.01:
					var sp2 := txf_k * Vector3(gx, 0.0, gz)
					_stamp(Vector2(sp2.x, sp2.z))
					gz += KEEP_BIN * 0.5
				gx += KEEP_BIN * 0.5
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
			T["landmark"] = null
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
	if not best.is_empty():
		_job = _new_job(best)
		_job["staged"] = true
		_task = KWorkers.track(WorkerThreadPool.add_task(_build.bind(_job), false, "lake town %s" % best["key"]), "lake town %s" % best["key"])
		return
	if _city == null and not _warm_failed:
		for T_v: Variant in towns:
			var T: Dictionary = T_v
			if _centre_global(T).distance_to(cam_global) < maxf(float(T["mount_r"]) * WARM_K, float(T.get("warm_r", 0.0))):
				_job = {"warm": true, "t0": Time.get_ticks_msec()}
				_task = KWorkers.track(WorkerThreadPool.add_task(_warm.bind(_job), false, "lake towns' pack"), "lake towns' pack")
				return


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
	var tkey := str(T["key"])
	var raw_lots := XsLakeTownBuild.page_lots(t)
	var lots: Array = []
	for L_v: Variant in raw_lots:
		var L_d: Dictionary = L_v
		if _is_lake_landmark_overlap_lot(tkey, L_d):
			continue
		lots.append(L_d)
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
		J["ex_end"] = _strip(nd, q)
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
	_attach_lake_town_landmark(T, T["node"] as Node3D)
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
	var ex_end := int(J.get("ex_end", 0))
	if not J.has("q"):
		ex_end = _strip(nd, q)
	T["staging"] = true
	_stage = {"T": T, "node": nd, "q": q, "ex_end": ex_end, "i": 0, "job": J, "t0": Time.get_ticks_usec(), "frames": 0, "max_us": 0}
	var ta := Time.get_ticks_usec()
	holder.add_child(nd)
	_stage["max_us"] = Time.get_ticks_usec() - ta
	_stage_step(STAGE_MS)


## Flush Tier 0 exteriors of an in-flight or staging lake town so Frame 1 opens with textured exteriors instead of horizon LOD blocks
func flush_exterior_stage(wait_ms: int = 0) -> bool:
	if _task >= 0:
		var deadline := Time.get_ticks_msec() + maxi(0, wait_ms)
		while not KWorkers.pump(_task):
			if Time.get_ticks_msec() >= deadline:
				return false
			OS.delay_msec(2)
		KWorkers.join(_task)
		_task = -1
		_finish()
	if _stage.is_empty():
		return false
	var q: Array = _stage["q"]
	var target_i := clampi(int(_stage.get("ex_end", q.size())), 0, q.size())
	while not _stage.is_empty() and int(_stage["i"]) < target_i:
		_stage_step(50.0)
	return true


## a script-less node's children come off into the queue in strict exterior-first order:
##   Tier 0: Containers, Exterior building shells ("ex", HLODs, ShadowStandIns, uncut exteriors), Plinths, Ways, Harbour & Colliders
##   Tier 1: Windowed interiors ("in"), Doors, Fountains & Lights
##   Tier 2: Furniture visual cells (TownFurniture / XaFurniture Cell_* nodes)
## tier(child) >= tier(parent) always holds so every parent is in the tree before any of its children.
## Returns the queue index where Tier 0 exteriors finish (`ex_end`).
static func _strip(n: Node, q: Array) -> int:
	var q0: Array = []
	var q1: Array = []
	var q2: Array = []
	_strip_tiered(n, 0, false, q0, q1, q2)
	q.append_array(q0)
	q.append_array(q1)
	q.append_array(q2)
	return q0.size()


static func _stage_tier_of(c: Node, parent_tier: int, in_furn: bool) -> int:
	if c is CollisionObject3D:
		return parent_tier
	if in_furn:
		return maxi(parent_tier, 2)
	if c.has_meta("krator_indoor_part") and str(c.get_meta("krator_indoor_part")) == "in":
		return maxi(parent_tier, 1)
	var nm := str(c.name)
	if nm in ["Doors", "Lights", "Fountains"]:
		return maxi(parent_tier, 1)
	return parent_tier


static func _strip_tiered(n: Node, parent_tier: int, in_furn: bool, q0: Array, q1: Array, q2: Array) -> void:
	var open := n.get_script() == null and not (n is CollisionObject3D)
	var n_is_furn := in_furn or n.has_meta("furn_cells") or n.has_meta("blind_furn") or str(n.name).contains("Furniture")
	for c: Node in n.get_children():
		var cells: Array = []
		if c.has_method("split"):
			cells = c.call("split", STAGE_CELL_M)
		var ct := _stage_tier_of(c, parent_tier, n_is_furn and not (c is CollisionObject3D) and not str(c.name).ends_with("Colliders"))
		var dst: Array = q0 if ct == 0 else (q1 if ct == 1 else q2)
		if open:
			n.remove_child(c)
			dst.append([n, c])
			_strip_tiered(c, ct, n_is_furn, q0, q1, q2)
		for b_v: Variant in cells:
			dst.append([c, b_v])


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
	_attach_lake_town_landmark(T, T["node"] as Node3D)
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


func _attach_lake_town_landmark(T: Dictionary, nd: Node3D) -> void:
	var tkey := str(T.get("key", ""))
	if tkey == "hot-bath" and not OS.get_cmdline_user_args().has("--no-maiti-bathhouse"):
		var mb := MaitiBathhouseOpen.new()
		mb.name = "MaitiBathhouse"
		mb.transform = Transform3D(Basis(Vector3.UP, MAITI_LOCAL_YAW), MAITI_LOCAL_POS)
		nd.add_child(mb)
		var mb_st: Dictionary = mb.call("build_all", _mb_mats)
		T["landmark"] = mb
		stats["maiti_bathhouse_zones"] = int(mb_st.get("zones", 0))
	elif tkey == "garden" and not OS.get_cmdline_user_args().has("--no-gardans-brait"):
		var gb := GardansBraitShrineOpen.new()
		gb.name = "GardansBraitShrine"
		gb.transform = Transform3D(Basis(Vector3.UP, GARDANS_LOCAL_YAW), GARDANS_LOCAL_POS)
		nd.add_child(gb)
		var gb_st: Dictionary = gb.call("build_all", _gb_mats, _height_fn(T), GARDANS_LOCAL_POS)
		T["landmark"] = gb
		stats["gardans_brait_zones"] = int(gb_st.get("zones", 0))


func contains_underground(world_p: Vector3) -> bool:
	for T_v: Variant in towns:
		var lm := (T_v as Dictionary).get("landmark") as Node3D
		if lm != null and is_instance_valid(lm) and bool(lm.call("contains_underground", world_p)):
			return true
	return false


func _tell_floors(T: Dictionary) -> void:
	var sm: Node3D = T.get("sim")
	var nd: Node3D = T.get("node")
	if sm == null or nd == null or not is_instance_valid(sm) or not is_instance_valid(nd):
		return
	var out := {}
	for b: Node in nd.find_children("*", "CollisionObject3D", true, false):
		var p_nm := str(b.get_parent().name) if b.get_parent() != null else ""
		if not FLOORS.has(str(b.name)) and not FLOORS.has(p_nm):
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
	var host_sky: Object = null
	if holder != null:
		var hh := holder.get_parent()
		while hh != null and not ("sky" in hh and hh.get("sky") != null):
			hh = hh.get_parent()
		if hh != null:
			host_sky = hh.get("sky") as Object
	for T_v: Variant in towns:
		var T: Dictionary = T_v
		var lm := T.get("landmark") as Node3D
		if lm != null and is_instance_valid(lm):
			if lm.has_method("tick_ephemeris"):
				lm.call("tick_ephemeris", dt, host_sky, cam_global)
			else:
				lm.call("update_lights", cam_global)
		var nd: Node3D = T.get("node")
		var sm: Node3D = T.get("sim")
		var ppl: Node3D = T.get("people")
		if nd == null or sm == null or ppl == null or not is_instance_valid(sm) or not ppl.visible:
			continue
		sm.call("tick_frame", dt, day, hour, ppl.global_transform.affine_inverse() * cam_global)
