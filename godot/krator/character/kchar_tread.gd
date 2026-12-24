extends RefCounted
## How a clip's feet meet the floor, put right once as the clip is loaded (KCharFigure.clip_library), for everybody who plays it.
##
## The clips came onto this rig with the nose of each foot tilted down, by an angle that stays the same all through a clip: the
## retarget (core/charactermodels/tools/make_pieces.py) lays our ankle-to-ball line along the other rig's, which slopes 8 to 40
## degrees more, by the rig. So people walked on their toes, the heel 5 to 9 cm off the floor through the whole step, and stood
## with the balls of their feet 4 to 10 cm under it.
##
## A walk (WALKS): each sole is turned flat by what it is out by in the middle of its own step. The foot then comes down on its heel
## with the toes up, lies flat, and its heel comes up late in the step, over toes that stay on the floor. The hips come down by what
## the legs need to reach that, going up and down no further than before, and thigh and shin are solved again with the knee in the
## clip's own plane. Where a foot stands, front to back, is the clip's, so the clip's own speed is too (kchar_stride.gd).
## A clip that stands (STANDS): each foot is turned flat by one angle, and the hips lifted or let down by one height, for the whole
## clip (where one foot is then 1.5 cm higher than the other, as in idle_1 and idle_5, the clip goes the next way).
## One that does more (MOVES), whose feet leave the floor or whose pelvis bends so far that its feet do: they are turned back at every
## key by what their rig has them out by, which a clip of the same rig that only stands shows. A foot that is down goes to the floor,
## flat or on its toes, the hips up or down with it as far as knees and hands have room, and the legs are solved again; a foot in the
## air goes with the hips, and none goes under the floor. Where there is a seat (SITS) the hips stay on it until they rise from it,
## where there is no floor (FLIES) the feet are only turned.
##
## The arms and the back are the clip's own in all of these, so whatever two hands hold is held as it was. `idle` and what is made
## from it, the runs and the clip packs but for the few named here are left as they are.
##
## tests/character/walker_feet_test.gd holds all this, on every body.

const WALKS := ["walk", "walk_formal", "walk_carry", "crouch_walk", "push", "walk_shoot_high", "ual_carry", "ual_push", "ual_crouch_walk"]
const STANDS := ["idle_1", "idle_3", "idle_4", "idle_5", "idle_6", "idle_7", "idle_8", "idle_9", "idle_10", "idle_11", "idle_12", "idle_13",
	"idle_15",                   # (idle_14 kicks)
	"wave", "talk_open", "orate", "argue", "shrug", "fist_pump", "dance_joyful",
	"ual_talk", "ual_lantern", "ual_interact", "ual_consume", "ual_chop", "ual_jab", "ual_hit_chest", "ual_hit_head", "ual_shield_up", "ual_shield_bash",
	"ual_sword_idle", "ual_pistol_idle", "ual_pistol_aim", "ual_pistol_shoot", "ual_pistol_reload", "spell_cast", "spell_ready", "nod", "lean_rail"]
