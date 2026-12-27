extends RefCounted
## How one goes up and down a stair: a foot on every tread. A walk is made for the level: over a stair its feet went into the
## treads before it and hung over those behind, and slid across them, for the clip's stride is not the stair's. So on a stair
## the walk goes by the treads, not by the clock: it is as far on as its node is, one tread a step, whatever its pace; each
## foot comes down in the middle of a tread, stays there until it leaves for the one after the next, and clears the edges on
## its way; the hips come down once a step, as far as the lower leg needs where it is at its longest, and are on their way
## there before it is (`_ride`); the knees bend for the rest. On a smooth slope it is the same, but that it takes the steps it
## would on the level, the shorter the steeper it is, and its feet turn with the ground; and one who stands on a stair, or goes
## across it, has both feet on the tread it is on. No rays, nothing felt for: the host says what is there (KCharFigure.climbs),
## and the light step does it at any range. What it does comes over the clip's pose (`_has`), so that it goes from the one to the
## other in no time and no jump.

const LIP := 0.09               # metres a tread reaches out over the one below it (as the builders draw them)
const STANDS := 0.54            # a foot stands from so much of a step before the hips are over it to as much after
const LIFTS := 0.27             # of its way through the air a foot at a tread's height needs so much to be up over the next edge
const LIFTS_TWO := 0.13         # the same where it takes two treads at once: the edge of the one between is right before its toes
const BACK := 0.05              # metres: and going up its feet are so much nearer the edge of their own, which is no deeper than they are long (and down, where the host says "heels": the riser behind is as near)
const CATCH := 0.15             # seconds its own walk takes to fall in with the treads'
const LETS := 0.12              # and what it did before (it came on the stair, stopped on it, left it) is let go of in
const REACH := 0.995            # of a leg's length it stretches to at most
const LOWER := 0.3              # the body is so much of a tread's height further down the stair than its feet: over the lower one
const SHORT := 0.5              # up or down a slope a step is so much shorter, times its angle's sine
const STEP := 0.8               # and no walk's own is under so much of a leg's length (one with a load takes short ones, and slides)
const LEANS := 0.3              # and leans into the slope by so much of it, going up
const STAYS := 0.35             # of what the hips come down, so much they stay down between two steps
const PARTS := 12               # a step is looked at in so many parts for that
const SINKS := 1.0              # metres a second at most by which they come down further where a leg still falls short (a stair's end)
const HALF := 0.13              # half a foot's length
const ROOM := 0.2               # one who stands on a tread has so much of it before the middle of its feet, and behind
const FAST := 3.0               # metres a second: a clock that runs faster than people do, and no steps are to be seen
const RUNG_OUT := 0.16          # metres a foot comes back from the rungs on its way up past them
const RUNG_WIDE := 0.10         # and stands out from the middle of the ladder
const STEEP := 0.8              # a tread higher than so much of its leg is not to be stepped up (a small child on a great stair)

static var _paces := {}         # "body|clip" -> {long, at: the moments a foot passes under the hips, left: whether the first is the left, leg: how long one is, step: how far one goes, parts: [left, right: [hip joint, ankle, ball, the lowest of the sole] in each part of each step]}
static var _rides := {}         # "body|clip|stair or slope|size" -> (how far the hips come down, where in a step they are lowest)

