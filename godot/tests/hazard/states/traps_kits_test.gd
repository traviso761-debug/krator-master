extends SceneTree
## The named state functions against the page, headless:
##   <godot> --headless --path godot --script res://tests/hazard/states/traps_kits_test.gd
## golden_traps_kits.json is make_golden_traps_kits.js's run of the page (node godot/tests/hazard/states/make_golden_traps_kits.js):
## KTRAPS.state, KFIRE.run (from the exported front), KLAVA.flow (a sim's cells, read here through a stand-in with KLava's
## interface), GEYSER.state (the record's cycle, a bound live geyser, the show's clock), KORONA.pitState (and the membrane
## itself), GODT.lake (and LAKE.at). Every sample goes through KHazard.state. PASS or FAIL per function; exit 1 on a fail.

const TFL := preload("res://krator/hazard/states/traps_fire_lava.gd")
const KITS := preload("res://krator/hazard/states/kits.gd")

var fails := 0
var passes := 0


## a KLAVA sim's cells at one view of its clock, with KLava's interface (at, t, molten, froze_at)
class LavaSnap extends RefCounted:
	var t := 0.0
	var molten := 0
	var x0 := 0.0
	var z0 := 0.0
	var cs := 1.0
	var nx := 0
	var nz := 0
	var h: Array = []
	var dep: Array = []
	var froze_at := PackedFloat64Array()
	var mol: Array = []
	var pond: Array = []

	func _init(v: Dictionary) -> void:
		t = float(v["t"]); molten = int(v["molten"]); x0 = float(v["x0"]); z0 = float(v["z0"]); cs = float(v["cs"])
		nx = int(v["nx"]); nz = int(v["nz"])
		var c: Dictionary = v["cells"]
		h = c["h"]; dep = c["dep"]; mol = c["molten"]; pond = c["pond"]
		for f: Variant in c["frozeAt"]:
			froze_at.append(NAN if f is String else float(f))

	func at(x: float, zz: float) -> Dictionary:
		var i := clampi(int(floorf((x - x0) / cs + 0.5)), 0, nx - 1)
		var j := clampi(int(floorf((zz - z0) / cs + 0.5)), 0, nz - 1)
		var k := j * nx + i
		return {"k": k, "h": float(h[k]), "dep": float(dep[k]), "molten": bool(mol[k]), "pond": bool(pond[k])}


func ok(name: String, good: bool, detail: String = "") -> void:
	if good:
		passes += 1
	else:
		fails += 1
	print(("PASS  " if good else "FAIL  "), name, ("  (" + detail + ")") if detail != "" else "")


static func num(v: Variant) -> float:
	if v is String:
		return INF if v == "inf" else (-INF if v == "-inf" else NAN)
	return float(v)


static func near(a: float, b: float, eps: float = 1e-6) -> bool:
	if is_inf(a) or is_inf(b):
		return a == b
	if is_nan(a) or is_nan(b):
		return is_nan(a) and is_nan(b)
	return absf(a - b) <= eps * maxf(1.0, absf(b))


## the page's state against the port's: state, k, on, and left, warn and hidden where either has them
static func same(js: Dictionary, gd: Dictionary) -> String:
	if String(gd.get("state")) != String(js["state"]):
		return "state %s vs %s" % [gd.get("state"), js["state"]]
	if not near(float(gd.get("k", NAN)), num(js["k"])):
		return "k %.9f vs %.9f" % [float(gd.get("k", NAN)), num(js["k"])]
	if bool(gd.get("on")) != bool(js["on"]):
		return "on"
	for key: String in ["left", "warn", "hidden"]:
		if js.has(key) != gd.has(key):
			return "%s present %s vs %s" % [key, gd.has(key), js.has(key)]
		if not js.has(key):
			continue
		if key == "left":
			if not near(float(gd[key]), num(js[key]), 1e-6):
				return "left %.9f vs %.9f" % [float(gd[key]), num(js[key])]
		elif bool(gd[key]) != bool(js[key]):
			return key
	return ""


