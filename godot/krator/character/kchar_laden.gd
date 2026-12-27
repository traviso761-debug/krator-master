extends RefCounted
## The walk of somebody with a load, made once as the clips are loaded (KCharFigure.clip_library), for everybody on that body.
##
## Meshy's walk with a heavy load (walk_carry) is a shuffle: six small steps in six and a half seconds, a third of a metre a second. At the
## pace a porter goes at it would have to run four times as fast. So there is a second one for a walker's pace, walk_laden: the hips and
## the legs of `walk` under the back, the head and the arms of walk_carry, its steps shorter and lower: the load hangs where the knees
## would come up. Which of the two a carrier takes goes by the speed (KCharStride.gait); who asks for walk_carry need not know.
##
## The load stays where walk_carry holds it: the lowest joint of the spine keeps its turn in the figure's own space whatever the
## hips under it do, and every joint above it its own turn. The two clips go step for step: at any share of their length the same foot is
## ahead and the load at the same place in its swing, so a carrier goes from the one into the other in the middle of a stride.
##
## With what one can take in his arms, a crate or a cask, he walks as anybody walks, and the clip that was made for it (ual_carry) does not: it bounces
## along at half a metre a second, his face to the sky. walk_armful is all of `walk`, its steps as long, under the trunk and the arms of somebody who
## stands with his load (KCharStand's form of ual_carry), his hands lower, so that he sees over it. When he stops, he has it where he had it as he went.
##
## walk_pack is that for a load on his back (KCharPack): all of `walk` under the bent back of walk_tumpline, his fists on the band at his temples.
##
## And he bends his knees for either, as he sets it down and as he takes it up: low_armful and low_pack are the hips and the legs of somebody who lifts a stone,
## when he is lowest, under the trunk and the arms that he stands with; with a load in his arms he is bent forward as far as it takes his hands to come down.
const KCharLaden := preload("res://krator/character/kchar_laden.gd")
const KCharTread := preload("res://krator/character/kchar_tread.gd")

const STANDS := "stand_"         # and the walk: what somebody stands in (KCharStand.NAME)
# the clip made -> whose legs it has, whose load, and how many strides that one is long; and "stands", if he has it as somebody who stands in that
const MADE := {"walk_laden": {"legs": "walk", "load": "walk_carry", "strides": 3},
	"walk_armful": {"legs": "walk", "load": "ual_carry", "strides": 1, "stands": "stand_ual_carry"},
	"walk_pack": {"legs": "walk", "load": "walk_tumpline", "strides": 1, "stands": "stand_walk_tumpline", "band": true}}
