extends SceneTree
## Hands on a two-handed weapon go from one frame to the next without a jump (krator/character/kchar_figure.gd: _two_hands,
## _slide, _grip), headless:
##   python3 tools/harness.py lock --lane auto --stall 60 --desc "hands steady test" -- \
##     godot --headless --path godot --script res://tests/character/hands_steady_test.gd
## Both bodies, stepped in full and in the crowd's light step, from the idle through the whole clip and back to it. Axe chop
## and Blunt swing with a mace and a warhammer: the left hand never goes away and straight back in one step, and goes round
## the right one to its other side no more often than the clip has it do, a little way in each step. (Its place on the haft
## was chosen afresh every step, and the butt end of these is just as far from the right hand as the hands are kept apart: a
## rounding error had it on this side now and now on that, some ninety times in one chop.) The idle with a mace, an axe and a
## spear: the hands only sway. (The left one went 14 to 17 cm along a mace's haft in one step as the body swayed that out of
## the arm's reach, and back a moment later.)
## Two-handed parry with a sword, which has the left hand lead: as it begins and after it ends the hands go no further in a
## step than they do in that cross-fade with the hold left as it is. All the while the left hand is on the haft or beside the
## right one, and the forearms stay apart. A fist closes and opens without a jump.
## Two more clips have a setting of their own for the hold (data/characters/clips.json). ual_chop with an axe brings both hands
## down until the support arm is out of the jaw (clear_jaw): they went 38 to 40 cm in the step after it. pistol_draw has the left
## hand on the pistol only from 2.3 to 4.3 s (two_when): that went 42 to 57 cm in its first step and again in the step after it.
## As they begin and end no hand goes further in a step than the cross-fade itself has it go: the same clip from the same moment
## with the setting out of it. (For the pistol by a quarter further: the way onto it and off it comes on top of the fade.) In
## the middle of them the hold is what it was: the arm as far out of the jaw, the hand on the pistol in that span and only there.
## And hold() and rest_pose() still put everything in its place at once, whatever was on its way, and a clip begun with hold()
## has its hold from the first step.
## A still (the clip put at a moment of it and a step of no time: the Character Lab's slider, clip_strip_shots.gd) has that
## moment's hold, whatever was shown before; and in a step of no time with the clip where it was, a pause, nothing moves.
## So has one laid down at once where its fall ends, which its host may step once and no more (KCharFigure.stay_at_end).
## Up from the ground with a mace, a sword and a spear, from a fall on the back or the face and from where a blow threw it
## (KRagdoll), the clip as it is and cut short by a guard as a fight has it: the left hand leans on the ground as the clip has
## it do, then comes onto the haft; neither hand nor elbow jumps, the hand does not spin or go into the ground, and it holds on
## in the end. (Put on the haft from the first step on, it went as far as 80 cm in that, turned half way round.) The limits
## are what the same get-ups keep to with nothing in the hands. And with either arm folded on itself as it lay, a dozen ways:
## neither elbow jumps. (The hand comes out past the shoulder, close by, and the line between the two swings round by 60 degrees
## in a step; the elbow, put back for a turn it had not made, went as far as 52 cm. In an arm folded less it does make one, and
## is put back still.)
## Falls, blows, walks and work with what they are done with: neither the left hand, nor its forearm, nor an elbow spins round
## its own line in a step, beyond what the swing of the haft or the arm takes it along, and all are where the pose has them
## when it is over. (Each did, by as much as half a turn, wherever the clip's arm says nothing of that way: 169 degrees in a
## plain fall.) Nor does the forearm go round to and fro in a walk that has it near there all along. A body that rolls over
## takes the left arm along: that is as the pose has it all the way.
## In a wood chop both hands come down out of the face, and neither elbow goes off by itself as they do. (The right hand passes
## close by its shoulder, and that elbow came out now on this side and now on that, 33 cm off in a step with the hand all but still.)
## Nor do the hands dip as it begins, where the arm brushes past the jaw for a few steps. (The woman's did, by 8 cm in one.)
## Nor do they jump where one stroke ends and the next begins: the arm is out of the jaw there within two steps, and what holds
## the hands down lets go of them over the whole of the blow, not in one step of it. (They went up by as much as 28 cm in that,
## and straight back down with the clip, at every stroke.) They are taken down no faster for it, and a pause lets them up no further.
## In a swing that takes the haft out of its reach the left hand lets go, and it does not flick there either (it went half
## way round, and 84 cm, in one step). The hold brings a weapon nearer and never turns it: that is as with one hand on it
## all the way, in a clip with no track for the hands too (by up to half a turn off it, in the crowd's light step).
## Where a host lays the thing elsewhere after each step (KCharFigure.aim_hold), the next step goes on from its own hold.
## In the idle, and in those falls, walks and swings on the whole, the left wrist is bent no more than the haft asks: that lies
## at some angle to the forearm, and the hand can turn round it and no other way. (Turned to the clip's own forearm, and not
## to the arm as it is drawn, it was folded back by 86 degrees on average in a plain idle.) Nor is it with the Ancients' tube
## on the shoulder (KDestructLauncherArm.lay), standing, walking and running, where the arm does not flick either (the forearm
## went half way round, twice in a walk).
## Standing, walking and running with a mace the left arm is in front of the trunk and not in it: the elbow goes out to the
## side and both hands carry the thing a little out from the body (KCharFigure._clear_trunk). (The haft held by the right
## hip, the arm went to it from a shoulder well back straight through the chest, 9 cm deep all through a plain idle.)
## And both thumbs go round the haft to the far side, over the fingers. (They stood straight up off it, the tip 7 cm away.)
## PASS or FAIL per check. The tools are stand-ins (they are git-ignored; where the hands go is in props.json).
const BODIES := ["mpfb_male", "mpfb_female"]
const TOOLS := ["mace", "warhammer"]
const DT := 1.0 / 60.0
const BACK := 0.05               # metres the left hand may go there and back, both together, through one step
const SIDES := 2                 # times it changes sides: into the swing's hold, by the butt end, and back into the idle's
const ROUND := 0.025             # metres it may go in one step on its way round the right one, from the first of them
const FORE := 0.06               # metres the forearms keep apart, line to line (kchar_test.gd's, for the parry)
const NEAR := 0.095              # and the hands (kept 10 cm apart, and a sword's two places as far)
const OFF := 0.01                # metres off the haft a hand may be that is not beside the other one
const SWAY := 0.03               # metres a hand may go in one step of the idle
const FINGER := 0.02             # metres a finger's end may go in one step, seen from its hand
const FADE := 40                 # steps looked at after a clip begins, and after it ends
const STILLS := 12               # moments of a clip looked at as stills
const STILL := 0.001             # metres a still's hold may be off its moment's own, along the haft and in the fingers
const WAYS := ["knock_down", "cmu_fall_face_cut", 0.0, 4.25]  # to the ground: fallen on the back, on the face; thrown loose (an eighth of a turn each)
const LAIN := 90                 # steps it lies there after a fall
const UP := 110                  # steps looked at from when it gets up, the clip's ninety and some of the idle
const CUT := 39                  # the step a fight goes on in: 0.65 s (KCombatBrain._getup_duration)
const FOLDED := [["knock_down", 165.0, ["Left", "Right"], 12], ["cmu_fall_face_cut", 165.0, ["Left", "Right"], 12],  # as one lies there after
	["knock_down", 150.0, ["Left"], 24]]  # which fall a forearm is turned back on its upper arm, by how many degrees, whose, and how many ways
const FIRST := 0.03              # metres a hand or an elbow may go before the get-up begins and in its first step,
const RISE := 0.2                # and in any step after (the body goes from lying to standing)
const TURN := 30.0               # degrees the left hand may turn in one step of it
const OPEN := 0.05               # metres its fingers open to lean on the ground, at least
const SPUN := [["knock_down", "mace"], ["ual_sword_c", "sword"], ["combo", "mace"], ["slash_right", "axe"], ["ladder_on", "mace"], ["ladder", "axe"],
	["axe_chop", "axe"], ["spear_walk", "spear"], ["sprint", "mace"], ["walk_back", "warhammer"]]