var _of := ""                   # the clip it walks in
var _count := 0                 # so many steps the clip's walk is ahead of the stair's
var _off := 0.0                 # and so much of one, still to be caught up
var _at := 0.0                  # where in the walk it is, in steps
var _was := Vector3.INF         # and where its node was
var _gone := 0.0                # how far that has gone, seen from above
var _deep := 1.0                # how long its steps on a slope are, and how steep that is the way it faces
var _steep := 0.0
var _ride_on := Vector2.ZERO    # its hips on this stair or slope (_ride)
var _how := ""                  # what it does: "" the clip's own pose, "stand", "slope" (that pose, turned), "strides", "steps" and on what
var _put_how := ""              # as the last pose had it
var _sunk := 0.0                # how far down its hips are for a leg that fell short
var _sole := []                 # the ends of its soles (_soles)
var _leg := 0.0                 # how long its leg is, hip to ankle
# over the clip's pose, in the skeleton's own measure: how far off it stands, how far its soles are turned up, how far it
# leans, and how far its left foot and its right are from where the clip has them; and what is left of that from before
var _has := [Vector3.ZERO, 0.0, 0.0, Vector3.ZERO, Vector3.ZERO]
var _rest := [Vector3.ZERO, 0.0, 0.0, Vector3.ZERO, Vector3.ZERO]


## how much further the clip goes in this step
func pace(fig: KCharFigure, dt: float) -> float:
	var on := fig.climbs
	var free := fig._loco_advance(dt)
	var was := _how
	_how = _what(fig, on, dt)
	if _how == "rungs":
		# (as its own ladder clip goes, where a foot is highest at two thirds of it; the other way for one who goes down)
		var long := fig.player.current_animation_length
		return maxf(0.0, wrapf((0.66 + 0.5 * absf(float(on["q"]) - 0.5)) * long - fig.player.current_animation_position, -0.5 * long, 0.5 * long)) if fig.player.current_animation != "" else free
	if not _how.begins_with("st") or _how.begins_with("stand"):
		return free
	var w := _walk(fig)
	var now: float = fig.player.current_animation_position
	var anew := _how != was or _of != fig._clip
	_of = fig._clip
	if _how == "strides":
		_steep = atan(on["slope"]) * _way(fig, on).z
		_deep = w["step"] * _leg / w["leg"] * _big(fig) * (1.0 - SHORT * absf(sin(_steep)))
		_at = _steps(w, now) if anew else _at + _gone / _deep
		var ride := _ride_slope(fig, w)
		_ride_on = ride if anew else _ride_on.lerp(ride, 1.0 - exp(-dt / CATCH))
	else:
		var there: float = on["up"] * ((on["at"] + _low(on) + LIP) / on["deep"] - 0.5)
		if anew:
			var of_clip := _steps(w, now)
			_count = roundi(of_clip - there)
			_off = of_clip - there - _count
			_ride_on = _ride_stair(fig, w, on)
		_off *= exp(-dt / CATCH)
		_at = there + _count + _off
	return maxf(0.0, wrapf(_time(w, _at) - now, -w["long"] * 0.5, w["long"] * 0.5))


func _what(fig: KCharFigure, on: Dictionary, dt: float) -> String:
	if on.is_empty():
		_was = Vector3.INF
		return ""
	var here := fig.global_position if fig.is_inside_tree() else fig.position
	_gone = Vector2(here.x - _was.x, here.z - _was.z).length() if _was.is_finite() else 0.0
	_was = here
	if on.has("rungs"):
		return "rungs"
	if on.get("up", 1) == 0:
		return "stand %d" % floori((on["at"] + LIP) / on["deep"])
	if _leg == 0.0:
		_leg = _long(fig)
	if _gone > FAST * dt or _walk(fig).is_empty():
		return "slope"
	if on.has("slope"):
		return "strides"
	return "steps %d %d %.3f" % [on["up"], on["treads"], on["high"]] if on["high"] < STEEP * _leg * _big(fig) else "slope"


## whether nothing is left of it, and the clip's pose is its own again
func over() -> bool:
	return _how == "" and (_has[0] as Vector3).length() + (_has[3] as Vector3).length() + (_has[4] as Vector3).length() + _sunk < 0.003 and absf(_has[1]) + absf(_has[2]) < 0.005


