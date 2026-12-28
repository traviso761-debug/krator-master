extends "res://xanadu/xa_map_pins.gd"
## THE SE BASINS' MAP (se_basins_open.gd): the host's minimap painted from the ground round the eye, as the open Xanadu's is
## (xanadu/xa_map_pins.gd: its relief, waters and frame), with this region's own names: the stations (sb_sites.gd), Kyrene's
## pieces (sb_kyrene.gd) and the settlements (sb_towns.gd) where they were set down. No pins: those are Greater Xanadu's file.
## A click on the map flies there, Shift+click walks there, as the map's own hint says. --no-map leaves it blank.

const SbSites := preload("res://se_basins/sb_sites.gd")
const STATION_COL := Color(0.60, 0.85, 0.95, 0.90)
const TOWN_COL := Color(0.95, 0.85, 0.55, 0.95)
const WRECK_COL := Color(0.86, 0.50, 0.32, 0.95)

var places_drawn := 0                    # the last relabel's stations, pieces and settlements on the map (the test reads it)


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
	if mm == null:
		return
	if ui.get("minimap_title") != null:
		(ui.get("minimap_title") as Label).text = "THE SE BASINS"
	ui.connect("minimap_picked", _on_map_picked)


## every named place of the region: [scene point, short name, colour, disc radius in metres]. A station that is the edge of a
## settlement of the same name (Ostrukh-on-Water's quay) is left to the settlement
func named_places() -> Array:
	var out: Array = _settlements()
	var taken := PackedStringArray()
	for r_v: Variant in out:
		taken.append(str((r_v as Array)[1]))
	var sts: Dictionary = (region.call("se") as Dictionary).get("stations", {})
	for ks_v: Variant in SbSites.all_stations():
		var sid := str((ks_v as Array)[1])
		var p: Vector2 = scene.call("station_point", sid)
		var nm := "The Sill" if sid == "sill" else short_name(str((sts.get(sid, {}) as Dictionary).get("name", sid.replace("-", " ").capitalize())))
		if p.x != INF and not taken.has(nm):
			out.append([p, nm, STATION_COL, 45.0])
	var ky: Node = scene.get("kyrene")
	if ky != null:
		var hosts: Dictionary = ky.get("hosts")
		for id: String in hosts:
			var nm := "Darling" if id == "kf-darling" else "Kyrene: " + id.trim_prefix("kf-").replace("-", " ")
			out.append([(hosts[id] as Node).get("origin"), nm, TOWN_COL if id == "kf-darling" else WRECK_COL, 70.0])
	return out


func _settlements() -> Array:
	var out: Array = []
	var tw: Node = scene.get("towns")
	if tw != null:
		var recs: Dictionary = (tw.get("places") as Dictionary).get("settlements", {})
		var ts: Dictionary = tw.get("towns")
		for id: String in ts:
			var base := id.get_slice("/", 0)
			var nm := short_name(str((recs.get(base, {}) as Dictionary).get("name", base)))
			if id.contains("/"):
				nm += ": " + id.get_slice("/", 1)
			out.append([(ts[id] as Dictionary)["origin"], nm, TOWN_COL, 60.0])
	return out


## a name up to its first dash, colon, comma or bracket ("The Loom: ..." -> "The Loom")
static func short_name(s: String) -> String:
	for sep: String in [" — ", ":", ",", " ("]:
		s = s.get_slice(sep, 0)
	return s.strip_edges()


func _relabel() -> void:
	_clear_labels()
	var c := _labels_at
	_draw_waters(c, RELIEF_SPAN)
	places_drawn = 0
	_label_boxes.clear()
	for r_v: Variant in named_places():
		var r: Array = r_v
		var p: Vector2 = r[0]
		if p.distance_to(c) < RELIEF_SPAN:
			mm.add_disc(p.x, p.y, r[3], {"col": r[2], "name": r[1]})
			mm.add_label(p.x, _label_z(p, str(r[1])), r[1], {"size": 10})
			places_drawn += 1


## where a place's name goes: over its disc, or under it or a line further off where another name stands already (metres on the
## map at zoom 1: a letter is about LETTER_W wide, a line LINE_H high)
const LETTER_W := 130.0
const LINE_H := 260.0
var _label_boxes: Array[Rect2] = []


func _label_z(p: Vector2, nm: String) -> float:
	var w := LETTER_W * float(nm.length())
	var z := p.y - 140.0
	for dz: float in [-140.0, 330.0, -400.0, 590.0, -660.0]:
		var b := Rect2(p.x - w * 0.5, p.y + dz - LINE_H * 0.5, w, LINE_H)
		if not _label_boxes.any(func(o: Rect2) -> bool: return o.intersects(b)):
			z = p.y + dz
			_label_boxes.append(b)
			break
	return z


## the eye 60 m back and 30 m up from a scene point, looking at it
func _fly(sx: float, sz: float, _gy := INF) -> void:
	scene.set("walk_mode", false)
	scene.call("jump_to", sx, sz, 30.0)
	var gy := float(region.call("height_at", sx, sz))
	var cam: Camera3D = scene.get("cam")
	var tgt: Vector3 = region.call("scene_to_local", Vector3(sx, gy + 2.0, sz))
	var back := Vector3(cam.global_transform.basis.z.x, 0.0, cam.global_transform.basis.z.z)
	back = back.normalized() if back.length() > 1e-3 else Vector3(0, 0, 1)
	var eye := tgt + back * 60.0
	eye.y = maxf(gy + 30.0, float(scene.call("height_at", eye.x, eye.z)) + 8.0)
	scene.call("_look_from", eye, tgt)


func _on_map_picked(xz: Vector2, shift: bool, _rec: Dictionary) -> void:
	_fly(xz.x, xz.y)
	if shift:
		var p: Vector3 = region.call("scene_to_local", Vector3(xz.x, 0.0, xz.y))
		scene.call("_place_walker", p.x, p.z)
		scene.set("walk_mode", true)
