extends Node
## THE MAP IN THE CORNER: the plan of the storey one is on, in the shared map panel (KratorMinimap), which shows a ground's height and had nothing to
## show in a building. The plans are cut out of the building as it stands by tools/floor_maps.py, a small picture for each storey (maps/*.png), and
## maps.json says what ground each shows and between which heights one is on it. Which one is up follows the visitor's feet; the names on it are
## the plan's (sn_plan.gd); a click sets one down on that storey's floor, where there is one. The Throat's sheets are a turn of its stair each.
##
## When walls or furniture move, draw the plans again: tests/sanctum_walk_test.gd --part=map says so when a resident's way runs through stone.

const Throat := preload("res://sanctum/sn_z_throat.gd")
const SnWalker := preload("res://sanctum/sn_walker.gd")
const DIR := "res://sanctum/maps/"
const SPAN := 64.0               # metres from one side of the panel to the other, until one zooms
const TYPE := 10                 # the size of a room's name on the plan
const STEP := 0.3
const BRASS := Color(0.94, 0.69, 0.24)
const LANDINGS := {"eye": "The Closed Eye", "robing": "The Robing", "visor": "The Visor", "top": "The Trunk's Landing"}

var host: Node3D = null
var mm: KratorMinimap = null
var sheets: Array = []
var sheet := {}                  # the one that is up: {id, name, frame, y, lo, hi, zones} and, in the Throat, turn
var room := ""                   # where one is, as the panel says it
var pictures := {}               # a sheet -> its Image
var _drawn := {}                 # and as a texture, from the first time it is up
var _cap: Label = null
var _laid := ""                  # what the names were last set out for
var _ray := PhysicsRayQueryParameters3D.new()
var _body := PhysicsShapeQueryParameters3D.new()


func setup(p_host: Node3D, p_mm: KratorMinimap) -> void:
	host = p_host
	mm = p_mm
	var w: CharacterBody3D = host.get("walker")
	_ray.collision_mask = w.collision_mask
	_ray.exclude = [w.get_rid()]
	var c := CylinderShape3D.new()      # (the visitor's body from over the next tread up to his head)
	c.radius = SnWalker.R
	c.height = SnWalker.H - STEP
	_body.shape = c
	_body.collision_mask = w.collision_mask
	_body.exclude = [w.get_rid()]
	sheets = JSON.parse_string(FileAccess.get_file_as_string(DIR + "maps.json"))
	for s: Dictionary in sheets:
		var im := Image.new()
		if im.load_png_from_buffer(FileAccess.get_file_as_bytes(DIR + str(s["id"]) + ".png")) != OK:
			push_error("sn_map: no plan of " + str(s["id"]))
			continue
		im.convert(Image.FORMAT_RGBA8)
		pictures[s["id"]] = im
	if mm == null:
		return
	mm.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_cap = Label.new()
	_cap.position = Vector2(28, 3)
	_cap.add_theme_font_size_override("font_size", 12)
	_cap.add_theme_color_override("font_color", Color(0.93, 0.82, 0.55))
	_cap.add_theme_color_override("font_outline_color", mm.bg_color)
	_cap.add_theme_constant_override("outline_size", 6)
	_cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mm.add_child(_cap)


## once a frame, while the panel is open
func tick() -> void:
	var p: Vector3 = host.call("eye_feet")
	var s := sheet_at(p, str(host.get("active")))
	if not s.is_empty() and s != sheet:
		_show(s)
	if mm == null or sheet.is_empty():
		return
	var at := name_at(p)
	if at != room:
		room = at
		_cap.text = at
	_names()


## the sheet somebody at p is on: the one of his zone if there is one, and of those the closest drawn
func sheet_at(p: Vector3, zone := "") -> Dictionary:
	var best := {}
	var bv := INF
	for s: Dictionary in sheets:
		var f: Array = s["frame"]
		if p.y < float(s["lo"]) or p.y >= float(s["hi"]) or p.x < float(f[0]) or p.x > float(f[1]) or p.z < float(f[2]) or p.z > float(f[3]):
			continue
		var v: float = (float(f[1]) - float(f[0])) * (float(f[3]) - float(f[2]))
		if zone != "" and not (s["zones"] as Array).has(zone):
			v *= 1000.0
		if v < bv:
			bv = v
			best = s
	return best


## the rooms of the plan that stand on a sheet, the smallest first
func rooms_on(s: Dictionary) -> Array:
	var out: Array = (host.get("rooms") as Array).filter(func(r: Dictionary) -> bool:
		return (s["zones"] as Array).has(r["zone"]) and (absf(_floor(r) - float(s["y"])) < 4.0 or r["id"] == "well.shaft" or s.has("turn")))
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return _size(a) < _size(b))
	return out


