extends SceneTree
## Airuna stage A1 + Hill Talei kit integration headless test:
##   & <godot> --headless --path godot --script res://tests/airuna_test.gd

const D := "res://data/airuna/"
const REQUIRED_FILES := [
	D + "ground.json", D + "near.bin", D + "mid.bin", D + "wide.bin",
	D + "near_wet.bin", D + "mid_wet.bin",
	D + "near_clim.bin", D + "mid_clim.bin", D + "wide_clim.bin",
	"res://data/ehighlands/height.f32",
	"res://data/ground_layers/ehighlands/layers.json",
	"res://airuna.tscn",
]
const HtMaterials := preload("res://hill_talei/ht_materials.gd")
const HtTown := preload("res://hill_talei/ht_town.gd")

var scene: Node3D = null
var frame := 0
var passes := 0
var fails := 0
var _walk_check_done := false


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
	ok("Airuna Stage A1 files and ehighlands region assets exist", missing.is_empty(), ", ".join(missing))
	if not missing.is_empty():
		quit(1)
		return
	scene = (load("res://airuna.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _physics_process(_dt: float) -> bool:
	frame += 1
	if frame == 3:
		_check_ground()
		_check_life()
		_check_ht_town_batching()
		var labels := _count_class(scene.get("world_root"), "Label3D")
		ok("no Label3D text in Airuna world (%d)" % labels, labels == 0)
		scene.call("_place_walker", 0.0, 0.0)
	if frame > 3 and frame < 80:
		var ws: CharacterBody3D = scene.get("walker")
		ws.velocity = Vector3(0.0, -3.0, 0.0)
		ws.move_and_slide()
	if frame == 80 and not _walk_check_done:
		_walk_check_done = true
		var w: CharacterBody3D = scene.get("walker")
		var gy: float = scene.call("height_at", w.global_position.x, w.global_position.z)
		ok("walker settles onto Airuna's valley floor (on_floor=%s, %.2f m)" % [w.is_on_floor(), w.global_position.y - gy],
			w.is_on_floor() and absf(w.global_position.y - gy) < 0.6)
		print("Airuna: %d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false


func _check_ground() -> void:
	var m: Dictionary = scene.get("metrics")
	ok("Airuna ground loads (%d ms)" % int(m.get("ground_ms", -1)), bool(m.get("ground_loaded", false)))
	var g: RefCounted = scene.get("ground")
	var meta: Dictionary = g.get("meta")
	var px: Vector2 = g.get("site_px")
	ok("Airuna seat matches px (1032, 1050) (got %s)" % str(px), px.distance_to(Vector2(1032.0, 1050.0)) < 0.01)
	var datum := float(meta.get("datum_m", 0.0))
	ok("Airuna datum inside 2350..3000 m (%.1f m)" % datum, datum >= 2350.0 and datum <= 3000.0)
	ok("Airuna far region is ehighlands", str(g.get("region_dir")) == "res://data/ehighlands/")
	var ribbons := int((scene.get("stats") as Dictionary).get("water_ribbons", 0))
	ok("Airuna valley streams baked (ribbons=%d)" % ribbons, ribbons >= 1)


func _check_life() -> void:
	ok("Airuna omits Guari llama fauna (fauna == null)", scene.get("fauna") == null)


func _check_ht_town_batching() -> void:
	var mats: Dictionary = HtMaterials.new().build(str(scene.get("repo_root")))
	var ht := HtTown.new()
	ht.set("laid", {
		"centre": [0.0, 0.0],
		"fixed": [
			{"id": "ai.sanctuary", "kind": "sanctuary", "x": 0.0, "z": -60.0, "yaw": 0.0},
			{"id": "ai.council", "kind": "council", "x": 45.0, "z": -55.0, "yaw": 0.2},
			{"id": "ai.nuraghe", "kind": "nuraghe", "x": -55.0, "z": -55.0, "yaw": 0.0},
			{"id": "ai.stele", "kind": "stele", "x": 18.0, "z": -38.0, "yaw": 0.0, "name": "lurta"},
			{"id": "ai.circle", "kind": "circle", "x": -35.0, "z": 25.0, "yaw": 0.0},
		],
		"forges": [{"id": "ai.forge.0", "kind": "forge", "x": 75.0, "z": 10.0, "yaw": 0.0}],
		"lots": [
			{"id": "ai.lot.0", "key": "ht_baserri_small", "x": -20.0, "z": -15.0, "ry": 0.0},
			{"id": "ai.lot.1", "key": "ht_baserri", "x": 20.0, "z": -15.0, "ry": 1.57},
			{"id": "ai.lot.2", "key": "ht_baserri_lord", "x": -65.0, "z": 10.0, "ry": 0.5},
			{"id": "ai.lot.3", "key": "ht_txabola", "x": 65.0, "z": -45.0, "ry": -0.4},
			{"id": "ai.lot.4", "key": "ht_shrine", "x": -10.0, "z": 35.0, "ry": 0.0},
			{"id": "ai.lot.5", "key": "ht_store", "x": 35.0, "z": 35.0, "ry": 0.0},
			{"id": "ai.lot.6", "key": "ht_fold", "x": 55.0, "z": 35.0, "ry": 0.0},
			{"id": "ai.lot.7", "key": "ht_threshing", "x": 10.0, "z": 55.0, "ry": 0.0},
		],
	})
	var test_root := Node3D.new()
	test_root.name = "HtBatchTest"
	scene.get("town_root").add_child(test_root)
	ht.build(test_root, mats, func(x: float, z: float) -> float: return scene.call("height_at", x, z))
	var ts: Dictionary = ht.get("stats") as Dictionary
	var n_plaques := _count_named(test_root, "Plaque")
	var n_wheels := get_nodes_in_group("kspin").size()
	var trimesh_n := _count_trimesh(scene.get("world_root"))
	ok("HtTown batches all Hill Talei kit pieces cleanly (chunks=%d, pieces=%d, shapes=%d, plaques=%d, wheels=%d)" % [
		int(ts.get("chunks", 0)), int(ts.get("pieces", 0)), int(ts.get("shapes", 0)), n_plaques, n_wheels],
		int(ts.get("chunks", 0)) >= 1 and int(ts.get("pieces", 0)) == 14 and int(ts.get("shapes", 0)) > 100 and n_plaques >= 4 and n_wheels >= 1)
	ok("zero ConcavePolygonShape3D under Airuna world root (%d)" % trimesh_n, trimesh_n == 0)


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
