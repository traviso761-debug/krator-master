extends SceneTree
## Wounds as records (krator/combat/kcombat_wounds.gd; kparty_combat Tend, Splint, pass_hours, status_of), headless:
##   <godot> --headless --path godot --script res://tests/wounds_test.gd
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


func run(seconds: float) -> void:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		t += 0.05


func kinds(st: KCombatStats) -> Array:
	return st.wounds.map(func(w): return "%s@%s" % [w["kind"], w["limb"]])


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	party = yard.get("party")
	combat = yard.get("combat")
	var ms: Array = party.get("members")
	if ms.size() < 2:
		print("SKIP  no character pieces in this checkout")
		_end()
		return true
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]
	var kf: Dictionary = combat.call("ready_member", kira)
	var kif: Dictionary = combat.call("ready_member", kiri)
	var ks := kf["stats"] as KCombatStats
	var kis := kif["stats"] as KCombatStats
	(kiri as Node3D).position = (kira.call("feet") as Vector3) + Vector3(1.2, 0.0, 0.0)
	run(0.1)
	for z: String in KCombatStats.LIMBS:
		for key: String in ["armor_cut", "armor_blunt", "armor_pierce"]:
			ks.limbs[z][key] = 0.0                   # (bare, so each blow lands as dealt)

	# ---- hits leave wounds of their kind; a scratch leaves none; a second cut there deepens the first
	ks.apply_limb_damage("left_arm", 3.0, "cut", true)
	ok("a scratch leaves no wound", ks.wounds.is_empty(), str(kinds(ks)))
	ks.apply_limb_damage("left_arm", 14.0, "cut", true)
	ks.apply_limb_damage("chest", 14.0, "pierce", true)
	ks.apply_limb_damage("right_leg", 14.0, "fire", true)
	ok("a cut, a stab and a burn leave a cut, a puncture and a burn where they landed",
		kinds(ks) == ["cut@left_arm", "puncture@chest", "burn@right_leg"], str(kinds(ks)))
	var s0 := float(ks.wounds[0]["size"])
	ks.apply_limb_damage("left_arm", 14.0, "cut", true)
	ok("a second cut on the same arm deepens the first", ks.wounds.size() == 3 and float(ks.wounds[0]["size"]) > s0,
		"%.2f -> %.2f" % [s0, float(ks.wounds[0]["size"])])
	ks.limbs["left_leg"]["hp"] = 5.0
	ks.apply_limb_damage("left_leg", 30.0, "blunt", true)
	var frac: Array = ks.wounds.filter(func(w): return w["kind"] == "fracture")
	ok("a blow that cripples a leg breaks it", frac.size() == 1 and String(frac[0]["limb"]) == "left_leg" and bool(ks.limbs["left_leg"]["crippled"]), str(kinds(ks)))
	ok("open wounds keep a floor under the pain", KCombatWounds.pain_floor(ks) > 0.0, "%.1f" % KCombatWounds.pain_floor(ks))
	ks.tick_pain(60.0)
	ok("... the pain eases no lower than that", is_equal_approx(ks.pain, KCombatWounds.pain_floor(ks)), "%.1f" % ks.pain)

	# ---- the status window lists them
	var cs: Dictionary = combat.call("status_of", kira)
	var wl: Array = (cs["effects"] as Array).filter(func(e): return bool(e.get("wound", false)))
	ok("the status window lists every wound", wl.size() == ks.wounds.size(), str(wl.map(func(e): return e["label"])))
	ok("... the broken leg among them, unset", wl.any(func(e): return String(e["label"]).begins_with("Fracture") and String(e["label"]).contains("unset")))
	ok("... and its limb row says fractured", (cs["limbs"] as Array).any(func(l): return l["key"] == "left_leg" and String(l["note"]).contains("fractured")))

	# ---- left open, they fester: fever, and past that the blood poisoned
	var keep := ks.wounds.duplicate(true)
	var hp_leg0 := float(ks.limbs["left_leg"]["hp"])
	combat.call("pass_hours", 6.0)
	ok("six hours untended: the wounds fester", KCombatWounds.worst_infection(ks) > 0.05, "worst %.2f" % KCombatWounds.worst_infection(ks))
	ok("an unset bone does not knit: the leg stays crippled", bool(ks.limbs["left_leg"]["crippled"]) and float(ks.limbs["left_leg"]["hp"]) <= 0.3 * float(ks.limbs["left_leg"]["max_hp"]) + 0.01,
		"hp %.1f -> %.1f" % [hp_leg0, float(ks.limbs["left_leg"]["hp"])])
	combat.call("pass_hours", 18.0)
	ok("most of a day more untended: a fever", ks.status.has("fevered"), "worst infection %.2f" % KCombatWounds.worst_infection(ks))
	var cs2: Dictionary = combat.call("status_of", kira)
	ok("... the status window shows the fever and the infected wound", (cs2["effects"] as Array).any(func(e): return String(e["label"]) == "Fevered")
		and (cs2["effects"] as Array).any(func(e): return bool(e.get("wound", false)) and (String(e["label"]).contains("infected") or String(e["label"]).contains("septic"))))
	var chest0 := float(ks.limbs["chest"]["hp"])
	var r: Dictionary = combat.call("pass_hours", 12.0)
	ok("half a day more: septic, the blood poisoned and the chest failing, not yet dead", bool((r[kira] as Dictionary)["septic"]) and float(ks.limbs["chest"]["hp"]) < chest0
		and not bool(kf.get("dead", false)),
		"chest %.0f -> %.0f, worst %.2f" % [chest0, float(ks.limbs["chest"]["hp"]), KCombatWounds.worst_infection(ks)])

	# ---- the same wounds tended: Tend dresses them, Splint sets the bone; days on they heal into scars
	yard.call("_heal_party")
	ok("making the party whole clears the wounds", ks.wounds.is_empty() and ks.scars.is_empty())
	run(8.0)                                         # (the fever's pain may have put her out: she comes to)
	ks.wounds = keep
	ks.limbs["left_leg"]["crippled"] = true
	var kinv: RefCounted = kiri.get("inv")
	kinv.call("add", "bandage", 4)
	kinv.call("add", "medkit", 3)
	var med0 := kis.medicine
	var t1: Dictionary = combat.call("use_tool", kiri, "tend")
	# medicine is learnt by use, not at the gym (the owner, 2026-12-13)
	ok("Tending teaches the tender medicine", kis.medicine > med0, "%.3f -> %.3f" % [med0, kis.medicine])
	run(3.5)
	var t2: Dictionary = combat.call("use_tool", kiri, "tend")
	ok("Tend dresses her wounds", bool(t1.get("ok", false)) and int(t1.get("dressed", 0)) >= 1 and KCombatWounds.open_untreated(ks) == 0,
		"%s / %s; open %d" % [str(t1.get("why", "")), str(t2.get("why", "")), KCombatWounds.open_untreated(ks)])
	run(4.0)
	var sp: Dictionary = combat.call("use_tool", kiri, "splint")
	ok("Splint sets the broken leg", bool(sp.get("ok", false)) and not ks.wounds.any(func(w): return w["kind"] == "fracture" and not bool(w["treated"])), str(sp.get("why", "")))
	combat.call("pass_hours", 24.0)
	ok("dressed, they do not fester", KCombatWounds.worst_infection(ks) < KCombatWounds.FEVER_LINE and not ks.status.has("fevered"), "worst %.2f" % KCombatWounds.worst_infection(ks))
	var r2: Dictionary = combat.call("pass_hours", 24.0 * 20.0)
	ok("twenty days on they have healed", ks.wounds.is_empty(), str(kinds(ks)))
	ok("... the big ones into scars", not ks.scars.is_empty() and not (r2[kira]["scarred"] as Array).is_empty(), str(ks.scars))
	ok("... the leg knit and whole again", not bool(ks.limbs["left_leg"]["crippled"]) and float(ks.limbs["left_leg"]["hp"]) > 0.9 * float(ks.limbs["left_leg"]["max_hp"]))
	var cs3: Dictionary = combat.call("status_of", kira)
	ok("the status window keeps the scars", (cs3["details"] as Array).any(func(d): return String(d[0]) == "Scars"), str((cs3["details"] as Array).filter(func(d): return d[0] == "Scars")))
	ok("... and no pain is left", ks.pain < 0.5, "%.1f" % ks.pain)
	_end()
	return true


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
