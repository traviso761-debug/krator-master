extends RefCounted
## How a coat, a robe, a skirt or a cloak on cloth joints hangs on somebody who is stepped as one of a crowd (KCharFigure.step_crowd_lod).
##
## Up close such cloth is solved, point by point (KCharFigure._cloth_step: 10 ms a robe). A crowd cannot pay for that: here each chain of
## joints is only turned about its top. It rode on the joint that it hangs from, for most the lowest of the spine, in the shape that it has
## on a back held as KCharFigure._posture holds it. Nobody in a crowd is held like that, and the men's clips lean that joint back by 10 to 30
## degrees besides: a man's coat stood out behind him by half a metre as soon as he was not solved, in most towns at any distance.
##
## Here a chain hangs as the full step has it at rest (KCharFigure._rigid): its top where the garment's own weights have it on the body, and
## from there down in the shape that it was fitted in, turned only the way the hips face. With that come what the owner asked for on
## 2026-12-01 ("Crowd tier for chains"): it leans out from the body by the air that the wearer's own motion makes on its side (the air from in
## front of a runner pushes the back of a robe out behind it; a chain the air comes onto from behind does not lean in: the legs are there), the
## lean shared down the chain so that it curves; and it is turned out at least as far as it takes to clear the legs, and falls again past the
## knee that it lies on, to the floor if it is that long (a robe over the lap of somebody who sits, on a seat or on the floor). On somebody who
## lies, the side of it that is up settles onto his legs.
## Past the near pose it is worked out half as often, and clears the legs by itself: near by the shader pushes the cloth off a leg that hangs
## (KCharFigure._leg_caps), farther off it is not told of any. But of the legs of somebody who sits, kneels or crouches it still is, as often as he
## moves them: the cloth right under the belt is the body's, not a chain's, and his thighs came through it. The one goes over into the other
## (EASE), and so do the full step's hang and this one, both ways. The far mesh (kchar_far.gd) has none of this: its cloth goes with the body's joints.
##
## tests/character/coat_hang_test.gd holds coats and robes to it on every body, at every distance; chain_sway_test.gd the lean.

const HZ := 30.0                 # how often a second a chain's place and lean are worked out near by (the way it faces: at every step)
const FAR_HZ := 15.0             # and all of it farther off
const LEAN := 0.11               # radians a chain leans a (m/s) of air onto its side
const LEAN_MAX := 0.75           # radians at most, the whole chain
const LEAN_TOP := 0.35           # of it at its top; the joints under that share the rest
const LEG_PAD := 0.035           # metres past a leg's capsule a chain is kept (the cloth's thickness, what the leg wears)
const FAR_PAD := 0.02            # and farther off
const LAYER_GAP := 0.025         # and this more a layer up (a drape stays over the skirt it hangs on)
const CLEAR_MAX := 1.4           # radians a chain may be turned out to clear a leg
const CLEAR_LOW := 2.3           # and on somebody who sits on the floor (his knees may be higher than his belt)
const ASIDE := Vector2(0.7, 1.4) # wholly for a point of the leg no further aside than the first of these (in what it is kept clear by), not at all past the second
const PAST := Vector2(0.5, 1.0)  # and the like past its hem, from the first of these before that to the second beyond it
const EASE := 0.4                # seconds that the hang takes to go over from one distance's to the other's, or from the full step's
const FALLS := Vector2(0.4, 0.9) # turned out from the first of these to clear a thigh or a knee, it falls again past the knee; from the second all it can
const KNEE := 0.8                # past the knee's middle by this much of what it is kept clear by
const LIES := Vector2(0.3, 0.8)  # on somebody who lies, a chain whose way out points up by the second of these settles onto him, from the first on
const SETTLES := 0.7             # radians that it may come in by for that
const SINKS := 0.06              # metres that a hem may go into the floor before the cloth lies along it
const SAME := 0.0006             # turned by less than twice this (radians) since it was set, a chain is left as it is
const STILL := 0.004             # and farther off as long as nothing that it goes by has moved by as much (metres; near by the hem was seen to go in steps)
const LULL := 0.1                # nor the air changed by this (m/s)
const RAISED := Vector2(0.6, 0.8) # his thighs are up from the second of these on (each 0 hanging, 1 level, the two together: a run has 0.6), until under the first
enum {CLEAR, TOLD, TELL}         # what the shader is to know of the legs: nothing, what it was last told, or where they are now
const LOOSE := 0.2               # stiffer than this, what hangs wholly above the hips rides on the body and does not hang

