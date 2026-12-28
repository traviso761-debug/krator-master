extends SceneTree
## Made clips the right way up on the drawn figure (KCharFigure, every pass on), headless:
##   python3 tools/harness.py lock --desc "clips the right way up" --lane auto --stall 60 -- godot --headless --path godot --script res://tests/character/clip_upright_test.gd
## Until 2026-12-25 _Rig.turn (core/charactermodels/tools/make_pieces.py) turned a clip's hips by a thumb's rotation: the
## date palm's climber and the banqueter hung head down, and the trench swimmer lay on the back. On the man, the woman and
## the giant: the climber's and the banqueter's head is over the hips in every frame, their feet are where
## ehighlands_mantis_clips.py puts them, the right hand goes up to the head, the banqueter is propped over the left elbow
## and the cup comes to the lips; the swimmer's chest is down. No made clip of the library has the head under the hips for
## more than a third of its length. clips-turned-over.json holds the three old bakes: the same checks must fail on them.
##
## The bakes (pieces/*/anims.glb) are not in git: a checkout whose bakes are older than the fix fails here until it runs
## REBUILD.

const DIR := "res://data/characters"
const REBUILD := "python3 core/charactermodels/tools/append_clips.py climb_date_palm_harvest banquet_recline_toast cflit_trench_breaststroke_glide"
const CLIMB := "climb_date_palm_harvest"
const RECLINE := "banquet_recline_toast"
const SWIM := "cflit_trench_breaststroke_glide"
## where the generator puts the ankles (the climber's left one goes from the first to the second), for hips that stand
## 0.942 m up (its k_h); x is the figure's left
const FEET := {
	CLIMB: {"LeftFoot": [Vector3(0.13, 0.24, 0.28), Vector3(0.13, 0.28, 0.28)], "RightFoot": [Vector3(-0.13, 0.20, 0.28), Vector3(-0.13, 0.20, 0.28)]},
	RECLINE: {"LeftFoot": [Vector3(-0.56, 0.46, 0.14), Vector3(-0.56, 0.46, 0.14)], "RightFoot": [Vector3(-0.48, 0.50, 0.28), Vector3(-0.48, 0.50, 0.28)]}}
const STEPS := 60

var passes := 0
var fails := 0


func ok(good: bool, what: String) -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print("PASS  " if good else "FAIL  ", what)