# and the clip of a load -> the walk that takes over from its shuffle
const WALK_WITH := {"walk_carry": "walk_laden"}
const LEGS := ["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]
# how much of the swing its trunk and its arms have there is left. A porter's strides come 1.7 times as fast as the shuffle's: swung a
# third as far, the load pulls at him no harder
const SWING := 0.35
# the steps are so much of the walk's steps long, the foot rolls so much of its roll from heel to toe, and it swings no higher than so many
# metres (near the floor it clears as much as in the walk)
const LONG := 0.75
const ROLL := 0.5
const HIGH := 0.15
# with a load in his arms: his trunk and his head do so much of what they do in the walk, and his wrists are so many metres farther apart, higher and
# farther ahead, for a man's ARM, than in ual_carry. There a cask hides his face
const SWAYS := 0.3
const HANDS := Vector3(0.05, -0.19, -0.04)
const ARM := 0.537
# with one on his back: what he has in either fist is there by his head, metres from its joint as it is turned (in walk_tumpline his fists are in his
# cheeks); and there in his hand, from the wrist
const FIST := Vector3(0.122, 0.085, 0.015)
const IN_HAND := Vector3(0.02, 0.056, 0.013)
const TRUNK := ["Hips", "Spine", "Spine1", "Spine2", "Neck", "Head"]      # each on the one before it
# what he goes in with a load -> what he is in when he is down at it; and the clip whose legs he has there
const LOW := {"walk_armful": "low_armful", "walk_pack": "low_pack"}
const LIFTS := "sport_stone_lift"
# his wrists are there, for a man's ARM: so far to either side, so high over the ground, and so far ahead of the knee that is farther ahead (KCharPosture
# bends him another ten degrees or so, and they come down to it); and his head goes forward with his chest by so much of what that is bent
const DOWN := Vector3(0.13, 0.30, 0.08)
const NODS := 0.5
const BOWS := 60.0                # degrees: no further than this


## the walks with a load added to a body's clips, those of them whose own clips are in it; with walk_armful comes what he stands in
static func add(lib: AnimationLibrary, sk: Skeleton3D) -> void:
	for nm: String in MADE:
		var of: Dictionary = MADE[nm]
		var load: String = of.get("stands", of["load"])
		if lib.has_animation(nm) or not lib.has_animation(of["legs"]) or not lib.has_animation(load):
			continue
		var legs := lib.get_animation(of["legs"])
		if of.has("stands"):
			var stands := _hands_there(lib.get_animation(load), sk, of.has("band"))
			lib.add_animation(STANDS + nm, stands)
			lib.add_animation(nm, _under(stands, legs, sk))
			continue
		var a := _made(legs, lib.get_animation(load), of["strides"], sk)
		if a != null:
			lib.add_animation(nm, a)
	if not lib.has_animation(LIFTS):
		return
	var lowest := _lowest(lib.get_animation(LIFTS))
	for clip: String in LOW:
		if not lib.has_animation(LOW[clip]) and lib.has_animation(STANDS + clip):
			var a := _under(lib.get_animation(STANDS + clip), lowest, sk)
			if not MADE[clip].has("band"):
				_bent_down(a, sk)
			lib.add_animation(LOW[clip], a)


## how many strides a clip is long, left foot to left foot
static func strides(clip: String) -> int:
	return MADE[clip]["strides"] if MADE.has(clip) else (MADE[WALK_WITH[clip]]["strides"] if WALK_WITH.has(clip) else 1)


## whether somebody in `clip` is down at a load, or under it
static func bends(clip: String) -> bool:
	return clip.begins_with("low_")


## what is on record for a clip (clips.json's, posture.json's), by clip: the made ones have what the clip of their load has
static func records(by_clip: Dictionary) -> void:
	for nm: String in MADE:
		var of: Variant = by_clip.get(MADE[nm]["load"])
		for made: String in [nm, STANDS + nm] if MADE[nm].has("stands") else [nm]:
			if of is Dictionary and not by_clip.has(made):
				var rec := (of as Dictionary).duplicate()
				if made != nm:
					rec.erase("derive")              # (nobody goes anywhere in what he stands in, though his load's own clip is a walk)
				if rec.has("key"):
					rec["key"] = made
				by_clip[made] = rec
	for clip: String in LOW:
		var low: String = LOW[clip]
		var of: Variant = by_clip.get(clip)
		if of is Dictionary and not by_clip.has(low):
			var rec := (of as Dictionary).duplicate()
			rec.erase("derive")                      # (he goes nowhere in it)
			if rec.has("key"):
				rec["key"] = low
			by_clip[low] = rec


# ---- a load in his arms, or on his back

# somebody who stands as `stands` has him, with his wrists by HANDS from where they are there, or his fists at the ends of a band over his head, and his
# hands turned as they are
static func _hands_there(stands: Animation, sk: Skeleton3D, band: bool) -> Animation:
	var out: Animation = stands.duplicate(true)
	var turned := _turned(stands, 0.0, sk)
	var chest: Quaternion = turned[TRUNK.find("Spine2")]
	var head := chest * sk.get_bone_rest(sk.find_bone("Neck")).origin + turned[TRUNK.find("Neck")] * sk.get_bone_rest(sk.find_bone("Head")).origin
	for side: String in ["Left", "Right"]:
		var arm := Arm.new(stands, sk, side, chest)
		var his := Vector3(1.0 if side == "Left" else -1.0, 1.0, 1.0) * (arm.upper + arm.fore) / ARM
		arm.reach(out, head + turned[TRUNK.find("Head")] * (FIST * his) - arm.turns[3] * (IN_HAND * his) if band else arm.joints[3] + HANDS * his, arm.turns[3])
	return out


# somebody who has his knees bent with his load as he stands with it, bent forward from there until his wrists are where DOWN says, his hands turned as they were
static func _bent_down(a: Animation, sk: Skeleton3D) -> void:
	var was := _turned(a, 0.0, sk)
	var hands: Array[Quaternion] = []
	var knees := -INF
	for side: String in ["Left", "Right"]:
		hands.append(Arm.new(a, sk, side, was[3]).turns[3])
		var thigh := sk.get_bone_rest(sk.find_bone(side + "UpLeg"))
		var i := a.find_track(NodePath("Skeleton3D:" + side + "UpLeg"), Animation.TYPE_ROTATION_3D)
		knees = maxf(knees, (was[0] * (thigh.origin + (a.track_get_key_value(i, 0) as Quaternion) * sk.get_bone_rest(sk.find_bone(side + "Leg")).origin)).z)
	var hips: Vector3 = a.track_get_key_value(a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D), 0)
	for bows in range(0, int(BOWS) + 1, 2):
		var is_there := true
		var turned: Array[Quaternion] = was.duplicate()
		var chest := hips                            # (where it is)
		for j in range(1, TRUNK.size()):
			turned[j] = Quaternion(Vector3.RIGHT, deg_to_rad(bows * (j / 3.0 if j < 4 else NODS))) * was[j]
			if j < 4:
				chest += turned[j - 1] * sk.get_bone_rest(sk.find_bone(TRUNK[j])).origin
		var to: Array[Vector3] = []
		var arms: Array[Arm] = []
		for side: String in ["Left", "Right"]:
			var arm := Arm.new(a, sk, side, turned[3])
			var his := (arm.upper + arm.fore) / ARM
			arms.append(arm)
			to.append(Vector3(DOWN.x * (1.0 if side == "Left" else -1.0), DOWN.y, 0.0) * his + Vector3(0.0, 0.0, hips.z + knees + DOWN.z * his) - chest)
			is_there = is_there and to[-1].distance_to(arm.joints[1]) < 0.97 * (arm.upper + arm.fore)
		if not is_there and bows + 2 <= int(BOWS):
			continue
		for j in range(1, TRUNK.size()):
			_only(a, TRUNK[j], turned[j - 1].inverse() * turned[j])
		for i in 2:
			arms[i].reach(a, to[i], hands[i])
		return


