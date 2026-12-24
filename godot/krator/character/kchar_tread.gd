extends RefCounted
## How a clip's feet meet the floor, put right once as the clip is loaded (KCharFigure.clip_library), for everybody who plays it.
##
## The clips came onto this rig with the nose of each foot tilted down, by an angle that stays the same all through a clip: the
## retarget (core/charactermodels/tools/make_pieces.py) lays our ankle-to-ball line along the other rig's, which slopes 11 to 23
## degrees more. So people walked on their toes, the heel 5 to 9 cm off the floor through the whole step, and stood with the balls
## of their feet 4 to 6 cm under it.
##
## A walk (WALKS): each sole is turned flat by what it is out by in the middle of its own step. The foot then comes down on its heel
## with the toes up, lies flat, and its heel comes up late in the step, over toes that stay on the floor. The hips come down by what
## the legs need to reach that, going up and down no further than before, and thigh and shin are solved again with the knee in the
## clip's own plane. Where a foot stands, front to back, is the clip's, so the clip's own speed is too (kchar_stride.gd).
## A clip that stands (STANDS): each foot is turned flat by one angle, and the hips lifted or let down by one height, for the whole
## clip. `idle` itself and what is made from it are left as they are: within 1 to 3 cm of the floor.
##
## tests/character/walker_feet_test.gd holds both to it, on every body.

const WALKS := ["walk", "walk_formal", "walk_carry", "crouch_walk"]
const STANDS := ["idle_1", "idle_3", "idle_4", "idle_5", "idle_6", "idle_7", "idle_8", "idle_9", "idle_10", "idle_11", "idle_12", "idle_13",
	"idle_15"]                   # (idle_14 kicks)

const HEEL := 0.045              # metres: the heel meets the floor this far behind the ankle,
const TOES := 0.055              # and the toes end this far ahead of their joint
const UP := 30.0                 # degrees: the toes come up no further than this (the captured walk of krator/hero lands at 30)
# how far through its step a foot is, and the most its heel may be up by then, in degrees: a little sooner than the captured walk's
const LATE := [[0.0, 0.0], [0.5, 0.0], [0.65, 3.0], [0.75, 8.0], [0.85, 18.0], [0.95, 36.0], [1.0, 60.0]]
const ANKLE := 38.0              # degrees: leant further forward over its foot than this, the shin takes the heel up with it
const REACH := 0.995             # of a leg's length: it is never quite straight,
const BENT := 0.98               # nor, from here on, straighter than the clip ever has it
const NEAR := 0.02               # metres over the lowest a foot gets: near the floor
const HIGH := 0.045              # and no foot comes down from over this
const CLEAR := 0.035             # metres: a foot swinging through is this far off the floor, or as far as the clip has it,
const BRUSH := 0.01              # but never less than this
const HOLDS := 0.45              # a foot is down while some point of its sole goes over the ground at less than this, of the walk's own speed
const TURNS := 45.0              # degrees a second: and lies still while it turns less
const ALIKE := 2.5               # degrees either side of its flattest that count as flat
const SETTLE := 0.05             # seconds: how smoothly the hips come down,
const EASE := 0.1                # and over how long a foot goes from the clip's way through the air to the floor, and back
const MENDED := "treads"         # the mark on a clip that has been put right


## clip `nm`, its feet put right if it is one of these or made on the legs of one (clips.json derive.from)
static func mend(nm: String, a: Animation, sk: Skeleton3D, clip_data: Dictionary) -> Animation:
	var legs_of := nm
	var from: Variant = ((clip_data.get(nm, {}) as Dictionary).get("derive", {}) as Dictionary).get("from")
	if from is String:
		legs_of = from
	if legs_of in WALKS and _walk(a, sk) or legs_of in STANDS and _stand(a, sk):
		a.set_meta(MENDED, true)             # (KCharFigure keeps these feet where they are put, whatever its legs and posture)
	return a


