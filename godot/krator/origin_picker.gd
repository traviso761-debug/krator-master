extends Control
## The character creator's Pick Origin panel, for a New Game (krator/kgame.gd, krator/korigins.gd): the origins listed,
## the one picked described (its text, where it starts, what it wears and carries, its stats), and Choose; then a strip
## along the bottom says which origin it is, with Change Origin (O) and Begin. The look is made in the creator meanwhile.
##   setup(gender)                 built, the picker open on the first origin
##   origin_chosen(id)             an origin chosen (the creator dresses the figure in its clothes)
##   begin_pressed                 Begin: the game made and its place opened (the creator does it)

signal origin_chosen(id: String)
signal begin_pressed

const KOrigins := preload("res://krator/korigins.gd")
const PANEL_BG := Color(0.088, 0.076, 0.056, 1.0)
const BORDER := Color(0.46, 0.33, 0.21, 0.90)
const BRASS := Color(0.92, 0.80, 0.50)
const INK := Color(0.95, 0.91, 0.83)
const MUTED := Color(0.72, 0.65, 0.52)
const STAT_LABEL := {"martial_arts": "Martial arts", "melee_atk": "Melee attack", "melee_def": "Melee defence", "dodge": "Dodge",
	"toughness": "Toughness", "strength": "Strength", "dexterity": "Dexterity", "athletics": "Athletics", "stealth": "Stealth", "leadership": "Leadership"}

var origins: Array = []
var shown := ""          # the origin shown in the picker
var chosen := ""         # the origin chosen ("" until Choose)
var gender := "male"
var modal: PanelContainer = null
var backdrop: ColorRect = null      # the creator dimmed behind the picker (and its clicks stopped)
var strip: PanelContainer = null
var _list: VBoxContainer = null
var _name: Label = null
var _tag: Label = null
var _text: Label = null
var _where: Label = null
var _gear: Label = null
var _stats: Label = null
var _strip_lbl: Label = null
var _close_btn: Button = null
var _list_btns: Dictionary = {}