const CALM := "spear_walk"       # one of these with the hand near half way round on the forearm all along,
const FRO := 250.0               # and degrees the forearm may turn round itself in the whole of that
const LETS_GO := [["slash_left", "spear"], ["ual_sword_combo", "spear"]]
const FLICK := 60.0              # degrees the left hand may turn in one step of these, as the chest sees it,
const LEAP := 0.45               # and metres it may go
const CHOP := ["ual_chop", "axe"]  # the hands come down out of the face in it (clear_jaw),
const STRAY := 0.14              # and metres an elbow may go further than its hand in one step there
const NO_HANDS := [["draw_water", "mace"], ["kk_death_b", "mace"]]  # with no track for them
const ROLLS := ["cmu_get_up_floor", "mace"]
const SPIN := 17.0               # degrees the left hand, its forearm or an elbow may turn round its own line in one step (the right one does 16 in the clip)
const SAME := 1.0                # degrees they may be off where the pose has them, once they are said to be there
const IN_TRUNK := ["idle", "walk", "sprint", "walk_injured"]
const SUNK := 0.02               # metres the line of the left arm may be in the trunk, on average over one of these
const THUMB_OFF := 0.045         # metres the tip of a thumb may be from the middle of the haft
const THUMB_ROUND := 120.0       # degrees round the haft it is to be from the thumb's own root
const TRAIL := 2.0               # degrees the arms may be behind the pose as the thing they carry follows a sway
const BENT := 2.0                # degrees the left wrist may be bent more than the haft asks in any step of the idle,
const BENT_ON := 15.0            # and on average in the clips of SPUN (half way round in some, no faster than SPIN allows: twice in a fall)
const TUBE := "ancient_launcher_hand"  # laid on the shoulder,
const TUBE_IN := ["idle", "walk", "run", "sprint", "ual_jog"]  # in these
const LOOP := 100                # steps looked at of a clip that goes on and on
const SLOW := 60                 # and for the pistol, whose left hand is longer on its way than the fade
# metres the support arm is still in the jaw at most in a chop, stepped in full and in the light step (that one stands as the clip has it, with
# the arm at full stretch. The elbow swung clear of it went the wrong way round, and was in by as much as 0.104 and 0.043 there)
const JAW := {"mpfb_male": [0.001, 0.021], "mpfb_female": [0.001, 0.0075]}
const PAST := {"mpfb_male": 0.038, "mpfb_female": 0.027}      # and in the light step while the clip comes in: the fade takes the arm, stretched, straight past it (80 ms)
const UP_BY := 0.13              # metres further up than the clip a hand may go in one step of it, as what held it down lets go,
const DOWN_BY := 0.145           # and further down, as it is taken out of the face
const MORE := 1.25               # times as far as the fade alone takes it a hand may go in a step as the pistol's begins or ends
const OFF_BY := 0.45             # seconds into pistol_draw by which the left hand is off the pistol,
const ON_BY := 0.6               # and into the idle after it by which it is on it again
const EASE := 0.25               # and that it takes on and off it round the span

