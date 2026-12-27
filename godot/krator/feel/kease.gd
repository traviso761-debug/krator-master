## THE EASING HELPER (2026-12-22): the usual in/out curves on t in 0..1 and two frame-rate-independent smoothers, shared by
## the camera, the walker and (as they move over) UI and doors. Every function is pure.
##   KEase.out_cubic(t)                              # 0..1 -> 0..1; t is clamped
##   KEase.curve("in_out_quad", t)                   # the same by name (data-driven callers)
##   KEase.damp(cur, target, rate, dt)               # exponential approach: the same result at any frame rate
##   KEase.smooth_damp(cur, target, vel, time, dt)   # critically damped spring -> Vector2(value, velocity)
##   KEase.smooth_damp_v3(cur, target, vel, time, dt) # -> [Vector3 value, Vector3 velocity]
class_name KEase
extends RefCounted


static func _c(t: float) -> float:
	return clampf(t, 0.0, 1.0)


static func linear(t: float) -> float:
	return _c(t)


static func in_quad(t: float) -> float:
	t = _c(t)
	return t * t


static func out_quad(t: float) -> float:
	t = _c(t)
	return 1.0 - (1.0 - t) * (1.0 - t)


static func in_out_quad(t: float) -> float:
	t = _c(t)
	return 2.0 * t * t if t < 0.5 else 1.0 - 2.0 * (1.0 - t) * (1.0 - t)


static func in_cubic(t: float) -> float:
	t = _c(t)
	return t * t * t


static func out_cubic(t: float) -> float:
	var u := 1.0 - _c(t)
	return 1.0 - u * u * u


static func in_out_cubic(t: float) -> float:
	t = _c(t)
	if t < 0.5:
		return 4.0 * t * t * t
	var u := 1.0 - t
	return 1.0 - 4.0 * u * u * u


static func out_expo(t: float) -> float:
	t = _c(t)
	return 1.0 if t >= 1.0 else 1.0 - pow(2.0, -10.0 * t)


## a small overshoot past 1 before settling (pick-up pops, button feedback)
static func out_back(t: float, s: float = 1.70158) -> float:
	var u := _c(t) - 1.0
	return 1.0 + (s + 1.0) * u * u * u + s * u * u


static func smooth3(t: float) -> float:
	t = _c(t)
	return t * t * (3.0 - 2.0 * t)


static func smootherstep(t: float) -> float:
	t = _c(t)
	return t * t * t * (t * (6.0 * t - 15.0) + 10.0)


static func curve(curve_name: String, t: float) -> float:
	match curve_name:
		"in_quad": return in_quad(t)
		"out_quad": return out_quad(t)
		"in_out_quad": return in_out_quad(t)
		"in_cubic": return in_cubic(t)
		"out_cubic": return out_cubic(t)
		"in_out_cubic": return in_out_cubic(t)
		"out_expo": return out_expo(t)
		"out_back": return out_back(t)
		"smoothstep": return smooth3(t)
		"smootherstep": return smootherstep(t)
	return linear(t)


## the share of the remaining distance covered in dt at `rate` per second (use as a lerp weight)
static func damp_weight(rate: float, dt: float) -> float:
	return 1.0 - exp(-maxf(rate, 0.0) * maxf(dt, 0.0))


static func damp(cur: float, target: float, rate: float, dt: float) -> float:
	return lerpf(cur, target, damp_weight(rate, dt))


static func damp_v3(cur: Vector3, target: Vector3, rate: float, dt: float) -> Vector3:
	return cur.lerp(target, damp_weight(rate, dt))


## a critically damped spring toward target: no overshoot, settles in about smooth_time. Returns Vector2(value, velocity);
## the caller keeps the velocity for the next frame.
static func smooth_damp(cur: float, target: float, vel: float, smooth_time: float, dt: float) -> Vector2:
	if dt <= 0.0:
		return Vector2(cur, vel)
	var st := maxf(smooth_time, 0.0001)
	var omega := 2.0 / st
	var x := omega * dt
	var e := 1.0 / (1.0 + x + 0.48 * x * x + 0.235 * x * x * x)
	var change := cur - target
	var temp := (vel + omega * change) * dt
	var out_v := (vel - omega * temp) * e
	var out := target + (change + temp) * e
	if (target - cur > 0.0) == (out > target):
		out = target
		out_v = 0.0
	return Vector2(out, out_v)


static func smooth_damp_v3(cur: Vector3, target: Vector3, vel: Vector3, smooth_time: float, dt: float) -> Array:
	var x := smooth_damp(cur.x, target.x, vel.x, smooth_time, dt)
	var y := smooth_damp(cur.y, target.y, vel.y, smooth_time, dt)
	var z := smooth_damp(cur.z, target.z, vel.z, smooth_time, dt)
	return [Vector3(x.x, y.x, z.x), Vector3(x.y, y.y, z.y)]
