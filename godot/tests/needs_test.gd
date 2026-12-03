extends SceneTree
## The sim's needs on the party (krator/combat/kcombat_needs.gd; kparty_combat pass_hours, camp, Eat and Drink), headless:
##   <godot> --headless --path godot --script res://tests/needs_test.gd
var yard: Node3D = null
var party: Node3D = null
var combat: Node = null
var f := 0
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func has_use(m: Node3D, id: String) -> bool:
	return (KCombatAbilities.of(combat, m) as Array).any(func(a): return String(a["id"]) == "use:" + id)


func pill(m: Node3D, label: String) -> bool:
	return ((combat.call("status_of", m) as Dictionary)["effects"] as Array).any(func(e): return String(e["label"]) == label and String(e.get("tip", "")) != "")


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	party = yard.get("party")
	combat = yard.get("combat")
	var ms: Array = party.get("members")
	if ms.size() < 3:
		print("SKIP  no character pieces in this checkout")
		_end()
		return true
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]
	var kf: Dictionary = combat.call("ready_member", kira)
	var jf: Dictionary = combat.call("ready_member", kiri)
	var ks := kf["stats"] as KCombatStats
	var js := jf["stats"] as KCombatStats
	KCombatNeeds.ensure(ks)
	KCombatNeeds.ensure(js)

	# ---- the sim's rules: its happiness, to the number
	var probe := KCombatStats.new()
	probe.needs = {"eat": 50.0, "drink": 50.0, "sleep": 50.0, "warmth": 0.0}
	var h_sim := 100.0 - (1.5 + 1.5 + 1.3) * 100.0 * pow(0.5, 1.5) / 5.65
	ok("happiness is the sim's (77-sim-6-needs.js: weighted mean pain, pain 1.5)", absf(KCombatNeeds.happiness(probe) - h_sim) < 0.01, "%.2f against %.2f" % [KCombatNeeds.happiness(probe), h_sim])
	probe.needs["eat"] = 95.0
	ok("... a vital need past its line caps it: starving, nothing consoles", KCombatNeeds.happiness(probe) < 15.0, "%.1f" % KCombatNeeds.happiness(probe))

	# ---- fresh: fed and rested; the window shows the meters; the bar has Eat and Drink from what she carries
	var cs: Dictionary = combat.call("status_of", kira)
	ok("fresh, she is content; the status window has a Needs row", KCombatNeeds.band(KCombatNeeds.happiness(ks)) == "content"
		and (cs["details"] as Array).any(func(d): return String(d[0]) == "Needs" and String(d[1]).contains("hunger")), KCombatNeeds.describe(ks))
	ok("her rations and waterskin put Eat and Drink on the bar", has_use(kira, "eat") and has_use(kira, "drink"))

	# ---- six hours on the road: the sim's rates (Voth's), half labour
	combat.set("ambient_c", 20.0)
	var e0 := KCombatNeeds.meter(ks, "eat")
	var d0 := KCombatNeeds.meter(ks, "drink")
	var s0 := KCombatNeeds.meter(ks, "sleep")
	combat.call("pass_hours", 6.0)
	ok("six hours on the road: hunger, thirst and weariness rise at the sim's rates", absf(KCombatNeeds.meter(ks, "eat") - (e0 + 6.0 * 4.75)) < 0.01
		and absf(KCombatNeeds.meter(ks, "drink") - (d0 + 6.0 * 7.0)) < 0.01 and absf(KCombatNeeds.meter(ks, "sleep") - (s0 + 6.0 * 4.55)) < 0.01,
		KCombatNeeds.describe(ks))
	ok("... in warm air no cold", KCombatNeeds.meter(ks, "warmth") == 0.0)
	ok("... thirsty past 60: the pill, and her wind comes back slower", ks.status.has("thirsty") and pill(kira, "Thirsty") and ks.need_k < 1.0,
		"wind at %d%%" % int(ks.need_k * 100.0))

	# ---- eating and drinking from what she carries
	var r0 := int((kira.get("inv") as RefCounted).call("count", "ration"))
	var he := KCombatNeeds.meter(ks, "eat")
	var re: Dictionary = combat.call("use_tool", kira, "eat")
	ok("Eat: a ration gone, hunger down 45", bool(re.get("ok", false)) and int((kira.get("inv") as RefCounted).call("count", "ration")) == r0 - 1
		and absf(KCombatNeeds.meter(ks, "eat") - maxf(0.0, he - 45.0)) < 0.01, str(re.get("why", "")))
	var hd := KCombatNeeds.meter(ks, "drink")
	var rd: Dictionary = combat.call("use_tool", kira, "drink")
	ok("Drink: a draught from the skin, thirst down 35, the pill gone", bool(rd.get("ok", false)) and int(kira.get_meta("skin_draughts", 6)) == 5
		and absf(KCombatNeeds.meter(ks, "drink") - maxf(0.0, hd - 35.0)) < 0.01 and not ks.status.has("thirsty"), str(rd.get("why", "")))
	kira.set_meta("skin_draughts", 0)
	ok("an empty skin and nothing else to drink: no Drink on the bar", not has_use(kira, "drink"))

	# ---- the cold: the air, what she wears, a fire
	combat.set("ambient_c", 2.0)
	var c_bare := KCombatNeeds.warmth_rate(2.0, 0.0)
	var c_furs := KCombatNeeds.warmth_rate(2.0, 0.6)
	var ins := float(combat.call("insulation", kira))
	ok("in cold air the cold rises (Blakhed's rate), less in warm clothes; above 16 °C it falls", c_bare > 3.0 and c_furs < c_bare * 0.5 and KCombatNeeds.warmth_rate(20.0) < 0.0,
		"%.1f bare, %.1f in furs an hour" % [c_bare, c_furs])
	ok("... her cloak and armour keep some of it out, not all", ins > 0.2 and ins < 0.8, "%.2f" % ins)
	combat.call("pass_hours", 20.0, {"temp_c": -15.0})
	ok("a day out in the cold: starving, exhausted and cold, unhappy; her morale settles lower", ks.status.has("cold") and ks.status.has("exhausted") and ks.status.has("starving")
		and KCombatNeeds.happiness(ks) < 50.0 and KCombatNeeds.morale_shift(ks) < -3.0 and pill(kira, "Cold"),
		"%s, mood %d, morale %+.0f" % [KCombatNeeds.describe(ks), int(KCombatNeeds.happiness(ks)), KCombatNeeds.morale_shift(ks)])
	var calm := KCombatStats.new()
	calm.needs = KCombatNeeds.INIT.duplicate()
	ok("... the morale she settles at is lower than a fed and rested one's", KCombatMorale.rest(ks, 0.0, 0) < KCombatMorale.rest(calm, 0.0, 0) - 3.0)
	var regen_tired := ks.stamina_regen()
	KCombatNeeds.fill(ks, "eat", 100.0)
	KCombatNeeds.fill(ks, "drink", 100.0)
	KCombatNeeds.fill(ks, "sleep", 100.0)
	KCombatNeeds.fill(ks, "warmth", 100.0)
	ok("... and her wind came back slower than once fed, rested and warm", regen_tired < ks.stamina_regen() * 0.9,
		"%.1f against %.1f a second" % [regen_tired, ks.stamina_regen()])

	# ---- camp: asleep by a fire and water
	js.needs = {"eat": 30.0, "drink": 30.0, "sleep": 80.0, "warmth": 70.0}
	KCombatNeeds.sync(js)
	kiri.set_meta("skin_draughts", 1)
	combat.call("camp", 8.0)
	ok("a camp: weariness slept off, the cold gone by the fire, hunger and thirst up a little, the skins full",
		KCombatNeeds.meter(js, "sleep") < 10.0 and KCombatNeeds.meter(js, "warmth") == 0.0 and KCombatNeeds.meter(js, "eat") > 30.0
		and KCombatNeeds.meter(js, "eat") < 60.0 and int(kiri.get_meta("skin_draughts", 0)) == KCombatUses.SKIN_DRAUGHTS, KCombatNeeds.describe(js))

	# ---- want's end: parched past its line the chest pays; starving the window says so
	var chest0 := float(js.limbs["chest"]["hp"])
	js.needs["drink"] = 99.0
	KCombatNeeds.advance(js, 6.0, {"act": "ROAD", "temp_c": 20.0})
	ok("parched to the end: the chest pays, the pill says so", js.status.has("parched") and float(js.limbs["chest"]["hp"]) < chest0 - 5.0 and pill(kiri, "Parched"),
		"%.0f -> %.0f" % [chest0, float(js.limbs["chest"]["hp"])])
	var machine := KCombatStats.new()
	machine.status.is_machine = true
	KCombatNeeds.advance(machine, 24.0)
	ok("a machine has no needs", machine.needs.is_empty())
	_end()
	return true


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