var f := 0
var fails := 0
var passes := 0
var broken := 0                  # joints not at any place at all (NAN): no such number is ever the greater of two, so nothing below would tell


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _process(_dt: float) -> bool:
	f += 1
	if f < 3:
		return false
	KratorSimCrowd._ensure_peoples()
	for body: String in BODIES:
		broken = 0
		var fig := _figure(body)
		for full: bool in [true, false]:
			for clip: String in ["axe_chop", "blunt_swing"]:
				for tool: String in TOOLS:
					_swing(fig, "%s: %s with %s, %s" % [body, clip, _a(tool), _how(full)], clip, tool, full)
			for tool: String in ["mace", "axe", "spear"]:
				_idle(fig, "%s: the idle with %s, %s" % [body, _a(tool), _how(full)], tool, full)
			for tool: String in ["mace", "spear"]:
				_thumb(fig, "%s: idle with a %s, %s" % [body, tool, _how(full)], tool, full)
			for clip: String in IN_TRUNK:
				_trunk(fig, "%s: %s with a mace, %s" % [body, clip, _how(full)], clip, full)
			for tool: String in ["mace", "sword", "spear"]:
				_up(fig, "%s: up from the ground with %s, %s" % [body, _a(tool), _how(full)], tool, full)
			_folded(fig, "%s: up from the ground, an arm folded on itself, %s" % [body, _how(full)], full)
			_parry(fig, "%s: parry_2h with a sword, %s" % [body, _how(full)], full)
			for c: Array in SPUN:
				_spin(fig, "%s: %s with %s, %s" % [body, c[0], _a(c[1]), _how(full)], c[0], c[1], full)
			_chop(fig, "%s: %s with %s, %s" % [body, CHOP[0], _a(CHOP[1]), _how(full)], full)
			for c: Array in LETS_GO + NO_HANDS:
				_let_go(fig, "%s: %s with %s, %s" % [body, c[0], _a(c[1]), _how(full)], c[0], c[1], full, c in LETS_GO)
			_roll(fig, "%s: %s with %s, %s" % [body, ROLLS[0], _a(ROLLS[1]), _how(full)], full)
			_over(fig, body, full)
			_tube(fig, "%s: the tube on the shoulder, %s" % [body, _how(full)], full)
			_out_of_jaw(fig, "%s: ual_chop with an axe, %s" % [body, _how(full)], full, JAW[body][0 if full else 1])
			_next_stroke(fig, "%s: ual_chop with an axe, %s" % [body, _how(full)], full, JAW[body][0 if full else 1])
			_draw(fig, "%s: pistol_draw with a pistol, %s" % [body, _how(full)], full)
			_fist(fig, "%s: jab_l, %s" % [body, _how(full)], full)
			_stills(fig, "%s: a still of" % body, full)
		_at_once(fig, body)
		for full: bool in [true, false]:
			_laid(fig, body, full)
		ok("%s: in none of all these looks was a joint of the arms nowhere" % body, broken == 0, "%d were" % broken)
		_dropped(fig, body)
		fig.free()
	print("hands_steady_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true


func _how(full: bool) -> String:
	return "stepped in full" if full else "in the crowd's light step"


func _a(tool: String) -> String:
	return ("an " if tool == "axe" else "a ") + tool


func _figure(body: String) -> KCharFigure:
	var fig: KCharFigure = KratorSimCrowd.create_cached_figure(body)
	root.add_child(fig)
	fig.set_process(false)
	var rec: Dictionary = KratorSimCrowd.build_cultural_record(8800, fig.kit, "beast_riders", "peasant", null)
	rec["hair"] = null
	for slot: String in rec["armour"]:
		rec["armour"][slot] = null
	fig.apply(rec)
	fig.cloth = false
	for tool: String in TOOLS + ["axe", "spear", "sword", "pistol", TUBE]:
		var glb := "%s/%s" % [fig.dir, String(fig.props[tool].get("glb", "pieces/props/%s.glb" % tool))]
		if not KCharFigure._prop_cache.has(glb):
			KCharFigure._prop_cache[glb] = Node3D.new()
	return fig


func _swing(fig: KCharFigure, name: String, clip: String, tool: String, full: bool) -> void:
	fig.hold({"R": tool, "both": true})
	var at := _through(fig, clip, full)
	var back := [0.0, 0]
	var sides := 0
	var turn := [0.0, 0]
	for k in range(1, at.size()):
		if signf(at[k]["along"]) != signf(at[k - 1]["along"]):
			sides += 1
		if at[k]["off"] > OFF and at[k - 1]["apart"] < 0.101:
			var way := Vector2(at[k]["along"], at[k]["off"]).distance_to(Vector2(at[k - 1]["along"], at[k - 1]["off"]))
			if way > turn[0]:
				turn = [way, k]
		if k + 1 < at.size():
			var was: Vector3 = at[k - 1]["L"]
			var now: Vector3 = at[k]["L"]
			var then: Vector3 = at[k + 1]["L"]
			var d := was.distance_to(now) + now.distance_to(then) - was.distance_to(then)
			if d > back[0]:
				back = [d, k]
	ok("%s: the left hand never goes away and straight back" % name, back[0] <= BACK,
		"%.1f cm there and back at most (step %d of %d)" % [back[0] * 100.0, back[1], at.size()])
	ok("%s: it goes to the other side of the right one and back, once each" % name, sides == SIDES, "changes sides %d times" % sides)
	ok("%s: and its way round is an even one" % name, turn[0] > 0.0 and turn[0] <= ROUND, "%.1f cm in a step at most (step %d)" % [turn[0] * 100.0, turn[1]])
	_held(name, at)


func _idle(fig: KCharFigure, name: String, tool: String, full: bool) -> void:
	fig.hold({"R": tool, "both": true})
	_stand(fig, full)
	var at := [_look(fig)]
	for k in ceili(fig.player.get_animation("idle").length / fig.cadence / DT):
		_one_step(fig, full)
		at.append(_look(fig))
	var l := _longest(at, "L", 1, at.size())
	var r := _longest(at, "R", 1, at.size())
	ok("%s: the hands only sway" % name, at.size() > 60 and maxf(l, r) <= SWAY, "left %.1f cm in a step at most, right %.1f (%d steps)" % [l * 100.0, r * 100.0, at.size()])
	var bent := _bent(at)
	ok("%s: the left wrist is bent no more than the haft asks" % name, bent[1] <= BENT, "%.1f degrees more at most (step %d), and %.0f in all on average" % [bent[1], bent[2], bent[3]])
	_held(name, at)


func _thumb(fig: KCharFigure, name: String, tool: String, full: bool) -> void:
	fig.hold({"R": tool, "both": true})
	_stand(fig, full)
	var sk := fig.skeleton
	var at := func(b: String) -> Transform3D: return sk.get_bone_global_pose(sk.find_bone(b))
	var haft: Transform3D = (at.call("RightHand") as Transform3D) * fig._grip_t("R")
	for side: String in ["Left", "Right"]:
		var last: Transform3D = at.call(side + "HandThumb3")
		var off := []
		for p: Vector3 in [(at.call(side + "HandThumb1") as Transform3D).origin, last * Vector3(0, 0.03, 0)]:
			var v := p - haft.origin
			off.append(v - haft.basis.y * v.dot(haft.basis.y))
		var tip: float = (off[1] as Vector3).length()
		var turn := rad_to_deg((off[0] as Vector3).angle_to(off[1]))
		ok("%s: the %s thumb goes round the haft" % [name, side.to_lower()], tip <= THUMB_OFF and turn >= THUMB_ROUND, "its tip %.1f cm off, %.0f degrees round" % [tip * 100.0, turn])


func _trunk(fig: KCharFigure, name: String, clip: String, full: bool) -> void:
	fig.hold({"R": "mace", "both": true})
	_stand(fig, full)
	fig.play(clip)
	var n := mini(ceili(fig.player.get_animation(clip).length / fig.cadence / DT), 240)
	var sum := 0.0
	var most := [0.0, 0]
	for k in n:
		_one_step(fig, full)
		var d := _sunk(fig)
		sum += d
		most = _more(most, d, k)
	ok("%s: the left arm is not in the trunk" % name, sum / n <= SUNK,
		"%.1f cm in on average, %.1f at most (step %d of %d)" % [sum / n * 100.0, most[0] * 100.0, most[1], n])


## how deep the line of the left arm is in the trunk's sections (skeleton.json trunk: ellipses, joint to joint), from the middle of
## the upper arm to the wrist; the upper arm not in the topmost, where its shoulder is
func _sunk(fig: KCharFigure) -> float:
	var sk := fig.skeleton
	var at := ["LeftArm", "LeftForeArm", "LeftHand"].map(func(n: String) -> Vector3: return sk.get_bone_global_pose(sk.find_bone(n)).origin)
	var cuts := []
	for t: Dictionary in fig.skel["trunk"]:
		var g := sk.get_bone_global_pose(int(t["j"]))
		var w := g.basis.get_rotation_quaternion() * sk.get_bone_global_rest(int(t["j"])).basis.get_rotation_quaternion().inverse()
		cuts.append([g.origin + w * Vector3(0, 0, t["f"]), w * Vector3.RIGHT, w * Vector3.BACK, float(t["w"]), float(t["d"])])
	var deep := 0.0
	for i in range(1, cuts.size()):
		for k in 16:
			var upper := k < 6
			if upper and i == cuts.size() - 1:
				continue
			var p: Vector3 = (at[0] as Vector3).lerp(at[1], 0.5 + k / 10.0) if upper else (at[1] as Vector3).lerp(at[2], (k - 6) / 9.0)
			var a: Vector3 = cuts[i - 1][0]
			var ab: Vector3 = cuts[i][0] - a
			var u := clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
			var gap := p - a - ab * u
			var way := Vector2(gap.dot((cuts[i - 1][1] as Vector3).lerp(cuts[i][1], u).normalized()), gap.dot((cuts[i - 1][2] as Vector3).lerp(cuts[i][2], u).normalized())).normalized()
			var r := 1.0 / sqrt(pow(way.x / lerpf(cuts[i - 1][3], cuts[i][3], u), 2.0) + pow(way.y / lerpf(cuts[i - 1][4], cuts[i][4], u), 2.0))
			deep = maxf(deep, r - gap.length())
	return deep


## the hold itself, whatever its way: the hands apart, the left one on the haft or beside the right, the forearms clear
func _held(name: String, at: Array) -> void:
	var fore := INF
	var near := INF
	var off := 0.0
	for s: Dictionary in at:
		fore = minf(fore, s["fore"])
		near = minf(near, s["apart"])
		if s["apart"] > 0.1 + OFF:
			off = maxf(off, s["off"])
	ok("%s: the forearms stay apart, the hands too, and the left one is on the haft or beside the right" % name,
		fore >= FORE and near >= NEAR and off <= OFF,
		"forearms %.1f cm, hands %.1f, off the haft %.1f" % [fore * 100.0, near * 100.0, off * 100.0])


## The parry as it is, beside the same clip from the same moment of the idle with the hold left alone: the left hand behind
## all along, and in front all along. The longest step of a hand in those two is what the cross-fade itself asks for
func _parry(fig: KCharFigure, name: String, full: bool) -> void:
	fig.hold({"R": "sword", "both": true})
	var parry: Dictionary = fig.clip_data["parry_2h"]
	if not fig.clip_data.has("idle"):
		fig.clip_data["idle"] = {}
	var idle: Dictionary = fig.clip_data["idle"]
	var own := [0.0, 0.0]
	fig.clear_off = true                 # (the sword's way out of the trunk goes by a pace of its own, CLEAR_S)
	parry["lead_left"] = false
	var behind := _through(fig, "parry_2h", full)
	parry["lead_left"] = true
	idle["lead_left"] = true
	var before := _through(fig, "parry_2h", full)
	idle.erase("lead_left")
	fig.clear_off = false
	fig.hold({"R": "sword", "both": true})
	var at := _through(fig, "parry_2h", full)
	var ends := at.size() - FADE
	for part in 2:
		var from := 1 if part == 0 else ends
		for way: Array in [behind, before]:
			own[part] = maxf(own[part], maxf(_longest(way, "L", from), _longest(way, "R", from)))
		var l := _longest(at, "L", from)
		var r := _longest(at, "R", from)
		ok("%s: %s, no hand goes further in a step than the cross-fade has it go" % [name, "as it begins" if part == 0 else "after it ends"],
			maxf(l, r) <= own[part] + KCharFigure.CLEAR_S * DT + 0.0005, "left %.1f cm, right %.1f; the fade itself %.1f" % [l * 100.0, r * 100.0, own[part] * 100.0])
	# it does go over: in front of the right hand in the parry, behind it in the idle
	ok("%s: the left hand leads in it and is behind again after" % name,
		at[ends - 2]["along"] > NEAR and at[0]["along"] < -NEAR and at[at.size() - 1]["along"] < -NEAR,
		"%.1f cm along the hilt before, %.1f in it, %.1f after" % [at[0]["along"] * 100.0, at[ends - 2]["along"] * 100.0, at[at.size() - 1]["along"] * 100.0])
	_held(name, at)


## Up from the ground: from the end of a fall on the back and on the face, and (in full steps: only a fight throws one
## loose) from where it was thrown. The clip as it is, and cut short by a guard as a fight does it. The worst of them all
func _up(fig: KCharFigure, name: String, tool: String, full: bool) -> void:
	var first := [0.0, ""]
	var most := [0.0, ""]
	var turn := [0.0, ""]
	var tip := [0.0, ""]
	var open := INF                      # how far from closed the left hand's fingers go, in the get-up they do so least
	var low := [INF, ""]
	var ends := []
	for way: Variant in WAYS:
		if way is float and not full:
			continue
		for cut: bool in [false, true]:
			fig.hold({"R": tool, "both": true})
			var at := _down(fig, way, full)
			var lain := at.size()
			var in_it := minf(at[0]["L"].y, 0.0)     # (on a sword's hilt it lies in the ground, and comes out of it little by little)
			fig.looping = "idle"
			fig.play("ual_get_up")
			for k in UP:
				if cut and k == CUT:
					fig.play("combat_idle")
				_one_step(fig, full)
				at.append(_look(fig))
			for k in range(1, at.size()):
				var by := "%s%s, step %d" % ["thrown %.2f" % way if way is float else way, ", cut short" if cut else "", k - lain + 1]
				for j: String in ["L", "R", "elbow_L", "elbow_R"]:
					var way_on: float = (at[k][j] as Vector3).distance_to(at[k - 1][j])
					var to: Array = first if k <= lain else most
					if way_on > to[0]:
						to[0] = way_on
						to[1] = "%s, %s" % [j, by]
				var a := rad_to_deg((at[k]["turn"] as Quaternion).angle_to(at[k - 1]["turn"]))
				if cut and k >= lain + CUT and k < lain + CUT + 5:       # (the forearm as well, as the hand sets out for the haft)
					a = maxf(a, rad_to_deg((at[k]["arm"] as Quaternion).angle_to(at[k - 1]["arm"])))
				if a > turn[0]:
					turn = [a, by]
				var t := _apart(at[k]["tips"], at[k - 1]["tips"])
				if t > tip[0]:
					tip = [t, by]
				var y: float = at[k]["L"].y - (in_it if (k - lain) * DT < KCharFigure.KCharRise.UP_S else 0.0)
				if y < low[0]:
					low = [y, by]
			var closed: Array = (at[-1]["tips"] as Array).slice(0, 5)
			open = minf(open, at.map(func(s: Dictionary) -> float: return _apart((s["tips"] as Array).slice(0, 5), closed)).max())
			ends += at.slice(-10)
			fig.position = Vector3.ZERO
			fig.rotation = Vector3.ZERO
	ok("%s: neither hand nor elbow jumps, in the first step or after" % name, first[0] <= FIRST and most[0] <= RISE,
		"%.1f cm at most by the first step (%s), %.1f in a later one (%s)" % [first[0] * 100.0, first[1], most[0] * 100.0, most[1]])
	ok("%s: the left hand opens and closes again, without a jump" % name, open >= OPEN and tip[0] <= FINGER,
		"a finger's end goes %.1f cm from closed at least, and %.1f in a step at most (%s)" % [open * 100.0, tip[0] * 100.0, tip[1]])
	ok("%s: the left hand does not spin, nor go into the ground" % name, turn[0] <= TURN and low[0] >= 0.0,
		"it turns %.0f degrees in a step at most (%s), its wrist is %.1f cm over the ground at least, or over where it lay in it (%s)"
			% [turn[0], turn[1], low[0] * 100.0, low[1]])
	_held("%s, up" % name, ends)


## down with what it holds: a fall played to its end and lain there for a while, or thrown loose from the idle, come to rest
## and told to get up, as a fight has it (krator/party/kparty_combat.gd _clips_again). How it lies there
func _down(fig: KCharFigure, way: Variant, full: bool) -> Array:
	_stand(fig, full)
	var fall: String = way if way is String else "knock_down"
	fig.play(fall)
	fig.stay_in_clip()
	if way is String:
		for k in ceili(fig.player.get_animation(fall).length / fig.cadence / DT) + LAIN:
			_one_step(fig, full)
		return [_look(fig)]
	_one_step(fig, full)
	fig.skeleton.force_update_all_bone_transforms()
	var rd := KRagdoll.new()
	rd.start(fig, Vector3(3.5, 1.5, 1.0).rotated(Vector3.UP, TAU * way / 8.0), Callable())
	for k in 480:
		rd.step(DT)
		rd.go_limp(DT)
		if rd.settled and fig.lying:
			break
	var at := [_look(fig)]
	fig.gets_up()
	fig.position = rd.rest_xz()
	fig.rotation.y = rd.lying_yaw()
	rd.stop()
	fig.stay_at_end()
	for k in 3:                          # (its host has it lie there a little longer)
		_one_step(fig, full)
		at.append(_look(fig))
	return at


## Up from where a fall ends, laid there at once, with the forearm of one arm turned back on the upper arm: round one line
## square to that after another, all the way round
func _folded(fig: KCharFigure, name: String, full: bool) -> void:
	var sk := fig.skeleton
	var most := [0.0, ""]
	for c: Array in FOLDED:
		for side: String in c[2]:
			var fore := sk.find_bone(side + "ForeArm")
			var rest := sk.get_bone_rest(fore)
			var up := rest.origin.normalized()
			var on := rest.basis.get_rotation_quaternion()
			var straight := Quaternion(on * sk.get_bone_rest(sk.find_bone(side + "Hand")).origin.normalized(), up) * on
			for i in int(c[3]):
				fig.hold({"R": "mace", "both": true})
				fig.play(c[0])
				fig.stay_at_end()
				_one_step(fig, full)
				var hinge := Quaternion(Vector3.UP, up) * Vector3.RIGHT.rotated(Vector3.UP, TAU * i / float(c[3]))
				sk.set_bone_pose_rotation(fore, (Quaternion(hinge, deg_to_rad(c[1])) * straight).normalized())
				var was := _look(fig)
				fig.looping = "idle"
				fig.play("ual_get_up")
				for k in ceili(KCharFigure.KCharRise.UP_S / DT) + 1:
					_one_step(fig, full)
					var now := _look(fig)
					for j: String in ["elbow_L", "elbow_R"]:
						var by: float = (now[j] as Vector3).distance_to(was[j])
						if by > most[0]:
							most = [by, "%s, its %s one by %.0f degrees, way %d, step %d" % [c[0], side.to_lower(), c[1], i, k + 1]]
					was = now
				fig.position = Vector3.ZERO
				fig.rotation = Vector3.ZERO
	ok("%s: no elbow jumps" % name, most[0] > 0.0 and most[0] <= RISE, "%.1f cm in a step at most (%s)" % [most[0] * 100.0, most[1]])


func _spin(fig: KCharFigure, name: String, clip: String, tool: String, full: bool) -> void:
	fig.hold({"R": tool, "both": true})
	var at := _through(fig, clip, full)
	var most := {}
	var fro := 0.0
	for k in range(1, at.size()):
		for part: String in at[k]["round"]:
			var by := _round(at[k - 1]["round"][part], at[k]["round"][part])
			if not most.has(part) or by > most[part][0]:
				most[part] = [by, k]
			if part == "forearm":
				fro += by
	ok("%s: neither the left hand, its forearm nor an elbow spins" % name, most.values().all(func(m: Array) -> bool: return m[0] <= SPIN),
		"degrees in a step at most: %s" % ", ".join(most.keys().map(func(part: String) -> String: return "%s %.0f (step %d)" % [part, most[part][0], most[part][1]])))
	var bent := _bent(at)
	ok("%s: nor is the left wrist bent much more than the haft asks" % name, bent[0] <= BENT_ON, "%.1f degrees more on average, and %.0f in all" % [bent[0], bent[3]])
	if clip == CALM:
		ok("%s: nor does the forearm go round to and fro" % name, fro <= FRO, "%.0f degrees in all" % fro)
	# (or as one has them who has stood there all along: his thing trails a sway of the idle's too, by 3 degrees in the middle of one)
	var late := _late(fig, full)
	var stood := _turned(at[0], at[-1])
	ok("%s: and all are where the pose has them when it is over" % name, minf(late, stood) <= TRAIL, "%.1f degrees off that, and %.1f off one who only stood" % [late, stood])


func _chop(fig: KCharFigure, name: String, full: bool) -> void:
	fig.hold({"R": CHOP[1], "both": true})
	var at := _through(fig, CHOP[0], full)
	var most := [-INF, 0]
	for k in range(1, at.size()):
		for side: String in ["L", "R"]:
			var went: float = (at[k][side] as Vector3).distance_to(at[k - 1][side])
			most = _more(most, (at[k]["elbow_" + side] as Vector3).distance_to(at[k - 1]["elbow_" + side]) - went, k)
	ok("%s: neither elbow goes off without its hand" % name, most[0] <= STRAY, "%.1f cm further than that in a step at most (step %d)" % [most[0] * 100.0, most[1]])
	var back := [0.0, 0]
	for k in range(1, ceili(KCharFigure.KCharFade.TIME / fig.cadence / DT) + 1):
		for side: String in ["L", "R"]:
			var was: Vector3 = at[k - 1][side]
			var now: Vector3 = at[k][side]
			var then: Vector3 = at[k + 1][side]
			back = _more(back, was.distance_to(now) + now.distance_to(then) - was.distance_to(then), k)
	ok("%s: and as it comes in no hand goes away and straight back" % name, back[0] <= BACK, "%.1f cm there and back at most (step %d)" % [back[0] * 100.0, back[1]])


## how much more the left wrist is bent than the haft asks, on average, at most and in which step; and how far in all, on average
func _bent(at: Array) -> Array:
	var most := [-INF, 0]
	var more := 0.0
	var all := 0.0
	for k in at.size():
		var by: float = at[k]["bent"] - at[k]["least"]
		most = _more(most, by, k)
		more += by / at.size()
		all += at[k]["bent"] / at.size()
	return [more, most[0], most[1], all]


## how far they are from where the pose has them: the same moment again, the hold put in place at once
func _late(fig: KCharFigure, full: bool) -> float:
	_nought(fig, full)
	var last := _look(fig)
	fig._seen_at = NAN
	_nought(fig, full)
	return _turned(last, _look(fig))


func _let_go(fig: KCharFigure, name: String, clip: String, tool: String, full: bool, lets_go: bool) -> void:
	fig.body_fix_off = true              # (it keeps the arms off each other, but for a hold of both hands)
	fig.hold({"R": tool, "both": true})
	var at := _through(fig, clip, full)
	fig.hold({"R": tool})
	var one := _through(fig, clip, full)
	fig.body_fix_off = false
	var off := [0.0, 0]
	var turn := [0.0, 0]
	var leap := [0.0, 0]
	for k in at.size():
		off = _more(off, rad_to_deg((at[k]["weapon"] as Quaternion).angle_to(one[k]["weapon"])), k)
		if k > 0:
			turn = _more(turn, _palm(at[k - 1], at[k]), k)
			leap = _more(leap, (at[k]["palm"] as Transform3D).origin.distance_to((at[k - 1]["palm"] as Transform3D).origin), k)
	ok("%s: the weapon is turned as with one hand on it" % name, off[0] <= SAME, "%.1f degrees off that at most (step %d)" % off)
	if lets_go:
		ok("%s: the left hand lets go of it without a flick" % name, turn[0] <= FLICK and leap[0] <= LEAP,
			"%.0f degrees in a step at most (step %d), %.0f cm (step %d)" % [turn[0], turn[1], leap[0] * 100.0, leap[1]])


func _more(most: Array, now: float, k: int) -> Array:
	return [now, k] if now > most[0] else most


func _roll(fig: KCharFigure, name: String, full: bool) -> void:
	var runs := []
	fig.clear_off = true                 # (the arm comes out of the trunk in its own time, whatever the body does)
	for once: bool in [false, true]:
		fig.hold({"R": ROLLS[1], "both": true})
		runs.append(_through(fig, ROLLS[0], full, once))
	fig.clear_off = false
	# (what is behind because the pose itself sends it round its own line faster than ROLL is behind for that, and not for the body's roll)
	var off := [0.0, 0]
	var owed := {}
	for k in range(1, runs[0].size() - FADE):      # (it falls back into the idle's hold in those)
		var parts := ["hand", "forearm", "left elbow"]               # (the right one begins at the clip's, each time it forgets)
		for part: String in parts:
			var goes := _round(runs[1][k - 1]["round"][part], runs[1][k]["round"][part])
			owed[part] = maxf(0.0, float(owed.get(part, 0.0)) + goes - rad_to_deg(KCharFigure.ROLL) * DT)
		for part: String in parts:
			off = _more(off, _round(runs[0][k]["round"][part], runs[1][k]["round"][part]) - float(owed.values().max()), k)
	ok("%s: the left arm goes with a body that rolls over" % name, off[0] <= SAME, "%.1f degrees behind at most (step %d)" % off)


## how far a part of the arms has turned round its line from one step to the next, in degrees, the line's own swing left out
func _round(a: Array, b: Array) -> float:
	var on: Vector3 = Quaternion(a[0], b[0]) * (a[1] as Vector3)
	return rad_to_deg(on.slide(b[0]).angle_to((b[1] as Vector3).slide(b[0])))


## the most any of them is turned from one look to the other, and the left hand every way
func _turned(a: Dictionary, b: Dictionary) -> float:
	return maxf(_palm(a, b), b["round"].keys().map(func(part: String) -> float: return _round(a["round"][part], b["round"][part])).max())


func _palm(a: Dictionary, b: Dictionary) -> float:
	return rad_to_deg((a["palm"] as Transform3D).basis.get_rotation_quaternion().angle_to((b["palm"] as Transform3D).basis.get_rotation_quaternion()))


## Neither hand goes further in one step than its own longest in `plain`: the same clip from the same moment, its hold left alone
## (`more` times as far)
func _no_further(name: String, at: Array, plain: Array, from: int, steps := FADE, more := 1.0) -> void:
	var most := {"L": 0.0, "R": 0.0}
	for way: Array in plain:
		for hand: String in most:
			most[hand] = maxf(most[hand], _longest(way, hand, from, steps))
	var l := _longest(at, "L", from, steps)
	var r := _longest(at, "R", from, steps)
	ok("%s, no hand goes further in a step than the cross-fade has it go" % name, l <= most["L"] * more + 0.0005 and r <= most["R"] * more + 0.0005,
		"left %.1f cm, right %.1f; the fade itself %.1f and %.1f" % [l * 100.0, r * 100.0, most["L"] * 100.0, most["R"] * 100.0])


## One round of a chop, beside the same one with clear_jaw out of it
func _out_of_jaw(fig: KCharFigure, name: String, full: bool, jaw: float) -> void:
	var axe := {"R": "axe", "both": true}
	var chop: Dictionary = fig.clip_data["ual_chop"]
	chop["clear_jaw"] = false
	fig.hold(axe)
	var plain := _through(fig, "ual_chop", full, false, FADE, _steps_of(fig, "ual_chop"))
	chop["clear_jaw"] = true
	fig.hold(axe)
	var at := _through(fig, "ual_chop", full, false, FADE, _steps_of(fig, "ual_chop"))
	var ends := at.size() - FADE
	_no_further("%s: after it ends" % name, at, [plain], ends)
	var deep := 0.0
	var past := 0.0                      # (while the clip comes in)
	for k in range(1, ends):
		if k * DT * fig.cadence <= KCharFigure.KCharFade.TIME:
			past = maxf(past, at[k]["jaw"])
		else:
			deep = maxf(deep, at[k]["jaw"])
	var down: float = minf(plain[ends - 1]["L"].y - at[ends - 1]["L"].y, plain[ends - 1]["R"].y - at[ends - 1]["R"].y)
	ok("%s: in it the support arm is as far out of the jaw as ever, both hands down for it" % name, deep <= jaw and past <= (jaw if full else PAST[fig.body]) and down > 0.3,
		"%.1f mm in it at most, %.1f allowed, and %.1f as it comes in; the hands %.0f cm down at the end" % [deep * 1000.0, jaw * 1000.0, past * 1000.0, down * 100.0])


## From one stroke of a chop into the next and to the end of that, beside the same with clear_jaw out of it
func _next_stroke(fig: KCharFigure, name: String, full: bool, jaw: float) -> void:
	var axe := {"R": "axe", "both": true}
	var chop: Dictionary = fig.clip_data["ual_chop"]
	var one := _steps_of(fig, "ual_chop")
	var runs := []
	for cj: bool in [false, true]:
		chop["clear_jaw"] = cj
		fig.hold(axe)
		runs.append(_through(fig, "ual_chop", full, false, FADE, 2 * one - 1))
	var plain: Array = runs[0]
	var at: Array = runs[1]
	var ends := at.size() - FADE
	var back := [0.0, 0]
	var up := [0.0, 0]                   # (beyond the clip: in the light step a hand goes on forward as it jumps up, which is no there-and-back)
	var down := [0.0, 0]
	var deep := 0.0
	for k in range(1, ends):
		for side: String in ["L", "R"]:
			var was: Vector3 = at[k - 1][side]
			var now: Vector3 = at[k][side]
			var then: Vector3 = at[k + 1][side]
			back = _more(back, was.distance_to(now) + now.distance_to(then) - was.distance_to(then), k)
			var by: float = now.y - was.y - (plain[k][side].y - plain[k - 1][side].y)
			up = _more(up, by, k)
			down = _more(down, -by, k)
		if k >= one:
			deep = maxf(deep, at[k]["jaw"])
	ok("%s: from one stroke into the next no hand goes away and straight back" % name, back[0] <= BACK, "%.1f cm there and back at most (step %d)" % [back[0] * 100.0, back[1]])
	ok("%s: the hands are let up, and taken down, little by little" % name, up[0] <= UP_BY and down[0] <= DOWN_BY,
		"%.1f cm further up than the clip in a step at most (step %d), %.1f further down (step %d)" % [up[0] * 100.0, up[1], down[0] * 100.0, down[1]])
	var low: float = minf(plain[ends - 1]["L"].y - at[ends - 1]["L"].y, plain[ends - 1]["R"].y - at[ends - 1]["R"].y)
	ok("%s: in the next stroke too the support arm is out of the jaw, both hands down for it" % name, deep <= jaw and low > 0.3,
		"%.1f mm in it at most, %.1f allowed; the hands %.0f cm down at the end" % [deep * 1000.0, jaw * 1000.0, low * 100.0])
	# the same again, with a step of no time after each one of the next stroke
	fig.hold(axe)
	_stand(fig, full)
	fig.play("ual_chop")
	var off := 0.0
	for k in range(1, ends):
		_one_step(fig, full)
		if k >= one:
			_nought(fig, full)
			off = maxf(off, _gone(_look(fig), at[k]))
	ok("%s: with a pause after each step of that the hands go the same way" % name, off <= 0.001, "%.2f mm off it at most" % (off * 1000.0))


## The quick draw, beside the same one with both hands on the pistol all along, and with one all along (in the idle too)
func _draw(fig: KCharFigure, name: String, full: bool) -> void:
	var pistol := {"R": "pistol", "both": true}
	var draw: Dictionary = fig.clip_data["pistol_draw"]
	var idle := _idle_data(fig)
	var spans: Array = draw["two_when"]
	# (each once more with nothing carried out of the trunk: that is eased, and comes from elsewhere with one hand than with two)
	var runs := []
	for still: bool in [false, true]:
		fig.clear_off = still
		draw.erase("two_when")
		fig.hold(pistol)
		var both := _through(fig, "pistol_draw", full, false, SLOW)
		draw["two_when"] = []
		idle["two_when"] = []
		fig.hold(pistol)
		var none := _through(fig, "pistol_draw", full, false, SLOW)
		idle.erase("two_when")
		draw["two_when"] = spans
		fig.hold(pistol)
		runs.append([_through(fig, "pistol_draw", full, false, SLOW), both, none])
	fig.clear_off = false
	var at: Array = runs[0][0]
	var two: Array = runs[0][1]
	var one: Array = runs[0][2]
	var ends := at.size() - SLOW
	for part in 2:
		_no_further("%s: %s" % [name, "as it begins" if part == 0 else "after it ends"], at, [two, one], 1 if part == 0 else ends, SLOW, MORE)
	# in the span the hands are where they are with both hands on it all along, outside it where they are with one
	var on := [0.0, 0.0, 0]
	var off := [INF, 0.0, 0]
	for k in range(1, ends):
		var t := k * DT * fig.cadence
		if t >= spans[0][0] + EASE and t <= spans[0][1]:
			on = [maxf(on[0], at[k]["on"]), maxf(on[1], _gone(runs[1][0][k], runs[1][1][k])), on[2] + 1]
		elif (t >= OFF_BY and t <= spans[0][0]) or t >= spans[0][1] + EASE:
			off = [minf(off[0], at[k]["on"]), maxf(off[1], _gone(runs[1][0][k], runs[1][2][k])), off[2] + 1]
	ok("%s: the left hand is on the pistol from %.2f to %.2f s" % [name, spans[0][0] + EASE, spans[0][1]], on[2] > 100 and on[0] <= OFF and on[1] < 0.001,
		"%.1f cm off it at most, %.1f mm from where it is with both hands on it all along (%d steps)" % [on[0] * 100.0, on[1] * 1000.0, on[2]])
	ok("%s: and off it from %.2f to %.2f s and after %.2f" % [name, OFF_BY, spans[0][0], spans[0][1] + EASE], off[2] > 200 and off[0] > BACK and off[1] < 0.001,
		"%.1f cm off it at least, %.1f mm from where it is with one hand all along (%d steps)" % [off[0] * 100.0, off[1] * 1000.0, off[2]])
	var again := 0.0
	for k in range(ends + ceili(ON_BY / DT / fig.cadence), at.size()):
		again = maxf(again, at[k]["on"])
	ok("%s: and on it in the idle before, and again within %.2f s of it" % [name, ON_BY], at[0]["on"] <= OFF and again <= OFF,
		"%.1f cm off it before, %.1f after that" % [at[0]["on"] * 100.0, again * 100.0])


func _gone(a: Dictionary, b: Dictionary) -> float:
	return maxf((a["L"] as Vector3).distance_to(b["L"]), (a["R"] as Vector3).distance_to(b["R"]))


func _idle_data(fig: KCharFigure) -> Dictionary:
	if not fig.clip_data.has("idle"):
		fig.clip_data["idle"] = {}
	return fig.clip_data["idle"]


func _longest(at: Array, hand: String, from: int, steps := FADE) -> float:
	var most := 0.0
	for k in range(from, mini(from + steps, at.size())):
		most = maxf(most, (at[k][hand] as Vector3).distance_to(at[k - 1][hand]))
	return most


func _fist(fig: KCharFigure, name: String, full: bool) -> void:
	fig.hold({})
	var at := _through(fig, "jab_l", full)
	var most := [0.0, 0]
	for k in range(1, at.size()):
		for j in 10:
			var d: float = (at[k]["tips"][j] as Vector3).distance_to(at[k - 1]["tips"][j])
			if d > most[0]:
				most = [d, k]
	ok("%s: the fingers close to a fist and open again without a jump" % name, most[0] <= FINGER,
		"a finger's end goes %.1f cm in a step at most (step %d of %d)" % [most[0] * 100.0, most[1], at.size()])
	# closed when the fade is over, and open again after: as hold() has them at once
	for part in 2:
		_stand(fig, full)
		fig.play("jab_l")
		for k in 20:
			_one_step(fig, full)
		if part == 1:
			while fig._clip == "jab_l":
				_one_step(fig, full)
			for k in 20:
				_one_step(fig, full)
		var was := _tips(fig)
		fig.hold({})
		var off := _apart(was, _tips(fig))
		ok("%s: they are all the way %s in 20 steps" % [name, "closed" if part == 0 else "open"], off < 0.001, "%.1f mm off" % (off * 1000.0))


## Stills of a clip and of the idle, which has another hold, each beside the hands put in place at once at that moment: one
## after the other, and one after another moment of the same clip. Then a pause while the hands are on their way
func _stills(fig: KCharFigure, name: String, full: bool) -> void:
	for c: Array in [["axe_chop", "mace"], ["blunt_swing", "mace"], ["parry_2h", "sword"], ["jab_l", ""], ["ual_get_up", "mace"], [CALM, "spear"], LETS_GO[1]]:
		var clip: String = c[0]
		fig.hold({"R": c[1], "both": true} if c[1] != "" else {})
		fig.body_fix_off = true              # (the arms' way out of the body goes by the clip's own time: it is not the hold's)
		if not full:
			_one_step(fig, full)             # (what the full steps before did to the spine is undone at the start of one of these)
		var own := {"idle": [], clip: []}
		for of: String in own:
			for i in STILLS:
				_still(fig, of, i)
				if full:
					fig._after_clip(-1.0)
				else:
					# (how one of a crowd carries himself comes before the hold, as in step_crowd_lod)
					if fig._on_legs() and not fig._is_down() and not fig._is_low():
						fig._posture_crowd(-1.0)
					else:
						fig._bears_itself(-1.0, false)
					fig._grip(-1.0)
					fig._two_hands(-1.0)
				own[of].append(_look(fig))
		var off := 0.0
		var turned := 0.0
		for i in STILLS:
			for one: Array in [["idle", i], [clip, i], [clip, STILLS - 1 - i]]:
				_still(fig, one[0], one[1])
				_nought(fig, full)
				off = maxf(off, _hold_off(_look(fig), own[one[0]][one[1]], c[1] != ""))
				if c[1] != "":
					turned = maxf(turned, _turned(_look(fig), own[one[0]][one[1]]))
		ok("%s %s, %s: the hold of its own moment, whatever was shown before" % [name, clip, _how(full)], off <= STILL and turned <= SAME,
			"%.1f cm off it, an arm %.1f degrees" % [off * 100.0, turned])
		fig.body_fix_off = false
		_stand(fig, full)
		fig.play(clip)
		for k in 6:
			_one_step(fig, full)
		# (the first step of no time moves the pose a little: the player's fade is half a step behind in it. Not the hold;
		# but a hand on its way between the ground and the haft goes with both)
		var was := _look(fig)
		_nought(fig, full)
		var first := _look(fig)
		_nought(fig, full)
		_nought(fig, full)
		var held := _hold_off(was, first, c[1] != "")
		var last := _look(fig)
		var after := (first["L"] as Vector3).distance_to(last["L"])
		ok("%s %s in a pause, %s: the hands stay where they are on their way" % [name, clip, _how(full)],
			(held <= 0.005 or clip == "ual_get_up") and after <= 0.001 and _turned(first, last) <= 0.1,
			"the hold %.1f mm off, the left hand %.1f in two steps more, an arm turned %.1f degrees" % [held * 1000.0, after * 1000.0, _turned(first, last)])


## a clip put at one of its STILLS moments, without a fade (a step of no time never moves one on), as the lab's slider does
func _still(fig: KCharFigure, clip: String, i: int) -> void:
	if fig._clip != clip:
		fig.player.stop()
		fig.play(clip)
	fig._pose_fade = KCharFigure.POSTURE_FADE
	fig._blade_kept.clear()              # (the wrist's turn that keeps a weapon's head out of the body: not the hold's either)
	fig.player.seek(fig.player.get_animation(clip).length * (0.02 + 0.96 * float(i) / float(STILLS - 1)), true)


func _nought(fig: KCharFigure, full: bool) -> void:
	if full:
		fig._process(0.0)
	else:
		fig.step_crowd_lod(0.0, true)


## how far one hold is from another: the left hand along the haft and off it, the fingers each in its own hand
func _hold_off(a: Dictionary, b: Dictionary, haft: bool) -> float:
	var d := _apart(a["tips"], b["tips"])
	return maxf(d, Vector2(a["along"], a["off"]).distance_to(Vector2(b["along"], b["off"]))) if haft else d


## hold() and rest_pose(), called with the hands on their way: nothing is remembered
func _at_once(fig: KCharFigure, body: String) -> void:
	var lead := Vector3(fig.props["sword"]["support"][0], fig.props["sword"]["support"][1], fig.props["sword"]["support"][2])
	fig.hold({"R": "sword", "both": true})
	_stand(fig, true)
	fig.play("parry_2h")
	for k in 5:
		_one_step(fig, true)
	fig.hold({"R": "axe", "both": true})
	var axe := _look(fig)
	ok("%s: an axe taken in the middle of the parry's change of hands: the left hand is on its haft at once" % body,
		axe["off"] <= OFF and axe["apart"] >= NEAR, "%.1f cm off it, %.1f from the right hand" % [axe["off"] * 100.0, axe["apart"] * 100.0])
	fig.hold({"R": "sword", "both": true})
	var sword := _look(fig)
	var slid: Vector3 = (fig._holders["R"].get_child(0) as Node3D).position
	ok("%s: and with the sword again it leads at once, the sword slid along" % body,
		sword["along"] > NEAR and sword["off"] <= OFF and slid.distance_to(lead * -0.5) < 0.001,
		"%.1f cm along the hilt, the sword %.1f cm" % [sword["along"] * 100.0, slid.length() * 100.0])
	fig.play("idle")
	for k in 5:
		_one_step(fig, true)
	fig.play("")
	fig.rest_pose()
	var rest := _look(fig)
	slid = (fig._holders["R"].get_child(0) as Node3D).position
	ok("%s: the rest pose in the middle of the way back has it behind at once" % body,
		rest["along"] < -NEAR and rest["off"] <= OFF and slid.length() < 0.001,
		"%.1f cm along the hilt, the sword %.1f cm" % [rest["along"] * 100.0, slid.length() * 100.0])
	# half way round, to the last digit, is no place to stay
	fig.hold({"R": "mace", "both": true})
	_stand(fig, true)
	fig.set("_two_way", 0.0)
	for k in FADE:
		_one_step(fig, true)
	var on := _look(fig)
	ok("%s: a left hand just half way round goes on to a side" % body, on["off"] <= OFF, "%.1f cm off the haft" % (on["off"] * 100.0))
	# a clip begun with the thing just taken has nothing to come over from
	fig.hold({})
	_stand(fig, true)
	fig.hold({"R": "sword", "both": true})
	fig.play("parry_2h")
	_one_step(fig, true)
	var taken := _look(fig)
	ok("%s: a sword taken as the parry begins: the left hand leads from the first step" % body, taken["along"] > NEAR and taken["off"] <= OFF,
		"%.1f cm along the hilt, %.1f off it" % [taken["along"] * 100.0, taken["off"] * 100.0])
	# and a figure too far off for a grip, met again while the hand was on its way
	for c: Array in [["blunt_swing", "mace"], ["parry_2h", "sword"]]:
		fig.hold({"R": c[1], "both": true})
		_stand(fig, false)
		fig.play(c[0])
		for k in 6:
			_one_step(fig, false)
		fig.step_crowd_lod(DT, false)
		_one_step(fig, false)
		var met := _look(fig)
		ok("%s: one of the crowd met again from far off in %s has the left hand in its place at once" % [body, c[0]],
			met["off"] <= OFF and met["apart"] >= NEAR and (c[1] == "mace" or met["along"] > NEAR),
			"%.1f cm along the haft, %.1f off it, %.1f from the right hand" % [met["along"] * 100.0, met["off"] * 100.0, met["apart"] * 100.0])
	# nor are the arms on their way round then: they are as in a step that remembers nothing of the last one's
	for how: String in ["taken", "met again"]:
		var seen := []
		for once: bool in [false, true]:
			fig.hold({"R": "sword", "both": true})
			_stand(fig, false)
			fig.play("ual_sword_c")
			for k in 20:
				_one_step(fig, false)
			if how == "taken":
				fig.hold({"R": "axe", "both": true})
			else:
				for k in 6:
					fig.step_crowd_lod(DT, false)
			if once:
				_forget(fig)
			_one_step(fig, false)
			seen.append(_look(fig))
		var late := _turned(seen[0], seen[1])
		ok("%s: %s in the middle of a swing: the arms are where the pose has them from the first step" % [body, "an axe taken" if how == "taken" else "one of the crowd met again"],
			late <= SAME, "%.1f degrees off that" % late)
	# and to be told again to hold what one holds turns none
	fig.hold({"R": "mace", "both": true})
	_stand(fig, false)
	var most := [0.0, 0]
	for k in 60:
		_one_step(fig, false)
		if k % 10 == 0:
			var was := _look(fig)
			fig.hold({"R": "mace", "both": true})
			_one_step(fig, false)
			most = _more(most, _turned(was, _look(fig)), k)
	ok("%s: hold() again with the mace it stands there with: the arms stay as they are" % body, most[0] <= SPIN, "one turned %.0f degrees at most (step %d)" % most)
	fig.hold({})


## struck down at once in the middle of a clip with another hold, and stepped once (krator/party/kparty_combat.gd unboard,
## esper/es_dead.gd): the hands as they are after FADE steps more
func _laid(fig: KCharFigure, body: String, full: bool) -> void:
	var worst := [0.0, ""]
	for c: Array in [["axe_chop", "mace", 22], ["blunt_swing", "warhammer", 25], ["parry_2h", "sword", 25], ["jab_l", "", 20]]:
		fig.hold({"R": c[1], "both": true} if c[1] != "" else {})
		_stand(fig, full)
		fig.play(c[0])
		for k in int(c[2]):
			_one_step(fig, full)
		fig.play("knock_down")
		fig.stay_at_end()
		_one_step(fig, full)
		var once := _look(fig)
		for k in FADE:
			_one_step(fig, full)
		var off := _hold_off(once, _look(fig), c[1] != "")
		if off > worst[0]:
			worst = [off, c[0]]
	ok("%s: laid down at once, %s: the hold it keeps, from the first step" % [body, _how(full)], fig.lying and worst[0] <= 0.005,
		"%.1f cm off it at most (%s)" % [worst[0] * 100.0, worst[1]])
	fig.hold({})


## a host that lays the thing elsewhere after each step (KCharFigure.aim_hold: the shoulder launcher)
func _over(fig: KCharFigure, body: String, full: bool) -> void:
	var c: Array = LETS_GO[0]
	var seen := []
	for laid: bool in [false, false, true]:              # (the first to have the same step before the other two)
		fig.hold({"R": c[1], "both": true})
		_stand(fig, full)
		fig.play(c[0])
		seen.append([])
		for k in LOOP:
			_one_step(fig, full)
			seen[-1].append(_look(fig))
			if laid:
				var grip := fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone("RightHand")) * fig._grip_t("R")
				fig.aim_hold(Transform3D(grip.basis.rotated(Vector3.UP, 0.8), grip.origin + Vector3.UP * 0.2), Vector3.DOWN, Vector3.DOWN, 0.5)
	var off := 0.0
	var turned := 0.0
	for k in LOOP:
		off = maxf(off, _hold_off(seen[1][k], seen[2][k], true))
		turned = maxf(turned, _turned(seen[1][k], seen[2][k]))
	ok("%s: %s laid elsewhere by a host after each step of %s, %s: the next one goes on from its own hold" % [body, _a(c[1]), c[0], _how(full)],
		off <= STILL and turned <= SAME, "%.1f cm off that, an arm %.1f degrees" % [off * 100.0, turned])
	fig.hold({})


