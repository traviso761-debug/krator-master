extends Node3D
## THE OIDONG VILLAGE KIT'S SHEET (godot/oidong/kit/ov_kit.gd): every piece of the kit in a row on a meadow, under a plain
## sky and one sun, to look at and to shoot.
##   & <godot> --path godot res://oidong_kit.tscn -- --shots=<folder>     one picture a piece (its front quarter and its
##                                                                         back quarter), one of the row; then quit
## No text in the world.

const Kit := preload("res://oidong/kit/ov_kit.gd")

var cam: Camera3D = null
var lots: Array = []
var shots_dir := ""


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots_dir = a.get_slice("=", 1)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.20, 0.38, 0.70)
	psm.sky_horizon_color = Color(0.62, 0.72, 0.84)
	psm.ground_horizon_color = Color(0.45, 0.52, 0.42)
	psm.ground_bottom_color = Color(0.20, 0.26, 0.16)
	sky.sky_material = psm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(deg_to_rad(-40.0), deg_to_rad(-38.0), 0.0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 220.0
	add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(420.0, 160.0)
	ground.mesh = pm
	var gm := ShaderMaterial.new()
	gm.shader = Kit.TRI_SHADER
	gm.set_shader_parameter("albedo_tex", Kit._lib_tex("ground.grass.lush", "albedo.jpg"))
	gm.set_shader_parameter("normal_tex", Kit._lib_tex("ground.grass.lush", "normal.jpg", true))
	gm.set_shader_parameter("rough_tex", Kit._lib_tex("ground.grass.lush", "roughness.png"))
	gm.set_shader_parameter("tile_m", 4.0)
	ground.material_override = gm
	add_child(ground)
	var x := -150.0
	var keys: Array = Kit.DEFS.keys()
	for key: String in keys:
		var D: Dictionary = Kit.DEFS[key]
		x += float(D["w"]) * 0.5 + 5.0
		lots.append({"key": key, "kit": Kit.KIT, "x": x, "y": 0.0, "z": 0.0, "ry": 0.0, "w": D["w"], "d": D["d"]})
		x += float(D["w"]) * 0.5 + 5.0
	Kit.build(self, lots)
	cam = Camera3D.new()
	cam.fov = 50.0
	cam.far = 2000.0
	add_child(cam)
	cam.position = Vector3(0, 30, 120)
	cam.look_at(Vector3(0, 4, 0))
	cam.make_current()
	if shots_dir != "":
		_shoot.call_deferred()


func _shoot() -> void:
	DirAccess.make_dir_recursive_absolute(shots_dir)
	for k in range(30):
		await get_tree().process_frame
	var n := 0
	for L_v: Variant in lots:
		var L: Dictionary = L_v
		var e: Dictionary = Kit.extent(str(L["key"]))
		var hi: Vector3 = e["hi"]
		var lo: Vector3 = e["lo"]
		var c := Vector3(float(L["x"]), hi.y * 0.45, 0.0)
		var r := maxf(maxf(hi.x - lo.x, hi.z - lo.z), hi.y) * 1.15 + 4.0
		for q: Array in [["front", Vector3(0.62, 0.36, 1.0)], ["back", Vector3(-0.7, 0.5, -1.0)]]:
			cam.position = c + (q[1] as Vector3).normalized() * r * 1.35
			cam.look_at(c)
			for k in range(4):
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			get_viewport().get_texture().get_image().save_png(shots_dir.path_join("%02d_%s_%s.png" % [n, str(L["key"]), str(q[0])]))
		n += 1
	cam.position = Vector3(-40, 26, 95)
	cam.look_at(Vector3(-40, 3, 0))
	for k in range(4):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(shots_dir.path_join("99_row.png"))
	get_tree().quit()