## the legs, on the clip's pose
func put(fig: KCharFigure, dt: float) -> void:
	var sk := fig.skeleton
	var big := _big(fig)
	var feet := [sk.get_bone_global_pose(_legs(fig, 0)[2]), sk.get_bone_global_pose(_legs(fig, 1)[2])]
	var want := _wanted(fig, feet, big)
	if _how != _put_how:
		_put_how = _how
		for i in 5:
			_rest[i] = _has[i] - want[i]
	else:
		var left := exp(-dt / LETS)
		for i in 5:
			_rest[i] *= left
	for i in 5:
		_has[i] = want[i] + _rest[i]
	var off: Vector3 = _has[0]
	var tilt: float = _has[1]
	var hip := sk.get_bone_global_pose(fig._hips)
	var turn := hip.basis.get_rotation_quaternion()
	var down := 0.0
	if _sunk > 1e-3 or absf(tilt) > 1e-3 or off.distance_to(_has[3]) + off.distance_to(_has[4]) > 1e-3:
		var legs := []
		for s in 2:
			var L: Array = _legs(fig, s)
			var H: Vector3 = sk.get_bone_global_pose(L[0]).origin
			var K := sk.get_bone_global_pose(L[1])
			var F: Transform3D = feet[s]
			var to: Vector3 = F.origin + (_has[3 + s] as Vector3) - off
			var l1 := K.origin.distance_to(H)
			var l2 := F.origin.distance_to(K.origin)
			var far := Vector2(to.x - H.x, to.z - H.z).length()
			var most := (l1 + l2) * REACH
			down = maxf(down, H.y - to.y - sqrt(maxf(0.0, most * most - far * far)))
			legs.append([L, H, K, F, to, l1, l2])
		down = move_toward(_sunk, down, SINKS * dt / big)
		for leg: Array in legs:
			_bend(sk, turn, leg, down, tilt)
	_sunk = down
	sk.set_bone_pose_position(fig._hips, sk.get_bone_pose_position(fig._hips) + off - Vector3(0.0, down, 0.0))
	if absf(_has[2]) > 1e-3:
		var b := sk.find_bone("Spine")
		var q := turn.inverse() * Quaternion(Vector3.RIGHT, _has[2]) * turn
		sk.set_bone_pose_rotation(b, (q * sk.get_bone_pose_rotation(b)).normalized())


