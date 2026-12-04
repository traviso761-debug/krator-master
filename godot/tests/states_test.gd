extends SceneTree
## Stamina and consciousness (krator/combat/kcombat_stats.gd stamina, pain; kparty_combat _step_ko, _wake, Revive),
## headless:
##   <godot> --headless --path godot --script res://tests/states_test.gd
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


func run(seconds: float, until: Callable = Callable()) -> float:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		t += 0.05
		if until.is_valid() and bool(until.call()):
			break
	return t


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
	var jf: Dictionary = combat.call("ready_member", kiri)
	var ks := kf["stats"] as KCombatStats
	var js := jf["stats"] as KCombatStats
	var kb := kf["brain"] as KCombatBrain
	(kiri as Node3D).position = (kira.call("feet") as Vector3) + Vector3(1.2, 0.0, 0.0)
	run(0.1)

	# ---- stamina: a swing spends it, a breath brings it back, too little slows and weakens, none stops a dodge
	var s0 := ks.stamina
	ok("she starts with her full wind", is_equal_approx(s0, ks.max_stamina) and ks.max_stamina > 60.0, "%.0f of %.0f" % [s0, ks.max_stamina])
	kb._execute_attack_action(String((KCombatAbilities.of(combat, kira).filter(func(a): return a["kind"] == "move")[0] as Dictionary)["key"]), {})
	ok("a swing spends her wind", ks.stamina < s0 - 4.0, "%.1f -> %.1f" % [s0, ks.stamina])
	var low := ks.stamina
	run(3.0)
	ok("a breath brings it back", ks.stamina > low + 10.0, "%.1f -> %.1f" % [low, ks.stamina])
	var cad_full := kb.stance_cadence_mult()
	ks.stamina = 0.1 * ks.max_stamina
	ok("winded: slower and weaker", ks.winded() and ks.fatigue_mult() < 0.9 and kb.stance_cadence_mult() < cad_full,
		"mult %.2f, cadence %.2f against %.2f" % [ks.fatigue_mult(), kb.stance_cadence_mult(), cad_full])
	ks.stamina = 0.0
	var dg := kb.try_active_dodge()
	ok("spent: no dodge", ks.spent() and String(dg.get("reason", "")) == "spent", str(dg))
	ks.stamina = ks.max_stamina * 0.2
	ks.burden = 0.0
	var r_light := ks.stamina_regen()
	ks.burden = 0.9
	ok("a heavy load slows her getting her wind back", ks.stamina_regen() < 0.6 * r_light, "%.1f against %.1f a second" % [ks.stamina_regen(), r_light])
	ks.burden = 0.0
	ks.stamina = ks.max_stamina

	# ---- pain: a blow to the head hurts most and dazes
	var p0 := ks.pain
	ks.apply_limb_damage("head", 18.0, "blunt", true)
	var p_head := ks.pain - p0
	ks.apply_limb_damage("left_arm", 18.0, "blunt", true)
	var p_arm := ks.pain - p0 - p_head
	ok("a blow to the head hurts more than one to the arm, and dazes", p_head > p_arm and p_arm > 0.0 and ks.status.has("dazed"),
		"head %.1f, arm %.1f" % [p_head, p_arm])
	ok("... and the status window says so", String(combat.call("consciousness", kira)) == "dazed")
	ks.status.clear()

	# ---- knocked out by pain; comes to once it eases
	ks.pain = KCombatStats.KO_PAIN + 10.0
	run(0.2)
	ok("past the pain she can bear she is knocked out", (kf["ai"] as KCombatAI).out and String(combat.call("consciousness", kira)) == "knocked out")
	ok("... and is not dead", not bool(kf.get("dead", true)))
	run(2.0)
	ok("still out while it hurts", (kf["ai"] as KCombatAI).out)
	ks.pain = 10.0
	var woke_t := run(12.0, func() -> bool: return not (kf["ai"] as KCombatAI).out)
	ok("with the pain eased she comes to, and stands in the fight again", not (kf["ai"] as KCombatAI).out and String(combat.call("consciousness", kira)) in ["awake", "dazed"]
		and ks.stamina >= 0.5 * ks.max_stamina, "after %.1f s" % woke_t)

	# ---- too little blood: out, then dying; a bandage stabilises, a medkit brings her round
	ks.blood_pool = 0.2 * ks.max_blood_pool
	ks.limbs["chest"]["bleed_rate"] = 1.0
	run(0.5)
	ok("with too little blood she goes down dying", (kf["ai"] as KCombatAI).out and String(combat.call("consciousness", kira)) == "dying")
	var bo := float(combat.call("bleed_out_s", kf))
	ok("... with a count to bleeding out", bo > 3.0 and bo < 60.0, "%.0f s" % bo)
	var sd: Dictionary = kira.call("status") if kira.has_method("status") else {}
	var cs: Dictionary = combat.call("status_of", kira)
	ok("the status window shows Dying with its count, and the Stamina and Pain bars",
		(cs["effects"] as Array).any(func(e): return String(e["label"]).begins_with("Dying"))
		and (cs["combat_bars"] as Array).any(func(b): return String(b["label"]) == "Stamina") and (cs["combat_bars"] as Array).any(func(b): return String(b["label"]) == "Pain"))
	var kiri_uses := (KCombatAbilities.of(combat, kiri) as Array).map(func(a): return String(a["id"]))
	ok("Kiri, carrying bandages, has Revive", kiri_uses.has("use:revive"), str(kiri_uses.filter(func(x): return String(x).begins_with("use:"))))
	(kiri.get("inv") as RefCounted).call("remove", "medkit", 9)
	var rv: Dictionary = combat.call("use_tool", kiri, "revive")
	ok("a bandage stabilises her: the bleeding stopped, but too little blood to come to",
		bool(rv.get("ok", false)) and String(combat.call("consciousness", kira)) == "stable" and float(ks.limbs["chest"]["bleed_rate"]) == 0.0, str(rv.get("why", "")))
	var bl := ks.blood_pool
	run(3.0)
	ok("stable, she does not bleed on", ks.blood_pool >= bl - 0.01 and (kf["ai"] as KCombatAI).out, "%.1f -> %.1f" % [bl, ks.blood_pool])
	(kiri.get("inv") as RefCounted).call("add", "medkit", 1)
	run(4.5)
	var rv2: Dictionary = combat.call("use_tool", kiri, "revive")
	run(3.0, func() -> bool: return not (kf["ai"] as KCombatAI).out)
	ok("a medkit gives her blood enough, and she comes to", bool(rv2.get("ok", false)) and not (kf["ai"] as KCombatAI).out,
		"%s; blood %.0f, pain %.0f" % [str(rv2.get("why", "")), ks.blood_pool, ks.pain_felt()])

	# ---- left dying, she dies
	js.blood_pool = 0.1 * js.max_blood_pool
	run(0.5)
	ok("Kiri, bleeding out with nobody to help, is dying", String(combat.call("consciousness", kiri)) == "dying")
	run(40.0, func() -> bool: return bool(jf.get("dead", false)))      # (a dying body loses blood faster than it makes it)
	ok("... and dies", bool(jf.get("dead", false)) and String(combat.call("consciousness", kiri)) == "dead")
	var rv3: Dictionary = combat.call("use_tool", kira, "revive")
	ok("the dead cannot be revived", not bool(rv3.get("ok", false)), str(rv3.get("why", "")))
	_end()
	return true


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
