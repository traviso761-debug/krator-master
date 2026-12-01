extends SceneTree
## A clip on one of the crowd's people as a strip of stills at exact clip times, for the eye (a motion-capture take to be
## cut and cleaned: tools/bvh_to_glb.py, tools/make_mpfb.py clip-pack). Windowed, on the GPU:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 640x720 --script res://tests/character/clip_strip_shots.gd
## STRIP_CLIP: the clip key, or several with commas (each its own strip, the whole clip; <stem>-<clip>-<nn>.png);
## STRIP_T0, STRIP_T1, STRIP_N: from, to (seconds; the whole clip) and how many stills (12);
## STRIP_OUT: the path stem (<stem>-<nn>.png); STRIP_YAW: the camera's bearing round the figure in degrees (35);
## STRIP_BODY: mpfb_male or mpfb_female; STRIP_TIER: the outfit tier (peasant); STRIP_FOLLOW=0 keeps the camera still.
var crowd: Node3D = null
var cam: Camera3D = null
var clip := ""
var clips: PackedStringArray = []
var ci := 0
var t1_env := -1.0
var t0 := 0.0
var t1 := -1.0
var n := 12
var k := 0
var f := 0
var yaw := 35.0
var follow := true
var origin := Vector3.ZERO


func _initialize() -> void:
	clips = OS.get_environment("STRIP_CLIP").split(",")
	clip = clips[0]
	if OS.get_environment("STRIP_T0") != "":
		t0 = float(OS.get_environment("STRIP_T0"))
	if OS.get_environment("STRIP_T1") != "":
		t1 = float(OS.get_environment("STRIP_T1"))
		t1_env = t1
	if OS.get_environment("STRIP_N") != "":
		n = int(OS.get_environment("STRIP_N"))
	if OS.get_environment("STRIP_YAW") != "":
		yaw = float(OS.get_environment("STRIP_YAW"))
	follow = OS.get_environment("STRIP_FOLLOW") != "0"
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.56, 0.60, 0.66)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72, 0.72, 0.74)
	e.ambient_light_energy = 0.8
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-46.0, 150.0, 0.0)
	sun.shadow_enabled = true
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60.0, 60.0)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.46, 0.42, 0.36)
	ground.material_override = gm
	root.add_child(ground)
	# a metre grid on the ground: a foot that slides shows against it
	for i in range(-10, 11):
		for ax in 2:
			var ln := MeshInstance3D.new()
			var bm := BoxMesh.new()
			bm.size = Vector3(0.012, 0.002, 20.0) if ax == 0 else Vector3(20.0, 0.002, 0.012)
			ln.mesh = bm
			ln.position = Vector3(float(i), 0.001, 0.0) if ax == 0 else Vector3(0.0, 0.001, float(i))
			var lm := StandardMaterial3D.new()
			lm.albedo_color = Color(0.30, 0.27, 0.23)
			ln.material_override = lm
			root.add_child(ln)
	cam = Camera3D.new()
	cam.fov = 32.0
	root.add_child(cam)
	cam.make_current()
	crowd = KratorSimCrowd.new()
	crowd.set("external_sim_driven", true)
	crowd.set("cloth_hero_dist", 0.0)
	var body := OS.get_environment("STRIP_BODY") if OS.get_environment("STRIP_BODY") != "" else "mpfb_male"
	var tier := OS.get_environment("STRIP_TIER") if OS.get_environment("STRIP_TIER") != "" else "peasant"
	var specs: Array[Dictionary] = [{"id": "S_00", "people": "dasri", "tier": tier, "body": body, "seed": 7100, "group": "x",
		"schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}}]
	crowd.set("spawn_specs", specs)
	root.add_child(crowd)


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	var npcs: Array = crowd.get("npcs")
	if f == 4:
		crowd.call("flush_spawns")
		npcs = crowd.get("npcs")
		var en: Dictionary = npcs[0]
		en["world_pos"] = Vector3.ZERO
		en["yaw"] = 0.0
		en["moving"] = false
		en["idle_clip"] = "idle"
		en["exact_y"] = true
		cam.position = Vector3(0.0, 1.4, 5.0)
		crowd.call("step_external_pool", 0.033, cam.global_position, {0: "s"})
		var fg: Node = en["fig"]
		var pl: AnimationPlayer = fg.get("player")
		if not pl.has_animation(clip):
			print("FAIL  no clip ", clip, " (the library has ", pl.get_animation_list().size(), ")")
			quit(1)
			return true
		if t1 < 0.0:
			t1 = pl.get_animation(clip).length
		print("clip %s: %.2f s; stills %d from %.2f to %.2f" % [clip, pl.get_animation(clip).length, n, t0, t1])
		pl.get_animation(clip).loop_mode = Animation.LOOP_NONE
		fg.call("play", clip)
		return false
	var e0: Dictionary = npcs[0]
	var fig: Node = e0["fig"]
	var player: AnimationPlayer = fig.get("player")
	var sk: Skeleton3D = fig.get("skeleton")
	if f % 5 == 0:
		var t := t0 + (t1 - t0) * float(k) / float(maxi(1, n - 1))
		player.play(clip)
		player.seek(minf(t, player.get_animation(clip).length - 0.001), true)
		player.pause()
		fig.call("_process", 0.0)
	if f % 5 == 2:
		var hips := sk.find_bone("Hips")
		var hp: Vector3 = (e0["actor"] as Node3D).global_transform * (sk.global_transform.affine_inverse() * sk.global_transform * sk.get_bone_global_pose(hips).origin) if hips >= 0 else Vector3(0.0, 1.0, 0.0)
		hp = sk.global_transform * sk.get_bone_global_pose(hips).origin if hips >= 0 else hp
		var c := Vector3(hp.x, 0.95, hp.z) if follow else origin + Vector3(0.0, 0.95, 0.0)
		var a := deg_to_rad(yaw)
		cam.look_at_from_position(c + Vector3(sin(a), 0.12, cos(a)) * 5.2, c)
	if f % 5 == 4:
		var stem := OS.get_environment("STRIP_OUT")
		root.get_texture().get_image().save_png(("%s-%s-%02d.png" % [stem, clip, k]) if clips.size() > 1 else ("%s-%02d.png" % [stem, k]))
		k += 1
		if k >= n:
			ci += 1
			if ci >= clips.size():
				quit(0)
				return false
			clip = clips[ci]
			k = 0
			if not player.has_animation(clip):
				print("FAIL  no clip ", clip)
				quit(1)
				return true
			t1 = t1_env if t1_env >= 0.0 else player.get_animation(clip).length
			player.get_animation(clip).loop_mode = Animation.LOOP_NONE
			print("clip %s: %.2f s" % [clip, player.get_animation(clip).length])
			fig.call("play", clip)          # (the figure's own play: its clip's record, the fists, goes with it)
	return false