func _initialize() -> void:
	var g: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://tests/hazard/states/golden_traps_kits.json"))
	var recs := {}
	for r_v: Variant in g["records"]:
		recs[String(r_v["id"])] = r_v
	KHazard.load_states()
	for fn: String in ["KTRAPS.state", "KFIRE.run", "KLAVA.flow", "GEYSER.state", "KORONA.pitState", "GODT.lake"]:
		ok("%s is registered" % fn, KHazard.STATES.has(fn))
	var views: Array = []
	for v: Variant in g["lavaViews"]:
		views.append(LavaSnap.new(v))
	var lake: Dictionary = g["lake"]
	var lake_id := String(g["binds"]["lake"])
	var lava_keys: Array = g["binds"]["lava"]

	# ---- LAKE.at, pure
	var bad_lake := PackedStringArray()
	var lake_days: Array = []
	for la_v: Variant in g["lakeAt"]:
		var js: Dictionary = la_v["s"]
		var gd := KITS.lake_at(lake, float(la_v["day"]))
		lake_days.append(gd)
		for key: String in ["Q", "V", "L", "r", "crust"]:
			if not near(float(gd[key]), float(js[key]), 1e-6):
				bad_lake.append("day %.4f %s %.9f vs %.9f" % [float(la_v["day"]), key, float(gd[key]), float(js[key])])
		if gd["phase"] != js["phase"] or bool(gd["drowned"]) != bool(js["drowned"]):
			bad_lake.append("day %.4f phase %s vs %s" % [float(la_v["day"]), gd["phase"], js["phase"]])
	ok("GODT LAKE.at (%d days)" % lake_days.size(), bad_lake.is_empty(), "; ".join(bad_lake.slice(0, 5)))

	# ---- KORONA.pitState, pure
	var bad_pit := PackedStringArray()
	for p_v: Variant in g["pits"]:
		var js: Dictionary = p_v["s"]
		var gd := KITS.pit_state({"phase": p_v["phase"]}, float(p_v["t"]))
		var e := "" if gd["state"] == js["state"] else "state %s vs %s" % [gd["state"], js["state"]]
		for key: String in ["hang", "gap", "scar", "progress"]:
			if js.has(key) != gd.has(key) or (js.has(key) and not near(float(gd[key]), float(js[key]))):
				e = "%s %s vs %s" % [key, gd.get(key), js.get(key)]
		if e != "":
			bad_pit.append("ph %.3f t %.2f %s" % [float(p_v["phase"]), float(p_v["t"]), e])
	ok("KORONA.pitState's membrane (%d samples)" % (g["pits"] as Array).size(), bad_pit.is_empty(), "; ".join(bad_pit.slice(0, 5)))

	# ---- every sample through KHazard.state
	var n := {}
	var bad := {}
	for s_v: Variant in g["samples"]:
		var s: Dictionary = s_v
		var rec: Dictionary = recs[String(s["id"])]
		var fn := String(rec["hazard"]["stateFn"])
		KHazard.speed = float(s["speed"])
		KITS.geysers.clear()
		KITS.geyser_show_t = NAN
		if s.get("geyser") == "bound" or s.get("geyser") == "show":
			KITS.geysers = (g["geyserBound"] as Dictionary).duplicate(true)
			if s.get("geyser") == "show":
				KITS.geyser_show_t = 33.3
		if s.has("lava"):
			for key: Variant in lava_keys:
				TFL.bind_lava(key, views[int(s["lava"])])
		if s.has("lake"):
			KITS.bind_lake(lake_id, lake_days[int(s["lake"])] if int(s["lake"]) >= 0 else null)
		var p: Variant = null
		if s["p"] is Array:
			p = Vector3(float(s["p"][0]), 0.0, float(s["p"][1]))
		var gd := KHazard.state(rec, float(s["t"]), p)
		var e := same(s["s"], gd)
		n[fn] = int(n.get(fn, 0)) + 1
		if e != "":
			if not bad.has(fn):
				bad[fn] = PackedStringArray()
			bad[fn].append("%s t %.3f p %s sp %s: %s" % [s["id"], float(s["t"]), str(s["p"]), str(s["speed"]), e])
	KHazard.speed = 1.0
	# (unbind what this test bound: a static var holding this script's objects at exit crashes the engine)
	TFL.lava_sims.clear()
	# the fire's radiant heat by its nearest burning cell (KHazard._radiant_k's fire branch)
	var bad_r := PackedStringArray()
	var recs_r := {}
	for r_v: Variant in g["records"]:
		recs_r[String(r_v["id"])] = r_v
	for q_v: Variant in g.get("radiant", []):
		var q: Dictionary = q_v
		var got := KHazard.doses(recs_r[String(q["id"])], Vector3(float(q["p"][0]), 1.0, float(q["p"][1])), float(q["t"]))
		var want := float((q["d"] as Dictionary).get("burn", 0.0))
		if absf(float(got.get("burn", 0.0)) - want) > 1e-6 * maxf(1.0, want):
			bad_r.append("%s t%s: %.5f vs %.5f" % [str(q["p"]), str(q["t"]), float(got.get("burn", 0.0)), want])
	tally_r(bad_r, (g.get("radiant", []) as Array).size())
	TFL.fire_runs.clear()
	KITS.lakes.clear()
	KITS.geysers.clear()
	KHazard.STATES.clear()      # (a family that registers lambdas crashes the engine at exit while STATES holds them)
	for fn: String in n:
		var b: PackedStringArray = bad.get(fn, PackedStringArray())
		ok("%s: %d of %d samples as the page" % [fn, int(n[fn]) - b.size(), int(n[fn])], b.is_empty(), "; ".join(b.slice(0, 5)))
	print("%d passed, %d failed" % [passes, fails])
	quit(1 if fails > 0 else 0)



func tally_r(bad: PackedStringArray, n: int) -> void:
	ok("KFIRE's radiant heat by its nearest burning cell agrees with the page (%d samples)" % n, bad.is_empty() and n > 0, "; ".join(bad.slice(0, 3)))
