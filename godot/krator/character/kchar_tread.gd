extends RefCounted
## How a clip's feet meet the floor, put right once as the clip is loaded (KCharFigure.clip_library), for everybody who plays it.
##
## The clips came onto this rig with the nose of each foot tilted down, by an angle that stays the same all through a clip: the
## retarget (core/charactermodels/tools/make_pieces.py) lays our ankle-to-ball line along the other rig's, which slopes up to 40
## degrees more (RIGS). So people walked on their toes, the heel 5 to 9 cm off the floor through the whole step, and stood, talked and
## fought with the balls of their feet 4 to 12 cm under it.
##
## A walk (WALKS): each sole is turned flat by what it is out by in the middle of its own steps, and from side to side at each of them by
## itself. The foot then comes down on its heel with the toes up, lies flat, and its heel comes up late in the step, over toes that stay on
## the floor. The hips come down by what the legs need to reach that, going up and down no further than before, and thigh and shin are
## solved again with the knee in the clip's own plane. Where a foot stands, front to back, is the clip's, so the clip's own speed is too
## (kchar_stride.gd).
## Any other clip (_level): each foot is turned flat by one angle, and the hips lifted or let down by one height, for the whole clip, and
## let down further where a crouch leaves both feet over the floor. A foot that stands several ways through a clip is flat in one of them
## only: where that leaves it on its edge, or with its toes up, it is laid flat key by key (_lay_by_key). A heel the clip has up stays up by
## as much as the clip means it, and a foot in the air as far off the floor. Where a foot is still in the floor or over it, the leg takes
## it; and it takes all of it where the hips have to stay, on a seat or with the hands on something. In a saddle, on a ladder, in water and
## in the air the feet are only turned.
## A capture of a real person (cmu_*, _ground) is out by another angle at each step, sideways more than the other way, and hangs over its
## floor or sinks into it: its feet are laid flat key by key wherever they are near the floor, and the hips go up or down with the one that
## bears. Where the recording has a foot, or a whole leg, back to front for a while, it is turned round first. A strike cut from one goes into
## the guard as that stands now.
## And a clip that sits lower than the worlds have their seats, as all but two of the woman's did, is lifted onto the seat (_onto_seat).
## A figure on its knee, or on both, had it up to 12 cm over the floor, or in it. There the hips go down, or up, until it rests on the floor
## (_kneel), and hands that work near the floor stay as high over it as they were, by the arms (_keep_hands).
##
## tests/character/walker_feet_test.gd holds them to it, on every body.
const KSeats := preload("res://krator/kseats.gd")

const KWorkers := preload("res://krator/kworkers.gd")

# (and what is made on the legs of these: clips.json derive.from)
const WALKS := ["walk", "walk_formal", "walk_carry", "crouch_walk", "walk_limp", "walk_injured", "walk_bucket", "bow_walk", "spear_walk",
	"walk_shoot_high", "push", "ual_crouch_walk", "ual_carry", "ual_push"]
const SEATS := ["ual_drive", "dozing"]                                 # sat down, beside those with their seat in clips.json's scene
const HANDS_ON := ["door", "handles", "bench", "hammer"]              # what clips.json's derive says of hands that hold on to something
const SADDLES := ["camel_ride", "camel_ride_walk", "andaru_beetle_lance_couch"]
const MOUNTS := ["camel_mount", "camel_dismount"]                      # from the floor up into one, and down: up there the feet hang

# How each rig the clips come from holds a flat foot once it is on ours, left and right, in degrees: how far its ankle-to-ball line
# slopes (what that is over our own line's slope, the nose is down), how far the sole is rolled, and how much further down the toes are
const RIGS := {
	"library": [28.2, 28.3, 2.5, -1.3, 17.5, 24.3],   # Meshy's animation library, and `idle` with all that is made on it
	"fights": [54.5, 57.3, -17.8, 10.2, 0.0, 0.0],    # Meshy's fights and gestures, and the clips it made from words
	"ual": [30.7, 30.7, -0.4, 0.4, 0.0, 0.0],         # the Universal Animation Library
	"m2m": [27.3, 27.4, -0.4, 0.4, 0.0, 0.0],         # Mesh2Motion
	"kaykit": [26.1, 26.1, 5.3, -5.3, 0.0, 0.0],      # KayKit
	"walk": [39.6, 38.4, 5.5, -4.7, -15.8, -2.5],     # the first three clips there were
	"run": [39.6, 38.4, 5.5, -4.7, -15.8, -2.5],
	"stretch": [21.8, 23.0, 3.0, -5.0, 0.0, 0.0],
	"none": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
}
const UNTILTED := ["xp_stagger"]   # made by hand on a body thrown back and then set upright again, its feet with it
# clips whose maker says they kneel, but which have that knee up to 0.12 m over the feet; in any other the knee itself tells (_kneel)
const ON_KNEES := ["kneel", "tent_peg_hammer", "sheep_shear", "voth_tufek_kneel_aim_fire"]
const FLOWN := {"hit_flyup": "fights", "ual_jump": "ual", "xp_frozen_strain": "ual", "m2m_sword_attack_air_vertical": "m2m"}   # in the
                                 # air all through, and the rig they are from, which their feet do not tell (_rig_of)
const GUARD := "unarmed_guard"   # what a strike cut from a capture eases into at its end (a clip's mocap.settle)

const HEEL := 0.045              # metres: the heel meets the floor this far behind the ankle,
const TOES := 0.055              # and the toes end this far ahead of their joint
const UP := 30.0                 # degrees: the toes come up no further than this (the captured walk of krator/hero lands at 30)
# how far through its step a foot is, and the most its heel may be up by then, in degrees: a little sooner than the captured walk's
const LATE := [[0.0, 0.0], [0.5, 0.0], [0.65, 3.0], [0.75, 8.0], [0.85, 18.0], [0.95, 36.0], [1.0, 60.0]]
const ANKLE := 38.0              # degrees: leant further forward over its foot than this, the shin takes the heel up with it
const REACH := 0.995             # of a leg's length: it is never quite straight,
const BENT := 0.98               # nor, from here on, straighter than the clip ever has it
const BOWED := 0.04              # metres: a knee this far off the line from hip to ankle shows which way it bends
const NEAR := 0.02               # metres over the lowest a foot gets: near the floor
const HIGH := 0.045              # and no foot comes down from over this
const CLEAR := 0.035             # metres: a foot swinging through is this far off the floor, or as far as the clip has it,
const BRUSH := 0.01              # but never less than this
const DROPS := 0.5               # metres a second: how fast it leaves that height for the floor
const HOLDS := 0.45              # a foot is down while some point of its sole goes over the ground at less than this, of the walk's own speed
const TURNS := 45.0              # degrees a second: and lies still while it turns less
const ALIKE := 2.5               # degrees either side of its flattest that count as flat
const EVEN := 5.0                # and that a sole on the floor may lean to a side, or stand with its toes up
const SETTLE := 0.05             # seconds: how smoothly the hips come down,
const EASE := 0.1                # and over how long a foot goes from the clip's way through the air to the floor, and back
const LOWERS := 0.2              # seconds a foot that comes down toes first takes to set down its heel
const NEARLY := 0.025            # metres over the lowest a foot gets: where it may be down, in a clip that does not walk,
const STILL := 0.12              # if some point of it moves at less than this, metres a second
const SHOWN := 0.2               # seconds: a foot flat for as long as this shows how flat it lies itself; else its rig tells
const SLACK := 0.008             # metres: a foot may be this far in the floor or over it
const FLOATS := 0.2              # metres: two feet flat and still this far up stand on the floor, in a crouch the clip does not bring down to it
const APART := 0.08              # and one no more than this over the other
const CROSSED := 0.1             # metres: a foot that keeps still this far up by itself is crossed over the other leg, not down,
const LAID := 0.04               # nor is one this far up with the hips no further than
const LIES := 0.25               # this over it, nor two under a crouch: the figure lies;
const KNEELS := 0.32             # and from here on it kneels, at the least
const KNEE := 0.05               # and a knee comes no lower than this
const RESTS := [0.043, 0.04]     # one that bears is so high, less so much as its shin slopes (times the sine);
const BEARS := [0.03, 0.12]      # it is no further than this over the lower sole, or in one of ON_KNEES than that,
const RISES := 0.25              # and out of it once it is this much higher
const INSTEP := Vector3(0.0, 0.007, 0.058)   # from the ankle, on the foot at rest
const HANDS := [0.2, 0.4]        # metres: hands no higher over the floor than this keep to it, and over this they go with the body (_keep_hands)
const TOES_UP := 75.0            # degrees the toes bend up at the most, under a heel that is up
const GIVES := 0.06              # metres the hips come down at the most where a leg is too short
const LETS_GO := 0.3             # seconds after a stand, and before the next, a foot goes through the air as the clip has it
const BRIEF := 0.07              # seconds: in a capture a stand, or a break in one, is no shorter;
const MEANT := 10.0              # degrees: a heel up by twice this is meant to be, one up by this is not;
const ENDS := 0.15               # seconds before the end of a strike: from there on the guard it ends in takes over
const GOES := [50.0, 80.0]       # degrees an ankle, or the toes, are turned at the most from how they are most of the time: well, and at all;
const FOLDS := [40.0, 25.0]      # and how near the shin a foot is folded up
const SPUN := 100.0              # degrees: a thigh and a shin that both turn by more from one key to the next were turned about themselves
const MENDED := "treads"         # the mark on a clip that has been put right
const SEAT := "seat"             # and on one that sits on a chair, a stool or a bench: how far that has the hips under where they are at rest
const SUNK := 0.02               # metres: a clip with the hips this much too low for the worlds' seats sits in them
const LIES_ON := [0.18, 0.28]    # metres from the middle of a thigh or a shin: a palm lies on that leg, and has no more to do with it;
const RESTS_ON := [0.12, 0.2]    # and so with an elbow
const STRETCHED := [0.94, 0.99]  # of an arm's length: rather than reach further than this a hand slides up the thigh, and no arm is ever longer
const ELBOW := 0.02              # metres: an elbow this far off the line from shoulder to wrist shows which way it bends
const THREADS := 4               # so many at the most put a body's clips right

## whether `clip` is a walk, or made on the legs of one (derive.from). `clip_data` as below
static func walks(clip: String, clip_data: Dictionary) -> bool:
	for i in 9:
		if clip in WALKS:
			return true
		var made: Dictionary = (clip_data.get(clip, {}) as Dictionary).get("derive", {})
		clip = String(made.get("from", "")).get_slice("@", 0)
	return false


## `clips` by name, their feet put right, into `lib`: first the guard, which the strikes end in, then the others on several threads at a time. This
## thread takes its share, so a pool that is busy, or waits for this one to draw, only leaves it more of them
static func mend_all(clips: Dictionary, sk: Skeleton3D, clip_data: Dictionary, lib: AnimationLibrary) -> void:
	sk.get_bone_global_rest(0)                   # (works all of them out, once, before several threads read them)
	if clips.has(GUARD):
		lib.add_animation(GUARD, mend(GUARD, clips[GUARD], sk, clip_data, lib))
	var names := clips.keys().filter(func(nm: String) -> bool: return nm != GUARD)
	var lock := Mutex.new()
	var count := PackedInt32Array([0, 0])        # how many are taken, and how many are done
	var work := func() -> void:
		while true:
			lock.lock()
			var i := count[0]
			count[0] += 1
			lock.unlock()
			if i >= names.size():
				return
			mend(names[i], clips[names[i]], sk, clip_data, lib)
			lock.lock()
			count[1] += 1
			lock.unlock()
	var tasks := []
	for i in mini(OS.get_processor_count(), THREADS) - 1:
		tasks.append(KWorkers.track(WorkerThreadPool.add_task(work, true, "clips' feet"), "clips' feet"))
	work.call()
	while tasks.any(func(id: int) -> bool: return not WorkerThreadPool.is_task_completed(id)):
		lock.lock()
		var done := count[1] == names.size()     # (one that has not begun yet will find nothing to do: it is not waited for)
		lock.unlock()
		if done:
			break
		OS.delay_usec(100)
	for id: int in tasks:
		KWorkers.join(id, "clips' feet", 1)
	for nm: String in names:
		lib.add_animation(nm, clips[nm])


