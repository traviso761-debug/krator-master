extends PanelContainer
## The equipment screen: a plain figure with a place at each part of the body. Things are slid onto it from the
## inventory screen and off it again; what the carrier is too weak to wield is refused with the reason.
##   var win := preload("res://krator/items/equipment_window.gd").new()
##   win.thumbs = <KItemThumbs>; win.bind(inv, "Kira", {"strength": 71})

const KItems := preload("res://krator/items/kitems.gd")
const Slot := preload("res://krator/items/item_slot.gd")

signal closed()
signal refused(why: String)

## where each place stands on the figure (the figure's box is 300 x 400), and the point of the body it belongs to
const PLACES := {
	"head": [Vector2(122, 4), Vector2(150, 44)],
	"back": [Vector2(232, 30), Vector2(170, 110)],
	"torso": [Vector2(122, 104), Vector2(150, 132)],
	"gloves": [Vector2(12, 96), Vector2(88, 200)],
	"hand_r": [Vector2(12, 196), Vector2(84, 214)],
	"hand_l": [Vector2(232, 196), Vector2(216, 214)],
	"legs": [Vector2(122, 232), Vector2(150, 270)],
	"feet": [Vector2(122, 338), Vector2(150, 384)],
}


class Figure extends Control:
	## the plain body the places stand on
	func _draw() -> void:
		var ink := Color(0.30, 0.25, 0.18, 0.95)
		var fill := Color(0.16, 0.14, 0.11, 0.95)
		var cx := 150.0
		# legs, arms, torso, neck, head: back to front
		for sx: float in [-1.0, 1.0]:
			var leg := PackedVector2Array([Vector2(cx + sx * 4, 214), Vector2(cx + sx * 40, 214), Vector2(cx + sx * 34, 300), Vector2(cx + sx * 30, 380), Vector2(cx + sx * 40, 394), Vector2(cx + sx * 10, 394), Vector2(cx + sx * 12, 300)])
			draw_colored_polygon(leg, fill)
			draw_polyline(leg + PackedVector2Array([leg[0]]), ink, 2.0, true)
			var arm := PackedVector2Array([Vector2(cx + sx * 46, 78), Vector2(cx + sx * 64, 90), Vector2(cx + sx * 72, 160), Vector2(cx + sx * 74, 216), Vector2(cx + sx * 60, 222), Vector2(cx + sx * 54, 160), Vector2(cx + sx * 44, 110)])
			draw_colored_polygon(arm, fill)
			draw_polyline(arm + PackedVector2Array([arm[0]]), ink, 2.0, true)
		var torso := PackedVector2Array([Vector2(cx - 48, 76), Vector2(cx + 48, 76), Vector2(cx + 38, 150), Vector2(cx + 42, 218), Vector2(cx - 42, 218), Vector2(cx - 38, 150)])
		draw_colored_polygon(torso, fill)
		draw_polyline(torso + PackedVector2Array([torso[0]]), ink, 2.0, true)
		draw_rect(Rect2(cx - 9, 62, 18, 16), fill, true)
		draw_circle(Vector2(cx, 42), 24.0, fill)
		draw_arc(Vector2(cx, 42), 24.0, 0.0, TAU, 40, ink, 2.0, true)
		# a thin line from each place to the part it dresses
		for key: String in PLACES:
			var row: Array = PLACES[key]
			var c: Vector2 = (row[0] as Vector2) + Vector2(28, 28)
			if c.distance_to(row[1] as Vector2) > 36.0:
				draw_line(c, row[1] as Vector2, Color(0.52, 0.42, 0.24, 0.6), 1.0, true)


var inv: RefCounted = null
var thumbs: Node = null
var owner_name := ""
var stats: Dictionary = {}
var read_only := false
var slots: Dictionary = {}                # slot name -> Slot
var _title: Label
var _stats: Label
var _figure: Control


func _init() -> void:
	name = "EquipmentWindow"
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
	_figure = Figure.new()
	_figure.custom_minimum_size = Vector2(300.0, 400.0)
	v.add_child(_figure)
	for key: String in PLACES:
		var s := Slot.new()
		s.name = "Slot_" + key
		s.where = "worn"
		s.slot = key
		s.position = (PLACES[key] as Array)[0] as Vector2
		s.size = Vector2(Slot.CELL, Slot.CELL)
		s.on_refused = func(why: String): refused.emit(why)
		_figure.add_child(s)
		slots[key] = s
	_stats = Label.new()
	_stats.add_theme_font_size_override("font_size", 11)
	_stats.add_theme_color_override("font_color", Color(0.86, 0.80, 0.68))
	v.add_child(_stats)


func bind(p_inv: RefCounted, p_name: String, p_stats: Dictionary = {}) -> void:
	if inv != null and inv.changed.is_connected(refresh):
		inv.changed.disconnect(refresh)
	inv = p_inv
	owner_name = p_name
	stats = p_stats
	if inv != null:
		inv.changed.connect(refresh)
	refresh()


func refresh() -> void:
	if inv == null:
		return
	_title.text = "%s  ·  equipment" % owner_name
	for key: String in slots:
		var s: Control = slots[key]
		s.set("inv", inv)
		s.set("thumbs", thumbs)
		s.set("read_only", read_only)
		s.queue_redraw()
	var worn_kg: float = inv.call("worn_kg")
	var lines := PackedStringArray(["Strength %d  ·  athletics %d  ·  carries %.0f kg  ·  lifts %.0f kg  ·  pulls %.0f kg on wheels" % [int(inv.strength), int(inv.athletics), float(inv.call("cap_kg")), inv.lift_cap_kg(inv.strength), inv.pull_cap_kg(inv.strength)]])
	lines.append("Worn and held %.1f kg  ·  pace %d %%%s" % [worn_kg, int(round(float(inv.call("speed")) * 100.0)), ("  ·  both hands on %s" % str(inv.hauling)) if str(inv.hauling) != "" else ""])
	_stats.text = "\n".join(lines)
	reset_size()
