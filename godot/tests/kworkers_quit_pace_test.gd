extends SceneTree
## A paced worker is not left waiting for frames that never come (krator/cook.gd upload_throttle, krator/kworkers.gd hurried), in a
## WINDOW (headless paces nothing):
##   godot --path godot --script res://tests/kworkers_quit_pace_test.gd
## A worker's uploads wait for the next frame once the frame's budget is spent. While the main thread waits on that worker (a jump to
## a town, quit) no frame comes, and each upload waited its whole 100 ms: a kit pack held the exit past 20 s (2026-12-24).
## The negative: with frames running, the same worker is still paced over many of them.

const KWorkers := preload("res://krator/kworkers.gd")
const N := 60
const EACH := 8 * 1024 * 1024
var passes := 0
var fails := 0


func ok(label: String, good: bool, detail := "") -> void:
	passes += 1 if good else 0
	fails += 0 if good else 1
	print("%s  %s  (%s)" % ["PASS" if good else "FAIL", label, detail])


func _uploads() -> void:
	for i in N:
		KratorCook.upload_throttle(EACH)


func _initialize() -> void:
	if DisplayServer.get_name() == "headless":
		print("FAIL  needs a window")
		quit(1)
		return
	for i in 5:
		await process_frame
	var f0 := Engine.get_process_frames()
	var id := KWorkers.track(WorkerThreadPool.add_task(_uploads), "paced")
	while not KWorkers.pump(id):
		await process_frame
	KWorkers.join(id)
	var nf := Engine.get_process_frames() - f0
	ok("  negative: with frames running the uploads are spread over them", nf >= N / 3, "%d uploads of 8 MB over %d frames" % [N, nf])
	id = KWorkers.track(WorkerThreadPool.add_task(_uploads), "joined")
	var t := Time.get_ticks_msec()
	KWorkers.join(id)
	var ms := Time.get_ticks_msec() - t
	ok("joined on the main thread, the worker does not wait for frames", ms < 500, "%d ms" % ms)
	id = KWorkers.track(WorkerThreadPool.add_task(_uploads), "quit")
	t = Time.get_ticks_msec()
	var d := KWorkers.drain(20000)
	ms = Time.get_ticks_msec() - t
	ok("nor at quit", ms < 500 and (d["stuck"] as Array).is_empty(), "%d ms, stuck %s" % [ms, str(d["stuck"])])
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)