## clip `nm`, its feet put right. `clip_data` is clips.json's clips by key; `lib` has the guard put right, if this is a strike
static func mend(nm: String, a: Animation, sk: Skeleton3D, clip_data: Dictionary, lib: AnimationLibrary) -> Animation:
	var of := PackedStringArray([nm])            # itself, what its legs were made on, what those were, back to the first
	var stays := false                           # its hips keep their height
	var sits := false                            # and that is a seat's
	for i in 9:
		var c: Dictionary = clip_data.get(of[-1], {})
		var derive: Dictionary = c.get("derive", {})
		sits = sits or of[-1] in SEATS or (c.get("scene") is Array and (c["scene"] as Array).any(func(on: Dictionary) -> bool: return KSeats.kind_of(String(on["key"])) == "seat"))
		stays = stays or sits or of[-1] in MOUNTS or c.has("scene") or HANDS_ON.any(func(on: String) -> bool: return derive.has(on))
		var from := String(derive.get("from", of[-1])).get_slice("@", 0)
		if from == of[-1]:
			break
		of.append(from)
	var first: Dictionary = clip_data.get(of[-1], {})
	var source := String(first.get("glb", "")).get_slice("/", 0)
	_give_toes(a, sk)
	if source == "cmu":
		if _ground(a, sk, _into_guard(a, first.get("mocap"), lib)):
			a.set_meta(MENDED, true)
		return a
	for w in of:
		if w in WALKS and _walk(a, sk):
			a.set_meta(MENDED, true)             # (KCharFigure keeps these feet where they are put, whatever its legs and posture)
			return a
	var aloft: bool = nm in SADDLES or FLOWN.has(nm) or (clip_data.get(nm, {}) as Dictionary).get("group") in ["swim", "climb"]
	var rig: String = FLOWN.get(nm, "library" if aloft else "")      # ("": its feet tell)
	if nm in UNTILTED:
		rig = "none"
	elif RIGS.has(of[-1]):
		rig = of[-1]
	elif first.has("ual"):
		rig = "ual"
	elif RIGS.has(source):
		rig = source
	var was := _first_key(a) if nm == GUARD else {}
	if _level(a, sk, rig, stays, aloft, nm in MOUNTS, nm in ON_KNEES) and not stays:
		a.set_meta(MENDED, true)
	if sits:
		_onto_seat(a, sk, of, ((clip_data.get(nm, {}) as Dictionary).get("derive", {}) as Dictionary).has("trade"))
		_sit(a, sk)
	if nm == GUARD:
		a.set_meta(GUARD, [was, _first_key(a)])
	return a


# Each body's clips were made to its own legs, and the chair with them: the woman's sit 9 to 11 cm lower than the man's, by whose the worlds have
# their seats (KSeats.HIPS; a clip for a seat of another height says so there). A clip that sits lower than that is lifted onto the seat, at each
# key by as much of it as the hips have gone down by then, and the legs bent again to feet that stay where they are. All above goes up with the
# hips, the hands of one who `works` too; what else lies on a leg stays on it (_rest)
static func _onto_seat(a: Animation, sk: Skeleton3D, of: PackedStringArray, works: bool) -> void:
	var seat: Vector2 = KSeats.HIPS["ual_sit"]
	for w in of:
		if KSeats.HIPS.has(w):
			seat = KSeats.HIPS[w]
			break
	var legs := _legs(a, sk, 1, true)
	if legs.is_empty():
		return
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var hips := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	var n := a.track_get_key_count(place)
	var stood := sk.get_bone_rest(sk.find_bone("Hips")).origin.y
	var under := 0.0
	for k in n:
		under = maxf(under, stood - (a.track_get_key_value(place, k) as Vector3).y)
	var lift := seat.x - (stood - under)
	if lift < SUNK:
		return
	var ups := PackedFloat32Array()
	for k in n:
		ups.append(lift * clampf((stood - (a.track_get_key_value(place, k) as Vector3).y) / under, 0.0, 1.0))
	var bent := []
	for g in legs:
		_knees(g)
		var to_foot := []
		for k in n:
			g.bend_to(k, -ups[k], g.ankle[k])
			to_foot.append([g.bent[0], g.bent[1]])
		bent.append(to_foot)
	if not works:
		_rest(a, sk, ups, legs, bent)
	for i in legs.size():
		var g := legs[i]
		for k in n:
			var thigh: Quaternion = bent[i][k][0]
			var shin: Quaternion = bent[i][k][1]
			a.track_set_key_value(g.tracks[0], k, ((a.track_get_key_value(hips, k) as Quaternion).inverse() * thigh).normalized())
			a.track_set_key_value(g.tracks[1], k, (thigh.inverse() * shin).normalized())
			a.track_set_key_value(g.tracks[2], k, (shin.inverse() * g.foot[k] * g.foot_rest).normalized())
	for k in n:
		a.track_set_key_value(place, k, (a.track_get_key_value(place, k) as Vector3) + Vector3(0.0, ups[k], 0.0))


# the body gone up by `ups` from the legs, now `bent`: where an elbow rests on one the clip leans further forward, all the way by the same part of
# what it does, until it rests there again; and a hand that lay on one stays on it, turning with it, further up the thigh where the arm would
# have to stretch
static func _rest(a: Animation, sk: Skeleton3D, ups: PackedFloat32Array, legs: Array[Leg], bent: Array) -> void:
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var arms := []                                               # of each its bones, from the hips to the hand, and their tracks
	for side: String in ["Left", "Right"]:
		var bones := [sk.find_bone(side + "Hand")]
		while sk.get_bone_parent(bones[0]) >= 0:
			bones.push_front(sk.get_bone_parent(bones[0]))
		var tracks := bones.map(func(b: int) -> int: return a.find_track(NodePath("Skeleton3D:" + sk.get_bone_name(b)), Animation.TYPE_ROTATION_3D))
		if tracks.any(func(t: int) -> bool: return t < 0 or a.track_get_key_count(t) != ups.size()):
			return
		arms.append([bones, tracks, sk.get_bone_rest(sk.find_bone(side + "HandMiddle1")).origin * 0.7])
	var trunk := 0                                               # so many bones of the back both have, after the hips
	while arms[0][0][trunk + 1] == arms[1][0][trunk + 1]:
		trunk += 1
	var as_is := []                                              # at each key where the bones are and how they are turned, for each arm,
	var side_on: Array[Vector3] = []                             # the way to the left, which one leans forward about,
	var leans := PackedFloat32Array()                            # how far one does,
	var further := 0.0                                           # and by how much of that it is too little while an elbow rests
	var leant_so := 0.0
	var rests := 0.0
	for k in ups.size():
		var up := Vector3(0.0, ups[k], 0.0)
		side_on.append((legs[0].hip[k] - legs[1].hip[k]).slide(Vector3.UP).normalized())
		var ahead := side_on[k].cross(Vector3.UP)
		as_is.append([])
		for arm: Array in arms:
			var at: Array[Vector3] = [a.track_get_key_value(place, k)]
			var turn: Array[Quaternion] = [a.track_get_key_value(arm[1][0], k)]
			for i in range(1, arm[0].size()):
				at.append(at[-1] + turn[-1] * sk.get_bone_rest(arm[0][i]).origin)
				turn.append(turn[-1] * (a.track_get_key_value(arm[1][i], k) as Quaternion))
			as_is[k].append([at, turn])
			var back := at[trunk + 1] - at[1]
			if leans.size() == k:
				leans.append(maxf(0.0, Vector2(back.dot(ahead), back.y).angle_to(Vector2(0.0, 1.0))))
			var on := _on_leg(at[-2], k, up, legs, bent, RESTS_ON)
			if on[0] > 0.0 and leans[k] > 0.0:
				var to: Vector3 = on[1] - up - at[1]
				var lean := 0.0
				for i in 5:
					var by := _leant(at, trunk, side_on[k], lean)[-2] - at[1]
					lean += Vector2(to.dot(ahead), to.y).angle_to(Vector2(by.dot(ahead), by.y))
				further += on[0] * maxf(0.0, lean)
				leant_so += on[0] * leans[k]
				rests = maxf(rests, on[0])
	for k in ups.size():
		var up := Vector3(0.0, ups[k], 0.0)
		var lean := leans[k] * rests * further / maxf(leant_so, 0.001)
		if lean > 0.0:
			for i in range(1, trunk + 1):
				var turn: Array[Quaternion] = as_is[k][0][1]
				a.track_set_key_value(arms[0][1][i], k, (turn[i - 1].inverse() * Quaternion(side_on[k], lean / trunk) * turn[i]).normalized())
		var leant := Quaternion(side_on[k], lean)
		for i in arms.size():
			var tracks: Array = arms[i][1]
			var turn: Array[Quaternion] = as_is[k][i][1]
			var was: Array[Vector3] = as_is[k][i][0]
			var palm := turn[-1] * (arms[i][2] as Vector3)
			var on := _on_leg(was[-1] + palm, k, up, legs, bent, LIES_ON)
			if on[0] == 0.0:
				continue
			var at := _leant(was, trunk, side_on[k], lean)
			var shoulder := at[-3] + up
			var hand := leant.slerp(on[2], on[0])
			var long := was[-3].distance_to(was[-2]) + was[-2].distance_to(was[-1])
			var wrist: Vector3 = on[1] - (on[2] as Quaternion) * palm - shoulder
			var easy := maxf(long * STRETCHED[0], was[-3].distance_to(was[-1]))
			if wrist.length() > easy:
				var down: Vector3 = on[3]
				var by := wrist.dot(down)
				wrist -= down * maxf(0.0, by - sqrt(maxf(0.0, by * by - wrist.length_squared() + easy * easy)))
			wrist = (at[-1] + up - shoulder).lerp(wrist, on[0])
			var far := wrist.length() / long
			if far > STRETCHED[0]:
				var over: float = STRETCHED[1] - STRETCHED[0]
				wrist *= (STRETCHED[0] + over * tanh((far - STRETCHED[0]) / over)) / far
			var bends := (at[-2] - at[-3]).slide((at[-1] - at[-3]).normalized())
			var out := Vector3(0.9 * (1 - 2 * i), -1.0, -0.3).normalized().lerp(bends.normalized(), smoothstep(0.0, ELBOW, bends.length()))
			var turns := bend(shoulder, at[-2] + up, at[-1] + up, shoulder + wrist, out)
			var upper: Quaternion = turns[0] * leant * turn[-3]
			var fore: Quaternion = turns[1] * turns[0] * leant * turn[-2]
			a.track_set_key_value(tracks[-3], k, ((leant * turn[-4]).inverse() * upper).normalized())
			a.track_set_key_value(tracks[-2], k, (upper.inverse() * fore).normalized())
			a.track_set_key_value(tracks[-1], k, (fore.inverse() * hand * turn[-1]).normalized())


# where the bones at `at`, from the hips up, come to as the `trunk` ones after the hips lean by `lean` about `side_on` between them
static func _leant(at: Array[Vector3], trunk: int, side_on: Vector3, lean: float) -> Array[Vector3]:
	var out: Array[Vector3] = [at[0], at[1]]
	for i in range(2, at.size()):
		out.append(out[-1] + Quaternion(side_on, lean * minf(i - 1, trunk) / trunk) * (at[i] - at[i - 1]))
	return out


# how far `p` lies on the legs at key `k`, 1 to 0 as it is `within` so far from the middle of a thigh or a shin; and with the hips gone up by `up` and the
# legs `bent`, where it lies then, how far that turns it, and which way is down the thigh
static func _on_leg(p: Vector3, k: int, up: Vector3, legs: Array[Leg], bent: Array, within: Array) -> Array:
	var near := INF
	var to := p
	var turn := Quaternion()
	var down := Vector3.ZERO
	var sum := 0.0
	for i in legs.size():
		var g := legs[i]
		var thigh: Quaternion = bent[i][k][0] * g.thigh[k].inverse()
		var shin: Quaternion = bent[i][k][1] * g.shin[k].inverse()
		var hip := g.hip[k] + up
		var knee := hip + thigh * (g.knee[k] - g.hip[k])
		for part: Array in [[g.hip[k], g.knee[k], thigh, hip], [g.knee[k], g.ankle[k], shin, knee]]:
			var by := p.distance_to(Geometry3D.get_closest_point_to_segment(p, part[0], part[1]))
			near = minf(near, by)
			var w := pow(maxf(0.0, within[1] - by), 2.0)
			if w > 0.0:                                          # (by the knee it goes by both)
				sum += w
				to = to.lerp(part[3] + part[2] * (p - part[0]), w / sum)
				turn = turn.slerp(part[2], w / sum)
				down = down.lerp((knee - hip).normalized(), w / sum)
	return [1.0 - smoothstep(within[0], within[1], near), to, turn, down.normalized()]


# how low a seat has the hips, at their lowest, said on the clip: KCharFigure keeps them there and brings the feet to the floor, whatever its legs
static func _sit(a: Animation, sk: Skeleton3D) -> void:
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var low := INF
	for k in (a.track_get_key_count(place) if place >= 0 else 0):
		low = minf(low, (a.track_get_key_value(place, k) as Vector3).y)
	var under := sk.get_bone_rest(sk.find_bone("Hips")).origin.y - low
	if under > 0.05:
		a.set_meta(SEAT, under)


# a clip that says nothing of the toes left them as the last one had them, bent as at the end of a step: here they go with the foot
static func _give_toes(a: Animation, sk: Skeleton3D) -> void:
	for side: String in ["Left", "Right"]:
		var foot := a.find_track(NodePath("Skeleton3D:" + side + "Foot"), Animation.TYPE_ROTATION_3D)
		var path := NodePath("Skeleton3D:" + side + "ToeBase")
		if foot < 0 or a.find_track(path, Animation.TYPE_ROTATION_3D) >= 0:
			continue
		var toes := a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(toes, path)
		var straight := sk.get_bone_rest(sk.find_bone(side + "ToeBase")).basis.get_rotation_quaternion()
		for k in a.track_get_key_count(foot):
			a.rotation_track_insert_key(toes, a.track_get_key_time(foot, k), straight)


