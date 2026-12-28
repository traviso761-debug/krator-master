extends RefCounted
## Sitting on the ground, legs crossed: put right once as a body's clips are loaded (KCharFigure.clip_library), for everybody who plays them.
##
## `sit_floor` came as a chair's clip, one leg over the other and the hips as high as on a chair, so whoever was told to sit on the ground with
## it sat on nothing, 43 cm up. And the clips that do sit there (DOWN) were made on a standing body: the pelvis turned 43 degrees to the right
## and the chest 15, under a head that looks ahead, and one knee in the ground.
##
## Here every one of them gets the same seat: both buttocks on the ground, the pelvis and the back facing the way the figure does, the knees out
## to the sides and a hand's breadth up, the shins crossed in front with a foot under each. What a clip does above the hips it goes on doing. A
## hand that lay on a leg lies on it still, and none goes into a leg or into the ground.
## So a chair's clip can be sat on the ground with (FLOOR): `sit_floor_talk` is `ual_sit_talk` there, and so on. Whoever sits where there is no
## seat plays one of these; on a chair, a bench or a stool (KSeats) the chair's own.
##
## A body on longer or shorter legs sits as much higher or lower (KCharFigure.hips_scale), and what one wears lies on the ground round it.
## tests/character/ground_sitters_test.gd holds them to it.
const KCharTread := preload("res://krator/character/kchar_tread.gd")

const DOWN := ["sit_crosslegged", "monk_chant_seated", "monk_debate_listen_seated"]
## what sits on the ground -> the clip it does the rest of. `turn`: degrees that one is turned aside by, to the right; `lean`: degrees it leans
## further ahead than on its chair, under a head that stays as it was; `hands`: where the middle of its two hands goes, metres to the left, up and
## ahead of the hips' middle, `palms`: degrees their fingers are turned down by; `left`: the left foot is the outer one (so not all sit alike)
const FLOOR := {
	"sit_floor": {"from": "sit_floor", "lean": 14.0, "hands": Vector3(0.0, 0.13, 0.28), "palms": 24.0, "left": true},
	"sit_floor_talk": {"from": "ual_sit_talk"},
	"sit_floor_drink": {"from": "sit_drink", "turn": 15.0, "left": true},
	"sit_floor_read": {"from": "read"},
	"sit_floor_write": {"from": "write", "hands": Vector3(-0.02, 0.15, 0.30), "left": true},
	"sit_floor_weave": {"from": "weave"},
	"sit_floor_doze": {"from": "dozing"},
}
## a chair's clips that FLOOR makes nothing of -> what comes nearest to them on the ground
const NEAREST := {"sit": "sit_floor", "sit_f": "sit_floor", "ual_sit": "sit_floor", "sit_answer": "sit_floor_talk"}
const MARK := "ground"               # the mark on a clip that sits there: how high over it the hips' joints are, metres

# the seat, for the neutral man; another body's goes by its own thigh's thickness, or its legs' length
const BUTTOCK := 1.02                # of the thigh's thickness at the knee: so high the hips' joints are,
const KNEE := 0.96                   # and of the shin's there: so high a knee is
const HIPS_AT := -0.02               # metres ahead of the figure's origin
const ANKLES := [Vector3(-0.07, 0.072, 0.30), Vector3(0.07, 0.120, 0.345)]     # from under the hips' middle: the inner foot, and the outer over it,
const LEG := 0.886                   # on legs so long, hip to ankle
const POINTS := 30.0                 # degrees the feet point down from square to the shin
const PALM := 0.035                  # metres: half as thick as a hand is, and what the leg it lies on wears
const TIPS := 0.16                   # and so far from the wrist its fingers go

const TRUNK := ["Hips", "Spine", "Spine1", "Spine2"]
const ARM := ["Shoulder", "Arm", "ForeArm", "Hand"]


## what somebody told to play a chair's clip `chair` plays where there is no chair: the same thing sat on the ground. "" for what cannot be
## done there (rowing, milking)
static func of_chair(chair: String) -> String:
	for nm: String in FLOOR:
		if FLOOR[nm]["from"] == chair:
			return nm
	return NEAREST.get(chair, "")


## whether `clip` is one that sits on the ground
static func sits(clip: String) -> bool:
	return FLOOR.has(clip) or clip in DOWN


