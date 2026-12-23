extends RefCounted
# How the hero moves. Five gaits and an idle, all from motion capture (tools/hero_motion), share one clock of the stride and are
# mixed by speed; on top of them he leans, banks, breathes, looks and keeps his planted feet where they stand, on any slope.
# Everything here is in his own frame: +y up, +z the way he faces, +x his left.

const MAIN := 22                       # Hips Spine Spine1 Spine2 Neck Head, L then R: Shoulder Arm ForeArm Hand, L then R: UpLeg Leg Foot ToeBase
const HIPS := 0
const SPINE := 1
const SPINE1 := 2
const SPINE2 := 3
const NECK := 4
const HEAD := 5
const SHOULDER := [6, 10]
const ARM := [7, 11]
const FOREARM := [8, 12]
const HAND := [9, 13]
const UPLEG := [14, 18]
const LEG := [15, 19]
const FOOT := [16, 20]
const TOE := [17, 21]
const WALKS := ["stroll", "walk", "brisk"]
const RUNS := ["jog", "run"]


# a value that is pulled to its goal like a weight on a spring: f in Hz, z the damping (1 comes to rest without passing the goal)
class Spring:
	var x := 0.0
	var v := 0.0

	func to(goal: float, f: float, z: float, dt: float) -> float:
		var n := maxi(1, ceili(dt * f * 9.0))
		var h := dt / n
		var w := TAU * f
		for i in n:
			v += (w * w * (goal - x) - 2.0 * z * w * v) * h
			x += v * h
		return x


class Spring3:
	var x := Vector3.ZERO
	var v := Vector3.ZERO

	func to(goal: Vector3, f: float, z: float, dt: float) -> Vector3:
		var n := maxi(1, ceili(dt * f * 9.0))
		var h := dt / n
		var w := TAU * f
		for i in n:
			v += (w * w * (goal - x) - 2.0 * z * w * v) * h
			x += v * h
		return x


var names: Array = []
var parent := PackedInt32Array()
var rest_q: Array[Quaternion] = []
var rest_t := PackedVector3Array()
var rest_g: Array[Transform3D] = []            # rest pose, whole
var rest_i: Array[Transform3D] = []
var clips := {}                                # name: {q: PackedVector4Array (frame x bone), r: hips' place, c: contact L R, n, T, len, v}
var bones := 0

var phase := 0.0                               # of the stride: 0 the left heel comes down
var idle_t := 0.0
var speed := 0.0
var run_k := 0.0
var mix: Array = []                            # this frame's clips: [name, weight, place in it (frames)]
var q: Array[Quaternion] = []                  # local rotations, all bones
var g: Array[Transform3D] = []                 # his bones as posed, in his frame
var hips := Vector3.ZERO
var contact := [1.0, 1.0]
var accel := Vector3.ZERO                      # in his frame, smoothed
var effort := 0.0                              # out of breath: 0 at rest
var gaze := Vector2.ZERO                       # the eyes in the head: yaw, pitch
var blink := 0.0
var ground: Callable = func(_x: float, _z: float) -> float: return 0.0          # in his frame: height at x, z
var slope: Callable = func(_x: float, _z: float) -> Vector3: return Vector3.UP
var plant := true
var alive := true
var look_at := Vector2.ZERO                    # where he wants to look: yaw, pitch from straight ahead (radians)

var _running := false
var _vel := Vector3.ZERO
var _yaw_rate := Spring.new()
var _lean := Spring3.new()                     # x forward, y twist of the chest behind the hips, z bank
var _bank := Spring.new()
var _twist := Spring.new()
var _head := Spring3.new()
var _drop := Spring.new()
var _grade := Spring.new()
var _shift := Spring.new()                     # standing: weight from one leg to the other
var _shift_to := 0.0
var _shift_in := 1.0
var _lock := [Vector3.ZERO, Vector3.ZERO]      # where each planted foot stands, in the world
var _held := [false, false]
var _off := [Vector3.ZERO, Vector3.ZERO]
var _since := [0.0, 0.0]
var _tilt := [Vector3.UP, Vector3.UP]
var _t := 0.0
var _breath := 0.0
var _blink_in := 2.0
var _blink_t := 1.0
var _sac := Vector2.ZERO
var _sac_in := 1.0
var _rng := RandomNumberGenerator.new()
var _started := false


