extends SceneTree
## Fighters never pass through a town's solids (krator/combat/ktown_solids.gd; the owner, 2026-12-17), headless:
##   <godot> --headless --path godot --script res://tests/town_solids_fight_test.gd
## KTownSolids' geometry on its own; then Esper's solids from its records (esper/es_town.gd fight_solids); then the Party
## Yard's sisters and a raider stood among Esper's lots on Esper's ground: a sister seeking her stand spot by a raider
## behind a house, and a routed raider fleeing into a house. Each is run twice: with the town's solids given to the fight
## (no frame may end with anyone inside a footprint) and without them, the fix switched off (the negative: someone ends
## frames inside, so the check is shown to catch it). PASS or FAIL per check; any FAIL exits 1.

const EsTown := preload("res://esper/es_town.gd")
const EsGround := preload("res://esper/es_ground.gd")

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


func _geometry() -> void:
	var S := KTownSolids.new()
	S.add_box("b", "house", Vector2(10.0, 0.0), 6.0, 4.0, 0.0, -1.0, 6.0)
	ok("a point in a box is inside it, one beside it is not", not S.inside(Vector3(10.0, 0.0, 1.0)).is_empty() and S.inside(Vector3(13.4, 0.0, 0.0)).is_empty())
	var q := S.push_out(Vector3(12.5, 0.0, 0.3), 0.3)
	ok("push_out goes out by the nearest face", S.inside(q, 0.29).is_empty() and absf(q.x - 13.3) < 0.05, str(q))
	ok("a leg through the box hits it at its face", absf(S.segment_hit(Vector3(0.0, 0.0, 0.0), Vector3(20.0, 0.0, 0.0)) - 0.35) < 0.01)
	ok("a leg past it is clear", S.segment_hit(Vector3(0.0, 0.0, 3.0), Vector3(20.0, 0.0, 3.0)) < 0.0)
	var way := S.route(Vector3(0.0, 0.0, 0.0), Vector3(20.0, 0.0, 0.0))
	var crosses := false
	var a := Vector3.ZERO
	for p_v: Variant in way:
		if S.segment_hit(a, p_v as Vector3, 0.0) >= 0.0:
			crosses = true
		a = p_v
	ok("a way round it goes by its corners and ends at the goal", way.size() >= 3 and not crosses and (way.back() as Vector3).distance_to(Vector3(20.0, 0.0, 0.0)) < 0.01, str(way))
	var held := S.step_out(Vector3(6.6, 0.0, 0.5), Vector3(7.2, 0.0, 0.5))
	ok("a step into a wall is held at it", S.inside(held, 0.29).is_empty() and held.x <= 6.71, str(held))
	ok("a goal inside is put outside before the way is made", S.inside(S.route(Vector3.ZERO, Vector3(10.0, 0.0, 0.0)).back(), 0.4).is_empty())
	# the other record kinds: a modular house's footprint, the furniture's records (a rug walked over)
	var M := KTownSolids.new()
	M.add_modhouses({"ph-1": {"id": "ph-1", "at": {"x": 0.0, "z": 0.0, "ry": 0.5, "y": 0.0}, "lot": {"w": 6.0, "d": 4.0}}})
	M.add_furniture([{"key": "bench", "x": 10.0, "y": 0.0, "z": 0.0, "ry": 0.0}, {"key": "rug", "x": 20.0, "y": 0.0, "z": 0.0, "ry": 0.0}],
		{"bench": Vector2(1.6, 0.5), "rug": Vector2(2.0, 3.0)}, ["rug"])
	ok("a modular house and a bench are solids, a rug is not", M.solids.size() == 2 and not M.inside(Vector3(10.0, 0.0, 0.1)).is_empty() and M.inside(Vector3(20.0, 0.0, 0.0)).is_empty())
	M.remove("house:ph-1")
	ok("a solid taken away stands in no one's way", M.inside(Vector3.ZERO).is_empty())