# what does more than walk or stand, by the clip of its rig that only stands, whose feet show what that rig has them all out by
const MOVES := {
	"idle_3": ["walk_limp", "walk_injured", "walk_back", "walk_bucket", "bow_walk", "spear_walk",
		"combat_idle", "attack", "combo", "slash_up", "slash_right", "slash_charged", "axe_chop", "axe_spin", "blunt_swing", "shield_push", "block", "block_2",
		"parry", "parry_2h", "dodge_back", "dodge_step", "dodge_spin", "dodge_roll", "hit", "hit_2", "hit_body", "die", "dead", "fall_down", "knock_down", "get_up",
		"bow_draw", "bow_shot", "bow_scan", "pistol_draw", "pistol_shot", "reload", "gun_shot", "reload_kneel", "throw",
		"drink", "pick_up", "pick_up_side", "pick_fruit", "collect", "harvest", "open_door", "confused", "mirror", "lie_bed",
		"sit", "sit_drink", "sit_down", "stand_up", "dozing"],
	"talk_open": ["agree", "wave_big", "shout", "cheer", "cheer_rally", "cheer_hands_up", "stomp", "bow_formal", "bow_court", "kneel", "taunt_chest", "draw_water",
		"double_dark_raise_goblet", "clap_sit", "sit_answer",
		"jab_l", "jab_r", "hook_l", "hook_l_short", "hook_r_upper", "uppercut_l", "uppercut_r", "punch_combo_1", "punch_combo_2", "punch_combo_3", "shadow_box",
		"guard_block_1", "guard_block_2", "guard_block_3", "dodge_counter", "counterstrike", "elbow_strike", "knee_strike", "kick_front", "kick_roundhouse",
		"leg_sweep", "throw_grip", "throw_shoulder", "hit_face", "hit_face_2", "hit_slap", "guari_mace_strike", "guari_shield_block",
		"fight_step_l", "fight_step_r", "hit_flyup"],
	"ual_talk": ["ual_arms_folded", "ual_pickup_table", "ual_water", "ual_harvest", "ual_plant", "ual_repair", "ual_crouch", "ual_get_up", "ual_roll", "dance",
		"ual_cross", "ual_punch", "ual_throw", "ual_hook_rec", "ual_sword_a", "ual_sword_b", "ual_sword_c", "ual_sword_combo", "ual_sword_heavy", "ual_sword_dash",
		"ual_sword_block", "claw_swipe",
		"ual_sit", "ual_sit_talk", "ual_drive", "ual_sit_down", "ual_sit_up",
		"ual_jump", "ual_climb_up", "ual_swim", "ual_swim_idle", "ual_knockback", "ual_death", "ual_jog", "xp_rift_cast", "xp_frozen_strain",
		"xp_unfreeze_shatter"]}
const GOES := ["walk_limp", "walk_injured", "walk_back", "walk_bucket", "bow_walk", "spear_walk"]   # those of them that go over the ground,
# that have a seat, or a bed, and keep their hips on it,
const SITS := ["clap_sit", "sit_answer", "ual_sit", "ual_sit_talk", "ual_drive", "ual_sit_down", "ual_sit_up", "sit", "sit_drink", "sit_down", "stand_up",
	"dozing", "lie_bed"]
# and that have no floor under them, or meet it as they should once the feet are turned: nothing else is done to them
const FLIES := ["ual_jump", "ual_climb_up", "ual_swim", "ual_swim_idle", "ual_jog", "xp_rift_cast", "xp_frozen_strain", "cyberlich_float_manifold_cast"]
const ANEW := ["xp_stagger"]     # made from a clip in these lists, but on feet of its own that are right as they are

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
const UNEVEN := 0.015            # metres: with one sole this much higher than the other, one height for the hips does not do for both feet
const SETTLE := 0.05             # seconds: how smoothly the hips come down,
const EASE := 0.1                # and over how long a foot goes from the clip's way through the air to the floor, and back
# where a clip moves its feet about, one is down while
const LIES := 6.0                # it is no more degrees than this from flat, or its toes, under a heel that is up,
const PRESSED := 15.0            # no more than this,
const SLIDES := 0.35             # and it goes over the floor no faster than this, metres a second,
const LEANS := 22.0              # (or stands as still as this, rolled over or with the toes up by no more than that,
const STILL := 0.15              # and is laid flat)
const HANGS := 0.14              # and no higher than this over its lowest: so far off the floor some of them hold their feet as they bend
const KNEE := 0.055              # metres: the middle of a knee that rests on the floor is this high
const KNEELS := 0.2              # (as one does all through a clip that never has it higher than this, nor a foot down),
const HAND := 0.02               # and the joints of a hand this
const RISEN := 0.1               # metres: so far up from their seat the hips begin to go with the feet again
const MENDED := "treads"         # the mark on a clip that has been put right
# threads: more of them only wait for one another. Every look into an object, a call of the engine's or a `g.foot`, takes one lock for all
# of them, so what goes over a clip key by key here has the arrays in variables of its own, or is the leg's own function
const WORKERS := 4