func setup(p: RefCounted) -> void:
	names = p.head["bones"]
	bones = names.size()
	for x in p.head["parent"]:
		parent.append(int(x))
	var rq: PackedVector4Array = p.vec4s("rest_q")
	rest_t = p.vec3s("rest_t")
	for i in bones:
		rest_q.append(Quaternion(rq[i].x, rq[i].y, rq[i].z, rq[i].w).normalized())
		var l := Transform3D(Basis(rest_q[i]), rest_t[i])
		rest_g.append(l if parent[i] < 0 else rest_g[parent[i]] * l)
		rest_i.append(rest_g[i].affine_inverse())
	# every clip's turns on one side of the sphere, so a mix is a plain weighted sum
	var idle: PackedVector4Array = p.vec4s("gait.idle.q")
	for c: String in p.head["gaits"]:
		var h: Dictionary = p.head["gaits"][c]
		var a: PackedVector4Array = p.vec4s("gait.%s.q" % c)
		for b in bones:
			var last := idle[b]
			for f in int(h["n"]):
				var k := f * bones + b
				if a[k].dot(last) < 0.0:
					a[k] = -a[k]
				last = a[k]
		clips[c] = {"q": a, "r": p.vec3s("gait.%s.r" % c), "n": int(h["n"]), "T": float(h["T"]), "len": float(h["len"]), "v": float(h["len"]) / float(h["T"])}
		if p.has("gait.%s.c" % c):
			clips[c]["c"] = p.vec2s("gait.%s.c" % c)
	q.resize(bones)
	g.resize(bones)
	_rng.seed = 7
	step(0.0, Vector3.ZERO, 0.0, Transform3D.IDENTITY)


static func ss(a: float, b: float, x: float) -> float:
	return smoothstep(a, b, x)


# which clips, how much of each and where in them: from speed alone, with walking and running held apart
func _choose(dt: float) -> void:
	if not _running and speed > 2.25:
		_running = true
	elif _running and speed < 1.95:
		_running = false
	run_k = move_toward(run_k, 1.0 if _running else 0.0, dt / 0.32)
	var rk := ss(0.0, 1.0, run_k)
	var mv := ss(0.02, 0.85, speed)
	mix = []
	var rate := 0.0
	var reach := 0.0
	for part in 2:
		var set_: Array = WALKS if part == 0 else RUNS
		var share := (1.0 - rk) if part == 0 else rk
		if share <= 0.0:
			continue
		var i := 0
		while i < set_.size() - 2 and speed > clips[set_[i + 1]]["v"]:
			i += 1
		var a: Dictionary = clips[set_[i]]
		var b: Dictionary = clips[set_[i + 1]]
		var w := clampf((speed - float(a["v"])) / (float(b["v"]) - float(a["v"])), 0.0, 1.0)
		var ln := lerpf(a["len"], b["len"], w)
		var v := lerpf(a["v"], b["v"], w)
		# slower than the slowest or faster than the fastest: partly shorter or longer steps, partly a slower or quicker beat
		rate += share * v / ln * pow(maxf(speed, 0.25) / v, 0.55)
		reach += share * ln
		if w < 1.0:
			mix.append([set_[i], share * (1.0 - w) * mv])
		if w > 0.0:
			mix.append([set_[i + 1], share * w * mv])
	if mv < 1.0:
		mix.append(["idle", 1.0 - mv])
	if speed > 0.02:
		phase = fposmod(phase + rate * dt, 1.0)
	else:
		phase = 0.18                          # the next step off a stand is a right one, from a planted left foot
	idle_t += dt


func _pose() -> void:
	var sum := PackedVector4Array()
	sum.resize(bones)
	hips = Vector3.ZERO
	contact = [0.0, 0.0]
	for m in mix:
		var c: Dictionary = clips[m[0]]
		var n: int = c["n"]
		var w: float = m[1]
		var x := (phase if m[0] != "idle" else fposmod(idle_t / float(c["T"]), 1.0)) * n
		m.append(x)
		var i := int(x) % n
		var j := (i + 1) % n
		var f := x - floorf(x)
		var wa := w * (1.0 - f)
		var wb := w * f
		var a: PackedVector4Array = c["q"]
		var ia := i * bones
		var ib := j * bones
		for b in bones:
			sum[b] += a[ia + b] * wa + a[ib + b] * wb
		var r: PackedVector3Array = c["r"]
		hips += r[i] * wa + r[j] * wb
		if c.has("c"):
			var k: PackedVector2Array = c["c"]
			var kk := k[i] * wa + k[j] * wb
			contact[0] += kk.x
			contact[1] += kk.y
		else:
			contact[0] += w
			contact[1] += w
	for b in bones:
		var v := sum[b].normalized()
		q[b] = Quaternion(v.x, v.y, v.z, v.w)


