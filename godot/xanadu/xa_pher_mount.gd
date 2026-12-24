extends RefCounted
## Phēr (`spher0north1`, seat of Province P7 Nōrth-Shor) mounted in the Xanadu Sphere open world
## (`res://xanadu_open.tscn --drawn`), following `xa_theodiga_mount.gd` and `xs_lake_towns_mount.gd`:
##   - Placed at Phēr's right-handed shore-aligned landing transform (`xf`) under `SceneAnchor`
##     so floating-origin rebases carry the entire town, colliders, plinths, roads, lamps & fleet rigidly;
##   - Stamps all building footprints (`LOT_PAD`), street carriageways (`WAY_PAD`), and the Lower & Upper
##     Main Square lawns into `flora.trail_bins` (`keep_plants`) so open-world trees/bushes/sward stay off
##     buildings, roads, market stalls, and axial citadel sightlines;
##   - Warms kit GLBs ahead (`WARM_K * mount_r`), builds `PherTown` on a `WorkerThreadPool` task within
##     `mount_r` (`6,000 m`), and drops cleanly past `drop_r` (`10,667 m`).

const KWorkers := preload("res://krator/kworkers.gd")
const XaPherTown := preload("res://xanadu/xa_pher_town.gd")
const XaRooms := preload("res://xanadu/xa_rooms.gd")

const LAID_PATH := "res://data/pher/town-laid.json"
const GROUND_BIN_PATH := "res://data/pher/town-ground.bin"
const TABLE_ID := "spher0north1"
const KEEP_BIN := 4.0
const LOT_PAD := 2.8
const WAY_PAD := 1.1
const WARM_K := 2.2

var region: RefCounted = null
var holder: Node3D = null
var laid: Dictionary = {}
var landing_sc := Vector2.ZERO
var xf := Transform3D.IDENTITY
var centre_local := Vector3(0.0, -490.0, -240.0)
var mount_r := 6000.0
var drop_r := 10667.0
var warm_r := 0.0         # the pack's warm distance when the open world narrows mount_r (xanadu_open.gd _narrow_detail_radii)

var town: RefCounted = null
var node: Node3D = null
var keep_bins := {}
var cut_record: Dictionary = {}
var auto := DisplayServer.get_name() != "headless"
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "keep_bins": 0}

var _city: KratorMultikitCity = null
var _task := -1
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
	XaPherTown.add_venues(laid)   # the systemic venues (xa_pher_town.gd VENUE_LOTS): keep-outs and terrain cut round them too
	var fr: Dictionary = laid.get("frame", {})
	var ls: Array = fr.get("landing_sphere", [-237317.0, -70863.4])
	landing_sc = region.call("sphere_to_scene", float(ls[0]), float(ls[1]))
	var rot := float(fr.get("rot_rad", -0.3840))
	xf = Transform3D(Basis(Vector3.UP, rot), Vector3(landing_sc.x, 0.0, landing_sc.y))

	for r_v: Variant in table:
		var r: Dictionary = r_v
		if str(r.get("id", "")) == TABLE_ID:
			mount_r = float(r.get("mount_r", mount_r))
			drop_r = float(r.get("drop_r", drop_r))
			break

	cut_record = _build_cut_record(rot)
	XaPherTown.warm_materials()
	return true


func _build_cut_record(rot: float) -> Dictionary:
	var gn := 601
	var gcell := 4.0
	var ghalf := 1200.0
	var x0 := -1200.0
	var z0 := -1400.0
	var level := -520.0
	var cut_lots: Array = []
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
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
				if float(region.call("height_at", sc.x, sc.z)) - level > ly - 0.05:
					need = true
					break
			if need:
				break
		if need:
			cut_lots.append([lx, lz, ly, ca, sa, hw, hd])
	if cut_lots.is_empty():
		return {}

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
			grid[row_off + ix] = float(region.call("height_at", sc.x, sc.z)) - level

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

	var bx := Rect2(landing_sc, Vector2.ZERO)
	for sx: float in [-ghalf, ghalf]:
		for sz: float in [-1400.0, 400.0]:
			var p3 := xf * Vector3(sx, 0.0, sz)
			bx = bx.expand(Vector2(p3.x, p3.z))

	return {
		"key": "pher",
		"pin": landing_sc,
		"rot": rot + PI,
		"c0": 0.0,
		"c1": -200.0,
		"level": level,
		"grid": grid,
		"gn": gn,
		"gcell": gcell,
		"ghalf": ghalf,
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
	if laid.is_empty():
		return
	# 1. Lots + terrace/stair aprons
	for L_v: Variant in (laid.get("lots", []) as Array):
		var L: Dictionary = L_v
		if bool(L.get("water", false)):
			continue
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
	# 3. Lower & Upper Main Square ovals (keeps wild forest trees out of the Fair Ground & Citadel plaza)
	var sqs: Dictionary = laid.get("squares", {})
	for sq_k: String in ["lower", "upper"]:
		var sq: Dictionary = sqs.get(sq_k, {})
		if sq.is_empty():
			continue
		var cx := float(sq["cx"])
		var cz := float(sq["cz"])
		var rx := float(sq["rx"])
		var rz := float(sq["rz"])
		var dx := -rx
		while dx <= rx + 0.01:
			var dz := -rz
			while dz <= rz + 0.01:
				if (dx * dx) / maxf(1.0, rx * rx) + (dz * dz) / maxf(1.0, rz * rz) <= 1.04:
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


func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree() or laid.is_empty():
		return
	if _task >= 0:
		if not KWorkers.pump(_task):
			return
		KWorkers.join(_task)
		_task = -1
		_finish()
	var d := distance_to(cam_global)
	if node != null and d > drop_r:
		node.queue_free()
		node = null
		town = null
		stats["dropped"] += 1
		return
	if not auto or node != null or _failed:
		return
	if _city == null and not _warm_failed and d < maxf(mount_r * WARM_K, warm_r):
		_job = {"warm": true, "t0": Time.get_ticks_msec()}
		_task = KWorkers.track(WorkerThreadPool.add_task(_warm_worker.bind(_job), false, "pher kit pack"), "pher kit pack")
		return
	if d < mount_r:
		_job = _new_build_job()
		_task = KWorkers.track(WorkerThreadPool.add_task(_build_worker.bind(_job), false, "pher town"), "pher town")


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
		var T0 := XaPherTown.new()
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
	nd.name = "PherTown"
	nd.transform = xf
	return {"node": nd, "t0": Time.get_ticks_msec()}


func _warm_worker(J: Dictionary) -> void:
	var T0 := XaPherTown.new()
	if not T0.load_data():
		return
	J["city"] = T0.new_city()


func _build_worker(J: Dictionary) -> void:
	var T := XaPherTown.new()
	if not T.load_data():
		return
	if _city == null:
		_city = T.new_city()
	T.build(J["node"] as Node3D, _city, Callable(self, "height_in_town_frame"))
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
		push_warning("xa_pher_mount: Pher town did not build (check res://data/pher/town-laid.json & kits)")
		_job = {}
		return
	node = _job["node"] as Node3D
	town = _job["town"] as RefCounted
	XaPherTown.add_lamp_lights(node, laid, Callable(self, "height_in_town_frame"), 28)
	holder.add_child(node)
	stats["mounted"] += 1
	stats["build_ms"] = Time.get_ticks_msec() - int(_job["t0"])
	stats["town"] = (town.get("stats") as Dictionary).duplicate()
	_job = {}
