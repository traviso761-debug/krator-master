extends RefCounted
## Somebody who is to face another way goes round step by step, and so does whoever sets off, or comes to stand. A town's sim does all three from
## one frame to the next: at the end of a round the place it has for somebody goes back the way it came, and he is to face that way with it; or it
## stops dead, and he is to kneel there at his work; or it goes on at a walk from where he knelt. Drawn so, the foot he stands on sweeps over the
## ground, and the other one is somewhere else.
## With this his body comes round, gets going and stops as fast as people's do, and each foot stays where it stands until he lifts it, and is set
## down where his body will be over it next: under him as he goes, and where the clip he is to stand in has it as he stops. Turning about takes him a
## second, in which the town's place for him goes on without him; he makes up for it in the next few, going a little faster than it does. One who
## stops goes on as far as his last step takes him, a hand's length or two, and settles back. The town knows nothing of it: only the figure that is
## drawn is somewhere else for as long. Nor does it know that somebody has first to take up his load (KCharLoad): its place for him goes on, he stays
## where he stands (the entry's "kept"), and sets off after it once he has it, by the way that it went (`late`): through the doors that it went through.
##
## KratorSimCrowd.turn_person makes one for whoever it finds turned or in another clip (on_or_off), keeps it as the entry's "turn", and lets go of it
## once he is where he should be:
##   var turn := KCharTurn.begin(e, to, yaw, dt, legs)   # null: he is put there at once, as ever (who sits down, who was put far away)
##   if turn.go(e, to, yaw, dt):                         # false: he is there
##       ...drawn at turn.at, facing turn.yaw, in turn.clip(what the town has him do), his legs at turn.rate(...)
## and near by the figure asks it where its feet are (KCharFigure.goes_round, feet()).
##
## All of it is in his own time, in which nobody goes faster than a brisk walk: where the clock is hurried on he turns as much faster.
##
## tests/character/turning_feet_test.gd and setting_off_test.gd hold it to the ground.
const KCharStride := preload("res://krator/character/kchar_stride.gd")
const KCharLaden := preload("res://krator/character/kchar_laden.gd")
const KCharStand := preload("res://krator/character/kchar_stand.gd")

const NOTICED := 2.6            # radians a second: who is turned faster than this turns by steps; a way that bends less he just follows
const LEAST := 0.05             # radians: and by less than this nobody lifts a foot
const SPIN := 3.4               # radians a second: how fast a body comes round at the most (195 degrees),
const SPINS_UP := 15.0          # and how soon it does, radians a second a second
const BRISK := 1.5              # metres a second: a brisk walk. Past it it is the clock that hurries,
const RACES := 9.0              # and past this nobody turns: he is a blur
const GOES_AT := 1.4            # how fast somebody is taken to go until he has been seen to
const RESTS := 0.3              # seconds in one place after which it is taken that he is to stand there, not to wait for his next move
const STOPS := 5.0              # metres a second a second: how hard he stops on his feet,
const SETS_OFF := 3.2           # and how hard he goes off again
const LOOKS := 1.5              # he makes for the town's line this far ahead of him, metres
const GAINS := 0.38             # and goes so much faster than the town has him go, at the most, to be at his place again
const ASIDE := 0.35             # radians: whose place goes no further off the way he faces than this just goes that way
const BY_HAND := 0.55           # this near to where he is to stand he steps there whichever way he faces, metres
const AT_ONCE := 0.7            # somebody put further away than this from one frame to the next has not walked there
const LOST := 2.6               # nor does anybody go after a place this far off,
const LATE := 5.0               # or this far, if he had to see to something first:
const AHEAD := 0.7              # he makes for the place on its way that is so far ahead of him, metres,
const CAUGHT := 0.5             # until he is as near as this to where it is itself, and goes its way
const STRIDE := 0.76            # seconds a stride takes who turns on the spot (a walk's take one),
const CALM := 1.05              # and who only puts his feet as he is to stand
const HALTS := 0.3              # metres: this near to where he is to stand he stops,
const DRAWS := 0.2              # and so far back he draws the foot he has in the air then, to where it is to be; from further on it is just put down
const NEXT_TO := 0.04           # and as near as this to where it is to be nobody lifts one again
const LEANS := 0.12             # metres: his hips get no further from between his feet than this, once he stands
const TWIST := 0.85             # radians a foot on the ground may be turned against the body, before it goes round on its ball
const OPENS := 0.7              # and how far ahead of the body it is set down
const WIDE := 1.25              # the feet of one who turns are so much further apart than a walker's,
const SMALL := 0.45             # and roll so much less, on the spot;
const LIFTS := 0.05             # there he lifts them so high, metres
const OFF_FLOOR := 0.024        # and no less than this
const APART := 0.15             # metres: no foot goes by nearer to the other than this
const DARTS := 5.0              # metres a second, and twice as fast as he goes himself: nor faster than that
const HEEL_UP := 0.9            # radians: so far the heel of a foot left behind comes up, for the leg to reach it, before he lifts it
const INTO := 0.002             # metres: and no deeper in the ground than this are its toes while they come round to lie flat
const REACH := 0.985            # of a leg's length
const EARLY := 0.15             # of a stride: and no sooner before its time than this
const KNELT := 0.35             # a foot tipped further than this (the cosine) does not stand on its sole,
const TIPPED := 0.8             # and past this it is not laid flat first
const TIPS := 8.0               # radians a second: how fast it tips over at the most
const LEADS := 0.1              # seconds: his chest and his head are so far ahead of his hips
const BLENDS := 0.28            # seconds from one clip into another (KCharFigure.play's, and a frame or two),
const GIVES := 0.1              # and in which a foot that stands is given to the clip he stands in,
const SINKS := 0.05             # or one that the clip before had off the ground comes down on it
const SAMPLES := 48             # of a stride
const SEEN := 18.0              # metres: nearer than this the feet of somebody who turns are looked at
# who does one of these is not on his feet, or not on his own
const SITS := ["sit", "seated", "crosslegged", "recline", "ride", "mount", "dismount", "drive", "couch", "sleep", "lie", "dozing", "row", "paddle", "oar", "swim", "ladder",
	"climb", "dead", "die", "death", "prostrate", "bound", "chaingang"]

enum { STANDS, FLIES, COMES_HOME, ITS_OWN }      # a foot: on the ground; on its way to where he sets it down; on its way to where the clip has it; there


## a body on its way round and to its place, in its own time
class Body:
	var x := 0.0
	var z := 0.0
	var vx := 0.0
	var vz := 0.0
	var yaw := 0.0
	var spin := 0.0
	var rem := 0.0                        # how far it still has to come round
	var low := 0.0                        # seconds until he is up, who knelt or sat, or bent down to his load: he does not go off before
	var may := INF                        # how fast the leg he stands on lets him go,
	var late := false                     # and whether he goes after his town: he turns first, then, and swings out no wider than he must

	func like(o: Body) -> void:
		x = o.x
		z = o.z
		vx = o.vx
		vz = o.vz
		yaw = o.yaw
		spin = o.spin
		low = o.low
		may = o.may
		late = o.late

	## `t` seconds on. px, pz: the town's place for him; to: the way he is to face there; speed: how fast it goes on, 0 if he is to stand there;
	## slant: how far off the way he faces it goes then; side: the way he goes round, 1 to his left, -1 to his right, for as long as it is far
	func go(px: float, pz: float, to: float, speed: float, slant: float, side: float, t: float) -> void:
		var dx := px - x
		var dz := pz - z
		var far := sqrt(dx * dx + dz * dz)
		var heads := to
		var fast := 0.0
		var walks := true
		if speed > 0.0:
			var fx := sin(to + slant)
			var fz := cos(to + slant)
			heads = to + atan2(dx * fz - dz * fx, LOOKS)
			fast = speed + clampf((dx * fx + dz * fz) * 1.5, -0.4 * speed, GAINS * speed)
		elif far > BY_HAND:
			heads = atan2(dx, dz)
			slant = 0.0
			fast = minf(1.2, sqrt(STOPS * far))
		else:
			walks = false
		rem = wrapf(heads - yaw, -PI, PI)
		if rem * side < 0.0 and absf(rem) > 1.7:
			rem += TAU * side
		spin = move_toward(spin, clampf(signf(rem) * sqrt(1.5 * SPINS_UP * absf(rem)), -SPIN, SPIN), SPINS_UP * t)
		var by := spin * t
		if by * rem > 0.0 and absf(by) > absf(rem):
			by = rem
			spin = 0.0
		yaw += by
		var wx := dx * 5.0
		var wz := dz * 5.0
		var most := 0.7
		if walks:
			var turns := lerpf(1.0, 0.05, smoothstep(0.2, 1.0, absf(rem))) if late else lerpf(1.0, 0.14, smoothstep(0.35, 1.9, absf(rem)))
			most = minf(may, fast * turns * lerpf(1.0, 0.2, smoothstep(0.0, 0.4, low)))
			wx = sin(yaw + slant) * most
			wz = cos(yaw + slant) * most
		else:
			var w := sqrt(wx * wx + wz * wz)
			if w > most:
				wx *= most / w
				wz *= most / w
		var ax := wx - vx
		var az := wz - vz
		var a := sqrt(ax * ax + az * az)
		var can := (STOPS if wx * wx + wz * wz < vx * vx + vz * vz else SETS_OFF) * t
		if a > can:
			ax *= can / a
			az *= can / a
		vx += ax
		vz += az
		x += vx * t
		z += vz * t
		low = maxf(0.0, low - t)


