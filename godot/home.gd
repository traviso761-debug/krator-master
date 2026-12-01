extends Control
## THE HOME SCREEN (the owner, 2026-11-30): four large square areas of different colours, one a quadrant, and the
## character button where they meet. Clicking an area (or 1-4, or C for the character) MAXIMIZES it: it grows to fill
## the window and shows what it holds; Esc or its Back button brings the four back.
##   Characters + Combat   the Character Creator and the outfit, animation, combat, prop and trade labs
##   Biomes + World        the open-world provinces, the major settlements (a small picture each) with the minor ones
##                         near them as plain links, and the ported biomes
##   Kits, Fauna + Objects the settlement and building kits, the vehicles and vessels, the fauna, the objects
##   Lore                  the Tongues, the Krator System, the globe, and the encyclopedia (krator/lore.gd: an entry is one
##                         paragraph, and is what a lore term's tooltip shows anywhere in the game)
## What each holds is data: res://data/home/home.json, on KratorGalleryNav's entries. G opens the full Gallery.
##   godot --path godot res://home.tscn -- [--open=characters|world|kits|lore|character] [--shot=<png>]
const KratorLore := preload("res://krator/lore.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const CFG_PATH := "res://data/home/home.json"
const THUMB_DIR := "res://data/home/thumbs"
const BG := Color(0.071, 0.063, 0.051)
const INK := Color(0.96, 0.93, 0.86)
const GAP := 18.0
const HEAD := 64.0
const GROW_S := 0.22

var cfg: Dictionary = {}
var by_id: Dictionary = {}                 # entry id -> the Gallery's entry
var tiles: Dictionary = {}                 # quadrant id (and "character") -> {panel, color, title, blurb, back, holder, built, q}
var order: Array[String] = []              # the four quadrants, reading order
var maxed := ""                            # "" the four, else a quadrant's id or "character"
var grow := 0.0                            # 0 the four, 1 one maximized
var _grow_from := 0.0
var _grow_to := 0.0
var _grow_t := 1.0
var _hover := ""
var title_lbl: Label
var hint_lbl: Label
var _shot_path := ""
var _shot_frames := 0
var _lore_ui: Dictionary = {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG_PATH)) if FileAccess.file_exists(CFG_PATH) else null
	cfg = parsed if parsed is Dictionary else {"quadrants": []}
	for e_v: Variant in KratorGalleryNav.discover_entries():
		by_id[str((e_v as Dictionary).get("id", ""))] = e_v
	var bg := ColorRect.new()
	bg.color = BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	title_lbl = Label.new()
	title_lbl.text = "KRATOR"
	title_lbl.add_theme_font_size_override("font_size", 30)
	title_lbl.add_theme_color_override("font_color", Color(0.90, 0.79, 0.52))
	add_child(title_lbl)
	hint_lbl = Label.new()
	hint_lbl.text = "Click an area to open it  ·  1-4  ·  C character  ·  G the full Gallery  ·  Esc back"
	hint_lbl.add_theme_font_size_override("font_size", 12)
	hint_lbl.add_theme_color_override("font_color", Color(0.70, 0.63, 0.50))
	add_child(hint_lbl)
	for q_v: Variant in (cfg.get("quadrants", []) as Array):
		var q: Dictionary = q_v
		var qid := str(q.get("id", ""))
		order.append(qid)
		tiles[qid] = _make_tile(qid, str(q.get("title", qid)), str(q.get("blurb", "")), Color(str(q.get("color", "#555555"))), q)
		# the lower two carry their words at the foot, clear of the character button that stands on their upper corners
		if order.size() > 2:
			(tiles[qid] as Dictionary)["low"] = true
			((tiles[qid] as Dictionary)["vbox"] as VBoxContainer).alignment = BoxContainer.ALIGNMENT_END
	tiles["character"] = _make_tile("character", "Character", "", Color(0.80, 0.63, 0.24), {})
	_refresh_character_face()
	resized.connect(_layout)
	var open_at := ""
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := raw.strip_edges()
		if a.begins_with("--open="):
			open_at = a.trim_prefix("--open=")
		elif a.begins_with("--shot="):
			_shot_path = a.trim_prefix("--shot=").trim_prefix("\"").trim_suffix("\"")
	# back from a scene this screen opened: the quadrant it was opened from, as it was left
	if open_at == "" and KratorGalleryNav.opened_from_home and tiles.has(KratorGalleryNav.home_hub):
		open_at = KratorGalleryNav.home_hub
	KratorGalleryNav.opened_from_home = false
	KratorGalleryNav.opened_from_gallery = false
	KratorGalleryNav.pending_entry = {}
	KratorGalleryNav.home_redirect_done = true
	if tiles.has(open_at):
		maximize(open_at, true)
	_layout()


