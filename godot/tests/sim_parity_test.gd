extends SceneTree
## The Sim master's parity test (step 4; core/simulation/params/README.md): the Godot sim against the JS sim's own numbers.
## The rows are core/simulation/params/golden-parity.json (synced to tests/sim/ by tools/sync_core.py), cut by
## golden-parity.gen.js from the JS's own functions on the table's values. Headless:
##   godot --headless --path godot --script res://tests/sim_parity_test.gd
## So far: crime (KCrime against 77-sim-6-crime.js). The encounter rows are 06's twin's (xsphere/xs_danger.gd) to read.
const KCrime := preload("res://krator/crime.gd")
const GOLDEN := "res://tests/sim/golden-parity.json"
const TOL := 1e-12
var passed := 0
var failed := 0


func ok(what: String, cond: bool, note: String = "") -> void:
	if cond:
		passed += 1
		print("PASS  ", what)
	else:
		failed += 1
		print("FAIL  ", what, "  (", note, ")")


func near(a: float, b: float) -> bool:
	return absf(a - b) <= TOL * maxf(1.0, absf(b))


## every way KCrime differs from the golden's crime rows; [] when it agrees
static func crime_problems(law: KCrime, C: Dictionary) -> Array:
	var out: Array = []
	for part: String in ["seen", "arrest", "jail"]:
		var want: Dictionary = C["cfg"][part]
		for k: String in want:
			if want[k] is float or want[k] is int:
				if not law.cfg[part].has(k):
					continue   # a key the JS reads and KCrime does not (crime.differs names each)
				if not (absf(float(law.cfg[part][k]) - float(want[k])) <= 1e-12):
					out.append("cfg %s.%s %s, golden %s" % [part, k, law.cfg[part][k], want[k]])
	for r_v: Variant in C["seen"]:
		var r: Dictionary = r_v
		var got := law.seen_odds(int(r["w"]), int(r["g"]), float(r["hour"]))
		if absf(got - float(r["p"])) > TOL:
			out.append("seen w%d g%d h%s: %s, JS %s" % [int(r["w"]), int(r["g"]), r["hour"], got, r["p"]])
	for r_v: Variant in C["arrest"]:
		var r: Dictionary = r_v
		var got := law.arrest_odds(float(r["d"]))
		if absf(got - float(r["p"])) > TOL:
			out.append("arrest d%s: %s, JS %s" % [r["d"], got, r["p"]])
	var j: Dictionary = law.cfg["jail"]
	for r_v: Variant in C["roll"]:
		var r: Dictionary = r_v
		var a := KCrime.hash01([int(r["seed"]), 917, int(r["k"]), int(r["minute"]), int(r["kind_i"])])
		var s := KCrime.hash01([int(r["seed"]), 919, int(r["k"]), int(r["minute"])])
		var days := 0.0
		if a < 0.5:
			days = float(j["resistDays"]) if s < float(j["resist"]) else float(j["days"])
		if absf(a - float(r["arrest_h"])) > TOL or absf(s - float(r["resist_h"])) > TOL or days != float(r["days"]):
			out.append("roll seed %d k %d m %d %s: %s/%s/%s, JS %s/%s/%s" % [int(r["seed"]), int(r["k"]), int(r["minute"]), r["kind"], a, s, days, r["arrest_h"], r["resist_h"], r["days"]])
	return out


func _initialize() -> void:
	var g: Variant = JSON.parse_string(FileAccess.get_file_as_string(GOLDEN))
	ok("the golden is there (python godot/tools/sync_core.py)", g is Dictionary and (g as Dictionary).has("crime"))
	if not (g is Dictionary and (g as Dictionary).has("crime")):
		print("sim_parity_test: %d passed, %d failed" % [passed, failed])
		quit(1)
		return
	var C: Dictionary = g["crime"]
	var P := crime_problems(KCrime.new(), C)
	ok("crime: KCrime gives the JS's seen odds, arrest odds, rolls and sentences (%d rows)" % [(C["seen"] as Array).size() + (C["arrest"] as Array).size() + (C["roll"] as Array).size()],
		P.is_empty(), "; ".join(PackedStringArray(P.slice(0, 4))))
	# negative: a KCrime whose seen base drifted from the table is caught
	var drift := KCrime.new(20261102, {"seen": {"base": 0.11}})
	ok("negative: a drifted seen base is caught", not crime_problems(drift, C).is_empty())
	var drift2 := KCrime.new(20261102, {"arrest": {"reach": 300.0}})
	ok("negative: the JS's old fallback reach (300 m) is caught", not crime_problems(drift2, C).is_empty())
	for d_v: Variant in C.get("differs", []):
		print("KNOWN  ", d_v)
	print("sim_parity_test: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)
