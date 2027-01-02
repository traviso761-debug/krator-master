extends RefCounted
## Lower Lake (Lake Qiblai) shoreline settlements (`T.lowerLake`: Sekrid, Phisharī, Kāko-Bāgh,
## Rīd, Shel-Hīru, Krimsan-Grōbh/Timbar, Shāh-Isṭabal, Rāis-Teras, Katal) plus Kirstabal's shore
## hamlet `Jāl` (`ll.hamlet.jal`), mounted in the 1:20 drawn Xanadu Sphere open world
## (`res://xanadu_open.tscn --drawn`).
##
## One clean manager wraps all shoreline settlements using `XsLakeTownBuild` and donor
## `res://data/xanadu-lake/kits/{xanadu,xanadu-garden}.glb` plus `res://data/kits/dasri.glb`
## (via `XsLakeTownBuild`'s `extra_kit_dirs`), and builds hero landmarks procedurally when declared:
##   - `hero_pueblo`: `XaKimrPueblo` (Shel-Hīru's rounded whitewashed pueblo with circular Xanadu courtyard)
##   - `hero_park`:   `XaLacquerPark` (Krimsan-Grōbh's public park with 16 gilded lacquer panels)
##   - Registers feathered per-settlement `cut_records` (strictly `mask == 0` over Lake Qiblai, rivers, and `z <= 8`)
##   - Relocates / adds `flora.towns_r` clearings and merges lot/way/hero `keep_bins` into `flora.trail_bins`
##   - Streams each settlement on a serialized `WorkerThreadPool` task when within `mount_r`, drops past `drop_r`
##   - Manages a single horizon LOD shell per settlement (`lower_villages_lod.glb`) without touching donor `xanadu-lods/`.

