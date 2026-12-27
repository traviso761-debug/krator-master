extends RefCounted
## One who lies gets up (KCharFigure.gets_up). A get-up clip begins as its actor lay, and nobody here lies like that: thrown
## anyhow, on the face, along a slope, on another body. What is between how it lies and the pose the clip has as it begins is
## taken once, joint by joint, and goes in the next UP_S seconds. (The player's own way from one clip to the next leads
## through the rest pose: one who lay on the face went feet first half a metre into the ground. And taken afresh in every
## step, a turn of near half a circle went now round one way, now round the other.) On the way:
##
##   the feet     go straight from where they lay to where the clip has them, the knees round the line from hip to foot
##   the hands    go with their joints, and are lifted where that leads through the ground (one that lay in it, on a hilt,
##                comes out of it on the way: lifted at once it jumped by 11 cm)
##   the elbows   round the line from shoulder to hand, however suddenly the pose has them on its other side
##
## Until the clip begins it is `held` as it lay, wherever its host stands its node.

const CHEST_DOWN := {"ual_get_up": 0.5}  # a get-up begins on the back; one who lies on the face joins it from here on
const LEFT_FREE := {"ual_get_up": 0.9, "get_up": 1.6}  # ... leaning on the left hand, which is free for a weapon's haft from here on (KCharFigure._left_free)
const UP_S := 0.45                       # seconds it takes
const HAND_OVER := 0.04                  # metres a wrist stays over the ground
const FLIP := 0.35                       # radians an elbow goes round in a step at most
const LEGS := [["LeftUpLeg", "LeftLeg", "LeftFoot"], ["RightUpLeg", "RightLeg", "RightFoot"]]
const ARMS := [["LeftArm", "LeftForeArm", "LeftHand"], ["RightArm", "RightForeArm", "RightHand"]]

var left := 1.0                          # how much of the way from there is left, evenly
var held := true                         # its clip has not begun
var face_down := false

var _at := PackedVector3Array()          # each joint as it lay: where it is on its parent,
var _turned: Array[Quaternion] = []      # its turn,
var _on := {}                            # and, of the hips and the limbs, where it is in the world; once put, on the skeleton
var _put := false

var _clip := ""                          # the clip it is taken to, and what is between:
var _ways := PackedVector3Array()        # ... joint by joint,
var _turns: Array[Quaternion] = []
var _feet := []                          # ... of each foot [its way, its turn],
var _knees := []                         # ... each knee as it lay (_bend) and the angle it is at round its leg's line,
var _elbows := []                        # ... each elbow as it was in the last step (_bend), how far it is off the pose's, and where it was from its shoulder,
var _under := PackedFloat32Array()       # ... and how much higher than it lay each hand should have been


func _init(fig: KCharFigure) -> void:
	var sk := fig.skeleton
	for b in sk.get_bone_count():
		_at.append(sk.get_bone_pose_position(b))
		_turned.append(sk.get_bone_pose_rotation(b))
	var world := _world(sk)
	_on[fig._hips] = world * fig._gp(fig._hips)
	for limb: Array in LEGS + ARMS:
		for n: String in limb:
			_on[sk.find_bone(n)] = world * fig._gp(sk.find_bone(n))
	var chest := sk.find_bone("Spine2")
	face_down = (world.basis * (fig._gp(chest).basis * sk.get_bone_global_rest(chest).basis.inverse() * Vector3.BACK)).y < 0.0


static func _world(sk: Skeleton3D) -> Transform3D:
	return sk.global_transform if sk.is_inside_tree() else sk.transform


## in the pose it lay in, where it lay: on a skeleton that leans no more, under its node wherever that stands by now
func hold(fig: KCharFigure) -> void:
	var sk := fig.skeleton
	if not _put:
		_put = true
		fig.KCharLie.upright(fig)
		var to := _world(sk).affine_inverse()
		for b: int in _on:
			_on[b] = to * (_on[b] as Transform3D)
		_turned[fig._hips] = (_on[fig._hips] as Transform3D).basis.get_rotation_quaternion()
		_at[fig._hips] = (_on[fig._hips] as Transform3D).origin
	for b in _at.size():
		sk.set_bone_pose_rotation(b, _turned[b])
		sk.set_bone_pose_position(b, _at[b])


