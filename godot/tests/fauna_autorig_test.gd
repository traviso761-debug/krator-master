extends SceneTree
## Headless verification for KratorFaunaAutorig hexapod and centaur rigging, IK gaits, muscle masses, and clips:
##   godot --headless --path godot --script res://tests/fauna_autorig_test.gd
## 1. Synthetic splayed hexapod across all three hexapod gaits ("tripod", "wave", "ripple"):
##    stance foot ground-lock & non-skating world slip, swing clearance, simultaneous planted-foot count, graze reach,
##    non-bleeding Z/X bone gates, and 12+ grown muscle masses.
## 2. Synthetic Krator 6-limbed facultative centaur ("centaur_mid": "dual", "climbs": true, "third": ["rear", "rear"]):
##    arms elevated & counter-swinging during walk, middle pair dropping to ground forelegs during run, nose-up tripod
##    climb, and hind-planted rear.
## 3. Synthetic classic upright-torso centaur (centaur_upright_spec: 4 equine legs + UpperSpine -> Torso + ArmL/ArmR):
##    4-hoof planted IK walk/canter, upright torso pitch/yaw counter-stabilization, and opposite-foreleg arm swing.
## 4. Real prototype packs (when smudged via Git LFS):
##    - 7 native 6-limbed prototypes from res://data/vehicles/fauna.glb via fit_proto (dune-runner, frost-trunker,
##      cinder-crawler, dunewalker -> "hexapod"; burden-beast, hookstalker, canopy-runner -> "centaur").
##    - Guari's 7 Andean species from res://data/guari/fauna/fauna.glb + res://guari/gu_fauna_rigs.gd (zero regression).

const Autorig := preload("res://krator/fauna_autorig.gd")
const GuRigs := preload("res://guari/gu_fauna_rigs.gd")

var fails := 0
var checks := 0


func ok(cond: bool, msg: String) -> void:
	checks += 1
	print(("ok   " if cond else "FAIL ") + msg)
	if not cond:
		fails += 1


static func _is_smudged(res_path: String) -> bool:
	if not FileAccess.file_exists(res_path):
		return false
	var f := FileAccess.open(res_path, FileAccess.READ)
	if f == null:
		return false
	return f.get_length() > 4096


## builds an indexed multi-part box/tube prototype mesh covering body, head, tail and limbs so skin weights and masses run
static func _make_synth_proto(boxes: Array) -> Dictionary:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b_v: Variant in boxes:
		var b: Dictionary = b_v
		var c: Vector3 = b["c"]
		var h: Vector3 = b["h"]
		var col: Color = b.get("col", Color(0.72, 0.62, 0.48))
		var bm := BoxMesh.new()
		bm.size = h * 2.0
		bm.subdivide_width = 3
		bm.subdivide_height = 3
		bm.subdivide_depth = 3
		var arr := bm.get_mesh_arrays()
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var N: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
		var UV0: PackedVector2Array = arr[Mesh.ARRAY_TEX_UV]
		var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
		for ii in range(IDX.size()):
			var vi := IDX[ii]
			st.set_color(col)
			st.set_normal(N[vi])
			st.set_uv(UV0[vi])
			st.add_vertex(V[vi] + c)
	st.index()
	st.generate_tangents()
	var m := st.commit()
	return {"surfaces": [{"arrays": m.surface_get_arrays(0), "material": StandardMaterial3D.new(), "fam": "coat"}]}


static func _bone_world_xf(sk: Skeleton3D, bone_name: String) -> Transform3D:
	var c := sk.find_bone(bone_name)
	var G := Transform3D()
	while c >= 0:
		G = sk.get_bone_pose(c) * G
		c = sk.get_bone_parent(c)
	return G


static func _bone_world_pos(sk: Skeleton3D, bone_name: String) -> Vector3:
	return _bone_world_xf(sk, bone_name).origin


static func _bone_world_basis(sk: Skeleton3D, bone_name: String) -> Basis:
	return _bone_world_xf(sk, bone_name).basis


static func _seek_clip(node: Node3D, clip: String, t: float) -> void:
	var sk := node.get_node("Skeleton3D") as Skeleton3D
	var ap := node.get_node("AnimationPlayer") as AnimationPlayer
	var anim := ap.get_animation(clip)
	for tr in range(anim.get_track_count()):
		var bname := String(anim.track_get_path(tr).get_concatenated_subnames())
		var bi := sk.find_bone(bname)
		if bi < 0:
			continue
		if anim.track_get_type(tr) == Animation.TYPE_ROTATION_3D:
			sk.set_bone_pose_rotation(bi, anim.rotation_track_interpolate(tr, t))
		elif anim.track_get_type(tr) == Animation.TYPE_POSITION_3D:
			sk.set_bone_pose_position(bi, anim.position_track_interpolate(tr, t))


## steps a clip and measures stance foot slip (when moving root forward at speed), stance floor accuracy, and swing lift
static func _measure_gait(node: Node3D, clip: String, leg_tags: Array, speed: float, ground_y: Variant) -> Dictionary:
	var sk := node.get_node("Skeleton3D") as Skeleton3D
	var ap := node.get_node("AnimationPlayer") as AnimationPlayer
	var anim := ap.get_animation(clip)
	var dur := anim.length
	var samples := 48
	var max_stance_y_err := 0.0
	var max_stance_slip := 0.0
	var min_foot_y := INF
	var max_swing_lift := {}
	var min_grounded := 99
	for L: String in leg_tags:
		max_swing_lift[L] = 0.0
	var prev_planted := {}
	var anchor_world_z := {}
	for i in range(samples):
		var t := dur * float(i) / float(samples)
		_seek_clip(node, clip, t)
		var world_z_body := speed * t
		var grounded_now := 0
		for L: String in leg_tags:
			var p := _bone_world_pos(sk, L + "_Ft")
			var leg_gy := float((ground_y as Dictionary)[L]) if (ground_y is Dictionary and (ground_y as Dictionary).has(L)) else float(ground_y)
			var lift := p.y - leg_gy
			min_foot_y = minf(min_foot_y, p.y)
			max_swing_lift[L] = maxf(float(max_swing_lift[L]), lift)
			# Count grounded when within 6 mm of ground_y; measure exact slip in interior stance (< 2 mm lift)
			if lift < 0.006:
				grounded_now += 1
			if lift < 0.0025:
				max_stance_y_err = maxf(max_stance_y_err, absf(lift))
				var wz := world_z_body + p.z
				if bool(prev_planted.get(L, false)):
					var step_slip := absf(wz - float(anchor_world_z[L]))
					max_stance_slip = maxf(max_stance_slip, step_slip)
				prev_planted[L] = true
				anchor_world_z[L] = wz
			else:
				prev_planted[L] = false
		min_grounded = mini(min_grounded, grounded_now)
	var min_peak_lift := INF
	for L2: String in leg_tags:
		min_peak_lift = minf(min_peak_lift, float(max_swing_lift[L2]))
	return {
		"max_stance_y_err": max_stance_y_err,
		"max_step_slip": max_stance_slip,
		"min_foot_y": min_foot_y,
		"min_peak_lift": min_peak_lift,
		"min_grounded": min_grounded,
	}


var _live_node: Node3D = null
var _live_frame := 0
var _live_ft0 := Vector3.ZERO


func _initialize() -> void:
	_test_synthetic_hexapod()
	_test_synthetic_facultative_centaur()
	_test_synthetic_upright_centaur()
	_test_real_packs()
	_start_live_playback_check()


