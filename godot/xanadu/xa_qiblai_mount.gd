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
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const XaQiblaiTown := preload("res://xanadu/xa_qiblai_town.gd")
const PlacedQiblaiSim := preload("res://xanadu/xa_placed_qiblai_sim.gd")
const QiblaiConcessionOpen := preload("res://qiblai_concession/qc_open_mount.gd")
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
const SIM_ON_WORKER := ["climate", "nav", "lots", "gathering", "people_open", "depots", "containers_open",
	"containers", "keeps", "people", "posts", "seats", "stocks", "accounts", "ledger", "clock", "supply", "warm"]
const FLOORS := ["PlinthColliders", "TempleMountainColliders", "QiblaiConcessionBodies"]
const CONCESSION_LOCAL := Vector3(-1010.0, 18.2, -55.0)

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
var concession: Node3D = null
var sim: Node3D = null
var crowd: Node3D = null
var people: Node3D = null
var lod_mi: MeshInstance3D = null
var lod_alpha := 1.0
var keep_bins := {}
var cut_record: Dictionary = {}
var auto := DisplayServer.get_name() != "headless"
var with_sim := not OS.get_cmdline_user_args().has("--no-qiblai-sim")
var with_crowd := DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--no-crowd")
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "keep_bins": 0, "lots": 0, "ll_lots": 0, "extra_lots": 0, "grand_chapels": 0, "hero_stations": 0}
var chapel_state: Dictionary = {}

var _city: KratorMultikitCity = null
var _qc_mats: RefCounted = null
var _task := -1
var _dress := -1
var _sim_new: Node3D = null
var _sim_steps: Array = []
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

	var qb_ck := ""
	var qb_hit := false
	if KBuildCache.enabled():
		qb_ck = KBuildCache.key(["xa_qiblai_cut_v1", origin_sc, rot, pin_local, datum_m, KBuildCache.file_hash(CUT_BIN_PATH), KBuildCache.file_hash(CUT_META_PATH), KBuildCache.file_hash("res://xanadu/xa_qiblai_mount.gd")], ["res://krator/kbuild_cache.gd"])
		var cr := KBuildCache.load_entry("xa_qiblai_cut", qb_ck)
		if cr != null and cr.has_meta("d") and cr.get_meta("d") is Dictionary:
			var cd: Dictionary = cr.get_meta("d")
			cut_record = cd.get("cut", {})
			stats["river_keep_cells"] = int(cd.get("river_keep_cells", 0))
			qb_hit = not cut_record.is_empty()
	if not qb_hit:
		cut_record = _build_cut_record(rot)
		# xd.river.16 (Nahr ash-Shalalat) leaves Lake Qiblai through the flats at this frame's (970..1010, -797..-823), inside the
		# north guard's 835: the cut lifted its head 6.7 m over the lake's level (XsLakeMount.keep_off_rivers)
		if not cut_record.is_empty():
			stats["river_keep_cells"] = XsLakeMount.keep_off_rivers(cut_record, region.get("region_streams") as Array, ["xd.river.16"])
			if qb_ck != "":
				var sr := Resource.new()
				sr.set_meta("d", {"cut": cut_record, "river_keep_cells": stats.get("river_keep_cells", 0)})
				KBuildCache.save_entry("xa_qiblai_cut", qb_ck, sr)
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

	# Grade West-Bench LC-06 Oil Concession, 12 relocated pumpjacks, Workers' Village, Council Generator & sunken vaults cleanly
	for iz_g in range(gn):
		var pz := -ghalf + float(iz_g) * gcell
		var row_g := iz_g * gn
		for ix_g in range(gn):
			var px := -ghalf + float(ix_g) * gcell
			if px < -840.0 and px > -1188.0 and pz > -245.0 and pz < 320.0:
				# Excavate sunken -3.8 m Blowout Cellar ([-1090..-1030] x [10..50]) & -2.4 m Yuni Cloister/School/Tower ([-1096..-972] x [-160..-66])
				if px >= -1090.0 and px <= -1030.0 and pz >= 10.0 and pz <= 50.0:
					grid[row_g + ix_g] = 13.7
				elif px >= -1096.0 and px <= -972.0 and pz >= -160.0 and pz <= -66.0:
					grid[row_g + ix_g] = 15.1
				elif px >= -890.0 and px <= -845.0 and pz >= -45.0 and pz <= 55.0:
					grid[row_g + ix_g] = 23.9
				elif px >= -1150.0 and px <= -940.0 and pz >= 160.0 and pz <= 315.0:
					grid[row_g + ix_g] = 28.8
				elif px >= -1180.0 and px <= -890.0 and pz >= -110.0 and pz <= 115.0:
					grid[row_g + ix_g] = 18.0

	var cut_cell := 20.0
	var mn := int(round(2.0 * ghalf / cut_cell)) + 1
	var mask := PackedFloat32Array()
	mask.resize(mn * mn)
	for j in range(mn):
		var lz := -ghalf + float(j) * cut_cell
		for i in range(mn):
			var lx := -ghalf + float(i) * cut_cell
			# Full weight across ±804 m outer mandala (widened 240 m outer feather to 1000..1170) and full West Bench [-1185..-804] x [-330..+320].
			var d_mandala := maxf(absf(lx), absf(lz))
			var w_city := 1.0 - smoothstep(1000.0, 1170.0, d_mandala)
			var dx_oil := maxf(0.0, maxf(-1185.0 - lx, lx + 804.0))
			var dz_oil := maxf(0.0, maxf(-330.0 - lz, lz - 320.0))
			var d_oil := sqrt(dx_oil * dx_oil + dz_oil * dz_oil)
			var w_oil := 1.0 - smoothstep(12.0, 95.0, d_oil)
			var w := maxf(w_city, w_oil)
			# Feather out north of z=-835..-980 so Nahr ash-Shalalat (xd.river.16) stays natural.
			var n_guard := 1.0 - smoothstep(835.0, 980.0, -lz)
			# Guarantee mask==0.0 around baked skm4jjo2vl pin (-272.7, -1110.3).
			var d_pin := Vector2(lx - pin_local.x, lz - pin_local.y).length()
			var p_guard := smoothstep(55.0, 110.0, d_pin)
			var west_oil_band := lx < -820.0 and absf(lz) < 360.0
			var edge := (1.0 - smoothstep(ghalf - 24.0, ghalf - 4.0, maxf(absf(lx), absf(lz)))) if west_oil_band else (1.0 - smoothstep(ghalf - 120.0, ghalf - 20.0, maxf(absf(lx), absf(lz))))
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


