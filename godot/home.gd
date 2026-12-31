extends Control
## THE HOME SCREEN (the owner, 2026-11-30).
##   - across the top, the CHARACTER STRIP: the saved characters and recruitable PCs as cards, each with its portrait,
##     scrolling without end either way (the wheel, or the arrows at its ends); a click picks who you play
##   - under it a thin MENU BAR: Characters (the full character screen), the Gallery, options, exit
##   - the rest of the window is FOUR AREAS of different colours, one a quadrant: Characters + Combat, Biomes + World,
##     Kits, Fauna + Objects, and Lore. Each shows its main things as small buttons, and scrolls inside when they do not
##     fit; a click on the area (or 1-4) MAXIMIZES it to the full list, Esc or Back restores the four
## What each holds is data: res://data/home/home.json, on KratorGalleryNav's entries. The lore's paragraphs
## (krator/lore.gd) are the tooltips of the places and peoples named here.
##   godot --path godot res://home.tscn -- [--open=characters|world|kits|lore|character] [--shot=<png>]
const KratorLore := preload("res://krator/lore.gd")
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KGame := preload("res://krator/kgame.gd")
const CFG_PATH := "res://data/home/home.json"
const THUMB_DIR := "res://data/home/thumbs"
const BG := Color(0.071, 0.063, 0.051)
const INK := Color(0.96, 0.93, 0.86)
const GAP := 12.0
const STRIP_H := 92.0
const MENU_H := 34.0
const CARD_W := 176.0
const GROW_S := 0.22
const SKY_SHADER := preload("res://krator/home/home_sky.gdshader")
const TILE_SHADER := preload("res://krator/home/home_tile.gdshader")
const ModeSwitch := preload("res://krator/home/mode_switch.gd")
var mode_switch: HBoxContainer = null       # the Dev / Party switch on the world area's title row
const GOLD := Color(0.90, 0.79, 0.52)
const LORE_EVERY := 9.0                     # seconds a line of lore stays on the menu bar
const FOLD_OVER := 14                       # a group with more entries than this shows as one button on the home view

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
var sky_mat: ShaderMaterial                  # the night sky behind everything
var lore_btn: Button                         # a line of lore on the menu bar, that opens its entry
var _lore_at := -1
var _lore_t := 0.0
var _spaced: Dictionary = {}                 # letter spacing -> the font with it


## a pane of an area: the tile shader draws it whole (a panel's own style box would not give the shader its corners)
class Pane extends PanelContainer:
	func _init() -> void:
		resized.connect(queue_redraw)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color.WHITE)


var strip: Control                           # the character strip
var strip_inner: Control                     # the window the cards pass through, between the two arrows
var strip_cards: Array = []                  # its pool of cards (Button)
var strip_presets: Array = []
var strip_off := 0.0                         # pixels scrolled; any value, the cards wrap
var strip_to := 0.0
var menu: HBoxContainer
var hint_lbl: Label
var options_popup: PopupMenu
var load_popup: PopupMenu          # Load Game: the saved games, the newest first (krator/kgame.gd)
var _load_slots: Array = []
var _shot_path := ""
var _shot_frames := 0
var _lore_ui: Dictionary = {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(CFG_PATH)) if FileAccess.file_exists(CFG_PATH) else null
	cfg = parsed if parsed is Dictionary else {"quadrants": []}
	for e_v: Variant in KratorGalleryNav.discover_entries():
		by_id[str((e_v as Dictionary).get("id", ""))] = e_v
	# the sky of Krator behind everything: the Giant where the four areas meet, its moons, the Cluster, the Station
	var bg := ColorRect.new()
	bg.name = "Sky"
	bg.color = BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sky_mat = ShaderMaterial.new()
	sky_mat.shader = SKY_SHADER
	bg.material = sky_mat
	add_child(bg)
	_build_strip()
	_build_menu()
	_place_the_rest()
	for q_v: Variant in (cfg.get("quadrants", []) as Array):
		var q: Dictionary = q_v
		var qid := str(q.get("id", ""))
		order.append(qid)
		tiles[qid] = _make_tile(qid, str(q.get("title", qid)), str(q.get("blurb", "")), Color(str(q.get("color", "#555555"))), q)
	if tiles.has("world"):
		_world_note()
	tiles["character"] = _make_tile("character", "Your characters", "", Color(0.80, 0.63, 0.24), {})
	for qid2: String in order:
		_build_compact(qid2, tiles[qid2] as Dictionary)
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
	s.corner_detail = 1                      # corners cut, not rounded: the Ancients' plate
	s.anti_aliasing = true
	s.set_content_margin_all(pad)
	return s


## the default font with its letters set apart (titles, the wordmark)
func _font_spaced(px: int) -> Font:
	if not _spaced.has(px):
		var fv := FontVariation.new()
		fv.base_font = ThemeDB.fallback_font
		fv.spacing_glyph = px
		_spaced[px] = fv
	return _spaced[px]


