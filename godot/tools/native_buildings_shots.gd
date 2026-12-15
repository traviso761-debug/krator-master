extends SceneTree
## GPU inspection shots of the native building packs (godot/data/buildings, written by tools/_native_building_kit.py):
##   godot --path godot --script res://tools/native_buildings_shots.gd -- --out=<dir> [--pack=<pack>] [--key=<key>]
## Lays every prototype of every pack (or one pack / one key) through KratorMultikitCity, as a town would, opens the doors,
## and per piece saves three PNGs: <key>_a.png (front three-quarter, from the street side), <key>_b.png (back
## three-quarter, the far corner) and <key>_in.png (inside the first enclosed room, from its front looking in, interior
## lights on; the eye a step in and to the right of the room's middle, looking at its back left). Prints NATIVE_SHOT_OK <png> per shot. Not headless (needs the GPU).

const DIR := "res://data/buildings"
const SPACING := 90.0

var out_dir := ""
var pack_filter := ""
var key_filter := ""
var city: KratorMultikitCity = null
var city_root: Node3D = null
var cam: Camera3D = null
var sun: DirectionalLight3D = null
var shots: Array = []          # {name, eye, at, fov, interior}
var _i := -1
var _wait := 0
var _warm := 0


func _initialize() -> void:
	for raw in OS.get_cmdline_user_args():
		var a := String(raw)
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.begins_with("--pack="):
			pack_filter = a.trim_prefix("--pack=")
		elif a.begins_with("--key="):
			key_filter = a.trim_prefix("--key=")
	if out_dir == "":
		push_error("native_buildings_shots: --out=<dir> needed")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(out_dir)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	_lights()
	city = KratorMultikitCity.new(DIR)
	var lots: Array = []
	var i := 0
	var files := DirAccess.get_files_at(DIR)
	files.sort()
	for f in files:
		if not f.ends_with(".glb.json"):
			continue
		var pk := f.trim_suffix(".glb.json")
		if pack_filter != "" and pk != pack_filter:
			continue
		var doc: Dictionary = KData.read_json(DIR + "/" + f)
		var protos: Dictionary = doc.get("prototypes", {})
		var keys := protos.keys()
		keys.sort()
		for pkey in keys:
			var pm: Dictionary = protos[pkey]
			if key_filter != "" and str(pm["key"]) != key_filter:
				continue
			var x := float(i % 6) * SPACING
			var z := float(i / 6) * SPACING
			lots.append({"kit": pk, "key": str(pm["key"]), "v": int(pm["v"]), "x": x, "z": z, "ry": 0.0, "tag": "%s_%d" % [pk, i]})
			_plan_shots(str(pm["key"]), pm, Vector3(x, 0, z))
			i += 1
	city_root = city.build_plan({"lots": lots})
	root.add_child(city_root)
	KratorKitDoors.set_all_open(city_root.get_meta("door_rig", {}), 1.0, true)
	# a ground plane
	var g := MeshInstance3D.new()
	var pm2 := PlaneMesh.new()
	pm2.size = Vector2(SPACING * 8.0, SPACING * (ceil(float(i) / 6.0) + 2.0))
	g.mesh = pm2
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.42, 0.40, 0.34)
	gm.roughness = 0.95
	g.material_override = gm
	g.position = Vector3(SPACING * 2.5, -0.01, SPACING * ceil(float(i) / 6.0) * 0.5)
	root.add_child(g)
	cam = Camera3D.new()
	cam.fov = 60.0
	cam.near = 0.05
	cam.far = 3000.0
	cam.current = true
	root.add_child(cam)
	print("NATIVE_SHOTS pieces=%d shots=%d" % [i, shots.size()])


func _plan_shots(key: String, pm: Dictionary, o: Vector3) -> void:
	var b: Array = pm["lighting"]["bounds"]
	var lo := Vector3(float(b[0]), float(b[1]), float(b[2])) + o
	var hi := Vector3(float(b[3]), float(b[4]), float(b[5])) + o
	var c := (lo + hi) * 0.5
	var ext := (hi - lo)
	var r := maxf(ext.x, ext.z) * 0.5
	var d := r * 1.9 + 4.0
	var at := Vector3(c.x, lo.y + ext.y * 0.38, c.z)
	shots.append({"name": key + "_a", "eye": at + Vector3(d * 0.62, ext.y * 0.55 + 2.0, d * 0.95), "at": at, "fov": 58.0, "interior": false})
	shots.append({"name": key + "_b", "eye": at + Vector3(-d * 0.75, ext.y * 0.75 + 3.0, -d * 0.8), "at": at, "fov": 58.0, "interior": false})
	# inside: the first enclosed room, eye near its front edge at 1.6 m, looking to its back
	var rooms: Array = pm.get("rooms", [])
	var room: Dictionary = {}
	for r_v in rooms:
		if bool((r_v as Dictionary).get("enclosed", true)):
			room = r_v
			break
	if room.is_empty():
		return
	var rb: Array = room["box"]
	var y := float(rb[1]) + 1.6
	# a step in from the front wall and off the middle, so the open door leaves stay out of the frame
	var rw := float(rb[3]) - float(rb[0])
	var rd := float(rb[5]) - float(rb[2])
	var eye := o + Vector3((float(rb[0]) + float(rb[3])) * 0.5 + rw * 0.24, y, float(rb[5]) - minf(1.5, rd * 0.3))
	var tgt := o + Vector3((float(rb[0]) + float(rb[3])) * 0.5 - rw * 0.2, y - 0.4, float(rb[2]) + 0.3)
	shots.append({"name": key + "_in", "eye": eye, "at": tgt, "fov": 78.0, "interior": true})


func _lights() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.30, 0.47, 0.76)
	psm.sky_horizon_color = Color(0.74, 0.80, 0.86)
	psm.ground_horizon_color = Color(0.55, 0.52, 0.48)
	psm.ground_bottom_color = Color(0.25, 0.23, 0.2)
	sky.sky_material = psm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.7
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.ssao_enabled = true
	we.environment = env
	root.add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, 38.0, 0.0)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 160.0
	root.add_child(sun)


func _process(dt: float) -> bool:
	if city_root == null:
		return false
	if _i >= 0:
		KratorMultikitCity.update_lighting(city_root, cam.global_position, deg_to_rad(42.0), "auto", 0.0)
		KratorMultikitCity.update_doors(city_root, dt)
	if _warm < 10:
		_warm += 1
		if _warm == 10:
			_next()
		return false
	_wait -= 1
	if _wait <= 0:
		var j: Dictionary = shots[_i]
		var img := root.get_viewport().get_texture().get_image()
		var p := out_dir.path_join(str(j["name"]) + ".png")
		img.save_png(p)
		print("NATIVE_SHOT_OK ", p)
		_next()
	return false


func _next() -> void:
	_i += 1
	if _i >= shots.size():
		quit(0)
		return
	var j: Dictionary = shots[_i]
	cam.fov = float(j["fov"])
	cam.look_at_from_position(j["eye"], j["at"], Vector3.UP)
	_wait = 14