## the feet of a walk, sample by sample
class Gait:
	var secs := 1.0                       # a stride takes, at the clip's plain pace
	var down := []                        # for each foot: 1 while it is on the ground,
	var left := []                        # how much longer it is to be there (or in the air), in strides,
	var whole := []                       # how long it is there all in all,
	var after := []                       # and how long it is in the air after that (or on the ground)
	var tilt := []                        # how it is tipped, against how it lies flat and points straight ahead,
	var bend := []                        # how its toes are bent against it,
	var clear := []                       # and how far its lowest point is over the ground, metres on a body of its plain size
	var under: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]        # where its ankle is as the body goes over it, x and z,
	var points := [0.0, 0.0]              # and which way it points then,
	var steps := 0.0                      # how far from under the hip it is set down, metres,
	var trails := 0.0                     # and lifted
	var good := false


class Foot:
	var does := ITS_OWN
	var spot := Vector3.ZERO              # its ankle: on the ground, where it would be with the sole flat; in the air, where it is
	var way := 0.0                        # which way it points,
	var tilt := Quaternion()              # how it is tipped,
	var bend := Quaternion()              # and its toes against it,
	var most := TWIST                     # how far it may be turned against the body
	var goal := Vector3.ZERO              # and where it is to be set down, and turned which way,
	var points := 0.0
	var last := false                     # that is where it will be when he stands there: it is seen to in the first half of its way;
	var nears := false                    # or as far on the way there as his leg reaches, until he is down in the clip he stands in
	var ends := false                     # and was in the air as he stopped: that is where it will be when he stands there,
	var halts := false                    # or, that being further back, it just comes down
	var short := Vector3.ZERO             # here
	var drawn := Vector3.ZERO             # where its ankle was drawn last
	var rests := Quaternion()             # how it is tipped there, if he kneels on it: no other is but laid flat
	var stays := false                    # it is where it will be when he stands there,
	var given := 0.0                      # and does (at 1) as the clip does that he stands in
	var on := 0.0                         # how much of its way through the air it has done,
	var all := 0.0                        # and how long that is, in strides
	var high := 0.0                       # how much higher than that it still is, for the clip had it there: who kneels has his feet off the ground
	# at rest: from how it is turned, and how its toes are; where its heel, its ball and the joint of its toes are, from the ankle; the toes' end from that
	var flat: Quaternion
	var toes: Quaternion
	var heel: Vector3
	var ball: Vector3
	var joint: Vector3
	var tip: Vector3
	var bones: Array[int] = []            # thigh, shin, foot, toes


static var _gaits := {}                 # "body clip leg" -> Gait
static var _sits := {}                  # clip -> whether it is one of SITS

var at := Vector3.ZERO                  # where he is drawn, in the frame the town's place is given in,
var yaw := 0.0                          # and which way he faces there

var _fig: Variant = null
var _legs: KCharStride = null
var _body := Body.new()
var _then := Body.new()                 # (the same a step later: _lands)
var _to := Vector3.ZERO                 # the town's place for him,
var _faces := 0.0                       # the way he is to face there,
var _goes := false                      # whether it goes on,
var _runs := Vector2.ZERO               # which way, metres a second (zero: not yet seen to),
var _speed := 0.0                       # how fast that is,
var _slant := 0.0                       # and how far off the way he faces: not every town has people face the way it moves them
var _since := 0.0                       # the seconds since it last did
var _hop := 0.0                         # how far it went then, in a town that does not move its people in every frame
var _lost := LOST
var _talks := false
var _side := 0.0                        # the way he goes round, 1 to his left, -1 to his right
var _trail := PackedVector3Array()      # where the town had him: the ground he goes over a little later
var _after := 0                         # and the one of them that he makes for, who is late (0: for the town's place itself): it is
var _aim := Vector2.ZERO                # there,
var _aims := NAN                        # and this way it goes on
var _level := true
var _steep := 0                         # frames that it has gone straight up or down for
var _borne := 0                         # and times that it went on though he stands there: something takes him along
var _halts := false                     # he is to stand, and near enough to that place to stop;
var _stops := false                     # and has just come so near, or been told so (until his feet have been seen to: he is not posed in every frame),
var _was := []                          # his feet as he was drawn last then: [their frame, each one's ankle and turn, their toes, the way he faced]
var _sorts := false                     # and is still to see which foot he puts right first
var _hurry := 1.0
var _in := ""                           # the clip his figure is in,
var _on_spot := false                   # which is the one he stands in: any steps he takes are none of its,
var _steps := "walk"                    # but this one's
var _walk := ""                         # the clip he goes round in, as it was asked for
var _wants := "idle"                    # and the one he will stand in
var _rate := 1.0                        # how fast it plays
var _busy := 0.0                        # 1 while he turns: his legs go quicker than the ground he covers would have them
var _phase := 0.0                       # strides, on the spot,
var _per := 0.0                         # and the seconds that one takes him now
var _trails := 0.0                      # how far behind him a foot may be before he lifts it
var _calm := 0.0                        # seconds since there was nothing more to do
var _begins := false                    # and whether nobody has yet seen how he stands, who is to stay where he is
var _lead := 0.0

var _looked := false                    # whether his feet are looked at: near by
var _known := false                     # whether it is known where they are
var _feet: Array[Foot] = []             # left and right
var _of := {}                           # clip -> Gait, or how it stands, on this figure
var _asked := ["", NAN, []]             # the clip and the moment asked for last, and how it has both feet then: each foot asks (_standing)


## somebody `e` of a crowd is to be at `to` and face `new_yaw`, `dt` seconds after he was drawn last: what takes him there step by step, or null.
## `late`: he had something to do first, and this way the place has gone in the meantime, without him
static func begin(e: Dictionary, to: Vector3, new_yaw: float, dt: float, legs: KCharStride, late := []) -> RefCounted:
	var actor: Node3D = e["actor"]
	if not actor.visible or bool(e.get("fight", false)):
		return null
	var pace: float = e.get("pace", 0.0)
	if pace > RACES or Vector2(to.x - actor.position.x, to.z - actor.position.z).length() > (maxf(AT_ONCE, 3.0 * pace * dt) if late.is_empty() else LATE) \
			or absf(to.y - actor.position.y) > 1.0:
		return null
	if _bound(e) or sits(str(e["playing_clip"])) and not (_told_to_go(e) and _gets_up(str(e["playing_clip"]))):
		return null
	return new()._from(e, to, new_yaw, pace, legs, late)


## whether somebody `e` who is to be in `clip` now sets off in it, or comes to stand in it; or bends down to a load, or comes up from it, for that has
## him put his feet farther apart, and back
static func on_or_off(e: Dictionary, clip: String, legs: KCharStride) -> bool:
	if e["playing_clip"] == clip:
		return false
	var goes: bool = clip.contains("walk") if legs == null else legs.goes(clip)
	if goes == (str(e["playing_clip"]).contains("walk") if legs == null else legs.goes(legs.fig._clip)):
		return not goes and (KCharLaden.bends(clip) or KCharLaden.bends(str(e["playing_clip"])))
	return not (goes and float(e.get("pace", 0.0)) > 0.2 and float(e.get("still", RESTS)) < RESTS)       # (not where he stood on something that goes)


## whether somebody in `clip` sits, lies, rides or climbs
static func sits(clip: String) -> bool:
	if not _sits.has(clip):
		var is_so := false
		for word: String in clip.split("_"):
			is_so = is_so or word in SITS
		_sits[clip] = is_so
	return _sits[clip]


# whether somebody who sits so has only to get up to go
static func _gets_up(clip: String) -> bool:
	for word: String in clip.split("_"):
		if word in ["sit", "seated", "crosslegged"]:
			return true
	return false


