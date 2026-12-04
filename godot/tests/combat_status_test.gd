extends SceneTree
## Status effects and blasts (krator/combat/kcombat_status.gd, KCombatDirector.explode, kparty_combat's incendiary),
## headless:   <godot> --headless --path godot --script res://tests/combat_status_test.gd
## First each effect on a bare body (burning, freezing, poison, radiation, phase, stasis, the Ancient's Valley's
## crushing, lift, aging, EMP, a hazard's dose), then in the yard: raiders round the sisters, an incendiary explosion
## among them. PASS or FAIL per check; any FAIL exits 1.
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


func hp(st: KCombatStats) -> float:
	var t := 0.0
	for z: String in KCombatStats.LIMBS:
		t += float(st.limbs[z]["hp"])
	return t


## dt seconds of a bare body's statuses, fed `feed` ({hazard_effect: units a second}) each tick
func soak(st: KCombatStats, seconds: float, feed: Dictionary = {}) -> void:
	var t := 0.0
	while t < seconds:
		for e: Variant in feed:
			st.status.dose(String(e), float(feed[e]), 0.05)
		st.status.tick(0.05, st)
		t += 0.05


func bare() -> void:
	# ---- burning: fire damage over time, then it burns out
	var st := KCombatStats.new()
	var h0 := hp(st)
	st.status.apply("burning", 1.0)
	soak(st, 1.0)
	var lost := h0 - hp(st)
	ok("burning hurts over time", lost > 4.0, "%.1f hp in 1 s" % lost)
	ok("burning lowers poise regeneration", st.status.poise_regen_mult() < 0.9, "%.2f" % st.status.poise_regen_mult())
	soak(st, 8.0)
	ok("burning burns out when nothing feeds it", not st.status.has("burning"), st.status.describe())

	# ---- freezing: slow, then paralysed when the meter fills; fire thaws
	st = KCombatStats.new()
	st.status.apply("freezing", 0.5)
	var slow := st.status.speed_mult()
	ok("freezing slows", slow < 0.8, "speed %.2f" % slow)
	ok("half frozen still acts", not st.status.cannot_act())
	st.status.apply("freezing", 0.6)
	st.status.tick(0.05, st)
	ok("frozen through: paralysed", st.status.cannot_act() and st.status.paralysed_s > 2.0, "%.1f s" % st.status.paralysed_s)
	soak(st, 3.0)
	ok("the paralysis passes", not st.status.cannot_act())
	st.status.apply("burning", 0.4)
	ok("fire thaws frost", st.status.level("freezing") < 0.3, st.status.describe())

	# ---- poison: hurts the gut and drains blood, lingers long
	st = KCombatStats.new()
	var blood0 := st.blood_pool
	st.status.dose("poison", 15.0, 1.0)
	soak(st, 4.0)
	ok("poison takes blood and gut", st.blood_pool < blood0 and float(st.limbs["stomach"]["hp"]) < float(st.limbs["stomach"]["max_hp"]),
		"blood %.1f -> %.1f" % [blood0, st.blood_pool])
	ok("poison lingers", st.status.has("poisoned"), st.status.describe())

	# ---- radiation: soaks up, passes its lines, a shield keeps some out
	st = KCombatStats.new()
	var crossed: Array = []
	st.status.crossed.connect(func(e: String, n: int): crossed.append([e, n]))
	soak(st, 30.0, {"rad": 1.5})
	ok("radiation soaks and stays", st.status.level("radiation") > 0.4 and st.status.level("radiation") < 0.5, "%.2f" % st.status.level("radiation"))
	ok("past the sick line", crossed.size() == 1 and int(crossed[0][1]) == 0, str(crossed))
	ok("sick slows", st.status.speed_mult() < 1.0, "%.2f" % st.status.speed_mult())
	soak(st, 60.0, {"rad": 1.5})
	ok("past the lethal line: dead", crossed.size() == 3 and st.is_incapacitated(), str(crossed))
	var sh := KCombatStats.new()
	sh.status.shield = 0.8
	soak(sh, 30.0, {"rad": 1.5})
	ok("a shield keeps most of it out", sh.status.level("radiation") < 0.12, "%.2f" % sh.status.level("radiation"))

	# ---- phased: physical harm passes through, fire does not
	st = KCombatStats.new()
	st.status.apply("phased", 1.0)
	var rep := st.apply_limb_damage("chest", 30.0, "cut", true)
	ok("a cut passes through the phased", bool(rep.get("phased", false)) and float(rep.get("damage", 1.0)) == 0.0, str(rep))
	rep = st.apply_limb_damage("chest", 30.0, "fire", true)
	ok("fire still burns the phased", float(rep.get("damage", 0.0)) > 0.0, str(rep.get("damage")))
	soak(st, 9.0)
	ok("the phase wears off", not st.status.immune_physical())

	# ---- stasis, aging: the local clock
	st = KCombatStats.new()
	st.status.apply("stasis", 1.0)
	ok("stasis: time near stopped, it cannot act, nothing reaches it", st.status.time_scale() < 0.1 and st.status.cannot_act() and st.status.immune_physical(),
		"time %.2f" % st.status.time_scale())
	st = KCombatStats.new()
	st.status.apply("aging", 1.0)
	ok("aging runs its clock fast", st.status.time_scale() > 2.5, "%.2f" % st.status.time_scale())

	# ---- the Valley: crushing gravity, a lift, EMP
	st = KCombatStats.new()
	soak(st, 1.0, {"crushing": 6.0})
	ok("crushing gravity slows and hurts", st.status.speed_mult() < 0.6 and hp(st) < hp(KCombatStats.new()), "speed %.2f" % st.status.speed_mult())
	st = KCombatStats.new()
	soak(st, 1.5, {"lift": 1.0})
	ok("a lift holds it up, helpless", st.status.lift_h > 1.0 and st.status.cannot_act(), "%.2f m" % st.status.lift_h)
	soak(st, 4.0)
	ok("and lets it fall", st.status.fall_from > 1.0 and st.status.lift_h == 0.0, "from %.2f m" % st.status.fall_from)
	st = KCombatStats.new()
	st.status.apply("emp", 1.0)
	ok("EMP does nothing to flesh", not st.status.has("emp"))
	st.status.is_machine = true
	st.status.apply("emp", 1.0)
	ok("EMP stops a machine", st.status.cannot_act())

	# ---- the ledger: a short line for the status window
	st = KCombatStats.new()
	st.status.apply("burning", 0.6)
	st.status.apply("poisoned", 0.2)
	ok("describe", st.status.describe().contains("burning 60%") and st.status.describe().contains("poisoned 20%"), st.status.describe())


