extends Node
## THE MAP AND THE PINS of the open Xanadu (xanadu_open.gd). The host's minimap (krator/minimap.gd) had nothing to show here:
## Esper's host paints a town's plan, and the open world has none. This paints the ground round the eye instead, in the scene
## frame (a rebase moves nothing on it): its relief shaded by slope, the lakes and lagunas blue, the towns of towns.json and the
## Opal Valley's station sites labelled, the eye and its heading, and the pins.
##
## A PIN is a point the owner marks to place a site or an object later. Double-click the ground (or Shift+click the map) drops
## one; it is saved at once to openworld/xanadu-sphere/pins.json with its scene and sphere coordinates, its ground height and
## slope, the nearest town and whether it lies in the Opal Valley. The Pins panel (K) lists them: rename one (its name is saved
## as typed), go to it, delete it, or copy one or all as JSON. A click on the map flies there; the map follows the eye unless
## it was dragged (right or middle drag; Reset follows again).
##
## The relief is painted over MAP_N x MAP_N cells, ROWS_PER_FRAME rows a frame (no stall), and again when the eye has gone a
## third of the frame from its centre.

const XaOpal := preload("res://xanadu/xa_opal.gd")

const MAP_SPAN := 6000.0                # metres across the map at zoom 1
const RELIEF_SPAN := 9000.0             # metres across the painted relief (the map pans a little before it repaints)
const MAP_N := 180                      # its cells a side (50 m each)
const ROWS_PER_FRAME := 6
const PINS_FILE := "res://../openworld/xanadu-sphere/pins.json"
const PIN_COL := Color(1.0, 0.42, 0.16)

var scene: Node3D = null
var region: RefCounted = null
var ui: CanvasLayer = null
var mm: KratorMinimap = null
var waters_drawn := Vector2i.ZERO        # the last relabel's rivers and streams on the map (the test reads it)
var pins_path := PINS_FILE              # (a test points it elsewhere: the owner's pins are never written by a test)
var pins: Array = []                    # {id, name, scene: [x, y, z], sphere: [x, z], ground, slope, town, town_m, opal, saved}
var active := -1                        # the pin the host's Fly/Walk/Clear buttons act on
var markers: Node3D = null              # the pins' poles, under the scene's anchor (the scene frame)
var panel: PanelContainer = null
var _list: VBoxContainer = null
var _seq := 0

var _rc := Vector2(INF, INF)            # the relief's centre as shown
var _job_c := Vector2(INF, INF)         # the relief being painted
var _job_row := -1
var _job_H := PackedFloat32Array()
var _job_W := PackedByteArray()         # 1 where a lake or laguna lies
var _job_O := PackedByteArray()         # the Opal Valley's weight, 0-255
var _acc := 0.0
var _labels_at := Vector2(INF, INF)


func setup(p_scene: Node3D) -> void:
	scene = p_scene
	region = scene.get("region")
	var host: Node = scene.get("host")
	if host == null or region == null:
		return
	ui = host.get("ui")
	if ui == null:
		return
	mm = ui.get("minimap")
	markers = Node3D.new()
	markers.name = "Pins"
	(scene.get("anchor") as Node3D).add_child(markers)
	if mm != null:
		if ui.get("minimap_title") != null:
			(ui.get("minimap_title") as Label).text = "XANADU · THE OPEN WORLD"
		ui.connect("minimap_picked", _on_map_picked)
	ui.connect("pin_action", _on_pin_action)
	_build_panel()
	_load()


## the eye (or party leader in party mode) in the scene frame
func eye_scene() -> Vector3:
	if _is_party_mode():
		var pm := scene.get("party_mode") as Node
		if pm != null and pm.has_method("leader_scene"):
			var ls: Vector2 = pm.call("leader_scene")
			if ls.is_finite():
				return Vector3(ls.x, float(region.call("height_at", ls.x, ls.y)), ls.y)
	var cam: Camera3D = scene.get("cam")
	var walker: Node3D = scene.get("walker")
	var p: Vector3 = walker.global_position if bool(scene.get("walk_mode")) and walker != null else cam.global_position
	return region.call("local_to_scene", p)


