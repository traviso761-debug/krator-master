extends RefCounted
## Full Canonical Qiblai (`skm4jjo2vl`, Holy Mandala City of the Decree, 1,608 m 6-terrace mandala
## + West Oilfield & Yuni's Mission) mounted in the 1:20 drawn Xanadu Sphere open world (`res://xanadu_open.tscn --drawn`):
##   - Wraps `xa_qiblai_town.gd` (`qiblai-laid.json` + `qiblai-cut-ground.{bin,json}`) matching `xa_erehwon_city_mount.gd`;
##   - Keeps `laid["lots"]` strictly the `xanadu-lake/kits` lots (2,587) so `_shared_city_lots()` never requests
##     fallback-pack keys, while `laid["all_lots"]` holds `lots + extra_lots` (2,645) for grass paving;
##   - Registers Qiblai's cut record (`c0=0, c1=0, ghalf=1200, rot=rot_rad+PI, mcell=20.0`), keeping `mask==0.0` at
##     the baked `skm4jjo2vl` pin `(-272.7, -1110.3)` and north of `z=-835..-980` for *Nahr ash-Shalālāt*;
##   - Extends `xd.trail.1` in memory (before `_build_trails()`) across `xd.river.16` to North Gate portal `(0, -811.5)`;
##   - Relocates `skm4jjo2vl` inside `flora.towns_r` and merges all lots, extra lots, ways, and trail spur into `flora.trail_bins`;
##   - Builds `QiblaiCity` on a serialized `WorkerThreadPool` task, attaches 5 `KratorHeroStationRig` stations on the main
##     thread in `_finish()`, and manages horizon LOD shell `qiblai_lod.glb`.

const KWorkers := preload("res://krator/kworkers.gd")
const XaQiblaiTown := preload("res://xanadu/xa_qiblai_town.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")

const LAID_PATH := "res://data/lower-lake-survey/qiblai-laid.json"
const CUT_META_PATH := "res://data/lower-lake-survey/qiblai-cut-ground.json"
const CUT_BIN_PATH := "res://data/lower-lake-survey/qiblai-cut-ground.bin"
const LOD_PATH := "res://data/lower-lake-survey/qiblai_lod.glb"
const TABLE_ID := "skm4jjo2vl"
const KEEP_BIN := 4.0
const LOT_PAD := 2.4
const WAY_PAD := 1.2
const WARM_K := 1.8
const FADE_SPEED := 3.2

var region: RefCounted = null
var holder: Node3D = null
var laid: Dictionary = {}
var cut_meta: Dictionary = {}
var origin_sc := Vector2.ZERO
var pin_sc := Vector2.ZERO
var pin_local := Vector2(-272.7, -1110.3)
var datum_m := -780.48
var xf := Transform3D.IDENTITY
var centre_local := Vector3(0.0, -740.48, 0.0)
var mount_r := 9000.0
var drop_r := 16000.0
var warm_r := 0.0

var north_gate_local := Vector2(0.0, -801.5)
var north_gate_portal_local := Vector2(0.0, -811.5)
var orig_trail_end_sc := Vector2.INF
var connected_trail_end_sc := Vector2.INF
var trail_spur_pts_sc: PackedVector2Array = PackedVector2Array()

var town: RefCounted = null
var node: Node3D = null
var lod_mi: MeshInstance3D = null
var lod_alpha := 1.0
var keep_bins := {}
var cut_record: Dictionary = {}
var auto := DisplayServer.get_name() != "headless"
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "keep_bins": 0, "lots": 0, "ll_lots": 0, "extra_lots": 0, "grand_chapels": 0, "hero_stations": 0}
var chapel_state: Dictionary = {}

var _city: KratorMultikitCity = null
var _task := -1
var _warm_failed := false
var _failed := false
var _job: Dictionary = {}