# ---------------------------------------------------------------------------
# the areas
# ---------------------------------------------------------------------------

static func _sb(bg: Color, border: Color, radius: int, pad: int) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(2)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(pad)
	return s


func _make_tile(id: String, title: String, blurb: String, col: Color, q: Dictionary) -> Dictionary:
	var p := PanelContainer.new()
	p.name = "Tile_" + id
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	p.clip_contents = true
	add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	v.mouse_filter = Control.MOUSE_FILTER_PASS
	p.add_child(v)
	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 12)
	head.mouse_filter = Control.MOUSE_FILTER_PASS
	v.add_child(head)
	var back := Button.new()
	back.text = "←  Home"
	back.tooltip_text = "Back to the four areas (Esc)"
	back.focus_mode = Control.FOCUS_NONE
	back.visible = false
	back.pressed.connect(restore)
	head.add_child(back)
	var tl := Label.new()
	tl.text = title
	tl.add_theme_font_size_override("font_size", 30 if id != "character" else 17)
	tl.add_theme_color_override("font_color", INK)
	tl.clip_text = true
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(tl)
	var key := Label.new()
	key.text = str(q.get("key", "C" if id == "character" else ""))
	key.add_theme_font_size_override("font_size", 15)
	key.add_theme_color_override("font_color", Color(INK.r, INK.g, INK.b, 0.55))
	head.add_child(key)
	var bl := Label.new()
	bl.text = blurb
	bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl.custom_minimum_size = Vector2(100.0, 0.0)
	bl.add_theme_font_size_override("font_size", 15 if id != "character" else 12)
	bl.add_theme_color_override("font_color", Color(INK.r, INK.g, INK.b, 0.86))
	v.add_child(bl)
	var holder := ScrollContainer.new()
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	holder.visible = false
	v.add_child(holder)
	var t := {"id": id, "panel": p, "color": col, "title": tl, "blurb": bl, "back": back, "holder": holder, "built": false, "q": q, "key": key, "vbox": v, "low": false}
	p.gui_input.connect(func(ev: InputEvent):
		if maxed == "" and ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			maximize(id)
			accept_event())
	p.mouse_entered.connect(func():
		_hover = id
		_paint())
	p.mouse_exited.connect(func():
		if _hover == id:
			_hover = ""
			_paint())
	return t


func _paint() -> void:
	for id: String in tiles:
		var t: Dictionary = tiles[id]
		var col: Color = t["color"]
		var is_max: bool = maxed == id
		var lit: bool = _hover == id and maxed == ""
		var bg := col.darkened(0.62) if is_max else (col.lightened(0.10) if lit else col)
		var radius := 12 if is_max else (26 if id == "character" else 22)
		(t["panel"] as PanelContainer).add_theme_stylebox_override("panel", _sb(bg, col.lightened(0.35 if lit or is_max else 0.18), radius, 22 if id != "character" or is_max else 14))
		(t["panel"] as Control).mouse_default_cursor_shape = Control.CURSOR_ARROW if is_max else Control.CURSOR_POINTING_HAND


