extends SceneTree
## The rigged fauna's clips more (godot/tools/fauna_clips.py, the library "m2m"), for the eye. Windowed, on the GPU:
##   python tools/harness.py lock --lane rtx -- <godot> --path godot --resolution 1600x900 --script res://tests/character/fauna_clip_shots.gd
## FAUNA: the species (donkey); FAUNA_SHOT: the path stem. A row of the animal, one a pose: its own walk and idle_graze, then
## m2m/eat, m2m/idle_stand, m2m/couch at a third, two thirds and its end, m2m/sleep. One picture.
var beasts: Array = []
var f := 0
const POSES := [["walk", 0.3], ["idle_graze", 0.5], ["m2m/eat", 0.5], ["m2m/idle_stand", 0.5], ["m2m/couch", 0.33], ["m2m/couch", 0.66], ["m2m/couch", 1.0], ["m2m/sleep", 0.5]]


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
	var species := OS.get_environment("FAUNA") if OS.get_environment("FAUNA") != "" else "donkey"
	var sp: Node = KratorCaravanSpawner.make()
	root.add_child(sp)
	var gap := 3.4 if species.contains("camel") else 2.3
	for i in range(POSES.size()):
		var d: Dictionary = sp.call("spawn_fauna", species)
		if d.is_empty():
			print("FAIL  no fauna ", species)
			quit(1)
			return
		var r: Node3D = d["root"]
		if r.get_parent() == null:
			root.add_child(r)
		r.position = Vector3((float(i) - float(POSES.size() - 1) * 0.5) * gap, 0.0, 0.0)
		r.rotation.y = PI * 0.5
		beasts.append(d)
	var cam := Camera3D.new()
	cam.fov = 42.0
	root.add_child(cam)
	var w := float(POSES.size() - 1) * gap
	cam.look_at_from_position(Vector3(0.0, 2.2, w * 0.72 + 4.0), Vector3(0.0, 0.7, 0.0))
	cam.make_current()
	var ap0: AnimationPlayer = (beasts[0] as Dictionary)["anim_player"]
	print("clips: ", ap0.get_animation_list())


func _process(_dt: float) -> bool:
	f += 1
	if beasts.is_empty():
		return true
	if f == 6:
		for i in range(beasts.size()):
			var ap: AnimationPlayer = (beasts[i] as Dictionary)["anim_player"]
			var nm: String = POSES[i][0]
			if not ap.has_animation(nm):
				print("MISSING ", nm)
				continue
			ap.play(nm)
			ap.seek(ap.get_animation(nm).length * float(POSES[i][1]) * 0.999, true)
			ap.pause()
	if f == 20:
		root.get_texture().get_image().save_png(OS.get_environment("FAUNA_SHOT") + ".png")
		quit(0)
	return false