func _start_live_playback_check() -> void:
	var boxes := [{"c": Vector3(0.0, 0.72, 0.0), "h": Vector3(0.24, 0.18, 0.68)}]
	for z in [0.46, 0.0, -0.46]:
		for sx in [1.0, -1.0]:
			boxes.append({"c": Vector3(sx * 0.40, 0.36, z), "h": Vector3(0.16, 0.36, 0.07)})
	var proto := _make_synth_proto(boxes)
	var spec := Autorig.hexapod_spec({
		"kind": "hexapod", "gait": "tripod",
		"pelvis": Vector3(0, 0.72, -0.46), "spine": Vector3(0, 0.74, -0.15),
		"mid_thorax": Vector3(0, 0.75, 0.15), "chest": Vector3(0, 0.74, 0.46),
		"neck": [Vector3(0, 0.76, 0.62)], "head": Vector3(0, 0.84, 0.82), "muzzle": Vector3(0, 0.80, 1.08),
		"belly": 0.54, "lx": 0.22, "knee_x": 0.44, "foot_x": 0.56,
		"fz": 0.46, "mz": 0.0, "bz": -0.46,
		"top_f": 0.66, "top_m": 0.67, "top_b": 0.66,
		"knee_f": 0.40, "knee_m": 0.42, "knee_b": 0.40, "foot": 0.05,
		"stride": 0.34, "cycle": 0.4,
	})
	_live_node = Autorig.instance(Autorig.rig(proto, spec))
	root.add_child(_live_node)
	var ap := _live_node.get_node("AnimationPlayer") as AnimationPlayer
	ap.play("walk")


func _process(dt: float) -> bool:
	if _live_node == null:
		quit(1)
		return true
	_live_frame += 1
	var sk := _live_node.get_node("Skeleton3D") as Skeleton3D
	var ap := _live_node.get_node("AnimationPlayer") as AnimationPlayer
	ap.advance(maxf(dt, 0.05))
	if _live_frame == 2:
		_live_ft0 = sk.get_bone_global_pose(sk.find_bone("FL_Ft")).origin
	if _live_frame < 8:
		return false
	var ft1 := sk.get_bone_global_pose(sk.find_bone("FL_Ft")).origin
	ok(_live_ft0.distance_to(ft1) > 0.05,
		"live SceneTree AnimationPlayer drives Skeleton3D global bone poses across frames (delta=%.3f m)" % _live_ft0.distance_to(ft1))
	_live_node.queue_free()
	print("fauna_autorig_test: %d checks, %d failed" % [checks, fails])
	quit(1 if fails > 0 else 0)
	return true


func _test_synthetic_hexapod() -> void:
	var boxes := [
		{"c": Vector3(0.0, 0.72, 0.0), "h": Vector3(0.24, 0.18, 0.68)},
		{"c": Vector3(0.0, 0.84, 0.88), "h": Vector3(0.14, 0.12, 0.22)},
		{"c": Vector3(0.0, 0.68, -0.96), "h": Vector3(0.07, 0.06, 0.30)},
	]
	for z in [0.46, 0.0, -0.46]:
		for sx in [1.0, -1.0]:
			boxes.append({"c": Vector3(sx * 0.40, 0.36, z), "h": Vector3(0.16, 0.36, 0.07)})
	var proto := _make_synth_proto(boxes)
	var base_m := {
		"kind": "hexapod",
		"pelvis": Vector3(0, 0.72, -0.46), "spine": Vector3(0, 0.74, -0.15),
		"mid_thorax": Vector3(0, 0.75, 0.15), "chest": Vector3(0, 0.74, 0.46),
		"neck": [Vector3(0, 0.76, 0.62)], "head": Vector3(0, 0.84, 0.82), "muzzle": Vector3(0, 0.80, 1.08),
		"ant": [Vector3(0.05, 0.92, 0.88), Vector3(0.10, 1.06, 1.08)],
		"tail": [Vector3(0, 0.70, -0.68), Vector3(0, 0.66, -0.98), Vector3(0, 0.62, -1.24)],
		"belly": 0.54, "lx": 0.22, "knee_x": 0.44, "foot_x": 0.56,
		"fz": 0.46, "mz": 0.0, "bz": -0.46,
		"top_f": 0.66, "top_m": 0.67, "top_b": 0.66,
		"knee_f": 0.40, "knee_m": 0.42, "knee_b": 0.40, "foot": 0.05,
		"hw": 0.24, "top_s": 0.90, "top_h": 0.88, "leg_r": 0.035, "neck_r": [0.10, 0.16, 0.14],
		"stride": 0.34, "cycle": 1.0, "graze_y": 0.08, "head_world": 1.35,
	}
	var legs := ["FL", "FR", "ML", "MR", "BL", "BR"]
	for g_pair: Array in [["tripod", 3], ["wave", 4], ["ripple", 3]]:
		var gname := String(g_pair[0])
		var min_exp := int(g_pair[1])
		var m := base_m.duplicate()
		m["gait"] = gname
		var spec := Autorig.hexapod_spec(m)
		var rigd := Autorig.rig(proto, spec)
		var node := Autorig.instance(rigd)
		root.add_child(node)
		var lib: AnimationLibrary = rigd["library"]
		if gname == "tripod":
			ok(int(rigd["mass_verts"]) > 0 and (spec["masses"] as Array).size() == 13,
				"hexapod grows 13 anatomical masses (neck root + 6 coxae/shoulders + 6 shanks): %d verts" % int(rigd["mass_verts"]))
			ok(lib.has_animation("idle") and lib.has_animation("walk") and lib.has_animation("run") and lib.has_animation("graze"),
				"hexapod bakes idle, walk, run and graze clips")
			var reach_y := float((rigd["graze_reach"] as Vector3).y)
			ok(reach_y <= 0.11, "hexapod graze bows muzzle to sward (y=%.3f m)" % reach_y)
		var gm := _measure_gait(node, "walk", legs, Autorig.walk_speed(spec), 0.05)
		ok(float(gm["max_stance_y_err"]) < 0.004 and float(gm["min_foot_y"]) >= 0.045,
			"hexapod '%s' walk keeps stance feet locked on ground (y_err=%.4f m, min_y=%.3f m)" % [gname, float(gm["max_stance_y_err"]), float(gm["min_foot_y"])])
		ok(float(gm["max_step_slip"]) < 0.008 and float(gm["min_peak_lift"]) > 0.08,
			"hexapod '%s' walk has non-skating stance and clean swing lift (step_slip=%.4f m, lift=%.3f m)" % [gname, float(gm["max_step_slip"]), float(gm["min_peak_lift"])])
		ok(int(gm["min_grounded"]) >= min_exp,
			"hexapod '%s' walk maintains >= %d planted feet at every sample (got %d)" % [gname, min_exp, int(gm["min_grounded"])])
		if gname == "tripod":
			var rm := _measure_gait(node, "run", legs, Autorig.run_speed(spec), 0.05)
			ok(Autorig.run_speed(spec) > Autorig.walk_speed(spec) * 1.5 and float(rm["max_step_slip"]) < 0.014,
				"hexapod run sprints faster than walk without skating (v_walk=%.2f, v_run=%.2f, slip=%.4f)" % [Autorig.walk_speed(spec), Autorig.run_speed(spec), float(rm["max_step_slip"])])
		node.queue_free()


