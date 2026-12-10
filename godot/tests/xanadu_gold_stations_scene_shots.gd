extends SceneTree
## A few in-scene views of the placed gold stations (godot/tests/xanadu_gold_stations_test.gd checks the placements): each
## view loads its settlement, finds the placed station and frames it from an offset in world metres off the station.
##   godot --path godot -s res://tests/xanadu_gold_stations_scene_shots.gd -- --out=<dir> [--only=<name>[,<name>...]]

## [name, scene, post (march posts) or "", station, eye offset, target offset]
const VIEWS := [
	["strongwall_assay_court", "res://xanadu_march_post.tscn", "strongwall", "xau_cementation_kiln", Vector3(10.0, 5.0, 5.0), Vector3(-2.5, 1.0, -4.0)],
	["strongwall_balance_case", "res://xanadu_march_post.tscn", "strongwall", "xau_sultans_assay_balance_case", Vector3(2.6, 1.9, 3.4), Vector3(0.0, 1.1, 0.0)],
	["march_south_placer", "res://xanadu_march_post.tscn", "march-south", "xau_rocker_cradle", Vector3(8.0, 4.0, 3.0), Vector3(0.0, 0.6, 3.6)],
	["gihon_mint", "res://gihon.tscn", "", "xau_mint_rolling_mill", Vector3(-9.5, 3.2, 11.0), Vector3(1.5, 0.8, 4.0)],
	["erewhon_goldwork", "res://erewhon.tscn", "", "xau_goldbeaters_block", Vector3(5.0, 3.6, -7.5), Vector3(5.0, 0.8, 0.4)],
	["qiblai_gilders_scaffold", "res://qiblai.tscn", "", "xau_gilders_roof_scaffold", Vector3(9.0, 6.5, 11.0), Vector3(-2.5, 6.0, 0.0)],
]
var _out := "user://shots"
var _only := ""
var _i := -1
var _frames := 0
var _scene: Node3D = null
var _scene_path := ""
var _cam: Camera3D = null


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			_out = a.trim_prefix("--out=")
		elif a.begins_with("--only="):
			_only = a.trim_prefix("--only=")
	DirAccess.make_dir_recursive_absolute(_out)
	_next()


func _next() -> void:
	_i += 1
	while _i < VIEWS.size() and _only != "" and not (str(VIEWS[_i][0]) in _only.split(",")):
		_i += 1
	if _i >= VIEWS.size():
		quit(0)
		return
	var v: Array = VIEWS[_i]
	if _scene == null or _scene_path != str(v[1]) or str(v[2]) != "":
		if _scene != null:
			_scene.queue_free()
		_scene = (load(str(v[1])) as PackedScene).instantiate() as Node3D
		_scene.set("enable_crowd", false)
		root.add_child(_scene)
		_scene_path = str(v[1])
	_frames = 0


func _process(_dt: float) -> bool:
	if _i >= VIEWS.size():
		return true
	var v: Array = VIEWS[_i]
	_frames += 1
	if _frames == 6 and str(v[2]) != "":
		_scene.call("load_post", str(v[2]))
	if _frames == 14:
		var rig: Node3D = null
		for n: Node in _scene.find_children("Station_*", "Node3D", true, false):
			if str(n.get("station_id")) == str(v[3]):
				rig = n as Node3D
		if rig == null:
			printerr("no station ", v[3], " in ", v[1])
			_next()
			return false
		if _cam == null:
			_cam = Camera3D.new()
			_cam.far = 4000.0
			root.add_child(_cam)
		var p := rig.global_position
		_cam.global_position = p + (v[4] as Vector3)
		_cam.look_at(p + (v[5] as Vector3), Vector3.UP)
		_cam.current = true
	if _frames > 14 and _cam != null:
		_cam.current = true
	if _frames == 60:
		var img: Image = root.get_texture().get_image()
		img.save_png(_out.path_join(str(v[0]) + ".png"))
		print("shot ", v[0])
		_next()
	return false
