extends Node3D
## THE THIRD-PARTY PACKS (the Gallery's "Third-party Packs" register): every set in assets/third-party/pieces.json, its
## pieces laid out in rows on a floor, drawn as the game draws them (KThirdParty: piece() retextured from the library or
## on the pack's own maps, rock() under a chosen rock look), the pack and its licence named.
##   godot --path godot third_party_viewer.tscn -- [--set=set:<id>|rocks:<id>] [--look=<rock look>] [--piece=<id>] [--shot=<png>]
## Right drag orbits, middle drag pans, the wheel zooms; a piece picked from the list is framed. F1 hides the panel, F2 the
## Gallery. A licensed set whose submodule is not checked out is listed, greyed, with the command that fetches it.

const KTP := preload("res://krator/kthirdparty.gd")
const Shelves := preload("res://krator/model_shelves.gd")     # and the game's own folders of models ("dir:<folder under data>")
const PANEL_BG := Color(0.072, 0.066, 0.056, 0.95)
const BORDER := Color(0.44, 0.31, 0.21, 0.85)
const BRASS := Color(0.90, 0.79, 0.52)
const INK := Color(0.93, 0.89, 0.80)
const MUTED := Color(0.70, 0.63, 0.50)
const PER_FRAME := 3
const SUBMODULE_HINT := "git submodule update --init godot/assets/third-party/licensed"

## the pack each set comes from, its maker and its licence in one line (licensed/README.md, INTAKE.md)
const PACKS := {
	"set:medieval": ["Medieval Village MegaKit", "Quaternius", "CC0"],
	"set:scifi": ["Modular SciFi MegaKit", "Quaternius", "CC0"],
	"set:vermin": ["Easy Enemy Pack", "Quaternius", "CC0"],
	"set:docks": ["Wooden Docks", "Loafbrr", "CC0"],
	"set:egypt-harbour": ["Egypt City Harbour", "3D Tudor", "licensed: unlimited finished projects, no redistribution"],
	"set:salvage": ["Orbital Salvage Dock v2", "Cozy Ronin", "licensed: use and modify, no redistribution"],
	"set:psx": ["PSX Tech v1.2.3", "Pizza Doggy", "licensed: any game, edit freely, no redistribution"],
	"set:tavern": ["Medieval Interior, the tavern", "SOI", "licensed: free for any purpose, kept private"],
	"set:scifi-cave": ["Sci-Fi Cave Environment", "Alvens", "licensed: kept private"],
	"set:rome": ["Aurelia: Ancient Rome Mega Pack", "Sandial", "licensed: royalty-free in games, no redistribution"],
	"set:maya": ["Maya Sacred Metropolis", "V2KID", "licensed: games use and modify, no redistribution"],
	"set:amber-court": ["Amber Stillness: Moon Court", "Cozy Ronin", "licensed: use and modify, no redistribution"],
	"set:canyon": ["Desert Canyon Kit v1.1", "MCreative", "licensed: games use, no redistribution, no AI training"],
	"set:kingdom": ["Kingdom Realm", "Sandial", "licensed: royalty-free in games, no redistribution"],
	"set:abyss": ["Abyss Deco", "Sandial", "licensed: royalty-free in games, no redistribution"],
	"set:steampunk": ["Steampunk City", "Sandial", "licensed: royalty-free in games, no redistribution"],
	"set:atlantis": ["Sunken Atlantis", "Sandial", "licensed: royalty-free in games, no redistribution"],
	"rocks:godot-rock-pack-1": ["Godot Cliffs & Rocks Pack 1", "Kasper Arnklit Frandsen", "licensed: royalty free, no redistribution"],
	"rocks:psx": ["PSX Rocks", "Gravy Assets", "licensed: games use, no redistribution"],
	"rocks:dark-isles": ["Dark Isles Cliff & Rock Formations", "", "licensed: royalty free, no redistribution, no AI training"],
	"rocks:desert-stones": ["Desert Stones, low poly", "craftpix.net", "licensed: craftpix file licence, no redistribution"],
}

var keys: Array[String] = []         # "set:<id>" or "rocks:<id>", in the order listed
var cur_key := ""
var look := "red_sandstone"
var queue: Array = []                # piece ids still to load
var placed: Array = []               # [{id, node, box}]
var holder: Node3D
var cam: Camera3D
var target := Vector3.ZERO
var yaw := 0.6
var pitch := 0.42
var dist := 20.0
var _drag := 0
var ui: CanvasLayer
var set_opt: OptionButton
var look_opt: OptionButton
var look_row: HBoxContainer
var search: LineEdit
var list: ItemList
var shown: Array[String] = []
var info_lbl: Label
var credit_lbl: Label
var status_lbl: Label
var _start_piece := ""
var _shot := ""
var _shot_frames := 0
var _ui_shown := true