# whether he is where he is put by something else than his feet: on a seat, at a load that others carry with him, beside a cart or under a litter
# that his town draws where it has it (it says so with the entry's "goes_with"), on a stair or a ladder, whose steps his feet go by (its "climbs"),
# in the hands of whoever moves the figure itself. Somebody who is to sit on the ground goes to his place there and turns round on his feet; once
# he is down ("low") he is where he sat down
static func _bound(e: Dictionary) -> bool:
	if bool(e.get("goes_with", false)) or not (e.get("climbs", {}) as Dictionary).is_empty():
		return true
	if not bool(e.get("moving", false)):
		var clip := str(e.get("idle_clip", ""))
		if clip == "idle" and str(e.get("doing_clip", "")) != "":          # (what he does there: KratorSimCrowd's "doing")
			clip = e["doing_clip"]
		if bool(e.get("low", false)) or sits(clip) and not bool(e.get("on_ground", false)):
			return true
	return e["fig"] is KCharFigure and (not (e["fig"] as KCharFigure).hands_on.is_empty() or (e["fig"] as KCharFigure).gait != null)


func _from(e: Dictionary, to: Vector3, new_yaw: float, pace: float, legs: KCharStride, late: Array) -> RefCounted:
	var actor: Node3D = e["actor"]
	_fig = e["fig"]
	at = actor.position
	yaw = actor.rotation.y
	_body.x = at.x
	_body.z = at.z
	_body.yaw = yaw
	_to = to
	_trail.append(at)
	if not late.is_empty():
		_follows(late)
	var clip_now := str(e["playing_clip"])
	var walking := clip_now.contains("walk")
	if _fig is KCharFigure:
		_legs = legs
		_in = (_fig as KCharFigure)._clip
		walking = _legs.goes(_in)
	walking = walking and pace > 0.0 and float(e.get("still", RESTS)) < RESTS
	if walking:
		_speed = pace
		_runs = Vector2(sin(new_yaw), cos(new_yaw)) * pace
		_hurry = maxf(1.0, pace / BRISK)
		_body.vx = sin(yaw) * pace / _hurry
		_body.vz = cos(yaw) * pace / _hurry
	if Vector2(to.x - at.x, to.z - at.z).length() < 1e-4:
		_since = float(e.get("still", RESTS))      # (that long already it has not moved him)
	_goes = _on_its_way(e)
	_on_spot = not walking and not _goes
	_begins = _on_spot and not _told_to_go(e)      # (who is told to go, and is not moved, has his town's clock held: he just stands)
	if not _on_spot:
		_walk = clip_now
	_turned(new_yaw)
	return self


# the town's place for him has gone `way` by now, and he goes after it
func _follows(way: Array) -> void:
	_to = way[-1]
	_lost = LATE
	_speed = 0.0
	_runs = Vector2.ZERO
	_since = 0.0
	_after = _trail.size()
	_aims = NAN
	for to: Vector3 in way:
		_level = _level and absf(to.y - _trail[0].y) < 0.01
		_trail.append(to)


# and makes for a place on that way, a step or two on from where he is, until he has caught up with it, or it stands and he is as near to it as that
func _looks_ahead() -> void:
	_body.late = _after > 0
	if _after == 0:
		return
	while _after < _trail.size() - 1 and Vector2(_trail[_after].x - _body.x, _trail[_after].z - _body.z).length() < AHEAD:
		_after += 1
	if _after == _trail.size() - 1 and (not _goes or absf(_body.rem) < 0.35 and Vector2(_to.x - _body.x, _to.z - _body.z).length() < CAUGHT):
		_after = 0
		_body.late = false
		_round(_faces)
		return
	var to := _trail[_after]
	_aim = Vector2(to.x, to.z)
	var goes := atan2(to.x - _trail[_after - 1].x, to.z - _trail[_after - 1].z)
	if is_nan(_aims) or absf(angle_difference(goes, _aims)) > 0.6:
		_round(goes)
	_aims = goes


# whether the town has him go somewhere,
static func _told_to_go(e: Dictionary) -> bool:
	return bool(e.get("moving", false)) and not bool(e.get("talking", false)) and not e.has("kept")


# and he does
func _on_its_way(e: Dictionary) -> bool:
	return _since < RESTS and _told_to_go(e)


# the way he is to face is another
func _turned(new_yaw: float) -> void:
	_faces = new_yaw
	_runs = Vector2(sin(new_yaw), cos(new_yaw)) * _speed
	if _after == 0:
		_round(new_yaw)


# which way round he goes to face `to`. The shorter; but about, out to the side of the foot that he goes on next
func _round(to: float) -> void:
	var by := wrapf(to - _body.yaw, -PI, PI)
	_side = 1.0 if by > 0.0 else -1.0
	_again()
	if absf(by) > 2.6 and _fig is KCharFigure:
		if absf(_body.spin) > 0.5:
			_side = signf(_body.spin)
		else:
			_side = 1.0 if _next_foot() == 0 else -1.0


# the foot that is in the air with half its way still to go, or is lifted next
func _next_foot() -> int:
	var fig: KCharFigure = _fig
	var gait := _gait(fig._clip) if not _on_spot else null
	if gait == null or not gait.good:         # (of one who stands, the foot behind)
		return 0 if fig._gp(fig.skeleton.find_bone("LeftFoot")).origin.z < fig._gp(fig.skeleton.find_bone("RightFoot")).origin.z else 1
	var k := int(_sampled(gait))
	for i in 2:
		if gait.down[i][k] == 0:
			return i if gait.left[i][k] > 0.5 * gait.whole[i][k] else 1 - i
	return 0 if gait.left[0][k] < gait.left[1][k] else 1


## one frame on (`late`: see begin). -> false: he is where the town has him, and faces as it says
func go(e: Dictionary, to: Vector3, new_yaw: float, dt: float, late := []) -> bool:
	var actor: Node3D = e["actor"]
	if not late.is_empty():
		_follows(late)
	var way := Vector2(to.x - _to.x, to.z - _to.z)
	var went := way.length()
	if e["fig"] != _fig or not actor.visible or went > maxf(AT_ONCE, 4.0 * _speed * dt) or _bound(e):
		return done()
	if not actor.position.is_equal_approx(at) or absf(angle_difference(actor.rotation.y, yaw)) > 0.01:      # (somebody else has put him there)
		return done()
	_talks = bool(e.get("talking", false))
	_since += dt
	_steep = _steep + 1 if absf(to.y - _to.y) > 1.2 * went + 0.005 else 0
	if _steep > 2 and _after > 0:               # (it is on a lift, or a ladder, before he is there)
		return done()
	if _steep > 2:                              # (on a lift or a ladder he is as high as the town has him, wherever on it he stands)
		_trail = PackedVector3Array([to])
		_level = true
	if went > 1e-4:
		_borne = 0 if _told_to_go(e) else _borne + 1
	if _borne > 2:
		if went > 1e-4:                         # (it takes his feet along too)
			var on := Vector3(way.x, 0.0, way.y)
			_body.x += on.x
			_body.z += on.z
			for foot in _feet:
				foot.spot += on
				foot.goal += on
				foot.short += on
		_speed = 0.0
		_runs = Vector2.ZERO
		_trail = PackedVector3Array([to])
		_after = 0
		_level = true
	elif went > 1e-4:
		# (the ways of a quarter of a second taken together: 600 km out a place moves along one axis at a time. The last bit, that a town puts
		# somebody on his place in as he arrives, says nothing of how fast he goes)
		if _speed == 0.0 or _on_its_way(e):
			way /= maxf(_since, 1e-3)
			if _speed == 0.0:
				_runs = way
			elif _runs.dot(way) < 0.0:
				_runs = way.normalized() * _speed
			else:
				_runs = _runs.lerp(way, minf(1.0, _since / 0.25))
			_speed = _runs.length()
		_hop = went if _since > 1.5 * dt else 0.0
		_since = 0.0
		if to.distance_squared_to(_trail[-1]) > 0.02:
			_trail.append(to)
			_level = _level and absf(to.y - _trail[0].y) < 0.01
			if _trail.size() > 60:
				_trail.remove_at(0)
				_after = maxi(0, _after - 1)
	_goes = _on_its_way(e)
	if absf(angle_difference(_faces, new_yaw)) > 0.6:
		_turned(new_yaw)
	elif _goes or went > 0.03 or absf(angle_difference(_faces, new_yaw)) > 0.01:
		_again()
	_to = to
	_faces = new_yaw
	if Vector2(_to.x - _body.x, _to.z - _body.z).length() > _lost:
		return done()
	if _goes:
		_on_spot = false
	var halts := not _goes and Vector2(_place_x() - _body.x, _place_z() - _body.z).length() < HALTS
	_stops = halts and (_stops or not _halts)
	if halts:
		_stop()
	_halts = halts
	_hurry = maxf(1.0, _speed / BRISK)
	var t := dt * _hurry
	var aside := wrapf(atan2(_runs.x, _runs.y) - _faces, -PI, PI) if _goes and _speed > 0.0 else 0.0
	_slant = move_toward(_slant, aside if absf(aside) > ASIDE else 0.0, SPIN * t)
	var n := ceili(t / 0.04)
	_looks_ahead()
	var on_way := _after > 0
	var to_be := _aim if on_way else _leans(Vector2(_place_x(), _place_z()))
	_body.may = _may_go()
	for i in n:
		_body.go(to_be.x, to_be.y, _aims if on_way else _faces, _goes_at(), 0.0 if on_way else _slant, _side, t / n)
	var off := Vector2(_place_x() - _body.x, _place_z() - _body.z)
	var by := off.length()
	if by < 0.12 and by > 0.0 and absf(_body.rem) < 0.2:        # (the last few centimetres of it he is let drift)
		off *= minf(1.0, 0.12 * t / by)
		_body.x += off.x
		_body.z += off.y
	yaw = wrapf(_body.yaw, -PI, PI)
	at = Vector3(_body.x, _ground(_body.x, _body.z), _body.z)
	var there := absf(_body.rem) < 0.01 and absf(_body.spin) < 0.05 and by < maxf(0.012, 0.6 * _hop) and absf(angle_difference(yaw, _faces)) < 0.01 \
		and absf(Vector2(_body.vx, _body.vz).length() - _goes_at()) < 0.15
	var busy := 0.0 if there and _stood() else 1.0
	if _goes:                                   # (his first steps are quick and short ones too)
		busy = clampf(maxf(absf(_body.rem) / 0.8, 1.8 - 2.0 * Vector2(_body.vx, _body.vz).length() / _goes_at()), 0.0, 1.0)
	_busy = move_toward(_busy, busy, t / 0.12)
	if not there or not (_free() if _goes else _stood()):
		_calm = 0.0
		return true
	_calm += dt
	if _begins and not _goes:                   # (who only bends down where he stands: his feet are looked at first)
		_begins = false
		return true
	if _calm <= (0.0 if _goes or not _looked else BLENDS) or _talks and Vector2(_to.x - at.x, _to.z - at.z).length() > 0.012:
		return true                             # (whoever is spoken to stays where he is)
	if _looked and not _goes and (_fig as KCharFigure).in_clip() < 1.0:
		return true                             # (and who gets down on his knees is not there before he is on them)
	return done()