# a clip that has `joint` turned by `q` from the one under it all along
static func _only(a: Animation, joint: String, q: Quaternion) -> void:
	var i := a.find_track(NodePath("Skeleton3D:" + joint), Animation.TYPE_ROTATION_3D)
	if i < 0:
		i = a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(i, NodePath("Skeleton3D:" + joint))
	for k in range(a.track_get_key_count(i) - 1, -1, -1):
		a.track_remove_key(i, k)
	a.track_insert_key(i, 0.0, q.normalized())


## an arm as a clip has it when it begins, on a chest that is turned so; from where his shoulders hang on that
class Arm:
	const PARTS := ["Shoulder", "Arm", "ForeArm", "Hand"]
	var side := ""
	var joints: Array[Vector3] = []
	var turns: Array[Quaternion] = []
	var upper := 0.0
	var fore := 0.0

	func _init(a: Animation, sk: Skeleton3D, which: String, chest: Quaternion) -> void:
		side = which
		var at := Vector3.ZERO
		var q := chest
		for part: String in PARTS:
			var rest := sk.get_bone_rest(sk.find_bone(side + part))
			var i := a.find_track(NodePath("Skeleton3D:" + side + part), Animation.TYPE_ROTATION_3D)
			at += q * rest.origin
			q = q * (a.track_get_key_value(i, 0) as Quaternion if i >= 0 else rest.basis.get_rotation_quaternion())
			joints.append(at)
			turns.append(q)
		upper = joints[2].distance_to(joints[1])
		fore = joints[3].distance_to(joints[2])

	## bent so in `out` that his wrist is at `to`, his hand turned so: his elbow bends as it has to, on its own side
	func reach(out: Animation, to: Vector3, hand: Quaternion) -> void:
		var shoulder := joints[1]
		var elbow := joints[2]
		var way := (to - shoulder).normalized()
		var far := clampf(to.distance_to(shoulder), absf(upper - fore) + 0.001, (upper + fore) * 0.995)
		var along := (upper * upper - fore * fore + far * far) / (2.0 * far)
		var pole := elbow - shoulder
		pole = (pole - way * way.dot(pole)).normalized()
		var bent := shoulder + way * along + pole * sqrt(maxf(0.0, upper * upper - along * along))
		var arm := Quaternion((elbow - shoulder).normalized(), (bent - shoulder).normalized()) * turns[1]
		var forearm := Quaternion((joints[3] - elbow).normalized(), (shoulder + way * far - bent).normalized()) * turns[2]
		KCharLaden._only(out, side + "Arm", turns[0].inverse() * arm)
		KCharLaden._only(out, side + "ForeArm", arm.inverse() * forearm)
		KCharLaden._only(out, side + "Hand", forearm.inverse() * hand)