## `clips`, a body's by name: the feet put right of every one in these lists and of every one made on the legs of such (clips.json derive.from)
static func mend(clips: Dictionary, sk: Skeleton3D, clip_data: Dictionary) -> void:
	sk.get_bone_global_rest(0)               # (which works out them all, here, before the workers read them)
	var out_by := {}
	for still: String in MOVES:
		var legs := _legs(clips[still], sk, 8) if clips.has(still) else []
		if not legs.is_empty():
			out_by[still] = [_flat(legs[0].foot), _flat(legs[0].toes), _flat(legs[1].foot), _flat(legs[1].toes)]
	var jobs: Array[Callable] = []
	for nm: String in clips:
		var from: Variant = ((clip_data.get(nm, {}) as Dictionary).get("derive", {}) as Dictionary).get("from")
		var how := _how(nm, nm, clips[nm], sk, out_by)
		if not how.is_valid() and from is String and not nm in ANEW:
			how = _how(from, nm, clips[nm], sk, out_by)
		if how.is_valid():
			jobs.append(how)
	var task := WorkerThreadPool.add_group_task(func(i: int) -> void: jobs[i].call(), jobs.size(), WORKERS, true, "krator feet")
	WorkerThreadPool.wait_for_group_task_completion(task)


# what puts `a`, the clip `nm`, right, if it stands on the legs of clip `of`
static func _how(of: String, nm: String, a: Animation, sk: Skeleton3D, out_by: Dictionary) -> Callable:
	if of in WALKS:
		return _walk.bind(a, sk)
	if of in STANDS:
		return _stand.bind(a, sk)
	for still: String in out_by:
		if of in MOVES[still]:
			return _turn_feet.bind(a, sk, out_by[still]) if of in FLIES or nm in FLIES else _move.bind(a, sk, out_by[still], of in SITS, of in GOES)
	return Callable()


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
	var sole: PackedFloat32Array             # how high over the floor the clip has the sole, once it is turned,
	var held: PackedFloat32Array             # and where it is down, and between those, how high it then is; empty if it never is
	var reach := 0.0                         # the longest the leg is to be, hip to ankle, metres
	var stood := 0.0                         # how high over the floor the clip has the sole, once it is flat
	var on := 0.0                            # how far ahead of there the foot is set down, metres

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

	# at each key, how much too high the hip lifted by `lift` is for a foot that goes straight down to the floor, as far as it bears
	func too_high(lift: PackedFloat32Array) -> PackedFloat32Array:
		var out := PackedFloat32Array()
		for k in lift.size():
			var to := hip[k] - ankle[k]
			out.append(0.0 if bears[k] <= 0.0 else maxf(0.0, to.y + lift[k] + held[k] - sqrt(maxf(0.0, reach * reach - to.x * to.x - to.z * to.z))) * bears[k])
		return out

	# where the ankle goes when the hips are lifted by `lift`: with a foot that is down to the floor, with one in the air as the hips do
	# (or, where they are not `free` of their seat, as when it is down), but never under the floor
	func goes_to(lift: PackedFloat32Array, free: PackedFloat32Array) -> PackedVector3Array:
		var out := PackedVector3Array()
		for k in lift.size():
			var by := lift[k] if held.is_empty() else lerpf(lift[k], -held[k], maxf(bears[k], 1.0 - free[k]))
			out.append(ankle[k] + Vector3(0.0, maxf(by, clear[k] - sole[k]), 0.0))
		return out

	# the leg written into the clip, whose hips are lifted by `lift`: thigh and shin turned to bring the ankle to `ankle_to`, or as near as
	# they reach, the foot as it is here, and the toes turned up where their ends would be less than `clear` over the floor
	func write(a: Animation, lift: PackedFloat32Array, ankle_to: PackedVector3Array) -> void:
		var hips := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_ROTATION_3D)
		for k in lift.size():
			var by := Vector3(0.0, lift[k], 0.0)
			var from := hip[k] + by
			var bent := knee[k] + by
			var long := clampf(from.distance_to(ankle_to[k]), absf(thigh_long - shin_long) + 0.001, (thigh_long + shin_long) * 0.9985)
			var way := (ankle_to[k] - from).normalized()
			var to := from + way * long
			var bend := (bent - from).slide(way).normalized()
			var along := (thigh_long * thigh_long - shin_long * shin_long + long * long) / (2.0 * long)
			var knee_to := from + way * along + bend * sqrt(maxf(0.0, thigh_long * thigh_long - along * along))
			var turn := Quaternion((bent - from).normalized(), (knee_to - from).normalized())
			var new_thigh := turn * thigh[k]
			var new_shin := Quaternion((turn * (ankle[k] + by - bent)).normalized(), (to - knee_to).normalized()) * turn * shin[k]
			var new_foot := foot[k] * foot_rest
			var new_toes := toes[k]
			var end := new_toes * tip
			var up := clear[k] - to.y - (foot[k] * joint).y
			if end.y < up:
				var level := end.slide(Vector3.UP)
				if level.length() < 0.01:
					level = (foot[k] * Vector3.RIGHT).cross(Vector3.UP)
				new_toes = Quaternion(end.normalized(), (level.normalized() * sqrt(maxf(0.0, end.length_squared() - up * up)) + Vector3.UP * up).normalized()) * new_toes
			a.track_set_key_value(tracks[0], k, ((a.track_get_key_value(hips, k) as Quaternion).inverse() * new_thigh).normalized())
			a.track_set_key_value(tracks[1], k, (new_thigh.inverse() * new_shin).normalized())
			a.track_set_key_value(tracks[2], k, (new_shin.inverse() * new_foot).normalized())
			a.track_set_key_value(tracks[3], k, (new_foot.inverse() * new_toes * toes_rest).normalized())


