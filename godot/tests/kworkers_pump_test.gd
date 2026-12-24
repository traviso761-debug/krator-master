extends SceneTree
## KWorkers.pump (krator/kworkers.gd): a build on a worker whose render server calls are answered inside the frame, not one a frame:
##   godot --path godot --script res://tests/kworkers_pump_test.gd      in a window: with --headless the pump is off (kworkers.gd
##   says why), and what is checked is that it is
const KWorkers := preload("res://krator/kworkers.gd")
const CALLS := 150
var fails := 0
var passes := 0
var id := -1
var stage := 0
var began := 0
var plain := 0
var tick := 0
var worst := 0.0
var finished := false


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


## CALLS meshes made and asked for their surface count: every answer waits for the main thread. (Not surface_get_arrays: in a window
## that is a read back from the GPU, some milliseconds each on the main thread, and one command cannot be cut short: 2026-12-23,
## 50 frames against 82 and a frame of 19 ms)
func _work() -> void:
	var got := 0
	for i in CALLS:
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3(0, 1, i)])
		var m := ArrayMesh.new()
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		got += int(RenderingServer.mesh_get_surface_count(m.get_rid()) == 1)
	finished = got == CALLS


func _initialize() -> void:
	Engine.max_fps = 60


func _start() -> void:
	finished = false
	began = tick
	id = WorkerThreadPool.add_task(_work)


func _process(_dt: float) -> bool:
	tick += 1
	if stage == 0 and tick >= 3:
		_start()
		stage = 1
	elif stage == 1 and WorkerThreadPool.is_task_completed(id):
		WorkerThreadPool.wait_for_task_completion(id)
		plain = tick - began
		ok("  negative: with no pump the build waits on the frames (%d frames for %d meshes)" % [plain, CALLS], finished and plain >= CALLS / 3)
		_start()
		stage = 2
	elif stage == 2:
		var t0 := Time.get_ticks_usec()
		var done := false
		for k in 8:                       # eight towns' mounts asking in one frame share the one allowance
			done = KWorkers.pump(id)
			if done:
				break
		worst = maxf(worst, (Time.get_ticks_usec() - t0) / 1000.0)
		if not done:
			return false
		KWorkers.join(id)
		var n := tick - began
		if DisplayServer.get_name() == "headless":
			ok("headless, the pump leaves the build to the frames (%d)" % n, finished and n >= CALLS / 3)
		else:
			ok("pumped, the same build takes a few frames (%d)" % n, finished and n * 5 <= plain, "%d without" % plain)
		if DisplayServer.get_name() != "headless":
			# join() answers back to back; the negative is the wait as it was, a sleep between the answers
			id = WorkerThreadPool.add_task(_work)
			var t1 := Time.get_ticks_usec()
			while not WorkerThreadPool.is_task_completed(id):
				RenderingServer.force_sync()
				OS.delay_usec(KWorkers.POLL_USEC)
			WorkerThreadPool.wait_for_task_completion(id)
			var slept := (Time.get_ticks_usec() - t1) / 1000.0
			id = WorkerThreadPool.add_task(_work)
			t1 = Time.get_ticks_usec()
			KWorkers.join(id)
			var joined := (Time.get_ticks_usec() - t1) / 1000.0
			ok("a join in a window does not sleep between the answers", finished and joined * 3.0 < slept, "%.1f ms, %.1f with the sleep" % [joined, slept])
		ok("eight callers in one frame keep to one allowance", worst < KWorkers.PUMP_MS * 3.0, "%.1f ms at the most, the allowance %.1f" % [worst, KWorkers.PUMP_MS])
		print("%d passed, %d failed" % [passes, fails])
		quit(1 if fails > 0 else 0)
		return true
	return false