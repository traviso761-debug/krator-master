extends CanvasLayer
## The party's screens over the world: the status window bottom left with the picture of who is selected and the
## Equipment and Inventory buttons; the row of the party's portraits bottom middle (a click selects); the inventory and
## equipment screens; a chest's inventory beside the character's; the tooltip that says what a click would do; and the
## line that says why something was refused.
##   var hud := preload("res://krator/party/party_hud.gd").new(); hud.party = party; add_child(hud)

const KItems := preload("res://krator/items/kitems.gd")
const KItemThumbs := preload("res://krator/items/item_thumbs.gd")
const InventoryWindow := preload("res://krator/items/inventory_window.gd")
const EquipmentWindow := preload("res://krator/items/equipment_window.gd")

class DragBox extends Control:
	## the box dragged over the world to select by: white inside a black edge, so it shows on any ground
	var rect := Rect2()

	func _draw() -> void:
		if rect.size.length() < 2.0:
			return
		var r := rect.abs()
		draw_rect(r, Color(1, 1, 1, 0.10), true)
		draw_rect(r.grow(1.0), Color(0, 0, 0, 0.9), false, 1.0)
		draw_rect(r, Color(1, 1, 1, 0.95), false, 1.0)
		draw_rect(r.grow(-1.0), Color(0, 0, 0, 0.6), false, 1.0)


class DropCatcher extends Control:
	## the world behind the screens: a thing dragged off a screen and let go over it is put on the ground
	var on_drop: Callable = Callable()

	func _can_drop_data(_at: Vector2, data: Variant) -> bool:
		return data is Dictionary and bool((data as Dictionary).get("krator_item", false))

	func _drop_data(_at: Vector2, data: Variant) -> void:
		if on_drop.is_valid():
			on_drop.call(data as Dictionary)


var party: Node3D = null
var drag_box: Control
var catcher: Control
var status: KratorSelectionStatus
var thumbs: Node
var inv_win: PanelContainer
var eq_win: PanelContainer
var store_win: PanelContainer
var row: HBoxContainer
var tip: PanelContainer
var tip_lbl: Label
var toast: Label
var hint: Label
var cross: Label
var _toast_t := 0.0
var _status_t := 0.0
var _shown: Node3D = null
var _store: Dictionary = {}
var _row_for: Array = []
var inspected_data: Dictionary = {}   # pinned world object / NPC info card from left-click inspection in Party Mode
var abilities: PanelContainer = null   # the ability bar (krator/party/ability_bar.gd): shown once a fight is set (set_combat)

signal store_closed(t: Dictionary)


