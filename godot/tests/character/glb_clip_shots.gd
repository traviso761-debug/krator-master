extends SceneTree
## Frames of a clip in a rigged .glb, for the eye (a Meshy Text to Motion trial, core/charactermodels/tools/meshy.py `motion`).
## Windowed:  <godot> --path godot --resolution 640x720 --script res://tests/character/glb_clip_shots.gd
## CLIP_GLB: the file; CLIP_SHOT: the path stem; CLIP_N: how many frames, spread over the clip (8).
var player: AnimationPlayer = null
var clip := ""
var n := 8
var k := 0
var f := 0


func _find(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for c in node.get_children():
		var r := _find(c)
		if r != null:
			return r
	return null


func _initialize() -> void:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(OS.get_environment("CLIP_GLB"), st) != OK:
		print("FAIL  cannot read ", OS.get_environment("CLIP_GLB"))
		quit(1)
		return
	var scene := doc.generate_scene(st)
	root.add_child(scene)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.55, 0.6, 0.66)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.7, 0.7, 0.7)
	env.environment = e
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40.0, 30.0, 0.0)
	root.add_child(sun)
	var ground := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(30.0, 30.0)
	ground.mesh = pm
	root.add_child(ground)
	var cam := Camera3D.new()
	cam.fov = 40.0
	root.add_child(cam)
	cam.look_at_from_position(Vector3(2.6, 1.3, 3.4), Vector3(0.0, 0.9, 0.0))
	cam.make_current()
	player = _find(scene)
	if OS.get_environment("CLIP_N") != "":
		n = int(OS.get_environment("CLIP_N"))
	if player != null:
		var names := player.get_animation_list()
		print("clips: ", names)
		clip = names[names.size() - 1]
		for nm in names:
			print("  %s  %.2f s, %d tracks" % [nm, player.get_animation(nm).length, player.get_animation(nm).get_track_count()])


func _process(_dt: float) -> bool:
	if player == null:
		return true
	f += 1
	if f % 6 == 1:
		var len := player.get_animation(clip).length
		player.play(clip)
		player.seek(len * float(k) / float(maxi(1, n - 1)) * 0.999, true)
		player.pause()
	if f % 6 == 5:
		root.get_texture().get_image().save_png("%s-%02d.png" % [OS.get_environment("CLIP_SHOT"), k])
		k += 1
		if k >= n:
			quit(0)
	return false
