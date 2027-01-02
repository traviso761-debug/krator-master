extends RefCounted
## Erehwon City (`s57bkv9741`, Grand Capital of the Sultanate of Xanadu, pop. 35,000)
## mounted in the Xanadu Sphere open world (`res://xanadu_open.tscn --drawn`):
##   - Registers Erehwon City's `XsLakeMount`-compatible `town_cut` record (`town-ground.f32`) onto
##     `XaRegionGround` so the Pleasure Dome of the Bay Islet, Lake Gate Harbour Quays, Lower Char-Bagh
##     Basin, Mid-Bluff Grand Bath & Grand Temple Terrace, Two-Flight Golden Way, Walled Citadel Plateau,
##     Prison Rock-Cut Spur, and Alph Meltwater Channel blend seamlessly into the open-world terrain;
##   - Stamps all lots, 8 m Public & Temple Gardens, ways, and organic hillside focal squares into
##     `flora.trail_bins` (`keep_plants`);
##   - Warms kit GLBs ahead and builds `ErehwonCity` on a serialized `WorkerThreadPool` task;
##   - Runs the city's sim (`xa_placed_erehwon_sim.gd`, about 15,000 people) once the city stands: its plain data made on
##     the worker, its nodes over the next frames; it outlives the drawn city, asleep while that is dropped. `--no-erehwon-sim`.

const KWorkers := preload("res://krator/kworkers.gd")
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const XaErehwonCityTown := preload("res://xanadu/xa_erehwon_city_town.gd")
const XsLakeTownsMount := preload("res://xsphere/xs_lake_towns_mount.gd")
const KLetGo := preload("res://krator/klet_go.gd")
const PlacedErehwonSim := preload("res://xanadu/xa_placed_erehwon_sim.gd")
const SIM_ON_WORKER := ["climate", "nav", "lots", "gathering", "depots", "containers_open", "containers", "keeps", "people_open", "people", "posts", "stocks", "accounts", "ledger", "clock", "supply", "warm"]
const CdPlace := preload("res://citadel/cd_place.gd")
const ThPlan := preload("res://two_horns/th_plan.gd")
const TwoHornsOpen := preload("res://two_horns/th_open_mount.gd")
const BdPlan := preload("res://bay_dome/bd_plan.gd")
const BayDomeOpen := preload("res://bay_dome/bd_open_mount.gd")
const XaErehwonHarbour := preload("res://xanadu/xa_erehwon_harbour.gd")

const LAID_PATH := "res://data/erehwon-city/town-laid.json"
const GROUND_META_PATH := "res://data/erehwon-city/town-ground.json"
const GROUND_BIN_PATH := "res://data/erehwon-city/town-ground.bin"
const TABLE_ID := "s57bkv9741"
const KEEP_BIN := 4.0
const LOT_PAD := 2.4
const WAY_PAD := 1.2
const WARM_K := 1.8
const CELL_M := 32.0
const SPAWN_LIVING_R := 2600.0

var region: RefCounted = null
var holder: Node3D = null
var _going: Node = null           # the last city dropped, while it is still being freed (KLetGo)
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
var city_interiors_ready := false
var landmarks_ready := false
var detail_ready := false
var defer_detail := false
var direct_attach_on_load := false
var two_horns_hq: Node3D = null
var bay_dome: Node3D = null
var _th_mats: RefCounted = null
var _bd_mats: RefCounted = null
var keep_bins := {}
var cut_record: Dictionary = {}
var auto := DisplayServer.get_name() != "headless"
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "keep_bins": 0}

var with_sim := not OS.get_cmdline_user_args().has("--no-erehwon-sim")
var with_crowd := true
var use_citadel_trim := CdPlace.on()
var sim: Node3D = null            # the city's people once they are up (kept when the drawn city is dropped)
var crowd: Node3D = null
var people: Node3D = null         # what holds them, in the town's frame beside the city's node
var _sim_new: Node3D = null       # the sim while its setup runs, and the steps still to do
var _dress := -1                  # the task that reads what its people wear; the last step (they come in) waits for it, nothing else does
var _sim_steps: Array = []

var _city: KratorMultikitCity = null
var _task := -1
var _warm_failed := false
var _failed := false
var _job: Dictionary = {}
var _stage: Dictionary = {}   # THE STAGED ADD, the city half in: {node, q, i, job, frames, max_us, t0}


