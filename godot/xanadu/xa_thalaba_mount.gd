extends RefCounted
## Thalaba (`shvo49k0y2`, `xan.thalaba`, spring-line market town & Rare Devisers' expedition head)
## mounted in the Xanadu Sphere open world (`res://xanadu_open.tscn --drawn`), following `xa_pher_mount.gd`:
##   - Placed at Thalaba's north-aligned upland bench origin (`xf`) under `SceneAnchor` so floating-origin
##     rebases carry the entire town, 4-kit buildings (`xanadu`, `xanadu-atitlan`, `thalaba`, `dalab`),
##     colliders, plinths, roads, Sipringz waterworks, Baoli Tank, Leat & Threshing Floors rigidly;
##   - Stamps all building footprints, street carriageways, the Central Market Square lawn, the Dalab Mission
##     courtyard, the 7 Springs, the Baoli Tank, the Leat, and the 3 Threshing Floors into `flora.trail_bins`
##     (`keep_plants`) so open-world trees/bushes/sward stay off plazas, waterworks, and streets;
##   - Warms kit GLBs ahead (`WARM_K * mount_r`), builds `ThalabaTown` on a `WorkerThreadPool` task within
##     `mount_r` (`6,000 m`), and drops cleanly past `drop_r` (`10,667 m`).

const KWorkers := preload("res://krator/kworkers.gd")
const KBuildCache := preload("res://krator/kbuild_cache.gd")
const XaThalabaTown := preload("res://xanadu/xa_thalaba_town.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")
const DalabBioHubOpen := preload("res://thalaba_dalab/td_open_mount.gd")
const PlacedThalabaSim := preload("res://xanadu/xa_placed_thalaba_sim.gd")

const LAID_PATH := "res://data/thalaba/town-laid.json"
const GROUND_BIN_PATH := "res://data/thalaba/town-ground.bin"
const TABLE_ID := "shvo49k0y2"
const KEEP_BIN := 4.0
const LOT_PAD := 2.8
const WAY_PAD := 1.1
const WARM_K := 2.2
const BIOHUB_LOCAL := Vector3(412.0, 9.0, 96.0)
const SIM_ON_WORKER := ["climate", "nav", "lots", "gathering", "people_open", "depots", "containers_open",
	"containers", "keeps", "people", "posts", "seats", "stocks", "accounts", "ledger", "clock", "supply", "warm"]
const FLOORS := ["PlinthColliders", "WaterworksColliders", "DalabBioHubBodies"]

var region: RefCounted = null
var holder: Node3D = null
var laid: Dictionary = {}
var origin_sc := Vector2.ZERO
var xf := Transform3D.IDENTITY
var centre_local := Vector3(12.0, -65.0, 50.0)
var mount_r := 6000.0
var drop_r := 10667.0
var warm_r := 0.0         # the pack's warm distance when the open world narrows mount_r (xanadu_open.gd _narrow_detail_radii)

var town: RefCounted = null
var node: Node3D = null
var biohub: Node3D = null
var sim: Node3D = null
var crowd: Node3D = null
var people: Node3D = null
var keep_bins := {}
var cut_record: Dictionary = {}
var auto := DisplayServer.get_name() != "headless"
var with_sim := not OS.get_cmdline_user_args().has("--no-thalaba-sim")
var with_crowd := DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--no-crowd")
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "keep_bins": 0, "biohub_zones": 0}

