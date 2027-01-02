## KWORKERS (2026-12-15): joining a WorkerThreadPool task from the main thread without deadlocking, and every tracked task
## drained before the engine exits. Take it by path: `const KWorkers := preload("res://krator/kworkers.gd")`.
##
## THE HANG IT FIXES. A worker's call into the RenderingServer that returns a value (a mesh's surface arrays, its AABB, a
## surface count; ArrayMesh and the importers make them) waits until the main thread flushes the server's command queue,
## which it does once a frame. A main thread that waits on that worker (wait_for_task_completion in an _exit_tree, or
## WorkerThreadPool.finish() as the engine shuts down after quit()) never flushes it again: both wait for ever with no CPU
## used. Three headless open-world tests held a GPU lane for an hour each that way on 2026-12-15 (xanadu_sward_speed_test,
## xanadu_twins_test: the flora library read, xa_flora.gd, still in flight when the test quit).
##
## join(id) waits for the task on the main thread while flushing the render server itself (RenderingServer.force_sync()),
## so the worker's calls are answered; off the main thread it is the plain wait. track(id) files a task that nothing else
## joins (a fire-and-forget read); drain() joins every tracked task still running, and the KRunGuard autoload
## (krator/run_guard.gd) calls it as the tree closes, before the engine's own join. A tracked task can ask cancelled()
## between its steps and stop early: drain() sets it first.
##
## A PLAIN WAIT HANGS ON A TASK THAT NEVER TOUCHES THE SERVER TOO (2026-12-24). The pool runs only three in ten of its threads'
## worth of low-priority tasks at once (one on four cores), the rest wait their turn. So one worker waiting on the server holds up
## every low-priority task behind it, and a main thread in a plain wait for any of those waits for ever: the plants' lattice, behind
## Oidong's library. Wherever the main thread waits for a task or a group that may not have ended: join(), join_group().
##
## THE OTHER HANG (2026-12-24). Godot 4.7.2 stops for ever in its own shutdown when low-priority tasks are still waiting for
## their turn at quit: the main thread waits on the pool, and every worker is asleep (12 such tasks: 5 runs of 5; one, which
## need not wait: 0 of 5). The shaders a scene builds in the background are such tasks, so quitting within moments of showing
## something new hung a run, or the game. drain() ends with a task of its own at the back of that queue: once it has run, none
## is waiting.
##
## A LOAD THAT WAITS FOR A FRAME (2026-12-29). Godot 4.7.2 gives a worker the shader it loads only once the main thread has come round to
## its next frame, if the shader has an #include and nobody holds it yet; a script or a scene that brings such a shader along the same.
## join() answers the render server but makes no frame: the plants' library stood at its first station's ground shader, and a main
## thread that waited for a group behind it (four cores: the one low-priority place was the library's) waited for ever
## (xanadu_placed_sites_test). A shader without an #include, and one that is held already, come back at once. So the main thread
## loads what a worker will ask for before the worker starts: hold() (tests/kworkers_load_test.gd).
##
## A GROUP INSIDE A TASK (2026-12-29). A low-priority task that starts a low-priority group and waits for it keeps the place the group
## would need. On four cores it is the only place: the task never ends, no low-priority task after it begins, and nothing is said (a
## placed site built on the worker, whose maps krator/kmat.gd prefetch() decodes in a group). So a group is started with group(): off
## the main thread it goes before the low-priority tasks and needs none of their places (tests/kworkers_load_test.gd).

const POLL_USEC := 500
## a join still pumping after this says so once (a task that never ends is a bug of its own)
const WARN_MS := 30000

static var _mx := Mutex.new()
static var _tracked := {}            # task id -> label
static var _reaped := {}             # tracked task ids already joined (an id is never used twice)
static var _cancel := false
static var _joining := 0             # joins the main thread is in now
static var _held := {}               # path -> resource: hold()


