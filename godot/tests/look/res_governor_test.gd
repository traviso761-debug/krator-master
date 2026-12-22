# THE RESOLUTION GOVERNOR, HEADLESS (krator/res_governor.gd; after Swash's lab/resolution/check.ts, MIT): synthetic frame
# times fed through feed(), no GPU and no scene. Each case and its negative:
#   1. GPU-bound at 1.2x the budget steps down, and only after two overloaded windows (not one)
#   2. still overloaded after the hold, the next step comes at once; never below the floor (0.75)
#   3. CPU-bound (late frames, the GPU at half the budget) never steps down
#   4. a single hitch (a 400 ms frame) is not counted
#   5. back up when the predicted load fits (< 0.8), not while it would not
#   6. an up followed by a down within 8 windows doubles the patience
#   7. the budget takes the display's period when that is longer than the target's
# Run: python tools/harness.py lock --lane auto --stall 90 --desc "..." -- <godot> --headless --path godot
#   --script res://tests/look/res_governor_test.gd
extends SceneTree

const Gov := preload("res://krator/res_governor.gd")

var fails := 0
var passes := 0


func _check(ok: bool, what: String) -> void:
	if ok:
		passes += 1
		print("PASS ", what)
	else:
		fails += 1
		print("FAIL ", what)


func _gov(fps := 50.0) -> Node:
	var g: Node = Gov.new()
	g.set("target_fps", fps)
	return g


## `windows` half-second windows of frames at these times (30 frames a window)
func _run(g: Node, windows: int, gpu_ms: float, frame_ms: float) -> int:
	var changes := 0
	for w in windows:
		for k in 30:
			if g.call("feed", gpu_ms, frame_ms, 0.5 / 30.0 + 1e-4):
				changes += 1
	return changes


func _initialize() -> void:
	var b := 20.0   # 50 fps
	# 1
	var g := _gov()
	_run(g, 1, 1.2 * b, 1.2 * b)
	_check(int(g.get("step")) == 0, "one overloaded window does not step down")
	_run(g, 1, 1.2 * b, 1.2 * b)
	_check(int(g.get("step")) == 1, "two overloaded windows step down (step %d)" % int(g.get("step")))
	# 2
	_run(g, 1, 1.2 * b, 1.2 * b)   # the hold
	_run(g, 1, 1.2 * b, 1.2 * b)
	_check(int(g.get("step")) == 2, "still overloaded after the hold: the next step at once (step %d)" % int(g.get("step")))
	_run(g, 6, 1.5 * b, 1.5 * b)
	_check(int(g.get("step")) == 2 and is_equal_approx(float(g.call("scale")), 0.75), "never below the floor (scale %.3f)" % float(g.call("scale")))
	# 3
	var c := _gov()
	_run(c, 12, 0.5 * b, 1.6 * b)
	_check(int(c.get("step")) == 0, "CPU-bound (late frames, the GPU at 0.5) never steps down")
	_check(int((c.get("stats") as Dictionary)["cpu_bound"]) >= 10, "CPU-bound windows are counted (%d)" % int((c.get("stats") as Dictionary)["cpu_bound"]))
	var c2 := _gov()
	_run(c2, 3, 0.8 * b, 1.6 * b)
	_check(int(c2.get("step")) == 1, "negative: late frames with the GPU at 0.8 do step down")
	# 4
	var h := _gov()
	for w in 4:
		for k in 30:
			h.call("feed", 0.6 * b, 400.0 if k == 0 else 0.6 * b, 0.5 / 30.0 + 1e-4)
	_check(int(h.get("step")) == 0, "a hitch a window is not counted")
	# 5
	var u := _gov()
	_run(u, 2, 1.2 * b, 1.2 * b)
	_check(int(u.get("step")) == 1, "set up: one step down")
	_run(u, 6, 0.75 * b, 0.75 * b)   # predicted at the top: 0.75 x (1/0.866)^2 = 1.0: no
	_check(int(u.get("step")) == 1, "no step up while the predicted load would not fit")
	_run(u, 4, 0.5 * b, 0.5 * b)     # predicted 0.67: yes, after patience (2)
	_check(int(u.get("step")) == 0, "back up once the predicted load fits (step %d)" % int(u.get("step")))
	# 6
	var p0 := int(u.get("patience"))
	_run(u, 3, 1.2 * b, 1.2 * b)
	_check(int(u.get("step")) == 1 and int(u.get("patience")) == 2 * p0, "a down soon after an up doubles the patience (%d -> %d)" % [p0, int(u.get("patience"))])
	# 7
	var d := _gov(120.0)
	d.set("display_hz", 60.0)
	_check(is_equal_approx(float(d.call("budget_ms")), 1000.0 / 60.0), "the budget is the display's period when it is longer (%.2f ms)" % float(d.call("budget_ms")))
	print("RES-GOVERNOR: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
