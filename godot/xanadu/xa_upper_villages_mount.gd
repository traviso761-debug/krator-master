extends RefCounted
## Multi-village open-world mount & `KTown*` simulation streamer for the 9 Upper Lake Shore & Ring Villages
## (`res://xanadu/xa_upper_villages_mount.gd`, reading `res://data/xanadu-lake-shore/upper-villages-laid.json`):
##   - **3 Grēt-Āil Shore Villages** (`XAN_TUNE.islands`):
##     `great_isle_west` (`West-Ēn`, pop. 250), `great_isle_north` (`Nōr-Shōr`, pop. 200),
##     `great_isle_east` (`Īst-Ēn`, pop. 150) — seated on Great Isle's dry waterline (`-520.0 m`) with moored boats;
##   - **6 Phēr Ring Farming Villages** (`XAN_TUNE.pherRing`):
##     `pher_farm_1..6` (`xan.pher/hamlet/farm-1..6`, pop. 240 each) — seated on Phēr's northern fertile valley benches.
##
## Cuts smooth localized benches into `XaRegion` (`mask == 0` over Lake Erehwon water & rivers), keeps wild flora and
## `MeadowSward` off all building footprints, fields, greens & ways, builds buildings/ways/boats/lamps via
## `XsLakeTownBuild`, and runs an embodied `XaUpperLakeSim` per village within `mount_r`.

const KWorkers := preload("res://krator/kworkers.gd")
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaUpperLakeSim := preload("res://xanadu/xa_upper_lake_sim.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")

const LAID_PATH := "res://data/xanadu-lake-shore/upper-villages-laid.json"
const LAKE_Y := -520.0
const KEEP_BIN := 4.0
const LOT_PAD := 2.4
const WAY_PAD := 1.1
const WARM_K := 2.0
const FLOORS := ["SoloPlinths", "PlinthBody"]
const SIM_ON_WORKER := ["nav", "lots", "gathering", "people_open", "depots", "containers_open", "containers", "keeps",
	"people", "posts", "seats", "stocks", "accounts", "goods", "ledger", "clock", "supply", "warm"]

var region: RefCounted = null
var holder: Node3D = null
var laid: Dictionary = {}
var villages: Array = []
var cut_records: Array = []
var keep_bins := {}
var auto := DisplayServer.get_name() != "headless"
var with_sim := not OS.get_cmdline_user_args().has("--no-upper-lake-sim")
var with_crowd := DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--no-upper-lake-crowd")
var stats := {"villages": 0, "cuts": 0, "mounted": 0, "dropped": 0, "failed": 0, "keep_bins": 0, "built": {}, "sims": {}}

var _city: KratorMultikitCity = null
var _all_proto_lots: Array = []
var _task := -1
var _dress := -1
var _sim_queue: Array = []
var _warm_failed := false
var _job: Dictionary = {}