## wait for task `id`, the render server pumped on the main thread. max_ms >= 0: give up after that long and return false
## without joining (the task stays tracked); otherwise wait until it ends. Returns true once it is joined.
##
## A tracked task may be joined twice: drain() at quit, then its owner's _exit_tree (a scene added before the autoloads leaves the
## tree after KRunGuard). The pool forgets a joined task and says "not completed" of its id for ever, so the second join looped
## until the run was stopped (2026-12-26, tests/kyrene_darling_field_test.gd; tests/kworkers_twice_test.gd)
static func join(id: int, label := "", max_ms := -1) -> bool:
	if id < 0:
		return true
	_mx.lock()
	var gone := _reaped.has(id)
	_mx.unlock()
	if gone:
		return true
	if OS.get_thread_caller_id() == OS.get_main_thread_id():
		var t0 := Time.get_ticks_msec()
		var warned := false
		# in a window nothing else is waited for, so the calls are answered back to back: a sleep between them is a millisecond
		# or more on Windows, and a town makes tens of thousands. Headless keeps the sleep, for the reason pump() gives
		var tight := DisplayServer.get_name() != "headless"
		_joining += 1
		while not WorkerThreadPool.is_task_completed(id):
			RenderingServer.force_sync()
			if not tight:
				OS.delay_usec(POLL_USEC)
			var el := Time.get_ticks_msec() - t0
			if max_ms >= 0 and el > max_ms:
				_joining -= 1
				return false
			if not warned and el > WARN_MS:
				warned = true
				push_warning("KWorkers: task %d (%s) still running after %d ms of pumping" % [id, label, el])
		_joining -= 1
	WorkerThreadPool.wait_for_task_completion(id)
	_mx.lock()
	if _tracked.erase(id):
		_reaped[id] = true
	_mx.unlock()
	return true


## on the main thread, before a worker starts that will load these: loads them and keeps them (above, A LOAD THAT WAITS FOR A FRAME).
## What is held already costs nothing
static func hold(paths: Array) -> void:
	for p: String in paths:
		if not _held.has(p):
			_held[p] = load(p)


## a group its starter waits for with join_group(): `many` calls of action(i). Started inside a task it goes in front, for that task may
## hold the place it would wait for (above, A GROUP INSIDE A TASK); on the main thread as `high` says
static func group(action: Callable, many: int, tasks := -1, high := false, label := "") -> int:
	return WorkerThreadPool.add_group_task(action, many, tasks, high or OS.get_thread_caller_id() != OS.get_main_thread_id(), label)


## join() for a group task (WorkerThreadPool.add_group_task): a group waits its turn behind the low-priority tasks as a task does
static func join_group(id: int, label := "") -> void:
	if id < 0:
		return
	if OS.get_thread_caller_id() == OS.get_main_thread_id():
		var t0 := Time.get_ticks_msec()
		var warned := false
		var tight := DisplayServer.get_name() != "headless"
		_joining += 1
		while not WorkerThreadPool.is_group_task_completed(id):
			RenderingServer.force_sync()
			if not tight:
				OS.delay_usec(POLL_USEC)
			if not warned and Time.get_ticks_msec() - t0 > WARN_MS:
				warned = true
				push_warning("KWorkers: group %d (%s) still running after %d ms of pumping" % [id, label, WARN_MS])
		_joining -= 1
	WorkerThreadPool.wait_for_group_task_completion(id)


## once a frame while a build runs on a worker: true when it is done (join it then). Until then the main thread answers the
## worker's render server calls for PUMP_MS of the frame: each call that returns a value otherwise waits for the frame's end,
## and a town makes over a thousand (Wadi Winda in a window at 60 frames a second, 2026-12-23: 20.6 s, 2.4 s with this, 1.5 s on
## the main thread). The time is one allowance a frame for every caller together: any caller's sync answers every worker
##
## NOT WITHOUT A WINDOW: --headless draws with Godot's dummy renderer, whose lists of meshes, multimeshes and materials take no lock
## (servers/rendering/dummy/storage/*.h, RID_Owner without THREAD_SAFE): a worker makes a mesh while the main thread runs another's
## command, and the process ends with signal 11 (2026-12-23, the pump's own test) or logs "Attempting to initialize the wrong RID".
## A frame's one flush makes that rare, a tight loop common. There the build waits on the frames, as before
const PUMP_MS := 2.0
static var _pump_frame := -1
static var _pump_us := 0