# a leg through a clip: its joints and how its bones are turned, key by key, in the skeleton's space
class Leg:
	var tracks: PackedInt32Array             # the turns of thigh, shin, foot and toes
	var thigh_long: float
	var shin_long: float
	var foot_rest: Quaternion
	var toes_rest: Quaternion
	# on the sole at rest: under the heel and under the ball, and the toes' joint, from the ankle; under that joint and at the toes' end, from it
	var heel: Vector3
	var ball: Vector3
	var joint: Vector3
	var under: Vector3
	var tip: Vector3
	var hip: PackedVector3Array
	var knee: PackedVector3Array
	var ankle: PackedVector3Array
	var toe: PackedVector3Array              # the toes' joint
	var thigh: Array[Quaternion] = []
	var shin: Array[Quaternion] = []
	var foot: Array[Quaternion] = []         # these two from rest
	var toes: Array[Quaternion] = []
	var ahead: PackedVector3Array            # level, the way the foot points
	var pitch: PackedFloat32Array            # degrees the toes are up
	var share: PackedFloat32Array            # how far through its step it is, 0 to 1; -1 in the air
	var bears: PackedFloat32Array            # 1 while the foot is set down on the floor, 0 while it goes as the clip has it
	var glide: PackedFloat32Array            # how fast the stillest point of the sole goes over the ground, of the walk's own speed
	var clear: PackedFloat32Array            # how far off the floor the sole is to be at least
	var reach := 0.0                         # the longest the leg is to be, hip to ankle, metres
	var stood := 0.0                         # how high over the floor the clip has the sole, once it is flat
	var on := 0.0                            # how far ahead of there the foot is set down, metres
	var to: PackedVector3Array               # where the ankle is to be, key by key, if somebody has settled that already (kchar_laden.gd)

	# how far under the ankle the sole's lowest point is (the toes' end apart)
	func lowest(f: Quaternion, t: Quaternion) -> float:
		return minf(minf((f * heel).y, (f * ball).y), (f * joint).y + (t * under).y)

	# the ankle of the foot set down at key k: turned about its heel with the toes up, about the toes' joint with the heel up
	func set_down(k: int, f: Quaternion, t: Quaternion, up: float) -> Vector3:
		var at := toe[k] - f * joint
		if up > 0.0:
			at = toe[k] - ahead[k] * (Vector2(joint.x, joint.z).length() + HEEL) - f * heel
		at += ahead[k] * on
		at.y = -lowest(f, t)
		return at

	# how much too high the hip is at key k for the leg to reach that
	func short(k: int, f: Quaternion, t: Quaternion, up: float) -> float:
		var to := hip[k] - set_down(k, f, t, up)
		return to.y - sqrt(maxf(0.0, reach * reach - to.x * to.x - to.z * to.z))


# both legs read at every `each`-th key, the last left out (a loop's last key is its first again); [] where the clip lacks a track
static func _legs(a: Animation, sk: Skeleton3D, each := 1) -> Array[Leg]:
	var out: Array[Leg] = []
	var hips := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	if hips < 0 or place < 0:
		return []
	for side: String in ["Left", "Right"]:
		var g := Leg.new()
		var bones := PackedInt32Array()
		for b: String in ["UpLeg", "Leg", "Foot", "ToeBase"]:
			bones.append(sk.find_bone(side + b))
			g.tracks.append(a.find_track(NodePath("Skeleton3D:" + side + b), Animation.TYPE_ROTATION_3D))
			if g.tracks[-1] < 0 or a.track_get_key_count(g.tracks[-1]) != a.track_get_key_count(place) or a.track_get_key_count(hips) != a.track_get_key_count(place):
				return []
		var to_thigh := sk.get_bone_rest(bones[0]).origin
		var to_knee := sk.get_bone_rest(bones[1]).origin
		var to_ankle := sk.get_bone_rest(bones[2]).origin
		var to_toe := sk.get_bone_rest(bones[3]).origin
		g.thigh_long = to_knee.length()
		g.shin_long = to_ankle.length()
		var f := sk.get_bone_global_rest(bones[2])
		var t := sk.get_bone_global_rest(bones[3])
		g.foot_rest = f.basis.get_rotation_quaternion()
		g.toes_rest = t.basis.get_rotation_quaternion()
		g.heel = Vector3(0.0, -f.origin.y, -HEEL)
		g.ball = Vector3(t.origin.x, 0.0, t.origin.z) - f.origin
		g.joint = t.origin - f.origin
		g.under = Vector3(0.0, -t.origin.y, 0.0)
		g.tip = Vector3(0.0, -t.origin.y, TOES)
		var foot_back := g.foot_rest.inverse()
		var toes_back := g.toes_rest.inverse()
		for k in range(0, a.track_get_key_count(place) - 1, each):
			var q: Quaternion = a.track_get_key_value(hips, k)
			var at: Vector3 = a.track_get_key_value(place, k) + q * to_thigh
			g.hip.append(at)
			q = q * (a.track_get_key_value(g.tracks[0], k) as Quaternion)
			g.thigh.append(q)
			at += q * to_knee
			g.knee.append(at)
			q = q * (a.track_get_key_value(g.tracks[1], k) as Quaternion)
			g.shin.append(q)
			at += q * to_ankle
			g.ankle.append(at)
			q = q * (a.track_get_key_value(g.tracks[2], k) as Quaternion)
			g.foot.append(q * foot_back)
			at += q * to_toe
			g.toe.append(at)
			q = q * (a.track_get_key_value(g.tracks[3], k) as Quaternion)
			g.toes.append(q * toes_back)
			g.reach = maxf(g.reach, g.hip[-1].distance_to(g.ankle[-1]))
		g.reach = clampf(g.reach, (g.thigh_long + g.shin_long) * BENT, (g.thigh_long + g.shin_long) * REACH)
		out.append(g)
	return out


