extends RefCounted
## ONE CLIP INTO THE NEXT (KCharFigure.play): the new clip plays at full weight, the one it takes over from goes on beside
## it for TIME seconds, and each bone is led out of the one's pose into the other's.
##
## Why not the AnimationPlayer's own cross-fade, play(clip, 0.25). It adds up each clip's turn away from the bone's REST,
## scaled by the clip's weight (Godot 4.7.2, animation_mixer.cpp _blend_process: Animation::interpolate_via_rest), and a
## scaled turn is taken the shorter way round. In the step in which a clip takes a bone past half a turn from its rest
## the shorter way becomes the other one, and the bone goes over by up to a whole turn times the weight: the upper arm
## 168 degrees in the middle of a fade out of `attack` (0.93 s in), and 114 back three steps later. 31 of the 374 clips
## take a bone that far, most of them the hips. The mixer has no setting against it: `deterministic` only leaves the
## weights unscaled, the capture mode takes value tracks alone, and an AnimationTree adds up the same way.
##
## Here the pose as it stands is carried from step to step (`_shown`): a step turns each bone as the two clips turn it in that
## step, each by its share, and then takes it on towards the new clip's pose by the shorter way, a fourteenth of the way at 60
## steps a second. Nothing is worked out afresh from a turn that can be taken two ways round, so no bone goes over, whatever
## the clips do.
##
## A fade cut short by the next one goes on to its own end inside it (`_before`), so the pose stays among the clips that are
## still in the blend. (With only the clip that had been on its way in going on, from the pose as it stood, one that hardly
## showed yet gave the pose its whole movement: walk and run changed about every two steps wound a foot 111 degrees off both.)
##
## The timing is the AnimationPlayer's: the step after play() shows the old clip alone, and the way goes evenly over the time
## that is left. So a clip that ends stands a step in its last pose before the figure leaves it (clip_end_test.gd).
const TIME := 0.25                       # seconds from play() to the new clip alone, of the clips' own time, if it is given no others


## a clip's tracks by bone, read once: every figure of a body shares its clips, and every body has the same joints in the
## same order (a dressed one has the bones of its cloth after them: look up only a bone that a clip turns)
class Tracks:
	var bones := PackedInt32Array()      # the bones it turns
	var of := PackedInt32Array()         # bone -> its rotation track, or -1
	var hips := -1                       # the track that places the hips, or -1
	var last: Array[Quaternion] = []     # its last pose, once a figure is held in it: how each of `bones` is turned ...
	var last_hips := Vector3.ZERO        # ... and where the hips are


static var _tracks := {}                 # a clip's instance id -> its Tracks

var left := 1.0                          # how much of the old pose is left, 1 to 0
var long := TIME                         # so many seconds it takes in all,
var _to_go := TIME                       # and so many are left
var _sk: Skeleton3D
var _hips := -1
var _clip: Animation                     # the clip on its way out
var _time := 0.0                         # where it is
var _old: Tracks                         # its tracks
var _before: RefCounted = null           # the fade it was itself still coming in by: the old pose is that one's then
var _turned := PackedInt32Array()        # the bones the old pose turns
var _to: Animation                       # the clip on its way in
var _new: Tracks
var _only := PackedInt32Array()          # the bones it does not turn: they follow the old pose to the end of the fade
var _starts := true                      # it has had no step yet
var _shown: Array[Quaternion] = []       # bone -> its rotation in the pose as it stands, before the figure's own passes
var _was_old: Array[Quaternion] = []     # bone -> its rotation in the old pose in the step before
var _was_new: Array[Quaternion] = []     # and in the new clip's
var _hips_shown := Vector3.ZERO          # the same three for the hips' place
var _hips_old := Vector3.ZERO
var _hips_new := Vector3.ZERO


static func tracks(a: Animation, sk: Skeleton3D, hips: int) -> Tracks:
	var id := a.get_instance_id()
	if _tracks.has(id):
		return _tracks[id]
	var t := Tracks.new()
	t.of.resize(sk.get_bone_count())
	t.of.fill(-1)
	for k in a.get_track_count():
		var b := sk.find_bone(String(a.track_get_path(k).get_concatenated_subnames()))
		if b < 0:
			continue
		match a.track_get_type(k):
			Animation.TYPE_ROTATION_3D:
				t.bones.append(b)
				t.of[b] = k
			Animation.TYPE_POSITION_3D:
				if b == hips:
					t.hips = k
	_tracks[id] = t
	return t


## a clip's last pose onto the skeleton, as the player advanced there would put it, to the last bit (its mixer goes to a turn
## and to a place from the bone's rest: animation_mixer.cpp _blend_process). Worked out once per clip: the bodies that share
## one, the man and the giant, have the same rests
static func last_pose(a: Animation, sk: Skeleton3D, hips: int) -> void:
	var t := tracks(a, sk, hips)
	var bones := t.bones
	var last := t.last
	if last.is_empty():
		for b in bones:
			var r := sk.get_bone_rest(b).basis.get_rotation_quaternion()
			var q := a.rotation_track_interpolate(t.of[b], a.length)
			last.append((r * Quaternion.IDENTITY.slerp(r.inverse() * q, 1.0)).normalized())
		var o := sk.get_bone_rest(hips).origin
		t.last_hips = o + (a.position_track_interpolate(t.hips, a.length) - o) if t.hips >= 0 else o
	for k in bones.size():
		sk.set_bone_pose_rotation(bones[k], last[k])
	sk.set_bone_pose_position(hips, t.last_hips)


