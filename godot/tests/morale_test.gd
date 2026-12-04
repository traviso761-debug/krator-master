extends SceneTree
## Morale and leadership (krator/combat/kcombat_morale.gd; kparty_combat _step_morale, Rally, NPC bands breaking), headless:
##   <godot> --headless --path godot --script res://tests/morale_test.gd
var yard: Node3D = null
var party: Node3D = null
var combat: Node = null
var f := 0
var fails := 0
var passes := 0
var said: Array = []


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func _initialize() -> void:
	# the yard's party is dressed from the git-ignored character pieces: without them it fails on script errors, not checks
	if not DirAccess.dir_exists_absolute("res://data/characters/pieces/mpfb_male"):
		ok("the character pieces are here (git-ignored: python godot/tools/link_pieces.py --from <a checkout that has them>)", false)
		quit(1)
		return
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func run(seconds: float, until: Callable = Callable()) -> void:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		t += 0.05
		if until.is_valid() and bool(until.call()):
			break


func feet(m: Node3D) -> Vector3:
	return m.call("feet")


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
	combat.connect("said", func(t: String): said.append(t))
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]
	var wiz: Node3D = ms[2]
	var kf: Dictionary = combat.call("ready_member", kira)
	var jf: Dictionary = combat.call("ready_member", kiri)
	var wf: Dictionary = combat.call("ready_member", wiz)
	var ks := kf["stats"] as KCombatStats
	var js := jf["stats"] as KCombatStats
	var ws := wf["stats"] as KCombatStats

	# ---- a fighter has morale and leadership; the status window shows them
	var cs: Dictionary = combat.call("status_of", kira)
	ok("she has morale and leadership; the status window has a Morale bar, a Morale row and leadership among her skills",
		ks.morale > 50.0 and ks.leadership > 0.0 and (cs["combat_bars"] as Array).any(func(b): return String(b["label"]) == "Morale")
		and (cs["details"] as Array).any(func(d): return String(d[0]) == "Morale") and (cs["details"] as Array).any(func(d): return String(d[0]) == "Skills" and String(d[1]).contains("leadership")),
		"morale %.0f, leadership %.0f" % [ks.morale, ks.leadership])
	ok("the Test Wizard leads the party: leadership at the top", combat.call("leader_of", "party") == wf and ws.leadership >= 99.0, "%.0f" % ws.leadership)

	# ---- what moves it
	var m0 := ks.morale
	ks.apply_limb_damage("left_arm", 30.0, "blunt", true)
	ok("harm taken costs nerve", ks.morale < m0 - 5.0, "%.0f -> %.0f" % [m0, ks.morale])
	var near := KCombatMorale.rest(ks, 100.0, 0)
	var alone := KCombatMorale.rest(ks, 0.0, 0)
	var odds := KCombatMorale.rest(ks, 0.0, 2)
	ok("a leader near lifts where it settles; being outnumbered lowers it", near > alone + 20.0 and odds < alone - 15.0, "%.0f led / %.0f alone / %.0f two short" % [near, alone, odds])
	ks.morale = 30.0
	KCombatMorale.sync(ks)
	var shaken := ks.status.has("shaken") and KCombatMorale.hesitation(ks) > 1.0
	ks.morale = 12.0
	KCombatMorale.sync(ks)
	var breaking := ks.status.has("breaking") and not ks.status.has("shaken") and KCombatMorale.hesitation(ks) > 1.5
	var cs2: Dictionary = combat.call("status_of", kira)
	ok("under 40 shaken, under 20 breaking: she hangs back, her blows go astray; the status window says so", shaken and breaking and ks.status.roll_own() > 0.1
		and (cs2["effects"] as Array).any(func(e): return String(e["label"]) == "Breaking"))
	ks.morale = 70.0
	KCombatMorale.sync(ks)

	# ---- comrades falling: the leader's fall hits hardest; the foe takes heart
	var raiders: Array = yard.call("raid", 1, 6.0, 0.4)
	var r0: Node3D = raiders[0]
	var rf0: Dictionary = combat.call("fighter", r0)
	(rf0["ai"] as KCombatAI).no_orders()
	(rf0["stats"] as KCombatStats).morale = 60.0
	for m_v: Variant in ms:
		(m_v as Node3D).position = feet(kira) + Vector3(randf_range(-2.0, 2.0), 0.0, randf_range(-2.0, 2.0))
	ks.morale = 70.0
	js.morale = 70.0
	combat.call("_down", wf, {}, "chest", "ko")
	var k_drop := 70.0 - ks.morale
	ok("the leader falls: those near lose heart, more than for anyone else", k_drop >= 20.0, "Kira %.0f -> %.0f" % [70.0, ks.morale])
	ok("... and the foe near takes it", (rf0["stats"] as KCombatStats).morale > 60.0, "%.0f" % (rf0["stats"] as KCombatStats).morale)
	ok("... the window says who leads now", combat.call("leader_of", "party") != wf)

	# ---- routed: she runs from the nearest foe, striking at nothing; clear of them she stands again
	combat.call("discharge", r0)
	raiders = yard.call("raid", 1, 4.0, 0.4)
	r0 = raiders[0]
	(combat.call("fighter", r0)["ai"] as KCombatAI).no_orders()
	(combat.call("fighter", r0)["ai"] as KCombatAI).target = null
	r0.position = feet(kiri) + Vector3(0.0, 0.0, 2.5)
	var jai := jf["ai"] as KCombatAI
	KCombatMorale.shift(js, -100.0)
	var a0 := jai.attacks
	var d0 := feet(kiri).distance_to(feet(r0))
	run(3.0)
	var d1 := feet(kiri).distance_to(feet(r0))
	ok("broken, Kiri runs from the raider and strikes at nothing", js.routed and d1 > d0 + 2.0 and jai.attacks == a0,
		"%.1f m -> %.1f m, %d strikes" % [d0, d1, jai.attacks - a0])
	ok("... the status window shows her routed", ((combat.call("status_of", kiri) as Dictionary)["effects"] as Array).any(func(e): return String(e["label"]) == "Routed"))
	combat.call("discharge", r0)
	run(0.5)
	ok("no foe near, she stops running and stands again", not js.routed and js.morale >= KCombatMorale.RALLY_TO, "morale %.0f" % js.morale)

	# ---- Rally: a leader's call puts heart back into those near
	ks.morale = 70.0
	kiri.position = feet(kira) + Vector3(1.5, 0.0, 0.0)
	KCombatMorale.shift(js, -100.0)
	ok("anyone has Rally on the bar", (KCombatAbilities.of(combat, kira) as Array).any(func(a): return String(a["id"]) == "use:rally"))
	var xp0 := float(ks.skill_xp.get("leadership", 0.0))
	var rr: Dictionary = combat.call("use_tool", kira, "rally")
	ok("Kira rallies Kiri: she stands again, her heart back up, and Kira's leadership learns from it", bool(rr.get("ok", false)) and not js.routed
		and js.morale > KCombatMorale.BREAKING and float(ks.skill_xp.get("leadership", 0.0)) > xp0, "%s; morale %.0f" % [str(rr.get("why", "")), js.morale])
	var rr2: Dictionary = combat.call("use_tool", kira, "rally")
	ok("... and not again for a while", not bool(rr2.get("ok", false)), str(rr2.get("why", "")))

	# ---- a raiding band breaks as a whole once half of it is down, and leaves the field
	js.morale = 70.0
	said.clear()
	var band: Array = yard.call("raid", 3, 8.0, 0.4)
	run(0.2)
	var bfs: Array = band.map(func(b): return combat.call("fighter", b))
	combat.call("_down", bfs[0], kf, "chest")
	combat.call("_down", bfs[1], kf, "chest")
	run(0.1)
	var last := bfs[2] as Dictionary
	ok("two of three raiders down: the band breaks and the last runs", (last["stats"] as KCombatStats).routed and said.any(func(t): return String(t).contains("break and run")), str(said))
	run(40.0, func() -> bool: return not (combat.get("fighters") as Array).has(last))
	ok("... and leaves the field", not (combat.get("fighters") as Array).has(last) and said.any(func(t): return String(t).contains("fled the field")), str(said.slice(-3)))
	var fresh: Array = yard.call("raid", 1, 9.0, 0.4)
	run(0.5)
	var ff: Dictionary = combat.call("fighter", fresh[0])
	ok("a new raid is a band of its own: it does not run with the last", not (ff["stats"] as KCombatStats).routed and String(ff["band"]) != String(last["band"]),
		"%s against %s" % [String(ff["band"]), String(last["band"])])
	combat.call("discharge", fresh[0])

	# ---- a machine has no morale: a Stalker is fearless, and its rising shakes those near
	ks.morale = 70.0
	ks.sneaking = false
	kira.set("sneaking", false)
	var amb: Dictionary = combat.call("add_ambush", "st_blade", feet(kira) + Vector3(0.0, 0.0, 1.0), "foe")
	run(6.0, func() -> bool: return bool(amb["risen"]))
	var sf: Dictionary = combat.call("fighter", amb["body"])
	ok("a Stalker rises: those near it lose heart", bool(amb["risen"]) and ks.morale < 60.0, "Kira %.0f" % ks.morale)
	var sst := sf["stats"] as KCombatStats
	var sm := sst.morale
	KCombatMorale.shift(sst, -80.0)
	ok("... and it is fearless: nothing moves its morale, it never runs", sst.fearless and sst.morale == sm and not sst.routed
		and ((combat.call("status_of", amb["body"]) as Dictionary)["details"] as Array).any(func(d): return String(d[0]) == "Morale" and String(d[1]).contains("fearless")))
	_end()
	return true


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