static func pack_of(key: String) -> Array:
	if key.begins_with("dir:"):
		return [Shelves.title_of(key.trim_prefix("dir:")), "", "Krator's own"]
	if PACKS.has(key):
		return PACKS[key]
	return [key.get_slice(":", 1).capitalize(), "", ""]


static func all_keys() -> Array[String]:
	var out: Array[String] = []
	var C: Dictionary = KTP.cfg()
	for s: String in (C.get("sets", {}) as Dictionary).keys():
		out.append("set:" + s)
	for r: String in (C.get("rock_sets", {}) as Dictionary).keys():
		out.append("rocks:" + r)
	return out


static func ids_of(key: String) -> Array:
	if key.begins_with("dir:"):
		return Shelves.files(key.trim_prefix("dir:"))
	var id := key.get_slice(":", 1)
	if key.begins_with("rocks:"):
		return KTP.rock_ids(id)
	return KTP.set_of(id).get("pieces", [])


static func present(key: String) -> bool:
	if key.begins_with("dir:"):
		return not ids_of(key).is_empty()
	return KTP.set_present(key.get_slice(":", 1))


func _ready() -> void:
	keys = all_keys()
	var start := ""
	var pe: Dictionary = KratorGalleryNav.pending_entry
	if str(pe.get("tp_key", "")) != "":
		start = str(pe["tp_key"])
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := raw.strip_edges().trim_prefix("\"").trim_suffix("\"")
		if a.begins_with("--set="):
			start = a.trim_prefix("--set=")
		elif a.begins_with("--look="):
			look = a.trim_prefix("--look=")
		elif a.begins_with("--piece="):
			_start_piece = a.trim_prefix("--piece=")
		elif a.begins_with("--shot="):
			_shot = a.trim_prefix("--shot=")
	# opened on a shelf of the game's own models: every shelf is in the list, the packs have their own
	if start.begins_with("dir:"):
		keys.clear()
		for s: Dictionary in Shelves.all():
			for d: String in s["dirs"]:
				keys.append("dir:" + d)
	_build_studio()
	_build_ui()
	if start == "" or not keys.has(start):
		for k in keys:
			if present(k):
				start = k
				break
	if start != "":
		set_opt.select(keys.find(start))
		show_set(start)


# ------------------------------------------------------------------------------------------------------------ the studio

func _build_studio() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.30, 0.42, 0.60)
	psm.sky_horizon_color = Color(0.66, 0.66, 0.64)
	psm.ground_horizon_color = Color(0.40, 0.37, 0.33)
	psm.ground_bottom_color = Color(0.16, 0.14, 0.12)
	sky.sky_material = psm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.9
	if RenderingServer.get_current_rendering_method() != "gl_compatibility":
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		if DisplayServer.get_name() != "headless":
			env.ssao_enabled = true
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -35.0, 0.0)
	sun.light_color = Color(1.0, 0.95, 0.87)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 400.0
	add_child(sun)
	var floor_m := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(2000.0, 2000.0)
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.36, 0.34, 0.31)
	fm.roughness = 0.95
	pm.material = fm
	floor_m.mesh = pm
	floor_m.position.y = -0.005
	add_child(floor_m)
	holder = Node3D.new()
	holder.name = "Pieces"
	add_child(holder)
	cam = Camera3D.new()
	cam.fov = 50.0
	cam.near = 0.05
	cam.far = 3000.0
	add_child(cam)
	cam.make_current()
	_place_camera()


## the target is drawn in the middle of the view the panel leaves free
func _place_camera() -> void:
	var dir := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch))
	var shift := Vector3.ZERO
	if ui != null and ui.visible:
		var vp := get_viewport().get_visible_rect().size
		var half_w := dist * tan(deg_to_rad(cam.fov * 0.5)) * vp.x / maxf(vp.y, 1.0)
		shift = Vector3(cos(yaw), 0.0, -sin(yaw)) * (-half_w * 392.0 / maxf(vp.x, 1.0))
	cam.look_at_from_position(target + dir * dist + shift, target + shift, Vector3.UP)


func _frame(box: AABB) -> void:
	target = box.get_center()
	var r := maxf(box.size.length() * 0.5, 0.3)
	dist = r / tan(deg_to_rad(cam.fov * 0.5)) * 1.05
	_place_camera()


# ------------------------------------------------------------------------------------------------------------ the panel

