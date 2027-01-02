extends RefCounted
## Full Canonical The Landing (`slanding001`) mounted at the real drawn Lake Qiblai outlet (`-227432.8, -55820.8`)
## in the 1:20 drawn Xanadu Sphere open world (`res://xanadu_open.tscn --drawn`).
## Strictly respects >= 50 m clearance from Qiblai's outer wall (`qb_poly`): `cut_record` mask is explicitly `0.0`
## inside `dist_to_poly(lx, lz, qb_poly) < 52.0`, inside Lake Qiblai (`lx > 175.0`), and inside `xd.river.16`.

const KWorkers := preload("res://krator/kworkers.gd")
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const XaLandingTown := preload("res://xanadu/xa_landing_town.gd")
const LandingDockyardsOpen := preload("res://landing_dockyards/ld_open_mount.gd")
const RideCarsScript := preload("res://krator/ride_cars.gd")
const XsLakeMount := preload("res://xsphere/xs_lake_mount.gd")

const LAID_PATH := "res://data/lower-lake-survey/landing-laid.json"
const CUT_META_PATH := "res://data/lower-lake-survey/landing-cut-ground.json"
const CUT_BIN_PATH := "res://data/lower-lake-survey/landing-cut-ground.bin"
const LOD_PATH := "res://data/lower-lake-survey/landing_lod.glb"
const TABLE_ID := "slanding001"
const KEEP_BIN := 4.0
const LOT_PAD := 2.4
const WAY_PAD := 1.2
const WARM_K := 1.8
const FADE_SPEED := 3.2
const DOCKYARDS_LOCAL := Vector3(148.0, 0.0, 62.0)


class LocalBoatFleet extends Node3D:
	var water_y := -780.48
	var _t := 0.0
	var boats: Array = []

	func add_boat(hull_id: String, speed: float, pts: Array, start_frac: float, deck_size: Vector3, deck_y: float) -> void:
		var c := Curve3D.new()
		for p_v: Variant in pts:
			c.add_point(p_v as Vector3)
		if pts.size() >= 2:
			c.add_point(pts[0] as Vector3)
		c.bake_interval = 1.5
		var total_len := c.get_baked_length()
		if total_len < 1.0:
			return
		var body := AnimatableBody3D.new()
		body.name = ("LandingBoat_%d_%s" % [boats.size(), hull_id]).validate_node_name()
		body.sync_to_physics = false
		add_child(body)
		var hull := RideCarsScript.attach_watercraft_hull(body, hull_id, true)
		var col := CollisionShape3D.new()
		col.name = "WalkDeckBox"
		var bx := BoxShape3D.new()
		bx.size = deck_size
		col.shape = bx
		col.position = Vector3(0.0, deck_y, 0.0)
		body.add_child(col)
		boats.append({
			"curve": c, "len": total_len, "body": body, "hull": hull, "hull_id": hull_id,
			"speed": speed, "dist": fposmod(start_frac * total_len, total_len), "phase": float(boats.size()) * 1.51,
		})
		step(0.0)

	func _physics_process(dt: float) -> void:
		step(dt)

	func step(dt: float) -> void:
		_t += maxf(0.0, dt)
		for b_v: Variant in boats:
			var b: Dictionary = b_v
			var total_len := float(b["len"])
			var d := fposmod(float(b["dist"]) + float(b["speed"]) * dt, total_len)
			b["dist"] = d
			var c: Curve3D = b["curve"]
			var p_c := c.sample_baked(d)
			var p_f := c.sample_baked(fposmod(d + 1.0, total_len))
			var p_b := c.sample_baked(fposmod(d - 1.0, total_len))
			var tan_v := p_f - p_b
			tan_v.y = 0.0
			tan_v = Vector3.FORWARD if tan_v.length_squared() < 1e-6 else tan_v.normalized()
			var ph := _t * 1.35 + float(b["phase"])
			var heave := sin(ph) * 0.04
			var right := tan_v.cross(Vector3.UP).normalized()
			var up := right.cross(tan_v).normalized()
			var plus_z := (RideCarsScript.WATERCRAFT_SPECS.get(str(b["hull_id"]), {}) as Dictionary).has("native")
			var basis := Basis(-right, up, tan_v) if plus_z else Basis(right, up, -tan_v)
			basis = (basis * Basis(Vector3.FORWARD, sin(ph * 0.85) * 0.015) * Basis(Vector3.RIGHT, cos(ph * 0.65) * 0.01)).orthonormalized()
			(b["body"] as AnimatableBody3D).transform = Transform3D(basis, Vector3(p_c.x, water_y + heave, p_c.z))
			var hull := b.get("hull") as Node3D
			if hull != null:
				RideCarsScript._step_watercraft_hull(hull, _t, dt, true)


