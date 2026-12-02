extends SceneTree
## A side's navigation mesh (krator/hazard/knav.gd), headless:
##   <godot> --headless --path godot --script res://tests/hazard/nav_test.gd
## Open ground, a lava pool known and not, taboos for one people and not another, hard going, a small ruin's ramp to its
## floor and a known weak piece on it, and one of the Valley's towers: a path to its third storey.
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func flat(_x: float, _z: float) -> float:
	return 0.0


func length(p: Array, from: Vector3) -> float:
	var L := 0.0
	var a := from
	for q: Variant in p:
		L += a.distance_to(q as Vector3)
		a = q
	return L


## true when a straight walk along the path ever enters the record's shape (on the plan)
func enters(p: Array, from: Vector3, rec: Dictionary, use_y: bool = false, rim: float = 1.01) -> bool:
	var a := from
	for q_v: Variant in p:
		var b := q_v as Vector3
		for k in 41:
			var f := KHazard.inside(rec, a.lerp(b, float(k) / 40.0) + Vector3(0.0, 0.3, 0.0), use_y)
			if f >= 0.0 and f < rim:
				return true
		a = b
	return false


func enters_taboo(p: Array, from: Vector3, hz: KHazardSet, who: String) -> bool:
	var a := from
	for q_v: Variant in p:
		var b := q_v as Vector3
		for k in 41:
			var q := a.lerp(b, float(k) / 40.0)
			if not hz.forbids(q.x, q.z, who).is_empty():
				return true
		a = b
	return false