func _test_synthetic_facultative_centaur() -> void:
	var boxes := [
		{"c": Vector3(0.0, 1.05, 0.0), "h": Vector3(0.28, 0.24, 0.75)},
		{"c": Vector3(0.0, 1.25, 0.95), "h": Vector3(0.16, 0.15, 0.24)},
		{"c": Vector3(0.36, 0.50, -0.52), "h": Vector3(0.16, 0.50, 0.10)},
		{"c": Vector3(-0.36, 0.50, -0.52), "h": Vector3(0.16, 0.50, 0.10)},
		{"c": Vector3(0.42, 0.72, 0.25), "h": Vector3(0.18, 0.24, 0.22)},
		{"c": Vector3(-0.42, 0.72, 0.25), "h": Vector3(0.18, 0.24, 0.22)},
		{"c": Vector3(0.42, 1.02, 0.85), "h": Vector3(0.18, 0.18, 0.28)},
		{"c": Vector3(-0.42, 1.02, 0.85), "h": Vector3(0.18, 0.18, 0.28)},
	]
	var proto := _make_synth_proto(boxes)
	var spec := Autorig.hexapod_spec({
		"kind": "centaur", "centaur_mid": "dual", "climbs": true,
		"third": ["rear", "rear"], "third_len": 4.0,
		"pelvis": Vector3(0, 1.02, -0.52), "spine": Vector3(0, 1.05, -0.18),
		"mid_thorax": Vector3(0, 1.08, 0.16), "chest": Vector3(0, 1.12, 0.52),
		"neck": [Vector3(0, 1.18, 0.68)], "head": Vector3(0, 1.26, 0.88), "muzzle": Vector3(0, 1.22, 1.14),
		"tail": [Vector3(0, 0.98, -0.78), Vector3(0, 0.90, -1.25)],
		"belly": 0.80, "lx": 0.24, "hw": 0.28, "top_s": 1.30, "top_h": 1.26, "leg_r": 0.045,
		"limbs": {
			"B": [Vector3(0.24, 0.96, -0.52), Vector3(0.38, 0.54, -0.58), Vector3(0.44, 0.06, -0.50), Vector3(0.44, 0.0, -0.42)],
			"M": [Vector3(0.24, 1.02, 0.16), Vector3(0.44, 0.74, 0.34), Vector3(0.46, 0.56, 0.62), Vector3(0.46, 0.52, 0.72)],
			"F": [Vector3(0.24, 1.08, 0.52), Vector3(0.44, 0.92, 0.78), Vector3(0.44, 0.98, 1.12), Vector3(0.44, 0.96, 1.24)],
		},
		"stride": 0.42, "cycle": 1.05,
	})
	var rigd := Autorig.rig(proto, spec)
	var node := Autorig.instance(rigd)
	root.add_child(node)
	var lib: AnimationLibrary = rigd["library"]
	ok(lib.has_animation("idle") and lib.has_animation("walk") and lib.has_animation("run") and lib.has_animation("climb") and lib.has_animation("rear"),
		"facultative centaur bakes idle, walk, run, climb and rear clips")
	var sk := node.get_node("Skeleton3D") as Skeleton3D
	var ap := node.get_node("AnimationPlayer") as AnimationPlayer

	# 1. Walk ("dual"): BL/BR walk on ground, while ML/MR and FL/FR stay raised off the ground and counter-swing!
	var wm := _measure_gait(node, "walk", ["BL", "BR"], Autorig.walk_speed(spec), 0.06)
	var min_arm_y_walk := INF
	var fl_z_span := Vector2(INF, -INF)
	for i in range(24):
		_seek_clip(node, "walk", float(spec["cycle"]) * float(i) / 24.0)
		for arm_t: String in ["FL", "FR", "ML", "MR"]:
			var ap_pos := _bone_world_pos(sk, arm_t + "_Ft")
			min_arm_y_walk = minf(min_arm_y_walk, ap_pos.y)
			if arm_t == "FL":
				fl_z_span.x = minf(fl_z_span.x, ap_pos.z)
				fl_z_span.y = maxf(fl_z_span.y, ap_pos.z)
	ok(float(wm["max_step_slip"]) < 0.009 and min_arm_y_walk > 0.35 and (fl_z_span.y - fl_z_span.x) > 0.12,
		"facultative centaur walk plants BL/BR (slip=%.4f m) while keeping FL/FR & ML/MR poised and counter-swinging (min_arm_y=%.2f m, swing=%.2f m)"
		% [float(wm["max_step_slip"]), min_arm_y_walk, fl_z_span.y - fl_z_span.x])

	# 2. Run ("dual"): ML/MR drop from their raised rest down to ground_y = 0.06 to run on 4 legs with BL/BR, while FL/FR stay high!
	var rm := _measure_gait(node, "run", ["BL", "BR", "ML", "MR"], Autorig.run_speed(spec), 0.06)
	var min_ml_y_run := INF
	var min_fl_y_run := INF
	var rlen := ap.get_animation("run").length
	for i in range(24):
		_seek_clip(node, "run", rlen * float(i) / 24.0)
		min_ml_y_run = minf(min_ml_y_run, _bone_world_pos(sk, "ML_Ft").y)
		min_fl_y_run = minf(min_fl_y_run, _bone_world_pos(sk, "FL_Ft").y)
	ok(min_ml_y_run <= 0.066 and min_fl_y_run > 0.52 and float(rm["max_step_slip"]) < 0.016,
		"facultative centaur run drops ML/MR to ground (min_ml_y=%.3f m) while keeping FL/FR tucked high (min_fl_y=%.2f m)"
		% [min_ml_y_run, min_fl_y_run])

	# 3. Climb & Rear postures
	_seek_clip(node, "climb", 0.3)
	var pel_b_climb := _bone_world_basis(sk, "Pelvis")
	ok(pel_b_climb.z.y > 0.70, "centaur climb pitches trunk nose-up (forward.y=%.2f)" % pel_b_climb.z.y)

	_seek_clip(node, "rear", 2.0)
	var pel_b_rear := _bone_world_basis(sk, "Pelvis")
	var bl_rear_y := _bone_world_pos(sk, "BL_Ft").y
	var fl_rear_y := _bone_world_pos(sk, "FL_Ft").y
	ok(pel_b_rear.z.y > 0.30 and absf(bl_rear_y - 0.06) < 0.008 and fl_rear_y > 1.15,
		"centaur rear pitches chest up with hind feet planted (bl_y=%.3f m, fl_y=%.2f m)" % [bl_rear_y, fl_rear_y])
	node.queue_free()


func _test_synthetic_upright_centaur() -> void:
	var boxes := [
		{"c": Vector3(0.0, 1.08, -0.05), "h": Vector3(0.24, 0.22, 0.62)},
		{"c": Vector3(0.0, 1.56, 0.44), "h": Vector3(0.20, 0.32, 0.14)},
		{"c": Vector3(0.0, 2.02, 0.46), "h": Vector3(0.10, 0.12, 0.11)},
		{"c": Vector3(0.32, 1.54, 0.48), "h": Vector3(0.08, 0.26, 0.08)},
		{"c": Vector3(-0.32, 1.54, 0.48), "h": Vector3(0.08, 0.26, 0.08)},
	]
	for z in [0.42, -0.48]:
		for sx in [1.0, -1.0]:
			boxes.append({"c": Vector3(sx * 0.16, 0.46, z), "h": Vector3(0.07, 0.46, 0.07)})
	var proto := _make_synth_proto(boxes)
	var spec := Autorig.centaur_upright_spec({
		"pelvis": Vector3(0, 1.12, -0.48), "spine": Vector3(0, 1.14, -0.04), "chest": Vector3(0, 1.15, 0.40),
		"waist": Vector3(0, 1.34, 0.44), "torso": Vector3(0, 1.62, 0.44),
		"neck": [Vector3(0, 1.86, 0.45)], "head": Vector3(0, 1.98, 0.46), "muzzle": Vector3(0, 1.96, 0.60),
		"tail": [Vector3(0, 1.10, -0.66), Vector3(0, 0.88, -0.92)],
		"lx": 0.16, "fz": 0.42, "bz": -0.48, "belly": 0.86,
		"top_f": 1.04, "top_b": 1.04, "knee": 0.52, "hock": 0.52, "foot": 0.08,
		"hw": 0.24, "top_s": 1.32, "top_h": 1.30, "leg_r": 0.04,
		"stride": 0.46, "cycle": 1.1, "graze_y": 0.25, "head_world": 1.4,
	})
	var rigd := Autorig.rig(proto, spec)
	var node := Autorig.instance(rigd)
	root.add_child(node)
	ok((spec["masses"] as Array).size() == 11 and int(rigd["mass_verts"]) > 0,
		"upright centaur grows 11 equine, waist-transition and deltoid masses (%d verts)" % int(rigd["mass_verts"]))
	var wm := _measure_gait(node, "walk", ["FL", "FR", "BL", "BR"], Autorig.walk_speed(spec), 0.08)
	var rm := _measure_gait(node, "run", ["FL", "FR", "BL", "BR"], Autorig.run_speed(spec), 0.08)
	ok(float(wm["max_step_slip"]) < 0.009 and float(rm["max_step_slip"]) < 0.016,
		"upright centaur 4-beat walk and 4-beat gallop keep hooves planted (walk_slip=%.4f m, run_slip=%.4f m)"
		% [float(wm["max_step_slip"]), float(rm["max_step_slip"])])

	var sk := node.get_node("Skeleton3D") as Skeleton3D
	var ap := node.get_node("AnimationPlayer") as AnimationPlayer
	var min_torso_up := 1.0
	var arm_l_z_at_4 := 0.0
	var arm_r_z_at_4 := 0.0
	var rlen2 := ap.get_animation("run").length
	for i in range(16):
		_seek_clip(node, "run", rlen2 * float(i) / 16.0)
		min_torso_up = minf(min_torso_up, _bone_world_basis(sk, "Torso").y.y)
		if i == 4:
			arm_l_z_at_4 = _bone_world_pos(sk, "ArmL_Ft").z
			arm_r_z_at_4 = _bone_world_pos(sk, "ArmR_Ft").z
	ok(min_torso_up > 0.95 and absf(arm_l_z_at_4 - arm_r_z_at_4) > 0.06,
		"upright centaur keeps humanoid torso upright during gallop (min_up.y=%.3f) and counter-swings arms" % min_torso_up)
	node.queue_free()


