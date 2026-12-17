extends SceneTree
## The dinosaur trial's open-world shot (TRIAL.md): the biome testbed at one station, the cared-for raptor and
## triceratops stood on its drawn ground in front of the walker's camera, one PNG.
##
##   <harness> lock --priority --lane rtx -- <Godot_v4.7.2-stable_win64.exe> --path godot \
##       --script res://tests/dino_trial/dino_world.gd -- --biome=savannah-rim --station=0 --hide-ui --hour=16 \
##       --dino-dir=<folder of the GLBs> --dino-out=<png> [--dino-mode=real|asis] [--dino-wait=900] \
##       [--dino-place=name,right,ahead,yaw;...]   (metres right of and ahead of a point 16 m before the camera;
##       yaw in degrees, 0 broadside with the head to the right; default the raptor and the triceratops)

var tb: Node = null
var frame := 0
var wait := 900
var placed := false
var dir := ""
var out := ""
var mode := "real"
var place := "triceratops,2.5,4,-25;velociraptor,-5,-3,205"


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--dino-dir="):
			dir = a.substr(11)
		elif a.begins_with("--dino-out="):
			out = a.substr(11)
		elif a.begins_with("--dino-mode="):
			mode = a.substr(12)
		elif a.begins_with("--dino-place="):
			place = a.substr(13)
		elif a.begins_with("--dino-wait="):
			wait = int(a.substr(12))
	tb = (load("res://biome_testbed.tscn") as PackedScene).instantiate()
	root.add_child.call_deferred(tb)
	print("renderer: %s / %s" % [RenderingServer.get_video_adapter_vendor(), RenderingServer.get_video_adapter_name()])


func _creature(dino: String) -> Node3D:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	doc.append_from_file(dir + "/" + dino + ("_asis.glb" if mode == "asis" else "_care.glb"), st)
	var scene := doc.generate_scene(st) as Node3D
	var meta: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "/" + dino + "_meta.json"))
	scene.scale = Vector3.ONE * float(meta["scale_to_m"])
	var wrap := Node3D.new()
	var face := Node3D.new()
	wrap.add_child(face)
	face.add_child(scene)
	for mi: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		if mode != "asis":
			mi.visible = mi.name.ends_with("LOD0") or mi.name.ends_with("Eyes") or mi.name.ends_with("Feathers")
	wrap.set_meta("sk", scene.find_children("*", "Skeleton3D", true, false)[0])
	wrap.set_meta("face", face)
	var ap := scene.find_children("*", "AnimationPlayer", true, false)[0] as AnimationPlayer
	for n: StringName in ap.get_animation_list():
		if str(n).ends_with("_Idle"):
			ap.play(n)
			ap.seek(0.3 * ap.get_animation(n).length, true)
			ap.pause()
	return wrap


func _ground(x: float, z: float) -> float:
	var s = tb.get("sampler")
	if s != null:
		var h = s.call("terrain_h", x, z)
		if h != null and not is_nan(float(h)):
			return float(h)
	return 0.0


func _process(_dt: float) -> bool:
	frame += 1
	if not placed and frame >= wait:
		placed = true
		var cam: Camera3D = root.get_viewport().get_camera_3d()
		var f := -cam.global_transform.basis.z
		f.y = 0
		f = f.normalized()
		var r := f.cross(Vector3.UP).normalized()
		var base := cam.global_position + f * 16.0
		for item: String in place.split(";"):
			var q := item.split(",")
			var spec := [q[0], base + r * float(q[1]) + f * float(q[2]), float(q[3])]
			var c := _creature(str(spec[0]))
			root.add_child(c)
			var sk: Skeleton3D = c.get_meta("sk")
			var hd := sk.global_transform * sk.get_bone_global_rest(sk.find_bone("Head")).origin
			var hp := sk.global_transform * sk.get_bone_global_rest(sk.find_bone("Hips")).origin
			(c.get_meta("face") as Node3D).rotate_y(atan2(hd.z - hp.z, hd.x - hp.x))   # head along +X
			var p: Vector3 = spec[1]
			c.global_position = Vector3(p.x, _ground(p.x, p.z), p.z)
			c.rotation_degrees.y = rad_to_deg(atan2(-r.z, r.x)) + float(spec[2])   # 0: broadside, head to the right
		var at := base + Vector3(0, _ground(base.x, base.z) + 1.6, 0)
		cam.look_at(at, Vector3.UP)
		print("placed at ", base)
	if placed and frame >= wait + 60:
		root.get_viewport().get_texture().get_image().save_png(out)
		print("shot ", out)
		quit()
		return true
	return false
