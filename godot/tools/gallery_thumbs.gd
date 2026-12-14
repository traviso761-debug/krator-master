extends SceneTree
## The Gallery's and the home screen's card pictures (data/home/thumbs/<id>.jpg, the entry id with ":" as "_"): opens one
## Gallery entry the way the Gallery does (KratorGalleryNav.open_entry, so the scene gets its pending entry: the biome
## and station, the kit, the collection, the lab's tab), waits for it to settle, hides the HUD and saves a 384x216 JPEG
## of the window, the size and framing of the pictures already there. Windowed (it needs the GPU):
##   <godot> --path godot --resolution 1280x720 --script res://tools/gallery_thumbs.gd -- --id=biome:deeps --out=<abs .jpg>
##       [--wait=<seconds after the scene is up, default 10>] [--timeout=<seconds, default 240>]
##   <godot> --headless --path godot --script res://tools/gallery_thumbs.gd -- --list     (the entries with no picture)
## godot/tools/gallery_thumbs.py runs it once an entry, under a GPU lane, for every entry that has no picture.

const THUMB_DIR := "res://data/home/thumbs"
const W := 384
const H := 216

var id := ""
var out := ""
var wait_s := 10.0
var timeout_s := 240.0
var _t := 0.0
var _up_t := -1.0
var _target := ""
var _phase := 0           # 0 opening, 1 waiting for the scene, 2 settling, 3 HUD hidden, 4 done
var _frames := 0
var _overview_done := false
var zoom_f := 0.0          # --zoom=<f>: how far in along the overview's line of sight (default by entry kind; smaller is closer)
var poi_sel := ""          # --poi=<index or label part>: an inspector's other camera stop instead of its overview


static func thumb_path(entry_id: String) -> String:
	return "%s/%s.jpg" % [THUMB_DIR, entry_id.replace(":", "_")]


func _initialize() -> void:
	var list := false
	for raw: String in OS.get_cmdline_args() + OS.get_cmdline_user_args():
		var a := raw.strip_edges().trim_prefix("\"").trim_suffix("\"")
		if a == "--list":
			list = true
		elif a.begins_with("--id="):
			id = a.trim_prefix("--id=")
		elif a.begins_with("--out="):
			out = a.trim_prefix("--out=")
		elif a.begins_with("--wait="):
			wait_s = float(a.trim_prefix("--wait="))
		elif a.begins_with("--zoom="):
			zoom_f = float(a.trim_prefix("--zoom="))
		elif a.begins_with("--poi="):
			poi_sel = a.trim_prefix("--poi=")
		elif a.begins_with("--timeout="):
			timeout_s = float(a.trim_prefix("--timeout="))
	if list:
		for e in KratorGalleryNav.discover_entries():
			var eid := str(e.get("id", ""))
			print("THUMB\t%s\t%s\t%s\t%s" % [("HAVE" if FileAccess.file_exists(thumb_path(eid)) else "MISS"), eid,
				str(e.get("scene", "")), str(e.get("ready", false))])
		quit(0)
		return
	if id == "" or out == "":
		push_error("gallery_thumbs: --id=<entry id> and --out=<abs .jpg> are needed")
		quit(2)
		return
	if DisplayServer.get_name() == "headless":
		push_error("gallery_thumbs: a picture needs the GPU: run it windowed")
		quit(2)
		return


func _process(dt: float) -> bool:
	_t += dt
	if _t > timeout_s and _phase < 4:
		printerr("THUMB TIMEOUT %s (phase %d)" % [id, _phase])
		quit(3)
		return true
	match _phase:
		0:
			# let the tree's first frame pass, then open the entry as the Gallery would
			var e := KratorGalleryNav.find_entry(id)
			if e.is_empty():
				printerr("THUMB NOENTRY %s" % id)
				quit(4)
				return true
			_target = str(e.get("scene", ""))
			var err := KratorGalleryNav.open_entry(self, e)
			if err != OK:
				printerr("THUMB OPENFAIL %s err %d" % [id, err])
				quit(5)
				return true
			_phase = 1
		1:
			var cs := current_scene
			if cs != null and cs.scene_file_path == _target:
				_up_t = _t
				_phase = 2
		2:
			# a kits or objects inspector: halfway through the wait, its own "[Overview]" camera (the plaza, the fleet)
			if not _overview_done and _t - _up_t >= wait_s * 0.5:
				_overview_done = true
				_overview(current_scene)
			if _t - _up_t >= wait_s:
				_hide_hud(root)
				_frames = 0
				_phase = 3
		3:
			_frames += 1
			if _frames >= 4:
				_save()
				_phase = 4
				quit(0)
	return false