# level, the way a foot turned so from rest points
static func _ahead(turn: Quaternion) -> Vector3:
	return (turn * Vector3.RIGHT).cross(Vector3.UP).normalized()


static func _pitch(turn: Quaternion) -> float:
	var f := turn * Vector3.BACK
	return rad_to_deg(atan2(f.y, f.dot(_ahead(turn))))


static func _middle(of: Array) -> float:
	of.sort()
	return of[of.size() / 2]


# the turn that lays flat the sole that these `turns` from rest leave tilted, on average
static func _flat(turns: Array[Quaternion]) -> Quaternion:
	var up := Vector3.ZERO
	for q: Quaternion in turns:
		up += q.inverse() * Vector3.UP
	return Quaternion(Vector3.UP, up.normalized())


static func _stand(a: Animation, sk: Skeleton3D) -> bool:
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	if place < 0:
		return false
	var legs := _legs(a, sk, maxi(1, a.track_get_key_count(place) / 40))
	if legs.is_empty():
		return false
	var lift := 0.0
	var turn: Array[Quaternion] = []
	for g in legs:
		var n := g.foot.size()
		var low := []
		var pitch := []
		for k in n:
			low.append(g.ankle[k].y + minf((g.foot[k] * g.heel).y, (g.foot[k] * g.ball).y))
			pitch.append(_pitch(g.foot[k]))
		var lies := _middle(low.duplicate())
		var tilt := _middle(pitch.duplicate())
		var foot: Array[Quaternion] = []
		var toes: Array[Quaternion] = []
		for k in n:
			if low[k] > lies + NEAR * 2.0:
				return false                     # (a foot is lifted: this is no clip that only stands)
			if absf(pitch[k] - tilt) < ALIKE * 2.0:
				foot.append(g.foot[k])
				toes.append(g.toes[k])
		turn.append(_flat(foot))
		turn.append(_flat(toes))
		var sole := []
		for k in n:
			sole.append(g.ankle[k].y + g.lowest(g.foot[k] * turn[-2], g.toes[k] * turn[-1]))
		lift -= _middle(sole) / legs.size()
	for i in legs.size():
		var g := legs[i]
		# (a turn from rest, taken into the bone's own space)
		var foot := g.foot_rest.inverse() * turn[i * 2] * g.foot_rest
		var toes := g.toes_rest.inverse() * turn[i * 2 + 1] * g.toes_rest
		for k in a.track_get_key_count(place):
			a.track_set_key_value(g.tracks[2], k, (a.track_get_key_value(g.tracks[2], k) as Quaternion) * foot)
			a.track_set_key_value(g.tracks[3], k, foot.inverse() * (a.track_get_key_value(g.tracks[3], k) as Quaternion) * toes)
	for k in a.track_get_key_count(place):
		a.track_set_key_value(place, k, (a.track_get_key_value(place, k) as Vector3) + Vector3(0.0, lift, 0.0))
	return true