## without a window only: wait for the tracked tasks to end before the main thread builds a great many meshes at once itself
## (the same lists without a lock; a game begun in Erehwon, 2026-12-29). Nothing is joined: each task's owner still finds it done
static func settle_headless(max_ms := 120000) -> void:
	if DisplayServer.get_name() != "headless" or OS.get_thread_caller_id() != OS.get_main_thread_id():
		return
	_mx.lock()
	var ids := _tracked.keys()
	_mx.unlock()
	var t0 := Time.get_ticks_msec()
	for id: int in ids:
		while not WorkerThreadPool.is_task_completed(id) and Time.get_ticks_msec() - t0 < max_ms:
			RenderingServer.force_sync()
			OS.delay_usec(POLL_USEC)


static func pump(id: int) -> bool:
	if WorkerThreadPool.is_task_completed(id):
		return true
	if OS.get_thread_caller_id() != OS.get_main_thread_id() or DisplayServer.get_name() == "headless":
		return false
	var f := Engine.get_process_frames()
	if f != _pump_frame:
		_pump_frame = f
		_pump_us = 0
	var t0 := Time.get_ticks_usec()
	var left := int(PUMP_MS * 1000.0) - _pump_us
	while Time.get_ticks_usec() - t0 < left:
		RenderingServer.force_sync()
		if WorkerThreadPool.is_task_completed(id):
			break
	_pump_us += Time.get_ticks_usec() - t0
	return WorkerThreadPool.is_task_completed(id)


## file a task for drain(); returns the id. A task joined later must be joined with join(), not a plain wait
static func track(id: int, label := "") -> int:
	if id >= 0:
		_mx.lock()
		_tracked[id] = label
		_mx.unlock()
	return id


## true once drain() has begun: a tracked task's steps may stop early
static func cancelled() -> bool:
	return _cancel


static func request_cancel() -> void:
	_cancel = true


static func has_running_tracked() -> bool:
	_mx.lock()
	var ids := _tracked.keys()
	_mx.unlock()
	for id: int in ids:
		if not WorkerThreadPool.is_task_completed(id):
			return true
	return false


## true while the main thread waits on a worker, or the run is ending: no frame comes, so a worker that paces itself by the frames
## (krator/cook.gd upload_throttle) must not wait for one
static func hurried() -> bool:
	return _cancel or _joining > 0


## join every tracked task (finished ones are only reaped), then empty the low-priority queue, within max_ms in all (-1: no limit). Returns
## {"running": how many were still running when it began, "stuck": [labels of those it could not join in time]}
static func drain(max_ms := -1) -> Dictionary:
	_cancel = true
	_mx.lock()
	var ids := _tracked.duplicate()
	_mx.unlock()
	var running := 0
	var stuck: Array = []
	var t0 := Time.get_ticks_msec()
	for id: int in ids.keys():
		if not WorkerThreadPool.is_task_completed(id):
			running += 1
		var left := -1 if max_ms < 0 else maxi(0, max_ms - (Time.get_ticks_msec() - t0))
		if not join(id, str(ids[id]), left):
			stuck.append(str(ids[id]))
	if stuck.is_empty():
		var last := WorkerThreadPool.add_task(func() -> void: pass, false, "KWorkers.drain")
		if not join(last, "the engine's low-priority tasks", -1 if max_ms < 0 else maxi(0, max_ms - (Time.get_ticks_msec() - t0))):
			stuck.append("the engine's low-priority tasks")
	return {"running": running, "stuck": stuck}


static func tracked_count() -> int:
	_mx.lock()
	var n := _tracked.size()
	_mx.unlock()
	return n