## its clip begins. (Held at once: drawn before the next step, it would stand for a frame)
func begin(fig: KCharFigure) -> void:
	held = false
	if not _put:
		hold(fig)


## the seconds into this clip at which it joins it
func joins(clip: String) -> float:
	return CHEST_DOWN.get(clip, 0.0) if face_down else 0.0


## a step on, over the pose its clip has now. false: it is there
func step(fig: KCharFigure, dt: float) -> bool:
	var sk := fig.skeleton
	var had := left
	left -= maxf(dt, 0.0) / UP_S
	# (a player its host has stopped writes no pose to add this to: as that one stands it is left)
	if left <= 0.0 or _at.size() != sk.get_bone_count() or not fig._in_clip():
		return false
	if _clip != fig._clip:
		_from_there(fig)
	var k := smoothstep(0.0, 1.0, left)
	var was_feet := []
	var was_knees := []
	for leg: Array in LEGS:
		was_feet.append(fig._gp(sk.find_bone(leg[2])))
		was_knees.append(_bend(fig._gp(sk.find_bone(leg[0])).origin, fig._gp(sk.find_bone(leg[1])).origin, fig._gp(sk.find_bone(leg[2])).origin))
	for b in _at.size():
		sk.set_bone_pose_rotation(b, (sk.get_bone_pose_rotation(b) * Quaternion.IDENTITY.slerp(_turns[b], k)).normalized())
		var way := _ways[b] * k
		if not way.is_zero_approx():
			var p := sk.get_bone_pose_position(b)
			sk.set_bone_pose_position(b, p + way)
			if b != fig._hips:               # (thrown on its feet, it has its posture's shifts still)
				fig._shifted.append([b, p, sk.get_bone_pose_position(b)])
	for i in LEGS.size():
		_leg(fig, i, k, was_feet[i], was_knees[i])
	lift(fig)
	for i in ARMS.size():
		_elbow(fig, i, left / had)
	return true


## what is between how it lay and the pose its clip has now
func _from_there(fig: KCharFigure) -> void:
	var sk := fig.skeleton
	_clip = fig._clip
	_turns.clear()
	_ways.clear()
	for b in _at.size():
		_turns.append((sk.get_bone_pose_rotation(b).inverse() * _turned[b]).normalized())
		_ways.append(_at[b] - sk.get_bone_pose_position(b))
	_feet.clear()
	_knees.clear()
	_elbows.clear()
	_under.clear()
	for leg: Array in LEGS:
		var g := fig._gp(sk.find_bone(leg[2]))
		var lay: Transform3D = _on[sk.find_bone(leg[2])]
		_feet.append([lay.origin - g.origin, (lay.basis.get_rotation_quaternion() * g.basis.get_rotation_quaternion().inverse()).normalized()])
		_knees.append(_bend_of(sk, leg) + [NAN])
	for arm: Array in ARMS:
		_elbows.append(_bend_of(sk, arm) + [0.0, (_on[sk.find_bone(arm[1])] as Transform3D).origin - (_on[sk.find_bone(arm[0])] as Transform3D).origin])
		_under.append(maxf(_in_ground(fig, (_on[sk.find_bone(arm[2])] as Transform3D).origin), 0.0))


func _bend_of(sk: Skeleton3D, limb: Array) -> Array:
	return _bend((_on[sk.find_bone(limb[0])] as Transform3D).origin, (_on[sk.find_bone(limb[1])] as Transform3D).origin, (_on[sk.find_bone(limb[2])] as Transform3D).origin)


## the line from a limb's root to its end, and how far, and which way, its middle joint is off it
static func _bend(root: Vector3, mid: Vector3, end: Vector3) -> Array:
	var ax := (end - root).normalized()
	return [ax, (mid - root) - ax * ax.dot(mid - root)]


