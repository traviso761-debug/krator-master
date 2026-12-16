extends SceneTree
## The rock scatter's proof shots (krator/rocks; the rock placement research, phase E). Windowed, on a GPU lane:
##   godot --path godot --resolution 1600x900 -s res://tests/third_party/rock_scatter_shots.gd -- --out=<dir>
## On the made ground (rock_test_ground.gd: an apron under an escarpment, a cold plateau with knobs, a lake, a wet strip):
##   rocks-remix          one boulder twelve ways: scale, tilt, burial, mirror, look, value jitter, cover bias, wet line
##   rocks-formations     tor, outcrop and rubble, in granite and sandstone
##   rocks-talus          talus under the face (the face drawn as rock, the rocks at its foot)
##   rocks-riverbed       the wet strip's bars, their wet line
##   rocks-plateau        erratics and tors on the cold plateau, snow on their tops
##   rocks-sandstone      the warm south's meadow scatter
##   rocks-lod-<d>        one tor from 50, 200, 800 and 2,000 m
##   rocks-contact        a talus boulder close up: no air at its foot
##   station-ico / station-ktp   the station's landform pass with its icosphere boulders, then the packs' (phase A)

const Scatter := preload("res://krator/rocks/krock_scatter.gd")
const Cat := preload("res://krator/rocks/krock_catalog.gd")
const Form := preload("res://krator/rocks/krock_formation.gd")
const Stream := preload("res://krator/rocks/krock_stream.gd")
const Ground := preload("res://tests/third_party/rock_test_ground.gd")
const Landforms := preload("res://krator/biome_testbed_landforms.gd")

var out_dir := ""
var cam: Camera3D
var G: RefCounted
var world: Node3D
var lineup: Node3D
var stream
var _steps: Array[Callable] = []
var _wait := 0
var _lf: Node3D


func _initialize() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
	DirAccess.make_dir_recursive_absolute(out_dir)
	if not Cat.KTP.licensed_present():
		print("ROCK SHOTS SKIP: no licensed packs")
		quit(0)
		return
	G = Ground.new()
	var root3 := Node3D.new()
	root.add_child(root3)
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	env.fog_enabled = true
	env.fog_density = 0.00025
	we.environment = env
	root3.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.shadow_enabled = true
	sun.light_energy = 1.4
	sun.rotation_degrees = Vector3(-36, -40, 0)
	sun.directional_shadow_max_distance = 600.0
	root3.add_child(sun)
	cam = Camera3D.new()
	cam.fov = 50.0
	cam.far = 6000.0
	root3.add_child(cam)
	cam.current = true
	world = Node3D.new()
	root3.add_child(world)
	lineup = Node3D.new()
	root3.add_child(lineup)
	_steps.append(_remix)
	_steps.append(_shot.bind("rocks-remix"))
	_steps.append(_formations)
	_steps.append(_shot.bind("rocks-formations"))
	_steps.append(_build_world)
	_steps.append(_view.bind(Vector3(56.0, 4.0, -64.0), Vector3(84.0, 11.0, -36.0), "talus"))
	_steps.append(_shot.bind("rocks-talus"))
	_steps.append(_view.bind(Vector3(4.0, 7.0, 172.0), Vector3(14.0, 0.0, 200.0), "riverbed"))
	_steps.append(_shot.bind("rocks-riverbed"))
	_steps.append(_view.bind(Vector3(140.0, 62.0, -80.0), Vector3(260.0, 44.0, 10.0), "plateau"))
	_steps.append(_shot.bind("rocks-plateau"))
	_steps.append(_view.bind(Vector3(-90.0, 9.0, -230.0), Vector3(-40.0, 0.0, -290.0), "sandstone"))
	_steps.append(_shot.bind("rocks-sandstone"))
	for d in [50.0, 200.0, 800.0, 2000.0]:
		_steps.append(_lod.bind(d))
		_steps.append(_shot.bind("rocks-lod-%d" % int(d)))
	_steps.append(_contact)
	_steps.append(_shot.bind("rocks-contact"))
	_steps.append(_station.bind(false))
	_steps.append(_shot.bind("station-ico"))
	_steps.append(_station.bind(true))
	_steps.append(_shot.bind("station-ktp"))


func _process(_dt: float) -> bool:
	if _wait > 0:
		_wait -= 1
		return false
	if _steps.is_empty():
		print("ROCK SHOTS DONE ", out_dir)
		quit(0)
		return true
	var f: Callable = _steps.pop_front()
	f.call()
	_wait = 14
	return false


func _shot(name: String) -> void:
	root.get_viewport().get_texture().get_image().save_png(out_dir.path_join(name + ".png"))
	print("shot ", name)


func _flat_ground(parent: Node3D, size: float) -> void:
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(size, size)
	g.mesh = pm
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.34, 0.31, 0.24)
	m.roughness = 0.95
	g.material_override = m
	parent.add_child(g)


