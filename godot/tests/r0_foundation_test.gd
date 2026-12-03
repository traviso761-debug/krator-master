# Automated Verification Suite for R0 Foundation & Shared Tech (`godot/tests/r0_foundation_test.gd`).
# Run headless:
#   Godot_v4.7.2-stable_win64_console.exe --headless --path godot -s res://tests/r0_foundation_test.gd
extends SceneTree

const KmMaterials := preload("res://kimr/km_materials.gd")
const KmArch := preload("res://kimr/km_arch.gd")

const GROUND_SETS := ["xanadu", "rift-floor", "riftrim", "labyrinth"]

var fails := 0
var passed := 0
var _step := 0
var _repo_root := ""
var _km_mats: Dictionary = {}

# Live physics actors & controllers
var _root_node: Node3D = null
var _kiva_walker: CharacterBody3D = null
var _yard_walker: CharacterBody3D = null
var _wc_spline: KratorWatercraftSpline = null
var _wc_walker: CharacterBody3D = null
var _train_spline: KratorLineTrainSpline = null
var _train_walker: CharacterBody3D = null

var _wc_start_pos := Vector3.ZERO
var _wc_saw_dwelling := false
var _wc_saw_resailed := false
var _train_start_pos := Vector3.ZERO
var _train_saw_dwelling := false
var _train_saw_door_open_lamp := false
var _train_saw_departed := false


func ok(name: String, pass_cond: bool, detail: String = "") -> void:
	if pass_cond:
		passed += 1
		print("PASS  " + name + ("  (" + detail + ")" if detail != "" else ""))
	else:
		fails += 1
		print("FAIL  " + name + ("  (" + detail + ")" if detail != "" else ""))


func _audit_colliders(n: Node) -> Dictionary:
	var trimesh := 0
	var volumetric := 0
	var meshes := 0
	var tris := 0
	var nan_verts := 0
	for c: Node in n.find_children("*", "CollisionShape3D", true, false):
		var cs := c as CollisionShape3D
		if cs == null or cs.shape == null:
			continue
		if cs.shape is ConcavePolygonShape3D:
			trimesh += 1
		else:
			volumetric += 1
	for m: Node in n.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		meshes += 1
		for si: int in range(mi.mesh.get_surface_count()):
			var arr := mi.mesh.surface_get_arrays(si)
			if arr.is_empty():
				continue
			var verts: Variant = arr[Mesh.ARRAY_VERTEX]
			if verts is PackedVector3Array:
				var va := verts as PackedVector3Array
				tris += int(va.size() / 3)
				for v: Vector3 in va:
					if not v.is_finite():
						nan_verts += 1
	return {
		"trimesh": trimesh,
		"volumetric": volumetric,
		"meshes": meshes,
		"tris": tris,
		"nan_verts": nan_verts,
	}


func _make_walker(name_s: String, pos: Vector3) -> CharacterBody3D:
	var body := CharacterBody3D.new()
	body.name = name_s
	body.floor_max_angle = deg_to_rad(50.0)
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.34
	cap.height = 1.72
	col.shape = cap
	col.position = Vector3(0.0, 0.86, 0.0)
	body.add_child(col)
	body.position = pos
	_root_node.add_child(body)
	return body


func _initialize() -> void:
	_repo_root = ProjectSettings.globalize_path("res://../").simplify_path().trim_suffix("/")
	_root_node = Node3D.new()
	_root_node.name = "R0TestStage"
	root.add_child(_root_node)

	print("=== R0 Foundation & Shared Tech Verification Suite ===")
	_check_ground_layer_sets()
	_check_south_sim_json()
	_check_kimr_kbuild()
	_setup_splines_and_walkers()


func _check_ground_layer_sets() -> void:
	KratorGroundLayers.clear_set_cache()
	var s4_ok := KratorGroundLayers.ensure_s4()
	ok("global Stage-4 ensure_s4() loads cleanly", s4_ok)

	for sname: String in GROUND_SETS:
		var res := KratorGroundLayers.load_set(sname, false)
		var alb: Variant = res.get("albedo_arr")
		var nr: Variant = res.get("nr_arr")
		var means: PackedVector3Array = res.get("layer_means", PackedVector3Array())
		var tiles: PackedFloat32Array = res.get("tile_ms", PackedFloat32Array())
		var layers: Array = res.get("layers", [])
		var vram := int(res.get("vram_bytes", 0))
		var res_cached := KratorGroundLayers.load_set(sname, false)
		var valid: bool = (
			str(res.get("set", "")) == sname
			and layers.size() == 6
			and alb is Texture2DArray
			and nr is Texture2DArray
			and means.size() == 6
			and tiles.size() == 6
			and vram > 0
			and res_cached.get("albedo_arr") == alb
		)
		ok("ground_layer_set '%s' loads 6 layers into cached Texture2DArray" % sname, valid,
			"layers=%d, vram=%.1f MB" % [layers.size(), float(vram) / (1024.0 * 1024.0)])