var region: RefCounted = null
var holder: Node3D = null
var laid: Dictionary = {}
var cut_meta: Dictionary = {}
var origin_sc := Vector2.ZERO
var pin_sc := Vector2.ZERO
var datum_m := -780.48
var centre_xz := Vector2(-150.0, -60.0)
var xf := Transform3D.IDENTITY
var centre_local := Vector3(-150.0, -760.48, -60.0)
var mount_r := 7000.0
var drop_r := 13000.0
var warm_r := 0.0
var boat_routes: Array = []

var town: RefCounted = null
var node: Node3D = null
var dockyards: Node3D = null
var lod_mi: MeshInstance3D = null
var lod_alpha := 1.0
var keep_bins := {}
var cut_record: Dictionary = {}
var auto := DisplayServer.get_name() != "headless"
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "keep_bins": 0, "lots": 0, "ll_lots": 0, "boats": 0, "dockyards_zones": 0}

var _city: KratorMultikitCity = null
var _ld_mats: RefCounted = null
var _task := -1
var _warm_failed := false
var _failed := false
var _job: Dictionary = {}


static func _pt_in_poly(p: Vector2, poly: PackedVector2Array) -> bool:
	var c := false
	var n := poly.size()
	var j := n - 1
	for i in range(n):
		var a := poly[i]
		var b := poly[j]
		if ((a.y > p.y) != (b.y > p.y)) and (p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x):
			c = not c
		j = i
	return c


