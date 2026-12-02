extends SceneTree
## A clip on dressed figures with the cloth simulated, in steps, for the eye (the leg follow and the push on other clips
## than the kicks: a run or a walk in a long robe). Windowed, on the GPU, at a fixed rate so two runs are the same frames:
##   python tools/harness.py lock --lane rtx -- <godot> --fixed-fps 60 --path godot --resolution 1600x900 --script res://tests/character/cloth_clip_shots.gd
## CLOTH_CLIP: the clip (run); CLOTH_WHO: people:tier pairs, comma separated, one figure each; CLOTH_YAW: the figures'
## turn in degrees (0 faces the camera, 90 side on, 180 from behind); CLOTH_STEP / CLOTH_N: seconds between pictures
## and how many; CLOTH_SIM: 1 the cloth simulated (near the camera in a game), 0 held rigid with collisions (the crowd's
## and the Combat Lab's); CLOTH_VIEW: a debug view (1 the RGB layer audit); CLOTH_SHOT: the path stem.
var crowd: Node3D = null
var cam: Camera3D = null
var who: PackedStringArray = []
var clip := "run"
var yaw := 90.0
var step_s := 0.05
var n_shots := 12
var f := 0
var t := 0.0
var shot := 0


func _env(k: String, d: String) -> String:
	return OS.get_environment(k) if OS.get_environment(k) != "" else d


func _initialize() -> void:
	who = _env("CLOTH_WHO", "historians:monk,yuni:noble,dalabites:noble").split(",")
	clip = _env("CLOTH_CLIP", "run")
	yaw = float(_env("CLOTH_YAW", "90"))
	step_s = float(_env("CLOTH_STEP", "0.05"))
	n_shots = int(_env("CLOTH_N", "12"))
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	e.sky = sky
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, 150.0, 0.0)
	sun.shadow_enabled = true
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(200.0, 200.0)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.42, 0.36, 0.27)
	ground.material_override = gm
	root.add_child(ground)
	cam = Camera3D.new()
	cam.fov = 38.0
	root.add_child(cam)
	var w := float(who.size() - 1) * 1.7
	cam.look_at_from_position(Vector3(0.0, 1.15, w * 0.75 + 4.2), Vector3(0.0, 0.9, 0.0))
	cam.make_current()
	crowd = KratorSimCrowd.new()
	crowd.set("external_sim_driven", true)
	crowd.set("cloth_hero_dist", 30.0 if _env("CLOTH_SIM", "1") == "1" else 0.0)
	var specs: Array[Dictionary] = []
	for i in range(who.size()):
		var pt := who[i].split(":")
		specs.append({"id": "R_%02d" % i, "people": pt[0], "tier": pt[1] if pt.size() > 1 else "", "body": "mpfb_male", "seed": 7100 + 41 * i,
			"group": "x", "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.set("spawn_specs", specs)
	root.add_child(crowd)


func _process(dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	if f == 4:
		crowd.call("flush_spawns")
		if OS.get_environment("CLOTH_VIEW") != "":
			for en_v: Variant in (crowd.get("npcs") as Array):
				var fg: Node = (en_v as Dictionary)["fig"]
				if fg.has_method("set_debug_mode"):
					fg.call("set_debug_mode", int(OS.get_environment("CLOTH_VIEW")))
	var slots := {}
	var npcs: Array = crowd.get("npcs")
	for i in range(npcs.size()):
		var en: Dictionary = npcs[i]
		en["world_pos"] = Vector3((float(i) - float(npcs.size() - 1) * 0.5) * 1.7, 0.0, 0.0)
		en["yaw"] = deg_to_rad(yaw)
		en["moving"] = false
		en["idle_clip"] = clip
		en["exact_y"] = true
		slots[i] = "c%d" % i
	crowd.call("step_external_pool", dt, cam.global_position, slots)
	if f < 90:
		return false
	t += dt
	if t >= step_s * float(shot + 1):
		root.get_texture().get_image().save_png("%s-%02d.png" % [OS.get_environment("CLOTH_SHOT"), shot])
		shot += 1
		if shot >= n_shots:
			quit(0)
	return false
