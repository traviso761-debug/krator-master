extends RefCounted
## East Coil Lizardman Spiral-Towns (**Tuatara** `szv27b2reu` & **Komodo** `spnqhezhiw`, pop. 3,000 each)
## mounted directly on the Greater Xanadu Sphere open world (`res://xanadu_open.tscn --drawn`):
##   - Placed at their canonical `west_expansion.pins["settlement:<key>"]["drawn"]` coordinates
##     (`tuatara`: `[-241481.3, -59726.0]`, volcanic savanna & copper diggings;
##      `komodo`:  `[-235330.3, -53304.3]`, cassiterite tin placers & Eastern Terminal Sea shore weirs);
##   - Registers Komodo's northern Eastern Terminal Sea shore basin (`xd.komodo.eastern_sea`) before
##     `carve_rivers()` so paddled `liz_eleven_rib_reed_barge` vessels float on real animated lake water,
##     plus `XsLakeMount`-compatible `cut_record`s so rivers and wild flora clear both spiral benches;
##   - Builds all `lizardmen.glb` `75/105-deg` rhombic spiral lots (`0` massing, `0` trimesh volumetric
##     `XaShapeBody` colliders), basalt spiral ways, straight `LEY-EAST` causeway, and `KMegalith`
##     (`mg_tuatara_ley` / `mg_komodo_strand`);
##   - Ticks full embodied `LzTownSim` (`res://lizardmen/lz_town_sim.gd`, strictly `POLITY := "lizardmen"`
##     non-ferrous `metal: 1` on `registry.json`) + `KratorSimCrowd` + `rift-pack-hexapod` `KBeast` trains every frame.

const KWorkers := preload("res://krator/kworkers.gd")
const KBuild := preload("res://krator/kbuild.gd")
const KmMaterials := preload("res://kimr/km_materials.gd")
const KMegalith := preload("res://krator/kmegalith.gd")
const XaShapeBody := preload("res://xanadu/xa_shape_body.gd")
const KratorSimCrowdScript := preload("res://krator/sim_crowd.gd")
const RideCarsScript := preload("res://krator/ride_cars.gd")
const LzSimLayer := preload("res://lizardmen/lz_sim_layer.gd")
const LzTownSim := preload("res://lizardmen/lz_town_sim.gd")

const EAST_COIL_JSON := "res://data/lizardmen/east_coil_towns.json"
const TUATARA_PIN_KEY := "settlement:tuatara"
const TUATARA_DEFAULT_SPHERE := Vector2(-241481.3, -59726.0)
const KOMODO_PIN_KEY := "settlement:komodo"
const KOMODO_DEFAULT_SPHERE := Vector2(-235330.3, -53304.3)
const KOMODO_COVE_ID := "xd.komodo.eastern_sea"
const KEEP_BIN := 4.0
const SIM_ON_WORKER := ["climate", "nav", "lots", "gathering", "people_open", "depots", "containers_open",
	"containers", "keeps", "people", "posts", "seats", "stocks", "accounts", "ledger", "clock", "supply", "warm"]
const FLOORS := []


## Floating-origin-safe paddled reed-barge & skiff runner using LOCAL `body.transform` under `<Town>Town`.
class LocalReedBargeFleet extends Node3D:
	var water_y := 0.0
	var _t := 0.0
	var boats: Array = []

	func add_vessel(vessel_id: String, hull_id: String, speed: float, pts: Array, start_frac: float, deck_size: Vector3, deck_y: float, hull_kind: String, crew_n: int) -> void:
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
		body.name = ("CoilVessel_%d_%s" % [boats.size(), vessel_id]).validate_node_name()
		body.sync_to_physics = false
		add_child(body)
		LzSimLayer.apply_vessel_tags(body, vessel_id, hull_kind, crew_n)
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
			"speed": speed, "dist": fposmod(start_frac * total_len, total_len), "phase": float(boats.size()) * 1.41,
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
			var ph := _t * 1.25 + float(b["phase"])
			var heave := sin(ph) * 0.035
			var right := tan_v.cross(Vector3.UP).normalized()
			var up := right.cross(tan_v).normalized()
			var plus_z := (RideCarsScript.WATERCRAFT_SPECS.get(str(b["hull_id"]), {}) as Dictionary).has("native")
			var basis := Basis(-right, up, tan_v) if plus_z else Basis(right, up, -tan_v)
			(b["body"] as AnimatableBody3D).transform = Transform3D(basis.orthonormalized(), Vector3(p_c.x, water_y + heave, p_c.z))
			var hull := b.get("hull") as Node3D
			if hull != null:
				RideCarsScript._step_watercraft_hull(hull, _t, dt, true)


