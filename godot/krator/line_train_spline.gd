class_name KratorLineTrainSpline
extends Node3D
## Ancient Rift Line & Tungang Kept Train Spline Controller (`godot/krator/line_train_spline.gd`).
## Canonical `biomes/line/PLAN.md` §7-8: `24 m x 3.6 m` articulated cars (`15 m/s` kept cruise), states
## `built | kept | derelict | wreck`, volumetric BoxShape3D interiors, timed station doors/step plates,
## and Tungang lamp signal code (green running, amber boarding, red hazard, cyan Ancient power).

const KBuild := preload("res://krator/kbuild.gd")
const SwMaterials := preload("res://skywatch/sw_materials.gd")

@export var auto_step := true

var curve: Curve3D = null
var closed := false
var state_mode := "kept"   # built | kept | derelict | wreck
var car_length := 24.0
var car_width := 3.6
var car_height := 3.8
var car_gap := 1.0
var bogie_half := 8.5
var cruise_mps := 15.0

var stations: Array = []   # [{dist_m, dwell_s, name}]
var cars: Array = []       # [{body, idx, center_off, door_nodes, step_nodes, door_cols, step_cols, lamp_meshes}]
var _track_node: Node3D = null
var _mats: Dictionary = {}
var _tex_cache: Dictionary = {}
var _shader: Shader = null

var head_dist := 0.0
var travel_dir := 1.0
var run_state := "RUNNING"   # RUNNING | DWELLING | STOPPED
var current_speed := 0.0
var dwell_left := 0.0
var _last_station_idx := -1
var _sim_time := 0.0


static func _make_curve(waypoints: PackedVector3Array, is_closed: bool) -> Curve3D:
	var c := Curve3D.new()
	for p: Vector3 in waypoints:
		c.add_point(p)
	if is_closed and waypoints.size() >= 2 and waypoints[waypoints.size() - 1].distance_to(waypoints[0]) > 0.05:
		c.add_point(waypoints[0])
	c.bake_interval = 1.0
	return c


func _pbr_mat(repo_root: String, fam: String, tint: Vector3, tile_m: float, grey: bool = false, metal: float = 0.25, ns: float = 1.0) -> Material:
	if _shader == null:
		_shader = SwMaterials._build_world_pbr_shader()
	var sm := ShaderMaterial.new()
	sm.shader = _shader
	sm.set_shader_parameter("tile_m", Vector2(tile_m, tile_m))
	sm.set_shader_parameter("colour", tint)
	sm.set_shader_parameter("greyscale_tint", grey)
	sm.set_shader_parameter("source_mean", 0.5)
	sm.set_shader_parameter("metal", metal)
	sm.set_shader_parameter("specular_k", 0.45)
	sm.set_shader_parameter("roughness_lift", 0.04)
	sm.set_shader_parameter("normal_scale", ns)
	sm.set_shader_parameter("macro_var", 0.07)

	if repo_root != "" and fam != "":
		var fdir := repo_root + "/core/materials/library/" + fam
		var mp := fdir + "/meta.json"
		if FileAccess.file_exists(mp):
			var doc: Variant = KData.read_json(mp)
			if doc is Dictionary:
				var maps: Dictionary = (doc as Dictionary).get("maps", {}) as Dictionary
				var ap := fdir + "/" + str(maps.get("map", ""))
				var np := fdir + "/" + str(maps.get("normalMap", ""))
				var rp := fdir + "/" + str(maps.get("roughnessMap", ""))
				if str(maps.get("map", "")) != "" and FileAccess.file_exists(ap):
					var ta := KratorKmat._tex(ap, _tex_cache)
					if ta != null:
						sm.set_shader_parameter("albedo_tex", ta)
						sm.set_shader_parameter("has_albedo", true)
				if str(maps.get("normalMap", "")) != "" and FileAccess.file_exists(np):
					var tn := KratorKmat._tex(np, _tex_cache)
					if tn != null:
						sm.set_shader_parameter("normal_tex", tn)
						sm.set_shader_parameter("has_normal", true)
				if str(maps.get("roughnessMap", "")) != "" and FileAccess.file_exists(rp):
					var tr := KratorKmat._tex(rp, _tex_cache)
					if tr != null:
						sm.set_shader_parameter("rough_tex", tr)
						sm.set_shader_parameter("has_rough", true)
	return sm


