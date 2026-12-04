extends SceneTree
## The law where the party walks (krator/party/kparty_law.gd on krator/crime.gd; party_yard.tscn): the fallen as bodies
## to search, robbing the dead and theft seen or not, standing, the angry and strong, the guard and the arrest. Headless:
##   <godot> --headless --path godot --script res://tests/party_law_test.gd
const KCrime := preload("res://krator/crime.gd")
var yard: Node3D = null
var party: Node3D = null
var combat: Node = null
var law: Node = null
var f := 0
var fails := 0
var passes := 0
var heard: Array = []


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func run(seconds: float, until: Callable = Callable()) -> float:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		law.call("step", 0.05)
		t += 0.05
		if until.is_valid() and bool(until.call()):
			break
	return t


func spawn(people: String, stance: String, at: Vector3, more: Dictionary = {}) -> Node3D:
	var spec := {"people": people, "sex": "male", "hold": {"R": "msh_dalab_axe"}, "skill": 0.6, "status": [], "stance": stance}
	spec.merge(more, true)
	return yard.call("spawn", spec, at)


func ai_of(m: Node3D) -> KCombatAI:
	return (combat.call("fighter", m) as Dictionary).get("ai") as KCombatAI


func thing(id: String) -> Dictionary:
	return (party.get("things") as Dictionary).get(id, {})


## a member stood at a thing with it open (as walking up and clicking it does)
func open(m: Node3D, thing_id: String) -> void:
	var t := thing(thing_id)
	m.call("place", (t["pos"] as Vector3) + Vector3(0.9, 0.0, 0.0), 0.0)
	t["opened_by"] = m
	party.emit_signal("store_opened", t, m)


## take everything of one kind out of an open thing into a member's own
func take(m: Node3D, thing_id: String, item: String = "") -> String:
	var inv: RefCounted = thing(thing_id)["inv"]
	for i in range((inv.get("body") as Array).size()):
		var e: Variant = (inv.get("body") as Array)[i]
		if e is Dictionary and (item == "" or str(e["id"]) == item):
			var got: Dictionary = inv.call("take_at", "body", i)
			(m.get("inv") as RefCounted).call("add", str(got["id"]), int(got["n"]))
			return str(got["id"])
	return ""


