extends RefCounted
## Somebody who stays where he is at a work that is a walk, made once as the clips are loaded (KCharFigure.clip_library), for everybody on
## that body.
##
## A town has people stand at their work in a clip that was made for somebody on his way: its herders and its builders with a load in their arms
## (ual_carry), its oil workers at a wheel (ual_push), a steward with a crate (walk_carry). Under somebody who goes nowhere such a clip treads on
## the spot, and the foot that bears him slides half a metre back at every step. So there is a standing form of each: he has the load in his arms
## as in the walk, or leans on what he pushes, on two feet that stay where they stand.
##
## Who holds something stands on the legs of LEGS and breathes, shifts his weight from one foot onto the other, and looks about a little, if his head
## has nothing to carry and nothing to aim. Who pushes (PUSHES) stands as his clip has him while both his feet are on the ground, the back one on its
## ball, and shoves: leans into it, holds, and eases back. A walk or a run with nothing in it (PLAIN) is just standing about.
##
## KratorSimCrowd.gait_of asks for it, by who goes and who stands; the towns need not know. tests/character/standing_work_test.gd holds them to it.
const KCharTread := preload("res://krator/character/kchar_tread.gd")
const KCharLaden := preload("res://krator/character/kchar_laden.gd")

const NAME := "stand_"           # and the clip it is made of
const PLAIN := {"walk": "idle", "walk_formal": "idle", "walk_limp": "idle", "walk_injured": "idle", "walk_back": "idle", "run": "idle", "ual_jog": "idle",
	"sprint": "idle", "khipu_relay_run": "idle", "crouch_walk": "ual_crouch", "ual_crouch_walk": "ual_crouch"}
const PUSHES := ["ual_push", "push"]
const LEGS := "ual_lantern"      # feet apart and one ahead of the other, the knees not quite straight
# who has his trunk from LEGS too, and leans back so many degrees against his load: in his own clip he leans back twenty, his face to the sky
const UPRIGHT := {"ual_carry": 3.0}
const WORKS_ON := ["monk_kora_walk_wheel", "walk_drop_spin"]      # his hands go on with it as in the walk: a prayer wheel, a spindle
# and whose head keeps still: under a load, or behind a sight
const HEAD_STILL := ["walk_tumpline", "walk_head_basket", "double_dark_ramp_procession", "bow_walk", "walk_shoot", "walk_shoot_high", "walk_yoke",
	"carry_body_shoulder"]
const SECS := 7.5                # how long it is: once from foot to foot and back, and two breaths
const KEYS := 8.0                # a second
const SAMPLES := 12              # of a walk, for what it has in the middle of its swing
const SWAYS := 0.018             # metres the hips go to either side,
const TIPS := 1.0                # and degrees they tip, the side he stands on up,
const RIGHTS := 0.5              # and his trunk the other way
const BREATH := {"Spine1": -0.7, "Spine2": -1.8, "Neck": -1.0}      # degrees each is thrown back by a breath
const GLANCE := [[0.0, 0.0], [0.28, 0.0], [0.38, 9.0], [0.60, 9.0], [0.72, -6.0], [0.90, -6.0], [1.0, 0.0]]      # share of the time, degrees his head is turned
const SIDE_ON := 20.0            # degrees: whose hips are turned further than this as he goes stands turned so
const BRACED := 0.35             # of a leg: his feet are that far apart at the least when he pushes
const SHOVE := 2.4               # seconds from one shove to the next:
const LEANS_IN := 0.35           # the share of them in which he leans into it,
const HOLDS := 0.15              # and holds; and then he eases back
const AHEAD := 0.09              # metres his hips go forward,
const DOWN := 0.03               # and down,
const FURTHER := 4.0             # and degrees his trunk goes further over
const ALL_ALONG := [[0.0, 1e6]]     # for what a walk has its hands do in some seconds of it, clips.json's nock and face.when: an arrow kept on the string
const TRUNK := ["Spine", "Spine1", "Spine2", "Neck", "Head"]
const HUNG_FROM := {"Spine": "Hips", "Spine1": "Spine", "Spine2": "Spine1", "Neck": "Spine2", "Head": "Neck",
	"LeftShoulder": "Spine2", "LeftArm": "LeftShoulder", "RightShoulder": "Spine2", "RightArm": "RightShoulder"}

static var _forms := PLAIN.duplicate()      # a walk -> what somebody stands in who is asked for it