# somebody who stays as `a` has him when his hips are lowest
static func _lowest(a: Animation) -> Animation:
	var hips := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var when := 0.0
	var least := INF
	for k in a.track_get_key_count(hips):
		var high: float = (a.track_get_key_value(hips, k) as Vector3).y
		if high < least:
			least = high
			when = a.track_get_key_time(hips, k)
	var out := Animation.new()
	out.length = 1.0
	out.loop_mode = Animation.LOOP_LINEAR
	for i in a.get_track_count():
		var to := out.add_track(a.track_get_type(i))
		out.track_set_path(to, a.track_get_path(i))
		var has: Variant
		match a.track_get_type(i):
			Animation.TYPE_POSITION_3D:
				has = a.position_track_interpolate(i, when)
			Animation.TYPE_ROTATION_3D:
				has = a.rotation_track_interpolate(i, when)
			_:
				has = a.track_get_key_value(i, a.track_find_key(i, when))
		for at: float in [0.0, out.length]:
			out.track_insert_key(to, at, has)
	return out


# the walk `legs` under somebody who stands with his load as `stands` has him: his trunk and his head, each turned in his own space as it is there, go
# with his steps by SWAYS, and his arms are still
static func _under(stands: Animation, legs: Animation, sk: Skeleton3D) -> Animation:
	var keys := legs.track_get_key_count(legs.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)) - 1
	var goes: Array[Array] = []                      # joint by joint of TRUNK, and key by key: how it is turned in the walk
	for k in keys:
		goes.append(_turned(legs, legs.length * k / keys, sk))
	var still: Array[Array] = []
	for s in 8:
		still.append(_turned(stands, stands.length * s / 8, sk))
	var out := Animation.new()
	out.length = legs.length
	out.loop_mode = Animation.LOOP_LINEAR
	for from: Animation in [legs, stands]:
		for i in from.get_track_count():
			var bone := from.track_get_path(i).get_concatenated_subnames()
			if (bone in LEGS) != (from == legs) or bone in TRUNK and from == stands:
				continue
			var to := out.add_track(from.track_get_type(i))
			out.track_set_path(to, from.track_get_path(i))
			out.track_set_interpolation_type(to, from.track_get_interpolation_type(i))
			for k in from.track_get_key_count(i) if from == legs else 1:
				out.track_insert_key(to, from.track_get_key_time(i, k), from.track_get_key_value(i, k))
	var below: Array[Quaternion] = []
	for k in keys:
		below.append(goes[k][0])
	for j in range(1, TRUNK.size()):
		var back := _mean(goes, j).inverse()
		var as_there := _mean(still, j)
		var to := out.add_track(Animation.TYPE_ROTATION_3D)
		out.track_set_path(to, NodePath("Skeleton3D:" + TRUNK[j]))
		var turns: Array[Quaternion] = []
		for k in keys:
			var q := Quaternion().slerp(((goes[k][j] as Quaternion) * back).normalized(), SWAYS) * as_there
			turns.append((below[k].inverse() * q).normalized())
			below[k] = q
		for k in keys + 1:
			out.track_insert_key(to, legs.length * k / keys, turns[k % keys])
	if legs.has_meta(KCharTread.MENDED):
		out.set_meta(KCharTread.MENDED, true)
	return out


