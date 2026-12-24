extends RefCounted
## A clip made here of a few poses, its joints turned by hand (character_lab.gd's moves for fighters), knows nothing of the floor: its feet
## hung as much as 10 cm over it in a lunge, stood on their edge, slid about under a man who swept with the other leg, and went through it.
## Here they are put down. A foot that stands keeps its place, flat, its heel up only by what the leg and the shin over it need. It goes from one
## place to the next through the air, and is nowhere in the floor. KCharTread does the same for the clips that come from elsewhere.
##
## tests/character/feet_elsewhere_test.gd holds them to it.

const KCharTread := preload("res://krator/character/kchar_tread.gd")

const KEYS := 60.0               # a second
const STEPS := 0.4               # seconds: a foot in the air for longer than this goes as the poses have it, else straight to its next place,
const LIFT := 0.035              # so many metres off the floor on its way,
const LANDS := 12.0              # and these degrees its heel is up as it leaves and its toes as it lands, when it goes ahead
const EASE := 0.1                # seconds from standing to the way the poses have it, and back
const LONG := 0.985              # of a leg's length: it is no straighter
const ANKLE := 38.0              # degrees: leant further over its foot than this, the shin takes the heel up with it
const HEEL_UP := 70.0            # and no heel goes further


## the figure the poses are for, as bones only, at rest: free it after use
static func rig(skel: Dictionary) -> Skeleton3D:
	var sk := Skeleton3D.new()
	for j: Dictionary in skel["joints"]:
		var b := sk.add_bone(String(j["name"]))
		sk.set_bone_parent(b, int(j["parent"]))
		sk.set_bone_rest(b, Transform3D(Basis(KChar._q(j["r"])), KChar._v(j["t"])))
	sk.reset_bone_poses()
	return sk


## how far the lower sole of a pose is over the floor, metres: `sk` holds the pose
static func over_floor(sk: Skeleton3D) -> float:
	var out := INF
	for side: String in ["Left", "Right"]:
		var f := sk.find_bone(side + "Foot")
		var rest := sk.get_bone_global_rest(f)
		var ball := sk.get_bone_global_rest(sk.find_bone(side + "ToeBase")).origin
		var now := sk.get_bone_global_pose(f)
		for p: Vector3 in [Vector3(rest.origin.x, 0.0, rest.origin.z - KCharTread.HEEL), Vector3(ball.x, 0.0, ball.z)]:
			out = minf(out, (now * (rest.affine_inverse() * p)).y)
	return out


## `a` with its feet put down, on the bones `sk`. `stands`: for "Left" and "Right" what the foot stands through, one after the other:
## [from, to, at, turns], the seconds, the moment whose pose has it in its place, and how much of the hips' turn it goes along with on its ball
static func put_down(a: Animation, sk: Skeleton3D, stands: Dictionary) -> Animation:
	_evenly(a)
	KCharTread._give_toes(a, sk)
	var legs := KCharTread._legs(a, sk, 1, true)
	if legs.is_empty():
		return a
	var hips := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	var n := a.track_get_key_count(hips)
	var dt := a.length / maxi(n - 1, 1)
	var back := sk.get_bone_global_rest(sk.find_bone("Hips")).basis.get_rotation_quaternion().inverse()
	var faces := PackedFloat32Array()            # which way the hips face, radians
	for k in n:
		faces.append(_heading((a.track_get_key_value(hips, k) as Quaternion) * back))
	for i in 2:
		var g: KCharTread.Leg = legs[i]
		KCharTread._knees(g)
		var on: Array = stands.get(["Left", "Right"][i], [])
		for k in n:
			var at := _foot_at(g, on, k, k * dt, dt, faces)
			var foot: Quaternion = at[1]
			var toes: Quaternion = at[2]
			var to: Vector3 = at[0]
			to.y = maxf(to.y, -_lowest(g, foot, toes))
			var turns := KCharTread.bend(g.hip[k], g.knee[k], g.ankle[k], to, at[3])
			var thigh: Quaternion = turns[0] * g.thigh[k]
			var shin: Quaternion = turns[1] * turns[0] * g.shin[k]
			var own := [(a.track_get_key_value(hips, k) as Quaternion).inverse() * thigh, thigh.inverse() * shin, shin.inverse() * foot * g.foot_rest,
				(foot * g.foot_rest).inverse() * toes * g.toes_rest]
			for t in 4:
				a.track_set_key_value(g.tracks[t], k, (own[t] as Quaternion).normalized())
	a.set_meta(KCharTread.MENDED, true)
	return a


# every track with a key at each moment, as the few it had went from one to the next
static func _evenly(a: Animation) -> void:
	var n := maxi(3, roundi(a.length * KEYS) + 1)
	for t in a.get_track_count():
		var place := a.track_get_type(t) == Animation.TYPE_POSITION_3D
		var keys := []
		for k in n:
			var at := a.length * k / (n - 1)
			keys.append(a.position_track_interpolate(t, at) if place else a.rotation_track_interpolate(t, at))
		for k in range(a.track_get_key_count(t) - 1, -1, -1):
			a.track_remove_key(t, k)
		a.track_set_interpolation_type(t, Animation.INTERPOLATION_LINEAR)
		for k in n:
			if place:
				a.position_track_insert_key(t, a.length * k / (n - 1), keys[k])
			else:
				a.rotation_track_insert_key(t, a.length * k / (n - 1), keys[k])