func _init() -> void:
	for b in ["mpfb_male", "mpfb_female"]:
		if not FileAccess.file_exists(DIR + "/pieces/" + b + "/anims.glb"):
			print("clip_upright_test: skipped, this checkout has no character pieces (godot/tools/link_pieces.py)")
			print("clip_upright_test: 0 passed, 0 failed")
			quit(0)
			return
	var old: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/character/clips-turned-over.json"))["clips"]
	for body in ["mpfb_male", "mpfb_female", "mpfb_giant"]:
		var fig := KCharFigure.new()
		fig.load_body(DIR, body)
		root.add_child(fig)
		fig.apply({"sex": "female" if body == "mpfb_female" else "male", "morph": {}})
		var lib := fig.player.get_animation_library("")
		for clip in [CLIMB, RECLINE, SWIM]:
			if not fig.player.has_animation(clip):
				ok(false, "%s %s: not in anims.glb; run %s" % [body, clip, REBUILD])
				continue
			var m := _measure(fig, clip)
			var good: bool = m.all(func(x: Array) -> bool: return x[2])
			ok(good, "%s %s: %s%s" % [body, clip, _told(m), "" if good else ". If this bake is older than the fix, run " + REBUILD])
			var now := lib.get_animation(clip)
			_swap(lib, clip, _as_baked(now, old[clip]["mpfb_male" if body == "mpfb_giant" else body]))
			m = _measure(fig, clip)
			ok(not m[0][2], "%s %s: its old bake is caught, %s" % [body, clip, _told(m)])
			if clip != SWIM:
				ok(_turned_over(fig, [clip]).size() == 1, "%s %s: its old bake is caught by the library's check too" % [body, clip])
			_swap(lib, clip, now)
		var made := Array(fig.player.get_animation_list()).filter(func(k: String) -> bool: return fig.clip_data.get(k, {}).get("derive", {}).has("trade"))
		var over := _turned_over(fig, made)
		ok(made.size() > 50 and over.is_empty(), "%s: %d made clips, the head under the hips for more than a third of %s" % [body, made.size(), "none" if over.is_empty() else str(over)])
		fig.queue_free()
	print("clip_upright_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)


func _swap(lib: AnimationLibrary, clip: String, a: Animation) -> void:
	lib.remove_animation(clip)
	lib.add_animation(clip, a)


## the clip with the body's joints as they were baked before the fix (the fingers, which the record leaves out, stay)
func _as_baked(now: Animation, was: Dictionary) -> Animation:
	var a: Animation = now.duplicate(true)
	for i in a.get_track_count():
		var bone := a.track_get_path(i).get_concatenated_subnames()
		var hips := a.track_get_type(i) == Animation.TYPE_POSITION_3D and bone == "Hips"
		if not hips and not (a.track_get_type(i) == Animation.TYPE_ROTATION_3D and was["turns"].has(bone)):
			continue
		for k in range(a.track_get_key_count(i) - 1, -1, -1):
			a.track_remove_key(i, k)
		for k in (was["times"] as Array).size():
			if hips:
				var p: Array = was["hips"][k]
				a.position_track_insert_key(i, was["times"][k], Vector3(p[0], p[1], p[2]))
			else:
				var q: Array = was["turns"][bone][k]
				a.rotation_track_insert_key(i, was["times"][k], Quaternion(q[0], q[1], q[2], q[3]).normalized())
	return a


## a joint's place over the ground the figure stands on, in metres of a figure of size 1
func _at(fig: KCharFigure, joint: String) -> Vector3:
	return fig.skeleton.position / fig.size + (fig._gp(fig.skeleton.find_bone(joint)).origin as Vector3)


## the clip stepped once through on the drawn figure: [what, its worst value, whether that is right], the old fault first
func _measure(fig: KCharFigure, clip: String) -> Array:
	fig.play(clip)
	fig.player.seek(0.0, true)
	for k in 30:                         # the ease from the clip before is over
		fig._process(1.0 / 30.0)
	var chest := fig.skeleton.find_bone("Spine2")
	var ahead := fig.skeleton.get_bone_global_rest(chest).basis.inverse() * Vector3(0, 0, 1)
	var kh := _hips_up(fig) / 0.942
	var up := -INF
	var over := INF
	var foot := 0.0
	var hand := -INF
	var plumb := 0.0
	var side := INF
	var lips := INF
	for k in STEPS:
		fig._process(fig.player.current_animation_length / STEPS / fig.cadence)
		var head := _at(fig, "Head")
		var hips := _at(fig, "Hips")
		up = maxf(up, ((fig._gp(chest).basis * ahead) as Vector3).normalized().y)
		over = minf(over, head.y - hips.y)
		hand = maxf(hand, _at(fig, "RightHand").y - head.y)
		for f in FEET.get(clip, {}):
			var ab: Array = FEET[clip][f]
			foot = maxf(foot, _at(fig, f).distance_to(Geometry3D.get_closest_point_to_segment(_at(fig, f), ab[0] * kh, ab[1] * kh)))
		var arm := _at(fig, "LeftForeArm") - _at(fig, "LeftArm")
		plumb = maxf(plumb, Vector2(arm.x, arm.z).length())
		side = minf(side, head.x - hips.x)
		if fig.face_w > 0.99:
			var h: Dictionary = fig.skel["hands"]["R"]
			var pt: Array = fig.clip_data[clip]["face"]["point"]
			lips = minf(lips, ((fig._gp(int(h["bone"])) * fig._grip_t("R")) * Vector3(pt[0], pt[1], pt[2])).distance_to(fig._face_point("sip")[0]))
	if clip == SWIM:
		return [["the chest facing up (1 is flat on the back)", up, up < -0.2]]
	var out := [["the head over the hips by", over, over > 0.35], ["a foot off its place by", foot, foot < 0.04], ["the right hand at its highest over the head joint by", hand, hand > -0.05]]
	if clip == RECLINE:
		out.append_array([["the left elbow off the plumb line under its shoulder by", plumb, plumb < 0.15],
			["the head left of the hips by", side, side > 0.1], ["the cup off the lips by", lips, lips < 0.02]])
	return out


func _told(m: Array) -> String:
	return ", ".join(m.map(func(x: Array) -> String: return "%s%s %.2f" % ["" if x[2] else "NOT RIGHT: ", x[0], x[1]]))


## the hips' height the generator scales by: the idle's first frame
func _hips_up(fig: KCharFigure) -> float:
	var a := fig.player.get_animation("idle")
	for i in a.get_track_count():
		if a.track_get_type(i) == Animation.TYPE_POSITION_3D and a.track_get_path(i).get_concatenated_subnames() == "Hips":
			return a.position_track_interpolate(i, 0.0).y
	return 0.0


## of these clips, those whose head is under the hips for more than a third of the way (the clip alone: no pass of the
## figure moves a head past the hips)
func _turned_over(fig: KCharFigure, clips: Array) -> Array[String]:
	var out: Array[String] = []
	var head := fig.skeleton.find_bone("Head")
	var hips := fig.skeleton.find_bone("Hips")
	for clip in clips:
		var n := 0
		fig.player.play(clip)
		for k in 12:
			fig.player.seek(fig.player.current_animation_length * (k + 0.5) / 12.0, true)
			if fig._gp(head).origin.y < fig._gp(hips).origin.y:
				n += 1
		if n > 4:
			out.append(clip)
	return out