## the Ancients' launcher, which its host lays on the shoulder after each step
func _tube(fig: KCharFigure, name: String, full: bool) -> void:
	var host := KDestructLauncherArm.new()
	var most := {}
	var bent := [0.0, 0.0, ""]
	var off := 0.0
	for clip: String in TUBE_IN:
		fig.hold({"R": TUBE, "both": true})
		_stand(fig, full)
		fig.play(clip)
		var at := []
		for k in LOOP:
			_one_step(fig, full)
			var laid: Array = host.lay(fig)
			off = maxf(off, laid[1])
			at.append(_look(fig))
			for part: String in ["hand", "forearm", "left elbow"]:
				if k > 0:
					var by := _round(at[k - 1]["round"][part], at[k]["round"][part])
					if not most.has(part) or by > most[part][0]:
						most[part] = [by, clip, k]
		var now := _bent(at)
		if now[1] > bent[0]:
			bent = [now[1], now[3], "%s, step %d" % [clip, now[2]]]
	ok("%s: neither the left hand, its forearm nor its elbow spins" % name, off < 0.01 and most.values().all(func(m: Array) -> bool: return m[0] <= SPIN),
		"degrees in a step at most: %s" % ", ".join(most.keys().map(func(part: String) -> String: return "%s %.0f (%s, step %d)" % [part, most[part][0], most[part][1], most[part][2]])))
	ok("%s: the left wrist is bent no more than the tube asks" % name, bent[0] <= BENT, "%.1f degrees more at most (%s), and %.0f in all on average there" % [bent[0], bent[2], bent[1]])
	fig.hold({})