## what is wanted of it over the clip's pose, here and now (as `_has`)
func _wanted(fig: KCharFigure, feet: Array, big: float) -> Array:
	var on := fig.climbs
	var out := [Vector3.ZERO, 0.0, 0.0, Vector3.ZERO, Vector3.ZERO]
	if _how == "":
		return out
	var sk := fig.skeleton
	var floor_y := -sk.position.y / fig.size
	if _how == "strides":
		var w := _walk(fig)
		for s in 2:
			var F: Transform3D = feet[s]
			out[3 + s] = _foot_on_slope(w, s, _at, _deep / big, _steep, F.origin, sk.get_bone_global_pose(_legs(fig, s)[3]).origin, floor_y)
		out[0] = Vector3(0.0, -_ride_on.x * _down(_at - _ride_on.y), 0.0)
		out[1] = _steep
		out[2] = maxf(0.0, _steep) * LEANS
		return out
	if _how == "rungs":
		if _sole.is_empty():
			_sole = _soles(fig)
		for s in 2:
			var F: Transform3D = feet[s]
			var B := sk.get_bone_global_pose(_legs(fig, s)[3])
			out[3 + s] = _foot_on_rung(on, s, F.origin, B.origin, (B * (_sole[s][1] as Vector3)).y - floor_y, big)
		return out
	var way := _way(fig, on)
	if _how == "slope":
		var a := atan(on["slope"] if on.has("slope") else on["high"] / on["deep"]) * way.z
		var q := Quaternion(Vector3.RIGHT, -a)
		for s in 2:
			var from: Vector3 = (feet[s] as Transform3D).origin - Vector3(0.0, floor_y, 0.0)
			out[3 + s] = q * from - from
		out[1] = a
		out[2] = maxf(0.0, a) * LEANS
		return out
	var y: float = on["y"]
	if _how.begins_with("stand"):
		var n := floori((on["at"] + LIP) / on["deep"])
		out[0] = Vector3(0.0, (_top(on, n) - y) / big, 0.0)
		if n < 0 or n >= on["treads"]:
			out[3] = out[0]
			out[4] = out[0]
			return out
		# (all of it as far on or back as it takes to be over the tread, and its feet as much nearer each other as they must be)
		var mid := _mid(on, n)
		var half: float = 0.5 * on["deep"] - absf(mid) if not on.has("two") else 0.25 * on["deep"]
		var room := maxf(0.0, half - ROOM * big)
		var past: float = on["at"] + LIP - (n + 0.5) * on["deep"] - mid
		var over_it := clampf(past, -room, room)
		out[0] += way * (over_it - past) / big
		for s in 2:
			var F: Vector3 = (feet[s] as Transform3D).origin
			var foot := sk.get_bone_global_pose(_legs(fig, s)[3]).origin - F
			var at := over_it + way.dot(F + foot * 0.58) * big
			var most := maxf(0.0, half - (HALF * absf(way.dot(foot)) / maxf(0.01, foot.length()) + 0.04) * big)
			out[3 + s] = out[0] + way * (clampf(at, -most, most) - at) / big
		return out
	if _sole.is_empty():
		_sole = _soles(fig)
	var w := _walk(fig)
	for s in 2:                          # 0 the left
		var F: Transform3D = feet[s]
		var B := sk.get_bone_global_pose(_legs(fig, s)[3])
		out[3 + s] = _foot(on, w, s, _at, _count, F.origin, B.origin, minf((F * (_sole[s][0] as Vector3)).y, (B * (_sole[s][1] as Vector3)).y) - floor_y, big)
	out[0] = Vector3(0.0, -_part(on) * _ride_on.x * _down(_at - _ride_on.y), 0.0)
	out[2] = maxf(0.0, on["up"]) * atan(on["high"] / on["deep"]) * LEANS
	return out


## the way up the stair, or the way that slopes so, as it faces
static func _way(fig: KCharFigure, on: Dictionary) -> Vector3:
	return Quaternion(Vector3.UP, on["heads"] - (fig.global_rotation.y if fig.is_inside_tree() else fig.rotation.y)) * Vector3(0.0, 0.0, 1.0)


## where a foot is, `at` so far on in the walk: [the step it stands at, or has left for the one after the next, how much of the
## way there it has been in the air (-1: it stands), how much of that way it has gone]
static func _where(w: Dictionary, s: int, at: float) -> Array:
	var k := _nearest(w, s, at)
	var by := at - k
	var u := -1.0
	if by > STANDS:
		u = (by - STANDS) / (2.0 - 2.0 * STANDS)
	elif by < -STANDS:
		k -= 2
		u = (by + 2.0 - STANDS) / (2.0 - 2.0 * STANDS)
	return [k, u, u * u * (3.0 - 2.0 * u) if u >= 0.0 else 0.0]


## how far a foot is to be from where the clip has it (F its joint, B the toes'; the skeleton's own measure) on a slope so
## `steep`, in steps so `deep`
static func _foot_on_slope(w: Dictionary, s: int, at: float, deep: float, steep: float, F: Vector3, B: Vector3, floor_y: float) -> Vector3:
	var there := _where(w, s, at)
	var ahead: float = (there[0] + 2.0 * there[2] - at + LOWER * tan(steep)) * deep
	# (the middle of its sole goes there, and the foot lies round that as the ground does)
	return Vector3(0.0, floor_y + ahead * tan(steep), ahead) + Quaternion(Vector3.RIGHT, -steep) * Vector3(0.0, F.y - floor_y, F.z - lerpf(F.z, B.z, 0.58)) - Vector3(0.0, F.y, F.z)


