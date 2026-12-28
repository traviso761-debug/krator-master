extends RefCounted
## How somebody holds himself, whatever his clip has him do (posture in 50-figure.js; the angles are the owner's, set by eye: data/posture.json). He is
## tipped about his hip joints and his pelvis tilted, each joint of his back, his neck and his head is pitched, and moved a little forward or back, and
## his shoulders are dropped and drawn back. His thighs and his upper arms keep the way that the clip points them; or who stands and goes on his feet
## has those stay where they are, and his legs reach for them.
##
## The clips alone have a man arch his back, push out his chest and poke his head forward. Only who was stepped in full had that put right, for it cost
## half as much as one of a crowd costs altogether: all the others stood crooked, and straightened up in one frame as somebody came near. So what is the
## same from frame to frame is worked out once here, for as long as a clip plays (settle), and the rest in one go up the spine (hold): cheap enough
## for everybody at every distance (KCharFigure._posture), and for the skeletons that far people share (KratorSimCrowd._far_poses_step).
##
## tests/character/upright_test.gd holds a crowd to it.
const KCharLaden := preload("res://krator/character/kchar_laden.gd")
const KCharStand := preload("res://krator/character/kchar_stand.gd")
const KCharTread := preload("res://krator/character/kchar_tread.gd")

## what an entry of posture.json may have: degrees, negative forward; and from fSpine on centimetres, positive forward (uHead: up). And own (records): the share
## of what the joints of his spine are pitched by that goes about their own side axes, whatever the frame (settle)
const KEYS := ["Spine", "Spine1", "Spine2", "Neck", "Head", "drop", "back", "pelvis", "lean", "nTurn", "nSide", "fSpine", "fSpine1", "fSpine2", "fNeck", "fHead", "uHead", "own"]
enum {SPINE, SPINE1, SPINE2, NECK, HEAD, DROP, BACK, PELVIS, LEAN, N_TURN, N_SIDE, F_SPINE, F_SPINE1, F_SPINE2, F_NECK, F_HEAD, U_HEAD, OWN}
## the joints that a clip has to have a track of, for each is turned from where the clip has it
const TURNS := ["Hips", "LeftUpLeg", "RightUpLeg", "Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "RightShoulder", "LeftArm", "RightArm"]
const MOVES := ["Spine", "Spine1", "Spine2", "Neck", "Head", "LeftShoulder", "RightShoulder", "Left2Shoulder", "Right2Shoulder"]
const LEGS := ["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "LeftFoot", "RightFoot"]
# whose heads are up as in the walk, though clips.json does not have them made of it (`derive`); and who is made of it and holds his head for himself
const AS_IN := {"ual_carry": "walk", "ual_drive": "walk"}
const OWN_HEAD := ["monk_kora_walk_wheel"]
# a head with a basket on it is level: its clip has neck and head as they were modelled, and a man's angles would tip that up, a woman's down
const LEVEL := {"walk_head_basket": {"mpfb_male": {"Neck": -15.0, "Head": -11.0}, "mpfb_female": {"Neck": 6.0, "Head": 5.0}}}
# and who is side on to where he goes, and stands so with his hips turned to his trunk (KCharStand.SIDE_ON)
const SIDE_ON := ["bow_walk", "walk_shoot", "walk_shoot_high"]
# who lies on his side: tipped about the figure's side axis, as who stands is, a man had his chest and his head go down into his bed
const ON_HIS_SIDE := ["sleep_toss"]

var _sk: Skeleton3D
var _known := true                       # it has all those joints
var _hips := -1
var _left_thigh := -1
var _right_thigh := -1
var _spine := -1
var _spine1 := -1
var _spine2 := -1
var _neck := -1
var _head := -1
var _left := -1                          # the shoulders,
var _right := -1
var _left_arm := -1
var _right_arm := -1
var _rests: Array[Quaternion] = []       # the hips' turn at rest and each joint's from there up to the head's, in the skeleton's frame
# what does not change while a clip plays
var _tips := false
var _lean := Quaternion()                # all of him over the legs,
var _tip := Quaternion()                 # and his pelvis, which tilts further
var _on: Array[Quaternion] = []          # each joint from the lowest of the spine to the head: turned so in the frame of the one under it,
var _in: Array[Quaternion] = []          # and so in its own
var _as_figure := false                  # (_on is in the figure's frame)
var _left_by := Quaternion()
var _right_by := Quaternion()
var _shifts := false
var _fwd := PackedFloat32Array()         # metres forward: the three of the spine, the neck and the head
var _up := 0.0                           # and up, the head
# the joints that are moved: MOVES, and then what hangs from his back
var _joint := PackedInt32Array()
var _place := PackedVector3Array()       # where each belongs,
var _put := PackedVector3Array()         # and where it was last put (INF: it is where it belongs),
var _moved := false                      # some of them
var _under := PackedInt32Array()         # past MOVES: which of the spine's joints and the neck it hangs from
var _bones := 0
# his legs, left and right, for who keeps his feet where they were (hold, stand)
var _thigh := PackedInt32Array()
var _shin := PackedInt32Array()
var _foot := PackedInt32Array()
var _ahead := PackedVector3Array()       # which way a knee goes, on the thigh
var _on_feet := false                    # that is to be done:
var _tipped := Quaternion()              # his hips, held,
var _hips_at := Vector3.ZERO             # and where they are
var _hip := PackedVector3Array()         # each hip joint, likewise,
var _knee := PackedVector3Array()        # and from it, as the clip has the leg, the knee,
var _ankle := PackedVector3Array()       # the ankle,
var _stays := PackedVector3Array()       # and where that stays
var _was_thigh: Array[Quaternion] = []   # and how each part of the leg is turned there, in the skeleton's frame
var _was_shin: Array[Quaternion] = []
var _was_foot: Array[Quaternion] = []


func _init(sk: Skeleton3D) -> void:
	_sk = sk
	_hips = sk.find_bone("Hips")
	_left_thigh = sk.find_bone("LeftUpLeg")
	_right_thigh = sk.find_bone("RightUpLeg")
	_spine = sk.find_bone("Spine")
	_spine1 = sk.find_bone("Spine1")
	_spine2 = sk.find_bone("Spine2")
	_neck = sk.find_bone("Neck")
	_head = sk.find_bone("Head")
	_left = sk.find_bone("LeftShoulder")
	_right = sk.find_bone("RightShoulder")
	_left_arm = sk.find_bone("LeftArm")
	_right_arm = sk.find_bone("RightArm")
	for nm: String in TURNS + MOVES + LEGS:
		_known = _known and sk.find_bone(nm) >= 0
	if not _known:
		return
	for b: int in [_hips, _spine, _spine1, _spine2, _neck, _head]:
		_rests.append(sk.get_bone_global_rest(b).basis.get_rotation_quaternion())
	for nm: String in MOVES:
		_moves(sk.find_bone(nm), -1)
	for i in 2:
		_thigh.append(sk.find_bone(LEGS[i]))
		_shin.append(sk.find_bone(LEGS[2 + i]))
		_foot.append(sk.find_bone(LEGS[4 + i]))
		_ahead.append(sk.get_bone_global_rest(_thigh[i]).basis.get_rotation_quaternion().inverse() * Vector3(0.0, 0.0, 1.0))
		_was_thigh.append(Quaternion())
		_was_shin.append(Quaternion())
		_was_foot.append(Quaternion())
	for all: PackedVector3Array in [_hip, _knee, _ankle, _stays]:
		all.resize(2)
	settle(angles({}), "joint")


func _moves(b: int, under: int) -> void:
	_joint.append(b)
	_place.append(Vector3.ZERO)
	_put.append(Vector3.INF)
	_under.append(under)


## an entry's angles by KEYS, and `more`'s with them
static func angles(entry: Dictionary, more: Dictionary = {}) -> PackedFloat32Array:
	var all := PackedFloat32Array()
	all.resize(KEYS.size())
	for i in KEYS.size():
		all[i] = float(entry.get(KEYS[i], 0.0)) + float(more.get(KEYS[i], 0.0))
	return all


## how he is to hold himself from now on: `by` by KEYS; `frame` as posture.json has it: a joint of the spine is pitched about the side axis of the one under
## it ("joint"), its own ("self"), or the figure's ("figure")
func settle(by: PackedFloat32Array, frame: String) -> void:
	if not _known:
		return
	_as_figure = frame == "figure"
	_lean = Quaternion(Vector3.RIGHT, -deg_to_rad(by[LEAN]))
	_tip = Quaternion(Vector3.RIGHT, -deg_to_rad(by[LEAN] + by[PELVIS]))
	_tips = by[LEAN] != 0.0 or by[PELVIS] != 0.0
	_on.clear()
	_in.clear()
	for i in 5:
		var own := 0.0 if _as_figure or i >= NECK else 1.0 if frame == "self" else by[OWN]
		var q := Quaternion(Vector3.RIGHT, -deg_to_rad(by[i] * (1.0 - own)))
		if i == NECK:
			q = Quaternion(Vector3.BACK, -deg_to_rad(by[N_SIDE])) * Quaternion(Vector3.UP, deg_to_rad(by[N_TURN])) * q
		_on.append(q if _as_figure else _seen_from(_rests[i], q))
		_in.append(_seen_from(_rests[i + 1], Quaternion(Vector3.RIGHT, -deg_to_rad(by[i] * own))))
	var drop := deg_to_rad(by[DROP])
	var back := deg_to_rad(by[BACK])
	_left_by = Quaternion(Vector3.UP, back) * Quaternion(Vector3.BACK, -drop)
	_right_by = Quaternion(Vector3.UP, -back) * Quaternion(Vector3.BACK, drop)
	_fwd = PackedFloat32Array([by[F_SPINE] / 100.0, by[F_SPINE1] / 100.0, by[F_SPINE2] / 100.0, by[F_NECK] / 100.0, by[F_HEAD] / 100.0])
	_up = by[U_HEAD] / 100.0
	_shifts = _up != 0.0 or _fwd != PackedFloat32Array([0.0, 0.0, 0.0, 0.0, 0.0])
	if not _shifts:
		let_go()


static func _seen_from(rest: Quaternion, q: Quaternion) -> Quaternion:
	return (rest.inverse() * q * rest).normalized()


## holds him so in the pose that his clip has just put him in. `on_his_feet`: and they are to stay where they are. He is tipped about the figure's own
## side axis, so where a clip has his hips turned to one side one hip joint goes up by as much as 3 cm and the other down. How far his hips would have
## to come down then for his legs to reach (metres); they do not come back to his feet before stand() has it
func hold(on_his_feet := false) -> float:
	_on_feet = on_his_feet and _known and _tips
	if not _known:
		return 0.0
	var down := 0.0
	var sk := _sk
	var h := sk.get_bone_pose_rotation(_hips)
	var s := sk.get_bone_pose_rotation(_spine)
	var s1 := sk.get_bone_pose_rotation(_spine1)
	var s2 := sk.get_bone_pose_rotation(_spine2)
	var was := h * s * s1 * s2                                    # his chest as the clip has it
	if _tips:
		# about the middle between the hip joints, the thighs left as they were; and the pelvis further, the lowest joint of the spine left as it was
		var mid := h * ((sk.get_bone_pose_position(_left_thigh) + sk.get_bone_pose_position(_right_thigh)) * 0.5)
		var at := sk.get_bone_pose_position(_hips)
		var to := at + mid - _lean * mid
		sk.set_bone_pose_position(_hips, to)
		var tipped := _tip * h
		if _on_feet:
			down = _legs(h, at, tipped, to)
		var undone := tipped.inverse()
		s = undone * _lean * h * s
		undone *= h
		sk.set_bone_pose_rotation(_hips, tipped.normalized())
		if not _on_feet:
			sk.set_bone_pose_rotation(_left_thigh, (undone * sk.get_bone_pose_rotation(_left_thigh)).normalized())
			sk.set_bone_pose_rotation(_right_thigh, (undone * sk.get_bone_pose_rotation(_right_thigh)).normalized())
		h = tipped
	# up the spine: each joint, how it is turned in the skeleton's frame then, and the way back from there
	var hi := h.inverse()
	s = (hi * _on[SPINE] * h if _as_figure else _on[SPINE]) * s * _in[SPINE]
	var g := h * s
	var gi := g.inverse()
	s1 = (gi * _on[SPINE1] * g if _as_figure else _on[SPINE1]) * s1 * _in[SPINE1]
	var g1 := g * s1
	var g1i := g1.inverse()
	s2 = (g1i * _on[SPINE2] * g1 if _as_figure else _on[SPINE2]) * s2 * _in[SPINE2]
	var g2 := g1 * s2
	var g2i := g2.inverse()
	var n := (g2i * _on[NECK] * g2 if _as_figure else _on[NECK]) * sk.get_bone_pose_rotation(_neck)
	var gn := g2 * n
	var gni := gn.inverse()
	sk.set_bone_pose_rotation(_spine, s.normalized())
	sk.set_bone_pose_rotation(_spine1, s1.normalized())
	sk.set_bone_pose_rotation(_spine2, s2.normalized())
	sk.set_bone_pose_rotation(_neck, n.normalized())
	sk.set_bone_pose_rotation(_head, ((gni * _on[HEAD] * gn if _as_figure else _on[HEAD]) * sk.get_bone_pose_rotation(_head)).normalized())
	# the shoulders in the figure's frame, and the arms on them left as they were
	var arms := g2i * was
	var c := sk.get_bone_pose_rotation(_left)
	var to := (g2i * _left_by * g2 * c).normalized()
	sk.set_bone_pose_rotation(_left, to)
	sk.set_bone_pose_rotation(_left_arm, (to.inverse() * arms * c * sk.get_bone_pose_rotation(_left_arm)).normalized())
	c = sk.get_bone_pose_rotation(_right)
	to = (g2i * _right_by * g2 * c).normalized()
	sk.set_bone_pose_rotation(_right, to)
	sk.set_bone_pose_rotation(_right_arm, (to.inverse() * arms * c * sk.get_bone_pose_rotation(_right_arm)).normalized())
	if not _shifts:
		return down
	# each moved alone: the ones over it stay where they are, but for the head's own way
	_move(0, hi * Vector3(0.0, 0.0, _fwd[SPINE]))
	_move(1, gi * Vector3(0.0, 0.0, _fwd[SPINE1] - _fwd[SPINE]))
	_move(2, g1i * Vector3(0.0, 0.0, _fwd[SPINE2] - _fwd[SPINE1]))
	_move(3, g2i * Vector3(0.0, 0.0, _fwd[NECK] - _fwd[SPINE2]))
	_move(4, gni * Vector3(0.0, _up, _fwd[HEAD] - _fwd[NECK]))
	var stay := g2i * Vector3(0.0, 0.0, -_fwd[SPINE2])
	_move(5, stay)
	_move(6, stay)
	_move(7, stay)
	_move(8, stay)
	return down


# his legs as the clip has them, his hips turned `h` there and at `at`, now that those are `tipped` and at `to`; how far they are to come down for a foot
# that stands to be reached by a leg no straighter than the clip has it
func _legs(h: Quaternion, at: Vector3, tipped: Quaternion, to: Vector3) -> float:
	var sk := _sk
	var down := 0.0
	_tipped = tipped
	_hips_at = to
	for i in 2:
		var place := sk.get_bone_pose_position(_thigh[i])
		var thigh := h * sk.get_bone_pose_rotation(_thigh[i])
		var shin := thigh * sk.get_bone_pose_rotation(_shin[i])
		var knee := thigh * sk.get_bone_pose_position(_shin[i])
		var calf := shin * sk.get_bone_pose_position(_foot[i])
		var ankle := knee + calf
		var stays := at + h * place + ankle
		var hip := to + tipped * place
		_was_thigh[i] = thigh
		_was_shin[i] = shin
		_was_foot[i] = shin * sk.get_bone_pose_rotation(_foot[i])
		_knee[i] = knee
		_ankle[i] = ankle
		_stays[i] = stays
		_hip[i] = hip
		var long := maxf(ankle.length(), (knee.length() + calf.length()) * KCharTread.BENT)
		var over := hip - stays
		var level := over.x * over.x + over.z * over.z
		if level + over.y * over.y > long * long and level < long * long:
			var high := stays.y + sk.position.y / sk.scale.y
			down = maxf(down, (over.y - sqrt(long * long - level)) * (1.0 - smoothstep(0.12, 0.2, high)))
	return down


## after hold(true): his hips come down by `let`, and his legs back to his feet, each knee going the way it did; a leg near straight hardly says, and has it
## from its thigh (KCharFigure._feet_back does it for any feet, and slower)
func stand(let: float) -> void:
	if not _on_feet:
		return
	var sk := _sk
	if let > 1e-5:
		sk.set_bone_pose_position(_hips, _hips_at - Vector3(0.0, let, 0.0))
	var undone := _tipped.inverse()
	for i in 2:
		var knee := _knee[i]
		var ankle := _ankle[i]
		var goes := _stays[i] - _hip[i]
		goes.y += let
		var thigh := _was_thigh[i]
		var out := knee.slide(ankle.normalized())
		var own := smoothstep(0.25 * KCharTread.BOWED, KCharTread.BOWED, out.length())
		if own == 1.0 and goes.distance_squared_to(ankle) < 1e-7:
			sk.set_bone_pose_rotation(_thigh[i], (undone * thigh).normalized())
			continue
		var turns := KCharTread.bend(Vector3.ZERO, knee, ankle, goes, (thigh * _ahead[i]).lerp(out.normalized(), own))
		thigh = turns[0] * thigh
		var shin: Quaternion = turns[1] * turns[0] * _was_shin[i]
		sk.set_bone_pose_rotation(_thigh[i], (undone * thigh).normalized())
		sk.set_bone_pose_rotation(_shin[i], (thigh.inverse() * shin).normalized())
		sk.set_bone_pose_rotation(_foot[i], (shin.inverse() * _was_foot[i]).normalized())


# a joint, a place in _joint, put so far from where it belongs: where it is now, unless that is where it was put
func _move(i: int, by: Vector3) -> void:
	var b := _joint[i]
	var at := _sk.get_bone_pose_position(b)
	if at != _put[i]:
		_place[i] = at
	at = _place[i] + by
	_put[i] = at
	_moved = true
	_sk.set_bone_pose_position(b, at)


## after hold(), and what hangs from his back or his neck (a chain of cloth) stays where it is as well, when the joint that it is on is moved. Only for
## who is stepped in full; in a crowd each chain is hung where it goes by itself, and not in every frame (KCharFigure._chains_hang)
func hold_what_hangs() -> void:
	if not _known or not _shifts:
		return
	var spine := [_spine, _spine1, _spine2, _neck]
	if _bones != _sk.get_bone_count():
		_bones = _sk.get_bone_count()
		for i in 4:
			for b: int in _sk.get_bone_children(spine[i]):
				if not _joint.has(b):
					_moves(b, i)
	var g := _sk.get_bone_pose_rotation(_hips)
	for i in 4:
		g = g * _sk.get_bone_pose_rotation(spine[i])
		for k in range(MOVES.size(), _joint.size()):
			if _under[k] == i:
				_move(k, g.inverse() * Vector3(0.0, 0.0, -_fwd[i]))


## the joints back where they belong (nothing holds him: he is as he was modelled)
func let_go() -> void:
	if not _moved:
		return
	_moved = false
	for i in _joint.size():
		if _sk.get_bone_pose_position(_joint[i]) == _put[i]:
			_sk.set_bone_pose_position(_joint[i], _place[i])
		_put[i] = Vector3.INF


## the joints that stand somewhere else than they belong: [joint, where it belongs, where it stands] of each
func shifts() -> Array:
	var all := []
	for i in _joint.size():
		if _put[i] != Vector3.INF:
			all.append([_joint[i], _place[i], _put[i]])
	return all


## where they belong and where they stand, for something else to hold the skeleton for a while; place() has them so again
func placed() -> Array:
	return [_place.duplicate(), _put.duplicate()]


func place(was: Array) -> void:
	for i in _joint.size():
		var known: bool = i < (was[0] as PackedVector3Array).size()
		_place[i] = was[0][i] if known else Vector3.ZERO
		_put[i] = was[1][i] if known else Vector3.INF
		_moved = _moved or _put[i] != Vector3.INF


# ---- posture.json

## what <dir>/posture.json has for a body, or for the man's if it has nothing, under the names that KCharFigure has for it. `data`: clips.json's clips by key
static func of_body(dir: String, body: String, data: Dictionary) -> Dictionary:
	var all := {"posture": {}, "posture_frame": "figure", "posture_clip_frames": {}, "posture_clips": {}}
	if not FileAccess.file_exists(dir + "/posture.json"):
		return all
	var doc: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(dir + "/posture.json"))
	var bodies: Dictionary = doc["bodies"]
	var of := body if bodies.has(body) else "mpfb_male"
	all["posture"] = bodies.get(of, {})
	all["posture_frame"] = str(doc.get("frame", "figure"))
	all["posture_clip_frames"] = doc.get("clipFrames", {})
	var by_clip: Dictionary = all["posture_clips"]
	var clips: Dictionary = doc.get("clips", {})
	for clip: String in clips:
		if (clips[clip] as Dictionary).has(of):
			by_clip[clip] = clips[clip][of]
	records(by_clip, data, of, all["posture"])
	return all


## what `clip` changes of it for a body: what `by_clip` has for it, or if that is nothing what it has for the clip that he holds himself as in. (The walk
## has a chin that is up by more than any other clip's, and an entry for it. Clips made of the walk had the chin and not the entry: whoever pulled a cart
## or led a camel looked at the sky)
static func of_clip(clip: String, by_clip: Dictionary, data: Dictionary, body: String) -> Dictionary:
	if by_clip.has(clip):
		return by_clip[clip]
	if LEVEL.has(clip):
		return (LEVEL[clip] as Dictionary).get(body, {})
	return by_clip.get(as_in(clip, data), {})


## and all that change anything put into `by_clip`; `holds`: what the body has for every clip
static func records(by_clip: Dictionary, data: Dictionary, body: String, holds: Dictionary) -> void:
	for clip: String in data:
		var has := of_clip(clip, by_clip, data, body)
		if not has.is_empty():
			by_clip[clip] = has
	for clip: String in KCharStand.UPRIGHT:             # (these stand with the back and the head of another clip than their walk)
		if not by_clip.has(KCharStand.NAME + clip):
			by_clip[KCharStand.NAME + clip] = by_clip.get(KCharStand.LEGS, {})
	KCharLaden.records(by_clip)
	KCharStand.records(by_clip, data)
	# who stands at a work that is a walk has the hips of one clip under the trunk of another, and those are not turned the same way. Pitched one about
	# the other's side axis his back goes over to one side (a man's by ten degrees, and his head with it)
	for clip: String in data:
		var form := KCharStand.NAME + clip
		if data.has(form) and not clip in SIDE_ON:
			by_clip[form] = (by_clip.get(form, {}) as Dictionary).merged({"own": 1.0})
	for made: String in KCharLaden.MADE:                # (and who goes with a load in his arms has the back and the head of one who stands with it)
		var stands: String = KCharLaden.MADE[made].get("stands", "")
		if by_clip.has(stands):
			by_clip[made] = by_clip[stands]
			by_clip[KCharStand.NAME + made] = by_clip[stands]
	for clip: String in KCharLaden.LOW:                 # (and whoever bends his knees for it those that he stands with)
		by_clip[KCharLaden.LOW[clip]] = (by_clip.get(KCharStand.NAME + clip, {}) as Dictionary).merged({"own": 1.0})
	for clip: String in ON_HIS_SIDE:
		if data.has(clip) and not by_clip.has(clip):
			by_clip[clip] = {"lean": -float(holds.get("lean", 0.0)), "pelvis": -float(holds.get("pelvis", 0.0)), "own": 1.0}


## the walk or the run whose head and neck somebody has in `clip`, if that is made of one; or ""
static func as_in(clip: String, data: Dictionary) -> String:
	if clip in OWN_HEAD:
		return ""
	if AS_IN.has(clip):
		return AS_IN[clip]
	var made: Variant = (data.get(clip, {}) as Dictionary).get("derive")
	var of := str((made as Dictionary).get("from", "")) if made is Dictionary else ""
	return of if of in ["walk", "run"] else ""


## every clip of a body with a track of each joint that is turned from where the clip has it. The exporter leaves out a joint that a clip never moves from
## its rest: nothing set that back, and it was turned on from where it was left, frame after frame (the head of whoever had a basket on it went round)
static func add_tracks(lib: AnimationLibrary, sk: Skeleton3D) -> void:
	for clip: String in lib.get_animation_list():
		var a := lib.get_animation(clip)
		for nm: String in TURNS:
			var path := NodePath("Skeleton3D:" + nm)
			var b := sk.find_bone(nm)
			if b >= 0 and a.find_track(path, Animation.TYPE_ROTATION_3D) < 0:
				var t := a.add_track(Animation.TYPE_ROTATION_3D)
				a.track_set_path(t, path)
				a.rotation_track_insert_key(t, 0.0, sk.get_bone_rest(b).basis.get_rotation_quaternion())
