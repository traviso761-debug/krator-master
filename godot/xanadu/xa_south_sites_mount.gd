extends RefCounted
## Multi-site open-world mount for the 8 Lake Erehwon Island & South-Shore Rim Sites (`res://data/south-sites/`):
##   - `gret_ail`     (`sgretail0001`): Grēṭ-Āil — Order of the Azure Dream Head Monastery & Summit High Kora
##   - `bay_isle`     (`xl.bay-isle`):  Bē-Āil — Sultan's Fishponds & Royal Char-Bagh Visit Pavilion
##   - `west_isle`    (`xl.west-isle`): Wesṭ-Āil — Fishermen's Isle off Chāph-Phlēl
##   - `east_isle`    (`xl.east-isle`): Lāiṭ-Hāus — East-Channel Reef Bastion, Lighthouse & Customs Islet
##   - `flashing_eye` (`sflasheye01`):  The Flashing Eye / Red Monastery on the East Volcano Lip
##   - `beacon`       (`sbeacon00001`): The Beacon / Yellow Monastery & Sultan's Watch Fort over the Rift
##   - `march_west`   (`smarchw0001`):  West Watch Fort — Scarp Bastion & Frontier Garrison
##   - `march_south`  (`smarchs0001`):  South Watch Fort — Gold March Road Fortress
##
## Shares one `KratorMultikitCity` across all 8 sites, registers localized `XsLakeMount`-compatible `town_cuts`
## before terrain chunks build, keeps `XaFlora` / `MeadowSward` off all footprints & ways, and builds/drops
## each site on a serialized `WorkerThreadPool` task as the camera moves across the south basin & rim.

const KWorkers := preload("res://krator/kworkers.gd")
const XaSouthSitesTown := preload("res://xanadu/xa_south_sites_town.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")

const MANIFEST_PATH := "res://data/south-sites/manifest.json"
const DATA_ROOT := "res://data/south-sites"
const KEEP_BIN := 4.0
const LOT_PAD := 2.6
const WAY_PAD := 1.2
const WARM_K := 2.0

var region: RefCounted = null
var holder: Node3D = null
var sites: Array = []          # [{key, table_id, name, laid, xf, pin, datum_y, centre_local, mount_r, drop_r, node, town, failed}]
var cut_records: Array = []
var keep_bins := {}
var auto := DisplayServer.get_name() != "headless"
var stats := {"sites": 0, "cuts": 0, "mounted": 0, "dropped": 0, "failed": 0, "keep_bins": 0, "built": {}}

var _city: KratorMultikitCity = null
var _koldlod_city: KratorMultikitCity = null
var _all_proto_lots: Array = []
var _task := -1
var _warm_failed := false
var _job: Dictionary = {}