func _make_tile(id: String, title: String, blurb: String, col: Color, q: Dictionary) -> Dictionary:
	var p := Pane.new()
	p.name = "Tile_" + id
	var pane_mat := ShaderMaterial.new()
	pane_mat.shader = TILE_SHADER
	pane_mat.set_shader_parameter("tint", col)
	pane_mat.set_shader_parameter("motif", order.find(id) if order.has(id) else 4)
	p.material = pane_mat
	var pad := StyleBoxEmpty.new()
	pad.set_content_margin_all(16)
	p.add_theme_stylebox_override("panel", pad)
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
	tl.add_theme_font_size_override("font_size", 25)
	tl.add_theme_font_override("font", _font_spaced(2))
	tl.add_theme_color_override("font_color", INK)
	tl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.45))
	tl.add_theme_constant_override("shadow_offset_y", 2)
	tl.clip_text = true
	tl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(tl)
	if id == "world":                             # dev or party mode, for every world opened from here
		mode_switch = ModeSwitch.new()
		mode_switch.connect("changed", func(_m: String) -> void: _world_note())
		head.add_child(mode_switch)
	var key := Label.new()
	key.text = ("%s   open  ▸" % str(q.get("key", ""))) if id != "character" else ""
	key.add_theme_font_size_override("font_size", 15)
	key.add_theme_color_override("font_color", Color(INK.r, INK.g, INK.b, 0.55))
	head.add_child(key)
	var bl := Label.new()
	bl.text = blurb
	bl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bl.custom_minimum_size = Vector2(100.0, 0.0)
	bl.add_theme_font_size_override("font_size", 13)
	bl.add_theme_color_override("font_color", Color(INK.r, INK.g, INK.b, 0.86))
	v.add_child(bl)
	var compact := ScrollContainer.new()          # the home view: its main things as small buttons, scrolling inside
	compact.size_flags_vertical = Control.SIZE_EXPAND_FILL
	compact.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	compact.mouse_filter = Control.MOUSE_FILTER_PASS
	v.add_child(compact)
	var holder := ScrollContainer.new()           # maximized: the full list
	holder.size_flags_vertical = Control.SIZE_EXPAND_FILL
	holder.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	holder.visible = false
	v.add_child(holder)
	var t := {"id": id, "panel": p, "color": col, "title": tl, "blurb": bl, "back": back, "holder": holder, "compact": compact, "built": false, "q": q, "key": key, "vbox": v}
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


## the world area's line under its title: what it holds, or in party mode which worlds have a party
func _world_note() -> void:
	var t: Dictionary = tiles["world"]
	var n: String = ModeSwitch.note(by_id.values())
	(t["blurb"] as Label).text = n if n != "" else str((t["q"] as Dictionary).get("blurb", ""))


func _paint() -> void:
	for id: String in tiles:
		var t: Dictionary = tiles[id]
		var p := t["panel"] as PanelContainer
		var is_max: bool = maxed == id
		var lit: bool = _hover == id and maxed == ""
		var m := p.material as ShaderMaterial
		var at := order.find(id)
		m.set_shader_parameter("size", p.size)
		m.set_shader_parameter("hover", 1.0 if lit else 0.0)
		m.set_shader_parameter("maxed", grow if is_max else 0.0)
		# its sign stands in an outer lower corner (the Giant shows through the inner ones); opened, lower right
		# (the lower left area is full of buttons down its left: its sign goes to the right)
		var home_at := Vector2(0.16 if at == 0 else 0.84, 0.60 if at != 2 else 0.66)
		m.set_shader_parameter("motif_at", home_at.lerp(Vector2(0.90, 0.72), grow) if is_max else home_at)
		p.mouse_default_cursor_shape = Control.CURSOR_ARROW if is_max else Control.CURSOR_POINTING_HAND


## where everything stands, and the area that is growing
func _layout() -> void:
	var w := size.x
	var h := size.y
	strip.position = Vector2(GAP, 8.0)
	strip.size = Vector2(w - GAP * 2.0, STRIP_H)
	menu.position = Vector2(GAP, 8.0 + STRIP_H + 4.0)
	menu.size = Vector2(w - GAP * 2.0, MENU_H)
	_layout_strip()
	var top := 8.0 + STRIP_H + 4.0 + MENU_H + 8.0
	var full := Rect2(GAP, top, w - GAP * 2.0, h - top - GAP)
	var tw := floorf((full.size.x - GAP) * 0.5)
	var th := floorf((full.size.y - GAP) * 0.5)
	var a := smoothstep(0.0, 1.0, grow)
	sky_mat.set_shader_parameter("size", size)
	sky_mat.set_shader_parameter("giant_at", Vector2(0.5, (full.position.y + th + GAP * 0.5) / maxf(1.0, h)))
	sky_mat.set_shader_parameter("giant_r", clampf(th * 0.62 / maxf(1.0, h), 0.12, 0.30))
	sky_mat.set_shader_parameter("dim", a)
	for i in range(order.size()):
		_place(order[i], Rect2(full.position.x + float(i % 2) * (tw + GAP), full.position.y + float(i / 2) * (th + GAP), tw, th), full, a)
	# the character screen grows out of its button on the menu bar
	_place("character", Rect2(menu.position, Vector2(150.0, MENU_H)), full, a)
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
		p.visible = a < 0.999 and id != "character"
		p.z_index = 0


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
	(t["compact"] as Control).visible = false
	(t["blurb"] as Control).visible = id != "character"
	(t["key"] as Control).visible = false
	if id == "character":
		_build_character(((t["holder"] as ScrollContainer).get_child(0) as VBoxContainer), t["color"] as Color)
	hint_lbl.text = "Esc  ·  back to the four areas"
	hint_lbl.visible = true
	lore_btn.visible = false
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
	(t["compact"] as Control).visible = true
	(t["blurb"] as Control).visible = true
	(t["key"] as Control).visible = true
	maxed = ""
	hint_lbl.visible = false
	lore_btn.visible = true
	_refresh_strip()
	_layout()


