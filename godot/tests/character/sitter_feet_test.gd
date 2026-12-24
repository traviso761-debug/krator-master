extends "res://tests/character/walker_feet_test.gd"
# Someone sat on a chair, however short or tall (KCharFigure._hips_clip, _feet_sat). A seat has a height of its own: the worlds put it 48 cm
# over the figure's origin, whoever sits down on it. So the underside of the body, its own skin as posed, is to be where the neutral body has
# it in the same clip, and the soles where that one has them, which is on the floor. So too while one sits down or gets up, starting and
# ending at one's own height, in the quarter second in which one clip gives way to the next, and in the frame in which one is over.
#   python tools/harness.py lock --lane auto --stall 60 --desc feet -- godot --headless --path godot --script res://tests/character/sitter_feet_test.gd
# Needs a body's pieces (data/characters/pieces/mpfb_male, mpfb_female); a body that is not there is skipped, and none at all fails. A body's name
# after "--" (male, female) has that one alone.
const FRAME := 1.0 / 60.0
const HEIGHTS := [-1.0, -0.4, 0.5, 1.0]
# every clip that sits on a chair, a stool or a bench (gourd_pyrography, dozing, ual_drive and sit_floor say nothing of theirs in clips.json;
# the last one, whatever its name, sits as high as they do, one leg over the other)
const CHAIRS := ["sit", "sit_f", "sit_drink", "sit_answer", "write", "read", "ual_sit", "ual_sit_talk", "clap_sit", "weave", "milk", "row", "paddle",
	"gourd_pyrography", "dozing", "ual_drive", "sit_floor"]
const MOMENTS := [0.1, 0.35, 0.6, 0.85]    # of a clip
const DOWN_UP := {"sit_down": true, "ual_sit_down": true, "stand_up": false, "ual_sit_up": false}      # whether it is down
# clip after clip: down from a stand and up again, down by the clip for it, from one seat to another, and back up before down is over;
# and clips that play once, to their end ("") and on to what was playing before
const CHANGES := [["idle_4", "sit"], ["sit", "idle_4"], ["idle_4", "ual_sit_down"], ["ual_sit", "sit_drink"], ["sit_drink", "ual_sit"], ["ual_sit", "walk"],
	["idle_4", "ual_sit", "idle_4"], ["sit", "sit_down", ""], ["idle_4", "stand_up", ""], ["idle_4", "ual_sit_up", ""], ["idle_4", "attack", ""]]
const SEAT := 2.0                          # cm: so far the body's underside may be from the neutral body's,
const SOLE := 0.7                          # and so far a sole
const DEEP_IN := 1.0                       # and no sole is deeper in the floor than this
const CROSSED := 8.0                       # cm: a foot so high over the floor is crossed over the other leg, and as much higher as the legs are longer
const STANDS_BY := 2.5                     # cm: on their feet the hips are this near to how high the figure's own legs hold them
const LURCH := 1.4                         # from frame to frame the hips do no more of their way than this many times the neutral body's, or
const TWITCH := 0.8                        # cm more
const POP := 8.0                           # cm: as a clip that plays once is over, a hand or the head goes no further than this in a frame
const SAT_ON := ["Hips", "LeftUpLeg", "RightUpLeg"]
const BEARS := [-0.15, 0.05]               # metres ahead of the hips' joints: there it bears on the seat. Short thighs slope down from it, long ones up