## What a clip had of clear_jaw or two_when is on its way out in the next one. Nothing is left of it in the step after hold(), in
## the rest pose, once the figure was too far off for a grip, or if the thing was only taken as the next clip began: the hands
## are where they are when the first clip never had it
func _dropped(fig: KCharFigure, body: String) -> void:
	_idle_data(fig)
	for c: Dictionary in [
			{"name": "after ual_chop with an axe", "tool": "axe", "of": "ual_chop", "for": 0.97, "to": "idle", "key": "clear_jaw", "never": null},
			{"name": "after pistol_draw", "tool": "pistol", "of": "pistol_draw", "for": 1.5, "to": "idle", "key": "two_when", "never": null},
			{"name": "as pistol_draw begins", "tool": "pistol", "of": "idle", "for": 0.0, "to": "pistol_draw", "key": "two_when", "never": []}]:
		var of: Dictionary = fig.clip_data[c["of"]]
		var had: Variant = of.get(c["key"])
		for how: String in ["on its way", "the step after hold()", "the rest pose", "met again from far off", "the thing just taken"]:
			var at := _change(fig, c, how)
			_put(of, c["key"], c["never"])
			var d := _gone(at, _change(fig, c, how))
			_put(of, c["key"], had)
			if how == "on its way":
				ok("%s: %s, the hold of the clip before goes little by little" % [body, c["name"]], d > BACK, "%.1f cm of it left in the sixth step" % (d * 100.0))
			else:
				ok("%s: %s, %s: nothing is left of it" % [body, c["name"], how], d < 0.001, "%.1f mm" % (d * 1000.0))
	# and at once: hold() itself, and a host that lays the pistol where it wants it after each step (aim_hold)
	for how: String in ["hold()", "aim_hold()"]:
		_change(fig, {"tool": "pistol", "of": "pistol_draw", "for": 1.5, "to": "idle"}, "on its way")
		var before: float = _look(fig)["on"]
		if how == "hold()":
			fig.hold({"R": "pistol", "both": true})
		else:
			fig.aim_hold(fig.skeleton.global_transform * fig.skeleton.get_bone_global_pose(fig.skeleton.find_bone("RightHand")) * fig._grip_t("R"))
		var after: float = _look(fig)["on"]
		ok("%s: after pistol_draw, %s: the left hand is on the pistol at once" % [body, how], before > BACK and after <= OFF,
			"%.1f cm off it before, %.1f after" % [before * 100.0, after * 100.0])
	fig.hold({})