# he is as good as there, or was told to stand where he is: as soon as he faces about the way he is to, he is in the clip he is to stand in, and only
# his feet have still to come to rest. They are taken from where they were drawn last
func _stop() -> void:
	var settles := false
	if _fig is KCharFigure and not _on_spot and absf(angle_difference(_body.yaw, _faces)) < 0.5 and _legs.goes((_fig as KCharFigure)._clip):
		var fig: KCharFigure = _fig
		var gait := _gait(fig._clip)
		if gait.good:
			settles = true
			_on_spot = true
			_steps = fig._clip
			_phase = _sampled(gait) / SAMPLES
			_sorts = true
	if (settles or _stops) and _fig is KCharFigure:
		var fig: KCharFigure = _fig
		var sk := fig.skeleton
		_was = [(fig.get_parent() as Node3D).transform * fig.transform * sk.transform, fig._feet(), [], (fig.get_parent() as Node3D).rotation.y]
		for side: String in ["LeftToeBase", "RightToeBase"]:
			_was[2].append(sk.get_bone_pose_rotation(sk.find_bone(side)))


## he is let go of. -> false
func done() -> bool:
	if _fig is KCharFigure and (_fig as KCharFigure).goes_round == self:
		(_fig as KCharFigure).goes_round = null
	return false


# where he makes for,
func _place_x() -> float:
	return _body.x if _talks else _to.x


func _place_z() -> float:
	return _body.z if _talks else _to.z


# and as near to that as he gets with his hips over his feet, or, as he goes down on his knees, as far from it as that has him, once he is to stand,
func _leans(p: Vector2) -> Vector2:
	if not _halts or not _looked or not _known or _stood():
		return p
	var ahead := Vector2(sin(yaw), cos(yaw)) * 0.05
	var a := Vector2(_feet[0].goal.x, _feet[0].goal.z) + ahead
	var by := Vector2(_feet[1].goal.x, _feet[1].goal.z) + ahead - a
	var over := a + by * clampf((p - a).dot(by) / maxf(by.length_squared(), 1e-6), 0.0, 1.0)
	var off := (p - over).length()
	var most := LEANS
	if _on_spot:
		var fig: KCharFigure = _fig
		most = maxf(LEANS, (_off(fig._clip) + 0.05) * fig.size * fig.in_clip())
	return p if off <= most else over + (p - over) * (most / off)


# how fast he may go for the foot he stands on, until the other one is down: it is not to be left farther behind than a walker leaves his
func _may_go() -> float:
	if not _looked or not _known:
		return INF
	for i in 2:
		var foot := _feet[i]
		var other := _feet[1 - i]
		if foot.does == STANDS and (other.does == FLIES or other.does == COMES_HOME):
			var behind := (_body.x - foot.spot.x) * sin(yaw + _slant) + (_body.z - foot.spot.z) * cos(yaw + _slant)
			return maxf(0.05, _trails - behind) / maxf((1.0 - other.on) * other.all * _per, 0.02)
	return INF


# and how fast that goes on, in his own time
func _goes_at() -> float:
	return maxf(_speed if _speed > 0.0 else GOES_AT, 0.3) / _hurry if _goes else 0.0


# neither foot stands yet where it will be when he stands there
func _again() -> void:
	if _on_spot and _known and _feet[0].stays and _feet[1].stays:
		_phase = float(_lifts(_gait("walk"))) / SAMPLES
	for foot in _feet:
		foot.stays = false
		foot.given = 0.0


# both feet stand where they will be when he stands there
func _stood() -> bool:
	return not _looked or _feet[0].stays and _feet[1].stays


# both feet are the clip's again
func _free() -> bool:
	return not _looked or _known and _feet[0].does == ITS_OWN and _feet[1].does == ITS_OWN


# how high the ground is where he goes: as it was under the town's place for him when that was there
func _ground(x: float, z: float) -> float:
	if _level and absf(_to.y - _trail[0].y) < 0.01:
		return _to.y
	var best := INF
	var y := _to.y
	var a := _to
	for i in range(_trail.size() - 1, -1, -1):
		var b := _trail[i]
		var gx := b.x - a.x
		var gz := b.z - a.z
		var long := gx * gx + gz * gz
		var s := clampf(((x - a.x) * gx + (z - a.z) * gz) / long, 0.0, 1.0) if long > 1e-8 else 0.0
		var ox := a.x + gx * s - x
		var oz := a.z + gz * s - z
		var d := ox * ox + oz * oz
		if d < best:
			best = d
			y = lerpf(a.y, b.y, s)
		a = b
	return y


## the clip he is in as he goes round, where the town would have him in `wants`: he walks until he is there and faces as he is to
func clip(wants: String) -> String:
	if _goes or wants in KCharStride.GAITS:      # (who has just taken a load up, or put it down, goes round so)
		_walk = wants
	if _goes:
		return wants
	var stands := KCharStand.of(wants, _fig.player)
	if stands != _wants:
		_wants = stands
		if not _on_spot:
			_again()
	return _wants if _on_spot or (_calm > 0.0 and _stood()) else _walk


## where in a clip that he is about to be put into, seconds, he begins if he goes in it: with the step that he sets off with. NAN: wherever one likes
func starts(clip_name: String) -> float:
	if not _goes or not (_fig is KCharFigure):
		return NAN
	var gait := _gait(clip_name)
	return (_fig as KCharFigure).player.get_animation(clip_name).length * _goes_on(gait) / (gait.down[0] as PackedByteArray).size() if gait.good else NAN


## his figure has just been put into another clip, `goes_on` in the middle of his stride, or from where it starts(). `up_in`: the seconds in which
## he is up, if he needs more of them than from one clip to the next (from the ground, or out of a bed)
func changed(goes_on: bool, up_in := 0.0) -> void:
	if not (_fig is KCharFigure):
		return
	var stood := _on_spot and not _legs.goes(_in)
	_in = (_fig as KCharFigure)._clip
	if goes_on:
		return
	if not _goes:                               # (he stands in it now; one who stood in another already has to put his feet where this one has them)
		if stood:
			_again()
		_on_spot = true
		return
	_busy = 1.0
	_body.low = maxf(0.0, maxf((_fig as KCharFigure)._fade_s, up_in) - BLENDS)


# the foot that somebody who stood lifts first: the one he knelt on, or the one that is behind where he goes, or else the one on the side he turns to
func _first_foot() -> int:
	var fig: KCharFigure = _fig
	if _halts and _on_spot and _known:          # (who stands keeps the one that is under him; about halfway, he draws back rather than step up)
		var far := []
		var v := Vector3(_body.vx, 0.0, _body.vz)
		var ahead := Vector3(sin(yaw), 0.0, cos(yaw))
		for i in 2:
			var by := _feet[i].spot + ahead * 0.05 - at - v * (v.length() / (2.0 * STOPS))
			far.append(-1.0 if _feet[i].stays else Vector2(by.x, by.z).length() + (0.05 if (_ends(i, 0.0, fig.size)[0] - _feet[i].spot).dot(ahead) < 0.0 else 0.0))
		return 0 if far[0] > far[1] else 1
	for i in _feet.size():
		if (fig._gp(_feet[i].bones[2]).basis.get_rotation_quaternion() * _feet[i].flat * Vector3.UP).y < KNELT:
			return i
	var by := fig._gp(fig.skeleton.find_bone("LeftFoot")).origin - fig._gp(fig.skeleton.find_bone("RightFoot")).origin
	var ahead := by.x * sin(_faces - yaw) + by.z * cos(_faces - yaw)
	if absf(ahead) > 0.1:
		return 1 if ahead > 0.0 else 0
	return 0 if _side > 0.0 else 1