# the skin the body sits on, its shape as the sliders have it: per mesh [bones it hangs on, their binds, [point, [[bone's place there, weight] ..]] ..]
func _underside(fig: KCharFigure) -> Array:
	var sk := fig.skeleton
	var out := []
	for mi: MeshInstance3D in sk.find_children("*", "MeshInstance3D", true, false):
		if mi.mesh == null or mi.skin == null or not mi.has_meta("part") or mi.get_meta("part")["role"] != "base":
			continue
		var bones := PackedInt32Array()
		var binds := []
		for k in mi.skin.get_bind_count():
			bones.append(mi.skin.get_bind_bone(k) if mi.skin.get_bind_bone(k) >= 0 else sk.find_bone(mi.skin.get_bind_name(k)))
			binds.append(mi.skin.get_bind_pose(k))
		var whole: bool = (mi.mesh as ArrayMesh).blend_shape_mode == Mesh.BLEND_SHAPE_MODE_NORMALIZED
		var points := []
		for s in mi.mesh.get_surface_count():
			var a := mi.mesh.surface_get_arrays(s)
			var V: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
			var B: PackedInt32Array = a[Mesh.ARRAY_BONES]
			var W: PackedFloat32Array = a[Mesh.ARRAY_WEIGHTS]
			var per := B.size() / maxi(V.size(), 1)
			var shapes := []
			var made := mi.mesh.surface_get_blend_shape_arrays(s) if mi.mesh.get_blend_shape_count() > 0 else []
			for k in made.size():
				if absf(mi.get_blend_shape_value(k)) > 1e-5:
					shapes.append([mi.get_blend_shape_value(k), made[k][Mesh.ARRAY_VERTEX]])
			for i in V.size():
				var on := []
				var near := 0.0
				for q in range(i * per, i * per + per):
					if W[q] > 0.0:
						on.append([B[q], W[q]])
						near += W[q] if String(sk.get_bone_name(bones[B[q]])) in SAT_ON else 0.0
				if near < 0.5:
					continue
				var p := V[i]
				for sh: Array in shapes:
					var to: Vector3 = (sh[1] as PackedVector3Array)[i]
					p += (to - V[i] if whole else to) * float(sh[0])
				points.append([p, on])
		out.append([bones, binds, points])
	return out


# and how high the lowest of it is over the floor where it bears on the seat (cm)
func _sits_at(fig: KCharFigure, skin: Array) -> float:
	var sk := fig.skeleton
	var hip := ((sk.global_transform * sk.get_bone_global_pose(sk.find_bone("LeftUpLeg"))).origin + (sk.global_transform * sk.get_bone_global_pose(sk.find_bone("RightUpLeg"))).origin) * 0.5
	var least := INF
	for m: Array in skin:
		var at := []
		for k in (m[0] as PackedInt32Array).size():
			at.append(sk.global_transform * sk.get_bone_global_pose(m[0][k]) * (m[1][k] as Transform3D))
		for v: Array in m[2]:
			var p := Vector3.ZERO
			var all := 0.0
			for w: Array in v[1]:
				p += (at[w[0]] as Transform3D) * (v[0] as Vector3) * float(w[1])
				all += float(w[1])
			p /= all
			if p.z - hip.z > BEARS[0] and p.z - hip.z < BEARS[1]:
				least = minf(least, p.y)
	return least * 100.0


# under each foot the lowest of its sole, over the floor (cm)
func _lows(fig: KCharFigure, soles: Array) -> Array:
	var sk := fig.skeleton
	return soles.map(func(of: Array) -> float: return of.reduce(func(low: float, p: Array) -> float:
		return minf(low, (sk.global_transform * (sk.get_bone_global_pose(p[0]) * (p[1] as Vector3))).y * 100.0), INF))


# how far a sole at `now` is from where it is to be, on legs `k` times as long as those of the neutral body, which has it at `was`: there, or
# nearer the floor (what the posture does to its legs leaves that one up to 0.8 cm off it)
func _off(now: float, was: float, k: float) -> float:
	if was > CROSSED:
		var by := now - was * k
		return by if absf(by) > 3.0 else 0.0
	return now - clampf(now, minf(was, 0.0), maxf(was, 0.0))


func _hips_at(fig: KCharFigure) -> float:
	return (fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone("Hips"))).origin.y * 100.0


func _tops(fig: KCharFigure) -> Array:
	return ["LeftHand", "RightHand", "Head"].map(func(b: String) -> Vector3: return (fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(b))).origin * 100.0)


func _of_height(fig: KCharFigure, h: float) -> void:
	var rec := KChar.blank(fig.kit)
	rec["morph"]["height"] = h
	fig.apply(rec)


# `clip` alone, the change to it over
func _into(fig: KCharFigure, clip: String) -> void:
	fig.play(clip)
	for i in 24:
		fig._process(FRAME)


