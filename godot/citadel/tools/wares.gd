extends SceneTree
## A SHEET OF WHAT CAN BE CARRIED, and of the chests it is kept in, shut and open (a tool, not a test). Every small thing stands on its own square of cloth, as large as it goes,
## with a finger's length (5 cm) beside it to measure it by.
##   ... godot --resolution 1600x1000 -s res://citadel/tools/wares.gd -- <out prefix> things [columns] [id ...]
##   ... godot --resolution 1600x900 -s res://citadel/tools/wares.gd -- <out prefix> holds
const Mats := preload("res://citadel/cd_mats.gd")
const Wares := preload("res://citadel/cd_wares.gd")
const Holds := preload("res://citadel/cd_holds.gd")
const Goods := preload("res://sanctum/sn_goods.gd")
const Cd := preload("res://citadel/cd_kit.gd")
const Thumbs := preload("res://krator/items/item_thumbs.gd")
const Inv := preload("res://krator/items/kinventory.gd")


## as much of a zone as a chest asks of it
class Room extends Node3D:
	var mats: RefCounted
	var id := "sheet"
	var uses: Array = []

	func layers() -> int:
		return 1

	func mover(nm: String, kit: Cd, xf: Transform3D, _solid := false) -> Node3D:
		var n := Node3D.new()
		n.name = nm
		n.transform = xf
		add_child(n)
		kit.build(n, mats, null, 1)
		return n


var mats: RefCounted
var out := ""
var what := "things"
var cols := 10
var ids: Array = []
var pages: Array = []
var step := 0
var cam: Camera3D
var holder: Node3D
var labels: Control


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	out = a[0]
	what = a[1]
	if a.size() > 2:
		cols = int(a[2])
	ids = Array(a.slice(3)) if a.size() > 3 else Wares.ITEMS.keys().map(func(q: String) -> String: return q.trim_prefix(Wares.PRE))
	mats = Mats.new()
	var we := WorldEnvironment.new()
	var e := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.34, 0.36, 0.40)
	sm.sky_horizon_color = Color(0.72, 0.70, 0.66)
	sm.ground_bottom_color = Color(0.10, 0.085, 0.07)
	sm.ground_horizon_color = Color(0.40, 0.36, 0.30)
	sky.sky_material = sm
	e.sky = sky
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.055, 0.05, 0.045)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	e.ambient_light_energy = 0.55
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	we.environment = e
	root.add_child(we)
	var s := DirectionalLight3D.new()
	s.rotation = Vector3(deg_to_rad(-46), deg_to_rad(-38), 0)
	s.light_energy = 2.0
	s.light_color = Color(1.0, 0.95, 0.87)
	s.shadow_enabled = true
	s.directional_shadow_max_distance = 60.0
	root.add_child(s)
	cam = Camera3D.new()
	root.add_child(cam)
	var keys := Wares.keys()
	keys.append_array(["wo.#4a463e", "wo.#8c2f22", "floorw", "lime.w"])
	Goods.materials(mats)
	mats.call("load_all", keys)
	Wares.register(mats)
	if what == "things":
		cam.projection = Camera3D.PROJECTION_ORTHOGONAL


func _things(n: int) -> void:
	var vs := Vector2(root.get_visible_rect().size)
	var rows := int(vs.y / vs.x * cols)
	holder = Node3D.new()
	root.add_child(holder)
	labels = Control.new()
	root.add_child(labels)
	cam.size = rows
	cam.position = Vector3(0, 0, 40)
	cam.far = 100.0
	for i in cols * rows:
		var q := n * cols * rows + i
		if q >= ids.size():
			break
		var m := Wares.model(Wares.PRE + str(ids[q]))
		var bb := Thumbs.bounds(m)
		var c := Vector3((i % cols + 0.5) - cols * 0.5, rows * 0.5 - (i / cols + 0.5), 0)
		var R := Basis(Vector3.RIGHT, deg_to_rad(38)) * Basis(Vector3.UP, deg_to_rad(-24))
		var sz := maxf(maxf(bb.size.x, bb.size.z), bb.size.y * 1.15)
		var sc := 0.72 / sz
		var h := Node3D.new()
		h.transform = Transform3D(R.scaled(Vector3.ONE * sc), c + Vector3(0, -0.02, 0) - R * (bb.get_center() * sc))
		holder.add_child(h)
		h.add_child(m)
		var k := Cd.new()
		k.bx("wo.#4a463e", bb.get_center().x - sz * 0.66, -0.004, bb.get_center().z - sz * 0.60, bb.get_center().x + sz * 0.66, -0.0002, bb.get_center().z + sz * 0.60, 0.0, "b")
		k.bx("wo.#8c2f22", bb.get_center().x - 0.025, -0.0002, bb.get_center().z + sz * 0.56, bb.get_center().x + 0.025, sz * 0.006, bb.get_center().z + sz * 0.575, 0.0, "b")
		k.build(h, mats, null, 1)
		var t := Label.new()
		t.add_theme_font_size_override("font_size", 13)
		t.text = "%s  %.0f mm" % [str(ids[q]), maxf(maxf(bb.size.x, bb.size.z), bb.size.y) * 1000.0]
		t.position = Vector2((i % cols + 0.04) / cols * vs.x, (i / cols + 0.90) / rows * vs.y)
		labels.add_child(t)
	pages.append("%s%d" % [out, n])


