extends SceneTree
## The law in Skywatch (KCrime in the sim: sw_sim_layer.gd player_take and the rest): taking from a store unseen and
## seen, the town's standing and the witnesses' own regard, the news of it, the alarm and the arrest, being wanted,
## and one who takes it back. Headless:
##   godot --headless --path godot --script res://tests/skywatch_law_test.gd
const KCrime := preload("res://krator/crime.gd")
var sw: Node3D = null
var f := 0
var passed := 0
var failed := 0
var said: Array = []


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


## a citizen stood where they have a place in sight (awake, about, facing it), as they are until the sim next moves them
func stand(c: Dictionary, at: Vector3, off: Vector3) -> void:
	c["pos"] = at + off
	c["yaw"] = atan2(-off.x, -off.z)
	c["hidden"] = false
	c["act"] = "WORK"
	c["moving"] = false


func _process(_dt: float) -> bool:
	f += 1
	if f != 6:
		return false
	var sim: Node3D = sw.get("sim_layer")
	sim.connect("law_said", func(title: String, body: String) -> void: said.append(title + ": " + body))
	var cits: Array = sim.get("citizens")
	var places: Dictionary = sim.get("places")
	var stores: Array = sim.get("storage_containers")
	sim.call("jump_to_clock", 45.0, 3.0)
	sim.call("step_minutes", 5.0)

	# a store with something in it and nobody awake about it, in the small hours
	var quiet := -1
	var most := 0.0
	for si in range(stores.size()):
		var e: Dictionary = stores[si]
		var fg: Dictionary = sim.call("_law_first_good", e)
		# (the best stocked of those nobody is awake about: five measures are taken over the test while the town goes on
		# drawing from its stores)
		if str(e.get("currency_mode", "")) == "" and not fg.is_empty() and (sim.call("_law_witnesses", e["pos"]) as Array).is_empty():
			var have := float(((places[str(fg["pid"])] as Dictionary)[str(fg["key"])] as Dictionary).get(str(fg["good"]), 0.0))
			if have > most:
				most = have
				quiet = si
	print("      the store: #%d, %.0f measures of its first good" % [quiet, most])
	var e0: Dictionary = stores[quiet]
	var at: Vector3 = e0["pos"]
	var g0: Dictionary = sim.call("_law_first_good", e0)
	var good := str(g0["good"])
	var src: Dictionary = (places[str(g0["pid"])] as Dictionary)[str(g0["key"])]
	var stock0 := float(src[good])
	var near_i := int(sim.call("nearest_storage", at + Vector3(1.2, 0.0, 0.0), Vector3(-1.0, 0.0, 0.0)))
	var prompt: Dictionary = sim.call("get_take_prompt", quiet)
	ok("standing before a store the prompt offers what is in it, and says whose it is: \"%s\" / \"%s\"" % [str(prompt.get("action", "")), str(prompt.get("sub", ""))],
		quiet >= 0 and (near_i == quiet or (stores[near_i] as Dictionary)["pos"].distance_to(at) < 2.6) and str(prompt["action"]).begins_with("Take ") and str(prompt["sub"]).contains("theft"))
	var r0: Dictionary = sim.call("player_take", quiet, at + Vector3(1.2, 0.0, 0.0))
	var rep0: Dictionary = sim.call("get_law_report")
	ok("in the small hours with nobody about, a measure of %s is taken unseen: in the bag, out of the store, and the town's standing as it was (\"%s\")" % [good, str(r0["line"])],
		bool(r0["ok"]) and not bool(r0["seen"]) and float((rep0["bag"] as Dictionary).get(good, 0.0)) == 1.0 and float(src[good]) == stock0 - 1.0 and float(rep0["standing"]) == 0.0)
	ok("and the town's books still close (what is in the bag is the town's still)", bool((sim.call("get_ledger_report") as Dictionary).get("ok", false)))

	# seen by a citizen, with no guard in reach
	var law: KCrime = sim.get("law")
	law.cfg["arrest"]["reach"] = 0.5
	var wit: Dictionary = {}
	for c: Dictionary in cits:
		if int(c["idx"]) >= 3 and not str(c["role"]).contains("Guard") and not str(c["role"]).contains("Sentinel"):
			wit = c
			break
	stand(wit, at, Vector3(6.0, 0.0, 0.0))
	var d_before := float(wit["disposition"])
	var back_turned: bool = false
	wit["yaw"] = float(wit["yaw"]) + PI
	back_turned = not (sim.call("_law_witnesses", at) as Array).has(int(wit["idx"]))
	wit["yaw"] = float(wit["yaw"]) - PI
	var r1: Dictionary = sim.call("player_take", quiet, at + Vector3(1.2, 0.0, 0.0))
	var news: Object = sim.get("news")
	var told := false
	for id: String in (news.get("items") as Dictionary):
		if str(((news.get("items") as Dictionary)[id] as Dictionary)["kind"]) == "player_theft" and bool(news.call("knows", "c:%d" % int(wit["idx"]), id)):
			told = true
	ok("one six metres off sees it if looking that way (not with their back to it): the town's standing %d, their own regard %d to %d, and it is news they carry (\"%s\")" % [int(float(r1["standing"])), int(d_before), int(float(wit["disposition"])), str(r1["line"])],
		back_turned and bool(r1["seen"]) and float(r1["standing"]) == -float(KCrime.COST["theft"]) and float(wit["disposition"]) < d_before and told and not r1.has("alarm"))

	# the alarm: a guard comes, and the player still there is arrested
	law.cfg["arrest"]["reach"] = 1.0e9
	law.cfg["arrest"]["base"] = 1.0
	var guard: Dictionary = {}
	for c2: Dictionary in cits:
		if str(c2["role"]).contains("Guard") or str(c2["role"]).contains("Sentinel"):
			guard = c2
			break
	stand(guard, at, Vector3(0.0, 0.0, 60.0))
	guard["yaw"] = 0.0                        # (his back to it: he does not see it himself)
	for c3: Dictionary in cits:               # (no other guard nearer)
		if c3 != guard and (str(c3["role"]).contains("Guard") or str(c3["role"]).contains("Sentinel")):
			c3["act"] = "SLEEP"
	stand(wit, at, Vector3(6.0, 0.0, 0.0))
	var r2: Dictionary = sim.call("player_take", quiet, at + Vector3(1.2, 0.0, 0.0))
	var bag_before := float(((sim.call("get_law_report") as Dictionary)["bag"] as Dictionary).get(good, 0.0))
	var t := 0.0
	while t < 14.0 and not bool(sim.call("is_player_held")):
		sim.call("step_minutes", 0.5)
		sim.call("_law_step", at + Vector3(1.2, 0.0, 0.0))
		t += 0.5
	var rep2: Dictionary = sim.call("get_law_report")
	ok("with a guard on watch sixty metres off the alarm goes up (\"%s\"), he comes (%.1f minutes), and the player still there is arrested" % [str(r2["line"]).left(70), t],
		bool(r2.get("alarm", false)) and bool(rep2["held"]) and t > 0.4 and not said.is_empty() and str(said[-1]).begins_with("Arrested"))
	ok("what was taken goes back into the store (%d measures in the bag before, %d after, %d given back), held the table's term (crime.jail.days, %.0f; no scene's own sentence, the Sim master's ruling 2026-12-04)" % [int(bag_before), int(float((rep2["bag"] as Dictionary).get(good, 0.0))), int(float(rep2["returned"])), float(law.cfg["jail"]["days"])],
		bag_before == 3.0 and (rep2["bag"] as Dictionary).is_empty() and float(rep2["returned"]) == 3.0 and absf(float(rep2["held_until"]) - float(sim.get("sim_minute")) - float(law.cfg["jail"]["days"]) * 1440.0) < 30.0
		and float(law.cfg["jail"]["days"]) > 1.0)
	ok("held, the player takes nothing", not bool((sim.call("player_take", quiet, at) as Dictionary)["ok"]))
	sim.set("player_held_until", float(sim.get("sim_minute")) + 1.0)
	sim.call("step_minutes", 2.0)
	sim.call("_law_step", at)
	ok("and is let go when the time is served (\"%s\")" % str(said[-1]), not bool(sim.call("is_player_held")) and str(said[-1]).begins_with("Let go"))

	# gone when the guard gets there: wanted; and a guard who comes near tries again, the term a runner's
	stand(guard, at, Vector3(0.0, 0.0, 60.0))
	guard["yaw"] = 0.0
	guard.erase("law_case")
	stand(wit, at, Vector3(6.0, 0.0, 0.0))
	sim.call("player_take", quiet, at + Vector3(1.2, 0.0, 0.0))
	var far := at + Vector3(300.0, 0.0, 300.0)
	t = 0.0
	while t < 14.0 and not bool((sim.call("get_law_report") as Dictionary)["wanted"]):
		sim.call("step_minutes", 0.5)
		sim.call("_law_step", far)
		t += 0.5
	var rep3: Dictionary = sim.call("get_law_report")
	ok("gone when he gets there, the player is wanted, with what was taken still in the bag (\"%s\")" % str(said[-1]), bool(rep3["wanted"]) and not bool(rep3["held"]) and float((rep3["bag"] as Dictionary).get(good, 0.0)) == 1.0)
	stand(guard, far, Vector3(4.0, 0.0, 0.0))
	sim.set("_law_next_look", 0.0)
	sim.call("_law_step", far)
	var rep4: Dictionary = sim.call("get_law_report")
	ok("a guard on watch who comes near one who is wanted takes them: the table's term for running (crime.jail.resistDays, %.0f days) (\"%s\")" % [float(law.cfg["jail"]["resistDays"]), str(said[-1]).left(90)],
		bool(rep4["held"]) and not bool(rep4["wanted"]) and absf(float(rep4["held_until"]) - float(sim.get("sim_minute")) - float(law.cfg["jail"]["resistDays"]) * 1440.0) < 30.0 and (rep4["bag"] as Dictionary).is_empty())
	sim.set("player_held_until", -1.0)

	# one who saw it, angry and strong, takes it back
	law.cfg["arrest"]["reach"] = 0.5
	sim.call("modify_citizen_disposition", int(wit["idx"]), -120.0, "test")
	(wit["combat"] as Dictionary)["strength"] = 70.0
	stand(wit, at, Vector3(4.0, 0.0, 0.0))
	var stock_b := float(src[good])
	var r5: Dictionary = sim.call("player_take", quiet, at + Vector3(1.2, 0.0, 0.0))
	ok("one who sees it, with no love for the player and the strength for it, takes it back there and then: \"%s\"" % str(r5["line"]), bool(r5.get("seized", false)) and float(src[good]) == stock_b
		and ((sim.call("get_law_report") as Dictionary)["bag"] as Dictionary).is_empty())
	ok("through all of it the town's goods and money close", bool((sim.call("get_ledger_report") as Dictionary).get("ok", false)))
	var rep5: Dictionary = sim.call("get_law_report")
	print("      standing with the town ", rep5["standing"], "  ", rep5["stats"])

	print("skywatch_law_test: %d passed, %d failed" % [passed, failed])
	sw.queue_free()
	quit(1 if failed > 0 else 0)
	return true