## the clips of `lib` that sit on the ground laid on it, and those of FLOOR made; `skel` is the body's skeleton.json
static func lay(lib: AnimationLibrary, sk: Skeleton3D, skel: Dictionary) -> void:
	var body := Body.new()
	if not body.read(sk, skel):
		return
	for nm: String in DOWN:
		if lib.has_animation(nm):
			_sit(lib.get_animation(nm), sk, body, {}, true)
	for nm: String in FLOOR:
		var how: Dictionary = FLOOR[nm]
		if not lib.has_animation(how["from"]) or (nm != how["from"] and lib.has_animation(nm)):
			continue
		var a := lib.get_animation(how["from"])
		if nm != how["from"]:
			a = a.duplicate(true)
		if _sit(a, sk, body, how, false) and nm != how["from"]:
			lib.add_animation(nm, a)


## and what clips.json says of the clip each of them is made from, but for its chair
static func data(clip_data: Dictionary) -> void:
	for nm: String in FLOOR:
		var from: String = FLOOR[nm]["from"]
		if nm == from or clip_data.has(nm) or not clip_data.has(from):
			continue
		var c: Dictionary = (clip_data[from] as Dictionary).duplicate(true)
		c["key"] = nm
		c["label"] = "%s, on the ground" % str(c.get("label", from))
		c.erase("scene")
		clip_data[nm] = c


# a body's own measures, metres
class Body:
	var hip: Array[Vector3] = []         # the hips' joints, left and right, from the pelvis' own,
	var middle: Vector3                  # and between them
	var thigh: Array[Vector3] = []       # from the hip to the knee at rest,
	var shin: Array[Vector3] = []        # from the knee to the ankle,
	var foot: Array[Vector3] = []        # and to the toes' joint
	var turned := {}                     # how each bone is turned at rest
	var thick: Array = []                # of a leg: the thigh at the hip and at the knee, the shin at the knee and at the ankle
	var long := 0.0

	func read(sk: Skeleton3D, skel: Dictionary) -> bool:
		for b in sk.get_bone_count():
			turned[b] = sk.get_bone_global_rest(b).basis.get_rotation_quaternion()
		var caps := {}
		for c: Dictionary in skel.get("colliders", []):
			caps[int(c["a"])] = c
		for side: String in ["Left", "Right"]:
			var at: Array[Vector3] = []
			for b: String in ["UpLeg", "Leg", "Foot", "ToeBase"]:
				if sk.find_bone(side + b) < 0:
					return false
				at.append(sk.get_bone_global_rest(sk.find_bone(side + b)).origin)
			hip.append(sk.get_bone_rest(sk.find_bone(side + "UpLeg")).origin)
			thigh.append(at[1] - at[0])
			shin.append(at[2] - at[1])
			foot.append(at[3] - at[2])
			for b: String in ["UpLeg", "Leg"]:
				var c: Dictionary = caps.get(sk.find_bone(side + b), {})
				if c.is_empty():
					return false
				thick.append([float(c.get("ra", c["r"])), float(c.get("rb", c["r"]))])
		middle = (hip[0] + hip[1]) * 0.5
		long = (thigh[0].length() + thigh[1].length() + shin[0].length() + shin[1].length()) * 0.5
		return true