func _process(dt: float) -> void:
	if mm == null or region == null or not (scene.get("metrics") as Dictionary).get("ground_loaded", false):
		return
	_paint_rows()
	_acc += dt
	if _acc < 0.1:
		return
	_acc = 0.0
	var e := eye_scene()
	var cam: Camera3D = scene.get("cam")
	var f: Vector3 = -cam.global_transform.basis.z
	mm.has_viewer = true
	mm.viewer_xz = Vector2(e.x, e.z)
	if Vector2(f.x, f.z).length() > 1e-4:
		mm.viewer_dir = Vector2(f.x, f.z).normalized()
	if mm.follow_viewer:
		var h := MAP_SPAN * 0.5
		var z0 := mm.zoom
		mm.set_frame(e.x - h, e.x + h, e.z - h, e.z + h)
		mm.zoom = z0
		mm.follow_viewer = true
	var c := Vector2(e.x, e.z)
	if _job_row < 0 and (_rc.x == INF or c.distance_to(_rc) > MAP_SPAN / 3.0):
		_start_relief(c)
	if _labels_at.x == INF or c.distance_to(_labels_at) > MAP_SPAN / 3.0:
		_labels_at = c
		_relabel()
	mm.queue_redraw()


func _start_relief(c: Vector2) -> void:
	_job_c = c
	_job_row = 0
	_job_H.resize((MAP_N + 1) * (MAP_N + 1))
	_job_W.resize(MAP_N * MAP_N)
	_job_O.resize(MAP_N * MAP_N)


func _paint_rows() -> void:
	if _job_row < 0:
		return
	var step := RELIEF_SPAN / float(MAP_N)
	var x0 := _job_c.x - RELIEF_SPAN * 0.5
	var z0 := _job_c.y - RELIEF_SPAN * 0.5
	var stop := mini(_job_row + ROWS_PER_FRAME, MAP_N + 1)
	for j in range(_job_row, stop):
		var wz := z0 + float(j) * step
		for i in MAP_N + 1:
			var wx := x0 + float(i) * step
			_job_H[j * (MAP_N + 1) + i] = float(region.call("height_at", wx, wz))
			if j < MAP_N and i < MAP_N:
				var L: Dictionary = region.call("lake_at", wx + step * 0.5, wz + step * 0.5)
				_job_W[j * MAP_N + i] = 0 if L.is_empty() else 1
				var ow := 0.0
				if XaOpal.loaded():
					var sp: Vector2 = region.call("scene_to_sphere", wx + step * 0.5, wz + step * 0.5)
					ow = XaOpal.weight(sp.x, sp.y)
				_job_O[j * MAP_N + i] = clampi(int(ow * 255.0), 0, 255)
	_job_row = stop
	if _job_row <= MAP_N:
		return
	_job_row = -1
	_rc = _job_c
	var img := _shade(_job_H, _job_W, step)
	mm.relief_img = img
	mm.relief_tex = ImageTexture.create_from_image(img)
	mm.relief_frame = [_rc.x - RELIEF_SPAN * 0.5, _rc.x + RELIEF_SPAN * 0.5, _rc.y - RELIEF_SPAN * 0.5, _rc.y + RELIEF_SPAN * 0.5]
	mm.queue_redraw()


## the relief: grass green low to grey rock high (by the frame's own range), lit from the north-west by its slope, 50 m contour
## lines, the lakes blue, the Opal Valley a paler, bluer green
func _shade(H: PackedFloat32Array, W: PackedByteArray, step: float) -> Image:
	var n := MAP_N
	var lo := INF
	var hi := -INF
	for v in H:
		lo = minf(lo, v)
		hi = maxf(hi, v)
	if not (hi > lo):
		hi = lo + 1.0
	var bytes := PackedByteArray()
	bytes.resize(n * n * 3)
	for j in n:
		for i in n:
			var a := H[j * (n + 1) + i]
			var b := H[j * (n + 1) + i + 1]
			var c := H[(j + 1) * (n + 1) + i]
			var d := H[(j + 1) * (n + 1) + i + 1]
			var m := 0.25 * (a + b + c + d)
			var k := (j * n + i) * 3
			var col: Color
			if W[j * n + i] == 1:
				col = Color(0.17, 0.33, 0.45)
			else:
				var t := clampf((m - lo) / (hi - lo), 0.0, 1.0)
				var sx := ((b + d) - (a + c)) / (2.0 * step)
				var sz := ((c + d) - (a + b)) / (2.0 * step)
				var slope := sqrt(sx * sx + sz * sz)
				col = Color(0.33, 0.42, 0.24).lerp(Color(0.55, 0.52, 0.45), t)
				col = col.lerp(Color(0.48, 0.42, 0.38), clampf((slope - 0.45) * 1.4, 0.0, 0.7))
				var w := float(_job_O[j * n + i]) / 255.0
				if w > 0.0:
					col = col.lerp(Color(0.55, 0.66, 0.66), w * 0.45)
				var shade := clampf(1.0 + (sx + sz) * 0.8, 0.55, 1.3)
				col = col * shade
				if floori(a / 50.0) != floori(d / 50.0) or floori(b / 50.0) != floori(c / 50.0):
					col = col.darkened(0.18)
			bytes[k] = clampi(int(col.r * 255.0), 0, 255)
			bytes[k + 1] = clampi(int(col.g * 255.0), 0, 255)
			bytes[k + 2] = clampi(int(col.b * 255.0), 0, 255)
	return Image.create_from_data(n, n, false, Image.FORMAT_RGB8, bytes)