## `g`, `knee`: the foot and the knee as the clip has them
func _leg(fig: KCharFigure, i: int, k: float, g: Transform3D, knee: Array) -> void:
	var sk := fig.skeleton
	var top := sk.find_bone(LEGS[i][0])
	var to: Vector3 = g.origin + (_feet[i][0] as Vector3) * k
	var ax := (to - fig._gp(top).origin).normalized()
	# (from the side it was on to the clip's, over the top where that is the other side: drawn straight from the one to the
	# other it went through the line, and over in one step. The straighter leg has less to say)
	var lay: Array = _knees[i]
	var by := Quaternion(knee[0], ax) * (knee[1] as Vector3)
	var was := Quaternion(lay[0], ax) * (lay[1] as Vector3)
	var way := by.signed_angle_to(was, ax)
	if is_nan(lay[2]) or by.length() < 0.02:
		if absf(way) > 2.0 and by.rotated(ax, 0.5 * way).y < 0.0:
			way -= signf(way) * TAU
	else:
		way += TAU * roundf((float(lay[2]) - way) / TAU)
	lay[2] = way
	way *= k * was.length() / maxf(k * was.length() + (1.0 - k) * by.length(), 1e-6)
	fig._reach_arm(top, sk.find_bone(LEGS[i][1]), sk.find_bone(LEGS[i][2]), to,
		Quaternion.IDENTITY.slerp(_feet[i][1], k) * g.basis.get_rotation_quaternion(), by.rotated(ax, way), 1.0)


## the hands over the ground
func lift(fig: KCharFigure) -> void:
	if held:
		return
	var sk := fig.skeleton
	var k := smoothstep(0.0, 1.0, left)
	for i in ARMS.size():
		var hand := sk.find_bone(ARMS[i][2])
		var g := fig._gp(hand)
		var up := _in_ground(fig, g.origin) - _under[i] * k
		if up > 0.0:
			fig._reach_arm(sk.find_bone(ARMS[i][0]), sk.find_bone(ARMS[i][1]), hand, g.origin + Vector3(0.0, up, 0.0), g.basis.get_rotation_quaternion())


func _elbow(fig: KCharFigure, i: int, stays: float) -> void:
	var sk := fig.skeleton
	var top := sk.find_bone(ARMS[i][0])
	var hand := sk.find_bone(ARMS[i][2])
	var g := fig._gp(hand)
	# (an arm folded, or its hand lifted to where the elbow is, bends to one side now and to the other in the next step:
	# such a turn is taken over what is left of the way)
	var root := fig._gp(top).origin
	var at := fig._gp(sk.find_bone(ARMS[i][1])).origin - root
	var now := _bend(root, root + at, g.origin)
	var ax: Vector3 = now[0]
	var by: Vector3 = now[1]
	if by.length_squared() < 1e-8:
		return
	var elbow: Array = _elbows[i]
	var off: float = elbow[2]
	var turn := by.signed_angle_to(Quaternion(elbow[0], ax) * (elbow[1] as Vector3), ax)
	if absf(turn) > FLIP:
		turn = wrapf(off + turn, -PI, PI)
		# (a hand that passes by its shoulder swings the line round, by 60 degrees in a step, and the elbow stays: taken for such a turn, that
		# threw it by up to 44 cm. So only where the elbow moves less for it)
		if at.rotated(ax, turn).distance_to(elbow[3]) < at.rotated(ax, off).distance_to(elbow[3]):
			off = turn
			if absf(off) > 2.0 and by.rotated(ax, 0.5 * off).y < 0.0:
				off -= signf(off) * TAU
	off *= stays
	_elbows[i] = [ax, by, off, at.rotated(ax, off)]
	if absf(off) > 1e-3:
		fig._turn(top, Quaternion(ax, off))
		sk.set_bone_pose_rotation(hand, (fig._gp(sk.get_bone_parent(hand)).basis.get_rotation_quaternion().inverse() * g.basis.get_rotation_quaternion()).normalized())


## how much higher a wrist there should be
static func _in_ground(fig: KCharFigure, p: Vector3) -> float:
	return _floor(fig, p) + HAND_OVER / fig.size - p.y


## the height of the ground there, in the skeleton's space
static func _floor(fig: KCharFigure, p: Vector3) -> float:
	if not fig.ground.is_valid() or not fig.is_inside_tree():
		return -fig.skeleton.position.y / fig.size
	var at := fig.skeleton.global_transform * p
	return p.y + (float(fig.ground.call(at)) - at.y) / fig.size
