extends SceneTree
# The player's feet hold the ground (krator/character/kchar_stride.gd; WalkerAvatarRig.sync_walker, KPartyMember.step for the
# party, and a fighter's two ways of going: KFightBody.step with no fight on, kparty_combat.gd _pose and the brain's tick in one):
# the figure is walked over a plane, and how far the foot that bears it moves over that plane is measured, step by step, on the
# skeleton as posed. And how each step treads (krator/character/kchar_tread.gd): on the heel, flat, and off the toes. The
# people of a town (KratorSimCrowd's figures) and the clips the walker does not play are held to the same, and so are the feet of
# those who stand, work, fight or sit, from heel to toe and from side to side, in every clip there is, and the knee of one that kneels; those as
# they came are found at fault.
#   python tools/harness.py lock --lane auto --stall 60 --desc feet -- godot --headless --path godot --script res://tests/character/walker_feet_test.gd
# Needs a body's pieces (data/characters/pieces/mpfb_male, mpfb_female, mpfb_giant); a body that is not there is skipped, and none at all fails.
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KPartyMember := preload("res://krator/party/kparty_member.gd")
const KCharStride := preload("res://krator/character/kchar_stride.gd")
const KCharTread := preload("res://krator/character/kchar_tread.gd")
const KSeats := preload("res://krator/kseats.gd")
const PartyCombat := preload("res://krator/party/kparty_combat.gd")
const DIR := "res://data/characters"
const DT := 1.0 / 60.0
const ON_FLOOR := 0.02                     # metres over the lowest the feet go
const TREADS := 0.025                      # and that it still treads the floor (a child's sole goes a little under it as it lands)
const HELD := 7.0                          # cm a step the foot that bears may drift, end to end
const HEEL_UP := 3.0                       # cm off the floor, the most a bearing foot's heel may be anywhere in the middle half of its step,
const HEEL_ON := 2.0                       # and on average through it,
const UNDER := 1.0                         # and the most any of its sole may be under the floor (a figure of a man's size)
# [metres a second, asked to sprint, what it is, the most cm a step (0: said, not judged)]
const PACES := [[1.5, false, "a walk", HELD], [2.1, false, "with Ctrl", HELD], [4.4, false, "the party's run", HELD],
	[6.0, false, "the worlds' own pace", HELD], [6.5, false, "the fastest of them", HELD], [11.8, true, "Skywatch, with Shift", 50.0], [30.0, true, "a region, with Shift", 0.0]]
# [who, body, its sliders, whether every pace is walked or only a walk's, the worlds' and Skywatch's]
const WHO := [["a man", "male", {}, true], ["a woman", "female", {}, true], ["a tall man", "male", {"height": 1.0}, false], ["a short woman", "female", {"height": -1.0}, false],
	["a giant", "giant", {}, false]]
# the party, by hand: [metres a second asked for, sneaking (six tenths of it), what it is, the most cm a step (the crouched walk's
# toes drag over the floor as they lift, some 10 cm in the clip itself)]
var party := [[KGamePace.WALK_MPS, false, "walks", HELD], [float(KGamePace.RUN["base"]), false, "runs", HELD], [KGamePace.WALK_MPS, true, "sneaks", 14.0]]
# a fighter's skills, as a town's guard has them (a body that is no party member brings its own)
const SKILLS := {"melee_atk": 55.0, "melee_def": 55.0, "dodge": 50.0, "toughness": 60.0}
var bad := 0
var walked := 0


func ok(what: String, good: bool, more := "") -> void:
	print(("ok   " if good else "FAIL ") + what + ("  (%s)" % more if more != "" else ""))
	if not good:
		bad += 1


func _initialize() -> void:
	_run()


# the soles' points as each foot and its toes carry them: under the heel, under the ball, the end of the toes (on this figure's own
# joints: a tall man's ankle is a centimetre higher, a child's foot two thirds as long)
static func _soles(fig: KCharFigure) -> Array:
	var sk := fig.skeleton
	var rest := KChar.fk(fig.skel, fig.morph["t"])
	var ground := -sk.position.y / fig.size
	var out := []
	for side: String in ["Left", "Right"]:
		var f := sk.find_bone(side + "Foot")
		var t := sk.find_bone(side + "ToeBase")
		var ankle: Vector3 = rest["P"][f]
		var ball: Vector3 = rest["P"][t]
		var fr := (rest["R"][f] as Quaternion).inverse()
		var tr := (rest["R"][t] as Quaternion).inverse()
		var k: float = (fig.morph["t"][t] as Vector3).length() / KChar._v(fig.skel["joints"][t]["t"]).length()
		out.append([[f, fr * Vector3(0, ground - ankle.y, -0.045 * k)], [f, fr * Vector3(ball.x - ankle.x, ground - ankle.y, ball.z - ankle.z)],
			[t, tr * Vector3(0, ground - ball.y, 0.055 * k)]])
	return out


# the rest of a running game's frame, after its world has stepped what it steps: the engine calls each _process that is on. Godot turns
# a script's on when its node gets ready, whatever was set before, so what was switched off too early is moved twice a frame there (as
# every brain in a fight was: tests/fight_pace_test.gd)
static func _engine(nodes: Array) -> void:
	for n: Node in nodes:
		if n.is_processing():
			n._process(DT)