func name_at(p: Vector3) -> String:
	if sheet.has("turn"):
		var f := _landing(p)
		return LANDINGS.get(f.get("name", ""), sheet["name"])
	for r: Dictionary in rooms_on(sheet):
		if r["id"] != "well.shaft" and p.y > float(r["y0"]) - 1.2 and p.y < float(r["y1"]) + 1.0 and Geometry2D.is_point_in_polygon(Vector2(p.x, p.z), r["wp"]):
			return r["name"]
	return sheet["name"]


## (a room's y0 is as deep as it goes: in the Undercroft that is under the water)
static func _floor(r: Dictionary) -> float:
	return float(r["y0"]) + float(r.get("low", 0.0))


static func _size(r: Dictionary) -> float:
	var b := _box(r["wp"])
	return b.size.x * b.size.y


static func _box(q: PackedVector2Array) -> Rect2:
	var b := Rect2(q[0], Vector2.ZERO)
	for v: Vector2 in q:
		b = b.expand(v)
	return b


# ------------------------------------------------------------------ what is up
func _show(s: Dictionary) -> void:
	var f: Array = s["frame"]
	if mm != null:
		var side := float(mm.base_frame[1]) - float(mm.base_frame[0])
		var whole := not sheet.is_empty() and mm.zoom <= 1.02      # (who looks at a whole storey goes on doing so on the next)
		var span := SPAN if sheet.is_empty() else side / mm.zoom
		if not _drawn.has(s["id"]) and pictures.has(s["id"]):
			var im: Image = (pictures[s["id"]] as Image).duplicate()
			im.generate_mipmaps()
			_drawn[s["id"]] = ImageTexture.create_from_image(im)
		mm.set_frame(f[0], f[1], f[2], f[3])
		mm.relief_tex = _drawn.get(s["id"])
		mm.relief_img = pictures.get(s["id"])
		mm.relief_frame = f
		side = float(mm.base_frame[1]) - float(mm.base_frame[0])
		mm.zoom = 1.0 if whole else clampf(side / span, 1.03, 32.0)
	sheet = s
	_laid = ""


## the rooms' names, as many as have room for them at this scale, and what one can ride on; under the pointer every room says its own
func _names() -> void:
	var af := mm.active_frame()
	var px: float = maxf(64.0, minf(mm.size.x, mm.size.y)) / maxf(1.0, float(af[1]) - float(af[0]))      # dots a metre
	var now := "%s %.2f" % [sheet["id"], px]
	if now == _laid:
		return
	_laid = now
	mm.records.clear()
	mm._seq = 0
	mm._dirty_order = true
	mm.queue_redraw()
	var here := rooms_on(sheet)
	here.reverse()
	for r: Dictionary in here:
		mm.add_poly(Array(r["wp"]), {"name": "The Well" if r["id"] == "well.shaft" else r["name"], "tag": "room", "col": Color(0, 0, 0, 0)})
	for id: String in sheet["zones"]:
		var z: Node3D = (host.get("zones") as Dictionary).get(id)
		if z == null:
			continue
		for u: Dictionary in (z.get("uses") as Array):
			var what: String = {"Call the lift": "The lift: every storey of the Well", "Call the trunk car": "The trunk car: the Throat's head and the Roll"}.get(str(u["prompt"]), "")
			var at: Vector3 = z.transform * (u["p"] as Vector3)
			if what != "" and sheet_at(at, id) == sheet:
				mm.add_disc(at.x, at.z, 0.9, {"name": what, "tag": "lift", "col": BRASS, "y": 5.0})
	var font := ThemeDB.fallback_font
	var taken: Array = []
	var marks: Array = []
	if sheet.has("turn"):
		for f: Dictionary in _landings():
			var a := 0.5 * (float(f["a1"]) + float(f["a2"]))
			marks.append([Vector2(cos(a), sin(a)) * 10.5, LANDINGS[f["name"]], INF])
	else:
		here.reverse()
		for r: Dictionary in here:
			var b := _box(r["wp"])
			if r["id"] != "well.arcade":      # (it runs round the Forum and has its middle)
				marks.append([b.get_center(), "The Well" if r["id"] == "well.shaft" else r["name"], maxf(b.size.x, b.size.y)])
		marks.reverse()
		if here.any(func(r: Dictionary) -> bool: return r["id"] in ["well.forum", "well.works"]):
			marks = marks.filter(func(m: Array) -> bool: return m[1] != "The Well")
	for m: Array in marks:
		var text := str(m[1]).trim_prefix("The ")
		var w := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, TYPE).x
		var c: Vector2 = (m[0] as Vector2) * px
		var box := Rect2(c - Vector2(w * 0.5 + 3.0, 8.0), Vector2(w + 6.0, 16.0))
		if w > float(m[2]) * px * 1.35 or taken.any(func(t: Rect2) -> bool: return t.intersects(box)):
			continue
		taken.append(box)
		mm.add_label((m[0] as Vector2).x, (m[0] as Vector2).y + 4.0 / px, text, {"size": TYPE})