func _process(dt: float) -> void:
	if _grow_t < 1.0:
		_grow_t = minf(1.0, _grow_t + dt / GROW_S)
		grow = lerpf(_grow_from, _grow_to, _grow_t)
		if _grow_t >= 1.0 and _grow_to == 0.0 and maxed != "":
			grow = 0.0
			_restored()
	strip_off = lerpf(strip_off, strip_to, 1.0 - exp(-dt * 12.0))
	_lore_t += dt
	if _lore_t >= LORE_EVERY and maxed == "" and not lore_btn.is_hovered():
		_next_lore_line()
	# a line fades in, and out before the next
	lore_btn.modulate.a = clampf(minf(_lore_t / 0.6, (LORE_EVERY - _lore_t) / 0.6), 0.0, 1.0) if not lore_btn.is_hovered() else 1.0
	# every frame: a wrapping label has no height of its own until it has a width, and a panel laid out once took the
	# label's first, tall guess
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
	elif k.keycode == KEY_F11:
		_toggle_fullscreen()
	elif maxed == "" and k.keycode == KEY_LEFT:
		strip_to -= CARD_W
	elif maxed == "" and k.keycode == KEY_RIGHT:
		strip_to += CARD_W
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
				"hero":
					flow.add_child(_hero(e, col, str(labels.get(str(e.get("id", "")), ""))))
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


## NOTHING IS LEFT OUT (the owner, 2026-12-28: "any asset that's not already on the worlds or characters screens should show up
## there in some fashion by default"): a group marked "rest" becomes one group a Gallery register, of every entry no area shows
func _place_the_rest() -> void:
	var on := {}
	var quads: Array = cfg.get("quadrants", [])
	for q_v: Variant in quads:
		for g_v: Variant in ((q_v as Dictionary).get("groups", []) as Array):
			if (g_v as Dictionary).has("rest"):
				continue
			for it: Dictionary in _group_items(g_v):
				on[str((it["entry"] as Dictionary)["id"])] = true
				for ne: Dictionary in (it.get("near", []) as Array):
					on[str(ne["id"])] = true
	for q_v: Variant in quads:
		var groups: Array = (q_v as Dictionary).get("groups", [])
		for k in range(groups.size() - 1, -1, -1):
			var g: Dictionary = groups[k]
			if not g.has("rest"):
				continue
			groups.remove_at(k)
			var at := k
			for s: Dictionary in KratorGalleryNav.SECTIONS:
				var ids: Array = []
				for id: String in by_id:
					var e: Dictionary = by_id[id]
					if str(e.get("section", "")) == str(s["key"]) and not on.has(id) and not (g.get("skip", []) as Array).has(id) \
							and not (g.get("skip_names", []) as Array).any(func(n: String) -> bool: return str(e.get("name", "")).containsn(n)):
						ids.append(id)
				if not ids.is_empty():
					groups.insert(at, {"title": "%s: %s" % [str(g["title"]), str(s["title"])], "kind": "card" if ids.size() <= 60 else "link", "entries": ids, "fold": true})
					at += 1


## a group's entries: [{entry, near: [entry, ...]}], those the Gallery knows
func _group_items(g: Dictionary) -> Array:
	var out: Array = []
	if g.has("prefix"):                          # every entry of one family ("arcology:")
		for pid: String in by_id:
			if pid.begins_with(str(g["prefix"])) and not (g.get("skip", []) as Array).has(pid):
				out.append({"entry": by_id[pid]})
		return out
	if g.has("section"):
		var skip: Array = g.get("skip", []) as Array
		for id: String in by_id:
			var e: Dictionary = by_id[id]
			if str(e.get("section", "")) == str(g["section"]) and not skip.has(id):
				out.append({"entry": e})
		return out
	for it_v: Variant in (g.get("entries", []) as Array):
		var id2 := str((it_v as Dictionary).get("id", "")) if it_v is Dictionary else str(it_v)
		var rec_ts := int((it_v as Dictionary).get("ts", 0)) if it_v is Dictionary else 0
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
		out.append({"entry": e2, "near": near, "ts": rec_ts})
	var rmode := str(g.get("recent_mode", ""))
	if rmode in ["added", "updated"]:
		var baseline_mt := _checkout_baseline_mtime()
		if rmode == "added":
			var seen_ids := {}
			for it_a: Dictionary in out:
				var ea: Dictionary = it_a["entry"]
				seen_ids[str(ea.get("id", ""))] = true
				if int(it_a.get("ts", 0)) <= 0:
					it_a["ts"] = _live_scene_mtime(ea, baseline_mt, true)
			if baseline_mt > 0:
				for bid: String in by_id:
					if bid.begins_with("scene:") and not seen_ids.has(bid):
						var be: Dictionary = by_id[bid]
						var sp_b := str(be.get("scene", ""))
						if str(be.get("section", "")) in ["world", "openworld"] and sp_b != "" and FileAccess.file_exists(sp_b):
							var mt_b := int(FileAccess.get_modified_time(sp_b))
							if mt_b > baseline_mt + 120:
								out.append({"entry": be, "near": [], "ts": mt_b})
		else:
			for it_u: Dictionary in out:
				var eu: Dictionary = it_u["entry"]
				var live_u := _live_scene_mtime(eu, baseline_mt, false)
				it_u["ts"] = maxi(int(it_u.get("ts", 0)), live_u)
		# Sort strictly most-recent-first (monotonically non-increasing timestamp; preserve config tie-order)
		var indexed: Array = []
		for idx_s in range(out.size()):
			indexed.append([int((out[idx_s] as Dictionary).get("ts", 0)), idx_s, out[idx_s]])
		indexed.sort_custom(func(a: Array, b: Array) -> bool:
			return int(a[0]) > int(b[0]) if int(a[0]) != int(b[0]) else int(a[1]) < int(b[1]))
		out = indexed.map(func(x: Array) -> Dictionary: return x[2] as Dictionary)
	return out


