extends PanelContainer
## The inventory screen: what someone carries as a grid of pictures, one thing a place, like things stacked. Two pages:
## the places about the body (more of them with strength) and, when a pack is worn, the pack's own page. Any
## KInventory can be shown: the player's, a party member's, an NPC's, a chest's.
##   var win := preload("res://krator/items/inventory_window.gd").new()
##   win.thumbs = <KItemThumbs>; win.bind(inv, "Kira")
## Drag a thing to another place, to the other page's tab, to another window, or onto the equipment screen.

const KItems := preload("res://krator/items/kitems.gd")
const Slot := preload("res://krator/items/item_slot.gd")
const COLS := 8

signal closed()
signal refused(why: String)

var inv: RefCounted = null
var thumbs: Node = null
var owner_name := ""
var read_only := false
var other_inv: Callable = Callable()       # -> the KInventory open beside this one (a double click sends a thing across), or null
var on_use: Callable = Callable()          # (id) -> bool: what the host does with a thing on a double or a right click (item_slot.gd)
var wears := true                          # false: nobody to dress here (a chest, a visitor with no equipment screen); only the notes change
var heading := ""                          # the title in full, instead of "<name> · inventory"
var note := ""                             # the line at the foot, instead of its own
var weighs := true                         # false: a chest, whose load nobody feels
var page_name := "body"
var slots: Array = []
var _title: Label
var _load_lbl: Label
var _load_bar: ProgressBar
var _tab_body: Button
var _tab_pack: Button
var _grid: GridContainer
var _note: Label


func _init() -> void:
	name = "InventoryWindow"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.082, 0.071, 0.054, 0.96)
	sb.border_color = Color(0.76, 0.58, 0.26, 0.92)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(10)
	add_theme_stylebox_override("panel", sb)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	_title = Label.new()
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title.add_theme_font_size_override("font_size", 15)
	_title.add_theme_color_override("font_color", Color(0.98, 0.93, 0.80))
	head.add_child(_title)
	var x := Button.new()
	x.text = "×"
	x.focus_mode = Control.FOCUS_NONE
	x.pressed.connect(func():
		visible = false
		closed.emit())
	head.add_child(x)
	_load_lbl = Label.new()
	_load_lbl.add_theme_font_size_override("font_size", 11)
	_load_lbl.add_theme_color_override("font_color", Color(0.86, 0.80, 0.68))
	v.add_child(_load_lbl)
	_load_bar = ProgressBar.new()
	_load_bar.custom_minimum_size = Vector2(0.0, 10.0)
	_load_bar.show_percentage = false
	_load_bar.max_value = 2.0
	v.add_child(_load_bar)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	v.add_child(tabs)
	_tab_body = _tab("body")
	tabs.add_child(_tab_body)
	_tab_pack = _tab("pack")
	tabs.add_child(_tab_pack)
	_grid = GridContainer.new()
	_grid.columns = COLS
	_grid.add_theme_constant_override("h_separation", 3)
	_grid.add_theme_constant_override("v_separation", 3)
	v.add_child(_grid)
	_note = Label.new()
	_note.add_theme_font_size_override("font_size", 10)
	_note.add_theme_color_override("font_color", Color(0.70, 0.63, 0.50))
	_note.text = "Drag to move  ·  double click to wear or wield  ·  drag onto the body to equip"
	v.add_child(_note)


## a page's tab: a click shows the page; a thing dropped on it goes to that page
func _tab(pg: String) -> Button:
	var b := Button.new()
	b.name = "Tab_" + pg
	b.toggle_mode = true
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 12)
	b.pressed.connect(func(): show_page(pg))
	b.set_drag_forwarding(Callable(),
		func(_at: Vector2, data: Variant) -> bool: return data is Dictionary and bool((data as Dictionary).get("krator_item", false)) and (data as Dictionary)["inv"] == inv,
		func(_at: Vector2, data: Variant) -> void: drop_on_page(pg, data as Dictionary))
	return b