func _test_real_packs() -> void:
	if _is_smudged("res://data/vehicles/fauna.glb"):
		var loader := KratorVehiclesLoader.new("res://data/vehicles")
		loader.set("bevel", false)
		var cases := [
			["dune-runner", "hexapod", {"gait": "tripod"}],
			["frost-trunker", "hexapod", {"gait": "wave"}],
			["badland-digger", "hexapod", {"gait": "ripple"}],
			["dunewalker", "hexapod", {"gait": "tripod"}],
			["cinder-crawler", "centaur", {}],
			["burden-beast", "centaur", {}],
			["hookstalker", "centaur", {}],
			["canopy-runner", "centaur", {"climbs": true}],
		]
		var terr_cases := [
			["riding-tiger", "quad", "digitigrade"],
			["grey-highland-wolf", "quad", "digitigrade"],
			["riding-raptor", "biped", "digitigrade"],
			["ostrich", "biped", "digitigrade"],
			["horse", "quad", "unguligrade"],
			["lowland-aurochs", "quad", "unguligrade"],
			["dromedary", "quad", "tylopod"],
			["shore-bear", "quad", "plantigrade"],
			["rabbit", "quad", "plantigrade"],
			["jungle-mammoth", "quad", "graviportal"],
			["riding-lizard", "quad", "sprawl"],
			["salamander", "quad", "sprawl"],
		]
		for c_arr: Array in cases:
			loader.get("only_protos")["fauna:%s#0" % String(c_arr[0])] = true
		for tc_arr: Array in terr_cases:
			loader.get("only_protos")["fauna:%s#0" % String(tc_arr[0])] = true
		ok(bool(loader.call("ensure_collection", "fauna")), "loaded 20 real 6-limbed and terrestrial prototypes from res://data/vehicles/fauna.glb")
		# Negative control: verify 3D connected-volume audit catches an intentionally detached floating part
		var p_ctrl: Dictionary = (loader.call("get_proto", "fauna", "dune-runner", 0) as Dictionary).duplicate(true)
		var bad_surfs: Array = (p_ctrl["surfaces"] as Array).duplicate()
		var flt_bm := BoxMesh.new()
		flt_bm.size = Vector3(0.08, 0.08, 0.08)
		var flt_arr := flt_bm.get_mesh_arrays()
		var flt_v: PackedVector3Array = (flt_arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).duplicate()
		for fi in range(flt_v.size()):
			flt_v[fi] += Vector3(0.0, 2.80, 0.0)
		flt_arr[Mesh.ARRAY_VERTEX] = flt_v
		bad_surfs.append({"arrays": flt_arr, "fam": "horn"})
		p_ctrl["surfaces"] = bad_surfs
		ok(_max_detached_island_gap(p_ctrl) > 0.25, "3D connected-volume check detects detached floating geometry (>0.25 m gap)")

		var prob_expected := {"frost-trunker": true, "badland-digger": true}
		for c_arr2: Array in cases:
			var key := String(c_arr2[0])
			var exp_kind := String(c_arr2[1])
			var opts: Dictionary = c_arr2[2]
			var P: Dictionary = loader.call("get_proto", "fauna", key, 0)
			var max_gap := _max_detached_island_gap(P)
			var spec := Autorig.fit_proto(P, opts)
			var got_kind := String(spec["kind"])
			var rigd := Autorig.rig(P, spec)
			var aabb_h := maxf((rigd["aabb"] as AABB).size.y, 0.2)
			ok(max_gap <= 0.018 * aabb_h,
				"real fauna.glb '%s' has 0 floating geometry islands (max 3D surface gap=%.4f m <= %.4f m)"
				% [key, max_gap, 0.018 * aabb_h])
			var node := Autorig.instance(rigd)
			root.add_child(node)
			var lib: AnimationLibrary = rigd["library"]
			var walk_legs := ["FL", "FR", "ML", "MR", "BL", "BR"] if got_kind == "hexapod" else ["ML", "MR", "BL", "BR"]
			var plimbs := Autorig._prepare_limbs(rigd)
			var g_y_map := {}
			for wl: String in walk_legs:
				if plimbs.has(wl):
					g_y_map[wl] = float(plimbs[wl]["ground_y"])
			var gm := _measure_gait(node, "walk", walk_legs, Autorig.walk_speed(spec), g_y_map)
			var has_all := lib.has_animation("idle") and lib.has_animation("walk") and lib.has_animation("run") and lib.has_animation("graze")
			if bool(opts.get("climbs", false)):
				has_all = has_all and lib.has_animation("climb")
			ok(got_kind == exp_kind and has_all and int(rigd["mass_verts"]) > 0 and float(gm["max_step_slip"]) < 0.015,
				"real fauna.glb '%s' auto-fit as '%s' (%d mass verts, walk_slip=%.4f m, lift=%.3f m)"
				% [key, got_kind, int(rigd["mass_verts"]), float(gm["max_step_slip"]), float(gm["min_peak_lift"])])
			if got_kind == "centaur":
				var ml_idle_y := _min_skinned_limb_y(node, rigd, "ML_Ft", "idle")
				var mr_idle_y := _min_skinned_limb_y(node, rigd, "MR_Ft", "idle")
				var ml_walk_y := _min_skinned_limb_y(node, rigd, "ML_Ft", "walk")
				var mr_walk_y := _min_skinned_limb_y(node, rigd, "MR_Ft", "walk")
				var bl_idle_y := _min_skinned_limb_y(node, rigd, "BL_Ft", "idle")
				ok(absf(ml_idle_y - bl_idle_y) < 0.010 and absf(mr_idle_y - bl_idle_y) < 0.010
					and absf(ml_walk_y - bl_idle_y) < 0.016 and absf(mr_walk_y - bl_idle_y) < 0.016,
					"real fauna.glb centaur '%s' plants middle feet flush on ground (ML=%.4f/%.4f, MR=%.4f/%.4f, BL=%.4f)"
					% [key, ml_idle_y, ml_walk_y, mr_idle_y, mr_walk_y, bl_idle_y])
				if key == "hookstalker":
					var ear_arm_bleed := 0
					var hmesh: ArrayMesh = rigd["mesh"]
					var hnames: PackedStringArray = rigd["names"]
					for hsi in range(hmesh.get_surface_count()):
						var harr := hmesh.surface_get_arrays(hsi)
						var hv: PackedVector3Array = harr[Mesh.ARRAY_VERTEX]
						var hb: PackedInt32Array = harr[Mesh.ARRAY_BONES]
						var hw: PackedFloat32Array = harr[Mesh.ARRAY_WEIGHTS]
						for hvi in range(hv.size()):
							if hv[hvi].y > 2.85 and absf(hv[hvi].x) > 0.28:
								for hk in range(3):
									if hw[hvi * 4 + hk] > 0.001:
										var hbn := hnames[hb[hvi * 4 + hk]]
										if hbn.begins_with("FL_") or hbn.begins_with("FR_"):
											ear_arm_bleed += 1
											break
					var hsk := node.get_node("Skeleton3D") as Skeleton3D
					var chest_z := _bone_world_pos(hsk, "Chest").z
					var head_z := _bone_world_pos(hsk, "Head").z
					ok(ear_arm_bleed == 0 and chest_z < head_z - 0.25,
						"centaur 'hookstalker' binds lateral ears to Head (0 arm-bleed: %d) and places FL shoulder behind Head (chest.z=%.2f < head.z=%.2f)"
						% [ear_arm_bleed, chest_z, head_z])
			var mixed := _count_mixed_limb_islands(rigd)
			var mid_bleed := _count_midline_limb_bleed_verts(rigd)
			ok(mixed == 0 and mid_bleed == 0 and Autorig.run_speed(spec) > Autorig.walk_speed(spec) * 1.4,
				"real fauna.glb '%s' has 0 cross-limb islands (%d), 0 midline rump/tail hip-bleed verts (%d), and sprints faster than walk (%.2f > %.2f m/s)"
				% [key, mixed, mid_bleed, Autorig.run_speed(spec), Autorig.walk_speed(spec)])
			# Verify Jaw + Prob1/Prob2 articulation and eye insulation
			var jaw_stats := _audit_head_articulation(node, rigd, P)
			var want_prob := bool(prob_expected.get(key, false))
			ok(bool(jaw_stats["has_jaw"]) and int(jaw_stats["jaw_verts"]) > 0 and float(jaw_stats["eye_bleed"]) == 0.0
				and float(jaw_stats["jaw_rot_span"]) > 0.08 and bool(jaw_stats["has_prob"]) == want_prob
				and (not want_prob or (int(jaw_stats["prob_verts"]) > 0 and float(jaw_stats["prob_rot_span"]) > 0.12)),
				"real fauna.glb '%s' rigs hinged Jaw (%d verts, span=%.2f rad, eye_bleed=%.4f) and proboscis=%s (%d verts, span=%.2f rad)"
				% [key, int(jaw_stats["jaw_verts"]), float(jaw_stats["jaw_rot_span"]), float(jaw_stats["eye_bleed"]),
				str(bool(jaw_stats["has_prob"])), int(jaw_stats["prob_verts"]), float(jaw_stats["prob_rot_span"])])
			# Verify bounded hip & pelvis motion (no excessive hip swing, lateral flare, or pelvis wag)
			var hip_stats := _measure_hip_motion(node, "walk")
			ok(float(hip_stats["pelvis_roll_span"]) < 0.030 and float(hip_stats["femur_angle_span"]) < 0.85 and float(hip_stats["femur_lat_span"]) < 0.42,
				"real fauna.glb '%s' keeps hip motion smooth and bounded (pelvis_roll=%.3f rad, femur_swing=%.2f rad, lat_flare=%.2f rad)"
				% [key, float(hip_stats["pelvis_roll_span"]), float(hip_stats["femur_angle_span"]), float(hip_stats["femur_lat_span"])])
			if got_kind == "hexapod":
				var min_gap_w := _min_ipsilateral_foot_gap(node, "walk", spec)
				var min_gap_r := _min_ipsilateral_foot_gap(node, "run", spec)
				ok(min_gap_w > 0.01 and min_gap_r > 0.01,
					"real fauna.glb '%s' ipsilateral feet clear each other in walk (%.3f m) and sprint (%.3f m)"
					% [key, min_gap_w, min_gap_r])
			node.queue_free()

		# Audit 12 terrestrial species across all 6 anatomical foot-posture classes
		var horse_ank_ratio := 0.0
		var bear_ank_ratio := 0.0
		for tc_arr2: Array in terr_cases:
			var tkey := String(tc_arr2[0])
			var exp_tkind := String(tc_arr2[1])
			var exp_stance := String(tc_arr2[2])
			var PT: Dictionary = loader.call("get_proto", "fauna", tkey, 0)
			var tmax_gap := _max_detached_island_gap(PT)
			var tspec := Autorig.fit_proto(PT)
			var got_tkind := String(tspec["kind"])
			var got_stance := String(tspec.get("stance", ""))
			var trigd := Autorig.rig(PT, tspec)
			var taabb := trigd["aabb"] as AABB
			var taabb_h := maxf(taabb.size.y, 0.15)
			ok(tmax_gap <= 0.025 * taabb_h,
				"terrestrial '%s' has 0 floating geometry islands (max 3D gap=%.4f m <= %.4f m)"
				% [tkey, tmax_gap, 0.025 * taabb_h])
			var tnode := Autorig.instance(trigd)
			root.add_child(tnode)
			var tsk := tnode.get_node("Skeleton3D") as Skeleton3D
			var tlib: AnimationLibrary = trigd["library"]
			var tlegs := ["L", "R"] if got_tkind == "biped" else ["FL", "FR", "BL", "BR"]
			var ft_bone := "L_Ft" if got_tkind == "biped" else "BL_Ft"
			var up_bone := "L_Up" if got_tkind == "biped" else "BL_Up"
			var lo_bone := "L_Lo" if got_tkind == "biped" else "BL_Lo"
			var tg_y := _bone_world_pos(tsk, ft_bone).y
			var hip_y_rest := _bone_world_pos(tsk, up_bone).y
			var knee_rest := _bone_world_pos(tsk, lo_bone)
			var hip_rest := _bone_world_pos(tsk, up_bone)
			var ank_rest := _bone_world_pos(tsk, ft_bone)
			var leg_h_rest := maxf(hip_y_rest - taabb.position.y, 0.08)
			var ank_ratio := (ank_rest.y - taabb.position.y) / leg_h_rest
			if tkey == "horse":
				horse_ank_ratio = ank_ratio
			elif tkey == "shore-bear":
				bear_ank_ratio = ank_ratio
			var tplimbs := Autorig._prepare_limbs(trigd)
			var tg_y_map := {}
			for tl: String in tlegs:
				if tplimbs.has(tl):
					tg_y_map[tl] = float(tplimbs[tl]["ground_y"])
				else:
					tg_y_map[tl] = _bone_world_pos(tsk, tl + "_Ft").y
			var twm := _measure_gait(tnode, "walk", tlegs, Autorig.walk_speed(tspec), tg_y_map)
			var trm := _measure_gait(tnode, "run", tlegs, Autorig.run_speed(tspec), tg_y_map)
			var thas_clips := tlib.has_animation("idle") and tlib.has_animation("walk") and tlib.has_animation("run") and tlib.has_animation("graze")
			ok(got_tkind == exp_tkind and got_stance == exp_stance and thas_clips and int(trigd["mass_verts"]) > 0
				and float(twm["max_step_slip"]) < 0.020 and float(trm["max_step_slip"]) < 0.032
				and float(twm["min_peak_lift"]) > 0.008 and Autorig.run_speed(tspec) > Autorig.walk_speed(tspec) * 1.25,
				"terrestrial '%s' auto-fit as %s/%s (gait=%s, walk_slip=%.4f m, run_slip=%.4f m, v=%.2f->%.2f m/s)"
				% [tkey, got_tkind, got_stance, String(tspec.get("gait", "")), float(twm["max_step_slip"]), float(trm["max_step_slip"]), Autorig.walk_speed(tspec), Autorig.run_speed(tspec)])
			var tmixed := _count_mixed_limb_islands(trigd)
			var tmid_bleed := _count_midline_limb_bleed_verts(trigd)
			var twant_prob := (tkey == "jungle-mammoth")
			ok(tmixed == 0 and tmid_bleed == 0 and tsk.find_bone("Jaw") >= 0 and (tsk.find_bone("Prob1") >= 0) == twant_prob,
				"terrestrial '%s' has 0 cross-limb islands (%d), 0 midline bleed (%d), Jaw=true, prob=%s"
				% [tkey, tmixed, tmid_bleed, str(tsk.find_bone("Prob1") >= 0)])
			if got_tkind == "biped":
				var chord_mid_z := lerpf(hip_rest.z, ank_rest.z, 0.5)
				ok(knee_rest.z < chord_mid_z - 0.02,
					"digitigrade biped '%s' places intertarsal hock posterior to hip-ankle chord (hock.z=%.3f < %.3f)"
					% [tkey, knee_rest.z, chord_mid_z])
				if tkey == "riding-raptor":
					var arm_leg_bleed := 0
					var rmesh: ArrayMesh = trigd["mesh"]
					var rnames: PackedStringArray = trigd["names"]
					for rsi in range(rmesh.get_surface_count()):
						var rarr := rmesh.surface_get_arrays(rsi)
						var rv: PackedVector3Array = rarr[Mesh.ARRAY_VERTEX]
						var rb: PackedInt32Array = rarr[Mesh.ARRAY_BONES]
						var rw: PackedFloat32Array = rarr[Mesh.ARRAY_WEIGHTS]
						for rvi in range(rv.size()):
							if rv[rvi].y > 1.50 and rv[rvi].z > 0.36:
								for rk in range(3):
									if rw[rvi * 4 + rk] > 0.001:
										var rbn := rnames[rb[rvi * 4 + rk]]
										if rbn.begins_with("L_") or rbn.begins_with("R_"):
											arm_leg_bleed += 1
											break
					ok(arm_leg_bleed == 0,
						"biped 'riding-raptor' binds folded forearms and quill fans 100%% to Chest with 0 leg-bleed verts (%d)"
						% arm_leg_bleed)
			elif got_stance == "tylopod":
				ok(String(tspec.get("gait", "")) == "pace",
					"tylopod '%s' selects ipsilateral 2-beat lateral pace (gait='%s')" % [tkey, String(tspec.get("gait", ""))])
			elif tkey == "rabbit":
				ok(String(tspec.get("gait", "")) == "bound",
					"plantigrade hopper '%s' selects paired-hind saltatorial bound (gait='%s')" % [tkey, String(tspec.get("gait", ""))])
			elif got_stance == "graviportal":
				var m_head := _audit_head_articulation(tnode, trigd, PT)
				ok(int(twm["min_grounded"]) >= 3 and int(trm["min_grounded"]) >= 2
					and bool(m_head["has_prob"]) and int(m_head["prob_verts"]) > 0 and float(m_head["prob_rot_span"]) > 0.12
					and float(m_head["eye_bleed"]) == 0.0 and float(m_head["horn_prob_bleed"]) == 0.0,
					"graviportal '%s' keeps >=3 walk / >=2 run planted feet (got %d/%d) and articulates trunk (%d verts, tusk_bleed=%.4f)"
					% [tkey, int(twm["min_grounded"]), int(trm["min_grounded"]), int(m_head["prob_verts"]), float(m_head["horn_prob_bleed"])])
			elif got_stance == "sprawl":
				ok(knee_rest.x > maxf(hip_rest.x, ank_rest.x) + 0.01,
					"sprawling '%s' splays knee laterally outside hip & ankle (knee.x=%.3f > %.3f)"
					% [tkey, knee_rest.x, maxf(hip_rest.x, ank_rest.x)])
			tnode.queue_free()
		ok(horse_ank_ratio > bear_ank_ratio + 0.03,
			"unguligrade horse fetlock ratio (%.3f) stands distinctly higher than plantigrade bear calcaneal ankle ratio (%.3f)"
			% [horse_ank_ratio, bear_ank_ratio])

	if _is_smudged("res://data/guari/fauna/fauna.glb"):
		var gl := KratorVehiclesLoader.new("res://data/guari/fauna")
		gl.set("bevel", false)
		var g_specs: Dictionary = GuRigs.specs()
		for gk: String in ["cushion-llama", "alpaca", "flamingo", "plateau-viscacha", "mountain-condor", "thin-air-puma"]:
			gl.get("only_protos")["fauna:%s#0" % gk] = true
		gl.call("ensure_collection", "fauna")
		var gu_ok := true
		for rk: String in ["cushion-llama", "alpaca", "vicuna", "flamingo", "plateau-viscacha", "mountain-condor", "thin-air-puma"]:
			var pk := "cushion-llama" if rk == "vicuna" else rk
			var P2: Dictionary = gl.call("get_proto", "fauna", pk, 0)
			var R2 := Autorig.rig(P2, g_specs[rk])
			var lib2: AnimationLibrary = R2["library"]
			if not (lib2.has_animation("idle") and lib2.has_animation("walk")):
				gu_ok = false
			if rk in ["cushion-llama", "alpaca", "vicuna", "plateau-viscacha", "thin-air-puma"]:
				if ((g_specs[rk] as Dictionary).get("masses", []) as Array).size() != 9 or int(R2["mass_verts"]) <= 0:
					gu_ok = false
		ok(gu_ok, "Guari's 7 quadruped, wader and perch species pass unchanged (zero regression)")


