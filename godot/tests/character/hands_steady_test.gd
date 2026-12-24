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
## with the setting out of it. In the middle of them the hold is what it was: the arm as far out of the jaw, the hand on the
## pistol in that span and only there.
## And hold() and rest_pose() still put everything in its place at once, whatever was on its way, and a clip begun with hold()
## has its hold from the first step.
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
const SLOW := 60                 # and for the pistol, whose left hand is longer on its way than the fade
const JAW := {"mpfb_male": [0.002, 0.092], "mpfb_female": [0.004, 0.0045]}   # metres the support arm is still in the jaw at most in a chop, stepped in full and in the light step: what it was while clear_jaw came and went at once
const OFF_BY := 0.8              # seconds into pistol_draw by which the left hand is off the pistol
const EASE := 0.25               # and that it takes on and off it round the span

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
			_parry(fig, "%s: parry_2h with a sword, %s" % [body, _how(full)], full)
			_chop(fig, "%s: ual_chop with an axe, %s" % [body, _how(full)], full, JAW[body][0 if full else 1])
			_draw(fig, "%s: pistol_draw with a pistol, %s" % [body, _how(full)], full)
			_fist(fig, "%s: jab_l, %s" % [body, _how(full)], full)
		_at_once(fig, body)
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
	for tool: String in TOOLS + ["axe", "spear", "sword", "pistol"]:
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


## Neither hand goes further in one step than its own longest in `plain`: the same clip from the same moment, its hold left alone
func _no_further(name: String, at: Array, plain: Array, from: int, steps := FADE) -> void:
	var most := {"L": 0.0, "R": 0.0}
	for way: Array in plain:
		for hand: String in most:
			most[hand] = maxf(most[hand], _longest(way, hand, from, steps))
	var l := _longest(at, "L", from, steps)
	var r := _longest(at, "R", from, steps)
	ok("%s, no hand goes further in a step than the cross-fade has it go" % name, l <= most["L"] + 0.0005 and r <= most["R"] + 0.0005,
		"left %.1f cm, right %.1f; the fade itself %.1f and %.1f" % [l * 100.0, r * 100.0, most["L"] * 100.0, most["R"] * 100.0])


## One round of a chop, beside the same one with clear_jaw out of it
func _chop(fig: KCharFigure, name: String, full: bool, jaw: float) -> void:
	var axe := {"R": "axe", "both": true}
	var chop: Dictionary = fig.clip_data["ual_chop"]
	chop["clear_jaw"] = false
	fig.hold(axe)
	var plain := _through(fig, "ual_chop", full)
	chop["clear_jaw"] = true
	fig.hold(axe)
	var at := _through(fig, "ual_chop", full)
	var ends := at.size() - FADE
	_no_further("%s: after it ends" % name, at, [plain], ends)
	var deep := 0.0
	for k in range(1, ends):
		deep = maxf(deep, at[k]["jaw"])
	var down: float = minf(plain[ends - 1]["L"].y - at[ends - 1]["L"].y, plain[ends - 1]["R"].y - at[ends - 1]["R"].y)
	ok("%s: in it the support arm is as far out of the jaw as ever, both hands down for it" % name, deep <= jaw and down > 0.3,
		"%.1f mm in it at most, %.1f allowed; the hands %.0f cm down at the end" % [deep * 1000.0, jaw * 1000.0, down * 100.0])