var _fig: KCharFigure
var _sk: Skeleton3D
# the joints that it goes by, each after the one it is on
var _joint := PackedInt32Array()
var _over := PackedInt32Array()          # the one that each is on, a place in _joint, or -1
var _bind: Array[Transform3D] = []
var _at: Array[Transform3D] = []         # where each is now, in the skeleton's space
var _by: Array[Transform3D] = []         # and how it has moved since the clothes were bound
var _turning := 0                        # so many of them for the way a chain faces, all for its place and the legs
var _hips := 0
var _hips_at := Vector3.ZERO             # the hip joint as bound
var _legs := PackedInt32Array()          # thigh, shin and foot, left and right
var _girth := PackedFloat32Array()       # a thigh's radius at the knee and a shin's, left and right
var _hung_on := PackedInt32Array()       # the joints that chains hang from
var _faced: Array[Quaternion] = []       # and how the chains on each were last turned
# what is worn
var _mesh: Array[MeshInstance3D] = []
var _cloth: Array[Dictionary] = []       # its record in KCharFigure._cloth
var _first := PackedInt32Array()         # its first chain; one entry more than there are pieces
var _set := PackedByteArray()            # whether all its joints are as they are set here
# its chains
var _top := PackedInt32Array()           # a chain's first joint
var _on := PackedInt32Array()            # what that hangs from, a place in _hung_on
var _from := PackedVector3Array()        # its first point as bound
var _to := PackedVector3Array()          # and its last
var _holds := PackedInt32Array()         # where the first point's weights begin in _part, and then where the last one's do
var _part := PackedInt32Array()          # a joint, a place in _joint
var _share := PackedFloat32Array()       # and how much it has of the point
var _rides := PackedByteArray()
var _fall := PackedVector3Array()        # the way from the first point to the last,
var _down := PackedVector3Array()        # to its last joint,
var _long := PackedFloat32Array()        # and how far its last point is; 0: it does not lean
var _out := PackedVector3Array()         # away from the body, square to it
var _axis := PackedVector3Array()        # and what it is turned about to go there
var _pad := PackedFloat32Array()
var _under0 := PackedInt32Array()        # where its other joints begin in _under; one entry more than there are chains
var _under := PackedInt32Array()
var _along := PackedFloat32Array()       # how far down the chain each is
var _step := PackedVector3Array()        # each from the one over it, as bound
var _fade := PackedFloat32Array()        # and how much of what the top is out by it has less than that one
var _end := PackedVector3Array()         # and the last point from the last of them
var _lean: Array[Quaternion] = []        # how far its top is turned out now,
var _each := PackedFloat32Array()        # and each joint under it,
var _bent := PackedByteArray()           # and whether it falls from a knee
# the legs' points that a chain is kept clear of, POINTS a leg
const POINTS := 4                        # mid-thigh, knee, mid-shin, ankle
var _leg := PackedVector3Array()
var _girths := PackedFloat32Array()      # each one's radius,
var _counts := PackedFloat32Array()      # and how much it counts, 0 to 1
var _far := 0.0                          # how much this is the hang from farther off, 0 to 1
var _knee := 0.0                         # how far down the chain last cleared the knee is that it lies on; 0: on none
var _lying := 0.0                        # how much he lies, 0 to 1,
var _low := 0.0                          # and how much he sits on the floor
var _up := Vector3.UP                    # the world's way up, turned as the cloth was bound
var _raised := false                     # whether his thighs are up,
var _told := PackedVector3Array()        # and where the legs' joints were when the shader was last told of them farther off
# what they were last hung by farther off
var _hip_then := Vector3.ZERO
var _air_then := Vector3.ZERO
var _far_then := -1.0
var _leg_then := PackedVector3Array()
var _counts_then := PackedFloat32Array()
# the full step's hang, that this one goes over from
var _left := 0.0                         # seconds left of it
var _was_top: Array[Quaternion] = []
var _was_under: Array[Quaternion] = []

var _wait := 0.0                         # seconds until the next time
var _phase := 0.0                        # (a crowd's are spread over the frames)
var _since := 0.0                        # and since its place was last seen
var _air := Vector3.ZERO
var _was := Transform3D()
var _was_known := false