const KWorkers := preload("res://krator/kworkers.gd")
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const XsLakeTownBuild := preload("res://xsphere/xs_lake_town_build.gd")
const XaPbrMaterials := preload("res://xanadu/xa_pbr_materials.gd")
const XaKimrPueblo := preload("res://xanadu/xa_kimr_pueblo.gd")
const XaLacquerPark := preload("res://xanadu/xa_lacquer_park.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const XaLowerLakeSim := preload("res://xanadu/xa_lower_lake_sim.gd")

const LAID_PATH := "res://data/lower-lake-survey/lower-villages-laid.json"
const CUT_BIN_PATH := "res://data/lower-lake-survey/lower-villages-cut-ground.bin"
const LOD_PATH := "res://data/lower-lake-survey/lower_villages_lod.glb"
const KEEP_BIN := 4.0
const LOT_PAD := 2.2
const WAY_PAD := 1.0
const WARM_K := 2.0
const FADE_SPEED := 3.2
const SIM_ON_WORKER := ["climate", "nav", "lots", "gathering", "people_open", "depots", "containers_open",
	"containers", "keeps", "people", "posts", "seats", "stocks", "accounts", "ledger", "clock", "supply", "warm"]
const FLOORS := ["KimrPuebloColliders", "LacquerParkColliders"]

var region: RefCounted = null
var holder: Node3D = null
var laid: Dictionary = {}
var villages: Array = []          # {key, id, name, pop, trade, doc, origin_sc, xf, centre_local, mount_r, drop_r, warm_r, node, lod_mi, lod_alpha, failed, stats, people, sim, crowd}
var cut_records: Array = []
var keep_bins := {}
var auto := DisplayServer.get_name() != "headless"
var with_sim := not OS.get_cmdline_user_args().has("--no-lower-villages-sim")
var with_crowd := DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--no-crowd")
var stats := {"villages": 0, "mounted": 0, "dropped": 0, "failed": 0, "total_lots": 0, "total_boats": 0, "keep_bins": 0, "built": {}, "sims": {}}

var _city: KratorMultikitCity = null
var _all_proto_lots: Array = []
var _task := -1
var _dress := -1
var _sim_queue: Array = []
var _warm_failed := false
var _job: Dictionary = {}


func setup(p_region: RefCounted, p_holder: Node3D) -> int:
	region = p_region
	holder = p_holder
	if region == null or holder == null or not FileAccess.file_exists(LAID_PATH) or not FileAccess.file_exists(CUT_BIN_PATH):
		return 0
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAID_PATH))
	if not (doc is Dictionary):
		return 0
	laid = doc as Dictionary
	var raw_cuts := FileAccess.get_file_as_bytes(CUT_BIN_PATH)
	var datum_m := float(laid.get("datum_m", -780.48))

	villages.clear()
	cut_records.clear()
	_all_proto_lots.clear()
	var lv_ck := ""
	var cached_cuts: Array = []
	var lv_hit := false
	if KBuildCache.enabled():
		lv_ck = KBuildCache.key(["xa_lower_villages_cuts_v1", region.get("off"), KBuildCache.file_hash(LAID_PATH), KBuildCache.file_hash(CUT_BIN_PATH), KBuildCache.file_hash("res://xanadu/xa_lower_villages_mount.gd")], ["res://krator/kbuild_cache.gd"])
		var cr_res := KBuildCache.load_entry("xa_lower_villages_cuts", lv_ck)
		if cr_res != null and cr_res.has_meta("d") and cr_res.get_meta("d") is Array:
			cached_cuts = cr_res.get_meta("d")
			lv_hit = not cached_cuts.is_empty()

	for v_v: Variant in (laid.get("villages", []) as Array):
		var v: Dictionary = v_v
		var fr: Dictionary = v.get("frame", {})
		var os_sp: Array = fr.get("origin_sphere", [0.0, 0.0])
		var rot := float(fr.get("rot_rad", 0.0))
		var ctr: Array = fr.get("centre", [0.0, 75.0])
		var origin_sc: Vector2 = region.call("sphere_to_scene", float(os_sp[0]), float(os_sp[1]))
		var xf := Transform3D(Basis(Vector3.UP, rot), Vector3(origin_sc.x, 0.0, origin_sc.y))
		var c_local := Vector3(float(ctr[0]), datum_m + 12.0, float(ctr[1]))
		var v_lots: Array = v.get("lots", []) as Array
		var v_boats: Array = v.get("boats", []) as Array
		_all_proto_lots.append_array(v_lots)
		_all_proto_lots.append_array(v_boats)

		var trade_s := str(v.get("trade", "hamlet"))
		var is_town := trade_s == "stud" or trade_s == "lacquer"
		var rec := {
			"key": str(v["key"]),
			"id": str(v["id"]),
			"name": str(v["name"]),
			"pop": int(v.get("pop", 700)),
			"trade": trade_s,
			"doc": v,
			"datum_m": datum_m,
			"origin_sc": origin_sc,
			"xf": xf,
			"centre_xz": Vector2(float(ctr[0]), float(ctr[1])),
			"centre_local": c_local,
			"mount_r": 2800.0 if is_town else 2200.0,
			"drop_r": 4400.0 if is_town else 3600.0,
			"warm_r": 0.0,
			"node": null,
			"lod_mi": null,
			"lod_alpha": 1.0,
			"failed": false,
			"stats": {},
			"cut_h_fn": _height_fn_for(v, raw_cuts),
			"people": null,
			"sim": null,
			"crowd": null,
			"sim_new": null,
			"asleep": false,
		}
		villages.append(rec)
		if not lv_hit:
			var creg := _build_cut_record(v, origin_sc, rot, raw_cuts)
			if not creg.is_empty():
				cut_records.append(creg)

	if lv_hit:
		cut_records = cached_cuts
	elif lv_ck != "" and not cut_records.is_empty():
		var sr := Resource.new()
		sr.set_meta("d", cut_records)
		KBuildCache.save_entry("xa_lower_villages_cuts", lv_ck, sr)

	XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	if hlp != null:
		hlp.call("make_moonglass_material", 1.35, 1.4)

	stats["villages"] = villages.size()
	stats["cuts"] = cut_records.size()
	stats["total_lots"] = int(laid.get("total_lots", 0))
	stats["total_boats"] = int(laid.get("total_boats", 0))
	return villages.size()


