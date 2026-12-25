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
const SOLE := 0.016                    # the boots' soles, under his bare feet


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
var grip := true                               # off: the feet follow the ground's height, but none is held (faster than legs can go)
var alive := true
var look_at := Vector2.ZERO                    # where he wants to look: yaw, pitch from straight ahead (radians)

var sole := SOLE                               # what his shoes are thick
var wide := 0.0                                # how much farther from his sides his arms hang than the captured ones (radians); half of it as he goes
var lift := 0.0                                # how much higher his hips stand than the hips the strides were fitted to
var stand_q := PackedVector4Array()            # another way of standing than his own, if a figure has one (hero_gait.gd): local turns, all bones
var stand_r := Vector3.ZERO                    # and where the hips are in it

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
var _lock_yaw := [0.0, 0.0]
var _held := [false, false]
var _off := [Vector3.ZERO, Vector3.ZERO]       # how far each foot is held from where the pose has it, in his frame
var _spin := [0.0, 0.0]                        # and how far turned
var _back := [Spring3.new(), Spring3.new()]    # a foot let go comes back to the pose: x, turn, z
var _step := [-1.0, -1.0]                      # a small step to where the pose wants the foot, 0 to 1; -1 none
var _from := [Vector3.ZERO, Vector3.ZERO]
var _sink := Spring.new()
var _on_heel := [false, false]
var _raised := [0.0, 0.0]                      # how far each heel is lifted beyond the pose (radians)
var _spent := [false, false]                   # its leg was left behind to its full length: it is off the ground until its next step
var _down := [1.0, 1.0]                        # how firmly each foot stands: contact, a little eased
var _flat := [1.0, 1.0]                        # how much of each foot's lean to a side is taken out of it
var _under := []                               # each foot's two sole points, in the foot's own frame
var _long := [0.0, 0.0]                        # its leg, straight
var _gait := 0.0                               # the pace his gait has caught up with
var _share := {}                               # how much of each clip is in him now: follows what his pace asks for
var stride := 1.0                              # his steps against the captured ones: what the beat does not make up
var _tilt := [Vector3.UP, Vector3.UP]
var _over := [Vector3.ZERO, Vector3.ZERO]      # the ground under each foot last frame, in the world
var _ledge := [0.0, 0.0]                       # how far a foot in the air still is from it, after an edge
var _near := PackedVector4Array()              # a turn a bone, to tell which side of the sphere the clips are on
var _t := 0.0
var _breath := 0.0
var _blink_in := 2.0
var _blink_t := 1.0
var _sac := Vector2.ZERO
var _sac_in := 1.0
var _rng := RandomNumberGenerator.new()
var _started := false