## a house of Esper's whose front and back are open ground: {S, c: centre, n: its depth axis, half}
func _pick_house(S: KTownSolids) -> Dictionary:
	var best := {}
	for S_v: Variant in S.solids:
		var H: Dictionary = S_v
		if H.is_empty() or str(H["kind"]) != "house":
			continue
		var pts: PackedVector2Array = H["pts"]
		var e0 := pts[1] - pts[0]
		var e1 := pts[2] - pts[1]
		if e0.length() < 6.0 or e1.length() < 6.0 or e0.length() > 16.0 or e1.length() > 16.0:
			continue
		var c := (pts[0] + pts[2]) * 0.5
		var n := e1.normalized()
		var half := e1.length() * 0.5
		var clear := true
		for k: float in [-1.0, 1.0]:
			for s: float in [3.0, 5.0, 7.0, 9.0, 11.0]:
				for t: float in [-3.0, 0.0, 3.0]:
					var p := c + n * k * (half + s) + e0.normalized() * t
					if not S.inside(Vector3(p.x, NAN, p.y), 0.6).is_empty():
						clear = false
		if clear:
			best = {"c": c, "n": n, "half": half, "u": e0.normalized()}
			break
	return best


func _place(m: Node3D, p: Vector2, g: Callable) -> void:
	m.call("stop")
	m.position = Vector3(p.x, float(g.call(p.x, p.y)), p.y)


## frames (of 0.05 s, `secs` of them) any standing fighter ends inside a footprint of S (no pad)
func _run(S: KTownSolids, secs: float, watch: Array) -> Dictionary:
	var t := 0.0
	var into := 0
	var deepest := 0.0
	var start: Array = []
	for m_v0: Variant in watch:
		start.append((m_v0 as Node3D).position)
	var closest := INF
	while t < secs:
		party.call("step", 0.05, Vector3.ZERO)
		combat.call("step", 0.05)
		for m_v: Variant in watch:
			var m := m_v as Node3D
			var p := m.position
			for k: int in S.near(p.x, p.z, 0.1):
				if S.solids[k].is_empty():
					continue
				var d := S.depth(k, p.x, p.z)
				if d < 0.0:
					into += 1
					deepest = minf(deepest, d)
		var a0: Vector3 = (watch[0] as Node3D).position
		var b0: Vector3 = (watch.back() as Node3D).position
		closest = minf(closest, Vector2(a0.x - b0.x, a0.z - b0.z).length())
		t += 0.05
	var moved: Array = []
	for i in watch.size():
		moved.append(snappedf(((watch[i] as Node3D).position as Vector3).distance_to(start[i]), 0.1))
	return {"into": into, "deepest": deepest, "closest": closest, "moved": moved}