# `step`ped for `secs` after half a second to settle into it: each step's drift, and all the ground the foot goes over in one, there and back
# (`path`); the two again without the frame in which it leaves the floor (`down`: for somebody moved in hops that one is a good part of a
# stride); the clips, the speed it went at, and how far over level a shin comes (at 54 degrees, as the run had it, the heel went up through
# the tail of a long coat)
static func _walk(fig: KCharFigure, step: Callable, secs: float) -> Dictionary:
	var sk := fig.skeleton
	var soles := _soles(fig)
	var at := []
	var turned := INF
	var over := -90.0
	var was: Array[Quaternion] = []
	var clips := {}
	var from := NAN
	var secs_on := 0.0
	for i in int((0.5 + secs) / DT):
		step.call()
		_engine([fig])
		if i * DT < 0.5:
			continue
		if is_nan(from):
			from = fig.global_position.z
		else:
			secs_on += DT
		clips[fig._clip] = true
		var row := []
		for side in 2:
			for p: Array in soles[side]:
				row.append(sk.global_transform * (sk.get_bone_global_pose(p[0]) * (p[1] as Vector3)))
			var knee := sk.get_bone_global_pose(sk.find_bone(["LeftLeg", "RightLeg"][side])).origin
			var ankle := sk.get_bone_global_pose(sk.find_bone(["LeftFoot", "RightFoot"][side])).origin
			over = maxf(over, rad_to_deg(asin(clampf((ankle.y - knee.y) / ankle.distance_to(knee), -1.0, 1.0))))
		at.append(row)
		var now: Array[Quaternion] = []
		for b: String in ["LeftUpLeg", "RightUpLeg", "LeftLeg", "RightLeg", "LeftArm", "RightArm"]:
			now.append(sk.get_bone_pose_rotation(sk.find_bone(b)))
		if not was.is_empty():
			var most := 0.0
			for k in now.size():
				most = maxf(most, rad_to_deg(was[k].angle_to(now[k])))
			turned = minf(turned, most)
		was = now
	var low := INF
	for row: Array in at:
		for p: Vector3 in row:
			low = minf(low, p.y)
	var drift := []
	var path := 0.0
	var down := Vector2.ZERO
	for side in 2:
		var sum := Vector3.ZERO
		var go := Vector3.ZERO
		var gone := 0.0
		var n := 0
		var whole := false                       # (a step already begun when the count did is left out)
		for i in at.size() - 1:
			var on: int = side * 3
			for k in [side * 3 + 1, side * 3 + 2]:
				if (at[i][k] as Vector3).y < (at[i][on] as Vector3).y:
					on = k
			if (at[i][on] as Vector3).y < low + ON_FLOOR * fig.size:
				go = ((at[i + 1][on] as Vector3) - (at[i][on] as Vector3)) * Vector3(1, 0, 1)
				sum += go
				gone += go.length()
				n += 1
			else:
				if n > 2 and whole:
					drift.append(sum.length() * 100.0)
					path += gone * 100.0
					down += Vector2((sum - go).length(), gone - go.length()) * 100.0
				sum = Vector3.ZERO
				gone = 0.0
				n = 0
				whole = true
	var mean := 0.0
	for d: float in drift:
		mean += d / drift.size()
	return {"drift": mean, "path": path / maxf(1.0, drift.size()), "down": down / maxf(1.0, drift.size()), "steps": drift.size(), "clips": clips.keys(), "still": turned, "over": over,
		"speed": (fig.global_position.z - from) / secs_on, "tread": _tread(at, low, fig.size, (fig.global_position.z - from) / secs_on)}


# how the whole steps among `at` tread, in cm for a figure of a man's size: the bearing foot's heel over the floor (y = 0) through the
# middle half of its step, on average and at the most; the lowest of its sole there; how much lower than the ball the heel is as the
# foot comes down; and how high the heel is as the toes leave. A foot bears while it is near the floor and stands on the ground: a
# load is carried with short slow steps (walk_carry), the other foot going through as low
static func _tread(at: Array, low: float, size: float, speed: float) -> Dictionary:
	var heel := 0.0
	var most := -INF
	var under := INF
	var lands := 0.0
	var leaves := 0.0
	var steps := 0
	for side in 2:
		var lowest := func(i: int) -> int:
			var on := side * 3
			for k in [side * 3 + 1, side * 3 + 2]:
				if (at[i][k] as Vector3).y < (at[i][on] as Vector3).y:
					on = k
			return on
		var bears := func(i: int) -> bool:
			var k: int = lowest.call(i)
			var go := ((at[i + 1][k] as Vector3) - (at[i][k] as Vector3)) * Vector3(1, 0, 1)
			return (at[i][k] as Vector3).y < low + TREADS * size and go.length() < 0.5 * speed * DT
		var first := -1                          # (a step already begun when the count did is left out)
		var last := 0
		var gap := ceili(0.1 * sqrt(size) / DT)  # (a foot that shuffles for a moment has not left the floor)
		for i in range(1, at.size() - 1):
			if bears.call(i):
				if i - last > gap:
					first = i
				last = i
			elif first >= 0 and i - last == gap:
				var n := last + 1 - first
				if n * DT > 0.12 * sqrt(size):
					var k0 := first + n / 4
					var k1 := first + (n * 3 + 3) / 4
					var sum := 0.0
					for k in range(k0, k1):
						var h := (at[k][side * 3] as Vector3).y
						sum += h
						most = maxf(most, h)
						under = minf(under, (at[k][lowest.call(k)] as Vector3).y)
					heel += sum / (k1 - k0)
					lands += (at[first][side * 3 + 1] as Vector3).y - (at[first][side * 3] as Vector3).y
					leaves += (at[last][side * 3] as Vector3).y
					steps += 1
				first = -1
	var cm := 100.0 / size
	var each := cm / maxi(1, steps)
	return {"steps": steps, "heel": heel * each, "most": most * cm, "under": -under * cm, "lands": lands * each, "leaves": leaves * each}


# a figure's steps held to a walk's: the sole on the floor through the middle of the step, and in one that `rolls`, down on the heel
# and off the toes
func _treads(who: String, t: Dictionary, up := HEEL_UP, rolls := true) -> void:
	ok("%s: %s" % [who, "lands on the heel, stands flat, goes off the toes" if rolls else "stands flat through its steps"],
		t["steps"] >= 2 and t["heel"] <= HEEL_ON and t["most"] <= up and t["under"] <= UNDER and (not rolls or (t["lands"] > 0.5 and t["leaves"] > 5.0)), _trod(t))


func _trod(t: Dictionary) -> String:
	return "the bearing heel %.1f cm off the floor through the middle of a step, %.1f at the most; the sole %.1f under it; the heel %.1f lower than the ball as the foot lands, %.1f up as it leaves; %d steps" % [
		t["heel"], t["most"], t["under"], t["lands"], t["leaves"], t["steps"]]


func _said(r: Dictionary) -> String:
	return "%.1f cm a step end to end, %.1f in all, over %d steps; %s" % [r["drift"], r["path"], r["steps"], ", ".join(PackedStringArray(r["clips"]))]


func _giant() -> KCharFigure:
	var f := KCharFigure.new()
	f.load_body(DIR, "mpfb_giant")
	f.ready.connect(f.set_process.bind(false), CONNECT_ONE_SHOT)
	root.add_child(f)
	f.apply(KChar.blank(f.kit))
	f.play("idle")
	root.remove_child(f)
	return f


# the walking clips held to that by hand: [clip, the most its heel may be up in the middle half of a step (a solemn walk's long slow
# step, a crouch's bent knee and a load that is dragged or shoved take it up sooner), whether it goes from heel to toe (the lame, the
# laden and a walk backwards set the foot down flat, or toes first)]. ual_crouch_walk goes on the balls of its feet: BALLS
const CLIPS := [["walk", HEEL_UP, true], ["walk_sack", HEEL_UP, true], ["walk_carry", HEEL_UP, true], ["walk_formal", 3.5, true], ["crouch_walk", 5.5, true],
	["spear_walk", 7.0, true], ["walk_shoot_high", HEEL_UP, true], ["walk_shoot", HEEL_UP, true], ["walk_limp", HEEL_UP, false], ["walk_injured", 5.0, false], ["walk_bucket", 8.0, false],
	["bow_walk", HEEL_UP, false], ["push", 4.5, false], ["ual_carry", HEEL_UP, false], ["ual_push", 5.5, false], ["walk_back", HEEL_UP, false]]
const BALLS := ["ual_crouch_walk", 4.0]    # and that one's heel, cm, the most it may be up on average through a step
# and those made of two of these, which never came (krator/character/kchar_laden.gd)
const MADE := [["walk_laden", HEEL_UP, true], ["walk_armful", HEEL_UP, true]]