var _city: KratorMultikitCity = null
var _td_mats: RefCounted = null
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
	if region == null or holder == null or not FileAccess.file_exists(LAID_PATH):
		return false
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(LAID_PATH))
	if not (doc is Dictionary):
		return false
	laid = doc as Dictionary
	var fr: Dictionary = laid.get("frame", {})
	var os_sp: Array = fr.get("origin_sphere", [-238352.5, -73730.1])
	origin_sc = region.call("sphere_to_scene", float(os_sp[0]), float(os_sp[1]))
	var rot := float(fr.get("rot_rad", 0.0))
	var datum_m := float(fr.get("datum_m", -65.0))
	centre_local = Vector3(12.0, datum_m, 50.0)
	xf = Transform3D(Basis(Vector3.UP, rot), Vector3(origin_sc.x, 0.0, origin_sc.y))

	for r_v: Variant in table:
		var r: Dictionary = r_v
		if str(r.get("id", "")) == TABLE_ID:
			mount_r = float(r.get("mount_r", mount_r))
			drop_r = float(r.get("drop_r", drop_r))
			break

	cut_record = _build_cut_record(rot, datum_m)
	XaThalabaTown.warm_materials()
	return true


func _build_cut_record(rot: float, datum_m: float) -> Dictionary:
	var th_ck := ""
	if KBuildCache.enabled():
		th_ck = KBuildCache.key(["xa_thalaba_cut_v1", origin_sc, rot, datum_m, KBuildCache.file_hash(LAID_PATH), KBuildCache.file_hash("res://xanadu/xa_thalaba_mount.gd")], ["res://krator/kbuild_cache.gd"])
		var cr := KBuildCache.load_entry("xa_thalaba_cut", th_ck)
		if cr != null and cr.has_meta("d") and cr.get_meta("d") is Dictionary:
			return cr.get_meta("d")
	var gn := 601
	var gcell := 4.0
	var ghalf := 1200.0
	var x0 := -1200.0
	var z0 := -1400.0
	var cut_lots: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if XaThalabaTown.is_biohub_overlap_lot(L):
			continue
		if bool(L.get("water", false)) or bool(L.get("bridge", false)) or bool(L.get("garden", false)) or bool(L.get("gate", false)) or bool(L.get("walk_through", false)):
			continue
		if not XaRooms.walkable(str(L.get("key", "")), int(L.get("v", 0))):
			continue
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ly := float(L.get("y", 0.0))
		var ry := float(L.get("ry", 0.0))
		var ca := cos(ry)
		var sa := sin(ry)
		var hw := maxf(1.8, float(L.get("w", 8.0)) * 0.5 - 0.45)
		var hd := maxf(1.8, float(L.get("d", 8.0)) * 0.5 - 0.45)
		var need := false
		for su: float in [-1.0, 0.0, 1.0]:
			for sv: float in [-1.0, 0.0, 1.0]:
				var px := lx + su * hw * ca + sv * hd * sa
				var pz := lz - su * hw * sa + sv * hd * ca
				var sc := xf * Vector3(px, 0.0, pz)
				if float(region.call("height_at", sc.x, sc.z)) - datum_m > ly - 0.05:
					need = true
					break
			if need:
				break
		if need:
			cut_lots.append([lx, lz, ly, ca, sa, hw, hd])
	# Always grade Thalaba's East Bench pad ([362..465] x [52..138], centre (412, 96)) cleanly at rel_y = 8.85 m
	# (and 4.40 m beneath the -3.6 m sunken Seed Vault & Specimen Wing) so open-world terrain never pokes into the 8-Zone Bio-Hub!
	cut_lots.append([412.0, 96.0, 9.0, 1.0, 0.0, 54.0, 44.0])

	var cut_cell := 20.0
	var mn := int(round(2.0 * ghalf / cut_cell)) + 1
	var mask := PackedFloat32Array()
	mask.resize(mn * mn)
	var active_m := PackedByteArray()
	active_m.resize(mn * mn)
	for j in range(mn):
		var zg := -ghalf + float(j) * cut_cell
		var lz := zg - 200.0
		for i in range(mn):
			var lx := -ghalf + float(i) * cut_cell
			var best_d := INF
			for cl_v: Variant in cut_lots:
				var cl: Array = cl_v
				var d := Vector2(lx - float(cl[0]), lz - float(cl[1])).length() - (float(cl[5]) + float(cl[6]))
				if d < best_d:
					best_d = d
			if best_d < 44.0:
				var edge := 1.0 - smoothstep(ghalf - 120.0, ghalf - 24.0, maxf(absf(lx), absf(zg)))
				var w := (1.0 - smoothstep(14.0, 44.0, maxf(0.0, best_d))) * edge
				mask[j * mn + i] = w
				if w > 0.0005:
					active_m[j * mn + i] = 1

	var grid := PackedFloat32Array()
	grid.resize(gn * gn)
	for iz in range(gn):
		var lz := z0 + float(iz) * gcell
		var mj := clampi(int(floor(((lz + 200.0) + ghalf) / cut_cell)), 0, mn - 2)
		var row_off := iz * gn
		for ix in range(gn):
			var lx := x0 + float(ix) * gcell
			var mi := clampi(int(floor((lx + ghalf) / cut_cell)), 0, mn - 2)
			if active_m[mj * mn + mi] == 0 and active_m[mj * mn + mi + 1] == 0 and active_m[(mj + 1) * mn + mi] == 0 and active_m[(mj + 1) * mn + mi + 1] == 0:
				continue
			var sc := xf * Vector3(lx, 0.0, lz)
			grid[row_off + ix] = float(region.call("height_at", sc.x, sc.z)) - datum_m

	for cl_v: Variant in cut_lots:
		var cl: Array = cl_v
		var lx := float(cl[0]); var lz := float(cl[1]); var ly := float(cl[2])
		var ca := float(cl[3]); var sa := float(cl[4]); var hw := float(cl[5]); var hd := float(cl[6])
		var rad := hw + hd
		var ix0 := clampi(int(floor((lx - rad - x0) / gcell)), 0, gn - 1)
		var ix1 := clampi(int(ceil((lx + rad - x0) / gcell)), 0, gn - 1)
		var iz0 := clampi(int(floor((lz - rad - z0) / gcell)), 0, gn - 1)
		var iz1 := clampi(int(ceil((lz + rad - z0) / gcell)), 0, gn - 1)
		for iz in range(iz0, iz1 + 1):
			var dz := (z0 + float(iz) * gcell) - lz
			var row_off := iz * gn
			for ix in range(ix0, ix1 + 1):
				var dx := (x0 + float(ix) * gcell) - lx
				var u := dx * ca - dz * sa
				var v := dx * sa + dz * ca
				if absf(u) <= hw and absf(v) <= hd:
					grid[row_off + ix] = minf(grid[row_off + ix], ly - 0.25)

	# Smoothly grade East Bench Bio-Hub pad at rel_y = 8.88 m (flush beneath y = +9.00 m slabs) & excavate -3.6 m vaults to 4.40 m
	var bx0 := clampi(int(floor((358.0 - x0) / gcell)), 0, gn - 1)
	var bx1 := clampi(int(ceil((468.0 - x0) / gcell)), 0, gn - 1)
	var bz0 := clampi(int(floor((50.0 - z0) / gcell)), 0, gn - 1)
	var bz1 := clampi(int(ceil((142.0 - z0) / gcell)), 0, gn - 1)
	for iz_b in range(bz0, bz1 + 1):
		var pz_b := z0 + float(iz_b) * gcell
		var row_b := iz_b * gn
		for ix_b in range(bx0, bx1 + 1):
			var px_b := x0 + float(ix_b) * gcell
			# Subterranean Seed Vault ([431..464] x [54..88]) & Specimen Wing ([376..444] x [106..134])
			var in_seed := px_b >= 431.0 and px_b <= 464.0 and pz_b >= 54.0 and pz_b <= 88.0
			var in_spec := px_b >= 376.0 and px_b <= 444.0 and pz_b >= 106.0 and pz_b <= 134.0
			if in_seed or in_spec:
				grid[row_b + ix_b] = 4.40
			elif px_b >= 363.0 and px_b <= 465.0 and pz_b >= 54.0 and pz_b <= 138.0:
				grid[row_b + ix_b] = 8.88

	var bx := Rect2(origin_sc, Vector2.ZERO)
	for sx: float in [-ghalf, ghalf]:
		for sz: float in [-1400.0, 1000.0]:
			var p3 := xf * Vector3(sx, 0.0, sz)
			bx = bx.expand(Vector2(p3.x, p3.z))

	var rec_out := {
		"key": "thalaba",
		"pin": origin_sc,
		"rot": rot + PI,
		"c0": 0.0,
		"c1": -200.0,
		"level": datum_m,
		"grid": grid,
		"gn": gn,
		"gcell": gcell,
		"ghalf": ghalf,
		"mn": mn,
		"mask": mask,
		"box": bx,
	}
	if th_ck != "":
		var sr := Resource.new()
		sr.set_meta("d", rec_out)
		KBuildCache.save_entry("xa_thalaba_cut", th_ck, sr)
	return rec_out


