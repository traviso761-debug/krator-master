extends SceneTree
## The water and breath state functions against the page (krator/hazard/states/water.gd, breath.gd), headless:
##   <godot> --headless --path godot --script res://tests/hazard/states/water_breath_test.gd
## golden_water_breath.json is make_golden_water_breath.js's run of the page (node godot/tests/hazard/states/make_golden_water_breath.js):
## KHAZ.tide and KHAZ.race on six records over thirteen times, eleven heights and three tides (sampled through
## KHazard.state, the walker's height in water.gd's cur_y), the races' pull, KHAZ.tsunami on three zones in every mode
## (the wave's samples recorded on the page and replayed here), the surge's pull, the builders, GILLS.suck on the
## page's clock and GILLS' breath, LUNG's engines in eleven weathers, its roles and its records' states. PASS or FAIL.

const W := preload("res://krator/hazard/states/water.gd")
const B := preload("res://krator/hazard/states/breath.gd")

var fails := 0
var passes := 0
var _why := ""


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


## the page's value (from JSON) against the port's: numbers to 1e-6, a Vector3 as [x, y, z], {} for the page's null
func same(js: Variant, gd: Variant, at: String = "") -> bool:
	if js == null:
		if gd == null or (gd is Dictionary and (gd as Dictionary).is_empty()):
			return true
		_why = "%s: null vs %s" % [at, str(gd)]
		return false
	if js is float or js is int:
		if (gd is float or gd is int) and near(float(gd), float(js)):
			return true
		_why = "%s: %s vs %s" % [at, str(js), str(gd)]
		return false
	if js is bool or js is String:
		if typeof(gd) == typeof(js) and gd == js:
			return true
		_why = "%s: %s vs %s" % [at, str(js), str(gd)]
		return false
	if js is Array:
		var a: Array = js
		var g: Array = [gd.x, gd.y, gd.z] if gd is Vector3 else (gd if gd is Array else [])
		if a.size() != g.size():
			_why = "%s: %s vs %s" % [at, str(js), str(gd)]
			return false
		for i in a.size():
			if not same(a[i], g[i], "%s[%d]" % [at, i]):
				return false
		return true
	if js is Dictionary:
		if not (gd is Dictionary):
			_why = "%s: %s vs %s" % [at, str(js), str(gd)]
			return false
		var d: Dictionary = gd
		for k: Variant in js:
			if not d.has(k) and js[k] != null:
				_why = "%s.%s missing in %s" % [at, k, str(gd)]
				return false
			if not same(js[k], d.get(k), "%s.%s" % [at, k]):
				return false
		for k: Variant in d:
			if not (js as Dictionary).has(k) and d[k] != null:
				_why = "%s.%s extra (%s)" % [at, k, str(d[k])]
				return false
		return true
	_why = "%s: unknown %s" % [at, str(js)]
	return false


func f4(v: float) -> String:
	return "%.4f" % v


func by_id(list: Array) -> Dictionary:
	var o := {}
	for r_v: Variant in list:
		o[String(r_v["id"])] = r_v
	return o


func nan_of(v: Variant) -> float:
	return NAN if v == null else float(v)


## one family of comparisons: count, the first few misses
func tally(name: String, n: int, bad: PackedStringArray) -> void:
	ok("%s: %d of %d agree" % [name, n - bad.size(), n], bad.is_empty() and n > 0, "; ".join(bad.slice(0, 4)))


func _initialize() -> void:
	var f := FileAccess.open("res://tests/hazard/states/golden_water_breath.json", FileAccess.READ)
	var g: Dictionary = JSON.parse_string(f.get_as_text())
	KHazard.load_states()
	for name: String in ["KHAZ.tide", "KHAZ.race", "KHAZ.tsunami", "GILLS.suck", "LUNG.breath"]:
		ok("KHazard.load_states registers " + name, KHazard.STATES.has(name))
	_tides(g["tide"])
	_tsunami(g["tsunami"])
	_gills(g["gills"])
	_lung(g["lung"])
	print("%d passed, %d failed" % [passes, fails])
	# the bound sources are this test's lambdas: let go of them before the tree goes
	W.TIDES.clear()
	W.TSUNAMIS.clear()
	quit(1 if fails > 0 else 0)