# where the ankle is at key `k`, how foot and toes are turned from rest, and which way the knee goes
static func _foot_at(g: KCharTread.Leg, on: Array, k: int, t: float, dt: float, faces: PackedFloat32Array) -> Array:
	var free := [g.ankle[k], g.foot[k], g.toes[k], g.bends[k]]
	var next := 0
	while next < on.size() and t > float(on[next][1]) + 0.5 * dt:
		next += 1
	if next < on.size() and t > float(on[next][0]) - 0.5 * dt:
		return _standing(g, on[next], k, dt, faces)
	var was := _standing(g, on[next - 1], roundi(float(on[next - 1][1]) / dt), dt, faces) if next > 0 else []
	var goes := _standing(g, on[next], roundi(float(on[next][0]) / dt), dt, faces) if next < on.size() else []
	if not was.is_empty() and not goes.is_empty() and float(on[next][0]) - float(on[next - 1][1]) < STEPS:
		return _stepping(g, was, goes, inverse_lerp(float(on[next - 1][1]), float(on[next][0]), t))
	var since := smoothstep(0.0, EASE, t - float(on[next - 1][1])) if not was.is_empty() else 1.0
	var left := smoothstep(0.0, EASE, float(on[next][0]) - t) if not goes.is_empty() else 1.0
	if since < 1.0:
		return _between(was, free, since)
	return _between(goes, free, left) if left < 1.0 else free


static func _between(from: Array, to: Array, by: float) -> Array:
	return [(from[0] as Vector3).lerp(to[0], by), (from[1] as Quaternion).slerp(to[1], by), (from[2] as Quaternion).slerp(to[2], by),
		(from[3] as Vector3).lerp(to[3], by).normalized()]


# a foot that stands through `on`, its ball in its place, its heel up as far as it has to be
static func _standing(g: KCharTread.Leg, on: Array, k: int, dt: float, faces: PackedFloat32Array) -> Array:
	var at := clampi(roundi(float(on[2]) / dt), 0, faces.size() - 1)
	k = clampi(k, 0, faces.size() - 1)
	var way := _heading(g.foot[at])
	if on.size() > 3:
		way += float(on[3]) * angle_difference(faces[at], faces[k])
	var ball := Vector3(g.toe[at].x, -g.under.y, g.toe[at].z)
	var up := 0.0
	if not _fits(g, k, ball, way, 0.0):
		var no := 0.0
		up = HEEL_UP
		for i in 8:
			var half := 0.5 * (no + up)
			if _fits(g, k, ball, way, half):
				up = half
			else:
				no = half
	return _placed(g, ball, way, -up, 0.0)


# whether the leg reaches the ankle over a heel `up` by so many degrees, and the shin does not lean too far over the foot
static func _fits(g: KCharTread.Leg, k: int, ball: Vector3, way: float, up: float) -> bool:
	var to: Vector3 = _placed(g, ball, way, -up, 0.0)[0]
	var ahead := Vector3(sin(way), 0.0, cos(way))
	var leg := to - g.hip[k]
	var long := leg.length()
	if long > (g.thigh_long + g.shin_long) * LONG:
		return false
	var along := (g.thigh_long * g.thigh_long - g.shin_long * g.shin_long + long * long) / (2.0 * long)
	var knee := g.hip[k] + leg / long * along + ahead.slide(leg / long).normalized() * sqrt(maxf(0.0, g.thigh_long * g.thigh_long - along * along))
	return rad_to_deg(atan2((knee - to).dot(ahead), (knee - to).y)) - up < ANKLE


# a foot with its toes' joint over `ball`, pointing `way`, its toes up by `pitch` degrees or its heel (less than none), `high` over the floor. The
# toes lie level under a heel that is up
static func _placed(g: KCharTread.Leg, ball: Vector3, way: float, pitch: float, high: float) -> Array:
	var turn := Quaternion(Vector3.UP, way)
	var foot := turn * Quaternion(Vector3.RIGHT, -deg_to_rad(pitch))
	var toes := foot if pitch > 0.0 else turn
	var to := ball - foot * g.joint
	to.y = high - _lowest(g, foot, toes)
	return [to, foot, toes, Vector3(sin(way), 0.0, cos(way))]


static func _stepping(g: KCharTread.Leg, was: Array, goes: Array, u: float) -> Array:
	var s := smoothstep(0.0, 1.0, u)
	var from: Vector3 = was[0] + (was[1] as Quaternion) * g.joint
	var to: Vector3 = goes[0] + (goes[1] as Quaternion) * g.joint
	var way := lerp_angle(_heading(was[1]), _heading(goes[1]), s)
	var ahead := signf((to - from).dot(Vector3(sin(way), 0.0, cos(way))))
	var pitch := lerpf(_pitch(was[1]), _pitch(goes[1]), s) - LANDS * sin(TAU * u) * ahead
	return _placed(g, from.lerp(to, s), way, pitch, LIFT * sin(PI * u))


# how far under the ankle the lowest of it is, the toes' ends with it
static func _lowest(g: KCharTread.Leg, foot: Quaternion, toes: Quaternion) -> float:
	return minf(g.lowest(foot, toes), (foot * g.joint).y + (toes * g.tip).y)


static func _heading(turn: Quaternion) -> float:
	var z := turn * Vector3.BACK
	return atan2(z.x, z.z)


static func _pitch(turn: Quaternion) -> float:
	return rad_to_deg(asin(clampf((turn * Vector3.BACK).y, -1.0, 1.0)))