static func pin_sphere_of(p_region: RefCounted, p_pin_key: String, p_default: Vector2) -> Vector2:
	var idx: Variant = p_region.get("idx") if p_region != null else null
	if idx is Dictionary:
		var pins: Dictionary = ((idx as Dictionary).get("west_expansion", {}) as Dictionary).get("pins", {})
		var gpin: Dictionary = pins.get(p_pin_key, {})
		var dr: Array = gpin.get("drawn", [])
		if dr.size() >= 2:
			return Vector2(float(dr[0]), float(dr[1]))
	return p_default


## Register Komodo's northern Eastern Terminal Sea shore basin (`z = -265..-480` in Komodo's town frame)
## before `carve_rivers()` so paddled reed-barges and fishing weirs sit on real animated sea water.
static func register_komodo_cove(p_region: RefCounted) -> Dictionary:
	if p_region == null:
		return {}
	var sp := pin_sphere_of(p_region, KOMODO_PIN_KEY, KOMODO_DEFAULT_SPHERE)
	var sc: Vector2 = p_region.call("sphere_to_scene", sp.x, sp.y)
	var existing: Dictionary = p_region.call("lake_at", sc.x, sc.y - 360.0)
	if not existing.is_empty():
		return {
			"id": str(existing.get("id", "")),
			"center": [sc.x, sc.y - 360.0],
			"level": float(existing.get("level", 22.8)),
			"native": true,
		}
	var north_h := float(p_region.call("height_at", sc.x, sc.y - 360.0))
	if not is_finite(north_h):
		north_h = -850.0
	# Carve the cove 0.6 m below the surrounding Rift plain so `judge_dry_lakes()` sees a real enclosed shore rim all around `box`
	var level := north_h - 0.6
	var cove_c := sc + Vector2(0.0, -375.0)
	var a := 680.0
	var b := 195.0
	var depth := 5.6
	var seed := 3.7
	p_region.call("_add_lake_carve", cove_c, Vector2(1.0, 0.0), a, b, level, depth, seed)
	var box := [cove_c.x - 860.0, cove_c.y - 320.0, cove_c.x + 860.0, sc.y - 235.0]
	p_region.call("add_laguna", KOMODO_COVE_ID, level, box)
	if p_region.has_method("_shore_index"):
		p_region.call("_shore_index")
	return {
		"id": KOMODO_COVE_ID,
		"center": [cove_c.x, cove_c.y],
		"level": level,
		"a": a, "b": b, "depth": depth, "box": box,
	}


var town_key := "tuatara"
var pin_key := TUATARA_PIN_KEY
var default_sphere := TUATARA_DEFAULT_SPHERE
var region: RefCounted = null
var holder: Node3D = null
var town_doc: Dictionary = {}
var seat_sc := Vector2.ZERO
var xf := Transform3D.IDENTITY
var seat_y := 124.5
var water_y := -9999.0
var shore_z := 9999.0
var north_sea := false
var centre_local := Vector3(0.0, 128.5, 0.0)
var mount_r := 6800.0
var drop_r := 12200.0

var node: Node3D = null
var sim: Node3D = null
var crowd: Node3D = null
var people: Node3D = null
var keep_bins := {}
var cut_record: Dictionary = {}
var auto := DisplayServer.get_name() != "headless"
var with_sim := true
var with_crowd := DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--no-crowd")
var stats := {"mounted": 0, "dropped": 0, "failed": 0, "build_ms": 0, "lots": 0, "vessels": 0, "trimesh": 0, "keep_bins": 0}

var _task := -1
var _dress := -1
var _sim_new: Node3D = null
var _sim_steps: Array = []
var _job: Dictionary = {}
var _failed := false