## the same on a stair, where the walk is `count` steps ahead of the stair's; its sole is so high over the ground
static func _foot(on: Dictionary, w: Dictionary, s: int, at: float, count: int, F: Vector3, B: Vector3, over_it: float, big: float) -> Vector3:
	var up: float = on["up"]
	var there := _where(w, s, at)
	var a: int = there[0]
	var u: float = there[1]
	var from := roundi(up * (a - count))
	var next := roundi(up * (a + 2 - count))
	var ahead: float = (a + 2.0 * there[2] - at) * on["deep"] + up * (_low(on) + lerpf(_mid(on, from), _mid(on, next), there[2]))
	var y0 := _top(on, from)
	var to := y0
	if u >= 0.0:
		var y1 := _top(on, next)
		var low := minf(y0, y1)
		var from_low := u if y1 >= y0 else 1.0 - u
		var end: float = on["at"] + up * ahead + HALF * big    # (the one nearer the top of the stair)
		# (as fast at the ends, where there is only half a step to go up, as anywhere)
		to = low + smoothstep(0.0, LIFTS_TWO if on.has("two") else LIFTS, from_low) * (_edge(on, end) - low)
		if on.has("edge"):
			to = maxf(to, lerpf(low, _top(on, on["treads"]), smoothstep(_under(on, HALF * big), on["edge"], end)))
		to = clampf(to, low, maxf(y0, y1))
	# (on the level the clip lifts a foot over the ground: here it is lifted over the edges already)
	return Vector3(0.0, (to - on["y"]) / big - maxf(0.0, over_it), ahead / big - lerpf(F.z, B.z, 0.58))


## the same on a ladder: on["rungs"] how high they are over its foot (the first the floor there), on["q"] the step it is in (at 1
## the left foot is on the first of them, at 2 the right on the second, and so on), on["y"] how high its node is, on["off"] how
## far before the rungs. The ball of the foot goes on a rung
static func _foot_on_rung(on: Dictionary, s: int, F: Vector3, B: Vector3, over_it: float, big: float) -> Vector3:
	var rungs: PackedFloat32Array = on["rungs"]
	var q: float = on["q"]
	var step := clampi(ceili(q), 1, rungs.size() - 1)        # (the one that is being taken)
	var mine := (step % 2 == 1) == (s == 0)
	var from := maxi(0, step - 2 if mine else step - 1)
	var u := q - (step - 1) if mine else 0.0
	var y := lerpf(rungs[from], rungs[step] if mine else rungs[from], smoothstep(0.0, 0.85, u))
	var off: float = on["off"]
	var z := lerpf(off if from > 0 else 0.5 * off, off, u) - (RUNG_OUT * sin(PI * u) if mine else 0.0)
	return Vector3((RUNG_WIDE if s == 0 else -RUNG_WIDE) / big - B.x, (y - on["y"]) / big - over_it, z / big - B.z)


## its hips on a long stair of these steps (its ends, where they differ, `put` sees to)
func _ride_stair(fig: KCharFigure, w: Dictionary, on: Dictionary) -> Vector2:
	var big := _big(fig)
	var up: float = on["up"]
	var one := {"deep": on["deep"], "high": on["high"], "up": up, "treads": 1000}
	if on.has("two"):
		one["two"] = true
	return _ride("%s|%s|%.3f %.3f %d|%.2f %.2f" % [fig.body, fig._clip, on["deep"], on["high"], on["up"], big, _leg], w, func(s: int, at: float, F: Vector3, B: Vector3, over_it: float) -> Vector3:
		one["at"] = (up * at + 500.5) * float(on["deep"]) - _low(on, 1.0) - LIP
		one["y"] = one["at"] / on["deep"] * on["high"]
		return _foot(one, w, s, at, int(-500.0 * up), F, B, over_it, big))


func _ride_slope(fig: KCharFigure, w: Dictionary) -> Vector2:
	var steep := snappedf(_steep, 0.02)
	return _ride("%s|%s|%.2f|%.2f %.2f" % [fig.body, fig._clip, steep, _big(fig), _leg], w, func(s: int, at: float, F: Vector3, B: Vector3, _over_it: float) -> Vector3:
		return _foot_on_slope(w, s, at, _deep / _big(fig), steep, F, B, 0.0))