func setup(p_region: RefCounted, p_holder: Node3D, table: Array) -> bool:
	region = p_region
	holder = p_holder
	if region == null or holder == null or not FileAccess.file_exists(LAID_PATH) or not FileAccess.file_exists(GROUND_META_PATH):
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAID_PATH))
	var gdoc: Variant = JSON.parse_string(FileAccess.get_file_as_string(GROUND_META_PATH))
	if not (doc is Dictionary) or not (gdoc is Dictionary):
		return false
	var base_laid: Dictionary = CdPlace.trim(doc as Dictionary) if (use_citadel_trim or CdPlace.on()) else doc as Dictionary      # (citadel mounted: without the old stand-in palace)
	laid = XaErehwonHarbour.augment_erehwon_laid(BdPlan.trim_erehwon_laid(ThPlan.trim_erehwon_laid(base_laid)))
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
	var er_ck := ""
	if KBuildCache.enabled():
		er_ck = KBuildCache.key(["xa_erehwon_cut_v1", origin_sc, rot, KBuildCache.file_hash(GROUND_BIN_PATH), KBuildCache.file_hash(GROUND_META_PATH), OS.get_cmdline_user_args().has("--no-bay-dome")], ["res://xanadu/xa_erehwon_city_mount.gd"])
		var cr := KBuildCache.load_entry("xa_erehwon_cut", er_ck)
		if cr != null and cr.has_meta("d") and cr.get_meta("d") is Dictionary:
			return cr.get_meta("d")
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
	# Excavate strictly inside Two-Horns HQ interior cells (gx in [-728..-668], gz in [-44..+40]) to 5.8 m (-4.7 m below +10.5 m anchor)
	# so -4.0 m Dark-Tube Undercroft & Tally Hall are clear while touching ZERO remaining lots or KRoadGrade avenues!
	if not OS.get_cmdline_user_args().has("--no-two-horns-hq"):
		var x0_g := -ghalf
		var z0_g := -ghalf
		for iz_t in range(gn):
			var gz_t := z0_g + float(iz_t) * gcell
			if gz_t < -44.0 or gz_t > 40.0:
				continue
			var r_off := iz_t * gn
			for ix_t in range(gn):
				var gx_t := x0_g + float(ix_t) * gcell
				if gx_t >= -728.0 and gx_t <= -668.0:
					grid[r_off + ix_t] = minf(grid[r_off + ix_t], 5.8)

	# Sculpt Bay Islet & excavate Submerged Banquet Grotto (-2.0 m), North Sea-Gate channel (-3.2 m),
	# West Lily Cove (-2.2 m), East Lily Canal (+5.4 m), and South Water-Stair for Pleasure Dome of the Bay
	if not OS.get_cmdline_user_args().has("--no-bay-dome"):
		var x0_b := -ghalf
		var z0_b := -ghalf
		var bd_c := BdPlan.ORIGIN_EREHWON
		for iz_b in range(gn):
			var gz_b := z0_b + float(iz_b) * gcell
			if absf(gz_b - bd_c.y) > 108.0:
				continue
			var rb_off := iz_b * gn
			for ix_b in range(gn):
				var gx_b := x0_b + float(ix_b) * gcell
				var lx_b := gx_b - bd_c.x
				var lz_b := gz_b - bd_c.y
				var r_b := Vector2(lx_b, lz_b).length()
				if r_b <= 104.0:
					var w_b := 1.0 - smoothstep(82.0, 104.0, r_b)
					var h_bd := BdPlan.open_world_islet_height(lx_b, lz_b)
					grid[rb_off + ix_b] = lerpf(grid[rb_off + ix_b], h_bd, w_b)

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

	var rec_out := {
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
	if er_ck != "":
		var sr := Resource.new()
		sr.set_meta("d", rec_out)
		KBuildCache.save_entry("xa_erehwon_cut", er_ck, sr)
	return rec_out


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


## Fast O(1) bilinear terrain lookup on Erehwon's pre-carved `cut_record["grid"]` inside the 100%-weight city basin
## (outside the Citadel cut box), falling back to full `region.height_at` only near the outer rim or Citadel terrace!
func fast_town_height(x: float, z: float) -> float:
	if not cut_record.is_empty():
		var d_city_sq := (x / 980.0) * (x / 980.0) + ((z - 260.0) / 840.0) * ((z - 260.0) / 840.0)
		var d_isl_sq := ((x + 20.0) / 120.0) * ((x + 20.0) / 120.0) + ((z + 560.0) / 105.0) * ((z + 560.0) / 105.0)
		var in_citadel_box := absf(x) < 228.0 and z > 372.0 and z < 668.0
		if (d_city_sq < 1.0 or d_isl_sq < 1.0) and not in_citadel_box:
			var ghalf := float(cut_record["ghalf"])
			var gcell := float(cut_record["gcell"])
			var gn := int(cut_record["gn"])
			if absf(x) < ghalf - gcell and absf(z) < ghalf - gcell:
				var grid: PackedFloat32Array = cut_record["grid"]
				var fx := clampf((x + ghalf) / gcell, 0.0, float(gn - 2))
				var fz := clampf((z + ghalf) / gcell, 0.0, float(gn - 2))
				var ix := int(fx)
				var iz := int(fz)
				var tx := fx - float(ix)
				var tz := fz - float(iz)
				var r0 := iz * gn + ix
				var r1 := r0 + gn
				var h0 := lerpf(grid[r0], grid[r0 + 1], tx)
				var h1 := lerpf(grid[r1], grid[r1 + 1], tx)
				return float(cut_record["level"]) + lerpf(h0, h1, tz)
	return height_in_town_frame(x, z)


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
	if not _stage.is_empty():
		if d > drop_r:
			_stage_cancel()
			stats["dropped"] += 1
		else:
			var b_ms := 12.0 if str(_stage.get("phase", "")) in ["superficial", "city_living"] else XsLakeTownsMount.STAGE_MS
			_stage_step(b_ms)
		return
	if node != null and d > drop_r:
		if _task >= 0:
			KWorkers.join(_task)
			_task = -1
			if _job.get("det_holder") is Node and is_instance_valid(_job["det_holder"]):
				(_job["det_holder"] as Node).free()
			_job = {}
		stats["let_go"] = {}
		_going = KLetGo.start(node, stats["let_go"])
		node = null
		city_interiors_ready = false
		landmarks_ready = false
		detail_ready = false
		two_horns_hq = null
		bay_dome = null
		town = null
		stats["dropped"] += 1
		_sim_awake(false)
		return
	if is_instance_valid(_going):
		return                       # the one before it is still being let go: not two cities at once
	if _task < 0 and not _sim_steps.is_empty():
		_run_sim_steps(1)
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		KWorkers.join(_task)
		_task = -1
		_finish()
		if not _stage.is_empty():
			return
	if not auto or _failed:
		return
	if node != null:
		if not detail_ready and not defer_detail and not direct_attach_on_load and _task < 0 and _stage.is_empty():
			if not city_interiors_ready:
				_start_city_interiors_worker()
			elif not landmarks_ready:
				_start_landmarks_worker()
		return
	if d < mount_r:
		_job = _new_build_job()
		if d < SPAWN_LIVING_R:
			_job["phase"] = "city_living"
			_job["staged"] = not direct_attach_on_load
			_task = KWorkers.track(WorkerThreadPool.add_task(_city_living_worker.bind(_job), true, "erehwon living city"), "erehwon living city")
		else:
			_job["phase"] = "superficial"
			_job["staged"] = true
			_task = KWorkers.track(WorkerThreadPool.add_task(_superficial_worker.bind(_job), false, "erehwon superficial"), "erehwon superficial")
		return


## building on its worker, or still being added over frames, or its people's setup in its last few frames
func is_busy() -> bool:
	return _task >= 0 or not _stage.is_empty() or _sim_steps.size() > 1


## at once, in this frame (a shot's jump, a test): ensures BOTH Phase 1 (Superficial) AND Phase 2 (Detail + Sim) stand complete!
func mount_now() -> void:
	if holder == null or laid.is_empty():
		return
	KWorkers.settle_headless()
	if is_instance_valid(_going):
		_going.call("step", -1.0)
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		_finish()
	if not _stage.is_empty():
		_stage_step(-1.0)
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		_finish()
	if not _stage.is_empty():
		_stage_step(-1.0)
	if node == null:
		_job = _new_build_job()
		_job["phase"] = "full"
		_full_build_worker(_job)
		_finish()
	else:
		if not city_interiors_ready:
			_job = {
				"phase": "city_interiors",
				"det_holder": Node3D.new(),
				"town": town,
				"staged": false,
				"t0": Time.get_ticks_msec(),
				"t_all": int(stats.get("_t_mount_begin", Time.get_ticks_msec())),
			}
			_city_interiors_worker(_job)
			_finish()
		if not landmarks_ready:
			_job = {
				"phase": "landmarks",
				"det_holder": Node3D.new(),
				"town": town,
				"staged": false,
				"t0": Time.get_ticks_msec(),
				"t_all": int(stats.get("_t_mount_begin", Time.get_ticks_msec())),
			}
			_landmarks_worker(_job)
			_finish()
	_sim_now()


## Fast Phase-1-only synchronous mount (Royal Xanadu exteriors, harbour, port, ways & lamps — < 6.5 s):
func mount_superficial_now() -> void:
	if holder == null or laid.is_empty() or node != null:
		return
	KWorkers.settle_headless()
	if is_instance_valid(_going):
		_going.call("step", -1.0)
	_job = _new_build_job()
	_job["phase"] = "superficial"
	_job["staged"] = false
	_superficial_worker(_job)
	_finish()


func _new_build_job() -> Dictionary:
	var nd := Node3D.new()
	nd.name = "ErehwonCity"
	nd.transform = xf
	return {"node": nd, "t0": Time.get_ticks_msec()}


func _start_city_interiors_worker() -> void:
	if node == null or town == null or city_interiors_ready or _task >= 0:
		return
	var dh := Node3D.new()
	dh.name = "ErehwonInteriorsTmp"
	_job = {
		"phase": "city_interiors",
		"det_holder": dh,
		"town": town,
		"staged": true,
		"t0": Time.get_ticks_msec(),
		"t_all": int(stats.get("_t_mount_begin", Time.get_ticks_msec())),
	}
	_task = KWorkers.track(WorkerThreadPool.add_task(_city_interiors_worker.bind(_job), false, "erehwon detail interiors"), "erehwon detail interiors")


func _start_landmarks_worker() -> void:
	if node == null or landmarks_ready or _task >= 0:
		return
	var dh := Node3D.new()
	dh.name = "ErehwonLandmarksTmp"
	_job = {
		"phase": "landmarks",
		"det_holder": dh,
		"town": town,
		"staged": true,
		"t0": Time.get_ticks_msec(),
		"t_all": int(stats.get("_t_mount_begin", Time.get_ticks_msec())),
	}
	_task = KWorkers.track(WorkerThreadPool.add_task(_landmarks_worker.bind(_job), false, "erehwon landmarks"), "erehwon landmarks")


## Close-in spawn worker (~7.5-8.5 s on WorkerThreadPool, overlapped completely with 20+ s of terrain chunk settle):
## Builds BOTH Royal Xanadu exteriors/gardens/port AND 1K PBR interiors/colliders/shop signs/furniture/living world so
## Frame 1 opens with 100% solid, enterable, richly furnished buildings!
func _city_living_worker(J: Dictionary) -> void:
	var T := XaErehwonCityTown.new()
	if not T.load_data() or KWorkers.cancelled():
		return
	var nd := J["node"] as Node3D
	T.build_superficial(nd, Callable(self, "fast_town_height"), true, false)
	if KWorkers.cancelled():
		return
	T.build_detail_interiors(nd, Callable(self, "fast_town_height"), true)
	if KWorkers.cancelled():
		return
	if bool(J.get("staged", false)):
		var q: Array = []
		J["ex_end"] = XsLakeTownsMount._strip(nd, q)
		J["q"] = q
	else:
		_in_cells(nd)
	J["town"] = T


## Far-approach Phase 1 Worker (~3.5-5 s, when approaching from > 2.6 km across Lake Erehwon): colorful Royal Xanadu exteriors,
## Grand Imperial Harbour, boats & ways — stands on screen first while interiors stream right behind!
func _superficial_worker(J: Dictionary) -> void:
	var T := XaErehwonCityTown.new()
	if not T.load_data():
		return
	var nd := J["node"] as Node3D
	T.build_superficial(nd, Callable(self, "fast_town_height"), true, true)
	if bool(J.get("staged", false)):
		var q: Array = []
		J["ex_end"] = XsLakeTownsMount._strip(nd, q)
		J["q"] = q
	else:
		_in_cells(nd)
	J["town"] = T


## Phase 2a Worker (after far-approach superficial): Sprinkled Citadel Gardens, Port, 1K PBR interiors, colliders, [E] shop signs, furniture & RxLivingWorld!
func _city_interiors_worker(J: Dictionary) -> void:
	var T: RefCounted = J.get("town")
	var dh: Node3D = J.get("det_holder")
	if T == null or dh == null or KWorkers.cancelled():
		return
	T.call("build_detail_interiors", dh, Callable(self, "fast_town_height"))
	if KWorkers.cancelled():
		return
	if bool(J.get("staged", false)):
		var q: Array = []
		XsLakeTownsMount._strip(dh, q)
		J["q"] = q
	else:
		_in_cells(dh)


## Phase 2b Landmarks Worker (streamed seamlessly in background right after Royal Xanadu city interiors stand):
## Outdoor hero rigs/setpieces (if deferred from spawn), Two-Horns Fondaco HQ (8 zones) & Pleasure Dome of the Bay (5 zones)!
func _landmarks_worker(J: Dictionary) -> void:
	var dh: Node3D = J.get("det_holder")
	var T: RefCounted = J.get("town")
	if dh == null or KWorkers.cancelled():
		return
	if T != null and bool((T.get("stats") as Dictionary).get("outdoor_rigs_deferred", false)):
		T.call("build_outdoor_rigs", dh, Callable(self, "fast_town_height"))
	if KWorkers.cancelled():
		return
	_build_landmarks_into(dh, J)
	if KWorkers.cancelled():
		return
	if bool(J.get("staged", false)):
		var q: Array = []
		XsLakeTownsMount._strip(dh, q)
		J["q"] = q
	else:
		_in_cells(dh)


## Full Synchronous Worker (for mount_now / headless tests, includes KDocks.audit)
func _full_build_worker(J: Dictionary) -> void:
	var T := XaErehwonCityTown.new()
	if not T.load_data():
		return
	var nd := J["node"] as Node3D
	T.build(nd, null, Callable(self, "fast_town_height"))
	_build_landmarks_into(nd, J)
	_in_cells(nd)
	J["town"] = T


func _build_landmarks_into(nd: Node3D, J: Dictionary) -> void:
	if KWorkers.cancelled():
		return
	if not OS.get_cmdline_user_args().has("--no-two-horns-hq"):
		if _th_mats == null:
			_th_mats = TwoHornsOpen.warm_materials()
		var th := TwoHornsOpen.new()
		th.name = "TwoHornsHQ"
		var th_pos := Vector3(-698.0, -520.0 + 10.5, -2.0)
		th.position = th_pos
		nd.add_child(th)
		J["th_st"] = th.call("build_all", _th_mats, Callable(self, "height_in_town_frame"), th_pos)
		J["two_horns_hq"] = th
	if KWorkers.cancelled():
		return
	if not OS.get_cmdline_user_args().has("--no-bay-dome"):
		if _bd_mats == null:
			_bd_mats = BayDomeOpen.warm_materials()
		var bd := BayDomeOpen.new()
		bd.name = "PleasureDomeOfTheBay"
		bd.position = Vector3(BdPlan.ORIGIN_EREHWON.x, BdPlan.LAKE_LVL_EREHWON, BdPlan.ORIGIN_EREHWON.y)
		nd.add_child(bd)
		J["bd_st"] = bd.call("build_all", _bd_mats)
		J["bay_dome"] = bd


## the walls', rooms' and furniture's shapes in one body a CELL_M cell (xa_shape_body.gd split), not one body the city wide:
## each is let go in its own time when the city is dropped (krator/klet_go.gd)
static func _in_cells(nd: Node3D) -> void:
	for b: Node in nd.find_children("*", "StaticBody3D", true, false):
		if b.has_method("split"):
			for c: Node in b.call("split", CELL_M):
				b.add_child(c)


func _finish() -> void:
	if _job.is_empty():
		return
	if bool(_job.get("sim", false)):
		stats["sim_worker_ms"] = Time.get_ticks_msec() - int(_job["t0"])
		_job = {}
		return
	var phase := str(_job.get("phase", "full"))
	if phase in ["detail", "city_interiors", "landmarks"]:
		var dh: Node3D = _job.get("det_holder")
		if KWorkers.cancelled() or node == null or not is_instance_valid(node):
			if dh != null and is_instance_valid(dh):
				dh.free()
			_job = {}
			return
		if _job.get("two_horns_hq") is Node3D:
			two_horns_hq = _job["two_horns_hq"] as Node3D
			var th_st_d: Dictionary = _job.get("th_st", {})
			stats["two_horns_zones"] = int(th_st_d.get("zones", 0))
		if _job.get("bay_dome") is Node3D:
			bay_dome = _job["bay_dome"] as Node3D
			var bd_st_d: Dictionary = _job.get("bd_st", {})
			stats["bay_dome_zones"] = int(bd_st_d.get("zones", 0))
			stats["bay_dome"] = bd_st_d
		if _job.has("q"):
			var q_det: Array = _job["q"]
			for pr_v: Variant in q_det:
				var pr: Array = pr_v
				if pr[0] == dh:
					pr[0] = node
			if dh != null and is_instance_valid(dh):
				dh.free()
			_job.erase("det_holder")
			_stage = {"phase": phase, "node": node, "q": q_det, "ex_end": 0, "i": 0, "job": _job, "frames": 0, "max_us": 0, "t0": Time.get_ticks_msec()}
			_job = {}
			_stage_step(XsLakeTownsMount.STAGE_MS)
			return
		if dh != null and is_instance_valid(dh):
			var chs := dh.get_children()
			for ch: Node in chs:
				dh.remove_child(ch)
				node.add_child(ch)
			dh.free()
		var J_det := _job
		_job = {}
		_mounted_subphase(phase, J_det)
		return

	if _job.get("town") == null:
		_failed = true
		stats["failed"] += 1
		push_warning("xa_erehwon_city_mount: Erehwon City did not build")
		_job = {}
		return
	var nd := _job["node"] as Node3D
	if phase != "superficial":
		XaErehwonCityTown.add_lamp_lights(nd, laid, Callable(self, "fast_town_height"), 28)
	if _job.get("two_horns_hq") is Node3D:
		two_horns_hq = _job["two_horns_hq"] as Node3D
		var th_st: Dictionary = _job.get("th_st", {})
		stats["two_horns_zones"] = int(th_st.get("zones", 0))
	if _job.get("bay_dome") is Node3D:
		bay_dome = _job["bay_dome"] as Node3D
		var bd_st: Dictionary = _job.get("bd_st", {})
		stats["bay_dome_zones"] = int(bd_st.get("zones", 0))
		stats["bay_dome"] = bd_st
	stats["_t_mount_begin"] = int(_job["t0"])
	if _job.has("q"):
		_stage = {"phase": phase, "node": nd, "q": _job["q"], "ex_end": int(_job.get("ex_end", 0)), "i": 0, "job": _job, "frames": 0, "max_us": 0, "t0": Time.get_ticks_msec()}
		_job = {}
		holder.add_child(nd)
		_stage_step(12.0 if phase in ["superficial", "city_living"] else XsLakeTownsMount.STAGE_MS)
		return
	var J := _job
	_job = {}
	holder.add_child(nd)
	if phase == "superficial":
		_mounted_superficial(nd, J)
	elif phase == "city_living":
		_mounted_city_living(nd, J)
	else:
		_mounted_full(nd, J)


## Phase 1 stands on screen (far approach / mount_superficial_now)!
func _mounted_superficial(nd: Node3D, J: Dictionary) -> void:
	node = nd
	city_interiors_ready = false
	landmarks_ready = false
	detail_ready = false
	town = J["town"] as RefCounted
	if town != null and not (town.get("laid") as Dictionary).is_empty():
		laid = town.get("laid")
	stats["superficial_ms"] = Time.get_ticks_msec() - int(J["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	if auto and not defer_detail and not direct_attach_on_load:
		_start_city_interiors_worker()


## Close-in spawn city stands complete with Royal Xanadu exteriors, gardens, port, 1K PBR interiors, colliders, shop signs & furniture!
func _mounted_city_living(nd: Node3D, J: Dictionary) -> void:
	node = nd
	city_interiors_ready = true
	landmarks_ready = false
	detail_ready = false
	town = J["town"] as RefCounted
	if town != null and not (town.get("laid") as Dictionary).is_empty():
		laid = town.get("laid")
	var dt_ms := Time.get_ticks_msec() - int(J["t0"])
	stats["superficial_ms"] = dt_ms
	stats["city_living_ms"] = dt_ms
	if town != null:
		stats["town"] = (town.get("stats") as Dictionary).duplicate()
	if auto and not defer_detail and not direct_attach_on_load:
		_start_landmarks_worker()


func _mounted_subphase(ph: String, J: Dictionary) -> void:
	if ph in ["detail", "city_interiors"]:
		city_interiors_ready = true
		if node != null and is_instance_valid(node) and node.get_node_or_null("AvenueLamp_0") == null:
			XaErehwonCityTown.add_lamp_lights(node, laid, Callable(self, "fast_town_height"), 28)
		if town != null and not (town.get("laid") as Dictionary).is_empty():
			laid = town.get("laid")
		if town != null:
			stats["town"] = (town.get("stats") as Dictionary).duplicate()
	if ph in ["detail", "landmarks"]:
		landmarks_ready = true
	detail_ready = city_interiors_ready and landmarks_ready
	if not detail_ready:
		stats["city_interiors_ms"] = Time.get_ticks_msec() - int(J["t0"])
		if auto and not defer_detail and not direct_attach_on_load and _task < 0:
			_start_landmarks_worker()
		return
	stats["mounted"] += 1
	stats["detail_ms"] = Time.get_ticks_msec() - int(J["t0"])
	stats["build_ms"] = Time.get_ticks_msec() - int(J.get("t_all", J["t0"]))
	if town != null:
		stats["town"] = (town.get("stats") as Dictionary).duplicate()
	if with_sim:
		if people == null:
			_start_sim()
		else:
			_sim_awake(true)


func _mounted_full(nd: Node3D, J: Dictionary) -> void:
	node = nd
	city_interiors_ready = true
	landmarks_ready = true
	detail_ready = true
	town = J["town"] as RefCounted
	if town != null and not (town.get("laid") as Dictionary).is_empty():
		laid = town.get("laid")
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(J["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	if with_sim:
		if people == null:
			_start_sim()
		else:
			_sim_awake(true)


## Flush Erehwon City's spawn build (`city_living` when close, or `superficial`) so Frame 1 opens with solid, furnished buildings!
func flush_exterior_stage(wait_ms: int = 0) -> bool:
	var deadline := Time.get_ticks_msec() + maxi(0, wait_ms)
	if _task >= 0 and str(_job.get("phase", "")) in ["superficial", "city_living", "city_interiors"]:
		if not KWorkers.join(_task, "erehwon spawn", maxi(0, wait_ms)):
			return false
		_task = -1
		_finish()
	while not _stage.is_empty() and str(_stage.get("phase", "")) in ["superficial", "city_living", "city_interiors"]:
		_stage_step(-1.0)
	if node != null and not city_interiors_ready and Time.get_ticks_msec() < deadline:
		if _task < 0:
			_job = {
				"phase": "city_interiors",
				"det_holder": Node3D.new(),
				"town": town,
				"staged": false,
				"t0": Time.get_ticks_msec(),
				"t_all": int(stats.get("_t_mount_begin", Time.get_ticks_msec())),
			}
			_city_interiors_worker(_job)
			_finish()
	return node != null


## parts added until `budget_ms` of this frame is spent (< 0: all of them)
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
	var ph := str(_stage.get("phase", "full"))
	stats["stage_" + ph] = {"parts": q.size(), "frames": int(_stage["frames"]), "max_ms": snappedf(int(_stage["max_us"]) / 1000.0, 0.1),
		"ms": Time.get_ticks_msec() - int(_stage["t0"])}
	var done := _stage
	_stage = {}
	if ph == "superficial":
		_mounted_superficial(done["node"] as Node3D, done["job"])
	elif ph == "city_living":
		_mounted_city_living(done["node"] as Node3D, done["job"])
	elif ph in ["detail", "city_interiors", "landmarks"]:
		_mounted_subphase(ph, done["job"])
	else:
		_mounted_full(done["node"] as Node3D, done["job"])


## the city dropped before it was all in: the parts not yet added freed here, those that are in over frames, as a whole one's
func _stage_cancel() -> void:
	var q: Array = _stage["q"]
	for k in range(int(_stage["i"]), q.size()):
		var c: Node = (q[k] as Array)[1]
		if is_instance_valid(c) and c.get_parent() == null:
			c.free()
	stats["let_go"] = {}
	_going = KLetGo.start(_stage["node"] as Node, stats["let_go"])
	node = null
	city_interiors_ready = false
	landmarks_ready = false
	detail_ready = false
	two_horns_hq = null
	bay_dome = null
	town = null
	_sim_awake(false)
	_stage = {}


# ------------------------------------------------------------------------------------------------- the city's people
func _start_sim() -> void:
	people = Node3D.new()
	people.name = "ErehwonPeople"
	people.transform = xf
	holder.add_child(people)
	var cr: Node3D = null
	if with_crowd and KratorSimCrowd.has_character_pieces():
		cr = KratorSimCrowd.new()
		cr.name = "ErehwonSimCrowd"
		cr.set("mode", "erewhon")
		cr.set("ground_fn", Callable(self, "height_in_town_frame"))
		cr.set("cloth_hero_dist", 0.0)
	_sim_new = PlacedErehwonSim.new()
	_sim_new.name = "ErehwonSim"
	_sim_new.set("budget_ms", PlacedErehwonSim.TICK_MS)
	var day := 30.0
	var hour := 9.5
	var host := holder.get_parent()
	while host != null and not ("sky" in host and host.get("sky") != null):
		host = host.get_parent()
	if host != null:
		day = float((host.get("sky") as Object).get("day"))
		hour = float((host.get("sky") as Object).get("hour"))
	var a: Array = PlacedErehwonSim.adapt(laid, Callable(self, "height_in_town_frame"))
	var on_worker: Array = []
	for st: Array in _sim_new.call("setup_steps", a[0], a[1], day, hour, cr):
		if SIM_ON_WORKER.has(str(st[0])):
			on_worker.append(st)
			continue
		if str(st[0]) == "caravans":
			# (its rigs are nodes of the sim's: it is in the tree from here)
			_sim_steps.append(func() -> void: people.add_child(_sim_new))
		_sim_steps.append(_sim_new.call.bind("run_step", st))
	_sim_steps.append(func() -> void:
		if cr != null:
			people.add_child(cr)
		crowd = cr
		sim = _sim_new
		_sim_new = null
		if two_horns_hq != null and is_instance_valid(two_horns_hq):
			two_horns_hq.set("sim_ref", sim)
		_tell_floors())
	_job = {"sim": true, "t0": Time.get_ticks_msec()}
	_task = KWorkers.track(WorkerThreadPool.add_task(_sim_worker.bind(_sim_new, on_worker), false, "erehwon city people"), "erehwon city people")
	if cr != null:
		_dress = KWorkers.track(WorkerThreadPool.add_task(KratorSimCrowd.prewarm.bind(PlacedErehwonSim.pool_specs()), false, "erehwon city clothes"), "erehwon city clothes")


## the setup's plain data: no node is made and nothing here is in the tree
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


## the people up at once (a shot, a test)
func _sim_now() -> void:
	if _dress >= 0:
		KWorkers.join(_dress)
		_dress = -1
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		_finish()
	_run_sim_steps(_sim_steps.size())


## the drawn city's solid bodies nobody stands on: all but its plinths and its garden paving
const FLOORS := ["PlinthColliders", "GardenColliders", "RxGardenColliders", "RxSpecialColliders", "Port", "TwoHornsHQBodies", "BayDomeBodies", "BayDomeColliders", "ImperialHarbourBodies", "ImperialHarbourColliders"]
func _tell_floors() -> void:
	if sim == null or node == null:
		return
	var out := {}
	for b: Node in node.find_children("*", "CollisionObject3D", true, false):
		var p_nm := str(b.get_parent().name) if b.get_parent() != null else ""
		if not FLOORS.has(str(b.name)) and not FLOORS.has(p_nm):
			out[(b as CollisionObject3D).get_rid()] = true
	sim.set("not_floor", out)
	var lw := node.get_node_or_null("RxLivingWorld")
	if lw != null and lw.get("city_seats") != null:
		sim.set("seats", lw.get("city_seats"))


## asleep while the drawn city is dropped, its books and its people as they were; awake, the clock's next tick moves them on
func _sim_awake(on: bool) -> void:
	if people == null:
		return
	if on:
		_tell_floors()
	people.visible = on
	people.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


func contains_underground(world_p: Vector3) -> bool:
	if two_horns_hq != null and is_instance_valid(two_horns_hq) and bool(two_horns_hq.call("contains_underground", world_p)):
		return true
	if bay_dome != null and is_instance_valid(bay_dome) and bool(bay_dome.call("contains_underground", world_p)):
		return true
	return false


## the city's day: its sim stepped to the world's clock, seen from the eye in the town's own frame
func tick(dt: float, day: float, hour: float, cam: Vector3) -> void:
	if two_horns_hq != null and is_instance_valid(two_horns_hq):
		two_horns_hq.call("update_lights", cam)
	if bay_dome != null and is_instance_valid(bay_dome):
		var host := holder.get_parent() if holder != null else null
		var sky_obj: Object = host.get("sky") if (host != null and "sky" in host) else null
		bay_dome.call("tick", dt, hour, cam, sky_obj)
	# (here, not in update(): that one is not called while another town builds)
	if _dress >= 0 and KWorkers.pump(_dress):
		KWorkers.join(_dress)
		_dress = -1
	if _dress < 0 and _task < 0 and node != null and _sim_steps.size() == 1:
		_run_sim_steps(1)
	if sim == null or node == null or not is_instance_valid(sim) or not people.visible:
		return
	sim.call("tick_frame", dt, day, hour, people.global_transform.affine_inverse() * cam)


func shutdown() -> void:
	auto = false
	if _task >= 0:
		KWorkers.join(_task, "erehwon")
		_task = -1
	if _dress >= 0:
		KWorkers.join(_dress, "erehwon clothes")
		_dress = -1
	if _job.has("q") and _job["q"] is Array:
		var jq: Array = _job["q"]
		for k in range(jq.size() - 1, -1, -1):
			var c: Variant = (jq[k] as Array)[1]
			if c is Node and is_instance_valid(c) and (c as Node).get_parent() == null:
				(c as Node).free()
		jq.clear()
	for nk: String in ["det_holder", "node"]:
		if _job.get(nk) is Node and is_instance_valid(_job[nk]) and (_job[nk] as Node).get_parent() == null:
			(_job[nk] as Node).free()
	_job = {}
	if not _stage.is_empty():
		var sq: Array = _stage.get("q", [])
		for k2 in range(sq.size() - 1, int(_stage.get("i", 0)) - 1, -1):
			var c2: Variant = (sq[k2] as Array)[1]
			if c2 is Node and is_instance_valid(c2) and (c2 as Node).get_parent() == null:
				(c2 as Node).free()
		_stage = {}
	_sim_steps.clear()
	if _sim_new != null and is_instance_valid(_sim_new) and _sim_new.get_parent() == null:
		_sim_new.free()
	_sim_new = null