static func _dist_to_poly(p: Vector2, poly: PackedVector2Array) -> float:
	if poly.size() < 3:
		return 1e9
	if _pt_in_poly(p, poly):
		return -1.0
	var best := 1e9
	var n := poly.size()
	for i in range(n):
		var a := poly[i]
		var b := poly[(i + 1) % n]
		var ab := b - a
		var l2 := maxf(1e-6, ab.length_squared())
		var t := clampf((p - a).dot(ab) / l2, 0.0, 1.0)
		best = minf(best, p.distance_to(a + ab * t))
	return best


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
	var os_sp: Array = fr.get("origin_sphere", [-227432.796875, -55820.80078125])
	# Use old_pin_sphere so keep_plants() finds and relocates slanding001 in flora.towns_r
	# and _drawn_at() maps "Town · The Landing" to the relocated outlet centre.
	var pin_sp: Array = fr.get("old_pin_sphere", [-226589.90625, -54648.19921875])
	var ctr: Array = fr.get("centre", [-150.0, -60.0])
	var rot := float(fr.get("rot_rad", -0.3083))
	datum_m = float(fr.get("datum_m", cut_meta.get("datum_m", -780.48)))

	origin_sc = region.call("sphere_to_scene", float(os_sp[0]), float(os_sp[1]))
	pin_sc = region.call("sphere_to_scene", float(pin_sp[0]), float(pin_sp[1]))
	centre_xz = Vector2(float(ctr[0]), float(ctr[1]))
	xf = Transform3D(Basis(Vector3.UP, rot), Vector3(origin_sc.x, 0.0, origin_sc.y))
	centre_local = Vector3(centre_xz.x, datum_m + 20.0, centre_xz.y)

	var base_lots: Array = laid.get("lots", []) as Array
	var ll_lots: Array = laid.get("ll_lots", []) as Array
	var all_lots := base_lots.duplicate()
	all_lots.append_array(ll_lots)
	laid["all_lots"] = all_lots
	stats["lots"] = base_lots.size()
	stats["ll_lots"] = ll_lots.size()

	# 3 routes verified strictly in wet water (mask==1 or 2) and clearing both stone piers (z=±55, x=120..366).
	boat_routes = [
		{"hull_id": "xanadu_longtail_ferry_sweep", "speed": 2.6, "start": 0.0, "deck_size": Vector3(2.4, 0.24, 7.6), "deck_y": 0.40,
			"pts": [Vector3(10.0, datum_m, 0.0), Vector3(130.0, datum_m, 2.0), Vector3(180.0, datum_m, -12.0), Vector3(215.0, datum_m, 0.0), Vector3(180.0, datum_m, 12.0), Vector3(130.0, datum_m, -2.0)]},
		{"hull_id": "xanadu_cargo_ferry", "speed": 2.2, "start": 0.35, "deck_size": Vector3(3.2, 0.28, 8.6), "deck_y": 0.45,
			"pts": [Vector3(245.0, datum_m, -105.0), Vector3(445.0, datum_m, -110.0), Vector3(465.0, datum_m, -210.0), Vector3(260.0, datum_m, -200.0)]},
		{"hull_id": "xanadu_cargo_ferry", "speed": 2.1, "start": 0.7, "deck_size": Vector3(3.2, 0.28, 8.6), "deck_y": 0.45,
			"pts": [Vector3(250.0, datum_m, 105.0), Vector3(455.0, datum_m, 110.0), Vector3(465.0, datum_m, 215.0), Vector3(255.0, datum_m, 200.0)]},
	]

	for r_v: Variant in table:
		var r: Dictionary = r_v
		if str(r.get("id", "")) == TABLE_ID:
			mount_r = maxf(mount_r, float(r.get("mount_r", mount_r)))
			drop_r = maxf(drop_r, float(r.get("drop_r", drop_r)))
			break

	var ld_ck := ""
	var ld_hit := false
	if KBuildCache.enabled():
		ld_ck = KBuildCache.key(["xa_landing_cut_v1", origin_sc, rot, datum_m, OS.get_cmdline_user_args().has("--no-landing-dockyards"), KBuildCache.file_hash(CUT_BIN_PATH), KBuildCache.file_hash(CUT_META_PATH), KBuildCache.file_hash("res://xanadu/xa_landing_mount.gd")], ["res://krator/kbuild_cache.gd"])
		var cr := KBuildCache.load_entry("xa_landing_cut", ld_ck)
		if cr != null and cr.has_meta("d") and cr.get_meta("d") is Dictionary:
			var cd: Dictionary = cr.get_meta("d")
			cut_record = cd.get("cut", {})
			stats["river_keep_cells"] = int(cd.get("river_keep_cells", 0))
			ld_hit = not cut_record.is_empty()
	if not ld_hit:
		cut_record = _build_cut_record(rot)
		# xd.river.0 reaches Lake Qiblai through the flats across this frame's box edge (local 120..160, -470..-450): the cut lifted
		# it 2.8 m over the lake's level. xd.river.16 keeps its own band (|z| < 22 m) above (XsLakeMount.keep_off_rivers)
		if not cut_record.is_empty():
			stats["river_keep_cells"] = XsLakeMount.keep_off_rivers(cut_record, region.get("region_streams") as Array, ["xd.river.0"])
			if ld_ck != "":
				var sr := Resource.new()
				sr.set_meta("d", {"cut": cut_record, "river_keep_cells": stats.get("river_keep_cells", 0)})
				KBuildCache.save_entry("xa_landing_cut", ld_ck, sr)
	XaLandingTown.warm_materials()
	return true