func setup(p_region: RefCounted, p_holder: Node3D, p_laid_path: String = LAID_PATH) -> int:
	region = p_region
	holder = p_holder
	if region == null or holder == null or not FileAccess.file_exists(p_laid_path):
		return 0
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(p_laid_path))
	if not (doc is Dictionary):
		return 0
	laid = doc as Dictionary
	villages.clear()
	cut_records.clear()
	_all_proto_lots.clear()
	var uv_ck := ""
	var cached_seats: Dictionary = {}
	var cached_cuts: Array = []
	var uv_hit := false
	if KBuildCache.enabled():
		uv_ck = KBuildCache.key(["xa_upper_villages_cuts_v1", region.get("off"), KBuildCache.file_hash(p_laid_path), KBuildCache.file_hash("res://xanadu/xa_upper_villages_mount.gd")], ["res://krator/kbuild_cache.gd"])
		var cr_res := KBuildCache.load_entry("xa_upper_villages_cuts", uv_ck)
		if cr_res != null and cr_res.has_meta("d") and cr_res.get_meta("d") is Dictionary:
			var ud: Dictionary = cr_res.get_meta("d")
			if ud.get("seats") is Dictionary and ud.get("cuts") is Array:
				cached_seats = ud["seats"]
				cached_cuts = ud["cuts"]
				uv_hit = not cached_cuts.is_empty()
	var built_seats: Dictionary = {}

	for v_v: Variant in (laid.get("villages", []) as Array):
		var v: Dictionary = v_v
		var vkey := str(v["key"])
		var sp: Array = v.get("origin_sphere", [-237000.0, -71000.0])
		var is_isle := bool(v.get("is_island", false))
		var rot := float(v.get("rot_rad", 0.0))
		var ctr: Array = v.get("centre", [0.0, 0.0])
		var origin_sc := Vector2.ZERO
		var cy := LAKE_Y
		if uv_hit and cached_seats.has(vkey):
			var cs_entry: Array = cached_seats[vkey]
			origin_sc = cs_entry[0] as Vector2
			cy = float(cs_entry[1])
		else:
			origin_sc = region.call("sphere_to_scene", float(sp[0]), float(sp[1]))
			if not is_isle:
				origin_sc = _ensure_dry_inland_seat(origin_sc)
			var xf_tmp := Transform3D(Basis(Vector3.UP, rot), Vector3(origin_sc.x, 0.0, origin_sc.y))
			var c_sc := xf_tmp * Vector3(float(ctr[0]), 0.0, float(ctr[1]))
			cy = float(region.call("height_at", c_sc.x, c_sc.z))
			built_seats[vkey] = [origin_sc, cy]
		var xf := Transform3D(Basis(Vector3.UP, rot), Vector3(origin_sc.x, 0.0, origin_sc.y))

		for L_v: Variant in (v.get("lots", []) as Array):
			_all_proto_lots.append((L_v as Dictionary).duplicate())
		for B_v: Variant in (v.get("boats", []) as Array):
			_all_proto_lots.append((B_v as Dictionary).duplicate())

		if not uv_hit:
			var cr := _build_cut_record(v, origin_sc, rot)
			if not cr.is_empty():
				if region.get("region_streams") is Array:
					var rstreams: Array = region.get("region_streams")
					var cr_box: Rect2 = (cr["box"] as Rect2).grow(220.0)
					var sids: Array = []
					for rs_v: Variant in rstreams:
						var rsd: Dictionary = rs_v
						var bb: Array = rsd.get("box", [])
						if bb.size() == 4:
							var rbox := Rect2(float(bb[0]), float(bb[1]), float(bb[2]) - float(bb[0]), float(bb[3]) - float(bb[1]))
							if not cr_box.intersects(rbox):
								continue
						sids.append(str(rsd.get("id", "")))
					if not sids.is_empty():
						XsLakeMount.keep_off_rivers(cr, rstreams, sids)
				cut_records.append(cr)

		villages.append({
			"key": vkey,
			"id": str(v.get("id", vkey)),
			"name": str(v.get("name", vkey)),
			"trade": str(v.get("trade", "fishery")),
			"is_island": is_isle,
			"doc": v,
			"origin_sc": origin_sc,
			"rot": rot,
			"xf": xf,
			"centre_xz": Vector2(float(ctr[0]), float(ctr[1])),
			"centre_local": Vector3(float(ctr[0]), cy + 12.0, float(ctr[1])),
			"mount_r": float(v.get("mount_r", 3800.0)),
			"drop_r": float(v.get("drop_r", 6800.0)),
			"node": null,
			"people": null,
			"crowd": null,
			"sim": null,
			"sim_new": null,
			"asleep": false,
			"failed": false,
		})

	if uv_hit:
		cut_records = cached_cuts
	elif uv_ck != "" and not cut_records.is_empty():
		var sr := Resource.new()
		sr.set_meta("d", {"seats": built_seats, "cuts": cut_records})
		KBuildCache.save_entry("xa_upper_villages_cuts", uv_ck, sr)

	XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	if hlp != null:
		hlp.call("make_moonglass_material", 1.35, 1.4)
	stats["villages"] = villages.size()
	stats["cuts"] = cut_records.size()
	return villages.size()