## the map's records gone, its relief, zoom and pan kept (KratorMinimap.clear drops those too: a dropped pin blanked the map
## until the eye had gone a third of its frame)
func _clear_labels() -> void:
	var tex := mm.relief_tex
	var z := mm.zoom
	var fol := mm.follow_viewer
	mm.clear()
	mm.relief_tex = tex
	mm.zoom = z
	mm.follow_viewer = fol


const BANDIT_COL := Color(0.96, 0.38, 0.28, 0.96)
const BANDIT_TEXT := Color(1.0, 0.68, 0.58, 0.98)
const TOWN_RANK_COLS := [
	Color(1.0, 0.86, 0.46, 0.98),
	Color(0.96, 0.82, 0.55, 0.95),
	Color(0.90, 0.86, 0.68, 0.92),
	Color(0.76, 0.88, 0.92, 0.88),
]
const MM_LETTER_W := 115.0
const MM_LINE_H := 230.0
var _mm_label_boxes: Array[Rect2] = []


func _mm_label_z(p: Vector2, nm: String) -> float:
	var w := MM_LETTER_W * float(nm.length())
	var z := p.y - 135.0
	for dz: float in [-135.0, 290.0, -365.0, 520.0, -595.0]:
		var b := Rect2(p.x - w * 0.5, p.y + dz - MM_LINE_H * 0.5, w, MM_LINE_H)
		if not _mm_label_boxes.any(func(o: Rect2) -> bool: return o.intersects(b)):
			z = p.y + dz
			_mm_label_boxes.append(b)
			break
	return z


func _is_party_mode() -> bool:
	return scene != null and scene.get("party_mode") != null and bool((scene.get("party_mode") as Node).call("active"))


## the labels near the eye: the rivers and streams, highways, all settlements (bandit camps hidden until discovered in party mode),
## the Opal Valley's sites, and the owner's pins
func _relabel() -> void:
	_clear_labels()
	_mm_label_boxes.clear()
	var c := _labels_at
	var R := RELIEF_SPAN
	_draw_waters(c, R)
	_draw_highways(c, R)
	var in_party := _is_party_mode()
	if scene != null and scene.has_method("all_map_settlements"):
		for s_v: Variant in (scene.call("all_map_settlements", in_party) as Array):
			var s_rec: Dictionary = s_v
			var p: Vector2 = s_rec["p"]
			if p.distance_to(c) >= R:
				continue
			var rnk := clampi(int(s_rec.get("rank", 2)), 0, 3)
			var is_bdt := bool(s_rec.get("is_bandit", false))
			var col: Color = BANDIT_COL if is_bdt else TOWN_RANK_COLS[rnk]
			var rad := 78.0 if rnk == 0 else (60.0 if rnk == 1 else (46.0 if rnk == 2 else 34.0))
			var nm := str(s_rec["name"])
			mm.add_disc(p.x, p.y, rad, {"col": col, "name": nm})
			var lopts := {"size": 11 if rnk == 0 else (10 if rnk <= 2 else 9)}
			if is_bdt:
				lopts["text_col"] = BANDIT_TEXT
			mm.add_label(p.x, _mm_label_z(p, nm), nm, lopts)
	else:
		for r_v: Variant in (scene.get("towns_table") as Array):
			var r: Dictionary = r_v
			var p := Vector2(float(r["sx"]), float(r["sz"]))
			if p.distance_to(c) < R:
				mm.add_disc(p.x, p.y, 60.0, {"col": Color(0.95, 0.85, 0.55, 0.95), "name": str(r["name"])})
				mm.add_label(p.x, p.y - 140.0, str(r["name"]), {"size": 10})
	var os: Node = scene.get("opal_sites")
	if os != null and os.has_method("report"):
		for rec_v: Variant in ((os.call("report") as Dictionary).get("records", []) as Array):
			var rec: Dictionary = rec_v
			var at: Variant = rec.get("at", null)
			if at is Array and (at as Array).size() >= 3:
				var p2 := Vector2(float(at[0]), float(at[2]))
				if p2.distance_to(c) < R:
					mm.add_disc(p2.x, p2.y, 25.0, {"col": Color(0.6, 0.85, 0.95, 0.9), "name": str(rec.get("kind", "site"))})
	for k in pins.size():
		var pn: Dictionary = pins[k]
		var s: Array = pn["scene"]
		mm.add_disc(float(s[0]), float(s[2]), 30.0, {"col": PIN_COL, "name": str(pn["name"])})
		mm.add_label(float(s[0]), float(s[2]) - 90.0, str(pn["name"]), {"size": 9})
	if active >= 0 and active < pins.size():
		var a: Array = pins[active]["scene"]
		mm.set_pin(true, Vector2(float(a[0]), float(a[2])))
	else:
		mm.set_pin(false)


