extends SceneTree
## Stalker ambushes as hazards and the party's mines and grenades (kparty_combat add_ambush, arm "mines" / "grenade";
## KHazardSet's elite spotting; party_yard.tscn), headless:
##   <godot> --headless --path godot --script res://tests/ambush_test.gd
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
	# ---- only an elite eye spots a buried Stalker, and before it walks into its ground
	var hz := KHazardSet.new()
	root.add_child(hz)
	hz.add(KHazard.record("buried", Vector3(0, 0, 0), {"kind": "hunter", "shape": {"type": "cyl", "r": 9.5, "h": 3.0}, "tell": {"subtle": 0.92}}))
	var when := {}
	for who: Array in [["keen", 95.0], ["good", 60.0]]:
		var kn := {}
		when[who[0]] = INF
		# walking in from 20 m at a walking pace
		for i in 400:
			var x := 20.0 - float(i) * 0.05 * 1.4
			if x < 0.0:
				break
			hz.step(0.05)
			hz.notice(Vector3(x, 0, 0), INF, kn, 0.05, float(who[1]), String(who[0]))
			if kn.has("buried"):
				when[who[0]] = x
				break
	ok("an elite eye spots a buried Stalker before it walks into its ground; a good one never does", float(when["keen"]) > 9.5 and is_inf(float(when["good"])),
		"keen at %.1f m, good %s" % [float(when["keen"]), str(when["good"])])
	hz.queue_free()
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
	var k0: Vector3 = kira.call("feet")
	for m: Node3D in [kira, kiri]:
		combat.call("enlist", m, "party")
	var sk := (combat.call("fighter", kira) as Dictionary)["stats"] as KCombatStats
	# ---- an ambush ahead; Kira's eye is keen: she spots it and the way round it avoids its ground
	sk.perception = 95.0
	var amb: Dictionary = combat.call("add_ambush", "st_blade", k0 + Vector3(0.0, 0.0, 14.0), "foe")
	var said: Array = []
	combat.connect("said", func(t: String): said.append(t))
	var kn: Dictionary = (combat.get("known") as Dictionary)["party"]
	var rid := String(amb["rec"]["id"])
	# she walks toward it, and stops when she sees it
	kira.call("go_to", [k0 + Vector3(0.0, 0.0, 14.0)])
	var seen_at := {"d": -1.0}
	run(9.0, func() -> void:
		if float(seen_at["d"]) < 0.0 and kn.has(rid):
			seen_at["d"] = ((kira.call("feet") as Vector3) - (k0 + Vector3(0.0, 0.0, 14.0))).length()
			kira.call("stop"))
	ok("walking toward it, Kira spots the buried Stalker before its ground, and says so", kn.has(rid) and float(seen_at["d"]) > (amb["body"] as KMechBody).mech.ambush_radius_m
		and not bool(amb["risen"]) and said.any(func(t): return String(t).begins_with("A Stalker buried")), "at %.1f m; %s" % [float(seen_at["d"]), str(said.slice(0, 2))])
	k0 = kira.call("feet")
	var way: Array = combat.call("_round_known", k0, [(amb["body"] as Node3D).position + Vector3(0.0, 0.0, 14.0)], "party")
	var a := k0
	var into := false
	for q_v: Variant in way:
		for k in 41:
			if KHazard.inside(amb["rec"], a.lerp(q_v as Vector3, float(k) / 40.0), false) >= 0.0:
				into = true
		a = q_v
	ok("the party's way past it goes round its ground", not into and way.size() >= 2, "%d points" % way.size())
	# ---- unspotted, it rises on whoever walks into its ground, and fights
	sk.perception = 10.0
	var sk2 := (combat.call("fighter", kiri) as Dictionary)["stats"] as KCombatStats
	sk2.perception = 10.0
	var amb2: Dictionary = combat.call("add_ambush", "st_blade", k0 + Vector3(-12.0, 0.0, 0.0), "foe")
	kiri.position = k0 + Vector3(-4.0, 0.0, 0.0)
	kiri.call("go_to", [k0 + Vector3(-12.0, 0.0, 0.0)])
	run(4.0)
	var body2 := amb2["body"] as KMechBody
	var f2: Dictionary = combat.call("fighter", body2)
	ok("walked into unseen, the Stalker bursts up and joins the fight", bool(amb2["risen"]) and not f2.is_empty() and said.has("A Stalker bursts from the ground"),
		"risen %s" % str(amb2["risen"]))
	combat.call("discharge", body2)
	body2.queue_free()
	(amb["body"] as Node3D).queue_free()
	combat.get("ambushes").clear()
	# ---- grenades: gravity drags them in and crushes; toxic poisons and leaves a cloud
	var raiders: Array = yard.call("raid", 3, 12.0, 0.6)
	run(0.2)
	var at: Vector3 = (raiders[0] as Node3D).call("feet") + Vector3(2.5, 0.0, 0.0)
	var r0: Vector3 = (raiders[0] as Node3D).call("feet")
	combat.call("explode_load", "gravity", at)
	run(0.6)
	var r1: Vector3 = (raiders[0] as Node3D).call("feet")
	var rs := (combat.call("fighter", raiders[0]) as Dictionary)["stats"] as KCombatStats
	ok("a gravity grenade drags a raider in and crushes it", Vector2(r1.x - at.x, r1.z - at.z).length() < Vector2(r0.x - at.x, r0.z - at.z).length() - 0.3 and rs.status.has("crushed"),
		"%.1f m -> %.1f m from it, %s" % [Vector2(r0.x - at.x, r0.z - at.z).length(), Vector2(r1.x - at.x, r1.z - at.z).length(), rs.status.describe()])
	var hz2 := combat.get("hazards") as KHazardSet
	var at2: Vector3 = (raiders[1] as Node3D).call("feet")
	combat.call("explode_load", "toxic", at2)
	run(0.3)
	var rs2 := (combat.call("fighter", raiders[1]) as Dictionary)["stats"] as KCombatStats
	var cloud := hz2.records.any(func(r): return String(KHazard.of(r).get("kind", "")) == "poison")
	ok("a toxic grenade poisons and leaves a cloud", rs2.status.has("poisoned") and cloud, rs2.status.describe())
	# ---- mines: Kiri sets one where a raider is coming; her side knows it, the raider steps on it
	(combat.get("armed") as Dictionary).clear()
	combat.call("arm", kiri, "mines", "explosive")
	var booms: Array = []
	hz2.detonated.connect(func(_r: Dictionary, _a: Vector3, load: String, _l: Dictionary): booms.append(load))
	var laid := {"id": ""}
	combat.connect("fired", func(_s: Node3D, _t: Node3D, id: String, _h: bool, _d: float):
		if id == "mines" and String(laid["id"]) == "":
			laid["id"] = "set")
	kiri.position = (raiders[2] as Node3D).call("feet") + Vector3(0.0, 0.0, -10.0)
	run(12.0)
	var party_knows := ((combat.get("known") as Dictionary)["party"] as Dictionary).keys().any(func(k): return String(k).contains("-mine-"))
	ok("Kiri sets a mine where a raider is coming; her side knows where", String(laid["id"]) == "set" and party_knows, str(laid))
	ok("a raider walks onto one and it goes off", booms.has("explosive"), str(booms))
	_end()
	return true


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