func _chain(from := 0) -> void:
	for i in range(from, bones):
		var l := Transform3D(Basis(q[i]), hips if i == HIPS else rest_t[i])
		g[i] = l if parent[i] < 0 else g[parent[i]] * l


# turn a bone about an axis of his frame (not its own)
func _turn(b: int, r: Quaternion) -> void:
	var pq := Quaternion.IDENTITY if parent[b] < 0 else g[parent[b]].basis.get_rotation_quaternion()
	q[b] = (pq.inverse() * r * pq * q[b]).normalized()


static func _wave(t: float, s: float) -> float:       # a slow wander between -1 and 1
	return (sin(t * 1.0 + s) + sin(t * 1.618 + s * 2.3) * 0.7 + sin(t * 0.381 + s * 4.1) * 0.9) / 2.6


# dt seconds on; vel: how fast he goes, in the world; yaw_rate: how fast he is turned (radians a second); node: where he stands
func step(dt: float, vel: Vector3, yaw_rate: float, node: Transform3D) -> void:
	_t += dt
	var lv := node.basis.inverse() * vel
	var sp := Vector2(lv.x, lv.z).length()
	if dt > 0.0:
		var a := (lv - _vel) / dt
		a.y = 0.0
		a += Vector3(yaw_rate * lv.z, 0.0, -yaw_rate * lv.x)                     # turning is acceleration too
		accel = accel.lerp(a.limit_length(14.0), 1.0 - exp(-dt / 0.09))
	_vel = lv
	speed += (sp - speed) * (1.0 - exp(-dt / 0.07))
	if speed < 0.004:
		speed = 0.0
	effort = move_toward(effort, ss(1.6, 3.8, speed), dt / (14.0 if speed > effort * 3.8 else 22.0))
	_choose(dt)
	_pose()
	if alive:
		_live(dt, yaw_rate, lv)
	_chain()
	if plant:
		_feet(dt, node)
	_eyes(dt)
	_started = true


