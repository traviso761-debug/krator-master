extends CanvasLayer
## The Party Yard's spawn panel: who comes into the yard (a people, a sex), what they hold (each hand), how good they are,
## what state they come in (KPartyCombat.STATUSES), and their stance (KPartyCombat.STANCES). "Place" arms a click on the
## ground; "Set stance" arms a click on someone already there. The yard does the placing (it knows where a click lands).
##   var sp := SpawnPanel.new(); add_child(sp)
##   sp.place_requested.connect(func(spec): ...)     # {people, sex, right, left, skill, status: [...], stance}
##   sp.stance_requested.connect(func(stance): ...)
##   sp.armed  -> "" | "place" | "stance"           sp.disarm()

const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KPartyCombat := preload("res://krator/party/kparty_combat.gd")

signal place_requested(spec: Dictionary)
signal stance_requested(stance: String)

const STANCE_LABELS := {"player": "Player-controlled", "ally": "Allied", "neutral": "Neutral", "hostile": "Hostile"}
const SKILLS := [["Novice", 0.5], ["Trained", 0.75], ["Veteran", 1.0], ["Champion", 1.25]]
const RIGHT_KINDS := ["sword", "axe", "mace", "spear", "dagger"]
const LEFT_KINDS := ["shield", "dagger"]
const PACKS := {"": "Nothing", "provisions": "Provisions", "trade": "Trade goods", "plunder": "Plunder", "arms": "Spare arms"}

var armed := ""
var panel: PanelContainer
var people_btn: OptionButton
var sex_btn: OptionButton
var right_btn: OptionButton
var left_btn: OptionButton
var skill_btn: OptionButton
var stance_btn: OptionButton
var status_boxes: Dictionary = {}      # status id -> CheckBox
var guard_box: CheckBox                # keeps their people's law: comes for one who is seen stealing from them
var thief_box: CheckBox                # comes in to steal: makes for the nearest thing another people owns
var count_spin: SpinBox                # a wave: how many come in at once (1: one)
var packs_btn: OptionButton            # what each carries in a pack on the back
var band_box: CheckBox                 # the wave keeps together as one party (the rest follow the first)
var place_btn: Button
var stance_set_btn: Button
var hint: Label
var body: VBoxContainer             # everything under the title: folded away by a click on the title
var _right_ids: Array = []             # parallel to right_btn's items: "" own, "-" bare, else a prop id
var _left_ids: Array = []
var _n := 0