## where the four stand, and the one that is growing
func _layout() -> void:
	var w := size.x
	var h := size.y
	title_lbl.position = Vector2(GAP + 4.0, 12.0)
	hint_lbl.position = Vector2(GAP + 150.0, 26.0)
	var side := floorf(minf((w - GAP * 3.0) * 0.5, (h - HEAD - GAP * 2.0) * 0.5))
	var x0 := floorf((w - side * 2.0 - GAP) * 0.5)
	var y0 := HEAD
	var full := Rect2(GAP, HEAD - 8.0, w - GAP * 2.0, h - HEAD - GAP + 8.0)
	var a := smoothstep(0.0, 1.0, grow)
	for i in range(order.size()):
		var home := Rect2(x0 + float(i % 2) * (side + GAP), y0 + float(i / 2) * (side + GAP), side, side)
		_place(order[i], home, full, a)
	var cs := clampf(side * 0.42, 140.0, 210.0)
	var mid := Vector2(x0 + side + GAP * 0.5, y0 + side + GAP * 0.5)
	_place("character", Rect2(mid - Vector2(cs, cs) * 0.5, Vector2(cs, cs)), full, a)
	_paint()


func _place(id: String, home: Rect2, full: Rect2, a: float) -> void:
	if not tiles.has(id):
		return
	var p := (tiles[id] as Dictionary)["panel"] as PanelContainer
	if maxed == id:
		p.position = home.position.lerp(full.position, a)
		p.size = home.size.lerp(full.size, a)
		p.modulate.a = 1.0
		p.visible = true
		p.z_index = 2
	else:
		p.position = home.position
		p.size = home.size
		p.modulate.a = 1.0 - a
		p.visible = a < 0.999
		p.z_index = 1 if id == "character" else 0


func maximize(id: String, at_once: bool = false) -> void:
	if not tiles.has(id):
		return
	maxed = id
	var t: Dictionary = tiles[id]
	if not bool(t["built"]):
		t["built"] = true
		_build_contents(id, t)
	(t["back"] as Button).visible = true
	(t["holder"] as Control).visible = true
	(t["vbox"] as VBoxContainer).alignment = BoxContainer.ALIGNMENT_BEGIN
	(t["blurb"] as Control).visible = id != "character"
	(t["key"] as Control).visible = false
	if id == "character":
		(t["title"] as Label).text = "Your characters"
		(t["title"] as Label).add_theme_font_size_override("font_size", 30)
	hint_lbl.text = "Esc back to the four areas  ·  G the full Gallery"
	_grow_from = grow
	_grow_to = 1.0
	_grow_t = 1.0 if at_once else 0.0
	if at_once:
		grow = 1.0
	_layout()


func restore() -> void:
	if maxed == "":
		return
	_grow_from = grow
	_grow_to = 0.0
	_grow_t = 0.0


func _restored() -> void:
	var t: Dictionary = tiles[maxed]
	(t["back"] as Button).visible = false
	(t["holder"] as Control).visible = false
	(t["vbox"] as VBoxContainer).alignment = BoxContainer.ALIGNMENT_END if bool(t["low"]) else BoxContainer.ALIGNMENT_BEGIN
	(t["blurb"] as Control).visible = true
	(t["key"] as Control).visible = true
	if maxed == "character":
		(t["title"] as Label).add_theme_font_size_override("font_size", 17)
		_refresh_character_face()
	maxed = ""
	hint_lbl.text = "Click an area to open it  ·  1-4  ·  C character  ·  G the full Gallery  ·  Esc back"
	_layout()


func _process(dt: float) -> void:
	if _grow_t < 1.0:
		_grow_t = minf(1.0, _grow_t + dt / GROW_S)
		grow = lerpf(_grow_from, _grow_to, _grow_t)
		if _grow_t >= 1.0 and _grow_to == 0.0 and maxed != "":
			grow = 0.0
			_restored()
	# every frame: a wrapping label has no height of its own until it has a width, and a panel laid out once took the
	# label's first, tall guess (the areas came out taller than square, the character button a pillar)
	_layout()
	if _shot_path != "":
		_shot_frames += 1
		if _shot_frames == 40:
			get_viewport().get_texture().get_image().save_png(_shot_path)
			get_tree().quit(0)


