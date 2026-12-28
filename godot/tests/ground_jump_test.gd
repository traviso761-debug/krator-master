extends SceneTree
## A JUMP WAITS FOR NO WORKER (krator/eh_region_ground.gd collide_now; 2026-12-27):
##   godot --headless --path godot --script res://tests/ground_jump_test.gd
## The pool runs only three in ten of its threads' worth of low-priority tasks at once (one on four cores). Here workers that ask the
## render server for a mesh's arrays, as the plants' library and a town's build do, hold all those places, and the walker's next
## window waits behind them: so the open Xanadu stood still for good at its first jump on four cores. The jump must put the ground
## under the walker all the same, and what the worker was asked for before it must never take that ground's place.
## The region is the game's own script over a made-up slope: the waiting is judged here, not the land.
##   -- --plain-wait   the jump as it was, a plain wait for the window's worker first. It never ends: run it only under a stall
##                     limit (python tools/harness.py lock --lane auto --stall 1 -- godot ... : exit 124)

const KWorkers := preload("res://krator/kworkers.gd")
const FROM := Vector3(600.0, 0.0, 0.0)            # the window asked for as the walker goes
const TO := Vector3(5000.0, 0.0, -3000.0)         # the jump
const WALK := Vector3(5400.0, 0.0, -3000.0)       # a walk on from there, past COL_MOVE


class Reg extends "res://krator/xa_region_ground.gd":
	var by_worker := 0                             # heights made off the main thread
	var slow := false                              # a worker's row takes a millisecond more

	func level_h(x: float, z: float, _lv: int, _lt: Variant = null, _use_sites: bool = true) -> float:
		if OS.get_thread_caller_id() != OS.get_main_thread_id():
			by_worker += 1
			if slow and by_worker % COL_N == 0:
				OS.delay_msec(1)
		return slope(x, z)

	static func slope(x: float, z: float) -> float:
		return 100.0 + 0.1 * x - 0.05 * z


var fails := 0
var passes := 0
var step := 0
var frames := 0
var R: Reg = null
var body: StaticBody3D = null                      # the ground the jump made
var hold := [true]                                 # the workers ahead keep their places until this is false
var ahead: Array[int] = []


