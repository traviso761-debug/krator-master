extends SceneTree
# tools/pack/engines/godot/shot_scenes.gd: each scene of a pack built with the pack's own CampLayout.place_scene and
# shot from each of its cameras on the GPU, by day. Run by tools/pack/godot_shots.py (a throwaway project, the GPU
# lane), never by hand in the repo:
#   godot --path <project> --resolution 1600x900 --script res://shot_scenes.gd -- <pack folder> <out folder>

var _pack: String
var _out: String
var _jobs: Array = []
var _frame: int = 0
var _holder: Node3D
var _cams: Array = []
var _cam_i: int = 0
var _scene_name: String = ""
var _started: bool = false

func _process(_dt: float) -> bool:
	if not _started:
		_started = true
		var args: PackedStringArray = OS.get_cmdline_user_args()
		_pack = args[0]
		_out = args[1]
		var man: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_pack.path_join("manifest.json")))
		for s: Dictionary in man.get("scenes", []):
			_jobs.append(s)
		_world()
		return false
	_frame += 1
	if _holder == null:
		if _jobs.is_empty():
			print("shot_scenes: done")
			quit(0)
			return true
		var s: Dictionary = _jobs.pop_front()
		_scene_name = String(s["name"])
		var scene: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(_pack.path_join(String(s["file"]))))
		_holder = Node3D.new()
		_holder.name = _scene_name
		root.add_child(_holder)
		var rule: Script = load("res://camp_layout.gd")
		var made: Array = rule.call("place_scene", scene, _pack, _holder)
		print("shot_scenes: %s, %d pieces" % [_scene_name, made.size()])
		_cams = []
		for n: Node in _holder.get_children():
			if n is Camera3D:
				_cams.append(n)
		_cam_i = 0
		_frame = 0
		return false
	if _cam_i < _cams.size():
		var cam: Camera3D = _cams[_cam_i]
		if _frame == 1:
			cam.current = true
		if _frame == 12:
			var img: Image = root.get_texture().get_image()
			var path: String = _out.path_join("%s_%s.png" % [_scene_name, cam.name])
			img.save_png(path)
			print("shot_scenes: ", path)
			_cam_i += 1
			_frame = 0
		return false
	_holder.free()
	_holder = null
	return false

func _world() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	sky.sky_material = ProceduralSkyMaterial.new()
	e.background_mode = Environment.BG_SKY
	e.sky = sky
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42.0, 35.0, 0.0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 220.0
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(600.0, 600.0)
	ground.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.55, 0.48, 0.36)
	gm.roughness = 0.95
	ground.material_override = gm
	root.add_child(ground)
