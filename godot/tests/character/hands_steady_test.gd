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
## right one, and the forearms stay apart. A fist closes and opens without a jump. And hold() and rest_pose() still put
## everything in its place at once, whatever was on its way, and a clip begun with hold() has its hold from the first step.
## A still (the clip put at a moment of it and a step of no time: the Character Lab's slider, clip_strip_shots.gd) has that
## moment's hold, whatever was shown before; and in a step of no time with the clip where it was, a pause, nothing moves.
## So has one laid down at once where its fall ends, which its host may step once and no more (KCharFigure.stay_at_end).
## Up from the ground with a mace, a sword and a spear, from a fall on the back or the face and from where a blow threw it
## (KRagdoll), the clip as it is and cut short by a guard as a fight has it: the left hand leans on the ground as the clip has
## it do, then comes onto the haft; neither hand nor elbow jumps, the hand does not spin or go into the ground, and it holds on
## in the end. (Put on the haft from the first step on, it went as far as 80 cm in that, turned half way round.) The limits
## are what the same get-ups keep to with nothing in the hands.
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
const FIRST := 0.03              # metres a hand or an elbow may go before the get-up begins and in its first step,
const RISE := 0.2                # and in any step after (the body goes from lying to standing)
const TURN := 30.0               # degrees the left hand may turn in one step of it
const OPEN := 0.05               # metres its fingers open to lean on the ground, at least

var f := 0
var fails := 0
var passes := 0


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
		var fig := _figure(body)
		for full: bool in [true, false]:
			for clip: String in ["axe_chop", "blunt_swing"]:
				for tool: String in TOOLS:
					_swing(fig, "%s: %s with %s, %s" % [body, clip, _a(tool), _how(full)], clip, tool, full)
			for tool: String in ["mace", "axe", "spear"]:
				_idle(fig, "%s: the idle with %s, %s" % [body, _a(tool), _how(full)], tool, full)
			for tool: String in ["mace", "sword", "spear"]:
				_up(fig, "%s: up from the ground with %s, %s" % [body, _a(tool), _how(full)], tool, full)
			_parry(fig, "%s: parry_2h with a sword, %s" % [body, _how(full)], full)
			_fist(fig, "%s: jab_l, %s" % [body, _how(full)], full)
			_stills(fig, "%s: a still of" % body, full)
		_at_once(fig, body)
		for full: bool in [true, false]:
			_laid(fig, body, full)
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
	for tool: String in TOOLS + ["axe", "spear", "sword"]:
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
	_held(name, at)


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
	parry["lead_left"] = false
	var behind := _through(fig, "parry_2h", full)
	parry["lead_left"] = true
	idle["lead_left"] = true
	var before := _through(fig, "parry_2h", full)
	idle.erase("lead_left")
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
			maxf(l, r) <= own[part] + 0.0005, "left %.1f cm, right %.1f; the fade itself %.1f" % [l * 100.0, r * 100.0, own[part] * 100.0])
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
	fig.looping = fall
	fig.player.get_animation(fall).loop_mode = Animation.LOOP_NONE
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
	for c: Array in [["axe_chop", "mace"], ["blunt_swing", "mace"], ["parry_2h", "sword"], ["jab_l", ""], ["ual_get_up", "mace"]]:
		var clip: String = c[0]
		fig.hold({"R": c[1], "both": true} if c[1] != "" else {})
		fig.body_fix_off = true              # (the arms' way out of the body goes by the clip's own time: it is not the hold's)
		var own := {"idle": [], clip: []}
		for of: String in own:
			for i in STILLS:
				_still(fig, of, i)
				if full:
					fig._after_clip(-1.0)
				else:
					fig._grip(-1.0)
					fig._two_hands(-1.0)
				own[of].append(_look(fig))
		var off := 0.0
		for i in STILLS:
			for one: Array in [["idle", i], [clip, i], [clip, STILLS - 1 - i]]:
				_still(fig, one[0], one[1])
				_nought(fig, full)
				off = maxf(off, _hold_off(_look(fig), own[one[0]][one[1]], c[1] != ""))
		ok("%s %s, %s: the hold of its own moment, whatever was shown before" % [name, clip, _how(full)], off <= STILL, "%.1f cm off it" % (off * 100.0))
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
		var after := (first["L"] as Vector3).distance_to(_look(fig)["L"])
		ok("%s %s in a pause, %s: the hands stay where they are on their way" % [name, clip, _how(full)], (held <= 0.005 or clip == "ual_get_up") and after <= 0.001,
			"the hold %.1f mm off, the left hand %.1f in two steps more" % [held * 1000.0, after * 1000.0])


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


# ---- steps and measures

func _one_step(fig: KCharFigure, full: bool) -> void:
	if full:
		fig._process(DT)
	else:
		fig.step_crowd_lod(DT, true)


## in the idle, always at the same moment of it, the hands come to rest
func _stand(fig: KCharFigure, full: bool) -> void:
	fig.looping = "idle"
	fig.play("idle")
	fig.player.seek(0.0, true)
	for k in FADE:
		_one_step(fig, full)


## from the idle through a clip that plays once, and FADE steps on: how the hands are at each step, the idle's last one first
func _through(fig: KCharFigure, clip: String, full: bool) -> Array:
	_stand(fig, full)
	var at := [_look(fig)]
	fig.play(clip)
	while fig._clip == clip and at.size() < 2000:
		_one_step(fig, full)
		at.append(_look(fig))
	for k in FADE:
		_one_step(fig, full)
		at.append(_look(fig))
	return at


## both hands and elbows where they are, how the left hand and forearm are turned; the left grip in the right one's frame
## (along the haft, off it, how far apart); the gap between the forearms; the fingers' ends, each seen from its hand
func _look(fig: KCharFigure) -> Dictionary:
	var sk := fig.skeleton
	var at := {}
	for n: String in ["LeftHand", "RightHand", "LeftForeArm", "RightForeArm"]:
		at[n] = sk.get_bone_global_pose(sk.find_bone(n))
	var by: Vector3 = (at["RightHand"] * fig._grip_t("R")).affine_inverse() * (at["LeftHand"] * fig._grip_t("L")).origin
	var gap := Geometry3D.get_closest_points_between_segments(at["LeftForeArm"].origin, at["LeftHand"].origin, at["RightForeArm"].origin, at["RightHand"].origin)
	var to := sk.global_transform
	return {"L": to * at["LeftHand"].origin, "R": to * at["RightHand"].origin, "elbow_L": to * at["LeftForeArm"].origin, "elbow_R": to * at["RightForeArm"].origin,
		"turn": (to.basis * at["LeftHand"].basis).get_rotation_quaternion(), "arm": (to.basis * at["LeftForeArm"].basis).get_rotation_quaternion(),
		"along": by.y, "off": Vector2(by.x, by.z).length(), "apart": by.length(), "fore": gap[0].distance_to(gap[1]), "tips": _tips(fig)}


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