func _stamp_scene(p: Vector2) -> void:
	keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.y / KEEP_BIN))] = true


func _town_to_scene2(x: float, z: float) -> Vector2:
	var s := xf * Vector3(x, 0.0, z)
	return Vector2(s.x, s.z)


func _stamp_disc_town(cx: float, cz: float, r: float) -> void:
	var dx := -r
	while dx <= r + 0.01:
		var dz := -r
		while dz <= r + 0.01:
			if dx * dx + dz * dz <= r * r + 0.5:
				_stamp_scene(_town_to_scene2(cx + dx, cz + dz))
			dz += KEEP_BIN * 0.5
		dx += KEEP_BIN * 0.5


func _bin_keep() -> void:
	if laid.is_empty():
		return
	# 1. Lots + terrace/stair aprons
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		var lx := float(L["x"])
		var lz := float(L["z"])
		var ry := float(L.get("ry", 0.0))
		var ca := cos(ry)
		var sa := sin(ry)
		var w := float(L.get("w", 10.0)) + 2.0 * LOT_PAD
		var d := float(L.get("d", 10.0)) + 2.0 * LOT_PAD
		var u := -w * 0.5
		while u <= w * 0.5 + 0.01:
			var v := -d * 0.5
			while v <= d * 0.5 + 0.01:
				_stamp_scene(_town_to_scene2(lx + u * ca + v * sa, lz - u * sa + v * ca))
				v += KEEP_BIN * 0.5
			u += KEEP_BIN * 0.5
	# 2. Street & alley carriageways
	for w_v: Variant in (laid.get("ways", []) as Array):
		var w: Dictionary = w_v
		var half := float(w.get("w", 5.0)) * 0.5 + WAY_PAD
		var pts: Array = w.get("pts", [])
		for k in range(1, pts.size()):
			var a0: Array = pts[k - 1]
			var b0: Array = pts[k]
			var a := Vector2(float(a0[0]), float(a0[1]))
			var b := Vector2(float(b0[0]), float(b0[1]))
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
	# 3. Central Market Square oval
	var sqs: Dictionary = laid.get("squares", {})
	var msq: Dictionary = sqs.get("market", {})
	if not msq.is_empty():
		var cx := float(msq["cx"])
		var cz := float(msq["cz"])
		var rx := float(msq["rx"])
		var rz := float(msq["rz"])
		var dx := -rx
		while dx <= rx + 0.01:
			var dz := -rz
			while dz <= rz + 0.01:
				if (dx * dx) / maxf(1.0, rx * rx) + (dz * dz) / maxf(1.0, rz * rz) <= 1.04:
					_stamp_scene(_town_to_scene2(cx + dx, cz + dz))
				dz += KEEP_BIN * 0.5
			dx += KEEP_BIN * 0.5
	# 4. Sipringz Springs, Stepped Stone Baoli Tank, Leat & 3 Threshing Floors
	var ww: Dictionary = laid.get("waterworks", {})
	for sp_v: Variant in (ww.get("springs", []) as Array):
		var sp: Dictionary = sp_v
		_stamp_disc_town(float(sp["x"]), float(sp["z"]), float(sp.get("r", 3.4)) + 3.5)
	var baoli: Dictionary = ww.get("baoli", {})
	if not baoli.is_empty():
		var bx := float(baoli["cx"])
		var bz := float(baoli["cz"])
		var bw := float(baoli.get("w", 22.0)) * 0.5 + 4.0
		var bd := float(baoli.get("d", 18.0)) * 0.5 + 7.5
		var ux := -bw
		while ux <= bw + 0.01:
			var uz := -bd
			while uz <= bd + 0.01:
				_stamp_scene(_town_to_scene2(bx + ux, bz + uz))
				uz += KEEP_BIN * 0.5
			ux += KEEP_BIN * 0.5
	var leat: Array = ww.get("leat", [])
	for k2 in range(1, leat.size()):
		var p0: Array = leat[k2 - 1]
		var p1: Array = leat[k2]
		var la := Vector2(float(p0[0]), float(p0[2]))
		var lb := Vector2(float(p1[0]), float(p1[2]))
		var m2 := maxi(1, int(ceil(la.distance_to(lb) / (KEEP_BIN * 0.5))))
		for q2 in range(m2 + 1):
			var lc := la.lerp(lb, float(q2) / float(m2))
			_stamp_disc_town(lc.x, lc.y, 2.8)
	for tf_v: Variant in (ww.get("threshing_floors", []) as Array):
		var tf: Dictionary = tf_v
		_stamp_disc_town(float(tf["x"]), float(tf["z"]), float(tf.get("r", 9.2)) + 2.5)
	# 5. East Bench 8-Zone Dalab Trade Mission & Bio-Hub ([358..468] x [50..142])
	var hx := 358.0
	while hx <= 468.01:
		var hz := 50.0
		while hz <= 142.01:
			_stamp_scene(_town_to_scene2(hx, hz))
			hz += KEEP_BIN * 0.5
		hx += KEEP_BIN * 0.5


