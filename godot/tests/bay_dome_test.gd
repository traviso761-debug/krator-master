extends SceneTree
## Headless Verification & Walkability Suite for The Pleasure Dome of the Bay (Pass 1)
## Runs under tools/harness.py lock --lane auto --stall 5 -- godot --headless --path godot -s res://tests/bay_dome_test.gd
## Verifies:
##   1. Scene instantiation & zero missing PBR textures;
##   2. Zero trimesh colliders (ConcavePolygonShape3D == 0), solid volumetric colliders > 200;
##   3. Structural invariants (barge, doors, flywheels, lighting budget <= 10 shadow casters, zero night fog emission);
##   4. Real CharacterBody3D physics walkability across the entire multi-level journey:
##      Ghat -> Water-Stair -> Mid-Landing -> Forecourt -> Tea Pavilion -> Water-Bridge -> East Baradari
##      -> Stepped Podium -> Checkered Portal -> Grand Rotunda -> West Sweeping Stair -> Upper Ring Gallery
##      -> North Undercroft Descent Stair -> Submerged Grotto -> Oil-Dynamo Room -> Royal Feast Servery!
##   5. Sky-coupled Day (15.5) vs Night (22.4) electrification ramp & lighting telemetry.

const Plan := preload("res://bay_dome/bd_plan.gd")

var _scene: Node3D = null
var _passed := 0
var _failed := 0
var _frame := 0
var _done := false


