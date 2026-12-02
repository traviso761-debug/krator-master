extends SceneTree
## KHazardEnv and KHazardTunnels against the page (krator/hazard/states/env.gd, tunnels.gd), headless:
##   <godot> --headless --path godot --script res://tests/hazard/states/env_tunnels_test.gd
## golden_env_tunnels.json is make_golden_env_tunnels.js's run of the page (node godot/tests/hazard/states/make_golden_env_tunnels.js):
## per part (env, tunnel, bore) the exported records and an op log, replayed here in order: states (whole, at a point, at a
## height), crust loads, trips, saves, mends, restores, night hours and winds, flood levels and front samples, bursts,
## spalls, inrush floods and doses at heights, pressures, breaches, a bound door stepped live. PASS or FAIL per function.
var fails := 0
var passes := 0
var n_by := {}
var bad_by := {}


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


func near(a: float, b: float, eps: float = 1e-6) -> bool:
	if is_inf(a) or is_inf(b):
		return is_inf(a) and is_inf(b) and signf(a) == signf(b)
	return absf(a - b) <= eps * maxf(1.0, absf(b))


func _num(v: Variant) -> bool:
	return v is float or v is int


## every field the page gave is in ours and agrees (numbers to 1e-6)
func same(got: Variant, want: Variant) -> bool:
	if want == null:
		return got == null
	if _num(want):
		return _num(got) and near(float(got), float(want))
	if want is Dictionary:
		if not (got is Dictionary):
			return false
		for k: Variant in want:
			if not (got as Dictionary).has(k) or not same(got[k], want[k]):
				return false
		return true
	if want is Array:
		if not (got is Array) or (got as Array).size() != (want as Array).size():
			return false
		for i in (want as Array).size():
			if not same(got[i], want[i]):
				return false
		return true
	return typeof(got) == typeof(want) and got == want


func count(fn: String, good: bool, detail: String) -> void:
	n_by[fn] = int(n_by.get(fn, 0)) + 1
	if not good:
		if not bad_by.has(fn):
			bad_by[fn] = PackedStringArray()
		(bad_by[fn] as PackedStringArray).append(detail)


func reset_all() -> void:
	KHazard.reset()
	KHazardEnv.reset()
	KHazardTunnels.reset()


func pt(o: Dictionary) -> Variant:
	if o.get("x") == null:
		return null
	return Vector3(float(o["x"]), float(o["y"]) if o.get("y") != null else 0.0, float(o["z"]))


