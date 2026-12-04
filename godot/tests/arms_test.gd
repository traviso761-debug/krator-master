extends SceneTree
## Armour, armour-piercing and the Ancients' artifacts (krator/combat/kcombat_arms.gd, KCombatStats' armor_pen and shield,
## kparty_combat's arm and enlist_mech; party_yard.tscn), headless:
##   <godot> --headless --path godot --script res://tests/arms_test.gd
## The plate's numbers first; then a Stalker in the yard: the sisters' swords barely mark it, AP rounds and grenades bring
## it down; then each artifact in a fight: a laser, a heat ray, a freeze ray, a teleporter, a shield.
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


func plated() -> KCombatStats:
	var st := KCombatStats.new("aidol")
	st.configure_from_kchar({"id": "plate", "species": "aidol", "toughness": 75.0, "armor_cut": 0.72, "armor_pierce": 0.65, "armor_blunt": 0.48})
	return st


func _initialize() -> void:
	# ---- the plate
	var dmg := {}
	for k: Array in [["sword", 40.0, "cut", 0.0], ["ball", 26.0, "pierce", 0.0], ["ap", 24.0, "pierce", 0.8], ["blast", 40.0, "blast", 0.0], ["laser", 22.0, "laser", 0.3]]:
		var st := plated()
		dmg[k[0]] = float(st.apply_limb_damage("chest", float(k[1]), String(k[2]), true, float(k[3]))["damage"]) / float(k[1])
	ok("plate turns a sword and a ball round; AP, a blast and a laser go through most of it",
		float(dmg["sword"]) < 0.25 and float(dmg["ball"]) < 0.3 and float(dmg["ap"]) > 2.2 * float(dmg["ball"]) and float(dmg["blast"]) > 2.0 * float(dmg["sword"]) and float(dmg["laser"]) > float(dmg["ball"]),
		"share of the hit taken: sword %.2f, ball %.2f, AP %.2f, blast %.2f, laser %.2f" % [dmg["sword"], dmg["ball"], dmg["ap"], dmg["blast"], dmg["laser"]])
	var bare := KCombatStats.new("human")
	ok("on a bare body, AP is no better than ball", absf(float(bare.apply_limb_damage("left_arm", 24.0, "pierce", true, 0.8)["damage"]) - float(KCombatStats.new("human").apply_limb_damage("left_arm", 24.0, "pierce", true, 0.0)["damage"])) < 0.01)
	# ---- the shield
	var sh := KCombatStats.new("human")
	sh.shield_max = 60.0
	sh.shield = 60.0
	var h0 := float(sh.limbs["chest"]["hp"])
	sh.apply_limb_damage("chest", 25.0, "cut")
	sh.apply_limb_damage("chest", 25.0, "pierce")
	var mid_hp := float(sh.limbs["chest"]["hp"])
	sh.apply_limb_damage("chest", 25.0, "laser")
	ok("a shield soaks blows until it breaks, then the body takes the rest", mid_hp == h0 and sh.shield == 0.0 and float(sh.limbs["chest"]["hp"]) < h0, "chest %.0f -> %.0f" % [h0, float(sh.limbs["chest"]["hp"])])
	for i in 20:
		sh.tick_shield(0.25)
	ok("it comes back after a quiet spell", sh.shield > 20.0, "%.0f" % sh.shield)
	var hf := float(sh.limbs["stomach"]["hp"])
	sh.apply_limb_damage("stomach", 10.0, "fire")
	ok("fire passes through it", float(sh.limbs["stomach"]["hp"]) < hf and sh.shield > 20.0)
	sh.status.is_machine = true
	sh.status.apply("emp", 1.0)
	sh.tick_shield(0.1)
	ok("an EMP drops it", sh.shield == 0.0)
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func run(seconds: float, each: Callable = Callable()) -> void:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		if each.is_valid():
			each.call()
		t += 0.05


func hp(st: KCombatStats) -> float:
	var s := 0.0
	for z: String in KCombatStats.LIMBS:
		s += maxf(0.0, float(st.limbs[z]["hp"]))
	return s


