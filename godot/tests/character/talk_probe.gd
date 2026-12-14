extends SceneTree
## Headless: verifies KChar.speech_plan / speech_sample (5 viseme classes, m/b/p closures, brow/blink cues, timed shutoff),
## talk blendshapes & teeth drop on mpfb_male & mpfb_female, 3D teeth/mouth-bag & shader jaw on mpfb_giant, human eye-shader
## blink uniform, and lizard face_jaw articulation while talking.
##   <godot> --headless --path godot --script res://tests/character/talk_probe.gd
var figs := []
var giant_fig: KCharFigure = null
var lizard_fig: KCharFigure = null
var say_fig: KCharFigure = null
var say_dur := 0.0
var f := 0


func _initialize() -> void:
	for body in ["mpfb_male", "mpfb_female"]:
		var fig := KCharFigure.new()
		fig.load_body("res://data/characters", body)
		var kit: Dictionary = fig.get("kit")
		var rec := KratorSimCrowd.build_cultural_record(4242, kit, "islanders", "pc_bus_wizard" if body == "mpfb_male" else "peasant")
		rec["scale"] = 1.0
		root.add_child(fig)
		fig.apply(rec)
		fig.talk_hold = 1.0
		fig.talk_vowel = 0
		fig.blink_hold = 1.0
		fig.expr_live = {"grin": 0.5, "brow_up": 0.6}
		figs.append(fig)

	giant_fig = KCharFigure.new()
	giant_fig.load_body("res://data/characters", "mpfb_giant")
	var g_kit: Dictionary = giant_fig.get("kit")
	var g_rec := KChar.blank(g_kit)
	root.add_child(giant_fig)
	giant_fig.apply(g_rec)
	giant_fig.talk_hold = 1.0
	giant_fig.talk_vowel = 0
	giant_fig.blink_hold = 1.0

	lizard_fig = KCharFigure.new()
	lizard_fig.load_body("res://data/characters", "mpfb_male")
	var lz_kit: Dictionary = lizard_fig.get("kit")
	var lz_rec := KChar.blank(lz_kit)
	lz_rec["mods"] = ["mod_head_lizard"]
	root.add_child(lizard_fig)
	lizard_fig.apply(lz_rec)
	lizard_fig.talk_hold = 1.0
	lizard_fig.play("idle")

	say_fig = KCharFigure.new()
	say_fig.load_body("res://data/characters", "mpfb_male")
	var s_kit: Dictionary = say_fig.get("kit")
	root.add_child(say_fig)
	say_fig.apply(KChar.blank(s_kit))
	say_dur = say_fig.say("Watch out!")


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	var bad := 0
	var plan := KChar.speech_plan("Mama bought warm soup, friend! Keep safe on the harbour road.")
	var seen := {}
	var had_brow := false
	var had_blink := false
	for st_v in plan.get("steps", []):
		var st: Dictionary = st_v
		seen[int(st["vowel"])] = true
		if float(st["brow"]) >= 0.6:
			had_brow = true
		if bool(st["blink"]):
			had_blink = true
	var after := KChar.speech_sample(plan, float(plan["duration"]) + 0.05)
	var plan_ok: bool = seen.size() == 5 and had_brow and had_blink and (not bool(after["active"])) and float(after["open"]) == 0.0
	print("speech_plan: dur=", snappedf(float(plan["duration"]), 0.01), "s, classes=", seen.size(), ", brow=", had_brow, ", blink=", had_blink, ", shut=", not bool(after["active"]))
	if not plan_ok:
		bad += 1

	for fig: KCharFigure in figs:
		var sh: Array = fig.get("_talk_sh")
		var top := 0.0
		var grin := 0.0
		for e: Array in sh:
			var bv := (e[0] as MeshInstance3D).get_blend_shape_value(int(e[1]))
			if int(e[2]) == 3:
				grin = maxf(grin, bv)
			else:
				top = maxf(top, bv)
		var lo = fig.get("_teeth_lo")
		var drop := 0.0
		if lo != null:
			drop = ((fig.get("_teeth_lip") as Vector3) - (lo as Node3D).position).y
		var eye_mats: Array = fig.get("_eye_mats")
		var eye_b: float = float((eye_mats[0] as ShaderMaterial).get_shader_parameter("eye_blink")) if not eye_mats.is_empty() else 0.0
		print(fig.get("kit").get("body", "?"), ": talk shapes ", sh.size(), ", widest ", snappedf(top, 0.01),
			", teeth drop ", snappedf(drop * 1000.0, 0.1), " mm, grin ", snappedf(grin, 0.01), ", eye_blink ", snappedf(eye_b, 0.01))
		if sh.is_empty() or top < 0.3 or lo == null or drop < 0.005 or grin < 0.45 or eye_b < 0.95:
			bad += 1

	var g_lo = giant_fig.get("_teeth_lo")
	var g_drop: float = ((giant_fig.get("_teeth_lip") as Vector3) - (g_lo as Node3D).position).y if g_lo != null else 0.0
	print("mpfb_giant: teeth ", g_lo != null, ", lower teeth drop ", snappedf(g_drop * 1000.0, 0.1), " mm")
	if g_lo == null or g_drop < 0.005:
		bad += 1

	var jb: int = lizard_fig.skeleton.find_bone("face_jaw")
	var lz_rot: Quaternion = lizard_fig.skeleton.get_bone_pose_rotation(jb) if jb >= 0 else Quaternion.IDENTITY
	var lz_rest: Quaternion = KChar._q(lizard_fig.skel["joints"][jb]["r"]) if jb >= 0 else Quaternion.IDENTITY
	var lz_ang: float = rad_to_deg(lz_rot.angle_to(lz_rest))
	print("mod_head_lizard: _no_mouth=", lizard_fig.get("_no_mouth"), ", jaw swing=", snappedf(lz_ang, 0.1), " deg")
	if not bool(lizard_fig.get("_no_mouth")) or lz_ang < 10.0:
		bad += 1

	say_fig._process(say_dur * 0.4)
	var mid_saying: bool = say_fig.is_saying() and say_fig.talk_open > 0.05
	say_fig._process(say_dur + 0.5)
	var end_shut: bool = (not say_fig.is_saying()) and say_fig.talk_open < 0.05
	print("say() lifecycle: mid_saying=", mid_saying, ", end_shut=", end_shut)
	if not mid_saying or not end_shut:
		bad += 1

	print("FAIL" if bad else "PASS")
	quit(1 if bad else 0)
	return false