func _ensure_dry_inland_seat(sc0: Vector2) -> Vector2:
	var h0 := float(region.call("height_at", sc0.x, sc0.y))
	var lk0: Dictionary = region.call("lake_at", sc0.x, sc0.y)
	var riv0 := bool(region.call("river_in_bed", sc0.x, sc0.y))
	if h0 > LAKE_Y + 4.0 and lk0.is_empty() and not riv0:
		return sc0
	for r: float in [80.0, 180.0, 320.0, 480.0, 680.0]:
		for k in range(24):
			var a := TAU * float(k) / 24.0
			var q := sc0 + Vector2(cos(a), sin(a)) * r
			var qh := float(region.call("height_at", q.x, q.y))
			if qh > LAKE_Y + 6.0 and (region.call("lake_at", q.x, q.y) as Dictionary).is_empty() and not bool(region.call("river_in_bed", q.x, q.y)):
				return q
	return sc0


func _build_cut_record(v: Dictionary, origin_sc: Vector2, rot: float) -> Dictionary:
	var is_isle := bool(v.get("is_island", false))
	var ghalf := 160.0
	var gcell := 4.0
	var gn := int(round(2.0 * ghalf / gcell)) + 1
	var xf := Transform3D(Basis(Vector3.UP, rot), Vector3(origin_sc.x, 0.0, origin_sc.y))
	var level := float(region.call("height_at", origin_sc.x, origin_sc.y))
	if is_isle:
		level = LAKE_Y
	# Smooth local heights gently around lot centres while keeping Lake Erehwon water (y <= -519.6) untouched
	var grid := PackedFloat32Array()
	grid.resize(gn * gn)
	for j in range(gn):
		var lz := -ghalf + float(j) * gcell
		for i in range(gn):
			var lx := -ghalf + float(i) * gcell
			var p3 := xf * Vector3(lx, 0.0, lz)
			var h_raw := float(region.call("height_at", p3.x, p3.z))
			var h_avg := h_raw * 2.0
			for o: Vector2 in [Vector2(10.0, 0.0), Vector2(-10.0, 0.0), Vector2(0.0, 10.0), Vector2(0.0, -10.0)]:
				var q3 := xf * Vector3(lx + o.x, 0.0, lz + o.y)
				h_avg += float(region.call("height_at", q3.x, q3.z))
			h_avg /= 6.0
			if is_isle and lz >= 10.0:
				h_avg = maxf(h_avg, LAKE_Y + 1.1)
			grid[j * gn + i] = h_avg - level

	var cut_cell := 10.0
	var mn := int(round(2.0 * ghalf / cut_cell)) + 1
	var mask := PackedFloat32Array()
	mask.resize(mn * mn)
	for j2 in range(mn):
		var lz2 := -ghalf + float(j2) * cut_cell
		for i2 in range(mn):
			var lx2 := -ghalf + float(i2) * cut_cell
			if is_isle and lz2 <= 8.0:
				mask[j2 * mn + i2] = 0.0
				continue
			var p_chk := xf * Vector3(lx2, 0.0, lz2)
			if not is_isle and float(region.call("height_at", p_chk.x, p_chk.z)) <= LAKE_Y + 0.5:
				mask[j2 * mn + i2] = 0.0
				continue
			var wz := smoothstep(8.0, 24.0, lz2) * (1.0 - smoothstep(112.0, 148.0, lz2)) if is_isle else (1.0 - smoothstep(84.0, 136.0, absf(lz2)))
			var wx := 1.0 - smoothstep(78.0, 132.0, absf(lx2))
			var edge := 1.0 - smoothstep(ghalf - 36.0, ghalf - 6.0, maxf(absf(lx2), absf(lz2)))
			mask[j2 * mn + i2] = clampf(wx * wz * edge * 0.72, 0.0, 1.0)

	var bx := Rect2(origin_sc, Vector2.ZERO)
	for sx: float in [-ghalf, ghalf]:
		for sz: float in [-ghalf, ghalf]:
			var p_b := xf * Vector3(sx, 0.0, sz)
			bx = bx.expand(Vector2(p_b.x, p_b.z))
	return {
		"key": "uv_" + str(v["key"]),
		"pin": origin_sc,
		"rot": rot + PI,
		"c0": 0.0,
		"c1": 0.0,
		"level": level,
		"grid": grid,
		"gn": gn,
		"gcell": gcell,
		"ghalf": ghalf,
		"mcell": cut_cell,
		"mn": mn,
		"mask": mask,
		"box": bx,
	}