func _build_cut_record(rot: float) -> Dictionary:
	if not FileAccess.file_exists(CUT_BIN_PATH):
		return {}
	var gn := int(cut_meta.get("nx", 451))
	var gcell := float(cut_meta.get("step", 4.0))
	var ghalf := float(cut_meta.get("half", 900.0))
	var c0 := float(cut_meta.get("c0", -150.0))
	var c1 := float(cut_meta.get("c1", -60.0))
	var level := float(cut_meta.get("datum_m", datum_m))
	var raw := FileAccess.get_file_as_bytes(CUT_BIN_PATH)
	if raw.size() < gn * gn * 2:
		return {}
	var grid := PackedFloat32Array()
	grid.resize(gn * gn)
	for idx in range(gn * gn):
		var q := raw.decode_s16(idx * 2)
		grid[idx] = 0.0 if q == -32768 else float(q) * 0.1

	# Excavate -1.8 m Sunk Graving Drydock ([108..130] x [51..77], >= 86 m clear of Qiblai wall & >= 29 m clear of xd.river.16)
	if not OS.get_cmdline_user_args().has("--no-landing-dockyards"):
		var x0_g := c0 - ghalf
		var z0_g := c1 - ghalf
		var dx0 := clampi(int(floor((104.0 - x0_g) / gcell)), 0, gn - 1)
		var dx1 := clampi(int(ceil((172.0 - x0_g) / gcell)), 0, gn - 1)
		var dz0 := clampi(int(floor((50.0 - z0_g) / gcell)), 0, gn - 1)
		var dz1 := clampi(int(ceil((107.0 - z0_g) / gcell)), 0, gn - 1)
		for iz_d in range(dz0, dz1 + 1):
			var pz_d := z0_g + float(iz_d) * gcell
			var row_d := iz_d * gn
			for ix_d in range(dx0, dx1 + 1):
				var px_d := x0_g + float(ix_d) * gcell
				if px_d >= 108.0 and px_d <= 130.0 and pz_d >= 51.0 and pz_d <= 77.0:
					grid[row_d + ix_d] = minf(grid[row_d + ix_d], -2.45)
				else:
					grid[row_d + ix_d] = minf(grid[row_d + ix_d], 2.15)

	var qb_poly := PackedVector2Array()
	for pt_v: Variant in (cut_meta.get("qiblai_wall_local", []) as Array):
		var pt: Array = pt_v
		qb_poly.append(Vector2(float(pt[0]), float(pt[1])))

	var cut_cell := 20.0
	var mn := int(round(2.0 * ghalf / cut_cell)) + 1
	var mask := PackedFloat32Array()
	mask.resize(mn * mn)
	for j in range(mn):
		var zg := -ghalf + float(j) * cut_cell
		var lz := zg + c1
		for i in range(mn):
			var xg := -ghalf + float(i) * cut_cell
			var lx := xg + c0
			var d_qb := _dist_to_poly(Vector2(lx, lz), qb_poly)
			if d_qb < 52.0 or lx > 175.0 or (absf(lz) < 22.0 and lx < 175.0):
				mask[j * mn + i] = 0.0
				continue
			var w_qb := smoothstep(52.0, 84.0, d_qb)
			var w_lake := 1.0 - smoothstep(130.0, 175.0, lx)
			var w_riv := smoothstep(22.0, 42.0, absf(lz)) if lx < 175.0 else 1.0
			var dx := maxf(0.0, maxf(-640.0 - lx, lx - 240.0))
			var dz := maxf(0.0, maxf(-440.0 - lz, lz - 440.0))
			var w_box := 1.0 - smoothstep(0.0, 140.0, sqrt(dx * dx + dz * dz))
			var edge := 1.0 - smoothstep(ghalf - 120.0, ghalf - 20.0, maxf(absf(xg), absf(zg)))
			mask[j * mn + i] = w_qb * w_lake * w_riv * w_box * edge

	var bx := Rect2(origin_sc, Vector2.ZERO)
	for sx: float in [-ghalf, ghalf]:
		for sz: float in [-ghalf, ghalf]:
			var p3 := xf * Vector3(c0 + sx, 0.0, c1 + sz)
			bx = bx.expand(Vector2(p3.x, p3.z))

	return {
		"key": "landing",
		"pin": origin_sc,
		"rot": rot + PI,
		"c0": c0,
		"c1": c1,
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


func _stamp_scene(p: Vector2) -> void:
	keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))] = true


func _town_to_scene2(x: float, z: float) -> Vector2:
	var s := xf * Vector3(x, 0.0, z)
	return Vector2(s.x, s.z)


func _bin_keep() -> void:
	keep_bins.clear()
	if laid.is_empty():
		return
	for arr_key: String in ["lots", "ll_lots"]:
		for L_v: Variant in (laid.get(arr_key, []) as Array):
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
	if not OS.get_cmdline_user_args().has("--no-landing-dockyards"):
		var ldx := 102.0
		while ldx <= 214.01:
			var ldz := 48.0
			while ldz <= 108.01:
				_stamp_scene(_town_to_scene2(ldx, ldz))
				ldz += KEEP_BIN * 0.5
			ldx += KEEP_BIN * 0.5