func height_in_town_frame(x: float, z: float) -> float:
	if region == null:
		return float(town.call("height_at", x, z)) if town != null else datum_m
	var s := xf * Vector3(x, 0.0, z)
	return float(region.call("height_at", s.x, s.z))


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
			t[2] = maxf(float(t[2]), 260.0)
			t[3] = maxf(float(t[3]), 400.0)
			oil_found = true
			break
	if not oil_found:
		trs.append([oil_sc.x, oil_sc.y, 260.0, 400.0])
	if keep_bins.is_empty():
		_bin_keep()
	stats["keep_bins"] = keep_bins.size()
	var tb: Dictionary = flora.get("trail_bins")
	tb.merge(keep_bins)


func setup_lod(parent_root: Node3D) -> bool:
	if parent_root == null or not FileAccess.file_exists(LOD_PATH):
		return false
	var mesh: Mesh = null
	var l_ck := ""
	if KBuildCache.enabled():
		l_ck = KBuildCache.key(["xa_qiblai_lod_v1", KBuildCache.file_hash(LOD_PATH)], ["res://krator/kbuild_cache.gd"])
		var lr := KBuildCache.load_entry("xa_qiblai_lod", l_ck)
		if lr != null and lr.has_meta("m") and lr.get_meta("m") is Mesh:
			mesh = lr.get_meta("m")
	if mesh == null:
		var gdoc := GLTFDocument.new()
		var gstate := GLTFState.new()
		var abs_p := ProjectSettings.globalize_path(LOD_PATH)
		if gdoc.append_from_file(abs_p, gstate) != OK:
			return false
		var gen := gdoc.generate_scene(gstate)
		mesh = _extract_first_mesh(gen) if gen != null else null
		if gen != null:
			gen.free()
		if mesh == null:
			return false
		if l_ck != "":
			var ls := Resource.new()
			ls.set_meta("m", mesh)
			KBuildCache.save_entry("xa_qiblai_lod", l_ck, ls)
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


func is_busy() -> bool:
	return _task >= 0 or _sim_steps.size() > 1