## one clip for a while with a thing in both hands, and six steps of the next
func _change(fig: KCharFigure, c: Dictionary, how: String) -> Dictionary:
	var held := {"R": c["tool"], "both": true}
	fig.hold(held)
	_stand(fig, true)
	if c["of"] != "idle":
		fig.play(c["of"])
		for k in roundi(c["for"] / DT):
			_one_step(fig, true)
	if how == "the thing just taken":
		fig.hold(held)
	fig.play(c["to"])
	for k in 6:
		_one_step(fig, true)
	match how:
		"the step after hold()":
			fig.hold(held)
			_one_step(fig, true)
		"the rest pose":
			fig.play("")
		"met again from far off":
			fig.step_crowd_lod(DT, false)
			_one_step(fig, false)
	return _look(fig)


func _put(d: Dictionary, key: String, v: Variant) -> void:
	if v == null:
		d.erase(key)
	else:
		d[key] = v


# ---- steps and measures

func _one_step(fig: KCharFigure, full: bool) -> void:
	if full:
		fig._process(DT)
	else:
		fig.step_crowd_lod(DT, true)


## the next step takes the arms' turns as the pose has them
func _forget(fig: KCharFigure) -> void:
	for what: String in ["_eased", "_going"]:
		if fig.get(what) != null:
			(fig.get(what) as Dictionary).clear()


