extends SceneTree
## THE MAP AND THE PINS of the open Xanadu (xanadu/xa_map_pins.gd; the owner, 2026-12-08: "make minimap functional. give me
## ability to drop pin and save coordinates to place sites and objects"). Headless, on the drawn Xanadu sphere:
##   & <godot> --headless --path <abs godot> --script res://tests/xanadu_map_pins_test.gd '--' --drawn --no-grass
## Checks, each with a negative:
##   - the map's relief is painted round the eye and shows the ground (its pixels vary; negative: a flat field shades flat)
##   - the map's viewer is the eye in the scene frame (negative: the rebased local camera is not)
##   - a pin dropped at a town carries its ground, its sphere point (scene + off) and the town as nearest; it is written to its
##     file and read back the same (negative: a file not written holds none)
##   - the ray under the screen's centre meets the ground (negative: looking at the sky it meets none)
##   - a double-click on the view drops a pin and a single click does not; Del removes one from the file
## The test writes its pins to user://, never the owner's openworld/xanadu-sphere/pins.json.

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0
var _stage := 0
const OFF := Vector2(-238000.0, -64200.0)     # sphere = scene + OFF
const TEST_PINS := "user://xanadu_pins_test.json"
const XaMapPins := preload("res://xanadu/xa_map_pins.gd")


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_PINS))
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	var mp: Node = scene.get("map_pins")
	if mp == null:
		ok("the scene made its map and pins", false)
		return _end()
	if _stage == 0:
		mp.set("pins_path", TEST_PINS)
		mp.call("_load")
		_stage = 1
		return false
	var mm: KratorMinimap = mp.get("mm")
	# the relief is painted over MAP_N / ROWS_PER_FRAME frames
	if mm.relief_img == null and frame < 2000:
		return false
	_audit(mp, mm)
	return _end()