func setup(p_region: RefCounted, p_holder: Node3D, table: Array) -> bool:
	region = p_region
	holder = p_holder
	if region == null or holder == null or not FileAccess.file_exists(LAID_PATH) or not FileAccess.file_exists(CUT_META_PATH):
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAID_PATH))
	var gdoc: Variant = JSON.parse_string(FileAccess.get_file_as_string(CUT_META_PATH))
	if not (doc is Dictionary) or not (gdoc is Dictionary):
		return false
	laid = doc as Dictionary
	cut_meta = gdoc as Dictionary
	var fr: Dictionary = laid.get("frame", {})
	var os_sp: Array = fr.get("origin_sphere", [-228240.0, -54940.0])
	var pin_sp: Array = fr.get("pin_sphere", [-228512.7, -56050.3])
	var pin_loc: Array = fr.get("pin_local", [-272.7, -1110.3])
	var ng: Array = fr.get("north_gate", [0.0, -801.5])
	var ngp: Array = fr.get("north_gate_portal", [0.0, -811.5])
	var rot := float(fr.get("rot_rad", 0.0))
	datum_m = float(fr.get("datum_m", cut_meta.get("datum_m", -780.48)))

	origin_sc = region.call("sphere_to_scene", float(os_sp[0]), float(os_sp[1]))
	pin_sc = region.call("sphere_to_scene", float(pin_sp[0]), float(pin_sp[1]))
	pin_local = Vector2(float(pin_loc[0]), float(pin_loc[1]))
	north_gate_local = Vector2(float(ng[0]), float(ng[1]))
	north_gate_portal_local = Vector2(float(ngp[0]), float(ngp[1]))
	xf = Transform3D(Basis(Vector3.UP, rot), Vector3(origin_sc.x, 0.0, origin_sc.y))
	centre_local = Vector3(0.0, datum_m + 40.0, 0.0)

	# Keep laid["lots"] strictly xanadu-lake/kits for _shared_city_lots(); expose laid["all_lots"] for grass paving.
	var base_lots: Array = laid.get("lots", []) as Array
	var ll_lots: Array = laid.get("ll_lots", []) as Array
	var extra_lots: Array = laid.get("extra_lots", []) as Array
	var gc_lots: Array = laid.get("grand_chapels", []) as Array
	var all_lots := base_lots.duplicate()
	all_lots.append_array(ll_lots)
	all_lots.append_array(extra_lots)
	all_lots.append_array(gc_lots)
	laid["all_lots"] = all_lots
	stats["lots"] = base_lots.size()
	stats["ll_lots"] = ll_lots.size()
	stats["extra_lots"] = extra_lots.size()
	stats["grand_chapels"] = gc_lots.size()

	for r_v: Variant in table:
		var r: Dictionary = r_v
		if str(r.get("id", "")) == TABLE_ID:
			mount_r = maxf(mount_r, float(r.get("mount_r", mount_r)))
			drop_r = maxf(drop_r, float(r.get("drop_r", drop_r)))
			break

	cut_record = _build_cut_record(rot)
	# xd.river.16 (Nahr ash-Shalalat) leaves Lake Qiblai through the flats at this frame's (970..1010, -797..-823), inside the
	# north guard's 835: the cut lifted its head 6.7 m over the lake's level (XsLakeMount.keep_off_rivers)
	if not cut_record.is_empty():
		stats["river_keep_cells"] = XsLakeMount.keep_off_rivers(cut_record, region.get("region_streams") as Array, ["xd.river.16"])
	XaQiblaiTown.warm_materials()
	return true


