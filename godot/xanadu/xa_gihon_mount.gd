extends RefCounted
## Full Canonical Gihon (`sgihon00001`, Domain of the Sultan's Heir, Lower Lake Garrison City & Sultan's Mint, 1,060 m Chiang Mai wall
## + 300 m Forbidden City + 12 chahar-bagh gardens + Lake Qiblai harbour & mole) mounted in the 1:20 drawn
## Xanadu Sphere open world (`res://xanadu_open.tscn --drawn`):
##   - Wraps `xa_gihon_town.gd` (`gihon-laid.json` + `gihon-cut-ground.{bin,json}`) matching `xa_erehwon_city_mount.gd`;
##   - 100% of `1,664` building/wall/harbour/FC lots + `2,188` garden tiles + `11` moored boats exist inside
##     `res://data/xanadu-lake/kits` (zero fallback packs, zero missing pieces);
##   - Registers Gihon's cut record (`c0=0, c1=600, ghalf=1200, rot=rot_rad+PI, mcell=20.0`) covering the dredged
##     harbour basin, amphitheatre, and Forbidden City plateau;
##   - Relocates `sgihon00001` inside `flora.towns_r` to city centre `(0, 700)` and merges all lots, garden tiles,
##     and ways into `flora.trail_bins`;
##   - Builds `GihonCity` on a serialized `WorkerThreadPool` task, attaches 7 `KratorHeroStationRig` stations
##     (6 Sultan's Mint + wharf crane) and floating-origin-safe `LocalBoatFleet` (4 Lake Qiblai routes) on the main
##     thread in `_finish()`, and manages horizon LOD shell `gihon_lod.glb`.

const KWorkers := preload("res://krator/kworkers.gd")
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const XaGihonTown := preload("res://xanadu/xa_gihon_town.gd")
const GihonForbiddenMintOpen := preload("res://gihon_mint/gm_open_mount.gd")
const PlacedGihonSim := preload("res://xanadu/xa_placed_gihon_sim.gd")
const RideCarsScript := preload("res://krator/ride_cars.gd")

const LAID_PATH := "res://data/lower-lake-survey/gihon-laid.json"
const CUT_META_PATH := "res://data/lower-lake-survey/gihon-cut-ground.json"
const CUT_BIN_PATH := "res://data/lower-lake-survey/gihon-cut-ground.bin"
const LOD_PATH := "res://data/lower-lake-survey/gihon_lod.glb"
const TABLE_ID := "sgihon00001"
const KEEP_BIN := 4.0
const LOT_PAD := 2.4
const WAY_PAD := 1.2
const WARM_K := 1.8
const FADE_SPEED := 3.2
const FORBIDDEN_MINT_LOCAL := Vector3(401.0, 52.0, 1146.0)
const SIM_ON_WORKER := ["climate", "nav", "lots", "gathering", "people_open", "depots", "containers_open",
	"containers", "keeps", "people", "posts", "seats", "stocks", "accounts", "ledger", "clock", "supply", "warm"]
const FLOORS := ["PlinthColliders", "GardenColliders", "TemplePodiumColliders", "HeirPavilionFloor", "GihonForbiddenMintBodies"]


## Floating-origin-safe harbour boat spline runner using LOCAL `body.transform` under `GihonCity`.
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
		body.name = ("HarbourBoat_%d_%s" % [boats.size(), hull_id]).validate_node_name()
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
			"speed": speed, "dist": fposmod(start_frac * total_len, total_len), "phase": float(boats.size()) * 1.37,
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
var centre_xz := Vector2(0.0, 700.0)
var xf := Transform3D.IDENTITY
var centre_local := Vector3(0.0, -735.48, 700.0)
var mount_r := 9000.0
var drop_r := 16000.0
var warm_r := 0.0
var boat_routes: Array = []

var town: RefCounted = null
var node: Node3D = null
var forbidden_mint: Node3D = null
var sim: Node3D = null
var crowd: Node3D = null
var people: Node3D = null
var lod_mi: MeshInstance3D = null
var lod_alpha := 1.0
var keep_bins := {}
var cut_record: Dictionary = {}
var auto := DisplayServer.get_name() != "headless"
var with_sim := not OS.get_cmdline_user_args().has("--no-gihon-sim")
var with_crowd := DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--no-crowd")
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "keep_bins": 0, "lots": 0, "ll_lots": 0, "garden_lots": 0, "hero_stations": 0, "boats": 0, "forbidden_mint_zones": 0}