func _unhandled_key_input(ev: InputEvent) -> void:
	var k := ev as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	if get_viewport().gui_get_focus_owner() is LineEdit:
		if k.keycode == KEY_ESCAPE:
			get_viewport().gui_release_focus()
		return
	if k.keycode == KEY_ESCAPE:
		restore()
	elif k.keycode == KEY_G:
		_open_gallery()
	elif maxed == "":
		if k.keycode >= KEY_1 and k.keycode <= KEY_4 and int(k.keycode - KEY_1) < order.size():
			maximize(order[int(k.keycode - KEY_1)])
		elif k.keycode == KEY_C:
			maximize("character")


# ---------------------------------------------------------------------------
# what an area holds
# ---------------------------------------------------------------------------

func _build_contents(id: String, t: Dictionary) -> void:
	var holder := t["holder"] as ScrollContainer
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 10)
	holder.add_child(v)
	var col: Color = t["color"]
	if id == "character":
		_build_character(v, col)
		return
	var q: Dictionary = t["q"]
	if q.has("links"):
		_build_lore(v, q, col)
		return
	for g_v: Variant in (q.get("groups", []) as Array):
		var g: Dictionary = g_v
		var items := _group_items(g)
		if items.is_empty():
			continue
		v.add_child(_group_title("%s  (%d)" % [str(g.get("title", "")), items.size()] if items.size() > 6 else str(g.get("title", ""))))
		var flow := HFlowContainer.new()
		flow.add_theme_constant_override("h_separation", 10)
		flow.add_theme_constant_override("v_separation", 10)
		v.add_child(flow)
		var kind := str(g.get("kind", "card"))
		var labels: Dictionary = g.get("labels", {}) as Dictionary
		for it_v: Variant in items:
			var it: Dictionary = it_v
			var e: Dictionary = it["entry"]
			match kind:
				"major":
					flow.add_child(_major(e, it.get("near", []) as Array, col))
				"link":
					flow.add_child(_link(e, col))
				_:
					flow.add_child(_card(e, col, 420.0 if kind == "wide" else 300.0, str(labels.get(str(e.get("id", "")), ""))))
	var all := Button.new()
	all.text = "Browse everything in the Gallery  (G)"
	all.focus_mode = Control.FOCUS_NONE
	all.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	all.pressed.connect(_open_gallery)
	v.add_child(all)


## a group's entries: [{entry, near: [entry, ...]}], those the Gallery knows
func _group_items(g: Dictionary) -> Array:
	var out: Array = []
	if g.has("section"):
		var skip: Array = g.get("skip", []) as Array
		for id: String in by_id:
			var e: Dictionary = by_id[id]
			if str(e.get("section", "")) == str(g["section"]) and not skip.has(id):
				out.append({"entry": e})
		return out
	for it_v: Variant in (g.get("entries", []) as Array):
		var id2 := str((it_v as Dictionary).get("id", "")) if it_v is Dictionary else str(it_v)
		var e2 := _entry(id2)
		if e2.is_empty():
			continue
		var near: Array = []
		if it_v is Dictionary:
			for n_v: Variant in ((it_v as Dictionary).get("near", []) as Array):
				var ne := _entry(str((n_v as Dictionary).get("id", "")) if n_v is Dictionary else str(n_v))
				if ne.is_empty():
					continue
				if n_v is Dictionary and (n_v as Dictionary).has("label"):
					ne = ne.duplicate()
					ne["home_label"] = str((n_v as Dictionary)["label"])
				near.append(ne)
		out.append({"entry": e2, "near": near})
	return out


func _entry(id: String) -> Dictionary:
	var canon := str(KratorGalleryNav.ALIASES.get(id, id))
	return by_id.get(canon, {}) as Dictionary


static func short_name(e: Dictionary) -> String:
	var n := str(e.get("name", e.get("id", "?")))
	for sep: String in [" — ", " - "]:
		if n.contains(sep):
			return n.get_slice(sep, 0)
	return n