## how the hips go: (how far they come down, where in a step they are lowest), the least that has both legs reach the ground all
## through a step; `foot`: (which, how far on in the walk, its joint, its toes', how high its sole is) -> how far it is off
func _ride(key: String, w: Dictionary, foot: Callable) -> Vector2:
	if _rides.has(key):
		return _rides[key]
	var more: float = _leg / float(w["leg"])
	var n := PARTS * (w["at"] as PackedFloat32Array).size()
	var need := PackedFloat32Array()
	need.resize(n)
	for j in n:
		for s in 2:
			var P: Array = w["parts"][s][j]
			var H: Vector3 = P[0] * more
			var to: Vector3 = P[1] * more + foot.call(s, float(j) / PARTS, P[1] * more, P[2] * more, P[3] * more)
			need[j] = maxf(need[j], H.y - to.y - sqrt(maxf(0.0, _leg * _leg * REACH * REACH - Vector2(to.x - H.x, to.z - H.z).length_squared())))
	var out := Vector2(INF, 0.0)
	for k in PARTS:
		var most := 0.0
		for j in n:
			most = maxf(most, need[j] / _down(float(j - k) / PARTS))
		if most < out.x:
			out = Vector2(most, float(k) / PARTS)
	_rides[key] = out
	return out


## of how far the hips come down, how much they are down so far from where they are lowest
static func _down(by: float) -> float:
	return STAYS + (1.0 - STAYS) * (0.5 + 0.5 * cos(TAU * by))


## a leg bent in its own plane to where its ankle is to be, from hips so much lower; the foot keeps its own way, but for the tilt
static func _bend(sk: Skeleton3D, hips: Quaternion, leg: Array, down: float, tilt: float) -> void:
	var H: Vector3 = leg[1]
	var K: Transform3D = leg[2]
	var F: Transform3D = leg[3]
	var l1: float = leg[5]
	var l2: float = leg[6]
	var h := H - Vector3(0.0, down, 0.0)
	var way: Vector3 = leg[4] - h
	var d := clampf(way.length(), absf(l1 - l2) + 1e-3, l1 + l2 - 1e-3)
	way = way.normalized()
	var was := (F.origin - H).normalized()
	var out := (K.origin - H) - was * was.dot(K.origin - H)
	if out.length_squared() < 1e-6:
		out = F.basis.get_rotation_quaternion() * Vector3(0.0, 0.0, 1.0)
		out -= was * was.dot(out)
	var swing := Quaternion(was, way)
	out = (swing * out).normalized()
	var along := (l1 * l1 - l2 * l2 + d * d) / (2.0 * d)
	var knee := way * along + out * sqrt(maxf(0.0, l1 * l1 - along * along))
	var th := _turn(swing * ((K.origin - H) / l1), knee / l1, out.cross(way)) * swing
	var sh := _turn(swing * ((F.origin - K.origin) / l2), (way * d - knee) / l2, out.cross(way)) * swing
	var L: Array = leg[0]
	var thigh := th * sk.get_bone_global_pose(L[0]).basis.get_rotation_quaternion()
	var shin := sh * K.basis.get_rotation_quaternion()
	sk.set_bone_pose_rotation(L[0], (hips.inverse() * thigh).normalized())
	sk.set_bone_pose_rotation(L[1], (thigh.inverse() * shin).normalized())
	sk.set_bone_pose_rotation(L[2], (shin.inverse() * Quaternion(Vector3.RIGHT, -tilt) * F.basis.get_rotation_quaternion()).normalized())


## the turn in the leg's plane that takes one way in it to another
static func _turn(a: Vector3, b: Vector3, round: Vector3) -> Quaternion:
	return Quaternion(round.normalized(), a.signed_angle_to(b, round))


