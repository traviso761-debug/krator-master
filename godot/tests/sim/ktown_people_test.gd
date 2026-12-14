extends SceneTree
## The town people modules (krator/sim/town/): the need meters with traits, unrest, meetings, crises. Loj Twenny's
## features, shared for every town (krator/sim/town/README.md).
##   godot --headless --path godot --script res://tests/sim/ktown_people_test.gd

const KTownNeeds := preload("res://krator/sim/town/ktown_needs.gd")
const KTownUnrest := preload("res://krator/sim/town/ktown_unrest.gd")
const KTownMeetings := preload("res://krator/sim/town/ktown_meetings.gd")
const KTownCrisis := preload("res://krator/sim/town/ktown_crisis.gd")

var passed := 0
var failed := 0


func ok(name: String, cond: bool, why: String = "") -> void:
	if cond:
		passed += 1
		print("  ok   ", name)
	else:
		failed += 1
		print("  FAIL ", name, "  ", why)


func _initialize() -> void:
	_needs()
	_unrest()
	_meetings()
	_crisis()
	print("ktown people: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func _needs() -> void:
	var N := KTownNeeds.new({"traits": {"hungry": {"eat": 1.5}, "lean": {"eat": 0.5}},
		"fill": {"SLEEP": {"sleep": 14.0}}, "init": {"eat": [20.0, 20.0], "sleep": [10.0, 10.0]}})
	var a := {"id": "a"}
	var b := {"id": "b"}
	N.init_person(a, 1)
	N.init_person(b, 1)
	ok("needs: the same seed, the same person", str(a.get("trait", "")) == str(b.get("trait", "")) and float(a["nd"]["eat"]) == float(b["nd"]["eat"]))
	var e0 := float(a["nd"]["eat"])
	N.advance(a, 60.0, "WORK", 1.0)
	ok("needs: an hour's work raises hunger", float(a["nd"]["eat"]) > e0)
	var s0 := float(a["nd"]["sleep"])
	N.advance(a, 60.0, "SLEEP", 0.0)
	ok("needs: sleep fills the sleep meter", float(a["nd"]["sleep"]) < s0)
	var sat0 := float(a["needs"]["eat"])
	N.meal(a, "full")
	ok("needs: a meal is the eat meter rising", float(a["needs"]["eat"]) > sat0)
	var h0 := N.happiness(a, 0.0)
	N.add_mod(a, 20.0, 2.0, "test", 0.0)
	ok("needs: an angry modifier lowers happiness", N.happiness(a, 0.0) < h0)
	ok("needs: and fades away", absf(N.happiness(a, 3.0 * 1440.0) - h0) < 1e-3)
	ok("needs: a band and an efficiency", str(N.band(a, 0.0).get("label", "")) != "" and N.efficiency(a, 0.0) > 0.0)


func _unrest() -> void:
	var asked := []
	var U := KTownUnrest.new({"smooth": 1.0}, func(_d: Dictionary) -> bool: return false)
	var ask := func(goods: Dictionary) -> Dictionary:
		asked.append(goods)
		return {}
	var ev: Array = U.midnight(0, {"all": 80.0, "vein": 80.0}, {}, ask)
	ok("unrest: content, nothing happens", ev.is_empty())
	ev = U.midnight(1, {"all": 35.0, "vein": 35.0}, {"grain": 10.0}, ask)
	var kinds := []
	for e: Dictionary in ev:
		kinds.append(str(e["kind"]))
	ok("unrest: unhappy, a stage and a demand for the short goods", kinds.has("stage") and kinds.has("demand"))
	ev = U.midnight(2, {"all": 25.0, "vein": 25.0}, {}, ask)
	kinds = []
	for e2: Dictionary in ev:
		kinds.append(str(e2["kind"]))
	ok("unrest: the demand asked of the host", asked.size() == 1 and asked[0].has("grain"))
	ok("unrest: refused, a mood and a strike by the vein (not 'all')", kinds.has("answer") and kinds.has("mood") and kinds.has("strike"))
	for e3: Dictionary in ev:
		if str(e3["kind"]) == "strike":
			ok("unrest: the strike is the vein's", str(e3["key"]) == "vein")
	ok("unrest: the report", (U.report()["demands"] as Array).size() == 1)


func _meetings() -> void:
	var M := KTownMeetings.new([{"id": "loj", "name": "the loj meeting", "day": 0, "every": 7, "hour": 18, "hours": 2}], 120.0)
	var called := {}
	for m in range(0, 1440 * 8):
		var r: Dictionary = M.call_due(float(m))
		if not r.is_empty():
			called[int(r["start"])] = int(r["call"])
	ok("meetings: called twice in eight days, 120 minutes ahead", called.size() == 2 and called.get(18 * 60, -1) == 16 * 60 and called.has(7 * 1440 + 18 * 60))
	ok("meetings: sitting from the call to the rising", not M.sitting(7 * 1440 + 17 * 60).is_empty() and M.sitting(7 * 1440 + 20 * 60).is_empty())
	M.hands(7 * 1440 + 18 * 60 + 30, 41)
	ok("meetings: hands counted", int((M.report().back() as Dictionary)["hands"]) == 41)
	# a meeting summoned out of the calendar (a steward's): it is called like the others, and moved a day off a calendar one
	var s1 := M.summon("steward", "the steward's meeting", 9 * 1440 + 18 * 60 + 20, 2.0)
	var s2 := M.summon("steward", "the steward's meeting", 14 * 1440 + 18 * 60, 2.0)
	var got := {}
	for m in range(8 * 1440, 1440 * 16):
		var r: Dictionary = M.call_due(float(m))
		if not r.is_empty():
			got[int(r["start"])] = str(r["id"])
	ok("meetings: a summoned one sits on its hour (%.0f) and steps off a calendar one (%.0f)" % [s1, s2],
		s1 == 9 * 1440 + 18 * 60 and s2 == 15 * 1440 + 18 * 60 and got.get(int(s1)) == "steward" and got.get(int(s2)) == "steward" and got.get(14 * 1440 + 18 * 60) == "loj")
	M.hands(s1 + 60.0, 30)
	ok("meetings: held_at reads the summoned one's hands", int(M.held_at(s1).get("hands", 0)) == 30)


func _crisis() -> void:
	var K := KTownCrisis.new()
	ok("crisis: no crisis, full output", K.factor("beds", 0.0) == 1.0)
	var r := K.start("blight", 100.0, 2.0)
	ok("crisis: the blight stops the beds", K.factor("beds", 200.0) == 0.0 and K.factor("vein", 200.0) == 1.0)
	ok("crisis: and runs its days", K.factor("beds", 100.0 + 2.0 * 1440.0 + 1.0) == 1.0)
	ok("crisis: ended once", K.ended(4000.0).size() == 1 and K.ended(4000.0).is_empty())
	K.start("fever", 0.0, 1.0)
	ok("crisis: the fever slows every works", absf(K.factor("vein", 10.0) - 0.7) < 1e-6)
	ok("crisis: an unknown kind is refused", K.start("plague-of-frogs", 0.0, 1.0).is_empty() and r.has("id"))
