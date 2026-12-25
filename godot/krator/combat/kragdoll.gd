class_name KRagdoll
extends RefCounted
## A body thrown loose (a blast, a heavy blow that knocks it down, a fall from a lift): the figure's skeleton handed to a
## small Verlet ragdoll for as long as it tumbles, then given back where it came to rest. Fifteen points at the joints
## that matter (the hips, the chest, the head, the shoulders, elbows, hands, hips' sockets, knees and feet), held by
## sticks of their pose's lengths, a rigid box for the torso, limits that stop a knee or an elbow folding through itself,
## the ground under them (with friction), gravity and a little air. The bones follow the points: the hips and the chest
## by a frame of two axes each, a limb by the turn from its starting direction to its present one. It needs no physics
## server, so it runs the same headless and in a test.
##
##   var rd := KRagdoll.new(); rd.start(fig, push, ground_y)     push: m/s at the chest (the feet get less)
##   rd.step(dt) every frame until rd.settled; rd.rest_xz(), rd.face_up()
##   rd.stop()                                                   the clips have the skeleton again

const POINTS := ["Hips", "Spine2", "HeadTop", "LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand",
	"LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot"]
## (a, b) bone sticks: the chain
const CHAIN := [["Hips", "Spine2"], ["Spine2", "HeadTop"], ["Spine2", "LeftArm"], ["LeftArm", "LeftForeArm"], ["LeftForeArm", "LeftHand"],
	["Spine2", "RightArm"], ["RightArm", "RightForeArm"], ["RightForeArm", "RightHand"], ["Hips", "LeftUpLeg"], ["LeftUpLeg", "LeftLeg"],
	["LeftLeg", "LeftFoot"], ["Hips", "RightUpLeg"], ["RightUpLeg", "RightLeg"], ["RightLeg", "RightFoot"]]
## the torso as a rigid box (every pair of these held at its length), and the head on the shoulders
const RIGID := ["Hips", "Spine2", "LeftArm", "RightArm", "LeftUpLeg", "RightUpLeg"]
const HEAD_BRACE := [["HeadTop", "LeftArm"], ["HeadTop", "RightArm"], ["HeadTop", "Hips"]]
## (a, c, min share): a joint's two ends kept at least this share of their straight distance apart (no fold through)
const LIMITS := [["LeftArm", "LeftHand", 0.35], ["RightArm", "RightHand", 0.35], ["LeftUpLeg", "LeftFoot", 0.5], ["RightUpLeg", "RightFoot", 0.5],
	["Hips", "HeadTop", 0.75]]
const RADIUS := {"HeadTop": 0.11, "Hips": 0.12, "Spine2": 0.13}
const GRAVITY := 9.8
const ITER := 10

var fig: KCharFigure = null
var skel: Skeleton3D = null
var ground: Callable = Callable()
var ground3: Callable = Callable()   # (x, z, y) -> the surface under a point at its height (a ruin's floors), before `ground`
var bounds: Callable = Callable()    # (p: Vector3) -> Vector3: where a point stops that has come to p (a wall round the fight); unset, it goes on
var pos: Dictionary = {}           # point -> Vector3 (world)
var prev: Dictionary = {}
var sticks: Array = []             # [a, b, rest, kind (0 equal, 1 at least)]
var t := 0.0
var settled := false
var _still := 0.0
var _b0: Dictionary = {}           # bone -> its global basis (world) at the start
var _v0: Dictionary = {}           # limb bone -> its starting direction (world)
var _f0: Dictionary = {}           # "hips" / "chest" -> the starting frame's inverse x the bone's basis
var _ids: Dictionary = {}          # bone name -> index


static func _bone_world(sk: Skeleton3D, i: int) -> Transform3D:
	return sk.global_transform * sk.get_bone_global_pose(i)