func _build_cut_record(rot: float) -> Dictionary:
	if not FileAccess.file_exists(CUT_BIN_PATH):
		return {}
	var gn := int(cut_meta.get("nx", 601))
	var gcell := float(cut_meta.get("step", 4.0))
	var ghalf := float(cut_meta.get("half", 1200.0))
	var level := float(cut_meta.get("datum_m", datum_m))
	var raw := FileAccess.get_file_as_bytes(CUT_BIN_PATH)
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
			# Full weight across ±804 m outer mandala (widened 240 m outer feather to 1000..1170) and west oilfield bench.
			var d_mandala := maxf(absf(lx), absf(lz))
			var w_city := 1.0 - smoothstep(1000.0, 1170.0, d_mandala)
			var dx_oil := maxf(0.0, maxf(-1160.0 - lx, lx + 804.0))
			var dz_oil := maxf(0.0, maxf(-140.0 - lz, lz - 240.0))
			var d_oil := sqrt(dx_oil * dx_oil + dz_oil * dz_oil)
			var w_oil := 1.0 - smoothstep(20.0, 150.0, d_oil)
			var w := maxf(w_city, w_oil)
			# Feather out north of z=-835..-980 so Nahr ash-Shalalat (xd.river.16) stays natural.
			var n_guard := 1.0 - smoothstep(835.0, 980.0, -lz)
			# Guarantee mask==0.0 around baked skm4jjo2vl pin (-272.7, -1110.3).
			var d_pin := Vector2(lx - pin_local.x, lz - pin_local.y).length()
			var p_guard := smoothstep(55.0, 110.0, d_pin)
			var edge := 1.0 - smoothstep(ghalf - 120.0, ghalf - 20.0, maxf(absf(lx), absf(lz)))
			mask[j * mn + i] = w * n_guard * p_guard * edge

	var bx := Rect2(origin_sc, Vector2.ZERO)
	for sx: float in [-ghalf, ghalf]:
		for sz: float in [-ghalf, ghalf]:
			var p3 := xf * Vector3(sx, 0.0, sz)
			bx = bx.expand(Vector2(p3.x, p3.z))

	return {
		"key": "qiblai",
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


## Runtime pilgrim trail spur connecting `xd.trail.1` across *Nahr ash-Shalālāt* (`xd.river.16`)
## directly to Qiblai's North Gate outer portal `local (0, -811.5)`. Call BEFORE `_build_trails()`.
func connect_trail(p_region: RefCounted) -> bool:
	var idx: Dictionary = p_region.get("idx")
	var trails: Array = idx.get("trails", [])
	var t_rec: Dictionary = {}
	for tr_v: Variant in trails:
		var tr: Dictionary = tr_v
		if str(tr.get("id", "")) == "xd.trail.1":
			t_rec = tr
			break
	if t_rec.is_empty():
		return false
	var pts: Array = t_rec.get("pts", [])
	if pts.is_empty():
		return false
	var last_p: Array = pts[-1]
	orig_trail_end_sc = p_region.call("sphere_to_scene", float(last_p[0]), float(last_p[1]))
	var gate3 := xf * Vector3(north_gate_portal_local.x, 0.0, north_gate_portal_local.y)
	var gate_sc := Vector2(gate3.x, gate3.z)

	var rpts := PackedVector2Array()
	for r_v: Variant in (idx.get("rivers", []) as Array):
		var rd: Dictionary = r_v
		if str(rd.get("id", "")) != "xd.river.16":
			continue
		for rp_v: Variant in (rd.get("pts", []) as Array):
			var rp: Array = rp_v
			var rs: Vector2 = p_region.call("sphere_to_scene", float(rp[0]), float(rp[1]))
			if rs.distance_to(orig_trail_end_sc) < 280.0:
				rpts.append(rs)

	var cross_start := orig_trail_end_sc
	var mid_south := orig_trail_end_sc + Vector2(0.0, 56.0)
	var waypoints := [cross_start, mid_south, gate_sc]

	var n_bank := float(p_region.call("height_at", cross_start.x, cross_start.y))
	var s_bank := float(p_region.call("height_at", mid_south.x, mid_south.y))
	var deck_y := maxf(n_bank, s_bank) + 0.35

	trail_spur_pts_sc = PackedVector2Array()
	var step_m := 7.0
	for wi in range(waypoints.size() - 1):
		var a: Vector2 = waypoints[wi]
		var b: Vector2 = waypoints[wi + 1]
		var seg_n := maxi(1, int(ceil(a.distance_to(b) / step_m)))
		for si in range(1 if wi > 0 else 0, seg_n + 1):
			var q := a.lerp(b, float(si) / float(seg_n))
			if wi == 0 and si == 0:
				continue
			var gy := float(p_region.call("height_at", q.x, q.y))
			var near_r := false
			for rp in rpts:
				if rp.distance_to(q) < 32.0:
					near_r = true
					break
			var py := deck_y if (near_r and gy < deck_y - 1.05) else gy
			var sp: Vector2 = p_region.call("scene_to_sphere", q.x, q.y)
			pts.append([sp.x, sp.y, py])
			trail_spur_pts_sc.append(q)
	connected_trail_end_sc = gate_sc
	return true


func _stamp_scene(p: Vector2) -> void:
	keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))] = true


