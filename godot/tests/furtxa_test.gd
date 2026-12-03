extends SceneTree
## Furtxa Stages F1-F4 headless village, cyclopean nuraghe, 4 wind-bloomeries, burdinola forges,
## Tumak cliff tombs, zero llamas, KSimGovernance & walker test:
##   & <godot> --headless --path godot --script res://tests/furtxa_test.gd

const D := "res://data/furtxa/"
const REQUIRED_FILES := [
	D + "ground.json", D + "near.bin", D + "mid.bin", D + "wide.bin",
	D + "near_wet.bin", D + "mid_wet.bin",
	D + "near_clim.bin", D + "mid_clim.bin", D + "wide_clim.bin",
	D + "furtxa-laid.json",
	"res://data/ehighlands/height.f32",
	"res://data/ground_layers/ehighlands/layers.json",
	"res://furtxa.tscn",
]

var scene: Node3D = null
var frame := 0
var passes := 0
var fails := 0
var _walk_check_done := false
var _nr_x := -38.0
var _nr_z := -16.0
var _bl_x := -132.0
var _bl_z := -72.0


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
	ok("Furtxa baked ground, furtxa-laid.json, and ehighlands region exist", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	scene = (load("res://furtxa.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
		var labels := _count_class(scene.get("world_root"), "Label3D")
		ok("no Label3D text in Furtxa world (%d)" % labels, labels == 0)
		scene.call("_place_walker", 0.0, 0.0)
	if frame > 3 and frame < 60:
		var ws: CharacterBody3D = scene.get("walker")
		ws.velocity = Vector3(0.0, -3.0, 0.0)
		ws.move_and_slide()
	if frame == 60:
		var w: CharacterBody3D = scene.get("walker")
		var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
		ok("walker settles onto Furtxa Forge Plaza (on_floor=%s, %.2f m)" % [w.is_on_floor(), w.global_position.y - gy],
			w.is_on_floor() and absf(w.global_position.y - gy) < 0.6)
		scene.call("_place_walker", _nr_x, _nr_z)
	if frame > 60 and frame < 120:
		var ws2: CharacterBody3D = scene.get("walker")
		ws2.velocity = Vector3(0.0, -3.0, 0.0)
		ws2.move_and_slide()
	if frame == 120:
		var w2: CharacterBody3D = scene.get("walker")
		var gy2: float = scene.call("height_at", w2.global_position.x, w2.global_position.z)
		ok("walker settles beside Crest Nuraghe (on_floor=%s, %.2f m)" % [w2.is_on_floor(), w2.global_position.y - gy2],
			w2.is_on_floor() and absf(w2.global_position.y - gy2) < 0.8)
		scene.call("_place_walker", _bl_x, _bl_z)
	if frame > 120 and frame < 180:
		var ws3: CharacterBody3D = scene.get("walker")
		ws3.velocity = Vector3(0.0, -3.0, 0.0)
		ws3.move_and_slide()
	var fn: Variant = scene.get("fauna")
	var fn_done: bool = fn == null or bool(fn.call("poll"))
	if frame == 180 and not _walk_check_done:
		_walk_check_done = true
		var w3: CharacterBody3D = scene.get("walker")
		var gy3: float = scene.call("height_at", w3.global_position.x, w3.global_position.z)
		ok("walker settles beside Wind-Bloomery terrace (on_floor=%s, %.2f m)" % [w3.is_on_floor(), w3.global_position.y - gy3],
			w3.is_on_floor() and absf(w3.global_position.y - gy3) < 0.8)
	if _walk_check_done and (fn_done or frame >= 900):
		var fst: Dictionary = fn.get("stats") as Dictionary if fn != null else {}
		var miss: Array = fst.get("missing", []) as Array
		var species_arr: Array = fn.get("SPECIES") as Array if fn != null else []
		ok("Hill Talei upland fauna ready at Furtxa (total=%d, missing=%d, zero llamas)" % [
			int(fst.get("total", 0)), miss.size()],
			fn_done and int(fst.get("total", 0)) >= 20 and not species_arr.has("cushion-llama") and miss.is_empty())
		print("Furtxa: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _check_ground() -> void:
	var m: Dictionary = scene.get("metrics")
	ok("Furtxa ground loads (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)))
	var g: RefCounted = scene.get("ground")
	var meta: Dictionary = g.get("meta")
	var px: Vector2 = g.get("site_px")
	ok("Furtxa seat matches px (1038, 1024) (got %s)" % str(px), px.distance_to(Vector2(1038.0, 1024.0)) < 0.01)
	var datum := float(meta.get("datum_m", 0.0))
	ok("Furtxa datum inside 3350..3950 m (%.1f m)" % datum, datum >= 3350.0 and datum <= 3950.0)
	ok("Furtxa far region is ehighlands", str(g.get("region_dir")) == "res://data/ehighlands/")


func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var chunks := int(st.get("town_chunks", 0))
	var pieces := int(st.get("town_pieces", 0))
	var shapes := int(st.get("town_shapes", 0))
	ok("Furtxa village builds into chunks (chunks=%d, pieces=%d, shapes=%d)" % [chunks, pieces, shapes],
		bool(m.get("town_loaded", false)) and chunks >= 5 and pieces >= 60 and shapes >= 120)

	var fx_town: RefCounted = scene.get("town")
	var laid: Dictionary = fx_town.get("laid") as Dictionary
	var census: Dictionary = laid.get("census", {}) as Dictionary
	var pop := int(census.get("people", 0))
	ok("Village census fits ~320 ironworkers/guards (%d people)" % pop, pop >= 200 and pop <= 450)
	ok("4 wind-bloomeries, 6 stores, Tumak tombs, 4 hamlets & 2 camps present",
		(laid.get("bloomeries", []) as Array).size() == 4 and
		(laid.get("stores", []) as Array).size() >= 4 and
		(laid.get("tombs", []) as Array).size() >= 1 and
		(laid.get("hamlets", []) as Array).size() == 4 and
		(laid.get("camps", []) as Array).size() == 2)

	var nr := scene.call("_find_laid_rec", "fixed", "fx.nuraghe.crest") as Dictionary
	var bl0 := scene.call("_find_laid_rec", "bloomeries", "fx.bloomery.0") as Dictionary
	_nr_x = float(nr.get("x", -38.0))
	_nr_z = float(nr.get("z", -30.0)) + 14.0
	_bl_x = float(bl0.get("x", -132.0))
	_bl_z = float(bl0.get("z", -88.0)) + 15.0

	var fx_host: Variant = scene.get("host")
	var host_title := str(fx_host.get("map_title")) if fx_host != null else ""
	ok("Furtxa HtHost mounted (%s)" % host_title, fx_host != null and host_title.find("FURTXA") >= 0)
	ok("KSimGovernance wired onto airuna polity", scene.get("governance") != null and str(scene.call("_settlement_polity_id")) == "airuna")
	ok("Furtxa 2 hero stations mounted (count=%d)" % int(m.get("hero_stations", 0)), int(m.get("hero_stations", 0)) == 2)

	var trimesh_n := _count_trimesh(scene.get("world_root"))
	ok("zero ConcavePolygonShape3D under Furtxa world root (%d)" % trimesh_n, trimesh_n == 0)
	var plaques := _count_named(scene.get("town_root"), "Plaque")
	ok("Talei lintel plaques carved (plaques=%d)" % plaques, plaques >= 10)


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
