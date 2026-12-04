extends CanvasLayer
## A game in its place (krator/kgame.gd): the player made as the party's one member (the host's _make_party(""), Esper's
## party walked by hand), the origin's kit in its inventory (or the saved inventory on a load), the member's meta (a
## waterskin's draughts), the origin's opening text once, the objective in the corner, and F5 to save.
## A host is an esper.gd scene (oidong.gd): it has party, walker, yaw, sky and _make_party.
##   setup(host, rec)   -> true once the player stands in the party with its kit
##   save()             -> true when the record is written (the inventory, where the player stands, the hour and day)

const KGame := preload("res://krator/kgame.gd")
const KOrigins := preload("res://krator/korigins.gd")
const BG := Color(0.088, 0.076, 0.056, 0.95)
const EDGE := Color(0.86, 0.66, 0.28, 0.95)
const INK := Color(0.95, 0.91, 0.83)
const BRASS := Color(0.92, 0.80, 0.50)

var host: Node = null
var rec: Dictionary = {}
var member: Node3D = null
var intro: PanelContainer = null
var obj_lbl: Label = null


func setup(p_host: Node, p_rec: Dictionary) -> bool:
	host = p_host
	rec = p_rec
	layer = 12
	name = "GameSession"
	KOrigins.ensure_items()
	host.call("_make_party", "", rec.get("preset", {}) as Dictionary)
	var party: Node = host.get("party")
	if party == null or (party.get("members") as Array).is_empty():
		return false
	member = (party.get("members") as Array)[0]
	# from her own eyes, her body not drawn: Esper's eye is feet + 1.62 m, inside her head (the first shots looked out
	# through her lips and lids); KParty.set_first_person hides the figure of the one walked by hand
	party.set("own_body", false)
	party.call("set_first_person", true)
	var inv: RefCounted = member.get("inv")
	var saved: Dictionary = rec.get("inventory", {}) if rec.get("inventory") is Dictionary else {}
	if saved.is_empty():
		KOrigins.fill_inventory(inv, str(rec.get("origin", "")))
	else:
		inv.call("from_dict", saved)
	var meta: Dictionary = rec.get("meta", {}) if rec.get("meta") is Dictionary else {}
	for k: Variant in meta:
		member.set_meta(str(k), meta[k])
	member.set_meta("origin", str(rec.get("origin", "")))
	_build_objective()
	if not bool(rec.get("intro_seen", false)):
		_build_intro()
	return true


func objectives_text() -> String:
	var out: Array[String] = []
	for o_v: Variant in (rec.get("objectives", []) as Array):
		var o: Dictionary = o_v
		if not bool(o.get("done", false)):
			out.append("◆  " + str(o.get("text", "")))
	return "\n".join(out)


func _sb(px := 16, py := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = BG
	s.border_color = EDGE
	s.set_border_width_all(1)
	s.set_corner_radius_all(6)
	s.content_margin_left = px
	s.content_margin_right = px
	s.content_margin_top = py
	s.content_margin_bottom = py
	return s


func _lbl(t: String, size: int, col: Color, wrap := false) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _build_objective() -> void:
	var p := PanelContainer.new()
	p.name = "Objective"
	p.add_theme_stylebox_override("panel", _sb(12, 8))
	p.anchor_left = 0.5          # (top, right of centre: clear of a host's left bar and its telemetry on the right)
	p.anchor_right = 0.5
	p.offset_left = 44.0
	p.offset_right = 396.0
	p.offset_top = 12.0
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(p)
	var v := VBoxContainer.new()
	p.add_child(v)
	var o := KOrigins.get_origin(str(rec.get("origin", "")))
	v.add_child(_lbl("%s  ·  %s" % [str(rec.get("name", "")), str(o.get("name", ""))], 13, BRASS))
	obj_lbl = _lbl(objectives_text(), 15, INK, true)
	v.add_child(obj_lbl)
	v.add_child(_lbl("F5 saves the game", 11, Color(0.72, 0.65, 0.52)))


func _build_intro() -> void:
	intro = PanelContainer.new()
	intro.name = "Intro"
	intro.add_theme_stylebox_override("panel", _sb(26, 20))
	intro.anchor_left = 0.5
	intro.anchor_right = 0.5
	intro.anchor_top = 0.5
	intro.anchor_bottom = 0.5
	intro.offset_left = -360.0
	intro.offset_right = 360.0
	intro.offset_top = -130.0
	intro.offset_bottom = 130.0
	add_child(intro)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	intro.add_child(v)
	var o := KOrigins.get_origin(str(rec.get("origin", "")))
	v.add_child(_lbl(str(o.get("name", "")).to_upper(), 20, BRASS))
	var tx := _lbl(str(rec.get("intro", o.get("text", ""))), 16, INK, true)
	v.add_child(tx)
	v.add_child(_lbl(objectives_text(), 15, Color(1.0, 0.88, 0.44), true))
	var b := Button.new()
	b.text = "Begin"
	b.custom_minimum_size = Vector2(160.0, 38.0)
	b.size_flags_horizontal = Control.SIZE_SHRINK_END
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(close_intro)
	v.add_child(b)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close_intro() -> void:
	if intro != null:
		intro.queue_free()
		intro = null
	rec["intro_seen"] = true
	save()


func save() -> bool:
	if member == null or not is_instance_valid(member):
		return false
	rec["inventory"] = (member.get("inv") as RefCounted).call("to_dict")
	var meta: Dictionary = rec.get("meta", {}) if rec.get("meta") is Dictionary else {}
	if member.has_meta("skin_draughts"):
		meta["skin_draughts"] = int(member.get_meta("skin_draughts"))
	rec["meta"] = meta
	var feet: Vector3 = member.call("feet")
	var loc: Dictionary = rec.get("location", {})
	loc["pos"] = [snappedf(feet.x, 0.01), snappedf(feet.y, 0.01), snappedf(feet.z, 0.01)]
	loc["yaw"] = snappedf(float(host.get("yaw")), 0.001)
	rec["location"] = loc
	var sky: Variant = host.get("sky")
	if sky != null:
		rec["hour"] = float(sky.get("hour"))
		rec["day"] = float(sky.get("day"))
	var ok := KGame.write(rec)
	KGame.current = rec
	var ph: Node = host.get("party_hud")
	if ph != null:
		ph.call("say", "Game saved" if ok else "The game could not be saved")
	return ok


func _unhandled_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		var k := (ev as InputEventKey).keycode
		if k == KEY_F5:
			save()
			get_viewport().set_input_as_handled()
		elif intro != null and k in [KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]:
			close_intro()
			get_viewport().set_input_as_handled()