static func sub_name(e: Dictionary) -> String:
	var n := str(e.get("name", ""))
	for sep: String in [" — ", " - "]:
		if n.contains(sep):
			return n.get_slice(sep, 1)
	return str(e.get("tag", ""))


func _group_title(txt: String) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", 18)
	l.add_theme_color_override("font_color", INK)
	return l


## the tooltip of anything that names a place or a people: the lore's paragraph for it when the encyclopedia has one,
## else the Gallery's own blurb
func _tip(e: Dictionary) -> String:
	var lore := KratorLore.tip_for_name(str(e.get("name", "")))
	if lore != "":
		return lore
	return KratorLore.wrap_text(str(e.get("blurb", "")))


func _button_style(b: Button, col: Color, ready: bool) -> void:
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", _sb(col.darkened(0.30 if ready else 0.55), col.lightened(0.10), 8, 10))
	b.add_theme_stylebox_override("hover", _sb(col.darkened(0.12), col.lightened(0.40), 8, 10))
	b.add_theme_stylebox_override("pressed", _sb(col.darkened(0.42), col.lightened(0.40), 8, 10))
	b.add_theme_color_override("font_color", INK if ready else Color(INK.r, INK.g, INK.b, 0.5))


func _card(e: Dictionary, col: Color, width: float, label: String = "") -> Control:
	var ready := bool(e.get("ready", false))
	var b := Button.new()
	b.custom_minimum_size = Vector2(width, 78.0)
	b.text = "%s\n%s" % [label if label != "" else short_name(e), (sub_name(e) if label == "" else short_name(e)) + ("" if ready else "   (needs data)")]
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 15)
	b.tooltip_text = _tip(e)
	_button_style(b, col, ready)
	b.pressed.connect(func(): open_entry(e))
	return b


func _link(e: Dictionary, col: Color) -> Control:
	var b := Button.new()
	b.text = short_name(e)
	b.add_theme_font_size_override("font_size", 13)
	b.tooltip_text = _tip(e)
	_button_style(b, col, bool(e.get("ready", false)))
	b.pressed.connect(func(): open_entry(e))
	return b


## a major settlement: its small picture, its name, and under it the minor places near it as plain links
func _major(e: Dictionary, near: Array, col: Color) -> Control:
	var box := VBoxContainer.new()
	box.custom_minimum_size = Vector2(300.0, 0.0)
	box.add_theme_constant_override("separation", 4)
	var b := Button.new()
	b.custom_minimum_size = Vector2(300.0, 96.0)
	b.tooltip_text = _tip(e)
	_button_style(b, col, bool(e.get("ready", false)))
	b.pressed.connect(func(): open_entry(e))
	box.add_child(b)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8.0
	row.offset_top = 8.0
	row.offset_right = -8.0
	row.offset_bottom = -8.0
	row.add_theme_constant_override("separation", 10)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	row.add_child(_thumb(e, col))
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(names)
	var n1 := Label.new()
	n1.text = short_name(e)
	n1.add_theme_font_size_override("font_size", 17)
	n1.add_theme_color_override("font_color", INK)
	n1.clip_text = true
	names.add_child(n1)
	var n2 := Label.new()
	n2.text = sub_name(e)
	n2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	n2.max_lines_visible = 2
	n2.add_theme_font_size_override("font_size", 12)
	n2.add_theme_color_override("font_color", Color(INK.r, INK.g, INK.b, 0.8))
	names.add_child(n2)
	if not near.is_empty():
		var nf := HFlowContainer.new()
		nf.add_theme_constant_override("h_separation", 4)
		nf.add_theme_constant_override("v_separation", 2)
		box.add_child(nf)
		var nl := Label.new()
		nl.text = "near:"
		nl.add_theme_font_size_override("font_size", 12)
		nl.add_theme_color_override("font_color", Color(INK.r, INK.g, INK.b, 0.6))
		nf.add_child(nl)
		for ne_v: Variant in near:
			var ne: Dictionary = ne_v
			var lb := LinkButton.new()
			lb.text = str(ne["home_label"]) if ne.has("home_label") else (short_name(ne) if short_name(ne) != short_name(e) else sub_name(ne))
			lb.tooltip_text = _tip(ne)
			lb.focus_mode = Control.FOCUS_NONE
			lb.add_theme_font_size_override("font_size", 12)
			lb.add_theme_color_override("font_color", INK)
			lb.pressed.connect(func(): open_entry(ne))
			nf.add_child(lb)
	return box


