extends CanvasLayer
## WHAT IS READ, AND WHAT IS LOOKED AT (2026-12-24): the two ways a thing tells the player something. A document lies open as a page, its own words
## on paper and under them what the reader makes of it; a thing observed (a statue, a machine, a view) is a caption at the foot of the screen, in
## the voice of whoever looks. Neither has a clock: it stays until it is read, and goes when one presses the key again, or walks off.
##   const KReading := preload("res://krator/interact/kreading.gd")
##   var rd := KReading.new(); add_child(rd)
##   rd.observe("The Sitter", "I had been told of the size. ...")
##   rd.read({"title": "Notice to petitioners", "pages": ["...", "..."], "note": "I drafted this one.", "hand": false})
##   [E]: if rd.open(): rd.advance() else: picker.interact(ctx)              Esc: rd.close()
##   each frame: rd.step(dt, feet, eye, looking)                             and rd.prompt() is what the key would do now
## `hand`: written with a brush or a pen, not printed. A page's words are the world's, the note and the captions are the player's character's: which
## character that is, is the host's business. No clock, no choice, no quest: those are KQuestRun's and the talk window's.
## In the words themselves *a star on either side* is a slanted word (in a hand, or a note, which slant already: an upright one), and lines with " | "
## in them that follow one another are the rows of a table. Whatever draws its words with a plain Label asks for plain(words).

signal opened(title: String)
signal closed(title: String)

const INK := Color(0.15, 0.12, 0.09)
const PAPER := Color(0.915, 0.885, 0.80)
const PALE := Color(0.95, 0.92, 0.85)
const CELADON := Color(0.62, 0.90, 0.77)
const WIDE := 720.0
const PAGE_W := 560.0
const WALK_OFF := 1.7                  # metres from where one stood when it was opened
const SERIF := ["Constantia", "Georgia", "Palatino Linotype", "Book Antiqua", "Noto Serif", "DejaVu Serif", "Liberation Serif", "Times New Roman", "serif"]

var suppressed := false
var title := ""
var text := ""                         # what is on it now (the tests read it)
var pages: Array = []
var page := 0
var is_page := false
var _k := 0.0
var _on := false
var _from := Vector3.INF
var _cap: PanelContainer
var _cap_t: Label
var _cap_b: RichTextLabel
var _doc: PanelContainer
var _doc_t: Label
var _doc_b: RichTextLabel
var _doc_n: RichTextLabel
var _doc_f: Label
var _note := ""

static var _fonts := {}
static var _star: RegEx


## (a machine that has no slanted face of the family gets the upright one, slanted)
static func serif(italic := false, bold := false) -> Font:
	var id := "%s%s" % [italic, bold]
	if not _fonts.has(id):
		var f := SystemFont.new()
		f.font_names = PackedStringArray(SERIF)
		f.font_italic = italic
		f.font_weight = 600 if bold else 400
		f.allow_system_fallback = true
		_fonts[id] = f
		if italic and not (f.get_font_style() & TextServer.FONT_ITALIC):
			var v := FontVariation.new()
			v.base_font = f
			v.variation_transform = Transform2D(Vector2(1.0, 0.2), Vector2(0.0, 1.0), Vector2.ZERO)
			_fonts[id] = v
	return _fonts[id]


func _init() -> void:
	layer = 19
	name = "KReading"


func _ready() -> void:
	_cap = PanelContainer.new()
	_cap.name = "Caption"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.042, 0.038, 0.034, 0.88)
	sb.border_color = Color(CELADON, 0.75)
	sb.border_width_left = 3
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 24.0
	sb.content_margin_right = 26.0
	sb.content_margin_top = 14.0
	sb.content_margin_bottom = 17.0
	_cap.add_theme_stylebox_override("panel", sb)
	_cap.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_cap.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_cap.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_cap.offset_bottom = -124.0
	_cap.offset_top = -124.0
	_cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cap.visible = false
	add_child(_cap)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 5)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cap.add_child(v)
	_cap_t = _line(v, serif(false, true), 15, CELADON, WIDE)
	_cap_b = _words(v, false, 17, PALE, WIDE, 5)
	_doc = PanelContainer.new()
	_doc.name = "Page"
	var pb := StyleBoxFlat.new()
	pb.bg_color = PAPER
	pb.border_color = Color(0.46, 0.38, 0.24)
	pb.set_border_width_all(1)
	pb.set_corner_radius_all(2)
	pb.shadow_color = Color(0, 0, 0, 0.55)
	pb.shadow_size = 22
	pb.set_content_margin_all(12.0)
	_doc.add_theme_stylebox_override("panel", pb)
	# (to the right of the middle: what is being read stays in sight beside it)
	_doc.anchor_left = 0.70
	_doc.anchor_right = 0.70
	_doc.anchor_top = 0.47
	_doc.anchor_bottom = 0.47
	_doc.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_doc.grow_vertical = Control.GROW_DIRECTION_BOTH
	_doc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doc.visible = false
	add_child(_doc)
	var inner := PanelContainer.new()
	var ib := StyleBoxFlat.new()
	ib.draw_center = false
	ib.border_color = Color(INK, 0.55)
	ib.set_border_width_all(1)
	ib.content_margin_left = 34.0
	ib.content_margin_right = 34.0
	ib.content_margin_top = 24.0
	ib.content_margin_bottom = 20.0
	inner.add_theme_stylebox_override("panel", ib)
	inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_doc.add_child(inner)
	var d := VBoxContainer.new()
	d.add_theme_constant_override("separation", 12)
	d.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner.add_child(d)
	_doc_t = _line(d, serif(false, true), 18, INK, PAGE_W)
	_doc_t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_doc_b = _words(d, false, 17, INK, PAGE_W, 5)
	_doc_n = _words(d, true, 15, Color(0.33, 0.27, 0.19), PAGE_W, 4)
	_doc_f = _line(d, serif(true), 13, Color(0.42, 0.35, 0.25), PAGE_W)
	_doc_f.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