static func _walk(a: Animation, sk: Skeleton3D) -> bool:
	var legs := _legs(a, sk)
	if legs.is_empty():
		return false
	var n := legs[0].hip.size()
	var dt := a.length / n
	# the ground's own speed under a walk in place: a foot near the floor goes back with it
	var gx := []
	var gz := []
	var lows: Array[PackedFloat32Array] = []
	for g in legs:
		var low := PackedFloat32Array()
		var least := INF
		for k in n:
			low.append(g.ankle[k].y + minf((g.foot[k] * g.heel).y, (g.foot[k] * g.ball).y))
			least = minf(least, low[k])
		for k in n:
			if low[k] < least + NEAR:
				var v := (g.toe[(k + 1) % n] - g.toe[k - 1]) / (2.0 * dt)
				gx.append(v.x)
				gz.append(v.z)
		lows.append(low)
	var ground := Vector3(_middle(gx), 0.0, _middle(gz))
	if ground.length() < 0.1:
		return false
	for i in 2:
		_tread(legs[i], lows[i], ground, dt)
	var high := (legs[0].stood + legs[1].stood) / 2.0     # how much too high the clip stands for a flat foot
	for g in legs:
		_let_up(g, maxf(high, 0.0))
	# the hips let down as far as the legs that bear need, as smoothly as they can be
	var least := minf(0.0, high)
	var drop := PackedFloat32Array()
	drop.resize(n)
	drop.fill(least)
	var need := drop.duplicate()
	for g in legs:
		for k in n:
			if g.bears[k] > 0.0:
				need[k] = maxf(need[k], g.short(k, g.foot[k], g.toes[k], g.pitch[k]) * g.bears[k])
	for i in 3:
		var more := PackedFloat32Array()
		for k in n:
			more.append(maxf(maxf(need[k] - drop[k], need[k - 1] - drop[k - 1]), need[(k + 1) % n] - drop[(k + 1) % n]))
			if i > 0:
				more[k] = maxf(more[k], 0.0)
		more = _smooth(more, maxf(SETTLE / dt, 0.5))
		for k in n:
			drop[k] += more[k]
	# and up and down no further than the clip has them: lower between the steps, sooner than a dip at each
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var was := []
	var now := []
	for k in n:
		was.append((a.track_get_key_value(place, k) as Vector3).y)
		now.append(was[k] - drop[k])
	var less: float = (was.max() - was.min()) / maxf(now.max() - now.min(), 0.001)
	if less < 1.0:
		for k in n:
			drop[k] = was[k] - lerpf(now.min(), now[k], less)
	_solve(a, legs, drop)
	return true


