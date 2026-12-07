extends CanvasLayer
## The party yard's actions as buttons (the owner, 2026-12-06: nothing reachable only by a hidden key): top right under
## the clock, collapsible. One button for each key the yard takes (the label names the key), each calling the same
## function the key calls (party_yard.gd act_*, raid, toggle_clock); the staged views (party_yard.gd DEMOS, as
## --demo=<name>) in a list with Run, which opens the yard again with that demo live; Spawn houses while none stand,
## and a line that says why a house is missing.
##   var p := preload("res://krator/party/yard_actions_panel.gd").new(); p.yard = yard; yard.add_child(p)

var yard: Node3D = null
var panel: PanelContainer
var body: VBoxContainer
var title: Button
var demo_btn: OptionButton
var houses_btn: Button
var houses_lbl: Label
var buttons: Dictionary = {}               # label -> Button (a test presses them)
var _open := true                          # the player's choice; the body also folds while the item windows are open
var _folded_for_windows := false


func _ready() -> void:
	layer = 24                             # over the party's HUD (20), as the spawn panel is
	panel = PanelContainer.new()
	panel.name = "YardActions"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.06, 0.05, 0.92)
	sb.border_color = Color(0.62, 0.48, 0.26)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.content_margin_left = 8.0
	sb.content_margin_right = 8.0
	sb.content_margin_top = 6.0
	sb.content_margin_bottom = 6.0
	panel.add_theme_stylebox_override("panel", sb)
	# top right, under the clock's row; it folds while the inventory and equipment windows (also on the right) are open
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -262.0
	panel.offset_right = -14.0
	panel.offset_top = 56.0
	panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	panel.add_child(v)
	title = Button.new()
	title.text = "Actions  ▾"
	title.flat = true
	title.alignment = HORIZONTAL_ALIGNMENT_LEFT
	title.focus_mode = Control.FOCUS_NONE
	title.add_theme_color_override("font_color", Color("#ffe08a"))
	title.add_theme_color_override("font_hover_color", Color("#fff6d6"))
	title.tooltip_text = "Every key of the yard as a button, and the staged demos"
	v.add_child(title)
	title.pressed.connect(func() -> void:
		_open = not _open
		_fit())
	body = VBoxContainer.new()
	body.add_theme_constant_override("separation", 4)
	v.add_child(body)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 3)
	body.add_child(grid)
	for a: Array in _actions():
		var b := Button.new()
		b.text = "%s [%s]" % [a[0], a[1]]
		b.tooltip_text = str(a[2])
		b.focus_mode = Control.FOCUS_NONE
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.add_theme_font_size_override("font_size", 12)
		b.pressed.connect(a[3] as Callable)
		grid.add_child(b)
		buttons[str(a[0])] = b
	var cap := Label.new()
	cap.text = "1-9 / the portraits: select  ·  shift adds"
	cap.add_theme_font_size_override("font_size", 10)
	cap.add_theme_color_override("font_color", Color(0.86, 0.82, 0.72, 0.85))
	body.add_child(cap)
	var dl := Label.new()
	dl.text = "Demo (--demo=)"
	dl.add_theme_font_size_override("font_size", 11)
	dl.add_theme_color_override("font_color", Color("#ffe08a"))
	body.add_child(dl)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	body.add_child(row)
	demo_btn = OptionButton.new()
	demo_btn.focus_mode = Control.FOCUS_NONE
	demo_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	demo_btn.add_theme_font_size_override("font_size", 12)
	for d_v: Variant in yard.call("demo_names"):
		demo_btn.add_item(str(d_v))
	row.add_child(demo_btn)
	var run := Button.new()
	run.text = "Run"
	run.focus_mode = Control.FOCUS_NONE
	run.tooltip_text = "Open the yard again with this demo staged live (as --demo=<name> would, without the picture)"
	run.pressed.connect(func() -> void:
		if demo_btn.selected >= 0:
			yard.call("run_demo_live", demo_btn.get_item_text(demo_btn.selected)))
	row.add_child(run)
	buttons["Run"] = run
	houses_btn = Button.new()
	houses_btn.text = "Spawn houses"
	houses_btn.focus_mode = Control.FOCUS_NONE
	houses_btn.tooltip_text = "The three destructible kit houses in the south of the yard"
	houses_btn.pressed.connect(func() -> void:
		yard.call("houses")
		refresh())
	body.add_child(houses_btn)
	buttons["Spawn houses"] = houses_btn
	houses_lbl = Label.new()
	houses_lbl.add_theme_font_size_override("font_size", 11)
	houses_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	houses_lbl.custom_minimum_size = Vector2(220.0, 0.0)
	body.add_child(houses_lbl)
	refresh()


## [label, key, what it does, the call]: each the function the yard's key calls
func _actions() -> Array:
	return [
		["Raid", "H", "Three fell-gang raiders come in at the gate", func() -> void: yard.call("raid")],
		["First person", "F", "Walk the selected by hand, from her own eyes (Esc or F back)", func() -> void: yard.call("act_first_person")],
		["Parry", "Q", "The leader parries the blow coming (the key works from her own eyes)", func() -> void: yard.call("act_defend", "parry")],
		["Dodge", "C", "The leader dodges the blow coming (the key works from her own eyes)", func() -> void: yard.call("act_defend", "dodge")],
		["Aim at", "Z", "What part the selected go for: the next in the cycle", func() -> void: yard.call("act_cycle_aim")],
		["Warhead", "X", "The launcher's next warhead", func() -> void: yard.call("act_next_warhead")],
		["Inventory", "I", "The leader's inventory", func() -> void: yard.call("act_inventory")],
		["Equipment", "E", "The leader's equipment", func() -> void: yard.call("act_equipment")],
		["Next", "Tab", "Select the next member", func() -> void: yard.call("act_next_member")],
		["Put down", "G", "Put down what the leader hauls", func() -> void: yard.call("act_put_down")],
		["Clock", "Space", "Stop the clock (orders wait), or start it", func() -> void: yard.call("toggle_clock")],
		["Back", "Esc", "Close what is open; with nothing open, back to the gallery", func() -> void: yard.call("act_back")],
	]


## the houses' button and line as the yard has them now
func refresh() -> void:
	if yard == null or houses_btn == null:
		return
	houses_btn.visible = yard.get("houses_dw") == null
	var note := str(yard.call("houses_note"))
	houses_lbl.text = note
	houses_lbl.visible = note != ""
	var bad := not (yard.get("houses_missing") as Array).is_empty()
	houses_lbl.add_theme_color_override("font_color", Color(1.0, 0.55, 0.45) if bad else Color(0.80, 0.90, 0.72))
	_fit()


func _fit() -> void:
	body.visible = _open and not _folded_for_windows
	title.text = "Actions  ▾" if body.visible else "Actions  ▸"
	panel.reset_size()


func _process(_dt: float) -> void:
	var hud: Node = yard.get("hud") if yard != null else null
	var fold := hud != null and bool(hud.call("windows_open"))
	if fold != _folded_for_windows:
		_folded_for_windows = fold
		_fit()
