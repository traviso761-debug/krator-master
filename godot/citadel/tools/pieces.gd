extends SceneTree
## A SHEET OF THE CATALOGUE'S PIECES with their names and sizes, to choose furniture from (a tool). Each cell shows one piece, as large as it goes.
##   ... godot --resolution 1600x1000 -s res://citadel/tools/pieces.gd -- <out.png prefix> <columns> <rows> <raw|house> key key key ...
const Mats := preload("res://citadel/cd_mats.gd")
var step := 0
var pages: Array = []
var out := ""
var cols := 8
var rows := 5
var keys: Array = []
var holder: Node3D
var labels: Control
var cam: Camera3D
var loader: KratorVehiclesLoader


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	cols = int(a[1])
	rows = int(a[2])
	keys = Array(a.slice(4))
	loader = KratorVehiclesLoader.new("res://data/vehicles")
	for k: String in keys:
		loader.only_protos["catalog-props:%s#0" % k] = true
	print("loaded ", loader.ensure_collection("catalog-props"))
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.30, 0.31, 0.33)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.8, 0.85, 0.95)
	e.ambient_light_energy = 0.7
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	we.environment = e
	root.add_child(we)
	var s := DirectionalLight3D.new()
	s.rotation = Vector3(deg_to_rad(-48), deg_to_rad(-30), 0)
	s.light_energy = 1.8
	root.add_child(s)
	cam = Camera3D.new()
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = rows * 1.25
	cam.position = Vector3(0, 0, 40)
	cam.far = 100.0
	root.add_child(cam)


func _page(n: int) -> void:
	if holder != null:
		holder.free()
		labels.free()
	holder = Node3D.new()
	root.add_child(holder)
	labels = Control.new()
	root.add_child(labels)
	var vs := Vector2(root.get_visible_rect().size)
	var cw := vs.x / vs.y * rows * 1.25 / cols
	for i in cols * rows:
		var q := n * cols * rows + i
		if q >= keys.size():
			break
		var P: Dictionary = loader.get_proto("catalog-props", keys[q], 0)
		var c := Vector3((i % cols + 0.5) * cw - cols * cw * 0.5, rows * 0.625 - (i / cols + 0.5) * 1.25, 0)
		var t := Label.new()
		t.add_theme_font_size_override("font_size", 11)
		t.text = str(keys[q]).trim_prefix("xanadu_")
		t.position = Vector2((c.x + cols * cw * 0.5 - cw * 0.48) / (cols * cw) * vs.x, (rows * 0.625 - c.y + 0.44) / (rows * 1.25) * vs.y)
		labels.add_child(t)
		if P.is_empty():
			t.text += " (none)"
			continue
		var b: Array = (P["meta"] as Dictionary).get("bounds", [-0.4, 0, -0.4, 0.4, 1, 0.4])
		var sz := Vector3(b[3] - b[0], b[4] - b[1], b[5] - b[2])
		t.text += "\n%.2f x %.2f x %.2f h" % [sz.x, sz.z, sz.y]
		var n3 := Node3D.new()
		var R := Basis(Vector3.RIGHT, deg_to_rad(24)) * Basis(Vector3.UP, deg_to_rad(-32))
		var bb := Transform3D(R, Vector3.ZERO) * AABB(Vector3(b[0], b[1], b[2]), sz)
		var sc := minf(cw * 0.94 / bb.size.x, 0.98 / bb.size.y)
		n3.transform = Transform3D(R.scaled(Vector3.ONE * sc), c + Vector3(0, 0.08, 0) - bb.get_center() * sc)
		holder.add_child(n3)
		for sf: Dictionary in P["surfaces"]:
			var mi := MeshInstance3D.new()
			mi.mesh = sf["array_mesh"]
			n3.add_child(mi)


func _process(_d: float) -> bool:
	step += 1
	var per := cols * rows
	var n := (step - 1) / 6
	if n * per >= keys.size():
		return true
	if (step - 1) % 6 == 0:
		_page(n)
	elif (step - 1) % 6 == 5:
		root.get_texture().get_image().save_png("%s%d.png" % [out, n])
		print("page ", n)
	return false