# both legs read at every `each`-th key, the last left out in a loop (it is the first again); [] where the clip lacks a track
static func _legs(a: Animation, sk: Skeleton3D, each := 1, loops := true) -> Array[Leg]:
	var out: Array[Leg] = []
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	if place < 0:
		return []
	var hips := _turns(a, sk, "Hips", place)
	if hips < 0:
		return []
	for side: String in ["Left", "Right"]:
		var g := Leg.new()
		var bones := PackedInt32Array()
		for b: String in ["UpLeg", "Leg", "Foot", "ToeBase"]:
			bones.append(sk.find_bone(side + b))
			g.tracks.append(_turns(a, sk, side + b, place))
			if g.tracks[-1] < 0:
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
		var tracks := g.tracks
		var hip := PackedVector3Array()
		var knee := PackedVector3Array()
		var ankle := PackedVector3Array()
		var toe := PackedVector3Array()
		var thigh := g.thigh
		var shin := g.shin
		var foot := g.foot
		var toes := g.toes
		var reach := 0.0
		for k in range(0, a.track_get_key_count(place) - (1 if loops else 0), each):
			var q: Quaternion = a.track_get_key_value(hips, k)
			var at: Vector3 = a.track_get_key_value(place, k) + q * to_thigh
			hip.append(at)
			q = q * (a.track_get_key_value(tracks[0], k) as Quaternion)
			thigh.append(q)
			at += q * to_knee
			knee.append(at)
			q = q * (a.track_get_key_value(tracks[1], k) as Quaternion)
			shin.append(q)
			at += q * to_ankle
			ankle.append(at)
			reach = maxf(reach, hip[-1].distance_to(at))
			q = q * (a.track_get_key_value(tracks[2], k) as Quaternion)
			foot.append(q * foot_back)
			at += q * to_toe
			toe.append(at)
			q = q * (a.track_get_key_value(tracks[3], k) as Quaternion)
			toes.append(q * toes_back)
		g.hip = hip
		g.knee = knee
		g.ankle = ankle
		g.toe = toe
		g.reach = clampf(reach, (g.thigh_long + g.shin_long) * BENT, (g.thigh_long + g.shin_long) * REACH)
		out.append(g)
	return out


# the track that turns `bone`, a key to each of the hips' place's, or -1. The importer leaves out a track that says no more than the
# bone's rest (the toes' of many clips): it is written in
static func _turns(a: Animation, sk: Skeleton3D, bone: String, place: int) -> int:
	var path := NodePath("Skeleton3D:" + bone)
	var track := a.find_track(path, Animation.TYPE_ROTATION_3D)
	if track < 0:
		track = a.add_track(Animation.TYPE_ROTATION_3D)
		a.track_set_path(track, path)
		var rest := sk.get_bone_rest(sk.find_bone(bone)).basis.get_rotation_quaternion()
		for k in a.track_get_key_count(place):
			a.rotation_track_insert_key(track, a.track_get_key_time(place, k), rest)
	return track if a.track_get_key_count(track) == a.track_get_key_count(place) else -1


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