func village_of(key: String) -> Dictionary:
	for V_v: Variant in villages:
		var V: Dictionary = V_v
		if str(V["key"]) == key or str(V["id"]) == key:
			return V
	return {}


func view_entries() -> Array:
	var out: Array = []
	for V_v: Variant in villages:
		var V: Dictionary = V_v
		var cxz: Vector2 = V["centre_xz"]
		var c3: Vector3 = (V["xf"] as Transform3D) * Vector3(cxz.x, 0.0, cxz.y)
		var e3: Vector3 = (V["xf"] as Transform3D) * Vector3(120.0, 0.0, -220.0)
		var is_ring := str(V.get("key", "")).begins_with("pher-") or not bool((V.get("doc", {}) as Dictionary).get("shore", true))
		var prefix := "Ring village" if is_ring else "Upper Lake village"
		out.append({
			"label": "%s · %s" % [prefix, str(V["name"])],
			"scene_eye": Vector3(e3.x, 90.0, e3.z),
			"scene_at": Vector3(c3.x, 8.0, c3.z),
			"back": 245.0,
		})
	return out


func _stamp_scene(p: Vector2) -> void:
	keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))] = true


func keep_plants(flora: Object) -> void:
	if flora == null or villages.is_empty():
		return
	var trs: Array = flora.get("towns_r")
	keep_bins.clear()
	for V_v: Variant in villages:
		var V: Dictionary = V_v
		var xf: Transform3D = V["xf"]
		var doc: Dictionary = V["doc"]
		var ctr: Vector2 = V["centre_xz"]
		var c3 := xf * Vector3(ctr.x, 0.0, ctr.y)
		trs.append([c3.x, c3.z, 115.0, 195.0])
		for L_v: Variant in (doc.get("lots", []) as Array):
			var L: Dictionary = L_v
			var lx := float(L["x"])
			var lz := float(L["z"])
			var ry := float(L.get("ry", 0.0))
			var ca := cos(ry)
			var sa := sin(ry)
			var w := float(L.get("w", 8.0)) + 2.0 * LOT_PAD
			var d := float(L.get("d", 8.0)) + 2.0 * LOT_PAD
			var u := -w * 0.5
			while u <= w * 0.5 + 0.01:
				var vv := -d * 0.5
				while vv <= d * 0.5 + 0.01:
					var s := xf * Vector3(lx + u * ca + vv * sa, 0.0, lz - u * sa + vv * ca)
					_stamp_scene(Vector2(s.x, s.z))
					vv += KEEP_BIN * 0.5
				u += KEEP_BIN * 0.5
		for w_v: Variant in (doc.get("ways", []) as Array):
			var w: Dictionary = w_v
			var half := float(w.get("w", 4.8)) * 0.5 + WAY_PAD
			var pts: Array = w.get("pts", [])
			for k in range(1, pts.size()):
				var a := Vector2(float(pts[k - 1][0]), float(pts[k - 1][1]))
				var b := Vector2(float(pts[k][0]), float(pts[k][1]))
				var dir := (b - a).normalized()
				var nrm := Vector2(-dir.y, dir.x)
				var m := maxi(1, int(ceil(a.distance_to(b) / (KEEP_BIN * 0.5))))
				for q in range(m + 1):
					var c := a.lerp(b, float(q) / float(m))
					var ss := -half
					while ss <= half + 0.01:
						var tp := c + nrm * ss
						var s3 := xf * Vector3(tp.x, 0.0, tp.y)
						_stamp_scene(Vector2(s3.x, s3.z))
						ss += KEEP_BIN * 0.5
	stats["keep_bins"] = keep_bins.size()
	var tb: Dictionary = flora.get("trail_bins")
	tb.merge(keep_bins)