# what a figure of height `h` does in the chair clips: clip -> [the underside at each moment, the soles at each]
func _sat(fig: KCharFigure, h: float) -> Dictionary:
	_of_height(fig, h)
	var skin := _underside(fig)
	var soles := _soles(fig)
	var out := {}
	for clip: String in CHAIRS:
		if not fig.player.has_animation(clip):
			continue
		_into(fig, clip)
		var seat := []
		var feet := []
		for t: float in MOMENTS:
			fig.player.seek(fig.player.get_animation(clip).length * t, true)
			fig._process(0.0)
			seat.append(_sits_at(fig, skin))
			feet.append(_lows(fig, soles))
		out[clip] = [seat, feet]
	return out


# and as it sits down and gets up: clip -> [the hips at each frame, the soles at each], and at "stands" how high its hips are in idle_4
func _down_up(fig: KCharFigure, h: float) -> Dictionary:
	_of_height(fig, h)
	var soles := _soles(fig)
	_into(fig, "idle_4")
	var out := {"stands": _hips_at(fig)}
	for clip: String in DOWN_UP:
		if not fig.player.has_animation(clip):
			continue
		var long := fig.player.get_animation(clip).length
		var hips := []
		var feet := []
		fig.play(clip)
		fig._process(0.0)
		fig.settle()
		for i in 25:
			fig.player.play(clip, 0.0)         # (it goes on to its loop at the end)
			fig.player.seek(long * 0.998 * i / 24.0, true)
			fig._process(0.0)
			hips.append(_hips_at(fig))
			feet.append(_lows(fig, soles))
		out[clip] = [hips, feet]
	return out


# from each clip to the next: [how deep a sole gets, how high the lower one, the most the hips move from one frame to the next, and in all, and
# where a clip is played to its end the furthest a hand or the head goes in a frame]
func _changing(fig: KCharFigure, h: float) -> Array:
	_of_height(fig, h)
	var soles := _soles(fig)
	var out := []
	for clips: Array in CHANGES:
		_into(fig, clips[0])
		if clips[-1] == "":
			_into(fig, clips[1])
			fig.player.seek(fig.player.get_animation(clips[1]).length - 2.5 * FRAME * fig.cadence, true)
			fig._process(0.0)
		else:
			for k in range(1, clips.size() - 1):       # (the next before this one is fully on)
				fig.play(clips[k])
				for i in 8:
					fig._process(FRAME)
		var was := _hips_at(fig)
		var tops := _tops(fig)
		var pop := 0.0
		var least := was
		var most := was
		var deep := 0.0
		var up := 0.0
		var jump := 0.0
		if clips[-1] != "":
			fig.play(clips[-1])
		for i in 20:
			fig._process(FRAME)
			var lows := _lows(fig, soles)
			deep = maxf(deep, -minf(lows[0], lows[1]))
			up = maxf(up, minf(lows[0], lows[1]))
			jump = maxf(jump, absf(_hips_at(fig) - was))
			was = _hips_at(fig)
			least = minf(least, was)
			most = maxf(most, was)
			var at := _tops(fig)
			for k in (3 if clips[-1] == "" else 0):
				pop = maxf(pop, (at[k] as Vector3).distance_to(tops[k]))
			tops = at
		out.append([deep, up, jump, most - least, pop])
	return out


func _list(off: Array, good: String) -> String:
	return good if off.is_empty() else "%d: %s" % [off.size(), ", ".join(PackedStringArray(off.slice(0, 6)))]


