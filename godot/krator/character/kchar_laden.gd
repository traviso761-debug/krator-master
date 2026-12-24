extends RefCounted
## The walk of somebody with a load, made once as the clips are loaded (KCharFigure.clip_library), for everybody on that body.
##
## The captured carrying walk (walk_carry) is a shuffle: six small steps in six and a half seconds, a third of a metre a second. At the
## pace a porter goes at it would have to run four times as fast. So there is a second one for a walker's pace, walk_laden: the hips and
## the legs of `walk` under the back, the head and the arms of walk_carry, its steps shorter and lower: the load hangs where the knees
## would come up. Which of the two a carrier takes goes by the speed (KCharStride.gait); who asks for walk_carry need not know.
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
# the steps are so much of the walk's steps long, the foot rolls so much of its roll from heel to toe, and it swings no higher than so many
# metres (near the floor it clears as much as in the walk)
const LONG := 0.75
const ROLL := 0.5
const HIGH := 0.15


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