## out of `from`, `at` seconds in; `before`: the fade it was itself still coming in by, or null; `seconds`: it takes so long
func _init(sk: Skeleton3D, hips: int, from: Animation, at: float, before: RefCounted, seconds := TIME) -> void:
	long = seconds
	_to_go = seconds
	_sk = sk
	_hips = hips
	_clip = from
	_time = at
	_old = tracks(from, sk, hips)
	_turned = _old.bones.duplicate()
	_before = before
	if before != null:
		for b: int in before._turned:
			if _old.of[b] < 0:
				_turned.append(b)
		_shown = before._shown.duplicate()
		_hips_shown = before._hips_shown
	else:
		_shown.resize(sk.get_bone_count())
		_shown.fill(Quaternion.IDENTITY)
		for b in _old.bones:
			_shown[b] = from.rotation_track_interpolate(_old.of[b], at)
		_hips_shown = _place(from, _old, at)
	_was_old = _shown.duplicate()
	_was_new = _shown.duplicate()
	_hips_old = _hips_shown


## into `to`, wherever it begins (another one than before, where that had hardly come in). `own`: joint -> [its turn before the
## figure's passes in the last step, the one they left it in] (KCharFigure._loose)
func into(to: Animation, own := {}) -> void:
	_to = to
	_new = tracks(to, _sk, _hips)
	_starts = true
	_only.clear()
	for b in _turned:
		if _new.of[b] < 0:
			_only.append(b)
	for b in _new.bones:
		if not _turned.has(b):           # (nothing turned it yet: from where it stands, what a hold turned it by left out)
			var q := _sk.get_bone_pose_rotation(b)
			var was: Array = own.get(b, [null, null])
			_shown[b] = was[0] if was[1] != null and was[1] == q else q


## one that has hardly begun takes so long from now on, in all (it leads into another clip than before: a slower one, or a quicker)
func lasts(seconds: float) -> void:
	_to_go = seconds if _to_go >= long else _to_go * seconds / long
	long = seconds


func _place(a: Animation, t: Tracks, at: float) -> Vector3:
	return a.position_track_interpolate(t.hips, at) if t.hips >= 0 else _sk.get_bone_rest(_hips).origin


## `d` seconds on. The new clip's own pose is on the skeleton, and the led one goes there. -> false once the new clip is alone
## (`at`: the new clip has been cut short itself and is `at` seconds in: its pose is read from it, and the led one is for the
## next fade)
func step(d: float, at := -1.0) -> bool:
	var to_go := _to_go - d
	if to_go < 1e-5:                         # (fifteen steps of a sixtieth of a second leave 4e-17)
		to_go = 0.0
	var rest := 1.0 if _to_go >= long and to_go > 0.0 else to_go / _to_go      # of what was left of the old pose
	_to_go = to_go
	var part := 1.0 if _starts else left     # of the old pose's own movement (the new clip has none yet in its first step)
	_starts = false
	left *= rest
	_time = minf(_time + d, _clip.length) if _clip.loop_mode == Animation.LOOP_NONE else fposmod(_time + d, _clip.length)
	if _before != null and not _before.step(d, _time):
		_before = null
	var sk := _sk
	var clip := _clip
	var of := _old.of
	var led := _before != null
	var pose: Array[Quaternion] = _before._shown if led else _was_old
	var shown := _shown
	var was_old := _was_old
	var was_new := _was_new
	var drawn := at < 0.0
	for b in _only:
		var p := clip.rotation_track_interpolate(of[b], _time) if not led and of[b] >= 0 else pose[b]
		shown[b] = (shown[b] * was_old[b].inverse() * p).normalized()
		was_old[b] = p
		if drawn:
			sk.set_bone_pose_rotation(b, shown[b])
	if left <= 0.0:
		return false
	for b in _new.bones:
		var q := sk.get_bone_pose_rotation(b) if drawn else _to.rotation_track_interpolate(_new.of[b], at)
		var p := clip.rotation_track_interpolate(of[b], _time) if not led and of[b] >= 0 else pose[b]
		var s := shown[b]
		s = q.slerp((s * was_new[b].inverse() * q).slerp(s * was_old[b].inverse() * p, part), rest).normalized()
		was_old[b] = p
		was_new[b] = q
		shown[b] = s
		if drawn:
			sk.set_bone_pose_rotation(b, s)
	var hp: Vector3 = _before._hips_shown if led else _place(clip, _old, _time)
	var hq := sk.get_bone_pose_position(_hips) if drawn else _place(_to, _new, at)
	_hips_shown = hq.lerp((_hips_shown + hq - _hips_new).lerp(_hips_shown + hp - _hips_old, part), rest)
	_hips_old = hp
	_hips_new = hq
	if drawn:
		sk.set_bone_pose_position(_hips, _hips_shown)
	return true