## in the idle, always at the same moment of it, the hands come to rest
func _stand(fig: KCharFigure, full: bool) -> void:
	fig.looping = "idle"
	fig.play("idle")
	fig.player.seek(0.0, true)
	for k in FADE:
		_one_step(fig, full)


## from the idle through a clip that plays once, or LOOP steps of one that does not, and FADE steps on: how the hands are at
## each step, the idle's last one first (after, most: other numbers of them). once: the arms where the pose has them at once, in every one of them
func _through(fig: KCharFigure, clip: String, full: bool, once := false, after := FADE, most := 0) -> Array:
	_stand(fig, full)
	var at := [_look(fig)]
	fig.play(clip)
	if most == 0:
		most = LOOP if fig.player.get_animation(clip).loop_mode != Animation.LOOP_NONE else 2000
	while fig._clip == clip and at.size() < most:
		if once:
			_forget(fig)
		_one_step(fig, full)
		at.append(_look(fig))
	if fig._clip == clip:
		fig.play("idle")
	for k in after:
		if once:
			_forget(fig)
		_one_step(fig, full)
		at.append(_look(fig))
	return at


## the looks at one round of a clip, the one before it too
func _steps_of(fig: KCharFigure, clip: String) -> int:
	return roundi(fig.player.get_animation(clip).length / fig.cadence / DT) + 1


