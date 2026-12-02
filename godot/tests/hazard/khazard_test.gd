extends SceneTree
## KHazard against the page (krator/hazard/khazard.gd; core/hazard/GODOT.md: "a port checks itself against the page"),
## headless:   <godot> --headless --path godot --script res://tests/hazard/khazard_test.gd
## golden.json is make_golden.js's run of the page's KHAZ (node godot/tests/hazard/make_golden.js): ten exported records,
## their states on the one clock, inside / beyond / doses at fixed points, the time field, the hashed phases. Then the
## live set: a mine stepped on, what it leaves, a trap's reset, a soak, a time field on a walker's clock. PASS or FAIL.
var fails := 0
var passes := 0


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func near(a: float, b: float, eps: float = 1e-6) -> bool:
	if is_inf(a) or is_inf(b):
		return is_inf(a) and is_inf(b)
	return absf(a - b) <= eps * maxf(1.0, absf(b))


func _initialize() -> void:
	var f := FileAccess.open("res://tests/hazard/golden.json", FileAccess.READ)
	var g: Dictionary = JSON.parse_string(f.get_as_text())
	var recs := {}
	for r_v: Variant in g["records"]:
		recs[String(r_v["id"])] = r_v
	# ---- the clock's phase hash
	var bad_ph := PackedStringArray()
	for p_v: Variant in g["phases"]:
		if not near(KHazard.phase(String(p_v["id"])), float(p_v["ph"]), 1e-12):
			bad_ph.append("%s %.6f vs %.6f" % [p_v["id"], KHazard.phase(String(p_v["id"])), float(p_v["ph"])])
	ok("KTRAPS.phase hashes as the page does", bad_ph.is_empty(), "; ".join(bad_ph))
	# ---- states, shapes, doses
	var n := {"state": 0, "inside": 0, "beyond": 0, "doses": 0, "time": 0}
	var bad := {"state": PackedStringArray(), "inside": PackedStringArray(), "beyond": PackedStringArray(), "doses": PackedStringArray(), "time": PackedStringArray()}
	var ts := [0.0, 3.5, 11.0, 20.0]
	for s_v: Variant in g["samples"]:
		var s: Dictionary = s_v
		var rec: Dictionary = recs[String(s["id"])]
		if s.has("t"):
			n["state"] += 1
			var st := KHazard.state(rec, float(s["t"]))
			if String(st["state"]) != String(s["state"]) or not near(float(st["k"]), float(s["k"])):
				bad["state"].append("%s t%.1f %s %.3f vs %s %.3f" % [s["id"], float(s["t"]), st["state"], float(st["k"]), s["state"], float(s["k"])])
			continue
		var pa: Array = s["p"]
		var p := Vector3(float(pa[0]), float(pa[1]), float(pa[2]))
		n["inside"] += 1
		if not near(KHazard.inside(rec, p), float(s["inside"])):
			bad["inside"].append("%s %s %.4f vs %.4f" % [s["id"], str(pa), KHazard.inside(rec, p), float(s["inside"])])
		n["beyond"] += 1
		var by: Variant = s["beyond"]
		var by_f := INF if by == null else float(by)
		if not near(KHazard.beyond(rec, p), by_f):
			bad["beyond"].append("%s %s %.4f vs %.4f" % [s["id"], str(pa), KHazard.beyond(rec, p), by_f])
		for i in 4:
			n["doses"] += 1
			var want: Dictionary = s["doses"][i]
			var got := KHazard.doses(rec, p, ts[i], 12.0)
			var same := want.size() == got.size()
			for e: Variant in want:
				same = same and got.has(e) and near(float(got[e]), float(want[e]))
			if not same:
				bad["doses"].append("%s %s t%.1f %s vs %s" % [s["id"], str(pa), ts[i], str(got), str(want)])
		if s.get("time") != null:
			n["time"] += 1
			if not near(KHazard.time_of(rec, p, 0.0), float(s["time"])):
				bad["time"].append("%s %s %.6f vs %.6f" % [s["id"], str(pa), KHazard.time_of(rec, p, 0.0), float(s["time"])])
	for key: String in ["state", "inside", "beyond", "doses", "time"]:
		var b: PackedStringArray = bad[key]
		ok("%s agrees with the page at every sample" % key, b.is_empty() and int(n[key]) > 0,
			"%d samples, %d off%s" % [int(n[key]), b.size(), (": " + "; ".join(b.slice(0, 3))) if not b.is_empty() else ""])

	# ---- the ambient air: the rows' ramps, the guard, sight and seen
	var bad_a := PackedStringArray()
	for a_v: Variant in g["ambient"]:
		var A: Dictionary = a_v
		var vals: Dictionary = A["vals"]
		for pair: Array in [[A["hits"], {}], [A["guarded"], {"dust": 0.7, "cold": 0.5, "hot": 1.0}]]:
			var want: Array = pair[0]
			var got := KHazard.ambient(vals, pair[1])
			var same := want.size() == got.size()
			for i in mini(want.size(), got.size()):
				same = same and String(want[i]["kind"]) == String(got[i]["kind"]) and near(float(want[i]["k"]), float(got[i]["k"])) and near(float(want[i]["dose"]), float(got[i]["dose"]))
			if not same:
				bad_a.append("%s: %s vs %s" % [str(vals), str(got.map(func(h): return [h["kind"], snappedf(h["dose"], 1e-4)])), str(want.map(func(h): return [h["kind"], snappedf(h["dose"], 1e-4)]))])
		var sg := KHazard.sight(vals)
		var ws: Dictionary = A["sight"]
		var wr := INF if ws["range"] == null else float(ws["range"])
		if not near(float(sg["range"]), wr) or str(sg["by"]) != str(ws["by"]):
			bad_a.append("sight %s: %s vs %s" % [str(vals), str(sg), str(ws)])
	ok("ambient rows, guards and sight agree with the page", bad_a.is_empty(), "%d sets%s" % [(g["ambient"] as Array).size(), (": " + "; ".join(bad_a.slice(0, 3))) if not bad_a.is_empty() else ""])
	var bad_s := PackedStringArray()
	for q_v: Variant in g["seen"]:
		var rr := INF if q_v["range"] == null else float(q_v["range"])
		if not near(KHazard.seen(float(q_v["d"]), rr), float(q_v["k"])):
			bad_s.append("%s: %.5f vs %.5f" % [str(q_v), KHazard.seen(float(q_v["d"]), rr), float(q_v["k"])])
	ok("seen (the contrast left at a distance) agrees with the page", bad_s.is_empty(), "; ".join(bad_s))

	# ---- taboo areas: forbids, tabooOk, the audit, against the page
	var tz := KHazardSet.new()
	var TB: Dictionary = g["taboo"]
	for a_v: Variant in TB["areas"]:
		tz.taboos.append(a_v)
	var whos: Array = g["whos"]
	var bad_t := PackedStringArray()
	for s_v: Variant in TB["forbids"]:
		var got: Array = tz.forbids(float(s_v["p"][0]), float(s_v["p"][1]), whos[int(s_v["w"])])
		if str(got) != str(s_v["ids"]):
			bad_t.append("%s who %s: %s vs %s" % [str(s_v["p"]), str(whos[int(s_v["w"])]), str(got), str(s_v["ids"])])
	for s_v: Variant in TB["ok"]:
		var o: Variant = (g["shapes"] as Array)[int(s_v["o"])]
		var got2: bool = tz.taboo_ok(whos[int(s_v["w"])]).call(o)
		if got2 != bool(s_v["ok"]):
			bad_t.append("ok %s who %s: %s vs %s" % [str(o), str(whos[int(s_v["w"])]), str(got2), str(s_v["ok"])])
	var aud := tz.taboo_audit(TB["people"])
	var want_aud: Array = (TB["audit"] as Array).map(func(a): return [a["taboo"], a["who"]])
	var got_aud: Array = aud.map(func(a): return [a["taboo"], a["who"]])
	if str(got_aud) != str(want_aud):
		bad_t.append("audit %s vs %s" % [str(got_aud), str(want_aud)])
	ok("taboo areas agree with the page: forbids, tabooOk on points, discs and footprints, the audit", bad_t.is_empty(),
		"%d forbids, %d ok%s" % [(TB["forbids"] as Array).size(), (TB["ok"] as Array).size(), (": " + "; ".join(bad_t.slice(0, 3))) if not bad_t.is_empty() else ""])
	tz.free()

	# ---- the live set
	KHazard.reset()
	var hz := KHazardSet.new()
	root.add_child(hz)
	var booms: Array = []
	hz.detonated.connect(func(r: Dictionary, at: Vector3, load: String, left: Dictionary): booms.append([load, left]))
	var m := hz.lay_mine("incendiary", Vector3(5, 0, 5), {"arm": 2.0})
	ok("a mine laid is arming, hidden", String(KHazard.state(m, hz.t)["state"]) == "arming" and bool(KHazard.state(m, hz.t)["hidden"]))
	ok("stepped on while arming, it does not go off", hz.step_on(Vector3(5, 0, 5)).is_empty())
	hz.step(2.5)
	ok("stepped beside it, nothing", hz.step_on(Vector3(7, 0, 5)).is_empty())
	ok("stepped on armed, it goes off", hz.step_on(Vector3(5.2, 0, 5)).size() == 1 and booms.size() == 1 and String(booms[0][0]) == "incendiary")
	hz.step(0.05)
	var left: Dictionary = booms[0][1]
	ok("it leaves burning ground, and the spent mine is gone", hz.records.size() == 1 and String(KHazard.of(hz.records[0])["kind"]) == "heat", str(hz.records.size()))
	var bl := KHazard.blast(m, Vector3(6, 0.5, 5))
	ok("its blast burns by the falloff, nothing past its edge", float(bl["doses"]["burn"]) > 15.0 and KHazard.blast(m, Vector3(10, 0, 5)).is_empty(), str(bl))
	ok("the ground burns where it went off, radiant just past it", KHazard.doses(left, Vector3(5, 0.8, 5), hz.t).has("burn") and float(KHazard.doses(left, Vector3(10.5, 0.8, 5), hz.t).get("burn", 0.0)) > 0.0
		and KHazard.doses(left, Vector3(14, 0.8, 5), hz.t).is_empty())
	hz.step(31.0)
	ok("and burns out after its life", hz.records.is_empty())
	# a trap: fires, resets, fires again
	var trap := hz.add(KHazard.record("trap-1", Vector3(0, 0, -10), {"kind": "trap", "shape": {"type": "cyl", "r": 1.0, "h": 1.0}, "effects": [{"effect": "shock", "dose": 10.0}]}))
	ok("a trap fires when stepped on", hz.step_on(Vector3(0, 0, -10)).size() == 1)
	hz.step(5.0)
	ok("then resets: stepping again does nothing", hz.step_on(Vector3(0, 0, -10)).is_empty() and String(KHazard.state(trap, hz.t)["state"]) == "resetting")
	hz.step(30.0)
	ok("armed again after its reset", hz.step_on(Vector3(0, 0, -10)).size() == 1)
	# a walker's exposure: a soak and a time field
	var st := KCombatStats.new()
	var ex := KHazardExposure.new()
	hz.add(KHazard.record("luck-1", Vector3(40, 0, 0), {"kind": "luck", "shape": {"type": "cyl", "r": 6.0, "h": 4.0}}))
	for i in 200:
		hz.step(1.0)
		ex.step(hz, Vector3(40, 0, 0), 1.0, st)
	var mis := st.status.level("misfortune")
	ok("bad ground soaks in: misfortune builds over minutes inside", mis > 0.0 and float(ex.t_in.get("luck-1", 0.0)) >= 199.0, "%.4f after 200 s" % mis)
	for i in 100:
		hz.step(1.0)
		ex.step(hz, Vector3(60, 0, 0), 1.0, st)
	ok("and the soak is forgotten outside", float(ex.t_in.get("luck-1", 0.0)) < 199.0 - 40.0, "%.0f s left" % float(ex.t_in.get("luck-1", 0.0)))
	hz.add(KHazard.record("seal-1", Vector3(80, 0, 0), {"kind": "time", "time": {"scale": 0.001}, "shape": {"type": "cyl", "r": 6.0, "h": 4.0}}))
	ex.step(hz, Vector3(80, 0, 0), 0.05, st)
	ok("a time field slows the walker's own clock", st.status.time_scale() < 0.01, "%.5f" % st.status.time_scale())
	ex.step(hz, Vector3(100, 0, 0), 0.05, st)
	ok("and lets it go outside", near(st.status.time_scale(), 1.0, 1e-3) or st.status.time_scale() > 0.9, "%.3f" % st.status.time_scale())
	# lava: heat by distance before you are in it
	hz.add(KHazard.record("lava-1", Vector3(0, 0, 40), {"kind": "lava", "shape": {"type": "cyl", "r": 4.0, "h": 1.0}}))
	var st2 := KCombatStats.new()
	var ex2 := KHazardExposure.new()
	ex2.step(hz, Vector3(0, 0, 49), 1.0, st2)
	var warm := st2.status.level("burning")
	ex2.step(hz, Vector3(0, 0, 41), 1.0, st2)
	ok("lava's heat reaches before its edge, and inside it burns hard", warm > 0.0 and st2.status.level("burning") > 0.9, "%.3f, then %.2f" % [warm, st2.status.level("burning")])
	# the air of a place: a hot dust storm on a walker
	var hz3 := KHazardSet.new()
	root.add_child(hz3)
	hz3.provide("temperature", func(_p: Vector3, _t: float) -> float: return 58.0)
	hz3.provide("dust", func(_p: Vector3, _t: float) -> float: return 120.0)
	var st3 := KCombatStats.new()
	var ex3 := KHazardExposure.new()
	for i in 60:
		hz3.step(1.0)
		ex3.step(hz3, Vector3.ZERO, 1.0, st3)
	ok("a minute of a hot dust storm: heat exhaustion and breathlessness build, no flames, still standing", st3.status.has("overheated") and st3.status.has("breathless") and not st3.status.has("burning") and not st3.is_incapacitated(), st3.status.describe())
	ok("and it cannot see far in it", st3.status.sight_m < 1000.0, "%.0f m" % st3.status.sight_m)
	var ex4 := KHazardExposure.new()
	ex4.guard = {"dust": 1.0, "hot": 1.0}
	var st4 := KCombatStats.new()
	ex4.step(hz3, Vector3.ZERO, 1.0, st4)
	ok("gear that keeps it all out takes none of it", not st4.status.has("overheated") and not st4.status.has("breathless"), st4.status.describe())
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)