func keep_plants(flora: Object) -> void:
	if flora == null or laid.is_empty():
		return
	if keep_bins.is_empty():
		_bin_keep()
	stats["keep_bins"] = keep_bins.size()
	var tb: Dictionary = flora.get("trail_bins")
	tb.merge(keep_bins)


func height_in_town_frame(x: float, z: float) -> float:
	var s := xf * Vector3(x, 0.0, z)
	return float(region.call("height_at", s.x, s.z))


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


func contains_underground(world_p: Vector3) -> bool:
	if biohub != null and is_instance_valid(biohub):
		return bool(biohub.call("contains_underground", world_p))
	return false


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
		biohub = null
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
		_task = KWorkers.track(WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "thalaba kit pack"), "thalaba kit pack")
		return
	if d < mount_r:
		_job = _new_build_job()
		_task = KWorkers.track(WorkerThreadPool.add_task(_build_worker.bind(_job), false, "thalaba town"), "thalaba town")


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
		var T0 := XaThalabaTown.new()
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
	nd.name = "ThalabaTown"
	nd.transform = xf
	return {"node": nd, "t0": Time.get_ticks_msec()}


func _warm_worker(J: Dictionary) -> void:
	var T0 := XaThalabaTown.new()
	if not T0.load_data():
		return
	J["city"] = T0.new_city()