func _ok(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
		print("  [PASS] ", msg)
	else:
		_failed += 1
		printerr("  [FAIL] ", msg)


func _initialize() -> void:
	print("=== Pleasure Dome of the Bay — Pass 2 Headless Verification ===")
	var ps := load("res://bay_dome.tscn") as PackedScene
	_ok(ps != null, "Load res://bay_dome.tscn")
	if ps == null:
		_finish()
		return
	_scene = ps.instantiate() as Node3D
	_ok(_scene != null, "Instantiate bay_dome scene")
	root.add_child(_scene)


func _physics_process(_dt: float) -> bool:
	if _done:
		return true
	_frame += 1
	if _frame == 4:
		_run_all_checks()
		_finish()
		return true
	return false


func _run_all_checks() -> void:
	if _scene == null:
		return

	# 1. Build stats & zero missing textures
	var st: Dictionary = _scene.get("build_stats")
	print("  Stats: ", st)
	_ok(int(st.get("tris", 0)) > 50000, "Substantial architectural geometry (%d tris)" % int(st.get("tris", 0)))
	_ok(int(st.get("meshes", 0)) > 20, "Zone meshes created (%d meshes)" % int(st.get("meshes", 0)))
	_ok(int(st.get("parts", 0)) > 50, "MultiMesh instanced parts built (%d instances)" % int(st.get("parts", 0)))
	_ok(int(st.get("missing_textures", 99)) == 0, "Zero missing PBR library textures (missing=%d)" % int(st.get("missing_textures", -1)))
	_ok(int(st.get("shadow_lights", 99)) <= 10, "Shadow-casting light budget disciplined (%d <= 10)" % int(st.get("shadow_lights", -1)))

	# 2. Collider audit: strictly ZERO trimesh colliders (ConcavePolygonShape3D), rich volumetric shapes!
	var n_trimesh := 0
	var n_vol := 0
	var n_hm := 0
	var stack: Array = [_scene]
	while not stack.is_empty():
		var nd: Node = stack.pop_back()
		if nd is CollisionShape3D:
			var shp := (nd as CollisionShape3D).shape
			if shp is ConcavePolygonShape3D:
				n_trimesh += 1
			elif shp is HeightMapShape3D:
				n_hm += 1
			elif shp != null:
				n_vol += 1
		for ch in nd.get_children():
			stack.append(ch)
	_ok(n_trimesh == 0, "Zero trimesh colliders (found %d)" % n_trimesh)
	_ok(n_vol >= 200, "Rich volumetric colliders built (%d box/cyl/hull shapes, %d heightmap)" % [n_vol, n_hm])

	# 3. Key animated & interactive scene elements exist
	_ok(_scene.get("_barge") != null, "Sultan's Royal Barge instantiated")
	_ok(_scene.get("_door_l") != null and _scene.get("_door_r") != null, "Interactive Checkered Portal grille doors present")
	_ok((_scene.get("_flywheels") as Array).size() == 2, "Twin animated Oil-Dynamo brass flywheels built")

	# 4. Day vs Night electrification, Probe_Rotunda bounds, UI show_pill & zero-night-fog-wash audit
	var sky: Node3D = _scene.get("sky")
	_ok(sky != null, "KratorSky present")
	if sky != null:
		sky.set("hour", 15.5)
		sky.call("_update")
		_scene.call("_sync_electrification", true)
		var nw_day := float(_scene.call("get_night_weight"))
		var env: Environment = sky.get("env")
		_ok(nw_day < 0.08, "Daylight hour=15.5 gives low night_w (%.3f)" % nw_day)
		_ok(env != null and absf(env.volumetric_fog_emission_energy) < 1e-5, "Zero volumetric_fog_emission_energy by day")

		# Verify ALL above-ground electric lights are completely OFF at night_w == 0.0 (zero daylight orange bleed!)
		var lights_obj: Object = _scene.get("lights")
		var mats_obj: Object = _scene.get("mats")
		if lights_obj != null:
			lights_obj.call("update_night", 0.0)
			var ag_lights: Array = lights_obj.call("get_above_ground_lights")
			var lit_in_day := 0
			for al: OmniLight3D in ag_lights:
				if al.light_energy > 0.001 or al.visible:
					lit_in_day += 1
			_ok(ag_lights.size() >= 15 and lit_in_day == 0, "All %d above-ground electric lights strictly OFF at night_w=0.0 (lit=%d)" % [ag_lights.size(), lit_in_day])
		if mats_obj != null:
			mats_obj.call("set_night", 0.0)
			var day_lamp_max := 0.0
			for lk: String in ["lamp.amber", "lamp.crys", "lamp.beacon", "lamp.cyan"]:
				var sm := mats_obj.call("mat", lk) as ShaderMaterial
				if sm != null:
					day_lamp_max = maxf(day_lamp_max, float(sm.get_shader_parameter("energy")))
			_ok(day_lamp_max < 0.001, "All above-ground lamp glass emissions strictly 0.0 at night_w=0.0 (max=%.4f)" % day_lamp_max)

		# Verify Probe_Rotunda covers full dome height past oculus and stays inside R_ROTUNDA_IN (zero cutoff ring or exterior bleed!)
		var rp_rot := _scene.find_child("Probe_Rotunda", true, false) as ReflectionProbe
		_ok(rp_rot != null and not rp_rot.interior and (rp_rot.position.y + rp_rot.size.y * 0.5) > Plan.Y_OCULUS and (rp_rot.size.x * 0.5) < Plan.R_ROTUNDA_IN,
			"Probe_Rotunda spans past oculus (top=%.1f > %.1f) and stays inside drum (half_w=%.1f < %.1f)" % [
				(rp_rot.position.y + rp_rot.size.y * 0.5) if rp_rot else 0.0, Plan.Y_OCULUS,
				(rp_rot.size.x * 0.5) if rp_rot else 99.0, Plan.R_ROTUNDA_IN
			])

		# Verify structural inner black column colonnade aligns directly under Upper Ring Gallery (zero floating inner-ring arches!)
		_ok(absf(Plan.R_INNER_COLS - Plan.R_GALLERY_IN) <= 0.35,
			"Inner 8-column colonnade (R=%.2f) directly carries Upper Ring Gallery (R=%.2f)" % [Plan.R_INNER_COLS, Plan.R_GALLERY_IN])

		# Verify batch mode hides the "UI (H)" restore pill cleanly!
		var ui_obj: Variant = _scene.get("ui")
		if ui_obj != null:
			_scene.set("_batch_jobs", [{"hour": 15.5, "hide_ui": true, "eye": [0.0, 12.0, 30.0], "at": [0.0, 12.0, 0.0], "wait": 999}])
			_scene.set("_batch_i", -1)
			_scene.call("_next_batch_job")
			var pill: Variant = ui_obj.get("show_pill")
			_ok(pill != null and not bool(pill.get("visible")), "Batch mode hide_ui=true hides 'UI (H)' show_pill cleanly")
			_scene.set("_batch_jobs", [])
			_scene.set("_batch_i", -1)

		sky.set("hour", 22.4)
		sky.call("_update")
		_scene.call("_sync_electrification", true)
		var nw_night := float(_scene.call("get_night_weight"))
		var l_chand := _scene.find_child("L_ChandelierMain", true, false) as OmniLight3D
		var l_dome := _scene.find_child("L_DomeUplight", true, false) as OmniLight3D
		_ok(nw_night > 0.85, "Night hour=22.4 gives full night_w (%.3f)" % nw_night)
		_ok(l_chand != null and l_chand.light_energy > 6.5, "Chandelier ramps brightly at night (energy=%.2f)" % (l_chand.light_energy if l_chand else 0.0))
		_ok(l_dome != null and l_dome.light_energy > 6.5, "Dome sky-glow uplight ramps brightly at night (energy=%.2f)" % (l_dome.light_energy if l_dome else 0.0))
		_ok(env != null and absf(env.volumetric_fog_emission_energy) < 1e-5, "Zero volumetric_fog_emission_energy at night")

	# 5. Real CharacterBody3D Walkability & Multi-Level Floor Support Audit
	var walker: CharacterBody3D = _scene.get("walker")
	_ok(walker != null, "CharacterBody3D walker present")
	if walker != null:
		# Check standing support at every key elevation & zone
		var checkpoints := [
			["Royal Landing Ghat", Vector3(0.0, Plan.Y_GHAT + 0.3, 69.0), Plan.Y_GHAT, 0.35],
			["Mid-Belvedere Landing", Vector3(5.5, Plan.Y_MID_LANDING + 0.3, 53.5), Plan.Y_MID_LANDING, 0.35],
			["South Ceremonial Forecourt", Vector3(0.0, Plan.Y_PLAZA + 0.3, 35.0), Plan.Y_PLAZA, 0.35],
			["West Tea Pavilion Floor", Vector3(-42.0, Plan.Y_PAVILION + 0.3, 14.5), Plan.Y_PAVILION, 0.35],
			["East Water-Bridge Crest", Vector3(31.5, Plan.Y_PLAZA + 1.3, 12.0), Plan.Y_PLAZA + 0.92, 0.35],
			["East Musicians Baradari", Vector3(44.0, Plan.Y_PAVILION + 0.3, 15.0), Plan.Y_PAVILION, 0.35],
			["Peristyle Deck South", Vector3(0.0, Plan.Y_PODIUM + 0.3, 21.5), Plan.Y_PODIUM, 0.35],
			["Checkered Portal Threshold", Vector3(0.0, Plan.Y_PODIUM + 0.3, 17.2), Plan.Y_PODIUM, 0.35],
			["Grand Rotunda Floor", Vector3(0.0, Plan.Y_PODIUM + 0.3, 12.4), Plan.Y_PODIUM, 0.45],
			["Upper Ring Gallery South Walkway", Vector3(2.2, Plan.Y_GALLERY + 0.3, 12.1), Plan.Y_GALLERY, 0.35],
			["Upper Ring Gallery North Walkway", Vector3(-2.2, Plan.Y_GALLERY + 0.3, -12.1), Plan.Y_GALLERY, 0.35],
			["Submerged Grotto West Ledge", Vector3(-6.2, Plan.Y_UNDERCROFT + 0.3, -6.0), Plan.Y_UNDERCROFT, 0.35],
			["Sultan Oil-Dynamo Room", Vector3(-13.2, Plan.Y_UNDERCROFT + 0.3, 1.5), Plan.Y_UNDERCROFT, 0.35],
			["Royal Feast Servery", Vector3(13.2, Plan.Y_UNDERCROFT + 0.3, 1.5), Plan.Y_UNDERCROFT, 0.35],
		]
		for cp: Array in checkpoints:
			var nm: String = cp[0]
			var p0: Vector3 = cp[1]
			var exp_y: float = cp[2]
			var tol: float = cp[3]
			var landed := _settle_walker(walker, p0)
			_ok(landed.y >= exp_y - tol and landed.y <= exp_y + tol, "Stand check %s (y=%.2f, expected %.2f)" % [nm, landed.y, exp_y])

		# Drive real continuous CharacterBody3D walks across key vertical transitions & thresholds!
		# Walk A: Ghat (5.5, 66.5) up Lower Water-Stair -> Mid-Landing -> Upper Water-Stair -> Plaza (5.5, 40.0)
		var end_a := _drive_walk(walker, Vector3(5.5, Plan.Y_GHAT + 0.15, 66.5), [Vector3(5.5, Plan.Y_MID_LANDING, 53.5), Vector3(5.5, Plan.Y_PLAZA, 39.5)])
		_ok(end_a.z < 41.5 and end_a.y > Plan.Y_PLAZA - 0.35, "Continuous walk Ghat -> Grand Water-Stair -> Plaza (end=%s)" % str(end_a))

		# Walk B: Forecourt (0, 30.5) up Great Podium -> Peristyle -> Checkered Portal -> inside Grand Rotunda (0, 11.5)
		var end_b := _drive_walk(walker, Vector3(0.0, Plan.Y_PLAZA + 0.15, 30.5), [Vector3(0.0, Plan.Y_PODIUM, 22.0), Vector3(0.0, Plan.Y_PODIUM, 11.5)])
		_ok(end_b.z < 13.0 and absf(end_b.y - Plan.Y_PODIUM) < 0.45, "Continuous walk Forecourt -> Podium -> Checkered Portal -> Rotunda (end=%s)" % str(end_b))

		# Walk C: East Water-Bridge crossing Plaza (26.0, 12.0) -> Bridge Crest (31.5, 12.0) -> East Baradari (40.5, 12.0)
		var end_c := _drive_walk(walker, Vector3(26.0, Plan.Y_PLAZA + 0.15, 12.0), [Vector3(31.5, Plan.Y_PLAZA + 1.0, 12.0), Vector3(40.5, Plan.Y_PAVILION, 12.0)])
		_ok(end_c.x > 38.5 and end_c.y > Plan.Y_PLAZA - 0.25, "Continuous walk across East Water-Bridge -> Baradari (end=%s)" % str(end_c))

		# Walk D: West Sweeping Stair inside Rotunda (a=124 deg -> a=214 deg, R=13.0 m) climbing Y_PODIUM (+9.05) -> Y_GALLERY (+17.05)!
		var st_wps: Array = []
		for s in range(1, 9):
			var a := deg_to_rad(lerpf(126.0, 220.0, float(s) / 8.0))
			st_wps.append(Vector3(cos(a) * 13.05, lerpf(Plan.Y_PODIUM, Plan.Y_GALLERY, float(s) / 8.0), sin(a) * 13.05))
		var a0 := deg_to_rad(124.0)
		var end_d := _drive_walk(walker, Vector3(cos(a0) * 13.05, Plan.Y_PODIUM + 0.15, sin(a0) * 13.05), st_wps)
		_ok(end_d.y > Plan.Y_GALLERY - 0.45, "Continuous climb up West Sweeping Stair -> Upper Ring Gallery (end=%s)" % str(end_d))

		# Walk E: North-West Undercroft Descent Stair (-13.5, -39.0, +7.05) -> Undercroft Vestibule -> Oil-Dynamo Room (-13.5, -4.0, +1.05)!
		var end_e := _drive_walk(walker, Vector3(-13.5, Plan.Y_PLAZA + 0.15, -39.0), [Vector3(-13.5, Plan.Y_UNDERCROFT, -22.0), Vector3(-13.5, Plan.Y_UNDERCROFT, -4.0)])
		_ok(end_e.z > -10.0 and absf(end_e.y - Plan.Y_UNDERCROFT) < 0.40, "Continuous walk North Belvedere -> Descent Stair -> Oil-Dynamo Room (end=%s)" % str(end_e))

		# Walk F: Oil-Dynamo Room (-13.0, -8.0) -> Grotto Archway -> Submerged Banquet Grotto West Ledge (-6.5, -8.0)!
		var end_f := _drive_walk(walker, Vector3(-13.0, Plan.Y_UNDERCROFT + 0.15, -8.0), [Vector3(-6.5, Plan.Y_UNDERCROFT, -8.0)])
		_ok(end_f.x > -7.5 and absf(end_f.y - Plan.Y_UNDERCROFT) < 0.40, "Continuous walk Oil-Dynamo Room -> Vaulted Arch -> Submerged Grotto (end=%s)" % str(end_f))


func _settle_walker(w: CharacterBody3D, pos: Vector3) -> Vector3:
	w.global_position = pos
	w.velocity = Vector3.ZERO
	for _i in 35:
		w.velocity = Vector3(0.0, -9.8, 0.0)
		w.move_and_slide()
		if w.is_on_floor():
			break
	return w.global_position


func _drive_walk(w: CharacterBody3D, start: Vector3, waypoints: Array) -> Vector3:
	_settle_walker(w, start)
	var dt := 1.0 / 60.0
	for wp_v: Variant in waypoints:
		var wp: Vector3 = wp_v
		for _step in 420:
			var d := Vector2(wp.x - w.global_position.x, wp.z - w.global_position.z)
			if d.length() < 0.75:
				break
			var dir := d.normalized()
			var vy := -1.5 if w.is_on_floor() else maxf(w.velocity.y - 22.0 * dt, -18.0)
			w.velocity = Vector3(dir.x * 5.2, vy, dir.y * 5.2)
			w.move_and_slide()
	return w.global_position


func _finish() -> void:
	_done = true
	print("=== Result: %d passed, %d failed ===" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