var _city: KratorMultikitCity = null
var _gm_mats: RefCounted = null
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
	var os_sp: Array = fr.get("origin_sphere", [-224045.0, -55291.8])
	var pin_sp: Array = fr.get("pin_sphere", [-224226.1, -54926.1])
	var ctr: Array = fr.get("centre", [0.0, 700.0])
	var rot := float(fr.get("rot_rad", 0.1745329252))
	datum_m = float(fr.get("datum_m", cut_meta.get("datum_m", -780.48)))

	origin_sc = region.call("sphere_to_scene", float(os_sp[0]), float(os_sp[1]))
	pin_sc = region.call("sphere_to_scene", float(pin_sp[0]), float(pin_sp[1]))
	centre_xz = Vector2(float(ctr[0]), float(ctr[1]))
	xf = Transform3D(Basis(Vector3.UP, rot), Vector3(origin_sc.x, 0.0, origin_sc.y))
	centre_local = Vector3(centre_xz.x, datum_m + 45.0, centre_xz.y)

	var base_lots: Array = laid.get("lots", []) as Array
	var ll_lots: Array = laid.get("ll_lots", []) as Array
	var all_lots := base_lots.duplicate()
	all_lots.append_array(ll_lots)
	laid["all_lots"] = all_lots
	stats["lots"] = base_lots.size()
	stats["ll_lots"] = ll_lots.size()
	stats["garden_lots"] = (laid.get("garden_lots", []) as Array).size()

	# 4 Lake Qiblai routes strictly clearing the harbour mole (x in [-330..+65], z in [-290..-260] and x in [-330..-295], z in [-290..0])
	# and lighthouse (50, -274).
	boat_routes = [
		{"hull_id": "xanadu_cargo_ferry", "speed": 2.4, "start": 0.0, "deck_size": Vector3(3.2, 0.28, 8.6), "deck_y": 0.45,
			"pts": [Vector3(-240.0, datum_m, -140.0), Vector3(-80.0, datum_m, -85.0), Vector3(120.0, datum_m, -100.0), Vector3(150.0, datum_m, -195.0), Vector3(-60.0, datum_m, -205.0)]},
		{"hull_id": "xanadu_cargo_ferry", "speed": 2.1, "start": 0.35, "deck_size": Vector3(3.2, 0.28, 8.6), "deck_y": 0.45,
			"pts": [Vector3(-390.0, datum_m, -350.0), Vector3(-90.0, datum_m, -340.0), Vector3(180.0, datum_m, -320.0), Vector3(260.0, datum_m, -450.0), Vector3(-140.0, datum_m, -470.0)]},
		{"hull_id": "xanadu_fishing_boat", "speed": 3.0, "start": 0.55, "deck_size": Vector3(2.2, 0.22, 6.2), "deck_y": 0.38,
			"pts": [Vector3(125.0, datum_m, -240.0), Vector3(140.0, datum_m, -340.0), Vector3(310.0, datum_m, -360.0), Vector3(260.0, datum_m, -180.0)]},
		{"hull_id": "xanadu_longtail_ferry_sweep", "speed": 2.8, "start": 0.78, "deck_size": Vector3(2.4, 0.24, 7.6), "deck_y": 0.40,
			"pts": [Vector3(-490.0, datum_m, -220.0), Vector3(-380.0, datum_m, -180.0), Vector3(-370.0, datum_m, -330.0), Vector3(-520.0, datum_m, -390.0)]},
	]

	for r_v: Variant in table:
		var r: Dictionary = r_v
		if str(r.get("id", "")) == TABLE_ID:
			mount_r = maxf(mount_r, float(r.get("mount_r", mount_r)))
			drop_r = maxf(drop_r, float(r.get("drop_r", drop_r)))
			break

	cut_record = _build_cut_record(rot)
	XaGihonTown.warm_materials()
	return true


