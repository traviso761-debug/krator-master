extends SceneTree
## In-scene views of the Rift war's pieces where xanadu_march_post.gd places them (rift_war_stations_test.gd checks the
## placements): each site with its bronze field guns (FIELD_GUNS), each gun on its deck, and the barded cataphracts on
## their picket line (CATAPHRACTS).
##   godot --path godot --rendering-driver opengl3 --resolution 1000x700 -s res://tests/rift_war_posts_shots.gd -- --out=<dir>
##     [--only=<name>[,<name>...]]

## [name, post, what, index, eye, target]. what "gun": eye and target in gun `index`'s own frame (+z its muzzle's way);
## "guns": world offsets off the centre of the post's guns; "picket": world offsets off the middle of the picket line
const VIEWS := [
	["march_west_overview", "march-west", "guns", 0, Vector3(-38.0, 26.0, 44.0), Vector3(10.0, -6.0, -4.0)],
	["march_west_gun_front", "march-west", "gun", 0, Vector3(4.0, 3.2, 9.0), Vector3(0.0, 0.8, 0.0)],
	["march_west_gun_deck", "march-west", "gun", 0, Vector3(3.5, 4.0, -6.0), Vector3(0.0, 0.8, 0.5)],
	["march_west_cataphracts", "march-west", "picket", 0, Vector3(-9.0, 3.4, -7.5), Vector3(0.6, 0.9, 0.0)],
	["march_south_overview", "march-south", "guns", 0, Vector3(30.0, 22.0, -46.0), Vector3(0.0, -4.0, 8.0)],
	["march_south_gun", "march-south", "gun", 0, Vector3(4.0, 3.2, 9.0), Vector3(0.0, 0.8, 0.0)],
	["strongwall_overview", "strongwall", "guns", 0, Vector3(40.0, 70.0, -150.0), Vector3(0.0, -10.0, 0.0)],
	["strongwall_gorge_guns", "strongwall", "gun", 0, Vector3(-4.0, 6.0, 14.0), Vector3(-7.5, 0.5, 0.0)],
	["strongwall_qiblai_gate_gun", "strongwall", "gun", 2, Vector3(4.0, 3.2, 9.0), Vector3(0.0, 0.8, 0.0)],
	["strongwall_cataphracts", "strongwall", "picket", 0, Vector3(-10.0, 4.0, -9.0), Vector3(0.6, 0.9, 0.0)],
]
var _out := "user://shots"
var _only := ""
var _i := -1
var _frames := 0
var _scene: Node3D = null
var _post := ""
var _cam: Camera3D = null


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
		elif a.begins_with("--only="):
			_only = a.trim_prefix("--only=")
	DirAccess.make_dir_recursive_absolute(_out)
	_scene = (load("res://xanadu_march_post.tscn") as PackedScene).instantiate() as Node3D
	_scene.set("enable_crowd", false)
	root.add_child(_scene)
	_next()


func _next() -> void:
	_i += 1
	while _i < VIEWS.size() and _only != "" and not (str(VIEWS[_i][0]) in _only.split(",")):
		_i += 1
	if _i >= VIEWS.size():
		quit(0)
		return
	_frames = 0


func _guns() -> Array:
	var guns: Array = []
	for n: Node in _scene.find_children("Station_*", "Node3D", true, false):
		if str(n.get("station_id")) == "xw_bronze_field_gun_carriage":
			guns.append(n)
	guns.sort_custom(func(a: Node, b: Node) -> bool: return str(a.name) < str(b.name))
	return guns


func _aim() -> bool:
	var v: Array = VIEWS[_i]
	var what := str(v[2])
	var eye := Vector3.ZERO
	var at := Vector3.ZERO
	if what == "gun":
		var guns := _guns()
		if int(v[3]) >= guns.size():
			return false
		var xf := (guns[int(v[3])] as Node3D).global_transform
		eye = xf * (v[4] as Vector3)
		at = xf * (v[5] as Vector3)
	elif what == "guns":
		var guns := _guns()
		if guns.is_empty():
			return false
		var c := Vector3.ZERO
		for g: Node3D in guns:
			c += g.global_position
		c /= float(guns.size())
		eye = c + (v[4] as Vector3)
		at = c + (v[5] as Vector3)
	else:
		var horses := _scene.find_children("Cataphract_*", "Node3D", true, false)
		if horses.is_empty():
			return false
		var c := Vector3.ZERO
		for h: Node3D in horses:
			c += h.global_position
		c /= float(horses.size())
		eye = c + (v[4] as Vector3)
		at = c + (v[5] as Vector3)
	if _cam == null:
		_cam = Camera3D.new()
		_cam.far = 4000.0
		_cam.fov = 55.0
		root.add_child(_cam)
	_cam.global_position = eye
	_cam.look_at(at, Vector3.UP)
	_cam.current = true
	return true


func _process(_dt: float) -> bool:
	if _i >= VIEWS.size():
		return true
	var v: Array = VIEWS[_i]
	_frames += 1
	if _frames == 2 and _post != str(v[1]):
		_scene.call("load_post", str(v[1]))
		_post = str(v[1])
	if _frames == 10 and not _aim():
		printerr("nothing to frame for ", v[0])
		_next()
		return false
	if _frames > 10 and _cam != null:
		_cam.current = true
		# the HUD's chrome off for a clean picture
		var ui: Variant = _scene.get("ui")
		if ui is Object and (ui as Object).has_method("set_chrome_visible"):
			(ui as Object).call("set_chrome_visible", false)
	if _frames == 24:
		var img: Image = root.get_texture().get_image()
		img.save_png(_out.path_join(str(v[0]) + ".png"))
		print("shot ", v[0])
		_next()
	return false