## the inspectors (kits, objects) list their camera stops on KratorHostUI, the first the whole plaza or fleet
func _overview(cs: Node) -> void:
	if cs == null or not cs.has_method("_on_poi_selected"):
		return
	var hu: Variant = cs.get("host_ui")
	if not (hu is Object) or hu == null:
		return
	var pois: Variant = (hu as Object).get("pois")
	if pois is Array and not (pois as Array).is_empty() and str(((pois as Array)[0] as Dictionary).get("label", "")).begins_with("[Overview]"):
		var poi: Dictionary = (pois as Array)[0]
		# --poi=<index or part of a label>: another of its stops (a collection laid out in one long row is a speck
		# from the overview); every stop is printed so one can be picked
		if poi_sel != "":
			for i in (pois as Array).size():
				var lbl := str(((pois as Array)[i] as Dictionary).get("label", ""))
				print("THUMB POI %d %s" % [i, lbl])
				if poi_sel.is_valid_int() and int(poi_sel) == i or not poi_sel.is_valid_int() and lbl.containsn(poi_sel) \
						and poi == (pois as Array)[0]:
					poi = (pois as Array)[i]
		cs.call("_on_poi_selected", poi)
		if poi != (pois as Array)[0] and zoom_f <= 0.0:
			print("THUMB POI %s %s" % [id, str(poi.get("label", ""))])
			return
		# one kit or collection: come in along the same line of sight (the scene keeps its yaw and pitch), so the
		# buildings fill the card rather than the plaza's paving
		var zoom := zoom_f if zoom_f > 0.0 else (0.5 if (id.begins_with("kit:") or id.begins_with("modular:")) and id != "kit:inspector" \
			else (0.6 if id.begins_with("vehicle:") and id != "vehicle:inspector" else 1.0))
		var c: Variant = cs.get("cam")
		if zoom < 1.0 and c is Camera3D and poi.get("target") is Vector3:
			var tgt: Vector3 = poi["target"]
			var cam3 := c as Camera3D
			cam3.global_position = tgt + (cam3.global_position - tgt) * zoom
		print("THUMB OVERVIEW %s zoom %.2f" % [id, zoom])


## every CanvasLayer, top-level Control and Label3D off, except the SubViewportContainers a lab draws its 3D view in and the
## Controls that hold them (their other children are hidden instead)
func _hide_hud(n: Node) -> void:
	var keep := {}
	for svc in n.find_children("*", "SubViewportContainer", true, false):
		var p: Node = svc
		while p != null:
			keep[p] = true
			p = p.get_parent()
	_hide_under(n, keep, false)
	# the inspectors' floating name tags too (in-world script is drawn as plaques, never Label3D)
	for l in n.find_children("*", "Label3D", true, false):
		(l as Label3D).visible = false


func _hide_under(n: Node, keep: Dictionary, in_ui: bool) -> void:
	for c in n.get_children():
		var ui := c is CanvasLayer or c is Control
		if ui and not keep.has(c):
			if c is CanvasLayer:
				(c as CanvasLayer).visible = false
			else:
				(c as Control).visible = false
			continue
		if c is SubViewportContainer:
			continue
		_hide_under(c, keep, in_ui or ui)


func _save() -> void:
	var img := root.get_texture().get_image()
	if img == null or img.is_empty():
		printerr("THUMB NOIMAGE %s" % id)
		return
	img.convert(Image.FORMAT_RGB8)
	var iw := img.get_width()
	var ih := img.get_height()
	# the middle 16:9 of the window
	var cw := iw
	var ch := int(round(float(iw) * 9.0 / 16.0))
	if ch > ih:
		ch = ih
		cw = int(round(float(ih) * 16.0 / 9.0))
	img = img.get_region(Rect2i((iw - cw) / 2, (ih - ch) / 2, cw, ch))
	img.resize(W, H, Image.INTERPOLATE_LANCZOS)
	DirAccess.make_dir_recursive_absolute(out.get_base_dir())
	var err := img.save_jpg(out, 0.88)
	print("THUMB SAVED %s %s err %d" % [id, out, err])