func _initialize() -> void:
	bare()
	# the yard's party is dressed from the git-ignored character pieces: without them it fails on script errors, not checks
	if not DirAccess.dir_exists_absolute("res://data/characters/pieces/mpfb_male"):
		ok("the character pieces are here (git-ignored: python godot/tools/link_pieces.py --from <a checkout that has them>)", false)
		quit(1)
		return
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func run(seconds: float) -> void:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		t += 0.05


func flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	if f > 4:
		print("FAIL  the run stopped on a script error")
		quit(1)
		return true
	party = yard.get("party")
	combat = yard.get("combat")
	var ms: Array = party.get("members")
	if ms.size() < 2:
		print("SKIP  the yard part: no character pieces in this checkout")
		_end()
		return true
	var kira: Node3D = ms[0]
	# (the Test Wizard, a third of the party, stood well clear of the blasts; and the raiders do not break and leave
	# the field as a band, which would take them out of the fight before the fire and the mine: morale_test has that)
	for i in range(2, ms.size()):
		(ms[i] as Node3D).position = (kira.call("feet") as Vector3) + Vector3(-9.0, 0.0, -7.0 - 1.5 * float(i))
		(ms[i] as Node3D).call("stop")
	combat.set("routs", false)
	var raiders: Array = yard.call("raid", 3, 12.0, 0.6)
	run(0.2)
	# stand them where the test wants them: raider 0 at the blast, raider 1 near, raider 2 well out of it
	var at: Vector3 = kira.call("feet") + Vector3(0.0, 0.0, 6.0)
	var spots := [at + Vector3(0.6, 0.0, 0.0), at + Vector3(-2.6, 0.0, 0.0), at + Vector3(0.0, 0.0, 9.0)]
	for i in 3:
		var r: Node3D = raiders[i]
		r.position = spots[i]
		r.call("stop")
	var fr: Array = []
	for r_v: Variant in raiders:
		fr.append(combat.call("fighter", r_v))
	var hp0: Array = []
	for d: Variant in fr:
		hp0.append(hp((d as Dictionary)["stats"]))
	var hits: Array = combat.call("incendiary", at)
	ok("the blast catches the two in reach, not the far one", hits.size() == 2, "%d caught" % hits.size())
	var st0 := (fr[0] as Dictionary)["stats"] as KCombatStats
	var st1 := (fr[1] as Dictionary)["stats"] as KCombatStats
	var st2 := (fr[2] as Dictionary)["stats"] as KCombatStats
	ok("the near one is burnt and set burning", hp(st0) < float(hp0[0]) - 10.0 and st0.status.level("burning") > 0.7,
		"%.0f hp lost, burning %.2f" % [float(hp0[0]) - hp(st0), st0.status.level("burning")])
	ok("the farther one less so", st1.status.level("burning") < st0.status.level("burning") and float(hp0[1]) - hp(st1) < float(hp0[0]) - hp(st0),
		"burning %.2f" % st1.status.level("burning"))
	ok("the far one is untouched", hp(st2) == float(hp0[2]) and not st2.status.has("burning"))
	var b0 := (fr[0] as Dictionary)["brain"] as KCombatBrain
	var b1 := (fr[1] as Dictionary)["brain"] as KCombatBrain
	ok("the near one is thrown down", b0.state == KCombatBrain.State.DOWNED or (fr[0]["ai"] as KCombatAI).out, str(b0.state))
	ok("the farther one at least staggered", b1.state in [KCombatBrain.State.STAGGER, KCombatBrain.State.DOWNED], str(b1.state))
	# the near one goes loose: a ragdoll, its brain not posing it
	var rags: Dictionary = combat.get("ragdolls")
	var rd0 := rags.get(raiders[0]) as KRagdoll
	ok("the near one tumbles loose (a ragdoll), the far one keeps its clips", rd0 != null and not b0.drive_figure and not rags.has(raiders[2]), str(rags.size()))
	var head0 := (rd0.pos["HeadTop"] as Vector3) if rd0 != null else Vector3.ZERO
	var p0: Vector3 = (raiders[0] as Node3D).position
	var thrown := {}
	for h_v: Variant in hits:
		thrown[(h_v as Dictionary)["brain"]] = float((h_v as Dictionary)["thrown"])
	run(0.6)
	var moved0 := flat((raiders[0] as Node3D).position, at) - flat(p0, at)
	ok("both are thrown away from it, the near one harder", float(thrown.get(b0, 0.0)) > float(thrown.get(b1, 0.0)) and float(thrown.get(b1, 0.0)) > 0.3 and moved0 > 1.0,
		"%.1f m/s, %.1f m/s; the near one %.2f m out" % [float(thrown.get(b0, 0.0)), float(thrown.get(b1, 0.0)), moved0])
	if rd0 != null:
		var lowest := INF
		var highest := -INF
		for pn: String in KRagdoll.POINTS:
			lowest = minf(lowest, (rd0.pos[pn] as Vector3).y)
			highest = maxf(highest, (rd0.pos[pn] as Vector3).y)
		run(3.0)
		var lie_hi := -INF
		var lie_lo := INF
		for pn: String in KRagdoll.POINTS:
			lie_hi = maxf(lie_hi, (rd0.pos[pn] as Vector3).y)
			lie_lo = minf(lie_lo, (rd0.pos[pn] as Vector3).y)
		ok("it comes down and lies on the ground, nothing through it", lie_hi < 0.6 and lie_lo > -0.05, "lying from %.2f to %.2f m (head went from %.2f)" % [lie_lo, lie_hi, head0.y])
		var bone_ok := true
		for s: Array in rd0.sticks:
			if int(s[3]) == 0:
				var L := (rd0.pos[s[0]] as Vector3).distance_to(rd0.pos[s[1]])
				bone_ok = bone_ok and absf(L - float(s[2])) < 0.03
		ok("its bones keep their lengths", bone_ok)
		run(4.0)
		var alive := not ((fr[0] as Dictionary)["ai"] as KCombatAI).out
		# (or knocked out: thrown, then burning, the pain can be too much; it lies where it is until it comes to)
		var ko := String((fr[0] as Dictionary).get("ko", "")) != ""
		ok("at rest it is handed back: up again if alive, lying still if dead, out cold if the pain was too much",
			(alive and not rags.has(raiders[0]) and b0.drive_figure) or (not alive and rags.has(raiders[0])) or (not alive and ko),
			"alive %s, ragdoll %s, knocked out %s" % [str(alive), str(rags.has(raiders[0])), str(ko)])
	# the ground keeps burning: a body walked into it catches
	var hz := combat.get("hazards") as KHazardSet
	ok("the ground is left burning: a heat record where it went off", hz.records.size() == 1 and String(KHazard.of(hz.records[0])["kind"]) == "heat",
		str(hz.records.size()))
	st2.status.clear()
	(raiders[2] as Node3D).position = at
	run(0.5)
	ok("one who stands in the fire catches", st2.status.has("burning"), st2.status.describe())
	(raiders[2] as Node3D).position = at + Vector3(0.0, 0.0, 12.0)
	run(31.0)
	ok("the fire on the ground burns out", hz.records.is_empty())
	# a hazard's dose through the fight, and a phased fighter in the fight
	var fk: Dictionary = combat.call("fighter", kira)
	var sk := fk["stats"] as KCombatStats
	combat.call("expose", kira, "freeze", 6.0, 1.0)
	run(0.1)
	var pace := float(kira.get("pace")) if "pace" in kira else (fk["brain"] as KCombatBrain).stance_move_speed_mult()
	ok("a hazard's dose reaches a fighter, and slows her", sk.status.has("freezing") and (fk["brain"] as KCombatBrain).stance_move_speed_mult() < 0.9,
		"%s, pace %.2f" % [sk.status.describe(), pace])
	sk.status.clear()
	combat.call("afflict", kira, "phased", 1.0)
	var hk := hp(sk)
	var hits2: Array = (combat.get("director") as KCombatDirector).explode(kira.call("feet"), 3.0, 30.0, "blunt", 6.0)
	var hk2: Dictionary = {}
	for h_v: Variant in hits2:
		if (h_v as Dictionary)["brain"] == fk["brain"]:
			hk2 = h_v
	ok("a frag blast passes through the phased: no harm, not thrown", hp(sk) == hk and not hk2.is_empty() and float(hk2["thrown"]) == 0.0,
		"%.1f hp lost, %s" % [hk - hp(sk), str(hk2.get("thrown"))])
	# a frag mine where a raider walks: it goes off under him, and the fight's hazards keep the clock
	sk.status.clear()
	var r3: Node3D = null
	for f_v: Variant in combat.get("fighters") as Array:
		# (not the Test Wizard, the party's third: his toughness of 100 shrugs a frag off)
		if not ((f_v as Dictionary)["ai"] as KCombatAI).out and str(((f_v as Dictionary)["member"] as Node3D).get("who")) != "Test Wizard":
			r3 = (f_v as Dictionary)["member"]
	if r3 != null:
		var hz2 := combat.get("hazards") as KHazardSet
		var spot: Vector3 = (r3.call("feet") as Vector3)
		var booms: Array = []
		hz2.detonated.connect(func(_r: Dictionary, _a: Vector3, load: String, _l: Dictionary): booms.append(load))
		hz2.lay_mine("frag", spot)
		var st3 := (combat.call("fighter", r3) as Dictionary)["stats"] as KCombatStats
		var h3 := hp(st3)
		run(0.1)
		ok("a frag mine goes off under the one standing on it, and hurts him", booms == ["frag"] and hp(st3) < h3 - 5.0, "%s, %.0f hp lost" % [str(booms), h3 - hp(st3)])
	else:
		ok("somebody left standing for the mine", false)
	_end()
	return true


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