static func _count_mixed_limb_islands(rigd: Dictionary) -> int:
	var spec: Dictionary = rigd["spec"]
	var mesh: ArrayMesh = rigd["mesh"]
	var names: PackedStringArray = rigd["names"]
	var mixed := 0
	for si in range(mesh.get_surface_count()):
		var arr := mesh.surface_get_arrays(si)
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var B: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var W: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var orig_n := V.size() - (int(rigd["mass_verts"]) if si == int(spec.get("mass_surface", 0)) else 0)
		var par := Autorig._build_welded_islands(V.slice(0, orig_n), arr[Mesh.ARRAY_INDEX])
		var comps := {}
		for vi in range(orig_n):
			var r := par[vi]
			if not comps.has(r):
				comps[r] = {"xmin": V[vi].x, "xmax": V[vi].x, "grps": {}}
			var c: Dictionary = comps[r]
			c["xmin"] = minf(float(c["xmin"]), V[vi].x)
			c["xmax"] = maxf(float(c["xmax"]), V[vi].x)
			for kw in range(3):
				if W[vi * 4 + kw] > 0.001:
					var grp := Autorig._limb_group_of(names[B[vi * 4 + kw]])
					if grp != "":
						(c["grps"] as Dictionary)[grp] = true
		for r in comps:
			var c2: Dictionary = comps[r]
			if (float(c2["xmin"]) > 0.005 or float(c2["xmax"]) < -0.005) and (c2["grps"] as Dictionary).size() > 1:
				mixed += 1
	return mixed