func _check_south_sim_json() -> void:
	var raw: Variant = KData.read_json("res://data/sim/south_integration_sim.json")
	var d: Dictionary = raw as Dictionary if raw is Dictionary else {}
	var counts: Dictionary = d.get("counts", {}) as Dictionary
	var tunes: Array = d.get("tunes", []) as Array
	var ledger: Dictionary = d.get("ledger_balance", {}) as Dictionary
	var met: Dictionary = ((d.get("metallurgy", {}) as Dictionary).get("lizardmen", {})) as Dictionary
	var cg: Dictionary = d.get("great_caravan", {}) as Dictionary
	var lz: Dictionary = d.get("lizardmen", {}) as Dictionary

	var valid := (
		str(d.get("format", "")) == "krator-south-sim"
		and tunes.size() == 6
		and int(counts.get("settlements", 0)) >= 360
		and int(counts.get("problems", -1)) == 0
		and bool(ledger.get("balanced", false))
		and str(met.get("alloy", "")) == "calamine_zinc_brass"
		and float(met.get("tin_goodY", -1.0)) == 0.0
		and int(cg.get("leg_count", 0)) > 0
		and (lz.get("settlement_ids", []) as Array).size() == 17
	)
	ok("south_integration_sim.json loads 6 tunes, balanced ledger, calamine_zinc_brass, Great Caravan & Lizardmen",
		valid,
		"settlements=%d, tunes=%d, allotLoads=%d, raids=%d" % [
			int(counts.get("settlements", 0)), tunes.size(),
			int(counts.get("allot_loads", 0)), int(counts.get("raids_completed", 0)),
		])


func _check_kimr_kbuild() -> void:
	_km_mats = KmMaterials.build_all(_repo_root)
	ok("KmMaterials builds all Kimr library world-PBR shaders",
		_km_mats.size() >= 12 and _km_mats.has("adobe") and _km_mats.has("kaolin") and _km_mats.has("shell_dome") and _km_mats.has("bone_ivory"),
		"mats=%d" % _km_mats.size())

	var g_flat := Callable(KmArch.KmArchDefaults, "_flat")
	var g_sloped := func(x: float, z: float) -> float: return 0.12 * sin(x * 0.08) + 0.08 * cos(z * 0.08)

	var pieces: Array = [
		["knob_plinth", KmArch.build_knob_plinth({"x": -40.0, "z": 0.0, "yaw": 0.2, "rx": 14.0, "rz": 12.0}, _km_mats, _root_node, g_sloped)],
		["clan_house_v0", KmArch.build_clan_house({"x": -80.0, "z": 0.0, "v": 0}, _km_mats, _root_node, g_flat)],
		["clan_house_v1", KmArch.build_clan_house({"x": 0.0, "z": 0.0, "v": 1}, _km_mats, _root_node, g_flat)],
		["clan_house_v2", KmArch.build_clan_house({"x": -80.0, "z": -50.0, "v": 2}, _km_mats, _root_node, g_flat)],
		["round_kiva", KmArch.build_round_kiva({"x": 40.0, "z": 0.0, "radius": 4.6}, _km_mats, _root_node, g_flat)],
		["tusk_pen", KmArch.build_tusk_pen({"x": 80.0, "z": 0.0}, _km_mats, _root_node, g_flat)],
		["great_house", KmArch.build_great_house({"x": 0.0, "z": -60.0}, _km_mats, _root_node, g_sloped)],
	]

	for entry: Array in pieces:
		var nm := str(entry[0])
		var nd := entry[1] as Node3D
		var aud := _audit_colliders(nd)
		var keep_out_ok := nd != null and nd.has_meta("keep_out")
		ok("kimr piece '%s' built with volumetric colliders only (0 trimesh, finite tris)" % nm,
			keep_out_ok and int(aud["trimesh"]) == 0 and int(aud["volumetric"]) > 0 and int(aud["tris"]) > 50 and int(aud["nan_verts"]) == 0,
			"volumetric=%d, trimesh=%d, tris=%d" % [int(aud["volumetric"]), int(aud["trimesh"]), int(aud["tris"])])

	# Hollow Kiva & Clan House yard walkers
	_kiva_walker = _make_walker("KivaWalker", Vector3(40.0, 0.30, -1.6))
	_yard_walker = _make_walker("YardWalker", Vector3(0.0, 0.45, 2.5))