# ---- the tides --------------------------------------------------------------------------------------------------

func _tides(G: Dictionary) -> void:
	var mode := {"m": "normal"}
	W.bind_tide("sound", func(t: float) -> Dictionary:
		if mode["m"] == "drawdown":
			return {"y": -7.5, "vy": -0.008, "vRace": -4.2, "drawdown": true}
		if mode["m"] == "surge":
			return {"y": 8.2, "vy": 0.015, "vRace": 5.4, "drawdown": false}
		var w := 2.0 * PI / 86400.0
		return {"y": 5.4 * sin(w * t), "vy": 5.4 * w * cos(w * t), "vRace": 4.8 * cos(w * t), "drawdown": false})
	W.bind_tide("plain", func(t: float) -> float: return 2.0 * sin(t / 5000.0) + 0.5)
	W.bind_tide("bare", func(t: float) -> Dictionary: return {"y": 3.0 * cos(t / 9000.0) - 1.0})
	var recs := by_id(G["records"])
	var raws := by_id(G["raw"])
	# the samples
	var bad := PackedStringArray()
	for s_v: Variant in G["samples"]:
		mode["m"] = s_v["mode"]
		if not same(s_v["s"], W.tide_sample(String(s_v["basin"]), float(s_v["t"])), "sample"):
			bad.append("%s %s t%s %s" % [s_v["mode"], s_v["basin"], s_v["t"], _why])
	tally("KHAZ.tideSample (a level, an object, an object without vy)", (G["samples"] as Array).size(), bad)
	# the states, through KHazard.state with the height in cur_y; then the registry record (its raw tags.hazard)
	for path: String in ["export", "registry"]:
		bad = PackedStringArray()
		var cnt := {}
		for s_v: Variant in G["states"]:
			var s: Dictionary = s_v
			mode["m"] = s["mode"]
			var rec: Dictionary = recs[String(s["id"])]
			if path == "registry":
				rec = {"id": rec["id"], "at": rec["at"], "ry": rec["ry"], "tags": {"hazard": raws[String(s["id"])]["hazard"]}}
			W.cur_y = nan_of(s["y"])
			var st := KHazard.state(rec, float(s["t"]), Vector3(float(rec["at"][0]), 0.0, float(rec["at"][2])))
			W.cur_y = NAN
			cnt[st.get("state")] = true
			if not same(s["st"], st, "state"):
				bad.append("%s %s t%s y%s %s" % [s["mode"], s["id"], s["t"], s["y"], _why])
		tally("KHAZ.tide / KHAZ.race states on the %s records (%s)" % [path, ", ".join(PackedStringArray(cnt.keys()))], (G["states"] as Array).size(), bad)
	# the races' pull
	bad = PackedStringArray()
	for m_v: Variant in G["moves"]:
		var m: Dictionary = m_v
		mode["m"] = m["mode"]
		var got := W.move_at(recs[String(m["id"])], float(m["x"]), float(m["z"]), float(m["t"]), nan_of(m["y"]))
		if not same(m["m"], got, "move"):
			bad.append("%s %s (%s, %s) t%s y%s %s" % [m["mode"], m["id"], m["x"], m["z"], m["t"], m["y"], _why])
	tally("KHAZ.moveAt on the races (flood, slack, ebb, above, outside)", (G["moves"] as Array).size(), bad)
	mode["m"] = "normal"
	# the builders
	bad = PackedStringArray()
	for b_v: Variant in G["builders"]:
		var got: Dictionary = W.bench(b_v["p"], b_v["o"]) if b_v["fn"] == "bench" else W.race(b_v["p"], b_v["o"])
		if not same(b_v["out"], got, b_v["fn"]):
			bad.append(_why)
	tally("KHAZ.TIDE.bench and KHAZ.TIDE.race build the page's records", (G["builders"] as Array).size(), bad)
	# the negatives: an unbound basin, a zero axis, vMax under slackV
	var unb := W.tide_state({"id": "x", "at": [0, 0, 0], "hazard": W.fill(W.bench(2.0, {"basin": "missing"}))}, 0.0)
	ok("an unbound basin gives invalid, naming bindTide", unb["state"] == "invalid" and String(unb["error"]).contains("bindTide"), str(unb))
	ok("a zero axis and vMax <= slackV are refused", W.fill(W.race(4.0, {"axis": [0, 0]})).is_empty() and W.last_error.contains("axis")
		and W.fill(W.race(4.0, {"vMax": 0.2, "slackV": 0.5})).is_empty() and W.last_error.contains("vMax"), W.last_error)


