extends "res://xanadu/xa_scene_base.gd"
## STRONGBOW ON THE OIDONG SCARP (the owner, 2026-12-10: "Place Strongbow"; the town table's sfgtxw10kr). The cliff arcology is
## built by its own scene's builder (strongbow/sb_arcology.gd, godot/CLAUDE.md rule 8), in place on the open world's ground: this
## node is the builder's host, under the scene's anchor, its frame turned so the builder's own frame fits the cliff here.
##   - The builder's frame: its foot terrace at y FOOT_Y (760), the cliff rising toward -z, the lip behind it at z -190 to -280.
##     Here the frame's origin is set on the cliff's foot, -z pointing into the face, and y shifted so FOOT_Y is the drawn foot.
##   - The lip: the builder took 640 m (strongbow.gd's own ground); the scarp here is the drawn one, so the host sets sb_lip_y,
##     the table's height behind the face in the builder's frame (its gallery, customs hall and stele stand on it).
##   - height_at: the open world's ground (region.height_at, the scene frame) read through this frame, so every lot, tree and
##     the customs fort sit on the drawn ground.
## Mounted on the main thread when the camera comes within the table's mount_r, dropped past drop_r (the builder makes nodes
## that want the tree: the cliff-lifts, the derelict line, the caravan's rigs). Its sim (strongbow/sb_sim.gd) and crowd are not
## run here: the town's people are the open world's sim layer's to bring (02-SETTLEMENTS.md).

const SbArcology := preload("res://strongbow/sb_arcology.gd")
const FOOT_Y := 760.0
const TABLE := "res://data/xanadu-sphere/towns.json"
const TABLE_ID := "sfgtxw10kr"

var region: RefCounted = null
var sb_lip_y: Variant = null          # read by sb_arcology.build (the lip's height in its frame)
var arcology: RefCounted = null
var foot := Vector2.ZERO              # the face's foot, scene frame
var into := Vector2.ZERO              # the way into the face (unit, scene frame)
var foot_h := 0.0
var lip_h := 0.0
var mount_r := 9000.0
var drop_r := 16000.0
var built := false
## driven by the camera (xanadu_open's _process); a headless run builds with build_now
var auto := DisplayServer.get_name() != "headless"
var report := {"mounted": 0, "dropped": 0, "build_ms": 0}


## set the frame: the foot (scene frame), the way into the face, the foot's and the lip's drawn heights
func place(rg: RefCounted, foot_xz: Vector2, into_dir: Vector2, foot_y: float, lip_y: float) -> void:
	region = rg
	foot = foot_xz
	into = into_dir.normalized()
	foot_h = foot_y
	lip_h = lip_y
	var zb := Vector3(-into.x, 0.0, -into.y)
	var xb := Vector3.UP.cross(zb)
	transform = Transform3D(Basis(xb, Vector3.UP, zb), Vector3(foot.x, foot_h - FOOT_Y, foot.y))
	sb_lip_y = lip_h - (foot_h - FOOT_Y)
	var T: Variant = JSON.parse_string(FileAccess.get_file_as_string(TABLE))
	if T is Dictionary:
		for r_v: Variant in ((T as Dictionary).get("towns", []) as Array):
			if str((r_v as Dictionary).get("id", "")) == TABLE_ID:
				mount_r = float((r_v as Dictionary).get("mount_r", mount_r))
				drop_r = float((r_v as Dictionary).get("drop_r", drop_r))


## THE SITE, from the town table's pin (on the spur's table) and the way down the scarp. The spur's end face is sheer (the drawn
## scarp: 500 m within 25 m) and runs across the cataract's way at a slant, so:
##   - the face is found by walking down from the pin (5 m steps: the lip where the ground first falls over 5 m in 10 m, the foot
##     where it next falls under 3 m in 10 m), twice more 40 m either side, for the face's line; its outward way is square to it;
##   - the builder's frame stands on that line, -z into the face, its z -12 (where its own cliff starts) on the face;
##   - THE BAY: strongbow.gd's own ground (_compute_scarp_height: the foot amphitheatre, the cliff rising over 182 m with the bay
##     cut behind the spine, the customs plateau), scaled from its 640 m to the face here, is laid into the drawn ground over the
##     builder's footprint (BAY_X, BAY_Z) and eased into it over BAY_EASE: its terraces and drums then stand on the slope they were
##     built for, not inside a sheer face. The face's rock (xa_oidong_sites.gd) keeps out of it.
## False where no face is found (the scarp off, a changed ground)
const SbScene := preload("res://strongbow.gd")
const BAY_X := Vector2(-170.0, 130.0)  # the bay in the builder's frame: x across (the fallen hulls at -156 to the caravanserai)
const BAY_Z := Vector2(-300.0, 175.0)  # z out from the cliff: the customs plateau behind (-210..-295) to the foot town's ring
const BAY_EASE := 120.0
const BAY_CELL := 4.0
var bay: Dictionary = {}
var walk := {}                         # the site walk: lip_s, foot_s (metres along it), lip_h, foot_h, face (its slant to the way down)


