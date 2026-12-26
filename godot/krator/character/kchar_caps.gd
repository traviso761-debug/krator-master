extends RefCounted
## What the clothes' shader (kchar_push.gdshaderinc) is told of the body that wears them, so that no knee and no seat comes through: each limb's capsule
## and the seat's, the hull round the legs, where the hips are and how the trunk goes up from them. The twin of legCaps in 50-figure.js.
##
## The full step and a crowd's near pose tell it at every step (tell), somebody farther off is told of now and then (tell_far): in a town that is
## thousands of times a second. So what stays as long as the body keeps its shape is worked out once (_init), and each joint once a time.
## Farther off it was told of nobody who stood or walked, and his seat and his thighs came through his coat right under the belt.

const HULL_REACH := 0.46        # metres from the body's axis that a leg's point may tent a loose garment out to
const FAR_HZ := 15.0            # how often a second it is told farther off,
const STILL := 0.004            # if a joint has moved by as much since (metres)

var _fig: KCharFigure
var _sk: Skeleton3D
# the joints that it goes by, each after the one it is on: the trunk's, the legs' and the arms', and then a second pair of arms'
var _joint := PackedInt32Array()
var _over := PackedInt32Array()           # the one that each is on, a place in _joint, or -1
var _at: Array[Transform3D] = []          # where each is now, in the skeleton's space
var _two_armed := 0                       # so many of them without the second pair
var _hips := 0
var _trunk := 0                           # KCharFigure.TUCK_UP
var _thighs := PackedInt32Array()         # the hip joints,
var _knees := PackedInt32Array()
var _balls := PackedInt32Array()          # the ankles, and the balls of the feet, left and right
# the limbs: thighs, shins, feet (left, right), upper arms, forearms, and the second pair's; each one's joints and its radius at either end
const LIMBS := 14
var _from := PackedInt32Array()
var _to := PackedInt32Array()
var _r0 := PackedFloat32Array()
var _r1 := PackedFloat32Array()
# the seat's two capsules, after them: each end on a joint
var _seat := PackedInt32Array()
var _seat_at := PackedVector3Array()
var _seat_r := PackedFloat32Array()
# at rest
var _sole := Vector2.ZERO                 # how far the ankle and the ball of a foot are over the middle of its capsule
var _hips_high := 0.0
var _hips_turn := Quaternion()            # undoes the hips' turn at rest
var _trunk_way := Vector3.UP              # the way from the hips to the trunk's joint,
var _legs_way := Vector3.DOWN             # and to between the hip joints
var _faces := 0.0                         # which way the feet face
var _knee_high := 0.0
# farther off
var _wait := 0.0                          # seconds until the next time (a crowd's are spread over the frames)
var _then := PackedVector3Array()         # where the joints were when it was told
# what is told
var _a := PackedVector4Array()
var _b := PackedVector4Array()
var _r := PackedFloat32Array()
var _hull := PackedVector4Array()
var _ends := PackedVector3Array()         # the legs' six capsules' ends


func _init(fig: KCharFigure) -> void:
	_fig = fig
	_sk = fig.skeleton
	_wait = fmod(float(fig.get_instance_id() % 997) * 0.6180339887, 1.0) / FAR_HZ
	_hips = _join(fig._hips)
	_trunk = _join(_sk.find_bone(KCharFigure.TUCK_UP))
	for side: String in ["Left", "Right"]:
		_thighs.append(_join(_sk.find_bone(side + "UpLeg")))
		_knees.append(_join(_sk.find_bone(side + "Leg")))
		_balls.append(_join(_sk.find_bone(side + "Foot")))
		_balls.append(_join(_sk.find_bone(side + "ToeBase")))
	var limbs := _limbs()
	for cp: Dictionary in fig._caps:
		if cp.get("pa") != null and _seat.size() < 4:
			for e: String in ["a", "b"]:
				_seat.append(_join(int(cp[e])))
				_seat_at.append((fig._binds[cp[e]] as Transform3D) * (cp["p" + e] as Vector3) if fig._binds.has(cp["a"]) and fig._binds.has(cp["b"]) else Vector3.ZERO)
			_seat_r.append(float(cp["r"]) + 0.01)
	for i in LIMBS:
		if i == 10:
			_two_armed = _joint.size()
		var a: int = limbs[i][0]
		var b: int = limbs[i][1]
		var there := a >= 0 and b >= 0
		_from.append(_join(a) if there else 0)
		_to.append(_join(b) if there else 0)
		_r0.append(float(limbs[i][2]) if there else 0.0)
		_r1.append(float(limbs[i][3]) if there else 0.0)
	_a.resize(16)
	_b.resize(16)
	_r.resize(16)
	_hull.resize(12)
	_ends.resize(12)
	var hips := _rest(_hips)
	_hips_high = float((fig.morph["t"][fig._hips] as Vector3).y) if fig.morph.has("t") else hips.origin.y
	_hips_turn = hips.basis.get_rotation_quaternion().inverse()
	_trunk_way = (_rest(_trunk).origin - hips.origin).normalized()
	_legs_way = ((_rest(_thighs[0]).origin + _rest(_thighs[1]).origin) * 0.5 - hips.origin).normalized()
	_sole = Vector2(_rest(_balls[0]).origin.y, _rest(_balls[1]).origin.y) + Vector2.ONE * KCharFigure.FOOT_SOLE
	_knee_high = _rest(_knees[0]).origin.y
	for i in _joint.size():
		_at[i] = _rest(i)
	var f := _feet_face()
	_faces = atan2(f.x, f.z)