static func _line(to: Control, f: Font, size: int, col: Color, w: float) -> Label:
	var l := Label.new()
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(w, 0)
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	to.add_child(l)
	return l


## running words, in which some may slant
static func _words(to: Control, slant: bool, size: int, col: Color, w: float, between: int) -> RichTextLabel:
	var l := RichTextLabel.new()
	l.bbcode_enabled = true
	l.fit_content = true
	l.scroll_active = false
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(w, 0)
	l.add_theme_font_size_override("normal_font_size", size)
	l.add_theme_font_size_override("italics_font_size", size)
	l.add_theme_color_override("default_color", col)
	l.add_theme_constant_override("line_separation", between)
	l.add_theme_constant_override("table_h_separation", 0)
	l.add_theme_constant_override("table_v_separation", 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slant(l, slant)
	to.add_child(l)
	return l


static func _slant(l: RichTextLabel, yes: bool) -> void:
	l.add_theme_font_override("normal_font", serif(yes))
	l.add_theme_font_override("italics_font", serif(not yes))


static func _stars() -> RegEx:
	if _star == null:
		_star = RegEx.create_from_string("\\*(?!\\s)([^*]+?)\\*")
	return _star


## the words as a RichTextLabel has them
static func marked(s: String) -> String:
	var t := _stars().sub(s.replace("[", "[lb]"), "[i]$1[/i]", true)
	if not t.contains(" |"):
		return t
	var out := PackedStringArray()
	var rows: Array[PackedStringArray] = []
	for l: String in (t + "\n").split("\n"):
		if l.contains(" |"):
			rows.append(l.split(" |"))
			continue
		if not rows.is_empty():
			out.append(_table(rows))
			rows = []
		out.append(l)
	out.remove_at(out.size() - 1)
	return "\n".join(out)


static func _table(rows: Array[PackedStringArray]) -> String:
	var n := 0
	for r: PackedStringArray in rows:
		n = maxi(n, r.size())
	var s := "[table=%d]" % n
	for r: PackedStringArray in rows:
		for c in n:
			s += "[cell padding=0,0,%d,5]%s[/cell]" % [18 if c < n - 1 else 0, r[c].strip_edges() if c < r.size() else ""]
	return s + "[/table]"


## ... and as a plain Label has them: what would slant stands between quotation marks
static func plain(s: String) -> String:
	return _stars().sub(s, "\u201c$1\u201d", true) if s.contains("*") else s


func open() -> bool:
	return _on


## a caption: what one sees, and what one thinks of it
func observe(p_title: String, p_text: String) -> void:
	_begin(p_title, [p_text], false, "", false)


## a document: {title, pages: [String] or text: String, note, hand}
func read(doc: Dictionary) -> void:
	var ps: Array = doc["pages"] if doc.has("pages") else [str(doc.get("text", ""))]
	_begin(str(doc.get("title", "")), ps, true, str(doc.get("note", "")), bool(doc.get("hand", false)))


func _begin(p_title: String, ps: Array, as_page: bool, note: String, hand: bool) -> void:
	if suppressed:
		return
	title = p_title
	pages = ps
	page = 0
	is_page = as_page
	_note = note
	_on = true
	_from = Vector3.INF
	if as_page:
		_slant(_doc_b, hand)
	_show()
	opened.emit(title)


func _show() -> void:
	text = str(pages[page]) if not pages.is_empty() else ""
	if is_page:
		_doc_t.text = title
		_doc_t.visible = title != "" and page == 0
		_doc_b.text = marked(text)
		var last := page >= pages.size() - 1
		_doc_n.text = marked(_note)
		_doc_n.visible = last and _note != ""
		_doc_f.text = "%d of %d" % [page + 1, pages.size()]
		_doc_f.visible = pages.size() > 1
	else:
		_cap_t.text = title
		_cap_t.visible = title != ""
		_cap_b.text = marked(text)
	_settle()


## a panel is as large as its words and grows from its anchor both ways (reset_size() would let it grow from its corner). On a narrow window the
## page moves in from the right until it is all there
func _settle() -> void:
	var c: PanelContainer = _doc if is_page else _cap
	if is_page:
		var vs := get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(1920, 1080)
		var ax := maxf(0.5, minf(0.70, 1.0 - (PAGE_W * 0.5 + 62.0) / maxf(vs.x, 1.0)))
		c.anchor_left = ax
		c.anchor_right = ax
	c.offset_left = 0.0
	c.offset_right = 0.0
	c.offset_top = 0.0 if is_page else -124.0
	c.offset_bottom = c.offset_top


## [E] while something is open: the next page, or it is put down. True if there was something
func advance() -> bool:
	if not _on:
		return false
	if page < pages.size() - 1:
		page += 1
		_show()
	else:
		close()
	return true


func close() -> bool:
	if not _on:
		return false
	_on = false
	closed.emit(title)
	return true


## what the key does while it is open
func prompt() -> String:
	if not _on:
		return ""
	return "Turn the Page" if page < pages.size() - 1 else ("Put It Back" if is_page else "Enough")


func step(dt: float, feet: Vector3) -> void:
	if _on and _from == Vector3.INF:
		_from = feet
	if _on and _from.distance_to(feet) > WALK_OFF:
		close()
	_k = move_toward(_k, 1.0 if _on and not suppressed else 0.0, dt / 0.18)
	for p: Control in [_cap, _doc]:
		if p != null:
			p.visible = _k > 0.0 and (p == _doc) == is_page
			p.modulate.a = _k