static func _walk(rg: RefCounted, from: Vector2, dn: Vector2) -> Dictionary:
	var hs := PackedFloat32Array()
	for k in range(0, 401):
		var q := from + dn * (float(k) * 5.0)
		hs.append(float(rg.call("height_at", q.x, q.y)))
	var k_lip := -1
	for k in range(0, 398):
		if hs[k] - hs[k + 2] > 5.0:
			k_lip = k
			break
	if k_lip < 0:
		return {}
	var k_foot := -1
	for k in range(k_lip + 2, 398):
		if hs[k] - hs[k + 2] < 3.0:
			k_foot = k
			break
	if k_foot < 0 or hs[k_lip] - hs[k_foot] < 200.0:
		return {}
	return {"lip_s": k_lip * 5.0, "foot_s": k_foot * 5.0, "lip_h": hs[k_lip], "foot_h": hs[k_foot]}


func site(rg: RefCounted, pin: Vector2, down: Vector2) -> bool:
	var dn := down.normalized()
	var tn := Vector2(-dn.y, dn.x)
	var Wa := _walk(rg, pin + tn * 40.0, dn)
	var Wb := _walk(rg, pin - tn * 40.0, dn)
	if Wa.is_empty() or Wb.is_empty() or _walk(rg, pin, dn).is_empty():
		return false
	var fa := pin + tn * 40.0 + dn * (float(Wa["lip_s"]) + float(Wa["foot_s"])) * 0.5
	var fb := pin - tn * 40.0 + dn * (float(Wb["lip_s"]) + float(Wb["foot_s"])) * 0.5
	var fl := (fa - fb).normalized()
	var out := Vector2(-fl.y, fl.x)
	if out.dot(dn) < 0.0:
		out = -out
	# again square to the face, from 200 m back on the table
	var mid := (fa + fb) * 0.5
	var start := mid - out * 200.0
	var W := _walk(rg, start, out)
	if W.is_empty():
		return false
	var face_s := (float(W["lip_s"]) + float(W["foot_s"])) * 0.5
	var o := start + out * (face_s + 12.0)
	place(rg, o, -out, float(W["foot_h"]), float(W["lip_h"]))
	# the plateau's height: the drawn table under the builder's customs hall (before the bay is laid)
	lip_h = height_at(0.0, -250.0) + transform.origin.y
	sb_lip_y = lip_h - (foot_h - FOOT_Y)
	W["face"] = snappedf(rad_to_deg(out.angle_to(dn)), 0.1)
	W["table_h"] = lip_h
	walk = W
	_lay_bay(rg)
	return true