static func _stand(a: Animation, sk: Skeleton3D) -> void:
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	if place < 0:
		return
	var legs := _legs(a, sk, maxi(1, a.track_get_key_count(place) / 40))
	if legs.is_empty():
		return
	var stands := PackedFloat32Array()       # how high over the floor each sole is once it is flat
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
				return                           # (a foot is lifted: this is no clip that only stands)
			if absf(pitch[k] - tilt) < ALIKE * 2.0:
				foot.append(g.foot[k])
				toes.append(g.toes[k])
		turn.append(_flat(foot))
		turn.append(_flat(toes))
		var sole := []
		for k in n:
			sole.append(g.ankle[k].y + g.lowest(g.foot[k] * turn[-2], g.toes[k] * turn[-1]))
		stands.append(_middle(sole))
	if absf(stands[0] - stands[1]) > UNEVEN:
		_move(a, sk, turn, false, false)
		return
	_turn_feet(a, sk, turn)
	for k in a.track_get_key_count(place):
		a.track_set_key_value(place, k, (a.track_get_key_value(place, k) as Vector3) - Vector3(0.0, (stands[0] + stands[1]) / 2.0, 0.0))
	a.set_meta(MENDED, true)


# all through the clip each foot and its toes turned from rest by `turn`: the left's foot and toes, the right's
static func _turn_feet(a: Animation, sk: Skeleton3D, turn: Array) -> void:
	var legs := _legs(a, sk, 1 << 20)
	for i in legs.size():
		var g := legs[i]
		# (a turn from rest, taken into the bone's own space)
		var foot := g.foot_rest.inverse() * (turn[i * 2] as Quaternion) * g.foot_rest
		var toes := g.toes_rest.inverse() * (turn[i * 2 + 1] as Quaternion) * g.toes_rest
		for k in a.track_get_key_count(g.tracks[2]):
			a.track_set_key_value(g.tracks[2], k, (a.track_get_key_value(g.tracks[2], k) as Quaternion) * foot)
			a.track_set_key_value(g.tracks[3], k, foot.inverse() * (a.track_get_key_value(g.tracks[3], k) as Quaternion) * toes)


# a clip that moves its feet about: turned back by what their rig has them out by, foot and toes lie at every key as they did on that rig,
# on the floor or in the air. The hips go up and down by what the feet that are down are off the floor, and the legs take what is left
# of it: all of it where the hips `sit`
static func _move(a: Animation, sk: Skeleton3D, out_by: Array, sit: bool, goes: bool) -> void:
	var loops := a.loop_mode != Animation.LOOP_NONE
	var legs := _legs(a, sk, 1, loops)
	if legs.is_empty():
		return
	var n := legs[0].hip.size()
	var dt := a.length / (n if loops else maxi(1, n - 1))
	var ground := _ground(legs, dt) if goes else Vector3.ZERO
	for i in 2:
		_find_down(legs[i], out_by[i * 2], out_by[i * 2 + 1], dt, loops, ground)
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var high := PackedFloat32Array()         # how high the hips are
	var knee := PackedFloat32Array()         # and the lower knee
	var knees := [legs[0].knee, legs[1].knee]
	for k in n:
		high.append((a.track_get_key_value(place, k) as Vector3).y)
		knee.append(minf(knees[0][k].y, knees[1][k].y))
	var seat: float = Array(high).min()
	var kneels: bool = legs[0].held.is_empty() and legs[1].held.is_empty() and Array(knee).max() < KNEELS        # on both knees all through
	var long := legs[0].thigh_long + legs[0].shin_long
	var stands := []                         # of each foot that is ever down: its `held` and `bears`
	for g in legs:
		if not g.held.is_empty():
			stands.append([g.held, g.bears])
	var lift := PackedFloat32Array()
	var free := PackedFloat32Array()         # 0 while the hips are on their seat, 1 while they go with the feet
	for k in n:
		free.append(smoothstep(RISEN, RISEN * 2.5, high[k] - seat) if sit else 1.0)
		if kneels:
			lift.append(KNEE - knee[k])
			continue
		var by := 0.0
		var all := 0.0
		var with := smoothstep(0.3, 0.6, high[k] / long)      # (hips that lie on the floor go with no foot in the air)
		for foot: Array in stands:
			var bears: float = foot[1][k]
			by -= foot[0][k] * (bears + 0.001)
			all += bears + 0.001
			with = maxf(with, bears)
		lift.append(by / maxf(all, 0.001) * with)
	var wide := maxf(SETTLE / dt, 0.5)
	lift = _smooth(lift, wide, loops)
	for k in n:
		lift[k] *= free[k]
	var hands := _hands(a, sk, lift)
	# lower where a leg that bears cannot reach the floor, higher where a knee would be in it, or a hand that the clip has over it
	for i in 3:
		var left := legs[0].too_high(lift)
		var right := legs[1].too_high(lift)
		var need := PackedFloat32Array()
		for k in n:
			var up := maxf(minf(0.0, HAND - hands[k]), KNEE - knee[k]) - lift[k]
			need.append((up if up > 0.0 else -maxf(left[k], right[k])) * free[k])
		var more := PackedFloat32Array()
		for k in n:
			var most := need[k]
			for j: int in [k - 1 if k > 0 or loops else 0, (k + 1) % n if loops else mini(k + 1, n - 1)]:
				if absf(need[j]) > absf(most):
					most = need[j]
			more.append(most)
		more = _smooth(more, wide, loops)
		for k in n:
			lift[k] += more[k] * free[k]
	for g in legs:
		g.write(a, lift, g.goes_to(lift, free))
	_lift(a, place, lift)
	if loops:
		_close(a, legs, n, sit)
	a.set_meta(MENDED, true)


