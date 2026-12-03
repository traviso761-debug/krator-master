extends SceneTree
## Hazards in a fight (krator/party/kparty_combat.gd with its KHazardSet; party_yard.tscn), headless:
##   <godot> --headless --path godot --script res://tests/hazard/hazard_fight_test.gd
## A lava pool between a raider and the sisters: both sides see it, and the raider walks round it to reach them, never
## through it; a hot dust storm slows them and blinds them; a mine laid where a fighter will step, unknown, goes off.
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


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	party = yard.get("party")
	combat = yard.get("combat")
	var ms: Array = party.get("members")
	if ms.size() < 2:
		print("SKIP  no character pieces in this checkout")
		quit(0)
		return true
	var kira: Node3D = ms[0]
	var hz := combat.get("hazards") as KHazardSet
	var raiders: Array = yard.call("raid", 1, 12.0, 0.6)
	var r: Node3D = raiders[0]
	var k0: Vector3 = kira.call("feet")
	var r0: Vector3 = r.call("feet")
	var mid := (k0 + r0) * 0.5
	var lava := hz.add(KHazard.record("fight-lava", Vector3(mid.x, 0.0, mid.z), {"kind": "lava", "shape": {"type": "cyl", "r": 2.2, "h": 0.6}}))
	var seen := {"into": 0, "closest": INF}          # (a lambda captures locals by value: a dictionary is shared)
	run(14.0, func() -> void:
		var p: Vector3 = r.call("feet")
		if KHazard.inside(lava, p, false) >= 0.0:
			seen["into"] = int(seen["into"]) + 1
		for m_v: Variant in ms:
			var q: Vector3 = (m_v as Node3D).call("feet")
			seen["closest"] = minf(float(seen["closest"]), Vector2(p.x - q.x, p.z - q.z).length()))
	var into := int(seen["into"])
	var closest := float(seen["closest"])
	var kn: Dictionary = combat.get("known")
	ok("both sides see the lava pool", (kn["foe"] as Dictionary).has("fight-lava") and (kn["party"] as Dictionary).has("fight-lava"), str(kn))
	ok("the raider reaches the sisters round it, never stepping in", into == 0 and (closest < 3.0 or int(combat.get("exchanges")) >= 1),
		"%d steps in, came within %.1f m of a sister, %d exchanges" % [into, closest, int(combat.get("exchanges"))])
	# a grove barred to the raiders' people (their culture the fight's `cultures`), between a raider and the sisters: its
	# way goes round it; the party's (no culture of its own here) goes through
	combat.get("cultures")["foe"] = "raider"
	var ra: Vector3 = Vector3(k0.x, 0.0, k0.z + 14.0)
	var mid2 := (ra + k0) * 0.5
	hz.add_taboo("fight-grove", mid2, {"type": "poly", "pts": [[-9, -2.5], [9, -2.5], [9, 2.5], [-9, 2.5]], "h": 2.0}, ["raider"], "the grove")
	var ai_r := (combat.call("fighter", r) as Dictionary)["ai"] as KCombatAI
	var foe_way: Array = ai_r.route.call(ra, k0)
	var crosses := func(way: Array, from: Vector3) -> bool:
		var a := from
		for q_v: Variant in way:
			for k in 41:
				var q := a.lerp(q_v as Vector3, float(k) / 40.0)
				if not hz.forbids(q.x, q.z, "raider").is_empty():
					return true
			a = q_v
		return false
	var party_way: Array = combat.call("_round_known", ra, [k0], "party")
	ok("a raider's way goes round a grove barred to its people; the party's goes through", not foe_way.is_empty() and not bool(crosses.call(foe_way, ra))
		and bool(crosses.call(party_way, ra)), "raider %d points, party %d" % [foe_way.size(), party_way.size()])
	hz.taboos.clear()
	combat.get("cultures")["foe"] = ""
	# a mine nobody knows, where the raider stands: it goes off
	var booms: Array = []
	hz.detonated.connect(func(_rec: Dictionary, _a: Vector3, load: String, _l: Dictionary): booms.append(load))
	var standing: Node3D = null
	for fv: Variant in combat.get("fighters") as Array:
		if not ((fv as Dictionary)["ai"] as KCombatAI).out:
			standing = (fv as Dictionary)["member"]
	if standing != null:
		hz.lay_mine("stun", standing.call("feet") as Vector3, {"arm": 0.0})
		run(0.2)
	ok("an unknown mine under a fighter goes off", booms == ["stun"], str(booms))
	# a throat's in-breath drags a fighter toward it, and holds it back
	var dragged: Node3D = null
	for fv2: Variant in combat.get("fighters") as Array:
		if not ((fv2 as Dictionary)["ai"] as KCombatAI).out:
			dragged = (fv2 as Dictionary)["member"]
	if dragged != null:
		var d0: Vector3 = dragged.call("feet")
		hz.add(KHazard.record("fight-throat", d0 + Vector3(5.0, 0.0, 0.0), {"kind": "grab", "dose": 0.0, "falloff": "linear",
			"shape": {"type": "cyl", "r": 9.0, "h": 4.0}, "move": {"speed": 0.4, "pull": 3.0}}))
		dragged.call("stop")
		run(1.0)
		var d1: Vector3 = dragged.call("feet")
		ok("a throat's in-breath drags a fighter toward it", d1.x - d0.x > 0.5, "%.2f m toward it" % (d1.x - d0.x))
		hz.remove("fight-throat")
	# a hot dust storm: everyone short of breath and slower, and blind past a few hundred metres
	hz.provide("dust", func(_p: Vector3, _t: float) -> float: return 300.0)
	hz.provide("temperature", func(_p: Vector3, _t: float) -> float: return 55.0)
	run(20.0)
	var fk: Dictionary = combat.call("fighter", kira)
	var sk := fk["stats"] as KCombatStats
	ok("in a hot dust storm the sisters tire and cannot see far", sk.status.has("breathless") and sk.status.has("overheated") and sk.status.sight_m < 300.0,
		"%s, sight %.0f m" % [sk.status.describe(), sk.status.sight_m])
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
	return true