func _end() -> bool:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _audit(mp: Node, mm: KratorMinimap) -> void:
	var region: RefCounted = scene.get("region")
	var e: Vector3 = mp.call("eye_scene")
	# 1. the relief round the eye
	var rf: Array = mm.relief_frame
	var inside := e.x > float(rf[0]) and e.x < float(rf[1]) and e.z > float(rf[2]) and e.z < float(rf[3])
	var img: Image = mm.relief_img
	var cols := {}
	for j in range(0, img.get_height(), 6):
		for i in range(0, img.get_width(), 6):
			cols[img.get_pixel(i, j).to_html(false)] = true
	ok("the map's relief is painted round the eye and shows the ground", img != null and inside and cols.size() > 40, "%d colours over %dx%d, frame %s, eye %.0f, %.0f" % [cols.size(), img.get_width(), img.get_height(), str(rf), e.x, e.z])
	var n: int = XaMapPins.MAP_N
	var H := PackedFloat32Array()
	H.resize((n + 1) * (n + 1))
	H.fill(100.0)
	var W := PackedByteArray()
	W.resize(n * n)
	var keep: PackedByteArray = mp.get("_job_O")
	var O := PackedByteArray()
	O.resize(n * n)
	mp.set("_job_O", O)
	var flat: Image = mp.call("_shade", H, W, 50.0)
	mp.set("_job_O", keep)
	var fc := {}
	for j in range(0, n, 6):
		for i in range(0, n, 6):
			fc[flat.get_pixel(i, j).to_html(false)] = true
	ok("  negative: a flat field shades flat", fc.size() == 1, "%d colours" % fc.size())
	# 1b. the rivers and streams: round a point of Ālph the map draws it and names it in the water's colour
	var alph: Dictionary = {}
	for S_v: Variant in ((scene.get("region") as RefCounted).get("region_streams") as Array):
		if str((S_v as Dictionary)["id"]) == "xd.river.0":
			alph = S_v
	var ap: Array = (alph.get("pts", [[0.0, 0.0]]) as Array)[int((alph.get("pts", [0]) as Array).size() / 2)]
	var keep_at: Vector2 = mp.get("_labels_at")
	mp.set("_labels_at", Vector2(float(ap[0]), float(ap[1])))
	mp.call("_relabel")
	var wd: Vector2i = mp.get("waters_drawn")
	var named := false
	var strips := 0
	for r: Dictionary in mm.records:
		if str(r.get("kind", "")) == "label" and str(r.get("text", "")) == str(alph.get("name", "?")) and r.has("text_col"):
			named = true
		if str(r.get("kind", "")) == "strip":
			strips += 1
	ok("the map draws the rivers round Ālph and names it (%d rivers, %d streams, %d line pieces)" % [wd.x, wd.y, strips], wd.x >= 1 and named and strips > 20)
	mp.set("_labels_at", Vector2(float(ap[0]) + 300000.0, float(ap[1])))
	mp.call("_relabel")
	var wd2: Vector2i = mp.get("waters_drawn")
	ok("  negative: 300 km off the rivers, none", wd2 == Vector2i.ZERO, str(wd2))
	mp.set("_labels_at", keep_at)
	mp.call("_relabel")
	# 2. the viewer, after a jump 6 km off (the origin rebases: the local frame and the scene frame part)
	var cam: Camera3D = scene.get("cam")
	scene.set("walk_mode", false)
	scene.call("jump_to", e.x + 6000.0, e.z, 120.0, false)
	mp.set("_acc", 1.0)
	mp.call("_process", 0.2)
	var e2: Vector3 = mp.call("eye_scene")
	var vd := mm.viewer_xz.distance_to(Vector2(e2.x, e2.z))
	ok("the map's viewer is the eye in the scene frame", vd < 1.0 and absf(e2.x - (e.x + 6000.0)) < 1.0, "%.2f m off, eye %.0f, %.0f" % [vd, e2.x, e2.z])
	var o: Vector2 = region.get("origin")
	var ld := mm.viewer_xz.distance_to(Vector2(cam.global_position.x, cam.global_position.z))
	ok("  negative: the rebased local camera is not (origin %s)" % str(o), o.length() > 1000.0 and ld > 1000.0, "%.0f m" % ld)
	scene.call("jump_to", e.x, e.z, 120.0, false)
	# 3. a pin at a town
	var towns: Array = scene.get("towns_table")
	var t: Dictionary = towns[0]
	var tx := float(t["sx"])
	var tz := float(t["sz"])
	var rec: Dictionary = mp.call("drop_pin", tx, tz, "test town pin")
	var gy := float(region.call("height_at", tx, tz))
	var sph: Array = rec["sphere"]
	var sph_ok := absf(float(sph[0]) - (tx + OFF.x)) < 0.2 and absf(float(sph[1]) - (tz + OFF.y)) < 0.2
	ok("a pin at a town carries its ground, its sphere point and the town", absf(float(rec["ground"]) - gy) < 0.02 and sph_ok and str(rec["town"]) == str(t["name"]) and float(rec["town_m"]) < 1.0, str(rec))
	var path := ProjectSettings.globalize_path(TEST_PINS)
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	var back: Array = (doc as Dictionary).get("pins", []) if doc is Dictionary else []
	ok("  it is written to its file and read back the same", back.size() == 1 and str((back[0] as Dictionary)["name"]) == "test town pin" and float(((back[0] as Dictionary)["scene"] as Array)[0]) == float((rec["scene"] as Array)[0]), "%d in %s" % [back.size(), path])
	var other := ProjectSettings.globalize_path("user://xanadu_pins_none.json")
	ok("  negative: a file not written holds none", not FileAccess.file_exists(other))
	# 4. the ray under the screen's centre
	var eye_l: Vector3 = region.call("scene_to_local", Vector3(tx + 80.0, gy + 60.0, tz + 80.0))
	scene.call("_look_from", eye_l, region.call("scene_to_local", Vector3(tx, gy, tz)))
	var vs: Vector2 = root.get_visible_rect().size
	var hit: Vector3 = mp.call("ground_under_screen", vs * 0.5)
	var hd := absf(hit.y - float(region.call("height_at", hit.x, hit.z))) if hit.x != INF else INF
	var hd2 := Vector2(hit.x, hit.z).distance_to(Vector2(tx, tz)) if hit.x != INF else INF
	ok("the ray under the screen's centre meets the ground", hd < 0.3 and hd2 < 15.0, "%.2f m off the ground, %.1f m from the point looked at" % [hd, hd2])
	scene.call("_look_from", eye_l, eye_l + Vector3(0.0, 100.0, 1.0))
	var miss: Vector3 = mp.call("ground_under_screen", vs * 0.5)
	ok("  negative: looking at the sky it meets none", miss.x == INF, str(miss))
	# 5. the input
	scene.call("_look_from", eye_l, region.call("scene_to_local", Vector3(tx, gy, tz)))
	var n0: int = (mp.get("pins") as Array).size()
	var one := InputEventMouseButton.new()
	one.button_index = MOUSE_BUTTON_LEFT
	one.pressed = true
	one.position = vs * 0.5
	mp.call("handle_input", one)
	var n1: int = (mp.get("pins") as Array).size()
	var two := one.duplicate() as InputEventMouseButton
	two.double_click = true
	mp.call("handle_input", two)
	var n2: int = (mp.get("pins") as Array).size()
	ok("a double-click on the view drops a pin", n2 == n0 + 1, "%d -> %d" % [n1, n2])
	ok("  negative: a single click does not", n1 == n0)
	mp.call("delete_pin", 0)
	doc = JSON.parse_string(FileAccess.get_file_as_string(path))
	back = (doc as Dictionary).get("pins", [])
	ok("deleting a pin removes it from the file", back.size() == n2 - 1 and str((back[0] as Dictionary)["name"]) != "test town pin", "%d left" % back.size())
	# the owner's file was not touched by the test
	var own := ProjectSettings.globalize_path("res://../openworld/xanadu-sphere/pins.json")
	var own_doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(own)) if FileAccess.file_exists(own) else null
	var touched := false
	if own_doc is Dictionary:
		for p_v: Variant in ((own_doc as Dictionary).get("pins", []) as Array):
			touched = touched or str((p_v as Dictionary).get("name", "")) == "test town pin"
	ok("the owner's pins file holds no test pin", not touched)