# ---- the tsunami ------------------------------------------------------------------------------------------------

func _tsunami(G: Dictionary) -> void:
	var R: Dictionary = G["recorded"]
	var mode := {"m": "calm"}
	var miss := {"n": 0}
	W.bind_tsunami("cove", {"trimlineM": G["trimlineM"],
		"sample": func(x: float, z: float, t: float) -> Dictionary:
			var k := "%s|%s|%s|%s" % [mode["m"], f4(x), f4(z), f4(t)]
			if not R["sample"].has(k):
				miss["n"] += 1
				return {}
			return R["sample"][k],
		"state_at": func(t: float) -> Dictionary:
			var k := "%s|%s" % [mode["m"], f4(t)]
			if not R["state"].has(k):
				miss["n"] += 1
				return {}
			return R["state"][k]})
	W.bind_tsunami("fn", func(x: float, z: float, t: float) -> Variant:
		var k := "%s|%s|%s|%s" % [mode["m"], f4(x), f4(z), f4(t)]
		if not R["fn"].has(k):
			miss["n"] += 1
			return null
		return R["fn"][k])
	var recs := by_id(G["records"])
	var bad := PackedStringArray()
	var cnt := {}
	for s_v: Variant in G["states"]:
		var s: Dictionary = s_v
		mode["m"] = s["mode"]
		var rec: Dictionary = recs[String(s["id"])]
		W.cur_y = nan_of(s["y"])
		var p: Variant = null if s["x"] == null else Vector3(float(s["x"]), 0.0, float(s["z"]))
		var st := KHazard.state(rec, float(s["t"]), p)
		W.cur_y = NAN
		cnt[st.get("state")] = true
		if not same(s["st"], st, "state"):
			bad.append("%s %s t%s (%s, %s) y%s %s" % [s["mode"], s["id"], s["t"], s["x"], s["z"], s["y"], _why])
	tally("KHAZ.tsunami states, every mode (%s)" % ", ".join(PackedStringArray(cnt.keys())), (G["states"] as Array).size(), bad)
	bad = PackedStringArray()
	for m_v: Variant in G["moves"]:
		var m: Dictionary = m_v
		mode["m"] = m["mode"]
		var got := W.move_at(recs[String(m["id"])], float(m["x"]), float(m["z"]), float(m["t"]), nan_of(m["y"]))
		if not same(m["m"], got, "move"):
			bad.append("%s %s x%s t%s y%s %s" % [m["mode"], m["id"], m["x"], m["t"], m["y"], _why])
	tally("KHAZ.moveAt on the surge (bore, backwash, outside, above)", (G["moves"] as Array).size(), bad)
	ok("every wave sample the port asked for was one the page recorded", miss["n"] == 0, "%d missing" % miss["n"])
	mode["m"] = "calm"
	bad = PackedStringArray()
	var keys := ["kind", "effect", "danger", "dose", "falloff", "stateFn", "tsunami", "shape", "move", "tell"]
	for b_v: Variant in G["builders"]:
		var got := W.tsunami_zone(b_v["p"], b_v["o"])
		for k: String in keys:
			if not same(b_v["out"].get(k), got.get(k), k):
				bad.append(_why)
	tally("KHAZ.TSUNAMI.zone builds the page's filled hazard (%s)" % ", ".join(PackedStringArray(keys)), (G["builders"] as Array).size(), bad)
	ok("a non-positive trimlineM and fluxLethal are refused", W.tsunami_zone(10.0, {"key": "cove", "trimlineM": 0}).is_empty()
		and W.tsunami_zone(10.0, {"key": "cove", "fluxLethal": -2}).is_empty() and not W.tsunami_zone(10.0, {"key": "cove", "trimlineM": 24}).is_empty(), W.last_error)
	var unb := W.tsunami_state({"id": "u", "at": [0, 0, 0], "hazard": W.tsunami_zone(5.0, {"key": "unbound-key"})}, 0.0)
	ok("an unbound tsunami key gives invalid, naming bindTsunami", unb["state"] == "invalid" and String(unb["error"]).contains("bindTsunami"), str(unb))


