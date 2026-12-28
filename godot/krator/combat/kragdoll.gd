class_name KRagdoll
extends RefCounted
## A body thrown loose (a blast, a heavy blow that knocks it down, a fall from a lift): the figure's skeleton handed to a
## small Verlet ragdoll for as long as it tumbles, then given back where it came to rest. Fifteen points at the joints
## that matter (the hips, the chest, the head, the shoulders, elbows, hands, hips' sockets, knees and feet), held by
## sticks of their pose's lengths, a rigid box for the torso, limits that stop a knee or an elbow folding through itself,
## the ground under them (with friction), gravity and a little air. The bones follow the points: the hips and the chest
## by a frame of two axes each, a limb turned with what it hangs from and from there to where it points. It needs no physics
## server, so it runs the same headless and in a test, and steps at its own STEP, so a body goes as far at any frame rate.
##
##   var rd := KRagdoll.new(); rd.start(fig, push, ground_y)     push: m/s at the chest (the feet get less)
##   rd.step(dt) every frame until rd.settled; rd.rest_xz(), rd.face_up()
##   rd.pose()                                                   the bones put on it: after all else that moves the figure's node
##   rd.go_limp(dt)                                              the same, for one who stays down: its skin comes down on the ground
##   rd.shove(push)                                              thrown again while it is loose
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
const RADIUS := {"HeadTop": 0.11, "Hips": 0.12, "Spine2": 0.13}       # metres, on a body of a man's size (KCharFigure.size), and 0.06 the rest
## a limb's bone, where it ends, and what it hangs from
const LIMBS := [["LeftArm", "LeftForeArm", "Spine2"], ["LeftForeArm", "LeftHand", "LeftArm"], ["RightArm", "RightForeArm", "Spine2"], ["RightForeArm", "RightHand", "RightArm"],
	["LeftUpLeg", "LeftLeg", "Hips"], ["LeftLeg", "LeftFoot", "LeftUpLeg"], ["RightUpLeg", "RightLeg", "Hips"], ["RightLeg", "RightFoot", "RightUpLeg"]]
## a joint that bends one way: its two ends, itself, which way it goes with the limb hanging (left, up, ahead, of the trunk it is
## on; left turned about for the right side) and how far off that way it may
const HINGES := [["LeftUpLeg", "LeftLeg", "LeftFoot", "Hips", Vector3(0.0, 0.0, 1.0), 0.8], ["RightUpLeg", "RightLeg", "RightFoot", "Hips", Vector3(0.0, 0.0, 1.0), 0.8],
	["LeftArm", "LeftForeArm", "LeftHand", "Spine2", Vector3(0.5, 0.0, -0.87), 1.5], ["RightArm", "RightForeArm", "RightHand", "Spine2", Vector3(-0.5, 0.0, -0.87), 1.5]]
## what has no point of its own: a hand and a foot, the limb it ends, the bone it reaches to, how much farther its tips are, and how thick it is there
const ENDS := [["LeftHand", "LeftForeArm", "LeftHandMiddle1", 0.08, 0.03], ["RightHand", "RightForeArm", "RightHandMiddle1", 0.08, 0.03],
	["LeftFoot", "LeftLeg", "LeftToeBase", 0.06, 0.04], ["RightFoot", "RightLeg", "RightToeBase", 0.06, 0.04]]
## and a second pair of arms, from the shoulder on
const LOWER := [["Left2Arm", "Spine2", "Left2ForeArm", 0.0, 0.05], ["Left2ForeArm", "Left2Arm", "Left2Hand", 0.0, 0.05], ["Left2Hand", "Left2ForeArm", "Left2HandMiddle1", 0.08, 0.03],
	["Right2Arm", "Spine2", "Right2ForeArm", 0.0, 0.05], ["Right2ForeArm", "Right2Arm", "Right2Hand", 0.0, 0.05], ["Right2Hand", "Right2ForeArm", "Right2HandMiddle1", 0.08, 0.03]]
const GRAVITY := 9.8
const ITER := 10
const STEP := 1.0 / 60.0           # seconds
const WRING := 12.0                # radians a second: a limb turns about its own length no faster
const LIMP_S := 0.3
const GONE := 0.05                 # metres the ground changes by under one at rest for it to be loose again

const KCharLie := preload("res://krator/character/kchar_lie.gd")