func setup(p_region: RefCounted, p_holder: Node3D, p_key: String, p_pin_key: String = "", p_default: Vector2 = Vector2.ZERO, table: Array = []) -> bool:
	region = p_region
	holder = p_holder
	town_key = p_key.to_lower()
	pin_key = p_pin_key if p_pin_key != "" else ("settlement:%s" % town_key)
	default_sphere = p_default if p_default != Vector2.ZERO else (KOMODO_DEFAULT_SPHERE if town_key == "komodo" else TUATARA_DEFAULT_SPHERE)
	with_sim = not OS.get_cmdline_user_args().has("--no-%s-sim" % town_key) and not OS.get_cmdline_user_args().has("--no-lizard-sim")
	if region == null or holder == null or not FileAccess.file_exists(EAST_COIL_JSON):
		return false
	var raw: Variant = JSON.parse_string(FileAccess.get_file_as_string(EAST_COIL_JSON))
	if not (raw is Dictionary):
		return false
	for tv: Variant in ((raw as Dictionary).get("towns", []) as Array):
		var td: Dictionary = tv
		if str(td.get("key", "")) == town_key:
			town_doc = td.duplicate(true)
			break
	if town_doc.is_empty():
		return false
	var sp := pin_sphere_of(region, pin_key, default_sphere)
	seat_sc = region.call("sphere_to_scene", sp.x, sp.y)
	xf = Transform3D(Basis.IDENTITY, Vector3(seat_sc.x, 0.0, seat_sc.y))
	shore_z = float(town_doc.get("shore_z", 9999.0))
	north_sea = bool(town_doc.get("north_sea", false))
	var gh := float(region.call("height_at", seat_sc.x, seat_sc.y))
	if not is_finite(gh):
		gh = float(town_doc.get("seat_y", 80.0))
	seat_y = gh
	if north_sea:
		var lk: Dictionary = region.call("lake_at", seat_sc.x, seat_sc.y - 360.0)
		if not lk.is_empty():
			water_y = float(lk.get("level", 22.8))
		else:
			water_y = float(town_doc.get("water_y", 22.8))
		seat_y = maxf(gh, water_y + 3.2)
	else:
		water_y = -9999.0
	var tid := str(town_doc.get("id", ""))
	for r_v: Variant in table:
		var r: Dictionary = r_v
		if str(r.get("id", "")) == tid:
			mount_r = maxf(mount_r, float(r.get("mount_r", mount_r)))
			drop_r = maxf(drop_r, float(r.get("drop_r", drop_r)))
			break
	centre_local = Vector3(0.0, seat_y + 4.0, 0.0)
	cut_record = _build_cut_record()
	stats["lots"] = (town_doc.get("lots", []) as Array).size()
	stats["cut_ok"] = not cut_record.is_empty()
	return true


func _local_target_h(lx: float, lz: float) -> float:
	var r := Vector2(lx, lz).length()
	var outer_r := float(town_doc.get("outer_r", 355.0))
	var h := seat_y + sin(lx * 0.011) * cos(lz * 0.013) * 0.55 * smoothstep(65.0, outer_r + 50.0, r)
	if north_sea:
		# Smooth coastal ramp from Komodo's bluff (`z > -195`) down to the northern shore strand (`z = -255`, `water_y + 0.9`)
		# and into the Eastern Terminal Sea floor (`z <= -290`, `water_y - 4.2`) so shore weirs & skimmers sit right at water's edge!
		if lz < -175.0:
			var strand_y := water_y + 0.95
			var t_bluff := clampf((-175.0 - lz) / 72.0, 0.0, 1.0)
			h = lerpf(h, strand_y, smoothstep(0.0, 1.0, t_bluff))
		if lz < shore_z + 18.0:
			var t_sea := clampf(((shore_z + 18.0) - lz) / 56.0, 0.0, 1.0)
			h = lerpf(h, water_y - 4.4, smoothstep(0.0, 1.0, t_sea))
	return h - seat_y


