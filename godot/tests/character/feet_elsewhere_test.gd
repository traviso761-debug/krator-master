extends "res://tests/character/walker_feet_test.gd"
# The feet where KCharTread does not reach, which puts a body's clips right as they are loaded (walker_feet_test.gd has those): the clips
# character_lab.gd makes of a few poses for every fighter (krator/character/kchar_planted.gd), the quarter second in which one clip gives way to
# the next (KCharFigure._on_soles), and a figure that is one model with bones and clips of its own, Phil (krator/character/kchar_own_clips.gd).
#   python tools/harness.py lock --lane auto --stall 60 --desc feet -- godot --headless --path godot --script res://tests/character/feet_elsewhere_test.gd
# Needs a body's pieces (data/characters/pieces/mpfb_male, mpfb_female, mpfb_giant); a body that is not there is skipped, and none at all fails. So is
# Phil, whose model is in Git LFS.
const Lab := preload("res://character_lab.gd")
const FRAME := 1.0 / 60.0
const PHIL := "res://data/characters/heroes/phil.glb"
# the fighters' clips, and what stands through them: [foot, from, to], in seconds
const FIGHTS := {
	"spear_guard_low": [["Left", 0.0, 9.0], ["Right", 0.0, 9.0]],
	"spear_parry_2h": [["Left", 0.0, 9.0], ["Right", 0.0, 9.0]],
	"spear_thrust_low": [["Left", 0.0, 0.18], ["Left", 0.38, 0.58], ["Right", 0.0, 9.0]],
	"spear_quick_jab": [["Left", 0.0, 0.10], ["Left", 0.25, 0.34], ["Right", 0.0, 9.0]],
	"leg_sweep_true": [["Left", 0.15, 0.66]]}
const FALLS := "knock_down"
# one clip after another: a stand, a stoop, a kneel, blows, a walk, a seat; and three of which the last begins before the second is fully on
const TURNS := [["idle_4", "gun_shot"], ["gun_shot", "idle_4"], ["idle_4", "axe_chop"], ["axe_chop", "idle_4"], ["idle_4", "kneel"], ["kneel", "idle_4"],
	["idle_4", "throw"], ["idle_4", "m2m_sword_attack"], ["m2m_sword_attack", "idle_4"], ["idle_4", "walk"], ["walk", "idle_4"], ["walk", "pick_up"],
	["idle_4", "sit"], ["unarmed_guard", "slash_up"], ["idle_4", "leg_sweep_true"], ["idle_4", "axe_chop", "gun_shot"], ["walk", "punch_combo_1", "kneel"]]
const FLAT := 1.5                # cm for a figure of a man's size: a foot that stands is on the floor, and none is further in it,
const LEVEL := 5.0               # nor turned from lying flat by so many degrees, but for a heel that is up,
const STAYS := 1.5               # and it keeps its place
const SPRINGS := 3.0             # cm: so far both feet may be off the floor, as he springs up from the sweep
const DIPS := 1.5                # cm: no sole goes further into the floor as clips change,
const TILTS := 5.0               # nor does one on it lean further, in degrees, unless one of the clips has it do so,
const JOLTS := 9.0               # and no knee or foot starts, or stops, by more than this from one frame to the next (cm)
const HOLLOW := ["swim", "climb"]          # groups of clips without a floor


# where a foot is, in cm for a figure of a man's size: under heel, ball and toes' end; how far it leans; how far its nose is up
func _foot(fig: KCharFigure, soles: Array, rest: Dictionary, side: int) -> Dictionary:
	var sk := fig.skeleton
	var out := []
	for p: Array in soles[side]:
		out.append((sk.global_transform * (sk.get_bone_global_pose(p[0]) * (p[1] as Vector3))) * 100.0 / fig.size)
	var f := sk.find_bone(["LeftFoot", "RightFoot"][side])
	var turn := sk.get_bone_global_pose(f).basis.orthonormalized() * Basis((rest["R"][f] as Quaternion).inverse())
	return {"heel": out[0], "ball": out[1], "toes": out[2], "low": minf(out[0].y, out[1].y), "lean": absf(rad_to_deg(asin(clampf(turn.x.y, -1.0, 1.0)))),
		"nose": rad_to_deg(asin(clampf(turn.z.y, -1.0, 1.0))), "up": turn.y.y,
		"ankle": sk.get_bone_global_pose(f).origin * 100.0, "knee": sk.get_bone_global_pose(sk.get_bone_parent(f)).origin * 100.0}