const RIVER_COL := Color(0.36, 0.62, 0.86, 0.95)
const STREAM_COL := Color(0.45, 0.70, 0.88, 0.8)
const WATER_TEXT := Color(0.62, 0.84, 1.0, 0.98)
const LINE_STEP := 60.0                 # the drawn line's points, metres apart
const LABEL_EVERY := 3000.0             # a long river named again every this many metres of its line on the map


## the rivers (the drawn bake's, named) and the streams (the settlements' own, named where they have a name) round c: their lines
## blue, a river's name in a pale blue along it, once a LABEL_EVERY of its course on the map
func _draw_waters(c: Vector2, R: float) -> void:
	var rivers := 0
	var streams := 0
	for S_v: Variant in (region.get("region_streams") as Array):
		var S: Dictionary = S_v
		var b: Array = S["box"]
		if float(b[0]) > c.x + R or float(b[2]) < c.x - R or float(b[1]) > c.y + R or float(b[3]) < c.y - R:
			continue
		var is_river := str(S["id"]).begins_with("xd.river.") or bool(S.get("river", false))
		var nm := str(S.get("name", ""))
		var pts: Array = S["pts"]
		var last := Vector2(INF, INF)
		var run := 0.0
		var next_label := LABEL_EVERY * 0.35
		var any := false
		for p_v: Variant in pts:
			var p := Vector2(float(p_v[0]), float(p_v[1]))
			if last.x != INF and p.distance_to(last) < LINE_STEP and p_v != pts[pts.size() - 1]:
				continue
			var inside := p.distance_to(c) < R
			if last.x != INF and inside:
				mm.add_strip(last, p, 26.0 if is_river else 12.0, {"col": RIVER_COL if is_river else STREAM_COL, "name": nm if nm != "" else "a stream", "y": -1.0})
				any = true
				run += p.distance_to(last)
				if nm != "" and run >= next_label:
					next_label += LABEL_EVERY
					mm.add_label(p.x, p.y - 60.0, nm, {"size": 9 if is_river else 8, "text_col": WATER_TEXT})
			last = p
		if any:
			if is_river:
				rivers += 1
			else:
				streams += 1
	waters_drawn = Vector2i(rivers, streams)


func _draw_highways(c: Vector2, R: float) -> void:
	var hw: Variant = scene.get("highways") if scene != null else null
	if not (hw is KratorMacroHighways):
		return
	for spec_v: Variant in (hw as KratorMacroHighways).map_line_specs():
		var spec: Dictionary = spec_v
		var pts: PackedVector2Array = spec["pts"]
		if pts.size() < 2:
			continue
		var tier := int(spec.get("tier", 3))
		var mode := str(spec.get("mode", "modern_highway"))
		var col: Color
		var w_map: float
		if mode == "ex_ancient_surface":
			col = Color(0.86, 0.84, 0.78, 0.90)
			w_map = 28.0
		elif tier == 1:
			col = Color(0.96, 0.76, 0.30, 0.95)
			w_map = 30.0
		elif tier == 2:
			col = Color(0.84, 0.63, 0.32, 0.86)
			w_map = 20.0
		else:
			col = Color(0.68, 0.52, 0.34, 0.74)
			w_map = 13.0
		var nm := str(spec.get("name", "Highway"))
		var last := Vector2(INF, INF)
		for i in range(pts.size()):
			var p := pts[i]
			if last.x != INF and p.distance_to(last) < 40.0 and i < pts.size() - 1:
				continue
			if last.x != INF and (p.distance_to(c) < R or last.distance_to(c) < R):
				mm.add_strip(last, p, w_map, {"col": col, "name": nm, "y": -0.5})
			last = p


