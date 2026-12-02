extends SceneTree
## Ruins that give way and come down, and spotting by perception (krator/hazard/kruin.gd, KHazardSet.notice; party_yard.tscn
## for the fight), headless:   <godot> --headless --path godot --script res://tests/hazard/ruin_test.gd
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
	bare()
	spotting()
	yard = (load("res://party_yard.tscn") as PackedScene).instantiate() as Node3D
	root.add_child(yard)


func _weak(r: KRuin, storey: int) -> Dictionary:
	for pc: Dictionary in r.pieces:
		if bool(pc["weak"]) and String(pc["state"]) == "intact" and int(pc["storey"]) == storey:
			return pc
	return {}


func _sound(r: KRuin, storey: int) -> Dictionary:
	for pc: Dictionary in r.pieces:
		if not bool(pc["weak"]) and String(pc["state"]) == "intact" and int(pc["storey"]) == storey:
			return pc
	return {}


func _mid(r: KRuin, pc: Dictionary) -> Vector3:
	return r.position + Vector3((float(pc["x0"]) + float(pc["x1"])) * 0.5, float(pc["y"]), (float(pc["z0"]) + float(pc["z1"])) * 0.5)


func bare() -> void:
	var hz := KHazardSet.new()
	root.add_child(hz)
	var r := KRuin.new()
	root.add_child(r)
	r.build({"id": "r1", "at": Vector3(100, 0, 0), "w": 12.0, "d": 9.0, "storeys": 2, "seed": 7, "weak": 0.4, "hp": 100.0}, hz)
	var weak := _weak(r, 1)
	var sound := _sound(r, 1)
	ok("a ruin of two storeys: floors, ramps, columns, walls; some pieces weak, each a hazard record", r.pieces.size() == 12 and r.ramps.size() == 2
		and not weak.is_empty() and hz.by_id.has(String(weak["id"])) and String(KHazard.of(hz.by_id[String(weak["id"])])["kind"]) == "collapse",
		"%d pieces, %d weak" % [r.pieces.size(), r.pieces.filter(func(p): return bool(p["weak"])).size()])
	# standing: the ground floor's ground, a ramp half way, the floor at the top
	var rp: Dictionary = r.ramps[0]
	var mid_x := (float(rp["x0"]) + float(rp["x1"])) * 0.5 + 100.0
	var mz := (float(rp["z0"]) + float(rp["z1"])) * 0.5
	var on_ramp := r.floor_at(mid_x, mz, 1.5)
	var sm := _mid(r, sound)
	ok("the ramp rises to the floor, and the floor bears a walker at its height", absf(on_ramp - 1.7) < 0.3 and absf(r.floor_at(sm.x, sm.z, sm.y + 0.1) - sm.y) < 0.01
		and r.floor_at(sm.x, sm.z, 0.0) == -INF, "ramp %.2f m half way; floor %.2f" % [on_ramp, r.floor_at(sm.x, sm.z, sm.y + 0.1)])
	# a weak piece holds a moment, then gives way; a sound one holds
	var wm := _mid(r, weak)
	var fell := {}
	r.load_at(Vector3(sm.x, sm.y, sm.z), 2.0)
	for i in 12:
		var got := r.load_at(Vector3(wm.x, wm.y - 0.06, wm.z), 0.05)
		if not got.is_empty():
			fell = got
	ok("a weak piece gives way after half a second underfoot; a sound one holds", not fell.is_empty() and String(_sound(r, 1).get("state", "")) == "intact" and not hz.by_id.has(String(weak["id"])),
		str(fell.get("state", "-")))
	for i in 60:
		r.step(0.05)
	ok("it falls to the floor below (the ground), and there is no floor where it was", String(weak["state"]) == "rubble" and r.floor_at(wm.x, wm.z, wm.y + 0.1) < wm.y - 1.0,
		"%s, floor now %.2f" % [String(weak["state"]), r.floor_at(wm.x, wm.z, wm.y + 0.1)])
	# blasts: a light one at a distance leaves it standing, a heavy one near brings it down
	var crushes: Array = []
	r.crushed.connect(func(a: Vector3, rad: float, dmg: float): crushes.append([a, rad, dmg]))
	r.damage(Vector3(130, 0, 0), 12.0, 50.0)
	ok("a blast too far off does nothing to it", not r.down and r.hp == 100.0, "hp %.0f" % r.hp)
	r.damage(Vector3(104, 0, 0), 12.0, 60.0)
	var stood := not r.down
	r.damage(Vector3(104, 0, 0), 12.0, 60.0)
	for i in 80:
		r.step(0.05)
	var standing := r.pieces.filter(func(p): return String(p["state"]) == "intact").size()
	ok("one close blast shakes it, a second brings it down: floors fall, debris crushes, rubble is left", stood and r.down and standing == 0 and crushes.size() >= 3
		and hz.by_id.has("r1:rubble") and bool(KHazard.nav(hz.by_id["r1:rubble"])["travel"] > 1.0), "%d crushes, %d pieces standing" % [crushes.size(), standing])
	hz.queue_free()
	r.queue_free()