func setup(p_region: RefCounted, p_holder: Node3D, table: Array = []) -> bool:
	region = p_region
	holder = p_holder
	if region == null or holder == null or not FileAccess.file_exists(MANIFEST_PATH):
		return false
	var mdoc: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
	if not (mdoc is Dictionary):
		return false
	var by_id := {}
	for r_v: Variant in table:
		var r: Dictionary = r_v
		by_id[str(r.get("id", ""))] = r

	sites.clear()
	cut_records.clear()
	_all_proto_lots.clear()

	for entry_v: Variant in ((mdoc as Dictionary).get("sites", []) as Array):
		var entry: Dictionary = entry_v
		var key := str(entry["key"])
		var l_p := "%s/%s-laid.json" % [DATA_ROOT, key]
		if not FileAccess.file_exists(l_p):
			continue
		var ldoc: Variant = JSON.parse_string(FileAccess.get_file_as_string(l_p))
		if not (ldoc is Dictionary):
			continue
		var laid: Dictionary = ldoc
		var fr: Dictionary = laid.get("frame", {})
		var ps: Array = fr.get("origin_sphere", [-236000.0, -65000.0])
		var pin_sc: Vector2 = region.call("sphere_to_scene", float(ps[0]), float(ps[1]))
		var rot := float(fr.get("rot_rad", 0.0))
		var xf := Transform3D(Basis(Vector3.UP, rot), Vector3(pin_sc.x, 0.0, pin_sc.y))
		var datum_y := float(fr.get("datum_m", -520.0))
		var cl: Array = fr.get("centre_local", [0.0, datum_y, 0.0])
		var mount_r := float(fr.get("mount_r", 5500.0))
		var drop_r := float(fr.get("drop_r", 9500.0))
		var tid := str(entry.get("table_id", fr.get("table_id", "")))
		if tid != "" and by_id.has(tid):
			var row: Dictionary = by_id[tid]
			mount_r = maxf(mount_r, float(row.get("mount_r", mount_r)))
			drop_r = maxf(drop_r, float(row.get("drop_r", drop_r)))

		if key != "koldlod":
			_all_proto_lots.append_array(XaSouthSitesTown.proto_lots_for_laid(laid))

		var S := {
			"key": key,
			"table_id": tid,
			"name": str(entry.get("name", fr.get("name", key))),
			"laid": laid,
			"pin": pin_sc,
			"rot": rot,
			"xf": xf,
			"datum_y": datum_y,
			"centre_local": Vector3(float(cl[0]), float(cl[1]), float(cl[2])),
			"mount_r": mount_r,
			"drop_r": drop_r,
			"node": null,
			"town": null,
			"failed": false,
		}
		sites.append(S)

		var cr := _build_site_cut_record(S)
		if not cr.is_empty():
			cut_records.append(cr)

	XaSouthSitesTown.warm_materials()
	stats["sites"] = sites.size()
	stats["cuts"] = cut_records.size()
	return not sites.is_empty()


func _build_site_cut_record(S: Dictionary) -> Dictionary:
	var key := str(S["key"])
	var gm_p := "%s/%s-ground.json" % [DATA_ROOT, key]
	var gb_p := "%s/%s-ground.bin" % [DATA_ROOT, key]
	if not FileAccess.file_exists(gm_p) or not FileAccess.file_exists(gb_p):
		return {}
	var gdoc: Variant = JSON.parse_string(FileAccess.get_file_as_string(gm_p))
	if not (gdoc is Dictionary):
		return {}
	var gm: Dictionary = gdoc
	var gn := int(gm.get("nx", 0))
	var gcell := float(gm.get("step", 4.0))
	var ghalf := float(gm.get("half", 200.0))
	var level := float(gm.get("datum_m", S["datum_y"]))
	var raw := FileAccess.get_file_as_bytes(gb_p)
	if gn <= 1 or raw.size() < gn * gn * 2:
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
	var zones: Array = gm.get("mask_zones", [])
	var edge_fade := float(gm.get("edge_fade", minf(80.0, ghalf * 0.25)))
	for j in range(mn):
		var lz := -ghalf + float(j) * cut_cell
		for i in range(mn):
			var lx := -ghalf + float(i) * cut_cell
			var w := 0.0
			if zones.is_empty():
				var d0 := Vector2(lx / (ghalf * 0.65), lz / (ghalf * 0.65)).length()
				w = 1.0 - smoothstep(0.72, 1.28, d0)
			else:
				for z_v: Variant in zones:
					var Z: Dictionary = z_v
					var dx := (lx - float(Z.get("cx", 0.0))) / maxf(4.0, float(Z.get("rx", 80.0)))
					var dz := (lz - float(Z.get("cz", 0.0))) / maxf(4.0, float(Z.get("rz", 80.0)))
					var d := Vector2(dx, dz).length()
					w = maxf(w, (1.0 - smoothstep(float(Z.get("r0", 0.78)), float(Z.get("r1", 1.32)), d)) * float(Z.get("w", 1.0)))
			var edge := 1.0 - smoothstep(ghalf - edge_fade, ghalf - 8.0, maxf(absf(lx), absf(lz)))
			mask[j * mn + i] = clampf(w * edge, 0.0, 1.0)

	var xf: Transform3D = S["xf"]
	var pin_sc: Vector2 = S["pin"]
	var bx := Rect2(pin_sc, Vector2.ZERO)
	for sx: float in [-ghalf, ghalf]:
		for sz: float in [-ghalf, ghalf]:
			var p3 := xf * Vector3(sx, 0.0, sz)
			bx = bx.expand(Vector2(p3.x, p3.z))

	return {
		"key": "south_" + key,
		"pin": pin_sc,
		"rot": float(S["rot"]) + PI,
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


func site_of(key: String) -> Dictionary:
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		if str(S["key"]) == key or str(S["table_id"]) == key or str(S["name"]).to_lower().begins_with(key.to_lower()):
			return S
	return {}


func _stamp_scene(p: Vector2) -> void:
	keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))] = true