func _live(dt: float, yaw_rate: float, lv: Vector3) -> void:
	var gr := 9.81
	var mv := ss(0.1, 1.2, speed)
	# the ground's slope along the way he goes, felt over a pace
	var up: Vector3 = slope.call(0.0, 0.25)
	var grade := _grade.to(atan2(-up.z, up.y), 1.4, 1.0, dt)                    # uphill is positive
	var yr := _yaw_rate.to(yaw_rate, 3.0, 1.0, dt)
	var bank := _bank.to(clampf(atan(lv.z * yr / gr) * 0.85, -0.32, 0.32), 1.8, 0.75, dt)
	var tilt := _lean.to(Vector3(clampf(accel.z / gr * 0.55, -0.20, 0.24) + grade * (0.42 if grade > 0.0 else 0.26) * lerpf(0.35, 1.0, mv), 0, 0), 2.1, 0.72, dt).x
	# the hips turn first, the chest a beat later, the head already looks where he is going
	var twist := _twist.to(clampf(-yr * 0.16, -0.35, 0.35), 1.5, 0.60, dt)
	var want := Vector3(clampf(look_at.x + yr * 0.34, -1.15, 1.15), clampf(look_at.y, -0.6, 0.5), 0.0)
	var hd := _head.to(want, 2.3, 0.85, dt)
	var d := _t * 0.8
	_breath += dt * lerpf(0.23, 0.62, effort) * TAU
	var br := sin(_breath) * lerpf(0.010, 0.026, effort)
	var still := 1.0 - mv
	_shift_in -= dt
	if _shift_in < 0.0:
		_shift_in = _rng.randf_range(2.5, 6.5)
		_shift_to = _rng.randf_range(-1.0, 1.0)
	var sh := _shift.to(_shift_to, 0.45, 1.0, dt) * still * 0.5
	hips.x += sh * 0.022
	hips -= Vector3(bank * 0.0, 0.0, 0.0)
	var X := Vector3.RIGHT
	var Y := Vector3.UP
	var Z := Vector3.BACK
	_chain_to(HIPS)
	_turn(HIPS, Quaternion(X, tilt * 0.45) * Quaternion(Z, -bank * 0.8 - sh * 0.025) * Quaternion(Y, sh * 0.03 + _wave(d, 0.3) * 0.006))
	for k in 3:
		_chain_to(SPINE + k)
		_turn(SPINE + k, Quaternion(Y, twist / 3.0 + _wave(d, 1.0 + k) * 0.008) * Quaternion(X, tilt * 0.55 / 3.0 - (br if k > 0 else 0.0) + _wave(d * 0.8, 3.0 + k) * 0.006) * Quaternion(Z, -bank * 0.2 / 3.0 + sh * 0.020 + _wave(d * 0.9, 5.0 + k) * 0.006))
	for s in 2:
		var o := 1.0 if s == 0 else -1.0
		_chain_to(SHOULDER[s])
		_turn(SHOULDER[s], Quaternion(Z, o * (sin(_breath - 0.5) * lerpf(0.010, 0.030, effort) + _wave(d, 7.0 + s) * 0.006)))
		_chain_to(ARM[s])                     # arms hang a little late behind a turn and swing out of a bank
		_turn(ARM[s], Quaternion(Y, twist * 0.35) * Quaternion(Z, -bank * 0.35 + o * _wave(d * 0.7, 9.0 + s) * 0.012) * Quaternion(X, -tilt * 0.5 + _wave(d * 0.6, 11.0 + s) * 0.012))
	# the head steadies itself: it gives back most of what the hips and spine did, and turns to look
	_chain_to(NECK)
	var fwd := g[SPINE2].basis * rest_i[SPINE2].basis * Z
	var pitch := asin(clampf(fwd.y, -1.0, 1.0))
	var yaw := atan2(fwd.x, fwd.z)
	var rt := g[SPINE2].basis * rest_i[SPINE2].basis * X
	var roll := asin(clampf(rt.y, -1.0, 1.0))
	var ny := hd.x - yaw * 0.75
	_turn(NECK, Quaternion(Y, ny * 0.45) * Quaternion(X, pitch * 0.30 - hd.y * 0.4) * Quaternion(Z, -roll * 0.35))
	_chain_to(HEAD)
	_turn(HEAD, Quaternion(Y, ny * 0.55 + _wave(d * 1.1, 13.0) * 0.018) * Quaternion(X, pitch * 0.35 - hd.y * 0.6 + _wave(d * 0.9, 14.0) * 0.014) * Quaternion(Z, -roll * 0.35 + _wave(d * 0.7, 15.0) * 0.010))


func _chain_to(b: int) -> void:                # only the bones above b
	var up := PackedInt32Array()
	var i := parent[b]
	while i >= 0:
		up.append(i)
		i = parent[i]
	up.reverse()
	for k in up:
		var l := Transform3D(Basis(q[k]), hips if k == HIPS else rest_t[k])
		g[k] = l if parent[k] < 0 else g[parent[k]] * l