func spotting() -> void:
	var hz := KHazardSet.new()
	root.add_child(hz)
	hz.add(KHazard.record("trap-a", Vector3(0, 0, 0), {"kind": "trap", "shape": {"type": "cyl", "r": 0.5, "h": 0.5}}))
	var times := {}
	for who: Array in [["keen", 90.0, 1.0], ["dull", 10.0, 1.0], ["keen-night", 90.0, 0.15]]:
		var kn := {}
		var t := -1.0
		for i in 600:
			hz.step(0.05)
			hz.notice(Vector3(6, 0, 0), INF, kn, 0.05, float(who[1]), String(who[0]), float(who[2]))
			if kn.has("trap-a"):
				t = float(i) * 0.05
				break
		times[who[0]] = t
	ok("a keen eye spots a trap six metres off in seconds; a dull one does not in thirty", float(times["keen"]) >= 0.0 and float(times["keen"]) < 15.0 and float(times["dull"]) < 0.0,
		str(times))
	ok("at night the same keen eye does not see it from there", float(times["keen-night"]) < 0.0, str(times))
	var kn2 := {}
	var t2 := -1.0
	for i in 400:
		hz.step(0.05)
		hz.notice(Vector3(0.8, 0, 0), INF, kn2, 0.05, 10.0, "probe")
		if kn2.has("trap-a"):
			t2 = float(i) * 0.05
			break
	ok("a dull eye finds it standing beside it, feeling for it", t2 >= 0.0 and t2 < 15.0, "%.2f s" % t2)
	var kn3 := {}
	hz.provide("visibility", func(_p: Vector3, _t: float) -> float: return 4.0)
	var s3: float = hz.sight(Vector3(6, 0, 0))["range"]
	for i in 200:
		hz.step(0.05)
		hz.notice(Vector3(6, 0, 0), s3, kn3, 0.05, 90.0, "storm")
	ok("in a fog of four metres a keen eye sees no further than the fog lets it", not kn3.has("trap-a") and s3 < 6.0, "sight %.1f m" % s3)
	hz.queue_free()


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
		_end()
		return true
	var kira: Node3D = ms[0]
	var kiri: Node3D = ms[1]
	var k0: Vector3 = kira.call("feet")
	var r := KRuin.new()
	yard.add_child(r)
	r.build({"id": "yard-ruin", "at": k0 + Vector3(0.0, 0.0, 9.0), "w": 12.0, "d": 9.0, "storeys": 2, "seed": 3, "weak": 0.3, "hp": 100.0}, combat.get("hazards"))
	combat.call("add_ruin", r)
	# the sisters on the first floor: Kira on sound floor, Kiri on a weak piece
	var sound := _sound(r, 1)
	var weak := _weak(r, 1)
	var raiders: Array = yard.call("raid", 1, 4.0, 0.6)
	var ks := _mid(r, sound)
	var kw := _mid(r, weak)
	for pair: Array in [[kira, ks], [kiri, kw]]:
		var m := pair[0] as Node3D
		m.position = pair[1]
		var fd: Dictionary = combat.call("fighter", m)
		if not fd.is_empty():
			fd["y"] = (pair[1] as Vector3).y
	var hi := {"kiri_low": INF, "raider_high": -INF, "t": 0.0, "kira_y": -INF}
	var rr: Node3D = raiders[0]
	run(6.0, func() -> void:
		hi["t"] = float(hi["t"]) + 0.05
		if float(hi["t"]) < 1.0:
			kiri.call("stop")                                # (she stands her ground a moment: on the weak piece)
		if absf(float(hi["t"]) - 0.5) < 0.026:
			hi["kira_y"] = (kira.call("feet") as Vector3).y
		hi["kiri_low"] = minf(float(hi["kiri_low"]), (kiri.call("feet") as Vector3).y)
		hi["raider_high"] = maxf(float(hi["raider_high"]), (rr.call("feet") as Vector3).y))
	var rags: Dictionary = combat.get("ragdolls")
	ok("Kira stands on the first floor, held up by it", absf(float(hi["kira_y"]) - ks.y) < 0.2, "%.2f m half a second in (the floor at %.2f)" % [float(hi["kira_y"]), ks.y])
	ok("Kiri, on a weak piece, goes through it to the ground", String(weak["state"]) != "intact" and float(hi["kiri_low"]) < 0.6, "lowest %.2f m, piece %s" % [float(hi["kiri_low"]), String(weak["state"])])
	run(14.0, func() -> void:
		hi["raider_high"] = maxf(float(hi["raider_high"]), (rr.call("feet") as Vector3).y))
	ok("the raider climbs a ramp after them", float(hi["raider_high"]) > 1.5, "highest %.2f m" % float(hi["raider_high"]))
	# an incendiary under it, and another: it comes down on whoever is in it
	var said: Array = []
	combat.connect("said", func(t: String): said.append(t))
	combat.call("incendiary", r.global_position + Vector3(2.0, 0.0, 0.0))
	run(0.5)
	combat.call("incendiary", r.global_position + Vector3(-2.0, 0.0, 0.0))
	run(5.0)
	ok("two blasts inside bring the ruin down, and the fight says so", r.down and said.has("The ruin comes down"), "hp %.0f, %s" % [r.hp, str(said.slice(0, 4))])
	ok("nobody stands on a floor that is gone", (kira.call("feet") as Vector3).y < 1.0 and (rr.call("feet") as Vector3).y < 1.0,
		"Kira %.2f m, the raider %.2f m" % [(kira.call("feet") as Vector3).y, (rr.call("feet") as Vector3).y])
	_end()
	return true


func _end() -> void:
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