func _ready() -> void:
	layer = 20
	thumbs = KItemThumbs.new()
	add_child(thumbs)
	drag_box = DragBox.new()
	drag_box.name = "DragBox"
	drag_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	drag_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(drag_box)
	catcher = DropCatcher.new()
	catcher.name = "World"
	catcher.set_anchors_preset(Control.PRESET_FULL_RECT)
	catcher.mouse_filter = Control.MOUSE_FILTER_PASS        # clicks go on to the world
	catcher.set("on_drop", drop_to_world)
	add_child(catcher)
	status = KratorSelectionStatus.new()
	add_child(status)
	status.closed.connect(func(): clear_inspected())
	status.equipment_requested.connect(func(): toggle_equipment())
	status.citizen_selected.connect(func(i: int):
		clear_inspected()
		party.call("select_index", i))
	status.inventory_requested.connect(func(): toggle_inventory())
	inv_win = InventoryWindow.new()
	inv_win.set("thumbs", thumbs)
	inv_win.visible = false
	add_child(inv_win)
	inv_win.connect("refused", say)
	eq_win = EquipmentWindow.new()
	eq_win.set("thumbs", thumbs)
	eq_win.visible = false
	add_child(eq_win)
	eq_win.connect("refused", say)
	store_win = InventoryWindow.new()
	store_win.name = "StoreWindow"
	store_win.set("thumbs", thumbs)
	store_win.visible = false
	add_child(store_win)
	store_win.connect("refused", say)
	# two inventories open side by side: a double click on a thing in one sends it across to the other
	inv_win.set("other_inv", func() -> RefCounted: return (store_win.get("inv") as RefCounted) if store_win.visible else null)
	store_win.set("other_inv", func() -> RefCounted: return (inv_win.get("inv") as RefCounted) if inv_win.visible else null)
	row = HBoxContainer.new()
	row.name = "PartyRow"
	row.add_theme_constant_override("separation", 6)
	add_child(row)
	tip = PanelContainer.new()
	tip.visible = false
	tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tsb := StyleBoxFlat.new()
	tsb.bg_color = Color(0.06, 0.05, 0.04, 0.92)
	tsb.border_color = Color(0.76, 0.58, 0.26, 0.9)
	tsb.set_border_width_all(1)
	tsb.set_corner_radius_all(4)
	tsb.set_content_margin_all(6)
	tip.add_theme_stylebox_override("panel", tsb)
	add_child(tip)
	tip_lbl = Label.new()
	tip_lbl.add_theme_font_size_override("font_size", 12)
	tip_lbl.add_theme_color_override("font_color", Color(0.98, 0.93, 0.80))
	tip.add_child(tip_lbl)
	toast = Label.new()
	toast.add_theme_font_size_override("font_size", 15)
	toast.add_theme_color_override("font_color", Color(1.0, 0.90, 0.62))
	toast.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	toast.add_theme_constant_override("outline_size", 5)
	toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(toast)
	hint = Label.new()
	hint.add_theme_font_size_override("font_size", 11)
	hint.add_theme_color_override("font_color", Color(0.86, 0.82, 0.72, 0.9))
	hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
	hint.add_theme_constant_override("outline_size", 4)
	hint.position = Vector2(12.0, 10.0)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint.text = "Left click: select a character, or send the selected to a thing  ·  Right click: go there, or haul a thing (again to put it down)\nShift click: add  ·  Ctrl click: add or take out  ·  Drag a box: select all in it  ·  Tab: next  ·  F: first person  ·  I inventory  ·  E equipment  ·  Esc: close"
	add_child(hint)
	cross = Label.new()
	cross.text = "+"
	cross.add_theme_font_size_override("font_size", 20)
	cross.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	cross.add_theme_constant_override("outline_size", 4)
	cross.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cross.visible = false
	add_child(cross)
	if party != null:
		party.connect("selection_changed", _on_selection)
		party.connect("message", say)
		party.connect("store_opened", _on_store)
		if party.has_signal("portrait_made"):
			party.connect("portrait_made", refresh_portrait)
		_on_selection()


## a thing let go over the world: out of the leader's own inventory it goes on the ground at her feet; out of a chest
## it stays in the chest (she has to take it first)
func drop_to_world(d: Dictionary) -> String:
	var m: Node3D = party.call("leader")
	if m == null or d["inv"] != m.get("inv"):
		say("Take it first.")
		return ""
	return str(party.call("drop_item", m, str(d["where"]), int(d["index"]), str(d["slot"])))


func say(text: String) -> void:
	if text == "":
		return
	toast.text = text
	_toast_t = 3.2


## a member's portrait made (krator/kportrait.gd): its button's picture
func refresh_portrait(m: Node3D) -> void:
	var i := _row_for.find(m)
	var kids := row.get_children().filter(func(c: Node) -> bool: return not c.is_queued_for_deletion())
	if i < 0 or i >= kids.size():
		return
	var tr := (kids[i] as Node).get_node_or_null("Picture") as TextureRect
	if tr != null:
		tr.texture = m.get("portrait") as Texture2D