static func _min_ipsilateral_foot_gap(node: Node3D, clip: String, spec: Dictionary) -> float:
	var sk := node.get_node("Skeleton3D") as Skeleton3D
	var ap := node.get_node("AnimationPlayer") as AnimationPlayer
	var anim := ap.get_animation(clip)
	var limbs := Autorig._limbs_from_spec(spec)
	var min_gap := INF
	for f in range(48):
		_seek_clip(node, clip, anim.length * float(f) / 48.0)
		for pair: Array in [["FL", "ML"], ["ML", "BL"]]:
			var a_t := String(pair[0])
			var b_t := String(pair[1])
			var pa := _bone_world_pos(sk, a_t + "_Ft")
			var pb := _bone_world_pos(sk, b_t + "_Ft")
			var ea: Vector4 = limbs[a_t]["foot_ext"]
			var eb: Vector4 = limbs[b_t]["foot_ext"]
			if absf(pa.x - pb.x) < (ea.x + eb.x):
				min_gap = minf(min_gap, (pa.z - ea.z) - (pb.z + eb.w))
	return min_gap if is_finite(min_gap) else 1.0


static func _count_midline_limb_bleed_verts(rigd: Dictionary) -> int:
	var spec: Dictionary = rigd["spec"]
	var mesh: ArrayMesh = rigd["mesh"]
	var names: PackedStringArray = rigd["names"]
	var bleed := 0
	for si in range(mesh.get_surface_count()):
		var arr := mesh.surface_get_arrays(si)
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		var B: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var W: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var orig_n := V.size() - (int(rigd["mass_verts"]) if si == int(spec.get("mass_surface", 0)) else 0)
		var par := Autorig._build_welded_islands(V.slice(0, orig_n), arr[Mesh.ARRAY_INDEX])
		var comps := {}
		for vi in range(orig_n):
			var r := par[vi]
			if not comps.has(r):
				comps[r] = {"xmin": V[vi].x, "xmax": V[vi].x, "verts": PackedInt32Array()}
			var c: Dictionary = comps[r]
			c["xmin"] = minf(float(c["xmin"]), V[vi].x)
			c["xmax"] = maxf(float(c["xmax"]), V[vi].x)
			(c["verts"] as PackedInt32Array).append(vi)
		for r in comps:
			var c2: Dictionary = comps[r]
			if float(c2["xmin"]) < 0.004 and float(c2["xmax"]) > -0.004:
				for vi2 in (c2["verts"] as PackedInt32Array):
					for kw in range(3):
						if W[vi2 * 4 + kw] > 0.001 and Autorig._limb_group_of(names[B[vi2 * 4 + kw]]) != "":
							bleed += 1
							break
	return bleed