func ok(label: String, good: bool, detail := "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("%s  %s%s" % ["PASS" if good else "FAIL", label, ("  (" + detail + ")") if detail != "" else ""])


## has the task ended after this long, the main thread answering nobody (as in the engine's own wait)
func _ends_unanswered(id: int, ms: int) -> bool:
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < ms:
		if WorkerThreadPool.is_task_completed(id):
			return true
		OS.delay_msec(5)
	return false


func _centre(at: Vector3) -> Vector2:
	return Vector2(round(at.x / 64.0) * 64.0, round(at.z / 64.0) * 64.0)


## "" where the walker's ground is the window round `at`, its four quarters on the slope; else what is wrong
func _ground_is(at: Vector3) -> String:
	var c := _centre(at)
	if R._col_centre != c:
		return "its centre is %s, not %s" % [R._col_centre, c]
	var worst := 0.0
	var quarters := 0
	for cs: CollisionShape3D in R._col_body.find_children("*", "CollisionShape3D", true, false):
		var hm := cs.shape as HeightMapShape3D
		if hm == null:
			continue
		quarters += 1
		for j in range(0, hm.map_depth, 16):
			for i in range(0, hm.map_width, 16):
				var x := cs.position.x + (i - (hm.map_width - 1) * 0.5) * cs.scale.x
				var z := cs.position.z + (j - (hm.map_depth - 1) * 0.5) * cs.scale.z
				worst = maxf(worst, absf(hm.map_data[j * hm.map_width + i] * cs.scale.y - Reg.slope(x, z)))
	if quarters != 4 or worst > 0.01:
		return "%d quarters, off by up to %.3f m" % [quarters, worst]
	return ""


func _jump_past_the_queue() -> void:
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	for i in OS.get_processor_count():
		ahead.append(KWorkers.track(WorkerThreadPool.add_task(func() -> void:
			while hold[0]:
				m.surface_get_arrays(0)
			, false, "ground_jump_test ahead"), "ground_jump_test ahead"))
	R._update_collision(FROM)
	var id := R._col_task
	if OS.get_cmdline_user_args().has("--plain-wait"):
		print("a plain wait for the window's worker: this run ends only by its stall limit")
		WorkerThreadPool.wait_for_task_completion(id)
	ok("negative: a plain wait for the window's worker would not end", id >= 0 and not _ends_unanswered(id, 2000) and R.by_worker == 0,
		"2 s with the main thread answering nobody: %d of its heights made" % R.by_worker)
	var t0 := Time.get_ticks_msec()
	R.collide_now(TO)
	var ms := Time.get_ticks_msec() - t0
	var held := ahead.filter(func(a: int) -> bool: return not WorkerThreadPool.is_task_completed(a)).size()
	var wrong := _ground_is(TO)
	ok("the jump is made with every place still held", held == ahead.size() and R._col_task == -1 and R._col_let_go == [id],
		"%d ms, %d of %d workers ahead still at it" % [ms, held, ahead.size()])
	ok("the walker has the ground he jumped to", wrong == "", wrong)
	ok("negative: it is not the window asked for before the jump", _ground_is(FROM) != "")
	body = R._col_body
	hold[0] = false


## the windows let go have ended and are joined, the ground stepped a frame at a time as the game does; false while some are left
func _let_go_ended() -> bool:
	R._poll_collision()
	frames += 1
	if not R._col_let_go.is_empty() and frames < 3000:
		return false
	return true


func _process(_dt: float) -> bool:
	match step:
		0:
			R = Reg.new()
			R._col_body = StaticBody3D.new()
			root.add_child(R._col_body)
			_jump_past_the_queue()
			step = 1
		1:
			if not _let_go_ended():
				return false
			ok("the window let go gives its place up once its turn comes, no height made", R._col_let_go.is_empty() and R.by_worker == 0,
				"%d frames, %d heights" % [frames, R.by_worker])
			ok("the ground is still the one the jump made", R._col_body == body and _ground_is(TO) == "" and R._col_result.is_empty())
			# a window half made as the jump comes
			for a in ahead:
				KWorkers.join(a)
			_half_made()
			step = 2
		2:
			if not _let_go_ended():
				return false
			var whole: int = R.COL_N * R.COL_N
			ok("a window half made as the jump comes is left there", R._col_let_go.is_empty() and R.by_worker > 0 and R.by_worker < whole / 2,
				"%d of %d heights" % [R.by_worker, whole])
			ok("  and never takes the ground's place", R._col_body == body and _ground_is(TO) == "" and R._col_result.is_empty())
			# the fault: its heights made whole and left there after the jump, as if its ask still counted; then the walk goes on
			R.slow = false
			R._col_heights(_centre(FROM), R._col_gen)
			_walk()
			step = 3
		3:
			if not _walked():
				return false
			ok("  negative: heights left there late are taken for the next window's (the check catches it)", _ground_is(WALK) != "" and _ground_is(FROM) == "",
				_ground_is(WALK))
			R.collide_now(TO)
			_walk()
			step = 4
		4:
			if not _walked():
				return false
			var wrong := _ground_is(WALK)
			ok("a walk on from there remakes the ground on a worker as before", wrong == "" and R.by_worker == R.COL_N * R.COL_N,
				wrong if wrong != "" else "%d frames" % frames)
			print("\n%d passed, %d failed" % [passes, fails])
			quit(1 if fails > 0 else 0)
			return true
	return false


func _walk() -> void:
	frames = 0
	R.by_worker = 0
	R._update_collision(WALK)


func _walked() -> bool:
	R._poll_collision()
	frames += 1
	return not R.collision_busy() or frames >= 3000


## a window asked for as the walker goes, and a jump once a worker has made its first rows
func _half_made() -> void:
	R.slow = true
	R.by_worker = 0
	frames = 0
	R._update_collision(FROM)
	var t0 := Time.get_ticks_msec()
	while R.by_worker < R.COL_N * 3 and Time.get_ticks_msec() - t0 < 10000:      # (never begun: the check on its heights fails)
		OS.delay_usec(200)
	R.collide_now(TO)
	body = R._col_body