# how a clip's first key has every bone turned, by track, and at "" where it has the hips
static func _first_key(a: Animation) -> Dictionary:
	var out := {}
	for t in a.get_track_count():
		if a.track_get_type(t) == Animation.TYPE_ROTATION_3D:
			out[String(a.track_get_path(t))] = a.track_get_key_value(t, 0)
		elif a.track_get_type(t) == Animation.TYPE_POSITION_3D:
			out[""] = a.track_get_key_value(t, 0)
	return out


# a strike cut from a capture was eased, from `settle_from` to its end, into the guard as that came: now into the guard as it is
# (-> whether the clip is one)
static func _into_guard(a: Animation, cut: Variant, lib: AnimationLibrary) -> bool:
	if not (cut is Dictionary) or (cut as Dictionary).get("settle") != GUARD or not lib.has_animation(GUARD):
		return false
	var was: Dictionary = lib.get_animation(GUARD).get_meta(GUARD)[0]
	var now: Dictionary = lib.get_animation(GUARD).get_meta(GUARD)[1]
	var from := float((cut as Dictionary).get("settle_from", maxf(0.0, a.length - 0.4)))
	for t in a.get_track_count():
		var turns := a.track_get_type(t) == Animation.TYPE_ROTATION_3D
		var bone := String(a.track_get_path(t)) if turns else ""
		if not now.has(bone) or now[bone] == was[bone]:
			continue
		for k in a.track_get_key_count(t):
			var w := smoothstep(from, a.length, a.track_get_key_time(t, k))
			if turns:
				var more := (was[bone] as Quaternion).inverse() * (now[bone] as Quaternion)
				a.track_set_key_value(t, k, (a.track_get_key_value(t, k) as Quaternion) * Quaternion().slerp(more, w))
			else:
				a.track_set_key_value(t, k, (a.track_get_key_value(t, k) as Vector3) + ((now[bone] as Vector3) - (was[bone] as Vector3)) * w)
	return true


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
	var bends: PackedVector3Array            # which way the knee goes as the leg bends
	var ahead: PackedVector3Array            # level, the way the foot points
	var pitch: PackedFloat32Array            # degrees the toes are up
	var share: PackedFloat32Array            # how far through its step it is, 0 to 1; -1 in the air
	var bears: PackedFloat32Array            # 1 while the foot is set down on the floor, 0 while it goes as the clip has it
	var glide: PackedFloat32Array            # how fast the stillest point of the sole goes over the ground, of the walk's own speed; in a clip that is no walk m/s
	var clear: PackedFloat32Array            # how far off the floor the sole is to be at least
	var first: PackedFloat32Array            # degrees the heel may still be up, having come down after the toes
	var reach := 0.0                         # the longest the leg is to be, hip to ankle, metres
	var stood := 0.0                         # how high over the floor the clip has the sole, once it is flat
	var on := 0.0                            # how far ahead of there the foot is set down, metres
	var to: PackedVector3Array               # where the ankle is to be, key by key, if somebody has settled that already (kchar_laden.gd)
	# for a clip that does not walk (_level)
	var line := 0.0                          # degrees our own ankle-to-ball line slopes
	var low: PackedFloat32Array              # how high the clip has its sole's lowest point,
	var level := 0.0                         # and how high while it is down
	var ground: Vector3                      # how the ground goes under it, metres a second
	var down: PackedByteArray                # 1 while the foot is down on the floor and still
	var lies: PackedByteArray                # 1 while it does not turn either
	var tilt: PackedVector2Array             # degrees its nose is down, and its sole rolled
	var foot_flat: Quaternion                # the turns that lay the sole and the toes flat
	var toes_flat: Quaternion
	var sole: PackedFloat32Array             # how high over the floor the sole is, turned so
	# for a foot laid flat key by key (_lay)
	var flat: PackedFloat32Array             # how high the sole is with the foot's own pitch and no roll
	var heads: PackedFloat32Array            # which way it points then, radians; none in a capture, where its nose tells
	var aside: PackedVector3Array            # how far its ankle goes aside for its sole to stay in its place (_keep_place)
	var bent: Array[Quaternion] = [Quaternion(), Quaternion()]       # how bend_to has the thigh turned, and the shin

	# how far under the ankle the sole's lowest point is (the toes' end apart)
	func lowest(f: Quaternion, t: Quaternion) -> float:
		return minf(minf((f * heel).y, (f * ball).y), (f * joint).y + (t * under).y)

	# how high that is at every key
	func lows() -> PackedFloat32Array:
		var out := PackedFloat32Array()
		for k in ankle.size():
			var f := foot[k]
			out.append(ankle[k].y + minf(minf((f * heel).y, (f * ball).y), (f * joint).y + (toes[k] * under).y))
		return out

	# and how high the lowest of it all, the toes' ends too
	func ends() -> PackedFloat64Array:
		var out := PackedFloat64Array()
		for k in ankle.size():
			out.append(minf(sole[k], ankle[k].y + (foot[k] * joint).y + (toes[k] * tip).y))
		return out

	# and with the toes `up` by so many degrees, or the heel (less than none), and the foot not turned over at all
	func pitched(up: float) -> float:
		var turn := Quaternion(Vector3.RIGHT, -deg_to_rad(up))
		return lowest(turn, turn if up > 0.0 else Quaternion())

	# the ankle of the foot set down at key k: turned about its heel with the toes up, about the toes' joint with the heel up
	func set_down(k: int, f: Quaternion, t: Quaternion, up: float) -> Vector3:
		var at := toe[k] - f * joint
		if up > 0.0:
			at = toe[k] - ahead[k] * (Vector2(joint.x, joint.z).length() + HEEL) - f * heel
		at += ahead[k] * on
		at.y = -lowest(f, t)
		return at

	# KCharTread.bend with the two turns put into `turns`
	static func bend_leg(turns: Array[Quaternion], hip: Vector3, knee: Vector3, ankle: Vector3, to: Vector3, out: Vector3) -> Vector3:
		var thigh_long := hip.distance_to(knee)
		var shin_long := knee.distance_to(ankle)
		var long := clampf(hip.distance_to(to), absf(thigh_long - shin_long) + 0.001, (thigh_long + shin_long) * 0.9985)
		var way := (to - hip).normalized()
		to = hip + way * long
		var along := (thigh_long * thigh_long - shin_long * shin_long + long * long) / (2.0 * long)
		var knee_to := hip + way * along + out.slide(way).normalized() * sqrt(maxf(0.0, thigh_long * thigh_long - along * along))
		var turn := Quaternion((knee - hip).normalized(), (knee_to - hip).normalized())
		turns[0] = turn
		turns[1] = Quaternion((turn * (ankle - knee)).normalized(), (to - knee_to).normalized())
		return to

	# at key k, let down by `drop`, bent so that its ankle comes to `to`, the knee in the clip's own plane: how the thigh is turned and the shin
	# (`bent`), -> and where the ankle then is
	func bend_to(k: int, drop: float, to: Vector3) -> Vector3:
		var down := Vector3(0.0, drop, 0.0)
		var at := bend_leg(bent, hip[k] - down, knee[k] - down, ankle[k] - down, to, bends[k])
		var turn := bent[0]
		bent[0] = turn * thigh[k]
		bent[1] = bent[1] * turn * shin[k]
		return at

	# how much too high the hip is at key k for the leg to reach that
	func short(k: int, f: Quaternion, t: Quaternion, up: float) -> float:
		var to := hip[k] - set_down(k, f, t, up)
		return to.y - sqrt(maxf(0.0, reach * reach - to.x * to.x - to.z * to.z))


# both legs read at every `each`-th key, the last left out (a loop's last key is its first again) but for `whole`; [] where the clip
# lacks a track
static func _legs(a: Animation, sk: Skeleton3D, each := 1, whole := false) -> Array[Leg]:
	var out: Array[Leg] = []
	var hips := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	if hips < 0 or place < 0 or a.track_get_key_count(hips) != a.track_get_key_count(place):
		return []
	var keys := range(0, a.track_get_key_count(place) - (0 if whole else 1), each)
	for side: String in ["Left", "Right"]:
		var g := Leg.new()
		var bones := PackedInt32Array()
		for b: String in ["UpLeg", "Leg", "Foot", "ToeBase"]:
			bones.append(sk.find_bone(side + b))
			g.tracks.append(a.find_track(NodePath("Skeleton3D:" + side + b), Animation.TYPE_ROTATION_3D))
			if g.tracks[-1] < 0 or a.track_get_key_count(g.tracks[-1]) != a.track_get_key_count(place):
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
		g.line = rad_to_deg(atan2(-g.joint.y, Vector2(g.joint.x, g.joint.z).length()))
		var tracks := g.tracks                   # (an array of a leg's is taken out of it once: to look it up at every key takes longer than to use it)
		var hip := g.hip
		var knee := g.knee
		var ankle := g.ankle
		var toe := g.toe
		var thigh := g.thigh
		var shin := g.shin
		var foot := g.foot
		var toes := g.toes
		var reach := 0.0
		for k: int in keys:
			var q: Quaternion = a.track_get_key_value(hips, k)
			var from: Vector3 = a.track_get_key_value(place, k) + q * to_thigh
			hip.append(from)
			q = q * (a.track_get_key_value(tracks[0], k) as Quaternion)
			thigh.append(q)
			var at := from + q * to_knee
			knee.append(at)
			q = q * (a.track_get_key_value(tracks[1], k) as Quaternion)
			shin.append(q)
			at += q * to_ankle
			ankle.append(at)
			reach = maxf(reach, from.distance_to(at))
			q = q * (a.track_get_key_value(tracks[2], k) as Quaternion)
			foot.append(q * foot_back)
			at += q * to_toe
			toe.append(at)
			q = q * (a.track_get_key_value(tracks[3], k) as Quaternion)
			toes.append(q * toes_back)
		g.reach = clampf(reach, (g.thigh_long + g.shin_long) * BENT, (g.thigh_long + g.shin_long) * REACH)
		out.append(g)
	return out


# level, the way a foot turned so from rest points
static func _ahead(turn: Quaternion) -> Vector3:
	return (turn * Vector3.RIGHT).cross(Vector3.UP).normalized()


static func _pitch(turn: Quaternion) -> float:
	var f := turn * Vector3.BACK
	return rad_to_deg(atan2(f.y, f.dot((turn * Vector3.RIGHT).cross(Vector3.UP).normalized())))


static func _middle(of: PackedFloat64Array) -> float:
	of.sort()
	return of[of.size() / 2]


# the turn that lays flat the sole that these `turns` from rest leave tilted, on average
static func _flat(turns: Array[Quaternion]) -> Quaternion:
	var up := Vector3.ZERO
	for q: Quaternion in turns:
		up += q.inverse() * Vector3.UP
	return Quaternion(Vector3.UP, up.normalized())


# how far the nose of a foot turned so from rest is down, and how far its sole is rolled, in degrees
static func _tilt(turn: Quaternion) -> Vector2:
	var up := turn.inverse() * Vector3.UP
	return Vector2(-rad_to_deg(atan2(up.z, up.y)), rad_to_deg(atan2(-up.x, up.y)))


# how far it leans to a side, in degrees, however far its nose is down
static func _leans(turn: Quaternion) -> float:
	return absf(rad_to_deg(asin(clampf((turn * Vector3.RIGHT).y, -1.0, 1.0))))


# the turn that lays flat a sole tilted so
static func _undo(tilt: Vector2) -> Quaternion:
	return Quaternion(Vector3.UP, Vector3(-tan(deg_to_rad(tilt.y)), 1.0, -tan(deg_to_rad(tilt.x))).normalized())


# where each foot is down: near the lowest it gets, and some point of it still on the ground, which under a clip that goes somewhere in
# its place goes back with the feet: -> how fast
static func _find_down(legs: Array[Leg], dt: float) -> float:
	var n := legs[0].hip.size()
	var near: Array[PackedByteArray] = []
	var gx := PackedFloat64Array()
	var gz := PackedFloat64Array()
	for g in legs:
		g.low = g.lows()
		var low := g.low
		var toe := g.toe
		var sorted := low.duplicate()
		sorted.sort()
		var by := PackedByteArray()
		for k in n:
			by.append(1 if low[k] < sorted[n / 20] + NEARLY else 0)
			if by[k]:
				var v := (toe[mini(k + 1, n - 1)] - toe[maxi(k - 1, 0)]) / (dt * maxi(mini(k + 1, n - 1) - maxi(k - 1, 0), 1))
				gx.append(v.x)
				gz.append(v.z)
		near.append(by)
	var ground := Vector3(_middle(gx), 0.0, _middle(gz))
	if ground.length() < STILL * 2.0:
		ground = Vector3.ZERO
	for i in legs.size():
		var g := legs[i]
		g.ground = ground
		g.level = INF
		g.down.resize(n)
		g.lies.resize(n)
		g.tilt.resize(n)
		var ankle := g.ankle
		var toe := g.toe
		var foot := g.foot
		var glide := g.glide
		var down := g.down
		var lies := g.lies
		var tilt := g.tilt
		var by := near[i]
		var holds := maxf(STILL, ground.length() * HOLDS)
		for k in n:
			var k0 := maxi(k - 1, 0)
			var k1 := mini(k + 1, n - 1)
			var over := dt * maxi(k1 - k0, 1)
			glide.append(minf(((ankle[k1] - ankle[k0]) / over - ground).length(), ((toe[k1] - toe[k0]) / over - ground).length()))
			if not by[k]:
				continue
			tilt[k] = _tilt(foot[k])
			down[k] = 1 if glide[k] < holds else 0
			lies[k] = 1 if down[k] and rad_to_deg(foot[k0].angle_to(foot[k1])) / over < TURNS else 0
		# (and not once the toes' end, which is what meets the floor under a foot so tilted, has left it)
		var low := g.low
		var toes := g.toes
		var tip := g.tip
		var lows := PackedFloat64Array()
		var ends := PackedFloat64Array()
		for k in n:
			if down[k]:
				lows.append(low[k])
				ends.append(minf(low[k], toe[k].y + (toes[k] * tip).y))
		if not lows.is_empty():
			g.level = _middle(lows)
			var end := _middle(ends.duplicate())
			var i1 := 0
			for k in n:
				if down[k]:
					if ends[i1] > end + 1.5 * NEARLY:
						down[k] = 0
						lies[k] = 0
					i1 += 1
	return ground.length()


