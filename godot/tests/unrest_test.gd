extends SceneTree
## KUnrest (krator/unrest.gd): a settlement's unrest as a bowl. Headless:
##   godot --headless --path godot --script res://tests/unrest_test.gd
const KUnrest := preload("res://krator/unrest.gd")
var passed := 0
var failed := 0


func ok(what: String, cond: bool, note: String = "") -> void:
	if cond:
		passed += 1
		print("PASS  ", what)
	else:
		failed += 1
		print("FAIL  ", what, "  (", note, ")")


func _run(u: KUnrest, hours: int, t0: float) -> float:
	var t := t0
	for i in range(hours):
		t += 60.0
		u.step(60.0, t)
	return t


func _kinds(events: Array) -> Array:
	var out: Array = []
	for e: Dictionary in events:
		out.append(str(e["kind"]) + (":" + str(e["to"]) if e.has("to") else "") + (":" + str(e["measure"]) if e.has("measure") else ""))
	return out


func _initialize() -> void:
	var u := KUnrest.new()
	u.pushback = 1.2
	ok("a settlement at rest is calm, with nothing to say", u.stage() == "calm" and u.level() == 0.0 and u.grievance().is_empty())

	# a standing pressure settles where the push back meets it
	u.press("short:rice", 0.36, "no rice to be had", "relief")
	var t := _run(u, 24 * 8, 0.0)
	var ev := u.take_events()
	ok("a standing pressure of 0.36 a day settles at 0.36 / 1.2 = 0.30: a grumble, and it stays one (%.3f after eight days)" % u.level(), absf(u.level() - 0.30) < 0.002 and u.stage() == "grumble" and _kinds(ev) == ["stage:grumble"])
	ok("the grumble has its grievance: \"%s\"" % str(u.grievance().get("label", "")), str(u.grievance().get("label", "")) == "no rice to be had" and str((ev[0] as Dictionary)["grievance"]["label"]) == "no rice to be had")
	u.lift("short:rice")
	t = _run(u, 24 * 4, t)
	ok("the cause gone, it eases back of itself: %.3f four days on, calm again, nothing held against anyone" % u.level(), u.level() < 0.01 and u.stage() == "calm" and _kinds(u.take_events()) == ["stage:calm"] and u.grievance().is_empty())

	# the world's pressure alone stops short of treason, and holds there as a crisis the authorities answer
	var w := KUnrest.new()
	w.pushback = 1.2
	w.crisis_wait_days = 1.0
	w.press("hunger", 3.0, "empty bowls", "relief")
	w.press("unpaid", 1.0, "wages unpaid", "pay")
	var tw := _run(w, 24 * 6, 0.0)
	var evw := w.take_events()
	var kinds := _kinds(evw)
	var peak := 0.0
	var w2 := KUnrest.new()
	w2.pushback = 1.2
	w2.crisis_wait_days = 99.0
	w2.press("hunger", 3.0, "empty bowls", "relief")
	var t2 := 0.0
	for i in range(24 * 6):
		t2 += 60.0
		w2.step(60.0, t2)
		peak = maxf(peak, w2.level())
	ok("under any pressure of the world's alone it never passes the top of strike (peak %.3f under %.2f), and is never treason" % [peak, KUnrest.WORLD_CAP], peak <= KUnrest.WORLD_CAP + 1e-6 and peak > 0.77 and w2.stage() == "strike" and not w2.tipped)
	ok("at strike it is a crisis with its grievance named, and it holds there while nothing is done (unanswered six days: still %s)" % w2.stage(), w2.crisis and str(w2.grievance().get("label", "")) == "empty bowls")
	ok("the stages come in order on the way up: %s" % str(kinds.slice(0, 4)), kinds.slice(0, 3) == ["stage:grumble", "stage:demand", "stage:strike"] and kinds[3] == "crisis")
	var answers := 0
	var measures := {}
	for e: Dictionary in evw:
		if str(e["kind"]) == "answer":
			answers += 1
			measures[str(e["measure"])] = true
	ok("after a day of it the authorities answer on their own terms, and again each day it stands: %d answers in six days, by the heaviest grievance's remedy (%s)" % [answers, str(measures.keys())], answers >= 4 and measures.has("relief") and not measures.has("crackdown"))
	w.lift("hunger")
	w.lift("unpaid")
	tw = _run(w, 24 * 3, tw)
	var evw2 := _kinds(w.take_events())
	ok("with the causes gone it eases, and the crisis is over: %s" % str(evw2), not w.crisis and evw2.has("eased") and w.stage() in ["calm", "grumble"])

	# a crackdown ends a crisis and leaves a grievance of its own
	var c := KUnrest.new()
	c.push(0.7, "the tithe doubled", "world", "crackdown")
	c.step(1.0, 1.0)
	var eased := c.relieve("crackdown", 2.0)
	ok("a crackdown takes the most off at once (%.2f) and rankles for three days after" % eased, eased > float(KUnrest.RELIEF["relief"]) and c.presses.has("crackdown") and absf(c.level() - (0.7 * exp(-1.2 / 1440.0) - 0.22)) < 0.01)
	_run(c, 24 * 4, 2.0)
	ok("then that is forgotten too", not c.presses.has("crackdown"))

	# the player: past the world's cap, and over the rim
	var p := KUnrest.new()
	p.pushback = 1.2
	p.crisis_wait_days = 99.0
	p.press("hunger", 3.0, "empty bowls", "relief")
	var tp := _run(p, 24 * 3, 0.0)
	p.take_events()
	p.push(0.1, "the granary burned", "player")
	p.step(1.0, tp + 1.0)
	var evp := _kinds(p.take_events())
	ok("with some of the player's in it, it passes into treason (%.3f: %s)" % [p.level(), p.stage()], p.stage() == "treason" and evp.has("stage:treason") and p.player > 0.0 and not p.tipped)
	p.push(0.5, "the governor killed", "player")
	p.step(1.0, tp + 2.0)
	ok("and only the player takes it over the rim", p.tipped and _kinds(p.take_events()).has("tipped") and not w2.tipped)

	# the balance knob, and the player weakening it
	var soft := KUnrest.new()
	soft.pushback = 0.5
	soft.crisis_wait_days = 99.0
	soft.press("x", 0.36, "x")
	var hard := KUnrest.new()
	hard.pushback = 2.4
	hard.press("x", 0.36, "x")
	_run(soft, 24 * 12, 0.0)
	_run(hard, 24 * 12, 0.0)
	ok("the push back's strength is the balance knob: the same pressure is a strike where it is weak (%.2f) and nothing where it is strong (%.2f)" % [soft.level(), hard.level()], soft.stage() == "strike" and hard.stage() == "calm")
	hard.hindered = 0.8
	hard.crisis_wait_days = 99.0            # (the authorities' own answers left out of this one)
	_run(hard, 24 * 12, 24.0 * 12.0 * 60.0)
	ok("and the player can take the push back away: four fifths of it gone, the strong town too comes to %s (%.2f)" % [hard.stage(), hard.level()], hard.stage() == "strike")
	var liked := KUnrest.new()
	liked.pushback = 1.2
	liked.goodwill = 0.5
	liked.press("x", 0.36, "x")
	_run(liked, 24 * 8, 0.0)
	ok("goodwill toward the authorities strengthens it: the grumble of before is quiet (%.2f)" % liked.level(), liked.stage() == "calm" and absf(liked.level() - 0.2) < 0.012 or liked.level() < 0.2)
	var rep: Dictionary = u.report()
	ok("the report says where it stands and where it is heading", rep.has("level") and rep.has("settles_at") and rep.has("grievances") and str(w2.report()["stage"]) == "strike" and float(w2.report()["settles_at"]) == 1.0)

	print("unrest_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