func _figure(body: String, crowd: bool) -> KCharFigure:
	var fig: KCharFigure
	if crowd:
		fig = KratorSimCrowd.create_cached_figure("mpfb_" + body)
	else:
		fig = KCharFigure.new()
		fig.load_body(DIR, "mpfb_" + body)
		fig.ready.connect(fig.set_process.bind(false), CONNECT_ONE_SHOT)
	root.add_child(fig)
	fig.apply(KChar.blank(fig.kit))
	Lab._install_combat_clips_on(fig)
	return fig


# the clips made for the fighters
func _fights(who: String, fig: KCharFigure, by: Callable) -> void:
	var soles := _soles(fig)
	var rest := KChar.fk(fig.skel, fig.morph["t"])
	var off := []
	var untaught := []
	for clip: String in FIGHTS.keys() + [FALLS]:
		if not fig.player.has_animation(clip):
			off.append("no " + clip)
			continue
		var a := fig.player.get_animation(clip)
		for b: String in ["LeftShoulder", "RightShoulder"]:
			if a.find_track(NodePath("Skeleton3D:" + b), Animation.TYPE_ROTATION_3D) < 0:
				untaught.append("%s's %s" % [clip, b])
		if clip == FALLS:
			continue
		fig.play(clip)
		for i in 30:
			by.call(FRAME)
		fig.player.seek(0.0, true)
		var from := {}
		var r := {"in the floor by": 0.0, "over it, both feet": 0.0, "stands off it by": 0.0, "leans": 0.0, "toes up": 0.0, "slides": 0.0}
		for i in int(a.length / (FRAME * fig.cadence)) - 1:
			by.call(FRAME)
			var t := fig.player.current_animation_position
			var feet := [_foot(fig, soles, rest, 0), _foot(fig, soles, rest, 1)]
			r["in the floor by"] = maxf(r["in the floor by"], -minf(feet[0]["low"], feet[1]["low"]))
			r["over it, both feet"] = maxf(r["over it, both feet"], minf(feet[0]["low"], feet[1]["low"]))
			for s in (FIGHTS[clip] as Array).size():
				var on: Array = FIGHTS[clip][s]
				if t < float(on[1]) + 0.02 or t > float(on[2]) - 0.02:
					continue
				var foot: Dictionary = feet[0 if on[0] == "Left" else 1]
				if not from.has(s):
					from[s] = foot["ball"]
				r["stands off it by"] = maxf(r["stands off it by"], absf(foot["low"]))
				r["leans"] = maxf(r["leans"], foot["lean"])
				r["toes up"] = maxf(r["toes up"], foot["nose"])
				r["slides"] = maxf(r["slides"], Vector2(foot["ball"].x - from[s].x, foot["ball"].z - from[s].z).length())
		for what: String in r:
			if r[what] > (LEVEL if what in ["leans", "toes up"] else STAYS if what == "slides" else SPRINGS if what.begins_with("over") else FLAT):
				off.append("%s %s %.1f" % [clip, what, r[what]])
	ok("%s fights with the feet flat on the floor, each in its place while it stands, in the clips made here" % who, off.is_empty(), "%d clips%s" % [FIGHTS.size(), "" if off.is_empty() else "; " + ", ".join(PackedStringArray(off))])
	ok("... which say how the collar bones are turned", untaught.is_empty(), ", ".join(PackedStringArray(untaught)))
	# knocked down, he ends on the floor, not over it: the hips' joint is some 12 cm up on a man's body that lies on its back
	fig.play(FALLS)
	for i in 30:
		by.call(FRAME)
	fig.player.seek(fig.player.get_animation(FALLS).length - 0.05, true)
	for i in 2:
		by.call(0.001)
	var up := {}
	for b: String in ["Hips", "Spine2", "Head", "LeftLeg", "RightLeg", "LeftHand", "RightHand", "LeftFoot", "RightFoot"]:
		up[b] = (fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone(b))).origin.y * 100.0 / fig.size
	var hangs := up.keys().filter(func(b: String) -> bool: return up[b] > (15.0 if b == "Hips" else 24.0) or up[b] < 0.0)
	ok("... and lies on the floor once knocked down", hangs.is_empty(), ", ".join(PackedStringArray(up.keys().map(func(b: String) -> String: return "%s %.0f cm" % [b, up[b]]))))