# build: another body's joints in the metres of the man the strides were fitted to ("rest_t"), its shoes ("sole"), how far out it holds its arms ("wide")
func setup(p: RefCounted, build := {}) -> void:
	names = p.head["bones"]
	bones = names.size()
	for x in p.head["parent"]:
		parent.append(int(x))
	var rq: PackedVector4Array = p.vec4s("rest_q")
	rest_t = p.vec3s("rest_t")
	sole = build.get("sole", SOLE)
	wide = build.get("wide", 0.0)
	if build.has("rest_t"):
		var t: PackedVector3Array = build["rest_t"]
		lift = t[HIPS].y - rest_t[HIPS].y
		rest_t = t
	for i in bones:
		rest_q.append(Quaternion(rq[i].x, rq[i].y, rq[i].z, rq[i].w).normalized())
		var l := Transform3D(Basis(rest_q[i]), rest_t[i])
		rest_g.append(l if parent[i] < 0 else rest_g[parent[i]] * l)
		rest_i.append(rest_g[i].affine_inverse())
	# every clip's turns on one side of the sphere, so a mix is a plain weighted sum
	var idle: PackedVector4Array = p.vec4s("gait.idle.q")
	_near = idle.slice(0, bones)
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
	for s in 2:
		var f := rest_g[FOOT[s]].origin
		var b := rest_g[TOE[s]].origin
		_under.append([rest_i[FOOT[s]] * Vector3(f.x, -sole, f.z - 0.045), rest_i[FOOT[s]] * Vector3(b.x, -sole, b.z)])
		_long[s] = rest_g[UPLEG[s]].origin.distance_to(rest_g[LEG[s]].origin) + rest_g[LEG[s]].origin.distance_to(f)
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
	_gait = speed if not _started else _gait + (speed - _gait) * (1.0 - exp(-dt / 0.20))      # arms and trunk take a step or so to change over
	mix = []
	var rate := 0.0
	var reach := 0.0
	for part in 2:
		var set_: Array = WALKS if part == 0 else RUNS
		var share := (1.0 - rk) if part == 0 else rk
		if share <= 0.0:
			continue
		var i := 0
		while i < set_.size() - 2 and _gait > clips[set_[i + 1]]["v"]:
			i += 1
		var a: Dictionary = clips[set_[i]]
		var b: Dictionary = clips[set_[i + 1]]
		var w := clampf((_gait - float(a["v"])) / (float(b["v"]) - float(a["v"])), 0.0, 1.0)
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
	var ask := {}                              # two walks of nearly one pace swing their arms very differently: never in a frame or two
	for m: Array in mix:
		ask[m[0]] = float(m[1])
	mix = []
	var all := 0.0
	for c: String in clips:
		var k: float = ask.get(c, 0.0)
		if _started:
			k = lerpf(k, _share.get(c, 0.0), exp(-dt / 0.13))
		_share[c] = k if k > 0.002 else 0.0
		if k > 0.002:
			mix.append([c, k])
			all += k
	for m: Array in mix:
		m[1] = float(m[1]) / all
	rate *= 1.0 + 1.1 * minf(absf(tan(_grade.x)), 0.7)                            # short quick steps on a slope
	stride = clampf(speed / maxf(0.05, rate * reach), 0.0, 1.5) if reach > 0.0 else 1.0
	if speed > 0.02:
		phase = fposmod(phase + rate * dt, 1.0)
	elif float(_share.get("idle", 0.0)) > 0.99:                                   # not before the walk has gone out of him: it would jump
		phase = 0.34                          # the next step off a stand is a right one: the left foot stands here as it does at rest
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
		if m[0] == "idle" and not stand_q.is_empty():
			for b in bones:
				sum[b] += stand_q[b] * (w if stand_q[b].dot(_near[b]) >= 0.0 else -w)
			hips += (stand_r - Vector3(0, lift, 0)) * w
			contact[0] += w
			contact[1] += w
			continue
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
	hips.y += sole + lift                      # the clips stand on bare feet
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
		_level(dt)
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
		_turn(ARM[s], Quaternion(Y, twist * 0.35) * Quaternion(Z, -bank * 0.35 + o * (_wave(d * 0.7, 9.0 + s) * 0.012 + wide * lerpf(1.0, 0.5, mv))) * Quaternion(X, -tilt * 0.5 + _wave(d * 0.6, 11.0 + s) * 0.012))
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


# how much a foot has to reach the ground: it bears him, or is about to
func _due(s: int) -> float:
	return maxf(clampf(contact[s] * 1.4, 0.0, 1.0), (1.0 - ss(0.02, 0.24, fposmod((0.04 if s == 0 else 0.54) - phase, 1.0))) * ss(0.3, 1.0, speed))


# A foot that comes down lies flat from side to side, its toes too. The captures stand on its outer edge, by 3 to 10 degrees (the bake lays
# a sole flat from heel to toe only), and a bank in a turn would tip it as far again. In the air it has the lean it was captured with.
func _level(dt: float) -> void:
	for s in 2:
		_flat[s] = maxf(_due(s), float(_flat[s]) * exp(-dt / 0.08) if _started else 0.0)
		for b: int in [FOOT[s], TOE[s]]:
			var r := g[b].basis.get_rotation_quaternion()
			var t := Basis(r) * rest_i[b].basis                  # its turn from flat: x to its left, z the way it points
			_aim_bone(b, Quaternion(t.z.normalized(), clampf(atan2(-t.x.y, t.y.y), -0.6, 0.6) * float(_flat[s])) * r)