static func thumb_path(id: String) -> String:
	return "%s/%s.jpg" % [THUMB_DIR, id.replace(":", "_")]


## the settlement's small picture (data/home/thumbs/<id>.jpg), or a tile of the area's colour with its initial
func _thumb(e: Dictionary, col: Color) -> Control:
	var path := thumb_path(str(e.get("id", "")))
	if FileAccess.file_exists(path):
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null and not img.is_empty():
			var tr := TextureRect.new()
			tr.texture = ImageTexture.create_from_image(img)
			tr.custom_minimum_size = Vector2(128.0, 72.0)
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			tr.set_meta("has_picture", true)
			return tr
	var pc := PanelContainer.new()
	pc.custom_minimum_size = Vector2(128.0, 72.0)
	pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pc.add_theme_stylebox_override("panel", _sb(col.darkened(0.5), col.lightened(0.2), 6, 4))
	var il := Label.new()
	il.text = short_name(e).left(1)
	il.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	il.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	il.add_theme_font_size_override("font_size", 34)
	il.add_theme_color_override("font_color", Color(INK.r, INK.g, INK.b, 0.5))
	pc.add_child(il)
	return pc


func open_entry(e: Dictionary) -> void:
	KratorGalleryNav.open_entry(get_tree(), e)
	KratorGalleryNav.opened_from_home = true
	KratorGalleryNav.home_hub = maxed


func _open_gallery() -> void:
	KratorGalleryNav.home_redirect_done = true
	if KratorGalleryNav.res_exists("res://gallery.tscn"):
		get_tree().change_scene_to_file("res://gallery.tscn")


# ---------------------------------------------------------------------------
# the character button: the active character on its face; maximized, the saved characters to pick from
# ---------------------------------------------------------------------------

func _refresh_character_face() -> void:
	if not tiles.has("character") or maxed == "character":
		return
	var t: Dictionary = tiles["character"]
	var act := PlayerAvatar.get_active_preset()
	(t["title"] as Label).text = str(act.get("name", "Character"))
	var meta := PlayerAvatar.get_culture_meta(str(act.get("culture", "")))
	(t["blurb"] as Label).text = "%s\nclick to choose" % str(meta.get("label", "")).get_slice("(", 0).strip_edges()


func _build_character(v: VBoxContainer, col: Color) -> void:
	for c in v.get_children():
		c.queue_free()
	var store := PlayerAvatar.load_store()
	var sel := str(store.get("selected_id", ""))
	v.add_child(_group_title("Saved characters: the one picked is who you walk the world and spar as"))
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 10)
	flow.add_theme_constant_override("v_separation", 10)
	v.add_child(flow)
	for p_v: Variant in (store.get("presets", []) as Array):
		var p: Dictionary = p_v
		var pid := str(p.get("id", ""))
		var meta := PlayerAvatar.get_culture_meta(str(p.get("culture", "")))
		var b := Button.new()
		b.custom_minimum_size = Vector2(300.0, 78.0)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = "%s%s\n%s" % ["●  " if pid == sel else "", str(p.get("name", "Wayfarer")), str(meta.get("label", ""))]
		b.add_theme_font_size_override("font_size", 15)
		b.tooltip_text = KratorLore.tip_for_name(str(meta.get("label", "")).get_slice("(", 0).strip_edges())
		_button_style(b, col if pid == sel else col.darkened(0.25), true)
		b.pressed.connect(func():
			PlayerAvatar.set_active_preset_id(pid)
			_build_character(v, col))
		flow.add_child(b)
	v.add_child(_group_title("Do"))
	var acts := HFlowContainer.new()
	acts.add_theme_constant_override("h_separation", 10)
	v.add_child(acts)
	for spec: Array in [["Open the Character Creator", "creator"], ["Spar as the picked character", "spar"], ["Characters + Combat labs", "labs"]]:
		var ab := Button.new()
		ab.text = str(spec[0])
		ab.custom_minimum_size = Vector2(300.0, 54.0)
		ab.add_theme_font_size_override("font_size", 15)
		_button_style(ab, col, true)
		var what := str(spec[1])
		ab.pressed.connect(func(): _character_action(what))
		acts.add_child(ab)


