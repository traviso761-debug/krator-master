extends SceneTree
## the people of the house in a plain studio, to be looked at:
##   --path <project> -s res://longsong/tools/folk/studio.gd -- <out.png> <cols> <cell w> <cell h> <full|face|bust|waist|legs|side|back|nape|low|near> <who>[.<n>][/<level>][:<movement>[@share]] ...
##   ... or -- <file>: such a line for each picture, all of them in one run
## who: a kind of ls_dress.gd; LIGHT=sun|area|omni, YAW=degrees, NO_SHADOW=1 before the rest of the line
const Bodies := preload("res://longsong/ls_bodies.gd")
const Dress := preload("res://longsong/ls_dress.gd")
var a: PackedStringArray
var opt := {}
var jobs: Array = []
var out: Image
var vp: SubViewport
var cam: Camera3D
var folk: Node3D
var lamp: Light3D
var n := 0
var wait := 0
var cw := 0
var ch := 0
var one := -1
var t0 := 0


func _initialize() -> void:
	for q: Script in [Bodies, Dress]:
		if q == null or not q.can_instantiate():
			print("folk: a script does not compile")
			quit(1)
			return
	a = OS.get_cmdline_user_args()
	if a.size() == 1:
		for line: String in FileAccess.get_file_as_string(a[0]).split("\n", false):
			if not line.begins_with("#"):
				jobs.append(line.split(" ", false))
	else:
		jobs = [a]
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.positional_shadow_atlas_size = 4096
	root.add_child(vp)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.20, 0.19, 0.18)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.72, 0.80, 0.95)
	e.ambient_light_energy = 0.30
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	we.environment = e
	vp.add_child(we)
	var f := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(12, 12)
	f.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.30, 0.27, 0.24)
	fm.roughness = 0.9
	f.material_override = fm
	vp.add_child(f)
	cam = Camera3D.new()
	vp.add_child(cam)
	cam.current = true
	folk = Bodies.new()
	vp.add_child(folk)
	if not folk.setup():
		quit(1)
		return
	_next()


## the next picture's line
func _next() -> bool:
	if jobs.is_empty():
		return false
	a = jobs.pop_front()
	opt = {}
	while a[0].contains("=") and not a[0].contains("/"):
		opt[a[0].get_slice("=", 0)] = a[0].get_slice("=", 1)
		a.remove_at(0)
	for q: String in ["LIGHT", "YAW", "NO_SHADOW"]:
		if not opt.has(q):
			opt[q] = OS.get_environment(q)
	cw = int(a[2])
	ch = int(a[3])
	vp.size = Vector2i(cw, ch)
	if lamp != null:
		lamp.free()
	lamp = _lamp()
	vp.add_child(lamp)
	var cols := int(a[1])
	out = Image.create(cw * cols, ch * ceili((a.size() - 5) / float(cols)), false, Image.FORMAT_RGBA8)
	n = 0
	wait = 0
	t0 = Time.get_ticks_msec()
	return true


func _lamp() -> Light3D:
	var back := a[4] in ["back", "nape"]
	var l: Light3D
	match opt["LIGHT"]:
		"area":
			var q := AreaLight3D.new()
			q.area_size = Vector2(1.6, 2.4)
			q.area_range = 9.0
			q.light_energy = 3.0
			l = q
			l.look_at_from_position(Vector3(2.2, 2.2, 2.4 if not back else -2.4), Vector3(0, 1.0, 0))
		"omni":
			var q := OmniLight3D.new()
			q.omni_range = 7.0
			q.light_energy = 5.0
			l = q
			l.position = Vector3(1.4, 2.3, 1.5 if not back else -1.5)
		_:
			l = DirectionalLight3D.new()
			l.rotation = Vector3(-0.75, 0.65 if not back else 0.65 + PI, 0)
			l.light_energy = 1.15
	l.light_color = Color(1.0, 0.95, 0.87)
	l.shadow_enabled = opt["NO_SHADOW"] == ""
	return l


func _one(i: int) -> void:
	var q := a[5 + i].split(":")
	var k := q[0].split("/")
	var g := k[0].rsplit(".", true, 1)
	var look: Dictionary = Dress.look(g[0], int(g[1]) if g.size() > 1 else 0)
	var m: String = q[1] if q.size() > 1 else "stand"
	var at := 0.4
	if m.contains("@"):
		at = float(m.get_slice("@", 1))
		m = m.get_slice("@", 0)
	if one >= 0:
		folk.drop(one)
	one = folk.add(look)
	folk.only = int(k[1]) if k.size() > 1 else -1
	var yaw := deg_to_rad(float(opt["YAW"]))
	folk.put(one, Vector3.ZERO, yaw, m, {"at": at, "blend": 0.0, "prop": Dress.held(look, m)})
	var w: bool = look["b"] == "f"
	var low := 0.62 if m in ["cross", "chant", "sleep", "pray", "prostrate", "scribe", "study", "sup", "gab", "nod", "horn"] else 1.0
	match a[4]:
		"face":
			cam.fov = 17
			cam.look_at_from_position(Vector3(0.55, 1.66, 1.35), Vector3(0, 1.47 if w else 1.60, 0.02))
		"near":
			cam.fov = 20
			cam.look_at_from_position(Vector3(0.45, 1.45, 1.15), Vector3(0.02, 1.18 if w else 1.30, 0.05))
		"bust":
			cam.fov = 24
			cam.look_at_from_position(Vector3(0.7, 1.55, 2.3), Vector3(0, 1.18 if w else 1.32, 0.02))
		"waist":
			cam.fov = 24
			cam.look_at_from_position(Vector3(0.7, 1.30, 2.0), Vector3(0, 0.88 if w else 0.98, 0.02))
		"legs":
			cam.fov = 24
			cam.look_at_from_position(Vector3(0.7, 0.9, 2.3), Vector3(0, 0.42, 0.02))
		"side":
			cam.fov = 27
			cam.look_at_from_position(Vector3(4.4, 1.35, 0.7), Vector3(0, 0.98 * low, 0))
		"back":
			cam.fov = 27
			cam.look_at_from_position(Vector3(-1.4, 1.35, -4.2), Vector3(0, 0.98 * low, 0))
		"nape":
			cam.fov = 19
			cam.look_at_from_position(Vector3(-0.75, 1.72, -1.25), Vector3(0, 1.45 if w else 1.58, 0.0))
		"low":
			cam.fov = 30
			cam.look_at_from_position(Vector3(1.9, 1.9, 2.6), Vector3(0, 0.35, 0))
		_:
			cam.fov = 27
			cam.look_at_from_position(Vector3(1.1, 1.35, 4.35), Vector3(0, 0.98 * low, 0))
	folk.draw(0.0, cam.global_position)


func _process(_dt: float) -> bool:
	if folk == null or out == null:
		return true
	if wait == 0:
		if n >= a.size() - 5:
			out.save_png(a[0])
			print("folk ", a[0].get_file(), " ", n, " in ", (Time.get_ticks_msec() - t0) / 1000.0, " s")
			if not _next():
				Bodies.forget()
				return true
		_one(n)
	wait += 1
	folk.draw(0.0, cam.global_position)
	if wait == (10 if n == 0 else 4):
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGBA8)
		out.blit_rect(im, Rect2i(0, 0, cw, ch), Vector2i(n % int(a[1]) * cw, n / int(a[1]) * ch))
		n += 1
		wait = 0
	return false