# which of Meshy's two rigs a clip came from: the one whose flat foot its own are more often like while they are near the floor
static func _rig_of(legs: Array[Leg]) -> String:
	var like := [0, 0]
	for r in 2:
		var rig: Array = RIGS[["library", "fights"][r]]
		for i in 2:
			for t: Vector2 in legs[i].tilt:
				if t != Vector2.ZERO and absf(t.x + legs[i].line - rig[i]) < 9.0 and absf(t.y - rig[2 + i]) < 20.0:
					like[r] += 1
	return "fights" if like[1] > like[0] else "library"


# any clip but a walk: each foot turned flat by one angle and the figure lifted or let down by one height all through it, and what that
# still leaves a foot in the floor or over it, taken by the leg. `stays`: the hips keep their height. `aloft`: there is no floor. `hangs`:
# there is one, but feet that keep still over it are not to go down to it. `on_knee`: it is down on a knee, that knee well over them or not.
# -> whether the feet were put on a floor
static func _level(a: Animation, sk: Skeleton3D, rig: String, stays: bool, aloft: bool, hangs: bool, on_knee: bool) -> bool:
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	if place < 0:
		return false
	var keys := a.track_get_key_count(place)
	var each := maxi(1, keys / 50)
	var dt := a.length / maxi(keys - 1, 1)
	var legs := _legs(a, sk, each, true)
	if legs.is_empty():
		return false
	var goes := _find_down(legs, dt * each)      # (a gait in its place)
	if rig == "":
		rig = _rig_of(legs)
	for i in 2:
		var g := legs[i]
		var tilt := Vector2(maxf(0.0, RIGS[rig][i] - g.line), RIGS[rig][2 + i])
		g.foot_flat = _undo(tilt)
		g.toes_flat = _undo(tilt + Vector2(RIGS[rig][4 + i], 0.0))
		if aloft:
			continue
		var shows := PackedVector2Array()        # as the foot lies itself, if it does so for long enough: [how far its nose is down, key]
		for k in g.lies.size():
			if g.lies[k] and absf(g.tilt[k].x - tilt.x) < 9.0 and absf(g.tilt[k].y - tilt.y) < 15.0:
				shows.append(Vector2(g.tilt[k].x, k))
		if shows.size() * dt * each >= SHOWN:
			shows.sort()
			var foot: Array[Quaternion] = []
			var toes: Array[Quaternion] = []
			for s in shows:
				if absf(s.x - shows[shows.size() / 4].x) < ALIKE:
					foot.append(g.foot[int(s.y)])
					toes.append(g.toes[int(s.y)])
			g.foot_flat = _flat(foot)
			if _flat(toes).angle_to(g.toes_flat) < deg_to_rad(15.0):
				g.toes_flat = _flat(toes)
	var high := NAN
	var ups := PackedFloat32Array()
	if not aloft:
		for g in legs:
			_turn_flat(g)
		high = _stands(legs, dt * each)
		var lift := 0.0 if stays or is_nan(high) else _no_knee_under(legs, -high)
		ups = _ups(legs, lift)
		var knees := _on_knees(legs, on_knee, dt * each)
		if goes == 0.0:
			if not hangs:
				_find_floating(legs, ups, dt * each)
			_find_tilted(legs, ups, dt * each)
		if not knees.is_empty() or _off(legs, ups, dt * each) or _on_edge(legs, ups, dt * each):
			if each > 1:
				var fine := _legs(a, sk, 1, true)
				_find_down(fine, dt)
				for i in 2:
					fine[i].foot_flat = legs[i].foot_flat
					fine[i].toes_flat = legs[i].toes_flat
					_turn_flat(fine[i])
				legs = fine
				ups = _ups(legs, lift)
				knees = _on_knees(legs, on_knee, dt)
				if goes == 0.0:
					if not hangs:
						_find_floating(legs, ups, dt)
					_find_tilted(legs, ups, dt)
			if goes == 0.0 and _again(legs):         # (down at its end, down at its beginning)
				for g in legs:
					g.down[0] = maxi(g.down[0], g.down[-1])
					g.down[-1] = g.down[0]
			var to := _kneel(legs, knees, ups, stays, dt)
			if _on_edge(legs, to, dt):
				for g in legs:
					_lay_by_key(g, to, dt)
				to = _kneel(legs, knees, ups, stays, dt)
			if not knees.is_empty():
				_keep_hands(a, sk, ups, to)
			_plant(a, legs, to, stays, dt)
			return true
	for g in legs:
		# (a turn from rest, taken into the bone's own space)
		var foot := g.foot_rest.inverse() * g.foot_flat * g.foot_rest
		var foot_back := foot.inverse()
		var toes := g.toes_rest.inverse() * g.toes_flat * g.toes_rest
		var tracks := g.tracks
		for k in keys:
			a.track_set_key_value(tracks[2], k, (a.track_get_key_value(tracks[2], k) as Quaternion) * foot)
			a.track_set_key_value(tracks[3], k, foot_back * (a.track_get_key_value(tracks[3], k) as Quaternion) * toes)
	if not ups.is_empty():
		for k in keys:
			a.track_set_key_value(place, k, (a.track_get_key_value(place, k) as Vector3) + Vector3(0.0, ups[mini(roundi(float(k) / each), ups.size() - 1)], 0.0))
	return not is_nan(high)


# the sole turned flat, and how high it then is; a foot on its side, or on its toes alone, or up in the air, is not down
static func _turn_flat(g: Leg) -> void:
	var foot := g.foot
	var toes := g.toes
	var foot_flat := g.foot_flat
	var toes_flat := g.toes_flat
	for k in foot.size():
		foot[k] = foot[k] * foot_flat
		toes[k] = toes[k] * toes_flat
	g.sole = g.lows()
	var sole := g.sole
	var hip := g.hip
	var down := g.down
	for k in foot.size():
		if down[k] and (sole[k] > (LAID if hip[k].y < sole[k] + LIES else CROSSED) or _turned_over(foot[k])):
			down[k] = 0


# a foot on its side, on its toes' ends or far back on its heel
static func _turned_over(turn: Quaternion) -> bool:
	var t := _tilt(turn)
	return t.x < -40.0 or t.x > 70.0 or _leans(turn) > 35.0


# how high over the floor the clip stands on its flat soles; NAN if it never does
static func _stands(legs: Array[Leg], dt: float) -> float:
	var high := 0.0
	var n := 0
	for g in legs:
		var at := PackedFloat64Array()
		var sole := g.sole
		var down := g.down
		for k in sole.size():
			if down[k]:
				at.append(sole[k])
		if at.size() > 1 and at.size() * dt > 0.08 and _middle(at) > -CROSSED:
			high += _middle(at)
			n += 1
	return high / n if n > 0 else NAN


static func _no_knee_under(legs: Array[Leg], lift: float) -> float:
	var least := INF
	for g in legs:
		for at in g.knee:
			least = minf(least, at.y)
	return maxf(lift, minf(0.0, KNEE - least))


# the lift key by key: none of it for a figure that lies, all for one that stands
static func _ups(legs: Array[Leg], lift: float) -> PackedFloat32Array:
	var n := legs[0].hip.size()
	var out := PackedFloat32Array()
	out.resize(n)
	if lift == 0.0:
		return out
	var hip := legs[0].hip
	var down := [legs[0].down, legs[1].down]
	var stands := PackedFloat64Array()
	for k in n:
		if down[0][k] or down[1][k]:
			stands.append(hip[k].y)
	if stands.is_empty():
		return out
	var high := _middle(stands)
	for k in n:
		out[k] = lift * smoothstep(0.35, 0.7, hip[k].y / high)
	return out


# where the figure is on its knee, or on both: one that is as low as the soles, or lower, still, and the hips well over it, bears.
# -> from which key to before which, by turns
static func _on_knees(legs: Array[Leg], on_knee: bool, dt: float) -> PackedInt32Array:
	var out := PackedInt32Array()
	var n := legs[0].hip.size()
	var hip := [legs[0].hip, legs[1].hip]
	var knee := [legs[0].knee, legs[1].knee]
	var sole := [legs[0].sole, legs[1].sole]
	var since := -1
	for k in n + 1:
		var bears := false
		if k < n:
			var i := 0 if knee[0][k].y < knee[1][k].y else 1
			var low := minf(minf(sole[0][k], sole[1][k]) + BEARS[int(on_knee)], FLOATS)
			bears = knee[i][k].y - RESTS[0] < low and hip[i][k].y > knee[i][k].y + LIES and _over_rest(legs[i], knee[i][k], legs[i].ankle[k]) < low
		if bears and since < 0:
			since = k
		elif not bears and since >= 0:
			if (k - since) * dt > SHOWN and legs.all(func(g: Leg) -> bool: return maxf(_goes(g.knee, since, k, dt), _goes(g.hip, since, k, dt)) < 2.0 * STILL):
				out.append_array([since, k])
			since = -1
	return out


# there the hips go down with the lower knee, or up (and only up where they `stay`), until it rests on the floor; before and after by as much
# less as the knee is higher. The feet are put down by their legs. -> `ups` with that in it
static func _kneel(legs: Array[Leg], knees: PackedInt32Array, ups: PackedFloat32Array, stays: bool, dt: float) -> PackedFloat32Array:
	if knees.is_empty():
		return ups
	var n := ups.size()
	var gaps := PackedFloat32Array()                 # how far the lower knee is over where it would rest,
	var over := PackedFloat32Array()                 # and the hip over it
	for k in n:
		var g := legs[0] if legs[0].knee[k].y < legs[1].knee[k].y else legs[1]
		gaps.append(_over_rest(g, g.knee[k], g.ankle[k]))
		over.append(g.hip[k].y - g.knee[k].y)
	for g in legs:
		if g.bends.is_empty():
			_knees(g)
	var by := PackedFloat32Array()                   # how far the hips go up for it,
	by.resize(n)
	var left := PackedFloat32Array()                 # and how much of that is left
	left.resize(n)
	for i in range(0, knees.size(), 2):
		var from := knees[i]
		var end := knees[i + 1]
		var stay := legs.map(func(g: Leg) -> bool: return _goes(g.toe, from, end, dt) < 2.0 * STILL)
		var need := PackedFloat32Array()
		for k in range(from, end):
			for j in 2:
				var g := legs[j]
				_tucked(g, k)
				if stay[j] and g.sole[k] - maxf(gaps[k], 0.0) < APART and g.hip[k].y > g.sole[k] + LIES:
					g.down[k] = 1
			need.append(_rests(legs, k, -gaps[k]))
		need = _evened(need, maxi(1, roundi(EASE / dt)))
		for k in range(from, end):
			by[k] = need[k - from]
			left[k] = _bearing(gaps[k] + by[k], over[k])
	for i in range(0, knees.size() + 1, 2):          # (up to the first, between two, and from the last on)
		var from := knees[i - 1] if i > 0 else 0
		var end := knees[i] if i < knees.size() else n
		var was := PackedFloat32Array()
		var most := 0.0 if i == 0 else 1.0
		for k in range(from, end):
			most = minf(most, _bearing(gaps[k] + by[from - 1], over[k])) if i > 0 else 0.0
			was.append(most)
		most = 0.0 if i == knees.size() else 1.0
		for k in range(end - 1, from - 1, -1):
			most = minf(most, _bearing(gaps[k] + by[end], over[k])) if i < knees.size() else 0.0
			var way := 1.0 if i == 0 else 0.0 if i == knees.size() else smoothstep(from - 1, end, k)
			by[k] = (1.0 - way) * by[maxi(from - 1, 0)] + way * by[mini(end, n - 1)]
			left[k] = lerpf(was[k - from], most, way)
	var to := PackedFloat32Array()
	for k in n:
		to.append(lerpf(ups[k], by[k], left[k]))
		if to[k] < ups[k] and gaps[k] + to[k] < BEARS[0]:
			to[k] = minf(ups[k], maxf(to[k], _rests(legs, k, to[k])))
		if stays:
			to[k] = maxf(to[k], ups[k])
	return to