func _checkout_baseline_mtime() -> int:
	var vals: Array[int] = []
	for bid: String in by_id:
		var sp := str((by_id[bid] as Dictionary).get("scene", ""))
		if sp != "" and FileAccess.file_exists(sp):
			vals.append(int(FileAccess.get_modified_time(sp)))
	if vals.is_empty():
		return 0
	vals.sort()
	return int(vals[vals.size() / 2])


func _live_scene_mtime(e: Dictionary, baseline_mt: int, raw_fallback: bool) -> int:
	var sp := str(e.get("scene", ""))
	if sp == "":
		return 0
	var best := 0
	for cand: String in [sp, sp.trim_suffix(".tscn") + ".gd"]:
		if FileAccess.file_exists(cand):
			best = maxi(best, int(FileAccess.get_modified_time(cand)))
	if raw_fallback:
		return best
	return best if (baseline_mt > 0 and best > baseline_mt + 120) else 0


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
	var has_pic := FileAccess.file_exists(thumb_path(str(e.get("id", ""))))
	b.custom_minimum_size = Vector2(width, 92.0 if has_pic else 78.0)
	b.tooltip_text = _tip(e)
	_button_style(b, col, ready)
	b.pressed.connect(func(): open_entry(e))
	if has_pic:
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
		n1.text = label if label != "" else short_name(e)
		n1.add_theme_font_size_override("font_size", 16)
		n1.add_theme_color_override("font_color", INK if ready else Color(INK.r, INK.g, INK.b, 0.5))
		n1.clip_text = true
		names.add_child(n1)
		var n2 := Label.new()
		n2.text = (sub_name(e) if label == "" else short_name(e)) + ("" if ready else "   (needs data)")
		n2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		n2.max_lines_visible = 2
		n2.add_theme_font_size_override("font_size", 12)
		n2.add_theme_color_override("font_color", Color(INK.r, INK.g, INK.b, 0.8))
		names.add_child(n2)
	else:
		b.text = "%s\n%s" % [label if label != "" else short_name(e), (sub_name(e) if label == "" else short_name(e)) + ("" if ready else "   (needs data)")]
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.clip_text = true
		b.add_theme_font_size_override("font_size", 15)
	return b


func _hero(e: Dictionary, col: Color, label: String = "") -> Control:
	var ready := bool(e.get("ready", false))
	var b := Button.new()
	b.name = "Hero_" + str(e.get("id", "")).replace(":", "_")
	b.custom_minimum_size = Vector2(620.0, 110.0)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.tooltip_text = _tip(e)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", _sb(col.darkened(0.18 if ready else 0.50), GOLD, 10, 12))
	b.add_theme_stylebox_override("hover", _sb(col.darkened(0.04), Color(1.0, 0.90, 0.58), 10, 12))
	b.add_theme_stylebox_override("pressed", _sb(col.darkened(0.32), GOLD, 10, 12))
	b.pressed.connect(func(): open_entry(e))
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 12.0
	row.offset_top = 10.0
	row.offset_right = -14.0
	row.offset_bottom = -10.0
	row.add_theme_constant_override("separation", 14)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	var pic := _thumb(e, GOLD.darkened(0.25))
	pic.custom_minimum_size = Vector2(148.0, 86.0)
	row.add_child(pic)
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.add_theme_constant_override("separation", 3)
	names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(names)
	var n1 := Label.new()
	n1.text = (label if label != "" else short_name(e)).to_upper()
	n1.add_theme_font_size_override("font_size", 20)
	n1.add_theme_font_override("font", _font_spaced(2))
	n1.add_theme_color_override("font_color", Color(1.0, 0.93, 0.68) if ready else Color(INK.r, INK.g, INK.b, 0.5))
	n1.clip_text = true
	names.add_child(n1)
	var n2 := Label.new()
	n2.text = "Live Post-Apocalyptic Fight Arena · 8 Fight Cards, Beasts & Gladiators, Over-the-Shoulder Combat (J)" + ("" if ready else "   (needs data)")
	n2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	n2.max_lines_visible = 2
	n2.add_theme_font_size_override("font_size", 13)
	n2.add_theme_color_override("font_color", INK)
	names.add_child(n2)
	var cta := Label.new()
	cta.text = "ENTER ARENA  ▸"
	cta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	cta.add_theme_font_size_override("font_size", 15)
	cta.add_theme_font_override("font", _font_spaced(1))
	cta.add_theme_color_override("font_color", GOLD)
	cta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(cta)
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


static var _thumb_cache: Dictionary = {}


static func thumb_path(id: String) -> String:
	return "%s/%s.jpg" % [THUMB_DIR, id.replace(":", "_")]


## the settlement's small picture (data/home/thumbs/<id>.jpg), or a tile of the area's colour with its initial
func _thumb(e: Dictionary, col: Color) -> Control:
	var path := thumb_path(str(e.get("id", "")))
	var cached_tex: Texture2D = _thumb_cache.get(path) as Texture2D
	if cached_tex == null and FileAccess.file_exists(path):
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img != null and not img.is_empty():
			cached_tex = ImageTexture.create_from_image(img)
			_thumb_cache[path] = cached_tex
	if cached_tex != null:
		var tr := TextureRect.new()
		tr.texture = cached_tex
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