# the hips lifted by so much at each key
static func _lift(a: Animation, place: int, by: PackedFloat32Array) -> void:
	for k in by.size():
		a.track_set_key_value(place, k, (a.track_get_key_value(place, k) as Vector3) + Vector3(0.0, by[k], 0.0))


# how high over the floor the lower hand is at the keys where the hips are to be let down (as `lift` has it); anywhere else, well out of its reach
static func _hands(a: Animation, sk: Skeleton3D, lift: PackedFloat32Array) -> PackedFloat32Array:
	var out := PackedFloat32Array()
	out.resize(lift.size())
	out.fill(9.0)
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	for side: String in ["Left", "Right"]:
		var arm := []                            # from the hips to the last joint of its middle finger: [track or -1, the bone's rest, whether it is the hand's]
		for bone: String in ["Hips", "Spine", "Spine1", "Spine2", side + "Shoulder", side + "Arm", side + "ForeArm", side + "Hand", side + "HandMiddle1",
				side + "HandMiddle2", side + "HandMiddle3"]:
			arm.append([a.find_track(NodePath("Skeleton3D:" + bone), Animation.TYPE_ROTATION_3D), sk.get_bone_rest(sk.find_bone(bone)), bone.contains("Hand")])
		for k in lift.size():
			if lift[k] > -HAND / 2.0:
				continue
			var t := a.track_get_key_time(place, k)
			var at: Vector3 = a.track_get_key_value(place, k)
			var turn := Quaternion()
			for b: Array in arm:
				var rest: Transform3D = b[1]
				if b != arm[0]:
					at += turn * rest.origin
				turn *= a.rotation_track_interpolate(b[0], t) if b[0] >= 0 else rest.basis.get_rotation_quaternion()
				if b[2]:
					out[k] = minf(out[k], at.y)
	return out


