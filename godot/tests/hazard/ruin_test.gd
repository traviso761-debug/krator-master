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
	valley()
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
	for i in 40:
		var got := r.load_at(Vector3(wm.x, wm.y - 0.12, wm.z), 0.05)
		if not got.is_empty():
			fell = got
	# the cracks: drawn on every weak piece, and the more there are the sooner it goes and the plainer it is
	var drawn := true
	for p: Dictionary in r.pieces:
		if not bool(p["weak"]):
			continue
		var cn := (p["node"] as Node3D).get_node_or_null("Cracks") as MeshInstance3D
		drawn = drawn and int(p["cracks"]) >= 1 and cn != null and cn.mesh.get_faces().size() > 6
	ok("cracks are drawn on every weak slab; more cracks, a shorter hold and a plainer sight", drawn and KRuin.give_s(1) > KRuin.give_s(3) and KRuin.give_s(3) > KRuin.give_s(6)
		and absf(KRuin.give_s(3) - 0.5) < 0.05 and KRuin.subtle_of(1) > KRuin.subtle_of(6), "hold %.2f / %.2f / %.2f s" % [KRuin.give_s(1), KRuin.give_s(3), KRuin.give_s(6)])
	var gt := {}
	for pc2: Dictionary in r.pieces:
		if bool(pc2["weak"]):
			gt[pc2["id"]] = [int(pc2["cracks"]), float(pc2["give_s"])]
	ok("a weak piece gives way after its hold underfoot; a sound one holds", not fell.is_empty() and String(_sound(r, 1).get("state", "")) == "intact" and not hz.by_id.has(String(weak["id"])),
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


## the Valley's towers as the page made them (godot/data/valley/climbs.json, godot/tools/valley_climbs.js)
func valley() -> void:
	var g: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/valley/climbs.json"))
	if not (g is Dictionary):
		ok("the Valley's climbs are exported (node godot/tools/valley_climbs.js)", false)
		return
	var climbs: Array = g["climbs"]
	var all_ok := true
	var worst := ""
	for c_v: Variant in climbs:
		var c: Dictionary = c_v
		var hz := KHazardSet.new()
		root.add_child(hz)
		var r := KRuin.new()
		root.add_child(r)
		r.from_climb(c, hz)
		var C: Dictionary = c["climb"]
		var n_plates := 0
		for p_v: Variant in C["plates"]:
			n_plates += (p_v as Array).size()
		var weak := r.pieces.filter(func(p): return bool(p["weak"])).size()
		# every point of the page's route stands on a floor or a flight at its height
		var off := 0.0
		for q: Variant in C["route"]:
			var wp := r.transform * (Vector3(float(q[0]), float(q[2]), float(q[1])))
			off = maxf(off, absf(r.floor_at(wp.x, wp.z, wp.y + 0.05) - wp.y))
		# a walker on the route, step by step, the feet on what is under them (the page's walkRoute rules: up 0.7 at most, a
		# drop over 1.4 ends it), reaches the top
		var feet: Vector3 = Vector3.ZERO
		var reached := -INF
		var broke := ""
		var pts: Array = (C["route"] as Array).map(func(q): return r.transform * (Vector3(float(q[0]), float(q[2]), float(q[1]))))
		feet = pts[0]
		for i in range(1, pts.size()):
			var a: Vector3 = feet
			var b: Vector3 = pts[i]
			var n := maxi(1, int(ceil(Vector2(b.x - a.x, b.z - a.z).length() / 0.2)))
			for s in n:
				var q2 := a.lerp(b, float(s + 1) / n)
				var y := r.floor_at(q2.x, q2.z, feet.y)
				if y < feet.y - 1.4:
					broke = "drop at %s" % str(q2)
					break
				feet = Vector3(q2.x, y, q2.z)
			if broke != "":
				break
		reached = feet.y
		var top: float = (r.transform * Vector3(0.0, float(C["top"]), 0.0)).y
		var good := n_plates + (C["landings"] as Array).size() == r.pieces.size() and weak == int(C.get("weak", 0)) and off < 0.05 and broke == "" and absf(reached - top) < 0.1
		if not good:
			all_ok = false
			worst = "%s/%s: %d pieces of %d, %d weak of %d, route off %.2f m, %s, reached %.1f of %.1f" % [c["family"], c["state"], r.pieces.size(),
				n_plates + (C["landings"] as Array).size(), weak, int(C.get("weak", 0)), off, broke, reached, top]
		r.queue_free()
		hz.queue_free()
	ok("every Valley tower stands as the page built it: its pieces, its weak floors, its route walkable to the top (%d towers)" % climbs.size(), all_ok, worst)
	# a tower with weak floors: one gives way under a walker; and the way up from its door
	var cw: Dictionary = climbs.filter(func(c): return int(c["climb"].get("weak", 0)) > 0)[0]
	var hz2 := KHazardSet.new()
	root.add_child(hz2)
	var r2 := KRuin.new()
	root.add_child(r2)
	r2.from_climb(cw, hz2)
	var weak_pc: Dictionary = r2.pieces.filter(func(p): return bool(p["weak"]))[0]
	var wc := r2.transform * (weak_pc["c"] as Vector3)
	ok("its weak floors are hazard records a side can spot", hz2.by_id.has(String(weak_pc["id"])) and KHazardSet.subtlety(hz2.by_id[String(weak_pc["id"])], {"state": "steady"}) > 0.0)
	var gave := {}
	for i in 40:
		var got := r2.load_at(Vector3(wc.x, wc.y - 0.12, wc.z), 0.05)
		if not got.is_empty():
			gave = got
	ok("a weak floor in a Valley tower gives way underfoot", not gave.is_empty() and not hz2.by_id.has(String(weak_pc["id"])), String(weak_pc["id"]))
	var door := Vector3(float(cw["approach"]["a"][0]), float(cw["approach"]["a"][2]), float(cw["approach"]["a"][1]))
	var up := r2.way(door, (r2.transform * Vector3(0.0, float(cw["climb"]["top"]), 0.0)).y)
	ok("the way up from the street: the approach, the door, the stair, to the top floor", up.size() > 6 and absf((up[up.size() - 1] as Vector3).y - float(cw["climb"]["top"])) < 0.6,
		"%d points, last at %.1f m of %.1f" % [up.size(), (up[up.size() - 1] as Vector3).y if not up.is_empty() else -1.0, float(cw["climb"]["top"])])
	r2.queue_free()
	hz2.queue_free()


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
	# (who the raider goes for is the fight's call: Kiri, fallen to the ground, is nearer. What is checked is the way it would
	# take to Kira on her floor: up the ramp, never through the floor from below)
	var ai_r := (combat.call("fighter", rr) as Dictionary)["ai"] as KCombatAI
	var way_up: Array = ai_r.route.call(Vector3(r.global_position.x + 3.0, 0.0, r.global_position.z - 9.0), ks)
	var rises := way_up.size() >= 3 and (way_up[way_up.size() - 1] as Vector3).y > 3.0
	var on_ramp := way_up.any(func(q): return (q as Vector3).y > 0.5 and (q as Vector3).y < 3.3 or absf((q as Vector3).y - 3.4) < 0.05)
	ok("the raider's way to Kira goes up the ramp to her floor", rises and on_ramp, "%d points: %s" % [way_up.size(), str(way_up.map(func(q): return snappedf((q as Vector3).y, 0.1)))])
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