# ---------------------------------------------------------------- the pins

## the ground under a screen point: the camera's ray marched over the height field (5 m steps, then halved to 5 cm). INF if
## it never meets the ground within 20 km
func ground_under_screen(sp: Vector2) -> Vector3:
	var cam: Camera3D = scene.get("cam")
	var o := cam.project_ray_origin(sp)
	var d := cam.project_ray_normal(sp)
	var prev := o
	var t := 0.0
	var stp := 5.0
	while t < 20000.0:
		var q := o + d * t
		if q.y < float(scene.call("height_at", q.x, q.z)):
			var a := prev
			var b := q
			for _i in 16:
				var mid := (a + b) * 0.5
				if mid.y < float(scene.call("height_at", mid.x, mid.z)):
					b = mid
				else:
					a = mid
			return region.call("local_to_scene", Vector3(b.x, float(scene.call("height_at", b.x, b.z)), b.z))
		prev = q
		stp = 5.0 if t < 2000.0 else 20.0
		t += stp
	return Vector3.INF


## a pin at a scene point: its record (coordinates, ground, slope, the nearest town, the valley), saved at once
func drop_pin(sx: float, sz: float, name_s := "") -> Dictionary:
	var gy := float(region.call("height_at", sx, sz))
	var e := 4.0
	var gx := (float(region.call("height_at", sx + e, sz)) - float(region.call("height_at", sx - e, sz))) / (2.0 * e)
	var gz := (float(region.call("height_at", sx, sz + e)) - float(region.call("height_at", sx, sz - e))) / (2.0 * e)
	var sph: Vector2 = region.call("scene_to_sphere", sx, sz)
	var near := ""
	var near_m := INF
	for r_v: Variant in (scene.get("towns_table") as Array):
		var r: Dictionary = r_v
		var dm := Vector2(float(r["sx"]), float(r["sz"])).distance_to(Vector2(sx, sz))
		if dm < near_m:
			near_m = dm
			near = str(r["name"])
	_seq += 1
	var rec := {
		"id": "pin-%d" % _seq,
		"name": name_s if name_s != "" else "pin %d" % _seq,
		"scene": [snappedf(sx, 0.1), snappedf(gy, 0.01), snappedf(sz, 0.1)],
		"sphere": [snappedf(sph.x, 0.1), snappedf(sph.y, 0.1)],
		"ground": snappedf(gy, 0.01),
		"slope_deg": snappedf(rad_to_deg(atan(sqrt(gx * gx + gz * gz))), 0.1),
		"lake": not (region.call("lake_at", sx, sz) as Dictionary).is_empty(),
		"town": near,
		"town_m": snappedf(near_m, 1.0) if near_m != INF else -1.0,
		"opal": snappedf(XaOpal.weight(sph.x, sph.y), 0.01) if XaOpal.loaded() else 0.0,
		"saved": Time.get_datetime_string_from_system(),
	}
	pins.append(rec)
	active = pins.size() - 1
	_changed()
	print("xa_map_pins: dropped %s at scene %s (sphere %s), ground %.1f m" % [rec["name"], str(rec["scene"]), str(rec["sphere"]), gy])
	return rec


func delete_pin(i: int) -> void:
	if i < 0 or i >= pins.size():
		return
	pins.remove_at(i)
	active = mini(active, pins.size() - 1)
	_changed()


func go_to(i: int) -> void:
	if i < 0 or i >= pins.size():
		return
	active = i
	var s: Array = pins[i]["scene"]
	_fly(float(s[0]), float(s[2]), float(s[1]))
	_relabel()