## both hands and elbows where they are, how the left hand and forearm are turned; the left grip in the right one's frame
## (along the haft, off it, how far apart); the gap between the forearms; the fingers' ends, each seen from its hand; and as
## the chest sees them, what turns round a line of its own (the line, and which way it points), the left hand and the
## weapon's turn; and how far the left wrist is bent, in degrees, and how far it is at the least with the haft at that angle
## to the forearm: the hand can go round the haft, and no other way. And how far the left grip is off the prop's support, and how
## deep the support arm is in the jaw
func _look(fig: KCharFigure) -> Dictionary:
	var sk := fig.skeleton
	var at := {}
	for n: String in ["Spine2", "LeftArm", "RightArm", "LeftHand", "RightHand", "LeftForeArm", "RightForeArm", "LeftHandMiddle1"]:
		at[n] = sk.get_bone_global_pose(sk.find_bone(n))
		if not (at[n] as Transform3D).is_finite():
			broken += 1
	var c: Basis = (at["Spine2"] as Transform3D).basis.orthonormalized().inverse()
	var on: Basis = c * (at["LeftHand"] * fig._grip_t("L")).basis
	var fore: Vector3 = c * (at["LeftHand"].origin - at["LeftForeArm"].origin)
	var knuckles: Vector3 = c * (at["LeftHandMiddle1"].origin - at["LeftHand"].origin)
	var way := {"hand": [on.y, on.z], "forearm": [fore.normalized(), c * at["LeftForeArm"].basis.x]}
	for side: String in ["Left", "Right"]:
		var from: Vector3 = at[side + "Arm"].origin
		way[side.to_lower() + " elbow"] = [(c * (at[side + "Hand"].origin - from)).normalized(), c * (at[side + "ForeArm"].origin - from)]
	var by: Vector3 = (at["RightHand"] * fig._grip_t("R")).affine_inverse() * (at["LeftHand"] * fig._grip_t("L")).origin
	var gap := Geometry3D.get_closest_points_between_segments(at["LeftForeArm"].origin, at["LeftHand"].origin, at["RightForeArm"].origin, at["RightHand"].origin)
	var sp := fig._support()
	var held_at := INF
	if sp.size() == 6:
		held_at = by.distance_to(Geometry3D.get_closest_point_to_segment(by, Vector3(sp[0], sp[1], sp[2]), Vector3(sp[3], sp[4], sp[5])))
	var to := sk.global_transform
	return {"L": to * at["LeftHand"].origin, "R": to * at["RightHand"].origin, "elbow_L": to * at["LeftForeArm"].origin, "elbow_R": to * at["RightForeArm"].origin,
		"turn": (to.basis * at["LeftHand"].basis).get_rotation_quaternion(), "arm": (to.basis * at["LeftForeArm"].basis).get_rotation_quaternion(),
		"along": by.y, "off": Vector2(by.x, by.z).length(), "apart": by.length(), "on": held_at, "jaw": fig.jaw_need, "fore": gap[0].distance_to(gap[1]), "tips": _tips(fig), "round": way,
		"palm": Transform3D(c * at["LeftHand"].basis, c * (at["LeftHand"].origin - at["Spine2"].origin)), "weapon": (c * at["RightHand"].basis).get_rotation_quaternion(),
		"bent": rad_to_deg(fore.angle_to(knuckles)), "least": rad_to_deg(absf(fore.angle_to(on.y) - knuckles.angle_to(on.y)))}


func _tips(fig: KCharFigure) -> Array:
	var sk := fig.skeleton
	var out := []
	for side: String in ["LeftHand", "RightHand"]:
		var from := sk.get_bone_global_pose(sk.find_bone(side)).affine_inverse()
		for n: String in ["Thumb3", "Index3", "Middle3", "Ring3", "Pinky3"]:
			out.append(from * sk.get_bone_global_pose(sk.find_bone(side + n)).origin)
	return out


func _apart(a: Array, b: Array) -> float:
	var most := 0.0
	for j in a.size():
		most = maxf(most, (a[j] as Vector3).distance_to(b[j]))
	return most