# a foot of such a clip turned, where it is down, laid flat there, and how far off the floor it goes between
static func _find_down(g: Leg, foot: Quaternion, toes: Quaternion, dt: float, loops: bool, ground: Vector3) -> void:
	var ankle := g.ankle
	var feet := g.foot
	var ends := g.toes
	var heel_at := g.heel
	var ball_at := g.ball
	var joint := g.joint
	var n := feet.size()
	var sole := PackedFloat32Array()
	var least := INF
	var low := PackedFloat32Array()          # how high the clip itself has the sole
	for k in n:
		low.append(ankle[k].y + minf((feet[k] * heel_at).y, (feet[k] * ball_at).y))
		feet[k] = feet[k] * foot
		ends[k] = ends[k] * toes
		sole.append(ankle[k].y + g.lowest(feet[k], ends[k]))
		least = minf(least, sole[k])
	var level := Vector3(1.0, 0.0, 1.0)
	var slides := HOLDS * ground.length() if ground != Vector3.ZERO else SLIDES
	var lies := PackedFloat32Array()         # 1 while it lies on its sole,
	var down := PackedFloat32Array()         # and while it is down at all: so, or on its toes, or rolling over the ground in a step
	lies.resize(n)
	down.resize(n)
	for k in n:
		if sole[k] > least + HANGS:
			continue
		var i := k - 1 if k > 0 or loops else 0
		var j := (k + 1) % n if loops else mini(k + 1, n - 1)
		var secs := dt * (2.0 if loops or k > 0 and k < n - 1 else 1.0)
		var heel := ((ankle[j] + feet[j] * heel_at - ankle[i] - feet[i] * heel_at) * level / secs - ground).length()
		var ball := ((ankle[j] + feet[j] * joint - ankle[i] - feet[i] * joint) * level / secs - ground).length()
		if not loops and (k == 0 or k == n - 1):
			heel = 0.0                           # (what is done once begins and ends standing, though the foot is off at once)
			ball = 0.0
		var goes := minf(heel, ball)
		var turns := rad_to_deg(maxf(feet[i].angle_to(feet[k]), feet[k].angle_to(feet[j]))) / dt
		var leans := rad_to_deg((feet[k] * Vector3.UP).angle_to(Vector3.UP))
		var pitch := _pitch(feet[k])
		if turns < TURNS and pitch > -LIES and (leans < LIES and goes < slides or leans < LEANS and goes < STILL):
			lies[k] = 1.0
		if lies[k] > 0.0 or ground != Vector3.ZERO and goes < slides or (pitch < 0.0 and ball < slides
			and rad_to_deg((ends[k] * Vector3.UP).angle_to(Vector3.UP)) < PRESSED
			and rad_to_deg(maxf(ends[i].angle_to(ends[k]), ends[k].angle_to(ends[j]))) / dt < TURNS):
			down[k] = 1.0
	_whole(lies, dt)
	_whole(down, dt)
	var bears := _smooth(down, maxf(EASE / dt / 2.0, 0.5), loops)
	lies = _smooth(lies, maxf(EASE / dt / 2.0, 0.5), loops)
	for k in n:
		# laid flat, or, under a heel that is up, no longer rolled over; and the toes on the floor
		if bears[k] < 0.01:
			continue
		var ahead := _ahead(feet[k])
		var side := Vector3.UP.cross(ahead)
		var pitch := _pitch(feet[k]) * (1.0 - lies[k])
		var was := feet[k]
		feet[k] = was.slerp(Quaternion(side, -deg_to_rad(pitch)) * Basis(side, Vector3.UP, ahead).get_rotation_quaternion(), bears[k])
		ends[k] = feet[k] * was.inverse() * ends[k]
		ends[k] = Quaternion().slerp(Quaternion(ends[k] * Vector3.UP, Vector3.UP), bears[k] * clampf(1.0 - pitch / 3.0, 0.0, 1.0)) * ends[k]
		sole[k] = ankle[k].y + g.lowest(feet[k], ends[k])
	g.sole = sole
	g.bears = bears
	var clear := PackedFloat32Array()
	clear.resize(n)
	g.clear = clear
	if not 1.0 in down:
		return
	var held := _between(sole, down, loops)
	var stood := _between(low, down, loops)
	for k in n:
		# a foot that steps is as far off the floor as the clip has it over where it stands, up to CLEAR; with its toes up, as its heel is
		var over := low[k] - stood[k]
		if _pitch(feet[k]) > 0.0:
			over = minf(over, sole[k] - held[k])
		clear[k] = clampf(over, BRUSH if ground != Vector3.ZERO else 0.0, CLEAR) * (1.0 - bears[k])
	g.held = held
	g.clear = clear