# the sample of a walk that he sets off at: the one at which that foot is lifted; or, where one is in the air already, that has it as far on its way
func _goes_on(gait: Gait) -> float:
	for i in _feet.size():
		if _known and _feet[i].does == FLIES and _feet[i].on < 1.0:
			var down: PackedByteArray = gait.down[i]
			for k in down.size():
				if down[k] == 0 and down[k - 1] == 1:
					return fposmod(k + _feet[i].on * float(gait.whole[i][k]) * SAMPLES, down.size())
	return _lifts(gait)


# the sample at which that foot is lifted
func _lifts(gait: Gait) -> int:
	var down: PackedByteArray = gait.down[_first_foot()]
	for k in down.size():
		if down[k] == 0 and down[k - 1] == 1:
			return k
	return 0


## how fast his clip plays, `by_way` being the rate that takes him over the ground he covers (-1: he stands): never slower than he sets his feet
func rate(e: Dictionary, by_way: float) -> float:
	e["pace"] = _speed
	_rate = 1.0
	if _on_spot or not (_fig is KCharFigure) or not _walks():
		return by_way
	var gait := _gait((_fig as KCharFigure)._clip)
	_rate = lerpf(maxf(by_way, 0.0), maxf(by_way, gait.secs / _stride() * _hurry), _busy)
	return _rate


# the seconds a stride takes him at the most, as long as he has something to do with his feet
func _stride() -> float:
	return CALM if _body.low > 0.0 or not _goes and absf(_body.rem) < 0.3 else STRIDE


# whether his clip is the one he goes in
func _walks() -> bool:
	return not _on_spot and (_goes or _calm == 0.0 or not _stood())


# ---- the feet

## he is so `far` from the camera, metres, `in_view` or behind it: whether his feet are looked at from now on. They are not let go of in the middle
## of a step because he is just past that
func looked_at(in_view: bool, far: float) -> void:
	var near := in_view and far < SEEN * (1.2 if _looked else 1.0)
	if near == _looked or not (_fig is KCharFigure):
		return
	_looked = near
	_known = false
	if near and _feet.is_empty():
		_feet = _shape(_fig)
	(_fig as KCharFigure).goes_round = self if near else null


## whether he stands where he is to, neither foot in the air nor still to be put somewhere else; or, `as_good_as`, has only the last step to take
func stands(as_good_as := false) -> bool:
	return _on_spot and (_stood() or as_good_as and (_feet[0].stays or _feet[1].stays))


## whether there is anything to do to the pose his clip has him in (feet()): not once both feet are the clip's again, and he only makes up for
## the time it took him
func poses() -> bool:
	return not _known or absf(_lead) > 0.005 or not _over() or _feet[0].does != ITS_OWN or _feet[1].does != ITS_OWN


# he is as good as round, and goes on
func _over() -> bool:
	return _goes and absf(_body.rem) < 0.14 and absf(_body.spin) < 0.6 and _busy < 0.3