func _init(fig: KCharFigure) -> void:
	_fig = fig
	_sk = fig.skeleton
	_phase = fmod(float(fig.get_instance_id() % 997) * 0.6180339887, 1.0)
	_hips = _join(fig._hips)
	_hips_at = _bind[_hips].affine_inverse().origin
	var worn: Array[Dictionary] = []
	for key: String in fig._cloth:
		var c: Dictionary = fig._cloth[key]
		if c["on"] and not (c["chains"] as Array).is_empty():
			worn.append(c)
			_mesh.append(c["worn"])
	for c in worn:
		for ch: Dictionary in c["chains"]:
			_join(int(ch["parent"]))
	_turning = _joint.size()
	for c in worn:
		_cloth.append(c)
		_first.append(_top.size())
		_set.append(0)
		for ch: Dictionary in c["chains"]:
			_add(ch)
	_first.append(_top.size())
	_told.resize(6)
	_leg.resize(2 * POINTS)
	_girths.resize(2 * POINTS)
	_counts.resize(2 * POINTS)
	_holds.append(_part.size())
	_under0.append(_under.size())
	for side: String in ["Left", "Right"]:
		for part: String in ["UpLeg", "Leg", "Foot"]:
			_legs.append(_join(_sk.find_bone(side + part)))
	for i in 2:
		var knee := 0.08
		var shin := 0.05
		for cp: Dictionary in fig._caps:
			if cp.get("pa") != null:
				continue
			if int(cp["a"]) == _joint[_legs[i * 3]]:
				knee = float(cp.get("rb", cp["r"]))
			elif int(cp["a"]) == _joint[_legs[i * 3 + 1]]:
				shin = float(cp.get("ra", cp["r"]))
		_girth.append(knee)
		_girth.append(shin)


func _join(b: int) -> int:
	var i := _joint.find(b)
	if i >= 0:
		return i
	var up := _sk.get_bone_parent(b)
	var over := _join(up) if up >= 0 else -1
	var rest: Transform3D = _fig._binds[b] if _fig._binds.has(b) else _sk.get_bone_global_rest(b).affine_inverse()
	_joint.append(b)
	_over.append(over)
	_bind.append(rest)
	_at.append(Transform3D())
	_by.append(Transform3D())
	return _joint.size() - 1


func _add(ch: Dictionary) -> void:
	var P: Array = ch["p"]
	var bones: Array = ch["bones"]
	var n := bones.size()
	var a: Vector3 = P[0]
	var z: Vector3 = P[P.size() - 1]
	var on := _join(int(ch["parent"]))
	if not _hung_on.has(on):
		_hung_on.append(on)
		_faced.append(Quaternion())
	_top.append(int(bones[0]))
	_on.append(_hung_on.find(on))
	_from.append(a)
	_to.append(z)
	for q: int in [0, P.size() - 1]:
		_holds.append(_part.size())
		var all := 0.0
		if ch.get("bw") != null:
			for nw: Array in ch["bw"][q]:
				var b := _sk.find_bone(String(nw[0]))
				if b >= 0 and float(nw[1]) > 0.02:
					_part.append(_join(b))
					_share.append(float(nw[1]))
					all += float(nw[1])
		if all <= 0.0:
			_part.append(on)
			_share.append(1.0)
			all = 1.0
		for h in range(_holds[_holds.size() - 1], _share.size()):
			_share[h] /= all
	var rides: bool = ch["whole"] and float(ch["stiff"]) > LOOSE
	_rides.append(1 if rides else 0)
	_fall.append((z - a).normalized())
	# (what is stiff does not lean, nor a chain of one joint or as good as none, nor one that hangs from right over the hips: no way is out from there)
	var l := (P[n - 1] as Vector3) - a
	var down := l.normalized()
	var out := (a - _hips_at) * Vector3(1.0, 0.0, 1.0)
	out -= down * out.dot(down)
	var leans := not rides and l.length() >= 0.05 and out.length() > 1e-3
	out = out.normalized()
	_long.append((z - a).length() if leans else 0.0)
	_down.append(down)
	_out.append(out)
	_axis.append(down.cross(out).normalized() if leans else Vector3.RIGHT)
	_pad.append((LEG_PAD + LAYER_GAP * float(int(ch.get("layer", 0)) % 3)) / _fig.size)
	_under0.append(_under.size())
	var had := 1.0
	for k in range(1, n):
		var p: Vector3 = P[k]
		# (KCharFigure._rigid: what its top is out by is gone at the hips; a chain that ends over them goes with its top)
		var has := 1.0 if ch["whole"] else clampf((p.y - _hips_at.y) / maxf(1e-4, a.y - _hips_at.y), 0.0, 1.0)
		_under.append(int(bones[k]))
		_step.append(p - (P[k - 1] as Vector3))
		_along.append((p - a).length())
		_fade.append(has - had)
		had = has
	_end.append(z - (P[n - 1] as Vector3))
	_lean.append(Quaternion())
	_each.append(0.0)
	_bent.append(0)


