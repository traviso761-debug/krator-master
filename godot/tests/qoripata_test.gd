extends SceneTree
## Qoripata Stages Q1-Q3 headless town, smelters, mine adits, tollhouse, hero stations & physics test:
##   & <godot> --headless --path godot --script res://tests/qoripata_test.gd

const D := "res://data/qoripata/"
const REQUIRED_FILES := [
	D + "ground.json", D + "near.bin", D + "mid.bin", D + "wide.bin",
	D + "near_wet.bin", D + "mid_wet.bin",
	D + "near_clim.bin", D + "mid_clim.bin", D + "wide_clim.bin",
	D + "qoripata-laid.json",
	"res://data/ehighlands/height.f32",
	"res://data/ground_layers/ehighlands/layers.json",
	"res://qoripata.tscn",
]

var scene: Node3D = null
var frame := 0
var passes := 0
var fails := 0
var _walk_check_done := false
var _walk_start_z := 0.0
var _sm_x := 0.0
var _sm_z := 0.0
var _tl_x := 0.0
var _tl_z := 0.0


func ok(label: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
		print("PASS  ", label, ("  (" + detail + ")") if detail != "" else "")
	else:
		fails += 1
		print("FAIL  ", label, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	var missing: Array = []
	for f: String in REQUIRED_FILES:
		if not FileAccess.file_exists(f):
			missing.append(f)
	ok("Qoripata baked ground, qoripata-laid.json, and ehighlands region exist", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	scene = (load("res://qoripata.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
		var labels := _count_class(scene.get("world_root"), "Label3D")
		ok("no Label3D text in Qoripata world (%d)" % labels, labels == 0)
		scene.call("_place_walker", 0.0, 0.0)
	if frame > 3 and frame < 60:
		var ws: CharacterBody3D = scene.get("walker")
		ws.velocity = Vector3(0.0, -3.0, 0.0)
		ws.move_and_slide()
	if frame == 60:
		var w: CharacterBody3D = scene.get("walker")
		var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
		ok("walker settles onto Silver Plaza (on_floor=%s, %.2f m)" % [w.is_on_floor(), w.global_position.y - gy],
			w.is_on_floor() and absf(w.global_position.y - gy) < 0.6)
		_walk_start_z = w.global_position.z
	if frame > 60 and frame < 130:
		var wm: CharacterBody3D = scene.get("walker")
		wm.velocity = Vector3(0.0, -3.0, -4.5)
		wm.move_and_slide()
	if frame == 130:
		var w2: CharacterBody3D = scene.get("walker")
		var gy2: float = scene.call("height_at", w2.global_position.x, w2.global_position.z)
		var dz := _walk_start_z - w2.global_position.z
		ok("walker crosses Silver Plaza toward Assay Hall (dz=%.1f m, on_floor=%s)" % [dz, w2.is_on_floor()],
			w2.is_on_floor() and dz > 2.5 and absf(w2.global_position.y - gy2) < 0.8)
		scene.call("_place_walker", _sm_x, _sm_z)
	if frame > 130 and frame < 190:
		var ws2: CharacterBody3D = scene.get("walker")
		ws2.velocity = Vector3(0.0, -3.0, 0.0)
		ws2.move_and_slide()
	if frame == 190:
		var w3: CharacterBody3D = scene.get("walker")
		var gy3: float = scene.call("height_at", w3.global_position.x, w3.global_position.z)
		ok("walker settles outside Blowpipe Smelters Quarter (on_floor=%s, %.2f m)" % [w3.is_on_floor(), w3.global_position.y - gy3],
			w3.is_on_floor() and absf(w3.global_position.y - gy3) < 0.8)
		scene.call("_place_walker", _tl_x, _tl_z)
	if frame > 190 and frame < 250:
		var ws3: CharacterBody3D = scene.get("walker")
		ws3.velocity = Vector3(0.0, -3.0, 0.0)
		ws3.move_and_slide()
	var fn: Variant = scene.get("fauna")
	var fn_done: bool = fn == null or bool(fn.call("poll"))
	if frame == 250 and not _walk_check_done:
		_walk_check_done = true
		var w4: CharacterBody3D = scene.get("walker")
		var gy4: float = scene.call("height_at", w4.global_position.x, w4.global_position.z)
		ok("walker settles beside South Izani Tollhouse (on_floor=%s, %.2f m)" % [w4.is_on_floor(), w4.global_position.y - gy4],
			w4.is_on_floor() and absf(w4.global_position.y - gy4) < 0.8)
	if _walk_check_done and (fn_done or frame >= 700):
		var fst: Dictionary = fn.get("stats") as Dictionary if fn != null else {}
		var miss: Array = fst.get("missing", []) as Array
		ok("Guari llama fauna ready at Qoripata (herds=%d, llamas=%d, missing=%d)" % [
			int(fst.get("herds", 0)), int(fst.get("llamas", 0)), miss.size()],
			fn_done and int(fst.get("llamas", 0)) >= 20 and miss.is_empty())
		print("Qoripata: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _check_ground() -> void:
	var m: Dictionary = scene.get("metrics")
	ok("Qoripata ground loads (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)))
	var g: RefCounted = scene.get("ground")
	var meta: Dictionary = g.get("meta")
	var px: Vector2 = g.get("site_px")
	ok("Qoripata seat matches px (1097, 919) (got %s)" % str(px), px.distance_to(Vector2(1097.0, 919.0)) < 0.01)
	var datum := float(meta.get("datum_m", 0.0))
	ok("Qoripata datum inside 3150..3650 m (%.1f m)" % datum, datum >= 3150.0 and datum <= 3650.0)
	ok("Qoripata far region is ehighlands", str(g.get("region_dir")) == "res://data/ehighlands/")


func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var chunks := int(st.get("town_chunks", 0))
	var pieces := int(st.get("town_pieces", 0))
	var shapes := int(st.get("town_shapes", 0))
	ok("Qoripata town builds into chunks (chunks=%d, pieces=%d, shapes=%d)" % [chunks, pieces, shapes],
		bool(m.get("town_loaded", false)) and chunks >= 8 and pieces >= 250 and shapes >= 400)

	var qp_town: RefCounted = scene.get("town")
	var laid: Dictionary = qp_town.get("laid") as Dictionary
	var census: Dictionary = laid.get("census", {}) as Dictionary
	var pop := int(census.get("people", 0))
	ok("Urban census fits ~2.1k target (%d people)" % pop, pop >= 1900 and pop <= 2350)

	var roads_out: Array = laid.get("roads_out", []) as Array
	var hamlets: Array = laid.get("hamlets", []) as Array
	var camps: Array = laid.get("camps", []) as Array
	var guari_reach := false
	for r_v: Variant in roads_out:
		var rd: Dictionary = r_v as Dictionary
		if str(rd.get("to", "")) == "Guari" and bool(rd.get("reaches", false)):
			guari_reach = true
	ok("Country roads, Guari link, 6 hamlets & 4 seasonal camps present (roads=%d, guari=%s, hamlets=%d, camps=%d)" % [roads_out.size(), str(guari_reach), hamlets.size(), camps.size()],
		roads_out.size() == 4 and guari_reach and hamlets.size() == 6 and camps.size() == 4)

	var sm0 := scene.call("_find_laid_rec", "fixed", "qp.smelter.0") as Dictionary
	var toll := scene.call("_find_laid_rec", "fixed", "qp.tollhouse.izani") as Dictionary
	_sm_x = float(sm0.get("x", 220.0)) + 15.0
	_sm_z = float(sm0.get("z", -40.0)) + 15.0
	_tl_x = float(toll.get("x", 16.0)) + 16.0
	_tl_z = float(toll.get("z", 180.0)) + 14.0

	var qp_host: Variant = scene.get("host")
	var host_title := str(qp_host.get("map_title")) if qp_host != null else ""
	ok("Qoripata dedicated host mounted (%s)" % host_title, qp_host != null and host_title.find("QORIPATA") >= 0)
	ok("Qoripata hero stations mounted (count=%d)" % int(m.get("hero_stations", 0)), int(m.get("hero_stations", 0)) == 2)

	var trimesh_n := _count_trimesh(scene.get("world_root"))
	ok("zero ConcavePolygonShape3D under Qoripata world root (%d)" % trimesh_n, trimesh_n == 0)
	var plaques := _count_named(scene.get("town_root"), "Plaque")
	ok("Qori khipu lintel plaques carved (plaques=%d)" % plaques, plaques >= 3)


func _count_class(n: Node, cls: String) -> int:
	if n == null:
		return 0
	var c := 1 if n.is_class(cls) else 0
	for ch in n.get_children():
		c += _count_class(ch, cls)
	return c


func _count_named(n: Node, target: String) -> int:
	if n == null:
		return 0
	var c := 1 if str(n.name).begins_with(target) else 0
	for ch in n.get_children():
		c += _count_named(ch, target)
	return c


func _count_trimesh(n: Node) -> int:
	if n == null:
		return 0
	var c := 0
	if n is CollisionShape3D and (n as CollisionShape3D).shape is ConcavePolygonShape3D:
		c += 1
	for ch in n.get_children():
		c += _count_trimesh(ch)
	return c