# where in its steps a foot is, and the sole's turn and the toes' through each
static func _tread(g: Leg, low: PackedFloat32Array, ground: Vector3, dt: float) -> void:
	var n := low.size()
	var pace := ground.length()
	var back := PackedFloat32Array()         # how fast the ball goes back with the ground
	for k in n:
		var heel := (g.ankle[(k + 1) % n] + g.foot[(k + 1) % n] * g.heel - g.ankle[k - 1] - g.foot[k - 1] * g.heel) / (2.0 * dt)
		var ball := (g.toe[(k + 1) % n] - g.toe[k - 1]) / (2.0 * dt)
		g.glide.append(minf((heel - ground).length(), (ball - ground).length()) / pace)
		back.append(ball.dot(ground) / (pace * pace))
	# the sole as it lies flat: the most toes-up the foot is while it is down and still, and all that is like it
	var least := INF
	for k in n:
		least = minf(least, low[k])
	var tilt := -INF
	for k in n:
		var turns := maxf(g.foot[k - 1].angle_to(g.foot[k]), g.foot[k].angle_to(g.foot[(k + 1) % n])) / dt
		if low[k] < least + NEAR and g.glide[k] < HOLDS and rad_to_deg(turns) < TURNS:
			tilt = maxf(tilt, _pitch(g.foot[k]))
	var foot: Array[Quaternion] = []
	var toes: Array[Quaternion] = []
	var flat := PackedInt32Array()
	for k in n:
		if low[k] < least + NEAR and absf(_pitch(g.foot[k]) - tilt) < ALIKE:
			flat.append(k)
			foot.append(g.foot[k])
			toes.append(g.toes[k])
	g.bears.resize(n)
	g.pitch.resize(n)
	g.share.resize(n)
	g.share.fill(-1.0)
	if flat.is_empty():
		return
	var foot_flat := _flat(foot)
	var toes_flat := _flat(toes)
	var lies := []                           # over those keys: how high the clip's own sole is, and how high it is once flat
	var stands := []
	var sole := PackedFloat32Array()
	for k in n:
		g.foot[k] = g.foot[k] * foot_flat
		g.toes[k] = g.toes[k] * toes_flat
		g.ahead.append(_ahead(g.foot[k]))
		sole.append(g.ankle[k].y + g.lowest(g.foot[k], g.toes[k]))
	for k in flat:
		lies.append(low[k])
		stands.append(sole[k])
	g.stood = _middle(stands)
	var own := _middle(lies)
	# the steps: [first key, how many]. A foot is down while some point of its sole stands still on the ground, or while it is near the
	# floor and goes back with it; a break of a key or two is none, and what is over in an eighth of a second is no step
	var steps: Array[PackedInt32Array] = []
	var down := func(k: int) -> bool: return g.glide[k % n] < HOLDS or (low[k % n] - own < NEAR and back[k % n] > 0.25)
	var broken := -1
	for k in n:
		if not down.call(k) and not down.call(k + 1) and not down.call(k + 2):
			broken = k
			break
	if broken < 0:
		return
	var k0 := broken + 3
	while k0 < broken + n:
		if not down.call(k0):
			k0 += 1
			continue
		var k1 := k0 + 1
		while down.call(k1) or ((down.call(k1 + 1) or down.call(k1 + 2)) and k1 + 2 < broken + n):
			k1 += 1
		while k0 < k1 and low[k0 % n] - own > HIGH:
			k0 += 1
		if (k1 - k0) * dt > 0.12:
			steps.append(PackedInt32Array([k0 % n, k1 - k0]))
		k0 = k1 + 1
	var ease := dt / EASE
	for s in steps:
		for j in s[1]:
			g.share[(s[0] + j) % n] = (j + 0.5) / s[1]
			g.bears[(s[0] + j) % n] = 1.0
		var j := 1
		while j * ease < 1.0:                    # coming down to it
			var k := posmod(s[0] - j, n)
			g.bears[k] = maxf(g.bears[k], minf(1.0 - j * ease, 1.0 - smoothstep(0.003, 0.03, sole[k] - g.stood)))
			j += 1
		var held := 1.0
		var gone := false
		j = s[1] / 2
		while held > 0.0 or j < s[1]:            # and let go when the clip's own foot goes, half a key ahead: up, and from its place
			var k := (s[0] + j) % n
			var k2 := (k + 1) % n
			var goes := minf(smoothstep(0.012, 0.045, (low[k] + low[k2]) / 2.0 - own), smoothstep(0.1, 0.8, (g.glide[k] + g.glide[k2]) / 2.0))
			gone = gone or goes >= 1.0 or j > s[1] + 1
			held = maxf(held - ease, 0.0 if gone else minf(held, 1.0 - goes))
			held = maxf(held, 0.0)
			g.bears[k] = held if j < s[1] else maxf(g.bears[k], held)
			j += 1
	for k in n:
		# off the floor through the air, and while it still goes forward as it comes down
		g.clear.append(clampf(low[k] - own, BRUSH, CLEAR) * maxf(1.0 - g.bears[k], smoothstep(HOLDS, 2.0, g.glide[k])))
		var p := _pitch(g.foot[k])
		var want := p if p < UP / 2.0 else UP / 2.0 * (2.0 - exp(1.0 - p / (UP / 2.0)))
		if g.share[k] >= 0.0 and want < 0.0:
			var i := 0
			while LATE[i + 1][0] < g.share[k] and i + 2 < LATE.size():
				i += 1
			var late := remap(g.share[k], LATE[i][0], LATE[i + 1][0], LATE[i][1], LATE[i + 1][1])
			var shin := (g.knee[k] - g.ankle[k]).normalized()
			want = maxf(want, minf(-late, ANKLE - rad_to_deg(atan2(shin.dot(g.ahead[k]), shin.y))))
		var up := Quaternion((g.foot[k] * Vector3.RIGHT).normalized(), deg_to_rad(p - want))
		g.pitch[k] = want
		g.foot[k] = up * g.foot[k]
		g.toes[k] = up * g.toes[k]
		# the toes flat on the floor under a heel that is up
		var press := g.bears[k] * clampf(1.0 - want / 3.0, 0.0, 1.0)
		if press > 0.0:
			g.toes[k] = Quaternion().slerp(Quaternion(g.toes[k] * Vector3.UP, Vector3.UP), press) * g.toes[k]
	# turned flat about the ball's place the ankle goes back a little, about the ankle's the ball goes on: half way between the two
	var ahead := 0.0
	for k in flat:
		ahead += (g.ankle[k] - g.set_down(k, g.foot[k], g.toes[k], g.pitch[k])).dot(g.ahead[k])
	g.on = ahead * 0.5 / flat.size()