# each limb's joints, and its radius at each
func _limbs() -> Array:
	var all := []
	var legs := [["LeftUpLeg", "LeftLeg"], ["RightUpLeg", "RightLeg"], ["LeftLeg", "LeftFoot"], ["RightLeg", "RightFoot"],
		["LeftFoot", "LeftToeBase"], ["RightFoot", "RightToeBase"], ["LeftArm", "LeftForeArm"], ["RightArm", "RightForeArm"],
		["LeftForeArm", "LeftHand"], ["RightForeArm", "RightHand"],
		["Left2Arm", "Left2ForeArm"], ["Right2Arm", "Right2ForeArm"], ["Left2ForeArm", "Left2Hand"], ["Right2ForeArm", "Right2Hand"]]
	for i in LIMBS:
		var a := _sk.find_bone(legs[i][0])
		var b := _sk.find_bone(legs[i][1])
		# a foot has no collider of its own (KCharFigure._foot_ends); the arms' capsules (6-9) are hard
		var foot: bool = i == 4 or i == 5
		var ca := _sk.find_bone(legs[i - 2][0]) if foot else a
		var cb := a if foot else b
		var r := 0.0
		var re := 0.0
		for cp: Dictionary in _fig._caps:
			if cp["a"] == ca and cp["b"] == cb:
				# the radius at each end; an arm keeps one radius
				# (its taper measured the deltoid, and the hard push crushed a tunic and its mantle together)
				var fr := _fig._foot_r(cp)
				r = float(cp["r"] if i >= 6 else fr if foot else cp["ra"]) + 0.01
				re = float(cp["r"] if i >= 6 else fr if foot else cp["rb"]) + 0.01
		all.append([a, b, r, re])
	return all


func _join(b: int) -> int:
	var i := _joint.find(b)
	if i >= 0:
		return i
	var up := _sk.get_bone_parent(b)
	var over := _join(up) if up >= 0 else -1
	_joint.append(b)
	_over.append(over)
	_at.append(Transform3D())
	return _joint.size() - 1


func _rest(i: int) -> Transform3D:
	return _sk.get_bone_global_rest(_joint[i])


# the way the feet face, level: heel to toes, both feet
func _feet_face() -> Vector3:
	var l := _at[_thighs[0]].origin
	var r := _at[_thighs[1]].origin
	var hips := Vector3(r.z - l.z, 0.0, l.x - r.x)
	hips = hips.normalized() if hips.length_squared() > 1e-8 else Vector3(0, 0, 1)
	var v := Vector3.ZERO
	for i: int in [0, 2]:
		var d := _at[_balls[i + 1]].origin - _at[_balls[i]].origin
		d.y = 0.0
		if d.dot(hips) > 0.02:
			v += d
	return v.normalized() if v.length_squared() > 1e-8 else hips


# the joints as they are now
func _look() -> void:
	for i in (_joint.size() if _fig.four_arms else _two_armed):
		var t := _sk.get_bone_pose(_joint[i])
		_at[i] = _at[_over[i]] * t if _over[i] >= 0 else t