# the first `n` of its joints as they are now
func _look(n: int) -> void:
	for i in n:
		var t := _sk.get_bone_pose(_joint[i])
		if _over[i] >= 0:
			t = _at[_over[i]] * t
		_at[i] = t
		_by[i] = t * _bind[i]


## one of a crowd has taken a step of `dt`. `near`: near enough for his near pose; farther off all of it is worked out less often, and what is not to be
## seen (he is drawn as his far mesh) is left as it is. `sways`: with the lean. `anew`: somebody else had the joints since, or he wears something new.
## What the shader is to know of the legs: CLEAR, TOLD or TELL
func step(dt: float, near: bool, sways: bool, anew: bool) -> int:
	if anew:
		_set.fill(0)
		_was_known = false
		_far = 0.0 if near else 1.0
	else:
		_far = move_toward(_far, 0.0 if near else 1.0, dt / EASE)
	_left -= dt
	_since += dt
	_wait -= dt
	var hz := HZ if near else FAR_HZ
	var due := _wait < 0.1 / hz
	var seen := near
	var fresh := anew
	for g in _mesh.size():
		if _mesh[g].visible:
			seen = true
			fresh = fresh or _set[g] == 0
	due = due or fresh
	if not seen:
		return CLEAR
	var legs_go := TELL if _far < 1.0 else TOLD if _raised else CLEAR
	if not (due or near):
		return legs_go
	_look(_joint.size() if due else _turning)
	var facing := _facing()
	var face := facing.get_rotation_quaternion()
	var back := face.inverse()
	var air := Vector3.ZERO
	var legs := false
	if due:
		if sways:
			air = back * _blows()
			legs = _legs_now(back)
		else:
			_was_known = false
			_counts.fill(0.0)
			_raised = false
		if not near:
			legs_go = _tells()
		_wait = _phase / hz if anew else 1.0 / hz
		due = fresh or _left > 0.0 or _moved(back * _at[_hips].origin, air)
	var turned := due
	for i in _hung_on.size():
		var q := (_at[_hung_on[i]].basis.get_rotation_quaternion().inverse() * face).normalized()
		var d := _faced[i].inverse() * q
		if d.x * d.x + d.y * d.y + d.z * d.z > SAME * SAME:
			turned = true
		if turned:
			_faced[i] = q
	if not turned:
		return legs_go
	if not due:
		for s in _top.size():
			if _rides[s] == 0:
				_sk.set_bone_pose_rotation(_top[s], _faced[_on[s]] * _lean[s])
		return legs_go
	var hung := Transform3D(facing, _at[_hips].origin - facing * _hips_at)
	if anew:
		_take_over(back)
	var eased := smoothstep(0.0, 1.0, 1.0 - _left / EASE)
	_up = back * (_sk.global_basis.inverse() * Vector3.UP).normalized() if _lying > 0.0 else Vector3.UP
	var from: Array[Transform3D] = []
	for i in _hung_on:
		from.append(_at[i].affine_inverse())
	for g in _mesh.size():
		if not _mesh[g].visible:
			continue
		var set_all := _set[g] == 0
		if set_all:
			_set[g] = 1
			_cloth[g]["reset"] = true                   # (the full step begins again, from where they hang)
			_cloth[g]["hung"] = true
		for s in range(_first[g], _first[g + 1]):
			var p := _from[s]
			var top := Vector3.ZERO
			for h in range(_holds[s * 2], _holds[s * 2 + 1]):
				top += _by[_part[h]] * p * _share[h]
			_sk.set_bone_pose_position(_top[s], from[_on[s]] * top)
			var u0 := _under0[s]
			var u1 := _under0[s + 1]
			var out_by := back * (top - hung * p)
			for u in range(u0, u1):
				if set_all or _fade[u] != 0.0:
					_sk.set_bone_pose_position(_under[u], _step[u] + out_by * _fade[u])
			# how far it leans, and falls again past a knee
			var lean := 0.0
			var clear := 0.0
			var falls := 0.0
			var on_him := 0.0
			if _long[s] > 0.0:
				lean = clampf(LEAN * air.dot(_out[s]), 0.0, LEAN_MAX)
				if legs:
					var at := back * top
					on_him = _lying * smoothstep(LIES.x, LIES.y, _out[s].dot(_up))
					clear = _clears(s, at, _long[s], false, on_him)
					lean *= 1.0 - on_him
					if _knee > 0.0 and clear > FALLS.x and u1 > u0:
						var bend := at + (_down[s] * cos(clear) + _out[s] * sin(clear)) * _knee
						var past := maxf(_clears(s, bend, _long[s] - _knee, true, on_him), _floors(s, bend, _long[s] - _knee))
						past += maxf(lean - past, 0.0) * (1.0 - on_him)
						falls = maxf(clear - past, 0.0) * smoothstep(FALLS.x, FALLS.y, clear)
			var each := lean * (1.0 - LEAN_TOP) / float(u1 - u0) if u1 > u0 else 0.0
			_lean[s] = Quaternion(_axis[s], clear + maxf(lean * (LEAN_TOP if u1 > u0 else 1.0) - clear, 0.0) * (1.0 - on_him))
			var eases := eased < 1.0 and s < _was_top.size()
			if eases and _rides[s] == 0:
				_lean[s] = _was_top[s].slerp(_lean[s], eased)
			if falls > 0.0 or eases:
				_bent[s] = 1
				var over := 0.0
				for u in range(u0, u1):
					# (all that lies before the knee goes straight on; the joint before it and the one after share the bend)
					var to := _along[u + 1] if u + 1 < u1 else _long[s]
					var share := clampf((to - _knee) / maxf(to - _along[u], 1e-4), 0.0, 1.0)
					var q := Quaternion(_axis[s], each - falls * (share - over))
					_sk.set_bone_pose_rotation(_under[u], _was_under[u].slerp(q, eased) if eases else q)
					over = share
			elif set_all or _bent[s] == 1 or absf(each - _each[s]) > 1e-3 or (each == 0.0 and _each[s] != 0.0):
				_bent[s] = 0
				_each[s] = each
				var q := Quaternion(_axis[s], each)
				for u in range(u0, u1):
					_sk.set_bone_pose_rotation(_under[u], q)
			if _rides[s] == 1:
				var q := _ridden(s, top, from[_on[s]])
				_sk.set_bone_pose_rotation(_top[s], _was_top[s].slerp(q, eased) if eases else q)
			else:
				_sk.set_bone_pose_rotation(_top[s], _faced[_on[s]] * _lean[s])
	return legs_go


