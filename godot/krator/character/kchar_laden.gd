extends RefCounted
## The walk of somebody with a load, made once as the clips are loaded (KCharFigure.clip_library), for everybody on that body.
##
## The captured carrying walk (walk_carry) is a shuffle: six small steps in six and a half seconds, a third of a metre a second. At the
## pace a porter goes at it would have to run four times as fast. So there is a second one for a walker's pace, walk_laden: the hips and
## the legs of `walk` under the back, the head and the arms of walk_carry. Which of the two a carrier takes goes by the speed
## (KCharStride.gait); who asks for walk_carry need not know.
##
## The load stays where the captured clip holds it: the lowest joint of the spine keeps its turn in the figure's own space whatever the
## hips under it do, and every joint above it its own turn. The two clips go step for step: at any share of their length the same foot is
## ahead and the load at the same place in its swing, so a carrier goes from the one into the other in the middle of a stride.
const KCharTread := preload("res://krator/character/kchar_tread.gd")

# the clip made -> whose legs it has, whose load, and how many strides that one is long
const MADE := {"walk_laden": {"legs": "walk", "load": "walk_carry", "strides": 3}}
# and the clip of a load -> the walk with it
const WALK_WITH := {"walk_carry": "walk_laden"}
const LEGS := ["Hips", "LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]
# how much of the captured swing of the trunk and the arms is left. A porter's strides come 1.7 times as fast as the shuffle's: swung a
# third as far, the load pulls at him no harder
const SWING := 0.35


## the walks with a load added to a body's clips, once those they are made of are in it
static func add(lib: AnimationLibrary, sk: Skeleton3D) -> void:
	for nm: String in MADE:
		var of: Dictionary = MADE[nm]
		if lib.has_animation(nm) or not lib.has_animation(of["legs"]) or not lib.has_animation(of["load"]):
			continue
		var a := _made(lib.get_animation(of["legs"]), lib.get_animation(of["load"]), of["strides"], sk)
		if a != null:
			lib.add_animation(nm, a)


## how many strides a clip is long, left foot to left foot
static func strides(clip: String) -> int:
	return MADE[clip]["strides"] if MADE.has(clip) else (MADE[WALK_WITH[clip]]["strides"] if WALK_WITH.has(clip) else 1)


## what is on record for a clip (clips.json's, posture.json's), by clip: the made ones have what the clip of their load has
static func records(by_clip: Dictionary) -> void:
	for nm: String in MADE:
		var of: Variant = by_clip.get(MADE[nm]["load"])
		if of is Dictionary and not by_clip.has(nm):
			var rec := (of as Dictionary).duplicate()
			if rec.has("key"):
				rec["key"] = nm
			by_clip[nm] = rec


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
	if legs.has_meta(KCharTread.MENDED):
		out.set_meta(KCharTread.MENDED, true)
	return out


# the key of the walk at which the captured clip begins, so that the same foot is ahead in both all through; -1 if they cannot be told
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