## a step of `dt` of somebody farther off: tells it to each of `mats` if it is time, he is drawn in them, and he has moved
func tell_far(dt: float, mats: Array) -> void:
	_wait -= dt
	if _wait > 0.1 / FAR_HZ:
		return
	_wait = 1.0 / FAR_HZ
	if not (is_instance_valid(_fig._pushed) and _fig._pushed.visible):
		return
	_look()
	if _then.size() == _joint.size():
		var moved := false
		for i in _two_armed:
			if _at[i].origin.distance_to(_then[i]) > STILL:
				moved = true
				break
		if not moved:
			return
	_tell(mats)
	_then.resize(_joint.size())
	for i in _joint.size():
		_then[i] = _at[i].origin


## tells it to each of `mats`, as the joints are now
func tell(mats: Array) -> void:
	_look()
	_tell(mats)
	_then.clear()


func _tell(mats: Array) -> void:
	var four: bool = _fig.four_arms
	var beast: bool = not _fig._dg.is_empty()        # (a beast's legs have joints of their own)
	# the legs, and how much the most any joint of them has left hanging (kcM: how much of PAD_OVER is on)
	var stride := 0.0
	for i in 6:
		var a := _at[_from[i]].origin
		var b := _at[_to[i]].origin
		var ra := _r0[i]
		var rb := _r1[i]
		var ds: Dictionary = _fig._digi_seg(i) if beast else {}
		if not ds.is_empty():
			a = ds["a"]
			b = ds["b"]
			ra = float(ds["ra"]) + 0.01
			rb = float(ds["rb"]) + 0.01
		elif i >= 4 and ra > 0.0:
			# (a foot's capsule, KCharFigure._foot_ends: from the top of the foot down to the sole, and out to the toes)
			var f := (b - a).normalized()
			var n := (a - _at[_knees[i - 4]].origin).normalized()
			n = (n - f * n.dot(f)).normalized()
			var r := ra - 0.01
			a += n * (_sole.x - r) - f * 0.022
			b += n * (_sole.y - r) + f * KCharFigure.FOOT_TOE
		_a[i] = Vector4(a.x, a.y, a.z, ra)
		_b[i] = Vector4(b.x, b.y, b.z, 0.0)
		_r[i] = rb
		_ends[2 * i] = a
		_ends[2 * i + 1] = b
		if i < 4 and ra > 0.0:
			stride = maxf(stride, 1.0 - absf(b.y - a.y) / maxf(a.distance_to(b), 1e-5))
	for i in range(6, LIMBS):
		if _r0[i] <= 0.0 or (i >= 10 and not four):      # (no such joints, or a two-armed giant's lower pair)
			_a[i] = Vector4()
			_b[i] = Vector4()
			_r[i] = 0.0
			continue
		var a := _at[_from[i]].origin
		var b := _at[_to[i]].origin
		_a[i] = Vector4(a.x, a.y, a.z, _r0[i])
		_b[i] = Vector4(b.x, b.y, b.z, 1.0)
		_r[i] = _r1[i]
	# the seat: soft, like the legs'
	for q in _seat_r.size():
		var a := _at[_seat[2 * q]] * _seat_at[2 * q]
		var b := _at[_seat[2 * q + 1]] * _seat_at[2 * q + 1]
		_a[LIMBS + q] = Vector4(a.x, a.y, a.z, _seat_r[q])
		_b[LIMBS + q] = Vector4(b.x, b.y, b.z, 0.0)
		_r[LIMBS + q] = _seat_r[q]
	var hip := _at[_hips].origin
	# the trunk's up for the tuck (kcU): the way from the hips to TUCK_UP turned from its rest way, applied to +y; in a
	# forward bend the band at the small of the back came out through a T-shirt
	var up := Vector3.UP
	var way := (_at[_trunk].origin - hip).normalized()
	if _trunk_way.dot(way) < 0.99999:
		up = Quaternion(_trunk_way, way) * Vector3.UP
	var turn := _at[_hips].basis.get_rotation_quaternion() * _hips_turn
	var high := (hip.y + _sk.position.y / _fig.size) / maxf(_hips_high, 0.3)
	var upright := smoothstep(0.45, 0.65, (turn * Vector3.UP).y) * smoothstep(0.76, 0.88, high)
	# the hull's points, six a leg: mid-thigh, knee, mid-shin, ankle, heel, toes.
	# A point of a leg raised to the hips' height or over them (a high kick) tents nothing: the hull sets how far out
	# the cloth below the hips must reach at the point's bearing, so a foot at head height 1.3 m ahead held a whole
	# robe out level as a table under the leg. The point is drawn in to the body's axis as it nears the hips'
	# height, and left out above it; a stride's knee, a third of the way down and lower, is as it was.
	# THE HULL'S REACH (the owner, 2026-11-30: "the running clip has a problem with long robes stretching in back").
	# The hull pushes the cloth below the hips out as far as each leg point lies from the body's axis, and a run's
	# trailing foot is 0.8 m behind it: an ankle-length robe was drawn out to the heel as a tongue a metre long,
	# its weave stretched. Cloth has no such reach. A point further out than HULL_REACH tents the robe only that
	# far, and the foot beyond it comes out from under the hem. A walk's stride (0.35 m) is inside it
	var low := hip.y - 0.32 * _hips_high
	var top := hip.y - 0.08 * _hips_high
	var reach := HULL_REACH / _fig.size
	for q in 12:
		var limb := (q % 6) / 2 * 2 + q / 6
		var t := 0.5 if q % 6 < 4 and q % 2 == 0 else float(q % 2)
		var p := _ends[2 * limb].lerp(_ends[2 * limb + 1], t)
		var keep := 1.0 - smoothstep(low, top, p.y)
		var out := Vector2(p.x - hip.x, p.z - hip.z)
		var far := out.length()
		out *= keep * (reach / far if far > reach else 1.0)
		var r := _a[limb].w
		_hull[q] = Vector4(hip.x + out.x, p.y, hip.z + out.y, lerpf(r, _r[limb], t) * upright if r > 0.0 and keep > 0.03 else 0.0)
	# what hangs a piece with no chains straight below the pelvis (kcTl): the hips' whole turn from their rest undone, then
	# turned the way the feet face (from a vector it read posture as a tilt, or missed a wide stance's roll)
	var faces := _feet_face()
	var tilt := Quaternion(Vector3.UP, atan2(faces.x, faces.z) - _faces) * turn.inverse()
	var by := tilt.get_angle()
	if by > KCharFigure.TILT_MAX:   # a run's lean undone in full folded the cloth over itself across the band it turns in
		tilt = Quaternion.IDENTITY.slerp(tilt, KCharFigure.TILT_MAX / by)
	# in a stride it eases to the turn from the way down between the hip joints now to its rest's (how far the thighs are
	# apart fore and aft, the way the feet face: a stride; not kcM, nor one thigh's lean)
	var down := ((_at[_thighs[0]].origin + _at[_thighs[1]].origin) * 0.5 - hip).normalized()
	var apart := ((_ends[1] - _ends[0]).normalized() - (_ends[3] - _ends[2]).normalized()).dot(faces)
	tilt = tilt.slerp(Quaternion(down, _legs_way) if _legs_way.dot(down) < 0.99999 else Quaternion.IDENTITY, smoothstep(0.2, 0.5, absf(apart)))
	if upright < 1.0:
		tilt = tilt.slerp(Quaternion.IDENTITY, 1.0 - upright)
	var hangs := Basis(tilt)
	var strides := smoothstep(0.02, 0.1, stride) * upright
	var hem: float = _fig._hem_low
	# (a material keeps the very array that it is given: these are filled again)
	var from := _a.duplicate()
	var to := _b.duplicate()
	var wide := _r.duplicate()
	var hull := _hull.duplicate()
	for pm: ShaderMaterial in mats:
		pm.set_shader_parameter(&"kcA", from)
		pm.set_shader_parameter(&"kcB", to)
		pm.set_shader_parameter(&"kcR", wide)
		pm.set_shader_parameter(&"kcH", hip)
		pm.set_shader_parameter(&"kcU", up)
		pm.set_shader_parameter(&"kcM", strides)
		pm.set_shader_parameter(&"kcK", _knee_high)
		pm.set_shader_parameter(&"kcE", hull)
		pm.set_shader_parameter(&"kcHm", hem)
		pm.set_shader_parameter(&"kcTl", hangs)