# what the shader is to know of the legs, now that they have been looked at
func _tells() -> int:
	var tell := _far < 1.0
	if not tell and not _raised:
		return CLEAR
	for i in 6:
		tell = tell or _at[_legs[i]].origin.distance_to(_told[i]) > STILL
	if not tell:
		return TOLD
	for i in 6:
		_told[i] = _at[_legs[i]].origin
	return TELL


# whether the chains are to be hung again: near by always, farther off when he has moved, or the air has changed, since they were
func _moved(hip: Vector3, air: Vector3) -> bool:
	var same := _far >= 1.0 and _far_then >= 1.0 and hip.distance_to(_hip_then) < STILL and air.distance_to(_air_then) < LULL
	if same:
		for i in 2 * POINTS:
			if absf(_counts[i] - _counts_then[i]) > 0.02 or (_counts[i] > 0.0 and _leg[i].distance_to(_leg_then[i]) > STILL):
				same = false
				break
	_far_then = _far
	if same or _far < 1.0:
		return not same
	_hip_then = hip
	_air_then = air
	_leg_then = _leg.duplicate()
	_counts_then = _counts.duplicate()
	return true


# where the full step left the chains, if it had them until now, to go over from there: from the points that it solved, for it holds the body itself
# otherwise than a crowd's (KCharFigure._posture)
func _take_over(back: Quaternion) -> void:
	_was_top.clear()
	_was_under.clear()
	_left = 0.0
	for c in _cloth:
		if c["reset"]:
			return
	_left = EASE
	for g in _cloth.size():
		for s in range(_first[g], _first[g + 1]):
			var x: Array = _cloth[g]["chains"][s - _first[g]]["x"]
			var over := Quaternion()
			for k in range(1, x.size()):
				var u := _under0[s] + k - 1
				var as_bound := _step[u] if u < _under0[s + 1] else _end[s]
				var now := back * ((x[k] as Vector3) - (x[k - 1] as Vector3))
				var q := Quaternion(as_bound.normalized(), now.normalized()) if now.length() > 1e-4 and as_bound.length() > 1e-4 else over
				if k == 1:
					_was_top.append(_sk.get_bone_pose_rotation(_top[s]) if _rides[s] == 1 else q)
				else:
					_was_under.append(Quaternion() if _rides[s] == 1 else (over.inverse() * q).normalized())
				over = q