## what somebody who stands is in, `player` being his figure's, for the `clip` he is asked for: the same, if that is no walk
static func of(clip: String, player: AnimationPlayer) -> String:
	var form: String = _forms.get(clip, "")
	return form if form != "" and player != null and player.has_animation(form) else clip


## the standing forms added to a body's clips, once those they are made of are in it. `data`: clips.json's clips by key
static func add(lib: AnimationLibrary, sk: Skeleton3D, data: Dictionary) -> void:
	var stances := {}
	for clip: String in lib.get_animation_list():
		if PLAIN.has(clip) or lib.has_animation(NAME + clip) or not KCharTread.walks(clip, data):
			continue
		var walk := lib.get_animation(clip)
		var a: Animation = null
		if clip in PUSHES:
			a = _pushing(walk, sk)
		elif lib.has_animation(LEGS):
			var again := maxi(1, roundi(SECS / walk.length)) if clip in WORKS_ON else 0
			var secs := walk.length * again if again > 0 else SECS
			if not stances.has(secs):
				stances[secs] = _stance(lib.get_animation(LEGS), sk, secs)
			a = _holding(clip, walk, lib.get_animation(LEGS), stances[secs], again, sk)
		if a != null:
			lib.add_animation(NAME + clip, a)
			_forms[clip] = NAME + clip
	for made: String in KCharLaden.MADE:           # (who walks with a load in his arms has a form of his own: KCharLaden makes the two together)
		_forms[made] = NAME + (made if KCharLaden.MADE[made].has("stands") else str(KCharLaden.MADE[made]["load"]))


## what is on record for a clip (clips.json's, posture.json's), by clip: a standing form has what its walk has
static func records(by_clip: Dictionary, data: Dictionary) -> void:
	for clip: String in data.keys():
		var of_walk: Variant = by_clip.get(clip)
		if of_walk is Dictionary and not by_clip.has(NAME + clip) and not PLAIN.has(clip) and KCharTread.walks(clip, data):
			var rec := (of_walk as Dictionary).duplicate()
			rec.erase("derive")
			if rec.has("key"):
				rec["key"] = NAME + clip
			if rec.has("nock"):
				rec["nock"] = ALL_ALONG
			if rec.has("face") and (rec["face"] as Dictionary).has("when"):
				rec["face"] = (rec["face"] as Dictionary).merged({"when": ALL_ALONG}, true)
			by_clip[NAME + clip] = rec


# ---- who holds something

# the hips and the legs of somebody who stands as `quiet` has him when it begins, `secs` seconds of it, his feet laid flat and kept there
static func _stance(quiet: Animation, sk: Skeleton3D, secs: float) -> Animation:
	var place := quiet.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var stands := KCharTread._legs(quiet, sk, quiet.track_get_key_count(place) if place >= 0 else 1)
	if stands.is_empty():
		return null
	var hips_at: Vector3 = quiet.track_get_key_value(place, 0)
	var hips: Quaternion = quiet.track_get_key_value(quiet.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D), 0)
	var onto := ((stands[0].ankle[0] - stands[1].ankle[0]) * Vector3(1, 0, 1)).normalized()
	var n := roundi(secs * KEYS)
	var at := PackedVector3Array()
	var turns: Array[Quaternion] = []
	for k in n:
		var sway := sin(TAU * k / n)
		at.append(hips_at + onto * (SWAYS * sway))
		turns.append(Quaternion(Vector3.BACK, deg_to_rad(TIPS * sway)) * hips)
	var ankles := PackedVector3Array()
	var feet: Array[Quaternion] = []
	for g in stands:
		var ahead := KCharTread._ahead(g.foot[0])
		var flat := Quaternion(Vector3.UP, atan2(ahead.x, ahead.z))
		feet.append(flat)
		ankles.append(Vector3(g.ankle[0].x, -g.lowest(flat, flat), g.ankle[0].z))
	return _on_feet(quiet, 0.0, sk, secs, at, turns, ankles, feet, feet)


