extends SceneTree
## Those who sat for the painters: residents (cd_folk_looks.gd) drawn from straight behind, without perspective, on nothing, a millimetre to a point: once in an even light, once with
## nothing but a low light from beyond them, which gives the line of gold along their caps and shoulders. tools/make_waiting.py paints from them.
##   -s res://citadel/tools/sitters.gd -- <folder> <kind.n:movement@seconds:turn in degrees> ...     (turned by 180 one looks at us)
## From head to foot, for tools/make_mural.py: --low=-0.1 --high=2.3 --wide=2.2 --mm=2.5 (before the others or after them)
const Folk := preload("res://citadel/cd_folk.gd")
const Looks := preload("res://citadel/cd_folk_looks.gd")
var WIDE := 1.50                      # what is drawn, in metres: so wide, from LOW up to HIGH
var LOW := 0.70
var HIGH := 2.75
var MM := 1.25                        # millimetres a point
var a: PackedStringArray
var vp: SubViewport
var cam: Camera3D
var folk: Node3D
var env: Environment
var fill: DirectionalLight3D
var rim: DirectionalLight3D
var n := 0
var step := 0
var wait := 0


func _initialize() -> void:
	for q in OS.get_cmdline_user_args():
		if q.begins_with("--low="):
			LOW = float(q.get_slice("=", 1))
		elif q.begins_with("--high="):
			HIGH = float(q.get_slice("=", 1))
		elif q.begins_with("--wide="):
			WIDE = float(q.get_slice("=", 1))
		elif q.begins_with("--mm="):
			MM = float(q.get_slice("=", 1))
		else:
			a.append(q)
	DirAccess.make_dir_recursive_absolute(a[0])
	vp = SubViewport.new()
	vp.size = Vector2i(roundi(WIDE * 1000.0 / MM), roundi((HIGH - LOW) * 1000.0 / MM))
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
	fill = DirectionalLight3D.new()      # (from over the left shoulder of whoever paints)
	fill.rotation = Vector3(-0.62, PI - 0.75, 0)
	fill.light_energy = 1.0
	fill.light_specular = 0.0
	fill.shadow_enabled = true
	vp.add_child(fill)
	rim = DirectionalLight3D.new()      # (from beyond them, low, a little to one side)
	rim.rotation = Vector3(-0.30, 0.34, 0)
	rim.light_energy = 3.0
	rim.light_specular = 0.0
	rim.shadow_enabled = true
	vp.add_child(rim)
	cam = Camera3D.new()
	vp.add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.keep_aspect = Camera3D.KEEP_WIDTH
	cam.size = WIDE
	cam.look_at_from_position(Vector3(0, (LOW + HIGH) * 0.5, -5.0), Vector3(0, (LOW + HIGH) * 0.5, 0))
	cam.current = true
	folk = Folk.new()
	vp.add_child(folk)
	folk.setup()


func _one(i: int) -> void:
	var q := a[1 + i].split(":")
	var g := q[0].rsplit(".", true, 1)
	var look: Dictionary = Looks.look(g[0], int(g[1]))
	var m := q[1].get_slice("@", 0)
	folk.dress(i, look)
	folk.put(i, Vector3.ZERO, deg_to_rad(float(q[2])), m, {"at": float(q[1].get_slice("@", 1)), "now": true, "prop": Looks.held(look, m)})
	for j in i:
		folk.who[j]["seen"] = false
	folk.draw(0.0, Vector3(0, 1, -1))


func _process(_dt: float) -> bool:
	if wait == 0:
		if n >= a.size() - 1:
			print("sitters ", n)
			Folk.forget()
			return true
		if step == 0:
			_one(n)
		env.ambient_light_energy = 0.62 if step == 0 else 0.0
		fill.visible = step == 0
		rim.visible = step == 1
	wait += 1
	if wait > 5:
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGBA8)
		im.save_png("%s/%02d_%s.png" % [a[0], n, "ab"[step]])
		wait = 0
		step += 1
		if step == 2:
			step = 0
			n += 1
	return false
