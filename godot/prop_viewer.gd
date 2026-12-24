extends Node3D
## The Prop Viewer: every item of the world (krator/items: hand props, garments, packs, tools, food, and the goods and
## supplies the hosts register) shown one at a time on a studio turntable, as the Character Creator shows a character.
## Beside it: what the item weighs and is made of, which model draws it, and its inventory picture as the inventory shows it.
##   <godot> --path godot res://prop_viewer.tscn
##   ... -- --item=<id> [--search=<words>] [--shot=<png>]      open on an item; with --shot, a picture of the window, then quit
##   ... -- --bake-gaps[=<dir>]                                  bake the inventory pictures of every item with no model of its
##                                                               own (krator/items/kitem_gaps.gd) into data/items/thumbs (GPU)
## Keys: Up/Down or [ ] the previous and next item in the list, T turn the table, drag to look round, the wheel to come
## closer, F1 hide the panels, F2 the Gallery.

const KItems := preload("res://krator/items/kitems.gd")
const KItemModels := preload("res://krator/items/kitem_models.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const KItemGaps := preload("res://krator/items/kitem_gaps.gd")
const PANEL_BG := Color(0.088, 0.076, 0.056, 0.95)
const BORDER := Color(0.46, 0.33, 0.21, 0.90)
const BRASS := Color(0.92, 0.80, 0.50)
const INK := Color(0.95, 0.91, 0.83)
const MUTED := Color(0.72, 0.65, 0.52)
const GAPS_FILTER := "__gaps__"

var all_ids: Array = []            # every item, sorted by its name
var shown_ids: Array = []          # the list as filtered
var current := ""
var cat_filter := ""
var cam: Camera3D
var pivot: Node3D
var model_node: Node3D = null
var thumbs: Node = null
var ui: CanvasLayer
var search: LineEdit
var cat_opt: OptionButton
var list: ItemList
var count_lbl: Label
var name_lbl: Label
var desc_lbl: Label
var src_lbl: Label
var pic_rect: TextureRect
var yaw := 0.6
var pitch := -0.32
var dist := 3.0
var target := Vector3(0.0, 0.5, 0.0)
var turning := true
var _dragging := false
var _shot := ""
var _shot_frames := 0
var _bake_dir := ""
var _bake_todo: Array = []
var _bake_done := 0
var _bake_missing: Array = []
var _bake_idle := 0


func _ready() -> void:
	var start_item := ""
	var start_search := ""
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := raw.strip_edges().trim_prefix("\"").trim_suffix("\"")
		if a.begins_with("--item="):
			start_item = a.trim_prefix("--item=")
		elif a.begins_with("--search="):
			start_search = a.trim_prefix("--search=")
		elif a.begins_with("--shot="):
			_shot = a.trim_prefix("--shot=")
		elif a == "--bake-gaps":
			_bake_dir = ProjectSettings.globalize_path(KItemThumbs.BAKED_DIR)
		elif a.begins_with("--bake-gaps="):
			_bake_dir = a.trim_prefix("--bake-gaps=")
	KItemGaps.register_hosts()
	all_ids = KItems.all_ids()
	all_ids.sort_custom(func(x, y): return KItems.label(str(x)).naturalnocasecmp_to(KItems.label(str(y))) < 0)
	_build_studio()
	thumbs = KItemThumbs.new()
	add_child(thumbs)
	_build_ui()
	if start_search != "":
		search.text = start_search
	_refresh_list()
	if start_item != "" and KItems.has_item(start_item):
		show_item(start_item)
	elif not shown_ids.is_empty():
		show_item(str(shown_ids[0]))
	if _bake_dir != "":
		_start_bake()


# ------------------------------------------------------------------------------------------------------------ the studio

func _build_studio() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.11, 0.13, 0.19)
	psm.sky_horizon_color = Color(0.32, 0.27, 0.22)
	psm.ground_horizon_color = Color(0.18, 0.15, 0.12)
	psm.ground_bottom_color = Color(0.08, 0.07, 0.06)
	sky.sky_material = psm
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.88
	if RenderingServer.get_current_rendering_method() != "gl_compatibility":
		env.tonemap_mode = Environment.TONE_MAPPER_AGX
		env.tonemap_agx_contrast = 1.14
		if DisplayServer.get_name() != "headless":
			env.ssao_enabled = true
			env.ssao_radius = 0.4
	we.environment = env
	add_child(we)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-34.0, 32.0, 0.0)
	key.light_color = Color(1.0, 0.95, 0.87)
	key.light_energy = 1.72
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 30.0
	add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-20.0, -148.0, 0.0)
	rim.light_color = Color(0.72, 0.85, 1.0)
	rim.light_energy = 0.78
	add_child(rim)
	var bounce := OmniLight3D.new()
	bounce.position = Vector3(-1.4, 1.25, 2.2)
	bounce.light_color = Color(1.0, 0.88, 0.72)
	bounce.light_energy = 0.55
	bounce.omni_range = 7.5
	add_child(bounce)
	var floor_m := MeshInstance3D.new()
	var fm := CylinderMesh.new()
	fm.top_radius = 14.0
	fm.bottom_radius = 14.0
	fm.height = 0.04
	fm.radial_segments = 64
	var m_floor := StandardMaterial3D.new()
	m_floor.albedo_color = Color(0.13, 0.115, 0.098)
	m_floor.roughness = 0.9
	fm.material = m_floor
	floor_m.mesh = fm
	floor_m.position = Vector3(0.0, -0.10, 0.0)
	add_child(floor_m)
	# the plinth: its top at y = 0, the item stands on it
	var plinth := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.95
	pm.bottom_radius = 1.02
	pm.height = 0.08
	pm.radial_segments = 64
	var m_stage := StandardMaterial3D.new()
	m_stage.albedo_color = Color(0.30, 0.26, 0.21)
	m_stage.roughness = 0.72
	pm.material = m_stage
	plinth.mesh = pm
	plinth.position = Vector3(0.0, -0.04, 0.0)
	add_child(plinth)
	var ring := MeshInstance3D.new()
	var rm := TorusMesh.new()
	rm.inner_radius = 0.95
	rm.outer_radius = 1.0
	var m_brass := StandardMaterial3D.new()
	m_brass.albedo_color = Color(0.80, 0.62, 0.28)
	m_brass.metallic = 0.76
	m_brass.roughness = 0.30
	rm.material = m_brass
	ring.mesh = rm
	ring.position = Vector3(0.0, -0.005, 0.0)
	add_child(ring)
	pivot = Node3D.new()
	pivot.name = "Turntable"
	add_child(pivot)
	cam = Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.02
	cam.far = 400.0
	add_child(cam)
	cam.make_current()