## the bay's grid: strongbow.gd's ground in the builder's frame, scaled from its 640 m to foot_h..lip_h, weight 1 over the
## footprint and eased to 0 over BAY_EASE round it (the target there the footprint's nearest point's)
func _lay_bay(rg: RefCounted) -> void:
	var sc: Node3D = SbScene.new()
	var k := (lip_h - foot_h) / (SbScene.LIP_Y_REF - FOOT_Y)
	var gx0 := BAY_X.x - BAY_EASE
	var gz0 := BAY_Z.x - BAY_EASE
	var nx := int(ceil((BAY_X.y - BAY_X.x + 2.0 * BAY_EASE) / BAY_CELL)) + 1
	var nz := int(ceil((BAY_Z.y - BAY_Z.x + 2.0 * BAY_EASE) / BAY_CELL)) + 1
	var H := PackedFloat32Array()
	var Wt := PackedFloat32Array()
	H.resize(nx * nz)
	Wt.resize(nx * nz)
	for j in range(nz):
		for i in range(nx):
			var x := gx0 + float(i) * BAY_CELL
			var z := gz0 + float(j) * BAY_CELL
			var cx := clampf(x, BAY_X.x, BAY_X.y)
			var cz := clampf(z, BAY_Z.x, BAY_Z.y)
			var dist := Vector2(x - cx, z - cz).length()
			var v := FOOT_Y if cz >= 18.0 else float(sc.call("_compute_scarp_height", cx, cz))
			H[j * nx + i] = foot_h + (v - FOOT_Y) * k
			Wt[j * nx + i] = 1.0 - smoothstep(0.0, BAY_EASE, dist)
	sc.free()
	var ax := Vector2(transform.basis.x.x, transform.basis.x.z)
	var az := Vector2(transform.basis.z.x, transform.basis.z.z)
	bay = rg.call("add_shape", {"c": foot, "ax": ax, "az": az, "gx0": gx0, "gz0": gz0, "cell": BAY_CELL, "nx": nx, "nz": nz,
		"H": H, "W": Wt, "x0": BAY_X.x, "x1": BAY_X.y, "z0": BAY_Z.x, "z1": BAY_Z.y, "margin": BAY_EASE * 0.75, "id": "strongbow.bay"})


## the open world's ground in the builder's frame
func height_at(x: float, z: float) -> float:
	if not _hg.is_empty():
		var fx := (x - HG_X0) / HG_CELL
		var fz := (z - HG_Z0) / HG_CELL
		if fx >= 0.0 and fz >= 0.0 and fx <= float(_hg_n.x - 1) and fz <= float(_hg_n.y - 1):
			var i := mini(int(fx), _hg_n.x - 2)
			var j := mini(int(fz), _hg_n.y - 2)
			var tx := fx - float(i)
			var tz := fz - float(j)
			var k := j * _hg_n.x + i
			return lerpf(lerpf(_hg[k], _hg[k + 1], tx), lerpf(_hg[k + _hg_n.x], _hg[k + _hg_n.x + 1], tx), tz)
	var w := transform * Vector3(x, 0.0, z)
	return float(region.call("height_at", w.x, w.z)) - transform.origin.y


## THE GROUND FOR A WORKER: the builder reads height_at about 70 times (its lots and trees); on a worker it must not touch the
## region (its level caches are the main thread's), so the ground over the builder's reach is read here first, on the main
## thread, into a grid it then reads (HG_*: x -260..260, z -340..320 in its frame, 4 m)
const HG_X0 := -260.0
const HG_Z0 := -340.0
const HG_CELL := 4.0
var _hg := PackedFloat32Array()
var _hg_n := Vector2i.ZERO


func prefetch_ground() -> void:
	var n := Vector2i(int(520.0 / HG_CELL) + 1, int(660.0 / HG_CELL) + 1)
	var g := PackedFloat32Array()
	g.resize(n.x * n.y)
	for j in range(n.y):
		for i in range(n.x):
			var w := transform * Vector3(HG_X0 + float(i) * HG_CELL, 0.0, HG_Z0 + float(j) * HG_CELL)
			g[j * n.x + i] = float(region.call("height_at", w.x, w.z)) - transform.origin.y
	_hg_n = n
	_hg = g


## a point of the builder's frame in the scene frame (tests, shots)
func to_scene(p: Vector3) -> Vector3:
	return transform * p


func build_now() -> void:
	if built or region == null:
		return
	var t0 := Time.get_ticks_msec()
	town_root = Node3D.new()
	town_root.name = "TownRoot"
	add_child(town_root)
	interiors_root = Node3D.new()
	interiors_root.name = "InteriorsRoot"
	add_child(interiors_root)
	flora_root = Node3D.new()
	flora_root.name = "FloraRoot"
	add_child(flora_root)
	people_root = Node3D.new()
	people_root.name = "PeopleRoot"
	add_child(people_root)
	static_body = StaticBody3D.new()
	static_body.name = "StrongbowColliders"
	town_root.add_child(static_body)
	arcology = SbArcology.new()
	arcology.build(self)
	built = true
	report["mounted"] = int(report["mounted"]) + 1
	report["build_ms"] = Time.get_ticks_msec() - t0
	report["stats"] = stats.duplicate()
	report["metrics"] = (arcology.get("metrics") as Dictionary).duplicate()
	print("xa_strongbow_mount: Strongbow built at %.0f, %.0f (foot %.0f m, lip %.0f m: %.0f m of face) in %d ms: %s" % [
		foot.x, foot.y, foot_h, lip_h, lip_h - foot_h, int(report["build_ms"]), str(report["metrics"])])


