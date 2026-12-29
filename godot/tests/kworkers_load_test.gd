extends SceneTree
## A LOAD THAT WAITS FOR A FRAME (krator/kworkers.gd): a worker gets a shader with an #include only at the main thread's next frame, unless
## the main thread holds it already. So a main thread that waits for a worker, or for a task behind one, must have loaded what it asks for.
## A GROUP INSIDE A TASK: a task that starts a group and waits for it ends only if the group goes in front (KWorkers.group).
##   godot --headless --path godot --script res://tests/kworkers_load_test.gd

const KWorkers := preload("res://krator/kworkers.gd")
const XaOpal := preload("res://xanadu/xa_opal.gd")
const LONE := "res://krator/fx/weather_cover.gdshader"      # one with an #include, which nothing here loads
const WAIT_MS := 1500
const LIB_MS := 240000

var passes := 0
var fails := 0


func ok(name: String, good: bool, detail := "") -> void:
	passes += int(good)
	fails += int(not good)
	print("PASS  " if good else "FAIL  ", name, ("  (" + detail + ")") if detail != "" else "")


## a worker's task under a main thread that makes no frame: does it end within `ms`?
func _ends(id: int, ms: int) -> bool:
	var t0 := Time.get_ticks_msec()
	while not WorkerThreadPool.is_task_completed(id):
		if Time.get_ticks_msec() - t0 > ms:
			return false
		RenderingServer.force_sync()
		OS.delay_usec(KWorkers.POLL_USEC)
	return true


## `many` low-priority tasks at once, each with a group of its own it waits WAIT_MS for: how many saw theirs end
func _nested(many: int, front: bool) -> int:
	var mx := Mutex.new()
	var go := [false]
	var ended := [0]
	var groups: Array = []
	var ids: Array = []
	for i in many:
		ids.append(WorkerThreadPool.add_task(func() -> void:
			while not go[0]:                       # (all of them are there first: together they hold every such place)
				OS.delay_usec(KWorkers.POLL_USEC)
			var inner := func(_j: int) -> void: OS.delay_usec(100)
			var g := KWorkers.group(inner, 40) if front else WorkerThreadPool.add_group_task(inner, 40)
			var t0 := Time.get_ticks_msec()
			while not WorkerThreadPool.is_group_task_completed(g) and Time.get_ticks_msec() - t0 < WAIT_MS:
				OS.delay_usec(KWorkers.POLL_USEC)
			mx.lock()
			ended[0] += int(WorkerThreadPool.is_group_task_completed(g))
			groups.append(g)
			mx.unlock()))
	go[0] = true
	for id: int in ids:
		KWorkers.join(id)
	for g: int in groups:
		KWorkers.join_group(g)
	return ended[0]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	# what makes the rule needed (a Godot that no longer waits here would fail this: then hold() may go)
	ok("the shader taken for the test has an #include and is not loaded", FileAccess.get_file_as_string(LONE).contains("#include") and not ResourceLoader.has_cached(LONE))
	var got := [null]
	var id := WorkerThreadPool.add_task(func() -> void: got[0] = load(LONE))
	ok("negative: its first load on a worker does not end while the main thread waits", not _ends(id, WAIT_MS), "%d ms" % WAIT_MS)
	var frames := 0
	while not WorkerThreadPool.is_task_completed(id) and frames < 600:
		frames += 1
		await process_frame
	ok("... and ends with the main thread's frames", WorkerThreadPool.is_task_completed(id) and got[0] != null, "%d frames" % frames)
	KWorkers.join(id)
	got[0] = null

	# held by the main thread, it is there at once
	KWorkers.hold([LONE])
	id = WorkerThreadPool.add_task(func() -> void: got[0] = load(LONE))
	ok("held by the main thread, a worker has it at once", _ends(id, WAIT_MS) and got[0] != null)
	KWorkers.join(id)

	# a group that a task starts and waits for: as many such tasks at once as low-priority ones may run (three in ten of the pool's threads)
	var places := maxi(1, int(OS.get_processor_count() * 0.3))
	ok("negative: a task's low-priority group does not end while the task waits for it", _nested(places, false) == 0, "%d at once" % places)
	ok("a group started with KWorkers.group() does", _nested(places, true) == places, "%d at once" % places)

	# the plants' library reads five stations of Opal Valley on its worker
	if not XaOpal.load_mask():
		print("SKIP  Opal Valley's stations: no mask here")
	else:
		KratorWorld.hold_parts()
		var protos := {}
		var by_species := {}
		var t0 := Time.get_ticks_msec()
		id = WorkerThreadPool.add_task(func() -> void: got[0] = XaOpal.build_protos(protos, by_species))
		var done := _ends(id, LIB_MS)
		ok("a worker reads Opal Valley's stations through while the main thread only waits", done and not protos.is_empty(), "%d kinds of plant, %.1f s" % [protos.size(), (Time.get_ticks_msec() - t0) / 1000.0])
		while not WorkerThreadPool.is_task_completed(id):
			await process_frame
		KWorkers.join(id)
	print("kworkers_load_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails else 0)