## from KCharFigure, once its clip has posed it: `feet`, each [ankle, how the foot is turned, how far the hip is] in the skeleton's frame, put
## where they are on the ground, and the thighs, the chest and the head turned with them
func feet(feet: Array, dt: float) -> void:
	var fig: KCharFigure = _fig
	var sk := fig.skeleton
	var actor := fig.get_parent() as Node3D
	if actor == null or not actor.position.is_equal_approx(at):        # (somebody else has him now)
		done()
		return
	if fig._clip != _in:                        # (what he does once is over)
		var begins := starts(fig._clip)
		changed(false)
		if not is_nan(begins):
			fig.player.seek(begins)
	var walking := _walks()
	var gait := _gait(fig._clip if walking else _steps)
	if not gait.good:
		return
	var onto := actor.transform * fig.transform * sk.transform
	var back := onto.affine_inverse()
	var size := onto.basis.get_scale().y
	var faces := Quaternion(Vector3.UP, yaw)
	if not _known:
		_known = true
		if _was.is_empty():
			_phase = float(_lifts(gait)) / SAMPLES
		for foot in _feet:
			foot.does = ITS_OWN
			foot.stays = false
			foot.given = 0.0
	var t := maxf(dt, 0.0) * _hurry
	var now := 0.0                             # where in the stride he is, in samples,
	var per := _stride()                       # and how many seconds one takes him now
	var lively := 0.0                          # and how long it is, against the clip's
	if walking:
		now = _sampled(gait)
		per = gait.secs / maxf(_rate / _hurry * fig.cadence, 0.05)
		lively = clampf(Vector2(_body.vx, _body.vz).length() * per * fig.cadence / (float(_legs._own(fig._clip)[0]) * gait.secs), 0.0, 1.0)
	else:
		if not _stood():
			_phase += t / per
		now = fposmod(_phase, 1.0) * SAMPLES
	_per = per
	_trails = gait.trails * size
	var k := int(now)
	var past := now - k
	var rolls := lerpf(SMALL, 1.0, lively)
	var over := _over()
	var way_in := Vector3(_body.vx, 0.0, _body.vz)
	for i in 2:
		var foot := _feet[i]
		var own: Vector3 = onto * (feet[i][0] as Vector3)
		var dev := faces * (feet[i][1] as Quaternion) * foot.flat
		var bent := (foot.flat.inverse() * sk.get_bone_pose_rotation(foot.bones[3]) * foot.toes.inverse()).normalized()
		if foot.does == ITS_OWN and not _was.is_empty():
			own = _was[0] * (_was[1][i][0] as Vector3)
			dev = Quaternion(Vector3.UP, _was[3]) * (_was[1][i][1] as Quaternion) * foot.flat
			bent = (foot.flat.inverse() * (_was[2][i] as Quaternion) * foot.toes.inverse()).normalized()
		var flies: bool = gait.down[i][k] == 0 and not foot.stays
		var stays: float = gait.left[i][k] - past / SAMPLES                       # (strides, where it is)
		var left: float = stays if gait.down[i][k] == 0 else stays + gait.after[i][k]       # until it is to be down again
		var fresh := foot.does == ITS_OWN
		if fresh:
			var on_clip: float = 1.0 - stays / gait.whole[i][k]
			if over or flies and on_clip > (0.6 if _goes else (0.9 if walking else 1.0)):      # (one that is nearly down comes down where it is going)
				foot.goal = own
				continue
			_plant(foot, own, dev, size)
			foot.bend = bent
			if flies:
				foot.does = FLIES
				foot.spot = own
				foot.goal = Vector3.INF
				foot.all = gait.whole[i][k]
				if _was.is_empty():                   # (it is where the clip has it by the end of this frame: a frame's way that it is ahead)
					foot.all *= 1.0 - minf(t / per / maxf(stays, 1e-3), 0.9)
				foot.on = on_clip
		if _halts:
			if foot.does == STANDS and not foot.stays and absf(_body.rem) < 0.25:
				var ends := _ends(i, 0.0, size)
				foot.stays = absf(wrapf(foot.way - float(ends[1]), -PI, PI)) < 0.17 and Vector2(foot.spot.x - ends[0].x, foot.spot.z - ends[0].z).length() < NEXT_TO * size
				flies = flies and not foot.stays
			elif _stops and (foot.does == FLIES or foot.does == COMES_HOME):
				if foot.does == COMES_HOME:                # (it is where it was drawn)
					foot.does = FLIES
					foot.spot = foot.drawn
				foot.goal = Vector3.INF
				foot.short = foot.spot + way_in * (0.3 * per * (1.0 - smoothstep(0.0, 1.0, foot.on)))
				foot.ends = false
				if absf(_body.rem) < 0.25:
					var by: Vector3 = _ends(i, left * per, size)[0] - foot.spot
					foot.ends = by.dot(way_in.normalized()) > -DRAWS * size and Vector2(by.x, by.z).length() < 0.03 + 3.0 * left * per
				foot.halts = not foot.ends
		var hip := onto * fig._gp(foot.bones[0]).origin
		var reach := (sk.get_bone_pose_position(foot.bones[1]).length() + sk.get_bone_pose_position(foot.bones[2]).length()) * REACH * size
		var up := 0.0
		if foot.does == STANDS:
			foot.tilt = _tips(foot.tilt, foot.rests if foot.stays else Quaternion().slerp(gait.tilt[i][k], rolls), t)
			if not foot.stays:
				up = _reaches(foot, hip, reach, size)
				if up > HEEL_UP:                       # (lifted a little early, if the other one has him)
					up = HEEL_UP
					flies = flies or left < gait.after[i][k] + EARLY and (_feet[1 - i].does == STANDS or _feet[1 - i].does == ITS_OWN and gait.down[1 - i][k] == 1)
			if flies:
				foot.tilt = foot.tilt * Quaternion(Vector3.RIGHT, up)
				foot.spot = _ankle(foot, foot.tilt, size)
				foot.does = COMES_HOME if over else FLIES
				foot.all = left
				foot.on = 0.0
				foot.halts = false
				foot.ends = false
				foot.nears = false
		elif gait.down[i][k] == 1 and foot.on >= 1.0:
			if foot.does == COMES_HOME:
				foot.does = ITS_OWN
				continue
			_plant(foot, foot.spot, Quaternion(Vector3.UP, foot.way) * foot.tilt, size, foot.stays)
		var long: float = gait.after[i][k]             # and how long it is to stay there
		if gait.down[i][k] == 1:
			long = gait.whole[i][k]
			if left > foot.all + 0.1:                  # (its time is up)
				long = stays
				left = 0.0
		var on := clampf(1.0 - (left - t / per) / foot.all, 0.0, 1.0) if foot.all > 0.0 else 1.0      # (by the end of this frame)
		var clear := maxf(lerpf(gait.clear[i][k], gait.clear[i][(k + 1) % gait.clear[i].size()], past), OFF_FLOOR * minf(1.0, 12.0 * minf(on, 1.0 - on)))
		var ankle: Vector3
		var turn: Quaternion
		match foot.does:
			STANDS:
				var twist := wrapf(foot.way - yaw, -PI, PI)
				if absf(twist) > foot.most and not foot.stays:
					var to_ball := Vector3(foot.ball.x, 0.0, foot.ball.z) * size
					foot.spot += Quaternion(Vector3.UP, foot.way) * to_ball
					foot.way = yaw + clampf(twist, -foot.most, foot.most)
					foot.spot -= Quaternion(Vector3.UP, foot.way) * to_ball
				var tilt := foot.tilt * Quaternion(Vector3.RIGHT, up)
				ankle = _ankle(foot, tilt, size)
				turn = Quaternion(Vector3.UP, foot.way) * tilt
				# (its toes lie flat under a heel that is up, and come round to that; but not so slowly that a heel that goes up fast has them in the ground)
				var flat := Quaternion().slerp(tilt.inverse(), smoothstep(-0.01, 0.01, (tilt * foot.heel).y - (tilt * foot.ball).y))
				foot.bend = foot.bend.slerp(flat, 1.0 if fresh else minf(1.0, t / 0.04))
				if ankle.y - at.y + (tilt * (foot.joint + foot.bend * foot.tip)).y * size < -INTO:
					foot.bend = flat
				if foot.stays and not walking:          # (the clip he stands in has begun: it goes on as that has it, whatever else is still mixed into it)
					foot.given = minf(1.0, foot.given + t / GIVES)
					var w := smoothstep(0.0, 1.0, foot.given)
					var stands: Array = _standing(fig._clip, fig.player.current_animation_position)[i]
					ankle = ankle.lerp(_placed(stands[0], size), w)
					turn = turn.slerp(Quaternion(Vector3.UP, _faces) * (stands[1] as Quaternion), w)
					foot.bend = foot.bend.slerp(stands[2], w)
			FLIES, COMES_HOME:
				var lands := _lands(i, gait, left * per, long * per, size, hip, reach)
				foot.last = lands[2]
				var share := _share(foot.on, on)
				foot.rests = lands[3] if bool(lands[2]) else Quaternion()
				foot.tilt = _tips(foot.tilt, foot.rests if foot.rests.w < 0.99 else Quaternion().slerp(gait.tilt[i][k], rolls), t)
				foot.bend = foot.bend.slerp(Quaternion().slerp(gait.bend[i][k], rolls), minf(1.0, t / 0.06))
				# (where that is going to be is not looked for any more as it comes down)
				var looks := 1.0 if bool(lands[2]) or foot.on <= 0.0 or foot.goal == Vector3.INF else 1.0 - smoothstep(0.4, 0.9, on)
				foot.points = lands[1] if looks == 1.0 else foot.points + wrapf(float(lands[1]) - foot.points, -PI, PI) * looks
				var turned := wrapf(foot.way - _body.yaw, -PI, PI)           # (the way round that he goes himself, and not the shorter)
				foot.way = _body.yaw + turned + (foot.points - _body.yaw - turned) * share
				var was := foot.spot
				foot.spot = lands[0] if looks == 1.0 else foot.goal.lerp(lands[0], looks)
				foot.goal = foot.spot
				var to := _ankle(foot, foot.tilt, size)
				var by := (to - was) * Vector3(1, 0, 1) * share
				by *= minf(1.0, (DARTS * size + 2.0 * Vector2(_body.vx, _body.vz).length()) * t / maxf(by.length(), 1e-5))
				ankle = _past(was + by, _feet[1 - i].spot, APART * size * sin(PI * on))
				ankle.y = at.y + (lerpf(LIFTS * (1.0 - pow(1.0 - 2.0 * on, 4.0)), clear, lively) - _lowest(foot, foot.tilt, foot.bend)) * size
				foot.spot = ankle
				if on >= 1.0 and bool(lands[2]) and Vector2(to.x - ankle.x, to.z - ankle.z).length() < 0.03:      # (it is down)
					_plant(foot, ankle, Quaternion(Vector3.UP, foot.way) * foot.tilt, size, true)
				turn = Quaternion(Vector3.UP, foot.way) * foot.tilt
				if foot.does == COMES_HOME:             # (and is the clip's from then on)
					var w := smoothstep(0.0, 1.0, on)
					ankle = ankle.lerp(own, w)
					turn = turn.slerp(dev, w)
					foot.bend = foot.bend.slerp(bent, on)
					ankle.y = maxf(ankle.y, at.y + (clear * minf(1.0, 4.0 * on) - _lowest(foot, turn, foot.bend)) * size)
		if fresh:
			foot.high = own.y - ankle.y
		if foot.does != STANDS:                 # (one that is lifted is off the ground at once)
			foot.high = maxf(foot.high, 0.0)
		if absf(foot.high) > 1e-3:
			ankle.y += foot.high
			foot.high *= exp(-t / SINKS)
		foot.on = on
		foot.drawn = ankle
		if foot.does == STANDS:
			foot.goal = foot.spot
		# into the skeleton's frame, and the thigh half the way with it
		var by_way := wrapf(_heading(turn) - _heading(dev), -PI, PI)
		if absf(by_way) > 0.01:
			fig._turn(foot.bones[0], Quaternion(Vector3.UP, 0.5 * by_way))
		feet[i][0] = back * ankle
		feet[i][1] = faces.inverse() * turn * foot.flat.inverse()
		sk.set_bone_pose_rotation(foot.bones[3], (foot.flat * foot.bend * foot.toes).normalized())
	_stops = false
	_was = []
	if _sorts and not walking and _feet[0].does == STANDS and _feet[1].does == STANDS:
		_sorts = false
		_phase = float(_lifts(gait)) / SAMPLES - 0.05
	_lead = lerpf(_lead, _body.spin * LEADS, minf(1.0, t / 0.08))
	if absf(_lead) > 0.005:
		for joint: String in ["Spine", "Spine1", "Spine2"]:
			fig._turn(sk.find_bone(joint), Quaternion(Vector3.UP, _lead / 3.0))
		fig._turn(sk.find_bone("Neck"), Quaternion(Vector3.UP, _lead))


# a foot tipped from one way into another, in no time if it is by little
static func _tips(from: Quaternion, to: Quaternion, t: float) -> Quaternion:
	return from.slerp(to, minf(minf(1.0, t / 0.06), TIPS * t / maxf(from.angle_to(to), 1e-3)))


# the share of the way it has left that a foot does from one moment of its swing to another, for it to go off and come down gently
static func _share(was: float, now: float) -> float:
	if now >= 1.0:
		return 1.0
	return 0.0 if now <= was else 1.0 - (1.0 - now) * (1.0 - now) * (1.0 + 2.0 * now) / ((1.0 - was) * (1.0 - was) * (1.0 + 2.0 * was))