# ---- the Gills ---------------------------------------------------------------------------------------------------

func _gills(G: Dictionary) -> void:
	var bad := PackedStringArray()
	for b_v: Variant in G["breath"]:
		var b: Dictionary = b_v
		if b.has("lib"):
			if not near(B.gills_breath({"phase": b["lib"]}), float(b["breath"])):
				bad.append("lib %s" % b["lib"])
		elif not near(B.gills_breath(float(b["t"])), float(b["breath"])) or not near(B.gills_nod_phase(float(b["t"])), float(b["nod"])):
			bad.append("t %s: %.6f vs %s" % [b["t"], B.gills_breath(float(b["t"])), b["breath"]])
	tally("GILLS.breath and nodPhase over three days and on a libration record", (G["breath"] as Array).size(), bad)
	bad = PackedStringArray()
	for p_v: Variant in G["peaks"]:
		if not near(B.gills_peak_hour(float(p_v["day"])), float(p_v["hour"])):
			bad.append("day %s" % p_v["day"])
	tally("GILLS.peakHour", (G["peaks"] as Array).size(), bad)
	bad = PackedStringArray()
	var rec: Dictionary = G["record"]
	var cnt := {}
	for s_v: Variant in G["states"]:
		B.gills_days = float(s_v["days"])
		var st := KHazard.state(rec, 123.0)
		cnt[st.get("state")] = true
		if not same(s_v["st"], st, "suck"):
			bad.append("days %s %s" % [s_v["days"], _why])
	B.gills_days = NAN
	tally("GILLS.suck through KHazard.state on the page's clock (%s)" % ", ".join(PackedStringArray(cnt.keys())), (G["states"] as Array).size(), bad)


# ---- the Cliff Lungs ---------------------------------------------------------------------------------------------

func _lung(G: Dictionary) -> void:
	var ws: Array = G["weathers"]
	var bad := PackedStringArray()
	for e_v: Variant in G["engines"]:
		var e: Dictionary = e_v
		if not same(e["e"], B.lung_engines(float(e["t"]), ws[int(e["w"])]), "engines"):
			bad.append("t %s w%s %s" % [e["t"], e["w"], _why])
	tally("LUNG.engines (the latent, solar, reverse, wind, season and the breath)", (G["engines"] as Array).size(), bad)
	bad = PackedStringArray()
	for d_v: Variant in G["deck"]:
		if not near(B.lung_deck_k(float(d_v["h"])), float(d_v["k"])):
			bad.append("h %s" % d_v["h"])
	tally("LUNG.deckK (ATMOS.deckLevel's day)", (G["deck"] as Array).size(), bad)
	bad = PackedStringArray()
	for r_v: Variant in G["roleK"]:
		if not same(r_v["r"], B.lung_role_k(String(r_v["role"]), float(r_v["b"])), "roleK"):
			bad.append("%s %s %s" % [r_v["role"], r_v["b"], _why])
	tally("LUNG.roleK", (G["roleK"] as Array).size(), bad)
	bad = PackedStringArray()
	for b_v: Variant in G["bands"]:
		if not same(b_v["b"], B.lung_band_at(float(b_v["atm"])), "band"):
			bad.append("%s %s" % [b_v["atm"], _why])
	for a_v: Variant in G["atm"]:
		if not near(B.lung_atm_at(float(a_v["y"])), float(a_v["atm"])) or not near(B.lung_y_at(float(a_v["atm"])), float(a_v["back"])):
			bad.append("y %s" % a_v["y"])
	tally("LUNG.bandAt, atmAt and yAt", (G["bands"] as Array).size() + (G["atm"] as Array).size(), bad)
	bad = PackedStringArray()
	var recs := by_id(G["records"])
	for s_v: Variant in G["states"]:
		var s: Dictionary = s_v
		B.lung_now = [float(s["now"][0]), s["now"][1]]
		if not same(s["st"], KHazard.state(recs[String(s["id"])], 0.0), "lung"):
			bad.append("%s %s %s" % [s["id"], str(s["now"]), _why])
	B.lung_now = [0.5, null]
	tally("LUNG.breath through KHazard.state, each role and a record without one", (G["states"] as Array).size(), bad)