# `fig` in `clip` through some steps of it, the ground going by as the feet that are on it do (back under a walk, forward under a step back)
func _tread_of(fig: KCharFigure, clip: String, by: Callable) -> Dictionary:
	var sk := fig.skeleton
	var soles := _soles(fig)
	var at := []
	var low := INF
	fig.play(clip)
	for i in int((0.5 + clampf(1.8 * fig.player.current_animation_length, 2.6, 7.3) / fig.cadence) / DT):
		by.call()
		if i * DT < 0.5:
			continue
		var row := []
		for side in 2:
			for p: Array in soles[side]:
				row.append(sk.global_transform * (sk.get_bone_global_pose(p[0]) * (p[1] as Vector3)))
				low = minf(low, row[-1].y)
		at.append(row)
	var goes := []
	for i in at.size() - 1:
		for side in 2:
			var on := side * 3
			for k in [on + 1, on + 2]:
				if (at[i][k] as Vector3).y < (at[i][on] as Vector3).y:
					on = k
			if (at[i][on] as Vector3).y < low + ON_FLOOR * fig.size:
				goes.append((at[i][on] as Vector3).z - (at[i + 1][on] as Vector3).z)
	goes.sort()
	var own: float = goes[goes.size() / 2]
	for i in at.size():
		for k in 6:
			at[i][k] += Vector3(0.0, 0.0, own * i)
	var out := _tread(at, low, fig.size, absf(own) / DT)
	out["own"] = own / DT
	return out


# a figure by hand in the clips the walker above does not play, and the same people as a town's crowd makes and steps them
func _clips(who: String, body: String) -> void:
	var fig := KCharFigure.new()
	fig.load_body(DIR, "mpfb_" + body)
	fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
	var town := KratorSimCrowd.create_cached_figure("mpfb_" + body)
	for f: KCharFigure in [fig, town]:
		root.add_child(f)
		f.apply(KChar.blank(f.kit))
		var step := (func(dt := DT) -> void: f._process(dt)) if f == fig else (func(dt := DT) -> void: f.step_crowd_lod(dt))
		var what := who if f == fig else who + " of a town's crowd"
		for c: Array in CLIPS + MADE:
			_treads("%s in %s" % [what, c[0]], _tread_of(f, c[0], step), c[1], c[2])
		var crept := _tread_of(f, BALLS[0], step)
		ok("%s in %s has the heel no higher than one who goes on the balls of the feet" % [what, BALLS[0]], _creeps(crept), _trod(crept))
		var out := []
		for clip: String in ["idle_3", "idle_4", "idle_5", "idle_6", "idle_11", "idle_13"]:
			f.play(clip)
			var s := _stands(f, step)
			if s[0] < -1.5 or s[1] > 1.5:
				out.append("%s: %.1f to %.1f" % [clip, s[0], s[1]])
		ok("%s stands on the floor, not in it" % what, out.is_empty(), "the balls of the feet, in cm; " + ("all within 1.5" if out.is_empty() else ", ".join(PackedStringArray(out))))
		for how: String in PLACES:
			out = []
			for clip: String in PLACES[how][0]:
				var r := _on_floor(f, clip, step)
				if not _keeps(r, PLACES[how]):
					out.append("%s %.1f under, %.1f over, %.1f from flat" % [clip, r["under"], r["over"], r["tilt"]])
			ok("%s %s" % [what, how], out.is_empty(), "%d clips%s" % [PLACES[how][0].size(), "" if out.is_empty() else "; in cm " + ", ".join(PackedStringArray(out))])
		out = []
		var knees := _knees(f)
		for clip: String in knees:
			var r := _on_knee(f, clip, KNEES[clip][0], KNEES[clip][1], step)
			if not _kneels(r):
				out.append("%s %.1f to %.1f" % [clip, r["least"], r["most"]])
		ok("%s kneels with the knee on the floor" % what, knees.size() >= KNEES.size() - 1 and out.is_empty(),
			"%d clips of %d%s" % [knees.size(), KNEES.size(), "" if out.is_empty() else "; in cm " + ", ".join(PackedStringArray(out))])
		out = []
		for clip: String in CROUCHES:
			var r := _on_knee(f, clip, 0.0, INF, step)
			if r["least"] < 2.0 * KNEE:
				out.append("%s %.1f" % [clip, r["least"]])
		ok("... and keeps it off the floor where it only crouches", out.is_empty(), "%d clips%s" % [CROUCHES.size(), "" if out.is_empty() else "; in cm " + ", ".join(PackedStringArray(out))])
		if f == fig:                             # (the crowd's go through all of them: _every)
			var went := {}
			for clip: String in _strikes(f):
				went[clip] = _on_floor(f, clip, step)
			_captured("%s strikes and blocks as captured, the soles flat on the floor" % what, went, 500)
		if f == fig and body != "giant":         # and a child, on legs six tenths as long (a crowd's figures are none of them morphed)
			var small := KChar.blank(f.kit)
			small["age"] = 7.0
			f.apply(small)
			_treads("%s, seven years old, in walk" % what, _tread_of(f, "walk", step))
			f.apply(KChar.blank(f.kit))
	_came(who, town)
	_every(who, town)
	fig.queue_free()
	town.queue_free()