var fig: KCharFigure = null
var skel: Skeleton3D = null
var ground: Callable = Callable()
var ground3: Callable = Callable()   # (x, z, y) -> the surface under a point at its height (a ruin's floors), before `ground`
var pos: Dictionary = {}           # point -> Vector3 (world)
var prev: Dictionary = {}
var at: Dictionary = {}            # where the points are drawn: between its last two steps
var _was: Dictionary = {}          # the points a step ago
var _due := 0.0                    # seconds not stepped yet,
var _since := 0.0                  # and since the bones were last put on it
var sticks: Array = []             # [a, b, rest, kind (0 equal, 1 at least)]
var t := 0.0
var settled := false
var _still := 0.0
var _bed: Dictionary = {}          # point -> the ground's height under it as it came to rest
var _lie: KCharLie = null            # how it lies where it came to rest, and how much of that is done
var _lie_k := 0.0
var _own: Dictionary = {}           # and each joint's turn before that was put on it (pose() leaves a hand or a foot as it is: it added up)
var _b0: Dictionary = {}           # bone -> its global basis (world) at the start
var _v0: Dictionary = {}           # limb bone -> its starting direction (world)
var _f0: Dictionary = {}           # "hips" / "chest" -> the starting frame's inverse x the bone's basis
var _h0: Dictionary = {}           # thigh or upper arm -> the axis its knee or elbow turns on, in its own frame
var _on: Dictionary = {}           # limb bone -> how it was last turned from what it hangs from
var _box: Dictionary = {}          # the torso's points round their middle at the start,
var _box_q := Quaternion()         # and how they have turned since
var _ids: Dictionary = {}          # bone name -> index
var _ends: Array = ENDS
var _k := 1.0                      # how big the body is


static func _bone_world(sk: Skeleton3D, i: int) -> Transform3D:
	return sk.global_transform * sk.get_bone_global_pose(i)


## the figure's bones this needs, or false when its skeleton lacks one (a beast's)
func start(p_fig: KCharFigure, push: Vector3, p_ground: Callable = Callable()) -> bool:
	fig = p_fig
	skel = fig.skeleton if fig != null else null
	if skel == null:
		return false
	ground = p_ground
	_k = fig.size
	if fig.four_arms:
		_ends = ENDS + LOWER
		for e: Array in LOWER:
			_ids[e[0]] = skel.find_bone(e[0])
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
		if p == "HeadTop":
			var h := _bone_world(skel, int(_ids["Head"])).origin
			var n := _bone_world(skel, int(_ids["Neck"])).origin
			pos[p] = h + (h - n).normalized() * 0.2 * _k
		else:
			pos[p] = _bone_world(skel, int(_ids[p])).origin
	prev = pos.duplicate()
	_was = pos.duplicate()
	at = pos.duplicate()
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
	_f0["hips"] = _frame("Hips", pos).inverse() * (_b0["Hips"] as Basis)
	_f0["chest"] = _frame("Spine2", pos).inverse() * (_b0["Spine2"] as Basis)
	for l: Array in LIMBS:
		_v0[l[0]] = ((pos[l[1]] as Vector3) - (pos[l[0]] as Vector3)).normalized()
	_v0["Neck"] = ((pos["HeadTop"] as Vector3) - _bone_world(skel, int(_ids["Neck"])).origin).normalized()
	var mid := _middle()
	for p: String in RIGID:
		_box[p] = (pos[p] as Vector3) - mid
	for h: Array in HINGES:
		var up := skel.get_bone_global_rest(int(_ids[h[0]]))
		var down := (skel.get_bone_global_rest(int(_ids[h[1]])).origin - up.origin).normalized()
		# (a shin swings back, a forearm ahead)
		_h0[h[0]] = up.basis.orthonormalized().inverse() * down.cross(Vector3(0.0, 0.0, -signf((h[4] as Vector3).z))).normalized()
	fig.lying = false
	shove(push)
	return true


## thrown (again, if it is loose already): the chest and head take all of it, the hips most, the feet least (it topples away
## from the blow), and a little up
func shove(by: Vector3) -> void:
	var up := Vector3(0.0, maxf(1.2, by.length() * 0.35), 0.0)
	for p: String in POINTS:
		var share := 1.0 if p in ["Spine2", "HeadTop", "LeftArm", "RightArm"] else (0.4 if p.ends_with("Foot") or p.ends_with("Leg") and not p.ends_with("UpLeg") else 0.75)
		prev[p] = (prev[p] as Vector3) - (by * share + up * (0.6 + 0.4 * share)) * STEP
	t = 0.0
	settled = false
	_still = 0.0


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


