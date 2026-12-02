extends SceneTree
## A clip pack's clips on the crowd's people, for the eye (tools/make_mpfb.py clip-pack). Windowed, on the GPU:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/character/clip_pack_shots.gd
## CLIPS: the clip keys, comma separated, one figure each in a row; CLIP_SHOT: the path stem; three pictures, 0.6 s apart.
var crowd: Node3D = null
var cam: Camera3D = null
var clips: PackedStringArray = []
var f := 0
var shot := 0


func _initialize() -> void:
	clips = OS.get_environment("CLIPS").split(",")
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
	cam.fov = 42.0
	root.add_child(cam)
	var w := float(clips.size() - 1) * 1.5
	cam.look_at_from_position(Vector3(0.0, 1.5, w * 0.72 + 3.6), Vector3(0.0, 0.85, 0.0))
	cam.make_current()
	crowd = KratorSimCrowd.new()
	crowd.set("external_sim_driven", true)
	crowd.set("cloth_hero_dist", 0.0)
	var specs: Array[Dictionary] = []
	for i in range(clips.size()):
		specs.append({"id": "C_%02d" % i, "people": "dasri", "tier": ["peasant", "town"][i % 2], "body": "mpfb_female" if i % 2 == 1 else "mpfb_male", "seed": 5100 + 41 * i,
			"group": "x", "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.set("spawn_specs", specs)
	root.add_child(crowd)


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	if f == 4:
		crowd.call("flush_spawns")
	var slots := {}
	var npcs: Array = crowd.get("npcs")
	for i in range(npcs.size()):
		var en: Dictionary = npcs[i]
		en["world_pos"] = Vector3((float(i) - float(npcs.size() - 1) * 0.5) * 1.5, 0.0, 0.0)
		en["yaw"] = 0.35
		en["moving"] = false
		en["idle_clip"] = clips[i]
		en["exact_y"] = true
		slots[i] = "c%d" % i
	crowd.call("step_external_pool", 0.033, cam.global_position, slots)
	if f > 30 and (f - 30) % 18 == 0:
		root.get_texture().get_image().save_png("%s-%d.png" % [OS.get_environment("CLIP_SHOT"), shot])
		shot += 1
		if shot >= 3:
			quit(0)
	return false
