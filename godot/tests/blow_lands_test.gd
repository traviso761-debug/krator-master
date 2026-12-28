extends SceneTree
# A blow's hit counts when it gets there: at that moment what strikes (the fist, the foot, the blade) is not still on its way to the foe, who stands
# at the blow's distance. A clip with a long lead-in is begun further in for that (KCombatLinks.LANDS, starts_at), and the hit's own time stays. For
# a man and a woman, a short one, a tall one, one who fights aggressively (all goes faster then) and a giant (whose clips go slower).
#   python tools/harness.py lock --lane auto --stall 60 --desc blows -- godot --headless --path godot --script res://tests/blow_lands_test.gd
const DT := 1.0 / 60.0
const NEARER := 0.22                       # metres it may still come nearer after the hit (it swings through),
const AHEAD := 0.35                        # within so many seconds
const LEAP := 0.35                         # metres a hand may go in a frame as the blow is begun: no jump into the middle of a clip
# body, height, aggressive, scale
const OPEN := {"axe_chop": 1.0, "counterstrike": 0.7, "dodge_counter": 1.0, "throw_shoulder": 1.6, "throw_grip": 1.29}      # seconds who struck these is open: as long as the swing goes on
const OPEN_OFF := 0.05
const FOLK := [["mpfb_male", 0.0, false, 1.0], ["mpfb_female", 0.0, false, 1.0], ["mpfb_male", -1.0, false, 1.0], ["mpfb_female", 1.0, false, 1.0],
	["mpfb_male", 0.0, true, 1.0], ["mpfb_male", 0.0, false, 1.4]]
# what strikes with each (the armed: the blade, a rod so long from the grip)
const ENDS := {"jab_l": "LeftHand", "jab_r": "RightHand", "hook_l": "LeftHand", "hook_l_short": "LeftHand", "uppercut_r": "RightHand", "uppercut_l": "LeftHand",
	"elbow_strike": "LeftForeArm", "knee_strike": "RightLeg", "kick_front": "RightFoot", "kick_roundhouse": "RightFoot", "leg_sweep": "RightFoot",
	"punch_combo_1": "LeftHand", "punch_combo_2": "RightHand", "punch_combo_3": "LeftHand", "rift_claw": "RightHand", "counterstrike": "LeftHand",
	"dodge_counter": "RightHand", "throw_shoulder": "LeftHand", "ual_shield_bash": "LeftHand", "shield_push": "LeftHand",
	"m2m_punch_cross": "RightHand", "m2m_kick_side": "RightFoot", "m2m_kick_breach": "RightFoot", "m2m_kick_spin": "LeftFoot",
	"cmu_mae_geri_r": "RightFoot", "cmu_mawashi_geri_l": "LeftFoot", "cmu_yoko_geri_r": "RightFoot", "cmu_punch_r1": "RightHand", "cmu_jab_l1": "LeftHand"}
const RODS := {"attack": 0.6, "slash_left": 0.6, "slash_right": 0.6, "slash_charged": 0.6, "combo": 0.6, "ual_sword_a": 0.6, "ual_sword_combo": 0.6,
	"ual_sword_dash": 0.6, "axe_chop": 0.5, "axe_spin": 0.5, "blunt_swing": 0.5, "ual_sword_heavy": 0.5, "spear_thrust": 0.9, "thrust": 0.9}

var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	_run.call_deferred()


# how far what strikes is from a post where the foe stands
func _off(f: KCharFigure, key: String, z: float) -> float:
	var sk := f.skeleton
	var at := sk.get_bone_global_pose(sk.find_bone(ENDS.get(key, "RightHand")))
	var a := at.origin
	var b := a
	if RODS.has(key):
		var g: Transform3D = at * (f.call("_grip_t", "R") as Transform3D)
		a = g.origin
		b = g * Vector3(0.0, float(RODS[key]), 0.0)
	var p := Geometry3D.get_closest_points_between_segments(a, b, Vector3(0.0, 0.05, z), Vector3(0.0, 1.7, z))
	return p[0].distance_to(p[1])


