extends SceneTree
## the people in a plain studio, to be looked at:
##   -s res://citadel/tools/folk.gd -- <out.png> <cols> <cell w> <cell h> <full|face|jaw|ear|bust|legs|side|back|nape|low> <who>[:<movement>[@seconds]] ...
## with BY_SLOT=1 in the environment every layer in a flat colour of its own (skin rose, shirt green, under it black-brown, robe blue, trim yellow, coat grey, fur white, edge
##   orange, mantle violet, lining cyan), to see which of them it is that comes through where it should not
## who: a kind of cd_folk_looks.gd (its number after a dot: cook.3), or "<kind>.<n>/<level>" for a coarser cut; a third part, ":apron+work", draws these pieces alone
const Folk := preload("res://citadel/cd_folk.gd")
const Looks := preload("res://citadel/cd_folk_looks.gd")
const PLAIN := {"skin": "e89a8c", "face": "e89a8c", "shirt": "2fa84a", "under": "3a1a10", "robe": "2a50c8", "trim": "f2d21e", "coat": "808890", "fur": "f4f4f4", "edge": "f0761c",
	"mantle": "8a3cc0", "lining": "28c4d8", "sash": "c02878", "apron": "b8e060", "veil": "d0b0f0"}
var a: PackedStringArray
var out: Image
var vp: SubViewport
var cam: Camera3D
var folk: Node3D
var n := 0
var wait := 0
var cw := 0
var ch := 0


func _initialize() -> void:
	a = OS.get_cmdline_user_args()
	cw = int(a[2])
	ch = int(a[3])
	vp = SubViewport.new()
	vp.size = Vector2i(cw, ch)
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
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
	var s := DirectionalLight3D.new()
	s.rotation = Vector3(-0.75, 0.65 if not a[4] in ["back", "nape"] else 0.65 + PI, 0)
	s.light_color = Color(1.0, 0.95, 0.87)
	s.light_energy = 1.15
	s.shadow_enabled = OS.get_environment("NO_SHADOW") == ""
	vp.add_child(s)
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
	folk = Folk.new()
	vp.add_child(folk)
	folk.setup()
	var cols := int(a[1])
	out = Image.create(cw * cols, ch * ceili((a.size() - 5) / float(cols)), false, Image.FORMAT_RGBA8)


func _one(i: int) -> void:
	var q := a[5 + i].split(":")
	var k := q[0].split("/")
	var g := k[0].rsplit(".", true, 1)      # (a kind may have a dot of its own: maid.grey.2)
	var counted := g.size() > 1 and g[1].is_valid_int()
	var look: Dictionary = Looks.look(g[0] if counted else k[0], int(g[1]) if counted else 0)
	if OS.get_environment("BY_SLOT") != "":
		for s: String in PLAIN:
			(look["dye"] as Dictionary)[s] = [Color(PLAIN[s]).srgb_to_linear(), "plain", 0.0]
	var m: String = q[1] if q.size() > 1 else str(look.get("does", "stand"))
	var at := 0.4
	if m.contains("@"):
		at = float(m.get_slice("@", 1))
		m = m.get_slice("@", 0)
	folk.dress(i, look)
	folk.put(i, Vector3.ZERO, 0.0, m, {"at": at, "now": true, "prop": Looks.held(look, m)})
	for j in i:
		folk.who[j]["seen"] = false
	folk.draw(0.0, Vector3(0, 1, 1))
	if k.size() > 1:
		folk.wear(i, int(k[1]))
	if q.size() > 2:      # (these pieces alone)
		(folk.who[i]["body"] as MeshInstance3D).mesh = Folk.cut(look["b"], q[2].split("+"), int(k[1]) if k.size() > 1 else 0)
	var low := 0.62 if m in ["cross", "chant", "sleep", "pray", "prostrate"] else 1.0
	match a[4]:
		"face":
			cam.fov = 17
			cam.look_at_from_position(Vector3(0.55, 1.66, 1.35), Vector3(0, 1.60 if not look["b"] in ["f", "c"] else 1.47, 0.02))
			if look["b"] == "c":
				cam.look_at_from_position(Vector3(0.55, 1.60, 1.35) * float(look["size"]), Vector3(0, 1.51, 0.02) * float(look["size"]))
		"jaw":
			cam.fov = 17
			cam.look_at_from_position(Vector3(0.60, 1.30, 1.25) - Vector3(0, 0.0 if not look["b"] in ["f", "c"] else 0.13, 0), Vector3(0, 1.55 if not look["b"] in ["f", "c"] else 1.42, 0.02))
		"ear":
			cam.fov = 17
			cam.look_at_from_position(Vector3(1.45, 1.62, 0.10) - Vector3(0, 0.0 if not look["b"] in ["f", "c"] else 0.13, 0), Vector3(0, 1.57 if not look["b"] in ["f", "c"] else 1.44, 0.02))
		"throat":      # (the collar alone)
			cam.fov = 9
			cam.look_at_from_position(Vector3(0.62, 1.72, 1.30) - Vector3(0, 0.0 if not look["b"] in ["f", "c"] else 0.19, 0), Vector3(0.02, 1.55 if not look["b"] in ["f", "c"] else 1.36, 0.02))
		"mouth":
			cam.fov = 6
			cam.look_at_from_position(Vector3(0.35, 1.66, 1.40) - Vector3(0, 0.0 if not look["b"] in ["f", "c"] else 0.19, 0), Vector3(0, 1.70 if not look["b"] in ["f", "c"] else 1.475, 0.06))
		"bust":
			cam.fov = 24
			cam.look_at_from_position(Vector3(0.7, 1.55, 2.3), Vector3(0, 1.32 if not look["b"] in ["f", "c"] else 1.18, 0.02))
		"legs":
			cam.fov = 24
			cam.look_at_from_position(Vector3(0.7, 0.9, 2.3), Vector3(0, 0.42, 0.02))
		"side":
			cam.fov = 27
			cam.look_at_from_position(Vector3(4.4, 1.35, 0.7), Vector3(0, 0.98 * low, 0))
		"right":      # (from the other side: where a shawl goes through under the arm)
			cam.fov = 24
			cam.look_at_from_position(Vector3(-1.5, 1.50, 1.9), Vector3(0, 1.24 if not look["b"] in ["f", "c"] else 1.10, 0.02))
		"back":
			cam.fov = 27
			cam.look_at_from_position(Vector3(-1.4, 1.35, -4.2), Vector3(0, 0.98 * low, 0))
		"nape":
			cam.fov = 19
			cam.look_at_from_position(Vector3(-0.75, 1.72, -1.25), Vector3(0, 1.58 if not look["b"] in ["f", "c"] else 1.45, 0.0))
		"low":
			cam.fov = 30
			cam.look_at_from_position(Vector3(1.9, 1.9, 2.6), Vector3(0, 0.35, 0))
		_:
			cam.fov = 27
			cam.look_at_from_position(Vector3(1.1, 1.35, 4.35), Vector3(0, 0.98 * low, 0))


func _process(_dt: float) -> bool:
	if wait == 0:
		if n >= a.size() - 5:
			out.save_png(a[0])
			print("folk ", a[0].get_file(), " ", n)
			Folk.forget()
			return true
		_one(n)
	wait += 1
	if wait > 5:
		var im := vp.get_texture().get_image()
		im.convert(Image.FORMAT_RGBA8)
		out.blit_rect(im, Rect2i(0, 0, cw, ch), Vector2i(n % int(a[1]) * cw, n / int(a[1]) * ch))
		wait = 0
		n += 1
	return false