func _build_cut_record(v: Dictionary, origin_sc: Vector2, rot: float, raw_cuts: PackedByteArray) -> Dictionary:
	var fr: Dictionary = v.get("frame", {})
	var gn := int(fr.get("nx", 131))
	var gcell := float(fr.get("step", 4.0))
	var ghalf := float(fr.get("half", 260.0))
	var coff := int(fr.get("cut_offset", 0))
	var level := float(fr.get("datum_m", -780.48))
	if coff + gn * gn * 2 > raw_cuts.size():
		return {}
	var grid := PackedFloat32Array()
	grid.resize(gn * gn)
	for idx in range(gn * gn):
		var q := raw_cuts.decode_s16(coff + idx * 2)
		grid[idx] = 0.0 if q == -32768 else float(q) * 0.1

	var trade_s := str(v.get("trade", ""))
	var is_hamlet := trade_s == "hamlet"
	var is_town := trade_s == "stud" or trade_s == "lacquer"
	var max_x := 95.0 if is_hamlet else (165.0 if is_town else 145.0)
	var max_z := 115.0 if is_hamlet else (195.0 if is_town else 165.0)
	var cut_cell := 10.0
	var mn := int(round(2.0 * ghalf / cut_cell)) + 1
	var mask := PackedFloat32Array()
	mask.resize(mn * mn)
	var has_pueblo := v.has("hero_pueblo")
	var hp_x := float((v["hero_pueblo"] as Dictionary).get("x", 0.0)) if has_pueblo else 0.0
	var hp_z := float((v["hero_pueblo"] as Dictionary).get("z", 98.0)) if has_pueblo else 98.0
	var has_park := v.has("hero_park")
	var pk_x := float((v["hero_park"] as Dictionary).get("x", 0.0)) if has_park else 0.0
	var pk_z := float((v["hero_park"] as Dictionary).get("z", 96.0)) if has_park else 96.0
	for j in range(mn):
		var lz := -ghalf + float(j) * cut_cell
		for i in range(mn):
			var lx := -ghalf + float(i) * cut_cell
			if lz <= 8.0:
				mask[j * mn + i] = 0.0
				continue
			var w_z := smoothstep(8.0, 28.0, lz) * (1.0 - smoothstep(max_z, max_z + 55.0, lz))
			var w_x := 1.0 - smoothstep(max_x, max_x + 55.0, absf(lx))
			var edge := 1.0 - smoothstep(ghalf - 50.0, ghalf - 8.0, maxf(absf(lx), absf(lz)))
			var mv := w_z * w_x * edge * 0.85
			if has_pueblo:
				var dp := Vector2(lx - hp_x, lz - hp_z).length()
				mv = maxf(mv, 1.0 - smoothstep(28.5, 39.0, dp))
			if has_park:
				var dkx := maxf(0.0, absf(lx - pk_x) - 28.0)
				var dkz := maxf(0.0, absf(lz - pk_z) - 23.0)
				mv = maxf(mv, 1.0 - smoothstep(0.0, 9.5, Vector2(dkx, dkz).length()))
			mask[j * mn + i] = clampf(mv, 0.0, 1.0)

	var xf := Transform3D(Basis(Vector3.UP, rot), Vector3(origin_sc.x, 0.0, origin_sc.y))
	var bx := Rect2(origin_sc, Vector2.ZERO)
	for sx: float in [-ghalf, ghalf]:
		for sz: float in [-ghalf, ghalf]:
			var p3 := xf * Vector3(sx, 0.0, sz)
			bx = bx.expand(Vector2(p3.x, p3.z))

	return {
		"key": "ll_" + str(v["key"]),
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
		if str(V["key"]) == key:
			return V
	return {}


func distance_to_nearest(cam_global: Vector3) -> float:
	if holder == null or not holder.is_inside_tree():
		return INF
	var hxf := holder.global_transform
	var best := INF
	for V_v: Variant in villages:
		var V: Dictionary = V_v
		var p: Vector3 = hxf * ((V["xf"] as Transform3D) * (V["centre_local"] as Vector3))
		best = minf(best, p.distance_to(cam_global))
	return best


func view_entries() -> Array:
	var out: Array = []
	for V_v: Variant in villages:
		var V: Dictionary = V_v
		var cxz: Vector2 = V["centre_xz"]
		var doc: Dictionary = V.get("doc", {})
		var rise := 92.0
		var lift := 8.0
		var back := 260.0
		if doc.has("hero_pueblo"):
			var hp: Dictionary = doc["hero_pueblo"]
			cxz = Vector2(lerpf(cxz.x, float(hp.get("x", 0.0)), 0.55), lerpf(cxz.y, float(hp.get("z", 98.0)), 0.55))
			rise = 76.0
			lift = 11.0
			back = 215.0
		var c3: Vector3 = (V["xf"] as Transform3D) * Vector3(cxz.x, 0.0, cxz.y)
		var e3: Vector3 = (V["xf"] as Transform3D) * Vector3(120.0, 0.0, -back * 0.85)
		var tr_s := str(V.get("trade", ""))
		var prefix := "Lake town" if (tr_s == "stud" or tr_s == "lacquer") else "Lake village"
		out.append({
			"label": "%s · %s" % [prefix, str(V["name"])],
			"scene_eye": Vector3(e3.x, rise, e3.z),
			"scene_at": Vector3(c3.x, lift, c3.z),
			"back": back,
		})
	return out


func _stamp_scene(p: Vector2) -> void:
	keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))] = true