# clip `a` sat down on the ground: `how` as in FLOOR; the trunk and the arms of one of DOWN are `twisted`. -> false if it lacks a track
static func _sit(a: Animation, sk: Skeleton3D, body: Body, how: Dictionary, twisted: bool) -> bool:
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var n := a.track_get_key_count(place) if place >= 0 else 0
	var tracks := {}
	for b: String in TRUNK + ["Neck"] + _both(ARM) + _both(["UpLeg", "Leg", "Foot", "ToeBase"]):
		tracks[b] = a.find_track(NodePath("Skeleton3D:" + b), Animation.TYPE_ROTATION_3D)
		if n == 0 or tracks[b] < 0 or a.track_get_key_count(tracks[b]) != n:
			return false
	var k_leg := body.long / LEG
	var high: float = BUTTOCK * (body.thick[0][1] + body.thick[2][1]) * 0.5
	var knee_high: float = KNEE * (body.thick[1][0] + body.thick[3][0]) * 0.5
	var under := Vector3(0.0, 0.0, HIPS_AT * k_leg)                          # where the hips' middle is over the ground
	var straight := _straight(a, sk, body, tracks, n) if twisted else {}     # what turns each bone of the trunk to face ahead
	var turn := Quaternion(Vector3.UP, deg_to_rad(float(how.get("turn", 0.0))))
	var lean := turn * Quaternion(Vector3.RIGHT, deg_to_rad(float(how.get("lean", 0.0))))
	var was: Array[Pose] = []
	for k in n:
		was.append(_pose(a, sk, tracks, place, k))
	var shift := Vector3.ZERO                                                # of both hands
	if how.has("hands"):
		var mean := Vector3.ZERO
		for p in was:
			mean += lean * (p.palm(0, sk).lerp(p.palm(1, sk), 0.5) - p.middle(body)) / n
		shift = (how["hands"] as Vector3) * k_leg - mean
	for k in n:
		var p := was[k]
		# the trunk: the hips' middle stays where it is, whichever way they turn over it, and one is as high as the other
		var now := Pose.new()
		var hips: Quaternion = (straight["Hips"] if twisted else lean) * p.turn["Hips"]
		var across := hips * (body.hip[0] - body.hip[1]).normalized()
		hips = Quaternion(across, across.slide(Vector3.UP).normalized()) * hips
		var at := under + Vector3(0.0, high, 0.0)
		now.at["Hips"] = at - hips * body.middle
		now.turn["Hips"] = hips
		for i in range(1, TRUNK.size()):
			var b: String = TRUNK[i]
			now.follow(b, TRUNK[i - 1], sk, (straight[b] if twisted else lean) * p.turn[b])
		now.follow("Neck", "Spine2", sk, p.turn["Neck"] if twisted else turn * p.turn["Neck"])
		# the legs
		var legs := []                                                       # of each thigh and shin where it starts and ends, before and now, and how thick
		for i in 2:
			var side: String = ["Left", "Right"][i]
			var out := 1.0 - 2.0 * i
			var ankle: Vector3 = ANKLES[1 if (i == 0) == bool(how.get("left", false)) else 0]
			ankle = under + Vector3(-out * absf(ankle.x), ankle.y, ankle.z) * k_leg
			var hip: Vector3 = now.at["Hips"] + hips * body.hip[i]
			var knee := _knee(hip, ankle, body.thigh[i].length(), body.shin[i].length(), knee_high, out)
			ankle = knee + (ankle - knee).normalized() * body.shin[i].length()
			var hinge := (knee - hip).cross(ankle - knee)                    # the knee bends about this, its outer side
			var thigh := _laid(body.thigh[i], knee - hip, hinge)
			var shin := _laid(body.shin[i], ankle - knee, hinge)
			var foot := Quaternion(hinge.normalized(), deg_to_rad(POINTS)) * shin
			var turns := [hips]
			for b: String in ["UpLeg", "Leg", "Foot", "ToeBase"]:
				var by: Quaternion = [thigh, shin, foot, foot][turns.size() - 1]
				turns.append(by * body.turned[sk.find_bone(side + b)])
				a.track_set_key_value(tracks[side + b], k, (turns[-2].inverse() * turns[-1]).normalized())
			legs.append([p.at[side + "UpLeg"], p.at[side + "Leg"], hip, knee, body.thick[i * 2]])
			legs.append([p.at[side + "Leg"], p.at[side + "Foot"], knee, ankle, body.thick[i * 2 + 1]])
		# the arms
		for i in 2:
			var side: String = ["Left", "Right"][i]
			now.follow(side + "Shoulder", "Spine2", sk, now.turn["Spine2"] * (p.turn["Spine2"] as Quaternion).inverse() * p.turn[side + "Shoulder"])
			now.follow(side + "Arm", side + "Shoulder", sk, now.turn[side + "Shoulder"] * (p.turn[side + "Shoulder"] as Quaternion).inverse() * p.turn[side + "Arm"])
			_reach(p, now, i, sk, body, legs, lean, shift, deg_to_rad(float(how.get("palms", 0.0))), not how.has("hands"))
		a.track_set_key_value(place, k, now.at["Hips"])
		for b: String in TRUNK + ["Neck"] + _both(ARM):
			var up := sk.get_bone_parent(sk.find_bone(b))
			var from: Quaternion = now.turn[sk.get_bone_name(up)] if up >= 0 else Quaternion()
			a.track_set_key_value(tracks[b], k, (from.inverse() * now.turn[b]).normalized())
	a.remove_meta(KCharTread.SEAT)
	a.remove_meta(KCharTread.MENDED)
	a.set_meta(MARK, high)
	return true