func is_busy() -> bool:
	return _task >= 0 or _sim_queue.size() > 1


func any_crowd_dressing() -> bool:
	for V_v: Variant in villages:
		var cr := (V_v as Dictionary).get("crowd") as Node3D
		if cr == null or not is_instance_valid(cr) or not cr.is_inside_tree():
			continue
		var specs: Variant = cr.get("spawn_specs")
		if specs is Array and int(cr.get("_spawn_cursor")) < (specs as Array).size():
			return true
		if int(cr.get("_wear_task")) >= 0:
			return true
	return false


func _village_height_fn(V: Dictionary) -> Callable:
	var xf_v: Transform3D = V["xf"]
	var reg_ref := region
	return func(x: float, z: float) -> float:
		var s := xf_v * Vector3(x, 0.0, z)
		return float(reg_ref.call("height_at", s.x, s.z))


func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree() or villages.is_empty():
		return
	var hxf := holder.global_transform
	for V_v: Variant in villages:
		var V: Dictionary = V_v
		var nd: Node3D = V.get("node")
		if nd != null and is_instance_valid(nd):
			var p: Vector3 = hxf * ((V["xf"] as Transform3D) * (V["centre_local"] as Vector3))
			if p.distance_to(cam_global) > float(V["drop_r"]):
				nd.queue_free()
				V["node"] = null
				stats["dropped"] += 1
				_sim_awake(V, false)
	if _dress >= 0 and KWorkers.pump(_dress):
		KWorkers.join(_dress)
		_dress = -1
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
		return
	if not auto:
		return
	var best_v: Dictionary = {}
	var best_d := INF
	for V_v: Variant in villages:
		var V: Dictionary = V_v
		if V.get("node") != null or bool(V.get("failed", false)):
			continue
		var p: Vector3 = hxf * ((V["xf"] as Transform3D) * (V["centre_local"] as Vector3))
		var d := p.distance_to(cam_global)
		if d < best_d:
			best_d = d
			best_v = V
	if best_v.is_empty():
		return
	if _city == null and not _warm_failed and best_d < float(best_v["mount_r"]) * WARM_K:
		_job = {"warm": true, "t0": Time.get_ticks_msec()}
		_task = KWorkers.track(WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "upper villages kit pack"), "upper villages kit pack")
		return
	if best_d < float(best_v["mount_r"]):
		_job = _new_build_job(best_v)
		_task = KWorkers.track(WorkerThreadPool.add_task(_build_worker.bind(_job), false, "upper village " + str(best_v["key"])), "upper village " + str(best_v["key"]))


func mount_now(only_key: String = "", near_cam: Vector3 = Vector3.INF) -> void:
	if holder == null or villages.is_empty():
		return
	if _dress >= 0:
		KWorkers.join(_dress)
		_dress = -1
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		_finish()
	_run_sim_queue(1 << 20)
	var hxf := holder.global_transform if holder.is_inside_tree() else holder.transform
	for V_v: Variant in villages:
		var V: Dictionary = V_v
		if only_key != "" and str(V["key"]) != only_key and str(V["id"]) != only_key:
			continue
		if near_cam != Vector3.INF and only_key == "":
			var p: Vector3 = hxf * ((V["xf"] as Transform3D) * (V["centre_local"] as Vector3))
			if p.distance_to(near_cam) > float(V["mount_r"]):
				continue
		if V.get("node") != null:
			if with_sim:
				if V.get("people") == null:
					_start_sim(V, true)
					_run_sim_queue(1 << 20)
				else:
					_sim_awake(V, true)
			continue
		_job = _new_build_job(V)
		_job["sync"] = true
		_build_worker(_job)
		_finish()
		_run_sim_queue(1 << 20)


