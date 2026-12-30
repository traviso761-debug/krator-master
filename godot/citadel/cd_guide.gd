extends Node
## THE MAP AND THE LIST OF PLACES, for whoever looks round the citadel by itself (the host's own panel, krator/host_ui.gd; in the open world the panel is the world's).
## The list names every room of the plan, quarter by quarter in the order in which a visitor comes to them, then the town below, and a few views from the air. Choosing one
## sets the walker down there where the place is seen best (data/places.json: where the feet stand and which way one looks; kept by hand; tests/citadel_walk_test.gd stands a
## body on every one of them). The map is the house from above as it is built (data/art/map_above.webp, by tools/draw_section.py `map`); under a roof the picture steps back
## and the rooms of the storey one is on come forward, each quarter in its own colour. A click on a room goes there on foot, a click elsewhere flies there, and with Shift one
## is set down on the very spot. The small dots are the people, where they are at this minute; the golden one is the Sultan.

const Plan := preload("res://citadel/cd_plan.gd")
const PLACES := "res://citadel/data/places.json"
const MAP := "map_above"
const PICTURE := [-315.56, 315.56, -422.5, 287.5]      # what the picture shows: x from, x to, z from, z to
const FRAME := [-355.0, 355.0, -422.5, 287.5]          # and the whole map, which is square
const ZOOM := 3.2
const STOREY := 3.3                # m up or down: what lies farther off is another storey
const INK := Color(0.07, 0.065, 0.06, 0.95)
## the quarters in the order of a visit, and what colour each has on the map
const QUARTERS := [["gate", "b98a3c"], ["court", "c8a868"], ["talar", "d0b070"], ["decree", "a83c34"], ["waiting", "3f8f98"], ["feast", "8e2f3c"], ["spine", "b08d57"], ["wheel", "7a5fa0"],
	["sultan", "d4a52a"], ["divan", "3c62a0"], ["cups", "c07a52"], ["upper", "6d8f4e"], ["tower", "4d86a8"], ["dome", "e6e1d6"], ["night", "3c5a6e"], ["ice", "9fc7d4"], ["harem", "c46a72"],
	["rills", "5c8f5a"], ["envoys", "d19a2a"], ["forest", "3f6b45"], ["temple", "b5473d"], ["guard", "7a3b2e"], ["bowl", "7d9a4a"], ["street", "b5a888"], ["mint", "1f7a55"], ["seals", "9c5142"],
	["bath", "17838a"], ["vizier", "2f52a0"], ["yard", "c98a3a"], ["chasm", "4f7a52"], ["kitchen", "c2703a"], ["under", "8c7a62"], ["way", "6f6a62"], ["sea", "2f6f8f"]]
## what is written on it: [the words, x, z, how far one must have come near for them to be shown (the map's zoom)]
const WRITTEN := [["the palace", 0, 150, 0.0], ["the Dome", -126, 70, 0.0], ["the town", 0, -200, 0.0], ["the gardens", 0, -320, 0.0], ["the lake", -250, -425, 0.0],
	["the Gate", 0, 0, 2.0], ["the great court", 0, 52, 2.0], ["the household", -181, 72, 2.0], ["the Rills", -108, 136, 2.0], ["the Old Forest", -112, 225, 2.0], ["the Envoys", -181, 139, 2.0],
	["the guard", -186, 200, 2.0], ["the Wheel House", 0, 193, 2.0], ["the Treasury", 94, 40, 2.0], ["the Bowl", 168, 43, 2.0], ["the Chancellery", 117, 121, 2.0], ["the Bath", 172, 112, 2.0],
	["the Vizier", 118, 196, 2.0], ["the yard", 173, 190, 2.0], ["the great stair", 0, -74, 2.0], ["the dyers", -23, -139, 2.0], ["the plane tree", 24, -147, 2.0], ["the still pool", 0, -399, 2.0]]

var host: Node = null
var ui: Node = null
var mm: Control = null
var by_room := {}                  # room -> its entry in the list
var _named: Label = null            # the name of the room one is in, over the map
var _hue := {}
var _n := 0
var _k := 0
var _now := "?"
var _dots: Array = []