# a clip `secs` long with the hips at `at`, turned by `turns`, key by key, and the legs, as `from` has them at `when`, bent so that each ankle stays at
# its place and each foot and its toes turned as they are
static func _on_feet(from: Animation, when: float, sk: Skeleton3D, secs: float, at: PackedVector3Array, turns: Array[Quaternion], ankles: PackedVector3Array,
		feet: Array[Quaternion], toes: Array[Quaternion]) -> Animation:
	var n := at.size()
	var out := Animation.new()
	out.length = secs
	out.loop_mode = Animation.LOOP_LINEAR
	var place := out.add_track(Animation.TYPE_POSITION_3D)
	var hips := out.add_track(Animation.TYPE_ROTATION_3D)
	out.track_set_path(place, NodePath("Skeleton3D:Hips"))
	out.track_set_path(hips, NodePath("Skeleton3D:Hips"))
	for k in n + 1:
		out.track_insert_key(place, secs * k / n, at[k % n])
		out.track_insert_key(hips, secs * k / n, turns[k % n].normalized())
	for side: String in ["Left", "Right"]:
		for joint: String in ["UpLeg", "Leg", "Foot", "ToeBase"]:
			var path := NodePath("Skeleton3D:" + side + joint)
			var q := from.rotation_track_interpolate(from.find_track(path, Animation.TYPE_ROTATION_3D), when)
			var i := out.add_track(Animation.TYPE_ROTATION_3D)
			out.track_set_path(i, path)
			for k in n + 1:
				out.track_insert_key(i, secs * k / n, q)
	var legs := KCharTread._legs(out, sk)
	var drop := PackedFloat32Array()
	drop.resize(n)
	var spare := 0.0                             # (as high as the leg reaches that has the farthest to)
	for i in 2:
		var g := legs[i]
		g.clear.resize(n)
		g.reach = (g.thigh_long + g.shin_long) * KCharTread.REACH
		for k in n:
			g.bears.append(1.0)
			g.ahead.append(KCharTread._ahead(feet[i]))
			g.foot[k] = feet[i]
			g.toes[k] = toes[i]
			g.to.append(ankles[i])
			var by := ankles[i] - g.hip[k]
			spare = minf(spare, by.y + sqrt(maxf(0.0, g.reach * g.reach - by.x * by.x - by.z * by.z)))
	drop.fill(-spare)
	KCharTread._solve(out, legs, drop)
	out.set_meta(KCharTread.MENDED, true)
	return out


# `walk` as somebody does it who stands as `stance` has him, his hands going on with their work `again` times over (0: they are still)
static func _holding(clip: String, walk: Animation, quiet: Animation, stance: Animation, again: int, sk: Skeleton3D) -> Animation:
	if stance == null:
		return null
	var own := _in_the_middle(walk, sk)
	var out := stance.duplicate() as Animation
	out.set_meta(KCharTread.MENDED, true)
	var hips := out.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	var n := out.track_get_key_count(hips) - 1
	var heads := _heads(own["Hips"], "Hips", sk)
	if absf(heads) > SIDE_ON:
		var place := out.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
		var by := Quaternion(Vector3.UP, deg_to_rad(heads - _heads(out.track_get_key_value(hips, 0), "Hips", sk)))
		for k in n + 1:
			out.track_set_key_value(hips, k, by * (out.track_get_key_value(hips, k) as Quaternion))
			out.track_set_key_value(place, k, by * (out.track_get_key_value(place, k) as Vector3))
	# how his trunk is turned in his own space: as in the walk, in the middle of its swing
	var trunk := own
	if UPRIGHT.has(clip):
		trunk = _in_the_middle(quiet, sk)
		for joint: String in TRUNK:
			trunk[joint] = Quaternion(Vector3.UP, -deg_to_rad(_heads(trunk[joint], joint, sk))) * (trunk[joint] as Quaternion)
			if joint.begins_with("Spine"):
				trunk[joint] = Quaternion(Vector3.RIGHT, -deg_to_rad(UPRIGHT[clip])) * (trunk[joint] as Quaternion)
	_live(out, trunk, 0.0 if clip in HEAD_STILL else 1.0)
	for i in walk.get_track_count():
		var path := walk.track_get_path(i)
		var bone := path.get_concatenated_subnames()
		var type := walk.track_get_type(i)
		if out.find_track(path, type) >= 0:
			continue
		if again > 0 and _moves(walk, i):
			_over_again(walk, i, again, out)
			continue
		var to := out.add_track(type)
		out.track_set_path(to, path)
		if type != Animation.TYPE_ROTATION_3D:
			out.track_insert_key(to, 0.0, walk.track_get_key_value(i, 0))
		elif bone in ["LeftArm", "RightArm"]:    # (the arms point where they do in the walk, however his chest is turned)
			var shoulder := (own[HUNG_FROM[HUNG_FROM[bone]]] as Quaternion).inverse() * (own[HUNG_FROM[bone]] as Quaternion)
			out.track_insert_key(to, 0.0, (((trunk["Spine2"] as Quaternion) * shoulder).inverse() * (own[bone] as Quaternion)).normalized())
		else:
			out.track_insert_key(to, 0.0, _middle(walk, i, SAMPLES if _moves(walk, i) else 1))
	return out