func bind(p_inv: RefCounted, p_name: String) -> void:
	if inv != null and inv.changed.is_connected(refresh):
		inv.changed.disconnect(refresh)
	inv = p_inv
	owner_name = p_name
	if inv != null:
		inv.changed.connect(refresh)
	if page_name == "pack" and (inv == null or inv.pack.is_empty()):
		page_name = "body"
	refresh()


func show_page(pg: String) -> void:
	page_name = pg if (pg == "body" or (inv != null and not inv.pack.is_empty())) else "body"
	refresh()


## a thing dropped on a page's tab: from the other page, or off the body, to the first free place of that page
func drop_on_page(pg: String, d: Dictionary) -> bool:
	var res: Dictionary = {"ok": false, "why": "No free place there."}
	var to_pg: Array = inv.call("page", pg)
	var free_i := to_pg.find(null)
	if free_i >= 0:
		if str(d["where"]) == "worn":
			res = inv.call("unequip", str(d["slot"]), pg, free_i)
		else:
			res = inv.call("move", str(d["where"]), int(d["index"]), pg, free_i)
	if not bool(res["ok"]):
		refused.emit(str(res["why"]))
	refresh()
	return bool(res["ok"])


func refresh() -> void:
	if inv == null:
		return
	_title.text = heading if heading != "" else "%s  ·  inventory" % owner_name
	_note.visible = not read_only or note != ""
	var across: bool = other_inv.is_valid() and other_inv.call() != null and other_inv.call() != inv
	_note.text = ("Drag to move  ·  double click to hand it across  ·  right click to wear or wield" if across
		else "Drag to move  ·  double click to wear or wield  ·  drag onto the body to equip")
	if not wears:
		_note.text = "Drag to move  ·  double click to hand it across" if across else "Drag to move  ·  drag it off the page to put it down"
	if note != "":
		_note.text = note
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if note != "" else TextServer.AUTOWRAP_OFF      # (a line of the owner's own may be long: the window stays as wide as its places)
	_load_lbl.visible = weighs
	_load_bar.visible = weighs
	var load: float = inv.call("load_kg")
	var cap: float = inv.call("cap_kg")
	var gross: float = inv.call("gross_kg")
	var over := load > cap
	_load_lbl.text = "Carrying %.1f of %.0f kg%s%s" % [load, cap,
		("  (%.1f kg before the pack's help)" % gross) if gross - load > 0.05 else "",
		("  ·  overloaded: %d %% of the pace" % int(round(float(inv.call("speed")) * 100.0))) if over else ""]
	_load_lbl.add_theme_color_override("font_color", Color(0.98, 0.52, 0.44) if over else Color(0.86, 0.80, 0.68))
	_load_bar.value = clampf(load / cap, 0.0, 2.0)
	_load_bar.modulate = Color(1.0, 0.45, 0.4) if over else Color(0.8, 0.9, 0.6)
	var has_pack: bool = not inv.pack.is_empty()
	var body_n: int = inv.body.size()
	_tab_body.text = ("About the body  %d / %d" if weighs else "%d of %d places") % [body_n - int(inv.call("free_places", "body")), body_n]
	_tab_pack.visible = has_pack
	if has_pack:
		var pk: Dictionary = inv.call("pack_spec")
		_tab_pack.text = "%s  %d / %d   −%d %%" % [KItems.label(str(inv.worn.get("back", ""))).left(28), inv.pack.size() - int(inv.call("free_places", "pack")), inv.pack.size(), int(round(float(pk.get("reduce", 0.0)) * 100.0))]
	elif page_name == "pack":
		page_name = "body"
	_tab_body.button_pressed = page_name == "body"
	_tab_pack.button_pressed = page_name == "pack"
	var pg: Array = inv.call("page", page_name)
	while slots.size() < pg.size():
		var s := Slot.new()
		s.thumbs = thumbs
		s.on_refused = func(why: String): refused.emit(why)
		_grid.add_child(s)
		slots.append(s)
	for i in range(slots.size()):
		var sl: Control = slots[i]
		sl.visible = i < pg.size()
		sl.set("inv", inv)
		sl.set("where", page_name)
		sl.set("index", i)
		sl.set("read_only", read_only)
		sl.set("other", other_inv)
		sl.set("on_use", on_use)
		sl.queue_redraw()
	reset_size()