func _portrait_button(m: Node3D) -> Button:
	var b := Button.new()
	b.custom_minimum_size = Vector2(70.0, 92.0)
	b.focus_mode = Control.FOCUS_NONE
	b.clip_contents = true
	b.tooltip_text = "%s\n%s" % [str(m.get("who")), str(m.get("subtitle"))]
	var tr := TextureRect.new()
	tr.name = "Picture"
	tr.texture = m.get("portrait") as Texture2D
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	tr.offset_left = 3.0
	tr.offset_top = 3.0
	tr.offset_right = -3.0
	tr.offset_bottom = -22.0
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(tr)
	var nl := Label.new()
	nl.name = "Name"
	nl.text = str(m.get("who"))
	nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nl.clip_text = true
	nl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	# (a long name, "The Bus Wizard", in a smaller hand rather than cut at both ends)
	var fs := 11
	var fnt := nl.get_theme_default_font()
	while fs > 8 and fnt != null and fnt.get_string_size(nl.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > b.custom_minimum_size.x - 6.0:
		fs -= 1
	nl.add_theme_font_size_override("font_size", fs)
	nl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	nl.offset_top = -20.0
	nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(nl)
	var bar := ProgressBar.new()
	bar.name = "Load"
	bar.show_percentage = false
	bar.max_value = 1.0
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -24.0
	bar.offset_bottom = -20.0
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(bar)
	b.gui_input.connect(func(ev: InputEvent):
		var mb := ev as InputEventMouseButton
		if mb != null and mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
			inspected_data = {}
			if mb.ctrl_pressed and not mb.shift_pressed:
				party.call("toggle", m)
			else:
				party.call("select", m, mb.shift_pressed))
	return b


## the fight this HUD shows the ability bar for: the leader's guards, strikes and arms, as icons
func set_combat(c: Node) -> void:
	if abilities == null:
		abilities = preload("res://krator/party/ability_bar.gd").new()
		add_child(abilities)
		abilities.connect("said", say)
	abilities.set("combat", c)
	abilities.set("member", party.call("leader") if party != null else null)


func _on_selection() -> void:
	if abilities != null:
		abilities.set("member", party.call("leader"))
	var ms: Array = party.get("members")
	if _row_for != ms:
		for c in row.get_children():
			c.queue_free()
		_row_for = ms.duplicate()
		for m_v: Variant in ms:
			row.add_child(_portrait_button(m_v as Node3D))
	var sel: Array = party.get("selected")
	var i := 0
	for c in row.get_children():
		if c.is_queued_for_deletion():
			continue
		var on: bool = i < ms.size() and sel.has(ms[i])
		var lead: bool = i < ms.size() and party.call("leader") == ms[i]
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.10, 0.09, 0.07, 0.95)
		sb.border_color = Color(1, 1, 1) if lead else (Color(0.95, 0.80, 0.42) if on else Color(0.36, 0.28, 0.18))
		sb.set_border_width_all(3 if lead else (2 if on else 1))
		sb.set_corner_radius_all(5)
		(c as Button).add_theme_stylebox_override("normal", sb)
		(c as Button).add_theme_stylebox_override("hover", sb)
		(c as Button).add_theme_stylebox_override("pressed", sb)
		i += 1
	# the screens follow who is selected
	var lead_m: Node3D = party.call("leader")
	if lead_m != _shown:
		_shown = lead_m
		inspected_data = {}
		if lead_m != null:
			inv_win.call("bind", lead_m.get("inv"), str(lead_m.get("who")))
			eq_win.call("bind", lead_m.get("inv"), str(lead_m.get("who")))
	_refresh_status()


func set_inspected(data: Dictionary) -> void:
	inspected_data = data
	if inspected_data.is_empty():
		_refresh_status()
	else:
		status.show_status(inspected_data)


func clear_inspected() -> bool:
	if inspected_data.is_empty():
		return false
	inspected_data = {}
	_refresh_status()
	return true


func has_inspected() -> bool:
	return not inspected_data.is_empty()


func _refresh_status() -> void:
	if not inspected_data.is_empty():
		status.show_status(inspected_data)
		return
	var m: Node3D = party.call("leader") if party != null else null
	if m == null:
		status.clear_selection()
		return
	var data: Dictionary = (m.call("status") as Dictionary).duplicate()
	# the fight's half (its skills, health, limbs, condition, kit) and the party as its household
	var cb: Node = abilities.get("combat") if abilities != null else null
	if cb != null:
		data.merge(cb.call("status_of", m) as Dictionary, true)
	var ms: Array = party.get("members")
	var ties: Array = []
	for i in ms.size():
		var o := ms[i] as Node3D
		if o == m:
			continue
		var kin := "Twin" if str(m.get("who")) in ["Kira", "Kiri"] and str(o.get("who")) in ["Kira", "Kiri"] else "Comrade"
		ties.append({"idx": i, "name": str(o.get("who")), "role": str((o.get("preset") as Dictionary).get("subtitle", "")) if o.get("preset") is Dictionary else "",
			"label": kin, "affinity": 80.0 if kin == "Twin" else 50.0})
	data["household_summary"] = "The party · %d strong%s" % [ms.size(), "  ·  leads" if ms.find(m) == 0 else ""]
	data["social_ties"] = ties
	status.show_status(data)


func toggle_inventory(on: Variant = null) -> void:
	inv_win.visible = (not inv_win.visible) if on == null else bool(on)
	if inv_win.visible:
		inv_win.call("refresh")
	_place_windows()


