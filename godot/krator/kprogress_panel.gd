extends PanelContainer
## The progress window (K in a game): a character's level, the points to the next, its skills with what each has gained,
## the feat points to spend and the feats it may take (a button each), the feats taken (krator/kprogress.gd).
##   var pp := KProgressPanel.new(); hud.add_child(pp); pp.show_for(member)      pp.take(feat_id) (a button's press)

const KProgress := preload("res://krator/kprogress.gd")
const KMods := preload("res://krator/kmods.gd")
const BG := Color(0.088, 0.076, 0.056, 0.95)
const EDGE := Color(0.86, 0.66, 0.28, 0.95)
const INK := Color(0.95, 0.91, 0.83)
const BRASS := Color(0.92, 0.80, 0.50)
const DIM := Color(0.70, 0.66, 0.58)

signal feat_taken(id: String)

var member: Node3D = null
var _box: VBoxContainer = null


func _ready() -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = BG
	sb.border_color = EDGE
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(4)
	sb.content_margin_left = 16
	sb.content_margin_right = 16
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	add_theme_stylebox_override("panel", sb)
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 0.5
	anchor_bottom = 0.5
	offset_left = -330
	offset_right = 330
	offset_top = -300
	offset_bottom = 300
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 4)
	add_child(_box)
	visible = false


func show_for(m: Node3D) -> void:
	member = m
	visible = true
	redraw()


func _l(t: String, size: int, col: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func redraw() -> void:
	if _box == null or member == null:
		return
	for c in _box.get_children():
		c.queue_free()
	var p: RefCounted = KProgress.of(member)
	var lg := float(KProgress.P.get("level_gain", 5.0))
	var lv := int(p.call("level"))
	var into := fmod(float(p.get("total")), lg)
	_box.add_child(_l("%s  ·  Level %d" % [str(member.get("who")), lv], 20, BRASS))
	_box.add_child(_l("%.1f of %.0f skill points to the next level  ·  a feat point every %d levels  ·  K closes" % [into, lg, int(KProgress.P.get("feat_every", 3))], 13, DIM))
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 18)
	_box.add_child(grid)
	var gains: Dictionary = p.get("gains")
	for k: String in KProgress.SKILLS:
		var g := float(gains.get(k, 0.0))
		grid.add_child(_l(k.replace("_", " ").capitalize(), 14, INK))
		grid.add_child(_l("%.1f%s" % [float(p.call("effective", k)), ("  (+%.1f)" % g) if g >= 0.05 else ""], 14, BRASS if g >= 0.05 else INK))
	# the work skills: learnt only by the work (no gym), so shown apart
	_box.add_child(_l("Work  ·  learnt on the job", 17, BRASS))
	var wgrid := GridContainer.new()
	wgrid.columns = 4
	wgrid.add_theme_constant_override("h_separation", 18)
	_box.add_child(wgrid)
	for k: String in KProgress.WORK_SKILLS:
		var g := float(gains.get(k, 0.0))
		wgrid.add_child(_l(k.capitalize(), 14, INK))
		wgrid.add_child(_l("%.1f%s" % [float(p.call("work_skill", k)), ("  (+%.1f)" % g) if g >= 0.05 else ""], 14, BRASS if g >= 0.05 else INK))
	var fp := int(p.call("feat_points"))
	_box.add_child(_l("Feats" + (("  ·  %d point%s to spend" % [fp, "" if fp == 1 else "s"]) if fp > 0 else ""), 17, BRASS))
	for id_v: Variant in (p.get("feats") as Array):
		var f := KProgress.feat(str(id_v))
		_box.add_child(_l("◆ %s: %s" % [str(f.get("name", id_v)), str(f.get("desc", ""))], 13, INK))
	var avail: Array = p.call("available_feats")
	for f_v: Variant in avail:
		var f: Dictionary = f_v
		var b := Button.new()
		b.text = "%s  (%s)" % [str(f["name"]), str(f.get("desc", ""))]
		b.disabled = fp <= 0
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(take.bind(str(f["id"])))
		_box.add_child(b)
	if avail.is_empty() and (p.get("feats") as Array).is_empty():
		_box.add_child(_l("No feat is open yet: they open with the level and the skills they ask for.", 13, DIM))
	# the mods: their own store, shown, not moved here (only a fitter does)
	var mods: Array = p.get("mods")
	_box.add_child(_l("Mods" + (("  ·  %d fitted" % mods.size()) if not mods.is_empty() else ""), 17, BRASS))
	for id_v: Variant in mods:
		var md := KMods.mod(str(id_v))
		_box.add_child(_l("◇ %s (%s, %s): +%.0f%% %s%s" % [str(md.get("n", id_v)), str(md.get("kind", "")), str(md.get("where", "")),
			100.0 * float(KProgress.MODS_R.get("stat_bonus", 0.1)), str(md.get("stat", "")).replace("_", " "),
			("  ·  " + str(md.get("look", ""))) if bool(md.get("visible", false)) else "  ·  unseen"], 13, INK))
	_box.add_child(_l("A cyber clinic or a flesh-shaper fits one; the next would cost %.0f trade units." % KMods.fee_next(member), 13, DIM))


func take(id: String) -> bool:
	var p: RefCounted = KProgress.of(member)
	if not bool(p.call("take", id)):
		return false
	p.call("apply", member)
	feat_taken.emit(id)
	redraw()
	return true