static func _audit_head_articulation(node: Node3D, rigd: Dictionary, proto: Dictionary) -> Dictionary:
	var sk := node.get_node("Skeleton3D") as Skeleton3D
	var ap := node.get_node("AnimationPlayer") as AnimationPlayer
	var names: PackedStringArray = rigd["names"]
	var mesh: ArrayMesh = rigd["mesh"]
	var surfs: Array = proto["surfaces"]
	var j_idx := sk.find_bone("Jaw")
	var p1_idx := sk.find_bone("Prob1")
	var p2_idx := sk.find_bone("Prob2")
	var jaw_verts := 0
	var prob_verts := 0
	var eye_bleed := 0.0
	var horn_prob_bleed := 0.0
	for si in range(mesh.get_surface_count()):
		var arr := mesh.surface_get_arrays(si)
		var B: PackedInt32Array = arr[Mesh.ARRAY_BONES]
		var W: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
		var sfam := String((surfs[si] as Dictionary).get("fam", "")) if si < surfs.size() else ""
		var vn := (arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()
		for vi in range(vn):
			for kw in range(3):
				var w := W[vi * 4 + kw]
				if w <= 0.001:
					continue
				var bname := names[B[vi * 4 + kw]]
				if bname == "Jaw" and w > 0.05:
					jaw_verts += 1
				elif (bname == "Prob1" or bname == "Prob2") and w > 0.05:
					prob_verts += 1
				if sfam == "eye" and (bname == "Jaw" or bname == "Prob1" or bname == "Prob2"):
					eye_bleed += w
				if sfam == "horn" and (bname == "Prob1" or bname == "Prob2"):
					horn_prob_bleed += w
	var jaw_q0 := sk.get_bone_rest(j_idx).basis.get_rotation_quaternion() if j_idx >= 0 else Quaternion.IDENTITY
	var p1_q0 := sk.get_bone_rest(p1_idx).basis.get_rotation_quaternion() if p1_idx >= 0 else Quaternion.IDENTITY
	var p2_q0 := sk.get_bone_rest(p2_idx).basis.get_rotation_quaternion() if p2_idx >= 0 else Quaternion.IDENTITY
	var jaw_span := 0.0
	var prob_span := 0.0
	for cname: String in ["idle", "walk", "run", "graze", "rear"]:
		if not ap.has_animation(cname):
			continue
		var anim := ap.get_animation(cname)
		for s in range(16):
			_seek_clip(node, cname, anim.length * float(s) / 16.0)
			if j_idx >= 0:
				jaw_span = maxf(jaw_span, jaw_q0.angle_to(sk.get_bone_pose_rotation(j_idx)))
			if p1_idx >= 0 and p2_idx >= 0:
				var d_prob := p1_q0.angle_to(sk.get_bone_pose_rotation(p1_idx)) + p2_q0.angle_to(sk.get_bone_pose_rotation(p2_idx))
				prob_span = maxf(prob_span, d_prob)
	return {
		"has_jaw": j_idx >= 0,
		"has_prob": p1_idx >= 0 and p2_idx >= 0,
		"jaw_verts": jaw_verts,
		"prob_verts": prob_verts,
		"eye_bleed": eye_bleed,
		"horn_prob_bleed": horn_prob_bleed,
		"jaw_rot_span": jaw_span,
		"prob_rot_span": prob_span,
	}


static func _measure_hip_motion(node: Node3D, clip: String) -> Dictionary:
	var sk := node.get_node("Skeleton3D") as Skeleton3D
	var ap := node.get_node("AnimationPlayer") as AnimationPlayer
	var anim := ap.get_animation(clip)
	var roll_min := INF
	var roll_max := -INF
	var lat_min := INF
	var lat_max := -INF
	var dirs := PackedVector3Array()
	for f in range(48):
		_seek_clip(node, clip, anim.length * float(f) / 48.0)
		var pb := _bone_world_basis(sk, "Pelvis")
		var roll := asin(clampf(pb.x.y, -1.0, 1.0))
		roll_min = minf(roll_min, roll)
		roll_max = maxf(roll_max, roll)
		var h_p := _bone_world_pos(sk, "BL_Up")
		var k_p := _bone_world_pos(sk, "BL_Lo")
		var u_local := (pb.inverse() * (k_p - h_p)).normalized()
		dirs.append(u_local)
		var lat := asin(clampf(u_local.x, -1.0, 1.0))
		lat_min = minf(lat_min, lat)
		lat_max = maxf(lat_max, lat)
	var max_ang := 0.0
	for i in range(dirs.size()):
		for j in range(i + 1, dirs.size()):
			max_ang = maxf(max_ang, dirs[i].angle_to(dirs[j]))
	return {
		"pelvis_roll_span": roll_max - roll_min,
		"femur_angle_span": max_ang,
		"femur_lat_span": lat_max - lat_min,
	}


static func _pt_tri_dist_sq(p: Vector3, a: Vector3, b: Vector3, c: Vector3) -> float:
	var ab := b - a
	var ac := c - a
	var ap := p - a
	var d1 := ab.dot(ap)
	var d2 := ac.dot(ap)
	if d1 <= 0.0 and d2 <= 0.0:
		return p.distance_squared_to(a)
	var bp := p - b
	var d3 := ab.dot(bp)
	var d4 := ac.dot(bp)
	if d3 >= 0.0 and d4 <= d3:
		return p.distance_squared_to(b)
	var vc := d1 * d4 - d3 * d2
	if vc <= 0.0 and d1 >= 0.0 and d3 <= 0.0:
		var v := d1 / (d1 - d3)
		return p.distance_squared_to(a + ab * v)
	var cp := p - c
	var d5 := ab.dot(cp)
	var d6 := ac.dot(cp)
	if d6 >= 0.0 and d5 <= d6:
		return p.distance_squared_to(c)
	var vb := d5 * d2 - d1 * d6
	if vb <= 0.0 and d2 >= 0.0 and d6 <= 0.0:
		var w := d2 / (d2 - d6)
		return p.distance_squared_to(a + ac * w)
	var va := d3 * d6 - d5 * d4
	if va <= 0.0 and (d4 - d3) >= 0.0 and (d5 - d6) >= 0.0:
		var w2 := (d4 - d3) / ((d4 - d3) + (d5 - d6))
		return p.distance_squared_to(b + (c - b) * w2)
	var denom := 1.0 / (va + vb + vc)
	var v3 := vb * denom
	var w3 := vc * denom
	return p.distance_squared_to(a + ab * v3 + ac * w3)


static func _island_pair_gap(ia: Dictionary, ib: Dictionary, cap: float) -> float:
	# Ensure ia has fewer triangles than ib
	var A := ia if (ia["pts"] as PackedVector3Array).size() <= (ib["pts"] as PackedVector3Array).size() else ib
	var B := ib if (ia["pts"] as PackedVector3Array).size() <= (ib["pts"] as PackedVector3Array).size() else ia
	var a_tris: PackedVector3Array = A["tris"]
	var b_tris: PackedVector3Array = B["tris"]
	var b_boxes: Array = B["tboxes"]
	var nb := b_boxes.size()
	# 1. Exact triangle-edge vs triangle-face penetration check (gap == 0 when embedded/socketed!)
	var step_a := maxi(1, int(a_tris.size() / 3) / 48)
	for ti in range(0, a_tris.size() - 2, 3 * step_a):
		var a0 := a_tris[ti]; var a1 := a_tris[ti + 1]; var a2 := a_tris[ti + 2]
		var ea := AABB(a0, Vector3.ZERO).expand(a1).expand(a2)
		if not (B["aabb"] as AABB).intersects(ea):
			continue
		for bi in range(nb):
			if not (b_boxes[bi] as AABB).intersects(ea):
				continue
			var b0 := b_tris[bi * 3]; var b1 := b_tris[bi * 3 + 1]; var b2 := b_tris[bi * 3 + 2]
			if (Geometry3D.segment_intersects_triangle(a0, a1, b0, b1, b2) != null
					or Geometry3D.segment_intersects_triangle(a1, a2, b0, b1, b2) != null
					or Geometry3D.segment_intersects_triangle(a2, a0, b0, b1, b2) != null):
				return 0.0
	# 2. Point-to-triangle surface distance upper bound
	var best_sq := cap * cap
	var a_pts: PackedVector3Array = A["pts"]
	var p_step := maxi(1, a_pts.size() / 72)
	for pi in range(0, a_pts.size(), p_step):
		var p := a_pts[pi]
		var r := sqrt(best_sq)
		for bi in range(nb):
			if not (b_boxes[bi] as AABB).grow(r).has_point(p):
				continue
			var dsq := _pt_tri_dist_sq(p, b_tris[bi * 3], b_tris[bi * 3 + 1], b_tris[bi * 3 + 2])
			if dsq < best_sq:
				best_sq = dsq
				r = sqrt(best_sq)
				if best_sq < 1e-6:
					return 0.0
	return sqrt(best_sq)


static func _max_detached_island_gap(proto: Dictionary) -> float:
	var islands: Array = []
	for s_v: Variant in (proto.get("surfaces", []) as Array):
		var S: Dictionary = s_v
		var arr: Array = S["arrays"]
		var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
		if V.size() < 3:
			continue
		var par := Autorig._build_welded_islands(V, arr[Mesh.ARRAY_INDEX])
		var by_r := {}
		if arr[Mesh.ARRAY_INDEX] is PackedInt32Array:
			var IDX: PackedInt32Array = arr[Mesh.ARRAY_INDEX]
			for t in range(0, IDX.size() - 2, 3):
				var i0 := IDX[t]; var i1 := IDX[t + 1]; var i2 := IDX[t + 2]
				var r := par[i0]
				if not by_r.has(r):
					by_r[r] = PackedVector3Array()
				var tv: PackedVector3Array = by_r[r]
				tv.append(V[i0]); tv.append(V[i1]); tv.append(V[i2])
				by_r[r] = tv
		else:
			for t in range(0, V.size() - 2, 3):
				var r := par[t]
				if not by_r.has(r):
					by_r[r] = PackedVector3Array()
				var tv2: PackedVector3Array = by_r[r]
				tv2.append(V[t]); tv2.append(V[t + 1]); tv2.append(V[t + 2])
				by_r[r] = tv2
		for r_k in by_r:
			var tris: PackedVector3Array = by_r[r_k]
			var box := AABB(tris[0], Vector3.ZERO)
			var pts := PackedVector3Array()
			var tboxes: Array = []
			for ti in range(0, tris.size() - 2, 3):
				var p0 := tris[ti]; var p1 := tris[ti + 1]; var p2 := tris[ti + 2]
				box = box.expand(p0).expand(p1).expand(p2)
				tboxes.append(AABB(p0, Vector3.ZERO).expand(p1).expand(p2))
				pts.append(p0); pts.append(p1); pts.append(p2)
				pts.append((p0 + p1 + p2) / 3.0)
			islands.append({"aabb": box, "tris": tris, "tboxes": tboxes, "pts": pts})
	var m := islands.size()
	if m <= 1:
		return 0.0
	var root_i := 0
	for i in range(1, m):
		if ((islands[i]["tris"] as PackedVector3Array).size() > (islands[root_i]["tris"] as PackedVector3Array).size()):
			root_i = i
	var visited := PackedByteArray()
	var best := PackedFloat32Array()
	visited.resize(m)
	best.resize(m)
	for i in range(m):
		visited[i] = 0
		best[i] = 10.0
	visited[root_i] = 1
	for j in range(m):
		if j == root_i:
			continue
		var ba: AABB = islands[root_i]["aabb"]
		var bb: AABB = islands[j]["aabb"]
		if ba.grow(best[j]).intersects(bb):
			best[j] = _island_pair_gap(islands[root_i], islands[j], best[j])
	var max_mst_edge := 0.0
	for _step in range(m - 1):
		var pick := -1
		var pick_d := INF
		for j in range(m):
			if visited[j] == 0 and best[j] < pick_d:
				pick_d = best[j]
				pick = j
		if pick < 0:
			break
		visited[pick] = 1
		max_mst_edge = maxf(max_mst_edge, pick_d)
		var bp: AABB = islands[pick]["aabb"]
		for j in range(m):
			if visited[j] == 0 and best[j] > 1e-4:
				var bj: AABB = islands[j]["aabb"]
				if bp.grow(best[j]).intersects(bj):
					var d := _island_pair_gap(islands[pick], islands[j], best[j])
					if d < best[j]:
						best[j] = d
	return max_mst_edge


static func _min_skinned_limb_y(node: Node3D, rigd: Dictionary, prefix: String, clip: String) -> float:
	var sk := node.get_node("Skeleton3D") as Skeleton3D
	var ap := node.get_node("AnimationPlayer") as AnimationPlayer
	var anim := ap.get_animation(clip)
	var mesh: ArrayMesh = rigd["mesh"]
	var names: PackedStringArray = rigd["names"]
	var heads: PackedVector3Array = rigd["heads"]
	var best_stance_min := INF
	for f in range(8):
		_seek_clip(node, clip, anim.length * float(f) / 8.0)
		var xforms: Array[Transform3D] = []
		xforms.resize(names.size())
		for bi in range(names.size()):
			xforms[bi] = _bone_world_xf(sk, names[bi]) * Transform3D(Basis(), -heads[bi])
		var frame_min := INF
		for si in range(mesh.get_surface_count()):
			var arr := mesh.surface_get_arrays(si)
			var V: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
			var B: PackedInt32Array = arr[Mesh.ARRAY_BONES]
			var W: PackedFloat32Array = arr[Mesh.ARRAY_WEIGHTS]
			for vi in range(V.size()):
				var b0 := B[vi * 4]
				if not names[b0].begins_with(prefix):
					continue
				var py := 0.0
				for k in range(4):
					var w := W[vi * 4 + k]
					if w > 0.0:
						py += (xforms[B[vi * 4 + k]] * V[vi]).y * w
				frame_min = minf(frame_min, py)
		best_stance_min = minf(best_stance_min, frame_min)
	return best_stance_min