func _place_camera() -> void:
	var dir := Vector3(sin(yaw) * cos(pitch), -sin(pitch), cos(yaw) * cos(pitch))
	cam.look_at_from_position(target + dir * dist, target, Vector3.UP)


# ------------------------------------------------------------------------------------------------------------ the panels

static func _sb(bg: Color, border: Color, radius := 6, px := 12, py := 10) -> StyleBoxFlat:
	return KratorHostUI._box_style(bg, border, radius, px, py)


func _label(text: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	return l


func _build_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	var left := PanelContainer.new()
	left.add_theme_stylebox_override("panel", _sb(PANEL_BG, BORDER, 8, 12, 10))
	left.anchor_top = 0.0
	left.anchor_bottom = 1.0
	left.offset_left = 12
	left.offset_top = 12
	left.offset_bottom = -12
	left.offset_right = 392
	ui.add_child(left)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	left.add_child(col)
	col.add_child(_label("PROP VIEWER", 20, BRASS))
	col.add_child(_label("Every item of the world, one at a time", 12, MUTED))
	search = LineEdit.new()
	search.placeholder_text = "Search names and ids…"
	search.clear_button_enabled = true
	search.text_changed.connect(func(_t: String): _refresh_list())
	col.add_child(search)
	cat_opt = OptionButton.new()
	cat_opt.add_item("All kinds")
	cat_opt.set_item_metadata(0, "")
	var cats := {}
	for id_v: Variant in all_ids:
		cats[KItems.category(str(id_v))] = true
	var cat_keys: Array = cats.keys()
	cat_keys.sort()
	for c: String in cat_keys:
		cat_opt.add_item(c.capitalize())
		cat_opt.set_item_metadata(cat_opt.item_count - 1, c)
	cat_opt.add_item("No model of its own (stand-ins)")
	cat_opt.set_item_metadata(cat_opt.item_count - 1, GAPS_FILTER)
	cat_opt.item_selected.connect(func(i: int):
		cat_filter = str(cat_opt.get_item_metadata(i))
		_refresh_list())
	col.add_child(cat_opt)
	count_lbl = _label("", 12, INK)
	col.add_child(count_lbl)
	list = ItemList.new()
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.add_theme_font_size_override("font_size", 13)
	list.item_selected.connect(func(i: int): show_item(str(shown_ids[i])))
	col.add_child(list)
	var nav := HBoxContainer.new()
	col.add_child(nav)
	var b_prev := KratorHostUI._make_btn("◀ Prev", "The previous item in the list (Up or [)")
	b_prev.pressed.connect(func(): step(-1))
	nav.add_child(b_prev)
	var b_next := KratorHostUI._make_btn("Next ▶", "The next item in the list (Down or ])")
	b_next.pressed.connect(func(): step(1))
	nav.add_child(b_next)
	var b_turn := KratorHostUI._make_btn("Turntable (T)", "Turn the table", true)
	b_turn.button_pressed = turning
	b_turn.toggled.connect(func(on: bool): turning = on)
	nav.add_child(b_turn)
	var b_gal := KratorHostUI._make_btn("<< Gallery (F2)", "Back to the Gallery")
	b_gal.pressed.connect(func(): KratorGalleryNav.return_to_gallery(get_tree()))
	col.add_child(b_gal)

	var right := PanelContainer.new()
	right.add_theme_stylebox_override("panel", _sb(PANEL_BG, BORDER, 8, 12, 10))
	right.anchor_left = 1.0
	right.anchor_right = 1.0
	right.offset_left = -372
	right.offset_right = -12
	right.offset_top = 12
	ui.add_child(right)
	var rc := VBoxContainer.new()
	rc.add_theme_constant_override("separation", 6)
	right.add_child(rc)
	name_lbl = _label("", 17, BRASS)
	name_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_lbl.custom_minimum_size = Vector2(340, 0)
	rc.add_child(name_lbl)
	desc_lbl = _label("", 12, INK)
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.custom_minimum_size = Vector2(340, 0)
	rc.add_child(desc_lbl)
	src_lbl = _label("", 11, MUTED)
	src_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	src_lbl.custom_minimum_size = Vector2(340, 0)
	rc.add_child(src_lbl)
	rc.add_child(_label("Inventory picture", 11, MUTED))
	var pic_wrap := PanelContainer.new()
	pic_wrap.add_theme_stylebox_override("panel", _sb(Color(0.05, 0.045, 0.04, 1.0), BORDER, 4, 2, 2))
	pic_wrap.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	rc.add_child(pic_wrap)
	pic_rect = TextureRect.new()
	pic_rect.custom_minimum_size = Vector2(KItemThumbs.SIZE, KItemThumbs.SIZE)
	pic_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic_wrap.add_child(pic_rect)


func _matches(id: String, words: PackedStringArray) -> bool:
	if cat_filter == GAPS_FILTER:
		if KItemThumbs.has_model(id):
			return false
	elif cat_filter != "" and KItems.category(id) != cat_filter:
		return false
	if words.is_empty():
		return true
	var hay := (KItems.label(id) + " " + id).to_lower()
	for w in words:
		if not hay.contains(w):
			return false
	return true


func _refresh_list() -> void:
	var words := search.text.strip_edges().to_lower().split(" ", false)
	shown_ids.clear()
	list.clear()
	for id_v: Variant in all_ids:
		var id := str(id_v)
		if _matches(id, words):
			shown_ids.append(id)
			list.add_item(KItems.label(id))
			list.set_item_tooltip(list.item_count - 1, id)
	count_lbl.text = "%d of %d items" % [shown_ids.size(), all_ids.size()]
	var at := shown_ids.find(current)
	if at >= 0:
		list.select(at)
		list.ensure_current_is_visible()


func step(d: int) -> void:
	if shown_ids.is_empty():
		return
	var at := shown_ids.find(current)
	var nxt := 0 if at < 0 else posmod(at + d, shown_ids.size())
	show_item(str(shown_ids[nxt]))


# ------------------------------------------------------------------------------------------------------------ an item

## where the item's model comes from, in words
static func model_source(id: String) -> String:
	var p := KItemThumbs.model_path(id)
	if p != "":
		if FileAccess.file_exists(p):
			return "Model: " + p
		return "Model not in this checkout: %s (the character pieces are git-ignored; python3 godot/tools/sync_core.py copies them in)" % p
	if KItemModels.has(id):
		return "Model: drawn in GDScript (krator/items/kitem_models.gd)"
	var s := KItemGaps.stand_in_path(id)
	if s != "":
		return "No model of its own: pictured by the stand-in %s (krator/items/kitem_gaps.gd)" % s
	return "No model of its own and no stand-in: add one to data/items/thumb_models.json"


func show_item(id: String) -> void:
	current = id
	if model_node != null:
		model_node.queue_free()
		model_node = null
	var m := KItemGaps.picture_model(id)
	var bb := AABB(Vector3(-0.2, 0.0, -0.2), Vector3(0.4, 0.4, 0.4))
	if m != null:
		bb = KItemThumbs.bounds(m)
		m.position = Vector3(-bb.get_center().x, -bb.position.y, -bb.get_center().z)
		pivot.add_child(m)
		model_node = m
	var longest := maxf(bb.size.x, maxf(bb.size.y, bb.size.z))
	target = Vector3(0.0, bb.size.y * 0.5, 0.0)
	dist = clampf(longest * 2.1 + 0.4, 0.8, 120.0)
	pivot.rotation.y = 0.0
	_place_camera()
	name_lbl.text = KItems.label(id)
	desc_lbl.text = KItems.describe(id) + "\n" + id
	src_lbl.text = model_source(id)
	pic_rect.texture = thumbs.call("texture", id)
	var at := shown_ids.find(id)
	if at >= 0 and list != null:
		list.select(at)
		list.ensure_current_is_visible()


# ------------------------------------------------------------------------------------------------------------ input

func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		match (ev as InputEventKey).keycode:
			KEY_UP, KEY_BRACKETLEFT:
				step(-1)
			KEY_DOWN, KEY_BRACKETRIGHT:
				step(1)
			KEY_T:
				turning = not turning
			KEY_F1:
				ui.visible = not ui.visible
			KEY_F2:
				KratorGalleryNav.return_to_gallery(get_tree())
	elif ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.button_index in [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT]:
			_dragging = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			dist = maxf(0.3, dist * 0.9)
			_place_camera()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			dist = minf(200.0, dist * 1.1)
			_place_camera()
	elif ev is InputEventMouseMotion and _dragging:
		var mm := ev as InputEventMouseMotion
		yaw -= mm.relative.x * 0.008
		pitch = clampf(pitch + mm.relative.y * 0.006, -1.3, 0.25)
		_place_camera()


func _process(dt: float) -> void:
	if turning and _bake_dir == "":
		pivot.rotation.y += dt * 0.45
	if current != "" and pic_rect != null:
		pic_rect.texture = thumbs.call("texture", current)
	if _shot != "":
		_shot_frames += 1
		if _shot_frames >= 30:
			var img := get_viewport().get_texture().get_image()
			DirAccess.make_dir_recursive_absolute(_shot.get_base_dir())
			img.save_png(_shot)
			print("WROTE_SHOT " + _shot)
			_shot = ""
			get_tree().quit(0)
	if _bake_dir != "":
		_bake_step()


# ------------------------------------------------------------------------------------------------------------ the bake

func _start_bake() -> void:
	turning = false
	DirAccess.make_dir_recursive_absolute(_bake_dir)
	thumbs.set("models_from", KItemGaps.picture_model)
	thumbs.connect("drawn", _on_baked)
	for id_v: Variant in KItemGaps.ids():
		var id := str(id_v)
		if KItemGaps.stand_in_path(id) == "":
			_bake_missing.append(id)
		else:
			_bake_todo.append(id)
	print("PROP VIEWER bake: %d to draw, %d with no stand-in" % [_bake_todo.size(), _bake_missing.size()])
	for id: String in _bake_todo:
		thumbs.call("draw", id)


func _on_baked(id: String, img: Image) -> void:
	if not _bake_todo.has(id):
		return
	var out := _bake_dir.path_join(id.validate_filename() + ".png")
	img.save_png(out)
	_bake_done += 1
	_bake_idle = 0
	show_item(id)
	print("BAKED %s %s" % [id, out])


func _bake_step() -> void:
	_bake_idle += 1
	if int(thumbs.call("pending")) == 0 or _bake_idle > 600:
		print("PROP VIEWER bake: drew %d of %d" % [_bake_done, _bake_todo.size()])
		for id: String in _bake_missing:
			print("  NO STAND-IN %s" % id)
		_bake_dir = ""
		get_tree().quit(0 if _bake_done == _bake_todo.size() and _bake_missing.is_empty() else 1)