func _process(_dt: float) -> bool:
	f += 1
	if f != 4:
		return false
	party = yard.get("party")
	combat = yard.get("combat")
	law = yard.get("law")
	law.connect("said", func(text: String) -> void: heard.append(text))
	var crime: KCrime = law.get("crime")
	var ms: Array = party.get("members")
	if ms.size() < 2:
		print("SKIP  the sisters are not here (no character pieces in this checkout)")
		quit(0)
		return true
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]

	# a raider falls and leaves a body with what was on him
	var r1: Node3D = spawn("fellgangs", "hostile", Vector3(1.0, 0.0, -3.0), {"status": ["badly_wounded", "bleeding"], "skill": 0.4})
	run(40.0, func() -> bool: return ai_of(r1).out)
	run(2.5)
	var bodies: Dictionary = law.get("bodies")
	var b1 := str(bodies.get(r1, ""))
	var loot: RefCounted = thing(b1).get("inv")
	ok("a raider who falls leaves a body to search, with what was on him (%d things, his axe among them)" % (int(loot.call("count", "msh_dalab_axe")) + (loot.get("body") as Array).filter(func(e: Variant) -> bool: return e is Dictionary).size() - 1 if loot != null else -1),
		ai_of(r1).out and b1 != "" and loot != null and int(loot.call("count", "msh_dalab_axe")) == 1 and bool(thing(b1).get("fixed", false)))
	var o: Vector3 = (thing(b1)["pos"] as Vector3) + Vector3(0.0, 6.0, 4.0)
	var d: Vector3 = ((thing(b1)["pos"] as Vector3) + Vector3(0.0, 0.3, 0.0) - o).normalized()
	var picked: Dictionary = party.call("pick", o, d)
	ok("a click on him is on his body now, not on a foe: \"%s\"" % str(party.call("interaction_text", b1)), not bool(combat.call("click", o, d, false)) and str(picked.get("id", "")) == b1 and str(party.call("interaction_text", b1)).begins_with("Search"))

	# robbing the dead, unseen
	var s0 := float(law.call("standing", "fellgangs"))
	open(kira, b1)
	var fig1 := r1.get("fig") as KCharFigure
	var held_before: Variant = fig1.held.get("R")
	take(kira, b1, "msh_dalab_axe")
	ok("with none of his own to see it, taking his axe costs nothing; it is out of his hand and in her pack", float(law.call("standing", "fellgangs")) == s0 and held_before == "msh_dalab_axe" and fig1.held.get("R") == null
		and int((kira.get("inv") as RefCounted).call("count", "msh_dalab_axe")) == 1)
	# a garment taken off him comes off his figure
	var g_slot := ""
	var g_id := ""
	for sl: Variant in (fig1.record.get("armour", {}) as Dictionary):
		var gid: Variant = (fig1.record["armour"] as Dictionary)[sl]
		if gid != null and int(loot.call("count", str(gid))) > 0:
			g_slot = str(sl)
			g_id = str(gid)
			break
	if g_id != "":
		take(kira, b1, g_id)
		ok("his %s taken (%s), it is off his body: the figure is dressed again without it" % [g_slot, g_id], (fig1.record["armour"] as Dictionary).get(g_slot) == null and int((kira.get("inv") as RefCounted).call("count", g_id)) >= 1)
	else:
		ok("he wore something to take", false, "no garment in the loot")

	# seen by one of his own
	var r2: Node3D = spawn("fellgangs", "neutral", (thing(b1)["pos"] as Vector3) + Vector3(0.0, 0.0, -8.0))
	r2.set("yaw", 0.0)                           # (facing the body: +z)
	var w_see: Array = law.call("witnesses", thing(b1)["pos"], "fellgangs")
	r2.set("yaw", PI)
	var w_back: Array = law.call("witnesses", thing(b1)["pos"], "fellgangs")
	r2.set("yaw", 0.0)
	ok("one of his people eight metres off sees it if he is looking that way, not with his back to it", w_see.has(r2) and not w_back.has(r2))
	take(kira, b1)
	var s1 := float(law.call("standing", "fellgangs"))
	ok("seen, robbing their dead costs standing with the Fellgangs (%d), and it is said: \"%s\"" % [int(s1), str(heard[-1]) if not heard.is_empty() else ""], s1 == s0 - float(KCrime.COST["loot_body"]) and not heard.is_empty() and str(heard[-1]).contains("rob their dead"))
	ok("the hover says whose he was and how they stand with you: \"%s\" / \"%s\"" % [str(law.call("thing_note", b1)), str(law.call("person_note", r2))], str(law.call("thing_note", b1)).contains("Fellgangs") and str(law.call("person_note", r2)).contains("standing %d" % int(s1)))

	# theft from what a people owns: unseen, then seen
	var box := str((yard.get("ids") as Dictionary)["strongbox"])
	open(kiri, box)
	take(kiri, box)
	ok("the keeper's strongbox is the Jimjam's (\"%s\"); with no Jimjam about, taking from it costs nothing" % str(law.call("thing_note", box)), str(thing(box).get("owner", "")) == "jimjam" and float(law.call("standing", "jimjam")) == 0.0)
	var box_at: Vector3 = thing(box)["pos"]
	var keeper: Node3D = spawn("jimjam", "neutral", box_at + Vector3(-5.0, 0.0, 0.0), {"skill": 0.5, "hold": {}})
	keeper.set("yaw", PI * 0.5)                  # (facing +x: the box)
	take(kiri, box)
	ok("with their keeper looking on it is theft: standing with the Jimjam %d; he is not strong enough to do more, and there is no guard" % int(float(law.call("standing", "jimjam"))),
		float(law.call("standing", "jimjam")) == -float(KCrime.COST["theft"]) and str(combat.call("stance_of", keeper)) == "neutral" and (law.get("cases") as Array).is_empty())

	# a held day is a game day on the clock (the Sim master's ruling, 2026-12-04: one day for every scene)
	ok("a held day is a game day on the clock: clock.day_real_min x 60 world seconds (%.0f s), no longer 6 s" % float(law.get("day_s")),
		float(law.get("day_s")) == KGamePace.DAY_REAL_MIN * 60.0 and float(law.get("day_s")) != 6.0)
	law.set("day_s", 6.0)                         # (TEST STAGING: a six-second day, so seven of them pass in the test)

	# the alarm: a guard comes, arrests, and what was taken goes back
	crime.cfg["arrest"]["base"] = 1.0             # (for the test: the guard who comes makes the arrest, however far he came)
	crime.cfg["arrest"]["reach"] = 1.0e9
	var guard: Node3D = spawn("jimjam", "neutral", box_at + Vector3(-3.0, 0.0, 2.5), {"skill": 0.5, "guard": true})
	guard.set("yaw", PI * 0.5)
	var taken := take(kiri, box)
	var case_n := (law.get("cases") as Array).size()
	var in_pack := int((kiri.get("inv") as RefCounted).call("count", taken))
	run(20.0, func() -> bool: return (law.get("held") as Dictionary).has(kiri))
	var held_now: bool = (law.get("held") as Dictionary).has(kiri)
	ok("seen again with a guard of theirs near, the alarm goes up (%d coming) and he takes her: \"%s\"" % [case_n, str(heard[-1])], case_n == 1 and held_now and bool(kiri.get("slaved")) and str(kiri.get("activity")).begins_with("Held"))
	ok("what she took from them goes back into the strongbox (she had %d of it, has %d)" % [in_pack, int((kiri.get("inv") as RefCounted).call("count", taken))],
		in_pack >= 1 and int((kiri.get("inv") as RefCounted).call("count", taken)) == 0 and (law.get("stolen") as Array).filter(func(l: Dictionary) -> bool: return str(l["faction"]) == "jimjam").is_empty())
	var days := float((crime.held_until[str(kiri.get("who"))] as Dictionary)["days"])
	run(days * float(law.get("day_s")) + 1.0, func() -> bool: return not (law.get("held") as Dictionary).has(kiri))
	ok("held %d days (a day %d seconds here), then let go" % [int(days), int(float(law.get("day_s")))], days == 7.0 and not (law.get("held") as Dictionary).has(kiri) and not bool(kiri.get("slaved")))

	# angry and strong: one who sees it attacks
	crime.standing["player|jimjam"] = -8.0        # (so that one more theft is past ANGRY_AT and short of HOSTILE_AT)
	var champion: Node3D = spawn("jimjam", "neutral", box_at + Vector3(-4.0, 0.0, -3.0), {"skill": 1.25, "hold": {"R": "msh_xanadu_spear"}})
	guard.set_meta("guard", false)                # (no guard this time)
	champion.set("yaw", atan2(4.0, 3.0))
	open(kira, box)
	var s_before := float(law.call("standing", "jimjam"))
	take(kira, box)
	ok("with standing at %d, a Jimjam strong enough who sees a theft takes it into his own hands: he is hostile and after her (\"%s\")" % [int(float(law.call("standing", "jimjam"))), str(heard[-1])],
		s_before == -8.0 and float(law.call("standing", "jimjam")) == -18.0 and str(combat.call("stance_of", champion)) == "hostile" and ai_of(champion).ordered == ai_of(kira) and str(combat.call("stance_of", keeper)) == "neutral")

	# past bearing: all of them turn
	crime.add_standing("jimjam", -10.0)
	open(kira, box)
	(thing(box)["inv"] as RefCounted).call("add", "bread", 1)
	take(kira, box)
	ok("at %d the Jimjam have had enough: those of them still standing by are hostile" % int(float(law.call("standing", "jimjam"))), float(law.call("standing", "jimjam")) <= -30.0 and str(combat.call("stance_of", keeper)) == "hostile")

	# resisting: fighting the guard who comes
	var izbox: String = party.call("add_item", "sword", 1, Vector3(-12.0, 0.0, 12.0), 0.0)
	law.call("own", izbox, "izani")
	var iz_guard: Node3D = spawn("izani", "neutral", Vector3(-12.0, 0.0, 6.0), {"guard": true, "skill": 0.5})
	iz_guard.set("yaw", 0.0)
	kiri.call("place", Vector3(-11.2, 0.0, 12.0), 0.0)
	party.emit_signal("picked", kiri, thing(izbox).duplicate(), 1)
	var coming := (law.get("cases") as Array).size()
	combat.call("set_stance", iz_guard, "hostile")       # (as her striking him does: one who stood aside and is struck turns)
	run(0.2)
	ok("a thing lying about that is a people's is theft to pick up (a guard comes: %d); fought, it is resisting: standing with the Izani %d" % [coming, int(float(law.call("standing", "izani")))],
		coming == 1 and (law.get("cases") as Array).is_empty() and float(law.call("standing", "izani")) == -(float(KCrime.COST["theft"]) + float(KCrime.COST["resist"])))

	# a thief who is not the party's: he makes for another people's things, is seen, a guard takes him, the goods go
	# back, and the player's standing does not move
	var xbox: String = party.call("add_item", "bread", 3, Vector3(14.0, 0.0, -14.0), 0.0)
	law.call("own", xbox, "xanadu")
	var xg: Node3D = spawn("xanadu", "neutral", Vector3(14.0, 0.0, -8.0), {"guard": true, "skill": 0.5, "hold": {}})
	xg.set("yaw", PI)                                # (facing -z: the bread)
	var sx0 := float(law.call("standing", "xanadu"))
	var thief: Node3D = spawn("fellgangs", "neutral", Vector3(17.5, 0.0, -14.0), {"thief": true, "skill": 0.5, "hold": {}})
	var went := (law.get("thieves") as Array).size()
	var most := [0]                                  # (a lambda gets a copy of a local: a container it can write into)
	run(40.0, func() -> bool:
		most[0] = maxi(int(most[0]), int((thief.get("inv") as RefCounted).call("count", "bread")))
		return (law.get("held") as Dictionary).has(thief))
	var stole_n := int(most[0])
	var said_steal := heard.filter(func(h: Variant) -> bool: return str(h).contains("steal from them") and str(h).contains(str(thief.get("who")))).size()
	ok("an NPC thief makes for the Xanadu's bread (%d sent), takes it (%d), is seen (%d said), and their guard takes him: held %s" % [went, stole_n, said_steal, str((law.get("held") as Dictionary).has(thief))],
		went == 1 and stole_n == 3 and said_steal >= 1 and (law.get("held") as Dictionary).has(thief))
	ok("the bread back where it was owned (he has %d), and the player's standing with the Xanadu unmoved (%d)" % [int((thief.get("inv") as RefCounted).call("count", "bread")), int(float(law.call("standing", "xanadu")))],
		int((thief.get("inv") as RefCounted).call("count", "bread")) == 0 and float(law.call("standing", "xanadu")) == sx0)

	print("party_law_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
