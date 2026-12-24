# DYNAMIC RESOLUTION (docs/FEATURE-GAP-2026-12-21.md, "dynamic resolution"): a node on the viewport that draws the world.
# It reads the viewport's measured GPU render time (the number the perf harness samples: tests/perf/route_harness.gd,
# RenderingServer.viewport_get_measured_render_time_gpu) and moves Viewport.scaling_3d_scale between a floor and the
# tier's own scale, to hold the tier's frame budget (KratorLook.CAPS frame_ms). KratorLook.attach_dyn_res makes it where
# a tier asks (`dyn_res`: low and high, never photo); --no-dyn-res leaves the scale where the tier put it.
#   var d := KratorDynRes.new(); viewport.add_child(d); d.configure(16.7, 0.6, 1.0)
# The decision is `decide`, a static function with no engine state, so a test drives it with made-up frame times.
# Hysteresis: the scale falls when the window's mean is over the budget and rises only when it is under `UP_AT` of it.
# One step up at the floor (0.60 to 0.65) costs 17 % more pixels, which from under 80 % lands under 94 %: it does not
# fall straight back. A window is half a second, so the render buffers are remade twice a second at most.
# Where the GPU time is not measured (headless, the compatibility renderer: it reads 0) the scale is left alone.
# Not judged on a GPU: the steps, the window and the upscaler under a scale below 1 (the high tier's is bilinear).
class_name KratorDynRes
extends Node

const STEP := 0.05
const UP_AT := 0.80        # rise when the mean frame is under this share of the budget
const DOWN_AT := 1.0       # fall when it is over this share
const HARD_AT := 1.25      # two steps at once past this share
const WINDOW_S := 0.5
const MIN_SAMPLES := 8

var budget_ms := 0.0       # 0: off
var lo := 0.6
var hi := 1.0
var scale := 1.0
var changes := 0           # how many times the scale moved (a HUD or a perf log reads it)
var last_ms := 0.0         # the last window's mean GPU time

var _sum := 0.0
var _n := 0
var _t := 0.0
var _measuring := false


# The next scale for a window whose mean frame took avg_ms against budget_ms. No data (avg_ms or budget_ms at 0 or
# under) keeps the scale. Always within [lo, hi]
static func decide(cur: float, avg_ms: float, budget_ms_: float, lo_ := 0.6, hi_ := 1.0, step := STEP) -> float:
	var a := minf(lo_, hi_)
	var b := maxf(lo_, hi_)
	var s := clampf(cur, a, b)
	if budget_ms_ <= 0.0 or avg_ms <= 0.0 or not is_finite(avg_ms):
		return s
	if avg_ms > budget_ms_ * HARD_AT:
		s -= step * 2.0
	elif avg_ms > budget_ms_ * DOWN_AT:
		s -= step
	elif avg_ms < budget_ms_ * UP_AT:
		s += step
	return clampf(s, a, b)


# budget 0 switches it off and puts the viewport's scale at hi
func configure(p_budget_ms: float, p_lo: float, p_hi: float) -> void:
	budget_ms = maxf(0.0, p_budget_ms)
	lo = minf(p_lo, p_hi)
	hi = maxf(p_lo, p_hi)
	scale = hi
	_sum = 0.0
	_n = 0
	_t = 0.0
	if is_inside_tree():
		_measure(budget_ms > 0.0)
		_write()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_measure(budget_ms > 0.0)


func _exit_tree() -> void:
	_measure(false)


func _measure(on: bool) -> void:
	var vp := get_viewport()
	if vp == null or on == _measuring:
		return
	_measuring = on
	if on:   # (never switched off again: a perf harness on the same viewport may be reading it)
		RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)


func _write() -> void:
	var vp := get_viewport()
	if vp != null and not is_equal_approx(vp.scaling_3d_scale, scale):
		vp.scaling_3d_scale = scale


func _process(dt: float) -> void:
	if budget_ms <= 0.0:
		return
	var vp := get_viewport()
	if vp == null:
		return
	var ms := RenderingServer.viewport_get_measured_render_time_gpu(vp.get_viewport_rid())
	if ms > 0.0:
		_sum += ms
		_n += 1
	_t += dt
	if _t < WINDOW_S:
		return
	if _n >= MIN_SAMPLES:
		last_ms = _sum / float(_n)
		var nxt := decide(scale, last_ms, budget_ms, lo, hi)
		if not is_equal_approx(nxt, scale):
			scale = nxt
			changes += 1
			_write()
	_sum = 0.0
	_n = 0
	_t = 0.0