func _build_cut_record(rot: float) -> Dictionary:
	if not FileAccess.file_exists(CUT_BIN_PATH):
		return {}
	var gh_ck := ""
	if KBuildCache.enabled():
		gh_ck = KBuildCache.key(["xa_gihon_cut_v1", origin_sc, rot, datum_m, OS.get_cmdline_user_args().has("--no-gihon-forbidden-mint"), KBuildCache.file_hash(CUT_BIN_PATH), KBuildCache.file_hash(CUT_META_PATH), KBuildCache.file_hash("res://xanadu/xa_gihon_mount.gd")], ["res://krator/kbuild_cache.gd"])
		var cr := KBuildCache.load_entry("xa_gihon_cut", gh_ck)
		if cr != null and cr.has_meta("d") and cr.get_meta("d") is Dictionary:
			return cr.get_meta("d")
	var gn := int(cut_meta.get("nx", 601))
	var gcell := float(cut_meta.get("step", 4.0))
	var ghalf := float(cut_meta.get("half", 1200.0))
	var c0 := float(cut_meta.get("c0", 0.0))
	var c1 := float(cut_meta.get("c1", 600.0))
	var level := float(cut_meta.get("datum_m", datum_m))
	var raw := FileAccess.get_file_as_bytes(CUT_BIN_PATH)
	if raw.size() < gn * gn * 2:
		return {}
	var grid := PackedFloat32Array()
	grid.resize(gn * gn)
	for idx in range(gn * gn):
		var q := raw.decode_s16(idx * 2)
		grid[idx] = 0.0 if q == -32768 else float(q) * 0.1

	# Excavate Gihon Inner Forbidden City -3.4 m Slate Moat & -4.2 m Gold Bullion Vault around (401, 1146) without altering mask
	if not OS.get_cmdline_user_args().has("--no-gihon-forbidden-mint"):
		var x0_g := c0 - ghalf
		var z0_g := c1 - ghalf
		var mx0 := clampi(int(floor((338.0 - x0_g) / gcell)), 0, gn - 1)
		var mx1 := clampi(int(ceil((464.0 - x0_g) / gcell)), 0, gn - 1)
		var mz0 := clampi(int(floor((1092.0 - z0_g) / gcell)), 0, gn - 1)
		var mz1 := clampi(int(ceil((1203.0 - z0_g) / gcell)), 0, gn - 1)
		for iz_m in range(mz0, mz1 + 1):
			var pz_m := z0_g + float(iz_m) * gcell
			var row_m := iz_m * gn
			for ix_m in range(mx0, mx1 + 1):
				var px_m := x0_g + float(ix_m) * gcell
				var dx_m := px_m - FORBIDDEN_MINT_LOCAL.x
				var dz_m := pz_m - FORBIDDEN_MINT_LOCAL.z
				var in_drawbridge := absf(dx_m) <= 7.6 and (dz_m < -36.0 or dz_m > 36.0)
				var in_moat := not in_drawbridge and ((absf(dx_m) >= 47.5 and absf(dx_m) <= 60.5 and dz_m >= -51.5 and dz_m <= 54.5) or (absf(dx_m) <= 60.5 and ((dz_m >= -51.5 and dz_m <= -37.5) or (dz_m >= 41.5 and dz_m <= 54.5))))
				var in_vault := dx_m >= -48.5 and dx_m <= -17.5 and dz_m >= -27.0 and dz_m <= 25.0
				if in_vault:
					grid[row_m + ix_m] = minf(grid[row_m + ix_m], 47.10)
				elif in_moat:
					grid[row_m + ix_m] = minf(grid[row_m + ix_m], 48.00)
				else:
					grid[row_m + ix_m] = minf(grid[row_m + ix_m], 51.85)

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
			# Full weight across 1,060 m Chiang Mai walls + harbour quays/mole/dredged basin + south extramural suburb:
			# lx in [-620, +620], lz in [-340, +1540]; feathered cleanly to grid edges (lz=1780).
			var dx := maxf(0.0, absf(lx) - 620.0)
			var dz := maxf(0.0, maxf(-340.0 - lz, lz - 1540.0))
			var d_box := sqrt(dx * dx + dz * dz)
			var w := 1.0 - smoothstep(0.0, 240.0, d_box)
			var edge := 1.0 - smoothstep(ghalf - 120.0, ghalf - 20.0, maxf(absf(xg), absf(zg)))
			mask[j * mn + i] = w * edge

	var bx := Rect2(origin_sc, Vector2.ZERO)
	for sx: float in [-ghalf, ghalf]:
		for sz: float in [-ghalf, ghalf]:
			var p3 := xf * Vector3(c0 + sx, 0.0, c1 + sz)
			bx = bx.expand(Vector2(p3.x, p3.z))

	var rec_out := {
		"key": "gihon",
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
	if gh_ck != "":
		var sr := Resource.new()
		sr.set_meta("d", rec_out)
		KBuildCache.save_entry("xa_gihon_cut", gh_ck, sr)
	return rec_out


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
	for arr_key: String in ["lots", "ll_lots", "garden_lots"]:
		for L_v: Variant in (laid.get(arr_key, []) as Array):
			var L: Dictionary = L_v
			var lx := float(L["x"])
			var lz := float(L["z"])
			var ry := float(L.get("ry", 0.0))
			var ca := cos(ry)
			var sa := sin(ry)
			var pad := 1.0 if arr_key == "garden_lots" else LOT_PAD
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
	if not OS.get_cmdline_user_args().has("--no-gihon-forbidden-mint"):
		var fmx := 335.0
		while fmx <= 467.01:
			var fmz := 1087.0
			while fmz <= 1206.01:
				_stamp_scene(_town_to_scene2(fmx, fmz))
				fmz += KEEP_BIN * 0.5
			fmx += KEEP_BIN * 0.5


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
			t[2] = maxf(float(t[2]), 780.0)
			t[3] = maxf(float(t[3]), 1500.0)
			found = true
			break
	if not found:
		trs.append([gc2.x, gc2.y, 780.0, 1500.0])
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
		l_ck = KBuildCache.key(["xa_gihon_lod_v1", KBuildCache.file_hash(LOD_PATH)], ["res://krator/kbuild_cache.gd"])
		var lr := KBuildCache.load_entry("xa_gihon_lod", l_ck)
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
			KBuildCache.save_entry("xa_gihon_lod", l_ck, ls)
	var mat := StandardMaterial3D.new()
	mat.resource_name = "gihon_lod_vcol"
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = false
	mat.roughness = 0.86
	mat.metallic = 0.03
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	lod_mi = MeshInstance3D.new()
	lod_mi.name = "LOD_gihon"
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
		forbidden_mint = null
		town = null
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
		_task = KWorkers.track(WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "gihon kit pack"), "gihon kit pack")
		return
	if d < mount_r:
		_job = _new_build_job()
		_task = KWorkers.track(WorkerThreadPool.add_task(_build_worker.bind(_job), false, "gihon city"), "gihon city")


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
		var T0 := XaGihonTown.new()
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
	nd.name = "GihonCity"
	nd.transform = xf
	return {"node": nd, "t0": Time.get_ticks_msec()}