func _new_build_job(V: Dictionary) -> Dictionary:
	var nd := Node3D.new()
	nd.name = ("UpperVillage_" + str(V["key"])).validate_node_name()
	nd.transform = V["xf"] as Transform3D
	return {"V": V, "node": nd, "t0": Time.get_ticks_msec()}


func _warm_worker(J: Dictionary) -> void:
	J["city"] = XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), _all_proto_lots)


func _resolved_lots(doc: Dictionary, h_fn: Callable) -> Array:
	var out: Array = []
	for L_v: Variant in (doc.get("lots", []) as Array):
		var L: Dictionary = (L_v as Dictionary).duplicate()
		var lx := float(L["x"])
		var lz := float(L["z"])
		if bool(L.get("water_quay", false)):
			L["y"] = maxf(LAKE_Y + 1.65, float(h_fn.call(lx, lz)) + 0.15)
		else:
			var hi := float(h_fn.call(lx, lz))
			var lo := hi
			var ry := float(L.get("ry", 0.0))
			var ca := cos(ry); var sa := sin(ry)
			var w := float(L.get("w", 10.0)); var d := float(L.get("d", 10.0))
			for sx: float in [-0.4, 0.4]:
				for sz: float in [-0.4, 0.4]:
					var gh := float(h_fn.call(lx + sx * w * ca + sz * d * sa, lz - sx * w * sa + sz * d * ca))
					hi = maxf(hi, gh); lo = minf(lo, gh)
			L["y"] = lerpf(lo, hi, 0.78) + 0.06
			L["base"] = minf(lo, float(L["y"]))
		out.append(L)
	return out


func _build_worker(J: Dictionary) -> void:
	var V: Dictionary = J["V"]
	var doc: Dictionary = V["doc"]
	var nd: Node3D = J["node"]
	if _city == null:
		_city = XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), _all_proto_lots)
	var h_fn := _village_height_fn(V)
	var bl := _resolved_lots(doc, h_fn)
	var ways: Array = doc.get("ways", []) as Array
	var prev_chunk := _city.chunk_m
	_city.chunk_m = 512.0
	var st := XsLakeTownBuild.build_buildings(nd, bl, _city, h_fn, ways)
	_city.chunk_m = 0.0
	var blots: Array = []
	for b_v: Variant in (doc.get("boats", []) as Array):
		var b: Dictionary = (b_v as Dictionary).duplicate()
		b["y"] = LAKE_Y + float(b.get("y", 0.08))
		blots.append(b)
	if not blots.is_empty():
		var br := _city.build_plan({"lots": blots}, {})
		br.name = "Boats"
		nd.add_child(br)
		st["boats_placed"] = int((br.get_meta("report", {}) as Dictionary).get("standing_lots", 0))
	_city.chunk_m = prev_chunk
	st["ways"] = XsLakeTownBuild.build_ways(nd, ways, h_fn, bl)
	J["stats"] = st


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
			stats["failed"] += 1
		else:
			stats["warm_ms"] = Time.get_ticks_msec() - int(_job["t0"])
		_job = {}
		return
	var V: Dictionary = _job["V"]
	var nd: Node3D = _job["node"]
	var st: Dictionary = _job.get("stats", {})
	var sync_sim := bool(_job.get("sync", false))
	if st.is_empty():
		V["failed"] = true
		stats["failed"] += 1
		nd.queue_free()
		_job = {}
		return
	holder.add_child(nd)
	V["node"] = nd
	V["stats"] = st
	stats["mounted"] += 1
	(stats["built"] as Dictionary)[str(V["key"])] = st
	_job = {}
	if with_sim:
		if V.get("people") == null:
			_start_sim(V, sync_sim)
		else:
			_sim_awake(V, true)