## metres to one of its skeleton's
static func _big(fig: KCharFigure) -> float:
	return fig.size * (fig.global_basis.y.length() if fig.is_inside_tree() else 1.0)


static func _long(fig: KCharFigure) -> float:
	var L := _legs(fig, 0)
	return fig.skeleton.get_bone_pose_position(L[1]).length() + fig.skeleton.get_bone_pose_position(L[2]).length()


static func _legs(fig: KCharFigure, s: int) -> Array:
	var out := []
	for nm: String in ["UpLeg", "Leg", "Foot", "ToeBase"]:
		out.append(fig.skeleton.find_bone(("Left" if s == 0 else "Right") + nm))
	return out


# ---- the stair, seen up it: metres from its foot, heights over that

## the top of a tread; before the first the ground, past the last the landing
static func _top(on: Dictionary, n: int) -> float:
	var k := clampi(n, -1, on["treads"])
	return on["ends"][k] if on.has("ends") and on["ends"].has(k) else clampf(k + 0.5, 0.0, on["treads"]) * on["high"]


## how far past a tread's middle a foot goes on it: the landing may reach over some of the last one, or begin where it ends
static func _mid(on: Dictionary, n: int) -> float:
	if on.has("mids") and on["mids"].has(n):
		return on["mids"][n]
	return -BACK if on.has("two") and (on["up"] > 0 or on["up"] < 0 and on.has("heels")) and n >= 0 and n < on["treads"] else 0.0


## where that end of a foot is which stands on the last tread under a landing that reaches out over the stair
static func _under(on: Dictionary, half: float) -> float:
	var k: int = on["treads"] - 1
	if _top(on, k) > _top(on, k + 1) - 0.01:     # (none of that is left)
		k -= 1
	return minf((k + 0.5) * on["deep"] - LIP + _mid(on, k) + half, on["edge"] - 0.02)


## whether its node is on the stair: from 0 a tread before it, or past it, to 1
static func _part(on: Dictionary) -> float:
	var there: float = on["at"] / on["deep"]
	return clampf(minf(there, on["treads"] - there) + 1.0, 0.0, 1.0)


## how far down the stair the body is from its feet
static func _low(on: Dictionary, part := -1.0) -> float:
	return LOWER * on["high"] * (_part(on) if part < 0.0 else part)


## the line along the treads' edges
static func _edge(on: Dictionary, at: float) -> float:
	return ((at + LIP) / on["deep"] + 0.5) * on["high"]


# ---- the walk: the moments a foot passes under the hips, one step from the next

func _walk(fig: KCharFigure) -> Dictionary:
	var key := "%s|%s" % [fig.body, fig._clip]
	if not _paces.has(key):
		_paces[key] = _find(fig)
	return _paces[key]


## the moment nearest to one that this foot passes under the hips
static func _nearest(w: Dictionary, s: int, at: float) -> int:
	var k := roundi(at)
	if (posmod(k, 2) == 0) == (bool(w["left"]) == (s == 0)):
		return k
	return k + 1 if at > k else k - 1


static func _steps(w: Dictionary, t: float) -> float:
	var at: PackedFloat32Array = w["at"]
	var n := at.size()
	for i in n:
		var a := at[i]
		var b := at[i + 1] if i + 1 < n else at[0] + float(w["long"])
		var x := t if t >= at[0] else t + float(w["long"])
		if x >= a and x < b:
			return i + (x - a) / (b - a)
	return 0.0


static func _time(w: Dictionary, steps: float) -> float:
	var at: PackedFloat32Array = w["at"]
	var n := at.size()
	var i := posmod(floori(steps), n)
	var a := at[i]
	var b := at[i + 1] if i + 1 < n else at[0] + float(w["long"])
	return fposmod(lerpf(a, b, steps - floorf(steps)), w["long"])


