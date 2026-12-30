extends SceneTree
## THE SE BASINS' MAP (se_basins/sb_map.gd): headless,
##   & <godot> --headless --path godot --script res://tests/se_basins_map_test.gd
## Checks, each with a negative:
##   - the relief is painted round the eye and shows the ground (its pixels vary; negative: a flat field shades flat)
##   - the places near the eye are named, Kyrene's pieces and the settlements among all of them (negative: 200 km off, none)
##   - relabelling keeps the painted relief and the zoom (negative: KratorMinimap.clear alone drops both)
##   - a click on the map flies there and Shift+click walks there (negative: neither point is where the eye began)

var scene: Node3D = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://se_basins_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	var mp: Node = scene.get("map")
	var mm: KratorMinimap = mp.get("mm") if mp != null else null
	if mm != null and (mm.relief_img == null or int(mp.get("places_drawn")) == 0) and frame < 2000:
		return false      # (the relief is painted a few rows a frame)
	ok("the scene made its map", mm != null)
	if mm != null:
		_audit(mp, mm)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _spread(img: Image) -> float:
	var lo := 9.0
	var hi := -9.0
	for j in range(0, img.get_height(), 6):
		for i in range(0, img.get_width(), 6):
			var v := img.get_pixel(i, j).get_luminance()
			lo = minf(lo, v)
			hi = maxf(hi, v)
	return hi - lo


func _audit(mp: Node, mm: KratorMinimap) -> void:
	var region: RefCounted = scene.get("region")
	var e: Vector3 = mp.call("eye_scene")
	var f: Array = mm.relief_frame
	var sp := _spread(mm.relief_img) if mm.relief_img != null else 0.0
	ok("the relief is painted round the eye and shows the ground", sp > 0.08 and e.x > float(f[0]) and e.x < float(f[1]) and e.z > float(f[2]) and e.z < float(f[3]), "luminance spread %.2f" % sp)
	var n := int(mp.get("MAP_N"))
	var H := PackedFloat32Array()
	H.resize((n + 1) * (n + 1))
	var W := PackedByteArray()
	W.resize(n * n)
	ok("negative: a flat field shades flat", _spread(mp.call("_shade", H, W, 50.0)) < 0.01)

	var names := PackedStringArray()
	for r_v: Variant in (mp.call("named_places") as Array):
		names.append(str((r_v as Array)[1]))
	ok("the places near the eye are named", int(mp.get("places_drawn")) >= 1, "%d of %d" % [int(mp.get("places_drawn")), names.size()])
	var want := 24 + ((scene.get("kyrene") as Node).get("hosts") as Dictionary).size() + ((scene.get("towns") as Node).get("towns") as Dictionary).size()
	var once := {}
	for nm: String in names:
		once[nm] = true
	var boxes: Array = mp.get("_label_boxes")
	var hit := 0
	for i in boxes.size():
		for k in range(i + 1, boxes.size()):
			hit += 1 if (boxes[i] as Rect2).intersects(boxes[k]) else 0
	ok("no two names on the map stand on each other", hit == 0 and boxes.size() == int(mp.get("places_drawn")), "%d names placed, %d clash" % [boxes.size(), hit])
	ok("each is named once", once.size() == names.size())
	ok("the stations, Kyrene's pieces and the settlements are among them (%d, one station its town's own)" % want, names.size() == want - 1 and names.has("The Sill") and names.has("Darling") and names.has("Kyrene: wreck") and names.has("Ostrukh-on-Water"), ", ".join(names))
	mm.zoom = 3.0
	mp.call("_relabel")
	ok("relabelling keeps the relief and the zoom", mm.relief_tex != null and is_equal_approx(mm.zoom, 3.0) and mm.records.size() > 0)
	mp.set("_labels_at", Vector2(e.x + 200000.0, e.z))
	mp.call("_relabel")
	ok("negative: 200 km off no place is named", int(mp.get("places_drawn")) == 0)
	mp.set("_labels_at", Vector2(e.x, e.z))
	mm.clear()
	ok("negative: clear alone drops both", mm.relief_tex == null and is_equal_approx(mm.zoom, 1.0))

	var a := Vector2(e.x + 1800.0, e.z + 900.0)
	mp.call("_on_map_picked", a, false, {})
	var e1: Vector3 = mp.call("eye_scene")
	var over := e1.y - float(region.call("height_at", e1.x, e1.z))
	ok("a click flies there", not bool(scene.get("walk_mode")) and Vector2(e1.x, e1.z).distance_to(a) < 80.0 and over > 5.0, "%.0f m off, %.0f m up" % [Vector2(e1.x, e1.z).distance_to(a), over])
	var b := Vector2(e.x - 1500.0, e.z + 700.0)
	mp.call("_on_map_picked", b, true, {})
	var e2: Vector3 = mp.call("eye_scene")
	ok("Shift+click walks there", bool(scene.get("walk_mode")) and Vector2(e2.x, e2.z).distance_to(b) < 2.0, "%.1f m off" % Vector2(e2.x, e2.z).distance_to(b))
	ok("negative: neither is where the eye began", Vector2(e.x, e.z).distance_to(a) > 1000.0 and Vector2(e.x, e.z).distance_to(b) > 1000.0)