func _process(_dt: float) -> bool:
	f += 1
	if f < 4:
		return false
	_geometry()
	# Esper's solids from its records
	var ground: RefCounted = EsGround.new()
	ground.set("data_dir", "res://data/esper/")
	var town: RefCounted = EsTown.new()
	town.set("ground", ground)
	if not bool(ground.call("load_data")) or not bool(town.call("load_data")):
		print("SKIP  no Esper data in this checkout")
		return _end()
	var S: KTownSolids = town.call("fight_solids")
	var kinds := {}
	for s_v: Variant in S.solids:
		kinds[str((s_v as Dictionary)["kind"])] = int(kinds.get(str((s_v as Dictionary)["kind"]), 0)) + 1
	ok("Esper's solids come from its lots and its wall", int(kinds.get("house", 0)) >= 100 and int(kinds.get("wall", 0)) >= 10, str(kinds))
	var laid: Dictionary = town.get("laid")
	var gates: Array = laid.get("gates", [])
	var gate_open := not gates.is_empty()
	for g_v: Variant in gates:
		var g: Dictionary = g_v
		if not S.inside(Vector3(float(g["x"]), NAN, float(g["z"]))).is_empty():
			gate_open = false
	ok("each gate's passage is open", gate_open, "%d gates" % gates.size())
	# the yard's fighters, stood among Esper's lots
	party = yard.get("party")
	combat = yard.get("combat")
	var ms: Array = party.get("members")
	if ms.size() < 2:
		print("SKIP  no character pieces in this checkout")
		return _end()
	var H := _pick_house(S)
	ok("a house with open ground before and behind it", not H.is_empty())
	if H.is_empty():
		return _end()
	var gy := func(x: float, z: float) -> float: return float(ground.call("height_at", x, z))
	party.set("ground_y", gy)
	for m_v: Variant in ms:
		(m_v as Node3D).set("ground_y", gy)
	(combat.get("ruins") as Array).clear()        # (the yard's own houses are 1 km off: this fight is in Esper)
	var c: Vector2 = H["c"]
	var n: Vector2 = H["n"]
	var u: Vector2 = H["u"]
	var half: float = H["half"]
	var front := c - n * (half + 4.0)
	var back := c + n * (half + 4.0)
	var kira: Node3D = ms[0]
	var pre0: Dictionary = ((ms.back() as Node3D).get("preset") as Dictionary)
	# a fresh raider for each run (dressed as a sister: a checkout may lack the raiders' garments), downed where he stands
	# when his run is over, so the next run starts clean
	var new_foe := func(at: Vector2, k: int) -> Node3D:
		var pre: Dictionary = pre0.duplicate(true)
		pre["id"] = "raider_solids_%d" % k
		var foe: Node3D = combat.call("add_foe", pre, Vector3(at.x, float(gy.call(at.x, at.y)), at.y), PI, 0.6, "solids%d" % k)
		if foe != null:
			foe.set("ground_y", gy)
		return foe
	var done_with := func(foe: Node3D) -> void:
		var fd: Dictionary = combat.call("fighter", foe)
		if not fd.is_empty() and not (fd["ai"] as KCombatAI).out:
			combat.call("_down", fd, {}, "")
	var results := {}
	var k := 0
	for on: bool in [true, false]:
		combat.call("use_solids", S if on else null)
		combat.set("navs", {})
		combat.call("order_free", ms)
		# the sisters before the house, a raider behind it, sent at Kira: he seeks his stand spot by her, the house between
		for i in ms.size():
			_place(ms[i] as Node3D, front + u * (float(i) * 1.6 - 1.6), gy)
		k += 1
		var r: Node3D = new_foe.call(back, k)
		ok("a foe to fight (%s)" % ("on" if on else "off"), r != null)
		if r == null:
			return _end()
		((combat.call("fighter", r) as Dictionary)["stats"] as KCombatStats).fearless = true
		combat.call("order_attack", [r], kira)
		var seek := _run(S, 8.0, ms + [r])
		done_with.call(r)
		# another routed with his back to the house, the sisters before him: he flees, the house behind him
		var wall_at := c + n * (half + 1.2)
		combat.call("order_free", ms)
		for i in ms.size():
			_place(ms[i] as Node3D, wall_at + n * 3.0 + u * (1.8 * float(i) - 1.8), gy)
		k += 1
		var r2: Node3D = new_foe.call(wall_at, k)
		if r2 == null:
			return _end()
		((combat.call("fighter", r2) as Dictionary)["stats"] as KCombatStats).routed = true
		var r0 := r2.position
		var flee := _run(S, 5.0, ms + [r2])
		results[on] = {"seek": seek, "flee": flee, "moved": r2.position.distance_to(r0)}
		done_with.call(r2)
	var with: Dictionary = results[true]
	var without: Dictionary = results[false]
	ok("with the town's solids: seeking a stand spot by a foe behind a house, no frame ends inside a footprint, and he reaches her round it", int(with["seek"]["into"]) == 0 and float(with["seek"]["closest"]) < 3.5,
		"%d fighter-frames inside, deepest %.2f m; closest %.1f m, moved %s" % [int(with["seek"]["into"]), float(with["seek"]["deepest"]), float(with["seek"]["closest"]), str(with["seek"]["moved"])])
	ok("with the town's solids: fleeing toward a house, no frame ends inside a footprint, and he does get away", int(with["flee"]["into"]) == 0 and float(with["moved"]) > 1.5,
		"%d inside, moved %.1f m" % [int(with["flee"]["into"]), float(with["moved"])])
	ok("NEGATIVE: without them (the fix off) the seeker and the fleeing one walk into the house", int(without["seek"]["into"]) > 0 and int(without["flee"]["into"]) > 0,
		"seek %d, flee %d fighter-frames inside, deepest %.2f m" % [int(without["seek"]["into"]), int(without["flee"]["into"]),
			minf(float(without["seek"]["deepest"]), float(without["flee"]["deepest"]))])
	print("      without: seek closest %.1f m, moved %s" % [float(without["seek"]["closest"]), str(without["seek"]["moved"])])
	return _end()


func _end() -> bool:
	print("town_solids_fight_test: %d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
	return true