# ------------------------------------------------------------------ floors
## the height of the floor under a point, NAN where there is none for ninety metres
func under(p: Vector3) -> float:
	_ray.from = p
	_ray.to = p - Vector3(0, 90.0, 0)
	var q := host.get_world_3d().direct_space_state.intersect_ray(_ray)
	return NAN if q.is_empty() else (q["position"] as Vector3).y


## where one stands who is set down at a place of the sheet that is up, or as near to it as a body goes (a metre at most); INF: nowhere
func floor_at(xz: Vector2) -> Vector3:
	if sheet.is_empty() or ink(sheet, xz).a < 0.5:      # (where nothing is drawn there is no storey, whatever lies under it outside)
		return Vector3.INF
	for r: float in [0.0, 0.5, 1.0]:
		for i in (1 if r == 0.0 else 8):
			var q := _stand(xz + Vector2.from_angle(TAU * i / 8.0) * r)
			if q.is_finite():
				return q
	return Vector3.INF


## of the floors one over the other at a place the one that lies nearest to its storey's, if a body has room on it
func _stand(at: Vector2) -> Vector3:
	var y := level(at)
	if not is_finite(y):
		return Vector3.INF
	var space := host.get_world_3d().direct_space_state
	var best := INF
	var from := y + 3.0
	for i in 8:
		_ray.from = Vector3(at.x, from, at.y)
		_ray.to = Vector3(at.x, y - 4.0, at.y)
		var q := space.intersect_ray(_ray)
		if q.is_empty():
			break
		var h: float = (q["position"] as Vector3).y
		from = h - 0.1
		if (q["normal"] as Vector3).y < 0.7 or absf(h - y) >= absf(best - y):
			continue
		_body.transform = Transform3D(Basis.IDENTITY, Vector3(at.x, h + (STEP + SnWalker.H) * 0.5, at.y))
		if space.intersect_shape(_body, 1).is_empty():
			best = h
	return Vector3(at.x, best, at.y) if is_finite(best) else Vector3.INF


## what is drawn at a place of a sheet
func ink(s: Dictionary, at: Vector2) -> Color:
	var im: Image = pictures.get(s["id"])
	var f: Array = s["frame"]
	if im == null or at.x <= float(f[0]) or at.x >= float(f[1]) or at.y <= float(f[2]) or at.y >= float(f[3]):
		return Color(0, 0, 0, 0)
	return im.get_pixel(int((at.x - float(f[0])) / (float(f[1]) - float(f[0])) * im.get_width()), int((at.y - float(f[2])) / (float(f[3]) - float(f[2])) * im.get_height()))


## the height at which the plan has its floor there: the room's, else the storey's; on the stair, the stair's
func level(at: Vector2, s := sheet) -> float:
	if s.has("turn"):
		if at.length() < Throat.R0 or at.length() > Throat.R1:
			return NAN
		var a0 := float(s["turn"])
		var y: float = Throat.y_at(a0 + wrapf(at.angle() - a0, -PI, PI))
		return NAN if y < -0.5 or y > 75.5 else float((host.get("frames") as Dictionary)["throat"].origin.y) + y
	for r: Dictionary in rooms_on(s):
		if r["id"] != "well.shaft" and Geometry2D.is_point_in_polygon(at, r["wp"]):
			return _floor(r)
	return float(s["y"])


# ------------------------------------------------------------------ the stair
## the landings with a name on the turn that is up
func _landings() -> Array:
	var a0 := float(sheet["turn"])
	return Throat.climb().filter(func(f: Dictionary) -> bool: return f["name"] != "" and absf(0.5 * (float(f["a1"]) + float(f["a2"])) - a0) < PI)


func _landing(p: Vector3) -> Dictionary:
	var a0 := float(sheet["turn"])
	var a := a0 + wrapf(Vector2(p.x, p.z).angle() - a0, -PI, PI)
	for f: Dictionary in _landings():
		if a <= float(f["a1"]) and a >= float(f["a2"]):
			return f
	return {}