func _setup_splines_and_walkers() -> void:
	# 1. Watercraft Spline (closed lake loop + quay stop + Dalab sail barge + Lizardman reed barge)
	_wc_spline = KratorWatercraftSpline.new()
	_wc_spline.name = "WatercraftSplineTest"
	_wc_spline.auto_step = false
	_root_node.add_child(_wc_spline)

	var wc_pts := PackedVector3Array([
		Vector3(160.0, 0.0, -40.0),
		Vector3(210.0, 0.0, -40.0),
		Vector3(240.0, 0.0, 0.0),
		Vector3(210.0, 0.0, 40.0),
		Vector3(160.0, 0.0, 40.0),
		Vector3(135.0, 0.0, 0.0),
	])
	_wc_spline.setup({
		"waypoints": wc_pts,
		"closed": true,
		"water_y": 0.0,
		"vessels": [
			{
				"id": "barge_dalab",
				"hull_id": "dalab_ledge_sail_barge",
				"speed_mps": 6.0,
				"start_dist": 0.0,
				"quay_stops": [{"dist_m": 12.0, "dwell_s": 0.8, "name": "TestQuay"}],
				"deck_size": Vector3(3.2, 0.25, 8.0),
				"deck_y": 0.45,
			},
			{
				"id": "reed_liz",
				"hull_id": "liz_eleven_rib_reed_barge",
				"speed_mps": 4.5,
				"start_dist": 85.0,
				"quay_stops": [],
			},
		],
	})

	var wc_aud := _audit_colliders(_wc_spline)
	var b0 := (_wc_spline.vessels[0] as Dictionary)["body"] as AnimatableBody3D
	ok("KratorWatercraftSpline builds both cultural hulls with volumetric deck colliders & 0 trimesh",
		_wc_spline.vessels.size() == 2 and int(wc_aud["trimesh"]) == 0 and int(wc_aud["volumetric"]) >= 2 and b0.sync_to_physics,
		"vessels=%d, volumetric=%d, trimesh=%d" % [_wc_spline.vessels.size(), int(wc_aud["volumetric"]), int(wc_aud["trimesh"])])

	var deck_world := b0.transform * Vector3(0.0, 0.62, 0.0)
	_wc_walker = _make_walker("WatercraftWalker", deck_world)
	_wc_start_pos = deck_world

	# 2. Rift Line Train Spline (curved 700 m track, 3-car kept consist at 15 m/s, station at dist 115 m)
	var line_wps := PackedVector3Array([
		Vector3(-250.0, 0.0, 120.0),
		Vector3(-50.0, 0.0, 120.0),
		Vector3(120.0, 0.0, 145.0),
		Vector3(280.0, 0.0, 200.0),
		Vector3(440.0, 0.0, 280.0),
	])
	_train_spline = KratorLineTrainSpline.new()
	_train_spline.name = "LineTrainSplineTest"
	_train_spline.auto_step = false
	_root_node.add_child(_train_spline)
	_train_spline.setup({
		"repo_root": _repo_root,
		"waypoints": line_wps,
		"closed": false,
		"state": "kept",
		"car_count": 3,
		"cruise_mps": 15.0,
		"start_dist_m": 88.0,
		"build_track": true,
		"stations": [{"dist_m": 115.0, "dwell_s": 0.9, "name": "TestHalt"}],
	})

	var tr_aud := _audit_colliders(_train_spline)
	var c0 := (_train_spline.cars[0] as Dictionary)["body"] as AnimatableBody3D
	ok("KratorLineTrainSpline builds 3-car 24x3.6m kept consist & 4-track bed with 0 trimesh colliders",
		_train_spline.cars.size() == 3 and _train_spline.car_length == 24.0 and _train_spline.car_width == 3.6
		and _train_spline.cruise_mps == 15.0 and int(tr_aud["trimesh"]) == 0 and int(tr_aud["volumetric"]) > 10,
		"cars=%d, volumetric=%d, trimesh=%d, tris=%d" % [_train_spline.cars.size(), int(tr_aud["volumetric"]), int(tr_aud["trimesh"]), int(tr_aud["tris"])])

	# Verify built / derelict / wreck variants instantiate cleanly
	for st: String in ["built", "derelict", "wreck"]:
		var tmp := KratorLineTrainSpline.new()
		tmp.auto_step = false
		_root_node.add_child(tmp)
		tmp.setup({
			"repo_root": _repo_root,
			"waypoints": line_wps,
			"state": st,
			"car_count": 1,
			"start_dist_m": 60.0,
		})
		var sa := _audit_colliders(tmp)
		var expected_spd := 22.0 if st == "built" else 0.0
		ok("KratorLineTrainSpline state '%s' instantiates cleanly (0 trimesh, speed=%.1f)" % [st, tmp.current_speed],
			int(sa["trimesh"]) == 0 and absf(tmp.current_speed - expected_spd) < 0.05 and tmp.cars.size() == 1)
		_root_node.remove_child(tmp)
		tmp.free()

	var train_world := c0.transform * Vector3(0.0, 1.32, 0.0)
	_train_walker = _make_walker("TrainWalker", train_world)
	_train_start_pos = train_world


