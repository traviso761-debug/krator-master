extends SceneTree
## Chakipunku Stages C1-C3 headless town, Salt Huaca, Dasri Caravan Serai, Nitre Yards,
## Fair-camp toggle, Hero Stations, KSimGovernance & physics test:
##   & <godot> --headless --path godot --script res://tests/chakipunku_test.gd

const D := "res://data/chakipunku/"
const REQUIRED_FILES := [
	D + "ground.json", D + "near.bin", D + "mid.bin", D + "wide.bin",
	D + "near_wet.bin", D + "mid_wet.bin",
	D + "near_clim.bin", D + "mid_clim.bin", D + "wide_clim.bin",
	D + "chakipunku-laid.json",
	"res://data/ehighlands/height.f32",
	"res://data/ground_layers/ehighlands/layers.json",
	"res://chakipunku.tscn",
]

var scene: Node3D = null
var frame := 0
var passes := 0
var fails := 0
var _walk_check_done := false
var _walk_start_x := 0.0
var _sr_x := 0.0
var _sr_z := 0.0
var _ny_x := 0.0
var _ny_z := 0.0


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
	ok("Chakipunku baked ground, chakipunku-laid.json, and ehighlands region exist", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	scene = (load("res://chakipunku.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
		var labels := _count_class(scene.get("world_root"), "Label3D")
		ok("no Label3D text in Chakipunku world (%d)" % labels, labels == 0)
		scene.call("_place_walker", 0.0, 0.0)
	if frame > 3 and frame < 60:
		var ws: CharacterBody3D = scene.get("walker")
		ws.velocity = Vector3(0.0, -3.0, 0.0)
		ws.move_and_slide()
	if frame == 60:
		var w: CharacterBody3D = scene.get("walker")
		var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
		ok("walker settles onto Salt-Fair Plaza (on_floor=%s, %.2f m)" % [w.is_on_floor(), w.global_position.y - gy],
			w.is_on_floor() and absf(w.global_position.y - gy) < 0.6)
		_walk_start_x = w.global_position.x
	if frame > 60 and frame < 140:
		var wm: CharacterBody3D = scene.get("walker")
		wm.velocity = Vector3(-4.5, -3.0, 0.0)
		wm.move_and_slide()
	if frame == 140:
		var w2: CharacterBody3D = scene.get("walker")
		var gy2: float = scene.call("height_at", w2.global_position.x, w2.global_position.z)
		var dx := _walk_start_x - w2.global_position.x
		ok("walker crosses Salt-Fair Plaza toward Salt Huaca (dx=%.1f m, on_floor=%s)" % [dx, w2.is_on_floor()],
			w2.is_on_floor() and dx > 3.0 and absf(w2.global_position.y - gy2) < 0.8)
		scene.call("_place_walker", _sr_x, _sr_z)
	if frame > 140 and frame < 200:
		var ws2: CharacterBody3D = scene.get("walker")
		ws2.velocity = Vector3(0.0, -3.0, 0.0)
		ws2.move_and_slide()
	if frame == 200:
		var w3: CharacterBody3D = scene.get("walker")
		var gy3: float = scene.call("height_at", w3.global_position.x, w3.global_position.z)
		ok("walker settles at East-Gate Dasri Caravan Serai (on_floor=%s, %.2f m)" % [w3.is_on_floor(), w3.global_position.y - gy3],
			w3.is_on_floor() and absf(w3.global_position.y - gy3) < 0.8)
		scene.call("_place_walker", _ny_x, _ny_z)
	if frame > 200 and frame < 260:
		var ws3: CharacterBody3D = scene.get("walker")
		ws3.velocity = Vector3(0.0, -3.0, 0.0)
		ws3.move_and_slide()
	var fn: Variant = scene.get("fauna")
	var fn_done: bool = fn == null or bool(fn.call("poll"))
	if frame == 260 and not _walk_check_done:
		_walk_check_done = true
		var w4: CharacterBody3D = scene.get("walker")
		var gy4: float = scene.call("height_at", w4.global_position.x, w4.global_position.z)
		ok("walker settles beside Saltpeter Nitre Yard (on_floor=%s, %.2f m)" % [w4.is_on_floor(), w4.global_position.y - gy4],
			w4.is_on_floor() and absf(w4.global_position.y - gy4) < 0.8)
	if _walk_check_done and (fn_done or frame >= 700):
		var fst: Dictionary = fn.get("stats") as Dictionary if fn != null else {}
		var miss: Array = fst.get("missing", []) as Array
		ok("Guari llama fauna ready at Chakipunku (herds=%d, llamas=%d, missing=%d)" % [
			int(fst.get("herds", 0)), int(fst.get("llamas", 0)), miss.size()],
			fn_done and int(fst.get("llamas", 0)) >= 20 and miss.is_empty())
		print("Chakipunku: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _check_ground() -> void:
	var m: Dictionary = scene.get("metrics")
	ok("Chakipunku ground loads (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)))
	var g: RefCounted = scene.get("ground")
	var meta: Dictionary = g.get("meta")
	var px: Vector2 = g.get("site_px")
	ok("Chakipunku seat matches px (1170, 867) (got %s)" % str(px), px.distance_to(Vector2(1170.0, 867.0)) < 0.01)
	var datum := float(meta.get("datum_m", 0.0))
	ok("Chakipunku datum inside 2100..2650 m (%.1f m)" % datum, datum >= 2100.0 and datum <= 2650.0)
	ok("Chakipunku far region is ehighlands", str(g.get("region_dir")) == "res://data/ehighlands/")


func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	var chunks := int(st.get("town_chunks", 0))
	var pieces := int(st.get("town_pieces", 0))
	var shapes := int(st.get("town_shapes", 0))
	ok("Chakipunku town builds into chunks (chunks=%d, pieces=%d, shapes=%d)" % [chunks, pieces, shapes],
		bool(m.get("town_loaded", false)) and chunks >= 8 and pieces >= 220 and shapes >= 300)

	var ck_town: RefCounted = scene.get("town")
	var laid: Dictionary = ck_town.get("laid") as Dictionary
	var census: Dictionary = laid.get("census", {}) as Dictionary
	var pop := int(census.get("people", 0))
	ok("Urban census fits ~1.3k target (%d people)" % pop, pop >= 1100 and pop <= 1650)

	var roads_out: Array = laid.get("roads_out", []) as Array
	var hamlets: Array = laid.get("hamlets", []) as Array
	var camps: Array = laid.get("camps", []) as Array
	var fair_camps: Array = laid.get("fair_camps", []) as Array
	ok("Country roads, 9 hamlets, 2 harvester camps & 2 Dasri fair camps present (roads=%d, hamlets=%d, camps=%d, fair=%d)" % [
		roads_out.size(), hamlets.size(), camps.size(), fair_camps.size()],
		roads_out.size() == 4 and hamlets.size() == 9 and camps.size() == 2 and fair_camps.size() == 2)

	var p_on := int(scene.call("set_fair_active", true))
	var fr: Node3D = ck_town.get("fair_camps_root") as Node3D
	var vis_on := fr != null and fr.visible
	var p_off := int(scene.call("set_fair_active", false))
	var vis_off := fr != null and not fr.visible
	ok("Live toggle switches Autumn Dasri Salt-Fair camps on/off cleanly (on=%d, off=%d)" % [p_on, p_off],
		vis_on and vis_off and p_on >= 10 and p_off == 0)

	var serai := scene.call("_find_laid_rec", "fixed", "ck.serai.dasri") as Dictionary
	var ny0 := scene.call("_find_laid_rec", "fixed", "ck.nitre.0") as Dictionary
	_sr_x = float(serai.get("x", 146.0))
	_sr_z = float(serai.get("z", 6.0)) + 16.0
	_ny_x = float(ny0.get("x", 165.0))
	_ny_z = float(ny0.get("z", -135.0)) + 15.0

	var ck_host: Variant = scene.get("host")
	var host_title := str(ck_host.get("map_title")) if ck_host != null else ""
	ok("Chakipunku dedicated CkHost mounted (%s)" % host_title, ck_host != null and host_title.find("CHAKIPUNKU") >= 0)
	ok("KSimGovernance wired onto guari polity", scene.get("governance") != null and str(scene.call("_settlement_polity_id")) == "guari")
	ok("Chakipunku 3 hero stations mounted (count=%d)" % int(m.get("hero_stations", 0)), int(m.get("hero_stations", 0)) == 3)

	var trimesh_n := _count_trimesh(scene.get("world_root"))
	ok("zero ConcavePolygonShape3D under Chakipunku world root (%d)" % trimesh_n, trimesh_n == 0)
	var plaques := _count_named(scene.get("town_root"), "Plaque")
	ok("Qori khipu lintel plaques carved (plaques=%d)" % plaques, plaques >= 2)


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
