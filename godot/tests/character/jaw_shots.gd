extends SceneTree
## The talking jaw (KCharFigure.talking, kchar_skin.gdshader), for the eye. Windowed, on the GPU:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/character/jaw_shots.gd
## Four Dasri heads close up, the jaw held shut, a third, two thirds and wide open (talk_hold), from the front and from the
## side; then one picture of the four `talking` on their own count. JAW_SHOT: the path stem.
var crowd: Node3D = null
var cam: Camera3D = null
var f := 0
const HOLD := [0.0, 0.34, 0.67, 1.0]


func _initialize() -> void:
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
	sun.rotation_degrees = Vector3(-30.0, 160.0, 0.0)
	root.add_child(sun)
	cam = Camera3D.new()
	cam.fov = 30.0
	root.add_child(cam)
	cam.make_current()
	crowd = KratorSimCrowd.new()
	crowd.set("external_sim_driven", true)
	crowd.set("cloth_hero_dist", 0.0)
	var specs: Array[Dictionary] = []
	for i in range(4):
		specs.append({"id": "J_%02d" % i, "people": "dasri", "tier": "peasant", "body": "mpfb_female" if i % 2 == 1 else "mpfb_male", "seed": 6100 + 53 * i,
			"group": "x", "schedules": {"day": [KratorSimCrowd._wp(Vector3.ZERO, 5.0)]}})
	crowd.set("spawn_specs", specs)
	root.add_child(crowd)


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	if f == 4:
		crowd.call("flush_spawns")
	var npcs: Array = crowd.get("npcs")
	var slots := {}
	var side: bool = f >= 60 and f < 110
	for i in range(npcs.size()):
		var en: Dictionary = npcs[i]
		en["world_pos"] = Vector3((float(i) - 1.5) * 0.5, 0.0, 0.0)
		en["yaw"] = 1.15 if side else 0.0
		en["moving"] = false
		en["idle_clip"] = "idle"
		en["exact_y"] = true
		en["talking"] = true
		en["talk_face_yaw"] = en["yaw"]
		slots[i] = "j%d" % i
		var fig: Node = en["fig"]
		if f < 110:
			fig.set("talk_hold", HOLD[i])
		else:
			fig.set("talk_hold", null)
	cam.look_at_from_position(Vector3(0.0, 1.5, 1.75), Vector3(0.0, 1.47, 0.0))
	crowd.call("step_external_pool", 0.033, cam.global_position, slots)
	var stem := OS.get_environment("JAW_SHOT")
	if f == 55:
		root.get_texture().get_image().save_png(stem + "-front.png")
	if f == 105:
		root.get_texture().get_image().save_png(stem + "-side.png")
	if f == 150:
		var o := []
		for en_v: Variant in npcs:
			o.append(snappedf(float(((en_v as Dictionary)["fig"] as Node).get("talk_open")), 0.01))
		print("talking, talk_open now: ", o)
		root.get_texture().get_image().save_png(stem + "-talking.png")
		quit(0)
	return false