## the builder's calls, timed (report.phase_ms) and its lots kept (report.lots: the records it laid, for the seat check)
func _timed(nm: String, t0: int) -> void:
	var P: Dictionary = report.get_or_add("phase_ms", {})
	P[nm] = int(P.get(nm, 0)) + Time.get_ticks_msec() - t0


func place_multidir_kit_lots(kit_dirs_by_kit: Dictionary, lots: Array, batch_name: String = "Buildings") -> void:
	var t0 := Time.get_ticks_msec()
	(report.get_or_add("lots", []) as Array).append_array(lots)
	super.place_multidir_kit_lots(kit_dirs_by_kit, lots, batch_name)
	_timed("kit_lots", t0)


func place_catalog_props(parent: Node3D, records: Array, prop_keys: Array, body: StaticBody3D = null) -> int:
	var t0 := Time.get_ticks_msec()
	var n := super.place_catalog_props(parent, records, prop_keys, body)
	_timed("catalog_props", t0)
	return n


func place_runtime_glb(parent: Node3D, glb_path: String, nm: String, pos: Vector3, ry: float, scale_f: float, box_sz: Vector3, body: StaticBody3D = null) -> Node3D:
	var t0 := Time.get_ticks_msec()
	var n := super.place_runtime_glb(parent, glb_path, nm, pos, ry, scale_f, box_sz, body)
	_timed("runtime_glb", t0)
	return n


func place_runtime_glb_node(parent: Node3D, glb_path: String, node_name: String, inst_name: String, pos: Vector3, ry: float, scale_f: float, box_sz: Vector3, body: StaticBody3D = null) -> Node3D:
	var t0 := Time.get_ticks_msec()
	var n := super.place_runtime_glb_node(parent, glb_path, node_name, inst_name, pos, ry, scale_f, box_sz, body)
	_timed("runtime_glb", t0)
	return n


func add_caravan_train(fauna_key: String, count: int, spacing: float, pts3: PackedVector3Array, speed_mps: float = 1.25, tack: Array = []) -> void:
	var t0 := Time.get_ticks_msec()
	super.add_caravan_train(fauna_key, count, spacing, pts3, speed_mps, tack)
	_timed("caravan", t0)


func build_simple_trees(pts: Array, mat_bark: Material = null, mat_leaf: Material = null) -> void:
	var t0 := Time.get_ticks_msec()
	super.build_simple_trees(pts, mat_bark, mat_leaf)
	_timed("trees", t0)


func drop() -> void:
	if not built:
		return
	for c in get_children():
		c.queue_free()
	town_root = null
	interiors_root = null
	flora_root = null
	people_root = null
	static_body = null
	arcology = null
	_caravan_spawner = null
	_caravan_trains = []
	_glb_cache = {}
	built = false
	report["dropped"] = int(report["dropped"]) + 1


## each frame (xanadu_open): within mount_r the build starts on a worker, the host out of the tree while it runs (every node it
## makes is made out of the tree), back under the anchor when done; past drop_r it is dropped. One build at a time
var _task := -1
var _holder: Node3D = null


func update(cam_global: Vector3) -> void:
	if region == null:
		return
	if _task >= 0:
		if not WorkerThreadPool.is_task_completed(_task):
			return
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		_holder.add_child(self)
		print("xa_strongbow_mount: Strongbow mounted (built on a worker in %d ms)" % int(report.get("build_ms", 0)))
		return
	if not is_inside_tree():
		return
	var d := (global_transform * Vector3(0.0, FOOT_Y, 0.0)).distance_to(cam_global)
	if not built and d < mount_r:
		var t0 := Time.get_ticks_msec()
		prefetch_ground()
		report["prefetch_ms"] = Time.get_ticks_msec() - t0
		_holder = get_parent()
		_holder.remove_child(self)
		_task = WorkerThreadPool.add_task(build_now, false, "strongbow")
	elif built and d > drop_r:
		drop()


func _physics_process(dt: float) -> void:
	if built:
		step_caravan_trains(dt)
