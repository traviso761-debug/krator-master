extends SceneTree
## Athletics and stealth (KInventory.athletic_carry, kparty_member.gait, KCombatAI.notices, the director's unseen blow,
## kparty_combat Sneak, mines laid hidden, a buried Stalker's tread), headless:
##   <godot> --headless --path godot --script res://tests/stealth_test.gd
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


func run(seconds: float, until: Callable = Callable()) -> void:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		t += 0.05
		if until.is_valid() and bool(until.call()):
			break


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

	# ---- athletics: what she carries, how fast she goes
	var inv: RefCounted = kira.get("inv")
	inv.set("athletics", 50.0)
	var cap50 := float(inv.call("cap_kg"))
	inv.set("athletics", 100.0)
	var cap100 := float(inv.call("cap_kg"))
	inv.set("athletics", 10.0)
	var cap10 := float(inv.call("cap_kg"))
	ok("athletics carries more: a quarter more at the top, less with none", is_equal_approx(cap100, cap50 * 1.25) and cap10 < cap50,
		"%.0f / %.0f / %.0f kg" % [cap10, cap50, cap100])
	kira.set("athletics", 100.0)
	var fast := float(kira.call("speed_now"))
	kira.set("athletics", 10.0)
	var slow := float(kira.call("speed_now"))
	ok("... and goes faster", fast > slow * 1.2, "%.2f against %.2f m/s" % [fast, slow])
	kira.set("sneaking", true)
	ok("sneaking she goes at 60%", is_equal_approx(float(kira.call("speed_now")), slow * 0.6), "%.2f" % float(kira.call("speed_now")))
	kira.set("sneaking", false)
	kira.set("athletics", 50.0)
	inv.set("athletics", 50.0)
	var kf: Dictionary = combat.call("ready_member", kira)
	var jf: Dictionary = combat.call("ready_member", kiri)
	var ks := kf["stats"] as KCombatStats
	var kb := kf["brain"] as KCombatBrain
	var mv50 := kb.stance_move_speed_mult()
	ks.athletics = 100.0
	ok("in a fight too: athletics moves her faster", kb.stance_move_speed_mult() > mv50 * 1.1, "%.2f against %.2f" % [kb.stance_move_speed_mult(), mv50])
	ks.athletics = 50.0

	# ---- stealth: who a foe notices, and how near
	var raiders: Array = yard.call("raid", 1, 20.0, 0.6)
	var raider: Node3D = raiders[0]
	var rf: Dictionary = combat.call("fighter", raider)
	var rai := rf["ai"] as KCombatAI
	rai.no_orders()
	rai.target = null
	var kai := kf["ai"] as KCombatAI
	var jai := jf["ai"] as KCombatAI
	var rp: Vector3 = raider.call("feet")
	var ry := float(raider.get("yaw"))
	var fwd := Vector3(sin(ry), 0.0, cos(ry))
	kiri.position = rp + fwd * 6.0
	ks.stealth = 100.0
	kira.set("stealth", 100.0)
	kira.set("sneaking", true)
	ks.sneaking = true
	kira.position = rp + fwd * 3.0
	var open_r := rai.notice_m(jai)
	var sneak_r := rai.notice_m(kai)
	ok("a foe notices one walking openly 6 m ahead", rai.notices(jai, 6.0), "within %.1f m" % open_r)
	ok("... but not her, sneaking 3 m ahead", not rai.notices(kai, 3.0), "within %.2f m" % sneak_r)
	ks.stealth = 40.0
	var mid_r := rai.notice_m(kai)
	ok("less stealth, seen further off", mid_r > sneak_r * 3.0, "%.2f m at 40 against %.2f at 100" % [mid_r, sneak_r])
	rai.light_fn = func(_p: Vector3) -> float: return 0.15
	var dark_r := rai.notice_m(kai)
	ok("the dark hides her better", dark_r < mid_r * 0.6, "%.2f m by night" % dark_r)
	rai.light_fn = Callable()
	kira.position = rp - fwd * 3.0
	ok("... and so does coming from behind", rai.notice_m(kai) < mid_r * 0.5, "%.2f m behind" % rai.notice_m(kai))
	ks.stealth = 100.0
	kira.position = rp + fwd * 0.4
	ok("however stealthy, bumping into one is noticed", rai.notice_m(kai) < 0.4 and rai.notices(kai, 0.4), "%.2f" % rai.notice_m(kai))
	rai.aware.clear()

	# ---- the unseen blow: from behind, sneaking, it cannot be met and lands harder
	ks.stealth = 100.0
	kira.position = rp - fwd * 1.0
	run(0.05)
	var key := String((KCombatAbilities.of(combat, kira).filter(func(a): return a["kind"] == "move")[0] as Dictionary)["key"])
	var director := combat.get("director") as KCombatDirector
	var rb := rf["brain"] as KCombatBrain
	var ex: Dictionary = director.begin_exchange(kb, rb, key)
	ok("her first blow, unseen from behind, is a clean hit the foe never saw", bool(ex.get("unseen", false)) and String(ex.get("outcome", "")) == "hit", str(ex.get("outcome", "")))
	ok("... and gives her away", rai.aware.has(kai))
	var hp0 := 0.0
	for z: String in KCombatStats.LIMBS:
		hp0 += float((rf["stats"] as KCombatStats).limbs[z]["hp"])
	run(1.5)
	var ex2: Dictionary = director.begin_exchange(kb, rb, key) if not rai.out else {}
	ok("her next is seen", ex2.is_empty() or not bool(ex2.get("unseen", false)))

	# ---- a mine laid by a stealthy hand is hidden the better
	var lo := KCombatStats.new("human", 100.0)
	lo.stealth = 10.0
	var hi := KCombatStats.new("human", 100.0)
	hi.stealth = 100.0
	var sub_lo: float = combat.call("mine_subtle", lo)
	var sub_hi: float = combat.call("mine_subtle", hi)
	ok("a stealthy hand lays a mine only an elite eye finds", sub_hi >= KHazardSet.ELITE_S and sub_lo < KHazardSet.ELITE_S, "%.2f against %.2f" % [sub_hi, sub_lo])

	# ---- Sneak on the bar; the status window says so
	kira.set("sneaking", false)
	ks.sneaking = false
	var ab := (KCombatAbilities.of(combat, kira) as Array).map(func(a): return String(a["id"]))
	ok("anyone has Sneak on the bar", ab.has("use:sneak"))
	var sn: Dictionary = combat.call("use_tool", kira, "sneak")
	var cs: Dictionary = combat.call("status_of", kira)
	ok("Sneak sets her moving quietly, and the status window shows it", bool(sn.get("ok", false)) and bool(kira.get("sneaking")) and ks.sneaking
		and (cs["effects"] as Array).any(func(e): return String(e["label"]) == "Sneaking"), str(sn.get("why", "")))
	ok("... with her stealth and athletics in the details", (cs["details"] as Array).any(func(d): return String(d[0]) == "Stealth")
		and (cs["details"] as Array).any(func(d): return String(d[0]) == "Body" and String(d[1]).contains("athletics")))
	run(0.5)
	combat.call("use_tool", kira, "sneak")
	ok("again, and she walks openly", not bool(kira.get("sneaking")) and not ks.sneaking)

	# ---- a buried Stalker does not feel a sneak's tread; it rises on one walking openly
	combat.call("discharge", raider)
	(raider as Node3D).position = Vector3(40.0, 0.0, 40.0)
	kai.target = null
	run(3.0)                                         # (her swing done, she stands easy)
	ks.perception = 10.0
	(jf["stats"] as KCombatStats).perception = 10.0
	var k0: Vector3 = kira.call("feet")
	kira.set("sneaking", true)
	ks.sneaking = true
	var amb: Dictionary = combat.call("add_ambush", "st_blade", k0 + Vector3(0.0, 0.0, 10.0), "foe")
	var stn := (amb["body"] as KMechBody).mech
	for o_v: Variant in ms:
		if o_v != kira:
			(o_v as Node3D).position = k0 + Vector3(0.0, 0.0, -30.0)
			(o_v as Node3D).set("slaved", true)        # (the others stay back: no follower walks over it behind her)
	kira.call("go_to", [k0 + Vector3(1.5, 0.0, 0.0), k0 + Vector3(1.5, 0.0, 20.0)])      # (1.5 m to one side: treading on it wakes it)
	var closest := {"d": INF}
	run(20.0, func() -> bool:
		closest["d"] = minf(float(closest["d"]), ((kira.call("feet") as Vector3) - (amb["body"] as Node3D).position).length())
		return bool(amb["risen"]))
	ok("sneaking over its ground, she walks past a buried Stalker that never rises", not bool(amb["risen"]) and float(closest["d"]) < stn.ambush_radius_m,
		"passed %.1f m from it, its ground %.1f m" % [float(closest["d"]), stn.ambush_radius_m])
	kira.set("sneaking", false)
	kira.position = (amb["body"] as Node3D).position + Vector3(0.0, 0.0, -1.0)
	run(6.0, func() -> bool: return bool(amb["risen"]))
	ok("walking openly onto it, it rises", bool(amb["risen"]))
	_end()
	return true


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