func whole(st: KCombatStats) -> void:
	for z: String in KCombatStats.LIMBS:
		st.limbs[z]["hp"] = st.limbs[z]["max_hp"]
		st.limbs[z]["bleed_rate"] = 0.0
		st.limbs[z]["crippled"] = false
	st.blood_pool = st.max_blood_pool
	st.pain = 0.0                 # (and no pain to pass out from: what is measured is the arms, not how long she stands)
	st.stamina = st.max_stamina
	st.poise = st.max_poise
	if not st.fearless and not st.routed:
		st.morale = maxf(st.morale, 70.0)      # (and steady: nerve is morale_test's)
		KCombatMorale.sync(st)


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	party = yard.get("party")
	combat = yard.get("combat")
	var ms: Array = party.get("members")
	if ms.size() < 2 or not FileAccess.file_exists(KCombatStalker.STALKER_RIGS_GLB):
		print("SKIP  no character pieces or no stalker rig in this checkout")
		_end()
		return true
	for m_v: Variant in ms:                          # (athletics pinned at 50: the fight timed as these checks were written)
		(m_v as Node3D).set("athletics", 50.0)
		((m_v as Node3D).get("inv") as RefCounted).set("athletics", 50.0)
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]
	var k0: Vector3 = kira.call("feet")
	# ---- a Stalker at the gate
	var st_node := KCombatStalker.make("st_blade", combat.get("director"), combat.get("links"))
	var body := KMechBody.new().take(st_node, "Stalker", party.get("ground_y"))
	party.add_child(body)
	body.position = k0 + Vector3(0.0, 0.0, 9.0)
	var sf: Dictionary = combat.call("enlist_mech", body, "foe")
	for m: Node3D in [kira, kiri]:
		combat.call("enlist", m, "party")
	var sst := sf["stats"] as KCombatStats
	ok("a Stalker joins the fight: plated, a machine, its own brain and clips", not sf.is_empty() and sst.status.is_machine and float(sst.limbs["chest"]["armor_cut"]) >= 0.65,
		"armour cut %.2f" % float(sst.limbs["chest"]["armor_cut"]))
	var hp0 := hp(sst)
	var moved := {"far": 0.0}
	var p0: Vector3 = body.feet()
	# (the sisters kept whole: what is measured is what they do to it, not how long they last)
	var sis: Array = [kira, kiri].map(func(m): return (combat.call("fighter", m) as Dictionary)["stats"])
	var keep := func() -> void:
		for s2: Variant in sis:
			whole(s2)
	run(20.0, func() -> void:
		keep.call()
		moved["far"] = maxf(float(moved["far"]), (body.feet() - p0).length()))
	var sword_loss := hp0 - hp(sst)
	ok("it walks in and fights", float(moved["far"]) > 2.0 and int(combat.get("exchanges")) >= 1, "moved %.1f m, %d exchanges" % [float(moved["far"]), int(combat.get("exchanges"))])
	ok("twenty seconds of swords barely mark it", sword_loss < 0.35 * hp0, "%.0f of %.0f lost" % [sword_loss, hp0])
	# the Stalker whole again; now Kira has a rifle with AP rounds and Kiri grenades
	whole(sst)
	combat.call("arm", kira, "rifle", "ap")
	combat.call("arm", kiri, "grenade", "frag")
	var shots := {"n": 0, "hits": 0}
	combat.connect("fired", func(_s: Node3D, _t: Node3D, id: String, hit: bool, _d: float):
		shots["n"] = int(shots["n"]) + 1
		if hit:
			shots["hits"] = int(shots["hits"]) + 1)
	var t_kill := {"t": -1.0, "c": 0.0}
	run(40.0, func() -> void:
		keep.call()
		t_kill["c"] = float(t_kill["c"]) + 0.05
		if float(t_kill["t"]) < 0.0 and ((sf["ai"]) as KCombatAI).out:
			t_kill["t"] = float(t_kill["c"]))
	ok("AP rounds and grenades bring the Stalker down", ((sf["ai"]) as KCombatAI).out or hp(sst) < 0.4 * hp0,
		"down at %.1f s; %d shots and throws, %d landed; %.0f of %.0f left" % [float(t_kill["t"]), int(shots["n"]), int(shots["hits"]), hp(sst), hp0])
	# ---- the artifacts, each on a raider (the Stalker out of it first)
	combat.call("discharge", body)
	body.queue_free()
	var raiders: Array = yard.call("raid", 3, 14.0, 0.6)
	# (Kiri stands well back, so her teleporter has the distance it wants)
	var rp: Vector3 = (raiders[0] as Node3D).call("feet")
	kiri.position = Vector3(rp.x, kiri.position.y, rp.z - 22.0)
	kiri.call("stop")
	var blink_from := {"d": -1.0}
	var rf: Array = raiders.map(func(r): return combat.call("fighter", r))
	armed_clear(kira)
	armed_clear(kiri)
	combat.call("arm", kira, "laser")
	combat.call("arm", kiri, "freeze_ray")
	combat.call("arm", kiri, "heat_ray")
	combat.call("arm", kira, "shield")
	combat.call("arm", kiri, "teleporter")
	var seen := {"laser": false, "freeze": false, "heat": false, "blink": false, "shield_took": 0.0}
	var kst := (combat.call("fighter", kira) as Dictionary)["stats"] as KCombatStats
	kst.shield_hit.connect(func(a: float, _l: float): seen["shield_took"] = float(seen["shield_took"]) + a)
	combat.connect("fired", func(_s: Node3D, _t: Node3D, id: String, _hit: bool, _d: float):
		if id == "laser":
			seen["laser"] = true
		elif id == "freeze_ray":
			seen["freeze"] = true
		elif id == "heat_ray":
			seen["heat"] = true
		elif id == "teleporter":
			seen["blink"] = true
			blink_from["d"] = ((kiri.call("feet") as Vector3) - (_t.call("feet") as Vector3)).length())
	var status_seen := {"freezing": false, "burning": false}
	run(25.0, func() -> void:
		whole(sis[1])
		for r_v: Variant in rf:
			var st2 := (r_v as Dictionary)["stats"] as KCombatStats
			if st2.status.has("freezing"):
				status_seen["freezing"] = true
			if st2.status.has("burning"):
				status_seen["burning"] = true)
	ok("the laser fires and the raiders burn and freeze under the rays", bool(seen["laser"]) and bool(seen["freeze"]) and bool(seen["heat"]) and bool(status_seen["freezing"]) and bool(status_seen["burning"]),
		str(seen) + " " + str(status_seen))
	ok("the teleporter steps Kiri out of the air beside a raider", bool(seen["blink"]) and float(blink_from["d"]) < 2.5, "%s, landed %.1f m from it" % [str(seen["blink"]), float(blink_from["d"])])
	ok("Kira's shield takes blows meant for her", float(seen["shield_took"]) > 0.0, "%.0f soaked" % float(seen["shield_took"]))
	_end()
	return true


func armed_clear(m: Node3D) -> void:
	(combat.get("armed") as Dictionary).erase(m)


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
