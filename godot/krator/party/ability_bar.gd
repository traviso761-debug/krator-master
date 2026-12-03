extends PanelContainer
## The ability bar: a rectangle of square icons, scrolling, one for each thing the selected fighter can do by the
## player's hand (krator/combat/kcombat_abilities.gd): its guards, the strikes its style and skill give it, what it
## carries, what else it can do by hand (tend, splint, repair, throw, gene shots, cyber mods). Shown before any fight: an
## icon pressed then enlists the member first. Each icon is drawn here (no image files), its name and what it does in its tooltip; an arm being made
## ready again is swept dark; a toggle that is on is ringed. Left click does it, right click takes an arm's next load.
## A host adds its own icons (`host_abilities`: {id, label, tip, glyph, tint, call}).
##
##   var bar := AbilityBar.new(); bar.combat = combat; hud.add_child(bar); bar.member = party.leader()
##   bar.said.connect(hud.say)

signal said(text: String)

const COLS := 5
const CELL := 58.0
const GAP := 5.0
const ROWS_SHOWN := 2.6

var combat: Node = null
var member: Node3D = null:
	set(v):
		if v != member:
			member = v
			_sig = ""
var host_abilities: Array = []
var paused := false:
	set(v):
		paused = v
		if _pause_lbl != null:
			_pause_lbl.visible = v

var _grid: GridContainer
var _title: Label
var _pause_lbl: Label
var _scroll: ScrollContainer
var _sig := ""
var _t := 0.0


func _ready() -> void:
	name = "AbilityBar"
	mouse_filter = Control.MOUSE_FILTER_STOP
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.05, 0.045, 0.88)
	sb.border_color = Color(0.76, 0.58, 0.26, 0.85)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.set_content_margin_all(7)
	add_theme_stylebox_override("panel", sb)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 5)
	add_child(vb)
	var head := HBoxContainer.new()
	vb.add_child(head)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 12)
	_title.add_theme_color_override("font_color", Color(0.98, 0.90, 0.70))
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_title)
	_pause_lbl = Label.new()
	_pause_lbl.text = "❚❚ clock stopped · Space"
	_pause_lbl.add_theme_font_size_override("font_size", 12)
	_pause_lbl.add_theme_color_override("font_color", Color(1.0, 0.78, 0.35))
	_pause_lbl.visible = paused
	head.add_child(_pause_lbl)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS
	_scroll.custom_minimum_size = Vector2(COLS * CELL + (COLS - 1) * GAP + 14.0, ROWS_SHOWN * (CELL + GAP))
	_scroll.focus_mode = Control.FOCUS_NONE
	vb.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = COLS
	_grid.add_theme_constant_override("h_separation", int(GAP))
	_grid.add_theme_constant_override("v_separation", int(GAP))
	_scroll.add_child(_grid)


func _process(dt: float) -> void:
	_t -= dt
	if _t <= 0.0:
		_t = 0.25
		_rebuild_if_changed()
	# what is being made ready, and what is on, every frame
	var shield_up := false
	var in_fight := combat != null and member != null and not (combat.call("fighter", member) as Dictionary).is_empty()
	for c in _grid.get_children():
		var ic := c as AbilityIcon
		if ic == null or member == null or not in_fight:
			if ic != null and (ic.k < 1.0 or ic.on):
				ic.k = 1.0
				ic.on = false
				ic.queue_redraw()
			continue
		var ab: Dictionary = ic.ab
		var k := 1.0
		var on := false
		match String(ab["kind"]):
			"arm":
				k = float(combat.call("arm_ready_k", member, ab["key"]))
				if String(ab["glyph"]) == "bubble":
					var f: Dictionary = combat.call("fighter", member)
					if not f.is_empty():
						var st := f["stats"] as KCombatStats
						k = st.shield / maxf(st.shield_max, 1.0)
						shield_up = st.shield > 0.0
						on = shield_up
			"guard":
				on = String(ab["key"]) == "block" and bool(combat.call("guarding", member))
			"use":
				k = float(combat.call("tool_ready_k", member, ab["key"]))
		if absf(k - ic.k) > 0.004 or on != ic.on:
			ic.k = k
			ic.on = on
			ic.queue_redraw()


func _rebuild_if_changed() -> void:
	if combat == null or member == null or not is_instance_valid(member):
		visible = false
		return
	visible = true
	var list: Array = KCombatAbilities.of(combat, member)
	var ready := not (combat.call("fighter", member) as Dictionary).is_empty()
	for h_v: Variant in host_abilities:
		var h: Dictionary = (h_v as Dictionary).duplicate()
		h["kind"] = "host"
		if not h.has("tint"):
			h["tint"] = KCombatAbilities.TINTS["host"]
		list.append(h)
	var sig := "fight;" if ready else ""
	for ab_v: Variant in list:
		var ab: Dictionary = ab_v
		sig += "%s/%s/%s;" % [ab["id"], str(ab.get("ammo", "")), str(ab.get("left", ""))]
	if sig == _sig:
		return
	_sig = sig
	_title.text = "%s  ·  %d%s" % [str(member.get("who")), list.size(), "" if ready else "  ·  not in a fight"]
	var keep_scroll := _scroll.scroll_vertical
	for c in _grid.get_children():
		_grid.remove_child(c)
		c.queue_free()
	for ab_v2: Variant in list:
		var ic := AbilityIcon.new()
		ic.ab = ab_v2
		ic.bar = self
		_grid.add_child(ic)
	_scroll.set_deferred("scroll_vertical", keep_scroll)