func _warm_worker(J: Dictionary) -> void:
	var T0 := XaGihonTown.new()
	if not T0.load_data():
		return
	J["city"] = T0.new_city()


func _build_worker(J: Dictionary) -> void:
	var T := XaGihonTown.new()
	if not T.load_data():
		return
	if _city == null:
		_city = T.new_city()
	T.build(J["node"] as Node3D, _city, Callable(self, "height_in_town_frame"))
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
		push_warning("xa_gihon_mount: Gihon did not build")
		_job = {}
		return
	var J := _job
	_job = {}
	node = J["node"] as Node3D
	town = J["town"] as RefCounted
	# Attach hero stations (6 Mint + wharf crane), 8-Zone Inner Forbidden City & Mint, and floating-origin-safe harbour boats on main thread.
	stats["hero_stations"] = XaGihonTown.add_hero_stations(node, laid, datum_m)
	if not OS.get_cmdline_user_args().has("--no-gihon-forbidden-mint"):
		forbidden_mint = GihonForbiddenMintOpen.new()
		forbidden_mint.name = "GihonForbiddenMint"
		var fm_pos := Vector3(FORBIDDEN_MINT_LOCAL.x, datum_m + FORBIDDEN_MINT_LOCAL.y, FORBIDDEN_MINT_LOCAL.z)
		forbidden_mint.position = fm_pos
		node.add_child(forbidden_mint)
		var fm_st: Dictionary = forbidden_mint.call("build_all", _gm_mats, Callable(self, "height_in_town_frame"), fm_pos)
		_gm_mats = forbidden_mint.get("mats")
		stats["forbidden_mint_zones"] = int(fm_st.get("zones", 0))
	var fleet := LocalBoatFleet.new()
	fleet.name = "GihonHarbourFleet"
	fleet.water_y = datum_m
	node.add_child(fleet)
	for br_v: Variant in boat_routes:
		var br: Dictionary = br_v
		fleet.add_boat(str(br["hull_id"]), float(br["speed"]), br["pts"] as Array, float(br["start"]),
			br["deck_size"] as Vector3, float(br["deck_y"]))
	stats["boats"] = boat_routes.size()
	holder.add_child(node)
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(J["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	print("xa_gihon_mount: Gihon mounted at (%.1f, %.1f) lake %.2f m in %d ms (%d lots + %d ll + %d garden tiles, %d hero stations, %d boats)" % [
		origin_sc.x, origin_sc.y, datum_m, int(stats["build_ms"]), int(stats["lots"]), int(stats["ll_lots"]), int(stats["garden_lots"]), int(stats["hero_stations"]), int(stats["boats"])])
	if with_sim:
		if people == null:
			_start_sim()
		else:
			_sim_awake(true)