const ROWS := [
	["common", "chest", {}, [["phial", 5], ["linen", 1]]], ["dowry", "chest", "xanadu_court_dowry_chest", [["coat", 1], ["shirt", 1]]], ["strong", "chest", "xanadu_court_strongbox", [["spoon", 13]]],
	["ledger", "press", "xanadu_court_ledger_chest", [["papers", 3], ["handkerchief", 6]]], ["cabinet", "press", "xanadu_court_cabinet", [["hem_weight", 6], ["silk_ribbon", 2], ["glove", 6]]],
	["cards", "drawers", "xanadu_court_card_cabinet", [["card", 4], ["cut_ribbon", 1]]], ["apothecary", "drawers", "xanadu_common_apothecary_chest", [["lozenge", 3], ["linen", 1], ["bead", 1]]],
	["vitrine", "drawers", "xanadu_expat_sample_vitrine_cabinet", [["opal", 3]]], ["casket", "casket", {"w": 0.26, "d": 0.17, "h": 0.12}, [["ticket", 9]]]]


## three to a picture: each shut, and beside it open and with something in it
func _holds(n: int) -> void:
	holder = Node3D.new()
	root.add_child(holder)
	labels = Control.new()
	root.add_child(labels)
	var k := Cd.new()
	k.flat("floorw", Cd.rect2(-9, -1.2, 9, 6), 0.0)
	k.bx("lime.w", -9, 0, -1.4, 9, 4, -0.36, 0.0)
	var z := Room.new()
	z.mats = mats
	holder.add_child(z)
	var rows: Array = ROWS.slice(n * 3, n * 3 + 3)
	for i in rows.size():
		var q: Array = rows[i]
		var o: Dictionary = (q[2] if q[2] is Dictionary else (Wares.SWAP[q[2]] as Array)[2]).duplicate()
		var x := -3.6 + 3.6 * i
		var y := 0.0
		if q[1] == "casket":
			k.bx("oak", x - 1.6, 0.70, -0.35, x + 1.6, 0.76, 0.35, 0.006)
			y = 0.76
		var d: float = o.get("d", 0.56)
		if q[1] != "casket":
			k.put(Holds.shut(k, q[1], o), Transform3D(Basis.IDENTITY, Vector3(x - 0.85, 0, -0.33 + d * 0.5)))
		var parts: Array = []
		var xf := Transform3D(Basis.IDENTITY, Vector3(x + 0.85 if q[1] != "casket" else x, y, -0.33 + d * 0.5))
		if q[1] == "drawers":
			o["real"] = [[1, 2]]
		match q[1]:
			"chest": parts = Holds.chest(z, q[0], xf, o)
			"press": parts = Holds.press(z, q[0], xf, o)
			"drawers": parts = Holds.drawers(z, q[0], xf, o)
			"casket": parts = Holds.casket(z, q[0], xf, o)
		var part: Node3D = parts[0]["node"]
		var inv := Inv.new(0.0)
		inv.body.resize(8)
		inv.body.fill(null)
		for w: Array in q[3]:
			inv.add(Wares.PRE + str(w[0]), int(w[1]))
		Goods.show_in({"part": part, "floors": parts[0]["floors"], "inv": inv, "show": 12}, z)
		if str(part.name).begins_with("Slide"):
			part.position.z += 0.30
		elif str(part.name).begins_with("Pivot_Lid"):
			part.rotation.x = -1.55
		else:
			part.rotation.y = -1.78
	k.build(holder, mats, null, 1)
	cam.fov = 30
	cam.position = Vector3(0, 2.6, 9.8)
	cam.look_at(Vector3(0, 0.86, 0))
	pages.append("%s%d" % [out, n])


func _process(_d: float) -> bool:
	step += 1
	if step == 2:      # (by now the window has its size)
		if what == "things":
			_things(0)
		else:
			_holds(0)
	if step % 16 != 0:
		return false
	var n := pages.size() - 1
	root.get_texture().get_image().save_png(pages[n] + ".png")
	print("shot ", pages[n])
	holder.free()
	labels.free()
	var vs := Vector2(root.get_visible_rect().size)
	var per := cols * int(vs.y / vs.x * cols)
	if what == "things":
		if (n + 1) * per >= ids.size():
			return true
		_things(n + 1)
	else:
		if (n + 1) * 3 >= ROWS.size():
			return true
		_holds(n + 1)
	return false
