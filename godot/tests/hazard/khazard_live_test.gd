extends SceneTree
## The hazards a walker lives among (krator/hazard/khazard_set.gd, khazard.gd's move and pool, states/env.gd's crusts),
## headless:   <godot> --headless --path godot --script res://tests/hazard/khazard_live_test.gd
## The page's moveAt and poolK at fixed points (golden.json's `moves`), a crust giving way under a heavy walker and not a
## light one, what a walker notices (a lava pool in sight, not in a dust storm; a hidden mine only by probing beside it),
## and paths round what it knows (never through a known lava pool or a found mine; straight when it knows nothing).
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func near(a: float, b: float, eps: float = 1e-6) -> bool:
	return absf(a - b) <= eps * maxf(1.0, absf(b))


func _initialize() -> void:
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/hazard/golden.json"))
	var recs := {}
	for r_v: Variant in g["records"]:
		recs[String(r_v["id"])] = r_v
	# ---- moving and pooling against the page
	var bad := PackedStringArray()
	var n := 0
	for m_v: Variant in g["moves"]:
		var M: Dictionary = m_v
		var rec: Dictionary = recs[String(M["id"])]
		var pa: Array = M["p"]
		var p := Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
		n += 1
		if not near(KHazard.pool_k(rec, p.y), float(M["pool"])):
			bad.append("pool %s %s %.4f vs %.4f" % [M["id"], str(pa), KHazard.pool_k(rec, p.y), float(M["pool"])])
		var got := KHazard.move_at(rec, p, float(M["t"]))
		var want: Variant = M["move"]
		if want == null:
			if not got.is_empty():
				bad.append("move %s %s t%.1f: %s vs none" % [M["id"], str(pa), float(M["t"]), str(got)])
			continue
		var w: Dictionary = want
		var wp := Vector3(float(w["pull"][0]), float(w["pull"][1]), float(w["pull"][2]))
		if got.is_empty() or not (near(float(got["speed"]), float(w["speed"])) and near(float(got["sink"]), float(w["sink"])) and near(float(got["slip"]), float(w["slip"]))
				and near(float(got["k"]), float(w["k"])) and (got["pull"] as Vector3).distance_to(wp) < 1e-6):
			bad.append("move %s %s t%.1f: %s vs %s" % [M["id"], str(pa), float(M["t"]), str(got), str(w)])
	ok("moveAt and poolK agree with the page", bad.is_empty() and n > 50, "%d samples%s" % [n, (": " + "; ".join(bad.slice(0, 3))) if not bad.is_empty() else ""])

	var hz := KHazardSet.new()
	root.add_child(hz)
	# ---- a throat's pull, and gas pooled in a sump
	hz.add(KHazard.record("throat", Vector3(0, 0, 0), {"kind": "grab", "dose": 0.0, "shape": {"type": "cyl", "r": 6.0, "h": 4.0}, "falloff": "linear", "move": {"speed": 0.4, "pull": 2.5}}))
	var dr := hz.drift(Vector3(4, 1, 0))
	ok("a throat pulls a walker toward it and slows it", (dr["pull"] as Vector3).x < -0.3 and float(dr["speed"]) < 0.9, str(dr))
	hz.add(KHazard.record("sump", Vector3(20, 0, 0), {"kind": "gas", "shape": {"type": "cyl", "r": 4.0, "h": 4.0, "pool": 1.5}}))
	var low := KHazard.dose(hz.by_id["sump"], Vector3(20, 0.2, 0), hz.t)
	var high := KHazard.dose(hz.by_id["sump"], Vector3(20, 1.8, 0), hz.t)
	ok("a sump's gas is deadly on the floor and gone a head higher", low > 0.2 and high == 0.0, "%.3f low, %.3f at 1.8 m" % [low, high])

	# ---- a crust: a light walker crosses, a heavy one breaks through to what is under it
	var crust := hz.add(KHazard.record("crust-1", Vector3(40, 0, 0), {"kind": "fall", "stateFn": "KHAZ.crust", "crust": {"mass": 60.0, "heal": null},
		"trigger": {"by": "weight", "mass": 60.0}, "shape": {"type": "cyl", "r": 4.0, "h": 2.0, "y0": -0.5, "y1": 1.5}}))
	var under := hz.add(KHazard.record("under-1", Vector3(40, 0, 0), {"kind": "heat", "stateFn": "KHAZ.under", "under": {"crust": "crust-1"},
		"shape": {"type": "cyl", "r": 4.0, "h": 3.0, "y0": -2.0, "y1": 1.0}, "danger": 0.9, "dose": 3.0}))
	var broke: Array = []
	hz.crust_broke.connect(func(r: Dictionary, _a: Vector3): broke.append(r["id"]))
	hz.step(0.1)
	var harm0 := KHazard.dose(under, Vector3(40, 0, 0), hz.t)
	hz.step_on(Vector3(40, 0, 0), 45.0)
	hz.step(0.1)
	ok("a light walker crosses the crust, and the heat under it does not reach it", broke.is_empty() and harm0 == 0.0 and KHazard.dose(under, Vector3(40, 0, 0), hz.t) == 0.0,
		"%s; %s" % [str(KHazard.state(crust, hz.t)), str(KHazard.state(under, hz.t))])
	hz.step_on(Vector3(40, 0, 0), 95.0)
	hz.step(0.1)
	ok("a heavy one breaks through, and what is under it burns", broke == ["crust-1"] and KHazard.dose(under, Vector3(40, 0, 0), hz.t) > 0.0,
		"%s; under %s" % [str(KHazard.state(crust, hz.t)), str(KHazard.state(under, hz.t))])
	var saved := KHazardEnv.broken_state()
	ok("the break is kept for a save game", (saved.get("broken", {}) as Dictionary).has("crust-1"), str(saved))

	# ---- what a walker notices
	hz.add(KHazard.record("lava-a", Vector3(0, 0, 60), {"kind": "lava", "shape": {"type": "cyl", "r": 3.0, "h": 1.0}}))
	var known := {}
	var got1 := hz.notice(Vector3(0, 0, 80), INF, known, 0.1)
	ok("a lava pool in plain sight is noticed", known.has("lava-a"), str(got1))
	var known_dust := {}
	hz.notice(Vector3(0, 0, 80), 8.0, known_dust, 0.1)
	ok("in a dust storm that hides it, it is not", not known_dust.has("lava-a"))
	var mine := hz.lay_mine("frag", Vector3(0, 0, 100), {"arm": 0.0})
	var known_m := {}
	hz.notice(Vector3(0, 0, 92), INF, known_m, 0.1)
	ok("a hidden mine is not seen from a few metres", not known_m.has(String(mine["id"])))
	var found_at := -1.0
	for i in 400:
		hz.step(0.05)
		hz.notice(Vector3(0.9, 0, 100), INF, known_m, 0.05, 0.35)
		if known_m.has(String(mine["id"])):
			found_at = float(i) * 0.05
			break
	ok("standing beside it, probing, it is found in time, and stays found", found_at >= 0.0 and KHazard.found.has(String(mine["id"])) and not bool(KHazard.state(mine, hz.t).get("hidden", true)),
		"after %.2f s" % found_at)
	var known_own := {}
	hz.lay_mine("frag", Vector3(30, 0, 100), {"arm": 0.0, "id": "own-mine"})
	(KHazard.of(hz.by_id["own-mine"])["mine"] as Dictionary)["owner"] = "party"
	hz.notice(Vector3(30, 0, 60), INF, known_own, 0.1, 0.35, "party")
	ok("its own side's mine it knows from anywhere", known_own.has("own-mine"))

	# ---- paths round what it knows
	var straight := hz.path(Vector3(-10, 0, 60), Vector3(10, 0, 60), {})
	ok("knowing nothing, it walks straight (into the lava)", straight.size() == 1)
	var round_p := hz.path(Vector3(-10, 0, 60), Vector3(10, 0, 60), {"lava-a": true})
	var into := false
	var a := Vector3(-10, 0, 60)
	var length := 0.0
	for p_v: Variant in round_p:
		var b := p_v as Vector3
		for k in 21:
			var q := a.lerp(b, float(k) / 20.0)
			if KHazard.inside(hz.by_id["lava-a"], q, false) >= 0.0:
				into = true
		length += a.distance_to(b)
		a = b
	ok("knowing the lava, it walks round it, not through it, and not far round", round_p.size() >= 2 and not into and length < 30.0 and (round_p[round_p.size() - 1] as Vector3).distance_to(Vector3(10, 0, 60)) < 0.01,
		"%d legs, %.1f m" % [round_p.size(), length])
	var mp := hz.path(Vector3(0, 0, 90), Vector3(0, 0, 110), {String(mine["id"]): true})
	var through_mine := false
	a = Vector3(0, 0, 90)
	for p_v: Variant in mp:
		for k in 21:
			if KHazard.inside(mine, a.lerp(p_v as Vector3, float(k) / 20.0), false) >= 0.0:
				through_mine = true
		a = p_v
	ok("a found mine is stepped round", not through_mine and mp.size() >= 2, str(mp))
	print("%d passed, %d failed" % [passes, fails])
	KHazard.shutdown()
	quit(1 if fails > 0 else 0)