func _build_cut_record() -> Dictionary:
	var ghalf := 520.0
	var gcell := 4.0
	var gn := int(round(2.0 * ghalf / gcell)) + 1
	var grid := PackedFloat32Array()
	grid.resize(gn * gn)
	for j in range(gn):
		var lz := -ghalf + float(j) * gcell
		for i in range(gn):
			var lx := -ghalf + float(i) * gcell
			grid[j * gn + i] = _local_target_h(lx, lz)
	var mcell := 20.0
	var mn := int(round(2.0 * ghalf / mcell)) + 1
	var mask := PackedFloat32Array()
	mask.resize(mn * mn)
	for j2 in range(mn):
		var mz := -ghalf + float(j2) * mcell
		if north_sea and mz <= shore_z + 10.0:
			for i2_w in range(mn):
				mask[j2 * mn + i2_w] = 0.0
			continue
		var wz := smoothstep(-ghalf + 20.0, -ghalf + 100.0, mz) * (1.0 - smoothstep(ghalf - 95.0, ghalf - 16.0, mz))
		if north_sea:
			wz = smoothstep(shore_z + 10.0, shore_z + 65.0, mz) * (1.0 - smoothstep(ghalf - 95.0, ghalf - 16.0, mz))
		for i2 in range(mn):
			var mx := -ghalf + float(i2) * mcell
			var wx := 1.0 - smoothstep(ghalf - 110.0, ghalf - 16.0, absf(mx))
			mask[j2 * mn + i2] = clampf(wx * wz, 0.0, 1.0)
	return {
		"key": "%s_spiral" % town_key,
		"pin": seat_sc,
		"rot": PI,
		"c0": 0.0,
		"c1": 0.0,
		"level": seat_y,
		"grid": grid,
		"gn": gn,
		"gcell": gcell,
		"ghalf": ghalf,
		"mcell": mcell,
		"mn": mn,
		"mask": mask,
		"box": Rect2(seat_sc - Vector2(ghalf, ghalf), Vector2(ghalf * 2.0, ghalf * 2.0)),
	}


func keep_plants(flora: Object) -> void:
	if flora == null or town_doc.is_empty():
		return
	if keep_bins.is_empty():
		var z0 := -460.0 if north_sea else -420.0
		var z1 := 420.0
		var x := -420.0
		while x <= 420.0:
			var z := z0
			while z <= z1:
				var p := xf * Vector3(x, 0.0, z)
				keep_bins[Vector2i(floori(p.x / KEEP_BIN), floori(p.z / KEEP_BIN))] = true
				z += KEEP_BIN
			x += KEEP_BIN
	stats["keep_bins"] = keep_bins.size()
	var tb: Dictionary = flora.get("trail_bins")
	tb.merge(keep_bins)


var _hg := PackedFloat32Array()
const HG_HALF := 560.0
const HG_CELL := 4.0
const HG_N := int(round(2.0 * HG_HALF / HG_CELL)) + 1

func _ensure_hg() -> void:
	if not _hg.is_empty() or region == null:
		return
	_hg.resize(HG_N * HG_N)
	for j in range(HG_N):
		var z := -HG_HALF + float(j) * HG_CELL
		for i in range(HG_N):
			var x := -HG_HALF + float(i) * HG_CELL
			var s := xf * Vector3(x, 0.0, z)
			var h := float(region.call("height_at", s.x, s.z))
			_hg[j * HG_N + i] = h if is_finite(h) else (seat_y + _local_target_h(x, z))


func height_in_town_frame(x: float, z: float) -> float:
	if not _hg.is_empty():
		var fx := (x + HG_HALF) / HG_CELL
		var fz := (z + HG_HALF) / HG_CELL
		if fx >= 0.0 and fz >= 0.0 and fx <= float(HG_N - 1) and fz <= float(HG_N - 1):
			var i := mini(int(fx), HG_N - 2)
			var j := mini(int(fz), HG_N - 2)
			var tx := fx - float(i)
			var tz := fz - float(j)
			var k := j * HG_N + i
			return lerpf(lerpf(_hg[k], _hg[k + 1], tx), lerpf(_hg[k + HG_N], _hg[k + HG_N + 1], tx), tz)
	if region == null:
		return seat_y + _local_target_h(x, z)
	return seat_y + _local_target_h(x, z)


func _height_fn() -> Callable:
	return Callable(self, "height_in_town_frame")


func _centre_global() -> Vector3:
	if holder == null:
		return xf * centre_local
	var hxf := holder.global_transform if holder.is_inside_tree() else holder.transform
	return hxf * (xf * centre_local)


func distance_to(cam_global: Vector3) -> float:
	if holder == null or not holder.is_inside_tree():
		return INF
	return _centre_global().distance_to(cam_global)