# a chain's turn on what it hangs from as the garment's weights have it: with the hips, and then so that its last point is on the way to
# where they put that
func _ridden(s: int, top: Vector3, from: Transform3D) -> Quaternion:
	var hem := Vector3.ZERO
	for h in range(_holds[s * 2 + 1], _holds[s * 2 + 2]):
		hem += _by[_part[h]] * _to[s] * _share[h]
	var with_hips := _by[_hips].basis.get_rotation_quaternion()
	var was := with_hips * _fall[s]
	var way := (hem - top).normalized()
	var q := (Quaternion(was, way) * with_hips if was.dot(way) < 0.99999 else with_hips)
	return (from.basis.get_rotation_quaternion() * q).normalized()


# the way that what hangs from him faces, as the full step has it
func _facing() -> Basis:
	var by := _by[_hips]
	var size := by.basis.z.length()
	if size <= 1e-6:
		size = 1.0
	var high := (_at[_hips].origin.y + _sk.position.y / _fig.size) / maxf(_hips_at.y, 0.3)
	# (who sits on the floor holds his hips upright: the full step lays his cloth along his thighs, and lets it fall to the floor from there. Here
	# it hangs as from anybody who sits)
	var upright := smoothstep(0.20, 0.65, by.basis.y.y / size)
	_lying = 1.0 - upright
	_low = upright * (1.0 - smoothstep(0.25, 0.50, high))
	return _fig._cloth_faces(by, size, upright)


# the air on him, in the skeleton's space: what his own motion makes since the last time, and the world's wind
func _blows() -> Vector3:
	var now := _sk.global_transform
	var air := now.basis.inverse() * _fig.cape_wind
	if _was_known and _since > 1e-5:
		var m := now.affine_inverse() * _was
		if m.origin.length() < 0.9:
			air += m.origin / _since             # the air a still world makes on somebody who moves
	else:
		_air = Vector3.ZERO
	_air = _air.lerp(air, 1.0 - exp(-_since * 4.0))
	_was = now
	_was_known = true
	_since = 0.0
	return _air


# the legs' points now, turned `back` to face as the cloth was bound; true if any counts. Near by a hanging leg does not: its cloth is the shader's
# to keep out (a standing robe, close on the legs, was thrown out by them). Farther off the shader is not told where the legs are, and they all do
func _legs_now(back: Quaternion) -> bool:
	var any := false
	var rise := 0.0
	for i in 2:
		var hip := _at[_legs[i * 3]].origin
		var knee := _at[_legs[i * 3 + 1]].origin
		var foot := _at[_legs[i * 3 + 2]].origin
		var thigh := (knee - hip).normalized()
		var shin := (foot - knee).normalized()
		rise += 1.0 + thigh.y
		# how far each part of the leg has come up from hanging (0 hanging, 1 level or past)
		var up := smoothstep(0.3, 0.75, 1.0 + thigh.y)
		var kicks := maxf(up, smoothstep(0.3, 0.75, 1.0 + shin.y))
		var q := i * POINTS
		_counts[q] = lerpf(up, 1.0, _far)
		kicks = lerpf(kicks, 1.0, _far)
		_counts[q + 1] = kicks
		_counts[q + 2] = kicks
		_counts[q + 3] = kicks
		if kicks <= 0.0:
			continue
		any = true
		var rt := _girth[i * 2]
		var rs := _girth[i * 2 + 1]
		_leg[q] = back * hip.lerp(knee, 0.5)
		_girths[q] = rt + 0.01
		_leg[q + 1] = back * knee
		_girths[q + 1] = maxf(rt, rs) + 0.04 * clampf(1.0 - thigh.dot(shin), 0.0, 1.0)         # (a bent knee stands out)
		_leg[q + 2] = back * knee.lerp(foot, 0.5)
		_girths[q + 2] = rs
		_leg[q + 3] = back * foot
		_girths[q + 3] = rs * 0.9
	_raised = rise > (RAISED.x if _raised else RAISED.y)
	return any