# his trunk, his neck and his head, turned as in `trunk`, breathe and right themselves over his feet, and he looks about, by `about` of GLANCE
static func _live(a: Animation, trunk: Dictionary, about: float) -> void:
	var hips := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	var n := a.track_get_key_count(hips) - 1
	var tracks := []
	for joint: String in TRUNK:
		tracks.append(a.add_track(Animation.TYPE_ROTATION_3D))
		a.track_set_path(tracks[-1], NodePath("Skeleton3D:" + joint))
	for k in n + 1:
		var part := float(k % n) / n
		var breath := fmod(part * 2.0, 1.0)
		breath = smoothstep(0.0, 0.4, breath) * (1.0 - smoothstep(0.4, 1.0, breath))
		var glance := _along(GLANCE, part) * about
		var upright := Quaternion(Vector3.BACK, deg_to_rad(-RIGHTS * sin(TAU * part)))
		var below: Quaternion = a.track_get_key_value(hips, k)
		for j in TRUNK.size():
			var joint: String = TRUNK[j]
			var turn := upright * Quaternion(Vector3.RIGHT, deg_to_rad(float(BREATH.get(joint, 0.0)) * breath)) * (trunk[joint] as Quaternion)
			if j > 2:
				turn = Quaternion(Vector3.UP, deg_to_rad(glance * (1.0 if joint == "Head" else 0.4))) * turn
			a.track_insert_key(tracks[j], a.length * k / n, (below.inverse() * turn).normalized())
			below = turn


# a track of a clip's `times` over, one after the other
static func _over_again(from: Animation, track: int, times: int, into: Animation) -> void:
	var to := into.add_track(from.track_get_type(track))
	into.track_set_path(to, from.track_get_path(track))
	for t in times:
		for k in from.track_get_key_count(track) - (0 if t == times - 1 else 1):
			into.track_insert_key(to, from.length * t + from.track_get_key_time(track, k), from.track_get_key_value(track, k))


# ---- who pushes

static func _pushing(walk: Animation, sk: Skeleton3D) -> Animation:
	var legs := KCharTread._legs(walk, sk)
	if legs.is_empty():
		return null
	var place := walk.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var hips := walk.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
	# both feet on the ground, one behind the other, and the front one as far under him as it gets (a coat hangs over that thigh then)
	var key := -1
	var least := INF
	var low := INF
	var mean := 0.0
	var n := legs[0].hip.size()
	for k in n:
		low = minf(low, minf(_sole(legs[0], k), _sole(legs[1], k)))
		mean += (walk.track_get_key_value(place, k) as Vector3).z / n
	for k in n:
		var ahead := maxf(legs[0].ankle[k].z, legs[1].ankle[k].z)
		var apart := ahead - minf(legs[0].ankle[k].z, legs[1].ankle[k].z)
		ahead -= (walk.track_get_key_value(place, k) as Vector3).z
		if maxf(_sole(legs[0], k), _sole(legs[1], k)) < low + 0.015 and apart > BRACED * (legs[0].thigh_long + legs[0].shin_long) and ahead < least:
			least = ahead
			key = k
	if key < 0:
		return null
	var when := walk.track_get_key_time(place, key)
	var stands: Vector3 = walk.track_get_key_value(place, key)
	var on := Vector3(0.0, 0.0, clampf(mean, -0.3, 0.0) - stands.z)      # (he stands no further from his place than in the walk)
	var keys := roundi(SHOVE * 1.5 * KEYS)
	var at := PackedVector3Array()
	var turns: Array[Quaternion] = []
	for k in keys:
		at.append(stands + on + Vector3(0.0, -DOWN, AHEAD) * _shoves(float(k) / keys))
		turns.append(walk.track_get_key_value(hips, key))
	var ankles := PackedVector3Array()
	var feet: Array[Quaternion] = []
	var toes: Array[Quaternion] = []
	for g in legs:
		feet.append(g.foot[key])
		toes.append(g.toes[key])
		ankles.append(Vector3(g.ankle[key].x, -g.lowest(g.foot[key], g.toes[key]), g.ankle[key].z) + on)
	var out := _on_feet(walk, when, sk, SHOVE, at, turns, ankles, feet, toes)
	var trunk := _in_the_middle(walk, sk)
	for i in walk.get_track_count():
		var path := walk.track_get_path(i)
		var bone := path.get_concatenated_subnames()
		var type := walk.track_get_type(i)
		if out.find_track(path, type) >= 0:
			continue
		var to := out.add_track(type)
		out.track_set_path(to, path)
		if not bone in TRUNK:
			out.track_insert_key(to, 0.0, _middle(walk, i, SAMPLES if _moves(walk, i) else 1) if type == Animation.TYPE_ROTATION_3D else walk.track_get_key_value(i, 0))
			continue
		for k in keys + 1:
			var over := deg_to_rad(FURTHER * _shoves(float(k % keys) / keys))
			var turn := Quaternion(Vector3.RIGHT, over * _bows(bone)) * (trunk[bone] as Quaternion)
			var below: Quaternion = turns[0] if bone == "Spine" else Quaternion(Vector3.RIGHT, over * _bows(HUNG_FROM[bone])) * (trunk[HUNG_FROM[bone]] as Quaternion)
			out.track_insert_key(to, SHOVE * k / keys, (below.inverse() * turn).normalized())
	return out