func _build_character(v: VBoxContainer, col: Color) -> void:
	for c in v.get_children():
		c.queue_free()
	var store := PlayerAvatar.load_store()
	var sel := str(store.get("selected_id", ""))
	v.add_child(_group_title("Do"))
	var acts := HFlowContainer.new()
	acts.add_theme_constant_override("h_separation", 10)
	acts.add_theme_constant_override("v_separation", 8)
	v.add_child(acts)
	for spec: Array in [["⚔  Enter the Thunderdome", "thunderdome"], ["Open the Character Creator", "creator"], ["Spar as the picked character", "spar"], ["Characters + Combat labs", "labs"]]:
		var ab := Button.new()
		ab.text = str(spec[0])
		ab.custom_minimum_size = Vector2(300.0, 54.0)
		ab.add_theme_font_size_override("font_size", 15)
		var what := str(spec[1])
		_button_style(ab, GOLD.darkened(0.12) if what == "thunderdome" else col, true)
		if what == "thunderdome":
			ab.add_theme_stylebox_override("normal", _sb(Color(0.42, 0.16, 0.11, 0.96), GOLD, 8, 10))
			ab.add_theme_stylebox_override("hover", _sb(Color(0.54, 0.21, 0.14, 0.98), Color(1.0, 0.92, 0.60), 8, 10))
			ab.add_theme_color_override("font_color", Color(1.0, 0.93, 0.68))
		ab.pressed.connect(func(): _character_action(what))
		acts.add_child(ab)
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
		b.custom_minimum_size = Vector2(330.0, 78.0)
		b.clip_contents = true
		b.tooltip_text = KratorLore.tip_for_name(str(meta.get("label", "")).get_slice("(", 0).strip_edges())
		_button_style(b, col if pid == sel else col.darkened(0.25), true)
		# the portrait at one size whatever its picture's (a button's own icon keeps the picture's size)
		var row := HBoxContainer.new()
		row.set_anchors_preset(Control.PRESET_FULL_RECT)
		row.offset_left = 7.0
		row.offset_top = 6.0
		row.offset_right = -7.0
		row.offset_bottom = -6.0
		row.add_theme_constant_override("separation", 10)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.add_child(row)
		var tr := TextureRect.new()
		tr.custom_minimum_size = Vector2(62.0, 0.0)
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.texture = PlayerAvatar.get_preset_thumbnail_texture(p)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(tr)
		var nl := Label.new()
		nl.text = "%s%s\n%s" % ["●  " if pid == sel else "", str(p.get("name", "Wayfarer")), str(p.get("subtitle", "")) if str(p.get("subtitle", "")) != "" else str(meta.get("label", ""))]
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.clip_text = true
		nl.add_theme_font_size_override("font_size", 15)
		nl.add_theme_color_override("font_color", INK)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(nl)
		b.pressed.connect(func():
			PlayerAvatar.set_active_preset_id(pid)
			_refresh_strip()
			_build_character(v, col))
		flow.add_child(b)


func _character_action(what: String) -> void:
	match what:
		"thunderdome":
			var td := _entry("native:thunderdome-arena")
			open_entry(td if not td.is_empty() else {"id": "native:thunderdome-arena", "name": "The Thunderdome", "scene": "res://thunderdome_arena.tscn", "args": ["--ready-bout"]})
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
			(keep["compact"] as Control).visible = true
			maxed = ""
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


# ---------------------------------------------------------------------------
# the character strip: the saved characters as cards, wrapping without end; and the menu bar under it
# ---------------------------------------------------------------------------

func _build_strip() -> void:
	strip = Control.new()
	strip.name = "CharacterStrip"
	strip.clip_contents = true
	strip.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(strip)
	var bg := Panel.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.add_theme_stylebox_override("panel", _sb(Color(0.04, 0.036, 0.045, 0.62), Color(0.58, 0.46, 0.26, 0.9), 12, 0))
	strip.add_child(bg)
	strip_inner = Control.new()
	strip_inner.name = "Cards"
	strip_inner.clip_contents = true
	strip_inner.mouse_filter = Control.MOUSE_FILTER_PASS
	strip.add_child(strip_inner)
	strip.gui_input.connect(func(ev: InputEvent):
		var mb := ev as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_LEFT]:
			strip_to -= CARD_W
		elif mb != null and mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_RIGHT]:
			strip_to += CARD_W)
	for side in 2:
		var ab := Button.new()
		ab.name = "StripArrow%d" % side
		ab.text = "‹" if side == 0 else "›"
		ab.tooltip_text = "More characters (the strip goes round)"
		ab.focus_mode = Control.FOCUS_NONE
		ab.z_index = 3
		ab.add_theme_font_size_override("font_size", 26)
		ab.add_theme_stylebox_override("normal", _sb(Color(0.07, 0.06, 0.05, 0.92), Color(0.44, 0.31, 0.21), 8, 4))
		ab.pressed.connect(func(): strip_to += -CARD_W * 2.0 if side == 0 else CARD_W * 2.0)
		strip.add_child(ab)
	_refresh_strip()


func _refresh_strip() -> void:
	strip_presets = (PlayerAvatar.load_store().get("presets", []) as Array).duplicate()
	for c_v: Variant in strip_cards:
		(c_v as Button).set_meta("shown", -1)