# how the joints of TRUNK are turned in his own space at a moment of a clip
static func _turned(a: Animation, when: float, sk: Skeleton3D) -> Array[Quaternion]:
	var out: Array[Quaternion] = []
	for joint: String in TRUNK:
		var i := a.find_track(NodePath("Skeleton3D:" + joint), Animation.TYPE_ROTATION_3D)
		var q := a.rotation_track_interpolate(i, when) if i >= 0 else sk.get_bone_rest(sk.find_bone(joint)).basis.get_rotation_quaternion()
		out.append(q if out.is_empty() else out[-1] * q)
	return out


# joint `j` of TRUNK as it is turned all in all in what _turned gives of several moments
static func _mean(moments: Array[Array], j: int) -> Quaternion:
	var first: Quaternion = moments[0][j]
	var sum := Quaternion(0.0, 0.0, 0.0, 0.0)
	for turns in moments:
		var q: Quaternion = turns[j]
		sum += q if q.dot(first) >= 0.0 else -q
	return sum.normalized()


# ---- a load that hangs at his knees

# the walk `legs`, its steps shorter, under the back, the head and the arms of the shuffle `load`
static func _made(legs: Animation, load: Animation, strides: int, sk: Skeleton3D) -> Animation:
	var place := legs.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var hips := legs.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	var load_hips := load.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	var first := _first(legs, load, strides, sk)
	if first < 0 or load_hips < 0:
		return null
	var n := legs.track_get_key_count(place) - 1     # (the last key is the first again)
	var keys := n * strides
	var out := Animation.new()
	out.length = legs.length * strides
	out.loop_mode = Animation.LOOP_LINEAR
	for i in legs.get_track_count():
		var path := legs.track_get_path(i)
		var bone := path.get_concatenated_subnames()
		var type := legs.track_get_type(i)
		var from := -1 if bone in LEGS else load.find_track(path, type)
		var to := out.add_track(type)
		out.track_set_path(to, path)
		out.track_set_interpolation_type(to, legs.track_get_interpolation_type(i))
		if from < 0:
			if legs.track_get_key_count(i) != n + 1:
				return null
			for k in keys + 1:
				out.track_insert_key(to, legs.length * k / n, legs.track_get_key_value(i, (k + first) % n))
			continue
		var turns: Array[Quaternion] = []
		var mean := Quaternion(0.0, 0.0, 0.0, 0.0)
		for k in keys:
			var t := load.length * k / keys
			var q := load.rotation_track_interpolate(from, t)
			if bone == "Spine":
				q = load.rotation_track_interpolate(load_hips, t) * q
			if k > 0 and q.dot(turns[0]) < 0.0:
				q = -q
			turns.append(q)
			mean += q
		mean = mean.normalized()
		for k in keys + 1:
			var q := mean.slerp(turns[k % keys], SWING)
			if bone == "Spine":
				q = (legs.track_get_key_value(hips, (k + first) % n) as Quaternion).inverse() * q
			out.track_insert_key(to, legs.length * k / n, q.normalized())
	_step_short(out, sk)
	if legs.has_meta(KCharTread.MENDED):
		out.set_meta(KCharTread.MENDED, true)
	return out