func _run() -> void:
	await process_frame
	var links := KCombatLinks.new()
	for who: Array in FOLK:
		var f := KCharFigure.new()
		f.load_body("res://data/characters", who[0])
		f.cloth = false
		var rec := KChar.blank(f.kit)
		rec["morph"]["height"] = who[1]
		rec["scale"] = who[3]
		root.add_child(f)
		f.apply(rec)
		if OS.get_environment("BLOWS") != "":
			print("%s stands %.2f m, clips at %.2f" % [who, f.skeleton.get_bone_global_pose(f.skeleton.find_bone("Head")).origin.y, f.cadence])
		f.set_process(false)
		var br := KCombatBrain.new()
		br.figure = f
		br.links = links
		br.stats = KCombatStats.new()
		root.add_child(br)
		br.set_process(false)
		if who[2]:
			br.stance = KCombatBrain.Stance.AGGRESSIVE
		var early := PackedStringArray()
		var moved := PackedStringArray()
		var leaps := PackedStringArray()
		var n := 0
		for key: String in ENDS.keys() + RODS.keys():
			var l := links.get_link(key)
			var clip := String(l.get("clip", key))
			if not f.player.has_animation(clip):
				continue
			n += 1
			f.play("unarmed_guard" if ENDS.has(key) else "combat_idle")
			for i in 40:
				f._process(DT)
			var hands := [f.skeleton.find_bone("LeftHand"), f.skeleton.find_bone("RightHand")]
			var was := hands.map(func(b: int) -> Vector3: return f.skeleton.get_bone_global_pose(b).origin)
			var pace := br.stance_cadence_mult()
			var hit := float(l["hit_t"]) / pace
			br.enter_windup(l)
			if absf(br.state_duration - hit) > 0.001:
				moved.append("%s %.2f for %.2f" % [key, br.state_duration, hit])
			var t := 0.0
			var there := INF
			var nearest := INF
			var leap := 0.0
			while t < hit + AHEAD:
				f._process(DT * pace)
				t += DT
				if t <= 0.1:
					for i in 2:
						var p := f.skeleton.get_bone_global_pose(hands[i]).origin
						leap = maxf(leap, p.distance_to(was[i]))
						was[i] = p
				var d := _off(f, key, float(l["dist_m"]))
				if t <= hit + DT:
					there = minf(there, d)
				else:
					nearest = minf(nearest, d)
			if OS.get_environment("BLOWS") != "":
				print("%s %s %.2f from the foe, then %.2f" % [who, key, there, nearest])
			if there - nearest > NEARER:
				early.append("%s %.2f m to go" % [key, there - nearest])
			if leap > LEAP:
				leaps.append("%s %.2f m" % [key, leap])
		var open := PackedStringArray()
		for key: String in OPEN:
			var pace := br.stance_cadence_mult()
			br.enter_windup(links.get_link(key))
			br.enter_active_and_recover(links.get_link(key))
			var t := 0.0
			while br.state != KCombatBrain.State.IDLE and t < 12.0:
				br.tick(DT)
				t += DT
			if absf(t - float(OPEN[key]) / f.cadence / pace) > OPEN_OFF:
				open.append("%s %.2f s" % [key, t])
		var name := "%s, height %+.1f%s%s" % [who[0], who[1], ", aggressive" if who[2] else "", ", a giant" if who[3] > 1.0 else ""]
		ok("%s: no blow counts before it gets there" % name, n >= 30 and early.is_empty(), "%d blows; %s" % [n, ", ".join(early) if not early.is_empty() else "none early"])
		ok("%s: each counts when its record says" % name, moved.is_empty(), ", ".join(moved))
		ok("%s: none begins with a jump" % name, leaps.is_empty(), ", ".join(leaps))
		ok("%s: who struck is on guard again when the swing is over" % name, open.is_empty(), ", ".join(open))
		br.queue_free()
		f.queue_free()
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
