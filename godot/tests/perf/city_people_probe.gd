extends SceneTree
## Erehwon City's people, timed at one spot of the open world: 30 s to settle, 24 s with them, then 8 s with them hidden.
## Needs a window (it measures the GPU):
##   godot --resolution 1600x900 --path godot --script res://tests/perf/city_people_probe.gd -- --drawn --hour=16.5
## KRATOR_CROWD_PACK=0 leaves their textures unpacked. Compare that in two runs, never in one: a card that has run out of
## memory stays slow after the people are hidden (sim-integration pitfalls, section 12).
## "main thread" is Performance.TIME_PROCESS: rendering runs on the main thread, so waits for the GPU are in it.

const SETTLE_MS := 30000
const ON_MS := 24000
const OFF_MS := 8000
const GIVE_UP_MS := 840000
const LOOK_AT := Vector2(685.0, 1016.0)      # a road, in the town's frame
const EYE := Vector2(698.0, 1003.0)

var S: Node = null
var t0 := 0
var mark := 0
var phase := 0
var n := 0
var gpu := 0.0
var cpu := 0.0
var main := 0.0


func _initialize() -> void:
	S = (load("res://xanadu_open.tscn") as PackedScene).instantiate()
	root.add_child(S)
	t0 = Time.get_ticks_msec()


func _next(now: int) -> void:
	phase += 1
	mark = now
	n = 0
	gpu = 0.0
	cpu = 0.0
	main = 0.0


func _say(what: String, ms: int) -> void:
	print("CITY_PEOPLE %s: %.1f fps, gpu %.1f ms, render cpu %.1f ms, main thread %.1f ms, %d draws, video memory %d MB, scale %.2f" % [
		what, 1000.0 * n / ms, gpu / n, cpu / n, main / n,
		int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0), root.scaling_3d_scale])


func _process(_d: float) -> bool:
	var now := Time.get_ticks_msec()
	if now - t0 > GIVE_UP_MS:
		print("CITY_PEOPLE gave up: the city or its people never came")
		quit(1)
		return true
	var M: Variant = S.get("erehwon_mount")
	if M == null or M.get("node") == null or M.get("sim") == null:
		return false
	var people: Node3D = M.get("people")
	var vp := root.get_viewport_rid()
	n += 1
	gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp)
	cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp)
	main += 1000.0 * Performance.get_monitor(Performance.TIME_PROCESS)
	match phase:
		0:
			RenderingServer.viewport_set_measure_render_time(vp, true)
			var G: Transform3D = (M.get("node") as Node3D).global_transform
			var y := float(M.call("height_in_town_frame", LOOK_AT.x, LOOK_AT.y))
			var ey := maxf(y, float(M.call("height_in_town_frame", EYE.x, EYE.y))) + 5.0
			S.set("walk_mode", false)
			S.call("_look_from", G * Vector3(EYE.x, ey, EYE.y), G * Vector3(LOOK_AT.x, y + 1.0, LOOK_AT.y))
			_next(now)
		1:
			if now - mark > SETTLE_MS:
				_next(now)
		2:
			if now - mark > ON_MS:
				_say("people drawn", now - mark)
				people.visible = false
				people.process_mode = Node.PROCESS_MODE_DISABLED
				_next(now)
		3:
			if now - mark > 4000:
				_next(now)
		4:
			if now - mark > OFF_MS:
				_say("people hidden", now - mark)
				quit()
				return true
	return false
