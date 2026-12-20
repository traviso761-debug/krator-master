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

const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")

const KEEP_BIN := 4.0       # xa_flora.gd TRAIL_BIN: the bins are its trail bins
const LOT_PAD := 2.8        # metres kept clear round a lot's footprint (covers terrace decks + wall-hugging stone stairs)
const WAY_PAD := 1.0        # and either side of a way's carriageway
## THE PACK WARMED AHEAD (the lake pack is 0.5 GB: GLTFDocument parses it in ~110-140 s, the town's own build ~1 s): the parse
## starts on the worker when the eye comes within WARM_K x a town's mount_r, so the town is built in a second when it reaches
## mount_r. Kept across towns and drops (one parse a session)
const WARM_K := 2.5

var region: RefCounted = null
var holder: Node3D = null            # the anchor: the scene frame
var towns: Array = []                # {key, id, name, town, pin (scene), xf (Transform3D town -> scene), mount_r, drop_r, node}
var cuts: Array = []                 # the cut records set on the region
var keep_bins := {}                  # Vector2i (KEEP_BIN, scene frame) -> true
var auto := DisplayServer.get_name() != "headless"
var stats := {"towns": 0, "mounted": 0, "dropped": 0, "failed": 0, "build_ms": {}, "built": {}}

var _city: KratorMultikitCity = null
var _task := -1
var _warm_failed := false
var _job: Dictionary = {}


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
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_finish()
	var best: Dictionary = {}
	var bd := INF
	for T_v: Variant in towns:
		var T: Dictionary = T_v
		var d := _centre_global(T).distance_to(cam_global)
		if T["node"] == null and not bool(T["failed"]) and d < float(T["mount_r"]) and d < bd:
			bd = d
			best = T
	if not auto:
		return
	if _city == null and not _warm_failed:
		for T_v: Variant in towns:
			var T: Dictionary = T_v
			if _centre_global(T).distance_to(cam_global) < maxf(float(T["mount_r"]) * WARM_K, float(T.get("warm_r", 0.0))):
				_job = {"warm": true, "t0": Time.get_ticks_msec()}
				_task = WorkerThreadPool.add_task(_warm.bind(_job), false, "lake towns' pack")
				return
	if best.is_empty():
		return
	_job = _new_job(best)
	_task = WorkerThreadPool.add_task(_build.bind(_job), false, "lake town %s" % best["key"])


## at once on the main thread (a shot's jump, a test): `key` the town's, else every town within its mount_r of `at` (global)
func mount_now(key: String = "", at := Vector3.INF) -> int:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_finish()
	var n := 0
	for T_v: Variant in towns:
		var T: Dictionary = T_v
		if T["node"] != null or bool(T["failed"]):
			continue
		if key != "" and str(T["key"]) != key and str(T["id"]) != key:
			continue
		if key == "" and (at == Vector3.INF or _centre_global(T).distance_to(at) > float(T["mount_r"])):
			continue
		_job = _new_job(T)
		_build(_job)
		_finish()
		n += 1
	return n


func is_busy() -> bool:
	return _task >= 0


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
	var st: Dictionary = XsLakeTownBuild.build_buildings(nd, lots, _city, J["height"], ways)
	st["street_strips"] = XsLakeTownBuild.build_ways(nd, ways, J["height"], lots)
	st["page_lots"] = lots.size()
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


func _finish() -> void:
	if _job.is_empty():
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
	T["node"] = _job["node"]
	holder.add_child(T["node"] as Node)
	stats["mounted"] += 1
	(stats["build_ms"] as Dictionary)[T["key"]] = Time.get_ticks_msec() - int(_job["t0"])
	(stats["built"] as Dictionary)[T["key"]] = _job["stats"]
	_job = {}
