extends SceneTree
## The mine launcher, the arc caster and the grappling claw (krator/combat/kcombat_arms.gd rows `mine_launcher`,
## `arc_caster`, `grapple`; kparty_combat `_use` kinds launch, chain, grapple; party_yard.tscn), headless:
##   <godot> --headless --path godot --script res://tests/arms_reach_test.gd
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


func run(seconds: float, each: Callable = Callable()) -> void:
	var t := 0.0
	while t < seconds:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		if each.is_valid():
			each.call()
		t += 0.05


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


func flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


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
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]
	for m: Node3D in [kira, kiri]:
		combat.call("enlist", m, "party")
	var sis: Array = [kira, kiri].map(func(m): return (combat.call("fighter", m) as Dictionary)["stats"])
	var armed := combat.get("armed") as Dictionary
	var hz := combat.get("hazards") as KHazardSet
	var ids: Array = []
	combat.connect("fired", func(_s: Node3D, _t: Node3D, id: String, _h: bool, _d: float): ids.append(id))
	# ---- the grappling claw: a raider 10 m off is reeled to blade's reach
	var raiders: Array = yard.call("raid", 1, 14.0, 0.0)
	var r0 := raiders[0] as Node3D
	var rf: Dictionary = combat.call("fighter", r0)
	var k0: Vector3 = kira.call("feet")
	r0.position = Vector3(k0.x, r0.position.y, k0.z + 10.0)
	r0.call("stop")
	kiri.position = Vector3(k0.x - 30.0, kiri.position.y, k0.z)
	kiri.call("stop")
	combat.call("arm", kira, "grapple")
	var closest := {"d": INF, "pulled": false}
	run(1.5, func() -> void:
		for s2: Variant in sis:
			whole(s2)
		whole(rf["stats"])
		if ids.has("grapple") and not bool(closest["pulled"]):
			closest["pulled"] = true
		if bool(closest["pulled"]):
			closest["d"] = minf(float(closest["d"]), flat(kira.call("feet"), r0.call("feet"))))
	ok("the grappling claw reels a raider from 10 m to blade's reach", bool(closest["pulled"]) and float(closest["d"]) < 2.0 and float(closest["d"]) > 0.8,
		"closest %.2f m" % float(closest["d"]))
	armed.erase(kira)
	combat.call("discharge", r0)
	r0.queue_free()
	# ---- against a Stalker (too heavy to move), it reels the thrower in
	var st_node := KCombatStalker.make("st_blade", combat.get("director"), combat.get("links"))
	var body := KMechBody.new().take(st_node, "Stalker", party.get("ground_y"))
	party.add_child(body)
	k0 = kira.call("feet")
	body.position = k0 + Vector3(0.0, 0.0, 11.0)
	var sf: Dictionary = combat.call("enlist_mech", body, "foe")
	var sp0 := body.feet()
	ids.clear()
	combat.call("arm", kira, "grapple")
	var hit := {"k": INF, "s": 0.0}
	run(1.2, func() -> void:
		for s2: Variant in sis:
			whole(s2)
		whole(sf["stats"])
		if ids.has("grapple"):
			hit["k"] = minf(float(hit["k"]), flat(kira.call("feet"), body.feet()))
			hit["s"] = maxf(float(hit["s"]), flat(body.feet(), sp0)))
	ok("on a Stalker the claw pulls Kira in to it instead", ids.has("grapple") and float(hit["k"]) < 2.2 and float(hit["k"]) > 0.8 and float(hit["s"]) < 3.0,
		"Kira came to %.2f m; the Stalker moved %.2f m on its own legs" % [float(hit["k"]), float(hit["s"])])
	armed.erase(kira)
	combat.call("discharge", body)
	body.queue_free()
	# ---- the arc caster: one cast strikes the raider aimed at and jumps on to the others close by
	raiders = yard.call("raid", 4, 12.0, 0.6)
	var rfs: Array = raiders.map(func(r): return combat.call("fighter", r))
	k0 = kira.call("feet")
	for i in raiders.size():
		(raiders[i] as Node3D).position = Vector3(k0.x - 3.0 + 2.0 * i, (raiders[i] as Node3D).position.y, k0.z + 9.0 + 0.8 * (i % 2))
		(raiders[i] as Node3D).call("stop")
	kiri.position = Vector3(k0.x - 30.0, kiri.position.y, k0.z)
	ids.clear()
	combat.call("arm", kira, "arc_caster")
	var most := {"n": 0, "shocked": 0}
	run(1.0, func() -> void:
		for s2: Variant in sis:
			whole(s2)
		if ids.has("arc_caster") and int(most["n"]) == 0:
			most["n"] = int(combat.get("last_chain"))
			most["shocked"] = rfs.filter(func(r): return ((r as Dictionary)["stats"] as KCombatStats).status.has("shocked")).size())
	ok("one bolt arcs from foe to foe: at least three struck and shocked", int(most["n"]) >= 3 and int(most["shocked"]) >= 3,
		"%d struck, %d shocked" % [int(most["n"]), int(most["shocked"])])
	armed.erase(kira)
	# ---- the mine launcher: an armed mine lands at a raider's feet and goes off under it
	ids.clear()
	var booms: Array = []
	hz.detonated.connect(func(r: Dictionary, _a: Vector3, load: String, _l: Dictionary):
		if String(r["id"]).begins_with("launched"):
			booms.append(load))
	# (the raiders back out at 14 m and coming on)
	k0 = kira.call("feet")
	for i in raiders.size():
		var rr := raiders[i] as Node3D
		rr.position = Vector3(k0.x - 3.0 + 2.0 * i, rr.position.y, k0.z + 14.0)
		rr.call("stop")
		whole((rfs[i] as Dictionary)["stats"])
	combat.call("arm", kira, "mine_launcher", "incendiary")
	run(3.0, func() -> void:
		for s2: Variant in sis:
			whole(s2))
	var lr: Array = hz.records.filter(func(r): return String(r["id"]).begins_with("launched"))
	if not lr.is_empty() and booms.is_empty():
		# (where the raiders go next is the fight's: the nearest is stood on it, the mine's own trigger is what is tested)
		var ap: Array = lr[0]["at"]
		var mp := Vector3(float(ap[0]), 0.0, float(ap[ap.size() - 1]))
		var near := raiders.reduce(func(a, r): return r if a == null or ((r as Node3D).call("feet") as Vector3).distance_to(mp) < ((a as Node3D).call("feet") as Vector3).distance_to(mp) else a, null) as Node3D
		near.position = Vector3(mp.x, near.position.y, mp.z)
		run(1.5)
	var launched := hz.records.filter(func(r): return String(r["id"]).begins_with("launched")).size()
	var knows := ((combat.get("known") as Dictionary)["party"] as Dictionary).keys().any(func(k): return String(k).begins_with("launched"))
	ok("the launcher lobs a mine to a raider's feet; Kira's side knows it", ids.has("mine_launcher") and (launched > 0 or booms.size() > 0) and knows,
		"%d launched, %d laid" % [ids.count("mine_launcher"), launched])
	ok("a launched mine goes off under a raider", booms.has("incendiary"), str(booms))
	_end()
	return true


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