func keep_plants(flora: Object) -> void:
	if flora == null or laid.is_empty():
		return
	var gc2 := _town_to_scene2(centre_xz.x, centre_xz.y)
	var trs: Array = flora.get("towns_r")
	var found := false
	for t_v: Variant in trs:
		var t: Array = t_v
		var pt := Vector2(float(t[0]), float(t[1]))
		if pt.distance_to(pin_sc) < 120.0 or pt.distance_to(gc2) < 120.0:
			t[0] = gc2.x
			t[1] = gc2.y
			t[2] = maxf(float(t[2]), 520.0)
			t[3] = maxf(float(t[3]), 920.0)
			found = true
			break
	if not found:
		trs.append([gc2.x, gc2.y, 520.0, 920.0])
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
		l_ck = KBuildCache.key(["xa_landing_lod_v1", KBuildCache.file_hash(LOD_PATH)], ["res://krator/kbuild_cache.gd"])
		var lr := KBuildCache.load_entry("xa_landing_lod", l_ck)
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
			KBuildCache.save_entry("xa_landing_lod", l_ck, ls)
	var mat := StandardMaterial3D.new()
	mat.resource_name = "landing_lod_vcol"
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = false
	mat.roughness = 0.86
	mat.metallic = 0.03
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	lod_mi = MeshInstance3D.new()
	lod_mi.name = "LOD_landing"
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
			KWorkers.join(_task)
			_task = -1
			_job = {}
		node.queue_free()
		node = null
		dockyards = null
		town = null
		stats["dropped"] += 1
		return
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
		_task = KWorkers.track(WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "landing kit pack"), "landing kit pack")
		return
	if d < mount_r:
		_job = _new_build_job()
		_task = KWorkers.track(WorkerThreadPool.add_task(_build_worker.bind(_job), false, "landing town"), "landing town")


func mount_now() -> void:
	if holder == null or laid.is_empty() or node != null:
		return
	if _task >= 0:
		KWorkers.join(_task)
		_task = -1
		_finish()
		if node != null:
			return
	if _city == null:
		var T0 := XaLandingTown.new()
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
	nd.name = "LandingTown"
	nd.transform = xf
	return {"node": nd, "t0": Time.get_ticks_msec()}


func _warm_worker(J: Dictionary) -> void:
	var T0 := XaLandingTown.new()
	if not T0.load_data():
		return
	J["city"] = T0.new_city()


func _build_worker(J: Dictionary) -> void:
	var T := XaLandingTown.new()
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
		push_warning("xa_landing_mount: The Landing did not build")
		_job = {}
		return
	node = _job["node"] as Node3D
	town = _job["town"] as RefCounted
	if not OS.get_cmdline_user_args().has("--no-landing-dockyards"):
		dockyards = LandingDockyardsOpen.new()
		dockyards.name = "LandingDockyards"
		var dy_pos := Vector3(DOCKYARDS_LOCAL.x, datum_m + DOCKYARDS_LOCAL.y, DOCKYARDS_LOCAL.z)
		dockyards.position = dy_pos
		node.add_child(dockyards)
		var dy_st: Dictionary = dockyards.call("build_all", _ld_mats, Callable(self, "height_in_town_frame"), dy_pos)
		_ld_mats = dockyards.get("mats")
		stats["dockyards_zones"] = int(dy_st.get("zones", 0))
	var fleet := LocalBoatFleet.new()
	fleet.name = "LandingHarbourFleet"
	fleet.water_y = datum_m
	node.add_child(fleet)
	for br_v: Variant in boat_routes:
		var br: Dictionary = br_v
		fleet.add_boat(str(br["hull_id"]), float(br["speed"]), br["pts"] as Array, float(br["start"]),
			br["deck_size"] as Vector3, float(br["deck_y"]))
	stats["boats"] = boat_routes.size()
	holder.add_child(node)
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(_job["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	print("xa_landing_mount: The Landing mounted at (%.1f, %.1f) lake %.2f m in %d ms (%d lots + %d ll, %d boats)" % [
		origin_sc.x, origin_sc.y, datum_m, int(stats["build_ms"]), int(stats["lots"]), int(stats["ll_lots"]), int(stats["boats"])])
	_job = {}


func height_in_town_frame(x: float, z: float) -> float:
	if region == null:
		return float(town.call("height_at", x, z)) if town != null else datum_m
	var s := xf * Vector3(x, 0.0, z)
	return float(region.call("height_at", s.x, s.z))


func contains_underground(world_p: Vector3) -> bool:
	if dockyards != null and is_instance_valid(dockyards):
		return bool(dockyards.call("contains_underground", world_p))
	return false


func tick(dt: float, _day: float, _hour: float, cam: Vector3) -> void:
	if dockyards != null and is_instance_valid(dockyards):
		dockyards.call("tick_open", dt, cam)