## the eye 60 m back and 30 m up from a scene point, looking at it (always clearing lake water sheets)
func _fly(sx: float, sz: float, gy := INF) -> void:
	if gy == INF:
		gy = float(scene.call("_surface_y_scene", sx, sz)) if scene.has_method("_surface_y_scene") else float(region.call("height_at", sx, sz))
	else:
		var sy := float(scene.call("_surface_y_scene", sx, sz)) if scene.has_method("_surface_y_scene") else gy
		gy = maxf(gy, sy)
	scene.set("walk_mode", false)
	scene.call("jump_to", sx, sz, 30.0, false)
	var cam: Camera3D = scene.get("cam")
	var tgt: Vector3 = region.call("scene_to_local", Vector3(sx, gy + 2.0, sz))
	var back := Vector3(cam.global_transform.basis.z.x, 0.0, cam.global_transform.basis.z.z)
	back = back.normalized() if back.length() > 1e-3 else Vector3(0, 0, 1)
	var eye := tgt + back * 60.0
	var eye_sc: Vector3 = region.call("local_to_scene", eye)
	var eye_surf := float(scene.call("_surface_y_scene", eye_sc.x, eye_sc.z)) if scene.has_method("_surface_y_scene") else float(scene.call("height_at", eye.x, eye.z))
	eye.y = maxf(gy + 30.0, eye_surf + 12.0)
	scene.call("_look_from", eye, tgt)


func _on_map_picked(xz: Vector2, shift: bool, _rec: Dictionary) -> void:
	if _is_party_mode():
		var pm := scene.get("party_mode") as Node
		if pm != null and pm.has_method("map_go"):
			pm.call("map_go", xz)
		return
	if shift:
		drop_pin(xz.x, xz.y)
	else:
		_fly(xz.x, xz.y)


func _on_pin_action(act: String) -> void:
	if act == "clear":
		delete_pin(active)
	elif act == "fly" or act == "walk":
		go_to(active)
		if act == "walk":
			var cam: Camera3D = scene.get("cam")
			scene.call("_place_walker", cam.global_position.x, cam.global_position.z)
			scene.set("walk_mode", true)


## the scene's input (xanadu_open.gd passes it here first): a double-click on the ground drops a pin; K shows the Pins panel.
## True when it took the event
func handle_input(ev: InputEvent) -> bool:
	if ev is InputEventMouseButton:
		var mb := ev as InputEventMouseButton
		if mb.pressed and mb.double_click and mb.button_index == MOUSE_BUTTON_LEFT:
			var p := ground_under_screen(mb.position)
			if p.x != INF:
				drop_pin(p.x, p.z)
				panel.visible = true
			return true
	elif ev is InputEventKey and (ev as InputEventKey).pressed and not (ev as InputEventKey).echo:
		if (ev as InputEventKey).keycode == KEY_K:
			panel.visible = not panel.visible
			return true
	return false


func _changed() -> void:
	_save()
	_rebuild_markers()
	_rebuild_list()
	_labels_at = Vector2(INF, INF)
	if ui != null:
		for b: String in ["btn_fly_pin", "btn_walk_pin", "btn_clr_pin"]:
			var bt: Variant = ui.get(b)
			if bt is Button:
				(bt as Button).disabled = active < 0


func _save() -> void:
	var path := ProjectSettings.globalize_path(pins_path)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_warning("xa_map_pins: cannot write %s" % path)
		return
	f.store_string(JSON.stringify({"frame": "scene metres (sphere = scene + region off); y the ground", "pins": pins}, "  ") + "\n")
	f.close()


func _load() -> void:
	pins = []
	var path := ProjectSettings.globalize_path(pins_path)
	if FileAccess.file_exists(path):
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if doc is Dictionary:
			pins = ((doc as Dictionary).get("pins", []) as Array).duplicate(true)
	for p_v: Variant in pins:
		var id_s := str((p_v as Dictionary).get("id", ""))
		if id_s.begins_with("pin-"):
			_seq = maxi(_seq, int(id_s.substr(4)))
	active = pins.size() - 1
	_rebuild_markers()
	_rebuild_list()


## each pin a pole in the world: 14 m, unshaded orange, a ball on top, so it shows from far off
func _rebuild_markers() -> void:
	for ch: Node in markers.get_children():
		ch.queue_free()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = PIN_COL
	var pole := CylinderMesh.new()
	pole.top_radius = 0.18
	pole.bottom_radius = 0.18
	pole.height = 14.0
	var ball := SphereMesh.new()
	ball.radius = 1.1
	ball.height = 2.2
	for k in pins.size():
		var s: Array = pins[k]["scene"]
		var n := Node3D.new()
		n.name = str(pins[k]["id"])
		n.position = Vector3(float(s[0]), float(s[1]), float(s[2]))
		var a := MeshInstance3D.new()
		a.mesh = pole
		a.position.y = 7.0
		a.material_override = mat
		a.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		n.add_child(a)
		var b := MeshInstance3D.new()
		b.mesh = ball
		b.position.y = 14.5
		b.material_override = mat
		n.add_child(b)
		markers.add_child(n)