func _run() -> void:
	await process_frame
	var bodies := ["male", "female"]
	var asked := OS.get_cmdline_user_args()
	for body: String in bodies:
		if not asked.is_empty() and not body in asked:
			continue
		if not FileAccess.file_exists("%s/pieces/mpfb_%s/base.glb" % [DIR, body]):
			print("     %s: the body's pieces are not in this checkout" % body)
			continue
		walked += 1
		var who := "a man" if body == "male" else "a woman"
		var fig := KCharFigure.new()
		fig.load_body(DIR, "mpfb_" + body)
		fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
		root.add_child(fig)
		var sat := _sat(fig, 0.0)
		var moved := _down_up(fig, 0.0)
		var turned := _changing(fig, 0.0)
		ok("%s of the neutral height: every chair clip is there" % who, sat.size() == CHAIRS.size() and moved.size() == DOWN_UP.size() + 1,
			"%d of %d; the seat at %.1f to %.1f cm" % [sat.size(), CHAIRS.size(), sat.values().map(func(r: Array) -> float: return r[0].min()).min(), sat.values().map(func(r: Array) -> float: return r[0].max()).max()])
		for h: float in HEIGHTS:
			var by := "%s, height %+.1f" % [who, h]
			var off_seat := []
			var off_floor := []
			var sunk := []
			var worst := [0.0, 0.0]
			var now := _sat(fig, h)
			for clip: String in sat:
				var seat := 0.0
				var sole := 0.0
				var deep := 0.0
				for i in MOMENTS.size():
					var d: float = now[clip][0][i] - sat[clip][0][i]
					seat = d if absf(d) > absf(seat) else seat
					for side in 2:
						var s := _off(now[clip][1][i][side], sat[clip][1][i][side], fig.legs_k)
						sole = s if absf(s) > absf(sole) else sole
						deep = maxf(deep, -now[clip][1][i][side])
				worst = [maxf(worst[0], absf(seat)), maxf(worst[1], absf(sole))]
				if absf(seat) > SEAT:
					off_seat.append("%s %+.1f" % [clip, seat])
				if absf(sole) > SOLE:
					off_floor.append("%s %+.1f" % [clip, sole])
				if deep > DEEP_IN:
					sunk.append("%s %.1f" % [clip, deep])
			ok("%s: sits on the seat, neither in it nor over it" % by, off_seat.is_empty(), _list(off_seat, "%d clips, %.1f cm at the most" % [now.size(), worst[0]]))
			ok("... both soles as near the floor as the neutral body's", off_floor.is_empty(), _list(off_floor, "%.1f cm off at the most" % worst[1]))
			ok("... and none in it", sunk.is_empty(), _list(sunk, ""))
			var goes := _down_up(fig, h)
			var off := []
			var rises := []
			for clip: String in DOWN_UP:
				var n: int = goes[clip][0].size() - 1
				var stands: float = goes[clip][0][0 if DOWN_UP[clip] else n] - goes["stands"]
				var asked_for: float = moved[clip][0][0 if DOWN_UP[clip] else n] - moved["stands"]
				if absf(stands - asked_for) > STANDS_BY:
					rises.append("%s %+.1f" % [clip, stands - asked_for])
				var sole := 0.0
				for i in n + 1:
					for side in 2:
						var s := _off(goes[clip][1][i][side], moved[clip][1][i][side], fig.legs_k)
						sole = s if absf(s) > absf(sole) else sole
				if absf(sole) > SOLE:
					off.append("%s %+.1f" % [clip, sole])
			ok("... sits down and gets up with the feet where they were", off.is_empty(), _list(off, "%d clips" % DOWN_UP.size()))
			ok("... from and to its own height", rises.is_empty(), _list(rises, "%.0f cm to the hips, stood" % goes["stands"]))
			var turns := _changing(fig, h)
			var amiss := []
			for i in CHANGES.size():
				var name: String = CHANGES[i][1] + " to its end" if CHANGES[i][-1] == "" else " to ".join(PackedStringArray(CHANGES[i]))
				if turns[i][0] > maxf(DEEP_IN, turned[i][0] + SOLE):
					amiss.append("%s: a sole %.1f in the floor" % [name, turns[i][0]])
				if turns[i][1] > turned[i][1] + DEEP_IN:
					amiss.append("%s: both %.1f over it" % [name, turns[i][1]])
				if turns[i][2] > maxf(turned[i][2] * LURCH * turns[i][3] / maxf(turned[i][3], 1.0), turned[i][2] + TWITCH):
					amiss.append("%s: the hips jump %.1f" % [name, turns[i][2]])
				if turns[i][4] > POP:
					amiss.append("%s: a hand or the head jumps %.1f" % [name, turns[i][4]])
			ok("... and goes from clip to clip so", amiss.is_empty(), _list(amiss, "%d changes; at a clip's end a hand or the head goes %.1f cm a frame at the most" % [CHANGES.size(), turns.map(func(r: Array) -> float: return r[4]).max()]))
		fig.queue_free()
	ok("a body was there to sit", walked > 0)
	print("sitter_feet_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