# `fig` goes from one clip to the next: the worst of the frames in which they are mixed
func _turn_over(fig: KCharFigure, by: Callable, soles: Array, rest: Dictionary, clips: Array) -> Dictionary:
	var step := func() -> Array:
		by.call(FRAME)
		return [_foot(fig, soles, rest, 0), _foot(fig, soles, rest, 1)]
	fig.play(clips[0])
	for i in 24:
		by.call(FRAME * 2.0)
	for i in clips.size() - 2:                   # (the next before this one is fully on)
		fig.play(clips[i + 1])
		for k in 6:
			by.call(FRAME)
	var now := [step.call(), step.call()]
	var n := int(0.25 / (FRAME * fig.cadence))
	fig.play(clips[-1])
	for i in n:
		now.append(step.call())
	# how far each foot leans in the clips themselves
	for i in 6:
		by.call(FRAME)
	fig.player.seek(0.0, true)
	var own := [now[1][0]["lean"], now[1][1]["lean"]]
	for i in n:
		var foot: Array = step.call()
		for side in 2:
			own[side] = maxf(own[side], foot[side]["lean"])
	var out := {"in": 0.0, "leans": 0.0, "jolts": 0.0}
	for i in range(2, now.size()):
		for side in 2:
			var foot: Dictionary = now[i][side]
			out["in"] = maxf(out["in"], -foot["low"])
			if foot["low"] < FLAT and foot["up"] > 0.5 and foot["lean"] > own[side] + 1.0:
				out["leans"] = maxf(out["leans"], foot["lean"])
			# (the player itself starts anew where a third clip breaks in)
			if i > 3 or clips.size() == 2:
				for what: String in ["ankle", "knee"]:
					out["jolts"] = maxf(out["jolts"], ((foot[what] as Vector3) - (now[i - 1][side][what] as Vector3) * 2.0 + (now[i - 2][side][what] as Vector3)).length() / fig.size)
	return out


func _changes(who: String, fig: KCharFigure, by: Callable) -> void:
	var soles := _soles(fig)
	var rest := KChar.fk(fig.skel, fig.morph["t"])
	var off := []
	var n := 0
	var most := {"in": 0.0, "leans": 0.0, "jolts": 0.0}
	for clips: Array in TURNS:
		if not clips.all(func(c: String) -> bool: return fig.player.has_animation(c)):
			continue
		n += 1
		var r := _turn_over(fig, by, soles, rest, clips)
		for what: String in most:
			most[what] = maxf(most[what], r[what])
		if r["in"] > DIPS or r["leans"] > TILTS or r["jolts"] > JOLTS:
			off.append("%s %.1f cm in it, leans %.0f, starts by %.1f cm" % [" > ".join(PackedStringArray(clips)), r["in"], r["leans"], r["jolts"]])
	ok("%s keeps the feet on the floor and level while one clip gives way to another, with no start" % who, n > 10 and off.is_empty(),
		"%d changes; at the most %.1f cm in it, %.0f degrees, %.1f cm%s" % [n, most["in"], most["leans"], most["jolts"], "" if off.is_empty() else "; " + ", ".join(PackedStringArray(off))])


# from a stand into every clip there is
func _every_change(who: String, fig: KCharFigure, by: Callable) -> void:
	var soles := _soles(fig)
	var rest := KChar.fk(fig.skel, fig.morph["t"])
	var off := []
	var leant := []
	var n := 0
	for clip: String in fig.player.get_animation_list():
		if clip == "idle_4" or clip.contains("/") or (fig.clip_data.get(clip, {}) as Dictionary).get("group") in HOLLOW:
			continue
		n += 1
		var r := _turn_over(fig, by, soles, rest, ["idle_4", clip])
		if r["in"] > DEEP:
			off.append("%s %.1f cm" % [clip, r["in"]])
		if r["leans"] > TILTS:
			leant.append("%s %.0f degrees" % [clip, r["leans"]])
	ok("%s goes from a stand into any clip with no sole deep in the floor" % who, n > 300 and off.is_empty(), "%d clips%s" % [n, "" if off.is_empty() else "; %d: " % off.size() + ", ".join(PackedStringArray(off))])
	ok("... nor on the edge of a foot", leant.is_empty(), ", ".join(PackedStringArray(leant)))