# the measures have teeth: each of these clips as it came, before KCharFigure.clip_library puts it right, is found at fault. And a seat
# finds the hips where they were, but for a clip made for a lower chair than the worlds have (the woman's), which finds them that much higher, on
# theirs; and a foot that is crossed over the other leg, or lies on a bed, is not pulled down to the floor
func _came(who: String, town: KCharFigure) -> void:
	var step := func(dt := DT) -> void: town.step_crowd_lod(dt)
	var clips := CLIPS.map(func(c: Array) -> String: return c[0])
	for how: String in PLACES:
		clips += PLACES[how][0]
	town.player.add_animation_library("came", _as_they_came(town, clips + [BALLS[0]] + LEFT_UP + SEVERAL_WAYS + TOWNSFOLK + FIGHTERS + _knees(town) + _strikes(town)))
	var fair := []
	for c: Array in CLIPS:
		var t := _tread_of(town, "came/" + c[0], step)
		if t["heel"] <= HEEL_ON and t["under"] <= UNDER:
			fair.append("%s: %s" % [c[0], _trod(t)])
		elif c[0] == "walk":
			ok("%s in the walk as it came is found on tiptoe" % who, t["heel"] > 4.0, _trod(t))
	var crept := _tread_of(town, "came/" + BALLS[0], step)
	if _creeps(crept):
		fair.append("%s: %s" % [BALLS[0], _trod(crept)])
	var moved := []
	for how: String in PLACES:
		for clip: String in PLACES[how][0]:
			var r := _on_floor(town, "came/" + clip, step)
			if _keeps(r, PLACES[how]):
				fair.append("%s: %.1f under, %.1f over, %.1f from flat" % [clip, r["under"], r["over"], r["tilt"]])
			if PLACES[how][4]:
				var now: PackedFloat32Array = _on_floor(town, clip, step)["hips"]
				var up: float = (KSeats.HIPS.get(clip, KSeats.HIPS["ual_sit"]) as Vector2).x * 100.0 - Array(r["hips"]).min()
				up = up if up > 2.0 else 0.0
				var most := 0.0
				for i in now.size():
					most = maxf(most, absf(now[i] - r["hips"][i] - up))
				if most > (0.3 if up == 0.0 else 0.5) or now.size() < 10:
					moved.append("%s %.1f cm" % [clip, most])
	for clip: String in SEVERAL_WAYS + TOWNSFOLK + FIGHTERS:
		var r := _on_floor(town, "came/" + clip, step)
		if not _on_edge(r):
			fair.append("%s: on edge at %d of %d steps" % [clip, r["edged"], r["trod"]])
	var hands := []
	var grips := []
	for clip: String in _knees(town):
		var then := _on_knee(town, "came/" + clip, KNEES[clip][0], KNEES[clip][1], step)
		if _kneels(then):
			fair.append("%s: the knee %.1f to %.1f" % [clip, then["least"], then["most"]])
		var now := _on_knee(town, clip, KNEES[clip][0], KNEES[clip][1], step)
		if clip in AT_THE_FLOOR and absf(now["hand"] - then["hand"]) > 2.0 * KNEE:
			hands.append("%s %.1f, not %.1f" % [clip, now["hand"], then["hand"]])
		var by := 0.0
		for i in now["grip"].size():
			by = maxf(by, (now["grip"][i] as Vector3).distance_to(then["grip"][i]))
		if by > GRIP and not clip in STRETCHED:
			grips.append("%s's hands %.1f cm" % [clip, by])
	ok("%s keeps the hands that work near the floor as high over it" % who, hands.is_empty(), ", ".join(PackedStringArray(hands)))
	var came := town.player.get_animation_library("came")
	for clip: String in came.get_animation_list():
		if not clip in KNEES and not (who == "a woman" and clip in ON_HER_LEGS) and not _holds(came.get_animation(clip), town.player.get_animation(clip)):
			grips.append(clip)
	ok("%s keeps hold of a weapon, and of what is in both hands: nothing above the legs is turned, and two hands move as one" % who, grips.is_empty(), ", ".join(PackedStringArray(grips)))
	ok("... and the arms of one who chops on a knee are found to be", not _holds(came.get_animation("axe_chop"), town.player.get_animation("axe_chop")))
	ok("%s in each of these clips as it came is found at fault" % who, fair.is_empty(), ", ".join(PackedStringArray(fair)))
	var went := {}
	for clip: String in _strikes(town):
		went[clip] = _on_floor(town, "came/" + clip, step)
	var cuts := _amiss(went)
	ok("%s in the strikes as they came is found on the sides of the feet, or off the floor" % who, cuts["share"] > 0.5 and cuts["out"].size() > 0.8 * went.size(),
		"at %.0f of 100 steps; %d of %d strikes" % [100.0 * cuts["share"], cuts["out"].size(), went.size()])
	ok("... and in a kick with the foot back to front", not (cuts["wrung"] as Array).is_empty(), ", ".join(PackedStringArray(cuts["wrung"])))
	for clip: String in LEFT_UP:
		var now: Array = _on_floor(town, clip, step)["least"]
		var then: Array = _on_floor(town, "came/" + clip, step)["least"]
		for side in 2:
			if now[side] < then[side] - 1.0:
				moved.append("%s's %s foot %.1f cm up and not %.1f" % [clip, ["left", "right"][side], now[side], then[side]])
	ok("%s sits as high as before, or up on the worlds' seats, and lies with the feet up" % who, moved.is_empty(), ", ".join(PackedStringArray(moved)))
	var others := _by_itself(town, [KCharTread.GUARD] + Array(town.player.get_animation_library("came").get_animation_list()))
	ok("%s has each of them put right as it is by itself, for all that several are at a time" % who, others.is_empty(), ", ".join(PackedStringArray(others)))
	var strikes := _strikes(town)
	ok("... and a strike is not, without the guard it ends in", _by_itself(town, strikes).size() > 0.8 * strikes.size(), "%d strikes" % strikes.size())


# `clips` as they came, put right here one after the other: -> those that are not, key by key, as the figure's library has them (KCharTread.mend_all)
func _by_itself(fig: KCharFigure, clips: Array) -> Array:
	var out := []
	var came := _as_they_came(fig, clips)
	var lib := AnimationLibrary.new()
	for nm: String in clips:
		if not came.has_animation(nm) or lib.has_animation(nm):
			continue
		var a := KCharTread.mend(nm, came.get_animation(nm), fig.skeleton, fig.clip_data, lib)
		lib.add_animation(nm, a)
		var b := fig.player.get_animation(nm)
		var same := a.get_track_count() == b.get_track_count()
		for t in a.get_track_count():
			for k in a.track_get_key_count(t):
				same = same and a.track_get_key_value(t, k) == b.track_get_key_value(t, k)
		if not same:
			out.append(nm)
	return out


# and every clip, in short: none that is put right goes far into the floor; a capture stands on its soles, and in any other clip but in water, on
# a ladder and in a leap a foot on the floor is level; and a strike cut from a capture ends as the guard begins
func _every(who: String, town: KCharFigure) -> void:
	var step := func(dt := DT) -> void: town.step_crowd_lod(dt)
	var guard := town.player.get_animation("unarmed_guard")
	var out := []
	var off := []
	var n := 0
	var cuts := _strikes(town)
	var captures := {}
	var all := 0
	var trod := 0
	var edged := 0
	var edgy := []
	for clip: String in town.player.get_animation_list():
		if clip.begins_with("came/"):
			continue
		var a := town.player.get_animation(clip)
		var r := _on_floor(town, clip, step)
		var floorless: bool = (town.clip_data.get(clip, {}) as Dictionary).get("group") in ["swim", "climb"] or clip in LEAPS
		if (a.has_meta(KCharTread.MENDED) or clip.begins_with("cmu_")) and not clip in JUMPS:
			n += 1
			if r["under"] > DEEP:
				out.append("%s %.1f cm" % [clip, r["under"]])
		if clip.begins_with("cmu_"):
			captures[clip] = r
		if not floorless:
			all += 1
			trod += r["trod"]
			edged += r["edged"]
			if _on_edge(r):
				edgy.append("%s %d of %d, %.2f s at a time" % [clip, r["edged"], r["trod"], r["longest"]])
		if clip in cuts:
			for b: String in ["LeftUpLeg", "LeftLeg", "LeftFoot", "LeftToeBase", "RightUpLeg", "RightLeg", "RightFoot", "RightToeBase"]:
				var at := NodePath("Skeleton3D:" + b)
				var q := a.rotation_track_interpolate(a.find_track(at, Animation.TYPE_ROTATION_3D), a.length)
				var turned := rad_to_deg(q.angle_to(guard.rotation_track_interpolate(guard.find_track(at, Animation.TYPE_ROTATION_3D), 0.0)))
				if turned > 1.0:
					off.append("%s's %s %.1f degrees" % [clip, b, turned])
	ok("%s has no sole deep in the floor in any clip put right" % who, n > 100 and out.is_empty(), "%d clips%s" % [n, "" if out.is_empty() else "; " + ", ".join(PackedStringArray(out))])
	ok("%s ends each strike cut from a capture as the guard begins" % who, cuts.size() > 10 and off.is_empty(), "%d strikes%s" % [cuts.size(), "" if off.is_empty() else "; " + ", ".join(PackedStringArray(off))])
	_captured("%s stands in every capture with the soles flat on the floor" % who, captures, 5000)
	ok("%s has no foot on its edge, nor stands with the toes up, in any clip" % who, all > 300 and edged * 200 < trod and edgy.is_empty(),
		"%d clips; at %.2f of 100 steps, of %d%s" % [all, 100.0 * edged / maxi(1, trod), trod, "" if edgy.is_empty() else "; " + ", ".join(PackedStringArray(edgy))])