# ------------------------------------------------------------------ the list
## every place there is: {label, room, zone, walk, walk_pos, yaw_deg, pitch_deg} or {label, zone, walk = false, eye, target}. built: the zones that are there
static func places(built: Dictionary) -> Array:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(PLACES))
	if not d is Dictionary:
		push_error("cd_guide: no list of places (%s)" % PLACES)
		return []
	var out: Array = []
	var seat: Dictionary = (d as Dictionary)["rooms"]
	var rooms := Plan.rooms()
	for q: Array in QUARTERS:
		if not built.has(q[0]):
			continue
		var title := str((Plan.ZONES[q[0]] as Dictionary).get("title", q[0]))
		var own: Array = rooms.filter(func(r: Dictionary) -> bool: return r["zone"] == q[0])
		for r: Dictionary in own:
			if not seat.has(r["id"]):
				continue
			var s: Array = seat[r["id"]]
			var name := str(r["name"])
			out.append({"label": title if own.size() == 1 or name.to_lower() == title.to_lower() else "%s · %s" % [title, name], "room": r["id"], "zone": q[0], "walk": true,
				"walk_pos": Vector3(s[0], s[1], s[2]), "yaw_deg": float(s[3]), "pitch_deg": float(s[4])})
	if built.has("land"):
		for s: Array in (d as Dictionary)["town"]:
			out.append({"label": "The town · %s" % s[0], "room": "", "zone": "land", "walk": true, "walk_pos": Vector3(s[1], s[2], s[3]), "yaw_deg": float(s[4]), "pitch_deg": float(s[5])})
		for s: Array in (d as Dictionary)["air"]:
			out.append({"label": "From the air · %s" % s[0], "room": "", "zone": "land", "walk": false, "eye": Vector3(s[1], s[2], s[3]), "target": Vector3(s[4], s[5], s[6])})
	return out


# ------------------------------------------------------------------ the panel
func setup(of: Node, panel: Node) -> void:
	host = of
	ui = panel
	mm = ui.get("minimap")
	for q: Array in QUARTERS:
		_hue[q[0]] = Color.html(q[1])
	var list := places(host.get("zones"))
	for q: Dictionary in list:
		if str(q["room"]) != "":
			by_room[q["room"]] = q
	ui.call("set_custom_pois", list)
	# (what the host's panel does by itself with a choice and a click asks for the height of a ground, and here there is none under a roof)
	_instead(ui.get("poi_selected"), go)
	_instead(ui.get("minimap_picked"), _picked)
	mm.call("clear")
	mm.call("set_frame", FRAME[0], FRAME[1], FRAME[2], FRAME[3])
	if FileAccess.file_exists("res://citadel/data/art/%s.webp" % MAP):
		mm.set("relief_tex", (host.get("mats") as Object).call("art", MAP))
		mm.set("relief_frame", PICTURE)
	mm.set("zoom", ZOOM)
	# (where one is, in a line of its own under the buttons: many of the names are too long to stand beside them)
	_named = Label.new()
	_named.clip_text = true
	_named.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_named.add_theme_font_size_override("font_size", 12)
	_named.add_theme_color_override("font_color", Color(0.96, 0.90, 0.74))
	var column := (mm as Control).get_parent()
	column.add_child(_named)
	column.move_child(_named, (mm as Control).get_index())
	ui.call_deferred("_place_minimap")
	_where()


static func _instead(s: Signal, by: Callable) -> void:
	for c: Dictionary in s.get_connections():
		s.disconnect(c["callable"])
	s.connect(by)


func go(q: Dictionary) -> void:
	if bool(q["walk"]):
		host.call("set_down", q["walk_pos"], float(q["yaw_deg"]), float(q["pitch_deg"]))
	else:
		host.set("walk_mode", false)
		host.call("_look_from", q["eye"], q["target"])


func _picked(at: Vector2, shift: bool, rec: Dictionary) -> void:
	if not shift and by_room.has(rec.get("room", "")):
		go(by_room[rec["room"]])
		return
	var feet: Vector3 = host.call("eye_feet")
	var y := INF
	if shift:      # (on the storey one is on, if there is a floor there)
		y = float(host.call("floor_under", Vector3(at.x, feet.y + 1.7, at.y), 4.0))
	if y == INF:
		y = float(host.call("floor_under", Vector3(at.x, 90.0, at.y), 500.0))
	if y == INF:
		return
	if shift:
		host.call("set_down", Vector3(at.x, y + 0.03, at.y), rad_to_deg(float(host.get("yaw"))), 0.0)
	else:
		host.set("walk_mode", false)
		host.call("_look_from", Vector3(at.x - 38.0, y + 34.0, at.y - 42.0), Vector3(at.x, y + 2.0, at.y))


