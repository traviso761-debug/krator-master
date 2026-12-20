extends SceneTree
## GPU inspection shots of the native building packs (godot/data/buildings, written by tools/_native_building_kit.py):
##   godot --path godot --script res://tools/native_buildings_shots.gd -- --out=<dir> [--pack=<pack>[,<pack>..]] [--key=<key>[,<key>..]]
## Lays every prototype of every pack (or the named packs / keys) through KratorMultikitCity, as a town would, opens the
## doors, and per piece saves three PNGs: <key>_a.png (front three-quarter, from the street side), <key>_b.png (back
## three-quarter, the far corner) and <key>_in.png (inside, interior lights on: the eye where a door's walk-in -- the
## first whose room runs on 3 m ahead of it, else the deepest -- ends inside an enclosed room (a door's walk lane is kept clear of fittings), looking on along the walk; a piece with
## no such door looks into its first enclosed room from its front). Prints NATIVE_SHOTS_PACKS <packs> and NATIVE_SHOT_OK
## <png> per shot. --pack= / --key= are read from the user args (after --) or, failing that, the engine args. Not
## headless (needs the GPU). --night: the same shots at night (a faint moon, the lamps at full: the leak check for
## interior light on outside faces, kit_lighting.gd INDOOR LAYERS).

const DIR := "res://data/buildings"
const SPACING := 90.0

var out_dir := ""
var pack_filter: Array = []
var key_filter: Array = []
var city: KratorMultikitCity = null
var city_root: Node3D = null
var cam: Camera3D = null
var sun: DirectionalLight3D = null
var shots: Array = []          # {name, eye, at, fov, interior}
var _i := -1
var _wait := 0
var _warm := 0
var night := false


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty():
		args = OS.get_cmdline_args()
	for raw in args:
		var a := String(raw)
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.begins_with("--pack="):
			pack_filter = Array(a.trim_prefix("--pack=").split(",", false))
		elif a.begins_with("--key="):
			key_filter = Array(a.trim_prefix("--key=").split(",", false))
		elif a == "--night":
			night = true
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
	var rendered: Array = []
	for f in files:
		if not f.ends_with(".glb.json"):
			continue
		var pk := f.trim_suffix(".glb.json")
		if not pack_filter.is_empty() and not (pk in pack_filter):
			continue
		rendered.append(pk)
		var doc: Dictionary = KData.read_json(DIR + "/" + f)
		var protos: Dictionary = doc.get("prototypes", {})
		var keys := protos.keys()
		keys.sort()
		for pkey in keys:
			var pm: Dictionary = protos[pkey]
			if not key_filter.is_empty() and not (str(pm["key"]) in key_filter):
				continue
			var x := float(i % 6) * SPACING
			var z := float(i / 6) * SPACING
			lots.append({"kit": pk, "key": str(pm["key"]), "v": int(pm["v"]), "x": x, "z": z, "ry": 0.0, "tag": "%s_%d" % [pk, i]})
			_plan_shots(str(pm["key"]), pm, Vector3(x, 0, z))
			i += 1
	print("NATIVE_SHOTS_PACKS ", ",".join(PackedStringArray(rendered)))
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
	# inside: where the first door's walk-in ends inside an enclosed room (its lane is clear of fittings), 1.6 m up,
	# looking on along the walk
	var rooms: Array = pm.get("rooms", [])
	var best_room_ahead := -1.0
	var best_shot: Dictionary = {}
	for pd_v in (pm["lighting"].get("portals", []) as Array):
		var pd: Dictionary = pd_v
		if str(pd.get("kind", "")) != "door" or not pd.has("walkTo"):
			continue
		var wt: Array = pd["walkTo"]
		var wf: Array = pd["walkFrom"]
		var p_to := Vector3(float(wt[0]), float(wt[1]), float(wt[2]))
		var dir := Vector3(p_to.x - float(wf[0]), 0.0, p_to.z - float(wf[2])).normalized()
		var ahead := -1.0
		for r_v in rooms:
			var rr: Dictionary = r_v
			var bb: Array = rr["box"]
			if bool(rr.get("enclosed", true)) and p_to.x > float(bb[0]) and p_to.x < float(bb[3]) and p_to.z > float(bb[2]) \
					and p_to.z < float(bb[5]) and p_to.y > float(bb[1]) - 0.3 and p_to.y < float(bb[4]):
				# how far the room runs on ahead of the walk-in (a shop's partition 0.4 m on faces the lens)
				var ax := INF if absf(dir.x) < 1e-4 else ((float(bb[3]) - p_to.x) / dir.x if dir.x > 0.0 else (float(bb[0]) - p_to.x) / dir.x)
				var az := INF if absf(dir.z) < 1e-4 else ((float(bb[5]) - p_to.z) / dir.z if dir.z > 0.0 else (float(bb[2]) - p_to.z) / dir.z)
				ahead = minf(ax, az)
				break
		if ahead <= best_room_ahead:
			continue
		best_room_ahead = ahead
		var e2 := o + p_to + Vector3(0, 1.6, 0) - dir * 0.2
		best_shot = {"name": key + "_in", "eye": e2, "at": e2 + dir * 4.0 + Vector3(0, -0.45, 0), "fov": 78.0, "interior": true}
		if ahead >= 3.0:
			break
	if not best_shot.is_empty():
		shots.append(best_shot)
		return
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
	if night:
		psm.sky_top_color = Color(0.010, 0.014, 0.030)
		psm.sky_horizon_color = Color(0.030, 0.036, 0.055)
		psm.ground_horizon_color = Color(0.020, 0.020, 0.024)
		psm.ground_bottom_color = Color(0.008, 0.008, 0.010)
		psm.sky_energy_multiplier = 0.6
		env.ambient_light_energy = 0.25
	we.environment = env
	root.add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, 38.0, 0.0)
	sun.light_energy = 1.6
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 160.0
	if night:   # a faint cool moon, so the walls read and a lamp's warm light on them stands out
		sun.light_color = Color(0.62, 0.70, 0.95)
		sun.light_energy = 0.05
	root.add_child(sun)


func _process(dt: float) -> bool:
	if city_root == null:
		return false
	if _i >= 0:
		KratorMultikitCity.update_lighting(city_root, cam.global_position, deg_to_rad(-20.0 if night else 42.0), "auto", 0.0)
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