func _strip_card() -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_NONE
	b.clip_contents = true
	b.mouse_filter = Control.MOUSE_FILTER_PASS        # the wheel goes on to the strip
	b.set_meta("shown", -1)
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 6.0
	row.offset_top = 5.0
	row.offset_right = -6.0
	row.offset_bottom = -5.0
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(row)
	var tr := TextureRect.new()
	tr.name = "Portrait"
	tr.custom_minimum_size = Vector2(58.0, 0.0)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(tr)
	var names := VBoxContainer.new()
	names.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	names.alignment = BoxContainer.ALIGNMENT_CENTER
	names.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(names)
	var n1 := Label.new()
	n1.name = "Name"
	n1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	n1.max_lines_visible = 2
	n1.custom_minimum_size = Vector2(90.0, 0.0)
	n1.add_theme_font_size_override("font_size", 14)
	n1.add_theme_color_override("font_color", INK)
	names.add_child(n1)
	var n2 := Label.new()
	n2.name = "Sub"
	n2.clip_text = true
	n2.add_theme_font_size_override("font_size", 11)
	n2.add_theme_color_override("font_color", Color(INK.r, INK.g, INK.b, 0.65))
	names.add_child(n2)
	b.pressed.connect(func():
		var at := int(b.get_meta("shown"))
		if at >= 0 and at < strip_presets.size():
			PlayerAvatar.set_active_preset_id(str((strip_presets[at] as Dictionary).get("id", "")))
			_refresh_strip())
	strip_inner.add_child(b)
	return b


## the cards across the strip: as many as its width holds, each showing the character its place in the endless row falls on
func _layout_strip() -> void:
	var n := strip_presets.size()
	strip_inner.position = Vector2(38.0, 0.0)
	strip_inner.size = Vector2(maxf(0.0, strip.size.x - 76.0), strip.size.y)
	var w := strip_inner.size.x
	for side in 2:
		var ab := strip.get_node_or_null("StripArrow%d" % side) as Button
		if ab != null:
			ab.position = Vector2(4.0 if side == 0 else strip.size.x - 34.0, 8.0)
			ab.size = Vector2(30.0, STRIP_H - 16.0)
			ab.visible = n > 0 and maxed == ""
	var need := (int(ceil(w / CARD_W)) + 2) if n > 0 else 0
	while strip_cards.size() < need:
		strip_cards.append(_strip_card())
	var first := int(floor(strip_off / CARD_W))
	var frac := strip_off - float(first) * CARD_W
	var active := str(PlayerAvatar.load_store().get("selected_id", "")) if n > 0 else ""
	for i in range(strip_cards.size()):
		var b := strip_cards[i] as Button
		b.visible = i < need
		if i >= need:
			continue
		b.position = Vector2(float(i) * CARD_W - frac + 3.0, 5.0)
		b.size = Vector2(CARD_W - 6.0, STRIP_H - 10.0)
		var at := posmod(first + i, n)
		if int(b.get_meta("shown")) == at:
			continue
		b.set_meta("shown", at)
		var p: Dictionary = strip_presets[at]
		var is_act := str(p.get("id", "")) == active
		(b.find_child("Portrait", true, false) as TextureRect).texture = PlayerAvatar.get_preset_thumbnail_texture(p)
		(b.find_child("Name", true, false) as Label).text = ("●  " if is_act else "") + str(p.get("name", "Wayfarer"))
		var meta := PlayerAvatar.get_culture_meta(str(p.get("culture", "")))
		var sub := str(p.get("subtitle", "")) if str(p.get("subtitle", "")) != "" else str(meta.get("label", "")).get_slice("(", 0).strip_edges()
		(b.find_child("Sub", true, false) as Label).text = sub
		b.tooltip_text = "%s\n%s\n%s" % [str(p.get("name", "")), sub, "The character you play now" if is_act else "Click to play as this character"]
		var gold := Color(0.80, 0.63, 0.24)
		_button_style(b, gold if is_act else Color(0.30, 0.25, 0.18), true)