# ------------------------------------------------------------------ the map
func _process(_dt: float) -> void:
	if host == null or not bool(ui.get("minimap_open")) or not bool(ui.get("chrome_visible")):
		return
	_n += 1
	if _n % 10 == 0:
		_where()
	_people()


## the smallest room that holds that point
static func room_at(p: Vector3, rooms: Array) -> Dictionary:
	var best := {}
	var bv := INF
	for r: Dictionary in rooms:
		var y := float(r["y"])
		if p.y < y - float(r.get("deep", 0.0)) - 1.0 or p.y > y + float(r["h"]) + 0.6 or not Plan.holds(r, Vector2(p.x, p.z)):
			continue
		var v := Plan.area(r["poly"]) * float(r["h"])
		if v < bv:
			bv = v
			best = r
	return best


func _where() -> void:
	var feet: Vector3 = host.call("eye_feet")
	var rooms: Array = host.get("rooms")
	var r := room_at(feet + Vector3(0, 1.0, 0), rooms)
	var roofed := not r.is_empty() and not bool(r.get("open", false))
	var near := float(mm.get("zoom")) >= 2.0
	var now := "%s %d %s" % [r.get("id", ""), roundi(feet.y) if roofed else -999, near]
	if now == _now:
		return
	_now = now
	_named.text = str(by_room[r["id"]]["label"]) if not r.is_empty() and by_room.has(r["id"]) else ("The town" if feet.z < -38.0 else "Out of doors")
	(mm.get("records") as Array).clear()
	mm.set("_dirty_order", true)
	if roofed:
		mm.call("add_rect", FRAME[0], FRAME[1], FRAME[2], FRAME[3], {"col": Color(0.05, 0.05, 0.055, 0.78 if feet.y < -4.0 else 0.56), "y": -1000.0})
	for q: Dictionary in rooms:
		if not by_room.has(q["id"]):
			continue
		var off := absf(float(q["y"]) - feet.y)
		var here: bool = not r.is_empty() and q["id"] == r["id"]
		if not here and off > STOREY and (roofed or not bool(q.get("open", false))):
			continue
		var open := bool(q.get("open", false))
		var c: Color = _hue[q["zone"]]
		if mm.get("relief_tex") == null:      # (no picture: the rooms are all there is)
			c = Color(c, 0.35 if open else 0.85)
		elif not roofed or open:
			c = Color(c, 0.30 if here and roofed else (0.16 if roofed else 0.0))
		elif here:
			c = c.lerp(Color(1.0, 0.95, 0.80), 0.45)
		else:
			c = Color(c, 0.92)
		if roofed and not open:      # (its walls)
			for g: PackedVector2Array in Geometry2D.offset_polygon(q["poly"], 0.55, Geometry2D.JOIN_MITER):
				mm.call("add_poly", Array(g), {"col": INK, "y": -500.0 - off})
		var rec: Dictionary = mm.call("add_poly", Array(q["poly"] as PackedVector2Array), {"col": c, "y": (100.0 if here else 0.0) - off, "name": str(by_room[q["id"]]["label"])})
		rec["room"] = q["id"]
	for w: Array in WRITTEN:
		if (near and float(w[3]) > 0.0 or not near and float(w[3]) == 0.0) and not (roofed and absf(feet.y) > 9.0 and float(w[2]) < -40.0):
			mm.call("add_label", float(w[1]), float(w[2]), str(w[0]), {"size": 10, "text_col": Color(0.96, 0.92, 0.82, 0.92)})


## some of them every frame, all of them a few times a second
func _people() -> void:
	var sim: Node = host.get("sim")
	if sim == null:
		return
	var all: Array = sim.get("everybody")
	var feet: Vector3 = host.call("eye_feet")
	for _i in mini(32, all.size()):
		_k += 1
		if _k >= all.size():
			_k = 0
			mm.set("dynamic_dots", _dots)
			_dots = []
		var c: Dictionary = all[_k]
		var f: Dictionary = sim.call("figure", c)
		var at: Vector3 = f["at"]
		if bool(f["hid"]) or absf(at.y - feet.y) > STOREY + 1.0 and at.y > -20.0:
			continue
		var he := str(c["line"]) == "sultan"
		_dots.append({"x": at.x, "z": at.z, "r": 3.2 if he else 1.7, "col": Color(1.0, 0.80, 0.22) if he else Color(0.98, 0.95, 0.86, 0.85)})