func _town_to_scene2(x: float, z: float) -> Vector2:
	var s := xf * Vector3(x, 0.0, z)
	return Vector2(s.x, s.z)


func _bin_keep() -> void:
	keep_bins.clear()
	if laid.is_empty():
		return
	for arr_key: String in ["lots", "ll_lots", "extra_lots", "grand_chapels"]:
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
	for op_v: Variant in (laid.get("oil_pads", []) as Array):
		var op: Dictionary = op_v
		var x0 := float(op.get("x0", 0.0)) - 18.0
		var x1 := float(op.get("x1", 0.0)) + 18.0
		var z0 := float(op.get("z0", 0.0)) - 18.0
		var z1 := float(op.get("z1", 0.0)) + 18.0
		var px := x0
		while px <= x1 + 0.01:
			var pz := z0
			while pz <= z1 + 0.01:
				_stamp_scene(_town_to_scene2(px, pz))
				pz += KEEP_BIN * 0.5
			px += KEEP_BIN * 0.5
	for q in trail_spur_pts_sc:
		for ox: float in [-2.5, 0.0, 2.5]:
			for oz: float in [-2.5, 0.0, 2.5]:
				_stamp_scene(q + Vector2(ox, oz))


func keep_plants(flora: Object) -> void:
	if flora == null or laid.is_empty():
		return
	var trs: Array = flora.get("towns_r")
	var found := false
	for t_v: Variant in trs:
		var t: Array = t_v
		var pt := Vector2(float(t[0]), float(t[1]))
		if pt.distance_to(pin_sc) < 120.0 or pt.distance_to(origin_sc) < 120.0:
			t[0] = origin_sc.x
			t[1] = origin_sc.y
			t[2] = maxf(float(t[2]), 950.0)
			t[3] = maxf(float(t[3]), 1650.0)
			found = true
			break
	if not found:
		trs.append([origin_sc.x, origin_sc.y, 950.0, 1650.0])
	# Clear wild forest from West Oilfield & Yuni's Mission compound (-1020, 20)
	var oil_sc := _town_to_scene2(-1020.0, 20.0)
	var oil_found := false
	for t_v: Variant in trs:
		var t: Array = t_v
		if Vector2(float(t[0]), float(t[1])).distance_to(oil_sc) < 20.0:
			t[2] = maxf(float(t[2]), 210.0)
			t[3] = maxf(float(t[3]), 340.0)
			oil_found = true
			break
	if not oil_found:
		trs.append([oil_sc.x, oil_sc.y, 210.0, 340.0])
	if keep_bins.is_empty():
		_bin_keep()
	stats["keep_bins"] = keep_bins.size()
	var tb: Dictionary = flora.get("trail_bins")
	tb.merge(keep_bins)


func setup_lod(parent_root: Node3D) -> bool:
	if parent_root == null or not FileAccess.file_exists(LOD_PATH):
		return false
	var gdoc := GLTFDocument.new()
	var gstate := GLTFState.new()
	var abs_p := ProjectSettings.globalize_path(LOD_PATH)
	if gdoc.append_from_file(abs_p, gstate) != OK:
		return false
	var gen := gdoc.generate_scene(gstate)
	var mesh := _extract_first_mesh(gen) if gen != null else null
	if gen != null:
		gen.free()
	if mesh == null:
		return false
	var mat := StandardMaterial3D.new()
	mat.resource_name = "qiblai_lod_vcol"
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = false
	mat.roughness = 0.86
	mat.metallic = 0.03
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	lod_mi = MeshInstance3D.new()
	lod_mi.name = "LOD_qiblai"
	lod_mi.mesh = mesh
	lod_mi.material_override = mat
	lod_mi.transform = xf
	lod_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lod_mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	lod_mi.visibility_range_end = 56000.0
	lod_mi.visibility_range_end_margin = 2000.0
	parent_root.add_child(lod_mi)
	lod_alpha = 1.0
	return true