# Planted feet stay where they came down, soles lie along the ground, and the hips sink so both can reach. What stays put is the
# end of the sole that bears him: the heel when it lands, then the ball, which he rolls over; a leg that is left behind and runs
# out of length lifts its heel, as legs do, before it pulls the hips down.
func _feet(dt: float, node: Transform3D) -> void:
	var inv := node.affine_inverse()
	var node_yaw := atan2(node.basis.z.x, node.basis.z.z)
	var standing := speed < 0.30
	var low := 0.0
	var at := [Vector3.ZERO, Vector3.ZERO]                       # where the ball's sole goes
	var up_to := [Vector3.ZERO, Vector3.ZERO]                    # from there to the ankle
	var lay := [Quaternion.IDENTITY, Quaternion.IDENTITY]
	var side := [Vector3.RIGHT, Vector3.RIGHT]                   # the axis its heel lifts about: the foot's own, left of the way it points
	var rise := [0.0, 0.0]
	var due := [0.0, 0.0]                                        # how much each foot has to reach the ground: it bears him, or is about to
	for s in 2:
		var a := g[FOOT[s]].origin
		var sh := Vector3(0, 0, (g[TOE[s]].origin.z - hips.z) * (stride - 1.0) * ss(0.02, 0.85, speed))      # a shorter or longer step about his middle
		if _spent[s]:
			if standing or contact[s] < 0.5:
				_spent[s] = false
			else:
				contact[s] = 0.0
		var hs: Vector3 = g[FOOT[s]] * (_under[s][0] as Vector3) + sh
		var bs: Vector3 = g[FOOT[s]] * (_under[s][1] as Vector3) + sh
		a += sh
		var on_heel: bool = hs.y < bs.y - (0.004 if _on_heel[s] else 0.012)
		var pin: Vector3 = hs if on_heel else bs
		var up := 0.0
		if _step[s] >= 0.0:
			_step[s] += dt / 0.40
			if _step[s] >= 1.0 or not standing:
				_step[s] = -1.0
				_let_go(s)
			else:
				var u := 1.0 - ss(0.0, 1.0, _step[s])
				_off[s] = Vector3(_from[s].x, 0.0, _from[s].z) * u
				_spin[s] = _from[s].y * u
				var sn := sin(PI * float(_step[s]))
				up = 0.045 * sn * sn * clampf(maxf(Vector2(_from[s].x, _from[s].z).length() / 0.12, absf(_from[s].y) / 0.5), 0.35, 1.0)
		if _step[s] < 0.0:
			if contact[s] > 0.55 and grip:
				if not _held[s]:
					_held[s] = true
					_lock[s] = node * (pin + _off[s])
					_lock_yaw[s] = node_yaw + _spin[s]
					_on_heel[s] = on_heel
				_spin[s] = wrapf(_lock_yaw[s] - node_yaw, -PI, PI)
				if on_heel != _on_heel[s]:                       # held by its other end from here on, where that is now
					var old: Vector3 = bs if on_heel else hs
					_lock[s] = node * (inv * (_lock[s] as Vector3) + Quaternion(Vector3.UP, _spin[s]) * (pin - old))
				var o: Vector3 = inv * _lock[s] - pin
				o.y = 0.0
				_off[s] = o
				if standing and (o.length() > 0.10 or absf(_spin[s]) > 0.55) and _held[1 - s] and _step[1 - s] < 0.0:
					_step[s] = 0.0                               # one foot at a time, picked up and set down
					_from[s] = Vector3(o.x, _spin[s], o.z)
					_held[s] = false
				elif o.length() > 0.34 or absf(_spin[s]) > 0.9:      # dragged too far
					_held[s] = false
				_let_go(s)
			else:
				_held[s] = false
			if not _held[s] and _step[s] < 0.0:
				var k: Vector3 = (_back[s] as Spring3).to(Vector3.ZERO, 2.6, 1.0, dt)
				_off[s] = Vector3(k.x, 0.0, k.z)
				_spin[s] = k.y
		_on_heel[s] = on_heel
		_down[s] = contact[s] if not _started else move_toward(_down[s], contact[s], dt / 0.07)
		var firm := clampf(_down[s], 0.0, 1.0)
		var p: Vector3 = pin + _off[s]
		var n: Vector3 = slope.call(p.x, p.z)
		_tilt[s] = ((_tilt[s] as Vector3).lerp(n, 1.0 - exp(-dt / 0.05)) if dt > 0.0 else n).normalized()
		var ang := Vector3.UP.angle_to(_tilt[s])
		lay[s] = Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, _tilt[s]), lerpf(0.35, 1.0, firm) * (minf(ang, 0.62) / ang if ang > 1e-4 else 0.0)) * Quaternion(Vector3.UP, _spin[s])
		p.y = ground.call(p.x, p.z)
		# in the air, a kerb or a stair ahead lifts it before it gets there, and no edge moves it all at once
		if dt > 0.0 and not _held[s]:
			var ax := _vel.x * 0.12
			var az := _vel.z * 0.12
			var edge: float = float(ground.call(p.x + ax, p.z + az)) - p.y + (n.x * ax + n.z * az) / maxf(n.y, 0.3)
			if edge > 0.03:
				p.y += minf(edge, 0.35)
		var under := node * p
		if dt > 0.0 and _started and not _held[s]:
			var went: Vector3 = under - (_over[s] as Vector3)
			var wn := node.basis * n
			var jump := went.y + (wn.x * went.x + wn.z * went.z) / maxf(wn.y, 0.3)
			if absf(jump) > 0.02:
				_ledge[s] = clampf(float(_ledge[s]) - jump, -0.5, 0.5)
		_over[s] = under
		_ledge[s] = float(_ledge[s]) * exp(-dt / (0.025 if _held[s] else 0.055))
		p.y += float(_ledge[s])
		# a capture may hold its standing foot a little over the ground, or press the toes into it: he does neither
		p += (Vector3.UP * 0.35 + (_tilt[s] as Vector3) * 0.65) * (maxf(pin.y, -0.004) - maxf(pin.y, 0.0) * firm + up)
		at[s] = p + lay[s] * (bs - pin)
		up_to[s] = lay[s] * (a - bs)
		var ax_: Vector3 = lay[s] * (g[FOOT[s]].basis * (rest_i[FOOT[s]].basis * Vector3.RIGHT))
		side[s] = (ax_ - Vector3.UP * ax_.y).normalized()
		p = at[s]
		var h: Vector3 = p + lay[s] * (hs - bs)                  # a stone under the heel lifts it
		rise[s] = clampf((float(ground.call(h.x, h.z)) + clampf(hs.y, 0.0, 0.02) - h.y) / 0.17, 0.0, 0.35)
		due[s] = _due(s)
		low = minf(low, (p.y + up_to[s].y - a.y) * float(due[s]))
	var drop := low if not _started else _drop.to(low, 4.5, 0.95, dt)
	if not _started:
		_drop.x = low
	var more := 0.0
	for s in 2:
		var hp := g[UPLEG[s]].origin + Vector3(0, drop, 0)
		var full: float = _long[s] * (0.996 if standing else 0.991)
		var most: float = maxf(rise[s], 0.75 * ss(0.02, 0.25, hips.z - at[s].z) * ss(0.2, 0.9, speed))
		var t: Vector3 = at[s] + Quaternion(side[s], _heel_for(side[s], hp, at[s], up_to[s], rise[s], most, full)) * (up_to[s] as Vector3)
		var flat := Vector2(hp.x - t.x, hp.z - t.z).length()
		if hp.distance_to(t) > full and flat < full:
			more = maxf(more, ((hp.y - t.y) - sqrt(full * full - flat * flat)) * float(due[s]))
	hips.y += drop - (_sink.to(minf(more, 0.12), 5.0, 1.0, dt) if _started else more)
	_chain()
	for s in 2:
		var foot := g[FOOT[s]].basis.get_rotation_quaternion()
		var toe := g[TOE[s]].basis.get_rotation_quaternion()
		var th := _heel_for(side[s], g[UPLEG[s]].origin, at[s], up_to[s], rise[s], 0.95 if contact[s] > 0.3 and hips.z > at[s].z else float(rise[s]), _long[s] * 0.998)
		var held_up: float = _raised[s]                               # once up it comes down over a few frames, planted or not
		th = maxf(th, held_up - minf(held_up * (1.0 - exp(-dt / 0.05)), 7.5 * dt))
		if _started and not standing and th > held_up + 9.0 * dt:         # nor does it fly up in the frame its foot is let go
			th = held_up + 9.0 * dt
			_spent[s] = _spent[s] or _held[s]
		_raised[s] = th
		_reach(s, at[s] + Quaternion(side[s], th) * (up_to[s] as Vector3), clampf(float(_down[s]), 0.0, 1.0))
		_aim_bone(FOOT[s], Quaternion(side[s], th) * lay[s] * foot)
		_aim_bone(TOE[s], lay[s] * toe)