static func _both(bones: Array) -> Array:
	return bones.map(func(b: String) -> String: return "Left" + b) + bones.map(func(b: String) -> String: return "Right" + b)


# where the bones are in the figure's own space at a key, and how they are turned
class Pose:
	var at := {}
	var turn := {}

	func follow(b: String, up: String, sk: Skeleton3D, by: Quaternion) -> void:
		at[b] = at[up] + (turn[up] as Quaternion) * sk.get_bone_rest(sk.find_bone(b)).origin
		turn[b] = by

	# the middle of a palm
	func palm(i: int, sk: Skeleton3D) -> Vector3:
		var hand: String = ["Left", "Right"][i] + "Hand"
		return at[hand] + (turn[hand] as Quaternion) * sk.get_bone_rest(sk.find_bone(hand + "Middle1")).origin * 0.7

	func middle(body: Body) -> Vector3:
		return at["Hips"] + (turn["Hips"] as Quaternion) * body.middle


static func _pose(a: Animation, sk: Skeleton3D, tracks: Dictionary, place: int, k: int) -> Pose:
	var out := Pose.new()
	out.at["Hips"] = a.track_get_key_value(place, k)
	out.turn["Hips"] = a.track_get_key_value(tracks["Hips"], k)
	for b: String in tracks:                                                 # (each after the one it hangs on)
		if b != "Hips":
			var up := sk.get_bone_name(sk.get_bone_parent(sk.find_bone(b)))
			out.follow(b, up, sk, out.turn[up] * (a.track_get_key_value(tracks[b], k) as Quaternion))
	return out


# for each bone of the trunk the turn about the vertical that has it face ahead, most of the time
static func _straight(a: Animation, sk: Skeleton3D, body: Body, tracks: Dictionary, n: int) -> Dictionary:
	var out := {}
	for i in TRUNK.size():
		var ahead := Vector3.ZERO
		for k in n:
			var by := Quaternion()
			for b: String in TRUNK.slice(0, i + 1):
				by = by * (a.track_get_key_value(tracks[b], k) as Quaternion)
			ahead += (by * (body.turned[sk.find_bone(TRUNK[i])] as Quaternion).inverse()) * Vector3.BACK
		out[TRUNK[i]] = Quaternion(Vector3.UP, -atan2(ahead.x, ahead.z))
	return out


# the knee of a leg from `hip` to `ankle` that is to be `high` over the ground, out to the side of `out`
static func _knee(hip: Vector3, ankle: Vector3, thigh_long: float, shin_long: float, high: float, out: float) -> Vector3:
	var way := (ankle - hip).normalized()
	var far := clampf(hip.distance_to(ankle), absf(thigh_long - shin_long) + 0.001, (thigh_long + shin_long) * KCharTread.BENT)
	var along := (thigh_long * thigh_long - shin_long * shin_long + far * far) / (2.0 * far)
	var off := sqrt(maxf(0.0, thigh_long * thigh_long - along * along))
	var level := Vector3.UP.cross(way).normalized()
	level *= signf(level.x * out)
	var up := level.cross(way)
	up *= signf(up.y)
	var by := clampf((high - hip.y - way.y * along) / maxf(off * up.y, 0.001), -1.0, 1.0)
	return hip + way * along + (level * sqrt(1.0 - by * by) + up * by) * off


# how a bone is turned, from rest, that lies along `rest` there and now `to`, its knee's hinge about `hinge`
static func _laid(rest: Vector3, to: Vector3, hinge: Vector3) -> Quaternion:
	var frame := func(along: Vector3, side: Vector3) -> Basis:
		along = along.normalized()
		side = side.slide(along).normalized()
		return Basis(side, along, side.cross(along))
	return ((frame.call(to, hinge) as Basis) * (frame.call(rest, Vector3.RIGHT) as Basis).transposed()).get_rotation_quaternion()