func _build_panel() -> void:
	panel = PanelContainer.new()
	panel.name = "PinsPanel"
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.094, 0.082, 0.059, 0.92)
	sb.border_color = Color(0.44, 0.31, 0.21, 0.85)
	sb.set_border_width_all(1)
	sb.set_corner_radius_all(6)
	sb.set_content_margin_all(6)
	panel.add_theme_stylebox_override("panel", sb)
	panel.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	panel.position = Vector2(8, 220)
	panel.custom_minimum_size = Vector2(360, 0)
	panel.visible = false
	ui.add_child(panel)
	var v := VBoxContainer.new()
	panel.add_child(v)
	var hd := HBoxContainer.new()
	v.add_child(hd)
	var t := Label.new()
	t.text = "PINS (K)  dbl-click ground / Shift+click map"
	t.add_theme_font_size_override("font_size", 11)
	t.add_theme_color_override("font_color", Color(0.90, 0.79, 0.52))
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hd.add_child(t)
	var ca := Button.new()
	ca.text = "Copy all"
	ca.tooltip_text = "Copy every pin as JSON (also saved to openworld/xanadu-sphere/pins.json)"
	ca.pressed.connect(func() -> void: DisplayServer.clipboard_set(JSON.stringify(pins, "  ")))
	hd.add_child(ca)
	var x := Button.new()
	x.text = "x"
	x.pressed.connect(func() -> void: panel.visible = false)
	hd.add_child(x)
	var sc := ScrollContainer.new()
	sc.custom_minimum_size = Vector2(350, 200)
	v.add_child(sc)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc.add_child(_list)


func _rebuild_list() -> void:
	if _list == null:
		return
	for ch: Node in _list.get_children():
		ch.queue_free()
	for k in pins.size():
		var pn: Dictionary = pins[k]
		var row := HBoxContainer.new()
		var ne := LineEdit.new()
		ne.text = str(pn["name"])
		ne.custom_minimum_size = Vector2(110, 0)
		ne.text_changed.connect(func(s: String) -> void:
			pn["name"] = s
			_save()
			_labels_at = Vector2(INF, INF)
		)
		ne.text_submitted.connect(func(_s: String) -> void: ne.release_focus())
		row.add_child(ne)
		var s: Array = pn["scene"]
		var l := Label.new()
		l.text = "%.0f, %.0f  %.0f m" % [float(s[0]), float(s[2]), float(s[1])]
		l.tooltip_text = "scene %s\nsphere %s\nslope %s°  near %s (%s m)  opal %s" % [str(pn["scene"]), str(pn["sphere"]), str(pn.get("slope_deg", "?")), str(pn.get("town", "")), str(pn.get("town_m", "")), str(pn.get("opal", 0))]
		l.mouse_filter = Control.MOUSE_FILTER_PASS
		l.add_theme_font_size_override("font_size", 10)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var idx := k
		for spec: Array in [["Go", func() -> void: go_to(idx)], ["Copy", func() -> void: DisplayServer.clipboard_set(JSON.stringify(pins[idx]))], ["Del", func() -> void: delete_pin(idx)]]:
			var b := Button.new()
			b.text = spec[0]
			b.pressed.connect(spec[1])
			row.add_child(b)
		_list.add_child(row)


## the coordinates line for the host's panel: the eye in the scene and sphere frames, and the active pin
func hud_line() -> String:
	var e := eye_scene()
	var sp: Vector2 = region.call("scene_to_sphere", e.x, e.z)
	var s := "Scene:  x %8.1f   z %8.1f   |  sphere x %9.1f  z %9.1f" % [e.x, e.z, sp.x, sp.y]
	if active >= 0 and active < pins.size():
		var a: Array = pins[active]["scene"]
		s += "\nPin:    %s  x %.1f  y %.1f  z %.1f  (%.0f m away)" % [pins[active]["name"], float(a[0]), float(a[1]), float(a[2]), Vector2(e.x, e.z).distance_to(Vector2(float(a[0]), float(a[2])))]
	return s
