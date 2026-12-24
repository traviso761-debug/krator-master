extends SceneTree
## THE TERRAIN RULES ON A TEST HILL: one picture a biome (data/xanadu-sphere/terrain_rules.json), the ground's own shader on the same
## small hill (a wet hollow, level ground, a slope, scree, a rock face, a top), set down in the middle of each biome at its own height
## and rain. For judging a rule in a minute without the world: change the json, run this, look. Never headless:
##   python tools/harness.py lock --priority --lane rtx -- <godot> --path godot --resolution 960x600 --script res://tests/xanadu_terrain_swatches.gd -- --out=<dir>
## --only=a,b   these biomes
## --wall       each biome's cliff in the hill's place: 130 m of it, seen from 330 m, <biome>_wall.png
## --time=<n>   no pictures: the GPU time of a frame full of hill, n frames each, with the ground as it is and by the rules (a
##              first look at the cost; the gate itself is the world's, tests/xanadu_terrain_look.gd)

const BiomeSoils := preload("res://krator/biome_soils.gd")
const HALF := 60.0
const STEP := 0.5

var out_dir := ""


func _initialize() -> void:
	var only := ""
	var time := 0
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.substr(6)
		elif a.begins_with("--only="):
			only = a.substr(7)
		elif a.begins_with("--time="):
			time = int(a.substr(7))
	if out_dir == "":
		out_dir = ProjectSettings.globalize_path("res://../shots/xanadu-terrain-swatches")
	DirAccess.make_dir_recursive_absolute(out_dir)
	_run(only, time, OS.get_cmdline_user_args().has("--wall"))


## the hill: level near the eye, a hollow on the left, then steeper and steeper to a face, and a top; uneven at three sizes
static func hill(x: float, z: float) -> float:
	var h := 1.1 * uneven(x / 17.0, z / 17.0) + 0.45 * uneven(x / 6.1 + 9.0, z / 6.1) + 0.12 * uneven(x / 2.3, z / 2.3 + 5.0)
	h -= 2.2 * exp(-(pow((x + 11.0) / 9.0, 2.0) + pow((z - 1.0) / 8.0, 2.0)))
	var t := -z - 8.0 - 5.0 * sin(x * 0.07 + 0.6)
	h += 9.0 * pow(clampf(t / 26.0, 0.0, 1.0), 2.0)                     # up to about 35 degrees
	h += 11.0 * smoothstep(26.0, 31.0 + 1.5 * sin(x * 0.31), t)          # the face
	h += 0.10 * maxf(t - 32.0, 0.0)
	return h


static func uneven(x: float, z: float) -> float:
	var i := floori(x)
	var j := floori(z)
	var u := x - i
	var v := z - j
	u = u * u * u * (u * (u * 6.0 - 15.0) + 10.0)
	v = v * v * v * (v * (v * 6.0 - 15.0) + 10.0)
	var h := func(a: int, b: int) -> float: return float(((a * 73856093) ^ (b * 19349663) ^ 0x5bd1e995) * 1274126177 >> 8 & 0xffff) / 65535.0 - 0.5
	return lerpf(lerpf(h.call(i, j), h.call(i + 1, j), u), lerpf(h.call(i, j + 1), h.call(i + 1, j + 1), u), v)


## the wall: a talus, 130 m of cliff that runs in and out, a gentle top, on the world's own 4 m cells
static func cliff(x: float, z: float) -> float:
	var t := -z + 44.0 * uneven(x / 74.0, 3.7) + 15.0 * uneven(x / 23.0, 8.1)
	return 26.0 * pow(clampf(t / 70.0, 0.0, 1.0), 1.7) + 130.0 * smoothstep(66.0, 112.0, t) + 0.12 * maxf(t - 110.0, 0.0) + 2.0 * uneven(x / 19.0, z / 19.0)


