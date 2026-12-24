extends SceneTree
## Presets loaded from a worker reach the Atmos state on the main thread only (krator/atmos.gd load_presets):
##   godot --headless --path godot --script res://tests/atmos/atmos_thread_test.gd

const PRE := {"presets": {"clock": {"dawn": [1.0, 2.0]}, "wind": {"gustAmp": 0.9}}}
var A: Node = null
var frame := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool) -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name)


func _initialize() -> void:
	A = load("res://krator/atmos.gd").new()
	var was: Array = (A.clock["dawn"] as Array).duplicate()
	var id := WorkerThreadPool.add_task(func() -> void: A.load_presets(PRE))
	WorkerThreadPool.wait_for_task_completion(id)
	ok("a worker's presets do not touch the clock from the worker", A.clock["dawn"] == was and A.loaded_from == "")
	var B: Node = load("res://krator/atmos.gd").new()
	B.load_presets(PRE)
	ok("  negative: the same presets on the main thread are in at once", B.clock["dawn"] == [1.0, 2.0])
	ok("a page's wind keeps the default base", B.wind["gustAmp"] == 0.9 and B.wind.has("base") and is_finite(B.wind_now().x))
	B.free()


func _process(_dt: float) -> bool:
	frame += 1
	if frame < 3:
		return false
	ok("they are in by the next frames, on the main thread", A.clock["dawn"] == [1.0, 2.0] and A.loaded_from == "atmos export")
	A.free()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