func _stamp_disc(xf: Transform3D, cx: float, cz: float, rad: float) -> void:
	var r2 := rad * rad
	var u := -rad
	while u <= rad + 0.01:
		var vv := -rad
		while vv <= rad + 0.01:
			if u * u + vv * vv <= r2:
				var s := xf * Vector3(cx + u, 0.0, cz + vv)
				_stamp_scene(Vector2(s.x, s.z))
			vv += KEEP_BIN * 0.5
		u += KEEP_BIN * 0.5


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
		var tr_s := str(V["trade"])
		var is_town := tr_s == "stud" or tr_s == "lacquer"
		var core_r := 120.0 if tr_s == "hamlet" else (210.0 if is_town else 175.0)
		var foot_r := 210.0 if tr_s == "hamlet" else (315.0 if is_town else 280.0)
		trs.append([c3.x, c3.z, core_r, foot_r])
		if doc.has("hero_pueblo"):
			var hp: Dictionary = doc["hero_pueblo"]
			_stamp_disc(xf, float(hp.get("x", 0.0)), float(hp.get("z", 98.0)), float(hp.get("clear_r", 36.0)))
		if doc.has("hero_park"):
			var pk: Dictionary = doc["hero_park"]
			_stamp_disc(xf, float(pk.get("x", 0.0)), float(pk.get("z", 96.0)), float(pk.get("clear_r", 36.0)))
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
			var half := float(w.get("w", 5.0)) * 0.5 + WAY_PAD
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


func setup_lod(parent_root: Node3D) -> bool:
	if parent_root == null or not FileAccess.file_exists(LOD_PATH):
		return false
	var l_ck := ""
	var cached_meshes: Dictionary = {}
	var l_hit := false
	if KBuildCache.enabled():
		l_ck = KBuildCache.key(["xa_lower_villages_lod_v1", KBuildCache.file_hash(LOD_PATH)], ["res://krator/kbuild_cache.gd"])
		var lr := KBuildCache.load_entry("xa_lower_villages_lod", l_ck)
		if lr != null and lr.has_meta("d") and lr.get_meta("d") is Dictionary:
			cached_meshes = lr.get_meta("d")
			l_hit = not cached_meshes.is_empty()
	var gen: Node = null
	if not l_hit:
		var gdoc := GLTFDocument.new()
		var gstate := GLTFState.new()
		if gdoc.append_from_file(ProjectSettings.globalize_path(LOD_PATH), gstate) != OK:
			return false
		gen = gdoc.generate_scene(gstate)
		if gen == null:
			return false
	var mat := StandardMaterial3D.new()
	mat.resource_name = "lower_villages_lod_vcol"
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = false
	mat.roughness = 0.86
	mat.metallic = 0.03
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	var loaded := 0
	var built_meshes: Dictionary = {}
	for V_v: Variant in villages:
		var V: Dictionary = V_v
		var want_name := "LOD_ll_" + str(V["key"])
		var mesh: Mesh = cached_meshes.get(want_name) as Mesh if l_hit else _find_mesh_named(gen, want_name)
		if mesh == null:
			continue
		built_meshes[want_name] = mesh
		var mi := MeshInstance3D.new()
		mi.name = want_name
		mi.mesh = mesh
		mi.material_override = mat
		mi.transform = V["xf"] as Transform3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
		mi.visibility_range_end = 42000.0
		mi.visibility_range_end_margin = 1500.0
		parent_root.add_child(mi)
		V["lod_mi"] = mi
		V["lod_alpha"] = 1.0
		loaded += 1
	if gen != null:
		gen.free()
	if not l_hit and l_ck != "" and not built_meshes.is_empty():
		var ls := Resource.new()
		ls.set_meta("d", built_meshes)
		KBuildCache.save_entry("xa_lower_villages_lod", l_ck, ls)
	stats["lods_loaded"] = loaded
	return loaded > 0