# how much of a figure's weight is on a knee that is `high` over where it rests, and the hip so far over it
static func _bearing(high: float, over: float) -> float:
	return (1.0 - smoothstep(0.0, RISES, high)) * smoothstep(0.0, LIES, over)


# as high as the highest of those up to `wide` keys off, evened out: nowhere lower than it was
static func _evened(x: PackedFloat32Array, wide: int) -> PackedFloat32Array:
	var n := x.size()
	var most := PackedFloat32Array()
	for k in n:
		var m := x[k]
		for j in range(maxi(0, k - wide), mini(n, k + wide + 1)):
			m = maxf(m, x[j])
		most.append(m)
	var out := PackedFloat32Array()
	for k in n:
		var sum := 0.0
		for j in range(-wide, wide + 1):
			sum += most[clampi(k + j, 0, n - 1)] * (wide + 1 - absi(j))
		out.append(sum / ((wide + 1) * (wide + 1)))
	return out


# hips that are lifted by `now` and not by `was` take the hands with them; but hands that are near the floor, at work on it or resting there, stay
# as high over it as they were: the arms bend, or stretch, both alike, for they may hold one thing
static func _keep_hands(a: Animation, sk: Skeleton3D, was: PackedFloat32Array, now: PackedFloat32Array) -> void:
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var arms: Array[Leg] = []                        # (an arm bends as a leg does)
	var low := PackedFloat32Array()                  # how high the lowest joint of a hand is
	low.resize(was.size())
	low.fill(INF)
	var before: Array[Quaternion] = []               # how a shoulder is turned
	for side: String in ["Left", "Right"]:
		var g := Leg.new()
		var chain := []                              # from the hips to the last joint of the middle finger: [track or -1, its place on the one before, its turn at rest]
		for bone: String in ["Hips", "Spine", "Spine1", "Spine2", side + "Shoulder", side + "Arm", side + "ForeArm", side + "Hand", side + "HandMiddle1",
				side + "HandMiddle2", side + "HandMiddle3"]:
			var rest := sk.get_bone_rest(sk.find_bone(bone))
			chain.append([a.find_track(NodePath("Skeleton3D:" + bone), Animation.TYPE_ROTATION_3D), rest.origin, rest.basis.get_rotation_quaternion()])
		for i in range(5, 8):
			g.tracks.append(chain[i][0])
			if g.tracks[-1] < 0 or a.track_get_key_count(g.tracks[-1]) != was.size():
				return
		for k in was.size():
			var t := a.track_get_key_time(place, k)
			var at: Vector3 = a.track_get_key_value(place, k)
			var turn := Quaternion()
			for i in chain.size():
				var b: Array = chain[i]
				if i > 0:
					at += turn * (b[1] as Vector3)
				if i == 5:
					before.append(turn)
					g.hip.append(at)
				elif i == 6:
					g.knee.append(at)
				elif i == 7:
					g.ankle.append(at)
				turn *= a.rotation_track_interpolate(b[0], t) if b[0] >= 0 else (b[2] as Quaternion)
				if i == 5:
					g.thigh.append(turn)
				elif i == 6:
					g.shin.append(turn)
				elif i == 7:
					g.foot.append(turn)
				if i >= 7:
					low[k] = minf(low[k], at.y + was[k])
		arms.append(g)
	for i in 2:
		var g := arms[i]
		_knees(g)
		for k in was.size():
			var by := (was[k] - now[k]) * (1.0 - smoothstep(HANDS[0], HANDS[1], low[k]))
			if absf(by) < 1e-4:
				continue
			g.bend_to(k, 0.0, g.ankle[k] + Vector3(0.0, by, 0.0))
			a.track_set_key_value(g.tracks[0], k, (before[i * was.size() + k].inverse() * g.bent[0]).normalized())
			a.track_set_key_value(g.tracks[1], k, (g.bent[0].inverse() * g.bent[1]).normalized())
			a.track_set_key_value(g.tracks[2], k, (g.bent[1].inverse() * g.foot[k]).normalized())


# a foot behind the knee, its sole turned past upright: the toes are tucked under it, as far as they bend; further over it lies on its instep,
# and they stay as they are. It is their ends, or the instep, that are lowest
static func _tucked(g: Leg, k: int) -> void:
	var over := _tilt(g.foot[k]).x
	if over < 90.0:
		return
	var tucked := g.foot[k] * Quaternion(Vector3.RIGHT, -deg_to_rad(TOES_UP))
	g.toes[k] = tucked.slerp(g.toes[k], smoothstep(115.0, 135.0, over))
	var low := minf((g.foot[k] * g.joint + g.toes[k] * g.tip).y, (g.foot[k] * INSTEP).y)
	g.sole[k] = g.ankle[k].y + minf(g.lowest(g.foot[k], g.toes[k]), low - SLACK / 4.0)


# how fast something goes on average from one key to before another, metres a second
static func _goes(at: PackedVector3Array, from: int, to: int, dt: float) -> float:
	var way := 0.0
	for k in range(from + 1, to):
		way += at[k].distance_to(at[k - 1])
	return way / (dt * maxi(to - from, 1))


# how far a knee at `knee` is over where it rests on the floor
static func _over_rest(g: Leg, knee: Vector3, ankle: Vector3) -> float:
	return knee.y - RESTS[0] + RESTS[1] * clampf((ankle.y - knee.y) / g.shin_long, 0.0, 1.0)


# how far the hips are to go up, about `up`, for the lower knee to rest there
static func _rests(legs: Array[Leg], k: int, up: float) -> float:
	for i in 4:
		var by := minf(_knee_over(legs[0], k, up), _knee_over(legs[1], k, up))
		up -= by
		if absf(by) < 1e-5:
			break
	return up


# how far a knee is over that with the hips lifted by `up` and the foot where _plant will have it
static func _knee_over(g: Leg, k: int, up: float) -> float:
	var by := -g.sole[k] - up
	if not g.down[k]:
		by = maxf(by, 0.0)
	var aside := Vector3.ZERO if g.aside.is_empty() else g.aside[k]
	var ankle := g.bend_to(k, -up, g.ankle[k] + aside + Vector3(0.0, up + by, 0.0))
	var knee := g.hip[k] + Vector3(0.0, up, 0.0) + g.bent[0] * (g.thigh[k].inverse() * (g.knee[k] - g.hip[k]))
	return _over_rest(g, knee, ankle)


# in a crouch the clips do not bring the hips down as far as the legs fold, and both feet hang over the floor, still, one of them flat at
# least: they are down too, if the legs can reach. (They hang no higher than the hips have come down, and a little: else it is a leap.)
static func _find_floating(legs: Array[Leg], ups: PackedFloat32Array, dt: float) -> void:
	var n := ups.size()
	var straight := legs[0].thigh_long + legs[0].shin_long
	var sole := [legs[0].sole, legs[1].sole]
	var hip := legs[0].hip
	var since := -1
	for k in n + 1:
		var stands := false
		if k < n:
			var low := minf(sole[0][k], sole[1][k]) + ups[k]
			if low > SLACK and low < minf(FLOATS, GIVES + maxf(0.0, straight - legs[0].heel.y - hip[k].y)):
				for g in legs:
					if _hangs(g, k, low - ups[k], straight + GIVES, dt) and absf(_tilt(g.foot[k]).x) < 20.0:
						stands = true
		if stands and since < 0:
			since = k
		elif not stands and since >= 0:
			if (k - since) * dt > SHOWN:
				for j in range(since, k):
					var low := minf(sole[0][j], sole[1][j])
					for g in legs:
						if _hangs(g, j, low, straight + GIVES, dt):
							g.down[j] = 1
			since = -1


# a foot on its edge, or with its toes up, was not as low as the others in the clip as it came. Where it is on the floor, now that they are flat, and still
# as well for long enough, it is down
static func _find_tilted(legs: Array[Leg], ups: PackedFloat32Array, dt: float) -> void:
	for g in legs:
		var down := g.down
		var glide := g.glide
		var sole := g.sole
		var hip := g.hip
		var foot := g.foot
		var since := -1
		for k in ups.size() + 1:
			if k < ups.size() and (down[k] or (glide[k] < STILL and absf(sole[k] + ups[k]) < 0.5 * CLEAR and hip[k].y > sole[k] + KNEELS
					and not _turned_over(foot[k]))):
				since = k if since < 0 else since
			elif since >= 0:
				if (k - since) * dt > SHOWN:
					for j in range(since, k):
						down[j] = 1
				since = -1


# whether a foot, turned flat, goes nowhere, as low as the other or nearly, under the hips, not on its side, and the leg can take it to
# the floor
static func _hangs(g: Leg, k: int, low: float, long: float, dt: float) -> bool:
	var sole := g.sole[k]
	var hip := g.hip[k].y
	if sole > low + APART or hip < sole + LIES or hip - g.ankle[k].y + sole > long:
		return false
	var tilt := _tilt(g.foot[k]).x
	if tilt < -15.0 or tilt > 95.0 or _leans(g.foot[k]) > 30.0:
		return false
	var k0 := maxi(k - 1, 0)
	var k1 := mini(k + 1, g.toe.size() - 1)
	return (g.toe[k1] - g.toe[k0]).slide(Vector3.UP).length() < 2.0 * STILL * dt * maxi(k1 - k0, 1)


# whether that leaves a foot in the floor, or over it while it is down, for more than a moment
static func _off(legs: Array[Leg], ups: PackedFloat32Array, dt: float) -> bool:
	for g in legs:
		var ends := g.ends()
		var down := g.down
		var sole := g.sole
		var all := 0
		var off := 0
		var under := 0
		for k in ups.size():
			var end := ends[k] + ups[k]
			if end < -1.5 * SLACK:
				under += 1
			if down[k]:
				all += 1
				if absf(sole[k] + ups[k]) > SLACK or end < -SLACK:
					off += 1
		if off * 10 > all or under * dt > 0.08:
			return true
	return false


# whether that leaves a foot on its edge on the floor, or standing with its toes up: one that stands several ways through a clip is flat in one of them
static func _on_edge(legs: Array[Leg], ups: PackedFloat32Array, dt: float) -> bool:
	for g in legs:
		var ends := g.ends()
		var down := g.down
		var hip := g.hip
		var sole := g.sole
		var foot := g.foot
		var on := 0
		for k in ups.size():
			if (down[k] or ends[k] + ups[k] < 0.5 * CLEAR) and hip[k].y - sole[k] > KNEELS:
				on += int(_leans(foot[k]) > EVEN or (down[k] and _pitch(foot[k]) > EVEN))
		if on * dt > BRIEF:
			return true
	return false


# such a foot laid flat key by key
static func _lay_by_key(g: Leg, ups: PackedFloat32Array, dt: float) -> void:
	var were := _soles(g)
	_kept_pitch(g, dt)
	g.sole.clear()
	_lay(g, ups, PackedFloat32Array(), dt)
	_keep_place(g, were)


# the middle of its sole, from the ankle
static func _soles(g: Leg) -> PackedVector3Array:
	var out := PackedVector3Array()
	var middle := g.heel + g.ball
	for q in g.foot:
		out.append(q * middle / 2.0)
	return out


# a foot that has been laid flat stands where it stood, by its sole if that went about less than its ankle did, the shin going over it: the
# ankle goes aside then
static func _keep_place(g: Leg, were: PackedVector3Array) -> void:
	var now := _soles(g)
	var down := g.down
	var ankle := g.ankle
	var x := PackedFloat32Array()
	var z := PackedFloat32Array()
	var by_ankle := 0.0
	var by_sole := 0.0
	for k in were.size():
		x.append(were[k].x - now[k].x)
		z.append(were[k].z - now[k].z)
		if k > 0 and down[k] and down[k - 1]:
			var goes := (ankle[k] - ankle[k - 1]).slide(Vector3.UP)
			by_ankle += goes.length()
			by_sole += (goes + (were[k] - were[k - 1]).slide(Vector3.UP)).length()
	if by_sole >= by_ankle:
		return
	_from_stands(g, x)
	_from_stands(g, z)
	for k in were.size():
		g.aside.append(Vector3(x[k], 0.0, z[k]))


# with the heel up and the ball in the floor the heel comes down, as far as that takes, before the leg has to give
static func _heel_down(g: Leg, k: int, up: float) -> void:
	var tilt := _tilt(g.foot[k])
	var may := (1.0 - smoothstep(60.0, 80.0, tilt.x)) * (1.0 - smoothstep(25.0, 50.0, _leans(g.foot[k])))
	if tilt.x < 1.0 or may <= 0.0:
		return
	var side := (g.foot[k] * Vector3.RIGHT).normalized()
	var shin := g.knee[k] - g.ankle[k]
	var left := deg_to_rad(tilt.x - maxf(0.0, rad_to_deg(atan2(shin.dot(_ahead(g.foot[k])), shin.y)) - ANKLE)) * may
	for i in 3:
		var under := -(g.sole[k] + up)
		if under < 0.0005 or left <= 0.0:
			return
		var ball := g.foot[k] * g.ball
		var by := minf(under / maxf(Vector2(ball.x, ball.z).length(), 0.05), left)
		left -= by
		g.foot[k] = Quaternion(side, -by) * g.foot[k]
		g.sole[k] = g.ankle[k].y + g.lowest(g.foot[k], g.toes[k])


