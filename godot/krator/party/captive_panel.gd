extends PanelContainer
## What is done with a captive (krator/party/kcaptives.gd), opened when one of the party comes to where he is held: who
## he is and how he is held, his will, his fear and his grudge, what he has told, the ransom, and the doings: question
## him, threaten him, send word for a ransom, offer him a place, search him, let him go.
##   var panel := preload("res://krator/party/captive_panel.gd").new(); hud.add_child(panel); panel.captives = cap
##   cap.captive_opened.connect(panel.open)

var captives: Node = null
var party: Node3D = null
var rec: Dictionary = {}
var by: Node3D = null
var _title: Label
var _state: Label
var _bars: Dictionary = {}
var _told: Label
var _ransom: Label
var _buttons: Dictionary = {}


func _ready() -> void:
	name = "CaptivePanel"
	visible = false
	custom_minimum_size = Vector2(380.0, 0.0)
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.055, 0.045, 0.95)
	sb.border_color = Color(0.76, 0.58, 0.26, 0.9)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(5)
	sb.set_content_margin_all(12)
	add_theme_stylebox_override("panel", sb)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 6)
	add_child(col)
	_title = _label(col, 17, Color(1.0, 0.9, 0.62))
	_state = _label(col, 12, Color(0.86, 0.82, 0.72))
	for k: String in ["will", "fear", "grudge"]:
		var row := HBoxContainer.new()
		col.add_child(row)
		var l := _label(row, 12, Color(0.86, 0.82, 0.72))
		l.text = k.capitalize()
		l.custom_minimum_size = Vector2(60.0, 0.0)
		var bar := ProgressBar.new()
		bar.max_value = 100.0
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(260.0, 12.0)
		var fill := StyleBoxFlat.new()
		fill.bg_color = {"will": Color(0.42, 0.62, 0.86), "fear": Color(0.86, 0.66, 0.22), "grudge": Color(0.78, 0.22, 0.16)}[k]
		bar.add_theme_stylebox_override("fill", fill)
		row.add_child(bar)
		_bars[k] = bar
	_told = _label(col, 12, Color(0.95, 0.92, 0.84))
	_told.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_told.custom_minimum_size = Vector2(360.0, 0.0)
	_ransom = _label(col, 12, Color(0.86, 0.82, 0.72))
	var grid := GridContainer.new()
	grid.columns = 3
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	col.add_child(grid)
	for b: Array in [["question", "Question"], ["threaten", "Threaten"], ["ransom", "Ask a ransom"], ["recruit", "Offer a place"], ["search", "Search"], ["release", "Let go"]]:
		var btn := Button.new()
		btn.text = str(b[1])
		btn.custom_minimum_size = Vector2(116.0, 28.0)
		btn.pressed.connect(_do.bind(str(b[0])))
		grid.add_child(btn)
		_buttons[str(b[0])] = btn
	var close := Button.new()
	close.text = "Close"
	close.pressed.connect(func(): visible = false)
	col.add_child(close)


func _label(parent: Control, size: int, c: Color) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	parent.add_child(l)
	return l


## shown for a captive, `p_by` the one of the party dealing with him
func open(p_rec: Dictionary, p_by: Node3D) -> void:
	rec = p_rec
	by = p_by
	visible = true
	refresh()


func refresh() -> void:
	if rec.is_empty() or captives == null:
		return
	var m: Node3D = rec["m"]
	if not (captives.get("captives") as Dictionary).has(m):
		visible = false
		return
	var r: Dictionary = (captives.get("restraints") as Dictionary).get(str(rec["restraint"]), {})
	var kind := str(r.get("kind", ""))
	_title.text = "%s  ·  %s" % [str(rec["who"]), str(captives.call("people_name", str(rec["faction"])))]
	_state.text = "%s, %s" % ["Tied to the prisoner pole" if kind == "pole" else ("Locked in the cage" if kind == "cage" else "Locked in the cell"), "awake" if bool(rec["awake"]) else "out cold"]
	for k: String in _bars:
		(_bars[k] as ProgressBar).value = float(rec[k])
	var told: Array = rec["told"]
	_told.text = "He has told nothing." if told.is_empty() else "He has told:\n" + "\n".join(told.map(func(s: Variant) -> String: return "  · " + str(s)))
	var rs: Dictionary = rec["ransom"]
	_ransom.text = {"": "His people would pay %d silver" % int(rs["amount"]), "sent": "Word has gone for %d silver" % int(rs["amount"]),
		"coming": "Their messenger is on his way", "paid": "Paid", "refused": "His people will not pay"}.get(str(rs["state"]), "")
	_ransom.text += "  ·  he would join you: %d in 100" % int(round(float(captives.call("recruit_chance", rec)) * 100.0)) if bool(rec["awake"]) else ""
	var awake := bool(rec["awake"])
	for k2: String in ["question", "threaten", "recruit"]:
		(_buttons[k2] as Button).disabled = not awake
	(_buttons["ransom"] as Button).disabled = not awake or str(rs["state"]) != ""


func _do(what: String) -> void:
	if rec.is_empty() or captives == null:
		return
	var m: Node3D = rec["m"]
	match what:
		"question":
			captives.call("question", m, by, false)
		"threaten":
			captives.call("question", m, by, true)
		"ransom":
			captives.call("ask_ransom", m, by)
		"recruit":
			captives.call("recruit", m, by)
		"search":
			var bid := str(captives.call("body_thing", m))
			var things: Dictionary = party.get("things") if party != null else {}
			if things.has(bid) and party != null and (things[bid] as Dictionary).has("inv"):
				party.emit_signal("store_opened", things[bid], by)
		"release":
			captives.call("release", m)
	refresh()


func _process(_dt: float) -> void:
	if visible:
		refresh()
		var vp := get_viewport().get_visible_rect().size
		position = Vector2(vp.x - size.x - 16.0, 70.0)
