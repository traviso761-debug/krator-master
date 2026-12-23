extends SceneTree
# The player's feet hold the ground (krator/character/kchar_stride.gd; WalkerAvatarRig.sync_walker, and KPartyMember.step for the
# party): the figure is walked over a plane, and how far the foot that bears it moves over that plane is measured, step by step,
# on the skeleton as posed.
#   python tools/harness.py lock --lane auto --stall 60 --desc feet -- godot --headless --path godot --script res://tests/character/walker_feet_test.gd
# Needs a body's pieces (data/characters/pieces/mpfb_male, mpfb_female, mpfb_giant); a body that is not there is skipped, and none at all fails.
const PlayerAvatar := preload("res://krator/player_avatar.gd")
const KPartyMember := preload("res://krator/party/kparty_member.gd")
const DIR := "res://data/characters"
const DT := 1.0 / 60.0
const ON_FLOOR := 0.02                     # metres over the lowest the feet go
const HELD := 7.0                          # cm a step the foot that bears may drift, end to end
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


# the soles' points as each foot and its toes carry them: under the heel, under the ball, the end of the toes
func _soles(fig: KCharFigure) -> Array:
	var sk := fig.skeleton
	var out := []
	for side: String in ["Left", "Right"]:
		var f := sk.find_bone(side + "Foot")
		var t := sk.find_bone(side + "ToeBase")
		var fr := sk.get_bone_global_rest(f)
		var tr := sk.get_bone_global_rest(t)
		out.append([[f, fr.affine_inverse() * Vector3(fr.origin.x, 0, fr.origin.z - 0.045)], [f, fr.affine_inverse() * Vector3(tr.origin.x, 0, tr.origin.z)],
			[t, tr.affine_inverse() * Vector3(tr.origin.x, 0, tr.origin.z + 0.055)]])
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
		"speed": (fig.global_position.z - from) / secs_on}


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
	ok("a body was there to walk", walked > 0)
	print("walker_feet_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