func _mesh(hill: Callable, half: float, step: float) -> ArrayMesh:
	var n := int(2.0 * half / step) + 1
	var e := 0.5 * step
	var v := PackedVector3Array()
	var nr := PackedVector3Array()
	var c := PackedColorArray()
	var idx := PackedInt32Array()
	for j in n:
		for i in n:
			var x := -half + i * step
			var z := -half + j * step
			var y: float = hill.call(x, z)
			v.append(Vector3(x, y, z))
			nr.append(Vector3(hill.call(x - e, z) - hill.call(x + e, z), 2.0 * e, hill.call(x, z - e) - hill.call(x, z + e)).normalized())
			c.append(Color(smoothstep(-1.1, -2.0, y), 0.0, 0.5, 1.0))
	for j in n - 1:
		for i in n - 1:
			var a := j * n + i
			idx.append_array([a, a + 1, a + n + 1, a, a + n + 1, a + n])
	var ar := []
	ar.resize(Mesh.ARRAY_MAX)
	ar[Mesh.ARRAY_VERTEX] = v
	ar[Mesh.ARRAY_NORMAL] = nr
	ar[Mesh.ARRAY_COLOR] = c
	ar[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
	return m


## a place in the middle of a biome: of its cells well inside it, the one whose rain and hollows are the most ordinary; its height
## is the biome's own middle, under its high ground
func _place(map: Dictionary, img: Image, id: String) -> Vector2:
	var n := Vector2i(img.get_width(), img.get_height())
	var got: Array[Vector3] = []
	var rain: Array[int] = []
	for j in range(0, n.y, 6):
		for i in range(0, n.x, 6):
			var p := img.get_pixel(i, j)
			var pr: Array = map["pairs"][p.r8]
			if absi(p.g8 - 128) > 100 and pr[0 if p.g8 < 128 else 1] == id:
				got.append(Vector3(i, j, p.a8))
				rain.append(p.a8)
	if got.is_empty():
		return Vector2(INF, INF)
	rain.sort()
	var mid := float(rain[rain.size() / 2])
	got.sort_custom(func(a: Vector3, b: Vector3) -> bool:
		return absf(a.z - mid) + absf(img.get_pixel(int(a.x), int(a.y)).b8 - 128) * 0.3 < absf(b.z - mid) + absf(img.get_pixel(int(b.x), int(b.y)).b8 - 128) * 0.3)
	var bx: Array = map["box"]
	return Vector2(float(bx[0]) + (got[0].x + 0.5) * float(map["cell"]), float(bx[1]) + (got[0].y + 0.5) * float(map["cell"]))


func _run(only: String, time: int, wall: bool) -> void:
	var rules := BiomeSoils.read(BiomeSoils.RULES)
	var map := BiomeSoils.read(BiomeSoils.MAP + ".json")
	var img := Image.load_from_file(BiomeSoils.MAP + ".png")
	var mat := ShaderMaterial.new()
	mat.shader = load("res://esper/es_ground.gdshader")
	var plain: Shader = mat.shader
	print("soils ", BiomeSoils.switch_on(mat, Vector2.ZERO))
	mat.set_shader_parameter("climate_on", 1.0)
	mat.set_shader_parameter("strata_k", 1.0)
	mat.set_shader_parameter("rock_triplanar", 1.0)
	var mi := MeshInstance3D.new()
	mi.mesh = _mesh(cliff, 260.0, 4.0) if wall else _mesh(hill, HALF, STEP)
	mi.material_override = mat
	root.add_child(mi)
	var pole := MeshInstance3D.new()                    # as tall as a man
	var cyl := CylinderMesh.new()
	cyl.height = 1.8
	cyl.top_radius = 0.09
	cyl.bottom_radius = 0.09
	pole.mesh = cyl
	root.add_child(pole)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-33.0, 52.0, 0.0)
	sun.light_color = Color(1.0, 0.94, 0.84)
	sun.light_energy = 1.05
	sun.shadow_enabled = true
	root.add_child(sun)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.66, 0.80)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.62, 0.72, 0.86)
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.tonemap_white = 16.29
	we.environment = env
	root.add_child(we)
	var cam := Camera3D.new()
	cam.fov = 52.0
	root.add_child(cam)
	if time > 0:
		await _time(mat, plain, cam, time)
		quit(0)
		return
	for id: String in map["biomes"]:
		if only != "" and not only.split(",").has(id):
			continue
		var at := _place(map, img, id)
		if at.x == INF:
			print(id, ": no cell well inside it")
			continue
		# the height: half way from the lowest its own ground goes to where its high ground begins
		var b: Dictionary = rules["biomes"][id]
		var y := BiomeSoils.drawn_y(rules, float((b["high_m"] as Array)[0])) - 190.0
		mat.set_shader_parameter("noise_off", at)
		mi.position.y = y
		pole.position = Vector3(3.2, y + hill(3.2, 0.5) + 0.9, 0.5)
		pole.visible = not wall
		var looks := [["", Vector3(4.0, 4.6, 17.0), Vector3(-1.5, 3.2, -14.0), 52.0], ["_foot", Vector3(9.0, 1.7 + hill(9.0, 9.0), 9.0), Vector3(-3.0, 0.2, -6.0), 60.0]]
		if wall:
			looks = [["_wall", Vector3(60.0, 78.0, 235.0), Vector3(-10.0, 76.0, -95.0), 40.0]]
		for v: Array in looks:
			cam.fov = v[3]
			cam.look_at_from_position(v[1] + Vector3(0.0, y, 0.0), v[2] + Vector3(0.0, y, 0.0))
			for i in 3:
				await RenderingServer.frame_post_draw
			root.get_viewport().get_texture().get_image().save_png(out_dir.path_join(id + v[0] + ".png"))
		print("%s.png at %d, %d (%d mm a year)" % [id, at.x, at.y, BiomeSoils.at(map, img, at.x, at.y)["rain"]])
	quit(0)


## near (a walker's look down the slope) and far (the hill from 300 m), the two grounds in turn, twice over
func _time(mat: ShaderMaterial, plain: Shader, cam: Camera3D, n: int) -> void:
	print("renderer: %s" % RenderingServer.get_video_adapter_name())
	var soils: Shader = mat.shader
	var vp := root.get_viewport_rid()
	RenderingServer.viewport_set_measure_render_time(vp, true)
	mat.set_shader_parameter("noise_off", Vector2(-227040, -58848))
	mat.set_shader_parameter("forest_far", 1.0)
	mat.set_shader_parameter("tree_line", 2640.0)
	for v: Array in [["near", Vector3(2, 9, 26), Vector3(0, 0, 4), 60.0], ["far", Vector3(0, 210, 210), Vector3(0, 0, 0), 20.0]]:
		cam.fov = v[3]
		cam.look_at_from_position(v[1], v[2])
		var got := {"as it is": [], "by the rules": []}
		for turn in 3:                         # (the first turn only makes the pipelines)
			for k: String in got:
				mat.shader = plain if k == "as it is" else soils
				for i in (n + 3 if turn > 0 else 14):
					await RenderingServer.frame_post_draw
					if turn > 0 and i > 2:
						(got[k] as Array).append(RenderingServer.viewport_get_measured_render_time_gpu(vp))
		for k: String in got:
			(got[k] as Array).sort()
			print("%s, the ground %s: %.2f ms a frame" % [v[0], k, (got[k] as Array)[(got[k] as Array).size() / 2]])