## where the elbow of arm `i` (0 left, 1 right) points that was `bends` off the line from shoulder to wrist: as it did, or, if that is as good as straight,
## out, down and a little back
static func elbow_way(i: int, bends: Vector3) -> Vector3:
	return Vector3(0.9 * (1 - 2 * i), -1.0, -0.3).normalized().lerp(bends.normalized(), smoothstep(0.0, KCharTread.ELBOW, bends.length()))


# arm `i`, from `p` to `now`: its hand goes with the trunk, turned by `turn`, and by `shift`, its fingers down by `palms`; if it `lies` on one of the
# `legs` it goes with that one.
# None goes into a leg, or into the ground
static func _reach(p: Pose, now: Pose, i: int, sk: Skeleton3D, body: Body, legs: Array, turn: Quaternion, shift: Vector3, palms: float, lies: bool) -> void:
	var side: String = ["Left", "Right"][i]
	var hand := side + "Hand"
	var inward := sk.get_bone_rest(sk.find_bone(hand + "Middle1")).origin
	var palm := p.palm(i, sk)
	var to := now.middle(body) + turn * (palm - p.middle(body)) + shift
	var by := Quaternion(Vector3.RIGHT, palms) * turn
	if lies:
		var near := INF
		var sum := 0.0
		var lain := Vector3.ZERO
		var laid := Quaternion()
		for leg: Array in legs:
			var off := palm.distance_to(Geometry3D.get_closest_point_to_segment(palm, leg[0], leg[1]))
			near = minf(near, off)
			var w := pow(maxf(0.0, KCharTread.LIES_ON[1] - off), 2.0)
			if w > 0.0:
				sum += w
				var swung := Quaternion((leg[1] - leg[0]).normalized(), (leg[3] - leg[2]).normalized())
				lain = lain.lerp(leg[2] + swung * (palm - leg[0]), w / sum)
				laid = laid.slerp(swung, w / sum)
		if sum > 0.0:
			var on := 1.0 - smoothstep(KCharTread.LIES_ON[0], KCharTread.LIES_ON[1], near)
			to = to.lerp(lain, on)
			by = by.slerp(laid, on)
	var fingers: Vector3 = by * (p.turn[hand] as Quaternion) * inward.normalized()
	for go in 2:
		for reach: float in [0.0, TIPS - inward.length() * 0.7]:             # the palm, and the fingers' ends
			var at := to + fingers * reach
			for leg: Array in legs:
				var on := Geometry3D.get_closest_point_to_segment(at, leg[2], leg[3])
				var share: float = clampf((on - leg[2]).length() / (leg[3] - leg[2]).length(), 0.0, 1.0)
				var clear: float = lerpf(leg[4][0], leg[4][1], share) + PALM
				var level := Vector2(at.x - on.x, at.z - on.z).length()
				if level < clear:                                            # (it goes up out of it, to lie on it)
					to.y += maxf(0.0, on.y + sqrt(clear * clear - level * level) - at.y)
			to.y += maxf(0.0, PALM - at.y)
	var wrist := to - by * (p.turn[hand] as Quaternion) * inward * 0.7
	var shoulder: Vector3 = now.at[side + "Arm"]
	var upper: Quaternion = now.turn[side + "Arm"]
	var elbow := shoulder + upper * sk.get_bone_rest(sk.find_bone(side + "ForeArm")).origin
	var fore: Quaternion = upper * (p.turn[side + "Arm"] as Quaternion).inverse() * p.turn[side + "ForeArm"]
	var end := elbow + fore * sk.get_bone_rest(sk.find_bone(hand)).origin
	var bends := (elbow - shoulder).slide((end - shoulder).normalized())
	var turns := KCharTread.bend(shoulder, elbow, end, wrist, elbow_way(i, bends if lies else Vector3.ZERO))       # (by the waist, over hands in the lap)
	now.turn[side + "Arm"] = turns[0] * upper
	now.follow(side + "ForeArm", side + "Arm", sk, turns[1] * turns[0] * fore)
	now.follow(hand, side + "ForeArm", sk, by * p.turn[hand])