# whether all but the legs is turned in `b` as it is in `a`, key by key
func _holds(a: Animation, b: Animation) -> bool:
	for t in a.get_track_count():
		var bone := String(a.track_get_path(t).get_concatenated_subnames())
		if a.track_get_type(t) != Animation.TYPE_ROTATION_3D or "Leg" in bone or "Foot" in bone or "Toe" in bone:
			continue
		var u := b.find_track(a.track_get_path(t), Animation.TYPE_ROTATION_3D)
		for k in a.track_get_key_count(t):
			if a.track_get_key_value(t, k) != b.track_get_key_value(u, k):
				return false
	return true


func _creeps(t: Dictionary) -> bool:
	return t["heel"] <= BALLS[1] and t["under"] <= UNDER


# whether a foot is on its edge, or stands with its toes up, for longer than it takes to set it down or pivot on it
func _on_edge(r: Dictionary) -> bool:
	return (r["edged"] > 3 and r["edged"] * 10 > r["trod"]) or r["longest"] > FOR_LONG


# how low and how high the balls of the feet come in a clip that stands, cm for a figure of a man's size
func _stands(fig: KCharFigure, step: Callable) -> Array:
	var sk := fig.skeleton
	var soles := _soles(fig)
	var least := INF
	var most := -INF
	for i in 240:
		step.call()
		if i < 30:
			continue
		for side in 2:
			var p: Array = soles[side][1]
			var y := (sk.global_transform * (sk.get_bone_global_pose(p[0]) * (p[1] as Vector3))).y * 100.0 / fig.size
			least = minf(least, y)
			most = maxf(most, y)
	return [least, most]


# the clips that go nowhere, by how the feet are through the whole of them: [the clips, how deep in the floor a sole may be, how far off
# it both may be at once, how far from flat, whether they sit on something that is not to move; all in cm]
const STEP := 1.0 / 20.0
const PLACES := {
	"talks, waves and works with both soles flat": [["talk_open", "wave", "argue", "ual_talk", "shrug", "dance", "hammer_anvil", "ual_harvest", "m2m_idle_shield", "combat_idle",
		"spell_ready", "thrust", "ual_sword_idle"], 1.5, 1.0, 1.0, false],
	"fights, stoops and kneels with a foot on the floor": [["unarmed_guard", "slash_up", "kick_front", "shield_push", "block", "bow_draw", "bow_formal", "collect", "pick_fruit",
		"axe_chop", "draw_water", "kneel"], 1.5, 1.5, INF, false],
	"sits with the soles flat": [["sit", "sit_drink", "ual_sit", "clap_sit", "sit_answer"], 1.5, 1.0, 2.0, true]}
const LEFT_UP := ["sleep_toss"]
const DEEP := 3.0                          # cm: how deep a sole may get in any other clip,
const JUMPS := ["ual_sword_heavy"]         # but one that jumps from strike to strike, the leg half way between them for a frame
const WIDE := 7.0                          # cm: a sole, from side to side
# the captures of real people (cmu_*). While one is upright the foot that is lower, and the other where it is on the floor too, is not turned over
# to its side by more than LEANS degrees, nor more than OFF cm off the floor or in it, but for a quarter of the time in any one of them (they
# hop, jump and push off), and hardly in all; and no foot is ever turned further than WRUNG degrees from how it is at rest on its shin
const LEANS := 5.0
const OFF := 1.5
const WRUNG := 90.0
# in any other clip a sole within OFF of the floor, its hip this much of a leg over it (the figure does not lie), leans no further either, nor is it
# toes up while it moves less than this, cm from step to step (as it comes down on its heel it may). One that lies on its instep, or is stretched out
# on its heel, this many degrees toes up, stands on no sole; one of these clips taps its foot; and one leaves the floor for the game to lift it
const OVER_IT := 0.42
const STANDS := 0.6
const HEELED := 20.0
const FOR_LONG := 0.25          # and seconds of the clip: for this long at a time it does neither
const UPRIGHT := 0.55           # (the captures have people who get up off the floor, or roll over on it: either the hips are this far up, or the
const SHIN_UP := 0.75           # shin stands so upright, as one's who squats: else they lie, or are on all fours)
const TAPS := ["ual_arms_folded"]
const LEAPS := ["ual_jump"]
const SEVERAL_WAYS := ["jab_r", "counterstrike", "wave_big", "idle_15", "xp_stagger"]       # some that stand several ways in one clip
# and more who talk, cheer and fight: put right, they are held to what every clip is (_every)
const TOWNSFOLK := ["orate", "agree", "shout", "fist_pump", "cheer_rally", "cheer_hands_up", "dance_joyful"]
const FIGHTERS := ["jab_l", "punch_combo_1", "punch_combo_2", "punch_combo_3", "guard_block_1", "guard_block_2", "guard_block_3", "kick_roundhouse"]


# the clips that go down on a knee, or on both, and from when to when they rest on it, in seconds; those of them that work with a hand near the
# floor; and some that only crouch
const KNEES := {"axe_chop": [0.0, 1.5], "harvest": [0.0, 4.6], "pick_fruit": [1.9, 5.2], "kneel": [0.0, 0.4], "throw": [0.2, 3.0], "ual_plant": [0.8, 1.7],
	"ual_repair": [0.8, 4.1], "kneel_pray": [0.0, INF], "m2m_pray": [0.0, INF], "guari_captive_kneel_bound": [0.0, INF], "pilgrim_prostrate": [3.4, 4.0],
	"tent_peg_hammer": [0.0, INF], "sheep_shear": [0.0, INF], "voth_tufek_kneel_aim_fire": [1.1, 2.1]}      # (the shot rocks that knee up before)