# the least that a line from `from` down a chain (`long` of it is left) is to be turned out by to pass outside the legs' points by their radii: less and
# less of that for one that it goes by on the side, or that lies past its end. `shins`: for those of the shins only. `on_him`: how much it settles onto
# the legs of somebody who lies under it (it comes in then until it lies on either, below 0)
func _clears(s: int, from: Vector3, long: float, shins: bool, on_him: float) -> float:
	var down := _down[s]
	var out := _out[s]
	var across := _axis[s] * (1.0 - on_him)
	var pad := _pad[s] * lerpf(1.0, FAR_PAD / LEG_PAD, _far) * (1.0 - on_him)
	var least := -SETTLES * on_him
	var clear := least
	var lies_on := -1
	for i in 2 * POINTS:
		var counts := _counts[i]
		if counts <= 0.0 or (shins and i % POINTS < 2):
			continue
		var r := _girths[i] + pad
		var rel := _leg[i] - from
		var aside := absf(rel.dot(across)) / r
		if aside >= ASIDE.y:
			continue
		var ko := rel.dot(out)
		if ko <= -r and on_him <= 0.0:
			continue                  # (on the body's other side)
		var kd := rel.dot(down)
		var rho := sqrt(kd * kd + ko * ko)
		if rho >= long + PAST.y * r:
			continue
		var turn := atan2(ko, kd) + asin(minf(sqrt(maxf(1.0 - aside * aside, 0.0)) * r / maxf(rho, 1e-4), 1.0))
		if turn <= clear:
			continue
		turn = least + (turn - least) * counts * (1.0 - smoothstep(ASIDE.x, ASIDE.y, aside)) * (1.0 - smoothstep(long - PAST.x * r, long + PAST.y * r, rho))
		if turn > clear:
			clear = turn
			lies_on = i
	if not shins:
		_knee = 0.0
		if lies_on >= 0 and lies_on % POINTS < 2:
			var k := lies_on - lies_on % POINTS + 1
			var to := _leg[k] - from
			_knee = Vector2(to.dot(down), to.dot(out)).length() + KNEE * (_girths[k] + pad)
	return minf(clear, lerpf(CLEAR_MAX, CLEAR_LOW, _low))


# how far a line from `from` down a chain, `long` of it, is turned out that falls straight down to the floor and lies along it as far as it is longer
func _floors(s: int, from: Vector3, long: float) -> float:
	var a := _down[s].dot(_up)
	var b := _out[s].dot(_up)
	var r := sqrt(a * a + b * b)
	if r < 0.3:
		return 0.0                # (it can not fall that way: a sleeper's side)
	var over := from.dot(_up) + _sk.position.y / _fig.size + SINKS
	return wrapf(atan2(b, a) - PI, -PI, PI) + acos(clampf(over / maxf(long * r, 1e-3), 0.0, 1.0))


## where a garment hangs, for the full step to go on from: for each of its chains the way to each of its points from its top, or nothing
func hangs(c: Dictionary) -> Array:
	var all := []
	var g := 0
	while g < _cloth.size() and not is_same(_cloth[g], c):
		g += 1
	if g == _cloth.size():
		return all
	_look(_turning)
	var face := _facing().get_rotation_quaternion()
	for s in range(_first[g], _first[g + 1]):
		var way := []
		if _rides[s] == 0:
			var q := face * _lean[s]
			way.append(Vector3.ZERO)
			for u in range(_under0[s], _under0[s + 1]):
				way.append((way[-1] as Vector3) + q * _sk.get_bone_pose_position(_under[u]))
				q = q * _sk.get_bone_pose_rotation(_under[u])
			way.append((way[-1] as Vector3) + q * _end[s])
		all.append(way)
	return all