func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree() or laid.is_empty():
		return
	var d := distance_to(cam_global)
	if node != null and d > drop_r:
		if _task >= 0:
			KWorkers.join(_task)
			_task = -1
			_job = {}
		node.queue_free()
		node = null
		concession = null
		town = null
		chapel_state = {}
		stats["dropped"] += 1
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
	if not auto or node != null or _failed:
		return
	if _city == null and not _warm_failed and d < maxf(mount_r * WARM_K, warm_r):
		_job = {"warm": true, "t0": Time.get_ticks_msec()}
		_task = KWorkers.track(WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "qiblai kit pack"), "qiblai kit pack")
		return
	if d < mount_r:
		_job = _new_build_job()
		_task = KWorkers.track(WorkerThreadPool.add_task(_build_worker.bind(_job), false, "qiblai city"), "qiblai city")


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
		var T0 := XaQiblaiTown.new()
		if not T0.load_data():
			_failed = true
			stats["failed"] += 1
			return
		_city = T0.new_city()
	_job = _new_build_job()
	_build_worker(_job)
	_finish()
	_sim_now()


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
	if _job.get("town") == null:
		_failed = true
		stats["failed"] += 1
		push_warning("xa_qiblai_mount: Qiblai did not build")
		_job = {}
		return
	var J := _job
	_job = {}
	node = J["node"] as Node3D
	town = J["town"] as RefCounted
	# Attach KratorHeroStationRig stations and 8 married Grand Chapels on the main thread (never on worker pool).
	stats["hero_stations"] = XaQiblaiTown.add_hero_stations(node, laid, Callable(town, "height_at"))
	chapel_state = XaQiblaiTown.add_grand_chapels(node, laid, datum_m)
	stats["grand_chapels_built"] = int(chapel_state.get("count", 0))
	stats["grand_chapel_pieces"] = int(chapel_state.get("pieces", 0))
	stats["grand_chapel_lights"] = int(chapel_state.get("lights", 0))
	if not OS.get_cmdline_user_args().has("--no-qiblai-concession"):
		concession = QiblaiConcessionOpen.new()
		concession.name = "QiblaiConcession"
		var c_pos := Vector3(CONCESSION_LOCAL.x, datum_m + CONCESSION_LOCAL.y, CONCESSION_LOCAL.z)
		concession.position = c_pos
		node.add_child(concession)
		var qc_st: Dictionary = concession.call("build_all", _qc_mats, Callable(self, "height_in_town_frame"), c_pos)
		_qc_mats = concession.get("mats")
		stats["concession_zones"] = int(qc_st.get("zones", 0))
	holder.add_child(node)
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(J["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	print("xa_qiblai_mount: Qiblai mounted at (%.1f, %.1f) in %d ms (%d lots + %d ll + %d extra, %d grand chapels, %d hero stations)" % [
		origin_sc.x, origin_sc.y, int(stats["build_ms"]), int(stats["lots"]), int(stats["ll_lots"]), int(stats["extra_lots"]), int(stats["grand_chapels_built"]), int(stats["hero_stations"])])
	if with_sim:
		if people == null:
			_start_sim()
		else:
			_sim_awake(true)


func _start_sim() -> void:
	people = Node3D.new()
	people.name = "QiblaiPeople"
	people.transform = xf
	holder.add_child(people)
	var cr: Node3D = null
	if with_crowd and KratorSimCrowd.has_character_pieces():
		cr = KratorSimCrowd.new()
		cr.name = "QiblaiSimCrowd"
		cr.set("mode", "qiblai")
		cr.set("ground_fn", Callable(self, "height_in_town_frame"))
		cr.set("cloth_hero_dist", 0.0)
	_sim_new = PlacedQiblaiSim.new()
	_sim_new.name = "QiblaiSim"
	_sim_new.set("budget_ms", PlacedQiblaiSim.TICK_MS)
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
	var a: Array = PlacedQiblaiSim.adapt(laid, Callable(self, "height_in_town_frame"))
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
		if concession != null and is_instance_valid(concession):
			concession.set("sim_ref", sim)
		_tell_floors())
	_job = {"sim": true, "t0": Time.get_ticks_msec()}
	_task = KWorkers.track(WorkerThreadPool.add_task(_sim_worker.bind(_sim_new, on_worker), false, "qiblai city people"), "qiblai city people")
	if cr != null:
		_dress = KWorkers.track(WorkerThreadPool.add_task(KratorSimCrowd.prewarm.bind(_sim_new.call("pool_specs")), false, "qiblai city clothes"), "qiblai city clothes")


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
		if not FLOORS.has(str(b.name)) and not (b.get_parent() != null and str(b.get_parent().name) == "QiblaiConcessionBodies"):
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


func contains_underground(world_p: Vector3) -> bool:
	if concession != null and is_instance_valid(concession):
		return bool(concession.call("contains_underground", world_p))
	return false


func tick(dt: float, day: float, hour: float, cam: Vector3) -> void:
	if concession != null and is_instance_valid(concession):
		concession.call("tick_anim", dt, cam)
	if _dress >= 0 and KWorkers.pump(_dress):
		KWorkers.join(_dress)
		_dress = -1
	if _dress < 0 and _task < 0 and node != null and _sim_steps.size() == 1:
		_run_sim_steps(1)
	if sim == null or node == null or not is_instance_valid(sim) or not people.visible:
		return
	sim.call("tick_frame", dt, day, hour, people.global_transform.affine_inverse() * cam)


func update_lights(sun_alt_rad: float, hour: float, t: float, cam_global: Vector3) -> void:
	if node == null or not is_instance_valid(node) or chapel_state.is_empty():
		return
	XaQiblaiTown.update_chapel_lights(chapel_state, sun_alt_rad, hour, t, cam_global)