func _site_to_scene2(xf: Transform3D, x: float, z: float) -> Vector2:
	var s := xf * Vector3(x, 0.0, z)
	return Vector2(s.x, s.z)


func _bin_site_keep(S: Dictionary) -> void:
	var laid: Dictionary = S["laid"]
	var xf: Transform3D = S["xf"]
	for arr_key: String in ["lots", "masonry", "halls"]:
		for L_v: Variant in (laid.get(arr_key, []) as Array):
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
					_stamp_scene(_site_to_scene2(xf, lx + u * ca + v * sa, lz - u * sa + v * ca))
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
					_stamp_scene(_site_to_scene2(xf, tp.x, tp.y))
					s += KEEP_BIN * 0.5
	for st_v: Variant in (laid.get("stairs", []) as Array):
		var F: Dictionary = st_v
		var a := Vector2(float((F["a"] as Array)[0]), float((F["a"] as Array)[1]))
		var b := Vector2(float((F["b"] as Array)[0]), float((F["b"] as Array)[1]))
		var half2 := float(F.get("w", 4.4)) * 0.5 + 1.5
		var dir2 := (b - a).normalized()
		var nrm2 := Vector2(-dir2.y, dir2.x)
		var m2 := maxi(1, int(ceil(a.distance_to(b) / (KEEP_BIN * 0.5))))
		for q2 in range(m2 + 1):
			var c2 := a.lerp(b, float(q2) / float(m2))
			var s2 := -half2
			while s2 <= half2 + 0.01:
				var tp2 := c2 + nrm2 * s2
				_stamp_scene(_site_to_scene2(xf, tp2.x, tp2.y))
				s2 += KEEP_BIN * 0.5


	var keep_r := float((laid.get("frame", {}) as Dictionary).get("keep_radius", 0.0))
	if keep_r > 0.0:
		var step_k := KEEP_BIN
		var rk := -keep_r
		while rk <= keep_r:
			var zk := -keep_r
			while zk <= keep_r:
				if rk * rk + zk * zk <= keep_r * keep_r:
					_stamp_scene(_site_to_scene2(xf, rk, zk))
				zk += step_k
			rk += step_k


func keep_plants(flora: Object) -> void:
	if flora == null or sites.is_empty():
		return
	if keep_bins.is_empty():
		for S_v: Variant in sites:
			_bin_site_keep(S_v as Dictionary)
	stats["keep_bins"] = keep_bins.size()
	var tb: Dictionary = flora.get("trail_bins")
	tb.merge(keep_bins)


func _height_fn(S: Dictionary) -> Callable:
	var xf: Transform3D = S["xf"]
	var rg := region
	return func(x: float, z: float) -> float:
		var s := xf * Vector3(x, 0.0, z)
		return float(rg.call("height_at", s.x, s.z))


func _centre_global(S: Dictionary) -> Vector3:
	var xf: Transform3D = S["xf"]
	var cl: Vector3 = S["centre_local"]
	if holder == null:
		return xf * cl
	var hxf := holder.global_transform if holder.is_inside_tree() else holder.transform
	return hxf * (xf * cl)


func distance_to_nearest(cam_global: Vector3) -> float:
	if holder == null or not holder.is_inside_tree():
		return INF
	var best := INF
	for S_v: Variant in sites:
		best = minf(best, _centre_global(S_v as Dictionary).distance_to(cam_global))
	return best