## one instanced rock on the scatter's material, its signal given
func _mm_one(parent: Node3D, mesh: Mesh, mat: Material, xf: Transform3D, col: Color, custom: Color) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.use_custom_data = true
	mm.mesh = mesh
	mm.instance_count = 1
	mm.set_instance_transform(0, xf)
	mm.set_instance_color(0, col)
	mm.set_instance_custom_data(0, custom)
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = mat
	parent.add_child(mmi)


func _remix() -> void:
	_flat_ground(lineup, 80.0)
	var D := Cat.data()
	var key := "godot-rock-pack-1/boulder_c"
	var grey := Color(0.5, 0.49, 0.47).srgb_to_linear()
	var soil := Color(0.34, 0.31, 0.24).srgb_to_linear()
	# [scale, sy, tilt deg, bury frac, mirror, geo, cover, jitter, bias, wet]
	var V := [
		[1.0, 1.0, 0, 0.1, false, "granite", "bare", 0.5, 0.5, null],
		[1.6, 0.8, 0, 0.1, false, "granite", "moss", 0.5, 0.5, null],
		[0.7, 1.2, 0, 0.1, true, "granite", "moss", 0.5, 0.9, null],
		[1.0, 1.0, 18, 0.15, false, "basalt", "snow", 0.5, 0.5, null],
		[1.2, 0.7, 0, 0.4, true, "basalt", "snow", 0.2, 0.2, null],
		[1.3, 1.0, 0, 0.7, false, "granite", "lichen", 0.8, 0.5, null],
		[1.0, 1.0, 0, 0.1, false, "sandstone", "sand", 0.5, 0.5, null],
		[1.0, 0.9, 10, 0.1, true, "redsand", "bare", 0.5, 0.5, null],
		[1.0, 1.0, 0, 0.1, false, "limestone", "lichen", 0.1, 0.5, null],
		[1.0, 1.0, 0, 0.1, false, "limestone", "moss", 0.9, 0.9, null],
		[1.1, 0.8, 0, 0.2, false, "granite", "moss", 0.5, 0.7, 0.6],
		[0.9, 1.0, 0, 0.1, true, "basalt", "bare", 0.5, 0.5, 0.35],
	]
	var m: Dictionary = (D["meta"] as Dictionary)[key]
	var x := 0.0
	for i in V.size():
		var v: Array = V[i]
		var mir: bool = v[4]
		var va := Cat.variant(key, mir)
		var s := 1.6 / maxf(float(m["r"]), 0.05) * float(v[0])
		var B := Basis(Vector3(0, 0, 1), deg_to_rad(float(v[2]))) * Basis(Vector3.UP, float(i) * 0.7) * Basis.from_scale(Vector3(s, s * float(v[1]), s))
		var sup := Form.sup_of(D, key, mir)
		var low := Scatter.low_points(B, sup)
		var y := INF
		var lo := INF
		var hi := -INF
		for q: Vector3 in low:
			y = minf(y, -q.y)
		for q: Vector3 in sup:
			lo = minf(lo, (B * q).y)
			hi = maxf(hi, (B * q).y)
		y -= (hi - lo) * float(v[3])
		var xf := Transform3D(B, Vector3(x - 21.0, y, 0.0))
		var rc := Color(0.66, 0.54, 0.42).srgb_to_linear() if str(v[5]).contains("sand") else grey
		_mm_one(lineup, va["mesh"], Cat.material(key.get_slice("/", 0), v[5], v[6]), xf, Color(rc.r, rc.g, rc.b, 0.0),
			Color(soil.r, soil.g, soil.b, Scatter.pack_signal(v[7], v[8], v[9])))
		x += 3.9
	cam.position = Vector3(0.0, 9.0, 26.0)
	cam.look_at(Vector3(0.0, 1.0, 0.0))


func _formations() -> void:
	for c in lineup.get_children():
		c.free()
	_flat_ground(lineup, 120.0)
	var D := Cat.data()
	var soil := Color(0.34, 0.31, 0.24).srgb_to_linear()
	var x := -30.0
	for geo: String in ["granite", "sandstone"]:
		for recipe: String in ["tor", "outcrop", "rubble"]:
			var bk := Form.bake(D, recipe, geo, 1)
			if bk.is_empty():
				continue
			var L := Form.layout(D, recipe, geo, 1)
			var y := INF
			for q: Vector3 in Scatter.low_points(Basis.IDENTITY, L["sup"]):
				y = minf(y, -q.y)
			var rc := (Color(0.66, 0.54, 0.42) if geo == "sandstone" else Color(0.5, 0.49, 0.47)).srgb_to_linear()
			_mm_one(lineup, bk["mesh"], Cat.material(str(bk["set"]), geo, "lichen" if geo == "granite" else "sand"),
				Transform3D(Basis.IDENTITY, Vector3(x, y - float(L["h"]) * 0.1, 0.0)), Color(rc.r, rc.g, rc.b, 0.0),
				Color(soil.r, soil.g, soil.b, Scatter.pack_signal(0.5, 0.5, null)))
			x += maxf(float(L["r"]) * 2.4, 9.0)
	cam.position = Vector3(x * 0.5 - 15.0, 16.0, 46.0)
	cam.look_at(Vector3(x * 0.5 - 15.0, 2.0, 0.0))