func is_busy() -> bool:
	return _task >= 0 or _sim_steps.size() > 1


func update(cam_global: Vector3) -> void:
	if holder == null or not holder.is_inside_tree() or town_doc.is_empty():
		return
	var d := _centre_global().distance_to(cam_global)
	if node != null and d > drop_r:
		if _task >= 0:
			KWorkers.join(_task)
			_task = -1
			_job = {}
		node.queue_free()
		node = null
		stats["dropped"] = int(stats["dropped"]) + 1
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
	if not auto or _failed or node != null:
		return
	if d < mount_r:
		_ensure_hg()
		var nd := Node3D.new()
		nd.name = "%sTown" % town_key.capitalize()
		nd.transform = xf
		_job = {"node": nd, "t0": Time.get_ticks_msec()}
		_task = KWorkers.track(WorkerThreadPool.add_task(_build_worker.bind(_job), false, "%s town" % town_key), "%s town" % town_key)


func mount_now() -> void:
	if holder == null or town_doc.is_empty():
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
	_ensure_hg()
	var nd := Node3D.new()
	nd.name = "%sTown" % town_key.capitalize()
	nd.transform = xf
	_job = {"node": nd, "t0": Time.get_ticks_msec()}
	_build_worker(_job)
	_finish()
	_sim_now()


func _add_brine_plane(parent: Node3D, nm: String, c: Vector3, sz: Vector2, col: Vector3) -> void:
	var pm := PlaneMesh.new()
	pm.size = sz
	var sm := ShaderMaterial.new()
	sm.shader = load("res://shaders/water_still.gdshader")
	sm.set_shader_parameter("colour", col)
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = pm
	mi.material_override = sm
	mi.position = c
	parent.add_child(mi)