## the trunk's frame at the hips or at the chest: x across (right to left side), y up it, z out of the front
func _frame(which: String, p: Dictionary) -> Basis:
	var ends := ["LeftUpLeg", "RightUpLeg"] if which == "Hips" else ["LeftArm", "RightArm"]
	var y := ((p["Spine2"] as Vector3) - (p["Hips"] as Vector3)).normalized()
	var x := ((p[ends[0]] as Vector3) - (p[ends[1]] as Vector3)).normalized()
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
	if settled:                            # (it sleeps: stepped on, it crept half a metre in ten seconds)
		if not _bed_gone():
			return
		settled = false
		_still = 0.0
		t = 0.0
		prev = pos.duplicate()
	if _lie != null:                       # (loose again: what it lay on went from under it, or it was thrown anew)
		fig.lying = false
		_lie_k = maxf(0.0, _lie_k - dt / LIMP_S)
		if _lie_k == 0.0:
			_lie = null
	_due += clampf(dt, 0.0, 0.1)
	_since += dt
	while _due >= STEP:
		_due -= STEP
		_was = pos.duplicate()
		_tick()
	for p: String in POINTS:
		at[p] = (_was[p] as Vector3).lerp(pos[p], _due / STEP)
		if settled:
			_bed[p] = _ground_y(pos[p] as Vector3)


## what it came to rest on went from under it (a ruin's floor), or came up
func _bed_gone() -> bool:
	for p: String in POINTS:
		if absf(_ground_y(pos[p] as Vector3) - float(_bed[p])) > GONE:
			return true
	return false


## to where it comes to rest, at once
func finish() -> void:
	while not settled and skel != null and is_instance_valid(skel):
		step(STEP)


## its node has been moved under it, all at once (a map's origin shifted): it goes along
func carry(by: Vector3) -> void:
	for d: Dictionary in [pos, prev, at, _was]:
		for p: String in POINTS:
			d[p] = (d[p] as Vector3) + by


func _tick() -> void:
	t += STEP
	for p: String in POINTS:
		var c: Vector3 = pos[p]
		var v := (c - (prev[p] as Vector3)) * 0.995
		prev[p] = c
		pos[p] = c + v + Vector3(0.0, -GRAVITY, 0.0) * STEP * STEP
	# (each point's ground once a step, under where it is now: a ruin's floors cost a lookup each)
	var under := {}
	for p: String in POINTS:
		under[p] = _ground_y(pos[p] as Vector3) + float(RADIUS.get(p, 0.06)) * _k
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
	_hold_torso()
	# (once the trunk has all but stopped the joints fall as they may: held up they would never lie still)
	var hold := smoothstep(0.1, 0.6, maxf((pos["Hips"] as Vector3).distance_to(_was["Hips"]), (pos["Spine2"] as Vector3).distance_to(_was["Spine2"])) / STEP)
	if hold > 0.0:
		for h: Array in HINGES:
			_hinge(h, hold)
	var fastest := 0.0
	for p: String in POINTS:
		fastest = maxf(fastest, (pos[p] as Vector3).distance_to(_was[p]) / STEP)
	if fastest < 0.25 and t > 0.6:
		_still += STEP
	else:
		_still = 0.0
	settled = _still > 0.45 or t > 6.0


func _middle() -> Vector3:
	var sum := Vector3.ZERO
	for p: String in RIGID:
		sum += pos[p] as Vector3
	return sum / RIGID.size()


## the torso goes some of the way back to its shape. It is all but flat, so its sticks alone would let it be pressed through, to
## its own mirror image: shoulders that were hunched ahead bent back (the turn that fits its points best, by steps from the last)
func _hold_torso() -> void:
	var mid := _middle()
	var ax := Vector3.ZERO
	var ay := Vector3.ZERO
	var az := Vector3.ZERO
	for p: String in RIGID:
		var d := (pos[p] as Vector3) - mid
		var r: Vector3 = _box[p]
		ax += d * r.x
		ay += d * r.y
		az += d * r.z
	for i in 4:
		var R := Basis(_box_q)
		var by := (R.x.cross(ax) + R.y.cross(ay) + R.z.cross(az)) / (absf(R.x.dot(ax) + R.y.dot(ay) + R.z.dot(az)) + 1e-9)
		if by.length() < 1e-5:
			break
		_box_q = (Quaternion(by.normalized(), by.length()) * _box_q).normalized()
	for p: String in RIGID:
		pos[p] = (pos[p] as Vector3).lerp(mid + _box_q * (_box[p] as Vector3), 0.25)