# Phil: on his own bones, under heel, ball and toes' end, and to either side of the ball
func _phil() -> void:
	var h: Node3D = KratorSimCrowd.HeroGlbFigure.make_from_glb(PHIL, 1.0)
	root.add_child(h)
	h.set_process(false)
	var sk: Skeleton3D = h.skeleton
	var sides := []
	for side: String in ["Left", "Right"]:
		var f := sk.find_bone("mixamorig_%sFoot" % side)
		var t := sk.find_bone("mixamorig_%sToeBase" % side)
		var foot := sk.get_bone_global_rest(f)
		var toes := sk.get_bone_global_rest(t)
		var under := foot.origin * Vector3(1.0, 0.0, 1.0)
		var ball := toes.origin * Vector3(1.0, 0.0, 1.0)
		var ahead := (ball - under).normalized()
		var points := [[f, foot, under - ahead * 0.045], [f, foot, ball], [t, toes, ball + ahead * 0.055]]
		sides.append([points.map(func(p: Array) -> Array: return [p[0], (p[1] as Transform3D).affine_inverse() * (p[2] as Vector3)]),
			foot.basis.inverse() * ahead.cross(Vector3.UP), foot.basis.inverse() * ahead, f])
	var feet := func() -> Array:
		return sides.map(func(s: Array) -> Dictionary:
			var y: Array = (s[0] as Array).map(func(p: Array) -> float: return (sk.get_bone_global_pose(p[0]) * (p[1] as Vector3)).y * 100.0)
			var turn := sk.get_bone_global_pose(s[3]).basis
			return {"low": minf(y[0], y[1]), "deep": y.min(), "high": maxf(y[0], y[1]), "lean": absf(rad_to_deg(asin(clampf((turn * (s[1] as Vector3)).y, -1.0, 1.0)))),
				"nose": rad_to_deg(asin(clampf((turn * (s[2] as Vector3)).y, -1.0, 1.0)))})
	var off := []
	var clips := Array(h.player.get_animation_list())
	for clip: String in clips.filter(func(c: String) -> bool: return c.begins_with("idle")):
		h.player.stop()
		h.play(clip)
		for i in int(h.player.get_animation(clip).length / STEP):
			h.step_crowd_lod(STEP)
			for foot: Dictionary in feet.call():
				if foot["low"] < -FLAT or foot["high"] > FLAT or foot["lean"] > LEVEL or absf(foot["nose"]) > LEVEL:
					off.append("%s at %.2f s: %.1f to %.1f cm, leans %.0f, nose up %.0f" % [clip, i * STEP, foot["low"], foot["high"], foot["lean"], foot["nose"]])
					break
	ok("Phil stands with both boots flat on the floor", clips.size() > 5 and off.is_empty(), "" if off.is_empty() else "%d moments, as " % off.size() + ", ".join(PackedStringArray(off.slice(0, 4))))
	h.player.stop()
	h.play("walk")
	var high := 0.0
	var deep := 0.0
	var flat := 0
	for i in 124:
		h.step_crowd_lod(FRAME)
		var two: Array = feet.call()
		high = maxf(high, minf(two[0]["low"], two[1]["low"]))
		deep = maxf(deep, -minf(two[0]["low"], two[1]["low"]))
		flat += int(two.any(func(foot: Dictionary) -> bool: return foot["low"] > -FLAT and foot["high"] < FLAT))
	ok("... walks on it", high < FLAT and deep < FLAT and flat > 60, "off it by %.1f cm at the most, in it by %.1f, with a boot flat on it in %d of 124 frames" % [high, deep, flat])
	var worst := 0.0
	var what := ""
	for from: String in clips:
		for to: String in clips:
			if from != to:
				h.player.stop()
				h.play(from)
				for i in 40:
					h.step_crowd_lod(FRAME)
				h.play(to)
				for i in 12:
					h.step_crowd_lod(FRAME)
					for foot: Dictionary in feet.call():
						if -foot["deep"] > worst:
							worst = -foot["deep"]
							what = "%s > %s" % [from, to]
	ok("... and has none deep in it while one clip gives way to another", worst < 2.0, "%.1f cm, %s" % [worst, what])
	h.queue_free()


func _run() -> void:
	await process_frame
	for who: Array in [["a man", "male"], ["a woman", "female"], ["a giant", "giant"]]:
		if not FileAccess.file_exists("%s/pieces/mpfb_%s/base.glb" % [DIR, who[1]]):
			print("     %s: the body's pieces are not in this checkout" % who[0])
			continue
		walked += 1
		var fig := _figure(who[1], false)
		var by := func(dt: float) -> void: fig._process(dt)
		_fights(who[0], fig, by)
		_changes(who[0], fig, by)
		fig.queue_free()
		if who[1] != "giant":
			var town := _figure(who[1], true)
			var step := func(dt: float) -> void: town.step_crowd_lod(dt)
			var them := "a towns%s" % (who[0] as String).trim_prefix("a ")
			_fights(them, town, step)
			_changes(them, town, step)
			_every_change(them, town, step)
			town.queue_free()
	if FileAccess.file_exists(PHIL) and FileAccess.get_file_as_bytes(PHIL).size() > 1000:
		walked += 1
		_phil()
	else:
		print("     Phil: his model is not in this checkout (git lfs pull --include=\"godot/data/characters/heroes/*\")")
	ok("a body was there to look at", walked > 0)
	print("feet_elsewhere_test: %s" % ("PASS" if bad == 0 else "FAIL %d" % bad))
	quit(0 if bad == 0 else 1)