# `x` where a foot is `down`, and from the last of those keys to the next in a straight line
static func _between(x: PackedFloat32Array, down: PackedFloat32Array, loops: bool) -> PackedFloat32Array:
	var n := x.size()
	var out := x.duplicate()
	var first := down.find(1.0)
	var last := down.rfind(1.0)
	for k in n:
		if down[k] > 0.0:
			last = k
			continue
		var next := down.find(1.0, k)
		if not loops and (next < 0 or k < first):
			out[k] = x[last if next < 0 else next]
			continue
		next = first if next < 0 else next
		var way := posmod(k - last, n) / float(posmod(next - last, n) if next != last else n)
		out[k] = lerpf(x[last], x[next], way)
	return out


# of these ones and noughts a break of a key or two is none, and what is over in a tenth of a second no step
static func _whole(on: PackedFloat32Array, dt: float) -> void:
	for x: float in [0.0, 1.0]:
		var k0 := 0
		while k0 < on.size():
			var k1 := k0
			while k1 < on.size() and on[k1] == on[k0]:
				k1 += 1
			if on[k0] == x and k0 > 0 and k1 < on.size() and ((k1 - k0) * dt < EASE if x > 0.0 else k1 - k0 <= 2):
				for k in range(k0, k1):
					on[k] = 1.0 - x
			k0 = k1


# the ground's own speed under a walk in place: a foot near the floor goes back with it. And how low each foot's sole is, into `lows`
static func _ground(legs: Array[Leg], dt: float, lows: Array[PackedFloat32Array] = []) -> Vector3:
	var gx := []
	var gz := []
	for g in legs:
		var n := g.foot.size()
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
	return Vector3(_middle(gx), 0.0, _middle(gz))


static func _walk(a: Animation, sk: Skeleton3D) -> void:
	var legs := _legs(a, sk)
	if legs.is_empty():
		return
	var n := legs[0].hip.size()
	var dt := a.length / n
	var lows: Array[PackedFloat32Array] = []
	var ground := _ground(legs, dt, lows)
	if ground.length() < 0.1:
		return
	for i in 2:
		_tread(legs[i], lows[i], ground, dt)
		if legs[i].clear.is_empty():
			return                               # (a foot that never lies flat and still, or is never off the floor: no such walk)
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
	a.set_meta(MENDED, true)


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


static func _smooth(x: PackedFloat32Array, keys: float, loops := true) -> PackedFloat32Array:
	var n := x.size()
	var wide := ceili(3.0 * keys)
	var weigh := PackedFloat32Array()
	var all := 0.0
	for j in range(-wide, wide + 1):
		weigh.append(exp(-0.5 * j * j / (keys * keys)))
		all += weigh[-1]
	var with := PackedFloat32Array()         # and `wide` keys more at each end
	for k in range(-wide, n + wide):
		with.append(x[posmod(k, n) if loops else clampi(k, 0, n - 1)])
	var out := PackedFloat32Array()
	for k in n:
		var sum := 0.0
		for j in weigh.size():
			sum += weigh[j] * with[k + j]
		out.append(sum / all)
	return out


# the hips let down by `drop` and each leg solved again to its foot, written into the clip
static func _solve(a: Animation, legs: Array[Leg], drop: PackedFloat32Array) -> void:
	var lift := PackedFloat32Array()
	for by in drop:
		lift.append(-by)
	for g in legs:
		var to := PackedVector3Array()
		for k in lift.size():
			var at := (g.ankle[k] + Vector3(0.0, lift[k], 0.0)).lerp(g.set_down(k, g.foot[k], g.toes[k], g.pitch[k]), g.bears[k])
			at.y = maxf(at.y, g.clear[k] - g.lowest(g.foot[k], g.toes[k]))
			to.append(at)
		g.write(a, lift, to)
	_lift(a, a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D), lift)
	_close(a, legs, lift.size())


# the last key of a loop, the n-th, is its first again (but for the hips on a seat)
static func _close(a: Animation, legs: Array[Leg], n: int, sit := false) -> void:
	for g in legs:
		for t in g.tracks:
			a.track_set_key_value(t, n, a.track_get_key_value(t, 0))
	if sit:
		return
	var place := a.find_track(NodePath("Skeleton3D:Hips"), Animation.TYPE_POSITION_3D)
	var last: Vector3 = a.track_get_key_value(place, n)
	last.y = (a.track_get_key_value(place, 0) as Vector3).y
	a.track_set_key_value(place, n, last)