func _initialize() -> void:
	var hz := KHazardSet.new()
	root.add_child(hz)
	var gnd := Callable(self, "flat")
	var R := Rect2(-30, -30, 60, 60)
	var nav := KNav.new()
	nav.bake(hz, [], gnd, R, {}, "")
	var p0 := nav.path(Vector3(-20, 0, 0), Vector3(20, 0, 0))
	ok("on open ground the way is straight", p0.size() <= 2 and absf(length(p0, Vector3(-20, 0, 0)) - 40.0) < 0.5, "%d points, %.1f m, baked in %.0f ms, %d polygons" % [p0.size(), length(p0, Vector3(-20, 0, 0)), nav.bake_ms, nav.polys.size()])
	# a lava pool across the way
	var lava := hz.add(KHazard.record("nav-lava", Vector3(0, 0, 0), {"kind": "lava", "shape": {"type": "cyl", "r": 5.0, "h": 1.0}}))
	nav.bake(hz, [], gnd, R, {}, "")
	var blind := nav.path(Vector3(-20, 0, 0), Vector3(20, 0, 0))
	nav.bake(hz, [], gnd, R, {"nav-lava": true}, "")
	var seen := nav.path(Vector3(-20, 0, 0), Vector3(20, 0, 0))
	ok("not knowing it, the way runs through the lava; knowing it, round, and not far round", enters(blind, Vector3(-20, 0, 0), lava) and not enters(seen, Vector3(-20, 0, 0), lava)
		and length(seen, Vector3(-20, 0, 0)) < 48.0, "%.1f m round" % length(seen, Vector3(-20, 0, 0)))
	hz.remove("nav-lava")
	# a sacred grove barring the raiders, not the monks
	hz.add_taboo("grove", Vector3(0, 0, 0), {"type": "poly", "pts": [[-6, -12], [6, -12], [6, 12], [-6, 12]], "h": 2.0}, ["raider"], "the grove")
	nav.bake(hz, [], gnd, R, {}, "raider")
	var pr := nav.path(Vector3(-20, 0, 0), Vector3(20, 0, 0))
	nav.bake(hz, [], gnd, R, {}, "monk")
	var pm := nav.path(Vector3(-20, 0, 0), Vector3(20, 0, 0))
	ok("a raider goes round the grove barred to its people; a monk walks through it", not enters_taboo(pr, Vector3(-20, 0, 0), hz, "raider") and pr.size() >= 2
		and enters_taboo(pm, Vector3(-20, 0, 0), hz, "raider"), "raider %.1f m, monk %.1f m" % [length(pr, Vector3(-20, 0, 0)), length(pm, Vector3(-20, 0, 0))])
	hz.taboos.clear()
	# hard going: a mire the side knows costs more than going round it
	var mire := hz.add(KHazard.record("nav-mire", Vector3(0, 0, 0), {"kind": "sink", "shape": {"type": "cyl", "r": 4.0, "h": 1.0}}))
	nav.bake(hz, [], gnd, R, {"nav-mire": true}, "")
	var pmire := nav.path(Vector3(-20, 0, 0), Vector3(20, 0, 0))
	# (round its rim: the outline's straight edges lie a hair inside the circle)
	ok("a known mire is hard going: the way bends round it", not enters(pmire, Vector3(-20, 0, 0), mire, false, 0.97) and length(pmire, Vector3(-20, 0, 0)) > 40.3, "%.1f m" % length(pmire, Vector3(-20, 0, 0)))
	hz.remove("nav-mire")
	# a small ruin: the ramp to its floor; a known weak piece on the floor is stepped round
	var r := KRuin.new()
	root.add_child(r)
	r.build({"id": "nav-ruin", "at": Vector3(0, 0, 0), "w": 12.0, "d": 9.0, "storeys": 1, "seed": 5, "weak": 0.0, "hp": 100.0}, hz)
	nav.bake(hz, [r], gnd, R, {}, "")
	var on1 := Vector3(4.0, 3.4, 2.0)
	var up := nav.path(Vector3(-15, 0, -15), on1)
	var mid := up.filter(func(q): return (q as Vector3).y > 0.5 and (q as Vector3).y < 3.0)
	ok("up the ruin's ramp to its floor", not up.is_empty() and absf((up[up.size() - 1] as Vector3).y - 3.4) < 0.05 and (mid.size() >= 1 or up.size() >= 3),
		"%d points: %s" % [up.size(), str(up.map(func(q): return snappedf((q as Vector3).y, 0.1)))])
	var under := nav.path(Vector3(-15, 0, 0), Vector3(15, 0, 0))
	ok("on the ground the way under the floor goes round the walls and columns, at ground height", not under.is_empty() and under.all(func(q): return (q as Vector3).y < 0.5), "%d points" % under.size())
	r.queue_free()
	var r2 := KRuin.new()
	root.add_child(r2)
	r2.build({"id": "nav-ruin2", "at": Vector3(0, 0, 0), "w": 12.0, "d": 9.0, "storeys": 1, "seed": 5, "weak": 1.0, "hp": 100.0, "nx": 3, "nz": 1}, hz)
	var weak: Array = r2.pieces.filter(func(p): return bool(p["weak"]))
	var known := {}
	for p_v: Variant in weak:
		known[String(p_v["id"])] = true
	ok("the test ruin has a weak middle piece between two sound ones", weak.size() >= 1 and weak.size() < 3, str(weak.size()))
	nav.bake(hz, [r2], gnd, R, known, "")
	var across := nav.path(Vector3(-5.0, 3.4, 0.0), Vector3(5.0, 3.4, 0.0))
	var stepped := false
	for p_v: Variant in weak:
		var rec: Dictionary = hz.by_id[String(p_v["id"])]
		if enters(across, Vector3(-5.0, 3.4, 0.0), rec, true):
			stepped = true
	ok("across the floor, a known weak piece is not stepped on (round it, or down and up again, or no way)", not stepped, "%d points" % across.size())
	r2.queue_free()
	# a Valley tower: from the street to its third storey
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/valley/climbs.json"))
	var rec_t: Dictionary = (g["climbs"] as Array).filter(func(c): return String(c["family"]) == "reed" and String(c["state"]) == "stump")[0]
	var t := KRuin.new()
	root.add_child(t)
	t.from_climb(rec_t, hz, {"offset": Vector3(-float(rec_t["tower"]["x"]), 0.0, -float(rec_t["tower"]["z"]))})
	var ap: Array = rec_t["approach"]["a"]
	var start := Vector3(float(ap[0]) - float(rec_t["tower"]["x"]), 0.0, float(ap[1]) - float(rec_t["tower"]["z"])) + Vector3(4.0, 0.0, 0.0)
	var f3 := float(rec_t["climb"]["floors"][3]["y"])
	var target := Vector3.ZERO
	for pc: Dictionary in t.pieces:
		if int(pc["storey"]) == 3 and not bool(pc.get("landing", false)):
			target = t.transform * (pc["c"] as Vector3)
			break
	nav.bake(hz, [t], gnd, Rect2(-50, -40, 100, 80), {}, "")
	var climb := nav.path(start, target)
	var highest: float = climb.reduce(func(m, q): return maxf(m, (q as Vector3).y), -INF) if not climb.is_empty() else -INF
	ok("from the street up a Valley tower's stair to its third storey", not climb.is_empty() and absf(highest - f3) < 0.3 and absf((climb[climb.size() - 1] as Vector3).y - f3) < 0.3,
		"%d points, reaching %.1f m (storey 3 at %.1f), baked in %.0f ms" % [climb.size(), highest, f3, nav.bake_ms])
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