# whether the clip ends as it begins
static func _again(legs: Array[Leg]) -> bool:
	return legs[0].ankle[0].distance_to(legs[0].ankle[-1]) + legs[1].ankle[0].distance_to(legs[1].ankle[-1]) < 0.02


# the hips lifted by `ups`, each foot that is down put on the floor by its leg, and between two such places taken from the one's way to
# the other's, written into the clip. No foot goes through the floor on its way; one that is not `laid` already (_lay) is turned for that, and
# its toes
static func _plant(a: Animation, legs: Array[Leg], ups: PackedFloat32Array, stays: bool, dt: float, laid := false) -> void:
	var n := ups.size()
	var hips := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var again := _again(legs)
	for g in legs:
		g.aside.resize(n)
		if g.bends.is_empty():
			_knees(g)
		if not laid:
			var sole := g.sole
			for k in n:
				if -(sole[k] + ups[k]) >= 0.0005:    # (it is in the floor)
					_heel_down(g, k, ups[k])
	if not stays:
		_hips_down(legs, ups, dt, again)
	for g in legs:
		var hip := g.hip
		var ankle := g.ankle
		var foot := g.foot
		var toes := g.toes
		var sole := g.sole
		var down := g.down
		var go := PackedFloat32Array()
		go.resize(n)
		var on := PackedInt32Array()
		for k in n:
			if down[k] and sole[k] + ups[k] < -GIVES:
				down[k] = 0
			if down[k]:
				on.append(k)
				go[k] = -sole[k] - ups[k]
		var clear := _clear(g, dt, again)
		var bowed := (g.thigh_long + g.shin_long) * BENT
		var next := 0
		for k in n:
			if down[k]:
				next += 1
				continue
			if not on.is_empty():
				# through the air from the one's way to the other's, and between them, if there is the time, as the clip goes
				var from := on[next - 1] if next > 0 else on[-1] - n + 1
				var to := on[next] if next < on.size() else on[0] + n - 1
				var since := (k - from) * dt if again or next > 0 else INF
				var left := (to - k) * dt if again or next < on.size() else INF
				var way := lerpf(go[on[next - 1]], go[on[next % on.size()]], smoothstep(from, to, k))
				if since == INF or left == INF:
					way = go[on[0 if since == INF else -1]]
				go[k] = way * (1.0 - smoothstep(0.0, LETS_GO, minf(since, left)))
				# (no straighter for it than the clip has it there)
				var at := hip[k] - ankle[k]
				var long := maxf(at.length(), bowed)
				go[k] = maxf(go[k], at.y - sqrt(maxf(0.0, long * long - at.x * at.x - at.z * at.z)))
			go[k] = maxf(go[k], clear[k] - sole[k] - ups[k])
		var ways := PackedFloat32Array()
		var more := PackedFloat32Array()             # what its sole and the ends of its toes would still be in the floor
		var highs := PackedFloat64Array()            # how high over it the toes' joint is,
		var bends := PackedFloat32Array()            # and how many degrees they bend to be out of it
		var joint := g.joint
		var tip := g.tip
		for k in n:
			var before := go[maxi(k - 1, 0)]
			var after := go[mini(k + 1, n - 1)]
			ways.append(ups[k] + maxf(minf(before, after), minf(maxf(before, after), go[k])))    # (the middle one: nor does it jump there and back)
			more.append(maxf(0.0, clear[k] - sole[k] - ways[k]))
			highs.append(ankle[k].y + (foot[k] * joint).y + ways[k] + more[k] - clear[k])
			if not laid:
				var out := toes[k] if (toes[k] * tip).y >= -highs[k] else _toes_out(g, k, highs[k])
				bends.append(rad_to_deg(toes[k].angle_to(out)))
				toes[k] = out
		_ease_toes(g, bends, TOES_UP * dt / EASE, again)
		for k in n:
			more[k] += maxf(0.0, -highs[k] - (toes[k] * tip).y)
		if laid:
			_widen(more, DROPS * dt)
		var tracks := g.tracks
		var aside := g.aside
		var bent := g.bent
		var foot_rest := g.foot_rest
		var toes_rest := g.toes_rest
		for k in n:
			g.bend_to(k, -ups[k], ankle[k] + aside[k] + Vector3(0.0, ways[k] + more[k], 0.0))
			var at := foot[k] * foot_rest
			a.track_set_key_value(tracks[0], k, ((a.track_get_key_value(hips, k) as Quaternion).inverse() * bent[0]).normalized())
			a.track_set_key_value(tracks[1], k, (bent[0].inverse() * bent[1]).normalized())
			a.track_set_key_value(tracks[2], k, (bent[1].inverse() * at).normalized())
			a.track_set_key_value(tracks[3], k, (at.inverse() * toes[k] * toes_rest).normalized())
	for k in n:
		a.track_set_key_value(place, k, (a.track_get_key_value(place, k) as Vector3) + Vector3(0.0, ups[k], 0.0))


# how far off the floor a foot that goes somewhere is to be: as far as the clip lifts it, up to CLEAR, and there no faster than the clip's
static func _clear(g: Leg, dt: float, again: bool) -> PackedFloat32Array:
	var low := g.low
	var level := g.level
	var down := g.down
	var toe := g.toe
	var ground := g.ground
	var n := low.size()
	var out := PackedFloat32Array()
	out.resize(n)
	for k in n:
		if down[k] or low[k] <= level:
			continue
		var k0 := maxi(k - 1, 0)
		var k1 := mini(k + 1, n - 1)
		var goes := ((toe[k1] - toe[k0]) / (dt * maxi(k1 - k0, 1)) - ground).slide(Vector3.UP).length()
		out[k] = minf(low[k] - level, CLEAR) * smoothstep(2.0 * STILL, 6.0 * STILL, goes)
	var drops := DROPS * dt
	for way: int in [-1, 1]:
		for i in range(1, 2 * n if again else n):
			var k := posmod(way * i - (1 if way < 0 else 0), n)
			if out[k] > 0.0:
				var k0 := posmod(k - way, n)
				out[k] = minf(out[k], out[k0] + maxf(drops, low[k] - low[k0]))
	return out


# the hips come down, softly, where a leg is too short to put its foot down: no straighter for it than the clip has it there
static func _hips_down(legs: Array[Leg], ups: PackedFloat32Array, dt: float, again: bool) -> void:
	var n := ups.size()
	var need := PackedFloat32Array()
	need.resize(n)
	var most := 0.0
	for g in legs:
		var down := g.down
		var hip := g.hip
		var ankle := g.ankle
		var aside := g.aside
		var foot := g.foot
		var toes := g.toes
		var straight := g.thigh_long + g.shin_long
		for k in n:
			if down[k]:
				var to := hip[k] - ankle[k] - aside[k]
				var long := straight * clampf(to.length() / straight, BENT, REACH)
				var short := hip[k].y + ups[k] + g.lowest(foot[k], toes[k]) - sqrt(maxf(0.0, long * long - to.x * to.x - to.z * to.z))
				if short > need[k]:
					need[k] = minf(short, minf(GIVES, maxf(0.0, minf(legs[0].knee[k].y, legs[1].knee[k].y) + ups[k] - KNEE)))
					most = maxf(most, need[k])
	if most < 0.002:
		return
	var wide := maxi(1, roundi(EASE / dt))
	var most_near := PackedFloat32Array()
	for k in n:
		var m := 0.0
		for j in range(k - wide, k + wide + 1):
			m = maxf(m, need[posmod(j, n) if again else clampi(j, 0, n - 1)])
		most_near.append(m)
	for k in n:
		var sum := 0.0
		for j in range(-wide, wide + 1):
			sum += most_near[posmod(k + j, n) if again else clampi(k + j, 0, n - 1)] * (wide + 1 - absi(j))
		ups[k] -= sum / ((wide + 1) * (wide + 1))


# the toes at key `k`, their joint `high` over the floor and their ends in it: bent up, or back under a foot that lies on its instep, to be out of it
static func _toes_out(g: Leg, k: int, high: float) -> Quaternion:
	var toes := g.toes[k]
	var end := toes * g.tip
	var pitch := _pitch(g.foot[k])
	var ahead := _toes_ahead(end, _ahead(g.foot[k]))
	var most := TOES_UP * (1.0 - smoothstep(115.0, 135.0, -pitch))
	if pitch < -135.0 or pitch > 90.0:
		ahead = -ahead
		most = 45.0 * smoothstep(135.0, 155.0, -pitch)
	var up := minf(-high, end.length() * 0.9)
	var to := (ahead * sqrt(end.length_squared() - up * up) + Vector3.UP * up).normalized()
	end = end.normalized()
	var by := end.angle_to(to)
	if by < 0.001:
		return toes
	return Quaternion().slerp(Quaternion(end, to), minf(1.0, deg_to_rad(most) / by)) * toes


# the way toes with their end there point, level: their own, unless that is down or back; then the foot's, which goes `ahead`
static func _toes_ahead(end: Vector3, ahead: Vector3) -> Vector3:
	var own := end.slide(Vector3.UP)
	return ahead.lerp(own.normalized(), smoothstep(0.3, 0.7, own.dot(ahead) / end.length())).normalized()


# toes that bend by so many degrees to be out of the floor do it by no more than `step` from key to key: they begin sooner, and end later
static func _ease_toes(g: Leg, bends: PackedFloat32Array, step: float, again: bool, whole := true) -> void:
	var n := bends.size()
	var foot := g.foot
	var toes := g.toes
	for way: int in [1, -1]:
		for i in range(1, 2 * n if again else n):
			var k := posmod(way * i - (1 if way < 0 else 0), n)
			var by := posmod(k - way, n)
			var least := bends[by] - (step if absi(k - by) == 1 or not whole else 0.0)       # (a loop's last key is its first, where it has it)
			if least > bends[k]:
				var bent := foot[by].inverse() * toes[by]
				toes[k] = foot[k] * (foot[k].inverse() * toes[k]).slerp(bent, (least - bends[k]) / (bends[by] - bends[k]))
				bends[k] = least


# a capture of a real person: its markers told where a foot was, and little of how it lay. It stands on its outer edge or with the toes up,
# by as much as 30 degrees and at each step by another angle, and the figure hangs over its floor by up to 10 cm. Each foot is laid flat where it
# is near the floor, and higher up keeps what it took before and after; the hips go down with the feet that bear. If it `strikes` it ends in the
# guard, which is right as it is
static func _ground(a: Animation, sk: Skeleton3D, strikes: bool) -> bool:
	var legs := _legs(a, sk, 1, true)
	if legs.is_empty() or legs[0].hip.size() < 3:
		return false
	var n := legs[0].hip.size()
	if legs.any(func(g: Leg) -> bool: return g.ankle[0].distance_to(g.ankle[1]) > 0.2 and g.ankle[1].distance_to(g.ankle[2]) < 0.02):
		for t in a.get_track_count():                # (some takes begin with one key of the pose the markers were fitted in)
			if a.track_get_key_count(t) == n:
				a.track_set_key_value(t, 0, a.track_get_key_value(t, 1))
		legs = _legs(a, sk, 1, true)
	var dt := a.length / (n - 1)
	for g in legs:
		_unspin(g, a)
		_hold_ankle(g)
	_find_still(legs, dt)
	for g in legs:
		if strikes:
			g.down[n - 1] = 1
		_own_pitch(g, dt)
	var ups := _find_floor(legs, dt)
	var own := PackedFloat32Array()                  # how much of a key is the capture's own: the last of a strike is the guard's
	for k in n:
		own.append(1.0 - smoothstep(a.length - ENDS, a.length, k * dt) if strikes else 1.0)
		ups[k] *= own[k] * smoothstep(0.35, 0.7, legs[0].hip[k].y / (legs[0].thigh_long + legs[0].shin_long))   # (one that lies stays as it lies)
	for g in legs:
		var high := PackedFloat32Array()             # how far it is to go up to be as high over its own floor as it goes: down on that where it stands
		var flat := g.flat
		for k in n:
			high.append(-flat[k] - ups[k])
		_from_stands(g, high)
		for k in n:
			high[k] += ups[k]
		_lay(g, high, own, dt)
		var low := g.low
		var sole := g.sole
		for k in n:
			low.append(sole[k] + high[k])
		_knees_by_foot(g)
	_plant(a, legs, ups, false, dt, true)
	return true


