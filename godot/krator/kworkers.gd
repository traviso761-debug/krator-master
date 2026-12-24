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

const POLL_USEC := 500
## a join still pumping after this says so once (a task that never ends is a bug of its own)
const WARN_MS := 30000

static var _mx := Mutex.new()
static var _tracked := {}            # task id -> label
static var _cancel := false


## wait for task `id`, the render server pumped on the main thread. max_ms >= 0: give up after that long and return false
## without joining (the task stays tracked); otherwise wait until it ends. Returns true once it is joined.
static func join(id: int, label := "", max_ms := -1) -> bool:
	if id < 0:
		return true
	if OS.get_thread_caller_id() == OS.get_main_thread_id():
		var t0 := Time.get_ticks_msec()
		var warned := false
		while not WorkerThreadPool.is_task_completed(id):
			RenderingServer.force_sync()
			OS.delay_usec(POLL_USEC)
			var el := Time.get_ticks_msec() - t0
			if max_ms >= 0 and el > max_ms:
				return false
			if not warned and el > WARN_MS:
				warned = true
				push_warning("KWorkers: task %d (%s) still running after %d ms of pumping" % [id, label, el])
	WorkerThreadPool.wait_for_task_completion(id)
	_mx.lock()
	_tracked.erase(id)
	_mx.unlock()
	return true


## join() for a group task (WorkerThreadPool.add_group_task): a group waits its turn behind the low-priority tasks as a task does
static func join_group(id: int, label := "") -> void:
	if id < 0:
		return
	if OS.get_thread_caller_id() == OS.get_main_thread_id():
		var t0 := Time.get_ticks_msec()
		var warned := false
		while not WorkerThreadPool.is_group_task_completed(id):
			RenderingServer.force_sync()
			OS.delay_usec(POLL_USEC)
			if not warned and Time.get_ticks_msec() - t0 > WARN_MS:
				warned = true
				push_warning("KWorkers: group %d (%s) still running after %d ms of pumping" % [id, label, WARN_MS])
	WorkerThreadPool.wait_for_group_task_completion(id)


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