func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree() or sites.is_empty():
		return
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		if S["node"] != null and _centre_global(S).distance_to(cam_global) > float(S["drop_r"]):
			if _task >= 0 and _job.get("site") == S:
				KWorkers.join(_task)
				_task = -1
				_job = {}
			(S["node"] as Node).queue_free()
			S["node"] = null
			S["town"] = null
			stats["dropped"] += 1
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		KWorkers.join(_task)
		_task = -1
		_finish()
	if not auto:
		return
	var best: Dictionary = {}
	var best_d := INF
	var want_warm := false
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		if S["node"] != null or bool(S["failed"]):
			continue
		var d := _centre_global(S).distance_to(cam_global)
		if d < maxf(float(S["mount_r"]) * WARM_K, float(S.get("warm_r", 0.0))):
			want_warm = true
		if d < float(S["mount_r"]) and d < best_d:
			best = S
			best_d = d
	if _city == null and not _warm_failed and want_warm:
		_job = {"warm": true, "t0": Time.get_ticks_msec()}
		_task = KWorkers.track(WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "south sites kit pack"), "south sites kit pack")
		return
	if not best.is_empty():
		_job = _new_build_job(best)
		_task = KWorkers.track(WorkerThreadPool.add_task(_build_worker.bind(_job), false, "south site " + str(best["key"])), "south site " + str(best["key"]))


func mount_now(only_key: String = "", near_global: Vector3 = Vector3.INF) -> void:
	if holder == null or sites.is_empty():
		return
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		_finish()
	if _city == null:
		var req_lots: Array = _all_proto_lots
		if only_key != "":
			for arg_s: String in OS.get_cmdline_user_args():
				if arg_s == "--only-site=" + only_key:
					var S_only := site_of(only_key)
					if not S_only.is_empty():
						req_lots = XaSouthSitesTown.proto_lots_for_laid(S_only["laid"] as Dictionary)
		_city = XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), req_lots)
	for S_v: Variant in sites:
		var S: Dictionary = S_v
		if S["node"] != null:
			continue
		if only_key != "" and str(S["key"]) != only_key and str(S["table_id"]) != only_key:
			continue
		if only_key == "" and near_global != Vector3.INF:
			if _centre_global(S).distance_to(near_global) >= float(S["mount_r"]):
				continue
		_job = _new_build_job(S)
		_build_worker(_job)
		_finish()


func _new_build_job(S: Dictionary) -> Dictionary:
	var nd := Node3D.new()
	nd.name = "SouthSite_" + str(S["key"])
	nd.transform = S["xf"] as Transform3D
	return {"site": S, "node": nd, "t0": Time.get_ticks_msec()}


func _warm_worker(J: Dictionary) -> void:
	J["city"] = XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), _all_proto_lots)


func _build_worker(J: Dictionary) -> void:
	var S: Dictionary = J["site"]
	var skey := str(S["key"])
	var T := XaSouthSitesTown.new()
	if not T.load_site(skey):
		return
	var use_city: KratorMultikitCity = null
	if skey == "koldlod":
		if _koldlod_city == null:
			_koldlod_city = XsLakeTownBuild.new_city("res://data/koldlod/kits", XaSouthSitesTown.proto_lots_for_laid(S["laid"] as Dictionary))
		use_city = _koldlod_city
	else:
		if _city == null:
			_city = XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), _all_proto_lots)
		use_city = _city
	T.build(J["node"] as Node3D, use_city, _height_fn(S))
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
	var S: Dictionary = _job["site"]
	if _job.get("town") == null:
		S["failed"] = true
		stats["failed"] += 1
		push_warning("xa_south_sites_mount: %s did not build" % str(S["key"]))
		_job = {}
		return
	var nd := _job["node"] as Node3D
	var T := _job["town"] as RefCounted
	XaSouthSitesTown.add_site_lights(nd, S["laid"] as Dictionary, _height_fn(S))
	holder.add_child(nd)
	S["node"] = nd
	S["town"] = T
	stats["mounted"] += 1
	(stats["built"] as Dictionary)[str(S["key"])] = (T.get("stats") as Dictionary).duplicate()
	_job = {}