func toggle_equipment(on: Variant = null) -> void:
	eq_win.visible = (not eq_win.visible) if on == null else bool(on)
	if eq_win.visible:
		# the things slid onto the body come from the inventory screen: it opens with it
		eq_win.call("refresh")
		inv_win.visible = true
		inv_win.call("refresh")
	_place_windows()


func close_all() -> bool:
	var any := inv_win.visible or eq_win.visible or store_win.visible or not inspected_data.is_empty()
	if not inspected_data.is_empty():
		inspected_data = {}
		_refresh_status()
	var had_store := store_win.visible
	var prev_store := _store
	inv_win.visible = false
	eq_win.visible = false
	store_win.visible = false
	_store = {}
	if had_store:
		store_closed.emit(prev_store)
	return any


func close_store() -> bool:
	if not store_win.visible:
		return false
	var prev_store := _store
	store_win.visible = false
	_store = {}
	store_closed.emit(prev_store)
	return true


func open_store(t: Dictionary, m: Node3D = null) -> void:
	if store_win.visible and not _store.is_empty() and str(_store.get("id", "")) != str(t.get("id", "")):
		store_closed.emit(_store)
	_store = t
	if m != null and party != null:
		party.call("select", m)
	store_win.call("bind", t["inv"], str(t["label"]))
	store_win.visible = true
	inv_win.visible = true
	inv_win.call("refresh")
	_place_windows()


func _on_store(t: Dictionary, m: Node3D) -> void:
	open_store(t, m)


func windows_open() -> bool:
	return inv_win.visible or eq_win.visible or store_win.visible


func _place_windows() -> void:
	var vs := get_viewport().get_visible_rect().size
	for w: Control in [inv_win, eq_win, store_win]:
		w.reset_size()
	var x := vs.x - 16.0
	var y := 70.0
	if inv_win.visible:
		x -= inv_win.size.x
		inv_win.position = Vector2(x, y)
		x -= 10.0
	if eq_win.visible:
		eq_win.position = Vector2(x - eq_win.size.x, y)
		x -= eq_win.size.x + 10.0
	if store_win.visible:
		store_win.position = Vector2(vs.x - 16.0 - store_win.size.x, y + (inv_win.size.y + 10.0 if inv_win.visible else 0.0))


## the selection box as it is dragged (an empty one clears it)
func set_box(rect: Rect2) -> void:
	drag_box.set("rect", rect)
	drag_box.queue_redraw()


func set_hover(text: String, at: Vector2) -> void:
	tip.visible = text != ""
	if text != "":
		tip_lbl.text = text
		tip.reset_size()
		var vs := get_viewport().get_visible_rect().size
		tip.position = Vector2(clampf(at.x + 18.0, 4.0, vs.x - tip.size.x - 4.0), clampf(at.y + 18.0, 4.0, vs.y - tip.size.y - 4.0))


func _process(dt: float) -> void:
	var vs := get_viewport().get_visible_rect().size
	row.reset_size()
	row.position = Vector2((vs.x - row.size.x) * 0.5, vs.y - row.size.y - 10.0)
	toast.size = Vector2(vs.x, 24.0)
	toast.position = Vector2(0.0, vs.y * 0.16)
	_toast_t = maxf(0.0, _toast_t - dt)
	toast.modulate.a = clampf(_toast_t, 0.0, 1.0)
	cross.visible = party != null and bool(party.get("first_person"))
	cross.position = vs * 0.5 - Vector2(6.0, 14.0)
	if abilities != null:
		abilities.reset_size()
		abilities.position = Vector2(vs.x - abilities.size.x - 12.0, vs.y - abilities.size.y - 12.0)
	_status_t -= dt
	if _status_t <= 0.0 and party != null:
		_status_t = 0.25
		_refresh_status()
		var ms: Array = party.get("members")
		var i := 0
		for c in row.get_children():
			if i < ms.size() and not c.is_queued_for_deletion():
				var inv: RefCounted = (ms[i] as Node3D).get("inv")
				var bar := c.get_node_or_null("Load") as ProgressBar
				if bar != null:
					bar.value = clampf(float(inv.call("burden")), 0.0, 1.0)
					bar.modulate = Color(1.0, 0.45, 0.4) if bool(inv.call("encumbered")) else Color(0.8, 0.9, 0.6)
			i += 1
	if windows_open():
		_place_windows()