func _lamp_mat(col: Color, energy: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col * 0.45
	m.roughness = 0.25
	m.emission_enabled = energy > 0.01
	m.emission = col
	m.emission_energy_multiplier = energy
	return m


func _build_materials(repo_root: String) -> void:
	if not _mats.is_empty():
		return
	_mats["hull_built"] = _pbr_mat(repo_root, "metal.ancient.white", Vector3(0.86, 0.88, 0.90), 2.2, false, 0.35, 0.9)
	_mats["hull_kept"] = _pbr_mat(repo_root, "metal.metal062c", Vector3(0.42, 0.45, 0.41), 2.6, false, 0.50, 1.0)
	_mats["hull_rust"] = _pbr_mat(repo_root, "metal.rust.heavy", Vector3(0.46, 0.32, 0.24), 1.8, false, 0.30, 1.1)
	_mats["bronze_hoop"] = _pbr_mat(repo_root, "metal.bronze", Vector3(0.68, 0.50, 0.28), 1.4, false, 0.78, 0.85)
	_mats["deck_floor"] = _pbr_mat(repo_root, "metal.deck.hangar", Vector3(0.36, 0.38, 0.40), 1.6, false, 0.50, 1.0)
	_mats["track_bed"] = _pbr_mat(repo_root, "concrete.slab", Vector3(0.62, 0.61, 0.58), 3.0, false, 0.0, 1.0)
	_mats["rail_steel"] = _pbr_mat(repo_root, "metal.steel.brushed", Vector3(0.48, 0.50, 0.54), 1.6, false, 0.82, 0.8)

	var glass := StandardMaterial3D.new()
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(0.16, 0.38, 0.48, 0.48)
	glass.metallic = 0.25
	glass.roughness = 0.08
	_mats["glass"] = glass

	_mats["lamp_green"] = _lamp_mat(Color(0.18, 0.95, 0.42), 2.4)
	_mats["lamp_amber"] = _lamp_mat(Color(1.00, 0.64, 0.14), 2.6)
	_mats["lamp_red"] = _lamp_mat(Color(0.95, 0.18, 0.12), 2.2)
	_mats["lamp_cyan"] = _lamp_mat(Color(0.24, 0.90, 0.96), 2.5)
	_mats["lamp_white"] = _lamp_mat(Color(0.98, 0.94, 0.82), 2.2)
	_mats["lamp_off"] = _lamp_mat(Color(0.14, 0.14, 0.15), 0.0)


func _clear_all() -> void:
	for c: Dictionary in cars:
		var b: Node = c.get("body")
		if b != null and is_instance_valid(b):
			if b.get_parent() == self:
				remove_child(b)
			b.free()
	cars.clear()
	if _track_node != null and is_instance_valid(_track_node):
		if _track_node.get_parent() == self:
			remove_child(_track_node)
		_track_node.free()
		_track_node = null


func _skin_key() -> String:
	match state_mode:
		"built":
			return "hull_built"
		"kept":
			return "hull_kept"
		_:
			return "hull_rust"


func _build_car(idx: int, car_count: int) -> Dictionary:
	var body := AnimatableBody3D.new()
	body.name = "LineCar_%d" % idx
	body.sync_to_physics = true
	add_child(body)

	var skin := _skin_key()
	var L := car_length
	var W := car_width
	var H := car_height
	var floor_y := 1.20
	var hw := W * 0.5
	var hl := L * 0.5
	var wt := 0.20

	var B := KBuild.new()
	# Volumetric bogies & central Ancient guideway collector skid (under floor_y = 1.20 m)
	for bz: float in [-bogie_half, bogie_half]:
		B.box("rail_steel", Vector3(0.0, 0.45, bz), Vector3(W * 0.72, 0.72, 2.8), 0.0, true)
	B.box("bronze_hoop", Vector3(0.0, 0.65, 0.0), Vector3(0.85, 0.65, L * 0.78), 0.0, false)

	# Continuous walkable floor deck + ceiling roof slab
	B.box("deck_floor", Vector3(0.0, floor_y - 0.12, 0.0), Vector3(W, 0.24, L), 0.0, true)
	B.box(skin, Vector3(0.0, floor_y + H - 1.05, 0.0), Vector3(W, 0.28, L), 0.0, true)

	# Front (+z) and rear (-z) sealed bulkheads with inter-car gangway portal
	var top_y := floor_y + H - 1.18
	B.wall_openings(skin, Vector2(-hw, hl - wt * 0.5), Vector2(hw, hl - wt * 0.5), floor_y, top_y, wt, [[hw - 0.55, hw + 0.55, 0.0, 2.15]], true)
	B.wall_openings(skin, Vector2(-hw, -hl + wt * 0.5), Vector2(hw, -hl + wt * 0.5), floor_y, top_y, wt, [[hw - 0.55, hw + 0.55, 0.0, 2.15]], true)

	# Side walls along +/- x with wide central passenger/cargo vestibule opening (`u = 10.6..13.4` -> `2.8 m` clear!)
	for side: float in [-1.0, 1.0]:
		var sx := side * (hw - wt * 0.5)
		B.wall_openings(skin, Vector2(sx, -hl), Vector2(sx, hl), floor_y, top_y, wt, [[hl - 1.4, hl + 1.4, 0.0, 2.25]], true)
		# Bronze ribs every 3.6 m along exterior hull + cyan sill strip (when built)
		var rib_z := -hl + 1.2
		while rib_z <= hl - 1.0:
			B.box("bronze_hoop", Vector3(side * (hw + 0.04), (floor_y + top_y) * 0.5, rib_z), Vector3(0.08, top_y - floor_y, 0.16), 0.0, false)
			rib_z += 3.6
		if state_mode == "built":
			B.box("lamp_cyan", Vector3(side * (hw + 0.03), top_y + 0.04, 0.0), Vector3(0.06, 0.10, L * 0.94), 0.0, false)
			B.box("glass", Vector3(side * (hw + 0.02), floor_y + 1.55, -hl * 0.48), Vector3(0.05, 0.72, L * 0.34), 0.0, false)
			B.box("glass", Vector3(side * (hw + 0.02), floor_y + 1.55, hl * 0.48), Vector3(0.05, 0.72, L * 0.34), 0.0, false)

	var hull_root := B.commit(body, _mats, "HullMesh")
	hull_root.owner = null
	# Reparent KBuild volumetric CollisionShape3Ds directly onto the AnimatableBody3D so physics platform motion applies cleanly
	var kbody := hull_root.get_node_or_null("Body")
	if kbody != null:
		for ch: Node in kbody.get_children():
			if ch is CollisionShape3D:
				kbody.remove_child(ch)
				body.add_child(ch)
		hull_root.remove_child(kbody)
		kbody.free()

	# Timed station doors & retractable step plates on +/- X vestibules
	var door_nodes: Array[MeshInstance3D] = []
	var step_nodes: Array[MeshInstance3D] = []
	var door_cols: Array[CollisionShape3D] = []
	var step_cols: Array[CollisionShape3D] = []

	for side: float in [-1.0, 1.0]:
		var door_bx := BoxShape3D.new()
		door_bx.size = Vector3(0.18, 2.20, 2.75)
		var dcol := CollisionShape3D.new()
		dcol.shape = door_bx
		dcol.position = Vector3(side * (hw - 0.10), floor_y + 1.10, 0.0)
		body.add_child(dcol)
		door_cols.append(dcol)

		var dmi := MeshInstance3D.new()
		var dm := BoxMesh.new()
		dm.size = Vector3(0.12, 2.18, 2.72)
		dmi.mesh = dm
		dmi.material_override = _mats["bronze_hoop"]
		dmi.position = Vector3(side * (hw - 0.10), floor_y + 1.10, 0.0)
		dmi.set_meta("side", side)
		body.add_child(dmi)
		door_nodes.append(dmi)

		var step_bx := BoxShape3D.new()
		step_bx.size = Vector3(0.65, 0.14, 2.70)
		var scol := CollisionShape3D.new()
		scol.shape = step_bx
		scol.position = Vector3(side * (hw + 0.25), floor_y - 0.08, 0.0)
		scol.disabled = true
		body.add_child(scol)
		step_cols.append(scol)

		var smi := MeshInstance3D.new()
		var sm := BoxMesh.new()
		sm.size = Vector3(0.62, 0.12, 2.68)
		smi.mesh = sm
		smi.material_override = _mats["deck_floor"]
		smi.position = Vector3(side * (hw + 0.25), floor_y - 0.08, 0.0)
		smi.visible = false
		smi.set_meta("side", side)
		body.add_child(smi)
		step_nodes.append(smi)

	# Tungang Signal Lamps (head / side status lamps on lead/tail & vestibules)
	var lamp_meshes: Array[MeshInstance3D] = []
	var add_lamp := func(pos: Vector3, sz: Vector3, role: String) -> void:
		var lm := MeshInstance3D.new()
		var lbx := BoxMesh.new()
		lbx.size = sz
		lm.mesh = lbx
		lm.position = pos
		lm.set_meta("role", role)
		body.add_child(lm)
		lamp_meshes.append(lm)

	if idx == 0:
		add_lamp.call(Vector3(0.0, floor_y + 1.75, hl + 0.06), Vector3(0.55, 0.34, 0.12), "head")
	if idx == car_count - 1:
		add_lamp.call(Vector3(0.0, floor_y + 1.75, -hl - 0.06), Vector3(0.55, 0.34, 0.12), "tail")
	for side: float in [-1.0, 1.0]:
		add_lamp.call(Vector3(side * (hw + 0.08), floor_y + 2.38, 1.85), Vector3(0.14, 0.24, 0.24), "status")
		add_lamp.call(Vector3(side * (hw + 0.08), floor_y + 2.38, -1.85), Vector3(0.14, 0.24, 0.24), "status")

	return {
		"body": body,
		"idx": idx,
		"center_off": (float(idx) + 0.5) * car_length + float(idx) * car_gap,
		"door_nodes": door_nodes,
		"step_nodes": step_nodes,
		"door_cols": door_cols,
		"step_cols": step_cols,
		"lamp_meshes": lamp_meshes,
	}


## cfg track_offsets: the tracks laid (metres off the curve); track_deck false: rails only, on a bed that already stands
func _build_4track_bed(cfg: Dictionary = {}) -> void:
	if curve == null:
		return
	var L := curve.get_baked_length()
	if L < 4.0:
		return
	var B := KBuild.new()
	var n_seg := clampi(int(round(L / 8.0)), 4, 140)
	# Canonical 4-track guideway offsets (-9.0, -3.0, +3.0, +9.0 m) on 26 m concrete/stone bed
	var track_offsets: Array = cfg.get("track_offsets", [-9.0, -3.0, 3.0, 9.0])
	var deck := bool(cfg.get("track_deck", true))
	for i: int in range(n_seg):
		var d0 := L * float(i) / float(n_seg)
		var d1 := L * float(i + 1) / float(n_seg)
		var p0 := curve.sample_baked(d0)
		var p1 := curve.sample_baked(d1)
		var seg := p1 - p0
		var slen := seg.length()
		if slen < 0.05:
			continue
		var fwd := seg / slen
		var right := fwd.cross(Vector3.UP)
		if right.length_squared() < 1e-6:
			right = Vector3.RIGHT
		else:
			right = right.normalized()
		var up := right.cross(fwd).normalized()
		var xf := Transform3D(Basis(right, up, -fwd), (p0 + p1) * 0.5)
		B.push(xf)
		if deck:
			B.box("track_bed", Vector3(0.0, -0.18, 0.0), Vector3(24.0, 0.36, slen + 0.15), 0.0, true)
		for tx: float in track_offsets:
			B.box("rail_steel", Vector3(tx - 0.72, 0.08, 0.0), Vector3(0.14, 0.18, slen + 0.12), 0.0, false)
			B.box("rail_steel", Vector3(tx + 0.72, 0.08, 0.0), Vector3(0.14, 0.18, slen + 0.12), 0.0, false)
			B.box("bronze_hoop", Vector3(tx, 0.03, 0.0), Vector3(0.24, 0.10, slen + 0.10), 0.0, false)
		B.pop()
	_track_node = B.commit(self, _mats, "FourTrackGuideway")


func setup(cfg: Dictionary) -> void:
	_clear_all()
	_sim_time = 0.0
	_build_materials(str(cfg.get("repo_root", "")))

	closed = bool(cfg.get("closed", false))
	state_mode = str(cfg.get("state", "kept"))
	car_count_check_set(cfg)

	if cfg.get("curve") is Curve3D:
		curve = cfg["curve"] as Curve3D
	elif cfg.has("waypoints"):
		var raw_wp: Variant = cfg["waypoints"]
		var wps := PackedVector3Array()
		if raw_wp is PackedVector3Array:
			wps = raw_wp
		elif raw_wp is Array:
			for p: Variant in raw_wp:
				if p is Vector3:
					wps.append(p as Vector3)
		curve = _make_curve(wps, closed)

	if bool(cfg.get("build_track", false)) and curve != null:
		_build_4track_bed(cfg)

	stations.clear()
	for st: Variant in (cfg.get("stations", []) as Array):
		if st is Dictionary:
			var sd := st as Dictionary
			stations.append({
				"dist_m": float(sd.get("dist_m", 0.0)),
				"dwell_s": maxf(0.2, float(sd.get("dwell_s", 8.0))),
				"name": str(sd.get("name", "Station")),
			})

	var car_count := maxi(1, int(cfg.get("car_count", 3)))
	var total_len := curve.get_baked_length() if curve != null else 0.0
	var default_head := maxf(car_length * float(car_count) + car_gap * float(car_count - 1) + 4.0, float(cfg.get("start_dist_m", 90.0)))
	head_dist = clampf(default_head, 0.0, maxf(total_len, default_head))
	travel_dir = 1.0
	dwell_left = 0.0
	_last_station_idx = -1

	if state_mode in ["derelict", "wreck"]:
		run_state = "STOPPED"
		current_speed = 0.0
	else:
		run_state = "RUNNING"
		current_speed = cruise_mps

	for i: int in range(car_count):
		cars.append(_build_car(i, car_count))

	step(0.0)


func car_count_check_set(cfg: Dictionary) -> void:
	car_length = float(cfg.get("car_length", 24.0))
	car_width = float(cfg.get("car_width", 3.6))
	car_height = float(cfg.get("car_height", 3.8))
	car_gap = float(cfg.get("car_gap", 1.0))
	bogie_half = float(cfg.get("bogie_half", 8.5))
	var default_speed := 22.0 if state_mode == "built" else (0.0 if state_mode in ["derelict", "wreck"] else 15.0)
	cruise_mps = float(cfg.get("cruise_mps", default_speed))


func get_doors_open() -> bool:
	return run_state == "DWELLING"


func step(dt: float) -> void:
	if curve == null or cars.is_empty():
		return
	var total_len := curve.get_baked_length()
	if total_len < 1.0:
		return
	_sim_time += maxf(0.0, dt)

	var train_len := float(cars.size()) * car_length + float(cars.size() - 1) * car_gap
	var min_head := 0.0 if closed else minf(total_len - 1.0, train_len + 2.0)

	if state_mode in ["derelict", "wreck"]:
		run_state = "STOPPED"
		current_speed = 0.0
	elif run_state == "DWELLING":
		current_speed = 0.0
		dwell_left -= dt
		if dwell_left <= 0.0:
			dwell_left = 0.0
			run_state = "RUNNING"
			current_speed = cruise_mps
	elif dt > 0.0:
		run_state = "RUNNING"
		current_speed = cruise_mps
		var d0 := head_dist
		var cand := d0 + cruise_mps * travel_dir * dt
		if closed:
			cand = fposmod(cand, total_len)
		else:
			if cand >= total_len:
				cand = total_len - (cand - total_len)
				travel_dir = -1.0
				_last_station_idx = -1
			elif cand <= min_head:
				cand = min_head + (min_head - cand)
				travel_dir = 1.0
				_last_station_idx = -1

		for si: int in range(stations.size()):
			var sd := float((stations[si] as Dictionary)["dist_m"])
			var crossed := (d0 < sd and cand >= sd) or (d0 > sd and cand <= sd) or absf(cand - sd) < 0.15
			if crossed and si != _last_station_idx:
				cand = sd
				run_state = "DWELLING"
				current_speed = 0.0
				dwell_left = float((stations[si] as Dictionary)["dwell_s"])
				_last_station_idx = si
				break
			elif absf(cand - sd) > 4.0 and si == _last_station_idx:
				_last_station_idx = -1
		head_dist = cand

	var doors_open := get_doors_open()
	var lamp_status_key := "lamp_off"
	var head_key := "lamp_off"
	var tail_key := "lamp_off"
	match state_mode:
		"built":
			lamp_status_key = "lamp_cyan"
			head_key = "lamp_cyan"
			tail_key = "lamp_red"
		"kept":
			lamp_status_key = "lamp_amber" if doors_open else "lamp_green"
			head_key = "lamp_white"
			tail_key = "lamp_red"
		"derelict", "wreck":
			lamp_status_key = "lamp_red"
			head_key = "lamp_red"
			tail_key = "lamp_red"

	# Articulate each car from its front & rear bogies along Curve3D
	for c: Dictionary in cars:
		var idx := int(c["idx"])
		var mid_d := head_dist - float(c["center_off"])
		var df := mid_d + bogie_half
		var db := mid_d - bogie_half
		if closed:
			df = fposmod(df, total_len)
			db = fposmod(db, total_len)
		else:
			df = clampf(df, 0.0, total_len)
			db = clampf(db, 0.0, total_len)

		var pf := curve.sample_baked(df)
		var pb := curve.sample_baked(db)
		var center := (pf + pb) * 0.5
		var fwd := pf - pb
		if fwd.length_squared() < 1e-6:
			fwd = Vector3.FORWARD
		else:
			fwd = fwd.normalized()

		var right := fwd.cross(Vector3.UP)
		if right.length_squared() < 1e-6:
			right = Vector3.RIGHT
		else:
			right = right.normalized()
		var up := right.cross(fwd).normalized()
		var basis := Basis(right, up, -fwd).orthonormalized()

		if state_mode == "wreck":
			var tilt_roll := 0.22 * (1.0 if idx % 2 == 0 else -0.75)
			var tilt_yaw := 0.14 * (-1.0 if idx % 2 == 0 else 0.8)
			basis = (basis * Basis(Vector3.UP, tilt_yaw) * Basis(Vector3.FORWARD, tilt_roll)).orthonormalized()
			center.x += 0.35 * (float(idx % 2) - 0.5)

		var body := c["body"] as AnimatableBody3D
		var xf := Transform3D(basis, center)
		if body.is_inside_tree():
			body.global_transform = xf
		else:
			body.transform = xf

		for dc: CollisionShape3D in (c["door_cols"] as Array):
			dc.disabled = doors_open
		for sc: CollisionShape3D in (c["step_cols"] as Array):
			sc.disabled = not doors_open
		for dm: MeshInstance3D in (c["door_nodes"] as Array):
			var side := float(dm.get_meta("side"))
			dm.position = Vector3(side * (car_width * 0.5 - 0.10), 2.30, 2.55 if doors_open else 0.0)
		for sm: MeshInstance3D in (c["step_nodes"] as Array):
			var side := float(sm.get_meta("side"))
			sm.visible = doors_open
			sm.position = Vector3(side * (car_width * 0.5 + 0.25), 1.12, 0.0)

		for lm: MeshInstance3D in (c["lamp_meshes"] as Array):
			var role := str(lm.get_meta("role"))
			var mkey := lamp_status_key
			if role == "head":
				mkey = head_key
			elif role == "tail":
				mkey = tail_key
			lm.material_override = _mats.get(mkey)


func _physics_process(dt: float) -> void:
	if auto_step:
		step(dt)