func _character_action(what: String) -> void:
	match what:
		"creator":
			var e := _entry("lab:character_creator")
			open_entry(e if not e.is_empty() else {"id": "lab:character_creator", "name": "Character Creator", "scene": "res://character_creator.tscn"})
		"spar":
			var act := PlayerAvatar.get_active_preset()
			open_entry({"id": "lab:character_creator_spar", "name": "Sparring Arena — " + str(act.get("name", "Adventurer")), "scene": "res://character_lab.tscn",
				"mode": "combat", "preset": "player_preset_duel", "user_preset_id": str(act.get("id", ""))})
		"labs":
			var keep := tiles["character"] as Dictionary
			(keep["back"] as Button).visible = false
			(keep["holder"] as Control).visible = false
			(keep["key"] as Control).visible = true
			(keep["title"] as Label).add_theme_font_size_override("font_size", 17)
			maxed = ""
			_refresh_character_face()
			maximize("characters", true)


# ---------------------------------------------------------------------------
# lore: the three pages, and the encyclopedia
# ---------------------------------------------------------------------------

func _build_lore(v: VBoxContainer, q: Dictionary, col: Color) -> void:
	var links := HFlowContainer.new()
	links.add_theme_constant_override("h_separation", 10)
	v.add_child(links)
	for l_v: Variant in (q.get("links", []) as Array):
		var l: Dictionary = l_v
		var abs_path := ProjectSettings.globalize_path("res://").path_join(str(l.get("file", ""))).simplify_path()
		var there := FileAccess.file_exists(abs_path)
		var b := Button.new()
		b.custom_minimum_size = Vector2(300.0, 78.0)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.text = "%s\n%s" % [str(l.get("title", "")), str(l.get("note", "")) if there else "not built here: " + str(l.get("build", "missing"))]
		b.add_theme_font_size_override("font_size", 15)
		b.tooltip_text = ("Opens in your browser:\n" + abs_path) if there else ("Run in the repo root, then reopen:\n" + str(l.get("build", "")))
		b.set_meta("file", abs_path)
		b.set_meta("there", there)
		_button_style(b, col, there)
		b.pressed.connect(func():
			if there:
				OS.shell_open(abs_path)
			else:
				DisplayServer.clipboard_set(str(l.get("build", ""))))
		links.add_child(b)
	var entries := KratorLore.entries()
	v.add_child(_group_title("Encyclopedia  (%d entries; each is also the tooltip of its term)" % entries.size()))
	if entries.is_empty():
		var none := Label.new()
		none.text = "No encyclopedia here yet (res://data/lore/encyclopedia.json)."
		none.add_theme_color_override("font_color", INK)
		v.add_child(none)
		return
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 8)
	v.add_child(bar)
	var search := LineEdit.new()
	search.placeholder_text = "Search the lore…"
	search.custom_minimum_size = Vector2(280.0, 0.0)
	bar.add_child(search)
	var cat := OptionButton.new()
	cat.focus_mode = Control.FOCUS_NONE
	cat.add_item("All")
	for c_v: Variant in KratorLore.categories():
		cat.add_item(str((c_v as Dictionary).get("title", "")))
	bar.add_child(cat)
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 14)
	split.custom_minimum_size = Vector2(0.0, 420.0)
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(split)
	var list := ItemList.new()
	list.custom_minimum_size = Vector2(300.0, 400.0)
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(list)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 8)
	split.add_child(page)
	var pt := Label.new()
	pt.add_theme_font_size_override("font_size", 24)
	pt.add_theme_color_override("font_color", INK)
	page.add_child(pt)
	var pm := Label.new()
	pm.add_theme_font_size_override("font_size", 12)
	pm.add_theme_color_override("font_color", Color(INK.r, INK.g, INK.b, 0.6))
	page.add_child(pm)
	var px := Label.new()
	px.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	px.add_theme_font_size_override("font_size", 16)
	px.add_theme_color_override("font_color", INK)
	page.add_child(px)
	var see := HFlowContainer.new()
	see.add_theme_constant_override("h_separation", 6)
	page.add_child(see)
	_lore_ui = {"search": search, "cat": cat, "list": list, "title": pt, "meta": pm, "text": px, "see": see, "col": col, "shown": []}
	search.text_changed.connect(func(_t: String): _lore_filter())
	cat.item_selected.connect(func(_i: int): _lore_filter())
	list.item_selected.connect(func(i: int): _lore_show(str((_lore_ui["shown"] as Array)[i])))
	_lore_filter()