static func _sb(bg: Color, border: Color, px := 14, py := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(6)
	s.content_margin_left = px
	s.content_margin_right = px
	s.content_margin_top = py
	s.content_margin_bottom = py
	return s


func _lbl(txt: String, size: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = txt
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _btn(txt: String, tip: String, accent := false) -> Button:
	var b := Button.new()
	b.text = txt
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 15)
	b.custom_minimum_size = Vector2(0.0, 38.0)
	var bg := Color(0.30, 0.20, 0.08, 0.98) if accent else Color(0.15, 0.12, 0.08, 0.96)
	b.add_theme_stylebox_override("normal", _sb(bg, BORDER if not accent else Color(0.86, 0.66, 0.28), 14, 6))
	b.add_theme_stylebox_override("hover", _sb(bg.lightened(0.12), Color(1.0, 0.86, 0.5), 14, 6))
	b.add_theme_stylebox_override("pressed", _sb(bg.lightened(0.2), Color(1.0, 0.9, 0.6), 14, 6))
	b.add_theme_color_override("font_color", Color(1.0, 0.9, 0.6) if accent else INK)
	return b


func setup(p_gender: String) -> void:
	gender = p_gender
	origins = KOrigins.all()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # (offsets too: under a CanvasLayer it fills the window)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	backdrop = ColorRect.new()
	backdrop.name = "Backdrop"
	backdrop.color = Color(0.0, 0.0, 0.0, 0.55)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	_build_modal()
	_build_strip()
	if not origins.is_empty():
		show_origin(str((origins[0] as Dictionary).get("id", "")))
	open_picker(true)


func _build_modal() -> void:
	modal = PanelContainer.new()
	modal.name = "OriginPicker"
	modal.anchor_left = 0.5
	modal.anchor_right = 0.5
	modal.anchor_top = 0.5
	modal.anchor_bottom = 0.5
	modal.offset_left = -430.0
	modal.offset_right = 430.0
	modal.offset_top = -300.0
	modal.offset_bottom = 300.0
	modal.add_theme_stylebox_override("panel", _sb(PANEL_BG, Color(0.86, 0.66, 0.28, 0.95), 20, 16))
	add_child(modal)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	modal.add_child(v)
	v.add_child(_lbl("NEW GAME — PICK AN ORIGIN", 20, BRASS))
	v.add_child(_lbl("Where your story starts, and what you start with. Your look (people, ancestry, face and build) is yours to make in the creator.", 13, MUTED, true))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(h)
	_list = VBoxContainer.new()
	_list.custom_minimum_size = Vector2(230.0, 0.0)
	_list.add_theme_constant_override("separation", 6)
	h.add_child(_list)
	for o: Dictionary in origins:
		var oid := str(o.get("id", ""))
		var b := _btn(str(o.get("name", oid)), str(o.get("tag", "")))
		b.toggle_mode = true
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(func(): show_origin(oid))
		_list.add_child(b)
		_list_btns[oid] = b
	var sc := ScrollContainer.new()
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	sc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_child(sc)
	var d := VBoxContainer.new()
	d.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	d.add_theme_constant_override("separation", 8)
	sc.add_child(d)
	_name = _lbl("", 22, Color(1.0, 0.88, 0.44))
	d.add_child(_name)
	_tag = _lbl("", 13, MUTED)
	d.add_child(_tag)
	_text = _lbl("", 15, INK, true)
	d.add_child(_text)
	d.add_child(_lbl("STARTING LOCATION", 12, BRASS))
	_where = _lbl("", 14, INK, true)
	d.add_child(_where)
	d.add_child(_lbl("STARTING GEAR", 12, BRASS))
	_gear = _lbl("", 14, INK, true)
	d.add_child(_gear)
	d.add_child(_lbl("STATS", 12, BRASS))
	_stats = _lbl("", 13, MUTED, true)
	d.add_child(_stats)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_END
	row.add_theme_constant_override("separation", 10)
	v.add_child(row)
	_close_btn = _btn("Back to the look", "Close the picker and keep the origin chosen (O)")
	_close_btn.pressed.connect(func(): open_picker(false))
	row.add_child(_close_btn)
	var ch := _btn("Choose this origin", "Start from this origin: its clothes on your character now, its place and kit when you Begin", true)
	ch.name = "ChooseOrigin"
	ch.pressed.connect(func(): choose(shown))
	row.add_child(ch)


func _build_strip() -> void:
	strip = PanelContainer.new()
	strip.name = "OriginStrip"
	strip.anchor_left = 0.5
	strip.anchor_right = 0.5
	strip.anchor_top = 1.0
	strip.anchor_bottom = 1.0
	strip.offset_left = -380.0
	strip.offset_right = 380.0
	strip.offset_top = -74.0
	strip.offset_bottom = -14.0
	strip.add_theme_stylebox_override("panel", _sb(PANEL_BG, Color(0.86, 0.66, 0.28, 0.95), 14, 8))
	add_child(strip)
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	strip.add_child(h)
	_strip_lbl = _lbl("", 14, INK)
	_strip_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_strip_lbl.clip_text = true
	_strip_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h.add_child(_strip_lbl)
	var cb := _btn("Change Origin (O)", "Open the origin picker again (O)")
	cb.pressed.connect(func(): open_picker(true))
	h.add_child(cb)
	var bb := _btn("Begin  ▶", "Start the game: your character saved, and the origin's place opened", true)
	bb.name = "Begin"
	bb.pressed.connect(func(): begin_pressed.emit())
	h.add_child(bb)


func show_origin(id: String) -> void:
	var o := KOrigins.get_origin(id)
	if o.is_empty():
		return
	shown = id
	for k: Variant in _list_btns:
		(_list_btns[k] as Button).set_pressed_no_signal(str(k) == id)
	_name.text = str(o.get("name", id))
	_tag.text = str(o.get("tag", ""))
	_text.text = str(o.get("text", ""))
	_where.text = str((o.get("location", {}) as Dictionary).get("label", ""))
	_gear.text = "\n".join(KOrigins.gear_lines(id, gender))
	var parts: Array[String] = []
	var st: Dictionary = o.get("stats", {})
	for k2: Variant in st:
		parts.append("%s %d" % [str(STAT_LABEL.get(str(k2), str(k2).capitalize())), int(st[k2])])
	_stats.text = ", ".join(parts)


func choose(id: String) -> void:
	if KOrigins.get_origin(id).is_empty():
		return
	chosen = id
	var o := KOrigins.get_origin(id)
	_strip_lbl.text = "Origin: %s  ·  starts at %s" % [str(o.get("name", id)), str((o.get("location", {}) as Dictionary).get("label", "")).get_slice(",", 0)]
	origin_chosen.emit(id)
	open_picker(false)


func open_picker(on: bool) -> void:
	modal.visible = on
	backdrop.visible = on
	strip.visible = not on and chosen != ""
	_close_btn.visible = chosen != ""
	if on and chosen != "":
		show_origin(chosen)


func is_open() -> bool:
	return modal != null and modal.visible


func set_gender(g: String) -> void:
	gender = g
	if shown != "":
		show_origin(shown)
