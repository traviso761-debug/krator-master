# KBatterPhys (godot/krator/biome/batter_phys.gd) against the JS: every output of every sample in
# biomes/batteredisle/tests/golden-batter-phys.json (node biomes/batteredisle/tests/test-batter-phys.js --golden) within 1e-4,
# strings and booleans exact, the 18 dikes too. Then a negative: a perturbed constant (the seed, the WNW bearing) must fail.
#   godot --headless --path godot --script res://tests/batter_phys_test.gd
extends SceneTree

const KBatterPhysScript := preload("res://krator/biome/batter_phys.gd")
const TOL := 1e-4
const FUNCS := ["cinderConeAt", "tsunamiShadowAt", "blowholeAt", "springLineAt", "windShearAt", "coconutStrandAt"]

var fails := 0


func ok(name: String, pass_: bool, detail: String = "") -> void:
	if not pass_:
		fails += 1
	print(("PASS  " if pass_ else "FAIL  ") + name + ("  (" + detail + ")" if detail != "" else ""))


func _same(a: Variant, b: Variant) -> bool:
	if typeof(a) == TYPE_BOOL or typeof(b) == TYPE_BOOL or typeof(a) == TYPE_STRING or typeof(b) == TYPE_STRING:
		return typeof(a) == typeof(b) and a == b
	if a == null or b == null:
		return a == null and b == null
	return absf(float(a) - float(b)) <= TOL


func _run(fn: String, o: Dictionary) -> Dictionary:
	match fn:
		"cinderConeAt":
			return KBatterPhysScript.cinderConeAt(o)
		"tsunamiShadowAt":
			return KBatterPhysScript.tsunamiShadowAt(o)
		"blowholeAt":
			return KBatterPhysScript.blowholeAt(o)
		"springLineAt":
			return KBatterPhysScript.springLineAt(o)
		"windShearAt":
			return KBatterPhysScript.windShearAt(o)
		"coconutStrandAt":
			return KBatterPhysScript.coconutStrandAt(o)
	return {}


# the number of (sample, function, key) outputs that differ from the golden; `first` gets the first one's description
func _mismatches(gold: Dictionary, first: Array) -> int:
	var bad := 0
	for d: Dictionary in gold["dikeAz"]:
		var mine: Dictionary = KBatterPhysScript.dike_az()[int(d["idx"])]
		for k: String in ["azDeg", "widthM"]:
			if not _same(mine[k], d[k]):
				bad += 1
				if first.is_empty():
					first.append("dike %d %s: gd %s js %s" % [int(d["idx"]), k, str(mine[k]), str(d[k])])
	var samples: Array = gold["samples"]
	for i in samples.size():
		var s: Dictionary = samples[i]
		for fn: String in FUNCS:
			var rec: Dictionary = s[fn]
			var got: Dictionary = _run(fn, rec["in"])
			var want: Dictionary = rec["out"]
			for k: String in want:
				if not got.has(k) or not _same(got[k], want[k]):
					bad += 1
					if first.is_empty():
						first.append("sample %d %s.%s: gd %s js %s  in %s" % [i, fn, k, str(got.get(k)), str(want[k]), JSON.stringify(rec["in"])])
			if got.size() != want.size():
				bad += 1
				if first.is_empty():
					first.append("sample %d %s: keys gd %s js %s" % [i, fn, str(got.keys()), str(want.keys())])
	return bad


func _initialize() -> void:
	var path := ProjectSettings.globalize_path("res://").path_join("../biomes/batteredisle/tests/golden-batter-phys.json").simplify_path()
	var text := FileAccess.get_file_as_string(path)
	ok("the golden is readable", text.length() > 1000, path)
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		ok("the golden parses", false)
		quit(1)
		return
	var gold: Dictionary = parsed
	var samples: Array = gold["samples"]
	var n_out := 0
	for s: Dictionary in samples:
		for fn: String in FUNCS:
			n_out += (s[fn]["out"] as Dictionary).size()
	ok("the golden holds samples of all six functions", samples.size() >= 200, "%d samples, %d outputs" % [samples.size(), n_out])

	var first: Array = []
	var bad := _mismatches(gold, first)
	ok("every BATTER_PHYS output matches the JS within 1e-4 (and the 18 dikes)", bad == 0,
		("%d of %d differ; first: %s" % [bad, n_out, first[0]]) if bad > 0 else "%d outputs" % n_out)

	# negatives: a perturbed constant must be caught, and putting it back must pass again
	KBatterPhysScript.wnw_az = 276.0
	var bad_az := _mismatches(gold, [])
	KBatterPhysScript.wnw_az = 275.0
	ok("a perturbed WNW exposure bearing (275 -> 276 deg) is caught", bad_az > 0, "%d outputs differ" % bad_az)
	KBatterPhysScript.seed_k = KBatterPhysScript.SEED_BATR + 1
	var bad_seed := _mismatches(gold, [])
	KBatterPhysScript.seed_k = KBatterPhysScript.SEED_BATR
	ok("a perturbed KRAND seed is caught", bad_seed > 0, "%d outputs differ" % bad_seed)
	ok("restored constants pass again", _mismatches(gold, []) == 0)

	print("%s: %d failed" % ["FAIL" if fails > 0 else "PASS", fails])
	quit(1 if fails > 0 else 0)