func _start_sim() -> void:
	people = Node3D.new()
	people.name = "GihonPeople"
	people.transform = xf
	holder.add_child(people)
	var cr: Node3D = null
	if with_crowd and KratorSimCrowd.has_character_pieces():
		cr = KratorSimCrowd.new()
		cr.name = "GihonSimCrowd"
		cr.set("mode", "gihon")
		cr.set("ground_fn", Callable(self, "height_in_town_frame"))
		cr.set("cloth_hero_dist", 0.0)
	_sim_new = PlacedGihonSim.new()
	_sim_new.name = "GihonSim"
	_sim_new.set("budget_ms", PlacedGihonSim.TICK_MS)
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
	var a: Array = PlacedGihonSim.adapt(laid, Callable(self, "height_in_town_frame"))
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
		if forbidden_mint != null and is_instance_valid(forbidden_mint):
			forbidden_mint.set("sim_ref", sim)
			forbidden_mint.set("open_host", _find_open_host())
		_tell_floors())
	_job = {"sim": true, "t0": Time.get_ticks_msec()}
	_task = KWorkers.track(WorkerThreadPool.add_task(_sim_worker.bind(_sim_new, on_worker), false, "gihon city people"), "gihon city people")
	if cr != null:
		_dress = KWorkers.track(WorkerThreadPool.add_task(KratorSimCrowd.prewarm.bind(_sim_new.call("pool_specs")), false, "gihon city clothes"), "gihon city clothes")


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


func _find_open_host() -> Node:
	if holder == null:
		return null
	var h := holder.get_parent()
	while h != null and not ("sky" in h and h.get("sky") != null):
		h = h.get_parent()
	return h


func contains_underground(world_p: Vector3) -> bool:
	if forbidden_mint != null and is_instance_valid(forbidden_mint):
		return bool(forbidden_mint.call("contains_underground", world_p))
	return false


func _tell_floors() -> void:
	if sim == null or node == null:
		return
	var out := {}
	for b: Node in node.find_children("*", "CollisionObject3D", true, false):
		if not FLOORS.has(str(b.name)) and not (b.get_parent() != null and str(b.get_parent().name) == "GihonForbiddenMintBodies"):
			out[(b as CollisionObject3D).get_rid()] = true
	sim.set("not_floor", out)


func _sim_awake(on: bool) -> void:
	if people == null:
		return
	if on:
		if forbidden_mint != null and is_instance_valid(forbidden_mint) and sim != null:
			forbidden_mint.set("sim_ref", sim)
			forbidden_mint.set("open_host", _find_open_host())
		_tell_floors()
	people.visible = on
	people.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


func tick(dt: float, day: float, hour: float, cam: Vector3) -> void:
	if forbidden_mint != null and is_instance_valid(forbidden_mint):
		forbidden_mint.call("update_lights", cam)
	if _dress >= 0 and KWorkers.pump(_dress):
		KWorkers.join(_dress)
		_dress = -1
	if _dress < 0 and _task < 0 and node != null and _sim_steps.size() == 1:
		_run_sim_steps(1)
	if sim == null or node == null or not is_instance_valid(sim) or not people.visible:
		return
	sim.call("tick_frame", dt, day, hour, people.global_transform.affine_inverse() * cam)
