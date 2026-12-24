## THE RESOLUTION GOVERNOR (2026-12-22; ADDON-EVAL-SIERRA-WATER.md P1, shortlist 6). When the GPU cannot hold the frame rate
## for a while, the 3D picture's resolution steps down; when the next step up would fit with room to spare, it steps back up.
## The rules are Swash's (Zicore, MIT: src/app/resolution.ts; godot/ADDON-EVAL-SWASH.md), not Sierra's (an EMA with a
## pressure count, eight fine steps), because Swash's tells a GPU-bound frame from a CPU-bound one, and the open world is
## often CPU-bound, where a smaller picture buys nothing:
##   - judged in half-second windows of at least 24 frames, by medians; a frame over 250 ms is a hitch and not counted;
##   - load = the window's median GPU ms / the budget (1000 / target fps, or the display's period if that is longer);
##   - overloaded: load > 0.9, or late frames (the median frame > 1.25 x budget) while load > 0.75. Late frames with the GPU
##     at 0.75 or less are the CPU's: no step;
##   - down one step after 2 overloaded windows in a row (and the next at once if still overloaded); steps keep 3/4 of the
##     pixels each: 1, 0.866, 0.75 (the floor), times the tier's own scale;
##   - up only when the load predicted at the next step, load x (next / now)^2, stays under 0.8 for `patience` windows.
##     Patience starts at 2; a step down within 8 windows of a step up doubles it (to 16); an up that holds halves it;
##   - one window is skipped after every change (the render buffers are remade).
## Opt-in: --res-governor (with --res-target=<fps>, default 50: the open world's gate). Off, nothing changes.
## The decision is feed() on plain numbers (tests/look/res_governor_test.gd drives it headless); the node applies it.
extends Node

const STEPS: Array[float] = [1.0, 0.866, 0.75]
const WINDOW_S := 0.5
const WINDOW_MIN := 24
const HITCH_MS := 250.0
const OVER := 0.9
const LATE := 1.25
const LATE_LOAD := 0.75
const UP_LOAD := 0.8
const PATIENCE_MIN := 2
const PATIENCE_MAX := 16
const BOUNCE_WINDOWS := 8

var target_fps := 50.0
var display_hz := 0.0          # 0: unknown (the budget is the target's)
var base_scale := 1.0          # the tier's own scale: the steps multiply it
var step := 0
var patience := PATIENCE_MIN
var stats := {"windows": 0, "downs": 0, "ups": 0, "cpu_bound": 0, "last_load": 0.0}

var _gpu: PackedFloat32Array = []
var _frame: PackedFloat32Array = []
var _t := 0.0
var _over_run := 0
var _calm_run := 0
var _hold := 0
var _since_up := 1 << 20
var _vp: Viewport = null
var _base_mode := -1


static func wanted() -> bool:
	return OS.get_cmdline_user_args().has("--res-governor")


## a governor on `vp`, its base the viewport's present scale (the tier's), its target from --res-target
static func make(vp: Viewport) -> Node:
	var g: Node = (load("res://krator/res_governor.gd") as GDScript).new()
	g.name = "ResGovernor"
	g.set("_vp", vp)
	g.set("base_scale", vp.scaling_3d_scale)
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--res-target="):
			g.set("target_fps", clampf(float(a.get_slice("=", 1)), 15.0, 240.0))
	g.set("display_hz", DisplayServer.screen_get_refresh_rate())
	RenderingServer.viewport_set_measure_render_time(vp.get_viewport_rid(), true)
	return g


func budget_ms() -> float:
	var b := 1000.0 / target_fps
	if display_hz > 1.0:
		b = maxf(b, 1000.0 / display_hz)
	return b


func scale() -> float:
	return base_scale * STEPS[step]


static func _median(a: PackedFloat32Array) -> float:
	var s := a.duplicate()
	s.sort()
	return s[s.size() / 2]


## one frame: its GPU time and its whole frame time (ms), and the seconds it took. Returns true when the step changed
func feed(gpu_ms: float, frame_ms: float, dt: float) -> bool:
	_t += dt
	if frame_ms <= HITCH_MS:
		_gpu.append(gpu_ms)
		_frame.append(frame_ms)
	if _t < WINDOW_S or _gpu.size() < WINDOW_MIN:
		return false
	var g := _median(_gpu)
	var f := _median(_frame)
	_gpu.clear()
	_frame.clear()
	_t = 0.0
	return _window(g, f)


func _window(g: float, f: float) -> bool:
	stats["windows"] += 1
	_since_up += 1
	if _hold > 0:
		_hold -= 1
		return false
	var b := budget_ms()
	var load_now := g / b
	stats["last_load"] = snappedf(load_now, 0.001)
	var late := f > LATE * b
	var over := load_now > OVER or (late and load_now > LATE_LOAD)
	if late and not over:
		stats["cpu_bound"] += 1
	if over:
		_calm_run = 0
		_over_run += 1
		# (the run is not reset by a step down: still overloaded after the hold, the next step comes at once)
		if step < STEPS.size() - 1 and _over_run >= 2:
			step += 1
			stats["downs"] += 1
			_hold = 1
			if _since_up <= BOUNCE_WINDOWS:
				patience = mini(patience * 2, PATIENCE_MAX)
			return true
		return false
	_over_run = 0
	# an up that held for BOUNCE_WINDOWS: the next may come sooner
	if _since_up == BOUNCE_WINDOWS + 1:
		patience = maxi(patience / 2, PATIENCE_MIN)
	if step == 0:
		return false
	var nxt := STEPS[step - 1] / STEPS[step]
	if load_now * nxt * nxt < UP_LOAD:
		_calm_run += 1
	else:
		_calm_run = 0
	if _calm_run >= patience:
		step -= 1
		stats["ups"] += 1
		_calm_run = 0
		_hold = 1
		_since_up = 0
		return true
	return false


func _ready() -> void:
	process_priority = 1000   # after the frame's own work


func _process(dt: float) -> void:
	if _vp == null:
		return
	var rid := _vp.get_viewport_rid()
	var gpu := RenderingServer.viewport_get_measured_render_time_gpu(rid)
	if gpu <= 0.0:
		return   # no GPU timer (headless, or not yet measured): the governor waits rather than guess
	if feed(gpu, dt * 1000.0, dt):
		if _base_mode < 0:
			_base_mode = _vp.scaling_3d_mode
		_vp.scaling_3d_scale = scale()
		# FSR1 sharpens what it scales up; at the top step the tier's own mode again
		if step > 0 and _base_mode == Viewport.SCALING_3D_MODE_BILINEAR:
			_vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR
		elif step == 0:
			_vp.scaling_3d_mode = _base_mode as Viewport.Scaling3DMode