func _build_worker(J: Dictionary) -> void:
	var parent := J["node"] as Node3D
	var h_fn := _height_fn()
	var repo_root := ProjectSettings.globalize_path("res://..").trim_suffix("/")
	var mega_mats := KmMaterials.build_all(repo_root)
	KMegalith.build_materials(repo_root, mega_mats)

	# 1. Paved 75/105-deg rhombic spiral road ribbons + straight LEY-EAST causeway + KMegalith (0 trimesh!)
	var B := KBuild.new()
	var spts: Array = town_doc.get("spiral_pts", [])
	for si in range(spts.size() - 1):
		var a: Array = spts[si]
		var b: Array = spts[si + 1]
		var pa := Vector2(float(a[0]), float(a[1]))
		var pb := Vector2(float(b[0]), float(b[1]))
		var mid := (pa + pb) * 0.5
		var seg := pb - pa
		var slen := seg.length()
		if slen > 0.5:
			var wy := float(h_fn.call(mid.x, mid.y))
			B.push(Transform3D(Basis(Vector3.UP, atan2(seg.x, seg.y)), Vector3(mid.x, wy + 0.04, mid.y)))
			B.box("basalt_rock", Vector3.ZERO, Vector3(6.6, 0.10, slen + 1.2), 0.0, false)
			B.pop()
	var ley_w: Array = ((town_doc.get("ley", {}) as Dictionary).get("way", []) as Array)
	if ley_w.size() >= 2:
		var la := Vector2(float(ley_w[0][0]), float(ley_w[0][1]))
		var lb := Vector2(float(ley_w[1][0]), float(ley_w[1][1]))
		var lmid := (la + lb) * 0.5
		var lseg := lb - la
		var lmy := float(h_fn.call(lmid.x, lmid.y))
		B.push(Transform3D(Basis(Vector3.UP, atan2(lseg.x, lseg.y)), Vector3(lmid.x, lmy + 0.06, lmid.y)))
		B.box("stone_course", Vector3.ZERO, Vector3(8.5, 0.14, lseg.length()), 0.0, false)
		B.pop()
	if town_doc.get("megalith") is Dictionary:
		var md: Dictionary = town_doc["megalith"]
		KMegalith.draw_into({
			"id": str(md["id"]), "formation": "solo", "sil": str(md["sil"]),
			"design_seed": int(md.get("design_seed", 8181554)), "state": "standing",
			"glow": str(md.get("glow", "amber")), "revered": true,
			"scale": float(md.get("scale", 0.82)), "x": float(md["x"]), "z": float(md["z"]),
			"yaw": deg_to_rad(float(md.get("yaw_deg", 0.0))),
		}, mega_mats, parent, h_fn, B, Vector3.ZERO)
	var street_node := B.commit(parent, mega_mats, "SpiralWaysAndReliquary", true)
	street_node.name = "SpiralWaysAndReliquary"

	# 2. All `lizardmen.glb` spiral lots + volumetric `XaShapeBody` colliders (`0` trimesh, `0` massing)
	var raw_lots: Array = town_doc.get("lots", [])
	var lots: Array = []
	var body := XaShapeBody.new()
	body.name = "%sLotColliders" % town_key.capitalize()
	parent.add_child(body)
	for i in range(raw_lots.size()):
		var rl: Dictionary = (raw_lots[i] as Dictionary).duplicate()
		var lx := float(rl["x"])
		var lz := float(rl["z"])
		var ly := float(h_fn.call(lx, lz))
		var ry := float(rl.get("ry", 0.0))
		rl["y"] = ly
		lots.append(rl)
		var pkey := str(rl["key"])
		if pkey == "gl-tank":
			_add_brine_plane(parent, "GreatTankWater_%d" % i, Vector3(lx, ly + 2.15, lz), Vector2(11.6, 6.6), Vector3(0.04, 0.16, 0.15))
		elif pkey == "gl-pans":
			_add_brine_plane(parent, "SaltPanBrine_%d" % i, Vector3(lx, ly + 0.22, lz), Vector2(27.5, 27.5), Vector3(0.42, 0.46, 0.44))
		if pkey == "lz-nest":
			var b1 := BoxShape3D.new(); b1.size = Vector3(8.5, 6.0, 8.5)
			body.call("queue_shape", b1, Transform3D(Basis(Vector3.UP, ry), Vector3(lx, ly + 3.0, lz)))
		elif pkey in ["lz-barge", "lz-skimmer", "lz-weir"]:
			if pkey in ["lz-barge", "lz-skimmer"]:
				var vtag := Node3D.new()
				vtag.name = "VesselTag_%d" % i
				vtag.position = Vector3(lx, ly, lz)
				parent.add_child(vtag)
				LzSimLayer.apply_vessel_tags(vtag, str(rl.get("id", pkey)))
			var b3 := BoxShape3D.new(); b3.size = Vector3(3.2, 0.8, 7.2)
			body.call("queue_shape", b3, Transform3D(Basis(Vector3.UP, ry), Vector3(lx, ly + 0.4, lz)))
		else:
			var lw := maxf(1.2, float(rl.get("w", 8.0)) * 0.80)
			var lh := maxf(1.8, float(rl.get("h", 5.0)))
			var ld := maxf(1.2, float(rl.get("d", 8.0)) * 0.80)
			var b4 := BoxShape3D.new(); b4.size = Vector3(lw, lh, ld)
			body.call("queue_shape", b4, Transform3D(Basis(Vector3.UP, ry), Vector3(lx, ly + lh * 0.5, lz)))

	var city := KratorMultikitCity.new("res://data/kits", "lizardmen")
	city.enable_lighting = false
	for L_v: Variant in lots:
		city.only_protos["lizardmen:%s#0" % str((L_v as Dictionary)["key"])] = true
	city.ensure_kit("lizardmen")
	var built := city.build_plan({"lots": lots}, {})
	built.name = "LizardmanSpiralCity"
	parent.add_child(built)
	J["lots_placed"] = lots.size()
	J["massing_lots"] = int((built.get_meta("report", {}) as Dictionary).get("massing_lots", 0))