# late in a step the heel comes up as far as it takes the leg to reach, before the hips have to come down more than `high`
static func _let_up(g: Leg, high: float) -> void:
	var n := g.hip.size()
	var more := PackedFloat32Array()
	more.resize(n)
	var any := false
	for k in n:
		if g.bears[k] <= 0.0 or g.share[k] < 0.5 or g.pitch[k] > 2.0 or g.short(k, g.foot[k], g.toes[k], g.pitch[k]) <= high:
			continue
		var side := (g.foot[k] * Vector3.RIGHT).normalized()
		var lo := 0.0
		var hi := 12.0
		for i in 6:
			var mid := (lo + hi) / 2.0
			if g.short(k, Quaternion(side, deg_to_rad(mid)) * g.foot[k], g.toes[k], g.pitch[k] - mid) > high:
				lo = mid
			else:
				hi = mid
		more[k] = hi * g.bears[k]
		any = true
	if not any:
		return
	more = _smooth(more, 1.0)
	for k in n:
		g.pitch[k] -= more[k]
		g.foot[k] = Quaternion((g.foot[k] * Vector3.RIGHT).normalized(), deg_to_rad(more[k])) * g.foot[k]


static func _smooth(x: PackedFloat32Array, keys: float) -> PackedFloat32Array:
	var n := x.size()
	var wide := ceili(3.0 * keys)
	var weigh := PackedFloat32Array()
	var all := 0.0
	for j in range(-wide, wide + 1):
		weigh.append(exp(-0.5 * j * j / (keys * keys)))
		all += weigh[-1]
	var out := PackedFloat32Array()
	for k in n:
		var sum := 0.0
		for j in weigh.size():
			sum += weigh[j] * x[posmod(k + j - wide, n)]
		out.append(sum / all)
	return out


# the hips let down by `drop` and each leg solved again to its foot, written into the clip
static func _solve(a: Animation, legs: Array[Leg], drop: PackedFloat32Array) -> void:
	var n := drop.size()
	var hips := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	for k in n:
		var down := Vector3(0.0, -drop[k], 0.0)
		var hip_turn: Quaternion = a.track_get_key_value(hips, k)
		var at: Vector3 = a.track_get_key_value(place, k)
		for g in legs:
			var hip := g.hip[k] + down
			var knee := g.knee[k] + down
			var ankle := g.ankle[k] + down
			var to: Vector3
			if g.to.is_empty():
				to = ankle.lerp(g.set_down(k, g.foot[k], g.toes[k], g.pitch[k]), g.bears[k])
				to.y = maxf(to.y, g.clear[k] - g.lowest(g.foot[k], g.toes[k]))
			else:
				to = g.to[k]
			var long := clampf(hip.distance_to(to), absf(g.thigh_long - g.shin_long) + 0.001, (g.thigh_long + g.shin_long) * 0.9985)
			var way := (to - hip).normalized()
			to = hip + way * long
			var bend := (knee - hip).slide(way).normalized()
			var along := (g.thigh_long * g.thigh_long - g.shin_long * g.shin_long + long * long) / (2.0 * long)
			var knee_to := hip + way * along + bend * sqrt(maxf(0.0, g.thigh_long * g.thigh_long - along * along))
			var turn := Quaternion((knee - hip).normalized(), (knee_to - hip).normalized())
			var thigh := turn * g.thigh[k]
			var shin := Quaternion((turn * (ankle - knee)).normalized(), (to - knee_to).normalized()) * turn * g.shin[k]
			# and the toes' ends with it
			var toes := g.toes[k]
			var end := toes * g.tip
			var up := g.clear[k] - to.y - (g.foot[k] * g.joint).y
			if end.y < up:
				var ahead := end.slide(Vector3.UP)
				ahead = ahead.normalized() if ahead.length() > 0.01 else g.ahead[k]
				toes = Quaternion(end.normalized(), (ahead * sqrt(maxf(0.0, end.length_squared() - up * up)) + Vector3.UP * up).normalized()) * toes
			var foot := g.foot[k] * g.foot_rest
			var turns := [hip_turn.inverse() * thigh, thigh.inverse() * shin, shin.inverse() * foot, foot.inverse() * toes * g.toes_rest]
			for i in 4:
				a.track_set_key_value(g.tracks[i], k, (turns[i] as Quaternion).normalized())
				if k == 0:                           # (and the last key is the first again)
					a.track_set_key_value(g.tracks[i], n, (turns[i] as Quaternion).normalized())
		a.track_set_key_value(place, k, at + down)
	var last: Vector3 = a.track_get_key_value(place, n)
	last.y = (a.track_get_key_value(place, 0) as Vector3).y
	a.track_set_key_value(place, n, last)