const AT_THE_FLOOR := ["axe_chop", "harvest", "pick_fruit", "ual_repair"]
const CROUCHES := ["reload_kneel", "ual_crouch", "collect"]
const STRETCHED := ["ual_repair", "pilgrim_prostrate"]      # an arm reaches down as far as it goes there, and nothing is in both hands
const ON_HER_LEGS := ["clap_sit", "sit", "sit_drink", "ual_sit"]       # a seat made for a man lifts her, and what lies on a leg goes with it (sitter_feet_test)
const GRIP := 0.75                         # cm: by how much two hands may come to lie otherwise to each other
const KNEE := 1.5                          # cm: how far over the floor a knee that rests on it may be, or in it


func _keeps(r: Dictionary, to: Array) -> bool:
	return r["under"] <= to[1] and r["over"] <= to[2] and r["tilt"] <= to[3]


# those of KNEES that `fig` has: an older library has not the last of them
func _knees(fig: KCharFigure) -> Array:
	return KNEES.keys().filter(func(clip: String) -> bool: return fig.player.has_animation(clip))


func _kneels(r: Dictionary) -> bool:
	return r["least"] > -KNEE and r["most"] < KNEE and r["steps"] > 2


# `fig` through `clip`, from its second `from` `to` another, in cm for a figure of a man's size: how far the lower knee is over where it rests on
# the floor (its joint 4.3 cm up, less by 4 times the sine of its shin's slope, as the skin of both bodies and their trousers have it), at the
# least and the most, and how low a joint of a hand comes
func _on_knee(fig: KCharFigure, clip: String, from: float, to: float, by: Callable) -> Dictionary:
	var sk := fig.skeleton
	var up := func(b: String) -> float: return (sk.global_transform * sk.get_bone_global_pose(sk.find_bone(b)).origin).y * 100.0 / fig.size
	var least := INF
	var most := -INF
	var hand := INF
	var grip := PackedVector3Array()             # how the left hand lies to the right
	var steps := 0
	fig.play(clip)
	for i in ceili(6.0 / fig.cadence):           # (blended in: a giant takes longer)
		by.call(STEP)
	fig.player.seek(0.0, true)
	for i in int(minf(to, fig.player.get_animation(clip).length) / (STEP * fig.cadence)) - 1:
		by.call(STEP)
		grip.append((sk.get_bone_global_pose(sk.find_bone("LeftHand")).origin - sk.get_bone_global_pose(sk.find_bone("RightHand")).origin) * 100.0)
		if (i + 1) * STEP * fig.cadence < from:
			continue
		var low := INF
		for side: String in ["Left", "Right"]:
			var shin := sk.get_bone_global_pose(sk.find_bone(side + "Leg")).origin.distance_to(sk.get_bone_global_pose(sk.find_bone(side + "Foot")).origin) * 100.0
			low = minf(low, up.call(side + "Leg") - 4.3 + 4.0 * clampf((up.call(side + "Foot") - up.call(side + "Leg")) / shin, 0.0, 1.0))
			for b: String in ["Hand", "HandMiddle1", "HandMiddle2", "HandMiddle3"]:
				hand = minf(hand, up.call(side + b))
		least = minf(least, low)
		most = maxf(most, low)
		steps += 1
	return {"least": least, "most": most, "hand": hand, "grip": grip, "steps": steps}


# `fig` once through `clip`, in cm for a figure of a man's size: how deep in the floor a sole gets, how far off it both are at once, how
# far a sole is from lying flat, the lowest of each; how high the hips are, step by step; at how many steps a foot is to be on the floor, the
# figure upright, and at how many of these it is on its side, or not there; at how many one is on the floor, upright or not, and at how many
# of these on its edge, or standing with its toes up, and for how many seconds of the clip at a time; and how far a foot is turned on its shin,
# in degrees
func _on_floor(fig: KCharFigure, clip: String, by: Callable) -> Dictionary:
	var sk := fig.skeleton
	var soles := _soles(fig)
	var cm := 100.0 / fig.size
	var over := 0.0
	var tilt := 0.0
	var least := [INF, INF]
	var hips := PackedFloat32Array()
	var stood := 0
	var amiss := 0
	var trod := 0
	var edged := 0
	var since := [0, 0]
	var longest := 0
	var captured := clip.trim_prefix("came/").begins_with("cmu_")
	var was := [Vector3.INF, Vector3.INF]
	var wrung := 0.0
	var rest := KChar.fk(fig.skel, fig.morph["t"])
	var tall: float = (rest["P"][sk.find_bone("LeftUpLeg")] as Vector3).y * 100.0
	fig.play(clip)
	for i in ceili(fig._fade_s / (STEP * fig.cadence)) + 1:        # (blended in: up from the ground that takes longer)
		by.call(STEP)
	fig.player.seek(0.0, true)
	for i in int(fig.player.get_animation(clip).length / (STEP * fig.cadence)) - 1:
		by.call(STEP)
		var feet := []                           # of each foot: how high the sole is, how far over, how high its hip
		for side in 2:
			var y := []
			for p: Array in soles[side]:
				y.append((sk.global_transform * (sk.get_bone_global_pose(p[0]) * (p[1] as Vector3))).y * cm)
			var f := sk.find_bone(["LeftFoot", "RightFoot"][side])
			var turn := sk.get_bone_global_pose(f).basis.orthonormalized() * Basis((rest["R"][f] as Quaternion).inverse())
			least[side] = minf(least[side], y.min())
			tilt = maxf(tilt, maxf(absf(y[0] - y[1]), WIDE * absf(turn.x.y)))
			feet.append([y.min(), rad_to_deg(asin(clampf(absf(turn.x.y), 0.0, 1.0))),
				(sk.global_transform * sk.get_bone_global_pose(sk.find_bone(["LeftUpLeg", "RightUpLeg"][side])).origin).y * cm])
			var ankle := sk.get_bone_global_pose(f).origin * 100.0
			var toes_up := rad_to_deg(asin(clampf(turn.z.y, -1.0, 1.0)))
			var shin := sk.get_bone_global_pose(sk.get_bone_parent(f)).origin * 100.0 - ankle
			var hip_up: float = (feet[-1][2] - y.min()) / tall
			var on: bool = y.min() < OFF and hip_up > OVER_IT and (not captured or hip_up > UPRIGHT or shin.y > SHIN_UP * shin.length())
			on = on and turn.y.y > 0.0 and toes_up < HEELED
			var tilted: bool = on and (feet[-1][1] > LEANS or (toes_up > LEANS and ankle.distance_to(was[side]) < STANDS and not clip in TAPS))
			trod += int(on)
			edged += int(tilted)
			since[side] = since[side] + 1 if tilted else 0
			longest = maxi(longest, since[side])
			was[side] = ankle
			var on_shin := (rest["R"][sk.get_bone_parent(f)] as Quaternion).inverse() * (rest["R"][f] as Quaternion)
			wrung = maxf(wrung, rad_to_deg(on_shin.angle_to(sk.get_bone_pose_rotation(f))))
		feet.sort()
		var low: float = feet[0][0]
		var hip: float = feet[0][2]
		over = maxf(over, low)
		hips.append(sk.get_bone_global_pose(sk.find_bone("Hips")).origin.y * 100.0)
		if hip > 0.6 * tall and hip - low > 0.55 * tall and low < 15.0:      # (else it lies, kneels or is well off the floor)
			for foot: Array in feet:
				if foot == feet[0] or foot[0] < OFF:
					stood += 1
					amiss += 1 if foot[1] > LEANS or absf(foot[0]) > OFF else 0
	return {"under": maxf(0.0, -minf(least[0], least[1])), "over": over, "tilt": tilt, "least": least, "hips": hips, "stood": stood, "amiss": amiss,
		"trod": trod, "edged": edged, "longest": longest * STEP * fig.cadence, "wrung": wrung}