func replay(tag: String, recs: Dictionary, ops: Array) -> void:
	var all: Array = recs.values()
	for o_v: Variant in ops:
		var o: Dictionary = o_v
		var op := String(o["op"])
		var rec: Dictionary = recs.get(String(o.get("id", "")), {})
		match op:
			"state", "night":
				if op == "night":
					KHazardEnv.hour = float(o["hour"])
					KHazardEnv.wind = Vector2(float(o["wind"][0]), float(o["wind"][1]))
				KHazardEnv.cur_y = float(o["y"]) if o.get("y") != null else NAN
				var got := KHazard.state(rec, float(o["t"]), pt(o))
				KHazardEnv.cur_y = NAN
				var fn := String(KHazard.of(rec).get("stateFn")) if KHazard.of(rec).get("stateFn") != null else "cycle"
				count("%s %s" % [tag, fn], same(got, o["want"]), "%s t%s %s: %s vs %s" % [o["id"], str(o["t"]), str(pt(o)), str(got), str(o["want"])])
			"load":
				var got_l := KHazardEnv.load_on(rec, float(o["mass"]), float(o["t"]))
				count("env load_on", got_l == bool(o["want"]), "%s %s" % [str(o), str(got_l)])
			"trip":
				var got_t := KHazardEnv.trip(rec, float(o["t"]), float(o["mass"]))
				count("env trip", got_t == bool(o["want"]), "%s %s" % [str(o), str(got_t)])
			"save":
				var got_s := KHazardEnv.broken_state()
				count("env broken_state", same(got_s, o["want"]) and (got_s["broken"] as Dictionary).size() == (o["want"]["broken"] as Dictionary).size(), "%s vs %s" % [str(got_s), str(o["want"])])
			"mend":
				KHazardEnv.mend(String(o["id"]))
			"rearm":
				KHazardEnv.rearm(rec)
			"restore":
				count("env restore", KHazardEnv.restore(o["value"]), str(o["value"]))
			"floodLevel":
				var got_f: Variant = KHazardEnv.flood_level(rec, float(o["x"]), float(o["z"]), float(o["t"]))
				count("env flood_level", same(got_f, o["want"]), "%s %s vs %s" % [str(o), str(got_f), str(o["want"])])
			"frontAt":
				var got_a := KHazardEnv.front_at(rec, float(o["x"]), float(o["z"]), float(o["t"]))
				count("env front_at", same(got_a, o["want"]), "%s: %s vs %s" % [o["id"], str(got_a), str(o["want"])])
			"burstAt":
				var got_b := KHazardTunnels.burst_at(rec, float(o["t"]))
				count("tunnel burst_at", same(got_b, o["want"]), "%s t%s: %s vs %s" % [o["id"], str(o["t"]), str(got_b), str(o["want"])])
			"spalls":
				var got_p := KHazardTunnels.spalls(rec, float(o["t"]), int(o["n"]) if o.get("n") != null else 8)
				count("tunnel spalls", same(got_p, o["want"]), "%s t%s: %s vs %s" % [o["id"], str(o["t"]), str(got_p).left(200), str(o["want"]).left(200)])
			"flood":
				var got_w := KHazardTunnels.flood(rec, float(o["t"]))
				count("tunnel flood", same(got_w, o["want"]), "%s t%s: %s vs %s" % [o["id"], str(o["t"]), str(got_w), str(o["want"])])
			"dose":
				var p := Vector3(float(o["x"]), float(o["y"]), float(o["z"]))
				var got_d := KHazard.dose(rec, p, float(o["t"])) * KHazardTunnels.flood_share(rec, float(o["t"]), float(o["y"]))
				count("tunnel dose x flood_share", near(got_d, float(o["want"])), "%s y%s t%s: %s vs %s" % [o["id"], str(o["y"]), str(o["t"]), got_d, o["want"]])
			"pressure":
				var got_r := KHazardTunnels.pressure(rec, float(o["t"]))
				count("tunnel pressure", near(got_r, float(o["want"])), "%s t%s: %.9f vs %.9f" % [o["id"], str(o["t"]), got_r, float(o["want"])])
			"breach":
				KHazardTunnels.breach(rec, float(o["t"]), 1.0 if o.get("open") == null else float(o["open"]))
			"reseal":
				KHazardTunnels.reseal(rec, float(o["t"]))
			"bindDoor":
				KHazardTunnels.bind_door(rec, func(t: float) -> float: return 1.0 if t >= 20.0 and t < 60.0 else (0.5 if t >= 100.0 and t < 130.0 else 0.0))
			"sealStep":
				var nn := int(o["n"])
				var dt := float(o["dt"])
				for j in nn:
					KHazardTunnels.seal_step(float(o["t"]) - (nn - 1 - j) * dt, dt, all)
				var got_q := KHazardTunnels.pressure(rec, float(o["t"]))
				count("tunnel seal_step", near(got_q, float(o["want"])), "t%s: %.9f vs %.9f" % [str(o["t"]), got_q, float(o["want"])])
			"setSeal":
				KHazardTunnels.set_seal(String(o["door"]), bool(o["sealed"]))
			_:
				pass


func herd_for(recs: Dictionary) -> void:
	for r_v: Variant in recs.values():
		var h: Dictionary = KHazard.of(r_v)
		if h.get("charge") is Dictionary and (h["charge"]["fauna"] as Array).size() == 2:
			KHazardEnv.bind_herd(r_v, func(t: float) -> Array: return [{"x": -200.0, "z": t, "r": 4.0}, {"x": -198.0, "z": t + 6.0, "r": 3.0}] if t < 50.0 else [])