func _ready() -> void:
	layer = 24                       # over the party's HUD (20): its full-screen catcher for dropped things would take every click
	panel = PanelContainer.new()
	panel.name = "SpawnPanel"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.06, 0.05, 0.92)
	sb.border_color = Color(0.62, 0.48, 0.26)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	panel.add_theme_stylebox_override("panel", sb)
	# down the left edge, under the hint lines and over the status window: clear of the inventory windows on the right
	panel.offset_left = 12.0
	panel.offset_right = 268.0
	panel.offset_top = 58.0
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	panel.add_child(v)
	var title := Button.new()
	title.text = "Bring someone in  ▾"
	title.flat = true
	title.alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.focus_mode = Control.FOCUS_NONE
	title.add_theme_color_override("font_color", Color("#ffe08a"))
	title.add_theme_color_override("font_hover_color", Color("#fff6d6"))
	v.add_child(title)
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 4)
	v.add_child(body)
	title.pressed.connect(func() -> void:
		body.visible = not body.visible
		title.text = "Bring someone in  ▾" if body.visible else "Bring someone in  ▸"
		if not body.visible:
			disarm()
		panel.reset_size())
	v = body

	people_btn = _row(v, "People")
	for c: Dictionary in PlayerAvatar.ALLOWED_CULTURES:
		people_btn.add_item(str(c.get("label", c["id"])).get_slice(" (", 0))
		people_btn.set_item_metadata(people_btn.item_count - 1, str(c["id"]))
	people_btn.select(maxi(0, _index_of_meta(people_btn, "fellgangs")))
	people_btn.item_selected.connect(func(_i: int) -> void: _fill_hands())
	sex_btn = _row(v, "Sex")
	for s: String in ["Either", "Female", "Male"]:
		sex_btn.add_item(s)
	right_btn = _row(v, "Right hand")
	left_btn = _row(v, "Left hand")
	_fill_hands()
	skill_btn = _row(v, "Skill")
	for sk: Array in SKILLS:
		skill_btn.add_item(str(sk[0]))
	skill_btn.select(1)

	var st_lbl := Label.new()
	st_lbl.text = "Comes in"
	st_lbl.add_theme_font_size_override("font_size", 12)
	v.add_child(st_lbl)
	var grid := GridContainer.new()
	grid.columns = 2
	v.add_child(grid)
	for sid: String in KPartyCombat.STATUSES:
		var cb := CheckBox.new()
		cb.text = str(KPartyCombat.STATUSES[sid])
		cb.add_theme_font_size_override("font_size", 11)
		cb.focus_mode = Control.FOCUS_NONE
		grid.add_child(cb)
		status_boxes[sid] = cb

	guard_box = CheckBox.new()
	guard_box.text = "A guard of their people"
	guard_box.add_theme_font_size_override("font_size", 11)
	guard_box.focus_mode = Control.FOCUS_NONE
	v.add_child(guard_box)
	thief_box = CheckBox.new()
	thief_box.text = "A thief (makes for another people's things)"
	thief_box.add_theme_font_size_override("font_size", 11)
	thief_box.focus_mode = Control.FOCUS_NONE
	v.add_child(thief_box)

	var wl := Label.new()
	wl.text = "A wave"
	wl.add_theme_font_size_override("font_size", 12)
	v.add_child(wl)
	var chb := HBoxContainer.new()
	v.add_child(chb)
	var cl := Label.new()
	cl.text = "How many"
	cl.custom_minimum_size = Vector2(78, 0)
	cl.add_theme_font_size_override("font_size", 12)
	chb.add_child(cl)
	count_spin = SpinBox.new()
	count_spin.min_value = 1
	count_spin.max_value = 12
	count_spin.step = 1
	count_spin.value = 1
	count_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	count_spin.focus_mode = Control.FOCUS_NONE
	count_spin.get_line_edit().focus_mode = Control.FOCUS_CLICK
	chb.add_child(count_spin)
	packs_btn = _row(v, "Packs")
	for k: String in PACKS:
		packs_btn.add_item(str(PACKS[k]))
		packs_btn.set_item_metadata(packs_btn.item_count - 1, k)
	band_box = CheckBox.new()
	band_box.text = "Keep together as one party"
	band_box.button_pressed = true
	band_box.add_theme_font_size_override("font_size", 11)
	band_box.focus_mode = Control.FOCUS_NONE
	v.add_child(band_box)

	stance_btn = _row(v, "Stance")
	for st: String in KPartyCombat.STANCES:
		stance_btn.add_item(str(STANCE_LABELS[st]))
		stance_btn.set_item_metadata(stance_btn.item_count - 1, st)
	stance_btn.select(3)

	var hb := HBoxContainer.new()
	v.add_child(hb)
	place_btn = _button(hb, "Place…", func() -> void: _arm("place"))
	stance_set_btn = _button(hb, "Set stance…", func() -> void: _arm("stance"))
	hint = Label.new()
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color("#a89e8c"))
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD
	hint.custom_minimum_size = Vector2(240, 0)
	hint.text = "Place: click the ground.  Set stance: click someone.  Esc: cancel."
	v.add_child(hint)


func _row(parent: Control, label: String) -> OptionButton:
	var hb := HBoxContainer.new()
	parent.add_child(hb)
	var l := Label.new()
	l.text = label
	l.custom_minimum_size = Vector2(78, 0)
	l.add_theme_font_size_override("font_size", 12)
	hb.add_child(l)
	var ob := OptionButton.new()
	ob.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ob.focus_mode = Control.FOCUS_NONE
	ob.add_theme_font_size_override("font_size", 12)
	ob.fit_to_longest_item = false
	ob.clip_text = true
	hb.add_child(ob)
	return ob