func _build_menu() -> void:
	menu = HBoxContainer.new()
	menu.name = "MenuBar"
	menu.add_theme_constant_override("separation", 8)
	add_child(menu)
	var title := Label.new()
	title.name = "Wordmark"
	title.text = "KRATOR"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_font_override("font", _font_spaced(7))
	title.add_theme_color_override("font_color", GOLD)
	title.add_theme_color_override("font_shadow_color", Color(0.9, 0.55, 0.15, 0.35))
	title.add_theme_constant_override("shadow_offset_y", 0)
	title.add_theme_constant_override("shadow_outline_size", 6)
	menu.add_child(title)
	var under := Label.new()
	under.text = "MOON OF THE GIANT"
	under.add_theme_font_size_override("font_size", 10)
	under.add_theme_font_override("font", _font_spaced(3))
	under.add_theme_color_override("font_color", Color(0.56, 0.66, 0.86, 0.9))
	under.tooltip_text = KratorLore.tip("Krator")
	under.mouse_filter = Control.MOUSE_FILTER_STOP
	menu.add_child(under)
	menu.add_child(_menu_button("New Game", "Make a character and pick an origin: where you start and what you start with", new_game))
	var lb := _menu_button("Load Game", "Carry on a saved game", func(): pass)
	lb.name = "LoadGame"
	menu.add_child(lb)
	load_popup = PopupMenu.new()
	load_popup.id_pressed.connect(func(id: int):
		if id >= 0 and id < _load_slots.size():
			load_game(str(_load_slots[id])))
	add_child(load_popup)
	lb.pressed.connect(func():
		fill_load_menu()
		load_popup.position = Vector2i(lb.global_position + Vector2(0.0, lb.size.y))
		load_popup.popup())
	menu.add_child(_menu_button("Characters", "The full character screen: every saved character, the Creator, sparring (C)", func(): maximize("character")))
	# the middle of the bar: a line of the lore, a new one every few seconds; a click opens its entry. (Opened on an
	# area, it says how to get back instead.)
	lore_btn = Button.new()
	lore_btn.name = "LoreLine"
	lore_btn.flat = true
	lore_btn.focus_mode = Control.FOCUS_NONE
	lore_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lore_btn.clip_text = true
	lore_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	lore_btn.add_theme_font_size_override("font_size", 12)
	lore_btn.add_theme_color_override("font_color", Color(0.74, 0.69, 0.58))
	lore_btn.add_theme_color_override("font_hover_color", GOLD)
	lore_btn.pressed.connect(_open_lore_line)
	menu.add_child(lore_btn)
	hint_lbl = Label.new()
	hint_lbl.visible = false
	hint_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_lbl.clip_text = true
	hint_lbl.add_theme_font_size_override("font_size", 12)
	hint_lbl.add_theme_color_override("font_color", Color(0.80, 0.72, 0.52))
	menu.add_child(hint_lbl)
	_next_lore_line()
	menu.add_child(_menu_button("Gallery", "Everything in one searchable list (G)", _open_gallery))
	var ob := _menu_button("Options", "Display options", func(): pass)
	menu.add_child(ob)
	options_popup = PopupMenu.new()
	options_popup.add_check_item("Fullscreen  (F11)", 1)
	options_popup.add_item("Open the save folder", 2)
	options_popup.id_pressed.connect(func(id: int):
		if id == 1:
			_toggle_fullscreen()
		elif id == 2:
			OS.shell_open(ProjectSettings.globalize_path("user://")))
	add_child(options_popup)
	ob.pressed.connect(func():
		options_popup.set_item_checked(0, DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN)
		options_popup.position = Vector2i(ob.global_position + Vector2(0.0, ob.size.y))
		options_popup.popup())
	menu.add_child(_menu_button("Exit", "Quit to the desktop", func(): get_tree().quit(0)))


## New Game: the character creator with its Pick Origin panel (character_creator.gd, krator/origin_picker.gd)
func new_game() -> void:
	KGame.creating = true
	open_entry({"id": "lab:character_creator", "name": "New Game", "scene": "res://character_creator.tscn"})


## the saved games into the Load Game menu (-> how many)
func fill_load_menu() -> int:
	load_popup.clear()
	_load_slots.clear()
	for s: Dictionary in KGame.list_saves():
		load_popup.add_item(str(s["label"]), _load_slots.size())
		_load_slots.append(str(s["slot"]))
	if _load_slots.is_empty():
		load_popup.add_item("No saved games yet: start a New Game", -1)
		load_popup.set_item_disabled(0, true)
	return _load_slots.size()


func load_game(slot: String) -> bool:
	var rec := KGame.read(slot)
	if rec.is_empty():
		return false
	KGame.begin(get_tree(), rec)
	KratorGalleryNav.home_hub = maxed
	return true


func _menu_button(txt: String, tip: String, on_press: Callable) -> Button:
	var b := Button.new()
	b.name = "Menu_" + txt
	b.text = txt
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_font_override("font", _font_spaced(1))
	b.add_theme_stylebox_override("normal", _sb(Color(0.05, 0.045, 0.05, 0.72), Color(0.50, 0.40, 0.24, 0.9), 7, 5))
	b.add_theme_stylebox_override("hover", _sb(Color(0.16, 0.12, 0.07, 0.9), GOLD, 7, 5))
	b.add_theme_stylebox_override("pressed", _sb(Color(0.03, 0.03, 0.03, 0.9), GOLD, 7, 5))
	b.add_theme_color_override("font_color", Color(0.92, 0.86, 0.72))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.94, 0.76))
	for sbn: String in ["normal", "hover", "pressed"]:
		var sbx := b.get_theme_stylebox(sbn) as StyleBoxFlat
		sbx.content_margin_left = 12.0
		sbx.content_margin_right = 12.0
		sbx.set_border_width_all(1)
	b.pressed.connect(on_press)
	return b


## the next line of lore for the menu bar: an entry's title and its first sentence
func _next_lore_line() -> void:
	var es := KratorLore.entries()
	if es.is_empty():
		lore_btn.text = "Click an area to open its full list  ·  1-4  ·  C characters  ·  G Gallery"
		return
	# a walk through the entries that visits every one before any twice (a step coprime with their number)
	var stride := 37
	while es.size() % stride == 0:
		stride += 2
	_lore_at = posmod((_lore_at if _lore_at >= 0 else int(Time.get_unix_time_from_system()) % es.size()) + stride, es.size())
	var e: Dictionary = es[_lore_at]
	var txt := str(e.get("text", ""))
	var cut := txt.find(". ")
	var first := (txt.substr(0, cut + 1) if cut > 0 else txt)
	if first.length() > 150:
		first = first.substr(0, 147).strip_edges() + "…"
	lore_btn.text = "✦  %s  ·  %s" % [str(e.get("title", "")).to_upper(), first]
	lore_btn.tooltip_text = KratorLore.tip(str(e.get("title", ""))) + "\n\nClick to open the encyclopedia here"
	lore_btn.set_meta("entry", str(e.get("id", "")))
	_lore_t = 0.0


func _open_lore_line() -> void:
	var id := str(lore_btn.get_meta("entry", ""))
	if not tiles.has("lore"):
		return
	maximize("lore")
	if id != "" and not _lore_ui.is_empty():
		_lore_show(id)


