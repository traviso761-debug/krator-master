extends SceneTree
# The player's feet hold the ground (krator/character/kchar_stride.gd; WalkerAvatarRig.sync_walker, and KPartyMember.step for the
# party): the figure is walked over a plane, and how far the foot that bears it moves over that plane is measured, step by step,
# on the skeleton as posed. And how each step treads (krator/character/kchar_tread.gd): on the heel, flat, and off the toes. The
# people of a town (KratorSimCrowd's figures) and the clips the walker does not play are held to the same.
#   python tools/harness.py lock --lane auto --stall 60 --desc feet -- godot --headless --path godot --script res://tests/character/walker_feet_test.gd
# Needs a body's pieces (data/characters/pieces/mpfb_male, mpfb_female, mpfb_giant); a body that is not there is skipped, and none at all fails.
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KPartyMember := preload("res://krator/party/kparty_member.gd")
const KCharStride := preload("res://krator/character/kchar_stride.gd")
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
func _soles(fig: KCharFigure) -> Array:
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


# `step`ped for `secs` after half a second to settle into it: each step's drift, the clips, the speed it went at, and how far
# over level a shin comes (at 54 degrees, as the run had it, the heel went up through the tail of a long coat)
func _walk(fig: KCharFigure, step: Callable, secs: float) -> Dictionary:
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
	for side in 2:
		var sum := Vector3.ZERO
		var gone := 0.0
		var n := 0
		var whole := false                       # (a step already begun when the count did is left out)
		for i in at.size() - 1:
			var on: int = side * 3
			for k in [side * 3 + 1, side * 3 + 2]:
				if (at[i][k] as Vector3).y < (at[i][on] as Vector3).y:
					on = k
			if (at[i][on] as Vector3).y < low + ON_FLOOR * fig.size:
				var go := ((at[i + 1][on] as Vector3) - (at[i][on] as Vector3)) * Vector3(1, 0, 1)
				sum += go
				gone += go.length()
				n += 1
			else:
				if n > 2 and whole:
					drift.append(sum.length() * 100.0)
					path += gone * 100.0
				sum = Vector3.ZERO
				gone = 0.0
				n = 0
				whole = true
	var mean := 0.0
	for d: float in drift:
		mean += d / drift.size()
	return {"drift": mean, "path": path / maxf(1.0, drift.size()), "steps": drift.size(), "clips": clips.keys(), "still": turned, "over": over,
		"speed": (fig.global_position.z - from) / secs_on, "tread": _tread(at, low, fig.size, (fig.global_position.z - from) / secs_on)}


# how the whole steps among `at` tread, in cm for a figure of a man's size: the bearing foot's heel over the floor (y = 0) through the
# middle half of its step, on average and at the most; the lowest of its sole there; how much lower than the ball the heel is as the
# foot comes down; and how high the heel is as the toes leave. A foot bears while it is near the floor and stands on the ground: a
# load is carried with short slow steps (walk_carry), the other foot going through as low
func _tread(at: Array, low: float, size: float, speed: float) -> Dictionary:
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


# a figure's steps held to a walk's: down on the heel, the sole on the floor through the middle of the step, off the toes
func _treads(who: String, t: Dictionary, up := HEEL_UP) -> void:
	ok("%s: lands on the heel, stands flat, goes off the toes" % who,
		t["steps"] >= 2 and t["heel"] <= HEEL_ON and t["most"] <= up and t["under"] <= UNDER and t["lands"] > 0.5 and t["leaves"] > 5.0, _trod(t))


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
# step and a crouch's bent knee take it up sooner), whether a town's crowd walks so]
const CLIPS := [["walk", HEEL_UP, true], ["walk_sack", HEEL_UP, false], ["walk_carry", HEEL_UP, true], ["walk_laden", HEEL_UP, true], ["walk_formal", 3.5, false], ["crouch_walk", 5.5, false]]


# `fig` in `clip` through some steps of it, carried over the ground at the clip's own speed
func _tread_of(fig: KCharFigure, clip: String, by: Callable) -> Dictionary:
	var own: float = KCharStride.new(fig)._own(clip)[0]
	fig.play(clip)
	var step := func() -> void:
		fig.position.z += own * DT
		by.call()
	return _walk(fig, step, clampf(fig.player.current_animation_length + 0.8, 2.6, 7.3) / fig.cadence)["tread"]


# a figure by hand in the clips the walker above does not play, and the same people as a town's crowd makes and steps them
func _clips(who: String, body: String) -> void:
	var fig := KCharFigure.new()
	fig.load_body(DIR, "mpfb_" + body)
	fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
	var town := KratorSimCrowd.create_cached_figure("mpfb_" + body)
	for f: KCharFigure in [fig, town]:
		root.add_child(f)
		f.apply(KChar.blank(f.kit))
		var step := (func() -> void: f._process(DT)) if f == fig else (func() -> void: f.step_crowd_lod(DT))
		var what := who if f == fig else who + " of a town's crowd"
		for c: Array in CLIPS:
			if f == fig or c[2]:
				_treads("%s in %s" % [what, c[0]], _tread_of(f, c[0], step), c[1])
		var out := []
		for clip: String in ["idle_3", "idle_4", "idle_5", "idle_6", "idle_11", "idle_13"]:
			f.play(clip)
			var s := _stands(f, step)
			if s[0] < -1.5 or s[1] > 1.5:
				out.append("%s: %.1f to %.1f" % [clip, s[0], s[1]])
		ok("%s stands on the floor, not in it" % what, out.is_empty(), "the balls of the feet, in cm; " + ("all within 1.5" if out.is_empty() else ", ".join(PackedStringArray(out))))
		if f == fig and body != "giant":         # and a child, on legs six tenths as long (a crowd's figures are none of them morphed)
			var small := KChar.blank(f.kit)
			small["age"] = 7.0
			f.apply(small)
			_treads("%s, seven years old, in walk" % what, _tread_of(f, "walk", step))
			f.apply(KChar.blank(f.kit))
	# the measure has teeth: the walk as it came, before KCharFigure.clip_library puts it right, is up on its toes
	var glb := KCharFigure._scene("%s/pieces/%s/anims.glb" % [DIR, fig.kit.get("anims", fig.body)])
	var came := AnimationLibrary.new()
	came.add_animation("walk", fig._retarget((glb.find_child("AnimationPlayer", true, false) as AnimationPlayer).get_animation("walk")))
	glb.free()
	fig.player.add_animation_library("came", came)
	var t := _tread_of(fig, "came/walk", func() -> void: fig._process(DT))
	ok("%s in the walk as it came is found on tiptoe" % who, t["heel"] > 4.0, _trod(t))
	fig.queue_free()
	town.queue_free()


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
		m.queue_free()
	for who: Array in WHO:
		if (who[2] as Dictionary).is_empty() and FileAccess.file_exists("%s/pieces/mpfb_%s/base.glb" % [DIR, who[1]]):
			_clips(who[0], who[1])
	ok("a body was there to walk", walked > 0)
	print("walker_feet_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
