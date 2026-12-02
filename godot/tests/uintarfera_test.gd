extends SceneTree
## Uintarfera Stages Uf1-Uf4 headless village, ruined nuraghe, fair toggle, 5 hamlets, zero llamas & physics test:
##   & <godot> --headless --path godot --script res://tests/uintarfera_test.gd

const D := "res://data/uintarfera/"
const REQUIRED_FILES := [
	D + "ground.json", D + "near.bin", D + "mid.bin", D + "wide.bin",
	D + "near_wet.bin", D + "mid_wet.bin",
	D + "near_clim.bin", D + "mid_clim.bin", D + "wide_clim.bin",
	D + "uintarfera-laid.json",
	"res://data/ehighlands/height.f32",
	"res://data/ground_layers/ehighlands/layers.json",
	"res://uintarfera.tscn",
]

var scene: Node3D = null
var frame := 0
var passes := 0
var fails := 0
var _walk_check_done := false
var _cn_x := 0.0
var _cn_z := -22.0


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
	ok("Uintarfera baked ground, uintarfera-laid.json, and ehighlands region exist", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	scene = (load("res://uintarfera.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_town()
		var labels := _count_class(scene.get("world_root"), "Label3D")
		ok("no Label3D text in Uintarfera world (%d)" % labels, labels == 0)
		scene.call("_place_walker", 0.0, 0.0)
	if frame > 3 and frame < 60:
		var ws: CharacterBody3D = scene.get("walker")
		ws.velocity = Vector3(0.0, -3.0, 0.0)
		ws.move_and_slide()
	if frame == 60:
		var w: CharacterBody3D = scene.get("walker")
		var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
		ok("walker settles onto Winter Fair Plaza (on_floor=%s, %.2f m)" % [w.is_on_floor(), w.global_position.y - gy],
			w.is_on_floor() and absf(w.global_position.y - gy) < 0.6)
		scene.call("_place_walker", _cn_x, _cn_z)
	if frame > 60 and frame < 120:
		var ws2: CharacterBody3D = scene.get("walker")
		ws2.velocity = Vector3(0.0, -3.0, 0.0)
		ws2.move_and_slide()
	var fn: Variant = scene.get("fauna")
	var fn_done: bool = fn == null or bool(fn.call("poll"))
	if frame == 120 and not _walk_check_done:
		_walk_check_done = true
		var w2: CharacterBody3D = scene.get("walker")
		var gy2: float = scene.call("height_at", w2.global_position.x, w2.global_position.z)
		ok("walker settles beside Uintarfera Council Hall (on_floor=%s, %.2f m)" % [w2.is_on_floor(), w2.global_position.y - gy2],
			w2.is_on_floor() and absf(w2.global_position.y - gy2) < 0.8)
	if _walk_check_done and (fn_done or frame >= 900):
		var fst: Dictionary = fn.get("stats") as Dictionary if fn != null else {}
		var miss: Array = fst.get("missing", []) as Array
		var species_arr: Array = fn.get("SPECIES") as Array if fn != null else []
		ok("Hill Talei upland fauna ready at Uintarfera (total=%d, missing=%d, zero llamas)" % [
			int(fst.get("total", 0)), miss.size()],
			fn_done and int(fst.get("total", 0)) >= 20 and not species_arr.has("cushion-llama") and miss.is_empty())
		print("Uintarfera: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _check_ground() -> void:
	var m: Dictionary = scene.get("metrics")
	ok("Uintarfera ground loads (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)))
	var g: RefCounted = scene.get("ground")
	var meta: Dictionary = g.get("meta")
	var px: Vector2 = g.get("site_px")
	ok("Uintarfera seat matches px (1080, 1052) (got %s)" % str(px), px.distance_to(Vector2(1080.0, 1052.0)) < 0.01)
	var datum := float(meta.get("datum_m", 0.0))
	ok("Uintarfera datum inside 2350..2950 m (%.1f m)" % datum, datum >= 2350.0 and datum <= 2950.0)


func _check_town() -> void:
	var m: Dictionary = scene.get("metrics")
	var st: Dictionary = scene.get("stats")
	ok("Uintarfera village builds into chunks (chunks=%d, pieces=%d, shapes=%d)" % [
		int(st.get("town_chunks", 0)), int(st.get("town_pieces", 0)), int(st.get("town_shapes", 0))],
		bool(m.get("town_loaded", false)) and int(st.get("town_chunks", 0)) >= 5)

	var uf_town: RefCounted = scene.get("town")
	var laid: Dictionary = uf_town.get("laid") as Dictionary
	var pop := int((laid.get("census", {}) as Dictionary).get("people", 0))
	ok("Village census fits ~310 permanent (%d people)" % pop, pop >= 200 and pop <= 450)
	ok("5 hamlets, 2 winter camps, 2 Winter Fair camps & 3 roads present",
		(laid.get("hamlets", []) as Array).size() == 5 and
		(laid.get("camps", []) as Array).size() == 2 and
		(laid.get("fair_camps", []) as Array).size() == 2 and
		(laid.get("roads_out", []) as Array).size() == 3)

	var p_on := int(scene.call("set_fair_active", true))
	var fr: Node3D = uf_town.get("fair_camps_root") as Node3D
	var vis_on := fr != null and fr.visible
	var p_off := int(scene.call("set_fair_active", false))
	var vis_off := fr != null and not fr.visible
	ok("Live toggle switches Winter Fair camps on/off cleanly (on=%d, off=%d)" % [p_on, p_off],
		vis_on and vis_off and p_on >= 10 and p_off == 0)

	var cn := scene.call("_find_laid_rec", "fixed", "uf.council") as Dictionary
	_cn_x = float(cn.get("x", 0.0))
	_cn_z = float(cn.get("z", -38.0)) + 16.0

	var uf_host: Variant = scene.get("host")
	var host_title := str(uf_host.get("map_title")) if uf_host != null else ""
	ok("Uintarfera HtHost mounted (%s)" % host_title, uf_host != null and host_title.find("UINTARFERA") >= 0)
	ok("KSimGovernance wired onto airuna polity", scene.get("governance") != null and str(scene.call("_settlement_polity_id")) == "airuna")
	ok("Uintarfera 2 hero stations mounted (count=%d)" % int(m.get("hero_stations", 0)), int(m.get("hero_stations", 0)) == 2)
	ok("zero ConcavePolygonShape3D (%d)" % _count_trimesh(scene.get("world_root")), _count_trimesh(scene.get("world_root")) == 0)
	ok("Talei lintel plaques carved", _count_named(scene.get("town_root"), "Plaque") >= 10)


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