## the figure's bones this needs, or false when its skeleton lacks one (a beast's)
func start(p_fig: KCharFigure, push: Vector3, p_ground: Callable = Callable()) -> bool:
	fig = p_fig
	skel = fig.skeleton if fig != null else null
	if skel == null:
		return false
	ground = p_ground
	for b: String in ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftArm", "LeftForeArm", "LeftHand", "RightArm", "RightForeArm", "RightHand",
			"LeftUpLeg", "LeftLeg", "LeftFoot", "RightUpLeg", "RightLeg", "RightFoot"]:
		var i := skel.find_bone(b)
		if i < 0:
			return false
		_ids[b] = i
	skel.force_update_all_bone_transforms()
	for b: String in _ids:
		_b0[b] = _bone_world(skel, int(_ids[b])).basis.orthonormalized()
	for p: String in POINTS:
		var at: Vector3
		if p == "HeadTop":
			var h := _bone_world(skel, int(_ids["Head"])).origin
			var n := _bone_world(skel, int(_ids["Neck"])).origin
			at = h + (h - n).normalized() * 0.2
		else:
			at = _bone_world(skel, int(_ids[p])).origin
		pos[p] = at
	# the throw: the chest and head take all of it, the hips most, the feet least (it topples away from the blow), and a
	# little up
	var up := Vector3(0.0, maxf(1.2, push.length() * 0.35), 0.0)
	for p: String in POINTS:
		var share := 1.0 if p in ["Spine2", "HeadTop", "LeftArm", "RightArm"] else (0.4 if p.ends_with("Foot") or p.ends_with("Leg") and not p.ends_with("UpLeg") else 0.75)
		var v := push * share + up * (0.6 + 0.4 * share)
		prev[p] = (pos[p] as Vector3) - v * (1.0 / 60.0)
	# the sticks: the chain, the rigid torso, the head's braces, the joint limits
	for c: Array in CHAIN:
		sticks.append([c[0], c[1], (pos[c[0]] as Vector3).distance_to(pos[c[1]]), 0])
	for i in RIGID.size():
		for j in range(i + 1, RIGID.size()):
			if not _has_stick(RIGID[i], RIGID[j]):
				sticks.append([RIGID[i], RIGID[j], (pos[RIGID[i]] as Vector3).distance_to(pos[RIGID[j]]), 0])
	for c: Array in HEAD_BRACE:
		sticks.append([c[0], c[1], (pos[c[0]] as Vector3).distance_to(pos[c[1]]), 0])
	for c: Array in LIMITS:
		# (the straight distance: the sum of the chain's two sticks)
		var full := _chain_len(String(c[0]), String(c[1]))
		sticks.append([c[0], c[1], full * float(c[2]), 1])
	# the frames and the limbs' starting directions
	_f0["hips"] = _frame("Hips").inverse() * (_b0["Hips"] as Basis)
	_f0["chest"] = _frame("Spine2").inverse() * (_b0["Spine2"] as Basis)
	_f0["head"] = _frame("Spine2").inverse() * (_b0["Head"] as Basis)
	for pair: Array in [["LeftArm", "LeftForeArm"], ["LeftForeArm", "LeftHand"], ["RightArm", "RightForeArm"], ["RightForeArm", "RightHand"],
			["LeftUpLeg", "LeftLeg"], ["LeftLeg", "LeftFoot"], ["RightUpLeg", "RightLeg"], ["RightLeg", "RightFoot"]]:
		_v0[pair[0]] = ((pos[pair[1]] as Vector3) - (pos[pair[0]] as Vector3)).normalized()
	t = 0.0
	settled = false
	_still = 0.0
	return true


func _has_stick(a: String, b: String) -> bool:
	for s: Array in sticks:
		if (s[0] == a and s[1] == b) or (s[0] == b and s[1] == a):
			return true
	return false


func _chain_len(a: String, c: String) -> float:
	var mid := {"LeftArm": "LeftForeArm", "RightArm": "RightForeArm", "LeftUpLeg": "LeftLeg", "RightUpLeg": "RightLeg", "Hips": "Spine2"}
	var b := String(mid.get(a, ""))
	if b == "":
		return (pos[a] as Vector3).distance_to(pos[c])
	return (pos[a] as Vector3).distance_to(pos[b]) + (pos[b] as Vector3).distance_to(pos[c])


## a body frame from its points: x across (right to left side), y along the chain, z out of the front
func _frame(which: String) -> Basis:
	var y: Vector3
	var x: Vector3
	if which == "Hips":
		y = ((pos["Spine2"] as Vector3) - (pos["Hips"] as Vector3)).normalized()
		x = ((pos["LeftUpLeg"] as Vector3) - (pos["RightUpLeg"] as Vector3)).normalized()
	else:
		y = ((pos["HeadTop"] as Vector3) - (pos["Spine2"] as Vector3)).normalized()
		x = ((pos["LeftArm"] as Vector3) - (pos["RightArm"] as Vector3)).normalized()
	var z := x.cross(y).normalized()
	x = y.cross(z).normalized()
	return Basis(x, y, z)


func _ground_y(p: Vector3) -> float:
	if ground3.is_valid():
		return float(ground3.call(p.x, p.z, p.y))
	return float(ground.call(p.x, p.z)) if ground.is_valid() else 0.0