func _attach_sea_fleet(parent: Node3D) -> int:
	var f_v: Variant = town_doc.get("ferry")
	var f_cfg: Dictionary = (f_v as Dictionary) if f_v is Dictionary else {}
	if f_cfg.is_empty() or not north_sea:
		return 0
	var pts: Array = []
	for pt_v: Variant in (f_cfg.get("waypoints", []) as Array):
		var pa: Array = pt_v
		pts.append(Vector3(float(pa[0]), water_y, float(pa[1])))
	if pts.size() < 2:
		return 0
	var fleet := LocalReedBargeFleet.new()
	fleet.name = "%sSeaFleet" % town_key.capitalize()
	fleet.water_y = water_y
	parent.add_child(fleet)
	var base_id := str(f_cfg.get("id", "komodo_eastern_sea_ferry"))
	fleet.add_vessel(base_id, str(f_cfg.get("hull_id", "lizardman_cargo_ferry")), 2.6, pts, 0.0, Vector3(3.4, 0.30, 9.2), 0.44, "barge", 7)
	fleet.add_vessel(base_id + "_fisher", str(f_cfg.get("fisher_id", "lizardman_fishing_boat")), 3.1, pts, 0.35, Vector3(2.2, 0.24, 6.4), 0.36, "skiff", 5)
	fleet.add_vessel(base_id + "_canoe", str(f_cfg.get("canoe_id", "lizardman_canoe")), 3.5, pts, 0.68, Vector3(1.6, 0.22, 5.2), 0.32, "canoe", 3)
	return fleet.boats.size()


func _finish() -> void:
	if _job.is_empty():
		return
	if bool(_job.get("sim", false)):
		stats["sim_worker_ms"] = Time.get_ticks_msec() - int(_job["t0"])
		_job = {}
		return
	var J := _job
	_job = {}
	node = J["node"] as Node3D
	holder.add_child(node)
	stats["vessels"] = _attach_sea_fleet(node)
	stats["mounted"] = int(stats["mounted"]) + 1
	stats["build_ms"] = Time.get_ticks_msec() - int(J["t0"])
	stats["lots_placed"] = int(J.get("lots_placed", 0))
	stats["massing_lots"] = int(J.get("massing_lots", 0))
	var tm := 0
	for cs_v: Variant in node.find_children("*", "CollisionShape3D", true, false):
		if (cs_v as CollisionShape3D).shape is ConcavePolygonShape3D:
			tm += 1
	stats["trimesh"] = tm
	print("xa_lizard_town_mount: %s mounted in %d ms: lots=%d massing=%d vessels=%d trimesh=%d" % [
		town_key.capitalize(), int(stats["build_ms"]), int(stats["lots_placed"]), int(stats["massing_lots"]), int(stats["vessels"]), tm])
	if with_sim:
		if people == null:
			_start_sim()
		else:
			_sim_awake(true)


func _start_sim() -> void:
	people = Node3D.new()
	people.name = "%sPeople" % town_key.capitalize()
	people.transform = xf
	holder.add_child(people)
	var cr: Node3D = null
	if with_crowd and KratorSimCrowdScript.has_character_pieces():
		cr = KratorSimCrowdScript.new()
		cr.name = "%sSimCrowd" % town_key.capitalize()
		cr.set("mode", town_key)
		cr.set("ground_fn", Callable(self, "height_in_town_frame"))
		cr.set("cloth_hero_dist", 0.0)
	_sim_new = LzTownSim.new()
	_sim_new.name = "%sSim" % town_key.capitalize()
	_sim_new.set("town_key", town_key)
	_sim_new.set("budget_ms", LzTownSim.TICK_MS)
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
	var doc_for_sim := town_doc.duplicate(true)
	doc_for_sim["water_y"] = water_y
	var a: Array = LzTownSim.adapt_town_doc(doc_for_sim, Callable(self, "height_in_town_frame"))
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
		_tell_floors())
	_job = {"sim": true, "t0": Time.get_ticks_msec()}
	_task = KWorkers.track(WorkerThreadPool.add_task(_sim_worker.bind(_sim_new, on_worker), false, "%s city people" % town_key), "%s city people" % town_key)
	if cr != null:
		_dress = KWorkers.track(WorkerThreadPool.add_task(KratorSimCrowdScript.prewarm.bind(_sim_new.call("pool_specs")), false, "%s city clothes" % town_key), "%s city clothes" % town_key)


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
		if not FLOORS.has(str(b.name)):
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


func tick(dt: float, day: float, hour: float, cam_global: Vector3) -> void:
	if _dress >= 0 and KWorkers.pump(_dress):
		KWorkers.join(_dress)
		_dress = -1
	if _dress < 0 and _task < 0 and node != null and _sim_steps.size() == 1:
		_run_sim_steps(1)
	if sim == null or node == null or not is_instance_valid(sim) or not people.visible:
		return
	sim.call("tick_frame", dt, day, hour, people.global_transform.affine_inverse() * cam_global)