# of captures, each with what _on_floor found: how many of the steps at which a foot is to be on the floor are amiss, in which it is over a
# quarter (one that is thrown on its face within half a second, cmu_fall_face_cut, never stands), and in which a foot is back to front
func _amiss(went: Dictionary) -> Dictionary:
	var stood := 0
	var amiss := 0
	var out := []
	var wrung := []
	for clip: String in went:
		var r: Dictionary = went[clip]
		stood += r["stood"]
		amiss += r["amiss"]
		if r["stood"] >= 24 and r["amiss"] * 4 > r["stood"]:
			out.append("%s %d of %d" % [clip, r["amiss"], r["stood"]])
		if r["wrung"] > WRUNG:
			wrung.append("%s %.0f degrees" % [clip, r["wrung"]])
	return {"share": float(amiss) / maxi(1, stood), "stood": stood, "out": out, "wrung": wrung}


func _captured(what: String, went: Dictionary, least: int) -> void:
	var r := _amiss(went)
	ok(what, r["stood"] > least and r["share"] < 0.05 and (r["out"] as Array).is_empty(), "%d clips; amiss at %.1f of 100 steps, of %d%s" % [
		went.size(), 100.0 * r["share"], r["stood"], "" if (r["out"] as Array).is_empty() else "; " + ", ".join(PackedStringArray(r["out"]))])
	ok("... and no foot is turned back to front on its shin", (r["wrung"] as Array).is_empty(), ", ".join(PackedStringArray(r["wrung"])))


# the strikes and blocks cut from captures, which end in the guard
func _strikes(fig: KCharFigure) -> Array:
	return Array(fig.player.get_animation_list()).filter(func(clip: String) -> bool:
		var cut = fig.clip_data.get(clip, {}).get("mocap")
		return cut is Dictionary and cut.get("settle", "") == "unarmed_guard")


# those of `clips` as they came, before KCharFigure.clip_library puts them right, in a library of the figure's own
func _as_they_came(fig: KCharFigure, clips: Array) -> AnimationLibrary:
	var out := AnimationLibrary.new()
	var of := String(fig.kit.get("anims", fig.body))
	for path: String in ["%s/pieces/%s/anims.glb" % [DIR, of]] + Array(KCharFigure.clip_pack_paths(DIR, of)):
		var scene := KCharFigure._scene(path)
		var from: AnimationPlayer = scene.find_child("AnimationPlayer", true, false)
		for nm: String in clips:
			if from != null and from.has_animation(nm) and not out.has_animation(nm):
				out.add_animation(nm, fig._low_heel(nm, fig._cut_hold(nm, fig._retarget(from.get_animation(nm)))))
		scene.free()
	return out


# a fighter on a body of its own (a raider, a town's guard, a gladiator), at `z` on the line it goes along; dressed before it is put on
# its holder, as the arenas do it
func _fighter(on: Node, sex: String, who: String, z: float) -> KFightBody:
	var fig := KratorSimCrowd.create_cached_figure("mpfb_" + sex)
	fig.apply(KChar.blank(fig.kit))
	var holder := Node3D.new()
	on.add_child(holder)
	holder.position.z = z
	holder.add_child(fig)
	var b := KFightBody.new().take(holder, fig, who, func(_x: float, _z: float) -> float: return 0.0)
	on.add_child(b)
	return b


# down the line, by a point every metre
func _road() -> Array:
	return range(1, 30).map(func(k: int) -> Vector3: return Vector3(0, 0, k))


# a fight, with one foe in it who stands where he is, `far` metres down the line
func _fight(sex: String, far: float) -> Node:
	var c := PartyCombat.new()
	root.add_child(c)
	c.setup(null, false)
	var foe := _fighter(c, sex, "the foe", far)
	foe.manual = true
	c.add_body(foe, "foe", 1.0, SKILLS)
	return c


# sent at the foe `far` off, its own head walking it, for `secs` after the first half second. `with`: what it goes under (its record in the fight)
func _closes_in(sex: String, far: float, secs: float, with := Callable()) -> Dictionary:
	var c := _fight(sex, far)
	var b := _fighter(c, sex, "a fighter", 0.0)
	var f: Dictionary = c.add_body(b, "party", 1.0, SKILLS)
	c.order_attack([b], (c.foes as Array)[0])
	if with.is_valid():
		with.call(f)
	var r := _walk(b.fig, func() -> void:
		c.step(DT)
		_engine([c.director]), secs)
	c.free()
	return r


# two who run at each other and fight, for `secs`: how many blows land, how far a clip was at most from where it strikes when its blow
# landed (seconds of the clip), and every clip they were in
func _blows(secs: float) -> Dictionary:
	var c := PartyCombat.new()
	root.add_child(c)
	c.setup(null, false)
	c.add_body(_fighter(c, "male", "one", 0.0), "party", 1.0, SKILLS)
	c.add_body(_fighter(c, "female", "the other", 11.0), "foe", 1.0, SKILLS)
	var out := {"off": 0.0, "blows": 0, "gaits": {}}
	(c.director as KCombatDirector).exchange_contact.connect(func(ex: Dictionary, _report: Dictionary) -> void:
		var by := ex["attacker"] as KCombatBrain
		var link: Dictionary = ex["link"]
		if by.figure._clip != by.resolve_clip(String(link.get("clip", link["attack"]))):
			return                               # (parried, he is already reeling)
		out["blows"] += 1
		# (a swing with a long lead-in is begun further in, so that it arrives as its hit counts: KCombatLinks.LANDS)
		var hit := float(link["hit_t"])
		var at := KCombatLinks.starts_at(by.figure._clip, hit, by.figure.cadence) + hit * by.figure.cadence
		out["off"] = maxf(out["off"], absf(by.figure.player.current_animation_position - at)))
	for i in int(secs / DT):
		c.step(DT)
		_engine([c.director])
		for f: Dictionary in c.fighters:
			out["gaits"][(f["brain"] as KCombatBrain).figure._clip] = true
	c.free()
	return out