static func _find_mesh_named(nd: Node, want: String) -> Mesh:
	if nd.name == want or nd.name.begins_with(want):
		if nd is ImporterMeshInstance3D:
			var im: ImporterMesh = (nd as ImporterMeshInstance3D).mesh
			if im != null:
				return im.get_mesh()
		elif nd is MeshInstance3D:
			return (nd as MeshInstance3D).mesh
	for ch: Node in nd.get_children():
		var m := _find_mesh_named(ch, want)
		if m != null:
			return m
	return null


func update_lod(cam_global: Vector3, dt: float, instant: bool = false) -> void:
	if holder == null or not holder.is_inside_tree():
		return
	var hxf := holder.global_transform
	for V_v: Variant in villages:
		var V: Dictionary = V_v
		var mi: MeshInstance3D = V.get("lod_mi")
		if mi == null or not is_instance_valid(mi):
			continue
		var nd: Node3D = V.get("node")
		var mounted := nd != null and is_instance_valid(nd)
		var pre_drop := false
		if mounted and cam_global != Vector3.INF:
			var p: Vector3 = hxf * ((V["xf"] as Transform3D) * (V["centre_local"] as Vector3))
			if p.distance_to(cam_global) > float(V["drop_r"]) - 180.0:
				pre_drop = true
		var target := 0.0 if (mounted and not pre_drop) else 1.0
		var alpha := float(V.get("lod_alpha", 1.0))
		var step := 1.0 if instant else clampf(dt * FADE_SPEED, 0.01, 1.0)
		if absf(target - alpha) > 1e-4:
			alpha = target if absf(target - alpha) <= step else (alpha + (step if target > alpha else -step))
			V["lod_alpha"] = alpha
		if alpha <= 0.005:
			mi.visible = false
			mi.transparency = 1.0
		else:
			mi.visible = true
			mi.transparency = clampf(1.0 - alpha, 0.0, 1.0)


func is_busy() -> bool:
	return _task >= 0 or _sim_queue.size() > 1


func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree() or villages.is_empty():
		return
	var hxf := holder.global_transform
	# Drop far villages (keeping their sim books asleep so returning catches up without re-seeding)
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
	# Find nearest unmounted village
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
	if _city == null and not _warm_failed and best_d < maxf(float(best_v["mount_r"]) * WARM_K, float(best_v.get("warm_r", 0.0))):
		_job = {"warm": true, "t0": Time.get_ticks_msec()}
		_task = KWorkers.track(WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "lower villages kit pack"), "lower villages kit pack")
		return
	if best_d < float(best_v["mount_r"]):
		_job = _new_build_job(best_v)
		_task = KWorkers.track(WorkerThreadPool.add_task(_build_worker.bind(_job), false, "lower village " + str(best_v["key"])), "lower village " + str(best_v["key"]))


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
	if near_cam != Vector3.INF:
		for F_v: Variant in villages:
			var F: Dictionary = F_v
			var fnd: Node3D = F.get("node")
			if fnd != null and is_instance_valid(fnd):
				var fp: Vector3 = hxf * ((F["xf"] as Transform3D) * (F["centre_local"] as Vector3))
				if fp.distance_to(near_cam) > float(F["drop_r"]):
					fnd.queue_free()
					F["node"] = null
					stats["dropped"] += 1
					_sim_awake(F, false)
	for V_v: Variant in villages:
		var V: Dictionary = V_v
		if only_key != "" and str(V["key"]) != only_key:
			continue
		if near_cam != Vector3.INF:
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
	nd.name = ("LowerVillage_" + str(V["key"])).validate_node_name()
	nd.transform = V["xf"] as Transform3D
	return {"V": V, "node": nd, "t0": Time.get_ticks_msec()}