# where foot `i` is to be set down `left` seconds from now, to stand there for `long`: [the spot, which way it points, whether it is to stay there].
# `hip`, where the leg is hung now, and how far it reaches: nobody steps farther than it does then, or than the clip has it do
func _lands(i: int, gait: Gait, left: float, long: float, size: float, hip: Vector3, reach: float) -> Array:
	_then.like(_body)
	var on_way := _after > 0
	var px := _aim.x if on_way else _place_x()
	var pz := _aim.y if on_way else _place_z()
	var to := _aims if on_way else _faces
	var slant := 0.0 if on_way else _slant
	var speed := _goes_at()
	var fx := sin(to + slant) * speed
	var fz := cos(to + slant) * speed
	var on_landing := yaw
	var from := Vector2.ZERO
	for part: float in [left, long * 0.5]:
		var n := ceili(part / 0.08)
		for s in n:
			_then.go(px, pz, to, speed, slant, _side, part / n)
			px += fx * part / n
			pz += fz * part / n
		if part == left:
			on_landing = _then.yaw
			from = Vector2(_then.x, _then.z) + Vector2(hip.x - at.x, hip.z - at.z).rotated(yaw - on_landing)
	var foot := _feet[i]
	if _halts and foot.halts:
		return [foot.short, on_landing + clampf(float(gait.points[i]), -OPENS, OPENS), false]
	var sent := foot.last or foot.nears or foot.on < 0.5
	if not _goes and (_halts and (foot.ends or _on_spot and absf(_body.rem) < 0.25)
			or sent and absf(wrapf(_faces - _then.yaw, -PI, PI)) < 0.25 and Vector2(px - _then.x, pz - _then.z).length() < 0.08):
		var ends := _ends(i, left, size)
		# (one that is nearly down somewhere else is not dragged there: it takes another step. Nor is one laid on its toes before he goes down on his knees,
		var soon := Vector2(ends[0].x - foot.spot.x, ends[0].z - foot.spot.z).length() < 0.03 + 3.0 * left
		if (sent or foot.ends or soon) and (_on_spot or (ends[3] as Quaternion).w > 0.999):
			ends[1] = on_landing + wrapf(float(ends[1]) - on_landing, -PI, PI)
			# or sent where his leg does not reach before he is down in a lunge)
			var stands := _stands(i, left)
			var hung := Vector3(from.x, hip.y, from.y)
			if _on_spot:
				var fig: KCharFigure = _fig
				hung = hung.lerp(_placed(stands[3], size), clampf(left / _hurry * fig.cadence / maxf(fig._fade_s * (1.0 - fig.in_clip()), 1e-3), 0.0, 1.0))
			foot.nears = foot.nears and foot.on >= 0.5 and not soon \
				or hung.distance_to(_placed(stands[0], size)) > maxf(reach, (stands[3] as Vector3).distance_to(stands[0]) * size + 0.01)
			if foot.nears:
				ends[0] = _within(ends[0], hung, _steps_out(gait, foot, hung.y, reach, size))
				ends[2] = false
			return ends
	var off := gait.under[i]
	var ways := on_landing + clampf(wrapf(_then.yaw + float(gait.points[i]) - on_landing, -PI, PI), -OPENS, OPENS)
	var spot := Vector3(_then.x, at.y, _then.z) + Quaternion(Vector3.UP, _then.yaw) * Vector3(off.x * lerpf(1.0, WIDE, _busy), 0.0, off.y) * size
	return [_within(spot, Vector3(from.x, 0.0, from.y), _steps_out(gait, foot, hip.y, reach, size)), ways, false]


# how far from under a hip that is so high a foot is set down at the most: where the leg reaches the ground, or as far as the clip has it do
func _steps_out(gait: Gait, foot: Foot, hip_y: float, reach: float, size: float) -> float:
	var high := hip_y - at.y + foot.ball.y * size
	return maxf(gait.steps * size, sqrt(maxf(0.0, reach * reach - high * high)))


# a spot on the ground, or the one on the way there that is no farther than `most` from under `hip`
func _within(spot: Vector3, hip: Vector3, most: float) -> Vector3:
	var by := Vector2(spot.x - hip.x, spot.z - hip.z)
	if by.length() <= most:
		return spot
	by *= most / by.length()
	return Vector3(hip.x + by.x, at.y, hip.z + by.y)


# and where it will be when he stands there: as the clip he is to stand in has it `left` seconds from now, its sole laid flat; and, last, how it is
# tipped then, if he kneels on it
func _ends(i: int, left: float, size: float) -> Array:
	var stands := _stands(i, left)
	var points := _heading(stands[1])
	var tilt := (Quaternion(Vector3.UP, -points) * (stands[1] as Quaternion)).normalized()
	var by := _rolled(_feet[i], points, tilt)
	return [_placed((stands[0] as Vector3) - Vector3(by.x, 0.0, by.z), size), _faces + points, true, tilt if (tilt * Vector3.UP).y < TIPPED else Quaternion()]


func _stands(i: int, left: float) -> Array:
	var fig: KCharFigure = _fig
	return (_standing(fig._clip, fig.player.current_animation_position + left / _hurry) if _on_spot else _standing(_wants, 0.0))[i]


# where a point of his figure, `p` in the skeleton's frame, is when he stands at the town's place for him and faces as he is to
func _placed(p: Vector3, size: float) -> Vector3:
	var o := Quaternion(Vector3.UP, _faces) * p * size
	return Vector3(_place_x() + o.x, at.y + o.y + (_fig as KCharFigure).skeleton.position.y, _place_z() + o.z)


# a foot in the air is kept clear of the other
static func _past(p: Vector3, other: Vector3, gap: float) -> Vector3:
	var by := Vector2(p.x - other.x, p.z - other.z)
	var is_off := by.length()
	if is_off >= gap or is_off < 1e-4:
		return p
	by *= gap / is_off
	return Vector3(other.x + by.x, p.y, other.z + by.y)


# a foot set down where it is: its ankle there, turned so
func _plant(foot: Foot, ankle: Vector3, turn: Quaternion, size: float, stays := false) -> void:
	foot.does = STANDS
	foot.stays = stays
	foot.way = _heading(turn)
	foot.most = maxf(TWIST, absf(wrapf(foot.way - yaw, -PI, PI)))
	foot.tilt = (Quaternion(Vector3.UP, -foot.way) * turn).normalized()
	var by := _rolled(foot, foot.way, foot.tilt)
	foot.spot = Vector3(ankle.x - by.x * size, at.y, ankle.z - by.z * size)


# where the ankle of a foot on the ground is, tipped over its heel or its ball
func _ankle(foot: Foot, tilt: Quaternion, size: float) -> Vector3:
	var by := _rolled(foot, foot.way, tilt)
	return Vector3(foot.spot.x + by.x * size, at.y + by.y * size, foot.spot.z + by.z * size)


# how far further the heel of a foot on the ground has to come up for a leg `reach` long to reach it from the hip, radians (HEEL_UP and more: that
# does not do)
func _reaches(foot: Foot, hip: Vector3, reach: float, size: float) -> float:
	var flat := _ankle(foot, foot.tilt, size)
	if flat.distance_to(hip) <= reach or (hip - flat).dot(Quaternion(Vector3.UP, foot.way) * Vector3(0, 0, 1)) < 0.0:
		return 0.0
	var few := 0.0
	var many := HEEL_UP + 0.1
	for n in 7:
		var mid := 0.5 * (few + many)
		if _ankle(foot, foot.tilt * Quaternion(Vector3.RIGHT, mid), size).distance_to(hip) > reach:
			few = mid
		else:
			many = mid
	return many


# the lowest point of a foot, from its ankle: its heel, its ball or the end of its toes
static func _lowest(foot: Foot, tilt: Quaternion, bend: Quaternion) -> float:
	return minf(minf((tilt * foot.heel).y, (tilt * foot.ball).y), (tilt * (foot.joint + bend * foot.tip)).y)


# how far an ankle goes as its foot is tipped by `tilt` from lying flat; y, how high it is then
static func _rolled(foot: Foot, way: float, tilt: Quaternion) -> Vector3:
	var heel := tilt * foot.heel
	var ball := tilt * foot.ball
	var s := smoothstep(-0.01, 0.01, heel.y - ball.y)
	var by := Quaternion(Vector3.UP, way) * (foot.heel.lerp(foot.ball, s) - heel.lerp(ball, s))
	by.y = -minf(heel.y, ball.y)
	return by


# which way a foot points, by the line across it: that stays level as the heel comes up
static func _heading(turn: Quaternion) -> float:
	var across := turn * Vector3.RIGHT
	return atan2(-across.z, across.x)


# ---- what a clip does with its feet