## a knee or an elbow that bends another way than it can is brought round toward it
func _hinge(h: Array, hold: float) -> void:
	var a: Vector3 = pos[h[0]]
	var c: Vector3 = pos[h[2]]
	var along := (c - a).normalized()
	var out := (pos[h[1]] as Vector3) - a
	out -= along * out.dot(along)
	var far := out.length()
	if far < 0.03 * _k:
		return                             # (as good as straight: which way it bends does not show, and it would tremble)
	var trunk := _frame(h[3], pos)
	var way := Quaternion(-trunk.y, along) * (trunk * (h[4] as Vector3))
	way = (way - along * way.dot(along)).normalized()
	var off := way.signed_angle_to(out, along)
	if absf(off) <= float(h[5]):
		return
	var by := (way.rotated(along, clampf(off, -float(h[5]), float(h[5]))) * far - out).limit_length(0.03 * _k) * smoothstep(0.03, 0.1, far / _k) * hold
	for k in 3:
		# (moved, and going no further the other way: not pushed, or it would never lie still)
		var part: Vector3 = by * [-1.0, 2.0, -1.0][k] / 3.0
		var going := (pos[h[k]] as Vector3) - (prev[h[k]] as Vector3)
		var to := part.normalized()
		pos[h[k]] = (pos[h[k]] as Vector3) + part
		prev[h[k]] = (pos[h[k]] as Vector3) - going + to * minf(0.0, going.dot(to))


## the bones follow the points. Those are the world's, so wherever the figure's node has gone in between. Only the hips are placed: the
## rest are turned, and stay as far from each other as this body has them
func pose() -> void:
	if skel == null or not is_instance_valid(skel):
		return
	for b: int in _own:
		skel.set_bone_pose_rotation(b, _own[b])
	_own.clear()
	# (how each has turned since the start: what is between two of them goes with both, the head and the limbs first with what they hang
	# from, or they would be wrung by whatever the trunk has rolled, and from there to their point)
	var hips := (_frame("Hips", at) * (_f0["hips"] as Basis) * (_b0["Hips"] as Basis).inverse()).orthonormalized()
	var chest := (_frame("Spine2", at) * (_f0["chest"] as Basis) * (_b0["Spine2"] as Basis).inverse()).orthonormalized()
	var gone := {"Hips": hips, "Spine2": chest}
	var hb := int(_ids["Hips"])
	var par := skel.get_bone_parent(hb)
	var held := skel.global_transform * (skel.get_bone_global_pose(par) if par >= 0 else Transform3D())
	skel.set_bone_pose_position(hb, held.affine_inverse() * (at["Hips"] as Vector3))
	_turn("Hips", hips)
	_turn("Spine", hips.slerp(chest, 0.33))
	_turn("Spine1", hips.slerp(chest, 0.66))
	_turn("Spine2", chest)
	var nod := Quaternion((chest * (_v0["Neck"] as Vector3)).normalized(), ((at["HeadTop"] as Vector3) - _bone_world(skel, int(_ids["Neck"])).origin).normalized())
	_turn("Neck", Basis(Quaternion().slerp(nod, 0.6)) * chest)
	_turn("Head", Basis(nod) * chest)
	for l: Array in LIMBS:
		var with: Basis = gone[l[2]]
		var here := _bone_world(skel, int(_ids[l[0]])).origin
		var to := ((at[l[1]] as Vector3) - here).normalized()
		var turn := Basis(Quaternion((with * (_v0[l[0]] as Vector3)).normalized(), to)) * with
		if _h0.has(l[0]):
			# (turned about its own length until its knee or elbow bends on its hinge, the more the more that is bent)
			var on := (at[l[1]] as Vector3).direction_to(at[_end(l[1])])
			var hinge := turn * (_b0[l[0]] as Basis) * (_h0[l[0]] as Vector3)
			hinge = (hinge - to * hinge.dot(to)).normalized()
			var bent := to.angle_to(on)
			if bent > 0.15:
				turn = Basis(to, hinge.signed_angle_to(to.cross(on).normalized(), to) * smoothstep(0.15, 0.5, bent)) * turn
		# (and from where it was, no faster than a limb can: a knee that goes through straight would throw its foot round at once)
		var was: Basis = with * (_on.get(l[0], Basis()) as Basis)
		was = Basis(Quaternion((was * (_v0[l[0]] as Vector3)).normalized(), to)) * was
		var side := (_v0[l[0]] as Vector3).cross(Vector3.RIGHT if absf((_v0[l[0]] as Vector3).x) < 0.7 else Vector3.UP).normalized()
		turn = Basis(to, clampf((was * side).signed_angle_to(turn * side, to), -WRING * _since, WRING * _since)) * was
		_on[l[0]] = with.inverse() * turn
		gone[l[0]] = turn
		_turn(l[0], turn)
	_since = 0.0
	# (hands and feet, and a second pair of arms, come along as they were held, and are laid out on the ground where they would go into it)
	for e: Array in _ends:
		var i := skel.find_bone(e[2])
		if i < 0:
			continue
		var X := _bone_world(skel, int(_ids[e[0]]))
		var way := _bone_world(skel, i).origin - X.origin
		var far := way.length() + float(e[3]) * _k
		way = way.normalized()
		var low := _ground_y(X.origin + way * far) + float(e[4]) * _k
		if X.origin.y + way.y * far >= low:
			continue
		var limb := _bone_world(skel, int(_ids[e[1]])).origin.direction_to(X.origin)
		var flat := Vector3(way.x, 0.0, way.z)
		flat += Vector3(limb.x, 0.0, limb.z) * (1.0 - flat.length())
		var rise := clampf((low - X.origin.y) / far, -1.0, 1.0)
		var to := flat.normalized() * sqrt(1.0 - rise * rise) + Vector3.UP * rise
		_turn(e[0], Basis(Quaternion(way, to.normalized())) * X.basis.orthonormalized() * (_b0[e[0]] as Basis).inverse())
	if _lie != null:
		for b: int in _lie.turn:
			_own[b] = skel.get_bone_pose_rotation(b)
		_lie.put(fig, _lie_k)