# `speed`: what it was to go at, where that is one number (a member's is its athletics', and a road's corners cost a part of a step)
func _holds_road(what: String, r: Dictionary, clip: String, speed := NAN) -> void:
	ok("%s at %.1f m/s: the foot that bears holds" % [what, r["speed"]], r["steps"] >= 2 and r["drift"] <= HELD, _said(r))
	ok("... in one gait" + ("" if is_nan(speed) else ", at the speed it was sent at"), r["clips"] == [clip] and (is_nan(speed) or absf(r["speed"] - speed) < 0.1),
		", ".join(PackedStringArray(r["clips"])) + ("" if is_nan(speed) else "; %.2f m/s of %.2f" % [r["speed"], speed]))


func _fighters(sex: String) -> void:
	var who := "a man" if sex == "male" else "a woman"
	var walk := KFightBody.WALK
	var run := KFightBody.RUN
	# no fight on: sent somewhere, sent again each frame as a chase is, or by a road of many short legs
	for way: Array in [["walks", 5.0, 2.6, "walk", walk], ["runs", 20.0, 1.2, "run", run], ["runs a road with a corner every metre", 0.0, 1.2, "run", NAN]]:
		var on := Node3D.new()
		root.add_child(on)
		var b := _fighter(on, sex, "a fighter", 0.0)
		var far: float = way[1]
		b.go_to(_road())
		_holds_road("%s who fights, no fight on, %s" % [who, way[0]], _walk(b.fig, func() -> void:
			if far > 0.0:
				b.go_to([b.position + Vector3(0, 0, far)])
			b.step(DT), way[2]), way[3], way[4])
		on.free()
	# in one, his own head walking him: from afar he runs, and from RUN_OVER in he walks
	_holds_road("%s in a fight runs at a foe" % who, _closes_in(sex, 40.0, 1.2), "run", run)
	_holds_road("%s in a fight walks up to a foe" % who, _closes_in(sex, 8.0, 2.4), "walk", walk)
	_holds_road("%s behind a guard comes on" % who, _closes_in(sex, 40.0, 1.6, func(f: Dictionary) -> void:
		(f["brain"] as KCombatBrain).set_stance(KCombatBrain.Stance.GUARD)), "walk" if sex == "male" else "run", run * 0.6)
	# (a clock of his own, half as fast again: his blows and his breath go by it, his legs by the ground)
	_holds_road("%s overclocked runs at a foe" % who, _closes_in(sex, 40.0, 1.2, func(f: Dictionary) -> void:
		(f["stats"] as KCombatStats).status.apply("overclocked", 1.0)), "run", run)
	# in one, a member of the party walked by hand
	for way: Array in [["walked", KGamePace.WALK_MPS, "walk", 2.6], ["run", float(KGamePace.RUN["base"]), "run", 1.2]]:
		var c := _fight(sex, 200.0)
		var m := KPartyMember.new()
		c.add_child(m)
		m.setup({"id": "feet", "culture": "iziz", "gender": sex}, Callable())
		m.manual = true
		c.enlist(m, "party", 1.0, SKILLS)
		var v: float = way[1]
		_holds_road("%s of the party in a fight, %s by hand," % [who, way[0]], _walk(m.fig, func() -> void:
			m.step(DT, Vector3(0, 0, v))
			c.step(DT)
			_engine([c.director]), way[3]), way[2])
		c.free()


func _run() -> void:
	await process_frame
	for who: Array in WHO:
		if not FileAccess.file_exists("%s/pieces/mpfb_%s/base.glb" % [DIR, who[1]]):
			print("     %s: the body's pieces are not in this checkout" % who[0])
			continue
		walked += 1
		var body := Node3D.new()
		root.add_child(body)
		var rig := PlayerAvatar.attach_to_walker(body, 0.0, null)
		if who[1] == "giant":
			if rig.fig != null:
				rig.remove_child(rig.fig)
				rig.fig.queue_free()
			rig.fig = _giant()
			rig.add_child(rig.fig)
		else:
			rig.reload_from_preset({"id": "feet", "culture": "iziz", "gender": who[1], "morph": who[2]})
		for p: Array in PACES:
			if not who[3] and not p[0] in [1.5, 6.0, 11.8]:
				continue
			var v: float = p[0]
			var step := func() -> void:
				body.position.z += v * DT
				rig.sync_walker(DT, true, false, Vector3(0, 0, v), PI, p[1])
			var r := _walk(rig.fig, step, (2.6 if v < 3.0 else 1.2) * rig.fig.size)
			var said := _said(r)
			if float(p[3]) <= 0.0:
				print("     %s at %.1f m/s, %s: %s" % [who[0], p[0], p[2], said])
			else:
				ok("%s at %.1f m/s, %s: the foot that bears holds" % [who[0], p[0], p[2]], r["steps"] >= 2 and r["drift"] <= float(p[3]) * rig.fig.size, said)
			if p[0] == 1.5:
				_treads(who[0], r["tread"])
			if p[0] == 6.0:
				ok("... and nothing stands still in the stride", r["still"] > 0.5, "the least a limb turns from frame to frame: %.2f degrees" % r["still"])
				ok("... nor is a heel thrown up through a coat's tail", r["over"] < 10.0, "the shin comes to %.0f degrees over level" % r["over"])
		body.queue_free()
	for g: String in ["male", "female"]:
		if not FileAccess.file_exists("%s/pieces/mpfb_%s/base.glb" % [DIR, g]):
			continue
		var m := KPartyMember.new()
		root.add_child(m)
		m.setup({"id": "feet", "culture": "iziz", "gender": g}, Callable())
		m.manual = true
		for p: Array in party:
			m.sneaking = p[1]
			var v: float = p[0]
			var r := _walk(m.fig, func() -> void: m.step(DT, Vector3(0, 0, v)), 2.6 if v < 3.0 else 1.2)
			ok("a %s of the party %s at %.1f m/s: the foot that bears holds" % ["man" if g == "male" else "woman", p[2], r["speed"]],
				r["steps"] >= 2 and r["drift"] <= float(p[3]) and r["speed"] > 0.5, _said(r))
		# (sent along a road of short legs: a corner is no stop)
		m.manual = false
		m.sneaking = false
		m.position = Vector3.ZERO
		m.go_to(_road())
		_holds_road("a %s of the party runs a road with a corner every metre" % ("man" if g == "male" else "woman"), _walk(m.fig, func() -> void: m.step(DT), 1.2), "run")
		m.queue_free()
		_fighters(g)
	for who: Array in WHO:
		if (who[2] as Dictionary).is_empty() and FileAccess.file_exists("%s/pieces/mpfb_%s/base.glb" % [DIR, who[1]]):
			_clips(who[0], who[1])
	if walked > 0 and FileAccess.file_exists("%s/pieces/mpfb_female/base.glb" % DIR):
		var b := _blows(12.0)
		ok("a blow lands as its clip strikes, whatever pace the legs were given before it", b["blows"] >= 4 and b["off"] < 2.5 * DT and (b["gaits"] as Dictionary).has("run"),
			"%d blows, the furthest %.3f s of its clip off; %s" % [b["blows"], b["off"], ", ".join(PackedStringArray((b["gaits"] as Dictionary).keys()))])
	ok("a body was there to walk", walked > 0)
	print("walker_feet_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