# put down somewhere else: nothing of where he stood before holds him
func settle() -> void:
	_started = false
	_vel = Vector3.ZERO
	accel = Vector3.ZERO
	_held = [false, false]
	_step = [-1.0, -1.0]
	_off = [Vector3.ZERO, Vector3.ZERO]
	_spin = [0.0, 0.0]
	_raised = [0.0, 0.0]
	_spent = [false, false]
	_ledge = [0.0, 0.0]
	for s in 2:
		_let_go(s)
	_sink = Spring.new()
	_drop = Spring.new()


# the world was moved by d under him, or he in it: what he stands on goes along
func shift(d: Vector3) -> void:
	for s in 2:
		_lock[s] += d
		_over[s] += d


func _let_go(s: int) -> void:                  # from here the foot comes back to where the pose has it
	(_back[s] as Spring3).x = Vector3(_off[s].x, _spin[s], _off[s].z)
	(_back[s] as Spring3).v = Vector3.ZERO


# how far (radians) the heel lifts for the ankle to come within `full` of the hip: at least a, at most b
func _heel_for(axis: Vector3, hp: Vector3, at: Vector3, up_to: Vector3, a: float, b: float, full: float) -> float:
	if b <= a or hp.distance_to(at + Quaternion(axis, a) * up_to) <= full:
		return a
	if hp.distance_to(at + Quaternion(axis, b) * up_to) > full:
		return b
	for i in 9:
		var m := (a + b) * 0.5
		if hp.distance_to(at + Quaternion(axis, m) * up_to) > full:
			a = m
		else:
			b = m
	return b