# a leg that is straight, or nearly, may be recorded turned half round about itself, its knee to the back, until it is turned round again
# (cmu_roll_over). Meanwhile it goes, seen from the hips, from how it was before to how it is after, its ankle where that was
static func _unspin(g: Leg, a: Animation) -> void:
	var n := g.hip.size()
	var turned := PackedByteArray([0])
	var front := Vector3.ZERO                        # the way the knee goes, from the thigh
	var hip := g.hip
	var knee := g.knee
	var ankle := g.ankle
	var thigh := g.thigh
	var shin := g.shin
	for k in n:
		front += thigh[k].inverse() * (knee[k] - hip[k]).slide((ankle[k] - hip[k]).normalized())
		if k > 0:
			turned.append(int(rad_to_deg(minf(thigh[k].angle_to(thigh[k - 1]), shin[k].angle_to(shin[k - 1]))) > SPUN))
	if not turned.has(1):
		return
	var hips := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	var upper := g.thigh[0].inverse() * (g.knee[0] - g.hip[0])
	var lower := g.shin[0].inverse() * (g.ankle[0] - g.knee[0])
	var well := -1
	for k in n:
		if turned[k] == 0 or (well >= 0 and k + 1 < n and turned[k + 1] == 1):
			continue
		if well < 0:
			well = k - 1
			continue
		var before: Quaternion = (a.track_get_key_value(hips, well) as Quaternion).inverse()
		var after: Quaternion = (a.track_get_key_value(hips, k) as Quaternion).inverse()
		for j in range(well + 1, k):
			var at: Quaternion = a.track_get_key_value(hips, j)
			var way := smoothstep(well, k, j)
			var up := at * (before * thigh[well]).slerp(after * thigh[k], way)
			var low := at * (before * shin[well]).slerp(after * shin[k], way)
			var bows := hip[j] + up * upper
			var turns := bend(hip[j], bows, bows + low * lower, ankle[j], up * front)
			thigh[j] = turns[0] * up
			shin[j] = turns[1] * turns[0] * low
			knee[j] = hip[j] + thigh[j] * upper
		well = -1


# where the markers of a foot were taken for one another it is turned back to front or up against the shin, for a few keys or for seconds
static func _hold_ankle(g: Leg) -> void:
	var ankle: Array[Quaternion] = []
	var toes: Array[Quaternion] = []
	var folds := PackedFloat32Array()
	var shin := g.shin
	var foot := g.foot
	var toes_are := g.toes
	var knee_at := g.knee
	var ankle_at := g.ankle
	var toe_at := g.toe
	for k in foot.size():
		ankle.append((shin[k].inverse() * foot[k]).normalized())
		toes.append((foot[k].inverse() * toes_are[k]).normalized())
		folds.append(rad_to_deg((foot[k] * Vector3.BACK).angle_to(knee_at[k] - ankle_at[k])))
	_hold(ankle, folds)
	_hold(toes, PackedFloat32Array())
	var joint := g.joint
	for k in foot.size():
		foot[k] = shin[k] * ankle[k]
		toes_are[k] = foot[k] * toes[k]
		toe_at[k] = ankle_at[k] + foot[k] * joint


# the turns of a joint: where one is further from how it is turned most of the time than it GOES, or FOLDS up, it goes from how it was turned well
# before to how it is after
static func _hold(turns: Array[Quaternion], folds: PackedFloat32Array) -> void:
	var n := turns.size()
	var usual := turns[0]                            # (of some of them the one that is nearest to all)
	var least := INF
	for i in range(0, n, maxi(1, n / 16)):
		var sum := 0.0
		for j in range(0, n, maxi(1, n / 16)):
			sum += turns[i].angle_to(turns[j])
		if sum < least:
			least = sum
			usual = turns[i]
	var well := -1
	var lost := false
	var bends := not folds.is_empty()
	for k in n + 1:
		if k < n:
			var off := rad_to_deg(usual.angle_to(turns[k]))
			lost = lost or off > GOES[1] or (bends and folds[k] < FOLDS[1])
			if off > GOES[0] or (bends and folds[k] < FOLDS[0]):
				continue
		if lost and (well >= 0 or k < n):
			for j in range(well + 1, k):
				turns[j] = turns[k] if well < 0 else turns[well] if k == n else turns[well].slerp(turns[k], smoothstep(well, k, j))
		lost = false
		well = k


# when a foot is down: its ankle or its toes' joint keeps still, no higher than the other's or little, the hips well over it. In a clip in which
# the two go along together, level, for more than a quarter of the time it is still on what they ride: a board (cmu_duck_under)
static func _find_still(legs: Array[Leg], dt: float) -> void:
	var n := legs[0].hip.size()
	var lows: Array[PackedFloat32Array] = []
	for g in legs:
		var low := PackedFloat32Array()
		var ankle := g.ankle
		var toe := g.toe
		var glide := g.glide
		var heel := g.heel.y
		var under := g.under.y
		for k in n:
			var k0 := maxi(k - 1, 0)
			var k1 := mini(k + 1, n - 1)
			glide.append(minf(ankle[k0].distance_to(ankle[k1]), toe[k0].distance_to(toe[k1])) / (dt * (k1 - k0)))
			low.append(minf(ankle[k].y + heel, toe[k].y + under))
		lows.append(low)
	var apart := PackedFloat32Array()                # how fast either goes from the middle of the two
	var along := 0
	var ankle0 := legs[0].ankle
	var ankle1 := legs[1].ankle
	var toe0 := legs[0].toe
	var toe1 := legs[1].toe
	for k in n:
		var k0 := maxi(k - 1, 0)
		var k1 := mini(k + 1, n - 1)
		var goes := ankle0[k1] - ankle0[k0]
		var other := ankle1[k1] - ankle1[k0]
		var level := maxf(absf(goes.y), absf(other.y)) < 2.0 * STILL * dt * (k1 - k0)
		apart.append(0.5 * minf(goes.distance_to(other), (toe0[k1] - toe0[k0]).distance_to(toe1[k1] - toe1[k0])) / (dt * (k1 - k0)) if level else INF)
		along += int(apart[k] < STILL and minf(legs[0].glide[k], legs[1].glide[k]) > 2.0 * STILL)
	if along * 4 > n:
		for g in legs:
			for k in n:
				g.glide[k] = minf(g.glide[k], apart[k])
	var brief := maxi(1, roundi(BRIEF / dt))
	for i in 2:
		var g := legs[i]
		g.down.resize(n)
		var down := g.down
		var glide := g.glide
		var hip := g.hip
		var low := lows[i]
		var other := lows[1 - i]
		for k in n:
			down[k] = 1 if glide[k] < STILL and low[k] < other[k] + APART and hip[k].y > low[k] + LIES else 0
		# (a break shorter than that is none, and neither is a stand)
		for is_down: int in [1, 0]:
			var since := -1
			for k in n + 1:
				if k < n and down[k] != is_down:
					if since < 0:
						since = k
				elif since >= 0:
					if k - since <= brief and (is_down == 0 or (since > 0 and k < n)):
						for j in range(since, k):
							down[j] = is_down
					since = -1


# `x`, right only while the foot is down, made so before, between and after
static func _from_stands(g: Leg, x: PackedFloat32Array) -> void:
	var down := g.down
	var n := x.size()
	var from := -1
	for k in n + 1:
		if k < n and not down[k]:
			continue
		for j in range(from + 1, k):
			x[j] = (x[k] if k < n else 0.0) if from < 0 else x[from] if k == n else lerpf(x[from], x[k], smoothstep(from, k, j))
		from = k


# how far a foot's toes are up, or its heel, of itself, and how high its sole is then. It lies flat for most of a stand, unless its heel is well up,
# is up on its toes no further than its ankle is (a marker slips), and does not stand on its heel. What a stand is out by it is out by before and
# after, or by less: there the flatter counts of what came and what is left without that
static func _own_pitch(g: Leg, dt: float) -> void:
	var foot := g.foot
	var ankle := g.ankle
	var down := g.down
	var pitch := g.pitch
	var flat := g.flat
	var ball := Vector2(g.ball.x, g.ball.z).length()
	var n := foot.size()
	var came := PackedFloat32Array()
	var out := PackedFloat32Array()
	var own := PackedFloat32Array()
	var stands := PackedFloat32Array()
	out.resize(n)
	own.resize(n)
	for k in n:
		came.append(rad_to_deg(asin(clampf((foot[k] * Vector3.BACK).y, -1.0, 1.0))))
		stands.append(1.0 if down[k] else 0.0)
	var since := -1
	for k in n + 1:
		if k < n and down[k]:
			since = k if since < 0 else since
		elif since >= 0:
			var most := _middle(Array(came.slice(since, k)))
			if most < 0.0:
				most *= 1.0 - smoothstep(MEANT, 2.0 * MEANT, -most)
			var soles := PackedFloat64Array()
			for j in range(since, k):
				out[j] = most
				own[j] = (came[j] - most) * smoothstep(ALIKE, MEANT, absf(came[j] - most))
			for up: Vector2i in _held_up(own, since, k, dt):
				for j in range(up.x, up.y):
					own[j] = 0.0
			for j in range(since, k):
				soles.append(ankle[j].y + g.pitched(own[j]))
			var floor_at := _middle(soles)
			for j in range(since, k):
				for i in 3:                              # (each time nearer to the heel's height at which the toes are on the floor)
					var under := floor_at - ankle[j].y - g.pitched(own[j])
					if under <= 0.001:
						break
					own[j] = minf(own[j] + rad_to_deg(under / ball), maxf(own[j], 0.0))
			since = -1
	_from_stands(g, out)
	for k in n:
		var left := came[k] - out[k]
		pitch.append(clampf(0.0, minf(came[k], left), maxf(came[k], left)))
		own[k] -= pitch[k]
	_from_stands(g, own)
	_widen(stands, dt / EASE)
	for k in n:
		pitch[k] += own[k] * stands[k]
		flat.append(ankle[k].y + g.pitched(pitch[k]))


# from which key to which, of `from` to `to`, the toes of a foot that stands, up by `x` degrees, are held up: they do not only tap, nor is it a
# heel that lands
static func _held_up(x: PackedFloat32Array, from: int, to: int, dt: float) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var since := -1
	var held := 0
	for k in range(from, to + 1):
		if k < to and x[k] > 0.0:
			since = k if since < 0 else since
			held += int(x[k] > EVEN)
		elif since >= 0:
			if held * dt > SHOWN:
				out.append(Vector2i(since, k))
			since = -1
			held = 0
	return out


# the same of a foot that one angle has turned flat already: its pitch is all its own, but for toes that are held up while it stands
static func _kept_pitch(g: Leg, dt: float) -> void:
	var foot := g.foot
	var ankle := g.ankle
	var down := g.down
	var pitch := g.pitch
	var heads := g.heads
	var flat := g.flat
	var n := foot.size()
	var stands := PackedFloat32Array()
	var up := PackedFloat32Array()
	up.resize(n)
	for k in n:
		pitch.append(rad_to_deg(asin(clampf((foot[k] * Vector3.BACK).y, -1.0, 1.0))))
		stands.append(pitch[k] if down[k] else 0.0)
	for held: Vector2i in _held_up(stands, 0, n, dt):
		for k in range(held.x, held.y):
			up[k] = pitch[k]
	if down[0] and down[-1] and absf(pitch[0] - pitch[-1]) < ALIKE:
		up[0] = maxf(up[0], up[-1])
		up[-1] = up[0]
	_from_stands(g, up)
	for k in n:
		var own := Quaternion(Vector3.RIGHT, -deg_to_rad(pitch[k]))
		var turn := foot[k] * own.inverse()
		pitch[k] -= up[k]
		heads.append(2.0 * atan2(turn.y, turn.w))
		flat.append(ankle[k].y + g.pitched(pitch[k]))


# how far the figure is to go up at each key to be on its floor, by its feet: one that keeps still tells it best, then one that keeps its height,
# one that flies hardly; and what a key tells counts for those near it too, the less the further off
static func _find_floor(legs: Array[Leg], dt: float) -> PackedFloat32Array:
	var n := legs[0].hip.size()
	var brief := maxi(1, roundi(BRIEF / dt))
	var sum := PackedFloat32Array()
	var all := PackedFloat32Array()
	sum.resize(n)
	all.resize(n)
	for i in 2:
		var flat := legs[i].flat
		var other := legs[1 - i].flat
		var glide := legs[i].glide
		var hip := legs[i].hip
		for k in n:
			var rises := absf(flat[maxi(k - brief, 0)] - flat[k]) + absf(flat[mini(k + brief, n - 1)] - flat[k])
			var sure := 1.0 / (1.0 + pow(glide[k] / STILL, 2.0) + pow(rises / SLACK, 2.0))
			sure *= smoothstep(LIES, 2.0 * LIES, hip[k].y - flat[k]) * (1.0 - smoothstep(0.5 * APART, APART, flat[k] - other[k]))
			sum[k] += sure * flat[k]
			all[k] += sure + 1e-9
	var fades := exp(-dt / EASE)
	var after := sum.duplicate()
	var after_all := all.duplicate()
	for k in range(n - 2, -1, -1):
		after[k] += fades * after[k + 1]
		after_all[k] += fades * after_all[k + 1]
	var ups := PackedFloat32Array()
	var before := 0.0
	var before_all := 0.0
	for k in n:
		ups.append(-(before + after[k]) / (before_all + after_all[k]))
		before = (before + sum[k]) * fades
		before_all = (before_all + all[k]) * fades
	return ups


