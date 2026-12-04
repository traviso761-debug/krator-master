extends SceneTree
## Holes while the ground streams (the owner, 2026-12-04: "far terrain loads in a second or two before medium-far terrain and
## leaves hollow spots for a second or two"), headless, on the Xanadu sphere (krator/xa_region_ground.gd on eh_region_ground.gd):
##   & <godot> --headless --path godot --script res://tests/ground_holes_test.gd
## The eye jumps to ground never drawn (jump_to with settle off, as a windowed teleport does) and, every frame until the rings
## settle, each chunk the rings want is probed at its centre and four quarter points: a point no drawn, shown chunk of any level
## covers is a hole. Each check has a negative, the same jump elsewhere with the fallback off:
##   - the mid rings (levels 0-4, the slow 16 m tiles) show no hole from the frame their fallback (the level-5 chunks under
##     ring 4, built first) is drawn; negative: without it they are holes until their own tiles are read;
##   - every hole is gone within the first HOLE_SHARE of the settle (what is left is ring 5's own chunks building, 16-32 km
##     out); negative: without the fallback holes last to the end of it.
## Set GH_DEBUG=1 for a line every ten frames (holes by level, the fallback, the queues).

const HOLE_SHARE := 0.15
const STOP_ON := [60000.0, 20000.0]   # far from the start, never drawn
const STOP_OFF := [-60000.0, -40000.0]
const RegionScript := preload("res://krator/eh_region_ground.gd")

var scene: Node3D = null
var region: RefCounted = null
var frame := 0
var fails := 0
var passes := 0
var phase := 0
var t_jump := 0
var run := {}
var by_lv := {}


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	scene = (load("res://xanadu_open.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(scene)


func _covered(p: Vector2, ch: Dictionary) -> bool:
	for lv in range(RegionScript.LEVEL_CELLS.size()):
		var cm: float = RegionScript.chunk_m(lv)
		var c: Variant = ch.get(RegionScript._key(lv, floori(p.x / cm), floori(p.y / cm)))
		if c == null:
			continue
		var n: MeshInstance3D = (c as Dictionary)["node"]
		if n != null and n.visible:
			return true
	return false


## wanted chunks whose area shows a hole (by_lv: the count per level)
func _holes() -> int:
	var ch: Dictionary = region.get("chunks")
	var want: Dictionary = region.get("_want")
	var n := 0
	for k_v: Variant in want.keys():
		var c: Variant = ch.get(k_v)
		if c == null or (c as Dictionary)["node"] != null:
			continue                      # (_plan makes an entry for every wanted key)
		var lv: int = int((c as Dictionary)["lv"])
		var cm: float = RegionScript.chunk_m(lv)
		var x0 := float((c as Dictionary)["i"]) * cm
		var z0 := float((c as Dictionary)["j"]) * cm
		for q: Vector2 in [Vector2(0.5, 0.5), Vector2(0.2, 0.2), Vector2(0.8, 0.2), Vector2(0.2, 0.8), Vector2(0.8, 0.8)]:
			if not _covered(Vector2(x0 + q.x * cm, z0 + q.y * cm), ch):
				n += 1
				by_lv[lv] = int(by_lv.get(lv, 0)) + 1
				break
	return n


func _fallback_drawn() -> Vector2i:
	var fb: Dictionary = region.get("_fallback")
	var d := 0
	for k_v: Variant in fb.keys():
		var c: Variant = (region.get("chunks") as Dictionary).get(k_v)
		if c != null and (c as Dictionary)["node"] != null:
			d += 1
	return Vector2i(fb.size(), d)


func _start_jump(stop: Array, fb: bool) -> void:
	region.set("fallback_on", fb)
	t_jump = Time.get_ticks_msec()
	scene.call("jump_to", float(stop[0]), float(stop[1]), 120.0, false)
	run = {"frames": 0, "last_hole": -1, "last_mid_hole": -1, "fb_frame": -1, "mid_after_fb": 0, "max_holes": 0, "ms_holes": 0, "ms": 0}


## one frame of a run; true when the rings have settled
func _measure() -> bool:
	by_lv = {}
	var h := _holes()
	var f := int(run["frames"]) + 1
	run["frames"] = f
	var fbd := _fallback_drawn()
	if int(run["fb_frame"]) < 0 and fbd.x > 0 and fbd.y == fbd.x:
		run["fb_frame"] = f
	var mid := 0
	for lv in range(5):
		mid += int(by_lv.get(lv, 0))
	if h > 0:
		run["last_hole"] = f
		run["max_holes"] = maxi(int(run["max_holes"]), h)
		run["ms_holes"] = Time.get_ticks_msec() - t_jump
	if mid > 0:
		run["last_mid_hole"] = f
		if int(run["fb_frame"]) >= 0:
			run["mid_after_fb"] = int(run["mid_after_fb"]) + 1
	if OS.get_environment("GH_DEBUG") == "1" and f % 10 == 1:
		print("    f%d holes %d by level %s; fallback %d (%d drawn); queues %d + %d wide, tasks %d" % [f, h, str(by_lv), fbd.x, fbd.y,
			(region.get("_queue") as Array).size(), (region.get("_queue_wide") as Array).size(), int(region.get("_tasks"))])
	run["ms"] = Time.get_ticks_msec() - t_jump
	return bool(region.call("is_settled")) or f > 3000


func _report(tag: String) -> void:
	print("  %s: settled in %d frames (%d ms); fallback drawn at frame %d; mid-ring holes to frame %d; any hole to frame %d (%d ms), most %d chunks" % [
		tag, run["frames"], run["ms"], run["fb_frame"], run["last_mid_hole"], run["last_hole"], run["ms_holes"], run["max_holes"]])


func _process(_dt: float) -> bool:
	frame += 1
	if scene == null:
		return false
	if region == null:
		region = scene.get("region")
		return false
	if frame > 20000:
		print("FAIL timed out")
		quit(1)
		return true
	if phase == 0 and frame >= 4:
		_start_jump(STOP_ON, true)
		phase = 1
	elif phase == 1:
		if _measure():
			_report("fallback on ")
			var share := float(run["last_hole"]) / float(run["frames"])
			ok("the mid rings show no hole once their fallback is drawn", int(run["fb_frame"]) > 0 and int(run["mid_after_fb"]) == 0,
				"fallback drawn at frame %d, %d frames with a mid-ring hole after it" % [run["fb_frame"], run["mid_after_fb"]])
			ok("every hole is gone within the first %d%% of the settle" % int(HOLE_SHARE * 100.0), share <= HOLE_SHARE,
				"last at frame %d of %d (%d%%)" % [run["last_hole"], run["frames"], int(share * 100.0)])
			_start_jump(STOP_OFF, false)
			phase = 2
	elif phase == 2:
		if _measure():
			_report("fallback off")
			var share := float(run["last_hole"]) / float(run["frames"])
			ok("negative: the fallback off, the mid rings are holes until their tiles are read (the check catches it)",
				int(run["fb_frame"]) < 0 and int(run["last_mid_hole"]) > 20, "mid-ring holes to frame %d" % int(run["last_mid_hole"]))
			ok("negative: the fallback off, holes last past %d%% of the settle (the check catches it)" % int(HOLE_SHARE * 100.0), share > HOLE_SHARE,
				"last at frame %d of %d (%d%%)" % [run["last_hole"], run["frames"], int(share * 100.0)])
			region.set("fallback_on", true)
			print("ground_holes_test: %d passed, %d failed" % [passes, fails])
			quit(1 if fails > 0 else 0)
			return true
	return false