func _aim_bone(b: int, whole: Quaternion) -> void:                  # turn a bone to stand so in his frame
	q[b] = (g[parent[b]].basis.get_rotation_quaternion().inverse() * whole).normalized()
	g[b] = g[parent[b]] * Transform3D(Basis(q[b]), rest_t[b])


func _reach(s: int, t: Vector3, firm := 1.0) -> void:
	var u: int = UPLEG[s]
	var k: int = LEG[s]
	var f: int = FOOT[s]
	var a := g[u].origin
	var b := g[k].origin
	var c := g[f].origin
	var l1 := a.distance_to(b)
	var l2 := b.distance_to(c)
	var d := a.distance_to(t)
	var most := l1 + l2
	var ease_in := most - 0.024                                  # a swinging leg nears its full length softly: a knee straightens ever faster to the end
	if d > ease_in:
		d = lerpf(most - 0.024 * exp((ease_in - d) / 0.024), d, firm)
	d = clampf(d, absf(l1 - l2) + 0.02, most * 0.9985)
	var ax := (b - a).cross(c - b)
	if ax.length() < 1e-4:
		ax = Vector3.RIGHT
	ax = ax.normalized()
	var now := (a - b).angle_to(c - b)
	var then := acos(clampf((l1 * l1 + l2 * l2 - d * d) / (2.0 * l1 * l2), -1.0, 1.0))
	_turn(k, Quaternion(ax, now - then))
	_chain_leg(u)
	var c2 := g[f].origin
	_turn(u, arc((c2 - a).normalized(), (t - a).normalized()))
	_chain_leg(u)


# the shortest turn from one direction to another, both of length 1. The engine's own, Quaternion(from, to), is no turn at all under a 25th of
# a degree: 0.6 mm at the end of a leg, which a standing foot showed as jumps of 40 mm a second
static func arc(from: Vector3, to: Vector3) -> Quaternion:
	var c := from.cross(to)
	var w := 1.0 + from.dot(to)
	return Quaternion(c.x, c.y, c.z, w).normalized() if w > 1e-4 else Quaternion(from, to)


# under his heel and under the ball of his foot, as posed: the two ends of a sole that can bear him
func soles(s: int) -> Array[Vector3]:
	return [g[FOOT[s]] * _under[s][0], g[FOOT[s]] * _under[s][1]]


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