func _warm_worker(J: Dictionary) -> void:
	J["city"] = XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), _all_proto_lots)


func _world_lots(arr: Array, datum_m: float) -> Array:
	var out: Array = []
	for L_v: Variant in arr:
		var L: Dictionary = (L_v as Dictionary).duplicate()
		L["y"] = datum_m + float(L.get("y", 0.0))
		if L.has("base"):
			L["base"] = datum_m + float(L["base"])
		out.append(L)
	return out


func _height_fn_for(v: Dictionary, raw_cuts: PackedByteArray) -> Callable:
	var fr: Dictionary = v.get("frame", {})
	var gn := int(fr.get("nx", 131))
	var gcell := float(fr.get("step", 4.0))
	var ghalf := float(fr.get("half", 260.0))
	var coff := int(fr.get("cut_offset", 0))
	var dm := float(fr.get("datum_m", -780.48))
	return func(x: float, z: float) -> float:
		var fx := clampf((x + ghalf) / gcell, 0.0, float(gn - 1) - 0.001)
		var fz := clampf((z + ghalf) / gcell, 0.0, float(gn - 1) - 0.001)
		var ix := int(floor(fx))
		var iz := int(floor(fz))
		var tx := fx - float(ix)
		var tz := fz - float(iz)
		var a := float(raw_cuts.decode_s16(coff + (iz * gn + ix) * 2)) * 0.1
		var b := float(raw_cuts.decode_s16(coff + (iz * gn + ix + 1) * 2)) * 0.1
		var c := float(raw_cuts.decode_s16(coff + ((iz + 1) * gn + ix) * 2)) * 0.1
		var d := float(raw_cuts.decode_s16(coff + ((iz + 1) * gn + ix + 1) * 2)) * 0.1
		return dm + lerpf(lerpf(a, b, tx), lerpf(c, d, tx), tz)


func _build_worker(J: Dictionary) -> void:
	var V: Dictionary = J["V"]
	var doc: Dictionary = V["doc"]
	var dm := float(V["datum_m"])
	var nd: Node3D = J["node"]
	if _city == null:
		_city = XsLakeTownBuild.new_city(XsLakeTownBuild.kit_dir(), _all_proto_lots)
	var raw_cuts := FileAccess.get_file_as_bytes(CUT_BIN_PATH)
	var h_fn := _height_fn_for(doc, raw_cuts)
	var bl := _world_lots(doc.get("lots", []) as Array, dm)
	var ways: Array = doc.get("ways", []) as Array
	var prev_chunk := _city.chunk_m
	_city.chunk_m = 512.0
	var st := XsLakeTownBuild.build_buildings(nd, bl, _city, h_fn, ways)
	_city.chunk_m = 0.0
	var blots := _world_lots(doc.get("boats", []) as Array, dm)
	if not blots.is_empty():
		var br := _city.build_plan({"lots": blots}, {})
		br.name = "Boats"
		nd.add_child(br)
		st["boats_placed"] = int((br.get_meta("report", {}) as Dictionary).get("standing_lots", 0))
	_city.chunk_m = prev_chunk
	st["ways"] = XsLakeTownBuild.build_ways(nd, ways, h_fn, bl)
	st["lamps"] = _build_street_lamps(nd, doc.get("lamps", []) as Array, h_fn)
	if doc.has("hero_pueblo"):
		var hp_res := XaKimrPueblo.build(nd, doc["hero_pueblo"] as Dictionary, h_fn)
		st["hero_pueblo"] = true
		st["furniture_pieces"] = int(st.get("furniture_pieces", 0)) + int(hp_res.get("furniture_pieces", 0))
	if doc.has("hero_park"):
		var pk_res := XaLacquerPark.build(nd, doc["hero_park"] as Dictionary, h_fn)
		st["hero_park_panels"] = int(pk_res.get("panels", 0))
		st["furniture_pieces"] = int(st.get("furniture_pieces", 0)) + int(pk_res.get("furniture_pieces", 0))
	J["stats"] = st