func _label(text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var left := PanelContainer.new()
	left.add_theme_stylebox_override("panel", KratorHostUI._box_style(PANEL_BG, BORDER, 8, 12, 10))
	left.anchor_bottom = 1.0
	left.offset_left = 12
	left.offset_top = 12
	left.offset_bottom = -12
	left.offset_right = 380
	ui.add_child(left)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	left.add_child(col)
	var own := not keys.is_empty() and keys[0].begins_with("dir:")
	col.add_child(_label("MODEL SHELVES" if own else "THIRD-PARTY PACKS", 20, BRASS))
	col.add_child(_label("Every folder of the game's own models" if own else "Bought and free packs, drawn as the game draws them", 12, MUTED))
	set_opt = OptionButton.new()
	for i in keys.size():
		var k := keys[i]
		var P := pack_of(k)
		var kind := "rocks" if k.begins_with("rocks:") else "pieces"
		set_opt.add_item("%s · %d %s" % [P[0], ids_of(k).size(), kind])
		set_opt.set_item_disabled(i, not present(k))
	set_opt.item_selected.connect(func(i: int): show_set(keys[i]))
	col.add_child(set_opt)
	look_row = HBoxContainer.new()
	var ll := _label("Rock look  ", 12, MUTED)
	ll.autowrap_mode = TextServer.AUTOWRAP_OFF
	look_row.add_child(ll)
	look_opt = OptionButton.new()
	look_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var looks: Array = (KTP.cfg().get("rock_looks", {}) as Dictionary).keys()
	for i in looks.size():
		look_opt.add_item(str(looks[i]).replace("_", " ").capitalize())
		look_opt.set_item_metadata(i, str(looks[i]))
		if str(looks[i]) == look:
			look_opt.select(i)
	look_opt.item_selected.connect(func(i: int):
		look = str(look_opt.get_item_metadata(i))
		show_set(cur_key))
	look_row.add_child(look_opt)
	col.add_child(look_row)
	credit_lbl = _label("", 12, INK)
	col.add_child(credit_lbl)
	search = LineEdit.new()
	search.placeholder_text = "Search pieces…"
	search.clear_button_enabled = true
	search.text_changed.connect(func(_t: String): _refresh_list())
	col.add_child(search)
	list = ItemList.new()
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_theme_font_size_override("font_size", 13)
	list.item_selected.connect(func(i: int): focus_piece(shown[i]))
	col.add_child(list)
	info_lbl = _label("", 12, INK)
	col.add_child(info_lbl)
	status_lbl = _label("", 12, MUTED)
	col.add_child(status_lbl)
	var row := HBoxContainer.new()
	col.add_child(row)
	var b_all := KratorHostUI._make_btn("Whole set", "Frame every piece of the set")
	b_all.pressed.connect(func(): _frame_all())
	row.add_child(b_all)
	var b_gal := KratorHostUI._make_btn("<< Gallery (F2)", "Back to the Gallery")
	b_gal.pressed.connect(func(): KratorGalleryNav.return_to_gallery(get_tree()))
	row.add_child(b_gal)
	col.add_child(_label("Right drag orbit · middle drag pan · wheel zoom · F1 panel", 11, MUTED))


func _refresh_list() -> void:
	list.clear()
	shown.clear()
	var q := search.text.strip_edges().to_lower()
	for p: Dictionary in placed:
		var id := str(p["id"])
		if q != "" and not id.to_lower().contains(q):
			continue
		var b: AABB = p["box"]
		list.add_item("%s   %.1f × %.1f × %.1f m" % [id, b.size.x, b.size.z, b.size.y])
		shown.append(id)


# ------------------------------------------------------------------------------------------------------------ the set

func show_set(key: String) -> void:
	cur_key = key
	for c in holder.get_children():
		c.queue_free()
	placed.clear()
	list.clear()
	shown.clear()
	info_lbl.text = ""
	look_row.visible = key.begins_with("rocks:")
	var P := pack_of(key)
	var note := str(KTP.set_of(key.get_slice(":", 1)).get("note", "")) if key.begins_with("set:") else ""
	credit_lbl.text = "%s%s\n%s%s" % [P[0], (" · " + P[1]) if P[1] != "" else "", P[2], ("\n" + note) if note != "" else ""]
	if not present(key):
		queue = []
		status_lbl.text = "Not checked out here. Fetch the licensed packs with:\n" + SUBMODULE_HINT
		return
	queue = ids_of(key).duplicate()
	status_lbl.text = "Loading 0 / %d" % queue.size()


func _load_some() -> void:
	var total := ids_of(cur_key).size()
	for _i in PER_FRAME:
		if queue.is_empty():
			break
		var pid := str(queue.pop_front())
		var sid := cur_key.get_slice(":", 1)
		var n: Node3D = Shelves.model(cur_key.trim_prefix("dir:"), pid) if cur_key.begins_with("dir:") else KTP.rock(sid, pid, look, false) if cur_key.begins_with("rocks:") else KTP.piece(sid, pid)
		if n == null:
			continue
		holder.add_child(n)
		placed.append({"id": pid, "node": n, "box": _box_of(n)})
	status_lbl.text = "Loading %d / %d" % [total - queue.size(), total]
	if queue.is_empty():
		_lay_out()
		status_lbl.text = "%d pieces" % placed.size()
		_refresh_list()
		if _start_piece != "":
			focus_piece(_start_piece)
			_start_piece = ""
		else:
			_frame_all()


func _box_of(n: Node3D) -> AABB:
	var box := AABB()
	var first := true
	var inv := n.global_transform.affine_inverse()
	for mi_v in n.find_children("*", "MeshInstance3D", true, false):
		var mi := mi_v as MeshInstance3D
		if mi.mesh == null:
			continue
		var b: AABB = inv * mi.global_transform * mi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


## rows about as wide as the set is deep, each piece's footprint at its local box, the gap growing with the piece
func _lay_out() -> void:
	var area := 0.0
	var widest := 0.0
	for p: Dictionary in placed:
		var b: AABB = p["box"]
		area += (b.size.x + 0.5) * (b.size.z + 0.5)
		widest = maxf(widest, b.size.x)
	var row_w := maxf(sqrt(area) * 1.3, widest)
	var x := 0.0
	var z := 0.0
	var row_d := 0.0
	for p: Dictionary in placed:
		var b: AABB = p["box"]
		var gap := clampf(maxf(b.size.x, b.size.z) * 0.2, 0.3, 6.0)
		if x > 0.0 and x + b.size.x > row_w:
			x = 0.0
			z += row_d
			row_d = 0.0
		var n: Node3D = p["node"]
		n.position = Vector3(x - b.position.x, -b.position.y, z - b.position.z)
		p["box"] = AABB(Vector3(x, 0.0, z), b.size)
		x += b.size.x + gap
		row_d = maxf(row_d, b.size.z + gap)
	# centre the layout on the origin
	var all := _all_box()
	var off := Vector3(-all.get_center().x, 0.0, -all.get_center().z)
	for p: Dictionary in placed:
		(p["node"] as Node3D).position += off
		var bb: AABB = p["box"]
		p["box"] = AABB(bb.position + off, bb.size)


func _all_box() -> AABB:
	var all := AABB()
	for i in placed.size():
		var b: AABB = placed[i]["box"]
		all = b if i == 0 else all.merge(b)
	return all


func _frame_all() -> void:
	if placed.is_empty():
		return
	pitch = 0.5
	_frame(_all_box())
	dist *= 0.72


func focus_piece(pid: String) -> void:
	for p: Dictionary in placed:
		if str(p["id"]) == pid:
			var b: AABB = p["box"]
			pitch = 0.3
			_frame(b)
			info_lbl.text = "%s\n%.2f × %.2f × %.2f m (wide, deep, tall)" % [pid, b.size.x, b.size.z, b.size.y]
			return


# ------------------------------------------------------------------------------------------------------------ input

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_drag = 1 if mb.pressed else 0
		elif mb.button_index == MOUSE_BUTTON_MIDDLE:
			_drag = 2 if mb.pressed else 0
		elif mb.button_index == MOUSE_BUTTON_WHEEL_UP and mb.pressed:
			dist = maxf(dist * 0.88, 0.3)
			_place_camera()
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and mb.pressed:
			dist = minf(dist * 1.14, 2500.0)
			_place_camera()
	elif ev is InputEventMouseMotion and _drag != 0:
		var mm := ev as InputEventMouseMotion
		if _drag == 1:
			yaw -= mm.relative.x * 0.006
			pitch = clampf(pitch + mm.relative.y * 0.006, 0.02, 1.5)
		else:
			var right := cam.global_transform.basis.x
			var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
			target += (-right * mm.relative.x + fwd * mm.relative.y) * dist * 0.0016
		_place_camera()
	elif ev is InputEventKey and (ev as InputEventKey).pressed:
		match (ev as InputEventKey).keycode:
			KEY_F1:
				ui.visible = not ui.visible
				_place_camera()
			KEY_F2:
				KratorGalleryNav.return_to_gallery(get_tree())


func _process(_dt: float) -> void:
	# the panel hidden by another hand (the Gallery's picture tool) re-centres the view as F1 does
	if ui.visible != _ui_shown:
		_ui_shown = ui.visible
		_place_camera()
	if not queue.is_empty():
		_load_some()
		return
	if _shot != "":
		_shot_frames += 1
		if _shot_frames >= 30:
			var img := get_viewport().get_texture().get_image()
			DirAccess.make_dir_recursive_absolute(_shot.get_base_dir())
			img.save_png(_shot)
			print("WROTE_SHOT " + _shot)
			_shot = ""
			get_tree().quit()