# each foot on this figure's own joints
static func _shape(fig: KCharFigure) -> Array[Foot]:
	var rest := KChar.fk(fig.skel, fig.morph["t"])
	var ground := -fig.skeleton.position.y / fig.size
	var out: Array[Foot] = []
	for side: String in ["Left", "Right"]:
		var f := fig.skeleton.find_bone(side + "Foot")
		var ankle: Vector3 = rest["P"][f]
		var ball: Vector3 = rest["P"][fig.skeleton.find_bone(side + "ToeBase")]
		var foot := Foot.new()
		foot.flat = (rest["R"][f] as Quaternion).normalized().inverse()
		foot.toes = (rest["R"][fig.skeleton.find_bone(side + "ToeBase")] as Quaternion).normalized()
		foot.heel = Vector3(0.0, ground - ankle.y, -0.045)
		foot.ball = Vector3(ball.x - ankle.x, ground - ankle.y, ball.z - ankle.z)
		foot.joint = ball - ankle
		foot.tip = Vector3(0.0, ground - ball.y, 0.055)
		for joint: String in ["UpLeg", "Leg", "Foot", "ToeBase"]:
			foot.bones.append(fig.skeleton.find_bone(side + joint))
		out.append(foot)
	return out


# where in its gait his clip is, in samples
func _sampled(gait: Gait) -> float:
	var player: AnimationPlayer = (_fig as KCharFigure).player
	var n := (gait.down[0] as PackedByteArray).size()
	return fposmod(player.current_animation_position / player.current_animation_length, 1.0) * n


func _gait(clip_name: String) -> Gait:
	if not _of.has(clip_name):
		var key := _key(clip_name)
		if not _gaits.has(key):
			_gaits[key] = _measured(_fig, clip_name) if (_fig as KCharFigure).player.has_animation(clip_name) else Gait.new()
		_of[clip_name] = _gaits[key]
	return _of[clip_name]


# how far from over his feet a clip has him who stands in it, as it begins
func _off(clip_name: String) -> float:
	var key := "off " + clip_name
	if not _of.has(key):
		var feet := _standing(clip_name, 0.0)
		var a := Vector2(feet[0][0].x, feet[0][0].z + 0.05)
		var by := Vector2(feet[1][0].x, feet[1][0].z + 0.05) - a
		_of[key] = (a + by * clampf(-a.dot(by) / maxf(by.length_squared(), 1e-6), 0.0, 1.0)).length()
	return _of[key]


# how a clip has its feet, `when` seconds into it: _posed()
func _standing(clip_name: String, when: float) -> Array:
	if _asked[1] == when and _asked[0] == clip_name:
		return _asked[2]
	var fig: KCharFigure = _fig
	var res := clip_name if fig.player.has_animation(clip_name) else "walk"      # (as KratorSimCrowd._resolve_anim)
	var a := fig.player.get_animation(res)
	if not _of.has(a):
		_of[a] = _tracks(fig, a)
	_asked = [clip_name, when, _posed(fig, a, _of[a], _feet, fmod(when, a.length) if a.loop_mode != Animation.LOOP_NONE else minf(when, a.length), fig.hips_scale(res))]
	return _asked[2]


func _key(clip_name: String) -> String:
	var fig: KCharFigure = _fig
	var t: Array = fig.morph["t"]
	var leg := (t[fig.skeleton.find_bone("LeftLeg")] as Vector3).length() + (t[fig.skeleton.find_bone("LeftFoot")] as Vector3).length()
	return "%s %s %.2f %.2f" % [fig.body, clip_name, leg, fig.hips_scale(clip_name)]


# the ankles, how the feet are turned against how they are at rest, the toes against them, and the hips' joints, `when` seconds into a clip, on the
# figure's own joints
static func _posed(fig: KCharFigure, a: Animation, tracks: Array, shape: Array[Foot], when: float, hips_scale: float) -> Array:
	var t: Array = fig.morph["t"]
	var out := []
	for i in 2:
		var g := Transform3D.IDENTITY
		var hip := Vector3.ZERO
		for k in 4:
			var b: int = tracks[i][k][0]
			var track: int = tracks[i][k][1]
			var o: Vector3 = t[b]
			if k == 0 and int(tracks[i][4]) >= 0:
				o += (a.position_track_interpolate(tracks[i][4], when) - KChar._v(fig.skel["joints"][b]["t"])) * hips_scale
			g = g * Transform3D(Basis(a.rotation_track_interpolate(track, when) if track >= 0 else KChar._q(fig.skel["joints"][b]["r"])), o)
			if k == 1:
				hip = g.origin
		var toes: int = tracks[i][5]
		var bend: Quaternion = a.rotation_track_interpolate(toes, when) if toes >= 0 else KChar._q(fig.skel["joints"][shape[i].bones[3]]["r"])
		out.append([g.origin, (g.basis.get_rotation_quaternion() * shape[i].flat).normalized(), (shape[i].flat.inverse() * bend * shape[i].toes.inverse()).normalized(), hip])
	return out


static func _tracks(fig: KCharFigure, a: Animation) -> Array:
	var out := []
	for side: String in ["Left", "Right"]:
		var leg := []
		for joint: String in ["Hips", side + "UpLeg", side + "Leg", side + "Foot"]:
			leg.append([fig.skeleton.find_bone(joint), a.find_track(NodePath("Skeleton3D:" + joint), Animation.TYPE_ROTATION_3D)])
		leg.append(a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D))
		leg.append(a.find_track(NodePath("Skeleton3D:" + side + "ToeBase"), Animation.TYPE_ROTATION_3D))
		out.append(leg)
	return out


static func _measured(fig: KCharFigure, clip_name: String) -> Gait:
	var out := Gait.new()
	var a := fig.player.get_animation(clip_name)
	var shape := _shape(fig)
	var tracks := _tracks(fig, a)
	var n := KCharLaden.strides(clip_name) * SAMPLES
	out.secs = a.length / KCharLaden.strides(clip_name)
	var posed := []
	for s in n:
		posed.append(_posed(fig, a, tracks, shape, a.length * s / n, fig.hips_scale(clip_name)))
	var ground := -fig.skeleton.position.y / fig.size
	for i in 2:
		var down := PackedByteArray()
		for s in n:
			var ankle: Vector3 = posed[s][i][0]
			var turn: Quaternion = posed[s][i][1]
			# (one on the ground goes back under the hips)
			down.append(int(ankle.y + minf((turn * shape[i].heel).y, (turn * shape[i].ball).y) < ground + 0.015
				and (posed[(s + 1) % n][i][0] as Vector3).z < (posed[s - 1][i][0] as Vector3).z))
		_tidy(down, SAMPLES / 8)
		if not (0 in down) or not (1 in down):
			return out
		var left := PackedFloat32Array()
		var whole := PackedFloat32Array()
		var after := PackedFloat32Array()
		for s in n:
			var fore := 1
			while down[(s + fore) % n] == down[s]:
				fore += 1
			var aft := 0
			while down[posmod(s - aft - 1, n)] == down[s]:
				aft += 1
			var then := 1
			while down[(s + fore + then) % n] != down[s]:
				then += 1
			left.append(float(fore) / SAMPLES)
			whole.append(float(fore + aft) / SAMPLES)
			after.append(float(then) / SAMPLES)
		var mid := Vector2.ZERO
		var points := 0.0
		var amid := 0
		for s in n:
			if down[s] == 1 and down[s - 1] == 0:
				var by: Vector3 = posed[s][i][0] - posed[s][i][3]
				out.steps = maxf(out.steps, 1.1 * Vector2(by.x, by.z).length())
			if down[s] == 1 and down[(s + 1) % n] == 0:
				var points_so := _heading(posed[s][i][1])
				var by: Vector3 = posed[s][i][0] - posed[s][i][3] - _rolled(shape[i], points_so, (Quaternion(Vector3.UP, -points_so) * (posed[s][i][1] as Quaternion)).normalized())
				out.trails = maxf(out.trails, Vector2(by.x, by.z).length())
			if down[s] == 1 and absf(left[s] / whole[s] - 0.5) < 0.12:
				mid += Vector2((posed[s][i][0] as Vector3).x, (posed[s][i][0] as Vector3).z)
				points += _heading(posed[s][i][1])
				amid += 1
		out.under[i] = mid / amid
		out.points[i] = points / amid
		var tilt: Array[Quaternion] = []
		var bend: Array[Quaternion] = []
		var clear := PackedFloat32Array()
		for s in n:
			tilt.append((Quaternion(Vector3.UP, -float(out.points[i])) * (posed[s][i][1] as Quaternion)).normalized())
			bend.append(posed[s][i][2])
			clear.append(0.0 if down[s] == 1 else maxf(0.0, (posed[s][i][0] as Vector3).y + _lowest(shape[i], tilt[s], bend[s]) - ground))
		out.down.append(down)
		out.left.append(left)
		out.whole.append(whole)
		out.after.append(after)
		out.tilt.append(tilt)
		out.bend.append(bend)
		out.clear.append(clear)
	out.good = true
	return out


# what goes on for less than `least` samples is no step
static func _tidy(down: PackedByteArray, least: int) -> void:
	var n := down.size()
	for what in [0, 1]:
		for s in n:
			if down[s] != what or down[s - 1] == what:
				continue
			var long := 1
			while long < n and down[(s + long) % n] == what:
				long += 1
			if long < least:
				for k in long:
					down[(s + k) % n] = 1 - what
