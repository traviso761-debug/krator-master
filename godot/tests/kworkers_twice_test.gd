extends SceneTree
## A tracked task joined twice (krator/kworkers.gd): drain() at quit reaps it, then its owner's _exit_tree joins it again:
##   godot --headless --path godot --script res://tests/kworkers_twice_test.gd
## The negative is the pool itself: of a task it has forgotten it says "not completed" (and logs "Invalid Task ID"), which is what
## the second join waited on for ever.

const KWorkers := preload("res://krator/kworkers.gd")
var passes := 0
var fails := 0
var ran := 0


func ok(label: String, good: bool, detail := "") -> void:
	passes += 1 if good else 0
	fails += 0 if good else 1
	print("%s  %s  (%s)" % ["PASS" if good else "FAIL", label, detail])


func _work() -> void:
	OS.delay_msec(200)
	ran += 1


func _initialize() -> void:
	var id := KWorkers.track(WorkerThreadPool.add_task(_work), "twice")
	var t := Time.get_ticks_msec()
	KWorkers.join(id)
	ok("the first join waits for the task", ran == 1 and Time.get_ticks_msec() - t >= 100, "%d ms" % (Time.get_ticks_msec() - t))
	ok("  negative: the pool says a task it has forgotten is not completed", not WorkerThreadPool.is_task_completed(id))
	ok("a second join returns at once", KWorkers.join(id, "", 2000))
	id = KWorkers.track(WorkerThreadPool.add_task(_work), "drained")
	var d := KWorkers.drain(5000)
	ok("drain reaps a running task", ran == 2 and int(d["running"]) == 1 and (d["stuck"] as Array).is_empty(), str(d))
	ok("its owner's join afterwards returns at once", KWorkers.join(id, "", 2000))
	ok("nothing is left filed", KWorkers.tracked_count() == 0)
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