## pose() for one at rest, and there to stay: its points are round and a body is not, so that its head and its hands were left up to
## 29 cm over the ground and its feet 14 cm in it. It goes limp, and its skin comes down on the ground (KCharLie)
func go_limp(dt: float) -> void:
	if fig == null or skel == null or not is_instance_valid(skel):
		return
	if settled:
		if _lie == null:
			pose()
			_lie = KCharLie.new()
			_lie.rest_as(fig, _ground_y)
			_lie_k = 0.0
		_lie_k = minf(1.0, _lie_k + dt / LIMP_S)
	pose()
	fig.lying = settled and _lie_k == 1.0


## a bone turned by `turn` from the way it was at the start
func _turn(b: String, turn: Basis) -> void:
	var i := int(_ids[b])
	var par := skel.get_bone_parent(i)
	var held := (skel.global_transform * (skel.get_bone_global_pose(par) if par >= 0 else Transform3D())).basis.get_rotation_quaternion()
	skel.set_bone_pose_rotation(i, (held.inverse() * (turn * (_b0[b] as Basis)).get_rotation_quaternion()).normalized())


func _end(limb: String) -> String:
	for l: Array in LIMBS:
		if l[0] == limb:
			return l[1]
	return limb


## where it came to rest, on the ground (the holder goes there when the clips take the body back)
func rest_xz() -> Vector3:
	var h: Vector3 = at["Hips"]
	return Vector3(h.x, _ground_y(h), h.z)


## true when it lies on its back (its chest's front faces up)
func face_up() -> bool:
	return _frame("Spine2", at).z.y > 0.0


## its yaw lying there, for the holder: its head behind it, as the falls leave a body and the get-up takes it up
func lying_yaw() -> float:
	var d: Vector3 = (at["Hips"] as Vector3) - (at["HeadTop"] as Vector3)
	return atan2(d.x, d.z)


## the skeleton is left as it lies. Its limbs are as long as they were (only their turns were taken), so a clip can take it from there;
## Skeleton3D.reset_bone_poses would give everybody the neutral body's arms and legs, and no clip gives them back
func stop() -> void:
	if fig != null and is_instance_valid(fig):
		fig.lying = false
	fig = null
	skel = null