func _lamp_color_of(train: KratorLineTrainSpline) -> Color:
	var c0: Dictionary = train.cars[0] as Dictionary
	for lm: MeshInstance3D in (c0["lamp_meshes"] as Array):
		if str(lm.get_meta("role")) == "status":
			var m := lm.material_override as StandardMaterial3D
			if m != null:
				return m.emission
	return Color.BLACK


func _step_walker(w: CharacterBody3D, horiz_vel: Vector3, dt: float) -> void:
	if w == null:
		return
	w.velocity.x = horiz_vel.x
	w.velocity.z = horiz_vel.z
	if w.is_on_floor():
		w.velocity.y = 0.0
	else:
		w.velocity.y -= 18.0 * dt
	w.move_and_slide()


func _physics_process(_dt: float) -> bool:
	var dt := 1.0 / 30.0
	_step += 1

	# Advance deterministic spline controllers first, then physics walkers
	_wc_spline.step(dt)
	_train_spline.step(dt)

	var v0_state := str((_wc_spline.vessels[0] as Dictionary)["state"])
	if v0_state == "DWELLING":
		_wc_saw_dwelling = true
	elif _wc_saw_dwelling and v0_state == "SAILING":
		_wc_saw_resailed = true

	if _train_spline.run_state == "DWELLING":
		_train_saw_dwelling = true
		var col := _lamp_color_of(_train_spline)
		if _train_spline.get_doors_open() and col.r > 0.8 and col.g > 0.45:
			_train_saw_door_open_lamp = true
	elif _train_saw_dwelling and _train_spline.run_state == "RUNNING":
		_train_saw_departed = true

	# Walk KivaWalker outward toward wall after settling 10 ticks
	var kiva_vel := Vector3.ZERO if _step <= 10 else Vector3(4.0, 0.0, 0.0)
	_step_walker(_kiva_walker, kiva_vel, dt)
	_step_walker(_yard_walker, Vector3.ZERO, dt)
	_step_walker(_wc_walker, Vector3.ZERO, dt)
	_step_walker(_train_walker, Vector3.ZERO, dt)

	# Run ~145 physics steps (~4.8 s simulated time) to cover SAILING -> DWELLING -> SAILING and RUNNING -> DWELLING -> RUNNING
	if _step < 145:
		return false

	# Final Assertions
	var kiva_local := _kiva_walker.global_position - Vector3(40.0, 0.0, 0.0)
	var kiva_r := Vector2(kiva_local.x, kiva_local.z).length()
	ok("round_kiva hollow interior accepts walker and inner drum wall stops outward walk",
		_kiva_walker.global_position.y > -0.1 and _kiva_walker.global_position.y < 1.2 and kiva_r < 4.5,
		"kiva_r=%.2f m, y=%.2f" % [kiva_r, _kiva_walker.global_position.y])

	ok("clan_house courtyard earth_floor supports walker",
		_yard_walker.is_on_floor() and _yard_walker.global_position.y >= 0.0 and _yard_walker.global_position.y < 0.6,
		"on_floor=%s, y=%.2f" % [str(_yard_walker.is_on_floor()), _yard_walker.global_position.y])

	var wc_disp := Vector2(_wc_walker.global_position.x - _wc_start_pos.x, _wc_walker.global_position.z - _wc_start_pos.z).length()
	ok("watercraft spline transitions SAILING -> DWELLING -> SAILING and carries walker on deck",
		_wc_saw_dwelling and _wc_saw_resailed and wc_disp > 5.0 and _wc_walker.global_position.y > -0.5,
		"dwell=%s, resail=%s, walker_disp=%.2f m" % [str(_wc_saw_dwelling), str(_wc_saw_resailed), wc_disp])

	var tr_disp := Vector2(_train_walker.global_position.x - _train_start_pos.x, _train_walker.global_position.z - _train_start_pos.z).length()
	ok("Rift-Line train transitions RUNNING -> DWELLING (open doors, amber lamp) -> RUNNING and carries walker",
		_train_saw_dwelling and _train_saw_door_open_lamp and _train_saw_departed and not _train_spline.get_doors_open() and tr_disp > 10.0,
		"dwell=%s, open_amber=%s, depart=%s, walker_disp=%.2f m" % [
			str(_train_saw_dwelling), str(_train_saw_door_open_lamp), str(_train_saw_departed), tr_disp
		])

	print("-----------------------------------------------------------------------")
	print("R0 Foundation Summary: %d passed, %d failed" % [passed, fails])
	_root_node.free()
	RideCars.clear_watercraft_cache()
	quit(1 if fails > 0 else 0)
	return true