func _button(parent: Control, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.toggle_mode = true
	b.pressed.connect(cb)
	parent.add_child(b)
	return b


static func _index_of_meta(ob: OptionButton, meta: String) -> int:
	for i in range(ob.item_count):
		if str(ob.get_item_metadata(i)) == meta:
			return i
	return -1


## the weapons and shields to choose from: the people's own first, bare hands, then every prop of a kind that is held
func _fill_hands() -> void:
	var props := _props()
	var culture := _culture()
	var own: Dictionary = culture.get("spar_hold", {})
	right_btn.clear()
	left_btn.clear()
	_right_ids = []
	_left_ids = []
	right_btn.add_item("Their people's own (%s)" % _label(props, str(own.get("R", "")), "none"))
	_right_ids.append("")
	right_btn.add_item("Bare hands")
	_right_ids.append("-")
	left_btn.add_item("Their people's own (%s)" % _label(props, str(own.get("L", "")), "none"))
	_left_ids.append("")
	left_btn.add_item("Empty")
	_left_ids.append("-")
	for kinds_ob: Array in [[RIGHT_KINDS, right_btn, _right_ids], [LEFT_KINDS, left_btn, _left_ids]]:
		var ob: OptionButton = kinds_ob[1]
		var ids_arr: Array = kinds_ob[2]
		for kind: String in (kinds_ob[0] as Array):
			var rows: Array = []
			for pid: String in props:
				if str((props[pid] as Dictionary).get("kind", "")) == kind:
					rows.append([_label(props, pid, pid), pid])
			rows.sort_custom(func(a: Array, b: Array) -> bool: return str(a[0]) < str(b[0]))
			if rows.is_empty():
				continue
			ob.add_separator(kind.capitalize())
			ids_arr.append("")
			for r: Array in rows:
				ob.add_item(str(r[0]))
				ids_arr.append(str(r[1]))
	right_btn.select(0)
	left_btn.select(0)


static var _props_cache: Dictionary = {}


static func _props() -> Dictionary:
	if _props_cache.is_empty():
		var path := PlayerAvatar.CHAR_DIR + "/props.json"
		if FileAccess.file_exists(path):
			var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
			if d is Dictionary:
				for p: Variant in (d as Dictionary).get("props", []):
					if p is Dictionary and (p as Dictionary).has("id"):
						_props_cache[str(p["id"])] = p
	return _props_cache


static func _label(props: Dictionary, pid: String, fallback: String) -> String:
	if pid == "":
		return fallback
	return str((props.get(pid, {}) as Dictionary).get("label", pid))


func _culture() -> Dictionary:
	var cid := str(people_btn.get_item_metadata(people_btn.selected))
	for c: Dictionary in PlayerAvatar.ALLOWED_CULTURES:
		if str(c["id"]) == cid:
			return c
	return {}


func _arm(mode: String) -> void:
	armed = "" if armed == mode else mode
	place_btn.button_pressed = armed == "place"
	stance_set_btn.button_pressed = armed == "stance"
	hint.text = {"place": "Click the ground where they should stand.", "stance": "Click someone to make them %s." % str(STANCE_LABELS[stance()]).to_lower(),
		"": "Place: click the ground.  Set stance: click someone.  Esc: cancel."}[armed]


func disarm() -> void:
	if armed != "":
		_arm(armed)


func stance() -> String:
	return str(stance_btn.get_item_metadata(stance_btn.selected))


## what the panel says now, as a spec for the yard
func spec() -> Dictionary:
	_n += 1
	var culture := _culture()
	var own: Dictionary = culture.get("spar_hold", {})
	var r_id: String = str(_right_ids[right_btn.selected]) if right_btn.selected >= 0 else ""
	var l_id: String = str(_left_ids[left_btn.selected]) if left_btn.selected >= 0 else ""
	var hold := {}
	var r_pick: String = str(own.get("R", "")) if r_id == "" else ("" if r_id == "-" else r_id)
	var l_pick: String = str(own.get("L", "")) if l_id == "" else ("" if l_id == "-" else l_id)
	if r_pick != "":
		hold["R"] = r_pick
	if l_pick != "":
		hold["L"] = l_pick
	if r_id == "" and l_id == "":
		hold["both"] = bool(own.get("both", false))
	var status: Array = []
	for sid: String in status_boxes:
		if (status_boxes[sid] as CheckBox).button_pressed:
			status.append(sid)
	var sex: String = ["", "female", "male"][sex_btn.selected]
	return {"people": str(culture.get("id", "jimjam")), "sex": sex, "hold": hold, "skill": float(SKILLS[skill_btn.selected][1]),
		"status": status, "stance": stance(), "guard": guard_box.button_pressed, "thief": thief_box.button_pressed, "n": _n,
		"count": int(count_spin.value), "packs": str(packs_btn.get_item_metadata(packs_btn.selected)), "band": band_box.button_pressed}


## set from a dictionary of the same shape (a test or a demo): {people, sex, right, left, skill, status, stance, guard,
## thief, count, packs, band}
func set_spec(d: Dictionary) -> void:
	if d.has("people"):
		people_btn.select(maxi(0, _index_of_meta(people_btn, str(d["people"]))))
		_fill_hands()
	if d.has("sex"):
		sex_btn.select({"": 0, "female": 1, "male": 2}.get(str(d["sex"]), 0))
	for side: String in ["right", "left"]:
		if d.has(side):
			var ids_arr: Array = _right_ids if side == "right" else _left_ids
			var want := str(d[side])
			var i := ids_arr.find("-" if want == "none" else ("" if want == "own" else want))
			if i >= 0:
				(right_btn if side == "right" else left_btn).select(i)
	if d.has("skill"):
		for i2 in range(SKILLS.size()):
			if absf(float(SKILLS[i2][1]) - float(d["skill"])) < 0.01:
				skill_btn.select(i2)
	if d.has("status"):
		for sid: String in status_boxes:
			(status_boxes[sid] as CheckBox).button_pressed = (d["status"] as Array).has(sid)
	if d.has("guard"):
		guard_box.button_pressed = bool(d["guard"])
	if d.has("thief"):
		thief_box.button_pressed = bool(d["thief"])
	if d.has("stance"):
		stance_btn.select(maxi(0, _index_of_meta(stance_btn, str(d["stance"]))))
	if d.has("count"):
		count_spin.value = clampi(int(d["count"]), 1, 12)
	if d.has("packs"):
		packs_btn.select(maxi(0, _index_of_meta(packs_btn, str(d["packs"]))))
	if d.has("band"):
		band_box.button_pressed = bool(d["band"])


func is_over(at: Vector2) -> bool:
	return panel != null and panel.get_global_rect().has_point(at)
