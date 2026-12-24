extends SceneTree
## THE RUN GUARD (krator/run_guard.gd, krator/kworkers.gd; 2026-12-15). Headless, one mode a run; the run's exit code and
## time are the check (tools/harness.py lock prints both):
##   & <godot> --headless --path <abs godot> --script res://tests/run_guard_test.gd '--' <mode>
##   --compile  a script with a compile error loaded every frame (lplant.gd's missing circ_tiles, 2026-12-15): the guard
##              quits with 1 at once; it never reaches its own "0 passed" summary
##   --loop     a runtime script error every frame: the guard quits with 1 after its LOOP_N
##   --workers  quits while a tracked worker waits on the render server (a value-returning call: the flora library read's
##              kind): the guard's pumped join lets it end and the run exits 0 in seconds. Its negative, --workers
##              --untracked, is the 2026-12-15 hang (it never exits: run it only under a timeout)
##   --stuck    quits while a tracked worker waits on something that never comes: the guard's drain gives up after its
##              DRAIN_MS (20 s) and ends the process with the run's summary (exit 0); --stuck --fail prints a failed
##              summary first and ends with 1
##   --queued   quits with twelve low-priority tasks waiting that nobody tracks, as the engine's background shader builds
##              do: the run exits 0 in seconds. Its negative, KRATOR_RUN_GUARD_DRAIN=0, is the 2026-12-24 hang (it never
##              exits: run it only under a timeout)
##   --behind   the pool's low-priority places all taken by workers waiting on the render server, and a task and a group queued
##              behind them: KWorkers.join and join_group see both through and the run exits 0. Its negative, --behind --plain-wait,
##              waits as the engine has it and hangs (2026-12-24: it never exits, run it only under a stall limit)
##   --plain    passes and quits: exit 0 (the guard is quiet on a clean run)

const KWorkers := preload("res://krator/kworkers.gd")

var frame := 0
var mode := "--plain"
var untracked := false
var task := -1
var fail := false
var sem := Semaphore.new()
var behind := []


func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	if a.size() > 0:
		mode = a[0]
	untracked = a.has("--untracked")
	fail = a.has("--fail")
	print("run_guard_test %s%s" % [mode, " --untracked" if untracked else ""])
	if mode == "--compile":
		var f := FileAccess.open("user://run_guard_broken.gd", FileAccess.WRITE)
		f.store_string("extends RefCounted\n\nfunc tiles() -> int:\n\treturn circ_tiles.size()\n")
		f.close()
	elif mode == "--workers":
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
		task = WorkerThreadPool.add_task(func() -> void:
			var t0 := Time.get_ticks_msec()
			var n := 0
			while Time.get_ticks_msec() - t0 < 3000:
				var m := ArrayMesh.new()
				m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
				n += RenderingServer.mesh_get_surface_count(m.get_rid())
			print("worker: %d value-returning render-server calls answered" % n), false, "run_guard_test worker")
		if not untracked:
			KWorkers.track(task, "run_guard_test worker")
	elif mode == "--behind":
		var arr := []
		arr.resize(Mesh.ARRAY_MAX)
		arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
		for i in OS.get_processor_count():
			KWorkers.track(WorkerThreadPool.add_task(func() -> void:
				for j in 40:
					var m := ArrayMesh.new()
					m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
					RenderingServer.mesh_get_surface_count(m.get_rid())
					OS.delay_msec(2)
				, false, "run_guard_test ahead"), "run_guard_test ahead")
		task = WorkerThreadPool.add_task(func() -> void: behind.append(1), false, "run_guard_test behind")
	elif mode == "--queued":
		for i in 12:
			task = WorkerThreadPool.add_task(OS.delay_msec.bind(120), false, "run_guard_test queued %d" % i)      # (the engine's own call: a script's lambda left unclaimed at exit aborts by itself)
	elif mode == "--stuck":
		task = KWorkers.track(WorkerThreadPool.add_task(func() -> void: sem.wait(), false, "run_guard_test stuck"), "run_guard_test stuck worker")


func _process(_dt: float) -> bool:
	frame += 1
	if mode == "--compile":
		var s: Variant = ResourceLoader.load("user://run_guard_broken.gd", "", ResourceLoader.CACHE_MODE_IGNORE)
		if s != null:
			(s as GDScript).new()
	elif mode == "--loop":
		var d := {}
		var _x: int = d["missing"].size()
	elif mode == "--workers" and frame == 3:
		print("worker in flight at quit: %s" % (not WorkerThreadPool.is_task_completed(task)))
		print("1 passed, 0 failed")
		quit(0)
		return true
	elif mode == "--behind" and frame == 1:
		var plain := OS.get_cmdline_user_args().has("--plain-wait")
		var waiting := not WorkerThreadPool.is_task_completed(task)
		print("the task behind still waiting: %s" % waiting)
		if plain:
			WorkerThreadPool.wait_for_task_completion(task)
		else:
			KWorkers.join(task, "behind")
		var n := [0, 0, 0]
		var gid := WorkerThreadPool.add_group_task(func(i: int) -> void: n[i] = 1, 3)
		if plain:
			WorkerThreadPool.wait_for_group_task_completion(gid)
		else:
			KWorkers.join_group(gid, "a group behind")
		var ok: bool = waiting and behind.size() == 1 and n == [1, 1, 1]
		print("1 passed, 0 failed" if ok else "FAIL the task ran %d times, the group %s\n0 passed, 1 failed" % [behind.size(), n])
		quit(0 if ok else 1)
		return true
	elif mode == "--queued" and frame == 3:
		print("the last of twelve still waiting at quit: %s" % (not WorkerThreadPool.is_task_completed(task)))
		print("1 passed, 0 failed")
		quit(0)
		return true
	elif mode == "--stuck" and frame == 3:
		print("0 passed, 1 failed" if fail else "1 passed, 0 failed")
		quit(1 if fail else 0)
		return true
	elif mode == "--plain" and frame == 3:
		print("1 passed, 0 failed")
		quit(0)
		return true
	if frame > 600:
		# the guard should have stopped the run long before: reaching here is its failure
		print("FAIL the guard let %s run 600 frames" % mode)
		print("0 passed, 1 failed")
		quit(1)
		return true
	return false