## the made ground as a mesh (3 m core, 16 m skirt to 2.4 km), coloured by its own roles: rock where the ground shader would
## draw it (up < 0.65), snow on the cold plateau, grass north, dry soil south, a lake plane
func _build_world() -> void:
	for c in lineup.get_children():
		c.free()
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.roughness = 0.95
	for spec: Array in [[-350.0, -330.0, 450.0, 330.0, 3.0, 0.0], [-2400.0, -2400.0, 2400.0, 2400.0, 16.0, -0.6]]:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var x0: float = spec[0]
		var z0: float = spec[1]
		var c: float = spec[4]
		var nx := int((float(spec[2]) - x0) / c)
		var nz := int((float(spec[3]) - z0) / c)
		for j in nz + 1:
			for i in nx + 1:
				var x := x0 + i * c
				var z := z0 + j * c
				var up := Scatter.normal_at(G, x, z).y
				var h: float = G.call("height_at", x, z)
				var col := Color(0.36, 0.40, 0.22) if z > 0.0 else Color(0.50, 0.43, 0.30)
				if x > 105.0:
					col = Color(0.86, 0.88, 0.92)
				if up < 0.65:
					col = Color(0.40, 0.39, 0.37) if x < 95.0 or x > 101.0 else Color(0.24, 0.24, 0.26)
				if float(G.call("wet_at", x, z)) > 0.5:
					col = Color(0.30, 0.30, 0.22)
				st.set_color(col.srgb_to_linear())
				st.set_normal(Scatter.normal_at(G, x, z))
				st.add_vertex(Vector3(x, h + float(spec[5]), z))
		for j in nz:
			for i in nx:
				var a := j * (nx + 1) + i
				var b := a + 1
				var d := a + nx + 1
				var e := d + 1
				st.add_index(a); st.add_index(b); st.add_index(d)
				st.add_index(b); st.add_index(e); st.add_index(d)
		var mi := MeshInstance3D.new()
		mi.mesh = st.commit()
		mi.material_override = mat
		world.add_child(mi)
	var lake := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(150.0, 200.0)
	lake.mesh = pm
	var wm := StandardMaterial3D.new()
	wm.albedo_color = Color(0.10, 0.18, 0.22, 0.82)
	wm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	wm.roughness = 0.05
	lake.material_override = wm
	lake.position = Vector3(-225.0, -2.0, 0.0)
	world.add_child(lake)
	stream = Stream.new()
	world.add_child(stream)
	stream.setup(G, {"seed": 1234, "slope_shift": 0.15, "keep_rects": [Rect2(-30.0, -30.0, 60.0, 60.0)], "keep_discs": [[-120.0, 250.0, 20.0]]})


func _view(eye: Vector3, at: Vector3, what: String) -> void:
	stream.plan_now(eye)
	cam.position = eye
	cam.look_at(at)
	print("view ", what, " ", stream.get("stats"))


func _lod(d: float) -> void:
	var o: Vector3 = Vector3(250.0, 44.0, 0.0)
	var hit: Dictionary = stream.nearest("outcrop", o)
	if not hit.is_empty():
		o = (hit["xf"] as Transform3D).origin
	var dir := Vector3(-0.8, 0.0, -0.6).normalized()
	var e := o + dir * d
	e.y = maxf(float(G.call("height_at", e.x, e.z)), o.y) + 4.0 + d * 0.08
	stream.plan_now(e)
	cam.position = e
	cam.look_at(o + Vector3(0.0, 3.0, 0.0))


func _contact() -> void:
	var at := Vector3(80.0, 10.0, 0.0)
	stream.plan_now(at)
	var hit: Dictionary = stream.nearest("talus", at, 1.0)
	if hit.is_empty():
		hit = stream.nearest("talus", at)
	if hit.is_empty():
		return
	var o: Vector3 = (hit["xf"] as Transform3D).origin
	var r := float(hit["r"])
	var e := o + Vector3(-r * 2.6, 0.0, r * 1.4)
	e.y = float(G.call("height_at", e.x, e.z)) + maxf(r * 0.6, 1.0)
	cam.position = e
	cam.look_at(Vector3(o.x, float(G.call("height_at", o.x, o.z)) + r * 0.25, o.z))


## the station's landform pass round the apron (phase A): icospheres, then the packs; the scatter hidden for both
func _station(ktp: bool) -> void:
	stream.visible = false
	if _lf != null:
		_lf.free()
	_lf = Landforms.new()
	_lf.set("ktp_rocks", ktp)
	world.add_child(_lf)
	_lf.call("bind", G, Vector3(0.0, 0.0, 0.0))
	cam.position = Vector3(30.0, 14.0, 60.0)
	cam.look_at(Vector3(85.0, 8.0, 20.0))
	print("station ", "ktp" if ktp else "ico", " ", _lf.get("landform_counts"))
