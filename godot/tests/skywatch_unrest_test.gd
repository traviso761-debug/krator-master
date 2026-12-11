extends SceneTree
## Skywatch's temper (KUnrest in the sim): an ordinary day is calm; a standing grievance takes the town up through
## grumble, demand and strike to a crisis the Priory answers; only the player takes it past. Headless:
##   godot --headless --path godot --script res://tests/skywatch_unrest_test.gd
const KUnrest := preload("res://krator/unrest.gd")
const KNews := preload("res://krator/news.gd")
const PLAZA := "sw_forecourt_plaza"
var sw: Node3D = null
var f := 0
var done := false
var passed := 0
var failed := 0


func ok(what: String, cond: bool, note: String = "") -> void:
	if cond:
		passed += 1
		print("PASS  ", what)
	else:
		failed += 1
		print("FAIL  ", what, "  (", note, ")")


func _initialize() -> void:
	sw = (load("res://skywatch.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(sw)


func _at_plaza(cits: Array) -> int:
	var n := 0
	for c: Dictionary in cits:
		if str(c["place_id"]) == PLAZA and str(c["act"]) == "SOCIALIZE":
			n += 1
	return n


func _physics_process(_dt: float) -> bool:
	f += 1
	if f < 6 or done:
		return false
	if f > 6:
		print("FAIL  the test ran twice (a script error?)")
		quit(1)
		return true
	done = true
	var sim: Node3D = sw.get("sim_layer")
	var cits: Array = sim.get("citizens")
	var money: Dictionary = sim.get("money")
	sim.call("jump_to_clock", 45.0, 6.0)

	# an ordinary day
	var peak := 0.0
	var dusk0 := 0
	var noon0 := 0
	for i in range(96):
		sim.call("step_minutes", 15.0)
		var u0: KUnrest = sim.get("unrest")
		if u0 != null:
			peak = maxf(peak, u0.level())
		var hr := fposmod(float(sim.get("sim_minute")), 1440.0) / 60.0
		if hr >= 16.5 and hr <= 18.3:
			dusk0 = maxi(dusk0, _at_plaza(cits))
		if absf(hr - 11.0) < 0.13:
			noon0 = _at_plaza(cits)
	var u: KUnrest = sim.get("unrest")
	var rep0: Dictionary = sim.call("get_unrest_report")
	var g0 := ""
	for row: Dictionary in (rep0["grievances"] as Array):
		g0 += "%s %.2f  " % [str(row["label"]), float(row["w"])]
	ok("an ordinary day in Skywatch is not a troubled one: its temper peaks at %d of 100 (%s), under demand; %d stood at the forecourt before supper at most, %d at eleven" % [int(roundf(peak * 100.0)), g0 if g0 != "" else "nothing held against anyone", dusk0, noon0],
		u != null and peak < 0.4)
	var m: Dictionary = sim.get("metrics")
	ok("wages were paid (unpaid share %.2f), so that is not a grievance" % float(m.get("wages_unpaid_share", -1.0)), float(m.get("wages_unpaid_share", 1.0)) < 0.05 and not u.presses.has("unpaid"))

	# a standing grievance: up through the stages over a day, and what each looks like in the town
	var news: KNews = sim.get("news")
	u.press("test:rice", 2.4, "no rice to be had", "relief", "world", "skywatch")
	var stages_seen: Array = []
	var dusk1 := 0
	var noon1 := 0
	var crisis_at := -1.0
	var answered_at := -1.0
	var top := 0.0
	var said := ""
	for i in range(140):                     # a day and a half
		sim.call("step_minutes", 15.0)
		u.press("test:rice", 2.4, "no rice to be had", "relief", "world", "skywatch")
		var st := u.stage()
		if stages_seen.is_empty() or str(stages_seen[-1]) != st:
			stages_seen.append(st)
		top = maxf(top, u.level())
		var now := float(sim.get("sim_minute"))
		var hr2 := fposmod(now, 1440.0) / 60.0
		if u.crisis and crisis_at < 0.0:
			crisis_at = now
		if answered_at < 0.0 and int((sim.get("metrics") as Dictionary).get("unrest_answers", 0)) > 0:
			answered_at = now
		if u.stage_index() >= 2 and hr2 >= 16.5 and hr2 <= 18.3:
			dusk1 = maxi(dusk1, _at_plaza(cits))
		if u.stage_index() >= 3 and hr2 > 10.0 and hr2 < 15.0:
			noon1 = maxi(noon1, _at_plaza(cits))
		if said == "" and u.stage_index() >= 1:
			for ci in range(3, cits.size()):
				if str(cits[ci]["act"]) != "SLEEP":
					var lines: Array = sim.call("build_citizen_dialogue", cits[ci])
					for ln: Variant in lines:
						if str(ln).contains("no rice to be had"):
							said = str(ln)
					break
	var m2: Dictionary = sim.get("metrics")
	ok("a grievance that stands takes the town up stage by stage: %s" % str(stages_seen), stages_seen.size() >= 4 and stages_seen.slice(0, 4) == ["calm", "grumble", "demand", "strike"] or stages_seen.slice(0, 3) == ["grumble", "demand", "strike"])
	ok("the world's pressure alone never makes it treason: it tops out at %d of 100" % int(roundf(top * 100.0)), top <= KUnrest.WORLD_CAP + 1e-6 and not stages_seen.has("treason") and not u.tipped)
	ok("a citizen asked says the grievance: \"%s\"" % said, said != "")
	ok("at demand and over the town stands before the Priory in the hour before supper: %d there at most (on the ordinary day, %d)" % [dusk1, dusk0], dusk1 >= dusk0 + 25)
	ok("at strike some hands are down through the working day: %d at the forecourt (on the ordinary day, %d)" % [noon1, noon0], noon1 >= noon0 + 20)
	ok("at strike it is a crisis, and a day on the Priory answers it (%.1f hours after)" % ((answered_at - crisis_at) / 60.0), crisis_at > 0.0 and answered_at > crisis_at and answered_at - crisis_at >= 23.0 * 60.0 and answered_at - crisis_at <= 26.0 * 60.0)
	var dole := float(m2.get("unrest_dole_talents", 0.0))
	var led1: Dictionary = sim.call("get_ledger_report")
	ok("with a dole from its treasury: %.0f talents to the working hands, and not a coin made or lost by it (the money still closes)" % dole, dole > 10.0 and bool(led1.get("ok", false)), str(led1.get("money_residual", "")))
	var kinds := {}
	for id: String in news.items:
		kinds[str((news.items[id] as Dictionary)["kind"])] = true
	ok("every turn of it is news in the town: %s" % str(kinds.keys().filter(func(k: String) -> bool: return k.begins_with("unrest") or k in ["crisis", "relief", "crackdown"])),
		kinds.has("crisis") and kinds.has("relief") and (kinds.has("unrest_strike") or kinds.has("unrest_demand")))
	var holders: Array = []
	for ci2 in range(cits.size()):
		holders.append("c:%d" % ci2)
	ok("and it tells on the town's sense of its own strength (%.3f)" % news.standing(holders, "skywatch", float(sim.get("sim_minute")), "power"), news.standing(holders, "skywatch", float(sim.get("sim_minute")), "power") < 0.0)
	ok("the goods and the money still close through all of it", bool(led1.get("ok", false)), str(led1.get("money_residual", "")))

	# an empty treasury has only its guards
	var t_now := float(sim.get("sim_minute"))
	# (the treasury's money moved aside, not lost: the books stay whole)
	var km: RefCounted = sim.get("kmoney")
	var held_t: int = int(km.call("balance", "treasury:skywatch"))
	var held_r: int = int(km.call("balance", "crown:skywatch"))
	km.call("pay", "treasury:skywatch", "guild:bazaar", held_t, "aside")
	km.call("pay", "crown:skywatch", "changer:rupee", held_r, "aside")
	var crack0 := int(m2.get("unrest_crackdowns", 0))
	sim.call("_unrest_answer", {"measure": "relief", "grievance": u.grievance()}, int(floorf(t_now / 60.0)) + 1)
	km.call("pay", "guild:bazaar", "treasury:skywatch", held_t, "back")
	km.call("pay", "changer:rupee", "crown:skywatch", held_r, "back")
	ok("with nothing in the treasury the answer is a crackdown, which rankles after", int((sim.get("metrics") as Dictionary).get("unrest_crackdowns", 0)) == crack0 + 1 and u.presses.has("crackdown"))

	# the player: past strike, and over the rim
	u.lift("crackdown")
	for k in range(30):
		u.press("test:rice", 2.4, "no rice to be had", "relief", "world", "skywatch")
		t_now += 60.0
		u.crisis_wait_days = 99.0
		u.step(60.0, t_now)
	u.take_events()
	var before_p := u.stage()
	sim.call("unrest_player_push", 0.08, "the granary burned")
	u.step(1.0, t_now + 1.0)
	var after_p := u.stage()
	sim.call("unrest_player_hinder", 0.5)
	sim.call("unrest_player_push", 0.4, "the steward bribed")
	u.step(1.0, t_now + 2.0)
	ok("only with the player's hand in it does it pass strike (%s, then %s), and only the player takes it over the rim" % [before_p, after_p], before_p == "strike" and after_p == "treason" and u.tipped and absf(u.hindered - 0.5) < 1e-6)

	# the cause gone, it eases back and the town is quiet again
	u.lift("test:rice")
	u.hindered = 0.0
	u.crisis_wait_days = 1.0
	sim.set("_unrest_stage_i", u.stage_index())
	for k2 in range(96):
		t_now += 60.0
		sim.set("sim_minute", t_now)
		sim.call("_tick_unrest", 1.0, int(floorf(t_now / 60.0)))
	var quiet := false
	for id2: String in news.items:
		if str((news.items[id2] as Dictionary)["kind"]) == "unrest_calm":
			quiet = true
	ok("with the cause gone it eases back over some days (%s, %d of 100), and that the town is quiet again is news too" % [u.stage(), int(roundf(u.level() * 100.0))], u.stage_index() <= 1 and not u.crisis and quiet)

	print("skywatch_unrest_test: %d passed, %d failed" % [passed, failed])
	sw.queue_free()
	quit(1 if failed > 0 else 0)
	return true