## (on the clip itself: the figure is not touched)
static func _find(fig: KCharFigure) -> Dictionary:
	var a := fig.player.get_animation(fig._clip)
	var J: Array = fig.skel["joints"]
	var chain := [fig._hips]
	var turns := {}
	var goes := -1
	for s in 2:
		chain.append_array(_legs(fig, s))
	for t in a.get_track_count():
		var p := a.track_get_path(t)
		if p.get_subname_count() == 0:
			continue
		if a.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			turns[fig.skeleton.find_bone(p.get_subname(0))] = t
		elif a.track_get_type(t) == Animation.TYPE_POSITION_3D and fig.skeleton.find_bone(p.get_subname(0)) == fig._hips:
			goes = t
	var soles := _soles(fig)
	# its legs at a moment of the clip: [left, right: [hip joint, ankle, ball, the lowest of its sole]]
	var legs_at := func(t: float) -> Array:
		var G := {}
		for b: int in chain:
			var q := a.rotation_track_interpolate(turns[b], t) if turns.has(b) else KChar._q(J[b]["r"])
			var from: Vector3 = a.position_track_interpolate(goes, t) if b == fig._hips and goes >= 0 else KChar._v(J[b]["t"])
			G[b] = (G.get(fig.skeleton.get_bone_parent(b), Transform3D()) as Transform3D) * Transform3D(Basis(q), from)
		var two := []
		for s in 2:
			var F: Transform3D = G[chain[3 + 4 * s]]
			var B: Transform3D = G[chain[4 + 4 * s]]
			two.append([G[chain[1 + 4 * s]].origin, F.origin, B.origin, minf((F * (soles[s][0] as Vector3)).y, (B * (soles[s][1] as Vector3)).y)])
		return two
	var n := maxi(8, ceili(a.length / 0.02))
	var z := [[], []]
	for i in n:
		var two: Array = legs_at.call(a.length * i / n)
		for s in 2:
			z[s].append(lerpf(two[s][1].z, two[s][2].z, 0.58))
	var found := []
	for s in 2:
		for i in n:
			var p: float = z[s][i]
			var q: float = z[s][(i + 1) % n]
			if p >= 0.0 and q < 0.0:     # (going back under it: it stands)
				found.append([a.length * (i + p / (p - q)) / n, s])
	found.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	var at := PackedFloat32Array()
	for i in found.size():
		if found[i][1] == found[i - 1][1]:
			return {}                    # (not a walk)
		at.append(found[i][0])
	if at.size() < 2:
		return {}
	var w := {"long": a.length, "at": at, "left": found[0][1] == 0, "parts": [[], []],
		"leg": KChar._v(J[chain[2]]["t"]).length() + KChar._v(J[chain[3]]["t"]).length()}
	for i in PARTS * at.size():
		var two: Array = legs_at.call(_time(w, float(i) / PARTS))
		for s in 2:
			w["parts"][s].append(two[s])
	# (a step is as far as a foot that stands goes back under the hips from half a step before they are over it to half a one after)
	var far := 0.0
	for i in at.size():
		var P: Array = w["parts"][0 if (i % 2 == 0) == w["left"] else 1]
		var from: Array = P[posmod(i * PARTS - PARTS / 2, P.size())]
		var to: Array = P[posmod(i * PARTS + PARTS / 2, P.size())]
		far += lerpf(from[1].z, from[2].z, 0.58) - lerpf(to[1].z, to[2].z, 0.58)
	w["step"] = maxf(far / at.size(), STEP * w["leg"])
	return w


## the ends of its soles: [left, right: [the heel, in the space of the foot's joint, the tip, in the toes']]
static func _soles(fig: KCharFigure) -> Array:
	var out := []
	for s in 2:
		var L: Array = _legs(fig, s)
		var f0 := fig.skeleton.get_bone_global_rest(L[2])
		var t0 := fig.skeleton.get_bone_global_rest(L[3])
		out.append([f0.affine_inverse() * Vector3(f0.origin.x, 0.0, f0.origin.z - 0.05), t0.affine_inverse() * Vector3(t0.origin.x, 0.0, t0.origin.z + 0.075)])
	return out