## The quick draw, beside the same one with both hands on the pistol all along, and with one all along (in the idle too)
func _draw(fig: KCharFigure, name: String, full: bool) -> void:
	var pistol := {"R": "pistol", "both": true}
	var draw: Dictionary = fig.clip_data["pistol_draw"]
	var idle := _idle_data(fig)
	var spans: Array = draw["two_when"]
	draw.erase("two_when")
	fig.hold(pistol)
	var two := _through(fig, "pistol_draw", full, SLOW)
	draw["two_when"] = []
	idle["two_when"] = []
	fig.hold(pistol)
	var one := _through(fig, "pistol_draw", full, SLOW)
	idle.erase("two_when")
	draw["two_when"] = spans
	fig.hold(pistol)
	var at := _through(fig, "pistol_draw", full, SLOW)
	var ends := at.size() - SLOW
	for part in 2:
		_no_further("%s: %s" % [name, "as it begins" if part == 0 else "after it ends"], at, [two, one], 1 if part == 0 else ends, SLOW)
	# in the span the hands are where they are with both hands on it all along, outside it where they are with one
	var on := [0.0, 0.0, 0]
	var off := [INF, 0.0, 0]
	for k in range(1, ends):
		var t := k * DT * fig.cadence
		if t >= spans[0][0] + EASE and t <= spans[0][1]:
			on = [maxf(on[0], at[k]["on"]), maxf(on[1], _gone(at[k], two[k])), on[2] + 1]
		elif (t >= OFF_BY and t <= spans[0][0]) or t >= spans[0][1] + EASE:
			off = [minf(off[0], at[k]["on"]), maxf(off[1], _gone(at[k], one[k])), off[2] + 1]
	ok("%s: the left hand is on the pistol from %.2f to %.2f s" % [name, spans[0][0] + EASE, spans[0][1]], on[2] > 100 and on[0] <= OFF and on[1] < 0.001,
		"%.1f cm off it at most, %.1f mm from where it is with both hands on it all along (%d steps)" % [on[0] * 100.0, on[1] * 1000.0, on[2]])
	ok("%s: and off it from %.2f to %.2f s and after %.2f" % [name, OFF_BY, spans[0][0], spans[0][1] + EASE], off[2] > 200 and off[0] > BACK and off[1] < 0.001,
		"%.1f cm off it at least, %.1f mm from where it is with one hand all along (%d steps)" % [off[0] * 100.0, off[1] * 1000.0, off[2]])
	ok("%s: and on it in the idle before and after" % name, at[0]["on"] <= OFF and at[at.size() - 1]["on"] <= OFF,
		"%.1f cm off it before, %.1f after" % [at[0]["on"] * 100.0, at[at.size() - 1]["on"] * 100.0])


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


## in the idle, always at the same moment of it, the hands come to rest
func _stand(fig: KCharFigure, full: bool) -> void:
	fig.looping = "idle"
	fig.play("idle")
	fig.player.seek(0.0, true)
	for k in FADE:
		_one_step(fig, full)


## from the idle through a clip that plays once, or one round of a loop, and on into the idle for `after` steps: how the hands
## are at each step, the idle's last one first
func _through(fig: KCharFigure, clip: String, full: bool, after := FADE) -> Array:
	_stand(fig, full)
	var at := [_look(fig)]
	fig.play(clip)
	var loops := fig.looping == clip
	var steps := _round(fig, clip) if loops else 2000
	while fig._clip == clip and at.size() <= steps:
		_one_step(fig, full)
		at.append(_look(fig))
	if loops:
		fig.play("idle")
	for k in after:
		_one_step(fig, full)
		at.append(_look(fig))
	return at


## the steps of one round of a clip
func _round(fig: KCharFigure, clip: String) -> int:
	return roundi(fig.player.get_animation(clip).length / fig.cadence / DT)


## both hands where they are; the left grip in the right one's frame (along the haft, off it, how far apart), and how far it is
## off the prop's support; the gap between the forearms; how deep the support arm is in the jaw; the fingers' ends, each seen
## from its hand
func _look(fig: KCharFigure) -> Dictionary:
	var sk := fig.skeleton
	var at := {}
	for n: String in ["LeftHand", "RightHand", "LeftForeArm", "RightForeArm"]:
		at[n] = sk.get_bone_global_pose(sk.find_bone(n))
	var by: Vector3 = (at["RightHand"] * fig._grip_t("R")).affine_inverse() * (at["LeftHand"] * fig._grip_t("L")).origin
	var gap := Geometry3D.get_closest_points_between_segments(at["LeftForeArm"].origin, at["LeftHand"].origin, at["RightForeArm"].origin, at["RightHand"].origin)
	var sp := fig._support()
	var on := INF
	if sp.size() == 6:
		on = by.distance_to(Geometry3D.get_closest_point_to_segment(by, Vector3(sp[0], sp[1], sp[2]), Vector3(sp[3], sp[4], sp[5])))
	return {"L": sk.transform * at["LeftHand"].origin, "R": sk.transform * at["RightHand"].origin, "along": by.y, "off": Vector2(by.x, by.z).length(),
		"apart": by.length(), "on": on, "fore": gap[0].distance_to(gap[1]), "jaw": fig.jaw_need, "tips": _tips(fig)}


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