# a walk's steps made shorter and lower (LONG, ROLL, HIGH), the legs solved again to them. The point a foot turns on, its heel or its
# toes' joint, still goes back at one speed all the while it is on the floor. The hips go up and down by the square of a step's length, as
# they do in walking, and ride as high as the legs under them reach: legs that need not bend keep the knees back, and the load goes level
static func _step_short(a: Animation, sk: Skeleton3D) -> void:
	var legs := KCharTread._legs(a, sk)
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	if legs.is_empty():
		return
	var n := legs[0].hip.size()
	var mean := 0.0
	for k in n:
		mean += (a.track_get_key_value(place, k) as Vector3).y / n
	var drop := PackedFloat32Array()
	for k in n:
		drop.append(((a.track_get_key_value(place, k) as Vector3).y - mean) * (1.0 - LONG * LONG))
	for g in legs:
		var mid := 0.0
		for k in n:
			mid += g.hip[k].z / n
		g.clear.resize(n)
		for k in n:
			var foot := g.foot[k]
			var up := KCharTread._pitch(foot)
			var turns_on := g.heel if up > 0.0 else g.joint
			var side := (foot * Vector3.RIGHT).normalized()
			var flat := Quaternion(side, deg_to_rad(up)) * foot * turns_on
			var stands := g.ankle[k] + foot * turns_on - flat     # (where the ankle is with the foot laid flat about that point)
			var high := g.ankle[k].y + g.lowest(foot, g.toes[k])
			g.bears.append(1.0 if high < 0.01 else 0.0)
			g.ahead.append(KCharTread._ahead(foot))
			g.foot[k] = Quaternion(side, deg_to_rad(up * (1.0 - ROLL))) * foot
			g.toes[k] = Quaternion((g.toes[k] * Vector3.RIGHT).normalized(), deg_to_rad(KCharTread._pitch(g.toes[k]) * (1.0 - ROLL))) * g.toes[k]
			var at := stands + flat - g.foot[k] * turns_on
			at.z += (mid - stands.z) * (1.0 - LONG)
			at.y = high / (1.0 + maxf(high, 0.0) / HIGH) - g.lowest(g.foot[k], g.toes[k])
			g.to.append(at)
	var spare := INF                             # what the leg that has the farthest to reach has to spare
	for k in n:
		for g in legs:
			if g.bears[k] > 0.0:
				var by := g.to[k] - g.hip[k]
				spare = minf(spare, by.y + drop[k] + sqrt(maxf(0.0, g.reach * g.reach - by.x * by.x - by.z * by.z)))
	if spare < INF:
		for k in n:
			drop[k] -= spare
	KCharTread._solve(a, legs, drop)


# the key of the walk at which the clip of the load begins, so that the same foot is ahead in both all through; -1 if they cannot be told
static func _first(legs: Animation, load: Animation, strides: int, sk: Skeleton3D) -> int:
	var walk := _apart(KCharTread._legs(legs, sk))
	var haul := _apart(KCharTread._legs(load, sk))
	var n := walk.size()
	var best := 0.0
	var first := -1
	for s in n:
		var alike := 0.0
		for k in haul.size():
			alike += haul[k] * walk[(k * strides * n / haul.size() + s) % n]
		if alike > best:
			best = alike
			first = s
	return first


# how far the left foot is ahead of the right, key by key
static func _apart(legs: Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	if not legs.is_empty():
		for k in legs[0].ankle.size():
			out.append((legs[0].ankle[k] - legs[0].hip[k] - legs[1].ankle[k] + legs[1].hip[k]).z)
	return out