func _toggle_fullscreen() -> void:
	var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN)


# ---------------------------------------------------------------------------
# an area's home view: its main things as small buttons (a long or folded group as one button that opens the full list)
# ---------------------------------------------------------------------------

func _build_compact(id: String, t: Dictionary) -> void:
	var sc := t["compact"] as ScrollContainer
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 6)
	box.mouse_filter = Control.MOUSE_FILTER_PASS
	sc.add_child(box)
	var flow: HFlowContainer = null
	var ensure_flow := func(new_row: bool) -> HFlowContainer:
		if flow == null or new_row:
			var nf := HFlowContainer.new()
			nf.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			nf.add_theme_constant_override("h_separation", 6)
			nf.add_theme_constant_override("v_separation", 6)
			nf.mouse_filter = Control.MOUSE_FILTER_PASS
			box.add_child(nf)
			return nf
		return flow
	var col: Color = t["color"]
	var q: Dictionary = t["q"]
	for l_v: Variant in (q.get("links", []) as Array):
		flow = ensure_flow.call(false)
		var l: Dictionary = l_v
		var abs_path := ProjectSettings.globalize_path("res://").path_join(str(l.get("file", ""))).simplify_path()
		var there := FileAccess.file_exists(abs_path)
		var lb := _small(str(l.get("title", "")), col, there)
		lb.tooltip_text = (str(l.get("note", "")) + "\nOpens in your browser") if there else ("Not built here. Run in the repo root:\n" + str(l.get("build", "")))
		lb.pressed.connect(func():
			if there:
				OS.shell_open(abs_path))
		flow.add_child(lb)
	if q.has("encyclopedia"):
		flow = ensure_flow.call(false)
		var eb := _small("Encyclopedia  (%d)  ▸" % KratorLore.entries().size(), col, true)
		eb.tooltip_text = "Short entries on the world, its peoples and places"
		eb.pressed.connect(func(): maximize(id))
		flow.add_child(eb)
	for g_v: Variant in (q.get("groups", []) as Array):
		var g: Dictionary = g_v
		var items := _group_items(g)
		if items.is_empty():
			continue
		var kind := str(g.get("kind", "card"))
		var labels: Dictionary = g.get("labels", {}) as Dictionary
		if kind == "hero":
			for it_h: Variant in items:
				var eh: Dictionary = (it_h as Dictionary)["entry"]
				var hready := bool(eh.get("ready", false))
				var hb := Button.new()
				hb.name = "CompactHero_" + str(eh.get("id", "")).replace(":", "_")
				hb.text = str(labels.get(str(eh.get("id", "")), short_name(eh))) + "   ·   Enter Arena  ▸"
				hb.custom_minimum_size = Vector2(0.0, 44.0)
				hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				hb.add_theme_font_size_override("font_size", 16)
				hb.focus_mode = Control.FOCUS_NONE
				hb.tooltip_text = _tip(eh)
				hb.add_theme_stylebox_override("normal", _sb(col.darkened(0.16 if hready else 0.50), GOLD, 8, 10))
				hb.add_theme_stylebox_override("hover", _sb(col.darkened(0.02), Color(1.0, 0.92, 0.60), 8, 10))
				hb.add_theme_stylebox_override("pressed", _sb(col.darkened(0.32), GOLD, 8, 10))
				hb.add_theme_color_override("font_color", Color(1.0, 0.94, 0.70) if hready else Color(INK.r, INK.g, INK.b, 0.5))
				hb.pressed.connect(func(): open_entry(eh))
				box.add_child(hb)
			flow = null
			continue
		if bool(g.get("compact_header", false)):
			var hl := Label.new()
			hl.text = str(g.get("title", "")).to_upper()
			hl.add_theme_font_size_override("font_size", 11)
			hl.add_theme_font_override("font", _font_spaced(1))
			hl.add_theme_color_override("font_color", GOLD)
			box.add_child(hl)
			flow = ensure_flow.call(true)
		else:
			flow = ensure_flow.call(false)
		if bool(g.get("fold", false)) or (not g.has("recent_mode") and items.size() > FOLD_OVER):
			var fb := _small("%s  (%d)  ▸" % [str(g.get("title", "")), items.size()], col, true)
			fb.tooltip_text = "Open the full list"
			fb.pressed.connect(func(): maximize(id))
			flow.add_child(fb)
			continue
		var cap := mini(items.size(), 6) if g.has("recent_mode") else items.size()
		for idx_c in range(cap):
			var e: Dictionary = (items[idx_c] as Dictionary)["entry"]
			var txt := str(labels.get(str(e.get("id", "")), short_name(e)))
			var b := _small(txt, col, bool(e.get("ready", false)))
			b.tooltip_text = _tip(e)
			b.pressed.connect(func(): open_entry(e))
			flow.add_child(b)
		if g.has("recent_mode") and items.size() > cap:
			var mb := _small("+%d more  ▸" % (items.size() - cap), col, true)
			mb.tooltip_text = "Open %s (%d worlds)" % [str(g.get("title", "")), items.size()]
			mb.pressed.connect(func(): maximize(id))
			flow.add_child(mb)


func _small(txt: String, col: Color, ready: bool) -> Button:
	var b := Button.new()
	b.text = txt
	b.add_theme_font_size_override("font_size", 15)
	b.custom_minimum_size = Vector2(0.0, 38.0)
	_button_style(b, col, ready)
	b.add_theme_stylebox_override("normal", _sb(col.darkened(0.34 if ready else 0.55), col.lightened(0.22), 8, 9))
	return b