func _lore_filter() -> void:
	var list := _lore_ui["list"] as ItemList
	var q := (_lore_ui["search"] as LineEdit).text.strip_edges().to_lower()
	var ci := (_lore_ui["cat"] as OptionButton).selected
	var cats := KratorLore.categories()
	var want_cat := str((cats[ci - 1] as Dictionary).get("id", "")) if ci > 0 and ci - 1 < cats.size() else ""
	list.clear()
	var shown: Array = []
	for e_v: Variant in KratorLore.entries():
		var e: Dictionary = e_v
		if want_cat != "" and str(e.get("category", "")) != want_cat:
			continue
		if q != "" and not (str(e.get("title", "")).to_lower().contains(q) or str(e.get("text", "")).to_lower().contains(q) or " ".join(PackedStringArray(e.get("aliases", []) as Array)).to_lower().contains(q)):
			continue
		list.add_item(str(e.get("title", "")))
		shown.append(str(e.get("id", "")))
	_lore_ui["shown"] = shown
	if not shown.is_empty():
		list.select(0)
		_lore_show(str(shown[0]))


func _lore_show(id: String) -> void:
	var e := KratorLore.entry(id)
	if e.is_empty():
		return
	(_lore_ui["title"] as Label).text = str(e.get("title", ""))
	var cat_title := str(e.get("category", ""))
	for c_v: Variant in KratorLore.categories():
		if str((c_v as Dictionary).get("id", "")) == cat_title:
			cat_title = str((c_v as Dictionary).get("title", ""))
	(_lore_ui["meta"] as Label).text = "%s  ·  %s" % [cat_title, str(e.get("source", ""))]
	(_lore_ui["text"] as Label).text = str(e.get("text", ""))
	var see := _lore_ui["see"] as HFlowContainer
	for c in see.get_children():
		c.queue_free()
	for s_v: Variant in (e.get("see", []) as Array):
		var se := KratorLore.entry(str(s_v))
		if se.is_empty():
			continue
		var b := Button.new()
		b.text = str(se.get("title", ""))
		b.tooltip_text = KratorLore.tip(str(s_v))
		b.add_theme_font_size_override("font_size", 13)
		_button_style(b, _lore_ui["col"] as Color, true)
		var sid := str(s_v)
		b.pressed.connect(func():
			(_lore_ui["search"] as LineEdit).text = ""
			(_lore_ui["cat"] as OptionButton).select(0)
			_lore_filter()
			var at := (_lore_ui["shown"] as Array).find(sid)
			if at >= 0:
				(_lore_ui["list"] as ItemList).select(at)
				(_lore_ui["list"] as ItemList).ensure_current_is_visible()
			_lore_show(sid))
		see.add_child(b)
