extends SceneTree
## A page read for its parts leaves the running scene's weather, wind and clock alone (krator/world_import.gd build's
## to_scene; xanadu/xa_opal.gd reads five station pages on the plants' library worker), and a worker that does load presets
## never swaps the Atmos dictionaries under the main thread's reads (krator/atmos.gd load_presets):
##   godot --headless --path godot --script res://tests/atmos/atmos_library_read_test.gd

const PAGE := "res://data/biome-testbed/opalvalley/glacier/world.json"
const READ_MS := 5000
var fails := 0
var passes := 0
var frame := 0
var stop := false


func ok(name: String, good: bool) -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name)


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 2:
		return false
	var A: Node = root.get_node("Atmos")
	var W0: Dictionary = A.get("W")
	var wind0: Dictionary = (A.get("wind") as Dictionary).duplicate(true)
	var clock0: Dictionary = (A.get("clock") as Dictionary).duplicate(true)
	var t0 := float(A.get("t"))
	var KW: GDScript = load("res://krator/world_import.gd")
	var w: Node3D = KW.call("build", PAGE, false)
	ok("the page is read (its items)", w != null and w.get_node_or_null("Items") != null)
	ok("its weather, wind and clock stay off the scene's", is_same(W0, A.get("W")) and wind0 == A.get("wind")
		and clock0 == A.get("clock") and float(A.get("t")) == t0 and not bool(A.get("weather_on")))
	w.free()
	var w2: Node3D = KW.call("build", PAGE)
	ok("  negative: the same page built as the scene's sets them", bool(A.get("weather_on")) and not is_same(W0, A.get("W")))
	w2.free()
	# the crash's own shape: presets loaded over and over on a worker, the weather read on the main thread
	var W1: Dictionary = A.get("W")
	var at: Dictionary = (JSON.parse_string(FileAccess.get_file_as_string(PAGE)) as Dictionary)["atmos"]
	var n := [0]
	var id := WorkerThreadPool.add_task(func() -> void:
		while not stop and n[0] < 20000:
			A.call("load_presets", at)
			n[0] += 1)
	var bad := 0
	var end := Time.get_ticks_msec() + READ_MS
	while Time.get_ticks_msec() < end:
		for i in 1000:
			var W: Dictionary = A.get("W")
			if not is_same(W, W1):
				bad += 1
	stop = true
	WorkerThreadPool.wait_for_task_completion(id)
	ok("a worker's %d loads never swap the weather under a read (%d swapped)" % [n[0], bad], n[0] > 0 and bad == 0)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
