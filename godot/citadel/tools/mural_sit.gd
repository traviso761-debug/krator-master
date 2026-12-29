extends SceneTree
## TREES THAT STOOD FOR THE PAINTERS OF THE LONG PASSAGE (tools/make_mural.py paints from these pictures, and tools/sitters.gd draws the people): each from straight before it, without
## perspective, on nothing: once in an even light (<name>_a.png), once with only a low light from beyond and one side (<name>_b.png). Its height in metres and the millimetres of a point
## go into <folder>/trees.json.
##   godot --path godot --resolution 640x360 -s res://citadel/tools/mural_sit.gd -- <folder> [--px=900] <plant key>[:<turn in degrees>[:<which of its kinds>]] ...
const Plants := preload("res://citadel/cd_plants.gd")
var a := PackedStringArray()
var px := 900
var vp: SubViewport
var cam: Camera3D
var env: Environment
var fill: DirectionalLight3D
var rim: DirectionalLight3D
var held: Node3D
var n := 0
var step := 0
var wait := 0
var said := {}


func _initialize() -> void:
	for q in OS.get_cmdline_user_args():
		if q.begins_with("--px="):
			px = int(q.get_slice("=", 1))
		else:
			a.append(q)
	DirAccess.make_dir_recursive_absolute(a[0])
	vp = SubViewport.new()
	vp.size = Vector2i(px * 5 / 4, px)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var we := WorldEnvironment.new()
	env = Environment.new()
	env.background_mode = Environment.BG_CLEAR_COLOR
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.94, 0.96, 1.0)
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	we.environment = env
	vp.add_child(we)
	fill = DirectionalLight3D.new()
	fill.rotation = Vector3(-0.80, PI - 0.75, 0)
	fill.light_energy = 1.0
	fill.light_specular = 0.0
	fill.shadow_enabled = true
	fill.directional_shadow_max_distance = 60.0
	vp.add_child(fill)
	rim = DirectionalLight3D.new()
	rim.rotation = Vector3(-0.45, 0.60, 0)
	rim.light_energy = 3.0
	rim.light_specular = 0.0
	rim.shadow_enabled = true
	rim.directional_shadow_max_distance = 60.0
	vp.add_child(rim)
	RenderingServer.global_shader_parameter_set("cd_sun", Vector3.ONE)
	cam = Camera3D.new()
	vp.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_HEIGHT
	cam.current = true


func _one(i: int) -> void:
	if held != null:
		held.queue_free()
	held = Node3D.new()
	vp.add_child(held)
	var key := a[1 + i].get_slice(":", 0)
	var turn := deg_to_rad(float(a[1 + i].get_slice(":", 1))) if a[1 + i].get_slice_count(":") > 1 else 0.6
	var which := int(a[1 + i].get_slice(":", 2)) if a[1 + i].get_slice_count(":") > 2 else 0
	var g := Plants.new(77)
	var sp: Dictionary = Plants.species(key)
	for q in which:      # (they are dealt out one after another: whoever wants the second puts the first out of sight)
		g.put(key, Vector3(0, -400, 0), 0.0, 1.0)
	g.put(key, Vector3.ZERO, turn, 1.0)
	g.build(held, 1)
	var box := AABB()
	for m: Node in held.find_children("*", "MultiMeshInstance3D", true, false):
		var mm := (m as MultiMeshInstance3D).multimesh
		for j in mm.instance_count:
			var b: AABB = (m as Node3D).global_transform * mm.get_instance_transform(j) * mm.mesh.get_aabb()
			if b.position.y > -100.0:
				box = b if box.size == Vector3.ZERO else box.merge(b)
	var high := maxf(box.end.y, 0.5) * 1.04 + 0.1
	var wide := maxf(absf(box.position.x), absf(box.end.x)) * 2.08
	cam.size = maxf(high, wide / 1.25)
	cam.near = 0.1
	cam.far = 50.0
	var y := cam.size * 0.5 - 0.1
	cam.look_at_from_position(Vector3(0, y, 24.0), Vector3(0, y, 0))
	said[_name(i)] = {"mm": cam.size * 1000.0 / px, "foot": 0.1, "h": float(sp["h"]), "wide": wide, "high": high}


func _name(i: int) -> String:
	return a[1 + i].replace(":", "_").replace(".", "")


func _process(_dt: float) -> bool:
	if n >= a.size() - 1:
		var f := FileAccess.open(a[0] + "/trees.json", FileAccess.WRITE)
		f.store_string(JSON.stringify(said))
		f.close()
		print("mural_sit: ", n)
		return true
	if wait == 0:
		if step == 0:
			_one(n)
		env.ambient_light_energy = 0.62 if step == 0 else 0.0
		fill.visible = step == 0
		rim.visible = step == 1
	wait += 1
	if wait > (9 if step == 0 else 5):
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGBA8)
		im.save_png("%s/%s_%s.png" % [a[0], _name(n), "ab"[step]])
		wait = 0
		step += 1
		if step == 2:
			step = 0
			n += 1
	return false