static func _extract_first_mesh(nd: Node) -> Mesh:
	if nd is ImporterMeshInstance3D:
		var im: ImporterMesh = (nd as ImporterMeshInstance3D).mesh
		if im != null:
			return im.get_mesh()
	elif nd is MeshInstance3D:
		return (nd as MeshInstance3D).mesh
	for ch: Node in nd.get_children():
		var m := _extract_first_mesh(ch)
		if m != null:
			return m
	return null


func update_lod(cam_global: Vector3, dt: float, instant: bool = false) -> void:
	if lod_mi == null or not is_instance_valid(lod_mi):
		return
	var mounted := node != null and is_instance_valid(node)
	var pre_drop := false
	if mounted and cam_global != Vector3.INF:
		if centre_global().distance_to(cam_global) > drop_r - 220.0:
			pre_drop = true
	var target := 0.0 if (mounted and not pre_drop) else 1.0
	var step := 1.0 if instant else clampf(dt * FADE_SPEED, 0.01, 1.0)
	if absf(target - lod_alpha) > 1e-4:
		lod_alpha = target if absf(target - lod_alpha) <= step else (lod_alpha + (step if target > lod_alpha else -step))
	if lod_alpha <= 0.005:
		lod_mi.visible = false
		lod_mi.transparency = 1.0
	else:
		lod_mi.visible = true
		lod_mi.transparency = clampf(1.0 - lod_alpha, 0.0, 1.0)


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
		chapel_state = {}
		stats["dropped"] += 1
		return
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_finish()
	if not auto or node != null or _failed:
		return
	if _city == null and not _warm_failed and d < maxf(mount_r * WARM_K, warm_r):
		_job = {"warm": true, "t0": Time.get_ticks_msec()}
		_task = WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "qiblai kit pack")
		return
	if d < mount_r:
		_job = _new_build_job()
		_task = WorkerThreadPool.add_task(_build_worker.bind(_job), false, "qiblai city")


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
		var T0 := XaQiblaiTown.new()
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
	nd.name = "QiblaiCity"
	nd.transform = xf
	return {"node": nd, "t0": Time.get_ticks_msec()}


func _warm_worker(J: Dictionary) -> void:
	var T0 := XaQiblaiTown.new()
	if not T0.load_data():
		return
	J["city"] = T0.new_city()


func _build_worker(J: Dictionary) -> void:
	var T := XaQiblaiTown.new()
	if not T.load_data():
		return
	if _city == null:
		_city = T.new_city()
	T.build(J["node"] as Node3D, _city, Callable())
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
		push_warning("xa_qiblai_mount: Qiblai did not build")
		_job = {}
		return
	node = _job["node"] as Node3D
	town = _job["town"] as RefCounted
	# Attach KratorHeroStationRig stations and 8 married Grand Chapels on the main thread (never on worker pool).
	stats["hero_stations"] = XaQiblaiTown.add_hero_stations(node, laid, Callable(town, "height_at"))
	chapel_state = XaQiblaiTown.add_grand_chapels(node, laid, datum_m)
	stats["grand_chapels_built"] = int(chapel_state.get("count", 0))
	stats["grand_chapel_pieces"] = int(chapel_state.get("pieces", 0))
	stats["grand_chapel_lights"] = int(chapel_state.get("lights", 0))
	holder.add_child(node)
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(_job["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	print("xa_qiblai_mount: Qiblai mounted at (%.1f, %.1f) in %d ms (%d lots + %d ll + %d extra, %d grand chapels, %d hero stations)" % [
		origin_sc.x, origin_sc.y, int(stats["build_ms"]), int(stats["lots"]), int(stats["ll_lots"]), int(stats["extra_lots"]), int(stats["grand_chapels_built"]), int(stats["hero_stations"])])
	_job = {}


func update_lights(sun_alt_rad: float, hour: float, t: float, cam_global: Vector3) -> void:
	if node == null or not is_instance_valid(node) or chapel_state.is_empty():
		return
	XaQiblaiTown.update_chapel_lights(chapel_state, sun_alt_rad, hour, t, cam_global)