func use(ab: Dictionary, alt: bool) -> void:
	if member == null or combat == null:
		return
	var res: Dictionary = {}
	if String(ab["kind"]) != "host":
		combat.call("ready_member", member)      # (pressed before a fight: it joins one, ready)
		_sig = ""
	match String(ab["kind"]):
		"guard":
			res = combat.call("use_guard", member, ab["key"])
		"move":
			res = combat.call("use_move", member, ab["key"])
		"arm":
			if alt:
				var load := str(combat.call("cycle_ammo", member, ab["key"]))
				res = {"ok": load != "", "why": ("%s: %s" % [String(ab["label"]), load]) if load != "" else "%s takes one load" % String(ab["label"])}
				_sig = ""
			else:
				res = combat.call("fire_arm", member, ab["key"])
				_sig = ""
		"use":
			res = combat.call("use_tool", member, ab["key"])
		"host":
			var cb: Variant = ab.get("call")
			if cb is Callable and (cb as Callable).is_valid():
				res = {"ok": true, "why": str((cb as Callable).call())}
	if String(res.get("why", "")) != "":
		said.emit(String(res["why"]))


## one square of the bar
class AbilityIcon extends Control:
	var ab: Dictionary = {}
	var bar: Node = null
	var k := 1.0
	var on := false
	var _hover := false

	func _ready() -> void:
		custom_minimum_size = Vector2(58.0, 58.0)
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_NONE
		mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		tooltip_text = "%s\n%s" % [String(ab.get("label", "")), String(ab.get("tip", ""))]
		mouse_entered.connect(_on_hover.bind(true))
		mouse_exited.connect(_on_hover.bind(false))

	func _on_hover(h: bool) -> void:
		_hover = h
		queue_redraw()

	func _gui_input(ev: InputEvent) -> void:
		var mb := ev as InputEventMouseButton
		if mb != null and mb.pressed and (mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT):
			bar.call("use", ab, mb.button_index == MOUSE_BUTTON_RIGHT)
			accept_event()

	func _draw() -> void:
		var s := size
		var tint: Color = ab.get("tint", Color(0.8, 0.8, 0.8))
		var r := Rect2(Vector2.ZERO, s)
		# a bevelled tile: a dark ground washed with its tint, lighter at the top
		draw_rect(r, Color(0.09, 0.08, 0.07))
		var top := tint.darkened(0.55)
		var bot := tint.darkened(0.82)
		draw_polygon(PackedVector2Array([Vector2(2, 2), Vector2(s.x - 2, 2), Vector2(s.x - 2, s.y - 2), Vector2(2, s.y - 2)]),
			PackedColorArray([top, top, bot, bot]))
		draw_rect(Rect2(Vector2(2, 2), Vector2(s.x - 4, 3)), Color(1, 1, 1, 0.10))
		var c := s * 0.5
		var gr := s.x * 0.34
		var ink := tint.lightened(0.55)
		KAbilityGlyphs.draw(self, String(ab.get("glyph", "")), c, gr, Color(0, 0, 0, 0.55), 4.6)
		KAbilityGlyphs.draw(self, String(ab.get("glyph", "")), c, gr, ink, 2.4)
		# being made ready: swept dark from the top, clockwise
		if k < 0.999:
			var pts := PackedVector2Array([c])
			var a0 := -PI * 0.5 + TAU * k
			var steps := 24
			for i in steps + 1:
				var a := a0 + (TAU * (1.0 - k)) * float(i) / float(steps)
				pts.append(c + Vector2(cos(a), sin(a)) * s.x)
			var clip := PackedVector2Array()
			for p in pts:
				clip.append(Vector2(clampf(p.x, 2.0, s.x - 2.0), clampf(p.y, 2.0, s.y - 2.0)))
			draw_colored_polygon(clip, Color(0, 0, 0, 0.62))
		# badges: its load, how many are left
		var font := ThemeDB.fallback_font
		var ammo := String(ab.get("ammo", ""))
		if ammo != "" and String(ab.get("kind", "")) == "arm":
			draw_string_outline(font, Vector2(3, s.y - 4), ammo.substr(0, 4).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, 3, Color(0, 0, 0, 0.9))
			draw_string(font, Vector2(3, s.y - 4), ammo.substr(0, 4).to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.88, 0.55))
		var left := int(ab.get("left", -1))
		if left >= 0:
			draw_string_outline(font, Vector2(s.x - 14, 13), str(left), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, 3, Color(0, 0, 0, 0.9))
			draw_string(font, Vector2(s.x - 14, 13), str(left), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1, 1, 1))
		# its frame: gold when hovered, its tint ringed when on
		var edge := Color(0.95, 0.78, 0.38) if _hover else Color(0.45, 0.36, 0.22)
		draw_rect(r, edge, false, 1.5 if _hover else 1.0)
		if on:
			draw_rect(Rect2(Vector2(2, 2), s - Vector2(4, 4)), tint.lightened(0.4), false, 2.0)