func _build_worker(J: Dictionary) -> void:
	var T := XaThalabaTown.new()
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
		push_warning("xa_thalaba_mount: Thalaba town did not build (check res://data/thalaba/town-laid.json & kits)")
		_job = {}
		return
	var J := _job
	_job = {}
	node = J["node"] as Node3D
	town = J["town"] as RefCounted
	XaThalabaTown.add_lamp_lights(node, laid, Callable(self, "height_in_town_frame"), 24)
	var datum_m := float((laid.get("frame", {}) as Dictionary).get("datum_m", -65.0))
	biohub = DalabBioHubOpen.new()
	biohub.name = "DalabBioHub"
	var hub_pos := Vector3(BIOHUB_LOCAL.x, datum_m + BIOHUB_LOCAL.y, BIOHUB_LOCAL.z)
	biohub.position = hub_pos
	node.add_child(biohub)
	var bh_st: Dictionary = biohub.call("build_all", _td_mats, Callable(self, "height_in_town_frame"), hub_pos)
	_td_mats = biohub.get("mats")
	stats["biohub_zones"] = int(bh_st.get("zones", 0))
	holder.add_child(node)
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(J["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	if with_sim:
		if people == null:
			_start_sim()
		else:
			_sim_awake(true)


func _find_open_host() -> Node:
	if holder == null:
		return null
	var h := holder.get_parent()
	while h != null and not ("sky" in h and h.get("sky") != null):
		h = h.get_parent()
	return h


func _start_sim() -> void:
	people = Node3D.new()
	people.name = "ThalabaPeople"
	people.transform = xf
	holder.add_child(people)
	var cr: Node3D = null
	if with_crowd and KratorSimCrowd.has_character_pieces():
		cr = KratorSimCrowd.new()
		cr.name = "ThalabaSimCrowd"
		cr.set("external_sim_driven", true)
		cr.set("ground_fn", Callable(self, "height_in_town_frame"))
		cr.set("cloth_hero_dist", 0.0)
	_sim_new = PlacedThalabaSim.new()
	_sim_new.name = "ThalabaSim"
	_sim_new.set("budget_ms", PlacedThalabaSim.TICK_MS)
	var day := 30.0
	var hour := 9.5
	var host := _find_open_host()
	if host != null:
		day = float((host.get("sky") as Object).get("day"))
		hour = float((host.get("sky") as Object).get("hour"))
		if host.has_method("open_nearest_town_trade") and _sim_new.has_signal("trade_requested"):
			var h_ref := host
			var s_ref := _sim_new
			_sim_new.connect("trade_requested", func(_pid: String) -> void: h_ref.call("open_nearest_town_trade", s_ref))
	var a: Array = PlacedThalabaSim.adapt(laid, Callable(self, "height_in_town_frame"))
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
		if biohub != null and is_instance_valid(biohub):
			biohub.set("sim_ref", sim)
			biohub.set("open_host", _find_open_host())
		_tell_floors())
	_job = {"sim": true, "t0": Time.get_ticks_msec()}
	_task = KWorkers.track(WorkerThreadPool.add_task(_sim_worker.bind(_sim_new, on_worker), false, "thalaba people"), "thalaba people")
	if cr != null:
		_dress = KWorkers.track(WorkerThreadPool.add_task(KratorSimCrowd.prewarm.bind(_sim_new.call("pool_specs")), false, "thalaba clothes"), "thalaba clothes")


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
	if biohub != null and is_instance_valid(biohub) and sim != null:
		biohub.set("sim_ref", sim)
		biohub.set("open_host", _find_open_host())


func _tell_floors() -> void:
	if sim == null or node == null:
		return
	var out := {}
	for b: Node in node.find_children("*", "CollisionObject3D", true, false):
		if not FLOORS.has(str(b.name)) and not (b.get_parent() != null and str(b.get_parent().name) == "DalabBioHubBodies"):
			out[(b as CollisionObject3D).get_rid()] = true
	sim.set("not_floor", out)


func _sim_awake(on: bool) -> void:
	if people == null:
		return
	if on:
		if biohub != null and is_instance_valid(biohub) and sim != null:
			biohub.set("sim_ref", sim)
			biohub.set("open_host", _find_open_host())
		_tell_floors()
	people.visible = on
	people.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


func tick(dt: float, day: float, hour: float, cam: Vector3) -> void:
	if biohub != null and is_instance_valid(biohub):
		biohub.call("update_lights", cam)
	if _dress >= 0 and KWorkers.pump(_dress):
		KWorkers.join(_dress)
		_dress = -1
	if _dress < 0 and _task < 0 and node != null and _sim_steps.size() == 1:
		_run_sim_steps(1)
	if sim == null or node == null or not is_instance_valid(sim) or people == null or not people.visible:
		return
	sim.call("tick_frame", dt, day, hour, people.global_transform.affine_inverse() * cam)