# planted feet stay where they came down, soles lie along the ground, and the hips sink so both can reach
func _feet(dt: float, node: Transform3D) -> void:
	var inv := node.affine_inverse()
	var want := [Vector3.ZERO, Vector3.ZERO]
	var low := 0.0
	for s in 2:
		var a := g[FOOT[s]].origin
		var down: bool = contact[s] > 0.55
		_since[s] += dt
		if down:
			if not _held[s]:
				_held[s] = true
				_since[s] = 0.0
				_lock[s] = node * (a + _off[s])
			var o: Vector3 = inv * _lock[s] - a
			o.y = 0.0
			if o.length() > (0.16 if speed > 0.3 else 0.13):           # dragged too far: a new step
				_held[s] = false
				_off[s] = o
			else:
				_off[s] = o
		else:
			_held[s] = false
			_off[s] = (_off[s] as Vector3) * exp(-dt / 0.075)
		var p: Vector3 = a + _off[s]
		var toe := g[TOE[s]].origin - a
		var h: float = ground.call(p.x, p.z)
		var ht: float = ground.call(p.x + toe.x, p.z + toe.z)
		var hh: float = maxf(h, lerpf(h, ht, 0.45))
		var n: Vector3 = slope.call(p.x + toe.x * 0.4, p.z + toe.z * 0.4)
		_tilt[s] = ((_tilt[s] as Vector3).lerp(n, 1.0 - exp(-dt / 0.05)) if dt > 0.0 else n).normalized()
		var lift := a.y
		want[s] = Vector3(p.x, hh, p.z) + Vector3.UP * lift * 0.35 + (_tilt[s] as Vector3) * lift * 0.65
		if contact[s] > 0.05:
			low = minf(low, (want[s].y - a.y) * clampf(contact[s] * 1.4, 0.0, 1.0))
	var drop := low if not _started else _drop.to(low, 4.5, 0.95, dt)
	if not _started:
		_drop.x = low
	# no leg pulled straight: sink a little more if one cannot reach
	for s in 2:
		var hp := g[UPLEG[s]].origin + Vector3(0, drop, 0)
		var full := (rest_g[UPLEG[s]].origin.distance_to(rest_g[LEG[s]].origin) + rest_g[LEG[s]].origin.distance_to(rest_g[FOOT[s]].origin)) * 0.992
		var t: Vector3 = want[s]
		var flat := Vector2(hp.x - t.x, hp.z - t.z).length()
		if contact[s] > 0.3 and hp.distance_to(t) > full and flat < full:
			drop -= (hp.y - t.y) - sqrt(full * full - flat * flat)
	hips.y += drop
	_chain()
	for s in 2:
		_reach(s, want[s])


func _reach(s: int, t: Vector3) -> void:
	var u: int = UPLEG[s]
	var k: int = LEG[s]
	var f: int = FOOT[s]
	var a := g[u].origin
	var b := g[k].origin
	var c := g[f].origin
	var foot := g[f].basis.get_rotation_quaternion()
	var l1 := a.distance_to(b)
	var l2 := b.distance_to(c)
	var d := clampf(a.distance_to(t), absf(l1 - l2) + 0.02, (l1 + l2) * 0.9985)
	var ax := (b - a).cross(c - b)
	if ax.length() < 1e-4:
		ax = Vector3.RIGHT
	ax = ax.normalized()
	var now := (a - b).angle_to(c - b)
	var then := acos(clampf((l1 * l1 + l2 * l2 - d * d) / (2.0 * l1 * l2), -1.0, 1.0))
	_turn(k, Quaternion(ax, now - then))
	_chain_leg(u)
	var c2 := g[f].origin
	_turn(u, Quaternion((c2 - a).normalized(), (t - a).normalized()))
	_chain_leg(u)
	# the sole along the ground, as far as an ankle goes
	var up: Vector3 = _tilt[s]
	var ang := Vector3.UP.angle_to(up)
	var k2 := lerpf(0.35, 1.0, clampf(contact[s], 0.0, 1.0)) * (minf(ang, 0.62) / ang if ang > 1e-4 else 0.0)
	var lay := Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, up), k2)
	var pq := g[k].basis.get_rotation_quaternion()
	q[f] = (pq.inverse() * lay * foot).normalized()
	_chain_leg(u)


func _chain_leg(u: int) -> void:
	for i in range(u, u + 4):
		g[i] = g[parent[i]] * Transform3D(Basis(q[i]), rest_t[i])


func _eyes(dt: float) -> void:
	_blink_in -= dt
	if _blink_in < 0.0:
		_blink_in = _rng.randf_range(1.8, 6.0) if _rng.randf() > 0.15 else 0.28
		_blink_t = 0.0
	_blink_t += dt
	blink = ss(0.0, 0.07, _blink_t) * (1.0 - ss(0.09, 0.20, _blink_t))
	_sac_in -= dt
	if _sac_in < 0.0:
		_sac_in = _rng.randf_range(0.5, 2.6)
		_sac = Vector2(_rng.randf_range(-0.16, 0.16), _rng.randf_range(-0.07, 0.05))
	# the eyes go first, the head follows and they come back to the middle
	var lead := Vector2(look_at.x - _head.x.x, look_at.y - _head.x.y)
	var w := Vector2(clampf(_sac.x + lead.x, -0.45, 0.45), clampf(_sac.y + lead.y, -0.28, 0.22))
	gaze = gaze.lerp(w, 1.0 - exp(-dt / 0.022)) if dt > 0.0 else w
