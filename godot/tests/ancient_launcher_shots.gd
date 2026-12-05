extends SceneTree
## Pictures of the Ancient rocket launcher and its rocket (krator/combat/kancient_launcher.gd), windowed on Vulkan, from
## the repo root:
##   $env:KRATOR_GL='gpu'; python tools/harness.py lock --lane arc '--' <godot> --path godot --resolution 1600x900
##       --script res://tests/ancient_launcher_shots.gd '--' --out=<folder>
## launcher_34     the launcher from three-quarters front, aimed a little up and off to one side
## launcher_back   from behind the crew's side: the grips, the sight, the venturi
## scale           the launcher with a rocket lying beside it and a 1.75 m post for a person's height
## rocket          the rocket close, three-quarters
## handheld_34     the handheld variant on the post's shoulder, three-quarters front
## handheld_back   the same from behind: the grip, the forend, the pad and the venturi
var out_dir := "user://ancient_launcher_shots"
var cam: Camera3D
var views: Array = []
var f := 0
var launcher: Node3D
var rocket: Node3D
var post: MeshInstance3D
var hand: Node3D


func _initialize() -> void:
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		if raw.begins_with("--out="):
			out_dir = raw.trim_prefix("--out=").trim_prefix("\"").trim_suffix("\"")
	DirAccess.make_dir_recursive_absolute(out_dir)
	var w := Node3D.new()
	root.add_child(w)
	var env := Environment.new()
	var sky := Sky.new()
	var ps := ProceduralSkyMaterial.new()
	ps.sky_top_color = Color(0.32, 0.45, 0.62)
	ps.sky_horizon_color = Color(0.7, 0.68, 0.64)
	ps.ground_horizon_color = Color(0.5, 0.47, 0.43)
	ps.ground_bottom_color = Color(0.25, 0.23, 0.2)
	sky.sky_material = ps
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	w.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, -35.0, 0.0)
	sun.light_energy = 1.6
	sun.light_color = Color(1.0, 0.95, 0.88)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 20.0
	w.add_child(sun)
	# the ground: the Ancients' board-formed concrete
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30.0, 30.0)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	var gt := KAncientLauncher._tex("concrete.ancient", "albedo")
	gm.albedo_color = Color(0.75, 0.73, 0.7) if gt != null else Color(0.35, 0.34, 0.32)
	if gt != null:
		gm.albedo_texture = gt
		gm.uv1_triplanar = true
		gm.uv1_world_triplanar = true
		gm.uv1_scale = Vector3.ONE / 3.0
	gm.roughness = 0.9
	g.material_override = gm
	w.add_child(g)
	launcher = KAncientLauncher.launcher()
	w.add_child(launcher)
	(launcher.get_node("Aim") as Node3D).basis = Basis.looking_at(Vector3(-0.25, 0.12, -1.0).normalized(), Vector3.UP)
	rocket = KAncientLauncher.rocket()
	w.add_child(rocket)
	# lying beside the launcher, on its fins' tips
	rocket.position = Vector3(1.05, 0.062, -0.35)
	rocket.rotation.y = 0.35
	post = MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.18
	cm.height = 1.75
	post.mesh = cm
	var pmat := StandardMaterial3D.new()
	pmat.albedo_color = Color(0.45, 0.4, 0.36)
	post.material_override = pmat
	post.position = Vector3(-0.55, 0.875, 1.1)
	post.visible = false
	w.add_child(post)
	# the handheld variant on the post's right shoulder, pointing the way the tripod does (-Z): its grip frame turned
	hand = KAncientLauncher.handheld()
	hand.rotation.y = PI
	hand.position = Vector3(-0.38, 1.484, 0.9)
	hand.visible = false
	w.add_child(hand)
	cam = Camera3D.new()
	cam.fov = 40.0
	w.add_child(cam)
	cam.current = true
	views = [
		["launcher_34", Vector3(-2.3, 1.75, -2.6), Vector3(0.0, 0.75, -0.2), false],
		["launcher_back", Vector3(1.6, 1.9, 2.3), Vector3(0.0, 0.95, 0.0), false],
		["scale", Vector3(2.2, 2.2, -4.6), Vector3(0.2, 0.7, 0.0), true],
		["rocket", Vector3(1.75, 0.45, -1.1), Vector3(1.05, 0.06, -0.35), false],
		["handheld_34", Vector3(-1.75, 1.75, -0.35), Vector3(-0.42, 1.55, 0.75), true],
		["handheld_back", Vector3(0.35, 1.95, 2.6), Vector3(-0.42, 1.5, 0.6), true],
	]


func _process(_dt: float) -> bool:
	f += 1
	if views.is_empty():
		quit(0)
		return true
	var v: Array = views[0]
	if f == 1:
		cam.look_at_from_position(v[1], v[2], Vector3.UP)
		post.visible = bool(v[3])
		hand.visible = bool(v[3])
		cam.fov = 30.0 if String(v[0]) == "rocket" else 40.0
	if f == 8:
		var img := root.get_texture().get_image()
		var p := out_dir.path_join(String(v[0]) + ".png")
		img.save_png(p)
		print("shot ", p)
		views.pop_front()
		f = 0
	return false