func step(dt: float) -> void:
	if skel == null or not is_instance_valid(skel):
		return
	dt = clampf(dt, 0.0, 1.0 / 30.0)
	t += dt
	var fastest := 0.0
	for p: String in POINTS:
		var c: Vector3 = pos[p]
		var v := (c - (prev[p] as Vector3)) * 0.995
		prev[p] = c
		pos[p] = c + v + Vector3(0.0, -GRAVITY, 0.0) * dt * dt
		fastest = maxf(fastest, v.length() / maxf(dt, 1e-4))
	# (each point's ground once a step, under where it is now: a ruin's floors cost a lookup each)
	var under := {}
	for p: String in POINTS:
		under[p] = _ground_y(pos[p] as Vector3) + float(RADIUS.get(p, 0.06))
	for _i in ITER:
		for s: Array in sticks:
			var a: Vector3 = pos[s[0]]
			var b: Vector3 = pos[s[1]]
			var d := b - a
			var L := d.length()
			if L < 1e-6:
				continue
			if int(s[3]) == 1 and L >= float(s[2]):
				continue
			var corr := d * (0.5 * (L - float(s[2])) / L)
			pos[s[0]] = a + corr
			pos[s[1]] = b - corr
		# the ground, with friction where a point touches it
		for p: String in POINTS:
			var c2: Vector3 = pos[p]
			var gy := float(under[p])
			if c2.y < gy:
				c2.y = gy
				pos[p] = c2
				var pv: Vector3 = prev[p]
				prev[p] = Vector3(lerpf(pv.x, c2.x, 0.35), pv.y, lerpf(pv.z, c2.z, 0.35))
			if bounds.is_valid():
				pos[p] = bounds.call(pos[p])
	if fastest < 0.25 and t > 0.6:
		_still += dt
	else:
		_still = 0.0
	settled = _still > 0.45 or t > 6.0
	_pose()


## the bones follow the points
func _pose() -> void:
	var inv := skel.global_transform.affine_inverse()
	var setb := func(b: String, basis: Basis, origin: Variant) -> void:
		var i := int(_ids[b])
		var cur := skel.global_transform * skel.get_bone_global_pose(i)
		var o: Vector3 = origin if origin is Vector3 else cur.origin
		skel.set_bone_global_pose(i, inv * Transform3D(basis.orthonormalized().scaled(cur.basis.get_scale()), o))
	var hips_b := _frame("Hips") * (_f0["hips"] as Basis)
	setb.call("Hips", hips_b, pos["Hips"])
	var chest_b := _frame("Spine2") * (_f0["chest"] as Basis)
	var q0 := Quaternion(hips_b.orthonormalized())
	var q1 := Quaternion(chest_b.orthonormalized())
	setb.call("Spine", Basis(q0.slerp(q1, 0.33)), null)
	setb.call("Spine1", Basis(q0.slerp(q1, 0.66)), null)
	setb.call("Spine2", chest_b, null)
	var head_b := _frame("Spine2") * (_f0["head"] as Basis)
	setb.call("Neck", Basis(q1.slerp(Quaternion(head_b.orthonormalized()), 0.5)), null)
	setb.call("Head", head_b, null)
	for pair: Array in [["LeftArm", "LeftForeArm"], ["LeftForeArm", "LeftHand"], ["RightArm", "RightForeArm"], ["RightForeArm", "RightHand"],
			["LeftUpLeg", "LeftLeg"], ["LeftLeg", "LeftFoot"], ["RightUpLeg", "RightLeg"], ["RightLeg", "RightFoot"]]:
		var now := ((pos[pair[1]] as Vector3) - (pos[pair[0]] as Vector3)).normalized()
		var v0: Vector3 = _v0[pair[0]]
		var q := Quaternion(v0, now) if v0.dot(now) > -0.9999 else Quaternion(Vector3.UP, PI)
		setb.call(pair[0], Basis(q) * (_b0[pair[0]] as Basis), null)


## where it came to rest, on the ground (the holder goes there when the clips take the body back)
func rest_xz() -> Vector3:
	var h: Vector3 = pos["Hips"]
	return Vector3(h.x, _ground_y(h), h.z)


## true when it lies on its back (its chest's front faces up)
func face_up() -> bool:
	return _frame("Spine2").z.y > 0.0


## its yaw lying there (the hips toward the head), for the holder when it gets up
func lying_yaw() -> float:
	var d: Vector3 = (pos["HeadTop"] as Vector3) - (pos["Hips"] as Vector3)
	return atan2(d.x, d.z)


func stop() -> void:
	if skel != null and is_instance_valid(skel):
		skel.reset_bone_poses()
	fig = null
	skel = null