func _build_street_lamps(parent: Node3D, lamps: Array, h_fn: Callable) -> int:
	if lamps.is_empty():
		return 0
	var pal := XaPbrMaterials.get_palette()
	var hlp := XaPbrMaterials.get_helper()
	var mat_post: Material = pal.get("bronze_trim") as Material
	var mat_globe: Material = hlp.call("make_moonglass_material", 1.35, 1.4) as Material
	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.06
	post_mesh.bottom_radius = 0.10
	post_mesh.height = 4.0
	post_mesh.radial_segments = 6
	var globe_mesh := SphereMesh.new()
	globe_mesh.radius = 0.20
	globe_mesh.height = 0.40
	globe_mesh.radial_segments = 8
	globe_mesh.rings = 4
	var mm_p := MultiMesh.new()
	mm_p.transform_format = MultiMesh.TRANSFORM_3D
	mm_p.mesh = post_mesh
	mm_p.instance_count = lamps.size()
	var mm_g := MultiMesh.new()
	mm_g.transform_format = MultiMesh.TRANSFORM_3D
	mm_g.mesh = globe_mesh
	mm_g.instance_count = lamps.size()
	for i in range(lamps.size()):
		var L: Dictionary = lamps[i]
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ly := float(h_fn.call(lx, lz))
		mm_p.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(lx, ly + 2.0, lz)))
		mm_g.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(lx, ly + 4.0, lz)))
	var root := Node3D.new()
	root.name = "StreetLamps"
	var mp := MultiMeshInstance3D.new()
	mp.name = "LampPosts"
	mp.multimesh = mm_p
	mp.material_override = mat_post
	mp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mg := MultiMeshInstance3D.new()
	mg.name = "LampGlobes"
	mg.multimesh = mm_g
	mg.material_override = mat_globe
	mg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(mp)
	root.add_child(mg)
	parent.add_child(root)
	return lamps.size()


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
	print("xa_lower_villages_mount: %s mounted (%d lots, %d hollow, %d pcs, %d boats) in %d ms" % [
		str(V["name"]), int(st.get("lots_placed", 0)), int(st.get("hollow_lots", 0)),
		int(st.get("furniture_pieces", 0)), int(st.get("boats_placed", 0)), Time.get_ticks_msec() - int(_job["t0"])])
	_job = {}
	if with_sim:
		if V.get("people") == null:
			_start_sim(V, sync_sim)
		else:
			_sim_awake(V, true)


func _village_height_fn(V: Dictionary) -> Callable:
	var xf_v: Transform3D = V["xf"]
	var cut_fn: Callable = V["cut_h_fn"]
	var reg_ref := region
	return func(x: float, z: float) -> float:
		if reg_ref != null:
			var s := xf_v * Vector3(x, 0.0, z)
			var rh := float(reg_ref.call("height_at", s.x, s.z))
			if is_finite(rh):
				return rh
		return float(cut_fn.call(x, z))


func _start_sim(V: Dictionary, sync_now: bool = false) -> void:
	var vkey := str(V["key"])
	var ppl := Node3D.new()
	ppl.name = ("LowerVillagePeople_" + vkey).validate_node_name()
	ppl.transform = V["xf"] as Transform3D
	holder.add_child(ppl)
	V["people"] = ppl
	var h_fn := _village_height_fn(V)
	var cr: Node3D = null
	if with_crowd and KratorSimCrowdScript.has_character_pieces():
		cr = KratorSimCrowdScript.new()
		cr.name = ("LowerVillageCrowd_" + vkey).validate_node_name()
		cr.set("mode", "gihon")
		cr.set("ground_fn", h_fn)
		cr.set("cloth_hero_dist", 0.0)
	var sm := XaLowerLakeSim.new()
	sm.name = ("LowerVillageSim_" + vkey).validate_node_name()
	sm.set("village_key", vkey)
	sm.set("trade_kind", str(V.get("trade", "lacquer")))
	sm.set("budget_ms", XaLowerLakeSim.TICK_MS)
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
	var a: Array = XaLowerLakeSim.adapt_village_doc(V["doc"] as Dictionary, h_fn, float(V["datum_m"]))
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
		_task = KWorkers.track(WorkerThreadPool.add_task(_sim_worker.bind(sm, on_worker), false, "lower village people " + vkey), "lower village people " + vkey)
		if cr != null:
			_dress = KWorkers.track(WorkerThreadPool.add_task(KratorSimCrowdScript.prewarm.bind(sm.call("pool_specs")), false, "lower village clothes " + vkey), "lower village clothes " + vkey)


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