func _start_sim(V: Dictionary, sync_now: bool = false) -> void:
	var vkey := str(V["key"])
	var ppl := Node3D.new()
	ppl.name = ("UpperVillagePeople_" + vkey).validate_node_name()
	ppl.transform = V["xf"] as Transform3D
	holder.add_child(ppl)
	V["people"] = ppl
	var h_fn := _village_height_fn(V)
	var cr: Node3D = null
	if with_crowd and KratorSimCrowdScript.has_character_pieces():
		cr = KratorSimCrowdScript.new()
		cr.name = ("UpperVillageCrowd_" + vkey).validate_node_name()
		cr.set("mode", "gihon")
		cr.set("external_sim_driven", true)
		cr.set("ground_fn", h_fn)
		cr.set("cloth_hero_dist", 0.0)
	var sm := XaUpperLakeSim.new()
	sm.name = ("UpperVillageSim_" + vkey).validate_node_name()
	sm.set("site_key", vkey)
	sm.set("trade_kind", str(V.get("trade", "fishery")))
	sm.set("is_island", bool(V.get("is_island", false)))
	sm.set("budget_ms", XaUpperLakeSim.TICK_MS)
	V["sim_new"] = sm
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
	var a: Array = XaUpperLakeSim.adapt_upper_village_doc(V["doc"] as Dictionary, h_fn)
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
		V["crowd"] = cr
		V["sim"] = sm
		V["sim_new"] = null
		V["asleep"] = false
		_tell_floors(V)
		(stats["sims"] as Dictionary)[vkey] = sm.call("city_report")})
	if sync_now:
		_sim_worker(sm, on_worker)
		if cr != null:
			KratorSimCrowdScript.prewarm(sm.call("pool_specs"))
		_run_sim_queue(1 << 20)
	else:
		_job = {"sim": true, "t0": Time.get_ticks_msec()}
		_task = KWorkers.track(WorkerThreadPool.add_task(_sim_worker.bind(sm, on_worker), false, "upper village people " + vkey), "upper village people " + vkey)
		if cr != null:
			_dress = KWorkers.track(WorkerThreadPool.add_task(KratorSimCrowdScript.prewarm.bind(sm.call("pool_specs")), false, "upper village clothes " + vkey), "upper village clothes " + vkey)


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


func _tell_floors(V: Dictionary) -> void:
	var sm: Node3D = V.get("sim")
	var nd: Node3D = V.get("node")
	if sm == null or nd == null or not is_instance_valid(sm) or not is_instance_valid(nd):
		return
	var out := {}
	for b: Node in nd.find_children("*", "CollisionObject3D", true, false):
		if not FLOORS.has(str(b.name)):
			out[(b as CollisionObject3D).get_rid()] = true
	var ppl: Node3D = V.get("people")
	if ppl != null and is_instance_valid(ppl):
		for b2: Node in ppl.find_children("*", "CollisionObject3D", true, false):
			out[(b2 as CollisionObject3D).get_rid()] = true
	sm.set("not_floor", out)


func _sim_awake(V: Dictionary, on: bool) -> void:
	var ppl: Node3D = V.get("people")
	if ppl == null or not is_instance_valid(ppl):
		return
	V["asleep"] = not on
	if on:
		_tell_floors(V)
	ppl.visible = on
	ppl.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


func tick(dt: float, day: float, hour: float, cam_global: Vector3) -> void:
	if _dress >= 0 and KWorkers.pump(_dress):
		KWorkers.join(_dress)
		_dress = -1
	if _dress < 0 and _task < 0 and not _sim_queue.is_empty():
		_run_sim_queue(1)
	for V_v: Variant in villages:
		var V: Dictionary = V_v
		var nd: Node3D = V.get("node")
		var sm: Node3D = V.get("sim")
		var ppl: Node3D = V.get("people")
		if nd == null or sm == null or ppl == null or not is_instance_valid(sm) or not ppl.visible:
			continue
		sm.call("tick_frame", dt, day, hour, ppl.global_transform.affine_inverse() * cam_global)