# how far into a shove he is, `part` of the way from one to the next
static func _shoves(part: float) -> float:
	return smoothstep(0.0, LEANS_IN, part) * (1.0 - smoothstep(LEANS_IN + HOLDS, 1.0, part))


# and how much of FURTHER a joint goes over then: he keeps his eyes on what he pushes
static func _bows(joint: String) -> float:
	return 0.0 if joint == "Head" else (0.5 if joint == "Neck" else 1.0)


static func _sole(g: KCharTread.Leg, k: int) -> float:
	return g.ankle[k].y + g.lowest(g.foot[k], g.toes[k])


# ---- how a clip has somebody

# the joints of HUNG_FROM, and the hips, turned in his own space as a clip has them at a moment
static func _turned(a: Animation, sk: Skeleton3D, when: float) -> Dictionary:
	var out := {"Hips": a.rotation_track_interpolate(a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D), when)}
	for joint: String in HUNG_FROM:
		var i := a.find_track(NodePath("Skeleton3D:" + joint), Animation.TYPE_ROTATION_3D)
		out[joint] = (out[HUNG_FROM[joint]] as Quaternion) * (a.rotation_track_interpolate(i, when) if i >= 0 else sk.get_bone_rest(sk.find_bone(joint)).basis.get_rotation_quaternion())
	return out


# and in the middle of its swing
static func _in_the_middle(a: Animation, sk: Skeleton3D) -> Dictionary:
	var all := range(SAMPLES).map(func(s: int) -> Dictionary: return _turned(a, sk, a.length * s / SAMPLES))
	var out := {}
	for joint: String in all[0]:
		out[joint] = _mean(all.map(func(turned: Dictionary) -> Quaternion: return turned[joint]))
	return out


# whether a joint turns at all in a clip
static func _moves(a: Animation, track: int) -> bool:
	var n := a.track_get_key_count(track)
	return a.track_get_type(track) == Animation.TYPE_ROTATION_3D and range(1, 6).any(func(part: int) -> bool:
		return absf((a.track_get_key_value(track, 0) as Quaternion).dot(a.track_get_key_value(track, (n - 1) * part / 6))) < 0.99999)


static func _middle(a: Animation, track: int, samples: int) -> Quaternion:
	return _mean(range(samples).map(func(s: int) -> Quaternion: return a.rotation_track_interpolate(track, a.length * s / samples)))


static func _mean(turns: Array) -> Quaternion:
	var sum := Quaternion(0.0, 0.0, 0.0, 0.0)
	for q: Quaternion in turns:
		sum += q if q.dot(turns[0]) >= 0.0 else -q
	return sum.normalized()


# which way a joint heads that is turned so in his own space, degrees to his left, by the line across it
static func _heads(turn: Quaternion, joint: String, sk: Skeleton3D) -> float:
	var across := turn * (sk.get_bone_global_rest(sk.find_bone(joint)).basis.get_rotation_quaternion().inverse() * Vector3.RIGHT)
	return rad_to_deg(atan2(-across.z, across.x))


# what a list of [where, what] has at `x`, eased from one to the next
static func _along(list: Array, x: float) -> float:
	for i in range(1, list.size()):
		if x <= float(list[i][0]):
			return lerpf(list[i - 1][1], list[i][1], smoothstep(float(list[i - 1][0]), float(list[i][0]), x))
	return list[-1][1]