func _initialize() -> void:
	var f := FileAccess.open("res://tests/hazard/states/golden_env_tunnels.json", FileAccess.READ)
	var g: Dictionary = JSON.parse_string(f.get_as_text())
	KHazard.load_states()
	ok("the families register their state functions", KHazard.STATES.has("KHAZ.crust") and KHazard.STATES.has("KHAZ.under") and KHazard.STATES.has("KHAZ.night")
		and KHazard.STATES.has("KHAZ.front") and KHazard.STATES.has("KHAZ.rockburst") and KHazard.STATES.has("KHAZ.inrush") and KHazard.STATES.has("KHAZ.seal"))
	for part: String in ["env", "tunnel", "bore"]:
		var P: Dictionary = g[part]
		var recs := {}
		for r_v: Variant in P["records"]:
			recs[String(r_v["id"])] = r_v
		if part == "bore":
			# the page's export drops a bore seal's door (KHAZ.of keeps only the hazard's own fields): a Godot record carries it
			for raw_v: Variant in P["raw"]:
				if raw_v["hazard"].get("seal") is Dictionary:
					recs[String(raw_v["id"])]["hazard"]["seal"] = raw_v["hazard"]["seal"]
		var ops: Array = P["ops"]
		if part == "env":
			# the herd binds before its first op, as on the page (bound before the op log was written)
			reset_all()
		replay_with_herd(part, recs, ops)
		if part == "tunnel":
			# the same op log on records filled here from the raw bodies (tunnel_record): the states must agree too
			var built := {}
			for raw_v: Variant in P["raw"]:
				var ex: Dictionary = recs[String(raw_v["id"])]
				built[String(raw_v["id"])] = KHazardTunnels.tunnel_record(String(raw_v["id"]), ex["at"], raw_v["hazard"], float(ex.get("ry", 0.0)))
			replay_with_herd("tunnel (tunnel_record)", built, ops)
		if part == "bore":
			# records filled by the Godot bore builders with the page's options agree with the exported ones
			var opts: Dictionary = {}
			for o_v: Variant in ops:
				if o_v["op"] == "opts":
					opts = o_v
			reset_all()
			var ids: Array = recs.keys()
			var mine := {"rb": KHazard.record("gb-rb", [0.0, 0.0, 0.0], KHazardTunnels.bore_rockburst(opts["rockburst"])), "ir": KHazard.record("gb-ir", [0.0, 0.0, 500.0], KHazardTunnels.bore_inrush(opts["inrush"]))}
			var good := true
			for t: float in [0.0, 3.0, 10.0, 25.0, 59.9, 61.0, 120.0, 333.3, 700.0, 1500.0, 3333.0, 7300.0]:
				good = good and same(KHazard.state(mine["rb"], t), KHazard.state(recs[ids[0]], t)) and same(KHazard.state(mine["ir"], t), KHazard.state(recs[ids[1]], t))
			ok("bore_rockburst and bore_inrush fill as the page's builders do", good)
			var se := KHazard.record("gb-se", [0.0, 0.0, 1000.0], KHazardTunnels.bore_seal({"door": "d.x"}))
			var s0 := String(KHazard.state(se, 1.0)["state"])
			KHazardTunnels.set_seal("d.x", false)
			var s1 := String(KHazard.state(se, 1.0)["state"])
			ok("bore_seal's door switches it (sealed, then airless)", s0 == "sealed" and s1 == "airless", s0 + " " + s1)
	var fns: Array = n_by.keys()
	fns.sort()
	for fn: String in fns:
		var b: PackedStringArray = bad_by.get(fn, PackedStringArray())
		ok("%s agrees with the page" % fn, b.is_empty(), "%d samples, %d off%s" % [int(n_by[fn]), b.size(), (": " + " | ".join(b.slice(0, 3))) if not b.is_empty() else ""])
	print("%d passed, %d failed" % [passes, fails])
	reset_all()     # (lambdas left in static vars crash the engine at exit)
	KHazard.STATES.clear()
	quit(1 if fails > 0 else 0)


func replay_with_herd(tag: String, recs: Dictionary, ops: Array) -> void:
	reset_all()
	herd_for(recs)
	replay(tag, recs, ops)