# each foot laid flat where it is near the floor, but for its own pitch, no faster than in EASE seconds; and its toes, in twice that time, level
# under a heel that is up, unless the foot is turned right over. `high`: what is to be added to its height there; `own`: how much of a key is
# the capture's; none for a clip that is none
static func _lay(g: Leg, high: PackedFloat32Array, own: PackedFloat32Array, dt: float) -> void:
	var n := g.foot.size()
	var made := own.is_empty()
	var straight := g.thigh_long + g.shin_long
	var foot: Array[Quaternion] = []                 # what the foot is to be turned by, in its own space, to lie so
	var near := PackedFloat32Array()                 # how near the floor it is,
	var over := PackedFloat32Array()                 # whether it is turned over, or its toes are, back under it,
	var may := PackedFloat32Array()                  # and whether it can be standing at all: the hips over it, and no more out than a marker is
	var feet := g.foot
	var toes := g.toes
	var hip := g.hip
	var knee := g.knee
	var ankle := g.ankle
	var down := g.down
	var pitch := g.pitch
	var flats := g.flat
	var heads := g.heads
	for k in n:
		var came := feet[k]
		var way := came * Vector3.BACK
		foot.append(came.inverse() * Quaternion(Vector3.UP, heads[k] if made else atan2(way.x, way.z)) * Quaternion(Vector3.RIGHT, -deg_to_rad(pitch[k])))
		near.append(1.0 if down[k] else 1.0 - smoothstep(0.5 * CLEAR, 2.0 * CLEAR, flats[k] + high[k]))
		over.append(maxf(smoothstep(95.0, 130.0, absf(_pitch(came))), smoothstep(110.0, 140.0, absf(_pitch(toes[k])))))
		var squats := 1.0 if made else smoothstep(0.6, 0.75, (knee[k].y - ankle[k].y) / g.shin_long)      # its shin up, not along the floor
		var over_it := smoothstep(LIES, lerpf(2.0 * LIES, KNEELS, squats), hip[k].y - flats[k])
		if made:                                     # (nor on its instep, behind one that kneels, on its heel's end or on its side)
			var tilt := _tilt(came).x
			may.append(over_it * (1.0 - smoothstep(100.0, 112.0, tilt)) * (1.0 - smoothstep(25.0, 40.0, -tilt))
				* (1.0 - smoothstep(40.0, 55.0, _leans(came))))
			continue
		var most := lerpf(35.0, 80.0, smoothstep(0.35, 0.7, hip[k].y / straight))
		var out := rad_to_deg(Quaternion().angle_to(foot[k]))
		may.append(over_it * (1.0 - smoothstep(0.82, 0.97, absf(way.y))) * (1.0 - smoothstep(most, most + 20.0, out)))
	var tips := near.duplicate()
	if made:
		_all_through(g, may)
		for k in n:
			tips[k] = minf(tips[k], may[k])
	_widen(tips, 0.5 * dt / EASE)
	_widen(over, 0.5 * dt / EASE)
	_widen(near, dt / EASE)
	for k in n:                                      # (the least of what those near it may)
		may[k] = -may[k]
	_widen(may, dt / EASE)
	var on := PackedInt32Array()
	for k in n:
		near[k] = smoothstep(0.0, 1.0, minf(near[k], -may[k]))
		if near[k] > 0.9:
			on.append(k)
	var next := 0
	for k in n:
		var turn := foot[k]
		if near[k] > 0.9:
			next += 1
		else:
			var as_near := Quaternion()              # further up what it took before and after
			if not on.is_empty():
				var from := on[maxi(next - 1, 0)]
				var to := on[mini(next, on.size() - 1)]
				as_near = foot[from].slerp(foot[to], smoothstep(from, to, k) if to > from else 0.0)
				if made:                             # (one that is made goes through the air as it is made)
					var off := minf(k - from if k > from else n, to - k if to > k else n) * dt
					as_near = as_near.slerp(Quaternion(), smoothstep(0.0, LETS_GO, off))
			turn = as_near.slerp(turn, near[k])
		var came := feet[k]
		var bent := came.inverse() * toes[k]
		var by := 1.0 if made else own[k]
		var toe := toes[k].slerp(came * turn * bent, by)
		came = came * Quaternion().slerp(turn, by)
		feet[k] = came
		var flat := Quaternion(Vector3.RIGHT, deg_to_rad(clampf(_pitch(came), -TOES_UP, 0.0)))
		toes[k] = came * (came.inverse() * toe).slerp(flat, smoothstep(0.0, 1.0, minf(tips[k], 1.0 - over[k])) * by)
	g.sole = g.lows()


# `x` all through a stand what it is at the most there: a foot is not to lie one way and then another as the hips go down over it
static func _all_through(g: Leg, x: PackedFloat32Array) -> void:
	var down := g.down
	var since := -1
	for k in x.size() + 1:
		if k < x.size() and down[k]:
			since = k if since < 0 else since
		elif since >= 0:
			var most := 0.0
			for j in range(since, k):
				most = maxf(most, x[j])
			for j in range(since, k):
				x[j] = most
			since = -1


# `x` raised wherever it falls, or rises, by more than `step` from key to key
static func _widen(x: PackedFloat32Array, step: float) -> void:
	for k in range(1, x.size()):
		x[k] = maxf(x[k], x[k - 1] - step)
	for k in range(x.size() - 2, -1, -1):
		x[k] = maxf(x[k], x[k + 1] - step)


# in a capture a leg near straight has its knee any way, back too, and its thigh turned with it: there it goes by the foot, as far to the side
# of where that points as it does before and after
static func _knees_by_foot(g: Leg) -> void:
	var hip := g.hip
	var knee := g.knee
	var ankle := g.ankle
	var foot := g.foot
	var bends := g.bends
	var n := hip.size()
	var legs := PackedVector3Array()
	var ahead := PackedVector3Array()
	var aside := PackedFloat32Array()                # radians, about the leg
	var sure := PackedFloat32Array()
	var known := PackedInt32Array()
	for k in n:
		legs.append((ankle[k] - hip[k]).normalized())
		ahead.append((foot[k] * Vector3.BACK).slide(legs[k]))
		var bend := (knee[k] - hip[k]).slide(legs[k])
		aside.append(ahead[k].signed_angle_to(bend, legs[k]))
		sure.append(maxf(smoothstep(0.25 * BOWED, BOWED, bend.length()), 1.0 - smoothstep(0.2, 0.5, ahead[k].length())))
		if sure[k] == 1.0 and ahead[k].length() > 0.5:
			known.append(k)
	var next := 0
	for k in n:
		var to := 0.0
		if not known.is_empty():
			if next < known.size() and known[next] == k:
				next += 1
			var from := known[maxi(next - 1, 0)]
			var till := known[mini(next, known.size() - 1)]
			to = lerp_angle(aside[from], aside[till], smoothstep(from, till, k) if till > from else 0.0)
		bends.append(ahead[k].normalized().rotated(legs[k], lerp_angle(to, aside[k], sure[k])))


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
		if legs[i].clear.is_empty():
			return false                         # (it never lies flat, or never leaves the floor)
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
	g.first.resize(n)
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
			g.first[(s[0] + j) % n] = maxf(0.0, -_pitch(g.foot[posmod(s[0] - 1, n)])) * (1.0 - smoothstep(0.0, LOWERS, (j + 1) * dt))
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
		# (from side to side each step is level by itself, not all of them together, and so is a foot that passes low)
		var near := maxf(g.bears[k], 1.0 - smoothstep(0.5 * CLEAR, 2.0 * CLEAR, sole[k] - g.stood))
		var level := Quaternion(g.ahead[k], -asin(clampf((g.foot[k] * Vector3.RIGHT).y, -1.0, 1.0)) * near)
		g.foot[k] = level * g.foot[k]
		g.toes[k] = level * g.toes[k]
		var p := _pitch(g.foot[k])
		var want := p if p < UP / 2.0 else UP / 2.0 * (2.0 - exp(1.0 - p / (UP / 2.0)))
		if g.share[k] >= 0.0 and want < 0.0:
			var i := 0
			while LATE[i + 1][0] < g.share[k] and i + 2 < LATE.size():
				i += 1
			var late := remap(g.share[k], LATE[i][0], LATE[i + 1][0], LATE[i][1], LATE[i + 1][1])
			var shin := (g.knee[k] - g.ankle[k]).normalized()
			want = maxf(want, minf(-maxf(late, g.first[k]), ANKLE - rad_to_deg(atan2(shin.dot(g.ahead[k]), shin.y))))
		var up := Quaternion((g.foot[k] * Vector3.RIGHT).normalized(), deg_to_rad(p - want))
		g.pitch[k] = want
		g.foot[k] = up * g.foot[k]
		g.toes[k] = up * g.toes[k]
		# the toes flat on the floor under a heel that is up
		var press := g.bears[k] * clampf(1.0 - want / 3.0, 0.0, 1.0)
		if press > 0.0:
			g.toes[k] = Quaternion().slerp(Quaternion(g.toes[k] * Vector3.UP, Vector3.UP), press) * g.toes[k]
	var clear := g.clear.duplicate()
	for k in n:
		if g.bears[k] == 0.0:
			g.clear[k] = (clear[k - 1] + 2.0 * clear[k] + clear[(k + 1) % n]) / 4.0
	for j in range(2 * n, 0, -1):
		g.clear[j % n] = minf(g.clear[j % n], g.clear[(j + 1) % n] + DROPS * dt)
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


# which way each knee goes, key by key: as the clip bends it; a leg near straight hardly says, and has it from the keys before and after
# that do, by how its thigh is turned
static func _knees(g: Leg) -> void:
	var hip := g.hip
	var knee := g.knee
	var ankle := g.ankle
	var thigh := g.thigh
	var bends := g.bends
	var n := hip.size()
	var own := PackedVector3Array()          # in the thigh's own space
	var sure := PackedFloat32Array()
	var known := PackedInt32Array()
	for k in n:
		var bend := (knee[k] - hip[k]).slide((ankle[k] - hip[k]).normalized())
		own.append(thigh[k].inverse() * bend.normalized())
		sure.append(smoothstep(0.25 * BOWED, BOWED, bend.length()))
		if sure[k] == 1.0:
			known.append(k)
	var next := 0
	for k in n:
		if sure[k] == 1.0:
			next += 1
			bends.append(thigh[k] * own[k])
			continue
		var like := _ahead(g.foot[k])            # (never bent: as the foot points)
		if not known.is_empty():
			var from := known[next - 1] if next > 0 else known[-1] - n
			var to := known[next] if next < known.size() else known[0] + n
			like = thigh[k] * own[posmod(from, n)].lerp(own[posmod(to, n)], smoothstep(from, to, k)).normalized()
		bends.append(like.lerp(thigh[k] * own[k], sure[k]))


# a leg bent so that its ankle comes to `to`, or as near as it reaches, with the knee on the side that `out` points to: the turn of the
# whole leg, then of the shin, and where the ankle then is
static func bend(hip: Vector3, knee: Vector3, ankle: Vector3, to: Vector3, out: Vector3) -> Array:
	var turns: Array[Quaternion] = [Quaternion(), Quaternion()]
	var at := Leg.bend_leg(turns, hip, knee, ankle, to, out)
	return [turns[0], turns[1], at]


# the hips let down by `drop` and each leg solved again to its foot, written into the clip
static func _solve(a: Animation, legs: Array[Leg], drop: PackedFloat32Array) -> void:
	var n := drop.size()
	var hips := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	for g in legs:
		_knees(g)
		var thighs: Array[Quaternion] = []
		var shins: Array[Quaternion] = []
		var bends := PackedFloat32Array()
		for k in n:
			var to: Vector3
			if g.to.is_empty():
				to = (g.ankle[k] + Vector3(0.0, -drop[k], 0.0)).lerp(g.set_down(k, g.foot[k], g.toes[k], g.pitch[k]), g.bears[k])
				to.y = maxf(to.y, g.clear[k] - g.lowest(g.foot[k], g.toes[k]))
			else:
				to = g.to[k]
			to = g.bend_to(k, drop[k], to)
			thighs.append(g.bent[0])
			shins.append(g.bent[1])
			# and the toes' ends with it
			bends.append(0.0)
			var end := g.toes[k] * g.tip
			var up := g.clear[k] - to.y - (g.foot[k] * g.joint).y
			if end.y < up:
				var ahead := _toes_ahead(end, g.ahead[k])
				var way := (ahead * sqrt(maxf(0.0, end.length_squared() - up * up)) + Vector3.UP * up).normalized()
				end = end.normalized()
				bends[k] = rad_to_deg(end.angle_to(way))
				g.toes[k] = Quaternion(end, way) * g.toes[k]
		_ease_toes(g, bends, TOES_UP * a.length / n / EASE, true, false)
		for k in n:
			var hip_turn: Quaternion = a.track_get_key_value(hips, k)
			var thigh := thighs[k]
			var shin := shins[k]
			var foot := g.foot[k] * g.foot_rest
			var turns := [hip_turn.inverse() * thigh, thigh.inverse() * shin, shin.inverse() * foot, foot.inverse() * g.toes[k] * g.toes_rest]
			for i in 4:
				a.track_set_key_value(g.tracks[i], k, (turns[i] as Quaternion).normalized())
				if k == 0:                           # (and the last key is the first again)
					a.track_set_key_value(g.tracks[i], n, (turns[i] as Quaternion).normalized())
	for k in n:
		a.track_set_key_value(place, k, (a.track_get_key_value(place, k) as Vector3) - Vector3(0.0, drop[k], 0.0))
	var last: Vector3 = a.track_get_key_value(place, n)
	last.y = (a.track_get_key_value(place, 0) as Vector3).y
	a.track_set_key_value(place, n, last)
